# S105 — LE CONTRAT CRAFT PREMIUM (v2.0 visuel)

> 2026-07-05 · Issu d'une recherche experte citée (Linear, Apple Sports,
> Family, Things 3, Material 3, Apple HIG — URLs en fin). Condensé ici pour
> ne jamais re-scraper. **À passer sur CHAQUE écran** de la refonte visuelle.
> Principe : le premium n'est pas AJOUTÉ (glow), il est **soustrait puis
> systématisé**. Le « cheap » = valeurs arbitraires (radius mixtes, tailles
> au hasard, contrastes plats) — l'œil le ressent sans le nommer.

## Comment VOIR un écran (outillage S105)
`test/helpers/load_fonts.dart` charge les vraies polices dans le moteur
golden. Écrire un golden plein-écran (`test/golden/*_fullscreen_golden_test.dart`,
iPhone 14 = physicalSize 1170×2532 @3x) + `pumpAndSettle(32ms)` pour LANDER
l'entrée flutter_animate (sinon contenu à opacity 0 = faux « écran vide »,
piège vécu S105). Regarder le PNG → diagnostiquer contre le checklist.
⚠️ `.tr()` n'est pas résolu dans le harness (clés brutes affichées) — juger
le LAYOUT, pas le texte.

## LE CHECKLIST — 12 règles chiffrées (par écran)
1. **Marge d'écran = 16px** (hero 20). Tout espacement ∈ {4,8,12,16,24,32,48}. Rien au hasard.
2. **Interne ≤ externe** : gap DANS un groupe ≤ gap AUTOUR du groupe (sinon les groupes se dissolvent = « flotte »).
3. **≤ 4 tailles de texte** + **3 graisses** (400/500/600) par écran.
4. **Opacités texte 100 / 64 / 40 / 24 %** — blanc TEINTÉ (tire vers le bleu/teal), pas gris pur.
5. **Line-height body 1.5** (multiple de 4px) ; body **≥16px** (sinon zoom iOS = cheap).
6. **Élévation = surface plus claire (+5-8% luminance) + hairline 1px**, PAS d'ombre sur les cartes (sur fond sombre l'ombre paraît fausse).
7. **Ombres multi-couches teintées** UNIQUEMENT sur overlays flottants (sheet/dialog/popover) : `0 1px 2px .30 / 0 4px 8px .25 / 0 16px 32px .20`, teinte `rgba(5,14,18,X)` pas noir pur.
8. **Une échelle de radius** {8,12,16,pill} + **nested : interne = externe − padding** (le tell #1 du cheap = radius incohérents).
9. **Tabular figures** sur TOUT nombre qui change (score/cote/coins/timer/rang). ✅ déjà dans BrandTypography.mono/speed/display1/countdown/swagger.
10. **CLS ~0** : dimensions réservées + skeleton de la TAILLE EXACTE du contenu (shimmer >300ms, garder bordures visibles).
11. **Touch ≥44pt**, ≥8px entre cibles, focus rings jamais supprimés.
12. **Transitions 150-300ms**, ease-out entrée / ease-in sortie, transform+opacity only ; durée sortie = 60-70% de l'entrée. (RivalaTokens couvre déjà ça.)

## Ladder de surfaces Rivala (dérivé de l'anchor #050E12 — à valider OLED)
L0 `#050E12` canvas · L1 `#0A151A` app bg · L2 `#0F1B21` carte · L3 `#142127`
carte élevée · L4 `#18262D` overlay. Hairline `#1E2A30` ou teal 8%
`rgba(20,231,184,0.08)`. **Élévation = monter d'un niveau, pas ajouter une ombre.**
(Les AppColors surface2/surface3 existants sont proches — auditer/aligner.)

## Les 8 anti-patterns cheap (le « cheap-o-mètre »)
1. Gradient violet générique (Rivala OK : violet = Ultra/wheel only).
2. **Radius incohérents** (#1).
3. Stroke widths d'icônes mélangés / familles multiples.
4. Aucune hiérarchie (tout même taille/graisse/couleur).
5. Ombre noire pure sur fond sombre (« boueuse ») + ombre unique forte.
6. Contenu qui saute au chargement (pas de tabular, pas de dims réservées).
7. Hex codés en dur au lieu de tokens sémantiques.
8. États bâclés (loading/empty/error oubliés), emoji comme glyphe fonctionnel.

Test rapide : radius cohérents ? chiffres qui sautent ? hiérarchie de contraste ? violet générique ? — 4 non = premium.

## État Rivala vs checklist (audit honnête onboarding, golden réel)
- ✅ L'écran onboarding langue est **bien fait** (cartes premium, hiérarchie, radius cohérents) — le « cheap » ressenti vient surtout du WEB et de la cohérence systémique, PAS des écrans mobiles individuels bien primitivés.
- ✅ Tabular figures : couverts (mono/speed/display1/countdown/swagger).
- ⏳ **À systématiser** : un token `Spacing` disjoint {4,8,12,16,24,32,48} + marge 16px (bannir les paddings au jugé) ; le ladder de surfaces aligné ; opacités texte 4-niveaux 100/64/40/24 en tokens ; audit radius (échelle unique + nested).
- ⏳ **Web** : appliquer le checklist route par route (la surface que le founder juge) — commencé (floodlight-card, score-numerals, anti-cheap pass).

## Prochains lots (refonte visuelle, ordre d'impact)
1. Tokens systémiques : `theme/spacing.dart` + opacités texte 4-niveaux + ladder surfaces aligné → la base « valeurs non arbitraires ».
2. Goldens plein-écran des 4 écrans clés (home, wallet, prediction sheet, leaderboard) → diagnostic réel contre le checklist.
3. Passe écran-par-écran gatée, un golden avant/après par écran (preuve visuelle).
4. Web : checklist sur chaque route restante.

## Sources
Linear DESIGN.md (VoltAgent) · « rise of Linear-style design » (Medium) ·
ui-ux-pro-max SKILL.md · Concentric Border Radius (unlimited.studio, 92learns,
nilcoalescing) · Dark Mode Design Systems (Muzli) · multi-layer shadows
(designsystems.surf) · Apple HIG Materials · Material 3 color roles · 8pt grid
(rejuvenate, Cieden) · touch targets (LogRocket). URLs complètes : transcript
scout S105.
