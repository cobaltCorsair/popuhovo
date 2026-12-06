shader_type canvas_item;

// Gentle whole-pixel shimmering & lapping effect for bog water overlays.
uniform float speed = 2.0;

void fragment() {
	vec2 tex_size = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 px = floor(UV * tex_size);
	float q_time = floor(TIME * speed);
	float row_shift = mod(floor((px.y + q_time) / 3.0), 2.0) * 1.0;
	vec2 shifted_uv = clamp((px + vec2(row_shift, 0.0) + 0.5) / tex_size, vec2(0.0), vec2(1.0));
	COLOR = texture(TEXTURE, shifted_uv) * COLOR;
}
