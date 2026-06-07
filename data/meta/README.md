# Meta Data Layout

`data/meta/` contains long-term progression data and the current playable base-hub data.

- `meta_hub_default.tres`: account-level meta progression config, including pilot XP, mastery, facility upgrades, and meta goals.
- `facilities/`: upgradeable facility definitions used by meta progression and the preparation UI. These are not map interaction nodes.
- `goals/`: stage and challenge goals used for long-term unlock conditions.
- `unlock_conditions/`: reusable purchase/unlock requirements for ships, skill trees, upgrades, and slots.
- `base_hub/`: the playable base map data. The root config is `base_hub/config/base_hub_default.tres`; focused subresources split map, player, camera, navigation, status UI, terminal layout, feedback, visual pack, stations, and shared map resources.

Keep `facilities/` and `base_hub/stations/` separate: the former describes upgrade/economy rules, the latter describes physical interaction points in the base scene.
