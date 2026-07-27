import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/features/home/presentation/widgets/quick_access_row.dart';
import 'package:rivala/features/missions/data/missions_repository.dart';

/// S119 — la rangée « accès rapide » de l'accueil (SPECS.md §10) : 5 bulles de
/// verre à 1 tap. Ce que ce fichier verrouille, c'est la GÉOMÉTRIE et la
/// robustesse, pas la copie :
///   • 5 bulles, sans débordement, sur la largeur de référence 375 ;
///   • repli en défilement quand l'écran est trop étroit (au lieu d'écraser) ;
///   • aucune exception en arabe/RTL ;
///   • la mini-roue tourne (dopamine SPECS §10) — avec des pumps BORNÉS, car
///     une rotation en boucle ne converge jamais sous `pumpAndSettle`.
///
/// Les libellés ne sont pas assertés : ce sont des clés i18n dont la valeur
/// change avec la langue, et les figer ici casserait le test à chaque
/// retouche de copie.
final _missions = <Map<String, dynamic>>[
  {'is_completed': true, 'coins_claimed': false},
  {'is_completed': true, 'coins_claimed': false},
  {'is_completed': true, 'coins_claimed': true},
  {'is_completed': false, 'coins_claimed': false},
];

Widget _host({required Size size, required Locale locale}) {
  return ProviderScope(
    overrides: <Override>[
      missionsWithProgressProvider.overrideWith((ref) async => _missions),
    ],
    child: MaterialApp(
      locale: locale,
      home: Directionality(
        textDirection:
            locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(size: size, disableAnimations: true),
          child: const Scaffold(
            body: Align(
              alignment: Alignment.topCenter,
              child: QuickAccessRow(),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('5 bulles tiennent en 375 sans débordement, pastille = 2',
      (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host(size: const Size(375, 812), locale: const Locale('fr')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(find.byType(QuickAccessRow), findsOneWidget);
    // Tient à 375 → pas de repli en défilement.
    expect(find.byType(SingleChildScrollView), findsNothing);
    // 2 quêtes réclamables → la pastille affiche « 2 ».
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('écran étroit : défile au lieu de comprimer', (tester) async {
    tester.view.physicalSize = const Size(300, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host(size: const Size(300, 640), locale: const Locale('fr')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  testWidgets('arabe / RTL : aucune exception', (tester) async {
    await tester.pumpWidget(
      _host(size: const Size(390, 844), locale: const Locale('ar')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(find.byType(QuickAccessRow), findsOneWidget);
  });

  testWidgets('la mini-roue tourne quand le mouvement est autorisé',
      (tester) async {
    // Surtout PAS `_host` ici : il force `disableAnimations: true`, et le
    // widget honore correctement le réglage « mouvement réduit » — la roue
    // ne tourne alors pas, ce qui est le comportement voulu. Ce test doit
    // donc monter un hôte SANS cette contrainte.
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          missionsWithProgressProvider.overrideWith((ref) async => _missions),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topCenter,
              child: QuickAccessRow(),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final rtFinder = find.descendant(
      of: find.byType(QuickAccessRow),
      matching: find.byType(RotationTransition),
    );
    expect(rtFinder, findsOneWidget);
    expect(tester.widget<RotationTransition>(rtFinder).turns.value,
        greaterThan(0));
    expect(tester.takeException(), isNull);
    // Pumps BORNÉS uniquement : la rotation boucle, `pumpAndSettle` bloquerait.
  });
}
