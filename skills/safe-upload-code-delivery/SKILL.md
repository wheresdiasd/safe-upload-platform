---
name: safe-upload-code-delivery
description: "Ship an approved Safe Upload implementation plan through explicit branch creation, local validation, draft PR, CI checks, and ready-for-review."
version: 1.0.0
---

# Safe Upload Code Delivery

Use this skill when the user asks to implement an approved plan and deliver it through a pull request.

## Grounding

Read `skills/references/project-grounding.md`, `skills/references/harness-strategy.md`, and `skills/references/delivery-workflow.md` before shipping code.

## Required Inputs

Follow the required inputs in `skills/references/delivery-workflow.md`.

## Planning Phase

Follow the planning phase in `skills/references/delivery-workflow.md`.

## Execution Phase

Follow the execution phase in `skills/references/delivery-workflow.md`.

## Guardrails

- Never overwrite user changes.
- Never invent a branch name; the user must provide it.
- Never bypass failing local checks.
- Never mark a PR ready if GitHub CI fails or cannot be checked.
- Never deploy directly from the feature branch.
- Keep deploy-on-merge behavior intact: push to `main` is the deployment trigger.
