shader_type canvas_item;

uniform float curvature = 6.0;
uniform float vignette_multiplier = 0.4;
uniform float pixels_per_line: hint_range(0.0, 32.0, 0.1) = 1.5;
uniform float scanline_multiplier: hint_range(0.0, 1.0, 0.01) = 0.08;
uniform float scanline_speed: hint_range(-5.0, 5.0, 0.01) = -4;

uniform sampler2D screen_texture: hint_screen_texture, filter_linear_mipmap;

void fragment() {
	float a = 1.0;
	vec2 centered_uv = SCREEN_UV * 2.0 - 1.0;
	vec2 uv_offset = centered_uv.yx / curvature;
	vec2 warped_uv = centered_uv + centered_uv * uv_offset * uv_offset;
	vec3 cutoff = vec3(step(abs(warped_uv.x), 1.0) * step(abs(warped_uv.y), 1.0));
	// scanlines
	a *= sin(TIME * scanline_speed + 0.5 * warped_uv.y / pixels_per_line / SCREEN_PIXEL_SIZE.y) * scanline_multiplier + (1.0 - scanline_multiplier);
	
	vec3 screen_color = textureLod(screen_texture, (warped_uv + 1.0) / 2.0, 0.2).rgb * cutoff * a;
	// vignette
	screen_color -= length(pow(abs(centered_uv), vec2(4.0)) / 3.0) * vignette_multiplier;
	COLOR.rgb *= vec3(screen_color);
}
