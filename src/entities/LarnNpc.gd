class_name LarnNpc
extends StaticBody2D

## Ларн (Larn): ancient ice-dragon guardian of Dragon Castle, calm architect,
## keeper of moonlit chronicles, frost crystals, and races beneath the chandelier.

const SPRITE_PATH := "res://assets/original/sprites/species/larn_anim_sheet.png"
const TEX_ANIM: Texture2D = preload("res://assets/original/sprites/species/larn_anim_sheet.png")
const NpcEmoteBubbleScript := preload("res://src/entities/NpcEmoteBubble.gd")
const SPEECH_ANCHOR := Vector2(0.0, -70.0)
const STROLL_SPEED := 26.0
const PROXIMITY_PAUSE_DIST := 50.0
const STROLL_OFFSETS: Array[Vector2] = [
	Vector2.ZERO,
	Vector2(-26.0, 14.0),
	Vector2(24.0, 18.0),
	Vector2(8.0, -6.0),
]
const IDLE_FRAMES: Array[int] = [0, 1, 0, 2, 3, 1]
const IDLE_FRAME_DURS: Array[float] = [0.76, 0.64, 0.68, 0.22, 0.72, 0.62]

const AMBIENT_LINES: Array[String] = [
	"Я храню то, что дороже вечности...",
	"Пироги Оци опять приманили гостей...",
	"Кристалл холода ждёт на балконе.",
]
const AMBIENT_LINES_CORONATED: Array[String] = [
	"Я записал день Золотой Коронации в ледяную летопись замка.",
	"Золотая корона к лицу тебе — и в этих залах стало вдвое теплее.",
	"Дружба, скреплённая под люстрой замка, переживёт любые метели.",
	"Даже северный кристалл сияет мягче, когда в гости заходит Золотой Король.",
]
const VN_AMBIENT_LINES: Array[Dictionary] = [
	{"flag": "vn_barrier_study", "line": "Руны Барьера, о которых мы говорили с Хозяином болот, засияли ещё спокойнее."},
	{"flag": "vn_castle_banquet_cozy", "line": "Тихий ужин с пирогом Оци и сказками у камина — лучший вечер в этом веке."},
	{"flag": "vn_castle_banquet_grand", "line": "Оци всё ещё планирует твой бал под люстрой… придётся прикрывать свитки от искр."},
	{"flag": "vn_castle_banquet_opera", "line": "Мы с Оци уже пишем четвёртый акт нашей замковой оперы в стихах!"},
	{"flag": "vn_dungeon_bridge_lore", "line": "Самоцветные скрижали из Подземелья стали украшением моей библиотеки."},
]

var species_id: String = "larn"
var _sprite: Sprite2D
var _interact_area: Area2D
var _embers: CPUParticles2D
var _frost_burst: CPUParticles2D
var _speech_bubble: SpeechBubbleOverlay
var _emote_bubble: NpcEmoteBubbleScript
var _clue_beacon: QuestBeacon


class LarnBarrierCluesBeacon extends QuestBeacon:
	func sync_visibility() -> void:
		super.sync_visibility()
		visible = FluffSystem.get_barrier_clues_found_count() >= 5 and not FluffSystem.has_arc_flag("larn_cornelius_deduced")
		if visible and _vis != null and _vis.is_on_screen():
			_on_screen = true
			queue_redraw()
var _ambient_cd: float = 6.5
var _ambient_idx: int = 0
var _vn_ambient_idx: int = 0
var _anim_clock: float = 0.0
var _dialogue_open: bool = false
var _ui_modal_open: bool = false

var _home_pos: Vector2 = Vector2.ZERO
var _home_initialized: bool = false
var _state: String = "idle"
var _state_time: float = 0.0
var _state_dur: float = 3.2
var _waypoint_idx: int = 0
var _target_pos: Vector2 = Vector2.ZERO
var _frost_burst_fired: bool = false
var _last_action_state: String = ""
var _player_was_close: bool = false
var _close_greet_cd: float = 0.0
var _pair_glance_cd: float = 16.0
var _shadow_pulse: float = 0.0
var _chronicle_glow: float = 0.0


func _ready() -> void:
	if name.is_empty():
		name = "LarnNpc"
	collision_layer = 1
	collision_mask = 0
	y_sort_enabled = false

	var col := CollisionShape2D.new()
	var cs := CircleShape2D.new()
	cs.radius = 7.5
	col.shape = cs
	col.position = Vector2(0.0, -2.0)
	add_child(col)

	_interact_area = Area2D.new()
	_interact_area.collision_layer = 4
	_interact_area.collision_mask = 0
	var acol := CollisionShape2D.new()
	var acs := CircleShape2D.new()
	acs.radius = 22.0
	acol.shape = acs
	acol.position = Vector2(0.0, -4.0)
	_interact_area.add_child(acol)
	add_child(_interact_area)

	_sprite = Sprite2D.new()
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.texture = TEX_ANIM
	_sprite.hframes = 4
	_sprite.vframes = 4
	_sprite.frame_coords = Vector2i(0, 0)
	_sprite.scale = Vector2(0.56, 0.56)
	_sprite.offset = Vector2(0.0, -58.0)
	add_child(_sprite)

	_embers = CPUParticles2D.new()
	_embers.position = Vector2(0.0, -34.0)
	_embers.amount = 9
	_embers.lifetime = 2.1
	_embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_embers.emission_sphere_radius = 15.0
	_embers.gravity = Vector2(0.0, -9.0)
	_embers.initial_velocity_min = 3.0
	_embers.initial_velocity_max = 8.0
	_embers.spread = 180.0
	_embers.scale_amount_min = 1.2
	_embers.scale_amount_max = 2.1
	SparkleFx.style(_embers, "snowflake")
	var grad := Gradient.new()
	grad.set_color(0, Color(0.86, 0.96, 1.0, 0.94))
	grad.add_point(0.55, Color(0.46, 0.80, 1.0, 0.82))
	grad.set_color(grad.get_point_count() - 1, Color(0.28, 0.56, 0.92, 0.0))
	_embers.color_ramp = grad
	_embers.emitting = true
	add_child(_embers)

	_frost_burst = CPUParticles2D.new()
	_frost_burst.position = Vector2(-12.0, -36.0)
	_frost_burst.one_shot = true
	_frost_burst.emitting = false
	_frost_burst.amount = 20
	_frost_burst.lifetime = 1.05
	_frost_burst.explosiveness = 0.88
	_frost_burst.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_frost_burst.emission_sphere_radius = 9.0
	_frost_burst.gravity = Vector2(0.0, -14.0)
	_frost_burst.initial_velocity_min = 12.0
	_frost_burst.initial_velocity_max = 32.0
	_frost_burst.spread = 180.0
	_frost_burst.scale_amount_min = 1.4
	_frost_burst.scale_amount_max = 2.6
	SparkleFx.style(_frost_burst, "snowflake")
	var fb_grad := Gradient.new()
	fb_grad.set_color(0, Color(0.95, 0.99, 1.0, 0.98))
	fb_grad.add_point(0.45, Color(0.52, 0.88, 1.0, 0.90))
	fb_grad.set_color(fb_grad.get_point_count() - 1, Color(0.32, 0.62, 0.96, 0.0))
	_frost_burst.color_ramp = fb_grad
	add_child(_frost_burst)

	_build_speech_bubble()
	_setup_clue_beacon()
	_enter_state("idle")

	EventBus.dialogue_requested.connect(_on_dialogue_requested)
	EventBus.dialogue_closed.connect(_on_dialogue_closed)
	EventBus.ui_modal_changed.connect(_on_ui_modal_changed)
	EventBus.vn_choice_made.connect(_on_vn_choice_made)


func _exit_tree() -> void:
	if EventBus.dialogue_requested.is_connected(_on_dialogue_requested):
		EventBus.dialogue_requested.disconnect(_on_dialogue_requested)
	if EventBus.dialogue_closed.is_connected(_on_dialogue_closed):
		EventBus.dialogue_closed.disconnect(_on_dialogue_closed)
	if EventBus.ui_modal_changed.is_connected(_on_ui_modal_changed):
		EventBus.ui_modal_changed.disconnect(_on_ui_modal_changed)
	if EventBus.vn_choice_made.is_connected(_on_vn_choice_made):
		EventBus.vn_choice_made.disconnect(_on_vn_choice_made)


func _build_speech_bubble() -> void:
	_speech_bubble = SpeechBubbleOverlay.new()
	_speech_bubble.z_index = 40
	_speech_bubble.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_speech_bubble.visible = false
	add_child(_speech_bubble)

	_emote_bubble = NpcEmoteBubbleScript.new()
	_emote_bubble.z_index = 42
	add_child(_emote_bubble)


func _setup_clue_beacon() -> void:
	if _clue_beacon != null and is_instance_valid(_clue_beacon):
		return
	_clue_beacon = LarnBarrierCluesBeacon.new()
	_clue_beacon.label_text = "Улики [E]"
	_clue_beacon.base_y = -82.0
	_clue_beacon.hide_when_flag = "larn_cornelius_deduced"
	_clue_beacon.fill_color = Color(0.68, 0.92, 1.0, 0.96)
	_clue_beacon.glow_color = Color(1.0, 0.88, 0.44, 0.48)
	_clue_beacon.label_color = Color(0.88, 0.96, 1.0)
	add_child(_clue_beacon)


func _draw() -> void:
	var shadow_r := 12.0 + _shadow_pulse
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.45))
	draw_circle(Vector2(0.0, 2.0), shadow_r, Color(0.14, 0.06, 0.05, 0.34))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if _chronicle_glow > 0.01:
		var book_x := -10.0 if (_sprite != null and _sprite.flip_h) else 10.0
		var book_pos := Vector2(book_x, -31.0)
		draw_circle(book_pos, 14.0 + _chronicle_glow * 4.0, Color(0.62, 0.86, 1.0, 0.16 * _chronicle_glow))
		draw_circle(book_pos, 7.5 + _chronicle_glow * 2.0, Color(0.88, 0.96, 1.0, 0.24 * _chronicle_glow))


func _process(delta: float) -> void:
	if not _home_initialized:
		_home_pos = position
		_target_pos = _home_pos
		_home_initialized = true

	_anim_clock += delta
	if _close_greet_cd > 0.0:
		_close_greet_cd = maxf(0.0, _close_greet_cd - delta)

	if _speech_bubble != null:
		_speech_bubble.update_bubble(delta, SPEECH_ANCHOR, scale)
	if _emote_bubble != null:
		if _dialogue_open or _ui_modal_open or not visible:
			if _emote_bubble.is_emote_active():
				_emote_bubble.hide_emote()
		else:
			_emote_bubble.update_bubble(delta, SPEECH_ANCHOR, scale, _speech_bubble)

	var p_node: Node2D = null
	if visible and is_visible_in_tree():
		p_node = get_tree().get_first_node_in_group("player") as Node2D

	var player_dist := INF
	if p_node != null:
		player_dist = global_position.distance_to(p_node.global_position)
	var player_close := p_node != null and player_dist <= PROXIMITY_PAUSE_DIST
	var stroll_blocked := _dialogue_open or _ui_modal_open or player_close

	if player_close and not _player_was_close and not _dialogue_open and not _ui_modal_open:
		_face_node(p_node)
		if _close_greet_cd <= 0.0:
			_close_greet_cd = 14.0
			_enter_state("greet")
			show_emote("snowflake", 2.4)
		elif _state == "stroll":
			_enter_state("chronicle_read" if randf() < 0.35 else "idle")
	elif stroll_blocked and _state == "stroll":
		if player_close:
			_face_node(p_node)
			_enter_state("chronicle_read" if randf() < 0.30 else "idle")
		else:
			_enter_state("idle")
	elif player_close and _state == "idle" and not _dialogue_open and not _ui_modal_open:
		_face_node(p_node)
	_player_was_close = player_close

	_update_state(delta, stroll_blocked, player_close)
	_tick_otsi_pair_reactivity(delta)

	if _dialogue_open or _ui_modal_open or not visible or not is_visible_in_tree():
		return

	if p_node == null or player_dist > 260.0:
		return

	_ambient_cd -= delta
	if _ambient_cd <= 0.0:
		_ambient_cd = randf_range(8.0, 11.0)
		var msg: String = _pick_ambient_line()
		show_speech(msg, 4.2)


func get_vn_ambient_lines() -> Array[String]:
	var out: Array[String] = []
	for entry: Dictionary in VN_AMBIENT_LINES:
		var flag_id: String = str(entry.get("flag", ""))
		if FluffSystem.has_vn_flag(flag_id):
			var line_txt: String = str(entry.get("line", ""))
			if not line_txt.is_empty():
				out.append(line_txt)
	return out


func _pick_ambient_line() -> String:
	var vn_lines: Array[String] = get_vn_ambient_lines()
	if not vn_lines.is_empty() and (_ambient_idx % 2 == 0 or randf() < 0.62):
		var vn_msg: String = vn_lines[_vn_ambient_idx % vn_lines.size()]
		_vn_ambient_idx += 1
		_ambient_idx += 1
		return vn_msg
	var lines: Array[String] = AMBIENT_LINES
	if FluffSystem.is_coronated():
		lines = AMBIENT_LINES_CORONATED
	var msg: String = lines[_ambient_idx % lines.size()]
	_ambient_idx += 1
	return msg


func _on_vn_choice_made(_episode_id: String, _choice_id: String, _trait_id: String) -> void:
	if not get_vn_ambient_lines().is_empty():
		_ambient_cd = minf(_ambient_cd, randf_range(2.5, 5.0))


func _enter_state(next_state: String) -> void:
	var needs_redraw := (_shadow_pulse != 0.0 or _chronicle_glow != 0.0)
	_state = next_state
	_state_time = 0.0
	_frost_burst_fired = false
	_shadow_pulse = 0.0
	_chronicle_glow = 0.0

	match next_state:
		"idle":
			_state_dur = randf_range(2.6, 4.4)
			_set_frame(0, 0)
		"stroll":
			var next_idx := _pick_next_waypoint_idx()
			_waypoint_idx = next_idx
			_target_pos = _home_pos + STROLL_OFFSETS[_waypoint_idx]
			_state_dur = 4.5
			_set_frame(0, 1)
		"magic_frost":
			_state_dur = 2.4
			_last_action_state = "magic_frost"
			_set_frame(0, 2)
		"chronicle_read":
			_state_dur = 3.6
			_last_action_state = "chronicle_read"
			_set_frame(0, 3)
		"greet":
			_state_dur = 1.55
			_set_frame(0, 2)
		_:
			_state = "idle"
			_state_dur = randf_range(2.6, 4.4)
			_set_frame(0, 0)

	if needs_redraw:
		queue_redraw()


func _update_state(delta: float, stroll_blocked: bool, player_close: bool) -> void:
	_state_time += delta

	match _state:
		"idle":
			_set_frame(_sample_idle_frame(_state_time), 0)
			if _state_time >= _state_dur:
				if _dialogue_open or _ui_modal_open:
					_state_time = 0.0
					_state_dur = randf_range(2.6, 4.4)
				else:
					_enter_state(_choose_next_after_idle(stroll_blocked, player_close))

		"stroll":
			var to_target := _target_pos - position
			var dist := to_target.length()
			if dist <= 1.2 or _state_time >= _state_dur:
				position = _target_pos
				_shadow_pulse = 0.0
				queue_redraw()
				var r := randf()
				if r < 0.40:
					_enter_state("chronicle_read")
				elif r < 0.72:
					_enter_state("magic_frost")
				else:
					_enter_state("idle")
				return
			var dir := to_target / dist
			position = position.move_toward(_target_pos, STROLL_SPEED * delta)
			if _sprite != null and absf(dir.x) > 0.1:
				_sprite.flip_h = dir.x < -0.1
			var walk_col := int(floor(_state_time * 5.5)) % 4
			_set_frame(walk_col, 1)
			_shadow_pulse = sin(_state_time * 5.5 * PI) * 1.0
			queue_redraw()

		"magic_frost":
			var col := 0
			if _state_time < 0.45:
				col = 0
			elif _state_time < 0.95:
				col = 1
			elif _state_time < 1.70:
				col = 2
				if not _frost_burst_fired:
					_frost_burst_fired = true
					_fire_frost_burst()
			else:
				col = 3
			_set_frame(col, 2)
			if _state_time >= _state_dur:
				_enter_state("idle")

		"chronicle_read":
			var col := 0
			var glow_target := 0.35
			if _state_time < 0.85:
				col = 0
				glow_target = 0.30
			elif _state_time < 1.60:
				col = 1
				glow_target = 0.78
			elif _state_time < 2.70:
				col = 2
				glow_target = 1.0
			else:
				col = 3
				glow_target = 0.38
			_set_frame(col, 3)
			_chronicle_glow = glow_target * (0.78 + 0.22 * sin(_anim_clock * 4.2))
			queue_redraw()
			if _state_time >= _state_dur:
				_enter_state("idle")

		"greet":
			var col := 0
			if _state_time < 0.28:
				col = 0
			elif _state_time < 1.05:
				col = 2
				if not _frost_burst_fired:
					_frost_burst_fired = true
					_fire_frost_burst()
			else:
				col = 3
			_set_frame(col, 2)
			if _state_time >= _state_dur:
				_enter_state("idle")


func _choose_next_after_idle(stroll_blocked: bool, player_close: bool) -> String:
	if stroll_blocked:
		if player_close:
			return "chronicle_read" if randf() < 0.45 else "idle"
		return "idle"
	var roll := randf()
	if roll < 0.46:
		return "stroll"
	if roll < 0.76:
		return "chronicle_read" if _last_action_state != "chronicle_read" else "magic_frost"
	return "magic_frost" if _last_action_state != "magic_frost" else "chronicle_read"


func _pick_next_waypoint_idx() -> int:
	var count := STROLL_OFFSETS.size()
	if count <= 1:
		return 0
	var candidate := randi_range(0, count - 1)
	if candidate == _waypoint_idx:
		candidate = (_waypoint_idx + 1 + randi_range(0, count - 2)) % count
	return candidate


func _sample_idle_frame(elapsed: float) -> int:
	var total := 0.0
	for d: float in IDLE_FRAME_DURS:
		total += d
	var t_cyc := fmod(maxf(0.0, elapsed), total)
	var acc := 0.0
	for i in range(IDLE_FRAMES.size()):
		acc += IDLE_FRAME_DURS[i]
		if t_cyc < acc:
			return IDLE_FRAMES[i]
	return IDLE_FRAMES[0]


func _set_frame(col: int, row: int) -> void:
	if _sprite == null:
		return
	var target := Vector2i(clampi(col, 0, 3), clampi(row, 0, 3))
	if _sprite.frame_coords != target:
		_sprite.frame_coords = target


func _fire_frost_burst() -> void:
	if _frost_burst == null:
		return
	var hx := 12.0 if (_sprite != null and _sprite.flip_h) else -12.0
	_frost_burst.position = Vector2(hx, -36.0)
	_frost_burst.restart()


func _face_node(target: Node2D) -> void:
	if _sprite == null or target == null:
		return
	var dx := target.global_position.x - global_position.x
	if absf(dx) > 4.0:
		_sprite.flip_h = dx < -4.0


func show_speech(msg: String, duration: float = 4.2) -> void:
	if _speech_bubble == null or msg.is_empty():
		return
	_speech_bubble.show_bubble(msg, duration, "snow")
	_speech_bubble.update_bubble(0.0, SPEECH_ANCHOR, scale)


func show_emote(emote_id: String, duration: float = 2.6) -> void:
	if _emote_bubble == null or _dialogue_open or _ui_modal_open or not visible or not is_visible_in_tree():
		return
	_emote_bubble.show_emote(emote_id, duration)
	_emote_bubble.update_bubble(0.0, SPEECH_ANCHOR, scale, _speech_bubble)


func face_world_point(world_pos: Vector2) -> void:
	if _sprite == null:
		return
	var dx: float = world_pos.x - global_position.x
	if absf(dx) > 4.0:
		_sprite.flip_h = dx < -4.0


func play_pair_reaction(anim_state: String = "") -> void:
	if is_busy_for_pair():
		return
	_ambient_cd = maxf(_ambient_cd, 6.5)
	_pair_glance_cd = maxf(_pair_glance_cd, 14.0)
	if not anim_state.is_empty():
		_enter_state(anim_state)


func _tick_otsi_pair_reactivity(delta: float) -> void:
	if is_busy_for_pair():
		return
	if _emote_bubble != null and _emote_bubble.is_emote_active():
		return
	_pair_glance_cd -= delta
	if _pair_glance_cd > 0.0:
		return
	_pair_glance_cd = randf_range(18.0, 26.0)
	var parent_node := get_parent()
	if parent_node == null:
		return
	for ch in parent_node.get_children():
		if ch is OtsiNpc:
			var otsi := ch as OtsiNpc
			if is_instance_valid(otsi) and not otsi.is_busy_for_pair() and global_position.distance_to(otsi.global_position) <= 180.0:
				if _state == "idle":
					face_world_point(otsi.global_position)
					show_emote("snowflake" if randf() < 0.5 else "heart", 2.2)
				return


func is_busy_for_pair() -> bool:
	return _dialogue_open or _ui_modal_open or not visible or not is_visible_in_tree()


func defer_ambient(min_cd: float = 6.0) -> void:
	_ambient_cd = maxf(_ambient_cd, min_cd)


func get_prompt() -> String:
	return DataRegistry.loc("PROMPT_LARN_TALK")


func get_prompt_text() -> String:
	return get_prompt()


func interact(player: Node = null) -> void:
	if player is Node2D:
		_face_node(player as Node2D)
	_close_greet_cd = 14.0
	_enter_state("greet")
	if player != null and player.has_method("play_interaction_emote"):
		player.play_interaction_emote("greet", 0.85, global_position)
	AudioSystem.play_celebrate_chord()
	if FluffSystem.get_barrier_clues_found_count() >= 5 and not FluffSystem.has_arc_flag("larn_cornelius_deduced"):
		EventBus.dialogue_requested.emit("larn_cornelius_deduction", self)
		return
	var dlg_id := "larn_greet"
	if FluffSystem.is_coronated() and not DataRegistry.get_dialogue("larn_coronated_greet").is_empty():
		dlg_id = "larn_coronated_greet"
	EventBus.dialogue_requested.emit(dlg_id, self)


func _on_dialogue_requested(_id: String, _npc: Node) -> void:
	_dialogue_open = true
	if _state == "stroll":
		_enter_state("idle")
	if _speech_bubble != null:
		_speech_bubble.visible = false
	if _emote_bubble != null:
		_emote_bubble.hide_emote()


func _on_dialogue_closed() -> void:
	_dialogue_open = false


func _on_ui_modal_changed(is_blocking: bool) -> void:
	_ui_modal_open = is_blocking
	if is_blocking and _state == "stroll":
		_enter_state("idle")
	if is_blocking and _speech_bubble != null:
		_speech_bubble.visible = false
	if is_blocking and _emote_bubble != null:
		_emote_bubble.hide_emote()
