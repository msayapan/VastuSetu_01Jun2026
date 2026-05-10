import type { Config } from 'tailwindcss';

const config: Config = {
  content: [
    './src/app/**/*.{ts,tsx}',
    './src/components/**/*.{ts,tsx}',
    './src/hooks/**/*.{ts,tsx}',
    './src/lib/**/*.{ts,tsx}',
  ],
  theme: {
    extend: {
      colors: {
        // VastuSetu brand palette
        brand: {
          50: '#FBF1E8',
          100: '#F6E0CB',
          200: '#EFC59A',
          300: '#E8AA69',
          400: '#DD8C3F',
          500: '#D2691E', // primary warm orange-brown
          600: '#A85217',
          700: '#7D3D11',
          800: '#52280B',
          900: '#291404',
        },
        accent: {
          50: '#FFFBE6',
          100: '#FFF4B3',
          200: '#FFEC80',
          300: '#FFE34D',
          400: '#FFDB1A',
          500: '#FFD700', // accent gold
          600: '#CCAC00',
          700: '#998100',
          800: '#665600',
          900: '#332B00',
        },
        ink: {
          DEFAULT: '#363636', // "Setu" text + body
          soft: '#525252',
          muted: '#737373',
          subtle: '#A3A3A3',
        },
        canvas: {
          DEFAULT: '#FAF7F2', // off-white linen
          raised: '#FFFFFF',
          sunken: '#F2EDE5',
          border: '#E5DED2',
        },
        success: '#15803D',
        warning: '#B45309',
        danger: '#B91C1C',
      },
      fontFamily: {
        sans: ['var(--font-inter)', 'system-ui', 'sans-serif'],
        display: ['var(--font-lora)', 'Georgia', 'serif'],
      },
      backgroundImage: {
        linen:
          "url(\"data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='80' height='80' viewBox='0 0 80 80'><rect width='80' height='80' fill='%23FAF7F2'/><path d='M0 40h80M40 0v80' stroke='%23EFE6D7' stroke-width='0.5' opacity='0.6'/></svg>\")",
      },
      boxShadow: {
        soft: '0 1px 2px rgba(15, 14, 12, 0.04), 0 4px 12px rgba(15, 14, 12, 0.06)',
        elevated:
          '0 2px 4px rgba(15, 14, 12, 0.05), 0 12px 28px rgba(15, 14, 12, 0.08)',
      },
      borderRadius: {
        xl: '0.875rem',
        '2xl': '1.125rem',
      },
    },
  },
  plugins: [],
};

export default config;
