class_name DragonCastleScene
extends Node2D

## Grand Dragon Castle Hall & snowy Moonlit East Balcony
## ("Замок Дракона · Дворец Ларна и Оци"), unlocked in Chapter VI.

const MAP_W := 640.0
const MAP_H := 440.0
const MAX_LIGHTS := 32

const ARCH_TEX := "res://assets/original/buildings/dragon_castle_arch.png"
const INTERIOR_DIR := "res://assets/original/interior/"

var player: PlayerPopushok
var _cam: Camera2D
var _zoom_level: float = 2.6
var _ysort: Node2D
var _light_mat: ShaderMaterial
var _clock: float = 0.0
var _ui_locked: bool = false

var _static_lights_pr: Array[Vector4] = []
var _static_lights_col: Array[Vector4] = []
var _static_lights_flicker: Array[bool] = []
var _shadow_entries: Array[Vector3] = []

var _chandelier_pivot: Node2D
var _twinkle_layer: StarTwinkleLayer
var _mirror_stand: OtsiMirrorStand
var _trepuhokos_table: TrepuhokosTable
var _frost_pedestal: FrostArtifactPedestal
var _edge_hint_panel: PanelContainer
var _edge_hint_label: Label


class CastleArchitectureLayer extends Node2D:
	func _hash2(x: int, y: int) -> float:
		var n := sin(float(x * 127 + y * 311)) * 43758.5453
		return n - floor(n)

	func _draw() -> void:
		# Deep starry indigo sky backdrop around the castle & east moonlit balcony
		draw_rect(Rect2(-120.0, -90.0, MAP_W + 240.0, MAP_H + 180.0), Color("#10142a"))
		# Soft atmospheric horizon glow
		draw_rect(Rect2(488.0, 120.0, 260.0, 320.0), Color(0.14, 0.20, 0.40, 0.35))
		draw_rect(Rect2(488.0, 220.0, 260.0, 220.0), Color(0.20, 0.28, 0.50, 0.26))

		# Crescent/full frosty moon upper-right above the east balcony
		var moon_pos := Vector2(598.0, 56.0)
		draw_circle(moon_pos, 32.0, Color(0.70, 0.84, 1.0, 0.08))
		draw_circle(moon_pos, 22.0, Color(0.78, 0.88, 1.0, 0.16))
		draw_circle(moon_pos, 13.0, Color("#e8f2ff"))
		draw_circle(moon_pos + Vector2(3.5, -2.5), 10.5, Color("#d4e6ff"))
		draw_circle(moon_pos + Vector2(-4.0, 3.0), 3.0, Color("#c0d6f6"))

		# Static crisp pixel stars
		for i in range(42):
			var sx := int(496.0 + _hash2(i, 11) * 140.0)
			var sy := int(6.0 + _hash2(i, 29) * 428.0)
			if sx > 498 and sx < 616 and sy > 24 and sy < 416:
				continue
			var sc := Color(0.92, 0.96, 1.0, 0.55 + _hash2(i, 47) * 0.40)
			var sz := 2.0 if _hash2(i, 61) > 0.78 else 1.0
			draw_rect(Rect2(float(sx), float(sy), sz, sz), sc)

		# ── Grand Hall polished warm sandstone flagstone floor (x=24..496, y=84..404) ──
		var hall_rect := Rect2(24.0, 84.0, 472.0, 320.0)
		draw_rect(hall_rect, Color("#b88c5c"))
		var tile_w := 32
		var tile_h := 20
		var row := 0
		for ty in range(84, 404, tile_h):
			var offset_x := (row % 2) * 16
			for tx in range(24 - offset_x, 496, tile_w):
				var x0 := maxf(24.0, float(tx))
				var x1 := minf(496.0, float(tx + tile_w))
				var y1 := minf(404.0, float(ty + tile_h))
				var rw := x1 - x0
				var rh := y1 - float(ty)
				if rw <= 0.0 or rh <= 0.0:
					continue
				var h := _hash2(tx + 97, ty + 53)
				var base := Color("#caa06d").lerp(Color("#b68757"), h * 0.85)
				if h > 0.80:
					base = base.lightened(0.06)
				elif h < 0.14:
					base = base.darkened(0.06)
				draw_rect(Rect2(x0 + 1.0, float(ty) + 1.0, rw - 2.0, rh - 2.0), base)
				# Subtle warm top bevel & mortar shadow
				draw_rect(Rect2(x0 + 1.0, float(ty) + 1.0, rw - 2.0, 1.0), base.lightened(0.11))
				draw_rect(Rect2(x0, float(ty), rw, 1.0), Color("#7d5836"))
				draw_rect(Rect2(x0, float(ty), 1.0, rh), Color("#7d5836"))
			row += 1

		# Soft wall ambient occlusion shadow along top & west floor seams
		draw_rect(Rect2(24.0, 88.0, 472.0, 10.0), Color(0.24, 0.12, 0.06, 0.24))
		draw_rect(Rect2(24.0, 84.0, 10.0, 320.0), Color(0.24, 0.12, 0.06, 0.18))

		# ── Snowy Moonlit East Balcony terrace (x=496..616, y=24..416) ──
		var balc_rect := Rect2(496.0, 24.0, 120.0, 392.0)
		draw_rect(balc_rect, Color("#566c8e"))
		var brow := 0
		for ty in range(24, 416, 20):
			var bx_off := (brow % 2) * 14
			for tx in range(496 - bx_off, 616, 28):
				var x0 := maxf(496.0, float(tx))
				var x1 := minf(616.0, float(tx + 28))
				var y1 := minf(416.0, float(ty + 20))
				if x1 <= x0 or y1 <= float(ty):
					continue
				var bh := _hash2(tx + 33, ty + 19)
				var s_col := Color("#6b83a8").lerp(Color("#88a4cc"), bh * 0.75)
				draw_rect(Rect2(x0 + 1.0, float(ty) + 1.0, x1 - x0 - 2.0, y1 - float(ty) - 2.0), s_col)
				draw_rect(Rect2(x0 + 1.0, float(ty) + 1.0, x1 - x0 - 2.0, 1.0), Color(0.84, 0.92, 1.0, 0.35))
			brow += 1

		# Soft snowdrifts hugging the balcony perimeter
		for sn in [
			Rect2(498.0, 30.0, 110.0, 14.0),
			Rect2(588.0, 32.0, 24.0, 140.0),
			Rect2(592.0, 250.0, 20.0, 154.0),
			Rect2(498.0, 390.0, 112.0, 20.0),
			Rect2(506.0, 154.0, 28.0, 12.0),
			Rect2(506.0, 294.0, 26.0, 12.0),
		]:
			draw_rect(sn, Color("#dbeaff"))
			draw_rect(Rect2(sn.position.x, sn.position.y, sn.size.x, 3.0), Color("#f4f9ff"))
		# Delicate snow sparkle flecks on balcony floor
		for i in range(28):
			var fx := 504.0 + _hash2(i, 73) * 102.0
			var fy := 36.0 + _hash2(i, 91) * 366.0
			draw_rect(Rect2(floor(fx), floor(fy), 2.0, 2.0), Color(0.95, 0.98, 1.0, 0.60))

		# Cool moonlit spill through the open doorway onto the warm hall floor
		draw_rect(Rect2(448.0, 180.0, 50.0, 100.0), Color(0.68, 0.84, 1.0, 0.14))
		draw_rect(Rect2(468.0, 184.0, 30.0, 92.0), Color(0.76, 0.90, 1.0, 0.18))

		# ── Upper castle stone wall (x=24..496, y=20..92) ──
		draw_rect(Rect2(24.0, 20.0, 472.0, 72.0), Color("#5a3e38"))
		var wrow := 0
		for wy in range(20, 88, 12):
			var wx_off := (wrow % 2) * 14
			for wx in range(24 - wx_off, 496, 28):
				var x0 := maxf(24.0, float(wx))
				var x1 := minf(496.0, float(wx + 28))
				if x1 <= x0:
					continue
				var wh := _hash2(wx + 5, wy + 71)
				var wc := Color("#6a4a42").lerp(Color("#543832"), wh * 0.7)
				draw_rect(Rect2(x0 + 1.0, float(wy) + 1.0, x1 - x0 - 2.0, 10.0), wc)
				draw_rect(Rect2(x0 + 1.0, float(wy) + 1.0, x1 - x0 - 2.0, 1.0), wc.lightened(0.10))
			wrow += 1
		# Upper wall gold cornice & baseboard molding
		draw_rect(Rect2(20.0, 16.0, 480.0, 6.0), Color("#3b2622"))
		draw_rect(Rect2(24.0, 22.0, 472.0, 3.0), Color("#c99748"))
		draw_rect(Rect2(24.0, 86.0, 472.0, 6.0), Color("#472e28"))
		draw_rect(Rect2(24.0, 86.0, 472.0, 1.5), Color("#a87b3e"))

		# Carved arched pilasters & deep burgundy velvet drapes along the upper wall
		var pilaster_xs := [48.0, 124.0, 212.0, 304.0, 392.0, 468.0]
		for px: float in pilaster_xs:
			# Stone pilaster shaft
			draw_rect(Rect2(px - 7.0, 22.0, 14.0, 66.0), Color("#7d5b4d"))
			draw_rect(Rect2(px - 5.0, 22.0, 3.0, 66.0), Color("#997362"))
			draw_rect(Rect2(px + 4.0, 22.0, 3.0, 66.0), Color("#593d34"))
			# Capital & base
			draw_rect(Rect2(px - 9.0, 22.0, 18.0, 5.0), Color("#c99748"))
			draw_rect(Rect2(px - 9.0, 83.0, 18.0, 6.0), Color("#9b745d"))

		# Deep burgundy velvet drapes between outer pilasters
		for dx in [86.0, 168.0, 348.0, 430.0]:
			draw_rect(Rect2(dx - 16.0, 26.0, 32.0, 56.0), Color("#5c1824"))
			draw_rect(Rect2(dx - 13.0, 26.0, 5.0, 56.0), Color("#7c2231"))
			draw_rect(Rect2(dx - 3.0, 26.0, 6.0, 56.0), Color("#8a2838"))
			draw_rect(Rect2(dx + 8.0, 26.0, 5.0, 56.0), Color("#6f1e2c"))
			# Gold curtain rod & bottom fringe
			draw_rect(Rect2(dx - 18.0, 24.0, 36.0, 3.0), Color("#d4a44e"))
			draw_rect(Rect2(dx - 16.0, 79.0, 32.0, 3.0), Color("#d4a44e"))
			# Gold tassel tie
			draw_rect(Rect2(dx - 17.0, 58.0, 34.0, 2.0), Color("#e5ba62"))

		# Wall brass torch/candle sconces on selected pilasters
		for sx: float in [48.0, 124.0, 304.0, 468.0]:
			draw_rect(Rect2(sx - 3.0, 52.0, 6.0, 8.0), Color("#b58438"))
			draw_rect(Rect2(sx - 4.0, 50.0, 8.0, 3.0), Color("#e2b45a"))
			draw_rect(Rect2(sx - 1.5, 43.0, 3.0, 7.0), Color("#fff2cc"))
			# Flame glow
			draw_circle(Vector2(sx, 40.0), 8.0, Color(1.0, 0.72, 0.28, 0.24))
			draw_rect(Rect2(sx - 2.0, 37.0, 4.0, 6.0), Color("#ff9d2e"))
			draw_rect(Rect2(sx - 1.0, 38.0, 2.0, 3.0), Color("#fff6b8"))

		# ── East divider stone wall with open arched doorway (y=175..285) ──
		# North wall pillar (y=20..175)
		draw_rect(Rect2(488.0, 20.0, 16.0, 155.0), Color("#593e38"))
		draw_rect(Rect2(490.0, 20.0, 4.0, 155.0), Color("#7d5b4d"))
		draw_rect(Rect2(500.0, 20.0, 4.0, 155.0), Color("#8ea4c6"))  # frosted outer edge
		# South wall pillar (y=285..406)
		draw_rect(Rect2(488.0, 285.0, 16.0, 121.0), Color("#593e38"))
		draw_rect(Rect2(490.0, 285.0, 4.0, 121.0), Color("#7d5b4d"))
		draw_rect(Rect2(500.0, 285.0, 4.0, 121.0), Color("#8ea4c6"))
		# Arched stone doorway trim & threshold step
		draw_rect(Rect2(486.0, 171.0, 20.0, 8.0), Color("#9d7b66"))
		draw_rect(Rect2(486.0, 281.0, 20.0, 8.0), Color("#9d7b66"))
		draw_rect(Rect2(488.0, 177.0, 16.0, 106.0), Color("#8f9cb5"))
		draw_rect(Rect2(490.0, 179.0, 12.0, 102.0), Color("#b9cbe6"))
		draw_rect(Rect2(494.0, 179.0, 4.0, 102.0), Color("#dbeaff"))
		# Carved gold arch keystone accents
		draw_rect(Rect2(488.0, 172.0, 16.0, 3.0), Color("#d4a44e"))
		draw_rect(Rect2(488.0, 285.0, 16.0, 3.0), Color("#d4a44e"))

		# ── Frosted stone balustrade around the east balcony terrace ──
		# North balustrade (x=496..616, y=22..34)
		draw_rect(Rect2(496.0, 22.0, 122.0, 10.0), Color("#7f96b8"))
		draw_rect(Rect2(496.0, 20.0, 122.0, 4.0), Color("#ebf4ff"))
		# South balustrade (x=496..616, y=406..418)
		draw_rect(Rect2(496.0, 406.0, 122.0, 12.0), Color("#7088ab"))
		draw_rect(Rect2(496.0, 404.0, 122.0, 4.0), Color("#e6f1ff"))
		# East balustrade rail with carved balusters (x=610..622, y=22..418)
		draw_rect(Rect2(610.0, 22.0, 12.0, 396.0), Color("#6d84a8"))
		draw_rect(Rect2(610.0, 22.0, 4.0, 396.0), Color("#b6ccf0"))
		draw_rect(Rect2(608.0, 20.0, 16.0, 6.0), Color("#f0f7ff"))
		draw_rect(Rect2(608.0, 412.0, 16.0, 8.0), Color("#dcebff"))
		for by in range(40, 404, 24):
			draw_rect(Rect2(612.0, float(by), 8.0, 12.0), Color("#465878"))
			draw_rect(Rect2(610.0, float(by + 12), 12.0, 4.0), Color("#d7e8ff"))

		# ── West stone wall (x=8..28, y=16..424) ──
		draw_rect(Rect2(8.0, 16.0, 18.0, 408.0), Color("#4c332d"))
		draw_rect(Rect2(22.0, 16.0, 4.0, 408.0), Color("#7a584a"))

		# ── South stone parapet wall (y=404..424) ──
		draw_rect(Rect2(8.0, 404.0, 496.0, 20.0), Color("#4e342f"))
		draw_rect(Rect2(24.0, 404.0, 472.0, 4.0), Color("#8c6858"))
		draw_rect(Rect2(24.0, 402.0, 472.0, 2.0), Color("#c99748"))
		for px in range(44, 488, 64):
			draw_rect(Rect2(float(px), 406.0, 14.0, 16.0), Color("#6a4a40"))
			draw_rect(Rect2(float(px - 2), 404.0, 18.0, 3.0), Color("#b08644"))


class StarTwinkleLayer extends Node2D:
	var clock: float = 0.0

	func _draw() -> void:
		var spots := [
			Vector2(520, 10), Vector2(562, 12), Vector2(628, 36), Vector2(632, 96),
			Vector2(628, 162), Vector2(634, 214), Vector2(628, 286), Vector2(632, 348),
			Vector2(626, 402), Vector2(552, 428), Vector2(598, 430),
		]
		for i in range(spots.size()):
			var a := 0.35 + 0.65 * (0.5 + 0.5 * sin(clock * (1.8 + float(i % 4) * 0.6) + float(i) * 1.9))
			var col := Color(0.90, 0.96, 1.0, a)
			draw_rect(Rect2(spots[i] - Vector2(1, 0), Vector2(3, 1)), col)
			draw_rect(Rect2(spots[i] - Vector2(0, 1), Vector2(1, 3)), col)


class CastleShadowLayer extends Node2D:
	var entries: Array[Vector3] = []

	func _draw() -> void:
		var col := Color(0.16, 0.08, 0.04, 0.30)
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
		var spr := Sprite2D.new()
		spr.texture = load(ARCH_TEX)
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -34.0)
		add_child(spr)

		var glints := CPUParticles2D.new()
		glints.position = Vector2(0.0, -32.0)
		glints.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		glints.emission_sphere_radius = 22.0
		glints.amount = 10
		glints.lifetime = 2.0
		glints.gravity = Vector2(0.0, -5.0)
		glints.scale_amount_min = 1.0
		glints.scale_amount_max = 1.8
		glints.color = Color(1.0, 0.86, 0.48, 0.90)
		glints.emitting = true
		add_child(glints)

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


class CastleHearth extends StaticBody2D:
	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(68.0, 22.0)
		col.shape = sh
		col.position = Vector2(0.0, -8.0)
		add_child(col)

		var spr := Sprite2D.new()
		spr.texture = load(INTERIOR_DIR + "prop_castle_hearth.png")
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -28.0)
		add_child(spr)

		var embers := CPUParticles2D.new()
		embers.position = Vector2(0.0, -18.0)
		embers.amount = 16
		embers.lifetime = 1.8
		embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		embers.emission_rect_extents = Vector2(16.0, 4.0)
		embers.gravity = Vector2(0.0, -16.0)
		embers.initial_velocity_min = 4.0
		embers.initial_velocity_max = 12.0
		embers.spread = 45.0
		embers.scale_amount_min = 1.2
		embers.scale_amount_max = 2.2
		var grad := Gradient.new()
		grad.set_color(0, Color(1.0, 0.90, 0.40, 0.95))
		grad.add_point(0.55, Color(1.0, 0.46, 0.16, 0.85))
		grad.set_color(grad.get_point_count() - 1, Color(0.75, 0.18, 0.12, 0.0))
		embers.color_ramp = grad
		embers.emitting = true
		add_child(embers)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 34.0
		acol.shape = ashape
		acol.position = Vector2(0.0, 6.0)
		area.add_child(acol)
		add_child(area)

	func get_prompt() -> String:
		return DataRegistry.loc("PROMPT_CASTLE_HEARTH")

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.7, global_position)
		FluffSystem.change_fluffiness(10)
		AudioSystem.play_celebrate_chord()
		EventBus.toast_message.emit("У драконьего очага тепло и уютно! (+10% Пушёность)")


class LarnLibraryShelf extends StaticBody2D:
	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(48.0, 18.0)
		col.shape = sh
		col.position = Vector2(0.0, -6.0)
		add_child(col)

		var spr := Sprite2D.new()
		spr.texture = load(INTERIOR_DIR + "prop_castle_bookshelf.png")
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -24.0)
		add_child(spr)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 28.0
		acol.shape = ashape
		acol.position = Vector2(0.0, 4.0)
		area.add_child(acol)
		add_child(area)

	func get_prompt() -> String:
		return DataRegistry.loc("PROMPT_CASTLE_LIBRARY")

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.55, global_position)
		EventBus.dragon_castle_requested.emit(3)


class TrepuhokosTable extends StaticBody2D:
	var _beacon: QuestBeacon

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(60.0, 22.0)
		col.shape = sh
		col.position = Vector2(0.0, -8.0)
		add_child(col)

		var spr := Sprite2D.new()
		spr.texture = load(INTERIOR_DIR + "prop_trepuhokos_table.png")
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -18.0)
		add_child(spr)

		_beacon = QuestBeacon.new()
		_beacon.label_text = "Трепухокос [E]"
		_beacon.hide_when_flag = "arc6_trepuhokos_done"
		_beacon.base_y = -52.0
		_beacon.fill_color = Color(1.0, 0.84, 0.42, 0.96)
		_beacon.glow_color = Color(1.0, 0.68, 0.28, 0.42)
		_beacon.label_color = Color(1.0, 0.94, 0.72)
		add_child(_beacon)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 34.0
		acol.shape = ashape
		acol.position = Vector2(0.0, -2.0)
		area.add_child(acol)
		add_child(area)

	func get_prompt() -> String:
		return DataRegistry.loc("PROMPT_CASTLE_VANITY")

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.55, global_position)
		EventBus.dragon_castle_requested.emit(1)


class OtsiMirrorStand extends StaticBody2D:
	var _beacon: QuestBeacon

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(28.0, 14.0)
		col.shape = sh
		col.position = Vector2(0.0, -5.0)
		add_child(col)

		var spr := Sprite2D.new()
		spr.texture = load(INTERIOR_DIR + "prop_otsi_mirror.png")
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -24.0)
		add_child(spr)

		var glint := CPUParticles2D.new()
		glint.position = Vector2(0.0, -32.0)
		glint.amount = 6
		glint.lifetime = 2.0
		glint.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		glint.emission_sphere_radius = 12.0
		glint.gravity = Vector2(0.0, -4.0)
		glint.scale_amount_min = 1.0
		glint.scale_amount_max = 1.7
		glint.color = Color(1.0, 0.88, 0.68, 0.90)
		glint.emitting = true
		add_child(glint)

		_beacon = QuestBeacon.new()
		_beacon.label_text = "Зеркальце Оци [E]"
		_beacon.hide_when_flag = "arc6_mirror_called"
		_beacon.base_y = -62.0
		_beacon.fill_color = Color(1.0, 0.72, 0.84, 0.96)
		_beacon.glow_color = Color(1.0, 0.86, 0.56, 0.42)
		_beacon.label_color = Color(1.0, 0.92, 0.95)
		add_child(_beacon)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 28.0
		acol.shape = ashape
		acol.position = Vector2(0.0, -4.0)
		area.add_child(acol)
		add_child(area)

	func get_prompt() -> String:
		return DataRegistry.loc("PROMPT_CASTLE_MIRROR")

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.55, global_position)
		EventBus.dragon_castle_requested.emit(1)


class VanityPuffTable extends StaticBody2D:
	var _burst: CPUParticles2D

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = 14.0
		col.shape = sh
		col.position = Vector2(0.0, -4.0)
		add_child(col)

		var spr := Sprite2D.new()
		spr.texture = load(INTERIOR_DIR + "prop_vanity_puff.png")
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -16.0)
		add_child(spr)

		_burst = CPUParticles2D.new()
		_burst.position = Vector2(0.0, -20.0)
		_burst.one_shot = true
		_burst.emitting = false
		_burst.explosiveness = 0.85
		_burst.amount = 18
		_burst.lifetime = 1.15
		_burst.gravity = Vector2(0.0, -12.0)
		_burst.initial_velocity_min = 14.0
		_burst.initial_velocity_max = 32.0
		_burst.spread = 180.0
		_burst.scale_amount_min = 1.5
		_burst.scale_amount_max = 2.6
		_burst.color = Color(1.0, 0.82, 0.90, 0.95)
		add_child(_burst)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 28.0
		acol.shape = ashape
		acol.position = Vector2(0.0, -4.0)
		area.add_child(acol)
		add_child(area)

	func get_prompt() -> String:
		return "[E] Потрогать пуховку Оци и варенье"

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.7, global_position)
		if _burst != null:
			_burst.restart()
		FluffSystem.change_fluffiness(10)
		AudioSystem.play_celebrate_chord()
		EventBus.toast_message.emit("Пуховка Оци и банка варенья! Пух-пух! (+10% Пушёность)")


class ChandelierCoffeeSpot extends Node2D:
	var _pulse: float = 0.0

	func _ready() -> void:
		z_index = -14
		var sparkles := CPUParticles2D.new()
		sparkles.amount = 10
		sparkles.lifetime = 1.8
		sparkles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		sparkles.emission_sphere_radius = 22.0
		sparkles.gravity = Vector2(0.0, -7.0)
		sparkles.scale_amount_min = 1.0
		sparkles.scale_amount_max = 1.8
		sparkles.color = Color(1.0, 0.88, 0.44, 0.86)
		sparkles.emitting = true
		add_child(sparkles)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 26.0
		col.shape = shape
		area.add_child(col)
		add_child(area)

	func _process(delta: float) -> void:
		_pulse += delta
		queue_redraw()

	func _draw() -> void:
		var pulse_r := 22.0 + sin(_pulse * 3.0) * 2.2
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.56))
		draw_circle(Vector2.ZERO, pulse_r + 5.0, Color(1.0, 0.86, 0.42, 0.14))
		draw_circle(Vector2.ZERO, pulse_r, Color(1.0, 0.88, 0.48, 0.22))
		draw_arc(Vector2.ZERO, pulse_r, 0.0, TAU, 28, Color(1.0, 0.90, 0.52, 0.72), 1.8)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func get_prompt() -> String:
		return "[E] Гонки под люстрой"

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.55, global_position)
		EventBus.dragon_castle_requested.emit(2)


class FrostArtifactPedestal extends StaticBody2D:
	var _burst: CPUParticles2D

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = 13.0
		col.shape = sh
		col.position = Vector2(0.0, -4.0)
		add_child(col)

		var spr := Sprite2D.new()
		spr.texture = load(INTERIOR_DIR + "prop_frost_artifact.png")
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -24.0)
		add_child(spr)

		var aura := CPUParticles2D.new()
		aura.position = Vector2(0.0, -28.0)
		aura.amount = 10
		aura.lifetime = 2.2
		aura.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		aura.emission_sphere_radius = 18.0
		aura.gravity = Vector2(0.0, -5.0)
		aura.scale_amount_min = 1.0
		aura.scale_amount_max = 1.9
		aura.color = Color(0.68, 0.92, 1.0, 0.90)
		aura.emitting = true
		add_child(aura)

		_burst = CPUParticles2D.new()
		_burst.position = Vector2(0.0, -28.0)
		_burst.one_shot = true
		_burst.emitting = false
		_burst.explosiveness = 0.88
		_burst.amount = 24
		_burst.lifetime = 1.3
		_burst.gravity = Vector2(0.0, -10.0)
		_burst.initial_velocity_min = 16.0
		_burst.initial_velocity_max = 42.0
		_burst.spread = 180.0
		_burst.scale_amount_min = 1.5
		_burst.scale_amount_max = 2.8
		_burst.color = Color(0.76, 0.96, 1.0, 0.96)
		add_child(_burst)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 30.0
		acol.shape = ashape
		acol.position = Vector2(0.0, -4.0)
		area.add_child(acol)
		add_child(area)

	func get_prompt() -> String:
		return DataRegistry.loc("PROMPT_CASTLE_FROST")

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("sing", 0.9, global_position)
		if _burst != null:
			_burst.restart()
		FluffSystem.perform_frost_recharge()
		AudioSystem.play_celebrate_chord()


func _ready() -> void:
	_build_architecture()
	_build_bounds()

	_ysort = Node2D.new()
	_ysort.y_sort_enabled = true
	add_child(_ysort)

	_spawn_castle_entities()
	_spawn_chandelier()
	_finalize_shadows()
	_spawn_player()
	_build_particles()
	_build_edge_hint_hud()

	var overlay := get_tree().root.get_node_or_null("Main/LightingLayer/LightingOverlay") as ColorRect
	if overlay != null:
		_light_mat = overlay.material as ShaderMaterial

	EventBus.ui_modal_changed.connect(func(b: bool) -> void: _ui_locked = b)
	EventBus.zoom_delta_requested.connect(func(d: float) -> void: _apply_zoom(_zoom_level + d))
	EventBus.time_updated.connect(_on_time_updated)

	_on_time_updated(TimeSystem.hour_48, TimeSystem.get_phase(), TimeSystem.is_night())
	_update_lighting_shader()
	FluffSystem.mark_arc_flag("arc6_visited")
	EventBus.toast_message.emit(DataRegistry.loc("ZONE_DRAGON_CASTLE"))


func _exit_tree() -> void:
	EventBus.interact_prompt_changed.emit("")


func _build_architecture() -> void:
	var arch_layer := CastleArchitectureLayer.new()
	arch_layer.name = "CastleArchitectureLayer"
	arch_layer.z_index = -25
	add_child(arch_layer)

	_twinkle_layer = StarTwinkleLayer.new()
	_twinkle_layer.name = "StarTwinkleLayer"
	_twinkle_layer.z_index = -24
	add_child(_twinkle_layer)

	var rug := Sprite2D.new()
	rug.name = "CastleRug"
	rug.texture = load(INTERIOR_DIR + "prop_castle_rug.png")
	rug.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rug.position = Vector2(304.0, 232.0)
	rug.z_index = -18
	add_child(rug)


func _build_bounds() -> void:
	# OuterWorldBounds keeping player inside x in [32, 608], y in [88, 398]
	var outer := StaticBody2D.new()
	outer.name = "OuterWorldBounds"
	outer.collision_layer = 9
	outer.collision_mask = 0
	var outer_rects := [
		Rect2(-20.0, -20.0, MAP_W + 40.0, 108.0),      # north wall -> y >= 88
		Rect2(-20.0, 398.0, MAP_W + 40.0, 62.0),       # south wall -> y <= 398
		Rect2(-20.0, 0.0, 52.0, MAP_H),                # west wall -> x >= 32
		Rect2(608.0, -20.0, 52.0, MAP_H + 40.0),       # east balustrade -> x <= 608
	]
	for r: Rect2 in outer_rects:
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = r.size
		col.shape = sh
		col.position = r.position + r.size * 0.5
		outer.add_child(col)
	add_child(outer)

	# East divider stone wall leaving open arched doorway y in [175, 285]
	var east_wall := StaticBody2D.new()
	east_wall.name = "EastDividerWalls"
	east_wall.collision_layer = 1
	east_wall.collision_mask = 0
	for r: Rect2 in [
		Rect2(488.0, 20.0, 16.0, 155.0),
		Rect2(488.0, 285.0, 16.0, 121.0),
	]:
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = r.size
		col.shape = sh
		col.position = r.position + r.size * 0.5
		east_wall.add_child(col)
	add_child(east_wall)


func _spawn_castle_entities() -> void:
	# West Travel Back Arch
	var arch := TravelBackArch.new()
	arch.name = "TravelBackArch"
	arch.position = Vector2(86.0, 232.0)
	_ysort.add_child(arch)
	_shadow_entries.append(Vector3(arch.position.x, arch.position.y + 1.0, 30.0))
	_add_static_light(arch.position + Vector2(0.0, -26.0), 112.0, 1.0, Vector4(1.0, 0.86, 0.50, 1.0), true)

	# North Dragon Hearth
	var hearth := CastleHearth.new()
	hearth.name = "CastleHearth"
	hearth.position = Vector2(258.0, 98.0)
	_ysort.add_child(hearth)
	_shadow_entries.append(Vector3(hearth.position.x, hearth.position.y + 2.0, 32.0))
	_add_static_light(hearth.position + Vector2(0.0, -18.0), 148.0, 1.15, Vector4(1.0, 0.68, 0.30, 1.0), true)

	# Flanking Bookshelves
	for spec in [
		["LarnLibraryShelf_West", Vector2(176.0, 98.0)],
		["LarnLibraryShelf_East", Vector2(340.0, 98.0)],
	]:
		var shelf := LarnLibraryShelf.new()
		shelf.name = str(spec[0])
		shelf.position = spec[1]
		_ysort.add_child(shelf)
		_shadow_entries.append(Vector3(shelf.position.x, shelf.position.y + 2.0, 22.0))
		_add_static_light(shelf.position + Vector2(0.0, -18.0), 74.0, 0.72, Vector4(1.0, 0.82, 0.48, 1.0), false)

	# Wall sconce lights
	for sx: float in [48.0, 124.0, 304.0, 468.0]:
		_add_static_light(Vector2(sx, 40.0), 84.0, 0.82, Vector4(1.0, 0.78, 0.38, 1.0), true)

	# Chandelier Coffee Race floor spot
	var coffee_spot := ChandelierCoffeeSpot.new()
	coffee_spot.name = "ChandelierCoffeeSpot"
	coffee_spot.position = Vector2(312.0, 224.0)
	add_child(coffee_spot)
	_add_static_light(coffee_spot.position, 134.0, 0.96, Vector4(1.0, 0.86, 0.52, 1.0), true)

	# Larn & Otsi
	var larn := LarnNpc.new()
	larn.name = "LarnNpc"
	larn.position = Vector2(224.0, 146.0)
	_ysort.add_child(larn)
	_add_static_light(larn.position + Vector2(0.0, -28.0), 76.0, 0.76, Vector4(1.0, 0.68, 0.38, 1.0), true)

	var otsi := OtsiNpc.new()
	otsi.name = "OtsiNpc"
	otsi.position = Vector2(320.0, 290.0)
	_ysort.add_child(otsi)
	_add_static_light(otsi.position + Vector2(0.0, -28.0), 76.0, 0.78, Vector4(1.0, 0.84, 0.58, 1.0), true)

	# Trepuhokos Table
	_trepuhokos_table = TrepuhokosTable.new()
	_trepuhokos_table.name = "TrepuhokosTable"
	_trepuhokos_table.position = Vector2(378.0, 316.0)
	_ysort.add_child(_trepuhokos_table)
	_shadow_entries.append(Vector3(_trepuhokos_table.position.x, _trepuhokos_table.position.y + 2.0, 28.0))
	_add_static_light(_trepuhokos_table.position + Vector2(0.0, -18.0), 78.0, 0.75, Vector4(1.0, 0.84, 0.54, 1.0), false)

	# Otsi Magic Mirror Stand
	_mirror_stand = OtsiMirrorStand.new()
	_mirror_stand.name = "OtsiMirrorStand"
	_mirror_stand.position = Vector2(446.0, 178.0)
	_ysort.add_child(_mirror_stand)
	_shadow_entries.append(Vector3(_mirror_stand.position.x, _mirror_stand.position.y + 2.0, 16.0))
	_add_static_light(_mirror_stand.position + Vector2(0.0, -28.0), 84.0, 0.88, Vector4(1.0, 0.80, 0.86, 1.0), true)

	# Vanity Puff & Jam Jar easter egg
	var vanity := VanityPuffTable.new()
	vanity.name = "VanityPuffTable"
	vanity.position = Vector2(206.0, 336.0)
	_ysort.add_child(vanity)
	_shadow_entries.append(Vector3(vanity.position.x, vanity.position.y + 2.0, 18.0))
	_add_static_light(vanity.position + Vector2(0.0, -14.0), 66.0, 0.70, Vector4(1.0, 0.82, 0.76, 1.0), false)

	# Frost Artifact Pedestal on the snowy moonlit east balcony
	_frost_pedestal = FrostArtifactPedestal.new()
	_frost_pedestal.name = "FrostArtifactPedestal"
	_frost_pedestal.position = Vector2(558.0, 228.0)
	_ysort.add_child(_frost_pedestal)
	_shadow_entries.append(Vector3(_frost_pedestal.position.x, _frost_pedestal.position.y + 2.0, 18.0))
	_add_static_light(_frost_pedestal.position + Vector2(0.0, -24.0), 132.0, 1.08, Vector4(0.68, 0.90, 1.0, 1.0), true)
	# Soft cool moonlight fill across the snowy east balcony
	_add_static_light(Vector2(576.0, 118.0), 140.0, 0.80, Vector4(0.72, 0.86, 1.0, 1.0), false)
	_add_static_light(Vector2(572.0, 344.0), 124.0, 0.72, Vector4(0.66, 0.82, 1.0, 1.0), false)


func _spawn_chandelier() -> void:
	_chandelier_pivot = Node2D.new()
	_chandelier_pivot.name = "CastleChandelier"
	_chandelier_pivot.position = Vector2(312.0, 108.0)
	_chandelier_pivot.z_index = 14

	var chain := Polygon2D.new()
	chain.color = Color("#b58a3e")
	chain.polygon = PackedVector2Array([
		Vector2(-1.5, -92.0), Vector2(1.5, -92.0),
		Vector2(1.5, 42.0), Vector2(-1.5, 42.0),
	])
	_chandelier_pivot.add_child(chain)

	var spr := Sprite2D.new()
	spr.texture = load(INTERIOR_DIR + "prop_castle_chandelier.png")
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.position = Vector2(0.0, 44.0)
	_chandelier_pivot.add_child(spr)

	var glow := CPUParticles2D.new()
	glow.position = Vector2(0.0, 46.0)
	glow.amount = 8
	glow.lifetime = 1.9
	glow.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	glow.emission_rect_extents = Vector2(26.0, 6.0)
	glow.gravity = Vector2(0.0, -6.0)
	glow.scale_amount_min = 1.0
	glow.scale_amount_max = 1.8
	glow.color = Color(1.0, 0.92, 0.56, 0.88)
	glow.emitting = true
	_chandelier_pivot.add_child(glow)

	add_child(_chandelier_pivot)


func _finalize_shadows() -> void:
	var sh := CastleShadowLayer.new()
	sh.name = "CastleShadowLayer"
	sh.z_index = -17
	sh.entries = _shadow_entries
	add_child(sh)


func _spawn_player() -> void:
	player = PlayerPopushok.new()
	player.name = "PlayerPopushok"
	player.indoor_mode = true
	player.position = Vector2(132.0, 232.0)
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


func _build_particles() -> void:
	# Warm floating candle dust motes in the grand hall
	var motes := CPUParticles2D.new()
	motes.name = "CastleDustMotes"
	motes.z_index = 12
	motes.position = Vector2(260.0, 240.0)
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = Vector2(220.0, 150.0)
	motes.amount = 24
	motes.lifetime = 4.6
	motes.gravity = Vector2(1.5, -2.5)
	motes.initial_velocity_min = 1.5
	motes.initial_velocity_max = 4.5
	motes.spread = 180.0
	motes.scale_amount_min = 1.0
	motes.scale_amount_max = 1.8
	motes.color = Color(1.0, 0.88, 0.56, 0.52)
	motes.emitting = true
	add_child(motes)

	# Gentle falling snow over the moonlit east balcony
	var snow := CPUParticles2D.new()
	snow.name = "BalconySnow"
	snow.z_index = 15
	snow.position = Vector2(560.0, 20.0)
	snow.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	snow.emission_rect_extents = Vector2(60.0, 16.0)
	snow.amount = 28
	snow.lifetime = 4.4
	snow.gravity = Vector2(-6.0, 26.0)
	snow.initial_velocity_min = 8.0
	snow.initial_velocity_max = 18.0
	snow.spread = 20.0
	snow.scale_amount_min = 1.2
	snow.scale_amount_max = 2.2
	snow.color = Color(0.92, 0.96, 1.0, 0.86)
	snow.emitting = true
	add_child(snow)


func _build_edge_hint_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "CastleObjectiveHintLayer"
	layer.layer = 6
	add_child(layer)

	_edge_hint_panel = PanelContainer.new()
	_edge_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_edge_hint_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.24, 0.11, 0.10, 0.90)
	sb.border_color = Color(0.96, 0.78, 0.42, 0.94)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	_edge_hint_panel.add_theme_stylebox_override("panel", sb)
	_edge_hint_panel.visible = false
	layer.add_child(_edge_hint_panel)

	_edge_hint_label = PopuhovoTheme.make_label("Ларн, Оци и Трепухокос в зале →", 13, Color(1.0, 0.93, 0.74), HORIZONTAL_ALIGNMENT_RIGHT, true)
	_edge_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_edge_hint_panel.add_child(_edge_hint_label)


func _update_edge_hint() -> void:
	if _edge_hint_panel == null or _cam == null:
		return
	var dialogue_busy := player != null and player.dialogue_open
	if _ui_locked or dialogue_busy or FluffSystem.has_arc_flag("arc6_trial_done"):
		_edge_hint_panel.visible = false
		return
	var target: Node2D = _mirror_stand
	var hint_text := "Зеркальце Оци и балкон →"
	if not FluffSystem.has_arc_flag("arc6_trepuhokos_done") and _trepuhokos_table != null:
		target = _trepuhokos_table
		hint_text = "Трепухокос и Оци →"
	elif FluffSystem.has_arc_flag("arc6_mirror_called") and _frost_pedestal != null:
		target = _frost_pedestal
		hint_text = "Морозный кристалл на балконе →"
	if target == null:
		_edge_hint_panel.visible = false
		return

	var vp_size := get_viewport_rect().size
	var cam_center := _cam.get_screen_center_position()
	var screen_x := (target.global_position.x - cam_center.x) * _zoom_level + vp_size.x * 0.5
	if screen_x <= vp_size.x - 36.0:
		_edge_hint_panel.visible = false
		return
	if _edge_hint_label != null:
		_edge_hint_label.text = hint_text
	_edge_hint_panel.reset_size()
	var pw := _edge_hint_panel.size.x
	var ph := _edge_hint_panel.size.y
	var bob_x := sin(_clock * 3.2) * 3.5
	_edge_hint_panel.position = Vector2(vp_size.x - pw - 14.0 + bob_x, vp_size.y * 0.5 - ph * 0.5)
	_edge_hint_panel.visible = true


func _apply_zoom(z: float) -> void:
	var vp := get_viewport_rect().size
	var min_z := 1.8
	if vp.x > 0.0 and vp.y > 0.0:
		min_z = maxf(min_z, maxf(vp.x / MAP_W, vp.y / MAP_H))
	_zoom_level = clampf(z, min_z, 3.6)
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
	if _chandelier_pivot != null:
		_chandelier_pivot.rotation = sin(_clock * 0.95) * 0.032
		_chandelier_pivot.position.x = 312.0 + sin(_clock * 0.95) * 1.4
	if _twinkle_layer != null:
		_twinkle_layer.clock = _clock
		_twinkle_layer.queue_redraw()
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
	var night_mix := 0.70 if TimeSystem.is_night() else (0.58 if (phase == "evening" or phase == "morning") else 0.42)
	var dusk_mix := 0.44 if TimeSystem.is_night() else (0.78 if (phase == "evening" or phase == "morning") else 0.56)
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
			var flicker := 0.92 + 0.08 * sin(_clock * 4.2 + float(i) * 1.6)
			var inten := pr.w * (flicker if _static_lights_flicker[i] else 1.0)
			pos_rad.append(Vector4(vpos.x, vpos.y, pr.z, inten))
			cols.append(_static_lights_col[i])
		elif i == stat_count and player != null and is_instance_valid(player):
			var p_vpos := (player.global_position - cam_center) + virtual_res * 0.5
			pos_rad.append(Vector4(p_vpos.x, p_vpos.y - 4.0, 64.0, 0.68))
			cols.append(Vector4(1.0, 0.90, 0.72, 1.0))
		else:
			pos_rad.append(Vector4.ZERO)
			cols.append(Vector4.ZERO)
	var active_count := stat_count + (1 if (player != null and is_instance_valid(player)) else 0)
	_light_mat.set_shader_parameter("u_light_count", active_count)
	_light_mat.set_shader_parameter("u_light_pos_rad", pos_rad)
	_light_mat.set_shader_parameter("u_light_col", cols)
