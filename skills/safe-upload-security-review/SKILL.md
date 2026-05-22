---
name: safe-upload-security-review
description: "Review Safe Upload security controls, trust boundaries, secret handling, malware remediation, and failure modes."
version: 1.0.0
---

# Safe Upload Security Review

Use this skill when reviewing upload/download safety, IAM scope, GuardDuty behavior, API key handling, secrets, or CI/CD security.

## Grounding

Read `skills/references/project-grounding.md` and `skills/references/harness-strategy.md` before reviewing security posture.

## Review Workflow

1. Identify assets, principals, trust boundaries, and data flows.
2. Check S3 public access, encryption, bucket policy, presigned URL behavior, and GuardDuty tag assumptions.
3. Check Lambda IAM permissions, GitHub OIDC trust, deploy role permissions, and API Gateway usage limits.
4. Check secret exposure risks in repo, logs, env vars, tests, and GitHub Actions.
5. Review malware remediation and failure handling for clean, threat, unknown, and delayed scan results.
6. Recommend fixes ordered by exploitability, blast radius, and implementation cost.

## Guardrails

- Findings lead; summaries come after issues.
- Do not claim a policy is active unless live AWS state is verified or the user provided evidence.
- Treat API key values as secrets; persist only stable non-secret identifiers.
- Never suggest storing infected file bytes unless forensics becomes an explicit requirement.
- Do not broaden IAM permissions unless the concrete workflow requires it.
