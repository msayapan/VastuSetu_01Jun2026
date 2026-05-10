# Data Classification & PII Handling

Per the VastuSetu Security & Safety Document and DPDP Act 2023 compliance requirements.

## Classification levels

| Level | Examples | Storage | Logging | Sharing |
|---|---|---|---|---|
| **Highly Sensitive** | Aadhaar, bank account, passport, GST | Encrypted at rest (AES-256-GCM) via `AesGcmEncryptor`. Aadhaar never stored — only verification result | Never logged (auto-redacted) | Never shared with third parties |
| **Sensitive** | Email, phone, home address, KYC docs | Plaintext (indexed for login) but marked private | Masked in logs (e.g., `j***e@example.com`, `***1234`) | Shared only with explicit user consent |
| **Personal** | User name, avatar, saved preferences | Plaintext | Logged only with request context | May appear in derived analytics (with PII redaction) |
| **Public** | Property RERA data, builder name, listing details | Plaintext | OK to log | Public — used in search results |

## Encryption helper (server-side)

Use `com.vastusetu.security.crypto.AesGcmEncryptor` from `vs-security`:

```java
@Service
public class KycService {
    private final AesGcmEncryptor encryptor;

    public void saveKyc(KycData data) {
        kycRepository.save(KycEntity.builder()
            .gstNumber(encryptor.encrypt(data.getGstNumber()))
            .panNumber(encryptor.encrypt(data.getPanNumber()))
            .build());
    }
}
```

The encryption key is loaded from the env var `VASTUSETU_DATA_ENCRYPTION_KEY` (Base64-encoded 32-byte key). In production, this is sourced from AWS Secrets Manager and rotated quarterly.

## Logging redaction

The default Logback pattern in each gateway includes PII filters. Never write raw user data into log statements:

```java
// ❌ WRONG
log.info("User registered: {}", user);

// ✓ RIGHT
log.info("User registered: userId={}", user.getId());
```

For audit logs that *must* include identifiable data, use the `audit` logger (separate appender, encrypted at rest, restricted-access bucket).

## Data retention

| Data | Retention |
|---|---|
| Login history | 90 days (DPDP audit requirement) |
| Chat conversations | 12 months from ticket closure |
| Risk scores | 24 hours (cached) + 90 days (audit) |
| Payment records | 7 years (Indian tax requirement) |
| Property listings | Indefinite (until delisted by seller) |
| User account (after deletion request) | 30 days soft-delete, then hard-delete |

## DPDP Act compliance

- **Consent:** every user must accept the privacy notice on signup. Tracked in `VSUsersTbl.consent_version`.
- **Right to access:** `GET /users/{userId}/export` returns all data we hold about a user.
- **Right to deletion:** `DELETE /users/{userId}` triggers soft-delete + 30-day grace period before hard-delete.
- **Data Protection Officer:** dpo@vastusetu.com (TBD during business setup).
