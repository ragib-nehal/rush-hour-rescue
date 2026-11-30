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
- Scratch `--script` tests extending SceneTree: referencing global classes (Zapper, Player) or autoload identifiers in the scratch script fails to compile and the process then hangs idle forever (pkill it). Use `root.get_node("GameManager")`, duck-typing, and `await process_frame` before adding nodes. Pipe-to-grep hides output until exit; use `timeout`.
- Player scene can't be stepped manually in `_initialize` (Sound/onready null); mirror the integrator math in the scratch script instead.
- Spawner reachability sweep script (5 seeds x 120/150/180 s): ~1 min total when it compiles. Verified 2026-11-30: with thrust1700/boost1.8/rise240, falling-200 upward transitions fail 0/32/128 of 247/303/361 at 120/150/180 s (old physics ~0-3).
