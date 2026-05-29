# Safe Upload Platform - Project Guide

## Purpose

This is a **learning-oriented project**. The primary goal is to build a secure file upload platform on AWS while gaining deep, practical understanding of every tool and service involved.

## Learning Philosophy

- **Apprentice perspective**: Every new tool, service, or concept should be introduced with a practical walkthrough — explain the "why" before the "how"
- **No shortcuts**: Don't skip steps for the sake of speed. If a service has a recommended setup flow (e.g., IAM Identity Center instead of root keys), walk through it fully
- **Hands-on first**: Prefer CLI commands and manual configuration over infrastructure-as-code initially, so the learner understands what each piece does before automating
- **Security by default**: Always follow AWS best practices (least privilege, no root credentials for daily use, MFA, etc.) and explain why each security measure matters

## AWS Services & Walkthrough Tracker

Track which services have been explored and configured. Mark status as we go.

| Service | Status | Notes |
|---------|--------|-------|
| AWS CLI | Installed | v2 via Homebrew |
| IAM Identity Center (SSO) | Skipped (for now) | Will revisit — using IAM user with static keys for initial setup |
| IAM Users & Policies | Done | Created `mrfingers-dev` user with S3FullAccess + IAMReadOnly |
| S3 | Configured | `safe-upload-platform-mrfingers` in eu-west-2 — versioning on, public access blocked, AES-256 encryption, CORS pending |
| IAM Roles | Lambda role done | `safe-upload-lambda-role` with CloudWatch + S3 presigned URL access |
| GuardDuty | Done | Detector + Malware Protection plan active, tagging enabled, bucket policy denies unscanned downloads |
| EventBridge | Done | GuardDuty managed rule for S3 PutObject; rule for `GuardDuty Malware Protection Object Scan Result` → `safe-upload-update-file` lambda (handles both `NO_THREATS_FOUND` and `THREATS_FOUND`) |
| SNS | MVP fast-follow | Notification topic for malware alerts — defer until after MVP is working end-to-end |
| Lambda | Done | `safe-upload-create-file` (chi router behind API Gateway: POST /files, POST /files/{id}/complete-upload, GET /files/{id}); `safe-upload-update-file` (EventBridge handler: status flip on clean, S3 DeleteObject + status `deleted` on threats) |
| API Gateway | Done | REST API `safe-upload-api` (regional), `{proxy+}` → `safe-upload-create-file`, dev stage, API key + usage plan (10 rps / burst 20 / 1000 req per day). See `infra/api-gateway/` |
| CloudFront | Pending | CDN distribution for downloads |
| DynamoDB | Done | `safe-upload-files` table, on-demand, GSI on uploaded_by, TTL on expires_at |
| Cognito | Pending | User authentication (future; explicitly a non-goal in README MVP scope) |
| CloudWatch | Done | Dashboard `safe-upload-platform` (API GW + lambdas + DynamoDB widgets); 3 alarms (`create-file-errors`, `update-file-errors`, `api-5xx`); SNS topic `safe-upload-alarms` with email subscription; 14-day retention on both lambda log groups. See `infra/cloudwatch/` |
| SNS | Partial (alarms only) | Topic `safe-upload-alarms` for ops alarms (CloudWatch → email). Malware-alerts user-facing SNS still deferred per `project_mvp_scope.md` |
| Smoke tests | Done | `tests/smoke.sh` (happy path) + `tests/security-smoke.sh` (EICAR). Black-box, env-var driven (`SAFE_UPLOAD_URL`, `SAFE_UPLOAD_KEY`) |
| CI (PR gate) | Done | `.github/workflows/ci.yml` — `make ci-checks` (gofmt + go vet + go test + go build + gitleaks) on `pull_request` to `main`. Required status check |
| Auto-deploy on merge | Done | `.github/workflows/deploy.yml` on `push` to `main`. OIDC role `safe-upload-github-deploy` (`infra/iam/github-actions-deploy-*.json`). Runs `ci-checks` → `lambda update-function-code` → smoke + security-smoke |
| Local git hooks | Done | `scripts/pre-commit.sh` runs `make ci-checks`; `scripts/pre-push.sh` runs local CodeRabbit severity gate before push. Installed via `make install-hooks`; bypassable with `--no-verify` or `SKIP_CODERABBIT_REVIEW=1` for pre-push |
| Unit tests (Tier 2) | Done | `lambda/internal/clients/interfaces.go` (S3API/S3PresignAPI/DynamoAPI); `Server`/`Handler` structs in each cmd; 17 tests across `cmd/create-file/server_test.go` and `cmd/update-file/handler_test.go`. `make test-unit` added to `ci-checks` chain |
| Cost guardrail | Done | AWS Budget `safe-upload-monthly` at $15/month; 50% actual / 80% forecasted / 100% actual notifications direct to email. See `infra/budgets/` |
| Agentic SDLC resources | Added | Repo-local skills for feature planning, release/rollback, operational readiness, and security gates; PR template; Dependabot config |
| AWS drift checks | Added | `scripts/verify-aws.sh` exposed as `make verify-aws`; read-only verification, intentionally outside `ci-checks` because it needs AWS credentials |
| CodeRabbit review | Added | Local `make coderabbit-review` is the primary AI-review loop; `.coderabbit.yaml` supplies PR-app behavior and project-specific guidance; official CodeRabbit `code-review` skill installed under `.agents/skills/`; auth/status/update targets are exposed in `Makefile` |

## How Codex Should Assist

1. **Explain before executing**: Before running any AWS command, briefly explain what it does and why
2. **Flag best practices**: If there's a recommended way vs. a quick-and-dirty way, always present the recommended way and explain the trade-offs
3. **Step-by-step walkthroughs**: When introducing a new AWS service (e.g., IAM Identity Center), provide a numbered guide with:
   - What the service is and why we need it
   - Prerequisites
   - Step-by-step setup (console + CLI where applicable)
   - Verification steps to confirm it's working
   - Common gotchas
4. **Keep this file updated**: As we progress, update the tracker table above and add new sections for decisions made
5. **Reference costs**: When introducing a service, mention if it has free tier coverage and what the expected cost is for learning/dev usage

## Current Stage

**Stage 8 — Agentic SDLC resources (Done)**
- **Planning**: Added `safe-upload-feature-planning` and `skills/references/sdlc-checklist.md` so new work starts with outcome, non-goals, acceptance criteria, security/cost impact, verification, rollout, and rollback.
- **Release/operate**: Added release/rollback and operational-readiness skills to make deploy, incident, SLI, alarm, runbook, and cost conversations repeatable.
- **Security gates**: Added a security-gates skill plus `make security-audit` for optional local `gitleaks` + `govulncheck` checks.
- **Drift verification**: Added `make verify-aws`, a read-only AWS verifier for S3, DynamoDB, Lambda, API Gateway, GuardDuty, EventBridge, CloudWatch/SNS, Budget, and OIDC deploy-role assumptions.
- **GitHub hygiene**: Added a PR template and Dependabot config for weekly Go module and GitHub Actions update PRs.

**Stage 9 — CodeRabbit local reviewer configuration (Done)**
- **Config**: Added `.coderabbit.yaml` at repo root because CodeRabbit detects configuration from the PR branch.
- **CLI review loop**: `make coderabbit-review` is the primary CodeRabbit workflow. It runs `coderabbit review` against `CODERABBIT_BASE` (default `main`) and passes `AGENTS.md`, `README.md`, and `.coderabbit.yaml` as review context.
- **Pre-push automation**: `scripts/pre-push.sh` runs `make coderabbit-severity-gate` before `git push` with `CODERABBIT_BASE=origin/main`, `CODERABBIT_TYPE=committed`, and `CODERABBIT_BLOCK_SEVERITIES="critical major"` by default. It exits `1` only for critical/major findings or operational CLI errors, and can be bypassed intentionally with `SKIP_CODERABBIT_REVIEW=1` or `git push --no-verify`.
- **CLI setup**: `make coderabbit-auth-login`, `make coderabbit-auth-status`, `make coderabbit-agent-auth-login`, `make coderabbit-agent-auth-status`, `make coderabbit-doctor`, and `make coderabbit-update` support local install/auth/debug flows. Structured severity gating uses local agent auth by default; `CODERABBIT_API_KEY` / `CODE_RABBIT_API_KEY` are optional local-only overrides. These stay outside `ci-checks` because they need local auth/network and consume per-developer CLI quota.
- **Agent skill**: Installed official CodeRabbit `code-review` skill with `npx skills add coderabbitai/skills -a codex -s code-review -y`; `skills-lock.json` records source/hash for restore.
- **PR-app supplement**: `enable_free_tier: true`; automatic reviews enabled for normal and draft PRs so the hosted PR review can supplement local CLI review when quota/settings allow it.
- **Noise control**: Bot-authored PRs (`dependabot[bot]`, `github-actions[bot]`) are skipped; `[skip review]`, `WIP`, or a `do-not-review` label suppress reviews.
- **Project guidance**: Path instructions steer reviews for Go Lambda code, infra JSON/docs, GitHub Actions workflows, and repo-local skills.

**Next stage candidates:**
- Release artifact/versioning — current rollback is revert-forward through `main`; instant Lambda version rollback would need explicit artifact retention or published Lambda versions.
- CloudFront — limited value for this architecture (downloads are direct-to-S3 via presigned URL; nothing cacheable at the edge). Worth it mainly for WAF + custom domain + TLS.
- SAM / IaC migration — revisit if drift between repo and AWS becomes a real problem.
- Cognito — currently a README non-goal; would require flipping that decision.

## Architecture

```
Upload:       User → API Gateway (API key) → Lambda (Go) → presigned PUT URL → S3
Scan:         S3 PutObject → EventBridge → GuardDuty Malware Protection → tags object
Download:     User → API Gateway → Lambda → presigned GET URL → S3 (bucket policy checks tag)
Policy:       Deny s3:GetObject unless GuardDutyMalwareScanStatus = NO_THREATS_FOUND
Remediation:  GuardDuty tags THREATS_FOUND → EventBridge rule → safe-upload-update-file Lambda → S3 DeleteObject (with VersionId) + DynamoDB status=deleted (30-day TTL audit row)
```

## Decisions Log

| Date | Decision | Rationale |
|------|----------|-----------|
| 2026-02-20 | Use Homebrew for AWS CLI | Easiest install/update path on macOS |
| 2026-02-20 | Avoid root user for CLI access | Security best practice — root should only be used for account-level operations |
| 2026-02-20 | Prefer IAM Identity Center over static IAM keys | Modern, more secure approach with temporary credentials |
| 2026-02-20 | Created IAM user `mrfingers-dev` with scoped policies | S3FullAccess + IAMReadOnly — least privilege for current stage |
| 2026-02-20 | Region: eu-west-2 (London) | User preference |
| 2026-02-21 | S3 bucket `safe-upload-platform-mrfingers` created | Core storage for the platform |
| 2026-02-21 | S3 versioning enabled | Protect against accidental overwrites/deletes |
| 2026-02-21 | S3 public access fully blocked | All four block settings enabled |
| 2026-02-21 | S3 encryption AES-256 (SSE-S3) with BucketKey | Free at-rest encryption, AWS-managed keys |
| 2026-02-21 | CORS deferred | Will configure when frontend domain is known |
| 2026-02-21 | Lambda role `safe-upload-lambda-role` created | Trust policy for Lambda + CloudWatch logs + S3 PutObject/GetObject |
| 2026-02-21 | Scoped IAM policy for `mrfingers-dev` | Can only manage roles/policies prefixed with `safe-upload-*` |
| 2026-02-22 | Go for Lambda runtime | Fastest cold starts, learning opportunity |
| 2026-02-22 | API key for endpoint auth | Simple protection, no user accounts needed yet |
| 2026-02-22 | GuardDuty Malware Protection for S3 | Scan all uploads, tag results, deny downloads until clean |
| 2026-02-22 | GuardDuty setup complete | Detector, malware protection plan, role, tagging, bucket policy all configured |
| 2026-02-22 | Delete infected files outright (overrides earlier "quarantine + notify") | Keeping malware bytes around is unnecessary cost and risk. DynamoDB row stays as audit trail with `status=deleted` and 30-day TTL — that's the attribution we need. SNS notification is deferred to a future fast-follow stage |
| 2026-02-28 | DynamoDB table `safe-upload-files` created | On-demand, GSI on uploaded_by, TTL on expires_at |
| 2026-02-28 | TTL strategy | pending_scan: 1hr expiry, clean: no expiry, infected: 30 day expiry |
| 2026-03-01 | `uploaded_by` must come from auth layer | Never trust client-provided identity. API Gateway extracts from API key or Cognito token |
| 2026-03-01 | Lambda names: `create-file` and `update-file` | Go functions in lambda/cmd/ |
| 2026-05-04 | REST API (v1) over HTTP API (v2) | Native API key + usage plan + throttle/quota match the README design. HTTP API would need a Lambda authorizer for keys |
| 2026-05-04 | Single `{proxy+}` resource with `ANY` method | Chi already handles routing inside the lambda — no need to declare each route in API Gateway and double-maintain |
| 2026-05-04 | Identity bound to `requestContext.identity.apiKeyId` | The `x-api-key` header carries the secret value; storing it in DynamoDB would leak credentials. The ID is unique, stable, and safe to persist as audit data |
| 2026-05-04 | Throttle 10 rps / burst 20 / 1000 req per day | Conservative MVP limits — easy to raise once we have real traffic patterns |
| 2026-05-04 | Inline policy `safe-upload-apigateway-access` on `mrfingers-dev` | API Gateway IAM can't be name-scoped (resource IDs are generated), so we tighten by action set; `lambda:AddPermission` scoped to `safe-upload-*` |
| 2026-05-06 | PR gate + merge-deploy split for CI/CD | PR to main runs `make ci-checks` only; merge to main runs the same checks again then deploys. Branch protection makes ci.yml a required status check. Single source of truth (`make ci-checks`) shared by pre-commit hook + ci.yml + deploy.yml |
| 2026-05-06 | OIDC trust over long-lived access keys | GitHub Actions assumes `safe-upload-github-deploy` via `sts:AssumeRoleWithWebIdentity`. No persistent secret in GitHub; trust is scoped to `repo:wheresdiasd/safe-upload-platform:ref:refs/heads/main` |
| 2026-05-06 | Auto-deploy lambda code only; infra stays manual | API Gateway / IAM / DynamoDB / S3 / GuardDuty changes remain manual. Reduces blast radius and avoids writing brittle idempotent shell scripts. Real IaC (likely SAM) revisited if drift becomes a real problem |
| 2026-05-06 | Black-box security-smoke (no DynamoDB read in CI) | Test polls GET /files/{id} via the public API; fails fast if it ever returns 200 (clean), passes after sustained 409. Caveat documented in `tests/README.md`: cannot fully distinguish "scan running" from "scan completed and deleted". Trade-off chosen to keep the deploy role's permissions minimal (just `lambda:UpdateFunctionCode` + `lambda:GetFunction`) |
| 2026-05-06 | Tier 2 (Go unit tests) deferred | Requires extracting AWS clients in `lambda/internal/clients` behind interfaces so handlers can be tested without AWS. Future stage |
| 2026-05-06 | GitHub Actions over CodePipeline | Repo already on GitHub; native integration; free for individual repos; OIDC support is first-class. CodePipeline considered later if we need richer multi-stage pipelines |
| 2026-05-06 | Plain shell pre-commit hook over lefthook / pre-commit framework | Zero new dependencies; teaches how `.git/hooks/` actually works; symlinked from `scripts/pre-commit.sh` for repo-version-control |
| 2026-05-06 | EICAR generated inline in `tests/security-smoke.sh` | The 68-byte EICAR signature is checked into the script itself rather than relying on the gitignored `eicar-test.txt` at repo root. Test is self-contained and runs on any fresh clone or in CI |
| 2026-05-15 | Customer-managed policy `safe-upload-cloudwatch-access` (not inline) | mrfingers-dev's combined inline policy character budget (2048 non-whitespace) was already saturated by the IAM role-management + API Gateway inline policies. Customer-managed gives 6144 chars per policy and is reusable across users/roles if we ever need to grant the same perms to another principal |
| 2026-05-15 | List-type operations (`logs:DescribeLogGroups`, `sns:ListTopics`) on `Resource: *` | These API calls list across all resources of the type and don't accept resource-level scoping. Tightening done by action set only; non-list operations stay scoped to `safe-upload-*` prefixes |
| 2026-05-15 | Alarm threshold `≥ 1 over single 5-min period`, `TreatMissingData=notBreaching` | Sensitive for a low-traffic MVP — any error should page. `notBreaching` keeps alarms in `OK` during idle periods rather than `INSUFFICIENT_DATA`. Easy to dial up once we have a real traffic baseline |
| 2026-05-15 | Ops SNS (`safe-upload-alarms`) separated from user-facing malware SNS | Different audience (oncall vs end-user), different content (CloudWatch alarm JSON vs branded user notification), different rotation/subscription model. Malware-alerts topic still deferred per `project_mvp_scope.md` |
| 2026-05-15 | 14-day Lambda log retention | Default `Never Expire` accrues unbounded CloudWatch Logs storage cost. 14 days covers incident retrospectives without paying for indefinite history; integration with longer-term analytics (if needed) would be via log-group → S3 export rather than infinite retention |
| 2026-05-16 | Full `Server`/`Handler` struct refactor for testability | Package-global AWS clients in `lambda/internal/clients/aws.go` made handlers untestable without standing up real AWS. Refactored to interfaces + injected `Config`. Handlers become methods on a struct; tests pass mock clients. Trade-off: slightly more boilerplate in `main()` for the bootstrap path — worth it for the test surface |
| 2026-05-16 | Hand-written mocks over generated (`moq`/`mockery`) | 17 tests across 2 packages; mocks are <50 LOC per file using `func` fields. Generated mocks would add a dep + a `go generate` step for marginal benefit at this scale. Revisit if surface grows |
| 2026-05-16 | Unit tests in `package main` (white-box) | Same package as code under test; can read package-level constants like `chunkSize` and unexported types like `Server`. For a single-binary lambda this is more ergonomic than the `_test` external-package pattern |
| 2026-05-16 | `make test-unit` inserted in `ci-checks` between `lint` and `build` | Tests run on every commit (pre-commit hook), every PR (ci.yml), every deploy (deploy.yml). Single source of truth — no drift between local and CI |
| 2026-05-16 | $15/month AWS Budget over CloudWatch billing alarm | Budgets are purpose-built for spend tracking (free up to 2 budgets/account), support forecast notifications natively, and emit directly to email without SNS plumbing. CloudWatch billing alarms are us-east-1-only and require enabling Billing Alerts as a separate account-level toggle |
| 2026-05-16 | Budget delivery via direct email, not SNS | One less integration to learn; Budgets has native email subscribers. Trade-off: can't fan out to multiple channels (Slack, PagerDuty) without re-routing through SNS later |
| 2026-05-16 | Budget thresholds 50% actual / 80% forecast / 100% actual | Forecast in the middle so a projected overrun fires before the actual money lands; 50% actual catches sudden mid-month spikes (e.g. a runaway loop); 100% actual is the hard "you're over" line. All on a single $15 budget covering all account spend (no service filters) |
| 2026-05-16 | AWS Budgets IAM has only `ModifyBudget` + `ViewBudget` | The Budgets service is old; IAM-side actions are coarse (any write = `ModifyBudget`, any read = `ViewBudget`). Fine-grained operations like `CreateBudget`/`UpdateNotification` exist as API operations but not as IAM actions. Trying to use them in a policy throws "Invalid Action: ... does not exist" in the validator |
| 2026-05-22 | Keep Chi monolith for now; document split triggers | The `{proxy+}` API routes share `safe-upload-create-file`, so concurrency, cold starts, memory, timeout, logs, metrics, alarms, deploys, and IAM are coupled. Splitting into route-specific API Lambdas is a future option only when measured contention, debugging pain, or endpoint-specific tuning/permission needs justify the extra API Gateway, IAM, and deploy complexity |
| 2026-05-24 | Added repo-local SDLC skills instead of global assistant-only guidance | Planning, release/rollback, operational readiness, and security-gate behavior now lives in the repo alongside existing skills, so Codex/Claude-style agents can share project-specific delivery expectations without relying on private global config |
| 2026-05-24 | Added read-only AWS drift verifier outside `ci-checks` | Live AWS state matters, but PR CI must remain runnable without cloud credentials. `make verify-aws` checks deployed configuration when credentials are available without broadening the mandatory CI gate |
| 2026-05-24 | Added Dependabot and PR template as lightweight SDLC controls | Dependency updates and PR hygiene are recurring lifecycle concerns. Weekly Dependabot PRs plus an explicit PR checklist improve review quality without adding deploy permissions or runtime AWS cost |
| 2026-05-24 | Added CodeRabbit repo configuration instead of relying only on app UI defaults | CodeRabbit skips draft PRs by default, which conflicts with the repo's draft-PR workflow. Version-controlled `.coderabbit.yaml` enables free-tier draft review, keeps the bot non-blocking, skips dependency bots, and gives project-specific path guidance |
| 2026-05-24 | Made CodeRabbit CLI the primary AI-review workflow | The hosted PR app and local CLI have separate usage flows and quotas. Local CLI review is better for the agentic coding loop before push/PR and can be run with project context; it stays outside `ci-checks` because it requires local install/auth, network access, and consumes per-developer CodeRabbit quota |
| 2026-05-26 | Added CodeRabbit CLI pre-push hook | Running the local reviewer before every push catches issues before CI/PR review without sending secrets to GitHub. The hook is repo-versioned but installed locally via `make install-hooks`; bypass is explicit for emergencies or quota exhaustion |
| 2026-05-29 | Changed CodeRabbit pre-push gate to severity-based blocking | Plain review output is useful for humans but too coarse for automation. The hook now uses structured `coderabbit review --agent` output and blocks only on `critical` or `major` findings; `minor`, `trivial`, and `info` findings do not block pushes |
| 2026-05-29 | Prefer canonical `coderabbit review` command and install official skill | `cr` is only a shorthand alias. Repo automation now resolves `coderabbit` first, and the official CodeRabbit `code-review` skill is installed under `.agents/skills/` with `skills-lock.json` for reproducibility |
