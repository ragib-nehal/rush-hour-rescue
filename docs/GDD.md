# Rush Hour Rescue: GDD outline (plan)

Status: **outline only, approved for drafting 2026-11-30.** The final GDD will be written as a **Google Doc** (same style as the Eco Journey GDD) and submitted to Brightspace. Section numbers follow the brief's required 10 sections exactly. "Sources" lists where each section's material already lives in `docs/`.

## Title page
- Rush Hour Rescue: Game Design Document
- CISC 3667: Game Design and Development, Final Project: Original Digital Game Design and Development
- Ragib Nehal, Professor Auguste, Brooklyn College, December 1, 2026
- Playable game: itch.io jam link. Source: GitHub repo link

## 1. Game Overview and Concept
- Summary paragraph: aliens are abducting NYC at rush hour; you're Rush, a flying hero, in a one-button endless flyer.
- Bullet block: genre, medium, platform (web browser, desktop + mobile), players, engine (Godot 4.7), setting (NYC street at night under a mothership).
- Main Objective: rescue as many people, pets and taxis as you can before you crash; beat your best.
- Original combination of ideas: one-button flyer controls plus a risk/reward rescue layer, where riskier grabs sit near hazards.
- Sources: PLAN.md Concept, ITCH_PAGE.md description
- Images: `docs/art/itch_cover.png` (cover art), `2026-11-30_itch_title.png` (title screen)

## 2. Target Audience
- Players who like short, simple one-button games like Flappy Bird, Jetpack Joyride and Crossy Road.
- Why: quick restarts, it gets harder as you go, "one more run".
- Sources: DEVLOG "Target audience" entry (2026-11-28)
- Images: none needed

## 3. Core Gameplay and Game Systems
- 3.1 Main Gameplay Loop: Title → Ready → hold to fly / release to fall → dodge and rescue → crash → Game Over (score, best) → restart. Maybe a small loop diagram.
- 3.2 Controls: Space/W/Up/mouse/touch = fly, Esc/P = pause, M = mute.
- 3.3 Hero Movement: thrust vs gravity, speed caps, dive-recovery boost, tilt, hitbox.
- 3.4 Rescue Targets and Scoring: 8 rescue kinds, +1 / +2 (taxi, pod), generous grab area.
- 3.5 Hazards: laser zappers, the street, alien beam (warning → lock → fire).
- 3.6 Level Generation (the Spawner): patterns A/B/C, distance-based gaps, 56 px passage, reachability rule, civilian path check.
- 3.7 The 8 Development Concepts: table (concept → how it's implemented → files), then a short paragraph each: Player Input, Dynamic/Autonomous Behavior, Game Logic and State, Interactions Between Elements, Player Feedback, Progression/Difficulty, UI and Navigation, Persistence.
- Sources: DOCS_CHECKLIST concept table, DEVLOG Steps 1–8
- Images: `2026-11-30_itch_gameplay_pets.png` (core gameplay: hero, pet bubbles, zapper), `2026-11-28_hero_movement.png` (3.3), `2026-11-29_rescue_kinds.png` + `2026-11-29_taxi_on_street.png` (3.4), `2026-11-28_lasers.png` + `2026-11-29_alien_beam_warning.png` + `2026-11-29_alien_beam_fire.png` (3.5), `2026-11-28_spawner.png` (3.6), `2026-11-29_step8_hud_popup.png` (feedback, concept 5), `2026-11-29_web_reload_saved.png` (persistence, concept 8). TODO: gameplay-loop diagram (3.1); my own shot of a +2 taxi or pod rescue popup

## 4. Rules, Challenge, and Progression
- Rules: win/lose conditions, what kills you, how points work, no rescues after death.
- Challenge: the risk/reward choice (go for a risky civilian or play safe); fairness rules so every death is the player's fault.
- Progression: speed curve (220 → 650 px/s over 180 s), difficulty ramp table (gaps, zapper length, risky-pattern chance, beams unlock at 25 s).
- Beginning and end: Title, Ready, Game Over, restart, persistent stats.
- Sources: DEVLOG Steps 6–7 (ramp table)
- Images: `2026-11-30_itch_gameplay_zapper.png` (early game), `2026-11-30_itch_gameover.png` (end of a run). TODO: a fast, dense late-game shot (2+ minutes in) to contrast with the early one; optional speed-curve chart (220 → 650 px/s)

## 5. Important Design Decisions
- About 6–8 decisions, each with the reason: 480×270 pixel resolution; one-button input; distance/time-based difficulty; hitbox smaller than the sprite and rescue area bigger than the laser core; reachability rule; track-then-lock beam; taxi moved to the street; sound choices (no laser hum, animal sounds for pets); the 1900/2.4 thrust trade-off.
- Sources: decision notes in each DEVLOG entry
- Images: `2026-11-28_art_mockup.png` (480×270 resolution decision), `2026-11-28_hero_size_fix.png` (hitbox/size decision)

## 6. UX, UI, and Accessibility
- Screens: Title (stats bar with LAST and RESET), How to Play, HUD, Pause, Game Over.
- UX details: Ready start hint, Game Over input lock, Quit hidden on web.
- Accessibility: one-button play, keyboard/mouse/touch, mute (M + button, saved), pause anytime, beam warning telegraph. Honest limits (colorblind contrast not checked).
- How feedback and progression are communicated: popups, HUD pop, screen shake, NEW BEST!, audio cues.
- Sources: DEVLOG Step 8, Phase 2 sound
- Images: `2026-11-30_itch_title.png` (current title: SOUND, RESET, stats bar), `2026-11-29_step8_howto.png`, `2026-11-29_step8_hud_popup.png`, `2026-11-29_step8_pause.png` (older pause, before the SOUND button; TODO: retake current pause), `2026-11-30_itch_gameover.png`

## 7. Visual or Level Design
- Art direction: pixel art, night NYC palette, pink lasers on a purple sky.
- Assets: City Parallax layers + custom ScrollLayer, AI-generated hero/rescue sprites cleaned with depixel.py, code-drawn mothership/beams/bubbles, Public Pixel font.
- Level design: the procedural spawner patterns and how layouts get denser over time.
- Sources: DEVLOG art entry, Steps 3–6, screenshots
- Images: `2026-11-28_art_mockup.png`, `2026-11-28_scrolling_city.png` (parallax layers), `2026-11-28_civilians.png`, `2026-11-29_rescue_kinds.png`, `2026-11-28_spawner.png` (level layout), `docs/art/itch_background.png` (page art from game assets)

## 8. Playtesting and Iteration (Eco Journey A/B/C structure)
- Revisions Before the Outside Playtest: self-playtest Sessions 1–8 and their fixes (thrust tuning, hero size, ungrabbable civilians → path check, speed ramp tuned twice, taxi moved to the street, sound check).
- A. Playtest Observations: a classmate on phone and PC; what he did and said.
- B. Feedback Analysis: "acceleration too quick" / "sensitive to touch" = the lift, not the scroll speed; the bark was masked by the chime.
- C. Revisions: thrust iterations (1700 → 1.8 → 1900/2.4) with the comparison table and the trade-off; bark delay and boost.
- Sources: PLAYTESTING.md, DEVLOG 2026-11-30
- Images (before → after pairs): `2026-11-28_hero_size_fix.png` (hero size), `2026-11-29_rescue_kinds.png` → `2026-11-29_taxi_on_street.png` (floating taxi moved to the street), `2026-11-29_step8_title.png` → `2026-11-30_itch_title.png` (title gained SOUND, RESET and the stats bar). TODO: chart of tap height / flight path old (2300/2.0/260) vs new (1900/2.4/250) from the measured numbers; timing diagram of chime vs bark before/after the 0.15 s delay; the thrust candidate comparison table (data in DEVLOG 2026-11-30)

## 9. Development Reflection
- What went well: step-by-step plan, testing each feature, documenting as I went.
- Challenges and how I solved them (3–5): Parallax street gap, reachability rule, test scripts deleting my save, OneDrive build folder, thrust/fairness trade-off.
- Working with AI: how I directed Claude Code and ChatGPT and checked their output (subagents for testing and docs).
- What I'd do next: colorblind check, more rescue kinds, power-ups.
- Sources: challenges in DEVLOG
- Images: optional `2026-11-28_scrolling_city.png` (Parallax street-gap story)

## 10. Sources and Assistance
- Asset tables: art, audio, fonts (author, source, licence; all CC0).
- AI disclosure: I designed the game and made the decisions; ChatGPT made the sprites and cover; Claude Code wrote the GDScript to my specifications.
- Tools: Godot, depixel.py, Playwright, etc.
- Sources: CREDITS.md
- Images: none needed (tables)

## Appendices
- A. Screenshots: `2026-11-30_itch_page.png` (the itch page), `2026-11-30_itch_title.png`, `2026-11-30_itch_gameplay_pets.png`, `2026-11-29_alien_beam_warning.png`, `2026-11-30_itch_gameover.png`, `2026-11-29_web_title.png` (web build)
- B. Rescue kinds and difficulty ramp tables

## Images still to make (TODO)
1. Gameplay-loop diagram (section 3.1)
2. My own gameplay shots: a +2 taxi or pod rescue popup, and a fast late-game moment (sections 3, 4)
3. Current Pause screen with the SOUND button (section 6)
4. Thrust before/after chart: tap height or flight path, old vs new (section 8)
5. Dog bark timing diagram, before/after (section 8)
6. Optional: speed-curve chart (section 4)

All screenshot paths are in `docs/screenshots/` unless a full path is given.
