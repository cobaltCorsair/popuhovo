class_name PuhstevalDecor
extends Node2D

## Festive overhead bunting pennants, warm paper lanterns, and floating sparkles
## around Popuhovo's central plaza (832, 576) during the "Пухстеваль" festival.

const PLAZA_CENTER := Vector2(832.0, 576.0)
const ANCHOR_POSTS: Array[Vector2] = [
	Vector2(694.0, 486.0),
	Vector2(972.0, 478.0),
	Vector2(978.0, 618.0),
	Vector2(702.0, 634.0),
	Vector2(832.0, 472.0),
]

const PENNANT_COLORS: Array[Color] = [
	Color(0.98, 0.44, 0.48, 1.0),  # Berry rose
	Color(1.00, 0.80, 0.30, 1.0),  # Sun gold
	Color(0.44, 0.84, 0.78, 1.0),  # Mint teal
	Color(0.98, 0.62, 0.36, 1.0),  # Warm apricot
	Color(0.76, 0.62, 0.96, 1.0),  # Lavender
]

const SPARKLE_COUNT := 28

var _festival_active: bool = false
var _time: float = 0.0
var _garlands: Array[Dictionary] = []
var _lanterns: Array[Dictionary] = []
var _sparkles: Array[Dictionary] = []


func _init() -> void:
	z_index = 14


func _ready() -> void:
	z_index = 14
	if not EventBus.festival_changed.is_connected(_on_festival_changed):
		EventBus.festival_changed.connect(_on_festival_changed)
	_build_decor_layout()
	_on_festival_changed(FluffSystem.festival_active)


func _on_festival_changed(active: bool) -> void:
	_festival_active = active
	visible = active
	queue_redraw()


func _process(delta: float) -> void:
	if not _festival_active or not visible:
		return
	_time += delta
	for sp in _sparkles:
		var pos: Vector2 = sp["pos"]
		pos.y -= float(sp["rise_speed"]) * delta
		pos.x += sin(_time * float(sp["sway_freq"]) + float(sp["phase"])) * float(sp["sway_amp"]) * delta
		if pos.y < 462.0:
			pos.y = 642.0
			pos.x = 690.0 + fposmod(pos.x - 690.0 + 53.0, 290.0)
		sp["pos"] = pos
	queue_redraw()


func _draw() -> void:
	if not _festival_active or not visible:
		return

	_draw_anchor_posts()
	_draw_garlands_and_bunting()
	_draw_lanterns()
	_draw_sparkles()


func _build_decor_layout() -> void:
	_garlands = [
		{"a": ANCHOR_POSTS[0], "b": ANCHOR_POSTS[1], "sag": 20.0, "pennants": 11, "phase": 0.2},
		{"a": ANCHOR_POSTS[0], "b": ANCHOR_POSTS[2], "sag": 26.0, "pennants": 13, "phase": 1.1},
		{"a": ANCHOR_POSTS[3], "b": ANCHOR_POSTS[1], "sag": 24.0, "pennants": 13, "phase": 2.0},
		{"a": ANCHOR_POSTS[3], "b": ANCHOR_POSTS[2], "sag": 18.0, "pennants": 11, "phase": 2.9},
	]

	# 8 lanterns (2 per garland span)
	_lanterns.clear()
	var lantern_t := [0.30, 0.70]
	var idx := 0
	for g_idx in range(_garlands.size()):
		for t_val in lantern_t:
			_lanterns.append({
				"garland_idx": g_idx,
				"t": float(t_val),
				"is_rose": (idx % 2 == 1),
				"phase": float(idx) * 0.85,
			})
			idx += 1

	var rng := RandomNumberGenerator.new()
	rng.seed = 0x50554853  # Deterministic seed ("PUHS")
	_sparkles.clear()
	for i in range(SPARKLE_COUNT):
		var angle := rng.randf_range(0.0, TAU)
		var dist_x := rng.randf_range(0.0, 145.0)
		var dist_y := rng.randf_range(-95.0, 72.0)
		var start_pos := Vector2(
			clampf(PLAZA_CENTER.x + cos(angle) * dist_x, 690.0, 980.0),
			clampf(PLAZA_CENTER.y + dist_y, 470.0, 640.0)
		)
		_sparkles.append({
			"pos": start_pos,
			"rise_speed": rng.randf_range(10.0, 22.0),
			"sway_freq": rng.randf_range(1.5, 3.0),
			"sway_amp": rng.randf_range(6.0, 14.0),
			"phase": rng.randf_range(0.0, TAU),
			"twinkle_speed": rng.randf_range(2.6, 5.2),
			"is_rose": (i % 3 == 1),
			"size": 2.0 if (i % 4 == 0) else 1.5,
		})


func _garland_point(g: Dictionary, t: float) -> Vector2:
	var a: Vector2 = g["a"]
	var b: Vector2 = g["b"]
	var sag: float = g["sag"]
	var phase: float = g["phase"]
	var base := a.lerp(b, t)
	var arc := sin(t * PI)
	var wind := sin(_time * 1.65 + phase + t * 2.2) * 3.2 * arc
	return Vector2(base.x + wind * 0.45, base.y + sag * arc + wind * 0.25)


func _draw_anchor_posts() -> void:
	for i in range(4):
		var top: Vector2 = ANCHOR_POSTS[i]
		var wood_dark := Color(0.36, 0.22, 0.14, 0.92)
		var wood_light := Color(0.56, 0.37, 0.22, 0.95)
		var finial := Color(0.98, 0.80, 0.34, 0.98)
		draw_rect(Rect2(top.x - 2.0, top.y - 2.0, 4.0, 26.0), wood_dark)
		draw_rect(Rect2(top.x - 1.0, top.y - 1.0, 2.0, 24.0), wood_light)
		draw_circle(top + Vector2(0.0, -3.0), 2.5, finial)


func _draw_garlands_and_bunting() -> void:
	var cord_col := Color(0.42, 0.28, 0.18, 0.92)
	var cord_hi := Color(0.76, 0.60, 0.42, 0.60)
	var steps := 18

	for g_idx in range(_garlands.size()):
		var g := _garlands[g_idx]
		var pts := PackedVector2Array()
		pts.resize(steps + 1)
		for s in range(steps + 1):
			pts[s] = _garland_point(g, float(s) / float(steps))
		draw_polyline(pts, cord_col, 1.5, false)
		draw_polyline(pts, cord_hi, 1.0, false)

		var pennant_count: int = g["pennants"]
		for p in range(pennant_count):
			var t := float(p + 1) / float(pennant_count + 1)
			var p_left := _garland_point(g, clampf(t - 0.025, 0.0, 1.0))
			var p_right := _garland_point(g, clampf(t + 0.025, 0.0, 1.0))
			var mid := (p_left + p_right) * 0.5
			var flutter := sin(_time * 3.1 + float(p) * 0.9 + float(g_idx)) * 2.4
			var tip := Vector2(mid.x + flutter, mid.y + 10.5)
			var col := PENNANT_COLORS[(p + g_idx * 2) % PENNANT_COLORS.size()]
			var tri := PackedVector2Array([p_left, p_right, tip])
			draw_colored_polygon(tri, col)
			draw_line(p_left, tip, Color(col.r * 0.72, col.g * 0.72, col.b * 0.72, 0.85), 1.0, false)


func _draw_lanterns() -> void:
	for lantern in _lanterns:
		var g := _garlands[int(lantern["garland_idx"])]
		var anchor := _garland_point(g, float(lantern["t"]))
		var swing := sin(_time * 2.1 + float(lantern["phase"])) * 0.16
		var cord_len := 10.0
		var center := anchor + Vector2(sin(swing) * cord_len, cos(swing) * cord_len + 4.0)
		var pulse := 0.85 + 0.15 * sin(_time * 3.4 + float(lantern["phase"]))
		var is_rose := bool(lantern["is_rose"])

		var halo_col := Color(1.0, 0.52, 0.62, 0.14 * pulse) if is_rose else Color(1.0, 0.76, 0.30, 0.15 * pulse)
		var glow_col := Color(1.0, 0.58, 0.66, 0.28 * pulse) if is_rose else Color(1.0, 0.82, 0.36, 0.30 * pulse)
		var body_col := Color(0.96, 0.44, 0.54, 0.98) if is_rose else Color(0.98, 0.70, 0.24, 0.98)
		var core_col := Color(1.0, 0.92, 0.88, 0.96) if is_rose else Color(1.0, 0.96, 0.76, 0.98)

		draw_circle(center, 18.0, halo_col)
		draw_circle(center, 10.5, glow_col)
		draw_line(anchor, center + Vector2(0.0, -5.0), Color(0.32, 0.20, 0.14, 0.92), 1.0, false)

		# Paper lantern body + top/bottom caps + rib highlight
		draw_rect(Rect2(center.x - 4.0, center.y - 5.0, 8.0, 10.0), body_col)
		draw_rect(Rect2(center.x - 5.0, center.y - 3.5, 10.0, 7.0), body_col)
		draw_rect(Rect2(center.x - 2.5, center.y - 2.5, 5.0, 5.0), core_col)
		draw_rect(Rect2(center.x - 3.0, center.y - 6.0, 6.0, 1.5), Color(0.28, 0.18, 0.12, 0.95))
		draw_rect(Rect2(center.x - 3.0, center.y + 4.5, 6.0, 1.5), Color(0.28, 0.18, 0.12, 0.95))
		draw_line(center + Vector2(0.0, 6.0), center + Vector2(0.0, 9.0), Color(0.98, 0.80, 0.34, 0.88), 1.0, false)


func _draw_sparkles() -> void:
	for sp in _sparkles:
		var pos: Vector2 = sp["pos"]
		var twinkle := 0.5 + 0.5 * sin(_time * float(sp["twinkle_speed"]) + float(sp["phase"]))
		var alpha := lerpf(0.25, 0.95, twinkle)
		var size: float = float(sp["size"]) * lerpf(0.75, 1.25, twinkle)
		var col := Color(1.0, 0.58, 0.70, alpha) if bool(sp["is_rose"]) else Color(1.0, 0.86, 0.36, alpha)
		draw_circle(pos, size * 1.4, Color(col.r, col.g, col.b, alpha * 0.25))
		draw_line(pos + Vector2(-size * 1.5, 0.0), pos + Vector2(size * 1.5, 0.0), col, 1.0, false)
		draw_line(pos + Vector2(0.0, -size * 1.5), pos + Vector2(0.0, size * 1.5), col, 1.0, false)
		draw_rect(Rect2(pos - Vector2(0.75, 0.75), Vector2(1.5, 1.5)), Color(1.0, 0.98, 0.90, alpha))
