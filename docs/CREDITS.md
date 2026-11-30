# Sources and Assistance

This file is the source for GDD section 10. The assignment requires that significant external assets, libraries, tutorials, templates, code, and AI assistance are clearly documented and credited.

## Art

| Asset | Creator / Source | License | Link | Used for |
|-------|------------------|---------|------|----------|
| Hero "Rush" sprites (`hero_fly_1/2`, `hero_fall`, `hero_hurt`, plus the downscaled `hero_fly_1_small`, `hero_fly_2_small`, `hero_hurt_small` used in-game), `zapper_emitter`, `energy_orb`, `shield_bubble`, `street_tile`, `icon`, itch.io cover | **AI-generated with ChatGPT (OpenAI)** from prompts written for this project, then cleaned up (pixel grid recovered, downscaled to native resolution, alpha hardened, street road filled; the hero fly and hurt frames were downscaled again with nearest neighbour to match `hero_fall`'s scale, since the generated frames came out at different sizes) | Generated for this project | originals in `docs/art/generated/` | Player character, laser emitters, pickups, street foreground, app icon, itch page cover |
| City Parallax pixel art: `city_sky.png`, `city_far.png`, `city_mid.png`, `city_near.png` in `assets/backgrounds/` | Gustavo Saraiva (OpenGameArt) | CC0 | https://opengameart.org/content/city-parallax-pixel-art | The 4 parallax layers of the NYC night skyline, drawn at 2× (240×135 → 480×270) |
| Rescue-target sprites in `assets/sprites/civilians/` (2 frames each): `office_1/2`, `kid_1/2`, `grandma_1/2`, `vendor_1/2`, `taxi_1/2`, `pod_1/2`, `dog_1/2`, `cat_1/2` | **AI-generated with ChatGPT (OpenAI)** from prompts written for this project (the rescue-variety idea, a burning taxi, a person in an alien pod and animals, is my own design), then sliced and downscaled by `tools/art/slice_civilians.gd` (most-common-colour-per-block filter, frames aligned on their feet) | Generated for this project | originals in `docs/art/generated/`: `new_yorkers.png`, `taxi_on_fire.png`, `alien_pod.png`, `animals.png` | Civilians, animals and vehicles the hero rescues |

The itch.io page background (`docs/art/itch_background.png`) uses no new external assets. It is composed from the game's own art credited above (City Parallax layers, street tile, hero and rescue sprites) plus the mothership drawn in its in-game colours, by a Godot `Image` script Claude Code wrote at my request.

The mothership is drawn in code (`scripts/mothership.gd`), so it has no art credit. The UFO Boss Set is not used for it.
The zapper laser beam is also drawn in code (`scripts/zapper.gd`). The UFO Set's `laser_beam.png` is not used; only the ChatGPT `zapper_emitter.png` is.
The tractor-beam bubble and the HELP!/WOOF!/MEW! speech bubbles and the alien-beam saucer, warning line and beam (`scripts/alien_beam.gd`, Step 7) around rescue targets are drawn in code (`scripts/civilian.gd`). The GrafxKid sprites are not used.

Third-party packs downloaded for possible use are listed in `docs/art/README.md`. Each one moves into this table once the game actually uses it.

## Audio

| Asset | Creator / Source | License | Link | Used for |
|-------|------------------|---------|------|----------|
| `sfx/rescue.wav` ← `General Sounds/Coins/sfx_coin_double1.wav` (unmodified, renamed) | Juhani Junkala (SubspaceAudio), *The Essential Retro Video Game Sound Effects Collection [512 sounds]* | CC0 (pack `INFO.txt`) | https://opengameart.org/content/512-sound-effects-8-bit-style | +1 rescue chime |
| `sfx/rescue_double.wav` ← `General Sounds/Coins/sfx_coin_cluster3.wav` (unmodified, renamed) | Juhani Junkala (SubspaceAudio), *The Essential Retro Video Game Sound Effects Collection [512 sounds]* | CC0 | https://opengameart.org/content/512-sound-effects-8-bit-style | +2 rescue (taxi, pod) |
| `sfx/ui_click.wav` ← `General Sounds/Menu Sounds/sfx_menu_select1.wav` (unmodified, renamed) | Juhani Junkala (SubspaceAudio), *The Essential Retro Video Game Sound Effects Collection [512 sounds]* | CC0 | https://opengameart.org/content/512-sound-effects-8-bit-style | Every button press |
| `sfx/hero_hit.wav` ← `Explosions/Shortest/sfx_exp_shortest_hard1.wav` (unmodified, renamed) | Juhani Junkala (SubspaceAudio), *The Essential Retro Video Game Sound Effects Collection [512 sounds]* | CC0 | https://opengameart.org/content/512-sound-effects-8-bit-style | Hero death hit |
| `sfx/beam_fire.wav` ← `Weapons/Lasers/sfx_wpn_laser3.wav` (unmodified, renamed) | Juhani Junkala (SubspaceAudio), *The Essential Retro Video Game Sound Effects Collection [512 sounds]* | CC0 | https://opengameart.org/content/512-sound-effects-8-bit-style | Alien beam fires |
| `sfx/hero_thrust.wav` ← `Movement/Vehicles/sfx_vehicle_plainloop.wav` (file unmodified; looped in import settings, played at pitch 1.3, -17 dB) | Juhani Junkala (SubspaceAudio), *The Essential Retro Video Game Sound Effects Collection [512 sounds]* | CC0 | https://opengameart.org/content/512-sound-effects-8-bit-style | Loop while holding fly |
| `sfx/new_best.wav` ← `General Sounds/Fanfares/sfx_sounds_fanfare1.wav` (unmodified, renamed) | Juhani Junkala (SubspaceAudio), *The Essential Retro Video Game Sound Effects Collection [512 sounds]* | CC0 | https://opengameart.org/content/512-sound-effects-8-bit-style | NEW BEST! on Game Over |
| `sfx/beam_charge.wav` ← `General Sounds/Weird Sounds/sfx_sound_poweron.wav` (**modified:** trimmed to 1.3 s, 0.15 s fade-out) | Juhani Junkala (SubspaceAudio), *The Essential Retro Video Game Sound Effects Collection [512 sounds]* | CC0 | https://opengameart.org/content/512-sound-effects-8-bit-style | Alien beam warning |
| `music/title.mp3` ← `title_screen.mp3` (unmodified, renamed, looped) | Juhani Junkala (SubspaceAudio), *5 Chiptunes (Action)* | CC0 (pack `INFO.txt`) | https://opengameart.org/content/5-chiptunes-action | Title, Ready and Game Over music |
| `music/run.mp3` ← `level1.mp3` (unmodified, renamed, looped) | Juhani Junkala (SubspaceAudio), *5 Chiptunes (Action)* | CC0 | https://opengameart.org/content/5-chiptunes-action | Music during a run |
| `sfx/cat_rescue.wav` ← `Meow.ogg` (**modified:** trimmed to 0.42 s, fade-out, light 8-bit crunch: resampled to 11 kHz + 8-bit crusher at 50% mix, +1 dB) | "Meow" by IgnasD (OpenGameArt) | CC0 | https://opengameart.org/content/meow | Cat rescue (with the chime) |
| `sfx/dog_rescue.wav` ← `dog_barking_mono.wav` (**modified:** first bark only, 0.28 s, fade-out, same 8-bit crunch, +3 dB) | "Dog barking mono" by Brandon Morris (submitted by HaelDB, OpenGameArt) | Dual OGA-BY 3.0 / CC0, **used under CC0** | https://opengameart.org/content/dog-barking-mono | Dog rescue (with the chime) |

All in `assets/audio/`. Originals are in `docs/art/audio/` (Junkala packs) and `docs/art/audio/oga-animals/` (cat, dog). I checked the CC0 licence on each OpenGameArt page before downloading. I left out a laser hum loop on purpose: many zappers are on screen at once, so it would get annoying.

## Fonts

| Font | Creator / Source | License | Link | Used for |
|------|------------------|---------|------|----------|
| Public Pixel (`assets/fonts/PublicPixel.ttf`) | GGBotNet (OpenGameArt) | CC0 | https://opengameart.org/content/public-pixel-font | "HELP!" speech bubbles on civilians (since Step 5); all menu, HUD, button and "+1"/"+2" popup text (since Step 8) |

## Tools and Engine

| Tool | Use |
|------|-----|
| Godot Engine 4.7 (MIT license) | Game engine and web export |
| Local Godot MCP bridge (`tools/mcp-godot`, editor addon `addons/ai_mcp_bridge`) | Project automation, carried over from the Collect the Coins lab (this project uses port 8766) |
| Web export preset | Copied from the Collect the Coins lab preset (threads off) |
| Git / GitHub | Version control |

## Tutorials and References

| Resource | Link | What it helped with |
|----------|------|---------------------|
| | | |

## AI Assistance

| Tool | What it was used for |
|------|----------------------|
| Claude Code (Anthropic) | Project planning, the development roadmap, documentation templates, finding CC0 asset packs, writing the image-generation prompts, processing the AI art into clean pixel sprites, Phase 1 Step 1 setup (input actions, the `GameManager` autoload in `scripts/game_manager.gd`, the Web export preset), Phase 1 Step 2 hero movement (`scripts/player.gd`, `scenes/player.tscn`, the test bed `scenes/test_player.tscn`), and Phase 1 Step 3 scrolling background (`scenes/city_background.tscn`, `scripts/city_background.gd`, `scripts/scroll_layer.gd`, the code-drawn mothership in `scripts/mothership.gd`), Phase 1 Step 4 zapper lasers (`scenes/zapper.tscn`, `scripts/zapper.gd`, the death fall in `scripts/player.gd`), and Phase 1 Step 5 civilians and scoring (`scenes/civilian.tscn`, `scripts/civilian.gd`, the `ScrollingObject` base class in `scripts/scrolling_object.gd`, the test launcher in `scripts/test_player.gd`), and Phase 1 Step 6 spawner (`scripts/spawner.gd`, the `Spawner` node in `scenes/test_player.tscn`, and an independent 2-minute layout checker used for testing), the Step 6 follow-up (the rescue-path check in `scripts/spawner.gd`, the eased speed ramp and per-kind points in `scripts/game_manager.gd`, the rescue-target kinds in `scripts/civilian.gd`, the ground-taxi Pattern C in `scripts/spawner.gd`, the sprite slicing tools `tools/art/slice_civilians.gd` and `tools/art/measure_sheet.gd`, and a brute-force path checker used for testing; round 3: the taxi `hit_offset` and larger grab radii in `scripts/civilian.gd`, and `recovery_boost` in `scripts/player.gd`), and Phase 1 Step 7 difficulty ramp and alien beams (`scenes/alien_beam.tscn`, `scripts/alien_beam.gd`, the difficulty ramp and beam scheduling in `scripts/spawner.gd`, built to my spec in PLAN.md Step 7), and Phase 1 Step 8 menus, HUD and saving (`scenes/main.tscn`, `scripts/main.gd` for the game loop, death shake and flash, `scripts/game_ui.gd` for the title, How to Play, HUD, pause and Game Over screens, `scripts/rescue_popup.gd` for the +1/+2 popup and sparkles, the `skip_title` flag in `scripts/game_manager.gd`, built to my spec in PLAN.md Step 8), and Phase 2 sound (the `Sound` autoload in `scripts/sound.gd`: music player, two 8-voice SFX pools, thrust loop, mix levels, mute on the master bus; the sound hooks in `scripts/player.gd`, `scripts/civilian.gd`, `scripts/alien_beam.gd`, `scripts/main.gd`, `scripts/game_ui.gd`; the saved `muted` setting in `scripts/game_manager.gd`; choosing the sound files from the CC0 packs, finding the cat and dog sounds, and trimming/processing the modified ones), the title stats bar with LAST and the RESET button (`_build_stats_bar()` in `scripts/game_ui.gd`, `last_score` and `reset_stats()` in `scripts/game_manager.gd`), and the changes after my first outside playtest (the thrust retune in `scripts/player.gd`, with values I chose from measured candidates, and the delayed dog bark in `scripts/sound.gd`; measuring the sound files and running the reachability sweeps used to compare the candidates), the Godot `Image` script that generated the itch.io page background from the game's own art, and the fresh-browser test of the itch page (Playwright, new Chromium profile). **Code authorship:** I designed the game and made all the design and tuning decisions. Claude Code wrote the GDScript to my specifications, and I directed, reviewed, tuned and tested it. |
| ChatGPT (OpenAI), text | Wrote a sound-finding prompt that I passed to Claude Code; its suggested file paths were not used |
| ChatGPT image generation (OpenAI) | Generating the hero, pickups, emitter, street strip, icon, and cover art, and the rescue-target sprites: people, animals, the burning taxi and the alien pod (see Art above) |
