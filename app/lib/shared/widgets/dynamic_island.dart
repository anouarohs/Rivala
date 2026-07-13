import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/theme/rivala_tokens.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

/// S75.v11 — Dynamic Island (iOS 26 morphing notch).
///
/// A subtle, morphing pill at the top of the screen that expands
/// to show contextual info: live score, streak gain, coin gain.
/// Inspired by iOS 16+ Dynamic Island but adapted for Rivala.
///
/// States: idle (collapsed), live (score), streak (+1), coin (+amount).
enum DynamicIslandState { idle, live, streak, coin }

class DynamicIslandData {
  const DynamicIslandData({
    this.homeTeam,
    this.awayTeam,
    this.homeScore,
    this.awayScore,
    this.minute,
    this.streakDays,
    this.coinAmount,
  });

  final String? homeTeam;
  final String? awayTeam;
  final int? homeScore;
  final int? awayScore;
  final int? minute;
  final int? streakDays;
  final int? coinAmount;
}

class DynamicIsland extends StatelessWidget {
  const DynamicIsland({
    required this.state,
    this.data,
    super.key,
  });

  final DynamicIslandState state;
  final DynamicIslandData? data;

  /// v18.0.4 — Compress full team names (Paris Saint-Germain) to 3-letter
  /// code (PSG) so the score line fits inside the island. Mirrors the
  /// HeroMatchCard `_crestCode` algorithm so the same match shows the
  /// same monogram in both places.
  static String _compress(String? name) {
    if (name == null || name.isEmpty) return '';
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '';
    if (words.length == 1) {
      return words.first.substring(0, words.first.length.clamp(0, 3)).toUpperCase();
    }
    // Multi-word: take first letter of first 3 significant words.
    final letters = words
        .where((w) => w.length > 1)
        .take(3)
        .map((w) => w[0])
        .join();
    return letters.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final isExpanded = state != DynamicIslandState.idle;
    final tokens = RivalaTokens.of(context);

    return AnimatedContainer(
      duration: tokens.sheet,
      curve: tokens.bounce,
      // v18.0.4 — widened from 200 -> 240 to fit "PSG 2-1 RMA 67'" on
      // small phones without ellipsis kicking in. Still narrow enough
      // to leave breathing room around the iOS notch.
      width: isExpanded ? 240 : 120,
      height: 32,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(999),
        boxShadow: isExpanded
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.6),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
          width: isExpanded ? 1 : 0,
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: isExpanded ? 12 : 0),
      alignment: Alignment.center,
      child: _buildContent(),
    );
  }

  Widget _buildContent() {
    switch (state) {
      case DynamicIslandState.idle:
        return const SizedBox.shrink();

      case DynamicIslandState.live:
        if (data == null) return const SizedBox.shrink();
        // v18.0.4 — compress to monograms so "Paris Saint-Germain" doesn't
        // blow the island width. PSG / RMA / BVB / FCB.
        final h = _compress(data!.homeTeam);
        final a = _compress(data!.awayTeam);
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _LiveDot(),
            const SizedBox(width: 6),
            Text(
              'LIVE',
              style: BrandTypography.mono(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: AppColors.loss,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                '$h ${data!.homeScore ?? 0}-${data!.awayScore ?? 0} $a',
                style: BrandTypography.mono(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              "${data!.minute ?? 0}'",
              style: BrandTypography.mono(
                fontSize: 10,
                color: AppColors.mutedForeground,
              ),
            ),
          ],
        );

      case DynamicIslandState.streak:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.local_fire_department_rounded,
                color: AppColors.warning, size: 16),
            const SizedBox(width: 6),
            Text(
              '+1 STREAK',
              style: BrandTypography.mono(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.warning,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '· ${data?.streakDays ?? 0}',
              style: BrandTypography.mono(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        );

      case DynamicIslandState.coin:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: AppColors.warning,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.warning.withValues(alpha: 0.5),
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                'R',
                style: BrandTypography.display(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '+${data?.coinAmount ?? 0}',
              style: BrandTypography.mono(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.warning,
              ),
            ),
          ],
        );
    }
  }
}

class _LiveDot extends StatelessWidget {
  const _LiveDot();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 10,
      height: 10,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppColors.loss,
              shape: BoxShape.circle,
            ),
          ),
          // Expanding ring (simulated — in production use AnimationController)
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.loss.withValues(alpha: 0.4),
                width: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
