import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/demo/demo_fixtures.dart';
import 'package:rivala/features/home/data/matches_repository.dart';
import 'package:rivala/features/predict/presentation/screens/pronos_screen.dart';
import 'package:rivala/features/predict/data/prediction_repository.dart';
import 'package:rivala/features/stands/data/stand_repository.dart';

import 'package:flutter/services.dart';

import '../helpers/load_fonts.dart';
import '../helpers/pump_app.dart';

/// S120 — VOIR les hubs, pas seulement des widgets isolés.
///
/// ## Pourquoi ce fichier existe
/// Le founder n'a pas de device, et le panneau navigateur n'est pas toujours
/// affiché — quand il ne l'est pas, la page ne compose aucune frame et il n'y
/// a littéralement rien à lire. Restaient les goldens de widgets, qui ne
/// prouvent que leur widget : c'est comme ça qu'on a pu annoncer « le
/// matériau v4 est intégré » alors qu'il n'était monté que sur 3 écrans sur
/// 52. Un golden de HUB, lui, rend l'écran assemblé — composition, densité,
/// hiérarchie, et surtout le VERRE tel qu'il apparaît vraiment.
///
/// ## Les données
/// On n'injecte pas un client Supabase : construire un `SupabaseClient` plante
/// un `Timer.periodic` que le fake-clock du test ne convergera jamais. On
/// surcharge directement les providers de données avec les fixtures de démo —
/// déterministe, sans réseau, sans timer.
///
/// ## Les pompes
/// Jamais de `pumpAndSettle` ici : l'aurore de fond et les shimmers sont des
/// animations INFINIES, `settle` ne converge pas (gotcha CLAUDE.md). Des
/// pompes bornées suffisent — elles laissent flutter_svg décoder et les
/// entrées `flutter_animate` atterrir.
void main() {
  setUpAll(loadRivalaFonts);

  // Les écus et avatars passent par `CachedNetworkImage`, qui ouvre un cache
  // disque via `path_provider`. Dans un widget test il n'y a pas de plugin
  // natif : l'appel lève `MissingPluginException` et fait échouer le test —
  // pas pour un défaut de rendu, juste parce que personne ne répond sur le
  // canal. On répond nous-mêmes avec un dossier temporaire réel.
  setUpAll(() {
    final tmp = Directory.systemTemp
        .createTempSync('rivala_golden_cache')
        .path;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => tmp,
    );
  });

  /// iPhone 14 @3x — le format sur lequel le proto v4 a été dessiné.
  void useIPhone14(WidgetTester tester) {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  /// Laisse atterrir les décodages SVG et les entrées animées sans jamais
  /// attendre la convergence d'une animation qui n'en a pas.
  Future<void> land(WidgetTester tester) async {
    // Il faut pomper AU-DELÀ des délais d'entrée, pas seulement jusqu'au
    // dernier frame utile : `flutter_animate` planifie ses `delay:` avec un
    // Timer que `dispose()` n'annule pas (il fait `_delayed?.ignore()`, ce
    // qui abandonne le Future sans tuer le Timer). Un timer encore en vol à
    // la fin du test fait échouer `_verifyInvariants`, pas le rendu.
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  /// Vide les timers en vol APRÈS la capture.
  ///
  /// On ne peut pas simplement pomper longtemps avant de capturer : on
  /// photographierait l'aurore dix secondes plus tard. On capture donc tôt,
  /// puis on purge — sinon `_verifyInvariants` fait échouer le test pour un
  /// timer, pas pour un défaut de rendu.
  ///
  /// Deux sources : `flutter_animate` (ses `delay:` posent des Timers que
  /// `dispose()` n'annule pas) et `flutter_cache_manager`, qui planifie un
  /// nettoyage à 10 s dès qu'un `CachedNetworkImage` ouvre son cache.
  Future<void> drainTimers(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
  }

  final matchOverrides = [
    liveMatchesProvider.overrideWith(
      (ref) async => DemoFixtures.liveMatches,
    ),
    upcomingMatchesProvider.overrideWith(
      (ref) async => DemoFixtures.upcomingMatches,
    ),
    activeStandsProvider.overrideWith(
      (ref, zone) async =>
          DemoFixtures.standsForZone(zone).map(Stand.fromJson).toList(),
    ),
    myPredictionHistoryProvider.overrideWith(
      (ref) async => DemoFixtures.predictionHistoryRows,
    ),
  ];

  testWidgets('PRONOS hub — full frame',
      timeout: const Timeout(Duration(seconds: 90)),
      skip: !Platform.isWindows, (tester) async {
    useIPhone14(tester);
    loadTranslationsForTest(const Locale('en'));
    await pumpApp(tester,
        child: const PronosScreen(), overrides: matchOverrides);
    await land(tester);

    await expectLater(
      find.byType(PronosScreen),
      matchesGoldenFile('goldens/hub_pronos.png'),
    );

    await drainTimers(tester);
  });

  testWidgets('PRONOS hub — Arabic mirrors',
      timeout: const Timeout(Duration(seconds: 90)),
      skip: !Platform.isWindows, (tester) async {
    useIPhone14(tester);
    loadTranslationsForTest(const Locale('ar'));
    await pumpApp(
      tester,
      child: const PronosScreen(),
      overrides: matchOverrides,
      locale: const Locale('ar'),
    );
    await land(tester);

    // L'arabe est un marché cible, pas une traduction de courtoisie : un
    // seul golden arabe sur dix-huit ne prouve rien sur le miroir RTL du
    // hub principal. Celui-ci le fixe.
    await expectLater(
      find.byType(PronosScreen),
      matchesGoldenFile('goldens/hub_pronos_ar.png'),
    );

    await drainTimers(tester);
  });
}
