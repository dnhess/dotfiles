---
name: empirical-research
description: Evaluate a new ask, idea, dependency, or architectural bet against written principles and project goals using a small falsifiable experiment before building it. Use before committing to a non-trivial feature, adopting a library, or changing architecture when key assumptions are unproven.
---

# Empirical research

Test an unproven bet cheaply before committing code to it.

1. **Check principles and goals first.** Read `design-principles.md` and `empirical-research.md` (`docs/agents/` and `~/.config/agent-rules/`), plus `docs/agents/project-goals.md` (repo only). Stop early if a hard no applies or the idea undermines a project or subsystem guardrail.
2. **Check primary evidence.** Inspect the repository, official docs, source code, or real benchmarks before trusting summaries or guesses.
3. **State a falsifiable hypothesis and budget.** Write what observed result would prove or disprove the idea, plus the time and cost limit from `empirical-research.md` (default: tiny, local, zero spend; never spend money or touch production without asking).
4. **Run the smallest isolated spike.** Work inside `mktemp -d` or a throwaway worktree (`smart-worktree acquire --task <name> --detach`, or `git worktree add --detach <path>` if that isn't available). Measure what actually happens and record exact commands and outputs. When done, release the worktree's lock (`smart-worktree release --task <name>`), also if the spike failed, and remove the scratch folder unless the user asks to keep it.
5. **Deliver a short decision brief:**

```
Verdict: Proceed | Revise | Reject
Principles/goals: <rule, metric, or guardrail that applies>
Evidence: <primary sources checked, spike commands, and observed results>
Not checked: <anything you couldn't test, and why>
```

"Not checked" is never left out. Write "nothing" only if that is true.
