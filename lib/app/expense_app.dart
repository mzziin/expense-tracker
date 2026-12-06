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
            seedColor: const Color(0xff91e2b8),
            brightness: Brightness.dark,
            surface: const Color(0xff202521),
          ),
          scaffoldBackgroundColor: const Color(0xff151916),
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(),
          ),
        ),
      ),
    );
  }
}
