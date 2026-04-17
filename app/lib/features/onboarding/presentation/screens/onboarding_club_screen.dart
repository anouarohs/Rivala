import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import 'onboarding_language_screen.dart';
import 'onboarding_username_screen.dart';

class OnboardingClubScreen extends ConsumerStatefulWidget {
  const OnboardingClubScreen({super.key});

  @override
  ConsumerState<OnboardingClubScreen> createState() =>
      _OnboardingClubScreenState();
}

class _OnboardingClubScreenState extends ConsumerState<OnboardingClubScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  // Popular clubs by region (external_id matches API-Football team id)
  static const _clubs = [
    // Morocco
    (extId: '5591', name: 'Wydad Casablanca', country: 'MA', emoji: '🔴'),
    (extId: '5590', name: 'Raja Casablanca', country: 'MA', emoji: '🟢'),
    (extId: '5592', name: 'FUS Rabat', country: 'MA', emoji: '🔵'),
    (extId: '5593', name: 'FAR Rabat', country: 'MA', emoji: '🟤'),
    (extId: '5594', name: 'RSB Berkane', country: 'MA', emoji: '🟠'),
    // France
    (extId: '85', name: 'Paris Saint-Germain', country: 'FR', emoji: '🔵'),
    (extId: '80', name: 'Lyon', country: 'FR', emoji: '🔵'),
    (extId: '91', name: 'Marseille', country: 'FR', emoji: '🔵'),
    // Spain
    (extId: '541', name: 'Real Madrid', country: 'ES', emoji: '⚪'),
    (extId: '529', name: 'FC Barcelone', country: 'ES', emoji: '🔵'),
    (extId: '531', name: 'Atlético Madrid', country: 'ES', emoji: '🔴'),
    // England
    (extId: '33', name: 'Manchester United', country: 'GB', emoji: '🔴'),
    (extId: '40', name: 'Liverpool', country: 'GB', emoji: '🔴'),
    (extId: '50', name: 'Manchester City', country: 'GB', emoji: '🔵'),
    (extId: '42', name: 'Arsenal', country: 'GB', emoji: '🔴'),
    (extId: '47', name: 'Tottenham', country: 'GB', emoji: '⚪'),
    (extId: '49', name: 'Chelsea', country: 'GB', emoji: '🔵'),
    // Germany
    (extId: '157', name: 'Bayern Munich', country: 'DE', emoji: '🔴'),
    (extId: '165', name: 'Borussia Dortmund', country: 'DE', emoji: '🟡'),
    // Italy
    (extId: '489', name: 'AC Milan', country: 'IT', emoji: '🔴'),
    (extId: '505', name: 'Inter Milan', country: 'IT', emoji: '🔵'),
    (extId: '496', name: 'Juventus', country: 'IT', emoji: '⚫'),
    // Senegal & Africa
    (extId: '5596', name: 'TP Mazembe', country: 'CD', emoji: '🔴'),
    (extId: '5597', name: 'Al Ahly', country: 'EG', emoji: '🔴'),
    (extId: '5598', name: 'Zamalek', country: 'EG', emoji: '⚪'),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<({String extId, String name, String country, String emoji})>
      get _filtered {
    if (_query.isEmpty) return _clubs;
    final q = _query.toLowerCase();
    return _clubs.where((c) => c.name.toLowerCase().contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final selected =
        ref.watch(onboardingStateProvider).favoriteClubExternalId;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.foreground),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Étape 3 / 4',
          style: TextStyle(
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
              const Text(
                'Ton club de cœur',
                style: TextStyle(
                  color: AppColors.foreground,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Optionnel — tu peux passer cette étape.',
                style: TextStyle(color: AppColors.mutedForeground, fontSize: 14),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                style: const TextStyle(color: AppColors.foreground),
                decoration: InputDecoration(
                  hintText: 'Rechercher un club...',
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
                  children: [
                    ..._filtered.map((club) {
                      final isSelected = selected == club.extId;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: GestureDetector(
                          onTap: () {
                            ref
                                .read(onboardingStateProvider.notifier)
                                .update((s) => s.copyWith(
                                    favoriteClubExternalId:
                                        isSelected ? null : club.extId));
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
                                Text(club.emoji,
                                    style: const TextStyle(fontSize: 22)),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    club.name,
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
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        // Skip — no club selected
                        ref
                            .read(onboardingStateProvider.notifier)
                            .update((s) =>
                                s.copyWith(favoriteClubExternalId: ''));
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const OnboardingUsernameScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        'Passer',
                        style: TextStyle(color: AppColors.mutedForeground),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  const OnboardingUsernameScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.background,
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
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
