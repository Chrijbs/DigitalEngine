# Workflow: Integration Check

Use after implementing a gameplay, UI, data, or meta slice.

1. Identify systems touched and likely integration points.
2. Run targeted checks if available.
3. Run the gameplay-scene headless check when practical: `res://scenes/main/main_2d.tscn`.
4. Inspect errors or warnings before declaring completion.
5. Summarize verified behavior and unverified edge cases.

For balance and progression changes, also consider `tools/run_balance_probe.gd`.

On macOS, use a temporary `HOME` for headless checks unless intentionally testing real local save data.
