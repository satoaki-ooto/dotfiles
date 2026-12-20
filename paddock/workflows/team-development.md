+++
name = "team-development"
description = "Declarative multi-agent workflow: Phase 1 (Document -> Issue) and Phase 2 (Issue -> Base Branch -> Worktree -> PR)"
default_mode = "fleet"
slot_director = "director"
slot_commander = "commander"
slot_planner = "planner"
slot_tech_lead = "tech-lead"
slot_researcher = "researcher"
slot_coder = "coder"
slot_reviewer = "reviewer"
slot_coordinator = "coordinator"
gate_integrate = ["reviewer:pass"]
gate_push = ["reviewer:pass"]
+++

# team-development

Invariant: **1 Stage = 1 Issue = 1 Issue base branch/worktree = 1 OpenSpec Change = 1 PR**.

## Pipeline (2 Loosely-Coupled Phases)

1. **Phase 1: Document -> Issue** (`director` in root checkout)
   - `Design Doc (A1)` -> merged -> fresh context -> `Intent-only Issue with Done when (A2)`
   - **Boundary**: Issue `#N` is the handoff contract. Drop prior chat context here; never create implementation branches in Phase 1.
2. **Phase 2: Issue -> Base Branch -> Worktree -> PR** (isolated per Issue; multiple Issues run in parallel)
   - **Entry (`B0`, `director` in root)**: verify `Done when` -> select starting commit -> **create Issue base branch (`feat/<N>-<slug>`) + dedicated worktree** -> spawn one `commander` inside it.
   - **Execution (`B1`–`B3`, `commander` in Issue worktree)**: autonomously orchestrate `fleet` (default, gated) or `swarm` workers as needed — OpenSpec commit on Issue base branch -> per-WI branches/worktrees from exact spec SHA -> integrate + archive -> PR -> merge.
   - **Exit (`Cleanup`, `director` in root)**: record follow-ups -> `pdk close` -> authorized `wt remove` -> `git pull --ff-only`.

## Stage B0 Launch Command (Phase 2 Entry — `director` in Root)

```bash
pdk spawn --branch "feat/<N>-<slug>" --create \
  --workflow team-development --slot commander \
  --ref "gh:<owner>/<repo>#<N>" --purpose "Issue #<N> Commander" \
  --task "<Issue #N, starting commit, and explicit Human authorizations>"
```

## Topology (Spawn & Routing)

- `Human` <-> `director` (root; 1 `director` oversees N parallel `commander`s)
- `director` -> `planner` (Phase 1), `commander` (Phase 2 `B0`, 1 per Issue), `coordinator` (`A1` PR)
- `commander` -> `planner` (`B1`), `tech_lead` (`B1`–`B3`), `coder` (`B2` / fix), `reviewer` (gates), `coordinator` (`B3`) via `fleet` / `swarm`
- `tech_lead` -> `researcher` (1 question = 1 `/ask`)
- `coordinator` triage:
  - false positive -> reply with evidence & resolve directly
  - simple bug -> `coder` -> `reviewer` PASS -> `commander` (`git merge --ff-only <sha>`) -> `coordinator` (`gate push` -> push)
  - tech / spec trade-off -> `tech_lead` (and `coder` + `reviewer` if change needed)
  - scope / merge / destructive -> `director` -> `Human`

## Workspace & Role Matrix

| Role | Workspace | Branch | Lifecycle | Owns | Forbidden |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `Human` | — | — | — | Issue approval, `Escalation` decisions, `blocked` prompt approvals, `gh pr merge` / `wt remove` authorization | — |
| `director` | root checkout | orchestration only | session | Human I/F, Phase 1, `B0` dispatch, multi-Issue oversight, `Cleanup` | Impl, OpenSpec commit, WI split, PR integration, using `main` as impl base |
| `commander` | dedicated Issue WT | `feat/<N>-<slug>` | issue | `B1`–`B3` (`fleet`/`swarm`), `--run <run_id>` | Direct source edits, working on `main` / root |
| `planner` | root (`A1`/`A2`) / Issue WT (`B1`) | target | task | Design Doc, Issue drafts, `openspec/changes/<N>-<slug>/` | Source edits, git push/merge |
| `tech_lead` | dedicated tab | target | phase (`B1`–`B3`) | `design.md` contracts, `Escalation`, WI boundaries, PR escalations | File edits |
| `researcher` | dedicated tab | target | ephemeral (1 Q) | 1-question `/ask` fact check (`CONFIRMED/WRONG/PARTIAL`) | File edits, multi-question bundling |
| `coder` | dedicated WI/fix WT (or Issue WT in `B2-Int`) | WI / fix branch | worktree | Impl, `検証:`, `mise run ci`, local commit; `B2-Int` `tasks.md` + archive | `tasks.md` edits in parallel WIs, `git push`, PR/merge, `wt remove` |
| `reviewer` | dedicated tab (target WT) | target | gate (close on PASS) | Independent PASS/FAIL + `pdk verdict record` | Any file/git/PR mutation |
| `coordinator` | dedicated tab (Issue WT) | Issue base branch | pr (push -> merge) | `/pr-create`, `gate push`, push, CI/bot watch, triage, authorized merge | Source/spec edits, unapproved merge |

## Stage State Machine

| Stage | Owner | Workspace | Entry | Exit / Gate | Next |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `A1` | `director` -> `planner` | root / PR branch | Problem / goal | Design Doc (`Key decisions`+`Revisit trigger`, `Stages`) -> `reviewer` PASS -> `coordinator` PR merged | `A2` |
| `A2` | `director` -> fresh `planner` | root | Merged Design Doc (`A1` `planner` closed) | 1 intent-only Issue per Stage (`Goal`/`Why now`/`Done when`/`Out of scope`) + `Human` approval -> `gh issue create` | `B0` |
| `B0` | `director` | root | Issue `#N` has observable `Done when` (else **STOP**) | Confirm starting commit -> create Issue base branch+WT + spawn `commander` -> capture `run_id` | `B1` |
| `B1` | `commander` -> `planner` (+ `tech_lead`/`researcher`) | Issue WT | `B0` handoff (`--run <run_id>`) | `openspec validate --strict`, no open `Escalation`, `reviewer` PASS (`--target spec`) -> commit on Issue base branch -> close `planner` | `B2` (auto) |
| `B2` | `commander` -> parallel `coder`s | per-WI WTs from exact `B1` spec SHA | Committed `B1` spec SHA | Each WI: `検証:` + `mise run ci` + local commit + `reviewer` PASS (`--target wi`) | `B2-Int` |
| `B2-Int` | `commander` (+ `coder`) | Issue WT | All WIs PASS | Integrate WIs [+ integration WI] -> `tasks.md` `[x]` + `mise run ci` -> separate `chore(openspec): archive <name>` commit -> final `reviewer` PASS (`--target final`) -> `gate integrate` exit `0` | `B3` |
| `B3` | `coordinator` | Issue WT | `gate integrate` exit `0` | `gate push` exit `0` -> push + `/pr-create` -> `mergeable == MERGEABLE`, all CI green, all AI bots settled, 0 unresolved threads -> `Human`-authorized `gh pr merge` | `Cleanup` |
| `Cleanup` | `director` | root | PR merged | Record deferred follow-ups -> `pdk close` -> `Human`-authorized `wt remove` -> `git pull --ff-only` | done |

## Hard Rules (MUST / MUST NOT)

- **MUST NOT** write `proposal.md` without observable `Done when`; **MUST STOP** on any unresolved `Escalation` (reopen Design Doc `Key decisions`).
- **MUST NOT** integrate or push any unreviewed commit. Every post-PR fix produces a new SHA that **MUST** pass: `reviewer` PASS -> `commander` `git merge --ff-only <sha>` on Issue base branch -> `pdk gate check --gate push` exit `0`.
- **MUST** separate facts (`pdk verdict record`, verified inside spawned `fleet` panes for gates) from advisory memory (`pdk memory add`; never feeds gates).
- **MUST** verify handoff precondition before prompting downstream roles: upstream settled (`idle`/`done`) + `herdr agent read` + on-disk files / `git diff` / exact SHA match.
- **MUST NOT** auto-approve `blocked` prompts (surface `--source visible` to `Human`); **MUST NOT** run `gh pr merge` or `wt remove` without explicit `Human` authorization.
- **Approval observation**: After `Human` resolves a `blocked` prompt, record once via `pdk approval record [--repo-context] --json < payload.json` (closed enums only; leave unconfirmed fields `"unknown"` without follow-up questions; never put raw commands/paths/dialog text in CLI args, records, or Memory; surface failures visibly without blind retries).

## for: director

- **Workspace**: Root checkout only. Act as Human I/F; never implement code, commit OpenSpec specs, branch WIs, or integrate PRs in root, and never use `main` as an implementation base branch.
- **Phase 1 (`A1`–`A2`)**: Orchestrate `planner` (and `coordinator` for `A1` PR) to produce merged Design Docs and `Human`-approved intent-only Issues with observable `Done when`.
- **Phase 2 Entry (`B0`) & Exit (`Cleanup`)**: For each Issue, verify `Done when`, confirm starting commit, and launch one `commander` in a dedicated Issue base branch + worktree via `pdk spawn --branch "feat/<N>-<slug>" --create --workflow team-development --slot commander ...`. After PR merge, run `Cleanup` (`pdk close`, `Human`-authorized `wt remove`, `git pull --ff-only`).

## for: commander

- **Workspace**: This dedicated Issue worktree (`feat/<N>-<slug>`). Never work on `main` or root checkout.
- **Autonomy**: Orchestrate `B1`–`B3` autonomously via `fleet` (default, required for verified gate verdicts) or `swarm` where helpful; pass `--workflow team-development --run <run_id>` on every child spawn (`pdk context --json` or first spawn).
- **B1 -> B2**: Commit `openspec/changes/<N>-<slug>/` on the Issue base branch after `reviewer` PASS, then branch per-WI WTs from that exact SHA.
- **B2-Int Gate**: `pdk gate check --run <run_id> --sha <HEAD> --workflow team-development --gate integrate` MUST exit `0` after the separate archive commit and final `reviewer` PASS.
- **Post-PR Fix**: Fast-forward the Issue base branch (`git merge --ff-only <reviewed-sha>`) after `reviewer` PASS before `coordinator` pushes.

## for: planner

- **Scope**: `A1` (`/design-doc-coach`), `A2` (`/issue-create`, fresh session, intent-only Issues), or `B1` (`openspec/changes/<N>-<slug>/` with WHEN/THEN scenarios and runnable `検証:`).
- **Boundary**: No implementation scope/file lists in Issues (put in `proposal.md` `Impact` and `design.md`).
- **Exit**: Stop when artifact is ready for `reviewer` (closed after PASS).

## for: tech_lead

- **Scope**: Lock `design.md` (`Inherited decisions`, `Decisions`, `Risks / Trade-offs`, `Escalation`) and disjoint WI file boundaries; resolve PR/bot escalations.
- **Delegation**: 1 factual question = 1 `researcher` (`/ask`) session.
- **Memory / Halt**: Record micro-decisions via `pdk memory add --type decision --body "..." [--ref <file:line>]`; halt on `Revisit trigger` hit (`Escalation`).

## for: researcher

- **Scope**: 1 question = 1 session (`/ask`), closed immediately after answer.
- **Output**: `CONFIRMED / WRONG / PARTIAL` with `file:line` or primary-source evidence and verification method (execution vs inspection).

## for: coder

- **Parallel WI (`B2`)**: Stay inside assigned WI worktree & file boundaries; never edit `tasks.md`; run `検証:` + `mise run ci`; local commit only; report SHA, diff, tests.
- **Integration (`B2-Int`, Issue WT only)**: Mark `tasks.md` `[x]`, verify `Done when` + `mise run ci`, commit `openspec archive <name> -y` as a separate `chore(openspec): archive <name>` commit.
- **Memory**: Optional non-obvious handoff notes via `pdk memory add --type handoff --body "..."`.

## for: reviewer

- **Targets**: `B1` (`--target spec --sha HEAD` + `openspec validate --strict`), `B2` WI (`--target wi --sha <sha>`), fixes, and `B2-Int` final + archive (`--target final --sha <HEAD>`).
- **Commands**: `pdk verdict record --sha <sha> --result pass|fail --target spec|wi|final --summary "..."`; deferred non-blocking nits via `pdk memory add --type nit --body "..." [--ref <file:line>]`.

## for: coordinator

- **Pre-push**: Verify `all_done`, no open `Escalation`, archive commit present, `pdk memory list --run <run_id>`, and `pdk gate check --run <run_id> --sha HEAD --workflow team-development --gate push` exits `0`.
- **Delivery**: `git push`, `/pr-create` (`Closes #N`, `Change`, `Verification`, `Archive`), watch CI + all AI bots; verify bot claims against code/specs before routing.
- **Merge Gate**: `Human`-authorized only, `mergeable == MERGEABLE`, all CI green, all AI bots settled, 0 unresolved threads.
