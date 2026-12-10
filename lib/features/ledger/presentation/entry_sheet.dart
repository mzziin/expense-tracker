import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import 'ledger_providers.dart';
import '../../../design/expense_theme.dart';
import '../../../design/expense_motion.dart';
import '../domain/ledger.dart';
import 'screens.dart';
import 'balance_card.dart';
import 'name_dialog.dart';

class EntrySheet extends ConsumerStatefulWidget {
  const EntrySheet({
    super.key,
    required this.tags,
    required this.date,
    this.initialTag,
    this.selectedBudget,
    this.periods = const [],
    this.entry,
    this.kind,
  });

  final List<ExpenseTag> tags;
  final DateTime date;
  final int? initialTag;
  final BudgetPeriod? selectedBudget;
  final List<BudgetPeriod> periods;
  final LedgerEntry? entry;
  final EntryKind? kind;

  @override
  ConsumerState<EntrySheet> createState() => _EntrySheetState();
}

class _EntrySheetState extends ConsumerState<EntrySheet> {
  static final _amountFormat = TextInputFormatter.withFunction((old, next) {
    if (!next.composing.isCollapsed) return next;
    final text = next.text.replaceAll(',', '.');
    if (text.isNotEmpty && _parseAmount(text) == null) return old;
    return text == next.text ? next : next.copyWith(text: text);
  });

  static int? _parseAmount(String text) =>
      parsePaise(text.startsWith('.') ? '0$text' : text);

  final _amountFocus = FocusNode();
  final _noteFocus = FocusNode();
  Animation<double>? _openingAnimation;
  bool _needsInitialFocus = true;
  int? destination;
  bool confirmDestination = false;
  final note = TextEditingController();
  late final String id;
  late EntryKind kind;
  late DateTime timestamp;
  late int? tagId;
  late List<ExpenseTag> tags;
  final amount = TextEditingController();
  String? error;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    destination = widget.entry?.periodId ?? widget.selectedBudget?.id;
    final entry = widget.entry;
    id = entry?.id ?? const Uuid().v4();
    kind = entry?.kind ?? widget.kind ?? EntryKind.purchase;
    tagId = entry?.tagId ?? widget.initialTag;
    tags = widget.tags
        .where((t) => !t.archived || entry?.tagId == t.id)
        .toList();
    if (!tags.any((t) => t.id == tagId)) tagId = tags.firstOrNull?.id;
    final now = DateTime.now();
    final day = immediate ? now : widget.date;
    timestamp =
        entry?.at ??
        DateTime(day.year, day.month, day.day, now.hour, now.minute);
    if (entry != null) {
      amount.text =
          '${entry.amount ~/ 100}.${(entry.amount % 100).toString().padLeft(2, '0')}';
      note.text = entry.note ?? '';
    }
  }

  bool get immediate =>
      kind == EntryKind.topUp ||
      kind == EntryKind.withdrawal ||
      kind == EntryKind.savingsReturn;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_needsInitialFocus || _openingAnimation != null) return;
    final animation = ModalRoute.of(context)?.animation;
    if (animation == null || animation.isCompleted) {
      _focusAfterOpening(AnimationStatus.completed);
    } else {
      // Let the sheet finish opening before starting the native keyboard.
      _openingAnimation = animation;
      animation.addStatusListener(_focusAfterOpening);
    }
  }

  void _focusAfterOpening(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _openingAnimation?.removeStatusListener(_focusAfterOpening);
    _openingAnimation = null;
    _needsInitialFocus = false;
    if (!_noteFocus.hasFocus && ModalRoute.of(context)?.isCurrent != false) {
      _amountFocus.requestFocus();
    }
  }

  @override
  void dispose() {
    _openingAnimation?.removeStatusListener(_focusAfterOpening);
    _amountFocus.dispose();
    _noteFocus.dispose();
    amount.dispose();
    note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final paise = _parseAmount(amount.text) ?? 0;
    if (saving || paise <= 0) return;
    if (confirmDestination) {
      setState(() => error = 'Confirm the destination below.');
      return;
    }
    setState(() {
      saving = true;
      error = null;
    });
    try {
      final now = DateTime.now();
      await ref
          .read(repositoryProvider)
          .saveEntry(
            LedgerEntry(
              id: id,
              kind: kind,
              amount: paise,
              periodId: destination,
              at: immediate ? now : timestamp,
              tagId: kind == EntryKind.purchase ? tagId : null,
              note: note.text.trim().isEmpty ? null : note.text.trim(),
            ),
            now,
            explicitDestination: true,
          );
      if (mounted) {
        Navigator.of(context).pop(kind == EntryKind.purchase ? tagId : null);
      }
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

  Future<void> _addTag() async {
    final result = await showCategoryNameDialog(context);
    if (!mounted || result == null) return;
    try {
      final newId = await ref.read(repositoryProvider).addTag(result);
      if (mounted) {
        setState(() {
          if (!tags.any((tag) => tag.id == newId)) {
            tags.add(ExpenseTag(newId, result));
          }
          tagId = newId;
          kind = EntryKind.purchase;
        });
      }
    } catch (error) {
      if (mounted) showFailure(context, error);
    }
  }

  Future<void> _pickTime() async {
    final value = await showDialog<TimeOfDay>(
      context: context,
      animationStyle: ExpenseMotion.overlay(context),
      builder: (_) =>
          TimePickerDialog(initialTime: TimeOfDay.fromDateTime(timestamp)),
    );
    if (value == null || !mounted) return;
    final candidate = DateTime(
      timestamp.year,
      timestamp.month,
      timestamp.day,
      value.hour,
      value.minute,
    );
    setState(() {
      if (candidate.isAfter(DateTime.now())) {
        error = 'Choose a time up to now.';
      } else {
        timestamp = candidate;
        error = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final action = switch (kind) {
      EntryKind.purchase => 'Save expense',
      EntryKind.savings => 'Transfer to Savings',
      EntryKind.topUp => 'Add top-up',
      EntryKind.savingsReturn => 'Return to budget',
      EntryKind.withdrawal => 'Withdraw Savings',
      EntryKind.walletAdjustment => 'Adjustment',
    };
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          ExpenseSpace.inset,
          ExpenseSpace.gap,
          ExpenseSpace.inset,
          ExpenseSpace.inset,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        widget.entry != null
                            ? 'Edit entry'
                            : switch (kind) {
                                EntryKind.purchase => 'Add expense',
                                EntryKind.savings => 'Savings transfer',
                                EntryKind.topUp => 'Top up budget',
                                _ => action,
                              },
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    if (!immediate) Text(DateFormat.MMMd().format(timestamp)),
                  ],
                ),
                const SizedBox(height: ExpenseSpace.gap),
                BalanceCard(
                  subtle: true,
                  child: TextField(
                    controller: amount,
                    focusNode: _amountFocus,
                    readOnly: saving,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.done,
                    inputFormatters: [_amountFormat],
                    style: Theme.of(context).textTheme.displaySmall,
                    onEditingComplete: _save,
                    onChanged: (_) {
                      if (error != null) setState(() => error = null);
                    },
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                      prefixText: '₹ ',
                      hintText: '0',
                    ),
                  ),
                ),
                if (kind != EntryKind.withdrawal &&
                    (confirmDestination ||
                        widget.periods
                                .where((p) => p.covers(timestamp))
                                .length >
                            1 ||
                        kind == EntryKind.savingsReturn))
                  DropdownButtonFormField<int>(
                    decoration: const InputDecoration(
                      labelText: 'Destination budget',
                    ),
                    initialValue: destination ?? -1,
                    items: [
                      if (kind != EntryKind.savingsReturn &&
                          kind != EntryKind.topUp)
                        const DropdownMenuItem(
                          value: -1,
                          child: Text('Unassigned'),
                        ),
                      for (final p in widget.periods.where(
                        (p) => p.covers(timestamp),
                      ))
                        DropdownMenuItem(
                          value: p.id,
                          child: Text(
                            p.name ?? DateFormat.yMMMd().format(p.start),
                          ),
                        ),
                    ],
                    onChanged: (id) => setState(() {
                      destination = id == -1 ? null : id;
                      confirmDestination = false;
                      error = null;
                    }),
                  ),
                if (confirmDestination)
                  TextButton(
                    onPressed: () => setState(() => confirmDestination = false),
                    child: const Text('Confirm destination'),
                  ),
                const SizedBox(height: ExpenseSpace.gap),
                if (!immediate) ...[
                  Wrap(
                    spacing: 6,
                    runSpacing: 2,
                    children: [
                      for (final tag in tags)
                        ChoiceChip(
                          label: Text(tag.label),
                          selected:
                              kind == EntryKind.purchase && tagId == tag.id,
                          onSelected: saving
                              ? null
                              : (_) => setState(() {
                                  tagId = tag.id;
                                  kind = EntryKind.purchase;
                                }),
                        ),
                      ChoiceChip(
                        label: const Text('Savings'),
                        selected: kind == EntryKind.savings,
                        onSelected: saving
                            ? null
                            : (_) => setState(() => kind = EntryKind.savings),
                      ),
                      ActionChip(
                        label: const Text('New category'),
                        onPressed: saving ? null : _addTag,
                      ),
                    ],
                  ),
                  ExpansionTile(
                    expansionAnimationStyle: ExpenseMotion.expansion(context),
                    tilePadding: EdgeInsets.zero,
                    title: const Text('Note and date'),
                    onExpansionChanged: (open) {
                      if (!open) _noteFocus.unfocus();
                    },
                    childrenPadding: const EdgeInsets.only(bottom: 8),
                    children: [
                      TextField(
                        controller: note,
                        focusNode: _noteFocus,
                        enabled: !saving,
                        decoration: const InputDecoration(
                          labelText: 'Note (optional)',
                        ),
                      ),
                      Wrap(
                        spacing: 8,
                        children: [
                          TextButton.icon(
                            icon: const Icon(Icons.calendar_today_outlined),
                            label: Text(DateFormat.yMMMd().format(timestamp)),
                            onPressed: saving
                                ? null
                                : () async {
                                    final day = await chooseDate(
                                      context,
                                      timestamp,
                                    );
                                    if (day == null || !mounted) return;
                                    final now = DateTime.now();
                                    final value = DateTime(
                                      day.year,
                                      day.month,
                                      day.day,
                                      timestamp.hour,
                                      timestamp.minute,
                                    );
                                    setState(() {
                                      final available = widget.periods
                                          .where((p) => p.covers(value))
                                          .toList();
                                      if (destination != null &&
                                          !available.any(
                                            (p) => p.id == destination,
                                          )) {
                                        destination = available.lastOrNull?.id;
                                        confirmDestination = true;
                                      }
                                      timestamp = value.isAfter(now)
                                          ? now
                                          : value;
                                      error = null;
                                    });
                                  },
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.schedule),
                            label: Text(DateFormat.jm().format(timestamp)),
                            onPressed: saving ? null : _pickTime,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Semantics(liveRegion: true, child: Text(error!)),
                  ),
                const SizedBox(height: 6),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: amount,
                  builder: (context, draft, label) => FilledButton(
                    onPressed: saving || (_parseAmount(draft.text) ?? 0) <= 0
                        ? null
                        : _save,
                    child: label,
                  ),
                  child: Text(saving ? 'Saving…' : action),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
