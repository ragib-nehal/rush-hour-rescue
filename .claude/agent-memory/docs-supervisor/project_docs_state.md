---
name: project-docs-state
description: What the docs already cover and which gaps recur for Rush Hour Rescue (as of 2026-11-28, after Step 5 civilians and scoring)
metadata:
  type: project
---

As of 2026-11-28: DEVLOG has entries for 11-26 planning, 11-27/28 art, Phase 1 Steps 1, 2, 3, the hero-size fix, Step 4 (zappers, death fall) and Step 5 (civilians, scoring, ScrollingObject, save-file deletion challenge). PLAYTESTING has Session 1 (self) and iteration rows 1 (b5551af) and 2 (dfe9b4b, verified). Step 4 had only a scripted test, so no new iteration row; if the user's hands-on near-miss check leads to a tuning change, log it as Session 2 + row 3. DOCS_CHECKLIST.md and CREDITS are updated through Step 5 (City Parallax and Public Pixel font credited; AI-code row lists files through Step 5; mothership, beam and placeholder civilians are code-drawn). Step 5 also had only a scripted test, so no new iteration row. PLAN.md was annotated (not rewritten) for the 480x270 viewport.

Recurring gaps to keep flagging:
- Playtesting: the brief sets NO tester/session count (the "3+" came from PLAN.md only). Self-playtests count as evidence; outside playtest (a friend, ~Step 6–8) makes it stronger, and the jam section needs someone else to play the web build. Never say "required 3".
- No Target Audience text.
- CREDITS audio stays empty until used (Step 8). Boxy Bold title font not yet used.
- Civilian sprites are a *planned* row in CREDITS. Fill in the filenames when they land.
- The AI-disclosure wording in CREDITS is settled (the user designs and tunes, Claude Code writes GDScript to spec). Only append each step's files to it; don't reword.
- Open TODO(ask) items in the DEVLOG: the Step 4 hands-on near-miss/death-fall check, and Step 5 keep the tractor-bubble flavour? (Step 1 setup problems: the user answered "none", resolved. Death-fall reason: answered. Hero-size screenshot exists.)
- Don't invent reasons for design decisions the main agent only describes; use TODO(ask).

**Why:** the deadline is 2026-12-01 and the project is about 1–2 days behind PLAN, so playtesting will overlap with Phase 1.
**How to apply:** on each run, check these first instead of re-auditing everything. Link: [[docs-supervisor-conventions]]
