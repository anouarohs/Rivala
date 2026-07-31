import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivala/core/demo/demo_fixtures.dart';
import 'package:rivala/core/models/chat_room.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/features/home/data/matches_repository.dart';
import 'package:rivala/features/home/presentation/screens/home_screen.dart';
import 'package:rivala/features/home/presentation/widgets/activity_feed.dart';
import 'package:rivala/features/home/presentation/widgets/hero_match_card_v18.dart';
import 'package:rivala/features/chat/data/chat_repository.dart';
import 'package:rivala/features/chat/presentation/screens/rooms_screen.dart';
import 'package:rivala/features/missions/data/missions_repository.dart';
import 'package:rivala/features/missions/presentation/screens/missions_screen.dart';
import 'package:rivala/features/predict/presentation/screens/pronos_screen.dart';
import 'package:rivala/core/providers/supabase_provider.dart';
import 'package:rivala/features/profile/data/avatar_repository.dart';
import 'package:rivala/features/profile/data/badges_repository.dart';
import 'package:rivala/features/profile/presentation/screens/profile_screen.dart';
import 'package:rivala/features/predict/data/prediction_repository.dart';
import 'package:rivala/features/stands/data/stand_repository.dart';

import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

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

  // UN INSTANT FIXE.
  //
  // Le premier golden Pronos a cassé à la bascule de minuit, en pleine
  // session : l'écran rend « aujourd'hui », donc le rail de dates, le jour
  // sélectionné et l'urgence de fermeture changeaient d'une exécution à
  // l'autre. Un golden qui ne survit pas à demain ne protège rien.
  //
  // On fige donc la scène : un mercredi à 18h00, avec des coups d'envoi
  // calculés depuis CET instant — jamais depuis l'horloge de la machine.
  final now = DateTime(2026, 7, 29, 18);

  RivalaMatch fixture({
    required String id,
    required String league,
    required String home,
    required String away,
    Duration? kickoffIn,
    int? minute,
    int? homeScore,
    int? awayScore,
  }) {
    return RivalaMatch(
      id: id,
      externalId: id,
      status: minute != null ? 'live' : 'scheduled',
      // `isLive` n'est PAS dérivé de `status` par le constructeur — seuls
      // `fromJson` et `copyWith` le calculent. Le passer explicitement,
      // sinon un match à la 67e minute se rend comme un match à venir.
      isLive: minute != null,
      kickoffAt: now.add(kickoffIn ?? const Duration(hours: 3)),
      homeTeamNameEn: home,
      awayTeamNameEn: away,
      leagueNameEn: league,
      minute: minute,
      homeScore: homeScore,
      awayScore: awayScore,
    );
  }

  final scene = <RivalaMatch>[
    fixture(
      id: 'm-live-1',
      league: 'Botola Pro',
      home: 'Raja CA',
      away: 'Wydad AC',
      minute: 67,
      homeScore: 1,
      awayScore: 1,
      kickoffIn: const Duration(hours: -1),
    ),
    fixture(
      id: 'm-live-2',
      league: 'LaLiga',
      home: 'Real Madrid',
      away: 'FC Barcelona',
      minute: 34,
      homeScore: 2,
      awayScore: 1,
      kickoffIn: const Duration(minutes: -40),
    ),
    // À plus de 60 minutes du coup d'envoi : la spec dit qu'on n'affiche
    // AUCUN compte à rebours au-delà d'une heure. C'est aussi ce qui rend
    // cette rangée stable dans le golden.
    fixture(
      id: 'm-next-1',
      league: 'Premier League',
      home: 'Arsenal',
      away: 'Chelsea',
      kickoffIn: const Duration(hours: 3),
    ),
    fixture(
      id: 'm-next-2',
      league: 'Ligue 1',
      home: 'Paris Saint-Germain',
      away: 'Olympique de Marseille',
      kickoffIn: const Duration(hours: 4),
    ),
  ];

  final matchOverrides = [
    liveMatchesProvider.overrideWith(
      (ref) async => scene.where((m) => m.isLive).toList(),
    ),
    upcomingMatchesProvider.overrideWith(
      (ref) async => scene.where((m) => !m.isLive).toList(),
    ),
    activeStandsProvider.overrideWith(
      (ref, zone) async =>
          DemoFixtures.standsForZone(zone).map(Stand.fromJson).toList(),
    ),
    // Un prono lisible (1/X/2) sur le premier match, aucun sur les autres :
    // le golden montre ainsi les deux états de la puce sans dépendre des
    // fixtures partagées, qui bougent avec l'horloge.
    myPredictionHistoryProvider.overrideWith(
      (ref) async => <Map<String, dynamic>>[
        <String, dynamic>{
          'match_id': 'm-live-1',
          'pick_value': <String, dynamic>{'side': 'draw'},
          'outcome': null,
          'status': 'pending',
        },
      ],
    ),
  ];

  // Le hub PROFIL : c'est là que le joueur regarde son identité (division,
  // badges, avatar, trophées). Il est resté hors de portée jusqu'ici parce
  // que `profileProvider` interrogeait Supabase en direct — corrigé en S120,
  // il passe désormais par les fixtures. On surcharge quand même ici pour que
  // le golden soit DÉTERMINISTE : `demoData` dépend de la session, une
  // surcharge explicite ne dépend de rien.
  //
  // `currentUserProvider` déréférence `Supabase.instance`, non initialisé en
  // test : sans surcharge, l'écran lève une assertion avant même de bâtir.
  // On fournit l'utilisateur de démo — un simple objet de valeur, aucun
  // client, aucun timer. Il faut que son id soit celui des fixtures, sinon
  // `isOwnProfile` est faux et le profil se rend comme celui d'un autre.
  final demoUser = User(
    id: DemoFixtures.demoUserId,
    appMetadata: const <String, dynamic>{},
    userMetadata: const <String, dynamic>{},
    aud: 'authenticated',
    createdAt: '2026-01-01T00:00:00Z',
  );

  final profilOverrides = [
    supabaseClientProvider.overrideWith(
      (ref) => throw UnimplementedError(
        'Aucun écran de golden ne doit toucher le réseau : si tu vois cette '
        'erreur, un provider a échappé aux surcharges — surcharge-le plutôt '
        'que de brancher un vrai client.',
      ),
    ),
    currentUserProvider.overrideWithValue(demoUser),
    profileProvider.overrideWith(
      (ref, userId) async => DemoFixtures.profileById(userId),
    ),
    userBadgeRailProvider.overrideWith(
      (ref, userId) async => const <RivalaBadge>[],
    ),
  ];

  // LE HUB ACCUEIL.
  //
  // Il est resté hors du harnais tout le sprint pour une raison précise :
  // `QuickAccessRow` regarde `missionsWithProgressProvider`, qui regarde
  // `currentUserProvider`, qui déréférence `Supabase.instance` — non
  // initialisé en test, donc assertion avant même le premier pixel.
  //
  // On coupe la chaîne à la racine (`currentUserProvider`) et on pose une
  // SENTINELLE sur `supabaseClientProvider` : si un provider échappe encore
  // aux surcharges, il ne pend pas et ne plante pas obscurément — il dit son
  // nom dans le message d'erreur.
  final accueilOverrides = [
    supabaseClientProvider.overrideWith(
      (ref) => throw UnimplementedError(
        'Aucun écran de golden ne doit toucher le réseau : si tu vois cette '
        'erreur, un provider a échappé aux surcharges — surcharge-le plutôt '
        'que de brancher un vrai client.',
      ),
    ),
    currentUserProvider.overrideWithValue(demoUser),
    ...matchOverrides.skip(1),
    activityFeedProvider.overrideWith(
      (ref) => Stream<List<Map<String, dynamic>>>.value(
        DemoFixtures.activityFeed,
      ),
    ),
    missionsWithProgressProvider.overrideWith(
      (ref) async => DemoFixtures.missions,
    ),
  ];

  testWidgets('ACCUEIL hub — full frame',
      timeout: const Timeout(Duration(seconds: 90)),
      skip: !Platform.isWindows, (tester) async {
    useIPhone14(tester);
    loadTranslationsForTest(const Locale('en'));
    // La carte hero expose déjà une horloge injectable (S109) — le golden
    // doit la fixer, sinon le compte à rebours affiche l'écart avec l'heure
    // RÉELLE de la machine et tombe à 00:00:00 dès que la scène est passée.
    HeroMatchCardV18.clockNow = () => now;
    addTearDown(() => HeroMatchCardV18.clockNow = DateTime.now);
    await pumpApp(tester,
        child: const HomeScreen(), overrides: accueilOverrides);
    await land(tester);

    await expectLater(
      find.byType(HomeScreen),
      matchesGoldenFile('goldens/hub_accueil.png'),
    );

    await drainTimers(tester);
  });

  // LES DEUX DERNIERS HUBS.
  //
  // Même racine coupée : `currentUserProvider` + la sentinelle. `SOCIAL` ne
  // regarde qu'un provider, `JEUX` quatre — mais tous passent déjà par
  // `demoData`, il suffit donc que la chaîne d'authentification ne les fasse
  // pas exploser avant.
  final socialOverrides = [
    supabaseClientProvider.overrideWith(
      (ref) => throw UnimplementedError('golden : aucun réseau'),
    ),
    currentUserProvider.overrideWithValue(demoUser),
    // `groupedRoomsProvider` rend une Map type → salons, pas une liste :
    // on regroupe comme le fait le provider réel, sinon le golden montrerait
    // une structure que la prod ne produit jamais.
    groupedRoomsProvider.overrideWith((ref) async {
      final grouped = <String, List<ChatRoom>>{};
      for (final room in DemoFixtures.chatRooms) {
        grouped.putIfAbsent(room.type, () => <ChatRoom>[]).add(room);
      }
      return grouped;
    }),
  ];

  testWidgets('SOCIAL hub — full frame',
      timeout: const Timeout(Duration(seconds: 90)),
      skip: !Platform.isWindows, (tester) async {
    useIPhone14(tester);
    loadTranslationsForTest(const Locale('en'));
    await pumpApp(tester,
        child: const RoomsScreen(), overrides: socialOverrides);
    await land(tester);

    await expectLater(
      find.byType(RoomsScreen),
      matchesGoldenFile('goldens/hub_social.png'),
    );

    await drainTimers(tester);
  });

  final jeuxOverrides = [
    supabaseClientProvider.overrideWith(
      (ref) => throw UnimplementedError('golden : aucun réseau'),
    ),
    currentUserProvider.overrideWithValue(demoUser),
    missionsWithProgressProvider.overrideWith(
      (ref) async => DemoFixtures.missions,
    ),
  ];

  testWidgets('JEUX hub — full frame',
      timeout: const Timeout(Duration(seconds: 90)),
      skip: !Platform.isWindows, (tester) async {
    useIPhone14(tester);
    loadTranslationsForTest(const Locale('en'));
    await pumpApp(tester,
        child: const MissionsScreen(), overrides: jeuxOverrides);
    // MissionsScreen embarque des squelettes shimmer en boucle INFINIE :
    // `land` suffit, `pumpAndSettle` ne convergerait jamais (gotcha CLAUDE.md).
    await land(tester);

    await expectLater(
      find.byType(MissionsScreen),
      matchesGoldenFile('goldens/hub_jeux.png'),
    );

    await drainTimers(tester);
  });

  testWidgets('PROFIL hub — full frame',
      timeout: const Timeout(Duration(seconds: 90)),
      skip: !Platform.isWindows, (tester) async {
    useIPhone14(tester);
    loadTranslationsForTest(const Locale('en'));
    await pumpApp(tester,
        child: ProfileScreen(userId: DemoFixtures.demoUserId),
        overrides: profilOverrides);
    await land(tester);

    await expectLater(
      find.byType(ProfileScreen),
      matchesGoldenFile('goldens/hub_profil.png'),
    );

    await drainTimers(tester);
  });

  testWidgets('PRONOS hub — full frame',
      timeout: const Timeout(Duration(seconds: 90)),
      skip: !Platform.isWindows, (tester) async {
    useIPhone14(tester);
    loadTranslationsForTest(const Locale('en'));
    await pumpApp(tester,
        child: PronosScreen(clock: () => now), overrides: matchOverrides);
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
      child: PronosScreen(clock: () => now),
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
