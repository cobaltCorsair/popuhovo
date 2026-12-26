class_name SparkleFx
extends RefCounted

## Unified 16-bit luminous sparkle, snowflake, firefly orb, ember, petal, and soft steam
## particle styling library. Replaces untextured square CPUParticles2D dots across the game
## with crisp pixel-art sprites, smooth twinkle alpha ramps, scale envelopes, and glow blend.

const TEX_STAR: Texture2D = preload("res://assets/original/fx/fx_sparkle_star.png")
const TEX_CROSS: Texture2D = preload("res://assets/original/fx/fx_sparkle_cross.png")
const TEX_GLINT: Texture2D = preload("res://assets/original/fx/fx_glint_diamond.png")
const TEX_SNOWFLAKE: Texture2D = preload("res://assets/original/fx/fx_snowflake.png")
const TEX_ORB: Texture2D = preload("res://assets/original/fx/fx_glow_orb.png")
const TEX_STEAM: Texture2D = preload("res://assets/original/fx/fx_steam_puff.png")
const TEX_PETAL: Texture2D = preload("res://assets/original/fx/fx_petal.png")
const TEX_EMBER: Texture2D = preload("res://assets/original/fx/fx_ember.png")

static var _ramp_twinkle: Gradient = null
static var _ramp_soft: Gradient = null
static var _ramp_burst: Gradient = null
static var _curve_twinkle: Curve = null
static var _curve_steady: Curve = null
static var _curve_steam: Curve = null
static var _add_mat: CanvasItemMaterial = null


static func get_texture(kind: String) -> Texture2D:
	match kind:
		"star", "sparkle_big", "twinkle":
			return TEX_STAR
		"sparkle", "cross", "glint_star":
			return TEX_CROSS
		"glint", "mote", "pollen", "dust":
			return TEX_GLINT
		"snow", "snowflake", "frost":
			return TEX_SNOWFLAKE
		"orb", "firefly", "wisp", "bubble", "aura":
			return TEX_ORB
		"steam", "mist", "smoke":
			return TEX_STEAM
		"petal", "leaf":
			return TEX_PETAL
		"ember", "fire":
			return TEX_EMBER
		_:
			return TEX_CROSS


static func get_additive_material() -> CanvasItemMaterial:
	if _add_mat == null:
		_add_mat = CanvasItemMaterial.new()
		_add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return _add_mat


static func _get_ramp(mode: String) -> Gradient:
	if mode == "soft":
		if _ramp_soft == null:
			_ramp_soft = Gradient.new()
			_ramp_soft.offsets = PackedFloat32Array([0.0, 0.22, 0.65, 1.0])
			_ramp_soft.colors = PackedColorArray([
				Color(1.0, 1.0, 1.0, 0.0),
				Color(1.0, 1.0, 1.0, 0.72),
				Color(1.0, 1.0, 1.0, 0.45),
				Color(1.0, 1.0, 1.0, 0.0),
			])
		return _ramp_soft
	if mode == "burst":
		if _ramp_burst == null:
			_ramp_burst = Gradient.new()
			_ramp_burst.offsets = PackedFloat32Array([0.0, 0.14, 0.58, 1.0])
			_ramp_burst.colors = PackedColorArray([
				Color(1.0, 1.0, 1.0, 0.85),
				Color(1.0, 1.0, 1.0, 1.0),
				Color(1.0, 1.0, 1.0, 0.80),
				Color(1.0, 1.0, 1.0, 0.0),
			])
		return _ramp_burst
	if _ramp_twinkle == null:
		_ramp_twinkle = Gradient.new()
		_ramp_twinkle.offsets = PackedFloat32Array([0.0, 0.18, 0.55, 0.82, 1.0])
		_ramp_twinkle.colors = PackedColorArray([
			Color(1.0, 1.0, 1.0, 0.0),
			Color(1.0, 1.0, 1.0, 0.96),
			Color(1.0, 1.0, 1.0, 0.84),
			Color(1.0, 1.0, 1.0, 0.42),
			Color(1.0, 1.0, 1.0, 0.0),
		])
	return _ramp_twinkle


static func _get_curve(mode: String) -> Curve:
	if mode == "steam":
		if _curve_steam == null:
			_curve_steam = Curve.new()
			_curve_steam.add_point(Vector2(0.0, 0.55))
			_curve_steam.add_point(Vector2(0.45, 1.05))
			_curve_steam.add_point(Vector2(1.0, 1.28))
		return _curve_steam
	if mode == "steady":
		if _curve_steady == null:
			_curve_steady = Curve.new()
			_curve_steady.add_point(Vector2(0.0, 0.65))
			_curve_steady.add_point(Vector2(0.20, 1.0))
			_curve_steady.add_point(Vector2(0.82, 0.92))
			_curve_steady.add_point(Vector2(1.0, 0.15))
		return _curve_steady
	if _curve_twinkle == null:
		_curve_twinkle = Curve.new()
		_curve_twinkle.add_point(Vector2(0.0, 0.25))
		_curve_twinkle.add_point(Vector2(0.22, 1.08))
		_curve_twinkle.add_point(Vector2(0.62, 0.84))
		_curve_twinkle.add_point(Vector2(1.0, 0.0))
	return _curve_twinkle


## Apply crisp 16-bit texture, calibrated scale, twinkle fade ramp, and glow material
## to any CPUParticles2D emitter. Call AFTER setting existing color/one_shot/scale properties.
static func style(p: CPUParticles2D, kind: String = "sparkle", scale_mult: float = 1.0) -> void:
	if p == null:
		return
	p.texture = get_texture(kind)
	p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var orig_min: float = maxf(0.5, p.scale_amount_min)
	var orig_max: float = maxf(orig_min, p.scale_amount_max)
	# Normalize legacy untextured 1..3px scale_amount to crisp texture scale
	var size_ratio: float = clampf((orig_min + orig_max) * 0.5 / 1.8, 0.65, 1.55) * scale_mult

	match kind:
		"star", "sparkle_big", "twinkle":
			p.scale_amount_min = 0.28 * size_ratio
			p.scale_amount_max = 0.56 * size_ratio
			p.color_ramp = _get_ramp("burst" if p.one_shot else "twinkle")
			p.scale_amount_curve = _get_curve("twinkle")
			p.material = get_additive_material()
		"sparkle", "cross", "glint_star":
			p.scale_amount_min = 0.34 * size_ratio
			p.scale_amount_max = 0.64 * size_ratio
			p.color_ramp = _get_ramp("burst" if p.one_shot else "twinkle")
			p.scale_amount_curve = _get_curve("twinkle")
			p.material = get_additive_material()
		"glint", "mote", "pollen", "dust":
			p.scale_amount_min = 0.34 * size_ratio
			p.scale_amount_max = 0.62 * size_ratio
			p.color_ramp = _get_ramp("burst" if p.one_shot else "twinkle")
			p.scale_amount_curve = _get_curve("twinkle")
			p.material = get_additive_material()
		"snow", "snowflake", "frost":
			p.scale_amount_min = 0.30 * size_ratio
			p.scale_amount_max = 0.58 * size_ratio
			p.angular_velocity_min = -38.0
			p.angular_velocity_max = 38.0
			p.color_ramp = _get_ramp("twinkle")
			p.scale_amount_curve = _get_curve("steady")
		"orb", "firefly", "wisp", "bubble", "aura":
			p.scale_amount_min = 0.28 * size_ratio
			p.scale_amount_max = 0.56 * size_ratio
			p.color_ramp = _get_ramp("burst" if p.one_shot else "twinkle")
			p.scale_amount_curve = _get_curve("twinkle")
			p.material = get_additive_material()
		"steam", "mist", "smoke":
			p.scale_amount_min = 0.40 * size_ratio
			p.scale_amount_max = 0.78 * size_ratio
			p.color_ramp = _get_ramp("soft")
			p.scale_amount_curve = _get_curve("steam")
		"petal", "leaf":
			p.scale_amount_min = 0.42 * size_ratio
			p.scale_amount_max = 0.74 * size_ratio
			p.angular_velocity_min = -65.0
			p.angular_velocity_max = 65.0
			p.color_ramp = _get_ramp("twinkle")
			p.scale_amount_curve = _get_curve("steady")
		"ember", "fire":
			p.scale_amount_min = 0.36 * size_ratio
			p.scale_amount_max = 0.66 * size_ratio
			p.color_ramp = _get_ramp("burst" if p.one_shot else "twinkle")
			p.scale_amount_curve = _get_curve("twinkle")
			p.material = get_additive_material()
		_:
			p.scale_amount_min = 0.34 * size_ratio
			p.scale_amount_max = 0.62 * size_ratio
			p.color_ramp = _get_ramp("twinkle")
			p.scale_amount_curve = _get_curve("twinkle")
			p.material = get_additive_material()


## Draws a crisp, luminous multi-layered 16-bit star-glint sprite directly on a CanvasItem
## (for WeatherOverlay, WorldJuiceDirector, FlightFlockLayer, and animated custom sparkles).
static func draw_star_glint(
	ci: CanvasItem,
	pos: Vector2,
	size_px: float,
	col: Color,
	use_big_star: bool = false
) -> void:
	if ci == null or col.a <= 0.01:
		return
	var tex: Texture2D = TEX_STAR if use_big_star else TEX_CROSS
	var draw_sz: float = maxf(3.0, size_px)
	var rect := Rect2(pos - Vector2(draw_sz * 0.5, draw_sz * 0.5), Vector2(draw_sz, draw_sz))
	# Soft outer colored halo glow
	ci.draw_texture_rect(TEX_ORB, rect.grow(draw_sz * 0.16), false, Color(col.r, col.g, col.b, col.a * 0.34))
	# Tinted crisp star rays
	ci.draw_texture_rect(tex, rect, false, col)
	# Brilliant white-hot inner twinkle core
	var core_sz: float = draw_sz * 0.52
	var core_rect := Rect2(pos - Vector2(core_sz * 0.5, core_sz * 0.5), Vector2(core_sz, core_sz))
	ci.draw_texture_rect(TEX_GLINT, core_rect, false, Color(1.0, 1.0, 1.0, minf(1.0, col.a * 0.92)))


## Draws a crisp 6-pointed pixel crystal snowflake on a CanvasItem.
static func draw_snowflake(ci: CanvasItem, pos: Vector2, size_px: float, alpha: float = 0.90) -> void:
	if ci == null or alpha <= 0.01:
		return
	var draw_sz: float = maxf(4.0, size_px)
	var rect := Rect2(pos - Vector2(draw_sz * 0.5, draw_sz * 0.5), Vector2(draw_sz, draw_sz))
	ci.draw_texture_rect(TEX_SNOWFLAKE, rect, false, Color(0.92, 0.97, 1.0, alpha))
