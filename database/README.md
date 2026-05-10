# VastuSetu Database

## Engine

**Production:** AWS Aurora MySQL 8.0 (cluster, multi-AZ in staging/prod, single-AZ in dev)
**Local development:** MySQL 8.0 via `infrastructure/docker-compose.dev.yml`

## Schema layout

11 schemas, one per gateway. Cross-schema foreign keys are **not** allowed — gateways own their data and communicate via APIs or Kafka events.

| Schema | Owner gateway | Tables |
|---|---|---|
| `vs_user` | vs-user-gateway | 7 |
| `vs_auth` | vs-authentication-gateway | 5 |
| `vs_property` | vs-property-gateway + vs-property-fetcher-job | 8 |
| `vs_navigation` | vs-navigation-gateway | 3 |
| `vs_payment` | vs-payment-gateway | 4 |
| `vs_customer` | vs-customer-service-gateway | 4 |
| `vs_reward` | vs-reward-gateway | 4 |
| `vs_admin` | vs-admin-gateway | 4 |
| `vs_reporting` | vs-admin-reporting-gateway | 3 |
| `vs_advertising` | vs-advertising-gateway | 4 |
| `vs_shared` | (cross-cutting reference data) | 2 |

**Total: 67 tables** across all schemas (matches Database Tables Catalogue v1.0).

## Audit columns

Every table has these columns (added by `BaseEntity` in JPA):

```sql
created_at  DATETIME(6)  NOT NULL,
updated_at  DATETIME(6)  NOT NULL,
created_by  VARCHAR(64)  NULL,
updated_by  VARCHAR(64)  NULL,
version     BIGINT       NOT NULL DEFAULT 0,
```

Soft-deleted entities also have:

```sql
deleted_at  DATETIME(6)  NULL,
```

## File layout

```
database/
├── README.md                          # This file
├── apply-migrations.sh                # Helper script for local dev
├── ddl/
│   ├── 00-schemas.sql                 # CREATE DATABASE for all 11 schemas
│   ├── vs_user/                       # One folder per gateway
│   │   ├── V1__init.sql               # Initial schema for this gateway
│   │   ├── 01_users.sql               # Per-table DDL (also bundled into V1__init.sql)
│   │   └── ...
│   ├── vs_auth/
│   ├── vs_property/
│   └── ...
├── seed/
│   ├── rera_states.sql                # 28 Indian states + RERA portal mappings
│   ├── star_categories.sql            # 5 star dimensions for VSStarCategoriesTbl
│   └── faq.sql                        # Default FAQ entries
└── reference/
    └── india_tier1_cities.csv         # Reference data (not loaded into DB by default)
```

## Migration strategy

Each gateway runs Flyway against its own schema on startup (`spring.flyway.schemas=vs_<gateway>`). The DDL in `database/ddl/<schema>/V1__init.sql` is the canonical first migration; it's also placed at `backend/<gateway>/src/main/resources/db/migration/V1__init.sql` so each gateway is self-contained.

Subsequent migrations follow Flyway naming: `V<n>__<description>.sql`.

## Apply locally

```bash
# Bring up MySQL via docker-compose (auto-runs ddl/00-schemas.sql via /docker-entrypoint-initdb.d)
docker compose -f ../infrastructure/docker-compose.dev.yml up -d mysql

# Then start any gateway — Flyway will apply migrations on first run
cd ../backend
mvn -pl vs-user-gateway spring-boot:run
```

To re-run migrations from scratch:

```bash
docker compose -f ../infrastructure/docker-compose.dev.yml down -v   # ⚠ deletes all data
docker compose -f ../infrastructure/docker-compose.dev.yml up -d mysql
```

## Production migrations

Migrations run as part of the gateway's container startup. For risky schema changes (drop column, change type), use a two-phase approach:

1. **Phase A** — additive migration (add column, dual-write).
2. **Phase B** — flip read path, deploy.
3. **Phase C** — destructive migration (drop old column).

Never run destructive migrations and code changes in the same release.

## Encryption

Highly-sensitive columns (`gst_number`, `pan_number`, `bank_account`, `aadhaar_*` if ever stored) are encrypted at the application layer via `AesGcmEncryptor`. The DB stores Base64 ciphertext. Aurora's storage-layer encryption provides defense-in-depth but is **not** sufficient on its own.

## Index strategy

Indexes are defined per-table in the DDL files. Common patterns:

- Foreign keys are always indexed.
- Soft-delete column (`deleted_at`) is indexed where queried.
- Search columns (email, phone, RERA number) have unique indexes.
- Composite indexes for common WHERE+ORDER BY patterns (see individual table DDL).

## Reference

- DDL source of truth: [Database Tables Catalogue](../DESIGN_DOC_SUMMARY.md#3-database-schema-summary)
- Encryption policy: [docs/data-classification.md](../docs/data-classification.md)
