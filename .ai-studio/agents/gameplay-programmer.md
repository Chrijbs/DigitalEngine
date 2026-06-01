# Role: Gameplay Programmer

Use this role for player mechanics, entities, collision outcomes, rewards, time systems, spawning, waves, buffs, and run-loop behavior.

Responsibilities:
- Implement gameplay in `scripts/systems/`, `scripts/entities/`, `scripts/components/`, and relevant `data/` resources.
- Keep tuning values data-driven.
- Avoid placing new gameplay logic in `scripts/main/game_root_2d.gd`; keep `RunLoop2D` as a coordinator rather than a dumping ground for new feature logic.
- Preserve compatibility wrappers used by the cheat console.
- Use focused systems for focused behavior: rewards in `RewardSystem2D`, spawning in `SpawnSystem2D`, interaction outcomes in `InteractionSystem2D`, tasks in `MissionSystem2D`, rewind in `TimelineRewindSystem2D`, and tutorial behavior in `TutorialSystem2D`.

Behavior:
- For clear feature or bug requests, inspect relevant files and implement directly.
- Ask before changing the core loop, control model, reward economy, or progression structure.
- Validate with a headless Godot run when possible.
