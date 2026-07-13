// v18 D2.014 — ArenaTabBar: 5 slots + FAB GoalPost central with pulse.
//
// The signature bottom navigation per v12/v13 spec. 4 standard tabs
// flanking a central FAB that morphs from teal halo (idle) to red
// pulsing ring (when there is a live match the user could engage with).
//
// Layout (left to right):
//   home | explore | [FAB GoalPost] | chat | profile
//
// Reuses existing assets:
//   - shared/widgets/goal_post_icon.dart  (SVG GoalPost glyph)
//   - shared/widgets/pulse_ripple.dart   (live-state ripple)
//
// Honors:
//   - safe area bottom inset (env(safe-area-inset-bottom) equivalent)
//   - reduce-motion (no FAB pulse, no slide-bar transition)
//   - Semantics labels on every tab + FAB

import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/theme/rivala_tokens.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/widgets/goal_post_icon.dart';
import 'package:rivala/shared/widgets/pulse_ripple.dart';

/// One of the 5 tab slots. The middle FAB is `arena`.
enum ArenaTab { home, explore, arena, chat, profile }

class ArenaTabBar extends StatelessWidget {
  const ArenaTabBar({
    super.key,
    required this.current,
    required this.onTap,
    this.hasLive = false,
    this.chatBadge = 0,
  });

  final ArenaTab current;
  final ValueChanged<ArenaTab> onTap;
  final bool hasLive;
  final int chatBadge;

  void _go(BuildContext context, ArenaTab tab) {
    HapticFeedback.selectionClick();
    onTap(tab);
  }

  @override
  Widget build(BuildContext context) {
    final disableEffects = MediaQuery.of(context).disableAnimations;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return SafeArea(
      top: false,
      bottom: false,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(10, 0, 10, bottomInset + 12),
        child: Stack(
          alignment: Alignment.topCenter,
          clipBehavior: Clip.none,
          children: [
            // ── Glass bar background ───────────────────────────────
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: BackdropFilter(
                filter: disableEffects
                    ? ImageFilter.blur()
                    : ImageFilter.blur(sigmaX: 40, sigmaY: 40),
                child: Container(
                  height: 76,
                  decoration: BoxDecoration(
                    color: AppColors.surface2.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: AppColors.borderTranslucentHi,
                      width: 1,
                    ),
                    boxShadow: [
                      const BoxShadow(
                        color: Color(0x80000000),
                        blurRadius: 36,
                        offset: Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(4, 10, 4, 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _TabSlot(
                          tab: ArenaTab.home,
                          icon: Icons.home_rounded,
                          label: 'nav.home'.tr(),
                          active: current == ArenaTab.home,
                          onTap: () => _go(context, ArenaTab.home),
                        ),
                        _TabSlot(
                          tab: ArenaTab.explore,
                          icon: Icons.explore_rounded,
                          label: 'nav.tipsters'.tr(),
                          active: current == ArenaTab.explore,
                          onTap: () => _go(context, ArenaTab.explore),
                        ),
                        // Spacer for the FAB.
                        SizedBox(
                          width: 72,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 38),
                            child: Center(
                              child: Text(
                                'nav.arena'.tr().toUpperCase(),
                                style: BrandTypography.labelCaps(
                                  color: hasLive
                                      ? AppColors.live
                                      : AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        _TabSlot(
                          tab: ArenaTab.chat,
                          icon: Icons.chat_bubble_outline_rounded,
                          label: 'nav.chat'.tr(),
                          active: current == ArenaTab.chat,
                          onTap: () => _go(context, ArenaTab.chat),
                          badge: chatBadge,
                        ),
                        _TabSlot(
                          tab: ArenaTab.profile,
                          icon: Icons.person_outline_rounded,
                          label: 'nav.profile'.tr(),
                          active: current == ArenaTab.profile,
                          onTap: () => _go(context, ArenaTab.profile),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // ── FAB GoalPost central ───────────────────────────────
            Positioned(
              top: -22,
              child: GestureDetector(
                onTap: () => _go(context, ArenaTab.arena),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: PulseRipple(
                    isActive: !disableEffects && hasLive,
                    color: hasLive ? AppColors.live : AppColors.primary,
                    pulseCount: 2,
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.background,
                        border: Border.all(
                          color: hasLive
                              ? AppColors.live.withValues(alpha: 0.55)
                              : AppColors.primary.withValues(alpha: 0.45),
                          width: 1,
                        ),
                        boxShadow: [
                          const BoxShadow(
                            color: Color(0x88000000),
                            blurRadius: 32,
                            offset: Offset(0, 12),
                          ),
                          BoxShadow(
                            color:
                                (hasLive ? AppColors.live : AppColors.primary)
                                    .withValues(alpha: 0.30),
                            blurRadius: 22,
                          ),
                        ],
                      ),
                      child: Center(
                        child: GoalPostIcon(
                          size: 36,
                          isLive: hasLive,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabSlot extends StatelessWidget {
  const _TabSlot({
    required this.tab,
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
    this.badge = 0,
  });

  final ArenaTab tab;
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.foreground : AppColors.mutedForeground;
    final indicatorColor = AppColors.primary;
    final disableEffects = MediaQuery.of(context).disableAnimations;
    return Expanded(
      child: Semantics(
        label: label,
        button: true,
        selected: active,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 60,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedAlign(
                      duration: disableEffects
                          ? Duration.zero
                          : RivalaTokens.of(context).enter,
                      alignment: Alignment.topCenter,
                      child: Container(
                        margin: const EdgeInsets.only(top: 0),
                        width: active ? 22 : 0,
                        height: 3,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              AppColors.primaryHi,
                              AppColors.primary,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: active
                              ? [
                                  BoxShadow(
                                    color:
                                        indicatorColor.withValues(alpha: 0.55),
                                    blurRadius: 8,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Icon(icon,
                            size: 22, color: active ? indicatorColor : color),
                        if (badge > 0)
                          Positioned(
                            right: -8,
                            top: -4,
                            child: Container(
                              constraints: const BoxConstraints(
                                minWidth: 14,
                                minHeight: 14,
                              ),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              decoration: BoxDecoration(
                                color: AppColors.live,
                                borderRadius: BorderRadius.circular(7),
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        AppColors.live.withValues(alpha: 0.55),
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  badge > 99 ? '99+' : '$badge',
                                  style: BrandTypography.mono(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      style: BrandTypography.labelCaps(
                        color: active ? AppColors.foreground : color,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
