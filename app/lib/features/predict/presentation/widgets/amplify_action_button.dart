import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/models/amplified_pick.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/predict/presentation/widgets/amplify_pick_sheet.dart';

/// Compact "Amplify" button shown on a tipster's own public pending pick
/// card (typically inside `prediction_history_screen.dart`). Opens the
/// AmplifyPickSheet bottom sheet.
///
/// LAW-28: hidden when not eligible (`visible` == false). Caller decides
/// visibility based on:
///   - viewer is the prediction owner
///   - prediction.is_public == true
///   - prediction.status == 'pending'
///   - match.kickoff_at > now() + 5min
///   - viewer.role IN ('tipster','verified_tipster','sponsor','founder')
///
/// LAW-31: tap opens a non-blocking modal sheet.
/// LAW-33: analytics emitted from inside the sheet, not here.
class AmplifyActionButton extends ConsumerWidget {
  const AmplifyActionButton({
    required this.predictionId,
    required this.visible,
    super.key,
    this.dense = false,
    this.onResult,
  });

  final String predictionId;

  /// Caller-decided visibility flag. The button renders nothing when false
  /// so a non-tipster never sees it on their own pick card.
  final bool visible;

  /// Compact mode for tight rows.
  final bool dense;

  /// Optional callback fired after a successful amplification, useful for
  /// the parent to re-fetch the updated state without polling.
  final ValueChanged<AmplifyPickResult>? onResult;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!visible) return const SizedBox.shrink();

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _open(context),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: dense
              ? const EdgeInsetsDirectional.symmetric(horizontal: 8, vertical: 4)
              : const EdgeInsetsDirectional.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.bolt_outlined,
                color: AppColors.primary,
                size: dense ? 12 : 14,
              ),
              const SizedBox(width: 4),
              Text(
                'predict.amplify.button_amplify'.tr(),
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w900,
                  fontSize: dense ? 10 : 11,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context) async {
    final result = await showModalBottomSheet<AmplifyPickResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AmplifyPickSheet(predictionId: predictionId),
    );
    if (result != null && result.success && onResult != null) {
      onResult!(result);
    }
  }
}
