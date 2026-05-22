---
name: safe-upload-lambda-development
description: "Implement and test Safe Upload Go Lambda behavior using the repo's handler, client injection, and status-transition patterns."
version: 1.0.0
---

# Safe Upload Lambda Development

Use this skill when changing `safe-upload-create-file`, `safe-upload-update-file`, Lambda client interfaces, file status transitions, or related tests.

## Grounding

Read `skills/references/project-grounding.md` and `skills/references/harness-strategy.md` before changing Lambda behavior.

## Development Workflow

1. Read the relevant handler, model, client interface, and tests before editing.
2. Preserve dependency injection through `clients.Config`, `Server`, and `Handler`.
3. Keep AWS SDK calls behind narrow interfaces in `lambda/internal/clients`.
4. Update unit tests with hand-written mocks for handler behavior.
5. Run targeted Go tests for changed packages, then `make ci-checks`.
6. Use smoke tests only for deployed end-to-end behavior.

## Guardrails

- Do not reintroduce package-global AWS clients.
- Do not trust client-provided identity; use API Gateway context identity.
- Keep status transitions explicit: upload pending, scan pending, clean, infected, deleted.
- Preserve infected-file remediation: delete the S3 object version and keep the DynamoDB audit row.
- Keep Lambda changes small enough that CI and smoke tests clearly map to the behavior changed.
