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

float sd_round_box_4r(vec2 p, vec2 b, vec4 r) {
	r.xy = (p.x > 0.0) ? r.xy : r.zw;
	r.x  = (p.y > 0.0) ? r.y  : r.x;
	vec2 q = abs(p) - b + r.x;
	return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r.x;
}

float smin(float a, float b, float k) {
	float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0);
	return mix(b, a, h) - k * h * (1.0 - h);
}

float smax(float a, float b, float k) {
	return -smin(-a, -b, k);
}

float card_outer_sdf_px(vec2 cp) {
	// Fairytale royal charter silhouette in 320x480 card-pixel space (origin at center)
	float d = sd_round_box(cp - vec2(0.0, -4.0), vec2(150.0, 210.0), 8.0);
	// Top royal crown-arch dome rising cleanly to y = 3
	float d_top = sd_round_box(cp - vec2(0.0, -193.0), vec2(56.0, 44.0), 40.0);
	d = smin(d, d_top, 16.0);
	// Bottom royal seal boss cradling the wax / crystal seal
	float d_bot = length(cp - vec2(0.0, 195.0)) - 40.0;
	d = smin(d, d_bot, 15.0);
	// Four antique concave bookplate corners + twin waist ticket notches
	vec2 ap = vec2(abs(cp.x), cp.y);
	float c_top = length(ap - vec2(150.0, -214.0)) - 20.0;
	float c_bot = length(ap - vec2(150.0, 206.0)) - 20.0;
	d = smax(d, -c_top, 3.5);
	d = smax(d, -c_bot, 3.5);
	float c_waist = length(ap - vec2(150.0, 18.0)) - 11.5;
	d = smax(d, -c_waist, 3.0);
	return d;
}

float card_eyelet_sdf_px(vec2 cp) {
	return sd_round_box(cp - vec2(0.0, -221.0), vec2(15.0, 3.4), 3.4);
}

float card_sdf_px(vec2 cp) {
	return max(card_outer_sdf_px(cp), -card_eyelet_sdf_px(cp));
}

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
	vec3 rose   = vec3(1.000, 0.243, 0.616); // #FF3E9D hot rose
	vec3 gold   = vec3(1.000, 0.851, 0.239); // #FFD93D vivid gold
	vec3 mint   = vec3(0.180, 0.902, 0.773); // #2EE6C5 radiant mint
	vec3 cobalt = vec3(0.369, 0.482, 1.000); // #5E7BFF bright cobalt
	vec3 violet = vec3(0.702, 0.420, 1.000); // #B36BFF violet prism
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
	float foil_mask, float is_gold, float foil_phase, float tw_speed,
	float center_in, float center_out, float halo_decay, float halo_w, float center_w, float white_mix
) {
	vec2 cell_id = floor(uv * grid);
	vec2 cell_uv = fract(uv * grid) - vec2(0.5);
	vec2 cell_pos = (cell_id + vec2(0.5)) / grid;
	float rnd = hash12(cell_id + seed_off);
	float pd = length((cell_pos - ptr) * vec2(1.0, 1.5));
	float cloud = exp(-pd * cloud_decay);
	float tw = 0.5 + 0.5 * sin(rnd * 6.28318 + tilt.x * 12.5 + tilt.y * 9.8 + time_val * tw_speed);
	float mask = step(base_thresh - cloud * cloud_thresh_gain - foil_mask * 0.07 - is_gold * 0.035, rnd) * smoothstep(tw_min, 0.98, tw);
	float box = max(abs(cell_uv.x), abs(cell_uv.y));
	float center = 1.0 - smoothstep(center_in, center_out, box);
	float halo = exp(-dot(cell_uv, cell_uv) * halo_decay);
	vec3 spark_col = holo_palette(rnd * 4.7 + foil_phase + seed_off.x * 0.01);
	return (spark_col * halo * halo_w + mix(spark_col, vec3(1.0), white_mix) * center * center_w) * mask * (0.16 + cloud * 1.10);
}

float pass_sdf(vec2 lp, vec2 half_sz) {
	vec2 cp = (lp / half_sz) * vec2(160.0, 240.0);
	return card_sdf_px(cp);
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
	vec2 half_sz = vec2(0.335, 0.445);
	vec2 sp = UV - vec2(0.5);

	float depth_fade = 1.0;
	vec2 cuv = project_to_card(sp, u_tilt, half_sz, depth_fade);
	vec2 cp = (cuv - vec2(0.5)) * vec2(320.0, 480.0);
	float d_outer_px = card_outer_sdf_px(cp);
	float d_eyelet_px = card_eyelet_sdf_px(cp);
	float d_card_px = max(d_outer_px, -d_eyelet_px);

	// Soft projected shadow opposite tilt + deep #0e0a08 stage contrast halo
	vec2 sh_sp = sp - vec2(-u_tilt.x * 0.032, u_tilt.y * 0.028) - vec2(0.0, 0.022);
	float _dummy = 1.0;
	vec2 sh_cuv = project_to_card(sh_sp, u_tilt * 0.55, half_sz * 1.02, _dummy);
	vec2 sh_cp = (sh_cuv - vec2(0.5)) * vec2(320.0, 480.0);
	float d_shadow_px = card_sdf_px(sh_cp);
	float shadow_a = smoothstep(30.0, -4.0, d_shadow_px) * 0.74;
	float stage_pool = (1.0 - smoothstep(0.20, 0.49, length(sp * vec2(1.05, 0.96)))) * 0.68;
	vec3 stage_dark = vec3(0.055, 0.039, 0.031) * (1.0 - shadow_a * 0.72); // #0e0a08 + deep shadow
	float card_halo = exp(-max(d_card_px, 0.0) * 0.12) * 0.16;
	vec3 halo_tint = holo_palette(u_tilt.x * 0.65 - sp.y * 0.8 + u_time * 0.08);
	vec4 bg_col = vec4(mix(stage_dark, halo_tint * 0.55, card_halo), max(shadow_a, stage_pool));

	if (d_card_px > 2.0) {
		COLOR = bg_col;
	} else {
		float aa = 1.0 - smoothstep(-1.1, 1.1, d_card_px);
		vec2 sample_uv = clamp(cuv, vec2(0.002), vec2(0.998));

		// Smooth diagonal lenticular transition (steep left tilt OR Night toggle, zero horizontal stripes)
		float tilt_flip = smoothstep(-0.26, -0.70, u_tilt.x);
		float flip_prog = clamp(max(tilt_flip, u_force_night), 0.0, 1.0);
		float wave_coord = sample_uv.x * 0.78 + sample_uv.y * 0.22 + sin(sample_uv.y * 6.5 + u_time * 1.4) * 0.020;
		float sweep_pos = mix(-0.18, 1.18, flip_prog);
		float night_mix = 1.0 - smoothstep(sweep_pos - 0.13, sweep_pos + 0.13, wave_coord);
		if (flip_prog <= 0.005) night_mix = 0.0;
		if (flip_prog >= 0.995) night_mix = 1.0;

		vec3 day_rgb = texture(u_day_tex, sample_uv).rgb;
		vec3 night_rgb = texture(u_night_tex, sample_uv).rgb;
		vec3 card_rgb = mix(day_rgb, night_rgb, night_mix);

		// Sculpted inner vignette, carved oak border, double filigree & eyelet grommet tracing pass SDF
		float edge_vig = smoothstep(-22.0, -8.5, d_outer_px) * (1.0 - smoothstep(-9.0, -7.5, d_outer_px));
		vec3 vig_col = mix(vec3(0.86, 0.76, 0.57), vec3(0.027, 0.047, 0.071), night_mix);
		card_rgb = mix(card_rgb, vig_col, edge_vig * 0.55);

		float oak_mask = smoothstep(-9.0, -8.0, d_outer_px) * (1.0 - smoothstep(-0.2, 0.8, d_outer_px));
		if (oak_mask > 0.001) {
			vec3 day_bark_out = vec3(0.271, 0.145, 0.067); // #452511
			vec3 day_bark_mid = vec3(0.435, 0.259, 0.125); // #6f4220
			vec3 day_bark_in  = vec3(0.569, 0.365, 0.196); // #915d32
			vec3 ngt_bark_out = vec3(0.047, 0.086, 0.118); // #0c161e
			vec3 ngt_bark_mid = vec3(0.114, 0.188, 0.235); // #1d303c
			vec3 ngt_bark_in  = vec3(0.173, 0.286, 0.341); // #2c4957
			float band_mid = smoothstep(-6.3, -5.7, d_outer_px);
			float band_out = smoothstep(-3.3, -2.7, d_outer_px);
			vec3 bark_day = mix(mix(day_bark_in, day_bark_mid, band_mid), day_bark_out, band_out);
			vec3 bark_ngt = mix(mix(ngt_bark_in, ngt_bark_mid, band_mid), ngt_bark_out, band_out);
			vec3 bark_col = mix(bark_day, bark_ngt, night_mix);
			float grain = sin(cp.x * 0.42 + cp.y * 0.28) * 0.06 + (hash12(floor(cp * 0.5)) - 0.5) * 0.06;
			bark_col = clamp(bark_col + vec3(grain * 0.7, grain * 0.5, grain * 0.35), 0.0, 1.0);
			card_rgb = mix(card_rgb, bark_col, oak_mask);
		}

		float fil_clear = smoothstep(3.0, 5.0, d_eyelet_px);
		float fil_line1 = (1.0 - smoothstep(0.65, 1.25, abs(d_outer_px + 11.4))) * fil_clear;
		float fil_line2 = (1.0 - smoothstep(0.45, 0.95, abs(d_outer_px + 14.7))) * fil_clear;
		vec3 day_fil_m = mix(vec3(0.788, 0.592, 0.220), vec3(0.847, 0.643, 0.180), u_is_gold);
		vec3 day_fil_h = mix(vec3(0.961, 0.863, 0.510), vec3(1.000, 0.910, 0.533), u_is_gold);
		vec3 ngt_fil_m = mix(vec3(0.290, 0.847, 0.706), vec3(0.847, 0.698, 0.298), u_is_gold);
		vec3 ngt_fil_h = mix(vec3(0.608, 0.969, 0.878), vec3(1.000, 0.902, 0.541), u_is_gold);
		vec3 fil_main_c = mix(day_fil_m, ngt_fil_m, night_mix);
		vec3 fil_hi_c = mix(day_fil_h, ngt_fil_h, night_mix);
		card_rgb = mix(card_rgb, fil_main_c, fil_line1);
		card_rgb = mix(card_rgb, fil_hi_c, fil_line2);

		// Metallic grommet around top ribbon eyelet hole
		float grommet_rim = smoothstep(0.4, 1.0, d_eyelet_px) * (1.0 - smoothstep(2.2, 3.0, d_eyelet_px));
		float grommet_dark = smoothstep(-0.3, 0.2, d_eyelet_px) * (1.0 - smoothstep(0.6, 1.2, d_eyelet_px));
		vec3 grommet_col = mix(fil_hi_c, vec3(0.32, 0.22, 0.10), grommet_dark * 0.65);
		card_rgb = mix(card_rgb, grommet_col, clamp(grommet_rim + grommet_dark * 0.7, 0.0, 1.0));

		// Fine micro-glimmer diffraction veil gliding strictly along the flip transition front
		float flip_band = flip_prog * (1.0 - flip_prog) * 4.0;
		float front_glow = gaussian(wave_coord - sweep_pos, 11.5) * flip_band;
		float front_fringe = gaussian(wave_coord - (sweep_pos + 0.030), 14.0) * flip_band;
		float front_micro_rnd = hash12(floor(sample_uv * vec2(90.0, 135.0)));
		float front_micro = step(0.62, front_micro_rnd) * front_glow;
		vec3 veil_col = holo_palette(sample_uv.y * 1.4 + u_tilt.x * 1.2 + u_time * 0.2);
		card_rgb = mix(card_rgb, veil_col * 0.94 + vec3(0.10), front_glow * 0.44);
		card_rgb += holo_palette(sample_uv.y * 1.4 + 0.35 + u_tilt.x) * front_fringe * 0.22;
		card_rgb += mix(veil_col, vec3(1.0), 0.45) * front_micro * 0.34;

		// Selective hot-stamped metallic foil masks aligned to sculpted 320x480 silhouette
		float border_foil = oak_mask;
		float filigree_rim = clamp(max(fil_line1, fil_line2 * 0.85) + grommet_rim, 0.0, 1.0);

		float crest_d = length(cp - vec2(0.0, -202.0)) - 14.0;
		float crest_mask = 1.0 - smoothstep(-2.2, 2.0, crest_d);

		float d_art = sd_round_box_4r(cp - vec2(0.0, -89.0), vec2(134.0, 83.0), vec4(32.0, 10.0, 32.0, 10.0));
		float frame_rim = smoothstep(-4.5, -2.0, d_art) * (1.0 - smoothstep(0.5, 2.5, d_art));

		float seal_d = length(cp - vec2(0.0, 194.0)) - 23.0;
		float seal_mask = 1.0 - smoothstep(-2.5, 2.0, seal_d);

		float any_foil_mask = clamp(max(max(border_foil, filigree_rim), max(max(crest_mask, frame_rim), seal_mask)), 0.0, 1.0);

		float foil_phase = sample_uv.x * 1.45 - sample_uv.y * 0.98 + u_tilt.x * 1.55 + u_tilt.y * 0.90 + u_time * 0.10;
		vec3 foil_col = holo_palette(foil_phase);
		vec3 foil_col_shift = holo_palette(foil_phase + 0.28);

		// Fine diagonal brushed metallic diffraction modulation ONLY inside stamped foil masks
		float brush_coord = sample_uv.x * 190.0 - sample_uv.y * 125.0;
		float brushed = 0.80 + 0.20 * sin(brush_coord + u_tilt.x * 14.0 - u_tilt.y * 8.0);
		float brushed_fine = 0.88 + 0.12 * sin(brush_coord * 2.15 - u_tilt.y * 11.0);
		float foil_brush = mix(1.0, brushed * brushed_fine, any_foil_mask);

		float diag = sample_uv.x * 0.78 - sample_uv.y * 0.54;
		float beam_pos = 0.16 + u_tilt.x * 0.62 - u_tilt.y * 0.24;
		float foil_flash = gaussian(diag - beam_pos, 4.2);
		float tilt_mag = clamp(length(u_tilt), 0.0, 1.0);
		float foil_strength = 0.52 + u_is_gold * 0.22 + 0.34 * tilt_mag + foil_flash * 0.45;
		vec3 chrome_foil = mix(foil_col, mix(foil_col_shift, vec3(1.0, 0.98, 0.92), 0.48), foil_flash * 0.65) * foil_brush;

		card_rgb += chrome_foil * border_foil * (0.28 * foil_strength);
		card_rgb += mix(chrome_foil, vec3(1.0, 0.98, 0.90), 0.32) * filigree_rim * (0.36 * foil_strength);
		card_rgb = mix(card_rgb, max(card_rgb, chrome_foil * 1.05), crest_mask * 0.46 * clamp(foil_strength, 0.0, 1.15));
		card_rgb += mix(chrome_foil, vec3(1.0, 0.97, 0.88), 0.25) * frame_rim * (0.50 + u_is_gold * 0.28 + foil_flash * 0.35);
		card_rgb = mix(card_rgb, max(card_rgb * 0.82 + chrome_foil * 0.42, chrome_foil * 0.95), seal_mask * (0.56 + foil_flash * 0.20));

		// Crisp micro-prism diagonal specular beam (hot white core + tight dispersion fringes)
		float core_narrow = gaussian(diag - beam_pos, 19.0);
		float core_hot = pow(gaussian(diag - beam_pos, 34.0), 1.35);
		float fringe_rose = gaussian(diag - (beam_pos - 0.030), 21.0);
		float fringe_gold = gaussian(diag - (beam_pos - 0.015), 24.0);
		float fringe_mint = gaussian(diag - (beam_pos + 0.015), 24.0);
		float fringe_cobalt = gaussian(diag - (beam_pos + 0.030), 21.0);

		vec3 edge_warm_a = mix(vec3(1.000, 0.243, 0.616), holo_palette(foil_phase + 0.08), 0.35);
		vec3 edge_warm_b = mix(vec3(1.000, 0.851, 0.239), holo_palette(foil_phase + 0.22), 0.35);
		vec3 edge_cool_a = mix(vec3(0.180, 0.902, 0.773), holo_palette(foil_phase + 0.50), 0.35);
		vec3 edge_cool_b = mix(vec3(0.369, 0.482, 1.000), holo_palette(foil_phase + 0.72), 0.35);

		float tilt_boost = smoothstep(-0.24, 0.52, u_tilt.x) * 0.85 + 0.22;
		// Keep ledger text readable while letting diorama art, frames, crest, and seal gleam brightly
		float text_zone = smoothstep(0.06, 0.12, sample_uv.x) * (1.0 - smoothstep(0.88, 0.94, sample_uv.x))
			* smoothstep(0.48, 0.52, sample_uv.y) * (1.0 - smoothstep(0.83, 0.87, sample_uv.y));
		float beam_zone_gain = mix(1.08, 0.24, text_zone) + any_foil_mask * 0.42;

		vec3 beam_rgb = vec3(1.0, 0.995, 0.975) * (core_narrow * 0.34 + core_hot * 0.54)
			+ edge_warm_a * fringe_rose * 0.34
			+ edge_warm_b * fringe_gold * 0.28
			+ edge_cool_a * fringe_mint * 0.28
			+ edge_cool_b * fringe_cobalt * 0.34;
		card_rgb += beam_rgb * tilt_boost * beam_zone_gain;

		// Subtle soft glassy radial glare spot tracking u_pointer
		float ptr_dist = length((sample_uv - u_pointer) * vec2(1.0, 1.5));
		float ptr_glass = gaussian(ptr_dist, 3.6);
		float ptr_glass_core = gaussian(ptr_dist, 7.2);
		float ptr_quiet = mix(1.0, 0.38, text_zone);
		vec3 ptr_glare_col = mix(vec3(1.0, 0.99, 0.96), holo_palette(foil_phase + ptr_dist * 1.6), 0.32);
		card_rgb += ptr_glare_col * (ptr_glass * 0.10 + ptr_glass_core * 0.12) * ptr_quiet;

		// Dense multi-scale pixel glitter cloud trailing u_pointer (90x135 fine + 45x68 hero glints)
		float text_quiet = 1.0 - text_zone * 0.88;
		vec3 glitter_fine = eval_glitter(
			sample_uv, vec2(90.0, 135.0), vec2(0.0), u_pointer, u_tilt, u_time,
			5.0, 0.925, 0.44, 0.56, any_foil_mask, u_is_gold, foil_phase, 3.8,
			0.18, 0.30, 9.5, 0.52, 0.75, 0.72
		);
		vec3 glitter_hero = eval_glitter(
			sample_uv, vec2(45.0, 68.0), vec2(73.1, 19.7), u_pointer, u_tilt * vec2(-0.92, 0.95), u_time,
			4.0, 0.955, 0.24, 0.68, any_foil_mask, u_is_gold, foil_phase + 0.4, 2.9,
			0.15, 0.27, 7.2, 0.68, 0.95, 0.82
		);
		card_rgb += (glitter_fine + glitter_hero) * text_quiet;

		// Crisp bright prismatic specular rim catching the sculpted perimeter & eyelet via SDF normal
		float edge_rim = smoothstep(-5.0, -0.3, d_card_px);
		vec2 edge_grad = vec2(
			card_sdf_px(cp + vec2(1.0, 0.0)) - card_sdf_px(cp - vec2(1.0, 0.0)),
			card_sdf_px(cp + vec2(0.0, 1.0)) - card_sdf_px(cp - vec2(0.0, 1.0))
		);
		vec2 rim_dir = normalize(edge_grad + vec2(0.0001));
		vec2 light_dir = normalize(vec2(u_tilt.x, -u_tilt.y) + vec2(0.35, -0.45));
		float rim_catch = 0.58 + 0.42 * clamp(dot(rim_dir, light_dir), -1.0, 1.0);
		vec3 rim_col = mix(vec3(1.0, 0.99, 0.97), foil_col * 1.18, 0.54 + u_is_gold * 0.26);
		card_rgb = mix(card_rgb, rim_col, edge_rim * (0.46 + 0.36 * rim_catch));

		// Subtle directional shading from 3D tilt
		card_rgb *= (0.95 + clamp(u_tilt.x * (0.5 - sample_uv.x) * 0.14 - u_tilt.y * (0.5 - sample_uv.y) * 0.10, -0.10, 0.12)) * depth_fade;

		vec3 out_rgb = mix(bg_col.rgb, clamp(card_rgb, 0.0, 1.0), aa);
		float out_a = max(bg_col.a, aa);
		COLOR = vec4(out_rgb, out_a);
	}
}
