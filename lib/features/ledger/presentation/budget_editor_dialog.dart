import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../design/expense_motion.dart';
import '../../../design/expense_theme.dart';
import '../../../design/keyboard_viewport.dart';
import '../domain/ledger.dart';
import 'budget_duration_field.dart';

Future<int?> showBudgetEditor(
  BuildContext context,
  BudgetPeriod period,
  String name,
  Future<void> Function(String, int) save,
) => showDialog<int>(
  context: context,
  animationStyle: ExpenseMotion.overlay(context),
  builder: (_) => KeyboardViewport(
    child: _BudgetEditor(period: period, initialName: name, save: save),
  ),
);

class _BudgetEditor extends StatefulWidget {
  const _BudgetEditor({
    required this.period,
    required this.initialName,
    required this.save,
  });

  final BudgetPeriod period;
  final String initialName;
  final Future<void> Function(String, int) save;

  @override
  State<_BudgetEditor> createState() => _BudgetEditorState();
}

class _BudgetEditorState extends State<_BudgetEditor> {
  late final name = TextEditingController(text: widget.initialName);
  late final duration = TextEditingController(
    text: '${widget.period.durationDays}',
  );
  bool saving = false;
  bool validate = false;
  String? error;

  @override
  void dispose() {
    name.dispose();
    duration.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (saving) return;
    final days = parseBudgetDuration(duration.text, widget.period.start);
    setState(() {
      validate = true;
      error = null;
    });
    if (days == null || name.text.trim().isEmpty) return;
    setState(() => saving = true);
    try {
      await widget.save(name.text, days);
      if (mounted) Navigator.pop(context, days);
    } catch (failure) {
      if (!mounted) return;
      setState(() {
        saving = false;
        error = failure is FormatException
            ? failure.message
            : 'Could not save. Try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final days = parseBudgetDuration(duration.text, widget.period.start);
    return AlertDialog(
      title: const Text('Edit budget'),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: name,
            enabled: !saving,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() => error = null),
            decoration: InputDecoration(
              labelText: 'Budget name',
              errorText: validate && name.text.trim().isEmpty
                  ? 'Enter a budget name.'
                  : null,
            ),
          ),
          const SizedBox(height: ExpenseSpace.gap),
          BudgetDurationField(
            controller: duration,
            start: widget.period.start,
            validate: validate,
            enabled: !saving,
            onChanged: (_) => setState(() => error = null),
            onSubmitted: (_) => _save(),
          ),
          if (days != null) ...[
            const SizedBox(height: ExpenseSpace.gap),
            Text(
              'Ends ${DateFormat.yMMMd().format(BudgetPeriod.endDate(widget.period.start, days))}',
            ),
          ],
          if (error != null) ...[
            const SizedBox(height: ExpenseSpace.gap),
            Semantics(liveRegion: true, child: Text(error!)),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: saving ? null : _save,
          child: Text(saving ? 'Saving…' : 'Save budget'),
        ),
      ],
    );
  }
}
