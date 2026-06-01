# Workflow: Asset Replaceability Check

Use this workflow to inspect whether gameplay entities, UI, VFX, audio hooks, and content resources are built in a way that lets a human artist replace assets later without rewriting gameplay or UI scripts.

## Prompt

You are auditing a Godot 4.6 game project for human-friendly asset replaceability and editor-native workflow quality.

Act like a senior Godot developer preparing the project so artists and designers can replace visuals, UI, audio, VFX, and tuning data through scenes/resources/editor properties rather than code edits.

Inspect the relevant files before judging. For each issue, cite the exact file and the concrete pattern that blocks replacement.

Check these areas:

1. Real Scenes And Nodes
- Reusable gameplay objects, pickups, enemies, bullets, VFX, UI widgets, and screens should exist as real `.tscn` scenes with stable node structure.
- Scripts should not create durable scene hierarchy ad hoc with `Node.new()`, `Label.new()`, `TextureRect.new()`, or similar runtime construction unless the nodes are genuinely temporary runtime effects.
- Entity and UI scripts should rely on stable node paths, unique node names, exported `NodePath`s, or assigned references instead of searching fragile structures.

2. UI Replaceability
- Persistent UI must be built from real Godot `Control` nodes, containers, widget scenes, themes, StyleBox resources, icons, and fonts.
- Scripts should not hardcode layout, anchors, margins, colors, fonts, icons, static labels, spacing, or theme-like values.
- GDScript should bind nodes, connect signals, update dynamic values, toggle visibility, and trigger transitions.
- Screen-level UI should compose reusable widgets rather than duplicate similar node structures.

3. Resource-Driven Content
- Enemy stats, wave definitions, player variants, buffs, modules, reward values, timing values, spawn values, and difficulty tuning should live in `.tres` resources under `data/`.
- Scripts should not contain durable content tables, magic balance numbers, direct asset paths, or hardcoded per-enemy/per-wave behavior that belongs in resources.
- Resource scripts under `scripts/data/` should expose clear exported properties that designers can edit.

4. Asset Slots
- Replaceable visual/audio/VFX dependencies should be explicit slots on scenes or resources, such as `texture`, `icon`, `theme`, `style_box`, `hit_sfx`, `death_sfx`, `spawn_fx_scene`, `death_fx_scene`, or `material`.
- Gameplay code should load from those slots rather than hardcoded `preload()` or `load()` paths for final assets.
- Temporary placeholders are acceptable only when clearly isolated and easy to replace through exported properties/resources.

5. Visual/Logic Separation
- Entity scenes should separate logic and visuals. A common structure is:
  - Root gameplay node
  - Collision/Hurtbox/Hitbox nodes
  - `VisualRoot`
  - Sprite/Animation/VFX children under `VisualRoot`
- Scripts should not depend on the exact internal art-node structure unless that structure is part of the stable contract.
- Artists should be able to replace sprites, animations, particles, materials, and audio without changing collision, scoring, movement, or progression code.

6. Theme And Style Pipeline
- UI colors, fonts, panels, button states, and reusable visual styling should live in Theme/StyleBox/font/icon resources whenever practical.
- Repeated UI style values in scripts or duplicated across scenes should be flagged.
- Style resources should be named and located so artists can find and replace them.

7. Import And File Organization
- Assets should live in predictable folders such as `assets/art`, `assets/ui`, `assets/audio`, and `assets/vfx`, or the closest existing project equivalent.
- Scene files should live under `scenes/entities`, `scenes/ui`, `scenes/effects`, or the closest existing project equivalent.
- Data resources should live under `data/` by content type.
- Flag asset files placed in confusing locations or direct references that would make replacement brittle.

8. Godot Editor Workflow
- Prefer exported properties, resources, scenes, signals, groups, PackedScenes, Theme resources, and editor-visible configuration.
- Do not recommend raw text editing of `.tscn` or `.tres` files.
- If a scene/resource change is needed, recommend using Godot editor tooling, MCP scene/resource tools, or a verified editor script.

Output format:

## Summary
State whether the inspected area is artist-replaceable: Good / Mixed / Poor.

## Findings
List findings by severity:
- P1: Blocks asset replacement or forces code edits for normal art/UI changes.
- P2: Makes replacement fragile, duplicated, or error-prone.
- P3: Cleanup or convention improvement.

Each finding must include:
- File
- Problem
- Why it hurts replacement
- Recommended fix

## Replaceability Checklist
Answer Yes/No/Partial:
- Real scene/resource exists for reusable objects/widgets.
- Scripts avoid durable UI/scene construction.
- Visuals/audio/VFX are exposed as slots.
- Balance/content is resource-driven.
- UI style lives in themes/resources.
- Artists can replace assets without touching gameplay scripts.

## Suggested Next Steps
Give 3-5 concrete, ordered fixes. Do not modify files unless explicitly asked.
