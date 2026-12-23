class_name PuhstevalDecor
extends Node2D

## 16-bit pixel-art festive plaza decorations around Popuhovo's central plaza
## (832, 576) during seasonal calendar festivals, manual Puhsteval, and village
## birthdays: 4 carved corner double-lantern posts, animated pixel-art bunting
## garlands with hanging paper lanterns, themed ground petal/confetti scatter,
## floating atmospheric sparkles, and dynamic twilight/night plaza lighting.

const TEX_LANTERN_POST: Texture2D = preload("res://assets/original/festivals/fest_lantern_post.png")
const TEX_GARLAND_SEGMENT: Texture2D = preload("res://assets/original/festivals/fest_garland_segment.png")

const PLAZA_CENTER := Vector2(832.0, 576.0)
const ANCHOR_POSTS: Array[Vector2] = [
	Vector2(676.0, 496.0),  # NW plaza corner (base)
	Vector2(996.0, 492.0),  # NE plaza corner (base)
	Vector2(998.0, 642.0),  # SE plaza corner (base)
	Vector2(680.0, 650.0),  # SW plaza corner (base)
]

const POST_SCALE := 0.80
const POST_BASE_PX := Vector2(23.5, 70.0)
const POST_CROSSBAR_Y_OFFSET := -46.0
const POST_LEFT_LANTERN_OFF := Vector2(-11.6, -37.3)
const POST_RIGHT_LANTERN_OFF := Vector2(10.6, -37.5)

## Exact non-transparent artwork bounds inside 128x48 fest_garland_segment.png
const GARLAND_SRC_RECT := Rect2(27.0, 2.0, 73.0, 44.0)
const GARLAND_SCALE_Y := 0.72
const GARLAND_LEFT_LANTERN_LOCAL := Vector2(-19.9, 28.0)
const GARLAND_RIGHT_LANTERN_LOCAL := Vector2(18.7, 28.4)

## North archway shoulders at PlazaFestivalArch (846, 532) so north garlands frame it cleanly
const NORTH_ARCH_LEFT_SHOULDER := Vector2(815.0, 480.0)
const NORTH_ARCH_RIGHT_SHOULDER := Vector2(877.0, 480.0)

const THEME_PALETTES: Dictionary = {
	"spring_maslenitsa": {
		"garland_tint": Color(1.00, 0.93, 0.94, 1.0),  # Soft pastel rose-gold
		"post_tint": Color(1.00, 0.96, 0.95, 1.0),
		"lantern_a_glow": Color(1.00, 0.68, 0.78, 1.0),
		"lantern_b_glow": Color(1.00, 0.88, 0.44, 1.0),
		"sparkle_cols": [
			Color(1.00, 0.68, 0.82, 1.0),
			Color(1.00, 0.88, 0.44, 1.0),
			Color(0.62, 0.95, 0.80, 1.0),
		],
		"sparkle_mode": "petal",
		"scatter_mode": "blossom_petals",
		"scatter_cols": [
			Color(1.00, 0.72, 0.84, 0.88),
			Color(1.00, 0.94, 0.96, 0.85),
			Color(1.00, 0.88, 0.48, 0.82),
			Color(0.74, 0.94, 0.80, 0.78),
		],
		"finial": Color(1.00, 0.86, 0.40, 0.98),
		"light_a": Color(1.00, 0.78, 0.80, 1.0),
		"light_b": Color(1.00, 0.88, 0.48, 1.0),
	},
	"spring_wreath": {
		"garland_tint": Color(1.00, 0.94, 0.95, 1.0),  # Soft pastel rose-gold
		"post_tint": Color(1.00, 0.97, 0.96, 1.0),
		"lantern_a_glow": Color(0.66, 0.96, 0.84, 1.0),
		"lantern_b_glow": Color(1.00, 0.74, 0.84, 1.0),
		"sparkle_cols": [
			Color(1.00, 0.70, 0.84, 1.0),
			Color(1.00, 0.90, 0.46, 1.0),
			Color(0.66, 0.86, 1.00, 1.0),
		],
		"sparkle_mode": "petal",
		"scatter_mode": "blossom_petals",
		"scatter_cols": [
			Color(1.00, 0.72, 0.85, 0.88),
			Color(1.00, 0.95, 0.97, 0.85),
			Color(0.66, 0.92, 0.82, 0.82),
			Color(1.00, 0.90, 0.52, 0.82),
		],
		"finial": Color(1.00, 0.86, 0.46, 0.98),
		"light_a": Color(0.80, 0.98, 0.84, 1.0),
		"light_b": Color(1.00, 0.82, 0.64, 1.0),
	},
	"summer_lanterns": {
		"garland_tint": Color(1.00, 0.96, 0.82, 1.0),  # Golden honey
		"post_tint": Color(1.00, 0.97, 0.88, 1.0),
		"lantern_a_glow": Color(1.00, 0.86, 0.36, 1.0),
		"lantern_b_glow": Color(0.48, 0.95, 0.94, 1.0),
		"sparkle_cols": [
			Color(1.00, 0.88, 0.36, 1.0),
			Color(0.46, 0.96, 0.94, 1.0),
			Color(1.00, 0.74, 0.52, 1.0),
		],
		"sparkle_mode": "firefly",
		"scatter_mode": "summer_petals",
		"scatter_cols": [
			Color(1.00, 0.88, 0.36, 0.88),
			Color(1.00, 0.96, 0.74, 0.86),
			Color(0.56, 0.96, 0.90, 0.82),
			Color(1.00, 0.76, 0.46, 0.82),
		],
		"finial": Color(1.00, 0.86, 0.36, 0.98),
		"light_a": Color(1.00, 0.84, 0.38, 1.0),
		"light_b": Color(0.58, 0.95, 0.94, 1.0),
	},
	"summer_contest": {
		"garland_tint": Color(1.00, 0.95, 0.82, 1.0),  # Golden honey
		"post_tint": Color(1.00, 0.97, 0.88, 1.0),
		"lantern_a_glow": Color(1.00, 0.86, 0.38, 1.0),
		"lantern_b_glow": Color(1.00, 0.62, 0.70, 1.0),
		"sparkle_cols": [
			Color(1.00, 0.88, 0.36, 1.0),
			Color(0.46, 0.96, 0.92, 1.0),
			Color(1.00, 0.60, 0.72, 1.0),
		],
		"sparkle_mode": "firefly",
		"scatter_mode": "confetti",
		"scatter_cols": [
			Color(1.00, 0.86, 0.34, 0.90),
			Color(0.46, 0.92, 0.90, 0.88),
			Color(1.00, 0.58, 0.72, 0.88),
			Color(1.00, 0.95, 0.72, 0.85),
		],
		"finial": Color(1.00, 0.88, 0.34, 0.98),
		"light_a": Color(1.00, 0.84, 0.38, 1.0),
		"light_b": Color(1.00, 0.72, 0.62, 1.0),
	},
	"autumn_puhsteval": {
		"garland_tint": Color(1.00, 0.90, 0.80, 1.0),  # Warm amber-berry
		"post_tint": Color(1.00, 0.93, 0.85, 1.0),
		"lantern_a_glow": Color(1.00, 0.62, 0.58, 1.0),
		"lantern_b_glow": Color(1.00, 0.82, 0.36, 1.0),
		"sparkle_cols": [
			Color(1.00, 0.58, 0.70, 1.0),
			Color(1.00, 0.86, 0.36, 1.0),
			Color(1.00, 0.70, 0.44, 1.0),
		],
		"sparkle_mode": "star",
		"scatter_mode": "maple_leaves",
		"scatter_cols": [
			Color(0.90, 0.30, 0.24, 0.90),
			Color(0.98, 0.62, 0.20, 0.90),
			Color(1.00, 0.82, 0.28, 0.88),
			Color(0.84, 0.42, 0.22, 0.86),
		],
		"finial": Color(0.98, 0.80, 0.34, 0.98),
		"light_a": Color(1.00, 0.72, 0.48, 1.0),
		"light_b": Color(1.00, 0.82, 0.38, 1.0),
	},
	"autumn_halloween": {
		"garland_tint": Color(0.96, 0.84, 0.94, 1.0),  # Pumpkin-amber-violet
		"post_tint": Color(0.97, 0.88, 0.92, 1.0),
		"lantern_a_glow": Color(1.00, 0.62, 0.22, 1.0),
		"lantern_b_glow": Color(0.86, 0.64, 1.00, 1.0),
		"sparkle_cols": [
			Color(1.00, 0.72, 0.24, 1.0),
			Color(1.00, 0.86, 0.40, 1.0),
			Color(0.54, 0.94, 0.68, 1.0),
		],
		"sparkle_mode": "firefly",
		"scatter_mode": "maple_leaves",
		"scatter_cols": [
			Color(0.98, 0.48, 0.16, 0.92),
			Color(0.68, 0.44, 0.88, 0.86),
			Color(1.00, 0.78, 0.26, 0.88),
			Color(0.86, 0.32, 0.22, 0.86),
		],
		"finial": Color(1.00, 0.68, 0.24, 0.98),
		"light_a": Color(1.00, 0.66, 0.24, 1.0),
		"light_b": Color(0.94, 0.76, 0.44, 1.0),
	},
	"winter_puhyolka": {
		"garland_tint": Color(0.90, 0.94, 1.00, 1.0),  # Icy snow-crimson
		"post_tint": Color(0.92, 0.96, 1.00, 1.0),
		"lantern_a_glow": Color(1.00, 0.54, 0.48, 1.0),
		"lantern_b_glow": Color(1.00, 0.90, 0.52, 1.0),
		"sparkle_cols": [
			Color(0.82, 0.94, 1.00, 1.0),
			Color(1.00, 0.90, 0.52, 1.0),
			Color(1.00, 1.00, 1.00, 1.0),
		],
		"sparkle_mode": "snowflake",
		"scatter_mode": "frost_crystals",
		"scatter_cols": [
			Color(0.84, 0.95, 1.00, 0.90),
			Color(1.00, 1.00, 1.00, 0.92),
			Color(0.68, 0.88, 1.00, 0.84),
			Color(1.00, 0.90, 0.54, 0.82),
		],
		"finial": Color(1.00, 0.88, 0.40, 0.98),
		"light_a": Color(1.00, 0.84, 0.46, 1.0),
		"light_b": Color(0.80, 0.92, 1.00, 1.0),
	},
	"winter_valentine_fire": {
		"garland_tint": Color(1.00, 0.88, 0.92, 1.0),  # Warm rose-gold
		"post_tint": Color(1.00, 0.92, 0.94, 1.0),
		"lantern_a_glow": Color(1.00, 0.56, 0.70, 1.0),
		"lantern_b_glow": Color(1.00, 0.68, 0.34, 1.0),
		"sparkle_cols": [
			Color(1.00, 0.48, 0.66, 1.0),
			Color(1.00, 0.62, 0.28, 1.0),
			Color(1.00, 0.88, 0.46, 1.0),
		],
		"sparkle_mode": "heart_spark",
		"scatter_mode": "rose_petals",
		"scatter_cols": [
			Color(0.98, 0.44, 0.62, 0.90),
			Color(1.00, 0.72, 0.84, 0.88),
			Color(0.92, 0.28, 0.44, 0.88),
			Color(1.00, 0.86, 0.46, 0.84),
		],
		"finial": Color(1.00, 0.82, 0.36, 0.98),
		"light_a": Color(1.00, 0.66, 0.74, 1.0),
		"light_b": Color(1.00, 0.72, 0.36, 1.0),
	},
	"birthday": {
		"garland_tint": Color(1.00, 0.92, 0.94, 1.0),  # Warm rose-gold
		"post_tint": Color(1.00, 0.95, 0.95, 1.0),
		"lantern_a_glow": Color(1.00, 0.66, 0.80, 1.0),
		"lantern_b_glow": Color(1.00, 0.88, 0.48, 1.0),
		"sparkle_cols": [
			Color(1.00, 0.56, 0.76, 1.0),
			Color(1.00, 0.88, 0.42, 1.0),
			Color(0.54, 0.86, 1.00, 1.0),
			Color(0.52, 0.94, 0.76, 1.0),
		],
		"sparkle_mode": "confetti",
		"scatter_mode": "confetti",
		"scatter_cols": [
			Color(1.00, 0.54, 0.74, 0.90),
			Color(1.00, 0.88, 0.38, 0.90),
			Color(0.52, 0.84, 1.00, 0.88),
			Color(0.50, 0.92, 0.76, 0.88),
			Color(0.84, 0.68, 1.00, 0.86),
		],
		"finial": Color(1.00, 0.88, 0.42, 0.98),
		"light_a": Color(1.00, 0.78, 0.82, 1.0),
		"light_b": Color(1.00, 0.88, 0.50, 1.0),
	},
}

const SPARKLE_COUNT := 30
const GROUND_SCATTER_COUNT := 68

var _festival_active: bool = false
var _active_theme: String = "autumn_puhsteval"
var _time: float = 0.0
var _garlands: Array[Dictionary] = []
var _sparkles: Array[Dictionary] = []
var _ground_scatter: PlazaGroundScatter


class PlazaGroundScatter extends Node2D:
	## Soft festive ground petals, maple leaves, confetti dots, or frost sparkles
	## scattered across the central plaza grass (z_index = -1, under characters).
	var scatter_mode: String = "maple_leaves"
	var scatter_cols: Array[Color] = []
	var anim_time: float = 0.0
	var _pieces: Array[Dictionary] = []

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_as_relative = false
		z_index = -1
		_build_pieces()

	func _build_pieces() -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = 0x504C5A31  # Deterministic seed ("PLZ1")
		_pieces.clear()
		var campfire_pos := Vector2(822.0, 624.0)
		var tries: int = 0
		while _pieces.size() < GROUND_SCATTER_COUNT and tries < 240:
			tries += 1
			var px: float = floorf(rng.randf_range(700.0, 975.0))
			var py: float = floorf(rng.randf_range(505.0, 640.0))
			var pt := Vector2(px, py)
			if pt.distance_to(campfire_pos) < 18.0:
				continue
			_pieces.append({
				"pos": pt,
				"col_idx": rng.randi_range(0, 15),
				"variant": rng.randi_range(0, 2),
				"phase": rng.randf_range(0.0, TAU),
				"twinkle_spd": rng.randf_range(1.8, 3.8),
			})

	func _draw() -> void:
		if not visible or scatter_cols.is_empty():
			return
		var col_count: int = scatter_cols.size()
		for piece: Dictionary in _pieces:
			var pos: Vector2 = piece["pos"] as Vector2
			var c_idx: int = int(piece["col_idx"]) % col_count
			var base: Color = scatter_cols[c_idx]
			var variant: int = int(piece["variant"])
			var phase: float = float(piece["phase"])
			var tw: float = 0.5 + 0.5 * sin(anim_time * float(piece["twinkle_spd"]) + phase)

			match scatter_mode:
				"blossom_petals":
					var col := Color(base.r, base.g, base.b, base.a * (0.86 + 0.14 * tw))
					if variant == 0:
						draw_rect(Rect2(pos.x, pos.y, 3.0, 2.0), col)
						draw_rect(Rect2(pos.x + 1.0, pos.y, 1.0, 1.0), Color(1.0, 0.98, 0.99, col.a * 0.85))
					elif variant == 1:
						draw_rect(Rect2(pos.x, pos.y, 2.0, 2.0), col)
						draw_rect(Rect2(pos.x + 1.0, pos.y + 1.0, 2.0, 1.0), col)
					else:
						draw_rect(Rect2(pos.x, pos.y, 2.0, 2.0), col)
				"summer_petals":
					var glow_a: float = base.a * lerpf(0.65, 1.0, tw)
					var col := Color(base.r, base.g, base.b, glow_a)
					if variant == 0:
						draw_circle(pos + Vector2(1.0, 1.0), 3.0, Color(base.r, base.g, base.b, 0.14 * tw))
						draw_rect(Rect2(pos.x, pos.y, 2.0, 2.0), col)
						draw_rect(Rect2(pos.x, pos.y, 1.0, 1.0), Color(1.0, 1.0, 0.90, glow_a))
					else:
						draw_rect(Rect2(pos.x, pos.y, 3.0, 2.0), col)
				"maple_leaves":
					var shade := Color(base.r * 0.62, base.g * 0.52, base.b * 0.48, base.a)
					if variant == 0:
						draw_rect(Rect2(pos.x, pos.y, 3.0, 2.0), base)
						draw_rect(Rect2(pos.x + 1.0, pos.y - 1.0, 1.0, 1.0), base)
						draw_rect(Rect2(pos.x + 2.0, pos.y + 1.0, 1.0, 1.0), shade)
					elif variant == 1:
						draw_rect(Rect2(pos.x, pos.y, 2.0, 3.0), base)
						draw_rect(Rect2(pos.x + 2.0, pos.y + 1.0, 1.0, 1.0), shade)
					else:
						draw_rect(Rect2(pos.x, pos.y, 2.0, 2.0), base)
						draw_rect(Rect2(pos.x - 1.0, pos.y + 1.0, 1.0, 1.0), shade)
				"frost_crystals":
					var a: float = lerpf(0.42, 0.96, tw)
					var col := Color(base.r, base.g, base.b, a)
					if variant == 0:
						draw_rect(Rect2(pos.x - 1.0, pos.y, 3.0, 1.0), col)
						draw_rect(Rect2(pos.x, pos.y - 1.0, 1.0, 3.0), col)
						draw_rect(Rect2(pos.x, pos.y, 1.0, 1.0), Color(1.0, 1.0, 1.0, a))
					else:
						draw_rect(Rect2(pos.x, pos.y, 2.0, 2.0), col)
						if tw > 0.65:
							draw_rect(Rect2(pos.x, pos.y, 1.0, 1.0), Color(1.0, 1.0, 1.0, a))
				"rose_petals":
					var col := Color(base.r, base.g, base.b, base.a)
					var hi := Color(1.0, 0.88, 0.92, base.a * 0.72)
					if variant == 0:
						draw_rect(Rect2(pos.x, pos.y, 3.0, 2.0), col)
						draw_rect(Rect2(pos.x + 1.0, pos.y + 2.0, 1.0, 1.0), col)
						draw_rect(Rect2(pos.x, pos.y, 1.0, 1.0), hi)
					else:
						draw_rect(Rect2(pos.x, pos.y, 2.0, 2.0), col)
						draw_rect(Rect2(pos.x + 1.0, pos.y, 1.0, 1.0), hi)
				_:
					# Festive confetti dots
					var a: float = base.a * lerpf(0.78, 1.0, tw)
					var col := Color(base.r, base.g, base.b, a)
					if variant == 0:
						draw_rect(Rect2(pos.x, pos.y, 3.0, 2.0), col)
					elif variant == 1:
						draw_rect(Rect2(pos.x, pos.y, 2.0, 3.0), col)
					else:
						draw_rect(Rect2(pos.x, pos.y, 2.0, 2.0), col)


func _init() -> void:
	z_index = 14
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _ready() -> void:
	z_index = 14
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	_ground_scatter = PlazaGroundScatter.new()
	_ground_scatter.name = "PlazaGroundScatter"
	add_child(_ground_scatter)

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

	if _ground_scatter != null:
		_ground_scatter.visible = _festival_active
		var pal: Dictionary = _get_theme_palette()
		_ground_scatter.scatter_mode = str(pal.get("scatter_mode", "maple_leaves"))
		var sc_cols: Array[Color] = []
		var raw_cols: Variant = pal.get("scatter_cols", [])
		if typeof(raw_cols) == TYPE_ARRAY:
			for c_raw: Variant in (raw_cols as Array):
				if c_raw is Color:
					sc_cols.append(c_raw as Color)
		_ground_scatter.scatter_cols = sc_cols
		_ground_scatter.queue_redraw()
	queue_redraw()


func _get_theme_palette() -> Dictionary:
	var raw: Variant = THEME_PALETTES.get(_active_theme, THEME_PALETTES["autumn_puhsteval"])
	if typeof(raw) == TYPE_DICTIONARY:
		return raw as Dictionary
	return THEME_PALETTES["autumn_puhsteval"] as Dictionary


func _palette_color(pal: Dictionary, key: String, fallback: Color) -> Color:
	var raw: Variant = pal.get(key, fallback)
	return (raw as Color) if raw is Color else fallback


func _post_crossbar(index: int) -> Vector2:
	return ANCHOR_POSTS[index] + Vector2(0.0, POST_CROSSBAR_Y_OFFSET)


func get_dynamic_lights() -> Array[Dictionary]:
	var lights: Array[Dictionary] = []
	if not _festival_active or not visible:
		return lights
	var pal: Dictionary = _get_theme_palette()
	var col_a: Color = _palette_color(pal, "light_a", Color(1.0, 0.78, 0.44, 1.0))
	var col_b: Color = _palette_color(pal, "light_b", Color(1.0, 0.84, 0.42, 1.0))

	# 1) All 4 corner carved double-lantern posts cast lush warm twilight/night pools
	for i in range(ANCHOR_POSTS.size()):
		var base: Vector2 = ANCHOR_POSTS[i]
		var pulse: float = 0.89 + 0.11 * sin(_time * 3.2 + float(i) * 1.45)
		var post_mid: Vector2 = base + (POST_LEFT_LANTERN_OFF + POST_RIGHT_LANTERN_OFF) * 0.5
		lights.append({
			"pos": global_position + post_mid,
			"radius": 78.0,
			"color": col_b if (i % 2 == 0) else col_a,
			"strength": 0.88 * pulse,
		})

	# 2) Overhead north archway garland segments + side flank fairy-light cords cast warm twilight/night pools
	for g_idx in range(_garlands.size()):
		var g: Dictionary = _garlands[g_idx]
		var segs_raw: Variant = g.get("segments", [])
		if typeof(segs_raw) != TYPE_ARRAY:
			continue
		var segs: Array = segs_raw as Array
		for s_idx in range(segs.size()):
			var seg_raw: Variant = segs[s_idx]
			if typeof(seg_raw) != TYPE_DICTIONARY:
				continue
			var pose: Dictionary = _compute_segment_pose(g, seg_raw as Dictionary, g_idx, s_idx)
			var l_pos: Vector2 = pose["left_lantern"] as Vector2
			var r_pos: Vector2 = pose["right_lantern"] as Vector2
			var lantern_mid: Vector2 = (l_pos + r_pos) * 0.5
			var phase: float = float(g.get("phase", 0.0)) + float(s_idx) * 1.35
			var pulse: float = 0.88 + 0.12 * sin(_time * 3.4 + phase)
			var use_a: bool = ((g_idx + s_idx) % 2 == 1)
			lights.append({
				"pos": global_position + lantern_mid,
				"radius": 68.0,
				"color": col_a if use_a else col_b,
				"strength": 0.78 * pulse,
			})
	var nw_top: Vector2 = _post_crossbar(0)
	var ne_top: Vector2 = _post_crossbar(1)
	var se_top: Vector2 = _post_crossbar(2)
	var sw_top: Vector2 = _post_crossbar(3)
	var flank_mids: Array[Vector2] = [
		nw_top.lerp(sw_top, 0.5) + Vector2(-4.0, 0.0),
		ne_top.lerp(se_top, 0.5) + Vector2(4.0, 0.0),
	]
	for f_idx in range(flank_mids.size()):
		var f_pulse: float = 0.86 + 0.14 * sin(_time * 3.0 + float(f_idx) * 2.1)
		lights.append({
			"pos": global_position + flank_mids[f_idx],
			"radius": 64.0,
			"color": col_b if f_idx == 0 else col_a,
			"strength": 0.68 * f_pulse,
		})
	return lights


func _process(delta: float) -> void:
	if not _festival_active or not visible:
		return
	_time += delta
	if _ground_scatter != null and _ground_scatter.visible:
		_ground_scatter.anim_time = _time
		_ground_scatter.queue_redraw()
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
				pos.y = 456.0
				pos.x = 690.0 + fposmod(pos.x - 690.0 + 53.0, 290.0)
			if pos.x > 982.0:
				pos.x = 690.0
		else:
			var rise_mult: float = 0.45 if mode == "firefly" else (1.15 if mode == "heart_spark" else 1.0)
			pos.y -= spd * rise_mult * delta
			pos.x += sin(_time * float(sp["sway_freq"]) + float(sp["phase"])) * float(sp["sway_amp"]) * delta
			if pos.y < 456.0:
				pos.y = 642.0
				pos.x = 690.0 + fposmod(pos.x - 690.0 + 53.0, 290.0)
		sp["pos"] = pos
	queue_redraw()


func _draw() -> void:
	if not _festival_active or not visible:
		return

	_draw_flank_fairy_cords()
	_draw_anchor_posts()
	_draw_garlands_and_bunting()
	_draw_sparkles()


func _build_decor_layout() -> void:
	var nw_top: Vector2 = _post_crossbar(0)
	var ne_top: Vector2 = _post_crossbar(1)

	# Keep the central courtyard completely open and unobstructed!
	# Sweeping 16-bit pixel-art garlands frame the North Archway symmetrically
	# (NW post -> Arch left shoulder, Arch right shoulder -> NE post) at natural gentle angles,
	# while West and East flanks are framed by glowing fairy-light cords down to SW & SE posts.
	_garlands = [
		{
			"kind": "split_arch",
			"a": nw_top + Vector2(12.0, 2.0),
			"b": ne_top + Vector2(-12.0, 2.0),
			"sag": 9.0,
			"phase": 0.2,
			"segments": [
				{
					"a_override": nw_top + Vector2(12.0, 2.0),
					"b_override": NORTH_ARCH_LEFT_SHOULDER,
					"t0": 0.03,
					"t1": 0.50,
					"sag": 9.0,
				},
				{
					"a_override": nw_top + Vector2(12.0, 2.0),
					"b_override": NORTH_ARCH_LEFT_SHOULDER,
					"t0": 0.50,
					"t1": 0.97,
					"sag": 9.0,
				},
				{
					"a_override": NORTH_ARCH_RIGHT_SHOULDER,
					"b_override": ne_top + Vector2(-12.0, 2.0),
					"t0": 0.03,
					"t1": 0.50,
					"sag": 9.0,
				},
				{
					"a_override": NORTH_ARCH_RIGHT_SHOULDER,
					"b_override": ne_top + Vector2(-12.0, 2.0),
					"t0": 0.50,
					"t1": 0.97,
					"sag": 9.0,
				},
			],
		},
	]

	var rng := RandomNumberGenerator.new()
	rng.seed = 0x50554853  # Deterministic seed ("PUHS")
	_sparkles.clear()
	for i in range(SPARKLE_COUNT):
		var angle: float = rng.randf_range(0.0, TAU)
		var dist_x: float = rng.randf_range(0.0, 145.0)
		var dist_y: float = rng.randf_range(-100.0, 72.0)
		var start_pos := Vector2(
			clampf(PLAZA_CENTER.x + cos(angle) * dist_x, 690.0, 980.0),
			clampf(PLAZA_CENTER.y + dist_y, 460.0, 640.0)
		)
		_sparkles.append({
			"pos": start_pos,
			"rise_speed": rng.randf_range(10.0, 22.0),
			"sway_freq": rng.randf_range(1.5, 3.0),
			"sway_amp": rng.randf_range(6.0, 14.0),
			"phase": rng.randf_range(0.0, TAU),
			"twinkle_speed": rng.randf_range(2.6, 5.2),
			"color_idx": i,
			"size": 2.0 if (i % 4 == 0) else 1.5,
		})


func _curve_point(a: Vector2, b: Vector2, sag: float, phase: float, t: float) -> Vector2:
	var base: Vector2 = a.lerp(b, t)
	var arc: float = sin(t * PI)
	var wind: float = sin(_time * 1.65 + phase + t * 2.2) * 2.4 * arc
	return Vector2(base.x + wind * 0.40, base.y + sag * arc + wind * 0.25)


func _compute_segment_pose(g: Dictionary, seg: Dictionary, g_idx: int, s_idx: int) -> Dictionary:
	var a: Vector2 = (seg["a_override"] as Vector2) if seg.has("a_override") else (g["a"] as Vector2)
	var b: Vector2 = (seg["b_override"] as Vector2) if seg.has("b_override") else (g["b"] as Vector2)
	var sag: float = float(seg.get("sag", g.get("sag", 14.0)))
	var phase: float = float(g.get("phase", 0.0)) + float(s_idx) * 0.9
	var t0: float = float(seg.get("t0", 0.04))
	var t1: float = float(seg.get("t1", 0.96))

	var p0: Vector2 = _curve_point(a, b, sag, phase, t0)
	var p1: Vector2 = _curve_point(a, b, sag, phase, t1)
	var span_vec: Vector2 = p1 - p0
	var span_len: float = maxf(span_vec.length(), 20.0)
	var mid: Vector2 = (p0 + p1) * 0.5
	var breeze_ang: float = sin(_time * 1.9 + phase + float(g_idx) * 0.75) * 0.026
	var angle: float = span_vec.angle() + breeze_ang
	var scale_x: float = clampf(span_len / GARLAND_SRC_RECT.size.x, 0.68, 1.15)
	var scale_y: float = GARLAND_SCALE_Y

	var left_l: Vector2 = mid + Vector2(
		GARLAND_LEFT_LANTERN_LOCAL.x * scale_x,
		GARLAND_LEFT_LANTERN_LOCAL.y * scale_y
	).rotated(angle)
	var right_l: Vector2 = mid + Vector2(
		GARLAND_RIGHT_LANTERN_LOCAL.x * scale_x,
		GARLAND_RIGHT_LANTERN_LOCAL.y * scale_y
	).rotated(angle)

	return {
		"a": a,
		"b": b,
		"sag": sag,
		"phase": phase,
		"mid": mid,
		"angle": angle,
		"scale_x": scale_x,
		"scale_y": scale_y,
		"left_lantern": left_l,
		"right_lantern": right_l,
	}


func _draw_soft_oval_shadow(center: Vector2, rx: float, ry: float, col: Color) -> void:
	for dy in range(-int(ry), int(ry) + 1):
		var ratio: float = float(dy) / maxf(1.0, ry)
		var half_w: float = floorf(rx * sqrt(maxf(0.0, 1.0 - ratio * ratio)))
		if half_w >= 1.0:
			draw_rect(Rect2(floorf(center.x - half_w), floorf(center.y + float(dy)), half_w * 2.0, 1.0), col)


func _draw_lantern_halo(center: Vector2, glow_col: Color, pulse: float, outer_r: float = 16.0) -> void:
	draw_circle(center, outer_r, Color(glow_col.r, glow_col.g, glow_col.b, 0.14 * pulse))
	draw_circle(center, outer_r * 0.58, Color(glow_col.r, glow_col.g, glow_col.b, 0.24 * pulse))
	draw_circle(center, outer_r * 0.24, Color(1.0, 0.98, 0.86, 0.22 * pulse))


func _draw_anchor_posts() -> void:
	var pal: Dictionary = _get_theme_palette()
	var post_tint: Color = _palette_color(pal, "post_tint", Color(1.0, 0.96, 0.90, 1.0))
	var glow_a: Color = _palette_color(pal, "lantern_a_glow", Color(1.0, 0.84, 0.42, 1.0))
	var glow_b: Color = _palette_color(pal, "lantern_b_glow", Color(1.0, 0.88, 0.48, 1.0))
	var tex_size: Vector2 = TEX_LANTERN_POST.get_size()
	var dst_size: Vector2 = tex_size * POST_SCALE

	for i in range(ANCHOR_POSTS.size()):
		var base: Vector2 = ANCHOR_POSTS[i]
		# Soft grounded oval shadow beneath the carved pedestal
		_draw_soft_oval_shadow(base + Vector2(0.0, -1.0), 14.0, 4.5, Color(0.08, 0.19, 0.07, 0.24))
		_draw_soft_oval_shadow(base + Vector2(0.0, -1.0), 9.0, 3.0, Color(0.07, 0.16, 0.06, 0.18))

		# Back glow halos slightly behind the lanterns for warm atmospheric bloom
		var left_pos: Vector2 = base + POST_LEFT_LANTERN_OFF
		var right_pos: Vector2 = base + POST_RIGHT_LANTERN_OFF
		var pulse_l: float = 0.86 + 0.14 * sin(_time * 3.1 + float(i) * 1.4)
		var pulse_r: float = 0.86 + 0.14 * sin(_time * 3.3 + float(i) * 1.4 + 1.1)
		var l_col: Color = glow_b if (i % 2 == 0) else glow_a
		var r_col: Color = glow_a if (i % 2 == 0) else glow_b
		draw_circle(left_pos, 18.0, Color(l_col.r, l_col.g, l_col.b, 0.11 * pulse_l))
		draw_circle(right_pos, 18.0, Color(r_col.r, r_col.g, r_col.b, 0.11 * pulse_r))

		# Crisp 16-bit carved lantern post sprite (strictly positive rect dimensions)
		var top_left := Vector2(
			floorf(base.x - POST_BASE_PX.x * POST_SCALE),
			floorf(base.y - POST_BASE_PX.y * POST_SCALE)
		)
		draw_texture_rect(TEX_LANTERN_POST, Rect2(top_left, dst_size), false, post_tint)

		# Gentle pulsing golden halos over BOTH hanging lanterns
		_draw_lantern_halo(left_pos, l_col, pulse_l, 14.5)
		_draw_lantern_halo(right_pos, r_col, pulse_r, 14.5)


func _draw_braided_cord(a: Vector2, b: Vector2, sag: float, phase: float) -> void:
	var steps: int = 16
	var pts := PackedVector2Array()
	pts.resize(steps + 1)
	for s in range(steps + 1):
		pts[s] = _curve_point(a, b, sag, phase, float(s) / float(steps))
	draw_polyline(pts, Color(0.32, 0.20, 0.12, 0.90), 2.0, false)
	draw_polyline(pts, Color(0.72, 0.56, 0.36, 0.65), 1.0, false)


func _draw_flank_fairy_cords() -> void:
	# Graceful braided fairy-light cords framing the West (NW->SW) and East (NE->SE) courtyard flanks
	# with tiny gravity-aligned glowing paper bulbs so nothing tilts sideways or blocks the center!
	var pal: Dictionary = _get_theme_palette()
	var glow_a: Color = _palette_color(pal, "lantern_a_glow", Color(1.0, 0.78, 0.44, 1.0))
	var glow_b: Color = _palette_color(pal, "lantern_b_glow", Color(1.0, 0.88, 0.52, 1.0))
	var flanks: Array[Dictionary] = [
		{"a": _post_crossbar(0) + Vector2(-2.0, 2.0), "b": _post_crossbar(3) + Vector2(-2.0, -2.0), "bow_x": -10.0, "phase": 0.6},
		{"a": _post_crossbar(1) + Vector2(2.0, 2.0), "b": _post_crossbar(2) + Vector2(2.0, -2.0), "bow_x": 10.0, "phase": 2.1},
	]
	for f_idx in range(flanks.size()):
		var fl: Dictionary = flanks[f_idx]
		var a: Vector2 = fl["a"] as Vector2
		var b: Vector2 = fl["b"] as Vector2
		var bow_x: float = float(fl["bow_x"])
		var phase: float = float(fl["phase"])
		var pts := PackedVector2Array()
		pts.resize(15)
		for s in range(15):
			var t: float = float(s) / 14.0
			var arc: float = sin(t * PI)
			var sway: float = sin(_time * 1.5 + phase + t * 2.4) * 2.0 * arc
			pts[s] = a.lerp(b, t) + Vector2(bow_x * arc + sway, 0.0)
		draw_polyline(pts, Color(0.32, 0.20, 0.12, 0.82), 1.8, false)
		draw_polyline(pts, Color(0.76, 0.60, 0.38, 0.55), 1.0, false)
		# 5 delicate hanging fairy bulbs + tiny leaves along each flank cord
		for b_i in range(1, 6):
			var t: float = float(b_i) / 6.0
			var arc: float = sin(t * PI)
			var sway: float = sin(_time * 1.5 + phase + t * 2.4) * 2.0 * arc
			var anchor: Vector2 = a.lerp(b, t) + Vector2(bow_x * arc + sway, 0.0)
			var bulb: Vector2 = anchor + Vector2(0.0, 5.0)
			var col: Color = glow_a if ((b_i + f_idx) % 2 == 0) else glow_b
			var pulse: float = 0.80 + 0.20 * sin(_time * 3.5 + phase + float(b_i) * 1.1)
			draw_line(anchor, bulb, Color(0.34, 0.22, 0.12, 0.85), 1.0, false)
			# Tiny green ivy leaf beside the drop
			draw_rect(Rect2(floorf(anchor.x - 2.0), floorf(anchor.y + 1.0), 3.0, 2.0), Color(0.30, 0.56, 0.24, 0.90))
			# Soft glowing paper bulb
			draw_circle(bulb, 8.5, Color(col.r, col.g, col.b, 0.14 * pulse))
			draw_circle(bulb, 4.5, Color(col.r, col.g, col.b, 0.28 * pulse))
			draw_rect(Rect2(floorf(bulb.x - 2.0), floorf(bulb.y - 1.5), 4.0, 4.0), Color(col.r, col.g, col.b, 0.95))
			draw_rect(Rect2(floorf(bulb.x - 1.0), floorf(bulb.y - 0.5), 2.0, 2.0), Color(1.0, 0.98, 0.88, 0.95))


func _draw_garlands_and_bunting() -> void:
	var pal: Dictionary = _get_theme_palette()
	var garland_tint: Color = _palette_color(pal, "garland_tint", Color(1.0, 0.94, 0.88, 1.0))
	var glow_a: Color = _palette_color(pal, "lantern_a_glow", Color(1.0, 0.72, 0.58, 1.0))
	var glow_b: Color = _palette_color(pal, "lantern_b_glow", Color(1.0, 0.86, 0.42, 1.0))
	var finial_col: Color = _palette_color(pal, "finial", Color(1.0, 0.86, 0.40, 0.96))

	var dst_local := Rect2(
		-GARLAND_SRC_RECT.size.x * 0.5,
		-1.0,
		GARLAND_SRC_RECT.size.x,
		GARLAND_SRC_RECT.size.y
	)

	for g_idx in range(_garlands.size()):
		var g: Dictionary = _garlands[g_idx]
		var kind: String = str(g.get("kind", "span"))
		var segs_raw: Variant = g.get("segments", [])
		if typeof(segs_raw) != TYPE_ARRAY:
			continue
		var segs: Array = segs_raw as Array

		# Draw continuous braided rope along each span so segments join posts seamlessly
		if kind == "span":
			_draw_braided_cord(
				g["a"] as Vector2,
				g["b"] as Vector2,
				float(g.get("sag", 14.0)),
				float(g.get("phase", 0.0))
			)
			# Small golden ribbon accent at the center join between the 2 segments
			var knot_pos: Vector2 = _curve_point(
				g["a"] as Vector2,
				g["b"] as Vector2,
				float(g.get("sag", 14.0)),
				float(g.get("phase", 0.0)),
				0.5
			)
			draw_circle(knot_pos, 3.0, Color(finial_col.r, finial_col.g, finial_col.b, 0.30))
			draw_rect(Rect2(floorf(knot_pos.x - 1.5), floorf(knot_pos.y - 1.5), 3.0, 3.0), finial_col)
		else:
			# Draw the two continuous north archway wing cords once each (left wing & right wing)
			if segs.size() >= 1:
				var seg0: Dictionary = segs[0] as Dictionary
				_draw_braided_cord(seg0["a_override"] as Vector2, seg0["b_override"] as Vector2, float(seg0.get("sag", 9.0)), float(g.get("phase", 0.0)))
			if segs.size() >= 3:
				var seg2: Dictionary = segs[2] as Dictionary
				_draw_braided_cord(seg2["a_override"] as Vector2, seg2["b_override"] as Vector2, float(seg2.get("sag", 9.0)), float(g.get("phase", 0.0)) + 1.8)

		# Draw the 2 crisp pixel-art garland segments with positive transform scaling
		for s_idx in range(segs.size()):
			var seg_raw: Variant = segs[s_idx]
			if typeof(seg_raw) != TYPE_DICTIONARY:
				continue
			var pose: Dictionary = _compute_segment_pose(g, seg_raw as Dictionary, g_idx, s_idx)
			var mid: Vector2 = pose["mid"] as Vector2
			var angle: float = float(pose["angle"])
			var scale_x: float = maxf(0.1, float(pose["scale_x"]))
			var scale_y: float = maxf(0.1, float(pose["scale_y"]))

			draw_set_transform(mid, angle, Vector2(scale_x, scale_y))
			draw_texture_rect_region(TEX_GARLAND_SEGMENT, dst_local, GARLAND_SRC_RECT, garland_tint)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

			# Soft pulsing golden/themed lantern glow halos over both hanging lanterns
			var phase: float = float(pose["phase"])
			var pulse_l: float = 0.85 + 0.15 * sin(_time * 3.4 + phase)
			var pulse_r: float = 0.85 + 0.15 * sin(_time * 3.6 + phase + 1.2)
			var col_l: Color = glow_b if ((g_idx + s_idx) % 2 == 0) else glow_a
			var col_r: Color = glow_a if ((g_idx + s_idx) % 2 == 0) else glow_b
			_draw_lantern_halo(pose["left_lantern"] as Vector2, col_l, pulse_l, 15.5)
			_draw_lantern_halo(pose["right_lantern"] as Vector2, col_r, pulse_r, 15.5)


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
