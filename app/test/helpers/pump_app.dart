import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:easy_localization/src/localization.dart';
import 'package:easy_localization/src/translations.dart';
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

  // Les traductions sont chargées ICI, pour TOUS les tests : sans ça `.tr()`
  // rend la clé brute (voir [loadTranslationsForTest]).
  loadTranslationsForTest(locale);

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

/// S120 — charge VRAIMENT les traductions dans le singleton `Localization`.
///
/// ## Le problème, présent depuis toujours
/// `EasyLocalization` lit ses JSON via `rootBundle` de façon asynchrone,
/// pendant que l'horloge du test est simulée : le chargement ne se termine
/// jamais, `.tr()` retourne la CLÉ BRUTE, et personne ne s'en apercevait
/// parce que les goldens de widgets n'affichaient presque pas de texte
/// traduit. La trace était pourtant là : `widget_test.dart` accepte
/// explicitement `'app.tagline_caps'` comme texte à l'écran — c'est le
/// symptôme, pas un cas valide.
///
/// Le premier golden plein cadre du hub Pronos l'a rendu impossible à
/// ignorer : l'écran affichait « nav.picks », « pronos.filter_all »,
/// « pronos.play », et la barre de filtres débordait de 146 px parce que
/// les clés brutes sont trois fois plus longues que les libellés. Un test
/// qui ne rend pas ce que rend la prod ne vérifie pas la prod.
///
/// ## La solution
/// On ne dépend plus du chargement asynchrone : on lit les JSON et on
/// remplit le singleton que `.tr()` interroge. Même source de vérité que la
/// prod (les mêmes fichiers d'assets), résultat déterministe.
///
/// La lecture passe par `dart:io` et non `rootBundle` : dans un widget test
/// l'horloge est simulée, et un `rootBundle.loadString` hors `runAsync` ne
/// se résout jamais — le test part en timeout. Le fichier sur disque est la
/// même source que l'asset, lue sans dépendre du binding.
void loadTranslationsForTest(Locale locale) {
  Translations read(String code) => Translations(
        jsonDecode(File('assets/translations/$code.json').readAsStringSync())
            as Map<String, dynamic>,
      );

  Localization.load(
    locale,
    translations: read(locale.languageCode),
    fallbackTranslations: read('en'),
  );
}
