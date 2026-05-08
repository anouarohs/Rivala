# Rivala Dopamine Utilities

This directory contains small, reusable motion and feedback primitives for the
S72-S78 launch push. These widgets are intentionally narrow: they provide the
feel, while feature code keeps ownership of data, permissions, payments,
analytics, and navigation.

## Rules

- Prototype v10 is a visual reference only. Runtime truth stays in Riverpod,
  Supabase, Edge Functions, and RLS.
- Motion must never block input unless the feature explicitly opens a modal.
  Decorative layers use `IgnorePointer`.
- New widgets must be RTL-safe. Prefer neutral axes, `AlignmentDirectional`,
  and caller-owned layout direction.
- Sports and coin numbers stay in Latin digits even when the app is in Arabic.
- Feature-specific dopamine must be measured with analytics events when wired.

## Utilities

| File | Purpose | Default timing |
|---|---|---:|
| `haptic.dart` | Four semantic haptic levels: micro, gain, milestone, impact | immediate |
| `confetti_overlay.dart` | Confetti presets for pin success, badge unlock, big win, division up | 900-1800ms |
| `counter_tween.dart` | Latin-digit integer counter for coin/XP gains and losses | 600ms |
| `glow_pulse.dart` | Non-blocking breathing glow for live indicators and hot states | 1500ms loop |

Keep new primitives boring at the API boundary. Feature widgets should read like
product code, not animation code.

