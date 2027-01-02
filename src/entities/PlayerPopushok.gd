class_name PlayerPopushok
extends CharacterBody2D

## Playable baby Popushok leaving Gnezdyuh's nest with a grey crown.

const MOVE_SPEED := 68.0
const FLY_SPEED := 94.0
const PUFF_HEAR_RADIUS := 76.0
const PAWPRINT_STEP_PX := 13.0


class PawPrintTrail extends Node2D:
	const MAX_PRINTS: int = 48
	const PRINT_LIFETIME: float = 5.5

	var _prints: Array[Dictionary] = []

	func _init() -> void:
		top_level = true
		z_index = -2
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func add_print(world_pos: Vector2, paws_id: String, surface_kind: String, dir_vec: Vector2, is_left: bool) -> void:
		var perp := Vector2(-dir_vec.y, dir_vec.x).normalized()
		if perp.length_squared() < 0.01:
			perp = Vector2(0.0, 1.0)
		var side_sign := -1.0 if is_left else 1.0
		var stamp_pos := world_pos + perp * (side_sign * 2.2)
		_prints.append({
			"pos": stamp_pos,
			"paws_id": paws_id,
			"surface": surface_kind,
			"dir": dir_vec.normalized() if dir_vec.length_squared() > 0.01 else Vector2.RIGHT,
			"age": 0.0,
		})
		while _prints.size() > MAX_PRINTS:
			_prints.pop_front()
		queue_redraw()

	func clear_prints() -> void:
		if not _prints.is_empty():
			_prints.clear()
			queue_redraw()

	func _process(delta: float) -> void:
		if _prints.is_empty():
			return
		var i := _prints.size() - 1
		while i >= 0:
			var entry: Dictionary = _prints[i]
			var next_age: float = float(entry["age"]) + delta
			if next_age >= PRINT_LIFETIME:
				_prints.remove_at(i)
			else:
				entry["age"] = next_age
			i -= 1
		queue_redraw()

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), w, h), col)

	func _draw() -> void:
		for entry: Dictionary in _prints:
			var p: Vector2 = entry["pos"]
			var paws_id: String = str(entry["paws_id"])
			var surface: String = str(entry["surface"])
			var age: float = float(entry["age"])
			var fade: float = clampf(1.0 - (age / PRINT_LIFETIME), 0.0, 1.0)
			fade = fade * fade

			if surface == "ice":
				var d: Vector2 = entry["dir"]
				var blade_col := Color(0.84, 0.96, 1.0, 0.56 * fade)
				var glint_col := Color(1.0, 1.0, 1.0, 0.42 * fade)
				draw_line(p - d * 3.5, p + d * 3.5, blade_col, 1.0)
				_px(p.x, p.y, 1.0, 1.0, glint_col)
				continue

			var main_col: Color
			var rim_col: Color
			if surface == "snow":
				main_col = Color(0.50, 0.72, 0.90, 0.68 * fade)
				rim_col = Color(0.92, 0.98, 1.0, 0.48 * fade)
			else:
				main_col = Color(0.38, 0.27, 0.18, 0.54 * fade)
				rim_col = Color(0.56, 0.43, 0.30, 0.36 * fade)

			match paws_id:
				"paws_rain_boots":
					# Crisp rubber rain-boot tread rectangle with two sole ribs
					_px(p.x - 2.0, p.y - 2.0, 4.0, 4.0, main_col)
					_px(p.x - 2.0, p.y - 1.0, 4.0, 1.0, rim_col)
					_px(p.x - 2.0, p.y + 1.0, 4.0, 1.0, rim_col)
				"paws_knit_mittens", "paws_fluff_warmers":
					# Cozy plump oval winter bootie impression
					_px(p.x - 2.0, p.y - 1.0, 4.0, 3.0, main_col)
					_px(p.x - 1.0, p.y - 2.0, 2.0, 5.0, main_col)
					_px(p.x - 1.0, p.y - 1.0, 2.0, 1.0, rim_col)
				"paws_birch_lapti":
					# Traditional crisscross woven birch lapti diamond tread
					_px(p.x - 2.0, p.y - 1.0, 4.0, 3.0, main_col)
					_px(p.x - 1.0, p.y - 2.0, 2.0, 1.0, main_col)
					_px(p.x - 1.0, p.y - 1.0, 1.0, 1.0, rim_col)
					_px(p.x + 1.0, p.y - 1.0, 1.0, 1.0, rim_col)
					_px(p.x, p.y, 1.0, 1.0, rim_col)
					_px(p.x - 1.0, p.y + 1.0, 1.0, 1.0, rim_col)
					_px(p.x + 1.0, p.y + 1.0, 1.0, 1.0, rim_col)
				_:
					# Adorable tiny bare Popushok paw: heel pad + 3 little toe dots
					_px(p.x - 1.0, p.y, 2.0, 2.0, main_col)
					_px(p.x - 2.0, p.y - 2.0, 1.0, 1.0, main_col)
					_px(p.x, p.y - 2.0, 1.0, 1.0, main_col)
					_px(p.x + 1.0, p.y - 1.0, 1.0, 1.0, main_col)
					_px(p.x, p.y, 1.0, 1.0, rim_col)


var visual: PopushokVisual
var dialogue_open: bool = false
var ui_locked: bool = false
var is_in_bed: bool = false
var is_animating_action: bool = false
var indoor_mode: bool = false
var is_flying: bool = false
var is_napping: bool = false
var ice_skating_mode: bool = false:
	set(val):
		if ice_skating_mode == val:
			return
		ice_skating_mode = val
		if val:
			_ice_velocity = velocity
		else:
			_ice_velocity = Vector2.ZERO
var _ice_velocity: Vector2 = Vector2.ZERO
var _skate_spin_timer: float = 0.0
var _nap_on_moss: bool = false
var _nap_timer: float = 0.0
var _nearby_interactables: Array[Node] = []
var _rested_aura: CPUParticles2D
var _nap_zzz_particles: CPUParticles2D
var _fizz_bubble_particles: CPUParticles2D
var _speed_spark_particles: CPUParticles2D
var _pawprint_trail: PawPrintTrail
var _last_print_pos: Vector2 = Vector2.INF
var _print_step_accum: float = 0.0
var _audio_step_accum: float = 0.0
var _print_left_foot: bool = true
var _biology_bubble_cd: float = 6.0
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
	SparkleFx.style(_rested_aura, "star")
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
	SparkleFx.style(_nap_zzz_particles, "orb")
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
	SparkleFx.style(_fizz_bubble_particles, "orb")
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
	SparkleFx.style(_speed_spark_particles, "ember")
	_speed_spark_particles.emitting = FluffSystem.sandbox_buff_id == "speed_cookie"
	add_child(_speed_spark_particles)

	_pawprint_trail = PawPrintTrail.new()
	add_child(_pawprint_trail)
	_last_print_pos = global_position


func _exit_tree() -> void:
	if EventBus.fluffiness_changed.is_connected(_on_fluffiness_changed):
		EventBus.fluffiness_changed.disconnect(_on_fluffiness_changed)
	if EventBus.crown_changed.is_connected(_on_crown_changed):
		EventBus.crown_changed.disconnect(_on_crown_changed)
	if EventBus.dialogue_requested.is_connected(_on_dialogue_requested):
		EventBus.dialogue_requested.disconnect(_on_dialogue_requested)
	if EventBus.dialogue_closed.is_connected(_on_dialogue_closed):
		EventBus.dialogue_closed.disconnect(_on_dialogue_closed)
	if EventBus.ui_modal_changed.is_connected(_on_ui_modal_changed):
		EventBus.ui_modal_changed.disconnect(_on_ui_modal_changed)
	if EventBus.well_rested_changed.is_connected(_on_well_rested_changed):
		EventBus.well_rested_changed.disconnect(_on_well_rested_changed)
	if EventBus.flight_unlocked.is_connected(_on_flight_unlocked):
		EventBus.flight_unlocked.disconnect(_on_flight_unlocked)
	if EventBus.item_eaten.is_connected(_on_item_eaten):
		EventBus.item_eaten.disconnect(_on_item_eaten)
	if EventBus.trepuh_collapse_triggered.is_connected(_on_trepuh_collapse):
		EventBus.trepuh_collapse_triggered.disconnect(_on_trepuh_collapse)
	if EventBus.wardrobe_changed.is_connected(_on_wardrobe_changed):
		EventBus.wardrobe_changed.disconnect(_on_wardrobe_changed)
	if EventBus.sandbox_buff_changed.is_connected(_on_sandbox_buff_changed):
		EventBus.sandbox_buff_changed.disconnect(_on_sandbox_buff_changed)


func _on_sandbox_buff_changed(buff_id: String, _rem: float) -> void:
	if _fizz_bubble_particles != null:
		_fizz_bubble_particles.emitting = (buff_id == "fizz_bubbles")
	if _speed_spark_particles != null:
		_speed_spark_particles.emitting = (buff_id == "speed_cookie")
	_update_player_appearance(FluffSystem.is_trepuh_state(), FluffSystem.is_gold_crown())
	if buff_id == "prickly_hair" and visual != null:
		visual.trigger_puff("✦ Пых!")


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

	_skate_spin_timer = maxf(0.0, _skate_spin_timer - delta)
	_biology_bubble_cd = maxf(0.0, _biology_bubble_cd - delta)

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
	if FluffSystem.bellyache_timer > 0.0 and not is_flying:
		spd *= 0.82
	if FluffSystem.sandbox_buff_id == "speed_cookie":
		spd *= 1.35
	spd *= FluffSystem.get_flock_speed_multiplier()

	var prev_pos := global_position
	if ice_skating_mode and not is_flying:
		var target_vel := input_vec * (spd * 1.22)
		_ice_velocity = _ice_velocity.lerp(target_vel, clampf(3.2 * delta, 0.0, 1.0))
		if input_vec.length_squared() < 0.01 and _ice_velocity.length() < 2.0:
			_ice_velocity = Vector2.ZERO
		velocity = _ice_velocity
		visual.is_moving = _ice_velocity.length() > 6.0
		if absf(input_vec.x) > 0.05:
			visual.set_facing(input_vec.x)
		elif absf(_ice_velocity.x) > 8.0 and _skate_spin_timer <= 0.0:
			visual.set_facing(_ice_velocity.x)
		move_and_slide()
		if get_slide_collision_count() > 0:
			_ice_velocity = velocity
	else:
		_ice_velocity = Vector2.ZERO
		velocity = input_vec * spd
		visual.is_moving = input_vec.length() > 0.05
		visual.set_facing(input_vec.x)
		move_and_slide()

	_update_seasonal_pawprints(prev_pos)
	var step_dist := (global_position - prev_pos).length()
	if not is_flying and step_dist > 0.35 and step_dist < 40.0:
		_audio_step_accum += step_dist
		if _audio_step_accum >= 30.0:
			_audio_step_accum = fmod(_audio_step_accum, 30.0)
			AudioSystem.play_paw_step(_get_audio_step_surface())
	elif is_flying or step_dist < 0.05:
		_audio_step_accum = minf(_audio_step_accum, 12.0)
	_update_biology_feedback()
	_refresh_prompt()


func _get_pawprint_surface() -> String:
	if indoor_mode or is_flying:
		return ""
	if ice_skating_mode:
		return "ice"
	if TimeSystem.season_id == "winter":
		return "snow"
	var root := get_tree().root
	if root != null and root.get_node_or_null("Main/SnowPeaksScene") != null:
		return "snow"
	if TimeSystem.season_id == "autumn" or TimeSystem.weather_id == "mushroom_rain":
		return "mud"
	return ""


func _get_audio_step_surface() -> String:
	if indoor_mode:
		return "wood"
	var zone_id: String = AudioSystem.get_current_zone()
	if zone_id in ["crystal_shore", "sea_grotto", "dragon_castle", "underground_dungeon", "endless_burrows", "museum"]:
		return "stone"
	if zone_id in ["magic_marshes", "hot_springs"]:
		return "water"
	if zone_id == "snow_peaks" or ice_skating_mode or TimeSystem.season_id == "winter":
		return "snow"
	if TimeSystem.weather_id == "mushroom_rain":
		return "water"
	return "grass"


func _update_seasonal_pawprints(prev_pos: Vector2) -> void:
	if _pawprint_trail == null:
		return
	var step_vec := global_position - prev_pos
	var dist := step_vec.length()
	if dist > 80.0:
		_pawprint_trail.clear_prints()
		_print_step_accum = 0.0
		_last_print_pos = global_position
		return
	var surface := _get_pawprint_surface()
	if surface.is_empty():
		_print_step_accum = 0.0
		return
	_print_step_accum += dist
	var stride := 9.0 if surface == "ice" else PAWPRINT_STEP_PX
	if _print_step_accum >= stride:
		_print_step_accum = fmod(_print_step_accum, stride)
		_print_left_foot = not _print_left_foot
		var paws_id := FluffSystem.get_equipped_wardrobe("paws")
		_pawprint_trail.add_print(global_position + Vector2(0.0, 1.0), paws_id, surface, step_vec, _print_left_foot)
		_last_print_pos = global_position


func _update_biology_feedback() -> void:
	if _biology_bubble_cd > 0.0 or visual == null or visual.is_speech_visible():
		return
	if FluffSystem.bellyache_timer > 0.0:
		_biology_bubble_cd = randf_range(14.0, 20.0)
		visual.show_speech("Ур-р... зря я съел три ягодки подряд...", 2.4)
		AudioSystem.play_tummy_rumble()
	elif FluffSystem.fluff_stress_timer > 0.0:
		_biology_bubble_cd = randf_range(16.0, 22.0)
		visual.show_speech("Фух... хочется чая или мягкого мха!", 2.3)


func trigger_skate_spin() -> void:
	if dialogue_open or ui_locked or is_in_bed or is_animating_action or is_napping or is_flying or visual == null:
		return
	if _skate_spin_timer > 0.12:
		return
	_skate_spin_timer = 0.55
	var boost_dir := _ice_velocity.normalized() if _ice_velocity.length() > 8.0 else Vector2(-1.0 if visual._body != null and visual._body.flip_h else 1.0, 0.0)
	_ice_velocity += boost_dir * 26.0
	visual.play_action("skate_spin", 0.55)
	visual.trigger_puff("✦ Пируэт!")
	AudioSystem.play_chirp("snezhik")
	EventBus.popushok_puffed.emit(global_position, "player_baby")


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
		if ice_skating_mode and not is_flying:
			trigger_skate_spin()
		else:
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
		if not FluffSystem.is_feature_unlocked("nest_build"):
			AudioSystem.play_ui_click()
			EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint("nest_build"))
			return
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
	if not is_flying and FluffSystem.trepuh_leading_to_bath and not FluffSystem.is_snezhinka_rescued():
		EventBus.toast_message.emit("Я веду Снежинку на лапках, чтобы она не задирала голову вверх и не заблудилась!")
		if visual != null:
			visual.show_speech("Веду на лапках, чтобы не заблудилась!", 2.4)
		AudioSystem.play_ui_click()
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


func land_for_foot_escort(fallback_ground_pos: Vector2) -> void:
	if is_flying:
		if not _can_land_safely():
			global_position = fallback_ground_pos
		set_flying(false, true)
	if visual != null:
		visual.show_speech("Тогда я буду вести тебя на лапках, чтобы ты не задирала голову вверх и не заблудилась!", 3.4)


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
		if enabled:
			AudioSystem.play_wing_flap()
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


func _on_item_eaten(item_id: String) -> void:
	if not is_visible_in_tree():
		return
	if visual == null or is_in_bed or is_animating_action:
		return
	if FluffSystem.bellyache_timer >= FluffSystem.BELLYACHE_MAX_SEC - 1.5:
		visual.play_action("tummy_ache", 1.15)
		visual.show_speech("Ур-р... зря я съел три ягодки подряд...", 2.4)
		_biology_bubble_cd = 15.0
	elif FluffSystem.is_soothing_infusion_item(item_id):
		visual.play_action("drink_tea", 1.05)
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
	AudioSystem.play_groom_pet()
	AudioSystem.play_petting_purr()


func do_nap() -> void:
	if is_napping:
		wake_from_nap()
		return
	start_outdoor_nap(Vector2.INF, false)


func start_outdoor_nap(spot_pos: Vector2 = Vector2.INF, on_soft_moss: bool = false) -> void:
	if dialogue_open or ui_locked or is_in_bed or is_animating_action or is_napping or visual == null:
		return
	if FluffSystem.is_too_hungry_to_sleep():
		visual.play_action("tummy_ache", 1.1)
		visual.show_speech("Урр-пи! Животик голодный...", 2.4)
		AudioSystem.play_chirp("trepuh_state")
		EventBus.toast_message.emit(
			"Попушочек слишком голоден, чтобы уснуть! Покорми его ягодкой или вкусняшкой (сытость %d%% / %d%%)." % [
				int(round(FluffSystem.hunger)),
				int(FluffSystem.SLEEP_MIN_HUNGER),
			]
		)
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
	AudioSystem.play_sleepy_snuffle()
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
	AudioSystem.play_soft_wakeup()
	AudioSystem.play_call_reply()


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
	if not is_visible_in_tree():
		return
	_update_player_appearance(is_trepuh, FluffSystem.is_gold_crown())
	if is_trepuh and is_flying and _can_land_safely():
		set_flying(false, false)
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_NO_FLY_TREPUH"))


func _on_crown_changed(_pct: int, is_gold: bool) -> void:
	_update_player_appearance(FluffSystem.is_trepuh_state(), is_gold)


func _update_player_appearance(is_trepuh: bool, is_gold: bool) -> void:
	if visual == null:
		return
	if is_trepuh or FluffSystem.sandbox_buff_id == "prickly_hair":
		visual.apply_species("trepuh_state", "trepuh_burrs")
	else:
		var crown := "crown_gold" if is_gold else "crown_grey"
		visual.apply_species("player_baby", crown)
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
