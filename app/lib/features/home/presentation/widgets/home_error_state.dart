import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

/// Error placeholder rendered inside the home screen sliver list when
/// one of the core providers (live matches, upcoming, etc.) fails to
/// load. Shows a wifi-off icon + connection error copy + retry CTA,
/// plus a debug-mode-only red panel exposing the underlying error
/// runtime-type and message for triage.
///
/// Extracted from home_screen.dart in v18.0.11 (pure cut, no behavioural
/// change). Single consumer for now; can be reused by any sliver list
/// that needs the same dark-arena failure surface.
class HomeErrorState extends StatelessWidget {
  const HomeErrorState({super.key, required this.onRetry, this.error});

  final VoidCallback onRetry;
  final Object? error;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(48),
      child: Column(
        children: [
          const Icon(
            Icons.wifi_off,
            color: AppColors.mutedForeground,
            size: 40,
          ),
          const SizedBox(height: 16),
          Text(
            'common.connection_error'.tr(),
            style: const TextStyle(
              color: AppColors.foreground,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (kDebugMode && error != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.loss.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.loss.withValues(alpha: 0.2),
                ),
              ),
              child: Text(
                'DEBUG: ${error.runtimeType}\n${error.toString()}',
                style: BrandTypography.mono(
                  fontSize: 11,
                  color: AppColors.loss,
                ),
                textAlign: TextAlign.center,
                maxLines: 6,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'common.retry'.tr(),
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}
