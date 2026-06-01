# Rule: Gameplay

Applies to `scripts/systems/**`, `scripts/entities/**`, `scripts/components/**`, `scripts/main/game_root_2d.gd`, and gameplay data in `data/**`.

- Do not add new gameplay logic directly to `scripts/main/game_root_2d.gd`; keep it as scene wiring and navigation coordination.
- Use `scripts/systems/` for run systems and cross-entity gameplay rules.
- Use `scripts/entities/` for concrete entity behavior.
- Use `scripts/components/` for reusable collision, health, graze, magnet, or collectible behavior.
- Use real scenes/resources for reusable gameplay objects and configurations; do not create durable gameplay object structure ad hoc in scripts.
- Keep tuning values data-driven through `data/config`, `data/enemies`, `data/pickups`, `data/waves`, `data/missions`, `data/skill_trees`, `data/upgrades`, `data/permanent_upgrades`, and `data/player/variants`.
- `RunLoop2D` is a coordinator. Prefer adding behavior to focused systems such as `TimeSkillSystem2D`, `RewardSystem2D`, `SpawnSystem2D`, `InteractionSystem2D`, `MissionSystem2D`, `TutorialSystem2D`, `DeathWallSystem2D`, or `TimelineRewindSystem2D`.
- Wave shapes belong in `WaveData2D` resources when they are authored content; ambient recurring pickup patterns belong in `PickupSpawnConfig2D` plus `SpawnSystem2D`.
- Ask before changing the core loop, player control model, reward economy, difficulty curve, or progression pacing.
