'use client';

import { useQuery, keepPreviousData } from '@tanstack/react-query';

import { propertiesApi } from '@/lib/api/properties';
import { MOCK_PROPERTIES, findMockProperty } from '@/lib/mock/properties';
import type { PageEnvelope } from '@/types/api';
import type { Property, PropertySearchParams } from '@/types/property';

const USE_MOCKS = !process.env.NEXT_PUBLIC_API_BASE_URL ||
  process.env.NEXT_PUBLIC_API_BASE_URL === '' ||
  process.env.NEXT_PUBLIC_API_BASE_URL.includes('localhost');

function applyMockFilters(params: PropertySearchParams): Property[] {
  const term = params.q?.toLowerCase().trim();
  return MOCK_PROPERTIES.filter((p) => {
    if (params.city && p.address.city.toLowerCase() !== params.city.toLowerCase()) {
      return false;
    }
    if (params.propertyType && p.propertyType !== params.propertyType) return false;
    if (params.priceMin != null && p.price < params.priceMin) return false;
    if (params.priceMax != null && p.price > params.priceMax) return false;
    if (params.bedroomsMin != null && p.bedrooms < params.bedroomsMin) return false;
    if (params.bedroomsMax != null && p.bedrooms > params.bedroomsMax) return false;
    if (params.reraVerified && p.rera?.status !== 'REGISTERED') return false;
    if (term) {
      const haystack = `${p.title} ${p.description ?? ''} ${p.address.city} ${p.address.locality ?? ''}`.toLowerCase();
      if (!haystack.includes(term)) return false;
    }
    return true;
  });
}

export function usePropertySearch(params: PropertySearchParams) {
  return useQuery<PageEnvelope<Property>>({
    queryKey: ['properties', 'search', params],
    queryFn: async () => {
      if (USE_MOCKS) {
        // MOCK — replace with real API call when backend ready.
        const filtered = applyMockFilters(params);
        const size = params.size ?? 20;
        const page = params.page ?? 0;
        return {
          content: filtered.slice(page * size, page * size + size),
          page,
          size,
          totalElements: filtered.length,
          totalPages: Math.max(1, Math.ceil(filtered.length / size)),
        };
      }
      return propertiesApi.search(params);
    },
    placeholderData: keepPreviousData,
    staleTime: 60_000,
  });
}

export function useProperty(propertyId: string | undefined) {
  return useQuery<Property | null>({
    queryKey: ['properties', propertyId],
    enabled: !!propertyId,
    queryFn: async () => {
      if (!propertyId) return null;
      if (USE_MOCKS) {
        // MOCK — replace with real API call when backend ready.
        return findMockProperty(propertyId) ?? null;
      }
      return propertiesApi.getById(propertyId);
    },
    staleTime: 60_000,
  });
}
