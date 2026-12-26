shader_type canvas_item;

#include "city_common.gdshaderinc"

group_uniforms city;
uniform float tower_lean : hint_range(0.0, 1.0) = 0.25;
uniform int march_steps : hint_range(4, 64) = 24;

group_uniforms colors;
uniform float roof_brightness : hint_range(0.0, 1.0) = 0.16;
uniform float wall_brightness : hint_range(0.0, 1.0) = 0.035;

group_uniforms ripples;
uniform float ripple_lift = 1.5;
uniform float ripple_glow = 9.0;

group_uniforms;

varying vec2 canvas_position;

vec3 city_color(vec2 cell, vec2 center, float lean) {
	vec2 from_center = cell - center;
	for (int i = 0; i < march_steps; i++) {
		float altitude = 1.0 - float(i) / float(march_steps);
		float height = height_at(center + from_center / (1.0 + altitude * lean) + scroll);
		if (height >= altitude) {
			bool is_roof = height_at(center + from_center / (1.0 + height * lean) + scroll) == height;
			return building_color * (is_roof ? roof_brightness * (0.4 + height) : wall_brightness * (0.3 + altitude));
		}
	}
	return ground_color;
}

void vertex() {
	canvas_position = VERTEX;
}

void fragment() {
	vec2 cell = floor(canvas_position / pixel_size) + 0.5;
	vec3 ripple = ripple_at(cell * pixel_size);
	vec2 pushed_cell = cell - ripple.xy * ripple_push / pixel_size;
	vec2 canvas_size = canvas_position / UV;
	vec2 center = floor(canvas_size * 0.5 / pixel_size) + 0.5;
	vec3 color = city_color(pushed_cell, center, tower_lean * (1.0 + ripple.z * ripple_lift));
	COLOR = vec4(color * (1.0 + ripple.z * ripple_glow), 1.0);
}
