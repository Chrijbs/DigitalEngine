# Rule: Dangerous Operations

The following require explicit user approval before execution:

- Deleting or mass-renaming scripts, scenes, resources, imported assets, or folders.
- Running destructive git commands such as reset, clean, checkout restore, force push, or branch deletion.
- Editing `project.godot` autoloads, main scene, rendering, physics, plugins, input map, or export settings.
- Running export/package/build distribution commands.
- Upgrading Godot version, plugins, dependencies, or import settings project-wide.
- Bulk mechanical rewrites across unrelated systems.
- Any action that may discard existing user changes.

