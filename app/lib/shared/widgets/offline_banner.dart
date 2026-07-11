import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/services/connectivity_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/theme/rivala_tokens.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

/// D5.030 - Persistent offline banner.
///
/// Shows a slim warning bar above content while the device reports no
/// connectivity. Auto-dismisses when connection is restored.
///
/// Use as a wrapper around screen body content:
/// ```dart
/// Scaffold(
///   body: Column(
///     children: [
///       const OfflineBanner(),
///       Expanded(child: _MyContent()),
///     ],
///   ),
/// )
/// ```
///
/// Or place once at the AppShell level so every screen inherits the
/// banner without per-screen wiring.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(isOnlineProvider);
    final tokens = RivalaTokens.of(context);
    return AnimatedSize(
      duration: tokens.enter,
      curve: tokens.curveEnter,
      child: online
          ? const SizedBox(width: double.infinity, height: 0)
          : Material(
              color: AppColors.warning.withValues(alpha: 0.95),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.wifi_off_rounded,
                        size: 16,
                        color: AppColors.background,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'common.offline_banner'.tr(),
                        style: BrandTypography.display(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.background,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
