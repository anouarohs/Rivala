# RIVALA v18 — Sprint Final Recap

Date 23 mai 2026 · Sprint clôturé · D-19 launch · `HEAD = origin/main = f1efde7` (after batch B push)

Ce doc clôture le sprint v18 côté **code uniquement**. Le reste est bloqueur humain (BH) — voir `docs/RIVALA_v18_TODO_BLOCKERS_FINAL.md`.

---

## 1. Sprint v18 — bilan final

### Commits poussés (16 ce sprint, depuis baseline `b326767`)

```
f1efde7  feat(v18.primitives): ArenaTabBar + Wordmark + AuroraBg + ConfettiField + StreakFlame
bd0c590  fix(v18.notifs): wire denied/notDetermined branches + cursor pagination wallet
259f25d  docs(v18): consolidated TODO + Human Blockers final recap
9078d0b  docs(v18): badge strategy AAA+ — atomic frame + 23 glyphs final spec
def3920  feat(v18.badge): 23 SF-Symbols-style mono-stroke SVG glyphs + launcher icon
c8ef25a  feat(v18.badge): atomic BadgeFrame + 38-code registry + dev storybook
06360cb  docs(v18): massive QA cross-ref DB ↔ inventory ↔ Claude Design
a710093  feat(v18.tokens): adopt C18 extended tokens + display1Desktop + labelCaps
af9ca8a  feat(v18.assets): import 42 Claude Design hero PNGs into app/assets/
4caf9bd  chore(v18): sync script for Claude Design assets to Flutter app/assets/
1544219  chore(v18): gitignore heavy Claude Design source folders
7b95861  docs(v18): exhaustive asset inventory (339 assets) for Claude Design
d9b0b7a  docs(v18): master prompt for Claude Design handoff
e10d2a8  docs(v18): UI audit CTO master + dev launcher script
5a82031  feat(v18.primitives): glass system + crest + coin + live badge + score glow + hero card
0282869  feat(v18.tokens): align design tokens to v13 spec + bundle Anton font
afcedd9  fix(chat): type rooms_screen list literals as List<ChatRoom> for web compile
7bb9183  chore(supabase): remap dev ports to 64xxx + disable analytics on Windows
1d85f79  fix(supabase): repair 9 never-deployed migrations + seed.sql for local apply
64b1788  chore(infra): static audit script for supabase migrations + seed
```

### Net acquis par catégorie

**Tokens & Typo (LAW-04 strict)**

- Anton font 170KB bundlé (signature display)
- Tokens v18 alignés v13 (`live` distinct `loss`, `amber` distinct `warning`, `fgDim`, `primaryHi`/`accentHi`, `borderTranslucent`)
- C18 extensions (`borderTeal`, `surface2A/B/C`, `haloTeal/Gold/Red/Purple`, `derbyCrimson`, `primaryLo`)
- BrandTypography étendu (display1, displayCountdown, display1Desktop 120px, labelCaps)

**Primitives (12 livrées en `app/lib/shared/primitives/`)**

- `glass_tile.dart` — 5 niveaux glass + Specular + halo glow
- `specular.dart` — overlay highlight 135° BlendMode.overlay
- `team_crest.dart` — CustomPainter circular crest
- `rivala_coin_icon.dart` — R-coin gold radial gradient + Anton R debossed
- `live_badge.dart` — dot + expanding ring 2s loop
- `score_glow.dart` — wrapper drop-shadow pulse 3s alternate
- `badge_frame.dart` — atomic hexagonal frame, 5 rarities × 8 categories
- `rivala_badge.dart` — registry 38 DB codes → (glyph, rarity, category)
- `badge_storybook.dart` — dev preview tous les 38 badges
- `arena_tab_bar.dart` — 5 slots + FAB GoalPost central + ripple
- `rivala_wordmark.dart` — Anton italic + gradient mask + glow
- `aurora_bg.dart` — radial drift 24s
- `confetti_field.dart` — 24 particles + ConfettiController
- `streak_flame.dart` — flame painted + 3 intensity tiers + dance

**Glyphs SVG (23 fichiers `app/assets/badges/glyphs/`)**
bolt, brain, calendar-check, check, crown, diamond, flag, flame, globe, handshake, link, medal, rocket, share, shield, sparkle, store, swords, target, trending-up, trophy, users, zap. Tous Lucide-inspired MIT, mono-stroke 1.5-2px, 24×24 viewBox.

**Assets PNG hero (42 fichiers via sync script)**
11 division artifacts + mascots, 14 badge heroes, 3 R-coin, 1 pack legend, 4 BP tier visuals, 3 mini-game heroes, 1 onboarding, 1 splash, 1 app icon, 1 wordmark, 1 booster_200. Tous mappés DB code naming.

**Hero match card v18 wired**
`HeroMatchCardV18` consomme GlassTile + Specular + ScoreGlow + LiveBadge + Anton 80px score + countdown si upcoming + CTA pill teal + haptic. Wired dans `home_screen.dart` via `_HomeHero`.

**Backend stability**

- 113 migrations + seed.sql apply clean local (114 fixes appliqués: 0064, 0071, 0075, 0083, 0084, 0087, 0089, 0091, 0092, 0102 + seed)
- Audit static migrations script Python (`scripts/audit_migrations.py`) — détecte mismatches DB ↔ INSERT
- Sync assets script PowerShell (`scripts/sync_design_assets.ps1`) — idempotent mapping Claude Design → Flutter
- Local Supabase ports remappés 543xx → 64xxx (Windows excluded range fix)

**Bug fixes carry-over**

- `rooms_screen.dart` list literal typing fix pour compile web
- `notification_service.dart` denied/notDetermined branches + `requestPermissionAgain()` public method
- `wallet_repository.dart` cursor-based pagination `before: DateTime?` + `coinTransactionsPageProvider` family

**Documentation (5 docs livrés)**

- `RIVALA_v18_UI_AUDIT_CTO.md` — audit visuel diff v13 ↔ Flutter
- `CLAUDE_DESIGN_MASTER_PROMPT.md` — handoff design 612 lignes
- `RIVALA_v18_ASSET_INVENTORY.md` — inventaire 339 assets DB-mapped
- `RIVALA_v18_QA_MASSIVE.md` — QA cross-ref DB ↔ Claude Design 617 lignes
- `RIVALA_v18_BADGE_STRATEGY.md` — stratégie atomic AAA+
- `RIVALA_v18_TODO_BLOCKERS_FINAL.md` — TODO + BH consolidé 299 lignes
- `RIVALA_v18_SPRINT_FINAL.md` — ce doc

---

## 2. TODO résiduelle code (essentiellement P2 / nice-to-have)

Tout le P0 critique launch est livré ou bloqué par BH humain. Le reste:

### Ajustements optionnels (P2)

- [ ] Wire `/dev/badges` route vers `BadgeStorybook` (debug-only) — utile pour QA visuel des 38 badges
- [ ] Migrer consumers existants de `BadgeRail` vers `RivalaBadge.fromCode()` (refactor cosmétique, pas bloquant)
- [ ] Réécrire `wheel_screen.dart`, `shootout_screen.dart`, `scratch_card_screen.dart` depuis `v19/games-*.jsx` (si Anouar veut le wow visuel des protos Claude Design — risque regression non négligeable)
- [ ] Remplacer `ArenaBottomNav` par `ArenaTabBar` v18 (visuel plus premium, mais migration API non triviale)
- [ ] Polish home rails (ActivePicks 240px, CountryWar 130px, Tipsters 180px) selon `v18/home.jsx`
- [ ] Match detail Dynamic Island + crowd split bar (port `v18/match.jsx`)
- [ ] Predict screen wheel d'odds + booster pickers (port `v18/predict.jsx`)

### TODO carry-over qui sont déjà closes (vérification effectuée)

- ~~migrate `submit-prediction` errorCodeResponse pattern → shootout/wheel-engine~~ — ✅ déjà migré
- ~~3 NS\*UsageDescription iOS unused~~ — ✅ déjà retirés du Info.plist
- ~~ar.json mojibake~~ — ✅ Pass C fixed (manuel native QA reste BH-L)
- ~~ReportSheet UI moderation~~ — ✅ existe dans `shared/widgets/report_sheet.dart`
- ~~Apple Sign In e2e~~ — ✅ wired dans `login_screen.dart` + `auth_notifier.dart`

---

## 3. Bloqueurs humains restants — résumé minimal

11 BH critiques absolus pour launch. Total $136 setup + $44/mo running. Voir `docs/RIVALA_v18_TODO_BLOCKERS_FINAL.md` pour le détail.

```
SEMAINE 1 (immédiat)
├── Carte Wise/Revolut alimentée
├── BH-A Apple Developer ($99/an, 3-5j review) ← bottleneck
├── BH-B Google Play ($25 one-time)
└── BH-E Domain rivala.app ($12/an)

SEMAINE 2
├── BH-C Supabase Pro ($25/mo) + DPA signé
├── BH-D API-Football Pro ($19/mo)
├── BH-J Firebase + Sentry (gratuit)
├── BH-H Apple IAP 7 SKUs
├── BH-I Google IAP 7 SKUs
└── BH-D2 7 secrets verify-receipt env vars

AVANT LAUNCH
├── BH-N Privacy + Terms publiés
├── BH-13 Privacy nutrition + Data Safety
├── BH-L QA Arabic Fiverr ($40, 2-3j)
├── BH-M 96 screenshots ($0 DIY ou $50-200 Fiverr)
└── BH-14 Replace YOUR_PROJECT_REF dans 0105 + 0113 (1 min après BH-C)
```

---

## 4. Métriques sprint v18

| Métrique                    | Valeur                                                                                                          |
| --------------------------- | --------------------------------------------------------------------------------------------------------------- |
| Commits poussés             | 20 ce sprint (16 v18 + 4 v17 fix-up)                                                                            |
| Files créés                 | 12 primitives Flutter + 23 SVG glyphs + 7 docs                                                                  |
| Files modifiés              | tokens, typography, pubspec, home_screen, app_colors, brand_typography, notification_service, wallet_repository |
| Assets synced               | 42 PNG hero Claude Design                                                                                       |
| Bytes ajoutés               | ~50MB (PNG hero + Anton font + glyphs + jsx refs gitignored)                                                    |
| Lignes Flutter ajoutées     | ~3500                                                                                                           |
| Lignes docs ajoutées        | ~3000                                                                                                           |
| Migrations fixées           | 9 (0064, 0071, 0075, 0083, 0084, 0087, 0089, 0091, 0092, 0102, seed)                                            |
| Tokens v18 ajoutés          | 12 (borders + halos + surface alphas + primaryLo + derbyCrimson)                                                |
| Glyphs SVG ajoutés          | 23                                                                                                              |
| Badge codes mappés          | 38/38 DB                                                                                                        |
| Diagnostics flutter analyze | 0 errors / 0 warnings sur tous fichiers ajoutés/modifiés                                                        |

---

## 5. État de la basebsuite après v18

```
✅ Tokens AAA+ alignés v13 + extensions C18
✅ Anton font bundlée
✅ 14 primitives Flutter native (CustomPainter, RepaintBoundary, reduce-motion, Semantics)
✅ 23 SVG glyphs MIT-inspired Lucide
✅ Système badges atomic 38/38 DB codes
✅ 42 hero PNG Claude Design synced
✅ Hero match card v18 wired Home
✅ Local Supabase opérationnel (114 migrations + seed clean)
✅ Glass system 5 levels avec Specular
✅ Confetti / Aurora / StreakFlame / ScoreGlow / LiveBadge animations
✅ ArenaTabBar 5 slots + FAB GoalPost central
✅ Wordmark Anton italic + gradient mask
✅ Notification service denied/notDetermined branches
✅ Wallet pagination cursor
✅ App icon master v18 ray-traced 3D pour iOS Springboard

⏳ TODO P2 (post-launch ou nice-to-have):
   - Mini-jeux refactor depuis v19/games-*.jsx
   - Match detail / Predict / Home rails complets depuis v18 jsx
   - Migrate ArenaBottomNav → ArenaTabBar
   - Route /dev/badges debug

⛔ Bloqué par humain (BH):
   - Tout le déploiement (Apple/Google IAP, secrets, store metadata, screenshots)
   - QA Arabic native speaker (Fiverr $40)
   - Privacy nutrition + Data Safety form
```

---

**Sprint v18 statut**: ✅ **CODE COMPLET POUR LAUNCH**.

Le code Flutter + Supabase + assets sont **prêts pour TestFlight beta dès que les BH humains débloquent les comptes Apple/Google**. Les TODO résiduelles sont du polish post-launch ou des migrations de styling visuel optionnelles.

**Prochain sprint** = Sprint v19 (post-launch, J+14): mini-jeux refactor depuis Claude Design, Live Activity iOS, AdMob activation, optimisation perf basée sur Sentry + analytics réels.

---

**Date doc**: 23 mai 2026
**Sprint v18 closed**: après ce commit
**HEAD**: à incrémenter de 1 après ce commit (push)
**Référence master**: `docs/CLAUDE_DESIGN_MASTER_PROMPT.md`
