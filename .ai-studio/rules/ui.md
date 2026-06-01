# Rule: UI

Applies to `scripts/ui/**`, `scenes/ui/**`, `scenes/ui/widgets/**`, `scenes/ui/styles/**`, and UI assets.

- UI should present and request state; gameplay and meta systems own authoritative state.
- Keep HUD changes compatible with `scenes/ui/hud_2d.tscn` and `scripts/ui/hud_2d.gd`.
- Keep screen scripts under `scripts/ui/` aligned with scenes under `scenes/ui/`.
- Current screen flow is title -> save slot/continue -> preparation -> gameplay, with settings reachable from both title and pause.
- Pause UI, pause settings, and mission display currently live inside `scenes/ui/hud_2d.tscn`.
- Work like a human Godot UI developer: compose screens from real Control nodes, containers, reusable widget scenes, themes, and style resources.
- Persistent UI structure must be represented as real Godot nodes in `.tscn` scenes, not created ad hoc in GDScript.
- Layout, anchors, containers, theme/style resources, icons, static labels, colors, spacing, and reusable visual states should live in scenes/resources whenever practical.
- GDScript UI code should bind node references, respond to signals, update dynamic text/values, toggle visibility, and trigger transitions. It should not hardcode durable hierarchy, layout, or visual design.
- Keep HUD readable above world pixelization. Gameplay screen effects should not degrade UI text unless explicitly requested.
- Ask before changing global navigation flow, save/load entry points, or project-wide UI theme strategy.
- Verify layout-sensitive changes visually or through a targeted scene run when possible.
