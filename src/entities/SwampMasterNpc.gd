class_name SwampMasterNpc
extends StaticBody2D

## Хозяин Болот (Swamp Master): immortal emerald-haired horned marsh keeper with tiny
## colorful Popushki nesting in his antlers, wooden wash tub, coffee mug, peas & lore.

const SPRITE_PATH := "res://assets/original/sprites/species/swamp_master_48x64.png"
const TEX_NORMAL: Texture2D = preload("res://assets/original/sprites/species/swamp_master_48x64.png")
const SPEECH_ANCHOR := Vector2(0.0, -68.0)

const AMBIENT_KEYS: Array[String] = [
	"CHIRP_SWAMP_ANTLERS",
	"CHIRP_SWAMP_COFFEE",
	"CHIRP_SWAMP_PEAS",
]
const AMBIENT_KEYS_CORONATED: Array[String] = [
	"CHIRP_SWAMP_CORONATED_1",
	"CHIRP_SWAMP_CORONATED_2",
	"CHIRP_SWAMP_CORONATED_3",
	"CHIRP_SWAMP_CORONATED_4",
]
const VN_AMBIENT_LINES: Array[Dictionary] = [
	{"flag": "vn_barrier_warm", "line": "Хе-хе, тёплый купол мягко пропускает добрые дары от людей прямо к Пухалтарю."},
	{"flag": "vn_barrier_open", "line": "По твоему совету оставил тайную тропку для самых добрых чудаков!"},
	{"flag": "vn_barrier_study", "line": "Ларн прислал записку про руны Барьера — вместе укрепим наш купол!"},
	{"flag": "vn_bramble_mercy", "line": "Доброе слово про терновых трепухов дошло до болот — малыши в рогах одобряют!"},
]

var species_id: String = "swamp_master"
var _sprite: Sprite2D
var _interact_area: Area2D
var _fireflies: CPUParticles2D
var _perch_burst: CPUParticles2D
var _speech_bubble: SpeechBubbleOverlay
var _ambient_cd: float = 7.5
var _ambient_idx: int = 0
var _vn_ambient_idx: int = 0
var _anim_clock: float = 0.0
var _is_perching: bool = false
var _perched_player: PlayerPopushok = null
var _perch_saved_pos: Vector2 = Vector2.ZERO
var _dialogue_open: bool = false
var _ui_modal_open: bool = false
var _on_screen: bool = false


func _ready() -> void:
	if name.is_empty():
		name = "SwampMasterNpc"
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
	acs.radius = 20.0
	acol.shape = acs
	acol.position = Vector2(0.0, -4.0)
	_interact_area.add_child(acol)
	add_child(_interact_area)

	_sprite = Sprite2D.new()
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.texture = TEX_NORMAL
	_sprite.hframes = 4
	_sprite.frame = 0
	_sprite.scale = Vector2(0.56, 0.56)
	_sprite.offset = Vector2(0.0, -58.0)
	add_child(_sprite)

	_fireflies = CPUParticles2D.new()
	_fireflies.position = Vector2(0.0, -46.0)
	_fireflies.amount = 6
	_fireflies.lifetime = 2.4
	_fireflies.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_fireflies.emission_sphere_radius = 16.0
	_fireflies.gravity = Vector2(0.0, -4.5)
	_fireflies.initial_velocity_min = 2.0
	_fireflies.initial_velocity_max = 6.0
	_fireflies.scale_amount_min = 1.2
	_fireflies.scale_amount_max = 2.1
	_fireflies.color = Color(0.72, 1.0, 0.78, 0.85)
	SparkleFx.style(_fireflies, "orb")
	_fireflies.emitting = _on_screen
	add_child(_fireflies)

	var vis := VisibleOnScreenNotifier2D.new()
	vis.rect = Rect2(-64.0, -96.0, 128.0, 112.0)
	vis.screen_entered.connect(_on_screen_entered)
	vis.screen_exited.connect(_on_screen_exited)
	add_child(vis)
	_on_screen = vis.is_on_screen()
	_fireflies.emitting = _on_screen

	var arc2_beacon := QuestBeacon.new()
	arc2_beacon.label_text = "Хранитель [E]"
	arc2_beacon.base_y = -76.0
	arc2_beacon.only_when_arc = 2
	arc2_beacon.hide_when_flag = "arc2_swamp_talked"
	arc2_beacon.fill_color = Color(0.68, 1.0, 0.78, 0.96)
	arc2_beacon.glow_color = Color(1.0, 0.88, 0.42, 0.48)
	add_child(arc2_beacon)

	var blueprint_beacon := QuestBeacon.new()
	blueprint_beacon.label_text = "Чертёж [E]"
	blueprint_beacon.base_y = -76.0
	blueprint_beacon.require_flag = "witness_marsh_done"
	blueprint_beacon.hide_when_flag = "swamp_cornelius_revealed"
	blueprint_beacon.fill_color = Color(1.0, 0.88, 0.44, 0.96)
	blueprint_beacon.glow_color = Color(0.68, 1.0, 0.78, 0.48)
	blueprint_beacon.label_color = Color(1.0, 0.95, 0.76)
	add_child(blueprint_beacon)

	_perch_burst = CPUParticles2D.new()
	_perch_burst.position = Vector2(0.0, -52.0)
	_perch_burst.one_shot = true
	_perch_burst.emitting = false
	_perch_burst.amount = 16
	_perch_burst.lifetime = 1.2
	_perch_burst.explosiveness = 0.8
	_perch_burst.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_perch_burst.emission_sphere_radius = 12.0
	_perch_burst.gravity = Vector2(0.0, -14.0)
	_perch_burst.initial_velocity_min = 14.0
	_perch_burst.initial_velocity_max = 32.0
	_perch_burst.scale_amount_min = 1.8
	_perch_burst.scale_amount_max = 3.0
	_perch_burst.color = Color("#ffe082")
	SparkleFx.style(_perch_burst, "star")
	add_child(_perch_burst)

	_build_speech_bubble()

	EventBus.dialogue_requested.connect(_on_dialogue_requested)
	EventBus.dialogue_closed.connect(_on_dialogue_closed)
	EventBus.ui_modal_changed.connect(_on_ui_modal_changed)
	EventBus.swamp_master_perch_requested.connect(_on_perch_requested)
	EventBus.vn_choice_made.connect(_on_vn_choice_made)


func _exit_tree() -> void:
	if EventBus.dialogue_requested.is_connected(_on_dialogue_requested):
		EventBus.dialogue_requested.disconnect(_on_dialogue_requested)
	if EventBus.dialogue_closed.is_connected(_on_dialogue_closed):
		EventBus.dialogue_closed.disconnect(_on_dialogue_closed)
	if EventBus.ui_modal_changed.is_connected(_on_ui_modal_changed):
		EventBus.ui_modal_changed.disconnect(_on_ui_modal_changed)
	if EventBus.swamp_master_perch_requested.is_connected(_on_perch_requested):
		EventBus.swamp_master_perch_requested.disconnect(_on_perch_requested)
	if EventBus.vn_choice_made.is_connected(_on_vn_choice_made):
		EventBus.vn_choice_made.disconnect(_on_vn_choice_made)
	_restore_perched_player()


func _build_speech_bubble() -> void:
	_speech_bubble = SpeechBubbleOverlay.new()
	_speech_bubble.z_index = 40
	_speech_bubble.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_speech_bubble.visible = false
	add_child(_speech_bubble)


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.45))
	draw_circle(Vector2(0.0, 2.0), 11.5, Color(0.06, 0.12, 0.08, 0.34))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _on_screen_entered() -> void:
	_on_screen = true
	if _fireflies != null:
		_fireflies.emitting = true


func _on_screen_exited() -> void:
	_on_screen = false
	if _fireflies != null:
		_fireflies.emitting = false


func _process(delta: float) -> void:
	var bubble_visible := _speech_bubble != null and _speech_bubble.visible
	if _on_screen or _is_perching or bubble_visible:
		_anim_clock += delta
		if _sprite != null:
			if _is_perching:
				_sprite.frame = 3 if int(_anim_clock * 3.5) % 2 == 0 else 2
			else:
				var cycle := fmod(_anim_clock, 4.4)
				if cycle > 4.08:
					_sprite.frame = 1  # gentle blink
				elif cycle > 2.3 and cycle < 2.65:
					_sprite.frame = 3  # soft chuckle / mug lift
				else:
					_sprite.frame = 0

		if bubble_visible:
			_speech_bubble.update_bubble(delta, SPEECH_ANCHOR, scale)

	if _dialogue_open or _ui_modal_open or not visible or not is_visible_in_tree():
		return

	var p_node := get_tree().get_first_node_in_group("player") as Node2D
	if p_node == null or global_position.distance_to(p_node.global_position) > 250.0:
		return

	_ambient_cd -= delta
	if _ambient_cd <= 0.0:
		_ambient_cd = randf_range(11.0, 17.5)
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
	var keys: Array[String] = AMBIENT_KEYS
	if FluffSystem.is_coronated():
		keys = AMBIENT_KEYS_CORONATED
	var k: String = keys[_ambient_idx % keys.size()]
	_ambient_idx += 1
	return DataRegistry.loc(k)


func _on_vn_choice_made(_episode_id: String, _choice_id: String, _trait_id: String) -> void:
	if not get_vn_ambient_lines().is_empty():
		_ambient_cd = minf(_ambient_cd, randf_range(2.5, 5.5))


func show_speech(msg: String, duration: float = 4.2) -> void:
	if _speech_bubble == null or msg.is_empty():
		return
	_speech_bubble.show_bubble(msg, duration, "swamp")
	_speech_bubble.update_bubble(0.0, SPEECH_ANCHOR, scale)


func get_prompt() -> String:
	return DataRegistry.loc("PROMPT_SWAMP_MASTER")


func get_prompt_text() -> String:
	return get_prompt()


func interact(player: Node = null) -> void:
	if _sprite != null and player is Node2D:
		var dx := (player as Node2D).global_position.x - global_position.x
		_sprite.flip_h = dx < -4.0
	if player != null and player.has_method("play_interaction_emote"):
		player.play_interaction_emote("greet", 0.85, global_position)
	AudioSystem.play_celebrate_chord()
	FluffSystem.mark_villager_met("swamp_master")
	if FluffSystem.story_arc == 2 and not FluffSystem.has_arc_flag("arc2_swamp_talked"):
		if not FluffSystem.has_arc_flag("arc2_swamp_coffee_asked"):
			EventBus.dialogue_requested.emit("swamp_master_coffee_request", self)
			return
		if FluffSystem.get_item_count("mint_coffee") >= 1:
			EventBus.dialogue_requested.emit("swamp_master_coffee_delivered", self)
			return
		if FluffSystem.get_item_count("swamp_coffee_base") < 1:
			FluffSystem.add_item("swamp_coffee_base", 1, true)
		EventBus.dialogue_requested.emit("swamp_master_coffee_waiting", self)
		return
	if FluffSystem.has_arc_flag("witness_marsh_done") and not FluffSystem.has_arc_flag("swamp_cornelius_revealed"):
		EventBus.dialogue_requested.emit("swamp_master_cornelius_truth", self)
		return
	if FluffSystem.has_arc_flag("witness_suetun_done") and not FluffSystem.has_arc_flag("swamp_suetun_clue_shown") and not FluffSystem.has_arc_flag("witness_marsh_done"):
		FluffSystem.mark_arc_flag("swamp_suetun_clue_shown")
		EventBus.dialogue_requested.emit("swamp_master_suetun_clue", self)
		return
	var dlg_id := "swamp_master_blessed" if FluffSystem.swamp_blessing_done else "swamp_master_greet"
	if FluffSystem.is_coronated() and not DataRegistry.get_dialogue("swamp_master_coronated_greet").is_empty():
		dlg_id = "swamp_master_coronated_greet"
		if get_tree().root.get_node_or_null("Main/MagicMarshesScene") != null:
			FluffSystem.mark_arc_flag("arc4_keeper_talked")
	EventBus.dialogue_requested.emit(dlg_id, self)


func perform_action(act: String) -> void:
	if act == "open_swamp_master":
		EventBus.swamp_master_requested.emit(0)


func _on_dialogue_requested(_id: String, _npc: Node) -> void:
	_dialogue_open = true
	if _speech_bubble != null:
		_speech_bubble.visible = false


func _on_dialogue_closed() -> void:
	_dialogue_open = false


func _on_ui_modal_changed(is_blocking: bool) -> void:
	_ui_modal_open = is_blocking
	if is_blocking and _speech_bubble != null:
		_speech_bubble.visible = false


func _on_perch_requested() -> void:
	if _is_perching or not is_inside_tree() or not is_visible_in_tree():
		return
	var p_node := get_tree().get_first_node_in_group("player") as PlayerPopushok
	if p_node == null or global_position.distance_to(p_node.global_position) > 260.0:
		return

	_is_perching = true
	_perched_player = p_node
	_perch_saved_pos = p_node.global_position
	p_node.is_animating_action = true
	p_node.velocity = Vector2.ZERO
	if p_node.visual != null:
		p_node.visual.is_moving = false
		p_node.visual.play_action("nap", 2.6)

	var perch_pos := global_position + Vector2(0.0, -48.0)
	p_node.z_index = 18
	var tw_hop := create_tween()
	tw_hop.tween_method(func(t: float) -> void:
		if not is_instance_valid(self) or not is_instance_valid(p_node):
			return
		var arc := -sin(t * PI) * 14.0
		p_node.global_position = _perch_saved_pos.lerp(perch_pos, t) + Vector2(0.0, arc)
	, 0.0, 1.0, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw_hop.finished
	if not is_instance_valid(self):
		_restore_perched_player()
		return

	if _perch_burst != null:
		_perch_burst.restart()
	AudioSystem.play_celebrate_chord()
	show_speech(DataRegistry.loc("CHIRP_SWAMP_ANTLERS"), 2.4)

	FluffSystem.energy = minf(100.0, FluffSystem.energy + 15.0)
	FluffSystem.change_fluffiness(10)
	FluffSystem._unlock_swamp_lore("antler_nests")
	FluffSystem.award_crown_milestone("swamp_antler_perch", 2)
	FluffSystem.check_achievements()
	EventBus.toast_message.emit("★ Малыш уютно устроился в тёплых рогах Хозяина Болот! (+15 энергии, +10 пушистости)")

	await get_tree().create_timer(2.2).timeout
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
	, 0.0, 1.0, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw_back.finished
	_restore_perched_player()
	_is_perching = false


func _restore_perched_player() -> void:
	if _perched_player != null and is_instance_valid(_perched_player):
		_perched_player.global_position = _perch_saved_pos
		_perched_player.z_index = 0
		_perched_player.is_animating_action = false
		if _perched_player.visual != null:
			_perched_player.visual.is_moving = false
	_perched_player = null
	_is_perching = false
