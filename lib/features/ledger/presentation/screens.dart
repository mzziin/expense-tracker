import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import 'ledger_providers.dart';
import '../../../design/expense_theme.dart';
import '../../../design/expense_motion.dart';
import '../domain/ledger.dart';
import 'entry_sheet.dart';
import 'balance_card.dart';
import 'budget_duration_field.dart';
import 'budget_editor_dialog.dart';
import 'name_dialog.dart';

String money(int paise) {
  final absolute = paise.abs();
  final rupees = NumberFormat.decimalPattern('en_IN').format(absolute ~/ 100);
  final fraction = absolute % 100;
  return '${paise < 0 ? '−' : ''}₹$rupees'
      '${fraction == 0 ? '' : '.${fraction.toString().padLeft(2, '0')}'}';
}

String _budgetTitle(BudgetPeriod period) =>
    period.name ?? 'Budget from ${DateFormat.yMMMd().format(period.start)}';

void showFailure(BuildContext context, Object error) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        error is FormatException ? error.message : 'Could not save. Try again.',
      ),
    ),
  );
}

class Dashboard extends ConsumerStatefulWidget {
  const Dashboard({super.key});

  @override
  ConsumerState<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends ConsumerState<Dashboard>
    with WidgetsBindingObserver {
  DateTime today = civilDay(DateTime.now());
  DateTime selected = civilDay(DateTime.now());
  Timer? midnight;
  int? tag;
  int? lastTag;
  int? historyPeriod;
  bool deletingBudget = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleMidnight();
  }

  void _scheduleMidnight() {
    midnight?.cancel();
    final now = DateTime.now();
    final next = DateTime(now.year, now.month, now.day + 1);
    midnight = Timer(next.difference(now), _refreshToday);
  }

  void _refreshToday() {
    final current = civilDay(DateTime.now());
    if (current != today) {
      setState(() {
        if (selected == today) selected = current;
        today = current;
      });
    }
    _scheduleMidnight();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshToday();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    midnight?.cancel();
    super.dispose();
  }

  Future<void> _add(
    Ledger ledger, {
    LedgerEntry? entry,
    EntryKind? kind,
  }) async {
    final usedTag = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      sheetAnimationStyle: ExpenseMotion.overlay(context),
      builder: (_) => EntrySheet(
        tags: ledger.tags,
        date: selected,
        initialTag: tag ?? lastTag ?? ledger.tags.firstOrNull?.id,
        entry: entry,
        kind: kind,
      ),
    );
    if (usedTag != null && mounted) setState(() => lastTag = usedTag);
  }

  Future<void> _addCategory() async {
    final name = await showCategoryNameDialog(context);
    if (name == null || !mounted) return;
    try {
      await ref.read(repositoryProvider).addTag(name);
    } catch (error) {
      if (mounted) showFailure(context, error);
    }
  }

  Future<void> _editBudget(BudgetPeriod period) async {
    final repository = ref.read(repositoryProvider);
    final days = await showBudgetEditor(
      context,
      period,
      _budgetTitle(period),
      (name, durationDays) => repository.updatePeriod(
        id: period.id,
        name: name,
        durationDays: durationDays,
      ),
    );
    if (!mounted || days == null) return;
    final end = BudgetPeriod.endDate(period.start, days);
    setState(() {
      if (end.isBefore(today)) historyPeriod = period.id;
      if (selected.isAfter(end) &&
          (period.covers(selected) || selected == today)) {
        selected = end;
      }
    });
  }

  Future<void> _deleteBudget(BudgetPeriod period) async {
    final confirmed = await showDialog<bool>(
      context: context,
      animationStyle: ExpenseMotion.overlay(context),
      builder: (context) => AlertDialog(
        title: const Text('Delete budget?'),
        content: Text(
          'Delete “${_budgetTitle(period)}” from ${DateFormat.yMMMd().format(period.start)} '
          'to ${DateFormat.yMMMd().format(period.end)}? This permanently '
          'deletes its expenses, Savings transfers, top-ups and fixed costs.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete budget'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => deletingBudget = true);
    try {
      await ref.read(repositoryProvider).deletePeriod(period.id);
      if (!mounted) return;
      setState(() {
        if (historyPeriod == period.id || historyPeriod == null) {
          historyPeriod = null;
          selected = today;
        }
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Budget deleted')));
    } catch (error) {
      if (mounted) showFailure(context, error);
    } finally {
      if (mounted) setState(() => deletingBudget = false);
    }
  }

  Future<void> _remove(LedgerEntry entry) async {
    final repository = ref.read(repositoryProvider);
    try {
      await repository.deleteEntry(entry.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Entry deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              try {
                await repository.restoreEntry(entry);
              } catch (error) {
                if (mounted) showFailure(context, error);
              }
            },
          ),
        ),
      );
    } catch (error) {
      if (mounted) showFailure(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(ledgerProvider);
    final ledger = data.asData?.value;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const CircleAvatar(
              radius: 17,
              backgroundColor: ExpenseColors.sky,
              child: Icon(
                Icons.account_balance_wallet_outlined,
                color: ExpenseColors.ink,
                size: 19,
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                'Expense Tracker',
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Start a budget',
            onPressed: () => context.push('/setup'),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      floatingActionButton: ledger == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _add(ledger),
              label: const Text('Add expense'),
              icon: const Icon(Icons.add),
            ),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: FilledButton(
            onPressed: () {
              ref.invalidate(repositoryProvider);
              ref.invalidate(ledgerProvider);
            },
            child: const Text('Couldn’t open ledger · Retry'),
          ),
        ),
        data: _content,
      ),
    );
  }

  Widget _content(Ledger ledger) {
    final active = ledger.periodFor(today);
    final chosenPeriod = ledger.periods
        .where((item) => item.id == historyPeriod)
        .firstOrNull;
    final balancePeriod = chosenPeriod ?? active;
    final balanceDay = balancePeriod != null && today.isAfter(balancePeriod.end)
        ? balancePeriod.end
        : today;
    final budget = balancePeriod == null
        ? null
        : DailyBudget.calculate(balancePeriod, balanceDay, ledger.entries);
    final period = chosenPeriod ?? ledger.periodFor(selected);
    final dateBudget = period != null && period.covers(selected)
        ? DailyBudget.calculate(period, selected, ledger.entries)
        : null;
    final lookupPeriod = dateBudget == null
        ? ledger.periodFor(selected)
        : period;
    final entries = ledger.entries
        .where(
          (item) =>
              civilDay(item.at) == selected &&
              item.periodId == lookupPeriod?.id,
        )
        .toList();
    final dailyTotal = entries
        .where((item) => item.kind == EntryKind.purchase)
        .fold(0, (sum, item) => sum + item.amount);
    final matching = entries
        .where((item) => tag == null || item.tagId == tag)
        .toList();
    final filteredTotal = matching.fold(0, (sum, item) => sum + item.amount);
    final saved = ledger.entries
        .where((item) => item.kind == EntryKind.savings)
        .fold(0, (sum, item) => sum + item.amount);
    final dailySpending = List<int>.filled(7, 0);
    for (final entry in ledger.entries) {
      if (entry.kind != EntryKind.purchase ||
          entry.periodId != balancePeriod?.id) {
        continue;
      }
      final age = balanceDay.difference(civilDay(entry.at)).inDays;
      if (age >= 0 && age < 7) dailySpending[6 - age] += entry.amount;
    }
    final color = budget == null || budget.remaining > budget.opening ~/ 4
        ? ExpenseColors.ink
        : budget.remaining < 0
        ? ExpenseColors.overspent
        : ExpenseColors.low;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            ExpenseSpace.inset,
            ExpenseSpace.gap,
            ExpenseSpace.inset,
            108,
          ),
          children: [
            BalanceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (balancePeriod != null)
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _budgetTitle(balancePeriod),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Edit budget',
                          onPressed: deletingBudget
                              ? null
                              : () => _editBudget(balancePeriod),
                          icon: const Icon(Icons.edit_outlined, size: 20),
                        ),
                      ],
                    ),
                  Text(
                    DateFormat('EEE, MMM d').format(balanceDay).toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11,
                      letterSpacing: 1.6,
                      color: ExpenseColors.muted,
                    ),
                  ),
                  const SizedBox(height: ExpenseSpace.section),
                  Text(
                    balanceDay == today
                        ? 'Today’s Remaining Budget'
                        : 'Remaining Budget on ${DateFormat.MMMd().format(balanceDay)}',
                    style: const TextStyle(color: ExpenseColors.ink),
                  ),
                  if (budget == null) ...[
                    const BalanceAmount('₹—'),
                    const SizedBox(height: ExpenseSpace.gap),
                    FilledButton(
                      onPressed: () => context.push('/setup'),
                      style: FilledButton.styleFrom(
                        backgroundColor: ExpenseColors.ink,
                        foregroundColor: ExpenseColors.surface,
                      ),
                      child: const Text('Start budget'),
                    ),
                  ] else ...[
                    const SizedBox(height: 8),
                    MotionSwap(
                      child: BalanceAmount(
                        money(budget.remaining),
                        key: ValueKey(budget.remaining),
                        color: budget.remaining < 0 ? color : null,
                        semanticsLabel: budget.remaining < 0
                            ? '${money(-budget.remaining)} over'
                            : null,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TweenAnimationBuilder<double>(
                      tween: Tween(
                        end: budget.opening > 0
                            ? (budget.remaining / budget.opening).clamp(
                                0.0,
                                1.0,
                              )
                            : 0,
                      ),
                      duration: ExpenseMotion.duration(
                        context,
                        ExpenseMotion.change,
                      ),
                      curve: ExpenseMotion.ease,
                      builder: (context, value, _) => LinearProgressIndicator(
                        value: value,
                        borderRadius: BorderRadius.circular(8),
                        color: color,
                        backgroundColor: ExpenseColors.track,
                        semanticsLabel: 'Share of the daily budget remaining',
                      ),
                    ),
                    if (dailySpending.any((total) => total > 0)) ...[
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Daily spending · last 7 days',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                          for (var index = 0; index < 7; index++)
                            Tooltip(
                              message:
                                  '${DateFormat.MMMd().format(balanceDay.subtract(Duration(days: 6 - index)))} · ${money(dailySpending[index])}',
                              child: SizedBox(
                                width: 13,
                                height: 28,
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Container(
                                    width: 8,
                                    height:
                                        2 +
                                        26 *
                                            dailySpending[index] /
                                            dailySpending.reduce(
                                              (a, b) => a > b ? a : b,
                                            ),
                                    decoration: BoxDecoration(
                                      color: ExpenseColors.ink,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: ExpenseSpace.section),
                    Wrap(
                      spacing: 20,
                      runSpacing: 8,
                      children: [
                        Text('${money(budget.pool)} spendable'),
                        Text(
                          balanceDay == today
                              ? '${budget.daysLeft} ${budget.daysLeft == 1 ? 'day' : 'days'} left'
                              : 'Period ended',
                        ),
                        Text(
                          'Ends ${DateFormat.yMMMd().format(balancePeriod!.end)}',
                        ),
                        Text('${money(budget.saved)} saved this period'),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                if (active != null && balancePeriod?.id == active.id)
                  OutlinedButton.icon(
                    onPressed: () => _add(ledger, kind: EntryKind.topUp),
                    icon: const Icon(Icons.add),
                    label: const Text('Top up'),
                  ),
                OutlinedButton.icon(
                  onPressed: () => _add(ledger, kind: EntryKind.savings),
                  icon: const Icon(
                    Icons.savings_outlined,
                    color: ExpenseColors.savings,
                  ),
                  label: Text('Savings · ${money(saved)} total'),
                ),
                if (balancePeriod != null)
                  OutlinedButton.icon(
                    onPressed: deletingBudget
                        ? null
                        : () => _deleteBudget(balancePeriod),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete budget'),
                  ),
              ],
            ),
            const SizedBox(height: ExpenseSpace.section),
            if (ledger.periods.length > 1 ||
                (ledger.periods.isNotEmpty && active == null))
              DropdownButton<int>(
                value: balancePeriod?.id,
                hint: const Text('Budget history'),
                isExpanded: true,
                items: ledger.periods.reversed
                    .map(
                      (item) => DropdownMenuItem(
                        value: item.id,
                        child: Text(
                          item.name == null
                              ? _budgetTitle(item)
                              : '${item.name} · ${DateFormat.MMMd().format(item.start)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (id) {
                  final chosen = ledger.periods.firstWhere(
                    (item) => item.id == id,
                  );
                  setState(() {
                    historyPeriod = id;
                    selected = today.isAfter(chosen.end) ? chosen.end : today;
                  });
                },
              ),
            if (dateBudget != null &&
                (selected != balanceDay || period?.id != balancePeriod?.id))
              Text(
                '${DateFormat.MMMd().format(selected)} · ${money(dateBudget.remaining)} daily remaining · ${money(dateBudget.pool)} spendable',
              ),
            if (period != null && period.fixedCosts.isNotEmpty)
              ExpansionTile(
                title: const Text('Fixed costs'),
                expansionAnimationStyle: ExpenseMotion.expansion(context),
                children: [
                  for (final cost in period.fixedCosts)
                    ListTile(
                      title: Text(cost.label),
                      trailing: Text(money(cost.amount)),
                    ),
                ],
              ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Categories',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: 'Add category',
                  onPressed: _addCategory,
                  icon: const Icon(Icons.add, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns =
                    constraints.maxWidth < 310 ||
                        MediaQuery.textScalerOf(context).scale(1) > 1.4
                    ? 1
                    : 2;
                Widget card(ExpenseTag category) {
                  final total = ledger.entries
                      .where(
                        (item) =>
                            item.tagId == category.id &&
                            (period == null
                                ? civilDay(item.at) == selected
                                : item.periodId == period.id),
                      )
                      .fold(0, (sum, item) => sum + item.amount);
                  final compact = columns == 2 && constraints.maxWidth < 380;
                  final icon = CircleAvatar(
                    radius: 14,
                    backgroundColor: category.label == 'Food'
                        ? ExpenseColors.sky
                        : ExpenseColors.lavender,
                    foregroundColor: ExpenseColors.ink,
                    child: Icon(
                      category.label == 'Food'
                          ? Icons.restaurant_rounded
                          : category.label == 'Miscellaneous'
                          ? Icons.grid_view_rounded
                          : Icons.sell_outlined,
                      size: 16,
                    ),
                  );
                  final label = category.label == 'Miscellaneous'
                      ? FittedBox(
                          alignment: AlignmentDirectional.centerStart,
                          fit: BoxFit.scaleDown,
                          child: Text(category.label, maxLines: 1),
                        )
                      : Text(category.label);
                  return _Panel(
                    onTap: () => setState(
                      () => tag = tag == category.id ? null : category.id,
                    ),
                    color: tag == category.id ? ExpenseColors.lavender : null,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (compact) ...[
                          icon,
                          const SizedBox(height: 5),
                          label,
                        ] else
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              icon,
                              const SizedBox(width: 8),
                              Expanded(child: label),
                            ],
                          ),
                        const SizedBox(height: ExpenseSpace.tight),
                        const Spacer(),
                        Text(
                          money(total),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: [
                    for (
                      var start = 0;
                      start < ledger.tags.length;
                      start += columns
                    )
                      Padding(
                        padding: EdgeInsets.only(top: start == 0 ? 0 : 12),
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (
                                var column = 0;
                                column < columns;
                                column++
                              ) ...[
                                if (column > 0) const SizedBox(width: 12),
                                Expanded(
                                  child: start + column < ledger.tags.length
                                      ? card(ledger.tags[start + column])
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: ExpenseSpace.section),
            Row(
              children: [
                IconButton(
                  tooltip: 'Choose date',
                  icon: const Icon(Icons.calendar_today_outlined),
                  onPressed: () async {
                    final picked = await chooseDate(context, selected);
                    if (picked != null && mounted) {
                      setState(() {
                        selected = civilDay(picked);
                      });
                    }
                  },
                ),
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      children: [
                        for (final day in {
                          if (today.difference(selected).inDays >= 7) selected,
                          for (var offset = 0; offset < 7; offset++)
                            today.subtract(Duration(days: offset)),
                        })
                          Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: ChoiceChip(
                              chipAnimationStyle: ExpenseMotion.chips(context),
                              label: Text(
                                day == today
                                    ? 'Today'
                                    : DateFormat.MMMd().format(day),
                              ),
                              selected: selected == day,
                              onSelected: (_) => setState(() {
                                selected = day;
                              }),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: ExpenseSpace.gap),
            Text(
              'Daily spending · ${money(dailyTotal)}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (tag != null)
              TextButton(
                onPressed: () => setState(() => tag = null),
                child: Text('Filtered · ${money(filteredTotal)} · Clear'),
              ),
            AnimatedSize(
              duration: ExpenseMotion.duration(context, ExpenseMotion.change),
              curve: ExpenseMotion.ease,
              alignment: Alignment.topCenter,
              child: matching.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Text('No entries for this date.'),
                    )
                  : const SizedBox.shrink(),
            ),
            for (final entry in matching)
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: ExpenseColors.lavender,
                  child: Icon(
                    entry.kind == EntryKind.purchase
                        ? Icons.north_east_rounded
                        : Icons.savings_outlined,
                    size: 18,
                  ),
                ),
                contentPadding: EdgeInsets.zero,
                title: Text(entry.note ?? _entryLabel(entry, ledger.tags)),
                subtitle: Text(
                  '${_entryLabel(entry, ledger.tags)} · ${DateFormat.jm().format(entry.at)}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(money(entry.amount), style: tabularMoney),
                    PopupMenuButton<String>(
                      tooltip: 'Entry actions',
                      onSelected: (selection) => selection == 'edit'
                          ? _add(ledger, entry: entry)
                          : _remove(entry),
                      itemBuilder: (_) => [
                        if (entry.kind != EntryKind.topUp)
                          const PopupMenuItem(
                            value: 'edit',
                            child: Text('Edit'),
                          ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Delete'),
                        ),
                      ],
                    ),
                  ],
                ),
                onTap: entry.kind == EntryKind.topUp
                    ? null
                    : () => _add(ledger, entry: entry),
              ),
          ],
        ),
      ),
    );
  }

  String _entryLabel(LedgerEntry entry, List<ExpenseTag> tags) =>
      switch (entry.kind) {
        EntryKind.purchase =>
          tags.where((item) => item.id == entry.tagId).firstOrNull?.label ??
              'Expense',
        EntryKind.savings => 'Savings transfer',
        EntryKind.topUp => 'Top-up',
      };
}

Future<DateTime?> chooseDate(BuildContext context, DateTime selected) {
  final now = DateTime.now();
  return showDialog<DateTime>(
    context: context,
    animationStyle: ExpenseMotion.overlay(context),
    builder: (_) => DatePickerDialog(
      initialDate: selected,
      firstDate: DateTime(1900),
      lastDate: now,
    ),
  );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.color, this.onTap});
  final Widget child;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(ExpenseSpace.radius);
    return Material(
      color: color ?? Theme.of(context).colorScheme.surface,
      animationDuration: ExpenseMotion.duration(context, ExpenseMotion.change),
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(ExpenseSpace.inset),
          child: child,
        ),
      ),
    );
  }
}

class BudgetSetup extends ConsumerStatefulWidget {
  const BudgetSetup({super.key});
  @override
  ConsumerState<BudgetSetup> createState() => _BudgetSetupState();
}

class _BudgetSetupState extends ConsumerState<BudgetSetup> {
  final budgetName = TextEditingController();
  final allowance = TextEditingController();
  final duration = TextEditingController(
    text: '${BudgetPeriod.defaultDurationDays}',
  );
  final bills = <(TextEditingController, TextEditingController)>[];
  final operationId = const Uuid().v4();
  bool saving = false;
  bool validateDuration = false;
  String? error;

  @override
  void dispose() {
    budgetName.dispose();
    allowance.dispose();
    duration.dispose();
    for (final (name, amount) in bills) {
      name.dispose();
      amount.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final now = DateTime.now();
    final days = parseBudgetDuration(duration.text, now);
    setState(() {
      validateDuration = true;
      saving = days != null;
      error = null;
    });
    if (days == null) return;
    try {
      await ref
          .read(repositoryProvider)
          .startPeriod(
            operationId: operationId,
            name: budgetName.text,
            now: now,
            durationDays: days,
            allowance: parsePaise(allowance.text) ?? 0,
            fixedCosts: [
              for (final (name, amount) in bills)
                FixedCost(name.text.trim(), parsePaise(amount.text) ?? 0),
            ],
          );
      if (mounted) context.go('/');
    } catch (failure) {
      if (mounted) {
        setState(() {
          saving = false;
          error = failure is FormatException
              ? failure.message
              : 'Could not save. Try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final start = civilDay(DateTime.now());
    final days = parseBudgetDuration(duration.text, start);
    final pool =
        (parsePaise(allowance.text) ?? 0) -
        bills.fold<int>(
          0,
          (sum, bill) => sum + (parsePaise(bill.$2.text) ?? 0),
        );
    return Scaffold(
      appBar: AppBar(title: const Text('Start a budget')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: ListView(
            padding: const EdgeInsets.all(ExpenseSpace.inset),
            children: [
              BalanceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Day one allowance'),
                    BalanceAmount(
                      days == null ? '₹—' : money(pool ~/ days),
                      compact: true,
                    ),
                    const SizedBox(height: 10),
                    Text('${money(pool)} spendable'),
                    if (days != null)
                      Text(
                        '${DateFormat.MMMd().format(start)} – ${DateFormat.MMMd().format(BudgetPeriod.endDate(start, days))}',
                      ),
                  ],
                ),
              ),
              const SizedBox(height: ExpenseSpace.section),
              TextField(
                controller: budgetName,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'Budget name'),
              ),
              const SizedBox(height: ExpenseSpace.gap),
              TextField(
                controller: allowance,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Allowance received',
                  prefixText: '₹ ',
                ),
              ),
              const SizedBox(height: ExpenseSpace.gap),
              BudgetDurationField(
                controller: duration,
                start: start,
                validate: validateDuration,
                enabled: !saving,
                onChanged: (_) => setState(() => error = null),
              ),
              AnimatedSize(
                alignment: Alignment.topCenter,
                duration: ExpenseMotion.duration(context, ExpenseMotion.change),
                curve: ExpenseMotion.ease,
                child: Column(
                  children: [
                    for (final (name, amount) in bills)
                      Padding(
                        key: ObjectKey(name),
                        padding: const EdgeInsets.only(top: 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: name,
                                decoration: const InputDecoration(
                                  labelText: 'Fixed cost',
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: amount,
                                onChanged: (_) => setState(() {}),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: const InputDecoration(
                                  labelText: 'Amount',
                                  prefixText: '₹ ',
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Remove fixed cost',
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                setState(() => bills.remove((name, amount)));
                                WidgetsBinding.instance.addPostFrameCallback((
                                  _,
                                ) {
                                  name.dispose();
                                  amount.dispose();
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: () => setState(
                  () => bills.add((
                    TextEditingController(text: bills.isEmpty ? 'Rent' : ''),
                    TextEditingController(),
                  )),
                ),
                icon: const Icon(Icons.add),
                label: const Text('Add fixed cost'),
              ),

              AnimatedSize(
                alignment: Alignment.topCenter,
                duration: ExpenseMotion.duration(context, ExpenseMotion.change),
                curve: ExpenseMotion.ease,
                child: error == null
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.all(12),
                        child: Semantics(liveRegion: true, child: Text(error!)),
                      ),
              ),
              const SizedBox(height: ExpenseSpace.section),
              FilledButton(
                onPressed: saving ? null : _save,
                child: const Text('Start budget'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
