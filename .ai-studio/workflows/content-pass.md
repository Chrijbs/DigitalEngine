# Workflow: Content Pass

Use for waves, enemy data, pickups, missions, skill trees, upgrades, permanent upgrades, player variants, and balance resources.

1. Inspect matching schema scripts in `scripts/data/`.
2. Inspect nearby resources in `data/` to preserve naming and field conventions.
3. Check whether the resource must be registered in `data/content/content_catalog_2d.tres` or a config pool such as `mission_default.tres`.
4. Add or tune the smallest set of resources needed for the requested outcome.
5. Keep values readable and reversible.
6. Verify loading through the relevant scene or headless run when possible.
