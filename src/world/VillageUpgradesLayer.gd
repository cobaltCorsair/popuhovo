class_name VillageUpgradesLayer
extends Node2D

## Persistent 16-bit pixel-art world evolution for Popuhovo Village landmarks,
## interactive Morning Fair Stall & Village Upgrade Blueprint Board props,
## passive Magic Pond restorative aura (Lv 2+), and upgrade celebration FX.

const BAKERY_POS := Vector2(980.0, 434.0)
const POND_SHORE_POS := Vector2(1318.0, 586.0)
const POND_CENTER_POS := Vector2(1375.0, 535.0)
const GREENHOUSE_POS := Vector2(690.0, 960.0)
const PLAZA_POS := Vector2(786.0, 510.0)

const FAIR_STALL_POS := Vector2(1028.0, 424.0)
const UPGRADE_BOARD_POS := Vector2(842.0, 542.0)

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

## Active celebration bursts: each item is a Dictionary with {pos, confetti, stars, rings}
var _celebrations: Array[Dictionary] = []
## Gentle floating water-heal sparkles spawned near player when Pond Lv 2+ heals
var _heal_motes: Array[Dictionary] = []


# ==============================================================================
# INTERACTIVE WORLD PROPS
# ==============================================================================

class FairStallInteractable extends Node2D:
	var _clock: float = 0.0
	var bakery_level: int = 1

	func _init() -> void:
		name = "FairStallProp"
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _ready() -> void:
		var area := Area2D.new()
		area.name = "InteractArea"
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 28.0
		col.shape = shape
		col.position = Vector2(0.0, -6.0)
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
		# Soft ground shadow
		_draw_oval(Vector2(0.0, 2.0), 22.0, 6.5, Color(0.08, 0.05, 0.02, 0.28))

		# Carved wooden back posts
		_px(-18.0, -34.0, 3.0, 34.0, Color("#4a2812"))
		_px(-17.0, -34.0, 1.0, 34.0, Color("#734222"))
		_px(15.0, -34.0, 3.0, 34.0, Color("#4a2812"))
		_px(16.0, -34.0, 1.0, 34.0, Color("#734222"))

		# Wooden counter body
		_px(-19.0, -16.0, 38.0, 16.0, Color("#563016"))
		_px(-18.0, -15.0, 36.0, 14.0, Color("#854f27"))
		# Vertical plank seams
		for sx: int in [-12, -6, 0, 6, 12]:
			_px(float(sx), -14.0, 1.0, 12.0, Color("#5e3418"))
		# Counter tabletop with sunlit bevel
		_px(-21.0, -18.0, 42.0, 4.0, Color("#4a2812"))
		_px(-20.0, -17.0, 40.0, 2.0, Color("#b97a40"))
		# Cute golden heart-berry badge on front apron
		_px(-5.0, -11.0, 10.0, 7.0, Color("#f7ecd2"))
		_px(-4.0, -10.0, 8.0, 5.0, Color("#df8f3c"))
		_px(-2.0, -9.0, 4.0, 3.0, Color("#ffe884"))

		# Cozy fair goods displayed on counter: mini berry pie, jam jar, rainbow buttons dish
		# Mini berry pie (left)
		_px(-15.0, -21.0, 9.0, 3.0, Color("#c97e36"))
		_px(-14.0, -22.0, 7.0, 2.0, Color("#e8a44c"))
		_px(-13.0, -22.0, 5.0, 1.0, Color("#d43c62"))
		# Honey/jam jar (center)
		_px(-3.0, -23.0, 5.0, 5.0, Color("#f4c44e"))
		_px(-2.0, -22.0, 2.0, 2.0, Color("#fff2b2"))
		_px(-3.0, -24.0, 5.0, 2.0, Color("#d94b68"))
		# Warm bun & berry cup (right)
		_px(6.0, -22.0, 7.0, 4.0, Color("#d98b3e"))
		_px(7.0, -23.0, 5.0, 2.0, Color("#f3ba66"))
		_px(13.0, -20.0, 4.0, 2.0, Color("#88d8ff"))

		# Animated waving striped canopy awning (berry crimson & cream)
		var wave_a: float = roundf(sin(_clock * 3.0) * 0.9)
		var wave_b: float = roundf(sin(_clock * 3.0 + 1.4) * 0.9)
		_px(-22.0, -39.0, 44.0, 2.0, Color("#4a2414"))
		for i: int in range(8):
			var sx: float = -21.0 + float(i) * 5.25
			var is_berry: bool = (i % 2 == 0)
			var top_col: Color = Color("#d8435e") if is_berry else Color("#fff4dc")
			var shade_col: Color = Color("#a82c46") if is_berry else Color("#e6cfa8")
			var scallop_y: float = wave_a if is_berry else wave_b
			_px(sx, -37.0, 5.5, 8.0, top_col)
			_px(sx, -29.0, 5.5, 3.0 + scallop_y, shade_col)
		# Golden trim border along roof ridge
		_px(-21.0, -38.0, 42.0, 1.5, Color("#f8d664"))

		# Hanging little fair pennant on right post
		var sway: float = sin(_clock * 3.6) * 1.4
		draw_line(Vector2(17.0, -32.0), Vector2(22.0 + sway, -28.0), Color("#f6cf54"), 1.5)
		draw_colored_polygon(
			PackedVector2Array([
				Vector2(17.0, -32.0),
				Vector2(23.0 + sway, -30.0),
				Vector2(17.0, -26.0),
			]),
			Color("#ff8aa6")
		)

		# Extra golden crown finial if Bakery reached Lv 3!
		if bakery_level >= 3:
			_px(-4.0, -43.0, 8.0, 4.0, Color("#f6c945"))
			_px(-4.0, -45.0, 2.0, 2.0, Color("#fff09c"))
			_px(-1.0, -46.0, 2.0, 3.0, Color("#fff09c"))
			_px(2.0, -45.0, 2.0, 2.0, Color("#fff09c"))

		# Soft inviting shimmer sparkle above awning
		var pulse: float = 0.55 + 0.45 * sin(_clock * 3.2)
		var sp_y: float = -44.0 - (4.0 if bakery_level >= 3 else 0.0) + sin(_clock * 2.4) * 1.5
		_draw_star4(Vector2(0.0, sp_y), 3.2, Color(1.0, 0.90, 0.44, pulse))

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(roundf(x), roundf(y), w, h), col)

	func _draw_oval(center: Vector2, rx: float, ry: float, col: Color) -> void:
		var pts := PackedVector2Array()
		for i: int in range(16):
			var a: float = float(i) * TAU / 16.0
			pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
		draw_colored_polygon(pts, col)

	func _draw_star4(center: Vector2, r: float, col: Color) -> void:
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
		draw_colored_polygon(pts, col)


class UpgradeBoardInteractable extends Node2D:
	var _clock: float = 0.0
	var has_available_upgrade: bool = false

	func _init() -> void:
		name = "UpgradeBoardProp"
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _ready() -> void:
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
		return "[E] Улучшить здания Попухово"

	func interact(player: Node) -> void:
		if player != null and player.has_method("play_interaction_emote"):
			player.call("play_interaction_emote", "study", 0.55, global_position)
		AudioSystem.play_ui_click()
		EventBus.village_upgrades_requested.emit()

	func _draw() -> void:
		# Soft ground shadow
		_draw_oval(Vector2(0.0, 2.0), 17.0, 5.5, Color(0.08, 0.05, 0.02, 0.28))

		# Carved wooden A-frame easel legs
		draw_line(Vector2(-11.0, 1.0), Vector2(-3.0, -34.0), Color("#4a2812"), 3.5)
		draw_line(Vector2(11.0, 1.0), Vector2(3.0, -34.0), Color("#4a2812"), 3.5)
		draw_line(Vector2(-10.0, 0.0), Vector2(-2.5, -33.0), Color("#7d4a23"), 1.8)
		draw_line(Vector2(10.0, 0.0), Vector2(2.5, -33.0), Color("#7d4a23"), 1.8)
		# Center back brace
		_px(-1.0, -28.0, 2.0, 25.0, Color("#3f210e"))

		# Ornate carved walnut board frame
		_px(-15.0, -34.0, 30.0, 23.0, Color("#4a2812"))
		_px(-14.0, -33.0, 28.0, 21.0, Color("#7e4a22"))
		_px(-13.0, -32.0, 26.0, 19.0, Color("#9c6230"))

		# Royal blueprint parchment pinned inside frame
		_px(-11.0, -30.0, 22.0, 15.0, Color("#244b7c"))
		_px(-10.0, -29.0, 20.0, 13.0, Color("#2f619c"))
		# Blueprint grid hairlines
		_px(-10.0, -25.0, 20.0, 1.0, Color(0.62, 0.84, 1.0, 0.28))
		_px(-10.0, -20.0, 20.0, 1.0, Color(0.62, 0.84, 1.0, 0.28))
		_px(-3.0, -29.0, 1.0, 13.0, Color(0.62, 0.84, 1.0, 0.28))
		_px(4.0, -29.0, 1.0, 13.0, Color(0.62, 0.84, 1.0, 0.28))

		# Miniature golden house & fountain schematic on blueprint
		_px(-8.0, -24.0, 6.0, 5.0, Color("#f8df86"))
		draw_line(Vector2(-9.0, -24.0), Vector2(-5.0, -28.0), Color("#ffe99a"), 1.4)
		draw_line(Vector2(-5.0, -28.0), Vector2(-1.0, -24.0), Color("#ffe99a"), 1.4)
		_px(1.0, -22.0, 7.0, 3.0, Color("#8ce8ff"))
		_px(4.0, -26.0, 1.5, 4.0, Color("#fff2b4"))
		_px(2.0, -27.0, 5.0, 1.0, Color("#b6f4ff"))

		# Brass corner tacks
		for pt: Vector2 in [
			Vector2(-10.5, -29.5), Vector2(9.5, -29.5),
			Vector2(-10.5, -17.0), Vector2(9.5, -17.0),
		]:
			_px(pt.x, pt.y, 1.5, 1.5, Color("#ffd966"))

		# Easel ledge holding drafting ruler & tiny golden inkpot
		_px(-16.0, -12.0, 32.0, 3.0, Color("#4a2812"))
		_px(-15.0, -11.5, 30.0, 1.5, Color("#b5763b"))
		_px(-11.0, -13.5, 11.0, 2.0, Color("#f2d085"))
		_px(6.0, -15.0, 4.0, 3.5, Color("#2f3e6e"))
		_px(7.0, -16.0, 2.0, 1.5, Color("#ffd860"))

		# Carved golden crest cap at top of easel
		_px(-5.0, -37.0, 10.0, 3.0, Color("#b87a28"))
		_px(-3.0, -38.5, 6.0, 2.5, Color("#f8d65c"))

		# Pulsing golden indicator star when any village upgrade is affordable!
		if has_available_upgrade:
			var pulse: float = 0.65 + 0.35 * sin(_clock * 4.5)
			var sy: float = -44.0 + sin(_clock * 3.0) * 2.0
			draw_circle(Vector2(0.0, sy), 6.5, Color(1.0, 0.86, 0.30, 0.25 * pulse))
			_draw_star4(Vector2(0.0, sy), 4.4, Color(1.0, 0.92, 0.44, 0.96))
			_draw_star4(Vector2(0.0, sy), 2.1, Color(1.0, 0.99, 0.88, 0.98))

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(roundf(x), roundf(y), w, h), col)

	func _draw_oval(center: Vector2, rx: float, ry: float, col: Color) -> void:
		var pts := PackedVector2Array()
		for i: int in range(16):
			var a: float = float(i) * TAU / 16.0
			pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
		draw_colored_polygon(pts, col)

	func _draw_star4(center: Vector2, r: float, col: Color) -> void:
		var inner: float = r * 0.38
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
		draw_colored_polygon(pts, col)


# ==============================================================================
# LIFECYCLE
# ==============================================================================

func _init() -> void:
	name = "VillageUpgradesLayer"
	z_index = 22
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _ready() -> void:
	z_index = 22
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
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


func _spawn_interactive_props() -> void:
	if _fair_stall == null or not is_instance_valid(_fair_stall):
		_fair_stall = FairStallInteractable.new()
		_fair_stall.position = FAIR_STALL_POS
		add_child(_fair_stall)
	if _upgrade_board == null or not is_instance_valid(_upgrade_board):
		_upgrade_board = UpgradeBoardInteractable.new()
		_upgrade_board.position = UPGRADE_BOARD_POS
		add_child(_upgrade_board)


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
	_sync_board_alert()
	queue_redraw()


func get_landmark_position(building_id: String) -> Vector2:
	match building_id:
		"bakery":
			return BAKERY_POS
		"pond":
			return POND_CENTER_POS
		"greenhouse":
			return GREENHOUSE_POS
		"plaza":
			return PLAZA_POS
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
			"pos": PLAZA_POS + Vector2(0.0, 10.0),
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


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_clock += delta
	_tick_pond_aura(delta)
	_tick_celebrations(delta)
	_tick_heal_motes(delta)
	queue_redraw()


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
# MASTER RENDERING
# ==============================================================================

func _draw() -> void:
	if _bakery_lvl >= 2:
		_draw_bakery_upgrades()
	if _pond_lvl >= 2:
		_draw_pond_upgrades()
	if _greenhouse_lvl >= 2:
		_draw_greenhouse_upgrades()
	if _plaza_lvl >= 2:
		_draw_plaza_upgrades()
	_draw_heal_motes()
	_draw_celebrations()


# ------------------------------------------------------------------------------
# 1. BAKERY UPGRADES (Vector2(980, 434))
# ------------------------------------------------------------------------------

func _draw_bakery_upgrades() -> void:
	var base: Vector2 = BAKERY_POS

	# Lv 2+: Warm curling chimney steam puffs rising from bakery chimney
	var chimney_top: Vector2 = base + Vector2(18.0, -90.0)
	for i: int in range(6):
		var t: float = fmod(_clock * 0.42 + float(i) / 6.0, 1.0)
		var puff_pos: Vector2 = chimney_top + Vector2(
			sin(t * 7.5 + float(i) * 1.1) * (4.0 + t * 8.0) + t * 5.0,
			-t * 34.0
		)
		var rad: float = 2.6 + t * 4.4
		var alpha: float = sin(t * PI) * 0.52
		draw_circle(puff_pos, rad, Color(1.0, 0.96, 0.88, alpha))
		draw_circle(puff_pos + Vector2(-1.0, -1.0), rad * 0.55, Color(1.0, 0.99, 0.94, alpha * 0.8))

	# Lv 2+: Carved golden pastry sign hanging beside doorway
	var sign_pivot: Vector2 = base + Vector2(-38.0, -34.0)
	var sign_sway: float = sin(_clock * 2.1) * 1.2
	# Wrought-iron bracket
	_px(sign_pivot.x - 1.0, sign_pivot.y - 4.0, 3.0, 12.0, Color("#3a281d"))
	_px(sign_pivot.x, sign_pivot.y - 2.0, 18.0, 2.0, Color("#3a281d"))
	_px(sign_pivot.x + 15.0, sign_pivot.y - 4.0, 2.0, 2.0, Color("#f2c84b"))
	# Hanging chains
	draw_line(sign_pivot + Vector2(4.0, 0.0), sign_pivot + Vector2(4.0 + sign_sway * 0.5, 5.0), Color("#634730"), 1.0)
	draw_line(sign_pivot + Vector2(14.0, 0.0), sign_pivot + Vector2(14.0 + sign_sway * 0.5, 5.0), Color("#634730"), 1.0)
	# Carved golden plaque with miniature pixel pie icon
	var px_x: float = sign_pivot.x + 1.0 + sign_sway
	var px_y: float = sign_pivot.y + 5.0
	_px(px_x - 1.0, px_y - 1.0, 18.0, 13.0, Color("#6b3f14"))
	_px(px_x, px_y, 16.0, 11.0, Color("#f4c443"))
	_px(px_x + 1.0, px_y + 1.0, 14.0, 9.0, Color("#6d3a1a"))
	# Mini pie glyph inside golden sign
	_px(px_x + 4.0, px_y + 5.0, 8.0, 3.0, Color("#e8a244"))
	_px(px_x + 5.0, px_y + 4.0, 6.0, 2.0, Color("#df4464"))
	_px(px_x + 6.0, px_y + 2.0, 1.0, 2.0, Color(1.0, 0.96, 0.84, 0.85))
	_px(px_x + 9.0, px_y + 2.0, 1.0, 2.0, Color(1.0, 0.96, 0.84, 0.85))

	# Lv 2+: 2 cozy amber entrance lanterns flanking doorway
	for side: float in [-24.0, 24.0]:
		var lpos: Vector2 = base + Vector2(side, -16.0)
		var pulse: float = 0.78 + 0.22 * sin(_clock * 4.0 + side)
		# Glow halo
		draw_circle(lpos + Vector2(0.0, 2.0), 11.0, Color(1.0, 0.78, 0.30, 0.16 * pulse))
		draw_circle(lpos + Vector2(0.0, 2.0), 6.0, Color(1.0, 0.88, 0.48, 0.26 * pulse))
		# Lantern post & housing
		_px(lpos.x - 1.0, lpos.y + 6.0, 2.0, 12.0, Color("#4a2812"))
		_px(lpos.x - 3.0, lpos.y - 3.0, 6.0, 2.0, Color("#3a2214"))
		_px(lpos.x - 2.5, lpos.y - 1.0, 5.0, 6.0, Color("#ffbe42"))
		_px(lpos.x - 1.5, lpos.y, 3.0, 4.0, Color("#fff3b8"))
		_px(lpos.x - 3.0, lpos.y + 5.0, 6.0, 1.5, Color("#3a2214"))

	# Lv 3: Ornate striped Royal Pastry Showcase awning + glowing pixel pies shelf + golden shimmering bell!
	if _bakery_lvl >= 3:
		# Scalloped royal doorway awning over bakery entrance
		var awn_top: Vector2 = base + Vector2(-18.0, -39.0)
		_px(awn_top.x - 1.0, awn_top.y - 1.0, 38.0, 2.0, Color("#f7d054"))
		for i: int in range(6):
			var sx: float = awn_top.x + float(i) * 6.0
			var col_main: Color = Color("#c83755") if (i % 2 == 0) else Color("#fff4db")
			var col_edge: Color = Color("#94223a") if (i % 2 == 0) else Color("#e3cba2")
			_px(sx, awn_top.y + 1.0, 6.0, 6.0, col_main)
			_px(sx, awn_top.y + 7.0, 6.0, 2.0, col_edge)

		# Royal Pastry Showcase wooden shelf beside doorway (left foreground edge)
		var sh: Vector2 = base + Vector2(-36.0, 12.0)
		_draw_oval(sh + Vector2(0.0, 2.0), 18.0, 5.0, Color(0.08, 0.05, 0.02, 0.24))
		# Striped mini showcase canopy
		_px(sh.x - 15.0, sh.y - 25.0, 2.0, 25.0, Color("#5a3216"))
		_px(sh.x + 13.0, sh.y - 25.0, 2.0, 25.0, Color("#5a3216"))
		for i: int in range(6):
			var sx: float = sh.x - 16.0 + float(i) * 5.3
			var sc: Color = Color("#d8435e") if (i % 2 == 0) else Color("#fff5de")
			_px(sx, sh.y - 28.0, 5.5, 5.0, sc)
		_px(sh.x - 16.0, sh.y - 29.0, 32.0, 1.5, Color("#ffd859"))
		# Oak shelf & glass display hood
		_px(sh.x - 15.0, sh.y - 11.0, 30.0, 11.0, Color("#6b3c1c"))
		_px(sh.x - 14.0, sh.y - 10.0, 28.0, 9.0, Color("#965b2d"))
		_px(sh.x - 16.0, sh.y - 13.0, 32.0, 3.0, Color("#c88948"))
		# Glass sheen behind glowing pies
		draw_rect(Rect2(sh.x - 13.0, sh.y - 21.0, 26.0, 8.0), Color(0.95, 0.98, 1.0, 0.24))
		# 3 glowing miniature pixel pies on the wooden shelf
		var pie_glow: float = 0.65 + 0.35 * sin(_clock * 3.5)
		for idx: int in range(3):
			var px_o: float = sh.x - 10.0 + float(idx) * 8.0
			var fill_col: Color = Color("#e03e66") if idx == 0 else (Color("#5e64d6") if idx == 1 else Color("#f2a832"))
			draw_circle(Vector2(px_o + 3.0, sh.y - 15.0), 5.0, Color(1.0, 0.88, 0.44, 0.24 * pie_glow))
			_px(px_o, sh.y - 15.5, 6.0, 2.5, Color("#d48a3a"))
			_px(px_o + 1.0, sh.y - 17.0, 4.0, 2.0, fill_col)
			_px(px_o + 2.0, sh.y - 17.5, 2.0, 1.0, Color("#fff3c4"))

		# Golden shimmering bell hanging at right eave
		var bell_pos: Vector2 = base + Vector2(26.0, -35.0)
		var b_sway: float = sin(_clock * 3.1) * 1.4
		draw_circle(bell_pos + Vector2(b_sway, 4.0), 9.0, Color(1.0, 0.88, 0.36, 0.22 + 0.14 * sin(_clock * 4.5)))
		_px(bell_pos.x - 1.0, bell_pos.y - 3.0, 2.0, 4.0, Color("#563218"))
		_px(bell_pos.x - 3.0 + b_sway, bell_pos.y + 1.0, 6.0, 5.0, Color("#f2bc38"))
		_px(bell_pos.x - 4.0 + b_sway, bell_pos.y + 5.0, 8.0, 2.5, Color("#ffd859"))
		_px(bell_pos.x - 1.5 + b_sway, bell_pos.y + 2.0, 2.0, 3.0, Color("#fff8cc"))
		_px(bell_pos.x - 1.0 + b_sway * 1.3, bell_pos.y + 7.5, 2.0, 2.0, Color("#b87a1c"))
		# Tiny twinkle beside bell
		var gl_a: float = maxf(0.0, sin(_clock * 4.8))
		_draw_star4(bell_pos + Vector2(6.0 + b_sway, 0.0), 2.8, Color(1.0, 0.96, 0.68, gl_a))


# ------------------------------------------------------------------------------
# 2. MAGIC POND UPGRADES (Shore (1318, 586) & Center (1375, 535))
# ------------------------------------------------------------------------------

func _draw_pond_upgrades() -> void:
	# Lv 2+: Gently bobbing glowing pink-and-cream water lilies / lotuses on the pond
	var lotus_offsets: Array[Vector2] = [
		Vector2(-32.0, 18.0),
		Vector2(28.0, 22.0),
		Vector2(-24.0, -20.0),
		Vector2(44.0, -14.0),
		Vector2(6.0, 34.0),
		Vector2(62.0, 12.0),
	]
	for i: int in range(lotus_offsets.size()):
		var bob: float = sin(_clock * 2.0 + float(i) * 1.25) * 1.4
		var lpos: Vector2 = POND_CENTER_POS + lotus_offsets[i] + Vector2(0.0, bob)
		var glow_a: float = 0.24 + 0.14 * sin(_clock * 2.8 + float(i))
		# Soft water ripple
		draw_arc(lpos + Vector2(0.0, 2.0), 9.0 + sin(_clock * 2.2 + float(i)) * 1.5, 0.0, TAU, 16, Color(0.76, 0.96, 1.0, 0.25), 1.0)
		# Emerald lily pad
		_draw_oval(lpos + Vector2(0.0, 1.5), 7.5, 4.2, Color("#2f7e4a"))
		_draw_oval(lpos + Vector2(-1.0, 1.0), 6.2, 3.2, Color("#49a864"))
		# Soft rose-cream lotus aura
		draw_circle(lpos + Vector2(0.0, -1.5), 8.5, Color(1.0, 0.78, 0.88, glow_a))
		# Layered pink-and-cream lotus petals
		_px(lpos.x - 4.0, lpos.y - 2.0, 8.0, 3.0, Color("#f792b2"))
		_px(lpos.x - 3.0, lpos.y - 4.0, 6.0, 3.0, Color("#ffd4e3"))
		_px(lpos.x - 2.0, lpos.y - 5.0, 4.0, 3.0, Color("#fff7e8"))
		_px(lpos.x - 1.0, lpos.y - 3.5, 2.0, 2.0, Color("#ffde62"))

	# Lv 2+: Floating amber paper lanterns drifting gently on the pond
	var lantern_offsets: Array[Vector2] = [
		Vector2(-44.0, 4.0),
		Vector2(18.0, -24.0),
		Vector2(54.0, 26.0),
		Vector2(-12.0, 38.0),
	]
	for j: int in range(lantern_offsets.size()):
		var drift_x: float = cos(_clock * 0.9 + float(j) * 1.7) * 3.0
		var drift_y: float = sin(_clock * 1.5 + float(j) * 1.4) * 1.8
		var fl: Vector2 = POND_CENTER_POS + lantern_offsets[j] + Vector2(drift_x, drift_y)
		var flick: float = 0.80 + 0.20 * sin(_clock * 4.2 + float(j) * 1.9)
		# Warm reflection on water
		_draw_oval(fl + Vector2(0.0, 4.5), 7.5, 3.0, Color(1.0, 0.76, 0.30, 0.28 * flick))
		draw_circle(fl + Vector2(0.0, -3.0), 10.0, Color(1.0, 0.80, 0.36, 0.20 * flick))
		# Wooden raft base & paper lantern
		_px(fl.x - 4.5, fl.y, 9.0, 2.0, Color("#6e401d"))
		_px(fl.x - 3.0, fl.y - 6.0, 6.0, 6.0, Color("#f7a83c"))
		_px(fl.x - 2.0, fl.y - 5.0, 4.0, 4.0, Color("#fff2b2"))
		_px(fl.x - 3.5, fl.y - 7.0, 7.0, 1.5, Color("#8a471f"))

	# Lv 2+: Subtle restorative sparkle aura rising near pond shore & rim
	for s: int in range(7):
		var t: float = fmod(_clock * 0.45 + float(s) / 7.0, 1.0)
		var anchor: Vector2 = POND_SHORE_POS if (s < 3) else POND_CENTER_POS
		var ang: float = float(s) * 2.1 + _clock * 0.4
		var sp_pos: Vector2 = anchor + Vector2(cos(ang) * 24.0, sin(ang) * 12.0 - t * 22.0)
		var a: float = sin(t * PI) * 0.78
		var col: Color = Color(0.68, 0.98, 1.0, a) if (s % 2 == 0) else Color(1.0, 0.92, 0.56, a)
		_draw_star4(sp_pos, 2.4, col)

	# Lv 3: Animated sparkling Crystal Fountain of Fluffiness in pond center!
	if _pond_lvl >= 3:
		_draw_crystal_fountain(POND_CENTER_POS)


func _draw_crystal_fountain(c: Vector2) -> void:
	# Expanding concentric ripple rings in the pond water
	for r_idx: int in range(3):
		var rt: float = fmod(_clock * 0.55 + float(r_idx) / 3.0, 1.0)
		var rx: float = 16.0 + rt * 28.0
		var ry: float = 8.0 + rt * 13.0
		var ra: float = (1.0 - rt) * 0.46
		_draw_oval_outline(c + Vector2(0.0, 4.0), rx, ry, Color(0.76, 0.97, 1.0, ra), 1.3)

	# Soft radiant aura behind crystal spire
	var pulse: float = 0.78 + 0.22 * sin(_clock * 3.0)
	draw_circle(c + Vector2(0.0, -18.0), 26.0, Color(0.56, 0.94, 1.0, 0.16 * pulse))
	draw_circle(c + Vector2(0.0, -24.0), 16.0, Color(1.0, 0.94, 0.62, 0.16 * pulse))

	# Lower marble-and-crystal basin
	_draw_oval(c + Vector2(0.0, 3.0), 18.0, 8.0, Color("#3a7a9e"))
	_draw_oval(c + Vector2(0.0, 1.0), 16.5, 6.8, Color("#7fdbf4"))
	_draw_oval(c + Vector2(0.0, 0.0), 13.5, 5.2, Color("#b8f6ff"))
	# Golden rim trim
	_draw_oval_outline(c + Vector2(0.0, 1.0), 16.5, 6.8, Color("#f8d65e"), 1.6)

	# Faceted crystal column & upper tier bowl
	_px(c.x - 4.0, c.y - 24.0, 8.0, 24.0, Color("#56b8e0"))
	_px(c.x - 2.0, c.y - 25.0, 4.0, 25.0, Color("#c8f8ff"))
	_px(c.x - 1.0, c.y - 24.0, 1.5, 22.0, Color("#ffffff"))
	# Upper crystal bowl
	_draw_oval(c + Vector2(0.0, -17.0), 10.0, 4.0, Color("#66ccf0"))
	_draw_oval(c + Vector2(0.0, -18.0), 8.5, 3.0, Color("#d4fbff"))
	_draw_oval_outline(c + Vector2(0.0, -17.5), 9.5, 3.6, Color("#ffd85c"), 1.2)

	# Golden star finial crown atop fountain
	var apex: Vector2 = c + Vector2(0.0, -32.0 + sin(_clock * 3.4) * 1.0)
	_draw_star4(apex, 5.4, Color("#ffe46b"))
	_draw_star4(apex, 2.8, Color("#ffffff"))

	# 4 shimmering cyan-and-gold parabolic water arcs + animated rainbow droplets!
	var arc_dirs: Array[Vector2] = [
		Vector2(-1.0, 0.18),
		Vector2(1.0, 0.18),
		Vector2(-0.62, -0.35),
		Vector2(0.62, -0.35),
	]
	var rainbow_cols: Array[Color] = [
		Color("#7ef4ff"),
		Color("#ffe678"),
		Color("#ff9ec4"),
		Color("#9cf8b6"),
	]
	for a_idx: int in range(arc_dirs.size()):
		var dvec: Vector2 = arc_dirs[a_idx]
		var span: float = 20.0 if a_idx < 2 else 14.0
		var peak_h: float = 13.0 if a_idx < 2 else 10.0
		var start_p: Vector2 = c + Vector2(0.0, -27.0)
		var end_p: Vector2 = c + Vector2(dvec.x * span, 1.0 + dvec.y * 8.0)

		# Smooth shimmering stream curve
		var pts := PackedVector2Array()
		for step: int in range(11):
			var u: float = float(step) / 10.0
			var pos: Vector2 = start_p.lerp(end_p, u)
			pos.y -= sin(u * PI) * peak_h
			pts.append(pos)
		draw_polyline(pts, Color(0.68, 0.96, 1.0, 0.72), 1.8)
		draw_polyline(pts, Color(1.0, 0.96, 0.76, 0.42), 1.0)

		# Animated droplets travelling along each arc
		for drop_i: int in range(3):
			var u: float = fmod(_clock * 1.35 + float(drop_i) / 3.0 + float(a_idx) * 0.22, 1.0)
			var dp: Vector2 = start_p.lerp(end_p, u)
			dp.y -= sin(u * PI) * peak_h
			var dcol: Color = rainbow_cols[(a_idx + drop_i) % rainbow_cols.size()]
			draw_circle(dp, 1.9, dcol)
			if u > 0.84:
				var splash_a: float = (1.0 - u) * 5.0
				draw_circle(end_p + Vector2(dvec.x * 2.0, -2.0), 2.5, Color(1.0, 0.98, 0.88, clampf(splash_a, 0.0, 0.85)))


# ------------------------------------------------------------------------------
# 3. GREENHOUSE & BERRY GARDEN UPGRADES (Vector2(690, 960))
# ------------------------------------------------------------------------------

func _draw_greenhouse_upgrades() -> void:
	var base: Vector2 = GREENHOUSE_POS

	# Lv 2+: Crystal arched dew sprinklers flanking the greenhouse & garden beds
	for side_idx: int in range(2):
		var sgn: float = -1.0 if side_idx == 0 else 1.0
		var arch_c: Vector2 = base + Vector2(sgn * 56.0, 8.0)
		# Shadow
		_draw_oval(arch_c + Vector2(0.0, 2.0), 14.0, 4.0, Color(0.08, 0.06, 0.02, 0.20))
		# Arching crystal pipe frame
		var arch_pts := PackedVector2Array()
		for k: int in range(13):
			var a: float = PI + float(k) * PI / 12.0
			arch_pts.append(arch_c + Vector2(cos(a) * 12.0, sin(a) * 17.0))
		draw_polyline(arch_pts, Color("#3a8fb5"), 3.2)
		draw_polyline(arch_pts, Color("#b6f6ff"), 1.5)
		# Brass base anchors
		_px(arch_c.x - 13.5, arch_c.y - 2.0, 3.0, 4.0, Color("#c99436"))
		_px(arch_c.x + 10.5, arch_c.y - 2.0, 3.0, 4.0, Color("#c99436"))
		# Top crystal dew nozzle
		var noz: Vector2 = arch_c + Vector2(0.0, -17.0)
		draw_circle(noz, 3.2, Color("#98f0ff"))
		draw_circle(noz, 1.6, Color("#ffffff"))
		# Sparkling animated blue mist droplets arching over garden beds
		for d: int in range(6):
			var dt: float = fmod(_clock * 1.15 + float(d) / 6.0 + float(side_idx) * 0.35, 1.0)
			var spread: float = (float(d) - 2.5) * 4.4
			var mp: Vector2 = noz + Vector2(spread * dt, -3.5 * sin(dt * PI) + dt * dt * 19.0)
			var ma: float = sin(dt * PI) * 0.90
			draw_circle(mp, 1.6, Color(0.62, 0.93, 1.0, ma))
			if d % 2 == 0:
				draw_circle(mp + Vector2(0.0, -1.0), 0.9, Color(1.0, 1.0, 1.0, ma))

	# Lv 2+: Warm floral trellis lanterns flanking the greenhouse walls
	for sgn_f: float in [-1.0, 1.0]:
		var tpos: Vector2 = base + Vector2(sgn_f * 46.0, -24.0)
		var pulse: float = 0.80 + 0.20 * sin(_clock * 3.4 + sgn_f)
		# Floral trellis post
		_px(tpos.x - 1.5, tpos.y - 12.0, 3.0, 30.0, Color("#5a361a"))
		_px(tpos.x - 6.0, tpos.y - 10.0, 12.0, 2.0, Color("#784b26"))
		# Climbing blossoms & leaves
		_px(tpos.x - 4.0, tpos.y - 2.0, 3.0, 3.0, Color("#4aa854"))
		_px(tpos.x + 1.5, tpos.y + 4.0, 3.0, 3.0, Color("#4aa854"))
		_px(tpos.x - 4.5, tpos.y - 5.0, 2.5, 2.5, Color("#ff8cb2"))
		_px(tpos.x + 2.0, tpos.y + 1.0, 2.5, 2.5, Color("#ffe268"))
		# Warm hanging lantern
		var l_c: Vector2 = tpos + Vector2(-sgn_f * 4.0, -4.0)
		draw_circle(l_c, 10.0, Color(1.0, 0.84, 0.40, 0.18 * pulse))
		_px(l_c.x - 2.5, l_c.y - 3.0, 5.0, 6.0, Color("#ffbe48"))
		_px(l_c.x - 1.5, l_c.y - 2.0, 3.0, 4.0, Color("#fff4be"))
		_px(l_c.x - 3.0, l_c.y - 4.0, 6.0, 1.5, Color("#4a2812"))

	# Lv 3: Radiant golden berry bushes flanking greenhouse + honeybee skep hive with 4 orbiting pixel bees!
	if _greenhouse_lvl >= 3:
		for sgn_b: float in [-1.0, 1.0]:
			var bpos: Vector2 = base + Vector2(sgn_b * 64.0, 24.0)
			_draw_oval(bpos + Vector2(0.0, 2.0), 13.0, 4.5, Color(0.08, 0.06, 0.02, 0.24))
			# Radiant golden aura
			var ga: float = 0.18 + 0.10 * sin(_clock * 2.8 + sgn_b)
			draw_circle(bpos + Vector2(0.0, -8.0), 15.0, Color(1.0, 0.88, 0.36, ga))
			# Lush emerald pixel bush clusters
			draw_circle(bpos + Vector2(-5.0, -6.0), 6.5, Color("#2b7a3d"))
			draw_circle(bpos + Vector2(5.0, -6.0), 6.5, Color("#2b7a3d"))
			draw_circle(bpos + Vector2(0.0, -10.0), 7.5, Color("#44a652"))
			draw_circle(bpos + Vector2(-2.0, -11.0), 4.5, Color("#68c468"))
			# Glowing golden honeyberries studded across bush
			var berries: Array[Vector2] = [
				Vector2(-6.0, -7.0), Vector2(0.0, -12.0), Vector2(6.0, -7.0),
				Vector2(-2.0, -5.0), Vector2(3.5, -10.0),
			]
			for b_off: Vector2 in berries:
				_px(bpos.x + b_off.x - 1.5, bpos.y + b_off.y - 1.5, 3.0, 3.0, Color("#f2b426"))
				_px(bpos.x + b_off.x - 1.0, bpos.y + b_off.y - 1.5, 1.5, 1.5, Color("#fff5a8"))
			# Pulsing star glint on bush crown
			var gl: float = 0.50 + 0.50 * sin(_clock * 4.2 + sgn_b * 1.5)
			_draw_star4(bpos + Vector2(sgn_b * 2.0, -16.0), 2.8, Color(1.0, 0.94, 0.56, gl))

		# Carved wooden honeybee skep hive
		var hive: Vector2 = base + Vector2(68.0, -6.0)
		_draw_oval(hive + Vector2(0.0, 3.0), 11.0, 4.0, Color(0.08, 0.05, 0.02, 0.24))
		# Wooden stand legs & platform
		_px(hive.x - 7.0, hive.y - 3.0, 2.0, 6.0, Color("#563216"))
		_px(hive.x + 5.0, hive.y - 3.0, 2.0, 6.0, Color("#563216"))
		_px(hive.x - 9.0, hive.y - 5.0, 18.0, 2.5, Color("#854e24"))
		# Coiled golden-straw skep dome (5 stacked pixel tiers)
		_px(hive.x - 7.0, hive.y - 8.0, 14.0, 3.0, Color("#d99a32"))
		_px(hive.x - 7.5, hive.y - 11.0, 15.0, 3.0, Color("#ebc04f"))
		_px(hive.x - 6.5, hive.y - 14.0, 13.0, 3.0, Color("#d99a32"))
		_px(hive.x - 5.0, hive.y - 17.0, 10.0, 3.0, Color("#f4cf62"))
		_px(hive.x - 3.0, hive.y - 19.5, 6.0, 2.5, Color("#ffe388"))
		# Dark arched bee entrance & honey drip highlight
		_px(hive.x - 2.0, hive.y - 10.0, 4.0, 5.0, Color("#2e180a"))
		_px(hive.x + 3.0, hive.y - 12.0, 1.5, 3.0, Color("#ffdf5a"))

		# 4 tiny animated pixel bees orbiting happily!
		for bee_i: int in range(4):
			var t_b: float = _clock * (2.1 + float(bee_i) * 0.28) + float(bee_i) * 1.6
			var orbit_rx: float = 16.0 + float(bee_i % 2) * 8.0
			var orbit_ry: float = 8.0 + float(bee_i) * 2.2
			var bx: float = hive.x + cos(t_b) * orbit_rx
			var by: float = hive.y - 14.0 + sin(t_b * 2.0) * orbit_ry * 0.55 - sin(t_b) * 4.0
			var wing_flap: float = 1.0 if (int(floor(_clock * 22.0 + float(bee_i))) % 2 == 0) else 0.0
			# Tiny buzzing wings
			_px(bx - 1.0, by - 2.5 - wing_flap, 2.0, 1.5, Color(0.92, 0.98, 1.0, 0.85))
			_px(bx + 1.0, by - 2.0 - wing_flap, 1.5, 1.5, Color(0.92, 0.98, 1.0, 0.80))
			# Black-and-gold striped 3x2 bee body
			_px(bx - 1.5, by - 1.0, 3.5, 2.0, Color("#ffd838"))
			_px(bx - 0.5, by - 1.0, 1.0, 2.0, Color("#24180c"))
			_px(bx + 1.0, by - 1.0, 1.0, 2.0, Color("#24180c"))


# ------------------------------------------------------------------------------
# 4. FESTIVAL PLAZA & WARM DOME UPGRADES (Vector2(786, 510))
# ------------------------------------------------------------------------------

func _draw_plaza_upgrades() -> void:
	var c: Vector2 = PLAZA_POS

	# Lv 2+: 4 carved wooden garland posts framing the plaza (clear of Upgrade Board at (842, 542))
	var posts: Array[Vector2] = [
		c + Vector2(-72.0, 24.0),
		c + Vector2(-26.0, 42.0),
		c + Vector2(24.0, 42.0),
		c + Vector2(84.0, 20.0),
	]
	for p: Vector2 in posts:
		_draw_oval(p + Vector2(0.0, 2.0), 6.0, 2.5, Color(0.08, 0.05, 0.02, 0.24))
		_px(p.x - 2.0, p.y - 30.0, 4.0, 30.0, Color("#4c2a12"))
		_px(p.x - 1.0, p.y - 29.0, 2.0, 28.0, Color("#855027"))
		_px(p.x - 3.0, p.y - 32.0, 6.0, 3.0, Color("#e8b846"))
		_px(p.x - 1.5, p.y - 34.0, 3.0, 2.0, Color("#fff09c"))

	# Festive warm garland strings with glowing amber bulbs draped between posts
	var bulb_palette: Array[Color] = [
		Color("#ffcf4d"),
		Color("#ff9852"),
		Color("#fff29e"),
		Color("#ff82a8"),
	]
	for seg: int in range(posts.size() - 1):
		var a: Vector2 = posts[seg] + Vector2(0.0, -29.0)
		var b: Vector2 = posts[seg + 1] + Vector2(0.0, -29.0)
		var cord := PackedVector2Array()
		for k: int in range(11):
			var u: float = float(k) / 10.0
			var pt: Vector2 = a.lerp(b, u)
			pt.y += sin(u * PI) * 11.0
			cord.append(pt)
		draw_polyline(cord, Color("#4a2d16"), 1.6)
		for b_i: int in range(1, 5):
			var u: float = float(b_i) / 5.0
			var bp: Vector2 = a.lerp(b, u)
			bp.y += sin(u * PI) * 11.0 + 2.0
			var twinkle: float = 0.72 + 0.28 * sin(_clock * 3.8 + float(seg * 5 + b_i) * 1.1)
			var bcol: Color = bulb_palette[(seg + b_i) % bulb_palette.size()]
			draw_circle(bp, 6.0, Color(bcol.r, bcol.g, bcol.b, 0.22 * twinkle))
			draw_circle(bp, 2.2, bcol)
			_px(bp.x - 0.5, bp.y - 0.5, 1.0, 1.0, Color("#ffffff"))

	# Lv 2+: 4 ornate flower urns around the plaza
	var urns: Array[Vector2] = [
		c + Vector2(-52.0, 34.0),
		c + Vector2(14.0, 48.0),
		c + Vector2(-74.0, 6.0),
		c + Vector2(74.0, 4.0),
	]
	for u_idx: int in range(urns.size()):
		var up: Vector2 = urns[u_idx]
		_draw_oval(up + Vector2(0.0, 2.0), 7.5, 3.0, Color(0.08, 0.05, 0.02, 0.22))
		# Carved cream-stone urn with gold band
		_px(up.x - 4.0, up.y - 2.0, 8.0, 3.0, Color("#8f7860"))
		_px(up.x - 5.0, up.y - 9.0, 10.0, 7.0, Color("#cfc0a6"))
		_px(up.x - 4.0, up.y - 8.0, 8.0, 5.0, Color("#e8dcc4"))
		_px(up.x - 6.0, up.y - 11.0, 12.0, 2.5, Color("#d4a442"))
		# Overflowing pixel flowers
		var sway_f: float = sin(_clock * 2.3 + float(u_idx)) * 0.7
		_px(up.x - 5.0, up.y - 14.0, 10.0, 3.5, Color("#3f944c"))
		_px(up.x - 4.0 + sway_f, up.y - 16.0, 3.0, 3.0, Color("#ff7ea6"))
		_px(up.x - 1.0 + sway_f, up.y - 17.5, 3.0, 3.0, Color("#ffe05c"))
		_px(up.x + 2.0 + sway_f, up.y - 15.5, 3.0, 3.0, Color("#b896ff"))

	# Lv 3: Majestic subtle shimmering golden «Тёплый купол Попухово» beacon spire + radial halo + star motes!
	if _plaza_lvl >= 3:
		_draw_warm_dome_beacon(c + Vector2(0.0, 12.0))


func _draw_warm_dome_beacon(sp: Vector2) -> void:
	var breath: float = 0.80 + 0.20 * sin(_clock * 1.9)

	# Subtle soft radial golden Warm Dome halo arching over the plaza
	var dome_center: Vector2 = sp + Vector2(0.0, -18.0)
	draw_circle(dome_center, 74.0, Color(1.0, 0.88, 0.44, 0.045 * breath))
	draw_circle(dome_center, 52.0, Color(1.0, 0.90, 0.50, 0.065 * breath))
	draw_circle(dome_center, 30.0, Color(1.0, 0.94, 0.64, 0.095 * breath))
	# Delicate golden dome dome-arch outline & meridian shimmer
	draw_arc(dome_center + Vector2(0.0, 12.0), 66.0, PI, TAU, 28, Color(1.0, 0.88, 0.48, 0.22 * breath), 1.4)
	draw_arc(dome_center + Vector2(0.0, 12.0), 58.0, PI + 0.16, TAU - 0.16, 24, Color(1.0, 0.96, 0.76, 0.16 * breath), 1.0)
	_draw_oval_outline(sp + Vector2(0.0, 2.0), 64.0, 22.0, Color(1.0, 0.86, 0.42, 0.16 * breath), 1.1)

	# Ground shadow & carved octagonal marble-and-gold beacon plinth
	_draw_oval(sp + Vector2(0.0, 3.0), 13.0, 5.0, Color(0.10, 0.06, 0.02, 0.26))
	_px(sp.x - 9.0, sp.y - 3.0, 18.0, 5.0, Color("#b89c78"))
	_px(sp.x - 8.0, sp.y - 6.0, 16.0, 4.0, Color("#efe2c6"))
	_px(sp.x - 7.0, sp.y - 7.5, 14.0, 2.0, Color("#f2c444"))

	# Slender fluted golden beacon spire
	_px(sp.x - 3.5, sp.y - 26.0, 7.0, 19.0, Color("#c99028"))
	_px(sp.x - 2.0, sp.y - 27.0, 4.0, 20.0, Color("#f8d65e"))
	_px(sp.x - 0.5, sp.y - 26.0, 1.5, 18.0, Color("#fff7c8"))
	# Decorative side golden wings on spire
	_px(sp.x - 7.0, sp.y - 22.0, 4.0, 2.0, Color("#ffd859"))
	_px(sp.x + 3.0, sp.y - 22.0, 4.0, 2.0, Color("#ffd859"))

	# Floating sun-crystal emblem hovering gently atop spire
	var orb_pos: Vector2 = sp + Vector2(0.0, -34.0 + sin(_clock * 2.8) * 1.8)
	draw_circle(orb_pos, 12.0, Color(1.0, 0.88, 0.36, 0.22 * breath))
	draw_arc(orb_pos, 7.5, _clock * 1.4, _clock * 1.4 + PI * 1.4, 16, Color(1.0, 0.94, 0.62, 0.72), 1.2)
	_draw_star4(orb_pos, 5.8, Color("#ffe05c"))
	_draw_star4(orb_pos, 2.8, Color("#ffffff"))

	# Gently rising warm star motes floating upward inside the Warm Dome
	for m_i: int in range(9):
		var t: float = fmod(_clock * 0.28 + float(m_i) / 9.0, 1.0)
		var mx: float = sp.x + sin(float(m_i) * 2.3 + _clock * 0.7) * 46.0
		var my: float = sp.y + 4.0 - t * 62.0
		var ma: float = sin(t * PI) * 0.85
		var rad: float = 2.6 if (m_i % 2 == 0) else 1.8
		_draw_star4(Vector2(mx, my), rad, Color(1.0, 0.92, 0.52, ma))


# ------------------------------------------------------------------------------
# CELEBRATION & HEAL FX DRAWING
# ------------------------------------------------------------------------------

func _draw_heal_motes() -> void:
	for m: Dictionary in _heal_motes:
		var age: float = float(m.get("age", 0.0))
		var life: float = maxf(0.1, float(m.get("life", 1.0)))
		var alpha: float = sin((age / life) * PI)
		var col: Color = m.get("col", Color.WHITE) as Color
		col.a = alpha
		_draw_star4(m.get("pos", Vector2.ZERO) as Vector2, 2.8, col)


func _draw_celebrations() -> void:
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
			draw_arc(r.get("pos", Vector2.ZERO) as Vector2, rad, 0.0, TAU, 28, col, 2.4 * (1.0 - t * 0.5))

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
			draw_rect(Rect2(roundf(pos.x), roundf(pos.y), sz, flip_h), col)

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
			_draw_star4(pos, rad, Color(1.0, 0.90, 0.38, alpha))
			_draw_star4(pos, rad * 0.48, Color(1.0, 0.99, 0.88, alpha))


# ------------------------------------------------------------------------------
# PIXEL ART DRAWING PRIMITIVES
# ------------------------------------------------------------------------------

func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
	draw_rect(Rect2(roundf(x), roundf(y), w, h), col)


func _draw_oval(center: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i: int in range(18):
		var a: float = float(i) * TAU / 18.0
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, col)


func _draw_oval_outline(center: Vector2, rx: float, ry: float, col: Color, width: float = 1.2) -> void:
	var pts := PackedVector2Array()
	for i: int in range(21):
		var a: float = float(i) * TAU / 20.0
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	draw_polyline(pts, col, width)


func _draw_star4(center: Vector2, r: float, col: Color) -> void:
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
	draw_colored_polygon(pts, col)
