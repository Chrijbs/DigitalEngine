---
name: design-md-style-reference
description: Use local DESIGN.md design-system references from VoltAgent/awesome-design-md to guide visual direction, UI style analysis, moodboards, web/GSAP prototypes, and Godot Theme/StyleBox/UI implementation plans. Use when the user asks for design inspiration, polished UI style, brand-like visual language, interface redesign, aesthetic direction, or translating a DESIGN.md reference into Godot scenes/resources.
---

# Design.md Style Reference

Use this skill to draw visual/design-system inspiration from `.ai-studio/references/design-md/`.

Do not copy a brand identity wholesale unless the user explicitly owns or requests that style. Extract transferable design principles: spacing, hierarchy, contrast, motion feel, component density, typography tone, color role, border/radius language, and interaction states.

## Workflow

1. Identify the design target: Godot UI, GSAP/web prototype, HUD, menu, card, progression screen, store/equipment screen, or visual system.
2. Pick 1-3 relevant references from `.ai-studio/references/design-md/`.
3. Read only those `DESIGN.md` files.
4. Extract a compact style brief:
   - visual keywords
   - color roles
   - typography tone
   - spacing/density
   - component shapes
   - motion/interaction feel
   - what to avoid
5. For Godot work, map the style to native resources:
   - Theme
   - StyleBox resources
   - fonts
   - icons/textures
   - reusable widget scenes
   - AnimationPlayer/Tween timing
6. Do not hardcode durable UI styles in GDScript.

## Output For Godot

```markdown
## Style References

## Extracted Direction

## Godot Mapping
- Theme:
- StyleBox:
- Widgets:
- Asset slots:
- Motion:

## Implementation Guardrails

## Next Steps
```

## Reference Location

- Collection: `.ai-studio/references/design-md/`
- Source README/license mirror: `.ai-studio/references/design-md-README.md`, `.ai-studio/references/design-md-LICENSE`

