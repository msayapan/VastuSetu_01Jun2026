# AWS Deployment Guide — ECR + ECS Fargate

End-to-end walkthrough for getting VastuSetu gateways running on AWS:

1. **ECR** (Elastic Container Registry) — stores your Docker images
2. **ECS Fargate** (Elastic Container Service, serverless mode) — runs containers
3. **GitHub Actions OIDC** — lets CI push images and trigger deploys without long-lived AWS keys
4. **ALB + Route 53** — public traffic routing

The repo already ships `.github/workflows/release-backend.yml` (builds + pushes to ECR). This guide covers the AWS-side setup that workflow expects, plus how to wire ECS to actually run the images.

> **Order of operations:** complete every step in Phase 1 before moving to Phase 2. AWS setup is one-time; CI just rides on top.

---

## Phase 1 — AWS one-time setup

### 1.1 Prerequisites

```bash
# macOS install (skip what you already have)
brew install awscli docker terraform

# Verify
aws --version       # ≥ 2.15
docker --version    # ≥ 24
terraform -version  # ≥ 1.7
```

Configure AWS CLI with an IAM user that has admin (or at least ECR/ECS/IAM/CloudFormation power-user). For the day-to-day workflows below you'll switch to OIDC + scoped roles.

```bash
aws configure
# AWS Access Key ID:     <from IAM user>
# AWS Secret Access Key: <from IAM user>
# Default region:        ap-south-1   (Mumbai)
# Default output:        json

aws sts get-caller-identity   # confirm: shows your account ID + user ARN
```

### 1.2 Pick a region and an account ID

VastuSetu defaults to `ap-south-1` (Mumbai) — closest to your users. Pin these as env vars for the rest of the guide:

```bash
export AWS_REGION=ap-south-1
export AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
echo "Account: $AWS_ACCOUNT_ID, Region: $AWS_REGION"
```

### 1.3 Create ECR repositories (one per service)

ECR repos must exist *before* the workflow can push. Create all 13 (11 gateways + property-fetcher-job + website):

```bash
for repo in \
    vastusetu/vs-user-gateway \
    vastusetu/vs-authentication-gateway \
    vastusetu/vs-property-gateway \
    vastusetu/vs-navigation-gateway \
    vastusetu/vs-payment-gateway \
    vastusetu/vs-customer-service-gateway \
    vastusetu/vs-reward-gateway \
    vastusetu/vs-admin-gateway \
    vastusetu/vs-admin-reporting-gateway \
    vastusetu/vs-advertising-gateway \
    vastusetu/vs-property-fetcher-job \
    vastusetu/website; do
  aws ecr create-repository \
      --repository-name "$repo" \
      --region "$AWS_REGION" \
      --image-scanning-configuration scanOnPush=true \
      --encryption-configuration encryptionType=AES256 \
      --tags Key=Project,Value=VastuSetu Key=ManagedBy,Value=manual \
      --output text >/dev/null && echo "  ✓ $repo"
done

aws ecr describe-repositories \
    --query 'repositories[?starts_with(repositoryName, `vastusetu/`)].repositoryName'
```

Set a lifecycle policy on each repo so you don't pay forever for old images:

```bash
cat > /tmp/ecr-lifecycle.json <<'EOF'
{
  "rules": [
    {
      "rulePriority": 1,
      "description": "Keep last 30 tagged images",
      "selection": {
        "tagStatus": "tagged",
        "tagPrefixList": ["v"],
        "countType": "imageCountMoreThan",
        "countNumber": 30
      },
      "action": { "type": "expire" }
    },
    {
      "rulePriority": 2,
      "description": "Delete untagged after 7 days",
      "selection": {
        "tagStatus": "untagged",
        "countType": "sinceImagePushed",
        "countUnit": "days",
        "countNumber": 7
      },
      "action": { "type": "expire" }
    }
  ]
}
EOF

for repo in $(aws ecr describe-repositories \
    --query 'repositories[?starts_with(repositoryName, `vastusetu/`)].repositoryName' \
    --output text); do
  aws ecr put-lifecycle-policy \
      --repository-name "$repo" \
      --lifecycle-policy-text file:///tmp/ecr-lifecycle.json >/dev/null
done
```

### 1.4 Configure GitHub Actions OIDC (no long-lived AWS keys in CI)

This is **the** modern way to authenticate CI to AWS. GitHub federates an identity token to AWS STS; AWS swaps it for short-lived credentials. No PAT-style secrets to rotate.

**Step A — register GitHub as an OIDC identity provider in your AWS account** (one-time per account):

```bash
aws iam create-open-id-connect-provider \
    --url https://token.actions.githubusercontent.com \
    --client-id-list sts.amazonaws.com \
    --thumbprint-list 6938fd4d98bab03faadb97b34396831e3780aea1
```

(The thumbprint is the GitHub root cert SHA-1; AWS verifies it on every assume-role.)

**Step B — create the IAM role that GitHub Actions assumes**:

Save this trust policy as `/tmp/gha-trust-policy.json` (replace `<ACCOUNT_ID>` and the repo name):

```json
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Principal": {
      "Federated": "arn:aws:iam::<ACCOUNT_ID>:oidc-provider/token.actions.githubusercontent.com"
    },
    "Action": "sts:AssumeRoleWithWebIdentity",
    "Condition": {
      "StringEquals": {
        "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
      },
      "StringLike": {
        "token.actions.githubusercontent.com:sub": [
          "repo:maheshakale-rgb/VastuSetu_01Jun2026:ref:refs/tags/v*",
          "repo:maheshakale-rgb/VastuSetu_01Jun2026:ref:refs/tags/vweb-*"
        ]
      }
    }
  }]
}
```

The `sub` condition restricts who can assume the role: only workflows triggered by **tag pushes** matching `v*` or `vweb-*` qualify. A push to `main` (or a fork) cannot assume this role. **This is critical security** — relax it carefully.

```bash
sed "s/<ACCOUNT_ID>/$AWS_ACCOUNT_ID/g" /tmp/gha-trust-policy.json > /tmp/gha-trust-resolved.json

aws iam create-role \
    --role-name vastusetu-gha-release \
    --assume-role-policy-document file:///tmp/gha-trust-resolved.json \
    --description "Assumed by GitHub Actions to push to ECR + deploy ECS"

# Permissions: ECR push + ECS deploy
aws iam attach-role-policy \
    --role-name vastusetu-gha-release \
    --policy-arn arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPowerUser

# Inline policy for ECS service updates (scoped to your cluster)
cat > /tmp/gha-ecs-policy.json <<EOF
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Action": [
      "ecs:UpdateService",
      "ecs:DescribeServices",
      "ecs:DescribeTaskDefinition",
      "ecs:RegisterTaskDefinition"
    ],
    "Resource": "*"
  }, {
    "Effect": "Allow",
    "Action": "iam:PassRole",
    "Resource": [
      "arn:aws:iam::${AWS_ACCOUNT_ID}:role/vastusetu-ecs-task-execution",
      "arn:aws:iam::${AWS_ACCOUNT_ID}:role/vastusetu-ecs-task-*"
    ]
  }]
}
EOF
aws iam put-role-policy \
    --role-name vastusetu-gha-release \
    --policy-name gha-ecs-deploy \
    --policy-document file:///tmp/gha-ecs-policy.json

# Get the ARN — you'll add this to GitHub
aws iam get-role --role-name vastusetu-gha-release --query 'Role.Arn' --output text
# arn:aws:iam::123456789012:role/vastusetu-gha-release
```

**Step C — add the role ARN + account ID as GitHub secrets:**

Go to https://github.com/maheshakale-rgb/VastuSetu_01Jun2026/settings/secrets/actions and add:

| Secret name | Value |
|---|---|
| `AWS_ACCOUNT_ID` | The 12-digit account number from `aws sts get-caller-identity` |
| `AWS_GHA_ROLE_ARN` | The role ARN from step B (`arn:aws:iam::...:role/vastusetu-gha-release`) |

Done. The existing `release-backend.yml` workflow will use these on the next tag push.

### 1.5 Create the ECS task execution role

ECS needs an IAM role to pull images from ECR and write logs to CloudWatch:

```bash
cat > /tmp/ecs-trust.json <<'EOF'
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Principal": { "Service": "ecs-tasks.amazonaws.com" },
    "Action": "sts:AssumeRole"
  }]
}
EOF

aws iam create-role \
    --role-name vastusetu-ecs-task-execution \
    --assume-role-policy-document file:///tmp/ecs-trust.json

aws iam attach-role-policy \
    --role-name vastusetu-ecs-task-execution \
    --policy-arn arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy

# Per-app task role — for now reuse one role per service; tighten per-gateway later
aws iam create-role \
    --role-name vastusetu-ecs-task-vs-user-gateway \
    --assume-role-policy-document file:///tmp/ecs-trust.json

# Allow this task role to read its config from Secrets Manager (when you add those)
cat > /tmp/task-role-policy.json <<EOF
{
  "Version": "2012-10-17",
  "Statement": [{
    "Effect": "Allow",
    "Action": ["secretsmanager:GetSecretValue"],
    "Resource": "arn:aws:secretsmanager:${AWS_REGION}:${AWS_ACCOUNT_ID}:secret:vastusetu/*"
  }]
}
EOF
aws iam put-role-policy \
    --role-name vastusetu-ecs-task-vs-user-gateway \
    --policy-name read-vastusetu-secrets \
    --policy-document file:///tmp/task-role-policy.json
```

### 1.6 Create an ECS cluster

```bash
aws ecs create-cluster \
    --cluster-name vastusetu-prod \
    --capacity-providers FARGATE FARGATE_SPOT \
    --default-capacity-provider-strategy capacityProvider=FARGATE,weight=1,base=1 \
    --tags key=Project,value=VastuSetu key=Environment,value=prod
```

A cluster is just a logical grouping in Fargate mode (no instances to manage). One cluster per environment is conventional: `vastusetu-dev`, `vastusetu-staging`, `vastusetu-prod`.

### 1.7 Networking (VPC + ALB)

Skipping the full VPC + ALB walkthrough here because it's involved and best done via Terraform. **Three options:**

- **Quick & dirty (dev only):** use the AWS default VPC and a public subnet. ECS Fargate task gets a public IP, you hit it directly. **Don't do this in prod.**
- **Recommended:** create a small Terraform module under `infrastructure/terraform/modules/vpc/` with public + private subnets, NAT gateway, ALB in public subnets, ECS tasks in private subnets. ALB does TLS termination via ACM cert.
- **Fastest production-grade:** use [aws-ia/ecs-fargate](https://registry.terraform.io/modules/aws-ia/ecs-fargate/aws/latest) module — handles VPC, ALB, ECS service, target groups in one shot.

For the rest of this guide I'll assume you've created an ALB called `vastusetu-prod-alb` and target groups per service.

---

## Phase 2 — First image push (manual, to verify)

Before fancy CI, prove the build → push → run path locally with one gateway.

```bash
cd /Users/maheshakale/Documents/VastuSetu/VastuSetu_01Jun2026

# 1. Build the JAR via Maven (pulls deps first time)
cd backend
mvn -pl vs-user-gateway -am package -DskipTests

# 2. Build the Docker image
cd vs-user-gateway
docker build -t vastusetu/vs-user-gateway:v0.1.0 .

# 3. Tag with the ECR URL
ECR=${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com
docker tag vastusetu/vs-user-gateway:v0.1.0 $ECR/vastusetu/vs-user-gateway:v0.1.0
docker tag vastusetu/vs-user-gateway:v0.1.0 $ECR/vastusetu/vs-user-gateway:latest

# 4. Authenticate Docker to ECR (12-hour token)
aws ecr get-login-password --region $AWS_REGION | \
    docker login --username AWS --password-stdin $ECR

# 5. Push
docker push $ECR/vastusetu/vs-user-gateway:v0.1.0
docker push $ECR/vastusetu/vs-user-gateway:latest

# 6. Verify
aws ecr list-images --repository-name vastusetu/vs-user-gateway
```

If this works locally, the GitHub Actions workflow will work too (it does the same steps).

---

## Phase 3 — Run it on ECS

### 3.1 Create the task definition

A task definition is the "container spec" — image, CPU, memory, env vars, logs. Save as `infrastructure/ecs/vs-user-gateway-taskdef.json`:

```json
{
  "family": "vastusetu-vs-user-gateway",
  "executionRoleArn": "arn:aws:iam::<ACCOUNT_ID>:role/vastusetu-ecs-task-execution",
  "taskRoleArn":     "arn:aws:iam::<ACCOUNT_ID>:role/vastusetu-ecs-task-vs-user-gateway",
  "networkMode": "awsvpc",
  "requiresCompatibilities": ["FARGATE"],
  "cpu": "1024",
  "memory": "2048",
  "containerDefinitions": [{
    "name": "vs-user-gateway",
    "image": "<ACCOUNT_ID>.dkr.ecr.ap-south-1.amazonaws.com/vastusetu/vs-user-gateway:v0.1.0",
    "essential": true,
    "portMappings": [
      { "containerPort": 8101, "protocol": "tcp" },
      { "containerPort": 9101, "protocol": "tcp" }
    ],
    "environment": [
      { "name": "SPRING_PROFILES_ACTIVE", "value": "prod" },
      { "name": "JAVA_OPTS", "value": "-XX:MaxRAMPercentage=75 -XX:+UseG1GC" }
    ],
    "secrets": [
      { "name": "DB_PASSWORD",                "valueFrom": "arn:aws:secretsmanager:ap-south-1:<ACCOUNT_ID>:secret:vastusetu/prod/db-password-XXXXXX" },
      { "name": "REDIS_PASSWORD",             "valueFrom": "arn:aws:secretsmanager:ap-south-1:<ACCOUNT_ID>:secret:vastusetu/prod/redis-password-XXXXXX" },
      { "name": "VASTUSETU_DATA_ENCRYPTION_KEY", "valueFrom": "arn:aws:secretsmanager:ap-south-1:<ACCOUNT_ID>:secret:vastusetu/prod/encryption-key-XXXXXX" }
    ],
    "logConfiguration": {
      "logDriver": "awslogs",
      "options": {
        "awslogs-group": "/ecs/vastusetu/vs-user-gateway",
        "awslogs-region": "ap-south-1",
        "awslogs-stream-prefix": "ecs",
        "awslogs-create-group": "true"
      }
    },
    "healthCheck": {
      "command": ["CMD-SHELL", "curl -f http://localhost:9101/actuator/health || exit 1"],
      "interval": 30, "timeout": 5, "retries": 3, "startPeriod": 60
    }
  }]
}
```

Register it (after substituting `<ACCOUNT_ID>`):

```bash
sed "s/<ACCOUNT_ID>/$AWS_ACCOUNT_ID/g" \
    infrastructure/ecs/vs-user-gateway-taskdef.json > /tmp/taskdef.json
aws ecs register-task-definition --cli-input-json file:///tmp/taskdef.json
```

### 3.2 Create secrets in Secrets Manager

```bash
aws secretsmanager create-secret \
    --name vastusetu/prod/db-password \
    --description "Aurora MySQL master password for vs-user-gateway" \
    --secret-string "$(openssl rand -base64 32)"

aws secretsmanager create-secret \
    --name vastusetu/prod/encryption-key \
    --description "AES-256 key for AesGcmEncryptor (Base64 32 bytes)" \
    --secret-string "$(openssl rand -base64 32)"

# Repeat for redis-password, jwt-private-key (auth gateway only), razorpay-key, etc.
```

### 3.3 Create the ECS service

```bash
aws ecs create-service \
    --cluster vastusetu-prod \
    --service-name vs-user-gateway \
    --task-definition vastusetu-vs-user-gateway:1 \
    --desired-count 2 \
    --launch-type FARGATE \
    --network-configuration "awsvpcConfiguration={
        subnets=[subnet-aaa,subnet-bbb],
        securityGroups=[sg-xxx],
        assignPublicIp=DISABLED
      }" \
    --load-balancers "targetGroupArn=arn:aws:elasticloadbalancing:...,containerName=vs-user-gateway,containerPort=8101" \
    --health-check-grace-period-seconds 90 \
    --deployment-configuration "deploymentCircuitBreaker={enable=true,rollback=true},maximumPercent=200,minimumHealthyPercent=100" \
    --enable-execute-command   # lets you `aws ecs execute-command` into a running container for debugging
```

The service maintains `desired-count=2` instances. If a task crashes, ECS spins up a replacement.

---

## Phase 4 — Hook the CI release → deploy chain

Right now `release-backend.yml` *pushes* the image but doesn't trigger ECS to *deploy* it. Add this job at the bottom of the workflow:

```yaml
  deploy-to-ecs:
    name: Deploy ${{ matrix.gateway }} to ECS
    runs-on: ubuntu-latest
    needs: build-and-push
    strategy:
      fail-fast: false
      matrix:
        gateway:
          - vs-user-gateway
          # add other gateways once their task definitions exist
    steps:
      - uses: actions/checkout@v4

      - name: Configure AWS credentials (OIDC)
        uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: ${{ secrets.AWS_GHA_ROLE_ARN }}
          aws-region: ap-south-1
          role-session-name: gha-deploy-${{ matrix.gateway }}

      - name: Render task definition with new image tag
        id: taskdef
        uses: aws-actions/amazon-ecs-render-task-definition@v1
        with:
          task-definition: infrastructure/ecs/${{ matrix.gateway }}-taskdef.json
          container-name: ${{ matrix.gateway }}
          image: ${{ secrets.AWS_ACCOUNT_ID }}.dkr.ecr.ap-south-1.amazonaws.com/vastusetu/${{ matrix.gateway }}:${{ needs.resolve-version.outputs.version }}

      - name: Deploy to ECS service
        uses: aws-actions/amazon-ecs-deploy-task-definition@v1
        with:
          task-definition: ${{ steps.taskdef.outputs.task-definition }}
          service: ${{ matrix.gateway }}
          cluster: vastusetu-prod
          wait-for-service-stability: true
          wait-for-minutes: 10
```

Now the full pipeline is:

```
git tag v0.1.1                                    ← you push a tag
git push origin v0.1.1                            ← triggers GitHub Actions
                                                          ↓
release-backend.yml runs in CI:
  1. Build JAR via Maven                          ← takes ~3 min/gateway
  2. Build Docker image                           ← takes ~30 s with cache
  3. Push to ECR                                  ← `vastusetu/vs-user-gateway:0.1.1`
  4. Render task definition with new image tag
  5. Register new task definition revision        ← e.g. revision :42
  6. Update ECS service to use that revision
  7. Wait for service stability                   ← rolling deploy: spins up new
                                                       tasks, waits for health check,
                                                       drains old tasks
```

ECS does a **rolling deploy** by default (configured by `minimumHealthyPercent=100, maximumPercent=200`): new tasks come up healthy before old tasks shut down → zero downtime.

---

## Phase 5 — Verify

After tagging:

```bash
# Watch CI
gh run watch        # or visit https://github.com/maheshakale-rgb/VastuSetu_01Jun2026/actions

# Watch ECS
aws ecs describe-services \
    --cluster vastusetu-prod \
    --services vs-user-gateway \
    --query 'services[0].{Running:runningCount,Desired:desiredCount,Pending:pendingCount,TaskDef:taskDefinition}'

# Check the actual running task
aws ecs list-tasks --cluster vastusetu-prod --service-name vs-user-gateway
aws ecs describe-tasks --cluster vastusetu-prod --tasks <task-arn>

# Hit the health endpoint via the ALB
curl https://api.vastusetu.com/users/actuator/health
```

If a task fails to start, check CloudWatch Logs at `/ecs/vastusetu/vs-user-gateway`. The most common first-deploy failure is a missing secret in Secrets Manager — the task will exit immediately with a helpful error.

---

## Phase 6 — Operations

### Roll back

ECS keeps every task definition revision. To roll back:

```bash
# Find the previous good revision
aws ecs describe-services --cluster vastusetu-prod --services vs-user-gateway \
    --query 'services[0].deployments[?status==`PRIMARY`||status==`ACTIVE`].taskDefinition'

# Roll back
aws ecs update-service \
    --cluster vastusetu-prod \
    --service vs-user-gateway \
    --task-definition vastusetu-vs-user-gateway:41   # previous revision number
```

The deployment circuit breaker (`deploymentCircuitBreaker.rollback=true` in the service config) auto-rolls-back if the new tasks fail their health check.

### SSH-style access for debugging

Because we set `--enable-execute-command`, you can shell into a running task:

```bash
TASK=$(aws ecs list-tasks --cluster vastusetu-prod --service-name vs-user-gateway \
       --query 'taskArns[0]' --output text)
aws ecs execute-command \
    --cluster vastusetu-prod --task $TASK \
    --container vs-user-gateway --interactive --command "/bin/sh"
```

### Cost: rough order of magnitude (ap-south-1)

| Component | Setup | Per gateway/month (2 tasks, 1 vCPU, 2 GB) |
|---|---|---|
| ECS Fargate | $0 | ~$36 |
| ECR storage | $0 | ~$1 (30 images × 200 MB) |
| ALB | $0 | ~$22 (one ALB shared by all gateways via path routing) |
| CloudWatch Logs | $0 | ~$5 (modest log volume) |
| NAT Gateway egress | $0 | ~$45 (depends on traffic) |
| **Total per env** | — | **~$120/mo + ~$36 per gateway × 11 = ~$520/mo** |

For dev/staging consider FARGATE_SPOT (70% cheaper, can be reclaimed) and `desired-count=1`.

---

## Common gotchas

1. **Image platform mismatch on Apple Silicon**: when building locally on M1/M2/M3, Docker builds for `linux/arm64` by default but Fargate runs `linux/amd64`. Either use `docker buildx build --platform=linux/amd64 ...` or set `runtimePlatform.cpuArchitecture: X86_64` in the task definition. The CI workflow already builds for `linux/amd64` explicitly.

2. **`AccessDeniedException: User is not authorized to perform: ecr:GetAuthorizationToken`**: your IAM role is missing `ecr:GetAuthorizationToken`. Use `AmazonEC2ContainerRegistryPowerUser` managed policy.

3. **Service stuck at "tasks failed to start"**: 95% of the time this is a missing or wrong-region Secrets Manager ARN in the task definition. Check the task's "Stopped reason" in the ECS console.

4. **Rolling deploy never completes**: health check is failing. Test locally with `docker run -p 9101:9101 ... && curl localhost:9101/actuator/health`. Common cause: Spring Boot management port (`9101`) not exposed in the Dockerfile or task definition.

5. **OIDC role assumption fails**: the `sub` claim in the trust policy doesn't match. The actual claim is `repo:OWNER/REPO:ref:refs/tags/TAGNAME` — case-sensitive, exact match. Use `repo:...:ref:refs/tags/v*` (with wildcard) for tag-driven deploys.

---

## What I haven't covered

- **Aurora MySQL setup** (separate guide; use the `infrastructure/terraform/modules/aurora/` module when written)
- **Custom domain + ACM certificate** (Route 53 + ACM + ALB listener)
- **Service discovery between gateways** (use ECS Service Connect or AWS Cloud Map)
- **Autoscaling** (target tracking on CPU > 70% or request count > N — `aws application-autoscaling register-scalable-target`)
- **Blue/green deploys** (CodeDeploy controller for zero-risk releases instead of rolling)
- **Multi-AZ + DR** (already implicit with Fargate + multi-AZ subnets)

These are worth doing in this order: Aurora → custom domain → autoscaling → blue/green → DR. Most teams ship to ECS rolling-deploy for months before adding blue/green.
