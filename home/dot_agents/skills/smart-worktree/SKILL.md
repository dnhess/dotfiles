---
name: smart-worktree
description: Decide whether to work in place or in an isolated git worktree, and make, lock and release that worktree. Use before a multi-file edit or starting a background coding agent, before any `git worktree add`, or when the working tree has unrelated changes or another agent is editing the same files.
---

# Smart Opt-In Worktree Policy

Before starting a multi-file edit, spawning a background coding thread, or making a worktree:

## Prefer `smart-worktree` when installed

Check with `command -v smart-worktree`. If available, use it for every worktree, throwaway ones too. A raw `git worktree add` takes no lock, so other agents can't see that you're there.

1. Acquire a folder and lock with `smart-worktree acquire --task <short-task-slug> --json`, and work only in the `path` it gives you. It stays in place when the tree is clean and unlocked. Otherwise it makes a worktree from the last commit, without any uncommitted changes. So if those changes are this task's own, stay in place without it, unless another agent is editing there. If the task needs its own worktree, add:
   - `--branch <branch> --from <commit>` for a branch you name, such as `--branch fix/login --from origin/main`.
   - `--detach --from <commit>` for a throwaway one without a branch: a review, a test or a comparison.
   - `--force-worktree` for a new `agent/<short-task-slug>` branch, even if the main tree is clean.
2. Pass `--pid <PID>` only for a long-lived runner process, never a short-lived shell command (whose PID exits right away and expires the lock).
3. Release the lock when you finish, even if the work failed: `smart-worktree release --task <short-task-slug>` (pass the same `--pid` if you acquired with one). Until then, other agents stay out of that folder for up to 24 hours.
4. Clean up merged worktrees: preview with `smart-worktree cleanup --dry-run`, then run `smart-worktree cleanup`. Versions before 0.4.0 (`smart-worktree --version`) delete files that git ignores, such as `.env`, without asking. With those, remove worktrees one at a time, as described below.

If it rejects `--branch`, `--detach` or `--from`, it's older than those options. Make that worktree with the matching command from step 4 of the fallback below.

If a hook refuses your command or edit, another agent is working there or the command skips the lock. Do what its message says. Don't turn the hook off or release another agent's lock unless the user tells you to.

## Fallback: raw `git worktree`

If `smart-worktree` is not installed:

1. Check repository state with `git status --porcelain` and `git worktree list`.
2. **Stay in-place** if the working tree is clean (or only contains changes directly related to the current task) and no other active agent thread is editing overlapping files.
3. **Create a worktree** only if:
   - Unrelated uncommitted changes exist in the working tree, OR
   - Another parallel agent is editing overlapping files, OR
   - The task or a skill calls for its own.
4. Create it with one of these, from `HEAD` unless the task says where to start:
   - On a new branch: `git worktree add -b agent/<short-task-slug> .worktrees/<short-task-slug> <commit>`, or with the branch name you were given.
   - Throwaway, without a branch: `git worktree add --detach .worktrees/<short-task-slug> <commit>`.
5. Ensure `.worktrees/` is ignored (`.git/info/exclude` avoids editing a tracked file). A new worktree has only committed work. If the task needs uncommitted changes, stay in place only if no other agent is editing those files. Otherwise ask.

## Removing a worktree

Remove throwaway ones yourself when you're done, and remind the user to clean up merged ones. Use the exact `path` that `acquire` gave you, because it changes some names. First run `git -C <path> status --short --ignored --untracked-files=normal` and save anything that can't be regenerated: git deletes ignored files without warning. Then release its lock if it has one, and run `git worktree remove <path>`. If git refuses, look at what is there before using `--force`.
