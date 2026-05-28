import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/constants/app_constants.dart';
import 'package:rivala/core/constants/legal_versions.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/auth/data/auth_repository.dart';
import 'package:rivala/features/onboarding/presentation/providers/onboarding_state.dart';
import 'package:rivala/features/onboarding/presentation/widgets/onboarding_stage_scaffold.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

final _usernameCheckProvider =
    StateProvider<_UsernameCheckState>((_) => const _UsernameCheckState());

class _UsernameCheckState {
  const _UsernameCheckState({
    this.username,
    this.isChecking = false,
    this.isAvailable,
    this.error,
  });

  final String? username;
  final bool isChecking;
  final bool? isAvailable;
  final String? error;
}

class OnboardingUsernameScreen extends ConsumerStatefulWidget {
  const OnboardingUsernameScreen({super.key});

  @override
  ConsumerState<OnboardingUsernameScreen> createState() =>
      _OnboardingUsernameScreenState();
}

class _OnboardingUsernameScreenState
    extends ConsumerState<OnboardingUsernameScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _displayNameController = TextEditingController();
  final TextEditingController _referralCodeController =
      TextEditingController(); // D9.021
  Timer? _debounce;

  bool _isSubmitting = false;
  String? _submitError;
  // D8.016 - explicit, NON-pre-checked consent flag.
  bool _consentAccepted = false;

  @override
  void initState() {
    super.initState();
    _usernameController.addListener(_onUsernameChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _usernameController
      ..removeListener(_onUsernameChanged)
      ..dispose();
    _displayNameController.dispose();
    _referralCodeController.dispose(); // D9.021
    super.dispose();
  }

  void _onUsernameChanged() {
    final rawUsername = _usernameController.text.trim().toLowerCase();
    _submitError = null;

    if (rawUsername.length < AppConstants.minUsernameLength) {
      ref.read(_usernameCheckProvider.notifier).state =
          const _UsernameCheckState();
      setState(() {});
      return;
    }

    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _checkUsername(rawUsername);
    });
    setState(() {});
  }

  Future<void> _checkUsername(String username) async {
    ref.read(_usernameCheckProvider.notifier).state = _UsernameCheckState(
      username: username,
      isChecking: true,
    );

    try {
      final isAvailable =
          await ref.read(authRepositoryProvider).isUsernameAvailable(username);
      ref.read(_usernameCheckProvider.notifier).state = _UsernameCheckState(
        username: username,
        isAvailable: isAvailable,
        error: isAvailable ? null : 'onboarding.username.error_taken'.tr(),
      );
    } on Object {
      ref.read(_usernameCheckProvider.notifier).state = _UsernameCheckState(
        username: username,
        isAvailable: false,
        error: 'common.error_generic'.tr(),
      );
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final checkState = ref.read(_usernameCheckProvider);
    if (checkState.isAvailable != true) {
      return;
    }

    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    try {
      final user = ref.read(currentUserProvider);
      if (user == null) {
        throw Exception('Unauthenticated');
      }

      final onboarding = ref.read(onboardingStateProvider);
      await ref.read(authRepositoryProvider).completeOnboarding(
            userId: user.id,
            username: _usernameController.text.trim().toLowerCase(),
            displayName: _displayNameController.text.trim().isEmpty
                ? _usernameController.text.trim()
                : _displayNameController.text.trim(),
            language: onboarding.language ?? 'en',
            country: onboarding.country ?? 'MA',
            favoriteClubExternalId: onboarding.favoriteClubExternalId,
            favoriteLeagueId: onboarding.favoriteLeagueId,
          );

      // D8.016 - persist EULA acceptance after profile creation. Failure
      // is logged but does not block the flow; a missing row is detected
      // at next login by the version-diff check (D8.032 next commit).
      try {
        await ref.read(supabaseClientProvider).from('eula_acceptances').upsert({
          'user_id': user.id,
          'privacy_version': LegalVersions.privacy,
          'terms_version': LegalVersions.terms,
          'accepted_at': DateTime.now().toUtc().toIso8601String(),
        });
      } on Object catch (e) {
        debugPrint('[onboarding] eula upsert failed: $e');
      }

      // D9.021 - apply referral code if provided. Fire-and-forget;
      // failure does not block onboarding completion.
      final referralCode = _referralCodeController.text.trim();
      if (referralCode.isNotEmpty) {
        try {
          await ref
              .read(supabaseClientProvider)
              .functions
              .invoke('apply-referral', body: {'code': referralCode});
        } on Object catch (e) {
          debugPrint('[onboarding] apply-referral failed: $e');
        }
      }

      if (!mounted) {
        return;
      }

      unawaited(HapticFeedback.mediumImpact());
      context.go('/');
    } on Object catch (error) {
      // v18.2.11 TROU#1 — friendly error handling for the race-condition
      // case where the username was free during debounced check but got
      // taken between check and submit (rare but real). Plus suggest an
      // alternative with 3-digit suffix so the user keeps momentum
      // instead of cold-restarting their identity choice.
      final detected = _detectSubmitError(error);
      if (!mounted) return;
      setState(() {
        _submitError = detected.$1;
        _isSubmitting = false;
        if (detected.$2 != null) {
          // Auto-suggest: pre-fill with the variant. User can tap submit
          // again or tweak. Cursor at end for fluent editing.
          _usernameController
            ..text = detected.$2!
            ..selection = TextSelection.collapsed(offset: detected.$2!.length);
          // Re-trigger the availability check on the suggestion so the
          // submit button enables once it's confirmed free.
          _onUsernameChanged();
        }
      });
    }
  }

  /// Returns (friendly_message, suggested_username_or_null) from the raw
  /// exception. Detects PostgrestException code 23505 (unique violation)
  /// + Supabase AuthException + falls back to a generic message instead
  /// of the raw error.toString().
  (String, String?) _detectSubmitError(Object error) {
    final raw = _usernameController.text.trim().toLowerCase();
    if (error is PostgrestException) {
      // 23505 unique_violation OR explicit "duplicate" / "already exists"
      if (error.code == '23505' ||
          error.message.toLowerCase().contains('duplicate') ||
          error.message.toLowerCase().contains('already exists')) {
        return (
          'onboarding.username.error_taken_race'.tr(),
          _suggestAlternative(raw),
        );
      }
      return ('common.error_generic'.tr(), null);
    }
    if (error is AuthException) {
      return (error.message, null);
    }
    // Fallback — never leak raw error.toString() to the user.
    return ('common.error_generic'.tr(), null);
  }

  /// 3-digit suffix suggestion. Deterministic-ish (uses millisecond
  /// time hash) so multiple retries give different alternatives.
  String _suggestAlternative(String base) {
    final suffix = (DateTime.now().millisecondsSinceEpoch % 1000)
        .toString()
        .padLeft(3, '0');
    final trimmed = base.length > 12 ? base.substring(0, 12) : base;
    return '${trimmed}_$suffix';
  }

  @override
  Widget build(BuildContext context) {
    final usernameState = ref.watch(_usernameCheckProvider);
    final usernameValue = _usernameController.text.trim();
    final isFormReady = !_isSubmitting &&
        _consentAccepted &&
        (usernameState.isAvailable ?? false) &&
        usernameValue.length >= AppConstants.minUsernameLength;

    return OnboardingStageScaffold(
      step: 4,
      onBack: context.pop,
      title: 'onboarding.username.title'.tr(),
      subtitle: 'onboarding.username.subtitle'.tr(),
      bottomAction: OnboardingPrimaryButton(
        label: 'onboarding.create_account'.tr(),
        onPressed: isFormReady ? _submit : null,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _usernameController,
              style: BrandTypography.display(
                color: AppColors.foreground,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
              autocorrect: false,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp('[a-zA-Z0-9_]')),
              ],
              decoration: InputDecoration(
                labelText: 'onboarding.username.label'.tr(),
                labelStyle: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 13,
                  fontFamily: 'Inter',
                ),
                hintText: 'rivala_98',
                hintStyle: BrandTypography.display(
                  color: AppColors.mutedForeground,
                  fontSize: 18,
                ),
                prefixText: '@ ',
                prefixStyle: BrandTypography.mono(
                  color: AppColors.primary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
                suffixIcon: _UsernameStatusIcon(state: usernameState),
                filled: true,
                fillColor: AppColors.surface2,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide(
                    color: usernameState.isAvailable == false
                        ? AppColors.loss
                        : AppColors.primary,
                    width: 1.5,
                  ),
                ),
              ),
              validator: (value) {
                final trimmed = value?.trim() ?? '';
                if (trimmed.isEmpty) {
                  return 'common.required'.tr();
                }
                if (trimmed.length < AppConstants.minUsernameLength) {
                  return 'onboarding.username.error_min'.tr(
                    namedArgs: {'min': '${AppConstants.minUsernameLength}'},
                  );
                }
                if (trimmed.length > AppConstants.maxUsernameLength) {
                  return 'onboarding.username.error_max'.tr(
                    namedArgs: {'max': '${AppConstants.maxUsernameLength}'},
                  );
                }
                if (!RegExp(r'^[a-z0-9_]+$').hasMatch(trimmed.toLowerCase())) {
                  return 'onboarding.username.error_format'.tr();
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            _UsernameStatusText(
              currentValue: usernameValue,
              state: usernameState,
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface2,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'onboarding.username.preview_label'.tr(),
                    style: BrandTypography.mono(
                      color: AppColors.mutedForeground,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    usernameValue.isEmpty
                        ? '@rivala'
                        : '@${usernameValue.toLowerCase()}',
                    style: BrandTypography.display(
                      color: AppColors.foreground,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'onboarding.username.preview_hint'.tr(),
                    style: const TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 12,
                      fontFamily: 'Inter',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _displayNameController,
              style: const TextStyle(
                color: AppColors.foreground,
                fontSize: 15,
                fontFamily: 'Inter',
              ),
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: 'onboarding.displayName.label'.tr(),
                labelStyle: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 13,
                  fontFamily: 'Inter',
                ),
                hintText: 'onboarding.displayName.hint'.tr(),
                hintStyle: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 15,
                  fontFamily: 'Inter',
                ),
                filled: true,
                fillColor: AppColors.surface2,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide(
                    color: AppColors.primary.withValues(alpha: 0.5),
                    width: 1.5,
                  ),
                ),
              ),
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 8),
            Text(
              'onboarding.displayName.subtitle'.tr(),
              style: const TextStyle(
                color: AppColors.mutedForeground,
                fontSize: 12,
                fontFamily: 'Inter',
              ),
            ),
            const SizedBox(height: 24),
            // D8.016 - mandatory NON-pre-checked consent checkbox.
            _ConsentRow(
              accepted: _consentAccepted,
              onChanged: (v) => setState(() => _consentAccepted = v ?? false),
              onTapPrivacy: () => launchUrl(
                Uri.parse(LegalVersions.privacyUrl),
                mode: LaunchMode.externalApplication,
              ),
              onTapTerms: () => launchUrl(
                Uri.parse(LegalVersions.termsUrl),
                mode: LaunchMode.externalApplication,
              ),
            ),
            // D9.021: referral code optional field
            const SizedBox(height: 16),
            TextFormField(
              controller: _referralCodeController,
              style: const TextStyle(
                color: AppColors.foreground,
                fontSize: 15,
                fontFamily: 'Inter',
              ),
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                hintText: 'Code parrainage (optionnel)',
                hintStyle: const TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 14,
                  fontFamily: 'Inter',
                ),
                filled: true,
                fillColor: AppColors.surface2,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide(
                    color: AppColors.primary.withValues(alpha: 0.5),
                    width: 1.5,
                  ),
                ),
                prefixIcon: const Icon(
                  Icons.card_giftcard_rounded,
                  color: AppColors.mutedForeground,
                  size: 20,
                ),
              ),
            ),
            if (_submitError != null) ...[
              const SizedBox(height: 16),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.loss.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.loss.withValues(alpha: 0.22),
                  ),
                ),
                child: Text(
                  _submitError!,
                  style: const TextStyle(
                    color: AppColors.loss,
                    fontSize: 13,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _UsernameStatusIcon extends StatelessWidget {
  const _UsernameStatusIcon({required this.state});

  final _UsernameCheckState state;

  @override
  Widget build(BuildContext context) {
    if (state.isChecking) {
      return const Padding(
        padding: EdgeInsets.all(14),
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.primary,
          ),
        ),
      );
    }

    if (state.isAvailable ?? false) {
      return const Icon(
        Icons.check_circle_rounded,
        color: AppColors.profit,
      );
    }

    if (state.isAvailable == false) {
      return const Icon(
        Icons.cancel_rounded,
        color: AppColors.loss,
      );
    }

    return const SizedBox.shrink();
  }
}

class _UsernameStatusText extends StatelessWidget {
  const _UsernameStatusText({
    required this.currentValue,
    required this.state,
  });

  final String currentValue;
  final _UsernameCheckState state;

  @override
  Widget build(BuildContext context) {
    String label;
    Color color;

    if (currentValue.length < AppConstants.minUsernameLength) {
      label = 'onboarding.username.helper'.tr(
        namedArgs: {'min': '${AppConstants.minUsernameLength}'},
      );
      color = AppColors.mutedForeground;
    } else if (state.isChecking) {
      label = 'onboarding.username.checking'.tr();
      color = AppColors.primary;
    } else if (state.isAvailable ?? false) {
      label = 'onboarding.username.available'.tr();
      color = AppColors.profit;
    } else if (state.error != null) {
      label = state.error!;
      color = AppColors.loss;
    } else {
      label = 'onboarding.username.helper'.tr(
        namedArgs: {'min': '${AppConstants.minUsernameLength}'},
      );
      color = AppColors.mutedForeground;
    }

    return Text(
      label,
      style: TextStyle(
        color: color,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        fontFamily: 'Inter',
      ),
    );
  }
}

/// D8.016 - Consent checkbox row with inline tappable Privacy + Terms
/// links. The checkbox is rendered NON-pre-checked at first paint and
/// the parent gates the submit button on [accepted].
class _ConsentRow extends StatelessWidget {
  const _ConsentRow({
    required this.accepted,
    required this.onChanged,
    required this.onTapPrivacy,
    required this.onTapTerms,
  });

  final bool accepted;
  final ValueChanged<bool?> onChanged;
  final VoidCallback onTapPrivacy;
  final VoidCallback onTapTerms;

  @override
  Widget build(BuildContext context) {
    const base = TextStyle(
      color: AppColors.foreground,
      fontSize: 13,
      fontFamily: 'Inter',
      height: 1.5,
    );
    const link = TextStyle(
      color: AppColors.primary,
      fontSize: 13,
      fontFamily: 'Inter',
      height: 1.5,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: SizedBox(
            width: 24,
            height: 24,
            child: Checkbox(
              value: accepted,
              onChanged: onChanged,
              activeColor: AppColors.primary,
              checkColor: AppColors.background,
              side: const BorderSide(
                color: AppColors.mutedForeground,
                width: 1.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 1),
            child: RichText(
              text: TextSpan(
                style: base,
                children: [
                  TextSpan(text: 'onboarding.consent.prefix'.tr()),
                  TextSpan(
                    text: 'onboarding.consent.privacy'.tr(),
                    style: link,
                    recognizer: _Tap(onTapPrivacy),
                  ),
                  TextSpan(text: 'onboarding.consent.and'.tr()),
                  TextSpan(
                    text: 'onboarding.consent.terms'.tr(),
                    style: link,
                    recognizer: _Tap(onTapTerms),
                  ),
                  TextSpan(text: 'onboarding.consent.suffix'.tr()),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Tap extends TapGestureRecognizer {
  _Tap(VoidCallback handler) {
    onTap = handler;
  }
}
