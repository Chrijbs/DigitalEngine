# Assets Layout

Existing folders are preserved because scenes and resources may already reference them.

- `kenney/`: current placeholder/source pack assets already used by gameplay data.
- `background/`: background packs and imported background layers.
- `ui/`: HUD and interface assets already referenced by UI scenes.
- `spritesheets/_atlases/`: original sprite sheet PNG atlases. Keep each raw sheet here once, then reference it from role-specific AtlasTexture resources.
- `spritesheets/`: role-specific AtlasTexture/SpriteFrames resources grouped by gameplay role.

Use `spritesheets/_incoming/` for unsorted drops. Move files into the matching subfolder before wiring them to data resources.
