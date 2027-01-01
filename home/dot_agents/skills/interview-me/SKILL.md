---
name: interview-me
description: Interview the user and write their design-principles, project-goals and empirical-research files. Use only when the user asks to be interviewed, or to create or refresh those files.
---

# Interview me

Goal: three files of at most one page each, containing only what the user said. The `decide` skill reads them.

1. **Read first.** Look at any existing copies in `docs/agents/` and `~/.config/agent-rules/`, and at the agent instructions already loaded. Don't ask what they already answer. When refreshing, show the old rules and ask which are no longer true.
2. **Ask in rounds of at most five questions.** Ask about real choices from this user's recent work where you can ("you kept X and dropped Y here; is that a rule?"). Offer example answers only to show the kind of answer you need.
   - Principles: simple or thorough, new dependencies, speed or safety, what an agent must never do alone
   - Goals: what matters most, the number that shows it, what loses when two goals conflict
   - Research: what counts as enough evidence, how much time or money a test may use, when to stop
3. **Follow up on vague answers.** "Good quality" is not usable. Ask what would make them reject a change.
4. **Do not guess.** Where there is no answer, write `Not decided yet:` and the question. Don't turn one remark into a general rule without asking. If two answers conflict, show both and ask which wins.
5. **Show the drafts, then save what the user approves.**
   - Rules for every project go in `~/.config/agent-rules/`.
   - Rules for one project, including all goals, go in that repository's `docs/agents/`. Check whether the repository is public first, and tell the user if it is. If you can't tell, treat it as public. Remind them to commit the files, or other worktrees won't have them. Work details never go in a public or personal repository.

Write each rule as something an agent can act on, with the reason if the user gave one:

> Prefer the standard library. Add a dependency only when it replaces more than about a day of work. Reason: updates cost me more than the code does.

Each goal needs its number, or `Not decided yet: how is this measured?`

Stop when a new question would not change what an agent does.
