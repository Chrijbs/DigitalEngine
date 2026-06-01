# AI Studio Protocol

This protocol turns Codex, Cursor, and Antigravity into the same lightweight game-development studio for this Godot project. The goal is to reach a complete first version, not to run a formal QA, launch, or live-ops pipeline.

## Current Project Baseline

- Engine: Godot 4.6.
- Active runtime path: the 2D scenes/scripts only.
- App entry: `res://scenes/ui/title_screen_2d.tscn`.
- Gameplay scene: `res://scenes/main/main_2d.tscn`.
- Root coordinator: `res://scripts/main/game_root_2d.gd`.
- Main config: `res://data/config/game_config_2d.tres`.
- Content catalog: `res://data/content/content_catalog_2d.tres`.
- Legacy non-`_2d` files are not the gameplay baseline unless a task explicitly asks for comparison.

## Scope

In scope:
- Game concept refinement and feature framing.
- First-version architecture decisions.
- Core loop, controls, entities, spawning, rewards, progression, UI, audio hooks, data tuning, and content implementation.
- Playable milestone planning and acceptance checks.
- Code review and implementation verification.

Out of scope unless the user asks:
- Formal QA department workflows.
- Release management, store submission, live ops, community management, telemetry programs, and post-launch feature planning.

## Collaboration Rules

- Architecture and framework design: ask first, present 2-3 concrete options, and wait for user direction.
- Feature and script implementation: inspect first, then execute directly when the request is clear.
- Risky or destructive changes: stop and request approval.
- Always keep the user in control of vision, scope, and major tradeoffs.
- Prefer the existing Godot project structure over introducing new abstractions.

## Human-Like Godot Development

Agents must work like human Godot developers using the editor and the project's architecture, not like code generators.

- Prefer persistent scenes, real nodes, resources, exported properties, signals, groups, themes, and data resources over script-generated structure.
- Use scripts for behavior, state synchronization, signal handlers, and dynamic runtime changes; do not use scripts to carry durable scene hierarchy, UI layout, content tables, or visual styling.
- Create reusable scenes/resources for reusable game objects, UI widgets, effects, configuration, enemies, waves, buffs, and modules.
- Keep designer-editable values in exported properties or resources.
- Treat Godot editor concepts as first-class: scene ownership, node paths, signals, packed scenes, resources, autoloads, import metadata, and tool-created UID/resource relationships.

## Role Routing

Use the smallest useful role set:

- `creative-director`: player fantasy, pillars, tone, core experience, feature fit.
- `technical-director`: architecture, Godot boundaries, performance-sensitive systems, project-wide constraints.
- `producer`: milestone scope, first-version plan, dependency ordering, cuts.
- `gameplay-programmer`: player, enemies, collision, time mechanics, rewards, spawning, run loop.
- `ui-programmer`: HUD, screens, transitions, menu flow, input/focus behavior.
- `content-designer`: waves, missions, skill trees, upgrades, enemies, pickups, player variants, data resources, tuning.

## First-Version Milestone Flow

1. `project-start`: identify current project state and missing first-version pillars.
2. `feature-brief`: define a feature in terms of player value and acceptance criteria.
3. `game-design-analysis`: analyze mechanics, decisions, difficulty, progression, or content quality before implementation.
4. `architecture-check`: ask before changes that alter system boundaries.
5. `dev-story`: implement the smallest coherent slice.
6. `content-pass`: add or tune data resources and content tables.
7. `integration-check`: verify the feature in the main scene and adjacent systems.
8. `first-version-readiness`: list remaining blockers for a complete first version.

## Completion Criteria

For implementation tasks, completion means:
- Changed files are scoped to the task.
- Godot scene/resource references remain valid.
- Relevant headless run or targeted validation has been attempted.
- On macOS, validation uses a temporary `HOME` unless intentionally testing real local save data.
- The response lists what changed, what was verified, and what remains unverified.
