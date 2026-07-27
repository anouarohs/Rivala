import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' as intl;
import 'package:rivala/core/analytics/analytics_events.dart';
import 'package:rivala/core/analytics/analytics_service.dart';
import 'package:rivala/core/models/coin_transaction.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/wallet/data/wallet_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/primitives/coin_odometer.dart';
import 'package:rivala/shared/primitives/minted_stub.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/empty_state_widget.dart';

/// Read-only wallet screen over `coin_transactions` (RLS-gated to auth.uid()).
///
/// Balance header reuses the global `coinBalanceProvider` real-time stream;
/// the ledger list is a one-shot fetch of the 50 most recent entries with
/// pull-to-refresh. Cursor-based pagination is tracked as follow-up in TODO.md.
class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key});

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(analyticsServiceProvider)
          .track(AnalyticsEvents.profileWalletOpened);
    });
  }

  @override
  Widget build(BuildContext context) {
    final txAsync = ref.watch(recentCoinTransactionsProvider);
    final balanceAsync = ref.watch(coinBalanceProvider);

    // S100 Floodlight Material — aurora + grain via ArenaScaffold; the
    // app bar goes transparent so the backdrop reads through the chrome.
    return ArenaScaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.foreground,
            size: 20,
          ),
        ),
        title: Text(
          'wallet.title'.tr(),
          style: const TextStyle(
            color: AppColors.foreground,
            fontSize: 16,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.1,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(recentCoinTransactionsProvider),
        color: AppColors.primary,
        child: Column(
          children: [
            _BalanceHeader(balanceAsync: balanceAsync),
            Expanded(
              child: txAsync.when(
                data: (transactions) => _TransactionList(
                  transactions: transactions,
                ),
                loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
                error: (_, __) => _ErrorState(
                  onRetry: () => ref.invalidate(recentCoinTransactionsProvider),
                ),
              ),
            ),
            const _DisclaimerFooter(),
          ],
        ),
      ),
    );
  }
}

class _BalanceHeader extends StatelessWidget {
  const _BalanceHeader({required this.balanceAsync});

  final AsyncValue<int> balanceAsync;

  @override
  Widget build(BuildContext context) {
    final balance = balanceAsync.valueOrNull ?? 0;

    return Container(
      margin: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'wallet.balance_label'.tr(),
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Icon(
                      Icons.monetization_on,
                      color: AppColors.primary,
                      size: 28,
                    ),
                    const SizedBox(width: 6),
                    // S102 — hero balance rolls prev→new with a glow bloom
                    // on every mined gain (Scoreboard Numerals baked in).
                    CoinOdometer(
                      value: balance,
                      fontSize: 28,
                      color: AppColors.foreground,
                    ),
                  ],
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => context.push('/profile/store'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.background,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: const Icon(Icons.add, size: 16),
            label: Text(
              'wallet.buy_coins'.tr(),
              style: BrandTypography.display(
                fontWeight: FontWeight.w700,
                fontSize: 12,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionList extends StatelessWidget {
  const _TransactionList({required this.transactions});

  final List<CoinTransaction> transactions;

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: 80),
          EmptyStateWidget(
            icon: Icons.receipt_long_outlined,
            title: 'wallet.empty_title'.tr(),
            subtitle: 'wallet.empty_subtitle'.tr(),
            ctaLabel: 'wallet.empty_cta'.tr(),
            // S119 — `/predict` n'existe pas dans le router : le CTA de l'etat
            // vide du portefeuille ne menait NULLE PART. L'accueil porte le
            // hero de prono, c'est la bonne destination.
            onCta: () => context.go('/'),
          ),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 24),
      itemCount: transactions.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) =>
          _TransactionTile(tx: transactions[index]),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.tx});

  final CoinTransaction tx;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final dateFormat = intl.DateFormat.yMMMd(locale).add_Hm();
    final numberFormat = intl.NumberFormat.decimalPattern(locale);
    final amountColor = tx.isCredit ? AppColors.profit : AppColors.loss;
    final amountPrefix = tx.isCredit ? '+' : '';
    final reasonLabel = _reasonLabelFor(tx);

    // S102 P1 — tapping a ledger row opens the Minted Stub detail sheet
    // (the row's mining-block proof when one exists).
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        _showTransactionDetailSheet(context, tx);
      },
      child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: amountColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _iconForReason(tx.reason),
              color: amountColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reasonLabel,
                  style: BrandTypography.body(
                    color: AppColors.foreground,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  dateFormat.format(tx.createdAt.toLocal()),
                  style: BrandTypography.body(
                    color: AppColors.mutedForeground,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '$amountPrefix${numberFormat.format(tx.amount)}',
            style: BrandTypography.display(
              color: amountColor,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
      ),
    );
  }
}

/// Localized reason label with raw-code fallback (shared by the ledger
/// tile and the detail sheet).
String _reasonLabelFor(CoinTransaction tx) {
  final reasonKey = 'wallet.reason.${tx.reason}';
  final reasonTranslated = reasonKey.tr();
  return reasonTranslated == reasonKey ? tx.reason : reasonTranslated;
}

/// S102 P1 — transaction detail sheet: the Minted Stub over surface2 with
/// a drag handle. The block hash is fetched lazily (one indexed lookup on
/// `mining_blocks.coin_tx_id`); while absent the stub renders the ledger
/// line without the proof strip — never a fabricated hash.
void _showTransactionDetailSheet(BuildContext context, CoinTransaction tx) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface2,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _TransactionDetailSheet(tx: tx),
  );
}

class _TransactionDetailSheet extends ConsumerWidget {
  const _TransactionDetailSheet({required this.tx});

  final CoinTransaction tx;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hashAsync = ref.watch(txBlockHashProvider(tx.id));
    final hash = hashAsync.valueOrNull ?? '';
    final hasBlock = hash.isNotEmpty;
    final reasonLabel = _reasonLabelFor(tx);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.surfaceHover,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            // The stub appears instantly from data we already hold; the
            // proof strip crossfades in once the block hash lands.
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: MintedStub(
                key: ValueKey<bool>(hasBlock),
                amount: tx.amount,
                blockHash: hash,
                // Header says "block mined" ONLY when a block truly backs
                // this row; otherwise the transaction's own label leads.
                label: hasBlock ? null : reasonLabel,
                reason: hasBlock ? reasonLabel : null,
                // Ledger color language: credits mint gold, debits keep
                // the loss red of the row that opened this sheet.
                accentColor: tx.isCredit ? null : AppColors.loss,
                timestamp: tx.createdAt,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const SizedBox(height: 80),
        EmptyStateWidget(
          icon: Icons.error_outline,
          title: 'wallet.error_title'.tr(),
          subtitle: 'common.error_generic'.tr(),
          ctaLabel: 'wallet.error_retry'.tr(),
          onCta: onRetry,
        ),
      ],
    );
  }
}

class _DisclaimerFooter extends StatelessWidget {
  const _DisclaimerFooter();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Text(
        'wallet.footer_disclaimer'.tr(),
        textAlign: TextAlign.center,
        style: BrandTypography.body(
          color: AppColors.mutedForeground,
          fontSize: 11,
        ),
      ),
    );
  }
}

IconData _iconForReason(String reason) {
  switch (reason) {
    case 'signup_bonus':
      return Icons.card_giftcard;
    case 'daily_login':
      return Icons.today;
    case 'prediction_win':
      return Icons.emoji_events;
    case 'pick_stake':
      return Icons.sports_soccer;
    case 'pick_refund':
      return Icons.undo;
    case 'quiz_reward':
      return Icons.quiz;
    case 'mission_reward':
      return Icons.task_alt;
    case 'referral_reward':
      return Icons.share;
    case 'iap_purchase':
      return Icons.shopping_cart;
    case 'stand_purchase':
      return Icons.storefront;
    case 'badge_purchase':
      return Icons.shield;
    case 'booster_purchase':
      return Icons.bolt;
    case 'pin_purchase':
      return Icons.push_pin;
    case 'cosmetic_purchase':
      return Icons.palette;
    case 'admin_adjust':
      return Icons.admin_panel_settings;
    case 'iap_refund':
      return Icons.replay;
    case 'streak_bonus':
      return Icons.local_fire_department;
    case 'coin_drop':
      return Icons.savings;
    case 'buy_shield':
      return Icons.shield_outlined;
    case 'booster_open':
      return Icons.auto_awesome;
    default:
      return Icons.swap_horiz;
  }
}
