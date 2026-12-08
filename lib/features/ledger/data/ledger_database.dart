import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../domain/ledger.dart';

part 'ledger_database.g.dart';

class Periods extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get operationId => text().unique()();
  TextColumn get start => text()();
  TextColumn get name => text().nullable()();
  TextColumn get surplusFrom => text().nullable()();
  IntColumn get allowance => integer()();
  IntColumn get durationDays =>
      integer().withDefault(const Constant(BudgetPeriod.defaultDurationDays))();
}

class Bills extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get periodId => integer().references(Periods, #id)();
  TextColumn get label => text()();
  IntColumn get amount => integer()();
}

class Tags extends Table {
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  IntColumn get id => integer().autoIncrement()();
  TextColumn get label => text().unique()();
}

@TableIndex(name: 'records_by_date', columns: {#timestamp})
@TableIndex(name: 'records_by_period_date', columns: {#periodId, #timestamp})
class Records extends Table {
  IntColumn get formerPeriodId => integer().nullable()();
  TextColumn get formerPeriodName => text().nullable()();
  TextColumn get id => text()();
  IntColumn get periodId => integer().nullable().references(Periods, #id)();
  IntColumn get tagId => integer().nullable().references(Tags, #id)();
  TextColumn get timestamp => text()();
  TextColumn get kind => textEnum<EntryKind>()();
  IntColumn get amount => integer()();
  TextColumn get note => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class SurplusDecisions extends Table {
  IntColumn get periodId =>
      integer().references(Periods, #id, onDelete: KeyAction.cascade)();
  TextColumn get day => text()();
  @override
  Set<Column> get primaryKey => {periodId, day};
}

@DriftDatabase(tables: [Periods, Bills, Tags, Records, SurplusDecisions])
class LedgerDatabase extends _$LedgerDatabase implements LedgerRepository {
  LedgerDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: 'expense_tracker',
              web: DriftWebOptions(
                sqlite3Wasm: Uri.parse('sqlite3.wasm'),
                driftWorker: Uri.parse('drift_worker.dart.js'),
                onResult: (result) {
                  if (result.chosenImplementation.name == 'inMemory') {
                    throw StateError(
                      'Persistent browser storage is unavailable.',
                    );
                  }
                },
              ),
            ),
      );

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await batch((batch) {
        batch.insertAll(tags, [
          TagsCompanion.insert(label: 'Food'),
          TagsCompanion.insert(label: 'Miscellaneous'),
        ]);
      });
    },
    onUpgrade: (m, from, to) async {
      if (from < 4) {
        await m.createTable(surplusDecisions);
        await m.addColumn(periods, periods.surplusFrom);
        await m.addColumn(tags, tags.archived);
        await m.addColumn(records, records.formerPeriodId);
        await m.addColumn(records, records.formerPeriodName);
        await update(periods).write(
          PeriodsCompanion(surplusFrom: Value(_localDate(DateTime.now()))),
        );
      }
      if (from < 2) await m.addColumn(periods, periods.name);
      if (from < 3) await m.addColumn(periods, periods.durationDays);
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  @override
  Stream<Ledger> watch() => customSelect(
    'SELECT 1',
    readsFrom: {periods, bills, tags, records, surplusDecisions},
  ).watch().asyncMap((_) => transaction(_snapshot));

  Future<Ledger> _snapshot() async {
    final budgetPeriods = await _loadPeriods();
    final expenseTags = await select(tags).get();
    final rows = await (select(
      records,
    )..orderBy([(r) => OrderingTerm.desc(r.timestamp)])).get();
    return Ledger(
      budgetPeriods,
      expenseTags
          .map((tag) => ExpenseTag(tag.id, tag.label, archived: tag.archived))
          .toList(),
      rows
          .map(
            (row) => LedgerEntry(
              id: row.id,
              kind: row.kind,
              amount: row.amount,
              at: DateTime.parse(row.timestamp),
              periodId: row.periodId,
              tagId: row.tagId,
              note: row.note,
              formerPeriodName: row.formerPeriodName,
            ),
          )
          .toList(),
    );
  }

  Future<List<BudgetPeriod>> _loadPeriods() async {
    final reviewed = <int, Set<DateTime>>{};
    for (final decision in await select(surplusDecisions).get()) {
      (reviewed[decision.periodId] ??= {}).add(
        civilDay(DateTime.parse(decision.day)),
      );
    }
    final costsByPeriod = <int, List<FixedCost>>{};
    for (final cost in await select(bills).get()) {
      (costsByPeriod[cost.periodId] ??= []).add(
        FixedCost(cost.label, cost.amount),
      );
    }
    return (await select(periods).get())
        .map(
          (row) => BudgetPeriod(
            row.id,
            DateTime.parse(row.start),
            row.allowance,
            costsByPeriod[row.id] ?? const [],
            name: row.name,
            reviewedDays: reviewed[row.id] ?? const {},
            surplusFrom: DateTime.tryParse(row.surplusFrom ?? ""),
            durationDays: row.durationDays,
          ),
        )
        .toList();
  }

  @override
  Future<void> startPeriod({
    required String operationId,
    required String name,
    required DateTime now,
    required int allowance,
    required List<FixedCost> fixedCosts,
    int durationDays = BudgetPeriod.defaultDurationDays,
  }) => transaction(() async {
    _validateDuration(now, durationDays);
    if (allowance <= 0 ||
        fixedCosts.any(
          (cost) => cost.amount <= 0 || cost.label.trim().isEmpty,
        ) ||
        fixedCosts.fold(0, (sum, cost) => sum + cost.amount) > allowance) {
      throw const FormatException(
        'Enter an allowance that covers the fixed costs.',
      );
    }
    final existing = await (select(
      periods,
    )..where((row) => row.operationId.equals(operationId))).getSingleOrNull();
    if (existing != null) return;
    final id = await into(periods).insert(
      PeriodsCompanion.insert(
        operationId: operationId,
        name: Value(_budgetName(name)),
        start: _localDate(now),
        allowance: allowance,
        durationDays: Value(durationDays),
      ),
    );
    await batch(
      (batch) => batch.insertAll(
        bills,
        fixedCosts.map(
          (cost) => BillsCompanion.insert(
            periodId: id,
            label: cost.label,
            amount: cost.amount,
          ),
        ),
      ),
    );
  });

  @override
  Future<void> updatePeriod({
    required int id,
    required String name,
    required int durationDays,
  }) => transaction(() async {
    final periodQuery = select(periods)..where((row) => row.id.equals(id));
    final period = await periodQuery.getSingleOrNull();
    if (period == null) {
      throw const FormatException('This budget no longer exists.');
    }
    final start = DateTime.parse(period.start);
    _validateDuration(start, durationDays);
    if (durationDays < period.durationDays) {
      final end = _localDate(BudgetPeriod.endDate(start, durationDays));
      final laterEntries = select(records)
        ..where(
          (row) =>
              row.periodId.equals(id) &
              row.timestamp.substr(1, 10).isBiggerThanValue(end),
        )
        ..limit(1);
      if (await laterEntries.getSingleOrNull() != null) {
        throw const FormatException(
          'Choose an end date that includes all recorded budget entries.',
        );
      }
    }
    await (update(periods)..where((row) => row.id.equals(id))).write(
      PeriodsCompanion(
        name: Value(_budgetName(name)),
        durationDays: Value(durationDays),
      ),
    );
  });

  void _validateDuration(DateTime start, int days) {
    if (!BudgetPeriod.validDuration(start, days)) {
      throw const FormatException(
        'Enter a positive number of days within the calendar range.',
      );
    }
  }

  String _budgetName(String value) {
    final name = value.trim();
    if (name.isEmpty) throw const FormatException('Enter a budget name.');
    return name;
  }

  @override
  Future<void> deletePeriod(
    int id, {
    WalletPreview? preview,
    bool removeSavings = false,
  }) => transaction(() async {
    final ledger = await _snapshot();
    final period = ledger.periods.where((p) => p.id == id).firstOrNull;
    if (period == null) return;
    final current = ledger.preview(id);
    if ((preview != null && preview != current) ||
        (removeSavings && preview == null)) {
      throw const FormatException('Savings changed. Review the new balance.');
    }
    await (update(records)..where(
          (r) =>
              r.periodId.equals(id) &
              r.kind.isInValues([EntryKind.savings, EntryKind.savingsReturn]),
        ))
        .write(
          RecordsCompanion(
            periodId: const Value(null),
            formerPeriodId: Value(id),
            formerPeriodName: Value(
              period.name ??
                  'Budget from ${period.start.toIso8601String().split("T").first}',
            ),
          ),
        );
    if (removeSavings && current.deduction > 0) {
      await into(records).insert(
        RecordsCompanion.insert(
          id: 'deletion:$id',
          timestamp: DateTime.now().toIso8601String(),
          kind: EntryKind.walletAdjustment,
          amount: current.deduction,
          formerPeriodId: Value(id),
          formerPeriodName: Value(period.name ?? 'Budget $id'),
        ),
      );
    }
    await (delete(records)..where((r) => r.periodId.equals(id))).go();
    await (delete(bills)..where((r) => r.periodId.equals(id))).go();
    await (delete(periods)..where((r) => r.id.equals(id))).go();
    if (removeSavings) await _validateWallet();
  });

  Future<void> _validateWallet() async {
    final movements =
        await (select(records)
              ..where(
                (r) => r.kind.isInValues([
                  EntryKind.savings,
                  EntryKind.savingsReturn,
                  EntryKind.withdrawal,
                  EntryKind.walletAdjustment,
                ]),
              )
              ..orderBy([
                (r) => OrderingTerm.asc(r.timestamp),
                (r) => OrderingTerm.asc(r.id),
              ]))
            .get();
    var balance = 0;
    for (final row in movements) {
      balance += row.kind.walletChange(row.amount);
      if (balance < 0) {
        throw FormatException(
          'Insufficient Savings on ${row.timestamp.split("T").first}.',
        );
      }
    }
  }

  @override
  Future<void> settleSurplus(
    int id,
    DateTime day,
    int expected, {
    required bool save,
    bool keepAll = false,
  }) => transaction(() async {
    final ledger = await _snapshot();
    final period = ledger.periods.firstWhere((p) => p.id == id);
    final now = DateTime.now();
    final offer = ledger.surplus(period, now);
    if (offer == null || offer.day != day || offer.amount != expected) {
      throw const FormatException('Surplus changed. Review the current offer.');
    }
    if (save) {
      await into(records).insert(
        _record(
          LedgerEntry(
            id: 'surplus:$id:${_localDate(day)}',
            kind: EntryKind.savings,
            at: now,
            amount: expected,
            note: 'Surplus from ${_localDate(day)}',
          ),
          id,
        ),
      );
    }
    await into(surplusDecisions).insert(
      SurplusDecisionsCompanion.insert(periodId: id, day: _localDate(day)),
    );
    if (keepAll) {
      await (update(periods)..where((r) => r.id.equals(id))).write(
        PeriodsCompanion(surplusFrom: Value(_localDate(now))),
      );
    }
  });

  @override
  Future<void> archiveTag(int id) async {
    await (update(tags)..where(
          (r) => r.id.equals(id) & r.label.isNotIn(['Food', 'Miscellaneous']),
        ))
        .write(const TagsCompanion(archived: Value(true)));
  }

  @override
  Future<void> saveEntry(
    LedgerEntry entry,
    DateTime now, {
    bool explicitDestination = false,
  }) => transaction(() async {
    entry.validate(now);
    final prior = await (select(
      records,
    )..where((r) => r.id.equals(entry.id))).getSingleOrNull();
    final oldPeriodId = prior?.periodId;
    final int? periodId;
    if (prior?.formerPeriodId != null ||
        entry.kind == EntryKind.walletAdjustment ||
        entry.id.startsWith('surplus:')) {
      throw const FormatException(
        'This movement is recorded in Savings history.',
      );
    }
    if (entry.tagId != null && prior?.tagId != entry.tagId) {
      final tag = await (select(
        tags,
      )..where((r) => r.id.equals(entry.tagId!))).getSingleOrNull();
      if (tag == null || tag.archived) {
        throw const FormatException('Choose an active category.');
      }
    }
    if (entry.kind == EntryKind.savingsReturn) {
      periodId = entry.periodId;
      if (entry.at != now ||
          periodId == null ||
          !await _periodCovers(periodId, now)) {
        throw const FormatException(
          'Choose a currently active budget for this return.',
        );
      }
    } else if (entry.kind == EntryKind.withdrawal) {
      periodId = null;
    } else if (entry.kind == EntryKind.topUp) {
      periodId = entry.periodId ?? oldPeriodId ?? await _periodIdFor(now);
      if (periodId == null ||
          !await _periodCovers(periodId, now) ||
          civilDay(entry.at) != civilDay(now)) {
        throw const FormatException('Start an active budget to add a top-up.');
      }
    } else if ((explicitDestination || prior == null) &&
        entry.periodId != null) {
      if (!await _periodCovers(entry.periodId!, entry.at)) {
        throw const FormatException(
          'Choose a date within the selected budget.',
        );
      }
      periodId = entry.periodId;
    } else if (explicitDestination) {
      periodId = null;
    } else {
      if (prior != null &&
          oldPeriodId != null &&
          !await _periodCovers(oldPeriodId, entry.at)) {
        throw const FormatException(
          'Confirm the new destination for this entry.',
        );
      }
      periodId = prior != null ? oldPeriodId : await _periodIdFor(entry.at);
    }
    await into(records).insertOnConflictUpdate(_record(entry, periodId));
    if (entry.kind.walletChange(1) != 0 || prior?.kind.walletChange(1) == 1) {
      await _validateWallet();
    }
  });

  Future<bool> _periodCovers(int id, DateTime date) async {
    final day = _localDate(date);
    final period = await (select(
      periods,
    )..where((row) => row.id.equals(id))).getSingleOrNull();
    return period != null &&
        period.start.compareTo(day) <= 0 &&
        _periodEndsOnOrAfter(period, civilDay(date));
  }

  Future<int?> _periodIdFor(DateTime date) async {
    final day = civilDay(date);
    final candidates =
        await (select(periods)
              ..where((row) => row.start.isSmallerOrEqualValue(_localDate(day)))
              ..orderBy([
                (row) => OrderingTerm.desc(row.start),
                (row) => OrderingTerm.desc(row.id),
              ]))
            .get();
    return candidates
        .where((row) => _periodEndsOnOrAfter(row, day))
        .firstOrNull
        ?.id;
  }

  bool _periodEndsOnOrAfter(Period period, DateTime day) =>
      !BudgetPeriod.endDate(
        DateTime.parse(period.start),
        period.durationDays,
      ).isBefore(day);

  RecordsCompanion _record(LedgerEntry entry, int? periodId) =>
      RecordsCompanion.insert(
        id: entry.id,
        periodId: Value(periodId),
        tagId: Value(entry.tagId),
        timestamp: entry.at.toIso8601String(),
        kind: entry.kind,
        amount: entry.amount,
        note: Value(entry.note),
      );

  @override
  Future<void> deleteEntry(String id) => transaction(() async {
    final row = await (select(
      records,
    )..where((r) => r.id.equals(id))).getSingleOrNull();
    if (row?.formerPeriodId != null || id.startsWith('surplus:')) {
      throw const FormatException(
        'This movement is recorded in Savings history.',
      );
    }
    await (delete(records)..where((r) => r.id.equals(id))).go();
    if (row?.kind == EntryKind.savings) await _validateWallet();
  });

  @override
  Future<void> restoreEntry(LedgerEntry entry) => transaction(() async {
    final periodId = entry.periodId;
    if (periodId != null) {
      final period = await (select(
        periods,
      )..where((row) => row.id.equals(periodId))).getSingleOrNull();
      if (period == null ||
          civilDay(entry.at).isBefore(civilDay(DateTime.parse(period.start))) ||
          civilDay(entry.at).isAfter(
            BudgetPeriod.endDate(
              DateTime.parse(period.start),
              period.durationDays,
            ),
          )) {
        throw const FormatException(
          'The entry date is outside its budget period.',
        );
      }
    }
    await into(records)
        .insert(_record(entry, periodId), mode: InsertMode.insertOrIgnore);
    if (entry.kind.walletChange(1) != 0) await _validateWallet();
  });

  @override
  Future<int> addTag(String label) => transaction(() async {
    final name = label.trim();
    if (name.isEmpty) throw const FormatException('Enter a tag name.');
    final existing = (await select(tags).get())
        .where((tag) => tag.label.toLowerCase() == name.toLowerCase())
        .firstOrNull;
    if (existing?.archived == true) {
      await (update(tags)..where((r) => r.id.equals(existing!.id))).write(
        const TagsCompanion(archived: Value(false)),
      );
    }
    return existing?.id ??
        await into(tags).insert(TagsCompanion.insert(label: name));
  });

  String _localDate(DateTime value) =>
      civilDay(value).toIso8601String().split('T').first;
}
