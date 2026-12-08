enum EntryKind { purchase, savings, topUp }

DateTime civilDay(DateTime value) =>
    DateTime.utc(value.year, value.month, value.day);

class BudgetPeriod {
  const BudgetPeriod(
    this.id,
    this.start,
    this.allowance,
    this.fixedCosts, {
    this.name,
    this.durationDays = defaultDurationDays,
  });

  final int id;
  final DateTime start;
  final int allowance;
  final List<FixedCost> fixedCosts;
  final String? name;
  final int durationDays;

  static const defaultDurationDays = 30;

  static bool validDuration(DateTime start, int days) =>
      days > 0 &&
      days <= DateTime.utc(9999, 12, 31).difference(civilDay(start)).inDays + 1;

  static DateTime endDate(DateTime start, int days) =>
      civilDay(start).add(Duration(days: days - 1));

  DateTime get end => endDate(start, durationDays);

  bool covers(DateTime date) {
    final day = civilDay(date);
    return !day.isBefore(civilDay(start)) && !day.isAfter(end);
  }
}

class FixedCost {
  const FixedCost(this.label, this.amount);
  final String label;
  final int amount;
}

class ExpenseTag {
  const ExpenseTag(this.id, this.label);
  final int id;
  final String label;
}

class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.kind,
    required this.amount,
    required this.at,
    this.periodId,
    this.tagId,
    this.note,
  });

  final String id;
  final EntryKind kind;
  final int amount;
  final DateTime at;
  final int? periodId;
  final int? tagId;
  final String? note;

  void validate(DateTime now) {
    if (amount <= 0) throw const FormatException('Enter a positive amount.');
    if (at.isAfter(now)) {
      throw const FormatException('Choose a date and time up to now.');
    }
    if (kind == EntryKind.purchase && tagId == null) {
      throw const FormatException('Choose an expense tag.');
    }
  }
}

class Ledger {
  const Ledger(this.periods, this.tags, this.entries);

  final List<BudgetPeriod> periods;
  final List<ExpenseTag> tags;
  final List<LedgerEntry> entries;

  BudgetPeriod? periodFor(DateTime date) {
    BudgetPeriod? selected;
    for (final period in periods.where((period) => period.covers(date))) {
      if (selected == null ||
          period.start.isAfter(selected.start) ||
          (period.start == selected.start && period.id > selected.id)) {
        selected = period;
      }
    }
    return selected;
  }
}

class DailyBudget {
  const DailyBudget(
    this.daysLeft,
    this.opening,
    this.remaining,
    this.pool,
    this.saved,
  );

  final int daysLeft;
  final int opening;
  final int remaining;
  final int pool;
  final int saved;

  int? get nextDay => daysLeft > 1 ? pool ~/ (daysLeft - 1) : null;

  factory DailyBudget.calculate(
    BudgetPeriod period,
    DateTime date,
    Iterable<LedgerEntry> entries,
  ) {
    if (!period.covers(date)) throw ArgumentError.value(date, 'date');
    final day = civilDay(date);
    final days = period.end.difference(day).inDays + 1;
    var pool =
        period.allowance -
        period.fixedCosts.fold<int>(0, (total, cost) => total + cost.amount);
    var spentToday = 0;
    var saved = 0;
    for (final entry in entries.where((entry) => entry.periodId == period.id)) {
      final entryDay = civilDay(entry.at);
      if (entryDay.isAfter(day)) continue;
      switch (entry.kind) {
        case EntryKind.purchase:
          if (entryDay == day) {
            spentToday += entry.amount;
          } else {
            pool -= entry.amount;
          }
        case EntryKind.savings:
          saved += entry.amount;
          pool -= entry.amount;
        case EntryKind.topUp:
          pool += entry.amount;
      }
    }
    final opening = pool ~/ days;
    return DailyBudget(
      days,
      opening,
      opening - spentToday,
      pool - spentToday,
      saved,
    );
  }
}

abstract interface class LedgerRepository {
  Stream<Ledger> watch();

  Future<void> startPeriod({
    required String operationId,
    required String name,
    required DateTime now,
    required int allowance,
    required List<FixedCost> fixedCosts,
    int durationDays = BudgetPeriod.defaultDurationDays,
  });

  Future<void> updatePeriod({
    required int id,
    required String name,
    required int durationDays,
  });
  Future<void> deletePeriod(int id);
  Future<void> saveEntry(LedgerEntry entry, DateTime now);
  Future<void> deleteEntry(String id);
  Future<void> restoreEntry(LedgerEntry entry);
  Future<int> addTag(String label);
}

int? parsePaise(String input) {
  final match = RegExp(r'^([0-9]{1,9})(?:\.([0-9]{0,2}))?$').firstMatch(input);
  if (match == null) return null;
  return int.parse(match[1]!) * 100 +
      int.parse((match[2] ?? '').padRight(2, '0'));
}
