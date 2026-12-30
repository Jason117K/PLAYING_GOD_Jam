shader_type canvas_item;
render_mode unshaded, blend_add;

uniform vec2 rect_size = vec2(640.0, 360.0);
uniform float strength = 1.0;
uniform float thickness = 32.0;
uniform float pixel_size = 1.0;

void fragment() {
	vec2 snapped_position = (floor(UV * rect_size / pixel_size) + 0.5) * pixel_size;
	vec2 edge_offset = min(snapped_position, rect_size - snapped_position);
	float edge_distance = min(edge_offset.x, edge_offset.y);
	float glow = pow(clamp(1.0 - edge_distance / thickness, 0.0, 1.0), 2.0);
	COLOR.a *= glow * strength;
}
