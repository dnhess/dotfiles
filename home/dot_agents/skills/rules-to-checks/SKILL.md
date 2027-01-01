---
name: rules-to-checks
description: Turn written rules for agents into types, lint rules, tests or hooks that fail when the rule is broken. Use when the user asks to enforce a rule, clean up agent instruction files, or stop a mistake that keeps coming back.
---

# Rules to checks

An agent can forget a sentence. It can't get past a failing check.

1. **List every rule** in the instruction files (`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, skills), and skim recent `fix:` or revert commits and PR review feedback to surface repeat mistakes that aren't written down yet. Sort each one:
   - **Already enforced:** name the check.
   - **Can be enforced:** use the cheapest option that works, in this order: codebase or API design (remove the bad choice or make the right path the default), type, existing lint rule, test, small script or hook.
   - **Needs judgment:** leave it as a sentence.
2. **Show the user the list** before you change anything, unless they asked for one specific rule.
3. **Add one check at a time.** Use the project's existing linter and test runner before adding a tool. The failure message must say what to do instead.
4. **Prove each check.** Break the rule on purpose and confirm that check fails. Undo it and confirm it passes. A check that has never failed isn't enforcing anything.
5. **Make sure it runs** where it matters: in CI, or in a hook every agent goes through. A hook for one agent doesn't cover the others.
6. **Then remove the sentence.** Do this only once the check is proven and running. Where the instruction file is generated or shared between projects, edit its source, and keep the sentence if other projects don't have the check.

If existing code already breaks the rule, report how many places do. Ask whether to fix them now or list each one as a known exception. If nobody can answer, list them as exceptions and leave that code alone. Don't leave CI failing, and don't hide them with a blanket ignore.

Finish by testing whether the checks actually catch faults. If the repo already has mutation testing (such as `cargo-mutants` or `scripts/check.sh mutants`), run it for code coverage, then plant five targeted faults specifically against the rules, lints, or hooks that mutation testing doesn't cover. Otherwise, plant five different bugs, one at a time, in code the checks should cover. Undo each before the next. Work in a clean throwaway export inside `tmp="$(mktemp -d)"` rather than copying `.git`, `target/`, or `node_modules/`: export tracked files (`git archive HEAD | tar -x -C "$tmp"`), apply uncommitted changes (`git diff HEAD --binary | git -C "$tmp" apply --allow-empty`), copy named untracked files belonging to the change, and run `git -C "$tmp" init` only if the checks need a git repo. Confirm the copy runs its own code (editable installs and symlinks can point back to the original), and delete only `$tmp` when done. If you must work in place, copy each file first and restore from that copy. Never undo with `git checkout`, `restore`, `reset`, `clean`, or `stash`: they can take other work with them.

Report a table of bug, caught or missed, and which check caught it. Misses are the useful part, so report them as they are.
