/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  images: {
    domains: [
      'localhost',
      // Add Supabase storage domain here
    ],
    formats: ['image/avif', 'image/webp'],
  },
  // S120 — le bloc `i18n` a été RETIRÉ.
  //
  // C'était la configuration i18n du **Pages Router**, posée sur une app
  // App Router : elle n'a jamais rien fait — le site restait `lang="fr"` en
  // dur avec 56 chaînes françaises dans le JSX. Un interrupteur déclaré qui
  // n'allume rien, exactement comme les feature flags sans lecteur client.
  //
  // Pire : dès qu'on met en place la VRAIE i18n (segment `/[lang]`), ce
  // bloc entre en conflit — Next tente de préfixer les routes lui-même et
  // le pré-rendu échoue avec « The provided export path '/install' doesn't
  // match the '/[lang]/install' page ». L'i18n App Router se fait par
  // segment d'URL + middleware, pas par config.
  experimental: {
    optimizePackageImports: ['lucide-react'],
  },
  // v18.2.11 INC#2 — Universal Links / App Links manifests served with
  // proper Content-Type. Apple requires apple-app-site-association as
  // application/json with no file extension. Android assetlinks.json is
  // standard JSON. Both cached 1h to avoid hammer on every cold app
  // install handshake. Cf. web/public/.well-known/README.md.
  async headers() {
    return [
      {
        source: '/.well-known/apple-app-site-association',
        headers: [
          { key: 'Content-Type', value: 'application/json' },
          { key: 'Cache-Control', value: 'public, max-age=3600' },
        ],
      },
      {
        source: '/.well-known/assetlinks.json',
        headers: [
          { key: 'Content-Type', value: 'application/json' },
          { key: 'Cache-Control', value: 'public, max-age=3600' },
        ],
      },
    ];
  },
}

module.exports = nextConfig
