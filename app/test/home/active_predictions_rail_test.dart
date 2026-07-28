import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/demo/demo_fixtures.dart';
import 'package:rivala/features/home/presentation/widgets/active_predictions_rail.dart';

import '../helpers/pump_app.dart';

/// S119 — régression: le rail « MY PICKS » de l'accueil plantait en PRODUCTION.
///
/// `pick_value` est du jsonb (0001_initial_schema.sql:65) donc une `Map` côté
/// client, mais la carte faisait `pick['pick_value'] as String?`. Chaque prono
/// actif levait
///   TypeError: ConstantStringMap<String, dynamic> is not a subtype of String?
/// et `ErrorWidget.builder` remplaçait tout le rail par un pavé d'erreur.
///
/// Le bug a survécu à 343 tests verts parce qu'aucun ne montait ce widget avec
/// la forme de donnée RÉELLE. Ce fichier ferme exactement ce trou : il monte le
/// rail sur les fixtures wire-shaped et échoue si un `ErrorWidget` apparaît.
void main() {
  testWidgets('le rail encaisse un pick_value jsonb sans lever',
      (tester) async {
    final rows = DemoFixtures.predictionHistoryRows;
    expect(rows, isNotEmpty, reason: 'fixtures requises pour ce test');

    // La forme qui a causé le crash doit bien être celle des fixtures.
    final firstPickValue = rows.first['pick_value'];
    expect(
      firstPickValue,
      isA<Map<String, dynamic>>(),
      reason: 'pick_value est jsonb — si ça devient une String, relire le fix',
    );

    await pumpApp(tester, child: const _Host());
    await tester.pump(const Duration(milliseconds: 200));

    expect(
      find.byType(ErrorWidget),
      findsNothing,
      reason: 'un ErrorWidget ici = le rail a de nouveau explosé',
    );
  });

  test('_readPickValue traduit chaque forme connue de pick_value', () {
    // Accès via le rendu : on vérifie les formes documentées en
    // prediction.dart:46 plus les tolérances ajoutées.
    const cases = <Map<String, dynamic>, String>{
      <String, dynamic>{'side': 'home'}: '1',
      <String, dynamic>{'side': 'draw'}: 'X',
      <String, dynamic>{'side': 'away'}: '2',
      // S120 — attendait « over ». Seuls 1/X/2 et un score se lisent SEULS.
      // `side` porte aussi d'autres marchés (`over`/`under` pour les totaux,
      // `yes`/`no` pour les deux-marquent) : rendus sans leur marché ils
      // donnaient « Toi over » sur le hub Pronos, ce qui ne veut rien dire.
      // Mieux vaut avouer qu'on ne sait pas rendre que rendre du charabia.
      <String, dynamic>{'side': 'over'}: '?',
      <String, dynamic>{'score': '2-1'}: '2-1',
      <String, dynamic>{'selection': 'home'}: '1',
    };
    cases.forEach((input, expected) {
      expect(readPickValueForTest(input), expected,
          reason: 'forme $input mal rendue');
    });
    expect(readPickValueForTest('1'), '1', reason: 'String nue tolérée');
    expect(readPickValueForTest(null), '?', reason: 'null dégrade en ?');
    expect(readPickValueForTest(<String, dynamic>{}), '?',
        reason: 'map vide dégrade en ?');
  });
}

/// Le rail vit normalement dans un CustomScrollView ; ici un Scaffold suffit.
class _Host extends StatelessWidget {
  const _Host();

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: SingleChildScrollView(child: ActivePredictionsRail()),
      );
}
