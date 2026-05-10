# vs-user-gateway

**Purpose:** User profiles, subscriptions, KYC, devices

**Service port:** 8101  (management port: 9101)
**Database schema:** `vs_user`
**Java package:** `com.vastusetu.user`

## Status

- [x] Phase 1 — skeleton (Spring Boot app, basic config, Dockerfile)
- [ ] Phase 3 — full implementation (controllers, entities, services) ← reference implementation

## Run locally

```bash
# From repo root, ensure local stack is up
docker compose -f infrastructure/docker-compose.dev.yml up -d

# Build the gateway
cd backend
mvn -pl vs-user-gateway -am install -DskipTests

# Run
mvn -pl vs-user-gateway spring-boot:run

# Health check
curl http://localhost:9101/actuator/health
```

## OpenAPI

Once the app is running, the OpenAPI UI is at:
- http://localhost:8101/swagger-ui.html
- Spec at http://localhost:8101/v3/api-docs

The static spec lives at `src/main/resources/api-spec/openapi.yaml` and is the source of truth for Postman collection generation.

## Database

Flyway migrations are in `src/main/resources/db/migration/`. The schema (`vs_user`) is created automatically by the local docker-compose stack.

## Tests

```bash
mvn -pl vs-user-gateway -am verify
```

Integration tests use Testcontainers (MySQL 8). Docker must be running.
