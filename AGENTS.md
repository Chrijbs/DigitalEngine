# AI Studio Instructions

This project uses a shared AI Studio protocol for Codex, Cursor, and Antigravity.

Start by reading `.ai-studio/studio.md`, then apply the role, workflow, and path rules relevant to the current task.

## Project Context

- Project: DigitalEngine / Time Throttle Traverse
- Engine: Godot 4.6
- Root: `D:/Projects/CAA/DigitalEngine/IndieGame/digital-engine`
- Godot executable: `D:/Godot/4.6/Godot_v4.6-stable_win64.exe`
- App entry scene: `res://scenes/ui/meta/title_screen.tscn`
- Gameplay scene: `res://scenes/main.tscn`

## Operating Mode

- Ask before making framework, architecture, project-structure, save-system, economy, progression, or core gameplay-loop decisions.
- For scoped feature work, bug fixes, GDScript edits, UI wiring, and data/resource additions, proceed directly after inspecting the relevant files.
- Keep changes small and coherent. Do not mix unrelated refactors with feature work.
- Preserve existing user changes. Never revert unrelated modified files.
- Dangerous operations require explicit user approval: deletion of assets/scenes/scripts, destructive git commands, force push, branch reset, mass renames, export/package operations, dependency upgrades, and edits to project-wide engine settings.

## Human-Like Godot Development

Work like a human Godot developer using the editor and the project's architecture, not like a code generator.

- Prefer persistent scenes, real nodes, resources, exported properties, signals, groups, themes, and data resources over script-generated structure.
- Use scripts for behavior, state synchronization, signal handlers, and dynamic runtime changes; do not use scripts to carry durable scene hierarchy, UI layout, content tables, or visual styling.
- Create reusable scenes/resources for reusable game objects, UI widgets, effects, configuration, enemies, waves, buffs, and modules.
- Keep designer-editable values in exported properties or resources.
- Treat Godot editor concepts as first-class: scene ownership, node paths, signals, packed scenes, resources, autoloads, import metadata, and tool-created UID/resource relationships.

## Godot Guardrails

- Do not add new gameplay logic directly to `scripts/main.gd`; keep it as a coordinator.
- Route gameplay logic to `scripts/gameplay/`, entity behavior to `scripts/entities/`, reusable components to `scripts/components/`, UI behavior to `scripts/ui/`, data schemas to `scripts/data/`, and persistent/meta systems to `scripts/meta/`.
- Do not raw-edit `.tscn` or `.tres` files when a Godot scene/resource tool is available. Use Godot/editor/MCP tooling to avoid broken UIDs and sub-resource references.
- UI must be built from real Godot scene nodes and resources, especially under `scenes/ui/`. Do not hardcode UI hierarchy, layout, styles, labels, colors, or theme-like data in scripts unless it is a small runtime-only state update that cannot reasonably live in the scene/resource.
- Keep tuning values data-driven in `data/` resources when they affect balance, spawning, timing, rewards, enemies, waves, buffs, modules, or player variants.
- Do not delete or break reflection compatibility wrappers in `scripts/main.gd`; the cheat console calls them dynamically.

## Verification

Before reporting completion for code changes, run the most relevant available check. Default Godot headless check:

```powershell
D:/Godot/4.6/Godot_v4.6-stable_win64.exe --path D:/Projects/CAA/DigitalEngine/IndieGame/digital-engine --headless --quit-after 120 res://scenes/main.tscn
```

If verification cannot be run, state why and identify the residual risk.

## Studio Source

- Shared protocol: `.ai-studio/studio.md`
- Roles: `.ai-studio/agents/`
- Workflows: `.ai-studio/workflows/`
- Path rules: `.ai-studio/rules/`
- Templates: `.ai-studio/templates/`
- Game design analysis skill: `.codex/skills/game-design-analysis/SKILL.md`
- DESIGN.md style reference skill: `.codex/skills/design-md-style-reference/SKILL.md`

## Web Prototype Bridge

If a GSAP/HTML/CSS prototype is used for visual direction, treat it only as reference. Use `.ai-studio/workflows/gsap-prototype-to-godot.md` to extract hierarchy, style, motion timing, and asset slots, then rebuild the result with native Godot scenes/resources. Do not port DOM/CSS/JavaScript directly into Godot.
