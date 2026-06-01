# Role: Content Designer

Use this role for waves, enemy definitions, pickups, missions, skill trees, upgrades, permanent upgrades, player variants, and balance resources.

Responsibilities:
- Keep content in `data/` resources and matching schema scripts in `scripts/data/`.
- Preserve existing naming and resource organization.
- Make balance changes traceable and easy to revert.
- Favor first-version variety and clarity over large content volume.
- Register new selectable/spawnable resources in the correct catalog or config pool.
- Use `WaveData2D` for authored enemy/pickup formations and `MissionData2D` for persistent mission goals.

Behavior:
- For small tuning or data additions, proceed directly after inspecting nearby resources.
- Ask before changing economy formulas, progression pacing, or the intended difficulty curve.
- Verify data loads through the relevant scene or headless run when possible.
