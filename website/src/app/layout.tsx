import type { Metadata } from 'next';
import { Inter, Lora } from 'next/font/google';
import { Header } from '@/components/layout/Header';
import { Footer } from '@/components/layout/Footer';
import './globals.css';

const inter = Inter({
  subsets: ['latin'],
  variable: '--font-inter',
  display: 'swap',
});

const lora = Lora({
  subsets: ['latin'],
  variable: '--font-lora',
  display: 'swap',
});

export const metadata: Metadata = {
  metadataBase: new URL('https://vastusetu.com'),
  title: {
    default: 'VastuSetu — Verified Properties for Confident Home Buyers',
    template: '%s | VastuSetu',
  },
  description:
    'India\'s trusted PropTech platform. Government-verified RERA listings, KYC-authenticated sellers, and a 5-star trust model for builders.',
  keywords: ['RERA', 'verified property', 'India real estate', 'home buying', 'PropTech'],
  openGraph: {
    type: 'website',
    locale: 'en_IN',
    url: 'https://vastusetu.com',
    siteName: 'VastuSetu',
    title: 'VastuSetu — Find Your Dream Home with Confidence',
    description:
      'Government-verified properties, KYC-authenticated parties, and AI-powered fraud detection.',
  },
  robots: { index: true, follow: true },
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en" className={`${inter.variable} ${lora.variable}`}>
      <body className="flex min-h-screen flex-col">
        <Header />
        <main className="flex-1">{children}</main>
        <Footer />
      </body>
    </html>
  );
}
