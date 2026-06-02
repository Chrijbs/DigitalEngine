# Base Hub Data

This folder owns the playable base scene's data and replaceable art hooks.

- `base_hub_default.tres`: main `BaseHubConfig2D` resource. Change map TileSet, side-view player movement, player fallback sprite, movement bounds, camera, scene paths, and prompt text here.
- `base_hub_tileset.tres`: TileSet used by `scenes/meta/base_hub_2d.tscn`.
- `base_hub_tiles_texture.tres`: texture resource used by the TileSet. The source placeholder PNG is `assets/meta/base_hub/base_hub_tiles.png`.
- `base_hub_icons_texture.tres`: atlas texture resource for facility icons. The source placeholder PNG is `assets/meta/base_hub/base_hub_icons.png`.
- `icons/`: per-facility `AtlasTexture` resources.
- `stations/`: `BaseHubStationData2D` resources for map interaction points: label, prompt, icon, accent color, and action.

Human editing path: replace the source PNG, update the TileSet or AtlasTexture resources in Godot, then adjust the scene's TileMap cells or station resources as needed. Do not put permanent upgrade rules here; those live in `data/meta/facilities/`.
