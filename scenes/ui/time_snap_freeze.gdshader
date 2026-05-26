shader_type canvas_item;

uniform float freeze_intensity : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec4 col = texture(TEXTURE, UV);
	vec3 blue_tint = vec3(0.18, 0.52, 0.92);
	col.rgb = mix(col.rgb, blue_tint * col.rgb, freeze_intensity * 0.32);
	COLOR = col;
}