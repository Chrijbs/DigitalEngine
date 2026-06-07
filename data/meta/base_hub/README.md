# Base Hub Data

This folder owns the playable base scene's editable data and replaceable art hooks.

## Folder Layout

- `config/base_hub_default.tres`: composition entrypoint for the playable base. It references the focused config resources below and should not own detailed tuning directly.
- `config/map_default.tres`: map TileSet, map size, tile size, background color, and movement bounds.
- `config/player_default.tres`: hub player start position, movement values, fallback sprite, and sprite scale.
- `config/camera_default.tres`: normal camera follow, zoom, focus transition, and camera limits.
- `config/navigation_default.tres`: scene paths used by hub exits.
- `config/status_ui_default.tres`: hub HUD/status text, command-strip text, collector/core labels, and onboarding prompts.
- `config/terminal_layout_default.tres`: local terminal panel layout, split-screen margins, slide timing, and overlay style.
- `feedback/hub_feedback_default.tres`: collector, mission reward, ground token, and hangar feedback timing/physics values.
- `visual/hub_visual_pack_default.tres`: replaceable visual resources only: token textures, token colors, sprite scales, core colors, and hangar colors.
- `map/`: TileSet and texture resources used by `scenes/meta/base_hub_2d.tscn`.
- `stations/`: `BaseHubStationData2D` resources for physical map interaction points only.
- `shared/`: shared reusable resources such as station collision shapes.

## Boundaries

- Map interaction points live in `stations/`: label, prompt, icon texture, accent color, focus camera values, and action.
- Upgrade/economy definitions live in `data/meta/facilities/`. A station and a facility can share a name, but they must not own each other's data.
- Visual replacement starts from `visual/hub_visual_pack_default.tres` for tokens/colors and from `config/map_default.tres` for the TileSet.
- Feedback feel starts from `feedback/hub_feedback_default.tres`, not from the visual pack.
- UI copy for the hub status/command strip lives in `config/status_ui_default.tres`. Terminal screen copy lives in `data/ui/hub_terminal_ui_text_default.tres`.

Human editing path: open `data/_entrypoints/project_entrypoints_2d.tres`, then jump to the specific base-hub subresource you want. Avoid putting new unrelated values back into `base_hub_default.tres`; add a focused Resource when a new concern appears.
