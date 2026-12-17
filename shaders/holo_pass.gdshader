shader_type canvas_item;

uniform sampler2D u_day_tex : filter_linear, repeat_disable;
uniform sampler2D u_night_tex : filter_linear, repeat_disable;
uniform vec2 u_tilt = vec2(0.0, 0.0);
uniform vec2 u_pointer = vec2(0.5, 0.5);
uniform float u_time = 0.0;
uniform float u_is_gold = 0.0;
uniform float u_force_night = 0.0;

float sd_round_box(vec2 p, vec2 b, float r) {
	vec2 q = abs(p) - b + vec2(r);
	return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

vec3 holo_palette(float t) {
	float x = fract(t) * 4.0;
	vec3 pink = vec3(1.0, 0.31, 0.64);   // #FF4FA3
	vec3 gold = vec3(1.0, 0.85, 0.30);   // #FFD84D
	vec3 mint = vec3(0.31, 0.89, 0.76);  // #4FE3C1
	vec3 indi = vec3(0.42, 0.48, 1.0);   // #6C7BFF
	if (x < 1.0) return mix(pink, gold, x);
	if (x < 2.0) return mix(gold, mint, x - 1.0);
	if (x < 3.0) return mix(mint, indi, x - 2.0);
	return mix(indi, pink, x - 3.0);
}

float pass_sdf(vec2 lp, vec2 half_sz) {
	float base = sd_round_box(lp, half_sz, 0.026);
	// Top lanyard slot cutout
	vec2 slot_p = lp - vec2(0.0, -half_sz.y + 0.036);
	float slot = sd_round_box(slot_p, vec2(0.048, 0.011), 0.010);
	// Left & right tear-off stub notches near lower third
	float ny = lp.y - (half_sz.y * 0.34);
	float n_left = length(vec2((lp.x + half_sz.x) * 1.15, ny)) - 0.018;
	float n_right = length(vec2((lp.x - half_sz.x) * 1.15, ny)) - 0.018;
	float cut = min(slot, min(n_left, n_right));
	return max(base, -cut);
}

vec2 project_to_card(vec2 screen_p, vec2 tilt, vec2 half_sz, out float depth_fade) {
	// Intersect camera perspective ray from z = 2.15 with 3D-tilted plane
	vec3 ro = vec3(0.0, 0.0, 2.15);
	vec3 rd = normalize(vec3(screen_p.x, screen_p.y, -2.15));
	float ax = tilt.x * 0.56;
	float ay = -tilt.y * 0.44;
	vec3 n = normalize(vec3(-sin(ax), sin(ay), cos(ax) * cos(ay)));
	vec3 u_axis = normalize(cross(vec3(0.0, 1.0, 0.0), n));
	vec3 v_axis = cross(n, u_axis);
	float denom = dot(rd, n);
	float t = -dot(ro, n) / (abs(denom) > 0.05 ? denom : -1.0);
	vec3 hit = ro + rd * t;
	depth_fade = clamp(1.0 - hit.z * 0.25, 0.85, 1.15);
	return vec2(dot(hit, u_axis), dot(hit, v_axis)) / (half_sz * 2.0) + vec2(0.5);
}

void fragment() {
	vec2 half_sz = vec2(0.34, 0.455);
	vec2 sp = UV - vec2(0.5);

	float depth_fade = 1.0;
	vec2 cuv = project_to_card(sp, u_tilt, half_sz, depth_fade);
	vec2 lp = (cuv - vec2(0.5)) * (half_sz * 2.0);
	float d_card = pass_sdf(lp, half_sz);

	// Soft projected shadow opposite tilt
	vec2 sh_sp = sp - vec2(-u_tilt.x * 0.030, u_tilt.y * 0.026) - vec2(0.0, 0.020);
	float _dummy = 1.0;
	vec2 sh_cuv = project_to_card(sh_sp, u_tilt * 0.55, half_sz * 1.02, _dummy);
	vec2 sh_lp = (sh_cuv - vec2(0.5)) * (half_sz * 2.04);
	float d_shadow = pass_sdf(sh_lp, half_sz * 1.02);
	float shadow_a = smoothstep(0.065, -0.008, d_shadow) * 0.62;

	// Background ambient velvet vignette behind floating pass
	vec4 bg_col = vec4(0.0, 0.0, 0.0, shadow_a);

	if (d_card > 0.004) {
		COLOR = bg_col;
	} else {
		float aa = 1.0 - smoothstep(-0.0025, 0.0025, d_card);
		vec2 sample_uv = clamp(cuv, vec2(0.002), vec2(0.998));

		// Lenticular vertical stripe flip (steep left tilt OR Night toggle)
		float tilt_flip = smoothstep(-0.08, -0.52, u_tilt.x);
		float flip_prog = clamp(max(tilt_flip, u_force_night), 0.0, 1.0);
		float stripe = fract(sample_uv.x * 58.0);
		float saw = abs(stripe - 0.5) * 2.0;
		float night_mix = smoothstep(saw * 0.72 - 0.08, saw * 0.72 + 0.08, flip_prog * 0.92);
		if (flip_prog <= 0.005) night_mix = 0.0;
		if (flip_prog >= 0.995) night_mix = 1.0;

		vec3 day_rgb = texture(u_day_tex, sample_uv).rgb;
		vec3 night_rgb = texture(u_night_tex, sample_uv).rgb;
		vec3 card_rgb = mix(day_rgb, night_rgb, night_mix);

		// Subtle vertical lenticular ridge gloss during mid-flip
		float flip_band = flip_prog * (1.0 - flip_prog) * 4.0;
		card_rgb += holo_palette(sample_uv.x * 2.4 + u_tilt.x * 1.5 + stripe) * flip_band * 0.22;

		// Holographic foil zones: top-left chip, '26 badge, circular seal, and artwork border
		float chip_mask = 1.0 - smoothstep(-0.006, 0.008, sd_round_box(sample_uv - vec2(0.24, 0.084), vec2(0.165, 0.022), 0.01));
		float year_mask = 1.0 - smoothstep(-0.006, 0.010, sd_round_box(sample_uv - vec2(0.84, 0.578), vec2(0.10, 0.042), 0.012));
		float seal_d = length((sample_uv - vec2(0.845, 0.918)) * vec2(1.0, 1.5)) - 0.068;
		float seal_mask = 1.0 - smoothstep(-0.008, 0.006, seal_d);

		float art_outer = sd_round_box(sample_uv - vec2(0.50, 0.325), vec2(0.455, 0.195), 0.02);
		float art_inner = sd_round_box(sample_uv - vec2(0.50, 0.325), vec2(0.440, 0.184), 0.016);
		float frame_rim = (1.0 - smoothstep(-0.004, 0.004, art_outer)) * smoothstep(-0.004, 0.004, art_inner);

		float foil_phase = sample_uv.x * 1.35 - sample_uv.y * 0.95 + u_tilt.x * 1.45 + u_tilt.y * 0.85 + u_time * 0.10;
		vec3 foil_col = holo_palette(foil_phase);
		float foil_strength = 0.42 + u_is_gold * 0.18 + 0.25 * clamp(length(u_tilt), 0.0, 1.0);

		card_rgb = mix(card_rgb, foil_col, chip_mask * 0.36 * foil_strength);
		card_rgb = mix(card_rgb, mix(card_rgb, foil_col, 0.52), year_mask * 0.50);
		card_rgb = mix(card_rgb, foil_col * 1.08, seal_mask * 0.48);
		card_rgb += foil_col * frame_rim * (0.28 + u_is_gold * 0.25);

		// Diagonal specular light streak + rainbow fringe (boosted on rightward tilt)
		float diag = sample_uv.x * 0.78 - sample_uv.y * 0.54;
		float beam_pos = 0.18 + u_tilt.x * 0.58 - u_tilt.y * 0.26;
		float streak = exp(-pow((diag - beam_pos) * 7.8, 2.0));
		float tilt_boost = smoothstep(-0.18, 0.58, u_tilt.x) * 0.75 + 0.25;
		float fringe_l = exp(-pow((diag - (beam_pos - 0.032)) * 9.5, 2.0));
		float fringe_r = exp(-pow((diag - (beam_pos + 0.032)) * 9.5, 2.0));
		vec3 beam_rgb = vec3(1.0, 0.99, 0.96) * streak * 0.40
			+ holo_palette(foil_phase + 0.18) * fringe_l * 0.24
			+ holo_palette(foil_phase + 0.62) * fringe_r * 0.24;
		card_rgb += beam_rgb * tilt_boost;

		// Pixel-grid holographic glitter trailing the pointer (dimmed over metadata text zone)
		vec2 pgrid = floor(sample_uv * vec2(84.0, 126.0));
		vec2 pcell = (pgrid + vec2(0.5)) / vec2(84.0, 126.0);
		float rnd = hash12(pgrid);
		float ptr_dist = length((pcell - u_pointer) * vec2(1.0, 1.35));
		float ptr_glow = exp(-ptr_dist * 4.4);
		float wave = 0.5 + 0.5 * sin(rnd * 6.283 + u_tilt.x * 11.0 + u_tilt.y * 9.0 + u_time * 3.4);
		float spark_mask = step(0.86 - ptr_glow * 0.24 - u_is_gold * 0.04, rnd) * smoothstep(0.66, 0.98, wave);
		float text_quiet = 1.0 - smoothstep(0.56, 0.64, sample_uv.y) * (1.0 - smoothstep(0.80, 0.88, sample_uv.y)) * 0.72;
		float glitter_amt = spark_mask * (0.28 + ptr_glow * 0.95) * text_quiet;
		card_rgb += holo_palette(rnd * 3.7 + foil_phase) * glitter_amt * 0.82;

		// Crisp inner edge specular rim
		float edge_rim = smoothstep(-0.011, -0.001, d_card);
		vec3 rim_col = mix(vec3(0.92, 0.95, 1.0), foil_col, 0.45 + u_is_gold * 0.35);
		card_rgb = mix(card_rgb, rim_col, edge_rim * 0.55);

		// Subtle directional shading from 3D tilt
		card_rgb *= (0.94 + clamp(u_tilt.x * (0.5 - sample_uv.x) * 0.14 - u_tilt.y * (0.5 - sample_uv.y) * 0.10, -0.10, 0.12)) * depth_fade;

		vec3 out_rgb = mix(bg_col.rgb, clamp(card_rgb, 0.0, 1.0), aa);
		float out_a = max(bg_col.a, aa);
		COLOR = vec4(out_rgb, out_a);
	}
}
