shader_type canvas_item;

#include "city_common.gdshaderinc"

group_uniforms colors;
uniform float fill_brightness : hint_range(0.0, 1.0) = 0.07;
uniform float outline_brightness : hint_range(0.0, 1.0) = 0.26;

group_uniforms ripples;
uniform float ripple_glow = 9.0;
uniform float glow_bands : hint_range(1.0, 16.0, 1.0) = 5.0;

group_uniforms;

varying vec2 canvas_position;

bool is_building(vec2 cell) {
	return height_at(cell) > 0.0;
}

bool is_interior(vec2 cell) {
	return is_building(cell + vec2(1.0, 0.0)) && is_building(cell - vec2(1.0, 0.0))
			&& is_building(cell + vec2(0.0, 1.0)) && is_building(cell - vec2(0.0, 1.0));
}

vec3 city_color(vec2 cell) {
	if (!is_building(cell)) {
		return ground_color;
	}
	return building_color * (is_interior(cell) ? fill_brightness : outline_brightness);
}

void vertex() {
	canvas_position = VERTEX;
}

void fragment() {
	vec2 cell = floor(canvas_position / pixel_size) + 0.5;
	vec3 ripple = ripple_at(cell * pixel_size);
	vec3 color = city_color(cell - ripple.xy * ripple_push / pixel_size + scroll);
	float glow = round(ripple.z * glow_bands) / glow_bands;
	COLOR = vec4(color * (1.0 + glow * ripple_glow), 1.0);
}
