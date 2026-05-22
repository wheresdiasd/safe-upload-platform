---
name: safe-upload-doc-maintenance
description: "Keep Safe Upload README, agent guides, infra notes, decisions, and testing documentation consistent with code and AWS state."
version: 1.0.0
---

# Safe Upload Documentation Maintenance

Use this skill when updating project docs, stage notes, decision logs, service trackers, setup guides, or runbooks.

## Grounding

Read `skills/references/project-grounding.md` and `skills/references/harness-strategy.md` before maintaining project documentation.

## Maintenance Workflow

1. Find the implementation or deployed-state evidence before changing docs.
2. Update the service tracker, current stage, and decision log when project status changes.
3. Keep README sections aligned with `Makefile`, workflows, tests, and infra docs.
4. Mark deferred items explicitly and explain why they are deferred.
5. Preserve the learning style: explain why a tool or service exists before setup steps.
6. Mention cost implications when adding or recommending AWS services.

## Guardrails

- Do not let docs claim a feature is done unless code, tests, or live AWS state support it.
- Do not edit `CLAUDE.md` or `.claude/` when creating Codex-facing equivalents.
- Do not remove historical decisions just because the current choice changed; add a new decision.
- Do not expose account IDs, API keys, presigned URLs, or credentials.
- Keep docs concise enough to remain maintainable.
