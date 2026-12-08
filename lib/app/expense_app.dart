import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../design/expense_theme.dart';
import '../design/expense_motion.dart';
import '../features/ledger/data/ledger_database.dart';
import '../features/ledger/presentation/screens.dart';
import '../features/ledger/presentation/ledger_providers.dart';

final _router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (_, _) => const Dashboard()),
    GoRoute(
      path: '/setup',
      pageBuilder: (context, state) => CustomTransitionPage<void>(
        key: state.pageKey,
        child: const BudgetSetup(),
        transitionDuration: ExpenseMotion.duration(
          context,
          ExpenseMotion.enter,
        ),
        reverseTransitionDuration: ExpenseMotion.duration(
          context,
          ExpenseMotion.exit,
        ),
        transitionsBuilder: (context, animation, _, child) {
          if (!ExpenseMotion.enabled(context)) return child;
          final position = animation.drive(
            Tween(
              begin: const Offset(0, .025),
              end: Offset.zero,
            ).chain(CurveTween(curve: ExpenseMotion.ease)),
          );
          return FadeTransition(
            opacity: animation.drive(CurveTween(curve: ExpenseMotion.ease)),
            child: SlideTransition(position: position, child: child),
          );
        },
      ),
    ),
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
        theme: expenseTheme,
      ),
    );
  }
}
