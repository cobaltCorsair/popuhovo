class_name WeatherOverlay
extends Node2D

## Lightweight deterministic weather overlay rendering mushroom rain, pearl-mint mist,
## and night starfall across the active world bounds.

const RAIN_COUNT := 90
const RIPPLE_COUNT := 20
const MIST_COUNT := 18
const STAR_COUNT := 26
const SHOOTING_STAR_COUNT := 3

var _world_size: Vector2 = Vector2(1664.0, 1152.0)
var _weather_id: String = "clear"
var _time: float = 0.0

var _raindrops: Array[Dictionary] = []
var _ripples: Array[Dictionary] = []
var _mist_clouds: Array[Dictionary] = []
var _stars: Array[Dictionary] = []
var _shooting_stars: Array[Dictionary] = []


func _init() -> void:
	z_index = 22


func _ready() -> void:
	z_index = 22
	if not EventBus.weather_changed.is_connected(_on_weather_changed):
		EventBus.weather_changed.connect(_on_weather_changed)
	_rebuild_elements()
	_on_weather_changed(TimeSystem.weather_id)


func setup(world_size: Vector2) -> void:
	_world_size = Vector2(maxf(world_size.x, 64.0), maxf(world_size.y, 64.0))
	_rebuild_elements()
	queue_redraw()


func _on_weather_changed(weather_id: String) -> void:
	_weather_id = weather_id
	visible = _weather_id != "clear"
	queue_redraw()


func _process(delta: float) -> void:
	if _weather_id == "clear" or not visible:
		return
	_time += delta
	match _weather_id:
		"mushroom_rain":
			_update_rain(delta)
		"mist":
			_update_mist(delta)
		"starfall":
			_update_starfall(delta)
	queue_redraw()


func _draw() -> void:
	if _weather_id == "clear":
		return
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
