#!/usr/bin/env python3
"""Fetch premium open-source UI assets for Rivala (S92 asset strategy v2).

Web3-app doctrine: don't hand-draw assets (that's how you get the "bâclé"
look) — pull CONSISTENT, PREMIUM, OPEN-SOURCE sets that render identically on
every platform, and automate the fetch. Run once; re-run to add codepoints.
Network required.

    python scripts/fetch_premium_assets.py

Downloads:
  - Twemoji (CC-BY 4.0, github.com/jdecked/twemoji) SVGs for the emoji Rivala
    renders in UI -> app/assets/emoji/<hex>.svg. Twemoji is why Discord/many
    apps show the SAME emoji on iOS/Android/web — no more "tofu" boxes.
  - IBM Plex Sans Arabic (OFL, google/fonts) .ttf weights 400/500/600/700 ->
    app/assets/fonts/. Bundling guarantees Arabic glyphs render identically on
    every device instead of falling back to a broken/Tofu system font. After
    running, uncomment the IBMPlexSansArabic block in app/pubspec.yaml.

Already handled WITHOUT this script (documented for completeness):
  - Country flags -> app/assets/flags/svg/ (hampusborgos/country-flags,
    public domain) — REAL official flags, bundled + premium-framed. [done]
  - Club logos    -> api-sports.io CDN at RUNTIME via CachedNetworkImage
    (licensed by the data API). Bundling trademarked logos = rejection risk. [done]
  - Avatars       -> DiceBear runtime API (code MIT, api.dicebear.com), style
    'shapes' (abstract, brand-safe), deterministic per user. No bundling. [done]
  - UI icons      -> Material Symbols (ships with Flutter) — premium + free.

Optional premium icon set (uncomment ICON block): Phosphor (MIT) curated
glyphs for badges/divisions. Or add the `phosphor_flutter` pub package instead.
"""
import os
import sys
import urllib.request

ROOT = os.path.dirname(os.path.abspath(__file__))
EMOJI_OUT = os.path.join(ROOT, "..", "app", "assets", "emoji")
FONTS_OUT = os.path.join(ROOT, "..", "app", "assets", "fonts")
TWEMOJI = "https://cdn.jsdelivr.net/gh/jdecked/twemoji@latest/assets/svg/"
# IBM Plex Sans Arabic ships in the Google Fonts OFL repo; raw .ttf per weight.
IBM_PLEX_ARABIC = (
    "https://raw.githubusercontent.com/google/fonts/main/ofl/ibmplexsansarabic/"
)

# IBM Plex Sans Arabic weights Rivala uses (matches BrandTypography scale +
# the pubspec IBMPlexSansArabic declaration: 400/500/600/700).
ARABIC_FONTS = {
    "Regular": 400,
    "Medium": 500,
    "SemiBold": 600,
    "Bold": 700,
}

# Emoji Rivala renders in UI (label -> unicode hex / twemoji filename).
EMOJI = {
    "fire": "1f525",        "soccer": "26bd",      "trophy": "1f3c6",
    "target": "1f3af",      "crown": "1f451",      "shield": "1f6e1",
    "coin": "1fa99",        "star": "2b50",        "lightning": "26a1",
    "medal_gold": "1f947",  "rocket": "1f680",     "handshake": "1f91d",
    "eyes": "1f440",        "muscle": "1f4aa",     "party": "1f389",
    "chart_up": "1f4c8",    "globe": "1f30d",      "lock": "1f512",
}


def fetch(base, mapping, out_dir, label):
    os.makedirs(out_dir, exist_ok=True)
    ok = 0
    for name, code in mapping.items():
        dest = os.path.join(out_dir, code + ".svg")
        if os.path.exists(dest):
            ok += 1
            continue
        try:
            req = urllib.request.Request(
                base + code + ".svg", headers={"User-Agent": "rivala-assets"}
            )
            with urllib.request.urlopen(req, timeout=20) as r, open(dest, "wb") as f:
                f.write(r.read())
            print(f"  ok  {label}: {name} ({code})")
            ok += 1
        except Exception as e:  # noqa: BLE001
            print(f"  FAIL {label}: {name} ({code}): {e}", file=sys.stderr)
    print(f"{label}: {ok}/{len(mapping)} -> {os.path.normpath(out_dir)}")
    return ok


def fetch_fonts(base, weights, out_dir, family, label):
    """Download <family>-<Weight>.ttf for each named weight. Idempotent."""
    os.makedirs(out_dir, exist_ok=True)
    ok = 0
    for weight_name in weights:
        fname = f"{family}-{weight_name}.ttf"
        dest = os.path.join(out_dir, fname)
        if os.path.exists(dest):
            ok += 1
            continue
        try:
            req = urllib.request.Request(
                base + fname, headers={"User-Agent": "rivala-assets"}
            )
            with urllib.request.urlopen(req, timeout=30) as r, open(dest, "wb") as f:
                f.write(r.read())
            print(f"  ok  {label}: {weight_name}")
            ok += 1
        except Exception as e:  # noqa: BLE001
            print(f"  FAIL {label}: {weight_name}: {e}", file=sys.stderr)
    print(f"{label}: {ok}/{len(weights)} -> {os.path.normpath(out_dir)}")
    return ok


def main():
    print("Rivala premium asset fetch (S92 strategy v2)\n")
    fetch(TWEMOJI, EMOJI, EMOJI_OUT, "Twemoji")
    fetch_fonts(
        IBM_PLEX_ARABIC, ARABIC_FONTS, FONTS_OUT, "IBMPlexSansArabic",
        "IBM Plex Sans Arabic",
    )
    print(
        "\nNext: declare 'assets/emoji/' under flutter: assets: in "
        "app/pubspec.yaml, then render via flutter_svg (SvgPicture.asset) "
        "wherever a consistent premium emoji is needed."
    )
    print(
        "Arabic font: once the 4 IBMPlexSansArabic-*.ttf are in "
        "app/assets/fonts/, uncomment the IBMPlexSansArabic family under "
        "flutter: fonts: in app/pubspec.yaml (no-op if already live)."
    )


if __name__ == "__main__":
    main()
