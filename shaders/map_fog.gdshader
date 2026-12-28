shader_type canvas_item;

uniform int u_reveal_count = 0;
uniform vec4 u_reveals[32];
uniform float u_aspect = 1.44;
uniform float u_time = 0.0;
uniform float u_all_revealed = 0.0;

float cloud_wave(vec2 p) {
	float v = 0.0;
	v += 0.45 * sin(p.x * 2.1 + u_time * 0.14) * cos(p.y * 1.9 - u_time * 0.11);
	v += 0.30 * sin((p.x * 1.7 + p.y * 2.4) - u_time * 0.18);
	v += 0.18 * cos((p.x * 4.2 - p.y * 3.1) + u_time * 0.09);
	v += 0.07 * sin(p.x * 7.8 + p.y * 6.5);
	return v * 0.5 + 0.5;
}

void fragment() {
	if (u_all_revealed > 0.5) {
		COLOR = vec4(0.0);
	} else {
		vec2 p = vec2(UV.x * u_aspect, UV.y);
		float n1 = cloud_wave(p * 3.6);
		float n2 = cloud_wave(p * 7.1 + vec2(3.7, 1.9));
		float wobble = (n1 * 0.65 + n2 * 0.35 - 0.5);

		float clear_factor = 0.0;
		for (int i = 0; i < 32; i++) {
			if (i >= u_reveal_count) {
				break;
			}
			vec4 rev = u_reveals[i];
			vec2 delta = vec2((UV.x - rev.x) * u_aspect, UV.y - rev.y);
			float d = length(delta) + wobble * 0.036;
			float r = max(0.01, rev.z);
			float feather = max(0.02, rev.w);
			float c = 1.0 - smoothstep(r - feather, r + feather, d);
			clear_factor = max(clear_factor, c);
		}

		// Warm storybook parchment clouds + soft sepia ink-wash clearing rim
		vec3 base_cloud = vec3(0.918, 0.863, 0.753);   // #EADCC0
		vec3 puff_cloud = vec3(0.875, 0.800, 0.659);   // #DFCCA8
		vec3 edge_tint  = vec3(0.773, 0.655, 0.463);   // #C5A776
		float puff_mix = smoothstep(0.25, 0.82, n1 * 0.7 + n2 * 0.3);
		vec3 fog_col = mix(base_cloud, puff_cloud, puff_mix * 0.65);

		// Subtle sepia ink-wash along cloud boundary
		float rim = smoothstep(0.15, 0.42, clear_factor) * (1.0 - smoothstep(0.42, 0.72, clear_factor));
		fog_col = mix(fog_col, edge_tint, rim * 0.58);

		float fog_alpha = clamp((1.0 - clear_factor) * (0.86 + 0.06 * puff_mix), 0.0, 0.92);
		COLOR = vec4(fog_col, fog_alpha);
	}
}
