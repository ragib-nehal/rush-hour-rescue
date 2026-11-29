# Sources and Assistance

This file is the source for GDD section 10. The assignment requires that significant external assets, libraries, tutorials, templates, code, and AI assistance are clearly documented and credited.

## Art

| Asset | Creator / Source | License | Link | Used for |
|-------|------------------|---------|------|----------|
| Hero "Rush" sprites (`hero_fly_1/2`, `hero_fall`, `hero_hurt`), `zapper_emitter`, `energy_orb`, `shield_bubble`, `street_tile`, `icon`, itch.io cover | **AI-generated with ChatGPT (OpenAI)** from prompts written for this project, then cleaned up (pixel grid recovered, downscaled to native resolution, alpha hardened, street road filled) | Generated for this project | originals in `docs/art/generated/` | Player character, laser emitters, pickups, street foreground, app icon, itch page cover |
| *Planned:* civilian sprites (2–4 variants, 24×32, waving) | **AI-generated with ChatGPT (OpenAI)** from prompt #5, then cleaned up with `tools/art/depixel.py` like the hero | Generated for this project | originals will go in `docs/art/generated/` | Civilians to rescue (replaces the planned GrafxKid recolor). Fill in the file names once they're in `assets/sprites/`. |

Third-party packs downloaded for possible use are listed in `docs/art/README.md`. Each one moves into this table once the game actually uses it.

## Audio

| Asset | Creator / Source | License | Link | Used for |
|-------|------------------|---------|------|----------|
| | | | | |

## Fonts

| Font | Creator / Source | License | Link | Used for |
|------|------------------|---------|------|----------|
| | | | | |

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
| Claude Code (Anthropic) | Project planning, the development roadmap, documentation templates, finding CC0 asset packs, writing the image-generation prompts, processing the AI art into clean pixel sprites, Phase 1 Step 1 setup (input actions, the `GameManager` autoload in `scripts/game_manager.gd`, the Web export preset), and Phase 1 Step 2 hero movement (`scripts/player.gd`, `scenes/player.tscn`, the test bed `scenes/test_player.tscn`). **Code authorship:** I designed the game and made all the design and tuning decisions. Claude Code wrote the GDScript to my specifications, and I directed, reviewed, tuned and tested it. |
| ChatGPT image generation (OpenAI) | Generating the hero, pickups, emitter, street strip, icon, and cover art, and (planned) the civilian sprites (see Art above) |
