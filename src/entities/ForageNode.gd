class_name ForageNode
extends StaticBody2D

## Harvestable wild biome forage node (mint, clover, hazelnut, rosehip, bog cotton, glowcap mushroom)
## with shake animation, leaf/sparkle bursts, floating "+1 / ★ +2" feedback, and 24s regrowth.

const BUSH_DIR := "res://assets/placeholder/glade_nest/bushes/"
const SPRITE_BY_ITEM := {
	"mint": "bush_herbs_mint.png",
	"clover": "bush_clover_bluebells.png",
	"hazelnut": "bush_hazelnut.png",
	"rosehip": "bush_rosehip.png",
	"bog_cotton": "bush_bog_cotton_reeds.png",
	"bog_mushroom": "bush_bog_mushrooms.png",
}
const REGROW_SECONDS := 24.0


class FloatingPickupLabel extends Node2D:
	var label_text: String = ""
	var is_bonus: bool = false
	var _clock: float = 0.0
	var _start_pos: Vector2 = Vector2.ZERO
	var _lbl: Label

	func _ready() -> void:
		z_index = 60
		_start_pos = position
		_lbl = PopuhovoTheme.make_label(label_text, 10 if is_bonus else 9, Color(1.0, 0.90, 0.42) if is_bonus else PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_CENTER, true)
		_lbl.add_theme_color_override("font_outline_color", Color(0.14, 0.07, 0.03, 0.96))
		_lbl.add_theme_constant_override("outline_size", 2)
		_lbl.custom_minimum_size = Vector2(140.0, 18.0)
		_lbl.size = Vector2(140.0, 18.0)
		_lbl.position = Vector2(-70.0, -9.0)
		add_child(_lbl)

	func _process(delta: float) -> void:
		_clock += delta
		var t := clampf(_clock / 0.95, 0.0, 1.0)
		position = _start_pos + Vector2(0.0, -22.0 * (1.0 - pow(1.0 - t, 2.0)))
		if _lbl != null:
			_lbl.modulate.a = 1.0 - smoothstep(0.55, 1.0, t)
		if t >= 1.0:
			queue_free()


static func spawn_floating_pickup(parent_node: Node, world_pos: Vector2, text: String, is_bonus: bool = false) -> void:
	if parent_node == null:
		return
	var pop := FloatingPickupLabel.new()
	pop.position = world_pos
	pop.label_text = text
	pop.is_bonus = is_bonus
	parent_node.add_child(pop)


@export var item_id: String = "mint"
@export var flip_h: bool = false

var has_harvest: bool = true
var _on_screen: bool = false
var _sprite: Sprite2D
var _sparkle: CPUParticles2D
var _burst: CPUParticles2D
var _regrow_timer: float = 0.0
var _shake_timer: float = 0.0


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0

	var fname := str(SPRITE_BY_ITEM.get(item_id, "bush_herbs_mint.png"))
	var tex := load("%s%s" % [BUSH_DIR, fname]) as Texture2D

	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(14, 7) if (item_id == "clover" or item_id == "bog_mushroom") else Vector2(20, 9)
	col.shape = shape
	col.position = Vector2(0, -4)
	add_child(col)

	_sprite = Sprite2D.new()
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.flip_h = flip_h
	_sprite.texture = tex
	if tex != null:
		_sprite.position = Vector2(0.0, -float(tex.get_height()) * 0.44)
	add_child(_sprite)

	_sparkle = CPUParticles2D.new()
	_sparkle.position = Vector2(0.0, -10.0)
	_sparkle.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_sparkle.emission_sphere_radius = 10.0
	_sparkle.amount = 3
	_sparkle.lifetime = 1.6
	_sparkle.gravity = Vector2(0.0, -4.0)
	_sparkle.initial_velocity_min = 1.0
	_sparkle.initial_velocity_max = 3.0
	_sparkle.scale_amount_min = 0.9
	_sparkle.scale_amount_max = 1.4
	_sparkle.color = Color(0.64, 0.98, 0.88, 0.72) if item_id == "bog_mushroom" else Color(1.0, 0.94, 0.62, 0.62)
	SparkleFx.style(_sparkle, "sparkle")
	_sparkle.emitting = true
	add_child(_sparkle)

	_burst = CPUParticles2D.new()
	_burst.position = Vector2(0.0, -10.0)
	_burst.emitting = false
	_burst.one_shot = true
	_burst.explosiveness = 0.9
	_burst.amount = 6
	_burst.lifetime = 0.55
	_burst.spread = 160.0
	_burst.gravity = Vector2(0.0, 40.0)
	_burst.initial_velocity_min = 12.0
	_burst.initial_velocity_max = 22.0
	_burst.scale_amount_min = 1.3
	_burst.scale_amount_max = 2.0
	_burst.color = Color(0.56, 0.86, 0.52, 0.95)
	SparkleFx.style(_burst, "petal")
	add_child(_burst)

	var area := Area2D.new()
	area.collision_layer = 4
	area.collision_mask = 0
	var acol := CollisionShape2D.new()
	var ashape := CircleShape2D.new()
	ashape.radius = 18.0
	acol.shape = ashape
	area.add_child(acol)
	add_child(area)

	var vis := VisibleOnScreenNotifier2D.new()
	vis.rect = Rect2(-52.0, -68.0, 104.0, 84.0)
	vis.screen_entered.connect(_on_screen_entered)
	vis.screen_exited.connect(_on_screen_exited)
	add_child(vis)
	_on_screen = vis.is_on_screen()

	_update_visual()
	set_process(false)


func _on_screen_entered() -> void:
	_on_screen = true
	_sync_sparkle()


func _on_screen_exited() -> void:
	_on_screen = false
	_sync_sparkle()


func _sync_sparkle() -> void:
	if _sparkle != null:
		_sparkle.emitting = has_harvest and _on_screen


func _process(delta: float) -> void:
	if not has_harvest:
		_regrow_timer -= delta
		if _regrow_timer <= 0.0:
			has_harvest = true
			_update_visual()

	if _shake_timer > 0.0:
		_shake_timer -= delta
		_sprite.position.x = roundf(sin(_shake_timer * 55.0) * 1.5)
		if _shake_timer <= 0.0:
			_sprite.position.x = 0.0

	if has_harvest and _shake_timer <= 0.0:
		set_process(false)


func _update_visual() -> void:
	if _sprite != null:
		_sprite.modulate = Color.WHITE if has_harvest else Color(0.70, 0.74, 0.70, 0.68)
		_sprite.scale = Vector2.ONE if has_harvest else Vector2(0.86, 0.78)
	_sync_sparkle()


func get_prompt() -> String:
	if not has_harvest:
		return ""
	var item_def := DataRegistry.get_item(item_id)
	var item_name := DataRegistry.loc(str(item_def.get("name_key", item_id)))
	return DataRegistry.loc("PROMPT_FORAGE") % item_name


func interact(player: Node) -> void:
	if has_harvest:
		has_harvest = false
		_regrow_timer = REGROW_SECONDS
		_shake_timer = 0.24
		set_process(true)
		_update_visual()
		var got := FluffSystem.forage_item(item_id)
		_burst.color = Color(1.0, 0.88, 0.34, 0.98) if got > 1 else Color(0.56, 0.86, 0.52, 0.95)
		_burst.restart()
		_burst.emitting = true
		AudioSystem.play_berry_pick()
		var item_def := DataRegistry.get_item(item_id)
		var item_name := DataRegistry.loc(str(item_def.get("name_key", item_id)))
		var pop_txt := ("★ +%d %s!" if got > 1 else "+%d %s") % [got, item_name]
		spawn_floating_pickup(get_parent(), global_position + Vector2(0.0, -18.0), pop_txt, got > 1)
		if player != null and player.has_method("play_interaction_emote"):
			player.play_interaction_emote("pick", 0.72, global_position)
	else:
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_BUSH_EMPTY"))
		if player != null and player.has_method("play_interaction_emote"):
			player.play_interaction_emote("peek", 0.72, global_position)
