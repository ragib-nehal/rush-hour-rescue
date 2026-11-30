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


## 2026-11-28: Phase 1 Step 6, spawner

**What was built:**
- **Spawner** (`scripts/spawner.gd`, a `Spawner` node in `scenes/test_player.tscn`): places zappers and civilians ahead of the hero. It replaces the temporary random launchers from Steps 4 and 5 in `scripts/test_player.gd`.
- **Spawns by distance travelled, not time.** Gaps are measured in pixels, so they stay fair as the speed rises. If a frame overshoots a spawn point, the overshoot is carried into the placement, so spacing doesn't depend on frame rate.
- **First spawn at 960 px** of distance (about 3 s at the starting 320 px/s).
- **No overlapping patterns:** each pattern reserves its own width, then a random gap of 230–330 px is added before the next one.
- **Pattern A (65%):** one zapper (length 60–110 px, 0°/90°/±45°) plus a "risky" civilian 60–120 px from the beam.
- **Pattern B (35%):** a free arc of 2–4 civilians.
- **Every zapper leaves a passage** of at least 56 px inside the play area (y 6–246).
- **Reachability rule:** each zapper's opening must be reachable from the previous zapper's opening in the time the gap takes to scroll past. The spawner assumes a vertical reach of 170 px/s, deliberately below the hero's real caps (rise 260 / fall 300 px/s).

**Design decisions (and why):**
- **Distance instead of time** (from PLAN.md): with a fixed time interval, gaps would get wider in pixels as the world speeds up. With distance, a gap is the same number of pixels at any speed, so the gaps stay fair and the speed-up itself is what makes them harder.
- **Pattern A puts the core decision on screen:** a civilian close to a beam asks "is this rescue worth the risk?", which is the key decision in PLAN.md.
- **The 56 px passage and the reachability rule are additions to PLAN.md's Step 6** (the plan only asked for "no impossible layouts"). They are how I enforce that Check in the generator itself, instead of hoping random placement works out.
- **Reach estimate 170 px/s, below the real 260/300 px/s caps,** so the spawner never asks for a move the hero can only just make. It leaves a safety margin for acceleration time and human reaction.

**Challenges and how they were solved:**
- **Impossible zapper pairs at top speed.** `GameManager` ramps the speed to 720 px/s, and at that speed a 230 px gap passes in about 0.3 s. Without a rule, a zapper open only at the top followed by one open only at the bottom would be impossible to get through. I spotted this while designing, before any test failed. Fix: the spawner remembers the previous zapper's open y-ranges and rejects placements whose openings can't be reached in time.
- **HELP! labels overlapping in civilian arcs** ("HELP!HELP!"), found in a screenshot. The civilians were 34 px apart but each label is about 44 px wide. Fix: arc spacing 34 → 46 px.

**Check result** ("a 2-minute run has no impossible layouts and no civilians inside beams"):
- I wrote an independent checker that simulates a full 2-minute run with an invincible hero and logs every spawned object.
- It checks civilian-to-beam and civilian-to-emitter clearance, that every zapper leaves a passage, that everything stays on screen, and that consecutive zappers are reachable using the hero's **real** physics (thrust 2300, gravity 950, caps 260/300), not the spawner's own 170 px/s estimate.
- 6 seeds: first spawn at 2.97 s; about 97–108 zappers and 256–283 civilians per run; min civilian clearance 60.0–60.9 px; worst reachability margin 60–70 px, even at 720 px/s. **0 failures.**

**Tuning values** (starting values, not playtested yet):
- First spawn distance 960 px; gap 230–330 px; Pattern A chance 0.65; risky civilian 60–120 px from the beam; zapper length 60–110 px; min passage 56 px; reach estimate 170 px/s.
- Civilian arc spacing **34 → 46 px** (HELP! overlap fix).

**Note for Step 7:** density is high, about 2 civilians per second, so rescues are plentiful right now. Step 7 is meant to shift civilians from mostly safe to mostly risky, shrink gaps, lengthen zappers and add the alien beam.

**Screenshots:** `docs/screenshots/2026-11-28_spawner.png` (two diagonal zappers, each with a risky civilian nearby, at t = 20 s)

## 2026-11-28/29: Step 6 follow-up: my playtest fixes and the real rescue sprites

**My playtest of Step 6** (see PLAYTESTING Session 2) found two problems:
1. "A couple of the civilian spawn points were not possible to get without the character dying."
2. "The speed increases too fast when the player plays for a short amount of time."

**Fix 1: every risky civilian is checked for a real path** (`scripts/spawner.gd`):
- When a civilian is placed near a zapper, the spawner sweeps across the pattern and tracks every height the hero could be at, limited by how fast the hero can climb or dive at the current scroll speed. It cuts out the beam, forces the path through the civilian, and keeps the spot only if some path survives past the zapper.
- If no path survives, it tries another spot (up to 20 tries). If none work, the zapper spawns alone.
- The next zapper's opening must be reachable from where that path comes out.
- Civilian arcs now limit their bulge to what the hero can follow at the current speed, pick an end height reachable from the previous zapper, and the next zapper must be reachable from the arc's end.
- A test-only export, `verify_paths`, turns the check off for comparison runs.

**Fix 2: the speed ramp is eased in** (`scripts/game_manager.gd`):
- Before: `lerp(320, 720, difficulty)` over `RAMP_TIME` 120 s (linear).
- After: `lerp(320, 720, pow(difficulty, 1.6))` over `RAMP_TIME` 150 s.

| Time | Before | After |
|------|--------|-------|
| 30 s | 420 px/s | ~350 px/s |
| 60 s | 520 px/s | ~410 px/s |
| 90 s | 620 px/s | ~500 px/s |
| 120 s | 720 px/s | ~600 px/s |
| 150 s+ | 720 px/s | 720 px/s |

Short runs now stay gentle for about the first minute, and the top speed arrives 30 s later.

**Rescue variety (my design idea):** I wanted more than people to rescue: a burning taxi, a person trapped in an alien pod, and animals. I generated the sprite sheets with ChatGPT (`docs/art/generated/new_yorkers.png`, `taxi_on_fire.png`, `alien_pod.png`, `animals.png`).

**What was built:**
- **Slicing tool** `tools/art/slice_civilians.gd` (plus `tools/art/measure_sheet.gd`), run headless in Godot. It finds each frame as a run of opaque columns, downscales with a most-common-colour-per-block filter so outlines stay crisp (factors: people 9.5, taxi 14, pod 16, animals 13), and aligns the frames of each character on its feet so a waving arm doesn't make the sprite jitter.
- **Output** in `assets/sprites/civilians/`, 2 frames each: `office`, `kid`, `grandma`, `vendor` (~24–27 × 27–34 px), `taxi` (61×43), `pod` (41×38), `dog` (30×26), `cat` (36×25).
- **`scripts/civilian.gd`:** a `kind` field and a `KINDS` table (label HELP!/WOOF!/MEOW! and hit size). The SpriteFrames are built at runtime, and the tractor bubble is now an ellipse that fits each sprite. The code-drawn placeholder person is gone.
- **Spawner mix (round 1, superseded below):** a risky target is 20% vehicle (taxi/pod), 20% animal, otherwise a person. Arcs use people (75%) and animals (25%). Every kind is worth +1.

**Tuning values:**
- Rescue hit area: 13 px circle → 14–15 px circle for people and animals, 19 px for the pod, 54×34 rectangle for the taxi (bigger sprites, so bigger hit areas; the code comment says hit areas stay generous on purpose).
- Vehicle chance 0.2, animal chance 0.2 (risky); arc animal share 25%.
- ~~TODO(ask): why are all kinds worth +1?~~ Answered in round 2 below: I approved making the riskier taxi and pod worth +2.

**Challenges and how they were solved:**
- **Proving a civilian can be grabbed.** The Step 6 checker only measured clearance from the beam (≥60 px), and that passed, but my playtest showed some civilians still couldn't be reached alive at speed. Clearance isn't the same as reachability, so the spawner now simulates the reachable band of heights instead.
- **Verifying the fix.** An independent brute-force checker tries every fly/release input sequence with the real hero physics. In one 60 s run it found **0 ungrabbable civilians**, but a control run with `verify_paths` off **also found 0** at those slower speeds. So the fix is **not yet proven by test**. Longer 170 s comparison runs (to reach top speed) were stopped because they took too long and overheated my Mac. My own hands-on check is still pending.

**Testing status:** game-tester has not been run on this change yet (deferred because the Mac was overheating). Pending.

**Screenshots:** `docs/screenshots/2026-11-29_rescue_kinds.png` (all 8 rescue kinds in-game; this shows the round-1 version with the taxi floating in a tractor bubble, superseded below)

### Round 2: my second playtest (2026-11-29)

**My feedback:** "the flying speed is still to high, it should start off slower and gradually increase at the player survives, The taxi sshould be on the ground". I also approved making the riskier taxi and pod worth more points.

**Fix 1: slower start, gentler ramp** (`scripts/game_manager.gd`):
- Round 1 → round 2: `START_SPEED` 320 → 220, `MAX_SPEED` 720 → 650, `RAMP_TIME` 150 → 180 s, `SPEED_CURVE` 1.6 → 1.3.
- Spawner `first_spawn_distance` 960 → 660 px (about 3 s at the new start speed).

| Time | Original (linear, 120 s) | Round 1 (pow 1.6, 150 s) | Round 2 (pow 1.3, 180 s, measured) |
|------|------|------|------|
| 0 s | 320 | 320 | 220 px/s |
| 30 s | 420 | ~350 | 261 px/s |
| 60 s | 520 | ~410 | 323 px/s |
| 90 s | 620 | ~500 | 394 px/s |
| 120 s | 720 | ~600 | 473 px/s |
| top | 720 at 120 s | 720 at 150 s | 650 at 180 s |

Round-2 values were measured in a headless 2-minute run.

**Fix 2: the taxi sits on the street** (`scripts/spawner.gd`, `scripts/civilian.gd`):
- New **Pattern C** (`taxi_chance` 0.12, checked before A/B): a burning taxi parked on the road (wheels at y 267, center y 245.5), no bob and no tractor bubble (`KINDS` `"ground": true`).
- Taxi hit area 54×34 → 54×40.
- It only spawns if the hero can get down to it from the previous zapper's opening, and the next zapper must be reachable from low over the street.
- Taxis no longer appear in the risky zapper pattern. The pod takes that slot: `pod_chance` 0.15, animals 0.2, otherwise a person.

**Fix 3: riskier targets are worth more:** `GameManager.rescue(points := 1)`; `KINDS` has a `"points"` field: taxi and pod +2, everyone else +1. Verified `rescue(2)` adds 2.

**Spawn mix** in a 2-minute seeded run: kid 28, vendor 35, office 21, grandma 21, dog 17, cat 14, taxi 8, pod 9.

**Testing status:** game-tester still not run (Mac overheating). My hands-on recheck is pending.

**Screenshot:** `docs/screenshots/2026-11-29_taxi_on_street.png` (taxi parked on the road)

**game-tester (light run, before the round-3 changes below):** PASS WITH NOTES. No errors in 105 s; all 8 kinds spawned; taxis always on the road; +2 scoring worked (7 of 79 rescues); speed 220/262/323/420 px/s at 1/30/60/100 s; nodes freed; save file restored. Not tested: taxi rescue and zapper kills.

### Round 3: my third playtest (2026-11-29)

**My feedback:** "the cat should say mew instead of help and the dog should make a bark. The speed is now more appropriate. The civilians in the taxis are impossible to save since the hero just reaches the ground. When the hero goes from fall to flying again, try to make it a little easier, as it takes a little longer to get him back up. Increase the collision boundary for the civilians since I notice that I sometimes get within a respectable distance but I'm not able to save them because the boundary is too narrow."

- **Speed:** confirmed. The round-2 ramp (220 → 650 px/s over 180 s) now feels right. No change.
- **Animal labels:** cat "MEOW!" → "MEW!". The dog keeps "WOOF!", which is already a bark word. ~~TODO(ask): "BARK!" instead?~~ Answered: I said "keep woof".
- **Taxi grab (challenge):** the taxi's hit area was 54×40 and centred on the taxi, so the hero hit the street before he could touch it. I changed it to 62×70 with `hit_offset` (0, -15), so the grab zone now reaches about 30 px above the roof. Spawner Pattern C uses the shifted band. Verified by script: the hero hovering at y 225 (hitbox bottom 232, street death line 250) grabbed the taxi for +2 and stayed alive.
- **Dive recovery:** new player export `recovery_boost = 2.0`, which doubles thrust only while the hero is still falling. Normal climbing is unchanged. From max fall speed, the hero now stops falling in 0.08 s with 9.8 px of extra drop. Before it took ~0.22 s and ~33 px (computed from thrust 2300, gravity 950, max fall 300).
- **Grab radius:** people and animals 14–15 → 19–20 px, pod 19 → 25 px.

**Testing status:** game-tester not yet run on the round-3 changes. My hands-on recheck is pending.

**Committed:** Step 6 and all three follow-up rounds are in `6f5f7ee` ("Phase 1 Step 6: spawner, plus playtest fixes and rescue sprites").

## 2026-11-29: Phase 1 Step 7, difficulty ramp and alien beams

**Built** (committed as `29261c0`, "Phase 1 Step 7: difficulty ramp and alien beams"):
- **Alien beam** (`scenes/alien_beam.tscn`, `scripts/alien_beam.gd`, all code-drawn, no art asset). A small saucer slides in at the right edge with a red "!" sign. Phases:
  - **TRACK:** a dashed red warning line follows the hero's height for the first 45% of the warning (`track_share` 0.45, `track_speed` 6).
  - **LOCK:** the line stops following and blinks faster.
  - **FIRE:** a green beam crosses the whole screen (Area2D on the hazard layer), then **FADE** (harmless) and the node is freed.
  - It is screen-fixed, so it doesn't scroll with the world.
- **Difficulty ramp** in `scripts/spawner.gd`, driven by `GameManager.difficulty()` (0 → 1 over 180 s, the same clock as the speed curve). Each value lerps from start to end:

| Value | Before Step 7 (fixed) | Start (0 s) | End (180 s) |
|-------|------|------|------|
| Gap between patterns | 230–330 px | 280–380 px | 170–250 px |
| Zapper length | 60–110 px | 60–95 px | 90–135 px |
| Zapper + risky civilian pattern chance | 0.65 | 0.5 | 0.78 |
| Risky civilian distance from the beam | 60–120 px | 70–130 px | 55–95 px |
| Alien beam interval | none | 9–13 s (unlocks at 25 s) | 4.5–7 s |
| Beam warning | none | 1.4 s | 0.9 s |
| Beam firing | none | 0.5 s | 0.65 s |

  The start values are easier than the old fixed values, so the first 30 s is more relaxed than before. Risky civilians are still path-checked at every distance.
- New spawner export `player_path` (`../Player` in the test scene) so beams aim at the hero.

**Design decisions:**
- **The beam tracks, then locks.** This is the autonomous behaviour (concept 2): the beam reacts to where I am, but locking before it fires gives me time to move out of the line.
- **Deadly band 8 px, drawn beam 12 px.** If a near-miss looks like a miss, it is a miss. This matches the zapper rule from Step 4, where the hitbox is narrower than the glow.
- **Fairness: one hazard at a time.** A beam only starts once the last spawned pattern has passed the hero. New patterns are held back so no zapper reaches the hero until the beam has finished, plus a 0.45 s breather. The next zapper's opening must be reachable from near the beam line.
- **Progression (concept 6)** now ramps five things: speed, density (gaps), zapper length, risk (more risky civilians and closer to the beam), and new content (beams unlock at 25 s, as PLAN.md Step 7 planned).

**Tuning from a screenshot review:** in an "off" blink frame the warning line was completely invisible. The line now stays faintly visible between blinks so it can't vanish at the wrong moment. Found by reviewing a screenshot, not in a playtest.

**Testing:**
- Scripted 150 s seeded run: beams at 27.6, 40.0, 51.6, 62.4 … 141.4 s. 0 frames with a zapper near the hero while a beam was firing. Zappers per 30 s bucket: 7, 9, 11, 12, 21. Final speed 559 px/s.
- Beam kill test: staying put or moving 8 px dies; moving 14 px or more survives.
- game-tester (one light run, kept light because my Mac overheats): **PASS**. 150 s with a dodge AI and hero collision on (zapper hitboxes off): 12 beams, first at 25.98 s, the hero survived all of them, 0 zapper-near-hero frames over 376 fire frames. Beams were freed (World child count max 8, 1 at the end). Pausing mid-warning froze the beam (`time_to_fire` 0.997 before and after a 60-frame pause). Save file restored (cmp identical).
- TODO(ask): my hands-on check of PLAN.md's Step 7 Check: are the first 30 s relaxed, is minute 2 intense but survivable, and is the warning still readable at 0.9 s?

**Screenshots:** `docs/screenshots/2026-11-29_alien_beam_warning.png` (warning line), `docs/screenshots/2026-11-29_alien_beam_fire.png` (beam firing)

**Plan deviation:** PLAN.md Step 7 said 320 → 720 px/s over 2 minutes. The real curve is 220 → 650 px/s over 180 s after my Session 2 and 3 playtests. I annotated PLAN.md.

## 2026-11-29: Phase 1 Step 8, menus, HUD and saving

**Built** (commit `c47e123`; Claude Code wrote it to my PLAN.md Step 8 spec after my go-ahead "start step 8"):
- **Main scene:** `scenes/main.tscn` is now `run/main_scene` in `project.godot`. `scripts/main.gd` runs the loop: Title → Ready (the hero hovers, "HOLD SPACE OR CLICK TO FLY" blinks) → the first fly press starts the run → Playing → death → Game Over 0.8 s later (`GAME_OVER_DELAY`) → Restart or Main Menu. `scenes/test_player.tscn` is kept only for headless tests.
- **Restart and Main Menu reload the scene**, which clears every zapper, civilian and beam in one go. A new `GameManager.skip_title` flag (`scripts/game_manager.gd`) makes Restart skip the title and go straight to Ready.
- **Screens** (`scripts/game_ui.gd`, a `CanvasLayer` with class `GameUI`): every screen is built in code with one theme and the Public Pixel font.
  - Title: "RUSH HOUR / RESCUE", Play, How to Play, Quit (hidden on the web build via `OS.has_feature("web")`), and a line with best score, runs played and total saved.
  - How to Play screen.
  - HUD: "SAVED n" (scale + green pop on each rescue) and "BEST n".
  - Pause: Resume / Restart / Main Menu, opened with Esc or P.
  - Game Over: PEOPLE SAVED, a blinking "NEW BEST!", BEST, Restart / Main Menu. Buttons are locked for 0.5 s (`INPUT_LOCK`) so a held Space can't skip the screen; after the lock, Space restarts.
- **Rescue feedback** (`scripts/rescue_popup.gd`): a floating "+1" (green `9dff4a`, 8 px) or "+2" (yellow `ffd23f`, 16 px) that rises 18 px over 0.7 s, plus a `CPUParticles2D` sparkle burst at the rescue spot. `civilian.gd`'s `rescued` signal now carries `(points, at)` so the popup knows what to show and where.
- **Death feedback:** Camera2D shake (4 px for 0.35 s) plus a white flash.
- **Saving:** best score, runs played and total rescued were already saved to `user://save.cfg` with `ConfigFile` (Step 1). Step 8 shows them on the title and Game Over screens.

**Design decisions:**
- Restart reloads the whole scene instead of clearing nodes one by one, so no leftover hazard can survive into the next run.
- The "+2" popup is bigger and yellow (the taxi colour) so the riskier rescues feel worth more.
- `READY_DELAY` 0.15 s: the Play press can't also count as the first fly press that starts the run.
- TODO(ask): why build all screens in code (one theme) rather than as separate `.tscn` scenes?

**Challenge:** the Ready input lock first used wall-clock time. Under the headless test runner's fixed fps, wall-clock time and game time don't match, so the lock broke the test. I switched it to a countdown that subtracts `delta` each frame, so it follows game time everywhere.

**Testing:**
- Headless smoke test: the whole loop passed.
- game-tester: **PASS WITH NOTES**. All items passed: title, Play → Ready, Space starts, rescue popup + score, Esc pause/resume, Resume button, Game Over shows the score, Space ignored during the 0.5 s lock, Space restart into Ready with an empty World, Main Menu back to title, saved values correct. `save.cfg` was backed up and restored byte-identical.
- Known cosmetic issue: on the title the hovering hero slightly overlaps the subtitle line.
- Hands-on check done (PLAYTESTING Session 6): the full loop, buttons, rescue and crash effects, and the best score persisting across a relaunch all passed. Quit being hidden on web was confirmed in Step 9.

**Screenshots:** `docs/screenshots/2026-11-29_step8_title.png`, `2026-11-29_step8_howto.png`, `2026-11-29_step8_hud_popup.png`, `2026-11-29_step8_pause.png`, `2026-11-29_step8_gameover.png`

**Plan deviation:** none in scope. Sound is not in yet, so the audio part of "feedback" is still open (CREDITS audio table is still empty).

## 2026-11-29: Phase 1 Step 9 (partial), web build and local test

**Built** (committed with Step 8 as `c47e123`; `build/` is gitignored):
- Exported with `godot --headless --export-release "Web" build/web/index.html`, using the existing Web preset (Compatibility renderer, thread support off). No export errors or warnings.
- Output: `index.html`, `index.js`, `index.wasm` (~39.5 MB), `index.pck` (~216 KB), icons and audio worklets.
- Added an empty `build/.gdignore` so Godot never imports the build folder.

**Decision:** I chose to only build and test locally for now and hold off on the itch.io draft upload ("dont run the itch draft just build and test for now").

**Challenge:** I deleted and recreated `build/web` inside the OneDrive folder. OneDrive treated it as a sync conflict and renamed it to `web 2`, so the second export failed with "Target folder does not exist". I fixed it by renaming the folder back and exporting into the existing folder without deleting it first. Lesson: don't delete and recreate build folders inside OneDrive.

**Testing** (Chromium via Playwright, local `python http.server`, 960×540 window = 2× the internal resolution):
- The game loads. Console: 0 errors, 0 warnings (WebGL 2.0, single-threaded build).
- The title renders crisply, and Quit is hidden on web as intended.
- Played runs with Space: rescues scored, death, and Game Over showed PEOPLE SAVED: 2, BEST: 3.
- After a page reload the title showed BEST 3, RUNS 2, SAVED 5, so the save persists in browser storage (IndexedDB).
- Cleanup: a tester scratch script, `build/t8.gd` (gitignored), was moved out of the project.

**Screenshots:** `docs/screenshots/2026-11-29_web_title.png`, `2026-11-29_web_gameover.png`, `2026-11-29_web_reload_saved.png`

**Still open for Step 9:** the itch.io draft upload (deferred by my choice), the incognito test on itch, and an outside player trying the web build without help.

## 2026-11-29: Phase 2 backlog #1, sound, music and a mute toggle

**Built** (committed as `951f2dd`; Claude Code wrote it to my direction):
- **`Sound` autoload** (`scripts/sound.gd`): one music player, two pools of 8 SFX voices (the gameplay pool pauses with the game, the UI pool doesn't), a thrust loop, per-sound mix levels (music at -11 dB) and a small random pitch jitter so repeated sounds don't sound identical.
- **Mute:** new `mute` input action (M) plus a SOUND: ON/OFF button on the Title and Pause screens. It mutes the master bus. `GameManager` saves `muted` in `save.cfg` under `[settings]`. The How to Play screen now says "M mutes sound".
- **Hooks:**
  - The hero has a thrust loop while flying (pitch 1.3, -17 dB) and a hit sound on death.
  - Rescues play a chime (+1) or a double chime (+2). Cats and dogs add a meow or a bark.
  - The alien beam plays a charge sound during the warning and a laser when it fires.
  - Music: the title track plays on Title, Ready and Game Over, and the run track during a run. Music stops on death, then the title music and a NEW BEST! fanfare play on Game Over.
  - Every button clicks.
- **Sound files:** 12 in `assets/audio/` (see CREDITS Audio). 10 come from the two Juhani Junkala CC0 packs I already had in `docs/art/audio/`. Only the cat and dog sounds were downloaded new, from OpenGameArt, after checking that each page says CC0.

**Design decisions:**
- I asked ChatGPT for a sound-finding prompt and gave its output to Claude Code, saying to ignore the paths it suggested and use the best options. Reusing the packs I already had kept the style consistent and the licences simple.
- No laser hum loop. Many zappers are on screen at once, so a hum would get annoying.
- Pet rescues get an animal sound on top of the chime, so the 8 rescue kinds sound different as well as look different.
- The cat and dog clips were trimmed short (0.42 s and 0.28 s) and given a light 8-bit crunch (resampled to 11 kHz + 8-bit crusher at 50% mix) so they fit the chiptune sounds.
- Credits stay in `docs/CREDITS.md` instead of a separate `AUDIO_CREDITS.txt`, because CREDITS is the source for GDD section 10.

**Challenge:** a paused thrust loop could carry over into the next scene, because the gameplay pool pauses rather than stops. Reload now calls `Sound.stop_game_sounds()`.

**Testing:**
- Headless smoke test passed: music switches, the thrust loop starts and pauses with the game, a cat rescue plays chime + meow, the beam charge plays, reload silences everything, and mute toggles the bus, updates the button text and saves. `save.cfg` was backed up and restored.
- Web re-export: no errors, `index.pck` 2.2 MB (was ~216 KB), browser console 0 errors.
- Listened in PLAYTESTING Session 7: "all audio works flawlessley, the audio on and off feature works as intended". Mix and choices kept as is.

**Plan deviation:** PLAN.md Phase 2 scheduled sound after outside playtests. I added it before any outside playtest.

## 2026-11-30: First outside playtest, thrust retune and dog bark fix

**Playtest** (PLAYTESTING Session 9): a classmate played the web build on **his phone and his computer**, so touch was tested for the first time. His feedback:
- The game was "sensitive to touch" and "the acceleration was too quick" at the start.
- The dog sound didn't seem to work. The meow was very noticeable, but he couldn't hear the dog. I checked and couldn't hear it either.

Both fixes are committed as `a933ba8`. Claude Code wrote the code changes to my direction; I made the tuning decisions.

### Change 1: softer hero thrust (`scripts/player.gd`)

**Diagnosis:** thrust was 2300 px/s² against gravity 950, and `recovery_boost` 2.0 doubled it while falling. So a full fall flipped to a full climb in about 0.25 s, and a 0.1 s tap from a hover rose 26 px. On a touchscreen a short tap is the normal input, so the hero jumped too much.

**Iterations:**
1. **1700 / boost 1.4 / max rise 240.** Taps got much softer (a 0.1 s tap rose 9 px). But game-tester's reachability sweep (real `Spawner`, 5 seeds, at 120/150/180 s, time to reach = (gap + 32) / speed) found that if the hero was already falling, many fast gaps became impossible: falling at 200 px/s, **272 of 361** upward transitions were unreachable at 180 s (old physics: 3). The spawner's `VERTICAL_REACH_SPEED` (170 px/s) estimate was calibrated to the old, snappier dive recovery.
2. **Boost 1.8:** still 128/361 (falling 200 px/s) and 327/361 (falling 300 px/s) unreachable at 180 s.
3. **Compared candidates:**

| thrust / boost / max rise | 0.1 s tap from hover | unreachable at 180 s, falling 200 | falling 300 |
|---|---|---|---|
| 2300 / 2.0 / 260 (old) | 26 px | 3 / 361 | 5 / 361 |
| 1700 / 1.8 / 240 | 11 px | 128 / 361 | 327 / 361 |
| **1900 / 2.4 / 250 (chosen)** | **19 px** | **4 / 361** | **33 / 361** |
| 2000 / 2.3 / 250 | 21 px | 4 / 361 | 17 / 361 |

All candidates except 1700/1.8 had 0 unreachable gaps at 120 s and 150 s.

**Decision:** I chose **thrust 2300 → 1900, recovery_boost 2.0 → 2.4, max rise 260 → 250**.
- Taps are about 25% smaller: a 0.1 s tap from a hover 26 → 19 px, and 22 → 17 px while slowly falling.
- Hover to full climb takes 0.19 → 0.26 s, so the start feels less jumpy.
- Dive recovery stays nearly as fast, because the boost only applies while falling.
- **Trade-off I accepted:** at max difficulty (180 s), pulling out of a full-speed dive is slightly harder: 33 of 361 transitions unreachable in that worst case, against 5 before.
- **Alternative I rejected:** lowering the spawner's reach estimate to match softer physics. It would have made late-game layouts sparser.

**Testing:** final game-tester run **PASS WITH NOTES**. The full loop was OK, and `save.cfg` was backed up and restored byte-identical.

### Change 2: the dog bark was masked by the chime (`scripts/sound.gd`)

**Cause (found by measuring the WAVs):** the `0.08` in `play(kind, 0.08)` was pitch jitter, not a delay, so the bark and the rescue chime started at the same moment. The bark (0.28 s) has all its energy in its first ~60 ms, which is exactly where the chime (`rescue.wav`, 0.21 s) is loudest, so the chime covered it. The meow (0.42 s) has a second loud peak at ~0.28 s, after the chime ends, which is why the cat was easy to hear.

**Fix:** the bark now plays `BARK_DELAY` = 0.15 s after the chime, using a timer that pauses with the game. Dog volume -1 → +2 dB. The cat is unchanged.

**Testing:** game-tester confirmed the dog starts ~0.15 s after the chime, the cat is immediate, pausing holds the bark until resume, and there are no errors when restarting or dying right after a dog rescue. Minor, harmless note: restarting within 0.15 s of a dog rescue could let the bark play at the start of the new run.

**Still open:**
- TODO(ask): my own hands-on check of the new thrust on phone and PC, and a listen to the bark on real speakers and a phone.
- Web build re-exported to `build/web` on 2026-11-30 with no errors. (Done: the zip was rebuilt at 01:19 EST with these fixes and uploaded; see the next entry.)

## 2026-11-30: Phase 1 Step 9 complete, itch.io upload and fresh-browser test

**Page:** https://ragib-nehal.itch.io/rush-hour-rescue (public, Released).

**Upload:**
- I rebuilt `build/rush-hour-rescue-web.zip` at 01:19 EST with the `a933ba8` fixes (thrust 1900 / 2.4 / 250 and the delayed dog bark) and uploaded it myself.
- itch serves the files with last-modified 06:20 UTC (01:20 EST), so the new build is the one that's live.

**Fresh-browser test** (Claude Code ran it at my request with Playwright in a new Chromium profile: no cookies, not logged in, so the same as an incognito window):
- The page loads publicly. "More information" shows Status **Released**, Platforms **HTML5**, Genre **Action**, Made with **Godot**, which covers the jam's "engine used" requirement. The description and How to play text are there.
- Run game → Godot 4.7.2, WebGL 2, single-threaded. **0 console errors**; only 3 itch-side iframe warnings (monetization, xr, allowfullscreen).
- The title showed BEST 0 / RUNS 0 / LAST 0, as expected with fresh storage.
- Clicked Play and played ~20 s with Space taps: rescues counted, I died, and Game Over showed PEOPLE SAVED: 2, NEW BEST!, BEST 2.
- Screenshots: `docs/screenshots/2026-11-30_itch_page.png`, `_itch_title.png`, `_itch_gameplay_pets.png`, `_itch_gameplay_zapper.png`, `_itch_gameover.png`.

**Page background** (`docs/art/itch_background.png`, 2880×680):
- Made only from the game's own art: the City Parallax layers, the street tile, the hero and rescue sprites, and the mothership drawn in its in-game colours. No new external assets.
- Generated by a Godot `Image` script that Claude Code wrote at my request.
- **Issue seen on the live page:** the background also repeats vertically, so there's a road → sky seam further down the page. Fix: in Edit theme, repeat **horizontally only**, with page background colour **#1a103e** (already written in `ITCH_PAGE.md`). TODO(ask): has this been changed on itch yet?

**Still open:**
- Nobody else has played the itch link yet. The classmate playtest (Session 9) happened before the upload. TODO(ask): how did he get the build onto his phone and PC, and did he need help?
- TODO(ask): is the game submitted to the class jam (https://itch.io/jam/cisc-3667-f26-final-project-submission)?
- TODO(ask): `ITCH_PAGE.md` says "Mobile friendly stays unticked because the game needs a keyboard or mouse", but the classmate played on his phone with touch. Should Mobile friendly be ticked?
- Found in the screenshot review: the live How to play text lists alien pods under both +1 ("Touch people, dogs, cats, and alien pods … (+1)") and +2. Per the game, pods are +2. TODO(ask): remove "alien pods" from the +1 line on itch and in `ITCH_PAGE.md`?
