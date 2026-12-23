class_name NestInteriorScene
extends Node2D

## Enterable cozy circular Popushok nest room (320x224) with multi-floor furniture
## (подУхи, очаг с чаем, корзинка с клубочками и варежками, Пухфликс, Тетрадь попуха, погребок).

const INT_DIR := "res://assets/original/interior/"
const INTERIORS_JSON := "res://data/interiors.json"
const MAX_LIGHTS := 32
const CELLAR_FRUITS := [
	"cloudberry", "strawberry", "blueberry", "raspberry",
	"lingonberry", "gooseberry", "cranberry", "currant",
]
const FURNITURE_SCALES: Dictionary = {
	"furn_plush_rug": 0.78,
	"furn_tea_table": 0.68,
	"furn_bookshelf": 0.70,
	"furn_armchair": 0.70,
	"furn_floor_lamp": 0.66,
	"furn_potted_fern": 0.66,
	"furn_cat_cushion": 0.66,
	"furn_music_box": 0.65,
}
const FURNITURE_BOOK_QUOTES: Array[String] = [
	"«Кто расчёсывает пух перед сном, тому снятся ягодные облака»",
	"«Сказка о Ларне и Оци: даже дракон любит горячий чай с пирогом»",
	"«Попуховая мудрость: самый уютный дом — тот, что украшен лапками»",
	"«Легенда Северных пиков: звёзды зажигаются от доброго смеха»",
	"«Трактат о чаепитии: две ягоды — сладость, три — пора к купели!»",
]
const FURNITURE_MUSIC_MELODIES: Array = [
	[1046.50, 1174.66, 1318.51, 1567.98, 1318.51, 1046.50],
	[1318.51, 1567.98, 1760.00, 1567.98, 1318.51, 1174.66],
	[1046.50, 1318.51, 1567.98, 2093.00, 1760.00, 1567.98],
]

var nest_id: String = "royal"
var nest_variant: String = "royal"
var initial_spawn_pos: Vector2 = Vector2(160.0, 152.0)
var initial_facing_x: float = 0.0

var player: PlayerPopushok
var _gnezdyuh_npc: NpcPopushok
var _snezhinka_npc: NpcPopushok
var _companion_npc: NpcPopushok
var _cam: Camera2D
var _zoom_level: float = 3.2
var _ysort: Node2D
var _light_mat: ShaderMaterial
var _clock: float = 0.0
var _ui_locked: bool = false
var _puhflix_idx: int = 0
var _snack_taken: bool = false
var _basket_rewarded: bool = false
var _cellar_picks: int = 0
var _cellar_supply_taken: bool = false
var _lamp_lit: bool = true
var _lamp_pos: Vector2 = Vector2.ZERO
var _lamp_particles: CPUParticles2D
var _lamp_sprite: Sprite2D
var _treasure_rewarded: bool = false
var _treasure_idx: int = 0
var _oven_treated: bool = false
var _mail_idx: int = 0
var _mail_rewarded: bool = false
var _chalk_rewarded: bool = false
var _salon_rewarded: bool = false
var _spirit_rewarded: bool = false
var _greenhouse_bed_picks: int = 0
var _school_lesson_idx: int = 0
var _snack_item: String = "cloudberry"
var _hearth_pos: Vector2 = Vector2(160.0, 95.0)
var _mirror_pos: Vector2 = Vector2.ZERO
var _tunnel_pos: Vector2 = Vector2.ZERO
var _current_floor: int = 1
var _nest_cfg: Dictionary = {}
var _all_floors: Dictionary = {}
var _nest_title: String = ""
var _room_sprite: Sprite2D
var _room_base_tint: Color = Color.WHITE
var _floor_rug_node: CanvasItem = null
var _floor_rug_base_tint: Color = Color.WHITE
var _room_bounds: StaticBody2D
var _current_room_shape: String = ""
var _doorway_stopper: CollisionShape2D
var _exit_node: NestExitInteractable
var _floor_nodes: Array[Node] = []
var _decor_nodes: Array[Node] = []
var _furniture_nodes: Array[Node] = []
var _trophy_lights: Array[Array] = []
var _furniture_lights: Array[Array] = []
var _decor_lights: Array[Array] = []
var _furn_melody_idx: int = 0
var _furn_book_idx: int = 0
var _lullaby_layer: CanvasLayer
var _lullaby_rect: ColorRect
var _lullaby_lbl: Label
var _busy: bool = false
var _in_bed: bool = false
var _bed_pos: Vector2 = Vector2.ZERO
var _bed_return_pos: Vector2 = Vector2.ZERO
var _bed_rest_accum: float = 0.0


class PropShadowOval extends Node2D:
	var rx: float = 20.0
	var ry: float = 7.0

	func _draw() -> void:
		var col := Color(0.14, 0.08, 0.04, 0.24)
		for dy in range(-int(ry), int(ry) + 1):
			var half_w := floorf(rx * sqrt(maxf(0.0, 1.0 - pow(float(dy) / maxf(1.0, ry), 2.0))))
			if half_w >= 1.0:
				draw_rect(Rect2(-half_w, float(dy), half_w * 2.0, 1.0), col)


class FloorRugDecor extends Node2D:
	var rug_style: String = "royal_carpet"
	var rx: float = 46.0
	var ry: float = 26.0
	var col_primary: Color = Color("#2B3E78")
	var col_secondary: Color = Color("#41579A")
	var col_border: Color = Color("#E5B94C")
	var col_accent: Color = Color("#FFF0A6")

	func _draw() -> void:
		var irx := int(roundf(rx))
		var iry := int(roundf(ry))
		var ol := Color("#2B1810")
		var sh := Color(0.10, 0.05, 0.02, 0.26)
		match rug_style:
			"royal_carpet":
				var w := float(irx * 2)
				var h := float(iry * 2)
				draw_rect(Rect2(-rx + 2.0, -ry + 3.0, w - 2.0, h - 1.0), sh)
				draw_rect(Rect2(-rx + 1.0, -ry, w - 2.0, h), ol)
				draw_rect(Rect2(-rx, -ry + 1.0, w, h - 2.0), ol)
				draw_rect(Rect2(-rx + 2.0, -ry + 2.0, w - 4.0, h - 4.0), col_border)
				draw_rect(Rect2(-rx + 4.0, -ry + 4.0, w - 8.0, h - 8.0), col_primary)
				draw_rect(Rect2(-rx + 8.0, -ry + 7.0, w - 16.0, h - 14.0), col_secondary)
				# Gold corner diamond accents & side fringe tassels
				for dx in [-rx + 6.0, rx - 8.0]:
					for dy in [-ry + 6.0, ry - 8.0]:
						draw_rect(Rect2(dx, dy, 2.0, 2.0), col_accent)
				for fy in range(-iry + 4, iry - 2, 4):
					draw_rect(Rect2(-rx - 2.0, float(fy), 2.0, 2.0), col_accent)
					draw_rect(Rect2(rx, float(fy), 2.0, 2.0), col_accent)
				draw_rect(Rect2(-4.0, -4.0, 8.0, 8.0), col_border)
				draw_rect(Rect2(-2.0, -2.0, 4.0, 4.0), col_accent)
			"patchwork_quilt":
				var w := float(irx * 2)
				var h := float(iry * 2)
				draw_rect(Rect2(-rx + 2.0, -ry + 2.0, w - 2.0, h), sh)
				draw_rect(Rect2(-rx + 1.0, -ry, w - 2.0, h), ol)
				draw_rect(Rect2(-rx, -ry + 1.0, w, h - 2.0), ol)
				draw_rect(Rect2(-rx + 2.0, -ry + 2.0, w - 4.0, h - 4.0), col_border)
				var cols := [col_primary, col_secondary, col_accent, col_primary.lightened(0.18)]
				var pw := floorf((w - 6.0) / 3.0)
				var ph := floorf((h - 6.0) / 2.0)
				for row in range(2):
					for col_i in range(3):
						var sx := -rx + 3.0 + float(col_i) * pw
						var sy := -ry + 3.0 + float(row) * ph
						draw_rect(Rect2(sx, sy, pw - 1.0, ph - 1.0), cols[(row * 2 + col_i) % cols.size()])
				# Stitched dashed seams
				for sx_i in range(-irx + 6, irx - 4, 4):
					draw_rect(Rect2(float(sx_i), 0.0, 2.0, 1.0), col_border)
			"gingham_mat":
				var w := float(irx * 2)
				var h := float(iry * 2)
				draw_rect(Rect2(-rx + 2.0, -ry + 2.0, w - 2.0, h), sh)
				draw_rect(Rect2(-rx, -ry, w, h), ol)
				draw_rect(Rect2(-rx + 1.0, -ry + 1.0, w - 2.0, h - 2.0), col_border)
				for gy in range(-iry + 3, iry - 3, 5):
					for gx in range(-irx + 3, irx - 3, 5):
						var chk := ((int(gx / 5) + int(gy / 5)) % 2) == 0
						var cell_col := col_primary if chk else col_secondary
						draw_rect(Rect2(float(gx), float(gy), minf(5.0, rx - 3.0 - float(gx)), minf(5.0, ry - 3.0 - float(gy))), cell_col)
				for fy in range(-iry + 3, iry - 1, 4):
					draw_rect(Rect2(-rx - 3.0, float(fy), 3.0, 2.0), col_accent)
					draw_rect(Rect2(rx, float(fy), 3.0, 2.0), col_accent)
			"post_runner":
				var w := float(irx * 2)
				var h := float(iry * 2)
				draw_rect(Rect2(-rx + 2.0, -ry + 2.0, w - 2.0, h), sh)
				draw_rect(Rect2(-rx, -ry, w, h), ol)
				draw_rect(Rect2(-rx + 2.0, -ry + 2.0, w - 4.0, h - 4.0), col_primary)
				draw_rect(Rect2(-rx + 5.0, -ry + 5.0, w - 10.0, h - 10.0), col_secondary)
				draw_rect(Rect2(-rx + 7.0, -ry + 7.0, w - 14.0, h - 14.0), col_primary.darkened(0.08))
				for dx in [-rx + 4.0, rx - 6.0]:
					for dy in [-ry + 4.0, ry - 6.0]:
						draw_rect(Rect2(dx, dy, 2.0, 2.0), col_border)
				draw_rect(Rect2(-5.0, -3.0, 10.0, 6.0), col_border)
				draw_rect(Rect2(-3.0, -1.0, 6.0, 2.0), col_accent)
			_:
				# Oval woven / braided / botanical / autumn / moss rugs
				for dy in range(-iry, iry + 1):
					var norm_y := float(dy) / maxf(1.0, ry)
					var hw := floorf(rx * sqrt(maxf(0.0, 1.0 - norm_y * norm_y)))
					if hw < 1.0:
						continue
					var fy := float(dy)
					draw_rect(Rect2(-hw + 2.0, fy + 2.0, hw * 2.0, 1.0), sh)
					draw_rect(Rect2(-hw, fy, hw * 2.0, 1.0), ol if (absi(dy) >= iry - 1) else col_border)
					if absf(fy) <= ry - 2.0 and hw > 3.0:
						draw_rect(Rect2(-hw + 2.0, fy, (hw - 2.0) * 2.0, 1.0), col_primary)
					if absf(fy) <= ry - 6.0 and hw > 9.0:
						draw_rect(Rect2(-hw + 8.0, fy, (hw - 8.0) * 2.0, 1.0), col_secondary)
				if rug_style == "moss_rug":
					for i in range(10):
						var ang := float(i) * TAU / 10.0
						var mx := roundf(cos(ang) * (rx - 4.0))
						var my := roundf(sin(ang) * (ry - 3.0))
						draw_rect(Rect2(mx - 2.0, my - 1.0, 4.0, 3.0), col_accent if i % 2 == 0 else col_secondary)
				elif rug_style == "botanical_rug" or rug_style == "autumn_rug":
					for i in range(8):
						var ang := float(i) * TAU / 8.0 + 0.35
						var px := roundf(cos(ang) * (rx * 0.68))
						var py := roundf(sin(ang) * (ry * 0.65))
						draw_rect(Rect2(px - 1.0, py - 1.0, 2.0, 2.0), col_accent)
						draw_rect(Rect2(px + 1.0, py, 2.0, 1.0), col_border)


class InteriorPropInteractable extends Node2D:
	var prompt_key: String = "PROMPT_TEA"
	var prompt_text: String = ""
	var action: String = "drink_tea"
	var diary_id: String = "nest_diary_royal"
	var target_floor: int = 1
	var spawn_pos: Vector2 = Vector2(160.0, 152.0)
	var radius: float = 22.0
	var owner_scene: NestInteriorScene

	func _ready() -> void:
		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = radius
		col.shape = shape
		area.add_child(col)
		add_child(area)

	func get_prompt() -> String:
		if not prompt_text.is_empty():
			return prompt_text
		return DataRegistry.loc(prompt_key)

	func interact(_p: Node) -> void:
		if owner_scene != null:
			owner_scene._perform_prop_action(action, diary_id, target_floor, spawn_pos, global_position + Vector2(0.0, -18.0), global_position)


class NestExitInteractable extends Node2D:
	var _area: Area2D

	func _ready() -> void:
		_area = Area2D.new()
		_area.collision_layer = 4
		_area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 18.0
		col.shape = shape
		_area.add_child(col)
		add_child(_area)

	func set_active(enabled: bool) -> void:
		visible = enabled
		if _area != null:
			_area.set_deferred("monitorable", enabled)
			_area.set_deferred("monitoring", false)

	func get_prompt() -> String:
		return DataRegistry.loc("PROMPT_EXIT_NEST")

	func interact(_p: Node) -> void:
		if visible:
			EventBus.nest_exit_requested.emit()


static func get_furniture_scale(furn_id: String) -> float:
	return float(FURNITURE_SCALES.get(furn_id, 0.68))


func get_current_floor() -> int:
	return _current_floor


func _ready() -> void:
	var all_data := _load_interiors_data()
	_nest_cfg = all_data.get(nest_id, all_data.get("royal", {}))
	_snack_item = str(_nest_cfg.get("snack_item", "cloudberry"))
	_nest_title = DataRegistry.loc(str(_nest_cfg.get("title_key", "INT_ROYAL_TITLE")))
	if _nest_cfg.has("floors") and typeof(_nest_cfg.get("floors")) == TYPE_DICTIONARY:
		_all_floors = _nest_cfg.get("floors", {})
	else:
		_all_floors = {"1": {"name_key": "FLOOR_1", "props": _nest_cfg.get("props", [])}}

	_build_room_backdrop(_nest_cfg)
	_build_room_bounds(str(_all_floors.get("1", {}).get("room_shape", _nest_cfg.get("room_shape", "round"))))
	_build_lullaby_overlay()

	_ysort = Node2D.new()
	_ysort.y_sort_enabled = true
	add_child(_ysort)

	_spawn_exit_mat()
	_spawn_player()
	_build_floor(1, initial_spawn_pos, false)
	if absf(initial_facing_x) > 0.05 and player != null and player.visual != null:
		player.visual.set_facing(initial_facing_x)

	var overlay := get_tree().root.get_node_or_null("Main/LightingLayer/LightingOverlay") as ColorRect
	if overlay != null:
		_light_mat = overlay.material as ShaderMaterial

	EventBus.ui_modal_changed.connect(_on_modal_changed)
	EventBus.zoom_delta_requested.connect(_on_zoom_delta)
	EventBus.nest_decor_changed.connect(_on_nest_decor_changed)
	EventBus.nest_furniture_changed.connect(_on_nest_furniture_changed)
	EventBus.nest_theme_changed.connect(_on_nest_theme_changed)
	EventBus.companion_changed.connect(func(_cid: String) -> void: _sync_interior_companion())
	_update_lighting()


func _on_modal_changed(b: bool) -> void:
	_ui_locked = b


func _on_zoom_delta(d: float) -> void:
	_apply_zoom(_zoom_level + d)


func _load_interiors_data() -> Dictionary:
	if not FileAccess.file_exists(INTERIORS_JSON):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(INTERIORS_JSON))
	if typeof(parsed) == TYPE_DICTIONARY:
		var dict := parsed as Dictionary
		if dict.has("interiors") and typeof(dict.get("interiors")) == TYPE_DICTIONARY:
			return dict.get("interiors", {})
		return dict
	return {}


func _build_room_backdrop(cfg: Dictionary) -> void:
	# Wide warm dark void behind the round nest wall silhouette
	var void_rect := Polygon2D.new()
	void_rect.z_index = -30
	void_rect.color = Color(0.07, 0.04, 0.03, 1.0)
	void_rect.polygon = PackedVector2Array([
		Vector2(-640, -480),
		Vector2(960, -480),
		Vector2(960, 720),
		Vector2(-640, 720),
	])
	add_child(void_rect)

	var room := Sprite2D.new()
	room.name = "NestRoomBase"
	room.texture = load("%snest_interior_base.png" % INT_DIR)
	room.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	room.centered = false
	room.z_index = -15
	var tint_hex := str(cfg.get("room_tint", "#FFFFFF"))
	_room_base_tint = Color.from_string(tint_hex, Color.WHITE)
	room.modulate = _room_base_tint
	_room_sprite = room
	add_child(room)


func _build_lullaby_overlay() -> void:
	_lullaby_layer = CanvasLayer.new()
	_lullaby_layer.layer = 35
	_lullaby_layer.name = "NestTransitionOverlay"
	add_child(_lullaby_layer)

	_lullaby_rect = ColorRect.new()
	_lullaby_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_lullaby_rect.color = Color(0.05, 0.04, 0.11, 0.0)
	_lullaby_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lullaby_layer.add_child(_lullaby_rect)

	_lullaby_lbl = PopuhovoTheme.make_label("", 24, Color("#F8EFE0"), HORIZONTAL_ALIGNMENT_CENTER, true)
	_lullaby_lbl.set_anchors_preset(Control.PRESET_CENTER)
	_lullaby_lbl.offset_left = -360
	_lullaby_lbl.offset_right = 360
	_lullaby_lbl.offset_top = -60
	_lullaby_lbl.offset_bottom = 60
	_lullaby_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_lullaby_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lullaby_lbl.modulate.a = 0.0
	_lullaby_layer.add_child(_lullaby_lbl)


func _build_room_bounds(room_shape: String = "round") -> void:
	if _room_bounds == null or not is_instance_valid(_room_bounds):
		_room_bounds = StaticBody2D.new()
		_room_bounds.name = "RoomBounds"
		_room_bounds.collision_layer = 1
		_room_bounds.collision_mask = 0
		add_child(_room_bounds)
	else:
		for c in _room_bounds.get_children():
			_room_bounds.remove_child(c)
			c.queue_free()

	_current_room_shape = room_shape
	var rects: Array[Rect2] = []
	if room_shape == "rect":
		# Crisp rectangular perimeter walls matching cottage/salon/bakery/burrow bases
		rects = [
			Rect2(34, 48, 252, 34),    # Back wall
			Rect2(34, 78, 16, 98),     # Left wall
			Rect2(270, 78, 16, 98),    # Right wall
			Rect2(50, 166, 92, 22),    # Front-left wall up to doorway edge
			Rect2(178, 166, 92, 22),   # Front-right wall up to doorway edge
			Rect2(138, 188, 44, 16),   # Outer doorway step stopper
		]
	elif room_shape == "octagon":
		# Octagonal conservatory walls with 4 chamfered diagonal corner bolsters
		rects = [
			Rect2(34, 48, 252, 34),    # Back wall
			Rect2(34, 78, 16, 98),     # Left wall
			Rect2(270, 78, 16, 98),    # Right wall
			Rect2(46, 76, 18, 14),     # Top-left chamfer bolster
			Rect2(256, 76, 18, 14),    # Top-right chamfer bolster
			Rect2(46, 152, 20, 14),    # Bottom-left chamfer bolster
			Rect2(254, 152, 20, 14),   # Bottom-right chamfer bolster
			Rect2(50, 166, 92, 22),    # Front-left wall up to doorway edge
			Rect2(178, 166, 92, 22),   # Front-right wall up to doorway edge
			Rect2(138, 188, 44, 16),   # Outer doorway step stopper
		]
	else:
		# Tight inner perimeter walls + curved corner bolsters matching the 320x224 rounded room,
		# leaving a clear center doorway path [144..176, 160..192]
		rects = [
			Rect2(36, 48, 248, 34),    # Back straw wall
			Rect2(36, 78, 16, 94),     # Left wall
			Rect2(268, 78, 16, 94),    # Right wall
			Rect2(44, 74, 24, 18),     # Top-left curved curve bolster
			Rect2(252, 74, 24, 18),    # Top-right curved bolster
			Rect2(44, 154, 30, 18),    # Bottom-left curve bolster
			Rect2(246, 154, 30, 18),   # Bottom-right curve bolster
			Rect2(52, 166, 90, 22),    # Front-left wall up to doorway edge
			Rect2(178, 166, 90, 22),   # Front-right wall up to doorway edge
			Rect2(138, 188, 44, 16),   # Outer doorway step stopper
		]
	for rect: Rect2 in rects:
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = rect.size
		col.shape = shape
		col.position = rect.position + rect.size * 0.5
		_room_bounds.add_child(col)

	_doorway_stopper = CollisionShape2D.new()
	var door_shape := RectangleShape2D.new()
	door_shape.size = Vector2(36.0, 22.0)
	_doorway_stopper.shape = door_shape
	_doorway_stopper.position = Vector2(160.0, 177.0)
	_doorway_stopper.set_deferred("disabled", _current_floor == 1)
	_room_bounds.add_child(_doorway_stopper)


func _rebuild_decor_lights() -> void:
	_decor_lights.clear()
	for tl: Array in _trophy_lights:
		_decor_lights.append(tl)
	for fl: Array in _furniture_lights:
		_decor_lights.append(fl)


func _clear_decor_nodes() -> void:
	for dn in _decor_nodes:
		if is_instance_valid(dn):
			if dn.get_parent() != null:
				dn.get_parent().remove_child(dn)
			dn.queue_free()
	_decor_nodes.clear()
	_trophy_lights.clear()
	_rebuild_decor_lights()


func _clear_furniture_nodes() -> void:
	for fn in _furniture_nodes:
		if is_instance_valid(fn):
			if fn.get_parent() != null:
				fn.get_parent().remove_child(fn)
			fn.queue_free()
	_furniture_nodes.clear()
	_furniture_lights.clear()
	_rebuild_decor_lights()


func _clear_floor_nodes() -> void:
	_clear_decor_nodes()
	_clear_furniture_nodes()
	for n in _floor_nodes:
		if is_instance_valid(n):
			if n.get_parent() != null:
				n.get_parent().remove_child(n)
			n.queue_free()
	_floor_nodes.clear()
	_floor_rug_node = null
	_floor_rug_base_tint = Color.WHITE
	_gnezdyuh_npc = null
	_snezhinka_npc = null
	_companion_npc = null
	_hearth_pos = Vector2(160.0, 95.0)
	_mirror_pos = Vector2.ZERO
	_tunnel_pos = Vector2.ZERO
	_lamp_pos = Vector2.ZERO
	_lamp_particles = null
	_lamp_sprite = null
	_bed_pos = Vector2.ZERO
	_in_bed = false
	_bed_rest_accum = 0.0
	if player != null:
		player.set_bed_mode(false)
		if player.visual != null:
			player.visual.set_sleeping(false)
	EventBus.interact_prompt_changed.emit("")


func _build_floor(floor_idx: int, spawn_pos: Vector2, show_floor_only: bool = true) -> void:
	_clear_floor_nodes()
	_current_floor = floor_idx
	var fkey := str(floor_idx)
	if not _all_floors.has(fkey):
		fkey = "1"
		_current_floor = 1
	var fcfg: Dictionary = _all_floors.get(fkey, {})

	if _room_sprite != null:
		var room_file := str(fcfg.get("room_sprite", "nest_interior_base.png"))
		var room_tex: Texture2D = load("%s%s" % [INT_DIR, room_file])
		if room_tex != null:
			_room_sprite.texture = room_tex
		var base_tint := str(_nest_cfg.get("room_tint", "#FFFFFF"))
		var tint_hex := str(fcfg.get("room_tint", base_tint))
		_room_base_tint = Color.from_string(tint_hex, Color.WHITE)
		_room_sprite.modulate = _room_base_tint

	var room_shape := str(fcfg.get("room_shape", _nest_cfg.get("room_shape", "round")))
	if room_shape != _current_room_shape:
		_build_room_bounds(room_shape)

	if _doorway_stopper != null:
		_doorway_stopper.set_deferred("disabled", _current_floor == 1)

	if _exit_node != null:
		_exit_node.set_active(_current_floor == 1)

	_spawn_props(fcfg)
	_apply_nest_theme()
	_spawn_royal_decor(_current_floor)
	_spawn_royal_furniture(_current_floor)
	_spawn_interior_npcs()
	if player != null:
		player.position = spawn_pos
	_sync_interior_companion()

	var fname := DataRegistry.loc(str(fcfg.get("name_key", "FLOOR_1")))
	var msg := "%s — %s" % [_nest_title, fname] if not show_floor_only else "%s: %s" % [_nest_title, fname]
	EventBus.toast_message.emit(msg)


func _spawn_interior_npcs() -> void:
	if nest_id != "kindergarten" or _current_floor != 1:
		return
	var g := NpcPopushok.new()
	g.name = "Npc_gnezdyuh"
	g.species_id = "gnezdyuh"
	g.dialogue_id = "gnezdyuh_kindergarten_greet"
	g.position = Vector2(142.0, 138.0)
	_ysort.add_child(g)
	_floor_nodes.append(g)
	_gnezdyuh_npc = g
	if g.visual != null:
		g.visual.set_facing(1.0)

	if FluffSystem.is_snezhinka_with_gnezdyuh():
		var sn := NpcPopushok.new()
		sn.name = "Npc_snezhinka_nursery"
		sn.species_id = "snezhik"
		sn.dialogue_id = "trepuh_clean"
		sn.is_washed = true
		sn.position = Vector2(120.0, 142.0)
		_ysort.add_child(sn)
		_floor_nodes.append(sn)
		_snezhinka_npc = sn
		if sn.visual != null:
			sn.visual.set_facing(1.0)
	elif FluffSystem.story_stage == 3:
		var sn := NpcPopushok.new()
		sn.name = "Npc_snezhinka_nursery"
		sn.species_id = "snezhik"
		sn.dialogue_id = "trepuh_clean"
		sn.is_washed = true
		sn.position = Vector2(176.0, 152.0)
		_ysort.add_child(sn)
		_floor_nodes.append(sn)
		_snezhinka_npc = sn
		if sn.visual != null:
			sn.visual.set_facing(-1.0)
		call_deferred("_play_snezhinka_arrival_cutscene")


func _sync_interior_companion() -> void:
	if _companion_npc != null and is_instance_valid(_companion_npc):
		_floor_nodes.erase(_companion_npc)
		_companion_npc.queue_free()
		_companion_npc = null
	var cid := FluffSystem.active_companion_id
	if cid.is_empty() or _ysort == null:
		return
	if nest_id == "kindergarten" and _current_floor == 1:
		if cid == "gnezdyuh" and _gnezdyuh_npc != null:
			return
		if cid == "snezhik" and _snezhinka_npc != null:
			return
	var comp := NpcPopushok.new()
	comp.name = "Companion_%s" % cid
	comp.species_id = cid
	comp.dialogue_id = "gnezdyuh_sandbox_greet"
	comp.is_washed = true
	comp.is_following_player = true
	var ppos := player.position if player != null else Vector2(160.0, 148.0)
	comp.position = Vector2(clampf(ppos.x - 18.0, 62.0, 258.0), clampf(ppos.y + 2.0, 88.0, 160.0))
	_ysort.add_child(comp)
	_floor_nodes.append(comp)
	_companion_npc = comp


func _play_snezhinka_arrival_cutscene() -> void:
	if _gnezdyuh_npc == null or _snezhinka_npc == null or FluffSystem.story_stage != 3:
		return
	await get_tree().create_timer(0.32).timeout
	if not is_instance_valid(self) or not is_instance_valid(_snezhinka_npc) or not is_instance_valid(_gnezdyuh_npc):
		return
	var start_spot := _snezhinka_npc.position
	var safe_spot := Vector2(120.0, 142.0)
	var tw := create_tween()
	tw.tween_method(func(p: float) -> void:
		if not is_instance_valid(_snezhinka_npc):
			return
		var arc_y := -sin(p * PI) * 8.0
		_snezhinka_npc.position = start_spot.lerp(safe_spot, p) + Vector2(0.0, arc_y)
	, 0.0, 1.0, 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished
	if not is_instance_valid(self) or not is_instance_valid(_snezhinka_npc) or not is_instance_valid(_gnezdyuh_npc):
		return
	_snezhinka_npc.settle_at_home(safe_spot)
	if _snezhinka_npc.visual != null:
		_snezhinka_npc.visual.set_facing(1.0)
		_snezhinka_npc.visual.play_action("play", 1.1)
	FluffSystem.complete_snezhinka_escort()
	AudioSystem.play_celebrate_chord()
	_spawn_burst(Vector2(134.0, 126.0), Color(0.72, 0.94, 1.0, 0.96))
	if _gnezdyuh_npc.visual != null:
		_gnezdyuh_npc.visual.play_action("greet", 1.1)
	if player != null and player.has_method("play_interaction_emote"):
		player.play_interaction_emote("greet", 0.95, _gnezdyuh_npc.global_position)
	EventBus.dialogue_requested.emit("snezhinka_arrived_gnezdyuh", _gnezdyuh_npc)


func _spawn_props(cfg: Dictionary) -> void:
	if cfg.has("rug_sprite"):
		var rug_path := "%s%s" % [INT_DIR, str(cfg.get("rug_sprite", ""))]
		var rtex: Texture2D = load(rug_path) if ResourceLoader.exists(rug_path) else null
		if rtex != null:
			var rug_sp := Sprite2D.new()
			rug_sp.texture = rtex
			rug_sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			rug_sp.position = Vector2(float(cfg.get("rug_x", 160.0)), float(cfg.get("rug_y", 124.0)))
			rug_sp.flip_h = bool(cfg.get("rug_flip_h", false))
			if cfg.has("rug_tint"):
				rug_sp.modulate = Color.from_string(str(cfg.get("rug_tint")), Color.WHITE)
			rug_sp.z_index = -13
			add_child(rug_sp)
			_floor_nodes.append(rug_sp)
			_floor_rug_node = rug_sp
			_floor_rug_base_tint = rug_sp.modulate
	elif cfg.has("rug") and typeof(cfg.get("rug")) == TYPE_DICTIONARY:
		var rcfg: Dictionary = cfg.get("rug", {})
		var rug := FloorRugDecor.new()
		rug.position = Vector2(float(rcfg.get("x", 160.0)), float(rcfg.get("y", 122.0)))
		rug.rx = float(rcfg.get("rx", 46.0))
		rug.ry = float(rcfg.get("ry", 26.0))
		rug.rug_style = str(rcfg.get("style", "royal_carpet"))
		rug.col_primary = Color.from_string(str(rcfg.get("primary", "#2B3E78")), Color("#2B3E78"))
		rug.col_secondary = Color.from_string(str(rcfg.get("secondary", "#41579A")), Color("#41579A"))
		rug.col_border = Color.from_string(str(rcfg.get("border", "#E5B94C")), Color("#E5B94C"))
		rug.col_accent = Color.from_string(str(rcfg.get("accent", "#FFF0A6")), Color("#FFF0A6"))
		rug.z_index = -13
		add_child(rug)
		_floor_nodes.append(rug)
		_floor_rug_node = rug
		_floor_rug_base_tint = rug.modulate

	for p_v in cfg.get("props", []):
		var p: Dictionary = p_v
		var sprite_name := str(p.get("sprite", "prop_hearth_kettle.png"))
		var sprite_path: String = sprite_name if sprite_name.begins_with("res://") else "%s%s" % [INT_DIR, sprite_name]
		var tex: Texture2D = load(sprite_path) as Texture2D if ResourceLoader.exists(sprite_path) else null
		if tex == null:
			continue

		var pos := Vector2(float(p["x"]), float(p["y"]))
		var decor_only := bool(p.get("decor_only", false))
		var sc := float(p.get("scale", 1.0))
		if decor_only:
			var dec := Sprite2D.new()
			if sprite_name == "prop_wall_wreath.png":
				dec.name = "PropWallWreath"
			dec.texture = tex
			dec.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			dec.flip_h = bool(p.get("flip_h", false))
			dec.scale = Vector2(sc, sc)
			if p.has("tint"):
				dec.modulate = Color.from_string(str(p.get("tint")), Color.WHITE)
			dec.position = pos + Vector2(0.0, -float(tex.get_height()) * sc * 0.48)
			dec.z_index = int(p.get("z_offset", -12))
			add_child(dec)
			_floor_nodes.append(dec)
			continue

		var act := str(p.get("action_override", p.get("action", "drink_tea")))
		if act == "drink_tea" or act == "bake_bakery_oven" or act == "admire_pumpkin_harvest" or act == "sip_pumpkin_tea" or act == "spirit_blessing":
			_hearth_pos = pos
		elif act == "watch_puhflix":
			_mirror_pos = pos
		elif act == "toggle_lamp":
			_lamp_pos = pos
		elif act == "enter_underground_dungeon":
			_tunnel_pos = pos
		elif act == "rest_bed" and _bed_pos == Vector2.ZERO:
			_bed_pos = pos

		var no_collision := bool(p.get("no_collision", false))
		var is_flat_floor_prop := sprite_name in ["prop_paw_slippers_rack.png", "prop_stairs_down.png", "prop_nursery_toys.png"]
		if not is_flat_floor_prop:
			var shadow := PropShadowOval.new()
			shadow.position = pos + Vector2(0.0, -2.0)
			shadow.rx = float(tex.get_width()) * sc * 0.44
			shadow.ry = 6.0
			shadow.z_index = -10
			add_child(shadow)
			_floor_nodes.append(shadow)

		var body: Node2D
		if no_collision:
			body = Node2D.new()
			body.position = pos
			if p.has("z_offset"):
				body.z_index = int(p.get("z_offset", -8))
		else:
			var sb := StaticBody2D.new()
			sb.position = pos
			sb.collision_layer = 1
			sb.collision_mask = 0
			var col := CollisionShape2D.new()
			var shape := RectangleShape2D.new()
			shape.size = Vector2(float(p.get("col_w", 30)), float(p.get("col_h", 14)))
			col.shape = shape
			col.position = Vector2(0.0, -shape.size.y * 0.5)
			sb.add_child(col)
			body = sb
			if sprite_name == "prop_stairs_down.png":
				body.z_index = -11
			elif p.has("z_offset"):
				body.z_index = int(p.get("z_offset", 0))

		var spr := Sprite2D.new()
		spr.texture = tex
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.flip_h = bool(p.get("flip_h", false))
		spr.scale = Vector2(sc, sc)
		spr.position = Vector2(0.0, -float(tex.get_height()) * sc * 0.48)
		if act == "toggle_lamp":
			_lamp_sprite = spr
			spr.modulate = Color(1.0, 0.96, 0.84) if _lamp_lit else Color(0.68, 0.72, 0.86)
		elif p.has("tint"):
			spr.modulate = Color.from_string(str(p.get("tint")), Color.WHITE)
		body.add_child(spr)

		var inter := InteriorPropInteractable.new()
		inter.prompt_key = str(p.get("prompt_key", "PROMPT_TEA"))
		inter.action = act
		inter.diary_id = str(p.get("diary_id", "nest_diary_%s" % nest_id))
		inter.target_floor = int(p.get("target_floor", 1))
		inter.spawn_pos = Vector2(float(p.get("spawn_x", 160)), float(p.get("spawn_y", 152)))
		inter.owner_scene = self
		inter.position = Vector2(0.0, 4.0)
		body.add_child(inter)

		# Cozy subtle steam / sparkle particles on hearth & magic mirror
		if act == "drink_tea":
			var steam := CPUParticles2D.new()
			steam.position = Vector2(-6.0, -34.0)
			steam.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			steam.emission_rect_extents = Vector2(5.0, 2.0)
			steam.amount = 6
			steam.lifetime = 1.4
			steam.gravity = Vector2(0.0, -10.0)
			steam.initial_velocity_min = 1.0
			steam.initial_velocity_max = 3.0
			steam.scale_amount_min = 1.0
			steam.scale_amount_max = 1.6
			steam.color = Color(1.0, 0.96, 0.88, 0.65)
			body.add_child(steam)
		elif act == "watch_puhflix":
			var glow := CPUParticles2D.new()
			glow.position = Vector2(0.0, -24.0)
			glow.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
			glow.emission_sphere_radius = 9.0
			glow.amount = 5
			glow.lifetime = 1.5
			glow.gravity = Vector2(0.0, -3.0)
			glow.scale_amount_min = 0.8
			glow.scale_amount_max = 1.4
			glow.color = Color(0.68, 0.86, 1.0, 0.80)
			body.add_child(glow)
		elif act == "bake_bakery_oven":
			var sparks := CPUParticles2D.new()
			sparks.position = Vector2(0.0, -18.0)
			sparks.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			sparks.emission_rect_extents = Vector2(5.0, 2.0)
			sparks.amount = 6
			sparks.lifetime = 1.2
			sparks.gravity = Vector2(0.0, -12.0)
			sparks.initial_velocity_min = 1.0
			sparks.initial_velocity_max = 4.0
			sparks.scale_amount_min = 0.9
			sparks.scale_amount_max = 1.5
			sparks.color = Color(1.0, 0.78, 0.34, 0.85)
			body.add_child(sparks)
		elif act == "brew_herbal_balm":
			var herbs := CPUParticles2D.new()
			herbs.position = Vector2(-4.0, -26.0)
			herbs.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
			herbs.emission_sphere_radius = 6.0
			herbs.amount = 5
			herbs.lifetime = 1.5
			herbs.gravity = Vector2(0.0, -6.0)
			herbs.scale_amount_min = 0.8
			herbs.scale_amount_max = 1.4
			herbs.color = Color(0.54, 0.96, 0.72, 0.82)
			body.add_child(herbs)
		elif act == "toggle_lamp":
			_lamp_particles = CPUParticles2D.new()
			_lamp_particles.position = Vector2(0.0, -20.0)
			_lamp_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
			_lamp_particles.emission_sphere_radius = 6.0
			_lamp_particles.amount = 6
			_lamp_particles.lifetime = 1.4
			_lamp_particles.gravity = Vector2(0.0, -6.0)
			_lamp_particles.scale_amount_min = 0.8
			_lamp_particles.scale_amount_max = 1.5
			_lamp_particles.color = Color(1.0, 0.86, 0.42, 0.85)
			_lamp_particles.emitting = _lamp_lit
			body.add_child(_lamp_particles)
		elif act == "sip_pumpkin_tea":
			var ptea := CPUParticles2D.new()
			ptea.position = Vector2(0.0, -26.0)
			ptea.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			ptea.emission_rect_extents = Vector2(5.0, 2.0)
			ptea.amount = 5
			ptea.lifetime = 1.4
			ptea.gravity = Vector2(0.0, -9.0)
			ptea.initial_velocity_min = 1.0
			ptea.initial_velocity_max = 3.0
			ptea.scale_amount_min = 0.9
			ptea.scale_amount_max = 1.5
			ptea.color = Color(1.0, 0.90, 0.66, 0.72)
			body.add_child(ptea)
		elif act == "sit_royal_throne":
			var rglint := CPUParticles2D.new()
			rglint.position = Vector2(0.0, -24.0)
			rglint.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
			rglint.emission_sphere_radius = 9.0
			rglint.amount = 4
			rglint.lifetime = 1.6
			rglint.gravity = Vector2(0.0, -4.0)
			rglint.scale_amount_min = 0.8
			rglint.scale_amount_max = 1.3
			rglint.color = Color(1.0, 0.88, 0.44, 0.75)
			body.add_child(rglint)
		elif act == "inspect_herb_rack":
			var wsp := CPUParticles2D.new()
			wsp.position = Vector2(0.0, -24.0)
			wsp.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			wsp.emission_rect_extents = Vector2(10.0, 5.0)
			wsp.amount = 5
			wsp.lifetime = 1.6
			wsp.gravity = Vector2(1.0, -5.0)
			wsp.scale_amount_min = 0.8
			wsp.scale_amount_max = 1.4
			wsp.color = Color(0.76, 0.68, 0.98, 0.72)
			body.add_child(wsp)
		elif act == "study_root_desk":
			var ffly := CPUParticles2D.new()
			ffly.position = Vector2(4.0, -22.0)
			ffly.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
			ffly.emission_sphere_radius = 8.0
			ffly.amount = 5
			ffly.lifetime = 1.5
			ffly.gravity = Vector2(0.0, -5.0)
			ffly.scale_amount_min = 0.9
			ffly.scale_amount_max = 1.5
			ffly.color = Color(0.88, 0.98, 0.48, 0.82)
			body.add_child(ffly)
		elif act == "salon_groom":
			var sglint := CPUParticles2D.new()
			sglint.position = Vector2(0.0, -24.0)
			sglint.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
			sglint.emission_sphere_radius = 8.0
			sglint.amount = 4
			sglint.lifetime = 1.5
			sglint.gravity = Vector2(0.0, -4.0)
			sglint.scale_amount_min = 0.8
			sglint.scale_amount_max = 1.3
			sglint.color = Color(1.0, 0.78, 0.88, 0.78)
			body.add_child(sglint)
		elif act == "spirit_blessing":
			var swisp := CPUParticles2D.new()
			swisp.position = Vector2(0.0, -26.0)
			swisp.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
			swisp.emission_sphere_radius = 8.0
			swisp.amount = 6
			swisp.lifetime = 1.4
			swisp.gravity = Vector2(0.0, -8.0)
			swisp.scale_amount_min = 0.9
			swisp.scale_amount_max = 1.5
			swisp.color = Color(0.62, 0.96, 0.92, 0.86)
			body.add_child(swisp)
		elif act == "greenhouse_bed_harvest":
			var dew := CPUParticles2D.new()
			dew.position = Vector2(0.0, -20.0)
			dew.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			dew.emission_rect_extents = Vector2(14.0, 4.0)
			dew.amount = 5
			dew.lifetime = 1.5
			dew.gravity = Vector2(0.0, -5.0)
			dew.scale_amount_min = 0.8
			dew.scale_amount_max = 1.4
			dew.color = Color(0.86, 1.0, 0.62, 0.78)
			body.add_child(dew)
		elif act == "enter_underground_dungeon":
			var tunnel_spores := CPUParticles2D.new()
			tunnel_spores.position = Vector2(0.0, -18.0)
			tunnel_spores.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			tunnel_spores.emission_rect_extents = Vector2(12.0, 6.0)
			tunnel_spores.amount = 8
			tunnel_spores.lifetime = 1.9
			tunnel_spores.gravity = Vector2(0.0, -5.5)
			tunnel_spores.initial_velocity_min = 1.0
			tunnel_spores.initial_velocity_max = 3.2
			tunnel_spores.scale_amount_min = 0.85
			tunnel_spores.scale_amount_max = 1.5
			var spore_grad := Gradient.new()
			spore_grad.colors = PackedColorArray([
				Color(0.50, 0.96, 0.82, 0.0),
				Color(0.56, 0.98, 0.84, 0.88),
				Color(0.98, 0.90, 0.48, 0.82),
				Color(0.98, 0.90, 0.48, 0.0),
			])
			spore_grad.offsets = PackedFloat32Array([0.0, 0.25, 0.75, 1.0])
			tunnel_spores.color_ramp = spore_grad
			body.add_child(tunnel_spores)

		_ysort.add_child(body)
		_floor_nodes.append(body)


func _spawn_royal_decor(floor_idx: int) -> void:
	_clear_decor_nodes()
	if nest_id != "royal":
		return
	for n in _floor_nodes:
		if is_instance_valid(n) and n.name == "PropWallWreath":
			n.visible = not FluffSystem.is_nest_decor_placed("decor_wild_wreath")
	for d: Dictionary in DataRegistry.nest_decor:
		var did := str(d.get("id", ""))
		if not FluffSystem.is_nest_decor_placed(did):
			continue
		var def_floor := int(d.get("floor", 1))
		var def_pos := Vector2(float(d.get("x", 160)), float(d.get("y", 110)))
		var placed_info := FluffSystem.get_nest_decor_pos(did, def_floor, def_pos)
		if int(placed_info.get("floor", def_floor)) != floor_idx:
			continue
		var tex: Texture2D = load("%s%s" % [INT_DIR, str(d.get("sprite", ""))])
		if tex == null:
			continue
		var pos: Vector2 = placed_info.get("pos", def_pos) as Vector2
		var is_wall := bool(d.get("wall", false)) and pos.y <= 82.0

		if not is_wall:
			var shadow := PropShadowOval.new()
			shadow.position = pos + Vector2(0.0, -2.0)
			shadow.rx = float(tex.get_width()) * 0.42
			shadow.ry = 4.5
			shadow.z_index = -10
			add_child(shadow)
			_decor_nodes.append(shadow)

		var holder := Node2D.new()
		holder.position = pos
		if is_wall:
			holder.z_index = -11
			add_child(holder)
		else:
			_ysort.add_child(holder)
		_decor_nodes.append(holder)

		var spr := Sprite2D.new()
		spr.texture = tex
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -float(tex.get_height()) * 0.48)
		holder.add_child(spr)

		var pcol := Color.from_string(str(d.get("particle_color", "#ffe896")), Color(1.0, 0.92, 0.62, 1.0))
		pcol.a = 0.72
		var fx := CPUParticles2D.new()
		fx.position = Vector2(0.0, -float(tex.get_height()) * 0.52)
		fx.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		fx.emission_sphere_radius = 6.0
		fx.amount = 3
		fx.lifetime = 1.65
		fx.gravity = Vector2(0.0, -6.0)
		fx.initial_velocity_min = 0.8
		fx.initial_velocity_max = 2.4
		fx.scale_amount_min = 0.8
		fx.scale_amount_max = 1.3
		fx.color = pcol
		holder.add_child(fx)

		var inter := InteriorPropInteractable.new()
		inter.prompt_key = "PROMPT_ADMIRE_DECOR"
		inter.action = "admire_decor"
		inter.diary_id = did
		inter.owner_scene = self
		inter.position = Vector2(0.0, 16.0 if is_wall else 3.0)
		holder.add_child(inter)

		if d.has("light_color") and typeof(d.get("light_color")) == TYPE_ARRAY:
			var lc: Array = d.get("light_color", [])
			if lc.size() >= 4:
				_trophy_lights.append([
					pos + Vector2(0.0, -10.0),
					float(d.get("light_radius", 54.0)),
					0.88,
					Vector4(float(lc[0]), float(lc[1]), float(lc[2]), float(lc[3])),
				])
	_rebuild_decor_lights()


func _apply_nest_theme() -> void:
	if nest_id != "royal":
		return
	var tdef: Dictionary = FluffSystem.get_nest_theme_def()
	var wall_v: Variant = tdef.get("wall_tint", Color.WHITE)
	var wall_tint: Color = wall_v if wall_v is Color else Color.WHITE
	var rug_v: Variant = tdef.get("rug_tint", Color.WHITE)
	var rug_tint: Color = rug_v if rug_v is Color else Color.WHITE
	if _room_sprite != null and is_instance_valid(_room_sprite):
		_room_sprite.modulate = _room_base_tint * wall_tint
	if _floor_rug_node != null and is_instance_valid(_floor_rug_node):
		_floor_rug_node.modulate = _floor_rug_base_tint * rug_tint


func _spawn_royal_furniture(floor_idx: int) -> void:
	_clear_furniture_nodes()
	if nest_id != "royal":
		return
	for entry: Dictionary in FluffSystem.nest_furniture_placements:
		if int(entry.get("floor", 1)) != floor_idx:
			continue
		var fid: String = str(entry.get("id", ""))
		var fdef: Dictionary = FluffSystem.get_nest_furniture_def(fid)
		if fdef.is_empty():
			continue
		var spath: String = str(fdef.get("sprite", ""))
		if spath.is_empty() or not ResourceLoader.exists(spath):
			continue
		var tex: Texture2D = load(spath) as Texture2D
		if tex == null:
			continue
		var pos := Vector2(float(entry.get("x", 160.0)), float(entry.get("y", 112.0)))
		var is_rug: bool = bool(fdef.get("is_rug", false))
		var is_light: bool = bool(fdef.get("light", false))
		var ikind: String = str(fdef.get("interact_kind", ""))
		var sc: float = get_furniture_scale(fid)

		if is_rug:
			var rug_holder := Node2D.new()
			rug_holder.position = pos
			rug_holder.z_index = -12
			add_child(rug_holder)
			_furniture_nodes.append(rug_holder)

			var rug_spr := Sprite2D.new()
			rug_spr.texture = tex
			rug_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			rug_spr.scale = Vector2(sc, sc)
			rug_spr.position = Vector2.ZERO
			rug_holder.add_child(rug_spr)
			continue

		var shadow := PropShadowOval.new()
		shadow.position = pos + Vector2(0.0, -2.0)
		shadow.rx = maxf(7.0, float(tex.get_width()) * sc * 0.42)
		shadow.ry = maxf(3.5, minf(6.0, float(tex.get_width()) * sc * 0.16))
		shadow.z_index = -10
		add_child(shadow)
		_furniture_nodes.append(shadow)

		var holder := Node2D.new()
		holder.position = pos
		_ysort.add_child(holder)
		_furniture_nodes.append(holder)

		var spr := Sprite2D.new()
		spr.texture = tex
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.scale = Vector2(sc, sc)
		spr.position = Vector2(0.0, -float(tex.get_height()) * sc * 0.48)
		holder.add_child(spr)

		if is_light:
			var light_y: float = -float(tex.get_height()) * sc * 0.72
			var light_rad: float = 68.0 if fid == "furn_floor_lamp" else 54.0
			var light_pow: float = 0.92 if fid == "furn_floor_lamp" else 0.82
			var light_col := Vector4(1.0, 0.84, 0.42, 1.0) if fid == "furn_floor_lamp" else Vector4(1.0, 0.88, 0.54, 1.0)
			_furniture_lights.append([
				pos + Vector2(0.0, light_y),
				light_rad,
				light_pow,
				light_col,
			])
			var glow := CPUParticles2D.new()
			glow.position = Vector2(0.0, light_y)
			glow.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
			glow.emission_sphere_radius = 6.0 if fid == "furn_floor_lamp" else 5.0
			glow.amount = 4 if fid == "furn_floor_lamp" else 3
			glow.lifetime = 1.55
			glow.gravity = Vector2(0.0, -5.0)
			glow.initial_velocity_min = 0.8
			glow.initial_velocity_max = 2.2
			glow.scale_amount_min = 0.8
			glow.scale_amount_max = 1.4
			glow.color = Color(1.0, 0.90, 0.50, 0.78)
			holder.add_child(glow)
		elif fid == "furn_tea_table":
			var steam := CPUParticles2D.new()
			steam.position = Vector2(0.0, -float(tex.get_height()) * sc * 0.84)
			steam.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			steam.emission_rect_extents = Vector2(4.0, 1.5)
			steam.amount = 3
			steam.lifetime = 1.35
			steam.gravity = Vector2(0.0, -7.0)
			steam.initial_velocity_min = 0.6
			steam.initial_velocity_max = 2.0
			steam.scale_amount_min = 0.8
			steam.scale_amount_max = 1.3
			steam.color = Color(1.0, 0.97, 0.90, 0.62)
			holder.add_child(steam)

		var inter_action := ""
		var inter_prompt := ""
		match ikind:
			"music_box":
				inter_action = "furn_music_box"
				inter_prompt = "[E] Завести музыкальную шкатулку"
			"tea_table":
				inter_action = "furn_tea_table"
				inter_prompt = "[E] Выпить чаю за столиком"
			"armchair":
				inter_action = "furn_armchair"
				inter_prompt = "[E] Устроиться в мягком креслице"
			"cushion":
				inter_action = "furn_cat_cushion"
				inter_prompt = "[E] Прилечь на королевскую подушку"
			"bookshelf":
				inter_action = "furn_bookshelf"
				inter_prompt = "[E] Полистать сказки на стеллаже"
			"lamp":
				inter_action = "furn_lamp"
				inter_prompt = "[E] Погреться у грибного торшера"
			"fern":
				inter_action = "furn_fern"
				inter_prompt = "[E] Вдохнуть свежесть папоротника"

		if not inter_action.is_empty():
			var inter := InteriorPropInteractable.new()
			inter.prompt_text = inter_prompt
			inter.action = inter_action
			inter.diary_id = fid
			inter.radius = 16.0
			inter.owner_scene = self
			inter.position = Vector2(0.0, 3.0)
			holder.add_child(inter)

	_rebuild_decor_lights()


func _on_nest_furniture_changed() -> void:
	if nest_id != "royal":
		return
	_spawn_royal_furniture(_current_floor)
	_update_lighting()


func _on_nest_theme_changed(_theme_id: String) -> void:
	if nest_id != "royal":
		return
	_apply_nest_theme()
	_update_lighting()


func _on_nest_decor_changed(decor_id: String, placed: bool) -> void:
	if nest_id != "royal":
		return
	_spawn_royal_decor(_current_floor)
	_update_lighting()
	if placed:
		var d := DataRegistry.get_nest_decor(decor_id)
		var def_floor := int(d.get("floor", 1))
		var def_pos := Vector2(float(d.get("x", 160)), float(d.get("y", 110)))
		var placed_info := FluffSystem.get_nest_decor_pos(decor_id, def_floor, def_pos)
		if int(placed_info.get("floor", def_floor)) == _current_floor:
			var bpos: Vector2 = (placed_info.get("pos", def_pos) as Vector2) + Vector2(0.0, -10.0)
			_spawn_burst(bpos, Color(1.0, 0.90, 0.48, 0.96))


func _spawn_exit_mat() -> void:
	_exit_node = NestExitInteractable.new()
	_exit_node.name = "NestDoorExit"
	_exit_node.position = Vector2(160.0, 174.0)
	add_child(_exit_node)


func _spawn_player() -> void:
	player = PlayerPopushok.new()
	player.name = "IndoorPlayerPopushok"
	player.indoor_mode = true
	player.position = Vector2(160.0, 152.0)
	_ysort.add_child(player)

	var cam := Camera2D.new()
	cam.position = Vector2(160.0, 114.0)
	cam.position_smoothing_enabled = false
	cam.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	add_child(cam)
	_cam = cam
	_apply_zoom(_zoom_level)


func _apply_zoom(target_zoom: float) -> void:
	if _cam == null:
		return
	var vp_size := get_viewport_rect().size
	var min_z := 2.4
	if vp_size.x > 0.0 and vp_size.y > 0.0:
		min_z = clampf(minf(vp_size.x / 360.0, vp_size.y / 250.0), 2.2, 3.6)
	_zoom_level = clampf(target_zoom, min_z, 5.0)
	_cam.zoom = Vector2(_zoom_level, _zoom_level)


func _unhandled_input(event: InputEvent) -> void:
	if _ui_locked:
		return
	if _in_bed and not _busy:
		if event.is_action_pressed("interact"):
			get_viewport().set_input_as_handled()
			_play_sleep_sequence(_bed_pos + Vector2(0.0, -18.0))
			return
		elif event.is_action_pressed("move_left") or event.is_action_pressed("move_right") or event.is_action_pressed("move_up") or event.is_action_pressed("move_down") or event.is_action_pressed("puff"):
			get_viewport().set_input_as_handled()
			_wake_up_from_bed()
			return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				_apply_zoom(_zoom_level + 0.25)
			elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_apply_zoom(_zoom_level - 0.25)
	elif event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_EQUAL or ke.keycode == KEY_KP_ADD:
				_apply_zoom(_zoom_level + 0.25)
			elif ke.keycode == KEY_MINUS or ke.keycode == KEY_KP_SUBTRACT:
				_apply_zoom(_zoom_level - 0.25)


func _emote_player(anim_name: String, duration: float, prop_pos: Vector2) -> void:
	if player != null and player.has_method("play_interaction_emote"):
		player.play_interaction_emote(anim_name, duration, prop_pos)


func _perform_prop_action(act: String, diary_id: String, target_floor: int, spawn_pos: Vector2, burst_pos: Vector2, prop_pos: Vector2 = Vector2.ZERO) -> void:
	if _busy:
		return
	if act == "change_floor":
		_change_floor(target_floor, spawn_pos)
	elif act == "enter_underground_dungeon":
		_busy = true
		if player != null:
			player.ui_locked = true
		_emote_player("greet", 0.45, prop_pos)
		AudioSystem.play_ui_click()
		_spawn_burst(burst_pos, Color(0.56, 0.96, 0.80, 0.96))
		EventBus.interact_prompt_changed.emit("")
		EventBus.travel_requested.emit("underground_dungeon", Vector2(592.0, 332.0))
	elif act == "rest_bed":
		_enter_bed(prop_pos)
	elif act == "drink_tea":
		_emote_player("drink_tea", 1.2, prop_pos)
		FluffSystem.fruit_streak = 0
		FluffSystem.restore_hunger(18.0)
		FluffSystem.restore_energy(12.0)
		FluffSystem.change_fluffiness(15)
		AudioSystem.play_ui_click()
		_spawn_burst(burst_pos, Color(0.92, 0.98, 0.76, 0.92))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_DRANK_TEA"))
		EventBus.crafting_station_requested.emit("hearth")
	elif act == "play_basket" or act == "groom_comb":
		_emote_player("groom", 1.05, prop_pos)
		FluffSystem.restore_groom(30.0)
		FluffSystem.change_fluffiness(15)
		if not _basket_rewarded:
			_basket_rewarded = true
			FluffSystem.award_crown_milestone("basket_groom_%s_%s" % [nest_id, str(_current_floor)], 2)
		AudioSystem.play_chirp("player_baby")
		_spawn_burst(burst_pos, Color(0.84, 0.90, 1.0, 0.95))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_PLAYED_BASKET"))
	elif act == "taste_jam":
		_emote_player("eat", 1.05, prop_pos)
		FluffSystem.restore_hunger(24.0)
		FluffSystem.change_fluffiness(20)
		AudioSystem.play_ui_click()
		_spawn_burst(burst_pos, Color(1.0, 0.62, 0.36, 0.95))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_TASTED_JAM"))
	elif act == "take_cellar_fruit":
		if _cellar_picks < 3:
			_emote_player("pick", 0.85, prop_pos)
			var f_idx := posmod(nest_id.hash() + _cellar_picks, CELLAR_FRUITS.size())
			var item_id: String = CELLAR_FRUITS[f_idx]
			_cellar_picks += 1
			FluffSystem.add_item(item_id, 1)
			AudioSystem.play_berry_pick()
			_spawn_burst(burst_pos, Color(1.0, 0.88, 0.42, 0.95))
			var item_def := DataRegistry.get_item(item_id)
			var item_name := DataRegistry.loc(str(item_def.get("name_key", item_id)))
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_CELLAR_FRUIT_TAKEN") % item_name)
		else:
			_emote_player("eat", 1.0, prop_pos)
			FluffSystem.change_fluffiness(10)
			AudioSystem.play_ui_click()
			_spawn_burst(burst_pos, Color(1.0, 0.90, 0.56, 0.92))
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_CELLAR_FRUIT_NIBBLE"))
	elif act == "check_supplies":
		_emote_player("treasure", 1.0, prop_pos)
		if not _cellar_supply_taken:
			_cellar_supply_taken = true
			FluffSystem.add_item("pea", 1)
			AudioSystem.play_berry_pick()
			_spawn_burst(burst_pos, Color(0.76, 0.96, 0.58, 0.95))
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_CELLAR_SUPPLIES_PEA"))
		else:
			FluffSystem.change_fluffiness(10)
			AudioSystem.play_ui_click()
			_spawn_burst(burst_pos, Color(0.96, 0.88, 0.66, 0.92))
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_CELLAR_SUPPLIES"))
	elif act == "toggle_lamp":
		_emote_player("lamp", 0.75, prop_pos)
		_lamp_lit = not _lamp_lit
		if _lamp_particles != null:
			_lamp_particles.emitting = _lamp_lit
		if _lamp_sprite != null:
			_lamp_sprite.modulate = Color(1.0, 0.96, 0.84) if _lamp_lit else Color(0.68, 0.72, 0.86)
		AudioSystem.play_ui_click()
		_spawn_burst(burst_pos, Color(1.0, 0.88, 0.44, 0.95) if _lamp_lit else Color(0.64, 0.78, 1.0, 0.90))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_LAMP_ON" if _lamp_lit else "TOAST_LAMP_OFF"))
		_update_lighting()
	elif act == "inspect_treasure":
		_emote_player("treasure", 1.1, prop_pos)
		var keys := ["TOAST_TREASURE_1", "TOAST_TREASURE_2", "TOAST_TREASURE_3"]
		var key: String = keys[_treasure_idx % keys.size()]
		_treasure_idx += 1
		FluffSystem.change_fluffiness(10)
		if not _treasure_rewarded:
			_treasure_rewarded = true
			FluffSystem.award_crown_milestone("treasure_%s" % nest_id, 2)
		AudioSystem.play_berry_pick()
		_spawn_burst(burst_pos, Color(0.88, 0.72, 1.0, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc(key))
	elif act == "play_music_box":
		_emote_player("sing", 1.35, prop_pos)
		FluffSystem.change_fluffiness(15)
		AudioSystem.play_celebrate_chord()
		_spawn_burst(burst_pos, Color(1.0, 0.88, 0.42, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_MUSIC_BOX"))
	elif act == "try_slippers":
		_emote_player("slippers", 1.15, prop_pos)
		FluffSystem.change_fluffiness(10)
		AudioSystem.play_chirp("player_baby")
		_spawn_burst(burst_pos, Color(1.0, 0.90, 0.76, 0.94))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_SLIPPERS"))
	elif act == "smell_lavender":
		_emote_player("sniff", 1.15, prop_pos)
		FluffSystem.change_fluffiness(10)
		AudioSystem.play_ui_click()
		_spawn_burst(burst_pos, Color(0.82, 0.64, 0.98, 0.94))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_LAVENDER"))
	elif act == "watch_puhflix":
		_emote_player("greet", 0.65, prop_pos)
		FluffSystem.change_fluffiness(5)
		AudioSystem.play_ui_click()
		EventBus.puhflix_requested.emit()
	elif act == "read_diary":
		_emote_player("study", 1.05, prop_pos)
		AudioSystem.play_page_turn()
		EventBus.dialogue_requested.emit(diary_id, self)
	elif act == "play_nursery_toys":
		_emote_player("play", 1.25, prop_pos)
		FluffSystem.change_fluffiness(15)
		AudioSystem.play_chirp("player_baby")
		_spawn_burst(burst_pos, Color(1.0, 0.82, 0.94, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_NURSERY_TOYS"))
	elif act == "bake_bakery_oven":
		_emote_player("warm", 1.2, prop_pos)
		FluffSystem.change_fluffiness(20)
		_spawn_burst(burst_pos, Color(1.0, 0.78, 0.34, 0.96))
		if not _oven_treated:
			_oven_treated = true
			FluffSystem.add_item("lingonberry", 1)
			AudioSystem.play_berry_pick()
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_BAKERY_OVEN_PIE"))
		else:
			AudioSystem.play_ui_click()
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_BAKERY_OVEN_WARM"))
		EventBus.crafting_station_requested.emit("bakery")
	elif act == "inspect_bakery_counter":
		_emote_player("sniff", 1.1, prop_pos)
		FluffSystem.change_fluffiness(15)
		AudioSystem.play_ui_click()
		_spawn_burst(burst_pos, Color(1.0, 0.88, 0.54, 0.95))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_BAKERY_COUNTER"))
	elif act == "brew_herbal_balm":
		_emote_player("brew", 1.25, prop_pos)
		FluffSystem.fruit_streak = 0
		if FluffSystem.is_trepuh_state() or FluffSystem.fluffiness < 90:
			FluffSystem.wash_self()
		else:
			FluffSystem.change_fluffiness(25)
		AudioSystem.play_celebrate_chord()
		_spawn_burst(burst_pos, Color(0.56, 0.96, 0.74, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_HERBAL_BALM"))
		EventBus.crafting_station_requested.emit("herbalist")
	elif act == "sort_post_mail":
		_emote_player("study", 1.1, prop_pos)
		var mkeys := ["TOAST_POST_MAIL_1", "TOAST_POST_MAIL_2", "TOAST_POST_MAIL_3"]
		var mkey: String = mkeys[_mail_idx % mkeys.size()]
		_mail_idx += 1
		FluffSystem.change_fluffiness(10)
		if not _mail_rewarded:
			_mail_rewarded = true
			FluffSystem.award_crown_milestone("post_mail_%s" % nest_id, 2)
		AudioSystem.play_page_turn()
		_spawn_burst(burst_pos, Color(0.96, 0.90, 0.74, 0.95))
		EventBus.toast_message.emit(DataRegistry.loc(mkey))
		EventBus.mailbox_requested.emit()
	elif act == "admire_pumpkin_harvest":
		_emote_player("sniff", 1.1, prop_pos)
		FluffSystem.change_fluffiness(15)
		AudioSystem.play_ui_click()
		_spawn_burst(burst_pos, Color(1.0, 0.72, 0.28, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_PUMPKIN_HARVEST"))
	elif act == "study_chalkboard":
		_emote_player("study", 1.15, prop_pos)
		FluffSystem.change_fluffiness(15)
		if not _chalk_rewarded:
			_chalk_rewarded = true
			FluffSystem.award_crown_milestone("chalkboard_%s" % nest_id, 2)
		AudioSystem.play_celebrate_chord()
		_spawn_burst(burst_pos, Color(0.84, 0.98, 0.82, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_CHALKBOARD_STUDY"))
	elif act == "sit_royal_throne":
		_emote_player("greet", 1.15, prop_pos)
		FluffSystem.change_fluffiness(15)
		AudioSystem.play_celebrate_chord()
		_spawn_burst(burst_pos, Color(1.0, 0.88, 0.42, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_ROYAL_THRONE"))
		if nest_id == "royal":
			EventBus.nest_decor_requested.emit()
	elif act == "admire_decor":
		var d := DataRegistry.get_nest_decor(diary_id)
		_emote_player("greet", 1.0, prop_pos)
		FluffSystem.change_fluffiness(8)
		AudioSystem.play_ui_click()
		var bcol := Color.from_string(str(d.get("particle_color", "#ffe896")), Color(1.0, 0.90, 0.56, 0.96))
		bcol.a = 0.95
		_spawn_burst(burst_pos, bcol)
		EventBus.toast_message.emit(DataRegistry.loc(str(d.get("toast_key", "TOAST_ADMIRE_DECOR_DEFAULT"))))
	elif act == "rock_nursery_cradle":
		_emote_player("play", 1.2, prop_pos)
		FluffSystem.change_fluffiness(15)
		AudioSystem.play_chirp("player_baby")
		_spawn_burst(burst_pos, Color(0.76, 0.90, 1.0, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_NURSERY_CRADLE"))
	elif act == "knead_dough":
		_emote_player("dig", 1.15, prop_pos)
		FluffSystem.restore_hunger(18.0)
		FluffSystem.restore_cleanliness(-6.0)
		FluffSystem.change_fluffiness(15)
		AudioSystem.play_ui_click()
		_spawn_burst(burst_pos, Color(1.0, 0.95, 0.82, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_BAKERY_DOUGH"))
		EventBus.crafting_station_requested.emit("bakery")
	elif act == "inspect_herb_rack":
		_emote_player("sniff", 1.15, prop_pos)
		FluffSystem.change_fluffiness(15)
		AudioSystem.play_ui_click()
		_spawn_burst(burst_pos, Color(0.78, 0.66, 0.98, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_HERB_RACK"))
		EventBus.crafting_station_requested.emit("herbalist")
	elif act == "check_parcels":
		_emote_player("study", 1.1, prop_pos)
		FluffSystem.change_fluffiness(15)
		AudioSystem.play_page_turn()
		_spawn_burst(burst_pos, Color(0.98, 0.88, 0.68, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_POST_PARCELS"))
	elif act == "sip_pumpkin_tea":
		_emote_player("drink_tea", 1.25, prop_pos)
		FluffSystem.fruit_streak = 0
		FluffSystem.restore_hunger(22.0)
		FluffSystem.restore_energy(14.0)
		FluffSystem.change_fluffiness(20)
		AudioSystem.play_celebrate_chord()
		_spawn_burst(burst_pos, Color(1.0, 0.72, 0.32, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_PUMPKIN_TEA"))
		EventBus.crafting_station_requested.emit("hearth")
	elif act == "study_root_desk":
		_emote_player("study", 1.15, prop_pos)
		FluffSystem.change_fluffiness(15)
		AudioSystem.play_page_turn()
		_spawn_burst(burst_pos, Color(0.88, 0.98, 0.48, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_ROOT_DESK"))
	elif act == "salon_groom":
		_emote_player("groom", 1.25, prop_pos)
		FluffSystem.restore_cleanliness(100.0)
		FluffSystem.restore_groom(100.0)
		FluffSystem.wash_self()
		if not _salon_rewarded:
			_salon_rewarded = true
			FluffSystem.award_crown_milestone("salon_groom", 4)
		AudioSystem.play_chirp("player_baby")
		_spawn_burst(burst_pos, Color(1.0, 0.80, 0.90, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_SALON_GROOM"))
		EventBus.salon_wardrobe_requested.emit()
	elif act == "spirit_blessing":
		_emote_player("sing", 1.35, prop_pos)
		FluffSystem.well_rested_timer = maxf(FluffSystem.well_rested_timer, 150.0)
		FluffSystem.restore_energy(35.0)
		EventBus.well_rested_changed.emit(true, FluffSystem.well_rested_timer)
		FluffSystem.change_fluffiness(20)
		if not _spirit_rewarded:
			_spirit_rewarded = true
			FluffSystem.award_crown_milestone("spirit_blessing", 4)
		AudioSystem.play_celebrate_chord()
		_spawn_burst(burst_pos, Color(0.64, 0.96, 0.92, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_SPIRIT_BLESSING"))
	elif act == "greenhouse_bed_harvest":
		_emote_player("pick", 0.95, prop_pos)
		AudioSystem.play_ui_click()
		_spawn_burst(burst_pos, Color(0.84, 1.0, 0.56, 0.96))
		EventBus.garden_requested.emit()
	elif act == "school_indoor_lesson":
		_emote_player("study", 1.2, prop_pos)
		var lkeys := ["TOAST_SCHOOL_LESSON_1", "TOAST_SCHOOL_LESSON_2", "TOAST_SCHOOL_LESSON_3"]
		var lkey: String = lkeys[_school_lesson_idx % lkeys.size()]
		_school_lesson_idx += 1
		FluffSystem.change_fluffiness(15)
		if not _chalk_rewarded:
			_chalk_rewarded = true
			FluffSystem.award_crown_milestone("school_indoor_chalk", 2)
		AudioSystem.play_celebrate_chord()
		_spawn_burst(burst_pos, Color(0.92, 0.98, 0.72, 0.96))
		EventBus.toast_message.emit(DataRegistry.loc(lkey))
		EventBus.minigame_requested.emit("school_quiz")
	elif act == "eat_snack" or act == "take_snack":
		_emote_player("eat", 1.05, prop_pos)
		FluffSystem.restore_hunger(22.0)
		FluffSystem.change_fluffiness(12)
		if not _snack_taken:
			_snack_taken = true
			FluffSystem.add_item(_snack_item, 1)
			AudioSystem.play_berry_pick()
			_spawn_burst(burst_pos, Color(1.0, 0.88, 0.44, 0.95))
			var item_def := DataRegistry.get_item(_snack_item)
			var item_name := DataRegistry.loc(str(item_def.get("name_key", _snack_item)))
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_SNACK_TREATED") % item_name)
		else:
			FluffSystem.change_fluffiness(10)
			AudioSystem.play_ui_click()
			_spawn_burst(burst_pos, Color(1.0, 0.90, 0.62, 0.92))
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_SNACK_CRUMB"))
	elif act == "furn_music_box":
		_emote_player("sing", 1.35, prop_pos)
		var melody: Array = FURNITURE_MUSIC_MELODIES[_furn_melody_idx % FURNITURE_MUSIC_MELODIES.size()]
		_furn_melody_idx += 1
		AudioSystem.play_flute_melody(melody, 0.12)
		FluffSystem.change_fluffiness(6)
		_spawn_burst(burst_pos, Color(1.0, 0.90, 0.50, 0.96))
		EventBus.toast_message.emit("Музыкальная шкатулка нежно зазвенела сказочной колыбельной ♪ (+6 пушёности)")
	elif act == "furn_tea_table":
		_emote_player("drink_tea", 1.15, prop_pos)
		FluffSystem.restore_energy(8.0)
		FluffSystem.change_fluffiness(8)
		AudioSystem.play_ui_click()
		AudioSystem.play_flute_note(659.25, 0.16, 0.11)
		_spawn_burst(burst_pos, Color(0.98, 0.94, 0.72, 0.94))
		EventBus.toast_message.emit("Чашечка душистого чая за уютным столиком! (+8 энергии, +8 пушёности)")
	elif act == "furn_armchair":
		_emote_player("warm", 1.2, prop_pos)
		FluffSystem.restore_energy(10.0)
		FluffSystem.change_fluffiness(6)
		AudioSystem.play_chirp("player_baby")
		_spawn_burst(burst_pos, Color(1.0, 0.84, 0.68, 0.95))
		EventBus.toast_message.emit("Мур-р! Какое мягкое креслице — лапки сразу отдохнули (+10 энергии, +6 пушёности)")
	elif act == "furn_cat_cushion":
		_emote_player("warm", 1.2, prop_pos)
		FluffSystem.restore_energy(10.0)
		FluffSystem.change_fluffiness(6)
		AudioSystem.play_chirp("player_baby")
		_spawn_burst(burst_pos, Color(1.0, 0.78, 0.86, 0.95))
		EventBus.toast_message.emit("Ты свернулся на королевской подушке и сладко замурлыкал (+10 энергии, +6 пушёности)")
	elif act == "furn_bookshelf":
		_emote_player("study", 1.15, prop_pos)
		var quote: String = FURNITURE_BOOK_QUOTES[_furn_book_idx % FURNITURE_BOOK_QUOTES.size()]
		_furn_book_idx += 1
		FluffSystem.change_fluffiness(5)
		AudioSystem.play_page_turn()
		_spawn_burst(burst_pos, Color(0.98, 0.92, 0.66, 0.94))
		EventBus.toast_message.emit("Со сказочного стеллажа: %s" % quote)
	elif act == "furn_lamp":
		_emote_player("lamp", 0.95, prop_pos)
		FluffSystem.change_fluffiness(4)
		AudioSystem.play_flute_note(783.99, 0.16, 0.10)
		_spawn_burst(burst_pos, Color(1.0, 0.86, 0.42, 0.96))
		EventBus.toast_message.emit("Грибной торшер разливает по комнате медовый сказочный свет (+4 пушёности)")
	elif act == "furn_fern":
		_emote_player("sniff", 1.05, prop_pos)
		FluffSystem.change_fluffiness(4)
		AudioSystem.play_ui_click()
		_spawn_burst(burst_pos, Color(0.64, 0.96, 0.68, 0.94))
		EventBus.toast_message.emit("Папоротник тихо шелестит и пахнет утренней лесной росой (+4 пушёности)")


func _change_floor(target_floor: int, spawn_pos: Vector2) -> void:
	_busy = true
	if player != null:
		player.ui_locked = true
	AudioSystem.play_ui_click()
	if _lullaby_rect != null and _lullaby_lbl != null:
		_lullaby_lbl.text = ""
		_lullaby_lbl.modulate.a = 0.0
		var tw_in := create_tween()
		tw_in.tween_property(_lullaby_rect, "color:a", 0.78, 0.14)
		await tw_in.finished
	_build_floor(target_floor, spawn_pos, true)
	_update_lighting()
	if _lullaby_rect != null:
		var tw_out := create_tween()
		tw_out.tween_property(_lullaby_rect, "color:a", 0.0, 0.16)
		await tw_out.finished
	if player != null:
		player.ui_locked = _ui_locked
	_busy = false


func _enter_bed(target_bed: Vector2 = Vector2.ZERO) -> void:
	if _busy or _in_bed or player == null:
		return
	if target_bed != Vector2.ZERO:
		_bed_pos = target_bed
	_busy = true
	_bed_return_pos = player.position
	player.set_bed_mode(true)

	var from_pos := _bed_return_pos
	var pillow_target := _bed_pos + Vector2(0.0, -14.0)
	if player.visual != null:
		player.visual.is_moving = false
		player.visual.set_facing(pillow_target.x - from_pos.x)

	# Smooth single parabolic hop onto the center red pillow
	var tw_hop := create_tween()
	tw_hop.tween_method(func(p: float) -> void:
		if player == null:
			return
		var arc_y := -sin(p * PI) * 8.0
		player.position = from_pos.lerp(pillow_target, p) + Vector2(0.0, arc_y)
	, 0.0, 1.0, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw_hop.finished

	# Smooth continuous nestling circle on the cushion (bell-curve radius so zero start/end snap)
	var circle_state := {"chirped": false}
	var tw_circle := create_tween()
	tw_circle.tween_method(func(p: float) -> void:
		if player == null:
			return
		var ang := p * TAU * 1.5
		var r := sin(p * PI)
		var off := Vector2(sin(ang) * 3.5 * r, (1.0 - cos(ang)) * 1.4 * r)
		player.position = pillow_target + off
		if player.visual != null and absf(cos(ang)) > 0.25:
			player.visual.set_facing(cos(ang))
		if not circle_state["chirped"] and p >= 0.48:
			circle_state["chirped"] = true
			AudioSystem.play_chirp("player_baby")
	, 0.0, 1.0, 0.95).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw_circle.finished

	player.position = pillow_target
	if player.visual != null:
		player.visual.is_moving = false
		player.visual.set_facing(1.0)
		player.visual.set_sleeping(true)
	_in_bed = true
	_bed_rest_accum = 0.0
	_busy = false
	_update_lighting()
	EventBus.interact_prompt_changed.emit(DataRegistry.loc("PROMPT_IN_BED"))
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_CURLED_IN_BED"))


func _wake_up_from_bed() -> void:
	if _busy or not _in_bed or player == null:
		return
	_busy = true
	await _hop_out_of_bed()
	_busy = false
	_update_lighting()
	player._refresh_prompt()


func _hop_out_of_bed() -> void:
	_in_bed = false
	_bed_rest_accum = 0.0
	if player == null:
		return
	var start_pos := player.position
	if player.visual != null:
		player.visual.set_sleeping(false)
		player.visual.is_moving = false
		player.visual.set_facing(_bed_return_pos.x - start_pos.x)
	AudioSystem.play_chirp("player_baby")
	var tw := create_tween()
	tw.tween_method(func(p: float) -> void:
		if player == null:
			return
		var arc_y := -sin(p * PI) * 8.0
		player.position = start_pos.lerp(_bed_return_pos, p) + Vector2(0.0, arc_y)
	, 0.0, 1.0, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished
	player.position = _bed_return_pos
	player.set_bed_mode(false)


func _play_sleep_sequence(burst_pos: Vector2) -> void:
	_busy = true
	if player != null:
		player.ui_locked = true
	AudioSystem.play_chirp("player_baby")
	if _lullaby_rect != null and _lullaby_lbl != null:
		_lullaby_lbl.text = DataRegistry.loc("DLG_SLEEP_LULLABY")
		var tw_in := create_tween()
		tw_in.set_parallel(true)
		tw_in.tween_property(_lullaby_rect, "color:a", 0.92, 0.42)
		tw_in.tween_property(_lullaby_lbl, "modulate:a", 1.0, 0.42)
		await tw_in.finished
	var sleep_kind := TimeSystem.sleep_rest()
	FluffSystem.apply_sleep_rest()
	_update_lighting()
	await get_tree().create_timer(0.48).timeout
	if _lullaby_rect != null and _lullaby_lbl != null:
		var tw_out := create_tween()
		tw_out.set_parallel(true)
		tw_out.tween_property(_lullaby_rect, "color:a", 0.0, 0.42)
		tw_out.tween_property(_lullaby_lbl, "modulate:a", 0.0, 0.36)
		await tw_out.finished
	_spawn_burst(burst_pos, Color(0.80, 0.94, 1.0, 0.98))
	await get_tree().create_timer(0.32).timeout
	await _hop_out_of_bed()
	if player != null:
		player.ui_locked = _ui_locked
		player._refresh_prompt()
	_busy = false
	_update_lighting()
	if nest_id == "royal" and FluffSystem.get_nest_rest_bonus_sec() > 0:
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_SLEPT_COZY_BONUS") % [FluffSystem.get_nest_cozy_score(), FluffSystem.get_nest_rest_bonus_sec()])
	else:
		var toast_key := "TOAST_SLEPT_MORNING" if sleep_kind == "morning" else "TOAST_SLEPT_NAP"
		EventBus.toast_message.emit(DataRegistry.loc(toast_key))


func _spawn_burst(pos: Vector2, col: Color) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = 10
	p.lifetime = 0.65
	p.direction = Vector2.UP
	p.spread = 150.0
	p.initial_velocity_min = 10.0
	p.initial_velocity_max = 26.0
	p.gravity = Vector2(0.0, 12.0)
	p.scale_amount_min = 1.4
	p.scale_amount_max = 2.2
	p.color = col
	p.z_index = 20
	add_child(p)
	p.emitting = true
	var t := get_tree().create_timer(0.9)
	t.timeout.connect(func() -> void:
		if is_instance_valid(p):
			p.queue_free()
	)


func _process(delta: float) -> void:
	_clock += delta
	if _in_bed and not _busy:
		_bed_rest_accum += delta
		if _bed_rest_accum >= 1.8:
			_bed_rest_accum = 0.0
			if FluffSystem.fluffiness < 100:
				FluffSystem.change_fluffiness(3)
	_update_lighting()


func _world_to_virtual(world_pos: Vector2) -> Vector2:
	var vp := get_viewport().get_canvas_transform() * world_pos
	return vp / _zoom_level


func _update_lighting() -> void:
	if _light_mat == null:
		return
	var night_mix := 0.28 if TimeSystem.is_night() else 0.0
	if nest_id == "royal":
		if FluffSystem.nest_theme == "starlight_loft":
			night_mix = maxf(night_mix, 0.22)
		elif FluffSystem.nest_theme == "dragon_velvet":
			night_mix = maxf(night_mix, 0.10)
	if _in_bed:
		night_mix = maxf(night_mix, 0.16)
	if _lamp_pos != Vector2.ZERO and not _lamp_lit:
		night_mix = maxf(night_mix, 0.22)
	var virtual_res := get_viewport_rect().size / _zoom_level
	_light_mat.set_shader_parameter("u_virtual_res", virtual_res)
	_light_mat.set_shader_parameter("u_night_mix", night_mix)
	_light_mat.set_shader_parameter("u_dusk_mix", 0.0)
	_light_mat.set_shader_parameter("u_wipe_progress", 0.0)

	var flick := 0.94 + 0.06 * sin(_clock * 4.5)
	var center_pow := 0.32 if (_lamp_pos != Vector2.ZERO and not _lamp_lit) else 0.55
	var lights: Array[Array] = []
	if _current_floor == 0:
		lights = [
			[Vector2(108.0, 74.0), 74.0, 0.90 * flick, Vector4(1.0, 0.78, 0.38, 1.0)],
			[Vector2(212.0, 74.0), 74.0, 0.90 * flick, Vector4(1.0, 0.78, 0.38, 1.0)],
			[Vector2(216.0, 90.0), 68.0, 0.85 * flick, Vector4(1.0, 0.76, 0.36, 1.0)],
			[Vector2(160.0, 134.0), 105.0, 0.50 if not _lamp_lit else 0.68, Vector4(1.0, 0.88, 0.62, 1.0)],
		]
	else:
		lights = [
			[_hearth_pos + Vector2(0.0, -14.0), 84.0, 1.0 * flick, Vector4(1.0, 0.76, 0.34, 1.0)],
			[Vector2(108.0, 74.0), 66.0, 0.85, Vector4(1.0, 0.94, 0.78, 1.0)],
			[Vector2(212.0, 74.0), 66.0, 0.85, Vector4(1.0, 0.94, 0.78, 1.0)],
			[Vector2(160.0, 134.0), 72.0, center_pow, Vector4(1.0, 0.88, 0.58, 1.0)],
		]
	if _mirror_pos != Vector2.ZERO:
		lights.append([_mirror_pos + Vector2(0.0, -22.0), 54.0, 0.80, Vector4(0.62, 0.86, 1.0, 1.0)])
	if _lamp_pos != Vector2.ZERO and _lamp_lit:
		lights.append([_lamp_pos + Vector2(0.0, -14.0), 76.0, 0.92 * flick, Vector4(1.0, 0.84, 0.42, 1.0)])
	if _tunnel_pos != Vector2.ZERO:
		lights.append([_tunnel_pos + Vector2(0.0, -14.0), 66.0, 0.90 * flick, Vector4(0.54, 0.94, 0.78, 1.0)])
	for dl in _decor_lights:
		lights.append([dl[0], dl[1], float(dl[2]) * flick, dl[3]])

	var pos_rad: Array[Vector4] = []
	var cols: Array[Vector4] = []
	for i in range(MAX_LIGHTS):
		if i < lights.size():
			var item: Array = lights[i]
			var vp := _world_to_virtual(item[0] as Vector2)
			pos_rad.append(Vector4(vp.x, vp.y, float(item[1]), float(item[2])))
			cols.append(item[3] as Vector4)
		else:
			pos_rad.append(Vector4.ZERO)
			cols.append(Vector4.ZERO)

	_light_mat.set_shader_parameter("u_light_count", lights.size())
	_light_mat.set_shader_parameter("u_light_pos_rad", pos_rad)
	_light_mat.set_shader_parameter("u_light_col", cols)
