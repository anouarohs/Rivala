import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// D1.047 / API.01 — Country flag SVG widget.
///
/// Renders a country flag from the bundled `assets/flags/svg/` directory
/// (sourced from github.com/hampusborgos/country-flags, public domain).
///
/// Uses ISO 3166-1 alpha-2 lowercase codes (e.g. 'ma', 'dz', 'tn', 'eg').
/// Falls back to a teal-tinted placeholder if the code is invalid or the
/// SVG asset is missing.
///
/// Usage:
/// ```dart
/// CountryFlag(code: 'ma', size: 24)
/// CountryFlag(code: 'dz', size: 32, borderRadius: 4)
/// ```
class CountryFlag extends StatelessWidget {
  const CountryFlag({
    required this.code,
    this.size = 24,
    this.borderRadius = 2,
    super.key,
  });

  /// ISO 3166-1 alpha-2 lowercase code (e.g. 'ma', 'fr', 'us').
  final String code;

  /// Logical pixel size (height). Width is 1.5× height (flag aspect ratio).
  final double size;

  /// Corner radius for the flag container.
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final normalizedCode = code.toLowerCase().trim();
    final assetPath = 'assets/flags/svg/$normalizedCode.svg';
    final width = size * 1.5;

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: width,
        height: size,
        child: SvgPicture.asset(
          assetPath,
          width: width,
          height: size,
          fit: BoxFit.cover,
          placeholderBuilder: (_) => _Placeholder(size: size, width: width),
        ),
      ),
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
