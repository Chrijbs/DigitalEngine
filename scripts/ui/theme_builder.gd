# DEPRECATED: Superseded by res://themes/default_theme.tres (Phase 1).
# Kept for reference; not called from main.gd in current build.
class_name ThemeBuilder
extends RefCounted

## Builds a default Theme with centralized font sizes and colors.
## Called once from main.gd during startup.
## Artists can replace values here instead of hunting through scripts.

static func build_default_theme() -> Theme:
	var theme := Theme.new()

	# ── Default font sizes ──
	theme.set_default_font_size(14)
	theme.set_font_size("font_size", "Label", 14)
	theme.set_font_size("font_size", "Button", 14)

	# ── Label colors ──
	theme.set_color("font_color", "Label", Color(0.9, 0.92, 0.95))
	theme.set_color("font_outline_color", "Label", Color(0, 0, 0, 0.5))

	# ── Button colors ──
	theme.set_color("font_color", "Button", Color(0.85, 0.88, 0.92))
	theme.set_color("font_hover_color", "Button", Color(1.0, 1.0, 1.0))
	theme.set_color("font_pressed_color", "Button", Color(1.0, 0.9, 0.7))

	# ── Panel style ──
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.025, 0.03, 0.04, 0.82)
	panel_style.border_width_left = 1
	panel_style.border_width_top = 1
	panel_style.border_width_right = 1
	panel_style.border_width_bottom = 1
	panel_style.border_color = Color(0.45, 0.58, 0.72, 0.24)
	panel_style.corner_radius_top_left = 12
	panel_style.corner_radius_top_right = 12
	panel_style.corner_radius_bottom_right = 12
	panel_style.corner_radius_bottom_left = 12
	panel_style.shadow_color = Color(0, 0, 0, 0.22)
	panel_style.shadow_size = 24
	panel_style.shadow_offset = Vector2(0, 18)
	theme.set_stylebox("panel", "PanelContainer", panel_style)

	# ── ProgressBar colors (used by HUD bars) ──
	theme.set_color("font_color", "ProgressBar", Color(0.9, 0.92, 0.95))

	# ── Separator ──
	theme.set_constant("separation", "HSeparator", 4)
	theme.set_constant("separation", "VSeparator", 4)

	return theme