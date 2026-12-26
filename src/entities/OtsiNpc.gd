class_name OtsiNpc
extends StaticBody2D

## Оци / Оцелот (Otsi): proud fiery crown prince of Dragon Castle, baker of berry pies,
## keeper of the magic mirror, vanity puff, and a very long dark braid.

const SPRITE_PATH := "res://assets/original/sprites/species/otsi_anim_sheet.png"
const TEX_ANIM: Texture2D = preload("res://assets/original/sprites/species/otsi_anim_sheet.png")
const NpcEmoteBubbleScript := preload("res://src/entities/NpcEmoteBubble.gd")
const SPEECH_ANCHOR := Vector2(0.0, -70.0)
const SPEECH_ANCHOR_EPILOGUE := Vector2(0.0, -82.0)
const HEAD_PERCH_SCALE := 0.52
const STROLL_SPEED := 32.0
const PROXIMITY_PAUSE_DIST := 52.0
const STROLL_OFFSETS: Array[Vector2] = [
	Vector2.ZERO,
	Vector2(-34.0, -12.0),
	Vector2(24.0, -14.0),
	Vector2(-12.0, 10.0),
]
const IDLE_FRAMES: Array[int] = [0, 1, 2, 1, 3, 0]
const IDLE_FRAME_DURS: Array[float] = [0.64, 0.56, 0.34, 0.54, 0.62, 0.58]

const AMBIENT_LINES: Array[String] = [
	"Осторожно, не запутайся в моей длинной косе!",
	"Попробуй тёплый ягодный пирог — я старался!",
	"Длинная тёмная коса не для драк, а для уюта!",
]
const AMBIENT_LINES_CORONATED: Array[String] = [
	"Да здравствует наш Золотой Король! Корона сияет ярче камина!",
	"В печи румянится праздничный ягодный пирог в честь твоей Коронации!",
	"Заходи чаще в гости — длинная коса всегда готова к уютным играм!",
	"Ларн делает вид, что строг, а сам втайне гордится твоим титулом!",
	"После Золотой Коронации даже сахарная глазурь на пирогах слаще!",
]
const AMBIENT_LINES_EPILOGUE: Array[String] = [
	"Теперь моя голова — самый уютный королевский трон во всей долине!",
	"Тс-с, не шумите — Его Золотое Пушистейшество и Снежинка отдыхают у меня на макушке!",
	"Ларн смеётся, а я горд: лучшей короны, чем два пушистых гостя, не сыскать!",
]
const VN_AMBIENT_LINES: Array[Dictionary] = [
	{"flag": "vn_castle_banquet_grand", "line": "Твой голос за грандиозный бал победил! Готовлю фейерверк и гору пирогов!"},
	{"flag": "vn_castle_banquet_cozy", "line": "Признаюсь, тихий ужин у камина оказался даже уютнее шумного бала!"},
	{"flag": "vn_castle_banquet_opera", "line": "Представляешь, мы поставим оперу прямо в замке! Я уже репетирую поклон!"},
	{"flag": "vn_aurora_fest", "line": "Говорят, твоё желание Северному сиянию подарит нам самые весёлые зимние праздники!"},
]

static var head_perch_display_enabled: bool = true

var species_id: String = "otsi"
var _sprite: Sprite2D
var _head_perch_root: Node2D = null
var _perch_royal_holder: Node2D = null
var _perch_snezhik_holder: Node2D = null
var _perch_royal_vis: PopushokVisual = null
var _perch_snezhik_vis: PopushokVisual = null
var _perch_flutter_clock: float = 0.0
var _interact_area: Area2D
var _sparkles: CPUParticles2D
var _heart_burst: CPUParticles2D
var _pie_aroma: CPUParticles2D
var _fire_burst: CPUParticles2D
var _speech_bubble: SpeechBubbleOverlay
var _emote_bubble: NpcEmoteBubbleScript
var _ambient_cd: float = 8.2
var _ambient_idx: int = 0
var _vn_ambient_idx: int = 0
var _epilogue_ambient_idx: int = 0
var _anim_clock: float = 0.0
var _is_perching: bool = false
var _perched_player: PlayerPopushok = null
var _perch_saved_pos: Vector2 = Vector2.ZERO
var _dialogue_open: bool = false
var _ui_modal_open: bool = false

var _home_pos: Vector2 = Vector2.ZERO
var _home_initialized: bool = false
var _state: String = "idle"
var _state_time: float = 0.0
var _state_dur: float = 2.8
var _waypoint_idx: int = 0
var _target_pos: Vector2 = Vector2.ZERO
var _fire_burst_fired: bool = false
var _greet_hearts_fired: bool = false
var _last_action_state: String = ""
var _player_was_close: bool = false
var _close_wave_cd: float = 0.0
var _pair_glance_cd: float = 20.0
var _shadow_pulse: float = 0.0


func _ready() -> void:
	if name.is_empty():
		name = "OtsiNpc"
	add_to_group("otsi_npc")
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

	_build_epilogue_head_perch()

	_sparkles = CPUParticles2D.new()
	_sparkles.position = Vector2(-2.0, -32.0)
	_sparkles.amount = 8
	_sparkles.lifetime = 2.3
	_sparkles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_sparkles.emission_sphere_radius = 16.0
	_sparkles.gravity = Vector2(0.0, -5.5)
	_sparkles.initial_velocity_min = 2.0
	_sparkles.initial_velocity_max = 6.0
	_sparkles.spread = 180.0
	_sparkles.scale_amount_min = 1.2
	_sparkles.scale_amount_max = 2.0
	SparkleFx.style(_sparkles, "ember")
	var sp_grad := Gradient.new()
	sp_grad.set_color(0, Color(1.0, 0.88, 0.44, 0.94))
	sp_grad.add_point(0.55, Color(1.0, 0.48, 0.20, 0.84))
	sp_grad.set_color(sp_grad.get_point_count() - 1, Color(0.84, 0.16, 0.24, 0.0))
	_sparkles.color_ramp = sp_grad
	_sparkles.emitting = true
	add_child(_sparkles)

	_heart_burst = CPUParticles2D.new()
	_heart_burst.position = Vector2(10.0, -34.0)
	_heart_burst.one_shot = true
	_heart_burst.emitting = false
	_heart_burst.amount = 18
	_heart_burst.lifetime = 1.25
	_heart_burst.explosiveness = 0.85
	_heart_burst.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_heart_burst.emission_sphere_radius = 10.0
	_heart_burst.gravity = Vector2(0.0, -16.0)
	_heart_burst.initial_velocity_min = 14.0
	_heart_burst.initial_velocity_max = 34.0
	_heart_burst.spread = 180.0
	_heart_burst.scale_amount_min = 1.8
	_heart_burst.scale_amount_max = 3.0
	SparkleFx.style(_heart_burst, "star")
	var hb_grad := Gradient.new()
	hb_grad.set_color(0, Color(1.0, 0.88, 0.40, 0.98))
	hb_grad.add_point(0.5, Color(1.0, 0.56, 0.68, 0.92))
	hb_grad.set_color(hb_grad.get_point_count() - 1, Color(1.0, 0.82, 0.54, 0.0))
	_heart_burst.color_ramp = hb_grad
	add_child(_heart_burst)

	_pie_aroma = CPUParticles2D.new()
	_pie_aroma.position = Vector2(0.0, -34.0)
	_pie_aroma.emitting = false
	_pie_aroma.amount = 12
	_pie_aroma.lifetime = 1.35
	_pie_aroma.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_pie_aroma.emission_sphere_radius = 9.0
	_pie_aroma.gravity = Vector2(0.0, -15.0)
	_pie_aroma.initial_velocity_min = 4.0
	_pie_aroma.initial_velocity_max = 11.0
	_pie_aroma.spread = 70.0
	_pie_aroma.direction = Vector2(0.0, -1.0)
	_pie_aroma.scale_amount_min = 1.3
	_pie_aroma.scale_amount_max = 2.4
	SparkleFx.style(_pie_aroma, "steam")
	var pa_grad := Gradient.new()
	pa_grad.set_color(0, Color(1.0, 0.96, 0.72, 0.94))
	pa_grad.add_point(0.55, Color(1.0, 0.82, 0.42, 0.78))
	pa_grad.set_color(pa_grad.get_point_count() - 1, Color(1.0, 0.66, 0.36, 0.0))
	_pie_aroma.color_ramp = pa_grad
	add_child(_pie_aroma)

	_fire_burst = CPUParticles2D.new()
	_fire_burst.position = Vector2(14.0, -36.0)
	_fire_burst.one_shot = true
	_fire_burst.emitting = false
	_fire_burst.amount = 16
	_fire_burst.lifetime = 0.95
	_fire_burst.explosiveness = 0.88
	_fire_burst.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_fire_burst.emission_sphere_radius = 7.0
	_fire_burst.gravity = Vector2(0.0, -18.0)
	_fire_burst.initial_velocity_min = 10.0
	_fire_burst.initial_velocity_max = 28.0
	_fire_burst.spread = 180.0
	_fire_burst.scale_amount_min = 1.4
	_fire_burst.scale_amount_max = 2.6
	SparkleFx.style(_fire_burst, "ember")
	var fb_grad := Gradient.new()
	fb_grad.set_color(0, Color(1.0, 0.96, 0.68, 0.98))
	fb_grad.add_point(0.45, Color(1.0, 0.64, 0.18, 0.90))
	fb_grad.set_color(fb_grad.get_point_count() - 1, Color(0.92, 0.24, 0.16, 0.0))
	_fire_burst.color_ramp = fb_grad
	add_child(_fire_burst)

	_build_speech_bubble()
	_enter_state("idle")

	EventBus.dialogue_requested.connect(_on_dialogue_requested)
	EventBus.dialogue_closed.connect(_on_dialogue_closed)
	EventBus.ui_modal_changed.connect(_on_ui_modal_changed)
	EventBus.otsi_braid_perch_requested.connect(_on_braid_perch_requested)
	EventBus.coronation_state_changed.connect(_on_coronation_state_changed)
	EventBus.vn_choice_made.connect(_on_vn_choice_made)
	EventBus.otsi_epilogue_unlocked.connect(_on_otsi_epilogue_unlocked)
	EventBus.game_loaded.connect(_on_game_loaded)
	EventBus.new_game_started.connect(_on_new_game_started)
	refresh_epilogue_head_perch()


func _exit_tree() -> void:
	if EventBus.dialogue_requested.is_connected(_on_dialogue_requested):
		EventBus.dialogue_requested.disconnect(_on_dialogue_requested)
	if EventBus.dialogue_closed.is_connected(_on_dialogue_closed):
		EventBus.dialogue_closed.disconnect(_on_dialogue_closed)
	if EventBus.ui_modal_changed.is_connected(_on_ui_modal_changed):
		EventBus.ui_modal_changed.disconnect(_on_ui_modal_changed)
	if EventBus.otsi_braid_perch_requested.is_connected(_on_braid_perch_requested):
		EventBus.otsi_braid_perch_requested.disconnect(_on_braid_perch_requested)
	if EventBus.coronation_state_changed.is_connected(_on_coronation_state_changed):
		EventBus.coronation_state_changed.disconnect(_on_coronation_state_changed)
	if EventBus.vn_choice_made.is_connected(_on_vn_choice_made):
		EventBus.vn_choice_made.disconnect(_on_vn_choice_made)
	if EventBus.otsi_epilogue_unlocked.is_connected(_on_otsi_epilogue_unlocked):
		EventBus.otsi_epilogue_unlocked.disconnect(_on_otsi_epilogue_unlocked)
	if EventBus.game_loaded.is_connected(_on_game_loaded):
		EventBus.game_loaded.disconnect(_on_game_loaded)
	if EventBus.new_game_started.is_connected(_on_new_game_started):
		EventBus.new_game_started.disconnect(_on_new_game_started)
	_restore_perched_player()


static func set_head_perch_display_enabled(enabled: bool, tree: SceneTree = null) -> void:
	head_perch_display_enabled = enabled
	if tree != null:
		for n: Node in tree.get_nodes_in_group("otsi_npc"):
			if n is OtsiNpc:
				(n as OtsiNpc).refresh_epilogue_head_perch()


func is_epilogue_head_perch_visible() -> bool:
	return FluffSystem.otsi_head_epilogue_done and head_perch_display_enabled and not _is_perching


func _build_epilogue_head_perch() -> void:
	_head_perch_root = Node2D.new()
	_head_perch_root.name = "EpilogueHeadPerch"
	_head_perch_root.z_index = 4
	_head_perch_root.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_head_perch_root.position = Vector2(-0.8, -56.2)
	_head_perch_root.visible = false
	_head_perch_root.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(_head_perch_root)

	_perch_royal_holder = Node2D.new()
	_perch_royal_holder.name = "RoyalHeadGuest"
	_perch_royal_holder.position = Vector2(-5.4, 0.5)
	_perch_royal_holder.scale = Vector2(HEAD_PERCH_SCALE, HEAD_PERCH_SCALE)
	_head_perch_root.add_child(_perch_royal_holder)

	_perch_royal_vis = PopushokVisual.new()
	_perch_royal_vis.species_id = "player_gold"
	_perch_royal_holder.add_child(_perch_royal_vis)

	_perch_snezhik_holder = Node2D.new()
	_perch_snezhik_holder.name = "SnezhikHeadGuest"
	_perch_snezhik_holder.position = Vector2(5.4, 1.0)
	_perch_snezhik_holder.scale = Vector2(HEAD_PERCH_SCALE, HEAD_PERCH_SCALE)
	_head_perch_root.add_child(_perch_snezhik_holder)

	_perch_snezhik_vis = PopushokVisual.new()
	_perch_snezhik_vis.species_id = "snezhik"
	_perch_snezhik_holder.add_child(_perch_snezhik_vis)


func refresh_epilogue_head_perch() -> void:
	if _head_perch_root == null:
		return
	var show_perch: bool = is_epilogue_head_perch_visible()
	_head_perch_root.visible = show_perch
	_head_perch_root.process_mode = Node.PROCESS_MODE_INHERIT if show_perch else Node.PROCESS_MODE_DISABLED
	if show_perch:
		_sync_head_perch_pose(0.0)


func _sync_head_perch_pose(delta: float) -> void:
	if _head_perch_root == null:
		return
	if not is_epilogue_head_perch_visible():
		_head_perch_root.visible = false
		_head_perch_root.process_mode = Node.PROCESS_MODE_DISABLED
		return
	_perch_flutter_clock += delta
	var fc: Vector2i = _sprite.frame_coords if _sprite != null else Vector2i.ZERO
	var flipped: bool = _sprite != null and _sprite.flip_h
	var hx: float = -0.8
	var hy: float = -56.2
	match fc.y:
		1:
			if fc.x == 0 or fc.x == 2:
				hx = 1.8
				hy = -54.7
			else:
				hx = 1.1
				hy = -56.0
		2:
			if fc.x == 1:
				hx = -3.0
				hy = -56.2
		3:
			match fc.x:
				1:
					hx = -0.3
					hy = -56.2
				2:
					hx = -2.0
					hy = -56.2
				3:
					hx = -5.4
					hy = -54.6
	if flipped:
		hx = -hx
	_head_perch_root.position = Vector2(hx, hy)

	var walk_bob: float = sin(_state_time * 12.8) * 0.65 if _state == "stroll" else 0.0
	var r_breath: float = sin(_anim_clock * 3.1)
	var s_breath: float = sin(_anim_clock * 3.1 + 1.35)
	var face_x: float = -1.0 if flipped else 1.0
	var r_flutter: bool = (_state == "greet") or (fmod(_perch_flutter_clock, 4.8) < 0.62)
	var s_flutter: bool = (_state == "greet") or (fmod(_perch_flutter_clock + 2.35, 5.1) < 0.58)

	if _perch_royal_holder != null:
		_perch_royal_holder.position = Vector2(-5.4, 0.5 + r_breath * 0.55 + walk_bob)
		_perch_royal_holder.scale = Vector2(
			HEAD_PERCH_SCALE * (1.0 + r_breath * 0.03),
			HEAD_PERCH_SCALE * (1.0 - r_breath * 0.03)
		)
		_perch_royal_holder.rotation = r_breath * 0.04
	if _perch_snezhik_holder != null:
		_perch_snezhik_holder.position = Vector2(5.4, 1.0 + s_breath * 0.55 - walk_bob * 0.7)
		_perch_snezhik_holder.scale = Vector2(
			HEAD_PERCH_SCALE * (1.0 + s_breath * 0.03),
			HEAD_PERCH_SCALE * (1.0 - s_breath * 0.03)
		)
		_perch_snezhik_holder.rotation = -s_breath * 0.04
	if _perch_royal_vis != null:
		_perch_royal_vis.is_moving = r_flutter
		_perch_royal_vis.set_facing(face_x)
	if _perch_snezhik_vis != null:
		_perch_snezhik_vis.is_moving = s_flutter
		_perch_snezhik_vis.set_facing(face_x)


func _current_speech_anchor() -> Vector2:
	return SPEECH_ANCHOR_EPILOGUE if is_epilogue_head_perch_visible() else SPEECH_ANCHOR


func _on_otsi_epilogue_unlocked() -> void:
	refresh_epilogue_head_perch()
	if is_inside_tree() and is_visible_in_tree() and not _is_perching:
		_enter_state("greet")
		if _heart_burst != null:
			_heart_burst.position = Vector2(0.0, -58.0)
			_heart_burst.restart()
		if not _dialogue_open and not _ui_modal_open and not AMBIENT_LINES_EPILOGUE.is_empty():
			show_speech(AMBIENT_LINES_EPILOGUE[0], 4.8)
			_ambient_cd = maxf(_ambient_cd, 6.5)


func _on_game_loaded() -> void:
	refresh_epilogue_head_perch()


func _on_new_game_started() -> void:
	head_perch_display_enabled = true
	refresh_epilogue_head_perch()


func _on_coronation_state_changed(is_coronated: bool) -> void:
	if is_coronated and is_inside_tree() and is_visible_in_tree() and not _is_perching:
		_enter_state("greet")
		if _heart_burst != null:
			_heart_burst.restart()


func _build_speech_bubble() -> void:
	_speech_bubble = SpeechBubbleOverlay.new()
	_speech_bubble.z_index = 40
	_speech_bubble.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_speech_bubble.visible = false
	add_child(_speech_bubble)

	_emote_bubble = NpcEmoteBubbleScript.new()
	_emote_bubble.z_index = 42
	add_child(_emote_bubble)


func _draw() -> void:
	var shadow_r := 11.5 + _shadow_pulse
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.45))
	draw_circle(Vector2(0.0, 2.0), shadow_r, Color(0.16, 0.09, 0.05, 0.32))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _process(delta: float) -> void:
	if not _home_initialized:
		_home_pos = position
		_target_pos = _home_pos
		_home_initialized = true

	_anim_clock += delta
	if _close_wave_cd > 0.0:
		_close_wave_cd = maxf(0.0, _close_wave_cd - delta)

	if _speech_bubble != null:
		_speech_bubble.update_bubble(delta, _current_speech_anchor(), scale)
	if _emote_bubble != null:
		if _dialogue_open or _ui_modal_open or _is_perching or not visible:
			if _emote_bubble.is_emote_active():
				_emote_bubble.hide_emote()
		else:
			_emote_bubble.update_bubble(delta, _current_speech_anchor(), scale, _speech_bubble)

	if _head_perch_root != null:
		var want_perch: bool = is_epilogue_head_perch_visible()
		if _head_perch_root.visible != want_perch:
			refresh_epilogue_head_perch()
		elif want_perch:
			_sync_head_perch_pose(delta)

	if _is_perching:
		if _pie_aroma != null and _pie_aroma.emitting:
			_pie_aroma.emitting = false
		if _sprite != null:
			_sprite.flip_h = false
			var perch_col := 0 if int(floor(_anim_clock * 2.2)) % 2 == 0 else 2
			_set_frame(perch_col, 3)
		return

	var p_node: Node2D = null
	if visible and is_visible_in_tree():
		p_node = get_tree().get_first_node_in_group("player") as Node2D

	var player_dist := INF
	if p_node != null:
		player_dist = global_position.distance_to(p_node.global_position)
	var player_close := p_node != null and player_dist <= PROXIMITY_PAUSE_DIST
	var stroll_blocked := _dialogue_open or _ui_modal_open or _is_perching or player_close

	if player_close and not _player_was_close and not _dialogue_open and not _ui_modal_open:
		_face_node(p_node)
		if _close_wave_cd <= 0.0:
			_close_wave_cd = 12.0
			_enter_state("greet")
			show_emote("heart" if randf() < 0.5 else "pie", 2.4)
		elif _state == "stroll":
			_enter_state("idle")
	elif stroll_blocked and _state == "stroll":
		if player_close:
			_face_node(p_node)
		_enter_state("idle")
	elif player_close and _state == "idle" and not _dialogue_open and not _ui_modal_open:
		_face_node(p_node)
	_player_was_close = player_close

	_update_state(delta, stroll_blocked, player_close)
	_tick_larn_pair_reactivity(delta)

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
	if FluffSystem.otsi_head_epilogue_done and not AMBIENT_LINES_EPILOGUE.is_empty():
		if _epilogue_ambient_idx == 0 or _ambient_idx % 2 == 0:
			var ep_msg: String = AMBIENT_LINES_EPILOGUE[_epilogue_ambient_idx % AMBIENT_LINES_EPILOGUE.size()]
			_epilogue_ambient_idx += 1
			_ambient_idx += 1
			return ep_msg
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
	var needs_redraw := (_shadow_pulse != 0.0)
	_state = next_state
	_state_time = 0.0
	_fire_burst_fired = false
	_greet_hearts_fired = false
	_shadow_pulse = 0.0
	if _pie_aroma != null:
		_pie_aroma.emitting = (next_state == "pie_bake")

	match next_state:
		"idle":
			_state_dur = randf_range(2.2, 3.8)
			_set_frame(0, 0)
		"stroll":
			var next_idx := _pick_next_waypoint_idx()
			_waypoint_idx = next_idx
			_target_pos = _home_pos + STROLL_OFFSETS[_waypoint_idx]
			_state_dur = 4.2
			_set_frame(0, 1)
		"pie_bake":
			_state_dur = 3.0
			_last_action_state = "pie_bake"
			_set_frame(0, 2)
		"braid_flourish":
			_state_dur = 2.8
			_last_action_state = "braid_flourish"
			_set_frame(0, 3)
		"greet":
			_state_dur = 1.65
			_set_frame(1, 3)
		_:
			_state = "idle"
			_state_dur = randf_range(2.2, 3.8)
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
					_state_dur = randf_range(2.2, 3.8)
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
					_enter_state("pie_bake")
				elif r < 0.74:
					_enter_state("braid_flourish")
				else:
					_enter_state("idle")
				return
			var dir := to_target / dist
			position = position.move_toward(_target_pos, STROLL_SPEED * delta)
			if _sprite != null and absf(dir.x) > 0.1:
				_sprite.flip_h = dir.x < -0.1
			var walk_col := int(floor(_state_time * 6.4)) % 4
			_set_frame(walk_col, 1)
			_shadow_pulse = sin(_state_time * 6.4 * PI) * 1.0
			queue_redraw()

		"pie_bake":
			var col := 0
			if _state_time < 0.65:
				col = 0
			elif _state_time < 1.45:
				col = 1
			elif _state_time < 2.30:
				col = 2
			else:
				col = 3
			_set_frame(col, 2)
			if _state_time >= _state_dur:
				_enter_state("idle")

		"braid_flourish":
			var col := 0
			if _state_time < 0.55:
				col = 0
			elif _state_time < 1.40:
				col = 1
				if not _fire_burst_fired:
					_fire_burst_fired = true
					_fire_spark_burst()
			elif _state_time < 2.15:
				col = 2
			else:
				col = 3
			_set_frame(col, 3)
			if _state_time >= _state_dur:
				_enter_state("idle")

		"greet":
			var col := 1
			if _state_time < 0.50:
				col = 1
				if not _fire_burst_fired:
					_fire_burst_fired = true
					_fire_spark_burst()
			elif _state_time < 1.15:
				col = 2
				if not _greet_hearts_fired:
					_greet_hearts_fired = true
					if _heart_burst != null:
						_heart_burst.position = Vector2(0.0, -40.0)
						_heart_burst.restart()
			else:
				col = 3
			_set_frame(col, 3)
			if _state_time >= _state_dur:
				_enter_state("idle")


func _choose_next_after_idle(stroll_blocked: bool, player_close: bool) -> String:
	if stroll_blocked:
		if player_close:
			return "pie_bake" if randf() < 0.42 else "idle"
		return "idle"
	var roll := randf()
	if roll < 0.48:
		return "stroll"
	if roll < 0.76:
		return "pie_bake" if _last_action_state != "pie_bake" else "braid_flourish"
	return "braid_flourish" if _last_action_state != "braid_flourish" else "pie_bake"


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


func _fire_spark_burst() -> void:
	if _fire_burst == null:
		return
	var hx := -14.0 if (_sprite != null and _sprite.flip_h) else 14.0
	_fire_burst.position = Vector2(hx, -36.0)
	_fire_burst.restart()


func _face_node(target: Node2D) -> void:
	if _sprite == null or target == null:
		return
	var dx := target.global_position.x - global_position.x
	if absf(dx) > 4.0:
		_sprite.flip_h = dx < -4.0


func show_speech(msg: String, duration: float = 4.2) -> void:
	if _speech_bubble == null or msg.is_empty():
		return
	_speech_bubble.show_bubble(msg, duration, "fire")
	_speech_bubble.update_bubble(0.0, _current_speech_anchor(), scale)


func show_emote(emote_id: String, duration: float = 2.6) -> void:
	if _emote_bubble == null or _dialogue_open or _ui_modal_open or _is_perching or not visible or not is_visible_in_tree():
		return
	_emote_bubble.show_emote(emote_id, duration)
	_emote_bubble.update_bubble(0.0, _current_speech_anchor(), scale, _speech_bubble)


func face_world_point(world_pos: Vector2) -> void:
	if _sprite == null or _is_perching:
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


func _tick_larn_pair_reactivity(delta: float) -> void:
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
		if ch is LarnNpc:
			var larn := ch as LarnNpc
			if is_instance_valid(larn) and not larn.is_busy_for_pair() and global_position.distance_to(larn.global_position) <= 180.0:
				if _state == "idle":
					face_world_point(larn.global_position)
					show_emote("heart" if randf() < 0.55 else "pie", 2.2)
				return


func is_busy_for_pair() -> bool:
	return _dialogue_open or _ui_modal_open or _is_perching or not visible or not is_visible_in_tree()


func defer_ambient(min_cd: float = 6.0) -> void:
	_ambient_cd = maxf(_ambient_cd, min_cd)


func get_prompt() -> String:
	return DataRegistry.loc("PROMPT_OTSI_TALK")


func get_prompt_text() -> String:
	return get_prompt()


func interact(player: Node = null) -> void:
	if player is Node2D:
		_face_node(player as Node2D)
	_close_wave_cd = 12.0
	if not _is_perching:
		_enter_state("greet")
	if player != null and player.has_method("play_interaction_emote"):
		player.play_interaction_emote("greet", 0.85, global_position)
	AudioSystem.play_celebrate_chord()
	var dlg_id := "otsi_greet"
	if FluffSystem.is_coronated() and not DataRegistry.get_dialogue("otsi_coronated_greet").is_empty():
		dlg_id = "otsi_coronated_greet"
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


func _on_braid_perch_requested() -> void:
	if _is_perching or not is_inside_tree() or not is_visible_in_tree():
		return
	var p_node := get_tree().get_first_node_in_group("player") as PlayerPopushok
	if p_node == null or global_position.distance_to(p_node.global_position) > 360.0:
		return

	_is_perching = true
	refresh_epilogue_head_perch()
	_enter_state("idle")
	_perched_player = p_node
	_perch_saved_pos = p_node.global_position
	p_node.is_animating_action = true
	p_node.velocity = Vector2.ZERO
	if _sprite != null:
		_sprite.flip_h = false
		_set_frame(0, 3)
	if p_node.visual != null:
		p_node.visual.is_moving = false
		p_node.visual.play_action("nap", 2.6)

	var perch_pos := global_position + Vector2(12.0, -28.0)
	p_node.z_index = 18
	var tw_hop := create_tween()
	tw_hop.tween_method(func(t: float) -> void:
		if not is_instance_valid(self) or not is_instance_valid(p_node):
			return
		var arc := -sin(t * PI) * 14.0
		p_node.global_position = _perch_saved_pos.lerp(perch_pos, t) + Vector2(0.0, arc)
	, 0.0, 1.0, 0.34).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw_hop.finished
	if not is_instance_valid(self):
		_restore_perched_player()
		return

	if _heart_burst != null:
		_heart_burst.position = Vector2(12.0, -34.0)
		_heart_burst.restart()
	AudioSystem.play_celebrate_chord()
	var perch_msg := "Пи-пи! Мягкая косичка!"
	show_speech(perch_msg, 2.4)
	if p_node != null and is_instance_valid(p_node) and p_node.visual != null:
		p_node.visual.trigger_puff(perch_msg)

	await get_tree().create_timer(1.95).timeout
	if not is_instance_valid(self):
		_restore_perched_player()
		return

	var landing_pos := _perch_saved_pos
	var tw_back := create_tween()
	tw_back.tween_method(func(t: float) -> void:
		if not is_instance_valid(self) or not is_instance_valid(p_node):
			return
		var arc := -sin(t * PI) * 12.0
		p_node.global_position = perch_pos.lerp(landing_pos, t) + Vector2(0.0, arc)
	, 0.0, 1.0, 0.31).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw_back.finished
	_restore_perched_player()


func _restore_perched_player() -> void:
	if _perched_player != null and is_instance_valid(_perched_player):
		_perched_player.global_position = _perch_saved_pos
		_perched_player.z_index = 0
		_perched_player.is_animating_action = false
		if _perched_player.visual != null:
			_perched_player.visual.is_moving = false
	_perched_player = null
	_is_perching = false
	refresh_epilogue_head_perch()
