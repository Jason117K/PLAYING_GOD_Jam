shader_type canvas_item;

const int MAX_RIPPLES = 16;

group_uniforms city;
uniform sampler2D heights : filter_nearest, hint_default_black;
uniform float pixel_size : hint_range(1.0, 8.0, 1.0) = 2.0;
uniform float tower_lean : hint_range(0.0, 1.0) = 0.25;
uniform int march_steps : hint_range(4, 64) = 24;

group_uniforms colors;
uniform vec3 ground_color : source_color = vec3(0.0);
uniform vec3 building_color : source_color = vec3(0.761, 0.996, 0.047);
uniform float roof_brightness : hint_range(0.0, 1.0) = 0.16;
uniform float wall_brightness : hint_range(0.0, 1.0) = 0.035;

group_uniforms ripples;
uniform float ripple_speed = 260.0;
uniform float ripple_width = 26.0;
uniform float ripple_push = 14.0;
uniform float ripple_lift = 1.5;
uniform float ripple_glow = 9.0;

group_uniforms;
uniform vec2 scroll;
uniform int ripple_count = 0;
uniform vec4 ripples[MAX_RIPPLES];

varying vec2 canvas_position;

float height_at(vec2 cell) {
	ivec2 size = textureSize(heights, 0);
	ivec2 mirrored = ivec2(mod(floor(cell), vec2(size * 2)));
	return texelFetch(heights, min(mirrored, size * 2 - 1 - mirrored), 0).r;
}

vec3 ripple_at(vec2 position) {
	vec2 push = vec2(0.0);
	float crest = 0.0;
	for (int i = 0; i < ripple_count; i++) {
		vec2 offset = position - ripples[i].xy;
		float distance_to_center = length(offset);
		float behind_front = (distance_to_center - ripples[i].z * ripple_speed) / ripple_width;
		float wave = ripples[i].w * exp(-behind_front * behind_front);
		push += offset / max(distance_to_center, 1.0) * wave;
		crest += wave;
	}
	return vec3(push, crest);
}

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
