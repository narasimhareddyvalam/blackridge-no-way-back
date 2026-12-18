// The forested hills along the drive's horizon (C81; written for this game by Claude Code): conifer
// forest seen from half a kilometre and more, its canopy broken into clumps of lighter and darker
// crowns, the clearings' grass here and there, lighter up the slopes where the low sun reaches;
// the epilogue's haze, thicker with distance, does the rest. Both its faces are drawn, so its
// winding never matters.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;

uniform vec3 canopy : source_color = vec3(0.11, 0.17, 0.1);
uniform vec3 crowns : source_color = vec3(0.2, 0.27, 0.14);
uniform vec3 clearing : source_color = vec3(0.42, 0.45, 0.25);

varying vec3 world;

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
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 spot = world.xz + vec2(world.y * 0.7, -world.y * 0.4);
	float clumps = noise(spot * 0.07) * 0.6 + noise(spot * 0.31) * 0.4;
	float open = smoothstep(0.78, 0.86, noise(spot * 0.012 + 5.0));
	float up = clamp(world.y / 200.0, 0.0, 1.0);
	vec3 colour = mix(canopy, crowns, clumps);
	colour = mix(colour, clearing, open * 0.8);
	colour *= 0.85 + 0.3 * up;
	ALBEDO = colour;
	ROUGHNESS = 0.95;
	SPECULAR = 0.2;
}
