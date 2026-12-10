import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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

class _EntrySheetState extends ConsumerState<EntrySheet>
    with WidgetsBindingObserver {
  final _keyboardInset = ValueNotifier<double>(0);
  late final _keypadChanges = Listenable.merge([noteFocus, _keyboardInset]);
  @override
  void didChangeMetrics() {
    if (!mounted || (!noteFocus.hasFocus && _keyboardInset.value == 0)) return;
    final view = View.of(context);
    final inset = view.viewInsets.bottom / view.devicePixelRatio;
    if (_keyboardInset.value > 0 && inset == 0 && noteFocus.hasFocus) {
      focus.requestFocus();
    }
    _keyboardInset.value = inset;
  }

  final noteFocus = FocusNode();
  int? destination;
  bool confirmDestination = false;
  final note = TextEditingController();
  final focus = FocusNode();
  late final String id;
  late EntryKind kind;
  late DateTime timestamp;
  late int? tagId;
  late List<ExpenseTag> tags;
  final amount = ValueNotifier<String>('');
  String? error;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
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
      amount.value =
          '${entry.amount ~/ 100}.${(entry.amount % 100).toString().padLeft(2, '0')}';
      note.text = entry.note ?? '';
    }
  }

  bool get immediate =>
      kind == EntryKind.topUp ||
      kind == EntryKind.withdrawal ||
      kind == EntryKind.savingsReturn;
  @override
  void dispose() {
    amount.dispose();
    WidgetsBinding.instance.removeObserver(this);
    _keyboardInset.dispose();
    noteFocus.dispose();
    note.dispose();
    focus.dispose();
    super.dispose();
  }

  void _key(String key) {
    if (saving) return;
    final current = amount.value;
    final next = key == '⌫'
        ? (current.isEmpty ? '' : current.substring(0, current.length - 1))
        : (key == '.' && current.isEmpty ? '0.' : '$current$key');
    if (next.isEmpty || parsePaise(next) != null) {
      amount.value = next;
      if (error != null) setState(() => error = null);
    }
  }

  Future<void> _save() async {
    final paise = parsePaise(amount.value) ?? 0;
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

  Widget _keypad(BuildContext context) {
    final mobile = switch (Theme.of(context).platform) {
      TargetPlatform.android || TargetPlatform.iOS => true,
      _ => false,
    };
    return ListenableBuilder(
      listenable: _keypadChanges,
      builder: (context, child) {
        final inset = _keyboardInset.value;
        final hidden = noteFocus.hasFocus || inset > 0;
        final view = View.of(context);
        // The keyboard first covers the system navigation padding.
        final overlap =
            (inset - view.viewPadding.bottom / view.devicePixelRatio).clamp(
              0.0,
              inset,
            );
        return _KeypadSpace(
          overlap: !mobile && hidden && inset == 0 ? double.infinity : overlap,
          child: Visibility(
            visible: !hidden,
            maintainState: true,
            maintainAnimation: true,
            maintainSize: true,
            child: child!,
          ),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final row in const ['123', '456', '789', '.0⌫'])
            Row(
              children: [
                for (final key in row.split(''))
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(3),
                      child: FilledButton.tonal(
                        style: FilledButton.styleFrom(
                          backgroundColor: ExpenseColors.canvas,
                          foregroundColor: ExpenseColors.ink,
                          minimumSize: const Size(48, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(17),
                          ),
                        ),
                        onPressed: saving
                            ? null
                            : () {
                                if (!focus.hasPrimaryFocus) {
                                  focus.requestFocus();
                                }
                                _key(key);
                              },
                        child: key == '⌫'
                            ? const Icon(
                                Icons.backspace_outlined,
                                semanticLabel: 'Backspace',
                              )
                            : Text(
                                key,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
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
      child: Focus(
        focusNode: focus,
        autofocus: true,
        onKeyEvent: (node, event) {
          if (!node.hasPrimaryFocus || event is! KeyDownEvent) {
            return KeyEventResult.ignored;
          }
          final key = event.character;
          if (event.logicalKey == LogicalKeyboardKey.enter ||
              event.logicalKey == LogicalKeyboardKey.numpadEnter) {
            _save();
          } else if (event.logicalKey == LogicalKeyboardKey.backspace) {
            _key('⌫');
          } else if (key != null && RegExp(r'^[0-9.]$').hasMatch(key)) {
            _key(key);
          } else {
            return KeyEventResult.ignored;
          }
          return KeyEventResult.handled;
        },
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
                  GestureDetector(
                    onTap: focus.requestFocus,
                    child: BalanceCard(
                      subtle: true,
                      child: ValueListenableBuilder<String>(
                        valueListenable: amount,
                        builder: (context, draft, _) => BalanceAmount(
                          draft.isEmpty ? '₹0' : '₹$draft',
                          compact: true,
                        ),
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
                      onPressed: () =>
                          setState(() => confirmDestination = false),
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
                        if (!open) focus.requestFocus();
                      },
                      childrenPadding: const EdgeInsets.only(bottom: 8),
                      children: [
                        TextField(
                          controller: note,
                          focusNode: noteFocus,
                          onSubmitted: (_) => focus.requestFocus(),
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
                                          destination =
                                              available.lastOrNull?.id;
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
                  _keypad(context),
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Semantics(liveRegion: true, child: Text(error!)),
                    ),
                  const SizedBox(height: 6),
                  ValueListenableBuilder<String>(
                    valueListenable: amount,
                    builder: (context, draft, label) => FilledButton(
                      onPressed: saving || (parsePaise(draft) ?? 0) <= 0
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
      ),
    );
  }
}

// Consume the keypad's real height before the keyboard starts moving the
// content above it. The overlay already applies the full inset below the form.
class _KeypadSpace extends SingleChildRenderObjectWidget {
  const _KeypadSpace({required this.overlap, required super.child});

  final double overlap;

  @override
  _RenderKeypadSpace createRenderObject(BuildContext context) =>
      _RenderKeypadSpace(overlap);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderKeypadSpace renderObject,
  ) {
    renderObject.overlap = overlap;
  }
}

class _RenderKeypadSpace extends RenderProxyBox {
  _RenderKeypadSpace(this._overlap);
  double _overlap;

  set overlap(double value) {
    if (_overlap == value) return;
    _overlap = value;
    markNeedsLayout();
  }

  Size _usableSize(BoxConstraints constraints, Size keypadSize) =>
      constraints.constrain(
        Size(
          keypadSize.width,
          (keypadSize.height - _overlap).clamp(0.0, keypadSize.height),
        ),
      );

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _usableSize(constraints, child!.getDryLayout(constraints));

  @override
  void performLayout() {
    child!.layout(constraints, parentUsesSize: true);
    size = _usableSize(constraints, child!.size);
  }
}
