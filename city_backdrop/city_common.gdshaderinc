const int MAX_RIPPLES = 16;

group_uniforms city;
uniform sampler2D heights : filter_nearest, hint_default_black;
uniform float pixel_size : hint_range(0.25, 8.0, 0.25) = 2.0;

group_uniforms colors;
uniform vec3 ground_color : source_color = vec3(0.0);
uniform vec3 building_color : source_color = vec3(0.761, 0.996, 0.047);

group_uniforms ripples;
uniform float ripple_speed = 260.0;
uniform float ripple_width = 26.0;
uniform float ripple_push = 14.0;

group_uniforms;
uniform vec2 scroll;
uniform int ripple_count = 0;
uniform vec4 ripples[MAX_RIPPLES];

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
