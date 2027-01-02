class_name BerryBush
extends StaticBody2D

## Harvestable 16-bit Popuhovo berry bush with ripe/empty sprite pairs and "Puff Feel" shake.

const BUSH_DIR := "res://assets/placeholder/glade_nest/bushes/"
const KNOWN_SPECIES := {
	"cloudberry": true,
	"blueberry": true,
	"strawberry": true,
	"raspberry": true,
	"cranberry": true,
	"pea": true,
	"currant": true,
	"lingonberry": true,
	"gooseberry": true,
}

@export var item_id: String = "cloudberry"

var has_berry: bool = true
var _sprite: Sprite2D
var _tex_full: Texture2D
var _tex_empty: Texture2D
var _leaf_burst: CPUParticles2D
var _regrow_timer: float = 0.0
var _shake_timer: float = 0.0


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0

	var species := item_id if KNOWN_SPECIES.has(item_id) else "cloudberry"
	_tex_full = load("%sbush_%s_full.png" % [BUSH_DIR, species])
	_tex_empty = load("%sbush_%s_empty.png" % [BUSH_DIR, species])

	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(20, 10)
	col.shape = shape
	col.position = Vector2(0, -4)
	add_child(col)

	_sprite = Sprite2D.new()
	_update_visual()
	add_child(_sprite)

	_leaf_burst = CPUParticles2D.new()
	_leaf_burst.position = Vector2(0, -10)
	_leaf_burst.emitting = false
	_leaf_burst.one_shot = true
	_leaf_burst.explosiveness = 0.9
	_leaf_burst.amount = 6
	_leaf_burst.lifetime = 0.55
	_leaf_burst.spread = 160.0
	_leaf_burst.gravity = Vector2(0, 42.0)
	_leaf_burst.initial_velocity_min = 12.0
	_leaf_burst.initial_velocity_max = 22.0
	_leaf_burst.scale_amount_min = 1.4
	_leaf_burst.scale_amount_max = 2.0
	_leaf_burst.color = Color(0.56, 0.82, 0.44, 0.95)
	SparkleFx.style(_leaf_burst, "petal")
	add_child(_leaf_burst)

	var area := Area2D.new()
	area.collision_layer = 4
	area.collision_mask = 0
	var acol := CollisionShape2D.new()
	var ashape := CircleShape2D.new()
	ashape.radius = 18.0
	acol.shape = ashape
	area.add_child(acol)
	add_child(area)
	set_process(false)


func _process(delta: float) -> void:
	if not has_berry:
		_regrow_timer -= delta
		if _regrow_timer <= 0.0:
			has_berry = true
			_update_visual()

	if _shake_timer > 0.0:
		_shake_timer -= delta
		_sprite.position.x = roundf(sin(_shake_timer * 55.0) * 1.5)
		if _shake_timer <= 0.0:
			_sprite.position.x = 0.0

	if has_berry and _shake_timer <= 0.0:
		set_process(false)


func _update_visual() -> void:
	var tex := _tex_full if has_berry else _tex_empty
	_sprite.texture = tex
	if tex != null:
		_sprite.position = Vector2(0.0, -float(tex.get_height()) * 0.44)


func get_prompt() -> String:
	if not has_berry:
		return ""
	var item_def := DataRegistry.get_item(item_id)
	var item_name := DataRegistry.loc(str(item_def.get("name_key", item_id)))
	return DataRegistry.loc("PROMPT_FORAGE") % item_name


func interact(player: Node) -> void:
	if has_berry:
		has_berry = false
		_regrow_timer = 18.0
		_shake_timer = 0.24
		set_process(true)
		_update_visual()
		var got := FluffSystem.forage_item(item_id)
		_leaf_burst.color = Color(1.0, 0.88, 0.34, 0.98) if got > 1 else Color(0.56, 0.82, 0.44, 0.95)
		_leaf_burst.restart()
		_leaf_burst.emitting = true
		AudioSystem.play_berry_pick()
		var item_def := DataRegistry.get_item(item_id)
		var item_name := DataRegistry.loc(str(item_def.get("name_key", item_id)))
		var pop_txt := ("★ +%d %s!" if got > 1 else "+%d %s") % [got, item_name]
		ForageNode.spawn_floating_pickup(get_parent(), global_position + Vector2(0.0, -18.0), pop_txt, got > 1)
		if player != null and player.has_method("play_interaction_emote"):
			player.play_interaction_emote("pick", 0.72, global_position)
	else:
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_BUSH_EMPTY"))
		if player != null and player.has_method("play_interaction_emote"):
			player.play_interaction_emote("peek", 0.72, global_position)
