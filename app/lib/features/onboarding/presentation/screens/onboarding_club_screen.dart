import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/onboarding/data/onboarding_repository.dart';
import 'package:rivala/features/onboarding/presentation/providers/onboarding_state.dart';
import 'package:rivala/features/onboarding/presentation/widgets/onboarding_stage_scaffold.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/empty_state_widget.dart';
import 'package:rivala/shared/widgets/shimmer_card.dart';

class OnboardingClubScreen extends ConsumerStatefulWidget {
  const OnboardingClubScreen({super.key});

  @override
  ConsumerState<OnboardingClubScreen> createState() =>
      _OnboardingClubScreenState();
}

class _OnboardingClubScreenState extends ConsumerState<OnboardingClubScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onboarding = ref.watch(onboardingStateProvider);
    final selectedCountry = onboarding.country;
    final selectedClub = onboarding.favoriteClubExternalId;
    final clubsAsync =
        ref.watch(onboardingClubOptionsProvider(selectedCountry));

    return OnboardingStageScaffold(
      step: 3,
      onBack: context.pop,
      title: 'onboarding.club.title'.tr(),
      subtitle: 'onboarding.club.subtitle'.tr(),
      bottomAction: Row(
        children: [
          Expanded(
            child: TextButton(
              onPressed: () => _confirmSkip(context, ref),
              child: Text(
                'common.skip'.tr(),
                style: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Inter',
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: OnboardingPrimaryButton(
              label: 'common.continue'.tr(),
              onPressed: () {
                HapticFeedback.mediumImpact();
                context.push('/onboarding/username');
              },
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _searchController,
            style: const TextStyle(
              color: AppColors.foreground,
              fontSize: 14,
              fontFamily: 'Inter',
            ),
            decoration: InputDecoration(
              hintText: 'onboarding.club.search_hint'.tr(),
              hintStyle: const TextStyle(
                color: AppColors.mutedForeground,
                fontSize: 14,
                fontFamily: 'Inter',
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.mutedForeground,
              ),
              filled: true,
              fillColor: AppColors.surface3,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: AppColors.primary.withValues(alpha: 0.5),
                ),
              ),
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: 18),
          clubsAsync.when(
            data: (clubs) {
              final filteredClubs = clubs.where((club) {
                final query = _query.trim().toLowerCase();
                if (query.isEmpty) {
                  return true;
                }
                return club.name.toLowerCase().contains(query) ||
                    club.shortName.toLowerCase().contains(query);
              }).toList();

              if (filteredClubs.isEmpty) {
                return EmptyStateWidget(
                  icon: Icons.shield_outlined,
                  title: 'onboarding.club.empty_title'.tr(),
                  subtitle: 'onboarding.club.empty_subtitle'.tr(),
                );
              }

              final nationalTeam = selectedCountry == null
                  ? null
                  : filteredClubs.cast<OnboardingClubOption?>().firstWhere(
                        (club) => club != null && club.isNationalTeam,
                        orElse: () => null,
                      );
              final gridClubs = filteredClubs
                  .where(
                    (club) =>
                        nationalTeam == null ||
                        club.externalId != nationalTeam.externalId,
                  )
                  .toList();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (nationalTeam != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: _NationalTeamCard(
                        club: nationalTeam,
                        isSelected: selectedClub == nationalTeam.externalId,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          ref.read(onboardingStateProvider.notifier).update(
                                (state) => state.copyWith(
                                  favoriteClubExternalId:
                                      nationalTeam.externalId,
                                ),
                              );
                        },
                      ),
                    ),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: gridClubs.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.8,
                    ),
                    itemBuilder: (context, index) {
                      final club = gridClubs[index];
                      return _ClubTile(
                        club: club,
                        isSelected: selectedClub == club.externalId,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          ref.read(onboardingStateProvider.notifier).update(
                                (state) => state.copyWith(
                                  favoriteClubExternalId: club.externalId,
                                ),
                              );
                        },
                      );
                    },
                  ),
                ],
              );
            },
            loading: () => const Column(
              children: [
                ShimmerCard(height: 92, borderRadius: 18),
                SizedBox(height: 16),
                ShimmerCard(height: 280, borderRadius: 18),
              ],
            ),
            error: (_, __) => EmptyStateWidget(
              icon: Icons.shield_outlined,
              title: 'onboarding.club.empty_title'.tr(),
              subtitle: 'common.connection_error'.tr(),
            ),
          ),
        ],
      ),
    );
  }

  /// v18.2.11 TROU#2 — Skip with confirmation modal.
  /// Pre-fix: tap skip → silently lose favorite_club_id → MyClubCard
  /// roster stays generic forever for that user. The user often doesn't
  /// realize the impact at onboarding time.
  /// Fix: confirmation modal explains they can pick later from profile
  /// (deep link suggestion) and offers a "Pick later" vs "Choose now"
  /// branching, with the existing skip path preserved if they confirm.
  Future<void> _confirmSkip(BuildContext context, WidgetRef ref) async {
    HapticFeedback.selectionClick();
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.surface2,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          16,
          24,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.mutedForeground.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Icon(
              Icons.shield_outlined,
              size: 44,
              color: AppColors.primary,
            ),
            const SizedBox(height: 12),
            Text(
              'onboarding.club.skip_modal_title'.tr(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.foreground,
                fontSize: 18,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'onboarding.club.skip_modal_body'.tr(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.mutedForeground,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: OnboardingPrimaryButton(
                label: 'onboarding.club.skip_modal_choose_now'.tr(),
                onPressed: () => Navigator.of(ctx).pop(false),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(
                'onboarding.club.skip_modal_later'.tr(),
                style: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      // User picked "later" — commit the skip and move on.
      ref.read(onboardingStateProvider.notifier).update(
            (state) => state.copyWith(favoriteClubExternalId: ''),
          );
      if (context.mounted) {
        unawaited(context.push('/onboarding/username'));
      }
    }
    // confirmed == false → stay on club picker (no nav, modal dismissed)
  }
}

class _NationalTeamCard extends StatelessWidget {
  const _NationalTeamCard({
    required this.club,
    required this.isSelected,
    required this.onTap,
  });

  final OnboardingClubOption club;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.08)
                : AppColors.surface2,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              _ClubBadge(
                logoUrl: club.logoUrl,
                label: club.shortName,
                size: 52,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'onboarding.club.national_team'.tr(),
                      style: BrandTypography.mono(
                        color: AppColors.mutedForeground,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      club.name,
                      style: BrandTypography.display(
                        color: AppColors.foreground,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedScale(
                duration: const Duration(milliseconds: 180),
                scale: isSelected ? 1 : 0.9,
                child: Icon(
                  Icons.radio_button_checked_rounded,
                  color: isSelected ? AppColors.primary : AppColors.border,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClubTile extends StatelessWidget {
  const _ClubTile({
    required this.club,
    required this.isSelected,
    required this.onTap,
  });

  final OnboardingClubOption club;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsetsDirectional.fromSTEB(10, 12, 10, 10),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.08)
                : AppColors.surface2,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
              width: isSelected ? 1.5 : 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      blurRadius: 16,
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ClubBadge(
                logoUrl: club.logoUrl,
                label: club.shortName,
                size: 46,
              ),
              const SizedBox(height: 10),
              Text(
                club.shortName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: BrandTypography.mono(
                  color: isSelected
                      ? AppColors.foreground
                      : AppColors.secondaryForeground,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// v18.2.11 P1.12 — Premium chrome ring frame (matches the visual
/// language of ClubCrestPremium + TipsterCard + MatchCard). Onboarding
/// club picker uses silver chrome by default to elevate the first
/// impression without distracting from the picker UX itself.
class _ClubBadge extends StatelessWidget {
  const _ClubBadge({
    required this.logoUrl,
    required this.label,
    required this.size,
  });

  final String? logoUrl;
  final String label;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ringWidth = size * 0.04;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size / 3),
        // Silver chrome ring gradient — matches the non-elite tier used
        // across TipsterCard avatars + MatchCard team logos.
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.22),
            Colors.white.withValues(alpha: 0.10),
            Colors.white.withValues(alpha: 0.18),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.20),
            blurRadius: size * 0.18,
            offset: Offset(0, size * 0.04),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(ringWidth),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(size / 3 - ringWidth),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-0.3, -0.3),
                radius: 1.2,
                colors: [
                  AppColors.surface2,
                  AppColors.surface3,
                ],
              ),
            ),
            child: logoUrl != null && logoUrl!.trim().isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: logoUrl!,
                    fit: BoxFit.cover,
                    memCacheWidth: (size * 2).round(),
                    maxWidthDiskCache: (size * 4).round(),
                    fadeInDuration: const Duration(milliseconds: 180),
                    errorWidget: (_, __, ___) => _ClubLabel(label: label),
                    placeholder: (_, __) => const SizedBox.expand(),
                  )
                : _ClubLabel(label: label),
          ),
        ),
      ),
    );
  }
}

class _ClubLabel extends StatelessWidget {
  const _ClubLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    // v18.2.11 P1.12 — Anton display for "club emblem" weight feel
    // (consistent with TipsterCard _FallbackAvatar typography).
    return Center(
      child: Text(
        label,
        style: BrandTypography.display(
          color: AppColors.foreground.withValues(alpha: 0.92),
          fontWeight: FontWeight.w900,
          fontSize: 14,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
