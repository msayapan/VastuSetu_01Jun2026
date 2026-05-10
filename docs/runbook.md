# VastuSetu Runbook

Operational procedures for running, debugging, and recovering VastuSetu services.

## Service catalogue

| Service | Port | Schema | Repository |
|---|---|---|---|
| vs-user-gateway | 8101 | vs_user | `backend/vs-user-gateway` |
| vs-authentication-gateway | 8102 | vs_auth | `backend/vs-authentication-gateway` |
| vs-property-gateway | 8103 | vs_property | `backend/vs-property-gateway` |
| vs-navigation-gateway | 8104 | vs_navigation | `backend/vs-navigation-gateway` |
| vs-payment-gateway | 8105 | vs_payment | `backend/vs-payment-gateway` |
| vs-customer-service-gateway | 8106 | vs_customer | `backend/vs-customer-service-gateway` |
| vs-reward-gateway | 8107 | vs_reward | `backend/vs-reward-gateway` |
| vs-admin-gateway | 8108 | vs_admin | `backend/vs-admin-gateway` |
| vs-admin-reporting-gateway | 8109 | vs_reporting | `backend/vs-admin-reporting-gateway` |
| vs-advertising-gateway | 8110 | vs_advertising | `backend/vs-advertising-gateway` |
| vs-property-fetcher-job | 8111 | (writes to vs_property) | `backend/vs-property-fetcher-job` |

Management ports = service port + 1000. e.g. `vs-user-gateway` actuator on 9101.

## Common operations

### Start local stack

```bash
docker compose -f infrastructure/docker-compose.dev.yml up -d
```

### Apply database migrations

Migrations apply automatically on gateway startup via Flyway. To run manually:

```bash
cd backend
mvn -pl vs-user-gateway flyway:migrate
```

### Tail logs

```bash
docker compose -f infrastructure/docker-compose.dev.yml logs -f vs-mysql
```

### Inspect Kafka topics

Open http://localhost:8089 (Kafka UI when local stack is up).

### Reset local state

```bash
docker compose -f infrastructure/docker-compose.dev.yml down -v   # ⚠ deletes volumes
docker compose -f infrastructure/docker-compose.dev.yml up -d
```

## Production deployment (Phase 7+)

Deployments are tag-driven via GitHub Actions. Tagging `v1.2.3` on `main` triggers:

1. Build all gateway JARs.
2. Build Docker images, push to ECR with `:1.2.3` and `:latest`.
3. Update ECS task definitions, force new deployment.
4. Run smoke tests against staging.
5. (Manual) approve promotion to prod.

Mobile releases are tag-driven via `vmobile-1.2.3`:

1. Build APK (signed with Play Store keystore).
2. Build IPA (signed with App Store cert).
3. Upload both as artifacts to GitHub Releases.

## Emergency procedures

### Roll back a backend deployment

```bash
aws ecs update-service \
  --cluster vastusetu-prod \
  --service vs-payment-gateway \
  --task-definition vs-payment-gateway:<previous-revision>
```

### Revoke compromised JWT

The token blacklist is in Redis. To force-revoke a user's tokens:

```bash
redis-cli -a "$REDIS_PASSWORD" KEYS "vs:jwt:blacklist:*" | grep <user-id>
# Or invalidate by issuing new keypair (last resort — invalidates ALL tokens)
```

### Database point-in-time recovery

Aurora PITR window is 7 days (configured per environment). Restore via AWS console or:

```bash
aws rds restore-db-cluster-to-point-in-time \
  --source-db-cluster-identifier vastusetu-prod \
  --db-cluster-identifier vastusetu-prod-restored \
  --restore-to-time <ISO-8601-timestamp>
```

## On-call escalation

| Severity | Response time | Notification |
|---|---|---|
| SEV1 — service down | <15 min | PagerDuty + Slack #ops |
| SEV2 — degraded | <1 hr | Slack #ops |
| SEV3 — minor | next business day | GitHub issue |

## Reference

- Detailed gateway-specific runbooks: `backend/<gateway>/README.md`
- Architecture overview: [architecture.md](architecture.md)
- Security/PII rules: [data-classification.md](data-classification.md)
