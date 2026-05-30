import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// D1.047 / API.01 — Country flag (real official flags, premium framed).
///
/// Renders the **real** country flag from the bundled `assets/flags/svg/`
/// set (sourced from github.com/hampusborgos/country-flags — public-domain,
/// the canonical accurate flag set, NOT approximations). ISO 3166-1 alpha-2
/// lowercase codes (e.g. 'ma', 'dz', 'tn', 'eg').
///
/// v18.3.9 — AAA+ premium pass. Emoji flags render inconsistently across
/// platforms (Android often shows "MA"/"DZ" letter boxes = the old "moche"
/// look); this SVG path is consistent + crisp at any size. Each flag now
/// gets the iOS-26 liquid-glass treatment: a hairline light border, a soft
/// depth shadow on the dark field, and a top specular sheen. Use everywhere
/// a country is shown — never emoji.
///
/// ```dart
/// CountryFlag(code: 'ma', size: 24)            // framed premium (default)
/// CountryFlag(code: 'dz', size: 16, framed: false) // bare, tiny inline
/// ```
class CountryFlag extends StatelessWidget {
  const CountryFlag({
    required this.code,
    this.size = 24,
    this.borderRadius = 3,
    this.framed = true,
    super.key,
  });

  /// ISO 3166-1 alpha-2 lowercase code (e.g. 'ma', 'fr', 'us').
  final String code;

  /// Logical pixel size (height). Width is 1.5× height (flag aspect ratio).
  final double size;

  /// Corner radius for the flag container.
  final double borderRadius;

  /// When true (default), wraps the flag in the premium iOS-26 frame:
  /// hairline border + depth shadow + specular top sheen. Disable for
  /// dense inline rows where a bare flag reads cleaner.
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final normalizedCode = code.toLowerCase().trim();
    final assetPath = 'assets/flags/svg/$normalizedCode.svg';
    final width = size * 1.5;

    final flag = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: width,
        height: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            SvgPicture.asset(
              assetPath,
              width: width,
              height: size,
              fit: BoxFit.cover,
              placeholderBuilder: (_) => _Placeholder(size: size, width: width),
            ),
            if (framed)
              // iOS-26 liquid-glass specular: a top sheen + a faint bottom
              // shade so the flag reads as a physical, lit chip rather than a
              // flat sticker on the dark field.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x2EFFFFFF), // top sheen (~18% white)
                      Color(0x00FFFFFF), // clear middle
                      Color(0x14000000), // soft bottom shade
                    ],
                    stops: [0.0, 0.42, 1.0],
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    if (!framed) return flag;

    return Container(
      width: width,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: const Color(0x1FFFFFFF), width: 0.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0x40000000),
            blurRadius: size * 0.2,
            offset: Offset(0, size * 0.07),
          ),
        ],
      ),
      child: flag,
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.size, required this.width});
  final double size;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: size,
      color: const Color(0xFF1A2A37),
      child: Icon(
        Icons.flag_rounded,
        size: size * 0.6,
        color: const Color(0xFF14E7B8),
      ),
    );
  }
}
