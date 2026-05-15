# RIVALA v14 — PREMIUM OVERHAUL · MATRICE CTO MULTI-PROFIL

**Date** : 2026-05-15
**Auteur** : Opus 4.7 — mode CTO matriciel
**Cible** : Hard launch 13 juin 2026 (Maroc vs Brésil, WC2026)
**État audité** : repo S80 (227 Dart, 75 migrations, 20 EFs) · design v13 livré mais insatisfaisant

---

## 0. POURQUOI CE DOC EXISTE

Tu (Anouar) viens de me dire textuellement :

> "rien n'ai fais pr une app premium tu dois check tt les fichier et refaire sa proprement on dois avoir une app premium dans tt et web compagnon pareil. brainstorm matrixiel multi cto profil master designer master web dev master mobile dev etc.. aussi le bouton milieu navbar fais tres cheap (cage au but etc..)"

Tu as raison sur les 6 axes que j'ai pu vérifier dans le repo :

| # | Problème vérifié | Preuve dans le code | Pourquoi c'est cheap |
|---|---|---|---|
| 1 | **Logo R** existe en SVG mais jamais wiré dans Flutter | `claude_design_v11/v13-glyphs.jsx` (3 variants définis) — aucun équivalent dans `app/lib/shared/widgets/` ni dans `assets/` | L'app charge `Icons.home_rounded` Material Icons → l'identité visuelle de Rivala n'apparaît jamais dans l'app native |
| 2 | **Bouton central navbar** = cage au but | `app/lib/shared/widgets/goal_post_icon.dart` `CustomPainter` qui dessine 4 poteaux + 5×5 crosshatch | À 65×65 la trame du filet devient illisible — on dirait du fil de fer rouillé, pas une icône |
| 3 | **Dynamic Island** fake | `app/lib/shared/widgets/dynamic_island.dart` = juste un `AnimatedContainer` noir 32px de haut | Apple Live Activities (ActivityKit) jamais implémenté · Android : pas de persistent notification media-style |
| 4 | **Wheel game** | `rival_wheel_screen.dart` (671 lignes) — pie chart 2D plat | Pas de perspective 3D, pas de poids/friction, pas de son, pas de crescendo haptique |
| 5 | **Shootout** | `shootout_screen.dart` (656 lignes) — grille 3×3 boutons | Visuel de tic-tac-toe scolaire. Pas de POV striker, pas de trajectoire de balle, pas de keeper qui plonge |
| 6 | **Web companion** | `web/src/app/` ne contient que `/tipsters/[username]`, `/boost`, `/support`, `/privacy`, `/terms` | Aucune page `/match/[id]`, `/derby/[id]`, `/leaderboard`, `/totw/[week]`, `/u/[username]` consumer-facing. Aucun viewer de stat-card 9:16 partageable |

Conclusion : **v12+v13 ont rebrandé la HTML preview mais n'ont rien implémenté côté natif/web**. Le design system existe en JSX, le code Flutter utilise toujours Material Icons + un CustomPainter de filet de foot. Il faut un sprint dédié au portage premium.

---

## 1. EXECUTIVE DIAGNOSIS — l'effet "cheap" en 5 mots

| Symptôme | Cause racine | Fix structurel |
|---|---|---|
| "Tout se ressemble" | Pas de **moment hero unique** par écran | 1 hero focal par surface, le reste secondaire (-30% visual weight) |
| "Pas premium" | **Material Icons** (Home, Star, Chat, Account) | Système d'icônes custom SVG (Rivala Icons v1) — 24 glyphes signés |
| "Cage cheap" | **CustomPainter crosshatch** à petite taille | Nouveau bouton central : un coin gold 3D du wallet OU un diamant action OU un simple "play" sport (cf. §3.2) |
| "DI fake" | **AnimatedContainer** statique | Vraie iOS Live Activity (ActivityKit Swift) + Android `MediaStyle` notification (cf. §3.3) |
| "Wheel scolaire" | **Pie chart 2D** | Roue 3D tilt-perspective + lights + audio + haptic crescendo (cf. §3.4) |

---

## 2. MATRICE CTO — 7 PROFILS À CHANNEL

Ce n'est pas un PM senior ou un dev senior. C'est **7 spécialistes top-tier** qui doivent chacun apporter leur regard. Quand tu lances Claude Code (Opus 4.7) sur le sprint v14, tu lui demandes de **switcher de chapeau** à chaque problème.

### CTO-1 · Brand & Identity Director
**Modèle mental** : Michael Bierut (Pentagram), Aaron Draplin, équipe identité Apple Park.
**Mission** : un système d'identité qui survit du favicon 16×16 jusqu'au billboard 8m. Cohérence absolue entre app icon, splash, navbar, OG image, watch face.

**Livrables CTO-1** :
- 1 R-monogramme **canonique** (`/identity/r.svg`) avec règles de scaling (16, 24, 32, 48, 64, 128, 256, 512, 1024)
- 3 variants validés : `r-mono` (1 couleur, navbar), `r-coin` (3D doré, wallet/iap), `r-ball` (R dans ballon, app icon)
- 1 wordmark `RIVALA` (Anton ou custom — décision §5)
- App icon iOS adaptatif (light/dark/tinted iOS 18+) et Android adaptive (foreground + background séparés)
- Splash écran : statique iOS LaunchScreen.storyboard + Android splash drawable (pas d'animation au boot — Apple HIG)
- OG image template 1200×630 (Next.js OG image function)
- Favicon multi-format : `favicon.ico`, `apple-touch-icon-180.png`, `manifest-icon-512.png`

### CTO-2 · Master Mobile Engineer (Flutter)
**Modèle mental** : Filip Hracek, Tim Sneath, équipe Flutter Folio.
**Mission** : porter le design v13 JSX en Flutter natif sans compromis sur perf et touchabilité. Garder 60fps sur Moto G Power 2023.

**Livrables CTO-2** :
- `lib/shared/identity/rivala_icons.dart` — registre Flutter de tous les glyphes SVG via `flutter_svg` (24 icônes core)
- Remplacement de **tous** les `Icons.xxx` Material par `RivalaIcons.xxx`
- `lib/shared/widgets/rivala_logo.dart` — R glyph + wordmark, variants `mark`, `mono`, `coin`, `wordmark`
- Refonte `arena_bottom_nav.dart` — center button = nouveau pattern (cf. §3.2)
- Refonte `dynamic_island.dart` + pont natif iOS ActivityKit (cf. §3.3)
- Refonte `goal_post_icon.dart` → soit suppression, soit redéfinition stricte (rôle restreint au logo Shootout game uniquement)
- 3 games refondus (`rival_wheel_screen.dart`, `shootout_screen.dart`, `scratch_card_screen.dart`) — cf. §3.4

### CTO-3 · Master Web Engineer (Next.js)
**Modèle mental** : Lee Robinson (Vercel), Theo Browne, Linear web team.
**Mission** : un compagnon web qui **vaut un partage** sur X/Threads/WhatsApp. Apple Sports niveau de polish.

**Livrables CTO-3** :
- Routes consumer-facing à créer dans `web/src/app/` :
  - `/match/[id]` — Live Match Center web (score géant, lineups, picks split, commentaire)
  - `/derby/[slug]` — Landing page derby (CAN, WC2026) avec countdown hero
  - `/u/[username]` — Profil user public (alias court de `/tipsters/[username]`)
  - `/leaderboard` — Classement public (PAYS/MONDE/TIPSTERS — semaine en cours)
  - `/totw/[year]/[week]` — Page TOTW avec gagnant + 4 nominés
  - `/share/[card_id]` — Viewer de stat-card 9:16 + bouton download PNG
- `web/src/components/RGlyph.tsx` — port React du SVG v13-glyphs
- Theme : Tailwind config aligné sur les tokens v11 (C, GRAD, T, R, SP) — pas de drift
- OG dynamic per route (Next.js `generateMetadata`)
- ISR sur les pages tipster/match (revalidate 60s)
- Polish typographique : Anton pour les hero scores, Inter pour body, JetBrains Mono pour stats

### CTO-4 · Motion & Interaction Designer
**Modèle mental** : Pasquale D'Silva, Vincent Le Moign, Rauno Freiberg, équipe Arc Browser.
**Mission** : chaque interaction doit avoir un **micro-moment** qui ravit. Pas du Lottie surchargé — du spring physics propre.

**Livrables CTO-4** :
- Specs d'animation par interaction (durations + curves dans un seul fichier `motion_spec.md`)
- Token system de motion : `Motion.swift`, `Motion.snap`, `Motion.cinema`, `Motion.celebration`
- Haptic patterns : `HapticEngine.light()`, `.tick()`, `.notch()`, `.success()`, `.celebrate()` (mapping iOS `UIImpactFeedbackGenerator` + Android `VibrationEffect`)
- Sound design (cf. CTO-7) intégré sur 12 micro-events (coin earned, pick locked, goal, level up, etc.)

### CTO-5 · Master Game Designer (mini-games)
**Modèle mental** : équipe Coinflip iOS, équipe Robinhood crypto reveal, gameplay UX Hipster Whale (Crossy Road).
**Mission** : 3 jeux qui donnent envie de revenir. Premium feel sans sleaze casino.

**Livrables CTO-5** (cf. §3.4 pour détails) :
- **Wheel** : roue 3D tilt-perspective, segments en pétales avec rim light, marqueur top fixe, sound + haptic crescendo, slowdown ease-out 4s, big reveal moment
- **Shootout** : POV striker tier-3 (caméra depuis derrière le ballon), 3×3 zones visualisées sur le but, animation gardien plongeon avec slow-mo si goal, vibration camera-shake, particle confetti
- **Scratch card** : carte 9:16 holographique style FUT, geste swipe-to-reveal avec masked image + ParticleEmitter sous le doigt, gros reveal moment au-dessus de 60% scratched

### CTO-6 · Live Activities & Notifications Engineer
**Modèle mental** : équipe ActivityKit Apple, équipe Glance Android.
**Mission** : que la lockscreen et la Dynamic Island deviennent une raison à part entière d'avoir Rivala installé.

**Livrables CTO-6** :
- iOS : module Swift natif ActivityKit avec 2 Live Activities :
  - `MatchActivity` (déclenchée kickoff, kill 90'+stoppage)
  - `PickActivity` (déclenchée au lock, kill au settle)
- Android : `Notification.MediaStyle` persistent pour les mêmes events
- Flutter ↔ iOS bridge via Pigeon ou Method Channel (`live_activities` plugin Flutter pub.dev existe)
- États de la DI iOS : `compact leading`, `compact trailing`, `minimal`, `expanded` — 4 layouts à designer
- Logique d'override : si user a déjà DI Apple Music/Maps → respecter la priorité système

### CTO-7 · Sound Designer + Acoustic Director
**Modèle mental** : Walter Werzowa (Intel bong), Hans Zimmer Studio, équipe Audio Apple.
**Mission** : un audio brandé que tu reconnais en aveugle.

**Livrables CTO-7** :
- 1 mnémonique sonore "Rivala" 0.8s (joué au splash + au goal score) — équivalent du Netflix "ta-dum"
- 12 SFX UI courts (`coin_earn.m4a`, `pick_lock.m4a`, `goal_received.m4a`, `level_up.m4a`, `wheel_tick.m4a`, `wheel_reveal.m4a`, `shoot_kick.m4a`, `shoot_save.m4a`, `shoot_goal.m4a`, `scratch_swipe.m4a`, `scratch_reveal.m4a`, `streak_extend.m4a`)
- Tous en m4a 64kbps mono, peak normalized -3dB, total < 200KB bundle
- Tous toggleables via `settings.sound_effects_enabled` (default ON, opt-out facile)
- Mixage cohérent : -12 LUFS sur SFX, mnémonique -8 LUFS

---

## 3. PROBLEM-BY-PROBLEM PREMIUM SPEC

### 3.1 — SYSTÈME D'IDENTITÉ COMPLET (Brand)

**Audit actuel** :
- Logo wordmark "RIVALA" Anton existe en HTML preview mais **pas dans le bundle Flutter**
- `assets/images/` contient des images mais aucun SVG canonique du R
- App icon actuel = placeholder (à vérifier dans `ios/Runner/Assets.xcassets/AppIcon.appiconset/`)
- Favicon web : non documenté

**Spec premium** :

#### 3.1.a Le R canonique
- Format : **SVG 64×64 viewBox** (puis exportable 16→1024 PNG)
- Construction : R géométrique strict, terminaisons à 45°, contre-forme respirée
- 3 variants validés à choisir avec Anouar (cf. §5 décisions) :

| Variant | Use cases | Hex base | Description |
|---|---|---|---|
| `r-mono` | navbar, settings, footer web | `#E6FFF7` (sur fond sombre) ou `#0A0A0A` (sur fond clair) | R seul, 1 couleur, 60px optical size |
| `r-coin` | wallet, IAP store, coin chip | gradient `#FFE36A → #F5C518 → #8E6713` | R embossé dans pièce dorée 3D, rim light, drop shadow |
| `r-ball` | app icon iOS/Android, favicon, OG | gradient cyan-teal + ballon hexagonal en arrière-plan | R sur ballon de foot vectoriel, halo cyan |

Le v13-glyphs.jsx contient déjà les 3 SVG corrects. Il faut juste :
1. Les exporter en `.svg` purs dans `app/assets/identity/`
2. Les wirer dans Flutter via `flutter_svg`
3. Les wirer dans Next.js via `<RGlyph variant="..." />`

#### 3.1.b App icon iOS — adaptatif iOS 18
3 layers à fournir :
- `LightAppearance` : R-ball variant sur fond gradient teal-to-navy
- `DarkAppearance` : R-ball variant sur fond noir avec rim teal
- `TintedAppearance` : R-ball monochrome (Apple applique sa propre teinte)

Sizes générées (Asset Catalog) :
- 1024×1024 (App Store)
- 180×180 (@3x iPhone)
- 120×120 (@2x iPhone)
- 167×167 (@2x iPad Pro)
- 152×152 (@2x iPad)
- 76×76 (@1x iPad legacy)

#### 3.1.c App icon Android — adaptive
- `ic_launcher_foreground.xml` : R-ball clipped à 72×72dp dans safe zone 108×108dp
- `ic_launcher_background.xml` : gradient solide cyan→navy
- `ic_launcher_monochrome.xml` : R-ball mono pour Android 13+ themed icons
- Sizes : `mipmap-mdpi/hdpi/xhdpi/xxhdpi/xxxhdpi`

#### 3.1.d Favicon web + OG
- `/web/public/favicon.ico` : R-mono 32×32 (Windows shortcut compat)
- `/web/public/apple-touch-icon.png` : 180×180 R-ball
- `/web/public/icon-192.png`, `icon-512.png` : PWA manifest
- `/web/src/app/icon.tsx` : Next.js dynamic icon
- `/web/src/app/opengraph-image.tsx` : 1200×630 OG dynamic (template avec R + wordmark + tagline)

**Coût** :  6h (CTO-2 + CTO-3 parallèle) sans designer humain externe.

---

### 3.2 — BOUTON CENTRAL NAVBAR (kill the cage)

**Diagnostic** : `goal_post_icon.dart` dessine 4 poteaux verticaux + 6 lignes horizontales + 5 lignes verticales en `Paint.strokeWidth = 0.4`. À 65×65 visible sur iPhone 13 mini, ça fait **3px effectifs entre poles** — le crosshatch devient un blob gris. Le `PulseRipple` autour aggrave la perception "fil de fer rouillé".

**3 options premium proposées** (à trancher §5) :

#### Option A — "Coin Drop" (recommandé pour économie-first)
Le bouton central est un **R-coin** 3D doré (50×50) qui flotte au-dessus du dock. C'est la pièce du wallet incarnée. Quand on tap → ouvre le hub Arena (missions/jeux/wallet).

**Pourquoi c'est fort** :
- Cohérent avec l'économie (R = monnaie de l'app, R = nom de l'app)
- Reconnaissable même au scroll fortuit (rappelle Tinder swipe, Cashapp $)
- Anime "spin slow" quand le user a un wheel free disponible
- Devient "rouge" quand match live (status priority)

**Spec** :
- Background : gradient radial `#FFE36A → #F5C518 → #8E6713` (rim métal)
- R debossé centré, drop shadow `0 6px 20px rgba(245,197,24,.35)`
- Hover/focus state : scale 1.06 + boost rim
- Tap state : scale 0.94 + haptic medium
- Indicateur "live" : ring rouge 2px externe quand `hasLive`
- Indicateur "free spin" : tiny dot teal top-right

#### Option B — "Diamond" (Apex Legends/FUT vibe)
Un diamant à 4 facettes en gradient teal/cyan, qui scintille subtilement. Pas de glyph dedans. C'est le **pur indicateur "+"** d'action.

**Pourquoi c'est fort** :
- Iconique tier-3 gaming (FIFA Ultimate Team Loot Pack)
- Universel — pas de connotation foot, donc cross-cultural (MENA + Francophone)
- Animation de facets qui scintillent = très premium

**Spec** :
- 4 triangles isocèles formant un losange 60×60
- Chaque triangle gradient indépendant (face top brillante, faces latérales medium, face bottom sombre)
- Animation "scintille" 6s loop ease-in-out : highlight blanc sweep à travers les 4 faces
- Pas de glyph centré
- Indicateur live : un des 4 triangles devient rouge cycle 1.5s

#### Option C — "Halo Action" (Linear/Arc vibe, minimal)
Un **cercle solide teal/cyan** 56×56 avec un simple "+" Inter 28px centré. Aura halo teal qui respire. Quand `hasLive` → rouge.

**Pourquoi c'est fort** :
- Minimalisme assumé, ne crée pas de bruit visuel
- Lecture immédiate "action ici"
- Compatible RTL sans modification
- Le plus simple à porter — moins de risque visuel

**Spec** :
- Background : solide `#14E7B8` ou gradient teal subtil
- Glyph : `+` Inter Bold 28px blanc
- Halo : `box-shadow: 0 0 24px rgba(20,231,184,.4)` qui pulse 2s
- Live state : background `#FF4757`, halo rouge
- Pas d'animation par défaut — sobre

**Reco CTO-7 (matrix consensus)** : **Option A (R-Coin)**.
Cohérence économique + brand identity + reconnaissance instant. Le coin EST le produit Rivala.

---

### 3.3 — DYNAMIC ISLAND ÉPIQUE (la vraie)

**Diagnostic** : actuellement c'est juste une `AnimatedContainer` Flutter qu'on overlay sur l'UI Flutter. Ce n'est **pas** une vraie Dynamic Island iOS — elle reste affichée même quand l'utilisateur quitte l'app, parce qu'il n'y a pas eu d'intégration `ActivityKit`.

**Conséquence** : sur un iPhone 14+ avec une vraie DI matérielle (le notch pilule en haut), l'utilisateur voit **deux** îlots simultanés (le vrai + le fake Flutter). C'est embarrassant.

**Spec premium — la vraie intégration** :

#### 3.3.a iOS — ActivityKit natif Swift
Créer un module iOS Widget Extension qui définit 2 Live Activities :

```swift
// ios/RivalaLiveActivities/MatchActivity.swift
import ActivityKit
import WidgetKit
import SwiftUI

struct MatchActivityAttributes: ActivityAttributes {
    public typealias ContentState = MatchState
    
    public struct MatchState: Codable, Hashable {
        let homeTeam: String
        let awayTeam: String
        let homeScore: Int
        let awayScore: Int
        let minute: Int
        let status: String // "live" | "halftime" | "ft"
        let myPickStatus: String? // "winning" | "losing" | nil
        let lastEvent: String? // "GOAL" | "RED" | "VAR" | nil
    }
    
    let matchId: String
    let leagueName: String
}

struct MatchActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: MatchActivityAttributes.self) { context in
            // Lock screen / banner
            MatchLockscreenView(state: context.state)
        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded
                DynamicIslandExpandedRegion(.leading) { TeamBadge(team: context.state.homeTeam) }
                DynamicIslandExpandedRegion(.trailing) { TeamBadge(team: context.state.awayTeam) }
                DynamicIslandExpandedRegion(.center) {
                    Text("\(context.state.homeScore) — \(context.state.awayScore)")
                        .font(.custom("Anton", size: 32))
                }
                DynamicIslandExpandedRegion(.bottom) {
                    if let event = context.state.lastEvent {
                        Label(event, systemImage: "soccerball.inverse")
                    }
                }
            } compactLeading: {
                TeamBadge(team: context.state.homeTeam, size: 16)
            } compactTrailing: {
                Text("\(context.state.homeScore)–\(context.state.awayScore)")
                    .font(.custom("JetBrainsMono-Bold", size: 13))
            } minimal: {
                if context.state.lastEvent == "GOAL" {
                    Image(systemName: "sparkles")
                } else {
                    Text("\(context.state.minute)'")
                }
            }
        }
    }
}
```

Côté Flutter, utiliser le package `live_activities` (pub.dev existant) avec un service `LiveActivityService` :

```dart
// app/lib/core/services/live_activity_service.dart
class LiveActivityService {
  final _plugin = LiveActivities();

  Future<String?> startMatchActivity(MatchActivityData data) async {
    return await _plugin.createActivity(
      'MatchActivity',
      data.toMap(),
      removeWhenAppIsKilled: false,
    );
  }

  Future<void> updateMatchActivity(String activityId, MatchActivityData data) async {
    await _plugin.updateActivity(activityId, data.toMap());
  }

  Future<void> endMatchActivity(String activityId) async {
    await _plugin.endActivity(activityId);
  }
}
```

**Triggers** :
- Push from `send-push-notification` EF avec payload spécial Live Activity (Apple ne route pas via FCM — direct APNs ou via OneSignal)
- Goal scored → update DI avec `lastEvent: "GOAL"` + animation pulse rouge
- Halftime → update `status: "halftime"`
- Full time → endActivity après 30s

#### 3.3.b Android — Notification.MediaStyle persistent
Android n'a pas de "Dynamic Island", mais on peut faire un équivalent avec une **notification persistante MediaStyle** qui montre score live + actions :

```kotlin
// android/app/src/main/kotlin/com/rivala/app/MatchNotificationService.kt
fun showMatchNotification(matchData: MatchData) {
    val notification = NotificationCompat.Builder(this, MATCH_CHANNEL)
        .setSmallIcon(R.drawable.ic_rivala_mono)
        .setLargeIcon(BitmapFactory.decodeResource(resources, R.drawable.match_thumb))
        .setStyle(androidx.media.app.NotificationCompat.MediaStyle()
            .setShowActionsInCompactView(0, 1, 2))
        .setContentTitle("${matchData.homeTeam} — ${matchData.awayTeam}")
        .setContentText("${matchData.homeScore}–${matchData.awayScore} · ${matchData.minute}'")
        .setOngoing(true)
        .addAction(R.drawable.ic_chat, "Chat", chatIntent)
        .addAction(R.drawable.ic_pick, "Pick", pickIntent)
        .addAction(R.drawable.ic_close, "Hide", dismissIntent)
        .setColor(0xFF14E7B8.toInt())
        .build()
    
    NotificationManagerCompat.from(this).notify(MATCH_NOTIFICATION_ID, notification)
}
```

#### 3.3.c Suppression du faux DI Flutter
Le fichier `app/lib/shared/widgets/dynamic_island.dart` est **supprimé** (ou réduit à un widget de debug/preview qui n'apparaît que dans le Tweaks dev panel). En production, la DI iOS est gérée 100% côté natif Swift.

**Coût** : 16h (CTO-2 + CTO-6 collab). Bloquant : HUMAN-A (Apple Developer Account avec capability Push to Start activée).

---

### 3.4 — LES 3 MINI-JEUX EN MODE PREMIUM

#### 3.4.a Wheel — refonte cinéma

**Diagnostic actuel** : `rival_wheel_screen.dart` (671 lignes) implémente une roue 2D plate avec 8 segments coloriés et un pointeur stationnaire. Aucun feel premium.

**Spec v14** :

| Élément | Avant | Après |
|---|---|---|
| Perspective | Vue de dessus 2D plate | Tilt 25° + ombre projetée elliptique |
| Segments | 8 secteurs uniformes | 8 pétales rim-light or, chaque pétale a sa face gauche/droite/sommet/base (4 triangles par pétale = 32 triangles total) |
| Pointeur | Triangle blanc statique en haut | Marker doré 3D fixe au top, qui s'incline 2° à chaque "tick" sur un segment |
| Animation spin | `AnimationController` 3s linéaire | Spin 4.2s ease-out-cubic-bezier(.16, 1, .3, 1) avec décélération non-linéaire. 8 ticks haptiques répartis non-uniformément (resserrés en fin) |
| Audio | Aucun | `wheel_tick.m4a` à chaque pétale franchi (0.06s click), `wheel_reveal.m4a` au stop (1.2s glissando + reveal coin) |
| Reveal | Snackbar "Tu as gagné X coins" | Modal 90% screen + CoinIcon size 120 + Anton 96px "+X" + confetti burst 2s + push to ledger animation (-1 coin from balance, +X balance) |
| State pré-spin | Bouton "Spin" plein | Bouton "Spin" avec ring qui se charge en 3s, sound de tension faible |

**Architecture technique** :
- `lib/features/missions/presentation/widgets/wheel_3d_painter.dart` (CustomPainter avec perspective transform)
- `lib/features/missions/presentation/widgets/wheel_reveal_modal.dart`
- `lib/core/services/audio_service.dart` (haptic + SFX)
- Asset SFX dans `app/assets/audio/wheel/`

#### 3.4.b Shootout — refonte POV stade

**Diagnostic actuel** : `shootout_screen.dart` (656 lignes) — c'est une grille 3×3 de boutons "Tap pour tirer". Tic-tac-toe scolaire.

**Spec v14** :

| Élément | Avant | Après |
|---|---|---|
| Vue caméra | Top-down 3×3 grid | POV derrière le ballon (caméra basse, but devant, 60° d'inclinaison) |
| Représentation but | 9 carrés boutons | But 3D filaire (poteaux + filet) avec 9 zones overlay translucides qui s'activent au survol/focus |
| Ballon | Pas représenté | Ballon de foot 3D au premier plan, qui s'éloigne après "tap" |
| Gardien | Pas représenté | Sprite 2D goalkeeper animation 4 frames (idle, dive-left, dive-right, dive-center). Animé en sync avec target |
| Animation tir | Snackbar "Goal !" ou "Save" | 1.8s : ballon part en trajectoire arc, caméra suit avec shake léger, goal/save anim, slow-mo 0.3s sur le contact, particle confetti si goal, sound de stade |
| Audio | Aucun | `shoot_kick.m4a` (0.4s impact), `shoot_save.m4a` (deflection), `shoot_goal.m4a` (1.2s crowd cheer crescendo + net swoosh) |
| Reveal | Snackbar | Modal "GOAL!" full screen 1s puis fade to coin reward modal |
| 3 free shots | "Tu as 3/3 tirs" texte | 3 ballons icons row, qui se grisent à chaque shot consommé |

**Architecture technique** :
- `lib/features/missions/presentation/widgets/stadium_painter.dart` (CustomPainter pour but 3D)
- `lib/features/missions/presentation/widgets/striker_camera.dart` (Stack avec transform Matrix4)
- Lottie animation goalkeeper (`assets/animations/keeper_idle.json`, `keeper_dive_left.json`, etc.)
- `lib/core/services/audio_service.dart`

#### 3.4.c Scratch Card — refonte tactile FUT

**Diagnostic actuel** : `scratch_card_screen.dart` (485 lignes) — 3 cellules à révéler par bouton. Pas de geste swipe-to-reveal.

**Spec v14** :

| Élément | Avant | Après |
|---|---|---|
| Format carte | 3 cellules carrées | 1 carte 9:16 (style FUT/StockX) avec foil holographique |
| Geste reveal | Tap bouton par cell | Swipe doigt à travers la carte. Mask se révèle sous le doigt (CustomPainter avec mask de pixels) |
| Foil holographique | Aucun | Gradient animé teal → violet → gold qui shift selon orientation device (sensor accelerometer) |
| Particle trail | Aucun | ParticleEmitter sous le doigt pendant le scratch (poussière dorée) |
| Threshold reveal | Bouton "Confirm" | Auto-reveal à 60% scratched (`maskedPixels / totalPixels >= 0.6`) |
| Reveal big moment | Snackbar | Carte fait un flip 3D (Y axis) 0.8s, révèle le contenu : CoinIcon huge + Anton "+X coins" + tier badge si large/jackpot |
| Audio | Aucun | `scratch_swipe.m4a` pendant le geste (loop subtle), `scratch_reveal.m4a` au reveal (1.5s sparkle + impact) |

**Architecture technique** :
- `lib/features/missions/presentation/widgets/scratch_canvas.dart` (CustomPainter avec `Path.combine(PathOperation.difference, ...)`)
- `lib/features/missions/presentation/widgets/holographic_foil.dart` (Shader + `AnimationController` + `SensorMotion`)
- `lib/features/missions/presentation/widgets/scratch_reveal_modal.dart` (flip animation)

**Coût total games premium** : 24h (CTO-5 + CTO-2 collab).

---

### 3.5 — AUDIT WIDGETS GLOBAL

**Diagnostic** : on a `app/lib/shared/widgets/` avec ~25 widgets. La plupart ont été codés sur 2024-2025 dans une phase "make it work". Pas tous au niveau premium.

**Tableau audit (top 12 widgets visibles à 80% du time-in-app)** :

| Widget | Fichier | Verdict | Action v14 |
|---|---|---|---|
| `ArenaBottomNav` | `arena_bottom_nav.dart` | ❌ cheap (cage) | Refondre — kill goal post, switch R-coin (§3.2) |
| `DynamicIsland` | `dynamic_island.dart` | ❌ fake | Supprimer Flutter, port natif Swift (§3.3) |
| `GoalPostIcon` | `goal_post_icon.dart` | ⚠️ keep restreint | Garder UNIQUEMENT pour le logo du shootout game, jamais en navbar |
| `RivalaAvatar` | `rivala_avatar.dart` | ✅ ok | Ajouter ring de tier division (DivisionArtifact mini en corner si user a tier > Captain) |
| `ArenaCard` | `arena_card.dart` | ⚠️ générique | Diviser en `FlatCard` / `GlassCard` / `HeroCard` selon usage. Budget glass strict (cf. §5.5 de v13 master prompt) |
| `CoinBalanceChip` | `coin_balance_chip.dart` | ❌ utilise emoji ou icône Material | Replace by R-coin glyph + JetBrainsMono Bold number |
| `ShimmerCard` | `shimmer_card.dart` | ✅ ok | Vérifier que skeleton match les vraies cards (taille, padding) |
| `EmptyStateWidget` | `empty_state_widget.dart` | ⚠️ Material Icons | Replace icons par SVG custom (TargetSvg, ShieldVerified, etc.) |
| `InAppBanner` | `in_app_banner.dart` | ✅ ok | Polish micro : haptic .light() à l'apparition, fade-out 200ms |
| `NotificationPermissionBanner` | `notification_permission_banner.dart` | ⚠️ generic copy | Copy + emoji-free, switch icon to BellSvg custom |
| `FloatingRewardOverlay` | `floating_reward_overlay.dart` | ⚠️ basic | Add particle burst sur reveal, lift de 80px et fade, audio `coin_earn.m4a` |
| `PulseRipple` | `pulse_ripple.dart` | ✅ ok | Vérifier perf (RepaintBoundary, pas de rebuild parent) |

**Coût audit + refonte ciblée** : 12h (CTO-2 solo).

---

### 3.6 — WEB COMPANION PREMIUM

**Diagnostic** : `web/src/app/` ne contient que :
- `/` (page d'accueil — landing)
- `/tipsters/[username]` (SSR profil)
- `/boost` (qui a un problème Stripe Maroc cf. §5)
- `/support`, `/privacy`, `/terms` (légal)

C'est largement insuffisant pour faire vivre l'écosystème de partage Rivala. Quand un tipster partage un pick sur X, l'URL `rivala.app/share/...` n'existe pas. Quand un user share son rang sur le leaderboard, pas de page publique.

**Spec v14 — routes à créer** :

| Route | Description | Données | Effort |
|---|---|---|---|
| `/match/[id]` | Live Match Center web public. Hero score géant Anton, lineups, picks split, commentaire AI, chat read-only | Supabase SSR + ISR 60s | 6h |
| `/derby/[slug]` | Landing page derby (CAN, WC2026, El Clásico, etc.). Countdown hero, lineups projetées, top picks, CTA install app | Static + matchByIdProvider | 4h |
| `/u/[username]` | Alias court de `/tipsters/[username]` (URL friendly pour partage SMS/WhatsApp) | Same as tipsters, redirect 301 | 1h |
| `/leaderboard` | Classement public top 100 (PAYS/MONDE/TIPSTERS — semaine en cours uniquement, pas de pagination) | Supabase SSR + revalidate 60s | 4h |
| `/totw/[year]/[week]` | Page TOTW historique avec gagnant + 4 nominés + breakdown ROI | Supabase SSR | 2h |
| `/share/[card_id]` | Viewer de stat-card 9:16. Download PNG button. Optimisé OG pour previews WhatsApp/X | Supabase image storage + Next.js OG | 4h |
| `/install` | Smart redirect : iOS → App Store, Android → Play Store, Desktop → QR code | UA detection client-side | 1h |

**Polish web global** (CTO-3 + CTO-4) :
- Theme Tailwind : importer tokens C/T/SP/GRAD du v11-tokens.jsx → `tailwind.config.ts`
- Fonts loading : Anton via `next/font/google`, Inter via `next/font/google`, JetBrains Mono via `next/font/google`
- Pas de skeleton spinner — utiliser layout shimmer (style Linear)
- Animations : Framer Motion sur transitions de route (slide subtle 200ms)
- Dark mode forcé (Rivala est dark-first, light mode v1.1)
- Performance gates : Lighthouse ≥ 90 sur mobile, FID < 100ms, LCP < 2s

**Coût total web** : 22h (CTO-3 solo).

---

### 3.7 — SON + HAPTIC (le détail qui sépare premium de premium+)

**12 SFX UI obligatoires** :

| SFX | Trigger | Duration | Mood |
|---|---|---|---|
| `splash_logo.m4a` | App boot (1ère launch après cold start) | 0.8s | Mnémonique brand |
| `coin_earn.m4a` | Toute earn de coins (mission, login, win) | 0.3s | Bright ping with sparkle |
| `coin_spend.m4a` | Toute spend de coins (pick lock, follow upgrade) | 0.2s | Soft tonal drop |
| `pick_lock.m4a` | Au lock d'une prediction | 0.5s | Confident "thunk" + sparkle |
| `goal_received.m4a` | Goal de mon team dans match suivi | 1.0s | Crowd roar swell |
| `level_up.m4a` | Tipster level up (S→C→U→E→L→I) | 1.5s | Triumphal chord |
| `wheel_tick.m4a` | Chaque pétale franchi pendant spin | 0.06s | Mechanical click |
| `wheel_reveal.m4a` | Stop final du wheel | 1.2s | Glissando + ta-da |
| `shoot_kick.m4a` | Tap pour tirer dans shootout | 0.4s | Ball impact + whoosh |
| `shoot_save.m4a` | Keeper save | 0.6s | Glove deflection + crowd ohh |
| `shoot_goal.m4a` | Goal in shootout | 1.2s | Net swoosh + crowd cheer crescendo |
| `scratch_reveal.m4a` | Big reveal scratch card | 1.5s | Sparkle + impact + reveal flourish |

**Mixage** :
- Tous mono, m4a 64kbps
- Peak normalized -3dB, RMS -12 LUFS
- Total bundle size < 200KB
- License : achat via Pond5 ou Soundsnap (5-15€/clip × 12 = ~120€ one-time)

**Haptic patterns iOS** (UIImpactFeedbackGenerator + UINotificationFeedbackGenerator) :
- `light` : tap léger UI (selection, toggle)
- `medium` : confirm action (pick lock, follow)
- `rigid` : reveal moment (wheel stop, scratch reveal)
- `success` : earn coins
- `warning` : insufficient balance
- `error` : action failed

**Haptic patterns Android** (VibrationEffect) :
- Tick : `createOneShot(8ms, 64 amplitude)`
- Click : `createOneShot(12ms, 128 amplitude)`
- Notch : `createWaveform([0, 50, 50, 100], -1)` (double-thump pour reveal)
- Crescendo : `createWaveform([0, 30, 30, 60, 30, 120, 30, 200], -1)`

**Implementation** :
```dart
// app/lib/core/services/audio_haptic_service.dart
class AudioHapticService {
  final _audioPlayer = AudioPlayer();
  
  Future<void> coinEarn() async {
    await Future.wait([
      _audioPlayer.play(AssetSource('audio/coin_earn.m4a')),
      HapticFeedback.mediumImpact(),
    ]);
  }
  
  Future<void> pickLock() async {
    await Future.wait([
      _audioPlayer.play(AssetSource('audio/pick_lock.m4a')),
      HapticFeedback.heavyImpact(),
    ]);
  }
  
  // ... 10 more
}
```

Toggleable via `settings.sound_effects_enabled` (default ON) et `settings.haptics_enabled` (default ON), persisted SharedPreferences.

**Coût** : 8h dev + 120€ SFX + 2h mixage = 1 jour. (CTO-7 + CTO-2 collab.)

---

### 3.8 — ONBOARDING CINEMA (le first-impression hard reset)

**Diagnostic** : onboarding actuel codé S76 (welcome → language → country → club → username → tutorial). Fonctionnel mais pas premium. Comparer au onboarding de Apple Sports, Strava, ou Robinhood.

**Spec v14 — cinematic onboarding** :
- **Splash 1.5s** : R-ball logo center, scale-in 1.2s bounce, mnémonique sonore play
- **Slide 1 — "La rivalité, c'est ton stade"** : full bleed image de stade WC2026 blur+grain, hero text Anton 64px, CTA "Commence"
- **Slide 2 — "Choisis ton terrain"** : language picker FR/AR/EN avec drapeau + nom natif
- **Slide 3 — "Ton drapeau, ta fierté"** : country picker avec recherche, drapeau hero 200px
- **Slide 4 — "Ton club, ta couleur"** : club picker selon country (Raja, WAC pour MA, etc.)
- **Slide 5 — "Crée ta ligne"** : username avec live availability check, suggestions IA si pris
- **Slide 6 — "Premier pick offert"** : tutorial pick gratis avec featured match du jour, microcopy "Pas de risque — c'est cadeau"
- **Slide 7 — Welcome celebration** : "Bienvenue [Username]" Anton 64px + CoinIcon huge + Anton "+500" + confetti + push to home

Chaque slide : skip top-right, progress dots bottom, swipe gesture entre slides, transitions slide horizontal 240ms ease-out.

**Audio** : mnémonique au slide 1, coin reward sound au slide 7.
**Haptic** : tick à chaque swipe, success à la fin.

**Coût** : 12h (CTO-2 + CTO-4 collab).

---

## 4. PRIORITY QUEUE — sprint plan v14

Si tu fais un seul sprint de 1 semaine (40h) avec Claude Code Opus 4.7 en autopilot, voici l'ordre stratégique :

| # | Tâche | Effort | Profil | Bloquant ? | Impact perçu |
|---|---|---|---|---|---|
| 1 | **R-coin replace center FAB** + supprimer goal_post visuel | 3h | CTO-2 | non | ★★★★★ (le user voit ça 200×/jour) |
| 2 | Export SVG identity + wire `flutter_svg` partout (remplace tous `Icons.xxx`) | 6h | CTO-1 + CTO-2 | non | ★★★★★ |
| 3 | Refonte `CoinBalanceChip` + `RivalaLogo` widget | 2h | CTO-2 | non | ★★★★ |
| 4 | **Wheel premium** — perspective + ticks + reveal modal | 8h | CTO-5 + CTO-2 | non | ★★★★ |
| 5 | **Shootout POV** — caméra + keeper Lottie + trajectoire | 10h | CTO-5 + CTO-2 | non (Lottie assets à acheter ~50€) | ★★★★ |
| 6 | **Scratch foil** — swipe-to-reveal + holographic | 6h | CTO-5 + CTO-2 | non | ★★★ |
| 7 | Audio + haptic service + 12 SFX integration | 8h | CTO-7 + CTO-2 | 120€ SFX licenses | ★★★★ |
| 8 | App icon iOS adaptive (3 layers) + Android adaptive + favicon web | 4h | CTO-1 + CTO-2 + CTO-3 | non | ★★★★★ (le tout 1er touch user) |
| 9 | **Live Activities iOS natif** — module Swift ActivityKit | 12h | CTO-6 + CTO-2 | HUMAN-A (Apple Dev + entitlement) | ★★★★★ |
| 10 | Android MediaStyle persistent match notification | 4h | CTO-6 + CTO-2 | non | ★★★ |
| 11 | Suppression du fake DynamicIsland Flutter | 1h | CTO-2 | non | ★★ |
| 12 | Web `/match/[id]` Live Match Center | 6h | CTO-3 | non | ★★★ |
| 13 | Web `/derby/[slug]` landing | 4h | CTO-3 | non | ★★★ (acquisition WC2026) |
| 14 | Web `/u/[username]` alias + `/leaderboard` public | 5h | CTO-3 | non | ★★★ (viralité) |
| 15 | Web `/share/[card_id]` viewer + OG dynamic | 4h | CTO-3 + CTO-1 | non | ★★★★ (partage social) |
| 16 | Refonte EmptyStates + FloatingRewardOverlay | 3h | CTO-2 + CTO-4 | non | ★★★ |
| 17 | Onboarding cinema 7 slides | 12h | CTO-2 + CTO-4 | non | ★★★★ (first impression) |

**Total** : ~98h dev → environ **2.5 semaines** d'Opus 4.7 autopilot (40h/semaine sustainable).

**Priorité absolue avant 13 juin (hard launch)** : items 1–8 + 11 = **48h** = 6 jours. Items 9, 12, 13 → v1.05 dans la semaine post-launch. Items 14–17 → v1.1 (août 2026).

---

## 5. DÉCISIONS CRITIQUES — à trancher AVANT le sprint v14

| # | Décision | Options | Reco CTO-Matrix |
|---|---|---|---|
| 1 | Variant du bouton central navbar | A: R-Coin · B: Diamond · C: Halo Action | **A — R-Coin** (cohérence brand + économie) |
| 2 | Wordmark RIVALA | Anton (current) · Custom (commission ~800€) · Inter Bold (premium-clean) | **Anton** pour M1, custom commissioned pour M3 |
| 3 | Tagline officielle FR | "La rivalité, c'est ton stade" · "Prédis. Affronte. Gagne." · "Ton terrain, ta fierté." | **"La rivalité, c'est ton stade"** (poétique + RTL friendly) |
| 4 | App icon background | Gradient teal-navy · Solide noir · Gradient teal-purple | **Gradient teal-navy** (dark-mode-first + reconnaissable) |
| 5 | Live Activities iOS — go ou wait ? | M1 (avec entitlement Push to Start) · v1.05 post-launch | **M1** si bandwidth, sinon **v1.05** (item 9 du queue) |
| 6 | Audio SFX — paid licenses ou Freesound | Pond5 paid ~120€ · Freesound CC-BY · Custom commissioned 500€ | **Pond5 paid** (qualité broadcast, sans attribution) |
| 7 | Web `/share/[card_id]` storage | Supabase Storage (pricing inclus) · Cloudflare R2 (gratuit < 10GB/mo) | **Supabase Storage** (1 stack à gérer) |
| 8 | Sound mnémonique au boot — toggleable ? | Default ON · Default OFF · Settings only | **Default ON**, prompt 1ère launch "Active le son pour l'expérience complète" |
| 9 | Goal post icon — kill complet ou keep niche ? | Kill total · Keep pour shootout uniquement · Keep + transformer en logo Football mode | **Keep pour shootout uniquement** (sentimentalement attaché au foot, mais hors navbar) |
| 10 | Onboarding cinema — go M1 ou v1.05 ? | M1 (12h additional) · v1.05 | **v1.05** — l'actuel onboarding fonctionne, prioriser visuel core M1 |

---

## 6. RÉFÉRENCES — inspiration tier-3 (pour mood board)

À partager avec Claude Code pour qu'il vise juste :

### Mobile premium feel
- **Apple Sports** — score hero géant, typographie sportive, animation propre
- **FotMob** — densité d'info maitrisée, color coding subtle
- **Robinhood** — micro-animations, haptic crescendo sur crypto reveal
- **Coinbase** — wallet card 3D, balance hero
- **Strava** — onboarding cinematic, achievement reveal
- **Headspace** — sound design intégré, mnémonique reconnu
- **Linear (iOS)** — minimalisme premium, haptic discret

### Logo system / brand identity
- **Inter Miami CF** — monogramme premium typographique
- **Manchester United** — wordmark + crest cohérent
- **Pentagram identity work** (e.g., Mastercard, Slack 2019)
- **Letterform.com showcase** — typographie sportive
- **Brand New** (UnderConsideration) — reviews logo lancements

### Mini-games premium
- **Coinflip** (iOS) — wheel 3D tilt, haptic
- **Tower! Tower!** (Game Center) — particle effects
- **FIFA Ultimate Team Loot Pack** — scratch foil + reveal
- **Marvel Snap** — card reveal animations
- **Apex Legends Loot Box** — opening sequence cinematic

### Dynamic Island / Live Activities
- **Apple Sports app** — match Live Activity reference
- **Flighty** — flight tracking DI
- **MLB at Bat** — baseball Live Activities
- **Spotify** — music DI compact
- **Halide camera** — DI controls

### Web companion
- **Apple Sports web** (apple.com/apple-sports/)
- **FotMob web** (fotmob.com/match/...)
- **Polymarket** (polymarket.com) — clean prediction market
- **Robinhood web** — typography + dark mode
- **Linear web** (linear.app) — landing pages premium
- **Arc Browser site** (arc.net)

---

## 7. WORKFLOW POUR LANCER LE SPRINT v14

### 7.1 Avant de toucher du code
1. Tu (Anouar) **tranches les 10 décisions** de §5 et notes les réponses dans un fichier `v14_decisions.md`
2. Tu valides l'ordre du queue §4 (ou réordonnes selon ton priority calling)
3. Tu commandes les assets externes :
   - SFX (Pond5 ou similar) — budget 120€
   - Goalkeeper Lottie 4 frames (commission Fiverr/Upwork ~50€)
   - Stadium ambiance loop (1×) — optionnel pour shootout
4. Tu vérifies que tu as **Apple Developer Account** activé avec **Push to Start entitlement** (sinon item 9 du queue est bloqué)

### 7.2 Quand tu lances Claude Code
Master prompt pour Opus 4.7 :

> "Lis intégralement `RIVALA_v14_PREMIUM_CTO_MATRIX.md`. Tu vas exécuter le sprint v14 en suivant la priority queue §4. Tu commences par l'item #1 (R-coin replace center FAB). À chaque tâche, tu adoptes le profil CTO indiqué et tu produis le code Flutter/TypeScript/Swift correspondant. Tu commits chaque item séparément avec un message `feat(v14.X): <description>`. Tu ne déroges pas aux specs §3.X correspondantes. Si tu hésites sur une décision, tu consultes §5 (les 10 décisions tranchées). Engage."

### 7.3 Validation en cours de sprint
À chaque commit, vérifier :
- `flutter analyze` = 0 error
- `flutter test` = pass
- Build iOS et Android passent
- Screenshot du changement visible visuellement comparé à l'avant (avant/après)

Tous les 5 commits, faire un `git tag v14-checkpoint-N` pour pouvoir rollback rapidement.

---

## 8. CONCLUSION — pourquoi v14 vaut le coup

v12 a posé le shell (TabBar 5, FAB, DI, Chat tab) — c'était nécessaire.
v13 a posé l'identité visuelle SVG (R glyph, division artifacts) — c'était nécessaire.
**v14 fait passer l'app du status "design system propre" au status "produit premium qui se partage"**.

C'est la différence entre :
- "Une app de prédiction foot que j'ai installée" (v12/v13 actuel)
- "L'app de prédiction foot du Maroc — tu connais pas ?" (v14)

L'effort est ciblé : **48h pour les 8 premiers items du queue avant le hard launch**. Le reste est post-launch et viral.

Le cage au but disparait. Le R-coin doré apparait. Le wheel devient un mini-Coinflip premium. La DI devient une vraie Live Activity Apple-grade. Le web devient le viewer de partage de l'écosystème.

**Tu as une fenêtre de 28 jours avant le 13 juin. C'est jouable. Engage.**

— Matrice CTO multi-profil, lockée 2026-05-15. v14 PREMIUM OVERHAUL.
