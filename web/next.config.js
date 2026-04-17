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
}

module.exports = nextConfig
