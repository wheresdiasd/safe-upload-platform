# Delivery Workflow

Use this workflow when shipping an approved implementation plan through a pull request.

## Required Inputs

- Explicit branch name from the user.
- Approved implementation plan.
- Base branch, defaulting to `main` unless the user explicitly says otherwise.

## Planning Phase

- Explore repo state, docs, tests, and workflows.
- Produce or refine a decision-complete plan.
- Do not edit files, switch branches, commit, push, or open pull requests.

## Execution Phase

1. Run `git status --short`; stop if unrelated dirty changes would be affected.
2. Run `gh auth status`; if it fails, tell the user to run `gh auth login -h github.com`.
3. Run `git fetch origin`.
4. Create or switch to the explicit branch from `origin/main`.
5. Implement only the approved plan.
6. Run targeted tests first when applicable.
7. Run `make ci-checks`; do not bypass failures.
8. Commit with a concise task-focused message.
9. Push the branch to `origin`.
10. Create a draft PR with `gh pr create --draft --base main --head <branch>`.
11. Wait for CI with `gh pr checks`.
12. Mark ready only after CI passes with `gh pr ready`.
13. Report the PR URL, validation run, and residual risks.

## Guardrails

- Never overwrite user changes.
- Never invent a branch name.
- Never bypass failing local checks.
- Never mark a PR ready if GitHub CI fails or cannot be checked.
- Never deploy directly from a feature branch.
- Keep deploy-on-merge behavior intact: push to `main` is the deployment trigger.
