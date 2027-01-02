class_name ParallaxTravelScene
extends Node2D

## Interactive side-scrolling multi-layer parallax flight between Popuhovo locations.
## Tweak each layer's scroll speed directly in LAYER_CONFIGS below.

signal travel_finished(destination_id: String)

const PARALLAX_DIR := "res://assets/original/parallax/"
const PARALLAX_BRAMBLE_DIR := "res://assets/original/parallax_bramble/"
const PARALLAX_MARSH_DIR := "res://assets/original/parallax_marsh/"
const PARALLAX_SNOW_DIR := "res://assets/original/parallax_snow/"
const PARALLAX_CASTLE_DIR := "res://assets/original/parallax_castle/"
const BASE_VIEW := Vector2(384.0, 216.0)
const FLIGHT_DISTANCE := 1500.0

const SEASON_ICONS: Dictionary = {
	"spring": preload("res://assets/original/ui/icon_season_spring.png"),
	"summer": preload("res://assets/original/ui/icon_season_summer.png"),
	"autumn": preload("res://assets/original/ui/icon_season_autumn.png"),
	"winter": preload("res://assets/original/ui/icon_season_winter.png"),
}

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
var _flock_layer: FlightFlockLayer
var _season_particles: CPUParticles2D
var _aurora_glints: CPUParticles2D
var _collectibles: Array[Dictionary] = []
var _ui_layer: CanvasLayer
var _ribbon_panel: PanelContainer
var _ribbon_season_ico: TextureRect
var _progress_bar: ProgressBar
var _zoom_lbl: Label
var _hint_lbl: Label


func _ready() -> void:
	_cam = Camera2D.new()
	_cam.enabled = true
	_cam.position = Vector2(BASE_VIEW.x * 0.5, BASE_VIEW.y * 0.5)
	var init_z: float = _get_base_zoom()
	_cam.zoom = Vector2(init_z, init_z)
	add_child(_cam)
	_cam.make_current()

	_setup_route()

	_visual = PopushokVisual.new()
	_visual.is_player_visual = true
	_visual.use_detailed_art = true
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
	_visual.set_photo_yaw(1.5708 if direction > 0 else -1.5708)
	_visual.is_moving = true

	_spawn_sky_collectibles()
	_build_ambient_particles()
	_build_sky_flock()
	_build_flight_hud()
	_sync_lighting_override()

	EventBus.zoom_delta_requested.connect(_on_zoom_delta)
	if not EventBus.season_changed.is_connected(_on_season_changed):
		EventBus.season_changed.connect(_on_season_changed)
	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.connect(_on_viewport_size_changed)
	_apply_user_zoom(_user_zoom)
	_update_visuals_and_layers(0.0)


func _setup_route() -> void:
	var p_dir := PARALLAX_DIR
	if theme_id == "bramble_thicket":
		p_dir = PARALLAX_BRAMBLE_DIR
	elif theme_id == "magic_marshes":
		p_dir = PARALLAX_MARSH_DIR
	elif theme_id == "snow_peaks":
		p_dir = PARALLAX_SNOW_DIR
	elif theme_id == "dragon_castle":
		p_dir = PARALLAX_CASTLE_DIR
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


func _build_ambient_particles() -> void:
	if _cam == null:
		return
	var pollen := CPUParticles2D.new()
	pollen.name = "AmbientFlightPollen"
	pollen.z_index = 18
	pollen.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	pollen.emission_rect_extents = Vector2(BASE_VIEW.x * 0.56, BASE_VIEW.y * 0.48)
	pollen.amount = 22
	pollen.lifetime = 3.8
	pollen.gravity = Vector2(-float(direction) * 8.0, 2.5)
	pollen.initial_velocity_min = 4.0
	pollen.initial_velocity_max = 10.0
	pollen.spread = 35.0
	pollen.scale_amount_min = 1.2
	pollen.scale_amount_max = 1.8
	var pollen_kind := "sparkle"
	var pollen_scale := 0.72
	if theme_id == "bramble_thicket":
		pollen.color = Color(1.0, 0.86, 0.46, 0.90)
		pollen_kind = "glint"
		pollen_scale = 0.78
	elif theme_id == "magic_marshes":
		pollen.color = Color(0.56, 1.0, 0.84, 0.90)
		pollen_kind = "orb"
		pollen_scale = 0.76
	elif theme_id == "snow_peaks":
		pollen.amount = 34
		pollen.lifetime = 4.4
		pollen.color = Color(0.92, 0.97, 1.0, 0.92)
		pollen.gravity = Vector2(-float(direction) * 9.0, 13.0)
		pollen.initial_velocity_min = 6.0
		pollen.initial_velocity_max = 14.0
		pollen_kind = "snowflake"
		pollen_scale = 0.82
	elif theme_id == "dragon_castle":
		pollen.amount = 24
		pollen.color = Color(1.0, 0.84, 0.42, 0.92)
		pollen.gravity = Vector2(-float(direction) * 7.0, -4.0)
		pollen_kind = "star"
		pollen_scale = 0.70
	else:
		pollen.color = Color(0.72, 0.96, 1.0, 0.88) if TimeSystem.is_night() else Color(1.0, 0.95, 0.72, 0.86)
		pollen_kind = "sparkle"
		pollen_scale = 0.70
	SparkleFx.style(pollen, pollen_kind, pollen_scale)
	pollen.emitting = true
	_cam.add_child(pollen)

	# Extra luminous northern-lights / fairy starlight twinkles for crystalline sparkle depth
	_aurora_glints = CPUParticles2D.new()
	_aurora_glints.name = "FlightStarlightGlints"
	_aurora_glints.z_index = 19
	_aurora_glints.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_aurora_glints.emission_rect_extents = Vector2(BASE_VIEW.x * 0.56, BASE_VIEW.y * 0.44)
	_aurora_glints.amount = 20 if theme_id == "snow_peaks" else 12
	_aurora_glints.lifetime = 2.6
	_aurora_glints.gravity = Vector2(-float(direction) * 5.0, -2.0)
	_aurora_glints.initial_velocity_min = 2.0
	_aurora_glints.initial_velocity_max = 6.0
	_aurora_glints.spread = 25.0
	_aurora_glints.scale_amount_min = 1.2
	_aurora_glints.scale_amount_max = 2.0
	if theme_id == "snow_peaks":
		_aurora_glints.color = Color(0.62, 0.98, 0.94, 0.92)
	elif theme_id == "magic_marshes":
		_aurora_glints.color = Color(0.66, 1.0, 0.86, 0.88)
	elif theme_id == "dragon_castle":
		_aurora_glints.color = Color(1.0, 0.88, 0.52, 0.90)
	else:
		_aurora_glints.color = Color(1.0, 0.95, 0.72, 0.86)
	SparkleFx.style(_aurora_glints, "star", 0.68)
	_aurora_glints.emitting = true
	_cam.add_child(_aurora_glints)

	_season_particles = CPUParticles2D.new()
	_season_particles.name = "SeasonalFlightMotes"
	_season_particles.z_index = 19
	_season_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_season_particles.emission_rect_extents = Vector2(BASE_VIEW.x * 0.56, BASE_VIEW.y * 0.46)
	_season_particles.lifetime = 3.6
	_season_particles.initial_velocity_min = 5.0
	_season_particles.initial_velocity_max = 13.0
	_season_particles.spread = 30.0
	_season_particles.emitting = true
	_cam.add_child(_season_particles)
	_sync_season_particles()


func _sync_season_particles() -> void:
	if _season_particles == null:
		return
	var sid: String = TimeSystem.season_id
	var dir_f := float(direction)
	_season_particles.material = null
	_season_particles.angular_velocity_min = 0.0
	_season_particles.angular_velocity_max = 0.0
	match sid:
		"spring":
			_season_particles.amount = 16
			_season_particles.color = Color(1.0, 0.82, 0.92, 0.88)
			_season_particles.gravity = Vector2(-dir_f * 10.0, 6.0)
			_season_particles.scale_amount_min = 1.2
			_season_particles.scale_amount_max = 1.8
			SparkleFx.style(_season_particles, "petal", 0.78)
		"autumn":
			_season_particles.amount = 18
			_season_particles.color = Color(0.98, 0.64, 0.24, 0.90)
			_season_particles.gravity = Vector2(-dir_f * 12.0, 9.0)
			_season_particles.scale_amount_min = 1.3
			_season_particles.scale_amount_max = 2.0
			SparkleFx.style(_season_particles, "petal", 0.85)
		"winter":
			_season_particles.amount = 22
			_season_particles.color = Color(0.92, 0.98, 1.0, 0.92)
			_season_particles.gravity = Vector2(-dir_f * 6.0, 12.0)
			_season_particles.scale_amount_min = 1.2
			_season_particles.scale_amount_max = 1.8
			SparkleFx.style(_season_particles, "snowflake", 0.78)
		_:
			# Summer shimmering golden stardust motes
			_season_particles.amount = 14
			_season_particles.color = Color(1.0, 0.94, 0.64, 0.86)
			_season_particles.gravity = Vector2(-dir_f * 6.0, -3.0)
			_season_particles.scale_amount_min = 1.1
			_season_particles.scale_amount_max = 1.6
			SparkleFx.style(_season_particles, "glint", 0.72)


func _build_sky_flock() -> void:
	if _cam == null:
		return
	_flock_layer = FlightFlockLayer.new()
	_flock_layer.name = "FlightFlockLayer"
	_flock_layer.z_index = -36
	_flock_layer.setup(theme_id, direction, TimeSystem.season_id)
	_cam.add_child(_flock_layer)


func _exit_tree() -> void:
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.disconnect(_on_viewport_size_changed)
	if EventBus.zoom_delta_requested.is_connected(_on_zoom_delta):
		EventBus.zoom_delta_requested.disconnect(_on_zoom_delta)
	if EventBus.season_changed.is_connected(_on_season_changed):
		EventBus.season_changed.disconnect(_on_season_changed)
	EventBus.interact_prompt_changed.emit("")


func _on_season_changed(_season_id: String) -> void:
	_sync_lighting_override()
	_sync_season_particles()
	if _flock_layer != null:
		_flock_layer.set_season(TimeSystem.season_id)
	if _ribbon_season_ico != null:
		var ico_var: Variant = SEASON_ICONS.get(TimeSystem.season_id, SEASON_ICONS["summer"])
		_ribbon_season_ico.texture = ico_var as Texture2D


func _get_season_atmosphere_tint(season_id: String, is_night: bool) -> Color:
	if is_night:
		match season_id:
			"spring":
				return Color(0.58, 0.59, 0.86, 1.0)
			"autumn":
				return Color(0.61, 0.56, 0.77, 1.0)
			"winter":
				return Color(0.50, 0.62, 0.91, 1.0)
			_:
				return Color(0.55, 0.60, 0.84, 1.0)
	match season_id:
		"spring":
			return Color(1.03, 0.96, 0.99, 1.0)
		"autumn":
			return Color(1.05, 0.94, 0.82, 1.0)
		"winter":
			return Color(0.91, 0.97, 1.06, 1.0)
		_:
			return Color(1.01, 1.00, 0.96, 1.0)


func _sync_lighting_override() -> void:
	var overlay := get_tree().root.get_node_or_null("Main/LightingLayer/LightingOverlay") as ColorRect
	if overlay != null and overlay.material is ShaderMaterial:
		var mat := overlay.material as ShaderMaterial
		mat.set_shader_parameter("u_night_mix", 0.0)
		mat.set_shader_parameter("u_dusk_mix", 0.0)
		mat.set_shader_parameter("u_light_count", 0)
		mat.set_shader_parameter("u_wipe_progress", 0.0)

	var is_night := TimeSystem.is_night()
	var base_tint := Color(0.55, 0.60, 0.84, 1.0) if is_night else Color.WHITE
	var season_tint := _get_season_atmosphere_tint(TimeSystem.season_id, is_night)
	# Preserve each route's unique mood (gentler blend on icy snow_peaks & royal dragon_castle)
	var route_strength := 0.55 if (theme_id == "snow_peaks" or theme_id == "dragon_castle") else 0.85
	for i in range(_layers.size()):
		var layer := _layers[i]
		# Stronger seasonal atmosphere on sky/clouds/peaks, lighter on foreground trunks
		var depth_weight := lerpf(1.0, 0.48, float(i) / maxf(1.0, float(_layers.size() - 1)))
		layer.modulate = base_tint.lerp(season_tint, route_strength * depth_weight)


func _get_base_zoom() -> float:
	var vp_sz: Vector2 = get_viewport_rect().size
	var vp_h: float = maxf(360.0, vp_sz.y) if vp_sz.y > 0.0 else 720.0
	return vp_h / BASE_VIEW.y


func _on_viewport_size_changed() -> void:
	_apply_user_zoom(_user_zoom)
	_update_visuals_and_layers(0.0)


func _on_zoom_delta(delta: float) -> void:
	_apply_user_zoom(_user_zoom + delta * 0.6)


func _apply_user_zoom(z: float) -> void:
	_user_zoom = clampf(z, 1.0, 1.75)
	if _cam != null:
		var total_z: float = _get_base_zoom() * _user_zoom
		_cam.zoom = Vector2(total_z, total_z)
	if _zoom_lbl != null:
		_zoom_lbl.text = "Приближение: %.2fx" % _user_zoom if _user_zoom > 1.02 else "Колесо / ±: приблизить"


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
		var orb := SkySparkleOrb.new()
		orb.base_color = (
			Color(1.0, 0.82, 0.36, 0.96)
			if (theme_id == "bramble_thicket" or theme_id == "dragon_castle")
			else (Color(0.56, 0.98, 0.94, 0.96) if theme_id == "snow_peaks" else (Color(0.60, 1.0, 0.84, 0.96) if theme_id == "magic_marshes" else Color(1.0, 0.92, 0.48, 0.96)))
		)
		orb.phase_seed = float(j) * 1.17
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


func _arrival_ribbon_title(dest_id: String) -> String:
	match dest_id:
		"dragon_castle":
			return "✦ Полёт к Замку Ларна и Оци ✦"
		"crystal_shore":
			return "✦ Полёт к Хрустальному берегу ✦"
		"bramble_thicket":
			return "✦ Полёт в Терновую чащу ✦"
		"magic_marshes":
			return "✦ Полёт к Волшебным болотам ✦"
		"snow_peaks":
			return "✦ Полёт к Северным вершинам ✦"
		_:
			return "✦ Возвращение в Попухово ✦"


func _build_flight_hud() -> void:
	_ui_layer = CanvasLayer.new()
	_ui_layer.layer = 12
	add_child(_ui_layer)

	# Storybook Route Arrival Ribbon centered cleanly at top of screen
	var ribbon_wrap := CenterContainer.new()
	ribbon_wrap.set_anchors_preset(Control.PRESET_CENTER_TOP)
	ribbon_wrap.grow_horizontal = Control.GROW_DIRECTION_BOTH
	ribbon_wrap.offset_left = -225
	ribbon_wrap.offset_right = 175
	ribbon_wrap.offset_top = 14
	ribbon_wrap.offset_bottom = 66
	ribbon_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_layer.add_child(ribbon_wrap)

	_ribbon_panel = PanelContainer.new()
	_ribbon_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_ribbon_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ribbon_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(18, 8))
	ribbon_wrap.add_child(_ribbon_panel)

	var ribbon_hbox := HBoxContainer.new()
	ribbon_hbox.add_theme_constant_override("separation", 8)
	ribbon_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	ribbon_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ribbon_panel.add_child(ribbon_hbox)

	_ribbon_season_ico = TextureRect.new()
	var ico_var: Variant = SEASON_ICONS.get(TimeSystem.season_id, SEASON_ICONS["summer"])
	_ribbon_season_ico.texture = ico_var as Texture2D
	_ribbon_season_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_ribbon_season_ico.custom_minimum_size = Vector2(18, 18)
	_ribbon_season_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_ribbon_season_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_ribbon_season_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_ribbon_season_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ribbon_hbox.add_child(_ribbon_season_ico)

	var ribbon_lbl := PopuhovoTheme.make_label(
		_arrival_ribbon_title(destination_id), 15, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, true
	)
	ribbon_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	ribbon_lbl.add_theme_color_override("font_outline_color", Color(0.14, 0.06, 0.02, 0.94))
	ribbon_lbl.add_theme_constant_override("outline_size", 2)
	ribbon_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ribbon_hbox.add_child(ribbon_lbl)

	# Smooth fade-in on arrival ribbon
	_ribbon_panel.modulate = Color(1.0, 1.0, 1.0, 0.0)
	ribbon_wrap.offset_top = 4.0
	var ribbon_tw := create_tween()
	ribbon_tw.set_parallel(true)
	ribbon_tw.tween_property(_ribbon_panel, "modulate:a", 1.0, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	ribbon_tw.tween_property(ribbon_wrap, "offset_top", 12.0, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	var dest_title := _zone_title(destination_id)
	var src_title := _zone_title(source_id)

	var wrap := CenterContainer.new()
	wrap.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	wrap.grow_horizontal = Control.GROW_DIRECTION_BOTH
	wrap.grow_vertical = Control.GROW_DIRECTION_BEGIN
	wrap.offset_left = -360
	wrap.offset_right = 360
	wrap.offset_top = -134
	wrap.offset_bottom = -20
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_layer.add_child(wrap)

	var panel := PanelContainer.new()
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panel.custom_minimum_size = Vector2(680, 0)
	panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(20, 12))
	wrap.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 10)
	vbox.add_child(top_row)

	var route_lbl := PopuhovoTheme.make_label(
		"%s  →  %s" % [src_title, dest_title],
		15, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, false, true
	)
	route_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	route_lbl.clip_text = true
	route_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	top_row.add_child(route_lbl)

	_zoom_lbl = PopuhovoTheme.make_label("Колесо / ±: приблизить", 12, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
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
	var base_z: float = _get_base_zoom()
	var vp_sz: Vector2 = get_viewport_rect().size
	var dyn_w: float = maxf(BASE_VIEW.x, vp_sz.x / maxf(0.1, base_z)) if vp_sz.x > 0.0 else BASE_VIEW.x
	var dyn_view := Vector2(dyn_w, BASE_VIEW.y)
	for layer in _layers:
		layer.update_for_camera(_cam.position, dyn_view, _user_zoom)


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
			_spawn_collect_burst(node.position, str(c["kind"]) == "berry")
			if str(c["kind"]) == "berry":
				FluffSystem.add_item(str(c["item_id"]), 1)
				AudioSystem.play_berry_pick()
			else:
				FluffSystem.change_fluffiness(3)
				if not _first_trip_rewarded:
					_first_trip_rewarded = true
					FluffSystem.award_crown_milestone("flight_firefly_" + theme_id, 1)
				AudioSystem.play_ui_click()


func _spawn_collect_burst(world_pos: Vector2, is_berry: bool) -> void:
	var burst := CPUParticles2D.new()
	burst.position = world_pos
	burst.z_index = 20
	burst.one_shot = true
	burst.explosiveness = 0.88
	burst.amount = 10
	burst.lifetime = 0.55
	burst.spread = 180.0
	burst.gravity = Vector2(0.0, 14.0)
	burst.initial_velocity_min = 14.0
	burst.initial_velocity_max = 38.0
	burst.scale_amount_min = 1.3
	burst.scale_amount_max = 2.2
	burst.color = Color(1.0, 0.90, 0.48, 1.0) if is_berry else (
		Color(0.62, 0.98, 0.96, 1.0) if theme_id == "snow_peaks" else Color(1.0, 0.94, 0.54, 1.0)
	)
	SparkleFx.style(burst, "star", 0.90)
	add_child(burst)
	burst.emitting = true
	var t := get_tree().create_timer(0.75)
	t.timeout.connect(func() -> void:
		if is_instance_valid(burst):
			burst.queue_free()
	)


func _finish_travel() -> void:
	if _finished:
		return
	_finished = true
	AudioSystem.play_celebrate_chord()
	travel_finished.emit(destination_id)


class SkySparkleOrb:
	extends Node2D

	## Luminous animated 16-bit collectible star-firefly with soft pulsing halo and orbiting micro-glints.
	var base_color: Color = Color(0.56, 0.98, 0.94, 0.96)
	var phase_seed: float = 0.0
	var _t: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		material = SparkleFx.get_additive_material()

	func _process(delta: float) -> void:
		if not visible:
			return
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var pulse: float = 0.72 + 0.28 * sin(_t * 4.4 + phase_seed)
		var star_sz: float = lerpf(8.5, 11.5, pulse)
		SparkleFx.draw_star_glint(self, Vector2.ZERO, star_sz, Color(base_color.r, base_color.g, base_color.b, 0.92 * pulse), true)
		# Two delicate orbiting micro-sparkles
		for k in range(2):
			var ang: float = _t * (2.6 + float(k) * 0.9) + phase_seed + float(k) * PI
			var rad: float = 6.2 + float(k) * 1.4
			var op := Vector2(cos(ang) * rad, sin(ang) * rad * 0.65)
			var oa: float = (0.45 + 0.50 * (0.5 + 0.5 * sin(_t * 6.0 + phase_seed + float(k) * 2.1)))
			var msz: float = 4.5
			draw_texture_rect(
				SparkleFx.TEX_GLINT,
				Rect2(op - Vector2(msz * 0.5, msz * 0.5), Vector2(msz, msz)),
				false,
				Color(1.0, 1.0, 1.0, 0.78 * oa)
			)


class FlightFlockLayer:
	extends Node2D

	var _theme_id: String = "crystal_shore"
	var _season_id: String = "summer"
	var _direction: int = 1
	var _time: float = 0.0
	var _birds: Array[Dictionary] = []
	var _motes: Array[Dictionary] = []

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func setup(theme: String, dir: int, season: String) -> void:
		_theme_id = theme
		_direction = dir if dir != 0 else 1
		_season_id = season
		_birds.clear()
		# 3 tiny distant winged puffballs / snow-swallows gliding in a soft V-formation
		var offsets: Array[Vector2] = [
			Vector2(-72.0, -56.0),
			Vector2(-88.0, -47.0),
			Vector2(-96.0, -63.0),
		]
		for i in range(offsets.size()):
			_birds.append({
				"base": offsets[i],
				"x": offsets[i].x,
				"speed": 26.0 + float(i) * 2.5,
				"phase": float(i) * 1.15,
				"flap_rate": 6.4 + float(i) * 0.55,
				"is_leader": (i == 0),
			})

		var rng := RandomNumberGenerator.new()
		rng.seed = 0x464C4F43  # "FLOC"
		_motes.clear()
		for i in range(14):
			_motes.append({
				"pos": Vector2(rng.randf_range(-200.0, 200.0), rng.randf_range(-96.0, 26.0)),
				"speed": rng.randf_range(12.0, 24.0),
				"phase": rng.randf_range(0.0, TAU),
				"twinkle": rng.randf_range(2.2, 4.4),
			})

	func set_season(season: String) -> void:
		_season_id = season
		queue_redraw()

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_time += delta
		var half_w := 215.0
		for b: Dictionary in _birds:
			var x: float = float(b["x"]) + float(b["speed"]) * delta * float(_direction)
			if x > half_w:
				x = -half_w
			elif x < -half_w:
				x = half_w
			b["x"] = x

		for m: Dictionary in _motes:
			var pos: Vector2 = m["pos"] as Vector2
			pos.x -= float(m["speed"]) * delta * float(_direction)
			if pos.x < -half_w:
				pos.x = half_w
			elif pos.x > half_w:
				pos.x = -half_w
			m["pos"] = pos
		queue_redraw()

	func _draw() -> void:
		# Subtle shimmering mid-sky stardust / seasonal glints
		var mote_col := Color(1.0, 0.95, 0.72, 1.0)
		match _season_id:
			"spring":
				mote_col = Color(1.0, 0.84, 0.92, 1.0)
			"autumn":
				mote_col = Color(1.0, 0.82, 0.46, 1.0)
			"winter":
				mote_col = Color(0.84, 0.96, 1.0, 1.0)
		for m: Dictionary in _motes:
			var pos: Vector2 = m["pos"] as Vector2
			var tw := 0.25 + 0.75 * (0.5 + 0.5 * sin(_time * float(m["twinkle"]) + float(m["phase"])))
			var mx: float = floorf(pos.x)
			var my: float = floorf(pos.y + sin(_time * 1.4 + float(m["phase"])) * 2.5)
			var c := Color(mote_col.r, mote_col.g, mote_col.b, 0.78 * tw)
			if tw > 0.68:
				SparkleFx.draw_star_glint(self, Vector2(mx, my), lerpf(4.5, 7.5, tw), c, false)
			else:
				var gsz: float = 4.2
				draw_texture_rect(
					SparkleFx.TEX_GLINT,
					Rect2(Vector2(mx - gsz * 0.5, my - gsz * 0.5), Vector2(gsz, gsz)),
					false,
					c
				)

		# Greeting silhouette flock (snow-swallows / golden castle swallows / winged puffballs)
		var body_col := Color(0.24, 0.20, 0.32, 0.76)
		var wing_hi := Color(0.98, 0.95, 0.86, 0.72)
		if _theme_id == "snow_peaks" or _season_id == "winter":
			body_col = Color(0.76, 0.90, 0.99, 0.84)
			wing_hi = Color(1.0, 1.0, 1.0, 0.90)
		elif _theme_id == "dragon_castle":
			body_col = Color(0.32, 0.18, 0.24, 0.82)
			wing_hi = Color(1.0, 0.86, 0.48, 0.80)
		elif _theme_id == "magic_marshes":
			body_col = Color(0.18, 0.32, 0.34, 0.78)
			wing_hi = Color(0.66, 1.0, 0.88, 0.76)

		var face := float(_direction)
		for b: Dictionary in _birds:
			var base_v: Vector2 = b["base"] as Vector2
			var bx: float = floorf(float(b["x"]))
			var by: float = floorf(base_v.y + sin(_time * 2.2 + float(b["phase"])) * 3.5)
			var flap := sin(_time * float(b["flap_rate"]) + float(b["phase"]))
			var wy: float = -2.0 if flap > 0.25 else (1.0 if flap < -0.25 else 0.0)
			# Crisp 16-bit tiny winged silhouette
			draw_rect(Rect2(bx - 1.0, by, 3.0, 2.0), body_col)
			draw_rect(Rect2(bx + face * 2.0, by, 1.0, 1.0), body_col)
			# Upper & lower wing stroke
			draw_rect(Rect2(bx - 2.0, by + wy, 2.0, 1.0), body_col)
			draw_rect(Rect2(bx + 1.0, by + wy, 2.0, 1.0), body_col)
			draw_rect(Rect2(bx, by + wy - 1.0 if wy < 0.0 else by + wy, 1.0, 1.0), wing_hi)
			if bool(b["is_leader"]):
				# Tiny golden puff crown glint on the flock leader
				draw_rect(Rect2(bx, by - 1.0, 1.0, 1.0), Color(1.0, 0.88, 0.42, 0.88))
