# Playtesting and Iteration

This file is the evidence for GDD section 8 and for the "Playtesting and Iteration" rubric item (10 pts).

## Who playtests

The brief doesn't say who has to playtest or how many sessions are needed. The rubric asks for "evidence of feedback and meaningful improvements", and the presentation asks for "changes you made based on playtesting, feedback, or development". So my own playtests count when they lead to a change and a result. Outside playtests make the evidence stronger. I planned to have a friend play once the game was minimally playable (around Step 6–8). The first outside playtest was Session 9 (2026-11-30): a classmate on his phone and his computer. The jam section also says to check that other players can access and play the game without my help, which needs at least one outside tester on the web build.

## How sessions are run

- Give the tester the game with **no explanation**, then watch whether they can figure it out from the menus.
- Note what they do, where they hesitate, and what they say out loud.
- After 3–5 runs, ask the questions below.

**Questions after playing:**
1. What did you think the goal was?
2. Did any death feel unfair? Which one?
3. Did you go for risky civilians or play it safe? Why?
4. When did it feel too easy or too hard?
5. What would you change?

---

## Session template

```
### Session N: YYYY-MM-DD
**Tester:** <first name or "Classmate A"> | **Build:** <commit hash> | **Device:** <browser / laptop / phone>

**Scores:** run 1: _, run 2: _, run 3: _

**Observations:**
-

**Quotes:**
- ""

**Answers to questions:**
1.
2.
3.
4.
5.

**Problems found:**
-
```

---

## Iteration summary

| # | Problem (from session) | Change made | Commit | Result after change |
|---|------------------------|-------------|--------|---------------------|
| 1 | Step 2 hands-on test (me): the hero didn't climb fast enough, staying airborne took too much effort | Thrust 1500 → 2300 px/s², max rise 230 → 260 px/s | `b5551af` | Stops a full-speed fall in 233 ms (was ~545 ms). Retested: movement feels right |
| 2 | Session 1 (me): hero "expands and shrinks" between holding fly and releasing | Downscaled fly/hurt frames to the fall frame's scale (`_small` files), added `FRAME_OFFSETS`, hitbox r 7 → 6 / length 40 → 32, trail -30 → -24 | `dfe9b4b` | Hero stays one size when frames swap; movement test still passes |
| 3 | Session 2 (me): a couple of civilians near zappers couldn't be grabbed without dying | Spawner sweeps the reachable hero heights through each risky civilian and past the zapper; keeps the spot only if a path survives (20 tries, else zapper alone). Arcs limited to what the hero can follow; next zapper must be reachable from the path's exit | `6f5f7ee` | **Not yet proven.** Brute-force checker: 0 ungrabbable in a 60 s run, but the control run with the check off also had 0 at those speeds. 170 s runs stopped (too slow, Mac overheating). My hands-on recheck pending |
| 4 | Session 2 (me): speed rises too fast in short runs | Ramp eased in: `RAMP_TIME` 120 → 150 s, speed = `lerp(320, 720, pow(difficulty, 1.6))`. 30 s: 420 → ~350 px/s; 60 s: 520 → ~410 px/s | `6f5f7ee` | Superseded by #5: Session 3 said it was still too fast |
| 5 | Session 3 (me): "the flying speed is still to high, it should start off slower and gradually increase" | `START_SPEED` 320 → 220, `MAX_SPEED` 720 → 650, `RAMP_TIME` 150 → 180 s, curve pow 1.6 → 1.3; first spawn 960 → 660 px | `6f5f7ee` | Measured (headless): 0 s 220, 30 s 261, 60 s 323, 90 s 394, 120 s 473 px/s; 650 at 180 s. My hands-on recheck pending |
| 6 | Session 3 (me): "The taxi sshould be on the ground" | New Pattern C (12%): taxi parked on the road (wheels y 267), no bob or bubble, hit area 54×40; only spawned if reachable from the previous zapper; taxi removed from the risky zapper pattern (pod 15% instead). Taxi and pod now worth +2 | `6f5f7ee` | Seeded 2-min run: 8 taxis, 9 pods spawned; `rescue(2)` adds 2. Screenshot `2026-11-29_taxi_on_street.png`. Session 4: taxi is on the road, but its civilians were impossible to save (see row 8) |
| 7 | Session 4 (me): "the cat should say mew instead of help and the dog should make a bark" | Cat label "MEOW!" → "MEW!"; dog keeps "WOOF!" (my decision: "keep woof") | `6f5f7ee` | My hands-on recheck pending |
| 8 | Session 4 (me): "The civilians in the taxis are impossible to save since the hero just reaches the ground" | Taxi hit area 54×40 centred → 62×70 with `hit_offset` (0, -15), so the grab zone reaches ~30 px above the roof; Pattern C uses the shifted band | `6f5f7ee` | Scripted check: hero hovering at y 225 (hitbox bottom 232, death line 250) grabbed the taxi for +2 and survived. My hands-on recheck pending |
| 9 | Session 4 (me): going from fall to flying "takes a little longer to get him back up" | New `recovery_boost = 2.0`: thrust doubled only while still falling; climbing unchanged | `6f5f7ee` | From max fall: stops in 0.08 s / 9.8 px extra drop (was ~0.22 s / ~33 px, computed). My hands-on recheck pending |
| 10 | Session 4 (me): "sometimes get within a respectable distance but I'm not able to save them" | Grab radius people/animals 14–15 → 19–20 px, pod 19 → 25 px | `6f5f7ee` | My hands-on recheck pending |
| 11 | Session 9 (classmate, phone + PC): the game was "sensitive to touch" and "the acceleration was too quick" at the start | Thrust 2300 → 1900 px/s², `recovery_boost` 2.0 → 2.4, max rise 260 → 250 px/s. Tried 1700/1.4/240 and 1700/1.8/240 first; both made late-game gaps unreachable when pulling out of a dive (272 and 128 of 361 at 180 s, falling 200 px/s) | uncommitted on `951f2dd` | 0.1 s tap from a hover 26 → 19 px; hover to full climb 0.19 → 0.26 s. Reachability sweep at 180 s: 4/361 unreachable falling 200 px/s (was 3), 33/361 falling 300 px/s (was 5), 0 at 120 and 150 s. game-tester PASS WITH NOTES. **Awaiting my hands-on check on phone and PC** |
| 12 | Session 9 (classmate, then me): couldn't hear the dog; the meow was very noticeable | Bark delayed by `BARK_DELAY` 0.15 s after the chime (pausable timer); dog volume -1 → +2 dB. Cause: bark and chime started together and the bark's energy (first ~60 ms) sat under the chime's loudest part | uncommitted on `951f2dd` | game-tester: bark starts ~0.15 s after the chime, pause holds it, no errors on restart/death. **Awaiting my listening check on real speakers and a phone** |

---

## Sessions

### Session 1: 2026-11-28 (self-playtest)
**Tester:** me (developer) | **Build:** Step 3 working tree (on top of `b5551af`; fix committed in `dfe9b4b`) | **Device:** Godot editor, laptop

**Observations:**
- The scrolling and parallax looked smooth (confirms the Step 3 Check by eye).
- The hero grew when I held `fly` and shrank when I let go. The released size looked right.

**Problems found:**
- Hero frames were at different scales: the fly frames were ~1.27× and the hurt frame ~1.37× larger than the fall frame (measured by suit and skin pixel area).

**Change:** see iteration row 2 and DEVLOG "Phase 1 Step 3 self-playtest, hero size fix". I first tried scaling the fall frame up 1.27×, then dropped that because I preferred the smaller size.

(The question list above is for outside testers; it didn't apply to this self-test.)

### Session 2: 2026-11-28 (self-playtest)
**Tester:** me (developer) | **Build:** Step 6 working tree (spawner; later committed as `6f5f7ee`) | **Device:** Godot editor, laptop

**Quotes (my notes):**
- "A couple of the civilian spawn points were not possible to get without the character dying."
- "The speed increases too fast when the player plays for a short amount of time."

**Problems found:**
- Some risky civilians near zappers were placed where the hero couldn't reach them and survive, even though the Step 6 checker's clearance test (≥60 px from the beam) passed.
- The linear speed ramp (320 → 720 px/s over 120 s) felt too fast early: 420 px/s by 30 s.

**Changes:** iteration rows 3 and 4, and DEVLOG "Step 6 follow-up". Both still need my hands-on recheck to fill in the result.

(The question list above is for outside testers; it didn't apply to this self-test.)

### Session 3: 2026-11-29 (self-playtest)
**Tester:** me (developer) | **Build:** Step 6 follow-up working tree (later committed as `6f5f7ee`) | **Device:** Godot editor, laptop

**Quotes (my notes):**
- "the flying speed is still to high, it should start off slower and gradually increase at the player survives"
- "The taxi sshould be on the ground"

**Problems found:**
- Row 4's eased ramp still started at 320 px/s, which was too fast at the start.
- The burning taxi floated in a tractor bubble, which didn't make sense for a car.

**Changes:** iteration rows 5 and 6, and DEVLOG "Step 6 follow-up", Round 2. I also approved +2 points for the riskier taxi and pod. Still needs my hands-on recheck.

(The question list above is for outside testers; it didn't apply to this self-test.)

### Session 4: 2026-11-29 (self-playtest)
**Tester:** me (developer) | **Build:** Step 6 follow-up round 2 working tree (later committed as `6f5f7ee`) | **Device:** Godot editor, laptop

**Quotes (my notes):**
- "the cat should say mew instead of help and the dog should make a bark."
- "The speed is now more appropriate."
- "The civilians in the taxis are impossible to save since the hero just reaches the ground."
- "When the hero goes from fall to flying again, try to make it a little easier, as it takes a little longer to get him back up."
- "Increase the collision boundary for the civilians since I notice that I sometimes get within a respectable distance but I'm not able to save them because the boundary is too narrow."

**Problems found:** taxi grab zone unreachable above the street; dive recovery too slow; grab radius too tight; animal labels.

**Changes:** row 5 confirmed; rows 7–10, and DEVLOG "Step 6 follow-up", Round 3. Still needs my hands-on recheck.

### Session 5: 2026-11-29 (self-playtest)
**Tester:** me (developer) | **Build:** Step 7 working tree (difficulty ramp + alien beams) | **Device:** Godot editor, laptop

**Quotes (my notes):**
- "the lasers feel fair, gives player enough time to react"

**Result:** Step 7 Check passed on fairness and reaction time; no tuning change needed.

### Session 6: 2026-11-29 (self-playtest)
**Tester:** me (developer) | **Build:** Step 8 working tree (menus, HUD, saving) | **Device:** Godot editor, laptop

**Quotes (my notes):**
- "start screen looks great, instructions are on point, the game buttons work, score is stil saved which is great, new effects for saving civilians and for crashing is gret. The game over screen looks good as well"

**Result:** Step 8 Check passed: the full loop works (title, How to Play, play, game over, restart/menu buttons), and the best score persisted across a relaunch. Rescue popups and the crash shake/flash read well. No changes needed.

### Session 7: 2026-11-29 (self-playtest)
**Tester:** me (developer) | **Build:** sound + music + mute toggle (Phase 2 backlog #1) | **Device:** Godot editor, laptop

**Quotes (my notes):**
- "playtest went well, all audio works flawlessley, the audio on and off feature works as intended"

**Result:** all sound effects and both music tracks play at the right moments, the mix (music -11 dB, thrust -17 dB) is fine, and SOUND: ON/OFF and the M key mute and unmute as intended. No changes needed.

### Session 8: 2026-11-29 (self-playtest, web build)
**Tester:** me (developer) | **Build:** local web build in the browser | **Device:** Chrome, laptop

**Observation:** the title screen's BEST / RUNS / SAVED line was faded and hard to read over the street. I also wanted the third stat to be my last run's score instead of the lifetime total.

**Change:** the stats now sit on a dark outlined bar with white labels and yellow numbers, and the third stat changed from the lifetime rescue total to **LAST**, the score of my most recent run (new `last_score` in `GameManager`, saved in save.cfg; the total is still saved, just not shown). I wanted to see how my last run compares with my best. `scripts/game_ui.gd` `_build_stats_bar()`. Web build re-exported.

**Follow-up change (same session):** I asked for a way to reset everything. The title now has a **RESET** button next to SOUND (both half-width so the menu still fits above the stats bar). First press shows a red "SURE?", and a second press within 3 s wipes best, runs, last and total rescued (`GameManager.reset_stats()`); the sound setting is kept. Waiting 3 s or moving focus away cancels it.

### Session 9: 2026-11-30 (first outside playtest)
**Tester:** a classmate | **Build:** the game as of `951f2dd`, before these fixes | **Device:** his phone (touch) and his computer

This was the first time anyone besides me played the game, and the first time it was played on a touchscreen.

TODO(ask): how did he get the build onto his phone (local web server, a shared link, itch draft)? Did he figure out the controls without my help? Any scores?

**Quotes (his words, as I noted them):**
- The game was "sensitive to touch".
- "the acceleration was too quick" (in the beginning).
- The dog sound didn't seem to work, while the meow was very noticeable.

**Problems found:**
- Short taps moved the hero too far. A 0.1 s tap from a hover rose 26 px, and the hero went from falling to full climb in about 0.25 s.
- The dog bark was inaudible. I listened afterwards and couldn't hear it either.

**Changes:** iteration rows 11 (thrust retune) and 12 (dog bark), and DEVLOG "2026-11-30: First outside playtest". Both are awaiting my hands-on confirmation.
