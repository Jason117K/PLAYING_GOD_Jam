shader_type canvas_item;
 
// The color to look for in the sprite, and the color to replace it with.
uniform vec4 color_to_change : source_color = vec4(1.0, 0.0, 1.0, 1.0);
uniform vec4 new_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
 
// How close a pixel must be to color_to_change to count as a match.
// 0.0 = exact match only. A small value (e.g. 0.01) absorbs rounding errors.
uniform float tolerance : hint_range(0.0, 1.0, 0.001) = 0.01;
uniform bool enabled = false;
varying vec4 modulate;
 
void vertex() {
	modulate = COLOR;
}
 
void fragment() {
	vec4 tex = texture(TEXTURE, UV);
 
	if (enabled && tex.a > 0.0 && distance(tex.rgb, color_to_change.rgb) <= tolerance) {
		// Swap the color but keep the pixel's original transparency.
		COLOR = vec4(new_color.rgb, tex.a * new_color.a) * modulate;
	} else {
		COLOR = tex * modulate;
	}
}