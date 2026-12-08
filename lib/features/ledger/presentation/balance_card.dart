import 'package:flutter/material.dart';

import '../../../design/expense_theme.dart';

class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key, required this.child, this.subtle = false});
  final Widget child;
  final bool subtle;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: subtle ? ExpenseColors.lavender : ExpenseColors.sky,
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(ExpenseSpace.radius),
      ),
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.all(ExpenseSpace.section),
          child: child,
        ),
      ),
    );
  }
}

class BalanceAmount extends StatelessWidget {
  const BalanceAmount(
    this.amount, {
    super.key,
    this.compact = false,
    this.color,
    this.semanticsLabel,
  });
  final String amount;
  final bool compact;
  final Color? color;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final typography = Theme.of(context).textTheme;
    final style = compact ? typography.displayMedium : typography.displayLarge;
    return FittedBox(
      alignment: AlignmentDirectional.centerStart,
      fit: BoxFit.scaleDown,
      child: Text(
        amount,
        maxLines: 1,
        semanticsLabel: semanticsLabel,
        style: style?.copyWith(color: color ?? ExpenseColors.ink),
      ),
    );
  }
}
