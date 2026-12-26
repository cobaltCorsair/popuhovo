class_name EndlessBurrowsScene
extends Node2D

## Procedural Cozy Endless Burrow Floors ("Бесконечные Корневые Норы", Depth 1, 2, 3... ∞).
## 4 rotating subterranean biomes, 100% connected spacious room-and-corridor layouts,
## handcrafted 16-bit procedural tile canvas with 3D cliff walls & damp puddles,
## Glow-Stones, Treasure Chests / Crystal Veins, Ancient Deep Relics, Lost Sleepy Trepuhs,
## Rest Springs on every 3rd floor, and dynamic subterranean lighting.

const MAP_W := 640.0
const MAP_H := 480.0
const TILE := 32.0
const GRID_W := 20
const GRID_H := 15
const MAX_LIGHTS := 32

const TEX_DEEP_PORTAL: Texture2D = preload("res://assets/original/dungeon/dungeon_deep_portal.png")
const TEX_EXIT_STAIRS: Texture2D = preload("res://assets/original/dungeon/dungeon_exit_stairs.png")
const TEX_GLOW_SHROOMS: Texture2D = preload("res://assets/original/dungeon/dungeon_glow_shrooms.png")
const TEX_THERMAL_TUB: Texture2D = preload("res://assets/original/dungeon/dungeon_thermal_tub.png")

const TEX_ICON_BUTTON: Texture2D = preload("res://assets/original/icons/icon_rainbow_button.png")
const TEX_ICON_AMETHYST: Texture2D = preload("res://assets/original/icons/icon_amethyst_gem.png")
const TEX_ICON_CRYSTAL: Texture2D = preload("res://assets/original/icons/icon_rock_crystal.png")
const TEX_ICON_GARNET: Texture2D = preload("res://assets/original/icons/icon_garnet_gem.png")
const TEX_ICON_RAINBOW: Texture2D = preload("res://assets/original/icons/rainbow_pebble.png")
const TEX_RELIC_LANTERN: Texture2D = preload("res://assets/original/icons/icon_deep_relic_lantern.png")
const TEX_RELIC_CROWN: Texture2D = preload("res://assets/original/icons/icon_deep_relic_crown.png")
const TEX_RELIC_MUSICBOX: Texture2D = preload("res://assets/original/icons/icon_deep_relic_musicbox.png")
const TEX_STAR_BERRY: Texture2D = preload("res://assets/original/icons/icon_star_berry_gold.png")

const RELIC_IDS: Array[String] = [
	"deep_relic_lantern",
	"deep_relic_crown",
	"deep_relic_musicbox",
]

const RELIC_NAMES: Dictionary = {
	"deep_relic_lantern": "Древний Фонарь Глубин",
	"deep_relic_crown": "Забытая Корона Корней",
	"deep_relic_musicbox": "Музыкальная Шкатулка Глубин",
}

const LOOT_ITEMS: Array[String] = [
	"rock_crystal",
	"amethyst_gem",
	"garnet_gem",
	"rainbow_pebble",
	"deep_medicinal_root",
	"chanterelle_shroom",
]

const FALLBACK_ITEM_NAMES: Dictionary = {
	"rock_crystal": "Горный хрусталь",
	"amethyst_gem": "Аметист",
	"garnet_gem": "Гранат",
	"rainbow_pebble": "Радужный камешек",
	"deep_medicinal_root": "Глубокий целебный корешок",
	"chanterelle_shroom": "Лесная лисичка",
}

const BIOME_PALETTES: Array[Dictionary] = [
	{
		"id": "mossy_roots",
		"name": "Моховые Корни",
		"wall_deep": Color("#1d140e"),
		"wall_rim": Color("#38261a"),
		"cliff_hi": Color("#694931"),
		"cliff_mid": Color("#503623"),
		"cliff_sh": Color("#312014"),
		"cap_dk": Color("#3e6935"),
		"cap_lt": Color("#6ba34e"),
		"root_col": Color("#754d2d"),
		"floor_a": Color("#4b5c3f"),
		"floor_b": Color("#576b48"),
		"floor_c": Color("#3f4e35"),
		"mortar": Color("#2c3826"),
		"step_col": Color("#a19276"),
		"crystal_a": Color("#7df2b8"),
		"crystal_b": Color("#ffd870"),
		"puddle_core": Color("#2a6b68"),
		"puddle_rim": Color("#6ec2b4"),
		"spore_col": Color("#86f7c4"),
		"stone_col": Color("#82f5b8"),
		"stone_dim": Color("#3b6b50"),
		"shroom_light": Vector4(0.48, 0.98, 0.84, 1.0),
		"star_pebbles": false,
	},
	{
		"id": "crystal_grotto",
		"name": "Кристальный Грот",
		"wall_deep": Color("#16172b"),
		"wall_rim": Color("#2a2f52"),
		"cliff_hi": Color("#4e598c"),
		"cliff_mid": Color("#3a426b"),
		"cliff_sh": Color("#232845"),
		"cap_dk": Color("#4d699e"),
		"cap_lt": Color("#92c4f2"),
		"root_col": Color("#6d559e"),
		"floor_a": Color("#545b82"),
		"floor_b": Color("#626b96"),
		"floor_c": Color("#464c6e"),
		"mortar": Color("#313552"),
		"step_col": Color("#9da7d1"),
		"crystal_a": Color("#6ef2ff"),
		"crystal_b": Color("#c88cff"),
		"puddle_core": Color("#2c688a"),
		"puddle_rim": Color("#8ce5ff"),
		"spore_col": Color("#9ce2ff"),
		"stone_col": Color("#7ae8ff"),
		"stone_dim": Color("#3d597a"),
		"shroom_light": Vector4(0.56, 0.86, 1.0, 1.0),
		"star_pebbles": false,
	},
	{
		"id": "amber_veins",
		"name": "Янтарные Жилы",
		"wall_deep": Color("#24140e"),
		"wall_rim": Color("#472618"),
		"cliff_hi": Color("#874d2e"),
		"cliff_mid": Color("#6b3a22"),
		"cliff_sh": Color("#422114"),
		"cap_dk": Color("#9e5c24"),
		"cap_lt": Color("#d9923b"),
		"root_col": Color("#8f4a24"),
		"floor_a": Color("#856642"),
		"floor_b": Color("#96744c"),
		"floor_c": Color("#735636"),
		"mortar": Color("#4f3822"),
		"step_col": Color("#cfa974"),
		"crystal_a": Color("#ffbe45"),
		"crystal_b": Color("#ffea8a"),
		"puddle_core": Color("#56664a"),
		"puddle_rim": Color("#cfb06b"),
		"spore_col": Color("#ffdb7a"),
		"stone_col": Color("#ffc64a"),
		"stone_dim": Color("#785224"),
		"shroom_light": Vector4(1.0, 0.80, 0.42, 1.0),
		"star_pebbles": false,
	},
	{
		"id": "starlight_depth",
		"name": "Звёздная Глубина",
		"wall_deep": Color("#110d20"),
		"wall_rim": Color("#251c42"),
		"cliff_hi": Color("#4a3b7d"),
		"cliff_mid": Color("#35295c"),
		"cliff_sh": Color("#1d1536"),
		"cap_dk": Color("#564491"),
		"cap_lt": Color("#8d78cf"),
		"root_col": Color("#cca652"),
		"floor_a": Color("#332c4f"),
		"floor_b": Color("#3e365e"),
		"floor_c": Color("#292342"),
		"mortar": Color("#1c1730"),
		"step_col": Color("#7e75a8"),
		"crystal_a": Color("#ffe270"),
		"crystal_b": Color("#6cf5ff"),
		"puddle_core": Color("#203661"),
		"puddle_rim": Color("#82dcff"),
		"spore_col": Color("#fff2a1"),
		"stone_col": Color("#ffe578"),
		"stone_dim": Color("#5c4f7a"),
		"shroom_light": Vector4(0.98, 0.88, 0.56, 1.0),
		"star_pebbles": true,
	},
]

var current_depth: int = 1
var player: PlayerPopushok
var _ysort: Node2D
var _cam: Camera2D
var _zoom_level: float = 2.4
var _light_mat: ShaderMaterial
var _clock: float = 0.0
var _ui_locked: bool = false
var _is_transitioning: bool = false
var _run_seed: int = 1
var _local_max_depth: int = 1

# Current floor state
var _grid: Array = []  # Array[Array[int]] [GRID_H][GRID_W], 0 = wall, 1 = walkable
var _rooms: Array[Rect2i] = []
var _walkable_cells: Array[Vector2i] = []
var _start_center_cell: Vector2i = Vector2i(4, 4)
var _exit_center_cell: Vector2i = Vector2i(14, 9)
var _puddles: Array[Dictionary] = []  # {"pos": Vector2, "rx": float, "ry": float, "cd": float}
var _shadow_entries: Array[Vector3] = []
var _reserved_spots: Array[Vector2] = []
var _floor_nodes: Array[Node] = []

var _floor_canvas: BurrowFloorCanvas
var _shadow_layer: BurrowShadowLayer
var _spore_layer: BurrowSporeLayer
var _wall_body: StaticBody2D
var _exit_stairs: BurrowExitStairs
var _descent_portal: BurrowDescentPortal
var _rest_spring: BurrowRestSpring
var _lost_trepuh: BurrowLostTrepuh
var _glow_stones: Array[BurrowGlowStone] = []
var _treasures: Array[BurrowTreasureNode] = []
var _shrooms: Array[BurrowGlowShroom] = []

# HUD & Transition fade
var _hud_layer: CanvasLayer
var _hud_panel: PanelContainer
var _hud_title_label: Label
var _hud_detail_label: Label
var _fade_layer: CanvasLayer
var _fade_rect: ColorRect


static func _loc_or(key: String, fallback: String) -> String:
	var val: String = DataRegistry.loc(key)
	if val.is_empty() or val == key:
		return fallback
	return val


static func _get_max_depth_record(local_fallback: int = 0) -> int:
	var raw: Variant = FluffSystem.get("deep_burrow_max_depth")
	var stored: int = int(raw) if raw != null else 0
	return maxi(stored, local_fallback)


static func _get_item_display_name(item_id: String) -> String:
	var idef: Dictionary = DataRegistry.get_item(item_id)
	var fb: String = str(FALLBACK_ITEM_NAMES.get(item_id, item_id))
	if idef.is_empty():
		return fb
	var nk: String = str(idef.get("name_key", item_id))
	return _loc_or(nk, fb)


static func _get_icon_for_item(item_id: String) -> Texture2D:
	match item_id:
		"amethyst_gem":
			return TEX_ICON_AMETHYST
		"rock_crystal":
			return TEX_ICON_CRYSTAL
		"garnet_gem":
			return TEX_ICON_GARNET
		"rainbow_pebble":
			return TEX_ICON_RAINBOW
		"deep_relic_lantern":
			return TEX_RELIC_LANTERN
		"deep_relic_crown":
			return TEX_RELIC_CROWN
		"deep_relic_musicbox":
			return TEX_RELIC_MUSICBOX
		"rainbow_button":
			return TEX_ICON_BUTTON
		"star_bonus":
			return TEX_STAR_BERRY
	var idef: Dictionary = DataRegistry.get_item(item_id)
	var icon_path: String = str(idef.get("icon", ""))
	if not icon_path.is_empty() and ResourceLoader.exists(icon_path):
		var loaded: Resource = load(icon_path)
		if loaded is Texture2D:
			return loaded as Texture2D
	return TEX_ICON_CRYSTAL


static func _is_deep_spores_day() -> bool:
	if FluffSystem.has_method("is_gazette_event_active"):
		if bool(FluffSystem.call("is_gazette_event_active", "deep_spores")):
			return true
	for m_name: String in ["get_gazette_event_id", "get_daily_gazette_event", "get_today_gazette_event", "get_today_gazette"]:
		if FluffSystem.has_method(m_name):
			var res: Variant = FluffSystem.call(m_name)
			if typeof(res) == TYPE_STRING and str(res) == "deep_spores":
				return true
			if typeof(res) == TYPE_DICTIONARY and str((res as Dictionary).get("id", "")) == "deep_spores":
				return true
	for p_name: String in ["daily_gazette_id", "gazette_event_id", "daily_gazette_event", "today_gazette_id", "active_gazette_id", "gazette_bonus_id"]:
		var pv: Variant = FluffSystem.get(p_name)
		if pv != null and str(pv) == "deep_spores":
			return true
	return false


class BurrowSplashParticles extends CPUParticles2D:
	var _ttl: float = 0.75

	func _ready() -> void:
		one_shot = true
		emitting = true
		explosiveness = 0.92
		amount = 12
		lifetime = 0.55
		gravity = Vector2(0.0, 48.0)
		initial_velocity_min = 14.0
		initial_velocity_max = 30.0
		spread = 150.0
		direction = Vector2(0.0, -1.0)
		scale_amount_min = 1.2
		scale_amount_max = 2.0
		color = Color(0.76, 0.96, 1.0, 0.92)

	func _process(delta: float) -> void:
		_ttl -= delta
		if _ttl <= 0.0:
			queue_free()


class FloatingRewardIcon extends Node2D:
	var icon_tex: Texture2D
	var is_star: bool = false
	var _clock: float = 0.0
	var _start_pos: Vector2 = Vector2.ZERO
	var _spr: Sprite2D

	func _ready() -> void:
		z_index = 62
		_start_pos = position
		_spr = Sprite2D.new()
		_spr.texture = icon_tex
		_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_spr.scale = Vector2(0.72, 0.72) if not is_star else Vector2(0.84, 0.84)
		add_child(_spr)

	func _process(delta: float) -> void:
		_clock += delta
		var t: float = clampf(_clock / 1.05, 0.0, 1.0)
		position = _start_pos + Vector2(0.0, -24.0 * (1.0 - pow(1.0 - t, 2.0)))
		if _spr != null:
			_spr.modulate.a = 1.0 - smoothstep(0.60, 1.0, t)
		if t >= 1.0:
			queue_free()


class BurrowShadowLayer extends Node2D:
	var entries: Array[Vector3] = []

	func _draw() -> void:
		var col := Color(0.07, 0.05, 0.04, 0.36)
		for e: Vector3 in entries:
			var center := Vector2(e.x, e.y)
			var rx: float = maxf(2.0, e.z)
			var ry: float = maxf(1.5, rx * 0.40)
			var pts := PackedVector2Array()
			for i in range(16):
				var a: float = TAU * float(i) / 16.0
				pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
			draw_colored_polygon(pts, col)


class BurrowFloorCanvas extends Node2D:
	var clock: float = 0.0
	var _grid: Array = []
	var _palette: Dictionary = {}
	var _tile_variants: Array = []
	var _pebbles: Array[Dictionary] = []
	var _crystals: Array[Dictionary] = []
	var _step_stones: Array[Dictionary] = []
	var _star_specks: Array[Dictionary] = []
	var _puddles: Array[Dictionary] = []

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		if w > 0.0 and h > 0.0:
			draw_rect(Rect2(floorf(x), floorf(y), w, h), col)

	func setup(grid_ref: Array, biome_palette: Dictionary, puddles_ref: Array[Dictionary], seed_val: int) -> void:
		_grid = grid_ref
		_palette = biome_palette
		_puddles = puddles_ref
		_tile_variants.clear()
		_pebbles.clear()
		_crystals.clear()
		_step_stones.clear()
		_star_specks.clear()

		var vrng := RandomNumberGenerator.new()
		vrng.seed = hash(seed_val ^ 0x51A7F)
		var has_stars: bool = bool(_palette.get("star_pebbles", false))

		for y in range(GRID_H):
			var row_v: Array[int] = []
			for x in range(GRID_W):
				row_v.append(vrng.randi_range(0, 5))
				if _is_walkable(x, y):
					var base_x: float = float(x) * TILE
					var base_y: float = float(y) * TILE
					# Subtle floor pebbles
					if vrng.randf() < 0.42:
						_pebbles.append({
							"x": base_x + float(vrng.randi_range(4, 24)),
							"y": base_y + float(vrng.randi_range(5, 25)),
							"w": float(vrng.randi_range(3, 5)),
							"h": float(vrng.randi_range(2, 3)),
							"tone": vrng.randi_range(0, 1),
						})
					# Stepping stones in cozy paths
					if vrng.randf() < 0.24:
						_step_stones.append({
							"x": base_x + float(vrng.randi_range(6, 18)),
							"y": base_y + float(vrng.randi_range(7, 19)),
							"w": float(vrng.randi_range(8, 12)),
							"h": float(vrng.randi_range(5, 8)),
						})
					# Glowing crystal veins near walls
					var near_wall: bool = (
						not _is_walkable(x, y - 1)
						or not _is_walkable(x - 1, y)
						or not _is_walkable(x + 1, y)
					)
					if near_wall and vrng.randf() < 0.36:
						_crystals.append({
							"x": base_x + float(vrng.randi_range(5, 25)),
							"y": base_y + float(vrng.randi_range(4, 24)),
							"phase": vrng.randf_range(0.0, TAU),
							"alt": vrng.randi_range(0, 1),
						})
					# Starlight pebbles in Biome 3 (Звёздная Глубина)
					if has_stars:
						var star_cnt: int = vrng.randi_range(1, 3)
						for _si in range(star_cnt):
							_star_specks.append({
								"x": base_x + float(vrng.randi_range(3, 28)),
								"y": base_y + float(vrng.randi_range(3, 28)),
								"phase": vrng.randf_range(0.0, TAU),
								"alt": vrng.randi_range(0, 1),
							})
			_tile_variants.append(row_v)
		queue_redraw()

	func _is_walkable(gx: int, gy: int) -> bool:
		if gx < 0 or gx >= GRID_W or gy < 0 or gy >= GRID_H:
			return false
		if gy >= _grid.size():
			return false
		var row: Array = _grid[gy] as Array
		if gx >= row.size():
			return false
		return int(row[gx]) == 1

	func _draw() -> void:
		if _grid.is_empty() or _palette.is_empty():
			return

		var wall_deep: Color = _palette["wall_deep"] as Color
		var wall_rim: Color = _palette["wall_rim"] as Color
		var cliff_hi: Color = _palette["cliff_hi"] as Color
		var cliff_mid: Color = _palette["cliff_mid"] as Color
		var cliff_sh: Color = _palette["cliff_sh"] as Color
		var cap_dk: Color = _palette["cap_dk"] as Color
		var cap_lt: Color = _palette["cap_lt"] as Color
		var root_col: Color = _palette["root_col"] as Color
		var floor_a: Color = _palette["floor_a"] as Color
		var floor_b: Color = _palette["floor_b"] as Color
		var floor_c: Color = _palette["floor_c"] as Color
		var mortar: Color = _palette["mortar"] as Color
		var step_col: Color = _palette["step_col"] as Color
		var crystal_a: Color = _palette["crystal_a"] as Color
		var crystal_b: Color = _palette["crystal_b"] as Color
		var puddle_core: Color = _palette["puddle_core"] as Color
		var puddle_rim: Color = _palette["puddle_rim"] as Color

		# 1. Deep cavern solid surround (with generous camera padding)
		_px(-240.0, -180.0, MAP_W + 480.0, MAP_H + 360.0, wall_deep)

		# 2. Pass 1: Walkable textured stone flagstones & organic mossy seams
		for y in range(GRID_H):
			var row_v: Array = _tile_variants[y] as Array
			for x in range(GRID_W):
				if not _is_walkable(x, y):
					continue
				var px: float = float(x) * TILE
				var py: float = float(y) * TILE
				var v: int = int(row_v[x])
				var base_col: Color = floor_a if (v % 3 == 0) else (floor_b if (v % 3 == 1) else floor_c)

				# Mortar background
				_px(px, py, TILE, TILE, mortar)

				# 2-3 handcrafted stone slabs per tile with bevel highlight + shadow
				if v % 2 == 0:
					# Split top/bottom offset flagstones
					var split_x: float = 15.0 if (v == 0) else 19.0
					_draw_slab(px + 1.0, py + 1.0, split_x - 2.0, 14.0, base_col)
					_draw_slab(px + split_x, py + 1.0, TILE - split_x - 1.0, 14.0, floor_b if v == 0 else floor_c)
					var split_x2: float = 12.0 if (v == 2) else 21.0
					_draw_slab(px + 1.0, py + 16.0, split_x2 - 2.0, 15.0, floor_c if v == 0 else base_col)
					_draw_slab(px + split_x2, py + 16.0, TILE - split_x2 - 1.0, 15.0, base_col)
				else:
					# Large cozy flagstone + side corner blocks
					_draw_slab(px + 1.0, py + 1.0, 20.0, 19.0, base_col)
					_draw_slab(px + 22.0, py + 1.0, 9.0, 19.0, floor_c)
					_draw_slab(px + 1.0, py + 21.0, 13.0, 10.0, floor_b)
					_draw_slab(px + 15.0, py + 21.0, 16.0, 10.0, base_col)

				# Mossy / biome edge tufts where floor borders rock walls
				if not _is_walkable(x, y - 1):
					_px(px, py, TILE, 4.0, Color(0.05, 0.03, 0.03, 0.34))
					_px(px + 3.0, py + 1.0, 8.0, 2.0, cap_dk)
					_px(px + 17.0, py + 1.0, 10.0, 2.0, cap_dk)
				if not _is_walkable(x - 1, y):
					_px(px, py, 3.0, TILE, Color(0.06, 0.04, 0.03, 0.28))
					_px(px + 1.0, py + 6.0, 2.0, 9.0, cap_dk)
				if not _is_walkable(x + 1, y):
					_px(px + TILE - 3.0, py, 3.0, TILE, Color(0.06, 0.04, 0.03, 0.28))
					_px(px + TILE - 3.0, py + 10.0, 2.0, 9.0, cap_dk)
				if not _is_walkable(x, y + 1):
					_px(px + 4.0, py + TILE - 3.0, 9.0, 2.0, cap_dk)
					_px(px + 19.0, py + TILE - 3.0, 8.0, 2.0, cap_dk)

		# 3. Stepping stones & floor pebbles
		for st: Dictionary in _step_stones:
			var sx: float = float(st["x"])
			var sy: float = float(st["y"])
			var sw: float = float(st["w"])
			var sh: float = float(st["h"])
			_px(sx, sy + 1.0, sw, sh, mortar)
			_px(sx + 1.0, sy, sw - 2.0, sh - 1.0, step_col)
			_px(sx + 2.0, sy, sw - 4.0, 1.0, step_col.lightened(0.22))

		for pb: Dictionary in _pebbles:
			var px: float = float(pb["x"])
			var py: float = float(pb["y"])
			var pw: float = float(pb["w"])
			var ph: float = float(pb["h"])
			var pcol: Color = step_col.darkened(0.18) if int(pb["tone"]) == 0 else cap_lt.darkened(0.25)
			_px(px, py + 1.0, pw, ph, mortar)
			_px(px, py, pw, maxf(1.0, ph - 1.0), pcol)

		# 4. Shallow cozy damp puddles with animated concentric ripples
		for pd_i in range(_puddles.size()):
			var pd: Dictionary = _puddles[pd_i]
			var center: Vector2 = pd["pos"] as Vector2
			var rx: float = float(pd["rx"])
			var ry: float = float(pd["ry"])
			draw_set_transform(center, 0.0, Vector2(1.0, ry / maxf(1.0, rx)))
			draw_circle(Vector2.ZERO, rx + 2.0, Color(mortar.r, mortar.g, mortar.b, 0.65))
			draw_circle(Vector2.ZERO, rx, Color(puddle_core.r, puddle_core.g, puddle_core.b, 0.86))
			draw_circle(Vector2(-rx * 0.14, -rx * 0.14), rx * 0.68, Color(puddle_rim.r, puddle_rim.g, puddle_rim.b, 0.28))
			draw_arc(Vector2.ZERO, rx - 0.5, 0.0, TAU, 24, Color(puddle_rim.r, puddle_rim.g, puddle_rim.b, 0.62), 1.2)
			# Animated ripple ring
			var rp: float = fmod(clock * 0.48 + float(pd_i) * 0.45, 1.0)
			var r_rad: float = 3.0 + rp * (rx - 4.0)
			var r_a: float = sin(rp * PI) * 0.55
			draw_arc(Vector2.ZERO, r_rad, 0.0, TAU, 20, Color(0.88, 0.99, 1.0, r_a), 1.1)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			# Crisp water specular pixels
			var tw: float = 0.40 + 0.60 * (0.5 + 0.5 * sin(clock * 3.1 + float(pd_i) * 1.9))
			_px(center.x - rx * 0.42, center.y - ry * 0.28, 3.0, 1.0, Color(0.92, 1.0, 1.0, 0.78 * tw))
			_px(center.x + rx * 0.18, center.y + ry * 0.16, 2.0, 1.0, Color(0.92, 1.0, 1.0, 0.62 * tw))

		# 5. Twinkling starlight pebbles (Biome 3) & glowing floor crystal veins
		for ss: Dictionary in _star_specks:
			var tw: float = 0.28 + 0.72 * (0.5 + 0.5 * sin(clock * 2.8 + float(ss["phase"])))
			var scol: Color = crystal_a if int(ss["alt"]) == 0 else crystal_b
			_px(float(ss["x"]), float(ss["y"]), 2.0, 2.0, Color(scol.r, scol.g, scol.b, 0.85 * tw))

		for cr: Dictionary in _crystals:
			var cx: float = float(cr["x"])
			var cy: float = float(cr["y"])
			var pulse: float = 0.50 + 0.50 * sin(clock * 3.0 + float(cr["phase"]))
			var ccol: Color = crystal_a if int(cr["alt"]) == 0 else crystal_b
			draw_circle(Vector2(cx + 1.5, cy + 1.0), 4.5 + pulse * 1.4, Color(ccol.r, ccol.g, ccol.b, 0.18 + 0.12 * pulse))
			_px(cx, cy, 3.0, 4.0, ccol.darkened(0.25))
			_px(cx + 1.0, cy - 1.0, 2.0, 3.0, ccol)
			_px(cx + 1.0, cy - 1.0, 1.0, 1.0, Color(1.0, 1.0, 1.0, 0.85 + 0.15 * pulse))

		# 6. Pass 2: 3D Raised Cavern Cliff Walls, sculpted stone rims & hanging roots
		for y in range(GRID_H):
			var row_v: Array = _tile_variants[y] as Array
			for x in range(GRID_W):
				if _is_walkable(x, y):
					continue
				var px: float = float(x) * TILE
				var py: float = float(y) * TILE
				var v: int = int(row_v[x])
				var floor_south: bool = _is_walkable(x, y + 1)
				var floor_north: bool = _is_walkable(x, y - 1)
				var floor_west: bool = _is_walkable(x - 1, y)
				var floor_east: bool = _is_walkable(x + 1, y)

				if floor_south:
					# Full 3D vertical cliff face with moss/root crest + carved stone strata!
					_px(px, py + 6.0, TILE, 5.0, wall_rim)
					_px(px, py + 9.0, TILE, 21.0, cliff_mid)
					_px(px, py + 28.0, TILE, 4.0, cliff_sh)
					# Carved rock column grooves & highlights
					for col_i in range(4):
						var rx: float = px + float(col_i) * 8.0
						var h_off: float = float((v + col_i) % 3)
						_px(rx + 1.0, py + 11.0 + h_off, 5.0, 16.0 - h_off, cliff_hi if (col_i % 2 == 0) else cliff_mid)
						_px(rx, py + 10.0, 1.0, 20.0, cliff_sh)
						_px(rx + 2.0, py + 12.0 + h_off, 2.0, 3.0, cliff_hi.lightened(0.14))
					# Top moss / frost / lichen overhang crest
					_px(px, py + 5.0, TILE, 4.0, cap_dk)
					_px(px + 2.0, py + 5.0, 10.0, 3.0, cap_lt)
					_px(px + 16.0, py + 6.0, 12.0, 2.0, cap_lt)
					_px(px + 5.0, py + 9.0, 5.0, 3.0, cap_dk)
					_px(px + 21.0, py + 9.0, 6.0, 3.0, cap_dk)
					# Gnarled hanging roots draping down the cliff face
					if v % 2 == 0:
						_px(px + 9.0, py + 7.0, 2.0, 13.0, root_col)
						_px(px + 11.0, py + 14.0, 2.0, 7.0, root_col.darkened(0.18))
						_px(px + 24.0, py + 8.0, 2.0, 10.0, root_col)
					else:
						_px(px + 14.0, py + 6.0, 3.0, 11.0, root_col)
						_px(px + 13.0, py + 17.0, 2.0, 6.0, root_col.darkened(0.20))
					# Tiny glowing crystal embedded in cliff wall
					if v == 1 or v == 4:
						var c_glow: Color = crystal_a if v == 1 else crystal_b
						_px(px + 19.0, py + 18.0, 3.0, 4.0, c_glow)
						_px(px + 20.0, py + 18.0, 1.0, 2.0, Color(1.0, 1.0, 1.0, 0.90))
				else:
					# Sculpted cavern edges bordering walkable rooms on N / W / E
					if floor_north:
						_px(px, py, TILE, 5.0, wall_rim)
						_px(px + 2.0, py, TILE - 4.0, 3.0, cap_dk)
						_px(px + 6.0, py, 8.0, 2.0, cap_lt)
						_px(px + 20.0, py + 1.0, 7.0, 2.0, root_col)
					if floor_west:
						_px(px, py, 6.0, TILE, wall_rim)
						_px(px, py + 3.0, 4.0, TILE - 6.0, cliff_mid)
						_px(px, py + 8.0, 3.0, 10.0, cap_dk)
					if floor_east:
						_px(px + TILE - 6.0, py, 6.0, TILE, wall_rim)
						_px(px + TILE - 4.0, py + 3.0, 4.0, TILE - 6.0, cliff_mid)
						_px(px + TILE - 3.0, py + 10.0, 3.0, 10.0, cap_dk)

	func _draw_slab(x: float, y: float, w: float, h: float, col: Color) -> void:
		if w <= 1.0 or h <= 1.0:
			return
		_px(x, y, w, h, col)
		_px(x, y, w, 1.0, col.lightened(0.14))
		_px(x, y, 1.0, h, col.lightened(0.10))
		_px(x, y + h - 1.0, w, 1.0, col.darkened(0.16))
		_px(x + w - 1.0, y, 1.0, h, col.darkened(0.12))


class BurrowSporeLayer extends Node2D:
	var clock: float = 0.0
	var spore_color: Color = Color(0.55, 0.98, 0.85)
	var _motes: Array[Dictionary] = []

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func setup(walkable_cells: Array[Vector2i], col: Color, seed_val: int) -> void:
		spore_color = col
		_motes.clear()
		if walkable_cells.is_empty():
			return
		var mrng := RandomNumberGenerator.new()
		mrng.seed = hash(seed_val ^ 0x9931)
		var count: int = mini(18, maxi(10, int(float(walkable_cells.size()) / 6.0)))
		for _i in range(count):
			var c: Vector2i = walkable_cells[mrng.randi_range(0, walkable_cells.size() - 1)]
			_motes.append({
				"base": Vector2((float(c.x) + 0.5) * TILE, (float(c.y) + 0.5) * TILE),
				"r": mrng.randf_range(10.0, 22.0),
				"spd": mrng.randf_range(0.65, 1.15),
				"phase": mrng.randf_range(0.0, TAU),
			})
		queue_redraw()

	func _draw() -> void:
		for m: Dictionary in _motes:
			var base_p: Vector2 = m["base"] as Vector2
			var rad: float = float(m["r"])
			var spd: float = float(m["spd"])
			var ph: float = float(m["phase"])
			var px: float = base_p.x + cos(clock * spd + ph) * rad
			var py: float = base_p.y + sin(clock * spd * 1.2 + ph * 1.3) * (rad * 0.55)
			var tw: float = 0.25 + 0.75 * (0.5 + 0.5 * sin(clock * 2.6 + ph))
			draw_circle(Vector2(px, py), 3.0, Color(spore_color.r, spore_color.g, spore_color.b, 0.16 * tw))
			draw_rect(Rect2(floorf(px), floorf(py), 2.0, 2.0), Color(spore_color.r, spore_color.g, spore_color.b, 0.80 * tw))


class BurrowExitStairs extends Node2D:
	func _ready() -> void:
		var spr := Sprite2D.new()
		spr.texture = TEX_EXIT_STAIRS
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.scale = Vector2(0.80, 0.80)
		spr.position = Vector2(0.0, -22.0)
		add_child(spr)

		var motes := CPUParticles2D.new()
		motes.position = Vector2(2.0, -30.0)
		motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		motes.emission_rect_extents = Vector2(15.0, 10.0)
		motes.amount = 8
		motes.lifetime = 2.2
		motes.gravity = Vector2(-1.5, 6.0)
		motes.initial_velocity_min = 1.0
		motes.initial_velocity_max = 4.0
		motes.scale_amount_min = 1.0
		motes.scale_amount_max = 1.8
		motes.color = Color(1.0, 0.93, 0.66, 0.85)
		SparkleFx.style(motes, "glint")
		motes.emitting = true
		add_child(motes)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = 30.0
		col.shape = sh
		col.position = Vector2(0.0, -4.0)
		area.add_child(col)
		add_child(area)

	func get_prompt() -> String:
		return "[E] Подняться в Подземное Попухово (сохранить все находки)"

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.55, global_position)
		AudioSystem.play_ui_click()
		AudioSystem.play_pickup()
		EventBus.travel_requested.emit("underground_dungeon", Vector2.ZERO)


class BurrowDescentPortal extends StaticBody2D:
	var owner_burrows: EndlessBurrowsScene
	var next_depth: int = 2
	var _clock: float = 0.0
	var _burst: CPUParticles2D

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0

		var col := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = 14.0
		col.shape = sh
		col.position = Vector2(0.0, -5.0)
		add_child(col)

		var spr := Sprite2D.new()
		spr.texture = TEX_DEEP_PORTAL
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.scale = Vector2(0.78, 0.78)
		spr.position = Vector2(0.0, -10.0)
		add_child(spr)

		var sparkles := CPUParticles2D.new()
		sparkles.position = Vector2(0.0, -10.0)
		sparkles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		sparkles.emission_sphere_radius = 16.0
		sparkles.amount = 12
		sparkles.lifetime = 1.9
		sparkles.gravity = Vector2(0.0, -11.0)
		sparkles.initial_velocity_min = 2.0
		sparkles.initial_velocity_max = 7.0
		sparkles.scale_amount_min = 1.1
		sparkles.scale_amount_max = 2.0
		SparkleFx.style(sparkles, "sparkle")
		var grad := Gradient.new()
		grad.set_color(0, Color(0.42, 0.96, 1.0, 0.94))
		grad.add_point(0.55, Color(0.78, 0.54, 1.0, 0.86))
		grad.set_color(grad.get_point_count() - 1, Color(0.62, 0.94, 1.0, 0.0))
		sparkles.color_ramp = grad
		sparkles.emitting = true
		add_child(sparkles)

		_burst = CPUParticles2D.new()
		_burst.position = Vector2(0.0, -10.0)
		_burst.one_shot = true
		_burst.emitting = false
		_burst.explosiveness = 0.90
		_burst.amount = 26
		_burst.lifetime = 0.85
		_burst.gravity = Vector2(0.0, -14.0)
		_burst.initial_velocity_min = 18.0
		_burst.initial_velocity_max = 46.0
		_burst.spread = 180.0
		_burst.scale_amount_min = 1.4
		_burst.scale_amount_max = 2.6
		_burst.color = Color(0.62, 0.98, 1.0, 0.96)
		SparkleFx.style(_burst, "star")
		add_child(_burst)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ash := CircleShape2D.new()
		ash.radius = 36.0
		acol.shape = ash
		acol.position = Vector2(0.0, -4.0)
		area.add_child(acol)
		add_child(area)

	func play_burst() -> void:
		if _burst != null:
			_burst.restart()
			_burst.emitting = true

	func _process(delta: float) -> void:
		_clock += delta
		queue_redraw()

	func _draw() -> void:
		var pulse: float = 0.5 + 0.5 * sin(_clock * 2.8)
		draw_set_transform(Vector2(0.0, -9.0), 0.0, Vector2(1.0, 0.82))
		draw_circle(Vector2.ZERO, 33.0 + pulse * 3.0, Color(0.46, 0.84, 1.0, 0.14))
		draw_arc(Vector2.ZERO, 30.0 + pulse * 2.0, 0.0, TAU, 30, Color(0.40, 0.96, 1.0, 0.30 + 0.14 * pulse), 1.6)
		draw_arc(Vector2.ZERO, 22.0 + (1.0 - pulse) * 2.0, _clock * 1.1, _clock * 1.1 + PI * 1.4, 22, Color(0.76, 0.52, 1.0, 0.32), 1.4)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func get_prompt() -> String:
		return "[E] Спуститься глубже → Глубина %d" % next_depth

	func interact(p: Node) -> void:
		if owner_burrows != null:
			owner_burrows.descend_to_next_floor(p)


class BurrowGlowStone extends StaticBody2D:
	var owner_burrows: EndlessBurrowsScene
	var lit_color: Color = Color(0.55, 0.96, 0.78)
	var dim_color: Color = Color(0.32, 0.46, 0.42)
	var is_lit: bool = false

	var _clock: float = 0.0
	var _motes: CPUParticles2D
	var _burst: CPUParticles2D

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0

		var col := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = 9.0
		col.shape = sh
		col.position = Vector2(0.0, -3.0)
		add_child(col)

		_motes = CPUParticles2D.new()
		_motes.position = Vector2(0.0, -22.0)
		_motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		_motes.emission_sphere_radius = 12.0
		_motes.amount = 10
		_motes.lifetime = 1.8
		_motes.gravity = Vector2(0.0, -7.0)
		_motes.initial_velocity_min = 2.0
		_motes.initial_velocity_max = 6.0
		_motes.scale_amount_min = 1.0
		_motes.scale_amount_max = 2.0
		_motes.color = lit_color
		SparkleFx.style(_motes, "orb")
		_motes.emitting = is_lit
		add_child(_motes)

		_burst = CPUParticles2D.new()
		_burst.position = Vector2(0.0, -22.0)
		_burst.one_shot = true
		_burst.emitting = false
		_burst.explosiveness = 0.90
		_burst.amount = 24
		_burst.lifetime = 1.15
		_burst.gravity = Vector2(0.0, -10.0)
		_burst.initial_velocity_min = 16.0
		_burst.initial_velocity_max = 42.0
		_burst.spread = 180.0
		_burst.scale_amount_min = 1.4
		_burst.scale_amount_max = 2.6
		_burst.color = lit_color
		SparkleFx.style(_burst, "star")
		add_child(_burst)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ash := CircleShape2D.new()
		ash.radius = 28.0
		acol.shape = ash
		acol.position = Vector2(0.0, -4.0)
		area.add_child(acol)
		add_child(area)

	func ignite() -> void:
		is_lit = true
		if _motes != null:
			_motes.color = lit_color
			_motes.emitting = true
		if _burst != null:
			_burst.color = lit_color
			_burst.restart()
			_burst.emitting = true
		queue_redraw()

	func _process(delta: float) -> void:
		_clock += delta
		queue_redraw()

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		if w > 0.0 and h > 0.0:
			draw_rect(Rect2(floorf(x), floorf(y), w, h), col)

	func _draw() -> void:
		var pulse: float = 0.5 + 0.5 * sin(_clock * (3.6 if is_lit else 1.9))
		var orb_col: Color = lit_color if is_lit else dim_color
		var orb_hi: Color = orb_col.lerp(Color(1.0, 1.0, 1.0, 1.0), 0.55 if is_lit else 0.22)
		var orb_sh: Color = orb_col.darkened(0.36)

		var st_ol := Color("#211b17")
		var st_dk := Color("#50463e")
		var st_md := Color("#756a60")
		var st_lt := Color("#9c9082")

		# 16-bit carved stone pedestal
		_px(-10.0, -5.0, 20.0, 6.0, st_ol)
		_px(-9.0, -4.0, 18.0, 4.0, st_dk)
		_px(-8.0, -4.0, 16.0, 2.0, st_md)

		_px(-7.0, -14.0, 14.0, 10.0, st_ol)
		_px(-6.0, -13.0, 12.0, 8.0, st_md)
		_px(-5.0, -13.0, 9.0, 2.0, st_lt)
		_px(2.0, -12.0, 4.0, 7.0, st_dk)

		var rune_col: Color = lit_color if is_lit else Color(dim_color.r, dim_color.g, dim_color.b, 0.60 + 0.25 * pulse)
		_px(-1.0, -11.0, 2.0, 4.0, rune_col)
		_px(-2.0, -9.0, 4.0, 1.0, rune_col)

		_px(-8.0, -17.0, 16.0, 4.0, st_ol)
		_px(-7.0, -16.0, 14.0, 2.0, st_lt)

		# Hovering crystal orb
		var bob_y: float = -23.0 - (sin(_clock * 3.1) * 2.0 if is_lit else sin(_clock * 1.6) * 0.6)
		var orb_c := Vector2(0.0, bob_y)
		if is_lit:
			draw_circle(orb_c, 12.0 + pulse * 3.0, Color(orb_col.r, orb_col.g, orb_col.b, 0.22 + 0.10 * pulse))
			draw_circle(orb_c, 7.5 + pulse * 1.5, Color(orb_hi.r, orb_hi.g, orb_hi.b, 0.34))
		else:
			draw_circle(orb_c, 6.5 + pulse * 1.0, Color(dim_color.r, dim_color.g, dim_color.b, 0.14 + 0.08 * pulse))

		var cy: float = floorf(bob_y)
		_px(-4.0, cy - 5.0, 8.0, 10.0, st_ol)
		_px(-5.0, cy - 3.0, 10.0, 6.0, st_ol)
		_px(-2.0, cy - 6.0, 4.0, 12.0, st_ol)

		_px(-3.0, cy - 4.0, 6.0, 8.0, orb_col)
		_px(-4.0, cy - 2.0, 8.0, 4.0, orb_col)
		_px(-1.0, cy - 5.0, 2.0, 10.0, orb_col)
		_px(1.0, cy - 2.0, 3.0, 4.0, orb_sh)
		_px(-3.0, cy - 3.0, 3.0, 3.0, orb_hi)
		_px(-2.0, cy - 4.0, 2.0, 1.0, Color(1.0, 1.0, 1.0, 0.92 if is_lit else 0.45))

		# Subtle glint above dormant stone so players notice it easily
		if not is_lit:
			var gy: float = cy - 10.0 - sin(_clock * 3.2) * 1.4
			var ga: float = 0.45 + 0.45 * pulse
			_px(0.0, gy - 2.0, 1.0, 5.0, Color(lit_color.r, lit_color.g, lit_color.b, ga))
			_px(-2.0, gy, 5.0, 1.0, Color(lit_color.r, lit_color.g, lit_color.b, ga))

	func get_prompt() -> String:
		if is_lit:
			return "[E] Полюбоваться Светящимся Камнем"
		return "[E] Зажечь Светящийся Камень (+1 Радужная пуговка)"

	func interact(p: Node) -> void:
		if owner_burrows != null:
			owner_burrows.interact_glow_stone(self, p)


class BurrowTreasureNode extends StaticBody2D:
	var owner_burrows: EndlessBurrowsScene
	var variant_kind: String = "chest"  # "chest" or "vein"
	var accent_color: Color = Color(1.0, 0.84, 0.40)
	var opened: bool = false

	var _clock: float = 0.0
	var _glints: CPUParticles2D
	var _burst: CPUParticles2D

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0

		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(20.0, 12.0)
		col.shape = sh
		col.position = Vector2(0.0, -4.0)
		add_child(col)

		_glints = CPUParticles2D.new()
		_glints.position = Vector2(0.0, -12.0)
		_glints.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		_glints.emission_sphere_radius = 10.0
		_glints.amount = 6
		_glints.lifetime = 1.6
		_glints.gravity = Vector2(0.0, -6.0)
		_glints.scale_amount_min = 0.9
		_glints.scale_amount_max = 1.6
		_glints.color = Color(1.0, 0.92, 0.48, 0.86) if variant_kind == "chest" else accent_color
		SparkleFx.style(_glints, "glint")
		_glints.emitting = not opened
		add_child(_glints)

		_burst = CPUParticles2D.new()
		_burst.position = Vector2(0.0, -14.0)
		_burst.one_shot = true
		_burst.emitting = false
		_burst.explosiveness = 0.92
		_burst.amount = 26
		_burst.lifetime = 1.1
		_burst.gravity = Vector2(0.0, -12.0)
		_burst.initial_velocity_min = 18.0
		_burst.initial_velocity_max = 44.0
		_burst.spread = 180.0
		_burst.scale_amount_min = 1.4
		_burst.scale_amount_max = 2.6
		_burst.color = Color(1.0, 0.90, 0.46, 0.96) if variant_kind == "chest" else accent_color
		SparkleFx.style(_burst, "star")
		add_child(_burst)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ash := CircleShape2D.new()
		ash.radius = 28.0
		acol.shape = ash
		acol.position = Vector2(0.0, -4.0)
		area.add_child(acol)
		add_child(area)

	func mark_opened() -> void:
		opened = true
		if _glints != null:
			_glints.emitting = false
		if _burst != null:
			_burst.restart()
			_burst.emitting = true
		queue_redraw()

	func _process(delta: float) -> void:
		_clock += delta
		if not opened:
			queue_redraw()

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		if w > 0.0 and h > 0.0:
			draw_rect(Rect2(floorf(x), floorf(y), w, h), col)

	func _draw() -> void:
		var pulse: float = 0.5 + 0.5 * sin(_clock * 3.4)
		var ol := Color("#231710")

		if variant_kind == "chest":
			var wood_dk := Color("#5e361c")
			var wood_md := Color("#87512b")
			var wood_lt := Color("#ab6d3d")
			var gold_dk := Color("#ba8226")
			var gold_lt := Color("#ffdd66")

			if not opened:
				draw_circle(Vector2(0.0, -10.0), 14.0 + pulse * 2.0, Color(1.0, 0.88, 0.44, 0.14 + 0.08 * pulse))
				# Closed banded wooden chest
				_px(-11.0, -17.0, 22.0, 17.0, ol)
				_px(-10.0, -16.0, 20.0, 6.0, wood_lt)
				_px(-10.0, -10.0, 20.0, 9.0, wood_md)
				_px(-10.0, -4.0, 20.0, 3.0, wood_dk)
				# Iron/gold bands
				_px(-8.0, -16.0, 2.0, 15.0, gold_dk)
				_px(6.0, -16.0, 2.0, 15.0, gold_dk)
				_px(-10.0, -11.0, 20.0, 2.0, gold_dk)
				# Gleaming center clasp
				_px(-2.0, -12.0, 4.0, 5.0, ol)
				_px(-1.0, -11.0, 2.0, 3.0, gold_lt)
				_px(-1.0, -11.0, 1.0, 1.0, Color(1.0, 1.0, 1.0, 0.92))
			else:
				# Open chest with soft lingering shimmer
				_px(-11.0, -19.0, 22.0, 7.0, ol)
				_px(-10.0, -18.0, 20.0, 5.0, wood_dk)
				_px(-11.0, -12.0, 22.0, 12.0, ol)
				_px(-10.0, -11.0, 20.0, 4.0, Color("#2e1c12"))
				_px(-10.0, -7.0, 20.0, 6.0, wood_md)
				_px(-8.0, -7.0, 2.0, 6.0, gold_dk)
				_px(6.0, -7.0, 2.0, 6.0, gold_dk)
		else:
			# Glowing 16-bit crystal vein cluster
			var rock_dk := Color("#3d3531")
			var rock_md := Color("#61564f")
			var c_hi: Color = accent_color.lerp(Color.WHITE, 0.45)
			var c_sh: Color = accent_color.darkened(0.32)

			# Rocky base mound
			_px(-11.0, -7.0, 22.0, 7.0, ol)
			_px(-10.0, -6.0, 20.0, 5.0, rock_md)
			_px(-8.0, -4.0, 16.0, 3.0, rock_dk)

			if not opened:
				draw_circle(Vector2(0.0, -12.0), 14.0 + pulse * 2.5, Color(accent_color.r, accent_color.g, accent_color.b, 0.20 + 0.10 * pulse))
				# Left spire
				_px(-8.0, -15.0, 5.0, 10.0, ol)
				_px(-7.0, -14.0, 3.0, 8.0, accent_color)
				_px(-7.0, -14.0, 1.0, 5.0, c_hi)
				# Center tall spire
				_px(-3.0, -21.0, 6.0, 16.0, ol)
				_px(-2.0, -20.0, 4.0, 14.0, accent_color)
				_px(0.0, -18.0, 2.0, 11.0, c_sh)
				_px(-2.0, -20.0, 2.0, 7.0, c_hi)
				_px(-1.0, -19.0, 1.0, 2.0, Color(1.0, 1.0, 1.0, 0.94))
				# Right spire
				_px(3.0, -16.0, 5.0, 11.0, ol)
				_px(4.0, -15.0, 3.0, 9.0, accent_color)
				_px(4.0, -15.0, 1.0, 5.0, c_hi)
			else:
				# Harvested crystal stubs
				_px(-6.0, -9.0, 3.0, 3.0, c_sh)
				_px(-1.0, -10.0, 3.0, 4.0, c_sh)
				_px(4.0, -9.0, 3.0, 3.0, c_sh)

	func get_prompt() -> String:
		if opened:
			return ""
		return "[E] Открыть корневой сундучок" if variant_kind == "chest" else "[E] Собрать кристальную жилу"

	func interact(p: Node) -> void:
		if opened or owner_burrows == null:
			return
		owner_burrows.interact_treasure(self, p)


class BurrowRestSpring extends StaticBody2D:
	var owner_burrows: EndlessBurrowsScene
	var _burst: CPUParticles2D

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0

		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(40.0, 16.0)
		col.shape = sh
		col.position = Vector2(0.0, -6.0)
		add_child(col)

		var spr := Sprite2D.new()
		spr.texture = TEX_THERMAL_TUB
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.scale = Vector2(0.84, 0.84)
		spr.position = Vector2(0.0, -21.0)
		add_child(spr)

		var steam := CPUParticles2D.new()
		steam.position = Vector2(0.0, -30.0)
		steam.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		steam.emission_rect_extents = Vector2(16.0, 5.0)
		steam.amount = 14
		steam.lifetime = 1.9
		steam.gravity = Vector2(1.5, -13.0)
		steam.initial_velocity_min = 2.0
		steam.initial_velocity_max = 6.0
		steam.scale_amount_min = 1.3
		steam.scale_amount_max = 2.4
		steam.color = Color(0.88, 0.99, 1.0, 0.62)
		SparkleFx.style(steam, "steam")
		steam.emitting = true
		add_child(steam)

		_burst = CPUParticles2D.new()
		_burst.position = Vector2(0.0, -26.0)
		_burst.one_shot = true
		_burst.emitting = false
		_burst.explosiveness = 0.86
		_burst.amount = 28
		_burst.lifetime = 1.25
		_burst.gravity = Vector2(0.0, -14.0)
		_burst.initial_velocity_min = 18.0
		_burst.initial_velocity_max = 42.0
		_burst.spread = 180.0
		_burst.scale_amount_min = 1.5
		_burst.scale_amount_max = 2.8
		_burst.color = Color(0.74, 0.98, 1.0, 0.95)
		SparkleFx.style(_burst, "star")
		add_child(_burst)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ash := CircleShape2D.new()
		ash.radius = 36.0
		acol.shape = ash
		acol.position = Vector2(0.0, 0.0)
		area.add_child(acol)
		add_child(area)

	func play_bubble_burst() -> void:
		if _burst != null:
			_burst.restart()
			_burst.emitting = true

	func get_prompt() -> String:
		return "[E] Погреться в подземном роднике (100% сил и пуха)"

	func interact(p: Node) -> void:
		if owner_burrows != null:
			owner_burrows.interact_rest_spring(self, p)


class BurrowGlowShroom extends StaticBody2D:
	var flip_h: bool = false
	var spore_color: Color = Color(0.50, 0.98, 0.92, 0.86)

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0

		var col := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = 9.0
		col.shape = sh
		col.position = Vector2(0.0, -3.0)
		add_child(col)

		var spr := Sprite2D.new()
		spr.texture = TEX_GLOW_SHROOMS
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.flip_h = flip_h
		spr.scale = Vector2(0.70, 0.70)
		spr.position = Vector2(0.0, -19.0)
		add_child(spr)

		var spores := CPUParticles2D.new()
		spores.position = Vector2(0.0, -21.0)
		spores.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		spores.emission_sphere_radius = 13.0
		spores.amount = 7
		spores.lifetime = 2.0
		spores.gravity = Vector2(0.0, -5.5)
		spores.initial_velocity_min = 1.5
		spores.initial_velocity_max = 4.5
		spores.scale_amount_min = 1.0
		spores.scale_amount_max = 1.8
		spores.color = spore_color
		SparkleFx.style(spores, "orb")
		spores.emitting = true
		add_child(spores)


class BurrowLostTrepuh extends NpcPopushok:
	var owner_burrows: EndlessBurrowsScene
	var is_calmed: bool = false
	var _shiver_clock: float = 0.0
	var _anchor_pos: Vector2 = Vector2.ZERO
	var _heart_burst: CPUParticles2D

	func _ready() -> void:
		super._ready()
		_anchor_pos = position
		is_washed = false
		if visual != null:
			visual.set_sleeping(true)

		_heart_burst = CPUParticles2D.new()
		_heart_burst.position = Vector2(0.0, -16.0)
		_heart_burst.one_shot = true
		_heart_burst.emitting = false
		_heart_burst.explosiveness = 0.88
		_heart_burst.amount = 26
		_heart_burst.lifetime = 1.2
		_heart_burst.gravity = Vector2(0.0, -16.0)
		_heart_burst.initial_velocity_min = 16.0
		_heart_burst.initial_velocity_max = 42.0
		_heart_burst.spread = 180.0
		_heart_burst.scale_amount_min = 1.6
		_heart_burst.scale_amount_max = 2.8
		SparkleFx.style(_heart_burst, "star")
		var grad := Gradient.new()
		grad.set_color(0, Color(1.0, 0.54, 0.74, 1.0))
		grad.add_point(0.5, Color(1.0, 0.88, 0.54, 0.94))
		grad.set_color(grad.get_point_count() - 1, Color(0.84, 0.98, 1.0, 0.0))
		_heart_burst.color_ramp = grad
		add_child(_heart_burst)

	func _process(delta: float) -> void:
		_shiver_clock += delta
		if not is_calmed:
			# Cute tiny curled-up shiver while waiting to be warmed
			position.x = _anchor_pos.x + sin(_shiver_clock * 24.0) * 0.65
			position.y = _anchor_pos.y
		else:
			position.x = _anchor_pos.x

	func get_prompt() -> String:
		if is_calmed:
			return ""
		return "[E] Успокоить и согреть сонного трепуха"

	func interact(p: Node) -> void:
		if is_calmed or owner_burrows == null:
			return
		is_calmed = true
		is_washed = true
		if _interact_area != null:
			_interact_area.set_deferred("monitorable", false)
		if _heart_burst != null:
			_heart_burst.restart()
			_heart_burst.emitting = true

		if visual != null:
			visual.set_sleeping(false)
			var sp_cfg: Dictionary = DataRegistry.get_popushok(species_id)
			if sp_cfg.has("clean_palette"):
				visual.apply_species(species_id, "crown_gold" if species_id == "labyrinth_trepuh_king" else "")
				visual.set_groomed_clean(true)
			else:
				var clean_id: String = str(sp_cfg.get("clean_species_id", "snezhik"))
				if DataRegistry.get_popushok(clean_id).is_empty():
					clean_id = "snezhik"
				species_id = clean_id
				visual.apply_species(clean_id)
				visual.set_groomed_clean(true)
			visual.play_action("greet", 1.25)
			visual.trigger_puff("Пиии-мух! Спасибо, теперь мне тепло — бегу к Банькам!")

		owner_burrows.on_lost_trepuh_calmed(self, p)
		_depart_safely_home()

	func _depart_safely_home() -> void:
		await get_tree().create_timer(1.35).timeout
		if not is_instance_valid(self):
			return
		var tw := create_tween()
		tw.tween_property(self, "modulate:a", 0.0, 0.45)
		tw.parallel().tween_property(self, "position:y", position.y - 12.0, 0.45)
		await tw.finished
		if is_instance_valid(self):
			visible = false
			if _col_shape != null:
				_col_shape.set_deferred("disabled", true)


func _ready() -> void:
	_run_seed = int(Time.get_ticks_usec() ^ randi())
	current_depth = 1
	_local_max_depth = maxi(1, _get_max_depth_record(1))

	_ysort = Node2D.new()
	_ysort.name = "YSort"
	_ysort.y_sort_enabled = true
	add_child(_ysort)

	_floor_canvas = BurrowFloorCanvas.new()
	_floor_canvas.name = "BurrowFloorCanvas"
	_floor_canvas.z_index = -25
	add_child(_floor_canvas)

	_shadow_layer = BurrowShadowLayer.new()
	_shadow_layer.name = "BurrowShadowLayer"
	_shadow_layer.z_index = -17
	add_child(_shadow_layer)

	_spore_layer = BurrowSporeLayer.new()
	_spore_layer.name = "BurrowSporeLayer"
	_spore_layer.z_index = 12
	add_child(_spore_layer)

	_spawn_player()
	_build_hud()
	_build_fade_overlay()

	var overlay := get_tree().root.get_node_or_null("Main/LightingLayer/LightingOverlay") as ColorRect
	if overlay != null:
		_light_mat = overlay.material as ShaderMaterial

	EventBus.ui_modal_changed.connect(_on_ui_modal_changed)
	EventBus.zoom_delta_requested.connect(_on_zoom_delta_requested)
	EventBus.time_updated.connect(_on_time_updated)
	EventBus.game_loaded.connect(_on_game_loaded)

	_record_floor_progress(current_depth)
	_build_floor(current_depth)
	_update_lighting_shader()
	_update_hud()

	var biome: Dictionary = _get_biome_palette(current_depth)
	var bname: String = str(biome.get("name", "Моховые Корни"))
	var spore_suffix: String = " (День глубинных спор: бонус пуговок!)" if _is_deep_spores_day() else ""
	EventBus.toast_message.emit("Корневые Норы · Глубина 1 — %s%s" % [bname, spore_suffix])


func _exit_tree() -> void:
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.disconnect(_on_viewport_size_changed)
	if EventBus.ui_modal_changed.is_connected(_on_ui_modal_changed):
		EventBus.ui_modal_changed.disconnect(_on_ui_modal_changed)
	if EventBus.zoom_delta_requested.is_connected(_on_zoom_delta_requested):
		EventBus.zoom_delta_requested.disconnect(_on_zoom_delta_requested)
	if EventBus.time_updated.is_connected(_on_time_updated):
		EventBus.time_updated.disconnect(_on_time_updated)
	if EventBus.game_loaded.is_connected(_on_game_loaded):
		EventBus.game_loaded.disconnect(_on_game_loaded)
	EventBus.interact_prompt_changed.emit("")


func _on_ui_modal_changed(is_blocking: bool) -> void:
	_ui_locked = is_blocking


func _on_zoom_delta_requested(delta: float) -> void:
	_apply_zoom(_zoom_level + delta)


func _on_time_updated(_h: float, _phase: String, _is_night: bool) -> void:
	_update_lighting_shader()


func _on_game_loaded() -> void:
	_local_max_depth = maxi(_local_max_depth, _get_max_depth_record(current_depth))
	_update_hud()
	_update_lighting_shader()


func _get_biome_palette(depth: int) -> Dictionary:
	var idx: int = posmod(depth - 1, BIOME_PALETTES.size())
	return BIOME_PALETTES[idx]


func _record_floor_progress(depth: int) -> bool:
	var prev_best: int = _get_max_depth_record(_local_max_depth)
	var is_new_record: bool = depth > prev_best
	if FluffSystem.has_method("record_deep_burrow_floor"):
		var res: Variant = FluffSystem.call("record_deep_burrow_floor", depth)
		if typeof(res) == TYPE_BOOL:
			is_new_record = bool(res)
	_local_max_depth = maxi(_local_max_depth, maxi(depth, _get_max_depth_record(depth)))
	return is_new_record


func _spawn_player() -> void:
	player = PlayerPopushok.new()
	player.name = "PlayerPopushok"
	player.indoor_mode = true
	player.position = Vector2(128.0, 128.0)
	_ysort.add_child(player)
	if player.visual != null:
		player.visual.set_facing(1.0)

	_cam = Camera2D.new()
	_cam.enabled = true
	_cam.zoom = Vector2(_zoom_level, _zoom_level)
	_cam.limit_left = 0
	_cam.limit_top = 0
	_cam.limit_right = int(MAP_W)
	_cam.limit_bottom = int(MAP_H)
	player.add_child(_cam)
	_cam.make_current()
	_apply_zoom(_zoom_level)
	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.connect(_on_viewport_size_changed)


func _on_viewport_size_changed() -> void:
	_apply_zoom(_zoom_level)


func _build_fade_overlay() -> void:
	_fade_layer = CanvasLayer.new()
	_fade_layer.name = "BurrowFadeLayer"
	_fade_layer.layer = 15
	add_child(_fade_layer)

	_fade_rect = ColorRect.new()
	_fade_rect.name = "BurrowFadeRect"
	_fade_rect.color = Color(0.03, 0.02, 0.05, 0.0)
	_fade_rect.anchor_left = 0.0
	_fade_rect.anchor_top = 0.0
	_fade_rect.anchor_right = 1.0
	_fade_rect.anchor_bottom = 1.0
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_layer.add_child(_fade_rect)


func _build_hud() -> void:
	_hud_layer = CanvasLayer.new()
	_hud_layer.name = "BurrowsHudLayer"
	_hud_layer.layer = 6
	add_child(_hud_layer)

	_hud_panel = PanelContainer.new()
	_hud_panel.name = "BurrowsDepthPill"
	_hud_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_hud_panel.position = Vector2(16.0, 212.0)
	_hud_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_normal.png", 12, 7))
	_hud_layer.add_child(_hud_panel)

	var vbox := VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 1)
	_hud_panel.add_child(vbox)

	_hud_title_label = PopuhovoTheme.make_label(
		"Корневые Норы · Глубина 1 (Рекорд: 1)",
		12,
		PopuhovoTheme.GOLD_ACCENT,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_hud_title_label.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_hud_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_title_label.add_theme_color_override("font_outline_color", Color(0.14, 0.06, 0.02, 0.92))
	_hud_title_label.add_theme_constant_override("outline_size", 1)
	vbox.add_child(_hud_title_label)

	_hud_detail_label = PopuhovoTheme.make_label(
		"Моховые Корни · Сундуки: 0/3 · Камни: 0/3",
		12,
		PopuhovoTheme.CREAM_LIGHT,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_hud_detail_label.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_hud_detail_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_detail_label.add_theme_color_override("font_outline_color", Color(0.14, 0.06, 0.02, 0.90))
	_hud_detail_label.add_theme_constant_override("outline_size", 1)
	vbox.add_child(_hud_detail_label)


# === Procedural Cozy Room-and-Corridor Floor Generator ===

func _clear_current_floor() -> void:
	for n: Node in _floor_nodes:
		if is_instance_valid(n):
			n.queue_free()
	_floor_nodes.clear()
	if _wall_body != null and is_instance_valid(_wall_body):
		_wall_body.queue_free()
		_wall_body = null
	_exit_stairs = null
	_descent_portal = null
	_rest_spring = null
	_lost_trepuh = null
	_glow_stones.clear()
	_treasures.clear()
	_shrooms.clear()
	_puddles.clear()
	_shadow_entries.clear()
	_reserved_spots.clear()
	_rooms.clear()
	_walkable_cells.clear()


func _init_empty_grid() -> void:
	_grid.clear()
	for _y in range(GRID_H):
		var row: Array[int] = []
		row.resize(GRID_W)
		row.fill(0)
		_grid.append(row)


func _set_cell(gx: int, gy: int, val: int) -> void:
	if gx < 2 or gx > 17 or gy < 2 or gy > 12:
		return
	var row: Array = _grid[gy] as Array
	row[gx] = val


func _is_cell_walkable(gx: int, gy: int) -> bool:
	if gx < 0 or gx >= GRID_W or gy < 0 or gy >= GRID_H:
		return false
	var row: Array = _grid[gy] as Array
	return int(row[gx]) == 1


func _cell_to_world(c: Vector2i) -> Vector2:
	return Vector2((float(c.x) + 0.5) * TILE, (float(c.y) + 0.5) * TILE)


func _carve_rounded_room(rect: Rect2i, rng: RandomNumberGenerator) -> void:
	for y in range(rect.position.y, rect.position.y + rect.size.y):
		for x in range(rect.position.x, rect.position.x + rect.size.x):
			_set_cell(x, y, 1)
	# Trim 1-2 outer corners softly for organic cozy cavern silhouettes
	if rect.size.x >= 4 and rect.size.y >= 4:
		var corners: Array[Vector2i] = [
			Vector2i(rect.position.x, rect.position.y),
			Vector2i(rect.position.x + rect.size.x - 1, rect.position.y),
			Vector2i(rect.position.x, rect.position.y + rect.size.y - 1),
			Vector2i(rect.position.x + rect.size.x - 1, rect.position.y + rect.size.y - 1),
		]
		for corner: Vector2i in corners:
			if rng.randf() < 0.45:
				_set_cell(corner.x, corner.y, 0)


func _carve_wide_corridor(a: Vector2i, b: Vector2i, width: int, rng: RandomNumberGenerator) -> void:
	var w: int = clampi(width, 2, 3)
	var horiz_first: bool = rng.randf() < 0.5
	var cur := a
	if horiz_first:
		var sx: int = 1 if b.x >= cur.x else -1
		while cur.x != b.x:
			_stamp_brush(cur, w)
			cur.x += sx
		var sy: int = 1 if b.y >= cur.y else -1
		while cur.y != b.y:
			_stamp_brush(cur, w)
			cur.y += sy
		_stamp_brush(cur, w)
	else:
		var sy: int = 1 if b.y >= cur.y else -1
		while cur.y != b.y:
			_stamp_brush(cur, w)
			cur.y += sy
		var sx: int = 1 if b.x >= cur.x else -1
		while cur.x != b.x:
			_stamp_brush(cur, w)
			cur.x += sx
		_stamp_brush(cur, w)


func _stamp_brush(center: Vector2i, width: int) -> void:
	var half_lo: int = 0 if width == 2 else -1
	var half_hi: int = 1
	for dy in range(half_lo, half_hi + 1):
		for dx in range(half_lo, half_hi + 1):
			_set_cell(center.x + dx, center.y + dy, 1)


func _room_center(r: Rect2i) -> Vector2i:
	return Vector2i(r.position.x + int(floorf(float(r.size.x) * 0.5)), r.position.y + int(floorf(float(r.size.y) * 0.5)))


func _collect_reachable_cells(start: Vector2i) -> Array[Vector2i]:
	var visited: Dictionary = {}
	var queue: Array[Vector2i] = []
	if _is_cell_walkable(start.x, start.y):
		visited[start] = true
		queue.append(start)
	var head: int = 0
	var dirs: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	while head < queue.size():
		var cur: Vector2i = queue[head]
		head += 1
		for d: Vector2i in dirs:
			var nxt: Vector2i = cur + d
			if not visited.has(nxt) and _is_cell_walkable(nxt.x, nxt.y):
				visited[nxt] = true
				queue.append(nxt)
	return queue


func _build_wall_colliders() -> void:
	_wall_body = StaticBody2D.new()
	_wall_body.name = "BurrowWallColliders"
	_wall_body.collision_layer = 9
	_wall_body.collision_mask = 0

	# Merge contiguous wall cells horizontally per row for silky-smooth collision without snagging
	for y in range(GRID_H):
		var x: int = 0
		while x < GRID_W:
			if not _is_cell_walkable(x, y):
				var x0: int = x
				while x < GRID_W and not _is_cell_walkable(x, y):
					x += 1
				var run_w: float = float(x - x0) * TILE
				var col := CollisionShape2D.new()
				var sh := RectangleShape2D.new()
				sh.size = Vector2(run_w, TILE)
				col.shape = sh
				col.position = Vector2(float(x0) * TILE + run_w * 0.5, float(y) * TILE + TILE * 0.5)
				_wall_body.add_child(col)
			else:
				x += 1
	add_child(_wall_body)


func _is_interior_walkable(c: Vector2i) -> bool:
	return (
		_is_cell_walkable(c.x, c.y)
		and _is_cell_walkable(c.x - 1, c.y)
		and _is_cell_walkable(c.x + 1, c.y)
		and _is_cell_walkable(c.x, c.y - 1)
		and _is_cell_walkable(c.x, c.y + 1)
	)


func _is_spot_clear(wpos: Vector2, min_dist: float) -> bool:
	for sp: Vector2 in _reserved_spots:
		if sp.distance_to(wpos) < min_dist:
			return false
	for pd: Dictionary in _puddles:
		var ppos: Vector2 = pd["pos"] as Vector2
		if ppos.distance_to(wpos) < float(pd["rx"]) + 20.0:
			return false
	return true


func _pick_spot_in_rooms(
	room_indices: Array[int],
	rng: RandomNumberGenerator,
	min_dist: float = 44.0,
	prefer_interior: bool = true
) -> Vector2:
	var candidates: Array[Vector2i] = []
	for ri: int in room_indices:
		if ri < 0 or ri >= _rooms.size():
			continue
		var r: Rect2i = _rooms[ri]
		for y in range(r.position.y, r.position.y + r.size.y):
			for x in range(r.position.x, r.position.x + r.size.x):
				var c := Vector2i(x, y)
				if _is_cell_walkable(x, y):
					if not prefer_interior or _is_interior_walkable(c):
						candidates.append(c)

	# Shuffle deterministically with rng
	for i in range(candidates.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tmp: Vector2i = candidates[i]
		candidates[i] = candidates[j]
		candidates[j] = tmp

	for c: Vector2i in candidates:
		var wp: Vector2 = _cell_to_world(c)
		if _is_spot_clear(wp, min_dist):
			_reserved_spots.append(wp)
			return wp

	# Fallback across all reachable walkable cells with slightly relaxed clearance
	var all_copy: Array[Vector2i] = _walkable_cells.duplicate()
	for i in range(all_copy.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tmp: Vector2i = all_copy[i]
		all_copy[i] = all_copy[j]
		all_copy[j] = tmp

	for relax: float in [min_dist, 32.0, 22.0]:
		for c: Vector2i in all_copy:
			var wp: Vector2 = _cell_to_world(c)
			if _is_spot_clear(wp, relax):
				_reserved_spots.append(wp)
				return wp

	var fb_pos: Vector2 = _cell_to_world(_start_center_cell)
	_reserved_spots.append(fb_pos)
	return fb_pos


func _build_floor(depth: int) -> void:
	_clear_current_floor()
	_init_empty_grid()

	var floor_seed: int = hash(depth * 7919 + TimeSystem.total_days * 313 + _run_seed)
	var rng := RandomNumberGenerator.new()
	rng.seed = floor_seed
	var biome: Dictionary = _get_biome_palette(depth)

	# 1. Carve 3-4 interconnected spacious rounded rooms inside x: 2..17, y: 2..12
	var start_w: int = rng.randi_range(4, 5)
	var start_h: int = rng.randi_range(4, 5)
	var start_x: int = rng.randi_range(2, 4)
	var start_y: int = rng.randi_range(2, 4)
	var room_start := Rect2i(start_x, start_y, start_w, start_h)

	var exit_w: int = rng.randi_range(4, 5)
	var exit_h: int = rng.randi_range(4, 5)
	var exit_x: int = rng.randi_range(12, 18 - exit_w)
	var exit_y: int = rng.randi_range(7, 13 - exit_h)
	var room_exit := Rect2i(exit_x, exit_y, exit_w, exit_h)

	var mid1_w: int = rng.randi_range(4, 5)
	var mid1_h: int = rng.randi_range(3, 4)
	var mid1_x: int = rng.randi_range(9, 17 - mid1_w)
	var mid1_y: int = rng.randi_range(2, 4)
	var room_mid1 := Rect2i(mid1_x, mid1_y, mid1_w, mid1_h)

	_rooms.append(room_start)
	_rooms.append(room_mid1)

	var has_fourth_room: bool = (depth % 3 == 0) or (rng.randf() < 0.72)
	if has_fourth_room:
		var mid2_w: int = rng.randi_range(4, 5)
		var mid2_h: int = rng.randi_range(3, 4)
		var mid2_x: int = rng.randi_range(3, 8)
		var mid2_y: int = rng.randi_range(8, 13 - mid2_h)
		var room_mid2 := Rect2i(mid2_x, mid2_y, mid2_w, mid2_h)
		_rooms.append(room_mid2)

	_rooms.append(room_exit)

	for r: Rect2i in _rooms:
		_carve_rounded_room(r, rng)

	# Guarantee exact room centers are walkable
	_start_center_cell = _room_center(room_start)
	_exit_center_cell = _room_center(room_exit)
	for r: Rect2i in _rooms:
		var rc: Vector2i = _room_center(r)
		_stamp_brush(rc, 2)

	# 2. Carve wide 2-3 tile (64-96px!) mossy corridors connecting all rooms
	var c_start: Vector2i = _room_center(room_start)
	var c_mid1: Vector2i = _room_center(room_mid1)
	var c_exit: Vector2i = _room_center(room_exit)
	_carve_wide_corridor(c_start, c_mid1, rng.randi_range(2, 3), rng)
	_carve_wide_corridor(c_mid1, c_exit, rng.randi_range(2, 3), rng)

	if has_fourth_room:
		var c_mid2: Vector2i = _room_center(_rooms[2])
		_carve_wide_corridor(c_start, c_mid2, rng.randi_range(2, 3), rng)
		_carve_wide_corridor(c_mid2, c_exit, rng.randi_range(2, 3), rng)
		if rng.randf() < 0.5:
			_carve_wide_corridor(c_mid1, c_mid2, 2, rng)

	# 3. Guarantee 100% connectivity via BFS flood-fill
	_walkable_cells = _collect_reachable_cells(_start_center_cell)
	if not _walkable_cells.has(_exit_center_cell):
		_carve_wide_corridor(_start_center_cell, _exit_center_cell, 2, rng)
		_walkable_cells = _collect_reachable_cells(_start_center_cell)

	# 4. Build collision walls
	_build_wall_colliders()

	# 5. Reserve Start Room Stairs & Player Spawn + Far Room Descent Portal
	var stairs_cell := Vector2i(clampi(_start_center_cell.x, room_start.position.x + 1, room_start.position.x + room_start.size.x - 2), room_start.position.y + 1)
	if not _is_cell_walkable(stairs_cell.x, stairs_cell.y):
		stairs_cell = _start_center_cell
	var stairs_pos: Vector2 = _cell_to_world(stairs_cell)
	_reserved_spots.append(stairs_pos)

	_exit_stairs = BurrowExitStairs.new()
	_exit_stairs.name = "BurrowExitStairs"
	_exit_stairs.position = stairs_pos
	_ysort.add_child(_exit_stairs)
	_floor_nodes.append(_exit_stairs)
	_shadow_entries.append(Vector3(stairs_pos.x, stairs_pos.y + 2.0, 26.0))

	# Place player safely one tile below stairs (guaranteed walkable!)
	var spawn_cell := Vector2i(stairs_cell.x, stairs_cell.y + 1)
	if not _is_cell_walkable(spawn_cell.x, spawn_cell.y):
		spawn_cell = _start_center_cell
	var player_spawn: Vector2 = _cell_to_world(spawn_cell)
	_reserved_spots.append(player_spawn)
	if player != null and is_instance_valid(player):
		player.position = player_spawn
		player.velocity = Vector2.ZERO
		if player.visual != null:
			player.visual.set_facing(1.0)
	_reposition_active_companions(player_spawn)

	# Far Room Spiral Descent Portal
	var portal_pos: Vector2 = _cell_to_world(_exit_center_cell)
	_reserved_spots.append(portal_pos)
	_descent_portal = BurrowDescentPortal.new()
	_descent_portal.name = "BurrowDescentPortal"
	_descent_portal.owner_burrows = self
	_descent_portal.next_depth = depth + 1
	_descent_portal.position = portal_pos
	_ysort.add_child(_descent_portal)
	_floor_nodes.append(_descent_portal)
	_shadow_entries.append(Vector3(portal_pos.x, portal_pos.y + 4.0, 28.0))

	# 6. Place 1-2 Cozy Avoidable Shallow Damp Puddles (strictly interior walkable spots!)
	var puddle_count: int = rng.randi_range(1, 2)
	var interior_cells: Array[Vector2i] = []
	for c: Vector2i in _walkable_cells:
		if _is_interior_walkable(c):
			interior_cells.append(c)
	for i in range(interior_cells.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tmp: Vector2i = interior_cells[i]
		interior_cells[i] = interior_cells[j]
		interior_cells[j] = tmp
	for c: Vector2i in interior_cells:
		if _puddles.size() >= puddle_count:
			break
		var wp: Vector2 = _cell_to_world(c)
		if _is_spot_clear(wp, 56.0):
			_puddles.append({
				"pos": wp,
				"rx": rng.randf_range(13.0, 16.0),
				"ry": rng.randf_range(8.5, 10.5),
				"cd": 0.0,
			})

	# Room index lists for balanced distribution
	var mid_rooms: Array[int] = []
	for ri in range(1, _rooms.size() - 1):
		mid_rooms.append(ri)
	var non_start_rooms: Array[int] = []
	for ri in range(1, _rooms.size()):
		non_start_rooms.append(ri)
	var all_rooms: Array[int] = []
	for ri in range(_rooms.size()):
		all_rooms.append(ri)

	# 7. Cozy Rest Spring on every 3rd floor (depth % 3 == 0)
	if depth % 3 == 0:
		var spring_pos: Vector2 = _pick_spot_in_rooms(mid_rooms if not mid_rooms.is_empty() else non_start_rooms, rng, 52.0, true)
		_rest_spring = BurrowRestSpring.new()
		_rest_spring.name = "BurrowRestSpring"
		_rest_spring.owner_burrows = self
		_rest_spring.position = spring_pos
		_ysort.add_child(_rest_spring)
		_floor_nodes.append(_rest_spring)
		_shadow_entries.append(Vector3(spring_pos.x, spring_pos.y + 2.0, 28.0))

	# 8. 2-3 Dormant Glow-Stones
	var stone_count: int = rng.randi_range(2, 3)
	var stone_lit_col: Color = biome["stone_col"] as Color
	var stone_dim_col: Color = biome["stone_dim"] as Color
	for s_i in range(stone_count):
		var pref_rooms: Array[int] = all_rooms if s_i == 0 else non_start_rooms
		var st_pos: Vector2 = _pick_spot_in_rooms(pref_rooms, rng, 46.0, false)
		var st := BurrowGlowStone.new()
		st.name = "BurrowGlowStone_%d" % s_i
		st.owner_burrows = self
		st.lit_color = stone_lit_col
		st.dim_color = stone_dim_col
		st.position = st_pos
		_ysort.add_child(st)
		_floor_nodes.append(st)
		_glow_stones.append(st)
		_shadow_entries.append(Vector3(st_pos.x, st_pos.y + 1.0, 13.0))

	# 9. 2-3 Treasure Chests / Crystal Veins
	var treasure_count: int = rng.randi_range(2, 3)
	var crys_a: Color = biome["crystal_a"] as Color
	var crys_b: Color = biome["crystal_b"] as Color
	for t_i in range(treasure_count):
		var tr_pos: Vector2 = _pick_spot_in_rooms(non_start_rooms, rng, 44.0, false)
		var tr := BurrowTreasureNode.new()
		tr.name = "BurrowTreasure_%d" % t_i
		tr.owner_burrows = self
		tr.variant_kind = "chest" if (t_i % 2 == 0) else "vein"
		tr.accent_color = crys_a if (t_i % 2 == 0) else crys_b
		tr.position = tr_pos
		_ysort.add_child(tr)
		_floor_nodes.append(tr)
		_treasures.append(tr)
		_shadow_entries.append(Vector3(tr_pos.x, tr_pos.y + 1.0, 13.0))

	# 10. Lost Sleepy Trepuh (every odd floor OR 65% of even floors!)
	var spawn_trepuh: bool = (depth % 2 == 1) or (rng.randf() < 0.65)
	if spawn_trepuh:
		var tp_pos: Vector2 = _pick_spot_in_rooms(mid_rooms if not mid_rooms.is_empty() else non_start_rooms, rng, 44.0, true)
		_lost_trepuh = BurrowLostTrepuh.new()
		_lost_trepuh.name = "BurrowLostTrepuh"
		_lost_trepuh.owner_burrows = self
		var alt_trepuh: String = "trepuh" if not DataRegistry.get_popushok("trepuh").is_empty() else "sleepy_trepuh"
		_lost_trepuh.species_id = "labyrinth_trepuh_king" if (rng.randf() < 0.45) else alt_trepuh
		_lost_trepuh.is_washed = false
		_lost_trepuh.position = tp_pos
		_ysort.add_child(_lost_trepuh)
		_floor_nodes.append(_lost_trepuh)
		_shadow_entries.append(Vector3(tp_pos.x, tp_pos.y + 1.0, 11.0))

	# 11. 2 Decorative Glowing Mushroom Clusters casting soft bioluminescent pools
	var shroom_spore_col: Color = biome["spore_col"] as Color
	for sh_i in range(2):
		var sh_pos: Vector2 = _pick_spot_in_rooms(all_rooms, rng, 40.0, false)
		var sh := BurrowGlowShroom.new()
		sh.name = "BurrowGlowShroom_%d" % sh_i
		sh.flip_h = (sh_i % 2 == 1)
		sh.spore_color = Color(shroom_spore_col.r, shroom_spore_col.g, shroom_spore_col.b, 0.86)
		sh.position = sh_pos
		_ysort.add_child(sh)
		_floor_nodes.append(sh)
		_shrooms.append(sh)
		_shadow_entries.append(Vector3(sh_pos.x, sh_pos.y + 2.0, 18.0))

	# 12. Render 16-bit procedural tile canvas, shadows, and ambient spores
	_floor_canvas.setup(_grid, biome, _puddles, floor_seed)
	_shadow_layer.entries = _shadow_entries.duplicate()
	_shadow_layer.queue_redraw()
	_spore_layer.setup(_walkable_cells, biome["spore_col"] as Color, floor_seed)

	_update_hud()
	_update_lighting_shader()


func _reposition_active_companions(anchor: Vector2) -> void:
	if _ysort == null:
		return
	for ch in _ysort.get_children():
		if ch is NpcPopushok and ch.name.begins_with("Companion_"):
			var comp := ch as NpcPopushok
			comp.position = anchor + Vector2(-18.0, 4.0)


func verify_floor_connectivity() -> Dictionary:
	var reached: Array[Vector2i] = _collect_reachable_cells(_start_center_cell)
	var biome: Dictionary = _get_biome_palette(current_depth)
	return {
		"depth": current_depth,
		"biome": str(biome.get("name", "")),
		"rooms": _rooms.size(),
		"walkable_cells": _walkable_cells.size(),
		"start_to_exit_connected": reached.has(_exit_center_cell),
		"glow_stones": _glow_stones.size(),
		"treasures": _treasures.size(),
		"has_trepuh": _lost_trepuh != null and is_instance_valid(_lost_trepuh),
		"has_rest_spring": _rest_spring != null and is_instance_valid(_rest_spring),
		"shrooms": _shrooms.size(),
		"puddles": _puddles.size(),
	}


# === Interactive Handlers ===

func descend_to_next_floor(p: Node) -> void:
	if _is_transitioning:
		return
	_is_transitioning = true
	EventBus.interact_prompt_changed.emit("")
	if _descent_portal != null and is_instance_valid(_descent_portal):
		_descent_portal.play_burst()
	if p != null and p.has_method("play_interaction_emote"):
		p.play_interaction_emote("peek", 0.45, _descent_portal.global_position if _descent_portal != null else global_position)
	AudioSystem.play_pickup()
	AudioSystem.play_flute_note(659.25, 0.34, 0.16)

	if _fade_rect != null:
		var tw_out := create_tween()
		tw_out.tween_property(_fade_rect, "color:a", 1.0, 0.18)
		await tw_out.finished
	if not is_instance_valid(self):
		return

	current_depth += 1
	var is_new_record: bool = _record_floor_progress(current_depth)
	_build_floor(current_depth)

	if _fade_rect != null:
		var tw_in := create_tween()
		tw_in.tween_property(_fade_rect, "color:a", 0.0, 0.18)
		await tw_in.finished
	if not is_instance_valid(self):
		return

	_is_transitioning = false
	var biome: Dictionary = _get_biome_palette(current_depth)
	var bname: String = str(biome.get("name", ""))
	if is_new_record:
		AudioSystem.play_celebrate_chord()
		EventBus.toast_message.emit("★ Новый рекорд! Корневые Норы: Глубина %d — %s!" % [current_depth, bname])
	else:
		EventBus.toast_message.emit("Корневые Норы · Глубина %d — %s" % [current_depth, bname])


func interact_glow_stone(stone: BurrowGlowStone, p: Node) -> void:
	if stone == null:
		return
	if p != null and p.has_method("play_interaction_emote"):
		p.play_interaction_emote("lamp", 0.85, stone.global_position)

	if stone.is_lit:
		AudioSystem.play_pickup()
		FluffSystem.change_fluffiness(2)
		EventBus.toast_message.emit("Светящийся камень мягко греет пушок! (+2% Пушёность)")
		return

	stone.ignite()
	if FluffSystem.has_method("add_rainbow_buttons"):
		FluffSystem.call("add_rainbow_buttons", 1)
	AudioSystem.play_celebrate_chord()
	_spawn_floating_icon(stone.global_position + Vector2(0.0, -34.0), TEX_ICON_BUTTON, false)
	ForageNode.spawn_floating_pickup(_ysort, stone.global_position + Vector2(0.0, -24.0), "+1 Радужная пуговка", true)
	_update_hud()
	_update_lighting_shader()

	var lit_cnt: int = _count_lit_stones()
	if lit_cnt >= _glow_stones.size():
		EventBus.toast_message.emit("★ Все светящиеся камни зала зажжены (%d/%d)! Пещера озарилась теплом (+1 Радужная пуговка)" % [lit_cnt, _glow_stones.size()])
	else:
		EventBus.toast_message.emit("Светящийся камень вспыхнул! (%d/%d, +1 Радужная пуговка)" % [lit_cnt, _glow_stones.size()])


func _pick_relic_id() -> String:
	var found_var: Variant = FluffSystem.get("deep_relics_found")
	var uncollected: Array[String] = []
	if typeof(found_var) == TYPE_ARRAY:
		var found_arr: Array = found_var as Array
		for rid: String in RELIC_IDS:
			if not found_arr.has(rid):
				uncollected.append(rid)
	if not uncollected.is_empty():
		return uncollected[randi() % uncollected.size()]
	return RELIC_IDS[randi() % RELIC_IDS.size()]


func interact_treasure(node: BurrowTreasureNode, p: Node) -> void:
	if node == null or node.opened:
		return
	node.mark_opened()
	if p != null and p.has_method("play_interaction_emote"):
		p.play_interaction_emote("treasure", 0.9, node.global_position)

	var item_id: String = LOOT_ITEMS[randi() % LOOT_ITEMS.size()]
	var item_name: String = _get_item_display_name(item_id)
	FluffSystem.add_item(item_id, 1, true)

	# Roll star quality scaling with depth
	var star_tier: int = 0
	if FluffSystem.has_method("roll_item_star_quality"):
		var sq: Variant = FluffSystem.call("roll_item_star_quality", item_id, 0.08 * float(current_depth))
		if typeof(sq) == TYPE_INT:
			star_tier = int(sq)
		elif typeof(sq) == TYPE_BOOL and bool(sq):
			star_tier = 1
		elif typeof(sq) == TYPE_STRING and not str(sq).is_empty() and str(sq) != "normal":
			star_tier = 1

	# Rainbow Buttons (+1..+3, boosted on deep_spores gazette day!)
	var spores_day: bool = _is_deep_spores_day()
	var btn_reward: int = randi_range(1, 3) + (1 if spores_day else 0)
	if FluffSystem.has_method("add_rainbow_buttons"):
		FluffSystem.call("add_rainbow_buttons", btn_reward)

	var icon_tex: Texture2D = _get_icon_for_item(item_id)
	_spawn_floating_icon(node.global_position + Vector2(0.0, -30.0), icon_tex, star_tier > 0)
	if star_tier > 0:
		_spawn_floating_icon(node.global_position + Vector2(14.0, -34.0), TEX_STAR_BERRY, true)

	# On depth >= 2, chance to uncover one of the 3 Ancient Deep Relics
	var relic_found_id: String = ""
	if current_depth >= 2:
		var relic_chance: float = clampf(0.28 + 0.06 * float(current_depth - 2) + (0.12 if spores_day else 0.0), 0.25, 0.65)
		if randf() < relic_chance:
			relic_found_id = _pick_relic_id()
			if FluffSystem.has_method("record_deep_relic"):
				FluffSystem.call("record_deep_relic", relic_found_id)

	var star_tag: String = " ★" if star_tier > 0 else ""
	if not relic_found_id.is_empty():
		var r_name: String = str(RELIC_NAMES.get(relic_found_id, "Древняя реликвия"))
		_spawn_floating_icon(node.global_position + Vector2(-14.0, -38.0), _get_icon_for_item(relic_found_id), true)
		ForageNode.spawn_floating_pickup(_ysort, node.global_position + Vector2(0.0, -22.0), "★ %s!" % r_name, true)
		AudioSystem.play_coronation_fanfare()
		EventBus.toast_message.emit("★ Древняя Реликвия: %s! А также +1 %s%s и +%d Радужн. пуг." % [r_name, item_name, star_tag, btn_reward])
	else:
		ForageNode.spawn_floating_pickup(_ysort, node.global_position + Vector2(0.0, -20.0), "+1 %s%s · +%d пуг." % [item_name, star_tag, btn_reward], star_tier > 0 or btn_reward >= 3)
		AudioSystem.play_pickup()
		AudioSystem.play_celebrate_chord()
		var spore_note: String = " (бонус спор-дня!)" if spores_day else ""
		EventBus.toast_message.emit("Находка: +1 %s%s и +%d Радужных пуговок%s!" % [item_name, star_tag, btn_reward, spore_note])

	_update_hud()
	_update_lighting_shader()


func on_lost_trepuh_calmed(trepuh: BurrowLostTrepuh, p: Node) -> void:
	if p != null and p.has_method("play_interaction_emote"):
		p.play_interaction_emote("groom", 1.0, trepuh.global_position)
	if FluffSystem.has_method("record_deep_trepuh_calmed"):
		FluffSystem.call("record_deep_trepuh_calmed")
	if FluffSystem.has_method("add_rainbow_buttons"):
		FluffSystem.call("add_rainbow_buttons", 2)
	FluffSystem.change_fluffiness(6)
	AudioSystem.play_chirp("snezhik")
	AudioSystem.play_celebrate_chord()
	_spawn_floating_icon(trepuh.global_position + Vector2(0.0, -30.0), TEX_ICON_BUTTON, true)
	ForageNode.spawn_floating_pickup(_ysort, trepuh.global_position + Vector2(0.0, -22.0), "★ Трепух согрет! +2 пуг.", true)
	EventBus.toast_message.emit("★ Ты успокоил сонного трепуха — он распушился и благополучно вернулся к Подземным Банькам! (+2 пуг., +6% Пушёность)")
	_update_lighting_shader()


func interact_rest_spring(spring: BurrowRestSpring, p: Node) -> void:
	spring.play_bubble_burst()
	if p != null and p.has_method("play_interaction_emote"):
		p.play_interaction_emote("bath", 1.15, spring.global_position)
	FluffSystem.change_fluffiness(100)
	FluffSystem.restore_energy(100.0)
	FluffSystem.restore_cleanliness(100.0)
	FluffSystem.restore_groom(35.0)
	AudioSystem.play_bubble_pop()
	AudioSystem.play_wash_splash()
	ForageNode.spawn_floating_pickup(_ysort, spring.global_position + Vector2(0.0, -32.0), "★ 100% Пух, Силы и Чистота!", true)
	EventBus.toast_message.emit("Тёплый подземный родник восстановил 100% Пушёности, Энергии и Чистоты!")


func _spawn_floating_icon(wpos: Vector2, tex: Texture2D, is_star: bool) -> void:
	if _ysort == null or tex == null:
		return
	var ic := FloatingRewardIcon.new()
	ic.position = wpos
	ic.icon_tex = tex
	ic.is_star = is_star
	_ysort.add_child(ic)


func _spawn_puddle_splash(wpos: Vector2) -> void:
	if _ysort == null:
		return
	var splash := BurrowSplashParticles.new()
	splash.position = wpos
	_ysort.add_child(splash)


func _tick_puddles(delta: float) -> void:
	if player == null or not is_instance_valid(player) or _is_transitioning:
		return
	for pd: Dictionary in _puddles:
		var cd: float = maxf(0.0, float(pd["cd"]) - delta)
		pd["cd"] = cd
		if cd > 0.0:
			continue
		var ppos: Vector2 = pd["pos"] as Vector2
		var rx: float = float(pd["rx"])
		var ry: float = float(pd["ry"])
		var diff: Vector2 = player.position - ppos
		var norm_d: float = (diff.x * diff.x) / maxf(1.0, rx * rx) + (diff.y * diff.y) / maxf(1.0, ry * ry)
		if norm_d <= 0.85 and player.velocity.length() > 8.0:
			pd["cd"] = 2.4
			_spawn_puddle_splash(player.position)
			AudioSystem.play_wash_splash()
			FluffSystem.restore_cleanliness(-2.0)
			ForageNode.spawn_floating_pickup(_ysort, player.position + Vector2(0.0, -18.0), "Плюх! -2 Чистота", false)


# === HUD & Progress Helpers ===

func _count_lit_stones() -> int:
	var n: int = 0
	for st: BurrowGlowStone in _glow_stones:
		if is_instance_valid(st) and st.is_lit:
			n += 1
	return n


func _count_opened_treasures() -> int:
	var n: int = 0
	for tr: BurrowTreasureNode in _treasures:
		if is_instance_valid(tr) and tr.opened:
			n += 1
	return n


func _compute_banner_y() -> float:
	var target_y: float = 212.0
	var hud_node := get_tree().root.get_node_or_null("Main/UILayer/Hud")
	if hud_node != null:
		var q_var: Variant = hud_node.get("_quest_panel")
		if q_var is Control:
			var q_ctrl := q_var as Control
			if q_ctrl.visible:
				var q_h: float = maxf(q_ctrl.size.y, q_ctrl.get_combined_minimum_size().y)
				target_y = maxf(target_y, q_ctrl.position.y + q_h + 6.0)
		var b_var: Variant = hud_node.get("_sandbox_buff_pill")
		if b_var is Control:
			var b_ctrl := b_var as Control
			if b_ctrl.visible:
				var b_h: float = maxf(b_ctrl.size.y, b_ctrl.get_combined_minimum_size().y)
				target_y = maxf(target_y, b_ctrl.position.y + b_h + 6.0)
	return roundf(target_y)


func _update_hud() -> void:
	if _hud_panel == null:
		return
	var dialogue_busy: bool = player != null and player.dialogue_open
	if _ui_locked or dialogue_busy:
		_hud_panel.visible = false
		return

	_hud_panel.visible = true
	_hud_panel.position = Vector2(16.0, _compute_banner_y())

	var best_rec: int = _get_max_depth_record(_local_max_depth)
	var biome: Dictionary = _get_biome_palette(current_depth)
	var bname: String = str(biome.get("name", "Моховые Корни"))
	var tr_open: int = _count_opened_treasures()
	var tr_tot: int = _treasures.size()
	var st_lit: int = _count_lit_stones()
	var st_tot: int = _glow_stones.size()

	if _hud_title_label != null:
		_hud_title_label.text = "Корневые Норы · Глубина %d (Рекорд: %d)" % [current_depth, best_rec]
	if _hud_detail_label != null:
		var sp_tag: String = " · Спор-день!" if _is_deep_spores_day() else ""
		_hud_detail_label.text = "%s · Сундуки: %d/%d · Камни: %d/%d%s" % [bname, tr_open, tr_tot, st_lit, st_tot, sp_tag]
	_hud_panel.reset_size()


# === Zoom, Process & Dynamic Subterranean Lighting ===

func _apply_zoom(z: float) -> void:
	var vp: Vector2 = get_viewport_rect().size
	var min_z: float = 1.6
	if vp.x > 0.0 and vp.y > 0.0:
		min_z = maxf(min_z, maxf(vp.x / MAP_W, vp.y / MAP_H))
	var max_z: float = maxf(3.6, min_z)
	_zoom_level = clampf(z, min_z, max_z)
	if _cam != null:
		_cam.zoom = Vector2(_zoom_level, _zoom_level)


func _unhandled_input(event: InputEvent) -> void:
	if _ui_locked:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				_apply_zoom(_zoom_level + 0.25)
			elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_apply_zoom(_zoom_level - 0.25)


func _process(delta: float) -> void:
	_clock += delta
	if _floor_canvas != null:
		_floor_canvas.clock = _clock
		_floor_canvas.queue_redraw()
	if _spore_layer != null:
		_spore_layer.clock = _clock
		_spore_layer.queue_redraw()
	_tick_puddles(delta)
	_update_hud()
	_update_lighting_shader()


func _append_light(
	bucket: Array[Dictionary],
	wpos: Vector2,
	rad: float,
	inten: float,
	col: Vector4,
	cam_center: Vector2,
	flickers: bool = false,
	phase_off: float = 0.0
) -> void:
	var flk: float = (0.91 + 0.09 * sin(_clock * 4.2 + phase_off)) if flickers else 1.0
	bucket.append({
		"pos": wpos,
		"rad": rad,
		"inten": inten * flk,
		"col": col,
		"dist2": wpos.distance_squared_to(cam_center),
	})


func _sort_lights_by_dist(a: Dictionary, b: Dictionary) -> bool:
	return float(a["dist2"]) < float(b["dist2"])


func _update_lighting_shader() -> void:
	if _light_mat == null or _cam == null:
		return

	var total_stones: int = maxi(1, _glow_stones.size())
	var lit_ratio: float = clampf(float(_count_lit_stones()) / float(total_stones), 0.0, 1.0)
	var night_mix: float = lerpf(0.82, 0.62, lit_ratio)
	var dusk_mix: float = 0.24

	var vp_size: Vector2 = get_viewport_rect().size
	var virtual_res: Vector2 = vp_size / _zoom_level
	_light_mat.set_shader_parameter("u_virtual_res", virtual_res)
	_light_mat.set_shader_parameter("u_night_mix", night_mix)
	_light_mat.set_shader_parameter("u_dusk_mix", dusk_mix)
	_light_mat.set_shader_parameter("u_wipe_progress", 0.0)

	var cam_center: Vector2 = _cam.get_screen_center_position()
	var candidates: Array[Dictionary] = []
	var biome: Dictionary = _get_biome_palette(current_depth)

	# 1. Exit stairs warm daylight rope shaft
	if _exit_stairs != null and is_instance_valid(_exit_stairs):
		_append_light(candidates, _exit_stairs.global_position + Vector2(0.0, -16.0), 112.0, 0.96, Vector4(1.0, 0.92, 0.70, 1.0), cam_center, true, 0.6)

	# 2. Far Room Spiral Descent Portal cyan-violet glow
	if _descent_portal != null and is_instance_valid(_descent_portal):
		var pmix: float = 0.5 + 0.5 * sin(_clock * 2.6)
		var pcol := Vector4(lerpf(0.38, 0.74, pmix), lerpf(0.94, 0.60, pmix), 1.0, 1.0)
		_append_light(candidates, _descent_portal.global_position + Vector2(0.0, -10.0), 114.0, 1.02, pcol, cam_center, true, 1.7)

	# 3. Dormant & Lit Glow-Stones (radius 128 when lit!)
	for st_i in range(_glow_stones.size()):
		var st: BurrowGlowStone = _glow_stones[st_i]
		if not is_instance_valid(st):
			continue
		var c: Color = st.lit_color if st.is_lit else st.dim_color
		var rad: float = 128.0 if st.is_lit else 50.0
		var inten: float = 1.10 if st.is_lit else 0.46
		_append_light(candidates, st.global_position + Vector2(0.0, -22.0), rad, inten, Vector4(c.r, c.g, c.b, 1.0), cam_center, st.is_lit, 2.8 + float(st_i) * 1.4)

	# 4. Unopened Treasure Chests / Crystal Veins gentle shimmer
	for t_i in range(_treasures.size()):
		var tr: BurrowTreasureNode = _treasures[t_i]
		if not is_instance_valid(tr) or tr.opened:
			continue
		var tc: Color = Color(1.0, 0.88, 0.48) if tr.variant_kind == "chest" else tr.accent_color
		_append_light(candidates, tr.global_position + Vector2(0.0, -12.0), 58.0, 0.68, Vector4(tc.r, tc.g, tc.b, 1.0), cam_center, true, 4.1 + float(t_i))

	# 5. Lost Sleepy Trepuh warm cozy beacon while waiting to be calmed
	if _lost_trepuh != null and is_instance_valid(_lost_trepuh) and not _lost_trepuh.is_calmed:
		_append_light(candidates, _lost_trepuh.global_position + Vector2(0.0, -10.0), 66.0, 0.64, Vector4(1.0, 0.84, 0.72, 1.0), cam_center, true, 5.2)

	# 6. Cozy Rest Spring warm turquoise-amber pool (every 3rd floor)
	if _rest_spring != null and is_instance_valid(_rest_spring):
		_append_light(candidates, _rest_spring.global_position + Vector2(0.0, -16.0), 118.0, 0.96, Vector4(0.56, 0.96, 0.98, 1.0), cam_center, true, 6.4)

	# 7. Decorative Glowing Mushroom Clusters bioluminescent pools
	var sh_col: Vector4 = biome["shroom_light"] as Vector4
	for sh_i in range(_shrooms.size()):
		var sh: BurrowGlowShroom = _shrooms[sh_i]
		if not is_instance_valid(sh):
			continue
		_append_light(candidates, sh.global_position + Vector2(0.0, -16.0), 96.0, 0.86, sh_col, cam_center, true, 7.2 + float(sh_i) * 1.9)

	candidates.sort_custom(_sort_lights_by_dist)

	var pos_rad: Array[Vector4] = []
	var cols: Array[Vector4] = []
	var used: int = 0

	# Always reserve slot 0 for the player's warm personal lantern pool (radius = 86)
	if player != null and is_instance_valid(player):
		var p_vpos: Vector2 = (player.global_position - cam_center) + virtual_res * 0.5
		pos_rad.append(Vector4(p_vpos.x, p_vpos.y - 6.0, 86.0, 0.88))
		cols.append(Vector4(1.0, 0.90, 0.66, 1.0))
		used = 1

	var max_extra: int = mini(candidates.size(), MAX_LIGHTS - used)
	for i in range(max_extra):
		var ld: Dictionary = candidates[i]
		var wpos: Vector2 = ld["pos"] as Vector2
		var vpos: Vector2 = (wpos - cam_center) + virtual_res * 0.5
		pos_rad.append(Vector4(vpos.x, vpos.y, float(ld["rad"]), float(ld["inten"])))
		cols.append(ld["col"] as Vector4)
		used += 1

	while pos_rad.size() < MAX_LIGHTS:
		pos_rad.append(Vector4.ZERO)
		cols.append(Vector4.ZERO)

	_light_mat.set_shader_parameter("u_light_count", used)
	_light_mat.set_shader_parameter("u_light_pos_rad", pos_rad)
	_light_mat.set_shader_parameter("u_light_col", cols)
