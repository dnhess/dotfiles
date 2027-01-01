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
5. **Check that the test can fail.** For each new test, undo the fix or break the code briefly and confirm the test goes red. Then put the code back and run it again. Work in a throwaway copy that contains the current changes, inside a new folder from `mktemp -d`. When you clean up, delete only that folder. Before you start, check two things. If `.git` in the copy is a file, not a folder, the copy still writes to the real branch: delete that file and run `git init` in the copy before any other git command. Then confirm the copy runs its own code, because editable installs and linked packages can point back to the original. If you must work in place, copy each file first and restore it from that copy. Never undo with `git checkout`, `restore`, `reset`, `clean` or `stash`: they can take other work with them.
6. **Run the project's own checks.** Use the ones its CI runs. Look them up rather than guess.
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
