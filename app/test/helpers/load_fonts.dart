import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// S104 visual-refonte — loads the real bundled fonts into the golden
/// test engine so screen goldens render with ACTUAL type (not Ahem/tofu).
/// Without this, full-screen diagnostics are meaningless. Call once in
/// `setUpAll`. Windows dev machine only (goldens are Windows-only anyway).
Future<void> loadRivalaFonts() async {
  final families = <String, List<String>>{
    'Anton': ['assets/fonts/Anton-Regular.ttf'],
    'Archivo': [
      'assets/fonts/Archivo-Variable.ttf',
      'assets/fonts/Archivo-Italic-Variable.ttf',
    ],
    'SpaceGrotesk': [
      'assets/fonts/SpaceGrotesk-Medium.ttf',
      'assets/fonts/SpaceGrotesk-Bold.ttf',
    ],
    'Inter': [
      'assets/fonts/Inter-Regular.ttf',
      'assets/fonts/Inter-Medium.ttf',
      'assets/fonts/Inter-SemiBold.ttf',
    ],
    'JetBrainsMono': [
      'assets/fonts/JetBrainsMono-Medium.ttf',
      'assets/fonts/JetBrainsMono-SemiBold.ttf',
      'assets/fonts/JetBrainsMono-Bold.ttf',
    ],
    'IBMPlexSansArabic': [
      'assets/fonts/IBMPlexSansArabic-Regular.ttf',
      'assets/fonts/IBMPlexSansArabic-Medium.ttf',
      'assets/fonts/IBMPlexSansArabic-SemiBold.ttf',
      'assets/fonts/IBMPlexSansArabic-Bold.ttf',
    ],
  };

  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    for (final path in entry.value) {
      final file = File(path);
      if (!file.existsSync()) continue;
      loader.addFont(
        Future.value(file.readAsBytesSync().buffer.asByteData()),
      );
    }
    await loader.load();
  }
}
