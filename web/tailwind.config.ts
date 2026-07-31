import type { Config } from 'tailwindcss'

const config: Config = {
  darkMode: ['class'],
  content: [
    './src/pages/**/*.{js,ts,jsx,tsx,mdx}',
    './src/components/**/*.{js,ts,jsx,tsx,mdx}',
    './src/app/**/*.{js,ts,jsx,tsx,mdx}',
  ],
  theme: {
    extend: {
      // S120 — LES VALEURS EXACTES DE `app/lib/core/theme/app_colors.dart`.
      //
      // Elles étaient toutes en HSL approximé : `hsl(199 54% 5.3%)` rend
      // #061015, pas l'ancre #050E12 de la marque. Trois unités par canal,
      // invisibles seules — mais l'app et le web ne partaient PAS du même
      // point, et chaque surface translucide posée dessus amplifiait l'écart.
      // Une ancre qui dérive de deux valeurs, ce sont deux produits.
      //
      // `loss` était le plus faux : #E53E3E (rouge Tailwind) au lieu du
      // #E0455B rose-rouge de la marque, et `warning` #F59E0B au lieu de
      // #F5A524. Sur une app où le rouge veut dire « perdu », ça compte.
      //
      // Il n'y a PAS de génération automatique entre les deux stacks : ces
      // valeurs sont recopiées à la main. Si `app_colors.dart` change, cette
      // table change — c'est un miroir, pas une source.
      colors: {
        background: '#050E12',
        'surface-1': '#0A141D',
        'surface-2': '#0C1620',
        'surface-3': '#12242B',
        'surface-hover': '#131F2C',
        border: '#1A2A37',
        foreground: '#E6EAEE',
        'muted-foreground': '#8B95A1',
        'secondary-foreground': '#D4DAE1',
        primary: '#14E7B8',
        accent: '#1FD5FF',
        'neon-purple': '#A46EF0',
        profit: '#18C866',
        loss: '#E0455B',
        warning: '#F5A524',
        destructive: '#E0455B',
        // L'or = la valeur (COLORS.md). Il manquait complètement côté web
        // alors que c'est la couleur des gains, des coins et des récompenses.
        gold: '#F5C518',
        'gold-hi': '#FFE269',
      },
      fontFamily: {
        // next/font self-hosts under HASHED family names exposed as CSS
        // variables in layout.tsx — referencing 'Space Grotesk' by name
        // resolved to a never-loaded family (the whole site silently fell
        // back to system sans). Always go through the variables.
        // S100 — Archivo variable leads display (italics + width axes =
        // the 2026 sports grammar); Space Grotesk demoted to fallback.
        display: [
          'var(--font-archivo)',
          'var(--font-space-grotesk)',
          'sans-serif',
        ],
        body: ['var(--font-inter)', 'Inter', 'sans-serif'],
        mono: ['var(--font-jetbrains-mono)', 'JetBrains Mono', 'monospace'],
        arabic: ['IBM Plex Sans Arabic', 'sans-serif'],
      },
      fontSize: {
        'display-hero': '48px',
        h1: '32px',
        h2: '24px',
        h3: '20px',
        'body-large': '17px',
        body: '15px',
        caption: '13px',
        micro: '11px',
        score: '28px',
        odds: '15px',
      },
      borderRadius: {
        md: '8px',
        lg: '12px',
        xl: '16px',
        '2xl': '24px',
      },
      backdropBlur: {
        glass: '2rem',
        'glass-subtle': '1rem',
      },
      animation: {
        'float': 'float 6s ease-in-out infinite',
        'glow': 'glow 4s ease-in-out infinite',
        'slide-up': 'slide-up 0.5s ease-out',
      },
      keyframes: {
        float: {
          '0%, 100%': { transform: 'translateY(0px)' },
          '50%': { transform: 'translateY(-10px)' },
        },
        glow: {
          '0%, 100%': { opacity: '0.4' },
          '50%': { opacity: '1' },
        },
        'slide-up': {
          '0%': { transform: 'translateY(20px)', opacity: '0' },
          '100%': { transform: 'translateY(0)', opacity: '1' },
        },
      },
    },
  },
  plugins: [
    require('@tailwindcss/typography'),
  ],
}

export default config
