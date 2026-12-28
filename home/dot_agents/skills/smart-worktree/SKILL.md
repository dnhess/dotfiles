---
name: smart-worktree
description: Decide whether to work in-place or spin up an isolated git worktree before making edits.
---

# Smart Opt-In Worktree Policy

Before starting a multi-file edit or spawning a background coding thread:

1. Check repository state with `git status --porcelain` and `git worktree list`.
2. **Stay in-place** if the working tree is clean (or only contains changes directly related to the current task) and no other active agent thread is editing the same repo.
3. **Create a worktree** only if:
   - Unrelated uncommitted changes exist in the working tree, OR
   - Another parallel agent is actively modifying files in this repository.
4. When creating a worktree, place it under `.worktrees/<short-task-slug>` on a new branch (`git worktree add -b agent/<short-task-slug> .worktrees/<short-task-slug>`), and ensure `.worktrees/` is gitignored.
5. Remind the user to clean up merged worktrees with `git worktree remove .worktrees/<short-task-slug>`.
