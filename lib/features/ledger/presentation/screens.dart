import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import 'ledger_providers.dart';
import '../../../design/expense_theme.dart';
import '../../../design/expense_motion.dart';
import '../../../design/keyboard_viewport.dart';
import '../domain/ledger.dart';
import 'entry_sheet.dart';
import 'balance_card.dart';
import 'budget_duration_field.dart';
import 'budget_editor_dialog.dart';
import 'name_dialog.dart';

final _rupeeFormat = NumberFormat.decimalPattern('en_IN');
final _shortDateFormat = DateFormat.MMMd();
final _fullDateFormat = DateFormat.yMMMd();
final _timeFormat = DateFormat.jm();

String money(int paise) {
  final absolute = paise.abs();
  final rupees = _rupeeFormat.format(absolute ~/ 100);
  final fraction = absolute % 100;
  return '${paise < 0 ? '−' : ''}₹$rupees'
      '${fraction == 0 ? '' : '.${fraction.toString().padLeft(2, '0')}'}';
}

String _budgetTitle(BudgetPeriod period) =>
    period.name ?? 'Budget from ${_fullDateFormat.format(period.start)}';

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
  Timer? undoTimer;
  final _categoryFilter = ValueNotifier<int?>(null);
  int? lastTag;
  int? historyPeriod;
  int? lookupId;
  final undoEntries = <LedgerEntry>[];
  BudgetPeriod? lookup(Ledger ledger) {
    if (lookupId == -1) return null;
    return ledger.periods
            .where(
              (p) => p.id == (lookupId ?? historyPeriod) && p.covers(selected),
            )
            .firstOrNull ??
        ledger.periodFor(selected);
  }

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
        if (selected == today) {
          selected = current;
          final period = ref
              .read(ledgerProvider)
              .asData
              ?.value
              .periods
              .where((p) => p.id == historyPeriod)
              .firstOrNull;
          if (period != null && !period.covers(current)) {
            historyPeriod = null;
            lookupId = null;
          }
        }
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
    undoTimer?.cancel();
    _categoryFilter.dispose();
    super.dispose();
  }

  Future<void> _add(
    Ledger ledger, {
    LedgerEntry? entry,
    EntryKind? kind,
  }) async {
    final selectedBudget = entry != null
        ? ledger.periods.where((p) => p.id == entry.periodId).firstOrNull
        : (kind == EntryKind.savingsReturn || kind == EntryKind.topUp)
        ? ledger.periods
                  .where((p) => p.id == historyPeriod && p.covers(today))
                  .firstOrNull ??
              ledger.periodFor(today)
        : lookup(ledger);
    final usedTag = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      sheetAnimationStyle: ExpenseMotion.overlay(context),
      builder: (_) => KeyboardViewport(
        child: EntrySheet(
          tags: ledger.tags,
          periods: ledger.periods,
          date: selected,
          selectedBudget: selectedBudget,
          initialTag:
              _categoryFilter.value ?? lastTag ?? ledger.tags.firstOrNull?.id,
          entry: entry,
          kind: kind,
        ),
      ),
    );
    if (usedTag != null && mounted) lastTag = usedTag;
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

  Future<void> _showFixedCosts(BudgetPeriod period) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        sheetAnimationStyle: ExpenseMotion.overlay(context),
        builder: (context) => SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              ExpenseSpace.inset,
              0,
              ExpenseSpace.inset,
              ExpenseSpace.inset,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Fixed costs',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Close fixed costs',
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    if (period.fixedCosts.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: ExpenseSpace.gap,
                        ),
                        child: Text('No fixed costs for this budget.'),
                      ),
                    for (final cost in period.fixedCosts)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(cost.label),
                        trailing: Text(money(cost.amount), style: tabularMoney),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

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
    final preview = ref.read(ledgerProvider).requireValue.preview(period.id);
    final confirmed = await showDialog<bool>(
      context: context,
      animationStyle: ExpenseMotion.overlay(context),
      builder: (context) => AlertDialog(
        scrollable: true,
        title: const Text('Delete budget?'),
        content: Text(
          'Delete “${_budgetTitle(period)}” from ${_fullDateFormat.format(period.start)} '
          'to ${_fullDateFormat.format(period.end)}? This permanently '
          '''deletes its expenses, top-ups and fixed costs. Wallet history is retained.

Contributions ${money(preview.contributions)}
Returned here ${money(preview.returns)}
Net contribution ${money(preview.net)}
Current wallet ${money(preview.balance)}
Keep Savings → ${money(preview.balance)}
Remove Savings → ${money(preview.balance - preview.deduction)}
${preview.net > preview.balance
              ? 'Insufficient Savings. Reset removes the entire pooled balance.'
              : preview.deduction > 0
              ? 'Removal can use funds contributed by other budgets.'
              : ''}''',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              preview.net == 0 ? 'Delete budget' : 'Delete · keep Savings',
            ),
          ),
          if (preview.net > 0)
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                preview.net > preview.balance
                    ? 'Delete · reset to zero'
                    : 'Delete · remove Savings',
              ),
            ),
        ],
      ),
    );
    if (!mounted || confirmed == null) return;
    setState(() => deletingBudget = true);
    try {
      await ref
          .read(repositoryProvider)
          .deletePeriod(period.id, preview: preview, removeSavings: !confirmed);
      if (!mounted) return;
      setState(() {
        undoEntries.removeWhere((e) => e.periodId == period.id);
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
      setState(() => undoEntries.add(entry));
      undoTimer?.cancel();
      undoTimer = Timer(const Duration(seconds: 10), () {
        if (mounted) setState(undoEntries.clear);
      });
    } catch (error) {
      if (mounted) showFailure(context, error);
    }
  }

  Future<void> _undo() async {
    final entry = undoEntries.last;
    try {
      await ref.read(repositoryProvider).restoreEntry(entry);
      if (mounted) setState(() => undoEntries.remove(entry));
    } catch (error) {
      if (mounted) showFailure(context, error);
    }
  }

  Future<void> _manage(Ledger ledger) async {
    final id = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Manage budgets'),
        children: [
          for (final p in ledger.periods.reversed)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, p.id),
              child: Text(
                '${_budgetTitle(p)} · ${p.covers(today)
                    ? "Active"
                    : p.end.isBefore(today)
                    ? "Ended"
                    : "Upcoming"}',
              ),
            ),
        ],
      ),
    );
    if (!mounted || id == null) return;
    final p = ledger.periods.firstWhere((p) => p.id == id);
    if (civilDay(p.start).isAfter(today)) {
      final action = await showDialog<String>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: Text(_budgetTitle(p)),
          children: [
            ListTile(
              title: Text('Starts ${_fullDateFormat.format(p.start)}'),
              subtitle: Text(
                'Opening allowance ${money(DailyBudget.calculate(p, p.start, const []).opening)}',
              ),
            ),
            for (final action in ['Edit budget', 'Delete budget'])
              SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, action),
                child: Text(action),
              ),
          ],
        ),
      );
      if (!mounted) return;
      if (action == 'Edit budget') await _editBudget(p);
      if (action == 'Delete budget') await _deleteBudget(p);
    } else {
      setState(() {
        historyPeriod = id;
        lookupId = id;
        selected = p.end.isBefore(today) ? p.end : today;
      });
    }
  }

  Future<void> _wallet(Ledger ledger) async {
    final movements = ledger.entries
        .where((e) => e.kind.walletChange(1) != 0)
        .toList();
    final names = {for (final p in ledger.periods) p.id: _budgetTitle(p)};
    final actions = [
      EntryKind.savings,
      if (ledger.periodFor(today) != null) EntryKind.savingsReturn,
      EntryKind.withdrawal,
    ];
    final action = await showDialog<EntryKind>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Savings · ${money(ledger.totalSaved)}'),
        content: SizedBox(
          width: 400,
          height: 340,
          child: ListView.builder(
            itemCount: actions.length + movements.length,
            itemBuilder: (context, index) {
              if (index < actions.length) {
                final kind = actions[index];
                return ListTile(
                  onTap: () => Navigator.pop(ctx, kind),
                  title: Text(switch (kind) {
                    EntryKind.savings => 'Contribute',
                    EntryKind.savingsReturn => 'Return to budget',
                    _ => 'Withdraw Savings',
                  }),
                );
              }
              final e = movements[index - actions.length];
              final name = e.formerPeriodName == null
                  ? names[e.periodId] ?? 'Wallet'
                  : '${e.formerPeriodName} (deleted)';
              return ListTile(
                title: Text(_entryLabel(e, ledger)),
                subtitle: Text('${_fullDateFormat.format(e.at)} · $name'),
                trailing: Text(money(e.kind.walletChange(e.amount))),
              );
            },
          ),
        ),
      ),
    );
    if (action != null && mounted) await _add(ledger, kind: action);
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(ledgerProvider);
    final ledger = data.asData?.value;
    return Scaffold(
      resizeToAvoidBottomInset: false,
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
          if (ledger != null)
            IconButton(
              tooltip: 'Manage budgets',
              icon: const Icon(Icons.folder_open),
              onPressed: () => _manage(ledger),
            ),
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
        : DailyBudget.calculate(
            balancePeriod,
            balanceDay,
            ledger.entriesFor(balancePeriod.id),
          );
    final period = lookup(ledger);
    final dateBudget = period == null
        ? null
        : (period.id == balancePeriod?.id && selected == balanceDay
              ? budget
              : DailyBudget.calculate(
                  period,
                  selected,
                  ledger.entriesFor(period.id),
                ));
    final spendable =
        (budget?.pool ?? 0) -
        (balancePeriod != null && balanceDay != today
            ? ledger.settledAfterEnd(balancePeriod)
            : 0);
    final lookupPeriod = period;
    ({int id, String name, DateTime day, int amount})? oldest;
    for (final p in ledger.periods) {
      final pending = ledger.surplus(p, today);
      if (pending != null &&
          (oldest == null || pending.day.isBefore(oldest.day))) {
        oldest = (
          id: p.id,
          name: _budgetTitle(p),
          day: pending.day,
          amount: pending.amount,
        );
      }
    }
    final offer = oldest;
    final dayEntries = ledger.entriesOn(selected, lookupPeriod?.id);
    final totalsByTag = period == null
        ? ledger.tagTotalsOn(selected)
        : ledger.tagTotalsFor(period.id);
    final saved = ledger.totalSaved;
    final color = budget == null || budget.remaining > budget.opening ~/ 4
        ? ExpenseColors.ink
        : budget.remaining < 0
        ? ExpenseColors.overspent
        : ExpenseColors.low;

    final summary = <Widget>[
      BalanceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    balanceDay == today
                        ? 'Today’s Remaining Budget'
                        : 'Remaining Budget on ${_shortDateFormat.format(balanceDay)}',
                    style: const TextStyle(color: ExpenseColors.ink),
                  ),
                ),
                if (balancePeriod != null)
                  IconButton(
                    tooltip: 'Edit budget',
                    onPressed: deletingBudget
                        ? null
                        : () => _editBudget(balancePeriod),
                    icon: const Icon(Icons.edit_outlined, size: 20),
                  ),
              ],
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
              BalanceAmount(
                money(budget.remaining),
                color: budget.remaining < 0 ? color : null,
                semanticsLabel: budget.remaining < 0
                    ? '${money(-budget.remaining)} over'
                    : null,
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: budget.opening > 0
                    ? (budget.remaining / budget.opening).clamp(0.0, 1.0)
                    : 0,
                borderRadius: BorderRadius.circular(8),
                color: color,
                backgroundColor: ExpenseColors.track,
                semanticsLabel: 'Share of the daily budget remaining',
              ),
              const SizedBox(height: ExpenseSpace.section),
              Wrap(
                spacing: 20,
                runSpacing: 8,
                children: [
                  Text(
                    spendable < 0
                        ? '₹0 spendable · ${money(-spendable)} short'
                        : '${money(spendable)} spendable',
                  ),
                  if (budget.remaining < 0 && budget.nextDay != null)
                    Text(
                      '${money(budget.nextDay!.clamp(0, budget.pool.abs()))} tomorrow',
                    ),
                  Text(
                    balanceDay == today
                        ? '${budget.daysLeft} ${budget.daysLeft == 1 ? 'day' : 'days'} left'
                        : 'Period ended',
                  ),
                  Text('Ends ${_fullDateFormat.format(balancePeriod!.end)}'),
                ],
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 8),
      LayoutBuilder(
        builder: (context, constraints) {
          const gap = 8.0;
          const fixedCostsPeek = 56.0;
          final canTopUp = balancePeriod?.covers(today) == true;
          final width = constraints.maxWidth;
          final compact = canTopUp && width >= 240 && width < 480;
          final topUpWidth = compact ? (width * .30).clamp(88.0, 124.0) : null;
          final savingsWidth = topUpWidth == null
              ? null
              : width - topUpWidth - gap * 2 - fixedCostsPeek;
          final compactPadding = compact
              ? OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                )
              : null;
          final scrollBehavior = ScrollConfiguration.of(context);
          return ScrollConfiguration(
            behavior: scrollBehavior.copyWith(
              dragDevices: {
                ...scrollBehavior.dragDevices,
                PointerDeviceKind.mouse,
              },
            ),
            child: SingleChildScrollView(
              key: const ValueKey('budget-actions'),
              scrollDirection: Axis.horizontal,
              child: Row(
                spacing: gap,
                children: [
                  if (canTopUp)
                    SizedBox(
                      width: topUpWidth,
                      child: OutlinedButton.icon(
                        onPressed: () => _add(ledger, kind: EntryKind.topUp),
                        style: compactPadding,
                        icon: const Icon(Icons.add),
                        label: const Text('Top up'),
                      ),
                    ),
                  SizedBox(
                    width: savingsWidth,
                    child: OutlinedButton.icon(
                      onPressed: () => _wallet(ledger),
                      style: compactPadding,
                      icon: const Icon(
                        Icons.savings_outlined,
                        color: ExpenseColors.savings,
                      ),
                      label: Text(
                        'Savings · ${money(saved)}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: balancePeriod == null
                        ? null
                        : () => _showFixedCosts(balancePeriod),
                    icon: const Icon(Icons.receipt_long_outlined),
                    label: const Text('Fixed costs'),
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
            ),
          );
        },
      ),
      const SizedBox(height: ExpenseSpace.section),
      if (ledger.periods.where((p) => p.covers(today)).isNotEmpty &&
          ledger.periods.length > 1)
        DropdownButton<int>(
          value: balancePeriod?.covers(today) == true
              ? balancePeriod?.id
              : null,
          hint: const Text('Budget history'),
          isExpanded: true,
          items: ledger.periods.reversed
              .where((p) => p.covers(today))
              .map(
                (item) => DropdownMenuItem(
                  value: item.id,
                  child: Text(
                    item.name == null
                        ? _budgetTitle(item)
                        : '${item.name} · ${_shortDateFormat.format(item.start)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: (id) {
            final chosen = ledger.periods.firstWhere((item) => item.id == id);
            setState(() {
              historyPeriod = id;
              lookupId = id;
              selected = today.isAfter(chosen.end) ? chosen.end : today;
            });
          },
        ),
      if (offer != null)
        PopupMenuButton<String>(
          tooltip: 'Review daily surplus',
          child: ListTile(
            title: Text('Unused · ${money(offer.amount)}'),
            subtitle: Text(
              '${offer.name} · ${_shortDateFormat.format(offer.day)}',
            ),
            trailing: const Icon(Icons.more_horiz),
          ),
          itemBuilder: (_) => [
            for (final action in ['Save surplus', 'Keep in budget', 'Keep all'])
              PopupMenuItem(value: action, child: Text(action)),
          ],
          onSelected: (action) async {
            try {
              await ref
                  .read(repositoryProvider)
                  .settleSurplus(
                    offer.id,
                    offer.day,
                    offer.amount,
                    save: action == 'Save surplus',
                    keepAll: action == 'Keep all',
                  );
            } catch (e) {
              if (mounted) showFailure(context, e);
            }
          },
        ),
      if (dateBudget != null &&
          (selected != balanceDay || period?.id != balancePeriod?.id))
        Text(
          '${_shortDateFormat.format(selected)} · ${money(dateBudget.remaining)} daily remaining · ${money(dateBudget.pool)} spendable',
        ),
      Row(
        children: [
          Expanded(
            child: Text(
              'Categories',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          if (ledger.tags.any(
            (t) =>
                !t.archived && t.label != 'Food' && t.label != 'Miscellaneous',
          ))
            PopupMenuButton<int>(
              tooltip: 'Archive category',
              itemBuilder: (_) => [
                for (final t in ledger.tags.where(
                  (t) =>
                      !t.archived &&
                      t.label != 'Food' &&
                      t.label != 'Miscellaneous',
                ))
                  PopupMenuItem(value: t.id, child: Text('Archive ${t.label}')),
              ],
              onSelected: (id) async {
                try {
                  await ref.read(repositoryProvider).archiveTag(id);
                } catch (e) {
                  if (mounted) showFailure(context, e);
                }
              },
            ),
          IconButton(
            tooltip: 'Add category',
            onPressed: _addCategory,
            icon: const Icon(Icons.add, size: 20),
          ),
        ],
      ),
      const SizedBox(height: 10),
    ];
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: LayoutBuilder(
          builder: (context, constraints) => ValueListenableBuilder<int?>(
            valueListenable: _categoryFilter,
            child: SliverList.list(
              addSemanticIndexes: false,
              children: summary,
            ),
            builder: (context, tag, summary) => _activity(
              ledger,
              lookupPeriod?.id,
              dayEntries,
              totalsByTag,
              constraints.maxWidth - ExpenseSpace.inset * 2,
              tag,
              summary!,
            ),
          ),
        ),
      ),
    );
  }

  Widget _activity(
    Ledger ledger,
    int? lookupPeriodId,
    List<LedgerEntry> dayEntries,
    Map<int, int> totalsByTag,
    double width,
    int? tag,
    Widget summary,
  ) {
    final matching = tag == null
        ? dayEntries
        : dayEntries.where((entry) => entry.tagId == tag).toList();
    final dailyTotal = ledger.purchaseTotalOn(selected, lookupPeriodId);
    final filteredTotal = tag == null
        ? 0
        : matching.fold(0, (total, entry) => total + entry.amount);
    final columns =
        width < 310 || MediaQuery.textScalerOf(context).scale(1) > 1.4 ? 1 : 2;
    Widget card(ExpenseTag category) {
      final total = totalsByTag[category.id] ?? 0;
      final compact = columns == 2 && width < 380;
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
        onTap: () =>
            _categoryFilter.value = tag == category.id ? null : category.id,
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
            if (columns == 2) const Spacer(),
            Text(
              money(total),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      );
    }

    final categories = SliverList.builder(
      addSemanticIndexes: false,
      itemCount: (ledger.tags.length + columns - 1) ~/ columns,
      itemBuilder: (context, row) {
        final start = row * columns;
        return Padding(
          padding: EdgeInsets.only(top: row == 0 ? 0 : 12),
          child: columns == 1
              ? card(ledger.tags[start])
              : IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var column = 0; column < columns; column++) ...[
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
        );
      },
    );
    final dailyHeader = <Widget>[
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
                        label: Text(
                          day == today ? 'Today' : _shortDateFormat.format(day),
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
      if (undoEntries.isNotEmpty)
        TextButton(onPressed: _undo, child: const Text('Undo')),
      if (ledger.periods.where((p) => p.covers(selected)).length > 1 ||
          ledger.entriesOn(selected, null).isNotEmpty)
        PopupMenuButton<int>(
          tooltip: 'History destination',
          onSelected: (id) => setState(() => lookupId = id),
          itemBuilder: (_) => [
            for (final p in ledger.periods.where((p) => p.covers(selected)))
              PopupMenuItem(value: p.id, child: Text(_budgetTitle(p))),
            const PopupMenuItem(value: -1, child: Text('Unassigned')),
          ],
          child: Text(
            ledger.periods
                    .where((p) => p.id == lookupPeriodId)
                    .map(_budgetTitle)
                    .firstOrNull ??
                'Unassigned',
          ),
        ),
      if (tag != null)
        TextButton(
          onPressed: () => _categoryFilter.value = null,
          child: Text('Filtered · ${money(filteredTotal)} · Clear'),
        ),
      if (matching.isEmpty)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Text('No entries for this date.'),
        ),
    ];
    final entries = SliverList.builder(
      itemCount: matching.length,
      itemBuilder: (context, index) {
        final entry = matching[index];
        final label = _entryLabel(entry, ledger);
        final editable =
            (entry.kind == EntryKind.purchase ||
                entry.kind == EntryKind.savings) &&
            entry.formerPeriodName == null &&
            !entry.id.startsWith("surplus:");
        return ListTile(
          key: ValueKey(entry.id),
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
          title: Text(entry.note ?? label),
          subtitle: Text('$label · ${_timeFormat.format(entry.at)}'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(money(entry.amount), style: tabularMoney),
              if (editable || entry.kind == EntryKind.topUp)
                PopupMenuButton<String>(
                  tooltip: 'Entry actions',
                  onSelected: (selection) => selection == 'edit'
                      ? _add(ledger, entry: entry)
                      : _remove(entry),
                  itemBuilder: (_) => [
                    if (entry.kind != EntryKind.topUp)
                      const PopupMenuItem(value: 'edit', child: Text('Edit')),
                    const PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
            ],
          ),
          onTap: !editable ? null : () => _add(ledger, entry: entry),
        );
      },
    );

    return CustomScrollView(
      semanticChildCount: matching.length,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            ExpenseSpace.inset,
            ExpenseSpace.gap,
            ExpenseSpace.inset,
            108,
          ),
          sliver: SliverMainAxisGroup(
            slivers: [
              summary,
              categories,
              SliverList.list(addSemanticIndexes: false, children: dailyHeader),
              entries,
            ],
          ),
        ),
      ],
    );
  }

  String _entryLabel(LedgerEntry entry, Ledger ledger) => switch (entry.kind) {
    EntryKind.purchase => ledger.tagLabel(entry.tagId) ?? 'Expense',
    EntryKind.savings => 'Savings transfer',
    EntryKind.topUp => 'Top-up',
    EntryKind.savingsReturn => 'Returned to budget',
    EntryKind.withdrawal => 'Savings withdrawal',
    EntryKind.walletAdjustment => 'Budget deletion adjustment',
  };
}

Future<DateTime?> chooseDate(
  BuildContext context,
  DateTime selected, {
  BudgetPeriod? budget,
}) {
  final today = civilDay(DateTime.now());
  final firstDate = budget == null
      ? DateTime.utc(1900)
      : civilDay(budget.start);
  final lastDate = budget != null && budget.end.isBefore(today)
      ? budget.end
      : today;
  if (lastDate.isBefore(firstDate)) return Future.value(null);
  final day = civilDay(selected);
  final initialDate = day.isBefore(firstDate)
      ? firstDate
      : day.isAfter(lastDate)
      ? lastDate
      : day;
  return showDialog<DateTime>(
    context: context,
    animationStyle: ExpenseMotion.overlay(context),
    builder: (_) => DatePickerDialog(
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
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
      animationDuration: Duration.zero,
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
  DateTime start = civilDay(DateTime.now());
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
    final days = parseBudgetDuration(duration.text, start);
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
            now: start,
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
                        '${_shortDateFormat.format(start)} – ${_shortDateFormat.format(BudgetPeriod.endDate(start, days))}',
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
              ListTile(
                title: const Text('Start date'),
                subtitle: Text(_fullDateFormat.format(start)),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: start,
                    firstDate: DateTime(1900),
                    lastDate: DateTime(9999, 12, 31),
                  );
                  if (picked != null && mounted) {
                    setState(() => start = civilDay(picked));
                  }
                },
              ),
              BudgetDurationField(
                controller: duration,
                start: start,
                validate: validateDuration,
                enabled: !saving,
                onChanged: (_) => setState(() => error = null),
              ),
              for (final (name, amount) in bills)
                Padding(
                  key: ObjectKey(name),
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: name,
                          enabled:
                              !saving && (parsePaise(allowance.text) ?? 0) > 0,
                          decoration: const InputDecoration(
                            labelText: 'Fixed cost',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: amount,
                          enabled:
                              !saving && (parsePaise(allowance.text) ?? 0) > 0,
                          onChanged: (_) => setState(() {}),
                          keyboardType: const TextInputType.numberWithOptions(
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
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            name.dispose();
                            amount.dispose();
                          });
                        },
                      ),
                    ],
                  ),
                ),
              TextButton.icon(
                onPressed: saving || (parsePaise(allowance.text) ?? 0) <= 0
                    ? null
                    : () => setState(
                        () => bills.add((
                          TextEditingController(
                            text: bills.isEmpty ? 'Rent' : '',
                          ),
                          TextEditingController(),
                        )),
                      ),
                icon: const Icon(Icons.add),
                label: const Text('Add fixed cost'),
              ),

              if (error != null)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Semantics(liveRegion: true, child: Text(error!)),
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
