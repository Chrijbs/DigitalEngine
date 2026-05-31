shader_type canvas_item;

uniform float freeze_intensity : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;

void fragment() {
	vec4 col = texture(screen_texture, SCREEN_UV);
	vec3 blue_tint = vec3(0.18, 0.52, 0.92);
	vec3 frozen = mix(col.rgb, blue_tint, 0.18);
	col.rgb = mix(col.rgb, frozen, freeze_intensity);
	COLOR = col;
}
