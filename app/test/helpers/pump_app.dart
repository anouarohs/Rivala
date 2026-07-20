import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/core/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// D6.018 - Test harness for widget tests.
///
/// Wraps the screen under test with the bare-minimum providers needed
/// for `pumpWidget`:
///   - SharedPreferences override (mocked empty by default)
///   - Riverpod ProviderScope with caller-supplied overrides
///   - EasyLocalization with the bundled translations
///   - MaterialApp with the dark theme + GoRouter-free Navigator
///
/// Usage:
/// ```dart
/// testWidgets('age gate renders title', (tester) async {
///   await pumpApp(tester, child: const AgeGateScreen());
///   expect(find.textContaining('18'), findsWidgets);
/// });
/// ```
Future<void> pumpApp(
  WidgetTester tester, {
  required Widget child,
  List<Override> overrides = const [],
  Map<String, Object> mockPrefs = const {},
  Locale locale = const Locale('en'),
}) async {
  SharedPreferences.setMockInitialValues(mockPrefs);
  final prefs = await SharedPreferences.getInstance();

  await EasyLocalization.ensureInitialized();

  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('fr'), Locale('ar')],
      path: 'assets/translations',
      startLocale: locale,
      fallbackLocale: const Locale('en'),
      useOnlyLangCode: true,
      child: ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          ...overrides,
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: child,
          // S116 — the delegate list used to be EMPTY ("strip locale picker
          // noise"), which silently disabled RTL in every widget test:
          // without GlobalWidgetsLocalizations, Flutter falls back to
          // DefaultWidgetsLocalizations, whose textDirection is ALWAYS ltr.
          // Passing `locale: Locale('ar')` therefore rendered Arabic
          // left-to-right, and any "RTL test" would have passed while
          // verifying nothing. Arabic is a target market, not a courtesy
          // translation — this harness has to mirror like production does.
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate, // ← this one gives RTL
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en'),
            Locale('fr'),
            Locale('ar'),
          ],
          locale: locale,
        ),
      ),
    ),
  );

  // EasyLocalization needs an extra frame to inject its delegates.
  await tester.pump();
}
