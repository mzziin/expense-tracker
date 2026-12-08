enum EntryKind {
  purchase,
  savings,
  topUp,
  savingsReturn,
  withdrawal,
  walletAdjustment,
}

DateTime civilDay(DateTime value) =>
    DateTime.utc(value.year, value.month, value.day);

extension WalletEffect on EntryKind {
  int walletChange(int amount) => switch (this) {
    EntryKind.savings => amount,
    EntryKind.savingsReturn ||
    EntryKind.withdrawal ||
    EntryKind.walletAdjustment => -amount,
    _ => 0,
  };
}

class BudgetPeriod {
  const BudgetPeriod(
    this.id,
    this.start,
    this.allowance,
    this.fixedCosts, {
    this.name,
    this.surplusFrom,
    this.reviewedDays = const {},
    this.durationDays = defaultDurationDays,
  });

  final int id;
  final DateTime start;
  final int allowance;
  final List<FixedCost> fixedCosts;
  final String? name;
  final DateTime? surplusFrom;
  final Set<DateTime> reviewedDays;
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
  const ExpenseTag(this.id, this.label, {this.archived = false});
  final bool archived;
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
    this.formerPeriodName,
  });

  final String id;
  final EntryKind kind;
  final int amount;
  final DateTime at;
  final int? periodId;
  final int? tagId;
  final String? note;
  final String? formerPeriodName;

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
  Ledger(this.periods, this.tags, this.entries);

  final List<BudgetPeriod> periods;
  final List<ExpenseTag> tags;
  final List<LedgerEntry> entries;

  final _offers = <(int, DateTime), ({DateTime day, int amount})?>{};
  late final _labels = {for (final tag in tags) tag.id: tag.label};
  late final _index = _LedgerIndex(entries);

  String? tagLabel(int? id) => _labels[id];
  int get totalSaved => _index.totalSaved;
  Iterable<LedgerEntry> entriesFor(int periodId) =>
      _index.byPeriod[periodId] ?? const [];
  List<LedgerEntry> entriesOn(DateTime day, int? periodId) =>
      _index.byDay[(day, periodId)] ?? const [];
  int purchaseTotalOn(DateTime day, int? periodId) =>
      _index.purchases[(day, periodId)] ?? 0;
  Map<int, int> tagTotalsFor(int periodId) =>
      _index.tagsByPeriod[periodId] ?? const {};
  Map<int, int> tagTotalsOn(DateTime day) => _index.tagsByDay[day] ?? const {};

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

// Index a snapshot once so date and category changes don't rescan its history.
class _LedgerIndex {
  _LedgerIndex(List<LedgerEntry> entries) {
    for (final entry in entries) {
      totalSaved += entry.kind.walletChange(entry.amount);
      if (entry.formerPeriodName != null ||
          entry.kind == EntryKind.withdrawal ||
          entry.kind == EntryKind.walletAdjustment) {
        continue;
      }
      final day = civilDay(entry.at);
      final period = entry.periodId;
      final key = (day, period);
      (byDay[key] ??= []).add(entry);
      if (period != null) (byPeriod[period] ??= []).add(entry);
      if (entry.kind == EntryKind.purchase) {
        purchases.update(
          key,
          (amount) => amount + entry.amount,
          ifAbsent: () => entry.amount,
        );
      }
      final tag = entry.tagId;
      if (tag != null) {
        _addTagTotal(tagsByDay[day] ??= {}, tag, entry.amount);
        if (period != null) {
          _addTagTotal(tagsByPeriod[period] ??= {}, tag, entry.amount);
        }
      }
    }
  }

  final byPeriod = <int, List<LedgerEntry>>{};
  final byDay = <(DateTime, int?), List<LedgerEntry>>{};
  final purchases = <(DateTime, int?), int>{};
  final tagsByPeriod = <int, Map<int, int>>{};
  final tagsByDay = <DateTime, Map<int, int>>{};
  int totalSaved = 0;

  void _addTagTotal(Map<int, int> totals, int tag, int amount) {
    totals.update(tag, (total) => total + amount, ifAbsent: () => amount);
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
        case EntryKind.withdrawal:
        case EntryKind.walletAdjustment:
          break;
        case EntryKind.savingsReturn:
          saved -= entry.amount;
          pool += entry.amount;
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
  Future<void> deletePeriod(
    int id, {
    WalletPreview? preview,
    bool removeSavings = false,
  });
  Future<void> archiveTag(int id);
  Future<void> settleSurplus(
    int id,
    DateTime day,
    int expected, {
    required bool save,
    bool keepAll = false,
  });

  Future<void> saveEntry(
    LedgerEntry entry,
    DateTime now, {
    bool explicitDestination = false,
  });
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

typedef WalletPreview = ({int contributions, int returns, int balance});

extension WalletPreviewAmounts on WalletPreview {
  int get net => (contributions - returns).clamp(0, contributions);
  int get deduction => net.clamp(0, balance);
}

extension BudgetHistory on Ledger {
  int settledAfterEnd(BudgetPeriod period) => entriesFor(period.id)
      .where(
        (e) =>
            e.kind == EntryKind.savings && civilDay(e.at).isAfter(period.end),
      )
      .fold<int>(0, (sum, e) => sum + e.amount);
  WalletPreview preview(int id) {
    var contributions = 0;
    var returns = 0;
    for (final e in entriesFor(id)) {
      if (e.kind == EntryKind.savings) contributions += e.amount;
      if (e.kind == EntryKind.savingsReturn) returns += e.amount;
    }
    return (
      contributions: contributions,
      returns: returns,
      balance: totalSaved,
    );
  }

  ({DateTime day, int amount})? surplus(BudgetPeriod period, DateTime now) {
    final today = civilDay(now);
    final key = (period.id, today);
    if (!_offers.containsKey(key)) {
      _offers[key] = _computeSurplus(period, today);
    }
    return _offers[key];
  }

  ({DateTime day, int amount})? _computeSurplus(
    BudgetPeriod period,
    DateTime today,
  ) {
    final end = today.isAfter(period.end) ? period.end : today;
    if (!period.covers(end)) return null;
    final entries = entriesFor(period.id);
    final available =
        DailyBudget.calculate(period, end, entries).pool -
        settledAfterEnd(period);
    if (available <= 0) return null;
    var day = civilDay(period.surplusFrom ?? period.start);
    if (day.isBefore(civilDay(period.start))) day = civilDay(period.start);
    // For eligibility, reserve earlier accepted offers after their source day.
    // Their actual wallet and budget effects still use the acceptance timestamp.
    if (!day.isBefore(today) || day.isAfter(end)) return null;
    var pool =
        period.allowance -
        period.fixedCosts.fold<int>(0, (sum, bill) => sum + bill.amount);
    final adjustments = <DateTime, int>{};
    final purchases = <DateTime, int>{};
    for (final entry in entries) {
      final date = entry.id.startsWith('surplus:')
          ? civilDay(DateTime.parse(entry.id.split(':').last))
                .add(const Duration(days: 1))
          : civilDay(entry.at);
      final change = switch (entry.kind) {
        EntryKind.purchase || EntryKind.savings => -entry.amount,
        EntryKind.topUp || EntryKind.savingsReturn => entry.amount,
        _ => 0,
      };
      if (date.isBefore(day)) {
        pool += change;
      } else if (entry.kind == EntryKind.purchase) {
        purchases[date] = (purchases[date] ?? 0) + entry.amount;
      } else {
        adjustments[date] = (adjustments[date] ?? 0) + change;
      }
    }
    while (day.isBefore(today) && !day.isAfter(end)) {
      pool += adjustments[day] ?? 0;
      final spent = purchases[day] ?? 0;
      final remaining = pool ~/ (period.end.difference(day).inDays + 1) - spent;
      pool -= spent;
      if (remaining > 0 && !period.reviewedDays.contains(day)) {
        return (day: day, amount: remaining.clamp(0, available));
      }
      day = day.add(const Duration(days: 1));
    }
    return null;
  }
}
