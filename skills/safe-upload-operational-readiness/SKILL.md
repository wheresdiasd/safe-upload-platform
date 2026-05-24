---
name: safe-upload-operational-readiness
description: "Assess Safe Upload operational readiness across SLIs, alarms, dashboards, runbooks, incidents, cost controls, and drift checks."
version: 1.0.0
---

# Safe Upload Operational Readiness

Use this skill when asked about production readiness, operational gaps, incidents, alarms, dashboards, SLOs, cost controls, or ongoing maintenance.

## Grounding

Read `skills/references/project-grounding.md`, `skills/references/harness-strategy.md`, `skills/references/sdlc-checklist.md`, and `skills/safe-upload-runbook/SKILL.md` before assessing operations.

## Readiness Workflow

1. Define the operator goal: detect, diagnose, mitigate, recover, or prevent.
2. Map the flow involved: API Gateway, Lambda, S3, GuardDuty, EventBridge, DynamoDB, CloudWatch, SNS, budget, or GitHub Actions.
3. Check whether each alarm has a response path and each dashboard answers a concrete question.
4. Identify SLIs worth tracking: upload initiation success, complete-upload success, scan latency, clean-download success, blocked infected downloads, Lambda errors, API 5xx, DynamoDB throttles, and cost.
5. Confirm runbook coverage for the likely failures: API key issues, presigned URL expiry, stuck scan, missing GuardDuty tag, EventBridge miss, remediation failure, and deploy failure.
6. Prefer read-only verification before proposing changes.
7. Convert repeated manual checks into scripts or docs only after the workflow is understood.

## Guardrails

- Do not add alarms without defining who responds and what they do.
- Do not increase log retention or metric cardinality without cost rationale.
- Do not hide black-box test limitations; state what the test cannot prove.
- Do not recommend CloudFront, WAF, Cognito, or IaC as readiness prerequisites unless the risk being solved requires them.
- Keep operational advice tied to this MVP's traffic and learning context.
