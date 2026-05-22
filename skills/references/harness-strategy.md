# Harness Strategy

Use the smallest harness that proves the change.

## Local Gate

`make ci-checks` is the shared local and CI quality gate. It runs formatting checks, `go vet`, unit tests, Lambda builds, and gitleaks.

Use targeted Go tests first when changing Lambda behavior:

```bash
cd lambda && go test ./cmd/create-file
cd lambda && go test ./cmd/update-file
```

Then run:

```bash
make ci-checks
```

## Deployed API Checks

Use smoke tests only when the deployed API environment variables are available:

```bash
export SAFE_UPLOAD_URL=https://<rest-api-id>.execute-api.<region>.amazonaws.com/<stage>
export SAFE_UPLOAD_KEY=<api-key-value>
make smoke
make security-smoke
```

`security-smoke.sh` is intentionally black-box. It proves the public API never returns a clean download for EICAR, but it cannot fully distinguish "scan still pending" from "scan remediated and deleted" without an out-of-band DynamoDB read.

## AWS Drift Checks

Prefer read-only AWS CLI commands for live-state verification. Do not infer deployed state from repo JSON alone.

Good future harness direction: add read-only verification scripts for bucket policy, GuardDuty protection plan, EventBridge rules, Lambda env vars, API Gateway usage plan, CloudWatch alarms, and budget configuration.

## Documentation Checks

When changing project guidance, confirm:

- `CLAUDE.md` remains untouched unless the user explicitly asks to edit Claude files.
- `AGENTS.md` carries the Codex-facing equivalent of shared project guidance.
- Skill references stay neutral and usable by both Claude and Codex.
- `git diff --check` passes.
- `gitleaks detect --source . --no-banner --redact` passes before commit readiness.
