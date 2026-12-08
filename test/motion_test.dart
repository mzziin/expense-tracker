import 'package:expense_tracker/design/expense_motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('overlay and expansion durations respect reduced motion', (
    tester,
  ) async {
    late AnimationStyle overlay;
    late AnimationStyle expansion;
    Future<void> show({required bool reduced}) => tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: Builder(
          builder: (context) {
            overlay = ExpenseMotion.overlay(context);
            expansion = ExpenseMotion.expansion(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    await show(reduced: false);
    expect(overlay.duration, const Duration(milliseconds: 200));
    expect(overlay.reverseDuration, const Duration(milliseconds: 160));
    expect(expansion.duration, const Duration(milliseconds: 180));

    await show(reduced: true);
    expect(overlay.duration, Duration.zero);
    expect(overlay.reverseDuration, Duration.zero);
    expect(expansion.duration, Duration.zero);
  });
}
