---
name: prove-it
description: Prove a change works by running it before calling it done. Use before saying a task is finished or fixed, and before committing, opening a pull request or merging.
---

# Prove it

"It should work" is a guess. Show what you ran and what happened.

1. **Write down the claim.** One line for each thing the user will now be able to do, or will no longer hit.
2. **For a bug, see it fail first.** Reproduce it on the old code, then run the same steps on the new code. If you can't reproduce it, say so. Don't call it fixed.
3. **Exercise the real thing.** Run the command, call the endpoint or click through the page, the way a user would. Use local or test systems and data. If the only way to run it touches production, real users, money or shared data, don't run it: list it under "Not checked" and ask. Passing tests support the claim but don't replace this step.
4. **Try to break it.** Pick the two or three inputs most likely to fail for this change, such as empty, repeated, very large, interrupted, or two at once.
5. **Check that the test can fail.** Skip manual re-breaking if you already saw the new test fail red before writing the fix (step 2 / TDD), or if the repo already runs a mutation check on changed lines (e.g., `scripts/check.sh mutants` or `cargo-mutants`)—run that instead. Otherwise, undo the fix or break the code briefly, confirm the test goes red, then restore and re-run. Work in a clean throwaway export inside `tmp="$(mktemp -d)"` rather than copying `.git`, `target/`, or `node_modules/`: export tracked files (`git archive HEAD | tar -x -C "$tmp"`), apply uncommitted changes (`git diff HEAD --binary | git -C "$tmp" apply --allow-empty`), copy named untracked files belonging to the change, and run `git -C "$tmp" init` only if the tests need a git repo. Confirm the copy runs its own code (editable installs and symlinks can point back to the original), and delete only `$tmp` when done. If you must work in place, copy each file first and restore from that copy. Never undo with `git checkout`, `restore`, `reset`, `clean`, or `stash`: they can take other work with them.
6. **Run the project's own checks.** Use the ones its CI runs—look them up rather than guess. If `docs/agents/project-goals.md` exists in the repo, also check that any relevant project or subsystem metric and guardrail still holds (or list it under "Not checked" if you couldn't measure it).
7. **Check what you're handing over.** Read `git status` and the full diff, including untracked files. The code you tested must be the code you deliver. If you changed anything after testing, test again.

Report it like this, and keep it short:

```
Claim: <what now works>
Ran: <exact command or steps>
Saw: <the output that matters, before and after for a bug>
Not checked: <anything you couldn't run, and why>
```

"Not checked" is never left out. Write "nothing" only if that is true. If a check fails because of your change and you can't fix it, report the failure with its output and don't call the work done. Report a failure that was already there, but don't fix it here or let it block.

Scale this to the change. A typo in a comment needs step 7 only.
