# RIVALA — S95 PREMIUM + AGENTIC MASTER PLAN

> Grounded in 2026 research: Anthropic's official agent methods (Building
> Effective Agents · Context Engineering · Spec-Driven Dev · multi-agent
> patterns) + premium football-app UX (FotMob benchmark, momentum bars,
> forgiving streaks, dopamine loops) + Flutter AAA (Impeller 120fps, token
> theming, Rive, haptics). Turns "how do we work + how do we design" into one
> executable plan, wired to the S94 launch-blockers. (Sources at end.)

---

## PART A — The agentic method upgrade (how WE build)

The research confirms our instincts and names the gaps. The workflow all teams converge on: **Research → Plan → Execute → Review → Ship**, with planning separated from execution and a **critique-subagent** that tries to *refute* results (exactly the S94 QA audit).

**Shipped:** `CLAUDE.md` (Anthropic best-practice #1 — always-loaded context, ≤200 lines).

**To set up (this plan ships it):**
1. **`.claude/agents/`** — reusable specialized subagents encoding the slices that worked this session, each with a clean focused prompt + minimal tools:
   - `qa-auditor` — startup-grade read-only audit (the S94 pattern: cases matrix + state table + ranked fixes, cite file:line).
   - `supabase-migration` — economy/migration work under the gates (append-only, server-authoritative, enum discipline, RLS).
   - `flutter-ui` — premium UI + i18n-parity sweeps (PremiumChip/CountryFlag/TeamCrest/DiceBear system, analyze 0/0).
   - `research-scout` — web/GitHub scraping for best practices (read-only).
2. **`.claude/rules/*.md`** — extract the deep LAWs from CLAUDE.md into focused rule files (economy, i18n, migrations) referenced just-in-time.
3. **Spec-Driven Development** — for each big feature (e.g. the B6 ad-reward RPC, the B4 leaderboard rebuild), write a short spec (goal + constraints + acceptance criteria) → plan → code, each reviewed. The S90–S95 docs already are our specs.
4. **Multi-agent discipline** — fan-out for audits/sweeps/research; **agents never commit** (main session commits sequentially → no git races); expect rate-limits → fall back inline + say so. Patterns to use: **parallelization** (independent slices), **evaluator-optimizer** (critique loop), **orchestrator-workers** (this session).
5. **Gates as hooks (optional, high-value):** a pre-commit hook running `flutter analyze` + a JSON-parity check + a migration-number-collision check would make the gates automatic (the S94 chat-room + enum + `0134` collisions would've been caught).

---

## PART B — Premium dopamine design brainstorm (football-app-inspired)

**North star: FotMob-grade** — "clean UI married with genuine analytical capability," *less cluttered* than SofaScore. Rivala adds the gamified-social-farming layer on top. The dopamine science: **dopamine fires in anticipation, before the reward** → design for *proximity to reward*, *variable* rewards, and *forgiving* streaks.

### The signature patterns to adopt (mapped to Rivala)
| Pattern (from the leaders) | Rivala application |
|---|---|
| **Match momentum bar** (attacking probability/min, taller = closer to a goal) | Live match cards + match detail — a premium data-viz that makes matches feel alive; ties into the predict CTA. |
| **Progress rings / proximity-to-reward** | POWER mining claim ring (fills to next claim), XP-to-next-level, division progress, **quest completion rings** — show users they're *close* (dopamine before reward). |
| **Variable rewards** (uncertainty > predictable) | Wheel, scratch, coin drops already do this — lean in: mystery daily bonus, surprise "big win" moments with confetti + haptic. |
| **Forgiving streaks** (pause/grace days — never break-forever) | The streak shield exists; add **grace days / weekend skips** to the mining + derby + login streaks. Breaking a streak forever is a churn trap (2026 best-practice). |
| **Micro-interactions + haptics on every key action** | Bet/pick lock, coin credit (odometer roll + teal glow), cash-out, odds change, division-up — **haptics everywhere = free polish**. |
| **Celebration moments** | Prediction win, derby correct, cosmetic unlock, division promotion → confetti + Rive burst + haptic + sound. |
| **Contextual notifications** (not blasts; earn the interrupt) | Derby-of-the-day at the user's active hour (lunch = most responsive); "your streak is at risk" grace nudge; rich-media win-cards (+25% reaction). Predictive re-engagement on early churn signals (the D3 reactivation cron exists — make it contextual). |
| **Live-as-a-game front-end** | Progress bars stacked along edges during a live match; goal-flash edge ceremony (the hook exists). |

### The premium visual system (confirms S92 + adds structure)
- **FEWER packages, master the fundamentals** — the research's #1 premium insight, and exactly our SVG/emoji/DiceBear/PremiumChip doctrine. Keep it.
- **Momentum + prediction widgets** are the two things that make a football app feel premium AND drive the core loop. Prioritize them.
- **Coherence** (the S94 gap): one `IdentityRow` everywhere; one token theme; one celebration system.

---

## PART C — Flutter AAA implementation (2026 state-of-the-art)

| Upgrade | Action | Why |
|---|---|---|
| **Impeller** | Verify it's enabled (default 2026); QA for shader jank | 120fps, 50% faster raster, no first-frame jank |
| **Token theming via `ThemeExtension`** | Migrate `AppColors` static consts → a `RivalaTheme` ThemeExtension in `ThemeData` (single source of truth: colors/type/shape/elevation/glass) | Structure + intent, not scattered constants; scales; enables true dark/OLED |
| **Dark/OLED** | Dark-gray surfaces (already `#050E12`/`#0D1924`), `ThemeMode.system` where relevant, AA contrast | Platform requirement + battery |
| **Rive** (state-driven) | Prediction-lock ceremony, goal-flash, division-up, mining claim ring, wheel | Interactive, responsive to input — beats Lottie for game/reward moments |
| **Haptics sweep** | `haptic_feedback` unified API on every confirm/win/boundary (extend the existing `HapticFeedback` usage) | Most overlooked, most impactful polish |
| **Glassmorphism (disciplined)** | `BackdropFilter` on nav/chrome only (≤2 layers, never animate blur radius) — matches the S92 iOS-26 rule | Premium, but blur is expensive |
| **Game libs** | Adopt `flutter_fortune_wheel` (retire hand-built wheel), a scratcher lib; `confetti` already in | Server stays authoritative; lib = presentation |
| **Loading** | Finish the shimmer-skeleton sweep (16 screens, S94) | No spinners for content |

---

## PART D — Web companion (Next.js `web/`)

Don't forget it — it's the viral + SEO surface (already partly built: `/boost`, share redirects, OG images, `.well-known` deep links).
- **Share/win-cards**: server-rendered OG cards for picks/derby/tipster (the `/api/og/tipster` route is missing per the launch audit — build it). Every shared card = an install funnel.
- **Landing**: premium dark landing mirroring the app's identity (flags/crests/momentum), FR/EN/AR, WC2026 hero, "predict free, no gambling" framing, store badges (fix the `com.rivala.app`↔`app.rivala.mobile` link mismatch).
- **SEO + deep links**: sitemap ✅, Universal Links (need TEAM_ID/SHA-256 — human), match/derby/tipster pages with `generateMetadata`.
- **Parity of doctrine**: same visual system + no-gambling framing + trilingual.

---

## PART E — The meticulous roadmap (wired to S94 blockers)

**Phase 0 — trivial launch-blockers (now):** ✅ B1 enum + ✅ B2 chat rooms (`0137`) · B10 premium crown · B8 daily escalator · B12 TOTW hero-stand · set up `.claude/agents/` + rules.

**Phase 1 — revenue + correctness + premium feel (days):** B5 arcade de-dup · **B6 `claim_ad_reward` RPC (the revenue engine)** · B11 wire the ad slots ("▶ ad → bonus") · B3 chat-bypass RLS · one `IdentityRow` widget · `ThemeExtension` token theme · haptics sweep · shimmer sweep · momentum-bar widget.

**Phase 2 — depth + fairness (post-WC spike):** B4 leaderboard rebuild (real points/WR/floors/anti-herd/multi-axis) · B7 verified-promotion engine · Rive celebration system · forgiving-streak grace days · social quest engine (S93) · guest-play · web win-cards.

**Phase 3 — airdrop-grade tokenomics (S94 B9):** one canonical hash writer + advisory lock · dead-letter + nightly reconciliation · snapshot/global/earned-vs-purchased views · **`RIVALA_TOKENOMICS_v1` trilingual explainer**.

---

## Sources (high-signal)
- Anthropic: [Building Effective Agents](https://www.anthropic.com/research/building-effective-agents) · [Context Engineering](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents) · [Writing Tools for Agents](https://www.anthropic.com/engineering/writing-tools-for-agents) · [Multi-agent research system](https://www.anthropic.com/engineering/multi-agent-research-system) · [Claude Code best practices](https://code.claude.com/docs/en/best-practices)
- Agentic OSS: [awesome-claude-code](https://github.com/hesreallyhim/awesome-claude-code) · [awesome-claude-code-subagents](https://github.com/VoltAgent/awesome-claude-code-subagents) · [Spec-Driven Dev](https://www.datacamp.com/tutorial/spec-driven-development-with-claude-code)
- Football UX: [FotMob vs others 2026](https://unstar.app/blog/fotmob-onefootball-espn-365scores-sofascore-football-score-apps-ranked-2026) · [Flashscore Match Momentum](https://www.flashscore.com/news/momentum/W82o7eCa/) · [Sports apps steal game mechanics](https://geekvibesnation.com/leveling-up-the-viewing-experience-how-live-sports-apps-are-borrowing-video-game-mechanics-to-engage-fans/) · [Designing for Dopamine](https://uxmag.medium.com/designing-for-dopamine-540224fb0979)
- Flutter AAA: [Impeller 120fps 2026](https://shindekalpesharun.medium.com/flutter-impeller-how-to-achieve-native-120fps-performance-in-2026-68ec28cc71e5) · [Token design system](https://medium.com/@shahriarhu/building-a-token-based-design-system-in-flutter-that-actually-scales-280036aa3cd2) · [Premium UI without heavy packages](https://medium.com/@ankii8946/how-i-built-a-premium-looking-flutter-ui-without-heavy-design-packages-8f8a401dedae/) · [flutter_fortune_wheel](https://pub.dev/packages/flutter_fortune_wheel)
