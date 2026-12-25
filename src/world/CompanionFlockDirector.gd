class_name CompanionFlockDirector
extends Node2D

## «Пушистая стайка» — Up to 2 Live 3D Companion Followers + Active World Superpowers.
## Spawns crisp 8-direction PopushokVisual wingmen behind/beside the player and runs
## real, visible superpower behaviors for all 6 companions in PopuhovoVillageScene.

const MAX_FLOCK_SIZE: int = 2
const MINT_SCAN_INTERVAL: float = 2.2
const MINT_SCAN_RADIUS: float = 150.0
const SNEZHIK_PULSE_INTERVAL: float = 6.0
const BLUEBERRY_SPARK_INTERVAL: float = 4.5
const MIDNIGHT_SHIELD_INTERVAL: float = 8.0


# ==============================================================================
# FOLLOWER UNDERLAY: PULSING AURA RING + FLOATING PIXEL SPARKLES / HEARTS
# ==============================================================================
class CompanionAuraUnderlay extends Node2D:
	var aura_color: Color = Color(0.75, 0.90, 1.0, 0.92)
	var is_flying_mode: bool = false
	var is_dashing_mode: bool = false
	var clock: float = 0.0
	var _motes: Array[Dictionary] = []
	var _mote_timer: float = 0.7

	func _init() -> void:
		z_index = -2
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		clock = randf() * TAU

	func spawn_emote_mote(is_heart: bool = false) -> void:
		if _motes.size() >= 8:
			_motes.pop_front()
		_motes.append({
			"pos": Vector2(randf_range(-9.0, 9.0), -18.0 - randf_range(0.0, 4.0)),
			"vel": Vector2(randf_range(-4.0, 4.0), -11.0 - randf_range(0.0, 5.0)),
			"age": 0.0,
			"life": randf_range(0.95, 1.45),
			"is_heart": is_heart,
			"size": 2.0 if randf() < 0.5 else 1.0,
		})

	func step_fx(delta: float, is_moving_fast: bool) -> void:
		clock += delta
		_mote_timer -= delta * (1.5 if (is_moving_fast or is_dashing_mode) else 1.0)
		if _mote_timer <= 0.0:
			_mote_timer = randf_range(0.85, 1.85)
			spawn_emote_mote(randf() < 0.30)

		var idx: int = _motes.size() - 1
		while idx >= 0:
			var m: Dictionary = _motes[idx]
			var age: float = float(m.get("age", 0.0)) + delta
			var life: float = float(m.get("life", 1.0))
			if age >= life:
				_motes.remove_at(idx)
			else:
				m["age"] = age
				var p: Vector2 = m.get("pos", Vector2.ZERO) as Vector2
				var v: Vector2 = m.get("vel", Vector2.ZERO) as Vector2
				p += v * delta
				p.x += sin(clock * 4.2 + float(idx) * 1.7) * 5.0 * delta
				m["pos"] = p
			idx -= 1
		queue_redraw()

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), w, h), col)

	func _draw_pixel_heart(center: Vector2, col: Color) -> void:
		var cx: float = floorf(center.x)
		var cy: float = floorf(center.y)
		_px(cx - 2.0, cy - 2.0, 2.0, 2.0, col)
		_px(cx + 1.0, cy - 2.0, 2.0, 2.0, col)
		_px(cx - 3.0, cy - 1.0, 7.0, 2.0, col)
		_px(cx - 2.0, cy + 1.0, 5.0, 1.0, col)
		_px(cx - 1.0, cy + 2.0, 3.0, 1.0, col)
		_px(cx, cy + 3.0, 1.0, 1.0, col)

	func _draw_pixel_sparkle(center: Vector2, r: float, col: Color) -> void:
		var cx: float = floorf(center.x)
		var cy: float = floorf(center.y)
		var rad: float = maxf(1.0, floorf(r))
		_px(cx, cy - rad, 1.0, rad * 2.0 + 1.0, col)
		_px(cx - rad, cy, rad * 2.0 + 1.0, 1.0, col)
		_px(cx, cy, 1.0, 1.0, Color(1.0, 1.0, 1.0, col.a))

	func _draw() -> void:
		var pulse: float = 0.80 + 0.20 * sin(clock * 3.4)
		var rx: float = 12.5 if not is_dashing_mode else 14.5
		var ry: float = 5.2 if not is_dashing_mode else 6.0
		var ring_y: float = 2.0 if is_flying_mode else 0.5

		# Soft tinted aura floor glow ellipse
		var glow_col: Color = Color(aura_color.r, aura_color.g, aura_color.b, 0.20 * pulse)
		var rim_col: Color = Color(aura_color.r, aura_color.g, aura_color.b, 0.62 * pulse)
		var hi_col: Color = Color(minf(1.0, aura_color.r + 0.22), minf(1.0, aura_color.g + 0.22), minf(1.0, aura_color.b + 0.22), 0.85 * pulse)

		for dy in range(-int(ry), int(ry) + 1):
			var norm_y: float = float(dy) / maxf(1.0, ry)
			var half_w: float = floorf(rx * sqrt(maxf(0.0, 1.0 - norm_y * norm_y)))
			if half_w >= 1.0:
				_px(-half_w, ring_y + float(dy), half_w * 2.0, 1.0, glow_col)

		# Crisp rotating dotted superpower ring around feet
		var segs: int = 12
		for i in range(segs):
			var ang: float = clock * 1.35 + float(i) * (TAU / float(segs))
			var sx: float = cos(ang) * rx
			var sy: float = ring_y + sin(ang) * ry
			var dot_col: Color = hi_col if (i % 3 == 0) else rim_col
			var dot_sz: float = 2.0 if (i % 3 == 0) else 1.0
			_px(sx - dot_sz * 0.5, sy - dot_sz * 0.5, dot_sz, dot_sz, dot_col)

		# Floating pixel hearts & sparkles
		for m: Dictionary in _motes:
			var age: float = float(m.get("age", 0.0))
			var life: float = maxf(0.01, float(m.get("life", 1.0)))
			var t: float = clampf(age / life, 0.0, 1.0)
			var alpha: float = sin(t * PI)
			var pos: Vector2 = m.get("pos", Vector2.ZERO) as Vector2
			var is_heart: bool = bool(m.get("is_heart", false))
			if is_heart:
				var hcol: Color = Color(
					lerpf(aura_color.r, 1.0, 0.55),
					lerpf(aura_color.g, 0.52, 0.45),
					lerpf(aura_color.b, 0.72, 0.45),
					alpha * 0.90
				)
				_draw_pixel_heart(pos, hcol)
			else:
				var scol: Color = Color(
					minf(1.0, aura_color.r + 0.16),
					minf(1.0, aura_color.g + 0.16),
					minf(1.0, aura_color.b + 0.16),
					alpha * 0.92
				)
				_draw_pixel_sparkle(pos, float(m.get("size", 1.0)), scol)


# ==============================================================================
# LIVE 3D COMPANION FOLLOWER NODE
# ==============================================================================
class FlockCompanionFollower extends Node2D:
	var species_id: String = "snezhik"
	var slot_index: int = 0
	var flock_count: int = 1
	var aura_color: Color = Color(0.62, 0.90, 1.0, 0.92)
	var visual: PopushokVisual
	var aura_underlay: CompanionAuraUnderlay

	var vel: Vector2 = Vector2.ZERO
	var idle_clock: float = 0.0
	var dash_state: String = ""  # "", "to_target", "harvesting", "returning"
	var dash_target_node: Node2D = null
	var dash_target_pos: Vector2 = Vector2.ZERO
	var dash_hold_timer: float = 0.0
	var _is_visual_flying: bool = false
	var _mint_trail_cd: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		idle_clock = randf() * TAU

	func setup(sp_id: String, slot_idx: int, total_cnt: int, a_col: Color) -> void:
		species_id = sp_id
		slot_index = slot_idx
		flock_count = maxi(1, total_cnt)
		aura_color = a_col
		name = "FlockCompanion_%s" % sp_id

		if aura_underlay == null:
			aura_underlay = CompanionAuraUnderlay.new()
			add_child(aura_underlay)
		aura_underlay.aura_color = a_col

		if visual == null:
			visual = PopushokVisual.new()
			visual.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			visual.species_id = sp_id
			visual.is_player_visual = false
			add_child(visual)
		else:
			visual.apply_species(sp_id)

		# Keep companion crisp & true to PopushokVisual 32-36px world scale
		if visual.turn_rig != null:
			visual.turn_rig.auto_face_velocity = false

	func set_flight_visual(flying: bool) -> void:
		if _is_visual_flying == flying:
			return
		_is_visual_flying = flying
		if visual != null and visual.is_node_ready():
			visual.set_flying(flying)
		if aura_underlay != null:
			aura_underlay.is_flying_mode = flying

	func trigger_happy_burst(play_chirp: bool = false) -> void:
		if visual != null and visual.is_node_ready():
			visual.trigger_puff("")
			visual.play_action("greet", 0.60)
		if aura_underlay != null:
			aura_underlay.spawn_emote_mote(true)
			aura_underlay.spawn_emote_mote(false)
		if play_chirp:
			AudioSystem.play_chirp(species_id)

	func start_mint_dash(target_node: Node2D) -> void:
		if target_node == null or not is_instance_valid(target_node):
			return
		dash_target_node = target_node
		dash_target_pos = target_node.global_position + Vector2(0.0, 5.0)
		dash_state = "to_target"
		dash_hold_timer = 0.0
		_mint_trail_cd = 0.0
		set_flight_visual(true)
		if aura_underlay != null:
			aura_underlay.is_dashing_mode = true

	func cancel_dash() -> void:
		dash_state = ""
		dash_target_node = null
		dash_hold_timer = 0.0
		if aura_underlay != null:
			aura_underlay.is_dashing_mode = false


# ==============================================================================
# GROUND-LEVEL WORLD VFX LAYER (FROST PULSE RINGS, TARGET HIGHLIGHTS, SHIELD HALO)
# ==============================================================================
class FlockVfxUnderCanvas extends Node2D:
	var rings: Array[Dictionary] = []
	var highlights: Array[Dictionary] = []

	func _init() -> void:
		z_index = -1
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func add_ring(world_pos: Vector2, r_start: float, r_end: float, duration: float, col: Color, with_flakes: bool = true) -> void:
		rings.append({
			"pos": world_pos,
			"r0": r_start,
			"r1": r_end,
			"age": 0.0,
			"dur": maxf(0.15, duration),
			"col": col,
			"flakes": with_flakes,
		})

	func add_target_highlight(world_pos: Vector2, col: Color, duration: float = 2.4) -> void:
		if highlights.size() >= 18:
			highlights.pop_front()
		highlights.append({
			"pos": world_pos,
			"age": 0.0,
			"dur": maxf(0.3, duration),
			"col": col,
		})

	func step(delta: float) -> void:
		var changed: bool = not rings.is_empty() or not highlights.is_empty()
		var i: int = rings.size() - 1
		while i >= 0:
			var r: Dictionary = rings[i]
			var age: float = float(r.get("age", 0.0)) + delta
			if age >= float(r.get("dur", 1.0)):
				rings.remove_at(i)
			else:
				r["age"] = age
			i -= 1

		var j: int = highlights.size() - 1
		while j >= 0:
			var h: Dictionary = highlights[j]
			var age_h: float = float(h.get("age", 0.0)) + delta
			if age_h >= float(h.get("dur", 2.0)):
				highlights.remove_at(j)
			else:
				h["age"] = age_h
			j -= 1

		if changed:
			queue_redraw()

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), w, h), col)

	func _draw() -> void:
		for r: Dictionary in rings:
			var age: float = float(r.get("age", 0.0))
			var dur: float = maxf(0.01, float(r.get("dur", 1.0)))
			var t: float = clampf(age / dur, 0.0, 1.0)
			var ease_t: float = 1.0 - pow(1.0 - t, 2.2)
			var rad: float = lerpf(float(r.get("r0", 8.0)), float(r.get("r1", 140.0)), ease_t)
			var base_col: Color = r.get("col", Color(0.62, 0.94, 1.0, 1.0)) as Color
			var fade: float = (1.0 - t) * sin(minf(1.0, t * 5.0) * PI * 0.5)
			var lpos: Vector2 = to_local(r.get("pos", Vector2.ZERO) as Vector2)

			var ring_col: Color = Color(base_col.r, base_col.g, base_col.b, 0.68 * fade)
			var inner_col: Color = Color(1.0, 1.0, 1.0, 0.42 * fade)
			draw_arc(lpos, rad, 0.0, TAU, 40, ring_col, 2.0, false)
			if rad > 6.0:
				draw_arc(lpos, rad - 3.5, 0.0, TAU, 32, inner_col, 1.0, false)

			if bool(r.get("flakes", false)):
				var count: int = 8
				for k in range(count):
					var ang: float = t * 1.6 + float(k) * (TAU / float(count))
					var fp: Vector2 = lpos + Vector2(cos(ang), sin(ang) * 0.85) * rad
					_px(fp.x, fp.y - 2.0, 1.0, 5.0, Color(0.92, 0.99, 1.0, 0.86 * fade))
					_px(fp.x - 2.0, fp.y, 5.0, 1.0, Color(0.92, 0.99, 1.0, 0.86 * fade))

		for h: Dictionary in highlights:
			var age_h: float = float(h.get("age", 0.0))
			var dur_h: float = maxf(0.01, float(h.get("dur", 2.0)))
			var th: float = clampf(age_h / dur_h, 0.0, 1.0)
			var fade_h: float = sin(th * PI)
			var pulse_h: float = 0.72 + 0.28 * sin(age_h * 9.0)
			var col_h: Color = h.get("col", Color(0.62, 0.94, 1.0, 1.0)) as Color
			var lp: Vector2 = to_local(h.get("pos", Vector2.ZERO) as Vector2)

			var r_outer: float = 13.0 + sin(age_h * 6.0) * 2.0
			draw_arc(lp + Vector2(0.0, -4.0), r_outer, 0.0, TAU, 24, Color(col_h.r, col_h.g, col_h.b, 0.72 * fade_h * pulse_h), 1.5, false)
			var diamond_y: float = lp.y - 24.0 - sin(age_h * 5.0) * 2.5
			var dc: Color = Color(0.88, 0.98, 1.0, 0.95 * fade_h * pulse_h)
			_px(lp.x, diamond_y - 3.0, 1.0, 7.0, dc)
			_px(lp.x - 3.0, diamond_y, 7.0, 1.0, dc)
			_px(lp.x - 1.0, diamond_y - 1.0, 3.0, 3.0, Color(col_h.r, col_h.g, col_h.b, 0.92 * fade_h))


# ==============================================================================
# OVERLAY WORLD VFX LAYER (SPARKLES, HEARTS, FIREFLIES, WIND FEATHERS, LEAVES)
# ==============================================================================
class FlockVfxOverCanvas extends Node2D:
	var particles: Array[Dictionary] = []
	var snezhik_orbit_active: bool = false
	var snezhik_orbit_center: Vector2 = Vector2.ZERO
	var orbit_clock: float = 0.0

	func _init() -> void:
		z_index = 2
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func add_particle(kind: String, world_pos: Vector2, vel: Vector2, col: Color, life: float, extra: Dictionary = {}) -> void:
		if particles.size() >= 140:
			particles.pop_front()
		var p: Dictionary = {
			"kind": kind,
			"pos": world_pos,
			"vel": vel,
			"col": col,
			"age": 0.0,
			"life": maxf(0.12, life),
			"phase": randf() * TAU,
		}
		for k_v in extra.keys():
			p[k_v] = extra[k_v]
		particles.append(p)

	func step(delta: float) -> void:
		orbit_clock += delta
		var i: int = particles.size() - 1
		while i >= 0:
			var p: Dictionary = particles[i]
			var age: float = float(p.get("age", 0.0)) + delta
			var life: float = float(p.get("life", 1.0))
			if age >= life:
				particles.remove_at(i)
				i -= 1
				continue
			p["age"] = age
			var kind: String = str(p.get("kind", "spark"))
			var pos: Vector2 = p.get("pos", Vector2.ZERO) as Vector2
			var vel: Vector2 = p.get("vel", Vector2.ZERO) as Vector2
			var phase: float = float(p.get("phase", 0.0))

			match kind:
				"firefly":
					var dir: Vector2 = p.get("dir", Vector2.RIGHT) as Vector2
					var perp: Vector2 = Vector2(-dir.y, dir.x)
					var sway: float = sin(age * 7.5 + phase) * 26.0
					pos += (vel + perp * sway) * delta
				"mint_leaf":
					vel = vel.lerp(Vector2(0.0, -10.0), clampf(delta * 3.0, 0.0, 1.0))
					pos += vel * delta
					pos.x += sin(age * 9.0 + phase) * 14.0 * delta
				"heart", "petal":
					pos += vel * delta
					pos.x += sin(age * 5.2 + phase) * 10.0 * delta
				"feather":
					vel *= maxf(0.0, 1.0 - delta * 2.2)
					pos += vel * delta
					pos.y += sin(age * 7.0 + phase) * 6.0 * delta
				"star_shield":
					pos += vel * delta
					pos.x += cos(age * 4.8 + phase) * 8.0 * delta
				_:
					pos += vel * delta
			p["pos"] = pos
			p["vel"] = vel
			i -= 1

		if snezhik_orbit_active or not particles.is_empty():
			queue_redraw()

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), w, h), col)

	func _draw_pixel_heart(center: Vector2, col: Color) -> void:
		var cx: float = floorf(center.x)
		var cy: float = floorf(center.y)
		_px(cx - 2.0, cy - 2.0, 2.0, 2.0, col)
		_px(cx + 1.0, cy - 2.0, 2.0, 2.0, col)
		_px(cx - 3.0, cy - 1.0, 7.0, 2.0, col)
		_px(cx - 2.0, cy + 1.0, 5.0, 1.0, col)
		_px(cx - 1.0, cy + 2.0, 3.0, 1.0, col)
		_px(cx, cy + 3.0, 1.0, 1.0, col)

	func _draw_star_cross(center: Vector2, r: float, col: Color) -> void:
		var cx: float = floorf(center.x)
		var cy: float = floorf(center.y)
		var rad: float = maxf(1.0, floorf(r))
		_px(cx, cy - rad, 1.0, rad * 2.0 + 1.0, col)
		_px(cx - rad, cy, rad * 2.0 + 1.0, 1.0, col)
		_px(cx, cy, 1.0, 1.0, Color(1.0, 1.0, 1.0, col.a))

	func _draw() -> void:
		# Snezhik orbiting frost sparkles around the player
		if snezhik_orbit_active:
			var center_l: Vector2 = to_local(snezhik_orbit_center)
			for k in range(4):
				var ang: float = orbit_clock * 2.2 + float(k) * (TAU * 0.25)
				var ox: float = cos(ang) * 19.0
				var oy: float = -10.0 + sin(ang) * 9.5 + sin(orbit_clock * 4.0 + float(k)) * 2.0
				var tw: float = 0.55 + 0.45 * sin(orbit_clock * 6.5 + float(k) * 1.6)
				var scol: Color = Color(0.72, 0.95, 1.0, 0.88 * tw) if (k % 2 == 0) else Color(0.95, 0.99, 1.0, 0.90 * tw)
				_draw_star_cross(center_l + Vector2(ox, oy), 2.0 if (k % 2 == 0) else 1.0, scol)

		for p: Dictionary in particles:
			var age: float = float(p.get("age", 0.0))
			var life: float = maxf(0.01, float(p.get("life", 1.0)))
			var t: float = clampf(age / life, 0.0, 1.0)
			var fade: float = sin(t * PI)
			var base_col: Color = p.get("col", Color.WHITE) as Color
			var col: Color = Color(base_col.r, base_col.g, base_col.b, base_col.a * fade)
			var lp: Vector2 = to_local(p.get("pos", Vector2.ZERO) as Vector2)
			var kind: String = str(p.get("kind", "spark"))

			match kind:
				"mint_leaf":
					_px(lp.x - 1.0, lp.y - 1.0, 3.0, 2.0, col)
					_px(lp.x, lp.y - 2.0, 2.0, 1.0, Color(0.86, 1.0, 0.90, col.a))
					_px(lp.x - 2.0, lp.y, 1.0, 1.0, Color(0.32, 0.78, 0.48, col.a))
				"heart":
					_draw_pixel_heart(lp, col)
				"petal":
					_px(lp.x - 1.0, lp.y - 1.0, 3.0, 2.0, col)
					_px(lp.x, lp.y - 1.0, 1.0, 1.0, Color(1.0, 0.94, 0.97, col.a))
				"firefly":
					var dir_f: Vector2 = p.get("dir", Vector2.RIGHT) as Vector2
					# Glowing violet halo + sparkling firefly tail
					draw_circle(lp, 4.4, Color(0.68, 0.56, 1.0, 0.28 * fade))
					var tail1: Vector2 = lp - dir_f * 4.0
					var tail2: Vector2 = lp - dir_f * 8.0
					_px(tail2.x, tail2.y, 1.0, 1.0, Color(0.64, 0.54, 1.0, 0.45 * fade))
					_px(tail1.x - 0.5, tail1.y - 0.5, 2.0, 2.0, Color(0.78, 0.70, 1.0, 0.72 * fade))
					_draw_star_cross(lp, 2.0, Color(0.86, 0.76, 1.0, 0.98 * fade))
				"feather":
					var fdir: Vector2 = p.get("dir", Vector2.LEFT) as Vector2
					var tail_pt: Vector2 = lp - fdir * 6.5
					draw_line(tail_pt, lp, Color(1.0, 0.88, 0.36, 0.82 * fade), 1.5, false)
					_px(lp.x - 1.0, lp.y - 1.0, 2.0, 2.0, Color(1.0, 0.97, 0.74, 0.95 * fade))
					_px(tail_pt.x, tail_pt.y, 1.0, 1.0, Color(1.0, 0.76, 0.24, 0.75 * fade))
				"star_shield":
					draw_circle(lp, 3.2, Color(0.50, 0.58, 0.98, 0.24 * fade))
					_draw_star_cross(lp, 2.0, col)
				_:
					_draw_star_cross(lp, 1.0, col)


# ==============================================================================
# DIRECTOR STATE
# ==============================================================================
var _player_ref: Node2D = null
var _followers: Array[FlockCompanionFollower] = []
var _power_defs_by_id: Dictionary = {}
var _vfx_under: FlockVfxUnderCanvas
var _vfx_over: FlockVfxOverCanvas

var _player_last_pos: Vector2 = Vector2.INF
var _player_facing_dir: Vector2 = Vector2(0.0, 1.0)
var _player_speed: float = 0.0

var _mint_scan_timer: float = 1.2
var _snezhik_pulse_timer: float = 2.4
var _strawberry_fx_timer: float = 0.35
var _blueberry_spark_timer: float = 2.0
var _solar_feather_timer: float = 0.14
var _midnight_shield_timer: float = 8.0
var _midnight_tick_count: int = 0

var _combo_mult: int = 1
var _combo_streak: int = 0
var _combo_active: bool = false
var _pending_blueberry_sparks: Array[Dictionary] = []


func _init() -> void:
	name = "CompanionFlockDirector"
	y_sort_enabled = true
	z_index = 25
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _ready() -> void:
	_cache_power_defs()

	_vfx_under = FlockVfxUnderCanvas.new()
	add_child(_vfx_under)

	_vfx_over = FlockVfxOverCanvas.new()
	add_child(_vfx_over)

	if not EventBus.companion_flock_changed.is_connected(_sync_flock):
		EventBus.companion_flock_changed.connect(_sync_flock)
	if not EventBus.companion_changed.is_connected(_on_companion_changed):
		EventBus.companion_changed.connect(_on_companion_changed)
	if not EventBus.fluff_combo_changed.is_connected(_on_fluff_combo_changed):
		EventBus.fluff_combo_changed.connect(_on_fluff_combo_changed)
	if not EventBus.game_loaded.is_connected(_on_state_reloaded):
		EventBus.game_loaded.connect(_on_state_reloaded)
	if not EventBus.new_game_started.is_connected(_on_state_reloaded):
		EventBus.new_game_started.connect(_on_state_reloaded)

	_sync_flock(FluffSystem.companion_flock)
	call_deferred("snap_to_player")


func _exit_tree() -> void:
	if EventBus.companion_flock_changed.is_connected(_sync_flock):
		EventBus.companion_flock_changed.disconnect(_sync_flock)
	if EventBus.companion_changed.is_connected(_on_companion_changed):
		EventBus.companion_changed.disconnect(_on_companion_changed)
	if EventBus.fluff_combo_changed.is_connected(_on_fluff_combo_changed):
		EventBus.fluff_combo_changed.disconnect(_on_fluff_combo_changed)
	if EventBus.game_loaded.is_connected(_on_state_reloaded):
		EventBus.game_loaded.disconnect(_on_state_reloaded)
	if EventBus.new_game_started.is_connected(_on_state_reloaded):
		EventBus.new_game_started.disconnect(_on_state_reloaded)


# ==============================================================================
# PUBLIC API
# ==============================================================================
func setup(player_ref: Node2D = null) -> void:
	if player_ref != null and is_instance_valid(player_ref):
		_player_ref = player_ref
	if is_node_ready():
		_sync_flock(FluffSystem.companion_flock)
		snap_to_player()


func snap_to_player() -> void:
	var p: Node2D = _resolve_player()
	if p == null:
		return
	var p_pos: Vector2 = p.global_position
	_player_last_pos = p_pos
	for idx in range(_followers.size()):
		var f: FlockCompanionFollower = _followers[idx]
		if not is_instance_valid(f):
			continue
		f.cancel_dash()
		var target_world: Vector2 = _get_formation_world_pos(p_pos, idx, _followers.size(), 0.0)
		f.global_position = target_world
		f.vel = Vector2.ZERO


func get_active_flock_ids() -> Array[String]:
	var out: Array[String] = []
	for f: FlockCompanionFollower in _followers:
		if is_instance_valid(f):
			out.append(f.species_id)
	return out


func get_follower_nodes() -> Array[Node2D]:
	var out: Array[Node2D] = []
	for f: FlockCompanionFollower in _followers:
		if is_instance_valid(f):
			out.append(f)
	return out


# ==============================================================================
# FLOCK SYNCHRONIZATION
# ==============================================================================
func _cache_power_defs() -> void:
	_power_defs_by_id.clear()
	var defs: Array[Dictionary] = FluffSystem.get_companion_power_defs()
	for d: Dictionary in defs:
		var cid: String = str(d.get("id", ""))
		if not cid.is_empty():
			_power_defs_by_id[cid] = d


func _get_aura_color(species_id: String) -> Color:
	if _power_defs_by_id.has(species_id):
		var d: Dictionary = _power_defs_by_id[species_id] as Dictionary
		var av: Variant = d.get("aura_color", Color(0.84, 0.92, 1.0, 0.92))
		if av is Color:
			return av as Color
	return Color(0.84, 0.92, 1.0, 0.92)


func _on_companion_changed(_id: String) -> void:
	_sync_flock(FluffSystem.companion_flock)


func _on_state_reloaded() -> void:
	_sync_flock(FluffSystem.companion_flock)
	call_deferred("snap_to_player")


func _on_fluff_combo_changed(multiplier: int, streak: int, time_ratio: float) -> void:
	var prev_streak: int = _combo_streak
	_combo_mult = multiplier
	_combo_streak = streak
	_combo_active = (streak > 1 or multiplier > 1) and time_ratio > 0.01

	# Celebrate combo hits with rosy hearts when Strawberry Popuh is in the flock!
	if streak > prev_streak and _has_active_follower("strawberry_popuh") and _vfx_over != null:
		var straw: FlockCompanionFollower = _find_follower("strawberry_popuh")
		var origin: Vector2 = straw.global_position if straw != null else _get_player_pos_or_zero()
		if origin != Vector2.ZERO:
			for k in range(3):
				var v: Vector2 = Vector2(randf_range(-16.0, 16.0), randf_range(-26.0, -14.0))
				var col: Color = Color(1.0, 0.56, 0.74, 0.96) if (k % 2 == 0) else Color(1.0, 0.78, 0.88, 0.94)
				_vfx_over.add_particle("heart", origin + Vector2(randf_range(-6.0, 6.0), -18.0), v, col, randf_range(0.85, 1.25))


func _resolve_desired_flock(raw_flock: Array) -> Array[String]:
	var desired: Array[String] = []
	var cap: int = mini(MAX_FLOCK_SIZE, maxi(1, FluffSystem.get_companion_flock_max_size()))
	for item_v in raw_flock:
		var cid: String = str(item_v)
		if cid.is_empty() or desired.has(cid):
			continue
		desired.append(cid)
		if desired.size() >= cap:
			break
	if desired.is_empty() and not FluffSystem.active_companion_id.is_empty():
		desired.append(FluffSystem.active_companion_id)
	return desired


func _sync_flock(raw_flock: Array) -> void:
	if _power_defs_by_id.is_empty():
		_cache_power_defs()

	var desired: Array[String] = _resolve_desired_flock(raw_flock)

	# Index existing followers by species_id so kept companions don't jump
	var existing_by_id: Dictionary = {}
	for f: FlockCompanionFollower in _followers:
		if is_instance_valid(f):
			existing_by_id[f.species_id] = f

	var next_followers: Array[FlockCompanionFollower] = []
	var p: Node2D = _resolve_player()
	var p_pos: Vector2 = p.global_position if p != null else Vector2(560.0, 510.0)
	var total_cnt: int = desired.size()

	for slot_idx in range(total_cnt):
		var cid: String = desired[slot_idx]
		var acol: Color = _get_aura_color(cid)
		if existing_by_id.has(cid):
			var kept: FlockCompanionFollower = existing_by_id[cid] as FlockCompanionFollower
			kept.slot_index = slot_idx
			kept.flock_count = total_cnt
			kept.aura_color = acol
			if kept.aura_underlay != null:
				kept.aura_underlay.aura_color = acol
			next_followers.append(kept)
			existing_by_id.erase(cid)
		else:
			var spawned := FlockCompanionFollower.new()
			add_child(spawned)
			spawned.setup(cid, slot_idx, total_cnt, acol)
			spawned.global_position = _get_formation_world_pos(p_pos, slot_idx, total_cnt, 0.0)
			spawned.trigger_happy_burst(false)
			if _vfx_under != null:
				_vfx_under.add_ring(spawned.global_position, 4.0, 24.0, 0.45, acol, false)
			next_followers.append(spawned)

	# Remove companions no longer in the flock
	for old_v in existing_by_id.values():
		if old_v is FlockCompanionFollower:
			var old_f: FlockCompanionFollower = old_v as FlockCompanionFollower
			if is_instance_valid(old_f):
				old_f.queue_free()

	_followers = next_followers


func _has_active_follower(species_id: String) -> bool:
	for f: FlockCompanionFollower in _followers:
		if is_instance_valid(f) and f.species_id == species_id:
			return true
	return false


func _find_follower(species_id: String) -> FlockCompanionFollower:
	for f: FlockCompanionFollower in _followers:
		if is_instance_valid(f) and f.species_id == species_id:
			return f
	return null


# ==============================================================================
# PLAYER & WORLD RESOLUTION HELPERS
# ==============================================================================
func _resolve_player() -> Node2D:
	if _player_ref != null and is_instance_valid(_player_ref):
		return _player_ref
	var par: Node = get_parent()
	if par != null:
		var pv: Variant = par.get("player")
		if pv is Node2D and is_instance_valid(pv as Node2D):
			_player_ref = pv as Node2D
			return _player_ref
	var tree: SceneTree = get_tree()
	if tree != null:
		var first_p: Node = tree.get_first_node_in_group("player")
		if first_p is Node2D and is_instance_valid(first_p as Node2D):
			_player_ref = first_p as Node2D
			return _player_ref
	return null


func _get_player_pos_or_zero() -> Vector2:
	var p: Node2D = _resolve_player()
	return p.global_position if p != null else Vector2.ZERO


func _is_player_flying(p: Node2D) -> bool:
	if p == null:
		return false
	var fv: Variant = p.get("is_flying")
	return (fv is bool) and (fv as bool)


func _is_gameplay_active(p: Node2D) -> bool:
	if p == null or not is_visible_in_tree() or not p.is_visible_in_tree():
		return false
	var ui_v: Variant = p.get("ui_locked")
	if ui_v is bool and (ui_v as bool):
		return false
	var dlg_v: Variant = p.get("dialogue_open")
	if dlg_v is bool and (dlg_v as bool):
		return false
	var bed_v: Variant = p.get("is_in_bed")
	if bed_v is bool and (bed_v as bool):
		return false
	return true


func _get_formation_world_pos(player_pos: Vector2, slot_idx: int, total_cnt: int, clock: float) -> Vector2:
	var back_dir: Vector2 = -_player_facing_dir
	if back_dir.length_squared() < 0.01:
		back_dir = Vector2(0.0, -1.0)
	else:
		back_dir = back_dir.normalized()
	var side_dir: Vector2 = Vector2(-back_dir.y, back_dir.x)

	var side_sign: float = -1.0 if (slot_idx % 2 == 0) else 1.0
	var lateral: float = 21.0 if total_cnt >= 2 else 17.0
	var trailing: float = 20.0 if total_cnt >= 2 else 18.0

	var bob: Vector2 = Vector2(
		cos(clock * 1.9 + float(slot_idx) * 2.3) * 3.2,
		sin(clock * 2.5 + float(slot_idx) * 1.7) * 2.4
	)
	return player_pos + back_dir * trailing + side_dir * (side_sign * lateral) + bob


# ==============================================================================
# PER-FRAME MOVEMENT & SUPERPOWERS UPDATE
# ==============================================================================
func _process(delta: float) -> void:
	var dt: float = clampf(delta, 0.0, 0.1)
	if dt <= 0.0:
		return

	if _vfx_under != null:
		_vfx_under.step(dt)
	if _vfx_over != null:
		_vfx_over.step(dt)

	var p: Node2D = _resolve_player()
	if p == null or _followers.is_empty():
		if _vfx_over != null:
			_vfx_over.snezhik_orbit_active = false
		return

	# Track player speed & smooth heading direction
	var p_pos: Vector2 = p.global_position
	var p_vel: Vector2 = Vector2.ZERO
	if p is CharacterBody2D:
		p_vel = (p as CharacterBody2D).velocity
	elif _player_last_pos != Vector2.INF and dt > 0.0001:
		var dp: Vector2 = p_pos - _player_last_pos
		if dp.length_squared() <= 40000.0:
			p_vel = dp / dt
	_player_last_pos = p_pos
	_player_speed = lerpf(_player_speed, p_vel.length(), clampf(dt * 12.0, 0.0, 1.0))
	if p_vel.length() > 12.0:
		_player_facing_dir = _player_facing_dir.lerp(p_vel.normalized(), clampf(dt * 6.5, 0.0, 1.0)).normalized()

	var player_flying: bool = _is_player_flying(p)
	var gameplay_live: bool = _is_gameplay_active(p)

	# Update each follower's spring formation & 8-direction 3D movement
	var total_cnt: int = _followers.size()
	for idx in range(total_cnt):
		var f: FlockCompanionFollower = _followers[idx]
		if not is_instance_valid(f):
			continue
		f.idle_clock += dt
		if f.species_id == "mint_popuh" and not f.dash_state.is_empty():
			_step_mint_dash_follower(f, p_pos, player_flying, dt)
		else:
			_step_spring_follower(f, p_pos, idx, total_cnt, player_flying, dt)

	# Process staggered blueberry firefly launches
	_step_pending_blueberry_sparks(dt)

	# Active Superpowers
	if _vfx_over != null:
		var has_snezhik: bool = _has_active_follower("snezhik") and is_visible_in_tree() and p.is_visible_in_tree()
		_vfx_over.snezhik_orbit_active = has_snezhik
		_vfx_over.snezhik_orbit_center = p_pos

	if not gameplay_live:
		return

	# 1. mint_popuh: Auto-harvest ready BerryBush / ForageNode within 150px every 2.2s
	if _has_active_follower("mint_popuh"):
		_step_power_mint(p_pos, dt)

	# 2. snezhik: Periodic cyan frost pulse ring every 6.0s highlighting nearby targets
	if _has_active_follower("snezhik"):
		_step_power_snezhik(p_pos, dt)

	# 3. strawberry_popuh: Floating rosy hearts/petals while moving fast or in a combo
	if _has_active_follower("strawberry_popuh"):
		_step_power_strawberry(p_pos, player_flying, dt)

	# 4. blueberry_popuh: Every 4.5s sends 3 glowing violet fireflies toward active treasure/star
	if _has_active_follower("blueberry_popuh"):
		_step_power_blueberry(p_pos, dt)

	# 5. solar_popuh: Warm golden wind-feather trails while moving or flying
	if _has_active_follower("solar_popuh"):
		_step_power_solar(p_pos, p_vel, player_flying, dt)

	# 6. midnight_popuh: Starry fluff shield every 8.0s (+1 fluffiness < 95%, occasional +1 crown)
	if _has_active_follower("midnight_popuh"):
		_step_power_midnight(p_pos, dt)


func _step_spring_follower(
	f: FlockCompanionFollower,
	player_pos: Vector2,
	slot_idx: int,
	total_cnt: int,
	player_flying: bool,
	dt: float
) -> void:
	var target_world: Vector2 = _get_formation_world_pos(player_pos, slot_idx, total_cnt, f.idle_clock)
	var to_target: Vector2 = target_world - f.global_position
	var dist: float = to_target.length()

	# Teleport gracefully if player fast-traveled / exited a door far away
	if dist > 260.0:
		f.global_position = target_world
		f.vel = Vector2.ZERO
		if _vfx_under != null:
			_vfx_under.add_ring(target_world, 3.0, 20.0, 0.38, f.aura_color, false)
	else:
		# Smooth critically-damped-feel spring follow
		var stiffness: float = 42.0 if player_flying else 32.0
		var damping: float = 7.8
		var accel: Vector2 = to_target * stiffness - f.vel * damping
		f.vel += accel * dt
		var max_spd: float = 175.0 if player_flying else 140.0
		if f.vel.length() > max_spd:
			f.vel = f.vel.normalized() * max_spd
		if dist < 1.8 and f.vel.length() < 6.0:
			f.vel = f.vel.lerp(Vector2.ZERO, clampf(dt * 12.0, 0.0, 1.0))
		f.global_position += f.vel * dt

	var spd: float = f.vel.length()
	var wants_fly: bool = player_flying or dist > 95.0
	f.set_flight_visual(wants_fly)

	if f.visual != null and f.visual.is_node_ready():
		f.visual.is_moving = spd > 9.0
		if spd > 9.0:
			f.visual.set_move_vector(f.vel)
		else:
			f.visual.set_move_vector(Vector2.ZERO)
			var look_x: float = player_pos.x - f.global_position.x
			if absf(look_x) > 4.0:
				f.visual.set_facing(look_x)
	if f.aura_underlay != null:
		f.aura_underlay.step_fx(dt, spd > 55.0 or wants_fly)


# ==============================================================================
# POWER 1: MINT POPUH — AUTO-HARVESTING MAGNET DASH
# ==============================================================================
func _step_power_mint(player_pos: Vector2, dt: float) -> void:
	var mint_f: FlockCompanionFollower = _find_follower("mint_popuh")
	if mint_f == null or not mint_f.dash_state.is_empty():
		return
	_mint_scan_timer -= dt
	if _mint_scan_timer > 0.0:
		return
	_mint_scan_timer = MINT_SCAN_INTERVAL

	var target: Node2D = _find_nearest_ready_harvest(player_pos, MINT_SCAN_RADIUS)
	if target != null:
		mint_f.start_mint_dash(target)


func _step_mint_dash_follower(f: FlockCompanionFollower, player_pos: Vector2, player_flying: bool, dt: float) -> void:
	f._mint_trail_cd -= dt
	if f._mint_trail_cd <= 0.0 and _vfx_over != null:
		f._mint_trail_cd = 0.045
		var swirl_v: Vector2 = Vector2(randf_range(-16.0, 16.0), randf_range(-14.0, 4.0))
		var leaf_col: Color = Color(0.56, 0.98, 0.72, 0.95) if randf() < 0.6 else Color(0.80, 1.0, 0.88, 0.92)
		_vfx_over.add_particle("mint_leaf", f.global_position + Vector2(randf_range(-4.0, 4.0), -10.0), swirl_v, leaf_col, randf_range(0.45, 0.72))

	if f.dash_state == "to_target":
		if f.dash_target_node == null or not is_instance_valid(f.dash_target_node) or not _is_harvest_node_ready(f.dash_target_node):
			f.dash_state = "returning"
			return
		var target_p: Vector2 = f.dash_target_node.global_position + Vector2(0.0, 5.0)
		var to_t: Vector2 = target_p - f.global_position
		var dist: float = to_t.length()
		if dist <= 10.0:
			f.global_position = target_p
			f.vel = Vector2.ZERO
			_execute_mint_harvest(f, f.dash_target_node)
			f.dash_state = "harvesting"
			f.dash_hold_timer = 0.34
		else:
			var dash_spd: float = 215.0
			var desired_v: Vector2 = to_t.normalized() * dash_spd
			f.vel = f.vel.lerp(desired_v, clampf(dt * 14.0, 0.0, 1.0))
			f.global_position += f.vel * dt
		if f.visual != null:
			f.visual.is_moving = true
			f.visual.set_move_vector(f.vel)
	elif f.dash_state == "harvesting":
		f.dash_hold_timer -= dt
		if f.visual != null:
			f.visual.is_moving = false
			f.visual.set_move_vector(Vector2.ZERO)
		if f.dash_hold_timer <= 0.0:
			f.dash_state = "returning"
	else:
		# Returning swiftly to wingman slot
		var home_p: Vector2 = _get_formation_world_pos(player_pos, f.slot_index, f.flock_count, f.idle_clock)
		var to_h: Vector2 = home_p - f.global_position
		var dist_h: float = to_h.length()
		if dist_h > 260.0:
			f.global_position = home_p
			f.vel = Vector2.ZERO
			f.cancel_dash()
			f.set_flight_visual(player_flying)
		elif dist_h <= 14.0:
			f.cancel_dash()
			f.set_flight_visual(player_flying)
		else:
			var ret_v: Vector2 = to_h.normalized() * 190.0
			f.vel = f.vel.lerp(ret_v, clampf(dt * 12.0, 0.0, 1.0))
			f.global_position += f.vel * dt
			if f.visual != null:
				f.visual.is_moving = true
				f.visual.set_move_vector(f.vel)

	if f.aura_underlay != null:
		f.aura_underlay.step_fx(dt, true)


func _execute_mint_harvest(mint_f: FlockCompanionFollower, target_node: Node2D) -> void:
	if target_node == null or not is_instance_valid(target_node):
		return
	if not _is_harvest_node_ready(target_node):
		return

	var bush_pos: Vector2 = target_node.global_position
	# Safely trigger real BerryBush / ForageNode harvest without interrupting player animation
	if target_node.has_method("interact"):
		target_node.call("interact", null)

	if mint_f.visual != null and mint_f.visual.is_node_ready():
		mint_f.visual.play_action("pick", 0.55, bush_pos.x - mint_f.global_position.x)
		mint_f.visual.trigger_puff("")
	AudioSystem.play_chirp("mint_popuh")

	if _vfx_under != null:
		_vfx_under.add_ring(bush_pos, 4.0, 26.0, 0.48, Color(0.56, 0.98, 0.72, 0.95), false)
	if _vfx_over != null:
		for k in range(8):
			var ang: float = float(k) * (TAU / 8.0) + randf_range(-0.2, 0.2)
			var spd: float = randf_range(22.0, 44.0)
			var lv: Vector2 = Vector2(cos(ang) * spd, sin(ang) * spd - 12.0)
			_vfx_over.add_particle("mint_leaf", bush_pos + Vector2(0.0, -10.0), lv, Color(0.56, 0.98, 0.72, 0.98), randf_range(0.55, 0.90))

	EventBus.fluff_juice_popup_requested.emit(
		bush_pos + Vector2(0.0, -24.0),
		"Мятный собрал!",
		Color(0.56, 0.98, 0.72, 1.0),
		""
	)


func _collect_village_scan_roots() -> Array[Node]:
	var roots: Array[Node] = []
	var par: Node = get_parent()
	if par != null:
		roots.append(par)
		var ys_v: Variant = par.get("_ysort")
		if ys_v is Node and is_instance_valid(ys_v as Node) and not roots.has(ys_v as Node):
			roots.append(ys_v as Node)
		var grand: Node = par.get_parent()
		if grand != null and grand != get_tree().root and not roots.has(grand):
			roots.append(grand)
	return roots


func _is_harvest_candidate(node: Node) -> bool:
	if node == null or not is_instance_valid(node) or not (node is Node2D):
		return false
	if not node.has_method("interact"):
		return false
	if ("has_berry" in node) or ("has_harvest" in node):
		return true
	if node.has_method("is_ready"):
		return true
	return false


func _is_harvest_node_ready(node: Node) -> bool:
	if not _is_harvest_candidate(node):
		return false
	if not (node as Node2D).is_visible_in_tree():
		return false
	var hb_v: Variant = node.get("has_berry")
	if hb_v is bool:
		return hb_v as bool
	var hh_v: Variant = node.get("has_harvest")
	if hh_v is bool:
		return hh_v as bool
	if node.has_method("is_ready"):
		return bool(node.call("is_ready"))
	var ready_v: Variant = node.get("ready")
	if ready_v is bool:
		return ready_v as bool
	return false


func _find_nearest_ready_harvest(origin: Vector2, max_radius: float) -> Node2D:
	var best: Node2D = null
	var best_d2: float = max_radius * max_radius
	var roots: Array[Node] = _collect_village_scan_roots()
	for root_n: Node in roots:
		for ch in root_n.get_children():
			if not _is_harvest_node_ready(ch):
				continue
			var n2d: Node2D = ch as Node2D
			var d2: float = origin.distance_squared_to(n2d.global_position)
			if d2 < best_d2:
				best_d2 = d2
				best = n2d
	return best


# ==============================================================================
# POWER 2: SNEZHIK — FROST CHIME PULSE RING + TARGET HIGHLIGHTS
# ==============================================================================
func _step_power_snezhik(player_pos: Vector2, dt: float) -> void:
	_snezhik_pulse_timer -= dt
	if _snezhik_pulse_timer > 0.0:
		return
	_snezhik_pulse_timer = SNEZHIK_PULSE_INTERVAL

	var cyan_col := Color(0.62, 0.92, 1.0, 0.95)
	if _vfx_under != null:
		_vfx_under.add_ring(player_pos, 10.0, 148.0, 1.15, cyan_col, true)

		# Visibly highlight nearby ready forage nodes / bushes within 185px
		var highlighted: int = 0
		var roots: Array[Node] = _collect_village_scan_roots()
		for root_n: Node in roots:
			for ch in root_n.get_children():
				if highlighted >= 6:
					break
				if not _is_harvest_node_ready(ch):
					continue
				var n2d: Node2D = ch as Node2D
				if player_pos.distance_to(n2d.global_position) <= 185.0:
					_vfx_under.add_target_highlight(n2d.global_position, cyan_col, 2.5)
					highlighted += 1

		# Also highlight active adventure target if within generous range
		var adv_pos: Vector2 = _query_active_treasure_pos()
		if adv_pos != Vector2.INF and player_pos.distance_to(adv_pos) <= 280.0:
			_vfx_under.add_target_highlight(adv_pos, Color(0.84, 0.98, 1.0, 1.0), 3.0)

	var snezh_f: FlockCompanionFollower = _find_follower("snezhik")
	if snezh_f != null and snezh_f.aura_underlay != null:
		snezh_f.aura_underlay.spawn_emote_mote(false)


# ==============================================================================
# POWER 3: STRAWBERRY POPUH — ROSY HEARTS & PETALS ON FAST MOVE OR COMBO
# ==============================================================================
func _step_power_strawberry(player_pos: Vector2, player_flying: bool, dt: float) -> void:
	var fast_or_combo: bool = (_player_speed > 52.0) or player_flying or _combo_active
	var rate: float = 0.22 if _combo_active else (0.34 if fast_or_combo else 1.45)
	_strawberry_fx_timer -= dt
	if _strawberry_fx_timer > 0.0:
		return
	_strawberry_fx_timer = rate

	if _vfx_over == null:
		return

	var straw_f: FlockCompanionFollower = _find_follower("strawberry_popuh")
	var emit_pos: Vector2 = player_pos if (fast_or_combo and randf() < 0.55) else (straw_f.global_position if straw_f != null else player_pos)
	var spawn_at: Vector2 = emit_pos + Vector2(randf_range(-10.0, 10.0), randf_range(-18.0, -8.0))
	var is_heart: bool = _combo_active or randf() < 0.48
	var vel: Vector2 = Vector2(randf_range(-10.0, 10.0), randf_range(-20.0, -10.0))
	var col: Color = Color(1.0, 0.56, 0.74, 0.94) if is_heart else Color(1.0, 0.78, 0.86, 0.90)
	_vfx_over.add_particle("heart" if is_heart else "petal", spawn_at, vel, col, randf_range(0.85, 1.35))


# ==============================================================================
# POWER 4: BLUEBERRY POPUH — VIOLET FIREFLY-SPARKS TOWARD TREASURE / STAR
# ==============================================================================
func _find_adventures_director() -> Node:
	var roots: Array[Node] = _collect_village_scan_roots()
	for root_n: Node in roots:
		if root_n.has_method("get_active_treasure_pos"):
			return root_n
		var named: Node = root_n.get_node_or_null("WorldAdventuresDirector")
		if named != null and is_instance_valid(named) and named.has_method("get_active_treasure_pos"):
			return named
		for ch in root_n.get_children():
			if is_instance_valid(ch) and ch.has_method("get_active_treasure_pos"):
				return ch
	return null


func _query_active_treasure_pos() -> Vector2:
	var adv: Node = _find_adventures_director()
	if adv == null:
		return Vector2.INF
	var res_v: Variant = adv.call("get_active_treasure_pos")
	if res_v is Vector2:
		var v: Vector2 = res_v as Vector2
		if v.is_finite() and v != Vector2.INF and v != Vector2.ZERO:
			return v
	return Vector2.INF


func _step_power_blueberry(player_pos: Vector2, dt: float) -> void:
	_blueberry_spark_timer -= dt
	if _blueberry_spark_timer > 0.0:
		return
	_blueberry_spark_timer = BLUEBERRY_SPARK_INTERVAL

	var blue_f: FlockCompanionFollower = _find_follower("blueberry_popuh")
	var start_pos: Vector2 = blue_f.global_position if blue_f != null else player_pos
	var treasure_pos: Vector2 = _query_active_treasure_pos()

	if treasure_pos != Vector2.INF:
		var to_target: Vector2 = treasure_pos - start_pos
		var dir: Vector2 = to_target.normalized() if to_target.length_squared() > 1.0 else Vector2.RIGHT
		var dist: float = to_target.length()
		var travel_spd: float = clampf(dist * 0.55, 62.0, 118.0)
		# Queue 3 staggered glowing violet firefly-sparks drifting smoothly toward the target
		for k in range(3):
			_pending_blueberry_sparks.append({
				"delay": float(k) * 0.14,
				"origin": start_pos + Vector2(0.0, -14.0),
				"dir": dir,
				"speed": travel_spd + float(k) * 6.0,
			})
		if blue_f != null and blue_f.visual != null and blue_f.visual.is_node_ready():
			blue_f.visual.play_action("sniff", 0.55, dir.x)
	elif _vfx_over != null:
		# Subtle ambient violet search-spark when no treasure is active yet
		var drift_v: Vector2 = Vector2(randf_range(-12.0, 12.0), -14.0)
		_vfx_over.add_particle("firefly", start_pos + Vector2(0.0, -14.0), drift_v, Color(0.72, 0.64, 1.0, 0.85), 1.1, {"dir": drift_v.normalized()})


func _step_pending_blueberry_sparks(dt: float) -> void:
	if _pending_blueberry_sparks.is_empty() or _vfx_over == null:
		return
	var i: int = _pending_blueberry_sparks.size() - 1
	while i >= 0:
		var item: Dictionary = _pending_blueberry_sparks[i]
		var dly: float = float(item.get("delay", 0.0)) - dt
		if dly <= 0.0:
			var orig: Vector2 = item.get("origin", Vector2.ZERO) as Vector2
			var dir: Vector2 = item.get("dir", Vector2.RIGHT) as Vector2
			var spd: float = float(item.get("speed", 80.0))
			var perp: Vector2 = Vector2(-dir.y, dir.x)
			var jitter: Vector2 = perp * randf_range(-6.0, 6.0)
			_vfx_over.add_particle(
				"firefly",
				orig + jitter,
				dir * spd,
				Color(0.74, 0.64, 1.0, 0.98),
				1.35,
				{"dir": dir}
			)
			_pending_blueberry_sparks.remove_at(i)
		else:
			item["delay"] = dly
		i -= 1


# ==============================================================================
# POWER 5: SOLAR POPUH — WARM GOLDEN WIND-FEATHER TRAILS (+22% SPEED)
# ==============================================================================
func _step_power_solar(player_pos: Vector2, player_vel: Vector2, player_flying: bool, dt: float) -> void:
	if _player_speed < 16.0 and not player_flying:
		return
	_solar_feather_timer -= dt
	if _solar_feather_timer > 0.0:
		return
	_solar_feather_timer = 0.09 if player_flying else 0.14

	if _vfx_over == null:
		return

	var move_dir: Vector2 = player_vel.normalized() if player_vel.length_squared() > 4.0 else _player_facing_dir
	var trail_dir: Vector2 = -move_dir
	var perp: Vector2 = Vector2(-move_dir.y, move_dir.x)

	var spawn_p: Vector2 = player_pos + trail_dir * 6.0 + perp * randf_range(-11.0, 11.0) + Vector2(0.0, -14.0 if player_flying else -7.0)
	var f_vel: Vector2 = trail_dir * randf_range(26.0, 48.0) + Vector2(0.0, randf_range(-8.0, 4.0))
	_vfx_over.add_particle("feather", spawn_p, f_vel, Color(1.0, 0.88, 0.38, 0.92), randf_range(0.45, 0.72), {"dir": move_dir})

	# Occasional extra feather from Solar companion itself
	var solar_f: FlockCompanionFollower = _find_follower("solar_popuh")
	if solar_f != null and randf() < 0.45:
		var sp2: Vector2 = solar_f.global_position + Vector2(randf_range(-6.0, 6.0), -12.0)
		_vfx_over.add_particle("feather", sp2, f_vel * 0.85, Color(1.0, 0.94, 0.56, 0.88), randf_range(0.40, 0.65), {"dir": move_dir})


# ==============================================================================
# POWER 6: MIDNIGHT POPUH — STARRY FLUFF SHIELD + CROWN PROGRESS SHIMMER
# ==============================================================================
func _step_power_midnight(player_pos: Vector2, dt: float) -> void:
	_midnight_shield_timer -= dt
	if _midnight_shield_timer > 0.0:
		return
	_midnight_shield_timer = MIDNIGHT_SHIELD_INTERVAL
	_midnight_tick_count += 1

	var restored_fluff: bool = false
	var boosted_crown: bool = false

	if FluffSystem.fluffiness < 95:
		FluffSystem.change_fluffiness(1)
		restored_fluff = true

	# Gently award +1 crown progress every 2nd starry pulse (every 16s)
	if (_midnight_tick_count % 2) == 0:
		FluffSystem.add_crown_progress(1)
		boosted_crown = true

	if not restored_fluff and not boosted_crown:
		return

	var indigo_col := Color(0.56, 0.64, 1.0, 0.95)
	if _vfx_under != null:
		_vfx_under.add_ring(player_pos, 6.0, 34.0, 0.75, indigo_col, false)

	if _vfx_over != null:
		for k in range(6):
			var ang: float = float(k) * (TAU / 6.0)
			var sp: Vector2 = player_pos + Vector2(cos(ang) * 14.0, -8.0 + sin(ang) * 7.0)
			var sv: Vector2 = Vector2(cos(ang) * 6.0, -18.0 - randf_range(0.0, 8.0))
			var col: Color = Color(1.0, 0.94, 0.58, 0.96) if (k % 2 == 0) else Color(0.68, 0.76, 1.0, 0.96)
			_vfx_over.add_particle("star_shield", sp, sv, col, randf_range(0.75, 1.15))

	var mid_f: FlockCompanionFollower = _find_follower("midnight_popuh")
	if mid_f != null and mid_f.aura_underlay != null:
		mid_f.aura_underlay.spawn_emote_mote(false)

	if boosted_crown:
		EventBus.fluff_juice_popup_requested.emit(
			player_pos + Vector2(0.0, -26.0),
			"★ Звёздный щит!",
			Color(0.72, 0.80, 1.0, 1.0),
			""
		)
