// Fields beside the drive Lily was promised (C81; written for this game by Claude Code): rows of
// young corn on brown soil, or a cut hay field's windrows on its stubble. The rows run along the
// world's x (`rows_along_x` 1) or its z (0), `spacing` apart; along each row the plants clump and
// thin, and here and there a stretch failed to come up. Far off, where the rows grow finer than a
// pixel, the field fades to its average colour instead of shimmering.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec3 soil : source_color = vec3(0.32, 0.24, 0.17);
uniform vec3 leaf : source_color = vec3(0.3, 0.46, 0.18);
uniform float spacing = 0.76;
uniform float growth : hint_range(0.0, 1.0) = 0.45;
uniform float rows_along_x : hint_range(0.0, 1.0) = 1.0;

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
	vec2 ground = mix(world.xz, world.zx, rows_along_x);
	float across = ground.x / spacing;
	float along = ground.y;
	float row = abs(fract(across) - 0.5) * 2.0;
	float clump = noise(vec2(floor(across) * 3.7, along * 2.5));
	float width = growth * (0.6 + 0.8 * clump);
	float failed = step(0.82, noise(vec2(floor(across) * 7.1, along * 0.35)));
	float plant = (1.0 - smoothstep(width - 0.15, width, row)) * (1.0 - failed);
	float blur = clamp(fwidth(across) * 2.0 - 0.5, 0.0, 1.0);
	plant = mix(plant, growth * 0.85, blur);
	vec3 dirt = soil * (0.85 + 0.3 * noise(world.xz * 1.3));
	vec3 green = leaf * (0.8 + 0.4 * noise(world.xz * 4.0 + 3.0));
	ALBEDO = mix(dirt, green, plant);
	ROUGHNESS = mix(0.97, 0.8, plant);
	SPECULAR = 0.3;
}
