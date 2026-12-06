class_name AmbientWildlife
extends Node2D

## Living woodland ambiance: colorful butterflies, hopping/startling songbirds,
## dragonflies near water, fuzzy bumblebees, drifting dandelion fluff, and night luna-moths.

const WILDLIFE_DIR := "res://assets/original/wildlife/"
const BUTTERFLY_TYPES := ["swallowtail", "peacock", "brimstone", "white", "blue"]
const BIRD_TYPES := ["tit", "robin", "bullfinch", "bluetit"]


class GroundDotShadow extends Node2D:
	var rx: float = 4.0
	var ry: float = 2.0

	func _draw() -> void:
		draw_rect(Rect2(-rx, -ry * 0.5, rx * 2.0, ry), Color(0.08, 0.20, 0.07, 0.26))


var _player: Node2D
var _map_size: Vector2 = Vector2(832.0, 576.0)
var _flower_spots: Array[Vector2] = []
var _water_spots: Array[Vector2] = []
var _lamp_spots: Array[Vector2] = []
var _perch_spots: Array[Vector2] = []

var _tex_cache: Dictionary = {}
var _butterflies: Array[Dictionary] = []
var _birds: Array[Dictionary] = []
var _soar_birds: Array[Dictionary] = []
var _dragonflies: Array[Dictionary] = []
var _bees: Array[Dictionary] = []
var _moths: Array[Dictionary] = []
var _seeds: Array[Dictionary] = []

var _is_night: bool = false
var _day_alpha: float = 1.0
var _night_alpha: float = 0.0
var _clock: float = 0.0


func _load_tex(fname: String) -> Texture2D:
	if not _tex_cache.has(fname):
		var path := "%s%s" % [WILDLIFE_DIR, fname]
		_tex_cache[fname] = load(path) if ResourceLoader.exists(path) else null
	return _tex_cache[fname] as Texture2D


func setup(map_data: Dictionary, player_ref: Node2D, map_size: Vector2) -> void:
	_player = player_ref
	_map_size = map_size
	_collect_anchor_points(map_data)
	_spawn_butterflies()
	_spawn_birds()
	_spawn_soaring_birds()
	_spawn_dragonflies()
	_spawn_bees()
	_spawn_moths()
	_spawn_seeds()


func set_night(is_night: bool) -> void:
	_is_night = is_night


func _collect_anchor_points(map_data: Dictionary) -> void:
	for wf in map_data.get("wildflowers", []):
		_flower_spots.append(Vector2(float(wf["x"]), float(wf["y"]) - 4.0))
	for db in map_data.get("deco_bushes", []):
		_flower_spots.append(Vector2(float(db["x"]), float(db["y"]) - 8.0))
	for b in map_data.get("bushes", []):
		_flower_spots.append(Vector2(float(b["x"]), float(b["y"]) - 8.0))
	if _flower_spots.is_empty():
		_flower_spots.append(Vector2(360.0, 280.0))

	var wt: Dictionary = map_data.get("wash_tub", {})
	if not wt.is_empty():
		_water_spots.append(Vector2(float(wt["x"]), float(wt["y"]) - 6.0))
	for wtb in map_data.get("wash_tubs", []):
		_water_spots.append(Vector2(float(wtb["x"]), float(wtb["y"]) - 6.0))
	for pnd in map_data.get("ponds", []):
		_water_spots.append(Vector2(float(pnd["x"]), float(pnd["y"]) - 8.0))
	if _water_spots.is_empty():
		_water_spots.append(_map_size * 0.5)

	for ln in map_data.get("lanterns", []):
		_lamp_spots.append(Vector2(float(ln["x"]), float(ln["y"]) - 24.0))
	for lm in map_data.get("landmarks", []):
		if (lm as Dictionary).has("light"):
			_lamp_spots.append(Vector2(float(lm["x"]), float(lm["y"]) - 18.0))
	var cf: Dictionary = map_data.get("campfire", {})
	if not cf.is_empty():
		_lamp_spots.append(Vector2(float(cf["x"]), float(cf["y"]) - 14.0))
	if _lamp_spots.is_empty():
		_lamp_spots.append(_map_size * 0.5)

	# Quiet grass clearings & nest roof spots for songbirds
	for nd in map_data.get("nests", []):
		_perch_spots.append(Vector2(float(nd["x"]) + randf_range(-26.0, 26.0), float(nd["y"]) + 14.0))
	for _i in range(14):
		_perch_spots.append(_rand_village_pos(72.0))


func _rand_village_pos(margin: float = 48.0) -> Vector2:
	return Vector2(
		randf_range(margin, maxf(margin + 10.0, _map_size.x - margin)),
		randf_range(margin, maxf(margin + 10.0, _map_size.y - margin))
	)


func _make_critter_node(z_idx: int, shadow_rx: float = 3.5) -> Dictionary:
	var holder := Node2D.new()
	holder.z_index = z_idx
	add_child(holder)

	var shadow := GroundDotShadow.new()
	shadow.rx = shadow_rx
	shadow.ry = maxf(1.5, shadow_rx * 0.45)
	holder.add_child(shadow)

	var spr := Sprite2D.new()
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	holder.add_child(spr)
	return {"node": holder, "shadow": shadow, "spr": spr}


func _spawn_butterflies() -> void:
	for i in range(6):
		var sp: String = BUTTERFLY_TYPES[i % BUTTERFLY_TYPES.size()]
		var n := _make_critter_node(11, 3.0)
		var start: Vector2 = _flower_spots[randi() % _flower_spots.size()] + Vector2(randf_range(-24.0, 24.0), randf_range(-16.0, 16.0))
		(n["node"] as Node2D).position = start
		_butterflies.append({
			"node": n["node"],
			"shadow": n["shadow"],
			"spr": n["spr"],
			"t0": _load_tex("butterfly_%s_0.png" % sp),
			"t1": _load_tex("butterfly_%s_1.png" % sp),
			"t2": _load_tex("butterfly_%s_2.png" % sp),
			"pos": start,
			"target": _pick_flower_target(),
			"alt": randf_range(7.0, 14.0),
			"speed": randf_range(14.0, 22.0),
			"rest_timer": randf_range(0.0, 3.0),
			"phase": randf_range(0.0, TAU),
			"flap_rate": randf_range(3.2, 4.8),
			"glide_timer": randf_range(0.2, 1.4),
		})


func _pick_flower_target() -> Vector2:
	if not _flower_spots.is_empty() and randf() < 0.78:
		var base: Vector2 = _flower_spots[randi() % _flower_spots.size()]
		return (base + Vector2(randf_range(-22.0, 22.0), randf_range(-16.0, 16.0))).clamp(Vector2(36.0, 48.0), _map_size - Vector2(36.0, 28.0))
	return _rand_village_pos(44.0)


func _spawn_birds() -> void:
	for i in range(8):
		var sp: String = BIRD_TYPES[i % BIRD_TYPES.size()]
		var n := _make_critter_node(12, 4.5)
		var start: Vector2 = _perch_spots[i % _perch_spots.size()]
		(n["node"] as Node2D).position = start
		_birds.append({
			"node": n["node"],
			"shadow": n["shadow"],
			"spr": n["spr"],
			"idle": _load_tex("bird_%s_idle.png" % sp),
			"peck": _load_tex("bird_%s_peck.png" % sp),
			"fly0": _load_tex("bird_%s_fly0.png" % sp),
			"fly1": _load_tex("bird_%s_fly1.png" % sp),
			"pos": start,
			"start_pos": start,
			"target": start,
			"state": "idle", # idle | peck | hop | fly
			"timer": randf_range(1.2, 4.0),
			"flight_t": 0.0,
			"flight_dur": 1.0,
			"alt": 0.0,
			"facing_left": randf() < 0.5,
			"peck_phase": randf_range(0.0, TAU),
		})


func _spawn_soaring_birds() -> void:
	for i in range(3):
		var sp: String = BIRD_TYPES[(i * 2 + 1) % BIRD_TYPES.size()]
		var n := _make_critter_node(16, 4.0)
		var start_x := -40.0 if (i % 2 == 0) else _map_size.x + 40.0
		var y_base := 180.0 + float(i) * 320.0
		var pos := Vector2(start_x, y_base)
		(n["node"] as Node2D).position = pos
		_soar_birds.append({
			"node": n["node"],
			"shadow": n["shadow"],
			"spr": n["spr"],
			"fly0": _load_tex("bird_%s_fly0.png" % sp),
			"fly1": _load_tex("bird_%s_fly1.png" % sp),
			"pos": pos,
			"dir": 1.0 if (i % 2 == 0) else -1.0,
			"speed": randf_range(46.0, 62.0),
			"alt": randf_range(50.0, 68.0),
			"phase": randf_range(0.0, TAU),
			"wait_timer": float(i) * 3.8,
		})


func _spawn_dragonflies() -> void:
	for i in range(4):
		var n := _make_critter_node(11, 2.5)
		var anchor: Vector2 = _water_spots[i % _water_spots.size()]
		(n["node"] as Node2D).position = anchor
		_dragonflies.append({
			"node": n["node"],
			"shadow": n["shadow"],
			"spr": n["spr"],
			"t0": _load_tex("dragonfly_0.png"),
			"t1": _load_tex("dragonfly_1.png"),
			"home": anchor,
			"pos": anchor,
			"target": anchor + Vector2(20.0, -8.0),
			"wait_timer": randf_range(0.4, 1.8),
			"alt": randf_range(9.0, 14.0),
			"phase": randf_range(0.0, TAU),
		})


func _spawn_bees() -> void:
	for i in range(4):
		var n := _make_critter_node(11, 2.0)
		var anchor: Vector2 = _flower_spots[(i * 5) % _flower_spots.size()]
		_bees.append({
			"node": n["node"],
			"shadow": n["shadow"],
			"spr": n["spr"],
			"t0": _load_tex("bumblebee_0.png"),
			"t1": _load_tex("bumblebee_1.png"),
			"anchor": anchor,
			"phase": randf_range(0.0, TAU),
			"speed": randf_range(1.6, 2.3),
			"radius": Vector2(randf_range(16.0, 26.0), randf_range(10.0, 16.0)),
		})


func _spawn_moths() -> void:
	for i in range(7):
		var n := _make_critter_node(14, 2.2)
		var anchor: Vector2 = _lamp_spots[i % _lamp_spots.size()]
		var spr := n["spr"] as Sprite2D
		spr.modulate = Color(1.0, 0.98, 0.84, 1.0)
		_moths.append({
			"node": n["node"],
			"shadow": n["shadow"],
			"spr": spr,
			"t0": _load_tex("moth_luna_0.png"),
			"t1": _load_tex("moth_luna_1.png"),
			"anchor": anchor,
			"phase": randf_range(0.0, TAU),
			"speed": randf_range(1.8, 2.8),
			"radius": Vector2(randf_range(12.0, 22.0), randf_range(7.0, 13.0)),
		})


func _spawn_seeds() -> void:
	var stex := _load_tex("dandelion_seed.png")
	for _i in range(10):
		var spr := Sprite2D.new()
		spr.texture = stex
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.z_index = 13
		spr.modulate = Color(1.0, 1.0, 0.96, 0.82)
		var pos := _rand_village_pos(16.0)
		spr.position = pos
		add_child(spr)
		_seeds.append({
			"spr": spr,
			"pos": pos,
			"vx": randf_range(6.0, 12.0),
			"vy": randf_range(-2.0, 3.5),
			"phase": randf_range(0.0, TAU),
		})


func _process(delta: float) -> void:
	_clock += delta
	var target_day := 0.0 if _is_night else 1.0
	var target_night := 1.0 if _is_night else 0.0
	_day_alpha = move_toward(_day_alpha, target_day, delta * 1.1)
	_night_alpha = move_toward(_night_alpha, target_night, delta * 1.1)

	var ppos := _player.global_position if _player != null else Vector2(-9999.0, -9999.0)

	if _day_alpha > 0.02:
		_update_butterflies(delta, ppos)
		_update_birds(delta, ppos)
		_update_soaring_birds(delta)
		_update_dragonflies(delta)
		_update_bees()
	else:
		_set_group_visible(_butterflies, false)
		_set_group_visible(_birds, false)
		_set_group_visible(_soar_birds, false)
		_set_group_visible(_dragonflies, false)
		_set_group_visible(_bees, false)

	if _night_alpha > 0.02:
		_update_moths()
	else:
		_set_group_visible(_moths, false)

	_update_seeds(delta)


func _set_group_visible(arr: Array[Dictionary], vis: bool) -> void:
	for item in arr:
		(item["node"] as Node2D).visible = vis


func _update_butterflies(delta: float, ppos: Vector2) -> void:
	for b in _butterflies:
		var holder := b["node"] as Node2D
		var spr := b["spr"] as Sprite2D
		var shadow := b["shadow"] as Node2D
		holder.visible = true
		holder.modulate.a = _day_alpha

		var pos := b["pos"] as Vector2
		if pos.distance_to(ppos) < 36.0 and float(b["rest_timer"]) > 0.0:
			b["rest_timer"] = 0.0
			var away := (pos - ppos).normalized()
			if away == Vector2.ZERO:
				away = Vector2.RIGHT
			b["target"] = (pos + away * randf_range(42.0, 74.0)).clamp(Vector2(36.0, 48.0), _map_size - Vector2(36.0, 28.0))

		var resting := float(b["rest_timer"]) > 0.0
		if resting:
			b["rest_timer"] = float(b["rest_timer"]) - delta
			# Gentle slow wing sunning: mostly softly folded (_2) with occasional half-open (_1)
			spr.texture = b["t1"] if sin(_clock * 1.1 + float(b["phase"])) > 0.78 else b["t2"]
			spr.position = Vector2(0.0, -4.0)
			shadow.modulate.a = 0.25
		else:
			var target := b["target"] as Vector2
			var to_t := target - pos
			if to_t.length() < 4.0:
				if randf() < 0.65:
					b["rest_timer"] = randf_range(2.8, 5.8)
				b["target"] = _pick_flower_target()
			else:
				var dir := to_t.normalized()
				var sway := Vector2(-dir.y, dir.x) * sin(_clock * 2.8 + float(b["phase"])) * 7.0
				pos += (dir * float(b["speed"]) + sway) * delta
				pos = pos.clamp(Vector2(28.0, 36.0), _map_size - Vector2(28.0, 24.0))
				b["pos"] = pos
				spr.flip_h = dir.x < -0.1
			var bob := sin(_clock * 3.4 + float(b["phase"])) * 2.2
			spr.position = Vector2(0.0, -(float(b["alt"]) + bob))
			# Calm 3-frame wing cycle (0 -> 1 -> 2 -> 1) with natural open-wing glides!
			b["glide_timer"] = float(b["glide_timer"]) - delta
			if float(b["glide_timer"]) < -0.55:
				b["glide_timer"] = randf_range(1.1, 2.2)
			if float(b["glide_timer"]) <= 0.0:
				spr.texture = b["t0"]
			else:
				var cyc := int(floor(fmod(_clock * float(b["flap_rate"]) + float(b["phase"]), 4.0)))
				if cyc == 0:
					spr.texture = b["t0"]
				elif cyc == 2:
					spr.texture = b["t2"]
				else:
					spr.texture = b["t1"]
			shadow.modulate.a = 0.72

		holder.position = Vector2(roundf(pos.x), roundf(pos.y))


func _update_birds(delta: float, ppos: Vector2) -> void:
	for bird in _birds:
		var holder := bird["node"] as Node2D
		var spr := bird["spr"] as Sprite2D
		var shadow := bird["shadow"] as Node2D
		holder.visible = true
		holder.modulate.a = _day_alpha

		var pos := bird["pos"] as Vector2
		var st := str(bird["state"])

		# Startle into flight if Popushok runs close
		if st != "fly" and pos.distance_to(ppos) < 42.0:
			_start_bird_flight(bird, ppos)
			st = "fly"

		if st == "idle":
			bird["timer"] = float(bird["timer"]) - delta
			spr.texture = bird["idle"]
			spr.position = Vector2(0.0, -4.0)
			shadow.scale = Vector2.ONE
			if float(bird["timer"]) <= 0.0:
				var roll := randf()
				if roll < 0.45:
					bird["state"] = "peck"
					bird["timer"] = randf_range(1.1, 2.4)
				elif roll < 0.85:
					bird["state"] = "hop"
					bird["start_pos"] = pos
					bird["target"] = (pos + Vector2(randf_range(-20.0, 20.0), randf_range(-10.0, 10.0))).clamp(Vector2(44.0, 56.0), _map_size - Vector2(44.0, 32.0))
					bird["facing_left"] = (bird["target"] as Vector2).x < pos.x
					bird["flight_t"] = 0.0
					bird["flight_dur"] = 0.34
				else:
					_start_bird_flight(bird, Vector2(-9999.0, -9999.0))
		elif st == "peck":
			bird["timer"] = float(bird["timer"]) - delta
			spr.texture = bird["peck"] if fmod(_clock * 4.2 + float(bird["peck_phase"]), 1.0) < 0.55 else bird["idle"]
			spr.position = Vector2(0.0, -4.0)
			shadow.scale = Vector2.ONE
			if float(bird["timer"]) <= 0.0:
				bird["state"] = "idle"
				bird["timer"] = randf_range(0.8, 2.2)
		elif st == "hop":
			bird["flight_t"] = float(bird["flight_t"]) + delta / float(bird["flight_dur"])
			var t := clampf(float(bird["flight_t"]), 0.0, 1.0)
			pos = (bird["start_pos"] as Vector2).lerp(bird["target"] as Vector2, t)
			bird["pos"] = pos
			var arc := sin(t * PI) * 5.0
			spr.texture = bird["idle"]
			spr.position = Vector2(0.0, -4.0 - arc)
			shadow.scale = Vector2.ONE * (1.0 - 0.25 * sin(t * PI))
			if t >= 1.0:
				bird["state"] = "idle"
				bird["timer"] = randf_range(1.0, 2.8)
		elif st == "fly":
			bird["flight_t"] = float(bird["flight_t"]) + delta / float(bird["flight_dur"])
			var t := clampf(float(bird["flight_t"]), 0.0, 1.0)
			pos = (bird["start_pos"] as Vector2).lerp(bird["target"] as Vector2, t)
			bird["pos"] = pos
			var arc := sin(t * PI) * 42.0
			spr.texture = bird["fly0"] if fmod(_clock * 11.0, 1.0) < 0.5 else bird["fly1"]
			spr.position = Vector2(0.0, -4.0 - arc)
			shadow.scale = Vector2.ONE * clampf(1.0 - arc / 65.0, 0.45, 1.0)
			if t >= 1.0:
				bird["state"] = "idle"
				bird["timer"] = randf_range(2.4, 5.2)

		spr.flip_h = bool(bird["facing_left"])
		holder.position = Vector2(roundf(pos.x), roundf(pos.y))


func _start_bird_flight(bird: Dictionary, avoid_pos: Vector2) -> void:
	var pos := bird["pos"] as Vector2
	var dest := _perch_spots[randi() % _perch_spots.size()]
	if avoid_pos.x > -1000.0:
		for _try in range(4):
			var cand := _rand_village_pos(54.0)
			if cand.distance_to(avoid_pos) > 120.0:
				dest = cand
				break
	bird["state"] = "fly"
	bird["start_pos"] = pos
	bird["target"] = dest
	bird["facing_left"] = dest.x < pos.x
	bird["flight_t"] = 0.0
	bird["flight_dur"] = clampf(pos.distance_to(dest) / 92.0, 0.9, 2.8)


func _update_soaring_birds(delta: float) -> void:
	for sb in _soar_birds:
		var holder := sb["node"] as Node2D
		var spr := sb["spr"] as Sprite2D
		var shadow := sb["shadow"] as Node2D
		if float(sb["wait_timer"]) > 0.0:
			sb["wait_timer"] = float(sb["wait_timer"]) - delta
			holder.visible = false
			continue
		holder.visible = true
		holder.modulate.a = _day_alpha
		var pos := sb["pos"] as Vector2
		var dir := float(sb["dir"])
		pos.x += dir * float(sb["speed"]) * delta
		pos.y += sin(_clock * 1.1 + float(sb["phase"])) * 10.0 * delta
		sb["pos"] = pos

		var out_right := dir > 0.0 and pos.x > _map_size.x + 56.0
		var out_left := dir < 0.0 and pos.x < -56.0
		if out_right or out_left:
			sb["dir"] = -dir
			pos.x = -48.0 if (-dir) > 0.0 else _map_size.x + 48.0
			pos.y = randf_range(90.0, _map_size.y - 90.0)
			sb["pos"] = pos
			sb["wait_timer"] = randf_range(3.0, 7.5)
			continue

		spr.flip_h = dir < 0.0
		var glide := sin(_clock * 1.6 + float(sb["phase"])) > 0.35
		spr.texture = sb["fly1"] if glide else (sb["fly0"] if fmod(_clock * 7.5, 1.0) < 0.5 else sb["fly1"])
		spr.position = Vector2(0.0, -float(sb["alt"]))
		shadow.modulate.a = 0.45
		holder.position = Vector2(roundf(pos.x), roundf(pos.y))


func _update_dragonflies(delta: float) -> void:
	for df in _dragonflies:
		var holder := df["node"] as Node2D
		var spr := df["spr"] as Sprite2D
		holder.visible = true
		holder.modulate.a = _day_alpha

		var pos := df["pos"] as Vector2
		if float(df["wait_timer"]) > 0.0:
			df["wait_timer"] = float(df["wait_timer"]) - delta
		else:
			var target := df["target"] as Vector2
			var to_t := target - pos
			if to_t.length() < 3.0:
				df["wait_timer"] = randf_range(0.7, 2.0)
				df["target"] = ((df["home"] as Vector2) + Vector2(randf_range(-48.0, 48.0), randf_range(-28.0, 28.0))).clamp(Vector2(36.0, 48.0), _map_size - Vector2(36.0, 28.0))
			else:
				var dir := to_t.normalized()
				pos += dir * 68.0 * delta
				df["pos"] = pos
				spr.flip_h = dir.x < 0.0

		var bob := sin(_clock * 7.0 + float(df["phase"])) * 1.5
		spr.position = Vector2(0.0, -(float(df["alt"]) + bob))
		spr.texture = df["t0"] if fmod(_clock * 18.0 + float(df["phase"]), 1.0) < 0.5 else df["t1"]
		holder.position = Vector2(roundf(pos.x), roundf(pos.y))


func _update_bees() -> void:
	for bee in _bees:
		var holder := bee["node"] as Node2D
		var spr := bee["spr"] as Sprite2D
		holder.visible = true
		holder.modulate.a = _day_alpha
		var t := _clock * float(bee["speed"]) + float(bee["phase"])
		var rad := bee["radius"] as Vector2
		var anchor := bee["anchor"] as Vector2
		var dx := sin(t) * rad.x
		var dy := sin(t * 2.0) * rad.y * 0.65
		var vx := cos(t) * rad.x
		spr.flip_h = vx < 0.0
		spr.position = Vector2(0.0, -9.0 + sin(t * 4.0) * 1.5)
		spr.texture = bee["t0"] if fmod(_clock * 16.0, 1.0) < 0.5 else bee["t1"]
		holder.position = Vector2(roundf(anchor.x + dx), roundf(anchor.y + dy))


func _update_moths() -> void:
	for m in _moths:
		var holder := m["node"] as Node2D
		var spr := m["spr"] as Sprite2D
		holder.visible = true
		holder.modulate.a = _night_alpha
		var t := _clock * float(m["speed"]) + float(m["phase"])
		var rad := m["radius"] as Vector2
		var anchor := m["anchor"] as Vector2
		var ox := cos(t) * rad.x
		var oy := sin(t * 1.3) * rad.y
		spr.flip_h = -sin(t) < 0.0
		spr.position = Vector2(0.0, -8.0 + sin(t * 3.0) * 2.0)
		spr.texture = m["t0"] if fmod(_clock * 9.0 + float(m["phase"]), 1.0) < 0.55 else m["t1"]
		holder.position = Vector2(roundf(anchor.x + ox), roundf(anchor.y + oy))


func _update_seeds(delta: float) -> void:
	for s in _seeds:
		var spr := s["spr"] as Sprite2D
		var pos := s["pos"] as Vector2
		pos.x += float(s["vx"]) * delta
		pos.y += (float(s["vy"]) + sin(_clock * 1.6 + float(s["phase"])) * 4.0) * delta
		if pos.x > _map_size.x + 12.0:
			pos.x = -12.0
			pos.y = randf_range(24.0, _map_size.y - 24.0)
		if pos.y < 12.0:
			pos.y = _map_size.y - 16.0
		elif pos.y > _map_size.y - 12.0:
			pos.y = 16.0
		s["pos"] = pos
		spr.position = Vector2(roundf(pos.x), roundf(pos.y))
		spr.modulate.a = 0.45 if _is_night else 0.82
