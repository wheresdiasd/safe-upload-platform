---
name: safe-upload-ci-cd
description: "Work with Safe Upload local hooks, Make targets, GitHub Actions CI, OIDC deploy, smoke tests, and release gates."
version: 1.0.0
---

# Safe Upload CI/CD

Use this skill when modifying or explaining local checks, GitHub Actions, branch protection, deploy automation, OIDC, smoke tests, or release gates.

## Grounding

Read `skills/references/project-grounding.md` and `skills/references/harness-strategy.md` before changing CI/CD behavior.

## Workflow

1. Read `Makefile`, `.github/workflows/ci.yml`, `.github/workflows/deploy.yml`, and `tests/README.md`.
2. Keep `make ci-checks` as the single local and remote quality gate.
3. Preserve the PR gate on `main` and deploy only on push to `main`.
4. Keep OIDC deploy credentials short-lived and scoped to the existing deploy role.
5. Keep smoke tests black-box unless the user approves broader AWS permissions.
6. Document any change to checks, required secrets, repo variables, or branch protection.

## Guardrails

- Do not add long-lived AWS keys to GitHub.
- Do not make deploy workflows run on pull requests.
- Do not skip gitleaks, unit tests, or Lambda builds in the shared CI gate.
- Do not add CI permissions without explaining why the workflow needs them.
- If `gh auth status` fails, tell the user to re-authenticate before PR operations.
