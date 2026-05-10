import Link from 'next/link';
import { ShieldCheck, Search, Sparkles, ArrowRight } from 'lucide-react';
import { Container } from '@/components/layout/Container';
import { PropertyCard } from '@/components/property/PropertyCard';
import { MOCK_PROPERTIES } from '@/lib/mock/properties';

export default function HomePage() {
  const featured = MOCK_PROPERTIES.slice(0, 3);

  return (
    <>
      {/* Hero */}
      <section className="bg-canvas-raised">
        <Container className="grid gap-12 py-16 md:grid-cols-2 md:items-center md:py-24">
          <div>
            <span className="inline-flex items-center gap-2 rounded-full bg-brand-50 px-3 py-1 text-xs font-medium text-brand-700">
              <Sparkles className="h-3 w-3" />
              RERA-verified properties across India
            </span>
            <h1 className="mt-5 font-display text-4xl font-semibold leading-tight text-ink md:text-5xl">
              Find your dream home, with confidence.
            </h1>
            <p className="mt-4 text-lg text-ink-soft">
              India&apos;s most trusted PropTech platform. Government-verified listings,
              KYC-authenticated sellers, and a 5-star trust model for builders — all in one place.
            </p>
            <div className="mt-8 flex flex-wrap items-center gap-3">
              <Link
                href="/search"
                className="inline-flex h-12 items-center gap-2 rounded-xl bg-brand-500 px-6 font-medium text-white shadow-soft transition hover:bg-brand-600"
              >
                <Search className="h-4 w-4" />
                Search verified listings
              </Link>
              <Link
                href="/sell"
                className="inline-flex h-12 items-center gap-2 rounded-xl border border-brand-300 bg-canvas-raised px-6 font-medium text-brand-700 transition hover:bg-brand-50"
              >
                List a property
              </Link>
            </div>
            <div className="mt-10 grid grid-cols-3 gap-6 border-t border-canvas-border pt-6">
              <Stat label="Listings" value="12K+" />
              <Stat label="Cities" value="120+" />
              <Stat label="Verified builders" value="800+" />
            </div>
          </div>
          <div className="relative">
            <div className="aspect-[4/3] rounded-3xl bg-gradient-to-br from-brand-100 to-accent-200 p-6 shadow-elevated">
              <div className="flex h-full flex-col justify-end gap-4 rounded-2xl bg-canvas-raised/80 p-6 backdrop-blur">
                <div className="flex items-center gap-2 text-xs font-medium uppercase tracking-wider text-brand-700">
                  <ShieldCheck className="h-4 w-4" />
                  RERA verified
                </div>
                <div>
                  <div className="font-display text-2xl font-semibold">3 BHK in Indiranagar</div>
                  <div className="mt-1 text-sm text-ink-muted">Bengaluru · Prestige Mistral</div>
                </div>
                <div className="text-2xl font-semibold text-brand-700">₹2.15 Cr</div>
              </div>
            </div>
          </div>
        </Container>
      </section>

      {/* Trust pillars */}
      <section>
        <Container className="grid gap-8 py-16 md:grid-cols-3">
          <Pillar
            title="Verified Properties"
            description="Every listing is checked against RERA & IGR records via SurePass.io and government APIs."
            icon={<ShieldCheck className="h-6 w-6 text-brand-500" />}
          />
          <Pillar
            title="Authenticated Parties"
            description="KYC verification of buyers, sellers, agents, and builders — through Aadhaar and Digilocker."
            icon={<Search className="h-6 w-6 text-brand-500" />}
          />
          <Pillar
            title="Fraud Protection"
            description="AI-powered 5-component risk scoring on every transaction. We block before you regret."
            icon={<Sparkles className="h-6 w-6 text-brand-500" />}
          />
        </Container>
      </section>

      {/* Featured listings */}
      <section className="bg-canvas-raised">
        <Container className="py-16">
          <div className="flex items-end justify-between">
            <div>
              <h2 className="font-display text-3xl font-semibold">Featured listings</h2>
              <p className="mt-1 text-ink-muted">
                Hand-picked, RERA-verified properties from trusted builders.
              </p>
            </div>
            <Link
              href="/search"
              className="hidden items-center gap-1 text-sm font-medium text-brand-700 hover:text-brand-500 sm:inline-flex"
            >
              See all
              <ArrowRight className="h-4 w-4" />
            </Link>
          </div>
          <div className="mt-8 grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
            {featured.map((p) => (
              <PropertyCard key={p.propertyId} property={p} />
            ))}
          </div>
        </Container>
      </section>

      {/* CTA */}
      <section>
        <Container className="my-16 rounded-3xl bg-gradient-to-r from-brand-500 to-brand-600 p-10 text-canvas md:p-16">
          <h2 className="font-display text-3xl font-semibold text-white md:text-4xl">
            Ready to make a confident move?
          </h2>
          <p className="mt-3 max-w-2xl text-brand-50">
            Join 250,000+ Indians who trust VastuSetu to find verified homes and connect with
            authenticated builders.
          </p>
          <div className="mt-8 flex flex-wrap gap-3">
            <Link
              href="/register"
              className="inline-flex h-12 items-center rounded-xl bg-white px-6 font-medium text-brand-700 shadow-soft hover:bg-brand-50"
            >
              Create an account
            </Link>
            <Link
              href="/pricing"
              className="inline-flex h-12 items-center rounded-xl border border-white/30 px-6 font-medium text-white hover:bg-white/10"
            >
              See pricing
            </Link>
          </div>
        </Container>
      </section>
    </>
  );
}

function Stat({ label, value }: { label: string; value: string }) {
  return (
    <div>
      <div className="font-display text-2xl font-semibold text-ink">{value}</div>
      <div className="text-xs uppercase tracking-wider text-ink-muted">{label}</div>
    </div>
  );
}

function Pillar({
  title,
  description,
  icon,
}: {
  title: string;
  description: string;
  icon: React.ReactNode;
}) {
  return (
    <div className="rounded-2xl border border-canvas-border bg-canvas-raised p-6 shadow-soft">
      <div className="flex h-12 w-12 items-center justify-center rounded-xl bg-brand-50">
        {icon}
      </div>
      <h3 className="mt-4 font-display text-lg font-semibold">{title}</h3>
      <p className="mt-2 text-sm text-ink-soft">{description}</p>
    </div>
  );
}
