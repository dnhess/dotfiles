---
name: try-skill-edit
description: Test whether an edit to a skill or agent rule helps, by comparing old and new versions blind on the same tasks. Use when the user wants to change, add or remove a skill or rule and know if it's better.
---

# Try a skill edit

Most added rules are never tested. Keep an edit only if it wins.

1. **Name the annoyance.** One sentence on what the agent did, and what it should have done. Make one edit that addresses it.
2. **Write the tasks and the pass marks before running anything.** Use at least three tasks: two where the annoyance shows up, and one ordinary task the edit could make worse. Each pass mark must be something you can see in the output or the files.
3. **Run old and new.** Edit a copy, not the installed skill, and make sure each run can load only its own version. Each run gets a fresh agent, a fresh copy of the files, the same model and the same prompt. Don't tell the agent it's a test or which version it has. Run each pair at least twice, because results vary. Run the old version first: if it doesn't show the annoyance, change the task or stop. Tell the user the number of runs, judges included, and get a yes before you start.
4. **Judge blind.** Label the outputs A and B in random order and keep the key out of the judge's view. A fresh agent scores them against the pass marks.
5. **Decide.**
   - Keep the edit if it wins on the annoyance and loses nothing on the ordinary task. With two annoyance tasks run twice each, a win means the new version passes at least 3 more of those 4 runs than the old one. Anything less is a tie.
   - On a tie, keep the shorter version.
   - Otherwise drop it.
6. **Report** the scores for each task, including losses, and how many runs they rest on. A few runs show a direction, not proof.

Try removing text as well as adding it. If the agent does as well without a skill, recommend deleting it. Delete only when the user agrees, and change the source file (for chezmoi, the one under `home/`), not the installed copy.
