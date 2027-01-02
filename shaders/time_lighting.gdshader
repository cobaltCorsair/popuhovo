shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;

uniform float u_night_mix : hint_range(0.0, 1.0) = 0.0;
uniform float u_dusk_mix : hint_range(0.0, 1.0) = 0.0;
uniform float u_wipe_progress : hint_range(0.0, 1.0) = 0.0;
uniform vec2 u_virtual_res = vec2(320.0, 180.0);

const int MAX_LIGHTS = 32;

// Dynamic lights: xy = virtual pixel pos, z = radius (px), w = intensity (0..1)
uniform int u_light_count = 6;
uniform vec4 u_light_pos_rad[32];
uniform vec4 u_light_col[32];

float bayer4x4(vec2 p) {
	int x = int(mod(p.x, 4.0));
	int y = int(mod(p.y, 4.0));
	int idx = x + y * 4;
	// Normalized 4x4 ordered Bayer threshold matrix (0..15)/16
	if (idx == 0) return 0.0 / 16.0;
	if (idx == 1) return 8.0 / 16.0;
	if (idx == 2) return 2.0 / 16.0;
	if (idx == 3) return 10.0 / 16.0;
	if (idx == 4) return 12.0 / 16.0;
	if (idx == 5) return 4.0 / 16.0;
	if (idx == 6) return 14.0 / 16.0;
	if (idx == 7) return 6.0 / 16.0;
	if (idx == 8) return 3.0 / 16.0;
	if (idx == 9) return 11.0 / 16.0;
	if (idx == 10) return 1.0 / 16.0;
	if (idx == 11) return 9.0 / 16.0;
	if (idx == 12) return 15.0 / 16.0;
	if (idx == 13) return 7.0 / 16.0;
	if (idx == 14) return 13.0 / 16.0;
	return 5.0 / 16.0;
}

vec3 grade_dusk(vec3 c) {
	float lum = dot(c, vec3(0.299, 0.587, 0.114));
	vec3 shadow_tint = vec3(0.28, 0.22, 0.36);
	vec3 hi_tint = vec3(1.06, 0.89, 0.74);
	return mix(c * mix(shadow_tint * 2.1, hi_tint, smoothstep(0.15, 0.85, lum)), c * hi_tint, 0.35);
}

vec3 grade_night(vec3 c) {
	float lum = dot(c, vec3(0.299, 0.587, 0.114));
	// Shadows shift into fairy-tale indigo-blue; bright glowing pixels stay lively
	vec3 shadow_indigo = vec3(0.10, 0.14, 0.30);
	vec3 mid_cool = vec3(0.32, 0.42, 0.66);
	vec3 graded = c * mix(shadow_indigo * 2.2, mid_cool, smoothstep(0.12, 0.88, lum));
	// Preserve warm/icy emissive highlights slightly
	graded = mix(graded, c * vec3(0.88, 0.92, 1.05), smoothstep(0.82, 0.99, lum) * 0.45);
	return graded;
}

void fragment() {
	vec2 v_coord = SCREEN_UV * u_virtual_res;
	vec2 v_pix = floor(v_coord);
	vec3 base_col = texture(screen_texture, SCREEN_UV).rgb;
	float threshold = bayer4x4(v_pix);

	// Apply LUT-style hue-shifted time-of-day grading
	vec3 graded = base_col;
	if (u_dusk_mix > 0.001) {
		graded = mix(graded, grade_dusk(base_col), u_dusk_mix);
	}
	if (u_night_mix > 0.001) {
		graded = mix(graded, grade_night(base_col), u_night_mix);
	}

	// Smooth organic radial light falloff accumulated via screen blend
	float total_light = 0.0;
	float tint_weight = 0.0;
	vec3 light_tint = vec3(0.0);
	float light_strength_env = max(u_night_mix, u_dusk_mix * 0.6);

	if (light_strength_env > 0.02) {
		for (int i = 0; i < MAX_LIGHTS; i++) {
			if (i >= u_light_count) {
				break;
			}
			vec4 lp = u_light_pos_rad[i];
			if (lp.z <= 0.5 || lp.w <= 0.01) {
				continue;
			}
			vec2 d = v_coord - lp.xy;
			float r = lp.z;
			float d2 = dot(d, d);
			if (d2 >= r * r) {
				continue;
			}
			float dist = sqrt(d2);
			float t = clamp(dist / r, 0.0, 1.0);
			float s = smoothstep(1.0, 0.0, t);
			float falloff = mix(s * s, s, 0.24);
			float contrib = clamp(falloff * lp.w * light_strength_env, 0.0, 1.0);
			if (contrib > 0.0005) {
				total_light = 1.0 - (1.0 - total_light) * (1.0 - contrib);
				light_tint += u_light_col[i].rgb * contrib;
				tint_weight += contrib;
			}
		}
	}

	vec3 final_col = graded;
	if (total_light > 0.001) {
		vec3 norm_tint = light_tint / max(tint_weight, 0.001);
		vec3 lit_target = base_col * mix(vec3(1.0), norm_tint * 1.18, 0.42);
		final_col = mix(graded, lit_target, clamp(total_light, 0.0, 1.0));
		// Soft warm atmospheric glow near light cores
		final_col += norm_tint * (total_light * total_light) * 0.14 * light_strength_env;
	}

	// Optional Bayer-dithered transition pulse (e.g. when toggling time or washing a Trepuh)
	if (u_wipe_progress > 0.001) {
		float pulse = (u_wipe_progress > threshold) ? 0.35 : 0.0;
		final_col = mix(final_col, vec3(0.86, 0.94, 1.0), pulse * sin(u_wipe_progress * 3.14159));
	}

	COLOR = vec4(final_col, 1.0);
}
