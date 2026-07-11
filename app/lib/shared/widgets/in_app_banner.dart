import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/theme/rivala_tokens.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

/// In-app notification banner system (S75.1).
///
/// Displays a top-of-screen banner that auto-dismisses after [duration]
/// or can be swiped away. Supports different types (info, success, warning,
/// match_event) with appropriate styling.
///
/// Usage:
/// ```dart
/// InAppBanner.show(
///   context,
///   title: 'Goal! ⚽',
///   body: 'Mbappé scores for PSG (2-1)',
///   type: BannerType.matchEvent,
///   onTap: () => context.push('/match/$matchId'),
/// );
/// ```
enum BannerType { info, success, warning, matchEvent, social }

class InAppBanner {
  InAppBanner._();

  static OverlayEntry? _currentEntry;
  static Timer? _dismissTimer;

  /// Show an in-app banner at the top of the screen.
  ///
  /// - [duration]: auto-dismiss delay (default 4s).
  /// - [onTap]: callback when user taps the banner.
  /// - [onDismiss]: callback when banner is dismissed (swipe or timeout).
  static void show(
    BuildContext context, {
    required String title,
    String? body,
    BannerType type = BannerType.info,
    Duration duration = const Duration(seconds: 4),
    VoidCallback? onTap,
    VoidCallback? onDismiss,
    IconData? icon,
  }) {
    // Dismiss any existing banner first
    dismiss();

    final overlay = Overlay.of(context);

    _currentEntry = OverlayEntry(
      builder: (context) => _BannerWidget(
        title: title,
        body: body,
        type: type,
        icon: icon,
        onTap: () {
          dismiss();
          onTap?.call();
        },
        onDismiss: () {
          dismiss();
          onDismiss?.call();
        },
      ),
    );

    overlay.insert(_currentEntry!);

    _dismissTimer = Timer(duration, () {
      dismiss();
      onDismiss?.call();
    });
  }

  /// Programmatically dismiss the current banner.
  static void dismiss() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    _currentEntry?.remove();
    _currentEntry = null;
  }
}

class _BannerWidget extends StatelessWidget {
  const _BannerWidget({
    required this.title,
    this.body,
    required this.type,
    this.icon,
    this.onTap,
    this.onDismiss,
  });

  final String title;
  final String? body;
  final BannerType type;
  final IconData? icon;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final tokens = RivalaTokens.of(context);

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Dismissible(
        key: UniqueKey(),
        direction: DismissDirection.up,
        onDismissed: (_) => onDismiss?.call(),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            margin: EdgeInsets.only(top: topPadding + 8, left: 12, right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: _backgroundColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _borderColor, width: 0.5),
              boxShadow: [
                BoxShadow(
                  color: _accentColor.withValues(alpha: 0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                // Icon
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _accentColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon ?? _defaultIcon,
                    color: _accentColor,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                // Text content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: BrandTypography.display(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.foreground,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (body != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          body!,
                          style: TextStyle(
                            color: AppColors.foreground.withValues(alpha: 0.7),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                // Dismiss hint
                Icon(
                  Icons.keyboard_arrow_up_rounded,
                  color: AppColors.mutedForeground.withValues(alpha: 0.5),
                  size: 18,
                ),
              ],
            ),
          )
              .animate()
              .slideY(begin: -1.2, duration: tokens.sheet, curve: tokens.curveSheet)
              .fadeIn(duration: tokens.enter),
        ),
      ),
    );
  }

  Color get _accentColor => switch (type) {
        BannerType.info => AppColors.primary,
        BannerType.success => AppColors.profit,
        BannerType.warning => AppColors.warning,
        BannerType.matchEvent => AppColors.loss,
        BannerType.social => AppColors.neonPurple,
      };

  Color get _backgroundColor => switch (type) {
        BannerType.matchEvent => AppColors.matchEventBg,
        _ => AppColors.surface2,
      };

  Color get _borderColor => _accentColor.withValues(alpha: 0.25);

  IconData get _defaultIcon => switch (type) {
        BannerType.info => Icons.info_outline_rounded,
        BannerType.success => Icons.check_circle_outline_rounded,
        BannerType.warning => Icons.warning_amber_rounded,
        BannerType.matchEvent => Icons.sports_soccer_rounded,
        BannerType.social => Icons.people_outline_rounded,
      };
}
