---
name: safe-upload-feature-planning
description: "Plan Safe Upload changes with SDLC-quality scope, acceptance criteria, security impact, verification, rollout, rollback, and documentation."
version: 1.0.0
---

# Safe Upload Feature Planning

Use this skill when asked to plan a feature, stage, spike, refactor, hardening change, AWS change, or agentic delivery task before implementation.

## Grounding

Read `skills/references/project-grounding.md`, `skills/references/harness-strategy.md`, and `skills/references/sdlc-checklist.md` before producing the plan.

## Planning Workflow

1. State the intended outcome and the concrete user or operator value.
2. Define non-goals and scope boundaries before proposing files or services.
3. Map impacted flows: upload, scan, download, bucket policy, remediation, CI/CD, observability, docs, or cost.
4. Identify security impact: trusted identity source, secrets, IAM permissions, data exposure, and failure modes.
5. Define acceptance criteria that can be proven by unit tests, smoke tests, read-only AWS checks, or docs review.
6. Choose the smallest verification harness that proves the change without expanding CI or AWS permissions unnecessarily.
7. Include rollout, rollback, documentation updates, and residual risks.

## Output Shape

- **Summary**: one paragraph with outcome and scope.
- **Plan**: ordered implementation steps with affected files or AWS services.
- **Acceptance Criteria**: observable pass/fail criteria.
- **Validation**: exact local, smoke, or read-only AWS commands.
- **Risks**: security, cost, operational, and learning tradeoffs.
- **Decision Needed**: only include if implementation would mutate AWS, broaden IAM, or change product scope.

## Guardrails

- Do not implement while the user is still asking for a plan.
- Do not treat Cognito, CloudFront, or IaC migration as incidental follow-ups; they change scope.
- Do not recommend write-capable AWS automation before manual understanding or explicit approval.
- Do not claim live AWS state from repo files; use read-only AWS CLI checks when live state matters.
- Keep plans decision-complete, not vague task lists.
