---
name: independent-review
description: Have a fresh agent, on a different model where possible, review a change its author can't judge fairly. Use when the user asks for an independent or second review, or before merging a change that touches data, security, money, concurrency or other people's work.
---

# Independent review

The author of a change tends to like it. The reviewer must be someone else: a new session that hasn't seen your reasoning.

## Set up

1. **Check what may see this code.** Use only tools the user's instructions allow. On a work machine, both the tool and the account it's signed in to must be company-approved. If you can't confirm both, use a fresh subagent in the tool you're already running.
2. **Make a throwaway git worktree** so the reviewer can run the change without touching your copy. A new worktree holds only committed work, so copy in the uncommitted changes, and untracked files only if they belong to the change. Pick those by name. Leave out `.env` files, keys, logs and data. Check that the diff command lists every file you changed (a plain `git diff` leaves out new files), and that the tests run there.
3. **Choose the reviewer**, best first:
   - another vendor's agent, started in the worktree. Left at their defaults, some can't run commands, so allow the test commands and nothing wider (`npm test` stands for this project's own):
     - `claude -p --allowedTools "Bash(npm test*)"`
     - `codex exec --sandbox workspace-write`
     - `gemini -p --policy <file>`, with a policy file that allows the test commands
     - `grok -p --sandbox <profile> --allow "Bash(npm test*)"`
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
5. Remove the throwaway worktree. Before removing it, run `git -C <worktree> status --short --ignored` and save anything that can't be regenerated: git deletes ignored files without warning. If git refuses, look at what is there before using `--force`.

## Two builders

Only when the user asks for competing versions: give the same task to two builders in separate worktrees, and don't let either see the other's work. Label the results A and B, remove names, and send both to the reviewer. This costs at least twice as much, so say so first.
