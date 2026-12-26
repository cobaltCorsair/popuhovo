class_name HozyaiskayaYard
extends Node2D

## "Golden Mix" Popuhovo yard:
## Serene Village base (groves, hill plateau + stairs, cottages, pond, bridge, campfire, props)
## + Sprout Lands berry bushes & Gnezdyuh's nest + Mystic Woods water lilies
## + Pixel Food pie + Ninja Adventure wood UI & CC0 music + LUT/Bayer night pools.

const TEX_SV := "res://assets/placeholder/serene_village/Serene_Village_16x16.png"
const TEX_CAMPFIRE := "res://assets/placeholder/serene_village/Animated stuff/campfire_16x16.png"
const TEX_WAVES := "res://assets/placeholder/serene_village/Animated stuff/water_waves_16x16.png"
const TEX_NEST := "res://assets/placeholder/sprout_lands/Characters/Egg_And_Nest.png"
const TEX_LILIES := "res://assets/placeholder/mystic_woods/sprites/tilesets/water_lillies.png"
const TEX_PIE := "res://assets/placeholder/pixel_food/06_apple_pie_dish.png"
const TEX_NEST_3STORY := "res://assets/original/buildings/nest_tower_3story.png"
const TEX_NEST_FROST := "res://assets/original/buildings/nest_frost_2story.png"
const WIND_SHADER_PATH := "res://shaders/wind_sway.gdshader"

var player: PlayerPopushok
var _snezhik: NpcPopushok
var _royal: NpcPopushok
var _campfire_pos: Vector2 = Vector2.ZERO
var _campfire_spr: Sprite2D
var _keeper_win_pos: Vector2 = Vector2.ZERO
var _snezhik_win_pos: Vector2 = Vector2.ZERO
var _wash_tub_pos: Vector2 = Vector2.ZERO

var _map_w: int = 28
var _map_h: int = 19
var _ysort: Node2D
var _cam: Camera2D
var _zoom_level: float = 4.0
var _light_mat: ShaderMaterial
var _cloud_layer: Node2D
var _fireflies: CPUParticles2D
var _falling_leaves: CPUParticles2D
var _wave_sprites: Array[Sprite2D] = []
var _wipe_timer: float = 0.0
var _clock: float = 0.0


class CloudShadowLayer extends Node2D:
	var drift_x: float = 0.0
	var alpha_scale: float = 1.0
	var map_w: float = 448.0

	func _draw() -> void:
		if alpha_scale <= 0.02:
			return
		var col := Color(0.14, 0.22, 0.30, 0.11 * alpha_scale)
		var clouds: Array[Vector3] = [
			Vector3(fmod(drift_x, map_w + 120.0) - 60.0, 64.0, 28.0),
			Vector3(fmod(drift_x * 0.8 + 190.0, map_w + 120.0) - 60.0, 152.0, 34.0),
			Vector3(fmod(drift_x * 1.1 + 310.0, map_w + 120.0) - 60.0, 232.0, 24.0),
		]
		for c: Vector3 in clouds:
			var cx: float = floorf(c.x)
			var cy: float = floorf(c.y)
			var rx: float = c.z
			var ry: float = c.z * 0.45
			for dy in range(-int(ry), int(ry) + 1, 2):
				var half_w := floorf(rx * sqrt(maxf(0.0, 1.0 - pow(float(dy) / ry, 2.0))))
				if half_w >= 2.0:
					draw_rect(Rect2(cx - half_w, cy + dy, half_w * 2.0, 2.0), col)


func _ready() -> void:
	var map_data := DataRegistry.load_map("hozyaiskaya_yard")
	if map_data.is_empty():
		return

	_map_w = int(map_data.get("width", 28))
	_map_h = int(map_data.get("height", 19))

	_build_ground_and_pond(map_data)
	_build_hill_and_paths(map_data)

	_ysort = Node2D.new()
	_ysort.y_sort_enabled = true
	add_child(_ysort)

	_spawn_bridge(map_data)
	_spawn_cabins(map_data)
	_spawn_fences(map_data)
	_spawn_groves_and_trees(map_data)
	_spawn_props(map_data)
	_spawn_campfire(map_data)
	_spawn_nest_and_pie(map_data)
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


func _make_sv_tileset() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(16, 16)
	var atlas := TileSetAtlasSource.new()
	atlas.texture = load(TEX_SV)
	atlas.texture_region_size = Vector2i(16, 16)
	for y in range(45):
		for x in range(19):
			atlas.create_tile(Vector2i(x, y))
	ts.add_source(atlas, 0)
	return ts


func _build_ground_and_pond(map_data: Dictionary) -> void:
	var ts := _make_sv_tileset()
	var grass := TileMapLayer.new()
	grass.name = "GrassLayer"
	grass.tile_set = ts
	grass.z_index = -20
	add_child(grass)

	for y in range(-1, _map_h + 1):
		for x in range(-1, _map_w + 1):
			var h := (x * 17 + y * 31) % 11
			var coord := Vector2i(4, 0)
			if h in [0, 1]:
				coord = Vector2i(3, 0)
			elif h in [2, 3]:
				coord = Vector2i(5, 0)
			grass.set_cell(Vector2i(x, y), 0, coord)

	# Rounded pond in Serene Village (11,0)..(13,2)
	var pond_layer := TileMapLayer.new()
	pond_layer.name = "PondLayer"
	pond_layer.tile_set = ts
	pond_layer.z_index = -18
	add_child(pond_layer)

	var pr: Dictionary = map_data.get("pond_rect", {"x1": 21, "y1": 5, "x2": 25, "y2": 13})
	var x1 := int(pr["x1"])
	var y1 := int(pr["y1"])
	var x2 := int(pr["x2"])
	var y2 := int(pr["y2"])
	for y in range(y1, y2 + 1):
		for x in range(x1, x2 + 1):
			var c := Vector2i(12, 1)
			if y == y1 and x == x1:
				c = Vector2i(11, 0)
			elif y == y1 and x == x2:
				c = Vector2i(13, 0)
			elif y == y2 and x == x1:
				c = Vector2i(11, 2)
			elif y == y2 and x == x2:
				c = Vector2i(13, 2)
			elif y == y1:
				c = Vector2i(12, 0)
			elif y == y2:
				c = Vector2i(12, 2)
			elif x == x1:
				c = Vector2i(11, 1)
			elif x == x2:
				c = Vector2i(13, 1)
			pond_layer.set_cell(Vector2i(x, y), 0, c)

	# Animated Serene Village water sparkles + Mystic Woods lilypads inside pond
	var wave_tex := load(TEX_WAVES)
	for wp in [Vector2i(22, 6), Vector2i(24, 11), Vector2i(23, 12)]:
		var ws := Sprite2D.new()
		ws.texture = wave_tex
		ws.hframes = 14
		ws.position = Vector2(wp.x * 16 + 8, wp.y * 16 + 8)
		ws.z_index = -17
		add_child(ws)
		_wave_sprites.append(ws)

	var lily_tex := load(TEX_LILIES)
	for lp in [[22, 11, 2], [24, 6, 4]]:
		var ls := Sprite2D.new()
		ls.texture = lily_tex
		ls.region_enabled = true
		ls.region_rect = Rect2(int(lp[2]) * 16, 0, 16, 16)
		ls.position = Vector2(int(lp[0]) * 16 + 8, int(lp[1]) * 16 + 8)
		ls.z_index = -16
		add_child(ls)

	# Pond & yard borders (keep bridge rows y=8..9 open on left edge!)
	var br: Dictionary = map_data.get("bridge", {"x": 21, "y": 8, "w": 3, "h": 2})
	var br_top := float(br["y"]) * 16.0
	var br_bot := br_top + float(br["h"]) * 16.0
	var p_left := float(x1) * 16.0 + 3.0
	var p_right := float(x2 + 1) * 16.0 - 3.0
	var p_top := float(y1) * 16.0 + 3.0
	var p_bot := float(y2 + 1) * 16.0 - 3.0

	var walls := StaticBody2D.new()
	walls.collision_layer = 1
	add_child(walls)
	var border_rects := [
		Rect2(0, 0, _map_w * 16, 18),
		Rect2(0, _map_h * 16 - 24, _map_w * 16, 32),
		Rect2(0, 0, 22, _map_h * 16),
		Rect2(_map_w * 16 - 12, 0, 20, _map_h * 16),
		# Pond perimeter (with bridge gap)
		Rect2(p_left, p_top, p_right - p_left, br_top - p_top),
		Rect2(p_left, br_bot, p_right - p_left, p_bot - br_bot),
	]
	for r: Rect2 in border_rects:
		if r.size.x <= 0 or r.size.y <= 0:
			continue
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = r.size
		col.shape = shape
		col.position = r.position + r.size * 0.5
		walls.add_child(col)


func _build_hill_and_paths(map_data: Dictionary) -> void:
	var ts := _make_sv_tileset()
	var detail := TileMapLayer.new()
	detail.name = "HillAndPathLayer"
	detail.tile_set = ts
	detail.z_index = -14
	add_child(detail)

	# Warm cobblestone-tuft path tiles (0,5)..(2,6)
	for pr in map_data.get("path_rects", []):
		for y in range(int(pr["y1"]), int(pr["y2"]) + 1):
			for x in range(int(pr["x1"]), int(pr["x2"]) + 1):
				var tx := (x * 7 + y * 13) % 3
				var ty := 5 + ((x + y) % 2)
				detail.set_cell(Vector2i(x, y), 0, Vector2i(tx, ty))

	# Stone-walled hill plateau with wooden stairs (0,7)..(5,10)
	var hill: Dictionary = map_data.get("hill", {})
	if not hill.is_empty():
		var hx := int(hill["x"])
		var hy := int(hill["y"])
		for ry in range(4):
			for rx in range(6):
				detail.set_cell(Vector2i(hx + rx, hy + ry), 0, Vector2i(rx, 7 + ry))

		# Collision along bottom cliff walls (leaving stairs at cols hx+2..hx+3 open!)
		var cliff := StaticBody2D.new()
		cliff.collision_layer = 1
		add_child(cliff)
		for r: Rect2 in [
			Rect2(hx * 16, (hy + 3) * 16 + 2, 32, 12),
			Rect2((hx + 4) * 16, (hy + 3) * 16 + 2, 32, 12),
			Rect2(hx * 16, hy * 16, 10, 60),
			Rect2((hx + 6) * 16 - 10, hy * 16, 10, 60),
		]:
			var col := CollisionShape2D.new()
			var shape := RectangleShape2D.new()
			shape.size = r.size
			col.shape = shape
			col.position = r.position + r.size * 0.5
			cliff.add_child(col)


func _spawn_bridge(map_data: Dictionary) -> void:
	var br: Dictionary = map_data.get("bridge", {})
	if br.is_empty():
		return
	var tex := load(TEX_SV)
	var bx := int(br["x"])
	var by := int(br["y"])
	var w := int(br.get("w", 3))
	var h := int(br.get("h", 2))

	# Draw bridge planks (12,3)..(14,5) cleanly above pond
	var spr := Sprite2D.new()
	spr.texture = tex
	spr.region_enabled = true
	spr.region_rect = Rect2(12 * 16, 3 * 16, w * 16, h * 16)
	spr.position = Vector2(bx * 16 + w * 8, by * 16 + h * 8)
	spr.z_index = -12
	add_child(spr)


func _spawn_cabins(map_data: Dictionary) -> void:
	for cb in map_data.get("cabins", []):
		var style := str(cb.get("style", "green"))
		var cx := int(cb["x"]) * 16
		var cy := int(cb["y"]) * 16
		var is_frost := style == "blue"

		var nest_house := StaticBody2D.new()
		nest_house.position = Vector2(cx + 24, cy + 58)
		nest_house.collision_layer = 1

		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(40.0 if is_frost else 46.0, 22.0)
		col.shape = shape
		col.position = Vector2(0, -10)
		nest_house.add_child(col)

		var spr := Sprite2D.new()
		spr.texture = load(TEX_NEST_FROST if is_frost else TEX_NEST_3STORY)
		var tex_h := 66.0 if is_frost else 78.0
		spr.position = Vector2(0, -tex_h * 0.5 + 4.0)
		nest_house.add_child(spr)

		if is_frost:
			# Subtle icy frost sparkles floating near Snezhik's frost nest
			var frost_p := CPUParticles2D.new()
			frost_p.position = Vector2(0, -34)
			frost_p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			frost_p.emission_rect_extents = Vector2(18, 14)
			frost_p.amount = 6
			frost_p.lifetime = 1.8
			frost_p.gravity = Vector2(0, 4.0)
			frost_p.initial_velocity_min = 1.0
			frost_p.initial_velocity_max = 3.0
			frost_p.scale_amount_min = 1.0
			frost_p.scale_amount_max = 1.5
			frost_p.color = Color(0.75, 0.92, 1.0, 0.75)
			SparkleFx.style(frost_p, "snowflake")
			nest_house.add_child(frost_p)

		_ysort.add_child(nest_house)
		if str(cb["id"]) == "keeper":
			_keeper_win_pos = nest_house.position + Vector2(3, -30)
		elif str(cb["id"]) == "snezhik":
			_snezhik_win_pos = nest_house.position + Vector2(-2, -30)


func _spawn_fences(map_data: Dictionary) -> void:
	var tex := load(TEX_SV)
	for f in map_data.get("fences", []):
		var fx := int(f["x"])
		var fy := int(f["y"])
		var flen := int(f.get("len", 3))
		for i in range(flen):
			var fence := StaticBody2D.new()
			fence.position = Vector2((fx + i) * 16 + 8, fy * 16 + 12)
			fence.collision_layer = 1

			var col := CollisionShape2D.new()
			var shape := RectangleShape2D.new()
			shape.size = Vector2(14, 7)
			col.shape = shape
			col.position = Vector2(0, -2)
			fence.add_child(col)

			var spr := Sprite2D.new()
			spr.texture = tex
			spr.region_enabled = true
			var col_idx := 4 if i == 0 else (6 if i == flen - 1 else 5)
			spr.region_rect = Rect2(col_idx * 16, 15 * 16, 16, 16)
			spr.position = Vector2(0, -6)
			fence.add_child(spr)
			_ysort.add_child(fence)


func _spawn_groves_and_trees(map_data: Dictionary) -> void:
	var tex := load(TEX_SV)
	var wind_shader := load(WIND_SHADER_PATH)

	# Overlapping forest groves along borders
	for g in map_data.get("groves", []):
		var gx := int(g["x"]) * 16
		var gy := int(g["y"]) * 16
		var is_teal := str(g.get("style", "emerald")) == "teal"
		var sx := 9 if is_teal else 9
		var sy := 15 if is_teal else 18
		var sw := 5 if is_teal else 5
		var sh := 3

		var grove := StaticBody2D.new()
		grove.position = Vector2(gx + sw * 8, gy + sh * 16 - 4)
		grove.collision_layer = 1

		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(sw * 16 - 8, 16)
		col.shape = shape
		col.position = Vector2(0, -6)
		grove.add_child(col)

		var spr := Sprite2D.new()
		spr.texture = tex
		spr.region_enabled = true
		spr.region_rect = Rect2(sx * 16, sy * 16, sw * 16, sh * 16)
		spr.position = Vector2(0, -sh * 8 + 4)
		var mat := ShaderMaterial.new()
		mat.shader = wind_shader
		mat.set_shader_parameter("phase_offset", float(gx) * 0.04)
		spr.material = mat
		grove.add_child(spr)
		_ysort.add_child(grove)

	# Individual varied trees (rows 12..14 = 48px tall; small tree = rows 13..14 = 32px)
	var tree_coords := {
		"lime": Rect2(9 * 16, 12 * 16, 32, 48),
		"emerald": Rect2(11 * 16, 12 * 16, 32, 48),
		"teal": Rect2(13 * 16, 12 * 16, 32, 48),
		"small": Rect2(17 * 16, 13 * 16, 32, 32),
	}
	for t in map_data.get("trees", []):
		var style := str(t.get("style", "emerald"))
		var tx := int(t["x"]) * 16 + 16
		var ty := int(t["y"]) * 16 + 28

		var tree := StaticBody2D.new()
		tree.position = Vector2(tx, ty)
		tree.collision_layer = 1

		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 6.0
		col.shape = shape
		col.position = Vector2(0, -3)
		tree.add_child(col)

		var rect: Rect2 = tree_coords.get(style, tree_coords["emerald"])
		var spr := Sprite2D.new()
		spr.texture = tex
		spr.region_enabled = true
		spr.region_rect = rect
		spr.position = Vector2(0, -rect.size.y * 0.5 + 2.0)
		var mat := ShaderMaterial.new()
		mat.shader = wind_shader
		mat.set_shader_parameter("phase_offset", float(tx + ty) * 0.04)
		spr.material = mat
		tree.add_child(spr)
		_ysort.add_child(tree)


func _spawn_props(map_data: Dictionary) -> void:
	var tex := load(TEX_SV)
	for p in map_data.get("props", []):
		var pw := int(p.get("w", 16))
		var ph := int(p.get("h", 16))
		var px := int(p["x"]) * 16 + pw * 0.5
		var py := int(p["y"]) * 16 + ph - 4
		var tile_arr: Array = p.get("tile", [7, 13])

		var prop := StaticBody2D.new()
		prop.position = Vector2(px, py)
		prop.collision_layer = 1 if bool(p.get("solid", false)) else 0

		if bool(p.get("solid", false)):
			var col := CollisionShape2D.new()
			var shape := RectangleShape2D.new()
			shape.size = Vector2(maxf(10.0, pw - 4.0), 8.0)
			col.shape = shape
			col.position = Vector2(0, -3)
			prop.add_child(col)

		var spr := Sprite2D.new()
		spr.texture = tex
		spr.region_enabled = true
		spr.region_rect = Rect2(int(tile_arr[0]) * 16, int(tile_arr[1]) * 16, pw, ph)
		spr.position = Vector2(0, -ph * 0.5 + 2.0)
		prop.add_child(spr)
		_ysort.add_child(prop)


func _spawn_campfire(map_data: Dictionary) -> void:
	var cf: Dictionary = map_data.get("campfire", {})
	if cf.is_empty():
		return
	var pos := Vector2(int(cf["x"]) * 16 + 8, int(cf["y"]) * 16 + 10)
	_campfire_pos = pos + Vector2(0, -4)

	var body := StaticBody2D.new()
	body.position = pos
	body.collision_layer = 1
	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 6.0
	col.shape = shape
	col.position = Vector2(0, -2)
	body.add_child(col)

	_campfire_spr = Sprite2D.new()
	_campfire_spr.texture = load(TEX_CAMPFIRE)
	_campfire_spr.hframes = 4
	_campfire_spr.position = Vector2(0, -6)
	body.add_child(_campfire_spr)

	# Rising cozy embers
	var embers := CPUParticles2D.new()
	embers.position = Vector2(0, -8)
	embers.amount = 5
	embers.lifetime = 0.9
	embers.gravity = Vector2(0, -14.0)
	embers.initial_velocity_min = 2.0
	embers.initial_velocity_max = 5.0
	embers.scale_amount_min = 1.0
	embers.scale_amount_max = 1.6
	embers.color = Color(1.0, 0.72, 0.28, 0.9)
	SparkleFx.style(embers, "ember")
	body.add_child(embers)

	_ysort.add_child(body)


func _spawn_nest_and_pie(map_data: Dictionary) -> void:
	var nest_cfg: Dictionary = map_data.get("nest", {})
	if not nest_cfg.is_empty():
		var ns := Sprite2D.new()
		ns.texture = load(TEX_NEST)
		ns.region_enabled = true
		ns.region_rect = Rect2(48, 0, 16, 16)  # Empty cozy straw nest
		ns.position = Vector2(int(nest_cfg["x"]) * 16 + 8, int(nest_cfg["y"]) * 16 + 8)
		_ysort.add_child(ns)

	var pie_cfg: Dictionary = map_data.get("pie_stump", {})
	if not pie_cfg.is_empty():
		var px := int(pie_cfg["x"]) * 16 + 8
		var py := int(pie_cfg["y"]) * 16 + 12

		var stump := StaticBody2D.new()
		stump.position = Vector2(px, py)
		stump.collision_layer = 1
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(12, 8)
		col.shape = shape
		col.position = Vector2(0, -3)
		stump.add_child(col)

		var s_spr := Sprite2D.new()
		s_spr.texture = load(TEX_SV)
		s_spr.region_enabled = true
		s_spr.region_rect = Rect2(3 * 16, 15 * 16, 16, 16)
		s_spr.position = Vector2(0, -4)
		stump.add_child(s_spr)

		var pie := Sprite2D.new()
		pie.texture = load(TEX_PIE)
		pie.scale = Vector2(0.42, 0.42)
		pie.position = Vector2(0, -11)
		stump.add_child(pie)
		_ysort.add_child(stump)


func _spawn_bushes(map_data: Dictionary) -> void:
	for b in map_data.get("bushes", []):
		var bush := BerryBush.new()
		bush.item_id = str(b.get("item_id", "cloudberry"))
		bush.position = Vector2(int(b["x"]) * 16 + 8, int(b["y"]) * 16 + 12)
		_ysort.add_child(bush)


func _spawn_wash_tub(map_data: Dictionary) -> void:
	var wt: Dictionary = map_data.get("wash_tub", {})
	if wt.is_empty():
		return
	var tub := WashTub.new()
	tub.position = Vector2(int(wt["x"]) * 16 + 16, int(wt["y"]) * 16 + 16)
	_wash_tub_pos = tub.position + Vector2(0, -10)
	_ysort.add_child(tub)


func _spawn_npcs(map_data: Dictionary) -> void:
	for n in map_data.get("npcs", []):
		var npc := NpcPopushok.new()
		var npc_id := str(n["id"])
		npc.name = "Npc_%s" % npc_id
		npc.species_id = npc_id
		npc.dialogue_id = str(n.get("dialogue", "snezhik_greet"))
		npc.position = Vector2(int(n["x"]) * 16 + 8, int(n["y"]) * 16 + 8)
		_ysort.add_child(npc)
		if npc_id == "snezhik":
			_snezhik = npc
		elif npc_id == "royal_popuh":
			_royal = npc


func _spawn_player(map_data: Dictionary) -> void:
	var sp: Dictionary = map_data.get("player_spawn", {"x": 9, "y": 9})
	player = PlayerPopushok.new()
	player.name = "PlayerPopushok"
	player.position = Vector2(int(sp["x"]) * 16 + 8, int(sp["y"]) * 16 + 8)
	_ysort.add_child(player)

	var cam := Camera2D.new()
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = _map_w * 16
	cam.limit_bottom = _map_h * 16
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 8.0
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
		z = maxf(4.0, maxf(vp.x / 448.0, vp.y / 304.0))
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
	_falling_leaves.position = Vector2(w * 0.45, 24.0)
	_falling_leaves.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_falling_leaves.emission_rect_extents = Vector2(w * 0.44, 16.0)
	_falling_leaves.amount = 12
	_falling_leaves.lifetime = 6.5
	_falling_leaves.gravity = Vector2(5.0, 9.0)
	_falling_leaves.initial_velocity_min = 2.0
	_falling_leaves.initial_velocity_max = 6.0
	_falling_leaves.scale_amount_min = 1.5
	_falling_leaves.scale_amount_max = 2.0
	_falling_leaves.color = Color(0.76, 0.88, 0.52, 0.85)
	SparkleFx.style(_falling_leaves, "petal")
	_falling_leaves.emitting = true
	add_child(_falling_leaves)

	_fireflies = CPUParticles2D.new()
	_fireflies.z_index = 15
	_fireflies.position = Vector2(w * 0.5, h * 0.5)
	_fireflies.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_fireflies.emission_rect_extents = Vector2(w * 0.45, h * 0.42)
	_fireflies.amount = 26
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

	if _campfire_spr != null:
		_campfire_spr.frame = int(floor(_clock * 7.5)) % 4

	var wave_frame := int(floor(_clock * 3.0)) % 14
	for i in range(_wave_sprites.size()):
		_wave_sprites[i].frame = (wave_frame + i * 4) % 14

	if _cloud_layer != null:
		var cl := _cloud_layer as CloudShadowLayer
		cl.drift_x += delta * 7.5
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
	if vp_size.x > 0.0 and vp_size.y > 0.0:
		_light_mat.set_shader_parameter("u_virtual_res", vp_size / maxf(0.5, _zoom_level))
	_light_mat.set_shader_parameter("u_night_mix", night_mix)
	_light_mat.set_shader_parameter("u_dusk_mix", dusk_mix)
	_light_mat.set_shader_parameter("u_wipe_progress", _wipe_timer)

	var flicker := 0.92 + 0.08 * sin(floorf(_clock * 7.0) * 2.3)

	var pos_rad: Array[Vector4] = []
	var cols: Array[Vector4] = []

	var cp := _world_to_virtual(_campfire_pos)
	pos_rad.append(Vector4(cp.x, cp.y, 46.0, 1.0 * flicker))
	cols.append(Vector4(1.0, 0.72, 0.30, 1.0))

	var kp := _world_to_virtual(_keeper_win_pos)
	pos_rad.append(Vector4(kp.x, kp.y, 34.0, 0.92))
	cols.append(Vector4(1.0, 0.84, 0.44, 1.0))

	var tp := _world_to_virtual(_wash_tub_pos)
	pos_rad.append(Vector4(tp.x, tp.y, 26.0, 0.80))
	cols.append(Vector4(0.90, 0.88, 0.62, 1.0))

	if _snezhik != null:
		var sp := _world_to_virtual(_snezhik.global_position + Vector2(0, -14))
		pos_rad.append(Vector4(sp.x, sp.y, 28.0, 0.95))
		cols.append(Vector4(0.58, 0.88, 1.0, 1.0))
	else:
		pos_rad.append(Vector4.ZERO)
		cols.append(Vector4.ZERO)

	if player != null:
		var pp := _world_to_virtual(player.global_position + Vector2(0, -10))
		pos_rad.append(Vector4(pp.x, pp.y, 24.0, 0.75))
		cols.append(Vector4(1.0, 0.94, 0.78, 1.0))
	else:
		pos_rad.append(Vector4.ZERO)
		cols.append(Vector4.ZERO)

	if _royal != null:
		var rp := _world_to_virtual(_royal.global_position + Vector2(0, -12))
		pos_rad.append(Vector4(rp.x, rp.y, 20.0, 0.68))
		cols.append(Vector4(1.0, 0.84, 0.42, 1.0))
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
