# Rule: Gameplay

Applies to `scripts/gameplay/**`, `scripts/entities/**`, `scripts/components/**`, `scripts/player.gd`, `scripts/main.gd`, and gameplay data in `data/**`.

- Do not add new gameplay logic directly to `scripts/main.gd`.
- Use `scripts/gameplay/` managers for run systems and cross-entity gameplay rules.
- Use `scripts/entities/` for concrete entity behavior.
- Use `scripts/components/` for reusable collision, health, graze, magnet, or collectible behavior.
- Use real scenes/resources for reusable gameplay objects and configurations; do not create durable gameplay object structure ad hoc in scripts.
- Keep tuning values data-driven through `data/config`, `data/enemies`, `data/waves`, `data/run_buffs`, `data/modules`, and `data/player_variants`.
- Ask before changing the core loop, player control model, reward economy, difficulty curve, or progression pacing.
