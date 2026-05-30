// v18.0.3 — TeamCrest with cascading source resolution:
//
//   1. Official `logoUrl` from API (api-sports.io CDN, 64x64 PNG) when
//      provided by the matches table → cached via Image.network with a
//      teal-glow ring overlay (StatMuse / SofaScore baseline).
//   2. Bundled SVG crest under app/assets/clubs/svg/<slug>.svg when
//      clubCrestAsset(teamName) resolves a key.
//   3. CustomPainter monogram fallback (legacy path, last-resort).
//
// In every case the rendering is wrapped by a uniform circular halo so a
// row of crests reads as a coherent visual rhythm across all 3 sources.

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rivala/core/branding/club_crest_assets.dart';
import 'package:rivala/core/theme/app_colors.dart';

class TeamCrest extends StatelessWidget {
  const TeamCrest({
    super.key,
    required this.code,
    required this.primaryColor,
    this.teamName,
    this.logoUrl,
    this.secondaryColor,
    this.size = 44,
    this.showHalo = true,
  });

  /// 2-3 letter monogram for the painter fallback (e.g. "RM", "PSG").
  final String code;

  /// Primary brand color used by the painter fallback + halo accent.
  final Color primaryColor;

  /// Optional secondary brand color for the diagonal gradient end stop.
  final Color? secondaryColor;

  /// Optional full team name. When set AND `clubCrestAsset(teamName)`
  /// resolves a path, we use the bundled SVG.
  final String? teamName;

  /// Optional remote logo URL (api-sports CDN). Highest priority — when
  /// non-null, this wins over both bundled SVG and painter monogram.
  final String? logoUrl;

  final double size;

  /// Whether to wrap the crest in the unifying halo ring. Disable for
  /// dense rows (chat avatars, compact lists) where the halo would clip.
  final bool showHalo;

  @override
  Widget build(BuildContext context) {
    final c2 = secondaryColor ?? primaryColor;
    final core = _resolveCore(c2);

    if (!showHalo) {
      return RepaintBoundary(child: _semantics(core));
    }
    return RepaintBoundary(
      child: _semantics(
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Halo ring (1.4px translucent white + 14% primary tint)
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surface3.withValues(alpha: 0.4),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.14),
                    width: 1.4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withValues(alpha: 0.18),
                      blurRadius: size * 0.36,
                      spreadRadius: -size * 0.14,
                    ),
                  ],
                ),
              ),
              // Crest core, inset by 8% to give the halo breathing room
              Padding(
                padding: EdgeInsets.all(size * 0.04),
                child: ClipOval(child: core),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _resolveCore(Color c2) {
    // 1. Official remote logo (highest fidelity).
    if (logoUrl != null && logoUrl!.isNotEmpty) {
      return _RemoteLogo(
        url: logoUrl!,
        size: size,
        fallback: _bundledOrPainter(c2),
      );
    }
    // 2. Bundled SVG.
    return _bundledOrPainter(c2);
  }

  Widget _bundledOrPainter(Color c2) {
    final svgPath = clubCrestAsset(teamName);
    if (svgPath != null) {
      return SvgPicture.asset(
        svgPath,
        width: size,
        height: size,
        fit: BoxFit.contain,
      );
    }
    return CustomPaint(
      size: Size.square(size),
      painter: _CrestPainter(primary: primaryColor, secondary: c2),
      child: Center(
        child: Text(
          code,
          style: TextStyle(
            fontFamily: 'Anton',
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w900,
            fontSize: size * 0.36,
            color: Colors.white,
            letterSpacing: -0.5,
            shadows: const [
              Shadow(
                color: Color(0x80000000),
                offset: Offset(0, 1),
                blurRadius: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _semantics(Widget child) {
    return Semantics(label: teamName ?? code, child: child);
  }
}

/// Remote logo with graceful fallback. Caches via Image.network's
/// built-in HTTP cache; on error or while loading we render the
/// fallback (bundled SVG or painter monogram) so the row never blanks.
class _RemoteLogo extends StatelessWidget {
  const _RemoteLogo({
    required this.url,
    required this.size,
    required this.fallback,
  });

  final String url;
  final double size;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    // v18.3.9 — CachedNetworkImage (was Image.network): the real api-sports
    // logos now cache to disk, so they load instantly after first fetch and
    // survive scroll/rebuild. Fallback (bundled SVG / painter) covers
    // loading + error so a row never blanks.
    return CachedNetworkImage(
      imageUrl: url,
      width: size,
      height: size,
      fit: BoxFit.contain,
      memCacheWidth: (size * 2).round(),
      fadeInDuration: const Duration(milliseconds: 180),
      placeholder: (_, __) => fallback,
      errorWidget: (_, __, ___) => fallback,
    );
  }
}

class _CrestPainter extends CustomPainter {
  _CrestPainter({required this.primary, required this.secondary});

  final Color primary;
  final Color secondary;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final radius = size.width / 2;
    final center = Offset(radius, radius);

    final body = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [primary, secondary],
      ).createShader(rect);
    canvas.drawCircle(center, radius - 1, body);

    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.white.withValues(alpha: 0.18);
    canvas.drawCircle(center, radius - 0.5, rim);

    final specRect = Rect.fromCircle(
      center: center.translate(-radius * 0.18, -radius * 0.22),
      radius: radius * 0.85,
    );
    canvas.drawCircle(
      center,
      radius - 1,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.30),
            Colors.white.withValues(alpha: 0),
          ],
        ).createShader(specRect)
        ..blendMode = BlendMode.softLight,
    );

    final shadowRect = Rect.fromCircle(
      center: center.translate(0, radius * 0.4),
      radius: radius * 0.9,
    );
    canvas.drawCircle(
      center,
      radius - 1,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.black.withValues(alpha: 0.35),
            Colors.black.withValues(alpha: 0),
          ],
        ).createShader(shadowRect)
        ..blendMode = BlendMode.darken,
    );
  }

  @override
  bool shouldRepaint(_CrestPainter old) =>
      old.primary != primary || old.secondary != secondary;
}
