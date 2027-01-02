---
name: smart-worktree
description: Decide whether to work in place or in an isolated git worktree, and make, lock and release that worktree. Use before a multi-file edit or starting a background coding agent, before any `git worktree add`, or when the working tree has unrelated changes or another agent is editing the same files.
---

# Smart Opt-In Worktree Policy

Before starting a multi-file edit, spawning a background coding thread, or making a worktree:

## Prefer `smart-worktree` when installed

Check with `command -v smart-worktree`. If available, use it for every worktree, throwaway ones too. A raw `git worktree add` takes no lock, so other agents can't see that you're there.

1. Acquire a folder and lock with `smart-worktree acquire --task <short-task-slug> --json`, and work only in the `path` it gives you. It stays in place when the tree is clean (or holds only this task's work) and unlocked, and creates `.worktrees/<short-task-slug>` on a conflict. If the task needs its own worktree, add:
   - `--branch <branch> --from <commit>` for a branch you name, such as `--branch fix/login --from origin/main`.
   - `--detach --from <commit>` for a throwaway one without a branch: a review, a test or a comparison.
   - `--force-worktree` for a new `agent/<short-task-slug>` branch, even if the main tree is clean.
2. Pass `--pid <PID>` only for a long-lived runner process, never a short-lived shell command (whose PID exits right away and expires the lock).
3. Release the lock when you finish, even if the work failed: `smart-worktree release --task <short-task-slug>` (pass the same `--pid` if you acquired with one). Until then, other agents stay out of that folder for up to 24 hours.
4. Clean up merged worktrees: preview with `smart-worktree cleanup --dry-run`, then run `smart-worktree cleanup`.

If it rejects `--branch`, `--detach` or `--from`, it's older than those options. Use the fallback below for that worktree.

If a hook refuses your command or edit, another agent is working there or the command skips the lock. Do what its message says. Don't turn the hook off or release another agent's lock unless the user tells you to.

## Fallback: raw `git worktree`

If `smart-worktree` is not installed:

1. Check repository state with `git status --porcelain` and `git worktree list`.
2. **Stay in-place** if the working tree is clean (or only contains changes directly related to the current task) and no other active agent thread is editing overlapping files.
3. **Create a worktree** only if:
   - Unrelated uncommitted changes exist in the working tree, OR
   - Another parallel agent is editing overlapping files, OR
   - A skill calls for a throwaway one: `git worktree add --detach .worktrees/<short-task-slug> <commit>`.
4. When creating a worktree, place it under `.worktrees/<short-task-slug>` on a new branch (`git worktree add -b agent/<short-task-slug> .worktrees/<short-task-slug>`), and ensure `.worktrees/` is ignored (`.git/info/exclude` avoids editing a tracked file). A new worktree has only committed work. If the task needs uncommitted changes, stay in place only if no other agent is editing those files. Otherwise ask.

## Removing a worktree

Remove throwaway ones yourself when you're done, and remind the user to clean up merged ones, with `git worktree remove .worktrees/<short-task-slug>`. Before removing it, run `git -C <worktree> status --short --ignored` and save anything that can't be regenerated: git deletes ignored files without warning. If git refuses, look at what is there before using `--force`.
