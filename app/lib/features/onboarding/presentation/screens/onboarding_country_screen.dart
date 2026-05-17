import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/onboarding/presentation/providers/onboarding_state.dart';
import 'package:rivala/features/onboarding/presentation/widgets/onboarding_stage_scaffold.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

class OnboardingCountryScreen extends ConsumerStatefulWidget {
  const OnboardingCountryScreen({super.key});

  @override
  ConsumerState<OnboardingCountryScreen> createState() =>
      _OnboardingCountryScreenState();
}

class _OnboardingCountryScreenState
    extends ConsumerState<OnboardingCountryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  static const List<_CountryOption> _countries = <_CountryOption>[
    _CountryOption('MA', 'Morocco', 'المغرب'),
    _CountryOption('DZ', 'Algeria', 'الجزائر'),
    _CountryOption('TN', 'Tunisia', 'تونس'),
    _CountryOption('EG', 'Egypt', 'مصر'),
    _CountryOption('FR', 'France', 'فرنسا'),
    _CountryOption('BE', 'Belgium', 'بلجيكا'),
    _CountryOption('NL', 'Netherlands', 'هولندا'),
    _CountryOption('GB', 'United Kingdom', 'المملكة المتحدة'),
    _CountryOption('ES', 'Spain', 'إسبانيا'),
    _CountryOption('DE', 'Germany', 'ألمانيا'),
    _CountryOption('IT', 'Italy', 'إيطاليا'),
    _CountryOption('PT', 'Portugal', 'البرتغال'),
    _CountryOption('SA', 'Saudi Arabia', 'السعودية'),
    _CountryOption('AE', 'United Arab Emirates', 'الإمارات'),
    _CountryOption('QA', 'Qatar', 'قطر'),
    _CountryOption('SN', 'Senegal', 'السنغال'),
    _CountryOption('CM', 'Cameroon', 'الكاميرون'),
    _CountryOption('CI', "Cote d'Ivoire", 'ساحل العاج'),
    _CountryOption('GH', 'Ghana', 'غانا'),
    _CountryOption('US', 'United States', 'الولايات المتحدة'),
    _CountryOption('CA', 'Canada', 'كندا'),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_CountryOption> get _filteredCountries {
    if (_query.trim().isEmpty) {
      return _countries;
    }

    final query = _query.trim().toLowerCase();
    return _countries.where((country) {
      return country.code.toLowerCase().contains(query) ||
          country.englishName.toLowerCase().contains(query) ||
          country.arabicName.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final selectedCountry = ref.watch(onboardingStateProvider).country;

    return OnboardingStageScaffold(
      step: 2,
      onBack: context.pop,
      title: 'onboarding.country.title'.tr(),
      subtitle: 'onboarding.country.subtitle'.tr(),
      bottomAction: OnboardingPrimaryButton(
        label: 'common.continue'.tr(),
        onPressed: selectedCountry == null
            ? null
            : () {
                HapticFeedback.mediumImpact();
                context.push('/onboarding/club');
              },
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _searchController,
            style: const TextStyle(
              color: AppColors.foreground,
              fontSize: 14,
              fontFamily: 'Inter',
            ),
            decoration: InputDecoration(
              hintText: 'common.search'.tr(),
              hintStyle: const TextStyle(
                color: AppColors.mutedForeground,
                fontSize: 14,
                fontFamily: 'Inter',
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.mutedForeground,
              ),
              filled: true,
              fillColor: AppColors.surface3,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: AppColors.primary.withValues(alpha: 0.5),
                ),
              ),
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: 18),
          ..._filteredCountries.map(
            (country) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _CountryCard(
                country: country,
                isSelected: selectedCountry == country.code,
                onTap: () {
                  HapticFeedback.selectionClick();
                  ref.read(onboardingStateProvider.notifier).update(
                        (state) => state.copyWith(country: country.code),
                      );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CountryCard extends StatelessWidget {
  const _CountryCard({
    required this.country,
    required this.isSelected,
    required this.onTap,
  });

  final _CountryOption country;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.08)
                : AppColors.surface2,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.surface3,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  country.code,
                  style: BrandTypography.mono(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.secondaryForeground,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      country.englishName,
                      style: const TextStyle(
                        color: AppColors.foreground,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Inter',
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      country.arabicName,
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
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CountryOption {
  const _CountryOption(this.code, this.englishName, this.arabicName);

  final String code;
  final String englishName;
  final String arabicName;
}
