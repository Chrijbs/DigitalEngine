# Data Scripts

`scripts/data/` defines Resource schemas. These files should describe editable data shape, not runtime behavior.

Common groups:

- Runtime config: `game_config_2d.gd` plus focused sub-config resources such as reward, spawn, time mode, pickups, telemetry, tutorial, and background.
- Content schemas: entities, pickups, waves, upgrades, missions, player variants, visuals, skill trees, and audio catalogs.
- Meta progression schemas: `meta_hub_config_2d.gd`, `meta_facility_data_2d.gd`, `meta_goal_data_2d.gd`, `meta_unlock_condition_2d.gd`, and permanent upgrades.
- Playable base schemas: `base_hub_config_2d.gd` and `base_hub_station_data_2d.gd`.

Keep values that designers tune in `.tres` files under `data/`; keep only schema defaults and helper methods here.
