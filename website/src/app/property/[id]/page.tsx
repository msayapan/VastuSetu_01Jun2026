import { notFound } from 'next/navigation';
import Image from 'next/image';
import Link from 'next/link';
import {
  BedDouble,
  Bath,
  Maximize,
  MapPin,
  Building2,
  CalendarCheck,
  ArrowLeft,
} from 'lucide-react';
import { Container } from '@/components/layout/Container';
import { RERABadge } from '@/components/property/RERABadge';
import { StarRating } from '@/components/property/StarRating';
import { Card } from '@/components/ui/Card';
import { Badge } from '@/components/ui/Badge';
import { Button } from '@/components/ui/Button';
import { findMockProperty, MOCK_PROPERTIES } from '@/lib/mock/properties';
import { formatPrice } from '@/lib/utils/format';

export function generateStaticParams() {
  return MOCK_PROPERTIES.map((p) => ({ id: p.propertyId }));
}

export default function PropertyDetailPage({ params }: { params: { id: string } }) {
  const property = findMockProperty(params.id);
  if (!property) notFound();

  return (
    <Container className="py-8">
      <Link
        href="/search"
        className="inline-flex items-center gap-1 text-sm text-ink-muted hover:text-brand-500"
      >
        <ArrowLeft className="h-4 w-4" />
        Back to search
      </Link>

      <div className="mt-4 grid gap-2">
        <div className="flex flex-wrap items-center gap-2">
          <RERABadge rera={property.rera} />
          <Badge tone="brand">{property.propertyType}</Badge>
          <Badge tone="neutral">{property.listingPurpose}</Badge>
        </div>
        <h1 className="font-display text-3xl font-semibold leading-tight">{property.title}</h1>
        <div className="flex items-center gap-1 text-sm text-ink-muted">
          <MapPin className="h-4 w-4" />
          {property.address.line1 ? property.address.line1 + ', ' : ''}
          {property.address.locality}, {property.address.city}, {property.address.state}
        </div>
      </div>

      {/* Photos */}
      <div className="mt-6 grid gap-2 sm:grid-cols-3 sm:grid-rows-2">
        {(property.photos ?? [property.coverPhotoUrl]).slice(0, 5).map((url, i) =>
          url ? (
            <div
              key={url + i}
              className={
                i === 0
                  ? 'relative aspect-[16/10] overflow-hidden rounded-2xl sm:col-span-2 sm:row-span-2 sm:aspect-auto'
                  : 'relative aspect-square overflow-hidden rounded-2xl'
              }
            >
              <Image
                src={url}
                alt={`${property.title} photo ${i + 1}`}
                fill
                sizes="(max-width: 768px) 100vw, 50vw"
                className="object-cover"
              />
            </div>
          ) : null,
        )}
      </div>

      <div className="mt-8 grid gap-8 lg:grid-cols-3">
        {/* Main content */}
        <div className="space-y-6 lg:col-span-2">
          <Card>
            <h2 className="font-display text-xl font-semibold">Overview</h2>
            <div className="mt-4 grid grid-cols-2 gap-4 sm:grid-cols-4">
              {property.bedrooms != null && (
                <Stat icon={<BedDouble className="h-5 w-5" />} label="Bedrooms" value={String(property.bedrooms)} />
              )}
              {property.bathrooms != null && (
                <Stat icon={<Bath className="h-5 w-5" />} label="Bathrooms" value={String(property.bathrooms)} />
              )}
              {property.areaSqft != null && (
                <Stat
                  icon={<Maximize className="h-5 w-5" />}
                  label="Carpet area"
                  value={`${property.areaSqft} sqft`}
                />
              )}
              {property.builder?.verified && (
                <Stat
                  icon={<Building2 className="h-5 w-5" />}
                  label="Builder"
                  value={property.builder.name}
                />
              )}
            </div>
            <p className="mt-6 leading-relaxed text-ink-soft">{property.description}</p>
          </Card>

          {property.amenities && property.amenities.length > 0 && (
            <Card>
              <h2 className="font-display text-xl font-semibold">Amenities</h2>
              <div className="mt-4 flex flex-wrap gap-2">
                {property.amenities.map((a) => (
                  <Badge key={a} tone="neutral">
                    {a}
                  </Badge>
                ))}
              </div>
            </Card>
          )}

          {property.rera && (
            <Card>
              <h2 className="font-display text-xl font-semibold">RERA Compliance</h2>
              <dl className="mt-4 grid grid-cols-1 gap-3 sm:grid-cols-2">
                <Field label="Status" value={property.rera.status} />
                {property.rera.reraId && <Field label="RERA ID" value={property.rera.reraId} mono />}
                {property.rera.state && <Field label="State" value={property.rera.state} />}
                {property.rera.expiryDate && (
                  <Field label="Expiry" value={property.rera.expiryDate} />
                )}
                {property.rera.lastCheckedAt && (
                  <Field
                    label="Last verified"
                    value={new Date(property.rera.lastCheckedAt).toLocaleDateString('en-IN')}
                  />
                )}
                {property.rera.source && <Field label="Source" value={property.rera.source} />}
              </dl>
            </Card>
          )}

          {property.builder && (
            <Card>
              <div className="flex items-start justify-between gap-4">
                <div>
                  <h2 className="font-display text-xl font-semibold">{property.builder.name}</h2>
                  <p className="mt-1 text-sm text-ink-muted">
                    {property.builder.verified ? 'Verified builder' : 'Unverified builder'}
                  </p>
                </div>
                <StarRating value={property.builder.rating} size={18} />
              </div>
              <div className="mt-4">
                <Button variant="outline" size="sm">
                  See all listings by this builder
                </Button>
              </div>
            </Card>
          )}
        </div>

        {/* Sidebar */}
        <aside className="space-y-4 lg:sticky lg:top-24">
          <Card>
            <div className="text-sm uppercase tracking-wider text-ink-muted">
              {property.listingPurpose === 'RENT' ? 'Monthly rent' : 'Asking price'}
            </div>
            <div className="mt-1 font-display text-3xl font-semibold text-brand-700">
              {formatPrice(property.price, property.currency)}
              {property.listingPurpose === 'RENT' && (
                <span className="text-base text-ink-muted">/mo</span>
              )}
            </div>
            <div className="mt-6 space-y-2">
              <Button fullWidth size="lg">
                Contact seller
              </Button>
              <Button fullWidth size="lg" variant="outline">
                Schedule a visit
              </Button>
            </div>
            <div className="mt-6 flex items-center gap-2 rounded-xl bg-canvas-sunken p-3 text-xs text-ink-soft">
              <CalendarCheck className="h-4 w-4 text-brand-500" />
              Listed on {new Date(property.createdAt).toLocaleDateString('en-IN')}
            </div>
          </Card>
        </aside>
      </div>
    </Container>
  );
}

function Stat({ icon, label, value }: { icon: React.ReactNode; label: string; value: string }) {
  return (
    <div className="flex items-start gap-3">
      <div className="flex h-9 w-9 items-center justify-center rounded-lg bg-brand-50 text-brand-600">
        {icon}
      </div>
      <div>
        <div className="text-xs uppercase tracking-wider text-ink-muted">{label}</div>
        <div className="text-sm font-medium text-ink">{value}</div>
      </div>
    </div>
  );
}

function Field({ label, value, mono }: { label: string; value: string; mono?: boolean }) {
  return (
    <div>
      <dt className="text-xs uppercase tracking-wider text-ink-muted">{label}</dt>
      <dd className={mono ? 'mt-0.5 font-mono text-sm' : 'mt-0.5 text-sm'}>{value}</dd>
    </div>
  );
}
