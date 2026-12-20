+++
name = "follow-up-to-pr"
description = "Declarative follow-up Issue workflow: Droid implements/tests/commits in a dedicated Issue worktree, backed by tech-lead, reviewer gates, and coordinator delivery"
default_mode = "fleet"
slot_director = "director"
slot_commander = "commander"
slot_coder = "droid-coder"
slot_tech_lead = "tech-lead"
slot_reviewer = "reviewer"
slot_coordinator = "coordinator"
gate_push = ["reviewer:pass"]
+++

# follow-up-to-pr

Invariant: **1 follow-up Issue = 1 Issue base branch/worktree = 1 PR** (no Design Doc or multi-WI OpenSpec split).

## Pipeline

- **Entry (`F0`, `director` in root)**: verify clear In-Scope / Out-of-Scope & `Done when` -> select starting commit -> **create Issue base branch (`feat/<N>-<slug>` or `fix/<N>-<slug>`) + dedicated worktree** -> spawn `commander` inside it.
- **Execution (`F1`–`F4`, `commander` in Issue worktree)**: plan-first `droid-coder` -> optional `tech_lead` -> `reviewer` PASS -> `coordinator` push, PR (`Closes #N`), CI/bot triage, and `Human`-authorized merge.
- **Exit (`Cleanup`, `director` in root)**: record deferred follow-ups -> `pdk close` -> `Human`-authorized `wt remove` -> `git pull --ff-only`.

## Stage F0 Launch Command (`director` in Root)

```bash
pdk spawn --branch "feat/<N>-<slug>" --create \
  --workflow follow-up-to-pr --slot commander \
  --ref "gh:<owner>/<repo>#<N>" --purpose "Issue #<N> Commander" \
  --task "<Issue #N, starting commit, and explicit Human authorizations>"
```

## Topology (Spawn & Routing)

- `Human` <-> `director` (root)
- `director` -> `commander` (`F0`, 1 per follow-up Issue)
- `commander` -> `coder` (`F1` / fix), `tech_lead` (`F2`, on demand), `reviewer` (`F3` / fix gates), `coordinator` (`F4`)
- `coordinator` triage:
  - false positive -> reply with evidence & resolve directly
  - simple bug -> `coder` -> `reviewer` PASS -> `coordinator` (`gate push` -> push)
  - tech / spec trade-off -> `tech_lead` (and `coder` + `reviewer` if change needed)
  - scope / merge / destructive -> `director` -> `Human`

## Workspace & Role Matrix

| Role | Workspace | Branch | Lifecycle | Owns | Forbidden |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `Human` | — | — | — | Plan / `blocked` approvals, `gh pr merge` / `wt remove` authorization | — |
| `director` | root checkout | orchestration only | session | Human I/F, `F0` dispatch, multi-Issue oversight, `Cleanup` | Impl, PR delivery, using `main` as impl base |
| `commander` | dedicated Issue WT | Issue branch | issue | `F1`–`F4`, `--run <run_id>` | Direct source edits, working on `main` / root |
| `coder` (`droid-coder`) | Issue WT (dedicated tab) | Issue branch | issue (until PR settles) | Plan (`--use-spec`), impl, regression tests, `mise run ci`, local commit | Out-of-scope edits, `git push`, PR/merge, `wt remove` |
| `tech_lead` | Issue WT (dedicated tab) | Issue branch | on demand | Minimal technical / spec trade-off decisions with `file:line` evidence | File edits, scope expansion |
| `reviewer` | Issue WT (dedicated tab) | Issue branch | gate (close on PASS) | Independent PASS/FAIL on `<start>..HEAD` + `pdk verdict record` | Any file/git/PR mutation |
| `coordinator` | Issue WT (dedicated tab) | Issue branch | pr (push -> merge) | `gate push`, push, PR (`Closes #N`), CI/bot watch, triage, authorized merge | Source/spec edits, unapproved merge |

## Stage State Machine

| Stage | Owner | Workspace | Entry | Exit / Gate | Next |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `F0` | `director` | root | Follow-up Issue `#N` has clear scope & `Done when` | Confirm starting commit -> create Issue branch+WT + spawn `commander` -> capture `run_id` | `F1` |
| `F1` | `commander` -> `coder` (`droid-coder`) | Issue WT | `F0` handoff (`--run <run_id>`) | Plan approved -> impl + regression tests + `mise run ci` + clean local commit | `F3` (or `F2` if trade-off) |
| `F2` | `commander` -> `tech_lead` (optional) | Issue WT | Plan/review trade-off or ambiguity | Locked minimal decision with `file:line` evidence | `F1` / `F3` |
| `F3` | `commander` -> `reviewer` | Issue WT | Local commit SHA | `reviewer` PASS (`pdk verdict record --sha <sha> --result pass --target final`) -> close `reviewer` | `F4` |
| `F4` | `coordinator` | Issue WT | `gate push` exit `0` | Push + PR (`Closes #N`) -> `mergeable == MERGEABLE`, CI green, all AI bots settled, 0 unresolved threads -> `Human`-authorized `gh pr merge` | `Cleanup` |
| `Cleanup` | `director` | root | PR merged | Defer out-of-scope notes -> `pdk close` -> `Human`-authorized `wt remove` -> `git pull --ff-only` | done |

## Hard Rules (MUST / MUST NOT)

- **MUST** stay strictly within the follow-up Issue scope; defer unrelated findings to new Issues.
- **MUST NOT** push any unreviewed commit; every fix commit produces a new SHA that **MUST** pass `reviewer` PASS and `pdk gate check --gate push` exit `0` before `git push`.
- **MUST** verify handoff precondition before prompting downstream roles: upstream settled (`idle`/`done`) + `herdr agent read` + on-disk files / `git diff` / exact SHA match.
- **MUST NOT** auto-approve `blocked` prompts (surface `--source visible` to `Human`); **MUST NOT** run `gh pr merge` or `wt remove` without explicit `Human` authorization.
- **Approval observation**: After `Human` resolves a `blocked` prompt, record once via `pdk approval record [--repo-context] --json < payload.json` (closed enums only; leave unconfirmed fields `"unknown"` without follow-up questions; never put raw commands/paths/dialog text in CLI args, records, or Memory; surface failures visibly without blind retries).

## for: director

- **Workspace**: Root checkout only. Verify Issue `#N` scope/`Done when`, confirm starting commit, and launch `commander` via `pdk spawn --branch ... --create --workflow follow-up-to-pr --slot commander ...`.
- **Exit**: After PR merge, run `Cleanup` (`pdk close`, `Human`-authorized `wt remove`, `git pull --ff-only`).

## for: commander

- **Workspace**: This dedicated Issue worktree. Never edit source code yourself and never work on `main` / root.
- **Run ID**: Pass `--workflow follow-up-to-pr --run <run_id>` on every child spawn (`pdk context --json` or first spawn).
- **Lifecycle**: Close `reviewer` after PASS; keep `coder` alive until PR threads settle and `coordinator` alive through merge.

## for: coder

- **Workflow**: Start in spec/plan mode (`--use-spec`); surface open behavioral choices or wait for `tech_lead` rather than guessing.
- **Output**: Implement fix + regression tests, run `mise run ci`, create a clean local commit, and report SHA, changed files, and test results. Never push, open PRs, merge, or remove worktrees.

## for: tech_lead

- **Scope**: Read-only. Lock minimal, repo-consistent technical decisions with `file:line` evidence; do not expand Issue scope.

## for: reviewer

- **Scope**: Read-only. Review `<start>..HEAD`, regression tests, and Issue `Done when` criteria; cite `file:line` and concrete fix guidance for every finding.
- **Command**: Record every verdict with `pdk verdict record --sha <sha> --result pass|fail --target final --summary "..."`.

## for: coordinator

- **Pre-push**: Verify `pdk gate check --run <run_id> --sha HEAD --workflow follow-up-to-pr --gate push` exits `0`.
- **Delivery**: Push, open PR (`Closes #N`), verify `mergeable == MERGEABLE`, GitHub Actions `ci` passed, all AI bots settled, and 0 unresolved threads; verify bot claims against source code before routing.
- **Merge**: Execute `gh pr merge` only with explicit `Human` authorization.
