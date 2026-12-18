// Three-tab asphalt shingles for the family home's roofs (C82; written for this game by Claude
// Code). The roof's UV runs in metres along the eaves and by course up it (one unit a course, as
// tools/art/build_family_house.py lays it): each course cut into tabs a foot wide by dark slots,
// every other course set half a tab over, each tab its own shade of granules (some browner, some
// greyer), the granules' grit over it all; and the weather a roof in the Pacific Northwest wears:
// dark streaks of algae running down the slope, and broad patches where the granules have faded.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec3 base_colour : source_color = vec3(0.16, 0.16, 0.17);
uniform float tab = 0.305;
uniform float slot = 0.008;
uniform float shade_spread : hint_range(0.0, 0.5) = 0.22;
uniform float streaks : hint_range(0.0, 1.0) = 0.5;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(269.5, 183.3))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

void fragment() {
	float course = floor(UV.y);
	float along = UV.x + mod(course, 2.0) * tab * 0.5;
	float tab_index = floor(along / tab);
	float in_tab = fract(along / tab) * tab;
	float gap = step(in_tab, slot) * step(0.12, fract(UV.y));
	float pick = hash(vec2(tab_index, course));
	vec3 tint = mix(vec3(1.0, 0.94, 0.86), vec3(0.9, 0.95, 1.0), hash(vec2(course, tab_index
		+ 3.0)));
	float shade = 1.0 + (pick - 0.5) * shade_spread * 2.0;
	float grit = hash(floor(vec2(UV.x * 160.0, UV.y * 40.0)));
	vec3 colour = base_colour * tint * shade * (0.82 + grit * 0.36);
	colour = mix(colour, vec3(0.03), gap);
	float lower = 1.0 - smoothstep(0.0, 0.25, fract(UV.y));
	colour *= mix(1.0, 0.7, lower * 0.6);
	float algae = smoothstep(0.55, 0.85, noise(vec2(UV.x * 2.2, UV.y * 0.04)));
	colour *= mix(1.0, 0.62, algae * streaks);
	colour *= 0.9 + 0.2 * noise(vec2(UV.x * 0.15, UV.y * 0.02) + 17.0);
	ALBEDO = colour;
	ROUGHNESS = 0.92;
	SPECULAR = 0.3;
}
