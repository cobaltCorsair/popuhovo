class_name SnowPeaksScene
extends Node2D

## Playable northern snow sanctuary ("Северные Снежные вершины") unlocked in Chapter V
## after completing Magic Marshes, featuring Snezhinka's homeland, 3 Snezhyki, and the Aurora Beacon.

const MAP_W := 640.0
const MAP_H := 440.0
const LAKE_X := 346.0
const LAKE_W := 68.0
const MAX_LIGHTS := 32

const GLADE_DIR := "res://assets/placeholder/glade_nest/"
const VILLAGE_DIR := "res://assets/placeholder/glade_nest/village/"
const SNOW_DIR := "res://assets/original/snow/"

var player: PlayerPopushok
var _cam: Camera2D
var _zoom_level: float = 2.6
var _ysort: Node2D
var _light_mat: ShaderMaterial
var _clock: float = 0.0
var _ui_locked: bool = false
var _beacon_rewarded: bool = false

var _static_lights_pr: Array[Vector4] = []
var _static_lights_col: Array[Vector4] = []
var _static_lights_flicker: Array[bool] = []
var _aurora_layer: AuroraRibbonLayer
var _ripples: Array[Dictionary] = []
var _shadow_entries: Array[Vector3] = []


class SnowShadowLayer extends Node2D:
	var entries: Array[Vector3] = []

	func _draw() -> void:
		var col := Color(0.14, 0.22, 0.34, 0.24)
		for e: Vector3 in entries:
			var center := Vector2(e.x, e.y)
			var rx := e.z
			var ry := rx * 0.36
			var pts := PackedVector2Array()
			for i in range(16):
				var a := TAU * float(i) / 16.0
				pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
			draw_colored_polygon(pts, col)


class AuroraRibbonLayer extends Node2D:
	var phase: float = 0.0
	var lit: bool = false

	func _draw() -> void:
		var alpha_mult: float = 0.92 if lit else 0.44
		# Soft multi-pass northern lights shimmer confined strictly to the upper cliff sky edge
		var orb_tex: Texture2D = SparkleFx.TEX_ORB
		for band: int in range(2):
			var y_base: float = 10.0 if band == 0 else 24.0
			var base_col: Color = Color(0.36, 0.96, 0.84, 0.075 * alpha_mult) if band == 0 else Color(0.58, 0.74, 1.0, 0.060 * alpha_mult)
			for pass_i: int in range(3):
				var spread: float = 8.0 + float(pass_i) * 9.0
				var c := Color(base_col.r, base_col.g, base_col.b, base_col.a * (1.0 - float(pass_i) * 0.26))
				var pts := PackedVector2Array()
				for i: int in range(22):
					var px_x: float = float(i) * 32.0
					var py: float = y_base + sin(phase * 0.9 + float(i) * 0.42 + float(band) * 1.4) * 5.0
					pts.append(Vector2(px_x, maxf(0.0, py - spread * 0.35)))
				for i: int in range(21, -1, -1):
					var px_x: float = float(i) * 32.0
					var py: float = y_base + sin(phase * 0.9 + float(i) * 0.42 + float(band) * 1.4) * 5.0
					pts.append(Vector2(px_x, py + spread))
				draw_colored_polygon(pts, c)
		# Delicate twinkling aurora star glints along the upper ridge
		for si: int in range(12):
			var sx: float = fposmod(float(si) * 54.0 + sin(phase * 0.3 + float(si)) * 8.0, 640.0)
			var sy: float = 12.0 + fposmod(float(si) * 17.3, 34.0) + cos(phase * 0.8 + float(si)) * 3.0
			var tw: float = 0.25 + 0.75 * pow(0.5 + 0.5 * sin(phase * 2.2 + float(si) * 1.7), 2.0)
			if orb_tex != null:
				var glow_r: float = 7.0 + tw * 5.0
				draw_texture_rect(orb_tex, Rect2(sx - glow_r, sy - glow_r, glow_r * 2.0, glow_r * 2.0), false, Color(0.46, 0.98, 0.88, 0.14 * tw * alpha_mult))
			SparkleFx.draw_star_glint(self, Vector2(sx, sy), 5.0 + tw * 3.0, Color(0.84, 1.0, 0.96, 0.65 * tw * alpha_mult), si % 2 == 0)


class TravelBackArch extends Node2D:
	func _ready() -> void:
		var arch_tex: Texture2D = load(VILLAGE_DIR + "landmark_frost_arch.png") as Texture2D
		var spr := Sprite2D.new()
		spr.texture = arch_tex
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -34.0)
		add_child(spr)

		if arch_tex != null:
			var tw: float = float(arch_tex.get_width())
			var th: float = float(arch_tex.get_height())
			var header_h: float = roundf(th * 0.42)
			var header := Sprite2D.new()
			header.name = "ArchHeaderOverlay"
			header.texture = arch_tex
			header.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			header.centered = false
			header.region_enabled = true
			header.region_rect = Rect2(0.0, 0.0, tw, header_h)
			header.position = Vector2(-tw * 0.5, -34.0 - th * 0.5)
			header.z_as_relative = false
			header.z_index = 8
			add_child(header)

		var pillars := StaticBody2D.new()
		pillars.name = "ArchPillarColliders"
		pillars.collision_layer = 1
		pillars.collision_mask = 0
		for px: float in [-22.0, 22.0]:
			var pcol := CollisionShape2D.new()
			var psh := RectangleShape2D.new()
			psh.size = Vector2(10.0, 12.0)
			pcol.shape = psh
			pcol.position = Vector2(px, -6.0)
			pillars.add_child(pcol)
		add_child(pillars)

		var glints := CPUParticles2D.new()
		glints.position = Vector2(0.0, -30.0)
		glints.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		glints.emission_sphere_radius = 20.0
		glints.amount = 8
		glints.lifetime = 2.0
		glints.gravity = Vector2(0.0, -4.0)
		glints.scale_amount_min = 1.0
		glints.scale_amount_max = 1.6
		glints.color = Color(0.62, 0.96, 1.0, 0.88)
		SparkleFx.style(glints, "snowflake")
		glints.emitting = true
		add_child(glints)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 28.0
		col.shape = shape
		col.position = Vector2(0.0, -6.0)
		area.add_child(col)
		add_child(area)

	func get_prompt() -> String:
		return DataRegistry.loc("PROMPT_TRAVEL_VILLAGE")

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.6, global_position)
		EventBus.travel_requested.emit("village", Vector2.ZERO)


class AuroraBeaconShrine extends StaticBody2D:
	var owner_snow: SnowPeaksScene
	var _beacon: QuestBeacon

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(40.0, 18.0)
		col.shape = sh
		col.position = Vector2(0.0, -6.0)
		add_child(col)

		var spr := Sprite2D.new()
		spr.texture = load(SNOW_DIR + "prop_aurora_beacon.png")
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -28.0)
		add_child(spr)

		var glints := CPUParticles2D.new()
		glints.position = Vector2(0.0, -34.0)
		glints.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		glints.emission_sphere_radius = 22.0
		glints.amount = 14
		glints.lifetime = 2.2
		glints.gravity = Vector2(0.0, -7.0)
		glints.initial_velocity_min = 2.0
		glints.initial_velocity_max = 6.0
		glints.scale_amount_min = 1.2
		glints.scale_amount_max = 2.0
		glints.color = Color(0.56, 1.0, 0.92, 0.94)
		SparkleFx.style(glints, "star")
		glints.emitting = true
		add_child(glints)

		_beacon = QuestBeacon.new()
		_beacon.label_text = "Маяк сияния [E]"
		_beacon.base_y = -68.0
		_beacon.hide_when_flag = "arc5_beacon_lit"
		_beacon.fill_color = Color(0.56, 1.0, 0.92, 0.96)
		_beacon.glow_color = Color(0.46, 0.96, 0.88, 0.44)
		_beacon.label_color = Color(0.84, 1.0, 0.96)
		add_child(_beacon)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 42.0
		acol.shape = ashape
		acol.position = Vector2(0.0, -6.0)
		area.add_child(acol)
		add_child(area)

	func get_prompt() -> String:
		return DataRegistry.loc("PROMPT_AURORA_BEACON")

	func interact(p: Node) -> void:
		if owner_snow != null:
			owner_snow.light_aurora_beacon(p, global_position)
		if _beacon != null:
			_beacon.sync_visibility()


class SnowChaletHearth extends Node2D:
	func _ready() -> void:
		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = 26.0
		col.shape = sh
		area.add_child(col)
		add_child(area)

	func get_prompt() -> String:
		return DataRegistry.loc("PROMPT_SNOW_CHALET_HEARTH")

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("drink_tea", 1.1, global_position)
		FluffSystem.restore_energy(24.0)
		FluffSystem.change_fluffiness(20)
		AudioSystem.play_ui_click()
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_SNOW_CHALET_HEARTH"))
		EventBus.crafting_station_requested.emit("hearth")


class SnowDweller extends StaticBody2D:
	var species_id: String = "frost_elder"
	var dialogue_id: String = "snow_elder_greet"
	var clean_dialogue_id: String = "snow_elder_beacon_lit"
	var wander_radius: float = 16.0
	var initial_facing: float = 1.0

	var visual: PopushokVisual
	var _home_pos: Vector2
	var _target_pos: Vector2
	var _pause_timer: float = 0.9
	var _is_moving: bool = false

	func _ready() -> void:
		_home_pos = position
		_target_pos = position
		collision_layer = 1
		collision_mask = 0

		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 5.5
		col.shape = shape
		col.position = Vector2(0.0, -2.0)
		add_child(col)

		visual = PopushokVisual.new()
		visual.species_id = species_id
		add_child(visual)
		visual.set_facing(initial_facing)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 15.0
		acol.shape = ashape
		area.add_child(acol)
		add_child(area)

		_pause_timer = 0.9 + fmod(_home_pos.x * 0.11 + _home_pos.y * 0.09, 2.0)
		EventBus.popushok_puffed.connect(_on_world_puff)

	func _exit_tree() -> void:
		if EventBus.popushok_puffed.is_connected(_on_world_puff):
			EventBus.popushok_puffed.disconnect(_on_world_puff)

	func _process(delta: float) -> void:
		var p_node := get_tree().get_first_node_in_group("player") as PlayerPopushok
		if p_node != null and p_node.dialogue_open:
			if visual != null:
				visual.is_moving = false
			return

		if _is_moving:
			var diff := _target_pos - position
			if diff.length() <= 2.0:
				position = _target_pos
				_is_moving = false
				_pause_timer = randf_range(2.0, 3.8)
				if visual != null:
					visual.is_moving = false
			else:
				position += diff.normalized() * minf(26.0 * delta, diff.length())
				if visual != null:
					visual.is_moving = true
					visual.set_facing(diff.x)
		else:
			_pause_timer -= delta
			if _pause_timer <= 0.0:
				var ang := randf_range(0.0, TAU)
				var rad := randf_range(6.0, wander_radius)
				_target_pos = _home_pos + Vector2(cos(ang) * rad, sin(ang) * rad * 0.65)
				_is_moving = true

	func get_prompt() -> String:
		return DataRegistry.loc("PROMPT_TALK")

	func interact(p: Node) -> void:
		_is_moving = false
		_pause_timer = 2.6
		if visual != null:
			visual.is_moving = false
			var dir_x: float = ((p as Node2D).global_position.x - global_position.x) if p is Node2D else 0.0
			visual.play_action("greet", 0.85, dir_x)
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.85, global_position)
		var dlg_id := clean_dialogue_id if FluffSystem.has_arc_flag("arc5_beacon_lit") else dialogue_id
		if species_id == "aurora_snezhik" and not FluffSystem.has_arc_flag("witness_aurora_done"):
			dlg_id = "witness_aurora_barrier"
		EventBus.dialogue_requested.emit(dlg_id, self)

	func _on_world_puff(origin: Vector2, _src_species: String) -> void:
		if global_position.distance_to(origin) <= 96.0:
			await get_tree().create_timer(randf_range(0.14, 0.28)).timeout
			if not is_instance_valid(self) or visual == null:
				return
			var cfg := DataRegistry.get_popushok(species_id)
			var keys: Array = cfg.get("chirp_keys", ["CHIRP_SNOW_CHIME"])
			var phrase := DataRegistry.loc(str(keys[randi() % keys.size()]))
			visual.trigger_puff(phrase)
			AudioSystem.play_chirp(species_id)


func _ready() -> void:
	_beacon_rewarded = FluffSystem.has_arc_flag("arc5_beacon_lit")
	_build_ground_and_waters()
	_build_bounds()

	_ysort = Node2D.new()
	_ysort.y_sort_enabled = true
	add_child(_ysort)

	_spawn_snow_entities()
	_finalize_shadows()
	_spawn_player()
	_build_particles()

	var overlay := get_tree().root.get_node_or_null("Main/LightingLayer/LightingOverlay") as ColorRect
	if overlay != null:
		_light_mat = overlay.material as ShaderMaterial

	EventBus.ui_modal_changed.connect(_on_ui_modal_changed)
	EventBus.zoom_delta_requested.connect(_on_zoom_delta_requested)
	EventBus.time_updated.connect(_on_time_updated)

	_on_time_updated(TimeSystem.hour_48, TimeSystem.get_phase(), TimeSystem.is_night())
	_update_lighting_shader()
	FluffSystem.mark_arc_flag("arc5_visited")
	EventBus.toast_message.emit(DataRegistry.loc("ZONE_SNOW_PEAKS"))


func _on_ui_modal_changed(is_blocking: bool) -> void:
	_ui_locked = is_blocking


func _on_zoom_delta_requested(delta: float) -> void:
	_apply_zoom(_zoom_level + delta)


func _exit_tree() -> void:
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.disconnect(_on_viewport_size_changed)
	if EventBus.ui_modal_changed.is_connected(_on_ui_modal_changed):
		EventBus.ui_modal_changed.disconnect(_on_ui_modal_changed)
	if EventBus.zoom_delta_requested.is_connected(_on_zoom_delta_requested):
		EventBus.zoom_delta_requested.disconnect(_on_zoom_delta_requested)
	if EventBus.time_updated.is_connected(_on_time_updated):
		EventBus.time_updated.disconnect(_on_time_updated)
	EventBus.interact_prompt_changed.emit("")


func _build_ground_and_waters() -> void:
	# Soft snow surround beyond map bounds for clean camera edge padding
	var surround := Polygon2D.new()
	surround.name = "SnowSurroundBackdrop"
	surround.z_index = -30
	surround.color = Color("#d2e3f4")
	surround.polygon = PackedVector2Array([
		Vector2(-240.0, -200.0), Vector2(MAP_W + 240.0, -200.0),
		Vector2(MAP_W + 240.0, MAP_H + 200.0), Vector2(-240.0, MAP_H + 200.0),
	])
	add_child(surround)

	# Full painted 16-bit northern snow sanctuary terrain (1280x880 @ 0.5x = 640x440 world)
	var bg_tex: Texture2D = load(SNOW_DIR + "snow_peaks_bg.png") as Texture2D
	var bg_spr := Sprite2D.new()
	bg_spr.name = "SnowPeaksTerrain"
	if bg_tex != null:
		bg_spr.texture = bg_tex
		bg_spr.scale = Vector2(MAP_W / float(bg_tex.get_width()), MAP_H / float(bg_tex.get_height()))
		bg_spr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	else:
		bg_spr.texture = load(SNOW_DIR + "snow_peaks_overlay.png") as Texture2D
		bg_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg_spr.centered = false
	bg_spr.position = Vector2.ZERO
	bg_spr.z_index = -25
	add_child(bg_spr)

	_aurora_layer = AuroraRibbonLayer.new()
	_aurora_layer.z_index = -18
	_aurora_layer.lit = _beacon_rewarded
	add_child(_aurora_layer)

	var bridge_tex: Texture2D = load(SNOW_DIR + "prop_frozen_bridge.png") as Texture2D
	var bridge_spr := Sprite2D.new()
	bridge_spr.name = "FrozenBridge"
	bridge_spr.texture = bridge_tex
	bridge_spr.centered = false
	bridge_spr.position = Vector2(334.0, 198.0)
	bridge_spr.z_index = -16
	bridge_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(bridge_spr)

	# Foreground south snow-capped guardrail slice (y=38..54 of 96x54) so player walks behind front railing
	if bridge_tex != null:
		var br_rail := Sprite2D.new()
		br_rail.name = "FrozenBridgeFrontRailOverlay"
		br_rail.texture = bridge_tex
		br_rail.centered = false
		br_rail.region_enabled = true
		br_rail.region_rect = Rect2(0.0, 38.0, float(bridge_tex.get_width()), float(bridge_tex.get_height()) - 38.0)
		br_rail.position = Vector2(334.0, 198.0 + 38.0)
		br_rail.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		br_rail.z_as_relative = false
		br_rail.z_index = 8
		add_child(br_rail)

	# Delicate 16-bit crystalline sparkle glints shimmering along the glacial brook
	var star_tex: Texture2D = SparkleFx.TEX_STAR
	for rx_y: Vector2 in [
		Vector2(382.0, 68.0), Vector2(374.0, 128.0), Vector2(388.0, 168.0),
		Vector2(390.0, 286.0), Vector2(374.0, 344.0), Vector2(384.0, 398.0),
	]:
		var glint := Sprite2D.new()
		glint.z_index = -15
		glint.texture = star_tex
		glint.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		glint.scale = Vector2(0.28, 0.28)
		glint.modulate = Color(0.84, 0.99, 1.0, 0.72)
		glint.position = rx_y
		add_child(glint)
		_ripples.append({"node": glint, "base_x": rx_y.x, "base_y": rx_y.y, "phase": rx_y.y * 0.08})


func _finalize_shadows() -> void:
	var sh := SnowShadowLayer.new()
	sh.name = "SnowShadowLayer"
	sh.z_index = -17
	sh.entries = _shadow_entries
	add_child(sh)


func _build_bounds() -> void:
	var outer := StaticBody2D.new()
	outer.name = "OuterWorldBounds"
	outer.collision_layer = 9
	outer.collision_mask = 0
	var outer_rects := [
		Rect2(-16.0, -16.0, MAP_W + 32.0, 40.0),
		Rect2(-16.0, MAP_H - 24.0, MAP_W + 32.0, 40.0),
		Rect2(-16.0, 0.0, 42.0, MAP_H),
		Rect2(MAP_W - 26.0, -16.0, 42.0, MAP_H + 32.0),
	]
	for r: Rect2 in outer_rects:
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = r.size
		col.shape = sh
		col.position = r.position + r.size * 0.5
		outer.add_child(col)
	add_child(outer)

	var lake_bounds := StaticBody2D.new()
	lake_bounds.name = "FrozenLakeBounds"
	lake_bounds.collision_layer = 1
	lake_bounds.collision_mask = 0
	var water_rects := [
		Rect2(LAKE_X, 0.0, LAKE_W, 204.0),
		Rect2(LAKE_X, 244.0, LAKE_W, MAP_H - 244.0),
	]
	for r: Rect2 in water_rects:
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = r.size
		col.shape = sh
		col.position = r.position + r.size * 0.5
		lake_bounds.add_child(col)
	add_child(lake_bounds)


func _spawn_static_prop(tex_path: String, pos: Vector2, col_radius: float = 0.0, shadow_r: float = 12.0, anchor_y: float = 0.88, scale_val: float = 1.0, tint: Color = Color.WHITE) -> Sprite2D:
	var tex := load(tex_path) as Texture2D
	if tex == null:
		return null
	var host: Node2D
	if col_radius > 0.0:
		var sb := StaticBody2D.new()
		sb.collision_layer = 1
		sb.collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = col_radius
		col.shape = sh
		col.position = Vector2(0.0, -4.0)
		sb.add_child(col)
		host = sb
	else:
		host = Node2D.new()
	host.position = pos

	var spr := Sprite2D.new()
	spr.texture = tex
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.modulate = tint
	spr.scale = Vector2(scale_val, scale_val)
	spr.position = Vector2(0.0, float(tex.get_height()) * scale_val * (0.5 - anchor_y))
	host.add_child(spr)
	_ysort.add_child(host)

	if shadow_r > 0.0:
		_shadow_entries.append(Vector3(pos.x, pos.y + 1.0, shadow_r))
	return spr


func _spawn_snow_entities() -> void:
	# Western Ice Arch back to Popuhovo
	var arch := TravelBackArch.new()
	arch.position = Vector2(68.0, 228.0)
	_ysort.add_child(arch)
	_shadow_entries.append(Vector3(arch.position.x, arch.position.y + 1.0, 28.0))
	_add_static_light(arch.position + Vector2(0, -28), 96.0, 1.0, Vector4(0.58, 0.96, 1.0, 1.0), true)

	# Eastern Aurora Beacon Shrine
	var beacon := AuroraBeaconShrine.new()
	beacon.owner_snow = self
	beacon.position = Vector2(556.0, 224.0)
	_ysort.add_child(beacon)
	_shadow_entries.append(Vector3(beacon.position.x, beacon.position.y + 1.0, 24.0))
	_add_static_light(beacon.position + Vector2(0, -26), 118.0, 1.0, Vector4(0.46, 1.0, 0.92, 1.0), true)

	# Snow Cedar Chalet & Hearth
	var cabin_pos := Vector2(176.0, 300.0)
	_spawn_static_prop(SNOW_DIR + "prop_snow_cabin.png", cabin_pos, 22.0, 34.0, 0.88)
	_add_static_light(cabin_pos + Vector2(0.0, -24.0), 108.0, 1.0, Vector4(1.0, 0.80, 0.44, 1.0), true)
	var hearth := SnowChaletHearth.new()
	hearth.position = Vector2(176.0, 322.0)
	_ysort.add_child(hearth)
	var smoke := CPUParticles2D.new()
	smoke.position = cabin_pos + Vector2(20.0, -56.0)
	smoke.z_index = 12
	smoke.amount = 7
	smoke.lifetime = 2.4
	smoke.gravity = Vector2(3.0, -10.0)
	smoke.initial_velocity_min = 2.0
	smoke.initial_velocity_max = 5.0
	smoke.scale_amount_min = 3.0
	smoke.scale_amount_max = 6.0
	smoke.color = Color(0.92, 0.96, 1.0, 0.42)
	SparkleFx.style(smoke, "steam")
	smoke.emitting = true
	add_child(smoke)

	# 3 Native Snezhyki Residents
	for nspec in [
		["SnowElder", "frost_elder", "snow_elder_greet", "snow_elder_beacon_lit", Vector2(500.0, 268.0), 14.0, -1.0],
		["AuroraSnezhik", "aurora_snezhik", "snow_aurora_greet", "snow_aurora_beacon_lit", Vector2(224.0, 168.0), 16.0, 1.0],
		["PineSnezhik", "pine_snezhik", "snow_pine_greet", "snow_pine_beacon_lit", Vector2(236.0, 326.0), 15.0, -1.0],
	]:
		var dw := SnowDweller.new()
		dw.name = str(nspec[0])
		dw.species_id = str(nspec[1])
		dw.dialogue_id = str(nspec[2])
		dw.clean_dialogue_id = str(nspec[3])
		dw.position = nspec[4]
		dw.wander_radius = float(nspec[5])
		dw.initial_facing = float(nspec[6])
		_ysort.add_child(dw)
		if dw.species_id == "aurora_snezhik":
			var aurora_beacon := QuestBeacon.new()
			aurora_beacon.label_text = "Свидетель [E]"
			aurora_beacon.base_y = -40.0
			aurora_beacon.hide_when_flag = "witness_aurora_done"
			aurora_beacon.fill_color = Color(0.62, 1.0, 0.94, 0.96)
			aurora_beacon.glow_color = Color(1.0, 0.88, 0.44, 0.48)
			aurora_beacon.label_color = Color(0.86, 1.0, 0.96)
			dw.add_child(aurora_beacon)

	# Steaming outdoor WashTub + 2 SoftMossBed rest spots
	var tub := WashTub.new()
	tub.position = Vector2(154.0, 140.0)
	_ysort.add_child(tub)
	_shadow_entries.append(Vector3(tub.position.x, tub.position.y + 1.0, 18.0))
	_add_static_light(tub.position + Vector2(0, -12), 58.0, 0.82, Vector4(0.64, 0.96, 1.0, 1.0))

	for mpos: Vector2 in [Vector2(268.0, 286.0), Vector2(486.0, 170.0)]:
		var moss := SoftMossBed.new()
		moss.position = mpos
		_ysort.add_child(moss)

	# Ice Lantern posts lighting the snow trail & bridge
	for lpos in [Vector2(112.0, 202.0), Vector2(318.0, 202.0), Vector2(448.0, 202.0), Vector2(520.0, 202.0)]:
		_spawn_static_prop(SNOW_DIR + "prop_ice_lantern.png", lpos, 5.0, 8.0, 0.90)
		_add_static_light(lpos + Vector2(0.0, -24.0), 92.0, 1.0, Vector4(1.0, 0.86, 0.50, 1.0), true)

	# Harvestable Northern ForageNodes & BerryBushes
	for fspec in [
		[Vector2(126.0, 276.0), "frost_cranberry"],
		[Vector2(476.0, 326.0), "frost_cranberry"],
		[Vector2(320.0, 162.0), "ice_crystal"],
		[Vector2(552.0, 150.0), "ice_crystal"],
		[Vector2(144.0, 348.0), "cedar_cone"],
		[Vector2(544.0, 304.0), "cedar_cone"],
	]:
		var fn := ForageNode.new()
		fn.item_id = str(fspec[1])
		fn.position = fspec[0]
		_ysort.add_child(fn)
		_shadow_entries.append(Vector3((fspec[0] as Vector2).x, (fspec[0] as Vector2).y + 1.0, 10.0))
		if str(fspec[1]) == "ice_crystal":
			_add_static_light((fspec[0] as Vector2) + Vector2(0.0, -6.0), 46.0, 0.78, Vector4(0.56, 0.94, 1.0, 1.0), true)

	for b in [
		[Vector2(276.0, 138.0), "cranberry"],
		[Vector2(522.0, 136.0), "cloudberry"],
		[Vector2(296.0, 346.0), "lingonberry"],
	]:
		var bush := BerryBush.new()
		bush.item_id = str(b[1])
		bush.position = b[0]
		_ysort.add_child(bush)
		_shadow_entries.append(Vector3(bush.position.x, bush.position.y + 1.0, 13.0))

	# Snow-draped perimeter spruce trees
	for tpos in [
		Vector2(66.0, 92.0), Vector2(216.0, 86.0), Vector2(468.0, 88.0), Vector2(592.0, 94.0),
		Vector2(54.0, 366.0), Vector2(304.0, 396.0), Vector2(474.0, 392.0), Vector2(594.0, 348.0),
	]:
		_spawn_static_prop(SNOW_DIR + "prop_snow_pine.png", tpos, 8.0, 18.0, 0.90)


func _spawn_player() -> void:
	player = PlayerPopushok.new()
	player.name = "PlayerPopushok"
	player.indoor_mode = false
	player.position = Vector2(114.0, 228.0)
	_ysort.add_child(player)
	if player.visual != null:
		player.visual.set_facing(1.0)

	_cam = Camera2D.new()
	_cam.enabled = true
	_cam.zoom = Vector2(_zoom_level, _zoom_level)
	_cam.limit_left = 0
	_cam.limit_top = 0
	_cam.limit_right = int(MAP_W)
	_cam.limit_bottom = int(MAP_H)
	player.add_child(_cam)
	_cam.make_current()
	_apply_zoom(_zoom_level)
	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.connect(_on_viewport_size_changed)


func _on_viewport_size_changed() -> void:
	_apply_zoom(_zoom_level)


func _build_particles() -> void:
	var snow := CPUParticles2D.new()
	snow.name = "SnowfallParticles"
	snow.z_index = 18
	snow.position = Vector2(MAP_W * 0.5, -16.0)
	snow.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	snow.emission_rect_extents = Vector2(MAP_W * 0.55, 16.0)
	snow.amount = 64
	snow.lifetime = 8.5
	snow.gravity = Vector2(6.0, 22.0)
	snow.initial_velocity_min = 4.0
	snow.initial_velocity_max = 12.0
	snow.spread = 30.0
	snow.scale_amount_min = 1.2
	snow.scale_amount_max = 2.4
	snow.color = Color(0.92, 0.98, 1.0, 0.88)
	SparkleFx.style(snow, "snowflake")
	snow.emitting = true
	add_child(snow)


func light_aurora_beacon(p: Node, pos: Vector2) -> void:
	if p != null and p.has_method("play_interaction_emote"):
		p.play_interaction_emote("sing", 1.3, pos)
	FluffSystem.change_fluffiness(25)
	FluffSystem.restore_energy(35.0)
	FluffSystem.well_rested_timer = maxf(FluffSystem.well_rested_timer, 150.0)
	EventBus.well_rested_changed.emit(true, FluffSystem.well_rested_timer)
	if not _beacon_rewarded:
		_beacon_rewarded = true
		FluffSystem.award_crown_milestone("aurora_beacon", 8)
	if _aurora_layer != null:
		_aurora_layer.lit = true
		_aurora_layer.queue_redraw()
	FluffSystem.mark_arc_flag("arc5_beacon_lit")

	var burst := CPUParticles2D.new()
	burst.position = pos + Vector2(0.0, -32.0)
	burst.z_index = 20
	burst.one_shot = true
	burst.explosiveness = 0.88
	burst.amount = 28
	burst.lifetime = 1.3
	burst.gravity = Vector2(0.0, -16.0)
	burst.initial_velocity_min = 20.0
	burst.initial_velocity_max = 46.0
	burst.spread = 180.0
	burst.scale_amount_min = 1.6
	burst.scale_amount_max = 2.8
	burst.color = Color(0.56, 1.0, 0.92, 0.96)
	SparkleFx.style(burst, "star")
	add_child(burst)
	burst.emitting = true
	AudioSystem.play_celebrate_chord()
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_AURORA_BEACON"))


func _apply_zoom(z: float) -> void:
	var vp := get_viewport_rect().size
	var min_z := 1.8
	if vp.x > 0.0 and vp.y > 0.0:
		min_z = maxf(min_z, maxf(vp.x / MAP_W, vp.y / MAP_H))
	var max_z: float = maxf(3.6, min_z)
	_zoom_level = clampf(z, min_z, max_z)
	if _cam != null:
		_cam.zoom = Vector2(_zoom_level, _zoom_level)


func _unhandled_input(event: InputEvent) -> void:
	if _ui_locked:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				_apply_zoom(_zoom_level + 0.25)
			elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_apply_zoom(_zoom_level - 0.25)


func _process(delta: float) -> void:
	_clock += delta
	if _aurora_layer != null:
		_aurora_layer.phase = _clock
		_aurora_layer.queue_redraw()
	for r in _ripples:
		var n := r["node"] as Node2D
		if is_instance_valid(n):
			var ph: float = float(r["phase"])
			var tw: float = 0.25 + 0.75 * pow(0.5 + 0.5 * sin(_clock * 2.4 + ph), 2.0)
			n.position.x = float(r["base_x"]) + sin(_clock * 1.1 + ph) * 2.2
			n.position.y = float(r.get("base_y", n.position.y)) + cos(_clock * 0.9 + ph) * 1.4
			var sc: float = 0.18 + tw * 0.22
			n.scale = Vector2(sc, sc)
			n.modulate = Color(0.86, 0.99, 1.0, 0.22 + tw * 0.62)
	_update_lighting_shader()


func _add_static_light(wpos: Vector2, rad: float, inten: float, col: Vector4, flickers: bool = false) -> void:
	_static_lights_pr.append(Vector4(wpos.x, wpos.y, rad, inten))
	_static_lights_col.append(col)
	_static_lights_flicker.append(flickers)


func _on_time_updated(_h: float, _phase: String, _is_night: bool) -> void:
	_update_lighting_shader()


func _update_lighting_shader() -> void:
	if _light_mat == null or _cam == null:
		return
	var phase: String = TimeSystem.get_phase()
	var night_mix := 0.72 if TimeSystem.is_night() else (0.38 if (phase == "evening" or phase == "morning") else 0.16)
	var dusk_mix := 0.46 if TimeSystem.is_night() else (0.72 if (phase == "evening" or phase == "morning") else 0.24)
	var vp_size := get_viewport_rect().size
	var virtual_res := vp_size / _zoom_level
	_light_mat.set_shader_parameter("u_virtual_res", virtual_res)
	_light_mat.set_shader_parameter("u_night_mix", night_mix)
	_light_mat.set_shader_parameter("u_dusk_mix", dusk_mix)
	_light_mat.set_shader_parameter("u_wipe_progress", 0.0)

	var cam_center := _cam.get_screen_center_position()
	var stat_count := mini(_static_lights_pr.size(), MAX_LIGHTS - 1)
	var pos_rad: Array[Vector4] = []
	var cols: Array[Vector4] = []
	for i in range(MAX_LIGHTS):
		if i < stat_count:
			var pr: Vector4 = _static_lights_pr[i]
			var vpos := (Vector2(pr.x, pr.y) - cam_center) + virtual_res * 0.5
			var flicker := 0.92 + 0.08 * sin(_clock * 3.8 + float(i) * 1.7)
			var inten := pr.w * (flicker if _static_lights_flicker[i] else 1.0)
			pos_rad.append(Vector4(vpos.x, vpos.y, pr.z, inten))
			cols.append(_static_lights_col[i])
		elif i == stat_count and player != null and is_instance_valid(player):
			var p_vpos := (player.global_position - cam_center) + virtual_res * 0.5
			pos_rad.append(Vector4(p_vpos.x, p_vpos.y - 4.0, 62.0, 0.65))
			cols.append(Vector4(0.86, 0.98, 1.0, 1.0))
		else:
			pos_rad.append(Vector4.ZERO)
			cols.append(Vector4.ZERO)
	var active_count := stat_count + (1 if (player != null and is_instance_valid(player)) else 0)
	_light_mat.set_shader_parameter("u_light_count", active_count)
	_light_mat.set_shader_parameter("u_light_pos_rad", pos_rad)
	_light_mat.set_shader_parameter("u_light_col", cols)
