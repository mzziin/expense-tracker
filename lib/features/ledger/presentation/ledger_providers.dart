import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/ledger.dart';

final repositoryProvider = Provider<LedgerRepository>((ref) {
  throw StateError('The app must provide a ledger repository.');
});

final ledgerProvider = StreamProvider(
  (ref) => ref.watch(repositoryProvider).watch(),
);
