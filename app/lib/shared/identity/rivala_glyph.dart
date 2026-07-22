import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rivala/core/theme/app_colors.dart';

/// S118 — the only sanctioned way to draw a Rivala glyph.
///
/// ## Pourquoi ce widget existe
/// Les 22 glyphes (`assets/badges/glyphs/*.svg`) sont des icônes au trait
/// peintes en `stroke="currentColor"`. **flutter_svg ne résout pas
/// `currentColor`** depuis l'attribut `color` du `<svg>` : sans
/// `colorFilter` explicite, le trait tombe sur le noir par défaut et le
/// glyphe **disparaît** sur notre fond `#050E12`.
///
/// C'est exactement le défaut qui a coûté deux réparations :
/// les 94 badges v2 (glyphes noirs) et le lockup de marque (« RIVALA »
/// noir). Les sites d'appel actuels passent tous un filtre — mais rien
/// n'empêchait le prochain de l'oublier, et l'oubli est **invisible en
/// revue de code** : il ne se voit qu'à l'écran, sur un fond sombre.
///
/// [color] est **requis** : on ne peut pas construire un glyphe non teinté.
/// C'est le seul moyen de rendre la classe de bug inexprimable.
///
/// ```dart
/// RivalaGlyph.flame(size: 16, color: AppColors.warning)
/// RivalaGlyph('trophy', size: 20, color: AppColors.goldHi)
/// ```
class RivalaGlyph extends StatelessWidget {
  const RivalaGlyph(
    this.name, {
    required this.color,
    super.key,
    this.size = 20,
    this.semanticsLabel,
  });

  /// Glyph file name without extension, e.g. `flame`, `trophy`, `bolt`.
  final String name;

  /// Mandatory — see the class doc. There is deliberately no default.
  final Color color;

  final double size;

  /// Set when the glyph carries meaning on its own. Left null it is treated
  /// as decorative, which is correct next to a text label.
  final String? semanticsLabel;

  static const String _root = 'assets/badges/glyphs';

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      '$_root/$name.svg',
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      semanticsLabel: semanticsLabel,
      // Reserve the slot while the vector decodes, so a row never jumps.
      placeholderBuilder: (_) => SizedBox(width: size, height: size),
    );
  }
}

/// Named shortcuts for the glyphs used most, with their conventional tint
/// already applied — the palette rule (`or = valeur`, `teal = marque`,
/// `rouge = live/perte`) shouldn't be re-decided at every call site.
extension RivalaGlyphs on RivalaGlyph {
  static Widget flame({double size = 20, Color? color}) =>
      RivalaGlyph('flame', size: size, color: color ?? AppColors.warning);

  static Widget trophy({double size = 20, Color? color}) =>
      RivalaGlyph('trophy', size: size, color: color ?? AppColors.goldHi);

  static Widget bolt({double size = 20, Color? color}) =>
      RivalaGlyph('bolt', size: size, color: color ?? AppColors.primary);

  static Widget target({double size = 20, Color? color}) =>
      RivalaGlyph('target', size: size, color: color ?? AppColors.primary);

  static Widget crown({double size = 20, Color? color}) =>
      RivalaGlyph('crown', size: size, color: color ?? AppColors.goldBrand);

  static Widget rocket({double size = 20, Color? color}) =>
      RivalaGlyph('rocket', size: size, color: color ?? AppColors.accent);
}
