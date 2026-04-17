import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/theme/app_theme.dart';
import 'core/providers/supabase_provider.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/onboarding/presentation/screens/onboarding_language_screen.dart';

// ─── Supabase config ────────────────────────────────────────────────────────
// Loaded from --dart-define or env. Set these in your IDE run config:
//   --dart-define=SUPABASE_URL=https://xxx.supabase.co
//   --dart-define=SUPABASE_ANON_KEY=eyJ...
const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

// ─── Entry point ─────────────────────────────────────────────────────────────

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: _supabaseUrl,
    anonKey: _supabaseAnonKey,
    // Persist session across restarts
    authOptions: const FlutterAuthClientOptions(
      authFlowType: AuthFlowType.pkce,
    ),
  );

  runApp(
    const ProviderScope(
      child: RivalaApp(),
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

// ─── Main app shell (placeholder for P2) ─────────────────────────────────────

class _MainAppShell extends ConsumerWidget {
  const _MainAppShell();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFF050E12),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'RIVALA',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 40,
                fontWeight: FontWeight.w900,
                letterSpacing: 6,
                color: const Color(0xFF14E7B8),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Le foot, en live, entre rivaux.',
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 8),
            if (user != null)
              Text(
                user.email ?? user.id,
                style: theme.textTheme.bodySmall,
              ),
            const SizedBox(height: 32),
            Text(
              'P1 ✅ — P2: Home + Live Feed (coming next)',
              style: theme.textTheme.bodySmall?.copyWith(
                color: const Color(0xFF8B95A1),
              ),
            ),
            const SizedBox(height: 48),
            TextButton(
              onPressed: () async {
                await Supabase.instance.client.auth.signOut();
              },
              child: const Text(
                'Se déconnecter',
                style: TextStyle(color: Color(0xFF8B95A1)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
