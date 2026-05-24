#!/usr/bin/env python3
"""Bulk-sweep unused_import warnings reported by flutter analyze.

Runs flutter analyze, parses every 'Unused import: <pkg>' warning,
removes the matching import line from each file. Re-run flutter
analyze separately to verify.
"""
from __future__ import annotations

import re
import subprocess
from pathlib import Path

result = subprocess.run(
    ['flutter', 'analyze', '--no-fatal-infos'],
    cwd='app',
    capture_output=True, text=True, timeout=180,
)
out = result.stdout + result.stderr

pattern = re.compile(r"Unused import: '([^']+)' - ([^\s][^\s]*) -")
seen = set()
for m in pattern.finditer(out):
    seen.add((m.group(1), m.group(2).strip()))

print(f'found {len(seen)} unused_import warnings')

by_file: dict[str, list[str]] = {}
for imp, fp in seen:
    by_file.setdefault(fp, []).append(imp)

for fp, imps in by_file.items():
    norm = fp.replace('\\', '/')
    full = Path('app') / norm
    if not full.exists():
        print(f'  skip (not found): {norm}')
        continue
    text = full.read_text(encoding='utf-8')
    for imp in imps:
        # Try plain + 'as alias' forms
        text = re.sub(rf"import '{re.escape(imp)}';\n", '', text)
        text = re.sub(rf"import '{re.escape(imp)}' as \w+;\n", '', text)
    full.write_text(text, encoding='utf-8')
    print(f'  {norm}: -{len(imps)} imports')

print('done')
