/// S120 — les polices des cartes OpenGraph, en un seul endroit.
///
/// Les trois routes d'image (`match`, `derby`, `tipsters`) chargeaient
/// chacune leur copie de la même liste. Trois copies d'une connaissance,
/// c'est trois endroits où la corriger — et deux qu'on oublie.
///
/// ## Pourquoi l'arabe est ici
/// Une fois `params` correctement `await` (Next 15), la carte arabe a cessé
/// de retomber sur l'anglais… et a renvoyé **0 octet**, avec
/// `lookupType: 5 - substFormat: 3 is not yet supported` dans les logs.
/// L'hypothèse évidente — « Satori ne sait pas composer l'arabe » — était
/// FAUSSE : mesurée, elle ne tenait pas. Il manquait simplement une police
/// couvrant l'arabe. Avec `IBMPlexSansArabic-Bold` enregistrée, la carte
/// arabe rend 85 Ko sans une seule erreur de shaping.
///
/// La leçon vaut d'être écrite : le message d'erreur pointait vers le moteur
/// de rendu, la cause était l'absence d'un fichier. Ne pas conclure à une
/// limite de dépendance sans avoir essayé.
///
/// Le défaut était invisible AVANT la montée en Next 15 : `params` étant lu
/// de façon synchrone, `params.lang` valait `undefined`, donc toutes les
/// cartes sortaient en anglais. Une carte cassée valait mieux qu'une carte
/// silencieusement monolingue — mais il fallait la correction pour le voir.

/// ⚠️ Ces `fetch` DOIVENT rester au niveau module. Ne pas les rendre
/// paresseux — c'est essayé, mesuré, et ça casse.
///
/// Le symptôme qui donne envie de le faire : le module d'une route d'image
/// est évalué dans plusieurs bundles (l'edge, où le rendu a lieu, mais aussi
/// le bundle serveur Node), et côté Node
/// `new URL(..., import.meta.url)` rend un chemin `/_next/static/media/…`
/// que `fetch` ne sait pas parser. Résultat : un `unhandledRejection` par
/// (police × route) au démarrage — 6 avant ce fichier, 3 depuis, sur des
/// promesses dont personne n'attend le résultat.
///
/// Tentation : déplacer les `fetch` dans `brandFonts()` pour les confiner au
/// runtime qui sait les résoudre. Mesuré : **les trois cartes passent en
/// HTTP 500**. La forme `new URL(..., import.meta.url)` au niveau module est
/// précisément ce qui permet au bundler de TRACER l'asset et de l'émettre ;
/// sortie de là, la police n'est plus produite du tout.
///
/// Arbitrage retenu : trois rejets non capturés au démarrage, sur des
/// promesses inutilisées, contre des cartes qui rendent. Le bruit de log est
/// le moindre mal, et il est nommé ici plutôt que redécouvert.
const spaceGrotesk = fetch(
  new URL('../fonts/SpaceGrotesk-Bold.ttf', import.meta.url),
).then((res) => res.arrayBuffer());

const jetbrainsMono = fetch(
  new URL('../fonts/JetBrainsMono-Bold.ttf', import.meta.url),
).then((res) => res.arrayBuffer());

const ibmPlexArabic = fetch(
  new URL('../fonts/IBMPlexSansArabic-Bold.ttf', import.meta.url),
).then((res) => res.arrayBuffer());

/// Les polices de marque + la couverture arabe, dans l'ordre où Satori les
/// essaie. L'arabe vient en dernier : c'est un REPLI de glyphes, pas la
/// police d'affichage — le latin doit rester en Space Grotesk.
export async function brandFonts() {
  return [
    {
      name: 'Space Grotesk',
      data: await spaceGrotesk,
      weight: 700 as const,
      style: 'normal' as const,
    },
    {
      name: 'JetBrains Mono',
      data: await jetbrainsMono,
      weight: 700 as const,
      style: 'normal' as const,
    },
    {
      name: 'IBM Plex Sans Arabic',
      data: await ibmPlexArabic,
      weight: 700 as const,
      style: 'normal' as const,
    },
  ];
}
