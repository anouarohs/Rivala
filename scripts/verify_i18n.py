"""Verify translation files parse + key counts match across locales."""
import json
import sys
from pathlib import Path


def count_keys(d, prefix=""):
    n = 0
    for k, v in d.items():
        if isinstance(v, dict):
            n += count_keys(v, f"{prefix}.{k}" if prefix else k)
        else:
            n += 1
    return n


def all_keys(d, prefix=""):
    keys = set()
    for k, v in d.items():
        full = f"{prefix}.{k}" if prefix else k
        if isinstance(v, dict):
            keys |= all_keys(v, full)
        else:
            keys.add(full)
    return keys


def main():
    base = Path(__file__).parent.parent / "app" / "assets" / "translations"
    locales = {}
    for locale in ("en", "fr", "ar"):
        f = base / f"{locale}.json"
        with f.open(encoding="utf-8") as fh:
            data = json.load(fh)
        locales[locale] = data
        print(f"{locale}.json: {count_keys(data)} keys")

    en_keys = all_keys(locales["en"])
    fr_keys = all_keys(locales["fr"])
    ar_keys = all_keys(locales["ar"])

    missing_in_fr = en_keys - fr_keys
    missing_in_ar = en_keys - ar_keys
    missing_in_en_from_fr = fr_keys - en_keys
    missing_in_en_from_ar = ar_keys - en_keys

    print(f"\nFR missing keys (vs EN): {len(missing_in_fr)}")
    for k in sorted(missing_in_fr)[:10]:
        print(f"  - {k}")
    print(f"\nAR missing keys (vs EN): {len(missing_in_ar)}")
    for k in sorted(missing_in_ar)[:10]:
        print(f"  - {k}")
    print(f"\nEN missing (added in FR only): {len(missing_in_en_from_fr)}")
    print(f"EN missing (added in AR only): {len(missing_in_en_from_ar)}")

    parity_ok = (
        len(missing_in_fr) == 0
        and len(missing_in_ar) == 0
        and len(missing_in_en_from_fr) == 0
        and len(missing_in_en_from_ar) == 0
    )
    print(f"\nParity: {'OK' if parity_ok else 'DRIFT'}")
    return 0 if parity_ok else 1


if __name__ == "__main__":
    sys.exit(main())
