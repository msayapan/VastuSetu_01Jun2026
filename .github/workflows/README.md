# GitHub Actions Workflows

## CI workflows (run on every PR / push to main)

| File | Trigger | Purpose |
|---|---|---|
| `ci-backend.yml` | Changes under `backend/` | Build + test all 11 gateways via Maven matrix; Docker build smoke test |
| `ci-website.yml` | Changes under `website/` | TypeScript check, ESLint, Jest, Next.js build |
| `ci-mobile.yml` | Changes under `mobile/` | `dart format`, `flutter analyze`, `flutter test`, debug APK + iOS build |
| `codeql.yml` | Push, PR, weekly cron | Security analysis for Java/Kotlin and TypeScript |

## Release workflows (tag-driven)

| File | Tag pattern | Output |
|---|---|---|
| `release-backend.yml` | `v1.2.3` | 11 Docker images → AWS ECR (`vastusetu/<gateway>:1.2.3`) |
| `release-website.yml` | `vweb-1.2.3` | Next.js Docker image → ECR (`vastusetu/website:1.2.3`) |
| `release-mobile.yml` | `vmobile-1.2.3` | Signed APK + AAB + IPA → GitHub Releases |

## Required GitHub repository secrets

Configure these under **Settings → Secrets and variables → Actions**:

### AWS (for ECR push via OIDC)
- `AWS_ACCOUNT_ID` — 12-digit AWS account number
- `AWS_GHA_ROLE_ARN` — IAM role ARN that GitHub Actions assumes via OIDC (see Terraform `modules/iam` for the role definition)

### Website
- `WEBSITE_API_BASE_URL` — Public API base URL injected at build time (e.g. `https://api.vastusetu.com`)

### Android signing
- `ANDROID_KEYSTORE_BASE64` — Base64-encoded `release.keystore`
- `ANDROID_KEYSTORE_PASSWORD`
- `ANDROID_KEY_PASSWORD`
- `ANDROID_KEY_ALIAS`

### iOS signing
- `APPLE_DISTRIBUTION_CERT_BASE64` — Base64-encoded `.p12` distribution cert
- `APPLE_CERT_PASSWORD` — Password for the `.p12`
- `APPLE_PROVISIONING_PROFILE_BASE64` — Base64-encoded `.mobileprovision`
- `APPLE_KEYCHAIN_PASSWORD` — Any strong password for ephemeral keychain (created per build)

## Setting up AWS OIDC (one-time)

GitHub Actions assumes an IAM role via OIDC instead of long-lived AWS keys. Required setup:

1. Create OIDC provider for `https://token.actions.githubusercontent.com` with audience `sts.amazonaws.com`.
2. Create IAM role `vastusetu-gha-release` with trust policy:
   ```json
   {
     "Version": "2012-10-17",
     "Statement": [{
       "Effect": "Allow",
       "Principal": { "Federated": "arn:aws:iam::<ACCOUNT_ID>:oidc-provider/token.actions.githubusercontent.com" },
       "Action": "sts:AssumeRoleWithWebIdentity",
       "Condition": {
         "StringEquals": {
           "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
         },
         "StringLike": {
           "token.actions.githubusercontent.com:sub": "repo:maheshakale-rgb/VastuSetu_01Jun2026:ref:refs/tags/v*"
         }
       }
     }]
   }
   ```
3. Attach policy: `AmazonEC2ContainerRegistryPowerUser` (scoped to your ECR repos).

## Setting up Android signing (one-time)

```bash
# Generate keystore
keytool -genkey -v -keystore release.keystore \
    -alias vastusetu -keyalg RSA -keysize 2048 -validity 10000

# Encode for GitHub secret
base64 < release.keystore | pbcopy   # macOS — paste into ANDROID_KEYSTORE_BASE64

# Store the keystore password, key password, and alias in 1Password / vault
```

## Setting up iOS signing (one-time)

1. Apple Developer Portal → create Distribution Certificate, export `.p12` with password.
2. Create App Store Connect provisioning profile for the app bundle ID.
3. Encode both as base64 and add to GitHub secrets.

## Tagging a release

```bash
# Backend release
git tag v1.0.0
git push origin v1.0.0

# Website release
git tag vweb-1.0.0
git push origin vweb-1.0.0

# Mobile release
git tag vmobile-1.0.0
git push origin vmobile-1.0.0
```

Workflows can also be triggered manually from the **Actions** tab.
