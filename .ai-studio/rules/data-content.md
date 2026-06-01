# Rule: Data And Content

Applies to `data/**` and `scripts/data/**`.

- Match each resource type to its schema script.
- Preserve existing resource naming style and folder ownership.
- `GameConfig2D` is a composition resource. Add new balance areas as focused sub-config resources instead of dumping unrelated values into one file.
- Register spawnable/selectable resources through `data/content/content_catalog_2d.tres` when they need to appear in game.
- Wave content lives in `data/waves/` using `WaveData2D`: base elements, early/late elements, and pickup formation arrays.
- Persistent mission content lives in `data/missions/` and `data/config/mission_default.tres`; missions refresh only after completion, not every run.
- Player variants live in `data/player/variants/`; player visual sheet mappings live in `data/player/visuals/`.
- In-run skill tree definitions live in `data/skill_trees/` and `data/upgrades/`; permanent meta upgrades live in `data/permanent_upgrades/`.
- Prefer small balance adjustments over broad retuning.
- Keep first-version content focused on variety, readability, and maintainability.
- Ask before changing formulas, progression pacing, economy structure, or difficulty curve.
