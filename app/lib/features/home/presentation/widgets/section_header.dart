import 'dart:async';
// `easy_localization` réexporte `intl`, qui définit lui aussi un
// `TextDirection` (LTR/RTL) — préfixer dart:ui lève l'ambiguïté.
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rivala/core/theme/app_colors.dart';
import 'package:rivala/core/theme/rivala_tokens.dart';
import 'package:rivala/shared/brand/brand_typography.dart';

/// En-tête de section de l'accueil : `TITRE` à gauche, lien `TOUT VOIR →` à
/// droite.
///
/// Le motif vient du prototype v4 (`rivalaClaudeDesign4.0/Rivala App V3.dc.html`
/// l.176/201/220/237) où **chaque** section le porte — LIVE NOW, EXPERTS,
/// MY PICKS, TODAY'S GAMES. Le proto pose le lien à 11px / w600 / tracking 1px
/// en teal `#14E7B8` ; on garde ces valeurs mais en SpaceGrotesk pour rester
/// dans la même famille que le titre.
///
/// Deux différences volontaires avec le proto :
/// * la flèche est un glyphe Material **directionnel**
///   ([Icons.arrow_right_alt], `matchTextDirection: true`) et non le caractère
///   `→` codé en dur dans la chaîne : en arabe elle pointe à gauche toute
///   seule, la traduction n'a pas à embarquer de flèche ;
/// * la zone tappable fait 44px (HIG / Material) alors que le proto se
///   contente de la boîte du texte.
class SectionHeader extends StatelessWidget {
  const SectionHeader(
    this.title, {
    super.key,
    this.subtitle,
    this.onAction,
    this.actionLabel,
    this.onSeeAll,
    this.trailing,
  });

  final String title;
  final String? subtitle;

  /// Alias historique de [onSeeAll] — conservé pour les appelants existants.
  final VoidCallback? onAction;

  /// Libellé du lien ; par défaut `common.see_all` (déjà présent fr/en/ar).
  final String? actionLabel;

  /// Le cas dominant : « voir toute la section ». Rend le lien `TOUT VOIR →`.
  final VoidCallback? onSeeAll;

  /// Contenu libre collé à droite (compteur, chip d'état…). Cohabite avec le
  /// lien : `trailing` d'abord, le lien ensuite, comme dans le proto.
  final Widget? trailing;

  /// Cible tactile minimale (Material 48 / HIG 44 → on prend 44).
  static const double _tapTarget = 44;

  @override
  Widget build(BuildContext context) {
    final effectiveAction = onAction ?? onSeeAll;
    final hasAction = effectiveAction != null;

    return Padding(
      // Le lien porte lui-même ses 44px de hauteur tappable. Sans compenser,
      // chaque section de l'accueil gagnerait ~23px d'air et le rythme
      // vertical du feed casserait : on rend au bandeau ce que la cible
      // tactile lui prend (24/12 → 12/0, soit ~56px au total contre ~57
      // aujourd'hui). Sans lien, la marge d'origine est inchangée.
      padding: hasAction
          ? const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 0)
          : const EdgeInsetsDirectional.fromSTEB(16, 24, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BrandTypography.display(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.foreground,
                    letterSpacing: 0.5,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
          if (trailing != null && hasAction) const SizedBox(width: 8),
          if (hasAction)
            _SeeAllLink(
              label: actionLabel ?? 'common.see_all'.tr(),
              onTap: effectiveAction,
            ),
        ],
      ),
    );
  }
}

/// Le lien `TOUT VOIR →` : micro-caps teal, flèche directionnelle,
/// press-scale et haptique.
class _SeeAllLink extends StatefulWidget {
  const _SeeAllLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_SeeAllLink> createState() => _SeeAllLinkState();
}

class _SeeAllLinkState extends State<_SeeAllLink> {
  /// SPECS §10 « press feedback universel » : scale .92-.97. Une cible aussi
  /// petite a besoin du bas de la fourchette pour que l'appui se voie.
  static const double _pressScale = 0.95;

  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = RivalaTokens.of(context);
    // SPECS §8 : en arabe `letter-spacing: 0` — le tracking latin casse la
    // liaison des glyphes.
    final isRtl = Directionality.of(context) == ui.TextDirection.rtl;

    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: () {
          unawaited(HapticFeedback.selectionClick());
          widget.onTap();
        },
        child: AnimatedScale(
          scale: _pressed ? _pressScale : 1,
          duration: tokens.feedback,
          curve: tokens.curveMove,
          // `AnimatedScale.alignment` est un `Alignment` (pas un
          // `AlignmentGeometry`) : le miroir RTL est explicite.
          alignment: isRtl ? Alignment.centerLeft : Alignment.centerRight,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: SectionHeader._tapTarget,
              minHeight: SectionHeader._tapTarget,
            ),
            // `end` : le surplus de cible tactile déborde du côté du titre,
            // le texte reste calé sur la marge de 16px comme dans le proto.
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  widget.label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BrandTypography.display(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                    letterSpacing: isRtl ? 0 : 1.2,
                  ),
                ),
                const SizedBox(width: 4),
                // `matchTextDirection: true` sur l'IconData → miroitée en RTL
                // sans code conditionnel.
                const Icon(
                  Icons.arrow_right_alt,
                  size: 16,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
