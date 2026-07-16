/// S112 — local viewing mode.
///
/// Built with `--dart-define=LOCAL_VIEW=true` (scripts/serve_mobile_web.ps1).
/// Purpose: the backend-less web build must let the founder (and CI eyes)
/// REACH and SEE every screen — so the router skips gates and data screens
/// fall back to rich demo content instead of empty/error states.
///
/// NEVER set in production builds; defaults to false, and all demo
/// branches must be additive fallbacks (real data always wins).
const bool kLocalView = bool.fromEnvironment('LOCAL_VIEW');
