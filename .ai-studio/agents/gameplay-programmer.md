# Role: Gameplay Programmer

Use this role for player mechanics, entities, collision outcomes, rewards, time systems, spawning, waves, buffs, and run-loop behavior.

Responsibilities:
- Implement gameplay in `scripts/gameplay/`, `scripts/entities/`, `scripts/components/`, and relevant `data/` resources.
- Keep tuning values data-driven.
- Avoid placing new gameplay logic in `scripts/main.gd`.
- Preserve compatibility wrappers used by the cheat console.

Behavior:
- For clear feature or bug requests, inspect relevant files and implement directly.
- Ask before changing the core loop, control model, reward economy, or progression structure.
- Validate with a headless Godot run when possible.

