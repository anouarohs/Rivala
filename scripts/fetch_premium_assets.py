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
TWEMOJI = "https://cdn.jsdelivr.net/gh/jdecked/twemoji@latest/assets/svg/"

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


def main():
    print("Rivala premium asset fetch (S92 strategy v2)\n")
    fetch(TWEMOJI, EMOJI, EMOJI_OUT, "Twemoji")
    print(
        "\nNext: declare 'assets/emoji/' under flutter: assets: in "
        "app/pubspec.yaml, then render via flutter_svg (SvgPicture.asset) "
        "wherever a consistent premium emoji is needed."
    )


if __name__ == "__main__":
    main()
