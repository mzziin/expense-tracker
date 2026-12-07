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

      await database.deletePeriod(first.id);
      await database.deletePeriod(first.id);
      final after = await database.watch().first;
      expect(after.periods.single.id, isNot(first.id));
      expect(after.periods.single.fixedCosts.single.label, 'Rent');
      expect(
        after.entries.map((entry) => entry.id),
        unorderedEquals(['unassigned-purchase', 'new-purchase']),
      );
      expect(after.tags.map((tag) => tag.id), before.tags.map((tag) => tag.id));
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
