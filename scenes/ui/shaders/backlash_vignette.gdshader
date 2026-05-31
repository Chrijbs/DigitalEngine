shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform vec4 vignette_color : source_color = vec4(0.85, 0.05, 0.05, 1.0);

void fragment() {
	vec2 uv = SCREEN_UV;
	
	// Calculate distance from center
	vec2 center = vec2(0.5);
	float dist = distance(uv, center);
	
	// Pulsing factor
	float pulse = 0.88 + 0.12 * sin(TIME * 16.0);
	
	// Vignette mask: 0 at center, 1 at corners
	float vignette = smoothstep(0.25, 0.75, dist * pulse);
	
	// Sample screen texture with chromatic aberration
	vec2 dir = normalize(uv - center);
	float ab_amount = 0.018 * intensity * vignette;
	
	vec4 screen_col;
	screen_col.r = texture(screen_texture, uv - dir * ab_amount).r;
	screen_col.g = texture(screen_texture, uv).g;
	screen_col.b = texture(screen_texture, uv + dir * ab_amount).b;
	screen_col.a = 1.0;
	
	// Mix with intense red vignette color at edges
	vec3 final_color = mix(screen_col.rgb, vignette_color.rgb, vignette * intensity * 0.72);
	
	// Add a flashing red tint to the whole screen slightly during backlash pulse
	final_color = mix(final_color, vec3(1.0, 0.0, 0.0), intensity * 0.06 * (sin(TIME * 20.0) * 0.5 + 0.5));
	
	COLOR = vec4(final_color, 1.0);
}
