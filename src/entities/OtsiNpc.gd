class_name OtsiNpc
extends StaticBody2D

## Оци / Оцелот (Otsi): proud fiery crown prince of Dragon Castle, baker of berry pies,
## keeper of the magic mirror, vanity puff, and a very long dark braid.

const SPRITE_PATH := "res://assets/original/sprites/species/otsi_48x64.png"
const AMBIENT_LINES: Array[String] = [
	"Осторожно, не запутайся в моей длинной косе!",
	"Попробуй тёплый ягодный пирог — я старался!",
	"Длинная тёмная коса не для драк, а для уюта!",
]

var _sprite: Sprite2D
var _interact_area: Area2D
var _sparkles: CPUParticles2D
var _heart_burst: CPUParticles2D
var _speech_panel: PanelContainer
var _speech_label: Label
var _speech_timer: float = 0.0
var _ambient_cd: float = 8.2
var _ambient_idx: int = 0
var _anim_clock: float = 0.0
var _is_perching: bool = false
var _perched_player: PlayerPopushok = null
var _perch_saved_pos: Vector2 = Vector2.ZERO
var _dialogue_open: bool = false
var _ui_modal_open: bool = false


func _ready() -> void:
	if name.is_empty():
		name = "OtsiNpc"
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
	if ResourceLoader.exists(SPRITE_PATH):
		_sprite.texture = load(SPRITE_PATH)
	_sprite.hframes = 4
	_sprite.frame = 0
	_sprite.offset = Vector2(0.0, -30.0)
	add_child(_sprite)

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
	var sp_grad := Gradient.new()
	sp_grad.set_color(0, Color(1.0, 0.88, 0.44, 0.94))
	sp_grad.add_point(0.55, Color(1.0, 0.48, 0.20, 0.84))
	sp_grad.set_color(sp_grad.get_point_count() - 1, Color(0.84, 0.16, 0.24, 0.0))
	_sparkles.color_ramp = sp_grad
	_sparkles.emitting = true
	add_child(_sparkles)

	_heart_burst = CPUParticles2D.new()
	_heart_burst.position = Vector2(-10.0, -34.0)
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
	var hb_grad := Gradient.new()
	hb_grad.set_color(0, Color(1.0, 0.88, 0.40, 0.98))
	hb_grad.add_point(0.5, Color(1.0, 0.56, 0.68, 0.92))
	hb_grad.set_color(hb_grad.get_point_count() - 1, Color(1.0, 0.82, 0.54, 0.0))
	_heart_burst.color_ramp = hb_grad
	add_child(_heart_burst)

	_build_speech_bubble()

	EventBus.dialogue_requested.connect(_on_dialogue_requested)
	EventBus.dialogue_closed.connect(_on_dialogue_closed)
	EventBus.ui_modal_changed.connect(_on_ui_modal_changed)
	EventBus.otsi_braid_perch_requested.connect(_on_braid_perch_requested)


func _exit_tree() -> void:
	_restore_perched_player()


func _build_speech_bubble() -> void:
	_speech_panel = PanelContainer.new()
	_speech_panel.visible = false
	_speech_panel.z_index = 24
	_speech_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1.0, 0.97, 0.89, 0.96)
	sb.border_color = Color(0.76, 0.50, 0.18, 0.95)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 9
	sb.content_margin_right = 9
	sb.content_margin_top = 5
	sb.content_margin_bottom = 5
	_speech_panel.add_theme_stylebox_override("panel", sb)

	_speech_label = PopuhovoTheme.make_label("", 10, Color(0.26, 0.15, 0.08))
	_speech_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_speech_label.custom_minimum_size = Vector2(136.0, 0.0)
	_speech_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_speech_panel.add_child(_speech_label)
	_speech_panel.position = Vector2(-72.0, -90.0)
	add_child(_speech_panel)


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.45))
	draw_circle(Vector2(0.0, 2.0), 11.5, Color(0.16, 0.09, 0.05, 0.32))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _process(delta: float) -> void:
	_anim_clock += delta
	if _sprite != null:
		if _is_perching:
			_sprite.frame = 3 if int(_anim_clock * 4.0) % 2 == 0 else 2
		else:
			_sprite.frame = int(floor(_anim_clock / 0.55)) % 4

	if _speech_timer > 0.0:
		_speech_timer = maxf(0.0, _speech_timer - delta)
		if _speech_timer <= 0.0 and _speech_panel != null:
			_speech_panel.visible = false

	if _dialogue_open or _ui_modal_open or not visible or not is_visible_in_tree():
		return

	var p_node := get_tree().get_first_node_in_group("player") as Node2D
	if p_node == null or global_position.distance_to(p_node.global_position) > 260.0:
		return

	_ambient_cd -= delta
	if _ambient_cd <= 0.0:
		_ambient_cd = randf_range(8.0, 11.0)
		var msg: String = AMBIENT_LINES[_ambient_idx % AMBIENT_LINES.size()]
		_ambient_idx += 1
		show_speech(msg, 3.0)


func show_speech(msg: String, duration: float = 2.8) -> void:
	if _speech_panel == null or _speech_label == null or msg.is_empty():
		return
	_speech_label.text = msg
	_speech_panel.reset_size()
	var sz := _speech_panel.get_combined_minimum_size()
	_speech_panel.position = Vector2(-sz.x * 0.5, -sz.y - 68.0)
	_speech_panel.visible = true
	_speech_timer = duration


func get_prompt() -> String:
	return DataRegistry.loc("PROMPT_OTSI_TALK")


func get_prompt_text() -> String:
	return get_prompt()


func interact(player: Node = null) -> void:
	if _sprite != null and player is Node2D:
		var dx := (player as Node2D).global_position.x - global_position.x
		_sprite.flip_h = dx < -4.0
	if player != null and player.has_method("play_interaction_emote"):
		player.play_interaction_emote("greet", 0.85, global_position)
	AudioSystem.play_celebrate_chord()
	EventBus.dialogue_requested.emit("otsi_greet", self)


func _on_dialogue_requested(_id: String, _npc: Node) -> void:
	_dialogue_open = true


func _on_dialogue_closed() -> void:
	_dialogue_open = false


func _on_ui_modal_changed(is_blocking: bool) -> void:
	_ui_modal_open = is_blocking


func _on_braid_perch_requested() -> void:
	if _is_perching or not is_inside_tree() or not is_visible_in_tree():
		return
	var p_node := get_tree().get_first_node_in_group("player") as PlayerPopushok
	if p_node == null or global_position.distance_to(p_node.global_position) > 360.0:
		return

	_is_perching = true
	_perched_player = p_node
	_perch_saved_pos = p_node.global_position
	p_node.is_animating_action = true
	p_node.velocity = Vector2.ZERO
	if _sprite != null:
		_sprite.flip_h = false
	if p_node.visual != null:
		p_node.visual.is_moving = false
		p_node.visual.play_action("nap", 2.6)

	var perch_pos := global_position + Vector2(-10.0, -30.0)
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
		_heart_burst.restart()
	AudioSystem.play_celebrate_chord()
	var perch_msg := "Пи-пи! Мягкая косичка! ✨"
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
