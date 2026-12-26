shader_type canvas_item;

uniform sampler2D screen : hint_screen_texture, filter_nearest, repeat_disable;
uniform vec2 direction = vec2(1.0, 0.0);
uniform float strength : hint_range(0.0, 8.0) = 1.5;

void fragment() {
	float sigma = max(strength, 0.01);
	int radius = int(ceil(sigma * 2.5));
	vec3 sum = vec3(0.0);
	float total_weight = 0.0;
	for (int i = -radius; i <= radius; i++) {
		float weight = exp(-float(i * i) / (2.0 * sigma * sigma));
		sum += texture(screen, SCREEN_UV + direction * float(i) * SCREEN_PIXEL_SIZE).rgb * weight;
		total_weight += weight;
	}
	COLOR = vec4(sum / total_weight, 1.0);
}
