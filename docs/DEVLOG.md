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
