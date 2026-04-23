import 'package:flutter_riverpod/flutter_riverpod.dart';

class OnboardingState {
  const OnboardingState({
    this.language,
    this.country,
    this.favoriteClubExternalId,
    this.favoriteLeagueId,
    this.username,
    this.displayName,
    this.ageConfirmed = false,
  });

  final String? language;
  final String? country;
  final String? favoriteClubExternalId;
  final String? favoriteLeagueId;
  final String? username;
  final String? displayName;
  final bool ageConfirmed;

  OnboardingState copyWith({
    String? language,
    String? country,
    String? favoriteClubExternalId,
    String? favoriteLeagueId,
    String? username,
    String? displayName,
    bool? ageConfirmed,
  }) {
    return OnboardingState(
      language: language ?? this.language,
      country: country ?? this.country,
      favoriteClubExternalId:
          favoriteClubExternalId ?? this.favoriteClubExternalId,
      favoriteLeagueId: favoriteLeagueId ?? this.favoriteLeagueId,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      ageConfirmed: ageConfirmed ?? this.ageConfirmed,
    );
  }
}

final onboardingStateProvider = StateProvider<OnboardingState>(
  // EN is the default language — user can change during onboarding
  (ref) => const OnboardingState(language: 'en'),
);
