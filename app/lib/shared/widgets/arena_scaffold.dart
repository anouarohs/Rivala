import 'package:flutter/material.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/shared/primitives/aurora_bg.dart';
import 'package:rivala/shared/widgets/football_field_pattern.dart';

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

        // 3. Football Pattern Layer
        if (showFieldPattern)
          const Positioned.fill(
            child: FootballFieldPattern(
              color: AppColors.primary,
            ),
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
