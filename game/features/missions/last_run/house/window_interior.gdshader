// The family home's window glass (C82; written for this game by Claude Code). The pane is glass, a
// near-mirror the renderer fills with the street and the sky (fresnel strongest at a glance).
// Behind it:
// - a room: the view's ray carried into a grid of rooms in the house's own space (interior
//   mapping), the first wall, floor or ceiling it meets coloured by that room (its own paint,
//   boards underfoot, a lamp lit in a few), darker the deeper it is. Seen from out in daylight a
//   room is dim, so it gives out little light (EMISSION);
// - what hangs at the glass, lit by the same daylight that falls on the pane (ALBEDO, so the sun
//   and the shadows reach it as they reach the wall): a pair of curtains drawn to the sides in most
//   windows, a blind let down to its own height in some, its slats and bottom rail;
// - an insect screen over the lower sash of most windows, its grey mesh dimming the room and
//   dulling the reflection.
// Each window is told apart by its UV (x runs 2k..2k+1 across window k, y 0..1 up its lower sash
// and 2..3 up its upper, as tools/art/build_family_house.py lays it), so each is dressed its own
// way. `furnish` 0 leaves only the room (a door's lite).
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec3 room_size = vec3(4.2, 3.0, 4.6);
uniform float floor_height = 0.45;
uniform float brightness : hint_range(0.0, 1.0) = 0.14;
uniform float lamp_chance : hint_range(0.0, 1.0) = 0.2;
uniform float furnish : hint_range(0.0, 1.0) = 1.0;
uniform vec3 curtain_colour : source_color = vec3(0.86, 0.84, 0.78);
uniform vec3 blind_colour : source_color = vec3(0.9, 0.88, 0.82);
uniform vec3 floor_colour : source_color = vec3(0.36, 0.25, 0.16);
uniform vec3 ceiling_colour : source_color = vec3(0.88, 0.86, 0.82);

varying vec3 inside_point;
varying vec3 eye_point;

float hash(vec3 cell) {
	return fract(sin(dot(cell, vec3(12.9898, 78.233, 37.719))) * 43758.5453);
}

vec3 wall_paint(float pick) {
	vec3 colours[5] = vec3[5](vec3(0.82, 0.78, 0.7), vec3(0.74, 0.79, 0.76), vec3(0.85, 0.82,
		0.76), vec3(0.7, 0.72, 0.78), vec3(0.8, 0.74, 0.66));
	return colours[int(pick * 4.999)];
}

// The room the ray from the pane meets: its colour, unlit, darkened by how deep it reaches.
vec3 room(vec3 start, vec3 ray) {
	vec3 grid = start - vec3(0.0, floor_height, 0.0);
	vec3 cell = floor(grid / room_size);
	vec3 next = (cell + step(vec3(0.0), ray)) * room_size;
	vec3 reach = (next - grid) / ray;
	float travel = min(reach.x, min(reach.y, reach.z));
	vec3 hit = grid + ray * travel;
	float pick = hash(cell);
	float lit = step(1.0 - lamp_chance, pick);
	vec3 colour;
	if (travel == reach.y) {
		if (ray.y < 0.0) {
			float board = floor(hit.x / 0.14);
			colour = floor_colour * (0.85 + 0.25 * hash(vec3(board, cell.y, 3.0)));
		} else {
			colour = ceiling_colour;
			vec2 centre = (cell.xz + 0.5) * room_size.xz;
			float glow = 1.0 - smoothstep(0.0, 0.6, distance(hit.xz, centre));
			colour += vec3(1.0, 0.85, 0.6) * glow * lit * 2.0;
		}
	} else {
		colour = wall_paint(pick);
		vec2 on_wall = travel == reach.x ? hit.zy : hit.xy;
		vec2 frame = abs(fract(on_wall / vec2(1.6, 3.0)) - vec2(0.5, 0.55));
		float picture = step(frame.x, 0.18) * step(frame.y, 0.12) * step(0.5, hash(cell + 7.0));
		colour = mix(colour, vec3(0.22, 0.2, 0.18), picture * 0.8);
	}
	float depth = clamp(travel / (room_size.z * 1.2), 0.0, 1.0);
	return colour * mix(1.0, 0.35, depth) * mix(1.0, 2.2, lit);
}

void vertex() {
	inside_point = VERTEX;
	eye_point = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}

void fragment() {
	float window_id = floor(UV.x * 0.5);
	float across = UV.x - window_id * 2.0;
	float sash = floor(UV.y * 0.5);
	float height = (sash + UV.y - sash * 2.0) * 0.5;
	float pick_a = hash(vec3(window_id, 1.7, 4.1));
	float pick_b = hash(vec3(window_id, 6.3, 2.9));
	float pick_c = hash(vec3(window_id, 3.1, 8.7));
	vec3 ray = normalize(inside_point - eye_point);
	vec3 seen = room(inside_point + ray * 0.02, ray) * brightness;
	float edge = min(across, 1.0 - across);
	float drawn = mix(0.1, 0.28, pick_b);
	float curtain = furnish * step(0.25, pick_a) * (1.0 - smoothstep(drawn - 0.025, drawn, edge));
	float fold = 0.8 + 0.2 * sin(across * 75.0 + pick_c * 6.28);
	float blind_to = mix(0.4, 0.92, pick_c);
	float blind = furnish * step(0.6, pick_b) * step(blind_to, height);
	float slats = inside_point.y / 0.028;
	float gap = smoothstep(0.38, 0.5, abs(fract(slats) - 0.5));
	gap = mix(gap, 0.2, clamp(fwidth(slats) * 1.5 - 0.3, 0.0, 1.0));
	float rail = step(height, blind_to + 0.025);
	vec3 slatted = blind_colour * (1.0 - 0.45 * gap) * mix(1.0, 0.75, rail);
	float hung = max(curtain, blind);
	vec3 cloth = mix(slatted, curtain_colour * fold, curtain);
	float screen = furnish * step(0.2, pick_c) * (1.0 - sash);
	ALBEDO = cloth * hung * 0.7 * mix(1.0, 0.6, screen) + vec3(0.03) * screen;
	EMISSION = seen * (1.0 - hung) * mix(1.0, 0.5, screen);
	ROUGHNESS = mix(0.03, 0.4, screen);
	METALLIC = 0.0;
	SPECULAR = 0.5;
}
