# VastuSetu — Implementation Plan

**Date:** 2026-05-09
**Status:** Awaiting user approval before scaffolding begins
**Source of truth:** [DESIGN_DOC_SUMMARY.md](DESIGN_DOC_SUMMARY.md) (consolidated from 20 design docs)

---

## 1. Decisions locked in

| Decision | Choice | Rationale |
|---|---|---|
| Backend language/framework | **Java 17 + Spring Boot 3.2.x** | User choice; matches design docs |
| Database | **AWS Aurora MySQL 8.0** | User choice; design docs already assume MySQL semantics |
| Search index | **Elasticsearch 8.x (AWS OpenSearch)** | Required for property full-text + faceted search per design |
| Cache / token blacklist | **Redis (AWS ElastiCache)** | JWT blacklist + session cache; design references it |
| Event streaming | **Kafka (AWS MSK)** | Design docs specify Kafka topics for inter-gateway events |
| Object storage | **AWS S3** | KYC docs, property photos, exports |
| Website | **Next.js 14 (App Router) + TypeScript + Tailwind** | User choice; Next.js gives SSR/ISR for SEO (critical per SEO doc) |
| Mobile | **Flutter 3.x (Dart)** ← *recommended; awaiting user confirm* | Single codebase for iOS+Android; mature Razorpay/Maps/biometric plugins |
| Backend hosting | **AWS ECS Fargate** | Per design doc; matches ECR push target |
| Container registry | **AWS ECR** | User choice |
| Mobile artifact host | **GitHub Releases** | User choice (APK + IPA per release tag) |
| CI/CD | **GitHub Actions** | User choice |
| Repo layout | **Pseudo-monorepo at `VastuSetu_01Jun2026/`**, split later via `git filter-repo` | User choice (Option B) |
| Auth | **JWT RS256** (15 min access token, 7 day refresh, Redis blacklist) | Per security doc |
| API style | **REST + JSON**, OpenAPI 3.1 contracts per gateway | Industry standard; integrates cleanly with Postman generation |

**One pending confirmation:** Mobile = Flutter? Confirm or override before I scaffold mobile/.

---

## 2. Repository layout (pseudo-monorepo)

```
VastuSetu_01Jun2026/
├── README.md                                 # Top-level overview + dev quickstart
├── IMPLEMENTATION_PLAN.md                    # This file
├── DESIGN_DOC_SUMMARY.md                     # Already exists
├── CHANGELOG.md
├── .gitignore                                # Polyglot (Java, Node, Dart, Python)
├── .editorconfig
├── .github/
│   ├── workflows/
│   │   ├── ci-backend.yml                    # Maven build/test on PR (matrix per gateway)
│   │   ├── ci-website.yml                    # Next.js lint/build/test
│   │   ├── ci-mobile.yml                     # Flutter analyze/test
│   │   ├── release-backend.yml               # Build → push to ECR (one job per gateway)
│   │   ├── release-mobile.yml                # Build APK + IPA → GitHub Releases on tag
│   │   ├── release-website.yml               # Build → push image to ECR
│   │   └── codeql.yml                        # Security scanning
│   └── CODEOWNERS
│
├── infrastructure/
│   ├── terraform/                            # IaC: ECR, ECS, Aurora, S3, Redis, MSK, OpenSearch
│   │   ├── modules/
│   │   ├── envs/dev/, envs/staging/, envs/prod/
│   │   └── README.md
│   ├── docker/
│   │   └── Dockerfile.spring-boot-base       # Shared base image for all gateways
│   └── docker-compose.dev.yml                # Local dev: MySQL, Redis, Kafka, OpenSearch, MinIO
│
├── database/
│   ├── ddl/
│   │   ├── 00-schemas.sql                    # 11 schemas (one per gateway)
│   │   ├── 01-vs_user/                       # Per-gateway DDL split into table files
│   │   ├── 02-vs_auth/
│   │   ├── 03-vs_property/
│   │   └── ... (one folder per gateway, 67 tables total)
│   ├── migrations/                           # Flyway scripts (versioned)
│   ├── seed/
│   │   ├── rera_states.sql                   # From India_Tier1_Cities_Statewise_with_RERA.xlsx
│   │   └── star_categories.sql               # 5 star dimensions for VSStarCategoriesTbl
│   └── README.md                             # Connection strings, migration commands
│
├── backend/
│   ├── pom.xml                               # Maven parent reactor for all gateways
│   ├── shared-libs/
│   │   ├── vs-common/                        # DTOs, error codes, BaseEntity, audit fields
│   │   ├── vs-security/                      # JWT issuer/validator, RS256 key loader, encryption
│   │   └── vs-events/                        # Kafka event schemas (Avro/JSON)
│   ├── vs-user-gateway/                      # ↓ Each gateway is identical structure ↓
│   │   ├── pom.xml
│   │   ├── Dockerfile
│   │   ├── src/main/java/com/vastusetu/user/
│   │   │   ├── VsUserGatewayApplication.java
│   │   │   ├── config/                       # SecurityConfig, JpaConfig, KafkaConfig
│   │   │   ├── controller/                   # REST endpoints (@RestController)
│   │   │   ├── service/                      # Business logic
│   │   │   ├── repository/                   # Spring Data JPA repositories
│   │   │   ├── entity/                       # JPA @Entity classes (one per table)
│   │   │   ├── dto/                          # Request/response DTOs
│   │   │   ├── client/                       # APISetu, FCM clients (Feign)
│   │   │   └── exception/
│   │   ├── src/main/resources/
│   │   │   ├── application.yml               # Profiles: local, dev, staging, prod
│   │   │   ├── api-spec/openapi.yaml         # OpenAPI 3.1 contract
│   │   │   └── db/migration/                 # Flyway migrations specific to this gateway
│   │   ├── src/test/java/...                 # JUnit 5 + Testcontainers
│   │   └── README.md
│   ├── vs-authentication-gateway/            # 5-component risk scoring
│   ├── vs-property-gateway/                  # Property + RERA + IGR + ES indexing
│   ├── vs-navigation-gateway/                # Google Maps proximity
│   ├── vs-payment-gateway/                   # Razorpay + reconciliation
│   ├── vs-customer-service-gateway/          # Chatbot + tickets
│   ├── vs-reward-gateway/                    # 5-star trust model
│   ├── vs-admin-gateway/                     # Live monitoring + overrides
│   ├── vs-admin-reporting-gateway/           # Analytics + exports
│   ├── vs-advertising-gateway/               # Sponsored listings
│   └── vs-property-fetcher-job/              # Spring Batch / @Scheduled job
│
├── website/                                  # Next.js 14 App Router
│   ├── package.json
│   ├── next.config.mjs
│   ├── tsconfig.json
│   ├── tailwind.config.ts
│   ├── Dockerfile
│   ├── public/
│   │   ├── logo.png                          # From provided image set
│   │   └── icons/
│   ├── src/
│   │   ├── app/                              # App router pages
│   │   │   ├── (marketing)/page.tsx          # Landing
│   │   │   ├── search/page.tsx
│   │   │   ├── property/[id]/page.tsx
│   │   │   ├── login/, register/, dashboard/, sell/, support/, ...
│   │   │   └── api/                          # BFF routes
│   │   ├── components/
│   │   ├── lib/
│   │   ├── hooks/
│   │   └── styles/
│   └── README.md
│
├── mobile/                                   # Flutter
│   ├── pubspec.yaml
│   ├── analysis_options.yaml
│   ├── android/                              # Generated by `flutter create`
│   ├── ios/
│   ├── lib/
│   │   ├── main.dart
│   │   ├── app/
│   │   │   ├── router.dart                   # go_router config
│   │   │   └── theme.dart                    # VastuSetu palette
│   │   ├── features/
│   │   │   ├── auth/
│   │   │   ├── home/
│   │   │   ├── search/
│   │   │   ├── property/
│   │   │   ├── profile/
│   │   │   ├── seller/
│   │   │   ├── support/
│   │   │   └── payment/
│   │   ├── core/
│   │   │   ├── api/                          # Dio HTTP client + auth interceptor
│   │   │   ├── storage/                      # secure_storage wrapper
│   │   │   └── models/
│   │   └── shared/
│   ├── assets/
│   │   ├── icons/                            # Generated from provided launcher icon at all densities
│   │   └── images/
│   └── README.md
│
├── postman/
│   ├── environments/
│   │   ├── local.postman_environment.json
│   │   ├── dev.postman_environment.json
│   │   └── prod.postman_environment.json
│   ├── collections/
│   │   ├── vs-user-gateway.postman_collection.json       # ← auto-generated from openapi.yaml
│   │   ├── vs-authentication-gateway.postman_collection.json
│   │   └── ... (one per gateway, 11 total)
│   ├── scripts/
│   │   └── generate-collections.sh           # openapi-to-postmanv2 CLI
│   └── README.md
│
└── docs/
    ├── architecture.md                       # Diagram + component interactions
    ├── runbook.md                            # Deployment + ops procedures
    ├── api-style-guide.md
    ├── coding-standards.md
    └── data-classification.md                # PII handling rules
```

---

## 3. Phased delivery

I'll deliver in **8 phases**, with a checkpoint after each. You review the diff and approve before I start the next.

### Phase 0 — Plan approval (this document)
**Output:** This file. **Your action:** approve or amend.

### Phase 1 — Repo skeleton + tooling
- Top-level files: README, .gitignore, .editorconfig, CHANGELOG
- `infrastructure/` placeholders (Terraform module stubs, docker-compose for local dev)
- Maven parent POM + shared library skeletons (`vs-common`, `vs-security`, `vs-events`)
- Empty gateway folders with README each
- `.github/workflows/` skeleton (lint/test only at first; release pipelines come in Phase 7)
- Local git init, **no push yet**

**Estimated artifacts:** ~50 files. **Verification:** `mvn validate` passes on parent.

### Phase 2 — Database (DDL + seed)
- 11 schemas, 67 tables in normalized DDL across `database/ddl/<gateway>/<table>.sql`
- Flyway migration scripts (V1__init.sql per gateway)
- Foreign keys, indexes, audit columns (`created_at`, `updated_at`, `created_by`, `version`)
- Seed scripts: India RERA states, star categories, default subscription tiers
- `database/README.md` with `mysql` / `flyway` commands

**Estimated artifacts:** ~80 files. **Verification:** schemas apply cleanly to a local MySQL 8.

### Phase 3 — Backend gateways (skeleton + 1 reference impl)
- All 11 gateways + 1 job scaffolded with: `Application` class, `application.yml`, basic `SecurityConfig`, health endpoint, Dockerfile, OpenAPI 3.1 stub
- **One reference gateway fully implemented** (`vs-user-gateway`) with: all 10 endpoints, JPA entities, repositories, services, Testcontainers integration tests
- Other gateways: controllers + DTOs + repositories generated from OpenAPI specs, but service methods return stubs (`throw new NotImplementedException()`)

**Estimated artifacts:** ~400 files. **Verification:** `mvn -pl vs-user-gateway verify` passes; `docker build` works for all gateways.

> **Reality check:** Fully implementing 11 gateways = months of work. What I can produce is **production-quality scaffolding** + one reference implementation. The remaining 10 gateways will compile, build Docker images, and have correct API contracts, but their business logic is stubbed for you/your team to fill in.

### Phase 4 — Website (Next.js)
- All 14 pages from design doc as routes
- 5 fully-implemented (Home, Search, Property Detail, Login, Register); rest are layout shells with placeholder content
- API client layer with TanStack Query + auth interceptor
- VastuSetu theme (per provided color scheme + logo)
- Dockerfile + standalone Next output for ECR

**Estimated artifacts:** ~100 files. **Verification:** `npm run build` succeeds; `npm run dev` shows working pages.

### Phase 5 — Mobile (Flutter)
- All 21 screens scaffolded
- 6 fully-implemented (Splash, Welcome, Login, OTP, Home Feed, Property Detail); rest are stub screens with TODOs
- App theme matching website + provided icon assets generated at all densities (using `flutter_launcher_icons`)
- Native plugin wiring: `dio`, `go_router`, `flutter_secure_storage`, `geolocator`, `image_picker`, `local_auth`, `firebase_messaging`, `razorpay_flutter`, `google_maps_flutter`
- iOS Info.plist + Android Manifest with required permissions

**Estimated artifacts:** ~60 files. **Verification:** `flutter analyze` clean; `flutter build apk --debug` succeeds.

### Phase 6 — Postman
- One collection per gateway, **auto-generated from each gateway's `openapi.yaml`** using `openapi-to-postmanv2`
- Three environments (local, dev, prod) with `{{baseUrl}}`, `{{authToken}}` variables
- Pre-request script auto-fetches JWT via login endpoint
- `scripts/generate-collections.sh` to regenerate when OpenAPI specs change

**Estimated artifacts:** ~15 files. **Verification:** Newman runs the collections in CI as smoke tests.

### Phase 7 — CI/CD pipelines
- **`ci-*.yml`**: PR validation (build, test, lint) for backend / website / mobile
- **`release-backend.yml`**: on tag push, build each gateway → tag image → push to ECR. Uses OIDC for AWS auth (no long-lived secrets)
- **`release-mobile.yml`**: on tag push, build APK (signed) + IPA (signed) → upload to GitHub Releases. Requires you to add signing secrets to GitHub
- **`release-website.yml`**: on tag, build Next.js Docker image → ECR
- **`codeql.yml`**: weekly security scans
- README sections explaining required GitHub secrets (AWS role ARN, Razorpay keys, Android signing keystore, iOS signing cert/profile)

**Estimated artifacts:** ~10 files. **Verification:** Workflows pass syntax check (`actionlint`); manual trigger from Actions tab succeeds for at least one gateway after you provide AWS credentials.

### Phase 8 — Initial commits + push
- Commit history organized by phase (~8 logical commits, not one giant blob)
- I prompt you for the new GitHub PAT only at this step
- Push to `https://github.com/maheshakale-rgb/VastuSetu_01Jun2026.git`
- Open a tracking issue summarizing what's stubbed vs implemented

---

## 4. What's IN scope vs OUT of scope

### IN scope (I will deliver)
- Complete repo skeleton with correct structure, tooling, and CI
- All DDL for all 67 tables
- All 11 gateways scaffolded + 1 reference fully implemented
- Website with 5 working pages + 9 layout shells
- Flutter app with 6 working screens + 15 stubs
- Postman collections auto-generated from OpenAPI
- GitHub Actions pipelines for ECR + Releases
- Local dev environment via docker-compose
- Terraform module stubs (placeholders for AWS resources)

### OUT of scope (your team picks up)
- Full business logic for 10 of 11 gateways (you'd need many weeks)
- Production Terraform (just stubs — real infra-as-code needs AWS account decisions)
- Razorpay live keys, RERA/SurePass keys, Google Maps keys, FCM/APNS configs (you provide via secrets)
- App Store / Play Store metadata, screenshots, listing copy
- DPDP Act compliance review (legal-level work)
- Patent filings (legal-level work)
- Production data — only seed/reference data
- Penetration testing
- Performance tuning / load testing

### What I won't pretend to do
- I won't generate 11 fully-functional production gateways. That's a multi-month team engagement, not a single Claude Code session. Anyone who tells you otherwise is either lying or producing slop you'll throw away.
- I won't claim untested code works. I'll run `mvn verify`, `npm run build`, `flutter analyze` and **report what passes and what doesn't**.

---

## 5. Risk register

| Risk | Mitigation |
|---|---|
| Stubbed gateway logic gets pushed to "production" by mistake | All stubbed methods throw `NotImplementedException` with clear message; CI does not deploy without explicit tag |
| AWS credentials leaked in workflows | Use OIDC federation (no long-lived keys in secrets); Terraform state in S3 + DynamoDB lock |
| Razorpay/APISetu keys leaked | All sensitive config via env vars; never committed; `.env.example` files only |
| Database schema drift between Flyway and JPA entities | CI step: `mvn flyway:validate` against entity-derived schema |
| Flutter build breaks per-platform | Separate iOS and Android jobs in CI; matrix build |
| OpenAPI ↔ Postman drift | `scripts/generate-collections.sh` runs in CI on every PR; commits regenerated collections |
| Patent IP leak via public repo | Repo will be private (confirm with you); design docs not committed |

---

## 6. Open items I need from you

Before Phase 1 begins:

1. **Mobile framework: Flutter — confirm or override (RN)?** [defaulting to Flutter]
2. **Repo visibility: private?** [defaulting to private — patent material referenced]
3. **Do I commit `DESIGN_DOC_SUMMARY.md` and this `IMPLEMENTATION_PLAN.md`?** [defaulting to yes — useful for collaborators, but says nothing the design docs don't]
4. **Should I commit the *original* design `.docx` files?** [defaulting to **no** — they're proprietary; keep in `/Users/maheshakale/Documents/VastuSetu/VastuSetuDesignDocs/`]
5. **Branch strategy:** trunk-based (`main` only) or GitFlow (`main` + `develop`)? [defaulting to **trunk-based** — simpler for early-stage]
6. **Java group ID for Maven artifacts:** `com.vastusetu` OK? [defaulting to yes]
7. **Confirm Phase 0 → ready to proceed to Phase 1?**

---

## 7. Estimated total artifacts

| Phase | Files | Lines (approx) |
|---|---|---|
| 1 — Skeleton | 50 | 1,500 |
| 2 — Database | 80 | 4,000 |
| 3 — Backend | 400 | 25,000 |
| 4 — Website | 100 | 6,000 |
| 5 — Mobile | 60 | 4,000 |
| 6 — Postman | 15 | 800 (mostly JSON) |
| 7 — CI/CD | 10 | 600 |
| **Total** | **~715** | **~42,000** |

This is realistic scaffolding output for a single intense session. Your team then fills in the stubbed business logic over the following weeks/months.

---

**Awaiting your green light on Phase 0. Once approved, I'll proceed to Phase 1 (skeleton).**
