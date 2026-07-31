import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/theme/app_colors.dart';

import 'helpers/load_fonts.dart';
import 'helpers/pump_app.dart';

/// S120 — AUCUNE CLÉ BRUTE À L'ÉCRAN. L'invariant, pas le contournement.
///
/// ## Ce qui s'est passé
/// `.tr()` n'a **jamais** résolu dans notre harnais de test : easy_localization
/// charge ses JSON de façon asynchrone pendant que l'horloge du test est
/// simulée, donc le chargement ne finissait pas et chaque clé sortait telle
/// quelle. Personne ne le voyait, et un test l'ACCEPTAIT explicitement —
/// `widget_test.dart` tolère `'app.tagline_caps'` comme texte à l'écran.
///
/// Ce n'est pas notre bug : c'est
/// [easy_localization#337](https://github.com/aissat/easy_localization/issues/337),
/// ouvert en février 2021 et toujours ouvert. Il ne se corrige pas par
/// discipline — il faut l'ASSERTER.
///
/// ## Pourquoi un golden ne pouvait pas l'attraper
/// Un golden ratifie l'état qu'on lui donne : si les traductions ne chargent
/// pas au moment où on l'accepte, il devient le GARDIEN du bug. Pire, les
/// harnais de golden en intégration continue (Alchemist) remplacent
/// délibérément le texte par des rectangles pour neutraliser les différences
/// de rendu de police entre machines — aucun golden CI ne peut donc voir une
/// régression de CONTENU textuel, ni une clé brute, ni une inversion fr/ar.
///
/// ## Ce que ce test fait
/// Il monte des surfaces réelles, balaie tous les `Text` de l'arbre, et
/// échoue si l'un d'eux ressemble à une clé de traduction. C'est une
/// assertion textuelle, pas pixel : elle survit à un changement de police,
/// de taille, de couleur — et ne survit pas à un `.tr()` qui ne résout plus.
void main() {
  setUpAll(loadRivalaFonts);

  /// Le motif d'une clé : minuscules, chiffres, tirets bas, au moins un point
  /// séparateur — `home.my_picks`, `errors.prediction.MATCH_STARTED`.
  ///
  /// Volontairement STRICT : un vrai libellé contient des espaces, des
  /// majuscules ou de la ponctuation. On accepte les majuscules après un
  /// point pour couvrir les codes d'erreur (`errors.prediction.ALREADY_SETTLED`),
  /// qui sont des clés eux aussi.
  final keyLike = RegExp(r'^[a-z][a-z0-9_]*(\.[A-Za-z0-9_]+)+$');

  /// Les faux positifs légitimes : des textes qui ressemblent à une clé sans
  /// en être une. On les nomme au lieu de relâcher la regex — relâcher, c'est
  /// rouvrir la porte au vrai bug.
  const exempt = <String>{
    'rivala.app',
    'https://rivala.app',
  };

  List<String> rawKeysIn(WidgetTester tester) {
    return tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .where((s) => s.isNotEmpty)
        .where((s) => !exempt.contains(s))
        .where(keyLike.hasMatch)
        .toSet()
        .toList();
  }

  testWidgets('le harnais résout vraiment les traductions', (tester) async {
    // Le canari : si CE test passe, `.tr()` fonctionne dans les tests. S'il
    // échoue, tous les autres mentent.
    loadTranslationsForTest(const Locale('en'));
    await pumpApp(
      tester,
      child: Builder(
        builder: (context) => Scaffold(
          body: Text('nav.picks'.tr()),
        ),
      ),
    );
    expect(
      find.text('nav.picks'),
      findsNothing,
      reason: 'la clé brute est à l\'écran : easy_localization n\'a pas chargé '
          '(cf. issue #337) — tout test qui affiche du texte est invalide',
    );
    expect(find.text('Picks'), findsOneWidget);
  });

  for (final locale in <Locale>[
    Locale('en'),
    Locale('fr'),
    Locale('ar'),
  ]) {
    testWidgets('aucune clé brute — ${locale.languageCode}', (tester) async {
      loadTranslationsForTest(locale);
      await pumpApp(
        tester,
        locale: locale,
        child: const _CopySurfaces(),
      );
      await tester.pump(const Duration(milliseconds: 200));

      final raw = rawKeysIn(tester);
      expect(
        raw,
        isEmpty,
        reason: 'ces textes sont des clés de traduction non résolues, '
            'affichées telles quelles à l\'utilisateur : $raw',
      );
    });
  }
}

/// Un échantillon de copie prise dans les trois familles qui ont déjà fui :
/// la navigation, les états de prono, et les erreurs serveur. On n'assemble
/// pas un écran complet — le but n'est pas la mise en page, c'est de vérifier
/// que `.tr()` rend du LANGAGE.
class _CopySurfaces extends StatelessWidget {
  const _CopySurfaces();

  static const _keys = <String>[
    'nav.picks',
    'nav.share',
    'common.search',
    'common.error',
    'pronos.filter_all',
    'pronos.play',
    'predict.status.won',
    'predict.status.in_play',
    'predict.undo.cta',
    'badges.title',
    'inventory.empty',
    'leaderboard.my_rank',
    'chat.filter.all',
    'profile.division_panel.progress',
    'errors.prediction.MATCH_STARTED',
    'errors.prediction.UNDO_WINDOW_CLOSED',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (final k in _keys)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                // `namedArgs` couvre les clés à interpolation sans les faire
                // échouer : easy_localization rend le gabarit si l'argument
                // manque, ce qui reste du langage, pas une clé.
                child: Text(k.tr(namedArgs: const {'seconds': '5'})),
              ),
          ],
        ),
      ),
    );
  }
}
