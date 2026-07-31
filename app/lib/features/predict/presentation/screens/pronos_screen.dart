import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/branding/club_brand_colors.dart';
import 'package:rivala/core/models/match.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/utils/localization_ext.dart';
import 'package:rivala/features/home/data/matches_repository.dart';
import 'package:rivala/features/predict/data/prediction_repository.dart';
import 'package:rivala/features/predict/presentation/widgets/prediction_sheet.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/primitives/team_crest.dart';
import 'package:rivala/shared/widgets/arena_scaffold.dart';
import 'package:rivala/shared/widgets/empty_state_widget.dart';
import 'package:rivala/shared/widgets/error_state_widget.dart';
import 'package:rivala/shared/widgets/shimmer_card.dart';
import 'package:rivala/shared/primitives/pressable.dart';

/// S120 — LE HUB PRONOS. Le cœur du produit, qui n'existait pas.
///
/// L'onglet 1 de la nav était libellé « Picks » et rendait la liste des
/// **Experts** (`app_router.dart` → `/explore` → `TipstersScreen`). Aucun
/// écran de pronostics n'existait nulle part dans l'app : la décision S116
/// (barre plate `Accueil · Pronos · Jeux · Social · Profil`) avait été
/// appliquée à la barre — en S119, par moi — et jamais au routage. Une app
/// de pronostics dont la boucle centrale n'a pas de destination.
///
/// Implémenté d'après `docs/RIVALA_S116_PRONOS_SCREEN_SPEC.md`, lui-même
/// issu d'une recherche sourcée (Sofascore, Material 3, Super6/Superbru) :
///   • rail de 7 jours ancré sur aujourd'hui ;
///   • filtres à 3 états `Suivis | Tout | Live` — surtout PAS la matrice
///     Sofascore, iningérable en solo ;
///   • en-têtes de compétition collants ;
///   • rangées de 64 px en **pile verticale** (le triptyque crest-score-crest
///     est réservé au détail : la pile double la densité) ;
///   • gain estimé en coins, **jamais une cote** (LAW-13).
class PronosScreen extends ConsumerStatefulWidget {
  const PronosScreen({super.key, this.clock});

  /// Source de l'instant courant, injectable.
  ///
  /// S120 — l'écran lisait `DateTime.now()` à trois endroits (le jour
  /// sélectionné, le rail de sept jours, l'urgence de fermeture). Un golden
  /// de cet écran rendait donc « aujourd'hui » et échouait dès le lendemain :
  /// le premier a cassé à la bascule de minuit, au milieu d'une session.
  /// Un test qui ne tient pas jusqu'à demain ne protège rien.
  ///
  /// En production le défaut est `DateTime.now` — rien ne change.
  final DateTime Function()? clock;

  DateTime get _now => (clock ?? DateTime.now)();

  @override
  ConsumerState<PronosScreen> createState() => _PronosScreenState();
}

enum _Filter { followed, all, live }

class _PronosScreenState extends ConsumerState<PronosScreen> {
  _Filter _filter = _Filter.all;
  late DateTime _day;

  @override
  void initState() {
    super.initState();
    final n = widget._now;
    _day = DateTime(n.year, n.month, n.day);
  }

  @override
  Widget build(BuildContext context) {
    final upcoming = ref.watch(upcomingMatchesProvider);
    final live = ref.watch(liveMatchesProvider);

    return ArenaScaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _Header(onSearch: () => context.push('/search')),
            _DateRail(
              selected: _day,
              now: widget._now,
              onSelect: (d) => setState(() => _day = d),
            ),
            _FilterBar(
              value: _filter,
              onChange: (f) => setState(() => _filter = f),
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                backgroundColor: AppColors.surface2,
                onRefresh: () async {
                  ref
                    ..invalidate(upcomingMatchesProvider)
                    ..invalidate(liveMatchesProvider);
                },
                child: _body(upcoming, live),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(
    AsyncValue<List<RivalaMatch>> upcoming,
    AsyncValue<List<RivalaMatch>> live,
  ) {
    if (upcoming.isLoading && live.isLoading) {
      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: 5,
        itemBuilder: (_, __) => const Padding(
          padding: EdgeInsets.only(bottom: 10),
          child: ShimmerCard(height: 64),
        ),
      );
    }
    if (upcoming.hasError && live.hasError) {
      return Center(
        child: ErrorStateWidget.network(
          onRetry: () => ref
            ..invalidate(upcomingMatchesProvider)
            ..invalidate(liveMatchesProvider),
        ),
      );
    }

    final all = <RivalaMatch>[
      ...live.valueOrNull ?? const <RivalaMatch>[],
      ...upcoming.valueOrNull ?? const <RivalaMatch>[],
    ];
    final shown = _apply(all);

    if (shown.isEmpty) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: 420,
          child: EmptyStateWidget(
            icon: Icons.sports_soccer_outlined,
            title: 'pronos.empty_title'.tr(),
            subtitle: 'pronos.empty_subtitle'.tr(),
          ),
        ),
      );
    }

    // Regroupement par compétition, dans l'ordre d'apparition : le live
    // remonte donc naturellement en tête.
    final groups = <String, List<RivalaMatch>>{};
    for (final m in shown) {
      final league = context.getLocalizedLeagueName(m);
      groups.putIfAbsent(league.isEmpty ? '—' : league, () => <RivalaMatch>[])
          .add(m);
    }

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: <Widget>[
        for (final entry in groups.entries) ...<Widget>[
          SliverPersistentHeader(
            pinned: true,
            delegate: _LeagueHeader(entry.key),
          ),
          SliverList.builder(
            itemCount: entry.value.length,
            itemBuilder: (context, i) => _MatchRow(
              match: entry.value[i],
              now: widget._now,
              onTap: () => context.push('/match/${entry.value[i].id}'),
            ),
          ),
        ],
        const SliverPadding(padding: EdgeInsets.only(bottom: 140)),
      ],
    );
  }

  List<RivalaMatch> _apply(List<RivalaMatch> src) {
    final sameDay = src.where((m) {
      if (m.isLive) return true; // le live traverse le rail de dates
      final k = m.kickoffAt.toLocal();
      return k.year == _day.year && k.month == _day.month && k.day == _day.day;
    }).toList();

    return switch (_filter) {
      _Filter.live => sameDay.where((m) => m.isLive).toList(),
      // `Suivis` s'appuiera sur `is_followed` quand la table existera ;
      // en attendant on montre les derbies, qui sont le proxy honnête de
      // « ce qui compte » — plutôt qu'une liste vide qui ferait croire à
      // un bug (LAW-28 : ne jamais afficher de faux, ne jamais mentir non
      // plus par omission).
      _Filter.followed => sameDay.where((m) => m.isDerby).toList(),
      _Filter.all => sameDay,
    };
  }
}

// ─── Chrome ────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  const _Header({required this.onSearch});
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 4),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              'nav.picks'.tr(),
              style: BrandTypography.display(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          IconButton(
            onPressed: onSearch,
            icon: const Icon(Icons.search, color: AppColors.mutedForeground),
            tooltip: 'common.search'.tr(),
          ),
        ],
      ),
    );
  }
}

/// Rail de 7 jours ancré sur aujourd'hui (spec : 48 px).
class _DateRail extends StatelessWidget {
  const _DateRail({
    required this.selected,
    required this.now,
    required this.onSelect,
  });

  final DateTime selected;
  final DateTime now;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final today = DateTime(now.year, now.month, now.day);
    final days = <DateTime>[
      for (var i = -1; i <= 5; i++) today.add(Duration(days: i)),
    ];

    return SizedBox(
      height: 52,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.only(start: 12, end: 12),
        itemCount: days.length,
        itemBuilder: (context, i) {
          final d = days[i];
          final isSel = d == selected;
          final isToday = d == today;
          return GestureDetector(
            onTap: () => onSelect(d),
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 54,
              margin: const EdgeInsetsDirectional.only(end: 6),
              decoration: BoxDecoration(
                color: isSel
                    ? AppColors.primary.withValues(alpha: 0.15)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSel ? AppColors.primary : Colors.transparent,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    DateFormat.E(context.locale.toLanguageTag())
                        .format(d)
                        .toUpperCase(),
                    style: BrandTypography.mono(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: isSel
                          ? AppColors.primary
                          : AppColors.mutedForeground,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 2),
                  // Les chiffres restent LTR même en arabe (SPECS §8).
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '${d.day}',
                      style: BrandTypography.speed(
                        fontSize: 15,
                        color: isSel
                            ? AppColors.foreground
                            : AppColors.secondaryForeground,
                      ),
                    ),
                  ),
                  if (isToday)
                    Container(
                      width: 4,
                      height: 4,
                      margin: const EdgeInsets.only(top: 2),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// `Suivis | Tout | Live` — trois états, aucune feuille de filtres.
class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.value, required this.onChange});

  final _Filter value;
  final ValueChanged<_Filter> onChange;

  @override
  Widget build(BuildContext context) {
    const items = <(_Filter, String)>[
      (_Filter.followed, 'pronos.filter_followed'),
      (_Filter.all, 'pronos.filter_all'),
      (_Filter.live, 'pronos.filter_live'),
    ];

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 16, 8),
      // `Wrap` et non `Row` : trois libellés traduits n'ont pas la même
      // longueur en anglais, en français et en arabe. Une `Row` déborde et
      // peint la zébrure jaune ; un `Wrap` passe à la ligne. Le coût est nul
      // et le débordement devient impossible, quelle que soit la langue.
      child: Wrap(
        children: <Widget>[
          for (final (f, key) in items)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8, bottom: 6),
              // Petite cible → on descend à .94, dans la plage .92-.97 de la
              // spec : sur une puce, .97 ne se voit pas.
              child: Pressable(
                onTap: () => onChange(f),
                scale: 0.94,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: value == f
                        ? AppColors.primary.withValues(alpha: 0.15)
                        : Colors.white.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: value == f ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Text(
                    key.tr(),
                    style: BrandTypography.mono(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: value == f
                          ? AppColors.primary
                          : AppColors.mutedForeground,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LeagueHeader extends SliverPersistentHeaderDelegate {
  _LeagueHeader(this.label);
  final String label;

  static const double _height = 36;

  @override
  double get minExtent => _height;
  @override
  double get maxExtent => _height;

  @override
  Widget build(BuildContext context, double shrink, bool overlaps) {
    // Le `SizedBox` n'est pas décoratif. `layoutChild` passe [maxExtent]
    // comme hauteur MAXIMALE, pas comme hauteur imposée : sans lui, la
    // colonne Padding(10+6) + texte 11px se contentait de 33 px alors que
    // le délégué en annonçait 36. Flutter calcule alors
    // `paintExtent = min(childExtent, …) = 33` mais
    // `layoutExtent = maxExtent - scrollOffset = 36`, et casse sur
    // `SliverGeometry.debugAssertIsValid` — puis sur un `null check` dans
    // le viewport pendant le paint. L'écran ne rendait pas.
    return SizedBox(
      height: _height,
      child: ColoredBox(
        color: AppColors.background,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 6),
          child: Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: BrandTypography.mono(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.mutedForeground,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(_LeagueHeader old) => old.label != label;
}

// ─── La rangée de 64 px ────────────────────────────────────────────────────

class _MatchRow extends ConsumerWidget {
  const _MatchRow({
    required this.match,
    required this.now,
    required this.onTap,
  });

  final RivalaMatch match;

  /// Instant courant, propagé depuis l'écran (cf. [PronosScreen.clock]).
  final DateTime now;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Le prono du joueur sur ce match, s'il existe : il pilote le liseré
    // gauche et la puce d'état.
    final mine = ref.watch(myPredictionHistoryProvider).valueOrNull?.firstWhere(
          (p) => p['match_id'] == match.id,
          orElse: () => const <String, dynamic>{},
        );
    final hasPick = mine != null && mine.isNotEmpty;

    // La rangée la plus vue du produit (SPECS §5). Échelle .98 et non .97 :
    // sur une bande de 64 px pleine largeur, un enfoncement de 3 % se lit
    // comme un tressaillement — la surface est trop grande pour ça.
    return Pressable(
      onTap: onTap,
      scale: 0.98,
      child: Container(
        height: 64,
        padding: const EdgeInsetsDirectional.only(start: 13, end: 16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppColors.surface3, width: 0.5),
            // Liseré gauche 3 px teal quand le match est pronostiqué.
            left: BorderSide(
              color: hasPick ? AppColors.primary : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Row(
          children: <Widget>[
            SizedBox(width: 45, child: _Rail(match: match)),
            Expanded(child: _Teams(match: match)),
            _Trailing(
              match: match,
              now: now,
              mine: hasPick ? mine : const <String, dynamic>{},
            ),
          ],
        ),
      ),
    );
  }
}

/// Rail gauche : heure à venir · minute live pulsée · `FT` terminé.
class _Rail extends StatelessWidget {
  const _Rail({required this.match});
  final RivalaMatch match;

  @override
  Widget build(BuildContext context) {
    if (match.isFinished) {
      return Text(
        'FT',
        style: BrandTypography.mono(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.mutedForeground.withValues(alpha: 0.7),
        ),
      );
    }
    if (match.isLive) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppColors.loss,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              "${match.minute ?? 0}'",
              style: BrandTypography.mono(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      );
    }
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text(
        DateFormat.Hm().format(match.kickoffAt.toLocal()),
        style: BrandTypography.mono(
          fontSize: 13,
          color: AppColors.secondaryForeground,
        ),
      ),
    );
  }
}

/// Monogramme de repli quand le crest CDN n'a pas (encore) chargé.
/// Les logos de club ne sont JAMAIS embarqués — trademark (doctrine S92).
String _monogram(String name) {
  final words = name.split(' ').where((w) => w.isNotEmpty).toList();
  if (words.isEmpty) return '?';
  if (words.length == 1) {
    return words.first.substring(0, words.first.length.clamp(0, 3)).toUpperCase();
  }
  return (words[0][0] + words[1][0]).toUpperCase();
}

/// Les deux équipes EMPILÉES — c'est ce qui double la densité par rapport
/// au triptyque, réservé au détail du match.
class _Teams extends StatelessWidget {
  const _Teams({required this.match});
  final RivalaMatch match;

  @override
  Widget build(BuildContext context) {
    Widget line(String name, String? logo, int? score) => Row(
          children: <Widget>[
            TeamCrest(
              code: _monogram(name),
              primaryColor: clubBrandFor(name)?.primary ?? AppColors.primary,
              secondaryColor: clubBrandFor(name)?.secondary,
              teamName: name,
              logoUrl: logo,
              size: 20,
              showHalo: false,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: BrandTypography.body(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.foreground,
                ),
              ),
            ),
            if (score != null)
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  '$score',
                  style: BrandTypography.speed(
                    fontSize: 13,
                    color: AppColors.foreground,
                  ),
                ),
              ),
          ],
        );

    final showScore = match.isLive || match.isFinished;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        line(
          context.getLocalizedHomeTeamName(match),
          match.homeTeamLogo,
          showScore ? match.homeScore : null,
        ),
        const SizedBox(height: 4),
        line(
          context.getLocalizedAwayTeamName(match),
          match.awayTeamLogo,
          showScore ? match.awayScore : null,
        ),
      ],
    );
  }
}

/// Gain estimé en coins + puce d'état. **Jamais une cote** (LAW-13).
class _Trailing extends StatelessWidget {
  const _Trailing({
    required this.match,
    required this.now,
    required this.mine,
  });

  final RivalaMatch match;

  /// Instant courant, propagé depuis l'écran pour rester déterministe.
  final DateTime now;

  /// La ligne de prono du joueur sur ce match, vide s'il n'en a pas.
  final Map<String, dynamic> mine;

  @override
  Widget build(BuildContext context) {
    // Trois paliers d'urgence (spec) : au-delà de 60 min on ne montre rien,
    // un compte à rebours permanent est un dark pattern.
    final hasPick = mine.isNotEmpty;
    final minutes = match.kickoffAt.difference(now).inMinutes;
    final closingSoon = !match.isLive &&
        !match.isFinished &&
        minutes > 0 &&
        minutes <= 60;

    // S120 — la puce disait « Ton prono » sans dire LEQUEL. La spec §5 en
    // demande quatre états, et deux portent la valeur : `Toi 2-1` en teal
    // tant que c'est ouvert, `2-1 ✓` en graphite une fois réglé. Un joueur
    // qui scanne sa liste veut relire son pari, pas qu'on lui confirme
    // qu'il en a fait un.
    if (hasPick) {
      final pick = _readPick(mine['pick_value']);
      final settled = mine['outcome'] is String &&
          (mine['outcome'] as String).isNotEmpty &&
          mine['outcome'] != 'pending';
      if (settled) {
        return _Chip(
          label: pick.isEmpty
              ? 'pronos.chip_settled'.tr()
              : 'pronos.chip_settled_value'.tr(namedArgs: {'pick': pick}),
          color: AppColors.mutedForeground,
        );
      }
      return _Chip(
        label: pick.isEmpty
            ? 'pronos.chip_yours'.tr()
            : 'pronos.chip_yours_value'.tr(namedArgs: {'pick': pick}),
        color: AppColors.primary,
      );
    }
    if (closingSoon) {
      return _Chip(
        label: minutes <= 15
            ? 'pronos.chip_closes_in'.tr(namedArgs: {'n': '$minutes'})
            : 'pronos.chip_closes_at'.tr(namedArgs: {
                'time': DateFormat.Hm().format(match.kickoffAt.toLocal()),
              }),
        color: AppColors.warning,
      );
    }
    if (match.isFinished) return const SizedBox.shrink();

    // L'affordance par défaut, c'est le gain doré — pas un bouton.
    return _GainHint(match: match);
  }
}

/// `pick_value` est du **jsonb** côté Postgres : selon le type de prono il
/// arrive comme une chaîne (« 1 »/« X »/« 2 ») ou comme un objet
/// (`{side: home}`, `{score: "2-1"}`). Le rail d'accueil s'était fait avoir
/// en le castant en `String?` — TypeError en prod sur chaque prono actif.
/// Même lecture défensive ici.
String _readPick(Object? raw) {
  if (raw is String) return raw;
  if (raw is Map) {
    final m = raw.cast<String, dynamic>();
    final score = m['score'];
    if (score is String && score.isNotEmpty) return score;
    final side = m['side'] ?? m['selection'] ?? m['outcome'];
    if (side is String && side.isNotEmpty) {
      // Seuls 1/X/2 et un score se lisent SEULS. `side` porte aussi
      // d'autres marchés (`yes`/`no` pour les deux-marquent, `over`/
      // `under` pour les totaux) : affichés sans leur marché ils donnent
      // « Toi yes », qui ne veut rien dire. Dans ce cas on retombe sur la
      // puce générique — mieux vaut moins d'information que de la
      // pseudo-information.
      return switch (side) {
        'home' => '1',
        'draw' => 'X',
        'away' => '2',
        _ => '',
      };
    }
  }
  return '';
}

/// S120 R2 — le geste central du produit avait un écran, pas de porte.
///
/// La feuille de prono (`showPredictionSheet`) existait déjà, complète, et
/// n'était ouverte que depuis la carte Derby et la fiche d'un match. Depuis
/// le hub Pronos — l'écran fait POUR pronostiquer — un tap poussait vers la
/// fiche du match : deux écrans pour un geste qui doit en coûter un.
///
/// La rangée entière garde sa destination (la fiche, pour lire les stats) ;
/// c'est ce coin doré qui engage. Le tap ne remonte donc pas à la rangée —
/// d'où le `GestureDetector` local plutôt qu'un `onTap` transmis.
class _GainHint extends StatelessWidget {
  const _GainHint({required this.match});

  final RivalaMatch match;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => showPredictionSheet(context, match: match),
      behavior: HitTestBehavior.opaque,
      child: Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const Icon(Icons.bolt_rounded, size: 13, color: AppColors.goldBrand),
        const SizedBox(width: 3),
        Text(
          'pronos.play'.tr(),
          style: BrandTypography.mono(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: AppColors.goldBrand,
            letterSpacing: 0.5,
          ),
        ),
      ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: BrandTypography.mono(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
