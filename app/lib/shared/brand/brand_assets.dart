/// Typed asset paths for Rivala brand-controlled imagery.
///
/// Reach for these constants instead of hardcoding `'assets/...'` strings
/// at the callsite. Two reasons:
///   1. A typo in a hardcoded path silently renders the asset-missing
///      placeholder in production. With a typed constant, the Dart
///      analyzer catches the typo at edit time.
///   2. When design hands off a new master, the path update lands in
///      one place. Today maybe three callsites reference `home_hero.png`;
///      tomorrow it's twenty.
///
/// Source-of-truth doc: `shared/brand/README.md`. Update both in lockstep
/// when adding or renaming an asset.
library brand_assets;

class BrandAssets {
  BrandAssets._();

  // ── Hero imagery (full-bleed photographic backdrops) ──────────────────
  static const String homeHero = 'assets/images/home_hero.png';
  static const String loginHero = 'assets/images/login_hero.png';
  static const String storeHero = 'assets/images/store_hero.png';
  static const String quizHero = 'assets/images/quiz_hero.png';

  // ── App icons (also referenced by flutter_launcher_icons) ─────────────
  /// 1024×1024 — iOS App Store + Play Store hi-res master.
  static const String iconMaster = 'assets/icon/icon_1024.png';

  /// 512×512 — Play Store legacy upload size.
  static const String icon512 = 'assets/icon/icon_512.png';

  /// 432×432 — Android adaptive icon foreground layer.
  static const String iconForeground = 'assets/icon/icon_foreground.png';

  // ── Aliases (so code reads naturally) ─────────────────────────────────
  /// The runtime in-app logo mark. Renders the same bitmap as the
  /// 1024×1024 master; sized down by the widget.
  static const String logoMark = iconMaster;
}
