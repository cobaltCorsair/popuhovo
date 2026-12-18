class_name LarnNpc
extends StaticBody2D

## Ларн (Larn): ancient ice-dragon guardian of Dragon Castle, calm architect,
## keeper of moonlit chronicles, frost crystals, and races beneath the chandelier.

const SPRITE_PATH := "res://assets/original/sprites/species/larn_48x64.png"
const AMBIENT_LINES: Array[String] = [
	"Я храню то, что дороже вечности...",
	"Пироги Оци опять приманили гостей...",
	"Кристалл холода ждёт на балконе.",
]

var _sprite: Sprite2D
var _interact_area: Area2D
var _embers: CPUParticles2D
var _speech_panel: PanelContainer
var _speech_label: Label
var _speech_timer: float = 0.0
var _ambient_cd: float = 6.5
var _ambient_idx: int = 0
var _anim_clock: float = 0.0
var _dialogue_open: bool = false
var _ui_modal_open: bool = false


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
	if ResourceLoader.exists(SPRITE_PATH):
		_sprite.texture = load(SPRITE_PATH)
	_sprite.hframes = 4
	_sprite.frame = 0
	_sprite.offset = Vector2(0.0, -30.0)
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
	var grad := Gradient.new()
	grad.set_color(0, Color(0.86, 0.96, 1.0, 0.94))
	grad.add_point(0.55, Color(0.46, 0.80, 1.0, 0.82))
	grad.set_color(grad.get_point_count() - 1, Color(0.28, 0.56, 0.92, 0.0))
	_embers.color_ramp = grad
	_embers.emitting = true
	add_child(_embers)

	_build_speech_bubble()

	EventBus.dialogue_requested.connect(_on_dialogue_requested)
	EventBus.dialogue_closed.connect(_on_dialogue_closed)
	EventBus.ui_modal_changed.connect(_on_ui_modal_changed)


func _build_speech_bubble() -> void:
	_speech_panel = PanelContainer.new()
	_speech_panel.visible = false
	_speech_panel.z_index = 24
	_speech_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.99, 0.95, 0.86, 0.96)
	sb.border_color = Color(0.62, 0.20, 0.18, 0.95)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 9
	sb.content_margin_right = 9
	sb.content_margin_top = 5
	sb.content_margin_bottom = 5
	_speech_panel.add_theme_stylebox_override("panel", sb)

	_speech_label = PopuhovoTheme.make_label("", 10, Color(0.24, 0.10, 0.08))
	_speech_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_speech_label.custom_minimum_size = Vector2(132.0, 0.0)
	_speech_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_speech_panel.add_child(_speech_label)
	_speech_panel.position = Vector2(-72.0, -90.0)
	add_child(_speech_panel)


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.45))
	draw_circle(Vector2(0.0, 2.0), 12.0, Color(0.14, 0.06, 0.05, 0.34))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _process(delta: float) -> void:
	_anim_clock += delta
	if _sprite != null:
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
	return DataRegistry.loc("PROMPT_LARN_TALK")


func get_prompt_text() -> String:
	return get_prompt()


func interact(player: Node = null) -> void:
	if _sprite != null and player is Node2D:
		var dx := (player as Node2D).global_position.x - global_position.x
		_sprite.flip_h = dx < -4.0
	if player != null and player.has_method("play_interaction_emote"):
		player.play_interaction_emote("greet", 0.85, global_position)
	AudioSystem.play_celebrate_chord()
	EventBus.dialogue_requested.emit("larn_greet", self)


func _on_dialogue_requested(_id: String, _npc: Node) -> void:
	_dialogue_open = true


func _on_dialogue_closed() -> void:
	_dialogue_open = false


func _on_ui_modal_changed(is_blocking: bool) -> void:
	_ui_modal_open = is_blocking
