/// Append-only ledger entry from the `coin_transactions` table.
///
/// Schema: migrations/0007_economy.sql (base) + 0040_daily_rewards.sql (extended).
/// RLS: users can only SELECT their own rows (auth.uid() = user_id); UPDATE / DELETE
/// are revoked at the role level, so this model is effectively read-only on the
/// client.
class CoinTransaction {
  const CoinTransaction({
    required this.id,
    required this.userId,
    required this.amount,
    required this.balanceAfter,
    required this.reason,
    required this.createdAt,
    this.referenceId,
    this.metadata,
  });

  factory CoinTransaction.fromJson(Map<String, dynamic> json) {
    return CoinTransaction(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      amount: (json['amount'] as num).toInt(),
      balanceAfter: (json['balance_after'] as num).toInt(),
      reason: json['reason'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      referenceId: json['reference_id'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  final String id;
  final String userId;

  /// Signed amount: positive = credit, negative = debit.
  final int amount;

  /// Running balance immediately after this transaction was applied.
  final int balanceAfter;

  /// Maps to the `coin_tx_reason` Postgres enum. The wallet UI i18n keys
  /// `wallet.reason.$reason` must stay in sync with this set.
  final String reason;

  final DateTime createdAt;
  final String? referenceId;
  final Map<String, dynamic>? metadata;

  /// Convenience: `amount > 0` means the user earned coins.
  bool get isCredit => amount > 0;
}
