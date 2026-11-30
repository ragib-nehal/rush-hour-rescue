# Rush Hour Rescue: Claude Code project notes

This is the CISC 3667 final project, an individual project. It is a 2D one-button endless flyer over NYC during an alien attack, built in **Godot 4.7.2**.
**Due:** Tue **Dec 1, 2026** before class. The game goes on the itch.io class jam, and the GDD plus source go to Brightspace. **Presentations:** Dec 1–10 (8–10 min).
**Repo:** https://github.com/ragib-nehal/rush-hour-rescue. The assignment docs (PDF brief + Check-In #1/#2 .docx) are in the parent folder `../`.

## Working rules (from the user)
- **Never add Claude attribution or a `Co-Authored-By` line** to commits or PRs. Commits are authored only by the user.
- **Wait for an explicit go-ahead before writing game code.** Phrases like "back to the project" don't count. Summarize and ask instead.
- Commit and push only when asked.
- Keep the project matching GitHub unless told otherwise. Ask before deleting or overwriting anything.
- **Save file in tests:** the real save is `~/Library/Application Support/Godot/app_userdata/Rush Hour Rescue/save.cfg` and holds the user's own play stats. Tests must back it up first and restore it afterwards. Never just delete it (a 12-run save was lost this way on 2026-11-28).
- **AI disclosure (decided 2026-11-28):** CREDITS says the user designed the game and made all the design and tuning decisions, and that Claude Code wrote the GDScript to their specifications, with the user directing, reviewing, tuning and testing it. Keep it accurate as the code grows.

## Key docs
- `docs/PLAN.md` has the full plan: 3 phases, with Phase 1 broken into 9 steps, each with a "Check" line.
- `docs/DEVLOG.md`, `docs/CREDITS.md`, and `docs/PLAYTESTING.md` hold the evidence for the GDD. Keep them current.
- `docs/GDD.md` holds the approved GDD outline, with the images each section needs. The final GDD is written as a **Google Doc** in the style of the user's earlier Eco Journey GDD (in their Drive).
- `docs/art/README.md` lists the CC0 asset library, with sources and licenses. Godot ignores this folder via `docs/art/.gdignore`.

## Subagents (`.claude/agents/`)
- `game-tester` (Sonnet) tests after each feature. It reports problems and never fixes them.
- `docs-supervisor` (Opus) runs after each step and keeps the docs in line with the assignment rubric. It only edits `docs/`.
- **Run both automatically** (user-approved 2026-11-28): after each feature or Phase step, run `game-tester` and then `docs-supervisor` without asking, and report what they found.

## Tech decisions so far
- Godot 4.7.2 at `/opt/homebrew/bin/godot`, GDScript, **Compatibility renderer**, Web export with **thread support off** (copy the preset from the Collect the Coins lab).
- Texture filter is **Nearest**, for pixel art.
- **Resolution (approved):** an internal resolution of **480×270**, stretch mode `viewport`, aspect `keep`, window 1440×810 (3×). The mockup is `docs/screenshots/2026-11-28_art_mockup.png`. Note that PLAN.md still says 1280×720, and the itch viewport should be an integer multiple (960×540 or 1440×810).
- **Civilians (decided):** the user generates them with ChatGPT prompt #5 (a 24×32 waving civilian, 2–4 variants), and they get cleaned up with `depixel.py`. Use a placeholder until they arrive.
- **Art:** pixel style. The hero and other custom sprites were generated with ChatGPT and cleaned up with `tools/art/depixel.py` into `assets/sprites/`. The background is the City Parallax pack. Drones and UFOs replace jets as the second obstacle type.
- **Audio:** Juhani Junkala's CC0 music (MP3) and 512 SFX, in `docs/art/audio/`.
- **Local MCP:** `.mcp.json` points to `tools/mcp-godot`. Its editor addon `addons/ai_mcp_bridge` prints harmless "Unicode parsing error … NUL" warnings. It now uses port **8766**, set by `[ai_mcp_bridge] port` in `project.godot` (a project override added to `bridge_panel.gd`) and in `.mcp.json`, so it doesn't clash with the Collect the Coins lab on 8765.
- `docs/.gdignore` keeps Godot from importing anything under `docs/`.

## Status (as of 2026-11-30)
**The game is essentially done.** Phase 1 (Steps 1–9) and the Phase 2 sound, music and mute work are committed. The game is live at https://ragib-nehal.itch.io/rush-hour-rescue and passed a fresh-browser test.
- First outside playtest (a classmate, on phone and PC) led to two fixes, both in `a933ba8`: hero thrust 1900, recovery_boost 2.4, max_rise 250, and the dog bark playing 0.15 s after the chime.
- Latest commit: `088a320`.

**Now:** writing the GDD, plus small tweaks only if needed. Code changes still need an explicit go-ahead.

**Open items:**
1. Paste the fixed description into itch, and set the itch background to repeat-x with colour #1a103e.
2. The user's hands-on check of the new thrust and the dog bark.
3. One person playing from the itch link without help.
4. The GDD images still to make (listed at the end of `docs/GDD.md`).
5. Draft the GDD as a Google Doc.
6. Submit to the class jam before class on Dec 1. The user said to leave this for now.
