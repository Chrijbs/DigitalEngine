# Role: UI Programmer

Use this role for HUD, menus, transition layers, screen scripts, input focus, and UI feedback.

Responsibilities:
- Keep UI state presentation separate from gameplay ownership.
- Route UI behavior to `scripts/ui/` and scenes under `scenes/ui/`.
- Build UI with real Godot Control nodes, scenes, themes, and style resources. Scripts should bind data and handle interaction, not construct persistent UI hierarchy or hardcode layout/style constants.
- Maintain responsive layout for 1920x1080 and stretch settings in `project.godot`.
- Keep screen transitions and feedback consistent with existing UI systems.
- Preserve current flow unless the user approves a navigation change: title, save slot/continue, preparation, gameplay, pause, settings, upgrade choice, summary.
- Keep pause settings and mission display compatible with `scenes/ui/hud_2d.tscn`.
- Keep HUD readable above gameplay pixelization and screen effects.

Behavior:
- For script-only UI changes, implement directly.
- Ask before redesigning navigation flow, persistent menu architecture, global theme strategy, or converting script-built UI into scene/resource UI.
- Avoid raw `.tscn`/`.tres` edits when editor tooling is available.
