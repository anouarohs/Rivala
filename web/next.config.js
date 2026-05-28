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
  i18n: {
    locales: ['fr', 'ar', 'en'],
    defaultLocale: 'fr',
  },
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
