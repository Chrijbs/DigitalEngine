# Development Structure

This prototype is intentionally split into small, designer-readable areas.

## `scripts/main.gd`

Owns the active run loop:

- player movement and time throttle state
- enemy and reward entity updates
- collision and graze resolution
- score, timer, combo, death wall, and UI state
- applying equipment effects to runtime variables

Keep frame-by-frame gameplay code here only when it needs direct access to the current run state.

## `scripts/equipment_library.gd`

Owns the equipment catalog.

Add new run upgrades in `EquipmentLibrary.all_items()` as dictionaries with:

- `id`: stable machine-readable key
- `name`: display name
- `desc`: short player-facing description

Then add the corresponding effect in `main.gd::_apply_equipment_choice()`.

Selected equipment is removed from `available_equipment`, so it cannot appear again during the same run.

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
- Slow-mode graze gives Time Burst energy and a small time refund.
- Fast-mode combo gives a small time refund so strong players can offset baseline drain.
- Cleanly passing hazard columns gives a tiny time refund, which creates an expert sustain window without removing collision pressure.
- Collision, death-wall contact, and fast overdrive still punish mistakes.

## Formation Readability

Enemy arrays are deliberately authored in visible columns:

- Same-delay entries spawn on the same X offset.
- Formation lane jitter and column jitter default to `0.0`.
- Enemy subtype sizes are fixed per subtype, not randomized per spawn.
- Recovery shards and score chips can be placed directly inside formation data with `kind = "time_shard"` or `kind = "high_score_chip"`.

This keeps the screen from becoming a random obstacle soup while still allowing designers to build harder patterns.
