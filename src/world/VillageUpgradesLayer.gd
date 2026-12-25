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
	var _tex: Texture2D

	func _init() -> void:
		name = "FairStallProp"
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_tex = load("res://assets/original/props/mw7_fair_stall.png")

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
		return "[E] Открыть Утреннюю пух-ярмарку!"

	func interact(player: Node) -> void:
		if player != null and player.has_method("play_interaction_emote"):
			player.call("play_interaction_emote", "greet", 0.55, global_position)
		AudioSystem.play_ui_click()
		EventBus.morning_fair_requested.emit()

	func _draw() -> void:
		_draw_oval(Vector2(0.0, 2.0), 23.0, 6.5, Color(0.08, 0.05, 0.02, 0.28))
		if _tex != null:
			draw_texture_rect(_tex, Rect2(-28.0, -54.0, 56.0, 56.0), false)
		# Gentle warm steam wisps rising from the hot belyash & tea on the stall
		for i: int in range(3):
			var st: float = fmod(_clock * 0.65 + float(i) * 0.33, 1.0)
			var sx: float = -4.0 + float(i) * 6.0 + sin(st * 5.0 + float(i)) * 1.8
			var sy: float = -24.0 - st * 12.0
			draw_circle(Vector2(sx, sy), 1.4 + st * 0.8, Color(1.0, 0.97, 0.88, sin(st * PI) * 0.45))
		var pulse: float = 0.45 + 0.45 * sin(_clock * 3.0)
		_draw_star4(Vector2(14.0, -40.0 + sin(_clock * 2.5) * 1.2), 2.8, Color(1.0, 0.92, 0.48, pulse))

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
	var _tex: Texture2D

	func _init() -> void:
		name = "UpgradeBoardProp"
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_tex = load("res://assets/original/props/mw7_upgrade_board.png")

	func _ready() -> void:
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
			_draw_star4(Vector2(0.0, sy), 4.0, Color(1.0, 0.92, 0.44, 0.96))
			_draw_star4(Vector2(0.0, sy), 2.0, Color(1.0, 0.99, 0.88, 0.98))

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
# 1. BAKERY UPGRADES (Vector2(980, 434)) — Uses Lush 16-bit Pixel Art Sprites!
# ------------------------------------------------------------------------------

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


func _draw_bakery_upgrades() -> void:
	_ensure_prop_textures()
	var base: Vector2 = BAKERY_POS

	# Lv 2+: Warm curling chimney steam puffs rising from bakery chimney
	var chimney_top: Vector2 = base + Vector2(18.0, -90.0)
	for i: int in range(6):
		var t: float = fmod(_clock * 0.42 + float(i) / 6.0, 1.0)
		var puff_pos: Vector2 = chimney_top + Vector2(
			sin(t * 7.5 + float(i) * 1.1) * (4.0 + t * 8.0) + t * 5.0,
			-t * 34.0
		)
		var rad: float = 2.4 + t * 4.0
		var alpha: float = sin(t * PI) * 0.48
		draw_circle(puff_pos, rad, Color(1.0, 0.96, 0.88, alpha))

	# Lv 2+: Lush carved oak hanging pie sign swaying gently beside bakery entrance
	if _tex_bakery_sign != null:
		var sign_sway: float = sin(_clock * 2.1) * 0.9
		draw_texture_rect(_tex_bakery_sign, Rect2(base.x - 44.0 + sign_sway, base.y - 44.0, 28.0, 25.0), false)

	# Lv 2+: Real vine-wrapped double lantern post flanking bakery
	if _tex_lantern_post != null:
		var lpos: Vector2 = base + Vector2(-42.0, 6.0)
		var pulse: float = 0.80 + 0.20 * sin(_clock * 3.6)
		draw_circle(lpos + Vector2(0.0, -28.0), 18.0, Color(1.0, 0.82, 0.36, 0.14 * pulse))
		draw_texture_rect(_tex_lantern_post, Rect2(lpos.x - 16.0, lpos.y - 42.0, 32.0, 44.0), false)

	# Lv 3: Real sculpted tree-stump feast & golden samovar showcase table beside the bakery!
	if _bakery_lvl >= 3 and _tex_treat_stall != null:
		var sh: Vector2 = base + Vector2(-40.0, 26.0)
		_draw_oval(sh + Vector2(0.0, 2.0), 22.0, 6.5, Color(0.08, 0.05, 0.02, 0.24))
		draw_texture_rect(_tex_treat_stall, Rect2(sh.x - 24.0, sh.y - 36.0, 48.0, 42.0), false)
		var gl_a: float = 0.55 + 0.45 * sin(_clock * 3.4)
		_draw_star4(sh + Vector2(-6.0, -28.0), 2.8, Color(1.0, 0.95, 0.64, gl_a))
		_draw_star4(sh + Vector2(10.0, -22.0), 2.2, Color(1.0, 0.92, 0.56, 1.0 - gl_a * 0.4))


# ------------------------------------------------------------------------------
# 2. MAGIC POND UPGRADES (Shore (1318, 586) & Center (1375, 535))
# ------------------------------------------------------------------------------

func _draw_pond_upgrades() -> void:
	_ensure_prop_textures()
	# Lv 2+: Gently bobbing shaded 16-bit blooming water lilies strictly inside the pond water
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
		draw_arc(lpos + Vector2(0.0, 3.0), 8.5 + sin(_clock * 2.2 + float(i)) * 1.2, 0.0, TAU, 16, Color(0.76, 0.96, 1.0, 0.22), 1.0)
		if _tex_pond_lotus != null:
			draw_texture_rect(_tex_pond_lotus, Rect2(lpos.x - 10.0, lpos.y - 9.0, 20.0, 16.0), false)

	# Lv 2+: Graceful floating paper lanterns strictly inside the pond water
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
		_draw_oval(fl + Vector2(0.0, 6.0), 8.0, 3.0, Color(1.0, 0.78, 0.34, 0.24 * flick))
		draw_circle(fl + Vector2(0.0, -2.0), 9.0, Color(1.0, 0.84, 0.42, 0.16 * flick))
		if _tex_pond_lantern != null:
			draw_texture_rect(_tex_pond_lantern, Rect2(fl.x - 8.0, fl.y - 11.0, 16.0, 18.0), false)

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
	_ensure_prop_textures()
	# Expanding concentric ripple rings in the pond water
	for r_idx: int in range(3):
		var rt: float = fmod(_clock * 0.55 + float(r_idx) / 3.0, 1.0)
		var rx: float = 20.0 + rt * 28.0
		var ry: float = 10.0 + rt * 13.0
		var ra: float = (1.0 - rt) * 0.44
		_draw_oval_outline(c + Vector2(0.0, 6.0), rx, ry, Color(0.76, 0.97, 1.0, ra), 1.3)

	var pulse: float = 0.78 + 0.22 * sin(_clock * 3.0)
	draw_circle(c + Vector2(0.0, -14.0), 28.0, Color(0.56, 0.94, 1.0, 0.16 * pulse))
	# Real hand-shaded 16-bit carved stone & crystal village fountain sprite!
	if _tex_fountain != null:
		draw_texture_rect(_tex_fountain, Rect2(c.x - 28.0, c.y - 36.0, 56.0, 50.0), false)

	# Sparkling rainbow water droplets leaping gently from the crystal jet
	var rainbow_cols: Array[Color] = [Color("#86f6ff"), Color("#ffe678"), Color("#ffa8ce"), Color("#a6f8bc")]
	for drop_i: int in range(8):
		var u: float = fmod(_clock * 1.25 + float(drop_i) / 8.0, 1.0)
		var sgn: float = -1.0 if drop_i % 2 == 0 else 1.0
		var span: float = 10.0 + float(drop_i % 3) * 4.0
		var dp: Vector2 = c + Vector2(sgn * span * u, -30.0 - sin(u * PI) * 10.0 + u * 24.0)
		draw_circle(dp, 1.6, rainbow_cols[drop_i % rainbow_cols.size()])
	_draw_star4(c + Vector2(0.0, -34.0 + sin(_clock * 3.2) * 1.2), 3.6, Color(1.0, 0.98, 0.86, 0.92))


# ------------------------------------------------------------------------------
# 3. GREENHOUSE & BERRY GARDEN UPGRADES (Vector2(690, 960))
# ------------------------------------------------------------------------------

func _draw_greenhouse_upgrades() -> void:
	_ensure_prop_textures()
	var base: Vector2 = GREENHOUSE_POS

	# Lv 2+: Rose-covered wooden garden arch & delicate dew sparkles over greenhouse beds!
	if _tex_rose_arch != null:
		draw_texture_rect(_tex_rose_arch, Rect2(base.x - 24.0, base.y - 12.0, 48.0, 48.0), false)
	if _tex_lantern_post != null:
		for sgn_f: float in [-1.0, 1.0]:
			var tpos: Vector2 = base + Vector2(sgn_f * 50.0, 4.0)
			draw_texture_rect(_tex_lantern_post, Rect2(tpos.x - 14.0, tpos.y - 38.0, 28.0, 40.0), false)
	for d: int in range(10):
		var dt: float = fmod(_clock * 0.85 + float(d) / 10.0, 1.0)
		var sx: float = base.x - 42.0 + float(d) * 9.2
		var sy: float = base.y + 8.0 - sin(dt * PI) * 14.0
		draw_circle(Vector2(sx, sy), 1.4, Color(0.68, 0.96, 1.0, sin(dt * PI) * 0.78))

	# Lv 3: Lush flowerbeds + coiled honey skep beehive with 4 animated pixel bees!
	if _greenhouse_lvl >= 3:
		if _tex_flowerbed != null:
			draw_texture_rect(_tex_flowerbed, Rect2(base.x - 74.0, base.y + 6.0, 32.0, 24.0), false)
			draw_texture_rect(_tex_flowerbed, Rect2(base.x + 42.0, base.y + 6.0, 32.0, 24.0), false)
		var hive: Vector2 = base + Vector2(68.0, -6.0)
		if _tex_beehive != null:
			draw_texture_rect(_tex_beehive, Rect2(hive.x - 15.0, hive.y - 30.0, 30.0, 34.0), false)
		for bee_i: int in range(4):
			var t_b: float = _clock * (2.1 + float(bee_i) * 0.28) + float(bee_i) * 1.6
			var bx: float = hive.x + cos(t_b) * (15.0 + float(bee_i % 2) * 7.0)
			var by: float = hive.y - 16.0 + sin(t_b * 2.0) * 5.0 - sin(t_b) * 3.5
			var wing_flap: float = 1.0 if (int(floor(_clock * 22.0 + float(bee_i))) % 2 == 0) else 0.0
			_px(bx - 1.0, by - 2.5 - wing_flap, 2.0, 1.5, Color(0.92, 0.98, 1.0, 0.85))
			_px(bx - 1.5, by - 1.0, 3.5, 2.0, Color("#ffd838"))
			_px(bx - 0.5, by - 1.0, 1.0, 2.0, Color("#24180c"))


# ------------------------------------------------------------------------------
# 4. FESTIVAL PLAZA & WARM DOME UPGRADES (Vector2(786, 510)) — Real 16-bit Sprites!
# ------------------------------------------------------------------------------

func _draw_plaza_upgrades() -> void:
	_ensure_prop_textures()
	var c: Vector2 = PLAZA_POS

	# Lv 2+: Real vine-wrapped double lantern posts + festive bunting garlands + wooden wildflower planters!
	var posts: Array[Vector2] = [
		c + Vector2(-72.0, 26.0),
		c + Vector2(-24.0, 42.0),
		c + Vector2(28.0, 42.0),
	]
	if _tex_garland_seg != null:
		for seg: int in range(posts.size() - 1):
			var a: Vector2 = posts[seg] + Vector2(0.0, -34.0)
			var b: Vector2 = posts[seg + 1] + Vector2(0.0, -34.0)
			var mid: Vector2 = (a + b) * 0.5
			var span: float = maxf(34.0, a.distance_to(b))
			draw_texture_rect(_tex_garland_seg, Rect2(mid.x - span * 0.5, mid.y - 6.0, span, 22.0), false)

	if _tex_lantern_post != null:
		for p: Vector2 in posts:
			var pulse: float = 0.80 + 0.20 * sin(_clock * 3.4 + p.x * 0.05)
			draw_circle(p + Vector2(0.0, -28.0), 16.0, Color(1.0, 0.84, 0.40, 0.14 * pulse))
			draw_texture_rect(_tex_lantern_post, Rect2(p.x - 16.0, p.y - 42.0, 32.0, 44.0), false)

	if _tex_flowerbed != null:
		var planters: Array[Vector2] = [
			c + Vector2(-54.0, 40.0),
			c + Vector2(2.0, 52.0),
			c + Vector2(88.0, 26.0),
		]
		for fp: Vector2 in planters:
			draw_texture_rect(_tex_flowerbed, Rect2(fp.x - 15.0, fp.y - 18.0, 30.0, 22.0), false)

	# Lv 3: Real sculpted Mossy Stone Winged Popushok Guardian Statue + delicate Warm Dome radiance!
	if _plaza_lvl >= 3:
		_draw_warm_dome_beacon(c + Vector2(2.0, 16.0))


func _draw_warm_dome_beacon(sp: Vector2) -> void:
	_ensure_prop_textures()
	var breath: float = 0.80 + 0.20 * sin(_clock * 1.9)

	# Soft delicate golden Warm Dome aura arching gently over the plaza
	var dome_center: Vector2 = sp + Vector2(0.0, -18.0)
	draw_circle(dome_center, 66.0, Color(1.0, 0.88, 0.44, 0.045 * breath))
	draw_circle(dome_center, 44.0, Color(1.0, 0.92, 0.54, 0.065 * breath))
	draw_arc(dome_center + Vector2(0.0, 12.0), 58.0, PI + 0.12, TAU - 0.12, 24, Color(1.0, 0.90, 0.52, 0.20 * breath), 1.2)

	# Real 16-bit Mossy Stone Winged Popushok Guardian Statue with Golden Crown!
	_draw_oval(sp + Vector2(0.0, 3.0), 17.0, 5.5, Color(0.10, 0.06, 0.02, 0.28))
	if _tex_statue != null:
		draw_texture_rect(_tex_statue, Rect2(sp.x - 19.0, sp.y - 42.0, 38.0, 44.0), false)

	# Twinkling starlight glint above the statue's golden crown
	var crown_gl: Vector2 = sp + Vector2(0.0, -42.0 + sin(_clock * 2.8) * 1.2)
	draw_circle(crown_gl, 8.0, Color(1.0, 0.90, 0.40, 0.20 * breath))
	_draw_star4(crown_gl, 3.8, Color(1.0, 0.94, 0.52, 0.92))
	_draw_star4(crown_gl, 1.8, Color(1.0, 1.0, 0.92, 0.98))

	# Gently rising warm star motes floating upward inside the Warm Dome
	for m_i: int in range(7):
		var t: float = fmod(_clock * 0.26 + float(m_i) / 7.0, 1.0)
		var mx: float = sp.x + sin(float(m_i) * 2.3 + _clock * 0.7) * 42.0
		var my: float = sp.y + 4.0 - t * 56.0
		var ma: float = sin(t * PI) * 0.78
		var rad: float = 2.4 if (m_i % 2 == 0) else 1.7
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
