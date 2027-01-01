---
name: rules-to-checks
description: Turn written rules for agents into types, lint rules, tests or hooks that fail when the rule is broken. Use when the user asks to enforce a rule, clean up agent instruction files, or stop a mistake that keeps coming back.
---

# Rules to checks

An agent can forget a sentence. It can't get past a failing check.

1. **List every rule** in the instruction files (`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, skills). Sort each one:
   - **Already enforced:** name the check.
   - **Can be enforced:** use the cheapest that works, in this order: type, existing lint rule, test, small script or hook.
   - **Needs judgment:** leave it as a sentence.
2. **Show the user the list** before you change anything, unless they asked for one specific rule.
3. **Add one check at a time.** Use the project's existing linter and test runner before adding a tool. The failure message must say what to do instead.
4. **Prove each check.** Break the rule on purpose and confirm that check fails. Undo it and confirm it passes. A check that has never failed isn't enforcing anything.
5. **Make sure it runs** where it matters: in CI, or in a hook every agent goes through. A hook for one agent doesn't cover the others.
6. **Then remove the sentence.** Do this only once the check is proven and running. Where the instruction file is generated or shared between projects, edit its source, and keep the sentence if other projects don't have the check.

If existing code already breaks the rule, report how many places do. Ask whether to fix them now or list each one as a known exception. If nobody can answer, list them as exceptions and leave that code alone. Don't leave CI failing, and don't hide them with a blanket ignore.

Finish by planting five different bugs, one at a time, in code the checks should cover. Undo each before the next. Work in a throwaway copy that contains the current changes, inside a new folder from `mktemp -d`. When you clean up, delete only that folder. Before you start, check two things. If `.git` in the copy is a file, not a folder, the copy still writes to the real branch: delete that file and run `git init` in the copy before any other git command. Then confirm the copy runs its own code, because editable installs and linked packages can point back to the original. If you must work in place, copy each file first and restore it from that copy. Never undo with `git checkout`, `restore`, `reset`, `clean` or `stash`: they can take other work with them.

Report a table of bug, caught or missed, and which check caught it. Misses are the useful part, so report them as they are.
