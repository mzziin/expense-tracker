import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../domain/ledger.dart';

part 'ledger_database.g.dart';

class Periods extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get operationId => text().unique()();
  TextColumn get start => text()();
  TextColumn get name => text().nullable()();
  IntColumn get allowance => integer()();
}

class Bills extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get periodId => integer().references(Periods, #id)();
  TextColumn get label => text()();
  IntColumn get amount => integer()();
}

class Tags extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get label => text().unique()();
}

@TableIndex(name: 'records_by_date', columns: {#timestamp})
@TableIndex(name: 'records_by_period_date', columns: {#periodId, #timestamp})
class Records extends Table {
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

@DriftDatabase(tables: [Periods, Bills, Tags, Records])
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
  int get schemaVersion => 2;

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
      if (from < 2) await m.addColumn(periods, periods.name);
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  @override
  Stream<Ledger> watch() =>
      customSelect(
        'SELECT 1',
        readsFrom: {periods, bills, tags, records},
      ).watch().asyncMap(
        (_) => transaction(() async {
          final budgetPeriods = await _loadPeriods();
          final expenseTags = await select(tags).get();
          final rows = await (select(
            records,
          )..orderBy([(r) => OrderingTerm.desc(r.timestamp)])).get();
          return Ledger(
            budgetPeriods,
            expenseTags.map((tag) => ExpenseTag(tag.id, tag.label)).toList(),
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
                  ),
                )
                .toList(),
          );
        }),
      );

  Future<List<BudgetPeriod>> _loadPeriods() async {
    final costs = await select(bills).get();
    return (await select(periods).get())
        .map(
          (row) => BudgetPeriod(
            row.id,
            DateTime.parse(row.start),
            row.allowance,
            costs
                .where((cost) => cost.periodId == row.id)
                .map((cost) => FixedCost(cost.label, cost.amount))
                .toList(),
            name: row.name,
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
  }) => transaction(() async {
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
  Future<void> renamePeriod(int id, String name) async {
    final updated = await (update(periods)..where((row) => row.id.equals(id)))
        .write(PeriodsCompanion(name: Value(_budgetName(name))));
    if (updated == 0) {
      throw const FormatException('This budget no longer exists.');
    }
  }

  String _budgetName(String value) {
    final name = value.trim();
    if (name.isEmpty) throw const FormatException('Enter a budget name.');
    return name;
  }

  @override
  Future<void> deletePeriod(int id) => transaction(() async {
    await (delete(records)..where((row) => row.periodId.equals(id))).go();
    await (delete(bills)..where((row) => row.periodId.equals(id))).go();
    await (delete(periods)..where((row) => row.id.equals(id))).go();
  });

  @override
  Future<void> saveEntry(LedgerEntry entry, DateTime now) => transaction(
    () async {
      entry.validate(now);
      final snapshot = Ledger(await _loadPeriods(), const [], const []);
      final prior = await (select(
        records,
      )..where((r) => r.id.equals(entry.id))).getSingleOrNull();
      final oldPeriodId = prior?.periodId;
      final previous = snapshot.periods
          .where((period) => period.id == oldPeriodId)
          .firstOrNull;
      final periodId = entry.kind == EntryKind.topUp
          ? prior?.periodId ?? snapshot.periodFor(now)?.id
          : previous != null && previous.covers(entry.at)
          ? previous.id
          : snapshot.periodFor(entry.at)?.id;
      if (entry.kind == EntryKind.topUp &&
          (periodId == null || civilDay(entry.at) != civilDay(now))) {
        throw const FormatException('Start an active budget to add a top-up.');
      }
      await into(records).insertOnConflictUpdate(_record(entry, periodId));
    },
  );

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
  Future<void> deleteEntry(String id) async {
    await (delete(records)..where((row) => row.id.equals(id))).go();
  }

  @override
  Future<void> restoreEntry(LedgerEntry entry) async {
    await into(
      records,
    ).insert(_record(entry, entry.periodId), mode: InsertMode.insertOrIgnore);
  }

  @override
  Future<int> addTag(String label) => transaction(() async {
    final name = label.trim();
    if (name.isEmpty) throw const FormatException('Enter a tag name.');
    final existing = (await select(tags).get())
        .where((tag) => tag.label.toLowerCase() == name.toLowerCase())
        .firstOrNull;
    return existing?.id ??
        await into(tags).insert(TagsCompanion.insert(label: name));
  });

  String _localDate(DateTime value) =>
      civilDay(value).toIso8601String().split('T').first;
}
