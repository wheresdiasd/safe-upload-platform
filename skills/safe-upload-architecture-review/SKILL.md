---
name: safe-upload-architecture-review
description: "Review the Safe Upload Platform architecture, stage position, trust boundaries, tradeoffs, and next-stage options."
version: 1.0.0
---

# Safe Upload Architecture Review

Use this skill when asked where the project sits, whether the architecture is sound, what to build next, or how services fit together.

## Grounding

Read `skills/references/project-grounding.md` and `skills/references/harness-strategy.md` before making architecture claims.

## Review Workflow

1. Identify the current stage from the active agent guide, recent commits, and CI/deploy files.
2. Map the upload, scan, download, policy, and remediation paths.
3. Separate implemented behavior from pending services and intentional non-goals.
4. Call out drift between docs, code, tests, and deployed-state assumptions.
5. Recommend next steps by value, risk, cost, and learning benefit.

## Guardrails

- Lead with material risks and stale assumptions.
- Do not recommend CloudFront unless WAF, custom domain, TLS, or edge controls are part of the goal.
- Do not treat Cognito as a small follow-up; it changes product scope.
- Do not claim an AWS resource exists unless verified through AWS CLI or already provided by the user.
