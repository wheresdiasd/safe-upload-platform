---
name: safe-upload-runbook
description: "Debug Safe Upload operational issues across API Gateway, Lambda, S3, GuardDuty, EventBridge, DynamoDB, and CloudWatch."
version: 1.0.0
---

# Safe Upload Runbook

Use this skill when diagnosing failed uploads, stuck scans, unexpected `409` or `403` responses, remediation failures, alarms, or deploy issues.

## Grounding

Read `skills/references/project-grounding.md` and `skills/references/harness-strategy.md` before diagnosing operational issues.

## Triage Workflow

1. Classify the symptom by API status, file status, Lambda name, alarm name, or file ID.
2. Reproduce with the narrowest safe harness: unit test, local build, smoke test, or read-only AWS check.
3. Trace the request path: API Gateway, create Lambda, S3 multipart upload, complete upload, GuardDuty, EventBridge, update Lambda, DynamoDB.
4. Inspect CloudWatch logs and alarms for the relevant Lambda or API time window.
5. Compare live resource state with repo infra files only after confirming which resource is involved.
6. Report likely cause, evidence, fix path, and verification command.

## Guardrails

- Prefer read-only AWS commands during diagnosis.
- Do not mutate production resources as a debugging shortcut.
- Do not assume `409` means only one thing; pending scan, infected, and deleted are intentionally blocked from download.
- Keep API keys and presigned URLs out of logs and final summaries.
- When a smoke test cannot distinguish states, call out the black-box limitation.
