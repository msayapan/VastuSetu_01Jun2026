import { ApiClientError, type ApiResponse } from '@/types/api';

const BASE_URL =
  process.env.NEXT_PUBLIC_API_BASE_URL ?? 'http://localhost:8080';

const AUTH_STORAGE_KEY = 'vs.auth';

interface StoredAuth {
  accessToken: string;
  userId: string;
  expiresAt: number;
}

function readStoredToken(): string | null {
  if (typeof window === 'undefined') return null;
  try {
    const raw = window.localStorage.getItem(AUTH_STORAGE_KEY);
    if (!raw) return null;
    const parsed = JSON.parse(raw) as StoredAuth;
    if (!parsed?.accessToken) return null;
    return parsed.accessToken;
  } catch {
    return null;
  }
}

function clearStoredToken(): void {
  if (typeof window === 'undefined') return;
  window.localStorage.removeItem(AUTH_STORAGE_KEY);
}

export interface RequestOptions extends Omit<RequestInit, 'body'> {
  /** JSON-serializable body. Pass `undefined` for GET/DELETE. */
  json?: unknown;
  /** Extra query params; values get URL-encoded. */
  query?: Record<string, string | number | boolean | string[] | undefined>;
  /** Skip Authorization header (e.g. for public endpoints). */
  anonymous?: boolean;
  /** Override base URL (used when targeting a non-default gateway in tests). */
  baseUrl?: string;
}

function buildUrl(path: string, opts: RequestOptions): string {
  const root = (opts.baseUrl ?? BASE_URL).replace(/\/+$/, '');
  const suffix = path.startsWith('/') ? path : `/${path}`;
  const url = new URL(`${root}${suffix}`);
  if (opts.query) {
    for (const [key, value] of Object.entries(opts.query)) {
      if (value === undefined || value === null) continue;
      if (Array.isArray(value)) {
        for (const v of value) url.searchParams.append(key, String(v));
      } else {
        url.searchParams.append(key, String(value));
      }
    }
  }
  return url.toString();
}

/**
 * Low-level fetch wrapper that:
 *  - prefixes every call with NEXT_PUBLIC_API_BASE_URL
 *  - attaches `Authorization: Bearer <token>` if available
 *  - unwraps the ApiResponse envelope
 *  - throws ApiClientError on non-2xx, redirects to /login on 401
 */
export async function apiFetch<T>(
  path: string,
  opts: RequestOptions = {},
): Promise<T> {
  const headers = new Headers(opts.headers);
  headers.set('Accept', 'application/json');
  if (opts.json !== undefined) headers.set('Content-Type', 'application/json');

  if (!opts.anonymous) {
    const token = readStoredToken();
    if (token) headers.set('Authorization', `Bearer ${token}`);
  }

  const response = await fetch(buildUrl(path, opts), {
    ...opts,
    headers,
    body: opts.json !== undefined ? JSON.stringify(opts.json) : undefined,
    credentials: 'include',
  });

  if (response.status === 204) {
    return undefined as T;
  }

  let envelope: ApiResponse<T> | null = null;
  try {
    envelope = (await response.json()) as ApiResponse<T>;
  } catch {
    // body wasn't JSON; fall through to error handling
  }

  if (!response.ok) {
    if (response.status === 401 && typeof window !== 'undefined') {
      clearStoredToken();
      // Avoid loops if already on /login
      if (!window.location.pathname.startsWith('/login')) {
        window.location.assign('/login');
      }
    }
    const code = envelope?.error?.code ?? `HTTP_${response.status}`;
    const message =
      envelope?.error?.message ?? `Request failed with status ${response.status}`;
    throw new ApiClientError({
      status: response.status,
      code,
      message,
      fieldErrors: envelope?.error?.fieldErrors ?? null,
    });
  }

  if (!envelope?.success) {
    throw new ApiClientError({
      status: response.status,
      code: envelope?.error?.code ?? 'UNKNOWN_ERROR',
      message: envelope?.error?.message ?? 'Unexpected response',
      fieldErrors: envelope?.error?.fieldErrors ?? null,
    });
  }

  return (envelope.data as T) ?? (undefined as T);
}

export const apiClient = {
  get: <T>(path: string, opts?: RequestOptions) =>
    apiFetch<T>(path, { ...opts, method: 'GET' }),
  post: <T>(path: string, json?: unknown, opts?: RequestOptions) =>
    apiFetch<T>(path, { ...opts, method: 'POST', json }),
  put: <T>(path: string, json?: unknown, opts?: RequestOptions) =>
    apiFetch<T>(path, { ...opts, method: 'PUT', json }),
  patch: <T>(path: string, json?: unknown, opts?: RequestOptions) =>
    apiFetch<T>(path, { ...opts, method: 'PATCH', json }),
  delete: <T>(path: string, opts?: RequestOptions) =>
    apiFetch<T>(path, { ...opts, method: 'DELETE' }),
};

export const AUTH_STORAGE_KEY_NAME = AUTH_STORAGE_KEY;
