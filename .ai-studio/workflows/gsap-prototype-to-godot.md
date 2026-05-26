# Workflow: GSAP Prototype To Godot

Use this workflow when a GSAP/HTML/CSS prototype is used as a visual and motion reference for Godot UI, VFX, screen transitions, menus, cards, HUD, or interaction feedback.

## Rules

- Treat the HTML/GSAP prototype as design reference, not implementation code.
- Do not port DOM, CSS, or JavaScript directly into Godot.
- Extract the design specification first: hierarchy, spacing, colors, typography, motion timing, eases, states, reusable components, and asset slots.
- Rebuild the result with native Godot scenes, Control nodes, containers, Theme/StyleBox resources, TextureRect/Sprite2D nodes, AnimationPlayer, Tween, ShaderMaterial, or particles as appropriate.
- Keep persistent UI and visual hierarchy in `.tscn` scenes/resources, not in GDScript.
- Scripts should bind nodes, connect signals, update dynamic values, and play animations.

## Steps

1. Inspect the prototype files, screenshots, or recording.
2. Produce a Godot implementation plan:
   - Scene/node tree
   - Theme/StyleBox/font/icon resources
   - Animation timeline mapping
   - Exported asset slots
   - Scripts that need state binding
3. Ask for approval before creating or reorganizing scenes if the change is architectural.
4. Implement with Godot-native scenes/resources/tools.
5. Verify with a scene run, screenshot, or headless check when possible.
6. Report differences from the prototype and remaining manual art replacement points.

