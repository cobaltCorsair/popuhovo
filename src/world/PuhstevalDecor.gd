class_name PuhstevalDecor
extends Node2D

## Festive overhead bunting pennants, themed paper lanterns, dynamic plaza lights,
## and floating sparkles around Popuhovo's central plaza (832, 576) during
## seasonal calendar festivals, manual Puhsteval, and village birthdays.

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

const THEME_PALETTES: Dictionary = {
	"spring_maslenitsa": {
		"pennants": [
			Color(1.00, 0.56, 0.72, 1.0),  # Cherry pink
			Color(1.00, 0.84, 0.30, 1.0),  # Buttercup gold
			Color(0.48, 0.90, 0.72, 1.0),  # Meadow mint
			Color(0.52, 0.80, 1.00, 1.0),  # Sky blue
			Color(0.78, 0.64, 0.98, 1.0),  # Lilac
		],
		"lantern_a_body": Color(1.00, 0.54, 0.70, 0.98),
		"lantern_a_core": Color(1.00, 0.95, 0.96, 0.98),
		"lantern_a_glow": Color(1.00, 0.62, 0.76, 1.0),
		"lantern_b_body": Color(1.00, 0.82, 0.30, 0.98),
		"lantern_b_core": Color(1.00, 0.98, 0.80, 0.98),
		"lantern_b_glow": Color(1.00, 0.86, 0.40, 1.0),
		"sparkle_cols": [
			Color(1.00, 0.68, 0.82, 1.0),
			Color(1.00, 0.88, 0.44, 1.0),
			Color(0.62, 0.95, 0.80, 1.0),
		],
		"sparkle_mode": "petal",
		"finial": Color(1.00, 0.86, 0.40, 0.98),
		"light_a": Color(1.00, 0.76, 0.82, 1.0),
		"light_b": Color(1.00, 0.88, 0.48, 1.0),
	},
	"spring_wreath": {
		"pennants": [
			Color(1.00, 0.56, 0.72, 1.0),  # Cherry pink
			Color(1.00, 0.84, 0.30, 1.0),  # Buttercup gold
			Color(0.48, 0.90, 0.72, 1.0),  # Meadow mint
			Color(0.52, 0.80, 1.00, 1.0),  # Sky blue
			Color(0.78, 0.64, 0.98, 1.0),  # Lilac
		],
		"lantern_a_body": Color(0.54, 0.88, 0.74, 0.98),
		"lantern_a_core": Color(0.92, 1.00, 0.94, 0.98),
		"lantern_a_glow": Color(0.62, 0.96, 0.82, 1.0),
		"lantern_b_body": Color(1.00, 0.60, 0.76, 0.98),
		"lantern_b_core": Color(1.00, 0.95, 0.96, 0.98),
		"lantern_b_glow": Color(1.00, 0.70, 0.82, 1.0),
		"sparkle_cols": [
			Color(1.00, 0.70, 0.84, 1.0),
			Color(1.00, 0.90, 0.46, 1.0),
			Color(0.66, 0.86, 1.00, 1.0),
		],
		"sparkle_mode": "petal",
		"finial": Color(1.00, 0.86, 0.46, 0.98),
		"light_a": Color(0.78, 0.98, 0.84, 1.0),
		"light_b": Color(1.00, 0.82, 0.64, 1.0),
	},
	"summer_lanterns": {
		"pennants": [
			Color(1.00, 0.76, 0.24, 1.0),  # Golden firefly amber
			Color(0.32, 0.88, 0.88, 1.0),  # Turquoise crystal
			Color(0.96, 0.44, 0.56, 1.0),  # Berry rose
			Color(1.00, 0.68, 0.44, 1.0),  # Warm peach
			Color(1.00, 0.90, 0.50, 1.0),  # Sunlit butter
		],
		"lantern_a_body": Color(1.00, 0.76, 0.22, 0.98),
		"lantern_a_core": Color(1.00, 0.97, 0.74, 0.98),
		"lantern_a_glow": Color(1.00, 0.84, 0.34, 1.0),
		"lantern_b_body": Color(0.30, 0.86, 0.88, 0.98),
		"lantern_b_core": Color(0.86, 1.00, 1.00, 0.98),
		"lantern_b_glow": Color(0.42, 0.94, 0.96, 1.0),
		"sparkle_cols": [
			Color(1.00, 0.88, 0.36, 1.0),
			Color(0.46, 0.96, 0.94, 1.0),
			Color(1.00, 0.74, 0.52, 1.0),
		],
		"sparkle_mode": "firefly",
		"finial": Color(1.00, 0.86, 0.36, 0.98),
		"light_a": Color(1.00, 0.82, 0.36, 1.0),
		"light_b": Color(0.56, 0.94, 0.94, 1.0),
	},
	"summer_contest": {
		"pennants": [
			Color(1.00, 0.78, 0.24, 1.0),  # Golden firefly amber
			Color(0.34, 0.88, 0.88, 1.0),  # Turquoise crystal
			Color(0.98, 0.44, 0.56, 1.0),  # Berry rose
			Color(1.00, 0.68, 0.44, 1.0),  # Warm peach
			Color(1.00, 0.90, 0.38, 1.0),  # Medal gold
		],
		"lantern_a_body": Color(1.00, 0.76, 0.24, 0.98),
		"lantern_a_core": Color(1.00, 0.97, 0.76, 0.98),
		"lantern_a_glow": Color(1.00, 0.84, 0.36, 1.0),
		"lantern_b_body": Color(0.98, 0.46, 0.58, 0.98),
		"lantern_b_core": Color(1.00, 0.93, 0.90, 0.98),
		"lantern_b_glow": Color(1.00, 0.58, 0.68, 1.0),
		"sparkle_cols": [
			Color(1.00, 0.88, 0.36, 1.0),
			Color(0.46, 0.96, 0.92, 1.0),
			Color(1.00, 0.60, 0.72, 1.0),
		],
		"sparkle_mode": "firefly",
		"finial": Color(1.00, 0.88, 0.34, 0.98),
		"light_a": Color(1.00, 0.84, 0.38, 1.0),
		"light_b": Color(1.00, 0.70, 0.62, 1.0),
	},
	"autumn_puhsteval": {
		"pennants": [
			Color(0.98, 0.44, 0.48, 1.0),  # Berry rose
			Color(1.00, 0.80, 0.30, 1.0),  # Sun gold
			Color(0.98, 0.62, 0.36, 1.0),  # Warm apricot
			Color(0.76, 0.62, 0.96, 1.0),  # Lavender
			Color(0.44, 0.84, 0.78, 1.0),  # Mint teal
		],
		"lantern_a_body": Color(0.96, 0.44, 0.54, 0.98),
		"lantern_a_core": Color(1.00, 0.92, 0.88, 0.96),
		"lantern_a_glow": Color(1.00, 0.58, 0.66, 1.0),
		"lantern_b_body": Color(0.98, 0.70, 0.24, 0.98),
		"lantern_b_core": Color(1.00, 0.96, 0.76, 0.98),
		"lantern_b_glow": Color(1.00, 0.82, 0.36, 1.0),
		"sparkle_cols": [
			Color(1.00, 0.58, 0.70, 1.0),
			Color(1.00, 0.86, 0.36, 1.0),
			Color(1.00, 0.70, 0.44, 1.0),
		],
		"sparkle_mode": "star",
		"finial": Color(0.98, 0.80, 0.34, 0.98),
		"light_a": Color(1.00, 0.70, 0.54, 1.0),
		"light_b": Color(1.00, 0.82, 0.38, 1.0),
	},
	"autumn_halloween": {
		"pennants": [
			Color(0.98, 0.50, 0.16, 1.0),  # Cozy pumpkin orange
			Color(1.00, 0.78, 0.24, 1.0),  # Golden candle amber
			Color(0.56, 0.40, 0.82, 1.0),  # Twilight violet
			Color(0.32, 0.74, 0.52, 1.0),  # Mossy emerald
			Color(0.96, 0.62, 0.20, 1.0),  # Marigold glow
		],
		"lantern_a_body": Color(0.96, 0.46, 0.14, 0.98),
		"lantern_a_core": Color(1.00, 0.92, 0.64, 0.98),
		"lantern_a_glow": Color(1.00, 0.62, 0.22, 1.0),
		"lantern_b_body": Color(0.62, 0.42, 0.86, 0.98),
		"lantern_b_core": Color(1.00, 0.90, 0.56, 0.98),
		"lantern_b_glow": Color(0.98, 0.76, 0.32, 1.0),
		"sparkle_cols": [
			Color(1.00, 0.72, 0.24, 1.0),
			Color(1.00, 0.86, 0.40, 1.0),
			Color(0.54, 0.94, 0.68, 1.0),
		],
		"sparkle_mode": "firefly",
		"finial": Color(1.00, 0.68, 0.24, 0.98),
		"light_a": Color(1.00, 0.64, 0.22, 1.0),
		"light_b": Color(1.00, 0.80, 0.34, 1.0),
	},
	"winter_puhyolka": {
		"pennants": [
			Color(0.88, 0.24, 0.30, 1.0),  # Festive crimson
			Color(0.24, 0.64, 0.40, 1.0),  # Evergreen holly
			Color(0.70, 0.88, 1.00, 1.0),  # Frost silver-blue
			Color(1.00, 0.84, 0.34, 1.0),  # Warm gold starlight
			Color(0.96, 0.97, 1.00, 1.0),  # Snow cream
		],
		"lantern_a_body": Color(0.90, 0.24, 0.30, 0.98),
		"lantern_a_core": Color(1.00, 0.94, 0.78, 0.98),
		"lantern_a_glow": Color(1.00, 0.52, 0.44, 1.0),
		"lantern_b_body": Color(1.00, 0.82, 0.30, 0.98),
		"lantern_b_core": Color(1.00, 0.99, 0.86, 0.98),
		"lantern_b_glow": Color(1.00, 0.90, 0.52, 1.0),
		"sparkle_cols": [
			Color(0.82, 0.94, 1.00, 1.0),
			Color(1.00, 0.90, 0.52, 1.0),
			Color(1.00, 1.00, 1.00, 1.0),
		],
		"sparkle_mode": "snowflake",
		"finial": Color(1.00, 0.88, 0.40, 0.98),
		"light_a": Color(1.00, 0.84, 0.46, 1.0),
		"light_b": Color(0.80, 0.92, 1.00, 1.0),
	},
	"winter_valentine_fire": {
		"pennants": [
			Color(0.96, 0.36, 0.54, 1.0),  # Strawberry rose
			Color(1.00, 0.44, 0.22, 1.0),  # Ruby fire-orange
			Color(1.00, 0.82, 0.32, 1.0),  # Warm gold
			Color(1.00, 0.74, 0.84, 1.0),  # Soft blush pink
			Color(0.92, 0.26, 0.42, 1.0),  # Berry crimson
		],
		"lantern_a_body": Color(0.96, 0.34, 0.52, 0.98),
		"lantern_a_core": Color(1.00, 0.92, 0.94, 0.98),
		"lantern_a_glow": Color(1.00, 0.54, 0.68, 1.0),
		"lantern_b_body": Color(1.00, 0.46, 0.20, 0.98),
		"lantern_b_core": Color(1.00, 0.94, 0.72, 0.98),
		"lantern_b_glow": Color(1.00, 0.64, 0.30, 1.0),
		"sparkle_cols": [
			Color(1.00, 0.48, 0.66, 1.0),
			Color(1.00, 0.62, 0.28, 1.0),
			Color(1.00, 0.88, 0.46, 1.0),
		],
		"sparkle_mode": "heart_spark",
		"finial": Color(1.00, 0.82, 0.36, 0.98),
		"light_a": Color(1.00, 0.62, 0.70, 1.0),
		"light_b": Color(1.00, 0.66, 0.30, 1.0),
	},
	"birthday": {
		"pennants": [
			Color(1.00, 0.52, 0.72, 1.0),  # Cheerful rose-pink
			Color(1.00, 0.86, 0.38, 1.0),  # Buttercream gold
			Color(0.48, 0.82, 1.00, 1.0),  # Sky-blue
			Color(0.46, 0.90, 0.74, 1.0),  # Mint confetti
			Color(0.82, 0.66, 1.00, 1.0),  # Pastel lilac
		],
		"lantern_a_body": Color(1.00, 0.52, 0.72, 0.98),
		"lantern_a_core": Color(1.00, 0.96, 0.94, 0.98),
		"lantern_a_glow": Color(1.00, 0.64, 0.80, 1.0),
		"lantern_b_body": Color(1.00, 0.84, 0.38, 0.98),
		"lantern_b_core": Color(1.00, 0.98, 0.84, 0.98),
		"lantern_b_glow": Color(1.00, 0.88, 0.48, 1.0),
		"sparkle_cols": [
			Color(1.00, 0.56, 0.76, 1.0),
			Color(1.00, 0.88, 0.42, 1.0),
			Color(0.54, 0.86, 1.00, 1.0),
			Color(0.52, 0.94, 0.76, 1.0),
		],
		"sparkle_mode": "confetti",
		"finial": Color(1.00, 0.88, 0.42, 0.98),
		"light_a": Color(1.00, 0.76, 0.82, 1.0),
		"light_b": Color(1.00, 0.88, 0.52, 1.0),
	},
}

const SPARKLE_COUNT := 28

var _festival_active: bool = false
var _active_theme: String = "autumn_puhsteval"
var _time: float = 0.0
var _garlands: Array[Dictionary] = []
var _lanterns: Array[Dictionary] = []
var _sparkles: Array[Dictionary] = []


func _init() -> void:
	z_index = 14


func _ready() -> void:
	z_index = 14
	_build_decor_layout()
	if not EventBus.festival_changed.is_connected(_on_festival_changed):
		EventBus.festival_changed.connect(_on_festival_changed)
	if not EventBus.calendar_event_changed.is_connected(_on_calendar_event_changed):
		EventBus.calendar_event_changed.connect(_on_calendar_event_changed)
	if not EventBus.day_changed.is_connected(_on_day_changed):
		EventBus.day_changed.connect(_on_day_changed)
	if not EventBus.game_loaded.is_connected(_refresh_decor_state):
		EventBus.game_loaded.connect(_refresh_decor_state)
	_refresh_decor_state()


func _on_festival_changed(_active: bool) -> void:
	_refresh_decor_state()


func _on_calendar_event_changed(_event_id: String) -> void:
	_refresh_decor_state()


func _on_day_changed(_day: int, _season: String, _total: int, _year: int) -> void:
	_refresh_decor_state()


func _refresh_decor_state() -> void:
	var fest_def: Dictionary = FluffSystem.get_active_festival_def()
	var has_festival: bool = FluffSystem.is_any_festival_active() or not fest_def.is_empty()
	var has_birthday: bool = not FluffSystem.get_today_birthdays().is_empty()
	_festival_active = has_festival or has_birthday
	visible = _festival_active
	if has_festival:
		var theme_id: String = str(fest_def.get("theme", "autumn_puhsteval"))
		_active_theme = theme_id if THEME_PALETTES.has(theme_id) else "autumn_puhsteval"
	elif has_birthday:
		_active_theme = "birthday"
	else:
		_active_theme = "autumn_puhsteval"
	queue_redraw()


func _get_theme_palette() -> Dictionary:
	var raw: Variant = THEME_PALETTES.get(_active_theme, THEME_PALETTES["autumn_puhsteval"])
	if typeof(raw) == TYPE_DICTIONARY:
		return raw as Dictionary
	return THEME_PALETTES["autumn_puhsteval"] as Dictionary


func get_dynamic_lights() -> Array[Dictionary]:
	var lights: Array[Dictionary] = []
	if not _festival_active or not visible or _lanterns.is_empty():
		return lights
	var pal: Dictionary = _get_theme_palette()
	var col_a_raw: Variant = pal.get("light_a", Color(1.0, 0.78, 0.44, 1.0))
	var col_b_raw: Variant = pal.get("light_b", Color(1.0, 0.84, 0.42, 1.0))
	var col_a: Color = (col_a_raw as Color) if col_a_raw is Color else Color(1.0, 0.78, 0.44, 1.0)
	var col_b: Color = (col_b_raw as Color) if col_b_raw is Color else Color(1.0, 0.84, 0.42, 1.0)
	for lantern: Dictionary in _lanterns:
		var g_idx: int = int(lantern.get("garland_idx", 0))
		if g_idx < 0 or g_idx >= _garlands.size():
			continue
		var g: Dictionary = _garlands[g_idx]
		var anchor: Vector2 = _garland_point(g, float(lantern.get("t", 0.5)))
		var phase: float = float(lantern.get("phase", 0.0))
		var swing: float = sin(_time * 2.1 + phase) * 0.16
		var cord_len: float = 10.0
		var center: Vector2 = anchor + Vector2(sin(swing) * cord_len, cos(swing) * cord_len + 4.0)
		var pulse: float = 0.88 + 0.12 * sin(_time * 3.4 + phase)
		var is_alt: bool = bool(lantern.get("is_rose", false))
		lights.append({
			"pos": global_position + center,
			"radius": 62.0,
			"color": col_a if is_alt else col_b,
			"strength": 0.74 * pulse,
		})
	return lights


func _process(delta: float) -> void:
	if not _festival_active or not visible:
		return
	_time += delta
	var pal: Dictionary = _get_theme_palette()
	var mode: String = str(pal.get("sparkle_mode", "star"))
	var drifts_down: bool = (mode == "petal" or mode == "snowflake")
	for sp: Dictionary in _sparkles:
		var pos: Vector2 = sp["pos"] as Vector2
		var spd: float = float(sp["rise_speed"])
		if drifts_down:
			pos.y += spd * 0.78 * delta
			pos.x += (sin(_time * float(sp["sway_freq"]) + float(sp["phase"])) * float(sp["sway_amp"]) + 4.5) * delta
			if pos.y > 642.0:
				pos.y = 462.0
				pos.x = 690.0 + fposmod(pos.x - 690.0 + 53.0, 290.0)
			if pos.x > 982.0:
				pos.x = 690.0
		else:
			var rise_mult: float = 0.45 if mode == "firefly" else (1.15 if mode == "heart_spark" else 1.0)
			pos.y -= spd * rise_mult * delta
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
	var lantern_t: Array[float] = [0.30, 0.70]
	var idx: int = 0
	for g_idx in range(_garlands.size()):
		for t_val: float in lantern_t:
			_lanterns.append({
				"garland_idx": g_idx,
				"t": t_val,
				"is_rose": (idx % 2 == 1),
				"phase": float(idx) * 0.85,
			})
			idx += 1

	var rng := RandomNumberGenerator.new()
	rng.seed = 0x50554853  # Deterministic seed ("PUHS")
	_sparkles.clear()
	for i in range(SPARKLE_COUNT):
		var angle: float = rng.randf_range(0.0, TAU)
		var dist_x: float = rng.randf_range(0.0, 145.0)
		var dist_y: float = rng.randf_range(-95.0, 72.0)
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
			"color_idx": i,
			"size": 2.0 if (i % 4 == 0) else 1.5,
		})


func _garland_point(g: Dictionary, t: float) -> Vector2:
	var a: Vector2 = g["a"] as Vector2
	var b: Vector2 = g["b"] as Vector2
	var sag: float = float(g["sag"])
	var phase: float = float(g["phase"])
	var base: Vector2 = a.lerp(b, t)
	var arc: float = sin(t * PI)
	var wind: float = sin(_time * 1.65 + phase + t * 2.2) * 3.2 * arc
	return Vector2(base.x + wind * 0.45, base.y + sag * arc + wind * 0.25)


func _draw_anchor_posts() -> void:
	var pal: Dictionary = _get_theme_palette()
	var finial_raw: Variant = pal.get("finial", Color(0.98, 0.80, 0.34, 0.98))
	var finial: Color = (finial_raw as Color) if finial_raw is Color else Color(0.98, 0.80, 0.34, 0.98)
	for i in range(4):
		var top: Vector2 = ANCHOR_POSTS[i]
		var wood_dark := Color(0.36, 0.22, 0.14, 0.92)
		var wood_light := Color(0.56, 0.37, 0.22, 0.95)
		draw_rect(Rect2(top.x - 2.0, top.y - 2.0, 4.0, 26.0), wood_dark)
		draw_rect(Rect2(top.x - 1.0, top.y - 1.0, 2.0, 24.0), wood_light)
		draw_circle(top + Vector2(0.0, -3.0), 2.5, finial)


func _draw_garlands_and_bunting() -> void:
	var pal: Dictionary = _get_theme_palette()
	var pennants_raw: Variant = pal.get("pennants", PENNANT_COLORS)
	var pennant_cols: Array = (pennants_raw as Array) if typeof(pennants_raw) == TYPE_ARRAY and not (pennants_raw as Array).is_empty() else PENNANT_COLORS
	var cord_col := Color(0.42, 0.28, 0.18, 0.92)
	var cord_hi := Color(0.76, 0.60, 0.42, 0.60)
	var steps: int = 18

	for g_idx in range(_garlands.size()):
		var g: Dictionary = _garlands[g_idx]
		var pts := PackedVector2Array()
		pts.resize(steps + 1)
		for s in range(steps + 1):
			pts[s] = _garland_point(g, float(s) / float(steps))
		draw_polyline(pts, cord_col, 1.5, false)
		draw_polyline(pts, cord_hi, 1.0, false)

		var pennant_count: int = int(g["pennants"])
		for p in range(pennant_count):
			var t: float = float(p + 1) / float(pennant_count + 1)
			var p_left: Vector2 = _garland_point(g, clampf(t - 0.025, 0.0, 1.0))
			var p_right: Vector2 = _garland_point(g, clampf(t + 0.025, 0.0, 1.0))
			var mid: Vector2 = (p_left + p_right) * 0.5
			var flutter: float = sin(_time * 3.1 + float(p) * 0.9 + float(g_idx)) * 2.4
			var tip := Vector2(mid.x + flutter, mid.y + 10.5)
			var col_raw: Variant = pennant_cols[(p + g_idx * 2) % pennant_cols.size()]
			var col: Color = (col_raw as Color) if col_raw is Color else PENNANT_COLORS[0]
			var tri := PackedVector2Array([p_left, p_right, tip])
			draw_colored_polygon(tri, col)
			draw_line(p_left, tip, Color(col.r * 0.72, col.g * 0.72, col.b * 0.72, 0.85), 1.0, false)


func _draw_lanterns() -> void:
	var pal: Dictionary = _get_theme_palette()
	var body_a_raw: Variant = pal.get("lantern_a_body", Color(0.96, 0.44, 0.54, 0.98))
	var core_a_raw: Variant = pal.get("lantern_a_core", Color(1.0, 0.92, 0.88, 0.96))
	var glow_a_raw: Variant = pal.get("lantern_a_glow", Color(1.0, 0.58, 0.66, 1.0))
	var body_b_raw: Variant = pal.get("lantern_b_body", Color(0.98, 0.70, 0.24, 0.98))
	var core_b_raw: Variant = pal.get("lantern_b_core", Color(1.0, 0.96, 0.76, 0.98))
	var glow_b_raw: Variant = pal.get("lantern_b_glow", Color(1.0, 0.82, 0.36, 1.0))
	var body_a: Color = (body_a_raw as Color) if body_a_raw is Color else Color(0.96, 0.44, 0.54, 0.98)
	var core_a: Color = (core_a_raw as Color) if core_a_raw is Color else Color(1.0, 0.92, 0.88, 0.96)
	var glow_a: Color = (glow_a_raw as Color) if glow_a_raw is Color else Color(1.0, 0.58, 0.66, 1.0)
	var body_b: Color = (body_b_raw as Color) if body_b_raw is Color else Color(0.98, 0.70, 0.24, 0.98)
	var core_b: Color = (core_b_raw as Color) if core_b_raw is Color else Color(1.0, 0.96, 0.76, 0.98)
	var glow_b: Color = (glow_b_raw as Color) if glow_b_raw is Color else Color(1.0, 0.82, 0.36, 1.0)
	var finial_raw: Variant = pal.get("finial", Color(0.98, 0.80, 0.34, 0.88))
	var tassel_col: Color = (finial_raw as Color) if finial_raw is Color else Color(0.98, 0.80, 0.34, 0.88)

	for lantern: Dictionary in _lanterns:
		var g: Dictionary = _garlands[int(lantern["garland_idx"])]
		var anchor: Vector2 = _garland_point(g, float(lantern["t"]))
		var phase: float = float(lantern["phase"])
		var swing: float = sin(_time * 2.1 + phase) * 0.16
		var cord_len: float = 10.0
		var center: Vector2 = anchor + Vector2(sin(swing) * cord_len, cos(swing) * cord_len + 4.0)
		var pulse: float = 0.85 + 0.15 * sin(_time * 3.4 + phase)
		var is_alt: bool = bool(lantern["is_rose"])

		var base_glow: Color = glow_a if is_alt else glow_b
		var halo_col := Color(base_glow.r, base_glow.g, base_glow.b, 0.15 * pulse)
		var glow_col := Color(base_glow.r, base_glow.g, base_glow.b, 0.30 * pulse)
		var body_col: Color = body_a if is_alt else body_b
		var core_col: Color = core_a if is_alt else core_b

		draw_circle(center, 18.0, halo_col)
		draw_circle(center, 10.5, glow_col)
		draw_line(anchor, center + Vector2(0.0, -5.0), Color(0.32, 0.20, 0.14, 0.92), 1.0, false)

		# Paper lantern body + top/bottom caps + rib highlight
		draw_rect(Rect2(center.x - 4.0, center.y - 5.0, 8.0, 10.0), body_col)
		draw_rect(Rect2(center.x - 5.0, center.y - 3.5, 10.0, 7.0), body_col)
		draw_rect(Rect2(center.x - 2.5, center.y - 2.5, 5.0, 5.0), core_col)
		draw_rect(Rect2(center.x - 3.0, center.y - 6.0, 6.0, 1.5), Color(0.28, 0.18, 0.12, 0.95))
		draw_rect(Rect2(center.x - 3.0, center.y + 4.5, 6.0, 1.5), Color(0.28, 0.18, 0.12, 0.95))
		draw_line(center + Vector2(0.0, 6.0), center + Vector2(0.0, 9.0), Color(tassel_col.r, tassel_col.g, tassel_col.b, 0.88), 1.0, false)


func _draw_sparkles() -> void:
	var pal: Dictionary = _get_theme_palette()
	var mode: String = str(pal.get("sparkle_mode", "star"))
	var cols_raw: Variant = pal.get("sparkle_cols", [])
	var cols: Array = (cols_raw as Array) if typeof(cols_raw) == TYPE_ARRAY and not (cols_raw as Array).is_empty() else [
		Color(1.0, 0.58, 0.70, 1.0),
		Color(1.0, 0.86, 0.36, 1.0),
	]

	for sp: Dictionary in _sparkles:
		var pos: Vector2 = sp["pos"] as Vector2
		var phase: float = float(sp["phase"])
		var twinkle: float = 0.5 + 0.5 * sin(_time * float(sp["twinkle_speed"]) + phase)
		var alpha: float = lerpf(0.28, 0.95, twinkle)
		var size: float = float(sp["size"]) * lerpf(0.75, 1.25, twinkle)
		var c_idx: int = int(sp.get("color_idx", 0)) % cols.size()
		var base_raw: Variant = cols[c_idx]
		var base_col: Color = (base_raw as Color) if base_raw is Color else Color(1.0, 0.86, 0.36, 1.0)
		var col := Color(base_col.r, base_col.g, base_col.b, alpha)

		match mode:
			"petal":
				# Drifting spring blossom petal with tiny sparkle glint
				var tilt: float = sin(_time * 2.5 + phase) * 1.4
				draw_circle(pos, size * 1.25, Color(col.r, col.g, col.b, alpha * 0.22))
				draw_rect(Rect2(pos.x - size * 1.1, pos.y - size * 0.55, size * 2.2, size * 1.1), col)
				draw_rect(Rect2(pos.x - size * 0.4 + tilt * 0.3, pos.y - size * 0.8, size * 1.0, size * 1.5), Color(1.0, 0.96, 0.98, alpha * 0.78))
			"firefly":
				# Soft glowing summer / halloween firefly orb
				draw_circle(pos, size * 2.6, Color(col.r, col.g, col.b, alpha * 0.16))
				draw_circle(pos, size * 1.4, Color(col.r, col.g, col.b, alpha * 0.42))
				draw_rect(Rect2(pos - Vector2(0.9, 0.9), Vector2(1.8, 1.8)), Color(1.0, 0.99, 0.86, alpha))
			"snowflake":
				# Crisp twinkling snowflake spark
				draw_circle(pos, size * 1.5, Color(col.r, col.g, col.b, alpha * 0.22))
				draw_line(pos + Vector2(-size * 1.6, 0.0), pos + Vector2(size * 1.6, 0.0), col, 1.0, false)
				draw_line(pos + Vector2(0.0, -size * 1.6), pos + Vector2(0.0, size * 1.6), col, 1.0, false)
				var diag: float = size * 1.05
				draw_line(pos + Vector2(-diag, -diag), pos + Vector2(diag, diag), Color(col.r, col.g, col.b, alpha * 0.72), 1.0, false)
				draw_line(pos + Vector2(-diag, diag), pos + Vector2(diag, -diag), Color(col.r, col.g, col.b, alpha * 0.72), 1.0, false)
				draw_rect(Rect2(pos - Vector2(0.75, 0.75), Vector2(1.5, 1.5)), Color(1.0, 1.0, 1.0, alpha))
			"heart_spark":
				# Rising tiny pixel hearts & golden firework sparks
				if c_idx == 0:
					var cx: float = floorf(pos.x)
					var cy: float = floorf(pos.y)
					draw_circle(pos, size * 1.5, Color(col.r, col.g, col.b, alpha * 0.22))
					draw_rect(Rect2(cx - 2.0, cy - 1.0, 2.0, 1.5), col)
					draw_rect(Rect2(cx + 1.0, cy - 1.0, 2.0, 1.5), col)
					draw_rect(Rect2(cx - 2.0, cy, 5.0, 1.5), col)
					draw_rect(Rect2(cx - 1.0, cy + 1.5, 3.0, 1.0), col)
					draw_rect(Rect2(cx, cy + 2.5, 1.0, 1.0), col)
				else:
					draw_circle(pos, size * 1.8, Color(col.r, col.g, col.b, alpha * 0.24))
					draw_line(pos + Vector2(-size * 1.6, 0.0), pos + Vector2(size * 1.6, 0.0), col, 1.0, false)
					draw_line(pos + Vector2(0.0, -size * 1.6), pos + Vector2(0.0, size * 1.6), col, 1.0, false)
					draw_rect(Rect2(pos - Vector2(0.75, 0.75), Vector2(1.5, 1.5)), Color(1.0, 0.98, 0.88, alpha))
			"confetti":
				# Celebratory birthday confetti & sparkle glints
				if c_idx % 2 == 0:
					var flip_w: float = 1.2 + absf(sin(_time * 4.0 + phase)) * 1.8
					draw_rect(Rect2(pos.x - flip_w * 0.5, pos.y - 1.2, flip_w, 2.4), col)
				else:
					draw_circle(pos, size * 1.4, Color(col.r, col.g, col.b, alpha * 0.24))
					draw_line(pos + Vector2(-size * 1.4, 0.0), pos + Vector2(size * 1.4, 0.0), col, 1.0, false)
					draw_line(pos + Vector2(0.0, -size * 1.4), pos + Vector2(0.0, size * 1.4), col, 1.0, false)
					draw_rect(Rect2(pos - Vector2(0.7, 0.7), Vector2(1.4, 1.4)), Color(1.0, 0.98, 0.92, alpha))
			_:
				draw_circle(pos, size * 1.4, Color(col.r, col.g, col.b, alpha * 0.25))
				draw_line(pos + Vector2(-size * 1.5, 0.0), pos + Vector2(size * 1.5, 0.0), col, 1.0, false)
				draw_line(pos + Vector2(0.0, -size * 1.5), pos + Vector2(0.0, size * 1.5), col, 1.0, false)
				draw_rect(Rect2(pos - Vector2(0.75, 0.75), Vector2(1.5, 1.5)), Color(1.0, 0.98, 0.90, alpha))
