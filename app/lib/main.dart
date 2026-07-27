import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rivala/core/config/local_view.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/router/app_router.dart';
import 'package:rivala/core/services/ads_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/theme/app_theme.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Supabase config.
// Use --dart-define=SUPABASE_URL=... and SUPABASE_ANON_KEY=... outside local dev.
const _configuredSupabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _configuredSupabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
const _localSupabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0';

// D5.025 - Sentry config. Configure via dart-define on release builds.
// Empty SENTRY_DSN disables Sentry entirely (preferred for local dev to
// avoid noise + spurious breadcrumb captures during hot reload).
const _sentryDsn = String.fromEnvironment('SENTRY_DSN');
const _sentryEnv = String.fromEnvironment(
  'SENTRY_ENV',
  defaultValue: 'development',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  // S77.1: Image cache LRU 100MB
  PaintingBinding.instance.imageCache.maximumSizeBytes = 100 * 1024 * 1024;

  _assertRuntimeConfig();
  await _initializeFirebase();

  debugPrint('🚀 Initializing Supabase with URL: $_supabaseUrl');

  // S77.3: Timeout guard — if Supabase takes >5s, continue anyway
  try {
    await Supabase.initialize(
      url: _supabaseUrl,
      anonKey: _supabaseAnonKey,
    ).timeout(const Duration(seconds: 5));
  } on Exception catch (e) {
    debugPrint('⚠️ Supabase init issue: $e — app will retry on first request');
  }

  // v16 ADX-003 / PRC-010 — AdMob SDK bootstrap. Runs after Firebase + Supabase
  // so ad init never blocks first paint. ATT prompt (ADX-005) is requested
  // from the app shell once after onboarding, NOT here.
  unawaited(AdsService.instance.bootstrap());

  final prefs = await SharedPreferences.getInstance();

  Future<void> runRivala() async {
    runApp(
      EasyLocalization(
        supportedLocales: const [
          Locale('en'),
          Locale('fr'),
          Locale('ar'),
        ],
        path: 'assets/translations',
        startLocale: const Locale('en'),
        fallbackLocale: const Locale('en'),
        useOnlyLangCode: true,
        child: ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const RivalaApp(),
        ),
      ),
    );
  }

  // D5.025 - Sentry init guarded by DSN. tracesSampleRate at 0.2
  // (~20% of transactions captured) keeps overhead minimal while still
  // giving us a representative perf sample.
  if (_sentryDsn.isNotEmpty && kReleaseMode) {
    await SentryFlutter.init(
      (options) {
        options
          ..dsn = _sentryDsn
          ..environment = _sentryEnv
          ..tracesSampleRate = 0.2
          ..attachScreenshot = false
          ..sendDefaultPii = false;
      },
      appRunner: runRivala,
    );
  } else {
    await runRivala();
  }
}

String get _supabaseUrl {
  if (_configuredSupabaseUrl.isNotEmpty) return _configuredSupabaseUrl;
  // Local dev: 127.0.0.1 for Web (Docker/Windows), 10.0.2.2 for Android emulator.
  return kIsWeb ? 'http://127.0.0.1:54321' : 'http://10.0.2.2:54321';
}

String get _supabaseAnonKey {
  if (_configuredSupabaseAnonKey.isNotEmpty) return _configuredSupabaseAnonKey;
  return _localSupabaseAnonKey;
}

void _assertRuntimeConfig() {
  if (!kReleaseMode) return;

  if (_configuredSupabaseUrl.isEmpty || _configuredSupabaseAnonKey.isEmpty) {
    throw StateError(
      'Release builds require SUPABASE_URL and SUPABASE_ANON_KEY dart-defines.',
    );
  }
}

Future<void> _initializeFirebase() async {
  if (kIsWeb) {
    debugPrint('Firebase skipped on Web (no options)');
    return;
  }
  try {
    await Firebase.initializeApp();
  } on Exception catch (e) {
    debugPrint('Firebase init skipped: $e');
  }
}

class RivalaApp extends ConsumerWidget {
  const RivalaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    // S119 — synchronise `intl` sur la locale d'EasyLocalization.
    // `Intl.defaultLocale` n'était assigné NULLE PART, donc
    // `Intl.getCurrentLocale()` retombait sur la locale SYSTÈME. Résultat
    // constaté à l'écran : un solde affiché « 8,77 k » (format français) sur
    // une interface anglaise. Le bug touchait les 8 appels de
    // `NumberFormatRivala` (compact / milliers / monnaie) et les dates —
    // invisible en test unitaire, flagrant dès qu'on regarde l'app.
    Intl.defaultLocale = context.locale.toLanguageTag();

    return MaterialApp.router(
      title: 'Rivala',
      theme: AppTheme.darkTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark, // v15 D1.023 — Rivala is dark-first only
      debugShowCheckedModeBanner: false,
      // v15 PP-024 — iOS-style BouncingScrollPhysics on all platforms.
      scrollBehavior: const _RivalaScrollBehavior(),
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      routerConfig: router,
      builder: (context, child) {
        ErrorWidget.builder = (details) => _ArenaErrorWidget(details: details);
        // v15 D1.008 — Clamp text scaling to prevent layouts breaking on
        // accessibility large text. iOS allows up to 1.5x by default;
        // 1.3x is our tested sweet spot.
        final mq = MediaQuery.of(context);
        final clampedScaler = mq.textScaler.clamp(
          minScaleFactor: 1.0,
          maxScaleFactor: 1.3,
        );
        // v15 PP-013 — Lock status bar / nav bar to dark-theme chrome
        // so iOS doesn't flicker between light/dark on navigation and
        // Android stays consistent across screens.
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light, // Android
            statusBarBrightness: Brightness.dark, // iOS
            systemNavigationBarColor: Colors.black,
            systemNavigationBarIconBrightness: Brightness.light,
            systemNavigationBarDividerColor: Colors.transparent,
          ),
          child: MediaQuery(
            data: mq.copyWith(textScaler: clampedScaler),
            child: child!,
          ),
        );
      },
    );
  }
}

class _ArenaErrorWidget extends StatelessWidget {
  const _ArenaErrorWidget({required this.details});
  final FlutterErrorDetails details;

  @override
  Widget build(BuildContext context) {
    // S119 — dégrader discrètement quand l'erreur est LOCALE.
    //
    // `ErrorWidget.builder` s'applique à n'importe quel widget qui lève, y
    // compris une vignette de 160×100. Rendre un `Scaffold` noir plein écran
    // avec un ⚠️ de 64 px dans une carte de rail donnait exactement ce que le
    // founder a vu : un gros triangle teal planté au milieu de l'accueil,
    // pour une seule image d'avatar en 404. Sous ~220 px de large, on rend un
    // placeholder muet ; le plein écran reste réservé aux vraies pannes.
    // `findRenderObject()` renvoie null pendant le build : on ne peut pas
    // interroger les contraintes ici. `LayoutBuilder` les donne, lui.
    return LayoutBuilder(
      builder: (context, c) {
        final inline = c.maxWidth < 260 || c.maxHeight < 200;
        if (inline) {
          // Une vignette qui échoue ne doit pas défigurer l'écran entier :
          // on rend une plaque muette, et l'incident reste lisible en debug.
          return ColoredBox(
            color: Colors.white.withValues(alpha: 0.04),
            // `kLocalView` = le build de diagnostic local du founder, jamais
            // la prod : c'est le seul endroit où afficher la cause est utile
            // plutôt que dangereux.
            child: (kDebugMode || kLocalView)
                ? Padding(
                    padding: const EdgeInsets.all(4),
                    child: Text(
                      details.exceptionAsString(),
                      maxLines: 6,
                      style: const TextStyle(
                          color: Color(0xFFD93636), fontSize: 7, height: 1.2),
                    ),
                  )
                : null,
          );
        }
        return _full(context);
      },
    );
  }

  Widget _full(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: AppColors.primary,
                size: 64,
              ),
              const SizedBox(height: 24),
              const Text(
                'SYSTEM CRITICAL ERROR',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'The Arena encountered an unexpected issue. Our engineers are on it.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.black,
                ),
                child: const Text(
                  'BACK TO ARENA',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// v15 PP-024 — Global scroll behavior override.
///
/// Forces [BouncingScrollPhysics] on all platforms so lists feel
/// premium (iOS-style overscroll bounce) instead of Android's default
/// clamping glow. This matches Apple Sports / Phantom Wallet UX.
class _RivalaScrollBehavior extends ScrollBehavior {
  const _RivalaScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics();
  }
}
