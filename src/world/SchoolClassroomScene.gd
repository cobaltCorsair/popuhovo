class_name SchoolClassroomScene
extends Node2D

## Walkable 16-bit organic oval hollowed-oak Popushkola Classroom ("Школа попушков · Класс")
## built around bespoke hand-pixelled oval cutaway art (540x312, matching NestInteriorScene),
## curved oak rafters, sunlit arched windows with animated sunbeams & dust motes,
## ivy-crowned Chalkboard with 6 dynamic comic-reminder sketches, curved amphitheater of all
## 6 canonical teachers with genuine 16-bit interior station props, mossy root pupil desks
## with plush cushions, cozy tea hearth & honor easel, and protruding arched south doorway.

const ROOM_W: float = 540.0
const ROOM_H: float = 312.0
const ROOM_CENTER: Vector2 = Vector2(270.0, 166.0)
const FLOOR_RX: float = 206.0
const FLOOR_RY: float = 79.0
const MAX_LIGHTS: int = 32

const TEX_ROOM_BG: Texture2D = preload("res://assets/original/interior/school_classroom_bg.png")
const PATH_SCHOOL_ARCH_FG: String = "res://assets/original/interior/school_arch_overlay.png"
const TEX_PUHTESTAT: Texture2D = preload("res://assets/original/icons/icon_puhtestat.png")
const PATH_SCHOOL_BERET: String = "res://assets/original/icons/icon_school_beret.png"

# Genuine hand-pixelled 16-bit interior props (zero boxy draw_rect furniture!)
const TEX_RUG_CENTER: Texture2D = preload("res://assets/original/interior/rug_greenhouse_botanical.png")
const TEX_PROP_DESK: Texture2D = preload("res://assets/original/interior/prop_burrow_root_study.png")
const TEX_PROP_CUSHION: Texture2D = preload("res://assets/original/interior/furn_cat_cushion.png")
const TEX_PROP_KETTLE: Texture2D = preload("res://assets/original/interior/prop_hearth_kettle.png")
const TEX_PROP_CHALK_EASEL: Texture2D = preload("res://assets/original/interior/prop_school_chalkboard.png")
const TEX_PROP_BOOKSHELF: Texture2D = preload("res://assets/original/interior/prop_bookshelf_diary.png")
const TEX_PROP_FERN: Texture2D = preload("res://assets/original/interior/furn_potted_fern.png")
const TEX_PROP_LAVENDER: Texture2D = preload("res://assets/original/interior/prop_lavender_pots.png")
const TEX_PROP_GLOW_LAMP: Texture2D = preload("res://assets/original/interior/prop_glow_stone_lamp.png")
const TEX_PROP_GROOM_BASKET: Texture2D = preload("res://assets/original/interior/prop_wicker_groom_basket.png")
const TEX_PROP_HERB_TABLE: Texture2D = preload("res://assets/original/interior/prop_herbalist_alchemy.png")
const TEX_PROP_BERRY_TABLE: Texture2D = preload("res://assets/original/interior/prop_berry_table.png")
const TEX_PROP_MUSIC_BOX: Texture2D = preload("res://assets/original/interior/furn_music_box.png")
const TEX_PROP_CRADLE_NEST: Texture2D = preload("res://assets/original/interior/prop_nursery_cradle_nest.png")
const TEX_PROP_DOUGH_TABLE: Texture2D = preload("res://assets/original/interior/prop_bakery_dough_table.png")

const CHALKBOARD_RECT: Rect2 = Rect2(206.0, 35.0, 128.0, 40.0)
const EXIT_DOOR_RECT: Rect2 = Rect2(238.0, 240.0, 64.0, 62.0)
const PLAYER_SPAWN_POS: Vector2 = Vector2(270.0, 214.0)

# Graceful curved amphitheater semicircle inside the oval floor (zero HUD overlap at 1280x720!)
const TEACHER_LAYOUT: Array[Dictionary] = [
	{
		"id": "nest_teacher",
		"pos": Vector2(180.0, 126.0),
		"prop_pos": Vector2(138.0, 118.0),
		"prop_kind": "moss_nest",
		"fallback_species": "gnezdyuh",
		"facing": 1.0,
		"phase": 4.9,
	},
	{
		"id": "strict_white_teacher",
		"pos": Vector2(360.0, 126.0),
		"prop_pos": Vector2(402.0, 118.0),
		"prop_kind": "dough_bowl",
		"fallback_species": "snezhik",
		"facing": -1.0,
		"phase": 5.8,
	},
	{
		"id": "travnichok",
		"pos": Vector2(126.0, 166.0),
		"prop_pos": Vector2(86.0, 162.0),
		"prop_kind": "grass_terrarium",
		"fallback_species": "marsh_popuh",
		"facing": 1.0,
		"phase": 1.4,
	},
	{
		"id": "veterok",
		"pos": Vector2(414.0, 166.0),
		"prop_pos": Vector2(454.0, 162.0),
		"prop_kind": "wind_chime",
		"fallback_species": "blueberry_popuh",
		"facing": -1.0,
		"phase": 3.7,
	},
	{
		"id": "chistyushok",
		"pos": Vector2(162.0, 212.0),
		"prop_pos": Vector2(118.0, 206.0),
		"prop_kind": "towel_table",
		"fallback_species": "mint_popuh",
		"facing": 1.0,
		"phase": 0.2,
	},
	{
		"id": "pirozhochek",
		"pos": Vector2(378.0, 212.0),
		"prop_pos": Vector2(422.0, 206.0),
		"prop_kind": "pie_basket",
		"fallback_species": "solar_popuh",
		"facing": -1.0,
		"phase": 2.5,
	},
]

const DESK_POSITIONS: Array[Vector2] = [
	Vector2(228.0, 166.0),
	Vector2(312.0, 166.0),
]

var return_pos: Vector2 = Vector2(940.0, 520.0)
var player: PlayerPopushok
var _ysort: Node2D
var _cam: Camera2D
var _zoom_level: float = 2.38
var _light_mat: ShaderMaterial
var _clock: float = 0.0
var _ui_locked: bool = false
var _exiting: bool = false

var _chalk_overlay: ChalkboardSketchesLayer
var _atmosphere_layer: ClassroomAtmosphereLayer
var _chalkboard_node: ChalkboardInteractable
var _exit_door_node: ClassroomExitInteractable
var _banner_stamp_lbl: Label
var _honor_beret_spr: Sprite2D
var _teacher_nodes: Dictionary = {}  # teacher_id -> ClassroomTeacherNpc
var _dough_prop: TeacherStationProp


static func load_texture_safe(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if ResourceLoader.exists(path):
		var loaded: Resource = load(path)
		if loaded is Texture2D:
			return loaded as Texture2D
	var abs_path: String = ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_path):
		var img := Image.new()
		if img.load(abs_path) == OK:
			return ImageTexture.create_from_image(img)
	return null


func _load_tex(path: String) -> Texture2D:
	return load_texture_safe(path)


class PropShadowOval extends Node2D:
	var rx: float = 16.0
	var ry: float = 5.5
	var alpha: float = 0.24

	func _draw() -> void:
		var col := Color(0.16, 0.08, 0.03, alpha)
		var iry: int = int(ceilf(ry))
		for dy in range(-iry, iry + 1):
			var hw: float = floorf(rx * sqrt(maxf(0.0, 1.0 - pow(float(dy) / maxf(1.0, ry), 2.0))))
			if hw >= 1.0:
				draw_rect(Rect2(-hw, float(dy), hw * 2.0, 1.0), col)


class ChalkboardSketchesLayer extends Node2D:
	## Draws 6 tiny dynamic chalk comic-reminder icons (and gold checkmarks when stamped!)
	## directly on the dark-green slate surface of the ivy-framed wall chalkboard,
	## plus starry twilight tint over the two arched windows when night falls.
	var clock: float = 0.0
	var stamped_ids: Dictionary = {}

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), floorf(w), floorf(h)), col)

	func _draw() -> void:
		# Subtle twilight window overlay during nighttime
		if TimeSystem.is_night():
			for wx: float in [155.0, 385.0]:
				draw_circle(Vector2(wx, 62.0), 17.0, Color(0.10, 0.16, 0.36, 0.44))
				_px(wx - 17.0, 62.0, 34.0, 18.0, Color(0.10, 0.16, 0.36, 0.44))
				# Twinkling stars visible through arched window panes
				var tw: float = 0.55 + 0.45 * sin(clock * 3.0 + wx)
				_px(wx - 7.0, 56.0, 2.0, 2.0, Color(1.0, 0.96, 0.72, tw))
				_px(wx + 6.0, 64.0, 1.0, 1.0, Color(0.84, 0.92, 1.0, tw * 0.85))

		# 6 tiny chalk comic reminders neatly spaced inside slate [x=216..324, y=42..65]
		var sketch_ids: Array[String] = [
			"chistyushok",
			"travnichok",
			"pirozhochek",
			"veterok",
			"nest_teacher",
			"strict_white_teacher",
		]
		var chalk_w := Color(0.95, 0.96, 0.88, 0.86)
		var chalk_g := Color(0.68, 0.96, 0.72, 0.88)
		var chalk_y := Color(0.99, 0.88, 0.48, 0.92)
		var chalk_p := Color(0.98, 0.72, 0.74, 0.86)
		var chalk_b := Color(0.72, 0.90, 1.0, 0.88)

		for i in range(6):
			var sid: String = sketch_ids[i]
			var cx: float = 219.0 + float(i) * 17.5
			var cy: float = 44.0
			var done: bool = bool(stamped_ids.get(sid, false))
			var border_c: Color = Color(0.99, 0.86, 0.40, 0.74) if done else Color(0.84, 0.94, 0.86, 0.24)
			_px(cx, cy, 15.0, 1.0, border_c)
			_px(cx, cy + 17.0, 15.0, 1.0, border_c)
			_px(cx, cy, 1.0, 17.0, border_c)
			_px(cx + 14.0, cy, 1.0, 17.0, border_c)

			var sx: float = cx + 2.0
			var sy: float = cy + 3.0
			match sid:
				"chistyushok":
					# Brush + tiny burr warning
					_px(sx + 1.0, sy + 2.0, 6.0, 3.0, chalk_y)
					_px(sx + 7.0, sy + 3.0, 3.0, 1.0, chalk_y)
					_px(sx + 2.0, sy + 5.0, 1.0, 2.0, chalk_w)
					_px(sx + 5.0, sy + 5.0, 1.0, 2.0, chalk_w)
					_px(sx + 5.0, sy + 8.0, 5.0, 3.0, chalk_p)
					_px(sx + 7.0, sy + 7.0, 1.0, 5.0, chalk_p)
				"travnichok":
					# Waving grass blades + clover star
					_px(sx + 1.0, sy + 5.0, 1.0, 6.0, chalk_g)
					_px(sx + 4.0, sy + 3.0, 1.0, 8.0, chalk_g)
					_px(sx + 7.0, sy + 5.0, 1.0, 6.0, chalk_g)
					_px(sx + 9.0, sy + 6.0, 1.0, 5.0, chalk_g)
					_px(sx + 5.0, sy + 1.0, 2.0, 2.0, chalk_y)
				"pirozhochek":
					# Warm pie basket + steam curl
					_px(sx + 2.0, sy + 6.0, 7.0, 5.0, chalk_y)
					_px(sx + 3.0, sy + 4.0, 5.0, 2.0, chalk_p)
					_px(sx + 4.0, sy + 1.0, 1.0, 2.0, chalk_w)
					_px(sx + 7.0, sy + 1.0, 1.0, 2.0, chalk_w)
				"veterok":
					# Breeze wing + swirl
					_px(sx + 1.0, sy + 4.0, 7.0, 2.0, chalk_b)
					_px(sx + 3.0, sy + 6.0, 7.0, 2.0, chalk_w)
					_px(sx + 2.0, sy + 9.0, 6.0, 1.0, chalk_b)
					_px(sx + 8.0, sy + 2.0, 2.0, 2.0, chalk_w)
				"nest_teacher":
					# Cozy twig nest + pillows
					_px(sx + 1.0, sy + 7.0, 9.0, 4.0, chalk_y)
					_px(sx + 2.0, sy + 5.0, 3.0, 2.0, chalk_w)
					_px(sx + 6.0, sy + 5.0, 3.0, 2.0, chalk_p)
					_px(sx + 5.0, sy + 2.0, 1.0, 2.0, chalk_g)
				"strict_white_teacher":
					# Bowl + rising fluffy yeast dough + !
					_px(sx + 2.0, sy + 8.0, 7.0, 3.0, chalk_y)
					_px(sx + 1.0, sy + 4.0, 8.0, 4.0, chalk_w)
					_px(sx + 3.0, sy + 2.0, 5.0, 2.0, chalk_w)
					_px(sx + 10.0, sy + 2.0, 1.0, 3.0, chalk_p)
					_px(sx + 10.0, sy + 6.0, 1.0, 1.0, chalk_p)

			if done:
				# Bright golden stamp dot/check at top-right corner of sketch
				_px(cx + 10.0, cy + 1.0, 4.0, 4.0, Color("#F2C94C"))
				_px(cx + 11.0, cy + 2.0, 2.0, 2.0, Color("#245934"))

		# Golden gleam around the brass school bell when all 6 stamps are earned!
		if stamped_ids.size() >= 6:
			var sp: float = 0.5 + 0.5 * sin(clock * 3.8)
			draw_circle(Vector2(270.0, 26.0), 11.0, Color(1.0, 0.90, 0.42, 0.16 + 0.14 * sp))


class ClassroomAtmosphereLayer extends Node2D:
	## Animated sunlit shafts from the two arched windows, twinkling wall sconce halos,
	## a gracefully draped woodland paper-lantern garland along the upper curve, and
	## gently drifting golden dust motes.
	var clock: float = 0.0

	func _draw() -> void:
		var is_night: bool = TimeSystem.is_night()
		# 1. Animated diagonal sunbeams / moonbeams from the 2 arched windows
		var beam_base: Color = Color(0.66, 0.80, 1.0, 0.08) if is_night else Color(1.0, 0.95, 0.68, 0.12)
		var win_xs: Array[float] = [155.0, 385.0]
		for i in range(2):
			var wx: float = win_xs[i]
			var tilt: float = 20.0 if i == 0 else -20.0
			var sway: float = sin(clock * 0.9 + float(i) * 1.9) * 3.5
			var pulse: float = 0.84 + 0.16 * sin(clock * 1.4 + float(i) * 2.2)
			var col: Color = beam_base
			col.a *= pulse
			var quad := PackedVector2Array([
				Vector2(wx - 15.0, 82.0),
				Vector2(wx + 15.0, 82.0),
				Vector2(wx + tilt + 30.0 + sway, 152.0),
				Vector2(wx + tilt - 24.0 + sway, 152.0),
			])
			draw_colored_polygon(quad, col)

		# 2. Warm flickering glow around the two brass oak-pillar sconces
		var flick: float = 0.86 + 0.14 * sin(clock * 5.2)
		for lx: float in [196.0, 344.0]:
			draw_circle(Vector2(lx, 52.0), 14.0, Color(1.0, 0.86, 0.44, 0.14 * flick))
			draw_circle(Vector2(lx, 52.0), 7.0, Color(1.0, 0.94, 0.68, 0.22 * flick))

		# 3. Delicate curved woodland acorn-lantern bunting draped along upper sides
		#    (flanking left & right arched windows without touching the chalkboard!)
		var garlands: Array[Array] = [
			[Vector2(76.0, 74.0), Vector2(114.0, 56.0), Vector2(194.0, 38.0)],
			[Vector2(346.0, 38.0), Vector2(426.0, 56.0), Vector2(464.0, 74.0)],
		]
		var lantern_cols: Array[Color] = [
			Color("#FFE288"),
			Color("#FFB8C8"),
			Color("#B6F0C2"),
		]
		for g_idx in range(garlands.size()):
			var pts_ctrl: Array = garlands[g_idx]
			var p0: Vector2 = pts_ctrl[0] as Vector2
			var p1: Vector2 = pts_ctrl[1] as Vector2
			var p2: Vector2 = pts_ctrl[2] as Vector2
			var prev_p: Vector2 = p0
			var steps: int = 12
			for s in range(1, steps + 1):
				var t: float = float(s) / float(steps)
				var omt: float = 1.0 - t
				var cur_p: Vector2 = omt * omt * p0 + 2.0 * omt * t * p1 + t * t * p2
				cur_p.y += sin(t * PI) * 8.0
				draw_line(prev_p, cur_p, Color("#563218"), 1.0)
				if s in [3, 6, 9]:
					var sw: float = sin(clock * 2.1 + float(s) + float(g_idx) * 2.0) * 1.1
					var lp: Vector2 = cur_p + Vector2(sw, 3.0)
					var lc: Color = lantern_cols[(s + g_idx) % lantern_cols.size()]
					draw_circle(lp, 4.5, Color(lc.r, lc.g, lc.b, 0.22 * flick))
					draw_rect(Rect2(floorf(lp.x - 1.5), floorf(lp.y - 2.0), 3.0, 4.0), Color("#4A2610"))
					draw_rect(Rect2(floorf(lp.x - 1.0), floorf(lp.y - 1.0), 2.0, 2.0), lc)
				prev_p = cur_p

		# 4. Floating sunlit woodland dust motes drifting across the warm oak hall
		for m in range(16):
			var fm: float = float(m)
			var mx: float = 82.0 + fmod(fm * 43.7 + clock * (3.2 + float(m % 3) * 1.4), 376.0)
			var my: float = 96.0 + float((m * 29) % 132) + sin(clock * 1.7 + fm) * 3.5
			# Keep motes inside oval classroom silhouette
			var nx: float = (mx - ROOM_CENTER.x) / FLOOR_RX
			var ny: float = (my - ROOM_CENTER.y) / FLOOR_RY
			if nx * nx + ny * ny > 0.92:
				continue
			var a: float = (0.30 + 0.28 * sin(clock * 2.4 + fm * 1.6)) * (0.55 if is_night else 1.0)
			draw_rect(Rect2(floorf(mx), floorf(my), 1.5, 1.5), Color(1.0, 0.96, 0.68, a))


class PupilStudyDeskProp extends StaticBody2D:
	## Hand-pixelled organic mossy woodland pupil study desk (prop_burrow_root_study.png)
	## paired with a plush round sitting cushion (furn_cat_cushion.png).
	var flip_desk: bool = false

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(36.0, 14.0)
		col.shape = shape
		col.position = Vector2(0.0, -5.0)
		add_child(col)

		var sh := PropShadowOval.new()
		sh.rx = 22.0
		sh.ry = 6.5
		sh.position = Vector2(0.0, 2.0)
		add_child(sh)

		var desk_spr := Sprite2D.new()
		desk_spr.texture = TEX_PROP_DESK
		desk_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		desk_spr.scale = Vector2(0.72, 0.72)
		desk_spr.flip_h = flip_desk
		desk_spr.position = Vector2(0.0, -13.0)
		add_child(desk_spr)

		# Cozy plush cushion tucked right beneath the desk for popushok pupils
		var cush := Sprite2D.new()
		cush.texture = TEX_PROP_CUSHION
		cush.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		cush.scale = Vector2(0.46, 0.46)
		cush.position = Vector2(0.0, 12.0)
		cush.z_index = -1
		add_child(cush)


class TeacherStationProp extends StaticBody2D:
	## Genuine hand-pixelled 16-bit Popuhovo station prop next to each canonical teacher
	## (with living micro-FX: rising pie steam, soap sparkles, breeze motes, rising yeast dough!).
	var prop_kind: String = "towel_table"
	var clock: float = 0.0
	var _dough_puff: Node2D

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 12.0
		col.shape = shape
		col.position = Vector2(0.0, -4.0)
		add_child(col)

		var sh := PropShadowOval.new()
		sh.rx = 15.0
		sh.ry = 5.0
		sh.position = Vector2(0.0, 1.0)
		add_child(sh)

		var spr := Sprite2D.new()
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		match prop_kind:
			"towel_table":
				spr.texture = TEX_PROP_GROOM_BASKET
				spr.scale = Vector2(0.68, 0.68)
				spr.position = Vector2(0.0, -10.0)
				_add_fx_particles(Vector2(2.0, -16.0), Color(0.78, 0.96, 1.0, 0.76), Vector2(0.0, -7.0), 4, "sparkle")
			"grass_terrarium":
				spr.texture = TEX_PROP_HERB_TABLE
				spr.scale = Vector2(0.60, 0.60)
				spr.position = Vector2(0.0, -11.0)
				# Extra little potted fern nestled beside botanical table
				var fern := Sprite2D.new()
				fern.texture = TEX_PROP_FERN
				fern.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				fern.scale = Vector2(0.48, 0.48)
				fern.position = Vector2(-14.0, -14.0)
				fern.z_index = -1
				add_child(fern)
			"pie_basket":
				spr.texture = TEX_PROP_BERRY_TABLE
				spr.scale = Vector2(0.66, 0.66)
				spr.position = Vector2(0.0, -11.0)
				_add_fx_particles(Vector2(-2.0, -18.0), Color(1.0, 0.96, 0.88, 0.68), Vector2(0.0, -11.0), 6, "steam")
			"wind_chime":
				spr.texture = TEX_PROP_MUSIC_BOX
				spr.scale = Vector2(0.66, 0.66)
				spr.position = Vector2(0.0, -13.0)
				_add_fx_particles(Vector2(-3.0, -20.0), Color(0.80, 0.94, 1.0, 0.78), Vector2(-9.0, -3.0), 5, "glint")
			"moss_nest":
				spr.texture = TEX_PROP_CRADLE_NEST
				spr.scale = Vector2(0.64, 0.64)
				spr.position = Vector2(0.0, -11.0)
			"dough_bowl":
				spr.texture = TEX_PROP_DOUGH_TABLE
				spr.scale = Vector2(0.64, 0.64)
				spr.position = Vector2(0.0, -11.0)
				_dough_puff = RisingDoughOverlay.new()
				_dough_puff.position = Vector2(5.0, -17.0)
				_dough_puff.z_index = 2
				add_child(_dough_puff)
				_add_fx_particles(Vector2(4.0, -22.0), Color(1.0, 0.98, 0.90, 0.60), Vector2(0.0, -8.0), 4, "steam")
		add_child(spr)

	func _add_fx_particles(pos: Vector2, col: Color, grav: Vector2, amt: int, fx_kind: String = "sparkle") -> void:
		var p := CPUParticles2D.new()
		p.position = pos
		p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		p.emission_rect_extents = Vector2(6.0, 2.0)
		p.amount = amt
		p.lifetime = 1.4
		p.gravity = grav
		p.initial_velocity_min = 1.5
		p.initial_velocity_max = 4.5
		p.scale_amount_min = 1.0
		p.scale_amount_max = 1.7
		p.color = col
		SparkleFx.style(p, fx_kind)
		p.z_index = 4
		add_child(p)


class RisingDoughOverlay extends Node2D:
	## Crisp pixel-art gently rising golden-cream yeast dough on Strict White Teacher's baking table!
	var _t: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), floorf(w), floorf(h)), col)

	func _draw() -> void:
		var puff: float = floorf((0.5 + 0.5 * sin(_t * 2.1)) * 2.5)
		var ol := Color("#5A3218")
		var cream := Color("#FFF0CE")
		var hi := Color("#FFFDF4")
		var sh := Color("#E5C792")
		# Stepped 16-bit pixel dome expanding smoothly as dough rises
		_px(-5.0, -3.0 - puff, 10.0, 5.0 + puff, ol)
		_px(-6.0, -1.0 - puff * 0.5, 12.0, 3.0 + puff * 0.5, ol)
		_px(-4.0, -4.0 - puff, 8.0, 1.0, ol)
		_px(-5.0, -1.0 - puff * 0.5, 10.0, 2.0 + puff * 0.5, sh)
		_px(-4.0, -3.0 - puff, 8.0, 4.0 + puff, cream)
		_px(-3.0, -3.0 - puff, 5.0, 2.0, hi)


class TeacherStampBadge extends Node2D:
	## Pixel-crisp floating golden star (★) or emerald checkmark (✓) medallion above each teacher!
	var is_stamped: bool = false
	var clock: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func set_stamped(done: bool) -> void:
		is_stamped = done
		queue_redraw()

	func _process(delta: float) -> void:
		clock += delta
		position.y = -34.0 + sin(clock * 2.8) * 1.4
		queue_redraw()

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), floorf(w), floorf(h)), col)

	func _draw() -> void:
		var pulse: float = 0.5 + 0.5 * sin(clock * 3.4)
		var ring_col: Color = Color(0.32, 0.88, 0.52, 0.25 + 0.16 * pulse) if is_stamped else Color(1.0, 0.88, 0.36, 0.26 + 0.16 * pulse)
		draw_circle(Vector2.ZERO, 9.0, ring_col)
		draw_circle(Vector2.ZERO, 7.0, Color("#3B220E"))
		draw_circle(Vector2.ZERO, 5.8, Color("#2E9652") if is_stamped else Color("#F4C444"))
		draw_arc(Vector2.ZERO, 5.8, 0.0, TAU, 16, Color("#FFEFA8"), 0.9)
		if is_stamped:
			# Crisp hand-pixelled white checkmark (✓) with dark-emerald drop pixel
			var sh := Color("#16542B")
			var wh := Color("#FFFDF4")
			_px(-3.0, 0.0, 2.0, 2.0, sh)
			_px(-1.0, 2.0, 2.0, 2.0, sh)
			_px(1.0, 0.0, 2.0, 2.0, sh)
			_px(3.0, -2.0, 2.0, 2.0, sh)
			_px(-3.0, -1.0, 2.0, 2.0, wh)
			_px(-1.0, 1.0, 2.0, 2.0, wh)
			_px(1.0, -1.0, 2.0, 2.0, wh)
			_px(2.0, -3.0, 2.0, 2.0, wh)
		else:
			# Crisp hand-pixelled warm-brown star (★) inside the golden coin
			var ink := Color("#4A260A")
			var hi := Color("#FFF9D6")
			_px(-1.0, -4.0, 2.0, 8.0, ink)
			_px(-4.0, -1.0, 8.0, 2.0, ink)
			_px(-3.0, -2.0, 6.0, 4.0, ink)
			_px(-3.0, 2.0, 2.0, 2.0, ink)
			_px(1.0, 2.0, 2.0, 2.0, ink)
			# Tiny golden glint center pixel
			_px(-1.0, -1.0, 1.0, 1.0, hi)


class ClassroomTeacherNpc extends Node2D:
	var teacher_id: String = ""
	var teacher_name: String = ""
	var teacher_title: String = ""
	var sprite_path: String = ""
	var fallback_species: String = "mint_popuh"
	var base_facing: float = 1.0
	var bob_phase: float = 0.0
	var owner_scene: SchoolClassroomScene

	var _visual_root: Node2D
	var _sprite: Sprite2D
	var _fallback_visual: PopushokVisual
	var _badge: TeacherStampBadge
	var _nameplate_panel: PanelContainer
	var _nameplate_lbl: Label
	var _clock: float = 0.0
	var _interact_cd: float = 0.0

	func setup(t_data: Dictionary, layout: Dictionary, scene_ref: SchoolClassroomScene) -> void:
		owner_scene = scene_ref
		teacher_id = str(layout.get("id", ""))
		teacher_name = str(t_data.get("name", teacher_id))
		teacher_title = str(t_data.get("title", ""))
		sprite_path = str(t_data.get("sprite_path", "res://assets/original/ui/portrait_teacher_%s.png" % teacher_id))
		fallback_species = str(layout.get("fallback_species", "mint_popuh"))
		base_facing = float(layout.get("facing", 1.0))
		bob_phase = float(layout.get("phase", 0.0))

	func _ready() -> void:
		name = "Teacher_%s" % teacher_id

		_visual_root = Node2D.new()
		add_child(_visual_root)

		var tex: Texture2D = owner_scene._load_tex(sprite_path) if owner_scene != null else (load(sprite_path) as Texture2D if ResourceLoader.exists(sprite_path) else null)
		if tex != null:
			_sprite = Sprite2D.new()
			_sprite.texture = tex
			_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			var tex_h: float = float(maxi(1, tex.get_height()))
			var sprite_sc: float = 0.56 * (64.0 / tex_h)
			_sprite.scale = Vector2(sprite_sc, sprite_sc)
			_sprite.position = Vector2(0.0, -15.0)
			_sprite.flip_h = base_facing < 0.0
			_visual_root.add_child(_sprite)
		else:
			_fallback_visual = PopushokVisual.new()
			_fallback_visual.species_id = fallback_species
			_fallback_visual.scale = Vector2(1.05, 1.05)
			_fallback_visual.set_facing(base_facing)
			_visual_root.add_child(_fallback_visual)

		# Floating golden ★ / emerald ✓ stamp badge above head
		_badge = TeacherStampBadge.new()
		_badge.position = Vector2(0.0, -34.0)
		_badge.clock = bob_phase
		_badge.z_index = 6
		add_child(_badge)

		# HiDPI-crisp Cyrillic nameplate below teacher's paws (2x font rendered at 0.5 scale -> 1:1 native sharpness!)
		_nameplate_panel = PanelContainer.new()
		_nameplate_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_nameplate_panel.z_index = 4
		_nameplate_panel.scale = Vector2(0.5, 0.5)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.20, 0.11, 0.05, 0.88)
		sb.border_color = Color(0.88, 0.70, 0.36, 0.94)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(6)
		sb.content_margin_left = 10
		sb.content_margin_right = 10
		sb.content_margin_top = 2
		sb.content_margin_bottom = 3
		_nameplate_panel.add_theme_stylebox_override("panel", sb)

		var short_name: String = _make_short_name(teacher_name)
		_nameplate_lbl = PopuhovoTheme.make_label(short_name, 16, Color("#FFF7E4"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
		_nameplate_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_nameplate_panel.add_child(_nameplate_lbl)
		add_child(_nameplate_panel)
		call_deferred("_center_nameplate")

		# Proximity interaction Area2D on layer 4 (matching PlayerPopushok sensor mask 4)
		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 24.0
		col.shape = shape
		col.position = Vector2(0.0, -6.0)
		area.add_child(col)
		add_child(area)

		refresh_stamp()

	func _make_short_name(full_name: String) -> String:
		var cleaned: String = full_name.replace("Учитель ", "").replace("Наставник ", "")
		if cleaned == "Белый строгий учитель":
			return "Белый учитель"
		return cleaned if not cleaned.is_empty() else full_name

	func _center_nameplate() -> void:
		if _nameplate_panel != null and is_instance_valid(_nameplate_panel):
			var sz: Vector2 = _nameplate_panel.get_combined_minimum_size()
			_nameplate_panel.size = sz
			_nameplate_panel.position = Vector2(-sz.x * 0.25, 4.0)

	func refresh_stamp() -> void:
		var done: bool = bool(FluffSystem.school_stamps.get(teacher_id, false))
		if _badge != null:
			_badge.set_stamped(done)

	func _process(delta: float) -> void:
		_clock += delta
		if _interact_cd > 0.0:
			_interact_cd = maxf(0.0, _interact_cd - delta)
		if _visual_root != null:
			var breath: float = sin(_clock * 2.4 + bob_phase)
			_visual_root.position.y = breath * 1.0
			_visual_root.scale = Vector2(1.0 - breath * 0.02, 1.0 + breath * 0.024)
		if owner_scene != null and owner_scene.player != null and is_instance_valid(owner_scene.player):
			var dx: float = owner_scene.player.global_position.x - global_position.x
			var dist_sq: float = owner_scene.player.global_position.distance_squared_to(global_position)
			if dist_sq < 72.0 * 72.0 and absf(dx) > 5.0:
				_set_facing(dx)
			elif dist_sq > 98.0 * 98.0:
				_set_facing(base_facing)

	func _set_facing(dx: float) -> void:
		if _sprite != null:
			_sprite.flip_h = dx < 0.0
		elif _fallback_visual != null:
			_fallback_visual.set_facing(dx)

	func _draw() -> void:
		var col := Color(0.18, 0.10, 0.04, 0.28)
		var rx: float = 13.0
		var ry: float = 4.5
		for dy in range(-int(ry), int(ry) + 1):
			var hw: float = floorf(rx * sqrt(maxf(0.0, 1.0 - pow(float(dy) / ry, 2.0))))
			if hw >= 1.0:
				draw_rect(Rect2(-hw, float(dy) - 0.5, hw * 2.0, 1.0), col)

	func hit_test_world(world_pos: Vector2) -> bool:
		var local_p: Vector2 = world_pos - global_position
		return Rect2(-20.0, -38.0, 40.0, 46.0).has_point(local_p)

	func get_prompt() -> String:
		var done: bool = bool(FluffSystem.school_stamps.get(teacher_id, false))
		if done:
			return "[E] %s (✓ Печать получена — повторить урок)" % teacher_name
		return "[E] Пройти урок: %s ★" % teacher_name

	func interact(p: Node) -> void:
		if _interact_cd > 0.0:
			return
		_interact_cd = 0.35
		if p is Node2D:
			_set_facing((p as Node2D).global_position.x - global_position.x)
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("study", 0.75, global_position)
		AudioSystem.play_chirp(fallback_species)
		if owner_scene != null:
			owner_scene._spawn_sparkle_burst(global_position + Vector2(0.0, -20.0), Color(1.0, 0.90, 0.48, 0.95))
		EventBus.school_lesson_requested.emit(teacher_id)


class ChalkboardInteractable extends Node2D:
	var owner_scene: SchoolClassroomScene

	func _ready() -> void:
		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(118.0, 32.0)
		col.shape = shape
		area.add_child(col)
		add_child(area)

	func get_prompt() -> String:
		var count: int = FluffSystem.get_school_stamp_count()
		return "[E] Доска Почёта и Пухтестат (%d / 6) ★" % count

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("study", 0.7, global_position + Vector2(0.0, -22.0))
		AudioSystem.play_page_turn()
		if owner_scene != null:
			owner_scene._spawn_sparkle_burst(Vector2(270.0, 62.0), Color(0.84, 0.98, 0.76, 0.95))
		EventBus.school_lesson_requested.emit("")


class ClassroomExitInteractable extends Node2D:
	var owner_scene: SchoolClassroomScene

	func _ready() -> void:
		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 24.0
		col.shape = shape
		area.add_child(col)
		add_child(area)

	func get_prompt() -> String:
		return "Выйти в Попухово [E]"

	func interact(_p: Node) -> void:
		if owner_scene != null:
			owner_scene.request_exit_to_village()


func setup_classroom(p_return_pos: Vector2 = Vector2.ZERO) -> void:
	if p_return_pos != Vector2.ZERO:
		return_pos = p_return_pos
	if is_inside_tree():
		AudioSystem.set_zone("school_classroom")
		refresh_teacher_stamps()


func get_return_pos() -> Vector2:
	return return_pos


func request_exit_to_village() -> void:
	if _exiting:
		return
	_exiting = true
	EventBus.interact_prompt_changed.emit("")
	AudioSystem.play_ui_click()
	AudioSystem.set_zone("village")
	EventBus.nest_exit_requested.emit()


func _ready() -> void:
	AudioSystem.set_zone("school_classroom")
	EventBus.zone_changed.emit("school_classroom")

	_build_room_backdrop()

	_chalk_overlay = ChalkboardSketchesLayer.new()
	_chalk_overlay.name = "ChalkboardSketches"
	_chalk_overlay.z_index = -10
	add_child(_chalk_overlay)

	_ysort = Node2D.new()
	_ysort.name = "ClassroomYSort"
	_ysort.y_sort_enabled = true
	add_child(_ysort)

	_atmosphere_layer = ClassroomAtmosphereLayer.new()
	_atmosphere_layer.name = "ClassroomAtmosphere"
	_atmosphere_layer.z_index = 12
	add_child(_atmosphere_layer)

	_build_oval_room_bounds()
	_build_banner_and_signs()
	_build_classroom_decor_and_desks()
	_spawn_teachers()
	_spawn_chalkboard_and_exit()
	_spawn_player_and_camera()

	var overlay := get_tree().root.get_node_or_null("Main/LightingLayer/LightingOverlay") as ColorRect
	if overlay != null:
		_light_mat = overlay.material as ShaderMaterial

	EventBus.ui_modal_changed.connect(_on_modal_changed)
	EventBus.zoom_delta_requested.connect(_on_zoom_delta)
	EventBus.school_stamp_earned.connect(_on_school_stamp_earned)
	EventBus.game_loaded.connect(_on_game_loaded)

	refresh_teacher_stamps()
	_update_lighting()

	var stamps_now: int = FluffSystem.get_school_stamp_count()
	EventBus.toast_message.emit("Школа попушков · Добро пожаловать на уроки! (Печатей: %d / 6)" % stamps_now)


func _exit_tree() -> void:
	if AudioSystem.get_current_zone() == "school_classroom":
		AudioSystem.set_zone("village")
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.disconnect(_on_viewport_size_changed)
	if EventBus.ui_modal_changed.is_connected(_on_modal_changed):
		EventBus.ui_modal_changed.disconnect(_on_modal_changed)
	if EventBus.zoom_delta_requested.is_connected(_on_zoom_delta):
		EventBus.zoom_delta_requested.disconnect(_on_zoom_delta)
	if EventBus.school_stamp_earned.is_connected(_on_school_stamp_earned):
		EventBus.school_stamp_earned.disconnect(_on_school_stamp_earned)
	if EventBus.game_loaded.is_connected(_on_game_loaded):
		EventBus.game_loaded.disconnect(_on_game_loaded)


func _build_room_backdrop() -> void:
	# Deep warm woodland twilight surround behind the curved hollow-oak cutaway shell
	var void_rect := Polygon2D.new()
	void_rect.name = "WoodlandVoid"
	void_rect.z_index = -30
	void_rect.color = Color("#160D08")
	void_rect.polygon = PackedVector2Array([
		Vector2(-700.0, -520.0),
		Vector2(ROOM_W + 700.0, -520.0),
		Vector2(ROOM_W + 700.0, ROOM_H + 520.0),
		Vector2(-700.0, ROOM_H + 520.0),
	])
	add_child(void_rect)

	# Bespoke hand-pixelled 16-bit oval hollowed-oak schoolhouse room (supports 1x & 2x bg seamlessly)
	var room_spr := Sprite2D.new()
	room_spr.name = "SchoolRoomBase"
	room_spr.texture = TEX_ROOM_BG
	var rsz: Vector2 = TEX_ROOM_BG.get_size() if TEX_ROOM_BG != null else Vector2(ROOM_W, ROOM_H)
	if rsz.x > 0.0 and rsz.y > 0.0:
		room_spr.scale = Vector2(ROOM_W / rsz.x, ROOM_H / rsz.y)
	room_spr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if rsz.x > ROOM_W + 20.0 else CanvasItem.TEXTURE_FILTER_NEAREST
	room_spr.centered = false
	room_spr.z_index = -20
	add_child(room_spr)

	# Walk-under carved oak south doorway archway foreground overlay (z_index = 8 ABOVE PlayerPopushok)
	var arch_tex: Texture2D = load_texture_safe(PATH_SCHOOL_ARCH_FG)
	if arch_tex != null:
		var arch_fg := Sprite2D.new()
		arch_fg.name = "SchoolArchForeground"
		arch_fg.texture = arch_tex
		arch_fg.centered = false
		arch_fg.position = Vector2(240.0, 226.0)
		var asz: Vector2 = arch_tex.get_size()
		if asz.x > 80.0:
			arch_fg.scale = Vector2(0.5, 0.5)
			arch_fg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		else:
			arch_fg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		arch_fg.z_index = 8
		add_child(arch_fg)

	# Hand-pixelled oval botanical braided rug centered on the honey-oak floor
	var center_rug := Sprite2D.new()
	center_rug.name = "CenterBotanicalRug"
	center_rug.texture = TEX_RUG_CENTER
	center_rug.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	center_rug.position = Vector2(270.0, 174.0)
	center_rug.scale = Vector2(1.52, 1.52)
	center_rug.z_index = -14
	add_child(center_rug)


func _build_oval_room_bounds() -> void:
	# Organic curved oval perimeter collision ring on layer 9 (bits 1 + 8)
	# keeping both walking and flying smoothly inside the hollow-oak floor,
	# while opening cleanly into the recessed arched south doorway [x=252..288, y=244..274]!
	var bounds := StaticBody2D.new()
	bounds.name = "ClassroomOuterBounds"
	bounds.collision_layer = 9
	bounds.collision_mask = 0
	add_child(bounds)

	var seg_count: int = 32
	for i in range(seg_count):
		var a0: float = TAU * float(i) / float(seg_count)
		var a1: float = TAU * float(i + 1) / float(seg_count)
		var amid: float = (a0 + a1) * 0.5
		var p0 := Vector2(ROOM_CENTER.x + cos(a0) * FLOOR_RX, ROOM_CENTER.y + sin(a0) * FLOOR_RY)
		var p1 := Vector2(ROOM_CENTER.x + cos(a1) * FLOOR_RX, ROOM_CENTER.y + sin(a1) * FLOOR_RY)
		var mid: Vector2 = (p0 + p1) * 0.5
		# Leave a cozy doorway gap at the bottom center (around angle PI/2)
		if mid.y > 236.0 and absf(mid.x - ROOM_CENTER.x) < 22.0:
			continue
		var tangent: Vector2 = p1 - p0
		var seg_len: float = tangent.length() + 4.0
		var out_norm := Vector2(cos(amid) / FLOOR_RX, sin(amid) / FLOOR_RY).normalized()
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(seg_len, 18.0)
		col.shape = sh
		col.position = mid + out_norm * 9.0
		col.rotation = tangent.angle()
		bounds.add_child(col)

	# Side jambs & outer threshold stopper for the arched south doorway recess
	var door_walls: Array[Rect2] = [
		Rect2(236.0, 244.0, 14.0, 34.0),  # Left doorway jamb
		Rect2(290.0, 244.0, 14.0, 34.0),  # Right doorway jamb
		Rect2(246.0, 274.0, 48.0, 14.0),  # Outer doorway porch stopper
	]
	for r: Rect2 in door_walls:
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = r.size
		col.shape = sh
		col.position = r.position + r.size * 0.5
		bounds.add_child(col)


func _build_banner_and_signs() -> void:
	# HiDPI-crisp compact stamp progress pill tucked cleanly right below the Chalkboard tray
	# (NEVER overlaps top HUD toast or arched mossy roof, and leaves the south porch clean
	#  for the single live HUD [E] exit prompt!)
	var pill := PanelContainer.new()
	pill.name = "SchoolStampPill"
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.z_index = 6
	pill.scale = Vector2(0.5, 0.5)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.24, 0.13, 0.06, 0.92)
	sb.border_color = Color("#E8BC52")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 2
	sb.content_margin_bottom = 3
	pill.add_theme_stylebox_override("panel", sb)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 6)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_child(hbox)

	var ico := TextureRect.new()
	ico.texture = TEX_PUHTESTAT
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.custom_minimum_size = Vector2(20.0, 20.0)
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(ico)

	var title_lbl := PopuhovoTheme.make_label("Пухтестат:", 15, Color("#FFF4CE"), HORIZONTAL_ALIGNMENT_CENTER, true, false)
	title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(title_lbl)

	_banner_stamp_lbl = PopuhovoTheme.make_label("0 / 6", 15, Color("#F9D85E"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_banner_stamp_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(_banner_stamp_lbl)

	add_child(pill)
	var bsz: Vector2 = pill.get_combined_minimum_size()
	pill.size = bsz
	pill.position = Vector2(ROOM_CENTER.x - bsz.x * 0.25, 76.0)


func _build_classroom_decor_and_desks() -> void:
	# 2 Organic mossy woodland pupil study desks with plush cushions flanking the central rug
	for i in range(DESK_POSITIONS.size()):
		var desk := PupilStudyDeskProp.new()
		desk.name = "PupilDesk_%d" % i
		desk.flip_desk = (i == 1)
		desk.position = DESK_POSITIONS[i]
		_ysort.add_child(desk)

	# Hand-pixelled diary bookshelves tucked gently into the curved west & east wall alcoves
	for shelf_info: Array in [
		[Vector2(98.0, 128.0), false],
		[Vector2(442.0, 128.0), true],
	]:
		var sh_node := Node2D.new()
		sh_node.position = shelf_info[0] as Vector2
		_ysort.add_child(sh_node)
		var sh_oval := PropShadowOval.new()
		sh_oval.rx = 16.0
		sh_oval.ry = 4.5
		sh_node.add_child(sh_oval)
		var bspr := Sprite2D.new()
		bspr.texture = TEX_PROP_BOOKSHELF
		bspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bspr.scale = Vector2(0.62, 0.62)
		bspr.flip_h = bool(shelf_info[1])
		bspr.position = Vector2(0.0, -13.0)
		sh_node.add_child(bspr)

	# Fragrant lavender pots flanking the Chalkboard base along the north curved floor edge
	for lav_info: Array in [
		[Vector2(204.0, 94.0), false],
		[Vector2(336.0, 94.0), true],
	]:
		var lav := Node2D.new()
		lav.position = lav_info[0] as Vector2
		_ysort.add_child(lav)
		var lspr := Sprite2D.new()
		lspr.texture = TEX_PROP_LAVENDER
		lspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		lspr.scale = Vector2(0.58, 0.58)
		lspr.flip_h = bool(lav_info[1])
		lspr.position = Vector2(0.0, -7.0)
		lav.add_child(lspr)

	# Warm glowing stone floor lamps tucked at the curved west & east alcoves
	for lamp_pos: Vector2 in [Vector2(74.0, 190.0), Vector2(466.0, 190.0)]:
		var ln := Node2D.new()
		ln.position = lamp_pos
		_ysort.add_child(ln)
		var lsh := PropShadowOval.new()
		lsh.rx = 8.0
		lsh.ry = 3.0
		ln.add_child(lsh)
		var lspr := Sprite2D.new()
		lspr.texture = TEX_PROP_GLOW_LAMP
		lspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		lspr.scale = Vector2(0.72, 0.72)
		lspr.position = Vector2(0.0, -9.0)
		ln.add_child(lspr)

	# Cozy SW Tea Hearth Kettle with rising warm steam (tucked gracefully left of exit doorway)
	var tea_node := Node2D.new()
	tea_node.name = "TeaHearthNook"
	tea_node.position = Vector2(210.0, 236.0)
	_ysort.add_child(tea_node)
	var tsh := PropShadowOval.new()
	tsh.rx = 16.0
	tsh.ry = 5.0
	tea_node.add_child(tsh)
	var kettle := Sprite2D.new()
	kettle.texture = TEX_PROP_KETTLE
	kettle.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	kettle.scale = Vector2(0.62, 0.62)
	kettle.position = Vector2(0.0, -13.0)
	tea_node.add_child(kettle)
	var tea_steam := CPUParticles2D.new()
	tea_steam.position = Vector2(-3.0, -25.0)
	tea_steam.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	tea_steam.emission_rect_extents = Vector2(3.5, 1.5)
	tea_steam.amount = 6
	tea_steam.lifetime = 1.45
	tea_steam.gravity = Vector2(0.0, -10.0)
	tea_steam.scale_amount_min = 1.0
	tea_steam.scale_amount_max = 1.7
	tea_steam.color = Color(1.0, 0.96, 0.88, 0.66)
	SparkleFx.style(tea_steam, "steam")
	tea_node.add_child(tea_steam)

	# Cozy SE Honor Easel + unlockable Golden School Beret display (right of exit doorway)
	var easel_node := Node2D.new()
	easel_node.name = "HonorEaselNook"
	easel_node.position = Vector2(330.0, 236.0)
	_ysort.add_child(easel_node)
	var esh := PropShadowOval.new()
	esh.rx = 14.0
	esh.ry = 4.5
	easel_node.add_child(esh)
	var easel_spr := Sprite2D.new()
	easel_spr.texture = TEX_PROP_CHALK_EASEL
	easel_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	easel_spr.scale = Vector2(0.72, 0.72)
	easel_spr.position = Vector2(0.0, -14.0)
	easel_node.add_child(easel_spr)

	var beret_tex: Texture2D = load_texture_safe(PATH_SCHOOL_BERET)
	if beret_tex != null:
		_honor_beret_spr = Sprite2D.new()
		_honor_beret_spr.texture = beret_tex
		_honor_beret_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_honor_beret_spr.scale = Vector2(0.38, 0.38)
		_honor_beret_spr.position = Vector2(0.0, -31.0)
		_honor_beret_spr.visible = false
		easel_node.add_child(_honor_beret_spr)


func _spawn_teachers() -> void:
	_teacher_nodes.clear()
	for layout: Dictionary in TEACHER_LAYOUT:
		var tid: String = str(layout.get("id", ""))
		var t_data: Dictionary = DataRegistry.get_school_teacher(tid)

		var prop := TeacherStationProp.new()
		prop.name = "StationProp_%s" % tid
		prop.prop_kind = str(layout.get("prop_kind", "towel_table"))
		prop.position = layout.get("prop_pos", Vector2.ZERO) as Vector2
		_ysort.add_child(prop)
		if prop.prop_kind == "dough_bowl":
			_dough_prop = prop

		var t_npc := ClassroomTeacherNpc.new()
		t_npc.setup(t_data, layout, self)
		t_npc.position = layout.get("pos", ROOM_CENTER) as Vector2
		_ysort.add_child(t_npc)
		_teacher_nodes[tid] = t_npc


func _spawn_chalkboard_and_exit() -> void:
	_chalkboard_node = ChalkboardInteractable.new()
	_chalkboard_node.name = "SchoolChalkboardInteractable"
	_chalkboard_node.owner_scene = self
	_chalkboard_node.position = Vector2(270.0, 94.0)
	add_child(_chalkboard_node)

	_exit_door_node = ClassroomExitInteractable.new()
	_exit_door_node.name = "ClassroomExitDoor"
	_exit_door_node.owner_scene = self
	_exit_door_node.position = Vector2(270.0, 266.0)
	add_child(_exit_door_node)


func _spawn_player_and_camera() -> void:
	player = PlayerPopushok.new()
	player.name = "ClassroomPlayerPopushok"
	player.indoor_mode = false  # Walk or flutter freely around the hollow-oak amphitheater!
	player.position = PLAYER_SPAWN_POS
	_ysort.add_child(player)

	_cam = Camera2D.new()
	_cam.name = "ClassroomCamera"
	_cam.position = Vector2(ROOM_W * 0.5, ROOM_H * 0.5)
	_cam.limit_left = 0
	_cam.limit_top = 0
	_cam.limit_right = int(ROOM_W)
	_cam.limit_bottom = int(ROOM_H)
	_cam.position_smoothing_enabled = false
	_cam.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	add_child(_cam)
	_cam.make_current()
	_apply_zoom(_zoom_level)
	_update_camera_position(1.0)
	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.connect(_on_viewport_size_changed)


func _on_viewport_size_changed() -> void:
	_apply_zoom(_zoom_level)


func _apply_zoom(target_zoom: float) -> void:
	if _cam == null:
		return
	var vp_size: Vector2 = get_viewport_rect().size
	var min_z: float = 1.9
	if vp_size.x > 0.0 and vp_size.y > 0.0:
		min_z = maxf(1.9, maxf(vp_size.x / ROOM_W, vp_size.y / ROOM_H))
	var max_z: float = maxf(3.6, min_z)
	_zoom_level = clampf(target_zoom, min_z, max_z)
	_cam.zoom = Vector2(_zoom_level, _zoom_level)
	_update_camera_position(1.0)


func _update_camera_position(lerp_weight: float) -> void:
	if _cam == null:
		return
	var vp_size: Vector2 = get_viewport_rect().size
	var half_w: float = (vp_size.x * 0.5) / maxf(0.5, _zoom_level)
	var half_h: float = (vp_size.y * 0.5) / maxf(0.5, _zoom_level)
	var target: Vector2 = player.global_position if (player != null and is_instance_valid(player)) else Vector2(ROOM_W * 0.5, ROOM_H * 0.5)

	var cx: float = ROOM_W * 0.5
	if half_w < ROOM_W * 0.5:
		cx = clampf(target.x, half_w, ROOM_W - half_w)

	var cy: float = ROOM_H * 0.5
	if half_h < ROOM_H * 0.5:
		cy = clampf(target.y, half_h, ROOM_H - half_h)

	var goal := Vector2(cx, cy)
	if lerp_weight >= 0.99:
		_cam.position = goal
	else:
		_cam.position = _cam.position.lerp(goal, lerp_weight)


func refresh_teacher_stamps() -> void:
	for tid_v in _teacher_nodes.keys():
		var tid: String = str(tid_v)
		var npc_v: Variant = _teacher_nodes.get(tid, null)
		if npc_v is ClassroomTeacherNpc and is_instance_valid(npc_v as ClassroomTeacherNpc):
			(npc_v as ClassroomTeacherNpc).refresh_stamp()

	if _chalk_overlay != null:
		_chalk_overlay.stamped_ids = FluffSystem.school_stamps.duplicate()
		_chalk_overlay.queue_redraw()

	var count: int = FluffSystem.get_school_stamp_count()
	var total: int = maxi(6, DataRegistry.school_teachers.size())
	if _honor_beret_spr != null:
		_honor_beret_spr.visible = (count >= total)
	if _banner_stamp_lbl != null:
		if count >= total:
			_banner_stamp_lbl.text = "%d / %d ★" % [count, total]
			_banner_stamp_lbl.add_theme_color_override("font_color", Color("#98F5A8"))
		else:
			_banner_stamp_lbl.text = "%d / %d" % [count, total]
			_banner_stamp_lbl.add_theme_color_override("font_color", Color("#F9D85E"))


func _on_school_stamp_earned(teacher_id: String) -> void:
	refresh_teacher_stamps()
	var npc_v: Variant = _teacher_nodes.get(teacher_id, null)
	if npc_v is ClassroomTeacherNpc and is_instance_valid(npc_v as ClassroomTeacherNpc):
		var t_pos: Vector2 = (npc_v as ClassroomTeacherNpc).global_position
		_spawn_sparkle_burst(t_pos + Vector2(0.0, -32.0), Color(0.56, 0.98, 0.68, 0.96))
	if player != null and player.has_method("_refresh_prompt"):
		player.call("_refresh_prompt")


func _on_game_loaded() -> void:
	refresh_teacher_stamps()


func _on_modal_changed(is_blocking: bool) -> void:
	_ui_locked = is_blocking


func _on_zoom_delta(delta_val: float) -> void:
	_apply_zoom(_zoom_level + delta_val)


func _unhandled_input(event: InputEvent) -> void:
	if _ui_locked:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				_apply_zoom(_zoom_level + 0.16)
			elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_apply_zoom(_zoom_level - 0.16)
			elif mb.button_index == MOUSE_BUTTON_LEFT:
				var world_pos: Vector2 = get_global_mouse_position()
				if _try_click_interact(world_pos):
					get_viewport().set_input_as_handled()
	elif event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_EQUAL or ke.keycode == KEY_KP_ADD:
				_apply_zoom(_zoom_level + 0.16)
			elif ke.keycode == KEY_MINUS or ke.keycode == KEY_KP_SUBTRACT:
				_apply_zoom(_zoom_level - 0.16)


func _try_click_interact(world_pos: Vector2) -> bool:
	for tid_v in _teacher_nodes.keys():
		var tid: String = str(tid_v)
		var npc_v: Variant = _teacher_nodes.get(tid, null)
		if npc_v is ClassroomTeacherNpc and is_instance_valid(npc_v as ClassroomTeacherNpc):
			var npc: ClassroomTeacherNpc = npc_v as ClassroomTeacherNpc
			if npc.hit_test_world(world_pos):
				npc.interact(player)
				return true

	if CHALKBOARD_RECT.grow(8.0).has_point(world_pos):
		if _chalkboard_node != null:
			_chalkboard_node.interact(player)
		return true

	if EXIT_DOOR_RECT.grow(8.0).has_point(world_pos):
		request_exit_to_village()
		return true

	return false


func _spawn_sparkle_burst(pos: Vector2, col: Color) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.one_shot = true
	p.explosiveness = 0.88
	p.amount = 14
	p.lifetime = 0.72
	p.direction = Vector2.UP
	p.spread = 160.0
	p.initial_velocity_min = 12.0
	p.initial_velocity_max = 30.0
	p.gravity = Vector2(0.0, 12.0)
	p.scale_amount_min = 1.2
	p.scale_amount_max = 2.2
	p.color = col
	SparkleFx.style(p, "star")
	p.z_index = 20
	add_child(p)
	p.emitting = true
	var t := Timer.new()
	t.one_shot = true
	t.wait_time = 0.95
	p.add_child(t)
	t.timeout.connect(p.queue_free)
	t.start()


func _process(delta: float) -> void:
	_clock += delta
	if _chalk_overlay != null:
		_chalk_overlay.clock = _clock
		_chalk_overlay.queue_redraw()
	if _atmosphere_layer != null:
		_atmosphere_layer.clock = _clock
		_atmosphere_layer.queue_redraw()
	_update_camera_position(minf(1.0, delta * 9.0))
	_update_lighting()


func _world_to_virtual(world_pos: Vector2) -> Vector2:
	var vp: Vector2 = get_viewport().get_canvas_transform() * world_pos
	return vp / maxf(0.5, _zoom_level)


func _update_lighting() -> void:
	if _light_mat == null:
		return
	var is_night: bool = TimeSystem.is_night()
	var night_mix: float = 0.16 if is_night else 0.0
	var virtual_res: Vector2 = get_viewport_rect().size / maxf(0.5, _zoom_level)
	_light_mat.set_shader_parameter("u_virtual_res", virtual_res)
	_light_mat.set_shader_parameter("u_night_mix", night_mix)
	_light_mat.set_shader_parameter("u_dusk_mix", 0.0)
	_light_mat.set_shader_parameter("u_wipe_progress", 0.0)

	var flick: float = 0.94 + 0.06 * sin(_clock * 4.2)
	var win_col := Vector4(0.74, 0.86, 1.0, 1.0) if is_night else Vector4(1.0, 0.96, 0.78, 1.0)
	var warm_col := Vector4(1.0, 0.86, 0.48, 1.0)
	var lights: Array[Array] = [
		[Vector2(155.0, 96.0), 110.0, 0.90, win_col],
		[Vector2(385.0, 96.0), 110.0, 0.90, win_col],
		[Vector2(196.0, 52.0), 75.0, 0.86 * flick, warm_col],
		[Vector2(344.0, 52.0), 75.0, 0.86 * flick, warm_col],
		[Vector2(270.0, 172.0), 175.0, 0.76, Vector4(1.0, 0.92, 0.70, 1.0)],
		[Vector2(74.0, 184.0), 82.0, 0.84 * flick, warm_col],
		[Vector2(466.0, 184.0), 82.0, 0.84 * flick, warm_col],
		[Vector2(210.0, 224.0), 78.0, 0.86 * flick, Vector4(1.0, 0.78, 0.40, 1.0)],
	]

	var pos_rad: Array[Vector4] = []
	var cols: Array[Vector4] = []
	for i in range(MAX_LIGHTS):
		if i < lights.size():
			var item: Array = lights[i]
			var vp: Vector2 = _world_to_virtual(item[0] as Vector2)
			pos_rad.append(Vector4(vp.x, vp.y, float(item[1]), float(item[2])))
			cols.append(item[3] as Vector4)
		else:
			pos_rad.append(Vector4.ZERO)
			cols.append(Vector4.ZERO)

	_light_mat.set_shader_parameter("u_light_count", lights.size())
	_light_mat.set_shader_parameter("u_light_pos_rad", pos_rad)
	_light_mat.set_shader_parameter("u_light_col", cols)
