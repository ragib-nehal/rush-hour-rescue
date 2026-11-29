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
