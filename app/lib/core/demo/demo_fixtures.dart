// S117 — Rivala demo fixture library (LOCAL_VIEW only).
//
// WHY THIS FILE EXISTS
// --------------------
// The founder has no device: the app is judged on LOCAL screenshots taken from
// the backend-less web build (`scripts/serve_mobile_web.ps1`, which sets
// `--dart-define=LOCAL_VIEW=true` → `kLocalView`, see core/config/local_view.dart).
// Without a Supabase session every data screen renders EMPTY, which reads as
// "cheap" even though the visual language is finished. This library is the
// single source of rich, plausible demo content so every surface is POPULATED.
//
// CONTRACT
// --------
//   • PURE DATA. No Riverpod, no repository, no I/O, no widgets. Callers wire
//     it behind `if (kLocalView)` fallbacks — real data ALWAYS wins.
//   • NEVER served in production. Nothing here is imported by a prod code path;
//     the only legitimate consumers are `kLocalView` fallback branches.
//   • Club crests: S118 — `homeTeamLogo` / `awayTeamLogo` now carry the REAL
//     API-Football CDN url (founder ask: "meme en local je dois voir les vrais
//     logos club"). The local build has internet in the browser — only Supabase
//     is absent — so the crests load. Nothing trademarked is bundled: it is a
//     runtime fetch, cached. If a url 404s or the device is offline, TeamCrest
//     falls back to the bundled SVG then to a painted monogram, so a wrong id
//     can never blank a card.
//   • LAW-13: zero gambling lexicon. Users make "pronos" / "défis" with virtual
//     coins; never "pari", "mise", "cote", "bet", "رهان".
//   • LAW-28: plausible magnitudes only, and every aggregate is internally
//     coherent (wallet balance == last ledger row, chain head == block height,
//     halving progress == period − remaining).
//
// Latin team names are used for the FR variants when the bundled crest registry
// only knows the latin spelling (e.g. "FC Barcelona", not "FC Barcelone") — the
// crest resolution is what makes the demo look premium, and it is name-keyed.

import 'package:rivala/core/models/amplified_pick.dart';
import 'package:rivala/core/models/chat_message.dart';
import 'package:rivala/core/models/chat_room.dart';
import 'package:rivala/core/models/coin_transaction.dart';
import 'package:rivala/core/models/country_war_entry.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/models/prediction.dart';
import 'package:rivala/core/models/tipster_profile.dart';
import 'package:rivala/core/models/totw_week.dart';
import 'package:rivala/features/home/data/derby_repository.dart';
import 'package:rivala/features/missions/data/shootout_repository.dart';
import 'package:rivala/features/profile/data/mining_ledger_repository.dart';

/// A competition, with its three localized names + API-Football league id.
class _League {
  const _League(this.id, this.fr, this.en, this.ar);

  final int id;
  final String fr;
  final String en;
  final String ar;
}

/// One club, with its three localized names. [fr] and [en] are kept latin so
/// `clubCrestAsset()` resolves the bundled SVG crest.
class _Club {
  const _Club(this.fr, this.en, this.ar, [this.apiId]);

  final String fr;
  final String en;
  final String ar;

  /// API-Football team id → real crest CDN (founder ask: "meme en local je
  /// dois voir les vrais logos club").
  ///
  /// ⚠️ ONLY ids verified in the deliverable's CLUBS.md go here. An audit
  /// caught three ids I had INVENTED for AS FAR / RSB Berkane / MAS Fès:
  /// they returned HTTP 200 for a DIFFERENT club's badge, so no fallback
  /// ever fired and the demo showed a real — but wrong — crest. A wrong
  /// logo is worse than no logo. Unverified clubs stay null and fall back.
  ///
  /// Adding an id REQUIRES seeing the image, never guessing from a range.
  final int? apiId;

  /// Trademarked crests are NEVER bundled — loaded at runtime, cached.
  String? get crestUrl => apiId == null
      ? null
      : 'https://media.api-sports.io/football/teams/$apiId.png';
}

/// Static, dependency-free demo content. Every getter is deterministic within
/// a session (time-anchored on first access) so screenshots stay stable.
abstract final class DemoFixtures {
  // ── Identity of the demo user ──────────────────────────────────────────

  static const String demoUserId = 'facade00-0000-4000-8000-000000000001';
  static const String demoUsername = 'HichamCasa';
  static const String demoDisplayName = 'Hicham';
  static const String demoCountryCode = 'MA';
  static const String demoDivision = 'captain';
  static const int demoXp = 18450;

  // ── Time anchors ───────────────────────────────────────────────────────

  static final DateTime _now = DateTime.now();

  /// Local midnight shifted by [dayOffset], then set to [hour]:[minute].
  static DateTime _at(int dayOffset, int hour, int minute) {
    final day = DateTime(_now.year, _now.month, _now.day + dayOffset);
    return DateTime(day.year, day.month, day.day, hour, minute);
  }

  static DateTime _minsAgo(int minutes) =>
      _now.subtract(Duration(minutes: minutes));

  static DateTime _minsFromNow(int minutes) =>
      _now.add(Duration(minutes: minutes));

  // ── Stable id builders (keeps cross-references coherent by construction) ─

  static String _matchId(int n) =>
      'ff100000-0000-4000-8000-${n.toString().padLeft(12, '0')}';
  static String _userId(int n) =>
      'facade00-0000-4000-8000-${n.toString().padLeft(12, '0')}';
  static String _roomId(int n) =>
      'c0ffee00-0000-4000-8000-${n.toString().padLeft(12, '0')}';
  static String _msgId(int n) =>
      'd0cd0c00-0000-4000-8000-${n.toString().padLeft(12, '0')}';
  static String _txId(int n) =>
      'ab1e0000-0000-4000-8000-${n.toString().padLeft(12, '0')}';
  static String _predId(int n) =>
      'b0b00000-0000-4000-8000-${n.toString().padLeft(12, '0')}';
  static String _standId(int n) =>
      '57a2d000-0000-4000-8000-${n.toString().padLeft(12, '0')}';

  // ── Competitions ───────────────────────────────────────────────────────

  static const _League _botola =
      _League(200, 'Botola Pro', 'Botola Pro', 'البطولة الاحترافية');
  static const _League _ligue1 =
      _League(61, 'Ligue 1', 'Ligue 1', 'الدوري الفرنسي');
  static const _League _premierLeague = _League(
    39,
    'Premier League',
    'Premier League',
    'الدوري الإنجليزي الممتاز',
  );
  static const _League _laliga = _League(140, 'LaLiga', 'LaLiga', 'الليغا');
  static const _League _serieA =
      _League(135, 'Serie A', 'Serie A', 'الدوري الإيطالي');

  // ── Clubs ──────────────────────────────────────────────────────────────

  static const _Club _raja = _Club('Raja CA', 'Raja CA', 'الرجاء الرياضي', 976);
  static const _Club _wydad = _Club('Wydad AC', 'Wydad AC', 'الوداد الرياضي', 968);
  static const _Club _rsb =
      _Club('RSB Berkane', 'RSB Berkane', 'نهضة بركان');
  static const _Club _mas = _Club('MAS Fès', 'Maghreb Fez', 'المغرب الفاسي');
  static const _Club _far = _Club('AS FAR', 'AS FAR', 'الجيش الملكي');
  static const _Club _psg = _Club(
    'Paris Saint-Germain',
    'Paris Saint-Germain',
    'باريس سان جيرمان',
    85,
  );
  static const _Club _om = _Club(
    'Olympique de Marseille',
    'Olympique de Marseille',
    'أولمبيك مرسيليا',
    81,
  );
  static const _Club _ol = _Club(
    'Olympique Lyonnais',
    'Olympique Lyonnais',
    'أولمبيك ليون',
    80,
  );
  static const _Club _lille = _Club('Lille', 'Lille', 'ليل', 79);
  static const _Club _arsenal = _Club('Arsenal', 'Arsenal', 'أرسنال', 42);
  static const _Club _chelsea = _Club('Chelsea', 'Chelsea', 'تشيلسي', 49);
  static const _Club _liverpool = _Club('Liverpool', 'Liverpool', 'ليفربول', 40);
  static const _Club _city = _Club(
    'Manchester City',
    'Manchester City',
    'مانشستر سيتي',
    50,
  );
  static const _Club _united = _Club(
    'Manchester United',
    'Manchester United',
    'مانشستر يونايتد',
    33,
  );
  static const _Club _newcastle = _Club(
    'Newcastle United',
    'Newcastle United',
    'نيوكاسل يونايتد',
    34,
  );
  static const _Club _realMadrid =
      _Club('Real Madrid', 'Real Madrid', 'ريال مدريد', 541);
  static const _Club _barcelona =
      _Club('FC Barcelona', 'FC Barcelona', 'برشلونة', 529);
  static const _Club _atletico = _Club(
    'Atlético Madrid',
    'Atlético Madrid',
    'أتلتيكو مدريد',
    530,
  );
  static const _Club _sevilla = _Club('Sevilla', 'Sevilla', 'إشبيلية', 536);
  static const _Club _inter = _Club('Inter', 'Inter', 'إنتر ميلان', 505);
  static const _Club _juventus = _Club('Juventus', 'Juventus', 'يوفنتوس', 496);
  static const _Club _napoli = _Club('Napoli', 'Napoli', 'نابولي', 492);
  static const _Club _milan = _Club('AC Milan', 'AC Milan', 'ميلان', 489);

  // ── Matches ────────────────────────────────────────────────────────────

  static RivalaMatch _match({
    required int n,
    required _League league,
    required _Club home,
    required _Club away,
    required DateTime kickoff,
    required String status,
    required String venue,
    int? homeScore,
    int? awayScore,
    int? homeScoreHt,
    int? awayScoreHt,
    int? minute,
    bool isDerby = false,
    bool isFeatured = false,
  }) {
    return RivalaMatch(
      id: _matchId(n),
      externalId: '11${9000 + n}',
      status: status,
      kickoffAt: kickoff,
      homeTeamNameFr: home.fr,
      homeTeamNameEn: home.en,
      homeTeamNameAr: home.ar,
      homeTeamId: 4000 + n * 2,
      homeTeamLogo: home.crestUrl,
      awayTeamNameFr: away.fr,
      awayTeamNameEn: away.en,
      awayTeamNameAr: away.ar,
      awayTeamId: 4001 + n * 2,
      awayTeamLogo: away.crestUrl,
      homeScore: homeScore,
      awayScore: awayScore,
      homeScoreHt: homeScoreHt,
      awayScoreHt: awayScoreHt,
      minute: minute,
      venue: venue,
      isLive: status == 'live',
      isFinished: status == 'finished',
      isFeatured: isFeatured,
      isDerby: isDerby,
      leagueNameFr: league.fr,
      leagueNameEn: league.en,
      leagueNameAr: league.ar,
      apiLeagueId: league.id,
    );
  }

  static final List<RivalaMatch> _matches = <RivalaMatch>[
    // ── J-1 · terminés ───────────────────────────────────────────────────
    _match(
      n: 10,
      league: _botola,
      home: _rsb,
      away: _mas,
      kickoff: _at(-1, 19, 0),
      status: 'finished',
      venue: 'Stade Municipal de Berkane',
      homeScore: 2,
      awayScore: 0,
      homeScoreHt: 1,
      awayScoreHt: 0,
      minute: 90,
    ),
    _match(
      n: 11,
      league: _serieA,
      home: _inter,
      away: _juventus,
      kickoff: _at(-1, 20, 45),
      status: 'finished',
      venue: 'San Siro',
      homeScore: 1,
      awayScore: 1,
      homeScoreHt: 1,
      awayScoreHt: 0,
      minute: 90,
      isDerby: true,
    ),
    _match(
      n: 12,
      league: _premierLeague,
      home: _united,
      away: _newcastle,
      kickoff: _at(-1, 17, 30),
      status: 'finished',
      venue: 'Old Trafford',
      homeScore: 0,
      awayScore: 3,
      homeScoreHt: 0,
      awayScoreHt: 2,
      minute: 90,
    ),

    // ── J · en direct ────────────────────────────────────────────────────
    _match(
      n: 1,
      league: _botola,
      home: _raja,
      away: _wydad,
      kickoff: _minsAgo(82),
      status: 'live',
      venue: 'Complexe Mohammed V',
      homeScore: 1,
      awayScore: 1,
      homeScoreHt: 0,
      awayScoreHt: 1,
      minute: 67,
      isDerby: true,
      isFeatured: true,
    ),
    _match(
      n: 2,
      league: _laliga,
      home: _realMadrid,
      away: _barcelona,
      kickoff: _minsAgo(49),
      status: 'live',
      venue: 'Santiago Bernabéu',
      homeScore: 2,
      awayScore: 1,
      minute: 34,
      isDerby: true,
    ),
    _match(
      n: 3,
      league: _premierLeague,
      home: _arsenal,
      away: _chelsea,
      kickoff: _minsAgo(93),
      status: 'live',
      venue: 'Emirates Stadium',
      homeScore: 0,
      awayScore: 2,
      homeScoreHt: 0,
      awayScoreHt: 1,
      minute: 78,
      isDerby: true,
    ),

    // ── J · à venir ──────────────────────────────────────────────────────
    _match(
      n: 4,
      league: _ligue1,
      home: _psg,
      away: _om,
      kickoff: _minsFromNow(165),
      status: 'scheduled',
      venue: 'Parc des Princes',
      isDerby: true,
    ),
    _match(
      n: 5,
      league: _premierLeague,
      home: _liverpool,
      away: _city,
      kickoff: _minsFromNow(240),
      status: 'scheduled',
      venue: 'Anfield',
    ),
    _match(
      n: 6,
      league: _laliga,
      home: _atletico,
      away: _sevilla,
      kickoff: _minsFromNow(330),
      status: 'scheduled',
      venue: 'Riyadh Air Metropolitano',
    ),

    // ── J+1 · à venir ────────────────────────────────────────────────────
    _match(
      n: 7,
      league: _botola,
      home: _far,
      away: _raja,
      kickoff: _at(1, 18, 0),
      status: 'scheduled',
      venue: 'Complexe Prince Moulay Abdellah',
    ),
    _match(
      n: 8,
      league: _ligue1,
      home: _ol,
      away: _lille,
      kickoff: _at(1, 20, 45),
      status: 'scheduled',
      venue: 'Groupama Stadium',
    ),
    _match(
      n: 9,
      league: _serieA,
      home: _napoli,
      away: _milan,
      kickoff: _at(1, 20, 45),
      status: 'scheduled',
      venue: 'Stadio Diego Armando Maradona',
    ),
  ];

  /// The full 12-match demo board, kickoff-ascending.
  static List<RivalaMatch> get matches =>
      List<RivalaMatch>.unmodifiable(_matches);

  /// The 3 matches currently `live`.
  static List<RivalaMatch> get liveMatches => List<RivalaMatch>.unmodifiable(
        _matches.where((m) => m.status == 'live'),
      );

  /// The 6 upcoming `scheduled` matches, soonest first.
  static List<RivalaMatch> get upcomingMatches =>
      List<RivalaMatch>.unmodifiable(
        _matches.where((m) => m.status == 'scheduled').toList()
          ..sort((a, b) => a.kickoffAt.compareTo(b.kickoffAt)),
      );

  /// The 3 `finished` matches from yesterday.
  static List<RivalaMatch> get finishedMatches =>
      List<RivalaMatch>.unmodifiable(
        _matches.where((m) => m.status == 'finished'),
      );

  /// Raja CA – Wydad AC, live derby: the hero card subject.
  static RivalaMatch get featuredMatch =>
      _matches.firstWhere((m) => m.isFeatured);

  /// Every derby on the board (Casablanca, Clásico, London, Derby d'Italia).
  static List<RivalaMatch> get derbyMatches =>
      List<RivalaMatch>.unmodifiable(_matches.where((m) => m.isDerby));

  static RivalaMatch matchById(String id) =>
      _matches.firstWhere((m) => m.id == id, orElse: () => _matches.first);

  /// Tipster de la semaine — la bannière de vote sur l'accueil.
  /// Statut `voting` avec une clôture dans ~2 jours : c'est l'état qui
  /// affiche le compte à rebours et le CTA, donc le plus utile à regarder.
  static TotwWeek get totwWeek {
    final closes = _now.add(const Duration(days: 2, hours: 6));
    return TotwWeek(
      weekId: 'totw-${_now.year}-w${_isoWeek(_now)}',
      yearIso: _now.year,
      weekIso: _isoWeek(_now),
      status: TotwWeekStatus.voting,
      votingOpenAt: _now.subtract(const Duration(days: 2)).toUtc(),
      votingCloseAt: closes.toUtc(),
    );
  }

  /// Numéro de semaine ISO-8601 (la semaine 1 est celle qui contient le
  /// premier jeudi de l'année).
  static int _isoWeek(DateTime d) {
    final thursday = d.add(Duration(days: 4 - (d.weekday == 7 ? 7 : d.weekday)));
    final firstJan = DateTime(thursday.year);
    return ((thursday.difference(firstJan).inDays) / 7).floor() + 1;
  }

  /// L'outsider du jour — la bannière « il a battu les pronostics ».
  /// Forme filaire de `underdog_daily` (underdog_banner.dart:27-31).
  /// On prend un tipster existant : la bannière renvoie vers un profil réel.
  static Map<String, dynamic> get underdogToday {
    final t = _tipsters.last;
    return <String, dynamic>{
      'user_id': t.userId,
      'username': t.username,
      // Le widget lit `win_rate_7d` (underdog_banner.dart:31), pas
      // `win_rate` — se tromper de clé rend un « — » silencieux.
      'win_rate_7d': t.winRate7d,
      'current_streak': t.currentStreak,
      'awarded_at':
          DateTime(_now.year, _now.month, _now.day).toIso8601String(),
    };
  }

  /// Guerre des pays — le classement 24 h par nation sur l'accueil.
  /// Les pays sont ceux des tipsters et des ligues déjà en fixtures, pour
  /// que l'app raconte une seule histoire cohérente.
  static List<CountryWarEntry> get countryWar => List<CountryWarEntry>.unmodifiable(
        <CountryWarEntry>[
          CountryWarEntry(
            rank: 1, countryCode: 'MA', points24h: 184230, delta24h: 12480,
            activeUsers: 3412, refreshedAt: _minsAgo(6),
          ),
          CountryWarEntry(
            rank: 2, countryCode: 'DZ', points24h: 171905, delta24h: 9260,
            activeUsers: 3118, refreshedAt: _minsAgo(6),
          ),
          CountryWarEntry(
            rank: 3, countryCode: 'TN', points24h: 138470, delta24h: -2140,
            activeUsers: 2260, refreshedAt: _minsAgo(6),
          ),
          CountryWarEntry(
            rank: 4, countryCode: 'FR', points24h: 129880, delta24h: 6015,
            activeUsers: 2087, refreshedAt: _minsAgo(6),
          ),
          CountryWarEntry(
            rank: 5, countryCode: 'EG', points24h: 96540, delta24h: 3320,
            activeUsers: 1544, refreshedAt: _minsAgo(6),
          ),
        ],
      );

  /// Fil d'activité de l'Arène. Forme filaire de `activity_events` :
  /// `type` + `metadata` (activity_feed.dart:90-91). Les trois types rendus
  /// par le widget sont couverts — un `default` muet n'apprend rien.
  static List<Map<String, dynamic>> get activityFeed =>
      List<Map<String, dynamic>>.unmodifiable(<Map<String, dynamic>>[
        <String, dynamic>{
          'id': _txId(801),
          'type': 'prediction_win',
          'created_at': _minsAgo(4).toIso8601String(),
          'metadata': <String, dynamic>{'amount': 1240, 'username': 'YassineTiki'},
        },
        <String, dynamic>{
          'id': _txId(802),
          'type': 'division_up',
          'created_at': _minsAgo(18).toIso8601String(),
          'metadata': <String, dynamic>{'username': 'ZakariaDZ', 'division': 'ICON'},
        },
        <String, dynamic>{
          'id': _txId(803),
          'type': 'quiz_perfect',
          'created_at': _minsAgo(37).toIso8601String(),
          'metadata': <String, dynamic>{'username': 'TunisEagle'},
        },
        <String, dynamic>{
          'id': _txId(804),
          'type': 'prediction_win',
          'created_at': _minsAgo(52).toIso8601String(),
          'metadata': <String, dynamic>{'amount': 380, 'username': 'AmineDz'},
        },
      ]);

  /// Picks amplifiés visibles sur l'accueil (`FeaturedPicksRail`).
  /// Dérivés des tipsters et des matchs déjà en fixtures : le rail montre
  /// donc des pseudos qui existent ailleurs dans l'app, sur des affiches
  /// qui existent aussi — la cohérence tient par construction.
  static List<AmplifiedPick> get amplifiedPicks {
    final board = upcomingMatches.take(3).toList();
    if (board.isEmpty) return const <AmplifiedPick>[];
    final picks = <AmplifiedPick>[];
    for (var i = 0; i < board.length && i < 3; i++) {
      final m = board[i];
      final t = _tipsters[i % _tipsters.length];
      picks.add(
        AmplifiedPick(
          amplificationId: _predId(900 + i),
          predictionId: _predId(910 + i),
          tipsterId: t.userId,
          matchId: m.id,
          matchKickoffAt: m.kickoffAt.toUtc(),
          expiresAt: m.kickoffAt.toUtc(),
          durationHours: 6,
          tipsterUsername: t.username,
          tipsterDisplayName: t.displayName,
          tipsterCountryCode: t.countryCode ?? 'MA',
          matchHomeTeamName: m.homeTeamNameEn ?? '',
          matchAwayTeamName: m.awayTeamNameEn ?? '',
          pickType: '1x2',
          pickValue: <String, dynamic>{'selection': <String>['home', 'draw', 'away'][i % 3]},
          stakeCoins: <int>[250, 100, 500][i % 3],
          potentialReturn: <int>[610, 285, 1150][i % 3],
          tipsterXp: t.xp ?? 0,
          tipsterLevel: t.tipsterLevel ?? 1,
          pushEligible: i == 0,
        ),
      );
    }
    return List<AmplifiedPick>.unmodifiable(picks);
  }

  /// Le Derby du Jour : la carte phare de l'accueil, fenêtre d'entrée
  /// OUVERTE et pas encore jouée — c'est l'état qui montre le sélecteur 1X2,
  /// donc le plus utile à regarder. Adossé à un vrai match `scheduled` des
  /// fixtures pour que `_MatchLine` retrouve ses équipes et ses crests.
  static DerbyCombo get derbyCombo {
    final m = derbyMatches.firstWhere(
      (x) => x.status == 'scheduled',
      orElse: () => upcomingMatches.first,
    );
    return DerbyCombo(
      hasDerby: true,
      matchId: m.id,
      kickoffAt: m.kickoffAt,
      score: 132,
      isDerby: true,
      isMarquee: true,
      windowOpen: true,
      currentStreak: 4,
    );
  }

  // ── Pronostics de l'utilisateur ────────────────────────────────────────
  //
  // 4 en cours · 2 gagnés · 2 perdus. Les `matchId` pointent sur de vrais
  // matchs de la liste ci-dessus, et les résultats des pronos réglés sont
  // cohérents avec les scores finaux.

  static final List<Prediction> _predictions = <Prediction>[
    // En cours — Raja / Wydad (live, 1-1 à la 67e).
    Prediction(
      id: _predId(1),
      userId: demoUserId,
      matchId: _matchId(1),
      pickType: '1x2',
      pickValue: const <String, dynamic>{'side': 'draw'},
      stakeCoins: 250,
      potentialReward: 725,
      createdAt: _minsAgo(140),
      difficultyScore: 0.62,
      oddsSnapshot: const <String, dynamic>{
        'home': 2.35,
        'draw': 2.9,
        'away': 3.1,
      },
    ),
    // En cours — Clásico (live, 2-1 à la 34e).
    Prediction(
      id: _predId(2),
      userId: demoUserId,
      matchId: _matchId(2),
      pickType: 'btts',
      pickValue: const <String, dynamic>{'side': 'yes'},
      stakeCoins: 300,
      potentialReward: 540,
      createdAt: _minsAgo(120),
      difficultyScore: 0.41,
      oddsSnapshot: const <String, dynamic>{'yes': 1.8, 'no': 2.05},
    ),
    // En cours — PSG / OM (coup d'envoi dans ~2h45).
    Prediction(
      id: _predId(3),
      userId: demoUserId,
      matchId: _matchId(4),
      pickType: '1x2',
      pickValue: const <String, dynamic>{'side': 'home'},
      stakeCoins: 150,
      potentialReward: 420,
      createdAt: _minsAgo(75),
      difficultyScore: 0.48,
      oddsSnapshot: const <String, dynamic>{
        'home': 2.8,
        'draw': 3.4,
        'away': 2.55,
      },
    ),
    // En cours — Liverpool / City.
    Prediction(
      id: _predId(4),
      userId: demoUserId,
      matchId: _matchId(5),
      pickType: 'over_under_25',
      pickValue: const <String, dynamic>{'side': 'over'},
      stakeCoins: 200,
      potentialReward: 380,
      createdAt: _minsAgo(58),
      difficultyScore: 0.35,
      oddsSnapshot: const <String, dynamic>{'over': 1.9, 'under': 1.95},
    ),
    // Gagné — RSB 2-0 MAS, prono « victoire à domicile ».
    Prediction(
      id: _predId(5),
      userId: demoUserId,
      matchId: _matchId(10),
      pickType: '1x2',
      pickValue: const <String, dynamic>{'side': 'home'},
      stakeCoins: 100,
      potentialReward: 190,
      createdAt: _at(-1, 16, 40),
      settledAt: _at(-1, 20, 55),
      outcome: 'won',
      difficultyScore: 0.28,
      oddsSnapshot: const <String, dynamic>{
        'home': 1.9,
        'draw': 3.3,
        'away': 4.6,
      },
    ),
    // Gagné — Inter 1-1 Juventus, score exact.
    Prediction(
      id: _predId(6),
      userId: demoUserId,
      matchId: _matchId(11),
      pickType: 'exact_score',
      pickValue: const <String, dynamic>{'score': '1-1'},
      stakeCoins: 120,
      potentialReward: 960,
      createdAt: _at(-1, 18, 5),
      settledAt: _at(-1, 22, 40),
      outcome: 'won',
      difficultyScore: 0.87,
      oddsSnapshot: const <String, dynamic>{'1-1': 8.0},
    ),
    // Perdu — Man United 0-3 Newcastle, prono « victoire à domicile ».
    Prediction(
      id: _predId(7),
      userId: demoUserId,
      matchId: _matchId(12),
      pickType: '1x2',
      pickValue: const <String, dynamic>{'side': 'home'},
      stakeCoins: 200,
      potentialReward: 340,
      createdAt: _at(-1, 15, 10),
      settledAt: _at(-1, 19, 25),
      outcome: 'lost',
      difficultyScore: 0.44,
      oddsSnapshot: const <String, dynamic>{
        'home': 1.7,
        'draw': 3.8,
        'away': 4.9,
      },
    ),
    // Perdu — Man United 0-3 Newcastle, « les deux équipes marquent ».
    Prediction(
      id: _predId(8),
      userId: demoUserId,
      matchId: _matchId(12),
      pickType: 'btts',
      pickValue: const <String, dynamic>{'side': 'yes'},
      stakeCoins: 90,
      potentialReward: 162,
      createdAt: _at(-1, 15, 12),
      settledAt: _at(-1, 19, 25),
      outcome: 'lost',
      difficultyScore: 0.39,
      oddsSnapshot: const <String, dynamic>{'yes': 1.8, 'no': 2.0},
    ),
  ];

  /// The 8 demo predictions, newest first.
  static List<Prediction> get predictions => List<Prediction>.unmodifiable(
        _predictions.toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
      );

  /// Predictions still awaiting settlement (4).
  static List<Prediction> get openPredictions => List<Prediction>.unmodifiable(
        _predictions.where((p) => p.outcome == null),
      );

  /// Predictions already settled (2 won + 2 lost).
  static List<Prediction> get settledPredictions =>
      List<Prediction>.unmodifiable(
        _predictions.where((p) => p.outcome != null),
      );

  /// Wire-shaped rows matching `PredictionRepository.getMyPredictionHistory()`
  /// (`predictions` + embedded `matches`, snake_case, newest first).
  static List<Map<String, dynamic>> get predictionHistoryRows {
    return List<Map<String, dynamic>>.unmodifiable(
      predictions.map((p) {
        final m = matchById(p.matchId);
        return <String, dynamic>{
          'id': p.id,
          'user_id': p.userId,
          'match_id': p.matchId,
          'pick_type': p.pickType,
          'pick_value': p.pickValue,
          'stake_coins': p.stakeCoins,
          'potential_reward': p.potentialReward,
          'created_at': p.createdAt.toIso8601String(),
          'settled_at': p.settledAt?.toIso8601String(),
          'outcome': p.outcome,
          'status': p.outcome ?? 'pending',
          'matches': <String, dynamic>{
            'id': m.id,
            'kickoff_at': m.kickoffAt.toIso8601String(),
            'status': m.status,
            'home_team_name': m.homeTeamNameEn,
            'away_team_name': m.awayTeamNameEn,
            'home_team_name_ar': m.homeTeamNameAr,
            'home_team_name_fr': m.homeTeamNameFr,
            'home_team_name_en': m.homeTeamNameEn,
            'away_team_name_ar': m.awayTeamNameAr,
            'away_team_name_fr': m.awayTeamNameFr,
            'away_team_name_en': m.awayTeamNameEn,
            'home_team_logo': m.homeTeamLogo,
            'away_team_logo': m.awayTeamLogo,
            'home_score': m.homeScore,
            'away_score': m.awayScore,
          },
        };
      }),
    );
  }

  // ── Classement ─────────────────────────────────────────────────────────

  static LeaderboardEntry _rank({
    required int rank,
    required String username,
    required String display,
    required String country,
    required String division,
    required double points,
    required double winRate,
    required int picks,
    String? role,
    bool premium = false,
  }) {
    return LeaderboardEntry(
      rank: rank,
      userId: _userId(100 + rank),
      username: username,
      displayName: display,
      countryCode: country,
      division: division,
      role: role,
      premiumUntil: premium ? _now.add(const Duration(days: 46)) : null,
      points: points,
      winRate: winRate,
      picksCount: picks,
      period: 'weekly',
    );
  }

  static final List<LeaderboardEntry> _leaderboard = <LeaderboardEntry>[
    _rank(
      rank: 1,
      username: 'YassineTiki',
      display: 'Yassine',
      country: 'MA',
      division: 'icon',
      points: 4820,
      winRate: 71.4,
      picks: 312,
      role: 'verified_tipster',
      premium: true,
    ),
    _rank(
      rank: 2,
      username: 'ZakariaDZ',
      display: 'Zakaria',
      country: 'DZ',
      division: 'legend',
      points: 4515,
      winRate: 69.8,
      picks: 288,
      role: 'verified_tipster',
    ),
    _rank(
      rank: 3,
      username: 'LaMasiaKid',
      display: 'Adri',
      country: 'ES',
      division: 'legend',
      points: 4302,
      winRate: 68.1,
      picks: 340,
      premium: true,
    ),
    _rank(
      rank: 4,
      username: 'SofiaTactique',
      display: 'Sofia',
      country: 'FR',
      division: 'elite',
      points: 3990,
      winRate: 66.7,
      picks: 261,
      role: 'verified_tipster',
    ),
    _rank(
      rank: 5,
      username: 'TheGafferUK',
      display: 'Marcus',
      country: 'GB',
      division: 'elite',
      points: 3844,
      winRate: 65.2,
      picks: 297,
    ),
    _rank(
      rank: 6,
      username: 'AmineBotola',
      display: 'Amine',
      country: 'MA',
      division: 'elite',
      points: 3671,
      winRate: 64.9,
      picks: 233,
      premium: true,
    ),
    _rank(
      rank: 7,
      username: 'NadaOranaise',
      display: 'Nada',
      country: 'DZ',
      division: 'ultra',
      points: 3410,
      winRate: 63.4,
      picks: 208,
    ),
    _rank(
      rank: 8,
      username: 'HichamCasa',
      display: 'Hicham',
      country: 'MA',
      division: 'captain',
      points: 3288,
      winRate: 62.8,
      picks: 194,
    ),
    _rank(
      rank: 9,
      username: 'JulienDuNord',
      display: 'Julien',
      country: 'FR',
      division: 'ultra',
      points: 3125,
      winRate: 61.9,
      picks: 245,
    ),
    _rank(
      rank: 10,
      username: 'MalekTunis',
      display: 'Malek',
      country: 'TN',
      division: 'ultra',
      points: 2984,
      winRate: 61.1,
      picks: 176,
    ),
    _rank(
      rank: 11,
      username: 'KarimBernabeu',
      display: 'Karim',
      country: 'MA',
      division: 'captain',
      points: 2810,
      winRate: 59.8,
      picks: 221,
    ),
    _rank(
      rank: 12,
      username: 'SalmaMidfield',
      display: 'Salma',
      country: 'FR',
      division: 'captain',
      points: 2677,
      winRate: 58.6,
      picks: 158,
      premium: true,
    ),
    _rank(
      rank: 13,
      username: 'OussamaWAC',
      display: 'Oussama',
      country: 'MA',
      division: 'captain',
      points: 2540,
      winRate: 57.9,
      picks: 189,
    ),
    _rank(
      rank: 14,
      username: 'LeoFromLondon',
      display: 'Leo',
      country: 'GB',
      division: 'captain',
      points: 2398,
      winRate: 57.1,
      picks: 205,
    ),
    _rank(
      rank: 15,
      username: 'MarwaTifo',
      display: 'Marwa',
      country: 'DZ',
      division: 'starter',
      points: 2215,
      winRate: 56.2,
      picks: 143,
    ),
    _rank(
      rank: 16,
      username: 'ThomasVerts',
      display: 'Thomas',
      country: 'FR',
      division: 'starter',
      points: 2064,
      winRate: 55.4,
      picks: 167,
    ),
    _rank(
      rank: 17,
      username: 'BilalCasa',
      display: 'Bilal',
      country: 'MA',
      division: 'starter',
      points: 1902,
      winRate: 54.3,
      picks: 128,
    ),
    _rank(
      rank: 18,
      username: 'IlyasRabat',
      display: 'Ilyas',
      country: 'MA',
      division: 'starter',
      points: 1744,
      winRate: 53.1,
      picks: 136,
    ),
    _rank(
      rank: 19,
      username: 'SarahLDN',
      display: 'Sarah',
      country: 'GB',
      division: 'rookie',
      points: 1436,
      winRate: 51.6,
      picks: 98,
    ),
    _rank(
      rank: 20,
      username: 'MehdiSetif',
      display: 'Mehdi',
      country: 'DZ',
      division: 'rookie',
      points: 1180,
      winRate: 50.2,
      picks: 87,
    ),
  ];

  /// 20 ranked players, rank-ascending.
  static List<LeaderboardEntry> get leaderboard =>
      List<LeaderboardEntry>.unmodifiable(_leaderboard);

  /// The top 3 — podium widget.
  static List<LeaderboardEntry> get podium =>
      List<LeaderboardEntry>.unmodifiable(_leaderboard.take(3));

  /// The demo user's own row (rank 8).
  static LeaderboardEntry get myRank =>
      _leaderboard.firstWhere((e) => e.username == demoUsername);

  // ── Tipsters ───────────────────────────────────────────────────────────

  static TipsterProfile _tipster({
    required int n,
    required String username,
    required String display,
    required String country,
    required String division,
    required String pitch,
    required int totalPicks,
    required int won,
    required int lost,
    required int voided,
    required int currentStreak,
    required int bestStreak,
    required int followers,
    required double winRate,
    required double roi,
    required double roi30d,
    required int level,
    required int xp,
    required String form,
    required bool verified,
    bool followedByMe = false,
  }) {
    return TipsterProfile(
      userId: _userId(200 + n),
      username: username,
      displayName: display,
      isVerified: verified,
      totalPicks: totalPicks,
      picksWon: won,
      picksLost: lost,
      picksVoid: voided,
      currentStreak: currentStreak,
      bestStreak: bestStreak,
      followersCount: followers,
      isFollowedByMe: followedByMe,
      countryCode: country,
      pitch: pitch,
      verifiedAt: verified ? _now.subtract(const Duration(days: 210)) : null,
      winRate7d: winRate + 3.4,
      winRate30d: winRate + 1.1,
      winRateLifetime: winRate,
      roi7d: roi + 4.2,
      roi30d: roi30d,
      roiLifetime: roi,
      avgPickLeadTimeMinutes: 186,
      trustScoreSnapshot: 0.5 + winRate / 200,
      activatedAt: _now.subtract(const Duration(days: 420)),
      lastRecomputeAt: _minsAgo(35),
      tipsterXp: xp,
      tipsterLevel: level,
      role: verified ? 'verified_tipster' : 'tipster',
      division: division,
      xp: xp,
      recentForm: form,
    );
  }

  static final List<TipsterProfile> _tipsters = <TipsterProfile>[
    _tipster(
      n: 1,
      username: 'YassineTiki',
      display: 'Yassine Tiki',
      country: 'MA',
      division: 'icon',
      pitch: 'Botola et Ligue des Champions CAF. Analyse tactique, 3 pronos '
          'max par jour, zéro bruit.',
      totalPicks: 312,
      won: 223,
      lost: 82,
      voided: 7,
      currentStreak: 6,
      bestStreak: 14,
      followers: 12840,
      winRate: 71.4,
      roi: 18.4,
      roi30d: 21.7,
      level: 9,
      xp: 48200,
      form: 'WWWLWWWDWW',
      verified: true,
      followedByMe: true,
    ),
    _tipster(
      n: 2,
      username: 'ZakariaDZ',
      display: 'Zakaria B.',
      country: 'DZ',
      division: 'legend',
      pitch: 'Ligue 1 Mobilis et Serie A. Je publie toujours avant la '
          'composition officielle.',
      totalPicks: 288,
      won: 201,
      lost: 82,
      voided: 5,
      currentStreak: 3,
      bestStreak: 11,
      followers: 9450,
      winRate: 69.8,
      roi: 15.2,
      roi30d: 12.9,
      level: 8,
      xp: 41300,
      form: 'WWWDLWWLWW',
      verified: true,
    ),
    _tipster(
      n: 3,
      username: 'SofiaTactique',
      display: 'Sofia',
      country: 'FR',
      division: 'elite',
      pitch: 'Spécialiste Ligue 1 et LaLiga. Data + vidéo, jamais au feeling.',
      totalPicks: 261,
      won: 174,
      lost: 83,
      voided: 4,
      currentStreak: 4,
      bestStreak: 9,
      followers: 7310,
      winRate: 66.7,
      roi: 12.8,
      roi30d: 14.3,
      level: 7,
      xp: 33800,
      form: 'WWLWWDWLWW',
      verified: true,
      followedByMe: true,
    ),
    _tipster(
      n: 4,
      username: 'TheGafferUK',
      display: 'Marcus Reed',
      country: 'GB',
      division: 'elite',
      pitch: 'Premier League and Championship. Long-form reasoning on every '
          'call I share.',
      totalPicks: 297,
      won: 194,
      lost: 96,
      voided: 7,
      currentStreak: 2,
      bestStreak: 10,
      followers: 6120,
      winRate: 65.2,
      roi: 9.6,
      roi30d: 7.8,
      level: 7,
      xp: 29900,
      form: 'WLWWLWWDLW',
      verified: false,
    ),
    _tipster(
      n: 5,
      username: 'AmineBotola',
      display: 'Amine',
      country: 'MA',
      division: 'elite',
      pitch: 'Botola Pro D1 et D2. Je connais les effectifs par cœur, '
          'défi accepté chaque week-end.',
      totalPicks: 233,
      won: 151,
      lost: 78,
      voided: 4,
      currentStreak: 5,
      bestStreak: 12,
      followers: 5480,
      winRate: 64.9,
      roi: 11.3,
      roi30d: 10.1,
      level: 6,
      xp: 26400,
      form: 'WWWWLDWLWW',
      verified: true,
    ),
    _tipster(
      n: 6,
      username: 'NadaOranaise',
      display: 'Nada',
      country: 'DZ',
      division: 'ultra',
      pitch: 'Serie A et Bundesliga. Approche prudente, séries longues '
          'plutôt que gros coups.',
      totalPicks: 208,
      won: 132,
      lost: 71,
      voided: 5,
      currentStreak: 7,
      bestStreak: 13,
      followers: 4025,
      winRate: 63.4,
      roi: 8.9,
      roi30d: 9.4,
      level: 6,
      xp: 22150,
      form: 'WWWWWWWLWD',
      verified: false,
    ),
  ];

  /// 6 tipsters, ROI-descending.
  static List<TipsterProfile> get tipsters =>
      List<TipsterProfile>.unmodifiable(_tipsters);

  /// The 4 verified ones.
  static List<TipsterProfile> get verifiedTipsters =>
      List<TipsterProfile>.unmodifiable(_tipsters.where((t) => t.isVerified));

  /// LE PROFIL DU JOUEUR LUI-MÊME.
  ///
  /// `profileProvider` interrogeait Supabase en direct : sans backend, tout le
  /// hub Profil — division, badges, avatar, trophées — restait vide. Or c'est
  /// l'écran où le joueur regarde son identité ; vide, il donne l'impression
  /// d'une app qui n'a rien à montrer.
  ///
  /// Volontairement à `captain` ([demoDivision]) et pas au sommet : une démo
  /// qui se présente d'emblée en division Légende ne montre plus jamais la
  /// progression, qui est justement le cœur du produit.
  static TipsterProfile get myProfile => TipsterProfile(
        userId: demoUserId,
        username: demoUsername,
        displayName: demoDisplayName,
        countryCode: demoCountryCode,
        division: demoDivision,
        xp: demoXp,
        isVerified: false,
        // Cohérence des paliers : `captain` s'obtient à 15 victoires, `ultra`
        // à 35 (profile_panels.dart:92-99). 26 victoires place donc le joueur
        // au milieu de sa progression — une démo à 38 victoires en division
        // `captain` affichait « 0 victoire jusqu'à ULTRA », c'est-à-dire une
        // promotion bloquée : la première chose que voyait le founder sur son
        // propre profil.
        // 26 + 23 + 3 = 52, le total ne peut pas mentir non plus.
        totalPicks: 52,
        picksWon: 26,
        picksLost: 23,
        picksVoid: 3,
        currentStreak: 3,
        bestStreak: 7,
        followersCount: 12,
        // 26 gagnés sur 49 réglés (les 3 annulés ne comptent pas) = 53 %.
        // Un taux qui ne correspondrait pas aux compteurs juste au-dessus
        // serait une donnée fausse affichée à côté de sa propre réfutation.
        winRateLifetime: 53,
        // On ne se suit pas soi-même.
        isFollowedByMe: false,
      );

  /// L'identifiant SYNTHÉTIQUE que les écrans fabriquent quand il n'y a pas
  /// de session (`kLocalView ? 'demo' : null`). Il n'est pas un UUID : c'est
  /// un jeton local, présent dans profile_screen, badges_screen,
  /// rival_wheel_screen et shootout_screen. Les fixtures doivent le
  /// reconnaître, sinon un écran demande « demo » pendant que le magasin ne
  /// connaît que [demoUserId] et rend `null` — l'écran reste vide alors que
  /// tout est là.
  static const String syntheticLocalUserId = 'demo';

  /// Le profil correspondant à [userId] parmi tout ce que la démo connaît :
  /// le joueur lui-même d'abord, puis les tipsters. `null` si inconnu —
  /// surtout PAS un profil de repli, qui afficherait les statistiques de
  /// quelqu'un d'autre sous le nom demandé (LAW-28).
  static TipsterProfile? profileById(String userId) {
    if (userId == demoUserId || userId == syntheticLocalUserId) {
      return myProfile;
    }
    for (final t in _tipsters) {
      if (t.userId == userId) return t;
    }
    return null;
  }

  /// The 2 the demo user already follows.
  static List<TipsterProfile> get followedTipsters =>
      List<TipsterProfile>.unmodifiable(
        _tipsters.where((t) => t.isFollowedByMe),
      );

  // ── Stands (la vitrine B2B des tipsters) ───────────────────────────────

  /// Active stands per zone. Derived FROM [_tipsters] so the banner can never
  /// show a tipster who doesn't exist in the demo — the cross-reference is
  /// coherent by construction, like every other fixture here.
  ///
  /// Shape matches the `get_active_stands` RPC exactly (snake_case keys, ISO
  /// timestamps) because [Stand.fromJson] hard-casts every field.
  static List<Map<String, dynamic>> standsForZone(String zone) {
    if (zone != 'homepage_hero') return const <Map<String, dynamic>>[];
    return <Map<String, dynamic>>[
      _stand(
        n: 1,
        tipster: _tipsters[0],
        slot: 'hero_primary',
        zone: zone,
        title: 'Verified tipster',
        headline: '71% win rate over 312 picks. Tactical reads on Botola '
            'and CAF Champions League — 3 calls a day, no noise.',
        cta: 'Follow',
        bg: '#0A141D',
        runningHours: 18,
        remainingHours: 30,
      ),
      _stand(
        n: 2,
        tipster: _tipsters[1],
        slot: 'hero_secondary',
        zone: zone,
        title: 'Legend division',
        headline: 'Ligue 1 Mobilis and Serie A. Every call published before '
            'the official line-up drops.',
        cta: 'See picks',
        bg: '#12242B',
        runningHours: 5,
        remainingHours: 67,
      ),
    ];
  }

  static Map<String, dynamic> _stand({
    required int n,
    required TipsterProfile tipster,
    required String slot,
    required String zone,
    required String title,
    required String headline,
    required String cta,
    required String bg,
    required int runningHours,
    required int remainingHours,
  }) {
    return <String, dynamic>{
      'id': _standId(n),
      'slot_code': slot,
      'zone': zone,
      'tipster_id': tipster.userId,
      'tipster_name': tipster.displayName,
      // null on purpose: this file is PURE DATA and must not import a
      // widget. `_StandAvatar` derives the DiceBear avatar from the name,
      // exactly like the chat views do — the widget owns the identity layer.
      'tipster_avatar': null,
      'creative': <String, dynamic>{
        // Advertiser-authored copy, NOT app chrome: in production a tipster
        // types this themselves, so it ships as a literal exactly like the
        // chat-message fixtures and is out of scope for LAW-27 parity.
        // English = primary language.
        'title': title,
        'headline': headline,
        'cta_text': cta,
        'cta_url': '',
        'bg_color': bg,
      },
      'starts_at':
          _now.subtract(Duration(hours: runningHours)).toIso8601String(),
      'ends_at': _now.add(Duration(hours: remainingHours)).toIso8601String(),
    };
  }

  // ── Salons ─────────────────────────────────────────────────────────────

  static final List<ChatRoom> _chatRooms = <ChatRoom>[
    ChatRoom(
      id: _roomId(1),
      type: 'general',
      scope: 'general_fr',
      isActive: true,
      isArchived: false,
      memberCount: 18432,
      maxMembers: 100000,
      createdAt: _at(-320, 10, 0),
      nameFr: 'Salon général',
      nameEn: 'General lounge',
      nameAr: 'الصالون العام',
    ),
    ChatRoom(
      id: _roomId(2),
      type: 'country',
      scope: 'country_MA',
      isActive: true,
      isArchived: false,
      memberCount: 9217,
      maxMembers: 100000,
      createdAt: _at(-318, 10, 0),
      nameFr: 'Maroc',
      nameEn: 'Morocco',
      nameAr: 'المغرب',
    ),
    ChatRoom(
      id: _roomId(3),
      type: 'league',
      scope: 'league_botola',
      isActive: true,
      isArchived: false,
      memberCount: 5487,
      maxMembers: 50000,
      createdAt: _at(-290, 10, 0),
      nameFr: 'Botola Pro',
      nameEn: 'Botola Pro',
      nameAr: 'البطولة الاحترافية',
    ),
    ChatRoom(
      id: _roomId(4),
      type: 'match',
      scope: 'match:${_matchId(1)}',
      isActive: true,
      isArchived: false,
      memberCount: 2314,
      maxMembers: 20000,
      createdAt: _minsAgo(240),
      matchId: _matchId(1),
      nameFr: 'Raja CA – Wydad AC',
      nameEn: 'Raja CA – Wydad AC',
      nameAr: 'الرجاء الرياضي – الوداد الرياضي',
    ),
    ChatRoom(
      id: _roomId(5),
      type: 'transverse',
      scope: 'lounge_tipsters',
      isActive: true,
      isArchived: false,
      memberCount: 842,
      maxMembers: 5000,
      createdAt: _at(-260, 10, 0),
      nameFr: 'Lounge Tipsters',
      nameEn: 'Tipsters lounge',
      nameAr: 'صالون الخبراء',
    ),
  ];

  /// 5 demo rooms: général FR, Maroc, Botola, salon du derby live, lounge.
  static List<ChatRoom> get chatRooms => List<ChatRoom>.unmodifiable(_chatRooms);

  /// The live-derby match room — the one worth screenshotting.
  static ChatRoom get derbyRoom => _chatRooms[3];

  static ChatMessage _msg({
    required int n,
    required String roomId,
    required int author,
    required String username,
    required String content,
    required int minutesAgo,
    String country = 'MA',
    String? role,
    String? club,
    Map<String, int> reactions = const <String, int>{},
    String type = 'text',
  }) {
    return ChatMessage(
      id: _msgId(n),
      roomId: roomId,
      userId: _userId(300 + author),
      content: content,
      type: type,
      isFlagged: false,
      isDeleted: false,
      createdAt: _minsAgo(minutesAgo),
      authorUsername: username,
      authorRole: role,
      authorCountry: country,
      authorClub: club,
      reactions: reactions,
    );
  }

  static final List<ChatMessage> _chatMessages = <ChatMessage>[
    // ── Salon du derby (live) ────────────────────────────────────────────
    _msg(
      n: 1,
      roomId: _roomId(4),
      author: 1,
      username: 'OussamaWAC',
      content: "Ambiance de folie au Mohammed V, on n'entend plus rien 🔥",
      minutesAgo: 78,
      club: 'Wydad AC',
      reactions: const <String, int>{'fire': 42, 'but': 8},
    ),
    _msg(
      n: 2,
      roomId: _roomId(4),
      author: 2,
      username: 'BilalCasa',
      content: 'الأجواء خيالية اليوم في الملعب 💚',
      minutesAgo: 74,
      club: 'Raja CA',
      reactions: const <String, int>{'fire': 27},
    ),
    _msg(
      n: 3,
      roomId: _roomId(4),
      author: 3,
      username: 'YassineTiki',
      content: 'Mon prono du soir : le Raja tient le nul, ils sont très '
          'solides derrière depuis 20 minutes.',
      minutesAgo: 66,
      role: 'verified_tipster',
      reactions: const <String, int>{'masterclass': 61, 'respect': 19},
    ),
    _msg(
      n: 4,
      roomId: _roomId(4),
      author: 1,
      username: 'OussamaWAC',
      content: 'Défi accepté 😤 je prends le Wydad, on va marquer en seconde '
          'période.',
      minutesAgo: 63,
      club: 'Wydad AC',
      reactions: const <String, int>{'wtf': 12, 'fire': 30},
    ),
    _msg(
      n: 5,
      roomId: _roomId(4),
      author: 4,
      username: 'IlyasRabat',
      content: 'البطولة ديالنا كتستاهل مشاهدة أكبر، هاد الديربي كيسوا 🙌',
      minutesAgo: 55,
      reactions: const <String, int>{'respect': 44},
    ),
    _msg(
      n: 6,
      roomId: _roomId(4),
      author: 5,
      username: 'MarwaTifo',
      content: 'Le tifo de la Curva est monumental, chapeau aux ultras 👏',
      minutesAgo: 48,
      country: 'DZ',
      reactions: const <String, int>{'fire': 88, 'respect': 25},
    ),
    _msg(
      n: 7,
      roomId: _roomId(4),
      author: 2,
      username: 'BilalCasa',
      content: 'قرار الحكم ما فهمتوش صراحة 😳',
      minutesAgo: 34,
      club: 'Raja CA',
      reactions: const <String, int>{'wtf': 53, 'rouge': 9},
    ),
    _msg(
      n: 8,
      roomId: _roomId(4),
      author: 6,
      username: 'HichamCasa',
      content: 'Égalisation !! 1-1, le stade explose ⚽',
      minutesAgo: 21,
      reactions: const <String, int>{'but': 156, 'fire': 71},
    ),

    // ── Salon général FR ─────────────────────────────────────────────────
    _msg(
      n: 9,
      roomId: _roomId(1),
      author: 7,
      username: 'SofiaTactique',
      content: 'Vinícius est intenable ce soir, le Real mène 2-1 au Bernabéu.',
      minutesAgo: 25,
      country: 'FR',
      role: 'verified_tipster',
      reactions: const <String, int>{'fire': 34},
    ),
    _msg(
      n: 10,
      roomId: _roomId(1),
      author: 8,
      username: 'LeoFromLondon',
      content: "Personne ne parle du pressing de Chelsea ? 2-0 à l'Emirates, "
          'ils étouffent Arsenal.',
      minutesAgo: 19,
      country: 'GB',
      reactions: const <String, int>{'masterclass': 28, 'fire': 11},
    ),
    _msg(
      n: 11,
      roomId: _roomId(1),
      author: 9,
      username: 'JulienDuNord',
      content: '3e prono validé d’affilée, ma série est intacte 🔥',
      minutesAgo: 14,
      country: 'FR',
      reactions: const <String, int>{'respect': 47, 'masterclass': 16},
    ),
    _msg(
      n: 12,
      roomId: _roomId(1),
      author: 10,
      username: 'NadaOranaise',
      content: 'بالتوفيق للجميع في توقعات اليوم 🙏',
      minutesAgo: 9,
      country: 'DZ',
      reactions: const <String, int>{'respect': 62},
    ),

    // ── Salon Maroc ──────────────────────────────────────────────────────
    _msg(
      n: 13,
      roomId: _roomId(2),
      author: 11,
      username: 'AmineBotola',
      content: 'Berkane a été énorme hier soir en seconde période, 2-0 sans '
          'trembler.',
      minutesAgo: 190,
      role: 'verified_tipster',
      reactions: const <String, int>{'masterclass': 39},
    ),
    _msg(
      n: 14,
      roomId: _roomId(2),
      author: 12,
      username: 'KarimBernabeu',
      content: 'AS FAR reçoit le Raja demain, ça va être un gros test 👀',
      minutesAgo: 120,
      reactions: const <String, int>{'fire': 21},
    ),

    // ── Lounge tipsters ──────────────────────────────────────────────────
    _msg(
      n: 15,
      roomId: _roomId(5),
      author: 3,
      username: 'YassineTiki',
      content: 'Rappel du salon : on argumente chaque prono, on respecte tout '
          'le monde, et on assume ses séries perdantes 🤜',
      minutesAgo: 300,
      role: 'verified_tipster',
      reactions: const <String, int>{'respect': 118, 'masterclass': 44},
    ),
  ];

  /// 15 demo messages spread across 4 of the 5 rooms, newest first.
  static List<ChatMessage> get chatMessages => List<ChatMessage>.unmodifiable(
        _chatMessages.toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
      );

  /// Messages of a given room, oldest first (chat list order).
  static List<ChatMessage> messagesForRoom(String roomId) =>
      List<ChatMessage>.unmodifiable(
        _chatMessages.where((m) => m.roomId == roomId).toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt)),
      );

  // ── Portefeuille ───────────────────────────────────────────────────────
  //
  // Ledger built forward from a starting balance so `balance_after` is exact.
  // Reasons are restricted to the values that have a `wallet.reason.*` i18n
  // key in fr/en/ar — an unlocalized reason would render a raw key on screen.

  static const int _openingBalance = 8000;

  static const List<({String reason, int amount, int minutesAgo})> _ledgerSeed =
      <({String reason, int amount, int minutesAgo})>[
    (reason: 'daily_login', amount: 50, minutesAgo: 5760),
    (reason: 'prediction_win', amount: 420, minutesAgo: 5410),
    (reason: 'pick_stake', amount: -150, minutesAgo: 4980),
    (reason: 'quiz_reward', amount: 120, minutesAgo: 4620),
    (reason: 'mission_reward', amount: 200, minutesAgo: 4310),
    (reason: 'cosmetic_purchase', amount: -1200, minutesAgo: 3950),
    (reason: 'prediction_win', amount: 680, minutesAgo: 3120),
    (reason: 'pick_stake', amount: -200, minutesAgo: 2870),
    (reason: 'streak_bonus', amount: 90, minutesAgo: 2440),
    (reason: 'coin_drop', amount: 35, minutesAgo: 1880),
    (reason: 'daily_login', amount: 75, minutesAgo: 1440),
    (reason: 'referral_reward', amount: 500, minutesAgo: 960),
    (reason: 'pick_stake', amount: -300, minutesAgo: 420),
    (reason: 'prediction_win', amount: 900, minutesAgo: 165),
    (reason: 'booster_purchase', amount: -450, minutesAgo: 48),
  ];

  static final List<CoinTransaction> _coinTransactions = _buildLedger();

  static List<CoinTransaction> _buildLedger() {
    var balance = _openingBalance;
    final rows = <CoinTransaction>[];
    for (var i = 0; i < _ledgerSeed.length; i++) {
      final seed = _ledgerSeed[i];
      balance += seed.amount;
      rows.add(
        CoinTransaction(
          id: _txId(i + 1),
          userId: demoUserId,
          amount: seed.amount,
          balanceAfter: balance,
          reason: seed.reason,
          createdAt: _minsAgo(seed.minutesAgo),
        ),
      );
    }
    return rows.reversed.toList(growable: false);
  }

  /// 15 ledger rows, newest first. `balanceAfter` is a real running total.
  static List<CoinTransaction> get coinTransactions =>
      List<CoinTransaction>.unmodifiable(_coinTransactions);

  /// Wallet balance == `balanceAfter` of the newest ledger row (8 770).
  static int get coinsBalance => _coinTransactions.first.balanceAfter;

  /// The raw `profiles` row, in the exact shape the realtime stream emits.
  /// Keys are the ones the UI actually reads (see the demo wiring map);
  /// `coins_balance` is derived so the ledger and the HUD can never disagree.
  static Map<String, dynamic> get profileRow => {
        'id': demoUserId,
        'username': demoUsername,
        'display_name': demoDisplayName,
        'avatar_url': null,
        'avatar_id': 'ultra_fan',
        'country_code': demoCountryCode,
        'division': demoDivision,
        'xp': demoXp,
        'role': 'member',
        'coins_balance': coinsBalance,
        'streak_days': dailyStreakDays,
        // Premium active in demo so the paywalled surfaces are visible
        // (an empty premium state hides half the profile).
        'premium_until':
            DateTime.now().add(const Duration(days: 23)).toIso8601String(),
        'referral_code': 'HICHAM-MA',
      };

  /// Server flags, demo values. Mirrors the seeded ones so the demo economy
  /// behaves like the real one. Three providers `await` a flag before they
  /// can render (wheel segments, wheel screen, shootout) — without these the
  /// games hang on a skeleton even when everything else is wired.
  static const Map<String, String> featureFlags = {
    'wheel_spin_cost': '100',
    'wheel_free_cooldown_hours': '72',
    'ad_wheel_extra_spin_cap': '2',
    'scratch_paid_cost': '200',
    'scratch_free_cooldown_hours': '12',
    'ad_scratch_skip_cooldown_cap': '1',
    'shootout_paid_cost': '50',
    'shootout_goal_reward': '75',
    'shootout_free_cap_per_day': '3',
    'ad_shootout_extra_shots': '2',
    'ad_reward_daily_cap': '8',
    'ad_reward_coins_base': '25',
    'ad_quest_double_cap': '3',
    'power_skip_ad_factor': '0.5',
    'double_down_cost': '150',
    'referral_reward_referrer_coins': '250',
    'referral_reward_referee_coins': '100',
    'daily_login_escalator':
        '{"day_1":10,"day_3":30,"day_7":80,"day_14":150,"day_30":200}',
  };

  /// Coins earned across the visible ledger window (credits only).
  static int get coinsEarnedWindow => _coinTransactions
      .where((t) => t.isCredit)
      .fold(0, (sum, t) => sum + t.amount);

  /// Coins spent across the visible ledger window (absolute value).
  static int get coinsSpentWindow => _coinTransactions
      .where((t) => !t.isCredit)
      .fold(0, (sum, t) => sum - t.amount);

  // ── Mining (Proof-of-Engagement) ───────────────────────────────────────
  //
  // Chain head == totalBlocksMined == the highest demo block height (137), and
  // the halving progress is exactly period − remaining.

  static const int _chainHeight = 137;

  static const MiningStats miningStats = MiningStats(
    totalBlocksMined: _chainHeight,
    totalCoinsMined: 4820,
    blocksLast24h: 6,
    blocksLast7d: 31,
  );

  /// Same figures as [miningStats] but with a fresh `lastMinedAt` anchored on
  /// the current session (42 min ago) — use this one on screen.
  static MiningStats get miningStatsLive => MiningStats(
        totalBlocksMined: miningStats.totalBlocksMined,
        totalCoinsMined: miningStats.totalCoinsMined,
        blocksLast24h: miningStats.blocksLast24h,
        blocksLast7d: miningStats.blocksLast7d,
        lastMinedAt: _minsAgo(42),
      );

  /// Epoch 0, +15% network boost from 3 confirmed referrals.
  /// `totalBlocksMined` (global) + `blocksToNextHalving` == `halvingPeriod`.
  static const MiningDashboard miningDashboard = MiningDashboard(
    networkBoost: 1.15,
    confirmedReferrals: 3,
    currentEpoch: 0,
    blocksToNextHalving: 936412,
    halvingPeriod: 1000000,
    currentGenesisReward: 50,
    nextGenesisReward: 25,
    totalBlocksMined: 63588,
  );

  static const List<({int height, String hash, String action, int reward})>
      _blockSeed = <({int height, String hash, String action, int reward})>[
    (
      height: 137,
      hash: '3ec19b16462a6122322d12b414537d059ee522a04b8b2aab3e956c45a2a376ea',
      action: 'pick_win',
      reward: 58,
    ),
    (
      height: 136,
      hash: '2c610ae5ccd8cecdc5b3fc320f468b22c4a8362d02a64c3884666f06df72928e',
      action: 'power_claim',
      reward: 24,
    ),
    (
      height: 135,
      hash: 'a93782a854ab04b1382e5dc64f242d98f080359314555b7331ad590261114637',
      action: 'wheel_spin',
      reward: 40,
    ),
    (
      height: 134,
      hash: '6e2adae305621a24624b728757ddfc2ab5583e0c07aa957f0cef3a78640ee6ea',
      action: 'quiz_completed',
      reward: 32,
    ),
    (
      height: 133,
      hash: '9b9fe309f4d2b6418bc4e05ca1d8200eaa407b010db3cc11f47f0fc84fa64213',
      action: 'shootout_goal',
      reward: 18,
    ),
    (
      height: 132,
      hash: '54b2c38f7be354551094b925ad38631a7bb968027dff83885efd31816f01c4d0',
      action: 'daily_login',
      reward: 12,
    ),
    (
      height: 131,
      hash: '7876a45ade4cb6f3b3bea9399fb3139ba144644b1e0887cb1f91e82111d43d5a',
      action: 'network_boost',
      reward: 26,
    ),
    (
      height: 130,
      hash: 'aa070cf31a56badb2cabf583ca8ec8270fa826b6f68bf8fcbd917a36b5de57dc',
      action: 'scratch_reveal',
      reward: 15,
    ),
  ];

  /// The 8 most recent mined blocks, height-descending. The first 6 land
  /// inside the trailing 24h window declared by [miningStats].
  static List<MiningBlock> get miningBlocks => List<MiningBlock>.unmodifiable(
        _blockSeed.indexed.map(
          (e) => MiningBlock(
            blockHeight: e.$2.height,
            blockHash: e.$2.hash,
            actionType: e.$2.action,
            rewardCoins: e.$2.reward,
            multiplier: 1.15,
            minedAt: _minsAgo(42 + e.$1 * 195),
          ),
        ),
      );

  // ── Mini-jeux ──────────────────────────────────────────────────────────

  /// 2 of the 3 daily free shots left; 41% conversion lifetime.
  static ShootoutStats get shootoutStats => ShootoutStats(
        freeShotsToday: 2,
        totalShotsLifetime: 148,
        totalGoalsLifetime: 61,
      );

  /// Consecutive days the demo user has claimed the daily reward.
  static const int dailyStreakDays = 12;

  /// Free wheel spins remaining today (out of 1 free + ad-unlocked).
  static const int wheelSpinsLeft = 1;

  /// Correct answers on the last quiz run, out of 5.
  static const int quizLastScore = 4;

  // ── MISSIONS & QUIZ ────────────────────────────────────────────────
  //
  // Raw `Map` rows, in the exact shape `get_missions_with_progress_v2`
  // returns — the Games hub reads these keys directly and HARD-casts four
  // of them (`is_completed`/`coins_claimed` as bool, `progress`/`target`
  // as int, missions_views.dart:213-216). A nullable or missing key there
  // throws at build time, so every row below carries all four.
  //
  // Titles come through `getLocalizedName(mission, 'name')`, hence the
  // `name_{fr,en,ar}` triplets. Copy follows the S101 lexicon: « prono »,
  // « défi », « série » — never a gambling term (LAW-13).
  static List<Map<String, dynamic>> get missions => [
        _mission(
          id: 'm-daily-pick',
          code: 'daily_pick',
          period: 'daily',
          fr: 'Pose ton prono du jour',
          en: 'Make your daily pick',
          ar: 'ضع توقعك اليومي',
          descFr: 'Un pronostic suffit pour valider la journée.',
          descEn: 'One prediction is enough to bank the day.',
          descAr: 'توقع واحد يكفي لإتمام اليوم.',
          progress: 1,
          target: 1,
          coins: 50,
          xp: 20,
          done: true,
          claimed: true,
        ),
        _mission(
          id: 'm-daily-three',
          code: 'daily_three_picks',
          period: 'daily',
          fr: 'Triple menace',
          en: 'Triple threat',
          ar: 'ثلاثية',
          descFr: 'Pose 3 pronos aujourd\'hui.',
          descEn: 'Place 3 predictions today.',
          descAr: 'ضع 3 توقعات اليوم.',
          progress: 2,
          target: 3,
          coins: 120,
          xp: 40,
        ),
        _mission(
          id: 'm-daily-power',
          code: 'daily_power',
          period: 'daily',
          fr: 'Charge un créneau POWER',
          en: 'Charge a POWER slot',
          ar: 'اشحن خانة الطاقة',
          descFr: 'Récupère ta récolte du jour.',
          descEn: 'Collect today\'s harvest.',
          descAr: 'اجمع حصاد اليوم.',
          progress: 2,
          target: 3,
          coins: 80,
          xp: 25,
        ),
        _mission(
          id: 'm-daily-game',
          code: 'daily_minigame',
          period: 'daily',
          fr: 'Tente ta chance à l\'Arène',
          en: 'Play one Arena game',
          ar: 'العب لعبة في الحلبة',
          descFr: 'Roue, scratch ou tir au but.',
          descEn: 'Wheel, scratch or shootout.',
          descAr: 'العجلة أو البطاقة أو التسديد.',
          progress: 1,
          target: 1,
          coins: 40,
          xp: 15,
          done: true,
        ),
        _mission(
          id: 'm-week-streak',
          code: 'weekly_streak',
          period: 'weekly',
          fr: 'Série de 7 jours',
          en: '7-day streak',
          ar: 'سلسلة 7 أيام',
          descFr: 'Reviens chaque jour de la semaine.',
          descEn: 'Come back every day this week.',
          descAr: 'عد كل يوم هذا الأسبوع.',
          progress: 5,
          target: 7,
          coins: 300,
          xp: 120,
        ),
        _mission(
          id: 'm-week-wins',
          code: 'weekly_wins',
          period: 'weekly',
          fr: 'Gagne 5 pronos',
          en: 'Win 5 predictions',
          ar: 'اربح 5 توقعات',
          descFr: 'La justesse paie plus que le volume.',
          descEn: 'Being right pays more than playing more.',
          descAr: 'الدقة تُكافأ أكثر من الكثرة.',
          progress: 3,
          target: 5,
          coins: 400,
          xp: 180,
          doubled: true,
        ),
        _mission(
          id: 'm-week-social',
          code: 'weekly_social',
          period: 'weekly',
          fr: 'Fais vivre un salon',
          en: 'Liven up a room',
          ar: 'أنعش غرفة',
          descFr: 'Poste 10 messages dans les salons.',
          descEn: 'Post 10 messages in the rooms.',
          descAr: 'انشر 10 رسائل في الغرف.',
          progress: 10,
          target: 10,
          coins: 150,
          xp: 60,
          done: true,
        ),
      ];

  static Map<String, dynamic> _mission({
    required String id,
    required String code,
    required String period,
    required String fr,
    required String en,
    required String ar,
    required String descFr,
    required String descEn,
    required String descAr,
    required int progress,
    required int target,
    required int coins,
    required int xp,
    bool done = false,
    bool claimed = false,
    bool doubled = false,
  }) =>
      {
        'id': id,
        'code': code,
        'period_key': period,
        'name_fr': fr,
        'name_en': en,
        'name_ar': ar,
        'description_fr': descFr,
        'description_en': descEn,
        'description_ar': descAr,
        'progress': progress,
        'target': target,
        'reward_coins': coins,
        'reward_xp': xp,
        'is_completed': done,
        'coins_claimed': claimed,
        'reward_doubled': doubled,
      };

  /// Quizzes for the Games hub. `quiz_answers` mirrors the join the UI reads
  /// to show a past score; an empty list means "not played yet".
  /// Active quizzes. KEY SHAPE: the `quizzes` table uses `title_*`
  /// (0026_seed_engagement.sql), NOT `name_*` like `missions` — and
  /// `_QuizCardUhd` reads `getLocalizedName(quiz, 'title')`. Getting this
  /// wrong renders a card with a BLANK title, silently.
  static List<Map<String, dynamic>> get quizzes => [
        {
          'id': 'q-derby',
          'title_fr': 'Spécial Derby de Casa',
          'title_en': 'Casablanca Derby special',
          'title_ar': 'خاص ديربي الدار البيضاء',
          'reward_perfect_coins': 200,
          'quiz_answers': const <Map<String, dynamic>>[],
        },
        {
          'id': 'q-botola',
          'title_fr': 'Botola Pro — les bases',
          'title_en': 'Botola Pro — the basics',
          'title_ar': 'البطولة الاحترافية — الأساسيات',
          'reward_perfect_coins': 150,
          'quiz_answers': const [
            {'score': 4, 'max_score': 5},
          ],
        },
        {
          'id': 'q-ucl',
          'title_fr': 'Ligue des Champions',
          'title_en': 'Champions League',
          'title_ar': 'دوري الأبطال',
          'reward_perfect_coins': 250,
          'quiz_answers': const <Map<String, dynamic>>[],
        },
      ];
}
