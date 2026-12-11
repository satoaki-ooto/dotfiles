# Worktrees and Scratch Directories

## Audience

- Agents
- Humans

## Introduction

Always-on rules for creating git worktrees and scratch directories.
All worktrees go through worktrunk (`wt`) so that they share one path layout, one set of hooks, and one lifecycle, and show up in `wt list`.
Project-specific conventions override this file when they conflict.

---

## Worktrees

- Create a worktree with `wt switch --create <branch>`. Never run `git worktree add`.
- Enter the worktree of an existing branch with `wt switch <branch>`. It creates the worktree if the branch has none.
- `wt switch` changes the working directory only with shell integration. In agent shells without it, resolve the worktree path with `wt list` and run subsequent commands with that path as the working directory.
- Remove a worktree with `wt remove <branch>`. Never run `git worktree remove`.
- Remove worktrees whose branches are merged into the default branch with `wt step prune`.
- If `wt` is not installed, stop and ask the human to install it. Do not fall back to `git worktree`.
- An agent's built-in worktree feature is fine to use only when it routes through worktrunk (for example, Claude Code's `isolation: "worktree"` and `EnterWorktree` with the worktrunk plugin installed).
- Worktrees created for subagents are not removed when the subagent finishes. Remove them with `wt remove` once their work is merged or discarded.

## Scratch Directories

- Do not create repositories, clones, or worktrees under `/tmp`.
- Put throwaway files and test repositories under `~/Workspace/temp/`, and delete them when the task is done.
