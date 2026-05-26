# Rule: Godot Project

Applies to all Godot work in this repository.

- Work like a human Godot developer using persistent scenes, real nodes, resources, exported properties, signals, groups, and editor-managed metadata.
- Do not use scripts as a substitute for scene hierarchy, reusable scenes, content resources, or durable visual configuration.
- Treat `project.godot` as project-wide configuration. Ask before changing autoloads, display, input, rendering, physics, plugins, or main scene settings.
- Prefer Godot editor or MCP tools for scene/resource edits.
- Do not raw-edit `.tscn` or `.tres` files when tool support is available.
- Keep generated `.uid` and `.import` files consistent with the assets/resources they belong to.
- Run the headless main-scene check after code changes when possible.
