# Meta Scripts

`scripts/meta/` owns save slots, settings, loadout resolution, account progression, debug telemetry repositories, and playable base-hub behavior.

- `progression_repository_2d.gd`: persistent save/progression owner. Keep economy, ownership, unlocks, mastery, mission persistence, and save migration here.
- `save_slot_manager_2d.gd`: active slot selection and slot summaries.
- `loadout_resolver_2d.gd`: converts selected ship/skill/permanent meta state into runtime loadout data.
- `base_hub_side_2d.gd`, `base_hub_side_player_2d.gd`, `base_hub_interactable_2d.gd`: side-view playable base scene behavior only.
- `preparation_entry_router_2d.gd`: one-shot route from base facilities into specific preparation/shop panels.
- `settings_repository_2d.gd`: persistent settings load/save/apply.
- `run_telemetry_debug_repository_2d.gd`: developer telemetry storage for real runs.

Do not put per-frame in-run gameplay systems here; those belong in `scripts/systems/`. Do not put UI layout logic here; UI scripts belong in `scripts/ui/`.
