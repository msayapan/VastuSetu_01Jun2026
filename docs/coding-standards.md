# VastuSetu Coding Standards

## Java / Spring Boot

- **Java version:** 17 (LTS). Use language features through 17 (records, sealed types, pattern matching).
- **Code style:** Google Java Format (AOSP variant). Enforced via Spotless in CI.
- **Package layout:** `com.vastusetu.<gateway>.{controller,service,repository,entity,dto,client,exception,config}`
- **No field injection.** Constructor injection only (use Lombok `@RequiredArgsConstructor`).
- **DTOs are records** when immutable. Entities are classes (Hibernate needs proxies).
- **Validation:** use `@Valid` + `jakarta.validation` annotations on DTOs. Service-level rules go in service classes, not controllers.
- **Exceptions:** throw `BusinessException` with stable error codes. The `GlobalExceptionHandler` translates to HTTP responses.
- **Auditing:** every entity extends `BaseEntity` from `vs-common`.
- **Logging:** SLF4J only. Never log PII (email, phone, Aadhaar). Use placeholder `{}`, not string concatenation.
- **Tests:** JUnit 5. Integration tests use Testcontainers (real MySQL/Redis), not embedded H2.

## TypeScript / Next.js

- **TypeScript strict mode** on. No `any` without a `// eslint-disable-next-line` and a comment explaining why.
- **Components:** PascalCase. Hooks: `use*` prefix. Files match the export name.
- **State:** TanStack Query for server state, Zustand for client state. No `useEffect` for data fetching.
- **Styling:** Tailwind CSS. No inline `style={{}}` except for dynamic values.
- **Routes:** App Router (`app/`). Server Components by default; mark with `'use client'` only when needed.

## Dart / Flutter

- **Dart format:** standard `dart format`. Enforced in CI.
- **Lints:** `package:flutter_lints` + project-specific rules in `analysis_options.yaml`.
- **State management:** Riverpod 2.x.
- **Routing:** `go_router`.
- **API client:** `dio` with auth interceptor.
- **Secure storage:** `flutter_secure_storage` for tokens, never `SharedPreferences`.

## Git

- **Branch naming:** `<type>/<short-description>` — types: `feat`, `fix`, `chore`, `docs`, `refactor`, `test`.
- **Commits:** Conventional Commits format. Subject under 72 chars. Body explains *why*, not what.
- **PR requirements:** CI green, ≥1 reviewer approval, no merge conflicts. Squash on merge.
- **Tags:** Semver (`vMAJOR.MINOR.PATCH`). Pre-release: `v1.0.0-rc.1`.

## Documentation

- Every gateway has a `README.md` with: purpose, port, schema, run instructions.
- API contracts live in OpenAPI specs, not standalone Markdown.
- Architectural decisions go in `docs/adr/` (Architecture Decision Records). Don't refactor without an ADR for non-trivial changes.

## What we don't do

- No `// TODO` comments without an issue link.
- No commented-out code. Delete it; git remembers.
- No "fix later" exception swallowing.
- No `e.printStackTrace()`. Use the logger.
- No fields that aren't used. The compiler will warn — fix it, don't suppress.
