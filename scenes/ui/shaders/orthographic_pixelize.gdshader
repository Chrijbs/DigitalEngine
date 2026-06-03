shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;

uniform float enabled_amount : hint_range(0.0, 1.0) = 1.0;
uniform vec2 virtual_resolution = vec2(480.0, 270.0);
uniform float pixel_grid_strength : hint_range(0.0, 1.0) = 0.08;

uniform float posterize_strength : hint_range(0.0, 1.0) = 0.42;
uniform float color_steps : hint_range(4.0, 64.0) = 24.0;
uniform float dither_strength : hint_range(0.0, 1.0) = 0.16;

uniform float contrast : hint_range(0.5, 1.8) = 1.08;
uniform float saturation : hint_range(0.0, 1.6) = 1.08;
uniform vec4 shadow_tint : source_color = vec4(0.08, 0.10, 0.16, 1.0);

uniform float edge_strength : hint_range(0.0, 1.0) = 0.22;
uniform float edge_threshold : hint_range(0.01, 0.4) = 0.12;
uniform float edge_sample_px : hint_range(1.0, 4.0) = 1.0;
uniform float transparent_luma_cutoff : hint_range(0.0, 0.1) = 0.0;
uniform float transparent_luma_softness : hint_range(0.0001, 0.1) = 0.01;

float luma(vec3 color) {
	return dot(color, vec3(0.299, 0.587, 0.114));
}

float bayer4(vec2 pixel) {
	vec2 p = mod(floor(pixel), 4.0);
	float index = 0.0;

	if (p.y < 0.5) {
		if (p.x < 0.5) { index = 0.0; }
		else if (p.x < 1.5) { index = 8.0; }
		else if (p.x < 2.5) { index = 2.0; }
		else { index = 10.0; }
	} else if (p.y < 1.5) {
		if (p.x < 0.5) { index = 12.0; }
		else if (p.x < 1.5) { index = 4.0; }
		else if (p.x < 2.5) { index = 14.0; }
		else { index = 6.0; }
	} else if (p.y < 2.5) {
		if (p.x < 0.5) { index = 3.0; }
		else if (p.x < 1.5) { index = 11.0; }
		else if (p.x < 2.5) { index = 1.0; }
		else { index = 9.0; }
	} else {
		if (p.x < 0.5) { index = 15.0; }
		else if (p.x < 1.5) { index = 7.0; }
		else if (p.x < 2.5) { index = 13.0; }
		else { index = 5.0; }
	}

	return index / 15.0;
}

vec3 apply_contrast_saturation(vec3 color) {
	color = (color - 0.5) * contrast + 0.5;
	float gray = luma(color);
	return mix(vec3(gray), color, saturation);
}

vec3 posterize(vec3 color, vec2 pixel_coord) {
	float dither = (bayer4(pixel_coord) - 0.5) * dither_strength / max(color_steps, 1.0);
	vec3 stepped = floor(clamp(color + dither, 0.0, 1.0) * color_steps + 0.5) / color_steps;
	return mix(color, stepped, posterize_strength);
}

void fragment() {
	vec2 safe_resolution = max(virtual_resolution, vec2(64.0, 36.0));
	vec2 pixel_coord = SCREEN_UV * safe_resolution;
	vec2 snapped_uv = (floor(pixel_coord) + vec2(0.5)) / safe_resolution;
	vec2 texel = vec2(edge_sample_px) / safe_resolution;

	vec4 original = texture(screen_texture, SCREEN_UV);
	vec4 sampled = texture(screen_texture, snapped_uv);

	vec3 color = apply_contrast_saturation(sampled.rgb);
	color = posterize(color, floor(pixel_coord));

	float center_luma = luma(sampled.rgb);
	float right_luma = luma(texture(screen_texture, snapped_uv + vec2(texel.x, 0.0)).rgb);
	float up_luma = luma(texture(screen_texture, snapped_uv + vec2(0.0, texel.y)).rgb);
	float edge = max(abs(center_luma - right_luma), abs(center_luma - up_luma));
	edge = smoothstep(edge_threshold, edge_threshold * 2.0, edge) * edge_strength;
	color = mix(color, shadow_tint.rgb, edge);

	vec2 cell = fract(pixel_coord);
	float grid = max(
		smoothstep(0.0, 0.08, cell.x) * (1.0 - smoothstep(0.92, 1.0, cell.x)),
		smoothstep(0.0, 0.08, cell.y) * (1.0 - smoothstep(0.92, 1.0, cell.y))
	);
	color *= mix(1.0 - pixel_grid_strength, 1.0, grid);

	float output_alpha = original.a;
	if (transparent_luma_cutoff > 0.0) {
		float source_presence = luma(original.rgb);
		output_alpha *= smoothstep(
			transparent_luma_cutoff,
			transparent_luma_cutoff + max(transparent_luma_softness, 0.0001),
			source_presence
		);
	}

	COLOR = vec4(mix(original.rgb, color, enabled_amount), output_alpha);
}
