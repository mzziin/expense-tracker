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

class EntrySheet extends ConsumerStatefulWidget {
  const EntrySheet({
    super.key,
    required this.tags,
    required this.date,
    this.initialTag,
    this.entry,
    this.kind,
  });

  final List<ExpenseTag> tags;
  final DateTime date;
  final int? initialTag;
  final LedgerEntry? entry;
  final EntryKind? kind;

  @override
  ConsumerState<EntrySheet> createState() => _EntrySheetState();
}

class _EntrySheetState extends ConsumerState<EntrySheet> {
  final note = TextEditingController();
  final focus = FocusNode();
  late final String id;
  late EntryKind kind;
  late DateTime timestamp;
  late int? tagId;
  late List<ExpenseTag> tags;
  String amount = '';
  String? error;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    id = entry?.id ?? const Uuid().v4();
    kind = entry?.kind ?? widget.kind ?? EntryKind.purchase;
    tagId = entry?.tagId ?? widget.initialTag;
    tags = [...widget.tags];
    final now = DateTime.now();
    final day = kind == EntryKind.topUp ? now : widget.date;
    timestamp =
        entry?.at ??
        DateTime(day.year, day.month, day.day, now.hour, now.minute);
    if (entry != null) {
      amount =
          '${entry.amount ~/ 100}.${(entry.amount % 100).toString().padLeft(2, '0')}';
      note.text = entry.note ?? '';
    }
  }

  @override
  void dispose() {
    note.dispose();
    focus.dispose();
    super.dispose();
  }

  void _key(String key) {
    if (saving) return;
    final next = key == '⌫'
        ? (amount.isEmpty ? '' : amount.substring(0, amount.length - 1))
        : (key == '.' && amount.isEmpty ? '0.' : '$amount$key');
    if (next.isEmpty || parsePaise(next) != null) {
      setState(() {
        amount = next;
        error = null;
      });
    }
  }

  Future<void> _save() async {
    if (saving || (parsePaise(amount) ?? 0) <= 0) return;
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
              amount: parsePaise(amount)!,
              at: kind == EntryKind.topUp ? now : timestamp,
              tagId: kind == EntryKind.purchase ? tagId : null,
              note: note.text.trim().isEmpty ? null : note.text.trim(),
            ),
            now,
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
    var name = '';
    final result = await showDialog<String>(
      context: context,
      animationStyle: ExpenseMotion.overlay(context),
      builder: (context) => AlertDialog(
        title: const Text('New expense tag'),
        content: TextField(
          autofocus: true,
          onChanged: (value) => name = value,
          onSubmitted: (value) => Navigator.pop(context, value.trim()),
          decoration: const InputDecoration(labelText: 'Tag name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, name.trim()),
            child: const Text('Add tag'),
          ),
        ],
      ),
    );
    if (!mounted || result == null || result.isEmpty) return;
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
          padding: EdgeInsets.fromLTRB(
            ExpenseSpace.inset,
            ExpenseSpace.gap,
            ExpenseSpace.inset,
            ExpenseSpace.inset + MediaQuery.viewInsetsOf(context).bottom,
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
                                },
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      if (kind != EntryKind.topUp)
                        Text(DateFormat.MMMd().format(timestamp)),
                    ],
                  ),
                  const SizedBox(height: ExpenseSpace.gap),
                  BalanceCard(
                    subtle: true,
                    child: BalanceAmount(
                      amount.isEmpty ? '₹0' : '₹$amount',
                      compact: true,
                    ),
                  ),
                  const SizedBox(height: ExpenseSpace.gap),
                  if (kind != EntryKind.topUp) ...[
                    Wrap(
                      spacing: 6,
                      runSpacing: 2,
                      children: [
                        for (final tag in tags)
                          ChoiceChip(
                            chipAnimationStyle: ExpenseMotion.chips(context),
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
                          chipAnimationStyle: ExpenseMotion.chips(context),
                          label: const Text('Savings'),
                          selected: kind == EntryKind.savings,
                          onSelected: saving
                              ? null
                              : (_) => setState(() => kind = EntryKind.savings),
                        ),
                        ActionChip(
                          label: const Text('New tag'),
                          onPressed: saving ? null : _addTag,
                        ),
                      ],
                    ),
                    ExpansionTile(
                      expansionAnimationStyle: ExpenseMotion.expansion(context),
                      tilePadding: EdgeInsets.zero,
                      title: const Text('Note and date'),
                      childrenPadding: const EdgeInsets.only(bottom: 8),
                      children: [
                        TextField(
                          controller: note,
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
                                        focus.requestFocus();
                                        _key(key);
                                      },
                                child: key == '⌫'
                                    ? const Icon(
                                        Icons.backspace_outlined,
                                        semanticLabel: 'Backspace',
                                      )
                                    : Text(
                                        key,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  AnimatedSize(
                    alignment: Alignment.topCenter,
                    duration: ExpenseMotion.duration(
                      context,
                      ExpenseMotion.change,
                    ),
                    curve: ExpenseMotion.ease,
                    child: error == null
                        ? const SizedBox.shrink()
                        : Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Semantics(
                              liveRegion: true,
                              child: Text(error!),
                            ),
                          ),
                  ),
                  const SizedBox(height: 6),
                  FilledButton(
                    onPressed: saving || (parsePaise(amount) ?? 0) <= 0
                        ? null
                        : _save,
                    child: MotionSwap(
                      child: Text(
                        saving ? 'Saving…' : action,
                        key: ValueKey(saving ? 'saving' : action),
                      ),
                    ),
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
