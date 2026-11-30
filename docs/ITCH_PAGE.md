# itch.io page text

Paste-ready text for the Rush Hour Rescue itch.io page (class game jam entry).

## Title
Rush Hour Rescue

## Short description / tagline
Aliens are abducting New York. Fly in and save who you can!

## Description

**Aliens are abducting New York at rush hour.** A huge mothership hangs over the skyline, pulling New Yorkers, their pets and even taxis into the sky. You're Rush, the city's only flying hero. How many people can you save before the aliens take you down?

Rush Hour Rescue is a one-button endless flyer. Hold to fly up, let go to drop, and weave between laser zappers to grab everyone you can.

**How to play**
- **Hold SPACE, W, UP, the mouse button or your finger** to fly up. Let go to drop.
- **Touch** floating people, dogs and cats to rescue them (+1).
- Burning taxis on the street and people in alien pods are riskier, so they're worth **+2**.
- **Dodge** the laser zappers and don't crash into the street.
- When a **red dashed line** appears, an alien saucer is about to fire a beam across the screen. Move!
- **ESC or P** pauses. **M** mutes the sound.

The longer you survive, the faster the city scrolls, the tighter the gaps get, and the riskier the rescues become. Your best score, runs played and total people saved are kept between sessions.

**Made for** the CISC 3667 Fall 2026 final project jam (individual project).

## Credits
- **Design, direction, tuning and testing:** Ragib Nehal
- **Code:** GDScript written by Claude Code (Anthropic) to my specifications. I directed, reviewed, tuned and tested it.
- **Character, rescue and prop sprites, icon and cover:** AI-generated with ChatGPT (OpenAI) from my prompts, then cleaned up into pixel art
- **City Parallax backgrounds:** Gustavo Saraiva (OpenGameArt, CC0)
- **Music and most sound effects:** Juhani Junkala, "5 Action Chiptunes" and "The Essential Retro Video Game Sound Effects Collection" (CC0)
- **Cat meow:** IgnasD (OpenGameArt, CC0). **Dog bark:** Brandon Morris (OpenGameArt, CC0)
- **Font:** Public Pixel by GGBotNet (CC0)
- **Engine:** Godot 4.7

Full sources and licenses: https://github.com/ragib-nehal/rush-hour-rescue/blob/main/docs/CREDITS.md

## Upload settings
- **Kind of project:** HTML
- **Upload:** `build/rush-hour-rescue-web.zip` → tick **"This file will be played in the browser"**
- **Embed options:** Viewport **960 × 540**, tick **Fullscreen button**, leave "Automatically start on page load" off (the player clicks to start, which also unlocks browser audio). **Mobile friendly** stays unticked because the game needs a keyboard or mouse.
- **SharedArrayBuffer support:** leave **off** (the build is single-threaded)
- **Cover image:** `docs/art/itch_cover.png` (1260×1000, 2× the 630×500 itch size; `itch_cover_630x500.png` is the exact-size copy). Made from the ChatGPT `generated/cover.png` with the title added in Public Pixel.
- **Page background (Edit theme):** `docs/art/itch_background.png` (2880×680, the game's 2× pixel scale). Built from the game's own art (City Parallax layers, street tile, hero, rescue sprites, and a mothership drawn in the in-game colours). Position **top center**, repeat **horizontally** (it tiles seamlessly). Background colour **#1a103e**, the sky colour, so the rest of the page blends into the faded street.
- **Screenshots:** `docs/screenshots/2026-11-29_web_title.png`, `2026-11-29_step8_hud_popup.png`, `2026-11-29_alien_beam_warning.png`, `2026-11-29_web_gameover.png`
- **Genre:** Action. **Tags:** endless-runner, one-button, pixel-art, superhero, aliens, flying, arcade
- **Visibility:** Draft or Restricted until it's tested in an incognito window, then submit to the class jam: https://itch.io/jam/cisc-3667-f26-final-project-submission
