# Tools

Godot scripts in this folder are developer utilities. Run them with the project path from the command line; they are not runtime systems.

Examples:

```bash
/Applications/Godot.app/Contents/MacOS/Godot --headless --path /Users/chrisqiao/Desktop/DigitalEngine --script tools/run_balance_probe.gd
```

- `generate_base_hub_scene.gd`: regenerates the side-view playable base scene, placeholder TileSet, base-hub config, icons, and station interaction resources. Use it only when intentionally rebuilding that scaffold; normal map edits should be done in Godot on `scenes/meta/base_hub_2d.tscn` and `data/meta/base_hub/`.
- `run_balance_probe.gd` / `run_advanced_balance_probe.gd`: balance simulations.
- `run_ai_market_probe.gd`: market-style probe.
- `print_debug_run_history.gd`: prints saved debug run records.
- `rebuild_vertical_slice_waves.gd`: rebuilds wave resources for the vertical-slice pacing pass.
