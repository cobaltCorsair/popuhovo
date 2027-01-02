class_name CrystalShoreScene
extends Node2D

## Playable cozy lakeside area ("Хрустальный берег · Озеро Светлячков")
## reached east of Popuhovo via the interactive parallax flight transition.

const MAP_W := 640.0
const MAP_H := 440.0
const SHORE_X := 424.0
const MAX_LIGHTS := 32

const GLADE_DIR := "res://assets/placeholder/glade_nest/"
const VILLAGE_DIR := "res://assets/placeholder/glade_nest/village/"
const TEX_FISHING_SIGNPOST: Texture2D = preload("res://assets/original/ui/fishing_signpost.png")
const TEX_ENERGY_BUBBLE: Texture2D = preload("res://assets/original/icons/icon_energy_bubble.png")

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
var _shadow_entries: Array[Vector3] = []


class ShoreShadowLayer extends Node2D:
	var entries: Array[Vector3] = []

	func _draw() -> void:
		var col := Color(0.07, 0.16, 0.08, 0.28)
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
		var arch_tex: Texture2D = load(VILLAGE_DIR + "landmark_crystal_arch.png") as Texture2D
		var spr := Sprite2D.new()
		spr.texture = arch_tex
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -32.0)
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
			header.position = Vector2(-tw * 0.5, -32.0 - th * 0.5)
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


class SingingCrystals extends StaticBody2D:
	var owner_shore: CrystalShoreScene
	var _beacon: QuestBeacon

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(40.0, 16.0)
		col.shape = sh
		col.position = Vector2(0.0, -6.0)
		add_child(col)

		var spr := Sprite2D.new()
		spr.texture = load(VILLAGE_DIR + "prop_singing_crystals.png")
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -24.0)
		add_child(spr)

		var glints := CPUParticles2D.new()
		glints.position = Vector2(0.0, -24.0)
		glints.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		glints.emission_sphere_radius = 22.0
		glints.amount = 10
		glints.lifetime = 2.0
		glints.gravity = Vector2(0.0, -5.0)
		glints.initial_velocity_min = 2.0
		glints.initial_velocity_max = 6.0
		glints.scale_amount_min = 1.1
		glints.scale_amount_max = 1.8
		glints.color = Color(0.70, 0.98, 1.0, 0.90)
		SparkleFx.style(glints, "star")
		glints.emitting = true
		add_child(glints)

		_beacon = QuestBeacon.new()
		_beacon.label_text = "Поющие кристаллы [E]"
		_beacon.base_y = -62.0
		_beacon.hide_when_flag = "arc2_crystal_chimed"
		_beacon.fill_color = Color(0.68, 0.96, 1.0, 0.96)
		_beacon.glow_color = Color(0.54, 0.92, 1.0, 0.42)
		_beacon.label_color = Color(0.86, 0.98, 1.0)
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
		return DataRegistry.loc("PROMPT_CRYSTAL_CHIME")

	func interact(p: Node) -> void:
		if owner_shore != null:
			owner_shore.chime_crystals(p, global_position)
		if _beacon != null:
			_beacon.sync_visibility()


class CrystalRippleVisual extends Node2D:
	var clock: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = -1

	func _draw_ellipse_ring(rx: float, col: Color, width: float) -> void:
		var ry: float = rx * 0.44
		var pts := PackedVector2Array()
		for i in range(21):
			var a: float = TAU * float(i) / 20.0
			pts.append(Vector2(cos(a) * rx, sin(a) * ry))
		draw_polyline(pts, col, width, true)

	func _draw() -> void:
		for i in range(2):
			var t: float = fmod(clock * 0.58 + float(i) * 0.5, 1.0)
			var rx: float = 4.0 + t * 15.0
			var a: float = (1.0 - t) * 0.72
			var c: Color = Color(0.68, 0.96, 1.0, a) if i == 0 else Color(0.98, 0.80, 0.96, a * 0.85)
			_draw_ellipse_ring(rx, c, 1.4)
		var s1: float = 0.40 + 0.50 * (0.5 + 0.5 * sin(clock * 4.8))
		var s2: float = 0.40 + 0.50 * (0.5 + 0.5 * sin(clock * 3.7 + 1.8))
		draw_rect(Rect2(floorf(sin(clock * 2.0) * 6.0 - 1.0), -3.0, 3.0, 2.0), Color(0.88, 0.99, 1.0, s1))
		draw_rect(Rect2(floorf(cos(clock * 1.6) * 5.0 + 4.0), 4.0, 2.0, 2.0), Color(1.0, 0.86, 0.96, s2))


class PierFishingSpot extends Node2D:
	var owner_shore: CrystalShoreScene
	var _ripples: CrystalRippleVisual
	var _clock: float = 0.0

	func _ready() -> void:
		_ripples = CrystalRippleVisual.new()
		_ripples.position = Vector2(30.0, 2.0)
		add_child(_ripples)

		var spr := Sprite2D.new()
		spr.texture = TEX_FISHING_SIGNPOST
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -14.0)
		add_child(spr)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		area.input_pickable = true
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 28.0
		acol.shape = ashape
		acol.position = Vector2(-4.0, -4.0)
		area.add_child(acol)
		area.input_event.connect(_on_area_input_event)
		add_child(area)

	func _on_area_input_event(_vp: Node, event: InputEvent, _shape_idx: int) -> void:
		if owner_shore != null and owner_shore._ui_locked:
			return
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				get_viewport().set_input_as_handled()
				interact(owner_shore.player if owner_shore != null else null)

	func _process(delta: float) -> void:
		_clock += delta
		if _ripples != null:
			_ripples.clock = _clock
			_ripples.queue_redraw()

	func get_prompt() -> String:
		return "[E] Порыбачить с Хрустального пирса"

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("peek", 0.65, global_position)
		AudioSystem.play_wash_splash()
		EventBus.minigame_requested.emit("water_fishing_shore")


class EnergyBubbleDiveInteractable extends Node2D:
	var owner_shore: CrystalShoreScene
	var _bubble_spr: Sprite2D
	var _ripples: CrystalRippleVisual
	var _burst: CPUParticles2D
	var _clock: float = 0.0
	var _diving: bool = false

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _ready() -> void:
		_ripples = CrystalRippleVisual.new()
		_ripples.position = Vector2(0.0, 2.0)
		add_child(_ripples)

		_bubble_spr = Sprite2D.new()
		_bubble_spr.texture = TEX_ENERGY_BUBBLE
		_bubble_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_bubble_spr.scale = Vector2(1.35, 1.35)
		_bubble_spr.position = Vector2(0.0, -20.0)
		_bubble_spr.modulate = Color(1.0, 1.0, 1.0, 0.92)
		add_child(_bubble_spr)

		var mini_bubbles := CPUParticles2D.new()
		mini_bubbles.position = Vector2(0.0, -10.0)
		mini_bubbles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		mini_bubbles.emission_sphere_radius = 16.0
		mini_bubbles.amount = 14
		mini_bubbles.lifetime = 2.0
		mini_bubbles.gravity = Vector2(0.0, -12.0)
		mini_bubbles.initial_velocity_min = 2.0
		mini_bubbles.initial_velocity_max = 7.0
		mini_bubbles.spread = 180.0
		mini_bubbles.scale_amount_min = 1.1
		mini_bubbles.scale_amount_max = 2.2
		SparkleFx.style(mini_bubbles, "orb")
		var grad := Gradient.new()
		grad.set_color(0, Color(0.70, 0.98, 1.0, 0.92))
		grad.add_point(0.55, Color(0.92, 0.80, 1.0, 0.78))
		grad.set_color(grad.get_point_count() - 1, Color(0.76, 0.98, 1.0, 0.0))
		mini_bubbles.color_ramp = grad
		mini_bubbles.emitting = true
		add_child(mini_bubbles)

		_burst = CPUParticles2D.new()
		_burst.position = Vector2(0.0, -18.0)
		_burst.one_shot = true
		_burst.emitting = false
		_burst.explosiveness = 0.90
		_burst.amount = 24
		_burst.lifetime = 0.95
		_burst.gravity = Vector2(0.0, -16.0)
		_burst.initial_velocity_min = 16.0
		_burst.initial_velocity_max = 42.0
		_burst.spread = 180.0
		_burst.scale_amount_min = 1.4
		_burst.scale_amount_max = 2.8
		_burst.color = Color(0.72, 0.98, 1.0, 0.95)
		SparkleFx.style(_burst, "star")
		add_child(_burst)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		area.input_pickable = true
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 30.0
		acol.shape = ashape
		acol.position = Vector2(-8.0, -2.0)
		area.add_child(acol)
		area.input_event.connect(_on_area_input_event)
		add_child(area)

	func _on_area_input_event(_vp: Node, event: InputEvent, _shape_idx: int) -> void:
		if owner_shore != null and owner_shore._ui_locked:
			return
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				get_viewport().set_input_as_handled()
				interact(owner_shore.player if owner_shore != null else null)

	func _process(delta: float) -> void:
		_clock += delta
		var bob: float = sin(_clock * 2.4) * 3.0
		if _bubble_spr != null:
			_bubble_spr.position.y = -20.0 + bob
			var s_pulse: float = 1.35 + sin(_clock * 3.1) * 0.04
			_bubble_spr.scale = Vector2(s_pulse, s_pulse)
		if _ripples != null:
			_ripples.clock = _clock
			_ripples.queue_redraw()
		queue_redraw()

	func _draw() -> void:
		var pulse: float = 0.5 + 0.5 * sin(_clock * 2.8)
		var center := Vector2(0.0, -20.0 + sin(_clock * 2.4) * 3.0)
		draw_circle(center, 22.0 + pulse * 3.0, Color(0.46, 0.95, 1.0, 0.14 + 0.08 * pulse))
		var rim_col := Color.from_hsv(fmod(0.50 + 0.14 * sin(_clock * 1.1), 1.0), 0.36, 1.0, 0.42 + 0.18 * pulse)
		draw_arc(center, 18.5 + pulse * 1.4, 0.0, TAU, 28, rim_col, 1.3)
		draw_arc(center, 14.5, -2.55, -1.65, 10, Color(1.0, 1.0, 1.0, 0.65), 1.4)

	func get_prompt() -> String:
		return "[E] Нырнуть в Энергетическом пузыре в Ракушечный Грот"

	func interact(p: Node) -> void:
		if _diving:
			return
		_diving = true
		if _burst != null:
			_burst.restart()
			_burst.emitting = true
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.6, global_position)
		AudioSystem.play_bubble_pop()
		AudioSystem.play_flute_note(880.0, 0.32, 0.16)
		AudioSystem.play_pickup()
		EventBus.toast_message.emit("Перламутровый Энергетический пузырь укрыл твой пух — ныряем к Ракушечным попушкам!")
		EventBus.travel_requested.emit("sea_grotto", Vector2.ZERO)


func _ready() -> void:
	_build_ground_and_lake()
	_build_bounds()

	_ysort = Node2D.new()
	_ysort.y_sort_enabled = true
	add_child(_ysort)

	_spawn_shore_entities()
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
	FluffSystem.mark_arc_flag("arc2_visited")
	EventBus.toast_message.emit(DataRegistry.loc("ZONE_CRYSTAL_SHORE"))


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


func _on_ui_modal_changed(is_blocking: bool) -> void:
	_ui_locked = is_blocking


func _on_zoom_delta_requested(delta: float) -> void:
	_apply_zoom(_zoom_level + delta)


func _build_ground_and_lake() -> void:
	# 1. Exact same Stardew meadow TileMapLayer used across Popuhovo Village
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
	meadow.z_index = -30
	for y in range(-6, 34):
		for x in range(-8, 48):
			meadow.set_cell(Vector2i(x, y), 0, Vector2i(posmod(x, 6), posmod(y, 6)))
	add_child(meadow)

	# 2. Deep-water east margin beyond MAP_W for wide screens or max zoom-out
	var outer_water := Polygon2D.new()
	outer_water.name = "OuterCrystalWater"
	outer_water.z_index = -25
	outer_water.color = Color(28.0 / 255.0, 90.0 / 255.0, 138.0 / 255.0, 1.0)
	outer_water.polygon = PackedVector2Array([
		Vector2(MAP_W - 8.0, -240.0),
		Vector2(MAP_W + 420.0, -240.0),
		Vector2(MAP_W + 420.0, MAP_H + 240.0),
		Vector2(MAP_W - 8.0, MAP_H + 240.0),
	])
	add_child(outer_water)

	# 3. Hand-crafted pixel-art biome washes, trails, beach, pier & crystal lake overlay
	var shore_spr := Sprite2D.new()
	shore_spr.name = "CrystalShoreOverlay"
	shore_spr.texture = load(GLADE_DIR + "crystal_shore_overlay.png")
	shore_spr.centered = false
	shore_spr.z_index = -20
	shore_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(shore_spr)

	var pier_spr := Sprite2D.new()
	pier_spr.name = "CrystalPier"
	pier_spr.texture = load(VILLAGE_DIR + "prop_crystal_pier.png")
	pier_spr.centered = false
	pier_spr.position = Vector2(388.0, 208.0)
	pier_spr.z_index = -17
	pier_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(pier_spr)

	# 4. Subtle animated shimmering lake ripples
	for rx_y in [
		Vector2(458.0, 56.0), Vector2(532.0, 96.0), Vector2(464.0, 162.0),
		Vector2(578.0, 198.0), Vector2(546.0, 276.0), Vector2(462.0, 326.0),
		Vector2(538.0, 384.0), Vector2(468.0, 410.0),
	]:
		var rip := Polygon2D.new()
		rip.z_index = -16
		rip.color = Color(0.78, 0.96, 1.0, 0.45)
		rip.polygon = PackedVector2Array([Vector2(-5, -0.5), Vector2(5, -0.5), Vector2(5, 0.5), Vector2(-5, 0.5)])
		rip.position = rx_y
		add_child(rip)
		_ripples.append({"node": rip, "base_x": rx_y.x, "phase": rx_y.y * 0.09})


func _finalize_shadows() -> void:
	var sh := ShoreShadowLayer.new()
	sh.name = "ShoreShadowLayer"
	sh.z_index = -18
	sh.entries = _shadow_entries
	add_child(sh)


func _build_bounds() -> void:
	# Outer perimeter walls on layer 9 (bits 1 + 4) block BOTH walking (mask 1) and flying (mask 8).
	var outer := StaticBody2D.new()
	outer.name = "OuterWorldBounds"
	outer.collision_layer = 9
	outer.collision_mask = 0
	var outer_rects := [
		Rect2(-16.0, -16.0, MAP_W + 32.0, 40.0),
		Rect2(-16.0, MAP_H - 24.0, MAP_W + 32.0, 40.0),
		Rect2(-16.0, 0.0, 42.0, MAP_H),
		Rect2(MAP_W - 12.0, -16.0, 40.0, MAP_H + 32.0),
	]
	for r: Rect2 in outer_rects:
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = r.size
		col.shape = sh
		col.position = r.position + r.size * 0.5
		outer.add_child(col)
	add_child(outer)

	# Shoreline & pier-end colliders stay on layer 1 so player can still fly over the lake.
	var shore_bounds := StaticBody2D.new()
	shore_bounds.name = "WalkShoreBounds"
	shore_bounds.collision_layer = 1
	shore_bounds.collision_mask = 0
	var shore_rects := [
		Rect2(SHORE_X + 6, 0, 24, 216),
		Rect2(SHORE_X + 6, 252, 24, MAP_H - 252),
		Rect2(506, 214, 24, 42),
	]
	for r: Rect2 in shore_rects:
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = r.size
		col.shape = sh
		col.position = r.position + r.size * 0.5
		shore_bounds.add_child(col)
	add_child(shore_bounds)


func _spawn_static_prop(tex_path: String, pos: Vector2, col_radius: float = 0.0, shadow_r: float = 12.0, anchor_y: float = 0.88, scale_val: float = 1.0) -> Sprite2D:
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
	spr.scale = Vector2(scale_val, scale_val)
	spr.position = Vector2(0.0, float(tex.get_height()) * scale_val * (0.5 - anchor_y))
	host.add_child(spr)
	_ysort.add_child(host)

	if shadow_r > 0.0:
		_shadow_entries.append(Vector3(pos.x, pos.y + 1.0, shadow_r))
	return spr


func _spawn_shore_entities() -> void:
	# Western Crystal Gate back to Popuhovo
	var arch := TravelBackArch.new()
	arch.position = Vector2(72.0, 238.0)
	_ysort.add_child(arch)
	_shadow_entries.append(Vector3(arch.position.x, arch.position.y + 1.0, 28.0))
	_add_static_light(arch.position + Vector2(0, -28), 78.0, 0.95, Vector4(0.55, 0.94, 1.0, 1.0), true)

	# Singing Crystal cluster
	var crystals := SingingCrystals.new()
	crystals.owner_shore = self
	crystals.position = Vector2(318.0, 134.0)
	_ysort.add_child(crystals)
	_shadow_entries.append(Vector3(crystals.position.x, crystals.position.y + 2.0, 24.0))
	_add_static_light(crystals.position + Vector2(0, -20), 96.0, 1.0, Vector4(0.52, 0.94, 1.0, 1.0), true)

	# Glow for submerged crystal islets out in the lake
	_add_static_light(Vector2(566.0, 94.0), 68.0, 0.85, Vector4(0.50, 0.92, 1.0, 1.0), true)
	_add_static_light(Vector2(586.0, 374.0), 68.0, 0.85, Vector4(0.58, 0.86, 1.0, 1.0), true)

	# Friendly NPC Rain Popushok (Дождинка) by the pier
	var rain_npc := NpcPopushok.new()
	rain_npc.name = "Npc_rain_shore"
	rain_npc.species_id = "rain_popuh"
	rain_npc.dialogue_id = "crystal_shore_rain"
	rain_npc.position = Vector2(404.0, 236.0)
	_ysort.add_child(rain_npc)
	if rain_npc.visual != null:
		rain_npc.visual.set_facing(-1.0)
	var rain_witness_beacon := QuestBeacon.new()
	rain_witness_beacon.label_text = "Свидетель [E]"
	rain_witness_beacon.base_y = -40.0
	rain_witness_beacon.hide_when_flag = "witness_rain_done"
	rain_witness_beacon.fill_color = Color(0.68, 0.96, 1.0, 0.96)
	rain_witness_beacon.glow_color = Color(1.0, 0.88, 0.44, 0.48)
	rain_witness_beacon.label_color = Color(0.88, 0.98, 1.0)
	rain_npc.add_child(rain_witness_beacon)

	# Cozy Crystal Pier Fishing Spot at the wooden pier edge
	var pier_fish := PierFishingSpot.new()
	pier_fish.name = "CrystalPierFishingSpot"
	pier_fish.owner_shore = self
	pier_fish.position = Vector2(494.0, 232.0)
	_ysort.add_child(pier_fish)
	_shadow_entries.append(Vector3(494.0, 233.0, 10.0))

	# Shimmering Energy Bubble Dive Portal at the open eastern water edge (clear of pier, Mint, crystals & rocks)
	var bubble_dive := EnergyBubbleDiveInteractable.new()
	bubble_dive.name = "EnergyBubbleDiveInteractable"
	bubble_dive.owner_shore = self
	bubble_dive.position = Vector2(432.0, 318.0)
	_ysort.add_child(bubble_dive)
	_add_static_light(bubble_dive.position + Vector2(0.0, -16.0), 86.0, 0.96, Vector4(0.46, 0.95, 1.0, 1.0), true)

	# Cozy lakeside WashTub
	var tub := WashTub.new()
	tub.position = Vector2(214.0, 138.0)
	_ysort.add_child(tub)
	_shadow_entries.append(Vector3(tub.position.x, tub.position.y + 1.0, 18.0))
	_add_static_light(tub.position + Vector2(0, -12), 42.0, 0.65, Vector4(0.60, 0.92, 1.0, 1.0))

	# Warm lantern posts framing the archway & wooden pier + pier end lantern
	for lpos in [Vector2(116.0, 210.0), Vector2(384.0, 208.0)]:
		_spawn_static_prop(VILLAGE_DIR + "lantern_post.png", lpos, 6.0, 9.0, 0.90)
		_add_static_light(lpos + Vector2(0.0, -26.0), 76.0, 0.95, Vector4(1.0, 0.84, 0.48, 1.0), true)
	_add_static_light(Vector2(519.0, 223.0), 64.0, 0.90, Vector4(1.0, 0.80, 0.42, 1.0), true)

	# Lakeside cozy campfire & berry pie stump picnic nook
	var camp_pos := Vector2(316.0, 304.0)
	_spawn_static_prop(VILLAGE_DIR + "village_campfire.png", camp_pos, 10.0, 14.0, 0.86)
	_add_static_light(camp_pos + Vector2(0.0, -10.0), 84.0, 1.0, Vector4(1.0, 0.72, 0.34, 1.0), true)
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

	_spawn_static_prop(VILLAGE_DIR + "barter_stump_pie.png", Vector2(282.0, 308.0), 10.0, 14.0, 0.86)
	_spawn_static_prop(VILLAGE_DIR + "street_signpost.png", Vector2(110.0, 260.0), 6.0, 8.0, 0.88)

	for mpos: Vector2 in [Vector2(226.0, 294.0), Vector2(138.0, 170.0)]:
		var moss := SoftMossBed.new()
		moss.position = mpos
		_ysort.add_child(moss)
	_spawn_static_prop(VILLAGE_DIR + "wicker_fence.png", Vector2(136.0, 108.0), 14.0, 0.0, 0.85)
	_spawn_static_prop(VILLAGE_DIR + "wicker_fence.png", Vector2(174.0, 108.0), 14.0, 0.0, 0.85)

	# Coastal Berry Bushes
	for b in [
		[Vector2(166, 138), "cloudberry"],
		[Vector2(174, 336), "blueberry"],
		[Vector2(336, 354), "strawberry"],
		[Vector2(158, 294), "lingonberry"],
	]:
		var bush := BerryBush.new()
		bush.item_id = b[1]
		bush.position = b[0]
		_ysort.add_child(bush)
		_shadow_entries.append(Vector3(bush.position.x, bush.position.y + 1.0, 13.0))

	for fspec in [
		[Vector2(186, 178), "mint"],
		[Vector2(270, 310), "mint"],
		[Vector2(260, 164), "clover"],
		[Vector2(372, 314), "bog_cotton"],
	]:
		var fnode := ForageNode.new()
		fnode.item_id = fspec[1]
		fnode.position = fspec[0]
		_ysort.add_child(fnode)
		_shadow_entries.append(Vector3(fnode.position.x, fnode.position.y + 1.0, 11.0))

	# Mossy boulders & shoreline stones
	for bpos in [Vector2(286, 136), Vector2(394, 168), Vector2(388, 356)]:
		_spawn_static_prop(GLADE_DIR + "mossy_boulder.png", bpos, 10.0, 12.0, 0.85)
	for rpos in [Vector2(354, 144), Vector2(396, 286), Vector2(62, 168)]:
		_spawn_static_prop(GLADE_DIR + "mossy_rock_small.png", rpos, 7.0, 8.0, 0.85)

	# Ground-level stepping stones along trail junctions
	var stone_tex := load(GLADE_DIR + "stepping_stones.png") as Texture2D
	if stone_tex != null:
		for spos in [Vector2(162, 224), Vector2(362, 232)]:
			var st := Sprite2D.new()
			st.texture = stone_tex
			st.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			st.scale = Vector2(0.85, 0.85)
			st.position = spos
			st.z_index = -15
			add_child(st)

	# Non-colliding meadow shrubs, ferns & wildflowers
	for spos in [Vector2(126, 294), Vector2(268, 114)]:
		_spawn_static_prop(GLADE_DIR + "forest_shrub.png", spos, 0.0, 11.0, 0.85)
	for fpos in [Vector2(134, 216), Vector2(358, 256), Vector2(232, 368)]:
		_spawn_static_prop(GLADE_DIR + "fern.png", fpos, 0.0, 7.0, 0.85)
	for wpos in [Vector2(174, 272), Vector2(256, 198), Vector2(348, 286)]:
		_spawn_static_prop(GLADE_DIR + "wildflowers.png", wpos, 0.0, 0.0, 0.85)

	# Diverse scaled Stardew trees framing north/west/south perimeter clearly away from props
	var tree_specs := [
		["tree_blossom_elder.png", Vector2(86, 76), 0.62],
		["tree_pine_ancient.png", Vector2(184, 68), 0.58],
		["tree_birch_tall.png", Vector2(284, 72), 0.60],
		["tree_willow_mossy.png", Vector2(392, 82), 0.64],
		["tree_maple_amber.png", Vector2(28, 162), 0.58],
		["tree_rowan_berries.png", Vector2(28, 344), 0.60],
		["tree_pine_ancient.png", Vector2(116, 434), 0.58],
		["tree_blossom_elder.png", Vector2(256, 436), 0.58],
		["tree_willow_mossy.png", Vector2(384, 432), 0.64],
	]
	for ts in tree_specs:
		var sc: float = float(ts[2])
		_spawn_static_prop(GLADE_DIR + str(ts[0]), ts[1], 9.0 * sc, 28.0 * sc, 0.90, sc)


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
	_fireflies = CPUParticles2D.new()
	_fireflies.z_index = 15
	_fireflies.position = Vector2(440.0, 220.0)
	_fireflies.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_fireflies.emission_rect_extents = Vector2(190.0, 180.0)
	_fireflies.amount = 34
	_fireflies.lifetime = 3.2
	_fireflies.gravity = Vector2(0, -2.5)
	_fireflies.initial_velocity_min = 2.0
	_fireflies.initial_velocity_max = 5.5
	_fireflies.spread = 180.0
	_fireflies.scale_amount_min = 1.3
	_fireflies.scale_amount_max = 2.2
	_fireflies.color = Color(0.72, 0.98, 1.0, 0.92)
	SparkleFx.style(_fireflies, "orb")
	_fireflies.emitting = true
	add_child(_fireflies)


func chime_crystals(p: Node, pos: Vector2) -> void:
	if p != null and p.has_method("play_interaction_emote"):
		p.play_interaction_emote("sing", 1.2, pos)
	FluffSystem.change_fluffiness(15)
	if not _crystal_rewarded:
		_crystal_rewarded = true
		FluffSystem.award_crown_milestone("crystal_chime", 3)
	FluffSystem.mark_arc_flag("arc2_crystal_chimed")
	AudioSystem.play_celebrate_chord()
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_CRYSTAL_CHIME"))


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
