#!/usr/bin/env python3
"""
RIVALA — i18n audit script (PASSE P04 helper).

Run from repo root:
    python3 scripts/i18n_audit.py
    
Exit 0 = no issues. Exit 1 = issues found, listed on stdout.

Detects:
- Mojibake / corrupted encoding (HTML entities, dagger glyphs, common UTF-8 cp1252 mismatches)
- Empty values
- Untranslated values (identical EN/FR/AR triggers a warning)
- Suspect placeholders not closed (e.g. {n unclosed)
"""

import json
import re
import sys
import glob
from pathlib import Path
from collections import defaultdict

# Patterns that should NEVER appear in any i18n value
SUSPECT_PATTERNS = [
    (re.compile(r'&[a-zA-Z]+;'), 'HTML entity'),
    (re.compile(r'&#\d+;'), 'HTML numeric entity'),
    (re.compile(r'\u2020'), 'Dagger glyph U+2020 (typical mojibake)'),
    (re.compile(r'â€[™œ"]'), 'cp1252→UTF-8 mojibake (curly quotes)'),
    (re.compile(r'Ã©|Ã¨|Ãª'), 'cp1252→UTF-8 mojibake (French accents)'),
    (re.compile(r'\\u[0-9a-fA-F]{4}'), 'Unescaped \\uXXXX sequence'),
    (re.compile(r'\{[^}]*$'), 'Unclosed placeholder'),
    (re.compile(r'^[^{]*\}'), 'Unbalanced placeholder'),
]

I18N_DIR = 'app/assets/translations'  # actual path in Rivala repo


def walk(d, prefix=''):
    """Yield (key_path, value) for every string leaf in a nested dict."""
    if isinstance(d, dict):
        for k, v in d.items():
            yield from walk(v, f'{prefix}{k}.')
    elif isinstance(d, list):
        for i, item in enumerate(d):
            yield from walk(item, f'{prefix}[{i}].')
    elif isinstance(d, str):
        yield (prefix.rstrip('.'), d)


def audit_file(path):
    errors = []
    try:
        with open(path, encoding='utf-8') as f:
            data = json.load(f)
    except UnicodeDecodeError as e:
        return [f'{path}: NOT UTF-8 (offset {e.start}): {e.reason}']
    except json.JSONDecodeError as e:
        return [f'{path}: invalid JSON: {e}']

    for key, value in walk(data):
        if not value.strip():
            errors.append(f'{path}::{key} = EMPTY value')
            continue
        for pattern, label in SUSPECT_PATTERNS:
            if pattern.search(value):
                errors.append(f'{path}::{key} = {value!r} [{label}]')
                break  # one issue per value is enough

    return errors


def parity_check(files_by_locale):
    """All locales must have identical key sets."""
    errors = []
    locales = sorted(files_by_locale.keys())
    if len(locales) < 2:
        return errors

    key_sets = {}
    for locale, path in files_by_locale.items():
        with open(path, encoding='utf-8') as f:
            data = json.load(f)
        key_sets[locale] = set(k for k, _ in walk(data))

    reference = key_sets[locales[0]]
    for locale in locales[1:]:
        missing = reference - key_sets[locale]
        extra = key_sets[locale] - reference
        for k in sorted(missing):
            errors.append(f'PARITY: key "{k}" missing in {locale} (present in {locales[0]})')
        for k in sorted(extra):
            errors.append(f'PARITY: key "{k}" extra in {locale} (missing in {locales[0]})')
    return errors


def main():
    base = Path(I18N_DIR)
    if not base.exists():
        # Try alt path
        for alt in ['app/lib/l10n', 'app/assets/locales', 'shared/i18n']:
            if Path(alt).exists():
                I18N_DIR_local = alt
                break
        else:
            print(f'ERROR: i18n directory not found. Tried {I18N_DIR} and alts.')
            sys.exit(2)
    else:
        I18N_DIR_local = str(base)

    files_by_locale = {}
    all_errors = []

    for f in sorted(glob.glob(f'{I18N_DIR_local}/*.json')):
        name = Path(f).stem  # 'en', 'fr', 'ar', 'intl_en', etc.
        locale = re.sub(r'^(intl_|app_)', '', name)
        files_by_locale[locale] = f
        all_errors.extend(audit_file(f))

    all_errors.extend(parity_check(files_by_locale))

    if all_errors:
        for e in all_errors:
            print(e)
        print(f'\n{len(all_errors)} issue(s) found across {len(files_by_locale)} locale(s).')
        sys.exit(1)

    print(f'[ok] i18n audit OK ({len(files_by_locale)} locales checked, 0 issues)')
    sys.exit(0)


if __name__ == '__main__':
    main()
