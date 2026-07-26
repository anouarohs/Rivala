# RIVALA v18.0.9 — Design Inspiration Brief

**Method**: targeted scrap of 5 premium-tier sources (Apple iOS 26 official spec, Apple Design Awards 2025, Linear/Stripe/Things3 design analyses, SofaScore design exploration, Flutter 2026 best practices). Volume < impact — synthesized into 7 directly actionable rules.

---

## What the premium consensus 2026 says

### 1. Liquid Glass is now the universal premium grammar (Apple iOS 26)
- Translucent material with **lensing** (light bending), not just blur. Differs from CSS `backdrop-filter` flat blur.
- Glass goes on **controls floating above content** (nav, toolbars, FABs). NOT on content lists/cards.
- Page content **scrolls underneath** glass surfaces (fixed nav bars + bottom toolbars).
- Hierarchy beats decoration: use glass to signal depth/feedback/context change, never as ornament.

### 2. Dark mode is the default, not the alternate (DesignRush 2026)
- "Top apps in 2026 design dark mode first and treat light mode as the fallback."
- Accent colors must **pop on dark** — saturated, not muted.
- Typography/depth/contrast tuned for low-light use as primary case.
- ✅ Rivala already aligned: `#050E12` + `#14E7B8` is locked dark-first.

### 3. Sidebar + cards scales (Linear / Stripe / Notion / Vercel)
- Pattern survives 5 → 50 features without restructure.
- Mobile equivalent: **bottom nav 5 tabs + scrollable card sections**.
- ✅ Rivala aligned: 5-tab bottom shell (Home, Explore, Arena, Chat, Profile) already shipped.

### 4. Content-shaped shimmer placeholders (Stripe / Linear / Notion)
- Replace spinners with skeleton screens that match the final content shape.
- Pulse shimmer animation = **20–30% reduction in perceived load time** vs spinner.
- ⚠️ Rivala check: audit current loading states — are they shimmer skeletons or generic CircularProgressIndicator?

### 5. Microinteractions are the dopamine layer 2026
- Button press response, drawn-checkmark on success, tap ripple, count-up animation on stats.
- Each micro-interaction = small dopamine hit. Reinforces engagement loops without paywall pressure.
- ✅ Rivala has: POWER pulse ring, confetti on triple, haptic on lock. **Gap**: count-up on stat tiles (Coins, XP, Streak) when value changes.

### 6. Subtle 3D depth (floating cards + soft shadow) — NOT skeuomorphism
- Floating cards, soft shadows, layered depth, "just enough realism to make interfaces feel tangible".
- Distinct from heavy bevel/gloss revival.
- ✅ Rivala `ArenaCard` primitive already implements this (BackdropFilter blur 12 + specular + soft shadow).

### 7. Refactor by feature, then by layer (Flutter 2026 best practices)
- "Limit build() methods to 100-150 lines. Extract logical sections into private widget classes."
- "Lots of small const widgets > one large complex widget" for rebuild perf (Flutter can reuse const instances).
- "Refactor one screen at a time, extract services then repository then ViewModel."
- 🎯 **v18.0.9 direct target**: `home_screen.dart` (58 KB / ~1600 LOC) → split into sub-widget files. Pure extraction, zero behavioral change.

---

## 7 directives actionnables pour Rivala v18.0.9

| # | Directive                                                              | Why                                                                       | Scope this sprint |
| - | ---------------------------------------------------------------------- | ------------------------------------------------------------------------- | ----------------- |
| 1 | **Pure-extract** `home_screen.dart` private widgets → separate files   | 58 KB single file = unsustainable; reuse + const benefit + diff readability | ✅ v18.0.9         |
| 2 | Audit loading states — replace any `CircularProgressIndicator` with skeleton | Premium consensus + perceived perf                                       | ✅ v18.0.9 audit only |
| 3 | Verify ArenaCard usage is **controls floating**, not stacking on lists  | Apple iOS 26 contract for liquid glass                                    | ✅ v18.0.9 audit only |
| 4 | Count-up animation on stat tiles when value changes                     | Microinteraction dopamine, no paywall pressure                            | v18.1.0           |
| 5 | Lensing > blur: investigate `ImageFilter.blur` upgrade path             | iOS 26 spec asks for refraction not just blur                             | v18.1.0           |
| 6 | Skeleton library standardization (one component, 6 variants)            | Stripe/Linear pattern                                                     | v18.1.0           |
| 7 | const widget audit (every callable Widget that's stable)                | Rebuild perf gain                                                         | v18.1.0           |

**Scope discipline**: only directive #1 ships heavy code this sprint. Directives #2 and #3 are read-only audits — produce a punch list, no change. The rest get scheduled v18.1.0.

---

## Anti-patterns spotted in the research (do NOT adopt)

- ❌ Heavy glass stacking (3+ layers visually). Apple explicit: "controls above content, not glass on glass on glass."
- ❌ Spinners on data fetches > 200ms. Use skeleton instead.
- ❌ Light-mode-first design tokens. Already done right.
- ❌ Recolor brand gradient stops per surface. MANIFEST.json already prohibits this.

---

## Sources

- [iOS 26 Liquid Glass UI Complete Developer Guide — Medium / Ravi (2025)](https://ravi6997.medium.com/liquid-glass-ui-revolution-how-ios-26-changes-app-ui-ux-best-practices-08215b4108b2)
- [Liquid Glass in Swift: Official Best Practices iOS 26 — DEV.to](https://dev.to/diskcleankit/liquid-glass-in-swift-official-best-practices-for-ios-26-macos-tahoe-1coo)
- [Apple Design Awards 2025 — Official announcement](https://www.apple.com/newsroom/2025/06/apple-unveils-winners-and-finalists-of-the-2025-apple-design-awards/)
- [Linear Design System Analysis — getdesign.md](https://getdesign.md/linear.app/design-md)
- [Stripe Design System Analysis — getdesign.md](https://getdesign.md/stripe/design-md)
- [Mobile App Design Trends 2026 — Muzli](https://muz.li/blog/whats-changing-in-mobile-app-design-ui-patterns-that-matter-in-2026/)
- [Flutter App Best Practices 2026 — Startup House](https://startup-house.com/blog/flutter-app-best-practices)
- [Clean Architecture in Flutter 2026 — DEV.to](https://dev.to/techwithsam/clean-architecture-in-flutter-2026-practical-implementation-guide-1dfb)
- [9 Mobile App Design Trends 2026 — UXPilot](https://uxpilot.ai/blogs/mobile-app-design-trends)
- [Best Dark UI App Designs 2026 — DesignRush](https://www.designrush.com/best-designs/apps/dark-ui)
