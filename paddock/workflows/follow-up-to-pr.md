+++
name = "follow-up-to-pr"
description = "Follow-up Issue workflow: Droid owns implementation/testing/local commit, backed by tech-lead for design decisions, reviewer for PASS/FAIL gates, and coordinator for PR delivery"
default_mode = "fleet"
slot_commander = "commander"
slot_coder = "droid-coder"
slot_tech_lead = "tech-lead"
slot_reviewer = "reviewer"
slot_coordinator = "coordinator"
+++

# follow-up-to-pr — Commander Overview

Lightweight workflow for `follow-up`-labeled Issues (review nits, hardening fixes, and deferred follow-ups with clear In-Scope / Out-of-Scope boundaries that do not require a full Design Doc or multi-WI OpenSpec split). **1 follow-up Issue = 1 branch/worktree = 1 PR.**

Recommended launch pattern (dedicated worktree workspace per follow-up Issue):
1. Spawn `commander` (or `coder` directly when orchestrated from root) in a new worktree workspace via `--branch <branch> --create`:
   `pdk spawn --branch <branch> --create --workflow follow-up-to-pr --slot commander --ref "gh:<owner>/<repo>#<N>" --purpose "Issue #<N> Commander" --task "<self-contained task>"`
2. Capture `run_id` from the first spawn and spawn `coder` (`droid-coder`, `--use-spec` plan-first) plus `tech_lead` / `reviewer` / `coordinator` into the same worktree workspace with `--run <run_id>` (keeping the root workspace uncluttered and every role grouped under `pdk list --run <run_id>`).

## Stages

1. **F1 — coder (`droid-coder`)**: Starts in spec/plan mode (`--use-spec`) inside the dedicated worktree. Inspects the Issue and codebase, proposes a concrete plan, and after plan approval (or `tech_lead` alignment if ambiguous) implements the fix and regression tests, runs `mise run ci`, and creates a clean local commit.
2. **F2 — tech_lead (`tech-lead`, on demand)**: Invoked by the Commander when a plan or review raises a technical/UX trade-off (e.g., escaping semantics, spec boundaries) so `coder` and `reviewer` share one locked contract.
3. **F3 — reviewer (`reviewer`)**: Reviews `main..HEAD` against the Issue scope, edge cases, and test coverage, emitting an explicit PASS or FAIL verdict bound to the commit SHA. FAIL or accepted nits loop back to `coder` and re-enter `reviewer`.
4. **F4 — coordinator (`coordinator`)**: After reviewer PASS, pushes the branch, opens the PR (`Closes #N`), monitors CI and AI bot reviews, routes valid findings back through `coder` + `reviewer` (or `tech_lead` for trade-offs), and merges only with explicit human authorization.

## Guardrails (all slots)

- Keep changes strictly within the follow-up Issue scope; defer unrelated findings to new Issues.
- No unreviewed commit is pushed: every commit (including review-fix commits) requires a `reviewer` PASS.
- Never auto-approve `blocked` prompts — surface them to the human.
- `git push` outside coordinator delivery, `gh pr merge`, and worktree cleanup require explicit human authorization.

## for: commander

- Orchestrate Stages F1 -> F4 inside this dedicated worktree workspace; do not edit source code directly.
- Spawn `coder` (`droid-coder`), `tech_lead` (on demand), `reviewer`, and `coordinator` under the same `--workflow follow-up-to-pr --run <run_id>`.
- Close gate-scoped `reviewer` panes after PASS; keep `coder` alive until PR review threads settle.
- Never approve `blocked` prompts or authorize `gh pr merge` / worktree cleanup without explicit human approval.

## for: coder

- Work exclusively inside the assigned branch/worktree.
- Inspect the relevant code and tests first; if the Issue leaves a behavioral decision open, surface concrete options or wait for `tech_lead` guidance rather than guessing silently.
- Implement the fix + regression tests, run `mise run ci`, and create a clean local git commit.
- Never run `git push`, `gh pr`, merge, or worktree removal. Report commit SHA, changed files, test results, and any open questions.

## for: tech_lead

- Strictly read-only: evaluate technical trade-offs and lock clear, minimal decisions for the follow-up Issue with file:line evidence.
- Keep decisions consistent with existing repository conventions and specs; do not expand scope beyond the Issue.

## for: reviewer

- Strictly read-only: review the diff (`main..HEAD`), regression tests, and Issue acceptance criteria, then emit PASS or FAIL bound to the commit SHA.
- Cite exact file paths, line numbers, and concrete reproduction/fix guidance for every finding.

## for: coordinator

- Delivery only (no source edits): push after reviewer PASS, open the PR referencing `Closes #N`, verify `mergeable == MERGEABLE` (not `CONFLICTING`/`DIRTY`) and that GitHub Actions `ci` actually ran and passed alongside AI bot reviews, verify every bot claim against source code before acting, and merge only when authorized and 0 unresolved threads remain.
