# Workflow: Design.md Style Reference

Use this workflow when selecting a visual direction from the local DESIGN.md reference library.

Reference library:
- `.ai-studio/references/design-md/`

Source:
- `VoltAgent/awesome-design-md`

Rules:
- Use references as inspiration and analysis material, not as assets to clone wholesale.
- Extract reusable design principles: hierarchy, contrast, density, shape language, color roles, typography tone, component states, and motion feel.
- For Godot, map style into Theme, StyleBox, reusable widget scenes, exported asset slots, AnimationPlayer/Tween, shaders, and resources.
- Do not hardcode persistent UI hierarchy, colors, fonts, spacing, or component styling in GDScript.
- If using a GSAP/HTML prototype first, follow `gsap-prototype-to-godot` before implementing in Godot.

Steps:
1. Choose 1-3 references relevant to the target screen or UI mood.
2. Read their `DESIGN.md`.
3. Produce a short style brief.
4. Produce a Godot mapping plan.
5. Ask before broad UI/theme redesigns.

