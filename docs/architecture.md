# VastuSetu Architecture

## High-level system diagram

```
┌────────────────┐       ┌────────────────┐
│  Web (Next.js) │       │ Mobile (Flutter)│
└───────┬────────┘       └────────┬────────┘
        │                         │
        └────────────┬────────────┘
                     │  HTTPS
                     ▼
          ┌──────────────────────┐
          │  AWS API Gateway     │  (TLS termination, WAF, rate limit)
          │  + Application LB    │
          └──────────┬───────────┘
                     │
        ┌────────────┴─────────────┐
        │                          │
        ▼                          ▼
┌───────────────────────────────────────────────────────────┐
│            ECS Fargate cluster (private subnets)           │
│                                                            │
│  vs-user-gateway · vs-authentication-gateway              │
│  vs-property-gateway · vs-navigation-gateway              │
│  vs-payment-gateway · vs-customer-service-gateway         │
│  vs-reward-gateway · vs-admin-gateway                     │
│  vs-admin-reporting-gateway · vs-advertising-gateway      │
│  vs-property-fetcher-job (Spring Batch)                   │
└───────┬───────┬─────────┬──────────┬─────────┬────────────┘
        │       │         │          │         │
        ▼       ▼         ▼          ▼         ▼
   ┌────────┐ ┌─────┐ ┌────────┐ ┌──────────┐ ┌──────┐
   │ Aurora │ │Redis│ │  Kafka │ │OpenSearch│ │  S3  │
   │ MySQL  │ │     │ │ (MSK)  │ │          │ │      │
   └────────┘ └─────┘ └────────┘ └──────────┘ └──────┘
                                                     │
        ┌────────────────────────────────────────────┴──┐
        │  External services (egress via NAT)           │
        │  RERA / SurePass.io · IGR · APISetu · Razorpay │
        │  Google Maps · OpenAI · FCM · APNS             │
        └───────────────────────────────────────────────┘
```

## Key design decisions

### Microservice per domain
Each gateway owns its own database schema and publishes events to its own Kafka topic. No cross-schema joins — gateways communicate via REST (synchronous) or Kafka (asynchronous events).

### JWT-based authentication
- `vs-authentication-gateway` is the only issuer (holds RSA private key).
- All other gateways validate via the public key.
- 15-minute access tokens, 7-day refresh tokens, Redis blacklist on logout.

### Eventual consistency via Kafka
For cross-gateway updates that don't require synchronous response (e.g., user banned → property listings updated), events flow through Kafka topics. Each consumer is idempotent.

### PII at rest
All highly-sensitive fields (Aadhaar, GST, KYC document refs) encrypted via AES-256-GCM at the application layer using `vs-security`'s `AesGcmEncryptor`. Aurora's encryption-at-rest provides defense-in-depth.

### Read scaling
Property search uses OpenSearch (full-text + faceted). Aurora is the source of truth; OpenSearch is a derived index updated via Kafka events from `vs-property-gateway`.

## Inter-service contracts

REST APIs are documented in OpenAPI 3.1 specs at `backend/<gateway>/src/main/resources/api-spec/openapi.yaml`. These specs are the contract — Postman collections and any client SDKs should be regenerated from them.

Kafka event schemas live in `backend/shared-libs/vs-events/`.

## What's NOT in this diagram (yet)

- API Gateway service mesh (Istio? plain ALB?) — TBD with DevOps
- Multi-region / DR strategy — single-region (ap-south-1) for now
- CDN for property photos — should add CloudFront in Phase 7
- Observability stack (CloudWatch + DataDog?) — TBD
