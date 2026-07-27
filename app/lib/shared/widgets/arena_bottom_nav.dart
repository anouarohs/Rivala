import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:rivala/core/services/audio_haptic_service.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/features/home/data/matches_repository.dart';
import 'package:rivala/shared/brand/brand_typography.dart';
import 'package:rivala/shared/identity/rivala_icons.dart';
import 'package:rivala/shared/primitives/v4_glass.dart';
import 'package:rivala/shared/widgets/pulse_ripple.dart';

/// S119 — la barre de navigation, refaite d'après le prototype v4.
///
/// AVANT : une barre pleine largeur collée au bord bas, teintée
/// `background .7`, floutée sans saturation, bordée seulement en haut, et
/// libellée `HOME · EXPLORE · ARENA · ARENA CHAT · PROFILE`.
///
/// APRÈS, conformément à `rivalaClaudeDesign4.0` (SPECS §10 + valeurs lues au
/// `getComputedStyle` sur le prototype, cf. `docs/RIVALA_S119_V4_MATERIAL_SPEC.md`) :
///   • **pilule flottante** — 12 px des bords, radius 28, détachée du bas ;
///   • verre `rgba(13,24,34,.56)` + `blur(28) saturate(1.7)` ;
///   • ligne de lumière haute + ombre interne basse + lévitation ;
///   • cinq hubs **`HOME · PICKS · GAMES · SOCIAL · PROFILE`**, l'onglet
///     central GAMES portant le coin doré (demande explicite du founder,
///     actée dans CHANGELOG_V4).
class ArenaBottomNav extends ConsumerWidget {
  const ArenaBottomNav({
    required this.currentIndex,
    required this.onTap,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  /// Marge latérale de la pilule (SPECS §10 : « 12px des bords »).
  static const double _pillInset = 12;
  static const double _pillHeight = 60;
  static const double _coinSize = 54;

  /// De combien le coin doré dépasse au-dessus de la pilule.
  static const double _coinOverhang = 22;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasLive =
        ref.watch(watchLiveMatchesProvider).valueOrNull?.isNotEmpty ?? false;
    final bottomSafe = MediaQuery.of(context).padding.bottom;

    // Le coin central DÉBORDE au-dessus de la pilule. Il ne peut donc pas
    // vivre dedans : le `ClipRRect` du verre le rognerait (constaté à
    // l'écran — la pastille arrivait tranchée et le label passait sous le
    // bord de l'écran). Pilule et coin sont donc frères dans un Stack
    // `Clip.none`, la pilule réservant simplement une case vide au centre.
    return Padding(
      padding: EdgeInsets.fromLTRB(
        _pillInset,
        _coinOverhang,
        _pillInset,
        bottomSafe + _pillInset,
      ),
      child: SizedBox(
        height: _pillHeight + _coinOverhang,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: <Widget>[
            SizedBox(
              height: _pillHeight,
              child: V4GlassSurface(
                recipe: V4Glass.navPill,
                child: Row(
                  children: <Widget>[
                    _Tab(
                      index: 0,
                      icon: Icons.home_rounded,
                      label: 'nav.home'.tr(),
                      currentIndex: currentIndex,
                      onTap: onTap,
                    ),
                    _Tab(
                      index: 1,
                      icon: Icons.receipt_long_rounded,
                      label: 'nav.picks'.tr(),
                      currentIndex: currentIndex,
                      onTap: onTap,
                    ),
                    // Case réservée au coin, qui flotte au-dessus.
                    const Spacer(),
                    _Tab(
                      index: 3,
                      icon: Icons.forum_rounded,
                      label: 'nav.social'.tr(),
                      currentIndex: currentIndex,
                      onTap: onTap,
                    ),
                    _Tab(
                      index: 4,
                      icon: Icons.account_circle_rounded,
                      label: 'nav.profile'.tr(),
                      currentIndex: currentIndex,
                      onTap: onTap,
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: _pillHeight - _coinSize + _coinOverhang - 4,
              child: _CenterGamesTab(
                currentIndex: currentIndex,
                onTap: onTap,
                hasLive: hasLive,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Un onglet standard. Le retour au toucher (`scale .95`) est celui que le
/// prototype applique à tout élément tappable (SPECS §10 « press feedback
/// universel »).
class _Tab extends ConsumerStatefulWidget {
  const _Tab({
    required this.index,
    required this.icon,
    required this.label,
    required this.currentIndex,
    required this.onTap,
  });

  final int index;
  final IconData icon;
  final String label;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  ConsumerState<_Tab> createState() => _TabState();
}

class _TabState extends ConsumerState<_Tab> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final selected = widget.currentIndex == widget.index;
    final color = selected
        ? AppColors.primary
        : AppColors.mutedForeground.withValues(alpha: 0.65);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: () {
          if (!selected) ref.read(audioHapticServiceProvider).uiTap();
          widget.onTap(widget.index);
        },
        child: AnimatedScale(
          scale: _pressed ? 0.95 : 1,
          duration: const Duration(milliseconds: 150),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(widget.icon, color: color, size: 21),
              const SizedBox(height: 3),
              Text(
                widget.label.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.clip,
                style: BrandTypography.display(
                  fontSize: 8,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  color: color,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// L'onglet central GAMES : le coin doré, en débord au-dessus de la pilule.
class _CenterGamesTab extends ConsumerStatefulWidget {
  const _CenterGamesTab({
    required this.currentIndex,
    required this.onTap,
    required this.hasLive,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool hasLive;

  @override
  ConsumerState<_CenterGamesTab> createState() => _CenterGamesTabState();
}

class _CenterGamesTabState extends ConsumerState<_CenterGamesTab> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final selected = widget.currentIndex == 2;
    final ring = widget.hasLive ? AppColors.live : AppColors.goldBrand;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: () {
        ref.read(audioHapticServiceProvider).uiTap();
        widget.onTap(2);
      },
      child: AnimatedScale(
        scale: _pressed ? 0.93 : 1,
        duration: const Duration(milliseconds: 150),
        child: SizedBox(
          width: 78,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
                PulseRipple(
                  isActive: widget.hasLive,
                  color: AppColors.live,
                  child: RepaintBoundary(
                    child: Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.background,
                        border: Border.all(
                          color: ring.withValues(alpha: 0.45),
                          width: 1.4,
                        ),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: ring.withValues(alpha: 0.22),
                            blurRadius: 18,
                            spreadRadius: -2,
                          ),
                          const BoxShadow(
                            color: Color(0x59000000),
                            blurRadius: 16,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(7),
                      child: RepaintBoundary(child: RivalaIcons.coin(size: 34)),
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'nav.games'.tr().toUpperCase(),
                  maxLines: 1,
                  style: BrandTypography.display(
                    fontSize: 8,
                    fontWeight: selected ? FontWeight.w900 : FontWeight.w600,
                    color: selected
                        ? AppColors.goldBrand
                        : AppColors.goldBrand.withValues(alpha: 0.75),
                    letterSpacing: 0.4,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
