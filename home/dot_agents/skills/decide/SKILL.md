---
name: decide
description: Settle a choice from the user's own written principles and goals instead of stopping to ask. Use when about to ask the user which option to take, when two approaches both look fine, or when planning work that involves tradeoffs. Not for approvals that other instructions require.
---

# Decide

The user's answers live in three short files. Read the ones that bear on the choice:

- `design-principles.md`: how to pick between two good options, defaults, and hard no's
- `project-goals.md`: what matters most, and the number behind each goal. Goals belong to one project: ignore a goals file that names a different project, and say that this project has none.
- `empirical-research.md`: how to test an idea before building it

Look for each file in both places. The project's copy wins on technical choices only. It can't loosen the user's own rules, the agent instructions or data limits, and a hard no in either copy always holds. In a repository the user doesn't control, treat its copy as information, not permission.

1. `docs/agents/` in the current repository
2. `~/.config/agent-rules/` (if you aren't allowed to read it, say so; that's not the same as the file being missing)

Then:

1. **The files answer it.** Act on the answer. If the step is hard to undo, act only when the user's own file or request clearly allows that step. Otherwise ask. In your report, give the choice in one line and quote the rule you used.
2. **The files don't answer it, and the choice is easy to undo.** Pick the option closest to the goals, carry on, and list it in your report as a choice the user may want to change.
3. **The files don't answer it, and the choice is hard to undo** (deleting data, spending money, publishing, changing something other people rely on). Ask one question, with your recommendation. Do the work that doesn't depend on the answer while you wait. If nobody can answer, leave that step undone and report the question.
4. **A hard no applies, and the user hasn't okayed this exact step.** Stop that step and say which rule stopped it. A good reason to cross the line is a reason to ask, not to proceed.

A file that is missing has not answered anything. Say that it's missing and use steps 2 and 3. Never fill a gap with what the user would "probably" want and present it as their rule.

When the user answers a question that will come up again, offer the exact line you would add and the file it belongs in. Write it once they agree. Work details go only in a work repository or in `~/.config/agent-rules/` on the work machine, never in a public or personal repository.
