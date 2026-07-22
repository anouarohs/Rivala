import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/demo/demo_fixtures.dart';
import 'package:rivala/core/demo/demo_mode.dart';
import 'package:rivala/core/models/coin_transaction.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Read-only access to the `coin_transactions` ledger.
///
/// RLS guarantees callers only see their own rows; the explicit `.eq('user_id',
/// ...)` clause is defense-in-depth. Writes are not exposed — the ledger is
/// server-owned and mutated only via Edge Functions / SQL RPCs.
class WalletRepository {
  WalletRepository(this._client);

  final SupabaseClient _client;

  static const int _defaultLimit = 50;

  /// Most recent ledger entries for the authenticated user, newest first.
  ///
  /// Returns an empty list when there is no active session (defensive — normally
  /// the caller should not reach this path unauthenticated, but the UI has no
  /// guaranteed session gate at the route level).
  Future<List<CoinTransaction>> getRecentTransactions({
    int limit = _defaultLimit,
    DateTime? before,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return const <CoinTransaction>[];

    var query =
        _client.from('coin_transactions').select().eq('user_id', userId);

    if (before != null) {
      query = query.lt('created_at', before.toIso8601String());
    }

    final rows = await query.order('created_at', ascending: false).limit(limit);

    return (rows as List<dynamic>)
        .map((row) => CoinTransaction.fromJson(row as Map<String, dynamic>))
        .toList(growable: false);
  }

  /// SHA-256 block hash of the `mining_blocks` row minted for transaction
  /// [txId], or null when no block exists (debits, IAP, stakes awaiting
  /// settlement). Single indexed lookup on `coin_tx_id` (0115/0123 wire
  /// every auto-mined block to its ledger row); RLS is own-only.
  ///
  /// Fail-soft: the Minted Stub simply hides its proof strip on null —
  /// a network blip must never break the wallet detail sheet.
  Future<String?> getBlockHashForTransaction(String txId) async {
    try {
      final row = await _client
          .from('mining_blocks')
          .select('block_hash')
          .eq('coin_tx_id', txId)
          .maybeSingle();
      return row?['block_hash'] as String?;
    } on PostgrestException {
      return null;
    } on Object {
      return null;
    }
  }
}

final walletRepositoryProvider = Provider<WalletRepository>((ref) {
  return WalletRepository(ref.watch(supabaseClientProvider));
});

/// Latest page of the authenticated user's coin ledger. AutoDispose so leaving
/// the wallet tab releases the snapshot; pull-to-refresh triggers re-fetch.
// S118 — demo wiring: an empty ledger made the wallet look broken rather
// than new. The fixture ledger is computed forward from an opening balance,
// so `balanceAfter` on the newest row always equals the HUD balance.
final recentCoinTransactionsProvider =
    FutureProvider.autoDispose<List<CoinTransaction>>((ref) {
  return ref.demoData(
    demo: () => DemoFixtures.coinTransactions,
    live: () => ref.watch(walletRepositoryProvider).getRecentTransactions(),
  );
});

/// Block hash backing one ledger row (S102 P1 — Minted Stub in the wallet
/// transaction detail sheet). Null = no block minted for this transaction.
/// AutoDispose family keyed by transaction id: opening a detail sheet costs
/// exactly one indexed lookup, closing it releases the snapshot.
final txBlockHashProvider =
    FutureProvider.autoDispose.family<String?, String>((ref, txId) {
  return ref.watch(walletRepositoryProvider).getBlockHashForTransaction(txId);
});

/// Paginator providing cursor-based access to historic transactions.
///
/// Use case: infinite scroll on `/profile/wallet`. Each call returns the next
/// page given the oldest `created_at` of the previous page as a `before`
/// cursor. Returns empty list when there is nothing older.
///
/// AutoDispose family keyed by the cursor so each page is cached
/// independently and can be invalidated targeted-ly.
final coinTransactionsPageProvider =
    FutureProvider.autoDispose.family<List<CoinTransaction>, DateTime?>(
  (ref, before) {
    return ref.watch(walletRepositoryProvider).getRecentTransactions(
          before: before,
        );
  },
);
