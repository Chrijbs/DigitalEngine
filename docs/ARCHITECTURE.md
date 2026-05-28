# DigitalEngine2D Architecture

This project now uses the cleaned 2D runtime as the only runtime path.

## Folders

- `res://scenes/main/`: playable scene entry.
- `res://scenes/entities/`: reusable actor scenes.
- `res://scenes/ui/`: title, HUD, pause, summary, cheat panel, screen effects, and UI materials.
- `res://scenes/effects/`: reusable particle effects.
- `res://scripts/main/`: scene wiring and startup.
- `res://scripts/systems/`: gameplay systems and run coordinators.
- `res://scripts/entities/`: actor lifecycle, player, pickup, and movement execution.
- `res://scripts/data/`: resource schemas.
- `res://scripts/ui/`: UI presenters and screen scripts.
- `res://scripts/effects/`: effect helper scripts.
- `res://data/`: designer-editable config, catalog, enemies, pickups, waves, boss interface, and build profiles.
- `res://assets/`: source sprites, audio, and UI icons.

## Runtime Owners

- `GameRoot2D`: scene wiring, dependency injection, restart/title flow.
- `RunLoop2D`: per-frame coordinator only.
- `RunState2D`: run phase, survival time, timer, game over.
- `InputController2D`: W/S, mouse fast/slow, Q/E, pause, cheat panel input.
- `TimeModeController2D`: fast/slow throttle, Snap and Burst cooldown state.
- `TimeSkillSystem2D`: Time Snap / Burst validation, cost, clear trigger, feedback routing.
- `RewardSystem2D`: score, combo, fever, coins, energy, Backlash.
- `SpawnSystem2D`: spawn timing and spawn requests.
- `WaveScheduler2D`: wave weighting, min-time filtering, anti-repeat, fever filtering.
- `SpawnRequestBuilder2D`: converts `WaveData2D` into spawn requests.
- `SpawnFactory2D`: instantiates entities from `ContentCatalog2D`.
- `InteractionSystem2D`: hit, graze, collect, magnet, gravity, Burst clear/drop execution.
- `InteractionPolicy2D`: interaction classification helper.
- `MovementExecutor2D`: applies movement profiles.
- `BossSystem2D`: boss interface and minimal boss flow.
- `HudPresenter2D`: maps runtime state to HUD.
- `FeedbackSystem2D`, `ScreenEffects2D`, `AudioSystem2D`: presentation feedback and sound.

## Content Entry Points

- Main config: `res://data/config/game_config_2d.tres`
- Visual feedback config: `res://data/config/feedback_visual_default.tres`
- Pickup spawn config: `res://data/config/pickup_spawn_default.tres`
- Content catalog: `res://data/content/content_catalog_2d.tres`
- Audio catalog: `res://data/content/audio_catalog_2d.tres`

Designers add resources under `res://data/enemies/`, `res://data/pickups/`, `res://data/waves/`, `res://data/boss/`, and `res://data/build_profiles/`, then register them in `ContentCatalog2D`.

## Verification

```bash
/Applications/Godot.app/Contents/MacOS/Godot --path /Users/chrisqiao/Desktop/DigitalEngine2D --headless --quit-after 120 res://scenes/main/main_2d.tscn
```

```bash
/Applications/Godot.app/Contents/MacOS/Godot --path /Users/chrisqiao/Desktop/DigitalEngine2D --headless --quit-after 10
```
