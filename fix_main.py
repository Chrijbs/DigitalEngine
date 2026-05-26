import re

path = r'd:/Projects/CAA/DigitalEngine/IndieGame/digital-engine/scripts/main.gd'

with open(path, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Remove all drawing methods and _slot_y
# Delete from "func _draw_background" through "_slot_y" function, keeping _player_size
# Pattern: func _draw_background... through the end of _slot_y function

# First, remove the corrupted _configure_visual_director + old _draw_background body
# Find where the configure method was incorrectly inserted
old_broken = '''func _configure_visual_director()'''
new_method = '''func _configure_visual_director() -> void:
	var vd = visual_director
	if vd == null:
		return
	vd._background_texture = background_texture
	vd._default_font = hud.time_label.get_theme_font(&"font") if hud != null else null
	vd._play_margin_left = play_area_margin_left
	vd._play_margin_right = play_area_margin_right
	vd._play_margin_top = play_area_top
	vd._play_margin_bottom = play_area_bottom_margin
	vd._vertical_slots = VERTICAL_SLOTS
	vd._death_wall_start_offset = death_wall_start_offset
	vd._death_wall_contact_grace = death_wall_contact_grace
	vd._fever_text_color = fever_text_color
	vd._fever_overlay_alpha = fever_overlay_alpha
	vd._fever_speed_line_count = fever_speed_line_count
	vd._fever_speed_line_alpha = fever_speed_line_alpha
'''

# Find the corrupted section
broken_idx = content.find(old_broken)
if broken_idx >= 0:
    # Find the next "func " after the broken section
    next_func_idx = content.find('\nfunc ', broken_idx + len(old_broken))
    if next_func_idx >= 0:
        content = content[:broken_idx] + new_method + content[next_func_idx:]

# 2. Now delete _draw_time_overlay through _slot_y
# Find all the drawing functions
for func_name in ['_draw_time_overlay', '_draw_play_area', '_draw_formation_preview', '_draw_death_wall', '_draw_particles', '_draw_shockwave', '_slot_y']:
    search = '\nfunc ' + func_name
    idx = content.find(search)
    if idx >= 0:
        # Find next '\nfunc ' after this one
        next_func = content.find('\nfunc ', idx + len(search))
        if next_func >= 0:
            content = content[:idx] + content[next_func:]

with open(path, 'w', encoding='utf-8') as f:
    f.write(content)

print("Done. Verifying...")
# Verify no drawing functions remain
for func_name in ['_draw_background', '_draw_time_overlay', '_draw_play_area', '_draw_formation_preview', '_draw_death_wall', '_draw_particles', '_draw_shockwave', '_slot_y']:
    if func_name in content:
        print(f"WARNING: {func_name} still present!")
    else:
        print(f"OK: {func_name} removed")

if '_configure_visual_director' in content:
    print("OK: _configure_visual_director present")
else:
    print("ERROR: _configure_visual_director missing!")