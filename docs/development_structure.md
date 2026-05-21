# Development Structure

This prototype is intentionally split into small, designer-readable areas.

## `scripts/main.gd`

Owns the active run loop:

- player movement and time throttle state
- enemy and reward entity updates
- collision and graze resolution
- score, timer, combo, death wall, and UI state
- applying the selected meta loadout and temporary evolution effects to runtime variables

Keep frame-by-frame gameplay code here only when it needs direct access to the current run state.

## `scripts/equipment_library.gd`

Owns the temporary in-run evolution catalog.

Add new run upgrades in `EquipmentLibrary.all_items()` as dictionaries with:

- `id`: stable machine-readable key
- `name`: display name
- `desc`: short player-facing description

Then add the corresponding effect in `main.gd::_apply_equipment_choice()`.

Selected equipment is removed from `available_equipment`, so it cannot appear again during the same run.

## Meta Progression

Permanent progression is data-driven and intentionally separate from temporary in-run evolutions.

- `scripts/meta/progression_state.gd` is the `Progression` autoload. It owns currency, best score, owned player variants, unlocked modules, unlocked skill nodes, and the selected loadout.
- `scripts/meta/run_modifiers.gd` converts the selected variant, equipped module, and unlocked skill nodes into one-run stat modifiers.
- `scripts/data/player_variant_data.gd`, `scripts/data/meta_module_data.gd`, and `scripts/data/skill_node_data.gd` define editable Godot Resource types.
- `data/player_variants/`, `data/modules/`, and `data/skill_nodes/` contain the actual `.tres` content. Add new content there first.
- `scenes/ui/meta/preparation_screen.tscn` and `scenes/ui/meta/run_summary_screen.tscn` are standalone editable UI scenes. Their scripts only populate data and emit signals.

Current scope:

- Player variants change run stats such as lives, movement, hitbox, energy, and tint.
- One module can be equipped before a run.
- Skill tree nodes are permanent small upgrades and are not added to the in-run three-choice pool.
- End-of-run score grants `time_shards = floor(score / 1200)`.

## Current Core Loop

The time throttle is now split into required roles:

- Fast mode is for score, escaping the death wall, and triggering unstable enemy chain reactions.
- Slow mode is for absorbing time shards and charging Time Burst through graze.
- Normal mode is the recovery state between those two pressures.

This is deliberate: slowing time must be a required survival/charging action, not only an optional safety button.

## Time Economy

Long runs are possible by design, but only with clean play:

- Time drains every second as the base pressure.
- Periodic time shards spawn as backup recovery opportunities.
- Every formation now embeds at least one readable time-shard route, so recovery is tied to pattern reading instead of pure random spawns.
- Time shards can only be collected in slow mode.
- Slow-mode graze gives Time Burst energy and score, but does not directly refund time.
- Fast-mode combo gives a small time refund so strong players can offset baseline drain.
- Cleanly passing hazard columns gives a tiny time refund, which creates an expert sustain window without removing collision pressure.
- Collision, death-wall contact, and fast overdrive still punish mistakes.

## Skill Difficulty Escalation

Choosing an evolution is also a threat escalation point:

- Each selected skill increases `skill_difficulty_level`.
- Enemy scroll speed is multiplied by `skill_enemy_speed_increase_per_pick` per level, capped by `skill_enemy_speed_max_multiplier`.
- Death-wall advance speed is multiplied by `skill_death_wall_speed_increase_per_pick` per level, capped by `skill_death_wall_speed_max_multiplier`.
- Global timer drain is multiplied by `skill_timer_rate_increase_per_pick` per level, capped by `skill_timer_rate_max_multiplier`.
- Formation spawn gaps are reduced by `skill_formation_gap_reduction_per_pick` per level, clamped by `formation_min_cooldown`.
- Time shard recovery is reduced by `time_shard_bonus_reduction_per_skill` per level, clamped by `time_shard_min_bonus_seconds`.
- Fast-mode wall retreat is not multiplied by this pressure value, so the upgrade does not accidentally make escaping easier.

This keeps upgrades meaningful while preventing high-skill players from stabilizing the run forever.

## Formation Readability

Enemy arrays are deliberately authored in visible columns:

- Same-delay entries spawn on the same X offset.
- Formation lane jitter and column jitter default to `0.0`.
- Enemy subtype sizes are fixed per subtype, not randomized per spawn.
- Recovery shards and score chips can be placed directly inside formation data with `kind = "time_shard"` or `kind = "high_score_chip"`.

This keeps the screen from becoming a random obstacle soup while still allowing designers to build harder patterns.
