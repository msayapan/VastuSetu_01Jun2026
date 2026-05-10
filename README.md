# VastuSetu

India's trusted real estate platform — government-verified listings (RERA/IGR), KYC-authenticated parties, AI-powered fraud detection, and a 5-star trust model for builders.

> **Repo status:** Pseudo-monorepo containing all VastuSetu components. Will be split into separate repos per gateway/component before production via `git filter-repo`.

## Components

| Component | Path | Tech | Status |
|---|---|---|---|
| Backend gateways (×11) | `backend/vs-*-gateway/` | Spring Boot 3.2 / Java 17 | Scaffolded; `vs-user-gateway` is reference impl |
| Background job | `backend/vs-property-fetcher-job/` | Spring Boot + Spring Batch | Scaffolded |
| Database DDL | `database/` | Aurora MySQL 8.0 + Flyway | All 67 tables defined |
| Website | `website/` | Next.js 14 + TypeScript + Tailwind | 5 working pages, 9 shells |
| Mobile app | `mobile/` | Flutter 3.x (iOS + Android) | 6 working screens, 15 stubs |
| Postman collections | `postman/` | Auto-generated from OpenAPI | One per gateway |
| Infrastructure | `infrastructure/` | Terraform + Docker Compose | Terraform stubs, working local compose |
| CI/CD | `.github/workflows/` | GitHub Actions | Build/test pipelines + ECR push + Releases |

## Architecture (high-level)

```
                  ┌─────────────────────┐
   Web (Next.js)──┤                     │
                  │   API Gateway (JWT) │
   Mobile (Flutter)─┤                   │
                  └─────┬─────┬─────────┘
                        │     │
   ┌────────────────────┴─────┴────────────────────┐
   │  11 Spring Boot microservices (ECS Fargate)   │
   │  User · Auth · Property · Navigation ·        │
   │  Payment · Customer · Reward · Admin ·        │
   │  Reporting · Advertising · PropertyFetcherJob │
   └───────┬─────────┬──────────┬─────────┬────────┘
           │         │          │         │
        Aurora    Redis      Kafka    OpenSearch
        MySQL    (cache)    (events)   (search)
                              │
                ┌─────────────┴────────────────┐
                │  External: RERA/IGR (SurePass), APISetu,
                │  Google Maps, Razorpay, OpenAI │
                └──────────────────────────────┘
```

See [DESIGN_DOC_SUMMARY.md](DESIGN_DOC_SUMMARY.md) for complete platform spec, [IMPLEMENTATION_PLAN.md](IMPLEMENTATION_PLAN.md) for delivery phases, and [docs/architecture.md](docs/architecture.md) for detailed architecture.

## Prerequisites

- **Java 17** (Temurin recommended)
- **Maven 3.9+**
- **Node.js 20 LTS** + **pnpm** or npm
- **Flutter 3.19+**
- **Docker Desktop** (for local stack)
- **AWS CLI v2** (for ECR push, when deploying)

## Quick start (local dev)

```bash
# 1. Bring up local infrastructure (MySQL, Redis, Kafka, OpenSearch, MinIO)
cd infrastructure
docker compose -f docker-compose.dev.yml up -d

# 2. Apply database migrations
cd ../database
./apply-migrations.sh local

# 3. Build all backend services
cd ../backend
mvn clean install -DskipTests

# 4. Run the reference gateway locally
mvn -pl vs-user-gateway spring-boot:run

# 5. Run the website
cd ../website
pnpm install && pnpm dev
# → http://localhost:3000

# 6. Run the mobile app
cd ../mobile
flutter pub get
flutter run
```

## Project conventions

- **Maven group ID:** `com.vastusetu`
- **Java package root:** `com.vastusetu.<gateway>`
- **DB schemas:** one per gateway (`vs_user`, `vs_auth`, `vs_property`, ...)
- **Branch strategy:** trunk-based. Feature branches → PR → `main`. Releases via tags.
- **Commit format:** Conventional Commits (`feat:`, `fix:`, `docs:`, `chore:`)
- **Code style:** see [docs/coding-standards.md](docs/coding-standards.md)

## Security & compliance

- All PII encrypted at rest (AES-256). See [docs/data-classification.md](docs/data-classification.md).
- DPDP Act 2023 compliance: consent, audit trail, deletion-on-request.
- JWT RS256 (15min access, 7day refresh) with Redis blacklist.
- Patent-pending IP — see legal team before any open-source contribution.

## License

Proprietary. © VastuSetu PropTech Pvt Ltd. All rights reserved.
