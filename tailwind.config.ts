import type { Config } from 'tailwindcss'
const config: Config = {
  content: ['./src/**/*.{js,ts,jsx,tsx,mdx}'],
  theme: {
    extend: {
      fontFamily: {
        sans: ['Geist', 'Inter', 'sans-serif'],
        serif: ['Fraunces', 'Georgia', 'serif'],
        mono: ['Geist Mono', 'monospace'],
      },
      colors: {
        bg: '#0f0f1a',
        card: '#16162a',
        amber: { DEFAULT: '#d4a256', light: '#e8b96a', dark: '#c8882a' },
        teal: { DEFAULT: '#4ecdc4' },
        voyage: {
          900: '#0f0f1a',
          800: '#13131f',
          700: '#16162a',
          600: '#1a1a30',
          500: '#262640',
          border: 'rgba(255,255,255,0.07)',
          muted: '#5a5f6e',
          fg: '#f0ede8',
        },
      },
      animation: {
        'float': 'float 6s ease-in-out infinite',
        'pulse-slow': 'pulse 3s ease-in-out infinite',
        'shimmer': 'shimmer 1.8s linear infinite',
      },
      keyframes: {
        float: {
          '0%,100%': { transform: 'translateY(0)' },
          '50%': { transform: 'translateY(-8px)' },
        },
        shimmer: {
          '0%': { backgroundPosition: '200% 0' },
          '100%': { backgroundPosition: '-200% 0' },
        },
      },
    },
  },
  plugins: [],
}
export default config
