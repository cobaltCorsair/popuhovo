class_name LarnNpc
extends StaticBody2D

## Ларн (Larn): ancient ice-dragon guardian of Dragon Castle, calm architect,
## keeper of moonlit chronicles, frost crystals, and races beneath the chandelier.

const SPRITE_PATH := "res://assets/original/sprites/species/larn_48x64.png"
const TEX_NORMAL: Texture2D = preload("res://assets/original/sprites/species/larn_48x64.png")
const SPEECH_ANCHOR := Vector2(0.0, -68.0)

const AMBIENT_LINES: Array[String] = [
	"Я храню то, что дороже вечности...",
	"Пироги Оци опять приманили гостей...",
	"Кристалл холода ждёт на балконе.",
]
const AMBIENT_LINES_CORONATED: Array[String] = [
	"Чёрный король и Снежинка избрали волосы Оци своим троном...",
	"Я записал день Золотой Коронации в ледяную летопись замка.",
	"Оци ходит на цыпочках, лишь бы не разбудить двоих пушистиков.",
	"Золотая корона к лицу тебе — и замок стал вдвое теплее.",
]

var species_id: String = "larn"
var _sprite: Sprite2D
var _interact_area: Area2D
var _embers: CPUParticles2D
var _speech_bubble: SpeechBubbleOverlay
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
	_sprite.texture = TEX_NORMAL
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
	_speech_bubble = SpeechBubbleOverlay.new()
	_speech_bubble.z_index = 40
	_speech_bubble.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_speech_bubble.visible = false
	add_child(_speech_bubble)


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.45))
	draw_circle(Vector2(0.0, 2.0), 12.0, Color(0.14, 0.06, 0.05, 0.34))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _process(delta: float) -> void:
	_anim_clock += delta
	if _sprite != null:
		_sprite.frame = int(floor(_anim_clock / 0.55)) % 4

	if _speech_bubble != null:
		_speech_bubble.update_bubble(delta, SPEECH_ANCHOR, scale)

	if _dialogue_open or _ui_modal_open or not visible or not is_visible_in_tree():
		return

	var p_node := get_tree().get_first_node_in_group("player") as Node2D
	if p_node == null or global_position.distance_to(p_node.global_position) > 260.0:
		return

	_ambient_cd -= delta
	if _ambient_cd <= 0.0:
		_ambient_cd = randf_range(8.0, 11.0)
		var lines: Array[String] = AMBIENT_LINES
		if FluffSystem.is_coronated():
			lines = AMBIENT_LINES_CORONATED
		var msg: String = lines[_ambient_idx % lines.size()]
		_ambient_idx += 1
		show_speech(msg, 4.2)


func show_speech(msg: String, duration: float = 4.2) -> void:
	if _speech_bubble == null or msg.is_empty():
		return
	_speech_bubble.show_bubble(msg, duration, "snow")
	_speech_bubble.update_bubble(0.0, SPEECH_ANCHOR, scale)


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
	var dlg_id := "larn_greet"
	if FluffSystem.is_coronated() and not DataRegistry.get_dialogue("larn_coronated_greet").is_empty():
		dlg_id = "larn_coronated_greet"
	EventBus.dialogue_requested.emit(dlg_id, self)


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
