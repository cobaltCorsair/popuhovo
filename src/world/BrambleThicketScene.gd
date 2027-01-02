class_name BrambleThicketScene
extends Node2D

## Playable twilight woodland bramble sanctuary ("Терновая чаща · Глушь Трепухов")
## reached southeast of Popuhovo via its twilight-bramble parallax flight transition.

const MAP_W := 640.0
const MAP_H := 440.0
const BROOK_X := 388.0
const BROOK_W := 34.0
const MAX_LIGHTS := 32

const GLADE_DIR := "res://assets/placeholder/glade_nest/"
const BUSH_DIR := "res://assets/placeholder/glade_nest/bushes/"
const VILLAGE_DIR := "res://assets/placeholder/glade_nest/village/"

var player: PlayerPopushok
var _cam: Camera2D
var _zoom_level: float = 2.6
var _ysort: Node2D
var _light_mat: ShaderMaterial
var _clock: float = 0.0
var _ui_locked: bool = false
var _shrine_rewarded: bool = false

var _static_lights_pr: Array[Vector4] = []
var _static_lights_col: Array[Vector4] = []
var _static_lights_flicker: Array[bool] = []
var _fireflies: CPUParticles2D
var _ripples: Array[Dictionary] = []
var _shadow_entries: Array[Vector3] = []


class ThicketShadowLayer extends Node2D:
	var entries: Array[Vector3] = []

	func _draw() -> void:
		var col := Color(0.06, 0.12, 0.06, 0.30)
		for e: Vector3 in entries:
			var center := Vector2(e.x, e.y)
			var rx := e.z
			var ry := rx * 0.36
			var pts := PackedVector2Array()
			for i in range(16):
				var a := TAU * float(i) / 16.0
				pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
			draw_colored_polygon(pts, col)


class TravelBackArch extends Node2D:
	func _ready() -> void:
		var arch_tex: Texture2D = load(VILLAGE_DIR + "landmark_bramble_arch.png") as Texture2D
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
		for px: float in [-24.0, 24.0]:
			var pcol := CollisionShape2D.new()
			var psh := RectangleShape2D.new()
			psh.size = Vector2(12.0, 12.0)
			pcol.shape = psh
			pcol.position = Vector2(px, -6.0)
			pillars.add_child(pcol)
		add_child(pillars)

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


class BrambleShrine extends StaticBody2D:
	var owner_thicket: BrambleThicketScene
	var _beacon: QuestBeacon

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(44.0, 18.0)
		col.shape = sh
		col.position = Vector2(0.0, -6.0)
		add_child(col)

		var spr := Sprite2D.new()
		spr.texture = load(VILLAGE_DIR + "prop_bramble_shrine.png")
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -28.0)
		add_child(spr)

		var glints := CPUParticles2D.new()
		glints.position = Vector2(0.0, -26.0)
		glints.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		glints.emission_sphere_radius = 22.0
		glints.amount = 10
		glints.lifetime = 2.2
		glints.gravity = Vector2(0.0, -4.5)
		glints.initial_velocity_min = 2.0
		glints.initial_velocity_max = 5.5
		glints.scale_amount_min = 1.1
		glints.scale_amount_max = 1.8
		glints.color = Color(1.0, 0.88, 0.44, 0.92)
		SparkleFx.style(glints, "sparkle")
		glints.emitting = true
		add_child(glints)

		_beacon = QuestBeacon.new()
		_beacon.label_text = "Терновый колокольчик [E]"
		_beacon.base_y = -66.0
		_beacon.hide_when_flag = "arc3_shrine_rung"
		_beacon.fill_color = Color(1.0, 0.88, 0.44, 0.96)
		_beacon.glow_color = Color(1.0, 0.78, 0.34, 0.44)
		_beacon.label_color = Color(1.0, 0.94, 0.76)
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
		return DataRegistry.loc("PROMPT_BRAMBLE_SHRINE")

	func interact(p: Node) -> void:
		if owner_thicket != null:
			owner_thicket.ring_bramble_bell(p, global_position)
		if _beacon != null:
			_beacon.sync_visibility()


class TrepuhCatchPost extends StaticBody2D:
	var _spr: Sprite2D
	var _clock: float = 0.0

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = 10.0
		col.shape = sh
		col.position = Vector2(0.0, -4.0)
		add_child(col)

		_spr = Sprite2D.new()
		if ResourceLoader.exists("res://assets/original/props/mw11_pantry_dried_basket.png"):
			_spr.texture = load("res://assets/original/props/mw11_pantry_dried_basket.png")
		_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_spr.scale = Vector2(0.78, 0.78)
		_spr.position = Vector2(0.0, -14.0)
		add_child(_spr)

		var glints := CPUParticles2D.new()
		glints.position = Vector2(0.0, -16.0)
		glints.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		glints.emission_sphere_radius = 14.0
		glints.amount = 7
		glints.lifetime = 1.9
		glints.gravity = Vector2(0.0, -5.0)
		glints.initial_velocity_min = 2.0
		glints.initial_velocity_max = 5.0
		glints.scale_amount_min = 1.0
		glints.scale_amount_max = 1.6
		glints.color = Color(1.0, 0.86, 0.42, 0.90)
		SparkleFx.style(glints, "sparkle")
		glints.emitting = true
		add_child(glints)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 34.0
		acol.shape = ashape
		acol.position = Vector2(0.0, -4.0)
		area.add_child(acol)
		add_child(area)

	func _process(delta: float) -> void:
		_clock += delta
		if _spr != null:
			_spr.position.y = -14.0 + sin(_clock * 2.4) * 1.2

	func get_prompt() -> String:
		return "[E] Корзинка Суетуна · Поймай трепуха!"

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.65, global_position)
		AudioSystem.play_ui_click()
		EventBus.catch_trepuh_requested.emit(2 if TimeSystem.is_night() else 1)


class BrambleTrepuh extends StaticBody2D:
	var species_id: String = "bramble_trepuh"
	var dialogue_id: String = "bramble_trepuh_grump"
	var wander_radius: float = 16.0
	var is_shy: bool = false
	var initial_facing: float = 1.0

	var visual: PopushokVisual
	var _home_pos: Vector2
	var _target_pos: Vector2
	var _pause_timer: float = 0.8
	var _is_moving: bool = false
	var _shy_whispered: bool = false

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
		ashape.radius = 14.0
		acol.shape = ashape
		area.add_child(acol)
		add_child(area)

		_pause_timer = 0.8 + fmod(_home_pos.x * 0.13 + _home_pos.y * 0.07, 2.2)
		if FluffSystem.is_wild_popushok_groomed(species_id):
			is_shy = false
			visual.set_groomed_clean(true)
		EventBus.popushok_puffed.connect(_on_world_puff)
		EventBus.wild_popushok_groomed.connect(_on_wild_groomed)

	func _exit_tree() -> void:
		if EventBus.popushok_puffed.is_connected(_on_world_puff):
			EventBus.popushok_puffed.disconnect(_on_world_puff)
		if EventBus.wild_popushok_groomed.is_connected(_on_wild_groomed):
			EventBus.wild_popushok_groomed.disconnect(_on_wild_groomed)

	func _process(delta: float) -> void:
		var p_node := get_tree().get_first_node_in_group("player") as PlayerPopushok
		if p_node != null and p_node.dialogue_open:
			if visual != null:
				visual.is_moving = false
			return

		if is_shy and not _shy_whispered and p_node != null:
			if global_position.distance_to(p_node.global_position) <= 72.0:
				_shy_whispered = true
				if visual != null:
					visual.play_action("peek", 0.9, -(p_node.global_position.x - global_position.x))
					visual.show_speech(DataRegistry.loc("CHIRP_BRAMBLE_RUSTLE"), 2.2)

		if _is_moving:
			var diff := _target_pos - position
			if diff.length() <= 2.0:
				position = _target_pos
				_is_moving = false
				_pause_timer = randf_range(1.8, 3.6)
				if visual != null:
					visual.is_moving = false
			else:
				var spd := 22.0 if is_shy else 28.0
				position += diff.normalized() * minf(spd * delta, diff.length())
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
		if not FluffSystem.is_wild_popushok_groomed(species_id) and not FluffSystem.get_owned_care_items().is_empty():
			return DataRegistry.loc("PROMPT_TALK_OR_CARE")
		return DataRegistry.loc("PROMPT_TALK")

	func interact(p: Node) -> void:
		_is_moving = false
		_pause_timer = 2.6
		if visual != null:
			visual.is_moving = false
			var dir_x: float = ((p as Node2D).global_position.x - global_position.x) if p is Node2D else 0.0
			if is_shy:
				visual.play_action("peek", 0.9, -dir_x)
			else:
				visual.play_action("greet", 0.85, dir_x)
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.85, global_position)
		var dlg_id := dialogue_id
		if name == "Trepuh_grump" and not FluffSystem.has_arc_flag("witness_bramble_done"):
			dlg_id = "witness_bramble_barrier"
		elif name == "Trepuh_grump" and FluffSystem.snowflake_quest_stage == 1:
			dlg_id = "bramble_snowflake_thief"
		elif FluffSystem.is_wild_popushok_groomed(species_id):
			dlg_id = dialogue_id + "_clean"
		EventBus.dialogue_requested.emit(dlg_id, self)

	func _on_wild_groomed(sp_id: String, _care_item_id: String) -> void:
		if sp_id != species_id:
			return
		is_shy = false
		if visual != null:
			visual.set_groomed_clean(true)
			visual.play_action("groom", 1.35)
			visual.trigger_puff("Пиии-мух! ✦")


	func perform_action(act: String) -> void:
		if act == "reclaim_snowflake":
			FluffSystem.share_one_berry()
			if visual != null:
				visual.play_action("greet", 1.0)
				visual.trigger_puff(DataRegistry.loc("CHIRP_TREPUH"))
			AudioSystem.play_celebrate_chord()
			FluffSystem.advance_snowflake_quest(2)

	func _on_world_puff(origin: Vector2, _src_species: String) -> void:
		if global_position.distance_to(origin) <= 96.0:
			await get_tree().create_timer(randf_range(0.14, 0.28)).timeout
			if not is_instance_valid(self) or visual == null:
				return
			var cfg := DataRegistry.get_popushok(species_id)
			var keys: Array = cfg.get("chirp_keys", ["CHIRP_TREPUH"])
			var phrase := DataRegistry.loc(str(keys[randi() % keys.size()]))
			visual.trigger_puff(phrase)
			AudioSystem.play_chirp(species_id)


func _ready() -> void:
	_build_ground_and_brook()
	_build_bounds()

	_ysort = Node2D.new()
	_ysort.y_sort_enabled = true
	add_child(_ysort)

	_spawn_thicket_entities()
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
	FluffSystem.mark_arc_flag("arc3_visited")
	EventBus.toast_message.emit(DataRegistry.loc("ZONE_BRAMBLE_THICKET"))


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


func _build_ground_and_brook() -> void:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(16, 16)
	var atlas := TileSetAtlasSource.new()
	atlas.texture = load(GLADE_DIR + "glade_meadow_tiles.png")
	atlas.texture_region_size = Vector2i(16, 16)
	for ty in range(6):
		for tx in range(6):
			atlas.create_tile(Vector2i(tx, ty))
	ts.add_source(atlas, 0)

	var meadow := TileMapLayer.new()
	meadow.name = "MeadowLayer"
	meadow.tile_set = ts
	meadow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	meadow.modulate = Color(0.76, 0.78, 0.84, 1.0)
	meadow.z_index = -30
	for y in range(-6, 34):
		for x in range(-8, 48):
			meadow.set_cell(Vector2i(x, y), 0, Vector2i(posmod(x, 6), posmod(y, 6)))
	add_child(meadow)

	var overlay_spr := Sprite2D.new()
	overlay_spr.name = "BrambleThicketOverlay"
	overlay_spr.texture = load(GLADE_DIR + "bramble_thicket_overlay.png")
	overlay_spr.centered = false
	overlay_spr.z_index = -20
	overlay_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(overlay_spr)

	var bridge_spr := Sprite2D.new()
	bridge_spr.name = "BrambleBridge"
	bridge_spr.texture = load(VILLAGE_DIR + "prop_bramble_bridge.png")
	bridge_spr.centered = false
	bridge_spr.position = Vector2(342.0, 212.0)
	bridge_spr.z_index = -17
	bridge_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(bridge_spr)

	# Subtle animated stream ripples flowing vertically along the forest brook
	for rx_y in [
		Vector2(394.0, 56.0), Vector2(398.0, 118.0), Vector2(406.0, 174.0),
		Vector2(408.0, 286.0), Vector2(416.0, 348.0), Vector2(412.0, 404.0),
	]:
		var rip := Polygon2D.new()
		rip.z_index = -16
		rip.color = Color(0.72, 0.92, 0.96, 0.44)
		rip.polygon = PackedVector2Array([Vector2(-4, -0.5), Vector2(4, -0.5), Vector2(4, 0.5), Vector2(-4, 0.5)])
		rip.position = rx_y
		add_child(rip)
		_ripples.append({"node": rip, "base_y": rx_y.y, "phase": rx_y.x * 0.11})


func _finalize_shadows() -> void:
	var sh := ThicketShadowLayer.new()
	sh.name = "ThicketShadowLayer"
	sh.z_index = -18
	sh.entries = _shadow_entries
	add_child(sh)


func _build_bounds() -> void:
	# Outer perimeter walls on layer 9 (bits 1 + 4) keep both walking and flying inside 0..MAP_W x 0..MAP_H.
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

	# Stream colliders stay on layer 1 so player walks only across the bridge while flying glides overhead.
	var brook_bounds := StaticBody2D.new()
	brook_bounds.name = "WalkBrookBounds"
	brook_bounds.collision_layer = 1
	brook_bounds.collision_mask = 0
	var brook_rects := [
		Rect2(BROOK_X, 0.0, BROOK_W, 224.0),
		Rect2(BROOK_X, 252.0, BROOK_W, MAP_H - 252.0),
	]
	for r: Rect2 in brook_rects:
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = r.size
		col.shape = sh
		col.position = r.position + r.size * 0.5
		brook_bounds.add_child(col)
	add_child(brook_bounds)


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


func _spawn_thicket_entities() -> void:
	# Western Blackthorn Gate back to Popuhovo
	var arch := TravelBackArch.new()
	arch.position = Vector2(72.0, 238.0)
	_ysort.add_child(arch)
	_shadow_entries.append(Vector3(arch.position.x, arch.position.y + 1.0, 28.0))
	_add_static_light(arch.position + Vector2(0, -28), 92.0, 1.0, Vector4(0.98, 0.78, 0.52, 1.0), true)

	# Bramble Bell Shrine
	var shrine := BrambleShrine.new()
	shrine.owner_thicket = self
	shrine.position = Vector2(258.0, 128.0)
	_ysort.add_child(shrine)
	_shadow_entries.append(Vector3(shrine.position.x, shrine.position.y + 2.0, 26.0))
	_add_static_light(shrine.position + Vector2(0, -26), 112.0, 1.0, Vector4(1.0, 0.80, 0.40, 1.0), true)

	# Suetun's woven berry-basket trap post for the "Поймай трепуха!" minigame
	var catch_post := TrepuhCatchPost.new()
	catch_post.name = "TrepuhCatchPost"
	catch_post.position = Vector2(216.0, 224.0)
	_ysort.add_child(catch_post)
	_shadow_entries.append(Vector3(catch_post.position.x, catch_post.position.y + 1.0, 15.0))
	_add_static_light(catch_post.position + Vector2(0, -14), 76.0, 0.88, Vector4(1.0, 0.82, 0.42, 1.0), true)

	# Friendly Berry Popuh guide by the western bridge entrance (distinct from Strawberry Popuh in Village)
	var berry_npc := NpcPopushok.new()
	berry_npc.name = "Npc_bramble_berry"
	berry_npc.species_id = "lingon_popuh"
	berry_npc.dialogue_id = "bramble_thicket_berry"
	berry_npc.position = Vector2(320.0, 238.0)
	_ysort.add_child(berry_npc)
	if berry_npc.visual != null:
		berry_npc.visual.set_facing(1.0)

	# 5 distinct local Trepuhs inhabiting the shadowy glades
	for tspec in [
		["Trepuh_grump", "bramble_trepuh", "bramble_trepuh_grump", Vector2(126.0, 152.0), 16.0, false, 1.0],
		["Trepuh_shy", "plum_trepuh", "bramble_trepuh_shy", Vector2(316.0, 158.0), 14.0, true, -1.0],
		["Trepuh_fire", "pine_trepuh", "bramble_trepuh_fire", Vector2(286.0, 306.0), 16.0, false, -1.0],
		["Trepuh_grove", "grove_trepuh", "bramble_trepuh_grove", Vector2(506.0, 182.0), 18.0, false, 1.0],
		["Trepuh_sleepy", "sleepy_trepuh", "bramble_trepuh_sleepy", Vector2(474.0, 304.0), 14.0, true, -1.0],
	]:
		var tr := BrambleTrepuh.new()
		tr.name = str(tspec[0])
		tr.species_id = str(tspec[1])
		tr.dialogue_id = str(tspec[2])
		tr.position = tspec[3]
		tr.wander_radius = float(tspec[4])
		tr.is_shy = bool(tspec[5])
		tr.initial_facing = float(tspec[6])
		_ysort.add_child(tr)
		if tr.name == "Trepuh_grump":
			var bramble_beacon := QuestBeacon.new()
			bramble_beacon.label_text = "Свидетель [E]"
			bramble_beacon.base_y = -40.0
			bramble_beacon.hide_when_flag = "witness_bramble_done"
			bramble_beacon.fill_color = Color(1.0, 0.88, 0.44, 0.96)
			bramble_beacon.glow_color = Color(1.0, 0.72, 0.34, 0.48)
			bramble_beacon.label_color = Color(1.0, 0.95, 0.76)
			tr.add_child(bramble_beacon)

	# Thicket WashTub
	var tub := WashTub.new()
	tub.position = Vector2(168.0, 134.0)
	_ysort.add_child(tub)
	_shadow_entries.append(Vector3(tub.position.x, tub.position.y + 1.0, 18.0))
	_add_static_light(tub.position + Vector2(0, -12), 52.0, 0.72, Vector4(0.68, 0.92, 1.0, 1.0))

	# Lantern posts framing the arch, bridge ends, plus bridge's own hanging right lantern
	for lpos in [Vector2(118.0, 210.0), Vector2(336.0, 206.0), Vector2(478.0, 210.0)]:
		_spawn_static_prop(VILLAGE_DIR + "lantern_post.png", lpos, 6.0, 9.0, 0.90)
		_add_static_light(lpos + Vector2(0.0, -26.0), 96.0, 1.0, Vector4(1.0, 0.82, 0.44, 1.0), true)
	_add_static_light(Vector2(464.0, 223.0), 74.0, 0.95, Vector4(1.0, 0.78, 0.38, 1.0), true)

	# Thicket campfire & berry pie stump
	var camp_pos := Vector2(248.0, 326.0)
	_spawn_static_prop(VILLAGE_DIR + "village_campfire.png", camp_pos, 10.0, 14.0, 0.86)
	_add_static_light(camp_pos + Vector2(0.0, -10.0), 104.0, 1.0, Vector4(1.0, 0.70, 0.32, 1.0), true)
	var embers := CPUParticles2D.new()
	embers.position = camp_pos + Vector2(0.0, -12.0)
	embers.z_index = 5
	embers.amount = 10
	embers.lifetime = 1.6
	embers.gravity = Vector2(0.0, -12.0)
	embers.initial_velocity_min = 3.0
	embers.initial_velocity_max = 8.0
	embers.scale_amount_min = 1.0
	embers.scale_amount_max = 1.6
	embers.color = Color(1.0, 0.72, 0.28, 0.9)
	SparkleFx.style(embers, "ember")
	embers.emitting = true
	add_child(embers)

	_spawn_static_prop(VILLAGE_DIR + "barter_stump_pie.png", Vector2(214.0, 330.0), 10.0, 14.0, 0.86)
	_spawn_static_prop(VILLAGE_DIR + "street_signpost.png", Vector2(110.0, 260.0), 6.0, 8.0, 0.88)

	for mpos: Vector2 in [Vector2(206.0, 282.0), Vector2(528.0, 272.0)]:
		var moss := SoftMossBed.new()
		moss.position = mpos
		_ysort.add_child(moss)

	# Harvestable Berry Bushes (secret eastern grove + western clearing)
	for b in [
		[Vector2(536, 150), "currant"],
		[Vector2(568, 224), "gooseberry"],
		[Vector2(536, 322), "cranberry"],
		[Vector2(494, 344), "raspberry"],
		[Vector2(138, 314), "blueberry"],
	]:
		var bush := BerryBush.new()
		bush.item_id = b[1]
		bush.position = b[0]
		_ysort.add_child(bush)
		_shadow_entries.append(Vector3(bush.position.x, bush.position.y + 1.0, 13.0))

	for fspec in [
		[Vector2(196, 168), "hazelnut"],
		[Vector2(482, 162), "hazelnut"],
		[Vector2(258, 258), "rosehip"],
		[Vector2(510, 274), "bog_mushroom"],
	]:
		var fnode := ForageNode.new()
		fnode.item_id = fspec[1]
		fnode.position = fspec[0]
		_ysort.add_child(fnode)
		_shadow_entries.append(Vector3(fnode.position.x, fnode.position.y + 1.0, 11.0))

	# Boulders & creek stones
	for bpos in [Vector2(294, 138), Vector2(374, 174), Vector2(448, 172)]:
		_spawn_static_prop(GLADE_DIR + "mossy_boulder.png", bpos, 10.0, 12.0, 0.85)
	for rpos in [Vector2(224, 136), Vector2(376, 286)]:
		_spawn_static_prop(GLADE_DIR + "mossy_rock_small.png", rpos, 7.0, 8.0, 0.85)

	# Ground-level stepping stones
	var stone_tex := load(GLADE_DIR + "stepping_stones.png") as Texture2D
	if stone_tex != null:
		for spos in [Vector2(162, 224), Vector2(310, 232), Vector2(494, 234)]:
			var st := Sprite2D.new()
			st.texture = stone_tex
			st.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			st.scale = Vector2(0.85, 0.85)
			st.position = spos
			st.z_index = -15
			add_child(st)

	# Solid thorny blackthorn bramble bushes (walkable around, flyable over!)
	for brpos in [Vector2(116, 114), Vector2(336, 128), Vector2(358, 336), Vector2(456, 316), Vector2(584, 148)]:
		var br_spr := _spawn_static_prop(BUSH_DIR + "bush_bramble.png", brpos, 12.0, 14.0, 0.85)
		if br_spr != null and br_spr.get_parent() != null:
			br_spr.get_parent().add_to_group("bramble_thorns")

	# Rosehip, bog mushrooms, giant ferns, burdock & wildflowers
	for rhp in [Vector2(66, 166), Vector2(592, 278)]:
		_spawn_static_prop(BUSH_DIR + "bush_rosehip.png", rhp, 10.0, 11.0, 0.85)
	for mp in [Vector2(290, 198), Vector2(482, 284)]:
		_spawn_static_prop(BUSH_DIR + "bush_bog_mushrooms.png", mp, 0.0, 8.0, 0.85)
	for fp in [Vector2(142, 216), Vector2(324, 276)]:
		_spawn_static_prop(BUSH_DIR + "bush_giant_fern.png", fp, 0.0, 10.0, 0.85)
	_spawn_static_prop(BUSH_DIR + "bush_burdock_leaves.png", Vector2(198, 366), 0.0, 9.0, 0.85)
	_spawn_static_prop(GLADE_DIR + "fern.png", Vector2(174, 272), 0.0, 7.0, 0.85)
	for wp in [Vector2(242, 202), Vector2(516, 188)]:
		_spawn_static_prop(GLADE_DIR + "wildflowers.png", wp, 0.0, 0.0, 0.85)

	# 10 scaled perimeter Popuhovo trees cleanly framing all 4 edges
	var tree_specs := [
		["tree_gnarled_leaning.png", Vector2(86, 74), 0.60],
		["tree_pine_ancient.png", Vector2(206, 66), 0.56],
		["tree_birch_tall.png", Vector2(316, 74), 0.58],
		["tree_willow_mossy.png", Vector2(476, 76), 0.62],
		["tree_pine_ancient.png", Vector2(588, 72), 0.58],
		["tree_maple_amber.png", Vector2(28, 158), 0.56],
		["tree_rowan_berries.png", Vector2(28, 346), 0.58],
		["tree_pine_ancient.png", Vector2(112, 434), 0.58],
		["tree_gnarled_leaning.png", Vector2(284, 436), 0.58],
		["tree_willow_mossy.png", Vector2(568, 432), 0.62],
	]
	for ts in tree_specs:
		var sc: float = float(ts[2])
		_spawn_static_prop(GLADE_DIR + str(ts[0]), ts[1], 9.0 * sc, 28.0 * sc, 0.90, sc, Color(0.84, 0.84, 0.90, 1.0))


func _spawn_player() -> void:
	player = PlayerPopushok.new()
	player.name = "PlayerPopushok"
	player.indoor_mode = false
	player.position = Vector2(118.0, 238.0)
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
	var mist := CPUParticles2D.new()
	mist.name = "WoodlandMist"
	mist.z_index = 14
	mist.position = Vector2(MAP_W * 0.5, MAP_H * 0.5)
	mist.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	mist.emission_rect_extents = Vector2(300.0, 200.0)
	mist.amount = 42
	mist.lifetime = 5.0
	mist.gravity = Vector2(5.5, -0.6)
	mist.initial_velocity_min = 3.0
	mist.initial_velocity_max = 8.0
	mist.spread = 22.0
	mist.scale_amount_min = 5.0
	mist.scale_amount_max = 11.0
	mist.color = Color(0.68, 0.72, 0.84, 0.24)
	SparkleFx.style(mist, "steam")
	mist.emitting = true
	add_child(mist)

	_fireflies = CPUParticles2D.new()
	_fireflies.z_index = 15
	_fireflies.position = Vector2(MAP_W * 0.5, MAP_H * 0.5)
	_fireflies.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_fireflies.emission_rect_extents = Vector2(260.0, 180.0)
	_fireflies.amount = 36
	_fireflies.lifetime = 3.2
	_fireflies.gravity = Vector2(0, -2.5)
	_fireflies.initial_velocity_min = 2.0
	_fireflies.initial_velocity_max = 5.5
	_fireflies.spread = 180.0
	_fireflies.scale_amount_min = 1.3
	_fireflies.scale_amount_max = 2.2
	_fireflies.color = Color(1.0, 0.86, 0.42, 0.94)
	SparkleFx.style(_fireflies, "orb")
	_fireflies.emitting = true
	add_child(_fireflies)


func ring_bramble_bell(p: Node, pos: Vector2) -> void:
	if p != null and p.has_method("play_interaction_emote"):
		p.play_interaction_emote("sing", 1.2, pos)
	FluffSystem.change_fluffiness(15)
	if not _shrine_rewarded:
		_shrine_rewarded = true
		FluffSystem.award_crown_milestone("bramble_shrine", 3)
	FluffSystem.mark_arc_flag("arc3_shrine_rung")
	AudioSystem.play_celebrate_chord()
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_BRAMBLE_SHRINE"))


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
	for r in _ripples:
		var n := r["node"] as Node2D
		if is_instance_valid(n):
			n.position.y = float(r["base_y"]) + sin(_clock * 1.9 + float(r["phase"])) * 3.5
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
	# Dense bramble canopy keeps the thicket shadowy and dim even during bright day
	var night_mix := 1.0 if TimeSystem.is_night() else (0.68 if (phase == "evening" or phase == "morning") else 0.56)
	var dusk_mix := 0.45 if TimeSystem.is_night() else (0.92 if (phase == "evening" or phase == "morning") else 0.76)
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
			var flicker := 0.94 + 0.06 * sin(_clock * 4.2 + float(i) * 1.9)
			var inten := pr.w * (flicker if _static_lights_flicker[i] else 1.0)
			pos_rad.append(Vector4(vpos.x, vpos.y, pr.z, inten))
			cols.append(_static_lights_col[i])
		elif i == stat_count and player != null and is_instance_valid(player):
			var p_vpos := (player.global_position - cam_center) + virtual_res * 0.5
			pos_rad.append(Vector4(p_vpos.x, p_vpos.y - 4.0, 56.0, 0.58))
			cols.append(Vector4(1.0, 0.88, 0.64, 1.0))
		else:
			pos_rad.append(Vector4.ZERO)
			cols.append(Vector4.ZERO)
	var active_count := stat_count + (1 if (player != null and is_instance_valid(player)) else 0)
	_light_mat.set_shader_parameter("u_light_count", active_count)
	_light_mat.set_shader_parameter("u_light_pos_rad", pos_rad)
	_light_mat.set_shader_parameter("u_light_col", cols)
