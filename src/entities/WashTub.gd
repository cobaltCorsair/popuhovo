class_name WashTub
extends StaticBody2D

## Warm hot-spring wash tub with rising pixel steam wisps & splash audio.

const TUB_TEX := "res://assets/placeholder/glade_nest/village/village_wash_tub.png"


func _ready() -> void:
	collision_layer = 1
	collision_mask = 0

	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(28, 12)
	col.shape = shape
	col.position = Vector2(0, -5)
	add_child(col)

	var spr := Sprite2D.new()
	spr.texture = load(TUB_TEX)
	spr.position = Vector2(0, -14)
	add_child(spr)

	# Rising hot-spring steam particles (negative gravity!)
	var steam := CPUParticles2D.new()
	steam.position = Vector2(0, -22)
	steam.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	steam.emission_rect_extents = Vector2(10, 3)
	steam.amount = 6
	steam.lifetime = 1.4
	steam.gravity = Vector2(1.5, -10.0)
	steam.initial_velocity_min = 1.0
	steam.initial_velocity_max = 3.0
	steam.scale_amount_min = 1.2
	steam.scale_amount_max = 2.0
	steam.color = Color(0.96, 0.99, 1.0, 0.55)
	SparkleFx.style(steam, "steam")
	add_child(steam)

	var area := Area2D.new()
	area.collision_layer = 4
	area.collision_mask = 0
	var acol := CollisionShape2D.new()
	var ashape := CircleShape2D.new()
	ashape.radius = 20.0
	acol.shape = ashape
	area.add_child(acol)
	add_child(area)


func _get_following_trepuh() -> NpcPopushok:
	var node := get_tree().get_first_node_in_group("following_trepuh")
	if node is NpcPopushok and is_instance_valid(node) and not (node as NpcPopushok).is_washed:
		return node as NpcPopushok
	return null


func get_prompt() -> String:
	if _get_following_trepuh() != null:
		return DataRegistry.loc("PROMPT_WASH_TREPUH_TUB")
	return DataRegistry.loc("PROMPT_WASH")


func interact(player: Node) -> void:
	var trepuh := _get_following_trepuh()
	if trepuh != null:
		if trepuh.global_position.distance_to(global_position) > 120.0:
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_WAIT_TREPUH_BATH"))
			if trepuh.visual != null:
				trepuh.visual.show_speech(DataRegistry.loc("CHIRP_TREPUH_RUN_FAST"), 2.0)
			return
		trepuh.wash_at_bath(global_position + Vector2(0.0, -16.0), player)
		return
	if player != null and player.has_method("play_choreographed_spot_action"):
		player.play_choreographed_spot_action(
			global_position + Vector2(0.0, -16.0),
			"bath",
			1.15,
			"shake_dry",
			func() -> void:
				FluffSystem.wash_self()
				AudioSystem.play_wash_splash()
				if is_instance_valid(player) and "visual" in player and player.visual != null:
					player.visual.show_speech(DataRegistry.loc("CHIRP_PUFF"))
		)
	else:
		FluffSystem.wash_self()
		AudioSystem.play_wash_splash()
		if player != null and "visual" in player and player.visual != null:
			player.visual.trigger_puff(DataRegistry.loc("CHIRP_PUFF"))
