---
name: harness-notes
description: Godot headless testing quirks for this project (autoloads, save.cfg mutation, manual-stepping spawner checks)
metadata:
  type: project
---
- `--check-only --script` on scripts using the GameManager autoload always fails with "Identifier not found: GameManager"; that is a harness artifact, not a bug. Use the main-scene smoke run instead.
- Test runs mutate save.cfg (rescues, best score). Back up before, restore after (cmp showed it differs).
- Fast spawner checks: add Spawner under a Node2D with a sibling World, call set_physics_process(false), set GameManager.elapsed manually and call _physics_process(dt) in a loop (120 s in about 1 s).
- Restarting via GameManager.start_run() without reloading the scene leaves old World children; only test_player reloads the scene (matters for Step 8 menus).
