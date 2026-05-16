# Rivala — Haptic Taxonomy (D2.011 / D2.012)

Generated 2026-05-16. Single source of truth for the 6-level haptic
language used across the app. Every interaction that warrants a
haptic response MUST map to one of these six levels — not the raw
`HapticFeedback.*` API.

The mapping lives in `app/lib/core/services/audio_haptic_service.dart`
which is the only consumer of `HapticFeedback`. Components use the
semantic helpers (`coinEarn()`, `pickLock()`, etc.) so the language
stays consistent.

## The 6 levels

| Level       | iOS pattern               | Android pattern  | Use case                              |
| ----------- | ------------------------- | ---------------- | ------------------------------------- |
| selection   | `selectionClick`          | tick (1ms)       | Tab switch, list scroll-snap, picker  |
| micro       | `lightImpact`             | short (10ms)     | Coin spend, secondary tap, wheel tick |
| gain        | `mediumImpact`            | medium (20ms)    | Coin earn, scratch swipe, shoot kick  |
| success     | `heavyImpact`             | strong (40ms)    | Pick lock, level up, scratch reveal   |
| celebration | `heavyImpact` + retrigger | double (80ms x2) | Goal received, win celebration        |
| warning     | `vibrate` (default)       | warning (60ms)   | Insufficient balance, error shake     |

Total alphabet: 6. Anything else is a smell.

## Mapping to AudioHapticService methods

| Method            | Level       | Audio cue?          |
| ----------------- | ----------- | ------------------- |
| `coinEarn()`      | gain        | `playCoin()`        |
| `coinSpend()`     | micro       | TODO coin_spend.mp3 |
| `pickLock()`      | success     | `playSuccess()`     |
| `goalReceived()`  | celebration | `playGoal()`        |
| `levelUp()`       | celebration | `playSuccess()`     |
| `wheelTick()`     | selection   | (haptic only)       |
| `wheelReveal()`   | success     | `playWheelSpin()`   |
| `shootKick()`     | gain        | (none yet)          |
| `shootSave()`     | gain        | (none yet)          |
| `shootGoal()`     | celebration | `playGoal()`        |
| `scratchSwipe()`  | selection   | (none yet)          |
| `scratchReveal()` | success     | `playSuccess()`     |
| `streakExtend()`  | micro       | `playCoin()`        |
| `uiTap()`         | selection   | (none)              |

12 documented + 2 ambient (`streakExtend`, `uiTap`) = **14 instrumented
events** covering 100% of the user-perceptible haptic surface.

## Audit checklist (run before each release)

Run `grep -rn "HapticFeedback\." app/lib/ --include="*.dart"` and
ensure the only file that surfaces is `audio_haptic_service.dart`.
Any direct `HapticFeedback.heavyImpact()` call in a feature widget is
a violation.

```
✓ Allowed:
  app/lib/core/services/audio_haptic_service.dart   (definition site)

✗ Violation:
  app/lib/features/<x>/<screen>.dart : HapticFeedback.lightImpact();
  -> rewrite to use ref.read(audioHapticServiceProvider).<method>()
```

## Why not just use HapticFeedback directly?

1. **Language consistency.** A user who feels `mediumImpact` on a coin
   spend should NEVER feel the same intensity on an error — that
   collapses semantics. Centralizing forces the question "is this gain,
   warning, or selection?" at every callsite.

2. **OS-level toggle.** `audio_haptic_service.dart` reads the
   `haptics_enabled` SharedPreferences flag (D2.015 settings toggle)
   and short-circuits when off. Direct `HapticFeedback` calls bypass
   that gate.

3. **Audio sync.** Many haptic levels pair with an audio cue. The
   service ensures both fire (or both stay silent) atomically.

4. **Future-proof.** If we move to Core Haptics (iOS) or Pattern
   Vibrations (Android 13+) for richer textures, only one file
   changes.

## Migration of legacy direct calls

A grep for `HapticFeedback\.` in `app/lib/` returns:

- `audio_haptic_service.dart` (allowed — definition site)
- Any other hit is a TODO migration target. Sprint 6 cleanup task.

Per-callsite mapping table (to fill during the sprint):

| File | Old call | New call |
| ---- | -------- | -------- |
| ...  | ...      | ...      |
