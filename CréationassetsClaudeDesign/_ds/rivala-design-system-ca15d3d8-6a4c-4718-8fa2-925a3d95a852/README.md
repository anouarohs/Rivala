# Rivala Design System

**Version:** S66 / 1.0.0-RC1  
**Last updated:** 2026-04-21  
**Sources:** GitHub repo `anouarohs/Rivala` (private) — Flutter app + Next.js web  

---

## Product Overview

**Rivala** is a football social prediction app targeting MENA + European diaspora audiences. It is primarily a mobile app (Flutter / iOS + Android) with a Next.js web landing page.

### Products
| Product | Stack | Path |
|---|---|---|
| Mobile App | Flutter 3.27+, Riverpod, Supabase | `app/` |
| Web Landing | Next.js 14, Tailwind CSS, Framer Motion | `web/` |

### Core Features
- **Live Scores** — real-time match feed with animated gradient borders on live cards
- **Social Predictions** — virtual-coins-only picks (NOT gambling; no real money)
- **Tipster Marketplace** — verified tipster profiles, follow system, WLD form tracking
- **Arena Chat** — match/nation/competition rooms with club badges, division dots
- **Leaderboard** — division progression (Rookie → Icon), tournament banners, podium
- **Store** — coin packs, badge packs, in-app collectibles

### Language & Locale
- Default: **English** (`en`)  
- Supported: French (`fr`), Arabic (`ar`)
- UI copy is often **French** on the web landing (MENA/diaspora positioning)

---

## CONTENT FUNDAMENTALS

### Voice & Tone
- **Direct, confident, athletic** — no filler words, no corporate softness
- Speaks in second person ("Ton arène", "Rejoins", "Tu as des abonnés")
- Copy feels like a coach or rival taunting you — short, punchy
- **ALL CAPS** is used heavily for labels, nav items, section headers, badges
- Numbers are always displayed with `JetBrains Mono` — treated as sacred data
- French web copy uses informal "tu" not formal "vous"

### Casing Rules
- **Display / Hero titles:** Title case or ALLCAPS — e.g. "RIVALA", "LE FOOT, EN LIVE, ENTRE RIVAUX"
- **Nav labels:** ALLCAPS with letter-spacing — e.g. "HOME", "ARENA", "EXPLORE"
- **Stat labels:** ALLCAPS + JetBrains Mono + letter-spacing 1.5
- **Body copy:** Sentence case, Inter, relaxed line-height
- **Badges/chips:** ALLCAPS, monospaced

### Anti-Gambling Language (NON-NEGOTIABLE)
Never use: `bet`, `betting`, `stake`, `wager`, `odds`, `jackpot`, `gamble`  
Always use: `pick`, `prediction`, `challenge`, `multiplier`, `virtual coins`

### Emoji Usage
- Emoji are used **sparingly** — only for flag indicators (🇫🇷🇸🇦🇬🇧), football icon (⚽), fire for derby (🔥)
- Never used as decoration or bullet points in the app
- Web landing uses them as inline accents in section headers only

### Example Copy
- Hero: "RIVALA · Le foot, entre rivaux."
- CTA: "REJOINDRE LA RIVALITÉ →"
- Disclaimer: "Coins virtuels uniquement · Aucun argent réel · 18+"
- Nav: "HOME · EXPLORE · ARENA · CHAT · PROFILE"
- Stat label: "WIN RATE / PICKS / STREAK"

---

## VISUAL FOUNDATIONS

### Color Philosophy
Dark-first, near-black backgrounds with a **teal neon (#14E7B8)** primary accent. The palette reads as "premium esports meets football analytics". Minimal color — mostly neutrals with surgical teal/cyan/purple accents.

**Background Depth Stack (darkest → lightest):**
- `bg` / `surface1`: `#050E12` — deepest layer, main scaffold
- `surface2`: `#071018` — cards, nav, most content surfaces
- `surface3`: `#0D1924` — inputs, nested containers
- `surfaceHover`: `#15242F` — hover/pressed states
- `border`: `#1A2A37` / `borderVariant`: `#243A4B`

**Brand Accents:**
- Primary Teal: `#14E7B8` — CTAs, live indicators, selected states, data highlights (home stats)
- Secondary Cyan: `#1FD5FF` — away stats, secondary accents
- Neon Purple: `#A46EF0` — live match border sweep (third stop)

**Semantic:**
- Profit/Win: `#18C866`
- Loss: `#D93636`
- Warning/Draw: `#F5A524`

**Foreground:**
- Primary text: `#E6EAEE`
- Muted: `#8B95A1`
- Secondary: `#D4DAE1`

### Typography System
Three fonts, strict role assignments:

| Font | Role | Usage |
|---|---|---|
| **Space Grotesk** | Display / Headings | Hero titles, nav labels, CTA buttons, team names, tipster names |
| **Inter** | Body / UI | Body copy, subtitles, meta labels, disclaimer text |
| **JetBrains Mono** | Data / Numeric | ALL numbers (scores, coins, stats), timestamps, badges, codes |

**Type Scale (app):**
- displayLarge: 48px / w700 / SpaceGrotesk
- headlineLarge: 32px / w700 / SpaceGrotesk  
- headlineMedium: 24px / w700 / SpaceGrotesk
- headlineSmall: 20px / w500 / SpaceGrotesk
- bodyLarge: 17px / w400 / Inter / lh 1.5
- bodyMedium: 15px / w400 / Inter / lh 1.5
- bodySmall: 13px / w500 / Inter muted / lh 1.4
- labelSmall: 11px / w600 / Inter muted / lh 1.3

### Glassmorphism System (ArenaCard)
The signature visual motif. Three depth levels:

| Level | Bg Opacity | Radius | Blur | Use |
|---|---|---|---|---|
| `subtle` | 55% | 16px | 12px | Nested cards on bg |
| `standard` | 72% | 20px | 12px | Default cards, modals |
| `heavy` | 90% | 24px | 12px | Bottom sheets, overlays |

All cards have:
- `border: 1px solid rgba(255,255,255,0.07)`
- Specular highlight: `linear-gradient(topLeft→bottomRight, white/4%, transparent)`
- Drop shadow: `rgba(0,0,0,0.25) blur 16px offset-y 4px`
- Optional glow: colored `box-shadow` for elite/live items

### Backgrounds & Patterns
- **FootballFieldPattern**: subtle SVG hexagonal grid at ~3% opacity, used as hero bg on major screens
- **Radial Teal Glow**: absolute positioned, `radial-gradient(ellipse, #14E7B8, transparent)`, ~6% opacity, blur 60px — hero sections, WC2026 banner
- **Never** full-bleed photography in the app; web landing may use it sparingly
- No heavy gradients on card backgrounds — glass effect handles depth

### Animation
- **Entry:** `fadeIn 350-400ms + slideY(begin: 0.04, curve: easeOutCubic)` — all cards
- **Live border:** `SweepGradient` rotation 3s loop on live match cards (teal→cyan→purple→teal)
- **Score flip:** `AnimatedSwitcher` elastic scale 400ms on goal
- **Stat count-up:** `TweenAnimationBuilder` 600ms on StatCard values
- **Avatar shimmer:** `flutter_animate` shimmer 2s loop for Legend/Icon divisions
- **Button press:** scale 0.96-0.97 on tap, 1.02-1.03 on hover
- **PulseRipple:** red pulse on center nav button when live matches exist

### Borders & Corners
- Cards: 16px / 20px / 24px (by level)
- Buttons: 12px radius
- Inputs: 12px radius
- Badges/chips: 4px radius
- Avatars: circular
- Division badges: `size * 0.34` radius (nearly circular squares)

### Shadow System
- **Standard card:** `rgba(0,0,0,0.25) 0 4px 16px`
- **Elite glow:** `rgba(D4AF37,0.12) 0 0 24px`
- **Live match glow:** `rgba(14E7B8,0.10) 0 0 15px`
- **Primary CTA glow:** `rgba(14E7B8,0.20) 0 0 40px`
- **Nav bar:** backdrop-filter blur(25px) — no solid shadow

### Hover / Press States
- Hover: `y: -4px` translate + border brightens to `rgba(14E7B8,0.3)` (web cards)
- Press: scale `0.97` 
- Nav items: color shifts `mutedForeground → primary`
- No background color changes on hover (glass handles it)

### Division Color System
| Division | Color | Hex |
|---|---|---|
| Rookie | Steel gray | `#78848F` |
| Starter | Blue | `#3B82F6` |
| Captain | Emerald | `#10B981` |
| Ultra | Purple | `#7C3AED` |
| Elite | Gold | `#D4AF37` |
| Legend | Crimson | `#BE123C` |
| Icon | Black bg + Gold border | `#1F1F1F` + `#D4AF37` |

### Role Badges
- Premium: `#10B981`
- Tipster (verified gold): `#D4AF37`
- Verified: `#4A90E2`
- Sponsor: `#F59E0B`
- Founder: `#E5E4E2`

### Imagery
- Team crests: circular crop, black26 bg, white10 border
- Avatars: circular, fallback initial letter in primary color
- No brand illustrations currently; football field pattern SVG is the primary decorative element

---

## ICONOGRAPHY

Icons come from Flutter's Material Icons set (`Icons.*`), using the outlined variants for nav/UI and filled variants for active/selected states. No custom icon font or CDN icon set.

**Key icons used:**
- Nav: `grid_view_outlined` (Home), `search_outlined` (Explore), `chat_bubble_outline` (Chat), `person_outline` (Profile)
- Custom: `GoalPostIcon` — custom SVG painter for center Arena nav button; animates between static (teal) and live (red) state
- Division: `shield_rounded` — used in `DivisionBadgeWidget`
- Stats: `trending_up_rounded`, `trending_down_rounded`, `trending_flat_rounded`
- Actions: `sports_soccer` (fallback for team logos)

**Web landing:** No icon library — uses unicode characters (`→`) and minimal emoji (⚽🏆⚡) as section accents only.

---

## FILE INDEX

```
README.md                    ← This file
SKILL.md                     ← Agent skill definition
colors_and_type.css          ← CSS custom properties for all tokens
assets/                      ← Brand assets
  logos/                     ← Rivala wordmark + icon variants
ui_kits/
  mobile_app/                ← Flutter app UI kit (React recreation)
    index.html               ← Interactive click-thru prototype
    components.jsx           ← Core shared components
    screens.jsx              ← Home, Tipsters, Leaderboard, Profile screens
  web_landing/               ← Next.js landing page UI kit
    index.html               ← Landing page prototype
preview/                     ← Design System tab cards
  colors-brand.html
  colors-semantic.html
  colors-divisions.html
  colors-surfaces.html
  type-scale.html
  type-specimens.html
  spacing-radii.html
  spacing-shadows.html
  components-buttons.html
  components-cards.html
  components-badges.html
  components-match-card.html
  components-tipster-card.html
  components-bottom-nav.html
```
