shader_type canvas_item;
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform float desaturation : hint_range(0.0, 1.0) = 0.0;

void fragment() {
    vec4 color = texture(screen_texture, SCREEN_UV);
    float luma = dot(color.rgb, vec3(0.299, 0.587, 0.114));
    COLOR.rgb = mix(color.rgb, vec3(luma), desaturation);
    COLOR.a = 1.0;
}
