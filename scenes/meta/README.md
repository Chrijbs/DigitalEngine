# Meta Scenes

`scenes/meta/` contains playable out-of-run spaces.

- `base_hub_2d.tscn`: current side-view playable base. It uses a real `TileMapLayer`, real interaction `Area2D` nodes, and external data resources under `data/meta/base_hub/`.

Keep menu screens in `scenes/ui/`. The base hub can open UI scenes, but durable map layout and physical interaction nodes should stay in `scenes/meta/`.
