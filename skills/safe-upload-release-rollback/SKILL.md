---
name: safe-upload-release-rollback
description: "Release Safe Upload changes safely through PR, main-branch deploy, post-deploy smoke tests, failure triage, and rollback planning."
version: 1.0.0
---

# Safe Upload Release And Rollback

Use this skill when preparing a release, merging to `main`, diagnosing a failed deploy, planning rollback, or writing release notes.

## Grounding

Read `skills/references/project-grounding.md`, `skills/references/harness-strategy.md`, `skills/references/delivery-workflow.md`, and `skills/references/sdlc-checklist.md` before release guidance.

## Release Workflow

1. Confirm the branch contains only the approved change and no unrelated dirty work.
2. Confirm local validation: targeted tests first, then `make ci-checks`.
3. Confirm PR CI is green before merge.
4. Treat merge to `main` as the deploy trigger; do not deploy from feature branches.
5. After deploy, verify Lambda update completion and deployed behavior with smoke tests.
6. If infra state matters, run read-only drift checks with `make verify-aws`.
7. Report release result, validation evidence, and residual risks.

## Rollback Workflow

1. Classify impact: broken deploy pipeline, broken Lambda behavior, security regression, or infrastructure drift.
2. Prefer revert-forward through a new PR to `main`; this preserves auditability and reuses the existing deploy path.
3. If user impact is severe, propose an emergency Lambda code update only after explicit approval.
4. Be clear that the current deploy flow updates Lambda code without publishing immutable Lambda versions, so instant version rollback is not guaranteed.
5. Run smoke and security-smoke after rollback, then document the incident and follow-up hardening.

## Guardrails

- Never bypass a failing CI gate to release.
- Never mark a PR ready when GitHub checks are failing or unknown.
- Never mutate AWS as a rollback shortcut without explicit user approval.
- Do not claim a rollback path exists unless the current pipeline actually supports it.
- Keep deploy-on-merge behavior intact.
