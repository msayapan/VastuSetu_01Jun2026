import { apiClient } from './client';
import type { PageEnvelope } from '@/types/api';
import type {
  Property,
  PropertyDocument,
  PropertySearchParams,
  ReraStatus,
} from '@/types/property';

const PROP_PREFIX = '/properties';

function searchParamsToQuery(
  params: PropertySearchParams,
): Record<string, string | number | boolean | string[] | undefined> {
  return {
    q: params.q,
    city: params.city,
    state: params.state,
    priceMin: params.priceMin,
    priceMax: params.priceMax,
    bedroomsMin: params.bedroomsMin,
    bedroomsMax: params.bedroomsMax,
    propertyType: params.propertyType,
    reraVerified: params.reraVerified,
    page: params.page,
    size: params.size,
    sort: params.sort,
  };
}

export const propertiesApi = {
  /** GET /properties/search */
  search: (params: PropertySearchParams = {}) =>
    apiClient.get<PageEnvelope<Property>>(`${PROP_PREFIX}/search`, {
      anonymous: true,
      query: searchParamsToQuery(params),
    }),

  /** GET /properties/{propertyId} */
  getById: (propertyId: string) =>
    apiClient.get<Property>(`${PROP_PREFIX}/${propertyId}`, { anonymous: true }),

  /** GET /properties/{propertyId}/rera */
  getReraStatus: (propertyId: string) =>
    apiClient.get<ReraStatus>(`${PROP_PREFIX}/${propertyId}/rera`, {
      anonymous: true,
    }),

  /** GET /properties/{propertyId}/document */
  getDocuments: (propertyId: string) =>
    apiClient.get<PropertyDocument[]>(`${PROP_PREFIX}/${propertyId}/document`, {
      anonymous: true,
    }),

  /** GET /properties/nearby */
  searchNearby: (latitude: number, longitude: number, radiusKm = 5) =>
    apiClient.get<PageEnvelope<Property>>(`${PROP_PREFIX}/nearby`, {
      anonymous: true,
      query: { latitude, longitude, radiusKm },
    }),
};
