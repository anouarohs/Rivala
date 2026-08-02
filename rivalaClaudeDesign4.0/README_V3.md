# RIVALA — Livraison V4 (RivalaDesign_v4)

**V4** : assets premium UHD (coin facetté, 102 badges uplift radial+top-light, wheel frame LED triple halo, app icon or, hologrid web3 sur Splash/Jeux/Roue), coin doré au centre de la nav (onglet Jeux), i18n complétée (43 clés ×3 langues). Historique complet : CHANGELOG_V4.md.

**V3.5** = refonte matériau + dopamine sur TOUT le prototype : liquid glass généralisé (verre saturé + reflet spéculaire inset sur chaque carte, blur sur les conteneurs, nav pilule flottante), fond aurora animé, press-scale universel, accès 1-tap depuis l’accueil (tipster ✓, classement, quêtes, roue, jeux) + carrousel Experts, bannière stade sur le profil, rays derrière le n°1 du podium, pastilles non-lus pulsées, CHARGER pulsé or. Détails chiffrés : SPECS §10.

## Ouvrir le prototype
- **`Rivala App V3.dc.html`** — l'app complète : 25 écrans navigables, 5 onglets plats (Accueil · Pronos · Jeux · Social · Profil), mining POWER 3×8h + pub récompensée, roue 9 segments serveur, tir au but 3×3, scratch, quiz, salons + quêtes, feuille de prono avec annulation 5 s, onboarding 4 écrans, états système, FR/EN/AR (RTL miroité, chiffres LTR). Marche en local (double-clic) — aucun fetch requis, crests via CDN avec fallback.
- **`Rivala V3 — Écrans.dc.html`** — tous les écrans côte à côte (grille), avec variantes EN + AR.
- `PROTO/index.html` — lanceur.

## Docs
`SPECS.md` (typo 5 polices, motion chiffré, POWER, roue, rangée de match, feuille de prono, tir au but, RTL, contraintes SVG) · `COLORS.md` · `MAPPING.md` (asset → écran + pubspec) · `CLUBS.md` (IDs CDN, marques déposées) · `HANDOFF_HISTORIQUE.md` (V1→V2).

## Conformité (checklist v3 §12)
50 codes de badges ×2 états (+ div_rookie = 51) · zéro <text>/<filter>/rgba() dans les assets livrés (exception documentée : clubs/ = fallback proto-only) · roue livrée en fichiers séparés sans prix gravés · mining = 3 créneaux 8h + pub (pas de tap-to-earn) · lexique LAW-13 respecté (gain estimé en coins, jamais de cote) · violet limité à Ultra + roue · nav plate 5 onglets avec Social · disclaimers 18+ sous chaque CTA d'achat/prono.

## Note technique (prototype)
Au premier chargement, la console du navigateur peut montrer des `resource_error` transitoires (`%7B%7B…%7D%7D`) : artefact d'hydratation du runtime de prototypage (des `<img>` à src dynamique se montent avant résolution des valeurs). Aucun impact : le DOM final charge 100% des images. Ne concerne QUE le prototype HTML — rien à porter côté Flutter.
