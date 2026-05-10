import Image from 'next/image';
import Link from 'next/link';
import { BedDouble, Bath, Maximize, MapPin } from 'lucide-react';
import { RERABadge } from './RERABadge';
import { StarRating } from './StarRating';
import { formatPriceCompact } from '@/lib/utils/format';
import type { Property } from '@/types/property';

export function PropertyCard({ property }: { property: Property }) {
  return (
    <Link
      href={`/property/${property.propertyId}`}
      className="group block overflow-hidden rounded-2xl border border-canvas-border bg-canvas-raised shadow-soft transition hover:-translate-y-0.5 hover:shadow-elevated"
    >
      <div className="relative aspect-[4/3] w-full bg-canvas-sunken">
        {property.coverPhotoUrl && (
          <Image
            src={property.coverPhotoUrl}
            alt={property.title}
            fill
            sizes="(max-width: 768px) 100vw, 33vw"
            className="object-cover transition group-hover:scale-105"
          />
        )}
        <div className="absolute left-3 top-3">
          <RERABadge rera={property.rera} />
        </div>
      </div>
      <div className="p-4">
        <div className="flex items-start justify-between gap-2">
          <h3 className="line-clamp-2 text-base font-medium text-ink">{property.title}</h3>
        </div>
        <div className="mt-1 flex items-center gap-1 text-xs text-ink-muted">
          <MapPin className="h-3 w-3" />
          <span className="truncate">
            {property.address.locality}, {property.address.city}
          </span>
        </div>
        <div className="mt-3 flex items-baseline gap-2">
          <span className="text-lg font-semibold text-brand-700">
            {formatPriceCompact(property.price, property.currency)}
          </span>
          {property.listingPurpose === 'RENT' && (
            <span className="text-xs text-ink-muted">/month</span>
          )}
        </div>
        <div className="mt-3 flex items-center gap-4 text-xs text-ink-soft">
          {property.bedrooms != null && property.bedrooms > 0 && (
            <span className="inline-flex items-center gap-1">
              <BedDouble className="h-3.5 w-3.5" />
              {property.bedrooms} BHK
            </span>
          )}
          {property.bathrooms && (
            <span className="inline-flex items-center gap-1">
              <Bath className="h-3.5 w-3.5" />
              {property.bathrooms}
            </span>
          )}
          {property.areaSqft && (
            <span className="inline-flex items-center gap-1">
              <Maximize className="h-3.5 w-3.5" />
              {property.areaSqft} sqft
            </span>
          )}
        </div>
        {property.builder?.rating != null && (
          <div className="mt-3 flex items-center justify-between border-t border-canvas-border pt-3">
            <span className="truncate text-xs text-ink-muted">{property.builder.name}</span>
            <StarRating value={property.builder.rating} size={12} />
          </div>
        )}
      </div>
    </Link>
  );
}
