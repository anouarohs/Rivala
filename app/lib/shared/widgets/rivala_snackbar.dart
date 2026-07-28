import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/primitives/v4_glass.dart';

/// D1.040 — Premium glass snackbar / toast.
///
/// Replaces raw `ScaffoldMessenger.showSnackBar(SnackBar(...))` calls that
/// produce flat, off-brand toasts. This helper renders a frosted-glass
/// container with semantic accent (teal for info, gold for warning, red
/// for destructive, green for success) plus an optional leading icon.
///
/// Usage:
/// ```dart
/// RivalaSnackbar.success(context, 'Pick locked');
/// RivalaSnackbar.error(context, 'Network down', detail: '$error');
/// RivalaSnackbar.info(context, 'Available next update');
/// RivalaSnackbar.warning(context, 'Low balance');
/// ```
class RivalaSnackbar {
  RivalaSnackbar._();

  /// Generic factory. Most callers should use the named convenience methods.
  static void show(
    BuildContext context, {
    required String message,
    String? detail,
    IconData? icon,
    Color? accent,
    Duration duration = const Duration(seconds: 3),
    SnackBarAction? action,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
        padding: EdgeInsets.zero,
        duration: duration,
        action: action,
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: V4Glass.content,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.surface2.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: (accent ?? AppColors.primary).withValues(alpha: 0.40),
                  width: 0.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.32),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                  BoxShadow(
                    color:
                        (accent ?? AppColors.primary).withValues(alpha: 0.10),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: Row(
                children: [
                  if (icon != null) ...[
                    Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: (accent ?? AppColors.primary)
                            .withValues(alpha: 0.20),
                      ),
                      child: Icon(
                        icon,
                        color: accent ?? AppColors.primary,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          message,
                          style: const TextStyle(
                            color: AppColors.foreground,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (detail != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            detail,
                            style: const TextStyle(
                              color: AppColors.mutedForeground,
                              fontSize: 12,
                              height: 1.3,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Teal accent — neutral info messages.
  static void info(BuildContext context, String message, {String? detail}) {
    show(
      context,
      message: message,
      detail: detail,
      icon: Icons.info_outline_rounded,
      accent: AppColors.primary,
    );
  }

  /// Green accent  wins, confirmations, virtual coin gains.
  static void success(BuildContext context, String message, {String? detail}) {
    show(
      context,
      message: message,
      detail: detail,
      icon: Icons.check_circle_outline_rounded,
      accent: AppColors.profit,
    );
  }

  /// Gold accent — soft warnings, low balance, near-cap states.
  static void warning(BuildContext context, String message, {String? detail}) {
    show(
      context,
      message: message,
      detail: detail,
      icon: Icons.warning_amber_rounded,
      accent: AppColors.warning,
    );
  }

  /// Red accent — destructive failures, validation errors.
  static void error(BuildContext context, String message, {String? detail}) {
    show(
      context,
      message: message,
      detail: detail,
      icon: Icons.error_outline_rounded,
      accent: AppColors.destructive,
      duration: const Duration(seconds: 4),
    );
  }
}
