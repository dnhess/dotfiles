---
name: try-skill-edit
description: Run a lightweight blind A/B check when editing or deleting an existing skill or agent rule, comparing old and new versions on the same tasks. Use when the user wants to change, trim, or remove a skill or rule and verify whether it actually helps.
---

# Try a skill edit

Most added rules are never tested. Keep an edit only if it wins.

1. **Name the annoyance.** One sentence on what the agent did, and what it should have done. Make one edit that addresses it.
2. **Write the tasks and the pass marks before running anything.** Use at least three tasks: two where the annoyance shows up, and one ordinary control task the edit could make worse. Each pass mark must be something you can see in the output or the files.
3. **Run old and new.** Edit a copy, not the installed skill, and isolate each run so the globally installed skill (`~/.agents/skills/` or `~/.claude/skills/`) cannot leak in:
   - **Testing an edit:** put each version in a project-local override inside that run's scratch directory (`.opencode/skills/<name>/SKILL.md`, `.claude/skills/<name>/SKILL.md`, or `.agents/skills/<name>/SKILL.md`), or use an isolated `HOME`.
   - **Testing a deletion (with vs. without a skill):** project overrides cannot hide a global skill, so use an isolated `HOME` (keeping only auth) or flags that skip user config (`claude --bare`, `codex exec --ignore-user-config`).
   - Each run gets a fresh agent, a fresh copy of the files, the same model, and the same prompt. Don't tell the agent it's a test or which version it has. Run at least 3 trials per task (or 2 per task if the baseline fails reliably). Run the old version first: if it doesn't show the annoyance, change the task or stop. Tell the user the number of runs, judges included, and get a yes before you start.
4. **Judge blind.** Label the outputs A and B in random order and keep the key out of the judge's view. Prefer a fresh judge on a different model family where allowed by the user's instructions to avoid self-preference bias; if you must use the same model, note it in the report. Score against the pass marks.
5. **Decide.**
   - Keep the edit only if it fixes a clear majority of the baseline-failing runs (at least +2 net passes on 2×2 when the baseline fails ≥2/4, or ≥3 net passes on 2×3) with zero regressions on baseline-passing runs and the ordinary control task.
   - On a tie, keep the shorter version.
   - Otherwise drop it.
6. **Report** the scores for each task, including losses, which model judged them, and how many runs they rest on. A few runs show a direction, not proof.

Try removing text as well as adding it. If the agent does as well without a skill, recommend deleting it. Delete only when the user agrees, and change the source file (for chezmoi, the one under `home/`), not the installed copy.
