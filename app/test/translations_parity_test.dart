import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Dart-side mirror of `scripts/copy_audit.py` — runs in `flutter test`
/// so CI catches i18n parity drift even when the Python audit isn't
/// configured as a pre-commit hook. Kept deliberately narrow: full key
/// parity + UTF-8 mojibake scan over the values. Banned-substring scans
/// are left to the Python script (richer ruleset).
void main() {
  final translationsDir = Directory('assets/translations');

  test('translations directory exists', () {
    expect(
      translationsDir.existsSync(),
      isTrue,
      reason: 'expected assets/translations/ relative to app/',
    );
  });

  test('every locale flattens to the same key set', () {
    final files = translationsDir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));

    expect(
      files.length,
      greaterThanOrEqualTo(2),
      reason: 'need at least 2 locales to compare parity',
    );

    final keysByLocale = <String, Set<String>>{};
    for (final file in files) {
      final name = file.uri.pathSegments.last.split('.').first;
      final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      keysByLocale[name] = _flattenKeys(json).toSet();
    }

    final pivotName = keysByLocale.keys.first;
    final pivot = keysByLocale[pivotName]!;
    final mismatches = <String>[];
    for (final entry in keysByLocale.entries) {
      if (entry.key == pivotName) continue;
      final onlyPivot = pivot.difference(entry.value);
      final onlyOther = entry.value.difference(pivot);
      for (final k in onlyPivot) {
        mismatches.add('${entry.key}.json missing key: $k');
      }
      for (final k in onlyOther) {
        mismatches.add('$pivotName.json missing key: $k');
      }
    }
    expect(
      mismatches,
      isEmpty,
      reason: 'i18n key drift detected:\n  ${mismatches.join('\n  ')}',
    );
  });

  test('no mojibake sequences in any translation value', () {
    const patterns = [
      'Â', 'Ã©', 'Ã¨', 'Ã¢', 'Ã®', 'Ã´',
      'â€™', 'â€œ', 'â€', 'ðŸ',
    ];
    final files = translationsDir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'));

    final hits = <String>[];
    for (final file in files) {
      final name = file.uri.pathSegments.last;
      final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      _walkValues(json, '', (path, value) {
        for (final pattern in patterns) {
          if (value.contains(pattern)) {
            hits.add('$name :: $path -> contains "$pattern"');
            break;
          }
        }
      });
    }
    expect(
      hits,
      isEmpty,
      reason: 'mojibake detected (ran scripts/copy_audit.py for details):'
          '\n  ${hits.join('\n  ')}',
    );
  });
}

Iterable<String> _flattenKeys(Map<String, dynamic> obj, [String prefix = '']) {
  return obj.entries.expand((e) {
    final key = prefix.isEmpty ? e.key : '$prefix.${e.key}';
    if (e.value is Map<String, dynamic>) {
      return _flattenKeys(e.value as Map<String, dynamic>, key);
    }
    return [key];
  });
}

void _walkValues(
  Map<String, dynamic> obj,
  String prefix,
  void Function(String path, String value) visit,
) {
  for (final entry in obj.entries) {
    final key = prefix.isEmpty ? entry.key : '$prefix.${entry.key}';
    final value = entry.value;
    if (value is Map<String, dynamic>) {
      _walkValues(value, key, visit);
    } else if (value is String) {
      visit(key, value);
    }
  }
}
