import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/ledger/data/ledger_database.dart';
import '../features/ledger/presentation/screens.dart';
import '../features/ledger/presentation/ledger_providers.dart';

final _router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (_, _) => const Dashboard()),
    GoRoute(path: '/setup', builder: (_, _) => const BudgetSetup()),
  ],
);

class ExpenseApp extends StatelessWidget {
  const ExpenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        repositoryProvider.overrideWith((ref) {
          final database = LedgerDatabase();
          ref.onDispose(database.close);
          return database;
        }),
      ],
      child: MaterialApp.router(
        title: 'Expense Tracker',
        debugShowCheckedModeBanner: false,
        routerConfig: _router,
        theme: ThemeData(
          fontFamily: 'Inter',
          brightness: Brightness.light,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xffb6ff00),
            brightness: Brightness.light,
            surface: const Color(0xfff7f9f2),
            primary: const Color(0xff456400),
            onPrimary: Colors.white,
            onSurface: const Color(0xff202817),
            outlineVariant: const Color(0xffcdd8bd),
          ),
          scaffoldBackgroundColor: Colors.white,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            elevation: 0,
            scrolledUnderElevation: 0,
          ),
          bottomSheetTheme: const BottomSheetThemeData(
            backgroundColor: Color(0xfff7f9f2),
            showDragHandle: true,
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: Color(0xffb6ff00),
            foregroundColor: Color(0xff000000),
            shape: StadiumBorder(),
            elevation: 0,
          ),
          chipTheme: const ChipThemeData(
            shape: StadiumBorder(),
            showCheckmark: false,
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              minimumSize: const Size(44, 48),
              backgroundColor: const Color(0xffb6ff00),
              foregroundColor: const Color(0xff202817),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color(0xfff0f4e8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
    );
  }
}
