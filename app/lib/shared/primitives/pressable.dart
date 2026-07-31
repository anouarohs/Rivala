import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rivala/core/theme/rivala_tokens.dart';

/// S120 R6 — LE RETOUR DE PRESSION, EN UN SEUL ENDROIT.
///
/// SPECS.md §10 du prototype v4 : « **Press feedback universel** : scale
/// .92-.97 · 150 ms sur tout élément tappable (style-active) », et §2 :
/// « PRESSION scale .97 · 120 ms ».
///
/// ## Ce qui manquait
/// Les valeurs étaient DÉJÀ dans `RivalaTokens.standard` (`pressScale: 0.97`,
/// `feedback: 140ms`) et `RivalaButton` les appliquait correctement. Mais
/// c'était la seule surface : `ArenaCard`, monté avec un `onTap` dans 24
/// fichiers, faisait un simple `GestureDetector(onTap:, child:)`. Un tap sur
/// une carte ne répondait donc rien — le doigt appuie, l'écran ne bouge pas,
/// et l'app se sent morte sans qu'on sache dire pourquoi.
///
/// « Universel » est le mot de la spec : ce n'est pas un ornement de bouton,
/// c'est la réponse minimale qu'une interface doit au geste.
///
/// ## Pourquoi une primitive et pas un copier-coller
/// `RivalaButton` portait déjà ces neuf lignes. Les redupliquer sur
/// `ArenaCard` aurait donné deux implémentations qui divergent au premier
/// ajustement — exactement ce qui est arrivé aux six recettes de verre et
/// aux quatre tables de division ce sprint. Une seule maison.
///
/// ## Les détails qui comptent
/// - `onTapCancel` autant que `onTapUp` : sans lui, un doigt qui glisse hors
///   de la cible laisse l'élément enfoncé pour toujours.
/// - Le haptique est **optionnel** et par défaut absent. Sur un bouton il
///   confirme ; sur chaque carte d'une liste qu'on parcourt, il devient un
///   bourdonnement. La spec parle d'échelle, pas de vibration.
/// - `HitTestBehavior.opaque` : une carte a des zones transparentes (verre,
///   marges internes) ; sans ça le tap n'y prend pas.
class Pressable extends StatefulWidget {
  const Pressable({
    required this.child,
    super.key,
    this.onTap,
    this.onLongPress,
    this.haptic = false,
    this.scale,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Ajoute un retour haptique léger au tap. Réservé aux gestes qui ENGAGENT
  /// quelque chose ; jamais sur une simple navigation de liste.
  final bool haptic;

  /// Surcharge ponctuelle de l'échelle enfoncée. La spec autorise .92 à .97 :
  /// plus bas pour une petite cible (une puce, une bulle), le défaut des
  /// jetons pour une grande surface. En dehors de cette plage, on sort de la
  /// langue visuelle du produit.
  final double? scale;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final tokens = RivalaTokens.of(context);
    final enabled = widget.onTap != null || widget.onLongPress != null;

    void set(bool v) {
      if (_pressed == v) return;
      setState(() => _pressed = v);
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => set(true) : null,
      onTapUp: enabled ? (_) => set(false) : null,
      onTapCancel: enabled ? () => set(false) : null,
      onTap: widget.onTap == null
          ? null
          : () {
              if (widget.haptic) HapticFeedback.lightImpact();
              widget.onTap!.call();
            },
      onLongPress: widget.onLongPress,
      child: AnimatedScale(
        scale: _pressed && enabled ? (widget.scale ?? tokens.pressScale) : 1,
        duration: tokens.feedback,
        curve: tokens.curveMove,
        child: widget.child,
      ),
    );
  }
}
