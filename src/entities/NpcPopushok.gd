class_name NpcPopushok
extends StaticBody2D

## Villager or Wild Trepuh NPC with data-driven palette, puff-back response, and washing support.

@export var species_id: String = "snezhik"
@export var dialogue_id: String = "snezhik_greet"

var visual: PopushokVisual
var is_washed: bool = false
var is_following_player: bool = false
var _home_pos: Vector2
var _initial_home_pos: Vector2
var _col_shape: CollisionShape2D
var _interact_area: Area2D
var _wander_clock: float = 0.0
var _shy_whispered: bool = false
var _follow_chirp_timer: float = 4.5
var _follow_flying: bool = false
var _is_washing_at_bath: bool = false


func _ready() -> void:
	_home_pos = position
	_initial_home_pos = position
	collision_layer = 1
	collision_mask = 0

	_col_shape = CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 5.5
	_col_shape.shape = shape
	_col_shape.position = Vector2(0, -2)
	add_child(_col_shape)

	visual = PopushokVisual.new()
	visual.species_id = species_id
	add_child(visual)

	_interact_area = Area2D.new()
	_interact_area.collision_layer = 4
	_interact_area.collision_mask = 0
	var acol := CollisionShape2D.new()
	var ashape := CircleShape2D.new()
	ashape.radius = 12.0
	acol.shape = ashape
	_interact_area.add_child(acol)
	add_child(_interact_area)

	EventBus.popushok_puffed.connect(_on_world_puff)
	EventBus.trepuh_washed.connect(_on_trepuh_washed)
	EventBus.side_quest_changed.connect(_sync_quest_visual)
	_sync_quest_visual("", 0)


func _process(delta: float) -> void:
	if _is_washing_at_bath:
		return
	if is_following_player:
		var follow_target := get_tree().get_first_node_in_group("player") as PlayerPopushok
		if follow_target != null:
			var can_fly: bool = is_washed and species_id != "wild_trepuh"
			var want_fly: bool = can_fly and follow_target.is_flying
			if not can_fly:
				_follow_flying = false
				if visual != null:
					visual.set_flying(false)
				z_index = 0
			elif want_fly != _follow_flying:
				_follow_flying = want_fly
				if visual != null:
					visual.set_flying(want_fly)
				z_index = 6 if want_fly else 0
			var diff: Vector2 = follow_target.global_position - global_position
			var dist: float = diff.length()
			var min_gap := 24.0 if can_fly else 22.0
			if dist > min_gap:
				var spd := clampf(dist * 2.4, 64.0, 128.0) if can_fly else clampf(dist * 2.1, 56.0, 108.0)
				position += diff.normalized() * spd * delta
				if visual != null:
					visual.is_moving = true
					visual.set_facing(diff.x)
			elif visual != null:
				visual.is_moving = false
			if not follow_target.dialogue_open:
				_follow_chirp_timer -= delta
				if _follow_chirp_timer <= 0.0:
					if not is_washed:
						_follow_chirp_timer = 7.0
						if visual != null:
							visual.show_speech(DataRegistry.loc("CHIRP_TREPUH_RUN_FAST" if dist > 46.0 else "CHIRP_TREPUH_RUN_CLOSE"), 2.2)
					else:
						_follow_chirp_timer = 8.5
						if visual != null:
							visual.show_speech(DataRegistry.loc("CHIRP_FOLLOW_FAST" if dist > 56.0 else "CHIRP_FOLLOW_CLOSE"), 1.8)
		return

	# Gentle tiny idle sway / occasional step around home spot
	_wander_clock += delta
	var drift := sin(_wander_clock * 0.7 + _home_pos.x * 0.1) * 1.5
	position.x = _home_pos.x + drift
	if species_id == "wild_trepuh" and not is_washed and not _shy_whispered:
		var p_node := get_tree().get_first_node_in_group("player") as Node2D
		if p_node != null and global_position.distance_to(p_node.global_position) <= 78.0:
			_shy_whispered = true
			if visual != null:
				visual.play_action("peek", 0.9, -(p_node.global_position.x - global_position.x))
				visual.show_speech(DataRegistry.loc("CHIRP_SHY_SNEZHINKA"), 2.4)


func get_prompt() -> String:
	return DataRegistry.loc("PROMPT_TALK")


func interact(player: Node) -> void:
	if visual != null:
		var dir_x: float = ((player as Node2D).global_position.x - global_position.x) if player is Node2D else 0.0
		if species_id == "wild_trepuh" and not is_washed:
			visual.play_action("peek", 0.9, -dir_x)
		else:
			visual.play_action("greet", 0.85, dir_x)
	if player != null and player.has_method("play_interaction_emote"):
		player.play_interaction_emote("greet", 0.85, global_position)
	var dlg_id := _resolve_dialogue_id()
	EventBus.dialogue_requested.emit(dlg_id, self)


func _resolve_dialogue_id() -> String:
	if species_id == "blueberry_popuh":
		match FluffSystem.poetry_quest_stage:
			0:
				return "blueberry_quest_start"
			1:
				return "blueberry_wait_poem"
			2:
				return "blueberry_check_pawprint"
			3:
				return "blueberry_wait_strawberry"
			4:
				return "blueberry_quest_complete"
			_:
				return "blueberry_happy_after"
	elif species_id == "strawberry_popuh" and dialogue_id == "strawberry_greenhouse_greet":
		match FluffSystem.poetry_quest_stage:
			1:
				return "strawberry_give_poem"
			2:
				return "strawberry_still_upset"
			3:
				return "strawberry_forgive_blueberry"
			4, 5:
				return "strawberry_happy_after"
			_:
				return dialogue_id
	elif species_id == "healer_trepuh" or species_id == "healer_popuh":
		if FluffSystem.poetry_quest_stage == 2:
			return "healer_confront_culprit"
		elif FluffSystem.poetry_quest_stage >= 3:
			return "healer_clean_after" if FluffSystem.healer_washed else "healer_after_confess"
		else:
			return "healer_grumble_poem"
	elif species_id == "snezhik" and FluffSystem.is_snezhinka_with_gnezdyuh():
		match FluffSystem.snowflake_quest_stage:
			0:
				return "snezhinka_snowflake_stolen"
			1:
				return "snezhinka_wait_snowflake"
			2:
				return "snezhinka_snowflake_returned"
			_:
				return "trepuh_clean"
	elif species_id == "fire_popuh":
		return "fire_popuh_healer_clean" if FluffSystem.healer_washed else "fire_popuh_greet"
	return dialogue_id


func _sync_quest_visual(_qid: String, _st: int) -> void:
	if visual == null:
		return
	if species_id == "healer_trepuh" and FluffSystem.healer_washed:
		species_id = "healer_popuh"
		is_washed = true
		visual.apply_species("healer_popuh", "none")
	elif species_id == "snezhik":
		visual.apply_species("snezhik", "none" if FluffSystem.is_snezhinka_missing_snowflake() else "snowflake")


func perform_action(act: String) -> void:
	if act == "wash_healer_trepuh":
		if not FluffSystem.healer_washed:
			is_washed = true
			species_id = "healer_popuh"
			if visual != null:
				visual.apply_species("healer_popuh", "none")
				visual.play_action("bath", 1.0)
				visual.trigger_puff(DataRegistry.loc("CHIRP_HEALER_HUM"))
			AudioSystem.play_wash_splash()
			FluffSystem.wash_healer_trepuh()


func start_leading_to_bath() -> void:
	if is_washed or is_following_player or _is_washing_at_bath:
		return
	FluffSystem.share_one_berry()
	FluffSystem.set_trepuh_leading_to_bath(true)
	is_following_player = true
	_follow_flying = false
	_is_washing_at_bath = false
	dialogue_id = "trepuh_follow_to_bath"
	_follow_chirp_timer = 3.2
	z_index = 0
	add_to_group("following_trepuh")
	if _col_shape != null:
		_col_shape.set_deferred("disabled", true)
	if visual != null:
		visual.set_flying(false)
		visual.play_action("greet", 0.85)
		visual.show_speech(DataRegistry.loc("CHIRP_TREPUH_FOLLOW_START"), 2.4)
	AudioSystem.play_chirp("wild_trepuh")
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_LEAD_TREPUH_TO_BATH"))
	var player := get_tree().get_first_node_in_group("player")
	if player != null and player.has_method("play_interaction_emote"):
		player.play_interaction_emote("greet", 0.85, global_position)


func restore_leading_to_bath_silent() -> void:
	set_hidden_away(false)
	is_washed = false
	species_id = "wild_trepuh"
	is_following_player = true
	_follow_flying = false
	_is_washing_at_bath = false
	dialogue_id = "trepuh_follow_to_bath"
	z_index = 0
	add_to_group("following_trepuh")
	if _col_shape != null:
		_col_shape.set_deferred("disabled", true)
	if visual != null:
		visual.apply_species("wild_trepuh")
		visual.set_flying(false)
		visual.is_moving = false


func start_following_player() -> void:
	remove_from_group("following_trepuh")
	is_following_player = true
	_is_washing_at_bath = false
	dialogue_id = "snezhinka_escort_chat"
	_follow_chirp_timer = 4.0
	_follow_flying = false
	z_index = 0
	if _col_shape != null:
		_col_shape.set_deferred("disabled", true)


func settle_at_home(new_home: Vector2) -> void:
	remove_from_group("following_trepuh")
	is_following_player = false
	_follow_flying = false
	_is_washing_at_bath = false
	_home_pos = new_home
	position = new_home
	z_index = 0
	dialogue_id = "trepuh_clean"
	if _col_shape != null:
		_col_shape.set_deferred("disabled", false)
	if visual != null:
		visual.set_flying(false)
		visual.is_moving = false


func apply_clean_state_silent() -> void:
	remove_from_group("following_trepuh")
	_is_washing_at_bath = false
	is_washed = true
	species_id = "snezhik"
	dialogue_id = "trepuh_clean"
	if visual != null:
		visual.apply_species("snezhik")


func set_hidden_away(hidden: bool) -> void:
	remove_from_group("following_trepuh")
	visible = not hidden
	is_following_player = false
	_follow_flying = false
	_is_washing_at_bath = false
	process_mode = Node.PROCESS_MODE_DISABLED if hidden else Node.PROCESS_MODE_INHERIT
	if _col_shape != null:
		_col_shape.set_deferred("disabled", hidden)
	if _interact_area != null:
		_interact_area.set_deferred("monitorable", not hidden)


func reset_to_wild_trepuh() -> void:
	set_hidden_away(false)
	remove_from_group("following_trepuh")
	is_washed = false
	is_following_player = false
	_follow_flying = false
	_is_washing_at_bath = false
	_shy_whispered = false
	_home_pos = _initial_home_pos
	position = _initial_home_pos
	z_index = 0
	species_id = "wild_trepuh"
	dialogue_id = "trepuh_dirty"
	if _col_shape != null:
		_col_shape.set_deferred("disabled", false)
	if visual != null:
		visual.set_flying(false)
		visual.is_moving = false
		visual.apply_species("wild_trepuh")


func wash_at_bath(bath_world_pos: Vector2, player: Node = null) -> void:
	if is_washed or _is_washing_at_bath:
		return
	_is_washing_at_bath = true
	is_following_player = false
	_follow_flying = false
	if visual != null:
		visual.set_flying(false)
		visual.is_moving = false

	if player is PlayerPopushok:
		var p_node := player as PlayerPopushok
		p_node.is_animating_action = true
		p_node.velocity = Vector2.ZERO
		if p_node.visual != null:
			p_node.visual.is_moving = false
			p_node.visual.play_action("groom", 1.85, bath_world_pos.x - p_node.global_position.x)
		EventBus.interact_prompt_changed.emit("")

	var start_pos := global_position
	z_index = 12
	if visual != null:
		visual.set_facing(bath_world_pos.x - start_pos.x)

	var tw_in := create_tween()
	tw_in.tween_method(func(p: float) -> void:
		if not is_instance_valid(self):
			return
		var arc_y := -sin(p * PI) * 10.0
		global_position = start_pos.lerp(bath_world_pos, p) + Vector2(0.0, arc_y)
	, 0.0, 1.0, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw_in.finished
	if not is_instance_valid(self):
		_unlock_player_after_bath(player)
		return

	global_position = bath_world_pos
	AudioSystem.play_wash_splash()
	if visual != null:
		visual.play_action("bath", 1.1)

	await get_tree().create_timer(0.72).timeout
	if not is_instance_valid(self):
		_unlock_player_after_bath(player)
		return

	var cfg := DataRegistry.get_popushok(species_id)
	var clean_id := str(cfg.get("clean_species_id", "snezhik"))
	is_washed = true
	species_id = clean_id
	remove_from_group("following_trepuh")
	if visual != null:
		visual.apply_species(clean_id)
		visual.trigger_puff(DataRegistry.loc("CHIRP_MUKH"))
	AudioSystem.play_celebrate_chord()
	FluffSystem.wash_wild_trepuh(name)

	if visual != null:
		visual.modulate = Color(2.2, 2.2, 2.2, 1.0)
	await get_tree().create_timer(0.08).timeout
	if is_instance_valid(visual):
		visual.modulate = Color.WHITE

	await get_tree().create_timer(0.28).timeout
	if not is_instance_valid(self):
		_unlock_player_after_bath(player)
		return

	if visual != null:
		visual.play_action("shake_dry", 0.52)
	await get_tree().create_timer(0.45).timeout
	if not is_instance_valid(self):
		_unlock_player_after_bath(player)
		return

	var exit_pos := start_pos
	if player is Node2D:
		var p_pos := (player as Node2D).global_position
		exit_pos = p_pos + Vector2(20.0 if p_pos.x <= bath_world_pos.x else -20.0, 4.0)
	var from_pos := global_position
	if visual != null:
		visual.set_facing(exit_pos.x - from_pos.x)

	var tw_out := create_tween()
	tw_out.tween_method(func(p: float) -> void:
		if not is_instance_valid(self):
			return
		var arc_y := -sin(p * PI) * 10.0
		global_position = from_pos.lerp(exit_pos, p) + Vector2(0.0, arc_y)
	, 0.0, 1.0, 0.26).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw_out.finished
	if not is_instance_valid(self):
		_unlock_player_after_bath(player)
		return

	global_position = exit_pos
	_is_washing_at_bath = false
	start_following_player()
	_unlock_player_after_bath(player)
	if visual != null:
		visual.play_action("greet", 0.95)
	EventBus.dialogue_requested.emit("snezhinka_rescued", self)


func _unlock_player_after_bath(player: Node) -> void:
	if is_instance_valid(player) and player is PlayerPopushok:
		var p_node := player as PlayerPopushok
		p_node.is_animating_action = false
		p_node._refresh_prompt()


func wash_into_clean_popushok() -> void:
	if is_washed:
		return
	remove_from_group("following_trepuh")
	FluffSystem.share_one_berry()
	var cfg := DataRegistry.get_popushok(species_id)
	var clean_id := str(cfg.get("clean_species_id", "snezhik"))
	is_washed = true
	species_id = clean_id
	visual.apply_species(clean_id)
	start_following_player()
	visual.play_action("bath", 0.95)
	visual.trigger_puff(DataRegistry.loc("CHIRP_MUKH"))
	AudioSystem.play_celebrate_chord()
	FluffSystem.wash_wild_trepuh(name)
	var player := get_tree().get_first_node_in_group("player")
	if player != null and player.has_method("play_interaction_emote"):
		player.play_interaction_emote("groom", 0.95, global_position)

	# Cozy 2-frame pure-white celebration flash (adapted from hit-feel juice)
	visual.modulate = Color(2.2, 2.2, 2.2, 1.0)
	await get_tree().create_timer(0.08).timeout
	if is_instance_valid(visual):
		visual.modulate = Color.WHITE
	await get_tree().create_timer(0.57).timeout
	if not is_instance_valid(self):
		return
	if visual != null:
		visual.play_action("greet", 0.95)
	EventBus.dialogue_requested.emit("snezhinka_rescued", self)


func _on_world_puff(origin: Vector2, _src_species: String) -> void:
	if global_position.distance_to(origin) <= 84.0:
		await get_tree().create_timer(0.18).timeout
		if not is_instance_valid(self):
			return
		var cfg := DataRegistry.get_popushok(species_id)
		var keys: Array = cfg.get("chirp_keys", ["CHIRP_PI"])
		var phrase := DataRegistry.loc(str(keys[randi() % keys.size()]))
		visual.trigger_puff(phrase)
		AudioSystem.play_chirp(species_id)


func _on_trepuh_washed(_npc_id: String) -> void:
	pass
