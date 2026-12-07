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
          brightness: Brightness.dark,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xff46e6ff),
            brightness: Brightness.dark,
            surface: const Color(0xff101619),
            primary: const Color(0xff46e6ff),
            onPrimary: Colors.black,
            onSurface: const Color(0xfff0f6f8),
            outlineVariant: const Color(0xff20343c),
          ),
          scaffoldBackgroundColor: const Color(0xff000000),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xff000000),
            elevation: 0,
            scrolledUnderElevation: 0,
          ),
          bottomSheetTheme: const BottomSheetThemeData(
            backgroundColor: Color(0xff101619),
            showDragHandle: true,
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: Color(0xff46e6ff),
            foregroundColor: Color(0xff000000),
            shape: StadiumBorder(),
            elevation: 0,
          ),
          chipTheme: const ChipThemeData(
            shape: StadiumBorder(),
            showCheckmark: false,
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(minimumSize: const Size(44, 48)),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color(0xff172126),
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
