class_name VillageUpgradesLayer
extends Node2D

## Persistent 16-bit pixel-art world evolution for Popuhovo Village landmarks,
## interactive Morning Fair Stall & Village Upgrade Blueprint Board props,
## passive Magic Pond restorative aura (Lv 2+), and upgrade celebration FX.
## Mounted directly inside PopuhovoVillageScene._ysort with y_sort_enabled = true
## and z_index = 0 so vertical props Y-sort naturally with the player & NPCs,
## flat ground decals/flowerbeds stay at z_index = -1, and walk-under arches/garlands
## render cleanly over the player at z_index = 8.

const BAKERY_POS := Vector2(980.0, 434.0)
const POND_SHORE_POS := Vector2(1318.0, 586.0)
const POND_CENTER_POS := Vector2(1375.0, 535.0)
const GREENHOUSE_POS := Vector2(690.0, 960.0)
const PLAZA_POS := Vector2(786.0, 510.0)

const FAIR_STALL_POS := Vector2(1096.0, 442.0)
const UPGRADE_BOARD_POS := Vector2(884.0, 494.0)

const PLAZA_POST_OFFSETS: Array[Vector2] = [
	Vector2(-38.0, 40.0),
	Vector2(40.0, 40.0),
]
const PLAZA_PLANTER_OFFSETS: Array[Vector2] = [
	Vector2(-40.0, 62.0),
	Vector2(2.0, 56.0),
	Vector2(40.0, 62.0),
]
const PLAZA_STATUE_OFFSET := Vector2(2.0, 36.0)

const POND_HEAL_INTERVAL_SEC := 3.0
const POND_SHORE_AURA_RADIUS := 148.0
const POND_CENTER_AURA_RADIUS := 168.0

var _clock: float = 0.0
var _pond_heal_accum: float = 0.0
var _bakery_lvl: int = 1
var _pond_lvl: int = 1
var _greenhouse_lvl: int = 1
var _plaza_lvl: int = 1

var _fair_stall: FairStallInteractable
var _upgrade_board: UpgradeBoardInteractable
var _ground_layer: UpgradeGroundLayer
var _plaza_garland_overlay: PlazaGarlandOverlay
var _fx_overlay: UpgradeFxOverlay
var _upgrade_prop_nodes: Array[Node2D] = []

## Active celebration bursts: each item is a Dictionary with {pos, confetti, stars, rings}
var _celebrations: Array[Dictionary] = []
## Gentle floating water-heal sparkles spawned near player when Pond Lv 2+ heals
var _heal_motes: Array[Dictionary] = []

var _tex_bakery_sign: Texture2D = null
var _tex_lantern_post: Texture2D = null
var _tex_treat_stall: Texture2D = null
var _tex_garland_seg: Texture2D = null
var _tex_flowerbed: Texture2D = null
var _tex_fountain: Texture2D = null
var _tex_rose_arch: Texture2D = null
var _tex_statue: Texture2D = null
var _tex_beehive: Texture2D = null
var _tex_pond_lotus: Texture2D = null
var _tex_pond_lantern: Texture2D = null


# ==============================================================================
# SHARED PIXEL ART DRAWING HELPERS
# ==============================================================================

static func draw_px(ci: CanvasItem, x: float, y: float, w: float, h: float, col: Color) -> void:
	ci.draw_rect(Rect2(roundf(x), roundf(y), w, h), col)


static func draw_oval(ci: CanvasItem, center: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i: int in range(18):
		var a: float = float(i) * TAU / 18.0
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	ci.draw_colored_polygon(pts, col)


static func draw_oval_outline(ci: CanvasItem, center: Vector2, rx: float, ry: float, col: Color, width: float = 1.2) -> void:
	var pts := PackedVector2Array()
	for i: int in range(21):
		var a: float = float(i) * TAU / 20.0
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	ci.draw_polyline(pts, col, width)


static func draw_star4(ci: CanvasItem, center: Vector2, r: float, col: Color) -> void:
	var inner: float = r * 0.36
	var pts := PackedVector2Array([
		center + Vector2(0.0, -r),
		center + Vector2(inner, -inner),
		center + Vector2(r, 0.0),
		center + Vector2(inner, inner),
		center + Vector2(0.0, r),
		center + Vector2(-inner, inner),
		center + Vector2(-r, 0.0),
		center + Vector2(-inner, -inner),
	])
	ci.draw_colored_polygon(pts, col)


# ==============================================================================
# INTERACTIVE WORLD PROPS
# ==============================================================================

class FairStallInteractable extends StaticBody2D:
	var _clock: float = 0.0
	var bakery_level: int = 1
	var _tex: Texture2D

	func _init() -> void:
		name = "FairStallProp"
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_tex = load("res://assets/original/props/mw7_fair_stall.png")

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var body_col := CollisionShape2D.new()
		var body_shape := RectangleShape2D.new()
		body_shape.size = Vector2(36.0, 12.0)
		body_col.shape = body_shape
		body_col.position = Vector2(0.0, -4.0)
		add_child(body_col)

		var area := Area2D.new()
		area.name = "InteractArea"
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 28.0
		col.shape = shape
		col.position = Vector2(0.0, -8.0)
		area.add_child(col)
		add_child(area)

	func _process(delta: float) -> void:
		_clock += delta
		queue_redraw()

	func get_prompt() -> String:
		return "[E] Открыть Утреннюю пух-ярмарку!"

	func interact(player: Node) -> void:
		if player != null and player.has_method("play_interaction_emote"):
			player.call("play_interaction_emote", "greet", 0.55, global_position)
		AudioSystem.play_ui_click()
		EventBus.morning_fair_requested.emit()

	func _draw() -> void:
		VillageUpgradesLayer.draw_oval(self, Vector2(0.0, 2.0), 23.0, 6.5, Color(0.08, 0.05, 0.02, 0.28))
		if _tex != null:
			draw_texture_rect(_tex, Rect2(-28.0, -54.0, 56.0, 56.0), false)
		# Gentle warm steam wisps rising from the hot belyash & tea on the stall
		for i: int in range(3):
			var st: float = fmod(_clock * 0.65 + float(i) * 0.33, 1.0)
			var sx: float = -4.0 + float(i) * 6.0 + sin(st * 5.0 + float(i)) * 1.8
			var sy: float = -24.0 - st * 12.0
			draw_circle(Vector2(sx, sy), 1.4 + st * 0.8, Color(1.0, 0.97, 0.88, sin(st * PI) * 0.45))
		var pulse: float = 0.45 + 0.45 * sin(_clock * 3.0)
		VillageUpgradesLayer.draw_star4(self, Vector2(14.0, -40.0 + sin(_clock * 2.5) * 1.2), 2.8, Color(1.0, 0.92, 0.48, pulse))


class UpgradeBoardInteractable extends StaticBody2D:
	var _clock: float = 0.0
	var has_available_upgrade: bool = false
	var _tex: Texture2D

	func _init() -> void:
		name = "UpgradeBoardProp"
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_tex = load("res://assets/original/props/mw7_upgrade_board.png")

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var body_col := CollisionShape2D.new()
		var body_shape := RectangleShape2D.new()
		body_shape.size = Vector2(26.0, 10.0)
		body_col.shape = body_shape
		body_col.position = Vector2(0.0, -4.0)
		add_child(body_col)

		var area := Area2D.new()
		area.name = "InteractArea"
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 28.0
		col.shape = shape
		col.position = Vector2(0.0, -10.0)
		area.add_child(col)
		add_child(area)

	func _process(delta: float) -> void:
		_clock += delta
		queue_redraw()

	func get_prompt() -> String:
		return "[E] Улучшить здания Попухово"

	func interact(player: Node) -> void:
		if player != null and player.has_method("play_interaction_emote"):
			player.call("play_interaction_emote", "study", 0.55, global_position)
		AudioSystem.play_ui_click()
		EventBus.village_upgrades_requested.emit()

	func _draw() -> void:
		if _tex != null:
			draw_texture_rect(_tex, Rect2(-22.0, -46.0, 44.0, 48.0), false)
		if has_available_upgrade:
			var pulse: float = 0.65 + 0.35 * sin(_clock * 4.5)
			var sy: float = -51.0 + sin(_clock * 3.0) * 1.8
			draw_circle(Vector2(0.0, sy), 6.0, Color(1.0, 0.86, 0.30, 0.24 * pulse))
			VillageUpgradesLayer.draw_star4(self, Vector2(0.0, sy), 4.0, Color(1.0, 0.92, 0.44, 0.96))
			VillageUpgradesLayer.draw_star4(self, Vector2(0.0, sy), 2.0, Color(1.0, 0.99, 0.88, 0.98))


# ==============================================================================
# Y-SORTED VERTICAL UPGRADE PROPS & LAYERED OVERLAYS
# ==============================================================================

class UpgradeGroundLayer extends Node2D:
	## Flat ground decals, pond lilies, floating lanterns, and wildflower planters
	## drawn at z_index = -1 so they always stay cleanly beneath the player & NPCs.
	var owner_layer: VillageUpgradesLayer

	func _init() -> void:
		name = "UpgradeGroundLayer"
		z_index = -1
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		if owner_layer == null:
			return
		owner_layer._draw_ground_layer(self)


class PlazaGarlandOverlay extends Node2D:
	## Overhead festive bunting garlands strung between plaza lantern posts at z_index = 8
	## so the player walks cleanly underneath.
	var owner_layer: VillageUpgradesLayer

	func _init() -> void:
		name = "PlazaGarlandOverlay"
		z_index = 8
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		if owner_layer == null:
			return
		owner_layer._draw_plaza_garlands(self)


class UpgradeFxOverlay extends Node2D:
	## Celebration bursts and pond restorative heal motes drawn cleanly above props & player.
	var owner_layer: VillageUpgradesLayer

	func _init() -> void:
		name = "UpgradeFxOverlay"
		z_index = 14
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		if owner_layer == null:
			return
		owner_layer._draw_heal_motes(self)
		owner_layer._draw_celebrations(self)


class UpgradeVerticalProp extends Node2D:
	## Individual Y-sorted vertical village upgrade prop (lantern post, beehive,
	## feast showcase stall, bakery sign/steam, crystal fountain, guardian statue).
	var owner_layer: VillageUpgradesLayer
	var prop_kind: String = ""
	var phase_seed: float = 0.0
	var size_override: Vector2 = Vector2.ZERO

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		if owner_layer == null:
			return
		owner_layer._draw_vertical_prop(self, prop_kind, phase_seed, size_override)


class GreenhouseRoseArchProp extends Node2D:
	## Y-sorted Greenhouse Rose Arch with a z_index = 8 cropped upper-arch overlay
	## (region_enabled = true, top ~42% slice) so the player walks UNDER the rose arch!
	var owner_layer: VillageUpgradesLayer
	var _base_spr: Sprite2D
	var _top_spr: Sprite2D

	func _init() -> void:
		name = "GreenhouseRoseArchProp"
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func setup(layer_ref: VillageUpgradesLayer, arch_tex: Texture2D) -> void:
		owner_layer = layer_ref
		if arch_tex == null:
			return
		var tex_w: float = maxf(1.0, float(arch_tex.get_width()))
		var tex_h: float = maxf(1.0, float(arch_tex.get_height()))
		var target_w: float = 48.0
		var target_h: float = 48.0
		var sx: float = target_w / tex_w
		var sy: float = target_h / tex_h

		_base_spr = Sprite2D.new()
		_base_spr.name = "RoseArchBase"
		_base_spr.texture = arch_tex
		_base_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_base_spr.centered = false
		_base_spr.position = Vector2(-target_w * 0.5, -target_h)
		_base_spr.scale = Vector2(sx, sy)
		add_child(_base_spr)

		_top_spr = Sprite2D.new()
		_top_spr.name = "RoseArchUpperOverlay"
		_top_spr.texture = arch_tex
		_top_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_top_spr.centered = false
		_top_spr.region_enabled = true
		_top_spr.region_rect = Rect2(0.0, 0.0, tex_w, roundf(tex_h * 0.42))
		_top_spr.position = Vector2(-target_w * 0.5, -target_h)
		_top_spr.scale = Vector2(sx, sy)
		_top_spr.z_index = 8
		add_child(_top_spr)

	func _draw() -> void:
		if owner_layer == null:
			return
		var clk: float = owner_layer._clock
		for d: int in range(10):
			var dt: float = fmod(clk * 0.85 + float(d) / 10.0, 1.0)
			var sx: float = -42.0 + float(d) * 9.2
			var sy: float = -28.0 - sin(dt * PI) * 14.0
			draw_circle(Vector2(sx, sy), 1.4, Color(0.68, 0.96, 1.0, sin(dt * PI) * 0.78))


# ==============================================================================
# LIFECYCLE
# ==============================================================================

func _init() -> void:
	name = "VillageUpgradesLayer"
	y_sort_enabled = true
	z_index = 0
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _ready() -> void:
	y_sort_enabled = true
	z_index = 0
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_ensure_prop_textures()
	_spawn_sublayers()
	_spawn_interactive_props()
	refresh_upgrades()

	if not EventBus.village_upgrade_changed.is_connected(_on_upgrade_changed):
		EventBus.village_upgrade_changed.connect(_on_upgrade_changed)
	if not EventBus.game_loaded.is_connected(refresh_upgrades):
		EventBus.game_loaded.connect(refresh_upgrades)
	if not EventBus.new_game_started.is_connected(refresh_upgrades):
		EventBus.new_game_started.connect(refresh_upgrades)
	if not EventBus.rainbow_buttons_changed.is_connected(_on_resources_changed):
		EventBus.rainbow_buttons_changed.connect(_on_resources_changed)
	if not EventBus.item_collected.is_connected(_on_item_collected):
		EventBus.item_collected.connect(_on_item_collected)


func _exit_tree() -> void:
	if EventBus.village_upgrade_changed.is_connected(_on_upgrade_changed):
		EventBus.village_upgrade_changed.disconnect(_on_upgrade_changed)
	if EventBus.game_loaded.is_connected(refresh_upgrades):
		EventBus.game_loaded.disconnect(refresh_upgrades)
	if EventBus.new_game_started.is_connected(refresh_upgrades):
		EventBus.new_game_started.disconnect(refresh_upgrades)
	if EventBus.rainbow_buttons_changed.is_connected(_on_resources_changed):
		EventBus.rainbow_buttons_changed.disconnect(_on_resources_changed)
	if EventBus.item_collected.is_connected(_on_item_collected):
		EventBus.item_collected.disconnect(_on_item_collected)


func _spawn_sublayers() -> void:
	if _ground_layer == null or not is_instance_valid(_ground_layer):
		_ground_layer = UpgradeGroundLayer.new()
		_ground_layer.owner_layer = self
		add_child(_ground_layer)
	if _plaza_garland_overlay == null or not is_instance_valid(_plaza_garland_overlay):
		_plaza_garland_overlay = PlazaGarlandOverlay.new()
		_plaza_garland_overlay.owner_layer = self
		add_child(_plaza_garland_overlay)
	if _fx_overlay == null or not is_instance_valid(_fx_overlay):
		_fx_overlay = UpgradeFxOverlay.new()
		_fx_overlay.owner_layer = self
		add_child(_fx_overlay)


func _spawn_interactive_props() -> void:
	if _fair_stall == null or not is_instance_valid(_fair_stall):
		_fair_stall = FairStallInteractable.new()
		_fair_stall.position = FAIR_STALL_POS
		add_child(_fair_stall)
	if _upgrade_board == null or not is_instance_valid(_upgrade_board):
		_upgrade_board = UpgradeBoardInteractable.new()
		_upgrade_board.position = UPGRADE_BOARD_POS
		add_child(_upgrade_board)


func _clear_upgrade_prop_nodes() -> void:
	for n: Node2D in _upgrade_prop_nodes:
		if is_instance_valid(n):
			if n.get_parent() != null:
				n.get_parent().remove_child(n)
			n.queue_free()
	_upgrade_prop_nodes.clear()


func _add_vertical_prop(node_name: String, prop_kind: String, world_pos: Vector2, phase_seed: float = 0.0, size_override: Vector2 = Vector2.ZERO) -> UpgradeVerticalProp:
	var vp := UpgradeVerticalProp.new()
	vp.name = node_name
	vp.owner_layer = self
	vp.prop_kind = prop_kind
	vp.phase_seed = phase_seed
	vp.size_override = size_override
	vp.position = world_pos
	add_child(vp)
	_upgrade_prop_nodes.append(vp)
	return vp


func _rebuild_upgrade_props() -> void:
	_ensure_prop_textures()
	_clear_upgrade_prop_nodes()

	# 1. Bakery vertical props
	if _bakery_lvl >= 2:
		_add_vertical_prop("BakerySignAndSteam", "bakery_sign_steam", BAKERY_POS + Vector2(0.0, 2.0))
		_add_vertical_prop("BakeryLanternPost", "lantern_post", BAKERY_POS + Vector2(-38.0, 12.0), 0.0, Vector2(32.0, 44.0))
	if _bakery_lvl >= 3:
		_add_vertical_prop("BakeryTreatStall", "bakery_treat_stall", BAKERY_POS + Vector2(-40.0, 26.0))

	# 2. Magic Pond Lv 3 Crystal Fountain (Y-sorted for winter pond skating)
	if _pond_lvl >= 3:
		_add_vertical_prop("PondCrystalFountain", "crystal_fountain", POND_CENTER_POS)

	# 3. Greenhouse vertical props + walk-under Rose Arch
	if _greenhouse_lvl >= 2:
		var rose_arch := GreenhouseRoseArchProp.new()
		rose_arch.position = GREENHOUSE_POS + Vector2(0.0, 36.0)
		rose_arch.setup(self, _tex_rose_arch)
		add_child(rose_arch)
		_upgrade_prop_nodes.append(rose_arch)

		_add_vertical_prop("GreenhouseLanternLeft", "lantern_post", GREENHOUSE_POS + Vector2(-50.0, 4.0), 0.7, Vector2(28.0, 40.0))
		_add_vertical_prop("GreenhouseLanternRight", "lantern_post", GREENHOUSE_POS + Vector2(50.0, 4.0), 2.1, Vector2(28.0, 40.0))
	if _greenhouse_lvl >= 3:
		_add_vertical_prop("GreenhouseBeehive", "beehive", GREENHOUSE_POS + Vector2(68.0, -6.0))

	# 4. Plaza vertical props (shifted south/outward, clear of Royal Nest door & neighboring stands!)
	if _plaza_lvl >= 2:
		for idx: int in range(PLAZA_POST_OFFSETS.size()):
			var ppos: Vector2 = PLAZA_POS + PLAZA_POST_OFFSETS[idx]
			_add_vertical_prop("PlazaLanternPost_%d" % idx, "lantern_post", ppos, ppos.x * 0.05, Vector2(32.0, 44.0))
	if _plaza_lvl >= 3:
		_add_vertical_prop("PlazaGuardianStatue", "guardian_statue", PLAZA_POS + PLAZA_STATUE_OFFSET)


# ==============================================================================
# PUBLIC API
# ==============================================================================

func refresh_upgrades() -> void:
	_bakery_lvl = FluffSystem.get_village_upgrade_level("bakery")
	_pond_lvl = FluffSystem.get_village_upgrade_level("pond")
	_greenhouse_lvl = FluffSystem.get_village_upgrade_level("greenhouse")
	_plaza_lvl = FluffSystem.get_village_upgrade_level("plaza")
	if _fair_stall != null and is_instance_valid(_fair_stall):
		_fair_stall.bakery_level = _bakery_lvl
	_rebuild_upgrade_props()
	_sync_board_alert()
	_redraw_sublayers()


func get_landmark_position(building_id: String) -> Vector2:
	match building_id:
		"bakery":
			return BAKERY_POS
		"pond":
			return POND_CENTER_POS
		"greenhouse":
			return GREENHOUSE_POS
		"plaza":
			return PLAZA_POS + PLAZA_STATUE_OFFSET
	return PLAZA_POS


func get_fair_stall_node() -> Node2D:
	return _fair_stall


func get_upgrade_board_node() -> Node2D:
	return _upgrade_board


func trigger_upgrade_celebration(building_id: String, new_level: int = 2) -> void:
	var origin: Vector2 = get_landmark_position(building_id)
	_spawn_celebration_burst(origin, new_level >= 3)
	if origin.distance_to(UPGRADE_BOARD_POS) > 80.0:
		_spawn_celebration_burst(UPGRADE_BOARD_POS + Vector2(0.0, -24.0), false, true)


func get_dynamic_lights() -> Array[Dictionary]:
	var lights: Array[Dictionary] = []
	if not visible:
		return lights
	var p1: float = 0.90 + 0.10 * sin(_clock * 3.8)
	var p2: float = 0.90 + 0.10 * sin(_clock * 3.2 + 1.3)

	# Fair Stall cozy glow
	lights.append({
		"pos": FAIR_STALL_POS + Vector2(0.0, -24.0),
		"radius": 44.0,
		"color": Color(1.0, 0.84, 0.44, 1.0),
		"strength": 0.56 * p1,
	})
	# Upgrade Board lamp glow
	lights.append({
		"pos": UPGRADE_BOARD_POS + Vector2(0.0, -24.0),
		"radius": 38.0,
		"color": Color(0.96, 0.86, 0.52, 1.0),
		"strength": 0.46 * p2,
	})

	if _bakery_lvl >= 2:
		lights.append({
			"pos": BAKERY_POS + Vector2(-24.0, -18.0),
			"radius": 48.0,
			"color": Color(1.0, 0.78, 0.34, 1.0),
			"strength": 0.72 * p1,
		})
		lights.append({
			"pos": BAKERY_POS + Vector2(24.0, -18.0),
			"radius": 48.0,
			"color": Color(1.0, 0.78, 0.34, 1.0),
			"strength": 0.72 * p2,
		})
	if _pond_lvl >= 2:
		lights.append({
			"pos": POND_CENTER_POS,
			"radius": 72.0 if _pond_lvl >= 3 else 56.0,
			"color": Color(0.66, 0.96, 1.0, 1.0) if _pond_lvl >= 3 else Color(1.0, 0.84, 0.58, 1.0),
			"strength": (0.82 if _pond_lvl >= 3 else 0.62) * p1,
		})
	if _greenhouse_lvl >= 2:
		lights.append({
			"pos": GREENHOUSE_POS + Vector2(-46.0, -26.0),
			"radius": 46.0,
			"color": Color(1.0, 0.86, 0.46, 1.0),
			"strength": 0.64 * p1,
		})
		lights.append({
			"pos": GREENHOUSE_POS + Vector2(46.0, -26.0),
			"radius": 46.0,
			"color": Color(1.0, 0.86, 0.46, 1.0),
			"strength": 0.64 * p2,
		})
	if _plaza_lvl >= 2:
		lights.append({
			"pos": PLAZA_POS + PLAZA_STATUE_OFFSET,
			"radius": 96.0 if _plaza_lvl >= 3 else 74.0,
			"color": Color(1.0, 0.88, 0.44, 1.0),
			"strength": (0.88 if _plaza_lvl >= 3 else 0.68) * p1,
		})
	return lights


# ==============================================================================
# SIGNALS & UPDATE LOOP
# ==============================================================================

func _on_upgrade_changed(building_id: String, new_level: int) -> void:
	refresh_upgrades()
	trigger_upgrade_celebration(building_id, new_level)


func _on_resources_changed(_amount: int) -> void:
	_sync_board_alert()


func _on_item_collected(_item_id: String, _amount: int) -> void:
	_sync_board_alert()


func _sync_board_alert() -> void:
	if _upgrade_board == null or not is_instance_valid(_upgrade_board):
		return
	var any_ready: bool = false
	for bid: String in ["bakery", "pond", "greenhouse", "plaza"]:
		if FluffSystem.can_upgrade_village_building(bid):
			any_ready = true
			break
	_upgrade_board.has_available_upgrade = any_ready


func _redraw_sublayers() -> void:
	if _ground_layer != null and is_instance_valid(_ground_layer):
		_ground_layer.queue_redraw()
	if _plaza_garland_overlay != null and is_instance_valid(_plaza_garland_overlay):
		_plaza_garland_overlay.queue_redraw()
	if _fx_overlay != null and is_instance_valid(_fx_overlay):
		_fx_overlay.queue_redraw()
	for n: Node2D in _upgrade_prop_nodes:
		if is_instance_valid(n):
			n.queue_redraw()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_clock += delta
	_tick_pond_aura(delta)
	_tick_celebrations(delta)
	_tick_heal_motes(delta)
	_redraw_sublayers()


func _get_active_player() -> Node2D:
	if not is_inside_tree():
		return null
	for p: Node in get_tree().get_nodes_in_group("player"):
		if p != null and is_instance_valid(p) and p is Node2D and (p as Node2D).is_visible_in_tree():
			return p as Node2D
	return null


func _tick_pond_aura(delta: float) -> void:
	if _pond_lvl < 2:
		_pond_heal_accum = 0.0
		return
	var p: Node2D = _get_active_player()
	if p == null:
		return
	var p_pos: Vector2 = p.global_position
	var near_pond: bool = (
		p_pos.distance_to(POND_SHORE_POS) <= POND_SHORE_AURA_RADIUS
		or p_pos.distance_to(POND_CENTER_POS) <= POND_CENTER_AURA_RADIUS
	)
	if not near_pond:
		_pond_heal_accum = 0.0
		return
	_pond_heal_accum += delta
	if _pond_heal_accum >= POND_HEAL_INTERVAL_SEC:
		_pond_heal_accum -= POND_HEAL_INTERVAL_SEC
		var did_restore: bool = false
		if FluffSystem.cleanliness < 100.0:
			FluffSystem.restore_cleanliness(1.0)
			did_restore = true
		if FluffSystem.fluffiness < 100:
			FluffSystem.change_fluffiness(1)
			did_restore = true
		if did_restore:
			for i: int in range(5):
				var ang: float = float(i) * TAU / 5.0 + _clock
				_heal_motes.append({
					"pos": p_pos + Vector2(cos(ang) * 10.0, -8.0 + sin(ang) * 5.0),
					"vel": Vector2(cos(ang) * 7.0, -16.0 - float(i) * 2.5),
					"age": 0.0,
					"life": 1.05,
					"col": Color(0.68, 0.96, 1.0, 0.95) if (i % 2 == 0) else Color(1.0, 0.92, 0.54, 0.95),
				})


func _spawn_celebration_burst(origin: Vector2, grand: bool = false, mini_burst: bool = false) -> void:
	var palette: Array[Color] = [
		Color("#ff7a9e"),
		Color("#ffd84d"),
		Color("#6ce8ff"),
		Color("#88f29e"),
		Color("#fff4cc"),
		Color("#d496ff"),
	]
	var confetti_cnt: int = 12 if mini_burst else (38 if grand else 26)
	var star_cnt: int = 5 if mini_burst else (16 if grand else 11)
	var ring_cnt: int = 1 if mini_burst else 3

	var confetti: Array[Dictionary] = []
	for i: int in range(confetti_cnt):
		var frac: float = float(i) / float(maxi(1, confetti_cnt))
		var ang: float = frac * TAU + sin(float(i) * 2.7 + _clock) * 0.25
		var spd: float = (42.0 if mini_burst else (88.0 if grand else 68.0)) * (0.65 + 0.55 * fmod(float(i) * 0.37, 1.0))
		confetti.append({
			"pos": origin + Vector2(cos(ang) * 6.0, -14.0 + sin(ang) * 4.0),
			"vel": Vector2(cos(ang) * spd, sin(ang) * spd * 0.65 - (46.0 if not mini_burst else 28.0)),
			"age": 0.0,
			"life": 1.6 + 0.7 * fmod(float(i) * 0.53, 1.0),
			"col": palette[i % palette.size()],
			"sz": 3.0 if (i % 3 != 0) else 2.0,
		})

	var stars: Array[Dictionary] = []
	for j: int in range(star_cnt):
		var spread_x: float = (float(j) - float(star_cnt - 1) * 0.5) * (6.0 if mini_burst else 9.0)
		stars.append({
			"pos": origin + Vector2(spread_x, -8.0 - fmod(float(j) * 7.0, 18.0)),
			"vy": -26.0 - 16.0 * fmod(float(j) * 0.41, 1.0),
			"phase": float(j) * 1.15,
			"age": 0.0,
			"life": 1.85 + 0.55 * fmod(float(j) * 0.29, 1.0),
			"radius": 4.2 if (j % 2 == 0) else 3.0,
		})

	var rings: Array[Dictionary] = []
	for k: int in range(ring_cnt):
		rings.append({
			"pos": origin + Vector2(0.0, -10.0),
			"delay": float(k) * 0.20,
			"age": 0.0,
			"life": 1.05,
			"max_r": (34.0 if mini_burst else (86.0 if grand else 68.0)) + float(k) * 14.0,
			"col": Color(1.0, 0.88, 0.40, 1.0) if (k % 2 == 0) else Color(0.76, 0.96, 1.0, 1.0),
		})

	_celebrations.append({
		"confetti": confetti,
		"stars": stars,
		"rings": rings,
	})


func _tick_celebrations(delta: float) -> void:
	var keep: Array[Dictionary] = []
	for cel: Dictionary in _celebrations:
		var alive: bool = false
		var confetti: Array = cel.get("confetti", []) as Array
		for c_raw: Variant in confetti:
			var c: Dictionary = c_raw as Dictionary
			var age: float = float(c.get("age", 0.0)) + delta
			c["age"] = age
			if age < float(c.get("life", 1.5)):
				alive = true
				var vel: Vector2 = c.get("vel", Vector2.ZERO) as Vector2
				vel.y += 95.0 * delta
				vel.x *= maxf(0.0, 1.0 - 1.1 * delta)
				c["vel"] = vel
				c["pos"] = (c.get("pos", Vector2.ZERO) as Vector2) + vel * delta

		var stars: Array = cel.get("stars", []) as Array
		for s_raw: Variant in stars:
			var s: Dictionary = s_raw as Dictionary
			var age: float = float(s.get("age", 0.0)) + delta
			s["age"] = age
			if age < float(s.get("life", 1.8)):
				alive = true
				var pos: Vector2 = s.get("pos", Vector2.ZERO) as Vector2
				var ph: float = float(s.get("phase", 0.0))
				pos.y += float(s.get("vy", -28.0)) * delta
				pos.x += sin(_clock * 4.0 + ph) * 10.0 * delta
				s["pos"] = pos

		var rings: Array = cel.get("rings", []) as Array
		for r_raw: Variant in rings:
			var r: Dictionary = r_raw as Dictionary
			var delay: float = float(r.get("delay", 0.0))
			if delay > 0.0:
				r["delay"] = maxf(0.0, delay - delta)
				alive = true
			else:
				var age: float = float(r.get("age", 0.0)) + delta
				r["age"] = age
				if age < float(r.get("life", 1.0)):
					alive = true

		if alive:
			keep.append(cel)
	_celebrations = keep


func _tick_heal_motes(delta: float) -> void:
	if _heal_motes.is_empty():
		return
	var keep: Array[Dictionary] = []
	for m: Dictionary in _heal_motes:
		var age: float = float(m.get("age", 0.0)) + delta
		m["age"] = age
		if age < float(m.get("life", 1.0)):
			var pos: Vector2 = m.get("pos", Vector2.ZERO) as Vector2
			var vel: Vector2 = m.get("vel", Vector2.ZERO) as Vector2
			m["pos"] = pos + vel * delta
			keep.append(m)
	_heal_motes = keep


# ==============================================================================
# TEXTURE LOADING
# ==============================================================================

func _ensure_prop_textures() -> void:
	if _tex_bakery_sign != null:
		return
	_tex_bakery_sign = load("res://assets/original/props/mw7_bakery_sign.png")
	_tex_lantern_post = load("res://assets/original/festivals/fest_lantern_post.png")
	_tex_treat_stall = load("res://assets/original/festivals/fest_treat_stall.png")
	_tex_garland_seg = load("res://assets/original/festivals/fest_garland_segment.png")
	_tex_flowerbed = load("res://assets/original/sandbox/yard_flowerbed.png")
	_tex_fountain = load("res://assets/original/yard/decor_village_fountain.png")
	_tex_rose_arch = load("res://assets/original/yard/decor_village_arch.png")
	_tex_statue = load("res://assets/original/yard/decor_village_statue.png")
	_tex_beehive = load("res://assets/original/props/mw7_beehive.png")
	_tex_pond_lotus = load("res://assets/original/props/mw7_pond_lotus.png")
	_tex_pond_lantern = load("res://assets/original/props/mw7_pond_lantern.png")


# ==============================================================================
# LAYERED RENDERING CALLBACKS
# ==============================================================================

func _draw_ground_layer(ci: CanvasItem) -> void:
	_ensure_prop_textures()
	# 1. Pond Lv 2+ water lilies, floating lanterns, shore sparkles & Lv 3 water ripples
	if _pond_lvl >= 2:
		var lotus_offsets: Array[Vector2] = [
			Vector2(-24.0, 20.0),
			Vector2(30.0, 20.0),
			Vector2(44.0, -8.0),
			Vector2(8.0, 32.0),
			Vector2(58.0, 12.0),
		]
		for i: int in range(lotus_offsets.size()):
			var bob: float = sin(_clock * 2.0 + float(i) * 1.25) * 1.1
			var lpos: Vector2 = POND_CENTER_POS + lotus_offsets[i] + Vector2(0.0, bob)
			ci.draw_arc(lpos + Vector2(0.0, 3.0), 8.5 + sin(_clock * 2.2 + float(i)) * 1.2, 0.0, TAU, 16, Color(0.76, 0.96, 1.0, 0.22), 1.0)
			if _tex_pond_lotus != null:
				ci.draw_texture_rect(_tex_pond_lotus, Rect2(lpos.x - 10.0, lpos.y - 9.0, 20.0, 16.0), false)

		var lantern_offsets: Array[Vector2] = [
			Vector2(-12.0, 34.0),
			Vector2(18.0, -20.0),
			Vector2(48.0, 24.0),
		]
		for j: int in range(lantern_offsets.size()):
			var drift_x: float = cos(_clock * 0.8 + float(j) * 1.7) * 2.4
			var drift_y: float = sin(_clock * 1.4 + float(j) * 1.4) * 1.4
			var fl: Vector2 = POND_CENTER_POS + lantern_offsets[j] + Vector2(drift_x, drift_y)
			var flick: float = 0.80 + 0.20 * sin(_clock * 4.2 + float(j) * 1.9)
			draw_oval(ci, fl + Vector2(0.0, 6.0), 8.0, 3.0, Color(1.0, 0.78, 0.34, 0.24 * flick))
			ci.draw_circle(fl + Vector2(0.0, -2.0), 9.0, Color(1.0, 0.84, 0.42, 0.16 * flick))
			if _tex_pond_lantern != null:
				ci.draw_texture_rect(_tex_pond_lantern, Rect2(fl.x - 8.0, fl.y - 11.0, 16.0, 18.0), false)

		for s: int in range(7):
			var t: float = fmod(_clock * 0.45 + float(s) / 7.0, 1.0)
			var anchor: Vector2 = POND_SHORE_POS if (s < 3) else POND_CENTER_POS
			var ang: float = float(s) * 2.1 + _clock * 0.4
			var sp_pos: Vector2 = anchor + Vector2(cos(ang) * 24.0, sin(ang) * 12.0 - t * 22.0)
			var a: float = sin(t * PI) * 0.78
			var col: Color = Color(0.68, 0.98, 1.0, a) if (s % 2 == 0) else Color(1.0, 0.92, 0.56, a)
			draw_star4(ci, sp_pos, 2.4, col)

		if _pond_lvl >= 3:
			for r_idx: int in range(3):
				var rt: float = fmod(_clock * 0.55 + float(r_idx) / 3.0, 1.0)
				var rx: float = 20.0 + rt * 28.0
				var ry: float = 10.0 + rt * 13.0
				var ra: float = (1.0 - rt) * 0.44
				draw_oval_outline(ci, POND_CENTER_POS + Vector2(0.0, 6.0), rx, ry, Color(0.76, 0.97, 1.0, ra), 1.3)

	# 2. Greenhouse Lv 3 flat flowerbeds (always z_index = -1 below player)
	if _greenhouse_lvl >= 3 and _tex_flowerbed != null:
		ci.draw_texture_rect(_tex_flowerbed, Rect2(GREENHOUSE_POS.x - 74.0, GREENHOUSE_POS.y + 6.0, 32.0, 24.0), false)
		ci.draw_texture_rect(_tex_flowerbed, Rect2(GREENHOUSE_POS.x + 42.0, GREENHOUSE_POS.y + 6.0, 32.0, 24.0), false)

	# 3. Plaza Lv 2+ flat wildflower planters (always z_index = -1 below player)
	if _plaza_lvl >= 2 and _tex_flowerbed != null:
		for off: Vector2 in PLAZA_PLANTER_OFFSETS:
			var fp: Vector2 = PLAZA_POS + off
			ci.draw_texture_rect(_tex_flowerbed, Rect2(fp.x - 15.0, fp.y - 18.0, 30.0, 22.0), false)

	# 4. Plaza Lv 3 soft Warm Dome ground radiance beneath Guardian Statue
	if _plaza_lvl >= 3:
		var breath: float = 0.80 + 0.20 * sin(_clock * 1.9)
		var dome_center: Vector2 = PLAZA_POS + PLAZA_STATUE_OFFSET + Vector2(0.0, -18.0)
		ci.draw_circle(dome_center, 66.0, Color(1.0, 0.88, 0.44, 0.045 * breath))
		ci.draw_circle(dome_center, 44.0, Color(1.0, 0.92, 0.54, 0.065 * breath))


func _draw_plaza_garlands(ci: CanvasItem) -> void:
	if _plaza_lvl < 2:
		return
	_ensure_prop_textures()
	if _tex_garland_seg == null or PLAZA_POST_OFFSETS.size() < 2:
		return
	for seg: int in range(PLAZA_POST_OFFSETS.size() - 1):
		var a: Vector2 = PLAZA_POS + PLAZA_POST_OFFSETS[seg] + Vector2(0.0, -34.0)
		var b: Vector2 = PLAZA_POS + PLAZA_POST_OFFSETS[seg + 1] + Vector2(0.0, -34.0)
		var mid: Vector2 = (a + b) * 0.5
		var span: float = maxf(34.0, a.distance_to(b))
		ci.draw_texture_rect(_tex_garland_seg, Rect2(mid.x - span * 0.5, mid.y - 6.0, span, 22.0), false)


func _draw_vertical_prop(ci: CanvasItem, prop_kind: String, phase_seed: float, size_override: Vector2) -> void:
	_ensure_prop_textures()
	match prop_kind:
		"bakery_sign_steam":
			# Warm curling chimney steam puffs rising from bakery chimney
			var chimney_top := Vector2(18.0, -92.0)
			for i: int in range(6):
				var t: float = fmod(_clock * 0.42 + float(i) / 6.0, 1.0)
				var puff_pos: Vector2 = chimney_top + Vector2(
					sin(t * 7.5 + float(i) * 1.1) * (4.0 + t * 8.0) + t * 5.0,
					-t * 34.0
				)
				var rad: float = 2.4 + t * 4.0
				var alpha: float = sin(t * PI) * 0.48
				ci.draw_circle(puff_pos, rad, Color(1.0, 0.96, 0.88, alpha))
			# Carved oak hanging pie sign swaying gently beside bakery entrance
			if _tex_bakery_sign != null:
				var sign_sway: float = sin(_clock * 2.1) * 0.9
				ci.draw_texture_rect(_tex_bakery_sign, Rect2(-44.0 + sign_sway, -46.0, 28.0, 25.0), false)

		"lantern_post":
			if _tex_lantern_post != null:
				var sz: Vector2 = size_override if size_override != Vector2.ZERO else Vector2(32.0, 44.0)
				var pulse: float = 0.80 + 0.20 * sin(_clock * 3.4 + phase_seed)
				ci.draw_circle(Vector2(0.0, -sz.y * 0.64), 16.0, Color(1.0, 0.84, 0.40, 0.14 * pulse))
				ci.draw_texture_rect(_tex_lantern_post, Rect2(-sz.x * 0.5, -sz.y + 2.0, sz.x, sz.y), false)

		"bakery_treat_stall":
			if _tex_treat_stall != null:
				draw_oval(ci, Vector2(0.0, 2.0), 22.0, 6.5, Color(0.08, 0.05, 0.02, 0.24))
				ci.draw_texture_rect(_tex_treat_stall, Rect2(-24.0, -36.0, 48.0, 42.0), false)
				var gl_a: float = 0.55 + 0.45 * sin(_clock * 3.4)
				draw_star4(ci, Vector2(-6.0, -28.0), 2.8, Color(1.0, 0.95, 0.64, gl_a))
				draw_star4(ci, Vector2(10.0, -22.0), 2.2, Color(1.0, 0.92, 0.56, 1.0 - gl_a * 0.4))

		"crystal_fountain":
			var pulse: float = 0.78 + 0.22 * sin(_clock * 3.0)
			ci.draw_circle(Vector2(0.0, -14.0), 28.0, Color(0.56, 0.94, 1.0, 0.16 * pulse))
			if _tex_fountain != null:
				ci.draw_texture_rect(_tex_fountain, Rect2(-28.0, -36.0, 56.0, 50.0), false)
			var rainbow_cols: Array[Color] = [Color("#86f6ff"), Color("#ffe678"), Color("#ffa8ce"), Color("#a6f8bc")]
			for drop_i: int in range(8):
				var u: float = fmod(_clock * 1.25 + float(drop_i) / 8.0, 1.0)
				var sgn: float = -1.0 if drop_i % 2 == 0 else 1.0
				var span: float = 10.0 + float(drop_i % 3) * 4.0
				var dp := Vector2(sgn * span * u, -30.0 - sin(u * PI) * 10.0 + u * 24.0)
				ci.draw_circle(dp, 1.6, rainbow_cols[drop_i % rainbow_cols.size()])
			draw_star4(ci, Vector2(0.0, -34.0 + sin(_clock * 3.2) * 1.2), 3.6, Color(1.0, 0.98, 0.86, 0.92))

		"beehive":
			if _tex_beehive != null:
				ci.draw_texture_rect(_tex_beehive, Rect2(-15.0, -30.0, 30.0, 34.0), false)
			for bee_i: int in range(4):
				var t_b: float = _clock * (2.1 + float(bee_i) * 0.28) + float(bee_i) * 1.6
				var bx: float = cos(t_b) * (15.0 + float(bee_i % 2) * 7.0)
				var by: float = -16.0 + sin(t_b * 2.0) * 5.0 - sin(t_b) * 3.5
				var wing_flap: float = 1.0 if (int(floor(_clock * 22.0 + float(bee_i))) % 2 == 0) else 0.0
				draw_px(ci, bx - 1.0, by - 2.5 - wing_flap, 2.0, 1.5, Color(0.92, 0.98, 1.0, 0.85))
				draw_px(ci, bx - 1.5, by - 1.0, 3.5, 2.0, Color("#ffd838"))
				draw_px(ci, bx - 0.5, by - 1.0, 1.0, 2.0, Color("#24180c"))

		"guardian_statue":
			var breath: float = 0.80 + 0.20 * sin(_clock * 1.9)
			ci.draw_arc(Vector2(0.0, -6.0), 58.0, PI + 0.12, TAU - 0.12, 24, Color(1.0, 0.90, 0.52, 0.20 * breath), 1.2)
			draw_oval(ci, Vector2(0.0, 3.0), 17.0, 5.5, Color(0.10, 0.06, 0.02, 0.28))
			if _tex_statue != null:
				ci.draw_texture_rect(_tex_statue, Rect2(-19.0, -42.0, 38.0, 44.0), false)
			var crown_gl := Vector2(0.0, -42.0 + sin(_clock * 2.8) * 1.2)
			ci.draw_circle(crown_gl, 8.0, Color(1.0, 0.90, 0.40, 0.20 * breath))
			draw_star4(ci, crown_gl, 3.8, Color(1.0, 0.94, 0.52, 0.92))
			draw_star4(ci, crown_gl, 1.8, Color(1.0, 1.0, 0.92, 0.98))
			for m_i: int in range(7):
				var t: float = fmod(_clock * 0.26 + float(m_i) / 7.0, 1.0)
				var mx: float = sin(float(m_i) * 2.3 + _clock * 0.7) * 42.0
				var my: float = 4.0 - t * 56.0
				var ma: float = sin(t * PI) * 0.78
				var rad: float = 2.4 if (m_i % 2 == 0) else 1.7
				draw_star4(ci, Vector2(mx, my), rad, Color(1.0, 0.92, 0.52, ma))


# ------------------------------------------------------------------------------
# CELEBRATION & HEAL FX DRAWING
# ------------------------------------------------------------------------------

func _draw_heal_motes(ci: CanvasItem) -> void:
	for m: Dictionary in _heal_motes:
		var age: float = float(m.get("age", 0.0))
		var life: float = maxf(0.1, float(m.get("life", 1.0)))
		var alpha: float = sin((age / life) * PI)
		var col: Color = m.get("col", Color.WHITE) as Color
		col.a = alpha
		draw_star4(ci, m.get("pos", Vector2.ZERO) as Vector2, 2.8, col)


func _draw_celebrations(ci: CanvasItem) -> void:
	for cel: Dictionary in _celebrations:
		var rings: Array = cel.get("rings", []) as Array
		for r_raw: Variant in rings:
			var r: Dictionary = r_raw as Dictionary
			if float(r.get("delay", 0.0)) > 0.0:
				continue
			var t: float = clampf(float(r.get("age", 0.0)) / maxf(0.1, float(r.get("life", 1.0))), 0.0, 1.0)
			var ease_t: float = 1.0 - pow(1.0 - t, 2.0)
			var rad: float = 8.0 + ease_t * float(r.get("max_r", 64.0))
			var col: Color = r.get("col", Color(1.0, 0.88, 0.42, 1.0)) as Color
			col.a = (1.0 - t) * 0.78
			ci.draw_arc(r.get("pos", Vector2.ZERO) as Vector2, rad, 0.0, TAU, 28, col, 2.4 * (1.0 - t * 0.5))

		var confetti: Array = cel.get("confetti", []) as Array
		for c_raw: Variant in confetti:
			var c: Dictionary = c_raw as Dictionary
			var age: float = float(c.get("age", 0.0))
			var life: float = maxf(0.1, float(c.get("life", 1.5)))
			if age >= life:
				continue
			var pos: Vector2 = c.get("pos", Vector2.ZERO) as Vector2
			var col: Color = c.get("col", Color.GOLD) as Color
			col.a = clampf((1.0 - age / life) * 1.4, 0.0, 1.0)
			var sz: float = float(c.get("sz", 3.0))
			var flip_h: float = maxf(1.0, absf(cos(age * 10.0 + pos.x * 0.1)) * sz)
			ci.draw_rect(Rect2(roundf(pos.x), roundf(pos.y), sz, flip_h), col)

		var stars: Array = cel.get("stars", []) as Array
		for s_raw: Variant in stars:
			var s: Dictionary = s_raw as Dictionary
			var age: float = float(s.get("age", 0.0))
			var life: float = maxf(0.1, float(s.get("life", 1.8)))
			if age >= life:
				continue
			var t: float = age / life
			var alpha: float = sin(t * PI)
			var pos: Vector2 = s.get("pos", Vector2.ZERO) as Vector2
			var rad: float = float(s.get("radius", 3.6)) * (0.75 + 0.35 * sin(_clock * 8.0 + float(s.get("phase", 0.0))))
			draw_star4(ci, pos, rad, Color(1.0, 0.90, 0.38, alpha))
			draw_star4(ci, pos, rad * 0.48, Color(1.0, 0.99, 0.88, alpha))
