class_name CrystalShoreScene
extends Node2D

## Playable cozy lakeside area ("Хрустальный берег · Озеро Светлячков")
## reached east of Popuhovo via the interactive parallax flight transition.

const MAP_W := 640.0
const MAP_H := 440.0
const SHORE_X := 424.0
const MAX_LIGHTS := 32

var player: PlayerPopushok
var _cam: Camera2D
var _zoom_level: float = 2.6
var _ysort: Node2D
var _light_mat: ShaderMaterial
var _clock: float = 0.0
var _ui_locked: bool = false
var _crystal_rewarded: bool = false

var _static_lights_pr: Array[Vector4] = []
var _static_lights_col: Array[Vector4] = []
var _static_lights_flicker: Array[bool] = []
var _fireflies: CPUParticles2D
var _ripples: Array[Dictionary] = []


class TravelBackArch extends Node2D:
	func _ready() -> void:
		var spr := Sprite2D.new()
		spr.texture = load("res://assets/placeholder/glade_nest/village/landmark_crystal_arch.png")
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -28.0)
		add_child(spr)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 26.0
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


class SingingCrystals extends StaticBody2D:
	var owner_shore: CrystalShoreScene

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(36.0, 16.0)
		col.shape = sh
		col.position = Vector2(0.0, -6.0)
		add_child(col)

		# Pixel crystal cluster built cleanly with Polygon2D spires
		var base := Polygon2D.new()
		base.polygon = PackedVector2Array([
			Vector2(-20, 0), Vector2(-16, -8), Vector2(16, -8), Vector2(20, 0), Vector2(12, 4), Vector2(-12, 4)
		])
		base.color = Color(0.46, 0.50, 0.54, 1.0)
		add_child(base)

		var spires := [
			[Vector2(-12, -4), Vector2(-7, -28), Vector2(-1, -4), Color(0.44, 0.90, 0.96, 1.0)],
			[Vector2(-3, -4), Vector2(3, -36), Vector2(9, -4), Color(0.62, 0.96, 1.0, 1.0)],
			[Vector2(7, -3), Vector2(14, -22), Vector2(18, -3), Color(0.38, 0.82, 0.92, 1.0)],
		]
		for sp in spires:
			var poly := Polygon2D.new()
			poly.polygon = PackedVector2Array([sp[0], sp[1], sp[2]])
			poly.color = sp[3]
			add_child(poly)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 28.0
		acol.shape = ashape
		acol.position = Vector2(0.0, -8.0)
		area.add_child(acol)
		add_child(area)

	func get_prompt() -> String:
		return DataRegistry.loc("PROMPT_CRYSTAL_CHIME")

	func interact(p: Node) -> void:
		if owner_shore != null:
			owner_shore.chime_crystals(p, global_position)


func _ready() -> void:
	_build_ground_and_lake()
	_build_bounds()

	_ysort = Node2D.new()
	_ysort.y_sort_enabled = true
	add_child(_ysort)

	_spawn_shore_entities()
	_spawn_player()
	_build_particles()

	var overlay := get_tree().root.get_node_or_null("Main/LightingLayer/LightingOverlay") as ColorRect
	if overlay != null:
		_light_mat = overlay.material as ShaderMaterial

	EventBus.ui_modal_changed.connect(func(b: bool) -> void: _ui_locked = b)
	EventBus.zoom_delta_requested.connect(func(d: float) -> void: _apply_zoom(_zoom_level + d))
	EventBus.time_updated.connect(_on_time_updated)

	_on_time_updated(TimeSystem.hour_48, TimeSystem.get_phase(), TimeSystem.is_night())
	_update_lighting_shader()
	EventBus.toast_message.emit(DataRegistry.loc("ZONE_CRYSTAL_SHORE"))


func _exit_tree() -> void:
	EventBus.interact_prompt_changed.emit("")


func _build_ground_and_lake() -> void:
	# Lush shoreline meadow backdrop
	var meadow := Polygon2D.new()
	meadow.z_index = -30
	meadow.color = Color(0.28, 0.58, 0.25, 1.0)
	meadow.polygon = PackedVector2Array([
		Vector2(-320, -240), Vector2(MAP_W + 320, -240), Vector2(MAP_W + 320, MAP_H + 240), Vector2(-320, MAP_H + 240)
	])
	add_child(meadow)

	# Sunlit soft glade clearings
	for c in [
		[Vector2(190, 220), Vector2(150, 120), Color(0.36, 0.67, 0.30, 0.85)],
		[Vector2(340, 220), Vector2(96, 145), Color(0.76, 0.72, 0.50, 0.55)],  # Sandy shore edge
	]:
		var ell := Polygon2D.new()
		ell.z_index = -25
		ell.color = c[2]
		var pts := PackedVector2Array()
		var center: Vector2 = c[0]
		var rad: Vector2 = c[1]
		for i in range(28):
			var a := TAU * float(i) / 28.0
			pts.append(center + Vector2(cos(a) * rad.x, sin(a) * rad.y))
		ell.polygon = pts
		add_child(ell)

	# Crystal firefly lake on eastern side (x > SHORE_X)
	var lake := Polygon2D.new()
	lake.z_index = -20
	lake.color = Color(0.20, 0.56, 0.72, 1.0)
	var lpts := PackedVector2Array()
	for y in range(0, int(MAP_H) + 20, 20):
		var curve := sin(float(y) * 0.022) * 16.0
		lpts.append(Vector2(SHORE_X + curve, float(y)))
	lpts.append(Vector2(MAP_W + 240, MAP_H + 200))
	lpts.append(Vector2(MAP_W + 240, -200))
	lake.polygon = lpts
	add_child(lake)

	# Pale aqua shoreline foam highlight
	for y in range(16, int(MAP_H), 28):
		var cx := SHORE_X + sin(float(y) * 0.022) * 16.0 + 18.0
		var rip := Polygon2D.new()
		rip.z_index = -18
		rip.color = Color(0.74, 0.96, 1.0, 0.55)
		rip.polygon = PackedVector2Array([Vector2(-8, -1), Vector2(8, -1), Vector2(8, 1), Vector2(-8, 1)])
		rip.position = Vector2(cx + 26.0, float(y))
		add_child(rip)
		_ripples.append({"node": rip, "base_x": rip.position.x, "phase": float(y) * 0.07})

	# Cozy wooden pier jutting onto the crystal lake at y=220..248
	var pier := Polygon2D.new()
	pier.z_index = -15
	pier.color = Color(0.56, 0.36, 0.18, 1.0)
	pier.polygon = PackedVector2Array([
		Vector2(388, 218), Vector2(492, 218), Vector2(492, 250), Vector2(388, 250)
	])
	add_child(pier)
	for px in range(394, 490, 12):
		var seam := Polygon2D.new()
		seam.z_index = -14
		seam.color = Color(0.32, 0.18, 0.08, 0.75)
		seam.polygon = PackedVector2Array([Vector2(px, 218), Vector2(px + 2, 218), Vector2(px + 2, 250), Vector2(px, 250)])
		add_child(seam)

	# Lily pads floating on the crystal lake
	for lp in [Vector2(506, 148), Vector2(544, 184), Vector2(518, 304), Vector2(562, 344)]:
		var pad := Polygon2D.new()
		pad.z_index = -16
		pad.color = Color(0.30, 0.68, 0.34, 1.0)
		var ppts := PackedVector2Array()
		for i in range(12):
			var a := TAU * float(i) / 12.0
			ppts.append(Vector2(cos(a) * 9.0, sin(a) * 6.0))
		pad.polygon = ppts
		pad.position = lp
		add_child(pad)


func _build_bounds() -> void:
	var bounds := StaticBody2D.new()
	bounds.collision_layer = 1
	bounds.collision_mask = 0
	var rects := [
		Rect2(0, 0, MAP_W, 24),             # North forest rim
		Rect2(0, MAP_H - 24, MAP_W, 24),    # South rim
		Rect2(0, 0, 26, MAP_H),             # West rim
		Rect2(SHORE_X + 6, 0, 24, 216),     # North water shore (stop walk, allow pier at y=216..252)
		Rect2(SHORE_X + 6, 252, 24, MAP_H - 252),  # South water shore
		Rect2(492, 214, 24, 42),            # End of wooden pier
	]
	for r: Rect2 in rects:
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = r.size
		col.shape = sh
		col.position = r.position + r.size * 0.5
		bounds.add_child(col)
	add_child(bounds)


func _spawn_shore_entities() -> void:
	# Western Crystal Gate back to Popuhovo
	var arch := TravelBackArch.new()
	arch.position = Vector2(72.0, 238.0)
	_ysort.add_child(arch)
	_add_static_light(arch.position + Vector2(0, -24), 68.0, 0.9, Vector4(0.55, 0.94, 1.0, 1.0), true)

	# Singing Crystal cluster
	var crystals := SingingCrystals.new()
	crystals.owner_shore = self
	crystals.position = Vector2(318.0, 134.0)
	_ysort.add_child(crystals)
	_add_static_light(crystals.position + Vector2(0, -18), 86.0, 1.0, Vector4(0.52, 0.94, 1.0, 1.0), true)

	# Friendly NPC Mint Dreamer by the pier
	var mint := NpcPopushok.new()
	mint.name = "Npc_mint_shore"
	mint.species_id = "mint_popuh"
	mint.dialogue_id = "crystal_shore_mint"
	mint.position = Vector2(404.0, 236.0)
	_ysort.add_child(mint)
	if mint.visual != null:
		mint.visual.set_facing(-1.0)

	# Coastal Berry Bushes
	for b in [
		[Vector2(174, 140), "cloudberry"],
		[Vector2(226, 336), "blueberry"],
		[Vector2(310, 344), "strawberry"],
		[Vector2(146, 310), "lingonberry"],
	]:
		var bush := BerryBush.new()
		bush.item_id = b[1]
		bush.position = b[0]
		_ysort.add_child(bush)

	# Cozy lakeside WashTub
	var tub := WashTub.new()
	tub.position = Vector2(218.0, 128.0)
	_ysort.add_child(tub)
	_add_static_light(tub.position + Vector2(0, -12), 40.0, 0.65, Vector4(0.60, 0.92, 1.0, 1.0))

	# Border birch/pine trees framing the shore glade
	var tree_tex_birch := load("res://assets/placeholder/glade_nest/tree_birch_tall.png") as Texture2D
	var tree_tex_pine := load("res://assets/placeholder/glade_nest/tree_scots_pine.png") as Texture2D
	for tp in [
		[Vector2(118, 72), tree_tex_birch],
		[Vector2(268, 66), tree_tex_pine],
		[Vector2(376, 78), tree_tex_birch],
		[Vector2(102, 392), tree_tex_pine],
		[Vector2(368, 396), tree_tex_birch],
	]:
		if tp[1] == null:
			continue
		var tnode := StaticBody2D.new()
		tnode.position = tp[0]
		tnode.collision_layer = 1
		tnode.collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = 8.0
		col.shape = sh
		col.position = Vector2(0.0, -4.0)
		tnode.add_child(col)
		var spr := Sprite2D.new()
		spr.texture = tp[1]
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -float(spr.texture.get_height()) * 0.45)
		tnode.add_child(spr)
		_ysort.add_child(tnode)


func _spawn_player() -> void:
	player = PlayerPopushok.new()
	player.name = "PlayerPopushok"
	player.indoor_mode = false
	player.position = Vector2(114.0, 240.0)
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


func _build_particles() -> void:
	_fireflies = CPUParticles2D.new()
	_fireflies.z_index = 15
	_fireflies.position = Vector2(460.0, 220.0)
	_fireflies.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_fireflies.emission_rect_extents = Vector2(180.0, 170.0)
	_fireflies.amount = 28
	_fireflies.lifetime = 3.2
	_fireflies.gravity = Vector2(0, -2.5)
	_fireflies.initial_velocity_min = 2.0
	_fireflies.initial_velocity_max = 5.0
	_fireflies.spread = 180.0
	_fireflies.scale_amount_min = 1.4
	_fireflies.scale_amount_max = 2.2
	_fireflies.color = Color(0.68, 0.98, 1.0, 0.92)
	_fireflies.emitting = true
	add_child(_fireflies)


func chime_crystals(p: Node, pos: Vector2) -> void:
	if p != null and p.has_method("play_interaction_emote"):
		p.play_interaction_emote("sing", 1.2, pos)
	FluffSystem.change_fluffiness(15)
	if not _crystal_rewarded:
		_crystal_rewarded = true
		FluffSystem.add_crown_progress(5)
	AudioSystem.play_celebrate_chord()
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_CRYSTAL_CHIME"))


func _apply_zoom(z: float) -> void:
	_zoom_level = clampf(z, 1.8, 3.6)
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
			n.position.x = float(r["base_x"]) + sin(_clock * 1.8 + float(r["phase"])) * 4.0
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
	var night_mix := 1.0 if TimeSystem.is_night() else 0.0
	var dusk_mix := 0.85 if phase == "evening" else (0.35 if phase == "morning" else 0.0)
	var vp_size := get_viewport_rect().size
	var virtual_res := vp_size / _zoom_level
	_light_mat.set_shader_parameter("u_virtual_res", virtual_res)
	_light_mat.set_shader_parameter("u_night_mix", night_mix)
	_light_mat.set_shader_parameter("u_dusk_mix", dusk_mix)
	_light_mat.set_shader_parameter("u_wipe_progress", 0.0)

	var cam_center := _cam.get_screen_center_position()
	var active_count := mini(_static_lights_pr.size(), MAX_LIGHTS)
	var pos_rad: Array[Vector4] = []
	var cols: Array[Vector4] = []
	for i in range(MAX_LIGHTS):
		if i < active_count:
			var pr: Vector4 = _static_lights_pr[i]
			var vpos := (Vector2(pr.x, pr.y) - cam_center) + virtual_res * 0.5
			var flicker := 0.94 + 0.06 * sin(_clock * 4.2 + float(i) * 1.9)
			var inten := pr.w * (flicker if _static_lights_flicker[i] else 1.0)
			pos_rad.append(Vector4(vpos.x, vpos.y, pr.z, inten))
			cols.append(_static_lights_col[i])
		else:
			pos_rad.append(Vector4.ZERO)
			cols.append(Vector4.ZERO)
	_light_mat.set_shader_parameter("u_light_count", active_count)
	_light_mat.set_shader_parameter("u_light_pos_rad", pos_rad)
	_light_mat.set_shader_parameter("u_light_col", cols)
