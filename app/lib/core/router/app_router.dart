import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:rivala/core/config/local_view.dart';
import 'package:rivala/core/models/chat_room.dart';
import 'package:rivala/core/providers/premium_provider.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/services/ads_service.dart';
import 'package:rivala/core/services/iap_service.dart';
import 'package:rivala/core/services/notification_service.dart';
import 'package:rivala/core/services/sound_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/admin/presentation/screens/admin_dashboard_screen.dart';
import 'package:rivala/features/auth/presentation/screens/login_screen.dart';
import 'package:rivala/features/auth/presentation/screens/otp_verify_screen.dart';
import 'package:rivala/features/chat/presentation/screens/chat_room_screen.dart';
import 'package:rivala/features/chat/presentation/screens/rooms_screen.dart';
import 'package:rivala/features/chat/presentation/screens/voice_room_screen.dart';
import 'package:rivala/features/home/presentation/screens/global_activity_screen.dart';
import 'package:rivala/features/home/presentation/screens/home_screen.dart';
import 'package:rivala/features/inventory/presentation/screens/inventory_screen.dart';
import 'package:rivala/features/leaderboard/presentation/screens/hall_of_fame_screen.dart';
import 'package:rivala/features/leaderboard/presentation/screens/leaderboard_screen.dart';
import 'package:rivala/features/leaderboard/presentation/screens/tournament_hub_screen.dart';
import 'package:rivala/features/live/presentation/screens/match_detail_screen.dart';
import 'package:rivala/features/missions/presentation/screens/missions_screen.dart';
import 'package:rivala/features/missions/presentation/screens/quiz_play_screen.dart';
import 'package:rivala/features/missions/presentation/screens/rival_wheel_screen.dart';
import 'package:rivala/features/missions/presentation/screens/scratch_card_screen.dart';
import 'package:rivala/features/missions/presentation/screens/shootout_screen.dart';
import 'package:rivala/features/notifications/presentation/screens/notification_settings_screen.dart';
import 'package:rivala/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:rivala/features/onboarding/presentation/screens/age_gate_screen.dart';
import 'package:rivala/features/onboarding/presentation/screens/arena_splash_screen.dart';
import 'package:rivala/features/onboarding/presentation/screens/onboarding_club_screen.dart';
import 'package:rivala/features/onboarding/presentation/screens/onboarding_country_screen.dart';
import 'package:rivala/features/onboarding/presentation/screens/onboarding_language_screen.dart';
import 'package:rivala/features/onboarding/presentation/screens/onboarding_username_screen.dart';
import 'package:rivala/features/onboarding/presentation/screens/tutorial_pick_screen.dart';
import 'package:rivala/features/onboarding/presentation/widgets/welcome_celebration_overlay.dart';
import 'package:rivala/features/predict/presentation/screens/pronos_screen.dart';
import 'package:rivala/features/profile/data/economy_repository.dart';
import 'package:rivala/features/profile/presentation/screens/avatar_shop_screen.dart';
import 'package:rivala/features/profile/presentation/screens/cosmetic_ladder_screen.dart';
import 'package:rivala/features/profile/presentation/screens/badges_screen.dart';
import 'package:rivala/features/profile/presentation/screens/divisions_screen.dart';
import 'package:rivala/features/profile/presentation/screens/match_log_screen.dart';
import 'package:rivala/features/profile/presentation/screens/prediction_history_screen.dart';
import 'package:rivala/features/profile/presentation/screens/trophy_cabinet_screen.dart';
import 'package:rivala/features/profile/presentation/screens/profile_screen.dart';
import 'package:rivala/features/profile/presentation/screens/responsible_play_screen.dart';
import 'package:rivala/features/profile/presentation/screens/settings_screen.dart';
import 'package:rivala/features/search/presentation/screens/search_screen.dart';
import 'package:rivala/features/store/presentation/screens/premium_paywall_screen.dart';
import 'package:rivala/features/store/presentation/screens/battle_pass_screen.dart';
import 'package:rivala/features/store/presentation/screens/store_screen.dart';
import 'package:rivala/features/tipsters/presentation/screens/tipster_profile_screen.dart';
import 'package:rivala/features/tipsters/presentation/screens/tipster_dashboard_screen.dart';
import 'package:rivala/features/tipsters/presentation/screens/tipsters_screen.dart';
import 'package:rivala/features/tipsters/presentation/screens/totw_vote_screen.dart';
import 'package:rivala/features/wallet/presentation/screens/wallet_screen.dart';
import 'package:rivala/shared/widgets/arena_bottom_nav.dart';
import 'package:rivala/shared/widgets/arena_ticker.dart';
import 'package:rivala/shared/widgets/dynamic_island.dart';
import 'package:rivala/shared/widgets/eula_reacceptance_listener.dart';
import 'package:rivala/shared/widgets/floating_reward_overlay.dart';
import 'package:rivala/shared/widgets/in_app_banner.dart';
import 'package:rivala/shared/widgets/offline_banner.dart';
import 'package:rivala/shared/widgets/session_cap_listener.dart';
import 'package:rivala/features/home/data/matches_repository.dart'
    show watchLiveMatchesProvider;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  final prefs = ref.watch(sharedPreferencesProvider);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: _SupabaseAuthListenable(supabase),
    redirect: (context, state) async {
      final session = supabase.auth.currentSession;
      final loggingIn = state.matchedLocation.startsWith('/login');
      final onboarding = state.matchedLocation.startsWith('/onboarding');
      final splashing = state.matchedLocation == '/splash';
      final onAgeGate = state.matchedLocation == '/age-gate';

      // S112 — local viewing mode: skip the age gate so the backend-less
      // web build can reach every screen for visual verification.
      // D8.008 - Age gate before everything else. Self-attestation is
      // device-local (SharedPreferences) so we read it synchronously
      // without an async call. Once cleared, never asked again on this
      // device unless app data is wiped.
      final ageConfirmed = kLocalView || (prefs.getBool('age_confirmed') ?? false);
      if (!ageConfirmed && !onAgeGate && !splashing) {
        return '/age-gate';
      }
      if (ageConfirmed && onAgeGate) {
        return '/';
      }

      if (splashing) return null; // Let the splash finish

      // 1. Not logged in -> Allow bypass for local dev
      if (session == null) {
        return null;
      }

      // 2. Logged in -> check onboarding (presence of username)
      // Note: We might want to cache this check or use a provider
      final response = await supabase
          .from('profiles')
          .select('username')
          .eq('id', session.user.id)
          .maybeSingle();

      final hasCompletedOnboarding =
          response != null && (response['username'] as String?) != null;

      if (!hasCompletedOnboarding) {
        if (onboarding) return null;
        return '/onboarding';
      }

      // 3. Already logged in and onboarded -> don't go to login or onboarding
      if (loggingIn || onboarding) {
        return '/';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const ArenaSplashScreen(),
      ),
      GoRoute(
        path: '/age-gate',
        builder: (context, state) => const AgeGateScreen(),
      ),
      GoRoute(
        path: '/paywall',
        builder: (context, state) => const PremiumPaywallScreen(),
      ),
      GoRoute(
        path: '/battle-pass',
        builder: (context, state) => const BattlePassScreen(),
      ),
      GoRoute(
        path: '/hall-of-fame',
        builder: (context, state) => const HallOfFameScreen(),
      ),
      GoRoute(
        path: '/tournament-hub',
        builder: (context, state) => const TournamentHubScreen(),
      ),
      GoRoute(
        path: '/global-activity',
        builder: (context, state) => const GlobalActivityScreen(),
      ),
      GoRoute(
        path: '/totw',
        builder: (context, state) => const TotwVoteScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/notifications/settings',
        builder: (context, state) => const NotificationSettingsScreen(),
      ),
      GoRoute(
        // S120 P0-1 — compatibilité des anciens liens `/explore*`.
        //
        // Onze sites poussaient vers `/explore` avant que les Experts ne
        // passent sous Pronos, dont `notification_service.dart:170` qui
        // STOCKE la route en attente : un chemin peut donc survivre à un
        // redémarrage. Réécrire les onze appelants aurait laissé une chance
        // d'en oublier un et de créer une impasse silencieuse. Une
        // redirection est sans régression par construction, et couvre aussi
        // les liens déjà partis dans des notifications push.
        path: '/explore',
        redirect: (context, state) {
          final rest = state.uri.path.substring('/explore'.length);
          return '/pronos/experts$rest';
        },
      ),
      GoRoute(
        path: '/explore/tipster/:id',
        redirect: (context, state) =>
            '/pronos/experts/tipster/${state.pathParameters['id']}',
      ),
      GoRoute(
        path: '/explore/dashboard',
        redirect: (context, state) => '/pronos/experts/dashboard',
      ),
      GoRoute(
        path: '/search',
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminDashboardScreen(),
      ),
      // ══ S120 P0-3 — SURFACE DE TRADING GELÉE ═══════════════════════════
      //
      // Les trois écrans de `features/marketplace/` affichaient des cotes
      // brutes, un prix dérivé, une courbe et des positions avec prix
      // d'achat moyen — et étaient atteignables en UN TAP depuis un message
      // de chat. Cela contredit LAW-13 (« gains en coins, jamais de cotes »)
      // et fragilise la défense Apple 5.3.4, dont tout l'argument est
      // « monnaie virtuelle, aucun cashout, compétence ». Le prototype v4
      // n'a d'ailleurs aucun écran marketplace : c'est du legacy jamais
      // redesigné.
      //
      // Le CODE DART EST CONSERVÉ (migration 0164, flag `trading_enabled`).
      // Un gel se lève en rétablissant ces routes ; une suppression ne se
      // défait pas. Réouverture éventuelle = vocabulaire conforme
      // (« duel de pronos », gains en coins, zéro cote affichée).
      //
      // Toute route `/marketplace/*` renvoie désormais à l'accueil plutôt
      // que sur un 404 : d'anciens liens peuvent traîner dans des messages
      // de chat déjà envoyés.
      GoRoute(
        path: '/marketplace/match',
        redirect: (context, state) => '/',
      ),
      GoRoute(
        path: '/marketplace/match/history',
        redirect: (context, state) => '/',
      ),
      GoRoute(
        path: '/marketplace/match/:id',
        redirect: (context, state) => '/',
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
        routes: [
          GoRoute(
            path: 'otp',
            builder: (context, state) {
              final email = state.extra as String? ?? '';
              return OtpVerifyScreen(email: email);
            },
          ),
        ],
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingLanguageScreen(),
        routes: [
          GoRoute(
            path: 'country',
            builder: (context, state) => const OnboardingCountryScreen(),
          ),
          GoRoute(
            path: 'club',
            builder: (context, state) => const OnboardingClubScreen(),
          ),
          GoRoute(
            path: 'username',
            builder: (context, state) => const OnboardingUsernameScreen(),
          ),
          GoRoute(
            path: 'tutorial',
            builder: (context, state) => const TutorialPickScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/leaderboard',
        builder: (context, state) => const LeaderboardScreen(),
      ),
      // ShellRoute for Bottom Navigation
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainAppShell(navigationShell: navigationShell);
        },
        branches: [
          // 0: HOME
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'match/:id',
                    builder: (context, state) {
                      final id = state.pathParameters['id']!;
                      return MatchDetailScreen(matchId: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          // 1: EXPLORE (Tipsters / Predictions)
          // S120 P0-1 — l'onglet 1 rend enfin ce que son libellé annonce.
          //
          // AVANT : libellé « Picks » (arena_bottom_nav.dart), destination
          // `/explore` → `TipstersScreen`. L'onglet mentait, et AUCUN écran
          // de pronostics n'existait dans l'app — la boucle centrale du
          // produit n'avait pas de destination. La décision S116 (barre
          // plate `Accueil · Pronos · Jeux · Social · Profil`, Experts
          // déplacés SOUS Pronos) avait été appliquée à la barre en S119 et
          // jamais au routage.
          //
          // Les Experts descendent donc sous `/pronos/experts`, et
          // `/explore*` est CONSERVÉ en redirection : les deep links, les
          // notifications push et les `context.push('/explore/tipster/:id')`
          // déjà semés dans le code continuent de fonctionner.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/pronos',
                builder: (context, state) => const PronosScreen(),
                routes: [
                  GoRoute(
                    path: 'experts',
                    builder: (context, state) => const TipstersScreen(),
                    routes: [
                      GoRoute(
                        path: 'tipster/:id',
                        builder: (context, state) {
                          final id = state.pathParameters['id']!;
                          return TipsterProfileScreen(userId: id);
                        },
                      ),
                      GoRoute(
                        path: 'dashboard',
                        builder: (context, state) =>
                            const TipsterDashboardScreen(),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          // 2: MISSIONS
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/missions',
                builder: (context, state) => const MissionsScreen(),
                routes: [
                  GoRoute(
                    path: 'quiz/:id',
                    redirect: (context, state) =>
                        state.extra is Map<String, dynamic>
                            ? null
                            : '/missions',
                    builder: (context, state) {
                      final quiz = state.extra as Map<String, dynamic>;
                      return QuizPlayScreen(quiz: quiz);
                    },
                  ),
                  GoRoute(
                    path: 'shootout',
                    builder: (context, state) => const ShootoutScreen(),
                  ),
                  GoRoute(
                    path: 'wheel',
                    builder: (context, state) => const RivalWheelScreen(),
                  ),
                  GoRoute(
                    path: 'scratch',
                    builder: (context, state) => const ScratchCardScreen(),
                  ),
                ],
              ),
            ],
          ),
          // 3: CHAT
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/chat',
                builder: (context, state) => const RoomsScreen(),
                routes: [
                  GoRoute(
                    path: 'room/:id',
                    builder: (context, state) {
                      final id = state.pathParameters['id']!;
                      final room = state.extra as ChatRoom?;
                      return ChatRoomScreen(roomId: id, room: room);
                    },
                    routes: [
                      GoRoute(
                        path: 'voice',
                        builder: (context, state) {
                          final id = state.pathParameters['id']!;
                          return VoiceRoomScreen(roomId: id);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          // 4: PROFILE
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'user/:id',
                    builder: (context, state) {
                      final id = state.pathParameters['id']!;
                      return ProfileScreen(userId: id);
                    },
                  ),
                  GoRoute(
                    path: 'settings',
                    builder: (context, state) => const SettingsScreen(),
                  ),
                  GoRoute(
                    path: 'responsible-play',
                    builder: (context, state) => const ResponsiblePlayScreen(),
                  ),
                  GoRoute(
                    path: 'badges',
                    builder: (context, state) => const BadgesScreen(),
                  ),
                  GoRoute(
                    path: 'store',
                    builder: (context, state) => const StoreScreen(),
                  ),
                  GoRoute(
                    path: 'picks',
                    builder: (context, state) =>
                        const PredictionHistoryScreen(),
                  ),
                  // v18.2.0 — Match Log (mining ledger UI, foot-themed)
                  GoRoute(
                    path: 'match-log',
                    builder: (context, state) => const MatchLogScreen(),
                  ),
                  // v18.2.7 — Trophy Cabinet (14 hero badges grid)
                  GoRoute(
                    path: 'trophies',
                    builder: (context, state) => const TrophyCabinetScreen(),
                  ),
                  GoRoute(
                    path: 'inventory',
                    builder: (context, state) => const InventoryScreen(),
                  ),
                  GoRoute(
                    path: 'divisions',
                    builder: (context, state) {
                      final div = state.extra as String? ?? 'rookie';
                      return DivisionsScreen(currentDivision: div);
                    },
                  ),
                  GoRoute(
                    path: 'avatar-shop',
                    builder: (context, state) => const AvatarShopScreen(),
                  ),
                  GoRoute(
                    path: 'cosmetics',
                    builder: (context, state) => const CosmeticLadderScreen(),
                  ),
                  GoRoute(
                    path: 'wallet',
                    builder: (context, state) => const WalletScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

/// Simple listenable to refresh GoRouter when Supabase auth state changes.
class _SupabaseAuthListenable extends ChangeNotifier {
  _SupabaseAuthListenable(SupabaseClient client) {
    client.auth.onAuthStateChange.listen((data) {
      notifyListeners();
    });
  }
}

class MainAppShell extends ConsumerStatefulWidget {
  const MainAppShell({required this.navigationShell, super.key});
  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<MainAppShell> createState() => _MainAppShellState();
}

class _MainAppShellState extends ConsumerState<MainAppShell> {
  StreamSubscription<dynamic>? _foregroundSub;

  // v16 MG-031 to MG-040 / PRC-012 — Tab-change interstitial cap state.
  int _tabSwitchCount = 0;
  DateTime? _lastInterstitialAt;
  DateTime? _lastTabTapAt;
  static const int _interstitialEveryNSwitches = 5;
  static const Duration _interstitialMinGap = Duration(minutes: 3);
  static const Duration _rapidNavWindow = Duration(seconds: 2);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkDailyBonus();
      _initializeNotifications();
      _initializeIap();
    });
  }

  Future<void> _initializeNotifications() async {
    // Runs once per shell mount (post-auth, post-onboarding). Idempotent — all
    // subscriptions in NotificationService are guarded by ??=, and
    // requestPermission() is safe to call repeatedly. On Android 13+ this
    // surfaces the POST_NOTIFICATIONS system prompt; iOS uses APNS.
    try {
      final service = ref.read(notificationServiceProvider);
      await service.initialize();

      // S75.4: Consume pending route from cold-launch notification tap.
      final pendingRoute = service.consumePendingRoute();
      if (pendingRoute != null && mounted) {
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) GoRouter.of(context).push(pendingRoute);
        });
      }

      // S75.1: Listen to foreground messages and show InAppBanner
      _foregroundSub = service.foregroundMessages.listen((message) {
        if (!mounted) return;
        final title = message.notification?.title ??
            message.data['title'] as String? ??
            '';
        final body =
            message.notification?.body ?? message.data['body'] as String? ?? '';
        final type = message.data['type'] as String?;
        final matchId = message.data['match_id'] as String?;

        if (title.isEmpty) return;

        InAppBanner.show(
          context,
          title: title,
          body: body.isNotEmpty ? body : null,
          type: _bannerTypeFromNotif(type),
          onTap: () {
            if (matchId != null) {
              GoRouter.of(context).push('/match/$matchId');
            } else {
              GoRouter.of(context).push('/notifications');
            }
          },
        );
      });
    } on Exception catch (e) {
      debugPrint('NotificationService init skipped: $e');
    }
  }

  BannerType _bannerTypeFromNotif(String? type) {
    return switch (type) {
      'match_goal' || 'match_event' => BannerType.matchEvent,
      'pick_settled' || 'pick_won' => BannerType.success,
      'follow' || 'social' || 'chat' => BannerType.social,
      'marketing' || 'promo' => BannerType.warning,
      _ => BannerType.info,
    };
  }

  Future<void> _initializeIap() async {
    // Subscribes IapService to InAppPurchase.purchaseStream so any pending or
    // restored transaction (including a payment that completed while the app
    // was killed) triggers verify-receipt → ledger credit on next launch.
    // Idempotent: guarded by `_initialized` inside IapService.
    try {
      await ref.read(iapServiceProvider).initialize();
    } on Exception catch (e) {
      debugPrint('IapService init skipped: $e');
    }
  }

  Future<void> _checkDailyBonus() async {
    final supabase = ref.read(supabaseClientProvider);
    final user = supabase.auth.currentUser;
    if (user == null) return;

    final economyRepo = ref.read(economyRepositoryProvider);

    // 0174 — l'échelle d'accueil, AVANT l'écran de bienvenue : c'est elle qui
    // fournit le montant à célébrer. Idempotente côté serveur, donc appelée à
    // chaque démarrage sans risque de double crédit.
    final ladder = await economyRepo.claimOnboardingSteps();
    final ladderGranted = (ladder['granted_now'] as num?)?.toInt() ?? 0;

    // S76.1: Check if this is the user's first session (welcome overlay)
    final prefs = await SharedPreferences.getInstance();
    final hasSeenWelcome =
        prefs.getBool('has_seen_welcome_${user.id}') ?? false;

    if (!hasSeenWelcome && mounted) {
      await prefs.setBool('has_seen_welcome_${user.id}', true);
      // Fetch username for personalized welcome
      final profile = await supabase
          .from('profiles')
          .select('username, display_name')
          .eq('id', user.id)
          .maybeSingle();
      final username = profile?['display_name'] as String? ??
          profile?['username'] as String? ??
          'Champion';

      if (mounted) {
        await WelcomeCelebrationOverlay.show(
          context,
          username: username,
          // S114 (D6) — était un 50 codé en dur qui célébrait un bonus que le
          // serveur n'accordait pas (les 500 étaient frappés côté client et
          // ont disparu). On avait mis 0 : « le lie disparaît, l'accueil
          // reste », en notant qu'il faudrait passer le montant réellement
          // crédité le jour où l'échelle à signaux vérifiables arriverait.
          //
          // v18.3.68 — elle est arrivée (`0174`). Ce nombre vient désormais du
          // SERVEUR, pas d'une constante : c'est la somme des paliers que le
          // compte vient réellement de franchir. Un compte neuf qui n'a rien
          // complété voit 0, et c'est honnête.
          coinsAwarded: ladderGranted,
        );
      }
    }

    // Un palier peut tomber n'importe quand — la première victoire au jour 5,
    // la série de trois jours au jour 3. L'écran de bienvenue ne passe qu'une
    // fois, donc hors de lui, le gain se montre comme n'importe quelle
    // récompense. Sans ça, des coins apparaîtraient sans explication.
    if (mounted && hasSeenWelcome && ladderGranted > 0) {
      unawaited(ref.read(soundServiceProvider).playSuccess());
      FloatingRewardOverlay.show(
        context,
        amount: ladderGranted,
        type: RewardType.coins,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('onboarding.ladder_step_toast'.tr()),
        ),
      );
    }

    final result = await economyRepo.claimDailyBonus(user.id);

    if (mounted && result['success'] == true) {
      // Sound & Visual Rewards UHD (P62-D)
      unawaited(ref.read(soundServiceProvider).playSuccess());

      FloatingRewardOverlay.show(
        context,
        amount: (result['amount'] as num).toInt(),
        type: RewardType.coins,
      );

      // v18.3.38 B15 — a streak shield burned to save the streak (grace-day):
      // make the save VISIBLE so the shield purchase/derby reward feels real.
      if (result['shield_used'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('streak.shield_used_toast'.tr()),
          ),
        );
      }

      // ▶ ad → 2x daily bonus (B11): offer right after the auto-claim.
      _offerDailyDouble(user.id);
    }
  }

  /// v18.3.25 B11 — after the daily auto-claim, offer to double it via a
  /// rewarded ad. Premium/ad-free users are never shown ads.
  void _offerDailyDouble(String userId) {
    if (!mounted || ref.read(isAdFreeProvider)) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 6),
        content: Text('ads.daily_double_prompt'.tr()),
        action: SnackBarAction(
          label: 'ads.daily_double_cta'.tr(),
          textColor: AppColors.accent,
          onPressed: () => unawaited(_watchAndDoubleDaily(userId)),
        ),
      ),
    );
  }

  Future<void> _watchAndDoubleDaily(String userId) async {
    final ad = await ref.read(adsServiceProvider).loadRewarded();
    if (ad == null || !mounted) return;

    final completer = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback<RewardedAd>(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (!completer.isCompleted) completer.complete();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        if (!completer.isCompleted) completer.complete();
      },
    );

    var earned = false;
    unawaited(ad.show(onUserEarnedReward: (_, __) => earned = true));
    await completer.future;
    if (!earned || !mounted) return;

    final result = await ref
        .read(economyRepositoryProvider)
        .doubleDailyBonusWithAd(userId);
    if (!mounted || result['success'] != true) return;

    unawaited(ref.read(soundServiceProvider).playSuccess());
    FloatingRewardOverlay.show(
      context,
      amount: (result['amount'] as num).toInt(),
      type: RewardType.coins,
    );
  }

  @override
  void dispose() {
    unawaited(_foregroundSub?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final liveAsync = ref.watch(watchLiveMatchesProvider);
    final liveMatches = liveAsync.valueOrNull ?? [];
    final diState = liveMatches.isNotEmpty
        ? DynamicIslandState.live
        : DynamicIslandState.idle;
    final diData = liveMatches.isNotEmpty
        ? DynamicIslandData(
            homeTeam: context.getLocalizedHomeTeamName(liveMatches.first),
            awayTeam: context.getLocalizedAwayTeamName(liveMatches.first),
            homeScore: liveMatches.first.homeScore,
            awayScore: liveMatches.first.awayScore,
            minute: liveMatches.first.minute,
          )
        : null;

    return EulaReacceptanceListener(
      child: SessionCapListener(
        child: Scaffold(
          extendBody: true,
          body: Stack(
            children: [
              widget.navigationShell,
              // S75.v11: Dynamic Island wired into shell.
              // v18.0.4 — Hidden on Web. The island is an iOS-notch metaphor
              // that only makes sense in mobile portrait above the status
              // bar. On Chrome desktop it floats over the AppBar of every
              // shell route and crashes the heading. Re-enable for mobile.
              if (!kIsWeb)
                SafeArea(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: DynamicIsland(state: diState, data: diData),
                    ),
                  ),
                ),
              // D5.030: persistent offline banner above content. Slim,
              // animated AnimatedSize collapses to 0 when online.
              const Align(
                alignment: Alignment.topCenter,
                child: OfflineBanner(),
              ),
              // S119 — la nav QUITTE `bottomNavigationBar` pour venir flotter
              // au-dessus du contenu.
              //
              // Dans `bottomNavigationBar`, le Scaffold réserve une bande
              // pleine largeur : la « pilule » restait donc collée au bord et
              // ne pouvait pas flotter, quelle que soit sa décoration. Le
              // prototype v4 la veut détachée (SPECS §10 : « pilule flottante,
              // 12px des bords, radius 28 »), avec le contenu qui défile
              // DERRIÈRE — d'où `extendBody: true` (déjà posé) + ce
              // positionnement en pied de Stack.
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    // v18.0.4 — ticker sur l'accueil seulement : ailleurs il
                    // chevauchait la chrome de page et ajoutait du bruit.
                    if (widget.navigationShell.currentIndex == 0)
                      const ArenaTickerWidget(),
                    ArenaBottomNav(
                      currentIndex: widget.navigationShell.currentIndex,
                      onTap: _onTabSelected,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// v16 MG-031..MG-040 / PRC-012 — Tab-change interstitial gate.
  ///
  /// Shows a RewardedInterstitial every Nth tab switch with multiple guards:
  ///   - Premium users skip entirely (filtered at AdsService level).
  ///   - Rapid taps (<2s apart) are treated as intentional navigation, no ad.
  ///   - Min 3-minute gap between consecutive interstitials.
  ///   - Same-tab taps don't count toward the cap.
  ///
  /// The ad is fire-and-forget after the navigation. Failure is silent.
  void _onTabSelected(int index) {
    final now = DateTime.now();
    final isSameTab = widget.navigationShell.currentIndex == index;
    final isRapid = _lastTabTapAt != null &&
        now.difference(_lastTabTapAt!).abs() < _rapidNavWindow;
    _lastTabTapAt = now;

    // Always navigate first; ad is opportunistic.
    widget.navigationShell.goBranch(index);

    if (isSameTab || isRapid) return;
    final isPremium = ref.read(isAdFreeProvider);
    if (isPremium) return;

    _tabSwitchCount += 1;
    if (_tabSwitchCount < _interstitialEveryNSwitches) return;
    if (_lastInterstitialAt != null &&
        now.difference(_lastInterstitialAt!) < _interstitialMinGap) {
      return;
    }
    _tabSwitchCount = 0;
    _lastInterstitialAt = now;
    unawaited(_showTabInterstitial());
  }

  Future<void> _showTabInterstitial() async {
    final ads = ref.read(adsServiceProvider);
    final ad = await ads.loadRewardedInterstitial();
    if (ad == null || !mounted) return;
    final completer = Completer<void>();
    ad.fullScreenContentCallback =
        FullScreenContentCallback<RewardedInterstitialAd>(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (!completer.isCompleted) completer.complete();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        if (!completer.isCompleted) completer.complete();
      },
    );
    ad.show(onUserEarnedReward: (_, reward) {});
    await completer.future;
  }
}
