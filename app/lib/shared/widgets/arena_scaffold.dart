import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/primitives/aurora_bg.dart';
import 'package:rivala/shared/primitives/field_pattern_bg.dart';

/// A universal Scaffold wrapper that ensures visual consistency
/// across the "Arena" application.
class ArenaScaffold extends StatelessWidget {
  const ArenaScaffold({
    required this.body,
    super.key,
    this.appBar,
    this.bottomNavigationBar,
    this.extendBodyBehindAppBar = true,
    this.extendBody = true,
    this.floatingActionButton,
    this.showBackButton = false,
    this.showFieldPattern = true,
    this.auroraIntensity = 0.85,
    this.washColor1,
    this.washColor2,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final bool extendBodyBehindAppBar;
  final bool extendBody;
  final Widget? floatingActionButton;
  final bool showBackButton;
  final bool showFieldPattern;

  /// Alpha multiplier for the stadium aurora backdrop (0 disables it).
  /// The ArenaCard glass system (BackdropFilter) NEEDS color variance
  /// behind it to read as glass — over a flat background it collapses
  /// into generic gray, which is why the aurora ships on by default.
  final double auroraIntensity;

  /// S102 Arena Wash — optional team colors that tint the two lead aurora
  /// radials (lerped toward brand teal). Null = the default teal/cyan/gold
  /// stadium aurora. Set on the match hub so every match reads uniquely.
  final Color? washColor1;
  final Color? washColor2;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 1. Base Background DNA
        const Scaffold(
          backgroundColor: AppColors.background,
        ),

        // 2. Stadium aurora — slow-drifting teal/cyan/gold radials.
        if (auroraIntensity > 0)
          Positioned.fill(
            child: AuroraBg(
              intensity: auroraIntensity,
              color1: washColor1,
              color2: washColor2,
            ),
          ),

        // 3. La trame hexagonale — couche 3 sur 4.
        //
        // S120 — c'était `FootballFieldPattern` : des hexagones de rayon 60
        // (soit une tuile ~120×104, plus du double de celle du proto),
        // TEINTÉS EN TEAL, plus un rond central et une ligne médiane de
        // terrain que le prototype n'a nulle part. Assez présent pour gêner,
        // au point que quatre écrans — profil, classement, boutique, experts
        // — l'avaient purement désactivée. Sur ces écrans le fond redevenait
        // donc un aplat, exactement ce que COLORS.md interdit (« 4 couches,
        // jamais un aplat »), et ce sont les écrans où le « premium » se juge.
        //
        // `FieldPatternBg` reproduit la tuile livrée (`pattern_field.svg`,
        // 56×97, hexagone + trois tiges, trait 1px `#E6EAEE` à 5 %). Elle
        // avait été écrite en S116 pour ça et n'avait jamais été montée.
        if (showFieldPattern)
          const Positioned.fill(
            child: FieldPatternBg(),
          ),

        // 3b. Film grain (S100 Floodlight Material) — kills the sterile
        // flat-digital look. Tiled 128px noise at whisper opacity; a
        // RepaintBoundary keeps it off every frame's paint path.
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: Opacity(
                opacity: 0.5,
                child: Image.asset(
                  'assets/textures/grain_128.png',
                  repeat: ImageRepeat.repeat,
                  filterQuality: FilterQuality.none,
                ),
              ),
            ),
          ),
        ),

        // 4. The Active Scaffold
        Scaffold(
          backgroundColor: Colors.transparent, // Let DNA show through
          extendBodyBehindAppBar: extendBodyBehindAppBar,
          extendBody: extendBody,
          appBar: appBar ??
              (showBackButton
                  ? AppBar(
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      leading: IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                          size: 20,
                        ),
                        onPressed: () => Navigator.maybePop(context),
                      ),
                    )
                  : null),
          body: body,
          bottomNavigationBar: bottomNavigationBar,
          floatingActionButton: floatingActionButton,
        ),
      ],
    );
  }
}
