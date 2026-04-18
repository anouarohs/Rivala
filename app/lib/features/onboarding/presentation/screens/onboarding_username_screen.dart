import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/constants/app_constants.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/auth/data/auth_repository.dart';
import 'onboarding_language_screen.dart';

// Debounce state for username check
final _usernameCheckProvider = StateProvider<_UsernameCheckState>(
  (_) => const _UsernameCheckState(),
);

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
  final _usernameController = TextEditingController();
  final _displayNameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isSubmitting = false;
  String? _submitError;

  @override
  void dispose() {
    _usernameController.dispose();
    _displayNameController.dispose();
    super.dispose();
  }

  Future<void> _checkUsername(String value) async {
    final trimmed = value.trim().toLowerCase();
    if (trimmed.length < AppConstants.minUsernameLength) {
      ref.read(_usernameCheckProvider.notifier).state =
          const _UsernameCheckState();
      return;
    }

    ref.read(_usernameCheckProvider.notifier).state =
        _UsernameCheckState(username: trimmed, isChecking: true);

    try {
      final repo = ref.read(authRepositoryProvider);
      final available = await repo.isUsernameAvailable(trimmed);
      ref.read(_usernameCheckProvider.notifier).state = _UsernameCheckState(
        username: trimmed,
        isChecking: false,
        isAvailable: available,
        error: available ? null : 'onboarding.username.error_taken'.tr(),
      );
    } catch (e) {
      ref.read(_usernameCheckProvider.notifier).state = _UsernameCheckState(
        username: trimmed,
        isChecking: false,
        error: 'common.error_generic'.tr(),
      );
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final checkState = ref.read(_usernameCheckProvider);
    if (checkState.isAvailable != true) return;

    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    try {
      final user = ref.read(currentUserProvider);
      if (user == null) throw Exception('Not authenticated');

      final onboarding = ref.read(onboardingStateProvider);
      final repo = ref.read(authRepositoryProvider);

      await repo.completeOnboarding(
        userId: user.id,
        username: _usernameController.text.trim().toLowerCase(),
        displayName: _displayNameController.text.trim().isEmpty
            ? _usernameController.text.trim()
            : _displayNameController.text.trim(),
        language: onboarding.language ?? 'fr',
        country: onboarding.country ?? 'OTHER',
        favoriteClubExternalId: onboarding.favoriteClubExternalId,
        favoriteLeagueId: onboarding.favoriteLeagueId,
      );

      // Navigate to main app — router will handle this via authState listener
      if (mounted) {
        context.go('/');
      }
    } catch (e) {
      setState(() {
        _submitError = e.toString();
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final checkState = ref.watch(_usernameCheckProvider);
    final isFormReady = checkState.isAvailable == true && !_isSubmitting;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.foreground),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'onboarding.step_indicator'.tr(namedArgs: {'current': '4', 'total': '4'}),
          style: const TextStyle(
            color: AppColors.mutedForeground,
            fontSize: 13,
            fontWeight: FontWeight.w400,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                Text(
                  'onboarding.username.title'.tr(),
                  style: TextStyle(
                    color: AppColors.foreground,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'onboarding.username.subtitle'.tr(),
                  style: TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 28),
                // Username field
                Text(
                  'onboarding.username.label'.tr() + ' *',
                  style: TextStyle(
                    color: AppColors.secondaryForeground,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _usernameController,
                  style: const TextStyle(color: AppColors.foreground),
                  autocorrect: false,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    hintText: 'rivaal99',
                    hintStyle:
                        const TextStyle(color: AppColors.mutedForeground),
                    filled: true,
                    fillColor: AppColors.surface2,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: checkState.isAvailable == false
                            ? AppColors.loss
                            : AppColors.primary,
                        width: 1.5,
                      ),
                    ),
                    prefixText: '@  ',
                    prefixStyle: const TextStyle(color: AppColors.mutedForeground),
                    suffixIcon: checkState.isChecking
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primary,
                              ),
                            ),
                          )
                        : checkState.isAvailable == true
                            ? const Icon(Icons.check_circle,
                                color: AppColors.profit, size: 20)
                            : checkState.isAvailable == false
                                ? const Icon(Icons.cancel,
                                    color: AppColors.loss, size: 20)
                                : null,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'common.required'.tr();
                    if (v.trim().length < AppConstants.minUsernameLength) {
                      return 'onboarding.username.error_min'.tr(namedArgs: {'min': '${AppConstants.minUsernameLength}'});
                    }
                    if (v.trim().length > AppConstants.maxUsernameLength) {
                      return 'onboarding.username.error_max'.tr(namedArgs: {'max': '${AppConstants.maxUsernameLength}'});
                    }
                    final validChars = RegExp(r'^[a-z0-9_]+$');
                    if (!validChars.hasMatch(v.trim().toLowerCase())) {
                      return 'onboarding.username.error_format'.tr();
                    }
                    return null;
                  },
                  onChanged: (v) {
                    if (v.trim().length >= AppConstants.minUsernameLength) {
                      _checkUsername(v);
                    }
                  },
                ),
                if (checkState.error != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    checkState.error!,
                    style: const TextStyle(
                        color: AppColors.loss, fontSize: 12),
                  ),
                ],
                const SizedBox(height: 20),
                // Display name field (optional)
                Text(
                  'onboarding.displayName.label'.tr(),
                  style: TextStyle(
                    color: AppColors.secondaryForeground,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _displayNameController,
                  style: const TextStyle(color: AppColors.foreground),
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    hintText: 'onboarding.displayName.hint'.tr(),
                    hintStyle:
                        const TextStyle(color: AppColors.mutedForeground),
                    filled: true,
                    fillColor: AppColors.surface2,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                          color: AppColors.primary, width: 1.5),
                    ),
                  ),
                  onFieldSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 8),
                Text(
                  'onboarding.displayName.subtitle'.tr(),
                  style: TextStyle(
                      color: AppColors.mutedForeground, fontSize: 12),
                ),
                if (_submitError != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.loss.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border:
                          Border.all(color: AppColors.loss.withOpacity(0.3)),
                    ),
                    child: Text(
                      _submitError!,
                      style: const TextStyle(
                          color: AppColors.loss, fontSize: 13),
                    ),
                  ),
                ],
                const SizedBox(height: 32),
                // Reward hint
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: AppColors.primary.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      const Text('🎁', style: TextStyle(fontSize: 22)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'onboarding.reward.coins'.tr(namedArgs: {'amount': '500'}),
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'onboarding.reward.subtitle'.tr(),
                              style: const TextStyle(
                                color: AppColors.mutedForeground,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: isFormReady ? _submit : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.background,
                      disabledBackgroundColor: AppColors.surfaceHover,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.background,
                            ),
                          )
                        : Text(
                            'onboarding.create_account'.tr(),
                            style: TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 16),
                          ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
