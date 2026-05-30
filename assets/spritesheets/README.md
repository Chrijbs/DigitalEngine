# Sprite Sheet Import Folders

Recommended naming:

`<role>_<subject>_<state>_<frame-size>.png`

Examples:

- `player_standard_flight_64x64.png`
- `enemy_missile_lock_64x32.png`
- `vfx_rewind_trail_128x128.png`

Folder intent:

- `player/`: player ship/body, variants, thrusters, player-only effects.
- `enemies/`: enemy sprite sheets by enemy family.
- `projectiles/`: bullets, missiles, lasers, beams.
- `pickups/`: coins, time shards, boost gates, collectible effects.
- `vfx/`: shared combat/time/collection visual effects.
- `backgrounds/`: sprite-sheet style animated background elements.
- `ui/`: sprite sheets intended for interface animation.
- `_incoming/`: temporary drop zone before classification.
Raw sprite sheet PNG files live under `_atlases/`.

Role folders such as `player/`, `enemies/`, `projectiles/`, and `vfx/` should contain Godot resources that point into those atlases, such as `AtlasTexture` or `SpriteFrames`.

Use `_incoming/` only for unsorted drops that have not been assigned to an atlas folder yet.
