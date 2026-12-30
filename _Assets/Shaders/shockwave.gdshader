// Shockwave Ring Shader, 2D version (canvas_item) for Godot 4
// Adapted from "Shockwave Ring Shader (Expanding Ground Blast)"
// MIT License. Copyright (c) 2026 gennai (https://gennai.itch.io)
//
// Put it on a square Sprite2D or ColorRect and animate progress from 0 to 1.
shader_type canvas_item;
render_mode unshaded, blend_add;

group_uniforms wave;
// 0 = the blast starts, 1 = the ring is gone. Animate this.
uniform float progress : hint_range(0.0, 1.0) = 0.3;
// How wide the ring is at the start, as a fraction of the radius.
uniform float thickness : hint_range(0.01, 0.4) = 0.12;
// How long the glow behind the ring is.
uniform float trail : hint_range(0.0, 1.0) = 0.5;
// Streaks that shoot outward from the ring.
uniform float streaks : hint_range(0.0, 1.0) = 0.6;
uniform float streak_count : hint_range(8.0, 120.0) = 48.0;
// How far the edge strays from a perfect circle. 0 = perfect circle.
uniform float wobble : hint_range(0.0, 0.5) = 0.05;
// How many bumps fit around the ring. Low = big lumps, high = fine and jagged.
uniform int wobble_count : hint_range(3, 120) = 38;
uniform float seed : hint_range(0.0, 100.0) = 0.0;

group_uniforms look;
uniform vec4 ring_color : source_color = vec4(1.0, 0.95, 0.8, 1.0);
uniform vec4 trail_color : source_color = vec4(1.0, 0.45, 0.1, 1.0);
uniform float intensity : hint_range(0.0, 8.0) = 1.5;

float sw_hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

// Smooth noise that repeats every "period" cells along x, so it can wrap around a circle.
float sw_noise_wrap(vec2 p, float period) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float x0 = mod(i.x, period);
	float x1 = mod(i.x + 1.0, period);
	return mix(mix(sw_hash(vec2(x0, i.y)), sw_hash(vec2(x1, i.y)), f.x),
			mix(sw_hash(vec2(x0, i.y + 1.0)), sw_hash(vec2(x1, i.y + 1.0)), f.x), f.y);
}

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	float e = 1.0 - pow(1.0 - progress, 2.6);
	float rr = e * 0.96;
	float th = thickness * (1.0 - 0.8 * progress) + 0.004;
	float d = r - rr;
	// Rough edge so the ring is not a perfect circle.
	// A whole number of noise cells per turn, so both ends meet on the left side.
	float cells = float(wobble_count);
	float ang = (a / TAU + 0.5) * cells;
	float wob = (sw_noise_wrap(vec2(ang, progress * 3.0 + seed), cells) - 0.5) * wobble * (0.3 + progress);
	d += wob;
	float q = d / th;
	float ringcore = exp(-q * q);
	float behind = d < 0.0 ? exp(d / (0.05 + trail * 0.35)) : 0.0;
	behind *= smoothstep(0.0, 0.1, r);
	float cell = floor((a / TAU + 0.5) * floor(streak_count));
	float sr = sw_hash(vec2(cell, seed));
	float len = (0.06 + sr * 0.3) * streaks;
	float st = (d < 0.0 && d > -len) ? (1.0 + d / len) : 0.0;
	st *= step(0.45, sr) * (0.5 + 0.5 * sw_hash(vec2(cell, 9.0))) * streaks;
	float fade = (1.0 - progress * progress) * (1.0 - smoothstep(0.8, 1.0, r));
	vec3 c = ring_color.rgb * ringcore + trail_color.rgb * (behind * 0.7 + st * 0.9);
	float alpha = clamp(ringcore + behind * 0.7 + st, 0.0, 1.0) * fade;
	COLOR = vec4(c * intensity * fade, alpha);
}