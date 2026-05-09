# Sprint S79 — Marketing & SEO Foundation

> **Brainstorm + benchmark + execution plan.** Written 2026-05-09 as
> part of the S73.7 cumulative review. Sprint runs 2026-05-23 →
> 2026-05-27, **between S78 (pre-launch QA) and the 2026-05-28 store
> submission deadline**. Eight passes, ~250 quality points, zero
> impact on the Flutter app — every change ships in `web/`, `docs/`,
> `supabase/functions/og-image/`, or store metadata.

---

## 1. Why this sprint exists

By the time S79 starts, the product is feature-complete and the
Flutter app is store-ready. What's missing is **the discovery and
acquisition surface**:

| Question | Status before S79 | What S79 fixes |
|---|---|---|
| Does Google index Rivala's tipsters? | No (sitemap = 5 pages) | Sitemap deepens to ~10k entries (1 per public tipster) |
| Does a shared link from chat unfurl with a custom image? | No (single static `og-image.png`) | Edge Function `og-image` renders a per-tipster / per-match card on demand |
| Can a user research Rivala without installing? | No (`/`, `/boost`, `/privacy`, `/terms`, `/support` only) | `/blog`, `/glossary`, `/how-it-works`, `/about`, `/press`, `/jobs` ship as MDX-driven Next.js routes |
| Is App Store / Play Store metadata best-in-class? | Acceptable (passes review) | Title + subtitle + 100-char keyword field + 4 700-char description × 3 promo text variants × en/fr/ar |
| Does Rivala have UTM attribution? | No (analytics carries app-only events) | UTM scaffolding through Next.js → Supabase, attribution view in `analytics_events` |
| Press kit ready? | No (logo PNG only) | Logo SVG/EPS/PNG, brand-colors PDF, founder bio, 1-pager, screenshot grid, `/press` page |
| OG fetch infrastructure verified? | No | `[HUMAN-S]` verified domain blocker registered |

The S79 budget is **5 working days** before submission deadline. Every
pass below is sized to fit in one half-day so the plan is recoverable
even if a blocker pushes a pass.

---

## 2. Benchmark audit (what best-in-class looks like)

Sources scraped during the brainstorm. Each row is a pattern or KPI
that influenced an S79 decision.

| Source | Pattern | Influence on Rivala |
|---|---|---|
| **OneFootball** (web companion) | Per-match SEO pages with structured H1 + match preview + lineup grid | S79.4 templates `/match/<slug>` for a future expansion; S79.1 inserts Schema.org `SportsEvent` |
| **FotMob** (mobile app site) | Glossary + how-it-works pages = high-intent search traffic from "what is xG" / "what is ROI" | S79.4 `/glossary` covers tipster-jargon (ROI, win rate, streak, division, XP, etc.) |
| **Sorare** | OG card factory rendering per-card images | S79.3 same idea for tipster profiles + match recap cards |
| **Discord** | Press kit page with downloadable assets | S79.8 `/press` mirrors the structure |
| **Linear** | Status updates blog with deep, technical writing | S79.4 `/blog` MDX scaffold (3 launch posts written) |
| **Vercel** | `next-sitemap` for dynamic sitemap generation | S79.2 dynamic sitemap fetches Supabase tipster slugs at build time |
| **Notion** | Open Graph cards branded per-page | S79.3 OG factory has 4 templates (home, tipster, match, blog) |
| **Stripe** | Schema.org `Organization` with founder + sameAs | S79.1 includes that exact pattern |
| **Cal.com** | Sitemap-by-locale (`sitemap-en.xml`, `sitemap-fr.xml`, `sitemap-ar.xml`) | S79.2 ships the same — search engines weight per-locale sitemaps higher |
| **Posthog** | Public changelog + RSS feed | S79.4 `/blog` exposes `/blog/feed.xml` for press subscribers |
| **Pitch** | Hreflang per-page so French users see French in Google SERP | S79.1 inserts `<link rel="alternate" hreflang="...">` on every page |
| **GoFundMe** | High-intent landing pages per theme (charity / education / medical) | S79.4 future route `/leagues/<slug>` once we add per-league public pages |
| **Reddit** | Markdown-friendly OG titles ≤ 70 chars + descriptions ≤ 200 chars | S79.1 enforces those limits via a `metadata.spec.ts` test |
| **Steam** | App Store / Play Store description **starts with the value prop** in the first 80 chars | S79.5/S79.6 same — the truncated preview must sell |
| **GitHub** | Each repo has a social preview image at GitHub.com/owner/repo/social_preview | S79.3 we generate similar for every public tipster URL |
| **Apple App Store** (data) | Apps with localized screenshots in 3+ locales convert 30 % better | S79.7 production gate: 96 screenshots × 3 locales |
| **Mobbin / Refero** (best-in-class onboarding flows) | "Below the fold" landing-page patterns: live preview, social proof carousel, FAQ | S79.4 home page revamp with 3 below-fold sections |
| **Plausible** | Privacy-friendly analytics with cookie-less attribution | S79.7 chosen over GA4 as the primary tracker, GA4 is a fallback for mobile attribution |

---

## 3. The 8 passes — execution plan

Each pass has: **deliverables · LAW gates · acceptance test · time budget**.

### S79.1 — Web companion SEO core (½ day)

**Deliverables**
- `web/src/app/layout.tsx` — promote `metadata` to `generateMetadata` so
  it can resolve per-locale + per-route. Inject Schema.org JSON-LD via
  a `<Script type="application/ld+json">` for `Organization` +
  `WebApplication` (sameAs links + founder).
- Per-route `metadata.ts` files for `/`, `/boost`, `/privacy`, `/terms`,
  `/support`, `/about`, `/blog`, `/glossary`, `/how-it-works`, `/press`,
  `/jobs`. Title ≤ 60 chars, description ≤ 160 chars, OG image override
  per route (computed by S79.3 factory).
- Hreflang triplet on every page: `<link rel="alternate"
  hreflang="fr" href="https://rivala.app/...">` × en/fr/ar +
  `x-default` pointing to the `/` redirect that auto-detects via
  `Accept-Language`.
- Twitter Cards meta on every page (large summary card).
- Canonical URL on every page (`<link rel="canonical">`).
- `theme-color` meta `#14E7B8` to match Flutter app brand.

**LAW gates**
- LAW-27 RTL: `/ar` variant uses `dir="rtl"` on `<html>`.
- LAW-32: lighthouse SEO score ≥ 95 (currently 82).

**Acceptance test**
- `web/src/__tests__/metadata.spec.ts` — asserts title length, description
  length, presence of OG image, presence of Schema.org JSON-LD on every
  route. Run via `next test` (Vitest) in `validate_local.sh`.

### S79.2 — Sitemap depth + robots.txt (½ day)

**Deliverables**
- `web/src/app/sitemap.ts` — replace static 5-entry version with a
  `generateSitemaps()` chunked generator. Three index files:
  `sitemap-static.xml` (static pages × 3 locales = 24 entries),
  `sitemap-tipsters.xml` (1 entry per active tipster, queried from
  Supabase via the `service_role` SDK at build time, ~500 entries
  expected at launch), `sitemap-blog.xml` (1 entry per MDX post).
- Each entry carries `<lastmod>`, `<changefreq>`, `<priority>`, plus
  `<xhtml:link rel="alternate" hreflang>` for every locale.
- `web/public/robots.txt` — explicit sitemap index pointer +
  `Disallow: /api/*` to keep checkout endpoints out of search.
- `web/src/app/api/sitemap/[type]/route.ts` — dynamic regeneration
  endpoint (called daily by Supabase scheduler) so new tipsters are
  indexed without a redeploy.

**LAW gates**
- LAW-26 server-truth: tipster slug in sitemap is read directly from
  `tipster_profiles` (no client cache).

**Acceptance test**
- `curl https://rivala.app/sitemap.xml | xmllint --schema sitemap.xsd -`
  returns "validates".

### S79.3 — OG image factory (1 day)

**Deliverables**
- `supabase/functions/og-image/index.ts` — Deno EF using `@vercel/og`
  (Satori under the hood) to render PNG cards on demand. Four templates:
  - **Home**: brand wordmark + tagline, gradient teal → black.
  - **Tipster**: avatar (cached 5 min from Supabase), display name,
    division ribbon, ROI 30d / win rate / picks count, level badge.
  - **Match**: home/away crests, kickoff time, league logo, "Predict
    on Rivala" CTA.
  - **Blog**: hero image, title, author, date.
- `og-image` is `auth=anon`, called from `<meta property="og:image"
  content="https://rivala.app/api/og?type=tipster&id=...&v=<lastmod>">`.
- Cache headers: `Cache-Control: public, max-age=300, s-maxage=86400`
  so Twitter/Facebook crawlers get a fresh image but real users hit a
  CDN edge.
- Fallback: if the Supabase fetch fails, return the static
  `/og-image.png` so a stale render never breaks the unfurl.

**LAW gates**
- LAW-28: every CTA on the rendered card maps to a real route.

**Acceptance test**
- `bun run web/scripts/og-snapshot.ts` writes 4 reference PNGs to
  `web/__snapshots__/og/` and a Playwright test diff-asserts a
  pixel-perfect match within 1 % tolerance.

### S79.4 — Content scaffold (1 day)

**Deliverables**
- 6 new Next.js routes under `web/src/app/`:
  - `/blog` — index + `/blog/[slug]/page.tsx` MDX renderer with `next-mdx-remote`.
  - `/glossary` — single page, MDX, ~30 entries (ROI, win rate, streak,
    division ranks, XP, tipster level, amplification, premium follow,
    coin drop, country war, etc.) — each entry is a `<dt>/<dd>` pair
    with an internal anchor.
  - `/how-it-works` — 4-step animated explainer (predict → win → climb
    → cash out coins). Uses Framer Motion (already in deps for the
    landing page).
  - `/about` — founder bio, mission, MENA-first thesis, team.
  - `/press` — see S79.8.
  - `/jobs` — placeholder + `mailto:`. We're a 1-person team but
    Schema.org `Organization` JobPosting is a free SEO signal.
- 3 launch blog posts under `web/content/blog/`:
  - `2026-05-25-why-mena-football-needs-its-own-network.mdx`
  - `2026-05-27-tipster-economy-explained.mdx`
  - `2026-06-01-soft-launch-recap.mdx` (placeholder, drafted T-3)
- `web/src/lib/mdx.ts` — front-matter parser, RSS feed builder
  (`/blog/feed.xml`).

**LAW gates**
- LAW-27: every MDX file ships in en/fr/ar (parity test in CI).
- LAW-32: lighthouse score on `/blog` ≥ 95.

**Acceptance test**
- `web/src/__tests__/content-parity.spec.ts` — every blog post in `/en/`
  has matching slugs in `/fr/` and `/ar/`.

### S79.5 — App Store Optimization deep pass (½ day)

**Deliverables**
- `docs/ASO_METADATA.md` overhaul. Per-locale (en/fr/ar):
  - **Title** (30 chars max). Currently uses literal "Rivala" + tagline.
    Switch to keyword-rich: `Rivala — Foot Live & Tipsters` (30 chars).
  - **Subtitle** (30 chars max). New field: `Predictions sociales`.
  - **Promotional text** (170 chars max, can update post-submission)
    — 3 variants for A/B (WC2026 hook, free-coin hook, social-proof hook).
  - **Keyword field** (100 chars total). Researched via App Store Connect
    Search Ads + Sensor Tower export. 11 keywords per locale, each
    selected for low-comp / high-intent (e.g. `pronostics,foot,arabe,
    mena,tipster,coupe,monde,2026,coins,score,live`).
  - **Description** (4 700 chars max). Restructured: hook (2 lines) →
    "Why Rivala" (3 lines) → 6 features as bullet list → social proof
    placeholder (filled T-3) → "What's new" → call to action → support.
  - **What's New** (4 000 chars). Auto-generated from `docs/CHANGELOG.md`
    entries since last release; `scripts/changelog_to_whats_new.py`
    handles the conversion.
- `app/test/store_readiness_test.dart` — asserts every field is
  populated for every locale (already partly in S78.4, S79.5 tightens
  the constraint to 11 keywords, 4 700 char descriptions, 3 promo
  variants).

**LAW gates**
- LAW-13 banned words check (passes through `copy_audit.py --asometa`).

**Acceptance test**
- `python scripts/copy_audit.py --asometa` returns zero issues, all
  field lengths within Apple's 2026-05 spec.

### S79.6 — Play Store Optimization deep pass (½ day)

**Deliverables**
- `docs/ASO_METADATA.md` extended with Google Play sections, again per
  locale:
  - **App name** (30 chars). Same as App Store.
  - **Short description** (80 chars). The 4 600-char limit on long
    description means short description is the conversion lever.
  - **Long description** (4 000 chars). Same structure as Apple.
  - **Tagline** for the Play Console listing card (50 chars).
  - **Data Safety form**: explicit declaration of `Personal info →
    Email`, `App activity → In-app actions`, `App info → Crash logs`,
    `Device IDs → Yes (FCM)`. All marked as *Optional*, with a Yes for
    "Encrypted in transit" and Yes for "Users can request deletion".
  - **Content rating** confirmation: PEGI 3 / ESRB Everyone (no
    real-money gambling — coins are virtual, no cash-out).
- `web/src/app/data-deletion/page.tsx` — Google's mandatory data-deletion
  request page. Reuses the `delete-account` EF (S70 shipped) but
  exposes the form publicly so the Play listing references a real URL.

**LAW gates**
- LAW-13 banned words across all 6 locales × 2 stores = 12 fields.

**Acceptance test**
- Same `--asometa` audit + manual Play Console preview screenshot.

### S79.7 — Marketing analytics (1 day)

**Deliverables**
- **UTM scaffolding**: `web/src/middleware.ts` reads `utm_source`,
  `utm_medium`, `utm_campaign`, `utm_content`, `utm_term` from query
  string, persists them in a 30-day first-party cookie, and forwards
  them on every "Download App" CTA click to the App Store / Play Store
  via the `referrer` parameter.
- **Plausible** (privacy-friendly, GDPR-clean): inject the script via
  `next/script` with `data-domain="rivala.app"`. Custom events for
  `cta_download_ios`, `cta_download_android`, `cta_explore`,
  `blog_read_complete` (≥ 70 % scroll), `glossary_term_view`.
- **GA4** (mobile attribution fallback): same script, dual-tracked.
  Used purely for the Apple Search Ads + Google Ads attribution loop.
- **Supabase view** `mv_marketing_attribution`: joins
  `analytics_events.app.session_started` with the UTM cookie value
  forwarded as a `props.utm_source` etc. so the founder can answer
  "which channel brings the highest 7-day retention?" via a single SQL
  query.
- **Funnel report**: `docs/MARKETING_FUNNEL.md` — 4-stage funnel
  template (visit → install → signup → first prediction → first win)
  with the SQL behind every stage.

**LAW gates**
- LAW-26 server-truth: UTM source is also stored on the server when
  the user signs up so the cookie can never lie.

**Acceptance test**
- A test UTM journey (`?utm_source=brainstorm`) lands a row in
  `analytics_events` with `props.utm_source = 'brainstorm'`.

### S79.8 — Press kit + media assets (½ day)

**Deliverables**
- `web/src/app/press/page.tsx` — single page with:
  - 3-paragraph "Rivala in 30 seconds".
  - Founder bio + headshot (Anouar Ohsain, 1 paragraph + photo).
  - Logo downloads: `rivala-logo.svg`, `rivala-logo-light.png`,
    `rivala-logo-dark.png`, `rivala-logomark.svg`, `rivala-logo.eps`.
  - Brand colors PDF (`rivala-brand-colors.pdf`).
  - Screenshot grid: 12 hero screenshots downloadable as a 200 MB
    `rivala-screenshots.zip`.
  - Press contact: `press@rivala.app`.
- `web/public/press/` — host the assets.
- `docs/BRAND.md` — formal brand guidelines page (logo clear space, do/
  don't, color tokens, font fallbacks).
- `web/src/app/press/feed.xml/route.ts` — RSS for press releases (1
  pre-launch placeholder).

**LAW gates**
- LAW-27: press copy in en/fr/ar parity (3 versions of the page).

**Acceptance test**
- Manual: every download link returns HTTP 200 and a non-zero
  Content-Length, every image alt-text present, page lighthouse ≥ 95.

---

## 4. The 250-quality-points checklist (P0 → P3)

> Sized so a future "did we polish enough?" review can grep for the
> P-codes. Numbers in `[brackets]` map to the pass that owns the
> point.

### P0 — submission-blocking (90 points)

```
[S79.1] P0-001  Title ≤ 60 chars on every Next.js route
[S79.1] P0-002  Description ≤ 160 chars on every Next.js route
[S79.1] P0-003  OG title + description present on every route
[S79.1] P0-004  Twitter Card meta on every route
[S79.1] P0-005  Canonical URL on every route
[S79.1] P0-006  hreflang triplet on every route (en/fr/ar + x-default)
[S79.1] P0-007  Schema.org Organization JSON-LD on /
[S79.1] P0-008  Schema.org WebApplication JSON-LD on /
[S79.1] P0-009  Schema.org BreadcrumbList on every nested page
[S79.1] P0-010  theme-color meta = #14E7B8
[S79.1] P0-011  Lang attribute matches locale
[S79.1] P0-012  dir="rtl" on /ar variants
[S79.1] P0-013  Viewport meta with maximum-scale=5 (a11y)
[S79.1] P0-014  manifest.json points to actual icons
[S79.1] P0-015  Apple touch icon present at /apple-touch-icon.png

[S79.2] P0-016  sitemap-index.xml at /sitemap.xml
[S79.2] P0-017  sitemap-static.xml × 3 locales = 24 entries minimum
[S79.2] P0-018  sitemap-tipsters.xml dynamically generated
[S79.2] P0-019  sitemap-blog.xml dynamically generated
[S79.2] P0-020  All sitemap entries have lastmod
[S79.2] P0-021  All sitemap entries have changefreq
[S79.2] P0-022  All sitemap entries have priority (0.0 – 1.0)
[S79.2] P0-023  Sitemap validates against sitemap.xsd
[S79.2] P0-024  robots.txt allows / disallows correctly
[S79.2] P0-025  robots.txt points to sitemap-index.xml

[S79.3] P0-026  OG image factory deployed as Edge Function
[S79.3] P0-027  4 templates wired (home, tipster, match, blog)
[S79.3] P0-028  Cache headers on rendered images (5 min / 1 day)
[S79.3] P0-029  Fallback to static og-image.png on EF failure
[S79.3] P0-030  PNG output validates as 1200 × 630
[S79.3] P0-031  Twitter Card preview tested live

[S79.4] P0-032  /blog, /glossary, /how-it-works, /about, /press, /jobs ship
[S79.4] P0-033  Each new route has metadata + OG override
[S79.4] P0-034  Content parity en/fr/ar enforced via test
[S79.4] P0-035  RSS feed at /blog/feed.xml validates as RSS 2.0
[S79.4] P0-036  Glossary has ≥ 30 entries with internal anchors
[S79.4] P0-037  How-it-works has 4 numbered steps
[S79.4] P0-038  About page has founder + mission

[S79.5] P0-039  Apple title × en/fr/ar (≤ 30 chars each)
[S79.5] P0-040  Apple subtitle × en/fr/ar (≤ 30 chars each)
[S79.5] P0-041  Apple promo text × 3 variants × en/fr/ar
[S79.5] P0-042  Apple keyword field × en/fr/ar (≤ 100 chars)
[S79.5] P0-043  Apple description × en/fr/ar (≤ 4 700 chars)
[S79.5] P0-044  Apple "What's New" × en/fr/ar (≤ 4 000 chars)
[S79.5] P0-045  All Apple fields pass copy_audit.py --asometa

[S79.6] P0-046  Play app name × en/fr/ar (≤ 30 chars each)
[S79.6] P0-047  Play short description × en/fr/ar (≤ 80 chars)
[S79.6] P0-048  Play long description × en/fr/ar (≤ 4 000 chars)
[S79.6] P0-049  Play tagline × en/fr/ar (≤ 50 chars)
[S79.6] P0-050  Play Data Safety form filled
[S79.6] P0-051  Play content rating answers locked
[S79.6] P0-052  /data-deletion route shipped
[S79.6] P0-053  All Play fields pass copy_audit.py --asometa

[S79.7] P0-054  UTM cookie middleware live
[S79.7] P0-055  Plausible script wired to NEXT_PUBLIC_PLAUSIBLE_DOMAIN
[S79.7] P0-056  GA4 fallback script wired
[S79.7] P0-057  Custom events: cta_download_ios, cta_download_android
[S79.7] P0-058  Custom events: cta_explore, blog_read_complete, glossary_term_view
[S79.7] P0-059  mv_marketing_attribution view migrated
[S79.7] P0-060  Test UTM journey lands a row server-side

[S79.8] P0-061  /press route shipped × en/fr/ar
[S79.8] P0-062  rivala-logo.svg downloadable
[S79.8] P0-063  rivala-logo-light.png downloadable (≥ 1 200 px wide)
[S79.8] P0-064  rivala-logo-dark.png downloadable (≥ 1 200 px wide)
[S79.8] P0-065  rivala-logomark.svg downloadable
[S79.8] P0-066  rivala-logo.eps downloadable
[S79.8] P0-067  rivala-brand-colors.pdf downloadable
[S79.8] P0-068  rivala-screenshots.zip downloadable
[S79.8] P0-069  press@rivala.app inbox configured
[S79.8] P0-070  /press/feed.xml validates as RSS 2.0

[S79.x] P0-071  Lighthouse SEO ≥ 95 on every page
[S79.x] P0-072  Lighthouse Performance ≥ 90 on every page
[S79.x] P0-073  Lighthouse Best Practices ≥ 95 on every page
[S79.x] P0-074  Lighthouse Accessibility ≥ 95 on every page
[S79.x] P0-075  No console errors in production build
[S79.x] P0-076  No console warnings in production build
[S79.x] P0-077  All images have alt text
[S79.x] P0-078  All buttons have aria-label or visible text
[S79.x] P0-079  All forms have <label for>
[S79.x] P0-080  All links have href (no <a> with onClick only)
[S79.x] P0-081  Color contrast ≥ 4.5:1 on body text
[S79.x] P0-082  Color contrast ≥ 3:1 on UI components
[S79.x] P0-083  All interactive elements ≥ 44 × 44 px touch target
[S79.x] P0-084  Skip-to-content link on every page
[S79.x] P0-085  Page works without JavaScript (server-rendered HTML)
[S79.x] P0-086  All locale variants have working navigation
[S79.x] P0-087  Mobile viewport tested at 375 px (iPhone SE)
[S79.x] P0-088  Tablet viewport tested at 768 px (iPad)
[S79.x] P0-089  Desktop viewport tested at 1 440 px
[S79.x] P0-090  RTL viewport tested with Arabic content
```

### P1 — high impact, ship if time (90 points)

```
[S79.1] P1-091  FAQ JSON-LD on /how-it-works (rich result eligible)
[S79.1] P1-092  HowTo JSON-LD on /how-it-works steps
[S79.1] P1-093  Article JSON-LD on /blog/[slug]
[S79.1] P1-094  Person JSON-LD on /about (founder)
[S79.1] P1-095  SoftwareApplication JSON-LD on /
[S79.1] P1-096  Review aggregateRating (placeholder, populated post-launch)
[S79.1] P1-097  Manifest.json with correct purpose=any maskable
[S79.1] P1-098  Apple `apple-mobile-web-app-capable=yes`
[S79.1] P1-099  Apple status bar style `black-translucent`
[S79.1] P1-100  msapplication-TileColor

[S79.2] P1-101  Per-locale sitemap (sitemap-en.xml / fr / ar)
[S79.2] P1-102  Image sitemap entries on /blog (image:loc)
[S79.2] P1-103  Video sitemap entries on /how-it-works (placeholder)
[S79.2] P1-104  Sitemap regenerated daily by cron
[S79.2] P1-105  IndexNow ping on sitemap regeneration

[S79.3] P1-106  OG image carries division ribbon color
[S79.3] P1-107  OG image carries country flag emoji
[S79.3] P1-108  OG image carries locale-aware ROI suffix (% / 倍 / × etc.)
[S79.3] P1-109  OG image cached on Supabase Storage (long-tail tipsters)
[S79.3] P1-110  OG image stale-while-revalidate

[S79.4] P1-111  Blog post 1: "Why MENA football needs its own network"
[S79.4] P1-112  Blog post 2: "The tipster economy explained"
[S79.4] P1-113  Blog post 3: "Soft launch recap" (T-3 placeholder)
[S79.4] P1-114  Glossary entry: ROI
[S79.4] P1-115  Glossary entry: Win rate
[S79.4] P1-116  Glossary entry: Streak
[S79.4] P1-117  Glossary entry: Division (5 entries: Captain, Ultra, Elite, Legend, Icon)
[S79.4] P1-118  Glossary entry: XP
[S79.4] P1-119  Glossary entry: Tipster level
[S79.4] P1-120  Glossary entry: Amplification
[S79.4] P1-121  Glossary entry: Premium follow
[S79.4] P1-122  Glossary entry: Coin drop
[S79.4] P1-123  Glossary entry: Country War
[S79.4] P1-124  Glossary entry: Stand
[S79.4] P1-125  Glossary entry: Trust score
[S79.4] P1-126  Glossary entry: Pin slot
[S79.4] P1-127  Glossary entry: Tipster of the Week
[S79.4] P1-128  Glossary cross-links: every term references ≥ 1 other term
[S79.4] P1-129  /how-it-works step 1: predict
[S79.4] P1-130  /how-it-works step 2: win
[S79.4] P1-131  /how-it-works step 3: climb
[S79.4] P1-132  /how-it-works step 4: cash out (coins → IAP packs)
[S79.4] P1-133  /how-it-works animated illustration per step
[S79.4] P1-134  /about: founder bio paragraph
[S79.4] P1-135  /about: mission paragraph
[S79.4] P1-136  /about: MENA-first thesis paragraph
[S79.4] P1-137  /jobs: 1 placeholder posting (Marketing Lead)

[S79.5] P1-138  Apple title variant tested in App Store Connect preview
[S79.5] P1-139  Apple subtitle highlights MENA + tipsters
[S79.5] P1-140  Apple promo text variant A: WC2026 hook
[S79.5] P1-141  Apple promo text variant B: free coins hook
[S79.5] P1-142  Apple promo text variant C: social proof hook
[S79.5] P1-143  Apple keywords researched via Search Ads volume
[S79.5] P1-144  Apple description bullet list ≤ 6 items

[S79.6] P1-145  Play app name variant tested in Play Console preview
[S79.6] P1-146  Play short description leads with WC2026 mention
[S79.6] P1-147  Play long description has callout for MENA users
[S79.6] P1-148  Play tagline ≤ 50 chars
[S79.6] P1-149  Play "Recent changes" auto-generated from CHANGELOG.md
[S79.6] P1-150  Play promo video uploaded (30 s, MP4 H.264)

[S79.7] P1-151  Custom event: scroll_depth_25
[S79.7] P1-152  Custom event: scroll_depth_50
[S79.7] P1-153  Custom event: scroll_depth_75
[S79.7] P1-154  Custom event: scroll_depth_100
[S79.7] P1-155  Funnel: visit → install (Plausible goal)
[S79.7] P1-156  Funnel: install → signup (Supabase event)
[S79.7] P1-157  Funnel: signup → first_prediction (Supabase event)
[S79.7] P1-158  Funnel: first_prediction → first_win (Supabase event)
[S79.7] P1-159  Funnel: first_win → first_iap (Supabase event)
[S79.7] P1-160  UTM source persists across signup
[S79.7] P1-161  UTM source persists across IAP
[S79.7] P1-162  Attribution dashboard SQL written

[S79.8] P1-163  Press 1-pager PDF
[S79.8] P1-164  Press: 12 hero screenshots
[S79.8] P1-165  Press: 3 device-frame mockups (iPhone, Android, iPad)
[S79.8] P1-166  Press: 60-second hero video MP4
[S79.8] P1-167  Press: founder headshot (1 200 × 1 200 + 400 × 400)
[S79.8] P1-168  Press: brand-colors PDF
[S79.8] P1-169  Press: brand-fonts ZIP
[S79.8] P1-170  /press has copyable bio block (3 lengths: 1-line, 1-paragraph, 3-paragraphs)
[S79.8] P1-171  /press has "as seen in" placeholder
[S79.8] P1-172  /press has past press releases (RSS-fed)

[S79.x] P1-173  All routes tested at network throttling (3G + Slow 4G)
[S79.x] P1-174  Largest Contentful Paint < 2.5 s
[S79.x] P1-175  First Input Delay < 100 ms
[S79.x] P1-176  Cumulative Layout Shift < 0.1
[S79.x] P1-177  Total Blocking Time < 200 ms
[S79.x] P1-178  Time to Interactive < 3.8 s
[S79.x] P1-179  Speed Index < 3.4 s
[S79.x] P1-180  All fonts use font-display: swap
```

### P2 — nice to have (50 points)

```
[S79.4] P2-181  /blog has tag filtering
[S79.4] P2-182  /blog has author pages
[S79.4] P2-183  /blog has reading time estimate
[S79.4] P2-184  /blog has table of contents
[S79.4] P2-185  /blog has previous/next post links
[S79.4] P2-186  /blog has share buttons (Twitter / WhatsApp / Telegram)
[S79.4] P2-187  /blog has comments (Giscus, GitHub-backed)
[S79.4] P2-188  /glossary has search field
[S79.4] P2-189  /glossary has alphabetical jump links

[S79.3] P2-190  OG image template: leaderboard
[S79.3] P2-191  OG image template: country war
[S79.3] P2-192  OG image template: TOTW winner
[S79.3] P2-193  OG image: locale-aware text rendering (ar font fallback)
[S79.3] P2-194  OG image: "ya as seen on" carousel mock for Twitter

[S79.7] P2-195  Cohort analysis on Supabase materialized view
[S79.7] P2-196  D1, D7, D30 retention SQL
[S79.7] P2-197  LTV by acquisition channel
[S79.7] P2-198  Funnel drop-off heatmap
[S79.7] P2-199  Power user identification (top 5 % by event count)

[S79.8] P2-200  Newsletter signup form on /press
[S79.8] P2-201  Newsletter delivered via Resend
[S79.8] P2-202  Welcome sequence (3 emails over 7 days)
[S79.8] P2-203  Newsletter sign-up landing page

[S79.x] P2-204  Sitemap.xml ping to Google Search Console on regenerate
[S79.x] P2-205  Sitemap.xml ping to Bing on regenerate
[S79.x] P2-206  Yandex IndexNow integration
[S79.x] P2-207  Web Vitals reported to Plausible
[S79.x] P2-208  Real User Monitoring on web
[S79.x] P2-209  Bot detection (block scrapers from /api/og)
[S79.x] P2-210  CDN purge on deploy
[S79.x] P2-211  Stale-while-revalidate on all pages
[S79.x] P2-212  Image lazy-loading on every <img>
[S79.x] P2-213  Priority hints on hero images (fetchpriority="high")
[S79.x] P2-214  Resource hints (preconnect to fonts.googleapis.com)
[S79.x] P2-215  HTTP/2 server push (where supported)
[S79.x] P2-216  Brotli compression enabled
[S79.x] P2-217  Gzip fallback enabled
[S79.x] P2-218  Service worker for offline /blog reading
[S79.x] P2-219  PWA installable from web
[S79.x] P2-220  Add-to-home-screen prompt
[S79.x] P2-221  Push subscription via web (deferred to post-launch)
[S79.x] P2-222  Webmaster tools verified (Google + Bing)
[S79.x] P2-223  Sitemap submitted to Google Search Console
[S79.x] P2-224  Sitemap submitted to Bing Webmaster Tools
[S79.x] P2-225  Schema validator green (validator.schema.org)
[S79.x] P2-226  Open Graph debugger green (Facebook)
[S79.x] P2-227  Twitter Card validator green
[S79.x] P2-228  LinkedIn Post Inspector green
[S79.x] P2-229  Slack unfurl preview green
[S79.x] P2-230  WhatsApp unfurl preview green
```

### P3 — post-launch / polish (20 points)

```
[S79.x] P3-231  A/B test framework on /
[S79.x] P3-232  CMS for /blog (deferred to S81)
[S79.x] P3-233  Comment moderation queue
[S79.x] P3-234  Newsletter subscriber dashboard
[S79.x] P3-235  Press inbox routing rules
[S79.x] P3-236  Affiliate link generator
[S79.x] P3-237  Referral tracking (UTM stamped)
[S79.x] P3-238  Influencer onboarding form
[S79.x] P3-239  Sponsorship inquiry form
[S79.x] P3-240  Internationalization to es / pt
[S79.x] P3-241  /blog migration to Notion-as-CMS
[S79.x] P3-242  /jobs auto-pulled from Workable
[S79.x] P3-243  /press auto-pulled from a CMS
[S79.x] P3-244  Web analytics dashboard for the founder
[S79.x] P3-245  Real-time visitors widget on /
[S79.x] P3-246  ChatGPT plugin manifest
[S79.x] P3-247  Apple Search Ads campaign live
[S79.x] P3-248  Google Ads campaign live (search + UAC)
[S79.x] P3-249  Meta Ads campaign live (FB + IG)
[S79.x] P3-250  TikTok creator partnership live
```

---

## 5. Acceptance test (definition-of-done for the whole sprint)

```bash
# 1. Web companion gates (new)
( cd web && npm run lint && npm run build && npm run test )

# 2. Lighthouse all-routes audit
node web/scripts/lighthouse-batch.mjs   # asserts all P0-071..P0-074

# 3. Schema/OG/Twitter validators
bun web/scripts/validate-schemas.ts
bun web/scripts/validate-og.ts
bun web/scripts/validate-twitter.ts

# 4. Sitemap validator
( cd web && npm run validate:sitemap )

# 5. ASO copy audit (existing, but extended ruleset)
python scripts/copy_audit.py --asometa

# 6. Cross-stack
./scripts/validate_local.sh
```

The sprint is **done** when every command returns exit 0 and every P0
checkbox above is ticked. P1 is best-effort; P2/P3 carry over to S80+.

---

## 6. Blocker register additions

The S73.7 cumulative review adds these to the existing 17-blocker list:

| Code | Owner | Blocking | Action |
|---|---|---|---|
| `[HUMAN-Q]` | Anouar | TOTW cron schedule (S73.6 dormant) | Configure 2 cron rows in Supabase scheduler |
| `[HUMAN-R]` | Anouar | S79.7 marketing attribution | Provision GA4 property + Plausible domain |
| `[HUMAN-S]` | Anouar | S79.3 OG fetches + S79.1 sameAs | Verify ownership of `rivala.app` in Search Console + Bing Webmaster |
| `[HUMAN-T]` | Anouar | S79.6 Play Data Safety | Review the auto-filled Data Safety form in Play Console |
| `[HUMAN-U]` | Anouar | S79.8 press kit | Provide founder headshot at 1 200 × 1 200 |

Total blocker list now: **22 blockers** (`[HUMAN-A]` → `[HUMAN-U]`,
plus `[HUMAN-Q]`).

---

## 7. Calendar

```
2026-05-23  S79.1 Web SEO core
            S79.2 Sitemap depth
2026-05-24  S79.3 OG factory
2026-05-25  S79.4 Content scaffold (writing day)
2026-05-26  S79.5 Apple ASO
            S79.6 Play ASO
2026-05-27  S79.7 Marketing analytics
            S79.8 Press kit
2026-05-28  Store submission deadline
2026-06-01  Soft launch
2026-06-10  Hard launch (WC2026 kickoff)
```

---

## 8. Why this matters

The Flutter app could ship at S78.7 and acquire users via App Store /
Play Store search alone — but every channel that doesn't go through
the stores (organic Google, social shares, press coverage, blog SEO,
Twitter unfurls, WhatsApp shares, founder LinkedIn posts) routes
through the web companion. Today the web companion is a 5-page
formality. After S79 it's a **discovery surface**: every public
tipster has a unique URL, every match has a shareable card, every
glossary term ranks for low-competition long-tail searches, every
blog post becomes a top-of-funnel asset. The 5-day investment is what
turns a launched-app into a **launched-product**.

Onward.
