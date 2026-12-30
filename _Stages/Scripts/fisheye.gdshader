shader_type canvas_item;
render_mode unshaded;

// Inside a CanvasGroup, this holds only the group's children
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;
uniform vec2 center = vec2(0.5);
uniform float aspect = 1.777;
uniform float curve : hint_range(0.0, 0.95) = 0.5;
uniform float zoom : hint_range(1.0, 3.0) = 1.12;

void fragment() {
	vec2 scale = vec2(aspect, 1.0);
	vec2 p = (SCREEN_UV - center) * scale;
	float r = length(p);
	float radius = length(max(center, 1.0 - center) * scale);

	float a = max(curve, 0.001) * PI * 0.5;
	float src_r = radius * tan(r / radius * a) / tan(a) / zoom;

	vec2 dir = r > 0.0001 ? p / r : vec2(0.0);
	vec2 uv = center + dir * src_r / scale;

	vec4 c = textureLod(screen_texture, uv, 0.0);
	if (c.a > 0.0001) {
		c.rgb /= c.a;  // the group's buffer is premultiplied
	}
	COLOR *= c;
}
