---
name: safe-upload-aws-walkthrough
description: "Guide manual AWS setup for the Safe Upload Platform with practical explanations, verification steps, costs, and gotchas."
version: 1.0.0
---

# Safe Upload AWS Walkthrough

Use this skill when introducing, configuring, verifying, or explaining an AWS service for this project.

## Grounding

Read `skills/references/project-grounding.md` and `skills/references/harness-strategy.md` before explaining or changing AWS setup.

## Walkthrough Shape

1. Explain what the service is and why this platform needs it.
2. State the recommended AWS best-practice path and the tradeoff against faster shortcuts.
3. List prerequisites, required permissions, and expected learning or dev cost.
4. Provide console steps first when they improve understanding, then CLI commands for repeatability.
5. Include verification commands and expected outputs.
6. Add common gotchas and rollback or cleanup notes when relevant.
7. Update project docs and the tracker when the service status changes.

## Guardrails

- Explain before running any AWS command.
- Prefer least privilege, MFA, temporary credentials, and scoped roles.
- Do not use root credentials for daily work.
- Do not mutate AWS resources without clear user approval.
- If live state matters, verify it with read-only AWS CLI commands before advising changes.
