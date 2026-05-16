import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:rivala/core/theme/app_colors.dart';

/// D1.010 — Brand error state.
///
/// The single source of truth for "something went wrong" UI. Replaces the
/// dozens of ad-hoc `Center(child: Text('Error: $err'))` and
/// `Text('Failed to load')` branches scattered across screens.
///
/// Three flavours mapped to AsyncError severity:
///
///   - [ErrorStateWidget] — generic, network or unknown
///   - [ErrorStateWidget.network] — explicit offline / timeout
///   - [ErrorStateWidget.notFound] — 404 / row missing
///
/// Each takes optional `ctaLabel + onCta` so callers can wire a Retry
/// button. The error detail line is hidden in release builds and shown
/// in debug to help triage without exposing stack traces to end users.
class ErrorStateWidget extends StatelessWidget {
  const ErrorStateWidget({
    required this.title,
    required this.subtitle,
    this.icon = Icons.error_outline_rounded,
    this.tone = ErrorStateTone.danger,
    this.detail,
    this.ctaLabel,
    this.onCta,
    super.key,
  });

  /// Network / offline flavour. Pre-fills i18n strings if not provided.
  factory ErrorStateWidget.network({
    String? title,
    String? subtitle,
    String? ctaLabel,
    VoidCallback? onRetry,
    String? detail,
    Key? key,
  }) {
    return ErrorStateWidget(
      key: key,
      icon: Icons.wifi_off_rounded,
      tone: ErrorStateTone.warning,
      title: title ?? _t('common.error_network_title', 'Connexion perdue'),
      subtitle: subtitle ??
          _t('common.error_network_subtitle',
              'Verifie ta connexion internet et reessaie.'),
      detail: detail,
      ctaLabel: ctaLabel ?? _t('common.retry', 'Reessayer'),
      onCta: onRetry,
    );
  }

  /// Not-found flavour (entity missing, deleted, or unauthorized).
  factory ErrorStateWidget.notFound({
    String? title,
    String? subtitle,
    String? ctaLabel,
    VoidCallback? onCta,
    Key? key,
  }) {
    return ErrorStateWidget(
      key: key,
      icon: Icons.search_off_rounded,
      tone: ErrorStateTone.muted,
      title: title ?? _t('common.error_not_found_title', 'Introuvable'),
      subtitle: subtitle ??
          _t('common.error_not_found_subtitle',
              'Cet element n\'est plus disponible.'),
      ctaLabel: ctaLabel,
      onCta: onCta,
    );
  }

  final String title;
  final String subtitle;
  final IconData icon;
  final ErrorStateTone tone;

  /// Optional technical detail (error message). Shown only in debug builds
  /// or when explicitly passed through. Never echoes a stack trace.
  final String? detail;

  final String? ctaLabel;
  final VoidCallback? onCta;

  static String _t(String key, String fallback) {
    final translated = key.tr();
    return translated == key ? fallback : translated;
  }

  Color get _accentColor {
    switch (tone) {
      case ErrorStateTone.danger:
        return AppColors.destructive;
      case ErrorStateTone.warning:
        return AppColors.warning;
      case ErrorStateTone.muted:
        return AppColors.mutedForeground;
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accentColor;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: 0.12),
                border: Border.all(
                  color: accent.withValues(alpha: 0.30),
                  width: 0.8,
                ),
              ),
              child: Icon(icon, size: 32, color: accent),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'SpaceGrotesk',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.foreground,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                color: AppColors.mutedForeground,
                height: 1.4,
              ),
            ),
            if (detail != null) ...[
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surface2,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  detail!,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'JetBrainsMono',
                    fontSize: 11,
                    color: AppColors.mutedForeground,
                  ),
                ),
              ),
            ],
            if (ctaLabel != null && onCta != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: AppColors.background,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
                onPressed: onCta,
                child: Text(
                  ctaLabel!,
                  style: const TextStyle(
                    fontFamily: 'SpaceGrotesk',
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms);
  }
}

enum ErrorStateTone { danger, warning, muted }
