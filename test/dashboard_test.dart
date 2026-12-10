import 'package:drift/native.dart';
import 'package:expense_tracker/design/expense_theme.dart';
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
    await tester.runAsync(() async {
      final now = DateTime.now();
      await database.startPeriod(
        operationId: 'ended-budget',
        name: 'October allowance',
        now: now.subtract(const Duration(days: 40)),
        allowance: 90000,
        fixedCosts: const [],
      );
      await database.startPeriod(
        operationId: 'previous-budget',
        name: 'Previous allowance',
        now: now.subtract(const Duration(days: 10)),
        allowance: 300000,
        fixedCosts: const [],
      );
      final food = await database.select(database.tags).get();
      await database.saveEntry(
        LedgerEntry(
          id: 'previous-budget-purchase',
          kind: EntryKind.purchase,
          amount: 2500,
          at: now,
          tagId: food.first.id,
          note: 'Purchase from previous budget',
        ),
        now,
      );
      await database.startPeriod(
        operationId: 'dashboard-test',
        name: 'Current allowance',
        now: now,
        allowance: 800000,
        fixedCosts: const [FixedCost('Rent', 200000)],
      );
    });
    tester.view.physicalSize = const Size(480, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [repositoryProvider.overrideWithValue(database)],
        child: MaterialApp(theme: expenseTheme, home: const Dashboard()),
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
    final actionViewport = tester.getRect(
      find.byKey(const ValueKey('budget-actions')),
    );
    Rect buttonBounds(String label) => tester.getRect(
      find.ancestor(of: find.text(label), matching: find.byType(InkWell)).first,
    );
    final fixedCostsBounds = buttonBounds('Fixed costs');
    expect(
      buttonBounds('Top up').left,
      greaterThanOrEqualTo(actionViewport.left),
    );
    expect(buttonBounds('Savings · ₹0').right, lessThan(fixedCostsBounds.left));
    expect(actionViewport.right - fixedCostsBounds.left, closeTo(56, 1));
    expect(fixedCostsBounds.right, greaterThan(actionViewport.right));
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
    final miscellaneousLabel = find.text('Miscellaneous');
    expect(tester.widget<Text>(miscellaneousLabel).maxLines, 1);
    final labelBounds = tester.getRect(miscellaneousLabel);
    final cardBounds = tester.getRect(miscellaneousCard);
    expect(cardBounds.contains(labelBounds.topLeft), isTrue);
    expect(cardBounds.contains(labelBounds.bottomRight), isTrue);
    final foodTotal = find.descendant(of: foodCard, matching: find.text('₹0'));
    final miscellaneousTotal = find.descendant(
      of: miscellaneousCard,
      matching: find.text('₹0'),
    );
    expect(
      tester.getTopLeft(foodTotal).dy,
      tester.getTopLeft(miscellaneousTotal).dy,
    );
    tester.view.physicalSize = const Size(350, 1600);
    tester.platformDispatcher.textScaleFactorTestValue = 1.8;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(foodCard).dy,
      lessThan(tester.getTopLeft(miscellaneousCard).dy),
    );
    expect(tester.takeException(), isNull);
    tester.platformDispatcher.clearTextScaleFactorTestValue();
    tester.view.physicalSize = const Size(480, 1000);
    await tester.pumpAndSettle();
    expect(find.text('₹200'), findsOneWidget);
    Future<void> switchBudget(String name) async {
      await tester.tap(find.byType(DropdownButton<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('$name ·').last);
      await tester.pumpAndSettle();
    }

    await switchBudget('Previous allowance');
    expect(find.text('₹125'), findsOneWidget);
    expect(find.text('20 days left'), findsOneWidget);
    expect(find.text('Daily spending · ₹25'), findsOneWidget);
    expect(find.text('Top up'), findsOneWidget);
    await tester.tap(find.text('Add expense'));
    await tester.pumpAndSettle();
    final amountField = find.widgetWithText(TextField, 'Amount');
    await tester.enterText(amountField, '10');
    await tester.pump();
    await tester.tap(find.text('Save expense'));
    await tester.pump();
    await settleLedger();
    expect(find.text('₹115'), findsOneWidget);
    expect(find.text('Daily spending · ₹35'), findsOneWidget);

    await tester.tap(find.byTooltip('Manage budgets'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('October allowance · Ended'));
    await tester.pumpAndSettle();
    expect(find.text('₹900'), findsOneWidget);
    expect(find.text('Period ended'), findsOneWidget);
    await switchBudget('Current allowance');
    expect(find.text('₹200'), findsOneWidget);
    expect(find.text('Daily spending · ₹0'), findsOneWidget);
    expect(find.text('30 days left'), findsOneWidget);
    expect(find.text('Top up'), findsOneWidget);

    final actionStrip = find.byKey(const ValueKey('budget-actions'));
    final fixedCosts = find.text('Fixed costs');
    final savings = find.text('Savings · ₹0');
    expect(
      tester.getTopLeft(savings).dx,
      lessThan(tester.getTopLeft(fixedCosts).dx),
    );
    final beforeScroll = tester.getTopLeft(fixedCosts).dx;
    await tester.drag(actionStrip, const Offset(-220, 0));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(fixedCosts).dx, lessThan(beforeScroll));
    await tester.tap(fixedCosts);
    await tester.pumpAndSettle();
    expect(find.text('Rent'), findsOneWidget);
    expect(find.text('₹2,000'), findsOneWidget);
    await tester.tap(find.byTooltip('Close fixed costs'));
    await tester.pumpAndSettle();

    tester.view.viewPadding = const FakeViewPadding(bottom: 24);
    tester.view.padding = const FakeViewPadding(bottom: 24);
    addTearDown(tester.view.resetViewPadding);
    addTearDown(tester.view.resetPadding);
    await tester.tap(find.text('Add expense'));
    await tester.pumpAndSettle();
    final amountInput = find.descendant(
      of: amountField,
      matching: find.byType(EditableText),
    );
    expect(tester.widget<EditableText>(amountInput).focusNode.hasFocus, isTrue);
    expect(
      tester.widget<TextField>(amountField).keyboardType,
      const TextInputType.numberWithOptions(decimal: true),
    );
    expect(find.widgetWithText(FilledButton, '1'), findsNothing);
    await tester.enterText(amountField, '120,00');
    await tester.pump();
    expect(tester.widget<TextField>(amountField).controller!.text, '120.00');
    await tester.enterText(amountField, '120.001');
    await tester.pump();
    expect(tester.widget<TextField>(amountField).controller!.text, '120.00');
    await tester.tap(find.text('Note and date'));
    await tester.pumpAndSettle();
    final note = find.widgetWithText(TextField, 'Note (optional)');
    final noteInput = find.descendant(
      of: note,
      matching: find.byType(EditableText),
    );
    final sheetViewport = find
        .ancestor(of: note, matching: find.byType(SingleChildScrollView))
        .first;
    final initialTop = tester.getTopLeft(sheetViewport).dy;
    final dashboardButton = find.byType(FloatingActionButton);
    final dashboardBottom = tester.getBottomLeft(dashboardButton).dy;
    await tester.enterText(note, 'Keyboard draft');
    addTearDown(tester.view.resetViewInsets);
    var previousTop = initialTop;
    var previousInset = 0.0;
    for (final inset in [0.0, 12.0, 40.0, 100.0, 160.0, 260.0, 350.0]) {
      tester.view.viewInsets = FakeViewPadding(bottom: inset);
      tester.view.padding = FakeViewPadding(bottom: (24 - inset).clamp(0, 24));
      await tester.pump();
      final top = tester.getTopLeft(sheetViewport).dy;
      expect(top, lessThanOrEqualTo(previousTop + 1));
      expect(previousTop - top, lessThanOrEqualTo(inset - previousInset + 1));
      expect(
        tester.getBottomLeft(sheetViewport).dy,
        lessThanOrEqualTo(1000 - inset),
      );
      expect(tester.getBottomLeft(dashboardButton).dy, dashboardBottom);
      expect(tester.widget<EditableText>(noteInput).focusNode.hasFocus, isTrue);
      expect(find.text('Keyboard draft'), findsOneWidget);
      expect(
        tester.widget<EditableText>(amountInput).focusNode.hasFocus,
        isFalse,
      );
      previousTop = top;
      previousInset = inset;
    }
    tester.view.resetViewInsets();
    tester.view.padding = const FakeViewPadding(bottom: 24);
    await tester.pumpAndSettle();
    tester.view.resetViewPadding();
    tester.view.resetPadding();
    await tester.enterText(note, '');
    await tester.tap(find.text('Note and date'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(amountField).controller!.text, '120.00');
    await tester.tap(amountField);
    await tester.pumpAndSettle();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    await settleLedger();
    expect(find.text('₹80'), findsOneWidget);

    final menu = find.byTooltip('Entry actions');
    await tester.scrollUntilVisible(
      menu,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await Scrollable.ensureVisible(tester.element(menu), alignment: 0.5);
    await tester.pumpAndSettle();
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
    final deleteBudget = find.text('Delete budget');
    await tester.ensureVisible(deleteBudget);
    await tester.tap(deleteBudget);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Budget deleted'), findsNothing);
    expect(find.text('Daily spending · ₹120'), findsOneWidget);

    await tester.tap(deleteBudget);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete budget'));
    await tester.pump();
    await settleLedger();
    expect(find.text('Budget deleted'), findsOneWidget);
    expect(find.text('₹115'), findsOneWidget);
    expect(find.text('Daily spending · ₹35'), findsOneWidget);
    expect(find.text('Purchase from previous budget'), findsOneWidget);
    expect(find.text('₹120'), findsNothing);
    expect(find.textContaining('Current allowance'), findsNothing);
    final renameBudget = find.byTooltip('Edit budget');
    await tester.ensureVisible(renameBudget);
    await tester.pumpAndSettle();
    await tester.tap(renameBudget);
    await tester.pumpAndSettle();
    expect(find.text('Previous allowance'), findsWidgets);
    final budgetName = find.widgetWithText(TextField, 'Budget name');
    final duration = find.widgetWithText(TextField, 'Duration (days)');
    await tester.enterText(budgetName, '  Campus allowance  ');
    await tester.enterText(duration, '0');
    await tester.tap(find.text('Save budget'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Enter a positive whole number'),
      findsOneWidget,
    );
    await tester.enterText(duration, '20');
    await tester.tap(find.text('Save budget'));
    await tester.pump();
    await settleLedger();
    expect(find.text('Campus allowance'), findsNothing);
    expect(find.byTooltip('Edit budget'), findsOneWidget);
    expect(find.textContaining('Campus allowance ·'), findsOneWidget);
    expect(find.text('10 days left'), findsOneWidget);
    expect(find.text('₹265'), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      closeTo(265 / 300, .001),
    );
    expect(find.text('Daily spending · ₹35'), findsOneWidget);

    final addCategory = find.byTooltip('Add category');
    await tester.ensureVisible(addCategory);
    await tester.pumpAndSettle();
    await tester.tap(addCategory);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Books');
    await tester.tap(find.widgetWithText(FilledButton, 'Add category'));
    await tester.pump();
    await settleLedger();
    expect(find.text('Books'), findsOneWidget);
    final balance = find.text('₹265');
    final balanceText = tester.widget<Text>(balance);
    await tester.ensureVisible(find.text('Books'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Books'));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(balance), same(balanceText));
    expect(find.text('Daily spending · ₹35'), findsOneWidget);
    final clear = find.text('Filtered · ₹0 · Clear');
    await tester.ensureVisible(clear);
    await tester.pumpAndSettle();
    expect(find.text('No entries for this date.'), findsOneWidget);
    await tester.tap(clear);
    await tester.pumpAndSettle();
    expect(find.text('Purchase from previous budget'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
