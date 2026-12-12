---
name: pr-create
description: Open a pull request for a finished OpenSpec change. Check every "Done when" item of the linked Issue, archive the change inside the same PR, and write a PR body that closes the Issue. Use when an OpenSpec change's tasks are done and the user asks to open a PR, ship the change, or close the Issue.
---

# PR Create

Turn a finished OpenSpec change into one pull request so that merging it means three things at once: the specs are updated, the Issue is closed, and every "Done when" item has been shown to hold.

```
Issue #N  ──1:1──▶  openspec/changes/<N>-<slug>/  ──▶  PR (Closes #N, archive included)
```

## Preconditions

Stop and tell the user (do not open the PR) when any of these fails:

1. **The change and the Issue are identified.** The change directory is `openspec/changes/<N>-<slug>/` and its `proposal.md` "Issue" section links Issue #N. Read the Issue with `gh issue view <N>`.
2. **All tasks are done.** `openspec instructions apply --change "<name>" --json` reports the tracked tasks as `all_done`. A task marked `[~]` or `[-]` counts as unfinished.
3. **No open escalation.** If the change has a `design.md`, its "Escalation" section is empty or every entry says how it was resolved in the design doc. An unresolved entry means a design-doc decision must be reopened first (`design-doc-coach`).
4. **The change validates.** `openspec validate "<name>" --strict` passes.

## Workflow

1. **Check every "Done when" item.**
   - Take the Issue's "Done when" list item by item.
   - For each item, run the check it describes (or the task's stated verification that covers it) and record the exact command and the result.
   - Every item needs evidence. If an item fails or cannot be checked, stop: the change is not done.
2. **Archive inside this PR.**
   - Run `openspec archive "<name>" -y`. It merges the spec deltas into `openspec/specs/` and moves the change under `openspec/changes/archive/`. A change whose `.openspec.yaml` sets `skip_specs: true` has no spec deltas to merge.
   - Commit the archive on the same branch, separately from the implementation commits, e.g. `chore(openspec): archive <name>`.
   - Confirm what changed in specs with `git diff --stat <base>...HEAD -- openspec/specs`.
3. **Write the PR body** with the structure below.
4. **Open the PR** with `gh pr create --body-file <file>`. Use the Issue's Goal as the basis for the title.

## PR body structure

```markdown
## Issue
Closes #<N>

## Change
<!-- openspec/changes/archive/<date>-<N>-<slug>/ — one line on what changed (from proposal.md "What Changes") -->

## Verification
<!-- One row per "Done when" item of the Issue, in the same order and wording. -->
| Done when | How it was checked | Result |
| :--- | :--- | :--- |
|  |  |  |

## Archive
<!-- Archived in this PR: yes. Specs updated: list of capabilities from `git diff --stat`,
     or "none (skip_specs)". -->

## Notes
<!-- Only when needed: follow-ups found during implementation, links to new Issues. -->
```

Keep "Closes #<N>" as a plain line so GitHub closes the Issue on merge.

## Quality checklist

- [ ] Every "Done when" item appears in Verification, in the Issue's order, with a command or observation and its result
- [ ] The archive commit is in this PR, and `openspec/specs/` reflects the change (or the change declares `skip_specs`)
- [ ] `design.md` has no unresolved Escalation entry
- [ ] The body reads without this conversation
