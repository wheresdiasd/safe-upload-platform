---
name: safe-upload-security-gates
description: "Design and evolve Safe Upload security gates for vulnerabilities, dependency hygiene, action hardening, secrets, and CI policy."
version: 1.0.0
---

# Safe Upload Security Gates

Use this skill when adding or reviewing automated security checks such as secret scanning, Go vulnerability scanning, static analysis, dependency review, GitHub Actions hardening, or branch protection.

## Grounding

Read `skills/references/project-grounding.md`, `skills/references/harness-strategy.md`, `skills/references/sdlc-checklist.md`, and `skills/safe-upload-security-review/SKILL.md` before changing security gates.

## Gate Design Workflow

1. Define the risk the gate catches and where it belongs: pre-commit, `make ci-checks`, PR-only, scheduled, or release-only.
2. Prefer deterministic local gates for `make ci-checks`; avoid network-dependent tools in pre-commit unless the dependency is already installed and documented.
3. Baseline expected findings before making a noisy gate required.
4. Pin tool versions in CI and document local install commands.
5. Keep GitHub permissions least-privilege for every workflow.
6. Fail closed for secret leakage and known exploitable vulnerabilities; warn or stage adoption for noisy style-only checks.
7. Document false-positive handling and owner response expectations.

## Guardrails

- Do not remove `gitleaks` from `make ci-checks`.
- Do not add long-lived AWS credentials to CI.
- Do not broaden workflow permissions without naming the exact action that requires them.
- Do not make deploy workflows run on pull requests.
- Do not add a required gate that cannot run reliably on a fresh clone.
