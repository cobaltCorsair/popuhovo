class_name WeatherOverlay
extends Node2D

## Lightweight deterministic weather & 4-season overlay rendering spring blossom petals,
## summer golden pollen, autumn maple leaves, winter snowflakes, plus mushroom rain,
## pearl-mint mist, and night starfall across the active world bounds.

const RAIN_COUNT := 90
const RIPPLE_COUNT := 20
const MIST_COUNT := 18
const STAR_COUNT := 26
const SHOOTING_STAR_COUNT := 3

const SPRING_PETAL_COUNT := 28
const SUMMER_MOTE_COUNT := 24
const AUTUMN_LEAF_COUNT := 34
const WINTER_FLAKE_COUNT := 42

const DEW_MOTE_COUNT := 22
const GOLDEN_POLLEN_COUNT := 26
const GOLDEN_SUNBEAM_COUNT := 4
const FIREFLY_COUNT := 22

var _world_size: Vector2 = Vector2(1664.0, 1152.0)
var _weather_id: String = "clear"
var _season_id: String = "summer"
var _time: float = 0.0

var _dawn_weight: float = 0.0
var _golden_weight: float = 0.0
var _twilight_weight: float = 0.0

var _raindrops: Array[Dictionary] = []
var _ripples: Array[Dictionary] = []
var _mist_clouds: Array[Dictionary] = []
var _stars: Array[Dictionary] = []
var _shooting_stars: Array[Dictionary] = []

var _spring_petals: Array[Dictionary] = []
var _summer_motes: Array[Dictionary] = []
var _autumn_leaves: Array[Dictionary] = []
var _winter_flakes: Array[Dictionary] = []

var _dew_motes: Array[Dictionary] = []
var _golden_pollen: Array[Dictionary] = []
var _sunbeams: Array[Dictionary] = []
var _fireflies: Array[Dictionary] = []


func _init() -> void:
	z_index = 22
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _ready() -> void:
	z_index = 22
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if not EventBus.weather_changed.is_connected(_on_weather_changed):
		EventBus.weather_changed.connect(_on_weather_changed)
	if not EventBus.season_changed.is_connected(_on_season_changed):
		EventBus.season_changed.connect(_on_season_changed)
	_season_id = TimeSystem.season_id
	_rebuild_elements()
	_update_time_weights()
	_on_weather_changed(TimeSystem.weather_id)


func _exit_tree() -> void:
	if EventBus.weather_changed.is_connected(_on_weather_changed):
		EventBus.weather_changed.disconnect(_on_weather_changed)
	if EventBus.season_changed.is_connected(_on_season_changed):
		EventBus.season_changed.disconnect(_on_season_changed)


func setup(world_size: Vector2) -> void:
	_world_size = Vector2(maxf(world_size.x, 64.0), maxf(world_size.y, 64.0))
	_rebuild_elements()
	_update_time_weights()
	queue_redraw()


func _sync_visibility() -> void:
	var has_season: bool = not _season_id.is_empty()
	var has_weather: bool = _weather_id != "clear"
	var has_atmo: bool = _dawn_weight > 0.005 or _golden_weight > 0.005 or _twilight_weight > 0.005
	visible = has_season or has_weather or has_atmo


func _on_weather_changed(weather_id: String) -> void:
	_weather_id = weather_id
	_sync_visibility()
	queue_redraw()


func _on_season_changed(season_id: String) -> void:
	_season_id = season_id
	_sync_visibility()
	queue_redraw()


func _get_view_bounds() -> Rect2:
	var vp := get_viewport()
	if vp != null:
		var cam := vp.get_camera_2d()
		var vp_size := vp.get_visible_rect().size
		if cam != null and vp_size.x > 0.0 and vp_size.y > 0.0:
			var zx := maxf(0.25, absf(cam.zoom.x))
			var zy := maxf(0.25, absf(cam.zoom.y))
			var view_size := Vector2(vp_size.x / zx, vp_size.y / zy)
			var local_center := to_local(cam.get_screen_center_position())
			return Rect2(local_center - view_size * 0.5, view_size).grow(18.0)
	return Rect2(Vector2.ZERO, _world_size)


func _wrap_pos(pos: Vector2, bounds: Rect2) -> Vector2:
	var bw := maxf(32.0, bounds.size.x)
	var bh := maxf(32.0, bounds.size.y)
	return Vector2(
		bounds.position.x + fposmod(pos.x - bounds.position.x, bw),
		bounds.position.y + fposmod(pos.y - bounds.position.y, bh)
	)


func _process(delta: float) -> void:
	if not visible or not is_visible_in_tree():
		return
	_time += delta
	_update_time_weights()
	_update_season(delta)
	_update_time_atmosphere(delta)
	match _weather_id:
		"mushroom_rain":
			_update_rain(delta)
		"mist":
			_update_mist(delta)
		"starfall":
			_update_starfall(delta)
	queue_redraw()


func _draw() -> void:
	_draw_season()
	_draw_time_atmosphere()
	match _weather_id:
		"mushroom_rain":
			_draw_mushroom_rain()
		"mist":
			_draw_mist()
		"starfall":
			_draw_starfall()


func _rebuild_elements() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 0x57454154  # Deterministic seed ("WEAT")

	_raindrops.clear()
	for i in range(RAIN_COUNT):
		_raindrops.append({
			"pos": Vector2(rng.randf_range(0.0, _world_size.x), rng.randf_range(0.0, _world_size.y)),
			"speed": rng.randf_range(290.0, 410.0),
			"length": rng.randf_range(9.0, 16.0),
			"alpha": rng.randf_range(0.28, 0.56),
			"width": 1.0 if (i % 3 != 0) else 1.5,
		})

	_ripples.clear()
	for i in range(RIPPLE_COUNT):
		_ripples.append({
			"pos": Vector2(
				rng.randf_range(24.0, maxf(25.0, _world_size.x - 24.0)),
				rng.randf_range(24.0, maxf(25.0, _world_size.y - 24.0))
			),
			"phase": rng.randf(),
			"rate": rng.randf_range(0.70, 1.25),
			"max_radius": rng.randf_range(5.0, 10.0),
		})

	_mist_clouds.clear()
	for i in range(MIST_COUNT):
		_mist_clouds.append({
			"pos": Vector2(rng.randf_range(-80.0, _world_size.x + 80.0), rng.randf_range(24.0, maxf(25.0, _world_size.y - 24.0))),
			"rx": rng.randf_range(58.0, 124.0),
			"ry": rng.randf_range(18.0, 38.0),
			"speed": rng.randf_range(12.0, 28.0) * (1.0 if i % 4 != 0 else -0.75),
			"bob_phase": rng.randf_range(0.0, TAU),
			"alpha": rng.randf_range(0.06, 0.13),
			"tint_mix": rng.randf(),
		})

	_stars.clear()
	for i in range(STAR_COUNT):
		_stars.append({
			"pos": Vector2(
				rng.randf_range(16.0, maxf(17.0, _world_size.x - 16.0)),
				rng.randf_range(16.0, maxf(17.0, _world_size.y - 16.0))
			),
			"phase": rng.randf_range(0.0, TAU),
			"speed": rng.randf_range(1.6, 3.8),
			"size": rng.randf_range(1.5, 3.0),
			"is_cyan": (i % 3 == 0),
		})

	_shooting_stars.clear()
	for i in range(SHOOTING_STAR_COUNT):
		var start_x := rng.randf_range(_world_size.x * 0.15, _world_size.x * 0.95)
		var start_y := rng.randf_range(20.0, _world_size.y * 0.65)
		_shooting_stars.append({
			"origin": Vector2(start_x, start_y),
			"dir": Vector2(-1.0, 0.58).normalized(),
			"speed": rng.randf_range(340.0, 460.0),
			"length": rng.randf_range(36.0, 62.0),
			"cooldown": rng.randf_range(0.8, 3.2) + float(i) * 1.4,
			"life": 0.0,
			"duration": rng.randf_range(0.55, 0.90),
			"active": false,
			"index": i,
		})

	# Seasonal ambient particles (seeded deterministically over initial span)
	var span_w := 560.0
	var span_h := 340.0

	var spring_cols: Array[Color] = [
		Color(1.0, 0.72, 0.84, 0.86),
		Color(1.0, 0.84, 0.91, 0.82),
		Color(1.0, 0.96, 0.92, 0.84),
		Color(0.98, 0.64, 0.78, 0.80),
	]
	_spring_petals.clear()
	for i in range(SPRING_PETAL_COUNT):
		_spring_petals.append({
			"pos": Vector2(rng.randf_range(0.0, span_w), rng.randf_range(0.0, span_h)),
			"vx": rng.randf_range(10.0, 22.0),
			"vy": rng.randf_range(8.0, 16.0),
			"sway": rng.randf_range(6.0, 14.0),
			"phase": rng.randf_range(0.0, TAU),
			"tumble": rng.randf_range(2.4, 4.6),
			"color": spring_cols[i % spring_cols.size()],
			"large": (i % 3 == 0),
		})

	_summer_motes.clear()
	for i in range(SUMMER_MOTE_COUNT):
		_summer_motes.append({
			"pos": Vector2(rng.randf_range(0.0, span_w), rng.randf_range(0.0, span_h)),
			"vx": rng.randf_range(-6.0, 9.0),
			"vy": rng.randf_range(-8.0, -2.5),
			"sway": rng.randf_range(4.0, 11.0),
			"phase": rng.randf_range(0.0, TAU),
			"pulse": rng.randf_range(1.8, 3.8),
			"glint": (i % 3 == 0),
		})

	var autumn_cols: Array[Color] = [
		Color(0.84, 0.24, 0.16, 0.90),
		Color(0.93, 0.48, 0.15, 0.88),
		Color(0.96, 0.72, 0.20, 0.88),
		Color(0.76, 0.32, 0.14, 0.86),
	]
	_autumn_leaves.clear()
	for i in range(AUTUMN_LEAF_COUNT):
		_autumn_leaves.append({
			"pos": Vector2(rng.randf_range(0.0, span_w), rng.randf_range(0.0, span_h)),
			"vx": rng.randf_range(16.0, 32.0),
			"vy": rng.randf_range(14.0, 26.0),
			"sway": rng.randf_range(7.0, 16.0),
			"phase": rng.randf_range(0.0, TAU),
			"tumble": rng.randf_range(2.6, 5.0),
			"color": autumn_cols[i % autumn_cols.size()],
			"size_tier": i % 2,
		})

	_winter_flakes.clear()
	for i in range(WINTER_FLAKE_COUNT):
		var tier := 0 if (i % 5 < 2) else (1 if (i % 5 < 4) else 2)
		_winter_flakes.append({
			"pos": Vector2(rng.randf_range(0.0, span_w), rng.randf_range(0.0, span_h)),
			"vx": rng.randf_range(-7.0, 7.0),
			"vy": rng.randf_range(12.0, 24.0) * (0.85 + float(tier) * 0.16),
			"sway": rng.randf_range(5.0, 13.0),
			"phase": rng.randf_range(0.0, TAU),
			"tier": tier,
			"alpha": rng.randf_range(0.68, 0.94),
		})

	# Rose Dawn morning dew motes
	_dew_motes.clear()
	for i in range(DEW_MOTE_COUNT):
		_dew_motes.append({
			"pos": Vector2(rng.randf_range(0.0, span_w), rng.randf_range(0.0, span_h)),
			"vx": rng.randf_range(3.5, 10.5),
			"vy": rng.randf_range(-7.5, -2.0),
			"sway": rng.randf_range(4.0, 9.5),
			"phase": rng.randf_range(0.0, TAU),
			"sparkle": rng.randf_range(2.2, 4.4),
			"is_star": (i % 2 == 0),
		})

	# Honey Golden Hour drifting pollen dust motes
	_golden_pollen.clear()
	for i in range(GOLDEN_POLLEN_COUNT):
		_golden_pollen.append({
			"pos": Vector2(rng.randf_range(0.0, span_w), rng.randf_range(0.0, span_h)),
			"vx": rng.randf_range(8.5, 17.5),
			"vy": rng.randf_range(-3.5, 4.5),
			"sway": rng.randf_range(5.0, 11.0),
			"phase": rng.randf_range(0.0, TAU),
			"pulse": rng.randf_range(1.6, 3.4),
			"glint": (i % 3 == 0),
		})

	# Honey Golden Hour 4 soft angled diagonal sunbeams
	_sunbeams.clear()
	var beam_fracs: Array[float] = [0.12, 0.37, 0.63, 0.87]
	for i in range(GOLDEN_SUNBEAM_COUNT):
		_sunbeams.append({
			"base_frac": beam_fracs[i % beam_fracs.size()],
			"width": rng.randf_range(34.0, 54.0),
			"drift_amp": rng.randf_range(24.0, 42.0),
			"drift_speed": rng.randf_range(0.14, 0.24),
			"pulse_speed": rng.randf_range(0.32, 0.56),
			"phase": rng.randf_range(0.0, TAU),
		})

	# Cozy Twilight & Starry Night woodland fireflies (or winter frost-aurora sparkles)
	_fireflies.clear()
	for i in range(FIREFLY_COUNT):
		_fireflies.append({
			"pos": Vector2(rng.randf_range(0.0, span_w), rng.randf_range(0.0, span_h)),
			"vx": rng.randf_range(-9.5, 9.5),
			"vy": rng.randf_range(-6.5, 6.5),
			"sway_x": rng.randf_range(7.0, 16.0),
			"sway_y": rng.randf_range(5.0, 12.0),
			"freq_x": rng.randf_range(0.65, 1.35),
			"freq_y": rng.randf_range(0.85, 1.65),
			"phase": rng.randf_range(0.0, TAU),
			"blink_speed": rng.randf_range(1.4, 2.8),
			"size_scale": rng.randf_range(0.85, 1.22),
			"aurora_hue": i % 3,
		})


func _band_weight(h: float, start_h: float, end_h: float, feather: float) -> float:
	if h < start_h or h > end_h:
		return 0.0
	var f: float = maxf(0.05, minf(feather, (end_h - start_h) * 0.45))
	if h < start_h + f:
		var t_in: float = clampf((h - start_h) / f, 0.0, 1.0)
		return t_in * t_in * (3.0 - 2.0 * t_in)
	if h > end_h - f:
		var t_out: float = clampf((end_h - h) / f, 0.0, 1.0)
		return t_out * t_out * (3.0 - 2.0 * t_out)
	return 1.0


func _update_time_weights() -> void:
	var h: float = fposmod(TimeSystem.hour_48, 48.0)
	if TimeSystem.manual_night_override:
		_dawn_weight = 0.0
		_golden_weight = 0.0
		_twilight_weight = 1.0
		return

	# Rose Dawn: 5.0..8.5 and 29.0..32.5 in 48h cycle
	_dawn_weight = maxf(
		_band_weight(h, 5.0, 8.5, 0.75),
		_band_weight(h, 29.0, 32.5, 0.75)
	)

	# Honey Golden Hour: 15.5..19.5 and 39.5..43.5 in 48h cycle
	_golden_weight = maxf(
		_band_weight(h, 15.5, 19.5, 0.85),
		_band_weight(h, 39.5, 43.5, 0.85)
	)

	# Cozy Twilight & Starry Night: 20.0..28.5, 44.0..48.0 / 0.0..4.5, plus night toggle band 32.8..39.2
	var tw_evening: float = _band_weight(h, 20.0, 28.5, 0.85)
	var tw_night_toggle: float = _band_weight(h, 32.8, 39.2, 0.75)
	var tw_midnight: float = 0.0
	if h >= 44.0:
		var t_up: float = clampf((h - 44.0) / 0.95, 0.0, 1.0)
		tw_midnight = t_up * t_up * (3.0 - 2.0 * t_up)
	elif h <= 4.5:
		if h <= 3.6:
			tw_midnight = 1.0
		else:
			var t_dn: float = clampf((4.5 - h) / 0.9, 0.0, 1.0)
			tw_midnight = t_dn * t_dn * (3.0 - 2.0 * t_dn)
	_twilight_weight = maxf(maxf(tw_evening, tw_midnight), tw_night_toggle)


func _update_time_atmosphere(delta: float) -> void:
	var bounds: Rect2 = _get_view_bounds()
	if _dawn_weight > 0.005:
		for dm: Dictionary in _dew_motes:
			var pos: Vector2 = dm["pos"] as Vector2
			var phase: float = float(dm["phase"])
			var vx: float = float(dm["vx"]) + sin(_time * 1.3 + phase) * float(dm["sway"])
			var vy: float = float(dm["vy"]) + cos(_time * 1.7 + phase) * 2.2
			pos += Vector2(vx, vy) * delta
			dm["pos"] = _wrap_pos(pos, bounds)

	if _golden_weight > 0.005:
		for gp: Dictionary in _golden_pollen:
			var pos: Vector2 = gp["pos"] as Vector2
			var phase: float = float(gp["phase"])
			var vx: float = float(gp["vx"]) + sin(_time * 0.95 + phase) * float(gp["sway"])
			var vy: float = float(gp["vy"]) + cos(_time * 1.25 + phase) * 3.0
			pos += Vector2(vx, vy) * delta
			gp["pos"] = _wrap_pos(pos, bounds)

	if _twilight_weight > 0.005:
		var is_winter: bool = _season_id == "winter"
		for ff: Dictionary in _fireflies:
			var pos: Vector2 = ff["pos"] as Vector2
			var phase: float = float(ff["phase"])
			if is_winter:
				var vx: float = float(ff["vx"]) * 0.45 + sin(_time * float(ff["freq_x"]) + phase) * float(ff["sway_x"]) * 0.55
				var vy: float = -5.5 + cos(_time * float(ff["freq_y"]) + phase) * 3.8
				pos += Vector2(vx, vy) * delta
			else:
				var vx: float = float(ff["vx"]) + sin(_time * float(ff["freq_x"]) + phase) * float(ff["sway_x"])
				var vy: float = float(ff["vy"]) + cos(_time * float(ff["freq_y"]) + phase * 1.3) * float(ff["sway_y"])
				pos += Vector2(vx, vy) * delta
			ff["pos"] = _wrap_pos(pos, bounds)


func _draw_time_atmosphere() -> void:
	var view_rect: Rect2 = _get_view_bounds()
	var wash_rect: Rect2 = Rect2(Vector2.ZERO, _world_size).merge(view_rect)

	# 1. Rose Dawn (5.0..8.5 and 29.0..32.5): rose-peach sunrise rim mist + sparkling morning dew motes
	if _dawn_weight > 0.005:
		var w: float = _dawn_weight
		# Soft full-glade rose-peach air tint (kept gentle, cumulative alpha <= 0.15)
		draw_rect(wash_rect, Color(1.0, 0.78, 0.80, 0.052 * w))
		# Layered sunrise horizon rim mist across top 26% of view
		var top_h: float = view_rect.size.y
		draw_rect(Rect2(view_rect.position, Vector2(view_rect.size.x, top_h * 0.09)), Color(1.0, 0.70, 0.76, 0.044 * w))
		draw_rect(Rect2(view_rect.position, Vector2(view_rect.size.x, top_h * 0.17)), Color(1.0, 0.80, 0.74, 0.032 * w))
		draw_rect(Rect2(view_rect.position, Vector2(view_rect.size.x, top_h * 0.26)), Color(1.0, 0.88, 0.82, 0.020 * w))
		# Drifting translucent rose-pearl rim wisps
		for i in range(5):
			var fi: float = float(i)
			var wisp_x: float = view_rect.position.x + fposmod((fi * 0.23 + _time * (0.014 + fi * 0.002)) * view_rect.size.x, view_rect.size.x + 120.0) - 60.0
			var wisp_y: float = view_rect.position.y + top_h * (0.07 + 0.035 * float(i % 3)) + sin(_time * 0.55 + fi * 1.4) * 5.0
			var rx: float = 52.0 + float(i % 3) * 18.0
			var ry: float = 12.0 + float(i % 2) * 5.0
			draw_colored_polygon(_make_oval_fill(Vector2(wisp_x, wisp_y), rx, ry, 14), Color(1.0, 0.86, 0.88, 0.030 * w))

		# Sparkling morning dew motes
		for dm: Dictionary in _dew_motes:
			var pos: Vector2 = dm["pos"] as Vector2
			var pulse: float = 0.30 + 0.70 * (0.5 + 0.5 * sin(_time * float(dm["sparkle"]) + float(dm["phase"])))
			var px: float = floorf(pos.x)
			var py: float = floorf(pos.y)
			var a: float = pulse * w
			draw_circle(Vector2(px + 0.5, py + 0.5), 2.3, Color(1.0, 0.86, 0.90, 0.22 * a))
			if bool(dm["is_star"]) and pulse > 0.52:
				draw_rect(Rect2(px - 1.0, py, 3.0, 1.0), Color(1.0, 0.92, 0.94, 0.66 * a))
				draw_rect(Rect2(px, py - 1.0, 1.0, 3.0), Color(1.0, 0.92, 0.94, 0.66 * a))
			draw_rect(Rect2(px, py, 1.0, 1.0), Color(1.0, 0.99, 0.96, 0.92 * a))

	# 2. Honey Golden Hour (15.5..19.5 and 39.5..43.5): warm sunset wash + 4 diagonal sunbeams + golden pollen
	if _golden_weight > 0.005:
		var w: float = _golden_weight
		# Warm luminous honey-amber wash (alpha <= 0.088; with beams <= 0.152)
		draw_rect(wash_rect, Color(1.0, 0.74, 0.30, 0.088 * w))

		# 4 soft angled diagonal golden light shafts slowly drifting
		var vx0: float = view_rect.position.x
		var vy0: float = view_rect.position.y
		var vw: float = view_rect.size.x
		var vh: float = view_rect.size.y
		var slant_dx: float = vh * 0.44
		for sb: Dictionary in _sunbeams:
			var phase: float = float(sb["phase"])
			var drift: float = sin(_time * float(sb["drift_speed"]) + phase) * float(sb["drift_amp"])
			var beam_pulse: float = 0.72 + 0.28 * sin(_time * float(sb["pulse_speed"]) + phase * 1.7)
			var top_cx: float = vx0 + vw * float(sb["base_frac"]) + drift - slant_dx * 0.35
			var half_w: float = float(sb["width"]) * 0.5
			var bot_cx: float = top_cx + slant_dx
			var bot_hw: float = half_w * 1.35

			var outer_pts := PackedVector2Array([
				Vector2(top_cx - half_w, vy0 - 16.0),
				Vector2(top_cx + half_w, vy0 - 16.0),
				Vector2(bot_cx + bot_hw, vy0 + vh + 16.0),
				Vector2(bot_cx - bot_hw, vy0 + vh + 16.0),
			])
			draw_colored_polygon(outer_pts, Color(1.0, 0.85, 0.42, 0.036 * beam_pulse * w))

			var core_top_hw: float = half_w * 0.46
			var core_bot_hw: float = bot_hw * 0.46
			var inner_pts := PackedVector2Array([
				Vector2(top_cx - core_top_hw, vy0 - 16.0),
				Vector2(top_cx + core_top_hw, vy0 - 16.0),
				Vector2(bot_cx + core_bot_hw, vy0 + vh + 16.0),
				Vector2(bot_cx - core_bot_hw, vy0 + vh + 16.0),
			])
			draw_colored_polygon(inner_pts, Color(1.0, 0.94, 0.66, 0.028 * beam_pulse * w))

		# Shimmering golden pollen dust motes
		for gp: Dictionary in _golden_pollen:
			var pos: Vector2 = gp["pos"] as Vector2
			var pulse: float = 0.35 + 0.65 * (0.5 + 0.5 * sin(_time * float(gp["pulse"]) + float(gp["phase"])))
			var px: float = floorf(pos.x)
			var py: float = floorf(pos.y)
			var a: float = pulse * w
			if bool(gp["glint"]):
				draw_circle(Vector2(px + 0.5, py + 0.5), 3.0, Color(1.0, 0.84, 0.30, 0.24 * a))
				draw_rect(Rect2(px - 1.0, py, 3.0, 1.0), Color(1.0, 0.92, 0.52, 0.64 * a))
				draw_rect(Rect2(px, py - 1.0, 1.0, 3.0), Color(1.0, 0.92, 0.52, 0.64 * a))
				draw_rect(Rect2(px, py, 1.0, 1.0), Color(1.0, 0.99, 0.86, 0.95 * a))
			else:
				draw_circle(Vector2(px + 0.5, py + 0.5), 1.9, Color(1.0, 0.86, 0.38, 0.22 * a))
				draw_rect(Rect2(px, py, 1.0, 1.0), Color(1.0, 0.95, 0.68, 0.85 * a))

	# 3. Cozy Twilight & Starry Night: moonlight mist + 22 woodland fireflies (or winter frost-aurora sparkles)
	if _twilight_weight > 0.005:
		var w: float = _twilight_weight
		var is_winter: bool = _season_id == "winter"
		# Soft cool-indigo moonlight veil (alpha <= 0.072)
		draw_rect(wash_rect, Color(0.26, 0.38, 0.68, 0.072 * w))

		# Low-lying drifting silver-blue moonlight mist ribbons (total wash <= 0.115)
		for i in range(4):
			var fi: float = float(i)
			var mx: float = view_rect.position.x + fposmod((fi * 0.28 + _time * (0.011 + fi * 0.002)) * view_rect.size.x, view_rect.size.x + 160.0) - 80.0
			var my: float = view_rect.position.y + view_rect.size.y * (0.64 + 0.09 * float(i % 3)) + sin(_time * 0.42 + fi * 1.9) * 6.0
			var rx: float = 68.0 + float(i % 2) * 26.0
			var ry: float = 15.0 + float(i % 3) * 4.0
			draw_colored_polygon(_make_oval_fill(Vector2(mx, my), rx, ry, 16), Color(0.76, 0.86, 1.0, 0.036 * w))

		if is_winter:
			# Delicate translucent winter frost-aurora sky ribbons along upper edge (total <= 0.148)
			var top_y: float = view_rect.position.y
			var vw: float = view_rect.size.x
			var vh: float = view_rect.size.y
			for i in range(2):
				var fi: float = float(i)
				var ax: float = view_rect.position.x + vw * (0.28 + fi * 0.42) + sin(_time * 0.28 + fi * 2.1) * 32.0
				var ay: float = top_y + vh * (0.10 + fi * 0.07) + cos(_time * 0.35 + fi) * 6.0
				var aur_col: Color = Color(0.46, 0.96, 0.82, 0.036 * w) if i == 0 else Color(0.68, 0.68, 1.0, 0.032 * w)
				draw_colored_polygon(_make_oval_fill(Vector2(ax, ay), 92.0 + fi * 20.0, 18.0 + fi * 4.0, 16), aur_col)

			# 22 shimmering floating frost-aurora ice sparkles
			for ff: Dictionary in _fireflies:
				var pos: Vector2 = ff["pos"] as Vector2
				var phase: float = float(ff["phase"])
				var glow: float = 0.24 + 0.76 * pow(0.5 + 0.5 * sin(_time * float(ff["blink_speed"]) + phase), 1.4)
				var sc: float = float(ff["size_scale"])
				var px: float = floorf(pos.x)
				var py: float = floorf(pos.y)
				var center: Vector2 = Vector2(px + 0.5, py + 0.5)
				var hue_idx: int = int(ff["aurora_hue"])
				var outer_c: Color = Color(0.48, 0.98, 0.86, 0.14 * glow * w)
				var inner_c: Color = Color(0.66, 0.95, 1.0, 0.34 * glow * w)
				if hue_idx == 1:
					outer_c = Color(0.52, 0.88, 1.0, 0.14 * glow * w)
					inner_c = Color(0.78, 0.96, 1.0, 0.34 * glow * w)
				elif hue_idx == 2:
					outer_c = Color(0.76, 0.72, 1.0, 0.13 * glow * w)
					inner_c = Color(0.88, 0.88, 1.0, 0.32 * glow * w)
				draw_circle(center, 4.6 * sc, outer_c)
				draw_circle(center, 2.3 * sc, inner_c)
				draw_rect(Rect2(px - 1.0, py, 3.0, 1.0), Color(0.84, 0.98, 1.0, 0.72 * glow * w))
				draw_rect(Rect2(px, py - 1.0, 1.0, 3.0), Color(0.84, 0.98, 1.0, 0.72 * glow * w))
				draw_rect(Rect2(px, py, 1.0, 1.0), Color(0.98, 1.0, 1.0, 0.96 * glow * w))
		else:
			# 22 warm dancing woodland fireflies with twin amber-lime concentric halos
			for ff: Dictionary in _fireflies:
				var pos: Vector2 = ff["pos"] as Vector2
				var phase: float = float(ff["phase"])
				var glow: float = 0.20 + 0.80 * pow(0.5 + 0.5 * sin(_time * float(ff["blink_speed"]) + phase), 1.6)
				var sc: float = float(ff["size_scale"])
				var px: float = floorf(pos.x)
				var py: float = floorf(pos.y)
				var center: Vector2 = Vector2(px + 1.0, py + 1.0)
				# Outer lime-amber halo
				draw_circle(center, 5.2 * sc, Color(0.74, 0.98, 0.34, 0.13 * glow * w))
				# Inner warm golden-amber halo
				draw_circle(center, 2.7 * sc, Color(1.0, 0.90, 0.34, 0.32 * glow * w))
				# Crisp 2x2 warm pixel core + trailing lime spark
				draw_rect(Rect2(px, py, 2.0, 2.0), Color(1.0, 0.99, 0.76, 0.94 * glow * w))
				var trail_dx: float = -1.0 if float(ff["vx"]) >= 0.0 else 2.0
				draw_rect(Rect2(px + trail_dx, py + 1.0, 1.0, 1.0), Color(0.82, 1.0, 0.42, 0.55 * glow * w))


func _update_season(delta: float) -> void:
	var bounds := _get_view_bounds()
	match _season_id:
		"spring":
			for p: Dictionary in _spring_petals:
				var pos: Vector2 = p["pos"] as Vector2
				var vx: float = float(p["vx"]) + sin(_time * 1.6 + float(p["phase"])) * float(p["sway"])
				var vy: float = float(p["vy"]) + cos(_time * 2.1 + float(p["phase"])) * 3.0
				pos += Vector2(vx, vy) * delta
				p["pos"] = _wrap_pos(pos, bounds)
		"summer":
			for m: Dictionary in _summer_motes:
				var pos: Vector2 = m["pos"] as Vector2
				var vx: float = float(m["vx"]) + sin(_time * 1.1 + float(m["phase"])) * float(m["sway"])
				var vy: float = float(m["vy"]) + cos(_time * 1.4 + float(m["phase"])) * 2.5
				pos += Vector2(vx, vy) * delta
				m["pos"] = _wrap_pos(pos, bounds)
		"autumn":
			for leaf: Dictionary in _autumn_leaves:
				var pos: Vector2 = leaf["pos"] as Vector2
				var vx: float = float(leaf["vx"]) + sin(_time * 1.8 + float(leaf["phase"])) * float(leaf["sway"])
				var vy: float = float(leaf["vy"]) + cos(_time * 2.4 + float(leaf["phase"])) * 4.0
				pos += Vector2(vx, vy) * delta
				leaf["pos"] = _wrap_pos(pos, bounds)
		"winter":
			for fl: Dictionary in _winter_flakes:
				var pos: Vector2 = fl["pos"] as Vector2
				var vx: float = float(fl["vx"]) + sin(_time * 1.35 + float(fl["phase"])) * float(fl["sway"])
				var vy: float = float(fl["vy"])
				pos += Vector2(vx, vy) * delta
				fl["pos"] = _wrap_pos(pos, bounds)


func _draw_season() -> void:
	var wash_rect := Rect2(Vector2.ZERO, _world_size).merge(_get_view_bounds())
	match _season_id:
		"spring":
			# Faint crisp spring sunlit air tint
			draw_rect(wash_rect, Color(1.0, 0.93, 0.96, 0.035))
			for p: Dictionary in _spring_petals:
				var pos: Vector2 = p["pos"] as Vector2
				var col: Color = p["color"] as Color
				var step: int = int(floorf(_time * float(p["tumble"]) + float(p["phase"]))) % 4
				var px: float = floorf(pos.x)
				var py: float = floorf(pos.y)
				var hi := Color(1.0, 0.98, 0.96, col.a * 0.9)
				if bool(p["large"]):
					match step:
						0:
							draw_rect(Rect2(px, py, 3.0, 2.0), col)
							draw_rect(Rect2(px + 1.0, py, 1.0, 1.0), hi)
						1:
							draw_rect(Rect2(px, py, 2.0, 2.0), col)
							draw_rect(Rect2(px + 1.0, py + 1.0, 2.0, 1.0), col)
						2:
							draw_rect(Rect2(px, py, 2.0, 3.0), col)
							draw_rect(Rect2(px, py + 1.0, 1.0, 1.0), hi)
						_:
							draw_rect(Rect2(px + 1.0, py, 2.0, 2.0), col)
							draw_rect(Rect2(px, py + 1.0, 2.0, 1.0), col)
				else:
					if step % 2 == 0:
						draw_rect(Rect2(px, py, 2.0, 1.0), col)
						draw_rect(Rect2(px + 1.0, py + 1.0, 1.0, 1.0), hi)
					else:
						draw_rect(Rect2(px, py, 1.0, 2.0), col)
						draw_rect(Rect2(px + 1.0, py, 1.0, 1.0), hi)

		"summer":
			# Gentle sunlit meadow warmth
			draw_rect(wash_rect, Color(1.0, 0.93, 0.68, 0.038))
			for m: Dictionary in _summer_motes:
				var pos: Vector2 = m["pos"] as Vector2
				var pulse := 0.35 + 0.65 * (0.5 + 0.5 * sin(_time * float(m["pulse"]) + float(m["phase"])))
				var px: float = floorf(pos.x)
				var py: float = floorf(pos.y)
				if bool(m["glint"]):
					draw_circle(Vector2(px + 0.5, py + 0.5), 2.6, Color(1.0, 0.90, 0.42, 0.24 * pulse))
					draw_rect(Rect2(px - 1.0, py, 3.0, 1.0), Color(1.0, 0.94, 0.56, 0.58 * pulse))
					draw_rect(Rect2(px, py - 1.0, 1.0, 3.0), Color(1.0, 0.94, 0.56, 0.58 * pulse))
					draw_rect(Rect2(px, py, 1.0, 1.0), Color(1.0, 0.99, 0.88, 0.95 * pulse))
				else:
					draw_circle(Vector2(px + 0.5, py + 0.5), 1.8, Color(1.0, 0.92, 0.55, 0.20 * pulse))
					draw_rect(Rect2(px, py, 1.0, 1.0), Color(1.0, 0.96, 0.72, 0.80 * pulse))

		"autumn":
			# Warm golden-amber seasonal light wash
			draw_rect(wash_rect, Color(0.96, 0.64, 0.24, 0.055))
			for leaf: Dictionary in _autumn_leaves:
				var pos: Vector2 = leaf["pos"] as Vector2
				var col: Color = leaf["color"] as Color
				var step: int = int(floorf(_time * float(leaf["tumble"]) + float(leaf["phase"]))) % 4
				var px: float = floorf(pos.x)
				var py: float = floorf(pos.y)
				var shade := col.darkened(0.26)
				var tip := col.lightened(0.18)
				if int(leaf["size_tier"]) == 0:
					# 3x3 tumbling pixel maple leaf
					match step:
						0:
							draw_rect(Rect2(px, py + 1.0, 3.0, 1.0), col)
							draw_rect(Rect2(px + 1.0, py, 1.0, 3.0), col)
							draw_rect(Rect2(px + 1.0, py, 1.0, 1.0), tip)
							draw_rect(Rect2(px + 2.0, py + 2.0, 1.0, 1.0), shade)
						1:
							draw_rect(Rect2(px, py, 2.0, 2.0), col)
							draw_rect(Rect2(px + 1.0, py + 1.0, 2.0, 2.0), tip)
							draw_rect(Rect2(px, py + 2.0, 1.0, 1.0), shade)
						2:
							draw_rect(Rect2(px, py, 3.0, 2.0), col)
							draw_rect(Rect2(px + 1.0, py + 2.0, 1.0, 1.0), shade)
							draw_rect(Rect2(px, py, 1.0, 1.0), tip)
						_:
							draw_rect(Rect2(px + 1.0, py, 2.0, 2.0), tip)
							draw_rect(Rect2(px, py + 1.0, 2.0, 2.0), col)
							draw_rect(Rect2(px + 2.0, py + 2.0, 1.0, 1.0), shade)
				else:
					# 4x3 maple leaf cluster
					if step % 2 == 0:
						draw_rect(Rect2(px + 1.0, py, 2.0, 3.0), col)
						draw_rect(Rect2(px, py + 1.0, 4.0, 1.0), tip)
						draw_rect(Rect2(px + 1.0, py + 3.0, 1.0, 1.0), shade)
					else:
						draw_rect(Rect2(px, py + 1.0, 3.0, 2.0), col)
						draw_rect(Rect2(px + 1.0, py, 2.0, 1.0), tip)
						draw_rect(Rect2(px + 3.0, py + 2.0, 1.0, 1.0), shade)

		"winter":
			# Subtle cool frosted crystal air wash
			draw_rect(wash_rect, Color(0.76, 0.90, 1.0, 0.055))
			for fl: Dictionary in _winter_flakes:
				var pos: Vector2 = fl["pos"] as Vector2
				var alpha: float = float(fl["alpha"])
				var tier: int = int(fl["tier"])
				var px: float = floorf(pos.x)
				var py: float = floorf(pos.y)
				var white_c := Color(0.98, 0.99, 1.0, alpha)
				var ice_c := Color(0.78, 0.93, 1.0, alpha * 0.85)
				match tier:
					0:
						draw_rect(Rect2(px, py, 1.0, 1.0), white_c)
					1:
						draw_rect(Rect2(px, py, 2.0, 2.0), ice_c)
						draw_rect(Rect2(px, py, 1.0, 1.0), white_c)
					_:
						draw_rect(Rect2(px - 1.0, py, 3.0, 1.0), ice_c)
						draw_rect(Rect2(px, py - 1.0, 1.0, 3.0), ice_c)
						draw_rect(Rect2(px, py, 1.0, 1.0), white_c)


func _update_rain(delta: float) -> void:
	var slope := Vector2(-0.32, 1.0).normalized()
	for drop in _raindrops:
		var pos: Vector2 = drop["pos"]
		var speed: float = drop["speed"]
		pos += slope * speed * delta
		if pos.y > _world_size.y + 16.0:
			pos.y -= _world_size.y + 32.0
			pos.x = fposmod(pos.x + 137.0, _world_size.x + 32.0) - 16.0
		elif pos.x < -16.0:
			pos.x += _world_size.x + 32.0
		drop["pos"] = pos

	for ripple in _ripples:
		var phase: float = float(ripple["phase"]) + delta * float(ripple["rate"])
		if phase >= 1.0:
			phase -= 1.0
			var pos: Vector2 = ripple["pos"]
			pos.x = 24.0 + fposmod(pos.x + 97.0, maxf(16.0, _world_size.x - 48.0))
			pos.y = 24.0 + fposmod(pos.y + 61.0, maxf(16.0, _world_size.y - 48.0))
			ripple["pos"] = pos
		ripple["phase"] = phase


func _update_mist(delta: float) -> void:
	for cloud in _mist_clouds:
		var pos: Vector2 = cloud["pos"]
		var rx: float = cloud["rx"]
		pos.x += float(cloud["speed"]) * delta
		if pos.x > _world_size.x + rx + 20.0:
			pos.x = -rx - 20.0
		elif pos.x < -rx - 20.0:
			pos.x = _world_size.x + rx + 20.0
		cloud["pos"] = pos


func _update_starfall(delta: float) -> void:
	for star in _shooting_stars:
		if bool(star["active"]):
			var life: float = float(star["life"]) + delta
			if life >= float(star["duration"]):
				star["active"] = false
				star["life"] = 0.0
				star["cooldown"] = 2.4 + fmod(_time * 1.37 + float(star["index"]) * 1.13, 3.2)
				var next_x := 120.0 + fposmod(float(star["origin"].x) + 271.0 + _time * 43.0, maxf(64.0, _world_size.x - 160.0))
				var next_y := 24.0 + fposmod(float(star["origin"].y) + 149.0, maxf(48.0, _world_size.y * 0.65))
				star["origin"] = Vector2(next_x, next_y)
			else:
				star["life"] = life
		else:
			var cd: float = float(star["cooldown"]) - delta
			if cd <= 0.0:
				star["active"] = true
				star["life"] = 0.0
			else:
				star["cooldown"] = cd


func _draw_mushroom_rain() -> void:
	# Subtle cool azure atmospheric wash
	draw_rect(Rect2(Vector2.ZERO, _world_size), Color(0.24, 0.45, 0.68, 0.08))

	var dir := Vector2(-0.32, 1.0).normalized()
	for drop in _raindrops:
		var pos: Vector2 = drop["pos"]
		var len_px: float = drop["length"]
		var alpha: float = drop["alpha"]
		var col := Color(0.70, 0.88, 0.99, alpha)
		draw_line(pos, pos - dir * len_px, col, float(drop["width"]), false)

	for ripple in _ripples:
		var phase: float = ripple["phase"]
		var pos: Vector2 = ripple["pos"]
		var rad: float = lerpf(1.5, float(ripple["max_radius"]), phase)
		var alpha: float = (1.0 - phase) * 0.34
		if alpha <= 0.01:
			continue
		var pts := _make_oval_ring(pos, rad, rad * 0.55, 14)
		draw_polyline(pts, Color(0.76, 0.92, 1.0, alpha), 1.0, false)


func _draw_mist() -> void:
	draw_rect(Rect2(Vector2.ZERO, _world_size), Color(0.78, 0.94, 0.89, 0.06))
	for cloud in _mist_clouds:
		var pos: Vector2 = cloud["pos"]
		var bob := sin(_time * 0.7 + float(cloud["bob_phase"])) * 4.0
		var center := Vector2(pos.x, pos.y + bob)
		var rx: float = cloud["rx"]
		var ry: float = cloud["ry"]
		var alpha: float = cloud["alpha"]
		var mix_t: float = cloud["tint_mix"]
		var outer_col := Color(0.84, 0.97, 0.92, alpha * 0.55).lerp(Color(0.92, 0.98, 0.96, alpha * 0.55), mix_t)
		var inner_col := Color(0.90, 0.99, 0.96, alpha * 0.85)
		draw_colored_polygon(_make_oval_fill(center, rx, ry, 18), outer_col)
		draw_colored_polygon(_make_oval_fill(center + Vector2(-rx * 0.14, -ry * 0.10), rx * 0.64, ry * 0.64, 16), inner_col)


func _draw_starfall() -> void:
	draw_rect(Rect2(Vector2.ZERO, _world_size), Color(0.08, 0.12, 0.26, 0.07))

	for star in _stars:
		var pos: Vector2 = star["pos"]
		var twinkle := 0.5 + 0.5 * sin(_time * float(star["speed"]) + float(star["phase"]))
		var alpha := lerpf(0.22, 0.88, twinkle)
		var size: float = float(star["size"]) * lerpf(0.8, 1.25, twinkle)
		var base_col := Color(0.62, 0.94, 1.0, alpha) if bool(star["is_cyan"]) else Color(1.0, 0.91, 0.56, alpha)
		var core_col := Color(1.0, 0.99, 0.92, alpha)
		draw_circle(pos, size * 1.45, Color(base_col.r, base_col.g, base_col.b, alpha * 0.24))
		draw_line(pos + Vector2(-size * 1.6, 0.0), pos + Vector2(size * 1.6, 0.0), base_col, 1.0, false)
		draw_line(pos + Vector2(0.0, -size * 1.6), pos + Vector2(0.0, size * 1.6), base_col, 1.0, false)
		draw_rect(Rect2(pos - Vector2(1.0, 1.0), Vector2(2.0, 2.0)), core_col)

	for star in _shooting_stars:
		if not bool(star["active"]):
			continue
		var life: float = star["life"]
		var dur: float = star["duration"]
		var t := clampf(life / maxf(0.01, dur), 0.0, 1.0)
		var fade := sin(t * PI)
		var head: Vector2 = Vector2(star["origin"]) + Vector2(star["dir"]) * float(star["speed"]) * life
		var tail := head - Vector2(star["dir"]) * float(star["length"]) * lerpf(0.5, 1.15, fade)
		draw_line(tail, head, Color(0.66, 0.95, 1.0, 0.42 * fade), 2.5, false)
		draw_line(tail.lerp(head, 0.35), head, Color(1.0, 0.95, 0.72, 0.90 * fade), 1.5, false)
		draw_circle(head, 2.2, Color(1.0, 0.99, 0.90, 0.95 * fade))


func _make_oval_fill(center: Vector2, rx: float, ry: float, segments: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	pts.resize(segments)
	for i in range(segments):
		var ang := (float(i) / float(segments)) * TAU
		pts[i] = Vector2(center.x + cos(ang) * rx, center.y + sin(ang) * ry)
	return pts


func _make_oval_ring(center: Vector2, rx: float, ry: float, segments: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	pts.resize(segments + 1)
	for i in range(segments + 1):
		var ang := (float(i % segments) / float(segments)) * TAU
		pts[i] = Vector2(center.x + cos(ang) * rx, center.y + sin(ang) * ry)
	return pts
