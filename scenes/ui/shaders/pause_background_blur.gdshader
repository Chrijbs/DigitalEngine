shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform float blur_radius = 5.0;
uniform vec4 overlay_color : source_color = vec4(0.004, 0.007, 0.012, 0.24);

void fragment() {
	vec2 pixel = SCREEN_PIXEL_SIZE * blur_radius;
	vec2 uv = SCREEN_UV;
	vec4 color = texture(screen_texture, uv) * 0.200;
	color += texture(screen_texture, uv + vec2(pixel.x, 0.0)) * 0.135;
	color += texture(screen_texture, uv - vec2(pixel.x, 0.0)) * 0.135;
	color += texture(screen_texture, uv + vec2(0.0, pixel.y)) * 0.135;
	color += texture(screen_texture, uv - vec2(0.0, pixel.y)) * 0.135;
	color += texture(screen_texture, uv + pixel) * 0.065;
	color += texture(screen_texture, uv - pixel) * 0.065;
	color += texture(screen_texture, uv + vec2(pixel.x, -pixel.y)) * 0.065;
	color += texture(screen_texture, uv + vec2(-pixel.x, pixel.y)) * 0.065;
	COLOR = mix(color, overlay_color, overlay_color.a);
}
