# Rule: UI

Applies to `scripts/ui/**`, `scripts/hud.gd`, `scenes/ui/**`, and UI assets.

- UI should present and request state; gameplay and meta systems own authoritative state.
- Keep HUD changes compatible with `scenes/ui/hud.tscn` and `scripts/hud.gd`.
- Keep screen scripts under `scripts/ui/` aligned with scenes under `scenes/ui/`.
- Work like a human Godot UI developer: compose screens from real Control nodes, containers, reusable widget scenes, themes, and style resources.
- Persistent UI structure must be represented as real Godot nodes in `.tscn` scenes, not created ad hoc in GDScript.
- Layout, anchors, containers, theme/style resources, icons, static labels, colors, spacing, and reusable visual states should live in scenes/resources whenever practical.
- GDScript UI code should bind node references, respond to signals, update dynamic text/values, toggle visibility, and trigger transitions. It should not hardcode durable hierarchy, layout, or visual design.
- Ask before changing global navigation flow, save/load entry points, or project-wide UI theme strategy.
- Verify layout-sensitive changes visually or through a targeted scene run when possible.
