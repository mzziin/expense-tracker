import 'package:flutter/material.dart';

import '../domain/ledger.dart';

int? parseBudgetDuration(String value, DateTime start) {
  final days = int.tryParse(value.trim(), radix: 10);
  return days != null && BudgetPeriod.validDuration(start, days) ? days : null;
}

class BudgetDurationField extends StatelessWidget {
  const BudgetDurationField({
    super.key,
    required this.controller,
    required this.start,
    required this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.validate = false,
  });

  final TextEditingController controller;
  final DateTime start;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;
  final bool validate;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.done,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        labelText: 'Duration (days)',
        errorText:
            validate && parseBudgetDuration(controller.text, start) == null
            ? 'Enter a positive whole number within the calendar range.'
            : null,
      ),
    );
  }
}
