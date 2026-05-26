---
name: dev-story
description: Implement a scoped Godot game feature or bug fix for the first version.
---

# Dev Story

Use this skill when implementing a scoped feature, bug fix, UI change, gameplay change, or data/content slice.

## Workflow

1. Read `AGENTS.md` and the relevant `.ai-studio` role/rule files.
2. Inspect the smallest relevant file set.
3. Stop for user approval if the task changes architecture or triggers `.ai-studio/rules/dangerous-operations.md`.
4. Implement the smallest coherent change while working like a human Godot developer: prefer scenes, real nodes, resources, exported properties, signals, and data resources over script-generated durable structure.
5. Run relevant validation, defaulting to the Godot headless main-scene check.
6. Summarize changed files, verification, and remaining risk.
