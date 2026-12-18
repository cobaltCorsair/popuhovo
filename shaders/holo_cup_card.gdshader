shader_type canvas_item;

uniform vec2 u_tilt = vec2(0.0, 0.0);
uniform vec2 u_pointer = vec2(0.5, 0.5);
uniform float u_time = 0.0;
uniform float u_hover = 0.0;
uniform float u_won = 0.0;
uniform float u_phase = 0.0;
uniform float u_disabled = 0.0;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float gaussian(float x, float sharpness) {
	float v = x * sharpness;
	return exp(-(v * v));
}

vec3 holo_palette(float t) {
	float x = fract(t) * 5.0;
	vec3 rose   = vec3(1.000, 0.243, 0.616);
	vec3 gold   = vec3(1.000, 0.851, 0.239);
	vec3 mint   = vec3(0.180, 0.902, 0.773);
	vec3 cobalt = vec3(0.369, 0.482, 1.000);
	vec3 violet = vec3(0.702, 0.420, 1.000);
	float f = smoothstep(0.0, 1.0, fract(x));
	if (x < 1.0) return mix(rose, gold, f);
	if (x < 2.0) return mix(gold, mint, f);
	if (x < 3.0) return mix(mint, cobalt, f);
	if (x < 4.0) return mix(cobalt, violet, f);
	return mix(violet, rose, f);
}

vec3 eval_glitter(
	vec2 uv, vec2 grid, vec2 seed_off, vec2 ptr, vec2 tilt, float time_val,
	float cloud_decay, float base_thresh, float cloud_thresh_gain, float tw_min,
	float foil_mask, float hover_boost, float foil_phase, float tw_speed
) {
	vec2 cell_id = floor(uv * grid);
	vec2 cell_uv = fract(uv * grid) - vec2(0.5);
	vec2 cell_pos = (cell_id + vec2(0.5)) / grid;
	float rnd = hash12(cell_id + seed_off);
	float pd = length((cell_pos - ptr) * vec2(1.0, 1.33));
	float cloud = exp(-pd * cloud_decay);
	float tw = 0.5 + 0.5 * sin(rnd * 6.28318 + tilt.x * 11.0 + tilt.y * 8.5 + time_val * tw_speed);
	float mask = step(base_thresh - cloud * cloud_thresh_gain - foil_mask * 0.08 - hover_boost * 0.08, rnd)
		* smoothstep(tw_min, 0.98, tw);
	float box = max(abs(cell_uv.x), abs(cell_uv.y));
	float center = 1.0 - smoothstep(0.16, 0.28, box);
	float halo = exp(-dot(cell_uv, cell_uv) * 8.2);
	vec3 spark_col = holo_palette(rnd * 4.5 + foil_phase + seed_off.x * 0.01);
	return (spark_col * halo * 0.58 + mix(spark_col, vec3(1.0), 0.78) * center * 0.85)
		* mask * (0.24 + cloud * 0.95 + hover_boost * 0.45);
}

vec2 project_card(vec2 screen_p, vec2 tilt, vec2 half_sz, out float depth_fade) {
	vec3 ro = vec3(0.0, 0.0, 2.25);
	vec3 rd = normalize(vec3(screen_p.x, screen_p.y, -2.25));
	float ax = tilt.x * 0.54;
	float ay = -tilt.y * 0.44;
	vec3 n = normalize(vec3(-sin(ax), sin(ay), cos(ax) * cos(ay)));
	vec3 u_axis = normalize(cross(vec3(0.0, 1.0, 0.0), n));
	vec3 v_axis = cross(n, u_axis);
	float denom = dot(rd, n);
	float t = -dot(ro, n) / (abs(denom) > 0.05 ? denom : -1.0);
	vec3 hit = ro + rd * t;
	depth_fade = clamp(1.0 - hit.z * 0.22, 0.88, 1.12);
	return vec2(dot(hit, u_axis), dot(hit, v_axis)) / (half_sz * 2.0) + vec2(0.5);
}

void fragment() {
	vec2 half_sz = vec2(0.415, 0.445);
	vec2 sp = UV - vec2(0.5);

	float depth_fade = 1.0;
	vec2 cuv = project_card(sp, u_tilt, half_sz, depth_fade);

	// Parallax cast shadow beneath card on the emerald velvet stage
	vec2 sh_sp = sp - vec2(-u_tilt.x * 0.036, u_tilt.y * 0.030) - vec2(0.0, 0.032);
	float _dummy = 1.0;
	vec2 sh_cuv = project_card(sh_sp, u_tilt * 0.55, half_sz * 1.02, _dummy);
	float shadow_a = 0.0;
	if (sh_cuv.x > 0.0 && sh_cuv.x < 1.0 && sh_cuv.y > 0.0 && sh_cuv.y < 1.0) {
		shadow_a = texture(TEXTURE, clamp(sh_cuv, vec2(0.004), vec2(0.996))).a * 0.58;
	}

	if (cuv.x <= 0.0 || cuv.x >= 1.0 || cuv.y <= 0.0 || cuv.y >= 1.0) {
		COLOR = vec4(0.02, 0.05, 0.04, shadow_a);
	} else {
		vec2 px_uv = clamp(cuv, vec2(0.004), vec2(0.996));
		vec4 tex = texture(TEXTURE, px_uv);
		if (tex.a < 0.08) {
			COLOR = vec4(0.02, 0.05, 0.04, shadow_a);
		} else {
			vec3 rgb = tex.rgb;
			float luma = dot(rgb, vec3(0.299, 0.587, 0.114));

			// Selective foil mask on gilded gold filigree, stars, emblem rim & ribbon
			float gold_fil = smoothstep(0.08, 0.28, rgb.r - rgb.b) * smoothstep(0.32, 0.62, luma);
			// Central glow / jewel relic inside medallion
			float center_d = length((px_uv - vec2(0.5, 0.5)) * vec2(1.0, 1.33));
			float jewel_mask = (1.0 - smoothstep(0.14, 0.24, center_d)) * smoothstep(0.28, 0.55, luma);
			float foil_mask = clamp(max(gold_fil, jewel_mask * 0.9), 0.0, 1.0);

			float phase = px_uv.x * 1.40 - px_uv.y * 0.95 + u_tilt.x * 1.55 + u_tilt.y * 0.90 + u_time * 0.18 + u_phase;
			vec3 foil_col = holo_palette(phase);
			vec3 foil_shift = holo_palette(phase + 0.26);

			// Diagonal specular gleam beam with tight dispersion fringes
			float diag = px_uv.x * 0.78 - px_uv.y * 0.54;
			float beam_pos = 0.14 + u_tilt.x * 0.62 - u_tilt.y * 0.24 + sin(u_time * 1.4 + u_phase * 6.283) * 0.18 * (1.0 - u_hover * 0.7);
			float foil_flash = gaussian(diag - beam_pos, 4.0);
			float core_narrow = gaussian(diag - beam_pos, 16.0);
			float core_hot = pow(gaussian(diag - beam_pos, 28.0), 1.3);
			float f_rose = gaussian(diag - (beam_pos - 0.032), 18.0);
			float f_gold = gaussian(diag - (beam_pos - 0.015), 20.0);
			float f_mint = gaussian(diag - (beam_pos + 0.015), 20.0);
			float f_cobt = gaussian(diag - (beam_pos + 0.032), 18.0);

			float tilt_mag = clamp(length(u_tilt), 0.0, 1.0);
			float foil_power = 0.38 + u_hover * 0.34 + u_won * 0.45 + tilt_mag * 0.28 + foil_flash * 0.38;

			// Chrome rainbow foil sheen strongest along gold filigree & center jewel, softer velvet shimmer inside
			vec3 chrome = mix(foil_col, mix(foil_shift, vec3(1.0, 0.98, 0.92), 0.45), foil_flash * 0.6);
			rgb += chrome * foil_mask * (0.42 * foil_power);
			rgb += foil_col * (0.065 + u_hover * 0.06 + u_won * 0.10) * (0.35 + foil_flash * 0.65);

			// Prismatic specular beam across card surface
			vec3 beam_rgb = vec3(1.0, 0.99, 0.96) * (core_narrow * 0.24 + core_hot * 0.38)
				+ mix(vec3(1.0, 0.25, 0.62), foil_col, 0.35) * f_rose * 0.26
				+ mix(vec3(1.0, 0.85, 0.24), foil_col, 0.35) * f_gold * 0.22
				+ mix(vec3(0.18, 0.90, 0.77), foil_col, 0.35) * f_mint * 0.22
				+ mix(vec3(0.37, 0.48, 1.00), foil_col, 0.35) * f_cobt * 0.26;
			rgb += beam_rgb * (0.34 + u_hover * 0.46 + u_won * 0.55) * (0.42 + foil_mask * 0.58);

			// Pointer radial glassy glare
			float ptr_dist = length((px_uv - u_pointer) * vec2(1.0, 1.33));
			float ptr_glow = gaussian(ptr_dist, 4.2) * (0.14 + u_hover * 0.24);
			rgb += mix(vec3(1.0, 0.99, 0.95), foil_col, 0.38) * ptr_glow;

			// Two-layer twinkling pixel glitter trailing u_pointer
			float hover_boost = clamp(u_hover + u_won * 0.9, 0.0, 1.2);
			vec3 gl_fine = eval_glitter(
				px_uv, vec2(64.0, 85.0), vec2(u_phase * 13.0, 3.7), u_pointer, u_tilt, u_time,
				4.5, 0.925, 0.38, 0.54, foil_mask, hover_boost, phase, 3.6
			);
			vec3 gl_hero = eval_glitter(
				px_uv, vec2(32.0, 43.0), vec2(41.3 + u_phase * 7.0, 19.1), u_pointer, u_tilt * vec2(-0.9, 0.95), u_time,
				3.8, 0.952, 0.24, 0.64, foil_mask, hover_boost, phase + 0.35, 2.7
			);
			rgb += gl_fine + gl_hero;

			// Celebration rim halo on hovered or winning card
			float edge_x = min(px_uv.x, 1.0 - px_uv.x);
			float edge_y = min(px_uv.y, 1.0 - px_uv.y);
			float edge_rim = (1.0 - smoothstep(0.02, 0.09, min(edge_x, edge_y))) * (u_hover * 0.28 + u_won * 0.65);
			rgb += mix(foil_col, vec3(1.0, 0.92, 0.55), u_won * 0.5) * edge_rim;

			rgb *= depth_fade;
			// Gentle subtle dim only when shuffling and card locked, without crushing holo sparkle
			rgb = mix(rgb, rgb * 0.88, u_disabled * 0.45);
			COLOR = vec4(clamp(rgb, 0.0, 1.0), tex.a);
		}
	}
}
