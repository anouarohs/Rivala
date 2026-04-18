import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_colors.dart';
import 'core/providers/supabase_provider.dart';
import 'core/utils/localization_ext.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/onboarding/presentation/screens/onboarding_language_screen.dart';
import 'features/home/presentation/screens/home_screen.dart';
import 'features/chat/presentation/screens/rooms_screen.dart';
import 'features/tipsters/presentation/screens/tipsters_screen.dart';
import 'features/leaderboard/presentation/screens/leaderboard_screen.dart';
import 'features/profile/presentation/screens/profile_screen.dart';

// ─── Supabase config ────────────────────────────────────────────────────────
// Loaded from --dart-define or env. Set these in your IDE run config:
//   --dart-define=SUPABASE_URL=https://xxx.supabase.co
//   --dart-define=SUPABASE_ANON_KEY=eyJ...
const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

// ─── Entry point ─────────────────────────────────────────────────────────────

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  // Initialize Firebase (optional config files required)
  try {
    await Firebase.initializeApp();
  } catch (e) {
    print('Firebase initialization failed (likely missing config files): $e');
  }

  await Supabase.initialize(
    url: _supabaseUrl,
    anonKey: _supabaseAnonKey,
    // Persist session across restarts
    authOptions: const FlutterAuthClientOptions(
      authFlowType: AuthFlowType.pkce,
    ),
  );

  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('fr'),
        Locale('ar'),
        Locale('en'),
      ],
      path: 'assets/translations',
      fallbackLocale: const Locale('fr'), // FR is the primary market focus
      useOnlyLangCode: true,
      child: const ProviderScope(
        child: RivalaApp(),
      ),
    ),
  );
}

// ─── Root app ─────────────────────────────────────────────────────────────────

class RivalaApp extends StatelessWidget {
  const RivalaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rivala',
      theme: AppTheme.darkTheme,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      home: const _AuthGate(),
    );
  }
}

// ─── Auth gate ────────────────────────────────────────────────────────────────
// Listens to Supabase auth state and routes accordingly.

class _AuthGate extends ConsumerWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAsync = ref.watch(authStateProvider);

    return authAsync.when(
      loading: () => const _SplashScreen(),
      error: (_, __) => const LoginScreen(),
      data: (authState) {
        final session = authState.session;

        // Not authenticated → login
        if (session == null) {
          return const LoginScreen();
        }

        // Authenticated → check onboarding
        return _OnboardingGate(userId: session.user.id);
      },
    );
  }
}

// ─── Onboarding gate ──────────────────────────────────────────────────────────

class _OnboardingGate extends ConsumerWidget {
  const _OnboardingGate({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboardingAsync = ref.watch(_onboardingCheckProvider(userId));

    return onboardingAsync.when(
      loading: () => const _SplashScreen(),
      error: (_, __) => const OnboardingLanguageScreen(),
      data: (hasCompleted) {
        if (!hasCompleted) {
          return const OnboardingLanguageScreen();
        }
        // ✅ Fully onboarded → main app shell
        return const _MainAppShell();
      },
    );
  }
}

// Provider that checks onboarding completion
final _onboardingCheckProvider =
    FutureProvider.family<bool, String>((ref, userId) async {
  final client = ref.watch(supabaseClientProvider);
  final response = await client
      .from('profiles')
      .select('username')
      .eq('id', userId)
      .maybeSingle();

  if (response == null) return false;
  final username = response['username'] as String?;
  return username != null && username.isNotEmpty;
});

// ─── Splash screen ────────────────────────────────────────────────────────────

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050E12),
      body: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'RIVALA',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 36,
                fontWeight: FontWeight.w900,
                letterSpacing: 6,
                color: Color(0xFF14E7B8),
              ),
            ),
            SizedBox(height: 24),
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFF14E7B8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Main app shell — 5-tab bottom navigation ────────────────────────────────

class _MainAppShell extends ConsumerStatefulWidget {
  const _MainAppShell({super.key});

  @override
  ConsumerState<_MainAppShell> createState() => _MainAppShellState();
}

class _MainAppShellState extends ConsumerState<_MainAppShell> {
  @override
  void initState() {
    super.initState();
    // Initialize push notifications
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(notificationServiceProvider).initialize();
    });
  }

  int _currentIndex = 0;

  // Screens indexed by tab. Lazy — only the selected tab builds.
  // Tab order: Accueil (0) | Salons (1) | Pronos (2) | Classement (3) | Profil (4)
  static const List<Widget> _screens = [
    HomeScreen(),
    RoomsScreen(),
    TipstersScreen(),
    LeaderboardScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: _RivalaBottomNav(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}

// ─── Bottom navigation bar ────────────────────────────────────────────────────

class _RivalaBottomNav extends StatelessWidget {
  const _RivalaBottomNav({
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface2,
        border: Border(
          top: BorderSide(
            color: AppColors.surfaceHover,
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              _NavItem(
                icon: Icons.home_outlined,
                activeIcon: Icons.home,
                label: 'nav.home'.tr(),
                isActive: currentIndex == 0,
                onTap: () => onTap(0),
              ),
              _NavItem(
                icon: Icons.chat_bubble_outline,
                activeIcon: Icons.chat_bubble,
                label: 'nav.chat'.tr(),
                isActive: currentIndex == 1,
                onTap: () => onTap(1),
              ),
              _NavItem(
                icon: Icons.emoji_events_outlined,
                activeIcon: Icons.emoji_events,
                label: 'nav.predict'.tr(),
                isActive: currentIndex == 2,
                onTap: () => onTap(2),
              ),
              _NavItem(
                icon: Icons.bar_chart_outlined,
                activeIcon: Icons.bar_chart,
                label: 'nav.leaderboard'.tr(),
                isActive: currentIndex == 3,
                onTap: () => onTap(3),
              ),
              _NavItem(
                icon: Icons.person_outline,
                activeIcon: Icons.person,
                label: 'nav.profile'.tr(),
                isActive: currentIndex == 4,
                onTap: () => onTap(4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isActive ? activeIcon : icon,
              color:
                  isActive ? AppColors.primary : AppColors.mutedForeground,
              size: 22,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color:
                    isActive ? AppColors.primary : AppColors.mutedForeground,
                fontSize: 10,
                fontWeight:
                    isActive ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Placeholder for unbuilt tabs ─────────────────────────────────────────────

class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.mutedForeground, size: 48),
            const SizedBox(height: 16),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.mutedForeground,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'À venir',
              style: TextStyle(
                color: AppColors.mutedForeground,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
