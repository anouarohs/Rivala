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
      colors: {
        background: 'hsl(199 54% 5.3%)',
        'surface-1': 'hsl(199 54% 5.3%)',
        'surface-2': 'hsl(213 56% 6.2%)',
        'surface-3': 'hsl(213 45% 9%)',
        'surface-hover': 'hsl(213 35% 12%)',
        foreground: 'hsl(210 20% 92%)',
        'muted-foreground': 'hsl(214 13% 62%)',
        'secondary-foreground': 'hsl(210 20% 85%)',
        primary: 'hsl(166 84% 49%)',
        accent: 'hsl(191 100% 55%)',
        'neon-purple': 'hsl(270 80% 65%)',
        profit: 'hsl(145 80% 48%)',
        loss: 'hsl(0 72% 51%)',
        warning: 'hsl(38 92% 50%)',
        destructive: 'hsl(0 72% 51%)',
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
