# JWT Keys — DEV ONLY

These RSA-4096 keys are bundled in the repo for local development convenience.

## ⚠ Do NOT use in production

Production keys live in **AWS Secrets Manager** (rotated quarterly) and are
loaded via env vars at container startup:

- `JWT_PUBLIC_KEY_LOCATION=file:/run/secrets/jwt-public.pem` (all gateways)
- `JWT_PRIVATE_KEY_LOCATION=file:/run/secrets/jwt-private.pem` (auth gateway only)

Production secrets are mounted into ECS task definitions via `secrets:` (not env vars).

## Files

- `jwt-public.pem` — public key for JWT validation (deployed to every gateway)
- `jwt-private.pem` — private key for JWT issuance (deployed ONLY to vs-authentication-gateway)

## To regenerate

```bash
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:4096 -out jwt-private.pem
openssl rsa -pubout -in jwt-private.pem -out jwt-public.pem
```
