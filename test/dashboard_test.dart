import 'package:drift/native.dart';
import 'package:expense_tracker/features/ledger/data/ledger_database.dart';
import 'package:expense_tracker/features/ledger/domain/ledger.dart';
import 'package:expense_tracker/features/ledger/presentation/ledger_providers.dart';
import 'package:expense_tracker/features/ledger/presentation/screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('quick entry updates the dashboard and Undo restores it', (
    tester,
  ) async {
    final database = LedgerDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await tester.runAsync(
      () => database.startPeriod(
        operationId: 'dashboard-test',
        now: DateTime.now(),
        allowance: 800000,
        fixedCosts: const [FixedCost('Rent', 200000)],
      ),
    );
    tester.view.physicalSize = const Size(480, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [repositoryProvider.overrideWithValue(database)],
        child: const MaterialApp(home: Dashboard()),
      ),
    );

    Future<void> settleLedger() async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
    }

    await settleLedger();
    tester.view.physicalSize = const Size(350, 1000);
    await tester.pumpAndSettle();
    final foodCard = find
        .ancestor(of: find.text('Food'), matching: find.byType(InkWell))
        .first;
    final miscellaneousCard = find
        .ancestor(
          of: find.text('Miscellaneous'),
          matching: find.byType(InkWell),
        )
        .first;
    expect(
      tester.getTopLeft(foodCard).dy,
      tester.getTopLeft(miscellaneousCard).dy,
    );
    expect(tester.getSize(foodCard), tester.getSize(miscellaneousCard));
    final foodTotal = find.descendant(of: foodCard, matching: find.text('₹0'));
    final miscellaneousTotal = find.descendant(
      of: miscellaneousCard,
      matching: find.text('₹0'),
    );
    expect(
      tester.getTopLeft(foodTotal).dy,
      tester.getTopLeft(miscellaneousTotal).dy,
    );
    tester.view.physicalSize = const Size(480, 1000);
    await tester.pumpAndSettle();
    expect(find.text('₹200'), findsOneWidget);
    await tester.tap(find.text('Add expense'));
    await tester.pumpAndSettle();
    for (final digit in ['1', '2', '0']) {
      await tester.tap(find.widgetWithText(FilledButton, digit));
      await tester.pump();
    }
    await tester.tap(find.text('Save expense'));
    await tester.pump();
    await settleLedger();
    expect(find.text('₹80'), findsOneWidget);

    final menu = find.byTooltip('Entry actions');
    await tester.scrollUntilVisible(
      menu,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(menu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pump();
    await settleLedger();
    expect(find.text('₹200'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pump();
    await settleLedger();
    expect(find.text('₹80'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
