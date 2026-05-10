# vs-admin-reporting-gateway

**Purpose:** Analytics, dashboards, exports

**Service port:** 8109  (management port: 9109)
**Database schema:** `vs_reporting`
**Java package:** `com.vastusetu.reporting`

## Status

- [x] Phase 1 — skeleton (Spring Boot app, basic config, Dockerfile)
- [ ] Phase 3 — full implementation (controllers, entities, services)

## Run locally

```bash
# From repo root, ensure local stack is up
docker compose -f infrastructure/docker-compose.dev.yml up -d

# Build the gateway
cd backend
mvn -pl vs-admin-reporting-gateway -am install -DskipTests

# Run
mvn -pl vs-admin-reporting-gateway spring-boot:run

# Health check
curl http://localhost:9109/actuator/health
```

## OpenAPI

Once the app is running, the OpenAPI UI is at:
- http://localhost:8109/swagger-ui.html
- Spec at http://localhost:8109/v3/api-docs

The static spec lives at `src/main/resources/api-spec/openapi.yaml` and is the source of truth for Postman collection generation.

## Database

Flyway migrations are in `src/main/resources/db/migration/`. The schema (`vs_reporting`) is created automatically by the local docker-compose stack.

## Tests

```bash
mvn -pl vs-admin-reporting-gateway -am verify
```

Integration tests use Testcontainers (MySQL 8). Docker must be running.
