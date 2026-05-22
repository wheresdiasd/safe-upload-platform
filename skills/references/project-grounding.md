# Project Grounding

This repository supports both Claude and Codex assistants without making either tool's private files canonical for the other.

## Agent-Specific Entry Points

- Claude grounding lives in `CLAUDE.md` and local `.claude/` files.
- Codex grounding lives in `AGENTS.md`.
- Do not edit `CLAUDE.md`, `.claude/settings.local.json`, or files under `~/.claude` when updating Codex-facing grounding.
- When Claude guidance needs a Codex equivalent, copy the project meaning into `AGENTS.md` and change only agent-specific wording such as "Claude" to "Codex".

## Shared Project Truth

Use this order when grounding work:

1. Project guidance: `CLAUDE.md` for Claude, `AGENTS.md` for Codex, plus `README.md`.
2. Implementation truth: `Makefile`, Lambda code, tests, and GitHub Actions workflows.
3. Infra-as-data: JSON and Markdown under `infra/`.
4. Deployed state: read-only AWS CLI output when live infrastructure matters.

Repo files describe intended or historical state. AWS CLI output confirms deployed state.

## Current Project Shape

- Core flow: API Gateway creates upload records and presigned URLs, S3 stores uploads, GuardDuty scans objects, EventBridge routes scan results, Lambda updates DynamoDB and deletes infected object versions.
- Current stage: Stage 7, with Tier 2 unit tests and a monthly budget guardrail complete.
- CI/CD: PRs to `main` run `make ci-checks`; pushes to `main` deploy Lambda code and run smoke tests.
- Security posture: public S3 access is blocked, downloads require clean GuardDuty tags, API key IDs are stored instead of secret values, and GitHub deploy uses OIDC rather than long-lived AWS keys.

## Scope Defaults

- SNS malware notifications are deferred as a post-MVP fast-follow.
- Cognito is outside the MVP and changes product scope.
- CloudFront is low value until WAF, custom domain, TLS, or edge controls are needed.
- SAM or broader IaC should be revisited when manual infrastructure drift becomes a real problem.
