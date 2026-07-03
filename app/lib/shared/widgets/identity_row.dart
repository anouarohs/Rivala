import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/country_flag.dart';
import 'package:rivala/shared/widgets/division_badge_widget.dart';
import 'package:rivala/shared/widgets/rivala_avatar.dart';
import 'package:rivala/shared/widgets/verification_badge.dart';

/// v18.3.37 — THE unified identity composition (S94 P1 §9).
///
/// One canonical rendering of "who is this user" reused across the app's
/// highest-traffic surfaces (leaderboard, chat, tipster cards, profile
/// headers). Composes the AAA primitives in a FIXED order so identity looks
/// identical everywhere:
///
///   [RivalaAvatar seeded+division-framed+premium ring]
///   name · [verified/premium inline badge] · [real flag] · [division badge]
///   [optional subtitle line]
///
/// Before this widget each surface hand-rolled its own subset (the S94
/// finding: 3 different "verified" visuals, premium invisible on leaderboard
/// AND chat). RTL-safe: plain Row + logical paddings — Flutter mirrors
/// automatically under RTL locales.
class IdentityRow extends StatelessWidget {
  const IdentityRow({
    required this.displayName,
    this.seed,
    this.avatarId,
    this.avatarUrl,
    this.countryCode,
    this.division = 'rookie',
    this.isVerified = false,
    this.isPremium = false,
    this.subtitle,
    this.trailing,
    this.compact = false,
    this.onTap,
    super.key,
  });

  /// Shown name (display name, falls back to username at call sites).
  final String displayName;

  /// DiceBear seed (usually the username) when no upload/cosmetic avatar.
  final String? seed;
  final String? avatarId;
  final String? avatarUrl;

  /// ISO 3166-1 alpha-2 (e.g. 'ma'). Hidden when null/empty.
  final String? countryCode;
  final String division;
  final bool isVerified;
  final bool isPremium;

  /// Optional second line (stats, last-seen, role copy…), caller-localized.
  final Widget? subtitle;

  /// Optional trailing block (points, actions…).
  final Widget? trailing;

  /// Compact = 32px avatar / tighter type (chat headers, dense lists).
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final avatarSize = compact ? 32.0 : 44.0;
    final nameSize = compact ? 13.0 : 14.0;

    final row = Row(
      children: [
        RivalaAvatar(
          size: avatarSize,
          avatarId: avatarId,
          avatarUrl: avatarUrl,
          seed: seed,
          division: division,
          isPremium: isPremium,
        ),
        SizedBox(width: compact ? 10 : 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BrandTypography.display(
                        color: AppColors.foreground,
                        fontWeight: FontWeight.w800,
                        fontSize: nameSize,
                      ),
                    ),
                  ),
                  if (isVerified || isPremium) ...[
                    const SizedBox(width: 4),
                    VerificationBadgeInline(
                      isVerified: isVerified,
                      isPremium: isPremium,
                    ),
                  ],
                  if ((countryCode ?? '').isNotEmpty) ...[
                    const SizedBox(width: 6),
                    CountryFlag(code: countryCode!, size: compact ? 11 : 12),
                  ],
                  const SizedBox(width: 8),
                  DivisionBadgeWidget(
                    division: division,
                    size: compact ? 14 : 16,
                  ),
                ],
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                subtitle!,
              ],
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          trailing!,
        ],
      ],
    );

    if (onTap == null) return row;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: row,
    );
  }
}
