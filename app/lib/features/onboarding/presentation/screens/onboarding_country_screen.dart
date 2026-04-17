import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import 'onboarding_language_screen.dart';
import 'onboarding_club_screen.dart';

class OnboardingCountryScreen extends ConsumerStatefulWidget {
  const OnboardingCountryScreen({super.key});

  @override
  ConsumerState<OnboardingCountryScreen> createState() =>
      _OnboardingCountryScreenState();
}

class _OnboardingCountryScreenState
    extends ConsumerState<OnboardingCountryScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  static const _countries = [
    (code: 'MA', label: 'Maroc', flag: '🇲🇦'),
    (code: 'DZ', label: 'Algérie', flag: '🇩🇿'),
    (code: 'TN', label: 'Tunisie', flag: '🇹🇳'),
    (code: 'FR', label: 'France', flag: '🇫🇷'),
    (code: 'BE', label: 'Belgique', flag: '🇧🇪'),
    (code: 'EG', label: 'Égypte', flag: '🇪🇬'),
    (code: 'SA', label: 'Arabie Saoudite', flag: '🇸🇦'),
    (code: 'AE', label: 'Émirats Arabes', flag: '🇦🇪'),
    (code: 'LY', label: 'Libye', flag: '🇱🇾'),
    (code: 'MR', label: 'Mauritanie', flag: '🇲🇷'),
    (code: 'SN', label: 'Sénégal', flag: '🇸🇳'),
    (code: 'CI', label: 'Côte d\'Ivoire', flag: '🇨🇮'),
    (code: 'CM', label: 'Cameroun', flag: '🇨🇲'),
    (code: 'NG', label: 'Nigeria', flag: '🇳🇬'),
    (code: 'GH', label: 'Ghana', flag: '🇬🇭'),
    (code: 'ES', label: 'Espagne', flag: '🇪🇸'),
    (code: 'DE', label: 'Allemagne', flag: '🇩🇪'),
    (code: 'IT', label: 'Italie', flag: '🇮🇹'),
    (code: 'PT', label: 'Portugal', flag: '🇵🇹'),
    (code: 'NL', label: 'Pays-Bas', flag: '🇳🇱'),
    (code: 'GB', label: 'Royaume-Uni', flag: '🇬🇧'),
    (code: 'CA', label: 'Canada', flag: '🇨🇦'),
    (code: 'US', label: 'États-Unis', flag: '🇺🇸'),
    (code: 'TR', label: 'Turquie', flag: '🇹🇷'),
    (code: 'QA', label: 'Qatar', flag: '🇶🇦'),
    (code: 'OTHER', label: 'Autre', flag: '🌍'),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<({String code, String label, String flag})> get _filtered {
    if (_query.isEmpty) return _countries;
    final q = _query.toLowerCase();
    return _countries
        .where((c) =>
            c.label.toLowerCase().contains(q) ||
            c.code.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final selected = ref.watch(onboardingStateProvider).country;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon:
              const Icon(Icons.arrow_back_ios, color: AppColors.foreground),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Étape 2 / 4',
          style: const TextStyle(
            color: AppColors.mutedForeground,
            fontSize: 13,
            fontWeight: FontWeight.w400,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              Text(
                'Ton pays',
                style: TextStyle(
                  color: AppColors.foreground,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Pour des ligues et classements adaptés.',
                style: TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                style: const TextStyle(color: AppColors.foreground),
                decoration: InputDecoration(
                  hintText: 'Rechercher...',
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
                  prefixIcon: const Icon(Icons.search,
                      color: AppColors.mutedForeground, size: 20),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  children: _filtered.map((country) {
                    final isSelected = selected == country.code;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: GestureDetector(
                        onTap: () {
                          ref
                              .read(onboardingStateProvider.notifier)
                              .update((s) =>
                                  s.copyWith(country: country.code));
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary.withOpacity(0.1)
                                : AppColors.surface2,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.surfaceHover,
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(country.flag,
                                  style: const TextStyle(fontSize: 22)),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  country.label,
                                  style: TextStyle(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.foreground,
                                    fontSize: 15,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                  ),
                                ),
                              ),
                              if (isSelected)
                                const Icon(Icons.check_circle,
                                    color: AppColors.primary, size: 20),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: selected == null
                      ? null
                      : () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const OnboardingClubScreen(),
                            ),
                          );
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
                  child: const Text(
                    'Continuer →',
                    style: TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15),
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
