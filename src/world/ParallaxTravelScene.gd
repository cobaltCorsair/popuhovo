class_name ParallaxTravelScene
extends Node2D

## Interactive side-scrolling multi-layer parallax flight between Popuhovo locations.
## Tweak each layer's scroll speed directly in LAYER_CONFIGS below.

signal travel_finished(destination_id: String)

const PARALLAX_DIR := "res://assets/original/parallax/"
const PARALLAX_BRAMBLE_DIR := "res://assets/original/parallax_bramble/"
const PARALLAX_MARSH_DIR := "res://assets/original/parallax_marsh/"
const PARALLAX_SNOW_DIR := "res://assets/original/parallax_snow/"
const BASE_VIEW := Vector2(384.0, 216.0)
const BASE_ZOOM := 720.0 / 216.0
const FLIGHT_DISTANCE := 1500.0

## Layers ordered back-to-front. Scroll 0 = glued to screen, 1 = world ground, >1 = foreground.
const LAYER_CONFIGS := [
	{"file": "layer_0_sky.png", "scroll": 0.03, "z": -60, "ahead": 2},
	{"file": "layer_1_peaks.png", "scroll": 0.08, "z": -50, "ahead": 2},
	{"file": "layer_2_clouds.png", "scroll": 0.18, "z": -45, "ahead": 2},
	{"file": "layer_3_hills.png", "scroll": 0.38, "z": -40, "ahead": 2},
	{"file": "layer_4_trees.png", "scroll": 0.60, "z": -30, "ahead": 2},
	{"file": "layer_5_ground.png", "scroll": 1.00, "z": -10, "ahead": 2},
	{"file": "layer_6_canopy.png", "scroll": 1.30, "z": 25, "ahead": 3},
	{"file": "layer_7_trunks.png", "scroll": 1.60, "z": 35, "ahead": 3},
]

var source_id: String = "village"
var destination_id: String = "crystal_shore"
var theme_id: String = "crystal_shore"
var direction: int = 1  # +1 flying east to remote zone, -1 flying west back to Popuhovo
var debug_chunks: bool = false

var _cam: Camera2D
var _user_zoom: float = 1.0
var _layers: Array[ParallaxChunkLayer] = []
var _world_x: float = 0.0
var _travelled: float = 0.0
var _player_y: float = 104.0
var _player_vy: float = 0.0
var _clock: float = 0.0
var _finished: bool = false
var _first_trip_rewarded: bool = false

var _visual: PopushokVisual
var _collectibles: Array[Dictionary] = []
var _ui_layer: CanvasLayer
var _progress_bar: ProgressBar
var _zoom_lbl: Label
var _hint_lbl: Label


func _ready() -> void:
	_cam = Camera2D.new()
	_cam.enabled = true
	_cam.position = Vector2(BASE_VIEW.x * 0.5, BASE_VIEW.y * 0.5)
	_cam.zoom = Vector2(BASE_ZOOM, BASE_ZOOM)
	add_child(_cam)
	_cam.make_current()

	var p_dir := PARALLAX_DIR
	if theme_id == "bramble_thicket":
		p_dir = PARALLAX_BRAMBLE_DIR
	elif theme_id == "magic_marshes":
		p_dir = PARALLAX_MARSH_DIR
	elif theme_id == "snow_peaks":
		p_dir = PARALLAX_SNOW_DIR
	elif theme_id == "dragon_castle":
		p_dir = PARALLAX_BRAMBLE_DIR
	for cfg in LAYER_CONFIGS:
		var layer := ParallaxChunkLayer.new()
		layer.texture = load("%s%s" % [p_dir, str(cfg["file"])])
		layer.scroll = float(cfg["scroll"])
		layer.chunk_width = 64
		layer.ahead = int(cfg.get("ahead", 2))
		layer.debug_outline = debug_chunks
		layer.z_index = int(cfg["z"])
		add_child(layer)
		_layers.append(layer)

	_visual = PopushokVisual.new()
	_visual.is_player_visual = true
	if FluffSystem.is_trepuh_state():
		_visual.species_id = "trepuh_state"
	elif FluffSystem.is_gold_crown():
		_visual.species_id = "player_gold"
	else:
		_visual.species_id = "player_baby"
	_visual.z_index = 10
	add_child(_visual)
	_visual.set_flying(true)
	_visual.set_facing(float(direction))
	_visual.is_moving = true

	_spawn_sky_collectibles()
	_build_ambient_particles()
	_build_flight_hud()
	_sync_lighting_override()

	EventBus.zoom_delta_requested.connect(_on_zoom_delta)
	_update_visuals_and_layers(0.0)


func _build_ambient_particles() -> void:
	if _cam == null:
		return
	var pollen := CPUParticles2D.new()
	pollen.name = "AmbientFlightPollen"
	pollen.z_index = 18
	pollen.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	pollen.emission_rect_extents = Vector2(BASE_VIEW.x * 0.55, BASE_VIEW.y * 0.48)
	pollen.amount = 24
	pollen.lifetime = 3.6
	pollen.gravity = Vector2(-float(direction) * 8.0, 2.5)
	pollen.initial_velocity_min = 4.0
	pollen.initial_velocity_max = 10.0
	pollen.spread = 35.0
	pollen.scale_amount_min = 1.0
	pollen.scale_amount_max = 1.8
	if theme_id == "bramble_thicket":
		pollen.color = Color(1.0, 0.84, 0.42, 0.86)
	elif theme_id == "magic_marshes":
		pollen.color = Color(0.58, 1.0, 0.84, 0.88)
	elif theme_id == "snow_peaks":
		pollen.amount = 34
		pollen.color = Color(0.88, 0.97, 1.0, 0.92)
		pollen.gravity = Vector2(-float(direction) * 6.0, 14.0)
	elif theme_id == "dragon_castle":
		pollen.amount = 28
		pollen.color = Color(1.0, 0.80, 0.36, 0.92)
		pollen.gravity = Vector2(-float(direction) * 7.0, -4.0)
	else:
		pollen.color = Color(0.68, 0.96, 1.0, 0.82) if TimeSystem.is_night() else Color(1.0, 0.95, 0.72, 0.75)
	pollen.emitting = true
	_cam.add_child(pollen)


func _exit_tree() -> void:
	EventBus.interact_prompt_changed.emit("")


func _sync_lighting_override() -> void:
	var overlay := get_tree().root.get_node_or_null("Main/LightingLayer/LightingOverlay") as ColorRect
	if overlay != null and overlay.material is ShaderMaterial:
		var mat := overlay.material as ShaderMaterial
		mat.set_shader_parameter("u_night_mix", 0.0)
		mat.set_shader_parameter("u_dusk_mix", 0.0)
		mat.set_shader_parameter("u_light_count", 0)
		mat.set_shader_parameter("u_wipe_progress", 0.0)

	var is_night := TimeSystem.is_night()
	var sky_tint := Color(0.55, 0.60, 0.84, 1.0) if is_night else Color.WHITE
	for layer in _layers:
		layer.modulate = sky_tint


func _on_zoom_delta(delta: float) -> void:
	_apply_user_zoom(_user_zoom + delta * 0.6)


func _apply_user_zoom(z: float) -> void:
	_user_zoom = clampf(z, 1.0, 1.75)
	if _cam != null:
		var total_z := BASE_ZOOM * _user_zoom
		_cam.zoom = Vector2(total_z, total_z)
	if _zoom_lbl != null:
		_zoom_lbl.text = "Зум: %.2fx" % _user_zoom if _user_zoom > 1.02 else "Колесо / ±: зум"


func _spawn_sky_collectibles() -> void:
	var berry_ids := ["cloudberry", "strawberry", "blueberry", "raspberry", "lingonberry"]
	if theme_id == "bramble_thicket":
		berry_ids = ["currant", "gooseberry", "cranberry", "raspberry", "blueberry"]
	elif theme_id == "magic_marshes":
		berry_ids = ["cloudberry", "cranberry", "blueberry", "lingonberry", "currant"]
	elif theme_id == "snow_peaks":
		berry_ids = ["frost_cranberry", "cloudberry", "cranberry", "lingonberry", "blueberry"]
	elif theme_id == "dragon_castle":
		berry_ids = ["southern_peach", "otsi_berry_pie", "strawberry", "blueberry", "cloudberry"]
	var span := FLIGHT_DISTANCE - 240.0
	for i in range(5):
		var frac := (float(i) + 0.6) / 5.4
		var x_pos := _cam.position.x + float(direction) * (160.0 + span * frac)
		var y_pos := 64.0 + fmod(float(i) * 37.0, 74.0)
		var item_id: String = berry_ids[i % berry_ids.size()]
		var def := DataRegistry.get_item(item_id)
		var spr := Sprite2D.new()
		var item_tex: Texture2D = load(str(def.get("icon", "res://assets/original/icons/berry_cloudberry.png"))) as Texture2D
		spr.texture = item_tex
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var item_sc: float = 0.85
		if item_tex != null and item_tex.get_width() > 20:
			item_sc = 18.0 / float(item_tex.get_width())
		spr.scale = Vector2(item_sc, item_sc)
		spr.position = Vector2(x_pos, y_pos)
		spr.z_index = 9
		add_child(spr)
		_collectibles.append({
			"node": spr,
			"kind": "berry",
			"item_id": item_id,
			"base_pos": Vector2(x_pos, y_pos),
			"phase": float(i) * 1.1,
			"taken": false,
		})

	for j in range(8):
		var frac := (float(j) + 0.35) / 8.3
		var x_pos := _cam.position.x + float(direction) * (110.0 + span * frac)
		var y_pos := 52.0 + fmod(float(j) * 43.0 + 19.0, 88.0)
		var orb := Polygon2D.new()
		orb.polygon = PackedVector2Array([
			Vector2(0, -3.5), Vector2(3.5, 0), Vector2(0, 3.5), Vector2(-3.5, 0)
		])
		orb.color = (
			Color(1.0, 0.78, 0.34, 0.95)
			if theme_id == "bramble_thicket"
			else (Color(0.54, 0.98, 0.94, 0.95) if theme_id == "snow_peaks" else (Color(0.58, 1.0, 0.84, 0.95) if theme_id == "magic_marshes" else Color(1.0, 0.92, 0.42, 0.95)))
		)
		orb.position = Vector2(x_pos, y_pos)
		orb.z_index = 9
		add_child(orb)
		_collectibles.append({
			"node": orb,
			"kind": "firefly",
			"base_pos": Vector2(x_pos, y_pos),
			"phase": float(j) * 0.8,
			"taken": false,
		})


func _zone_title(zone_id: String) -> String:
	match zone_id:
		"crystal_shore":
			return DataRegistry.loc("ZONE_CRYSTAL_SHORE")
		"bramble_thicket":
			return DataRegistry.loc("ZONE_BRAMBLE_THICKET")
		"magic_marshes":
			return DataRegistry.loc("ZONE_MAGIC_MARSHES")
		"snow_peaks":
			return DataRegistry.loc("ZONE_SNOW_PEAKS")
		"dragon_castle":
			return DataRegistry.loc("ZONE_DRAGON_CASTLE")
		_:
			return DataRegistry.loc("ZONE_VILLAGE")


func _build_flight_hud() -> void:
	_ui_layer = CanvasLayer.new()
	_ui_layer.layer = 12
	add_child(_ui_layer)

	var dest_title := _zone_title(destination_id)
	var src_title := _zone_title(source_id)

	var wrap := CenterContainer.new()
	wrap.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	wrap.grow_horizontal = Control.GROW_DIRECTION_BOTH
	wrap.grow_vertical = Control.GROW_DIRECTION_BEGIN
	wrap.offset_left = -330
	wrap.offset_right = 330
	wrap.offset_top = -134
	wrap.offset_bottom = -20
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_layer.add_child(wrap)

	var panel := PanelContainer.new()
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panel.custom_minimum_size = Vector2(600, 0)
	panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(20, 12))
	wrap.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 10)
	vbox.add_child(top_row)

	var route_lbl := PopuhovoTheme.make_label(
		"%s  ->  %s" % [src_title, dest_title],
		15, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, false, true
	)
	route_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	route_lbl.clip_text = true
	route_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	top_row.add_child(route_lbl)

	_zoom_lbl = PopuhovoTheme.make_label("Колесо / ±: зум", 12, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	top_row.add_child(_zoom_lbl)

	_progress_bar = ProgressBar.new()
	_progress_bar.custom_minimum_size = Vector2(0, 14)
	_progress_bar.max_value = 100.0
	_progress_bar.show_percentage = false
	var bar_s := PopuhovoTheme.make_bar_styles("ui_bar_crown.png")
	_progress_bar.add_theme_stylebox_override("background", bar_s["bg"])
	_progress_bar.add_theme_stylebox_override("fill", bar_s["fill"])
	vbox.add_child(_progress_bar)

	var bot_row := HBoxContainer.new()
	bot_row.add_theme_constant_override("separation", 10)
	vbox.add_child(bot_row)

	_hint_lbl = PopuhovoTheme.make_label(
		"W / S — высота  |  A / D — скорость  |  Space — Пи!",
		13, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_LEFT
	)
	_hint_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bot_row.add_child(_hint_lbl)

	var skip_btn := PopuhovoTheme.make_button("Прилететь [E]", "", 13, Vector2(172, 40), 28)
	skip_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	skip_btn.pressed.connect(_finish_travel)
	bot_row.add_child(skip_btn)


func _unhandled_input(event: InputEvent) -> void:
	if _finished:
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		_finish_travel()
		return
	if event.is_action_pressed("puff") and _visual != null:
		get_viewport().set_input_as_handled()
		_visual.trigger_puff(DataRegistry.loc("CHIRP_PI"))
		AudioSystem.play_chirp("player_baby")
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				_apply_user_zoom(_user_zoom + 0.12)
			elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_apply_user_zoom(_user_zoom - 0.12)
	elif event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_EQUAL or ke.keycode == KEY_KP_ADD:
				_apply_user_zoom(_user_zoom + 0.15)
			elif ke.keycode == KEY_MINUS or ke.keycode == KEY_KP_SUBTRACT:
				_apply_user_zoom(_user_zoom - 0.15)


func _process(delta: float) -> void:
	if _finished:
		return
	_clock += delta

	var forward_input := 0.0
	if Input.is_action_pressed("move_right"):
		forward_input += 1.0
	if Input.is_action_pressed("move_left"):
		forward_input -= 1.0
	var boost := 1.0 + 0.35 * (forward_input * float(direction))
	var forward_speed := clampf(185.0 * boost, 120.0, 260.0)
	_travelled += forward_speed * delta
	_world_x += forward_speed * delta * float(direction)

	var vert_input := 0.0
	if Input.is_action_pressed("move_up"):
		vert_input -= 1.0
	if Input.is_action_pressed("move_down"):
		vert_input += 1.0
	_player_vy = lerpf(_player_vy, vert_input * 120.0, minf(1.0, delta * 9.0))
	_player_y = clampf(_player_y + _player_vy * delta, 40.0, 154.0)

	_update_visuals_and_layers(delta)
	_check_collectibles()

	if _progress_bar != null:
		_progress_bar.value = clampf((_travelled / FLIGHT_DISTANCE) * 100.0, 0.0, 100.0)

	if _travelled >= FLIGHT_DISTANCE:
		_finish_travel()


func _update_visuals_and_layers(_delta: float) -> void:
	# 1. Update camera FIRST
	_cam.position = Vector2(BASE_VIEW.x * 0.5 + _world_x, BASE_VIEW.y * 0.5)
	var player_pos := Vector2(_cam.position.x - float(direction) * 48.0, _player_y + sin(_clock * 4.5) * 2.5)
	if _visual != null:
		_visual.position = player_pos
	# 2. Update every ParallaxChunkLayer strictly AFTER camera movement
	for layer in _layers:
		layer.update_for_camera(_cam.position, BASE_VIEW, _user_zoom)


func _check_collectibles() -> void:
	if _visual == null:
		return
	var ppos := _visual.position
	for c in _collectibles:
		if bool(c["taken"]):
			continue
		var node := c["node"] as Node2D
		if not is_instance_valid(node):
			continue
		var bpos := c["base_pos"] as Vector2
		node.position = Vector2(bpos.x, bpos.y + sin(_clock * 3.6 + float(c["phase"])) * 4.5)
		if ppos.distance_to(node.position) <= 22.0:
			c["taken"] = true
			node.visible = false
			if str(c["kind"]) == "berry":
				FluffSystem.add_item(str(c["item_id"]), 1)
				AudioSystem.play_berry_pick()
			else:
				FluffSystem.change_fluffiness(3)
				if not _first_trip_rewarded:
					_first_trip_rewarded = true
					FluffSystem.award_crown_milestone("flight_firefly_" + theme_id, 1)
				AudioSystem.play_ui_click()


func _finish_travel() -> void:
	if _finished:
		return
	_finished = true
	AudioSystem.play_celebrate_chord()
	travel_finished.emit(destination_id)
