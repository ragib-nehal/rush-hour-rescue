# Docs Checklist: requirement → evidence

Status: ✅ covered | 🟡 partial | ❌ missing. Last updated: **2026-11-28** (after Phase 1 Step 3 and the hero-size self-playtest).
Source: the brief, `../CISC 3667 Final Project_ Original Game Design and Development.pdf`.

## The 8 development concepts (GDD must explain *how* each is implemented)

| # | Concept | Implementation so far | Evidence | Status |
|---|---------|-----------------------|----------|--------|
| 1 | Player input | `fly` action (Space/Up/W/left mouse/touch via mouse emulation) and `pause` (Esc/P) in `project.godot`; holding `fly` = thrust 2300 px/s² against gravity 950 px/s², capped rise 260 / fall 300 px/s (`scripts/player.gd`; tuned up from 1500/230 after my hands-on test); press to start or restart in the test bed | DEVLOG Step 1 + Step 2; `docs/screenshots/2026-11-28_hero_movement.png` | 🟡 self-tuned once (PLAYTESTING iteration #1); no outside playtest yet; touch is untested |
| 2 | Dynamic/autonomous behavior | Nothing yet (zappers, civilians, spawner, beams) | — | ❌ Steps 4–7 |
| 3 | Game logic and state | `GameManager`: `State` enum (MENU/PLAYING/PAUSED/GAME_OVER), score, hidden `elapsed` timer, signals; `rescue()`/`end_run()` guarded to `PLAYING`; `set_paused` can't revive a finished run. The hero has idle → flying → dead states, emits `died` on touching the street, and there's a 0.5 s restart lockout | `scripts/game_manager.gd`, `scripts/player.gd`, `scripts/test_player.gd`; DEVLOG Step 1 + Step 2 | 🟡 start → die → restart loop works in the test bed |
| 4 | Interactions between elements | Hero vs street (death at y = 250, matched to the sidewalk edge in the art, Step 3) and hero vs ceiling (clamp) only; capsule hitbox (r 6, length 32 since the hero-size fix; was r 7 / 40) smaller than the sprite; only the sprite tilts, so the hitbox stays fair | `scenes/player.tscn`; DEVLOG Step 2 + Step 3 hero size fix | 🟡 hazards and civilians come in Steps 4–5 |
| 5 | Player feedback | Sprite tilt ±18° follows velocity; fly/fall/hurt animations (now one consistent size, with per-frame `FRAME_OFFSETS` so the body doesn't jump); orange thrust trail; idle hover bob before the start | `scripts/player.gd`; screenshot 2026-11-28_hero_movement.png | 🟡 movement feedback only; no sound, score popups, or death effects yet (Step 8). The background stopping dead on game over (Step 3) is a small death cue |
| 6 | Progression/difficulty | `scroll_speed()` = 320→720 px/s over 120 s; `difficulty()` 0→1 ready for density/risk. Since Step 3 the speed is visible: the street scrolls at full world speed and 4 parallax layers at 0.02–0.45× | `scripts/game_manager.gd`, `scripts/city_background.gd`; smoke test (520 px/s at 60 s); DEVLOG Step 3 | 🟡 speed curve only; gaps, risk, and beams in Step 7 |
| 7 | UI and navigation | Nothing yet (`go_to_menu()` state exists; the background already idles at 40 px/s in `MENU`) | — | ❌ Step 8 |
| 8 | Persistence | `ConfigFile` at `user://save.cfg`: best_score, runs_played, total_rescued; load on start, save on `end_run()` | `scripts/game_manager.gd`; DEVLOG Step 1 | 🟡 code exists; not yet verified across a relaunch or in the web build (Steps 8–9) |

## GDD sections (15 pts)

| # | Section | Evidence so far | Status |
|---|---------|-----------------|--------|
| 1 | Overview & Concept | PLAN.md Concept | 🟡 |
| 2 | Target Audience | Check-In docs only | ❌ needs a line in the DEVLOG or GDD |
| 3 | Core Gameplay & Systems | PLAN.md; DEVLOG Step 1 (GameManager), Step 2 (hero movement model) | 🟡 |
| 4 | Rules, Challenge & Progression | PLAN.md; speed curve in DEVLOG Step 1 | 🟡 |
| 5 | Important Design Decisions | DEVLOG 11-26, 11-27/28, Step 1 (480×270, time-based difficulty, state guards, drones vs jets), Step 2 (sprite-only tilt, small hitbox, @export tuning), Step 3 (code-drawn mothership instead of BigUFO, custom ScrollLayer, street at full world speed) | 🟡 good start |
| 6 | UX, UI & Accessibility | One-button input across keyboard/mouse/touch (DEVLOG Step 1) | 🟡 thin; plan the colorblind-safe lasers and a mute toggle |
| 7 | Visual or Level Design | DEVLOG art entry; DEVLOG Step 3 (4-layer parallax, street strip, mothership colors, pixel snapping, smooth by eye) and the hero size fix (frames matched to one scale); screenshots `2026-11-28_art_mockup.png`, `2026-11-28_scrolling_city.png` | 🟡 no obstacles or civilians yet |
| 8 | Playtesting & Iteration | PLAYTESTING.md: Session 1 (self-playtest, hero size) and 2 iteration rows (thrust tuning, hero size fix), each with change and result | 🟡 self-playtests count; an outside playtest would strengthen it |
| 9 | Development Reflection | DEVLOG challenges (depixel grid, Kenney downloads, OGG, MCP port, tilted hitbox, head clipping at the ceiling, autoload timing, Parallax2D street gap, invisible mothership, AI frames at mismatched scales) | 🟡 |
| 10 | Sources & Assistance | CREDITS.md (AI art, AI coding, tools) | 🟡 audio/fonts empty until used |

## Other rubric / submission items

| Item | Evidence | Status |
|------|----------|--------|
| Playtesting & Iteration (10 pts): "evidence of feedback and meaningful improvements" | PLAYTESTING.md: Session 1 + iteration rows 1–2 (both self-playtests, each with change → result). The brief sets no tester or session count (the "3+" was from our PLAN.md) | 🟡 counts as evidence now; stronger with an outside tester (a friend, planned once minimally playable, ~Step 6–8) |
| Credits for all external assets + AI | CREDITS.md | 🟡 keep current as packs get used |
| Game Jam page: title, playable game, description, controls, engine | — | ❌ Step 9 / Phase 3 |
| Web build tested by others without help (jam section) | Web preset exists (threads off) | ❌ Step 9; needs at least one outside person on the web build |
| Source files | GitHub repo | 🟡 |
| Presentation: intro, core mechanic, process, challenge, playtest changes, demo | DEVLOG challenges available. Best "challenge" story: the Parallax2D street gap (found by pixel sampling, fixed with a custom ScrollLayer, 0 gaps after). The tilted hitbox is a backup. Playtest-change slide: hero size fix (iteration #2) and thrust tuning (#1) | ❌ Phase 3 |
| Screenshots of milestones | `docs/screenshots/2026-11-28_art_mockup.png`, `2026-11-28_hero_movement.png`, `2026-11-28_scrolling_city.png` | 🟡 up to date through Step 3; need one per visible step |
