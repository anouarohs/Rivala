# ROADMAP — Rivala mobile (proposition CTO)

## V1.0 — MVP (lancement)
- Auth Supabase + onboarding (choix nation → badge nation offert)
- Home : mining (tap + énergie + cap 500), odometer, quêtes statiques
- Matchs : live scores API-Football (websocket/poll 15 s), à venir, classements 6 ligues
- Picks coins virtuels (1/X/2 + montants), règlement auto au coup de sifflet
- Profil : XP, divisions, 20 premiers badges
- Arena : salon unique par match live
- Splash animé + branding

## V1.1 — Social (S+4)
- Salons nations + ligues (menu SALONS groupé), chips rôles, pick partagé dans le chat
- Classement rivaux pays/ligue/monde + podium
- Stand tipster : profil vérifié, follow, forme WLD, derniers picks

## V1.2 — Dopamine (S+8)
- Rival Wheel (spin quotidien) + Tir au But (défi quotidien)
- Hub JEUX au centre de la nav, gains du jour
- Level-up overlay + confettis + count-up partout
- 51 badges complets + modal détail

## V2.0 — Monétisation (S+12)
- Boutique packs coins (IAP), Battle Pass 50 paliers, stand payant 49 R/mois (rev-share tipster)
- Badges premium (adfree, founding supporter)
- Event WC2026 : badges saisonniers, tournoi de picks

## Risques & décisions
- Logos clubs : marques déposées — usage type livescore OK, valider CGU avant boutique de collectibles.
- IDs API-Football CAF à re-vérifier (`GET /teams?search=`) — fallback SVG local couvre.
- Anti-gambling : review App Store/Play — garder le lexique pick/coins virtuels partout (bloquant).
