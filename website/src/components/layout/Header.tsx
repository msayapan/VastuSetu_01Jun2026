import Link from 'next/link';
import { Container } from './Container';

const NAV = [
  { href: '/search', label: 'Search' },
  { href: '/sell', label: 'Sell' },
  { href: '/pricing', label: 'Pricing' },
  { href: '/support', label: 'Support' },
];

export function Header() {
  return (
    <header className="sticky top-0 z-30 border-b border-canvas-border bg-canvas-raised/95 backdrop-blur">
      <Container className="flex h-16 items-center justify-between">
        <Link href="/" className="flex items-center gap-2">
          <span className="text-xl font-display font-semibold">
            <span className="text-brand-500">Vastu</span>
            <span className="text-ink">Setu</span>
          </span>
        </Link>

        <nav className="hidden gap-8 md:flex">
          {NAV.map((item) => (
            <Link
              key={item.href}
              href={item.href}
              className="text-sm font-medium text-ink-soft hover:text-brand-500"
            >
              {item.label}
            </Link>
          ))}
        </nav>

        <div className="flex items-center gap-3">
          <Link
            href="/login"
            className="hidden text-sm font-medium text-ink-soft hover:text-brand-500 sm:inline"
          >
            Login
          </Link>
          <Link
            href="/register"
            className="inline-flex h-9 items-center rounded-lg bg-brand-500 px-4 text-sm font-medium text-white shadow-soft transition hover:bg-brand-600"
          >
            Get Started
          </Link>
        </div>
      </Container>
    </header>
  );
}
