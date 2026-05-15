import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';

/// S76.4 — Anti-scam report bottom sheet.
///
/// Shows a list of report reasons, optional details field, and submits
/// via `submit_user_report_v1` RPC. Handles cooldown gracefully.
///
/// Usage:
/// ```dart
/// ReportSheet.show(context, ref, reportedUserId: 'uuid');
/// ```
class ReportSheet extends ConsumerStatefulWidget {
  const ReportSheet({required this.reportedUserId, super.key});

  final String reportedUserId;

  /// Convenience method to show the sheet.
  static Future<void> show(
    BuildContext context,
    WidgetRef ref, {
    required String reportedUserId,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ReportSheet(reportedUserId: reportedUserId),
    );
  }

  @override
  ConsumerState<ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends ConsumerState<ReportSheet> {
  String? _selectedReason;
  final _detailsController = TextEditingController();
  bool _isSubmitting = false;

  static const _reasons = [
    'scam',
    'fake_picks',
    'harassment',
    'spam',
    'impersonation',
    'other',
  ];

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.mutedForeground.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Title
            Text(
              'report.title'.tr(),
              style: const TextStyle(
                color: AppColors.foreground,
                fontSize: 18,
                fontWeight: FontWeight.w900,
                fontFamily: 'SpaceGrotesk',
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'report.subtitle'.tr(),
              style: const TextStyle(
                color: AppColors.mutedForeground,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 16),
            // Reason chips
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _reasons.map((reason) {
                final isSelected = _selectedReason == reason;
                return GestureDetector(
                  onTap: () => setState(() => _selectedReason = reason),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.loss.withValues(alpha: 0.15)
                          : AppColors.surface3,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.loss.withValues(alpha: 0.6)
                            : AppColors.border,
                      ),
                    ),
                    child: Text(
                      'report.reason_$reason'.tr(),
                      style: TextStyle(
                        color:
                            isSelected ? AppColors.loss : AppColors.foreground,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            // Details field
            TextField(
              controller: _detailsController,
              maxLength: 200,
              maxLines: 3,
              style: const TextStyle(color: AppColors.foreground, fontSize: 13),
              decoration: InputDecoration(
                hintText: 'report.details_hint'.tr(),
                hintStyle: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 12,
                ),
                filled: true,
                fillColor: AppColors.surface3,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
                counterStyle: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 10,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Submit button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed:
                    _selectedReason == null || _isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.loss,
                  disabledBackgroundColor:
                      AppColors.loss.withValues(alpha: 0.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        'report.submit'.tr(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_selectedReason == null) return;
    setState(() => _isSubmitting = true);

    try {
      final client = ref.read(supabaseClientProvider);
      final result = await client.rpc(
        'submit_user_report_v1',
        params: {
          'p_reported_user_id': widget.reportedUserId,
          'p_reason': _selectedReason,
          'p_details': _detailsController.text.trim().isEmpty
              ? null
              : _detailsController.text.trim(),
        },
      );

      if (!mounted) return;

      final response = result as Map<String, dynamic>?;
      final success = response?['success'] as bool? ?? false;
      final code = response?['code'] as String?;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('report.submitted'.tr()),
            backgroundColor: AppColors.profit,
          ),
        );
        Navigator.of(context).pop();
      } else if (code == 'COOLDOWN_ACTIVE') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('report.cooldown'.tr()),
            backgroundColor: AppColors.warning,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('report.error'.tr()),
            backgroundColor: AppColors.loss,
          ),
        );
      }
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('report.error'.tr()),
            backgroundColor: AppColors.loss,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}
