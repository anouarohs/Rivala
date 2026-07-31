import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/theme/rivala_tokens.dart';
import 'package:rivala/shared/primitives/pressable.dart';

/// S120 R6 — le retour de pression est un COMPORTEMENT, pas une constante.
///
/// `rivala_tokens_test` vérifiait déjà que `pressScale` vaut 0.97. C'est la
/// valeur, pas son application : le jeton pouvait rester juste pendant que
/// plus aucune surface ne s'enfonçait. C'est d'ailleurs l'état dans lequel
/// l'app était — les jetons corrects depuis S102, et `ArenaCard` (24 fichiers)
/// avec un `GestureDetector` nu.
///
/// Une animation qui cesse de marcher ne casse aucun test et ne lève aucune
/// exception. Elle rend juste l'app morte sous le doigt.
void main() {
  double scaleOf(WidgetTester tester) {
    final t = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
    return t.scale;
  }

  Future<void> pump(WidgetTester tester, {VoidCallback? onTap}) {
    return tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [RivalaTokens.standard]),
        home: Scaffold(
          body: Center(
            child: Pressable(
              onTap: onTap ?? () {},
              child: const SizedBox(width: 120, height: 48),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('au repos, aucune mise à l\'échelle', (tester) async {
    await pump(tester);
    expect(scaleOf(tester), 1.0);
  });

  testWidgets('le doigt posé enfonce à la valeur du jeton', (tester) async {
    await pump(tester);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(Pressable)),
    );
    await tester.pump();
    expect(
      scaleOf(tester),
      RivalaTokens.standard.pressScale,
      reason: 'la surface doit répondre AU MOMENT du contact, pas au relâché',
    );
    await gesture.up();
    await tester.pump();
    expect(scaleOf(tester), 1.0);
  });

  testWidgets('un doigt qui glisse hors de la cible relâche l\'enfoncement',
      (tester) async {
    // Le piège que `onTapCancel` couvre : sans lui, l'élément reste enfoncé
    // pour toujours dès qu'on annule le geste — état visuel bloqué, et rien
    // ne le signale.
    await pump(tester);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(Pressable)),
    );
    await tester.pump();
    expect(scaleOf(tester), RivalaTokens.standard.pressScale);

    await gesture.moveBy(const Offset(400, 400));
    await gesture.up();
    await tester.pump();
    expect(scaleOf(tester), 1.0, reason: 'onTapCancel doit rendre la taille');
  });

  testWidgets('sans action, la surface ne bouge pas', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [RivalaTokens.standard]),
        home: const Scaffold(
          body: Center(
            child: Pressable(child: SizedBox(width: 120, height: 48)),
          ),
        ),
      ),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(Pressable)),
    );
    await tester.pump();
    expect(
      scaleOf(tester),
      1.0,
      reason: 'un élément non tappable ne doit pas prétendre répondre',
    );
    await gesture.up();
  });

  testWidgets('l\'échelle est surchargeable dans la plage de la spec',
      (tester) async {
    // SPECS §10 autorise .92 à .97 — plus bas pour les petites cibles.
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [RivalaTokens.standard]),
        home: Scaffold(
          body: Center(
            child: Pressable(
              onTap: () {},
              scale: 0.94,
              child: const SizedBox(width: 60, height: 28),
            ),
          ),
        ),
      ),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(Pressable)),
    );
    await tester.pump();
    expect(scaleOf(tester), 0.94);
    await gesture.up();
  });
}
