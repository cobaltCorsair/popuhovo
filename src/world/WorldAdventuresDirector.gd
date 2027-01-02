class_name WorldAdventuresDirector
extends Node2D

## Open-world micro-adventures director for Popuhovo Village (Mega-Wave 7, Pillar 5):
## 1. Воздушные кольца ветра (Flight Wind Ring Chains — 3 scenic 6-ring routes)
## 2. Падающие звёзды (Night/Evening/Starfall) & Озорные золотые горошины (Day/Morning)
## 3. Клады Сороки-модницы (Magpie Buried Treasures across 6 village landmarks)

const SAFE_BOUNDS := Rect2(220.0, 220.0, 1240.0, 700.0) # x: 220..1460, y: 220..920
const PEA_SAFE_BOUNDS := Rect2(248.0, 244.0, 1172.0, 652.0)

# --- 1. Flight Wind Ring Chains constants ---
const RING_TRIGGER_RADIUS := 38.0
const RING_STEP_TIME_SEC := 10.0
const RING_ROUTE_COOLDOWN_SEC := 25.0
const RING_REWARD_BUTTONS := 12
const RING_REWARD_ITEM := "golden_honeyberry"
const RING_CHIME_NOTES: Array[float] = [523.25, 587.33, 659.25, 783.99, 987.77, 1046.50]

const RING_ROUTES: Array[Dictionary] = [
	{
		"id": "plaza_to_pond",
		"title": "Петля от Площади к Пруду",
		"points": [
			Vector2(736.0, 654.0),
			Vector2(848.0, 656.0),
			Vector2(998.0, 644.0),
			Vector2(1142.0, 586.0),
			Vector2(1234.0, 522.0),
			Vector2(1298.0, 408.0),
		],
	},
	{
		"id": "bakery_to_greenhouse",
		"title": "Дуга от Пекарни к Оранжерее",
		"points": [
			Vector2(962.0, 526.0),
			Vector2(1036.0, 658.0),
			Vector2(1058.0, 868.0),
			Vector2(878.0, 872.0),
			Vector2(702.0, 862.0),
			Vector2(512.0, 886.0),
		],
	},
	{
		"id": "northern_meadow_soar",
		"title": "Полёт над Северной поляной",
		"points": [
			Vector2(584.0, 538.0),
			Vector2(416.0, 444.0),
			Vector2(396.0, 294.0),
			Vector2(508.0, 244.0),
			Vector2(754.0, 256.0),
			Vector2(920.0, 320.0),
		],
	},
]

# --- 2. Shooting Stars & Darting Golden Peas constants ---
const STAR_INTERVAL_SEC := 35.0
const STAR_INITIAL_DELAY_SEC := 3.0
const STAR_FALL_DURATION_SEC := 1.15
const STAR_COLLECT_RADIUS := 34.0
const STAR_REWARD_BUTTONS := 8
const STAR_REWARD_ITEM := "star_dust"
const STAR_ICON_PATH := "res://assets/original/icons/treasure_star_dust.png"

const STAR_LANDING_SPOTS: Array[Vector2] = [
	Vector2(722.0, 656.0),
	Vector2(602.0, 542.0),
	Vector2(960.0, 534.0),
	Vector2(1224.0, 524.0),
	Vector2(710.0, 846.0),
	Vector2(404.0, 298.0),
	Vector2(754.0, 256.0),
	Vector2(1094.0, 326.0),
	Vector2(348.0, 558.0),
	Vector2(1042.0, 878.0),
]

const PEA_INITIAL_DELAY_SEC := 2.0
const PEA_RESPAWN_COOLDOWN_SEC := 28.0
const PEA_ALERT_RADIUS := 110.0
const PEA_CATCH_RADIUS := 28.0
const PEA_IDLE_SPEED := 22.0
const PEA_BASE_FLEE_SPEED := 62.0
const PEA_SNEZHIK_SLOW_FACTOR := 0.55 # 45% slower when Snezhik companion is active
const PEA_REWARD_BUTTONS := 7
const PEA_REWARD_ITEM := "sweet_pea_pod"
const PEA_ICON_PATH := "res://assets/original/icons/item_sweet_pea_pod.png"

const PEA_SPAWN_SPOTS: Array[Vector2] = [
	Vector2(660.0, 544.0),
	Vector2(736.0, 654.0),
	Vector2(962.0, 532.0),
	Vector2(1042.0, 658.0),
	Vector2(706.0, 858.0),
	Vector2(512.0, 886.0),
	Vector2(402.0, 300.0),
	Vector2(754.0, 256.0),
]

# Ponds & main nests kept clear when the Golden Pea dashes across the village
const PEA_EXCLUSION_ZONES: Array[Dictionary] = [
	{"pos": Vector2(1436.0, 558.0), "rx": 124.0, "ry": 78.0}, # magic_pond_main
	{"pos": Vector2(1368.0, 706.0), "rx": 70.0, "ry": 46.0},  # magic_pond_south
	{"pos": Vector2(582.0, 442.0), "rx": 76.0, "ry": 40.0},   # kindergarten
	{"pos": Vector2(786.0, 480.0), "rx": 76.0, "ry": 40.0},   # royal
	{"pos": Vector2(980.0, 420.0), "rx": 74.0, "ry": 40.0},   # stump_bakery
	{"pos": Vector2(1078.0, 542.0), "rx": 74.0, "ry": 40.0},  # herbalist
	{"pos": Vector2(572.0, 650.0), "rx": 74.0, "ry": 40.0},   # post
	{"pos": Vector2(710.0, 736.0), "rx": 74.0, "ry": 40.0},   # pumpkin
	{"pos": Vector2(918.0, 708.0), "rx": 74.0, "ry": 40.0},   # burrow
]

# --- 3. Magpie Buried Treasures constants ---
const TREASURE_PUFF_RADIUS := 52.0
const TREASURE_INTERACT_RADIUS := 24.0
const TREASURE_COOLDOWN_SEC := 30.0
const TREASURE_REWARD_BUTTONS := 10

const TREASURE_SPOTS: Array[Dictionary] = [
	{"id": "pond", "hint": "у Волшебного пруда", "pos": Vector2(1230.0, 534.0)},
	{"id": "greenhouse", "hint": "у Оранжереи", "pos": Vector2(698.0, 864.0)},
	{"id": "bakery", "hint": "возле Пекарни", "pos": Vector2(968.0, 524.0)},
	{"id": "plaza", "hint": "у Площади", "pos": Vector2(734.0, 654.0)},
	{"id": "school", "hint": "возле Школы", "pos": Vector2(396.0, 286.0)},
	{"id": "kindergarten", "hint": "у Садика Гнездюха", "pos": Vector2(594.0, 545.0)},
]

const TREASURE_LOOT_POOL: Array[String] = [
	"amethyst_gem",
	"rock_crystal",
	"garnet_gem",
	"river_pearl",
	"rainbow_pebble",
	"golden_honeyberry",
	"star_golden_berry",
	"twilight_berry",
	"ice_strawberry",
]


class MagpieTreasureInteractable extends Node2D:
	## Positioned at the active hidden X spot so PlayerPopushok's Area2D sensor
	## resolves get_parent() -> this node and shows [E] / [Space] dig prompt.
	var owner_director: WorldAdventuresDirector
	var _area: Area2D

	func _ready() -> void:
		_area = Area2D.new()
		_area.name = "MagpieTreasureArea"
		_area.collision_layer = 4
		_area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = TREASURE_INTERACT_RADIUS
		col.shape = shape
		_area.add_child(col)
		add_child(_area)

	func set_spot_active(active: bool, world_pos: Vector2) -> void:
		position = world_pos
		visible = active
		if _area != null:
			_area.collision_layer = 4 if active else 0
			_area.monitorable = active

	func get_prompt() -> String:
		if owner_director == null or not is_instance_valid(owner_director):
			return ""
		if not owner_director.is_treasure_active():
			return ""
		return "[E] или [Space] Раскопать клад Сороки!"

	func interact(player_node: Node) -> void:
		if owner_director != null and is_instance_valid(owner_director):
			owner_director.unearth_treasure(player_node, false)


var _player: Node2D
var _clock: float = 0.0
var _ui_locked: bool = false
var _dialogue_open: bool = false
var _cutscene_open: bool = false
var _was_star_time: bool = false
var _was_night: bool = false

# Wind Rings state
var _ring_route_idx: int = 0
var _ring_index: int = 0
var _ring_available: bool = true
var _ring_chain_active: bool = false
var _ring_timer: float = 0.0
var _ring_cooldown: float = 0.0
var _ring_fade_in: float = 1.0
var _prev_ring_pos: Vector2 = Vector2.ZERO

# Shooting Star state
var _star_state: String = "none" # "none" | "falling" | "landed"
var _star_pos: Vector2 = Vector2.ZERO
var _star_start_pos: Vector2 = Vector2.ZERO
var _star_fall_t: float = 0.0
var _star_landed_age: float = 0.0
var _star_spawn_timer: float = STAR_INITIAL_DELAY_SEC
var _last_star_spot_idx: int = -1

# Darting Golden Pea state
var _pea_active: bool = false
var _pea_pos: Vector2 = Vector2.ZERO
var _pea_vel: Vector2 = Vector2.ZERO
var _pea_hop_phase: float = 0.0
var _pea_fleeing: bool = false
var _pea_slowed: bool = false
var _pea_facing: float = 1.0
var _pea_wander_target: Vector2 = Vector2.ZERO
var _pea_wander_timer: float = 0.0
var _pea_boing_cd: float = 0.0
var _pea_trail_timer: float = 0.0
var _pea_cooldown: float = PEA_INITIAL_DELAY_SEC
var _last_pea_spot_idx: int = -1
var _pea_stuck_timer: float = 0.0
var _pea_stuck_anchor: Vector2 = Vector2.ZERO
var _pea_steer_side: float = 1.0
var _pea_facing_cd: float = 0.0
var _pea_trail: Array[Dictionary] = []

# Magpie Buried Treasure state
var _treasure_active: bool = false
var _treasure_spot_idx: int = -1
var _treasure_pos: Vector2 = Vector2.ZERO
var _treasure_hint: String = ""
var _treasure_cooldown: float = 0.0
var _treasure_interactable: MagpieTreasureInteractable

# Crisp pixel-art world VFX pools
var _burst_particles: Array[Dictionary] = []
var _shockwaves: Array[Dictionary] = []
var _chest_bursts: Array[Dictionary] = []


func _init() -> void:
	name = "WorldAdventuresDirector"
	z_index = 48
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _ready() -> void:
	z_index = 48
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	_treasure_interactable = MagpieTreasureInteractable.new()
	_treasure_interactable.name = "MagpieTreasureInteractable"
	_treasure_interactable.owner_director = self
	add_child(_treasure_interactable)

	_connect_signals()
	_reset_all_adventures()


func _exit_tree() -> void:
	_disconnect_signals()


func setup(player_ref: Node2D = null) -> void:
	if player_ref != null and is_instance_valid(player_ref):
		_player = player_ref


func _connect_signals() -> void:
	if EventBus == null:
		return
	if not EventBus.popushok_puffed.is_connected(_on_popushok_puffed):
		EventBus.popushok_puffed.connect(_on_popushok_puffed)
	if not EventBus.phase_changed.is_connected(_on_phase_changed):
		EventBus.phase_changed.connect(_on_phase_changed)
	if not EventBus.weather_changed.is_connected(_on_weather_changed):
		EventBus.weather_changed.connect(_on_weather_changed)
	if not EventBus.time_updated.is_connected(_on_time_updated):
		EventBus.time_updated.connect(_on_time_updated)
	if not EventBus.ui_modal_changed.is_connected(_on_ui_modal_changed):
		EventBus.ui_modal_changed.connect(_on_ui_modal_changed)
	if not EventBus.dialogue_requested.is_connected(_on_dialogue_requested):
		EventBus.dialogue_requested.connect(_on_dialogue_requested)
	if not EventBus.dialogue_closed.is_connected(_on_dialogue_closed):
		EventBus.dialogue_closed.connect(_on_dialogue_closed)
	if not EventBus.story_cutscene_requested.is_connected(_on_cutscene_requested):
		EventBus.story_cutscene_requested.connect(_on_cutscene_requested)
	if not EventBus.story_cutscene_finished.is_connected(_on_cutscene_finished):
		EventBus.story_cutscene_finished.connect(_on_cutscene_finished)
	if not EventBus.new_game_started.is_connected(_reset_all_adventures):
		EventBus.new_game_started.connect(_reset_all_adventures)
	if not EventBus.game_loaded.is_connected(_reset_all_adventures):
		EventBus.game_loaded.connect(_reset_all_adventures)


func _disconnect_signals() -> void:
	if EventBus == null:
		return
	if EventBus.popushok_puffed.is_connected(_on_popushok_puffed):
		EventBus.popushok_puffed.disconnect(_on_popushok_puffed)
	if EventBus.phase_changed.is_connected(_on_phase_changed):
		EventBus.phase_changed.disconnect(_on_phase_changed)
	if EventBus.weather_changed.is_connected(_on_weather_changed):
		EventBus.weather_changed.disconnect(_on_weather_changed)
	if EventBus.time_updated.is_connected(_on_time_updated):
		EventBus.time_updated.disconnect(_on_time_updated)
	if EventBus.ui_modal_changed.is_connected(_on_ui_modal_changed):
		EventBus.ui_modal_changed.disconnect(_on_ui_modal_changed)
	if EventBus.dialogue_requested.is_connected(_on_dialogue_requested):
		EventBus.dialogue_requested.disconnect(_on_dialogue_requested)
	if EventBus.dialogue_closed.is_connected(_on_dialogue_closed):
		EventBus.dialogue_closed.disconnect(_on_dialogue_closed)
	if EventBus.story_cutscene_requested.is_connected(_on_cutscene_requested):
		EventBus.story_cutscene_requested.disconnect(_on_cutscene_requested)
	if EventBus.story_cutscene_finished.is_connected(_on_cutscene_finished):
		EventBus.story_cutscene_finished.disconnect(_on_cutscene_finished)
	if EventBus.new_game_started.is_connected(_reset_all_adventures):
		EventBus.new_game_started.disconnect(_reset_all_adventures)
	if EventBus.game_loaded.is_connected(_reset_all_adventures):
		EventBus.game_loaded.disconnect(_reset_all_adventures)


func _reset_all_adventures() -> void:
	_burst_particles.clear()
	_shockwaves.clear()
	_chest_bursts.clear()
	_pea_trail.clear()

	# Start Ring ready on Route 0 only once Wind Rings are unlocked (Chapter III+)
	_ring_route_idx = 0
	_ring_index = 0
	_ring_available = FluffSystem.is_feature_unlocked("wind_rings")
	_ring_chain_active = false
	_ring_timer = 0.0
	_ring_cooldown = 0.0
	_ring_fade_in = 1.0
	_prev_ring_pos = Vector2.ZERO

	# Shooting Star / Golden Pea state synchronized to current TimeSystem
	_star_state = "none"
	_star_pos = Vector2.ZERO
	_star_fall_t = 0.0
	_star_landed_age = 0.0
	_was_star_time = _is_star_time()
	_was_night = TimeSystem.is_night()
	_star_spawn_timer = STAR_INITIAL_DELAY_SEC

	_pea_active = false
	_pea_fleeing = false
	_pea_slowed = false
	_pea_cooldown = PEA_INITIAL_DELAY_SEC

	# Magpie Buried Treasure immediately hidden near one of 6 village landmarks
	_treasure_active = false
	_treasure_cooldown = 0.0
	_spawn_next_treasure()
	queue_redraw()


func _on_ui_modal_changed(is_blocking: bool) -> void:
	_ui_locked = is_blocking


func _on_dialogue_requested(_id: String, _npc: Node) -> void:
	_dialogue_open = true


func _on_dialogue_closed() -> void:
	_dialogue_open = false


func _on_cutscene_requested(_cid: String) -> void:
	_cutscene_open = true


func _on_cutscene_finished(_cid: String) -> void:
	_cutscene_open = false


func _on_phase_changed(_phase: String) -> void:
	_sync_time_mode()


func _on_weather_changed(_weather_id: String) -> void:
	_sync_time_mode()


func _on_time_updated(_h: float, _phase: String, _is_night: bool) -> void:
	_sync_time_mode()


func _is_blocked() -> bool:
	return _ui_locked or _dialogue_open or _cutscene_open


func _is_star_time() -> bool:
	return TimeSystem.is_night() or TimeSystem.get_phase() == "evening" or TimeSystem.weather_id == "starfall"


func _sync_time_mode() -> void:
	var star_now: bool = _is_star_time()
	if star_now and not _was_star_time:
		# Dusk / night / starfall just started: spawn 1 star quickly so it is discoverable
		if _star_state == "none":
			_star_spawn_timer = minf(_star_spawn_timer, STAR_INITIAL_DELAY_SEC)
	elif not star_now and _star_state != "none":
		_clear_shooting_star(true)
	_was_star_time = star_now

	var is_night_now: bool = TimeSystem.is_night()
	if is_night_now and _pea_active:
		_clear_golden_pea(true)
	elif not is_night_now and _was_night and not _pea_active:
		_pea_cooldown = minf(_pea_cooldown, PEA_INITIAL_DELAY_SEC)
	_was_night = is_night_now


func _get_player() -> Node2D:
	if _player != null and is_instance_valid(_player) and _player.is_visible_in_tree():
		return _player
	var p_parent: Node = get_parent()
	if p_parent != null:
		var pv: Variant = p_parent.get("player")
		if pv is Node2D and is_instance_valid(pv as Node2D) and (pv as Node2D).is_visible_in_tree():
			_player = pv as Node2D
			return _player
	if is_inside_tree():
		for node: Node in get_tree().get_nodes_in_group("player"):
			if node is Node2D and is_instance_valid(node) and (node as Node2D).is_visible_in_tree():
				_player = node as Node2D
				return _player
	return null


func _compute_shown_buttons(base_buttons: int) -> int:
	if FluffSystem.get_village_upgrade_level("plaza") >= 2:
		return int(ceil(float(base_buttons) * 1.3))
	return base_buttons


func _find_world_juice_director() -> Node:
	if not is_inside_tree():
		return null
	var p_parent: Node = get_parent()
	if p_parent != null:
		var sib: Node = p_parent.get_node_or_null("WorldJuiceDirector")
		if sib != null and is_instance_valid(sib):
			return sib
	var by_group: Node = get_tree().get_first_node_in_group("world_juice_director")
	if by_group != null and is_instance_valid(by_group):
		return by_group
	var root: Window = get_tree().root
	if root != null:
		var found: Node = root.find_child("WorldJuiceDirector", true, false)
		if found != null and is_instance_valid(found):
			return found
	return null


func _bump_world_juice_combo(world_pos: Vector2, popup_text: String, col: Color, icon_path: String = "", bump_combo: bool = true) -> void:
	if not popup_text.is_empty():
		EventBus.fluff_juice_popup_requested.emit(world_pos, popup_text, col, icon_path)
	if not bump_combo:
		return
	var juice: Node = _find_world_juice_director()
	if juice != null and juice.has_method("trigger_combo_hit"):
		juice.call("trigger_combo_hit", world_pos, "")


# ==============================================================================
# PUBLIC HELPERS FOR COMPANIONS, UI & LIGHTING
# ==============================================================================

func get_active_treasure_hint() -> String:
	return _treasure_hint if _treasure_active else ""


func get_active_treasure_pos() -> Vector2:
	return _treasure_pos if _treasure_active else Vector2.ZERO


func is_treasure_active() -> bool:
	return _treasure_active


func get_active_ring_pos() -> Vector2:
	if not _ring_available or not FluffSystem.is_feature_unlocked("wind_rings"):
		return Vector2.ZERO
	var pts: Array[Vector2] = _get_current_route_points()
	if _ring_index >= 0 and _ring_index < pts.size():
		return pts[_ring_index]
	return Vector2.ZERO


func get_active_star_pos() -> Vector2:
	return _star_pos if _star_state == "landed" else Vector2.ZERO


func get_active_pea_pos() -> Vector2:
	return _pea_pos if _pea_active else Vector2.ZERO


func get_dynamic_lights() -> Array[Dictionary]:
	var lights: Array[Dictionary] = []
	if not is_visible_in_tree():
		return lights

	if _ring_available and FluffSystem.is_feature_unlocked("wind_rings"):
		var rpos: Vector2 = get_active_ring_pos()
		if rpos != Vector2.ZERO:
			var rpulse: float = 0.85 + 0.15 * sin(_clock * 4.5)
			lights.append({
				"world": rpos + Vector2(0.0, -16.0),
				"rad": 54.0 if _ring_chain_active else 46.0,
				"inten": (0.90 if _ring_chain_active else 0.72) * rpulse,
				"col": Vector4(1.0, 0.88, 0.44, 1.0) if _ring_chain_active else Vector4(0.60, 0.98, 0.78, 1.0),
			})

	if _star_state == "landed":
		var spulse: float = 0.84 + 0.16 * sin(_clock * 5.0)
		lights.append({
			"world": _star_pos + Vector2(0.0, -12.0),
			"rad": 64.0,
			"inten": 0.96 * spulse,
			"col": Vector4(1.0, 0.94, 0.56, 1.0),
		})

	if _treasure_active:
		var tpulse: float = 0.72 + 0.28 * sin(_clock * 3.6)
		lights.append({
			"world": _treasure_pos + Vector2(0.0, -4.0),
			"rad": 36.0,
			"inten": 0.56 * tpulse,
			"col": Vector4(1.0, 0.84, 0.36, 1.0),
		})

	for ch: Dictionary in _chest_bursts:
		var cpos: Vector2 = ch.get("pos", Vector2.ZERO) as Vector2
		var age: float = float(ch.get("age", 0.0))
		var dur: float = float(ch.get("dur", 2.4))
		var fade: float = clampf(1.0 - maxf(0.0, age - dur * 0.65) / maxf(0.1, dur * 0.35), 0.0, 1.0)
		lights.append({
			"world": cpos + Vector2(0.0, -12.0),
			"rad": 68.0,
			"inten": 0.95 * fade,
			"col": Vector4(1.0, 0.88, 0.40, 1.0),
		})

	return lights


# ==============================================================================
# MAIN UPDATE LOOP
# ==============================================================================

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return

	_clock += delta
	_tick_vfx(delta)

	if _is_blocked():
		queue_redraw()
		return

	var p: Node2D = _get_player()
	_tick_wind_rings(delta, p)
	_tick_shooting_stars(delta, p)
	_tick_golden_pea(delta, p)
	_tick_magpie_treasure(delta)

	queue_redraw()


# ==============================================================================
# 1. FLIGHT WIND RING CHAINS (ВОЗДУШНЫЕ КОЛЬЦА ВЕТРА)
# ==============================================================================

func _get_current_route_points() -> Array[Vector2]:
	var route: Dictionary = RING_ROUTES[_ring_route_idx % RING_ROUTES.size()]
	var raw_pts: Array = route.get("points", []) as Array
	var out: Array[Vector2] = []
	for pt_v: Variant in raw_pts:
		if pt_v is Vector2:
			out.append(pt_v as Vector2)
	return out


func _tick_wind_rings(delta: float, p: Node2D) -> void:
	if not FluffSystem.is_feature_unlocked("wind_rings"):
		_ring_chain_active = false
		_ring_available = false
		_ring_cooldown = 0.0
		return
	if not _ring_available:
		_ring_cooldown -= delta
		if _ring_cooldown <= 0.0:
			_ring_available = true
			_ring_chain_active = false
			_ring_index = 0
			_ring_fade_in = 0.0
			var start_p: Vector2 = get_active_ring_pos()
			if start_p != Vector2.ZERO:
				_spawn_shockwave(start_p + Vector2(0.0, -16.0), 8.0, 28.0, Color(0.54, 0.96, 0.78, 0.85), 0.55)
		return

	_ring_fade_in = minf(1.0, _ring_fade_in + delta * 2.5)

	if _ring_chain_active:
		_ring_timer -= delta
		if _ring_timer <= 0.0:
			var timed_out_pos: Vector2 = get_active_ring_pos()
			_ring_chain_active = false
			_ring_index = 0
			_ring_fade_in = 0.0
			if timed_out_pos != Vector2.ZERO:
				_spawn_burst(timed_out_pos + Vector2(0.0, -16.0), Color(0.68, 0.96, 0.86, 0.85), 10, "feather")
			if p != null:
				EventBus.fluff_juice_popup_requested.emit(
					p.global_position + Vector2(0.0, -20.0),
					"✦ Ветер утих — попробуй снова!",
					Color(0.76, 0.94, 0.86, 1.0),
					""
				)
			return

	if p == null:
		return

	var active_pos: Vector2 = get_active_ring_pos()
	if active_pos == Vector2.ZERO:
		return

	var p_pos: Vector2 = p.global_position
	var is_flying_raw: Variant = p.get("is_flying")
	var is_flying: bool = (is_flying_raw is bool) and (is_flying_raw as bool)
	var hit_dist: float = p_pos.distance_to(active_pos)
	if hit_dist <= RING_TRIGGER_RADIUS:
		_on_ring_cleared(p, active_pos, is_flying)


func _on_ring_cleared(p: Node2D, ring_pos: Vector2, is_flying: bool) -> void:
	var pts: Array[Vector2] = _get_current_route_points()
	var total_rings: int = pts.size()
	var cleared_num: int = _ring_index + 1

	# Burst golden wind feathers & emerald wind shockwave
	var burst_center: Vector2 = ring_pos + Vector2(0.0, -16.0)
	_spawn_burst(burst_center, Color(1.0, 0.88, 0.36, 1.0), 14 if is_flying else 11, "feather")
	_spawn_burst(burst_center, Color(0.52, 0.98, 0.80, 0.95), 7, "spark")
	_spawn_shockwave(burst_center, 10.0, 38.0, Color(1.0, 0.90, 0.42, 0.95), 0.48)

	# Ascending musical chime per ring
	AudioSystem.play_berry_pick()
	var note_idx: int = clampi(_ring_index, 0, RING_CHIME_NOTES.size() - 1)
	AudioSystem.play_flute_note(RING_CHIME_NOTES[note_idx], 0.24, 0.16)

	if cleared_num < total_rings:
		_ring_chain_active = true
		_prev_ring_pos = ring_pos
		_ring_index += 1
		_ring_timer = RING_STEP_TIME_SEC
		var step_col: Color = Color(0.62, 1.0, 0.80, 1.0) if cleared_num == 1 else Color(1.0, 0.92, 0.46, 1.0)
		var step_label: String = "★ Кольцо ветра %d/%d!" % [cleared_num, total_rings]
		if is_flying:
			step_label = "✦ Вираж! Кольцо %d/%d!" % [cleared_num, total_rings]
		_bump_world_juice_combo(burst_center + Vector2(0.0, -10.0), step_label, step_col, "")
	else:
		# All 6 rings completed: burst celebratory Золотой сундук ветра right in front of the player!
		_ring_chain_active = false
		_ring_available = false
		_ring_cooldown = RING_ROUTE_COOLDOWN_SEC
		_ring_index = 0
		_ring_route_idx = (_ring_route_idx + 1) % RING_ROUTES.size()

		var p_pos: Vector2 = p.global_position
		var front_dir: Vector2 = Vector2.RIGHT
		var p_vel_v: Variant = p.get("velocity")
		if p_vel_v is Vector2 and (p_vel_v as Vector2).length_squared() > 9.0:
			front_dir = (p_vel_v as Vector2).normalized()
		var chest_pos: Vector2 = Vector2(
			clampf(p_pos.x + front_dir.x * 26.0, SAFE_BOUNDS.position.x + 16.0, SAFE_BOUNDS.end.x - 16.0),
			clampf(p_pos.y + front_dir.y * 16.0, SAFE_BOUNDS.position.y + 16.0, SAFE_BOUNDS.end.y - 16.0)
		)
		_spawn_chest_burst(chest_pos, "wind")
		_spawn_burst(chest_pos + Vector2(0.0, -14.0), Color(1.0, 0.90, 0.36, 1.0), 22, "feather")
		_spawn_burst(chest_pos + Vector2(0.0, -14.0), Color(0.56, 1.0, 0.84, 0.96), 14, "star")
		_spawn_shockwave(chest_pos + Vector2(0.0, -10.0), 10.0, 56.0, Color(1.0, 0.90, 0.38, 0.96), 0.65)

		var shown_b: int = _compute_shown_buttons(RING_REWARD_BUTTONS)
		FluffSystem.record_world_adventure("rings", RING_REWARD_BUTTONS, RING_REWARD_ITEM)
		AudioSystem.play_celebrate_chord()
		_bump_world_juice_combo(
			p_pos + Vector2(0.0, -20.0),
			"★ КОЛЬЦА ВЕТРА! +%d пуговок!" % shown_b,
			Color(1.0, 0.88, 0.34, 1.0),
			"",
			false
		)
		EventBus.toast_message.emit("★ Золотой сундук ветра! +%d пуговок и Золотая медовка!" % shown_b)


# ==============================================================================
# 2A. SHOOTING STARS (ПАДАЮЩИЕ ЗВЁЗДЫ — NIGHT / EVENING / STARFALL)
# ==============================================================================

func _tick_shooting_stars(delta: float, p: Node2D) -> void:
	if not _is_star_time():
		if _star_state != "none":
			_clear_shooting_star(true)
		return

	if _star_state == "none":
		_star_spawn_timer -= delta
		if _star_spawn_timer <= 0.0:
			_spawn_shooting_star(p)
		return

	if _star_state == "falling":
		_star_fall_t += delta / STAR_FALL_DURATION_SEC
		if _star_fall_t >= 1.0:
			_star_fall_t = 1.0
			_star_state = "landed"
			_star_landed_age = 0.0
			_spawn_burst(_star_pos + Vector2(0.0, -8.0), Color(1.0, 0.94, 0.54, 1.0), 14, "star")
			_spawn_shockwave(_star_pos, 6.0, 34.0, Color(0.76, 0.96, 1.0, 0.92), 0.55)
			AudioSystem.play_flute_note(1174.66, 0.26, 0.14)
		return

	if _star_state == "landed":
		_star_landed_age += delta
		if p != null and p.global_position.distance_to(_star_pos) <= STAR_COLLECT_RADIUS:
			_collect_shooting_star(p)


func _spawn_shooting_star(p: Node2D) -> void:
	var chosen_idx: int = _pick_open_spot_index(STAR_LANDING_SPOTS, _last_star_spot_idx, p, 95.0, 420.0)
	_last_star_spot_idx = chosen_idx
	_star_pos = STAR_LANDING_SPOTS[chosen_idx]
	_star_start_pos = _star_pos + Vector2(142.0, -184.0)
	_star_fall_t = 0.0
	_star_landed_age = 0.0
	_star_state = "falling"


func _collect_shooting_star(p: Node2D) -> void:
	var spos: Vector2 = _star_pos
	_star_state = "none"
	_star_spawn_timer = randf_range(STAR_INTERVAL_SEC - 3.0, STAR_INTERVAL_SEC + 3.0)

	# Star-shower burst
	_spawn_burst(spos + Vector2(0.0, -12.0), Color(1.0, 0.94, 0.48, 1.0), 18, "star")
	_spawn_burst(spos + Vector2(0.0, -12.0), Color(0.68, 0.96, 1.0, 0.96), 10, "spark")
	_spawn_shockwave(spos + Vector2(0.0, -8.0), 8.0, 44.0, Color(1.0, 0.95, 0.56, 0.96), 0.56)

	AudioSystem.play_berry_pick()
	AudioSystem.play_flute_melody([1046.50, 1318.51, 1567.98], 0.055)
	if p != null and p.has_method("play_interaction_emote"):
		p.play_interaction_emote("greet", 0.55, spos)

	var shown_b: int = _compute_shown_buttons(STAR_REWARD_BUTTONS)
	FluffSystem.record_world_adventure("star", STAR_REWARD_BUTTONS, STAR_REWARD_ITEM)
	_bump_world_juice_combo(
		spos + Vector2(0.0, -18.0),
		"★ Падающая звезда! +%d пуговок" % shown_b,
		Color(1.0, 0.95, 0.52, 1.0),
		STAR_ICON_PATH,
		false
	)


func _clear_shooting_star(with_fx: bool) -> void:
	if with_fx and _star_state == "landed":
		_spawn_burst(_star_pos + Vector2(0.0, -10.0), Color(0.84, 0.94, 1.0, 0.80), 8, "star")
	_star_state = "none"
	_star_spawn_timer = STAR_INITIAL_DELAY_SEC


# ==============================================================================
# 2B. DARTING GOLDEN PEAS (ОЗОРНЫЕ ЗОЛОТЫЕ ГОРОШИНЫ — DAY / MORNING)
# ==============================================================================

func _tick_golden_pea(delta: float, p: Node2D) -> void:
	if TimeSystem.is_night():
		if _pea_active:
			_clear_golden_pea(true)
		return

	if not _pea_active:
		_pea_cooldown -= delta
		if _pea_cooldown <= 0.0:
			_spawn_golden_pea(p)
		return

	_pea_boing_cd = maxf(0.0, _pea_boing_cd - delta)
	_pea_facing_cd = maxf(0.0, _pea_facing_cd - delta)
	_pea_slowed = FluffSystem.has_flock_companion("snezhik")

	# Age sparkle trail dots
	for i: int in range(_pea_trail.size() - 1, -1, -1):
		var tr: Dictionary = _pea_trail[i]
		var tr_age: float = float(tr.get("age", 0.0)) + delta
		if tr_age >= 0.55:
			_pea_trail.remove_at(i)
		else:
			tr["age"] = tr_age

	var p_pos: Vector2 = p.global_position if p != null else Vector2(-9999.0, -9999.0)
	var dist_to_player: float = _pea_pos.distance_to(p_pos)

	# Caught!
	if p != null and dist_to_player <= PEA_CATCH_RADIUS:
		_catch_golden_pea(p)
		return

	var was_fleeing: bool = _pea_fleeing
	_pea_fleeing = (p != null and dist_to_player <= PEA_ALERT_RADIUS)

	var move_dir: Vector2 = Vector2.ZERO
	var target_speed: float = PEA_IDLE_SPEED
	if _pea_fleeing:
		if not was_fleeing and _pea_boing_cd <= 0.0:
			_pea_boing_cd = 1.8
			AudioSystem.play_boing()
		var away: Vector2 = (_pea_pos - p_pos).normalized()
		if away.length_squared() < 0.01:
			away = Vector2.RIGHT
		var perp: Vector2 = Vector2(-away.y, away.x)
		var weave: float = sin(_clock * 4.2) * 0.24
		move_dir = (away + perp * weave).normalized()
		target_speed = PEA_BASE_FLEE_SPEED * (PEA_SNEZHIK_SLOW_FACTOR if _pea_slowed else 1.0)
	else:
		_pea_wander_timer -= delta
		if _pea_wander_timer <= 0.0 or _pea_pos.distance_to(_pea_wander_target) < 18.0 or not _is_safe_pea_pos(_pea_wander_target):
			_pick_safe_pea_wander_target()
		var to_w: Vector2 = _pea_wander_target - _pea_pos
		if to_w.length() > 8.0:
			move_dir = to_w.normalized()
		target_speed = PEA_IDLE_SPEED * (0.75 if _pea_slowed else 1.0)

	# Steer cleanly around ponds, nests, and village borders using full-segment checks + side hysteresis
	var safe_dir: Vector2 = _steer_safe_pea_dir(_pea_pos, move_dir, maxf(24.0, target_speed * 0.55))
	_pea_vel = _pea_vel.lerp(safe_dir * target_speed, minf(1.0, delta * 7.5))
	var next_pos: Vector2 = _clamp_pea_pos(_pea_pos + _pea_vel * delta)
	if _is_safe_pea_pos(next_pos):
		_pea_pos = next_pos
	else:
		# Smoothly redirect velocity out of the exclusion zone & pick a new clear target (never jitter-bounce!)
		var escape_dir: Vector2 = _compute_pea_escape_dir(_pea_pos, safe_dir)
		_pea_vel = escape_dir * maxf(16.0, target_speed * 0.85)
		var escaped_pos: Vector2 = _clamp_pea_pos(_pea_pos + _pea_vel * delta)
		if _is_safe_pea_pos(escaped_pos) or not _is_safe_pea_pos(_pea_pos):
			_pea_pos = escaped_pos
		if not _pea_fleeing:
			_pick_safe_pea_wander_target()

	# Watchdog: if pea barely moved for >0.65s while trying to move, redirect cleanly to an open spot
	if _pea_pos.distance_squared_to(_pea_stuck_anchor) < 25.0:
		_pea_stuck_timer += delta
		if _pea_stuck_timer >= 0.65:
			_pea_stuck_timer = 0.0
			_pea_stuck_anchor = _pea_pos
			_pea_steer_side = -_pea_steer_side
			_pick_safe_pea_wander_target()
			var esc: Vector2 = (_pea_wander_target - _pea_pos).normalized()
			if esc.length_squared() > 0.01:
				_pea_vel = esc * target_speed
	else:
		_pea_stuck_timer = 0.0
		_pea_stuck_anchor = _pea_pos

	if absf(_pea_vel.x) > 8.5 and _pea_facing_cd <= 0.0:
		var want_face: float = signf(_pea_vel.x)
		if want_face != _pea_facing:
			_pea_facing = want_face
			_pea_facing_cd = 0.28

	var hop_rate: float = (13.0 if _pea_fleeing else 7.2) * (0.72 if _pea_slowed else 1.0)
	_pea_hop_phase = fmod(_pea_hop_phase + delta * hop_rate, TAU)

	_pea_trail_timer -= delta
	if _pea_trail_timer <= 0.0 and _pea_vel.length() > 10.0:
		_pea_trail_timer = 0.09 if _pea_fleeing else 0.18
		_pea_trail.append({
			"pos": _pea_pos + Vector2(randf_range(-2.0, 2.0), -3.0),
			"age": 0.0,
			"frost": _pea_slowed,
		})
		while _pea_trail.size() > 14:
			_pea_trail.pop_front()


func _spawn_golden_pea(p: Node2D) -> void:
	var idx: int = _pick_open_spot_index(PEA_SPAWN_SPOTS, _last_pea_spot_idx, p, 115.0, 390.0)
	_last_pea_spot_idx = idx
	_pea_pos = PEA_SPAWN_SPOTS[idx]
	_pea_vel = Vector2.ZERO
	_pea_stuck_timer = 0.0
	_pea_stuck_anchor = _pea_pos
	_pea_steer_side = 1.0 if randf() >= 0.5 else -1.0
	_pea_facing_cd = 0.0
	_pick_safe_pea_wander_target()
	_pea_hop_phase = 0.0
	_pea_fleeing = false
	_pea_active = true
	_pea_trail.clear()
	_spawn_burst(_pea_pos + Vector2(0.0, -6.0), Color(0.98, 0.90, 0.34, 0.90), 8, "spark")


func _catch_golden_pea(p: Node2D) -> void:
	var cpos: Vector2 = _pea_pos
	_pea_active = false
	_pea_fleeing = false
	_pea_trail.clear()
	_pea_cooldown = PEA_RESPAWN_COOLDOWN_SEC

	_spawn_burst(cpos + Vector2(0.0, -8.0), Color(1.0, 0.92, 0.34, 1.0), 16, "spark")
	_spawn_burst(cpos + Vector2(0.0, -8.0), Color(0.54, 0.96, 0.56, 0.96), 8, "feather")
	_spawn_shockwave(cpos + Vector2(0.0, -6.0), 6.0, 36.0, Color(1.0, 0.92, 0.36, 0.96), 0.45)

	AudioSystem.play_berry_pick()
	AudioSystem.play_flute_melody([659.25, 783.99, 1046.50], 0.055)
	if p != null and p.has_method("play_interaction_emote"):
		p.play_interaction_emote("pick", 0.55, cpos)

	var shown_b: int = _compute_shown_buttons(PEA_REWARD_BUTTONS)
	FluffSystem.record_world_adventure("pea", PEA_REWARD_BUTTONS, PEA_REWARD_ITEM)
	_bump_world_juice_combo(
		cpos + Vector2(0.0, -16.0),
		"★ Поймана Золотая горошина! +%d пуговок" % shown_b,
		Color(0.98, 0.90, 0.34, 1.0),
		PEA_ICON_PATH,
		false
	)


func _clear_golden_pea(with_fx: bool) -> void:
	if with_fx and _pea_active:
		_spawn_burst(_pea_pos + Vector2(0.0, -6.0), Color(0.92, 0.88, 0.44, 0.80), 6, "spark")
	_pea_active = false
	_pea_fleeing = false
	_pea_trail.clear()
	_pea_cooldown = PEA_INITIAL_DELAY_SEC


func _clamp_pea_pos(pos: Vector2) -> Vector2:
	return Vector2(
		clampf(pos.x, PEA_SAFE_BOUNDS.position.x, PEA_SAFE_BOUNDS.end.x),
		clampf(pos.y, PEA_SAFE_BOUNDS.position.y, PEA_SAFE_BOUNDS.end.y)
	)


func _is_safe_pea_pos(pos: Vector2) -> bool:
	if not PEA_SAFE_BOUNDS.has_point(pos):
		return false
	for zone: Dictionary in PEA_EXCLUSION_ZONES:
		var zc: Vector2 = zone.get("pos", Vector2.ZERO) as Vector2
		var rx: float = float(zone.get("rx", 40.0))
		var ry: float = float(zone.get("ry", 30.0))
		var nx: float = (pos.x - zc.x) / maxf(1.0, rx)
		var ny: float = (pos.y - zc.y) / maxf(1.0, ry)
		if (nx * nx + ny * ny) < 1.0:
			return false
	return true


func _is_safe_pea_segment(origin: Vector2, target: Vector2) -> bool:
	return (
		_is_safe_pea_pos(origin.lerp(target, 0.35))
		and _is_safe_pea_pos(origin.lerp(target, 0.70))
		and _is_safe_pea_pos(target)
	)


func _pick_safe_pea_wander_target() -> void:
	_pea_wander_timer = randf_range(2.6, 4.4)
	for _try_i: int in range(8):
		var w_idx: int = randi() % PEA_SPAWN_SPOTS.size()
		var anchor: Vector2 = PEA_SPAWN_SPOTS[w_idx]
		var cand: Vector2 = _clamp_pea_pos(_pea_pos.lerp(anchor, 0.55) + Vector2(randf_range(-34.0, 34.0), randf_range(-26.0, 26.0)))
		if _is_safe_pea_pos(cand) and cand.distance_to(_pea_pos) >= 36.0:
			_pea_wander_target = cand
			return
	_pea_wander_target = PEA_SPAWN_SPOTS[randi() % PEA_SPAWN_SPOTS.size()]


func _compute_pea_escape_dir(origin: Vector2, fallback_dir: Vector2) -> Vector2:
	# Push cleanly outward from the nearest overlapping exclusion ellipse + slide along tangent
	var best_out := Vector2.ZERO
	var best_metric := 2.0
	for zone: Dictionary in PEA_EXCLUSION_ZONES:
		var zc: Vector2 = zone.get("pos", Vector2.ZERO) as Vector2
		var rx: float = maxf(1.0, float(zone.get("rx", 40.0)))
		var ry: float = maxf(1.0, float(zone.get("ry", 30.0)))
		var dv: Vector2 = origin - zc
		var metric: float = (dv.x / rx) * (dv.x / rx) + (dv.y / ry) * (dv.y / ry)
		if metric < best_metric:
			best_metric = metric
			var out_v := Vector2(dv.x / rx, dv.y / ry)
			best_out = out_v.normalized() if out_v.length_squared() > 0.001 else Vector2.DOWN
	if best_out.length_squared() > 0.01:
		var tangent := Vector2(-best_out.y, best_out.x) * _pea_steer_side
		return (best_out * 0.72 + tangent * 0.55).normalized()
	var to_clear: Vector2 = (_nearest_clear_pea_spot(origin) - origin).normalized()
	if to_clear.length_squared() > 0.01:
		return to_clear
	return fallback_dir if fallback_dir.length_squared() > 0.01 else Vector2.DOWN


func _steer_safe_pea_dir(origin: Vector2, desired_dir: Vector2, lookahead: float) -> Vector2:
	if desired_dir.length_squared() < 0.001:
		return Vector2.ZERO
	if _is_safe_pea_segment(origin, origin + desired_dir * lookahead):
		return desired_dir
	var s: float = _pea_steer_side
	var angles: Array[float] = [0.55 * s, -0.55 * s, 1.15 * s, -1.15 * s, 1.80 * s, -1.80 * s, PI]
	for ang: float in angles:
		var cand: Vector2 = desired_dir.rotated(ang)
		if _is_safe_pea_segment(origin, origin + cand * lookahead):
			if absf(ang) > 0.1 and absf(ang) < 2.8:
				_pea_steer_side = 1.0 if ang > 0.0 else -1.0
			return cand
	return _compute_pea_escape_dir(origin, desired_dir)


func _nearest_clear_pea_spot(pos: Vector2) -> Vector2:
	var best: Vector2 = PEA_SPAWN_SPOTS[0]
	var best_d: float = INF
	for sp: Vector2 in PEA_SPAWN_SPOTS:
		var d: float = pos.distance_squared_to(sp)
		if d < best_d:
			best_d = d
			best = sp
	return best


# ==============================================================================
# 3. MAGPIE BURIED TREASURES (КЛАДЫ СОРОКИ-МОДНИЦЫ)
# ==============================================================================

func _tick_magpie_treasure(delta: float) -> void:
	if _treasure_active:
		return
	_treasure_cooldown -= delta
	if _treasure_cooldown <= 0.0:
		_spawn_next_treasure()


func _spawn_next_treasure() -> void:
	var choices: Array[int] = []
	for i: int in range(TREASURE_SPOTS.size()):
		if i != _treasure_spot_idx:
			choices.append(i)
	var next_idx: int = choices[randi() % choices.size()] if not choices.is_empty() else 0
	_treasure_spot_idx = next_idx
	var spot: Dictionary = TREASURE_SPOTS[next_idx]
	_treasure_pos = spot.get("pos", Vector2(734.0, 654.0)) as Vector2
	_treasure_hint = str(spot.get("hint", "у Площади"))
	_treasure_active = true
	if _treasure_interactable != null and is_instance_valid(_treasure_interactable):
		_treasure_interactable.set_spot_active(true, _treasure_pos)


func _on_popushok_puffed(origin: Vector2, _species_id: String) -> void:
	if not is_visible_in_tree() or _is_blocked() or not _treasure_active:
		return
	if origin.distance_to(_treasure_pos) <= TREASURE_PUFF_RADIUS:
		unearth_treasure(_get_player(), true)


func unearth_treasure(player_node: Node = null, from_puff: bool = false) -> void:
	if not _treasure_active:
		return
	var dig_pos: Vector2 = _treasure_pos
	var spot_hint: String = _treasure_hint
	_treasure_active = false
	_treasure_cooldown = TREASURE_COOLDOWN_SEC
	if _treasure_interactable != null and is_instance_valid(_treasure_interactable):
		_treasure_interactable.set_spot_active(false, dig_pos)

	if not from_puff and player_node != null and player_node.has_method("play_interaction_emote"):
		player_node.play_interaction_emote("dig", 0.72, dig_pos)

	var loot_id: String = TREASURE_LOOT_POOL[randi() % TREASURE_LOOT_POOL.size()]
	var idef: Dictionary = DataRegistry.get_item(loot_id)
	var name_key: String = str(idef.get("name_key", loot_id))
	var loot_name: String = DataRegistry.loc(name_key)
	var icon_path: String = str(idef.get("icon", ""))

	var shown_b: int = _compute_shown_buttons(TREASURE_REWARD_BUTTONS)
	FluffSystem.record_world_adventure("treasure", TREASURE_REWARD_BUTTONS, loot_id)

	AudioSystem.play_pickup()
	AudioSystem.play_celebrate_chord()

	_spawn_chest_burst(dig_pos, "magpie")
	_spawn_burst(dig_pos + Vector2(0.0, -10.0), Color(1.0, 0.88, 0.34, 1.0), 18, "spark")
	_spawn_burst(dig_pos + Vector2(0.0, -12.0), Color(0.84, 0.64, 1.0, 0.96), 10, "star")
	_spawn_shockwave(dig_pos + Vector2(0.0, -4.0), 8.0, 48.0, Color(1.0, 0.88, 0.36, 0.96), 0.58)

	_bump_world_juice_combo(
		dig_pos + Vector2(0.0, -22.0),
		"★ Клад Сороки! +%d пуговок!" % shown_b,
		Color(1.0, 0.88, 0.36, 1.0),
		icon_path,
		false
	)
	EventBus.toast_message.emit("★ Клад Сороки-модницы (%s)! +%d пуговок и %s!" % [spot_hint, shown_b, loot_name])


# ==============================================================================
# SPOT PICKING & VFX POOLS
# ==============================================================================

func _pick_open_spot_index(spots: Array[Vector2], exclude_idx: int, p: Node2D, min_dist: float, max_dist: float) -> int:
	if spots.is_empty():
		return 0
	var preferred: Array[int] = []
	var fallback: Array[int] = []
	var has_p: bool = (p != null and is_instance_valid(p))
	var p_pos: Vector2 = p.global_position if has_p else Vector2.ZERO
	for i: int in range(spots.size()):
		if i == exclude_idx and spots.size() > 1:
			continue
		fallback.append(i)
		if has_p:
			var d: float = spots[i].distance_to(p_pos)
			if d >= min_dist and d <= max_dist:
				preferred.append(i)
	if not preferred.is_empty():
		return preferred[randi() % preferred.size()]
	if not fallback.is_empty():
		return fallback[randi() % fallback.size()]
	return 0


func _spawn_burst(center: Vector2, col: Color, count: int, shape_kind: String) -> void:
	for i: int in range(count):
		var ang: float = (float(i) / maxf(1.0, float(count))) * TAU + randf_range(-0.22, 0.22)
		var spd: float = randf_range(24.0, 68.0)
		_burst_particles.append({
			"pos": center + Vector2(randf_range(-4.0, 4.0), randf_range(-4.0, 4.0)),
			"vel": Vector2(cos(ang) * spd, sin(ang) * spd - randf_range(12.0, 32.0)),
			"col": col,
			"kind": shape_kind,
			"age": 0.0,
			"dur": randf_range(0.55, 0.98),
			"rot": randf_range(0.0, TAU),
		})


func _spawn_shockwave(center: Vector2, r_start: float, r_end: float, col: Color, dur: float) -> void:
	_shockwaves.append({
		"pos": center,
		"r0": r_start,
		"r1": r_end,
		"col": col,
		"age": 0.0,
		"dur": dur,
	})


func _spawn_chest_burst(pos: Vector2, theme: String) -> void:
	_chest_bursts.append({
		"pos": pos,
		"theme": theme, # "wind" or "magpie"
		"age": 0.0,
		"dur": 2.45,
	})


func _tick_vfx(delta: float) -> void:
	for i: int in range(_burst_particles.size() - 1, -1, -1):
		var pt: Dictionary = _burst_particles[i]
		var age: float = float(pt.get("age", 0.0)) + delta
		var dur: float = float(pt.get("dur", 0.7))
		if age >= dur:
			_burst_particles.remove_at(i)
			continue
		var pos: Vector2 = pt.get("pos", Vector2.ZERO) as Vector2
		var vel: Vector2 = pt.get("vel", Vector2.ZERO) as Vector2
		var kind: String = str(pt.get("kind", "spark"))
		vel.y += (34.0 if kind == "feather" else 56.0) * delta
		vel *= pow(0.32 if kind == "feather" else 0.55, delta)
		pos += vel * delta
		pt["pos"] = pos
		pt["vel"] = vel
		pt["age"] = age
		pt["rot"] = float(pt.get("rot", 0.0)) + delta * 5.2

	for i: int in range(_shockwaves.size() - 1, -1, -1):
		var sw: Dictionary = _shockwaves[i]
		var age: float = float(sw.get("age", 0.0)) + delta
		var dur: float = float(sw.get("dur", 0.5))
		if age >= dur:
			_shockwaves.remove_at(i)
		else:
			sw["age"] = age

	for i: int in range(_chest_bursts.size() - 1, -1, -1):
		var ch: Dictionary = _chest_bursts[i]
		var age: float = float(ch.get("age", 0.0)) + delta
		var dur: float = float(ch.get("dur", 2.4))
		if age >= dur:
			_chest_bursts.remove_at(i)
		else:
			ch["age"] = age


# ==============================================================================
# CRISP 16-BIT PIXEL-ART RENDERING (_draw)
# ==============================================================================

func _draw() -> void:
	if not is_visible_in_tree():
		return

	var p: Node2D = _get_player()
	_draw_magpie_treasure(p)
	_draw_golden_pea()
	_draw_shooting_star(p)
	_draw_wind_rings(p)
	_draw_chest_bursts()
	_draw_vfx_overlays()
	if not _is_blocked() and p != null:
		_draw_edge_compass(p)


func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
	draw_rect(Rect2(floorf(x), floorf(y), w, h), col)


func _draw_pixel_oval(center: Vector2, rx: float, ry: float, col: Color) -> void:
	var iry: int = int(ry)
	for dy: int in range(-iry, iry + 1):
		var ratio: float = float(dy) / maxf(1.0, ry)
		var half_w: float = floorf(rx * sqrt(maxf(0.0, 1.0 - ratio * ratio)))
		if half_w >= 1.0:
			draw_rect(Rect2(floorf(center.x - half_w), floorf(center.y + float(dy)), half_w * 2.0, 1.0), col)


func _draw_four_point_sparkle(center: Vector2, arm: float, col: Color, core_col: Color = Color(1.0, 1.0, 0.96, 1.0)) -> void:
	var cx: float = floorf(center.x)
	var cy: float = floorf(center.y)
	var a: float = maxf(1.0, floorf(arm))
	draw_rect(Rect2(cx, cy - a, 1.0, a * 2.0 + 1.0), col)
	draw_rect(Rect2(cx - a, cy, a * 2.0 + 1.0, 1.0), col)
	draw_rect(Rect2(cx, cy, 1.0, 1.0), Color(core_col.r, core_col.g, core_col.b, col.a))


func _make_oval_ring(center: Vector2, rx: float, ry: float, segments: int, tilt: float = 0.0) -> PackedVector2Array:
	var pts := PackedVector2Array()
	pts.resize(segments + 1)
	var ct: float = cos(tilt)
	var st: float = sin(tilt)
	for i: int in range(segments + 1):
		var a: float = (float(i % segments) / float(segments)) * TAU
		var lx: float = cos(a) * rx
		var ly: float = sin(a) * ry
		pts[i] = center + Vector2(lx * ct - ly * st, lx * st + ly * ct)
	return pts


# --- Draw 1: Flight Wind Ring Chains (Shaded 16-bit Woven Willow & Antique-Gold Hoop Sprites!) ---
var _tex_ring_start: Texture2D = null
var _tex_ring_active: Texture2D = null
var _tex_treasure_chest: Texture2D = null

func _ensure_adv_textures() -> void:
	if _tex_ring_start != null:
		return
	_tex_ring_start = load("res://assets/original/props/mw7_wind_ring_start.png")
	_tex_ring_active = load("res://assets/original/props/mw7_wind_ring_active.png")
	_tex_treasure_chest = load("res://assets/original/props/mw7_treasure_chest.png")


func _draw_wind_rings(p: Node2D) -> void:
	if not FluffSystem.is_feature_unlocked("wind_rings"):
		_ring_chain_active = false
		_ring_available = false
		return
	_ensure_adv_textures()
	if not _ring_available:
		return
	var pts: Array[Vector2] = _get_current_route_points()
	if _ring_index < 0 or _ring_index >= pts.size():
		return

	var active_pos: Vector2 = pts[_ring_index]
	var fade: float = _ring_fade_in

	# Subtle animated wind-trail guideline when chain is active
	if _ring_chain_active:
		var trail_from: Vector2 = (p.global_position + Vector2(0.0, -10.0)) if p != null else (_prev_ring_pos + Vector2(0.0, -16.0))
		var trail_to: Vector2 = active_pos + Vector2(0.0, -18.0)
		var seg_vec: Vector2 = trail_to - trail_from
		var seg_len: float = seg_vec.length()
		if seg_len > 26.0:
			var seg_dir: Vector2 = seg_vec / seg_len
			var perp: Vector2 = Vector2(-seg_dir.y, seg_dir.x)
			var mote_count: int = clampi(int(seg_len / 28.0), 3, 9)
			for m: int in range(mote_count):
				var prog: float = fmod((float(m) / float(mote_count)) + _clock * 0.55, 1.0)
				var env: float = sin(prog * PI)
				var wave: float = sin(prog * TAU * 1.5 - _clock * 4.5) * 5.0
				var mpos: Vector2 = trail_from.lerp(trail_to, prog) + perp * wave
				var mcol: Color = Color(0.56, 1.0, 0.84, 0.62 * env) if m % 2 == 0 else Color(1.0, 0.92, 0.48, 0.64 * env)
				_px(mpos.x - 1.0, mpos.y, 3.0, 1.0, mcol)
				_px(mpos.x, mpos.y - 1.0, 1.0, 3.0, Color(1.0, 0.98, 0.86, 0.48 * env))

		if _ring_index + 1 < pts.size() and _tex_ring_active != null:
			var next_pos: Vector2 = pts[_ring_index + 1]
			var next_c: Vector2 = next_pos + Vector2(0.0, -18.0 + sin(_clock * 2.6 + 1.1) * 2.2)
			draw_texture_rect(_tex_ring_active, Rect2(next_c.x - 22.0, next_c.y - 18.0, 44.0, 36.0), false, Color(1.0, 1.0, 1.0, 0.30))

	# Ground shadow beneath the active ring
	var hover_bob: float = sin(_clock * 3.1) * 3.0
	var center: Vector2 = active_pos + Vector2(0.0, -19.0 + hover_bob)
	var shadow_scale: float = 1.0 - (hover_bob * 0.025)
	_draw_pixel_oval(active_pos + Vector2(0.0, 3.0), 17.0 * shadow_scale, 5.0 * shadow_scale, Color(0.07, 0.16, 0.08, 0.26 * fade))

	# Subtle warm wind glow behind the shaded sprite hoop
	var aura_col: Color = Color(1.0, 0.90, 0.44, 0.14 * fade) if not _ring_chain_active else Color(0.56, 0.98, 0.84, 0.16 * fade)
	draw_circle(center, 20.0, aura_col)

	# Shaded 16-bit Woven Gold & Emerald Wing Hoop Sprite (with gentle 3D turn shimmer!)
	var ring_tex: Texture2D = _tex_ring_active if _ring_chain_active else _tex_ring_start
	var wobble_x: float = 0.90 + 0.10 * cos(_clock * 2.4)
	var rw: float = 52.0 * wobble_x
	var rh: float = 42.0
	if ring_tex != null:
		draw_texture_rect(ring_tex, Rect2(center.x - rw * 0.5, center.y - rh * 0.5, rw, rh), false, Color(1.0, 1.0, 1.0, fade))

	# Delicate twinkling sparkles orbiting the hoop
	for i: int in range(4):
		var a: float = _clock * 2.6 + float(i) * (TAU / 4.0)
		var sp_pos: Vector2 = center + Vector2(cos(a) * (rw * 0.46), sin(a) * 15.0)
		var scol: Color = Color(1.0, 0.96, 0.62, 0.90 * fade) if i % 2 == 0 else Color(0.64, 1.0, 0.88, 0.88 * fade)
		_draw_four_point_sparkle(sp_pos, 2.0 if i % 2 == 0 else 1.0, scol)

	# Visual countdown bar & progress pips right underneath when chain is active
	if _ring_chain_active:
		var bar_w: float = 28.0
		var bx: float = floorf(center.x - bar_w * 0.5)
		var by: float = floorf(active_pos.y + 8.0)
		var ratio: float = clampf(_ring_timer / RING_STEP_TIME_SEC, 0.0, 1.0)
		var fill_col: Color = Color(0.50, 0.96, 0.78, 0.96) if ratio > 0.35 else Color(1.0, 0.56, 0.34, 0.98)
		_px(bx - 1.0, by - 1.0, bar_w + 2.0, 5.0, Color(0.18, 0.10, 0.04, 0.88))
		_px(bx, by, maxf(1.0, floorf(bar_w * ratio)), 3.0, fill_col)
		var pip_total_w: float = float(pts.size()) * 5.0 - 1.0
		var px0: float = floorf(center.x - pip_total_w * 0.5)
		var py0: float = floorf(center.y - 24.0)
		for idx: int in range(pts.size()):
			var done: bool = idx < _ring_index
			var cur: bool = idx == _ring_index
			var pcol: Color = Color(1.0, 0.88, 0.34, 0.98) if done else (Color(0.56, 1.0, 0.84, 0.98) if cur else Color(0.28, 0.22, 0.14, 0.75))
			_px(px0 + float(idx) * 5.0, py0, 3.0, 3.0, pcol)


# --- Draw 2A: Shooting Star & Landed Golden Star Crystal ---
func _draw_shooting_star(p: Node2D) -> void:
	if _star_state == "none":
		return

	if _star_state == "falling":
		var t: float = clampf(_star_fall_t, 0.0, 1.0)
		var ease_t: float = t * t
		var head: Vector2 = _star_start_pos.lerp(_star_pos, ease_t)
		var tail_t: float = maxf(0.0, ease_t - 0.34)
		var tail: Vector2 = _star_start_pos.lerp(_star_pos, tail_t)

		# Subtle landing shimmer on meadow where comet is heading
		var land_pulse: float = 0.5 + 0.5 * sin(_clock * 10.0)
		_draw_pixel_oval(_star_pos, 11.0 * t, 4.0 * t, Color(1.0, 0.94, 0.56, 0.26 + 0.24 * land_pulse))

		# Multi-layered blazing comet streak
		draw_line(tail, head, Color(0.56, 0.94, 1.0, 0.52), 5.0, false)
		draw_line(tail.lerp(head, 0.28), head, Color(1.0, 0.92, 0.44, 0.92), 3.0, false)
		draw_line(tail.lerp(head, 0.58), head, Color(1.0, 1.0, 0.92, 0.98), 1.5, false)
		# Trailing sparkle embers
		for k: int in range(5):
			var kt: float = lerpf(tail_t, ease_t, float(k) / 5.0)
			var ep: Vector2 = _star_start_pos.lerp(_star_pos, kt) + Vector2(sin(_clock * 14.0 + float(k)) * 3.0, cos(_clock * 12.0 + float(k)) * 2.0)
			_px(ep.x, ep.y, 2.0, 2.0, Color(1.0, 0.96, 0.66, 0.82))
		_draw_four_point_sparkle(head, 5.0, Color(1.0, 0.96, 0.64, 1.0))
		draw_circle(head, 3.2, Color(1.0, 1.0, 0.95, 1.0))
		return

	if _star_state == "landed":
		var pulse: float = 0.55 + 0.45 * sin(_clock * 4.2)
		var bob: float = sin(_clock * 3.0) * 2.4
		var c: Vector2 = _star_pos + Vector2(0.0, -11.0 + bob)

		# Soft vertical starlight beam rising up into the night sky
		var beam_h: float = 116.0
		var beam_w_outer: float = 16.0 + pulse * 4.0
		var beam_w_inner: float = 6.0 + pulse * 2.0
		for seg: int in range(6):
			var frac0: float = float(seg) / 6.0
			var frac1: float = float(seg + 1) / 6.0
			var y_top: float = _star_pos.y - beam_h * frac1
			var seg_h: float = beam_h * (frac1 - frac0) + 1.0
			var alpha_fade: float = pow(1.0 - frac0, 1.55)
			var ow: float = beam_w_outer * (1.0 - frac0 * 0.25)
			var iw: float = beam_w_inner * (1.0 - frac0 * 0.25)
			draw_rect(Rect2(floorf(_star_pos.x - ow * 0.5), floorf(y_top), ow, seg_h), Color(0.64, 0.94, 1.0, 0.14 * alpha_fade * (0.85 + 0.15 * pulse)))
			draw_rect(Rect2(floorf(_star_pos.x - iw * 0.5), floorf(y_top), iw, seg_h), Color(1.0, 0.96, 0.64, 0.22 * alpha_fade * (0.85 + 0.15 * pulse)))

		# Ground starlight glow & animated ripple ring
		_draw_pixel_oval(_star_pos + Vector2(0.0, 1.0), 15.0 + pulse * 2.0, 5.5 + pulse * 0.8, Color(1.0, 0.92, 0.44, 0.24 + 0.10 * pulse))
		var rp: float = fmod(_clock * 0.85, 1.0)
		var ripple: PackedVector2Array = _make_oval_ring(_star_pos + Vector2(0.0, 1.0), lerpf(7.0, 22.0, rp), lerpf(2.8, 8.5, rp), 18)
		draw_polyline(ripple, Color(1.0, 0.95, 0.62, (1.0 - rp) * 0.56), 1.2, false)

		# Soft radiant halo behind crystal
		draw_circle(c, 13.0 + pulse * 2.5, Color(1.0, 0.92, 0.42, 0.20 + 0.10 * pulse))

		# Crisp 16-bit Golden Star Crystal (faceted diamond + star spikes)
		var cx: float = floorf(c.x)
		var cy: float = floorf(c.y)
		var col_outline := Color("#54320c")
		var col_shade := Color("#df9b1f")
		var col_gold := Color("#ffe258")
		var col_shine := Color("#fffdf0")
		# Dark outline silhouette
		_px(cx - 1.0, cy - 8.0, 3.0, 17.0, col_outline)
		_px(cx - 8.0, cy - 1.0, 17.0, 3.0, col_outline)
		_px(cx - 5.0, cy - 5.0, 11.0, 11.0, col_outline)
		# Golden faceted body
		_px(cx, cy - 7.0, 1.0, 15.0, col_gold)
		_px(cx - 7.0, cy, 15.0, 1.0, col_gold)
		_px(cx - 4.0, cy - 4.0, 9.0, 9.0, col_gold)
		# Lower-right warm amber shading
		_px(cx + 1.0, cy + 1.0, 4.0, 4.0, col_shade)
		_px(cx, cy + 4.0, 3.0, 2.0, col_shade)
		_px(cx + 4.0, cy, 2.0, 2.0, col_shade)
		# Bright core highlight
		_px(cx - 2.0, cy - 3.0, 3.0, 3.0, col_shine)
		_px(cx - 1.0, cy - 5.0, 1.0, 2.0, col_shine)
		_px(cx - 5.0, cy - 1.0, 2.0, 1.0, col_shine)

		# Orbiting starlight sparkles
		for i: int in range(4):
			var a: float = _clock * 2.6 + float(i) * (PI * 0.5)
			var sx: float = c.x + cos(a) * 13.0
			var sy: float = c.y + sin(a) * 8.0
			var sc: Color = Color(1.0, 0.96, 0.60, 0.94) if i % 2 == 0 else Color(0.68, 0.96, 1.0, 0.94)
			_draw_four_point_sparkle(Vector2(sx, sy), 2.0, sc)

		# Blueberry companion bonus violet pulse toward landed star if player is nearby
		if p != null and FluffSystem.has_flock_companion("blueberry_popuh"):
			_draw_blueberry_trail_pulse(p.global_position, _star_pos, Color(0.76, 0.66, 1.0, 0.65), 140.0)


# --- Draw 2B: Darting Golden Pea («Золотая горошина») ---
func _draw_golden_pea() -> void:
	if not _pea_active:
		return

	# Tiny golden sparkle trail left behind while hopping
	for tr: Dictionary in _pea_trail:
		var tpos: Vector2 = tr.get("pos", Vector2.ZERO) as Vector2
		var tage: float = float(tr.get("age", 0.0))
		var is_frost: bool = bool(tr.get("frost", false))
		var alpha: float = clampf(1.0 - (tage / 0.55), 0.0, 1.0)
		var tcol: Color = Color(0.68, 0.94, 1.0, 0.85 * alpha) if is_frost else Color(1.0, 0.92, 0.42, 0.88 * alpha)
		_px(tpos.x - 1.0, tpos.y - 1.0, 2.0, 2.0, tcol)

	var hop_amp: float = 8.5 if _pea_fleeing else 3.6
	var hop_y: float = -absf(sin(_pea_hop_phase)) * hop_amp
	var sh_scale: float = 1.0 - clampf(-hop_y / 28.0, 0.0, 0.35)
	_draw_pixel_oval(_pea_pos + Vector2(0.0, 2.0), 8.5 * sh_scale, 3.2 * sh_scale, Color(0.08, 0.19, 0.07, 0.28))

	# Snezhik companion frost aura ring on ground & orbiting icy sparkles!
	if _pea_slowed:
		var frost_ring: PackedVector2Array = _make_oval_ring(_pea_pos + Vector2(0.0, 1.0), 13.0, 5.5, 16)
		draw_polyline(frost_ring, Color(0.64, 0.94, 1.0, 0.62), 1.4, false)

	var c: Vector2 = _pea_pos + Vector2(0.0, -7.0 + hop_y)
	var cx: float = floorf(c.x)
	var cy: float = floorf(c.y)

	# Subtle golden gleam halo
	draw_circle(c, 11.0, Color(1.0, 0.92, 0.36, 0.20))

	# 16-bit cute plump Golden Pea sprite
	var col_out := Color("#4b350b")
	var col_base := Color("#f4cf38")
	var col_shade := Color("#d19a19")
	var col_hi := Color("#fff8b8")
	var col_leaf_d := Color("#2f8b42")
	var col_leaf_l := Color("#74e672")

	# Dark pixel-art outline circle (radius ~6)
	_px(cx - 4.0, cy - 6.0, 9.0, 13.0, col_out)
	_px(cx - 6.0, cy - 4.0, 13.0, 9.0, col_out)
	_px(cx - 5.0, cy - 5.0, 11.0, 11.0, col_out)

	# Golden round pea body
	_px(cx - 4.0, cy - 5.0, 9.0, 11.0, col_base)
	_px(cx - 5.0, cy - 4.0, 11.0, 9.0, col_base)
	# Warm lower belly shade
	_px(cx - 4.0, cy + 2.0, 9.0, 3.0, col_shade)
	_px(cx - 3.0, cy + 4.0, 7.0, 2.0, col_shade)
	# Glossy top-left shine pixel
	_px(cx - 3.0, cy - 4.0, 3.0, 2.0, col_hi)
	_px(cx - 4.0, cy - 3.0, 1.0, 2.0, col_hi)

	# Cute little green sprout leaf tuft on top
	_px(cx - 1.0, cy - 8.0, 2.0, 2.0, col_leaf_d)
	_px(cx - 4.0, cy - 9.0, 3.0, 2.0, col_leaf_l)
	_px(cx + 1.0, cy - 9.0, 3.0, 2.0, col_leaf_l)
	_px(cx + 2.0, cy - 8.0, 2.0, 1.0, col_leaf_d)

	# Cute startled pixel eyes + tiny rosy cheeks
	var eye_shift: float = 1.0 if _pea_facing >= 0.0 else -1.0
	var ex1: float = cx - 2.0 + eye_shift
	var ex2: float = cx + 2.0 + eye_shift
	var ey: float = cy - 1.0
	# Wide white eyes when fleeing, cute smaller eyes when idle
	if _pea_fleeing:
		_px(ex1 - 1.0, ey - 1.0, 2.0, 3.0, Color.WHITE)
		_px(ex2 - 1.0, ey - 1.0, 2.0, 3.0, Color.WHITE)
		_px(ex1, ey, 1.0, 1.0, Color("#24140a"))
		_px(ex2, ey, 1.0, 1.0, Color("#24140a"))
		# Tiny surprised O mouth
		_px(cx + eye_shift, ey + 2.0, 1.0, 2.0, Color("#5c2810"))
		# Tiny bouncy pixel '!' alert mark above its sprout
		var ax: float = cx
		var ay: float = cy - 16.0 - absf(sin(_clock * 12.0)) * 2.0
		_px(ax - 1.0, ay - 1.0, 3.0, 6.0, Color(0.24, 0.10, 0.04, 0.90))
		_px(ax, ay, 1.0, 3.0, Color(1.0, 0.94, 0.44, 1.0))
		_px(ax, ay + 4.0, 1.0, 1.0, Color(1.0, 0.94, 0.44, 1.0))
	else:
		_px(ex1, ey - 1.0, 1.0, 2.0, Color("#24140a"))
		_px(ex2, ey - 1.0, 1.0, 2.0, Color("#24140a"))
		_px(ex1, ey - 1.0, 1.0, 1.0, Color(1.0, 1.0, 1.0, 0.72))
		_px(ex2, ey - 1.0, 1.0, 1.0, Color(1.0, 1.0, 1.0, 0.72))
	# Rosy cheeks
	_px(ex1 - 2.0, ey + 1.0, 1.0, 1.0, Color(1.0, 0.58, 0.64, 0.85))
	_px(ex2 + 2.0, ey + 1.0, 1.0, 1.0, Color(1.0, 0.58, 0.64, 0.85))

	# Cute frost sparkles & miniature icy snowflakes around the pea when slowed by Snezhik!
	if _pea_slowed:
		for i: int in range(5):
			var fa: float = _clock * 3.0 + float(i) * (TAU / 5.0)
			var fx: float = c.x + cos(fa) * 11.5
			var fy: float = c.y + sin(fa) * 7.5
			var fcol: Color = Color(0.68, 0.95, 1.0, 0.95) if i % 2 == 0 else Color(0.92, 0.99, 1.0, 0.95)
			_draw_four_point_sparkle(Vector2(fx, fy), 2.0 if i % 2 == 0 else 1.0, fcol)


# --- Draw 3: Magpie Buried Treasure X Spot & Blueberry Violet Trail ---
func _draw_magpie_treasure(p: Node2D) -> void:
	if not _treasure_active:
		return

	var pulse: float = 0.5 + 0.5 * sin(_clock * 3.8)
	var tx: float = floorf(_treasure_pos.x)
	var ty: float = floorf(_treasure_pos.y)

	# Subtle disturbed turf mound & faint golden aura on grass
	_draw_pixel_oval(_treasure_pos + Vector2(0.0, 1.0), 12.0, 5.2, Color(0.32, 0.21, 0.09, 0.42))
	_draw_pixel_oval(_treasure_pos, 9.0, 3.8, Color(0.50, 0.34, 0.16, 0.45))
	_draw_pixel_oval(_treasure_pos, 14.0 + pulse * 2.0, 6.2 + pulse * 0.8, Color(1.0, 0.86, 0.32, 0.16 + 0.12 * pulse))

	# Crisp shimmering golden 'x' mark woven into the grass
	var col_x_out := Color(0.34, 0.18, 0.04, 0.92)
	var col_x_gold := Color(1.0, 0.84, 0.26, 0.96)
	var col_x_shine := Color(1.0, 0.99, 0.82, 0.98)
	var sweep: float = fmod(_clock * 1.4, 2.2)

	for step: int in range(-4, 5):
		var fstep: float = float(step)
		# Diagonal 1 (\)
		var x1: float = tx + fstep * 1.6
		var y1: float = ty + fstep * 0.9
		_px(x1 - 1.0, y1 - 1.0, 3.0, 3.0, col_x_out)
		# Diagonal 2 (/)
		var x2: float = tx + fstep * 1.6
		var y2: float = ty - fstep * 0.9
		_px(x2 - 1.0, y2 - 1.0, 3.0, 3.0, col_x_out)

	for step: int in range(-4, 5):
		var fstep: float = float(step)
		var norm: float = (fstep + 4.0) / 8.0
		var is_glint: bool = absf(norm - sweep) < 0.18
		var gc: Color = col_x_shine if is_glint else col_x_gold
		_px(tx + fstep * 1.6, ty + fstep * 0.9, 2.0, 2.0, gc)
		_px(tx + fstep * 1.6, ty - fstep * 0.9, 2.0, 2.0, gc)

	# Tiny sparkling gold glints rising gently from the grass
	for i: int in range(5):
		var fi: float = float(i)
		var lift_t: float = fmod(_clock * 0.65 + fi * 0.21, 1.0)
		var gx: float = tx + sin(_clock * 2.0 + fi * 1.9) * 10.0 + (fi - 2.0) * 2.8
		var gy: float = ty - lift_t * 18.0
		var ga: float = sin(lift_t * PI) * 0.95
		var gcol: Color = Color(1.0, 0.92, 0.44, ga) if i % 2 == 0 else Color(1.0, 0.98, 0.78, ga)
		_draw_four_point_sparkle(Vector2(gx, gy), 2.0 if lift_t > 0.35 and lift_t < 0.75 else 1.0, gcol)

	# Subtle inviting ring when player gets within puff/dig distance
	if p != null and p.global_position.distance_to(_treasure_pos) <= 68.0:
		var invite_ring: PackedVector2Array = _make_oval_ring(_treasure_pos, 15.0 + pulse * 2.0, 7.0 + pulse * 0.8, 18)
		draw_polyline(invite_ring, Color(1.0, 0.90, 0.42, 0.50 + 0.30 * pulse), 1.4, false)

	# Blueberry companion power: subtle glowing violet trail pulse pointing from player to hidden X spot!
	if p != null and FluffSystem.has_flock_companion("blueberry_popuh"):
		_draw_blueberry_trail_pulse(p.global_position, _treasure_pos, Color(0.74, 0.56, 1.0, 0.86), 190.0)


func _draw_blueberry_trail_pulse(from_pos: Vector2, to_pos: Vector2, base_col: Color, max_len: float) -> void:
	var delta_v: Vector2 = to_pos - from_pos
	var dist: float = delta_v.length()
	if dist < 26.0:
		return
	var dir: Vector2 = delta_v / dist
	var perp: Vector2 = Vector2(-dir.y, dir.x)
	var span: float = minf(dist - 14.0, max_len)
	var start_off: float = 18.0
	if span <= start_off + 8.0:
		return

	var dots: int = 8
	for i: int in range(dots):
		var frac: float = float(i) / float(dots)
		var travel: float = fmod(frac + _clock * 0.62, 1.0)
		var d_along: float = lerpf(start_off, span, travel)
		var sway: float = sin(travel * TAU + _clock * 3.2) * 3.5
		var mpos: Vector2 = from_pos + Vector2(0.0, -7.0) + dir * d_along + perp * sway
		var env: float = sin(travel * PI)
		var wave_boost: float = 0.65 + 0.35 * sin(_clock * 5.0 - travel * 6.0)
		var alpha: float = base_col.a * env * wave_boost
		draw_circle(mpos, 3.2, Color(base_col.r, base_col.g, base_col.b, alpha * 0.32))
		_draw_four_point_sparkle(mpos, 2.0 if env > 0.55 else 1.0, Color(0.84, 0.72, 1.0, alpha))


# --- Draw Popping Animated 16-bit Golden Chest Bursts ---
func _draw_chest_bursts() -> void:
	for ch: Dictionary in _chest_bursts:
		var pos: Vector2 = ch.get("pos", Vector2.ZERO) as Vector2
		var theme: String = str(ch.get("theme", "magpie"))
		var age: float = float(ch.get("age", 0.0))
		var dur: float = float(ch.get("dur", 2.45))

		var pop_t: float = clampf(age / 0.28, 0.0, 1.0)
		var jump_y: float = -sin(pop_t * PI) * 14.0
		var open_t: float = clampf((age - 0.16) / 0.34, 0.0, 1.0)
		var fade: float = clampf(1.0 - maxf(0.0, age - dur * 0.72) / maxf(0.1, dur * 0.28), 0.0, 1.0)

		var c: Vector2 = pos + Vector2(0.0, -8.0 + jump_y)
		var cx: float = floorf(c.x)
		var cy: float = floorf(c.y)

		_draw_pixel_oval(pos + Vector2(0.0, 2.0), 12.0, 4.2, Color(0.08, 0.17, 0.07, 0.30 * fade))

		# Radiant light rays fanning out when lid pops open
		if open_t > 0.15:
			var ray_a: float = open_t * fade * (0.45 + 0.18 * sin(_clock * 10.0))
			var ray_col: Color = Color(0.68, 1.0, 0.86, ray_a) if theme == "wind" else Color(1.0, 0.92, 0.46, ray_a)
			for r: int in range(-2, 3):
				var ang: float = -PI * 0.5 + float(r) * 0.28
				var r_end: Vector2 = Vector2(cx, cy - 4.0) + Vector2(cos(ang), sin(ang)) * (18.0 + open_t * 14.0)
				draw_line(Vector2(cx, cy - 4.0), r_end, ray_col, 2.0, false)

		# Shaded 16-bit Golden Magpie Treasure Chest Sprite!
		_ensure_adv_textures()
		if _tex_treasure_chest != null:
			var sc: float = 1.0 + 0.14 * sin(pop_t * PI)
			var cw: float = 34.0 * sc
			var ch_h: float = 30.0 * sc
			draw_texture_rect(_tex_treasure_chest, Rect2(cx - cw * 0.5, cy - ch_h * 0.65, cw, ch_h), false, Color(1.0, 1.0, 1.0, fade))


# --- Draw Particle Bursts & Shockwaves ---
func _draw_vfx_overlays() -> void:
	for sw: Dictionary in _shockwaves:
		var spos: Vector2 = sw.get("pos", Vector2.ZERO) as Vector2
		var r0: float = float(sw.get("r0", 8.0))
		var r1: float = float(sw.get("r1", 36.0))
		var col: Color = sw.get("col", Color.WHITE) as Color
		var age: float = float(sw.get("age", 0.0))
		var dur: float = float(sw.get("dur", 0.5))
		var t: float = clampf(age / maxf(0.01, dur), 0.0, 1.0)
		var ease_out: float = 1.0 - pow(1.0 - t, 2.2)
		var r: float = lerpf(r0, r1, ease_out)
		var pts: PackedVector2Array = _make_oval_ring(spos, r, r * 0.58, 22)
		draw_polyline(pts, Color(col.r, col.g, col.b, col.a * (1.0 - t)), 1.8, false)

	for pt: Dictionary in _burst_particles:
		var pos: Vector2 = pt.get("pos", Vector2.ZERO) as Vector2
		var col: Color = pt.get("col", Color.WHITE) as Color
		var kind: String = str(pt.get("kind", "spark"))
		var age: float = float(pt.get("age", 0.0))
		var dur: float = float(pt.get("dur", 0.7))
		var rot: float = float(pt.get("rot", 0.0))
		var alpha: float = clampf(1.0 - (age / maxf(0.01, dur)), 0.0, 1.0)
		var c := Color(col.r, col.g, col.b, col.a * alpha)

		match kind:
			"feather":
				var dx: float = cos(rot) * 2.4
				var dy: float = sin(rot) * 2.4
				draw_line(pos - Vector2(dx, dy), pos + Vector2(dx, dy), c, 2.0, false)
				_px(pos.x, pos.y, 1.0, 1.0, Color(1.0, 1.0, 0.92, alpha))
			"star":
				_draw_four_point_sparkle(pos, 2.0 if alpha > 0.45 else 1.0, c)
			_:
				_px(pos.x - 1.0, pos.y - 1.0, 2.0, 2.0, c)


# --- Crisp 16-bit Pixel-Art Storybook Brass Compass Pointer (Zero Flat Vector Shapes!) ---
func _draw_pixel_compass_medallion(cx: float, cy: float, badge_kind: String, primary_col: Color, accent_col: Color) -> void:
	var x: float = floorf(cx)
	var y: float = floorf(cy)
	var ol := Color("#241308")
	var brass_hi := Color("#FFF3B0")
	var brass_lt := Color("#F4C852")
	var brass_mid := Color("#D69630")
	var brass_sh := Color("#8B5218")
	var velvet_dk := Color("#2D180C")
	var velvet_mid := Color("#422514")
	var sh := Color(0.06, 0.11, 0.04, 0.34)

	# 1. Grounded 1px pixel shadow offset slightly down-right
	_px(x - 4.0, y + 6.0, 9.0, 1.0, sh)
	_px(x - 5.0, y + 5.0, 11.0, 1.0, sh)
	_px(x - 3.0, y + 7.0, 7.0, 1.0, sh)

	# 2. Stepped 13x13 pixel octagon dark espresso outer outline
	_px(x - 2.0, y - 6.0, 5.0, 1.0, ol)
	_px(x - 4.0, y - 5.0, 9.0, 1.0, ol)
	_px(x - 5.0, y - 4.0, 11.0, 2.0, ol)
	_px(x - 6.0, y - 2.0, 13.0, 5.0, ol)
	_px(x - 5.0, y + 3.0, 11.0, 2.0, ol)
	_px(x - 4.0, y + 5.0, 9.0, 1.0, ol)
	_px(x - 2.0, y + 6.0, 5.0, 1.0, ol)

	# 3. Sculpted antique-brass beveled bezel (lit top-left, warm bronze bottom-right)
	_px(x - 2.0, y - 5.0, 5.0, 1.0, brass_lt)
	_px(x - 4.0, y - 4.0, 9.0, 1.0, brass_lt)
	_px(x - 5.0, y - 2.0, 11.0, 5.0, brass_mid)
	_px(x - 4.0, y - 3.0, 9.0, 7.0, brass_mid)
	_px(x - 2.0, y + 5.0, 5.0, 1.0, brass_sh)
	_px(x - 4.0, y + 4.0, 9.0, 1.0, brass_sh)
	_px(x + 4.0, y - 2.0, 2.0, 5.0, brass_sh)
	_px(x - 5.0, y - 2.0, 1.0, 4.0, brass_lt)
	# Crisp specular brass glints
	_px(x - 3.0, y - 4.0, 2.0, 1.0, brass_hi)
	_px(x - 4.0, y - 3.0, 1.0, 2.0, brass_hi)
	_px(x + 3.0, y - 4.0, 1.0, 1.0, brass_lt)

	# 4. Recessed dark-walnut velvet inner well (7x7 stepped)
	_px(x - 2.0, y - 3.0, 5.0, 7.0, velvet_dk)
	_px(x - 3.0, y - 2.0, 7.0, 5.0, velvet_dk)
	_px(x - 2.0, y - 2.0, 5.0, 5.0, velvet_mid)

	# 5. Crisp 16-bit thematic miniature emblem inside the medallion
	match badge_kind:
		"star":
			var sc := Color(accent_col.r, accent_col.g, accent_col.b, 1.0)
			_px(x, y - 2.0, 1.0, 5.0, sc)
			_px(x - 2.0, y, 5.0, 1.0, sc)
			_px(x - 1.0, y - 1.0, 3.0, 3.0, primary_col)
			_px(x, y, 1.0, 1.0, Color("#FFFFFF"))
		"treasure":
			# Gleaming golden stitched button emblem
			_px(x - 1.0, y - 2.0, 3.0, 5.0, primary_col)
			_px(x - 2.0, y - 1.0, 5.0, 3.0, primary_col)
			_px(x - 1.0, y - 2.0, 2.0, 1.0, brass_hi)
			_px(x - 1.0, y - 1.0, 1.0, 1.0, ol)
			_px(x + 1.0, y - 1.0, 1.0, 1.0, ol)
			_px(x - 1.0, y + 1.0, 1.0, 1.0, ol)
			_px(x + 1.0, y + 1.0, 1.0, 1.0, ol)
			_px(x, y, 1.0, 1.0, Color("#FFFCE0"))
		_:
			# Luminous emerald-gold wind ring hoop
			var rc := Color(accent_col.r, accent_col.g, accent_col.b, 1.0)
			_px(x - 1.0, y - 2.0, 3.0, 1.0, rc)
			_px(x - 1.0, y + 2.0, 3.0, 1.0, rc)
			_px(x - 2.0, y - 1.0, 1.0, 3.0, rc)
			_px(x + 2.0, y - 1.0, 1.0, 3.0, rc)
			_px(x - 1.0, y - 2.0, 1.0, 1.0, Color("#FFFFFF"))
			_px(x, y, 1.0, 1.0, primary_col)


func _draw_pixel_compass_tip(cx: float, cy: float, octant: int, primary_col: Color) -> void:
	## Draws a dainty faceted 16-bit antique-brass compass arrowhead snapped to exact 8-direction pixels.
	var x: float = floorf(cx)
	var y: float = floorf(cy)
	var ol := Color("#241308")
	var hi := Color("#FFF7C2")
	var lt := Color(minf(1.0, primary_col.r * 1.06), minf(1.0, primary_col.g * 1.04), minf(1.0, primary_col.b * 0.96), 1.0)
	var sh := Color("#A8661C")

	# Helper local plotters for cardinal (N/E/S/W) and diagonal (NE/SE/SW/NW) faceted tips
	# Cardinal template points UP (-Y) from base at y=0 to tip at y=-6; transform by octant!
	var is_diag: bool = (octant % 2 == 1)
	if not is_diag:
		# Direction vectors: 0=E(+1,0), 2=S(0,+1), 4=W(-1,0), 6=N(0,-1)
		var fdx: int = 1 if octant == 0 else (-1 if octant == 4 else 0)
		var fdy: int = 1 if octant == 2 else (-1 if octant == 6 else 0)
		var rdx: int = -fdy
		var rdy: int = fdx
		# Offset from medallion center to base of arrowhead (rim at 6px -> base sits snugly at 5..6px)
		var bx: int = int(x) + fdx * 6
		var by: int = int(y) + fdy * 6
		# Faceted 9x6 pixel pointer: [forward_dist, side_offset, color_idx] (0=ol, 1=hi, 2=lt, 3=sh)
		var pts: Array[Array] = [
			[5, 0, 0],
			[4, -1, 0], [4, 0, 1], [4, 1, 0],
			[3, -2, 0], [3, -1, 1], [3, 0, 2], [3, 1, 3], [3, 2, 0],
			[2, -3, 0], [2, -2, 1], [2, -1, 2], [2, 0, 2], [2, 1, 3], [2, 2, 3], [2, 3, 0],
			[1, -4, 0], [1, -3, 2], [1, -2, 2], [1, -1, 2], [1, 0, 3], [1, 1, 3], [1, 2, 3], [1, 3, 3], [1, 4, 0],
			[0, -4, 0], [0, -3, 0], [0, -2, 0], [0, -1, 0], [0, 0, 0], [0, 1, 0], [0, 2, 0], [0, 3, 0], [0, 4, 0],
		]
		var pal: Array[Color] = [ol, hi, lt, sh]
		for pt: Array in pts:
			var fd: int = int(pt[0])
			var sd: int = int(pt[1])
			var px_x: float = float(bx + fdx * fd + rdx * sd)
			var px_y: float = float(by + fdy * fd + rdy * sd)
			_px(px_x, px_y, 1.0, 1.0, pal[int(pt[2])])
	else:
		# Diagonal octants: 1=SE(+1,+1), 3=SW(-1,+1), 5=NW(-1,-1), 7=NE(+1,-1)
		var sx: int = 1 if (octant == 1 or octant == 7) else -1
		var sy: int = 1 if (octant == 1 or octant == 3) else -1
		var bx: int = int(x) + sx * 3
		var by: int = int(y) + sy * 3
		# Crisp 7x7 corner arrowhead pointing along (+sx, +sy), faceted highlight on one edge & bronze shade on other
		var dpts: Array[Array] = [
			[5, 5, 0],
			[4, 5, 0], [5, 4, 0], [4, 4, 1],
			[3, 5, 0], [3, 4, 1], [4, 3, 3], [5, 3, 0],
			[2, 5, 0], [2, 4, 1], [3, 3, 2], [4, 2, 3], [5, 2, 0],
			[1, 5, 0], [1, 4, 2], [2, 3, 2], [3, 2, 3], [4, 1, 3], [5, 1, 0],
			[0, 5, 0], [0, 4, 0], [1, 3, 2], [2, 2, 2], [3, 1, 3], [4, 0, 0], [5, 0, 0],
			[0, 3, 0], [1, 2, 0], [2, 1, 0], [3, 0, 0],
		]
		var pal: Array[Color] = [ol, hi, lt, sh]
		for pt: Array in dpts:
			var px_x: float = float(bx + sx * int(pt[0]))
			var px_y: float = float(by + sy * int(pt[1]))
			_px(px_x, px_y, 1.0, 1.0, pal[int(pt[2])])


func _draw_edge_compass(p: Node2D) -> void:
	var target_info: Dictionary = _pick_compass_target(p.global_position)
	if target_info.is_empty():
		return

	var target_pos: Vector2 = target_info.get("pos", Vector2.ZERO) as Vector2
	var primary_col: Color = target_info.get("col", Color(1.0, 0.88, 0.36, 1.0)) as Color
	var accent_col: Color = target_info.get("accent", Color(0.56, 1.0, 0.84, 1.0)) as Color
	var badge_kind: String = str(target_info.get("kind", "ring"))

	var vp: Viewport = get_viewport()
	if vp == null:
		return
	var vp_size: Vector2 = get_viewport_rect().size
	if vp_size.x <= 1.0 or vp_size.y <= 1.0:
		return

	var inv_xform: Transform2D = vp.get_canvas_transform().affine_inverse()
	var tl: Vector2 = inv_xform * Vector2.ZERO
	var br: Vector2 = inv_xform * vp_size
	var view_rect := Rect2(tl, br - tl).abs()

	# Inset margins in world units (proportional to current camera zoom) so indicator stays clear of HUD
	var world_per_px: float = view_rect.size.x / vp_size.x
	var pad_x: float = 38.0 * world_per_px
	var pad_top: float = 58.0 * world_per_px
	var pad_bot: float = 72.0 * world_per_px
	var inset := Rect2(
		view_rect.position.x + pad_x,
		view_rect.position.y + pad_top,
		maxf(16.0, view_rect.size.x - pad_x * 2.0),
		maxf(16.0, view_rect.size.y - pad_top - pad_bot)
	)

	# Only draw the edge-of-view compass when the target is outside the comfortable center view!
	if inset.has_point(target_pos):
		return

	var view_center: Vector2 = inset.get_center()
	var to_target: Vector2 = target_pos - view_center
	if to_target.length_squared() < 1.0:
		return
	var dir: Vector2 = to_target.normalized()

	# Ray-box intersection from view_center to inset rect edges
	var half_w: float = inset.size.x * 0.5
	var half_h: float = inset.size.y * 0.5
	var tx_edge: float = (half_w / absf(dir.x)) if absf(dir.x) > 0.0001 else INF
	var ty_edge: float = (half_h / absf(dir.y)) if absf(dir.y) > 0.0001 else INF
	var edge_dist: float = minf(tx_edge, ty_edge)
	var bob: float = roundf(sin(_clock * 4.6) * 1.6)
	var med_c: Vector2 = (view_center + dir * (edge_dist - 8.0 + bob)).round()
	var octant: int = posmod(int(roundf(atan2(dir.y, dir.x) / (PI * 0.25))), 8)

	_draw_pixel_compass_medallion(med_c.x, med_c.y, badge_kind, primary_col, accent_col)
	_draw_pixel_compass_tip(med_c.x, med_c.y, octant, primary_col)

	# Subtle animated pixel sparkle beside the pointer tip
	var tw: float = 0.5 + 0.5 * sin(_clock * 6.4)
	if tw > 0.35:
		var sp_pos: Vector2 = (med_c + dir * 13.5).round()
		_px(sp_pos.x, sp_pos.y, 1.0, 1.0, Color(1.0, 0.97, 0.78, tw))


func _pick_compass_target(p_pos: Vector2) -> Dictionary:
	# Priority 1: Active Wind Ring chain in progress
	if _ring_available and _ring_chain_active and FluffSystem.is_feature_unlocked("wind_rings"):
		var rpos: Vector2 = get_active_ring_pos()
		if rpos != Vector2.ZERO and p_pos.distance_to(rpos) > 46.0:
			return {
				"pos": rpos + Vector2(0.0, -16.0),
				"col": Color(1.0, 0.88, 0.34, 0.96),
				"accent": Color(0.46, 0.96, 0.78, 0.96),
				"kind": "ring",
			}

	# Priority 2: Landed Shooting Star crystal nearby
	if _star_state == "landed":
		var sd: float = p_pos.distance_to(_star_pos)
		var star_range: float = 520.0 if FluffSystem.has_flock_companion("blueberry_popuh") else 400.0
		if sd > 42.0 and sd <= star_range:
			return {
				"pos": _star_pos + Vector2(0.0, -10.0),
				"col": Color(1.0, 0.94, 0.50, 0.96),
				"accent": Color(0.64, 0.94, 1.0, 0.96),
				"kind": "star",
			}

	# Priority 3: Magpie Buried Treasure nearby (expanded range with Blueberry companion)
	if _treasure_active:
		var td: float = p_pos.distance_to(_treasure_pos)
		var has_bb: bool = FluffSystem.has_flock_companion("blueberry_popuh")
		var treasure_range: float = 480.0 if has_bb else 260.0
		if td > 42.0 and td <= treasure_range:
			return {
				"pos": _treasure_pos,
				"col": Color(0.84, 0.68, 1.0, 0.96) if has_bb else Color(1.0, 0.84, 0.32, 0.92),
				"accent": Color(1.0, 0.88, 0.40, 0.96),
				"kind": "treasure",
			}

	# Priority 4: Waiting Wind Start Ring when nearby
	if _ring_available and not _ring_chain_active and FluffSystem.is_feature_unlocked("wind_rings"):
		var s_rpos: Vector2 = get_active_ring_pos()
		if s_rpos != Vector2.ZERO:
			var rd: float = p_pos.distance_to(s_rpos)
			if rd > 52.0 and rd <= 250.0:
				return {
					"pos": s_rpos + Vector2(0.0, -16.0),
					"col": Color(0.56, 0.98, 0.80, 0.86),
					"accent": Color(1.0, 0.86, 0.36, 0.92),
					"kind": "ring",
				}

	return {}
