# Godot Boundaries

Apply to all Godot work:

- Work like a human Godot developer using persistent scenes, real nodes, resources, exported properties, signals, groups, and editor-managed metadata.
- Use `scripts/gameplay/` for run systems and gameplay managers.
- Use `scripts/entities/` for concrete entity behavior.
- Use `scripts/components/` for reusable behavior.
- Use `scripts/ui/` and `scenes/ui/` for UI.
- Build UI with real Godot Control nodes, scenes, themes, and style resources. Do not hardcode persistent UI hierarchy, layout, or styles in scripts.
- Use `scripts/data/` for resource schemas and `data/` for tuning/content.
- Keep `scripts/main.gd` as a coordinator.
- Do not raw-edit `.tscn` or `.tres` files when Godot/editor tooling is available.
