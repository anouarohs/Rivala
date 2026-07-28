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

  // S120 — la police d'ICÔNES manquait, et sans elle chaque `Icon()` sort
  // en carré vide (le fameux tofu). Les goldens de widgets s'en accommodaient
  // parce qu'ils montrent surtout du texte ; le premier golden plein cadre du
  // hub Pronos a rendu la loupe, l'éclair et le coin en carrés. Un golden qui
  // ne peut pas juger une icône ne peut pas juger un écran.
  //
  // Le fichier vient du SDK Flutter embarqué dans le dépôt (`flutter/`), donc
  // on remonte depuis `app/`. Si un jour le SDK bouge, on n'échoue pas : on
  // saute, exactement comme pour les polices de marque au-dessus.
  families['MaterialIcons'] = <String>[
    '../flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    '../flutter/bin/cache/dart-sdk/bin/resources/devtools/assets/fonts/'
        'MaterialIcons-Regular.otf',
  ];

  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    var added = false;
    for (final path in entry.value) {
      final file = File(path);
      if (!file.existsSync()) continue;
      loader.addFont(
        Future.value(file.readAsBytesSync().buffer.asByteData()),
      );
      added = true;
      // Une seule variante suffit pour les icônes : les deux chemins
      // ci-dessus sont des replis l'un de l'autre, pas des graisses.
      if (entry.key == 'MaterialIcons') break;
    }
    if (added) await loader.load();
  }
}
