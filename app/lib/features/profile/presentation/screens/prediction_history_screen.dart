import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/providers/profile_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/predict/data/prediction_repository.dart';
import 'package:rivala/features/predict/presentation/widgets/amplify_action_button.dart';
import 'package:rivala/shared/widgets/arena_card.dart';
import 'package:rivala/shared/widgets/empty_state_widget.dart';

class PredictionHistoryScreen extends ConsumerWidget {
  const PredictionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(myPredictionHistoryProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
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
          'profile.history_title'.tr(),
          style: const TextStyle(
            color: AppColors.foreground,
            fontSize: 16,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.1,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(myPredictionHistoryProvider),
        color: AppColors.primary,
        child: historyAsync.when(
          data: (history) {
            if (history.isEmpty) {
              return ListView(
                children: [
                  const SizedBox(height: 120),
                  EmptyStateWidget(
                    icon: Icons.history_toggle_off_rounded,
                    title: 'profile.history_empty_title'.tr(),
                    subtitle: 'profile.history_empty_subtitle'.tr(),
                  ),
                ],
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: history.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = history[index];
                return _PredictionHistoryCard(item: item);
              },
            );
          },
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (error, _) => Center(
            child: Text(
              '${'common.error'.tr()}: $error',
              style: const TextStyle(color: AppColors.foreground),
            ),
          ),
        ),
      ),
    );
  }
}

class _PredictionHistoryCard extends ConsumerWidget {
  const _PredictionHistoryCard({required this.item});

  final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final match = _asJsonMap(item['matches']);
    final locale = context.locale.languageCode;
    final matchId = item['match_id'] as String?;
    final predictionId = item['id'] as String?;
    final status = (item['status'] ?? item['outcome'] ?? 'pending').toString();
    final isPublic = item['is_public'] != false; // default true
    final kickoffAt = _parseDate(match?['kickoff_at']);
    final viewerProfile = ref.watch(currentUserProfileProvider).valueOrNull;
    final viewerRole =
        (viewerProfile?['role'] as String?) ?? '';
    final isTipsterRole = const {
      'tipster',
      'verified_tipster',
      'sponsor',
      'founder',
    }.contains(viewerRole);
    final canAmplify = predictionId != null &&
        isPublic &&
        status == 'pending' &&
        isTipsterRole &&
        kickoffAt.isAfter(DateTime.now().add(const Duration(minutes: 5)));
    final createdAt = _parseDate(item['created_at']);
    final homeScore = match?['home_score'] as num?;
    final awayScore = match?['away_score'] as num?;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: matchId == null ? null : () => context.push('/match/$matchId'),
      child: ArenaCard(
        level: ArenaCardLevel.subtle,
        padding: const EdgeInsets.all(18),
        borderRadius: 20,
        borderColor: _statusColor(status).withValues(alpha: 0.24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_teamName(match, locale, true)} vs ${_teamName(match, locale, false)}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.foreground,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'SpaceGrotesk',
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        DateFormat('d MMM - HH:mm', locale)
                            .format(kickoffAt.toLocal()),
                        style: const TextStyle(
                          color: AppColors.mutedForeground,
                          fontSize: 11,
                          fontFamily: 'JetBrainsMono',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _StatusPill(status: status),
              ],
            ),
            if (canAmplify) ...[
              const SizedBox(height: 10),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: AmplifyActionButton(
                  predictionId: predictionId,
                  visible: true,
                  dense: true,
                  onResult: (_) => ref.invalidate(myPredictionHistoryProvider),
                ),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _InfoBlock(
                    label: 'profile.history_pick_label'.tr(),
                    value: _pickLabel(
                      item['pick_type'] as String?,
                      _asJsonMap(item['pick_value']),
                    ),
                    valueColor: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _InfoBlock(
                    label: 'profile.history_stake_label'.tr(),
                    value: '${(item['stake_coins'] as num? ?? 0).toInt()}',
                    valueColor: AppColors.warning,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _InfoBlock(
                    label: 'profile.history_reward_label'.tr(),
                    value:
                        '${(item['potential_reward'] as num? ?? 0).toInt()}',
                    valueColor: AppColors.profit,
                  ),
                ),
              ],
            ),
            if (homeScore != null && awayScore != null) ...[
              const SizedBox(height: 14),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.surface3.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _teamName(match, locale, true),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.foreground,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '${homeScore.toInt()} - ${awayScore.toInt()}',
                      style: const TextStyle(
                        color: AppColors.foreground,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'JetBrainsMono',
                      ),
                    ),
                    Expanded(
                      child: Text(
                        _teamName(match, locale, false),
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.foreground,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              '${'profile.history_locked_label'.tr()} ${DateFormat('d MMM - HH:mm', locale).format(createdAt.toLocal())}',
              style: const TextStyle(
                color: AppColors.mutedForeground,
                fontSize: 11,
                fontFamily: 'JetBrainsMono',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'won':
        return AppColors.profit;
      case 'lost':
        return AppColors.loss;
      case 'void':
        return AppColors.warning;
      default:
        return AppColors.primary;
    }
  }

  String _teamName(Map<String, dynamic>? match, String locale, bool home) {
    if (match == null) {
      return home
          ? 'profile.history_home_fallback'.tr()
          : 'profile.history_away_fallback'.tr();
    }

    final prefix = home ? 'home' : 'away';
    return switch (locale) {
      'ar' =>
        match['${prefix}_team_name_ar'] as String? ??
            match['${prefix}_team_name'] as String? ??
            (home
                ? 'profile.history_home_fallback'.tr()
                : 'profile.history_away_fallback'.tr()),
      'fr' =>
        match['${prefix}_team_name_fr'] as String? ??
            match['${prefix}_team_name'] as String? ??
            (home
                ? 'profile.history_home_fallback'.tr()
                : 'profile.history_away_fallback'.tr()),
      _ =>
        match['${prefix}_team_name_en'] as String? ??
            match['${prefix}_team_name'] as String? ??
            (home
                ? 'profile.history_home_fallback'.tr()
                : 'profile.history_away_fallback'.tr()),
    };
  }

  String _pickLabel(String? pickType, Map<String, dynamic>? pickValue) {
    if (pickType == null || pickValue == null) return 'UNKNOWN';

    switch (pickType) {
      case '1x2':
        final side = (pickValue['side'] ?? '').toString().toUpperCase();
        return '1X2 - $side';
      case 'over_under_25':
        final side = (pickValue['side'] ?? '').toString().toUpperCase();
        return '$side 2.5';
      case 'btts':
        final answer = (pickValue['answer'] ?? '').toString().toUpperCase();
        return 'BTTS - $answer';
      case 'exact_score':
        return 'EXACT - ${(pickValue['score'] ?? '-').toString()}';
      default:
        return pickType.toUpperCase();
    }
  }

  Map<String, dynamic>? _asJsonMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return value.map((key, item) => MapEntry('$key', item));
    return null;
  }

  DateTime _parseDate(Object? rawValue) {
    if (rawValue is String) {
      return DateTime.tryParse(rawValue) ??
          DateTime.fromMillisecondsSinceEpoch(0);
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status.toLowerCase()) {
      'won' => AppColors.profit,
      'lost' => AppColors.loss,
      'void' => AppColors.warning,
      _ => AppColors.primary,
    };

    final label = switch (status.toLowerCase()) {
      'won' => 'WON',
      'lost' => 'LOST',
      'void' => 'VOID',
      _ => 'PENDING',
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.24)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          fontFamily: 'JetBrainsMono',
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _InfoBlock extends StatelessWidget {
  const _InfoBlock({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface3.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              fontFamily: 'JetBrainsMono',
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: valueColor,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              fontFamily: 'JetBrainsMono',
            ),
          ),
        ],
      ),
    );
  }
}
