# SDLC Checklist

Use this checklist when planning, reviewing, releasing, or operating Safe Upload changes.

## Intake

- State the user-visible outcome in one sentence.
- Name explicit non-goals so scope does not drift into Cognito, CloudFront, or IaC unless chosen deliberately.
- Identify impacted flows: upload, scan, download, policy enforcement, remediation, observability, CI/CD, or documentation.
- Classify data and trust boundaries touched by the change.

## Design

- Define acceptance criteria that can be verified by tests, smoke checks, read-only AWS checks, or documentation review.
- Capture IAM, API Gateway, S3, DynamoDB, EventBridge, GuardDuty, CloudWatch, and cost impact.
- Prefer the smallest reversible change that proves the learning goal.
- Record material tradeoffs in `AGENTS.md` and user-facing docs when the decision changes project direction.

## Implementation

- Preserve dependency injection and narrow AWS interfaces in Lambda code.
- Keep `make ci-checks` as the shared local and remote quality gate.
- Add or update unit tests for handler behavior changes.
- Do not mutate AWS resources from scripts unless the user explicitly asks for an apply step.

## Verification

- Run the smallest local harness first, then the broader gate.
- Use smoke tests only against deployed behavior with `SAFE_UPLOAD_URL` and `SAFE_UPLOAD_KEY`.
- Use `make verify-aws` for read-only deployed-state drift checks when live AWS configuration matters.
- Keep secrets, API keys, presigned URLs, and account-specific values out of logs and final summaries.

## Release

- Ship through PR to `main`; deploy remains push-to-main only.
- Confirm CI before merge and smoke tests after deploy.
- If deploy fails, prefer revert-forward through `main` unless the user approves an emergency Lambda update.
- Document residual risks and any manual verification the automation cannot prove.

## Operate

- Tie every alarm or dashboard to a concrete response path.
- Keep log retention bounded unless a longer retention requirement is explicit.
- Revisit budgets and throttles after real traffic data exists.
- Convert repeated manual checks into documented, read-only harnesses before automating writes.
