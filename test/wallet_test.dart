import 'package:drift/native.dart';
import 'package:expense_tracker/features/ledger/data/ledger_database.dart';
import 'package:expense_tracker/features/ledger/domain/ledger.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late LedgerDatabase db;
  final now = DateTime.now();
  final yesterday = now.subtract(const Duration(days: 1));
  Future<BudgetPeriod> budget(String name, DateTime start, int days) async {
    await db.startPeriod(
      operationId: name,
      name: name,
      now: start,
      allowance: 90000,
      fixedCosts: [],
      durationDays: days,
    );
    return (await db.watch().first).periods.last;
  }

  Future<void> movement(
    String id,
    EntryKind kind,
    int amount,
    DateTime at, [
    int? period,
  ]) => db.saveEntry(
    LedgerEntry(id: id, kind: kind, amount: amount, at: at, periodId: period),
    now,
  );
  setUp(() => db = LedgerDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());
  test(
    'net removal and insufficient wallet reset preserve shared history',
    () async {
      final a = await budget('A', yesterday, 4);
      final b = await budget('B', yesterday, 4);
      await movement('a', EntryKind.savings, 70000, yesterday, a.id);
      await movement('b', EntryKind.savings, 20000, yesterday, b.id);
      await movement('return', EntryKind.savingsReturn, 20000, now, a.id);
      final preview = (await db.watch().first).preview(a.id);
      expect(preview.net, 50000);
      await movement('spend', EntryKind.withdrawal, 40000, now);
      await expectLater(
        db.deletePeriod(a.id, preview: preview, removeSavings: true),
        throwsFormatException,
      );
      final refreshed = (await db.watch().first).preview(a.id);
      expect(refreshed.deduction, 30000);
      await db.deletePeriod(a.id, preview: refreshed, removeSavings: true);
      final ledger = await db.watch().first;
      expect(ledger.totalSaved, 0);
      expect(
        ledger.entries.where((e) => e.formerPeriodName == 'A'),
        hasLength(3),
      );
      expect(ledger.preview(b.id).contributions, 20000);
      expect(ledger.periods.single.id, b.id);
    },
  );
  test('returns require now and an active destination, withdrawals need only funds', () async {
    final ended = await budget('ended', yesterday, 1);
    final active = await budget('active', now, 3);
    final future = await budget('future', now.add(const Duration(days: 2)), 3);
    await movement('fund', EntryKind.savings, 10000, yesterday, ended.id);
    for (final p in [ended, future]) {
      await expectLater(
        movement('return', EntryKind.savingsReturn, 2000, now, p.id),
        throwsFormatException,
      );
    }
    await expectLater(
      movement('return', EntryKind.savingsReturn, 2000, yesterday, active.id),
      throwsFormatException,
    );
    await db.deletePeriod(ended.id);
    await db.deletePeriod(active.id);
    await movement('use', EntryKind.withdrawal, 8000, now);
    await expectLater(
      movement('too-much', EntryKind.withdrawal, 2001, now),
      throwsFormatException,
    );
    expect((await db.watch().first).totalSaved, 2000);
  });
  test('accepted final-day surplus is posted once after expiry', () async {
    final p = await budget('final', yesterday, 1);
    final offer = (await db.watch().first).surplus(p, now)!;
    await db.settleSurplus(p.id, offer.day, offer.amount, save: true);
    await expectLater(
      db.settleSurplus(p.id, offer.day, offer.amount, save: true),
      throwsFormatException,
    );
    final ledger = await db.watch().first;
    expect(ledger.totalSaved, 90000);
    expect(ledger.surplus(ledger.periods.single, now), isNull);
    expect(civilDay(ledger.entries.single.at), civilDay(now));
  });
  test(
    'historical purchases keep explicit owners and archived labels',
    () async {
      final a = await budget('First', yesterday, 3);
      final b = await budget('Second', yesterday, 3);
      final tag = await db.addTag('Books');
      LedgerEntry purchase(String id, int amount, int? owner) => LedgerEntry(
        id: id,
        kind: EntryKind.purchase,
        amount: amount,
        at: yesterday,
        tagId: tag,
        periodId: owner,
      );
      await db.saveEntry(
        purchase('p', 36000, a.id),
        now,
        explicitDestination: true,
      );
      await db.saveEntry(
        purchase('unassigned', 2000, null),
        now,
        explicitDestination: true,
      );
      await db.archiveTag(tag);
      await expectLater(
        db.saveEntry(purchase('new', 1, b.id), now),
        throwsFormatException,
      );
      await db.saveEntry(
        purchase('p', 40000, a.id),
        now,
        explicitDestination: true,
      );
      final ledger = await db.watch().first;
      expect(ledger.tags.singleWhere((t) => t.id == tag).archived, isTrue);
      expect(ledger.tagLabel(tag), 'Books');
      expect(
        ledger.entriesOn(civilDay(yesterday), null).single.id,
        'unassigned',
      );
      expect(
        DailyBudget.calculate(a, now, ledger.entriesFor(a.id)).opening,
        25000,
      );
      expect(
        DailyBudget.calculate(b, now, ledger.entriesFor(b.id)).opening,
        45000,
      );
      await db.deleteEntry('p');
      await db.restoreEntry(purchase('p', 40000, a.id));
      expect((await db.watch().first).entriesFor(a.id).single.tagId, tag);
    },
  );
  test(
    'missed surplus offers cannot transfer the same carryover twice',
    () async {
      final start = now.subtract(const Duration(days: 3));
      final p = await budget('Missed days', start, 3);
      for (var i = 0; i < 3; i++) {
        final ledger = await db.watch().first;
        final offer = ledger.surplus(ledger.periods.single, now)!;
        expect(offer.amount, 30000);
        await db.settleSurplus(p.id, offer.day, offer.amount, save: true);
      }
      final ledger = await db.watch().first;
      expect(ledger.totalSaved, 90000);
      expect(ledger.surplus(ledger.periods.single, now), isNull);
    },
  );
  test(
    'removal deducts only the net and keeps the other budget funded',
    () async {
      final a = await budget('A', yesterday, 4);
      final b = await budget('B', yesterday, 4);
      await movement('from-a', EntryKind.savings, 70000, yesterday, a.id);
      await movement('from-b', EntryKind.savings, 30000, yesterday, b.id);
      await movement('to-a', EntryKind.savingsReturn, 20000, now, a.id);
      final preview = (await db.watch().first).preview(a.id);
      expect(preview, (contributions: 70000, returns: 20000, balance: 80000));
      await db.deletePeriod(a.id, preview: preview, removeSavings: true);
      await db.deletePeriod(a.id, preview: preview, removeSavings: true);
      final after = await db.watch().first;
      expect(after.totalSaved, 30000);
      expect(after.preview(b.id).net, 30000);
      expect(after.entriesOn(civilDay(yesterday), null), isEmpty);
    },
  );
}
