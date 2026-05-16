import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/constants/legal_versions.dart';
import 'package:rivala/core/services/eula_check.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/widgets/rivala_dialog.dart';
import 'package:rivala/shared/widgets/rivala_snackbar.dart';
import 'package:url_launcher/url_launcher.dart';

/// D8.032 - Re-acceptance modal listener.
///
/// Wraps the main shell. On mount, runs [EulaCheck.check]. If the user's
/// stored versions are stale or missing, surfaces a non-dismissible
/// modal that lets them review the new Privacy + Terms and accept.
///
/// Until acceptance is recorded, monetized surfaces (store, paywall,
/// stand booking) should defer to this listener via [eulaCheckResultProvider].
class EulaReacceptanceListener extends ConsumerStatefulWidget {
  const EulaReacceptanceListener({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<EulaReacceptanceListener> createState() =>
      _EulaReacceptanceListenerState();
}

class _EulaReacceptanceListenerState
    extends ConsumerState<EulaReacceptanceListener> {
  bool _shown = false;

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<EulaCheckResult>>(eulaCheckResultProvider,
        (previous, next) {
      next.whenData((result) {
        if (_shown) return;
        if (result == EulaCheckResult.upToDate) return;
        _shown = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _showReacceptanceModal();
        });
      });
    });
    return widget.child;
  }

  Future<void> _showReacceptanceModal() async {
    final accepted = await RivalaDialog.show<bool>(
      context,
      barrierDismissible: false,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(
            Icons.gavel_rounded,
            color: AppColors.primary,
            size: 40,
          ),
          const SizedBox(height: 12),
          Text(
            'eula.reaccept_title'.tr(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.foreground,
              fontFamily: 'SpaceGrotesk',
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'eula.reaccept_message'.tr(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontFamily: 'Inter',
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => launchUrl(
                    Uri.parse(LegalVersions.privacyUrl),
                    mode: LaunchMode.externalApplication,
                  ),
                  child: Text('eula.read_privacy'.tr()),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => launchUrl(
                    Uri.parse(LegalVersions.termsUrl),
                    mode: LaunchMode.externalApplication,
                  ),
                  child: Text('eula.read_terms'.tr()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.background,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Text(
              'eula.accept_cta'.tr(),
              style: const TextStyle(
                fontFamily: 'SpaceGrotesk',
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (accepted == true && mounted) {
      try {
        await ref.read(eulaCheckServiceProvider).recordAcceptance();
        ref.invalidate(eulaCheckResultProvider);
      } on Object catch (e) {
        if (mounted) {
          RivalaSnackbar.error(
            context,
            'common.error_generic'.tr(),
            detail: e.toString(),
          );
        }
        _shown = false;
      }
    } else {
      _shown = false;
    }
  }
}
