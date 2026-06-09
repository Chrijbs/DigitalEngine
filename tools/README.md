# Tools

Godot scripts in this folder are developer utilities. Run them with the project path from the command line; they are not runtime systems.

Examples:

```bash
/Applications/Godot.app/Contents/MacOS/Godot --headless --path /Users/chrisqiao/Desktop/DigitalEngine --script tools/run_balance_probe.gd
```

Active validation:

- `validate_smoke_flow.gd`: fast commit-gate smoke check. It loads the main entrypoint index, instantiates major scenes, checks core config composition, verifies content catalog counts, and checks the active asset manifest paths.
- `validate_feedback_entrypoints.gd`: validates theme-agnostic feedback wiring: feedback config ranges, screen-effect layers, particles, and main scene feedback references.
- `run_balance_probe.gd`: long no-input/god-mode balance sampling against the real main scene. Use for pacing and income snapshots, not as the fast smoke check.
- `run_advanced_balance_probe.gd`: longer multi-profile balance simulation with configurable run count, duration, seed, and JSONL output.
- `print_debug_run_history.gd`: prints saved debug run records from `user://debug_run_history`.
- `capture_ui_screens.gd`: captures selected UI scenes into `res://outputs/ui_checks` for visual review.
- `validate_vertical_slice_flow.gd`: validates the new-save tutorial, first-run summary-to-hub gate, and second-run mission onboarding flow.
- `validate_hub_terminal_tabs.gd`: validates hub terminal list/goals/facility tabs and the real left/right panel scene nodes.
- `validate_loot_reveal_flow.gd`: validates pickup-driven return loot, collector reveal, hub reward tokens, and summary/resource separation.
- `validate_theme_swap_entrypoints.gd`: validates the theme-replacement index: player visuals, enemies, pickups, material icons, Hub station level icon slots, feedback materials, shaders, and audio slots.

Content authoring helpers:

- `rebuild_vertical_slice_waves.gd`: rebuilds wave resources for the vertical-slice pacing pass.
- `run_ai_market_probe.gd`: market-style bot probe used for design-risk analysis.

Migration/scaffold scripts:

- `generate_base_hub_scene.gd`: regenerates the side-view playable base scene, placeholder TileSet, focused base-hub config resources, generated station icon atlas, and station interaction resources. Use it only when intentionally rebuilding that scaffold; normal map edits should be done in Godot on `scenes/meta/base_hub_2d.tscn` and the focused resources under `data/meta/base_hub/`.
- `rebuild_main_render_layers.gd`: rebuilds `main_2d.tscn` render layering for the world pixelization pass.
- `split_hud_subscenes.gd`: extracts HUD subtrees into sub-scenes. Keep for reference, but do not run unless intentionally regenerating HUD scene structure.
