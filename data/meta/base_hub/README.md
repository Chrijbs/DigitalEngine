# Base Hub Data

This folder owns the playable base scene's data and replaceable art hooks.

- `base_hub_default.tres`: main `BaseHubConfig2D` resource. Change map TileSet, side-view player movement, player fallback sprite, movement bounds, camera, scene paths, and prompt text here.
- `hub_visual_pack_default.tres`: replaceable Hub visual pack. Swap this resource from `base_hub_default.tres` to replace Hub tiles, feedback colors, collector timing, core colors, and hangar motion timing without changing gameplay logic.
- `base_hub_tileset.tres`: TileSet used by `scenes/meta/base_hub_2d.tscn`.
- `base_hub_tiles_texture.tres`: texture resource used by the TileSet. The source placeholder PNG is `assets/meta/base_hub/base_hub_tiles.png`.
- `base_hub_icons_texture.tres`: atlas texture resource for facility icons. The source placeholder PNG is `assets/meta/base_hub/base_hub_icons.png`.
- `icons/`: per-facility `AtlasTexture` resources.
- `stations/`: `BaseHubStationData2D` resources for map interaction points only: label, prompt, icon, accent color, focus values, and action. Do not put upgrade rules, prices, or facility effects here.
- Placeholder hub art lives under `assets/meta/base_hub/placeholders/`. Runtime scenes and station resources should not reference `assets/meta/base_hub/temporary/`; that folder is only for raw experiments before classification.
- Facility upgrades with similar names live in `data/meta/facilities/`. For example, station `hangar.tres` describes the map interaction point, while facility `hangar.tres` describes the upgradeable meta system.

Human editing path: replace the source PNG, update the TileSet or AtlasTexture resources in Godot, then adjust the scene's TileMap cells, station resources, slot markers, camera focus values, or `HubVisualPack2D` as needed. Do not put permanent upgrade rules here; those live in `data/meta/facilities/`.

Hub interaction split:

- World nodes show status and payoff: collector cargo feedback, mission reward feedback, core progress, hangar lift position, and station readiness.
- Local UI panels show decisions only: buy/select/upgrade/equip details. They are intentionally not full-screen; each station controls panel size and offset through its station resource.
