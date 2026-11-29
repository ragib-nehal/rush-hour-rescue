# Development Log

A dated record of decisions, challenges, and tuning changes. It feeds into GDD sections 3–5, 7, and 9, and into the presentation.

## Entry template

```
## YYYY-MM-DD: <step / milestone>

**What was built:**
-

**Design decisions (and why):**
-

**Challenges and how they were solved:**
-

**Tuning changes (before → after):**
-

**Screenshots:** docs/screenshots/<file>.png
```

---

## 2026-11-26: Planning and setup

**What was built:**
- Created the Godot 4.7 project, the git repo, and the GitHub remote (`rush-hour-rescue`).
- Copied in the local Godot MCP bridge from the Collect the Coins lab.

**Design decisions (and why):**
- **Engine:** stayed with Godot, as chosen in Check-In #2. The scene and node structure fits this game, the web export templates were already installed, and the Collect the Coins lab had already exported to the web successfully.
- **Renderer and threads:** chose the Compatibility renderer and turned thread support off for the web build, so the game runs in any browser on itch.io without special server headers.
- **Hero:** replaced Superman with an original hero so the game meets the originality requirement and avoids using copyrighted characters.
- **Art:** using free CC0 asset packs plus shapes drawn in code, so art doesn't hold up gameplay work.
- **Scope:** building the simple playable version first. Powerups, sound, jets, and bosses wait until after the first playtest.
- **Name:** chose *Rush Hour Rescue*.

## 2026-11-27 / 11-28: Art and audio gathering

**What was built:**
- Built an asset library in `docs/art/`: 13 CC0 packs from OpenGameArt covering the city background, characters, UFOs and drones, effects, UI, fonts, music, and sound effects. Sources and licenses are in `docs/art/README.md`.
- Generated the custom art with ChatGPT: the hero in 4 poses, plus the emitter, orb, shield, street, icon, and cover. The originals are in `docs/art/generated/`.
- Processed the AI art into clean pixel sprites in `assets/sprites/`.

**Design decisions (and why):**
- **Pixel art style:** free CC0 pixel packs are plentiful, and the chunky look hides small style differences between packs.
- **Alien drones instead of jets:** every free jet sprite I found was top-down, which doesn't fit a side-scroller. Drones also fit the alien-attack theme better.
- **Internal resolution of 480×270, scaled up:** a mockup showed that the background (240×135 at 2×) and the hero sprites (about 83×35 at 1×) mix well at this size.
- **`.gdignore` in `docs/art/`:** keeps 500+ unused library files out of Godot's import step and out of the web build.

**Challenges and how they were solved:**
- **Kenney.nl blocked automated downloads.** Used the OpenGameArt mirrors instead.
- **AI "pixel art" wasn't on a true pixel grid.** It was upscaled by uneven factors of about 12–50× with soft edges. I wrote a script that finds the real grid by lining up color edges, samples the center of each cell, and hardens the transparency. My first attempt (best-error fitting) picked grid cells that were too small, so I switched to edge alignment.
- **Converting the music to OGG failed** because the local ffmpeg has no Vorbis encoder. Used the official MP3 versions instead (about 6 MB instead of 48 MB of WAV).
- **The street strip's road was semi-transparent and came out squashed** because different cell sizes were fit for width and height. Resampled it with a single uniform cell size and filled the road with asphalt. It now tiles seamlessly.

## 2026-11-28: Phase 1 Step 1, project setup

**What was built:**
- **Input actions** in `project.godot`: `fly` (Space, Up, W, left mouse button; touch works through `emulate_mouse_from_touch`) and `pause` (Esc, P). One action covers keyboard, mouse, and phone so the game stays one-button everywhere.
- **`GameManager` autoload** (`scripts/game_manager.gd`):
  - Run state as an enum: `MENU`, `PLAYING`, `PAUSED`, `GAME_OVER`, with signals `run_started`, `run_ended(score, is_new_best)`, `score_changed`, `state_changed`.
  - Score: `rescue()` adds 1 point, but only while `PLAYING`.
  - Hidden survival timer `elapsed`, which only counts while `PLAYING` (not while paused).
  - Scroll speed: `lerp(320, 720, elapsed / 120)` px/s, clamped once the 120 s ramp is done. `difficulty()` returns that 0→1 value for later steps to use.
  - Pause toggle on `pause`. The manager runs with `PROCESS_MODE_ALWAYS` so it can still unpause while the tree is paused.
  - Save: `ConfigFile` at `user://save.cfg` stores `best_score`, `runs_played`, `total_rescued`. It loads on startup and saves in `end_run()`.
- **Web export preset** (`export_presets.cfg`): `variant/thread_support=false`, output `build/web/index.html`.
- **Display settings:** internal viewport 480×270, stretch mode `viewport`, aspect `keep`, window 1440×810 (3×). The texture filter stays Nearest.

**Design decisions (and why):**
- **480×270 internal resolution (approved today):** the art mockup (`docs/screenshots/2026-11-28_art_mockup.png`) showed that the background pack and the hero sprites mix cleanly at this size. Stretch mode `viewport` renders at 480×270 and then scales the whole frame, so pixels stay square and nothing is drawn between pixels. The 1440×810 window is an exact 3×. This replaces the 1280×720 / `canvas_items` setup in the original plan.
- **Difficulty driven by time, not by score:** the timer is hidden, so the player feels the game speed up without having to watch a clock. Score comes only from rescues, so rescues and survival are separate goals.
- **`rescue()` and `end_run()` are ignored outside `PLAYING`:** this makes it impossible to score after dying, or to end a run twice (which would count a run twice in the stats).
- **Civilians will be AI-generated (decided today):** the GrafxKid sprites looked too simple next to the ChatGPT hero, so I'll generate 2–4 civilian variants with ChatGPT (prompt #5, a 24×32 waving civilian) and clean them up with `tools/art/depixel.py`, the same way as the hero.
- **MCP editor bridge moved to port 8766** (`project.godot` `[ai_mcp_bridge]` and `.mcp.json`) so it doesn't clash with the Collect the Coins lab, which uses 8765.
- **The `game-tester` and `docs-supervisor` subagents now run automatically after each step**, so testing and documentation happen at the same time as the code.

**Challenges and how they were solved:**
- **Pause could lock the game:** when `get_tree().paused = true`, normal nodes stop processing input, so nothing would be left to unpause. I avoided this by setting `GameManager` to `PROCESS_MODE_ALWAYS` (see the comment in `_ready()`).
- **MCP port clash** with another project's editor bridge on 8765. Solved with the project-level port override described above.
- No other setup problems. The export preset copied over from the lab without trouble.

**Check result:**
- The project loads headless with no errors.
- A scripted smoke test passed: the score counts up, `rescue()` does nothing after the run ends, and `scroll_speed()` is 520 px/s at 60 s (the halfway point of 320→720).

**Tuning changes (before → after):**
- Viewport: 1280×720, `canvas_items` → 480×270, `viewport`, window 1440×810.
- Starting values (not yet playtested): speed 320 → 720 px/s over 120 s.

**Deviation from PLAN.md:** Phase 1 was planned to finish on Nov 27. Step 1 finished on Nov 28, so I'm about 1–2 days behind. Phase 2 playtesting (Nov 28–29) will have to overlap with Phase 1 Steps 2–9.

**Screenshots:** none (no visible change in this step).

## 2026-11-28: Phase 1 Step 2, hero movement

**What was built:**
- **Hero** (`scenes/player.tscn`, `scripts/player.gd`): a `CharacterBody2D`. Holding `fly` thrusts upward; when I let go, gravity takes over. It emits `died` when it touches the street (y = 248).
- **Ceiling clamp:** the hero can't leave the top of the screen. A 10 px `ceiling_margin` keeps the sprite's hair visible.
- **Sprite tilt:** ±18°, smoothed (`tilt_smoothing` = 10). It follows vertical velocity.
- **Animations** from the ChatGPT hero sprites: fly (2 frames), fall, hurt. An orange particle trail shows only while thrusting.
- **Idle hover bob** (3 px at speed 3) until the run starts.
- **Test bed** (`scenes/test_player.tscn`, `scripts/test_player.gd`), set as the main scene for now: a placeholder sky, street and curb, plus a debug label that shows velocity, time and speed. The first press starts the run. After death there is a 0.5 s input lockout, then a press restarts.
- **Step 1 fixes from the tester:** `GameManager.set_paused` no longer "resurrects" a finished run, and the web export now excludes the editor-only folders (`exclude_filter="addons/*, tools/*"` in `export_presets.cfg`).

**Design decisions (and why):**
- **Only the sprite rotates, not the body.** Tilting the whole `CharacterBody2D` also tilted the hitbox, which made collisions feel unfair. Now the tilt is purely visual.
- **The hitbox is a capsule smaller than the sprite** (radius 7, length 40 on an 83×35 sprite), so near-misses that look like misses really are misses.
- **All movement values are `@export`**, so I can tune the feel in the Inspector without editing code.
- **Thrust is stronger than gravity** (1500 vs 950 px/s²), and both directions have speed caps (rise 230, fall 300 px/s). These are untested starting guesses. Thrust has to beat gravity, so holding gives a net upward acceleration of 550 px/s². The fall cap is higher than the rise cap so that letting go feels decisive and climbing stays controllable. Both get tuned in playtesting.
- **0.5 s restart lockout:** this comes from PLAN.md Step 8. It stops a held or mashed button from skipping straight past the death into a new run.

**Challenges and how they were solved:**
- **The hero's head went offscreen at the ceiling.** The first screenshot showed that clamping by the hitbox let the sprite's hair stick out past the top, because the sprite is taller than the hitbox. I added the 10 px `ceiling_margin`.
- **The tilted hitbox** (see above). Fixed by rotating only the sprite.
- **Autoload timing in the test harness:** the scripted test had to wait one frame before `GameManager` was registered.
- **"No main scene defined" error** when pressing Play. Fixed by setting `test_player.tscn` as the main scene until the real game scene exists.

**Check result:**
- In a scripted headless run, holding `fly` reaches the ceiling. Releasing from there hits the street in about 0.93 s, which ends the run.
- **Hands-on test (me, in the Godot editor):** everything worked. But the hero didn't climb fast enough when I pressed Space, so it took more effort than it should to stay in the air. Fixed by the thrust change below.

**Tuning changes (before → after):**
- Starting values: thrust 1500 px/s², gravity 950 px/s², max rise 230 px/s, max fall 300 px/s, ceiling margin 0 → 10 px, tilt ±18°.
- **After my hands-on test (flying felt unresponsive):**
  - thrust 1500 → **2300** px/s², so the net upward acceleration went from 550 to 1350 px/s².
  - max rise speed 230 → **260** px/s.
  - Measured from a full-speed fall: the hero stops falling in 233 ms (was about 545 ms) and reaches full climb speed in 416 ms (was about 965 ms).
  - **Result:** I retested in the editor, and the movement feels right now. Step 2's Check (movement feels good) passes. This is a self-test, not an outside playtest.

**Screenshots:** `docs/screenshots/2026-11-28_hero_movement.png` (1× 480×270, hero rising with the trail)

## 2026-11-28: Phase 1 Step 3, scrolling NYC background

**What was built:**
- **Background scene** (`scenes/city_background.tscn`, `scripts/city_background.gd`): four City Parallax layers (Gustavo Saraiva, CC0), copied to `assets/backgrounds/` as `city_sky/far/mid/near.png`. Each is drawn at 2× (240×135 → 480×270, a full screen).
- **Parallax speed factors** (fraction of world speed): sky 0.02, far 0.1, mid 0.25, near 0.45. The further back a layer is, the slower it moves, which gives depth.
- **Street strip** (`assets/sprites/street_tile.png`, the ChatGPT brownstones, sidewalk and road) along the bottom at speed factor 1.0, the full world speed, so it will line up with obstacles and civilians.
- **Scroll speed comes from `GameManager`:** `scroll_speed()` while `PLAYING`, a slow 40 px/s idle (`idle_speed`) in `MENU`, and 0 on game over. Everything freezes while paused.
- **Custom `ScrollLayer`** (`scripts/scroll_layer.gd`) does the tiling instead of Godot's `Parallax2D` (see Challenges).
- **Mothership** (`scripts/mothership.gd`), drawn in code at pixel scale, as PLAN.md said: a 220×26 saucer hull with a dome, a chase pattern of rim lights, a slow 2 px bob and a faint tractor-beam glow. It's decoration only.
- **Death line** moved from y = 248 to **250** (`street_y` in `scripts/player.gd`) to match the top edge of the sidewalk in the art. I measured it from the tile's pixels.
- **Pixel snapping** on: `2d/snap/snap_2d_transforms_to_pixel=true` in `project.godot`, so the art doesn't shimmer while scrolling.

**Design decisions (and why):**
- **I drew the mothership in code instead of using the UFO Boss Set's BigUFO.** That art is smooth, high-resolution gradient art and it clashed with the pixel style. A code-drawn saucer stays on the 480×270 pixel grid and is easy to recolor.
- **The street moves at full world speed and the skyline layers move slower.** The street is the "ground" the hero flies over, so it has to match the obstacles and civilians that come in Steps 4–5.
- **The background keeps moving slowly (40 px/s) in the menu**, so the title screen isn't static, and it **stops dead on game over**, so the death reads clearly.

**Challenges and how they were solved:**
- **Gap in the street with `Parallax2D`.** The built-in node only drew enough copies to cover part of the screen. Once the 180 px street tile scrolled past about 90 px, a gap of up to about 110 px opened at the right edge. I found it by sampling road pixels over 40 frames. I replaced `Parallax2D` with my own small `ScrollLayer` that draws as many tile copies as the screen needs, with offsets floored to whole pixels. Re-running the same 40-frame sample showed **0 gaps**.
- **The mothership was invisible at first.** Its hull color `#1a1030` nearly matched the night sky, so only the lights showed. I re-colored it to a lighter gray-purple metal (`#5b5470`) with a dark underside (`#2e2840`), a rim highlight (`#a49cbc`) and a glowing dome window, and moved it down a little so it reads as a saucer.

**Check result** ("scrolls smoothly with no seams"):
- No seams: verified by the 40-frame pixel sampling test (0 gaps after the fix).
- Smoothness by eye: **checked by me in the editor.** The scrolling and parallax looked smooth, so the Check passes.

**Tuning changes (before → after):**
- Death line y: 248 → 250.
- Mothership hull: `#1a1030` → `#5b5470`, moved slightly lower.
- Parallax factors 0.02 / 0.1 / 0.25 / 0.45 and the 40 px/s idle speed are starting values, not playtested.

**Deviation from PLAN.md:** I swapped the planned BigUFO sprite for a code-drawn mothership, and `Parallax2D` for a custom `ScrollLayer`. Both are explained above.

**Screenshots:** `docs/screenshots/2026-11-28_scrolling_city.png` (1× 480×270, mid-run with the hero, the parallax layers and the mothership)

## 2026-11-28: Phase 1 Step 3 self-playtest, hero size fix

**Playtest (me, in the editor):** the scrolling and parallax looked great. But the hero visibly "expanded and shrank" each time I held `fly` and let go. The released (falling) size looked right.

**Cause:**
- The ChatGPT hero frames were generated at different scales. Measured by suit and skin pixel area: the fly frames were about **1.27×** larger than `hero_fall`, and `hero_hurt` about **1.37×** larger. `hero_fly_2` was within about 3% of `hero_fly_1`.

**What I tried first:**
- Scaling `hero_fall` up 1.27× to match the fly frames. I dropped this because I preferred the smaller size.

**Final fix:**
- Downscaled the fly and hurt frames (nearest neighbour) to match `hero_fall`, as new files. The originals are untouched:
  - `assets/sprites/hero_fly_1_small.png` 65×28
  - `assets/sprites/hero_fly_2_small.png` 65×30
  - `assets/sprites/hero_hurt_small.png` 49×38
- `scenes/player.tscn` now uses the `_small` frames.
- Added per-frame sprite offsets (`FRAME_OFFSETS` in `scripts/player.gd`, measured from the suit's centroid), so the body doesn't jump sideways when frames swap: fly frame 2 (2, -1), fall (-1, -1).

**Tuning changes (before → after):**
- Hitbox capsule: radius 7 → **6**, length 40 → **32**, position x 4 → 3, to match the smaller sprite.
- Thrust trail position x: -30 → **-24**.

**Result:**
- The hero now stays the same size when switching between flying and falling. The scripted movement test still passes.
- Logged as Session 1 in `docs/PLAYTESTING.md` (self-playtest).

**Screenshots:** `docs/screenshots/2026-11-28_hero_size_fix.png` (4× zoom). The top row is before: holding fly on the left, released on the right. The bottom row is after the fix, with the same two states now the same size.

## 2026-11-28: Phase 1 Step 4, zapper lasers

**What was built:**
- **Zapper** (`scenes/zapper.tscn`, `scripts/zapper.gd`): a laser beam between two emitters, which use the ChatGPT `zapper_emitter.png` (turned so its long axis follows the beam; the second one is flipped).
- **Length and angle are configurable** (`@export length`, `angle_deg`, plus `configure()` for spawners). 0°, 90° and ±45° all work.
- **The beam is drawn in code:** a 4 px pink beam (`#ff3fa8`) with a 2 px bright core (`#fff0fa`) and a magenta glow that pulses between about 6.75 and 9 px wide.
- **Hitbox** (`Area2D` built in `_build_hitbox()`): a 4 px-thick rectangle along the beam plus a 6 px-radius circle on each emitter. Touching it calls `Player.die()`.
- **Behaviour:** zappers scroll left at `GameManager.scroll_speed()`, stop moving on game over (like the background), and free themselves once they are 24 px past the left edge.
- **Death fall** (`scripts/player.gd`): when hit, the hero gets a small upward pop (velocity y = -60 px/s), then falls under gravity (capped at 1.5× max fall speed, 450 px/s) and stops on the street.
- **Temporary test launcher** in `scripts/test_player.gd`: a random zapper every 1.6 s, length 60–110 px, angle picked from 0°/90°/±45°, placed fully between the ceiling and the sidewalk, drawn behind the hero. Step 6's distance-based spawner replaces it.

**Design decisions (and why):**
- **I didn't use the UFO Set's `laser_beam.png`.** It's a smooth 16×1000 high-res strip that would clash with the pixel style. Same reasoning as the code-drawn mothership in Step 3.
- **The deadly part (4 px) is narrower than the visible glow (up to 9 px).** If only the glow brushes the hero, it's a near-miss the player survives. That makes close calls feel fair, as PLAN.md asked.
- **The emitters are deadly too (6 px radius)**, so flying into the end of a zapper isn't a free pass.
- **The hero falls to the street after a hit instead of freezing in mid-air.** Before this step, nothing could kill the hero in mid-air, so a zapper hit just froze it where it was. The pop and fall are new death feedback. A hero frozen in mid-air looked like the game had hung. The pop-and-fall makes it clear the hit landed and the run is over, and the hero lands on the street, the same place a normal crash ends.

**Challenges and how they were solved:**
- **The screenshot test script wouldn't compile.** It referenced the `Zapper` class name directly. In a standalone `SceneTree` script, class references are compiled before the autoloads exist, so `GameManager` (used inside `zapper.gd`) wasn't found. I fixed it by checking with `has_method()` instead of the class name. This was a problem in the test harness, not in the game.

**Check result** ("hits end the run and near-misses don't"), scripted headless test with the hero held still (hitbox spanning y 115–127):
- Beam through the chest → dies.
- Beam core 2 px below the hitbox, glow overlapping the hero → survives.
- Beam core 2 px above the hitbox → survives.
- Core touching the hitbox edge → dies.
- Vertical zapper sweeping through the hero → dies after 0.55 s.
- After game over the zapper moves 0 px.
- A diagonal zapper frees itself once offscreen.
- All passed.
- TODO(ask): hands-on check in the editor. Do near-misses *feel* fair, and does the death fall look right? Is the 1.6 s test interval readable at 320 px/s?

**Tuning values** (starting values, not playtested yet): hit thickness 4 px, glow 9 px, emitter kill radius 6 px, pulse speed 14, death pop -60 px/s, test length 60–110 px, test interval 1.6 s.

**Screenshots:** `docs/screenshots/2026-11-28_lasers.png` (1× 480×270: all 4 angles, the hero and the city)

## 2026-11-28: Phase 1 Step 5, civilians and scoring

**What was built:**
- **Civilian** (`scenes/civilian.tscn`, `scripts/civilian.gd`): a New Yorker floating in a green "tractor beam" bubble, waving one arm, with a white "HELP!" speech bubble above the head. They bob gently (3 px at speed 2.2; the bob phase is randomised so civilians don't move in sync) and the arm waves at speed 4.
- **Placeholder art:** the person is drawn in code (12×20 px, 4 colour variants of skin/shirt/hair) until my ChatGPT civilian sprites arrive. An `@export sprite_frames` slot (with a "wave" animation) is ready, and the placeholder turns itself off when it's set.
- **Rescue:** touching a civilian calls `GameManager.rescue()` (+1 People Point) and removes them. A guard stops one civilian counting twice, and civilians can't be rescued after the hero dies or outside a run.
- **Font:** Public Pixel (GGBotNet, CC0) copied to `assets/fonts/PublicPixel.ttf`, with antialiasing turned off on import so it stays crisp. Used for the "HELP!" text.
- **Refactor:** a new `ScrollingObject` base class (`scripts/scrolling_object.gd`) holds the scroll-with-the-world and free-when-offscreen logic. `Zapper` and `Civilian` both extend it, so `zapper.gd` got shorter (11 lines removed).
- **Test scene:** the temporary launcher now also sends a civilian every 1.1 s. The debug label shows People Saved, and the best score on death. The real spawner comes in Step 6 and the real HUD in Step 8.

**Design decisions (and why):**
- **Rescue radius 13 px vs the zapper's 4 px deadly core.** This asymmetry is on purpose: grabbing people should feel easy and dodging lasers should feel tight. The player is rewarded for flying toward civilians, and only punished for real laser contact.
- **The tractor bubble explains why civilians float in mid-air:** the mothership is abducting them and the hero grabs them back. It ties the rescue to the alien-attack theme. (Suggested to me as optional flavour; TODO(ask): do I keep it?)
- **"HELP!" bubbles** make civilians read as targets at a glance, at 320+ px/s, before any "+1" popup exists (Step 8).

**Challenges and how they were solved:**
- **My test scripts deleted my real save file.** After each run they removed `save.cfg` to clean up, which also wiped my own save (12 runs of test-scene stats from my F5 sessions). No real game data was lost, since there's no real game yet, but I changed the process: tests now back up the save first and restore it afterwards, and this is now a rule in `CLAUDE.md`.

**Check result** (scripted headless test):
- A touch gives score 1 and frees the civilian.
- Two civilians at once give +2.
- A civilian 60 px away is not rescued.
- After death, a civilian on the hero is not rescued and the score stays put.
- A civilian scrolling into the hero is rescued in 0.52 s.
- All passed.

**Tuning values** (starting values, not playtested yet): rescue radius 13 px, bob 3 px at speed 2.2, wave speed 4, HELP! text size 8, test interval 1.1 s.

**Screenshots:** `docs/screenshots/2026-11-28_civilians.png` (1× 480×270: the hero, a vertical zapper and all 4 civilian variants with HELP! bubbles)

## 2026-11-28: Target audience (for GDD section 2)

**Who it's for:** anyone. The game is aimed at people who enjoy simple one-click mobile and arcade games like *Flappy Bird*, *Jetpack Joyride* and *Crossy Road*: games that are easy to pick up, get progressively harder, and are addicting enough that you want "one more run."

**How the design serves that audience:**
- **One button** (hold to fly, release to fall), so anyone can play in seconds, including non-gamers.
- **Short runs** in the browser (about 1–3 minutes), with an instant restart, which feeds the "one more run" loop.
- **Progressive difficulty:** a hidden timer ramps the scroll speed from 320 to 720 px/s, and new hazards come in as the run goes on.
- **A high score to beat** (saved between sessions) and risky rescues near lasers give experienced players something to master.
- **The first real audience** is CISC 3667 classmates playing on the itch.io jam page, so the game has to explain itself without me there.

