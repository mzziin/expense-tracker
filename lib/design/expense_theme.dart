import 'package:flutter/material.dart';

import 'expense_motion.dart';

abstract final class ExpenseColors {
  static const canvas = Color(0xfff5f7fb);
  static const surface = Colors.white;
  static const field = Color(0xffedf1f7);
  static const ink = Color(0xff14212c);
  static const muted = Color(0xff4d5d6d);
  static const sky = Color(0xffdceefa);
  static const lavender = Color(0xffe9e8fb);
  static const savings = Color(0xff176548);
  static const low = Color(0xff785119);
  static const overspent = Color(0xffa33248);
  static const track = Color(0xffb9d3e3);
}

abstract final class ExpenseSpace {
  static const tight = 6.0;
  static const gap = 12.0;
  static const inset = 20.0;
  static const section = 24.0;
  static const radius = 24.0;
}

const tabularMoney = TextStyle(
  fontFamily: 'Inter',
  fontFeatures: [FontFeature.tabularFigures()],
);

final expenseTheme = _buildTheme();

ThemeData _buildTheme() {
  final colors = ColorScheme.fromSeed(
    brightness: Brightness.light,
    seedColor: const Color(0xff315b76),
    surface: ExpenseColors.surface,
    onSurface: ExpenseColors.ink,
    onSurfaceVariant: ExpenseColors.muted,
    primary: ExpenseColors.ink,
    onPrimary: Colors.white,
    primaryContainer: ExpenseColors.sky,
    onPrimaryContainer: ExpenseColors.ink,
    secondaryContainer: ExpenseColors.lavender,
    onSecondaryContainer: ExpenseColors.ink,
    error: ExpenseColors.overspent,
  );
  final theme = ThemeData(
    colorScheme: colors,
    fontFamily: 'Quicksand',
    fontFamilyFallback: const ['Inter'],
    scaffoldBackgroundColor: ExpenseColors.canvas,
  );
  final display = theme.textTheme.displayLarge!
      .merge(tabularMoney)
      .copyWith(
        fontSize: 58,
        height: 1.06,
        letterSpacing: -2.4,
        fontWeight: FontWeight.w700,
        fontVariations: const [FontVariation('wght', 700)],
      );
  const pill = StadiumBorder();
  const cardShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(ExpenseSpace.radius)),
  );
  return theme.copyWith(
    textTheme: theme.textTheme.copyWith(
      displayLarge: display,
      displayMedium: display.copyWith(fontSize: 46, letterSpacing: -1.8),
      displaySmall: display.copyWith(fontSize: 40, letterSpacing: -1.3),
      titleLarge: theme.textTheme.titleLarge!.copyWith(
        fontSize: 25,
        fontWeight: FontWeight.w700,
        fontVariations: const [FontVariation('wght', 700)],
      ),
      titleMedium: theme.textTheme.titleMedium!.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        fontVariations: const [FontVariation('wght', 700)],
      ),
      bodyMedium: theme.textTheme.bodyMedium!.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: ExpenseColors.canvas,
      foregroundColor: ExpenseColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: ExpenseColors.surface,
      shape: cardShape,
      showDragHandle: true,
    ),
    dialogTheme: const DialogThemeData(shape: cardShape),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: ExpenseColors.ink,
      foregroundColor: ExpenseColors.surface,
      shape: pill,
      elevation: 0,
    ),
    chipTheme: const ChipThemeData(
      shape: pill,
      side: BorderSide.none,
      backgroundColor: ExpenseColors.surface,
      selectedColor: ExpenseColors.lavender,
      showCheckmark: false,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: pill,
        minimumSize: const Size(48, 48),
        animationDuration: ExpenseMotion.press,
        foregroundBuilder: ExpenseMotion.pressContent,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: pill,
        side: BorderSide.none,
        backgroundColor: ExpenseColors.surface,
        minimumSize: const Size(48, 48),
        animationDuration: ExpenseMotion.press,
        foregroundBuilder: ExpenseMotion.pressContent,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        animationDuration: ExpenseMotion.press,
        foregroundBuilder: ExpenseMotion.pressContent,
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: ExpenseColors.field,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(ExpenseSpace.inset)),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(ExpenseSpace.inset)),
        borderSide: BorderSide(color: ExpenseColors.ink, width: 2),
      ),
    ),
  );
}
