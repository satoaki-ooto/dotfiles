---
name: issue-create
description: Turn a design-doc Stage or a user-reported problem into an intent-only issue document — goal, why now, and externally checkable "Done when" — that a separate session turns into exactly one OpenSpec change
---

# Issue Create

Use this skill when the user brings a problem, a feature idea, or a Stage from a design doc, and implementation will happen later in a separate session. The deliverable is one issue document. No code changes in this phase.

## Where the issue sits

```
design doc (Stages)  ──1:N──▶  Issue  ──1:1──▶  OpenSpec change  ──▶  PR (Closes #N)
```

- **Design doc** holds decisions and Stages. One Stage becomes one Issue. Bug reports may skip the design doc.
- **Issue** (this skill) holds what should become possible, why now, and when it is done.
- **OpenSpec change** (`openspec/changes/<issue-number>-<slug>/`) holds everything the implementation needs: changed capabilities, impact on code, specs, change-local design, tasks.
- **PR** closes the Issue and archives the change.

An Issue maps to exactly one OpenSpec change. If the work does not fit one change, do not split it inside the Issue — go back to the design doc's Stages and split the Stage.

## Core principle: the issue is intent, not a spec

Keep in the issue:

- What should become possible, and why it matters now
- When it is done, stated so someone outside this conversation can check it
- Verified facts from investigation: commands, actual outputs, code paths read
- Expected behavior as stated by the user
- Security or safety considerations when relevant

Leave out of the issue:

- Files to change, implementation scope, implementation design — these go into the OpenSpec change (`proposal.md` "Impact", `design.md`)
- Unverified assumptions
- Conversation-local context another reader cannot decode

Quality bar: a fresh session with only this document and the repo can write an OpenSpec proposal whose specs and tasks prove every "Done when" item. Later, the PR's "Verification" section answers each "Done when" item one by one.

The document must be human-readable, not just agent-readable. Anything that only makes sense with conversation history is a defect.

## Workflow

1. **Hear the problem.**
   - Let the user state the problem and goal. Do not start writing yet.
   - If the work comes from a design doc, read the Stage it belongs to. Its "How to verify" is the starting point for "Done when".
2. **Investigate and record facts** (bugs and behavior changes).
   - Reproduce with the smallest command that shows the problem. Record the exact command and its actual output.
   - Check nearby options that look like fixes but are not (e.g. a flag that applies to a different layer). Verify and record why each fails to solve it.
   - Verify at least one direction that does work, with the same rigor. This anchors the fix without designing it.
3. **Elicit expected behavior from the user.**
   - Ask what the expected behavior should be: configuration shape, defaults, how missing/false/true/conflicting values behave.
   - The user decides; the agent does not invent.
4. **Write "Done when" with the user.**
   - Each item is observable from outside: a command and its output, a visible behavior, a rejected input with its error.
   - Each item should be able to become an OpenSpec scenario (WHEN … THEN …).
   - If "Done when" cannot be written yet, stop and say so. The Issue is not ready to hand to an implementation session.
5. **Write the document** following the structure below.

## Document structure

Save as `docs.local/YYYY-MM-DD_issue-<slug>.md`. When it becomes a GitHub Issue, the body is this document.

```markdown
## Goal
<!-- What becomes possible when this lands. 1–2 sentences. -->

## Why now
<!-- Why this is taken now: the milestone, the blocker it removes, the pain it ends. -->

## Done when
<!-- Externally checkable conditions. Each item can become a WHEN/THEN scenario. -->
- [ ]
- [ ]

## Expected behavior
<!-- Rename per content (e.g. "Proposed configuration"). The behavior elicited from the user,
     with a concrete example. Spell out every value state: missing, false, true, conflicting. -->

## Reproduction
<!-- Bugs and behavior changes only. Exact commands with actual outputs: the failure,
     the near-miss option that does not work (and why), and the working direction.
     Note whether the reproduction requires or transmits any secrets. -->

## Out of scope
<!-- What this Issue deliberately does not cover. -->

## Security consideration
<!-- Only when the change touches trust, auth, or verification: the safer alternative it enables. -->

## References
<!-- Design doc and its Stage (e.g. docs/design/2026-12-06-spawn-placement-control.md — Phase 2),
     milestone, related Issues. -->
```

Drop sections that do not apply (Reproduction, Security consideration, References for a standalone bug). Never drop Goal, Why now, or Done when.

## Quality checklist

- [ ] Goal, Why now, and Done when are present
- [ ] Every "Done when" item is checkable from outside, without this conversation
- [ ] Every claim in Reproduction was verified in this session; commands and outputs are verbatim
- [ ] Expected behavior came from the user, not inferred
- [ ] No file lists or implementation scope (those belong in the OpenSpec proposal's "Impact")
- [ ] The work fits one OpenSpec change; otherwise the design doc Stage was split instead
- [ ] Nothing depends on conversation history or agent-internal shorthand
