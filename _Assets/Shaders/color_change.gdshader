shader_type canvas_item;

uniform vec4 color_to_change : source_color = vec4(1.0, 0.0, 1.0, 1.0);
uniform vec4 new_color : source_color = vec4(1.0);
uniform float tolerance : hint_range(0.0, 1.0, 0.001) = 0.01;
uniform bool enabled = false;

uniform vec4 flash_color : source_color = vec4(1.0);
uniform float flash_amount : hint_range(0.0, 1.0) = 0.0;

varying vec4 modulate;

void vertex() {
	modulate = COLOR;
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	bool should_swap = enabled && tex.a > 0.0 && distance(tex.rgb, color_to_change.rgb) <= tolerance;
	vec4 base = should_swap ? vec4(new_color.rgb, tex.a * new_color.a) : tex;

	COLOR = base * modulate;
	COLOR.rgb = mix(COLOR.rgb, flash_color.rgb, flash_amount * flash_color.a);
}
