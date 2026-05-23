import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/widgets/rivala_glass.dart';

/// D1.041 - Unified bottom sheet style.
///
/// Replaces the dozens of ad-hoc showModalBottomSheet(...) configurations
/// with one helper that enforces:
///
///   - Glass background (RivalaGlass.sheet, sigma 18)
///   - Top radius 32 (was: 24, 28, 32 mixed)
///   - 32x4 grab handle, 12px above content
///   - Edge insets 24h / 16v default
///   - useSafeArea + isScrollControlled by default
///   - Barrier color black 60%
///
/// Usage:
/// ```dart
/// RivalaSheet.show(
///   context,
///   builder: (ctx) => MyContent(),
/// );
/// ```
class RivalaSheet {
  RivalaSheet._();

  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    bool isDismissible = true,
    bool enableDrag = true,
    Color? backgroundTint,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.60),
      isScrollControlled: true,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      useSafeArea: true,
      builder: (ctx) => RivalaGlass.sheet(
        topRadius: 32,
        tint: backgroundTint,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(24, 12, 24, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _GrabHandle(),
                const SizedBox(height: 16),
                Flexible(child: builder(ctx)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GrabHandle extends StatelessWidget {
  const _GrabHandle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 4,
      decoration: BoxDecoration(
        color: AppColors.mutedForeground.withValues(alpha: 0.30),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
