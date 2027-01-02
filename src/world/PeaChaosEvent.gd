class_name PeaChaosEvent
extends Node2D

## Playable canonical «Гороховый переполох» evening rescue mini-event in Popuhovo Village.
## Spawns 5 adorable panicked baby Popushki (mint, strawberry, blueberry, solar, snezhik)
## bouncing erratically with comical «ПУХ-БЫХ!» pastel puff clouds and frightened speech bubbles.
## Approach within 64 px + [E]/[Space] OR auto wing-hug within 38 px to calm each baby and send
## them hopping joyfully back to Gnezdyuh's kindergarten before the Swamp Master arrives!

const EVENT_DURATION_SEC := 50.0
const INTERACT_SOOTHE_RADIUS := 64.0
const AUTO_HUG_RADIUS := 38.0
const CLICK_SOOTHE_RADIUS := 78.0
const KINDERGARTEN_HOME_POS := Vector2(586.0, 488.0)

const EVENING_OFFER_DELAY_MIN := 10.0
const EVENING_OFFER_DELAY_MAX := 16.0
const EVENING_OFFER_CHANCE := 0.30
const EVENING_OFFER_LIFETIME := 20.0

const BABY_SPECS: Array[Dictionary] = [
	{
		"species_id": "mint_popuh",
		"label": "Мятный малыш",
		"pos": Vector2(772.0, 566.0),
		"orbit_r": 16.0,
		"speed": 2.8,
		"puff_col": Color(0.76, 0.98, 0.84, 0.82),
	},
	{
		"species_id": "strawberry_popuh",
		"label": "Клубничный малыш",
		"pos": Vector2(884.0, 560.0),
		"orbit_r": 18.0,
		"speed": 3.1,
		"puff_col": Color(1.00, 0.82, 0.88, 0.82),
	},
	{
		"species_id": "blueberry_popuh",
		"label": "Черничный малыш",
		"pos": Vector2(760.0, 646.0),
		"orbit_r": 15.0,
		"speed": 2.9,
		"puff_col": Color(0.80, 0.82, 1.00, 0.82),
	},
	{
		"species_id": "solar_popuh",
		"label": "Солнечный малыш",
		"pos": Vector2(928.0, 628.0),
		"orbit_r": 17.0,
		"speed": 3.2,
		"puff_col": Color(1.00, 0.94, 0.68, 0.82),
	},
	{
		"species_id": "snezhik",
		"label": "Снежик-малыш",
		"pos": Vector2(666.0, 540.0),
		"orbit_r": 16.0,
		"speed": 3.0,
		"puff_col": Color(0.84, 0.96, 1.00, 0.84),
	},
]

const PANIC_SPEECH_LINES: Array[String] = [
	"Ой-ой, кто это шуршит?!",
	"Мамочки, горошек стреляет!",
	"Хозяин Болот сейчас узнает!",
	"Пух-бых! Животик булькает!",
	"Пи-пи-пи, спасите, щекотно!",
	"Больше ни одной горошинки!",
]

const CALM_SPEECH_LINES: Array[String] = [
	"Фух, спасибо, Уголёк! Больше никакого горошка на ночь!",
	"Ура, животик успокоился! Спасибо, пушистик!",
	"Ой, как тепло под твоими крылышками!",
	"Бегу к Гнездюху пить ромашковый чай!",
	"Спасибо! Обещаю есть только спелые ягодки!",
]

const TIMEOUT_TEA_LINES: Array[String] = [
	"Ой, ромашковый чай от Хозяина Болот! Вкусно!",
	"Фух, тёплый чаёк — животик сразу прошёл!",
	"Хи-хи, Хозяин совсем не сердится! Топаем спать!",
]

const PUFF_COMIC_WORDS: Array[String] = [
	"ПУХ-БЫХ!",
	"ПЫХ-ПУХ!",
	"ПУХ!",
	"БУЛЬК!",
]

const CELEBRATE_COLORS: Array[Color] = [
	Color(1.00, 0.90, 0.40, 1.0),
	Color(1.00, 0.58, 0.78, 1.0),
	Color(0.56, 0.96, 0.82, 1.0),
	Color(0.62, 0.88, 1.00, 1.0),
	Color(0.92, 0.74, 1.00, 1.0),
]


class ComicWordNode extends Node2D:
	## Crisp LINEAR Cyrillic micro-text for comical «ПУХ-БЫХ!» puff clouds.
	var text_str: String = "ПУХ-БЫХ!"
	var text_col: Color = Color(0.24, 0.44, 0.20, 1.0)
	var _para: TextParagraph

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		scale = Vector2(0.23, 0.23)
		z_index = 22

	func setup(word: String, col: Color) -> void:
		text_str = word
		text_col = col
		var font: Font = PopuhovoTheme.get_bold_font()
		if font != null:
			_para = TextParagraph.new()
			_para.alignment = HORIZONTAL_ALIGNMENT_CENTER
			_para.add_string(text_str, font, 20)
			_para.width = -1.0
		queue_redraw()

	func _draw() -> void:
		if _para == null:
			return
		var sz: Vector2 = _para.get_size()
		var p: Vector2 = Vector2(-sz.x * 0.5, -sz.y * 0.5)
		_para.draw(get_canvas_item(), p + Vector2(1.5, 1.5), Color(0.14, 0.08, 0.04, 0.72 * modulate.a))
		_para.draw(get_canvas_item(), p, text_col)


class PanickedBabyNode extends Node2D:
	enum BabyState { PANICKED, CALM_CELEBRATE, HOPPING_HOME, ARRIVED }

	var owner_event: PeaChaosEvent
	var baby_index: int = 0
	var species_id: String = "mint_popuh"
	var waypoint: Vector2 = Vector2.ZERO
	var orbit_radius: float = 16.0
	var orbit_speed: float = 3.0
	var puff_color: Color = Color(0.84, 0.98, 0.80, 0.84)
	var state: BabyState = BabyState.PANICKED

	var visual_holder: Node2D
	var visual: PopushokVisual
	var _area: Area2D
	var _clock: float = 0.0
	var _orbit_angle: float = 0.0
	var _orbit_dir: float = 1.0
	var _dir_flip_timer: float = 2.0
	var _puff_timer: float = 0.9
	var _speech_timer: float = 1.5
	var _calm_hold_timer: float = 0.0
	var _trail_timer: float = 0.0
	var _last_x: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func setup(evt: PeaChaosEvent, idx: int, spec: Dictionary) -> void:
		owner_event = evt
		baby_index = idx
		species_id = str(spec.get("species_id", "mint_popuh"))
		waypoint = spec.get("pos", Vector2(820.0, 590.0)) as Vector2
		orbit_radius = float(spec.get("orbit_r", 16.0))
		orbit_speed = float(spec.get("speed", 3.0))
		var pcol_raw: Variant = spec.get("puff_col", Color(0.84, 0.98, 0.80, 0.84))
		puff_color = (pcol_raw as Color) if pcol_raw is Color else Color(0.84, 0.98, 0.80, 0.84)

		_orbit_angle = float(idx) * 1.25
		_orbit_dir = 1.0 if (idx % 2 == 0) else -1.0
		_dir_flip_timer = randf_range(1.6, 3.0)
		_puff_timer = randf_range(0.35, 1.35) + float(idx) * 0.20
		_speech_timer = 0.45 + float(idx) * 1.45

		position = waypoint + Vector2(cos(_orbit_angle) * orbit_radius, sin(_orbit_angle) * orbit_radius * 0.65)
		_last_x = position.x

		visual_holder = Node2D.new()
		visual_holder.name = "BabyHolder"
		visual_holder.scale = Vector2(0.84, 0.84)
		add_child(visual_holder)

		visual = PopushokVisual.new()
		visual.species_id = species_id
		visual_holder.add_child(visual)
		visual.apply_species(species_id)
		visual.is_moving = true

		_area = Area2D.new()
		_area.name = "SootheArea"
		_area.collision_layer = 4
		_area.collision_mask = 0
		_area.input_pickable = true
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 44.0
		col.shape = shape
		col.position = Vector2(0.0, -6.0)
		_area.add_child(col)
		_area.input_event.connect(_on_area_input_event)
		add_child(_area)

	func _on_area_input_event(_vp: Node, event: InputEvent, _shape_idx: int) -> void:
		if state != BabyState.PANICKED or owner_event == null or not owner_event.is_event_active():
			return
		if owner_event.is_input_blocked():
			return
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				var p: Node2D = owner_event.get_active_player()
				if p != null and p.global_position.distance_to(global_position) <= CLICK_SOOTHE_RADIUS:
					get_viewport().set_input_as_handled()
					owner_event.soothe_baby(self, p)

	func get_prompt() -> String:
		if state != BabyState.PANICKED:
			return ""
		return "[E] Успокоить и обнять малыша!"

	func interact(player_node: Node) -> void:
		if state != BabyState.PANICKED or owner_event == null:
			return
		owner_event.soothe_baby(self, player_node as Node2D)

	func soothe(calm_line: String, is_tea_calm: bool = false) -> void:
		if state != BabyState.PANICKED:
			return
		state = BabyState.CALM_CELEBRATE
		_calm_hold_timer = 0.85 if not is_tea_calm else 0.70
		if _area != null:
			_area.collision_layer = 0
			_area.input_pickable = false
		if visual != null:
			visual.is_moving = false
			visual.play_action("drink_tea" if is_tea_calm else "greet", 0.85)
			visual.show_speech(calm_line, 3.0)
		queue_redraw()

	func tick(delta: float, paused: bool) -> void:
		if paused:
			return
		_clock += delta
		match state:
			BabyState.PANICKED:
				_tick_panicked(delta)
			BabyState.CALM_CELEBRATE:
				_calm_hold_timer -= delta
				if _calm_hold_timer <= 0.0:
					state = BabyState.HOPPING_HOME
					if visual != null:
						visual.is_moving = true
			BabyState.HOPPING_HOME:
				_tick_hopping_home(delta)
			BabyState.ARRIVED:
				pass
		queue_redraw()

	func _tick_panicked(delta: float) -> void:
		_dir_flip_timer -= delta
		if _dir_flip_timer <= 0.0:
			_dir_flip_timer = randf_range(1.6, 3.2)
			_orbit_dir = -_orbit_dir

		var jitter: float = 1.0 + 0.25 * sin(_clock * 6.5 + float(baby_index))
		_orbit_angle += _orbit_dir * orbit_speed * jitter * delta
		var r_wobble: float = orbit_radius + sin(_clock * 4.8 + float(baby_index) * 1.7) * 4.0
		var target := waypoint + Vector2(
			cos(_orbit_angle) * r_wobble,
			sin(_orbit_angle) * r_wobble * 0.68
		)
		var hop_y: float = -absf(sin(_clock * 11.5 + float(baby_index) * 1.3)) * 5.0
		position = position.lerp(target, minf(1.0, delta * 9.0))
		if visual_holder != null:
			visual_holder.position.y = hop_y

		var dx: float = position.x - _last_x
		_last_x = position.x
		if visual != null:
			visual.is_moving = true
			if absf(dx) > 0.06:
				visual.set_facing(dx)

		_puff_timer -= delta
		if _puff_timer <= 0.0:
			_puff_timer = randf_range(1.35, 2.35)
			if owner_event != null:
				var word: String = PUFF_COMIC_WORDS[(baby_index + randi()) % PUFF_COMIC_WORDS.size()]
				owner_event.spawn_puff_cloud(position + Vector2(-signf(dx) * 6.0, -7.0), puff_color, word)
			if visual != null and randf() < 0.45:
				visual.play_action("tummy_ache", 0.55)

		_speech_timer -= delta
		if _speech_timer <= 0.0:
			_speech_timer = randf_range(4.2, 6.2)
			if visual != null and not visual.is_speech_visible():
				var line: String = PANIC_SPEECH_LINES[(baby_index + randi()) % PANIC_SPEECH_LINES.size()]
				visual.show_speech(line, 2.5)

	func _tick_hopping_home(delta: float) -> void:
		var to_home: Vector2 = KINDERGARTEN_HOME_POS - position
		var dist: float = to_home.length()
		if dist <= 12.0:
			state = BabyState.ARRIVED
			if owner_event != null:
				owner_event.spawn_heart_burst(position + Vector2(0.0, -10.0), 5)
			visible = false
			return
		var dir: Vector2 = to_home / dist
		var step: float = minf(dist, 72.0 * delta)
		position += dir * step
		if visual_holder != null:
			visual_holder.position.y = -absf(sin(_clock * 12.5)) * 5.5
		if visual != null:
			visual.is_moving = true
			visual.set_facing(dir.x)
		_trail_timer -= delta
		if _trail_timer <= 0.0:
			_trail_timer = 0.28
			if owner_event != null:
				owner_event.spawn_heart_burst(position + Vector2(0.0, -10.0), 1)

	func _draw() -> void:
		if not visible:
			return
		# Grounded shadow beneath bouncing baby
		var sh_col := Color(0.08, 0.19, 0.07, 0.26)
		for dy: int in range(-3, 4):
			var hw: float = floorf(8.0 * sqrt(maxf(0.0, 1.0 - pow(float(dy) / 3.2, 2.0))))
			if hw >= 1.0:
				draw_rect(Rect2(-hw, float(dy) + 1.0, hw * 2.0, 1.0), sh_col)

		# Pulsing golden rescue beacon ring under panicked baby paws
		if state == BabyState.PANICKED:
			var pulse: float = 0.62 + 0.38 * sin(_clock * 5.5 + float(baby_index))
			var ring_pts := PackedVector2Array()
			for i: int in range(21):
				var a: float = (float(i) / 20.0) * TAU
				ring_pts.append(Vector2(cos(a) * (13.0 + pulse * 2.0), sin(a) * (6.2 + pulse * 1.0)))
			draw_polyline(ring_pts, Color(1.0, 0.88, 0.38, 0.42 + 0.32 * pulse), 1.6, false)


class PeaChaosVfxLayer extends Node2D:
	## World-space VFX renderer for translucent pastel «ПУХ-БЫХ!» clouds,
	## soothing pixel hearts, celebratory stars, and subtle golden directional arrows.
	var owner_event: PeaChaosEvent

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = 22

	func _draw() -> void:
		if owner_event != null and is_instance_valid(owner_event):
			owner_event._draw_world_vfx(self)


var _vfx_layer: PeaChaosVfxLayer
var _babies: Array[PanickedBabyNode] = []
var _puff_clouds: Array[Dictionary] = []
var _hearts: Array[Dictionary] = []
var _stars: Array[Dictionary] = []

var _hud_layer: CanvasLayer
var _tracker_panel: PanelContainer
var _tracker_label: Label
var _heart_pips: Array[Control] = []
var _timer_fill: ColorRect
var _timer_track_w: float = 340.0

var _offer_panel: PanelContainer
var _offer_visible: bool = false
var _offer_timer: float = 0.0

var _active: bool = false
var _ending_banner_timer: float = 0.0
var _time_left: float = EVENT_DURATION_SEC
var _rescued_count: int = 0
var _player_ref: Node2D
var _clock: float = 0.0
var _arrow_angle: float = 0.0
var _arrow_has_angle: bool = false

var _ui_modal_open: bool = false
var _dialogue_open: bool = false
var _cutscene_open: bool = false

var _last_evening_offer_day: int = -1
var _evening_check_timer: float = -1.0


func _init() -> void:
	name = "PeaChaosEvent"
	y_sort_enabled = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _ready() -> void:
	y_sort_enabled = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	_vfx_layer = PeaChaosVfxLayer.new()
	_vfx_layer.name = "PeaChaosVfxLayer"
	_vfx_layer.owner_event = self
	add_child(_vfx_layer)

	_build_hud_ui()
	_connect_signals()


func _exit_tree() -> void:
	_disconnect_signals()
	cleanup_event()


func _connect_signals() -> void:
	if EventBus == null:
		return
	if EventBus.has_signal("pea_chaos_requested") and not EventBus.is_connected("pea_chaos_requested", _on_pea_chaos_requested):
		EventBus.connect("pea_chaos_requested", _on_pea_chaos_requested)
	if not EventBus.return_to_title_requested.is_connected(_on_cleanup_signal_noarg):
		EventBus.return_to_title_requested.connect(_on_cleanup_signal_noarg)
	if not EventBus.zone_changed.is_connected(_on_zone_changed):
		EventBus.zone_changed.connect(_on_zone_changed)
	if not EventBus.nest_enter_requested.is_connected(_on_nest_enter_requested):
		EventBus.nest_enter_requested.connect(_on_nest_enter_requested)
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
	if not EventBus.game_loaded.is_connected(_on_game_reset):
		EventBus.game_loaded.connect(_on_game_reset)
	if not EventBus.new_game_started.is_connected(_on_game_reset):
		EventBus.new_game_started.connect(_on_game_reset)
	if not EventBus.phase_changed.is_connected(_on_phase_changed):
		EventBus.phase_changed.connect(_on_phase_changed)


func _disconnect_signals() -> void:
	if EventBus == null:
		return
	if EventBus.has_signal("pea_chaos_requested") and EventBus.is_connected("pea_chaos_requested", _on_pea_chaos_requested):
		EventBus.disconnect("pea_chaos_requested", _on_pea_chaos_requested)
	if EventBus.return_to_title_requested.is_connected(_on_cleanup_signal_noarg):
		EventBus.return_to_title_requested.disconnect(_on_cleanup_signal_noarg)
	if EventBus.zone_changed.is_connected(_on_zone_changed):
		EventBus.zone_changed.disconnect(_on_zone_changed)
	if EventBus.nest_enter_requested.is_connected(_on_nest_enter_requested):
		EventBus.nest_enter_requested.disconnect(_on_nest_enter_requested)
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
	if EventBus.game_loaded.is_connected(_on_game_reset):
		EventBus.game_loaded.disconnect(_on_game_reset)
	if EventBus.new_game_started.is_connected(_on_game_reset):
		EventBus.new_game_started.disconnect(_on_game_reset)
	if EventBus.phase_changed.is_connected(_on_phase_changed):
		EventBus.phase_changed.disconnect(_on_phase_changed)


func _on_pea_chaos_requested(player_arg: Variant = null) -> void:
	var p_ref: Node2D = (player_arg as Node2D) if (player_arg is Node2D and is_instance_valid(player_arg)) else null
	start_event(p_ref)


func _on_cleanup_signal_noarg() -> void:
	cleanup_event()


func _on_zone_changed(zone_id: String) -> void:
	if zone_id != "village":
		cleanup_event()


func _on_nest_enter_requested(_nest_id: String, _variant: String, _return_pos: Vector2) -> void:
	cleanup_event()


func _on_game_reset() -> void:
	cleanup_event()
	_last_evening_offer_day = -1
	_evening_check_timer = -1.0


func _on_ui_modal_changed(is_blocking: bool) -> void:
	_ui_modal_open = is_blocking
	if is_blocking:
		_hide_evening_offer()
	_sync_hud_visibility()


func _on_dialogue_requested(_id: String, _npc: Node) -> void:
	_dialogue_open = true
	_hide_evening_offer()
	_sync_hud_visibility()


func _on_dialogue_closed() -> void:
	_dialogue_open = false
	_sync_hud_visibility()


func _on_cutscene_requested(_cid: String) -> void:
	_cutscene_open = true
	_hide_evening_offer()
	_sync_hud_visibility()


func _on_cutscene_finished(_cid: String) -> void:
	_cutscene_open = false
	_sync_hud_visibility()


func _on_phase_changed(phase: String) -> void:
	if phase == "evening":
		if TimeSystem.total_days != _last_evening_offer_day and not _active:
			_evening_check_timer = randf_range(EVENING_OFFER_DELAY_MIN, EVENING_OFFER_DELAY_MAX)
	else:
		_evening_check_timer = -1.0
		_hide_evening_offer()


func is_event_active() -> bool:
	return _active


func is_input_blocked() -> bool:
	return _ui_modal_open or _dialogue_open or _cutscene_open


func get_active_player() -> Node2D:
	if _player_ref != null and is_instance_valid(_player_ref) and _player_ref.is_visible_in_tree():
		return _player_ref
	if not is_inside_tree():
		return null
	for p: Node in get_tree().get_nodes_in_group("player"):
		if p != null and is_instance_valid(p) and p is Node2D and (p as Node2D).is_visible_in_tree():
			_player_ref = p as Node2D
			return _player_ref
	return null


func get_dynamic_lights() -> Array[Dictionary]:
	var lights: Array[Dictionary] = []
	if not _active or not is_visible_in_tree():
		return lights
	for baby: PanickedBabyNode in _babies:
		if is_instance_valid(baby) and baby.visible and baby.state == PanickedBabyNode.BabyState.PANICKED:
			var pulse: float = 0.84 + 0.16 * sin(_clock * 4.4 + float(baby.baby_index))
			lights.append({
				"pos": baby.global_position + Vector2(0.0, -8.0),
				"radius": 44.0,
				"color": Color(1.00, 0.88, 0.48, 1.0),
				"strength": 0.66 * pulse,
			})
	return lights


# ==============================================================================
# PUBLIC START & CLEANUP
# ==============================================================================

func start_event(player_ref: Node2D = null) -> bool:
	if _active:
		return false
	if not is_visible_in_tree():
		return false

	_hide_evening_offer()
	_clear_babies_and_vfx()

	_player_ref = player_ref if (player_ref != null and is_instance_valid(player_ref)) else get_active_player()
	_active = true
	_ending_banner_timer = 0.0
	_time_left = EVENT_DURATION_SEC
	_rescued_count = 0
	_arrow_has_angle = false
	_last_evening_offer_day = TimeSystem.total_days

	for i: int in range(BABY_SPECS.size()):
		var spec: Dictionary = BABY_SPECS[i]
		var baby := PanickedBabyNode.new()
		baby.name = "PeaChaosBaby_%d_%s" % [i, str(spec.get("species_id", "baby"))]
		baby.setup(self, i, spec)
		add_child(baby)
		_babies.append(baby)

	AudioSystem.play_pea_mischief_pop()
	AudioSystem.play_baby_peep()
	EventBus.toast_message.emit("★ Гороховый переполох! 5 малышей объелись горошка у площади — успокой их до прихода Хозяина Болот!")
	_refresh_tracker_ui()
	_sync_hud_visibility()
	return true


func cleanup_event() -> void:
	_active = false
	_ending_banner_timer = 0.0
	_time_left = EVENT_DURATION_SEC
	_rescued_count = 0
	_arrow_has_angle = false
	_hide_evening_offer()
	_clear_babies_and_vfx()
	if _tracker_panel != null:
		_tracker_panel.visible = false


func _clear_babies_and_vfx() -> void:
	for baby: PanickedBabyNode in _babies:
		if is_instance_valid(baby):
			baby.queue_free()
	_babies.clear()

	for cloud: Dictionary in _puff_clouds:
		var wn_raw: Variant = cloud.get("word_node", null)
		if wn_raw is Node and is_instance_valid(wn_raw):
			(wn_raw as Node).queue_free()
	_puff_clouds.clear()
	_hearts.clear()
	_stars.clear()
	if _vfx_layer != null:
		_vfx_layer.queue_redraw()


# ==============================================================================
# HUD RIBBON & RARE EVENING INVITE BANNER
# ==============================================================================

func _build_hud_ui() -> void:
	_hud_layer = CanvasLayer.new()
	_hud_layer.name = "PeaChaosHudLayer"
	_hud_layer.layer = 12
	add_child(_hud_layer)

	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_layer.add_child(root)

	# 1. Top-Center Sleek 16-bit Carved-Oak Active Event Tracker Ribbon
	var top_center := CenterContainer.new()
	top_center.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_center.offset_top = 86.0
	top_center.offset_bottom = 96.0
	top_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(top_center)

	_tracker_panel = PanelContainer.new()
	_tracker_panel.name = "PeaChaosTrackerRibbon"
	_tracker_panel.visible = false
	_tracker_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_tracker_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tracker_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(18, 9))
	top_center.add_child(_tracker_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 5)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tracker_panel.add_child(vbox)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(row)

	_tracker_label = PopuhovoTheme.make_label(
		"★ Гороховый переполох · Успокоено: 0 / 5 · До прихода Хозяина: 50с · Подбеги и нажми [E]",
		15,
		PopuhovoTheme.CREAM_LIGHT,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	_tracker_label.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_tracker_label.add_theme_color_override("font_outline_color", Color(0.14, 0.06, 0.02, 0.94))
	_tracker_label.add_theme_constant_override("outline_size", 2)
	_tracker_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_tracker_label)

	var pips_row := HBoxContainer.new()
	pips_row.add_theme_constant_override("separation", 4)
	pips_row.alignment = BoxContainer.ALIGNMENT_CENTER
	pips_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(pips_row)

	_heart_pips.clear()
	for i: int in range(BABY_SPECS.size()):
		var pip := Panel.new()
		pip.custom_minimum_size = Vector2(12.0, 12.0)
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pip.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.28, 0.17, 0.10, 0.92)
		sb.border_color = Color(0.84, 0.66, 0.34, 0.90)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(5)
		pip.add_theme_stylebox_override("panel", sb)
		pips_row.add_child(pip)
		_heart_pips.append(pip)

	# Sleek countdown bar along the bottom of the oak ribbon
	var bar_center := CenterContainer.new()
	bar_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(bar_center)

	var bar_bg := ColorRect.new()
	bar_bg.custom_minimum_size = Vector2(_timer_track_w, 6.0)
	bar_bg.color = Color(0.14, 0.08, 0.04, 0.92)
	bar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_center.add_child(bar_bg)

	_timer_fill = ColorRect.new()
	_timer_fill.position = Vector2(1.0, 1.0)
	_timer_fill.size = Vector2(_timer_track_w - 2.0, 4.0)
	_timer_fill.color = Color(0.99, 0.84, 0.36, 1.0)
	_timer_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_bg.add_child(_timer_fill)

	# 2. Optional Non-Blocking Rare Clear-Evening Invite Banner (1-click / [H] start)
	var offer_center := CenterContainer.new()
	offer_center.set_anchors_preset(Control.PRESET_TOP_WIDE)
	offer_center.offset_top = 86.0
	offer_center.offset_bottom = 96.0
	offer_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(offer_center)

	_offer_panel = PanelContainer.new()
	_offer_panel.name = "PeaChaosOfferBanner"
	_offer_panel.visible = false
	_offer_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_offer_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_offer_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(16, 8))
	offer_center.add_child(_offer_panel)

	var offer_row := HBoxContainer.new()
	offer_row.add_theme_constant_override("separation", 10)
	offer_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_offer_panel.add_child(offer_row)

	var offer_lbl := PopuhovoTheme.make_label(
		"★ Ясный вечер: малыши нашли стручки горошка у площади!",
		14,
		PopuhovoTheme.GOLD_ACCENT,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	offer_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	offer_lbl.add_theme_color_override("font_outline_color", Color(0.14, 0.06, 0.02, 0.92))
	offer_lbl.add_theme_constant_override("outline_size", 1)
	offer_row.add_child(offer_lbl)

	var help_btn: Button = PopuhovoTheme.make_hud_pill_button("Помочь! [H]", "", 13, Vector2(118.0, 30.0), false, 8)
	help_btn.pressed.connect(func() -> void:
		_hide_evening_offer()
		start_event(get_active_player())
	)
	offer_row.add_child(help_btn)

	var later_btn: Button = PopuhovoTheme.make_hud_pill_button("Позже", "", 12, Vector2(68.0, 30.0), true, 6)
	later_btn.pressed.connect(_hide_evening_offer)
	offer_row.add_child(later_btn)


func _sync_hud_visibility() -> void:
	var blocked: bool = is_input_blocked() or not is_visible_in_tree()
	if _tracker_panel != null:
		_tracker_panel.visible = (_active or _ending_banner_timer > 0.0) and not blocked
	if _offer_panel != null:
		_offer_panel.visible = _offer_visible and not _active and not blocked


func _show_evening_offer() -> void:
	if _active or is_input_blocked() or not is_visible_in_tree():
		return
	_offer_visible = true
	_offer_timer = EVENING_OFFER_LIFETIME
	_sync_hud_visibility()
	AudioSystem.play_chirp("snezhik")
	EventBus.toast_message.emit("★ Вечерний «Гороховый переполох»! Нажми [H] или кнопку сверху, чтобы успокоить малышей!")


func _hide_evening_offer() -> void:
	_offer_visible = false
	_offer_timer = 0.0
	if _offer_panel != null:
		_offer_panel.visible = false


func _refresh_tracker_ui() -> void:
	if _tracker_label == null:
		return
	var secs: int = maxi(0, int(ceilf(_time_left)))
	_tracker_label.text = "★ Гороховый переполох · Успокоено: %d / %d · До прихода Хозяина: %dс · Подбеги и нажми [E]" % [
		_rescued_count,
		BABY_SPECS.size(),
		secs,
	]
	if _time_left <= 12.0 and _active:
		_tracker_label.add_theme_color_override("font_color", Color(1.00, 0.78, 0.46, 1.0))
	else:
		_tracker_label.add_theme_color_override("font_color", PopuhovoTheme.CREAM_LIGHT)

	for i: int in range(_heart_pips.size()):
		var pip: Control = _heart_pips[i]
		var sb := StyleBoxFlat.new()
		if i < _rescued_count:
			sb.bg_color = Color(1.00, 0.44, 0.64, 1.0)
			sb.border_color = Color(1.00, 0.92, 0.52, 1.0)
		else:
			sb.bg_color = Color(0.26, 0.16, 0.09, 0.92)
			sb.border_color = Color(0.76, 0.58, 0.30, 0.85)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(5)
		pip.add_theme_stylebox_override("panel", sb)

	if _timer_fill != null:
		var ratio: float = clampf(_time_left / EVENT_DURATION_SEC, 0.0, 1.0)
		_timer_fill.size.x = maxf(0.0, (_timer_track_w - 2.0) * ratio)
		if ratio < 0.25:
			_timer_fill.color = Color(1.00, 0.56, 0.38, 1.0)
		else:
			_timer_fill.color = Color(0.99, 0.85, 0.38, 1.0)


# ==============================================================================
# INPUT & UPDATE LOOP
# ==============================================================================

func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or is_input_blocked():
		return

	if _offer_visible and not _active:
		if event is InputEventKey:
			var ke := event as InputEventKey
			if ke.pressed and not ke.echo and ke.keycode == KEY_H:
				get_viewport().set_input_as_handled()
				_hide_evening_offer()
				start_event(get_active_player())
		return

	if not _active:
		return

	if event.is_action_pressed("interact") or event.is_action_pressed("puff"):
		var player_node: Node2D = get_active_player()
		if player_node == null:
			return
		var nearest: PanickedBabyNode = _find_nearest_panicked_baby(player_node.global_position)
		if nearest != null and player_node.global_position.distance_to(nearest.global_position) <= INTERACT_SOOTHE_RADIUS:
			get_viewport().set_input_as_handled()
			soothe_baby(nearest, player_node)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		_sync_hud_visibility()
		return

	_clock += delta
	var paused: bool = is_input_blocked()

	# Rare clear-evening optional offer check (never interrupts modals/cutscenes/tutorial)
	if not _active and not paused:
		_tick_evening_auto_offer(delta)

	# Ending celebration ribbon fade-out while babies finish hopping home
	if not _active and _ending_banner_timer > 0.0:
		if not paused:
			_ending_banner_timer = maxf(0.0, _ending_banner_timer - delta)
			for baby: PanickedBabyNode in _babies:
				if is_instance_valid(baby):
					baby.tick(delta, false)
			_tick_vfx(delta)
			if _ending_banner_timer <= 0.0:
				_clear_babies_and_vfx()
		_sync_hud_visibility()
		if _vfx_layer != null:
			_vfx_layer.queue_redraw()
		return

	if not _active:
		return

	_sync_hud_visibility()
	if paused:
		return

	_time_left = maxf(0.0, _time_left - delta)
	_refresh_tracker_ui()

	var player_node: Node2D = get_active_player()
	for baby: PanickedBabyNode in _babies:
		if not is_instance_valid(baby):
			continue
		baby.tick(delta, false)
		if (
			baby.state == PanickedBabyNode.BabyState.PANICKED
			and player_node != null
			and player_node.global_position.distance_to(baby.global_position) <= AUTO_HUG_RADIUS
		):
			soothe_baby(baby, player_node)

	_tick_vfx(delta)
	_update_arrow_smoothing(delta, player_node)
	if _vfx_layer != null:
		_vfx_layer.queue_redraw()

	if _active and _time_left <= 0.0 and _rescued_count < BABY_SPECS.size():
		_finish_timeout()


func _tick_evening_auto_offer(delta: float) -> void:
	if _offer_visible:
		_offer_timer -= delta
		if _offer_timer <= 0.0:
			_hide_evening_offer()
		return

	if TimeSystem.get_phase() != "evening" or TimeSystem.weather_id != "clear":
		_evening_check_timer = -1.0
		return
	if TimeSystem.total_days == _last_evening_offer_day:
		return
	if not FluffSystem.intro_seen and FluffSystem.story_stage < 2:
		return

	if _evening_check_timer < 0.0:
		_evening_check_timer = randf_range(EVENING_OFFER_DELAY_MIN, EVENING_OFFER_DELAY_MAX)
	_evening_check_timer -= delta
	if _evening_check_timer <= 0.0:
		_last_evening_offer_day = TimeSystem.total_days
		_evening_check_timer = -1.0
		if randf() <= EVENING_OFFER_CHANCE:
			_show_evening_offer()


func _find_nearest_panicked_baby(from_pos: Vector2) -> PanickedBabyNode:
	var best: PanickedBabyNode = null
	var best_d2: float = INF
	for baby: PanickedBabyNode in _babies:
		if not is_instance_valid(baby) or baby.state != PanickedBabyNode.BabyState.PANICKED:
			continue
		var d2: float = from_pos.distance_squared_to(baby.global_position)
		if d2 < best_d2:
			best_d2 = d2
			best = baby
	return best


func _update_arrow_smoothing(delta: float, player_node: Node2D) -> void:
	if player_node == null:
		return
	var nearest: PanickedBabyNode = _find_nearest_panicked_baby(player_node.global_position)
	if nearest == null:
		return
	var target_ang: float = (nearest.global_position - player_node.global_position).angle()
	if not _arrow_has_angle:
		_arrow_angle = target_ang
		_arrow_has_angle = true
	else:
		_arrow_angle = lerp_angle(_arrow_angle, target_ang, minf(1.0, delta * 11.0))


# ==============================================================================
# SOOTHING, VICTORY & WARM TIMEOUT
# ==============================================================================

func soothe_baby(baby: PanickedBabyNode, player_node: Node2D = null) -> void:
	if not _active or baby == null or not is_instance_valid(baby):
		return
	if baby.state != PanickedBabyNode.BabyState.PANICKED:
		return

	var line: String = CALM_SPEECH_LINES[_rescued_count % CALM_SPEECH_LINES.size()]
	_rescued_count += 1
	baby.soothe(line, false)

	if player_node != null and player_node.has_method("play_interaction_emote"):
		player_node.call("play_interaction_emote", "greet", 0.55, baby.global_position)

	AudioSystem.play_baby_peep()
	AudioSystem.play_pea_mischief_pop()
	spawn_heart_burst(baby.position + Vector2(0.0, -12.0), 8)
	spawn_star_burst(baby.position + Vector2(0.0, -12.0), 6)
	_refresh_tracker_ui()

	if _rescued_count >= BABY_SPECS.size():
		_finish_victory()


func _finish_victory() -> void:
	_active = false
	_ending_banner_timer = 3.6

	AudioSystem.play_celebrate_chord()
	var win_res: Dictionary = {}
	if FluffSystem != null and FluffSystem.has_method("record_pea_chaos_win"):
		var raw_res: Variant = FluffSystem.call("record_pea_chaos_win", _rescued_count)
		if typeof(raw_res) == TYPE_DICTIONARY:
			win_res = raw_res as Dictionary
	elif FluffSystem != null:
		FluffSystem.change_fluffiness(15)

	var p: Node2D = get_active_player()
	if p != null:
		spawn_star_burst(to_local(p.global_position) + Vector2(0.0, -12.0), 16)
		spawn_heart_burst(to_local(p.global_position) + Vector2(0.0, -14.0), 8)
	spawn_star_burst(Vector2(822.0, 588.0), 14)

	if _tracker_label != null:
		_tracker_label.text = "✦ Гороховый переполох улажен! Все 5 малышей успокоены и бегут к Гнездюху!"
		_tracker_label.add_theme_color_override("font_color", PopuhovoTheme.GOLD_ACCENT)
	if _timer_fill != null:
		_timer_fill.size.x = _timer_track_w - 2.0
		_timer_fill.color = Color(0.56, 0.96, 0.72, 1.0)

	var reward_btns: int = int(win_res.get("reward_buttons", 0))
	var reward_pods: int = int(win_res.get("pea_pods", 0))
	var bonus_txt: String = " (+%d пуг., +%d сладкого горошка!)" % [reward_btns, reward_pods] if reward_btns > 0 else " (+15 пушистости!)"
	EventBus.toast_message.emit(
		"★ Хозяин Болот: «Ого, все 5 малышей уже мирно сопят у Гнездюха! Вот это крылышки, Уголёк!»" + bonus_txt
	)


func _finish_timeout() -> void:
	_active = false
	_ending_banner_timer = 3.6

	AudioSystem.play_flute_melody([523.25, 659.25, 587.33, 440.0], 0.11)
	var partial_fluff: int = 5 + _rescued_count * 2
	if FluffSystem != null:
		FluffSystem.change_fluffiness(partial_fluff)
		if FluffSystem.has_method("record_pea_chaos_partial"):
			FluffSystem.call("record_pea_chaos_partial", _rescued_count)

	var tea_idx: int = 0
	for baby: PanickedBabyNode in _babies:
		if is_instance_valid(baby) and baby.state == PanickedBabyNode.BabyState.PANICKED:
			var t_line: String = TIMEOUT_TEA_LINES[tea_idx % TIMEOUT_TEA_LINES.size()]
			tea_idx += 1
			baby.soothe(t_line, true)
			spawn_puff_cloud(baby.position + Vector2(0.0, -10.0), Color(0.98, 0.96, 0.80, 0.88), "ЧАЁК!")
			spawn_heart_burst(baby.position + Vector2(0.0, -12.0), 4)

	if _tracker_label != null:
		_tracker_label.text = "✦ Хозяин Болот принёс ромашковый чай! Успокоено %d / %d — все малыши улыбаются!" % [
			_rescued_count,
			BABY_SPECS.size(),
		]
		_tracker_label.add_theme_color_override("font_color", Color(1.00, 0.90, 0.62, 1.0))

	EventBus.toast_message.emit(
		"★ Хозяин Болот прибыл с чайником ромашкового чая! Успокоено %d из 5 — малыши уже хихикают и бегут спать (+%d пушистости)!" % [
			_rescued_count,
			partial_fluff,
		]
	)


# ==============================================================================
# WORLD VFX: PUFF CLOUDS, HEARTS, CELEBRATORY STARS & DIRECTIONAL ARROWS
# ==============================================================================

func spawn_puff_cloud(local_pos: Vector2, col: Color, comic_word: String) -> void:
	while _puff_clouds.size() >= 24:
		var old: Dictionary = _puff_clouds.pop_front()
		var old_w: Variant = old.get("word_node", null)
		if old_w is Node and is_instance_valid(old_w):
			(old_w as Node).queue_free()

	var word_node := ComicWordNode.new()
	word_node.position = local_pos + Vector2(0.0, -8.0)
	var text_col := Color(0.18, 0.42, 0.18, 1.0) if comic_word != "ЧАЁК!" else Color(0.46, 0.30, 0.10, 1.0)
	word_node.setup(comic_word, text_col)
	add_child(word_node)

	_puff_clouds.append({
		"pos": local_pos,
		"vel": Vector2(randf_range(-8.0, 8.0), randf_range(-16.0, -11.0)),
		"age": 0.0,
		"life": randf_range(0.95, 1.30),
		"radius": randf_range(5.5, 8.0),
		"col": col,
		"word_node": word_node,
	})


func spawn_heart_burst(local_pos: Vector2, count: int) -> void:
	var h_cols: Array[Color] = [
		Color(1.00, 0.46, 0.66, 1.0),
		Color(1.00, 0.68, 0.80, 1.0),
		Color(1.00, 0.86, 0.46, 1.0),
	]
	for i: int in range(count):
		var ang: float = randf_range(-PI * 0.92, -PI * 0.08)
		var spd: float = randf_range(12.0, 28.0)
		_hearts.append({
			"pos": local_pos + Vector2(randf_range(-6.0, 6.0), randf_range(-4.0, 4.0)),
			"vel": Vector2(cos(ang) * spd, sin(ang) * spd - 10.0),
			"age": 0.0,
			"life": randf_range(0.75, 1.25),
			"col": h_cols[i % h_cols.size()],
		})


func spawn_star_burst(local_pos: Vector2, count: int) -> void:
	for i: int in range(count):
		var ang: float = (float(i) / maxf(1.0, float(count))) * TAU + randf_range(-0.22, 0.22)
		var spd: float = randf_range(20.0, 48.0)
		_stars.append({
			"pos": local_pos,
			"vel": Vector2(cos(ang) * spd, sin(ang) * spd * 0.78 - 18.0),
			"age": 0.0,
			"life": randf_range(0.85, 1.45),
			"col": CELEBRATE_COLORS[i % CELEBRATE_COLORS.size()],
			"size": 2.0 if (i % 2 == 0) else 1.0,
		})


func _tick_vfx(delta: float) -> void:
	for i: int in range(_puff_clouds.size() - 1, -1, -1):
		var c: Dictionary = _puff_clouds[i]
		var age: float = float(c["age"]) + delta
		var life: float = float(c["life"])
		if age >= life:
			var wn_raw: Variant = c.get("word_node", null)
			if wn_raw is Node and is_instance_valid(wn_raw):
				(wn_raw as Node).queue_free()
			_puff_clouds.remove_at(i)
			continue
		var pos: Vector2 = c["pos"] as Vector2
		var vel: Vector2 = c["vel"] as Vector2
		pos += vel * delta
		vel *= pow(0.32, delta)
		c["pos"] = pos
		c["vel"] = vel
		c["age"] = age
		var wn_v: Variant = c.get("word_node", null)
		if wn_v is ComicWordNode and is_instance_valid(wn_v):
			var wn: ComicWordNode = wn_v as ComicWordNode
			var p: float = age / maxf(0.01, life)
			wn.position = pos + Vector2(0.0, -7.0 - p * 6.0)
			wn.modulate.a = sin((1.0 - p) * PI * 0.5)

	for i: int in range(_hearts.size() - 1, -1, -1):
		var h: Dictionary = _hearts[i]
		var age: float = float(h["age"]) + delta
		if age >= float(h["life"]):
			_hearts.remove_at(i)
			continue
		var pos: Vector2 = h["pos"] as Vector2
		var vel: Vector2 = h["vel"] as Vector2
		pos += vel * delta
		vel.x *= pow(0.4, delta)
		h["pos"] = pos
		h["vel"] = vel
		h["age"] = age

	for i: int in range(_stars.size() - 1, -1, -1):
		var s: Dictionary = _stars[i]
		var age: float = float(s["age"]) + delta
		if age >= float(s["life"]):
			_stars.remove_at(i)
			continue
		var pos: Vector2 = s["pos"] as Vector2
		var vel: Vector2 = s["vel"] as Vector2
		vel.y += 28.0 * delta
		pos += vel * delta
		s["pos"] = pos
		s["vel"] = vel
		s["age"] = age


func _draw_world_vfx(ci: CanvasItem) -> void:
	# 1. Translucent pastel «ПУХ-БЫХ!» puff clouds
	for c: Dictionary in _puff_clouds:
		var p: float = float(c["age"]) / maxf(0.01, float(c["life"]))
		var alpha: float = sin((1.0 - p) * PI * 0.5) * 0.82
		var pos: Vector2 = c["pos"] as Vector2
		var r: float = float(c["radius"]) * (0.75 + 0.55 * p)
		var base: Color = c["col"] as Color
		var fill := Color(base.r, base.g, base.b, alpha * 0.65)
		var core := Color(1.0, 1.0, 0.96, alpha * 0.72)
		ci.draw_circle(pos, r, fill)
		ci.draw_circle(pos + Vector2(-r * 0.52, 1.0), r * 0.72, fill)
		ci.draw_circle(pos + Vector2(r * 0.54, 0.5), r * 0.68, fill)
		ci.draw_circle(pos + Vector2(0.0, -r * 0.28), r * 0.50, core)

	# 2. Floating happy pixel hearts
	for h: Dictionary in _hearts:
		var p: float = float(h["age"]) / maxf(0.01, float(h["life"]))
		var a: float = sin((1.0 - p) * PI * 0.5)
		var base_c: Color = h["col"] as Color
		var col := Color(base_c.r, base_c.g, base_c.b, a)
		var pt: Vector2 = h["pos"] as Vector2
		var cx: float = floorf(pt.x)
		var cy: float = floorf(pt.y)
		ci.draw_rect(Rect2(cx - 2.0, cy - 2.0, 2.0, 2.0), col)
		ci.draw_rect(Rect2(cx + 1.0, cy - 2.0, 2.0, 2.0), col)
		ci.draw_rect(Rect2(cx - 3.0, cy - 1.0, 7.0, 2.0), col)
		ci.draw_rect(Rect2(cx - 2.0, cy + 1.0, 5.0, 1.0), col)
		ci.draw_rect(Rect2(cx - 1.0, cy + 2.0, 3.0, 1.0), col)
		ci.draw_rect(Rect2(cx, cy + 3.0, 1.0, 1.0), col)

	# 3. Celebratory twinkling stars
	for s: Dictionary in _stars:
		var p: float = float(s["age"]) / maxf(0.01, float(s["life"]))
		var a: float = sin((1.0 - p) * PI * 0.5)
		var base_c: Color = s["col"] as Color
		var col := Color(base_c.r, base_c.g, base_c.b, a)
		var pt: Vector2 = s["pos"] as Vector2
		var cx: float = floorf(pt.x)
		var cy: float = floorf(pt.y)
		var r: float = float(s["size"])
		ci.draw_rect(Rect2(cx, cy - r, 1.0, r * 2.0 + 1.0), col)
		ci.draw_rect(Rect2(cx - r, cy, r * 2.0 + 1.0, 1.0), col)
		ci.draw_rect(Rect2(cx, cy, 1.0, 1.0), Color(1.0, 1.0, 0.96, a))

	# 4. Subtle directional golden sparkle arrow pointing from player toward nearest unsoothed baby
	if not _active or is_input_blocked():
		return
	var player_node: Node2D = get_active_player()
	if player_node == null:
		return
	var nearest: PanickedBabyNode = _find_nearest_panicked_baby(player_node.global_position)
	if nearest == null:
		return
	var p_local: Vector2 = to_local(player_node.global_position) + Vector2(0.0, -8.0)
	var dist_nearest: float = player_node.global_position.distance_to(nearest.global_position)
	if dist_nearest >= 48.0:
		var dir: Vector2 = Vector2(cos(_arrow_angle), sin(_arrow_angle))
		var perp: Vector2 = Vector2(-dir.y, dir.x)
		var bob: float = sin(_clock * 6.0) * 2.4
		var tip: Vector2 = p_local + dir * (33.0 + bob)
		var base_l: Vector2 = p_local + dir * (25.0 + bob) + perp * 4.8
		var base_r: Vector2 = p_local + dir * (25.0 + bob) - perp * 4.8
		var notch: Vector2 = p_local + dir * (27.5 + bob)
		var pulse: float = 0.78 + 0.22 * sin(_clock * 5.2)

		# Soft golden halo + crisp 16-bit chevron arrow
		ci.draw_circle(tip - dir * 3.0, 7.5, Color(1.0, 0.88, 0.36, 0.24 * pulse))
		var ol_pts := PackedVector2Array([tip + dir * 1.4, base_l + perp * 1.0 - dir * 1.0, notch - dir * 1.2, base_r - perp * 1.0 - dir * 1.0])
		ci.draw_colored_polygon(ol_pts, Color(0.28, 0.15, 0.04, 0.90))
		var fill_pts := PackedVector2Array([tip, base_l, notch, base_r])
		ci.draw_colored_polygon(fill_pts, Color(1.0, 0.88, 0.36, 0.96))
		ci.draw_circle(tip - dir * 2.5, 1.4, Color(1.0, 0.99, 0.86, 0.95))

		# Twinkling golden trail motes behind the arrow
		for t_i: int in range(3):
			var d_off: float = 16.0 + float(t_i) * 3.4 + fmod(_clock * 14.0, 3.4)
			var mp: Vector2 = p_local + dir * d_off
			var ma: float = (0.45 + 0.45 * sin(_clock * 7.0 + float(t_i) * 1.4)) * (0.55 + 0.45 * (float(t_i) / 2.0))
			ci.draw_rect(Rect2(floorf(mp.x), floorf(mp.y), 2.0, 2.0), Color(1.0, 0.94, 0.56, ma))

	# Subtle distant directional sparkle pips for other unsoothed babies
	for baby: PanickedBabyNode in _babies:
		if not is_instance_valid(baby) or baby == nearest or baby.state != PanickedBabyNode.BabyState.PANICKED:
			continue
		var delta_v: Vector2 = baby.global_position - player_node.global_position
		if delta_v.length() < 90.0:
			continue
		var b_dir: Vector2 = delta_v.normalized()
		var pip_pos: Vector2 = p_local + b_dir * 24.0
		var tw: float = 0.48 + 0.42 * sin(_clock * 4.5 + float(baby.baby_index) * 1.7)
		ci.draw_circle(pip_pos, 3.0, Color(1.0, 0.86, 0.42, 0.25 * tw))
		ci.draw_rect(Rect2(floorf(pip_pos.x - 1.0), floorf(pip_pos.y - 1.0), 2.0, 2.0), Color(1.0, 0.95, 0.64, 0.85 * tw))
