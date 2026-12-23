class_name SchoolClassroomScene
extends Node2D

## Walkable 16-bit wooden woodland Popushkola Classroom ("Школа попушков · Класс")
## (`960x580` room centered cleanly with camera) featuring all 6 canonical teachers,
## sunlit leafy windows with animated sunbeams, pupil desks with inkwells & berry-scrolls,
## side bookshelves, a cozy tea-corner rug, an interactive Chalkboard with 6 comic-reminder
## sketches, and a south wooden exit door back to Попухово.

const ROOM_W: float = 960.0
const ROOM_H: float = 580.0
const MAX_LIGHTS: int = 32

const TEX_PUHTESTAT: Texture2D = preload("res://assets/original/icons/icon_puhtestat.png")
const PATH_SCHOOL_BERET: String = "res://assets/original/icons/icon_school_beret.png"
const TEX_PROP_KETTLE: Texture2D = preload("res://assets/original/interior/prop_hearth_kettle.png")
const TEX_PROP_WREATH: Texture2D = preload("res://assets/original/interior/prop_wall_wreath.png")
const TEX_PROP_FERN: Texture2D = preload("res://assets/original/interior/furn_potted_fern.png")
const TEX_PROP_LAVENDER: Texture2D = preload("res://assets/original/interior/prop_lavender_pots.png")
const TEX_PROP_CHALK_EASEL: Texture2D = preload("res://assets/original/interior/prop_school_chalkboard.png")

const CHALKBOARD_RECT: Rect2 = Rect2(320.0, 32.0, 320.0, 88.0)
const EXIT_DOOR_RECT: Rect2 = Rect2(424.0, 520.0, 112.0, 56.0)
const PLAYER_SPAWN_POS: Vector2 = Vector2(480.0, 480.0)

const TEACHER_LAYOUT: Array[Dictionary] = [
	{
		"id": "chistyushok",
		"pos": Vector2(218.0, 386.0),
		"prop_pos": Vector2(142.0, 384.0),
		"prop_kind": "towel_table",
		"fallback_species": "mint_popuh",
		"facing": 1.0,
		"phase": 0.2,
	},
	{
		"id": "travnichok",
		"pos": Vector2(218.0, 284.0),
		"prop_pos": Vector2(140.0, 282.0),
		"prop_kind": "grass_terrarium",
		"fallback_species": "marsh_popuh",
		"facing": 1.0,
		"phase": 1.4,
	},
	{
		"id": "pirozhochek",
		"pos": Vector2(742.0, 386.0),
		"prop_pos": Vector2(820.0, 384.0),
		"prop_kind": "pie_basket",
		"fallback_species": "solar_popuh",
		"facing": -1.0,
		"phase": 2.5,
	},
	{
		"id": "veterok",
		"pos": Vector2(742.0, 284.0),
		"prop_pos": Vector2(824.0, 276.0),
		"prop_kind": "wind_chime",
		"fallback_species": "blueberry_popuh",
		"facing": -1.0,
		"phase": 3.7,
	},
	{
		"id": "nest_teacher",
		"pos": Vector2(236.0, 186.0),
		"prop_pos": Vector2(154.0, 186.0),
		"prop_kind": "moss_nest",
		"fallback_species": "gnezdyuh",
		"facing": 1.0,
		"phase": 4.9,
	},
	{
		"id": "strict_white_teacher",
		"pos": Vector2(724.0, 186.0),
		"prop_pos": Vector2(806.0, 186.0),
		"prop_kind": "dough_bowl",
		"fallback_species": "snezhik",
		"facing": -1.0,
		"phase": 5.8,
	},
]

const DESK_POSITIONS: Array[Vector2] = [
	Vector2(372.0, 266.0),
	Vector2(372.0, 362.0),
	Vector2(588.0, 266.0),
	Vector2(588.0, 362.0),
]

var return_pos: Vector2 = Vector2(940.0, 520.0)
var player: PlayerPopushok
var _ysort: Node2D
var _cam: Camera2D
var _zoom_level: float = 1.42
var _light_mat: ShaderMaterial
var _clock: float = 0.0
var _ui_locked: bool = false
var _exiting: bool = false

var _room_layer: ClassroomRoomLayer
var _sunbeam_layer: ClassroomSunbeamsLayer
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


class ClassroomRoomLayer extends Node2D:
	var clock: float = 0.0
	var stamped_ids: Dictionary = {}

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), floorf(w), floorf(h)), col)

	func _draw() -> void:
		# 1. Warm dark woodland surround beyond [0..ROOM_W, 0..ROOM_H]
		_px(-520.0, -360.0, ROOM_W + 1040.0, ROOM_H + 720.0, Color("#1A110B"))

		# Outer carved timber shell
		_px(-6.0, -6.0, ROOM_W + 12.0, ROOM_H + 12.0, Color("#2A180E"))
		_px(0.0, 0.0, ROOM_W, ROOM_H, Color("#5A351D"))
		_px(6.0, 6.0, ROOM_W - 12.0, ROOM_H - 12.0, Color("#7D4C29"))

		# 2. North wall (birch plaster + honey-oak wainscoting)
		_px(36.0, 14.0, ROOM_W - 72.0, 114.0, Color("#EAD4AE"))
		_px(36.0, 14.0, ROOM_W - 72.0, 6.0, Color("#6C4022"))
		_px(36.0, 20.0, ROOM_W - 72.0, 3.0, Color("#A96E3D"))
		# Subtle vertical wallpaper timber strips
		for bx in range(56, int(ROOM_W) - 48, 64):
			_px(float(bx), 23.0, 4.0, 64.0, Color("#DFC59A"))
		# Lower wood wainscoting along north wall
		_px(36.0, 86.0, ROOM_W - 72.0, 42.0, Color("#9B6235"))
		_px(36.0, 86.0, ROOM_W - 72.0, 4.0, Color("#C48A50"))
		_px(36.0, 90.0, ROOM_W - 72.0, 2.0, Color("#5A341A"))
		for wx in range(44, int(ROOM_W) - 44, 24):
			_px(float(wx), 92.0, 2.0, 34.0, Color("#7F4C27"))
		_px(36.0, 124.0, ROOM_W - 72.0, 5.0, Color("#563219"))

		# 3. Warm honey-oak wooden plank floorboards
		var floor_x: float = 36.0
		var floor_y: float = 129.0
		var floor_w: float = ROOM_W - 72.0
		var floor_h: float = 407.0
		_px(floor_x, floor_y, floor_w, floor_h, Color("#BE8349"))

		var plank_h: int = 18
		var row_i: int = 0
		var py: int = int(floor_y)
		var plank_palette: Array[Color] = [
			Color("#C98E52"),
			Color("#BE8146"),
			Color("#C4884C"),
			Color("#B77B41"),
		]
		while py < int(floor_y + floor_h):
			var h_cur: int = mini(plank_h, int(floor_y + floor_h) - py)
			var row_col: Color = plank_palette[row_i % plank_palette.size()]
			_px(floor_x, float(py), floor_w, float(h_cur), row_col)
			# Plank top highlight & bottom groove
			_px(floor_x, float(py), floor_w, 1.0, row_col.lightened(0.08))
			_px(floor_x, float(py + h_cur - 1), floor_w, 1.0, Color("#8F5B2D"))
			# Staggered vertical plank joints + tiny nail pegs
			var offset_x: int = (row_i * 53) % 108
			var jx: int = int(floor_x) + 38 + offset_x
			while jx < int(floor_x + floor_w) - 12:
				_px(float(jx), float(py), 2.0, float(h_cur), Color("#8B572A"))
				_px(float(jx - 4), float(py + 4), 2.0, 2.0, Color("#784922"))
				_px(float(jx + 4), float(py + h_cur - 6), 2.0, 2.0, Color("#784922"))
				jx += 108
			# Subtle wood grain streaks
			var gx: int = int(floor_x) + 20 + ((row_i * 37) % 80)
			while gx < int(floor_x + floor_w) - 36:
				_px(float(gx), float(py + 6 + (row_i % 4)), 22.0, 1.0, row_col.darkened(0.07))
				gx += 140
			py += plank_h
			row_i += 1

		# Soft wall-contact ambient occlusion along floor edges
		_px(floor_x, floor_y, floor_w, 6.0, Color(0.24, 0.13, 0.06, 0.24))
		_px(floor_x, floor_y, 7.0, floor_h, Color(0.24, 0.13, 0.06, 0.22))
		_px(floor_x + floor_w - 7.0, floor_y, 7.0, floor_h, Color(0.24, 0.13, 0.06, 0.22))
		_px(floor_x, floor_y + floor_h - 6.0, floor_w, 6.0, Color(0.24, 0.13, 0.06, 0.20))

		# 4. Side wooden walls + corner timber pillars
		_px(10.0, 10.0, 26.0, ROOM_H - 20.0, Color("#6A3F21"))
		_px(32.0, 10.0, 4.0, ROOM_H - 20.0, Color("#4A2A15"))
		_px(ROOM_W - 36.0, 10.0, 26.0, ROOM_H - 20.0, Color("#6A3F21"))
		_px(ROOM_W - 36.0, 10.0, 4.0, ROOM_H - 20.0, Color("#4A2A15"))
		# South timber wall leaving open doorway at [428..532]
		_px(10.0, 536.0, 418.0, 34.0, Color("#6A3F21"))
		_px(532.0, 536.0, 418.0, 34.0, Color("#6A3F21"))
		_px(36.0, 534.0, 392.0, 4.0, Color("#4A2A15"))
		_px(532.0, 534.0, 392.0, 4.0, Color("#4A2A15"))

		# 5. Four sunlit leafy windows on the north wall
		for wx_c: float in [116.0, 240.0, 720.0, 844.0]:
			_draw_sunlit_window(wx_c, 52.0)

		# 6. Large dark-green wooden Chalkboard centered on north wall + 6 comic sketches
		_draw_chalkboard()

		# 7. Cozy woven mossy rug in the center of the classroom
		_draw_moss_rug(Vector2(480.0, 314.0), 144.0, 82.0)

		# 8. Cozy Tea-Corner Rug (South-West) & Honor-Corner Mat (South-East)
		_draw_tea_corner_rug(Rect2(62.0, 434.0, 160.0, 84.0))
		_draw_honor_corner_mat(Rect2(746.0, 434.0, 152.0, 84.0))

		# 9. Side Wooden Bookshelves (West & East walls)
		_draw_wall_bookshelf(Vector2(44.0, 152.0), true)
		_draw_wall_bookshelf(Vector2(44.0, 316.0), true)
		_draw_wall_bookshelf(Vector2(884.0, 152.0), false)
		_draw_wall_bookshelf(Vector2(884.0, 316.0), false)

		# 10. South wooden exit doorway + welcome mat
		_draw_south_exit_door()

	func _draw_sunlit_window(cx: float, cy: float) -> void:
		var x0: float = cx - 34.0
		var y0: float = cy - 28.0
		var w: float = 68.0
		var h: float = 56.0
		# Drop shadow
		_px(x0 + 2.0, y0 + 3.0, w, h + 4.0, Color(0.24, 0.14, 0.06, 0.25))
		# Wooden outer frame
		_px(x0 - 4.0, y0 - 4.0, w + 8.0, h + 8.0, Color("#523018"))
		_px(x0 - 2.0, y0 - 2.0, w + 4.0, h + 4.0, Color("#8E572E"))
		# Sky panes (warm daylight or starry twilight at night)
		var is_night: bool = TimeSystem.is_night()
		var sky_top: Color = Color("#2C3E6E") if is_night else Color("#8DD6F4")
		var sky_bot: Color = Color("#4B5B8C") if is_night else Color("#D4F0C8")
		_px(x0, y0, w, h * 0.55, sky_top)
		_px(x0, y0 + h * 0.55, w, h * 0.45, sky_bot)
		# Swaying leafy woodland boughs visible outside
		var sway: float = roundf(sin(clock * 1.4 + cx * 0.03) * 2.0)
		var leaf_dk: Color = Color("#2F5A38") if is_night else Color("#4C8E47")
		var leaf_lt: Color = Color("#46784C") if is_night else Color("#78BC5D")
		_px(x0 + 4.0 + sway, y0 + 4.0, 22.0, 14.0, leaf_dk)
		_px(x0 + 8.0 + sway, y0 + 6.0, 16.0, 9.0, leaf_lt)
		_px(x0 + 40.0 - sway, y0 + 6.0, 24.0, 16.0, leaf_dk)
		_px(x0 + 44.0 - sway, y0 + 8.0, 16.0, 10.0, leaf_lt)
		_px(x0 + 18.0 + sway, y0 + 34.0, 32.0, 16.0, leaf_dk)
		_px(x0 + 22.0 + sway, y0 + 36.0, 22.0, 10.0, leaf_lt)
		# Warm window sparkle / moonbeam
		if is_night:
			_px(x0 + 26.0, y0 + 14.0, 4.0, 4.0, Color("#FFF4B8"))
			_px(x0 + 14.0, y0 + 24.0, 2.0, 2.0, Color("#DCEBFF"))
		else:
			_px(x0 + 10.0, y0 + 10.0, 10.0, 4.0, Color(1.0, 0.99, 0.88, 0.55))
			_px(x0 + 44.0, y0 + 28.0, 12.0, 4.0, Color(1.0, 0.99, 0.88, 0.45))
		# Wooden cross mullions
		_px(cx - 2.0, y0, 4.0, h, Color("#7D4B26"))
		_px(x0, cy - 2.0, w, 4.0, Color("#7D4B26"))
		_px(cx - 1.0, y0, 2.0, h, Color("#A96F40"))
		_px(x0, cy - 1.0, w, 2.0, Color("#A96F40"))
		# Window sill + tiny blooming flower pot
		_px(x0 - 6.0, y0 + h + 2.0, w + 12.0, 6.0, Color("#683D1F"))
		_px(x0 - 5.0, y0 + h + 2.0, w + 10.0, 3.0, Color("#B47944"))
		_px(cx - 6.0, y0 + h - 4.0, 12.0, 7.0, Color("#B65C38"))
		_px(cx - 4.0, y0 + h - 9.0, 8.0, 5.0, Color("#56964B"))
		_px(cx - 2.0, y0 + h - 11.0, 4.0, 3.0, Color("#F9D85E"))

	func _draw_chalkboard() -> void:
		var r: Rect2 = CHALKBOARD_RECT
		# Shadow on wall
		_px(r.position.x + 4.0, r.position.y + 4.0, r.size.x, r.size.y + 6.0, Color(0.18, 0.10, 0.04, 0.30))
		# Thick carved oak chalkboard frame
		_px(r.position.x - 8.0, r.position.y - 6.0, r.size.x + 16.0, r.size.y + 14.0, Color("#4D2B14"))
		_px(r.position.x - 6.0, r.position.y - 4.0, r.size.x + 12.0, r.size.y + 10.0, Color("#8D582E"))
		_px(r.position.x - 4.0, r.position.y - 2.0, r.size.x + 8.0, r.size.y + 6.0, Color("#B57944"))
		# Dark forest-green slate interior
		_px(r.position.x, r.position.y, r.size.x, r.size.y, Color("#20402D"))
		_px(r.position.x + 2.0, r.position.y + 2.0, r.size.x - 4.0, r.size.y - 4.0, Color("#264B35"))
		# Subtle dusty chalk smudges across slate
		_px(r.position.x + 16.0, r.position.y + 10.0, 92.0, 10.0, Color(0.84, 0.94, 0.86, 0.06))
		_px(r.position.x + 186.0, r.position.y + 52.0, 104.0, 14.0, Color(0.84, 0.94, 0.86, 0.06))

		# Chalk tray + colorful chalk sticks + felt eraser
		var tray_y: float = r.position.y + r.size.y + 2.0
		_px(r.position.x - 10.0, tray_y, r.size.x + 20.0, 8.0, Color("#563218"))
		_px(r.position.x - 8.0, tray_y, r.size.x + 16.0, 4.0, Color("#A86E3E"))
		_px(r.position.x + 22.0, tray_y - 3.0, 14.0, 3.0, Color("#F6F5EA"))
		_px(r.position.x + 42.0, tray_y - 3.0, 12.0, 3.0, Color("#F6DC78"))
		_px(r.position.x + 60.0, tray_y - 3.0, 12.0, 3.0, Color("#A9E8B8"))
		_px(r.position.x + 244.0, tray_y - 5.0, 24.0, 6.0, Color("#7A4926"))
		_px(r.position.x + 246.0, tray_y - 2.0, 20.0, 3.0, Color("#D8C7A8"))

		# 6 tiny chalk comic-reminder sketches (1 per canonical teacher!)
		var sketch_ids: Array[String] = [
			"chistyushok",
			"travnichok",
			"pirozhochek",
			"veterok",
			"nest_teacher",
			"strict_white_teacher",
		]
		var chalk_w: Color = Color(0.95, 0.96, 0.88, 0.88)
		var chalk_g: Color = Color(0.68, 0.95, 0.72, 0.88)
		var chalk_y: Color = Color(0.99, 0.88, 0.46, 0.92)
		var chalk_p: Color = Color(0.98, 0.72, 0.72, 0.86)
		var chalk_b: Color = Color(0.72, 0.90, 1.0, 0.88)

		for i in range(6):
			var sid: String = sketch_ids[i]
			var cell_x: float = r.position.x + 12.0 + float(i) * 50.0
			var cell_y: float = r.position.y + 18.0
			var done: bool = bool(stamped_ids.get(sid, false))
			# Little chalk box border around each comic reminder
			var border_c: Color = Color(0.98, 0.86, 0.40, 0.72) if done else Color(0.84, 0.92, 0.86, 0.28)
			_px(cell_x, cell_y, 44.0, 1.0, border_c)
			_px(cell_x, cell_y + 54.0, 44.0, 1.0, border_c)
			_px(cell_x, cell_y, 1.0, 54.0, border_c)
			_px(cell_x + 43.0, cell_y, 1.0, 54.0, border_c)

			var sx: float = cell_x + 6.0
			var sy: float = cell_y + 10.0
			match sid:
				"chistyushok":
					# Brush + spiky thorn warning!
					_px(sx + 2.0, sy + 10.0, 16.0, 6.0, chalk_y)
					_px(sx + 18.0, sy + 12.0, 10.0, 3.0, chalk_y)
					for bi in range(4):
						_px(sx + 3.0 + float(bi) * 4.0, sy + 16.0, 2.0, 6.0, chalk_w)
					# Prickly burr thorn + tiny X
					_px(sx + 16.0, sy + 26.0, 12.0, 8.0, chalk_p)
					_px(sx + 14.0, sy + 29.0, 16.0, 2.0, chalk_p)
					_px(sx + 21.0, sy + 24.0, 2.0, 12.0, chalk_p)
				"travnichok":
					# Tall waving grass blades + compass clover
					for gi in range(5):
						var gh: float = 16.0 + float((gi * 5) % 9)
						_px(sx + 2.0 + float(gi) * 6.0, sy + 34.0 - gh, 3.0, gh, chalk_g)
						_px(sx + 4.0 + float(gi) * 6.0, sy + 32.0 - gh, 3.0, 4.0, chalk_g)
					# Compass star overhead
					_px(sx + 15.0, sy + 2.0, 2.0, 10.0, chalk_y)
					_px(sx + 11.0, sy + 6.0, 10.0, 2.0, chalk_y)
				"pirozhochek":
					# Steaming pie basket!
					_px(sx + 4.0, sy + 18.0, 24.0, 14.0, chalk_y)
					_px(sx + 6.0, sy + 21.0, 20.0, 2.0, Color("#264B35"))
					_px(sx + 6.0, sy + 26.0, 20.0, 2.0, Color("#264B35"))
					# Pie dome + curly steam
					_px(sx + 7.0, sy + 12.0, 18.0, 6.0, chalk_p)
					_px(sx + 10.0, sy + 4.0, 2.0, 6.0, chalk_w)
					_px(sx + 16.0, sy + 2.0, 2.0, 7.0, chalk_w)
					_px(sx + 22.0, sy + 5.0, 2.0, 5.0, chalk_w)
				"veterok":
					# Wind wing + swirling breeze lines
					_px(sx + 4.0, sy + 14.0, 18.0, 4.0, chalk_b)
					_px(sx + 8.0, sy + 18.0, 18.0, 4.0, chalk_b)
					_px(sx + 12.0, sy + 22.0, 14.0, 4.0, chalk_w)
					_px(sx + 2.0, sy + 6.0, 22.0, 2.0, chalk_w)
					_px(sx + 22.0, sy + 4.0, 4.0, 4.0, chalk_w)
					_px(sx + 4.0, sy + 30.0, 20.0, 2.0, chalk_b)
				"nest_teacher":
					# Braided cozy twig nest + pillows
					_px(sx + 3.0, sy + 22.0, 26.0, 10.0, chalk_y)
					_px(sx + 6.0, sy + 26.0, 20.0, 8.0, chalk_y)
					_px(sx + 7.0, sy + 16.0, 10.0, 7.0, chalk_w)
					_px(sx + 16.0, sy + 17.0, 10.0, 6.0, chalk_p)
					_px(sx + 13.0, sy + 6.0, 6.0, 2.0, chalk_g)
					_px(sx + 15.0, sy + 4.0, 2.0, 6.0, chalk_g)
				"strict_white_teacher":
					# Wooden bowl + giant rising yeast dough cloud + "!"
					_px(sx + 5.0, sy + 24.0, 22.0, 10.0, chalk_y)
					_px(sx + 3.0, sy + 13.0, 26.0, 12.0, chalk_w)
					_px(sx + 7.0, sy + 8.0, 18.0, 8.0, chalk_w)
					_px(sx + 28.0, sy + 4.0, 3.0, 8.0, chalk_p)
					_px(sx + 28.0, sy + 14.0, 3.0, 3.0, chalk_p)

			# Gold chalk checkmark badge at top-right of sketch if stamped!
			if done:
				_px(cell_x + 31.0, cell_y + 3.0, 10.0, 10.0, Color("#E8B93C"))
				_px(cell_x + 33.0, cell_y + 7.0, 2.0, 3.0, Color("#1D3928"))
				_px(cell_x + 35.0, cell_y + 8.0, 2.0, 2.0, Color("#1D3928"))
				_px(cell_x + 37.0, cell_y + 5.0, 2.0, 4.0, Color("#1D3928"))

	func _draw_moss_rug(center: Vector2, rx: float, ry: float) -> void:
		var iry: int = int(ry)
		var sh := Color(0.18, 0.10, 0.04, 0.22)
		var ol := Color("#3D2514")
		var gold := Color("#DFB958")
		var moss_dk := Color("#467244")
		var moss_md := Color("#598B53")
		var moss_lt := Color("#74A868")
		var cream := Color("#F2E2B2")
		for dy in range(-iry, iry + 1):
			var ny: float = float(dy) / maxf(1.0, ry)
			var hw: float = floorf(rx * sqrt(maxf(0.0, 1.0 - ny * ny)))
			if hw < 2.0:
				continue
			var fy: float = center.y + float(dy)
			_px(center.x - hw + 3.0, fy + 3.0, hw * 2.0, 1.0, sh)
			_px(center.x - hw, fy, hw * 2.0, 1.0, ol if absi(dy) >= iry - 2 else gold)
			if absf(float(dy)) <= ry - 4.0 and hw > 6.0:
				_px(center.x - hw + 5.0, fy, (hw - 5.0) * 2.0, 1.0, moss_dk)
			if absf(float(dy)) <= ry - 9.0 and hw > 14.0:
				_px(center.x - hw + 12.0, fy, (hw - 12.0) * 2.0, 1.0, moss_md)
			if absf(float(dy)) <= ry - 20.0 and hw > 32.0:
				_px(center.x - hw + 28.0, fy, (hw - 28.0) * 2.0, 1.0, moss_lt)
		# Woven clover-star medallion in center of mossy rug
		_px(center.x - 16.0, center.y - 8.0, 32.0, 16.0, moss_dk)
		_px(center.x - 12.0, center.y - 5.0, 24.0, 10.0, gold)
		_px(center.x - 6.0, center.y - 3.0, 12.0, 6.0, cream)
		# Corner leaf stitches around rug border
		for i in range(12):
			var a: float = TAU * float(i) / 12.0
			var lx: float = center.x + cos(a) * (rx - 14.0)
			var ly: float = center.y + sin(a) * (ry - 10.0)
			_px(lx - 2.0, ly - 2.0, 4.0, 4.0, cream if i % 2 == 0 else gold)

	func _draw_tea_corner_rug(rect: Rect2) -> void:
		var x: float = rect.position.x
		var y: float = rect.position.y
		var w: float = rect.size.x
		var h: float = rect.size.y
		_px(x + 3.0, y + 3.0, w, h, Color(0.18, 0.10, 0.04, 0.22))
		_px(x, y, w, h, Color("#4D2A1A"))
		_px(x + 3.0, y + 3.0, w - 6.0, h - 6.0, Color("#E7BF62"))
		_px(x + 7.0, y + 7.0, w - 14.0, h - 14.0, Color("#9C484D"))
		_px(x + 13.0, y + 13.0, w - 26.0, h - 26.0, Color("#BA5E5E"))
		# Warm stitched quilt squares
		for qy in range(0, 3):
			for qx in range(0, 5):
				var qc: Color = Color("#C97562") if ((qx + qy) % 2 == 0) else Color("#AE5357")
				_px(x + 18.0 + float(qx) * 25.0, y + 17.0 + float(qy) * 17.0, 22.0, 14.0, qc)
		# Fringe tassels
		for fy in range(int(y) + 6, int(y + h) - 4, 8):
			_px(x - 4.0, float(fy), 4.0, 3.0, Color("#F2DFA8"))
			_px(x + w, float(fy), 4.0, 3.0, Color("#F2DFA8"))
		# Cozy round berry cushions beside tea mat
		_px(x + 22.0, y + 48.0, 24.0, 16.0, Color("#56321D"))
		_px(x + 24.0, y + 50.0, 20.0, 12.0, Color("#DF9658"))
		_px(x + 28.0, y + 52.0, 12.0, 6.0, Color("#F5C37E"))
		_px(x + 114.0, y + 50.0, 24.0, 16.0, Color("#56321D"))
		_px(x + 116.0, y + 52.0, 20.0, 12.0, Color("#73A876"))
		_px(x + 120.0, y + 54.0, 12.0, 6.0, Color("#A4D49D"))

	func _draw_honor_corner_mat(rect: Rect2) -> void:
		var x: float = rect.position.x
		var y: float = rect.position.y
		var w: float = rect.size.x
		var h: float = rect.size.y
		_px(x + 3.0, y + 3.0, w, h, Color(0.18, 0.10, 0.04, 0.22))
		_px(x, y, w, h, Color("#3E2818"))
		_px(x + 3.0, y + 3.0, w - 6.0, h - 6.0, Color("#E4BC56"))
		_px(x + 7.0, y + 7.0, w - 14.0, h - 14.0, Color("#385874"))
		_px(x + 13.0, y + 13.0, w - 26.0, h - 26.0, Color("#496D8E"))
		_px(x + w * 0.5 - 10.0, y + h * 0.5 - 6.0, 20.0, 12.0, Color("#E9C665"))

	func _draw_wall_bookshelf(pos: Vector2, is_left: bool) -> void:
		var x: float = pos.x
		var y: float = pos.y
		var w: float = 32.0
		var h: float = 124.0
		_px(x + (3.0 if is_left else -3.0), y + 4.0, w, h, Color(0.16, 0.09, 0.04, 0.26))
		_px(x, y, w, h, Color("#4A2914"))
		_px(x + 2.0, y + 2.0, w - 4.0, h - 4.0, Color("#7C4B28"))
		var book_cols: Array[Color] = [
			Color("#C94E4E"), Color("#4B8B5C"), Color("#4E73A8"),
			Color("#D9A844"), Color("#8F5B9E"), Color("#D47A42"),
		]
		for shelf_i in range(4):
			var sy: float = y + 8.0 + float(shelf_i) * 28.0
			_px(x + 4.0, sy, w - 8.0, 22.0, Color("#3D2210"))
			# Colorful books tucked into each cubby
			for bi in range(4):
				var bc: Color = book_cols[(shelf_i * 3 + bi) % book_cols.size()]
				var bh: float = 15.0 + float((bi + shelf_i) % 3) * 2.0
				_px(x + 5.0 + float(bi) * 6.0, sy + (22.0 - bh), 5.0, bh, bc)
				_px(x + 6.0 + float(bi) * 6.0, sy + (22.0 - bh) + 2.0, 3.0, 2.0, Color("#F8E8B0"))
			_px(x + 2.0, sy + 22.0, w - 4.0, 4.0, Color("#A46A3B"))

	func _draw_south_exit_door() -> void:
		var r: Rect2 = EXIT_DOOR_RECT
		# Welcome mat on floor just north of doorway
		_px(r.position.x + 8.0, r.position.y - 24.0, r.size.x - 16.0, 24.0, Color("#563218"))
		_px(r.position.x + 11.0, r.position.y - 21.0, r.size.x - 22.0, 18.0, Color("#D8A85A"))
		_px(r.position.x + 15.0, r.position.y - 17.0, r.size.x - 30.0, 10.0, Color("#759C58"))
		# Warm sunlight strip coming from outside under the threshold
		_px(r.position.x + 6.0, r.position.y + 4.0, r.size.x - 12.0, 10.0, Color(0.98, 0.92, 0.64, 0.42))
		# Doorway wooden posts & double oak doors
		_px(r.position.x - 6.0, r.position.y + 8.0, 10.0, 44.0, Color("#4D2B14"))
		_px(r.position.x + r.size.x - 4.0, r.position.y + 8.0, 10.0, 44.0, Color("#4D2B14"))
		_px(r.position.x + 4.0, r.position.y + 12.0, r.size.x - 8.0, 38.0, Color("#6D4020"))
		_px(r.position.x + 8.0, r.position.y + 16.0, (r.size.x - 20.0) * 0.5, 30.0, Color("#996133"))
		_px(r.position.x + r.size.x * 0.5 + 2.0, r.position.y + 16.0, (r.size.x - 20.0) * 0.5, 30.0, Color("#996133"))
		# Brass door handles
		_px(r.position.x + r.size.x * 0.5 - 8.0, r.position.y + 28.0, 4.0, 6.0, Color("#F2CA52"))
		_px(r.position.x + r.size.x * 0.5 + 4.0, r.position.y + 28.0, 4.0, 6.0, Color("#F2CA52"))


class ClassroomSunbeamsLayer extends Node2D:
	var clock: float = 0.0

	func _draw() -> void:
		var is_night: bool = TimeSystem.is_night()
		var base_col: Color = Color(0.68, 0.80, 1.0, 0.07) if is_night else Color(1.0, 0.95, 0.68, 0.13)
		for i in range(4):
			var wx: float = [116.0, 240.0, 720.0, 844.0][i]
			var sway: float = sin(clock * 0.85 + float(i) * 1.4) * 8.0
			var pulse: float = 0.82 + 0.18 * sin(clock * 1.3 + float(i) * 2.1)
			var col: Color = base_col
			col.a *= pulse
			var tilt: float = 34.0 if i < 2 else -34.0
			var quad := PackedVector2Array([
				Vector2(wx - 28.0, 82.0),
				Vector2(wx + 28.0, 82.0),
				Vector2(wx + tilt + 54.0 + sway, 244.0),
				Vector2(wx + tilt - 46.0 + sway, 244.0),
			])
			draw_colored_polygon(quad, col)
		# Floating golden sunlit dust motes
		for m in range(14):
			var mx: float = 90.0 + fmod(float(m) * 67.3 + clock * (4.0 + float(m % 3) * 2.0), ROOM_W - 180.0)
			var my: float = 128.0 + float((m * 43) % 280) + sin(clock * 1.6 + float(m)) * 6.0
			var a: float = (0.28 + 0.25 * sin(clock * 2.2 + float(m) * 1.7)) * (0.6 if is_night else 1.0)
			var mc: Color = Color(1.0, 0.95, 0.66, a)
			draw_rect(Rect2(floorf(mx), floorf(my), 2.0, 2.0), mc)


class PupilDeskProp extends StaticBody2D:
	var scroll_variant: int = 0

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(72.0, 28.0)
		col.shape = shape
		col.position = Vector2(0.0, -8.0)
		add_child(col)

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), floorf(w), floorf(h)), col)

	func _draw() -> void:
		# Soft ground drop shadow
		_px(-38.0, -2.0, 78.0, 14.0, Color(0.18, 0.10, 0.04, 0.24))
		# Wooden bench behind/below desk
		_px(-26.0, 4.0, 52.0, 10.0, Color("#4D2B14"))
		_px(-24.0, 5.0, 48.0, 7.0, Color("#A46B3C"))
		_px(-22.0, 6.0, 44.0, 3.0, Color("#C48A52"))
		# Desk legs
		_px(-32.0, -8.0, 8.0, 16.0, Color("#5A341A"))
		_px(24.0, -8.0, 8.0, 16.0, Color("#5A341A"))
		# Desk front modesty panel
		_px(-26.0, -10.0, 52.0, 12.0, Color("#7D4B26"))
		# Sloped honey-oak tabletop
		_px(-38.0, -26.0, 76.0, 20.0, Color("#4A2914"))
		_px(-36.0, -24.0, 72.0, 16.0, Color("#B97E46"))
		_px(-34.0, -23.0, 68.0, 5.0, Color("#D49B5F"))
		# Berry-scroll unrolled on tabletop
		_px(-22.0, -22.0, 28.0, 12.0, Color("#8E6B42"))
		_px(-20.0, -21.0, 24.0, 10.0, Color("#FAF0D2"))
		var berry_c: Color = Color("#D64B58") if (scroll_variant % 2 == 0) else Color("#4C7FD4")
		_px(-17.0, -19.0, 4.0, 4.0, berry_c)
		_px(-11.0, -18.0, 12.0, 2.0, Color("#6A4B34"))
		_px(-17.0, -14.0, 18.0, 1.0, Color("#8A684A"))
		# Tiny inkwell & white feather quill
		_px(16.0, -21.0, 8.0, 8.0, Color("#263A5E"))
		_px(18.0, -20.0, 4.0, 5.0, Color("#4870A8"))
		_px(21.0, -30.0, 3.0, 10.0, Color("#FFF9E8"))
		_px(23.0, -33.0, 4.0, 5.0, Color("#E6DFC8"))


class TeacherStationProp extends StaticBody2D:
	var prop_kind: String = "towel_table"
	var clock: float = 0.0
	var _particles: CPUParticles2D

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(44.0, 22.0)
		col.shape = shape
		col.position = Vector2(0.0, -6.0)
		add_child(col)

		if prop_kind == "pie_basket":
			_particles = CPUParticles2D.new()
			_particles.position = Vector2(0.0, -24.0)
			_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			_particles.emission_rect_extents = Vector2(10.0, 2.0)
			_particles.amount = 7
			_particles.lifetime = 1.4
			_particles.gravity = Vector2(0.0, -14.0)
			_particles.initial_velocity_min = 2.0
			_particles.initial_velocity_max = 6.0
			_particles.scale_amount_min = 1.6
			_particles.scale_amount_max = 2.6
			_particles.color = Color(1.0, 0.96, 0.86, 0.68)
			add_child(_particles)
		elif prop_kind == "towel_table":
			_particles = CPUParticles2D.new()
			_particles.position = Vector2(6.0, -22.0)
			_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
			_particles.emission_sphere_radius = 10.0
			_particles.amount = 4
			_particles.lifetime = 1.6
			_particles.gravity = Vector2(0.0, -8.0)
			_particles.scale_amount_min = 1.2
			_particles.scale_amount_max = 2.0
			_particles.color = Color(0.76, 0.96, 1.0, 0.72)
			add_child(_particles)
		elif prop_kind == "wind_chime":
			_particles = CPUParticles2D.new()
			_particles.position = Vector2(-6.0, -28.0)
			_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			_particles.emission_rect_extents = Vector2(4.0, 10.0)
			_particles.amount = 5
			_particles.lifetime = 1.7
			_particles.gravity = Vector2(-12.0, -2.0)
			_particles.scale_amount_min = 1.2
			_particles.scale_amount_max = 2.0
			_particles.color = Color(0.82, 0.94, 1.0, 0.72)
			add_child(_particles)

	func _process(delta: float) -> void:
		clock += delta
		if prop_kind == "dough_bowl" or prop_kind == "grass_terrarium" or prop_kind == "wind_chime":
			queue_redraw()

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), floorf(w), floorf(h)), col)

	func _draw() -> void:
		# Shadow
		_px(-24.0, -2.0, 48.0, 10.0, Color(0.18, 0.10, 0.04, 0.24))
		# Wooden stand / small table base
		_px(-22.0, -18.0, 44.0, 22.0, Color("#4D2B14"))
		_px(-20.0, -16.0, 40.0, 18.0, Color("#8F5A2E"))
		_px(-18.0, -15.0, 36.0, 5.0, Color("#BC824A"))
		match prop_kind:
			"towel_table":
				# Folded striped mint/blue towels + wooden brush + chalk stick
				_px(-16.0, -26.0, 18.0, 10.0, Color("#447AA8"))
				_px(-16.0, -23.0, 18.0, 2.0, Color("#F4F8FC"))
				_px(-16.0, -19.0, 18.0, 2.0, Color("#F4F8FC"))
				_px(4.0, -23.0, 12.0, 5.0, Color("#C98F50"))
				_px(5.0, -18.0, 10.0, 3.0, Color("#F8EED2"))
				_px(-6.0, -30.0, 10.0, 4.0, Color("#9AE6CC"))
			"grass_terrarium":
				# Potted tall-grass glass terrarium
				_px(-15.0, -40.0, 30.0, 26.0, Color("#4D321C"))
				_px(-13.0, -38.0, 26.0, 22.0, Color(0.76, 0.94, 0.96, 0.55))
				_px(-13.0, -21.0, 26.0, 5.0, Color("#6E4826"))
				var sway: float = roundf(sin(clock * 2.2) * 2.0)
				for gi in range(5):
					var gx: float = -10.0 + float(gi) * 5.0
					var gh: float = 11.0 + float((gi * 3) % 6)
					_px(gx, -21.0 - gh, 3.0, gh, Color("#3E8B44") if gi % 2 == 0 else Color("#66B85C"))
					_px(gx + sway, -22.0 - gh, 3.0, 4.0, Color("#89D46E"))
				_px(4.0, -25.0, 5.0, 4.0, Color("#E45D5D"))
			"pie_basket":
				# Wicker basket filled with golden steaming berry pies
				_px(-16.0, -26.0, 32.0, 14.0, Color("#7A491E"))
				_px(-14.0, -24.0, 28.0, 10.0, Color("#C48742"))
				_px(-14.0, -20.0, 28.0, 2.0, Color("#8E5924"))
				_px(-11.0, -32.0, 22.0, 8.0, Color("#E3A64C"))
				_px(-8.0, -34.0, 16.0, 4.0, Color("#F4C46B"))
				_px(-5.0, -31.0, 4.0, 3.0, Color("#C93D52"))
				_px(2.0, -30.0, 4.0, 3.0, Color("#C93D52"))
			"wind_chime":
				# Breezy stand with fluttering sky-blue ribbons & golden chime bells
				_px(-2.0, -48.0, 4.0, 34.0, Color("#7B4B24"))
				_px(-14.0, -46.0, 28.0, 4.0, Color("#A96E3C"))
				var sway: float = roundf(sin(clock * 3.4) * 3.0)
				for ci in range(3):
					var cx: float = -10.0 + float(ci) * 10.0
					_px(cx + sway * 0.5, -42.0, 2.0, 14.0, Color("#E8C864"))
					_px(cx - 2.0 + sway, -28.0, 6.0, 8.0, Color("#7CC4F2") if ci % 2 == 0 else Color("#F6E6A4"))
			"moss_nest":
				# Braided twig nest with soft fluffy cushions
				_px(-16.0, -26.0, 32.0, 12.0, Color("#6C4220"))
				_px(-14.0, -24.0, 28.0, 8.0, Color("#9C6635"))
				_px(-11.0, -28.0, 22.0, 7.0, Color("#5D9452"))
				_px(-8.0, -31.0, 9.0, 6.0, Color("#F8E6C0"))
				_px(1.0, -30.0, 9.0, 5.0, Color("#EBA6B4"))
				_px(10.0, -34.0, 3.0, 8.0, Color("#A480D4"))
			"dough_bowl":
				# Wooden bowl with breathing, rising fluffy yeast dough!
				var puff: float = roundf((0.5 + 0.5 * sin(clock * 2.1)) * 5.0)
				_px(-15.0, -24.0, 30.0, 12.0, Color("#6E3E1D"))
				_px(-13.0, -22.0, 26.0, 8.0, Color("#9F6232"))
				_px(-14.0 - puff * 0.3, -32.0 - puff, 28.0 + puff * 0.6, 12.0 + puff, Color("#FFF4D8"))
				_px(-10.0, -35.0 - puff, 20.0, 6.0, Color("#FFFBF0"))
				_px(-18.0, -18.0, 5.0, 3.0, Color("#FFF8E8"))
				_px(13.0, -18.0, 5.0, 3.0, Color("#FFF8E8"))


class TeacherStampBadge extends Node2D:
	var is_stamped: bool = false
	var clock: float = 0.0
	var _lbl: Label

	func _ready() -> void:
		_lbl = PopuhovoTheme.make_label("★", 12, Color("#3B210B"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
		_lbl.position = Vector2(-10.0, -10.0)
		_lbl.custom_minimum_size = Vector2(20.0, 20.0)
		_lbl.size = Vector2(20.0, 20.0)
		_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_lbl)
		set_stamped(is_stamped)

	func set_stamped(done: bool) -> void:
		is_stamped = done
		if _lbl != null:
			_lbl.text = "✓" if done else "★"
			_lbl.add_theme_color_override("font_color", Color("#FFFBF0") if done else Color("#3E2109"))
		queue_redraw()

	func _process(delta: float) -> void:
		clock += delta
		position.y = -52.0 + sin(clock * 2.8) * 2.2
		queue_redraw()

	func _draw() -> void:
		var pulse: float = 0.5 + 0.5 * sin(clock * 3.4)
		var ring_col: Color = Color(0.32, 0.88, 0.52, 0.25 + 0.16 * pulse) if is_stamped else Color(1.0, 0.88, 0.36, 0.24 + 0.16 * pulse)
		draw_circle(Vector2.ZERO, 12.5, ring_col)
		draw_circle(Vector2.ZERO, 9.5, Color("#3B220E"))
		draw_circle(Vector2.ZERO, 8.2, Color("#2D8C4E") if is_stamped else Color("#F4C444"))
		draw_arc(Vector2.ZERO, 8.2, 0.0, TAU, 16, Color("#FFEFA8"), 1.2)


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
		sprite_path = str(t_data.get("sprite_path", "res://assets/original/popushki/teacher_%s.png" % teacher_id))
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
			_sprite.scale = Vector2(0.78, 0.78)
			_sprite.position = Vector2(0.0, -22.0)
			_sprite.flip_h = base_facing < 0.0
			_visual_root.add_child(_sprite)
		else:
			_fallback_visual = PopushokVisual.new()
			_fallback_visual.species_id = fallback_species
			_fallback_visual.scale = Vector2(1.25, 1.25)
			_fallback_visual.set_facing(base_facing)
			_visual_root.add_child(_fallback_visual)

		# Floating golden ★ / emerald ✓ stamp badge above head
		_badge = TeacherStampBadge.new()
		_badge.position = Vector2(0.0, -52.0)
		_badge.clock = bob_phase
		_badge.z_index = 6
		add_child(_badge)

		# Crisp LINEAR Cyrillic nameplate below teacher's feet
		_nameplate_panel = PanelContainer.new()
		_nameplate_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_nameplate_panel.z_index = 4
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.18, 0.11, 0.06, 0.84)
		sb.border_color = Color(0.84, 0.66, 0.34, 0.88)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(4)
		sb.content_margin_left = 6
		sb.content_margin_right = 6
		sb.content_margin_top = 2
		sb.content_margin_bottom = 2
		_nameplate_panel.add_theme_stylebox_override("panel", sb)

		var short_name: String = _make_short_name(teacher_name)
		_nameplate_lbl = PopuhovoTheme.make_label(short_name, 11, Color("#FFF7E4"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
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
		shape.radius = 34.0
		col.shape = shape
		col.position = Vector2(0.0, -8.0)
		area.add_child(col)
		add_child(area)

		refresh_stamp()

	func _make_short_name(full_name: String) -> String:
		var cleaned: String = full_name.replace("Учитель ", "").replace("Наставник ", "")
		return cleaned if not cleaned.is_empty() else full_name

	func _center_nameplate() -> void:
		if _nameplate_panel != null and is_instance_valid(_nameplate_panel):
			var sz: Vector2 = _nameplate_panel.get_combined_minimum_size()
			_nameplate_panel.size = sz
			_nameplate_panel.position = Vector2(-sz.x * 0.5, 6.0)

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
			_visual_root.position.y = breath * 1.4
			_visual_root.scale = Vector2(1.0 - breath * 0.02, 1.0 + breath * 0.025)
		if owner_scene != null and owner_scene.player != null and is_instance_valid(owner_scene.player):
			var dx: float = owner_scene.player.global_position.x - global_position.x
			var dist_sq: float = owner_scene.player.global_position.distance_squared_to(global_position)
			if dist_sq < 96.0 * 96.0 and absf(dx) > 6.0:
				_set_facing(dx)
			elif dist_sq > 130.0 * 130.0:
				_set_facing(base_facing)

	func _set_facing(dx: float) -> void:
		if _sprite != null:
			_sprite.flip_h = dx < 0.0
		elif _fallback_visual != null:
			_fallback_visual.set_facing(dx)

	func _draw() -> void:
		# Soft oval drop shadow beneath teacher
		var col := Color(0.18, 0.10, 0.04, 0.28)
		var rx: float = 18.0
		var ry: float = 6.0
		for dy in range(-int(ry), int(ry) + 1):
			var hw: float = floorf(rx * sqrt(maxf(0.0, 1.0 - pow(float(dy) / ry, 2.0))))
			if hw >= 1.0:
				draw_rect(Rect2(-hw, float(dy) - 1.0, hw * 2.0, 1.0), col)

	func hit_test_world(world_pos: Vector2) -> bool:
		var local_p: Vector2 = world_pos - global_position
		return Rect2(-28.0, -54.0, 56.0, 62.0).has_point(local_p)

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
			owner_scene._spawn_sparkle_burst(global_position + Vector2(0.0, -28.0), Color(1.0, 0.90, 0.48, 0.95))
		EventBus.school_lesson_requested.emit(teacher_id)


class ChalkboardInteractable extends Node2D:
	var owner_scene: SchoolClassroomScene

	func _ready() -> void:
		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(210.0, 44.0)
		col.shape = shape
		area.add_child(col)
		add_child(area)

	func get_prompt() -> String:
		var count: int = FluffSystem.get_school_stamp_count()
		return "[E] Доска Почёта и Пухтестат (%d / 6) ★" % count

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("study", 0.7, global_position + Vector2(0.0, -32.0))
		AudioSystem.play_page_turn()
		if owner_scene != null:
			owner_scene._spawn_sparkle_burst(Vector2(480.0, 96.0), Color(0.84, 0.98, 0.76, 0.95))
		EventBus.school_lesson_requested.emit("")


class ClassroomExitInteractable extends Node2D:
	var owner_scene: SchoolClassroomScene

	func _ready() -> void:
		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(96.0, 42.0)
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

	_room_layer = ClassroomRoomLayer.new()
	_room_layer.name = "ClassroomRoomLayer"
	_room_layer.z_index = -20
	add_child(_room_layer)

	_ysort = Node2D.new()
	_ysort.name = "ClassroomYSort"
	_ysort.y_sort_enabled = true
	add_child(_ysort)

	_sunbeam_layer = ClassroomSunbeamsLayer.new()
	_sunbeam_layer.name = "ClassroomSunbeams"
	_sunbeam_layer.z_index = 12
	add_child(_sunbeam_layer)

	_build_room_bounds()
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
	if EventBus.ui_modal_changed.is_connected(_on_modal_changed):
		EventBus.ui_modal_changed.disconnect(_on_modal_changed)
	if EventBus.zoom_delta_requested.is_connected(_on_zoom_delta):
		EventBus.zoom_delta_requested.disconnect(_on_zoom_delta)
	if EventBus.school_stamp_earned.is_connected(_on_school_stamp_earned):
		EventBus.school_stamp_earned.disconnect(_on_school_stamp_earned)
	if EventBus.game_loaded.is_connected(_on_game_loaded):
		EventBus.game_loaded.disconnect(_on_game_loaded)


func _build_room_bounds() -> void:
	# Outer perimeter walls on layer 9 (bits 1 + 8) keep both walking and flying inside the classroom.
	var bounds := StaticBody2D.new()
	bounds.name = "ClassroomOuterBounds"
	bounds.collision_layer = 9
	bounds.collision_mask = 0
	add_child(bounds)

	var wall_rects: Array[Rect2] = [
		Rect2(0.0, 0.0, ROOM_W, 134.0),         # North wall & chalkboard
		Rect2(0.0, 128.0, 76.0, ROOM_H - 128.0), # West wall & west bookshelves
		Rect2(ROOM_W - 76.0, 128.0, 76.0, ROOM_H - 128.0), # East wall & east bookshelves
		Rect2(0.0, 532.0, ROOM_W, 48.0),        # South wall & doorway threshold
	]
	for r: Rect2 in wall_rects:
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = r.size
		col.shape = sh
		col.position = r.position + r.size * 0.5
		bounds.add_child(col)


func _build_banner_and_signs() -> void:
	# Gold «Школа попушков · Пухтестат» banner centered over the Chalkboard
	var banner := PanelContainer.new()
	banner.name = "SchoolGoldBanner"
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.z_index = -5
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#5A3317")
	sb.border_color = Color("#F2C954")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(5)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	banner.add_theme_stylebox_override("panel", sb)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 8)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.add_child(hbox)

	var ico := TextureRect.new()
	ico.texture = TEX_PUHTESTAT
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.custom_minimum_size = Vector2(18.0, 18.0)
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(ico)

	var title_lbl := PopuhovoTheme.make_label("Школа попушков · Пухтестат", 14, Color("#FFF3C8"), HORIZONTAL_ALIGNMENT_CENTER, true, false)
	title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(title_lbl)

	_banner_stamp_lbl = PopuhovoTheme.make_label("★ 0/6", 13, Color("#F9D85E"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_banner_stamp_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(_banner_stamp_lbl)

	add_child(banner)
	var bsz: Vector2 = banner.get_combined_minimum_size()
	banner.size = bsz
	banner.position = Vector2(ROOM_W * 0.5 - bsz.x * 0.5, 4.0)

	# South Exit Door plaque («Выйти в Попухово [E]»)
	var exit_sign := PanelContainer.new()
	exit_sign.name = "ExitDoorSign"
	exit_sign.mouse_filter = Control.MOUSE_FILTER_IGNORE
	exit_sign.z_index = 14
	var esb := StyleBoxFlat.new()
	esb.bg_color = Color(0.22, 0.13, 0.07, 0.90)
	esb.border_color = Color("#DFB456")
	esb.set_border_width_all(1)
	esb.set_corner_radius_all(4)
	esb.content_margin_left = 10
	esb.content_margin_right = 10
	esb.content_margin_top = 2
	esb.content_margin_bottom = 2
	exit_sign.add_theme_stylebox_override("panel", esb)

	var exit_lbl := PopuhovoTheme.make_label("Выйти в Попухово [E]", 12, Color("#FFF6DF"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	exit_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	exit_sign.add_child(exit_lbl)
	add_child(exit_sign)
	var esz: Vector2 = exit_sign.get_combined_minimum_size()
	exit_sign.size = esz
	exit_sign.position = Vector2(ROOM_W * 0.5 - esz.x * 0.5, 540.0)


func _build_classroom_decor_and_desks() -> void:
	# 4 Wooden pupil desks with inkwells & berry-scrolls
	for i in range(DESK_POSITIONS.size()):
		var desk := PupilDeskProp.new()
		desk.name = "PupilDesk_%d" % i
		desk.scroll_variant = i
		desk.position = DESK_POSITIONS[i]
		_ysort.add_child(desk)

	# Cozy woodland accent sprites on walls & corners (all TEXTURE_FILTER_NEAREST)
	var wall_wreaths: Array[Vector2] = [Vector2(178.0, 56.0), Vector2(782.0, 56.0)]
	for wpos: Vector2 in wall_wreaths:
		var wr := Sprite2D.new()
		wr.texture = TEX_PROP_WREATH
		wr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		wr.scale = Vector2(1.25, 1.25)
		wr.position = wpos
		wr.z_index = -14
		add_child(wr)

	# Tea corner kettle + rising cozy tea steam in SW corner
	var tea_node := Node2D.new()
	tea_node.position = Vector2(142.0, 472.0)
	_ysort.add_child(tea_node)
	var kettle := Sprite2D.new()
	kettle.texture = TEX_PROP_KETTLE
	kettle.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	kettle.scale = Vector2(1.15, 1.15)
	kettle.position = Vector2(0.0, -24.0)
	tea_node.add_child(kettle)
	var tea_steam := CPUParticles2D.new()
	tea_steam.position = Vector2(-6.0, -46.0)
	tea_steam.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	tea_steam.emission_rect_extents = Vector2(6.0, 2.0)
	tea_steam.amount = 6
	tea_steam.lifetime = 1.5
	tea_steam.gravity = Vector2(0.0, -12.0)
	tea_steam.scale_amount_min = 1.5
	tea_steam.scale_amount_max = 2.4
	tea_steam.color = Color(1.0, 0.96, 0.88, 0.65)
	tea_node.add_child(tea_steam)

	# SE Honor-corner mini easel & potted fern
	var easel_node := Node2D.new()
	easel_node.position = Vector2(822.0, 472.0)
	_ysort.add_child(easel_node)
	var easel_spr := Sprite2D.new()
	easel_spr.texture = TEX_PROP_CHALK_EASEL
	easel_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	easel_spr.scale = Vector2(1.35, 1.35)
	easel_spr.position = Vector2(0.0, -26.0)
	easel_node.add_child(easel_spr)

	var beret_tex: Texture2D = load_texture_safe(PATH_SCHOOL_BERET)
	if beret_tex != null:
		_honor_beret_spr = Sprite2D.new()
		_honor_beret_spr.texture = beret_tex
		_honor_beret_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_honor_beret_spr.scale = Vector2(0.62, 0.62)
		_honor_beret_spr.position = Vector2(0.0, -54.0)
		_honor_beret_spr.visible = false
		easel_node.add_child(_honor_beret_spr)

	# Potted ferns & lavender corners
	for fpos: Vector2 in [Vector2(98.0, 148.0), Vector2(862.0, 148.0)]:
		var fn := Node2D.new()
		fn.position = fpos
		_ysort.add_child(fn)
		var fspr := Sprite2D.new()
		fspr.texture = TEX_PROP_FERN
		fspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		fspr.scale = Vector2(1.15, 1.15)
		fspr.position = Vector2(0.0, -20.0)
		fn.add_child(fspr)

	var lav := Node2D.new()
	lav.position = Vector2(288.0, 144.0)
	_ysort.add_child(lav)
	var lspr := Sprite2D.new()
	lspr.texture = TEX_PROP_LAVENDER
	lspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	lspr.scale = Vector2(1.15, 1.15)
	lspr.position = Vector2(0.0, -14.0)
	lav.add_child(lspr)

	var lav2 := Node2D.new()
	lav2.position = Vector2(672.0, 144.0)
	_ysort.add_child(lav2)
	var lspr2 := Sprite2D.new()
	lspr2.texture = TEX_PROP_LAVENDER
	lspr2.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	lspr2.scale = Vector2(1.15, 1.15)
	lspr2.flip_h = true
	lspr2.position = Vector2(0.0, -14.0)
	lav2.add_child(lspr2)


func _spawn_teachers() -> void:
	_teacher_nodes.clear()
	for layout: Dictionary in TEACHER_LAYOUT:
		var tid: String = str(layout.get("id", ""))
		var t_data: Dictionary = DataRegistry.get_school_teacher(tid)

		# Spawn each teacher's thematic classroom prop right next to them
		var prop := TeacherStationProp.new()
		prop.name = "StationProp_%s" % tid
		prop.prop_kind = str(layout.get("prop_kind", "towel_table"))
		prop.position = layout.get("prop_pos", Vector2.ZERO) as Vector2
		_ysort.add_child(prop)
		if prop.prop_kind == "dough_bowl":
			_dough_prop = prop

		# Spawn the teacher NPC
		var t_npc := ClassroomTeacherNpc.new()
		t_npc.setup(t_data, layout, self)
		t_npc.position = layout.get("pos", Vector2(480.0, 300.0)) as Vector2
		_ysort.add_child(t_npc)
		_teacher_nodes[tid] = t_npc


func _spawn_chalkboard_and_exit() -> void:
	_chalkboard_node = ChalkboardInteractable.new()
	_chalkboard_node.name = "SchoolChalkboardInteractable"
	_chalkboard_node.owner_scene = self
	_chalkboard_node.position = Vector2(480.0, 138.0)
	add_child(_chalkboard_node)

	_exit_door_node = ClassroomExitInteractable.new()
	_exit_door_node.name = "ClassroomExitDoor"
	_exit_door_node.owner_scene = self
	_exit_door_node.position = Vector2(480.0, 520.0)
	add_child(_exit_door_node)


func _spawn_player_and_camera() -> void:
	player = PlayerPopushok.new()
	player.name = "ClassroomPlayerPopushok"
	player.indoor_mode = false  # Player can walk AND fly freely around desks inside the spacious hall!
	player.position = PLAYER_SPAWN_POS
	_ysort.add_child(player)

	_cam = Camera2D.new()
	_cam.name = "ClassroomCamera"
	_cam.position = Vector2(ROOM_W * 0.5, ROOM_H * 0.5)
	_cam.position_smoothing_enabled = false
	_cam.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	add_child(_cam)
	_cam.make_current()
	_apply_zoom(_zoom_level)
	_update_camera_position(1.0)


func _apply_zoom(target_zoom: float) -> void:
	if _cam == null:
		return
	var vp_size: Vector2 = get_viewport_rect().size
	var fit_z: float = 1.18
	if vp_size.x > 0.0 and vp_size.y > 0.0:
		fit_z = clampf(minf(vp_size.x / (ROOM_W + 24.0), vp_size.y / (ROOM_H + 24.0)), 1.0, 1.65)
	_zoom_level = clampf(target_zoom, fit_z, 2.8)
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
		cx = clampf(target.x, half_w - 8.0, ROOM_W - half_w + 8.0)

	var cy: float = ROOM_H * 0.5
	if half_h < ROOM_H * 0.5:
		cy = clampf(target.y, half_h - 8.0, ROOM_H - half_h + 8.0)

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

	if _room_layer != null:
		_room_layer.stamped_ids = FluffSystem.school_stamps.duplicate()
		_room_layer.queue_redraw()

	var count: int = FluffSystem.get_school_stamp_count()
	var total: int = maxi(6, DataRegistry.school_teachers.size())
	if _honor_beret_spr != null:
		_honor_beret_spr.visible = (count >= total)
	if _banner_stamp_lbl != null:
		if count >= total:
			_banner_stamp_lbl.text = "✓ %d/%d ★" % [count, total]
			_banner_stamp_lbl.add_theme_color_override("font_color", Color("#98F5A8"))
		else:
			_banner_stamp_lbl.text = "★ %d/%d" % [count, total]
			_banner_stamp_lbl.add_theme_color_override("font_color", Color("#F9D85E"))


func _on_school_stamp_earned(teacher_id: String) -> void:
	refresh_teacher_stamps()
	var npc_v: Variant = _teacher_nodes.get(teacher_id, null)
	if npc_v is ClassroomTeacherNpc and is_instance_valid(npc_v as ClassroomTeacherNpc):
		var t_pos: Vector2 = (npc_v as ClassroomTeacherNpc).global_position
		_spawn_sparkle_burst(t_pos + Vector2(0.0, -48.0), Color(0.56, 0.98, 0.68, 0.96))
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
	# 1. Click directly on any of the 6 teachers
	for tid_v in _teacher_nodes.keys():
		var tid: String = str(tid_v)
		var npc_v: Variant = _teacher_nodes.get(tid, null)
		if npc_v is ClassroomTeacherNpc and is_instance_valid(npc_v as ClassroomTeacherNpc):
			var npc: ClassroomTeacherNpc = npc_v as ClassroomTeacherNpc
			if npc.hit_test_world(world_pos):
				npc.interact(player)
				return true

	# 2. Click on the North Chalkboard
	var board_hit := CHALKBOARD_RECT.grow(10.0)
	if board_hit.has_point(world_pos):
		if _chalkboard_node != null:
			_chalkboard_node.interact(player)
		return true

	# 3. Click on the South Exit Door
	var door_hit := EXIT_DOOR_RECT.grow(10.0)
	if door_hit.has_point(world_pos):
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
	p.initial_velocity_min = 14.0
	p.initial_velocity_max = 36.0
	p.gravity = Vector2(0.0, 14.0)
	p.scale_amount_min = 1.8
	p.scale_amount_max = 3.0
	p.color = col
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
	if _room_layer != null:
		_room_layer.clock = _clock
		_room_layer.queue_redraw()
	if _sunbeam_layer != null:
		_sunbeam_layer.clock = _clock
		_sunbeam_layer.queue_redraw()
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

	var flick: float = 0.94 + 0.06 * sin(_clock * 4.0)
	var win_col := Vector4(0.74, 0.86, 1.0, 1.0) if is_night else Vector4(1.0, 0.96, 0.78, 1.0)
	var lights: Array[Array] = [
		[Vector2(116.0, 108.0), 140.0, 0.88, win_col],
		[Vector2(240.0, 108.0), 140.0, 0.88, win_col],
		[Vector2(720.0, 108.0), 140.0, 0.88, win_col],
		[Vector2(844.0, 108.0), 140.0, 0.88, win_col],
		[Vector2(480.0, 104.0), 190.0, 0.92 * flick, Vector4(1.0, 0.90, 0.64, 1.0)],
		[Vector2(480.0, 314.0), 230.0, 0.78, Vector4(1.0, 0.92, 0.70, 1.0)],
		[Vector2(142.0, 456.0), 130.0, 0.88 * flick, Vector4(1.0, 0.80, 0.44, 1.0)],
		[Vector2(822.0, 456.0), 130.0, 0.86 * flick, Vector4(1.0, 0.84, 0.48, 1.0)],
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
