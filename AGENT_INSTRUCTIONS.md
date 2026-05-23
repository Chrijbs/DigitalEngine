# Agent Instructions & Project Guidelines for Time Throttle Traverse

Welcome! This document provides the architectural guidelines, tool setups, and coding rules for the "Time Throttle Traverse" Godot 4.6 game project. Read these instructions carefully before making any codebase changes.

---

## 1. Project Context
- **Root Directory**: `d:/Projects/CAA/DigitalEngine/IndieGame/digital-engine`
- **Godot Version**: Godot 4.6
- **Godot Executable**: `D:/Godot/4.6/Godot_v4.6-stable_win64.exe`

---

## 2. Decoupled Architecture (CRITICAL)
The [main.gd](file:///d:/Projects/CAA/DigitalEngine/IndieGame/digital-engine/scripts/main.gd) script has been refactored and decoupled from a monolith to a coordinator.
- **Do NOT add new gameplay logic directly to `main.gd`**.
- All gameplay mechanics must be written in their respective manager nodes under `res://scripts/gameplay/`:
  - `SpawnDirector` ([spawn_director.gd](file:///d:/Projects/CAA/DigitalEngine/IndieGame/digital-engine/scripts/gameplay/spawn_director.gd)): Handles enemy formations, coin patterns, and item spawns.
  - `RewardManager` ([reward_manager.gd](file:///d:/Projects/CAA/DigitalEngine/IndieGame/digital-engine/scripts/gameplay/reward_manager.gd)): Handles score, combos, and fever mode.
  - `TimeController` ([time_controller.gd](file:///d:/Projects/CAA/DigitalEngine/IndieGame/digital-engine/scripts/gameplay/time_controller.gd)): Coordinates speed modes (Slow, Normal, Fast) and game clock rates.
  - `DeathWallController` ([death_wall_controller.gd](file:///d:/Projects/CAA/DigitalEngine/IndieGame/digital-engine/scripts/gameplay/death_wall_controller.gd)): Manages the warning/danger wall moving from the left.
  - `CollisionRewardResolver` ([collision_reward_resolver.gd](file:///d:/Projects/CAA/DigitalEngine/IndieGame/digital-engine/scripts/gameplay/collision_reward_resolver.gd)): Resolves player hits, grazes, collectible pickups, chain explosions, and time bursts.
  - `FXController` ([fx_controller.gd](file:///d:/Projects/CAA/DigitalEngine/IndieGame/digital-engine/scripts/gameplay/fx_controller.gd)): Handles particle spawning, sound queues, visual flashes, and screen shakes.

---

## 3. Global Singletons & Autoloads
- `EffectsManager`: Global Autoload for combining camera shakes and hit-stops.
- `/root/Progression`: Meta upgrade and progression save state loader. Accessible in `main.gd` via `_progression()`.

---

## 4. Reflection Compatibility Wrappers
- The debug cheat console ([cheat_console.gd](file:///d:/Projects/CAA/DigitalEngine/IndieGame/digital-engine/scripts/ui/cheat_console.gd)) calls reflection-based methods on `main.gd` using `.call()`.
- Do NOT delete or break the compatibility wrappers at the bottom of `main.gd` (e.g. `_add_floaty_text`, `_trigger_time_burst`, `_select_next_formation`). Forward them to their decentralized managers.

---

## 5. Visual/Resource Modification Guardrails
- **DO NOT Edit TSCN/TRES Directly**: Do not write raw text edits to `.tscn` or `.tres` files. Directly modifying them can corrupt UIDs, internal sub-resource indices, and scene dependencies. Always route these changes through the corresponding MCP tools (`scene_*`, `resource_*`).

---

## 6. Verification
- Validate compile correctness by running headlessly before committing:
  `D:/Godot/4.6/Godot_v4.6-stable_win64.exe --path d:/Projects/CAA/DigitalEngine/IndieGame/digital-engine --headless --quit-after 120 res://scenes/main.tscn`

---

## 7. Git & Version Control Guidelines
- **Conventional Commits**: Use the Conventional Commits format (e.g., `feat(spawn): ...`, `fix(main): ...`, `refactor(time): ...`).
- **Atomic & Clean Commits**: Make small, incremental, and descriptive commits. Commit immediately after completing and verifying a refactoring phase or fixing a bug.
- **Validate Before Commit**: Never commit code that breaks compilation. Always run the headless check before executing `git commit`.
- **Git Checkpoints**: Verify that the git status is clean before using scene modification tools to prevent unmanageable `.tscn` merge conflicts.
