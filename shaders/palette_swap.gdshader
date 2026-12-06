shader_type canvas_item;

// Target palette colors supplied per Popushok from data/popushki.json
uniform vec4 u_outline : source_color = vec4(0.357, 0.412, 0.510, 1.0);
uniform vec4 u_fur_hi : source_color = vec4(1.000, 0.992, 0.973, 1.0);
uniform vec4 u_fur_mid : source_color = vec4(0.945, 0.957, 0.980, 1.0);
uniform vec4 u_fur_sh : source_color = vec4(0.804, 0.863, 0.933, 1.0);
uniform vec4 u_ear_in : source_color = vec4(0.965, 0.769, 0.757, 1.0);
uniform vec4 u_blush : source_color = vec4(0.988, 0.808, 0.831, 1.0);
uniform vec4 u_eye_dk : source_color = vec4(0.110, 0.196, 0.329, 1.0);
uniform vec4 u_eye_mid : source_color = vec4(0.227, 0.525, 0.800, 1.0);
uniform vec4 u_eye_lt : source_color = vec4(0.573, 0.839, 0.988, 1.0);
uniform vec4 u_nose : source_color = vec4(0.933, 0.596, 0.627, 1.0);
uniform vec4 u_mouth : source_color = vec4(0.478, 0.424, 0.494, 1.0);
uniform vec4 u_wing_lt : source_color = vec4(0.871, 0.957, 1.000, 1.0);
uniform vec4 u_wing_md : source_color = vec4(0.612, 0.816, 0.957, 1.0);
uniform vec4 u_wing_ol : source_color = vec4(0.376, 0.573, 0.761, 1.0);
uniform vec4 u_sparkle_1 : source_color = vec4(1.000, 1.000, 1.000, 1.0);
uniform vec4 u_sparkle_2 : source_color = vec4(0.635, 0.886, 1.000, 1.0);

varying vec4 v_modulate;

void vertex() {
	v_modulate = COLOR;
}

bool match_key(vec3 c, vec3 k) {
	return distance(c, k) < 0.025;
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	if (tex.a < 0.01) {
		COLOR = vec4(0.0);
	} else {
		vec3 rgb = tex.rgb;
		vec4 out_col = tex;

		// Semantic key colors from tools/build_sprites.py (normalized 0..1)
		if (match_key(rgb, vec3(40.0, 40.0, 60.0) / 255.0)) {
			out_col = u_outline;
		} else if (match_key(rgb, vec3(250.0, 250.0, 250.0) / 255.0)) {
			out_col = u_fur_hi;
		} else if (match_key(rgb, vec3(220.0, 220.0, 230.0) / 255.0)) {
			out_col = u_fur_mid;
		} else if (match_key(rgb, vec3(175.0, 185.0, 210.0) / 255.0)) {
			out_col = u_fur_sh;
		} else if (match_key(rgb, vec3(245.0, 175.0, 175.0) / 255.0)) {
			out_col = u_ear_in;
		} else if (match_key(rgb, vec3(255.0, 150.0, 170.0) / 255.0)) {
			out_col = u_blush;
		} else if (match_key(rgb, vec3(25.0, 35.0, 70.0) / 255.0)) {
			out_col = u_eye_dk;
		} else if (match_key(rgb, vec3(50.0, 130.0, 210.0) / 255.0)) {
			out_col = u_eye_mid;
		} else if (match_key(rgb, vec3(130.0, 215.0, 255.0) / 255.0)) {
			out_col = u_eye_lt;
		} else if (match_key(rgb, vec3(235.0, 115.0, 135.0) / 255.0)) {
			out_col = u_nose;
		} else if (match_key(rgb, vec3(125.0, 95.0, 120.0) / 255.0)) {
			out_col = u_mouth;
		} else if (match_key(rgb, vec3(200.0, 240.0, 255.0) / 255.0)) {
			out_col = u_wing_lt;
		} else if (match_key(rgb, vec3(140.0, 195.0, 240.0) / 255.0)) {
			out_col = u_wing_md;
		} else if (match_key(rgb, vec3(80.0, 130.0, 185.0) / 255.0)) {
			out_col = u_wing_ol;
		} else if (match_key(rgb, vec3(255.0, 255.0, 120.0) / 255.0)) {
			out_col = u_sparkle_1;
		} else if (match_key(rgb, vec3(120.0, 245.0, 255.0) / 255.0)) {
			out_col = u_sparkle_2;
		}

		COLOR = vec4(out_col.rgb, tex.a * out_col.a) * v_modulate;
	}
}
