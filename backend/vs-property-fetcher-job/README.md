# vs-property-fetcher-job

**Purpose:** Web scraping, RERA polling, enrichment

**Service port:** 8111  (management port: 9111)
**Database schema:** `vs_fetcher`
**Java package:** `com.vastusetu.fetcher`

## Status

- [x] Phase 1 — skeleton (Spring Boot app, basic config, Dockerfile)
- [ ] Phase 3 — full implementation (controllers, entities, services)

## Run locally

```bash
# From repo root, ensure local stack is up
docker compose -f infrastructure/docker-compose.dev.yml up -d

# Build the gateway
cd backend
mvn -pl vs-property-fetcher-job -am install -DskipTests

# Run
mvn -pl vs-property-fetcher-job spring-boot:run

# Health check
curl http://localhost:9111/actuator/health
```

## OpenAPI

Once the app is running, the OpenAPI UI is at:
- http://localhost:8111/swagger-ui.html
- Spec at http://localhost:8111/v3/api-docs

The static spec lives at `src/main/resources/api-spec/openapi.yaml` and is the source of truth for Postman collection generation.

## Database

Flyway migrations are in `src/main/resources/db/migration/`. The schema (`vs_fetcher`) is created automatically by the local docker-compose stack.

## Tests

```bash
mvn -pl vs-property-fetcher-job -am verify
```

Integration tests use Testcontainers (MySQL 8). Docker must be running.
