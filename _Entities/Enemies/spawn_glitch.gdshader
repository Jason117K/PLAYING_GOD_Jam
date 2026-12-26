shader_type canvas_item;

uniform float glitches_per_second : hint_range(1.0, 60.0) = 20.0;
uniform int slice_height : hint_range(1, 16) = 2;
uniform float slice_chance : hint_range(0.0, 1.0) = 0.7;
uniform float max_slice_offset : hint_range(0.0, 32.0, 1.0) = 6.0;
uniform float max_color_split : hint_range(0.0, 16.0, 1.0) = 3.0;
uniform int dropout_size : hint_range(1, 16) = 3;
uniform float dropout_chance : hint_range(0.0, 1.0) = 0.5;

instance uniform float intensity : hint_range(0.0, 1.0) = 0.0;
instance uniform float glitch_seed = 0.0;

varying vec4 modulate;

float random(vec2 cell, float salt) {
	return fract(sin(dot(vec3(cell, salt), vec3(12.9898, 78.233, 37.719))) * 43758.5453);
}

void vertex() {
	modulate = COLOR;
}

void fragment() {
	vec4 original = texture(TEXTURE, UV);
	vec2 pixel = floor((UV - REGION_RECT.xy) / TEXTURE_PIXEL_SIZE);
	float salt = mod(floor(TIME * glitches_per_second), 1024.0) + glitch_seed;

	float slice = floor(pixel.y / float(slice_height));
	float is_displaced = step(random(vec2(slice, 0.0), salt), slice_chance * intensity);
	float direction = random(vec2(slice, 1.0), salt) * 2.0 - 1.0;
	float slice_offset = round(direction * max_slice_offset * intensity) * is_displaced;
	float color_split = round(max_color_split * intensity);

	vec2 half_texel = TEXTURE_PIXEL_SIZE * 0.5;
	vec2 frame_start = REGION_RECT.xy + half_texel;
	vec2 frame_end = REGION_RECT.xy + abs(REGION_RECT.zw) - half_texel;
	vec3 glitched;
	for (int channel = 0; channel < 3; channel++) {
		float offset = slice_offset + float(channel - 1) * color_split;
		vec2 offset_uv = UV + vec2(offset * TEXTURE_PIXEL_SIZE.x, 0.0);
		vec4 texel = texture(TEXTURE, clamp(offset_uv, frame_start, frame_end));
		glitched[channel] = mix(original[channel], texel[channel], texel.a);
	}

	vec2 block = floor(pixel / float(dropout_size));
	float is_visible = step(dropout_chance * intensity, random(block, salt + 0.5));
	COLOR = vec4(glitched, original.a * is_visible) * modulate;
}
