import 'dart:ui';

import 'package:flutter/material.dart';

/// S119 — le matériau « verre » du prototype Claude Design v4.
///
/// Les valeurs ne sont pas inventées : elles ont été lues au `getComputedStyle`
/// sur le prototype `rivalaClaudeDesign4.0/Rivala App V3.dc.html` pendant qu'il
/// tournait. La spec complète est dans `docs/RIVALA_S119_V4_MATERIAL_SPEC.md`.
///
/// LE POINT DUR — pourquoi l'app avait l'air terne alors que les assets étaient
/// bons : le proto applique `backdrop-filter: blur(Npx) saturate(S)` sur
/// **chaque** surface de verre. `ImageFilter.blur` ne sature pas. Sans la
/// saturation, les couleurs qui traversent le verre sortent délavées et tout
/// l'écran vire au gris-vert. [glassFilter] compose les deux.
class V4Glass {
  V4Glass._();

  // ── Les 5 recettes canoniques, telles que mesurées ───────────────────────

  /// Carte de liste / conteneur — la surface la plus fréquente.
  /// `rgba(13,24,34,.55)` · blur(14) saturate(1.4) · 1px white .10 · r16
  static const V4GlassRecipe card = V4GlassRecipe(
    fill: Color(0x8C0D1822), // 0.55 alpha
    blurPx: _contentBlurPx,
    saturate: _contentSaturate,
    borderColor: Color(0x1AFFFFFF), // white .10
    radius: 16,
    specularAlpha: 0.08,
  );

  /// Carte d'identité (expert, tipster, stand). La bordure porte la couleur
  /// de rôle — passer [borderColor] à l'appel.
  /// `rgba(13,24,34,.55)` · blur(16) saturate(1.5) · 1px <rôle> .22 · r15
  static const V4GlassRecipe identity = V4GlassRecipe(
    fill: Color(0x8C0D1822),
    blurPx: _contentBlurPx,
    saturate: _contentSaturate,
    borderColor: Color(0x38D4AF37), // or .22 par défaut (tipster)
    radius: 15,
    specularAlpha: 0.10,
  );

  /// Bulle ronde 56×56 de la rangée « 1 tap » de l'accueil.
  /// `rgba(13,24,34,.55)` · blur(18) saturate(1.6) · rond
  static const V4GlassRecipe bubble = V4GlassRecipe(
    fill: Color(0x8C0D1822),
    blurPx: _contentBlurPx,
    saturate: _contentSaturate,
    borderColor: Color(0x1FFFFFFF), // white .12
    radius: 28, // 56/2 → rond
    specularAlpha: 0.16,
    dropShadow: BoxShadow(
      color: Color(0x59000000), // black .35
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  );

  /// La barre de navigation — une **pilule flottante**, pas une barre collée.
  /// `rgba(13,24,34,.56)` · blur(28) saturate(1.7) · r28 · lévitation
  static const V4GlassRecipe navPill = V4GlassRecipe(
    fill: Color(0x8F0D1822), // 0.56
    blurPx: _navBlurPx,
    saturate: _navSaturate,
    borderColor: Color(0x1FFFFFFF), // white .12
    radius: 28,
    specularAlpha: 0.16,
    bottomShadeAlpha: 0.30,
    dropShadow: BoxShadow(
      color: Color(0x8C000000), // black .55
      blurRadius: 34,
      offset: Offset(0, 14),
    ),
  );

  /// Bouton de prono 1 / X / 2, état repos.
  /// `rgba(5,14,18,.55)` · blur(10), **sans** saturate · 1px white .16 · r13
  static const V4GlassRecipe pickIdle = V4GlassRecipe(
    fill: Color(0x8C050E12),
    blurPx: _contentBlurPx,
    saturate: 1, // le proto n'en met pas ici
    borderColor: Color(0x29FFFFFF), // white .16
    radius: 13,
    specularAlpha: 0.12,
  );

  /// Bouton de prono sélectionné : teal translucide + bordure teal pleine.
  static const V4GlassRecipe pickSelected = V4GlassRecipe(
    fill: Color(0x2914E7B8), // teal .16
    blurPx: _contentBlurPx,
    saturate: 1,
    borderColor: Color(0xFF14E7B8),
    radius: 13,
    specularAlpha: 0.12,
  );

  // ── Le filtre composé ────────────────────────────────────────────────────

  /// `blur(px) saturate(s)` du CSS, porté en Flutter.
  ///
  /// **CORRECTION S119.2 — la conversion précédente divisait par 2 et le
  /// verre sortait deux fois moins flou que le prototype.** Dans
  /// `filter: blur(<length>)`, la longueur EST l'écart-type de la gaussienne
  /// (Filter Effects Level 1) : `sigma = blurPx`, sans facteur. Le ÷2 vient
  /// de `box-shadow`, dont le blur-radius vaut 2σ — deux propriétés
  /// différentes, confondues ici.
  ///
  /// PERFORMANCE — ces filtres sont volontairement **hoistés en statiques**
  /// et réduits à DEUX identités. Le moteur Impeller ne mutualise plusieurs
  /// `BackdropFilter.grouped` en un seul flou que si les filtres sont
  /// *identiques* (`BackdropData.all_filters_equal`, impeller/canvas.h) :
  /// six recettes distinctes = six passes de flou. Les remplissages, bordures,
  /// rayons et ombres restent différenciés — seul le FILTRE doit converger.
  static ImageFilter filter({required double blurPx, double saturate = 1}) {
    if (saturate == 1) {
      return blurPx >= _navBlurPx ? _navPlain : _contentPlain;
    }
    return blurPx >= _navBlurPx ? _navFilter : _contentFilter;
  }

  /// Le verre des surfaces de CONTENU — cartes, tuiles, puces, feuilles.
  /// `blur(16) saturate(1.5)`.
  static ImageFilter get content => _contentFilter;

  /// Le verre de la CHROME — nav, barres, HUD, tout ce qui flotte au-dessus
  /// du contenu et doit le détacher. `blur(28) saturate(1.7)`.
  static ImageFilter get chrome => _navFilter;

  /// Porte d'entrée pour les widgets qui exposent un `sigma` paramétrable.
  ///
  /// S119.5 — avant, chaque appelant choisissait son propre flou : la couche
  /// partagée portait NEUF valeurs (8, 10, 12, 18, 40…) et pas une seule
  /// saturation. Résultat, deux cartes voisines n'avaient pas le même verre,
  /// rien ne se mutualisait, et tout sortait délavé.
  ///
  /// On ne casse pas l'API des appelants : leur sigma est conservé comme
  /// *intention* (chrome ou contenu) et rabattu sur l'identité correspondante.
  /// Le seuil est à mi-chemin des deux recettes, pas à 28 : un appelant qui
  /// demandait 40 visait clairement la chrome.
  static ImageFilter surfaceFilter(double sigma) =>
      sigma >= (_contentBlurPx + _navBlurPx) / 2 ? _navFilter : _contentFilter;

  /// Sigma commun aux surfaces de contenu (cartes, identités, bulles).
  static const double _contentBlurPx = 16;

  /// Sigma de la chrome (nav) — plus profond, elle flotte au-dessus de tout.
  static const double _navBlurPx = 28;

  static const double _contentSaturate = 1.5;
  static const double _navSaturate = 1.7;

  static final ImageFilter _contentPlain =
      ImageFilter.blur(sigmaX: _contentBlurPx, sigmaY: _contentBlurPx);
  static final ImageFilter _navPlain =
      ImageFilter.blur(sigmaX: _navBlurPx, sigmaY: _navBlurPx);

  static final ImageFilter _contentFilter = ImageFilter.compose(
    outer: ColorFilter.matrix(saturationMatrix(_contentSaturate)),
    inner: _contentPlain,
  );
  static final ImageFilter _navFilter = ImageFilter.compose(
    outer: ColorFilter.matrix(saturationMatrix(_navSaturate)),
    inner: _navPlain,
  );

  /// Matrice de saturation en luminance ITU-R BT.709 — les mêmes coefficients
  /// que ceux du moteur CSS, pour que le rendu corresponde au prototype.
  static List<double> saturationMatrix(double s) {
    const double lr = 0.2126, lg = 0.7152, lb = 0.0722;
    return <double>[
      lr + (1 - lr) * s, lg * (1 - s), lb * (1 - s), 0, 0, //
      lr * (1 - s), lg + (1 - lg) * s, lb * (1 - s), 0, 0, //
      lr * (1 - s), lg * (1 - s), lb + (1 - lb) * s, 0, 0, //
      0, 0, 0, 1, 0, //
    ];
  }
}

/// Une recette de verre mesurée sur le prototype.
@immutable
class V4GlassRecipe {
  const V4GlassRecipe({
    required this.fill,
    required this.blurPx,
    required this.saturate,
    required this.borderColor,
    required this.radius,
    required this.specularAlpha,
    this.bottomShadeAlpha,
    this.dropShadow,
  });

  /// Couleur de remplissage, alpha compris.
  final Color fill;

  /// Rayon de flou en pixels CSS (converti en sigma par [V4Glass.filter]).
  final double blurPx;

  /// Facteur de saturation ; 1 = aucun.
  final double saturate;

  final Color borderColor;
  final double radius;

  /// Alpha de la ligne spéculaire de 1px en haut (`inset 0 1px 0 white`).
  final double specularAlpha;

  /// Alpha de l'ombre interne de 1px en bas (`inset 0 -1px 0 black`) —
  /// la nav est la seule à la porter.
  final double? bottomShadeAlpha;

  /// Ombre portée externe (lévitation de la nav, relief des bulles).
  final BoxShadow? dropShadow;

  V4GlassRecipe copyWith({Color? borderColor, double? radius}) =>
      V4GlassRecipe(
        fill: fill,
        blurPx: blurPx,
        saturate: saturate,
        borderColor: borderColor ?? this.borderColor,
        radius: radius ?? this.radius,
        specularAlpha: specularAlpha,
        bottomShadeAlpha: bottomShadeAlpha,
        dropShadow: dropShadow,
      );
}

/// Peint une surface de verre v4 conforme au prototype.
///
/// Rend, dans l'ordre : ombre portée → flou saturé du fond → remplissage →
/// bordure 1px → ligne spéculaire haute → ombre interne basse → contenu.
class V4GlassSurface extends StatelessWidget {
  const V4GlassSurface({
    required this.recipe,
    required this.child,
    super.key,
    this.padding,
    this.width,
    this.height,
    this.borderColor,
  });

  final V4GlassRecipe recipe;
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;

  /// Surcharge ponctuelle de la bordure (couleur de rôle, état sélectionné…).
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(recipe.radius);
    final stroke = borderColor ?? recipe.borderColor;
    final filter = V4Glass.filter(
      blurPx: recipe.blurPx,
      saturate: recipe.saturate,
    );

    // S119.4 — mutualisation du flou.
    //
    // Quand un [BackdropGroup] est présent au-dessus, on prend le
    // constructeur `.grouped` : le moteur capture le fond UNE fois et,
    // parce que nos filtres ont été ramenés à deux identités seulement
    // (cf. `V4Glass.filter`), il applique aussi UN SEUL flou pour tout le
    // groupe — c'est le champ `all_filters_equal` de `BackdropData` dans
    // impeller. Sans la convergence des recettes faite en S119.2, grouper
    // n'aurait mutualisé que la capture, pas le flou.
    //
    // Hors groupe on retombe sur le `BackdropFilter` classique : c'est le
    // cas de la nav, qui RECOUVRE le contenu. La doc est explicite —
    // deux backdrops qui se recouvrent ne doivent pas partager de clé,
    // sinon la zone commune n'est filtrée qu'une fois et le verre du
    // dessus paraît vide.
    final grouped = BackdropGroup.of(context) != null;

    Widget surface = ClipRRect(
      borderRadius: r,
      child: grouped
          ? BackdropFilter.grouped(
              filter: filter,
              child: _body(r, stroke),
            )
          : BackdropFilter(
              filter: filter,
              child: _body(r, stroke),
            ),
    );

    if (recipe.dropShadow != null) {
      surface = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: r,
          boxShadow: <BoxShadow>[recipe.dropShadow!],
        ),
        child: surface,
      );
    }

    if (width != null || height != null) {
      surface = SizedBox(width: width, height: height, child: surface);
    }
    return surface;
  }

  Widget _body(BorderRadius r, Color stroke) {
    return Stack(
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                color: recipe.fill,
                borderRadius: r,
                border: Border.all(color: stroke),
              ),
              child: Padding(
                padding: padding ?? EdgeInsets.zero,
                child: child,
              ),
            ),
            // `inset 0 1px 0 rgba(255,255,255,α)` — trait net d'1px, pas un
            // dégradé flou : c'est ce trait qui donne l'arête « verre taillé ».
            Positioned(
              top: 0,
              left: recipe.radius * 0.5,
              right: recipe.radius * 0.5,
              height: 1,
              child: IgnorePointer(
                child: ColoredBox(
                  color: Colors.white.withValues(alpha: recipe.specularAlpha),
                ),
              ),
            ),
            if (recipe.bottomShadeAlpha != null)
              Positioned(
                bottom: 0,
                left: recipe.radius * 0.5,
                right: recipe.radius * 0.5,
                height: 1,
                child: IgnorePointer(
                  child: ColoredBox(
                    color:
                        Colors.black.withValues(alpha: recipe.bottomShadeAlpha!),
                  ),
                ),
              ),
          ],
        );
  }
}
