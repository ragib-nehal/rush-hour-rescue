---
name: project-docs-state
description: What the docs already cover and which gaps recur for Rush Hour Rescue (as of 2026-11-29, after Step 8)
metadata:
  type: project
---

As of 2026-11-28: DEVLOG has entries for 11-26 planning, 11-27/28 art, Phase 1 Steps 1, 2, 3, the hero-size fix, Step 4 (zappers, death fall) and Step 5 (civilians, scoring, ScrollingObject, save-file deletion challenge). PLAYTESTING has Session 1 (self) and iteration rows 1 (b5551af) and 2 (dfe9b4b, verified). Step 4 had only a scripted test, so no new iteration row; if the user's hands-on near-miss check leads to a tuning change, log it as Session 2 + row 3. DOCS_CHECKLIST.md and CREDITS are updated through Step 5 (City Parallax and Public Pixel font credited; AI-code row lists files through Step 5; mothership, beam and placeholder civilians are code-drawn). Step 5 also had only a scripted test, so no new iteration row. Step 6 (spawner, uncommitted at time of writing) is in DEVLOG, CREDITS AI row and checklist; its HELP!-overlap fix (34->46 px) was found in a screenshot review, logged as DEVLOG tuning, NOT as a playtest row. Main agent also added a Target Audience DEVLOG entry (GDD sec 2 = covered). PLAN.md was annotated (not rewritten) for the 480x270 viewport.

Recurring gaps to keep flagging:
- Playtesting: the brief sets NO tester/session count (the "3+" came from PLAN.md only). Self-playtests count as evidence; outside playtest (a friend, ~Step 6–8) makes it stronger, and the jam section needs someone else to play the web build. Never say "required 3".
- CREDITS audio stays empty until used (Step 8). Boxy Bold title font not yet used.
- Rows 3-4 in PLAYTESTING need results + commit hash (pending hands-on recheck).
- The AI-disclosure wording in CREDITS is settled (the user designs and tunes, Claude Code writes GDScript to spec). Only append each step's files to it; don't reword.
- Open TODO(ask) items in the DEVLOG: the Step 4 hands-on near-miss/death-fall check, and Step 5 keep the tractor-bubble flavour? (Step 1 setup problems: the user answered "none", resolved. Death-fall reason: answered. Hero-size screenshot exists.)
- Don't invent reasons for design decisions the main agent only describes; use TODO(ask).

Update 2026-11-29: DEVLOG has "Step 6 follow-up" (path check, eased ramp 150 s / pow 1.6, 8 rescue kinds, rescue variety credited as the user's idea). PLAYTESTING has Session 2 (self) + rows 3 (path check) and 4 (speed ramp), both uncommitted and with result PENDING: the path fix is NOT proven (control run with verify_paths off also had 0 failures; 170 s runs stopped for overheating). Fill in rows 3-4 results + commit hash when the user rechecks by hand. game-tester not yet run on this change. CREDITS civilian row is now real (no longer "planned"). New TODO(ask): why all kinds worth +1.

**Why:** the deadline is 2026-12-01 and the project is about 1–2 days behind PLAN, so playtesting will overlap with Phase 1.
**How to apply:** on each run, check these first instead of re-auditing everything. Link: [[docs-supervisor-conventions]]

Update 2026-11-29 (round 2): DEVLOG "Step 6 follow-up" has a "Round 2" subsection (speed 220->650, pow 1.3, 180 s; ground taxi Pattern C; taxi/pod +2). PLAYTESTING has Session 3 (self) + rows 5 (speed) and 6 (ground taxi + points); row 4 marked superseded by 5. The +1 points TODO(ask) is answered (user approved +2). Rows 3, 5, 6 still need hands-on result + commit hash; game-tester still not run on Step 6 follow-up. rescue_kinds.png shows the superseded floating taxi; taxi_on_street.png is current.

Update 2026-11-29 (round 3): DEVLOG Step 6 follow-up has the game-tester light run (PASS WITH NOTES, before round 3) and a "Round 3" subsection. PLAYTESTING has Session 4 (self) + rows 7 (MEW label), 8 (taxi grab zone 62x70 offset -15), 9 (recovery_boost 2.0), 10 (grab radii 19-20/25); row 5 speed CONFIRMED. Open TODO(ask): dog "BARK!" vs "WOOF!". Rows 3, 7-10 still need hands-on result + commit hash; game-tester not run on round 3; taxi rescue and zapper kills untested by game-tester.

Update 2026-11-29 (Step 7): Step 6 + all follow-ups committed as 6f5f7ee (PLAYTESTING rows 3-10 and session headers now cite it). WOOF TODO closed ("keep woof"). DEVLOG has a Step 7 entry (ramp table before/start/end, beam track/lock/fire, fairness, game-tester PASS); Step 7 is uncommitted on 6f5f7ee, fill hash next run. No PLAYTESTING row for Step 7 (no hands-on yet; warning-line visibility fix came from a screenshot review = DEVLOG tuning). PLAN.md Step 7 speed line annotated. Open TODO(ask): hands-on Step 7 Check. Results for rows 3, 6-10 still pending.

Update 2026-11-29 (Step 8): Step 7 is committed as 29261c0 (DEVLOG fixed). DEVLOG has a Step 8 entry (main scene loop, GameUI screens, rescue popup, shake/flash, delta-countdown challenge, game-tester PASS WITH NOTES). Step 8 is uncommitted on 29261c0, fill hash next run. CREDITS AI row + Public Pixel row cover Step 8. Checklist: concept 3 now ✅, concept 7 🟡 (was ❌). No PLAYTESTING row (no hands-on). PLAN.md Step 8 has a status line. Open TODO(ask): why screens built in code; hands-on Step 8 Check (relaunch persistence, NEW BEST!, shake feel, Quit, focus). Still no audio in game.

Update 2026-11-29 (Step 9 partial): DEVLOG has a Step 9 entry (web export, OneDrive "web 2" rename challenge, local Chromium test, save persists after reload). The Step 8 hands-on TODO is closed (Session 6). Step 8 is still uncommitted on 29261c0. The itch.io draft was deferred by the user's choice, so the checklist jam rows stay ❌/🟡. Still open: the itch upload, the incognito test, an outside player, audio, and TODO(ask) on screens built in code.

Update 2026-11-29 (Phase 2 sound): Steps 8-9 committed as c47e123 (DEVLOG + PLAN fixed). CREDITS Audio table filled (12 files: 8 Junkala SFX, 2 Junkala music, IgnasD meow, Morris/HaelDB dog bark used under CC0); no separate AUDIO_CREDITS.txt by design. kitten_mew (AntumDeluge) is library-only in docs/art/README.md. DEVLOG has the "Phase 2 backlog #1" sound entry (uncommitted, fill hash next run). Open TODO(ask): the user's listen/mix check (music -11 dB, thrust -17 dB). game-tester has not run on sound. Boxy Bold still unused.
