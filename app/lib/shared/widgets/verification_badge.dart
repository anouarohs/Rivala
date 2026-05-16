import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';

/// S76.3 — Verification & premium status badges.
///
/// Single source of truth for rendering a tipster's verified shield and
/// premium crown. Sits next to the display name in profile headers,
/// leaderboard rows, tipster cards, and chat tag rows.
///
/// Tap shows a tooltip-style snackbar with the criteria. Never embeds
/// business logic — callers decide what to pass based on
/// `tipster_profiles.is_verified` and `profiles.premium_until > now()`.
///
/// **D1.029 sizing tokens** — to keep the brand surface coherent across
/// densities, callers should use these constants instead of arbitrary
/// pixel values:
///
///   - [sizeInline] (12) : chat tag row, dense leaderboard rows
///   - [sizeCard]   (16) : tipster cards, picks rail, follow cards
///   - [sizeRow]    (20) : standard list rows, comments
///   - [sizeProfile] (24) : profile header, hero section
class VerificationBadge extends StatelessWidget {
  const VerificationBadge({
    required this.isVerified,
    this.isPremium = false,
    this.size = sizeRow,
    this.spacing = 4,
    super.key,
  });

  /// 12 logical px — chat tag, dense leaderboard.
  static const double sizeInline = 12;

  /// 16 logical px — tipster card, picks rail.
  static const double sizeCard = 16;

  /// 20 logical px — standard list rows.
  static const double sizeRow = 20;

  /// 24 logical px — profile header.
  static const double sizeProfile = 24;

  /// True when the tipster has cleared the verification threshold
  /// (`tipster_profiles.is_verified`).
  final bool isVerified;

  /// True when the user has an active premium subscription
  /// (`profiles.premium_until > now()`).
  final bool isPremium;

  /// Icon edge size in logical pixels.
  final double size;

  /// Horizontal gap between the two glyphs when both are visible.
  final double spacing;

  @override
  Widget build(BuildContext context) {
    if (!isVerified && !isPremium) {
      return const SizedBox.shrink();
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isVerified)
          _VerifiedShield(size: size, onTap: () => _explain(context, true)),
        if (isVerified && isPremium) SizedBox(width: spacing),
        if (isPremium)
          _PremiumCrown(size: size, onTap: () => _explain(context, false)),
      ],
    );
  }

  void _explain(BuildContext context, bool verified) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    final key = verified
        ? 'verification.tooltip_verified'
        : 'verification.tooltip_premium';
    final fallback = verified
        ? 'Verified tipster · ≥50 settled picks, win rate ≥53%, account ≥21 days'
        : 'Active Rivala Premium subscription';
    final text = key.tr();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(text == key ? fallback : text),
        backgroundColor: verified
            ? AppColors.primary.withValues(alpha: 0.95)
            : AppColors.warning.withValues(alpha: 0.95),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

class _VerifiedShield extends StatelessWidget {
  const _VerifiedShield({required this.size, required this.onTap});
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'verification.label_verified'.tr(),
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: size + 6,
          height: size + 6,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary.withValues(alpha: 0.16),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.55),
              width: 0.8,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.18),
                blurRadius: 8,
                spreadRadius: -2,
              ),
            ],
          ),
          child: Icon(
            Icons.verified_rounded,
            color: AppColors.primary,
            size: size,
          ),
        ),
      ),
    );
  }
}

class _PremiumCrown extends StatelessWidget {
  const _PremiumCrown({required this.size, required this.onTap});
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'verification.label_premium'.tr(),
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: size + 6,
          height: size + 6,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.goldHi, AppColors.goldLo],
            ),
            border: Border.all(
              color: AppColors.warning.withValues(alpha: 0.5),
              width: 0.8,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.warning.withValues(alpha: 0.30),
                blurRadius: 10,
                spreadRadius: -2,
              ),
            ],
          ),
          child: Icon(
            Icons.workspace_premium_rounded,
            color: Colors.black.withValues(alpha: 0.85),
            size: size,
          ),
        ),
      ),
    );
  }
}

/// Compact variant for dense rows (leaderboard, chat tag, follow card).
/// No background circle, no tap target — pure inline glyph row.
///
/// D1.029: default size [VerificationBadge.sizeInline] (12).
class VerificationBadgeInline extends StatelessWidget {
  const VerificationBadgeInline({
    required this.isVerified,
    this.isPremium = false,
    this.size = VerificationBadge.sizeInline,
    this.spacing = 3,
    super.key,
  });

  final bool isVerified;
  final bool isPremium;
  final double size;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    if (!isVerified && !isPremium) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isVerified)
          Icon(
            Icons.verified_rounded,
            color: AppColors.primary,
            size: size,
          ),
        if (isVerified && isPremium) SizedBox(width: spacing),
        if (isPremium)
          Icon(
            Icons.workspace_premium_rounded,
            color: AppColors.warning,
            size: size,
          ),
      ],
    );
  }
}
