# Rush Hour Rescue: Claude Code project notes

This is the CISC 3667 final project, an individual project. It is a 2D one-button endless flyer over NYC during an alien attack, built in **Godot 4.7.2**.
**Due:** Tue **Dec 1, 2026** before class. The game goes on the itch.io class jam, and the GDD plus source go to Brightspace. **Presentations:** Dec 1–10 (8–10 min).
**Repo:** https://github.com/ragib-nehal/rush-hour-rescue. The assignment docs (PDF brief + Check-In #1/#2 .docx) are in the parent folder `../`.

## Working rules (from the user)
- **Never add Claude attribution or a `Co-Authored-By` line** to commits or PRs. Commits are authored only by the user.
- **Wait for an explicit go-ahead before writing game code.** Phrases like "back to the project" don't count. Summarize and ask instead.
- Commit and push only when asked.
- Keep the project matching GitHub unless told otherwise. Ask before deleting or overwriting anything.

## Key docs
- `docs/PLAN.md` has the full plan: 3 phases, with Phase 1 broken into 9 steps, each with a "Check" line.
- `docs/DEVLOG.md`, `docs/CREDITS.md`, and `docs/PLAYTESTING.md` hold the evidence for the GDD. Keep them current.
- `docs/GDD.md` stays blank until Phase 3.
- `docs/art/README.md` lists the CC0 asset library, with sources and licenses. Godot ignores this folder via `docs/art/.gdignore`.

## Subagents (`.claude/agents/`)
- `game-tester` (Sonnet) tests after each feature. It reports problems and never fixes them.
- `docs-supervisor` (Opus) runs after each step and keeps the docs in line with the assignment rubric. It only edits `docs/`.

## Tech decisions so far
- Godot 4.7.2 at `/opt/homebrew/bin/godot`, GDScript, **Compatibility renderer**, Web export with **thread support off** (copy the preset from the Collect the Coins lab).
- Texture filter is **Nearest**, for pixel art.
- **Proposed** (awaiting the user's OK): an internal resolution of **480×270**, scaled up. The mockup is `docs/screenshots/2026-11-28_art_mockup.png`. `project.godot` currently says 1280×720.
- **Art:** pixel style. The hero and other custom sprites were generated with ChatGPT and cleaned up with `tools/art/depixel.py` into `assets/sprites/`. The background is the City Parallax pack. Drones and UFOs replace jets as the second obstacle type.
- **Audio:** Juhani Junkala's CC0 music (MP3) and 512 SFX, in `docs/art/audio/`.
- **Local MCP:** `.mcp.json` points to `tools/mcp-godot`. Its editor addon `addons/ai_mcp_bridge` prints harmless "Unicode parsing error … NUL" warnings and uses port 8765, the same port as the Collect the Coins lab.

## Status (as of 2026-11-28)
**Done:** planning, repo setup, docs templates, the art and audio library, the processed sprites, and both subagents.
**Not started:** all game code. `scenes/` and `scripts/` are empty. We are behind schedule: Phase 1 was planned for Nov 27.

**Open questions for the user** (ask before starting):
1. Generate civilians with ChatGPT (prompt #5: a 24×32 waving civilian, 2–4 variants), or recolor the GrafxKid sprites? The GrafxKid ones look too simple next to the hero.
2. Approve the 480×270 internal resolution?
3. For the MCP addon warnings: change its port or disable the addon?
4. Add a line here telling the main agent to run `game-tester` and `docs-supervisor` automatically after each feature or step?
5. Get the go-ahead to start **Phase 1, Step 1**: project setup, which covers the input actions, the `GameManager` autoload, and the Web export preset.

**Next after that:** Phase 1 Steps 2–9 (see `docs/PLAN.md`). Run `game-tester` after each step and `docs-supervisor` after each step. Commit each step separately.
