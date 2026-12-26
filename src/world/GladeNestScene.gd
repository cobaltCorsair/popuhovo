class_name GladeNestScene
extends Node2D

## First high-craft location: Polar-glade cottage nest of Royal Popuh & Snezhik.
## Built faithfully from the approved Variant-B diorama concept with 2-story woven dome,
## giant towering mossy trees, ferns, boulders, stepping stones, berry bushes & wash tub.

const TEX_MEADOW := "res://assets/placeholder/glade_nest/glade_meadow_tiles.png"
const TEX_NEST := "res://assets/placeholder/glade_nest/nest_royal_snezhik.png"
const TEX_TREE_OAK := "res://assets/placeholder/glade_nest/giant_tree.png"
const TEX_TREE_WILLOW := "res://assets/placeholder/glade_nest/tree_willow_mossy.png"
const TEX_TREE_BIRCH := "res://assets/placeholder/glade_nest/tree_birch_tall.png"
const TEX_TREE_PINE := "res://assets/placeholder/glade_nest/tree_pine_ancient.png"
const TEX_TREE_BLOSSOM := "res://assets/placeholder/glade_nest/tree_blossom_elder.png"
const TEX_STONES := "res://assets/placeholder/glade_nest/stepping_stones.png"
const TEX_BOULDER := "res://assets/placeholder/glade_nest/mossy_boulder.png"
const TEX_SMALL_ROCK := "res://assets/placeholder/glade_nest/mossy_rock_small.png"
const TEX_FERN := "res://assets/placeholder/glade_nest/fern.png"
const TEX_WILDFLOWERS := "res://assets/placeholder/glade_nest/wildflowers.png"
const TEX_SHRUB := "res://assets/placeholder/glade_nest/forest_shrub.png"
const DECO_BUSH_DIR := "res://assets/placeholder/glade_nest/bushes/"
const DECO_BUSH_TYPES := {
	"lilac": true,
	"herbs_mint": true,
	"rosehip": true,
	"hazelnut": true,
	"bramble": true,
	"bog_mushrooms": true,
	"giant_fern": true,
	"bog_cotton_reeds": true,
	"white_blossom_shrub": true,
	"burdock_leaves": true,
	"sea_buckthorn": true,
	"clover_bluebells": true,
}

var player: PlayerPopushok
var _snezhik: NpcPopushok
var _royal: NpcPopushok

var _nest_pos: Vector2 = Vector2(192.0, 148.0)
var _map_w: int = 24
var _map_h: int = 16
var _ysort: Node2D
var _cam: Camera2D
var _zoom_level: float = 4.0
var _light_mat: ShaderMaterial
var _cloud_layer: Node2D
var _fireflies: CPUParticles2D
var _falling_leaves: CPUParticles2D
var _wipe_timer: float = 0.0
var _clock: float = 0.0


class NestDoorInteractable extends Node2D:
	func _ready() -> void:
		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 18.0
		col.shape = shape
		area.add_child(col)
		add_child(area)

	func get_prompt() -> String:
		return DataRegistry.loc("PROMPT_NEST_DOOR")

	func interact(_player: Node) -> void:
		EventBus.dialogue_requested.emit("nest_royal_door", self)


class GroundShadowOval extends Node2D:
	var rx: float = 32.0
	var ry: float = 10.0
	var alpha: float = 0.22

	func _draw() -> void:
		var col := Color(0.11, 0.24, 0.09, alpha)
		for dy in range(-int(ry), int(ry) + 1):
			var half_w := floorf(rx * sqrt(maxf(0.0, 1.0 - pow(float(dy) / maxf(1.0, ry), 2.0))))
			if half_w >= 1.0:
				draw_rect(Rect2(-half_w, float(dy), half_w * 2.0, 1.0), col)


class GladeDepthLayer extends Node2D:
	var tree_positions: Array[Vector2] = []
	var nest_pos: Vector2 = Vector2(192.0, 148.0)

	func _draw_soft_ellipse(center: Vector2, rx: float, ry: float, col: Color) -> void:
		for dy in range(-int(ry), int(ry) + 1, 2):
			var half_w := floorf(rx * sqrt(maxf(0.0, 1.0 - pow(float(dy) / maxf(1.0, ry), 2.0))))
			if half_w >= 2.0:
				draw_rect(Rect2(center.x - half_w, center.y + float(dy), half_w * 2.0, 2.0), col)

	func _draw() -> void:
		# Cool emerald shade canopies along perimeter trees
		var shade_outer := Color(0.11, 0.28, 0.12, 0.08)
		var shade_inner := Color(0.11, 0.28, 0.12, 0.07)
		for tp: Vector2 in tree_positions:
			_draw_soft_ellipse(tp + Vector2(0.0, 4.0), 68.0, 26.0, shade_outer)
			_draw_soft_ellipse(tp + Vector2(0.0, 2.0), 46.0, 18.0, shade_inner)

		# Warm sunlit meadow clearing pool around the nest & stepping stones
		var sun_outer := Color(0.88, 0.96, 0.42, 0.06)
		var sun_core := Color(0.88, 0.96, 0.42, 0.05)
		_draw_soft_ellipse(nest_pos + Vector2(0.0, 26.0), 96.0, 42.0, sun_outer)
		_draw_soft_ellipse(nest_pos + Vector2(0.0, 32.0), 62.0, 26.0, sun_core)


class CloudShadowLayer extends Node2D:
	var drift_x: float = 0.0
	var alpha_scale: float = 1.0
	var map_w: float = 384.0

	func _draw() -> void:
		if alpha_scale <= 0.02:
			return
		var col := Color(0.14, 0.22, 0.30, 0.05 * alpha_scale)
		var clouds: Array[Vector3] = [
			Vector3(fmod(drift_x, map_w + 110.0) - 55.0, 56.0, 26.0),
			Vector3(fmod(drift_x * 0.78 + 165.0, map_w + 110.0) - 55.0, 140.0, 32.0),
			Vector3(fmod(drift_x * 1.12 + 275.0, map_w + 110.0) - 55.0, 208.0, 22.0),
		]
		for c: Vector3 in clouds:
			var cx: float = c.x
			var cy: float = c.y
			var rx: float = c.z
			var ry: float = c.z * 0.44
			for dy in range(-int(ry), int(ry) + 1, 2):
				var half_w := rx * sqrt(maxf(0.0, 1.0 - pow(float(dy) / ry, 2.0)))
				if half_w >= 2.0:
					draw_rect(Rect2(cx - half_w, cy + dy, half_w * 2.0, 2.0), col)


func _ready() -> void:
	var map_data := DataRegistry.load_map("royal_snezhik_glade")
	if map_data.is_empty():
		push_error("Failed to load royal_snezhik_glade map")
		return

	_map_w = int(map_data.get("width", 24))
	_map_h = int(map_data.get("height", 16))

	_build_meadow_ground()
	_spawn_glade_depth(map_data)
	_spawn_stepping_stones(map_data)
	_spawn_bounds()

	_ysort = Node2D.new()
	_ysort.y_sort_enabled = true
	add_child(_ysort)

	_spawn_nest(map_data)
	_spawn_giant_trees(map_data)
	_spawn_boulders_and_ferns(map_data)
	_spawn_bushes(map_data)
	_spawn_wash_tub(map_data)
	_spawn_npcs(map_data)
	_spawn_player(map_data)
	_setup_ambiance()

	var overlay := get_tree().root.get_node_or_null("Main/LightingLayer/LightingOverlay") as ColorRect
	if overlay != null:
		_light_mat = overlay.material as ShaderMaterial

	EventBus.time_updated.connect(_on_time_updated)
	EventBus.trepuh_washed.connect(_on_trepuh_washed)
	_on_time_updated(TimeSystem.hour_48, TimeSystem.get_phase(), TimeSystem.is_night())


func _exit_tree() -> void:
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.disconnect(_on_viewport_size_changed)
	if EventBus.time_updated.is_connected(_on_time_updated):
		EventBus.time_updated.disconnect(_on_time_updated)
	if EventBus.trepuh_washed.is_connected(_on_trepuh_washed):
		EventBus.trepuh_washed.disconnect(_on_trepuh_washed)


func _build_meadow_ground() -> void:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(16, 16)
	var atlas := TileSetAtlasSource.new()
	atlas.texture = load(TEX_MEADOW)
	atlas.texture_region_size = Vector2i(16, 16)
	for ty in range(6):
		for tx in range(6):
			atlas.create_tile(Vector2i(tx, ty))
	ts.add_source(atlas, 0)

	var layer := TileMapLayer.new()
	layer.name = "MeadowLayer"
	layer.tile_set = ts
	layer.z_index = -20

	for y in range(-4, _map_h + 4):
		for x in range(-4, _map_w + 4):
			layer.set_cell(Vector2i(x, y), 0, Vector2i(posmod(x, 6), posmod(y, 6)))

	add_child(layer)


func _spawn_glade_depth(map_data: Dictionary) -> void:
	var depth := GladeDepthLayer.new()
	depth.name = "GladeDepthLayer"
	depth.z_index = -18
	var nd: Dictionary = map_data.get("nest", {})
	depth.nest_pos = Vector2(float(nd.get("x", 192)), float(nd.get("y", 148)))
	var pts: Array[Vector2] = []
	for t in map_data.get("trees", []):
		pts.append(Vector2(float(t["x"]), float(t["y"])))
	depth.tree_positions = pts
	add_child(depth)


func _spawn_stepping_stones(map_data: Dictionary) -> void:
	var ss: Dictionary = map_data.get("stepping_stones", {})
	if ss.is_empty():
		return
	var spr := Sprite2D.new()
	spr.name = "SteppingStones"
	spr.texture = load(TEX_STONES)
	spr.position = Vector2(float(ss["x"]), float(ss["y"]))
	spr.z_index = -15
	add_child(spr)


func _spawn_bounds() -> void:
	var w := float(_map_w * 16)
	var h := float(_map_h * 16)
	var bounds := StaticBody2D.new()
	bounds.name = "GladeBounds"
	bounds.collision_layer = 1
	bounds.collision_mask = 0

	var walls: Array[Rect2] = [
		Rect2(-16.0, -16.0, w + 32.0, 40.0),
		Rect2(-16.0, h - 8.0, w + 32.0, 24.0),
		Rect2(-16.0, 0.0, 26.0, h),
		Rect2(w - 10.0, 0.0, 26.0, h),
	]
	for rect: Rect2 in walls:
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = rect.size
		col.shape = shape
		col.position = rect.position + rect.size * 0.5
		bounds.add_child(col)

	add_child(bounds)


func _spawn_nest(map_data: Dictionary) -> void:
	var nd: Dictionary = map_data.get("nest", {})
	_nest_pos = Vector2(float(nd.get("x", 192)), float(nd.get("y", 148)))

	var shadow := GroundShadowOval.new()
	shadow.position = _nest_pos + Vector2(0, -6)
	shadow.rx = 52.0
	shadow.ry = 14.0
	shadow.alpha = 0.25
	shadow.z_index = -12
	add_child(shadow)

	var body := StaticBody2D.new()
	body.name = "NestRoyalSnezhik"
	body.position = _nest_pos
	body.collision_layer = 1
	body.collision_mask = 0

	var col := CollisionShape2D.new()
	var cap := CapsuleShape2D.new()
	cap.radius = 16.0
	cap.height = 84.0
	col.shape = cap
	col.rotation = PI * 0.5
	col.position = Vector2(0, -14)
	body.add_child(col)

	var spr := Sprite2D.new()
	spr.texture = load(TEX_NEST)
	spr.position = Vector2(0, -64)
	body.add_child(spr)

	# Frost sparkles gently drifting from the snowflake charm on the upper right eaves
	var frost := CPUParticles2D.new()
	frost.position = Vector2(30, -68)
	frost.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	frost.emission_sphere_radius = 6.0
	frost.amount = 6
	frost.lifetime = 1.6
	frost.gravity = Vector2(0, 5.0)
	frost.initial_velocity_min = 1.0
	frost.initial_velocity_max = 3.5
	frost.scale_amount_min = 1.0
	frost.scale_amount_max = 1.6
	frost.color = Color(0.76, 0.94, 1.0, 0.85)
	SparkleFx.style(frost, "snowflake")
	body.add_child(frost)

	_ysort.add_child(body)

	var door := NestDoorInteractable.new()
	door.name = "NestDoor"
	door.position = _nest_pos + Vector2(0, 2)
	add_child(door)


func _spawn_giant_trees(map_data: Dictionary) -> void:
	var tree_textures := {
		"oak": load(TEX_TREE_OAK),
		"willow": load(TEX_TREE_WILLOW),
		"birch": load(TEX_TREE_BIRCH),
		"pine": load(TEX_TREE_PINE),
		"blossom": load(TEX_TREE_BLOSSOM),
	}

	# Distant misty forest silhouettes (pine & birch) behind the upper canopy
	var bg_specs := [
		{"pos": Vector2(142.0, 68.0), "variant": "pine"},
		{"pos": Vector2(242.0, 68.0), "variant": "birch"},
	]
	for i in range(bg_specs.size()):
		var spec: Dictionary = bg_specs[i]
		var bg_tex: Texture2D = tree_textures.get(str(spec["variant"]), tree_textures["oak"])
		var bg_tree := Sprite2D.new()
		bg_tree.texture = bg_tex
		bg_tree.flip_h = (i == 1)
		bg_tree.position = spec["pos"] + Vector2(0.0, -float(bg_tex.get_height()) * 0.40)
		bg_tree.scale = Vector2(0.85, 0.85)
		bg_tree.modulate = Color(0.76, 0.92, 0.72, 0.42)
		bg_tree.z_index = -16
		add_child(bg_tree)

	for t in map_data.get("trees", []):
		var tpos := Vector2(float(t["x"]), float(t["y"]))
		var flip_h := bool(t.get("flip_h", false))
		var variant := str(t.get("variant", "oak"))
		var tree_tex: Texture2D = tree_textures.get(variant, tree_textures["oak"])

		var shadow := GroundShadowOval.new()
		shadow.position = tpos + Vector2(0, -6)
		shadow.rx = 48.0
		shadow.ry = 14.0
		shadow.alpha = 0.24
		shadow.z_index = -12
		add_child(shadow)

		var tree := StaticBody2D.new()
		tree.position = tpos
		tree.collision_layer = 1
		tree.collision_mask = 0

		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(34, 16)
		col.shape = shape
		col.position = Vector2(0, -10)
		tree.add_child(col)

		var spr := Sprite2D.new()
		spr.texture = tree_tex
		spr.flip_h = flip_h
		spr.position = Vector2(0.0, -float(tree_tex.get_height()) * 0.45)
		tree.add_child(spr)

		_ysort.add_child(tree)


func _spawn_boulders_and_ferns(map_data: Dictionary) -> void:
	var boulder_tex := load(TEX_BOULDER)
	var small_rock_tex := load(TEX_SMALL_ROCK)
	var fern_tex := load(TEX_FERN)
	var flower_tex := load(TEX_WILDFLOWERS)
	var shrub_tex := load(TEX_SHRUB)

	for b in map_data.get("boulders", []):
		var bpos := Vector2(float(b["x"]), float(b["y"]))
		var rock := StaticBody2D.new()
		rock.position = bpos
		rock.collision_layer = 1
		rock.collision_mask = 0

		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(24, 10)
		col.shape = shape
		col.position = Vector2(0, -5)
		rock.add_child(col)

		var spr := Sprite2D.new()
		spr.texture = boulder_tex
		spr.flip_h = bool(b.get("flip_h", false))
		spr.position = Vector2(0, -10)
		rock.add_child(spr)
		_ysort.add_child(rock)

	for sr in map_data.get("small_rocks", []):
		var spos := Vector2(float(sr["x"]), float(sr["y"]))
		var srock := StaticBody2D.new()
		srock.position = spos
		srock.collision_layer = 1
		srock.collision_mask = 0

		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(14, 6)
		col.shape = shape
		col.position = Vector2(0, -3)
		srock.add_child(col)

		var spr := Sprite2D.new()
		spr.texture = small_rock_tex
		spr.flip_h = bool(sr.get("flip_h", false))
		spr.position = Vector2(0, -7)
		srock.add_child(spr)
		_ysort.add_child(srock)

	for f in map_data.get("ferns", []):
		var fpos := Vector2(float(f["x"]), float(f["y"]))
		var fern := Sprite2D.new()
		fern.texture = fern_tex
		fern.flip_h = bool(f.get("flip_h", false))
		fern.position = fpos + Vector2(0, -9)
		_ysort.add_child(fern)

	for w in map_data.get("wildflowers", []):
		var wpos := Vector2(float(w["x"]), float(w["y"]))
		var wf := Sprite2D.new()
		wf.texture = flower_tex
		wf.flip_h = bool(w.get("flip_h", false))
		wf.position = wpos + Vector2(0, -6)
		_ysort.add_child(wf)

	for sh in map_data.get("shrubs", []):
		var shpos := Vector2(float(sh["x"]), float(sh["y"]))
		var shrub := StaticBody2D.new()
		shrub.position = shpos
		shrub.collision_layer = 1
		shrub.collision_mask = 0

		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(28, 12)
		col.shape = shape
		col.position = Vector2(0, -6)
		shrub.add_child(col)

		var spr := Sprite2D.new()
		spr.texture = shrub_tex
		spr.flip_h = bool(sh.get("flip_h", false))
		spr.position = Vector2(0, -14)
		shrub.add_child(spr)
		_ysort.add_child(shrub)


func _spawn_bushes(map_data: Dictionary) -> void:
	for b in map_data.get("bushes", []):
		var bush := BerryBush.new()
		bush.item_id = str(b.get("item_id", "cloudberry"))
		bush.position = Vector2(float(b["x"]), float(b["y"]))
		_ysort.add_child(bush)

	for db in map_data.get("deco_bushes", []):
		var species := str(db.get("type", "lilac"))
		if not DECO_BUSH_TYPES.has(species):
			continue
		var tex: Texture2D = load("%sbush_%s.png" % [DECO_BUSH_DIR, species])
		if tex == null:
			continue
		var dpos := Vector2(float(db["x"]), float(db["y"]))
		var body := StaticBody2D.new()
		body.position = dpos
		body.collision_layer = 1
		body.collision_mask = 0

		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(14, 7) if species == "clover_bluebells" else Vector2(22, 10)
		col.shape = shape
		col.position = Vector2(0, -4)
		body.add_child(col)

		var spr := Sprite2D.new()
		spr.texture = tex
		spr.flip_h = bool(db.get("flip_h", false))
		spr.position = Vector2(0.0, -float(tex.get_height()) * 0.44)
		body.add_child(spr)
		_ysort.add_child(body)


func _spawn_wash_tub(map_data: Dictionary) -> void:
	var wt: Dictionary = map_data.get("wash_tub", {})
	if wt.is_empty():
		return
	var tub := WashTub.new()
	tub.position = Vector2(float(wt["x"]), float(wt["y"]))
	_ysort.add_child(tub)


func _spawn_npcs(map_data: Dictionary) -> void:
	for n in map_data.get("npcs", []):
		var npc := NpcPopushok.new()
		var npc_id := str(n["id"])
		npc.name = "Npc_%s" % npc_id
		npc.species_id = npc_id
		npc.dialogue_id = str(n.get("dialogue", "snezhik_greet"))
		npc.position = Vector2(float(n["x"]), float(n["y"]))
		_ysort.add_child(npc)
		if npc_id == "snezhik":
			_snezhik = npc
		elif npc_id == "royal_popuh":
			_royal = npc


func _spawn_player(map_data: Dictionary) -> void:
	var sp: Dictionary = map_data.get("player_spawn", {"x": 192, "y": 202})
	player = PlayerPopushok.new()
	player.name = "PlayerPopushok"
	player.position = Vector2(float(sp["x"]), float(sp["y"]))
	_ysort.add_child(player)

	var cam := Camera2D.new()
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = _map_w * 16
	cam.limit_bottom = _map_h * 16
	cam.position_smoothing_enabled = false
	cam.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	player.add_child(cam)
	_cam = cam
	_cam.make_current()
	_apply_cover_zoom()
	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.connect(_on_viewport_size_changed)


func _apply_cover_zoom() -> void:
	var vp: Vector2 = get_viewport_rect().size
	var z: float = 4.0
	if vp.x > 0.0 and vp.y > 0.0:
		z = maxf(4.0, maxf(vp.x / 384.0, vp.y / 256.0))
	_zoom_level = z
	if _cam != null:
		_cam.zoom = Vector2(_zoom_level, _zoom_level)


func _on_viewport_size_changed() -> void:
	_apply_cover_zoom()


func _setup_ambiance() -> void:
	var w := float(_map_w * 16)
	var h := float(_map_h * 16)

	var clouds := CloudShadowLayer.new()
	clouds.z_index = 8
	clouds.map_w = w
	add_child(clouds)
	_cloud_layer = clouds

	_falling_leaves = CPUParticles2D.new()
	_falling_leaves.z_index = 12
	_falling_leaves.position = Vector2(w * 0.5, 22.0)
	_falling_leaves.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_falling_leaves.emission_rect_extents = Vector2(w * 0.44, 14.0)
	_falling_leaves.amount = 10
	_falling_leaves.lifetime = 6.5
	_falling_leaves.gravity = Vector2(4.0, 8.5)
	_falling_leaves.initial_velocity_min = 2.0
	_falling_leaves.initial_velocity_max = 5.5
	_falling_leaves.scale_amount_min = 1.4
	_falling_leaves.scale_amount_max = 2.0
	_falling_leaves.color = Color(0.76, 0.88, 0.48, 0.85)
	SparkleFx.style(_falling_leaves, "petal")
	_falling_leaves.emitting = true
	add_child(_falling_leaves)

	_fireflies = CPUParticles2D.new()
	_fireflies.z_index = 15
	_fireflies.position = Vector2(w * 0.5, h * 0.52)
	_fireflies.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_fireflies.emission_rect_extents = Vector2(w * 0.42, h * 0.38)
	_fireflies.amount = 24
	_fireflies.lifetime = 3.2
	_fireflies.gravity = Vector2(0, -2.5)
	_fireflies.initial_velocity_min = 2.0
	_fireflies.initial_velocity_max = 5.0
	_fireflies.spread = 180.0
	_fireflies.scale_amount_min = 1.5
	_fireflies.scale_amount_max = 2.2
	_fireflies.color = Color(1.0, 0.96, 0.62, 0.95)
	SparkleFx.style(_fireflies, "orb")
	_fireflies.emitting = false
	add_child(_fireflies)


func _process(delta: float) -> void:
	_clock += delta

	if _cloud_layer != null:
		var cl := _cloud_layer as CloudShadowLayer
		cl.drift_x += delta * 3.0
		cl.alpha_scale = 0.0 if TimeSystem.is_night() else 1.0
		cl.queue_redraw()

	if _wipe_timer > 0.0:
		_wipe_timer = maxf(0.0, _wipe_timer - delta * 1.4)

	_update_lighting_shader()


func _world_to_virtual(world_pos: Vector2) -> Vector2:
	var vp := get_viewport().get_canvas_transform() * world_pos
	return (vp / maxf(0.5, _zoom_level)).floor()


func _update_lighting_shader() -> void:
	if _light_mat == null:
		return

	var phase := TimeSystem.get_phase()
	var night_mix := 1.0 if phase == "night" else 0.0
	var dusk_mix := 0.85 if phase == "evening" else (0.35 if phase == "morning" else 0.0)

	var vp_size: Vector2 = get_viewport_rect().size
	var virtual_res: Vector2 = vp_size / maxf(0.5, _zoom_level) if (vp_size.x > 0.0 and vp_size.y > 0.0) else Vector2(320.0, 180.0)
	_light_mat.set_shader_parameter("u_virtual_res", virtual_res)
	_light_mat.set_shader_parameter("u_night_mix", night_mix)
	_light_mat.set_shader_parameter("u_dusk_mix", dusk_mix)
	_light_mat.set_shader_parameter("u_wipe_progress", _wipe_timer)

	var flicker := 0.92 + 0.08 * sin(floorf(_clock * 6.5) * 2.1)

	var pos_rad: Array[Vector4] = []
	var cols: Array[Vector4] = []

	# 0: Lower left round window
	var w1 := _world_to_virtual(_nest_pos + Vector2(-24, -26))
	pos_rad.append(Vector4(w1.x, w1.y, 32.0, 0.92))
	cols.append(Vector4(1.0, 0.80, 0.36, 1.0))

	# 1: Lower right round window
	var w2 := _world_to_virtual(_nest_pos + Vector2(24, -26))
	pos_rad.append(Vector4(w2.x, w2.y, 32.0, 0.92))
	cols.append(Vector4(1.0, 0.80, 0.36, 1.0))

	# 2: Upper hanging lantern + loft round window
	var lan := _world_to_virtual(_nest_pos + Vector2(-14, -76))
	pos_rad.append(Vector4(lan.x, lan.y, 38.0, 0.98 * flicker))
	cols.append(Vector4(1.0, 0.74, 0.30, 1.0))

	# 3: Hanging icy-blue snowflake charm
	var sf := _world_to_virtual(_nest_pos + Vector2(28, -72))
	pos_rad.append(Vector4(sf.x, sf.y, 26.0, 0.90))
	cols.append(Vector4(0.54, 0.88, 1.0, 1.0))

	# 4: Snezhik Frost Popushok
	if _snezhik != null:
		var sp := _world_to_virtual(_snezhik.global_position + Vector2(0, -12))
		pos_rad.append(Vector4(sp.x, sp.y, 26.0, 0.92))
		cols.append(Vector4(0.58, 0.88, 1.0, 1.0))
	else:
		pos_rad.append(Vector4.ZERO)
		cols.append(Vector4.ZERO)

	# 5: Baby Player Popushok soft aura
	if player != null:
		var pp := _world_to_virtual(player.global_position + Vector2(0, -10))
		pos_rad.append(Vector4(pp.x, pp.y, 26.0, 0.78))
		cols.append(Vector4(1.0, 0.94, 0.78, 1.0))
	else:
		pos_rad.append(Vector4.ZERO)
		cols.append(Vector4.ZERO)

	while pos_rad.size() < 32:
		pos_rad.append(Vector4.ZERO)
		cols.append(Vector4.ZERO)

	_light_mat.set_shader_parameter("u_light_count", 6)
	_light_mat.set_shader_parameter("u_light_pos_rad", pos_rad)
	_light_mat.set_shader_parameter("u_light_col", cols)


func _on_time_updated(_h: float, _phase: String, is_night: bool) -> void:
	if _fireflies != null:
		_fireflies.emitting = is_night


func _on_trepuh_washed(_npc_id: String) -> void:
	_wipe_timer = 1.0
