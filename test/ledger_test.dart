import 'package:drift/native.dart';
import 'package:expense_tracker/features/ledger/data/ledger_database.dart';
import 'package:expense_tracker/features/ledger/domain/ledger.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('approved budget example through committed ledger entries', () async {
    final database = LedgerDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final firstDay = DateTime(2026, 6, 10, 12);
    final secondDay = DateTime(2026, 6, 11, 12);
    Future<void> start() => database.startPeriod(
      operationId: 'setup',
      name: 'setup',
      now: firstDay,
      allowance: 800000,
      fixedCosts: const [FixedCost('Rent', 200000)],
    );
    await start();
    await start();
    var ledger = await database.watch().first;
    expect(ledger.periods, hasLength(1));
    final period = ledger.periods.single;
    expect(period.end, DateTime.utc(2026, 7, 9));
    expect(
      DailyBudget.calculate(period, firstDay, ledger.entries).remaining,
      20000,
    );

    Future<void> log(
      String id,
      EntryKind kind,
      int amount,
      DateTime date, [
      int? tag,
    ]) => database.saveEntry(
      LedgerEntry(id: id, kind: kind, amount: amount, at: date, tagId: tag),
      secondDay,
    );

    await log(
      'food',
      EntryKind.purchase,
      12000,
      firstDay,
      ledger.tags.first.id,
    );
    await log('bus', EntryKind.purchase, 8000, firstDay, ledger.tags.last.id);
    await log('save', EntryKind.savings, 29000, secondDay);
    await log(
      'custom',
      EntryKind.purchase,
      5000,
      secondDay,
      await database.addTag('Books'),
    );
    ledger = await database.watch().first;
    final budget = DailyBudget.calculate(period, secondDay, ledger.entries);
    expect(budget.pool, 546000);
    expect(budget.remaining, 14000);
    expect(budget.saved, 29000);
    expect(budget.nextDay, 19500);
    final transfer = ledger.entries.firstWhere((entry) => entry.id == 'save');
    await database.deleteEntry(transfer.id);
    ledger = await database.watch().first;
    expect(
      DailyBudget.calculate(period, secondDay, ledger.entries).remaining,
      15000,
    );
    await database.restoreEntry(transfer);
    ledger = await database.watch().first;
    expect(
      DailyBudget.calculate(period, secondDay, ledger.entries).remaining,
      14000,
    );
    await expectLater(
      log(
        'future',
        EntryKind.savings,
        100,
        secondDay.add(const Duration(minutes: 1)),
      ),
      throwsFormatException,
    );
  });

  test(
    'a dated top-up preserves the window and a restart preserves history',
    () async {
      final database = LedgerDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final dayOne = DateTime(2026, 12, 15, 12);
      final dayTwo = DateTime(2026, 12, 16, 12);
      await database.startPeriod(
        operationId: 'first',
        name: 'first',
        now: dayOne,
        allowance: 300000,
        fixedCosts: const [],
      );
      final topUp = LedgerEntry(
        id: 'top-up',
        kind: EntryKind.topUp,
        amount: 29000,
        at: dayTwo,
      );
      await database.saveEntry(topUp, dayTwo);
      await database.saveEntry(topUp, dayTwo);
      var snapshot = await database.watch().first;
      final oldPeriod = snapshot.periods.single;
      expect(oldPeriod.end, DateTime.utc(2027, 1, 13));
      expect(
        DailyBudget.calculate(oldPeriod, dayOne, snapshot.entries).remaining,
        10000,
      );
      expect(
        DailyBudget.calculate(oldPeriod, dayTwo, snapshot.entries).pool,
        329000,
      );

      await database.startPeriod(
        operationId: 'second',
        name: 'second',
        now: dayTwo,
        allowance: 600000,
        fixedCosts: const [],
      );
      final transfer = LedgerEntry(
        id: 'transfer',
        kind: EntryKind.savings,
        amount: 30000,
        at: dayOne,
      );
      await database.saveEntry(transfer, dayTwo);
      snapshot = await database.watch().first;
      final active = snapshot.periodFor(dayTwo)!;
      expect(active.id, isNot(oldPeriod.id));
      expect(
        DailyBudget.calculate(active, dayTwo, snapshot.entries).pool,
        600000,
      );
      expect(
        DailyBudget.calculate(oldPeriod, dayOne, snapshot.entries).remaining,
        9000,
      );
      expect(
        DailyBudget.calculate(oldPeriod, dayTwo, snapshot.entries).pool,
        299000,
      );
    },
  );

  test(
    'budget deletion removes only records assigned to that budget',
    () async {
      final database = LedgerDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final now = DateTime(2026, 6, 10, 12);
      final dayBefore = now.subtract(const Duration(days: 1));
      Future<void> start(String id) => database.startPeriod(
        operationId: id,
        name: id,
        now: now,
        allowance: 800000,
        fixedCosts: const [FixedCost('Rent', 200000)],
      );
      await start('first');
      final before = await database.watch().first;
      final first = before.periods.single;
      Future<void> add(String id, EntryKind kind, DateTime date) =>
          database.saveEntry(
            LedgerEntry(
              id: id,
              kind: kind,
              amount: 1000,
              at: date,
              tagId: kind == EntryKind.purchase ? before.tags.first.id : null,
            ),
            now,
          );

      await add('old-purchase', EntryKind.purchase, now);
      await add('old-savings', EntryKind.savings, now);
      await add('old-top-up', EntryKind.topUp, now);
      await add('unassigned-purchase', EntryKind.purchase, dayBefore);
      await start('overlapping');
      await add('new-purchase', EntryKind.purchase, now);

      final overlapping = await database.watch().first;
      final firstDay = civilDay(now);
      final newest = overlapping.periodFor(now)!;
      final tag = before.tags.first.id;
      expect(
        overlapping.entriesOn(firstDay, first.id).map((entry) => entry.id),
        unorderedEquals(['old-purchase', 'old-savings', 'old-top-up']),
      );
      expect(overlapping.purchaseTotalOn(firstDay, first.id), 1000);
      expect(
        overlapping.entriesOn(firstDay, newest.id).single.id,
        'new-purchase',
      );
      expect(overlapping.tagTotalsFor(first.id)[tag], 1000);
      expect(overlapping.tagTotalsOn(firstDay)[tag], 2000);
      expect(overlapping.totalSaved, 1000);

      await database.deletePeriod(first.id);
      await database.deletePeriod(first.id);
      final after = await database.watch().first;
      expect(after.periods.single.id, isNot(first.id));
      expect(after.periods.single.fixedCosts.single.label, 'Rent');
      expect(
        after.entries.map((entry) => entry.id),
        unorderedEquals(['unassigned-purchase', 'new-purchase', 'old-savings']),
      );
      expect(after.tags.map((tag) => tag.id), before.tags.map((tag) => tag.id));
      expect(after.purchaseTotalOn(civilDay(dayBefore), null), 1000);
      expect(after.totalSaved, 1000);
    },
  );

  test(
    'schema upgrade preserves old budgets and entries when renamed',
    () async {
      final database = LedgerDatabase(
        NativeDatabase.memory(
          setup: (db) {
            db.execute("""
          CREATE TABLE periods (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            operation_id TEXT NOT NULL UNIQUE,
            start TEXT NOT NULL,
            allowance INTEGER NOT NULL
          );
          CREATE TABLE bills (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            period_id INTEGER NOT NULL REFERENCES periods(id),
            label TEXT NOT NULL,
            amount INTEGER NOT NULL
          );
          CREATE TABLE tags (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            label TEXT NOT NULL UNIQUE
          );
          CREATE TABLE records (
            id TEXT NOT NULL PRIMARY KEY,
            period_id INTEGER REFERENCES periods(id),
            tag_id INTEGER REFERENCES tags(id),
            timestamp TEXT NOT NULL,
            kind TEXT NOT NULL,
            amount INTEGER NOT NULL,
            note TEXT
          );
          INSERT INTO periods VALUES (7, 'legacy', '2026-06-10', 800000);
          INSERT INTO tags VALUES (1, 'Food');
          INSERT INTO bills VALUES (1, 7, 'Rent', 200000);
          INSERT INTO records VALUES (
            'purchase', 7, 1, '2026-06-10T12:00:00.000', 'purchase', 12000, NULL
          );
          PRAGMA user_version = 1;
        """);
          },
        ),
      );
      addTearDown(database.close);
      final before = await database.watch().first;
      expect(before.periods.single.name, isNull);
      expect(before.periods.single.durationDays, 30);
      await expectLater(
        database.updatePeriod(id: 7, name: '  ', durationDays: 30),
        throwsFormatException,
      );
      await database.updatePeriod(
        id: 7,
        name: ' Campus allowance ',
        durationDays: 30,
      );
      final after = await database.watch().first;
      final period = after.periods.single;
      expect(period.id, 7);
      expect(period.name, 'Campus allowance');
      expect(period.fixedCosts.single.label, 'Rent');
      expect(after.entries.single.periodId, 7);
      expect(
        DailyBudget.calculate(period, period.start, after.entries).remaining,
        8000,
      );
    },
  );

  test(
    'custom windows recalculate limits and keep recorded dates in range',
    () async {
      final database = LedgerDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final start = DateTime(2026, 12, 30, 12);
      final nextDay = DateTime(2026, 12, 31, 12);
      Future<void> create(int days) => database.startPeriod(
        operationId: 'custom',
        name: 'Holiday',
        now: start,
        allowance: 120000,
        fixedCosts: const [],
        durationDays: days,
      );
      await expectLater(create(0), throwsFormatException);
      await expectLater(create(999999999), throwsFormatException);
      await create(4);
      var ledger = await database.watch().first;
      final period = ledger.periods.single;
      expect(period.end, DateTime.utc(2027, 1, 2));
      expect(DailyBudget.calculate(period, start, []).opening, 30000);
      await expectLater(
        database.saveEntry(
          LedgerEntry(
            id: 'outside-selected-period',
            kind: EntryKind.purchase,
            amount: 1000,
            at: start.subtract(const Duration(days: 1)),
            periodId: period.id,
            tagId: ledger.tags.first.id,
          ),
          start,
        ),
        throwsFormatException,
      );
      final entry = LedgerEntry(
        id: 'purchase',
        kind: EntryKind.purchase,
        amount: 15000,
        at: nextDay,
        tagId: ledger.tags.first.id,
      );
      await database.saveEntry(entry, nextDay);
      Future<void> resize(int days) => database.updatePeriod(
        id: period.id,
        name: 'Holiday',
        durationDays: days,
      );
      await expectLater(resize(1), throwsFormatException);
      expect((await database.watch().first).periods.single.durationDays, 4);
      await resize(2);
      ledger = await database.watch().first;
      final shortened = ledger.periods.single;
      final finalDay = DailyBudget.calculate(
        shortened,
        nextDay,
        ledger.entries,
      );
      expect(shortened.end, civilDay(nextDay));
      expect(finalDay.daysLeft, 1);
      expect(finalDay.remaining, 105000);
      expect(finalDay.nextDay, isNull);
      expect(ledger.entries.single.periodId, period.id);

      await resize(6);
      ledger = await database.watch().first;
      final extended = ledger.periods.single;
      expect(extended.end, DateTime.utc(2027, 1, 4));
      expect(
        DailyBudget.calculate(extended, nextDay, ledger.entries).remaining,
        9000,
      );

      final savedEntry = ledger.entries.single;
      await database.deleteEntry(savedEntry.id);
      await resize(1);
      await expectLater(
        database.restoreEntry(savedEntry),
        throwsFormatException,
      );
      ledger = await database.watch().first;
      expect(ledger.periods.single.end, civilDay(start));
      expect(ledger.entries, isEmpty);
    },
  );

  test('paise, negative balances, and the last day use integer math', () {
    expect(parsePaise('200.03'), 20003);
    expect(parsePaise('200.003'), isNull);
    final start = DateTime(2026, 12, 15);
    final period = BudgetPeriod(1, start, 10001, const []);
    expect(period.end, DateTime.utc(2027, 1, 13));
    final finalDay = DailyBudget.calculate(period, period.end, [
      LedgerEntry(
        id: 'x',
        kind: EntryKind.purchase,
        amount: 10104,
        at: start,
        periodId: 1,
        tagId: 1,
      ),
    ]);
    expect(finalDay.remaining, -103);
    expect(finalDay.nextDay, isNull);
  });
}
