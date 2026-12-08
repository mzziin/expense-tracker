import 'package:expense_tracker/design/expense_motion.dart';
import 'package:expense_tracker/design/expense_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('pressed buttons give feedback and cancelled presses reset', (
    tester,
  ) async {
    var presses = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: expenseTheme,
        home: Scaffold(
          body: Center(
            child: FilledButton(
              onPressed: () => presses++,
              child: const Text('Save'),
            ),
          ),
        ),
      ),
    );
    final label = find.text('Save');
    final scale = find.ancestor(
      of: label,
      matching: find.byType(AnimatedScale),
    );
    final gesture = await tester.startGesture(tester.getCenter(label));
    await tester.pump(const Duration(milliseconds: 110));
    expect(tester.widget<AnimatedScale>(scale).scale, .95);
    expect(presses, 0);
    await gesture.cancel();
    await tester.pumpAndSettle();
    expect(tester.widget<AnimatedScale>(scale).scale, 1);
    expect(presses, 0);
    await tester.tap(label);
    expect(presses, 1);
  });

  testWidgets('reduced motion switches content immediately', (tester) async {
    Future<void> show(String text, {required bool reduced}) =>
        tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(disableAnimations: reduced),
              child: MotionSwap(child: Text(text, key: ValueKey(text))),
            ),
          ),
        );

    await show('First', reduced: false);
    await show('Second', reduced: false);
    expect(find.text('First'), findsOneWidget);
    expect(find.text('Second'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('First'), findsNothing);

    await show('Third', reduced: true);
    expect(find.byType(AnimatedSwitcher), findsNothing);
    expect(find.text('Second'), findsNothing);
    expect(find.text('Third'), findsOneWidget);
  });
}
