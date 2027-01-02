class_name MagicMarshesScene
extends Node2D

## Playable misty bog sanctuary ("Волшебные болота · Огоньки Морошки")
## unlocked in Chapter IV after completing the Bramble Thicket story arc.

const MAP_W := 640.0
const MAP_H := 440.0
const CHANNEL_X := 358.0
const CHANNEL_W := 68.0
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
var _heart_rewarded: bool = false

var _static_lights_pr: Array[Vector4] = []
var _static_lights_col: Array[Vector4] = []
var _static_lights_flicker: Array[bool] = []
var _wisps: CPUParticles2D
var _ripples: Array[Dictionary] = []
var _shadow_entries: Array[Vector3] = []
var _shrine: MarshHeartShrine
var _edge_hint_panel: PanelContainer
var _edge_hint_label: Label


class MarshShadowLayer extends Node2D:
	var entries: Array[Vector3] = []

	func _draw() -> void:
		var col := Color(0.05, 0.14, 0.10, 0.30)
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
		var arch_tex: Texture2D = load(VILLAGE_DIR + "landmark_marsh_arch.png") as Texture2D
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
			psh.size = Vector2(14.0, 12.0)
			pcol.shape = psh
			pcol.position = Vector2(px, -6.0)
			pillars.add_child(pcol)
		add_child(pillars)

		var wisps := CPUParticles2D.new()
		wisps.position = Vector2(0.0, -30.0)
		wisps.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		wisps.emission_sphere_radius = 20.0
		wisps.amount = 8
		wisps.lifetime = 2.0
		wisps.gravity = Vector2(0.0, -5.0)
		wisps.scale_amount_min = 1.0
		wisps.scale_amount_max = 1.6
		wisps.color = Color(0.54, 0.98, 0.86, 0.88)
		SparkleFx.style(wisps, "orb")
		wisps.emitting = true
		add_child(wisps)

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


class MarshHeartShrine extends StaticBody2D:
	var owner_marsh: MagicMarshesScene
	var _beacon: QuestBeacon

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(42.0, 18.0)
		col.shape = sh
		col.position = Vector2(0.0, -6.0)
		add_child(col)

		var spr := Sprite2D.new()
		spr.texture = load(VILLAGE_DIR + "prop_marsh_heart.png")
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -28.0)
		add_child(spr)

		var glints := CPUParticles2D.new()
		glints.position = Vector2(0.0, -28.0)
		glints.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		glints.emission_sphere_radius = 24.0
		glints.amount = 14
		glints.lifetime = 2.2
		glints.gravity = Vector2(0.0, -5.5)
		glints.initial_velocity_min = 2.0
		glints.initial_velocity_max = 6.5
		glints.scale_amount_min = 1.2
		glints.scale_amount_max = 2.0
		glints.color = Color(0.62, 1.0, 0.84, 0.94)
		SparkleFx.style(glints, "sparkle")
		glints.emitting = true
		add_child(glints)

		_beacon = QuestBeacon.new()
		_beacon.label_text = "Сердце Ивы [E]"
		_beacon.hide_when_flag = "arc4_willow_lit"
		add_child(_beacon)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 44.0
		acol.shape = ashape
		acol.position = Vector2(0.0, -6.0)
		area.add_child(acol)
		add_child(area)

	func get_prompt() -> String:
		return DataRegistry.loc("PROMPT_MARSH_HEART")

	func interact(p: Node) -> void:
		if owner_marsh != null:
			owner_marsh.light_marsh_heart(p, global_position)
		if _beacon != null:
			_beacon.sync_visibility()


class MarshDweller extends StaticBody2D:
	var species_id: String = "bog_trepuh"
	var dialogue_id: String = "marsh_trepuh_wisps"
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
		ashape.radius = 14.0
		acol.shape = ashape
		area.add_child(acol)
		add_child(area)

		_pause_timer = 0.9 + fmod(_home_pos.x * 0.11 + _home_pos.y * 0.09, 2.0)
		if FluffSystem.is_wild_popushok_groomed(species_id):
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
		if not FluffSystem.is_wild_popushok_groomed(species_id) and not FluffSystem.get_owned_care_items().is_empty():
			return DataRegistry.loc("PROMPT_TALK_OR_CARE")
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
		var dlg_id := (dialogue_id + "_clean") if FluffSystem.is_wild_popushok_groomed(species_id) else dialogue_id
		EventBus.dialogue_requested.emit(dlg_id, self)

	func _on_wild_groomed(sp_id: String, _care_item_id: String) -> void:
		if sp_id != species_id:
			return
		if visual != null:
			visual.set_groomed_clean(true)
			visual.play_action("groom", 1.35)
			visual.trigger_puff("Пиии-мух! ✦")

	func _on_world_puff(origin: Vector2, _src_species: String) -> void:
		if global_position.distance_to(origin) <= 96.0:
			await get_tree().create_timer(randf_range(0.14, 0.28)).timeout
			if not is_instance_valid(self) or visual == null:
				return
			var cfg := DataRegistry.get_popushok(species_id)
			var keys: Array = cfg.get("chirp_keys", ["CHIRP_MUKH"])
			var phrase := DataRegistry.loc(str(keys[randi() % keys.size()]))
			visual.trigger_puff(phrase)
			AudioSystem.play_chirp(species_id)


func _ready() -> void:
	_build_ground_and_waters()
	_build_bounds()

	_ysort = Node2D.new()
	_ysort.y_sort_enabled = true
	add_child(_ysort)

	_spawn_marsh_entities()
	_finalize_shadows()
	_spawn_player()
	_build_particles()
	_build_edge_hint_hud()

	var overlay := get_tree().root.get_node_or_null("Main/LightingLayer/LightingOverlay") as ColorRect
	if overlay != null:
		_light_mat = overlay.material as ShaderMaterial

	EventBus.ui_modal_changed.connect(_on_ui_modal_changed)
	EventBus.zoom_delta_requested.connect(_on_zoom_delta_requested)
	EventBus.time_updated.connect(_on_time_updated)

	_on_time_updated(TimeSystem.hour_48, TimeSystem.get_phase(), TimeSystem.is_night())
	_update_lighting_shader()
	FluffSystem.mark_arc_flag("arc4_visited")
	EventBus.toast_message.emit(DataRegistry.loc("ZONE_MAGIC_MARSHES"))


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
	meadow.modulate = Color(0.74, 0.88, 0.84, 1.0)
	meadow.z_index = -30
	for y in range(-6, 34):
		for x in range(-8, 48):
			meadow.set_cell(Vector2i(x, y), 0, Vector2i(posmod(x, 6), posmod(y, 6)))
	add_child(meadow)

	var overlay_spr := Sprite2D.new()
	overlay_spr.name = "MagicMarshesOverlay"
	overlay_spr.texture = load(GLADE_DIR + "magic_marshes_overlay.png")
	overlay_spr.centered = false
	overlay_spr.z_index = -20
	overlay_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(overlay_spr)

	var boardwalk_tex: Texture2D = load(VILLAGE_DIR + "prop_marsh_boardwalk.png") as Texture2D
	var boardwalk_spr := Sprite2D.new()
	boardwalk_spr.name = "MarshBoardwalk"
	boardwalk_spr.texture = boardwalk_tex
	boardwalk_spr.centered = false
	boardwalk_spr.position = Vector2(328.0, 208.0)
	boardwalk_spr.z_index = -17
	boardwalk_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(boardwalk_spr)

	# Foreground south wooden guardrail slice (bottom ~27% of 128x48) so player walks behind front railing
	if boardwalk_tex != null:
		var bw_rail := Sprite2D.new()
		bw_rail.name = "MarshBoardwalkFrontRailOverlay"
		bw_rail.texture = boardwalk_tex
		bw_rail.centered = false
		bw_rail.region_enabled = true
		bw_rail.region_rect = Rect2(0.0, 35.0, float(boardwalk_tex.get_width()), float(boardwalk_tex.get_height()) - 35.0)
		bw_rail.position = Vector2(328.0, 208.0 + 35.0)
		bw_rail.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bw_rail.z_as_relative = false
		bw_rail.z_index = 8
		add_child(bw_rail)

	for rx_y in [
		Vector2(378.0, 66.0), Vector2(384.0, 128.0), Vector2(394.0, 184.0),
		Vector2(396.0, 294.0), Vector2(404.0, 352.0), Vector2(106.0, 92.0), Vector2(548.0, 368.0),
	]:
		var rip := Polygon2D.new()
		rip.z_index = -16
		rip.color = Color(0.56, 0.98, 0.88, 0.48)
		rip.polygon = PackedVector2Array([Vector2(-4, -0.5), Vector2(4, -0.5), Vector2(4, 0.5), Vector2(-4, 0.5)])
		rip.position = rx_y
		add_child(rip)
		_ripples.append({"node": rip, "base_x": rx_y.x, "phase": rx_y.y * 0.09})


func _finalize_shadows() -> void:
	var sh := MarshShadowLayer.new()
	sh.name = "MarshShadowLayer"
	sh.z_index = -18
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

	var marsh_bounds := StaticBody2D.new()
	marsh_bounds.name = "WalkMarshBounds"
	marsh_bounds.collision_layer = 1
	marsh_bounds.collision_mask = 0
	var water_rects := [
		Rect2(CHANNEL_X, 0.0, CHANNEL_W, 208.0),
		Rect2(CHANNEL_X, 250.0, CHANNEL_W, MAP_H - 250.0),
	]
	for r: Rect2 in water_rects:
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = r.size
		col.shape = sh
		col.position = r.position + r.size * 0.5
		marsh_bounds.add_child(col)
	add_child(marsh_bounds)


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


func _spawn_marsh_entities() -> void:
	# Western Marsh Arch back to Popuhovo
	var arch := TravelBackArch.new()
	arch.position = Vector2(68.0, 232.0)
	_ysort.add_child(arch)
	_shadow_entries.append(Vector3(arch.position.x, arch.position.y + 1.0, 28.0))
	_add_static_light(arch.position + Vector2(0, -28), 96.0, 1.0, Vector4(0.56, 0.98, 0.86, 1.0), true)

	# Ancient Bog Willow-Heart Shrine
	var shrine := MarshHeartShrine.new()
	shrine.owner_marsh = self
	shrine.position = Vector2(524.0, 224.0)
	_shrine = shrine
	_ysort.add_child(shrine)
	_shadow_entries.append(Vector3(shrine.position.x, shrine.position.y + 2.0, 26.0))
	_add_static_light(shrine.position + Vector2(0, -28), 124.0, 1.0, Vector4(0.58, 1.0, 0.84, 1.0), true)

	# Marsh Keeper & Bog Trepuhs
	var keeper := NpcPopushok.new()
	keeper.name = "Npc_marsh_keeper"
	keeper.species_id = "marsh_popuh"
	keeper.dialogue_id = "marsh_keeper_greet"
	keeper.position = Vector2(476.0, 272.0)
	_ysort.add_child(keeper)
	if keeper.visual != null:
		keeper.visual.set_facing(1.0)
	var marsh_beacon := QuestBeacon.new()
	marsh_beacon.label_text = "Свидетель [E]"
	marsh_beacon.base_y = -40.0
	marsh_beacon.hide_when_flag = "witness_marsh_done"
	marsh_beacon.fill_color = Color(0.62, 1.0, 0.84, 0.96)
	marsh_beacon.glow_color = Color(1.0, 0.88, 0.44, 0.48)
	marsh_beacon.label_color = Color(0.86, 1.0, 0.90)
	keeper.add_child(marsh_beacon)

	# Swamp Master's Mossy Hut & Wash Tub porch on the dry west bank above the bridge
	var swamp_hut_pos := Vector2(278.0, 158.0)
	_spawn_static_prop("res://assets/original/buildings/swamp_master_hut.png", swamp_hut_pos, 34.0, 16.0, 0.96, 0.92)
	_add_static_light(swamp_hut_pos + Vector2(0.0, -28.0), 118.0, 1.0, Vector4(1.0, 0.84, 0.48, 1.0), true)

	var swamp_master := SwampMasterNpc.new()
	swamp_master.name = "Npc_swamp_master"
	swamp_master.position = Vector2(288.0, 192.0)
	_ysort.add_child(swamp_master)
	_add_static_light(swamp_master.position + Vector2(0.0, -40.0), 68.0, 0.84, Vector4(0.68, 1.0, 0.78, 1.0), true)

	for mspec in [
		["BogTrepuh_wisps", "bog_trepuh", "marsh_trepuh_wisps", Vector2(188.0, 184.0), 14.0, 1.0],
		["BogTrepuh_berry", "bog_berry_trepuh", "marsh_trepuh_berry", Vector2(242.0, 318.0), 16.0, -1.0],
	]:
		var bog := MarshDweller.new()
		bog.name = str(mspec[0])
		bog.species_id = str(mspec[1])
		bog.dialogue_id = str(mspec[2])
		bog.position = mspec[3]
		bog.wander_radius = float(mspec[4])
		bog.initial_facing = float(mspec[5])
		_ysort.add_child(bog)

	# WashTub & Bog Lanterns
	for mpos: Vector2 in [Vector2(236.0, 268.0), Vector2(548.0, 312.0)]:
		var moss := SoftMossBed.new()
		moss.position = mpos
		_ysort.add_child(moss)

	var tub := WashTub.new()
	tub.position = Vector2(168.0, 286.0)
	_ysort.add_child(tub)
	_shadow_entries.append(Vector3(tub.position.x, tub.position.y + 1.0, 18.0))
	_add_static_light(tub.position + Vector2(0, -12), 56.0, 0.78, Vector4(0.62, 0.98, 0.94, 1.0))

	for lpos in [Vector2(112.0, 204.0), Vector2(322.0, 204.0), Vector2(464.0, 204.0)]:
		_spawn_static_prop(VILLAGE_DIR + "lantern_post.png", lpos, 6.0, 9.0, 0.90)
		_add_static_light(lpos + Vector2(0.0, -26.0), 94.0, 1.0, Vector4(0.98, 0.88, 0.50, 1.0), true)
	_add_static_light(Vector2(452.0, 214.0), 78.0, 0.95, Vector4(0.76, 1.0, 0.78, 1.0), true)

	# Marsh Campfire
	var camp_pos := Vector2(268.0, 246.0)
	_spawn_static_prop(VILLAGE_DIR + "village_campfire.png", camp_pos, 10.0, 14.0, 0.86)
	_add_static_light(camp_pos + Vector2(0.0, -10.0), 108.0, 1.0, Vector4(1.0, 0.76, 0.36, 1.0), true)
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
	embers.color = Color(1.0, 0.78, 0.32, 0.9)
	SparkleFx.style(embers, "ember")
	embers.emitting = true
	add_child(embers)

	# Harvestable Bog Berry Bushes (Cloudberry, Cranberry, Blueberry)
	for b in [
		[Vector2(226, 122), "cloudberry"],
		[Vector2(576, 138), "cloudberry"],
		[Vector2(294, 336), "cranberry"],
		[Vector2(514, 314), "cranberry"],
		[Vector2(174, 148), "blueberry"],
	]:
		var bush := BerryBush.new()
		bush.item_id = b[1]
		bush.position = b[0]
		_ysort.add_child(bush)
		_shadow_entries.append(Vector3(bush.position.x, bush.position.y + 1.0, 13.0))

	# Harvestable Bog reeds, glowing mushrooms, mint, ferns, mossy rocks
	for rpos in [Vector2(136, 134), Vector2(336, 132), Vector2(448, 304)]:
		var fn_c := ForageNode.new()
		fn_c.item_id = "bog_cotton"
		fn_c.position = rpos
		_ysort.add_child(fn_c)
		_shadow_entries.append(Vector3(rpos.x, rpos.y + 1.0, 11.0))
	for mp in [Vector2(224, 198), Vector2(458, 326)]:
		var fn_m := ForageNode.new()
		fn_m.item_id = "bog_mushroom"
		fn_m.position = mp
		_ysort.add_child(fn_m)
		_shadow_entries.append(Vector3(mp.x, mp.y + 1.0, 10.0))
		_add_static_light(mp + Vector2(0.0, -8.0), 46.0, 0.72, Vector4(0.52, 0.98, 0.88, 1.0), true)
	var fn_mint := ForageNode.new()
	fn_mint.item_id = "mint"
	fn_mint.position = Vector2(174, 244)
	_ysort.add_child(fn_mint)
	_shadow_entries.append(Vector3(174.0, 245.0, 10.0))
	for fp in [Vector2(142, 266), Vector2(332, 286), Vector2(564, 186)]:
		_spawn_static_prop(BUSH_DIR + "bush_giant_fern.png", fp, 0.0, 10.0, 0.85)
	_spawn_static_prop(GLADE_DIR + "mossy_boulder.png", Vector2(218, 170), 10.0, 12.0, 0.85)
	_spawn_static_prop(GLADE_DIR + "mossy_boulder.png", Vector2(454, 174), 10.0, 12.0, 0.85)

	# Perimeter weeping willows & ancient pines
	var tree_specs := [
		["tree_willow_mossy.png", Vector2(84, 72), 0.58],
		["tree_pine_ancient.png", Vector2(224, 68), 0.56],
		["tree_willow_mossy.png", Vector2(486, 74), 0.60],
		["tree_pine_ancient.png", Vector2(588, 76), 0.58],
		["tree_willow_mossy.png", Vector2(34, 358), 0.58],
		["tree_pine_ancient.png", Vector2(132, 434), 0.56],
		["tree_willow_mossy.png", Vector2(586, 336), 0.58],
	]
	for ts in tree_specs:
		var sc: float = float(ts[2])
		_spawn_static_prop(GLADE_DIR + str(ts[0]), ts[1], 9.0 * sc, 28.0 * sc, 0.90, sc, Color(0.84, 0.94, 0.90, 1.0))


func _spawn_player() -> void:
	player = PlayerPopushok.new()
	player.name = "PlayerPopushok"
	player.indoor_mode = false
	player.position = Vector2(114.0, 232.0)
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
	mist.name = "MarshMist"
	mist.z_index = 14
	mist.position = Vector2(MAP_W * 0.5, MAP_H * 0.5)
	mist.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	mist.emission_rect_extents = Vector2(300.0, 200.0)
	mist.amount = 46
	mist.lifetime = 5.4
	mist.gravity = Vector2(4.5, -0.5)
	mist.initial_velocity_min = 2.5
	mist.initial_velocity_max = 7.0
	mist.spread = 20.0
	mist.scale_amount_min = 6.0
	mist.scale_amount_max = 12.0
	mist.color = Color(0.64, 0.92, 0.84, 0.22)
	SparkleFx.style(mist, "steam")
	mist.emitting = true
	add_child(mist)

	_wisps = CPUParticles2D.new()
	_wisps.name = "WillOWisps"
	_wisps.z_index = 15
	_wisps.position = Vector2(MAP_W * 0.5, MAP_H * 0.5)
	_wisps.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_wisps.emission_rect_extents = Vector2(280.0, 185.0)
	_wisps.amount = 38
	_wisps.lifetime = 3.4
	_wisps.gravity = Vector2(0, -3.0)
	_wisps.initial_velocity_min = 2.0
	_wisps.initial_velocity_max = 5.5
	_wisps.spread = 180.0
	_wisps.scale_amount_min = 1.4
	_wisps.scale_amount_max = 2.4
	_wisps.color = Color(0.62, 1.0, 0.84, 0.94)
	SparkleFx.style(_wisps, "orb")
	_wisps.emitting = true
	add_child(_wisps)


func light_marsh_heart(p: Node, pos: Vector2) -> void:
	if p != null and p.has_method("play_interaction_emote"):
		p.play_interaction_emote("sing", 1.2, pos)
	FluffSystem.change_fluffiness(20)
	if not _heart_rewarded:
		_heart_rewarded = true
		FluffSystem.award_crown_milestone("marsh_heart", 4)
	FluffSystem.mark_arc_flag("arc4_willow_lit")
	var burst := CPUParticles2D.new()
	burst.position = pos + Vector2(0.0, -28.0)
	burst.z_index = 20
	burst.one_shot = true
	burst.explosiveness = 0.85
	burst.amount = 24
	burst.lifetime = 1.2
	burst.gravity = Vector2(0.0, -14.0)
	burst.initial_velocity_min = 18.0
	burst.initial_velocity_max = 42.0
	burst.spread = 180.0
	burst.scale_amount_min = 1.5
	burst.scale_amount_max = 2.6
	burst.color = Color(0.66, 1.0, 0.86, 0.96)
	SparkleFx.style(burst, "star")
	add_child(burst)
	burst.emitting = true
	AudioSystem.play_celebrate_chord()
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_MARSH_HEART"))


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


func _build_edge_hint_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "MarshObjectiveHintLayer"
	layer.layer = 6
	add_child(layer)

	_edge_hint_panel = PanelContainer.new()
	_edge_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_edge_hint_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.20, 0.14, 0.90)
	sb.border_color = Color(0.56, 0.96, 0.78, 0.92)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	_edge_hint_panel.add_theme_stylebox_override("panel", sb)
	_edge_hint_panel.visible = false
	layer.add_child(_edge_hint_panel)

	_edge_hint_label = PopuhovoTheme.make_label("Хранитель и Сердце Ивы за мостиком →", 13, Color(0.88, 1.0, 0.90), HORIZONTAL_ALIGNMENT_RIGHT, true)
	_edge_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_edge_hint_panel.add_child(_edge_hint_label)


func _update_edge_hint() -> void:
	if _edge_hint_panel == null or _shrine == null or _cam == null:
		return
	var dialogue_busy := player != null and player.dialogue_open
	if _ui_locked or dialogue_busy or FluffSystem.has_arc_flag("arc4_willow_lit"):
		_edge_hint_panel.visible = false
		return
	var vp_size := get_viewport_rect().size
	var cam_center := _cam.get_screen_center_position()
	var shrine_screen_x := (_shrine.global_position.x - cam_center.x) * _zoom_level + vp_size.x * 0.5
	if shrine_screen_x <= vp_size.x - 36.0:
		_edge_hint_panel.visible = false
		return
	if _edge_hint_label != null:
		_edge_hint_label.text = (
			"Сердце Ивы за мостиком →"
			if FluffSystem.has_arc_flag("arc4_keeper_talked")
			else "Хранитель и Сердце Ивы за мостиком →"
		)
	_edge_hint_panel.reset_size()
	var pw := _edge_hint_panel.size.x
	var ph := _edge_hint_panel.size.y
	var bob_x := sin(_clock * 3.2) * 3.5
	_edge_hint_panel.position = Vector2(vp_size.x - pw - 14.0 + bob_x, vp_size.y * 0.5 - ph * 0.5)
	_edge_hint_panel.visible = true


func _process(delta: float) -> void:
	_clock += delta
	for r in _ripples:
		var n := r["node"] as Node2D
		if is_instance_valid(n):
			n.position.x = float(r["base_x"]) + sin(_clock * 1.7 + float(r["phase"])) * 3.5
	_update_edge_hint()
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
	var night_mix := 0.94 if TimeSystem.is_night() else (0.60 if (phase == "evening" or phase == "morning") else 0.48)
	var dusk_mix := 0.42 if TimeSystem.is_night() else (0.86 if (phase == "evening" or phase == "morning") else 0.65)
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
			pos_rad.append(Vector4(p_vpos.x, p_vpos.y - 4.0, 60.0, 0.62))
			cols.append(Vector4(0.86, 1.0, 0.88, 1.0))
		else:
			pos_rad.append(Vector4.ZERO)
			cols.append(Vector4.ZERO)
	var active_count := stat_count + (1 if (player != null and is_instance_valid(player)) else 0)
	_light_mat.set_shader_parameter("u_light_count", active_count)
	_light_mat.set_shader_parameter("u_light_pos_rad", pos_rad)
	_light_mat.set_shader_parameter("u_light_col", cols)
