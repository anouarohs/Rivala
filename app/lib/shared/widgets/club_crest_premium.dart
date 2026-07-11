import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/theme/rivala_tokens.dart';

/// v18.2.11 P1.7 — Premium crest wrapper (StatMuse-grade).
///
/// Wraps any club SVG (existing 366 generic crests in `assets/clubs/svg/`)
/// in a 3-layer frame system that transforms the perception from "round
/// gradient with monogram" to "AAA premium emblem from a trophy cabinet".
///
/// Architecture (cf. docs/RIVALA_S88_ASSET_STRATEGY_PREMIUM.md §1):
///   Layer 3: outer halo (blur + brand-color glow)
///   Layer 2: chrome ring (gradient gold→silver) + optional tier ring
///   Layer 1: inner mask (ClipOval) over the source SVG
///   Layer 0: the existing SVG asset (untouched, trademark-safe)
///
/// The SVG asset stays GENERIC — this widget does NOT swap in trademarked
/// material. The premium effect comes entirely from the surrounding frame
/// (chrome ring, tier ring, halo, sheen sweep) which is pure Flutter.
class ClubCrestPremium extends StatelessWidget {
  const ClubCrestPremium({
    required this.asset,
    super.key,
    this.size = ClubCrestSize.md,
    this.tier,
    this.enableSheen = false,
    this.enableHalo = true,
    this.onTap,
    this.heroTag,
  });

  /// SVG asset path, e.g. `assets/clubs/svg/al_hilal.svg`.
  final String asset;

  /// Predefined sizing token. See [ClubCrestSize].
  final ClubCrestSize size;

  /// Optional tier ring colorway (gold/silver/bronze). When provided,
  /// adds a secondary ring outside the chrome ring.
  final ClubCrestTier? tier;

  /// Periodic sheen sweep (diagonal white 8% sweep, 1.6s, loop every 6s).
  /// Reserve `true` for "active" surfaces (hero, CTA-adjacent).
  /// Mass-display surfaces (lists, grids) should keep `false`.
  final bool enableSheen;

  /// Outer halo glow. Default `true` — gives the crest "presence".
  /// Disable for tightly packed grids to avoid bleed-over.
  final bool enableHalo;

  /// Optional tap callback. When non-null, wraps the crest in a
  /// `GestureDetector` + `AnimatedScale` press feedback (0.95 → 1.0).
  final VoidCallback? onTap;

  /// Optional Hero tag for cross-screen flight animation (e.g. roster →
  /// club detail). Null = no Hero.
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final s = size.size;
    final ringWidth = s * 0.06; // chrome ring thickness scales with size

    Widget core = ClipOval(
      child: SvgPicture.asset(
        asset,
        width: s,
        height: s,
        placeholderBuilder: (_) => Container(
          width: s,
          height: s,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.surface3,
          ),
          child: const Icon(
            Icons.shield_outlined,
            color: AppColors.mutedForeground,
          ),
        ),
      ),
    );

    // Optional Hero flight (lift the SVG only — frame stays per-screen).
    if (heroTag != null) {
      core = Hero(tag: heroTag!, child: core);
    }

    // Layer 1+2 — inner mask + chrome ring (gradient gold).
    Widget framed = Container(
      width: s + ringWidth * 2,
      height: s + ringWidth * 2,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.goldMid,
            AppColors.goldHi,
            AppColors.goldDeep,
            AppColors.goldMid,
          ],
          stops: [0.0, 0.35, 0.65, 1.0],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(ringWidth),
        child: core,
      ),
    );

    // Layer 2 (additional) — tier ring outside the chrome.
    if (tier != null) {
      final tierColor = tier!.color;
      final tierWidth = s * 0.05;
      framed = Container(
        padding: EdgeInsets.all(tierWidth * 0.6),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: tierColor.withValues(alpha: 0.85),
            width: tierWidth,
          ),
          boxShadow: [
            BoxShadow(
              color: tierColor.withValues(alpha: 0.35),
              blurRadius: tierWidth * 2,
              spreadRadius: -tierWidth * 0.4,
            ),
          ],
        ),
        child: framed,
      );
    }

    // Layer 3 — outer halo.
    if (enableHalo && tier == null) {
      framed = Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.18),
              blurRadius: s * 0.3,
              spreadRadius: -s * 0.1,
            ),
          ],
        ),
        child: framed,
      );
    }

    // Sheen sweep (diagonal white 8%, 1.6s, loop every 6s).
    if (enableSheen) {
      framed = framed
          .animate(onPlay: (controller) => controller.repeat())
          .shimmer(
            duration: 1600.ms,
            color: Colors.white.withValues(alpha: 0.08),
            delay: 4400.ms,
          );
    }

    // Press feedback if tappable.
    if (onTap != null) {
      framed = _PressScale(onTap: onTap!, child: framed);
    }

    return framed;
  }
}

/// Predefined size tokens for the crest. Keeps usage consistent across
/// surfaces (roster grid uses xs, profile hero uses xl, etc.).
enum ClubCrestSize {
  xs(24),
  sm(32),
  md(48),
  lg(64),
  xl(96),
  hero(128);

  const ClubCrestSize(this.size);
  final double size;
}

/// Tier ring colorway. Maps to the division progression typically.
enum ClubCrestTier {
  bronze(Color(0xFFCD7F32)),
  silver(Color(0xFFC0C0C0)),
  gold(Color(0xFFD4AF37)),
  diamond(Color(0xFFB9F2FF));

  const ClubCrestTier(this.color);
  final Color color;
}

/// Internal press-scale wrapper. Encapsulated to keep ClubCrestPremium
/// API surface clean.
class _PressScale extends StatefulWidget {
  const _PressScale({required this.onTap, required this.child});
  final VoidCallback onTap;
  final Widget child;

  @override
  State<_PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<_PressScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 0.95 : 1.0,
          duration: RivalaTokens.of(context).feedback,
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    );
  }
}
