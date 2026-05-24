# Safe Upload Repo Skills

These are repo-local operating guides for the Safe Upload Platform. They are written to be usable by both Claude and Codex, but they are not a Claude plugin and they are not installed into the global Codex skills directory.

To use one, open the relevant `SKILL.md` and follow it as project-specific guidance.

## Grounding Map

- Claude uses `CLAUDE.md` and local `.claude/` files.
- Codex uses `AGENTS.md`.
- Shared skill context lives under `skills/references/`.
- Skill files should stay lean and link to shared references instead of duplicating project grounding.

Do not edit Claude files while maintaining Codex grounding. If Claude guidance needs a Codex counterpart, add the equivalent information to `AGENTS.md`.

## Reference Model

Each skill follows progressive disclosure:

1. Frontmatter tells an assistant when the skill applies.
2. `SKILL.md` provides the specific workflow and guardrails.
3. Shared references provide project grounding, harness strategy, and delivery mechanics when needed.

## Skills

| Skill | Purpose |
| --- | --- |
| `safe-upload-architecture-review` | Review architecture, boundaries, tradeoffs, and stage position. |
| `safe-upload-aws-walkthrough` | Walk through manual AWS setup in the project learning style. |
| `safe-upload-lambda-development` | Implement and test Go Lambda behavior consistently. |
| `safe-upload-security-review` | Review security assumptions and failure modes. |
| `safe-upload-security-gates` | Design and evolve automated security checks and CI policy. |
| `safe-upload-ci-cd` | Work with hooks, GitHub Actions, OIDC deploy, and checks. |
| `safe-upload-runbook` | Debug operational failures across API, Lambda, S3, GuardDuty, and DynamoDB. |
| `safe-upload-doc-maintenance` | Keep README, agent guides, infra docs, and decisions aligned. |
| `safe-upload-feature-planning` | Plan changes with scope, acceptance criteria, validation, rollout, and rollback. |
| `safe-upload-code-delivery` | Ship an approved plan through branch, validation, draft PR, CI, and ready-for-review. |
| `safe-upload-release-rollback` | Release through main-branch deploy and plan safe rollback. |
| `safe-upload-operational-readiness` | Assess SLIs, alarms, runbooks, incidents, cost, and drift checks. |
