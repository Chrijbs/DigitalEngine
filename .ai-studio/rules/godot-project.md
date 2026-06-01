# Rule: Godot Project

Applies to all Godot work in this repository.

- Work like a human Godot developer using persistent scenes, real nodes, resources, exported properties, signals, groups, and editor-managed metadata.
- Do not use scripts as a substitute for scene hierarchy, reusable scenes, content resources, or durable visual configuration.
- Treat `project.godot` as project-wide configuration. Ask before changing autoloads, display, input, rendering, physics, plugins, or main scene settings.
- Prefer Godot editor or MCP tools for scene/resource edits.
- Do not raw-edit `.tscn` or `.tres` files when Godot editor or MCP tool support is available. If text patches are unavoidable, keep them minimal and run a headless scene load check.
- Keep generated `.uid` and `.import` files consistent with the assets/resources they belong to.
- Current main scene is `res://scenes/ui/title_screen_2d.tscn`; current gameplay scene is `res://scenes/main/main_2d.tscn`.
- Run the headless gameplay-scene check after code changes when possible.
- On macOS, use a temporary `HOME` for headless validation unless intentionally testing real local save data, because Godot `user://` writes can mutate local progression/settings files.
