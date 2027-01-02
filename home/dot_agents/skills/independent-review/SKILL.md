---
name: independent-review
description: Have a fresh agent on a different model review a code diff and reproduce bugs by running tests in a throwaway worktree. Use when the user asks for an independent code review or before merging changes that touch data, security, money, concurrency, or shared code. Not for brainstorming or design debates.
---

# Independent review

The author of a change tends to like it. The reviewer must be someone else: a new session that hasn't seen your reasoning.

## Set up

1. **Check what may see this code.** Use only tools the user's instructions allow. On a work machine, both the tool and the account it's signed in to must be company-approved. If you can't confirm both, use a fresh subagent in the tool you're already running.
2. **Make a throwaway git worktree** so the reviewer can run the change without touching your copy, and without a branch so removing it leaves nothing stale behind. Use `smart-worktree acquire --task review-<name> --detach --from HEAD --json`, which locks it and gives you its `path`. Pick a `<name>` that no earlier review used, such as one ending in the short commit and the round: an old name gives you the old folder, with what was left in it. If that isn't installed or doesn't know `--detach`, use `git worktree add --detach <path> HEAD`.
   - A new worktree holds only committed work. To mirror uncommitted changes cleanly (including tracked deletions and binary changes), run `git diff HEAD --binary | git -C <worktree> apply --allow-empty`, copy only the named untracked files that belong to the change (excluding `.env` files, keys, logs, and data), and run `git -C <worktree> add -N <untracked-files>` so `git diff` includes new files.
   - Pick the diff command for the brief: `git diff --binary <base>...HEAD` for committed branch changes (plus `git diff --binary` if uncommitted edits were also applied), or `git diff --binary HEAD` for uncommitted-only changes. Keep `--binary`: some setups shorten a plain `git diff`, and the reviewer would miss most of a large change. Check that the diff lists every changed file and that tests run in `<worktree>`.
3. **Choose the reviewer**, best first:
   - another vendor's agent, started in `<worktree>`. Allow reading the diff (`git diff --binary`, `git status`) and running the project's test/repro commands (`npm test` stands for this project's own), confined by an OS sandbox wherever supported:
     - **Codex:** `codex exec --sandbox workspace-write --ephemeral -C <worktree> "<brief>"`
     - **Grok:** `grok --sandbox strict --cwd <worktree> --allow "Bash(git diff*)" --allow "Bash(git status*)" --allow "Bash(npm test*)" -p "<brief>"` (use `--sandbox workspace` if tests need `/tmp` or toolchains outside CWD)
     - **Gemini CLI:** run inside `<worktree>`: `gemini --sandbox --policy <policy.toml> -p "<brief>"` (`-p` takes the prompt directly, so `--policy` goes before `-p`), with a policy file such as:
       ```toml
       [[rule]]
       toolName = "run_shell_command"
       commandPrefix = ["git diff", "git status", "npm test"]
       decision = "allow"
       priority = 100
       ```
     - **OpenCode:** run inside `<worktree>` with a different vendor's model: `opencode run --model <other-vendor/model> --archived "<brief>"` (never pass `--auto` unless externally sandboxed)
     - **Claude Code:** run inside `<worktree>`: `claude -p --allowedTools "Read" "Grep" "Glob" "Bash(git diff*)" "Bash(git status*)" "Bash(npm test*)" "<brief>"` (`claude -p` has no built-in OS worktree sandbox flag, so scope `--allowedTools` tightly or prefer Codex, Grok, or Gemini when running untrusted repro commands)
   - another model from the same vendor
   - a fresh subagent on the same model; say in your report that the review was weaker for it
4. **Let it run code inside the worktree only.** Never use a flag that turns off the sandbox or all permission checks. If the reviewer couldn't run anything, say so and don't count it as a passed review.
5. If no separate reviewer is available, say the change was not independently reviewed. Reviewing it yourself doesn't count.

## Brief

Give the reviewer exactly this, and nothing about how you built it, who wrote it, or what you think of it:

```
Review the change in <worktree path>: <command that shows the full diff>.
It is meant to: <the original request, in the user's words>.
Find ways it fails to do that, or breaks something that worked.
For each problem give: file and line, the steps or test that show it, what
happened, and what should have happened. Run the steps yourself.
Work only inside that worktree, with local or test systems and data. Don't touch
production, real users, money or shared data, and don't commit, push
or use `git stash`; the stash is shared with the user's copy.
Put anything you could not reproduce, or could not run safely, under "Unconfirmed".
Leave out style and taste. If you find nothing, say what you tried.
```

## Act on it

1. Run each reproduction yourself. **Only a problem you can reproduce blocks the merge.**
2. Fix those, then send the new diff to a fresh reviewer in a new worktree.
3. Stop after two rounds. If a reproduced problem remains, give it to the user and don't merge.
4. Report what was reproduced and fixed, what was unconfirmed, what you rejected and why, and which model reviewed it. Don't drop a finding because you disagree with it.
5. Clean up the throwaway worktree. First run `git -C <worktree> status --short --ignored --untracked-files=normal` and save anything that can't be regenerated: git deletes ignored files without warning. Then release the lock with `smart-worktree release --task review-<name>` if you took one, and run `git worktree remove <worktree>`. If git refuses, look at what is there before using `--force`.

## Two builders

Only when the user asks for competing versions: give the same task to two builders in separate worktrees, and don't let either see the other's work. Label the results A and B, remove names, and send both to the reviewer. This costs at least twice as much, so say so first.
