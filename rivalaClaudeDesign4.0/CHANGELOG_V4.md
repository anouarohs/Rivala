# CHANGELOG — Rivala Design V3 → V3.5 → V4 (pour Claude Code)

## Les demandes du founder, par itération
1. **V3** (master prompt S118) : prototype complet A→Z, ~25 écrans jouables, mining POWER 3×8h (PAS de tap-to-earn), roue 9 segments serveur en fichiers séparés, 50 badges ×2 états, vrais drapeaux + crests CDN, trilingue EN/FR/AR RTL, nav plate 5 onglets avec Social, zéro <text>/<filter>/rgba() dans les SVG, LAW-13 (aucun lexique de jeu d'argent, gains en coins jamais de cotes).
2. **V3.5** : « ça manque de peps » — liquid glass iOS-26, plus de dopamine, app moins ennuyeuse, stand tipster + leaderboard atteignables en 1 tap depuis l'accueil, sub-menus plus faciles.
3. **V4** : « encore plus UHD, premium, futuriste, web3 » — uplift de TOUS les assets (coin, badges, couleurs), logo du coin au centre de la nav (onglet Jeux), livraison finale documentée.

## V3 — la base (fichier : Rivala App V3.dc.html)
25 écrans : onboarding (splash/langue/3 clubs favoris/premier prono offert), Accueil, Pronos (rail 7 jours, Suivis/Tout/Live/Mes picks, rangées 64px spec §5, groupes sticky par ligue), Match detail (score Archivo, timeline, stats, compos 4-3-3/4-4-2, split communauté), feuille de prono (1X2 + score exact, montant pré-rempli, gain estimé live, ENGAGER + annulation 5s), hub Jeux, POWER (3 créneaux 8h + pub récompensée + blocs scellés), Roue (9 segments peints par le code, probas affichées), Tir au but 3×3, Scratch, Quiz, Salons (6) + chat (badges division + rôles + prono partagé + réactions), Quêtes (quotidien/hebdo + RÉCLAMER), Profil (XP, 4 stats count-up, 51 badges filtrables), Portefeuille (odometer + 15 transactions + hash), Divisions, Boutique (cosmétiques/packs/premium), Parrainage (code + cercle sécurité + top), Réglages (langue live, notifs, jeu responsable, RGPD), Experts (6 tipsters sparkline + 3 stands), Profil tipster, Classement (podium + 20 + ma position épinglée), États système (skeleton/vide/hors-ligne/erreur/célébrations).
Fixes en cours de V3 : labels roue passés de <text> SVG (non rendu) à divs HTML pivotés + arcs colorés ; images statiques codées en dur pour réduire les erreurs d'hydratation.

## V3.5 — liquid glass + dopamine (refonte matériau globale)
- **Matériau verre partout** : chaque carte rgba(13,24,34,.55-.68) + bordure white .09-.1 + reflet spéculaire inset 0 1px 0 white .07-.08 ; blur(14-30px) saturate(1.4-1.7) sur nav/sheets/conteneurs de listes/cartes jeux/bulles.
- **Nav pilule flottante** (12px des bords, radius 28, ligne de lumière supérieure).
- **Accès 1-tap depuis l'accueil** : 5 bulles glass (Rachid ✓ ring or → stand tipster, Classement, Quêtes avec pastille, Roue qui tourne, Jeux) + carrousel « Experts à suivre » (SUIVRE direct).
- **Dopamine** : aurora du fond qui dérive (16s/21s), CHARGER pulsé or en continu, press-scale universel (.92-.985) sur rangées/boutons/cartes, sheen sur le hero, rays derrière le n°1 du podium, pastilles non-lus pulsées, bannière stade sur le profil.
- **Fix majeur V3.5** : 43 clés de traduction manquantes ajoutées dans STR (fr/en/ar) — titres d'écrans, CTA onboarding, placeholder chat, notes roue/états.

## V4 — assets premium + web3 (cette livraison)
- **Coin R v4** (coin_r.svg + small) : 8 facettes rotatives sur la face, double reeding (grènetis fin + pointillé lumineux), gravure du mark en double offset (ombre portée dans le métal), spéculaire net + point de lumière, rim 4 stops or.
- **Badges v4** (102 fichiers regen) : fond intérieur en dégradé RADIAL (profondeur), arc de lumière supérieur (top-light white .22), rims plus lumineux, sheen renforcé (.2), legendary = double rim or clair, médaillon des divisions en double anneau ; plaques nation avec cadre or 3 stops. Blasons divisions resynchronisés.
- **Wheel frame v4** : 24 LED triple halo + cœur blanc, bezel or 3 stops, studs chrome 2 tons.
- **App icon v4** : anneau or dégradé + ligne de lumière + ombre portée du mark + glow teal riche.
- **Hologrid web3** (assets/fx/hologrid.svg) : grille perspective teal avec horizon lumineux — posée sur Splash, hub Jeux et écran Roue (opacité .55-.7).
- **Nav** : l'onglet central JEUX porte le **coin doré** (glow or) à la place de l'icône générique — demande explicite du founder.

## Contraintes intactes (ne pas régresser)
Zéro <text>/<filter>/rgba() dans les SVG livrés (exception : assets/clubs/ = fallbacks proto-only) · LAW-13 · violet limité Ultra+roue · disclaimers 18+ · chiffres LTR en AR · SPECS.md/COLORS.md/MAPPING.md/CLUBS.md restent la référence d'intégration.

## Artefact connu (prototype uniquement)
~48 resource_error console à l'hydratation (%7B%7B…%7D%7D) — le DOM final charge 100% des images ; rien à porter côté Flutter (documenté dans README_V3.md).
