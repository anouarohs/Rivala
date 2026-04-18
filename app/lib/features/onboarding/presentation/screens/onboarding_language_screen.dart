import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/localization_ext.dart';
import '../../../auth/presentation/widgets/rivala_logo.dart';

// ─── Onboarding state ────────────────────────────────────────────────────────

class OnboardingState {
  const OnboardingState({
    this.language,
    this.country,
    this.favoriteClubExternalId,
    this.favoriteLeagueId,
    this.username,
    this.displayName,
  });

  final String? language;
  final String? country;
  final String? favoriteClubExternalId;
  final String? favoriteLeagueId;
  final String? username;
  final String? displayName;

  OnboardingState copyWith({
    String? language,
    String? country,
    String? favoriteClubExternalId,
    String? favoriteLeagueId,
    String? username,
    String? displayName,
  }) {
    return OnboardingState(
      language: language ?? this.language,
      country: country ?? this.country,
      favoriteClubExternalId: favoriteClubExternalId ?? this.favoriteClubExternalId,
      favoriteLeagueId: favoriteLeagueId ?? this.favoriteLeagueId,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
    );
  }
}

final onboardingStateProvider =
    StateProvider<OnboardingState>((ref) => const OnboardingState());

// ─── Language selection screen ────────────────────────────────────────────

class OnboardingLanguageScreen extends ConsumerWidget {
  const OnboardingLanguageScreen({super.key});

  static const _languages = [
    (code: 'fr', label: 'Français', flag: '🇫🇷', sub: 'Interface en français'),
    (code: 'ar', label: 'العربية', flag: '🇲🇦', sub: 'واجهة بالعربية'),
    (code: 'en', label: 'English', flag: '🇬🇧', sub: 'Interface in English'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(onboardingStateProvider).language;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),
              const Center(child: RivalaLogo(showTagline: false)),
              const SizedBox(height: 48),
              Text(
                'onboarding.language.title'.tr(),
                style: TextStyle(
                  color: AppColors.foreground,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              Text(
                'onboarding.step_indicator'.tr(namedArgs: {'current': '1', 'total': '4'}),
                style: TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 13,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Expanded(
                child: ListView(
                  children: _languages.map((lang) {
                    final isSelected = selected == lang.code;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _LanguageCard(
                        flag: lang.flag,
                        label: lang.label,
                        sub: lang.sub,
                        isSelected: isSelected,
                        onTap: () {
                          ref
                              .read(onboardingStateProvider.notifier)
                              .update((s) => s.copyWith(language: lang.code));
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: selected == null
                      ? null
                      : () {
                          context.push('/onboarding/country');
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.background,
                    disabledBackgroundColor: AppColors.surfaceHover,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'common.continue'.tr(),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.flag,
    required this.label,
    required this.sub,
    required this.isSelected,
    required this.onTap,
  });

  final String flag;
  final String label;
  final String sub;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.1) : AppColors.surface2,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.surfaceHover,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Text(flag, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: isSelected ? AppColors.primary : AppColors.foreground,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sub,
                    style: const TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: AppColors.primary, size: 22),
          ],
        ),
      ),
    );
  }
}
