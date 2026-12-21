// Painted wood for the family home's siding and trim (C82; written for this game by Claude Code):
// the paint's colour a little different on each board (the house's UV runs in metres, along each
// wall and up it, as tools/art/build_family_house.py lays it), the grain showing through as fine
// streaks along the board, and the grime a house gathers low down, where rain splashes it, and in
// the boards' shadowed laps.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec3 paint : source_color = vec3(0.55, 0.62, 0.6);
uniform float board = 0.15;
uniform float variation : hint_range(0.0, 0.3) = 0.06;
uniform float grain : hint_range(0.0, 0.3) = 0.05;
uniform float grime : hint_range(0.0, 1.0) = 0.35;
uniform float roughness_paint : hint_range(0.0, 1.0) = 0.62;
uniform float laps : hint_range(0.0, 1.0) = 1.0;

varying float height;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

void vertex() {
	height = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}

void fragment() {
	float row = floor(UV.y / board);
	float tone = 1.0 + (hash(vec2(row, floor(UV.x / 3.6))) - 0.5) * variation * 2.0;
	float streaks = noise(vec2(UV.x * 3.0, UV.y * 90.0)) * 0.6 + noise(vec2(UV.x * 11.0,
		UV.y * 260.0)) * 0.4;
	float lap = smoothstep(0.0, 0.035, fract(UV.y / board) * board);
	float low = 1.0 - smoothstep(0.0, 1.2, height);
	float blotch = noise(UV * 1.7) * noise(UV * 5.3);
	vec3 colour = paint * tone * (1.0 - grain + grain * streaks);
	colour *= mix(1.0, mix(0.78, 1.0, lap), laps);
	colour = mix(colour, colour * vec3(0.62, 0.6, 0.55), clamp(grime * (low * 0.9 + blotch
		* 0.35), 0.0, 1.0));
	ALBEDO = colour;
	ROUGHNESS = roughness_paint + streaks * 0.1;
	SPECULAR = 0.35;
}
