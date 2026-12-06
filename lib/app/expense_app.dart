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
            seedColor: const Color(0xffffa074),
            brightness: Brightness.dark,
            surface: const Color(0xff252425),
          ),
          scaffoldBackgroundColor: const Color(0xff171617),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xff171617),
            elevation: 0,
            scrolledUnderElevation: 0,
          ),
          bottomSheetTheme: const BottomSheetThemeData(
            backgroundColor: Color(0xff222124),
            showDragHandle: true,
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: Color(0xffffb58c),
            foregroundColor: Color(0xff301b14),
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
            fillColor: const Color(0xff2c2a2c),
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
