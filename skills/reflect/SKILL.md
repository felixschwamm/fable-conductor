---
name: reflect
description: Distills lessons from the current session and persists them. Manual trigger only.
disable-model-invocation: true
---
You reflect on the session that just finished. Goal: get durably better.

Steps:
1. Recap briefly: what was the task, what worked well / poorly?
2. Distill 1–5 GENERALIZABLE lessons (no task-specific detail). Examples:
   "Always force explorer inventories to <1 page before re-planning",
   "For refactorings, iterate per module instead of globally".
3. Write the distilled rules as short bullets into the PROJECT `CLAUDE.md`, under a managed
   section `## fable-conductor: learned rules` (dedupe against existing bullets — no
   repeats).
4. Write the full reflection (with context) to the end of
   `.claude/fable-conductor/journal.md` (create it if missing), dated.
5. Confirm briefly what you persisted.

Rules: No secrets/keys in the journal. Keep the CLAUDE.md section lean (rotate/trim when
>20 bullets).
