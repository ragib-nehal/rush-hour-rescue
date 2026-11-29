# Playtesting and Iteration

This file is the evidence for GDD section 8 and for the "Playtesting and Iteration" rubric item (10 pts).

## Who playtests

The brief doesn't say who has to playtest or how many sessions are needed. The rubric asks for "evidence of feedback and meaningful improvements", and the presentation asks for "changes you made based on playtesting, feedback, or development". So my own playtests count when they lead to a change and a result. Outside playtests make the evidence stronger. I plan to have a friend play once the game is minimally playable (around Step 6–8). The jam section also says to check that other players can access and play the game without my help, which needs at least one outside tester on the web build.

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
