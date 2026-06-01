# AI Studio Instructions

This project uses a shared AI Studio protocol for Codex, Cursor, and Antigravity.

Start by reading `.ai-studio/studio.md`, then apply the role, workflow, and path rules relevant to the current task.

## Project Context

- Project: DigitalEngine / Time Throttle Traverse
- Engine: Godot 4.6
- Current Mac root: `/Users/chrisqiao/Desktop/DigitalEngine`
- Windows counterpart root: `D:/Projects/CAA/DigitalEngine/IndieGame/digital-engine`
- Mac Godot executable: `/Applications/Godot.app/Contents/MacOS/Godot`
- Windows Godot executable: `D:/Godot/4.6/Godot_v4.6-stable_win64.exe`
- App entry scene: `res://scenes/ui/title_screen_2d.tscn`
- Gameplay scene: `res://scenes/main/main_2d.tscn`
- Current runtime baseline: the 2D path only. Legacy non-`_2d` scenes/scripts are not the gameplay baseline.

## Operating Mode

- Ask before making framework, architecture, project-structure, save-system, economy, progression, or core gameplay-loop decisions.
- For scoped feature work, bug fixes, GDScript edits, UI wiring, and data/resource additions, proceed directly after inspecting the relevant files.
- Keep changes small and coherent. Do not mix unrelated refactors with feature work.
- Preserve existing user changes. Never revert unrelated modified files.
- Dangerous operations require explicit user approval: deletion of assets/scenes/scripts/resources, destructive git commands, force push, branch reset, mass renames, export/package operations, dependency upgrades, project-wide import changes, and edits to project-wide engine settings.

## Human-Like Godot Development

Work like a human Godot developer using the editor and the project's architecture, not like a code generator.

- Prefer persistent scenes, real nodes, resources, exported properties, signals, groups, themes, and data resources over script-generated structure.
- Use scripts for behavior, state synchronization, signal handlers, and dynamic runtime changes; do not use scripts to carry durable scene hierarchy, UI layout, content tables, or visual styling.
- Create reusable scenes/resources for reusable game objects, UI widgets, effects, configuration, enemies, waves, missions, upgrades, player variants, and meta progression.
- Keep designer-editable values in exported properties or resources.
- Treat Godot editor concepts as first-class: scene ownership, node paths, signals, packed scenes, resources, autoloads, import metadata, and tool-created UID/resource relationships.

## Godot Guardrails

- Do not add new gameplay logic directly to `scripts/main/game_root_2d.gd`; keep it as scene wiring and high-level navigation coordination.
- Put runtime systems in `scripts/systems/`.
- Put entity behavior in `scripts/entities/`.
- Put UI behavior in `scripts/ui/`.
- Put meta/save/loadout logic in `scripts/meta/`.
- Put data schemas in `scripts/data/`.
- Do not raw-edit `.tscn` or `.tres` files when Godot editor or MCP tooling is available. Use Godot/editor/MCP tooling to avoid broken UIDs and sub-resource references.
- If scene/resource text patches are unavoidable, keep them minimal and run a headless load check.
- UI must be built from real Godot scene nodes and resources, especially under `scenes/ui/`. Do not hardcode UI hierarchy, layout, styles, labels, colors, or theme-like data in scripts unless it is a small runtime-only state update that cannot reasonably live in the scene/resource.
- Keep tuning values data-driven in `data/` resources when they affect balance, spawning, timing, rewards, enemies, waves, missions, skills, meta progression, or player variants.
- Do not delete or break reflection compatibility wrappers in `scripts/main/game_root_2d.gd`, `scripts/systems/run_loop_2d.gd`, or `scripts/systems/cheat_api_2d.gd`; the cheat/debug tools call them dynamically.

## Current Architecture Snapshot

- Main config: `res://data/config/game_config_2d.tres`
- Content catalog: `res://data/content/content_catalog_2d.tres`
- Title and meta flow: title screen, save slot screen, preparation screen, settings screen.
- In-run UI: `res://scenes/ui/hud_2d.tscn`, including HUD, pause menu, pause settings, and pause mission display.
- Summary UI: `res://scenes/ui/run_summary_2d.tscn`
- Tutorial overlay: `res://scenes/ui/tutorial_overlay_2d.tscn`
- Upgrade choice UI: `res://scenes/ui/upgrade_choice_2d.tscn`
- Debug UI: `res://scenes/ui/cheat_panel_2d.tscn`
- Run missions: `data/missions/` plus `data/config/mission_default.tres`; missions persist until completed, then only the completed mission refreshes.
- Wave authoring: `data/waves/` with `WaveData2D` fields for base elements, early/late elements, coin formations, time shard formations, and boost gate formations.
- Local balance probe: `tools/run_balance_probe.gd`

## Verification

Before reporting completion for code changes, run the most relevant available check. On macOS, prefer a temporary `HOME` so Godot `user://` writes do not touch the real local save:

```bash
tmp_home=$(mktemp -d)
HOME="$tmp_home" /Applications/Godot.app/Contents/MacOS/Godot --path /Users/chrisqiao/Desktop/DigitalEngine --headless --quit-after 120 res://scenes/main/main_2d.tscn
rc=$?
rm -rf "$tmp_home"
exit $rc
```

For balance telemetry:

```bash
tmp_home=$(mktemp -d)
HOME="$tmp_home" /Applications/Godot.app/Contents/MacOS/Godot --path /Users/chrisqiao/Desktop/DigitalEngine --headless --script tools/run_balance_probe.gd
rc=$?
rm -rf "$tmp_home"
exit $rc
```

Windows equivalent for the main scene:

```powershell
D:/Godot/4.6/Godot_v4.6-stable_win64.exe --path D:/Projects/CAA/DigitalEngine/IndieGame/digital-engine --headless --quit-after 120 res://scenes/main/main_2d.tscn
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
