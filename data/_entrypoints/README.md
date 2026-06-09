# Project Entrypoints

Open `project_entrypoints_2d.tres` in Godot when you need to find the main editable resources quickly.

This folder is a navigation layer only. It should reference the real scene and data entrypoints, but it should not own balance values, content tables, UI copy, art, or gameplay data.

Use it as a first stop:

- Runtime wiring and tuning: `game_config_2d.tres` and the run tuning group.
- Content lists: `content_catalog_2d.tres`.
- Route pacing: `default_route_map.tres`, route segments, loot tables, pickup tables, and route backgrounds.
- Missions: `mission_default.tres`.
- Meta progression and base hub: `meta_hub_default.tres`, `base_hub/config/base_hub_default.tres`, base hub subconfigs, stations, facilities, goals, and unlock conditions.
- UI flow and copy: scene entrypoints plus UI text resources.
- Visual and audio hooks: feedback visual config, world backgrounds, audio catalog, active asset manifest, theme, style resources, and the Theme Swap Entrypoints group.
- Hub editing: base hub scene, hub terminal scenes, tile resources, station resources, and facility resources.
- Hub theme-swap: start from `data/meta/base_hub/visual/hub_visual_pack_default.tres` for token visuals and `data/meta/base_hub/config/map_default.tres` for the TileSet, then adjust station resources and slot markers in `scenes/meta/base_hub_2d.tscn`.
- Hub stations are map interaction points under `data/meta/base_hub/stations/`; meta facilities are upgrade/economy definitions under `data/meta/facilities/`. They can share names, but they must not own each other's data.
- Inactive/future content: currently parked boss stage configs.

Theme-swap checklist:

- Start from `active_asset_manifest_2d.tres` to see current runtime asset roots.
- Then use the Theme Swap Entrypoints group in `project_entrypoints_2d.tres` as the one-screen replacement checklist.
- Replace player visuals through `data/player/visuals/` and `assets/spritesheets/player/base/`.
- Replace enemies and pickups through `data/enemies/` and `data/pickups/`; set each resource's texture/visual shape deliberately.
- Replace Hub facility sprites through `data/meta/base_hub/stations/`; upgradeable stations expose level icon slots for Lv0-Lv3.
- Replace route backgrounds through `data/backgrounds/route_segments/` and `world_background_default.tres`.
- Replace VFX colors/timing through `feedback_visual_default.tres`; replace reusable particle scenes under `scenes/effects/`.
- Replace UI copy through `data/ui/`; replace UI styles through `operator_theme.tres` and `scenes/ui/styles/`.
- Replace audio through `audio_catalog_2d.tres`.
- Run `tools/validate_theme_swap_entrypoints.gd` after changes to catch missing art, material, shader, station-level, and audio slots.
