shader_type canvas_item;

// Travelling-wave quantized foliage animation:
// - Trunks (VERTEX.y >= -4.0) stay fixed
// - Leaf canopy steps at ~9 poses/sec with downwind phase delay & calm pauses between gusts
uniform float speed = 4.2;
uniform float strength = 1.8;
uniform float phase_offset = 0.0;

void vertex() {
	if (VERTEX.y < -4.0) {
		float q_time = floor(TIME * 9.0) / 9.0;
		float gust = pow(max(0.0, sin(q_time * 0.85 + phase_offset * 0.25)), 2.0);
		float wave = sin(q_time * speed - phase_offset * 0.65);
		float height_factor = clamp((-VERTEX.y - 4.0) / 22.0, 0.0, 1.0);
		float offset_px = round(wave * (0.45 + gust * strength) * height_factor);
		VERTEX.x += offset_px;
	}
}
