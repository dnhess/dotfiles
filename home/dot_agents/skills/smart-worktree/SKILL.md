---
name: smart-worktree
description: Decide whether to work in place or in an isolated git worktree. Use before a multi-file edit or starting a background coding agent, when the working tree has unrelated changes or another agent is editing the same files.
---

# Smart Opt-In Worktree Policy

Before starting a multi-file edit or spawning a background coding thread:

1. Check repository state with `git status --porcelain` and `git worktree list`.
2. **Stay in-place** if the working tree is clean (or only contains changes directly related to the current task) and no other active agent thread is editing overlapping files.
3. **Create a worktree** only if:
   - Unrelated uncommitted changes exist in the working tree, OR
   - Another parallel agent is editing overlapping files.
4. When creating a worktree, place it under `.worktrees/<short-task-slug>` on a new branch (`git worktree add -b agent/<short-task-slug> .worktrees/<short-task-slug>`), and ensure `.worktrees/` is ignored (`.git/info/exclude` avoids editing a tracked file). A new worktree has only committed work. If the task needs uncommitted changes, stay in place only if no other agent is editing those files. Otherwise ask.
5. Remind the user to clean up merged worktrees with `git worktree remove .worktrees/<short-task-slug>`. Before removing it, run `git -C <worktree> status --short --ignored` and save anything that can't be regenerated: git deletes ignored files without warning. If git refuses, look at what is there before using `--force`.
