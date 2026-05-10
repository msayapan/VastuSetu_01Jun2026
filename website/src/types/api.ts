/**
 * Mirrors the `ApiResponse<T>` envelope produced by the backend `vs-common` module.
 * See: docs/api-style-guide.md and any gateway's openapi.yaml -> components.schemas.ApiResponse.
 */
export interface ApiResponse<T> {
  success: boolean;
  data: T | null;
  error?: ApiError | null;
  timestamp: string;
  requestId?: string;
}

export interface ApiError {
  code: string;
  message: string;
  fieldErrors?: FieldError[] | null;
  context?: Record<string, unknown> | null;
}

export interface FieldError {
  field: string;
  rejectedValue?: unknown;
  message: string;
}

export interface PageEnvelope<T> {
  content: T[];
  page: number;
  size: number;
  totalElements: number;
  totalPages: number;
  facets?: Record<string, unknown>;
}

export class ApiClientError extends Error {
  public readonly status: number;
  public readonly code: string;
  public readonly fieldErrors?: FieldError[] | null;

  constructor(opts: {
    status: number;
    code: string;
    message: string;
    fieldErrors?: FieldError[] | null;
  }) {
    super(opts.message);
    this.name = 'ApiClientError';
    this.status = opts.status;
    this.code = opts.code;
    this.fieldErrors = opts.fieldErrors ?? null;
  }
}
