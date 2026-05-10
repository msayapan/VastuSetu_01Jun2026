/**
 * Property types. Mirrors backend/vs-property-gateway openapi.yaml schemas.
 */

export type PropertyType =
  | 'APARTMENT'
  | 'VILLA'
  | 'INDEPENDENT_HOUSE'
  | 'PLOT'
  | 'COMMERCIAL_OFFICE'
  | 'COMMERCIAL_SHOP'
  | 'AGRICULTURAL_LAND'
  | 'WAREHOUSE';

export type ListingPurpose = 'SALE' | 'RENT' | 'LEASE';

export type PropertyStatus =
  | 'DRAFT'
  | 'ACTIVE'
  | 'UNDER_CONTRACT'
  | 'SOLD'
  | 'DELISTED'
  | 'FLAGGED';

export type ReraStatusCode =
  | 'REGISTERED'
  | 'PENDING'
  | 'NOT_REGISTERED'
  | 'EXPIRED'
  | 'NON_COMPLIANT'
  | 'UNKNOWN';

export interface Address {
  line1?: string;
  line2?: string;
  locality?: string;
  city: string;
  state: string;
  country: string;
  pincode: string;
  latitude?: number;
  longitude?: number;
}

export interface BuilderRef {
  builderId: string;
  name: string;
  rating?: number;
  verified?: boolean;
}

export interface ReraStatus {
  propertyId: string;
  reraId?: string;
  state?: string;
  status: ReraStatusCode;
  registrationDate?: string;
  expiryDate?: string;
  complianceNotes?: string;
  lastCheckedAt: string;
  source?: 'SUREPASS' | 'MANUAL' | 'IGR' | 'PORTAL_SCRAPE';
}

export interface PropertyDocument {
  documentId: string;
  type: 'PHOTO' | 'FLOOR_PLAN' | 'BROCHURE' | 'LEGAL_DOCUMENT' | 'VIDEO' | 'TOUR_3D';
  title?: string;
  url: string;
  contentType?: string;
  sizeBytes?: number;
  uploadedAt?: string;
}

export interface Property {
  propertyId: string;
  title: string;
  description?: string;
  propertyType: PropertyType;
  listingPurpose: ListingPurpose;
  price: number;
  currency?: string;
  bedrooms: number;
  bathrooms?: number;
  areaSqft?: number;
  amenities?: string[];
  address: Address;
  builder?: BuilderRef;
  rera?: ReraStatus;
  ownerUserId?: string;
  status: PropertyStatus;
  createdAt: string;
  updatedAt?: string;
  // Convenience fields populated by the search/grid views (not part of backend schema yet).
  coverPhotoUrl?: string;
  photos?: string[];
}

export interface PropertySearchParams {
  q?: string;
  city?: string;
  state?: string;
  priceMin?: number;
  priceMax?: number;
  bedroomsMin?: number;
  bedroomsMax?: number;
  propertyType?: PropertyType;
  reraVerified?: boolean;
  page?: number;
  size?: number;
  sort?: string[];
}
