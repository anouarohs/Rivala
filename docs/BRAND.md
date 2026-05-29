# Rivala Brand Guidelines

## Brand Identity

### Name
**Rivala** — From "rival" + suffix "-a" (universal, works in FR/AR/EN)

### Taglines

- **FR**: "Le foot, en live, entre rivaux."
- **AR**: "الكرة. لايف. بين المنافسين."
- **EN**: "Football. Live. Between rivals."

### Positioning
Premium sport social network for MENA+Europe. Not a bookmaker, not fantasy football, not a news app. A place where football fans compete, chat, and prove their knowledge.

## Visual Identity

### Logo
Two "R" letters in mirror forming a sharp angle (rivalry, confrontation).

**Versions**:
- Primary: Teal (#14E7B8)
- Monochrome: White
- Elite: Gold (#D4AF37)
- Icon: Platinum (#E5E4E2)

**Files**: `shared/brand/logo.svg`, `logo-mono.svg`

### Color Palette

#### Primary Colors

| Name | Hex | Usage |
|------|-----|-------|
| Teal Neon | #14E7B8 | Primary CTAs, links, brand accent |
| Cyan | #1FD5FF | Secondary highlights, live indicator |
| Deep Dark | #050E12 | Background |
| Foreground | #E6EAEE | Primary text |

#### Semantic Colors

| Name | Hex | Usage |
|------|-----|-------|
| Profit Green | #18C866 | Wins, streaks, positive |
| Loss Red | #E0455B | Losses, errors, negative (v18 D1.001 — v13 spec rose-red; supersedes legacy #D93636) |
| Warning Amber | #F5A524 | Alerts, sponsored tags |

#### Division Colors

| Division | Hex | Badge |
|----------|-----|-------|
| Rookie | #78848F | Gray |
| Starter | #3B82F6 | Blue |
| Captain | #10B981 | Green |
| Ultra | #7C3AED | Purple — **documented exception** to the no-purple rule (see note below) |
| Elite | #D4AF37 | Gold |
| Legend | #BE123C | Crimson |
| Icon | #1F1F1F + #D4AF37 border | Black + Gold |

> **Purple exception (S89 coherence audit):** The global "no purple/violet gradient" rule (see Brand Don'ts) holds for all general UI. Purple (`#7C3AED` div Ultra, `#A46EF0` neonPurple) is permitted in EXACTLY two narrow scopes: (1) the Ultra division identity color, and (2) the Rival Wheel "XP x2" segment + holographic foil accent. These are intentional, scoped, and must not bleed into general surfaces (CTAs, cards, backgrounds). Any other purple usage is drift and must be flagged.

### Typography

#### Font Families

- **Display** (titles, headers): Space Grotesk · 500, 700
- **Body** (text): Inter · 400, 500, 600
- **Mono** (scores, odds, codes): JetBrains Mono · 500, 600, 700
- **Arabic**: IBM Plex Sans Arabic

#### Type Scale

| Role | Size | Font | Weight |
|------|------|------|--------|
| Display Hero | 48px | Space Grotesk | 700 |
| H1 | 32px | Space Grotesk | 700 |
| H2 | 24px | Space Grotesk | 700 |
| H3 | 20px | Space Grotesk | 500 |
| Body Large | 17px | Inter | 400 |
| Body | 15px | Inter | 400 |
| Caption | 13px | Inter | 500 |
| Micro | 11px | Inter | 600 |
| Score | 28px | JetBrains Mono | 700 |
| Odds | 15px | JetBrains Mono | 500 |

### Design Principles

1. **Dark-first**: Dark mode is default, light mode optional
2. **Glassmorphism**: Subtle blur + transparency for depth
3. **Neon accents**: Teal/cyan glow on dark backgrounds
4. **Tabular numerals**: All scores/odds use monospace
5. **Premium feel**: No cheap casino vibes, no bling
6. **Respect hierarchy**: Division/role colors matter
7. **RTL native**: Arabic is first-class, not an afterthought

### UI Components

#### Buttons

- **Primary**: Teal background, white text, 12px radius
- **Secondary**: Surface-2 background, foreground text
- **Ghost**: Transparent, foreground text, hover surface-hover
- **Destructive**: Loss red background, white text

#### Cards

- **Standard**: Surface-2, 16px radius, 1px border white/5%
- **Premium**: Surface-3, 24px radius, glass effect
- **Elevated**: Surface-3 + shadow-lg

#### Badges

- **Division**: Colored background, white text, 8px radius
- **Role**: Colored border, colored text, 8px radius
- **Status**: Small dot + text (live, pending, etc.)

### Iconography

- **Web**: lucide-react
- **Mobile**: phosphor_flutter or Material Icons
- **Style**: Outline, 24px default, 1.5px stroke
- **Never**: Emojis in product UI (OK in chat, push notifs)

### Animations

- **Float**: 6s cycle, 10px amplitude (hero elements)
- **Glow**: 4s pulse, opacity 0.4 → 1 → 0.4
- **Slide up**: 0.5s ease-out, fade + translateY 20px
- **Shimmer**: Loading states, gradient sweep
- **Confetti**: Division up, legendary badge, perfect quiz

### Voice & Tone

#### Personality

- **Confident**: "Prouve-le", "Joue ou regarde"
- **Competitive**: "Ta place se défend chaque nuit"
- **Respectful**: Never vulgar, never discriminating
- **Direct**: No fluff, no marketing BS

#### Language Rules

**Banned words** (gambling):
- bet, betting, wager, gamble, odds, jackpot, big win, easy money, guaranteed, sure thing

**Preferred words**:
- pick, predict, challenge, line, reward, earn, climb, dominate, prove

#### Tone by Context

- **Onboarding**: Welcoming, clear, motivating
- **Predictions**: Confident, competitive
- **Chat**: Casual, respectful, moderated
- **Errors**: Helpful, not blaming
- **Success**: Celebratory, not over-the-top

### Copy Examples

#### CTAs

- "Faire une prédiction" (not "Parier")
- "Rejoindre le match" (not "Bet now")
- "Monter en division" (not "Level up")
- "Prouver ta valeur" (not "Win big")

#### Notifications

- "🔥 Streak de 7 jours ! +50 coins"
- "⚽ Match en live : Maroc vs Brésil"
- "🏆 Tu es passé Captain ! Nouveau badge débloqué"
- "💬 3 nouveaux messages dans #CAN2026"

#### Errors

- "Pas assez de coins pour cette prédiction" (not "Insufficient funds")
- "Le match a déjà commencé" (not "Too late")
- "Nom d'utilisateur déjà pris" (not "Username unavailable")

### Brand Don'ts

❌ Never use gambling vocabulary  
❌ Never promise money to users  
❌ Never show casino-style animations  
❌ Never use Comic Sans or childish fonts  
❌ Never use bright neon on light backgrounds  
❌ Never use emojis in product UI  
❌ Never discriminate or insult  
❌ Never claim WCAG compliance without audit  

### Brand Do's

✅ Use dark backgrounds always  
✅ Use teal/cyan accents sparingly  
✅ Use tabular numerals for scores  
✅ Use glassmorphism for depth  
✅ Use Space Grotesk for impact  
✅ Use Inter for readability  
✅ Use JetBrains Mono for data  
✅ Respect RTL for Arabic  
✅ Celebrate achievements with confetti  
✅ Show hierarchy with colors  

---

**Version**: 1.0  
**Last Updated**: 2026-04-17  
**Owner**: Solo Founder  
**Status**: Locked for MVP
