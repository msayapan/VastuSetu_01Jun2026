'use client';

import { useMemo, useState } from 'react';
import { Search as SearchIcon, SlidersHorizontal, MapPin } from 'lucide-react';
import { Container } from '@/components/layout/Container';
import { PropertyCard } from '@/components/property/PropertyCard';
import { Button } from '@/components/ui/Button';
import { MOCK_PROPERTIES } from '@/lib/mock/properties';

const CITIES = ['All', 'Bengaluru', 'Mumbai', 'Pune', 'Gurugram'];
const TYPES = [
  { v: 'ALL', l: 'All types' },
  { v: 'APARTMENT', l: 'Apartment' },
  { v: 'VILLA', l: 'Villa' },
  { v: 'PLOT', l: 'Plot' },
];

export default function SearchPage() {
  const [q, setQ] = useState('');
  const [city, setCity] = useState('All');
  const [type, setType] = useState('ALL');
  const [reraOnly, setReraOnly] = useState(false);

  const results = useMemo(() => {
    return MOCK_PROPERTIES.filter((p) => {
      if (city !== 'All' && p.address.city !== city) return false;
      if (type !== 'ALL' && p.propertyType !== type) return false;
      if (reraOnly && p.rera?.status !== 'REGISTERED') return false;
      if (q) {
        const hay = (p.title + ' ' + p.description + ' ' + p.address.locality).toLowerCase();
        if (!hay.includes(q.toLowerCase())) return false;
      }
      return true;
    });
  }, [q, city, type, reraOnly]);

  return (
    <Container className="py-10">
      <h1 className="font-display text-3xl font-semibold">Search verified listings</h1>
      <p className="mt-1 text-ink-muted">
        Every result is RERA-checked. Use filters to narrow down.
      </p>

      {/* Search bar */}
      <div className="mt-8 rounded-2xl border border-canvas-border bg-canvas-raised p-4 shadow-soft">
        <div className="flex flex-col gap-3 lg:flex-row lg:items-center">
          <div className="relative flex-1">
            <SearchIcon className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-ink-muted" />
            <input
              type="search"
              placeholder="Try 'Indiranagar' or 'lake view'..."
              value={q}
              onChange={(e) => setQ(e.target.value)}
              className="h-11 w-full rounded-xl border border-canvas-border bg-canvas pl-10 pr-3 text-sm focus:border-brand-300 focus:outline-none"
            />
          </div>
          <div className="flex items-center gap-2">
            <SlidersHorizontal className="h-4 w-4 text-ink-muted" />
            <select
              value={city}
              onChange={(e) => setCity(e.target.value)}
              className="h-11 rounded-xl border border-canvas-border bg-canvas-raised px-3 text-sm"
            >
              {CITIES.map((c) => (
                <option key={c}>{c}</option>
              ))}
            </select>
            <select
              value={type}
              onChange={(e) => setType(e.target.value)}
              className="h-11 rounded-xl border border-canvas-border bg-canvas-raised px-3 text-sm"
            >
              {TYPES.map((t) => (
                <option key={t.v} value={t.v}>
                  {t.l}
                </option>
              ))}
            </select>
            <label className="flex h-11 cursor-pointer items-center gap-2 rounded-xl border border-canvas-border bg-canvas-raised px-3 text-sm">
              <input
                type="checkbox"
                checked={reraOnly}
                onChange={(e) => setReraOnly(e.target.checked)}
                className="h-4 w-4 rounded border-canvas-border accent-brand-500"
              />
              RERA verified
            </label>
          </div>
        </div>
      </div>

      {/* Result summary */}
      <div className="mt-8 flex items-center justify-between">
        <p className="text-sm text-ink-muted">
          <span className="font-semibold text-ink">{results.length}</span>{' '}
          {results.length === 1 ? 'property' : 'properties'} found
        </p>
        <Button variant="ghost" size="sm" leftIcon={<MapPin className="h-4 w-4" />}>
          Map view
        </Button>
      </div>

      {/* Results grid */}
      {results.length === 0 ? (
        <div className="mt-12 rounded-2xl border border-dashed border-canvas-border bg-canvas-raised p-12 text-center">
          <p className="text-ink-muted">No properties match your filters.</p>
        </div>
      ) : (
        <div className="mt-6 grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
          {results.map((p) => (
            <PropertyCard key={p.propertyId} property={p} />
          ))}
        </div>
      )}
    </Container>
  );
}
