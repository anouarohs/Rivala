import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/theme/rivala_tokens.dart';
import 'package:rivala/features/missions/data/missions_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/dopamine/haptic.dart';
import 'package:rivala/shared/primitives/v4_glass.dart';

/// S119 — la rangée « accès rapide » de l'accueil (SPECS.md §10).
///
/// Cinq bulles de verre sous le header, tout à **1 tap** : Tipsters (anneau or)
/// · Classement · Quêtes (pastille) · Roue (mini-roue qui tourne) · Jeux.
/// C'est la section n°1 du proto et elle était purement absente de l'app
/// (`docs/RIVALA_S119_V4_MATERIAL_SPEC.md` §3, ligne « Rangée bulles ❌ »).
///
/// Le matériau n'est pas réinventé : chaque bulle est un [V4GlassSurface] avec
/// la recette [V4Glass.bubble] mesurée au `getComputedStyle` sur le prototype
/// (`rgba(13,24,34,.55)` · blur 18 saturate 1.6 · ronde · ombre portée).
/// **Ne jamais remplacer par un `BackdropFilter` nu** : sans la saturation le
/// verre vire au gris — c'est exactement le rendu terne rejeté par le founder.
///
/// Géométrie relevée sur `rivalaClaudeDesign4.0/Rivala App V3.dc.html:75-107` :
/// item 62 de large · bulle 54 + 1px de bordure = **56** de boîte · gap 11 ·
/// libellé Inter 8-9 à 5px sous la bulle · press-scale .92 (SPECS §10).
class QuickAccessRow extends ConsumerWidget {
  const QuickAccessRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Pastille : nombre de quêtes terminées mais pas encore réclamées — la
    // seule notification qui vaut un point rouge (il y a des coins à prendre).
    // `.value` plutôt que `when` : en chargement/erreur la pastille se tait,
    // elle ne clignote pas pour rien.
    final missions = ref.watch(missionsWithProgressProvider).value;
    final claimable = missions == null
        ? 0
        : missions
            .where(
              (m) => m['is_completed'] == true && m['coins_claimed'] != true,
            )
            .length;

    final bubbles = <Widget>[
      // Tipsters — anneau OR : c'est le rôle vérifié, pas une couleur d'humeur.
      _QuickBubble(
        label: 'home.quick_access.tipsters'.tr(),
        route: '/explore',
        borderColor: AppColors.roleTipster.withValues(alpha: 0.55),
        glyph: SvgPicture.asset(
          _kTipsterAvatarAsset,
          width: 40,
          height: 40,
        ),
        // Le sceau « tipster vérifié » déborde la bulle, comme dans le proto :
        // il vit donc DANS la pile extérieure, pas sous le clip du verre.
        cornerGlyph: SvgPicture.asset(
          _kTipsterVerifiedAsset,
          width: 16,
          height: 16,
        ),
      ),
      // Classement — barres OR : l'or, c'est la valeur et le podium.
      const _QuickBubbleIcon(
        labelKey: 'home.quick_access.leaderboard',
        route: '/leaderboard',
        icon: Icons.leaderboard_rounded,
        iconColor: AppColors.goldBrand,
      ),
      // Quêtes — flamme + pastille teal. Bordure par défaut (blanc .12) :
      // le violet reste réservé à la roue et à la division Ultra.
      _QuickBubble(
        label: 'home.quick_access.quests'.tr(),
        route: '/missions',
        badgeCount: claimable,
        glyph: SvgPicture.asset(_kFlameAsset, width: 24, height: 24),
      ),
      // Roue — le seul violet autorisé ici (doctrine : Ultra + roue).
      _QuickBubble(
        label: 'home.quick_access.wheel'.tr(),
        route: '/missions/wheel',
        borderColor: AppColors.neonPurple.withValues(alpha: 0.40),
        glyph: const _MiniWheel(size: 38),
      ),
      // Jeux — le ballon mène au tir au but, comme `goShootout` dans le proto.
      _QuickBubble(
        label: 'home.quick_access.games'.tr(),
        route: '/missions/shootout',
        borderColor: AppColors.primary.withValues(alpha: 0.35),
        glyph: SvgPicture.asset(_kBallAsset, width: 30, height: 30),
      ),
    ];

    return Padding(
      // 13px sous le header (proto) — 4 sont repris en padding interne pour
      // laisser respirer la pastille qui déborde de 2px.
      padding: const EdgeInsets.only(top: 9),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          const double side = 16;
          final available = constraints.maxWidth - side * 2;

          // Ça rentre : rangée fixe à gouttières égales, bornées 6→16 pour
          // qu'elle ne se disloque pas sur tablette (au-delà, elle se centre).
          // Ça ne rentre pas (petit écran, gros texte) : on scrolle comme le
          // proto (`overflow-x:auto`) plutôt que d'écraser les libellés.
          const minRow = _kItemWidth * 5 + 6 * 4;
          const maxRow = _kItemWidth * 5 + 16 * 4;
          if (available >= minRow) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: side, vertical: 4),
              child: Center(
                child: SizedBox(
                  width: available > maxRow ? maxRow : available,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: bubbles,
                  ),
                ),
              ),
            );
          }

          final spaced = <Widget>[];
          for (var i = 0; i < bubbles.length; i++) {
            if (i > 0) {
              spaced.add(const SizedBox(width: _kGap));
            }
            spaced.add(bubbles[i]);
          }
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(side, 4, side, 4),
            child: Row(children: spaced),
          );
        },
      ),
    );
  }
}

// ── Géométrie (proto `Rivala App V3.dc.html:75-107`) ────────────────────────

/// Boîte de la bulle : 54 de contenu + 1px de bordure de chaque côté.
const double _kBubbleSize = 56;

/// Largeur de la colonne (bulle centrée + son micro-libellé).
const double _kItemWidth = 62;

/// Gouttière entre deux colonnes.
const double _kGap = 11;

/// Enfoncement au doigt — SPECS §10 « press feedback universel ».
const double _kPressScale = 0.92;

// ── Assets (tous déjà embarqués, cf. pubspec `assets/` §) ───────────────────

const String _kTipsterAvatarAsset = 'assets/avatars/v2/avatar_crown.svg';
const String _kTipsterVerifiedAsset =
    'assets/badges/v2/badge_tipster_verified.svg';
const String _kFlameAsset = 'assets/fx/flame_2.svg';
const String _kBallAsset = 'assets/game/ball.svg';
const String _kWheelFrameAsset = 'assets/wheel/v2/wheel_frame.svg';
const String _kWheelHubAsset = 'assets/wheel/v2/wheel_hub.svg';

/// Variante « glyphe Material » de [_QuickBubble] — juste un raccourci pour
/// garder la liste ci-dessus lisible, et surtout `const`.
class _QuickBubbleIcon extends StatelessWidget {
  const _QuickBubbleIcon({
    required this.labelKey,
    required this.route,
    required this.icon,
    required this.iconColor,
  });

  final String labelKey;
  final String route;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return _QuickBubble(
      label: labelKey.tr(),
      route: route,
      glyph: Icon(icon, size: 24, color: iconColor),
    );
  }
}

/// Une bulle : verre v4 rond + glyphe centré + micro-libellé, le tout tappable
/// avec un press-scale et un haptique léger.
class _QuickBubble extends StatefulWidget {
  const _QuickBubble({
    required this.label,
    required this.route,
    required this.glyph,
    this.borderColor,
    this.cornerGlyph,
    this.badgeCount = 0,
  });

  /// Déjà traduit par l'appelant (les clés vivent dans `home.quick_access.*`).
  final String label;

  /// Route go_router poussée au tap — vérifiée dans `core/router/app_router.dart`.
  final String route;

  final Widget glyph;

  /// Bordure d'accent ; `null` = blanc .12, le défaut de [V4Glass.bubble].
  final Color? borderColor;

  /// Sceau en bas à droite (débordant), ex. le badge tipster vérifié.
  final Widget? cornerGlyph;

  /// Pastille en haut à droite. 0 = pas de pastille.
  final int badgeCount;

  @override
  State<_QuickBubble> createState() => _QuickBubbleState();
}

class _QuickBubbleState extends State<_QuickBubble> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  void _onTap() {
    unawaited(Haptic.trigger(DopamineHaptic.micro));
    context.push(widget.route);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = RivalaTokens.of(context);

    return Semantics(
      button: true,
      label: widget.label,
      child: Listener(
        onPointerDown: (_) => _setPressed(true),
        onPointerUp: (_) => _setPressed(false),
        onPointerCancel: (_) => _setPressed(false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _onTap,
          child: AnimatedScale(
            scale: _pressed ? _kPressScale : 1,
            duration: tokens.feedback,
            curve: Curves.easeOutCubic,
            child: SizedBox(
              width: _kItemWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SizedBox(
                    width: _kBubbleSize,
                    height: _kBubbleSize,
                    child: Stack(
                      // Sceau et pastille débordent la bulle, comme au proto.
                      clipBehavior: Clip.none,
                      children: <Widget>[
                        V4GlassSurface(
                          recipe: V4Glass.bubble,
                          borderColor: widget.borderColor,
                          width: _kBubbleSize,
                          height: _kBubbleSize,
                          // `Center` force la surface à occuper les 56 px :
                          // sans lui, le `Stack` interne du verre se collerait
                          // à la taille du glyphe et l'anneau rétrécirait.
                          child: Center(child: widget.glyph),
                        ),
                        if (widget.cornerGlyph != null)
                          Positioned(
                            right: -1,
                            bottom: -1,
                            child: widget.cornerGlyph!,
                          ),
                        if (widget.badgeCount > 0)
                          Positioned(
                            top: -2,
                            right: -2,
                            child: _QuestPastille(count: widget.badgeCount),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: _labelStyle(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Micro-libellé sous la bulle. Inter 9/w600, tracking .6 — et en arabe :
/// +10% de taille/graisse, tracking 0 (SPECS §8, `letter-spacing:0` en AR),
/// avec la chaîne de repli arabe. La graisse porte l'intensité, jamais le
/// slant.
TextStyle _labelStyle(BuildContext context) {
  final isArabic = Localizations.localeOf(context).languageCode == 'ar';
  final base = BrandTypography.body(
    fontSize: isArabic ? 10 : 9,
    fontWeight: isArabic ? FontWeight.w700 : FontWeight.w600,
    color: AppColors.foregroundSecondary,
    height: 1.2,
  ).copyWith(letterSpacing: isArabic ? 0 : 0.6);
  return isArabic ? BrandTypography.arabic(base) : base;
}

/// La pastille des quêtes : petit disque teal cerclé du fond de l'app, avec le
/// nombre de récompenses à réclamer. Chiffre en Archivo condensé-italique
/// tabulaire (rôle « speed » = un nombre qui bouge).
class _QuestPastille extends StatelessWidget {
  const _QuestPastille({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 16),
      height: 16,
      padding: const EdgeInsets.symmetric(horizontal: 3),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: AppColors.background, width: 1.5),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.45),
            blurRadius: 8,
          ),
        ],
      ),
      child: Text(
        count > 9 ? '9+' : '$count',
        style: BrandTypography.speed(
          fontSize: 9,
          color: AppColors.background,
          letterSpacing: 0,
        ),
      ),
    );
  }
}

/// La mini-roue qui tourne : jante SVG en rotation lente + moyeu fixe, comme
/// `spinSlow 14s linear infinite` au proto. Rien n'est peint ici — la face à 9
/// secteurs reste l'affaire de l'écran de la roue (table serveur).
///
/// Deux garde-fous : rotation coupée si l'accessibilité réclame moins de
/// mouvement, et [RepaintBoundary] pour que 14 s de rotation ne redéclenchent
/// pas le flou de la bulle à chaque frame.
class _MiniWheel extends StatefulWidget {
  const _MiniWheel({required this.size});

  final double size;

  @override
  State<_MiniWheel> createState() => _MiniWheelState();
}

class _MiniWheelState extends State<_MiniWheel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _motionDisabled = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    );
  }

  // Démarrer/arrêter le ticker ici et pas dans `build` : un effet de bord
  // pendant la phase de construction est un piège à « markNeedsBuild during
  // build ». `didChangeDependencies` est aussi l'endroit où l'on a le droit
  // de lire MediaQuery.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motionDisabled = MediaQuery.disableAnimationsOf(context);
    if (_motionDisabled) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final frame = SvgPicture.asset(
      _kWheelFrameAsset,
      width: widget.size,
      height: widget.size,
    );

    return RepaintBoundary(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            if (_motionDisabled)
              frame
            else
              RotationTransition(turns: _controller, child: frame),
            // Le moyeu ne tourne jamais : son ombrage est éclairé par une
            // source fixe, le faire tourner casse la lumière.
            SvgPicture.asset(
              _kWheelHubAsset,
              width: widget.size,
              height: widget.size,
            ),
          ],
        ),
      ),
    );
  }
}
