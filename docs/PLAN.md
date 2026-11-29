# Rush Hour Rescue: Project Plan

**Course:** CISC 3667 Final Project
**Due:** Tuesday, December 1, 2026, before class
**Presentations:** December 1–10 (8–10 minutes, including a live demo)
**Engine:** Godot 4.7 (GDScript, Compatibility renderer), web export to itch.io
**Repo:** https://github.com/ragib-nehal/rush-hour-rescue

## Deliverables

- A playable game submitted to the [CISC 3667 Class Game Jam](https://itch.io/jam/cisc-3667-f26-final-project-submission). The itch page needs the title, a description, the controls, and the engine used.
- A Game Design Document with 10 sections (see `GDD.md`).
- Playtesting and iteration documentation.
- Source files (this repo).
- The final presentation.

## Concept

Rush Hour Rescue is a 2D one-button endless flyer set in New York City during an alien attack. The player controls an original hero. Holding fly (Space, click, or tap) thrusts the hero upward, and releasing it lets them fall. The player dodges laser obstacles and rescues civilians on the way.

- **Goal:** rescue as many civilians as possible. People Points come only from rescues.
- **Losing:** hitting a laser or the street ends the run. The hero can touch the top of the screen but can't fly above it.
- **Progression:** a hidden survival timer increases scroll speed and obstacle density. New hazards appear as the run goes on.
- **Key decision:** many civilians sit near danger, so the player has to judge whether a rescue is worth the risk.

## Tech Stack

- Godot 4.7.2 with GDScript, a 2D-only project.
- Compatibility renderer, for the best WebGL2 browser support.
- 480×270 internal viewport (pixel art), with stretch mode `viewport` and aspect `keep`. The desktop window is 1440×810 (3×). *(Changed 2026-11-28 from 1280×720 / `canvas_items`; see DEVLOG.)*
- The Web export preset has thread support turned off, so it runs on itch.io without special headers.
- A `ConfigFile` at `user://save.cfg` stores the high score and stats. On the web build it is kept in browser storage.
- Art comes from CC0 packs (Kenney, OpenGameArt) plus shapes drawn in code, all credited in the GDD.
- Tooling: the Godot CLI, a local MCP bridge (`tools/mcp-godot`), and Playwright for browser testing.

## Phase 1: Playable Version (Nov 27)

Each step ends with something you can run and check, and gets its own commit.

1. **Project setup**
   - Add the input actions: `fly` (Space, Up, W, left mouse button, and touch through mouse emulation) and `pause` (Esc, P).
   - Add the `GameManager` autoload.
   - Set up the Web export preset.
   - *Check:* the project opens with no errors.
2. **Hero movement** (the most important step)
   - Build `Player.tscn` from a CharacterBody2D with a collision shape and a placeholder visual.
   - Holding fly applies thrust. Releasing it applies gravity. Rise and fall speeds are capped.
   - The hero is clamped at the ceiling. Touching the street emits `died`.
   - The hero tilts with velocity, and a trail shows while flying.
   - Expose the tuning values as `@export` variables.
   - *Check:* in a test scene, tune until the movement feels good before moving on.
3. **Scrolling NYC background**
   - Draw a dusk sky, two parallax building layers with windows, a street with lane lines, and the mothership.
   - The scroll speed is driven by `GameManager`.
   - *Check:* the background scrolls smoothly with no seams.
4. **Zapper lasers**
   - Build `Zapper.tscn`, a beam between two emitters.
   - Length and angle are configurable (0°, 90°, ±45°).
   - The hitbox is slightly thinner than the glow, so near-misses feel fair.
   - Zappers scroll left, free themselves offscreen, and kill on contact.
   - *Check:* hits end the run and near-misses don't.
5. **Civilians and scoring**
   - Build `Civilian.tscn`, a waving New Yorker with a "HELP!" bubble who bobs gently.
   - On contact, call `GameManager.rescue()`, which adds 1 point and frees the civilian.
   - *Check:* rescues count, and civilians can't be rescued after the hero dies.
6. **Spawner**
   - Space spawns by distance traveled rather than time, so gaps stay fair as speed rises.
   - Pattern A is a zapper plus a risky civilian placed 60–120 px from the beam.
   - Pattern B is a free group of 2–4 civilians in an arc.
   - The run starts with about 3 seconds before the first spawn.
   - *Check:* a 2-minute run has no impossible layouts and no civilians inside beams.
7. **Difficulty ramp**
   - The hidden timer raises speed from 220 to 650 px/s over 3 minutes (eased curve). *(Updated 2026-11-29: originally 320 → 720 px/s over 2 minutes; slowed after my Session 2 and 3 playtests, see DEVLOG Step 6 follow-up.)*
   - Gaps shrink and zappers get longer.
   - Civilian placement shifts from mostly safe to mostly risky.
   - New content at 25 seconds: an alien beam that shows a warning line, then fires across the screen.
   - *Check:* the first 30 seconds feel relaxed, and minute 2 feels intense but survivable.
8. **Menus, HUD, and saving**
   - Title screen: Play, How to Play, the best score, and Quit (hidden on the web build).
   - Instructions screen.
   - HUD: People Saved with a pop animation, the best score, and a start hint.
   - Pause menu (Esc).
   - Feedback: a "+1" popup and particles on each rescue, and screen shake and a flash on death.
   - Game Over screen: score, "NEW BEST!", Restart (Space works), and Main Menu. Inputs are ignored for 0.5 s so a held Space doesn't skip the screen.
   - Save the high score, runs played, and total rescued.
   - *Check:* the full loop works, and the best score persists across relaunches.
   - *(Status 2026-11-29: built, committed as `c47e123`; game-tester PASS WITH NOTES. Relaunch check passed in my hands-on test, see PLAYTESTING Session 6.)*
9. **Web build and itch.io draft**
   - Export to `build/web/` (which is gitignored) and test on a local server.
   - Upload a draft to itch.io as browser-playable, with an integer-multiple viewport of 960×540 (2× the 480×270 internal size) and fullscreen enabled. *(Changed 2026-11-28 from 1280×720.)*
   - *Check:* the game plays in an incognito window, and the high score persists after a reload.
   - *(Status 2026-11-29: partial. Web export plus local Chromium test passed: 0 console errors, and the save persists across a reload. The itch.io draft and incognito test are deferred by my choice. See DEVLOG Step 9.)*

**Phase 1 is done when** a stranger can open the itch link, learn how to play, play, and restart without help.

## Phase 2: Playtest and Iterate (Nov 28–29)

- Run at least 3 playtesters (friends or classmates). Log observations, quotes, and changes in `docs/PLAYTESTING.md`.
- Tune the game feel: thrust, gravity, the speed curve, and the beam warning time.
- Add backlog features in priority order, based on feedback:
  1. Sound effects and music, plus a mute toggle.
     *(Status 2026-11-29: built (uncommitted), headless and web tests passed. I still need to listen and check the mix. See DEVLOG.)*
  2. An energy meter and one powerup (a shield).
  3. A jet obstacle.
  4. A boss fight, only if everything else is done.
- Polish:
  - Screen shake.
  - Pause improvements.
  - Lasers that colorblind players can tell apart by shape as well as color.
  - Swapping placeholder art for CC0 sprites.

## Phase 3: Ship (Nov 30–Dec 1)

- Export the final web build and publish the itch page with the title, description, controls, "Made with Godot 4.7", and a cover image.
- Submit to the jam.
- Test the link in an incognito window and on a second machine.
- Complete the GDD, including a table that maps the 8 development concepts to their implementation.
- Prepare the presentation slides:
  - An intro.
  - The core loop.
  - The process.
  - One challenge.
  - Changes driven by playtesting.
  - A live demo.

## The 8 Development Concepts

| # | Concept | Where it's implemented |
|---|---------|------------------------|
| 1 | Player input | Hold or release `fly` to control altitude, plus the pause and menu controls |
| 2 | Dynamic/autonomous behavior | Scrolling zappers, bobbing civilians, alien beams, the spawner |
| 3 | Game logic and state | `GameManager` tracks score, elapsed time, speed, and the run state |
| 4 | Interactions between elements | Area2D collisions: hero and zapper, hero and civilian, hero and beam |
| 5 | Player feedback | "+1" popups, particles, HUD pop, screen shake, death flash, warning lines |
| 6 | Progression/difficulty | The hidden timer ramps speed, density, and risk, and the beams unlock |
| 7 | UI and navigation | Title, Instructions, HUD, Pause, and Game Over screens |
| 8 | Persistence | `ConfigFile` save of the high score, runs played, and total rescued |
