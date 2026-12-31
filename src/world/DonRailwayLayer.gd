class_name DonRailwayLayer
extends Node2D

## Pillar 1 of Mega-Wave 8: Inventor Don, Wooden Miniature Pumpkin Railway,
## Watermill with Spinning Wheel & Splash Droplets, and Soap Trap for Trepuhs.

const TEX_PUMPKIN_TRAIN := "res://assets/original/props/mw8_pumpkin_train.png"
const TEX_PUMPKIN_LOCO := "res://assets/original/props/mw8_pumpkin_loco.png"
const TEX_PUMPKIN_WAGON := "res://assets/original/props/mw8_pumpkin_wagon.png"
const TEX_WATERMILL := "res://assets/original/props/mw8_watermill.png"
const TEX_WATERMILL_WHEEL := "res://assets/original/props/mw8_watermill_wheel.png"
const TEX_SOAP_TRAP := "res://assets/original/props/mw8_soap_trap.png"
const TEX_DON_NPC := "res://assets/original/props/mw8_don_npc.png"

const TRACK_RX: float = 94.0
const TRACK_RY: float = 54.0
const SLEEPER_COUNT: int = 38
const INTERACT_RADIUS: float = 76.0
const TRAIN_CAR_SCALE: float = 0.48
const WAGON_COUPLER_ARC: float = 37.0
const LOCO_CHIMNEY_OFFSET: Vector2 = Vector2(21.5 * TRAIN_CAR_SCALE, -66.0 * TRAIN_CAR_SCALE)

const WATERMILL_OFFSET: Vector2 = Vector2(-128.0, -34.0)
const WATERWHEEL_AXLE_OFFSET: Vector2 = Vector2(26.0, 12.0)
const WATERMILL_SPLASH_OFFSET: Vector2 = Vector2(28.0, 42.0)
const SOAP_TRAP_OFFSET: Vector2 = Vector2(138.0, -16.0)
const DON_OFFSET: Vector2 = Vector2(0.0, -88.0)
const DON_BASE_SCALE: float = 0.90
const STATION_POST_OFFSET: Vector2 = Vector2(44.0, -68.0)

const TRAIN_BASE_LINEAR_SPEED: float = 44.0
const TRAIN_CELEBRATION_MULT: float = 2.15
const TRAIN_CELEBRATION_DURATION: float = 5.5
const WHEEL_BASE_SPIN_SPEED: float = 1.45

## Configurable world center for Don's railway meadow hub.
var hub_origin: Vector2 = Vector2(540.0, 290.0):
	set(value):
		hub_origin = value
		_sync_hub_layout()

var _clock: float = 0.0
var _train_angle: float = 0.35
var _train_facing_left: bool = false
var _wagon_facing_left: bool = false
var _train_rot: float = 0.0
var _train_x_squash: float = 1.0
var _celebration_timer: float = 0.0
var _mill_boost_timer: float = 0.0
var _bubble_boost_timer: float = 0.0
var _player_near_ratio: float = 0.0
var _last_prompt_near: bool = false
var _prompt_check_ttl: float = 0.0

var _steam_accum: float = 0.0
var _splash_accum: float = 0.0
var _bubble_accum: float = 0.0
var _sparkle_accum: float = 0.0

var _last_seen_rides: int = 0
var _last_seen_catches: int = 0
var _last_seen_flour: int = 0

var _steam_puffs: Array[Dictionary] = []
var _water_droplets: Array[Dictionary] = []
var _soap_bubbles: Array[Dictionary] = []
var _don_sparkles: Array[Dictionary] = []

var _track_layer: _RailwayTrackGround
var _props_ysort: Node2D
var _fx_layer: _RailwayFxOverlay
var _nameplate_layer: _DonNameplateLayer

var _watermill_root: Node2D
var _watermill_sprite: Sprite2D
var _waterwheel_sprite: Sprite2D
var _soap_trap_root: Node2D
var _soap_trap_sprite: Sprite2D
var _station_post: _StationPostVisual
var _don_root: Node2D
var _don_sprite: Sprite2D
var _train_root: Node2D
var _train_sprite: Sprite2D
var _wagon_root: Node2D
var _wagon_sprite: Sprite2D


static func _load_tex_safe(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if ResourceLoader.exists(path):
		var res: Resource = load(path)
		if res is Texture2D:
			return res as Texture2D
	var abs_path: String = ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_path):
		var img := Image.new()
		if img.load(abs_path) == OK:
			return ImageTexture.create_from_image(img)
	return null


# ==============================================================================
# VISUAL SUB-LAYERS
# ==============================================================================

class _RailwayTrackGround extends Node2D:
	var owner_layer: DonRailwayLayer

	func _init() -> void:
		name = "TrackGround"
		z_index = -2
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		if owner_layer == null:
			return
		var center: Vector2 = owner_layer.hub_origin
		var rx: float = TRACK_RX
		var ry: float = TRACK_RY

		# 1. Warm meadow grass tufts tucked outside and inside the oval track
		_draw_grass_tufts(center)

		# 2. Ground shadows for static landmarks (watermill, soap trap, Don, station)
		_draw_oval_filled(center + WATERMILL_OFFSET + Vector2(0.0, 34.0), 42.0, 11.0, Color(0.07, 0.05, 0.02, 0.25))
		_draw_oval_filled(center + SOAP_TRAP_OFFSET + Vector2(0.0, 18.0), 21.0, 6.5, Color(0.07, 0.05, 0.02, 0.24))
		_draw_oval_filled(center + DON_OFFSET + Vector2(0.0, 21.0), 15.0, 5.0, Color(0.07, 0.05, 0.02, 0.26))
		_draw_oval_filled(center + STATION_POST_OFFSET + Vector2(0.0, 6.0), 11.0, 4.0, Color(0.07, 0.05, 0.02, 0.22))

		# 2b. Cozy timber boarding platform deck cleanly north of the oval track!
		var plat_rect := Rect2(center.x - 38.0, center.y - 80.0, 76.0, 16.0)
		draw_rect(Rect2(plat_rect.position + Vector2(0.0, 2.0), plat_rect.size), Color(0.08, 0.05, 0.02, 0.34))
		draw_rect(plat_rect, Color(0.26, 0.15, 0.07, 0.98))
		draw_rect(plat_rect.grow(-1.5), Color(0.56, 0.37, 0.20, 0.98))
		for px_i in range(0, 11):
			var lx: float = plat_rect.position.x + 4.0 + float(px_i) * 6.4
			draw_line(Vector2(lx, plat_rect.position.y + 2.0), Vector2(lx, plat_rect.end.y - 2.0), Color(0.36, 0.21, 0.10, 0.85), 1.0)
		draw_line(Vector2(plat_rect.position.x + 2.0, plat_rect.position.y + 2.0), Vector2(plat_rect.end.x - 2.0, plat_rect.position.y + 2.0), Color(0.84, 0.67, 0.40, 0.88), 1.0)

		# 3. Layered dappled gravel & warm earth railway embankment bed
		_draw_ellipse_stroke(center + Vector2(0.0, 1.5), rx, ry, 17.0, Color(0.24, 0.17, 0.09, 0.34), 60)
		_draw_ellipse_stroke(center, rx, ry, 14.5, Color(0.49, 0.38, 0.24, 0.56), 60)
		_draw_ellipse_stroke(center, rx, ry, 10.0, Color(0.62, 0.50, 0.33, 0.48), 60)
		# Deterministic pixel gravel pebbles along ballast
		for p_i: int in range(72):
			var pt_ang: float = float(p_i) * TAU / 72.0
			var radial_off: float = (sin(float(p_i) * 7.3) * 5.2)
			var prx: float = rx + radial_off
			var pry: float = ry + radial_off * 0.72
			var pp: Vector2 = center + Vector2(roundf(cos(pt_ang) * prx), roundf(sin(pt_ang) * pry))
			var pcol: Color = Color(0.76, 0.66, 0.49, 0.75) if (p_i % 2 == 0) else Color(0.34, 0.25, 0.15, 0.68)
			draw_rect(Rect2(pp.x, pp.y, 2.0, 1.5), pcol)

		# 4. Richly beveled oak timber sleepers with ground shadows & brass rail spikes
		for i: int in range(SLEEPER_COUNT):
			var t: float = float(i) * TAU / float(SLEEPER_COUNT)
			var pt: Vector2 = center + Vector2(cos(t) * rx, sin(t) * ry)
			var normal: Vector2 = Vector2(cos(t) / rx, sin(t) / ry).normalized()
			var p_in: Vector2 = pt - normal * 6.8
			var p_out: Vector2 = pt + normal * 6.8
			# Drop shadow beneath each wooden tie
			draw_line(p_in + Vector2(0.0, 1.5), p_out + Vector2(0.0, 1.5), Color(0.10, 0.06, 0.02, 0.50), 4.5)
			# Dark oak tie outline & warm wood top grain
			draw_line(p_in, p_out, Color(0.20, 0.11, 0.05, 0.98), 4.2)
			draw_line(p_in + normal * 0.8, p_out - normal * 0.8, Color(0.49, 0.31, 0.15, 0.98), 2.4)
			draw_line(p_in + normal * 1.4 + Vector2(0.0, -0.5), p_out - normal * 1.4 + Vector2(0.0, -0.5), Color(0.68, 0.47, 0.25, 0.78), 1.0)
			# Gleaming iron/brass rail tie spikes
			var sp_in: Vector2 = pt - normal * 3.4
			var sp_out: Vector2 = pt + normal * 3.4
			draw_rect(Rect2(roundf(sp_in.x) - 0.5, roundf(sp_in.y) - 0.5, 1.5, 1.5), Color(0.94, 0.80, 0.42, 0.92))
			draw_rect(Rect2(roundf(sp_out.x) - 0.5, roundf(sp_out.y) - 0.5, 1.5, 1.5), Color(0.94, 0.80, 0.42, 0.92))

		# 5. Twin recessed steel-and-brass rails with metallic rim gleam
		var outer_rx: float = rx + 3.6
		var outer_ry: float = ry + 3.1
		var inner_rx: float = rx - 3.6
		var inner_ry: float = ry - 3.1

		_draw_ellipse_stroke(center + Vector2(0.0, 1.2), outer_rx, outer_ry, 3.0, Color(0.14, 0.09, 0.05, 0.95), 72)
		_draw_ellipse_stroke(center, outer_rx, outer_ry, 2.2, Color(0.44, 0.37, 0.28, 0.98), 72)
		_draw_ellipse_stroke(center + Vector2(0.0, -0.6), outer_rx, outer_ry, 1.0, Color(0.90, 0.84, 0.66, 0.92), 72)

		_draw_ellipse_stroke(center + Vector2(0.0, 1.2), inner_rx, inner_ry, 3.0, Color(0.14, 0.09, 0.05, 0.95), 72)
		_draw_ellipse_stroke(center, inner_rx, inner_ry, 2.2, Color(0.44, 0.37, 0.28, 0.98), 72)
		_draw_ellipse_stroke(center + Vector2(0.0, -0.6), inner_rx, inner_ry, 1.0, Color(0.90, 0.84, 0.66, 0.92), 72)

		# 6. Moving contact shadows & brass coupler rod linking locomotive and berry wagon on the rails
		var train_pos: Vector2 = owner_layer.get_train_track_pos()
		var wagon_pos: Vector2 = owner_layer.get_wagon_track_pos()
		_draw_oval_filled(train_pos + Vector2(0.0, 2.0), 18.0, 4.5, Color(0.08, 0.05, 0.02, 0.30))
		_draw_oval_filled(wagon_pos + Vector2(0.0, 2.0), 13.0, 4.0, Color(0.08, 0.05, 0.02, 0.28))
		var coupler_a: Vector2 = train_pos + Vector2(0.0, -5.0)
		var coupler_b: Vector2 = wagon_pos + Vector2(0.0, -5.0)
		draw_line(coupler_a, coupler_b, Color(0.18, 0.10, 0.04, 0.96), 4.0)
		draw_line(coupler_a, coupler_b, Color(0.82, 0.64, 0.28, 0.98), 2.0)

	func _draw_grass_tufts(center: Vector2) -> void:
		var tufts: Array[Vector2] = [
			Vector2(-62.0, -18.0),
			Vector2(-28.0, 22.0),
			Vector2(18.0, -14.0),
			Vector2(48.0, 14.0),
			Vector2(-10.0, 4.0),
			Vector2(-108.0, 28.0),
			Vector2(-74.0, 56.0),
			Vector2(12.0, 68.0),
			Vector2(86.0, 48.0),
			Vector2(114.0, 18.0),
			Vector2(76.0, -54.0),
			Vector2(-52.0, -64.0),
		]
		var blade_dark := Color(0.28, 0.49, 0.20, 0.92)
		var blade_warm := Color(0.49, 0.68, 0.25, 0.94)
		var flower_cols: Array[Color] = [
			Color(0.99, 0.88, 0.38, 0.95),
			Color(0.98, 0.78, 0.86, 0.95),
			Color(0.84, 0.94, 1.0, 0.95),
		]
		for i: int in range(tufts.size()):
			var tp: Vector2 = center + tufts[i]
			var sway: float = sin(owner_layer._clock * 2.1 + float(i) * 0.9) * 0.8
			draw_rect(Rect2(roundf(tp.x - 3.0), roundf(tp.y - 2.0), 2.0, 4.0), blade_dark)
			draw_rect(Rect2(roundf(tp.x + sway), roundf(tp.y - 4.0), 2.0, 6.0), blade_warm)
			draw_rect(Rect2(roundf(tp.x + 3.0), roundf(tp.y - 3.0), 2.0, 5.0), blade_dark)
			if i % 3 == 0:
				var fcol: Color = flower_cols[i % flower_cols.size()]
				draw_rect(Rect2(roundf(tp.x + 1.0 + sway), roundf(tp.y - 5.0), 2.0, 2.0), fcol)

	func _draw_oval_filled(center: Vector2, rx: float, ry: float, col: Color) -> void:
		var pts := PackedVector2Array()
		for i: int in range(18):
			var a: float = float(i) * TAU / 18.0
			pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
		draw_colored_polygon(pts, col)

	func _draw_ellipse_stroke(center: Vector2, rx: float, ry: float, width: float, col: Color, segs: int) -> void:
		var pts := PackedVector2Array()
		for i: int in range(segs + 1):
			var a: float = float(i) * TAU / float(segs)
			pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
		draw_polyline(pts, col, width, false)


class _StationPostVisual extends Node2D:
	var clock: float = 0.0
	var _lantern_tex: Texture2D

	func _init() -> void:
		name = "StationPost"
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if ResourceLoader.exists("res://assets/original/festivals/fest_lantern_post.png"):
			_lantern_tex = load("res://assets/original/festivals/fest_lantern_post.png")

	func _draw() -> void:
		var glow: float = 0.78 + 0.22 * sin(clock * 4.2)
		if _lantern_tex != null:
			draw_circle(Vector2(0.0, -24.0), 14.0 * glow, Color(1.0, 0.84, 0.36, 0.20))
			draw_texture_rect(_lantern_tex, Rect2(-18.0, -48.0, 36.0, 56.0), false)
			return
		draw_rect(Rect2(-3.0, -24.0, 6.0, 40.0), Color(0.20, 0.11, 0.05, 1.0))


class _RailwayFxOverlay extends Node2D:
	var owner_layer: DonRailwayLayer

	func _init() -> void:
		name = "RailwayFxOverlay"
		z_index = 4
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		if owner_layer == null:
			return

		var center: Vector2 = owner_layer.hub_origin
		var mill_splash_pos: Vector2 = center + WATERMILL_OFFSET + WATERMILL_SPLASH_OFFSET

		# 1. Animated rippling splash pool & water droplets under the watermill wheel
		var r1: float = fmod(owner_layer._clock * 1.15, 1.0)
		var r2: float = fmod(owner_layer._clock * 1.15 + 0.5, 1.0)
		_draw_ripple_arc(mill_splash_pos, 5.0 + r1 * 11.0, 2.2 + r1 * 4.2, Color(0.86, 0.98, 1.0, (1.0 - r1) * 0.65))
		_draw_ripple_arc(mill_splash_pos, 5.0 + r2 * 11.0, 2.2 + r2 * 4.2, Color(0.86, 0.98, 1.0, (1.0 - r2) * 0.65))

		for drop: Dictionary in owner_layer._water_droplets:
			var age: float = float(drop.get("age", 0.0))
			var life: float = maxf(0.01, float(drop.get("life", 0.5)))
			var alpha: float = sin(clampf(age / life, 0.0, 1.0) * PI)
			var dx: float = roundf(float(drop.get("x", 0.0)))
			var dy: float = roundf(float(drop.get("y", 0.0)))
			var sz: float = float(drop.get("sz", 2.0))
			var col: Color = drop.get("col", Color(0.76, 0.96, 1.0, 1.0)) as Color
			draw_rect(Rect2(dx, dy, sz, sz), Color(col.r, col.g, col.b, alpha * 0.92))

		# 2. Rising creamy pixel steam puffs (and golden steam hearts during celebration!)
		for puff: Dictionary in owner_layer._steam_puffs:
			var age: float = float(puff.get("age", 0.0))
			var life: float = maxf(0.01, float(puff.get("life", 1.2)))
			var t: float = clampf(age / life, 0.0, 1.0)
			var alpha: float = sin(minf(t * 4.5, 1.0) * PI * 0.5) * (1.0 - pow(t, 1.5))
			var px: float = roundf(float(puff.get("x", 0.0)))
			var py: float = roundf(float(puff.get("y", 0.0)))
			var is_heart: bool = bool(puff.get("is_heart", false))
			if is_heart:
				_draw_pixel_heart(Vector2(px, py), Color(1.0, 0.86, 0.28, alpha * 0.96), Color(1.0, 0.98, 0.78, alpha))
			else:
				var r: float = lerpf(float(puff.get("r0", 2.5)), float(puff.get("r1", 5.5)), t)
				draw_circle(Vector2(px, py), r + 0.8, Color(0.86, 0.79, 0.68, alpha * 0.48))
				draw_circle(Vector2(px, py), r, Color(0.99, 0.96, 0.89, alpha * 0.88))
				draw_rect(Rect2(px - 1.0, py - 1.0, 2.0, 2.0), Color(1.0, 1.0, 0.98, alpha * 0.92))

		# 3. Rising translucent rainbow soap bubbles from the Soap Trap
		for bub: Dictionary in owner_layer._soap_bubbles:
			var age: float = float(bub.get("age", 0.0))
			var life: float = maxf(0.01, float(bub.get("life", 2.0)))
			var t: float = clampf(age / life, 0.0, 1.0)
			var alpha: float = sin(minf(t * 5.0, 1.0) * PI * 0.5) * (1.0 - pow(t, 2.4))
			var bx: float = float(bub.get("x", 0.0)) + sin(age * 3.1 + float(bub.get("phase", 0.0))) * 4.5
			var by: float = float(bub.get("y", 0.0))
			var br: float = float(bub.get("r", 4.0)) * (0.85 + 0.25 * sin(t * PI))
			var rim: Color = bub.get("col", Color(0.76, 0.88, 1.0, 1.0)) as Color
			draw_circle(Vector2(bx, by), br, Color(rim.r, rim.g, rim.b, alpha * 0.28))
			draw_arc(Vector2(bx, by), br, 0.0, TAU, 14, Color(rim.r, rim.g, rim.b, alpha * 0.88), 1.2)
			draw_rect(Rect2(roundf(bx - br * 0.45), roundf(by - br * 0.45), 1.5, 1.5), Color(1.0, 1.0, 1.0, alpha * 0.95))

		# 4. Soft golden sparkle around Inventor Don when the player approaches!
		if owner_layer._player_near_ratio > 0.02:
			var near_a: float = owner_layer._player_near_ratio
			var don_pos: Vector2 = center + DON_OFFSET
			var pulse: float = 0.72 + 0.28 * sin(owner_layer._clock * 4.0)
			draw_circle(don_pos + Vector2(0.0, -4.0), 22.0 * pulse, Color(1.0, 0.88, 0.42, 0.14 * near_a))
			draw_circle(don_pos + Vector2(0.0, -4.0), 13.0 * pulse, Color(1.0, 0.94, 0.62, 0.16 * near_a))

		for sp: Dictionary in owner_layer._don_sparkles:
			var age: float = float(sp.get("age", 0.0))
			var life: float = maxf(0.01, float(sp.get("life", 0.9)))
			var t: float = clampf(age / life, 0.0, 1.0)
			var alpha: float = sin(t * PI)
			var sx: float = roundf(float(sp.get("x", 0.0)))
			var sy: float = roundf(float(sp.get("y", 0.0)))
			var sr: float = float(sp.get("r", 3.0))
			_draw_star4(Vector2(sx, sy), sr, Color(1.0, 0.90, 0.38, alpha * 0.95))
			draw_rect(Rect2(sx, sy, 1.0, 1.0), Color(1.0, 1.0, 0.94, alpha))

	func _draw_ripple_arc(center: Vector2, rx: float, ry: float, col: Color) -> void:
		var pts := PackedVector2Array()
		for i: int in range(15):
			var a: float = float(i) * TAU / 14.0
			pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
		draw_polyline(pts, col, 1.1, false)

	func _draw_star4(center: Vector2, r: float, col: Color) -> void:
		SparkleFx.draw_star_glint(self, center, maxf(6.5, r * 2.6), col, r >= 3.0)

	func _draw_pixel_heart(c: Vector2, col: Color, hi: Color) -> void:
		draw_rect(Rect2(c.x - 3.0, c.y - 2.0, 2.0, 2.0), col)
		draw_rect(Rect2(c.x + 1.0, c.y - 2.0, 2.0, 2.0), col)
		draw_rect(Rect2(c.x - 4.0, c.y - 1.0, 8.0, 2.0), col)
		draw_rect(Rect2(c.x - 3.0, c.y + 1.0, 6.0, 1.0), col)
		draw_rect(Rect2(c.x - 2.0, c.y + 2.0, 4.0, 1.0), col)
		draw_rect(Rect2(c.x - 1.0, c.y + 3.0, 2.0, 1.0), col)
		draw_rect(Rect2(c.x - 2.0, c.y - 1.0, 1.0, 1.0), hi)


class _DonNameplateLayer extends Node2D:
	var owner_layer: DonRailwayLayer

	func _init() -> void:
		name = "DonNameplate"
		z_index = 6
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	func _draw() -> void:
		if owner_layer == null:
			return
		var font: Font = PopuhovoTheme.get_bold_font()
		if font == null:
			return
		var don_pos: Vector2 = owner_layer.hub_origin + DON_OFFSET
		var bob: float = sin(owner_layer._clock * 2.2) * 1.1
		var near_boost: float = owner_layer._player_near_ratio
		var label_text: String = "Изобретатель Дон"
		var font_sz: int = 8
		var pw: float = 84.0
		var ph: float = 14.0
		var px: float = don_pos.x - pw * 0.5
		var py: float = don_pos.y - 47.0 + bob
		var r := Rect2(px, py, pw, ph)
		var bg_col := Color(0.16, 0.09, 0.04, 0.84 + 0.10 * near_boost)
		var rim_col := Color(0.88, 0.70, 0.30, 0.86).lerp(Color(1.0, 0.90, 0.44, 1.0), near_boost)
		draw_rect(Rect2(px, py + 1.0, pw, ph), Color(0.05, 0.02, 0.01, 0.35))
		draw_rect(r, bg_col)
		draw_rect(r, rim_col, false, 1.0)
		draw_string(
			font,
			Vector2(px + 2.0, py + 10.2),
			label_text,
			HORIZONTAL_ALIGNMENT_CENTER,
			pw - 4.0,
			font_sz,
			Color(1.0, 0.96, 0.84, 1.0)
		)


# ==============================================================================
# LIFECYCLE
# ==============================================================================

func _init() -> void:
	name = "DonRailwayLayer"
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_build_scene_nodes()
	_sync_hub_layout()
	_sync_activity_snapshots()

	if not EventBus.canon_expansion_updated.is_connected(_on_canon_expansion_updated):
		EventBus.canon_expansion_updated.connect(_on_canon_expansion_updated)
	if not EventBus.game_loaded.is_connected(_sync_activity_snapshots):
		EventBus.game_loaded.connect(_sync_activity_snapshots)
	if not EventBus.new_game_started.is_connected(_sync_activity_snapshots):
		EventBus.new_game_started.connect(_sync_activity_snapshots)


func _exit_tree() -> void:
	if EventBus.canon_expansion_updated.is_connected(_on_canon_expansion_updated):
		EventBus.canon_expansion_updated.disconnect(_on_canon_expansion_updated)
	if EventBus.game_loaded.is_connected(_sync_activity_snapshots):
		EventBus.game_loaded.disconnect(_sync_activity_snapshots)
	if EventBus.new_game_started.is_connected(_sync_activity_snapshots):
		EventBus.new_game_started.disconnect(_sync_activity_snapshots)


func _build_scene_nodes() -> void:
	_track_layer = _RailwayTrackGround.new()
	_track_layer.owner_layer = self
	add_child(_track_layer)

	_props_ysort = Node2D.new()
	_props_ysort.name = "HubPropsYSort"
	_props_ysort.y_sort_enabled = true
	_props_ysort.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_props_ysort)

	# 1. Watermill + separately rotating Waterwheel at right axle
	_watermill_root = Node2D.new()
	_watermill_root.name = "DonWatermill"
	_watermill_root.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_props_ysort.add_child(_watermill_root)

	_watermill_sprite = Sprite2D.new()
	_watermill_sprite.name = "MillBody"
	_watermill_sprite.texture = _load_tex_safe(TEX_WATERMILL)
	_watermill_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_watermill_sprite.scale = Vector2(0.62, 0.62)
	_watermill_root.add_child(_watermill_sprite)

	_waterwheel_sprite = Sprite2D.new()
	_waterwheel_sprite.name = "MillWheel"
	_waterwheel_sprite.texture = _load_tex_safe(TEX_WATERMILL_WHEEL)
	_waterwheel_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_waterwheel_sprite.position = WATERWHEEL_AXLE_OFFSET
	_waterwheel_sprite.visible = false
	_watermill_root.add_child(_waterwheel_sprite)

	# 2. Soap Trap for stray Trepuhs
	_soap_trap_root = Node2D.new()
	_soap_trap_root.name = "DonSoapTrap"
	_soap_trap_root.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_props_ysort.add_child(_soap_trap_root)

	_soap_trap_sprite = Sprite2D.new()
	_soap_trap_sprite.name = "SoapTrapSprite"
	_soap_trap_sprite.texture = _load_tex_safe(TEX_SOAP_TRAP)
	_soap_trap_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_soap_trap_sprite.scale = Vector2(0.50, 0.50)
	_soap_trap_root.add_child(_soap_trap_sprite)

	# 3. Tiny Wooden Station Post
	_station_post = _StationPostVisual.new()
	_props_ysort.add_child(_station_post)

	# 4. Inventor Don NPC
	_don_root = Node2D.new()
	_don_root.name = "InventorDonNpc"
	_don_root.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_props_ysort.add_child(_don_root)

	_don_sprite = Sprite2D.new()
	_don_sprite.name = "DonSprite"
	_don_sprite.texture = _load_tex_safe(TEX_DON_NPC)
	_don_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_don_sprite.scale = Vector2(DON_BASE_SCALE, DON_BASE_SCALE)
	_don_sprite.offset = Vector2(0.0, -40.0)
	_don_sprite.position = Vector2(0.0, 22.0)
	_don_root.add_child(_don_sprite)

	# 5. Articulated 2-car Pumpkin Steam Train (Locomotive + Berry Wagon) locked onto the oval rails
	_train_root = Node2D.new()
	_train_root.name = "PumpkinTrain"
	_train_root.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_props_ysort.add_child(_train_root)

	_train_sprite = Sprite2D.new()
	_train_sprite.name = "TrainSprite"
	var loco_tex: Texture2D = _load_tex_safe(TEX_PUMPKIN_LOCO)
	if loco_tex == null:
		loco_tex = _load_tex_safe(TEX_PUMPKIN_TRAIN)
	_train_sprite.texture = loco_tex
	_train_sprite.centered = true
	_train_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_train_sprite.scale = Vector2(TRAIN_CAR_SCALE, TRAIN_CAR_SCALE)
	if loco_tex != null:
		_train_sprite.offset = Vector2(0.0, -float(loco_tex.get_height()) * 0.5)
	_train_root.add_child(_train_sprite)

	_wagon_root = Node2D.new()
	_wagon_root.name = "PumpkinWagon"
	_wagon_root.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_props_ysort.add_child(_wagon_root)

	_wagon_sprite = Sprite2D.new()
	_wagon_sprite.name = "WagonSprite"
	var wagon_tex: Texture2D = _load_tex_safe(TEX_PUMPKIN_WAGON)
	_wagon_sprite.texture = wagon_tex
	_wagon_sprite.centered = true
	_wagon_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_wagon_sprite.scale = Vector2(TRAIN_CAR_SCALE, TRAIN_CAR_SCALE)
	if wagon_tex != null:
		_wagon_sprite.offset = Vector2(0.0, -float(wagon_tex.get_height()) * 0.5)
	_wagon_root.add_child(_wagon_sprite)

	# 6. Overhead particle FX & crisp Cyrillic nameplate
	_fx_layer = _RailwayFxOverlay.new()
	_fx_layer.owner_layer = self
	add_child(_fx_layer)

	_nameplate_layer = _DonNameplateLayer.new()
	_nameplate_layer.owner_layer = self
	add_child(_nameplate_layer)


func _sync_hub_layout() -> void:
	if _watermill_root != null:
		_watermill_root.position = hub_origin + WATERMILL_OFFSET
	if _soap_trap_root != null:
		_soap_trap_root.position = hub_origin + SOAP_TRAP_OFFSET
	if _station_post != null:
		_station_post.position = hub_origin + STATION_POST_OFFSET
	if _don_root != null:
		_don_root.position = hub_origin + DON_OFFSET
	if _train_root != null:
		_train_root.position = get_train_track_pos()
	if _wagon_root != null:
		_wagon_root.position = get_wagon_track_pos()
	_update_train_car_transforms(0.0)
	if _track_layer != null:
		_track_layer.queue_redraw()
	if _nameplate_layer != null:
		_nameplate_layer.queue_redraw()


func _sync_activity_snapshots() -> void:
	_last_seen_rides = FluffSystem.don_train_rides
	_last_seen_catches = FluffSystem.don_soap_trap_catches
	_last_seen_flour = FluffSystem.don_watermill_flour


func _on_canon_expansion_updated() -> void:
	if FluffSystem.don_train_rides > _last_seen_rides:
		trigger_train_celebration()
	if FluffSystem.don_soap_trap_catches > _last_seen_catches:
		_bubble_boost_timer = 3.5
		_spawn_soap_bubble_burst(6)
	if FluffSystem.don_watermill_flour > _last_seen_flour:
		_mill_boost_timer = 3.5
	_sync_activity_snapshots()


# ==============================================================================
# PUBLIC API
# ==============================================================================

func get_track_pos_at(angle: float) -> Vector2:
	return hub_origin + Vector2(cos(angle) * TRACK_RX, sin(angle) * TRACK_RY)


func get_track_tangent_at(angle: float) -> Vector2:
	return Vector2(-sin(angle) * TRACK_RX, cos(angle) * TRACK_RY)


func get_train_track_pos() -> Vector2:
	return get_track_pos_at(_train_angle)


func get_wagon_angle() -> float:
	# March backward along the ellipse by constant physical arc length so coupler gap stays steady
	var ang: float = _train_angle
	var steps: int = 6
	var step_arc: float = WAGON_COUPLER_ARC / float(steps)
	for _i: int in range(steps):
		var spd: float = maxf(12.0, get_track_tangent_at(ang).length())
		var mid_ang: float = ang - (step_arc * 0.5) / spd
		var mid_spd: float = maxf(12.0, get_track_tangent_at(mid_ang).length())
		ang -= step_arc / mid_spd
	return fposmod(ang, TAU)


func get_wagon_track_pos() -> Vector2:
	return get_track_pos_at(get_wagon_angle())


func _update_train_car_transforms(chug_wobble_freq: float) -> void:
	# Locomotive orientation locked to track tangent
	var loco_t: Vector2 = get_track_tangent_at(_train_angle).normalized()
	if loco_t.x < -0.05:
		_train_facing_left = true
	elif loco_t.x > 0.05:
		_train_facing_left = false
	var loco_raw_tilt: float = clampf(loco_t.y / maxf(0.42, absf(loco_t.x) + 0.34), -0.44, 0.44)
	var bob_y: float = absf(sin(_clock * chug_wobble_freq)) * (-0.9) if chug_wobble_freq > 0.0 else 0.0
	var wobble: float = sin(_clock * chug_wobble_freq * 0.5) * 0.018 if chug_wobble_freq > 0.0 else 0.0
	_train_rot = loco_raw_tilt * (-1.0 if _train_facing_left else 1.0) + wobble
	_train_x_squash = lerpf(0.76, 1.0, pow(absf(loco_t.x), 0.55))

	if _train_root != null:
		_train_root.position = get_train_track_pos()
	if _train_sprite != null:
		_train_sprite.flip_h = _train_facing_left
		_train_sprite.scale = Vector2(TRAIN_CAR_SCALE * _train_x_squash, TRAIN_CAR_SCALE)
		_train_sprite.position = Vector2(0.0, bob_y)
		_train_sprite.rotation = _train_rot

	# Berry wagon orientation locked to its own trailing track tangent
	var wagon_ang: float = get_wagon_angle()
	var wagon_t: Vector2 = get_track_tangent_at(wagon_ang).normalized()
	if wagon_t.x < -0.05:
		_wagon_facing_left = true
	elif wagon_t.x > 0.05:
		_wagon_facing_left = false
	var wagon_raw_tilt: float = clampf(wagon_t.y / maxf(0.42, absf(wagon_t.x) + 0.34), -0.44, 0.44)
	var wagon_bob_y: float = absf(sin(_clock * chug_wobble_freq + 1.1)) * (-0.8) if chug_wobble_freq > 0.0 else 0.0
	var wagon_wobble: float = sin(_clock * chug_wobble_freq * 0.5 + 1.1) * 0.016 if chug_wobble_freq > 0.0 else 0.0
	var wagon_rot: float = wagon_raw_tilt * (-1.0 if _wagon_facing_left else 1.0) + wagon_wobble
	var wagon_x_squash: float = lerpf(0.76, 1.0, pow(absf(wagon_t.x), 0.55))

	if _wagon_root != null:
		_wagon_root.position = get_track_pos_at(wagon_ang)
	if _wagon_sprite != null:
		_wagon_sprite.flip_h = _wagon_facing_left
		_wagon_sprite.scale = Vector2(TRAIN_CAR_SCALE * wagon_x_squash, TRAIN_CAR_SCALE)
		_wagon_sprite.position = Vector2(0.0, wagon_bob_y)
		_wagon_sprite.rotation = wagon_rot


func _is_player_within_hub(player_pos: Vector2) -> bool:
	var base: Vector2 = global_position + hub_origin
	var anchor_points: Array[Vector2] = [
		base + DON_OFFSET,
		base,
		base + STATION_POST_OFFSET,
		base + WATERMILL_OFFSET,
		base + SOAP_TRAP_OFFSET,
	]
	for pt: Vector2 in anchor_points:
		if player_pos.distance_to(pt) <= INTERACT_RADIUS:
			return true
	return false


func get_interact_prompt(player_pos: Vector2) -> Dictionary:
	var near: bool = _is_player_within_hub(player_pos)
	_last_prompt_near = near
	_prompt_check_ttl = 0.35
	if not near:
		return {}
	return {
		"label": "Мастерская Дона [E]",
		"action": "don_workshop",
	}


func interact_near(player_pos: Vector2) -> bool:
	if not _is_player_within_hub(player_pos):
		return false
	AudioSystem.play_ui_click()
	EventBus.don_workshop_requested.emit()
	return true


func trigger_train_celebration() -> void:
	_celebration_timer = TRAIN_CELEBRATION_DURATION
	AudioSystem.play_don_train()
	var smoke_origin: Vector2 = _get_train_chimney_local_pos()
	for i: int in range(6):
		_steam_puffs.append({
			"x": smoke_origin.x + randf_range(-8.0, 8.0),
			"y": smoke_origin.y + randf_range(-4.0, 2.0),
			"vx": randf_range(-12.0, 12.0),
			"vy": randf_range(-34.0, -22.0),
			"age": float(i) * 0.04,
			"life": randf_range(1.1, 1.65),
			"r0": 3.0,
			"r1": 6.5,
			"is_heart": true,
		})


# ==============================================================================
# SIMULATION & ANIMATION LOOP
# ==============================================================================

func _get_train_chimney_local_pos() -> Vector2:
	var base: Vector2 = _train_root.position if _train_root != null else get_train_track_pos()
	var local_y: float = _train_sprite.position.y if _train_sprite != null else 0.0
	var sx: float = -LOCO_CHIMNEY_OFFSET.x * _train_x_squash if _train_facing_left else LOCO_CHIMNEY_OFFSET.x * _train_x_squash
	var local_tip := Vector2(sx, LOCO_CHIMNEY_OFFSET.y).rotated(_train_rot)
	return base + Vector2(0.0, local_y) + local_tip


func _detect_player_near_fallback() -> bool:
	if _prompt_check_ttl > 0.0:
		return _last_prompt_near
	var p_parent: Node = get_parent()
	if p_parent != null:
		var pv: Variant = p_parent.get("player")
		if pv is Node2D and is_instance_valid(pv as Node2D):
			return _is_player_within_hub((pv as Node2D).global_position)
	return false


func _spawn_soap_bubble_burst(count: int) -> void:
	var trap_top: Vector2 = hub_origin + SOAP_TRAP_OFFSET + Vector2(0.0, -14.0)
	var bubble_cols: Array[Color] = [
		Color(0.66, 0.93, 1.0, 1.0),
		Color(0.90, 0.76, 1.0, 1.0),
		Color(1.0, 0.78, 0.90, 1.0),
		Color(0.72, 1.0, 0.88, 1.0),
		Color(1.0, 0.94, 0.68, 1.0),
	]
	for i: int in range(count):
		_soap_bubbles.append({
			"x": trap_top.x + randf_range(-13.0, 13.0),
			"y": trap_top.y + randf_range(-4.0, 4.0),
			"vy": randf_range(-20.0, -11.0),
			"r": randf_range(2.6, 5.2),
			"phase": randf_range(0.0, TAU),
			"age": 0.0,
			"life": randf_range(1.6, 2.7),
			"col": bubble_cols[i % bubble_cols.size()],
		})


func _process(delta: float) -> void:
	_clock += delta
	if _prompt_check_ttl > 0.0:
		_prompt_check_ttl = maxf(0.0, _prompt_check_ttl - delta)
	if _celebration_timer > 0.0:
		_celebration_timer = maxf(0.0, _celebration_timer - delta)
	if _mill_boost_timer > 0.0:
		_mill_boost_timer = maxf(0.0, _mill_boost_timer - delta)
	if _bubble_boost_timer > 0.0:
		_bubble_boost_timer = maxf(0.0, _bubble_boost_timer - delta)

	# 1. Pumpkin train chugging smoothly around oval track at constant linear arc-length speed
	var speed_mult: float = 1.0
	if _celebration_timer > 0.0:
		var ramp: float = minf(1.0, _celebration_timer / 1.2)
		speed_mult = lerpf(1.0, TRAIN_CELEBRATION_MULT, ramp)
	var track_speed: float = maxf(12.0, get_track_tangent_at(_train_angle).length())
	_train_angle = fposmod(_train_angle + (TRAIN_BASE_LINEAR_SPEED * speed_mult / track_speed) * delta, TAU)

	var bob_freq: float = 15.0 if _celebration_timer > 0.0 else 9.5
	_update_train_car_transforms(bob_freq)

	# Emit rising creamy steam puffs (and golden hearts when celebrating!)
	var steam_interval: float = 0.14 if _celebration_timer > 0.0 else 0.30
	_steam_accum += delta
	if _steam_accum >= steam_interval:
		_steam_accum = 0.0
		var chimney_pos: Vector2 = _get_train_chimney_local_pos()
		var spawn_heart: bool = _celebration_timer > 0.0 and randf() < 0.55
		_steam_puffs.append({
			"x": chimney_pos.x + randf_range(-2.0, 2.0),
			"y": chimney_pos.y,
			"vx": (6.0 if _train_facing_left else -6.0) + randf_range(-4.0, 4.0),
			"vy": randf_range(-26.0, -17.0),
			"age": 0.0,
			"life": randf_range(0.95, 1.45),
			"r0": 2.4,
			"r1": 5.8,
			"is_heart": spawn_heart,
		})

	# 2. Watermill spinning waterwheel + splashing droplets
	if _waterwheel_sprite != null:
		var wheel_mult: float = 2.1 if _mill_boost_timer > 0.0 else 1.0
		_waterwheel_sprite.rotation = fmod(_waterwheel_sprite.rotation + WHEEL_BASE_SPIN_SPEED * wheel_mult * delta, TAU)

	var splash_interval: float = 0.10 if _mill_boost_timer > 0.0 else 0.19
	_splash_accum += delta
	if _splash_accum >= splash_interval:
		_splash_accum = 0.0
		var sp_base: Vector2 = hub_origin + WATERMILL_OFFSET + WATERMILL_SPLASH_OFFSET
		var drop_col: Color = Color(0.76, 0.96, 1.0, 1.0) if randf() < 0.65 else Color(0.96, 1.0, 1.0, 1.0)
		_water_droplets.append({
			"x": sp_base.x + randf_range(-9.0, 9.0),
			"y": sp_base.y + randf_range(-3.0, 1.0),
			"vx": randf_range(-16.0, 16.0),
			"vy": randf_range(-24.0, -12.0),
			"age": 0.0,
			"life": randf_range(0.38, 0.62),
			"sz": 2.0 if randf() < 0.6 else 1.5,
			"col": drop_col,
		})

	# 3. Rising rainbow soap bubbles from Soap Trap
	var bub_interval: float = 0.22 if _bubble_boost_timer > 0.0 else 0.56
	_bubble_accum += delta
	if _bubble_accum >= bub_interval:
		_bubble_accum = 0.0
		_spawn_soap_bubble_burst(1)

	# 4. Inventor Don idle breathing & proximity golden sparkle
	if _don_sprite != null:
		var breath: float = sin(_clock * 2.8)
		_don_sprite.scale = Vector2(DON_BASE_SCALE * (1.0 + breath * 0.022), DON_BASE_SCALE * (1.0 - breath * 0.032))

	var is_near: bool = _detect_player_near_fallback()
	var target_near: float = 1.0 if is_near else 0.0
	_player_near_ratio = move_toward(_player_near_ratio, target_near, delta * 3.5)

	if _player_near_ratio > 0.15:
		_sparkle_accum += delta
		if _sparkle_accum >= 0.28:
			_sparkle_accum = 0.0
			var don_center: Vector2 = hub_origin + DON_OFFSET + Vector2(0.0, -4.0)
			_don_sparkles.append({
				"x": don_center.x + randf_range(-18.0, 18.0),
				"y": don_center.y + randf_range(-20.0, 12.0),
				"vy": randf_range(-12.0, -6.0),
				"age": 0.0,
				"life": randf_range(0.65, 1.05),
				"r": randf_range(2.2, 3.8),
			})

	# 5. Station lantern sway
	if _station_post != null:
		_station_post.clock = _clock
		_station_post.queue_redraw()

	# 6. Step particle arrays
	_step_particles(delta)

	if _track_layer != null:
		_track_layer.queue_redraw()
	if _fx_layer != null:
		_fx_layer.queue_redraw()
	if _nameplate_layer != null:
		_nameplate_layer.queue_redraw()


func _step_particles(delta: float) -> void:
	for i: int in range(_steam_puffs.size() - 1, -1, -1):
		var p: Dictionary = _steam_puffs[i]
		var age: float = float(p.get("age", 0.0)) + delta
		if age >= float(p.get("life", 1.2)):
			_steam_puffs.remove_at(i)
		else:
			p["age"] = age
			p["x"] = float(p.get("x", 0.0)) + float(p.get("vx", 0.0)) * delta
			p["y"] = float(p.get("y", 0.0)) + float(p.get("vy", -20.0)) * delta

	for i: int in range(_water_droplets.size() - 1, -1, -1):
		var d: Dictionary = _water_droplets[i]
		var age: float = float(d.get("age", 0.0)) + delta
		if age >= float(d.get("life", 0.5)):
			_water_droplets.remove_at(i)
		else:
			var vy: float = float(d.get("vy", -16.0)) + 68.0 * delta
			d["age"] = age
			d["vy"] = vy
			d["x"] = float(d.get("x", 0.0)) + float(d.get("vx", 0.0)) * delta
			d["y"] = float(d.get("y", 0.0)) + vy * delta

	for i: int in range(_soap_bubbles.size() - 1, -1, -1):
		var b: Dictionary = _soap_bubbles[i]
		var age: float = float(b.get("age", 0.0)) + delta
		if age >= float(b.get("life", 2.0)):
			_soap_bubbles.remove_at(i)
		else:
			b["age"] = age
			b["y"] = float(b.get("y", 0.0)) + float(b.get("vy", -14.0)) * delta

	for i: int in range(_don_sparkles.size() - 1, -1, -1):
		var s: Dictionary = _don_sparkles[i]
		var age: float = float(s.get("age", 0.0)) + delta
		if age >= float(s.get("life", 0.8)):
			_don_sparkles.remove_at(i)
		else:
			s["age"] = age
			s["y"] = float(s.get("y", 0.0)) + float(s.get("vy", -8.0)) * delta
