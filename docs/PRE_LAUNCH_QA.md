# Rivala — Pre-Launch QA Checklist (D10.049 / D8.050)

**50 items** — manual device QA executed by Anouar on iPhone 12 (iOS 16+)

- Pixel 6 (Android 13+) before each TestFlight upload AND each App Store
  release.

Sign-off file convention: `docs/QA_SIGNOFFS/<YYYY-MM-DD>-<release>.md`
filled with timestamps + pass/fail per item.

---

## A. INSTALL & ONBOARDING (10)

- [ ] A.1 Fresh install iOS 16+: native splash branded, < 1s perceived.
- [ ] A.2 Fresh install Android 9+: native splash branded, < 1s perceived.
- [ ] A.3 Age gate 18+ appears at first launch (refusal exits Android,
      shows non-dismissible modal iOS).
- [ ] A.4 Onboarding 4 screens (language → country → club → username)
      all accessible, back button works.
- [ ] A.5 Consent checkbox NOT pre-checked on the username screen.
      Submit button disabled until ticked.
- [ ] A.6 Signup email magic link received within 30s.
- [ ] A.7 Signup with Sign in with Apple completes (when enabled — gate
      on Apple 4.8 if email-only available).
- [ ] A.8 First R-Coin reward unlocked < 60s after account creation.
- [ ] A.9 Push permission requested AFTER first reward, NOT at launch.
- [ ] A.10 Country picker functional + change re-renders feed.

## B. CORE FEATURES (12)

- [ ] B.1 Match list shows 10+ matches.
- [ ] B.2 Match detail tabs (Picks / Chat / Stats) all functional.
- [ ] B.3 Pick submit triggers confetti + R-Coin gain animation.
- [ ] B.4 Wheel 3D: 1 free spin per day, next costs coins.
- [ ] B.5 Scratch card: holographic foil swipe-reveal smooth.
- [ ] B.6 Shootout POV: no jank, sound + haptic OK.
- [ ] B.7 Leaderboard global + MA + friends tabs all populated.
- [ ] B.8 Profile of another user: follow + stand booking work.
- [ ] B.9 Tipster profile: verification badge + follower count visible.
- [ ] B.10 Chat room: send + receive < 1s.
- [ ] B.11 Search: typing "real" returns results < 200ms.
- [ ] B.12 Push notification received + deeplink opens correct match.

## C. MONETIZATION (8)

- [ ] C.1 Store: 5 coin packs + 2 premium tiers visible.
- [ ] C.2 Tap on IAP product opens Apple/Google purchase sheet.
- [ ] C.3 Sandbox purchase credits coins + plays celebration.
- [ ] C.4 Premium upgrade: ad-free works immediately.
- [ ] C.5 Restore Purchases works after reinstall.
- [ ] C.6 Subscription management deeplink opens correct iOS/Android page.
- [ ] C.7 Receipt verification: Supabase log shows the round-trip.
- [ ] C.8 Pricing displayed in MAD when device is set to Morocco.

## D. COMPLIANCE (10)

- [ ] D.1 Privacy Policy in-app link opens web page.
- [ ] D.2 Terms of Service in-app link opens web page.
- [ ] D.3 Open Source Licenses page accessible from Settings.
- [ ] D.4 Delete Account: confirm modal then cascade delete (verify in
      Supabase that user row + 3 sample owned tables are empty for that uid).
- [ ] D.5 Export My Data: pending row created + signed URL returned.
- [ ] D.6 Responsible Play page accessible from Settings.
- [ ] D.7 Spending limit toggle: setting 50 MAD/day blocks the next
      purchase that would exceed the cap.
- [ ] D.8 Self-exclusion 7d: store purchase button disabled.
- [ ] D.9 Session cap modal appears after 2h sustained use (ok to
      test by manually setting session_started_at backwards).
- [ ] D.10 Age gate refusal on Android calls `SystemNavigator.pop`.

## E. PERFORMANCE (5)

- [ ] E.1 Cold start iPhone 12 < 2s.
- [ ] E.2 Warm start < 500ms.
- [ ] E.3 Scroll feed 100 items: no visible jank.
- [ ] E.4 Memory peak (game session) < 350 MB (Instruments).
- [ ] E.5 Crash rate over a 30-min session: 0 crashes.

## F. CRASH / EDGE CASES (5)

- [ ] F.1 Airplane mode: OfflineBanner appears, app remains usable for
      cached data.
- [ ] F.2 Force quit mid-purchase: restore on reopen.
- [ ] F.3 Background 30 min then foreground: streams reconnect.
- [ ] F.4 Token expiry 1h: auto-refresh transparent.
- [ ] F.5 Locale switch English → Arabic: no crash, RTL applied.

---

## Sign-off template

```markdown
# QA Sign-off — <YYYY-MM-DD> — <release version>

Tester: Anouar Ohsain
Devices: iPhone 12 Pro (iOS 17.4) / Pixel 6 (Android 14)
Build: rivala@1.0.0-beta.X+Y
Branch: main @ <sha>

## A. INSTALL & ONBOARDING

| #   | iPhone | Pixel | Notes       |
| --- | ------ | ----- | ----------- |
| A.1 | ✅     | ✅    | Splash 0.8s |
| ... |        |       |             |

## Resolution

- Total: X/50 passed
- Blockers: <list>
- Non-blocking issues filed as GitHub issues #...
```
