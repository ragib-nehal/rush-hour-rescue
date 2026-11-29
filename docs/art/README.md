# Art and Audio Library

This folder holds the raw downloaded asset packs for **Rush Hour Rescue**. Everything here is **CC0 (public domain)**, so attribution is not legally required, but every pack is credited anyway as the assignment asks.

- **Godot ignores this folder.** The `.gdignore` file stops Godot from importing it, which keeps 500+ sound files out of the web build.
- **Files the game uses get copied to `assets/`** and logged in `docs/CREDITS.md` at that time.
- **Style:** pixel art. Godot's texture filter must be set to Nearest so the sprites stay crisp.

## Sources

| Folder | Pack | Author | License | Link | Planned use |
|--------|------|--------|---------|------|-------------|
| `backgrounds/city-parallax/` | City Parallax pixel art | Gustavo Saraiva | CC0 | https://opengameart.org/content/city-parallax-pixel-art | Parallax NYC night skyline (4 layers at 240×135, drawn at 2×). **Used since Step 3, credited in CREDITS.md.** |
| `characters/classic-hero-and-baddies/` | Classic hero and baddies pack | GrafxKid | CC0 | https://opengameart.org/content/classic-hero-and-baddies-pack | Reference only. *(2026-11-28: civilians will be ChatGPT-generated instead of recolored from this pack.)* |
| `characters/classic-hero/` | Classic Hero | GrafxKid | CC0 | https://opengameart.org/content/classic-hero | Extra hero poses and reference |
| `characters/arcade-platformer/` | Arcade Platformer Assets | GrafxKid | CC0 | https://opengameart.org/content/arcade-platformer-assets | Sparkles, puffs, hearts, and score digits for the energy pickup and effects |
| `enemies/ufo-set/` | Basic UFO Set | TheScientist | CC0 | https://opengameart.org/content/basic-ufo-set | Alien drones and small UFOs as the second obstacle type, plus the laser beam and charge-up sprites |
| `enemies/ufo-boss-set/` | UFO Boss Set | TheScientist | CC0 | https://opengameart.org/content/ufo-boss-set | Not used for the mothership (drawn in code instead, Step 3). Maybe a boss later. |
| `obstacles/missile/` | Missile - 32x32 | msavioti | CC0 | https://opengameart.org/content/missile-32x32 | Alien missile obstacle (rotated to fly sideways) |
| `effects/pixel-explosions/` | Jet Plane Sprites, Effects, and Tilesets (effects only) | cptdrunkbear | CC0 | https://opengameart.org/content/jet-plane-sprites-effects-and-tilesets | Crash, explosion, and smoke animations |
| `ui/pixel-simplicity-gui/` | Simple Pixel GUI (Programmer Art) | domsson | CC0 | https://opengameart.org/content/simple-pixel-gui-programmer-art | Button and panel frames for the menus |
| `fonts/boxy-bold/` | Boxy Bold TrueType Font | William Thompson (from Clint Bellanger's original) | CC0 | https://opengameart.org/content/boxy-bold-truetype-font | Title and heading font |
| `fonts/public-pixel/` | Public Pixel Font | GGBotNet | CC0 | https://opengameart.org/content/public-pixel-font | Body, HUD, and button text. **Used since Step 5 (HELP! bubbles), credited in CREDITS.md.** |
| `audio/music-5-action-chiptunes/` | 5 Chiptunes (Action) | Juhani Junkala (SubspaceAudio) | CC0 | https://opengameart.org/content/5-chiptunes-action | **Used since Phase 2:** `title_screen.mp3` (title) and `level1.mp3` (run), credited in CREDITS.md. Unused: `level2`, `level3`, `ending`. |
| `audio/sfx-512-8bit/` | 512 Sound Effects (8-bit style) | Juhani Junkala (SubspaceAudio) | CC0 | https://opengameart.org/content/512-sound-effects-8-bit-style | **Used since Phase 2:** 8 sounds (rescue, UI click, hit, beam, thrust, fanfare), credited in CREDITS.md. Pack title in `INFO.txt`: *The Essential Retro Video Game Sound Effects Collection [512 sounds]*. |
| `audio/oga-animals/Meow.ogg` | Meow | IgnasD | CC0 | https://opengameart.org/content/meow | **Used** (processed) as the cat rescue sound, credited in CREDITS.md |
| `audio/oga-animals/dog_barking_mono.wav` | Dog barking mono | Brandon Morris (submitted by HaelDB) | OGA-BY 3.0 / CC0 (used under CC0) | https://opengameart.org/content/dog-barking-mono | **Used** (processed) as the dog rescue sound, credited in CREDITS.md |
| `audio/oga-animals/kitten_mew-1.wav` | Kitten mew | AntumDeluge | CC0 | https://opengameart.org/content/kitten-mew | Downloaded as a cat alternative, not used |

## Art still to create

These pieces aren't covered by a pack, so we make them by adapting the art above:

- **Hero "Rush":** adapt a GrafxKid character by recoloring it to a teal suit, adding an orange cape, and drawing flying, falling, and hurt poses.
- **Zapper emitters:** draw small pixel emitters, or use `drone.png`, with a beam drawn in code.
- **Shield bubble and energy pickup:** recolor the arcade-platformer sparkle or `laser_chargeup.png`, or draw them in code.
- **Street and ground strip:** pixel tiles or a code-drawn street to sit under the city layers.
- **itch.io cover image:** a game screenshot with the title in Boxy Bold.

## Packs considered and rejected

- **Pixel Shmup (Kenney) and the Jet Plane sprites:** both are top-down, so they don't fit a side-scroller. Only the explosions from the Jet Plane pack were kept.
- **2D Explosion Animations (Sinestesia):** painted rather than pixel art, and 15 MB.
- **Warped City (ansimuz):** a cyberpunk style that clashes with the city skyline.
- **Kenney.nl direct downloads:** the site blocks automated downloads, so OpenGameArt mirrors were used instead.
