class_name YardDecorLayer
extends Node2D

## Renders and animates player-placed outdoor decor across Popuhovo Village.
## Instantiated as a child of PopuhovoVillageScene._ysort so props Y-sort naturally
## alongside the player and village Popushki.

const YARD_BOUNDS := Rect2(676.0, 420.0, 224.0, 152.0)
const VILLAGE_BUILD_BOUNDS := Rect2(140.0, 140.0, 1380.0, 880.0)
const NEST_EXCLUSION := Rect2(734.0, 456.0, 104.0, 50.0)
const DOOR_EXCLUSION := Rect2(772.0, 496.0, 32.0, 52.0)
const PLAZA_CENTERPIECE_EXCLUSION := Rect2(818.0, 554.0, 60.0, 56.0)
const POND_WEST_CENTER := Vector2(365.0, 765.0)
const POND_WEST_RADIUS := 55.0
const POND_WEST_EXCLUSION := Rect2(310.0, 710.0, 110.0, 110.0)
const POND_EAST_CENTER := Vector2(1190.0, 745.0)
const POND_EAST_RADIUS := 55.0
const POND_EAST_EXCLUSION := Rect2(1135.0, 690.0, 110.0, 110.0)
const MAGIC_POND_MAIN_CENTER := Vector2(1436.0, 558.0)
const MAGIC_POND_MAIN_RADII := Vector2(88.0, 48.0)
const MAGIC_POND_SOUTH_CENTER := Vector2(1368.0, 706.0)
const MAGIC_POND_SOUTH_RADII := Vector2(44.0, 24.0)
const EXTRA_DOOR_EXCLUSIONS: Array[Rect2] = [
	Rect2(568.0, 456.0, 28.0, 30.0),
	Rect2(966.0, 434.0, 28.0, 30.0),
	Rect2(1064.0, 556.0, 28.0, 30.0),
	Rect2(558.0, 664.0, 28.0, 30.0),
	Rect2(696.0, 750.0, 28.0, 30.0),
	Rect2(904.0, 722.0, 28.0, 30.0),
]
const YARD_CENTER := Vector2(788.0, 496.0)

const TEX_VILLAGE_SWING: Texture2D = preload("res://assets/original/yard/decor_village_swing.png")
const TEX_VILLAGE_BENCH: Texture2D = preload("res://assets/original/yard/decor_village_bench.png")
const TEX_VILLAGE_FOUNTAIN: Texture2D = preload("res://assets/original/yard/decor_village_fountain.png")
const TEX_VILLAGE_ARCH: Texture2D = preload("res://assets/original/yard/decor_village_arch.png")
const TEX_VILLAGE_STATUE: Texture2D = preload("res://assets/original/yard/decor_village_statue.png")

const PROP_SCALES: Dictionary = {
	"yard_bench": 0.78,
	"yard_lantern": 0.76,
	"yard_flowerbed": 0.80,
	"yard_mushroom_bounce": 0.80,
	"yard_swing": 0.82,
	"yard_feeder": 0.78,
	"giant_prize_pumpkin": 0.82,
	"village_swing": 0.78,
	"village_bench": 0.76,
	"village_fountain": 0.78,
	"village_arch": 0.84,
	"village_statue": 0.80,
}

const VILLAGE_PROP_FALLBACKS: Dictionary = {
	"village_swing": {
		"id": "village_swing",
		"sprite": "res://assets/original/yard/decor_village_swing.png",
		"interact_kind": "swing",
		"light": false,
	},
	"village_bench": {
		"id": "village_bench",
		"sprite": "res://assets/original/yard/decor_village_bench.png",
		"interact_kind": "bench",
		"light": false,
	},
	"village_fountain": {
		"id": "village_fountain",
		"sprite": "res://assets/original/yard/decor_village_fountain.png",
		"interact_kind": "fountain",
		"light": false,
	},
	"village_arch": {
		"id": "village_arch",
		"sprite": "res://assets/original/yard/decor_village_arch.png",
		"interact_kind": "arch",
		"light": true,
	},
	"village_statue": {
		"id": "village_statue",
		"sprite": "res://assets/original/yard/decor_village_statue.png",
		"interact_kind": "statue",
		"light": false,
	},
}

const FALLBACK_PROMPTS: Dictionary = {
	"bench": "[E] Присесть на скамеечку (+отдых)",
	"swing": "[E] Покачаться на качелях (+пух и бодрость)",
	"bounce": "[E] Прыгнуть на гриб-батут!",
	"feeder": "[E] Покормить лесных птичек у кормушки",
	"fountain": "[E] Освежить лапки у Ягодного фонтанчика (+чистота)",
	"statue": "[E] Полюбоваться статуэткой Золотого Попуха (+вдохновение)",
}

var _prop_nodes: Array[YardPropNode] = []
var _clock: float = 0.0
var _build_preview_active: bool = false
var _build_preview_valid: bool = true


static func _point_in_ellipse(pos: Vector2, center: Vector2, radii: Vector2) -> bool:
	var dx: float = (pos.x - center.x) / maxf(1.0, radii.x)
	var dy: float = (pos.y - center.y) / maxf(1.0, radii.y)
	return dx * dx + dy * dy <= 1.0


static func is_valid_yard_pos(pos: Vector2) -> bool:
	if not VILLAGE_BUILD_BOUNDS.has_point(pos):
		return false
	if NEST_EXCLUSION.has_point(pos):
		return false
	if DOOR_EXCLUSION.has_point(pos):
		return false
	if PLAZA_CENTERPIECE_EXCLUSION.has_point(pos):
		return false
	for door_rect: Rect2 in EXTRA_DOOR_EXCLUSIONS:
		if door_rect.has_point(pos):
			return false
	if pos.distance_squared_to(POND_WEST_CENTER) <= POND_WEST_RADIUS * POND_WEST_RADIUS:
		return false
	if pos.distance_squared_to(POND_EAST_CENTER) <= POND_EAST_RADIUS * POND_EAST_RADIUS:
		return false
	if _point_in_ellipse(pos, MAGIC_POND_MAIN_CENTER, MAGIC_POND_MAIN_RADII):
		return false
	if _point_in_ellipse(pos, MAGIC_POND_SOUTH_CENTER, MAGIC_POND_SOUTH_RADII):
		return false
	return true


static func get_prop_scale(decor_id: String) -> float:
	return float(PROP_SCALES.get(decor_id, 0.78))


static func get_fallback_texture(decor_id: String) -> Texture2D:
	match decor_id:
		"village_swing":
			return TEX_VILLAGE_SWING
		"village_bench":
			return TEX_VILLAGE_BENCH
		"village_fountain":
			return TEX_VILLAGE_FOUNTAIN
		"village_arch":
			return TEX_VILLAGE_ARCH
		"village_statue":
			return TEX_VILLAGE_STATUE
	return null


class YardShadowOval extends Node2D:
	var rx: float = 14.0
	var ry: float = 5.0
	var alpha: float = 0.24

	func _draw() -> void:
		var col := Color(0.10, 0.22, 0.08, alpha)
		var iry: int = maxi(1, int(roundf(ry)))
		for dy in range(-iry, iry + 1):
			var norm_y: float = float(dy) / maxf(1.0, ry)
			var half_w: float = floorf(rx * sqrt(maxf(0.0, 1.0 - norm_y * norm_y)))
			if half_w >= 1.0:
				draw_rect(Rect2(-half_w, float(dy), half_w * 2.0, 1.0), col)


class LanternGlowHalo extends Node2D:
	var phase_offset: float = 0.0
	var _t: float = 0.0
	var _glow_strength: float = 0.0

	func _process(delta: float) -> void:
		_t += delta
		var phase: String = TimeSystem.get_phase()
		var target: float = 0.08
		if phase == "night":
			target = 1.0
		elif phase == "evening":
			target = 0.74
		elif phase == "morning":
			target = 0.26
		_glow_strength = lerpf(_glow_strength, target, minf(1.0, delta * 3.5))
		queue_redraw()

	func _draw() -> void:
		if _glow_strength <= 0.05:
			return
		var pulse: float = 0.88 + 0.12 * sin(_t * 3.1 + phase_offset)
		var s: float = _glow_strength * pulse
		draw_circle(Vector2.ZERO, 22.0 + 2.0 * pulse, Color(1.0, 0.78, 0.34, 0.11 * s))
		draw_circle(Vector2.ZERO, 13.0 + 1.2 * pulse, Color(1.0, 0.86, 0.46, 0.20 * s))
		draw_circle(Vector2.ZERO, 6.5, Color(1.0, 0.95, 0.72, 0.36 * s))
		if _glow_strength > 0.35:
			for i in range(2):
				var fi: float = float(i)
				var ang: float = _t * (1.7 + fi * 0.5) + phase_offset + fi * PI
				var fx: float = floorf(cos(ang) * (9.0 + fi * 3.5))
				var fy: float = floorf(sin(ang * 1.4) * 5.0 - 2.0)
				var fa: float = (0.45 + 0.50 * (0.5 + 0.5 * sin(_t * 5.2 + fi * 2.1))) * s
				draw_rect(Rect2(fx, fy, 1.5, 1.5), Color(1.0, 0.96, 0.68, fa))


class FlowerbedButterflies extends Node2D:
	var seed_offset: float = 0.0
	var _t: float = 0.0

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var cols: Array[Color] = [
			Color(1.0, 0.72, 0.88, 0.92),
			Color(1.0, 0.93, 0.54, 0.90),
		]
		# Two tiny hovering pastel butterflies above the blooms
		for i in range(2):
			var fi: float = float(i)
			var cycle: float = fmod(_t * (0.38 + fi * 0.11) + seed_offset + fi * 0.48, 1.0)
			var vis_env: float = sin(clampf(cycle, 0.0, 1.0) * PI)
			if vis_env <= 0.06:
				continue
			var bx: float = floorf(sin(_t * (1.6 + fi * 0.4) + seed_offset + fi * 2.3) * 11.0)
			var by: float = floorf(-5.0 - fi * 3.5 + cos(_t * (2.2 + fi * 0.5) + fi) * 3.5)
			var flap: bool = int(floor(_t * 9.0 + fi * 3.0)) % 2 == 0
			var c: Color = cols[i]
			c.a *= vis_env
			var wing_h: float = 2.0 if flap else 1.0
			draw_rect(Rect2(bx - 2.0, by - wing_h, 2.0, wing_h), c)
			draw_rect(Rect2(bx + 1.0, by - wing_h, 2.0, wing_h), c)
			draw_rect(Rect2(bx, by, 1.0, 1.5), Color(0.32, 0.18, 0.14, 0.85 * vis_env))
		# Occasional drifting pastel petal
		var p_cycle: float = fmod(_t * 0.28 + seed_offset * 0.7, 1.0)
		var pa: float = sin(p_cycle * PI) * 0.82
		if pa > 0.08:
			var px: float = floorf(-8.0 + p_cycle * 16.0 + sin(_t * 2.8) * 2.5)
			var py: float = floorf(-2.0 - p_cycle * 11.0)
			draw_rect(Rect2(px, py, 2.0, 1.0), Color(1.0, 0.80, 0.90, pa))


class PumpkinTrophyGlint extends Node2D:
	var _t: float = 0.0

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		for i in range(2):
			var fi: float = float(i)
			var p: float = fmod(_t * 0.65 + fi * 0.52, 1.0)
			var a: float = sin(p * PI)
			if a <= 0.15:
				continue
			var cx: float = floorf(-6.0 + fi * 12.0)
			var cy: float = floorf(-5.0 - fi * 4.0)
			var col := Color(1.0, 0.96, 0.64, a * 0.92)
			draw_rect(Rect2(cx, cy - 2.0, 1.0, 5.0), col)
			draw_rect(Rect2(cx - 2.0, cy, 5.0, 1.0), col)


class FountainWaterFx extends Node2D:
	var seed_offset: float = 0.0
	var _t: float = 0.0

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		# Animated sparkling blue water arcs & falling droplets
		var splash_cols: Array[Color] = [
			Color(0.64, 0.94, 1.0, 0.92),
			Color(0.42, 0.80, 1.0, 0.88),
			Color(0.88, 0.98, 1.0, 0.96),
		]
		for i in range(6):
			var fi: float = float(i)
			var side: float = -1.0 if (i % 2 == 0) else 1.0
			var spread: float = 4.5 + float(i >> 1) * 3.8
			var p: float = fmod(_t * (1.25 + float(i % 3) * 0.18) + seed_offset + fi * 0.19, 1.0)
			var px: float = floorf(side * spread * p)
			var py: float = floorf(-16.0 - sin(p * PI) * 11.5 + p * p * 18.0)
			var alpha: float = sin(clampf(p, 0.0, 1.0) * PI)
			if alpha <= 0.12:
				continue
			var col: Color = splash_cols[i % splash_cols.size()]
			col.a *= alpha
			draw_rect(Rect2(px, py, 2.0, 2.0), col)
			if p < 0.45:
				draw_rect(Rect2(px, py - 1.0, 1.0, 1.0), Color(0.95, 1.0, 1.0, alpha * 0.85))

		# Gentle center jet shimmer + sparkling basin glint
		var jet_h: float = 3.0 + 1.5 * sin(_t * 9.0 + seed_offset)
		draw_rect(Rect2(-1.0, floorf(-18.0 - jet_h), 2.0, ceilf(jet_h)), Color(0.76, 0.96, 1.0, 0.86))
		for j in range(3):
			var fj: float = float(j)
			var gp: float = fmod(_t * 0.95 + seed_offset * 0.7 + fj * 0.34, 1.0)
			var ga: float = sin(gp * PI) * 0.90
			if ga > 0.18:
				var gx: float = floorf(-9.0 + fj * 9.0 + sin(_t * 2.0 + fj) * 1.5)
				var gy: float = floorf(-3.0 + (fj - 1.0) * 1.5)
				draw_rect(Rect2(gx, gy, 2.0, 1.0), Color(0.86, 0.98, 1.0, ga))
				draw_rect(Rect2(gx + 0.5, gy - 1.0, 1.0, 3.0), Color(0.62, 0.92, 1.0, ga * 0.65))


class ArchFairyLightsFx extends Node2D:
	var phase_offset: float = 0.0
	var _t: float = 0.0
	var _glow_strength: float = 0.15

	const BUD_POINTS: Array[Vector2] = [
		Vector2(-24.0, -14.0),
		Vector2(-19.0, -29.0),
		Vector2(-10.0, -39.0),
		Vector2(0.0, -42.0),
		Vector2(10.0, -39.0),
		Vector2(19.0, -29.0),
		Vector2(24.0, -14.0),
	]

	func _process(delta: float) -> void:
		_t += delta
		var phase: String = TimeSystem.get_phase()
		var target: float = 0.16
		if phase == "night":
			target = 1.0
		elif phase == "evening":
			target = 0.78
		elif phase == "morning":
			target = 0.34
		_glow_strength = lerpf(_glow_strength, target, minf(1.0, delta * 3.5))
		queue_redraw()

	func _draw() -> void:
		var warm_halo_alpha: float = _glow_strength * (0.86 + 0.14 * sin(_t * 2.6 + phase_offset))
		if warm_halo_alpha > 0.18:
			draw_circle(Vector2(0.0, -35.0), 28.0, Color(1.0, 0.80, 0.38, 0.09 * warm_halo_alpha))
			draw_circle(Vector2(-18.0, -22.0), 16.0, Color(1.0, 0.82, 0.44, 0.08 * warm_halo_alpha))
			draw_circle(Vector2(18.0, -22.0), 16.0, Color(1.0, 0.82, 0.44, 0.08 * warm_halo_alpha))

		for i in range(BUD_POINTS.size()):
			var pt: Vector2 = BUD_POINTS[i]
			var fi: float = float(i)
			var tw: float = 0.55 + 0.45 * sin(_t * (3.1 + fmod(fi * 0.43, 1.2)) + phase_offset + fi * 1.15)
			var bud_strength: float = maxf(0.28, _glow_strength) * tw
			var tint := Color(1.0, 0.90, 0.52, 1.0) if (i % 2 == 0) else Color(1.0, 0.76, 0.62, 1.0)
			if _glow_strength > 0.25:
				draw_circle(pt, 5.5 + 1.5 * tw, Color(tint.r, tint.g, tint.b, 0.18 * bud_strength))
			draw_rect(Rect2(floorf(pt.x) - 1.0, floorf(pt.y) - 1.0, 2.0, 2.0), Color(tint.r, tint.g, tint.b, 0.78 * bud_strength))
			draw_rect(Rect2(floorf(pt.x), floorf(pt.y), 1.0, 1.0), Color(1.0, 0.99, 0.86, 0.95 * bud_strength))

		# Drifting evening golden motes beneath the floral arch
		if _glow_strength > 0.32:
			for m in range(3):
				var fm: float = float(m)
				var ang: float = _t * (1.2 + fm * 0.35) + phase_offset + fm * 2.1
				var mx: float = floorf(sin(ang) * 16.0)
				var my: float = floorf(-26.0 + cos(ang * 1.3) * 8.0)
				var ma: float = (0.35 + 0.65 * (0.5 + 0.5 * sin(_t * 4.4 + fm * 1.7))) * _glow_strength
				draw_rect(Rect2(mx, my, 1.5, 1.5), Color(1.0, 0.94, 0.62, ma))


class StatueCrownGlintFx extends Node2D:
	var seed_offset: float = 0.0
	var _t: float = 0.0

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		# Shimmering golden 4-point crown sparkles
		var anchors: Array[Vector2] = [
			Vector2(-4.0, -34.0),
			Vector2(4.0, -36.0),
			Vector2(0.0, -29.0),
		]
		for i in range(anchors.size()):
			var fi: float = float(i)
			var p: float = fmod(_t * 0.72 + seed_offset + fi * 0.36, 1.0)
			var a: float = sin(p * PI)
			if a <= 0.16:
				continue
			var cx: float = floorf(anchors[i].x)
			var cy: float = floorf(anchors[i].y)
			var gold := Color(1.0, 0.93, 0.48, a * 0.95)
			var core := Color(1.0, 1.0, 0.88, a)
			draw_rect(Rect2(cx, cy - 2.0, 1.0, 5.0), gold)
			draw_rect(Rect2(cx - 2.0, cy, 5.0, 1.0), gold)
			draw_rect(Rect2(cx, cy, 1.0, 1.0), core)

		# Subtle rising sunlit golden mote
		var mp: float = fmod(_t * 0.42 + seed_offset * 0.6, 1.0)
		var ma: float = sin(mp * PI) * 0.75
		if ma > 0.12:
			var mx: float = floorf(sin(_t * 2.2 + seed_offset) * 7.0)
			var my: float = floorf(-24.0 - mp * 15.0)
			draw_rect(Rect2(mx, my, 1.5, 1.5), Color(1.0, 0.90, 0.42, ma))


class FeederSongbirdsFx extends Node2D:
	var _t: float = 0.0
	const DURATION := 3.6

	func _process(delta: float) -> void:
		_t += delta
		if _t >= DURATION:
			queue_free()
			return
		queue_redraw()

	func _draw_heart(center: Vector2, col: Color) -> void:
		var cx: float = floorf(center.x)
		var cy: float = floorf(center.y)
		draw_rect(Rect2(cx - 2.0, cy - 1.0, 2.0, 1.0), col)
		draw_rect(Rect2(cx + 1.0, cy - 1.0, 2.0, 1.0), col)
		draw_rect(Rect2(cx - 2.0, cy, 5.0, 1.0), col)
		draw_rect(Rect2(cx - 1.0, cy + 1.0, 3.0, 1.0), col)
		draw_rect(Rect2(cx, cy + 2.0, 1.0, 1.0), col)

	func _draw_songbird(pos: Vector2, facing: float, body_col: Color, belly_col: Color, wing_up: bool, alpha: float) -> void:
		var bx: float = floorf(pos.x)
		var by: float = floorf(pos.y)
		var bc := Color(body_col.r, body_col.g, body_col.b, alpha)
		var bl := Color(belly_col.r, belly_col.g, belly_col.b, alpha)
		var beak := Color(1.0, 0.78, 0.24, alpha)
		var eye := Color(0.14, 0.08, 0.06, alpha)
		# Tiny 6x4 pixel bird
		draw_rect(Rect2(bx - 2.0, by - 2.0, 5.0, 3.0), bc)
		draw_rect(Rect2(bx - 1.0, by, 3.0, 1.5), bl)
		# Tail & beak oriented by facing
		if facing >= 0.0:
			draw_rect(Rect2(bx - 4.0, by - 2.0, 2.0, 1.0), bc)
			draw_rect(Rect2(bx + 3.0, by - 1.5, 2.0, 1.0), beak)
			draw_rect(Rect2(bx + 1.5, by - 1.5, 1.0, 1.0), eye)
		else:
			draw_rect(Rect2(bx + 3.0, by - 2.0, 2.0, 1.0), bc)
			draw_rect(Rect2(bx - 4.0, by - 1.5, 2.0, 1.0), beak)
			draw_rect(Rect2(bx - 1.5, by - 1.5, 1.0, 1.0), eye)
		# Wing flap
		var wy: float = by - 4.0 if wing_up else by - 1.0
		draw_rect(Rect2(bx - 1.0, wy, 3.0, 1.5), bc.lightened(0.22))

	func _draw() -> void:
		var p: float = clampf(_t / DURATION, 0.0, 1.0)
		var fade_in: float = clampf(_t / 0.35, 0.0, 1.0)
		var fade_out: float = clampf((DURATION - _t) / 0.55, 0.0, 1.0)
		var alpha: float = minf(fade_in, fade_out)

		# Bird 1: sky-blue forest songbird hopping on the left rim / fluttering
		var b1_pos: Vector2
		if p < 0.22:
			var t0: float = p / 0.22
			b1_pos = Vector2(lerpf(-26.0, -9.0, t0), lerpf(-34.0, -18.0, t0) - sin(t0 * PI) * 5.0)
		elif p < 0.78:
			var hop: float = absf(sin(_t * 6.5)) * 3.5
			b1_pos = Vector2(-9.0 + sin(_t * 2.2) * 2.5, -18.0 - hop)
		else:
			var t1: float = (p - 0.78) / 0.22
			b1_pos = Vector2(lerpf(-9.0, -28.0, t1), lerpf(-18.0, -38.0, t1))
		var flap1: bool = (p < 0.22 or p >= 0.78) and (int(floor(_t * 14.0)) % 2 == 0)
		_draw_songbird(b1_pos, 1.0 if p < 0.78 else -1.0, Color("#5AA6E8"), Color("#FFF2C6"), flap1, alpha)

		# Bird 2: rosy-breasted robin hopping beside the feeder on the right
		var b2_pos: Vector2
		if p < 0.26:
			var t0: float = p / 0.26
			b2_pos = Vector2(lerpf(28.0, 11.0, t0), lerpf(-30.0, -4.0, t0) - sin(t0 * PI) * 6.0)
		elif p < 0.76:
			var hop2: float = absf(sin(_t * 7.2 + 1.4)) * 4.0
			b2_pos = Vector2(11.0 + cos(_t * 2.4) * 3.0, -4.0 - hop2)
		else:
			var t1: float = (p - 0.76) / 0.24
			b2_pos = Vector2(lerpf(11.0, 30.0, t1), lerpf(-4.0, -36.0, t1))
		var flap2: bool = (p < 0.26 or p >= 0.76) and (int(floor(_t * 14.0 + 1.0)) % 2 == 0)
		_draw_songbird(b2_pos, -1.0 if p < 0.76 else 1.0, Color("#C47254"), Color("#FF8A7A"), flap2, alpha)

		# Floating pixel hearts while birds peck happily
		if p > 0.18 and p < 0.85:
			for i in range(3):
				var fi: float = float(i)
				var hp: float = fmod((_t - 0.55) * 0.65 + fi * 0.34, 1.0)
				if hp < 0.0:
					continue
				var ha: float = sin(hp * PI) * 0.92 * alpha
				var hx: float = -6.0 + fi * 6.5 + sin(_t * 3.2 + fi) * 2.5
				var hy: float = -22.0 - hp * 16.0
				_draw_heart(Vector2(hx, hy), Color(1.0, 0.48, 0.68, ha))


class YardPropNode extends Node2D:
	var placement_index: int = -1
	var decor_id: String = ""
	var interact_kind: String = ""
	var prompt_key: String = ""
	var emits_light: bool = false
	var owner_layer: Node2D = null

	var _pivot: Node2D = null
	var _sprite: Sprite2D = null
	var _area: Area2D = null
	var _interact_cd: float = 0.0
	var _clock: float = 0.0
	var _base_scale: float = 0.78
	var _active_tween: Tween = null
	var _is_swaying: bool = false

	func setup(idx: int, def: Dictionary, world_pos: Vector2, prop_scale: float, layer_ref: Node2D) -> void:
		placement_index = idx
		decor_id = str(def.get("id", ""))
		interact_kind = str(def.get("interact_kind", def.get("action", "")))
		if interact_kind.is_empty():
			match decor_id:
				"village_swing":
					interact_kind = "swing"
				"village_bench":
					interact_kind = "bench"
				"village_fountain":
					interact_kind = "fountain"
				"village_arch":
					interact_kind = "arch"
				"village_statue":
					interact_kind = "statue"
		prompt_key = str(def.get("prompt_key", ""))
		emits_light = bool(def.get("light", false)) or decor_id == "yard_lantern" or decor_id == "village_arch" or interact_kind == "arch"
		owner_layer = layer_ref
		position = world_pos
		name = "YardProp_%d_%s" % [idx, decor_id]

		var sprite_path: String = str(def.get("sprite", ""))
		var tex: Texture2D = null
		if not sprite_path.is_empty() and ResourceLoader.exists(sprite_path):
			tex = load(sprite_path) as Texture2D
		if tex == null:
			tex = YardDecorLayer.get_fallback_texture(decor_id)

		_base_scale = prop_scale
		var tex_w: float = float(tex.get_width()) if tex != null else 36.0
		var tex_h: float = float(tex.get_height()) if tex != null else 36.0
		var scaled_w: float = tex_w * _base_scale
		var scaled_h: float = tex_h * _base_scale

		# Soft elliptical meadow ground shadow (walk-through arch uses twin pillar shadows)
		if decor_id == "village_arch" or interact_kind == "arch":
			for side_s: float in [-1.0, 1.0]:
				var pshadow := YardShadowOval.new()
				pshadow.position = Vector2(side_s * scaled_w * 0.34, -1.0)
				pshadow.rx = maxf(6.5, scaled_w * 0.14)
				pshadow.ry = 3.8
				pshadow.alpha = 0.22
				add_child(pshadow)
		else:
			var shadow := YardShadowOval.new()
			shadow.position = Vector2(0.0, -1.0)
			shadow.rx = maxf(9.0, scaled_w * 0.44)
			shadow.ry = clampf(scaled_w * 0.14, 3.5, 6.5)
			add_child(shadow)

		# Pivot node allows grounded squash-and-stretch or top-anchored swing rotation
		_pivot = Node2D.new()
		_sprite = Sprite2D.new()
		_sprite.texture = tex
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_sprite.scale = Vector2(_base_scale, _base_scale)
		if interact_kind == "swing":
			_pivot.position = Vector2(0.0, -scaled_h * 0.78)
			_sprite.position = Vector2(0.0, scaled_h * 0.33)
		else:
			_pivot.position = Vector2.ZERO
			_sprite.position = Vector2(0.0, -scaled_h * 0.45)
		_pivot.add_child(_sprite)
		if (decor_id == "village_arch" or interact_kind == "arch") and tex != null:
			var top_arch := Sprite2D.new()
			top_arch.name = "ArchUpperOverlay"
			top_arch.texture = tex
			top_arch.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			top_arch.centered = false
			top_arch.region_enabled = true
			top_arch.region_rect = Rect2(0.0, 0.0, tex_w, roundf(tex_h * 0.44))
			top_arch.scale = Vector2(_base_scale, _base_scale)
			top_arch.position = Vector2(-scaled_w * 0.5, _sprite.position.y - scaled_h * 0.5)
			top_arch.z_index = 8
			_pivot.add_child(top_arch)
		add_child(_pivot)

		# Ambient living prop animations
		if decor_id == "village_arch" or interact_kind == "arch":
			var fairy := ArchFairyLightsFx.new()
			fairy.phase_offset = float(idx) * 1.13
			fairy.position = Vector2.ZERO
			fairy.z_index = 9
			add_child(fairy)
		elif interact_kind == "statue":
			var crown_glint := StatueCrownGlintFx.new()
			crown_glint.seed_offset = float(idx) * 0.79
			crown_glint.position = Vector2(0.0, -scaled_h * 0.24)
			crown_glint.z_index = 2
			add_child(crown_glint)
		elif interact_kind == "fountain":
			var water_fx := FountainWaterFx.new()
			water_fx.seed_offset = float(idx) * 0.61
			water_fx.position = Vector2(0.0, -scaled_h * 0.36)
			water_fx.z_index = 2
			add_child(water_fx)
		elif emits_light or interact_kind == "lantern":
			var halo := LanternGlowHalo.new()
			halo.phase_offset = float(idx) * 1.37
			halo.position = Vector2(0.0, -scaled_h * 0.64)
			halo.z_index = 2
			add_child(halo)
		elif interact_kind == "flowerbed":
			var bfly := FlowerbedButterflies.new()
			bfly.seed_offset = float(idx) * 0.43
			bfly.position = Vector2(0.0, -scaled_h * 0.48)
			bfly.z_index = 2
			add_child(bfly)
		elif interact_kind == "trophy":
			var glint := PumpkinTrophyGlint.new()
			glint.position = Vector2(0.0, -scaled_h * 0.54)
			glint.z_index = 2
			add_child(glint)

		# Interactive Area2D on interactive yard props (walk-through arch has NO collision or blocker)
		if interact_kind in ["bench", "swing", "bounce", "feeder", "fountain", "statue"]:
			_area = Area2D.new()
			_area.collision_layer = 4
			_area.collision_mask = 0
			var col := CollisionShape2D.new()
			var shape := CircleShape2D.new()
			shape.radius = 18.0
			col.shape = shape
			col.position = Vector2(0.0, -4.0)
			_area.add_child(col)
			add_child(_area)

	func _process(delta: float) -> void:
		_clock += delta
		if _interact_cd > 0.0:
			_interact_cd = maxf(0.0, _interact_cd - delta)
		if interact_kind == "swing" and not _is_swaying and _pivot != null:
			_pivot.rotation = sin(_clock * 1.45 + float(placement_index)) * 0.025

	func _is_preview_blocking() -> bool:
		return owner_layer != null and owner_layer.has_method("is_build_preview_active") and bool(owner_layer.call("is_build_preview_active"))

	func get_prompt() -> String:
		if _is_preview_blocking():
			return ""
		if interact_kind == "fountain" or interact_kind == "statue":
			return str(FALLBACK_PROMPTS.get(interact_kind, ""))
		if not prompt_key.is_empty():
			var localized: String = DataRegistry.loc(prompt_key)
			if localized != prompt_key:
				return localized
		return str(FALLBACK_PROMPTS.get(interact_kind, ""))

	func interact(player: Node) -> void:
		if _interact_cd > 0.0:
			return
		if _is_preview_blocking():
			return
		_interact_cd = 1.05

		match interact_kind:
			"bench":
				_interact_bench(player)
			"swing":
				_interact_swing(player)
			"bounce":
				_interact_bounce(player)
			"feeder":
				_interact_feeder(player)
			"fountain":
				_interact_fountain(player)
			"statue":
				_interact_statue(player)

	func _interact_bench(player: Node) -> void:
		FluffSystem.restore_energy(18.0)
		FluffSystem.change_fluffiness(10)
		AudioSystem.play_berry_pick()
		AudioSystem.play_flute_note(783.99, 0.24, 0.13)
		_spawn_burst(Vector2(0.0, -16.0), Color(1.0, 0.92, 0.56, 0.96))
		var bench_toast: String = "Уютно посидели на парковой скамеечке! (+18 бодрости, +10 пуха)" if decor_id == "village_bench" else "Уютно посидели на скамеечке! (+18 бодрости)"
		EventBus.toast_message.emit(bench_toast)

		if player is PlayerPopushok:
			var p: PlayerPopushok = player as PlayerPopushok
			if not p.is_animating_action and not p.is_in_bed and p.has_method("play_choreographed_spot_action"):
				p.play_choreographed_spot_action(global_position + Vector2(0.0, -7.0), "warm", 0.95, "", Callable())
			elif p.has_method("play_interaction_emote"):
				p.play_interaction_emote("warm", 0.95, global_position)

	func _interact_swing(player: Node) -> void:
		FluffSystem.change_fluffiness(14)
		FluffSystem.restore_groom(12.0)
		FluffSystem.restore_energy(10.0)
		AudioSystem.play_celebrate_chord()
		_spawn_burst(Vector2(0.0, -20.0), Color(0.98, 0.84, 1.0, 0.96))
		var swing_toast: String = "Весело покачались на цветочных качелях! (+14 пуха, +10 бодрости)" if decor_id == "village_swing" else "Весело покачались на садовых качелях!"
		EventBus.toast_message.emit(swing_toast)

		if _pivot != null:
			if _active_tween != null and _active_tween.is_valid():
				_active_tween.kill()
			_is_swaying = true
			_active_tween = create_tween()
			_active_tween.tween_property(_pivot, "rotation", 0.20, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			_active_tween.tween_property(_pivot, "rotation", -0.18, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			_active_tween.tween_property(_pivot, "rotation", 0.13, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			_active_tween.tween_property(_pivot, "rotation", -0.07, 0.24).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			_active_tween.tween_property(_pivot, "rotation", 0.0, 0.20).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			_active_tween.tween_callback(func() -> void:
				_is_swaying = false
			)

		if player is PlayerPopushok:
			var p: PlayerPopushok = player as PlayerPopushok
			if not p.is_animating_action and not p.is_in_bed and p.has_method("play_choreographed_spot_action"):
				p.play_choreographed_spot_action(global_position + Vector2(0.0, -8.0), "play", 1.15, "", Callable())
			elif p.has_method("play_interaction_emote"):
				p.play_interaction_emote("play", 1.15, global_position)

	func _interact_bounce(player: Node) -> void:
		AudioSystem.play_boing()
		FluffSystem.change_fluffiness(12)
		FluffSystem.restore_energy(8.0)
		_spawn_burst(Vector2(0.0, -18.0), Color(0.68, 1.0, 0.78, 0.96))
		EventBus.toast_message.emit("Прыг-скок на грибе-батуте!!")

		# Squash-and-stretch spring bounce on mushroom
		if _pivot != null:
			if _active_tween != null and _active_tween.is_valid():
				_active_tween.kill()
			_pivot.scale = Vector2.ONE
			_active_tween = create_tween()
			_active_tween.tween_property(_pivot, "scale", Vector2(1.30, 0.68), 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			_active_tween.tween_property(_pivot, "scale", Vector2(0.82, 1.28), 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_active_tween.tween_property(_pivot, "scale", Vector2(1.10, 0.90), 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			_active_tween.tween_property(_pivot, "scale", Vector2(0.96, 1.05), 0.10).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			_active_tween.tween_property(_pivot, "scale", Vector2.ONE, 0.10).set_trans(Tween.TRANS_SINE)

		if player is PlayerPopushok:
			_play_trampoline_hop(player as PlayerPopushok)

	func _play_trampoline_hop(p: PlayerPopushok) -> void:
		if p.is_animating_action or p.is_in_bed or p.visual == null:
			if p.has_method("play_interaction_emote"):
				p.play_interaction_emote("play", 0.95, global_position)
			return
		p.is_animating_action = true
		p.velocity = Vector2.ZERO
		p.visual.is_moving = false
		EventBus.interact_prompt_changed.emit("")

		var start_pos: Vector2 = p.global_position
		var cap_pos: Vector2 = global_position + Vector2(0.0, -10.0)
		var was_flying: bool = p.is_flying
		var prev_z: int = p.z_index
		var col_shape_var: Variant = p.get("_col_shape")
		var col_shape: CollisionShape2D = col_shape_var as CollisionShape2D
		if col_shape != null:
			col_shape.set_deferred("disabled", true)
		p.z_index = 14
		if was_flying:
			p.visual.set_flying(false)
		p.visual.set_facing(cap_pos.x - start_pos.x)
		p.visual.play_action("play", 1.05)

		# Hop onto mushroom cap
		var tw_on := create_tween()
		tw_on.tween_method(func(t: float) -> void:
			if not is_instance_valid(p):
				return
			p.global_position = start_pos.lerp(cap_pos, t) + Vector2(0.0, -sin(t * PI) * 8.0)
		, 0.0, 1.0, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await tw_on.finished
		if not is_instance_valid(self) or not is_instance_valid(p):
			return

		# High joyful trampoline launch into the air!
		AudioSystem.play_chirp("player_baby")
		_spawn_burst(Vector2(0.0, -26.0), Color(1.0, 0.90, 0.46, 0.98))
		var tw_high := create_tween()
		tw_high.tween_method(func(t: float) -> void:
			if not is_instance_valid(p):
				return
			var arc_y: float = -sin(t * PI) * 34.0
			p.global_position = cap_pos.lerp(start_pos, t) + Vector2(0.0, arc_y)
		, 0.0, 1.0, 0.56).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await tw_high.finished
		if not is_instance_valid(p):
			return

		p.global_position = start_pos
		if col_shape != null:
			col_shape.set_deferred("disabled", false)
		p.z_index = prev_z
		if was_flying and not FluffSystem.is_trepuh_state() and not p.indoor_mode:
			p.visual.set_flying(true)
		p.is_animating_action = false
		if p.has_method("_refresh_prompt"):
			p.call("_refresh_prompt")

	func _interact_feeder(player: Node) -> void:
		FluffSystem.change_fluffiness(10)
		FluffSystem.restore_groom(8.0)
		AudioSystem.play_chirp("snezhik")
		AudioSystem.play_flute_note(1318.51, 0.15, 0.13)
		_spawn_burst(Vector2(0.0, -18.0), Color(1.0, 0.66, 0.80, 0.96))
		EventBus.toast_message.emit("Лесные птички весело склевали ягодки с кормушки!")

		var birds := FeederSongbirdsFx.new()
		birds.z_index = 6
		add_child(birds)

		if player != null and player.has_method("play_interaction_emote"):
			player.play_interaction_emote("greet", 1.05, global_position)

	func _interact_fountain(player: Node) -> void:
		FluffSystem.restore_cleanliness(25.0)
		FluffSystem.change_fluffiness(10)
		AudioSystem.play_wash_splash()
		AudioSystem.play_flute_note(1174.66, 0.22, 0.13)
		_spawn_burst(Vector2(0.0, -22.0), Color(0.56, 0.90, 1.0, 0.96))
		EventBus.toast_message.emit("Освежили лапки у Ягодного фонтанчика! (+25 чистоты, +10 пуха)")

		if player != null and player.has_method("play_interaction_emote"):
			player.play_interaction_emote("groom", 1.0, global_position)

	func _interact_statue(player: Node) -> void:
		FluffSystem.change_fluffiness(12)
		AudioSystem.play_celebrate_chord()
		AudioSystem.play_flute_note(1567.98, 0.26, 0.12)
		_spawn_burst(Vector2(0.0, -24.0), Color(1.0, 0.90, 0.42, 0.98))
		EventBus.toast_message.emit("Полюбовались статуэткой Золотого Попуха — какое вдохновение! (+12 пуха)")

		if player != null and player.has_method("play_interaction_emote"):
			player.play_interaction_emote("greet", 0.95, global_position)

	func _spawn_burst(local_offset: Vector2, col: Color) -> void:
		var p := CPUParticles2D.new()
		p.position = local_offset
		p.one_shot = true
		p.explosiveness = 0.88
		p.amount = 11
		p.lifetime = 0.65
		p.direction = Vector2.UP
		p.spread = 155.0
		p.initial_velocity_min = 10.0
		p.initial_velocity_max = 26.0
		p.gravity = Vector2(0.0, 14.0)
		p.scale_amount_min = 1.4
		p.scale_amount_max = 2.4
		p.color = col
		SparkleFx.style(p, "star")
		p.z_index = 18
		add_child(p)
		p.emitting = true
		var timer := get_tree().create_timer(0.9)
		timer.timeout.connect(func() -> void:
			if is_instance_valid(p):
				p.queue_free()
		)


func _ready() -> void:
	name = "YardDecorLayer"
	y_sort_enabled = true
	position = Vector2.ZERO
	if not EventBus.yard_decor_changed.is_connected(rebuild):
		EventBus.yard_decor_changed.connect(rebuild)
	rebuild()


func _exit_tree() -> void:
	if EventBus.yard_decor_changed.is_connected(rebuild):
		EventBus.yard_decor_changed.disconnect(rebuild)


func _process(delta: float) -> void:
	_clock += delta


func rebuild() -> void:
	for pnode: YardPropNode in _prop_nodes:
		if is_instance_valid(pnode):
			if pnode.get_parent() != null:
				pnode.get_parent().remove_child(pnode)
			pnode.queue_free()
	_prop_nodes.clear()

	for i in range(FluffSystem.yard_decor_placements.size()):
		var entry: Dictionary = FluffSystem.yard_decor_placements[i]
		var decor_id: String = str(entry.get("id", ""))
		var def: Dictionary = FluffSystem.get_yard_decor_def(decor_id)
		if def.is_empty() and VILLAGE_PROP_FALLBACKS.has(decor_id):
			def = VILLAGE_PROP_FALLBACKS[decor_id] as Dictionary
		if def.is_empty():
			continue
		var pos := Vector2(float(entry.get("x", YARD_CENTER.x)), float(entry.get("y", YARD_CENTER.y)))
		var pnode := YardPropNode.new()
		pnode.setup(i, def, pos, get_prop_scale(decor_id), self)
		add_child(pnode)
		_prop_nodes.append(pnode)


func get_dynamic_lights() -> Array[Dictionary]:
	var lights: Array[Dictionary] = []
	for i in range(_prop_nodes.size()):
		var pnode: YardPropNode = _prop_nodes[i]
		if not is_instance_valid(pnode) or not pnode.emits_light:
			continue
		var flick: float = 0.95 + 0.05 * sin(_clock * 4.0 + float(i) * 1.9)
		if pnode.decor_id == "village_arch" or pnode.interact_kind == "arch":
			lights.append({
				"pos": pnode.global_position + Vector2(0.0, -30.0),
				"radius": 88.0,
				"color": Color(1.0, 0.84, 0.48, 1.0),
				"intensity": 0.92 * flick,
			})
		elif pnode.decor_id == "village_statue" or pnode.interact_kind == "statue":
			lights.append({
				"pos": pnode.global_position + Vector2(0.0, -26.0),
				"radius": 62.0,
				"color": Color(1.0, 0.90, 0.46, 1.0),
				"intensity": 0.78 * flick,
			})
		else:
			lights.append({
				"pos": pnode.global_position + Vector2(0.0, -16.0),
				"radius": 68.0,
				"color": Color(1.0, 0.84, 0.48, 1.0),
				"intensity": 0.85 * flick,
			})
	return lights


func find_item_at_world_pos(world_pos: Vector2, radius: float = 22.0) -> int:
	var best_idx: int = -1
	var best_dist: float = radius
	for i in range(FluffSystem.yard_decor_placements.size()):
		var entry: Dictionary = FluffSystem.yard_decor_placements[i]
		var base_pos := Vector2(float(entry.get("x", 0.0)), float(entry.get("y", 0.0)))
		var center_pos := base_pos + Vector2(0.0, -12.0)
		var dist: float = minf(world_pos.distance_to(base_pos), world_pos.distance_to(center_pos))
		if dist <= best_dist:
			best_dist = dist
			best_idx = i
	return best_idx


func get_prop_node_at_index(idx: int) -> Node2D:
	for pnode: YardPropNode in _prop_nodes:
		if is_instance_valid(pnode) and pnode.placement_index == idx:
			return pnode
	return null


func set_build_preview(active: bool, valid_zone: bool = true) -> void:
	_build_preview_active = active
	_build_preview_valid = valid_zone


func is_build_preview_active() -> bool:
	return _build_preview_active
