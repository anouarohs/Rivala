import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/onboarding/presentation/providers/onboarding_state.dart';
import 'package:rivala/features/onboarding/presentation/widgets/onboarding_stage_scaffold.dart';

class OnboardingLanguageScreen extends ConsumerWidget {
  const OnboardingLanguageScreen({super.key});

  static const _languages = <_LanguageOption>[
    _LanguageOption(
      code: 'fr',
      flag: 'FR',
      label: 'Français',
      subtitle: 'Afrique du Nord, France, Belgique',
    ),
    _LanguageOption(
      code: 'ar',
      flag: 'AR',
      label: 'العربية',
      subtitle: 'المحتوى أولاً بالعربية',
    ),
    _LanguageOption(
      code: 'en',
      flag: 'EN',
      label: 'English',
      subtitle: 'International football coverage',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboarding = ref.watch(onboardingStateProvider);
    final canContinue = onboarding.language != null && onboarding.ageConfirmed;

    return OnboardingStageScaffold(
      step: 1,
      title: 'onboarding.language.title'.tr(),
      subtitle: 'onboarding.language.subtitle'.tr(),
      bottomAction: OnboardingPrimaryButton(
        label: 'common.continue'.tr(),
        onPressed: canContinue
            ? () {
                HapticFeedback.mediumImpact();
                context.push('/onboarding/country');
              }
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ..._languages.map(
            (language) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _LanguageCard(
                option: language,
                isSelected: onboarding.language == language.code,
                onTap: () {
                  unawaited(HapticFeedback.selectionClick());
                  unawaited(context.setLocale(Locale(language.code)));
                  ref.read(onboardingStateProvider.notifier).update(
                        (state) => state.copyWith(language: language.code),
                      );
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface2,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: onboarding.ageConfirmed
                    ? AppColors.primary.withValues(alpha: 0.28)
                    : AppColors.border,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: onboarding.ageConfirmed,
                  activeColor: AppColors.primary,
                  checkColor: AppColors.background,
                  side: BorderSide(
                    color: onboarding.ageConfirmed
                        ? AppColors.primary
                        : AppColors.mutedForeground,
                  ),
                  onChanged: (value) {
                    unawaited(HapticFeedback.selectionClick());
                    ref.read(onboardingStateProvider.notifier).update(
                          (state) =>
                              state.copyWith(ageConfirmed: value ?? false),
                        );
                  },
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'onboarding.language.age_gate'.tr(),
                          style: const TextStyle(
                            color: AppColors.foreground,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Inter',
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'onboarding.language.age_gate_hint'.tr(),
                          style: const TextStyle(
                            color: AppColors.mutedForeground,
                            fontSize: 12,
                            fontFamily: 'Inter',
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final _LanguageOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          height: 76,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.08)
                : AppColors.surface2,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.surface3,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  option.flag,
                  style: TextStyle(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.secondaryForeground,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'JetBrainsMono',
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.label,
                      style: TextStyle(
                        color: isSelected
                            ? AppColors.foreground
                            : AppColors.secondaryForeground,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'SpaceGrotesk',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      option.subtitle,
                      style: const TextStyle(
                        color: AppColors.mutedForeground,
                        fontSize: 12,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 180),
                opacity: isSelected ? 1 : 0,
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageOption {
  const _LanguageOption({
    required this.code,
    required this.flag,
    required this.label,
    required this.subtitle,
  });

  final String code;
  final String flag;
  final String label;
  final String subtitle;
}

