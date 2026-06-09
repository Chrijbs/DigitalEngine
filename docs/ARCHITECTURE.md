# DigitalEngine Architecture

The active runtime is the Godot 4.6 2D path. Treat legacy non-`_2d` scenes and scripts as non-baseline unless a task explicitly asks to inspect or compare them.

## Entry Points

- Project main scene: `res://scenes/ui/title_screen_2d.tscn`
- Gameplay scene: `res://scenes/main/main_2d.tscn`
- Root gameplay script: `res://scripts/main/game_root_2d.gd`
- Main config resource: `res://data/config/game_config_2d.tres`
- Content catalog: `res://data/content/content_catalog_2d.tres`

## Folders

- `res://scenes/main/`: playable runtime scene.
- `res://scenes/entities/`: reusable gameplay actor scenes.
- `res://scenes/ui/`: title, save slots, preparation, settings, HUD, pause, summary, upgrade choice, tutorial overlay, cheat panel, screen effects, styles, materials, and widgets.
- `res://scenes/effects/`: reusable effect scenes.
- `res://scripts/main/`: scene wiring and top-level navigation coordination.
- `res://scripts/systems/`: run-time gameplay systems and coordinators.
- `res://scripts/entities/`: player, actors, pickups, and movement execution.
- `res://scripts/ui/`: UI presenters and screen scripts.
- `res://scripts/meta/`: save slots, progression, settings, and loadout resolution.
- `res://scripts/data/`: Resource schemas.
- `res://scripts/effects/`: effect helper scripts.
- `res://data/config/`: config resources composed by `GameConfig2D`.
- `res://data/content/`: content and audio catalogs.
- `res://data/enemies/`: enemy `EntityData2D` resources.
- `res://data/pickups/`: pickup `EntityData2D` resources and pickup profiles.
- `res://data/waves/`: `WaveData2D` resources.
- `res://data/missions/`: persistent mission resources.
- `res://data/skill_trees/` and `res://data/upgrades/`: in-run upgrade trees and upgrade nodes.
- `res://data/permanent_upgrades/`: meta progression upgrades.
- `res://data/player/variants/` and `res://data/player/visuals/`: ship variants and player sprite-sheet visual mapping.
- `res://assets/`: source sprites, atlases, UI icons, fonts, background art, and other raw assets.
- `res://tools/`: local validation/debug scripts that are not gameplay runtime systems.

## Runtime Owners

- `GameRoot2D`: scene wiring, dependency injection, save/meta flow handoff, restart/title/preparation navigation.
- `RunLoop2D`: per-frame coordinator only; it sequences input, time, rewards, spawning, entities, interactions, rewind, tutorial, missions, and summary emission.
- `RunState2D`: run phase, survival time, start/max/remaining time, pause, and finish reason.
- `InputController2D`: W/S movement, mouse fast/slow, E Snap, Space Burst, R pressure release, pause, and cheat panel input.
- `TimeModeController2D`: fast/slow throttle, overdrive/backlash timing, Snap and Burst cooldown state.
- `TimeSkillSystem2D`: Time Snap and Burst validation, costs, clear trigger, fever upgrade routing, and feedback calls.
- `TimelineRewindSystem2D`: Fever collision rewind, collected-pickup removal, destroyed-enemy restoration, and post-rewind cleanup.
- `DeathWallSystem2D`: death wall advancement, damage, particles, and difficulty scaling.
- `RewardSystem2D`: score, score breakdown stats, combo, fever, coins, energy, run income, mission rewards, and time gain/drain accounting.
- `SpawnSystem2D`: wave cadence, pending spawn requests, natural pickup patterns, Burst greed coin window, and spawn modifiers.
- `WaveScheduler2D`: wave weighting, min-time filtering, tutorial filtering, anti-repeat, and fever filtering.
- `SpawnRequestBuilder2D`: converts `WaveData2D` base/phase/pickup formation elements into spawn requests.
- `SpawnFactory2D`: instantiates entities only from `ContentCatalog2D`.
- `InteractionSystem2D`: hit, graze, collect, magnet, gravity, Burst clear/drop execution, and pickup collection signals.
- `MissionSystem2D`: persistent three-mission state, progress tracking from `RewardSystem2D.run_stats`, completion reward, and single-mission refresh.
- `UpgradeSystem2D`: score-gated level-ups, skill tree prerequisites, upgrade choice state, and acquired upgrade lookup.
- `TutorialSystem2D`: tutorial stages, timer/death-wall suppression, overlay messaging, and seamless handoff into a real run.
- `WorldBackground2D`: draw-order background layers, reserved UI bands, lane/play-area guides, and per-frame scroll integration.
- `VisualCanvas2D`: run-time overlay visuals for fever, acceleration, slow mode, and death wall feedback. It does not own the world background.
- `HudPresenter2D`: maps runtime state to HUD dictionaries; it does not compute gameplay.
- `FeedbackSystem2D`, `ScreenEffects2D`, `AudioSystem2D`: event feedback, shader/camera effects, and audio playback.
- `ProgressionRepository2D`: slot-backed meta progression, player variant ownership, equipped skill trees, permanent upgrade levels, best score, wallet, tutorial completion, and mission persistence.
- `SettingsRepository2D`: audio/display settings used by both title settings and pause settings.

## Config Composition

`GameConfig2D` is a composition resource. Add new balance/config areas as sub-resources instead of bloating one script when the values have a distinct owner.

Current sub-configs:

- `run_balance_config`: playfield, start/max time, difficulty, level-up score thresholds.
- `player_tuning_config`: player movement, collision, slow pressure, and input feel values.
- `time_mode_config`: fast/slow/overdrive/backlash/Snap/Burst timing.
- `reward_config`: score, combo, fever, graze, energy, and reward values.
- `spawn_tuning_config`: wave cadence and spawn pacing.
- `pickup_spawn_config`: coin, heart, time shard, magnet, and Burst greed pickup values.
- `feedback_visual_config`: hit stop, shake, colors, overlays, sprite fallback visuals, missile warning, and VFX tuning.
- `world_background_config`: layered background art and fallback guide drawing.
- `rewind_config`: Fever rewind duration, easing, replay behavior, and penalties.
- `death_wall_config`: death wall speed, scaling, damage, and visual pulse values.
- `meta_progression_config`: save path, skill slots, shop discount, and slot costs.
- `tutorial_config`: tutorial sequence, prompts, disabled systems, and handoff rules.
- `mission_config`: active mission count and mission pool.

## UI Flow

- `title_screen_2d.tscn`: start new save, continue, settings entry.
- `save_slot_screen_2d.tscn`: three-slot save selection.
- `preparation_screen_2d.tscn`: ship choice, equipped skill trees, shop entry, and start run.
- `settings_screen_2d.tscn`: title-level audio/display settings.
- `main_2d.tscn`: gameplay runtime.
- `hud_2d.tscn`: HUD plus pause menu, pause settings, mission display, and in-run game-over overlay.
- `upgrade_choice_2d.tscn`: score level-up choices.
- `run_summary_2d.tscn`: end-of-run summary and detailed score breakdown.
- `tutorial_overlay_2d.tscn`: tutorial text during the first formal run.
- `cheat_panel_2d.tscn`: local debug controls.

UI structure should live in scenes/resources. UI scripts bind nodes, connect signals, update dynamic text/values, and request state changes.

## Content Entry Points

Designers add or tune content resources, then register them in `ContentCatalog2D` when they need to become spawnable/selectable:

- Enemies: `res://data/enemies/`
- Pickups: `res://data/pickups/`
- Waves: `res://data/waves/`
- Missions: `res://data/missions/` and `res://data/config/mission_default.tres`
- Player variants: `res://data/player/variants/`
- Player visuals: `res://data/player/visuals/`
- Skill trees: `res://data/skill_trees/`
- In-run upgrades: `res://data/upgrades/`
- Permanent upgrades: `res://data/permanent_upgrades/`
- Audio: `res://data/content/audio_catalog_2d.tres`
- Runtime asset roots for theme swaps: `res://data/content/active_asset_manifest_2d.tres`

## Wave Authoring Model

`WaveData2D` supports:

- `elements`: always included spawn elements.
- `phase_switch_time`: survival time that switches phase elements.
- `early_elements`: included before `phase_switch_time`.
- `late_elements`: included at or after `phase_switch_time`.
- `coin_formation_elements`: designer-authored coin formation elements.
- `time_shard_formation_elements`: designer-authored time shard formation elements.
- `boost_gate_formation_elements`: designer-authored boost gate elements.

All entries are `WaveSpawnElement2D` resources with `entity_id`, `lane`, `delay`, `x_offset`, `y_offset`, and tags. Keep formation logic in data when the shape is authored; use `SpawnSystem2D` procedural pickup patterns only for ambient recurring pickups.

## Save And Local Validation

Godot writes `user://` data during many scene runs. On macOS, run validation with a temporary `HOME` unless you intentionally want to use the real local save:

```bash
tmp_home=$(mktemp -d)
HOME="$tmp_home" /Applications/Godot.app/Contents/MacOS/Godot --path /Users/chrisqiao/Desktop/DigitalEngine --headless --quit-after 120 res://scenes/main/main_2d.tscn
rc=$?
rm -rf "$tmp_home"
exit $rc
```

Balance probe:

```bash
tmp_home=$(mktemp -d)
HOME="$tmp_home" /Applications/Godot.app/Contents/MacOS/Godot --path /Users/chrisqiao/Desktop/DigitalEngine --headless --script tools/run_balance_probe.gd
rc=$?
rm -rf "$tmp_home"
exit $rc
```
