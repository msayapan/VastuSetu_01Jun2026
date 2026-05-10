import Link from 'next/link';
import { Container } from './Container';

export function Footer() {
  return (
    <footer className="mt-16 border-t border-canvas-border bg-canvas-raised">
      <Container className="grid grid-cols-2 gap-8 py-12 md:grid-cols-4">
        <div>
          <h3 className="font-display text-lg font-semibold">
            <span className="text-brand-500">Vastu</span>
            <span className="text-ink">Setu</span>
          </h3>
          <p className="mt-3 text-sm text-ink-muted">
            Verified properties. KYC-authenticated parties. Trust by design.
          </p>
        </div>
        <FooterColumn
          title="Product"
          links={[
            { href: '/search', label: 'Search Properties' },
            { href: '/sell', label: 'List a Property' },
            { href: '/pricing', label: 'Pricing' },
          ]}
        />
        <FooterColumn
          title="Company"
          links={[
            { href: '/about', label: 'About' },
            { href: '/support', label: 'Support' },
            { href: 'mailto:hello@vastusetu.com', label: 'Contact' },
          ]}
        />
        <FooterColumn
          title="Legal"
          links={[
            { href: '/legal/privacy', label: 'Privacy Policy' },
            { href: '/legal/terms', label: 'Terms of Service' },
            { href: '/legal/rera', label: 'RERA Compliance' },
          ]}
        />
      </Container>
      <div className="border-t border-canvas-border">
        <Container className="flex flex-col items-center justify-between gap-2 py-4 text-xs text-ink-muted sm:flex-row">
          <span>© {new Date().getFullYear()} VastuSetu PropTech Pvt Ltd. All rights reserved.</span>
          <span>Made in India</span>
        </Container>
      </div>
    </footer>
  );
}

function FooterColumn({
  title,
  links,
}: {
  title: string;
  links: { href: string; label: string }[];
}) {
  return (
    <div>
      <h4 className="text-xs font-semibold uppercase tracking-wider text-ink-muted">{title}</h4>
      <ul className="mt-3 space-y-2">
        {links.map((l) => (
          <li key={l.href}>
            <Link href={l.href} className="text-sm text-ink-soft hover:text-brand-500">
              {l.label}
            </Link>
          </li>
        ))}
      </ul>
    </div>
  );
}
