class_name PlayerPopushok
extends CharacterBody2D

## Playable baby Popushok leaving Gnezdyuh's nest with a grey crown.

const MOVE_SPEED := 68.0
const FLY_SPEED := 94.0
const PUFF_HEAR_RADIUS := 76.0

var visual: PopushokVisual
var dialogue_open: bool = false
var ui_locked: bool = false
var is_in_bed: bool = false
var is_animating_action: bool = false
var indoor_mode: bool = false
var is_flying: bool = false
var is_napping: bool = false
var _nap_on_moss: bool = false
var _nap_timer: float = 0.0
var _nearby_interactables: Array[Node] = []
var _rested_aura: CPUParticles2D
var _nap_zzz_particles: CPUParticles2D
var _fizz_bubble_particles: CPUParticles2D
var _speed_spark_particles: CPUParticles2D
var _col_shape: CollisionShape2D


func _ready() -> void:
	add_to_group("player")
	collision_layer = 2
	collision_mask = 1

	_col_shape = CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 5.5
	_col_shape.shape = shape
	_col_shape.position = Vector2(0, -2)
	add_child(_col_shape)

	visual = PopushokVisual.new()
	visual.species_id = "player_baby"
	visual.is_player_visual = true
	add_child(visual)

	var sensor := Area2D.new()
	sensor.collision_layer = 0
	sensor.collision_mask = 4
	var scol := CollisionShape2D.new()
	var sshape := CircleShape2D.new()
	sshape.radius = 18.0
	scol.shape = sshape
	sensor.add_child(scol)
	add_child(sensor)

	sensor.area_entered.connect(_on_sensor_area_entered)
	sensor.area_exited.connect(_on_sensor_area_exited)

	EventBus.fluffiness_changed.connect(_on_fluffiness_changed)
	EventBus.crown_changed.connect(_on_crown_changed)
	EventBus.dialogue_requested.connect(_on_dialogue_requested)
	EventBus.dialogue_closed.connect(_on_dialogue_closed)
	EventBus.ui_modal_changed.connect(_on_ui_modal_changed)
	EventBus.well_rested_changed.connect(_on_well_rested_changed)
	EventBus.flight_unlocked.connect(_on_flight_unlocked)
	EventBus.item_eaten.connect(_on_item_eaten)
	EventBus.trepuh_collapse_triggered.connect(_on_trepuh_collapse)
	EventBus.wardrobe_changed.connect(_on_wardrobe_changed)
	EventBus.sandbox_buff_changed.connect(_on_sandbox_buff_changed)
	_update_player_appearance(FluffSystem.is_trepuh_state(), FluffSystem.is_gold_crown())
	EventBus.flight_mode_changed.emit(is_flying)

	_rested_aura = CPUParticles2D.new()
	_rested_aura.position = Vector2(0.0, -8.0)
	_rested_aura.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_rested_aura.emission_sphere_radius = 8.0
	_rested_aura.amount = 5
	_rested_aura.lifetime = 1.2
	_rested_aura.gravity = Vector2(0.0, -6.0)
	_rested_aura.scale_amount_min = 0.8
	_rested_aura.scale_amount_max = 1.3
	_rested_aura.color = Color(1.0, 0.90, 0.56, 0.85)
	_rested_aura.emitting = FluffSystem.is_well_rested()
	add_child(_rested_aura)

	_nap_zzz_particles = CPUParticles2D.new()
	_nap_zzz_particles.position = Vector2(4.0, -14.0)
	_nap_zzz_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_nap_zzz_particles.emission_sphere_radius = 6.0
	_nap_zzz_particles.amount = 4
	_nap_zzz_particles.lifetime = 1.6
	_nap_zzz_particles.gravity = Vector2(2.0, -8.0)
	_nap_zzz_particles.scale_amount_min = 1.0
	_nap_zzz_particles.scale_amount_max = 1.6
	_nap_zzz_particles.color = Color(0.86, 0.96, 1.0, 0.88)
	_nap_zzz_particles.emitting = false
	add_child(_nap_zzz_particles)

	_fizz_bubble_particles = CPUParticles2D.new()
	_fizz_bubble_particles.position = Vector2(0.0, -10.0)
	_fizz_bubble_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_fizz_bubble_particles.emission_sphere_radius = 10.0
	_fizz_bubble_particles.amount = 8
	_fizz_bubble_particles.lifetime = 1.4
	_fizz_bubble_particles.gravity = Vector2(0.0, -14.0)
	_fizz_bubble_particles.initial_velocity_min = 4.0
	_fizz_bubble_particles.initial_velocity_max = 12.0
	_fizz_bubble_particles.scale_amount_min = 1.5
	_fizz_bubble_particles.scale_amount_max = 2.6
	_fizz_bubble_particles.color = Color(0.76, 0.94, 1.0, 0.85)
	_fizz_bubble_particles.emitting = FluffSystem.sandbox_buff_id == "fizz_bubbles"
	add_child(_fizz_bubble_particles)

	_speed_spark_particles = CPUParticles2D.new()
	_speed_spark_particles.position = Vector2(0.0, -8.0)
	_speed_spark_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_speed_spark_particles.emission_sphere_radius = 7.0
	_speed_spark_particles.amount = 8
	_speed_spark_particles.lifetime = 0.75
	_speed_spark_particles.gravity = Vector2(0.0, -6.0)
	_speed_spark_particles.initial_velocity_min = 8.0
	_speed_spark_particles.initial_velocity_max = 18.0
	_speed_spark_particles.scale_amount_min = 1.2
	_speed_spark_particles.scale_amount_max = 2.2
	_speed_spark_particles.color = Color(1.0, 0.68, 0.24, 0.90)
	_speed_spark_particles.emitting = FluffSystem.sandbox_buff_id == "speed_cookie"
	add_child(_speed_spark_particles)


func _on_sandbox_buff_changed(buff_id: String, _rem: float) -> void:
	if _fizz_bubble_particles != null:
		_fizz_bubble_particles.emitting = (buff_id == "fizz_bubbles")
	if _speed_spark_particles != null:
		_speed_spark_particles.emitting = (buff_id == "speed_cookie")
	_update_player_appearance(FluffSystem.is_trepuh_state(), FluffSystem.is_gold_crown())
	if buff_id == "prickly_hair" and visual != null:
		visual.trigger_puff("🦔 Пых!")


func _on_well_rested_changed(is_active: bool, _rem: float) -> void:
	if _rested_aura != null:
		_rested_aura.emitting = is_active


func set_bed_mode(enabled: bool) -> void:
	is_in_bed = enabled
	if _col_shape != null:
		_col_shape.set_deferred("disabled", enabled)
	velocity = Vector2.ZERO
	if visual != null:
		visual.is_moving = false
	z_index = 2 if enabled else 0


func _physics_process(delta: float) -> void:
	if dialogue_open or ui_locked or is_in_bed or is_animating_action:
		velocity = Vector2.ZERO
		if not is_in_bed and not is_napping:
			visual.is_moving = false
		return

	if is_napping:
		_nap_timer += delta
		FluffSystem.apply_moss_nap_tick(delta, _nap_on_moss)
		var wake_vec := Input.get_vector("move_left", "move_right", "move_up", "move_down")
		if (_nap_timer > 0.35 and wake_vec.length() > 0.15) or (_nap_timer > 1.2 and FluffSystem.energy >= 99.5):
			wake_from_nap()
		return

	if is_flying and FluffSystem.energy <= 0.5 and _can_land_safely():
		set_flying(false, true)
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_TIRED_LANDED"))

	var input_vec := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var base_spd := FLY_SPEED if is_flying else MOVE_SPEED
	var spd := base_spd
	if FluffSystem.is_critical_trepuh():
		spd *= 0.58
	elif FluffSystem.is_trepuh_state():
		spd *= 0.84
	elif FluffSystem.is_exhausted():
		spd *= 0.72
	elif FluffSystem.is_sleepy():
		spd *= 0.88
	elif FluffSystem.is_well_rested():
		spd *= 1.22
	if FluffSystem.sandbox_buff_id == "speed_cookie":
		spd *= 1.35
	velocity = input_vec * spd
	visual.is_moving = input_vec.length() > 0.05
	visual.set_facing(input_vec.x)
	move_and_slide()
	_refresh_prompt()


func _unhandled_input(event: InputEvent) -> void:
	if dialogue_open or ui_locked or is_in_bed or is_animating_action:
		return

	if is_napping:
		if event.is_action_pressed("nap") or event.is_action_pressed("interact") or event.is_action_pressed("puff"):
			get_viewport().set_input_as_handled()
			wake_from_nap()
		return

	if event.is_action_pressed("puff"):
		get_viewport().set_input_as_handled()
		_do_puff()
	elif event.is_action_pressed("groom"):
		get_viewport().set_input_as_handled()
		do_groom()
	elif event.is_action_pressed("nap"):
		get_viewport().set_input_as_handled()
		do_nap()
	elif event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		_do_interact()
	elif event.is_action_pressed("toggle_flight"):
		get_viewport().set_input_as_handled()
		toggle_flight_mode()
	elif event.is_action_pressed("toggle_build"):
		get_viewport().set_input_as_handled()
		EventBus.build_mode_requested.emit("")


func toggle_flight_mode() -> void:
	if is_animating_action:
		return
	if indoor_mode:
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_NO_FLY_INDOORS"))
		return
	if not FluffSystem.flight_unlocked:
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_FLIGHT_LOCKED"))
		return
	if FluffSystem.is_trepuh_state():
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_NO_FLY_TREPUH"))
		return
	if not is_flying and FluffSystem.is_exhausted():
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_NO_FLY_TIRED"))
		return
	if is_flying:
		if not _can_land_safely():
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_CANT_LAND_HERE"))
			return
		set_flying(false, true)
	else:
		set_flying(true, true)


func set_flying(enabled: bool, play_fx: bool = true) -> void:
	if indoor_mode and enabled:
		enabled = false
	is_flying = enabled
	collision_mask = 8 if enabled else 1
	z_index = 6 if enabled else 0
	if visual != null:
		visual.set_flying(enabled)
		if play_fx:
			visual.trigger_puff(DataRegistry.loc("CHIRP_PUFF") if enabled else "")
	if play_fx:
		AudioSystem.play_chirp("player_baby" if enabled else "")
	EventBus.flight_mode_changed.emit(enabled)


func _can_land_safely() -> bool:
	if _col_shape == null or _col_shape.shape == null:
		return true
	var params := PhysicsShapeQueryParameters2D.new()
	params.shape = _col_shape.shape
	params.transform = _col_shape.global_transform
	params.collision_mask = 1
	params.exclude = [get_rid()]
	var hits := get_world_2d().direct_space_state.intersect_shape(params, 1)
	return hits.is_empty()


func _on_flight_unlocked() -> void:
	if not indoor_mode and not FluffSystem.is_trepuh_state():
		set_flying(true, true)


func _on_item_eaten(_item_id: String) -> void:
	if visual == null or is_in_bed or is_animating_action:
		return
	if FluffSystem.fruit_streak >= 3 and not FluffSystem.is_well_rested():
		visual.play_action("tummy_ache", 1.15)
	else:
		visual.play_action("eat", 1.0)


func play_interaction_emote(action_name: String, duration: float = 0.95, target_world_pos: Vector2 = Vector2.INF) -> void:
	if visual == null or is_in_bed:
		return
	var dir_x := (target_world_pos.x - global_position.x) if target_world_pos != Vector2.INF else 0.0
	visual.play_action(action_name, duration, dir_x)


func play_choreographed_spot_action(target_global_pos: Vector2, action_name: String, hold_duration: float, exit_action: String = "", mid_callback: Callable = Callable()) -> void:
	if is_animating_action or is_in_bed or visual == null:
		return
	is_animating_action = true
	velocity = Vector2.ZERO
	visual.is_moving = false
	EventBus.interact_prompt_changed.emit("")

	var start_pos := global_position
	var was_flying := is_flying
	if _col_shape != null:
		_col_shape.set_deferred("disabled", true)
	z_index = 12
	if was_flying:
		visual.set_flying(false)
	visual.set_facing(target_global_pos.x - start_pos.x)

	var tw_in := create_tween()
	tw_in.tween_method(func(p: float) -> void:
		if not is_instance_valid(self):
			return
		var arc_y := -sin(p * PI) * 10.0
		global_position = start_pos.lerp(target_global_pos, p) + Vector2(0.0, arc_y)
	, 0.0, 1.0, 0.26).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw_in.finished
	if not is_instance_valid(self):
		return

	global_position = target_global_pos
	visual.play_action(action_name, hold_duration)
	if mid_callback.is_valid():
		mid_callback.call()

	await get_tree().create_timer(hold_duration).timeout
	if not is_instance_valid(self):
		return

	visual.set_facing(start_pos.x - target_global_pos.x)
	var tw_out := create_tween()
	tw_out.tween_method(func(p: float) -> void:
		if not is_instance_valid(self):
			return
		var arc_y := -sin(p * PI) * 10.0
		global_position = target_global_pos.lerp(start_pos, p) + Vector2(0.0, arc_y)
	, 0.0, 1.0, 0.26).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw_out.finished
	if not is_instance_valid(self):
		return

	global_position = start_pos
	if _col_shape != null:
		_col_shape.set_deferred("disabled", false)
	z_index = 6 if was_flying else 0
	if was_flying and not FluffSystem.is_trepuh_state() and not indoor_mode:
		visual.set_flying(true)
	elif was_flying:
		set_flying(false, false)
	is_animating_action = false
	if not exit_action.is_empty() and visual != null:
		visual.play_action(exit_action, 0.65)
	_refresh_prompt()


func _do_puff() -> void:
	var active_id := "trepuh_state" if FluffSystem.is_trepuh_state() else "player_baby"
	var cfg := DataRegistry.get_popushok(active_id)
	var keys: Array = cfg.get("chirp_keys", ["CHIRP_PI"])
	var phrase := DataRegistry.loc(str(keys[randi() % keys.size()]))
	visual.trigger_puff(phrase)
	AudioSystem.play_chirp(active_id)
	EventBus.popushok_puffed.emit(global_position, active_id)


func do_groom() -> void:
	if dialogue_open or ui_locked or is_in_bed or is_animating_action or is_napping or visual == null:
		return
	if not FluffSystem.perform_self_groom():
		return
	visual.play_action("groom", 0.95)
	visual.show_speech(DataRegistry.loc("CHIRP_GROOM"), 1.6)
	AudioSystem.play_chirp("trepuh_state" if FluffSystem.is_trepuh_state() else "player_baby")


func do_nap() -> void:
	if is_napping:
		wake_from_nap()
		return
	start_outdoor_nap(Vector2.INF, false)


func start_outdoor_nap(spot_pos: Vector2 = Vector2.INF, on_soft_moss: bool = false) -> void:
	if dialogue_open or ui_locked or is_in_bed or is_animating_action or is_napping or visual == null:
		return
	if is_flying:
		if not _can_land_safely():
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_CANT_LAND_HERE"))
			return
		set_flying(false, false)

	if not on_soft_moss:
		for tnode in get_tree().get_nodes_in_group("bramble_thorns"):
			if tnode is Node2D and is_instance_valid(tnode) and (tnode as Node2D).is_visible_in_tree():
				if global_position.distance_to((tnode as Node2D).global_position) <= 42.0:
					visual.play_action("tummy_ache", 1.15)
					visual.show_speech(DataRegistry.loc("CHIRP_THORNS_OUCH"), 2.2)
					AudioSystem.play_chirp("trepuh_state")
					FluffSystem.apply_thorn_nap_fail()
					return
		for mnode in get_tree().get_nodes_in_group("soft_moss_beds"):
			if mnode is Node2D and is_instance_valid(mnode) and (mnode as Node2D).is_visible_in_tree():
				if global_position.distance_to((mnode as Node2D).global_position) <= 36.0:
					on_soft_moss = true
					spot_pos = (mnode as Node2D).global_position + Vector2(0.0, -2.0)
					break

	if spot_pos != Vector2.INF:
		var tw := create_tween()
		tw.tween_property(self, "global_position", spot_pos, 0.16).set_trans(Tween.TRANS_SINE)

	is_napping = true
	_nap_on_moss = on_soft_moss
	_nap_timer = 0.0
	velocity = Vector2.ZERO
	visual.is_moving = false
	visual.set_sleeping(true)
	if _nap_zzz_particles != null:
		_nap_zzz_particles.emitting = true
	visual.show_speech(DataRegistry.loc("CHIRP_NAP_ZZZ"), 2.0)
	AudioSystem.play_chirp("snezhik")
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_NAP_MOSS_START" if on_soft_moss else "TOAST_NAP_GROUND_START"))


func wake_from_nap() -> void:
	if not is_napping:
		return
	is_napping = false
	if visual != null:
		visual.set_sleeping(false)
		visual.play_action("greet", 0.75)
	if _nap_zzz_particles != null:
		_nap_zzz_particles.emitting = false
	var root := get_tree().root
	var damp := root != null and (
		root.get_node_or_null("Main/BrambleThicketScene") != null
		or root.get_node_or_null("Main/MagicMarshesScene") != null
	)
	FluffSystem.finish_moss_nap(_nap_on_moss, damp)
	AudioSystem.play_chirp("player_baby")


func _on_trepuh_collapse() -> void:
	if not is_visible_in_tree() or visual == null:
		return
	visual.play_action("tummy_ache", 1.25)
	visual.show_speech(DataRegistry.loc("CHIRP_TREPUH_COLLAPSE"), 2.4)
	AudioSystem.play_chirp("trepuh_state")


func _do_interact() -> void:
	var target := _get_closest_interactable()
	if target != null and target.has_method("interact"):
		target.interact(self)


func _get_closest_interactable() -> Node:
	var best: Node = null
	var best_d := INF
	for node in _nearby_interactables:
		if not is_instance_valid(node):
			continue
		var owner_node := node.get_parent()
		if owner_node == null:
			continue
		var d := global_position.distance_squared_to(owner_node.global_position)
		if d < best_d:
			best_d = d
			best = owner_node
	return best


func _refresh_prompt() -> void:
	var target := _get_closest_interactable()
	if target != null and target.has_method("get_prompt"):
		EventBus.interact_prompt_changed.emit(str(target.get_prompt()))
	else:
		EventBus.interact_prompt_changed.emit("")


func _on_sensor_area_entered(area: Area2D) -> void:
	if not _nearby_interactables.has(area):
		_nearby_interactables.append(area)
	_refresh_prompt()


func _on_sensor_area_exited(area: Area2D) -> void:
	_nearby_interactables.erase(area)
	_refresh_prompt()


func _on_fluffiness_changed(_val: int, is_trepuh: bool) -> void:
	_update_player_appearance(is_trepuh, FluffSystem.is_gold_crown())
	if is_trepuh and is_flying and _can_land_safely():
		set_flying(false, false)
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_NO_FLY_TREPUH"))


func _on_crown_changed(_pct: int, is_gold: bool) -> void:
	_update_player_appearance(FluffSystem.is_trepuh_state(), is_gold)


func _update_player_appearance(is_trepuh: bool, is_gold: bool) -> void:
	if is_trepuh or FluffSystem.sandbox_buff_id == "prickly_hair":
		visual.apply_species("trepuh_state", "trepuh_burrs")
	else:
		var crown := "crown_gold" if is_gold else "crown_grey"
		visual.apply_species("player_baby", crown)
	if visual != null:
		visual.refresh_player_wardrobe()


func _on_wardrobe_changed() -> void:
	if visual != null:
		visual.refresh_player_wardrobe()


func _on_dialogue_requested(_id: String, _npc: Node) -> void:
	dialogue_open = true
	EventBus.interact_prompt_changed.emit("")


func _on_dialogue_closed() -> void:
	dialogue_open = false
	_refresh_prompt()


func _on_ui_modal_changed(is_blocking: bool) -> void:
	ui_locked = is_blocking
	if ui_locked:
		EventBus.interact_prompt_changed.emit("")
	else:
		_refresh_prompt()
