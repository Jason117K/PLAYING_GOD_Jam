// Shockwave Ring Shader, 2D pixel art version (canvas_item) for Godot 4
// Based on "Shockwave Ring Shader (Expanding Ground Blast)"
// MIT License. Copyright (c) 2026 gennai (https://gennai.itch.io)
//
// Modified: ring position comes from ring_radius (the hitbox), not from progress.
// Put it on a square Sprite2D or ColorRect and animate progress from 0 to 1.
// Set "pixels" to the node's on-screen size divided by the size of one art pixel.
shader_type canvas_item;
// blend_mix keeps the palette exact. Use blend_add for a glow that brightens what is behind it.
render_mode unshaded, blend_mix;

group_uniforms pixel_art;
// Art pixels across the whole quad.
uniform int pixels : hint_range(8, 256) = 64;
// Number of distinct animation frames before the ring is gone. 0 = smooth.
uniform int frames : hint_range(0, 60) = 14;
// Checkered blending between colors. 0 = hard bands, 1 = full dithering.
uniform float dither : hint_range(0.0, 1.0) = 0.35;

group_uniforms wave;
// Outer edge of the ring: 0 = center, 1 = edge of the quad. Set from the hitbox by script.
uniform float ring_radius : hint_range(0.0, 1.0) = 0.3;
// 0 = the blast starts. Animate this up to 1.
uniform float progress : hint_range(0.0, 1.0) = 0.3;
// The progress value at which the ring has completely faded.
uniform float fade_end : hint_range(0.05, 1.0) = 0.9;
// How wide the ring is at the start, as a fraction of the radius.
uniform float thickness : hint_range(0.01, 0.4) = 0.12;
// How long the glow behind the ring is.
uniform float trail : hint_range(0.0, 1.0) = 0.5;
// Streaks that trail inward from the ring.
uniform float streaks : hint_range(0.0, 1.0) = 0.8;
// Lower than the smooth version: thin streaks turn to noise on a coarse grid.
uniform float streak_count : hint_range(8.0, 120.0) = 28.0;
// How far the edge strays from a perfect circle. 0 = perfect circle.
uniform float wobble : hint_range(0.0, 0.5) = 0.08;
// How many bumps fit around the ring. Low = big lumps, high = fine and jagged.
uniform int wobble_count : hint_range(3, 120) = 20;
uniform float seed : hint_range(0.0, 100.0) = 0.0;

group_uniforms look;
// The palette, hottest to coolest. These are the only colors drawn.
uniform vec4 ring_color : source_color = vec4(1.0, 0.95, 0.8, 1.0);
uniform vec4 mid_color : source_color = vec4(1.0, 0.72, 0.25, 1.0);
uniform vec4 trail_color : source_color = vec4(0.93, 0.36, 0.1, 1.0);
uniform vec4 dark_color : source_color = vec4(0.48, 0.13, 0.16, 1.0);
// Pushes more of the effect into the hotter colors.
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

// 4x4 ordered dither pattern, 0 to 15/16.
float bayer2(vec2 c) {
	c = mod(floor(c), 2.0);
	return fract(c.x * 0.5 + c.y * c.y * 0.75);
}

float bayer4(vec2 c) {
	return bayer2(c * 0.5) * 0.25 + bayer2(c);
}

void fragment() {
	// 1. Snap to the art-pixel grid. Everything below sees one value per cell.
	float grid = float(pixels);
	vec2 px = floor(UV * grid);
	vec2 p = ((px + 0.5) / grid - 0.5) * 2.0;

	// 2. Snap time, so it plays like a sprite sheet.
	// life runs 0 to 1 over the visible part of the effect, ending at fade_end.
	float life = min(progress / fade_end, 1.0);
	if (frames > 0) {
		life = floor(life * float(frames) + 0.001) / float(frames);
	}
	float t = life * fade_end;

	float r = length(p);
	float a = atan(p.y, p.x);
	// Never thinner than about one art pixel, or the ring breaks into dots.
	float min_th = 1.5 / grid;
	float th = max(thickness * (1.0 - 0.8 * t) + 0.004, min_th);
	// Keep the band inside the blast while the blast is still small.
	th = min(th, max(ring_radius * 0.5, min_th));
	// Pull the center of the band inward so its OUTER edge sits on ring_radius.
	float d = r - (ring_radius - 1.25 * th);
	// Rough edge so the ring is not a perfect circle.
	float cells = float(wobble_count);
	float ang = (a / TAU + 0.5) * cells;
	d += (sw_noise_wrap(vec2(ang, t * 3.0 + seed), cells) - 0.5) * wobble * (0.3 + t);
	float q = d / th;
	float ringcore = exp(-q * q);
	float behind = d < 0.0 ? exp(d / (0.05 + trail * 0.35)) : 0.0;
	behind *= smoothstep(0.0, 0.1, r);
	float cell = floor((a / TAU + 0.5) * floor(streak_count));
	float sr = sw_hash(vec2(cell, seed));
	float len = (0.06 + sr * 0.3) * streaks;
	float st = (d < 0.0 && d > -len) ? (1.0 + d / len) : 0.0;
	st *= step(0.45, sr) * (0.5 + 0.5 * sw_hash(vec2(cell, 9.0))) * streaks;
	// Raise the 2.0 to stay bright longer and vanish faster at the end.
	float fade = 1.0 - pow(life, 4.0);
	// Safety fade so nothing is cut off by the edge of the quad.
	fade *= 1.0 - smoothstep(0.94, 1.0, r);

	// 3. Collapse to one heat value, then pick one of 5 steps (0 = empty).
	float heat = (ringcore + behind * 0.4 + st * 0.95) * fade * intensity / 1.5;
	float threshold = mix(0.5, bayer4(px) + 0.03125, dither);
	float level = floor(clamp(heat, 0.0, 1.0) * 4.0 + threshold);

	// 4. Flat palette color, with alpha fully on or fully off.
	vec4 col = dark_color;
	if (level > 1.5) { col = trail_color; }
	if (level > 2.5) { col = mid_color; }
	if (level > 3.5) { col = ring_color; }
	COLOR = vec4(col.rgb, level > 0.5 ? col.a : 0.0);
}