# VastuSetu API Style Guide

Conventions for REST APIs across all 11 VastuSetu gateways.

## URL structure

```
https://api.vastusetu.com/<gateway>/<resource>[/<id>][/<sub-resource>]
```

- Plural resource names: `/users/{userId}/devices`, not `/user/{userId}/device`.
- Lower-case, hyphenated paths: `/risk-score`, not `/riskScore`.
- IDs are UUIDs (path params); Aurora primary keys are `BINARY(16)` for storage efficiency.

## HTTP methods

| Method | Use |
|---|---|
| GET | Read; idempotent; safe |
| POST | Create new resource OR trigger non-idempotent action |
| PUT | Replace entire resource |
| PATCH | Partial update |
| DELETE | Soft-delete (sets `deleted_at`) — actual hard-delete is a scheduled job |

## Response envelope

All responses use the `ApiResponse<T>` envelope from `vs-common`:

```json
{
  "success": true,
  "data": { /* resource */ },
  "timestamp": "2026-05-09T12:34:56Z",
  "requestId": "550e8400-e29b-41d4-a716-446655440000"
}
```

Errors:

```json
{
  "success": false,
  "error": {
    "code": "USER_NOT_FOUND",
    "message": "User not found: 123",
    "fieldErrors": null,
    "context": null
  },
  "timestamp": "2026-05-09T12:34:56Z",
  "requestId": "550e8400-e29b-41d4-a716-446655440000"
}
```

## Status codes

- **200 OK** — success with body
- **201 Created** — POST that created a resource (include `Location` header)
- **204 No Content** — success with no body (e.g., DELETE)
- **400 Bad Request** — validation failed (use `VALIDATION_FAILED` code)
- **401 Unauthorized** — auth missing/invalid
- **403 Forbidden** — auth OK but user lacks permission
- **404 Not Found** — resource doesn't exist
- **409 Conflict** — duplicate / version mismatch
- **422 Unprocessable Entity** — semantic error (request looks fine but business rules fail)
- **429 Too Many Requests** — rate-limited (include `Retry-After` header)
- **500 Internal Server Error** — unexpected; investigate logs

## Pagination

```
GET /properties?page=0&size=20&sort=price,desc
```

Response:

```json
{
  "data": {
    "content": [/* ... */],
    "page": 0,
    "size": 20,
    "totalElements": 1234,
    "totalPages": 62
  }
}
```

## Filtering

Use query parameters with explicit operators when needed:

```
GET /properties?city=Bangalore&priceMin=5000000&priceMax=15000000&bedroomsMin=3
```

Avoid query DSLs in URLs. For complex search, use `POST /properties/search` with a JSON body.

## Authentication

Every endpoint (except `/auth/login`, `/auth/register`, `/health`, `/v3/api-docs`, `/swagger-ui/**`) requires:

```
Authorization: Bearer <jwt>
```

The `JwtAuthenticationFilter` (in `vs-security`) validates the token and populates the security context. Use `@PreAuthorize("hasRole('SELLER')")` on controller methods for role-based access.

## Idempotency

For non-idempotent POSTs (create order, submit payment), accept an `Idempotency-Key` header. Cache the response in Redis for 24 hours; return the cached response on duplicate keys.

## Versioning

- Major version in URL: `/v1/users` → `/v2/users` for breaking changes.
- Phase 1 has no version prefix; we'll add `/v1` before going live.

## OpenAPI spec

Each gateway maintains a spec at `src/main/resources/api-spec/openapi.yaml`. This is the source of truth — Postman collections, client SDKs, and contract tests are all generated from it. Keep it in sync with the controllers.
