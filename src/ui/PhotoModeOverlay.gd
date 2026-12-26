class_name PhotoModeOverlay
extends Control

## Photo Mode 2.0 Overlay ([P]) with carved & seasonal 16-bit frames,
## 360° Pose Turntable, expressive poses, painterly lighting filters,
## 16-bit pixel sticker stamps, Camera2D zoom, panel hide toggle ([H]),
## and live WebGL2/desktop viewport snapshot caching into FluffSystem.

const FRAME_TEX_OAK: Texture2D = preload("res://assets/original/ui/photo_frame_oak.png")
const FRAME_TEX_CASTLE: Texture2D = preload("res://assets/original/ui/photo_frame_castle.png")
const FRAME_TEX_RAINBOW: Texture2D = preload("res://assets/original/ui/photo_frame_rainbow.png")
const FRAME_TEX_STARFALL: Texture2D = preload("res://assets/original/ui/photo_frame_starfall.png")

const ICON_CAMERA_PATH := "res://assets/original/ui/icon_hud_camera.png"

const STICKER_TEX_CROWN: Texture2D = preload("res://assets/original/ui/photo_sticker_crown.png")
const STICKER_TEX_HEART: Texture2D = preload("res://assets/original/ui/photo_sticker_heart.png")
const STICKER_TEX_SNOWFLAKE: Texture2D = preload("res://assets/original/ui/photo_sticker_snowflake.png")
const STICKER_TEX_BELYASH: Texture2D = preload("res://assets/original/icons/item_belyash_hot.png")
const STICKER_TEX_BERRIES: Texture2D = preload("res://assets/original/ui/photo_sticker_berries.png")
const STICKER_TEX_MOON: Texture2D = preload("res://assets/original/ui/photo_sticker_moon.png")
const STICKER_TEX_PAW: Texture2D = preload("res://assets/original/ui/photo_sticker_paw.png")
const STICKER_TEX_TEACUP: Texture2D = preload("res://assets/original/ui/photo_sticker_teacup.png")
const STICKER_TEX_LANTERN: Texture2D = preload("res://assets/original/ui/photo_sticker_lantern.png")

const YAW_STEP_DEG: int = 45

const FRAME_ORDER: Array[String] = [
	"none",
	"oak",
	"spring_blossom",
	"summer_berry",
	"autumn_maple",
	"winter_frost",
	"castle",
	"rainbow",
	"starfall",
	"prestige_gold",
]

const FRAME_TITLES: Dictionary = {
	"none": "Без рамки",
	"oak": "Дуб и плющ",
	"spring_blossom": "Весенняя сирень",
	"summer_berry": "Летняя ягодка",
	"autumn_maple": "Осенний клён",
	"winter_frost": "Зимний иней",
	"castle": "Замок Дракона",
	"rainbow": "Радужный купол",
	"starfall": "Звёздная ночь",
	"prestige_gold": "Золотая Корона Престижа",
}

const FRAME_TEXTURES: Dictionary = {
	"oak": FRAME_TEX_OAK,
	"castle": FRAME_TEX_CASTLE,
	"rainbow": FRAME_TEX_RAINBOW,
	"starfall": FRAME_TEX_STARFALL,
}

const FILTER_ORDER: Array[String] = [
	"none",
	"golden",
	"sepia",
	"aurora",
]

const FILTER_TITLES: Dictionary = {
	"none": "Обычный",
	"golden": "Золотой час",
	"sepia": "Тёплая сепия",
	"aurora": "Северное сияние",
}

const POSE_SPECS: Array[Dictionary] = [
	{"id": "smile", "title": "Улыбка"},
	{"id": "puff", "title": "Пух!"},
	{"id": "greet", "title": "Привет"},
	{"id": "sing", "title": "Пение"},
	{"id": "sleep", "title": "Дрёма"},
	{"id": "fly", "title": "Взмах крыльев"},
	{"id": "pirouette", "title": "Пируэт кругом"},
	{"id": "heart", "title": "Сердечко"},
	{"id": "hop", "title": "Прыжок"},
]

const ZONE_TITLES: Dictionary = {
	"village": "Деревня Попухово",
	"underground_dungeon": "Подземное Попухово",
	"endless_burrows": "Бесконечные Корневые Норы",
	"glade_nest": "Уютное гнёздышко",
	"nest_interior": "Внутри гнёздышка",
	"crystal_shore": "Хрустальный берег",
	"sea_grotto": "Ракушечный Грот у Моря",
	"bramble_thicket": "Терновая чаща",
	"magic_marshes": "Волшебные болота",
	"snow_peaks": "Снежные пики",
	"dragon_castle": "Замок Дракона",
	"hozyaiskaya_yard": "Хозяйский двор",
	"human_edge": "Граница Миров",
	"school_classroom": "Школа Попухово",
}

const BLOCKING_SIBLINGS: Array[String] = [
	"TitleMenu",
	"JournalModal",
	"DialogueBox",
	"PauseMenu",
	"AlbumModal",
	"CalendarModal",
	"SalonWardrobeModal",
	"MinigamesModal",
	"GreenhouseGardenModal",
	"PostboxModal",
	"PuhflixOverlay",
	"SwampMasterModal",
	"DragonCastleModal",
	"WanderingTraderModal",
	"EndlessHubModal",
	"LoreActivitiesModal",
]

static var _sticker_tex_star: ImageTexture = null
static var _sticker_tex_note: ImageTexture = null


static func _build_pixel_art_texture(rows: Array[String], palette: Dictionary, px_scale: int = 3) -> ImageTexture:
	var h: int = rows.size()
	var w: int = rows[0].length() if h > 0 else 16
	var img: Image = Image.create(w * px_scale, h * px_scale, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	for y in range(h):
		var line: String = rows[y]
		var line_len: int = mini(w, line.length())
		for x in range(line_len):
			var ch: String = line.substr(x, 1)
			if ch == "." or not palette.has(ch):
				continue
			var col_raw: Variant = palette.get(ch, Color.TRANSPARENT)
			var col: Color = col_raw as Color if col_raw is Color else Color.TRANSPARENT
			for sy in range(px_scale):
				for sx in range(px_scale):
					img.set_pixel(x * px_scale + sx, y * px_scale + sy, col)
	return ImageTexture.create_from_image(img)


static func get_star_sticker_texture() -> Texture2D:
	if _sticker_tex_star == null:
		var rows: Array[String] = [
			".......oo.......",
			"......oggo......",
			"......olgo......",
			".....oolgoo.....",
			".oooooolggooooo.",
			"oolllllggggdddoo",
			".oolllgggggddoo.",
			"..oolggggggdoo..",
			"...olggggggdo...",
			"...olggggggdo...",
			"..olgggddgggdo..",
			"..olggdooggddo..",
			".oogddo..oggddo.",
			".ogddo....oggdo.",
			"..ooo......ooo..",
			"..w..........w..",
		]
		var pal: Dictionary = {
			"o": Color("#4a280a"),
			"d": Color("#d68818"),
			"g": Color("#ffd23c"),
			"l": Color("#fff39a"),
			"w": Color("#ffffff"),
		}
		_sticker_tex_star = _build_pixel_art_texture(rows, pal, 3)
	return _sticker_tex_star


static func get_note_sticker_texture() -> Texture2D:
	if _sticker_tex_note == null:
		var rows: Array[String] = [
			"......oooooooo..",
			".....oollllllbo.",
			"....oolpppppbbbo",
			"....olbboooobbbo",
			"....olbo....obbo",
			"....olbo....obbo",
			".y..olbo....obbo",
			"....olbo....obbo",
			"....olbo...oobbo",
			"..ooolbo..oolbbo",
			".oolwbbo..olwbbo",
			"oolbbbbbo.olbbbo",
			"olbbbbbo..oobbo.",
			".oobbbo....ooo..",
			"..oooo.......y..",
			"................",
		]
		var pal: Dictionary = {
			"o": Color("#231a48"),
			"b": Color("#4b9ef8"),
			"l": Color("#9be0ff"),
			"w": Color("#ffffff"),
			"p": Color("#ff7eb6"),
			"y": Color("#ffe066"),
		}
		_sticker_tex_note = _build_pixel_art_texture(rows, pal, 3)
	return _sticker_tex_note


static func get_sticker_specs() -> Array[Dictionary]:
	var specs: Array[Dictionary] = [
		{"id": "crown", "title": "Корона", "tex": STICKER_TEX_CROWN},
		{"id": "snowflake", "title": "Снежинка", "tex": STICKER_TEX_SNOWFLAKE},
		{"id": "heart", "title": "Сердечко", "tex": STICKER_TEX_HEART},
		{"id": "belyash", "title": "Беляш", "tex": STICKER_TEX_BELYASH},
		{"id": "star", "title": "Звезда", "tex": get_star_sticker_texture()},
		{"id": "note", "title": "Нотка", "tex": get_note_sticker_texture()},
		{"id": "berries", "title": "Ягодки", "tex": STICKER_TEX_BERRIES},
		{"id": "moon", "title": "Луна", "tex": STICKER_TEX_MOON},
		{"id": "paw", "title": "Лапка", "tex": STICKER_TEX_PAW},
		{"id": "teacup", "title": "Чашечка", "tex": STICKER_TEX_TEACUP},
		{"id": "lantern", "title": "Фонарик", "tex": STICKER_TEX_LANTERN},
	]
	return specs


class PixelHeartBurst extends Node2D:
	var _age: float = 0.0
	var _lifetime: float = 1.65
	var _hearts: Array[Dictionary] = []

	func _init() -> void:
		z_index = 45
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var colors: Array[Color] = [
			Color("#ff5282"),
			Color("#ff7ca6"),
			Color("#ff3b6b"),
			Color("#ffa4c2"),
			Color("#ffe072"),
		]
		for i in range(7):
			var fi: float = float(i)
			_hearts.append({
				"x": (fi - 3.0) * 4.2 + sin(fi * 2.1) * 2.0,
				"y": -14.0 - float(i % 3) * 3.0,
				"vy": -14.0 - float(i % 3) * 4.5,
				"sway_amp": 2.4 + float(i % 2) * 1.4,
				"sway_spd": 3.8 + fi * 0.45,
				"delay": float(i) * 0.09,
				"big": (i == 3 or i == 1 or i == 5),
				"col": colors[i % colors.size()],
			})

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), w, h), col)

	func _draw_pixel_heart(c: Vector2, big: bool, col: Color, alpha: float) -> void:
		var cx: float = floorf(c.x)
		var cy: float = floorf(c.y)
		var body: Color = Color(col.r, col.g, col.b, alpha)
		var ol: Color = Color(0.32, 0.06, 0.14, alpha * 0.85)
		var hi: Color = Color(1.0, 0.94, 0.96, alpha * 0.92)
		if big:
			_px(cx - 3.0, cy - 3.0, 2.0, 1.0, ol)
			_px(cx + 2.0, cy - 3.0, 2.0, 1.0, ol)
			_px(cx - 4.0, cy - 2.0, 9.0, 3.0, ol)
			_px(cx - 3.0, cy + 1.0, 7.0, 1.0, ol)
			_px(cx - 2.0, cy + 2.0, 5.0, 1.0, ol)
			_px(cx - 1.0, cy + 3.0, 3.0, 1.0, ol)
			_px(cx, cy + 4.0, 1.0, 1.0, ol)
			_px(cx - 3.0, cy - 2.0, 2.0, 2.0, body)
			_px(cx + 2.0, cy - 2.0, 2.0, 2.0, body)
			_px(cx - 3.0, cy - 1.0, 7.0, 2.0, body)
			_px(cx - 2.0, cy + 1.0, 5.0, 1.0, body)
			_px(cx - 1.0, cy + 2.0, 3.0, 1.0, body)
			_px(cx, cy + 3.0, 1.0, 1.0, body)
			_px(cx - 2.0, cy - 2.0, 1.0, 1.0, hi)
		else:
			_px(cx - 2.0, cy - 2.0, 2.0, 2.0, body)
			_px(cx + 1.0, cy - 2.0, 2.0, 2.0, body)
			_px(cx - 2.0, cy - 1.0, 5.0, 2.0, body)
			_px(cx - 1.0, cy + 1.0, 3.0, 1.0, body)
			_px(cx, cy + 2.0, 1.0, 1.0, body)
			_px(cx - 2.0, cy - 2.0, 1.0, 1.0, hi)

	func _process(delta: float) -> void:
		_age += delta
		if _age >= _lifetime:
			queue_free()
			return
		queue_redraw()

	func _draw() -> void:
		for h: Dictionary in _hearts:
			var dly: float = float(h.get("delay", 0.0))
			var t: float = _age - dly
			if t <= 0.0:
				continue
			var dur: float = maxf(0.25, _lifetime - dly)
			var p: float = clampf(t / dur, 0.0, 1.0)
			var alpha: float = sin(p * PI)
			if alpha <= 0.02:
				continue
			var bx: float = float(h.get("x", 0.0)) + sin(t * float(h.get("sway_spd", 4.0))) * float(h.get("sway_amp", 2.0))
			var by: float = float(h.get("y", -14.0)) + float(h.get("vy", -16.0)) * t
			var col_raw: Variant = h.get("col", Color("#ff5282"))
			var col: Color = col_raw as Color if col_raw is Color else Color("#ff5282")
			_draw_pixel_heart(Vector2(bx, by), bool(h.get("big", false)), col, alpha)


class PhotoFilterOverlay extends Control:
	var filter_id: String = "none"
	var clock: float = 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	func _draw_quad_grad(r: Rect2, c_tl: Color, c_tr: Color, c_br: Color, c_bl: Color) -> void:
		if r.size.x <= 0.0 or r.size.y <= 0.0:
			return
		var pts := PackedVector2Array([
			r.position,
			Vector2(r.position.x + r.size.x, r.position.y),
			r.position + r.size,
			Vector2(r.position.x, r.position.y + r.size.y),
		])
		var cols := PackedColorArray([c_tl, c_tr, c_br, c_bl])
		draw_polygon(pts, cols)

	func _draw() -> void:
		if filter_id == "none":
			return
		var s := size
		if s.x <= 8.0 or s.y <= 8.0:
			return
		var w := s.x
		var h := s.y

		match filter_id:
			"golden":
				# Warm golden hour sun-wash gradient
				_draw_quad_grad(
					Rect2(Vector2.ZERO, s),
					Color(1.0, 0.78, 0.36, 0.18),
					Color(1.0, 0.68, 0.24, 0.28),
					Color(0.95, 0.52, 0.18, 0.16),
					Color(0.92, 0.60, 0.26, 0.10)
				)
				# Soft upper-right corner amber glow
				var sun_c := Vector2(w * 0.90, h * 0.12)
				draw_circle(sun_c, minf(w, h) * 0.44, Color(1.0, 0.80, 0.32, 0.10))
				draw_circle(sun_c, minf(w, h) * 0.28, Color(1.0, 0.86, 0.44, 0.13))
				draw_circle(sun_c, minf(w, h) * 0.15, Color(1.0, 0.94, 0.66, 0.16))
				# Soft bottom-left amber balance glow
				draw_circle(Vector2(w * 0.08, h * 0.88), minf(w, h) * 0.26, Color(0.96, 0.56, 0.20, 0.09))
				# Gentle sunlit dust motes
				for i in range(14):
					var fi := float(i)
					var mx := fposmod(w * (0.14 + fi * 0.067) + sin(clock * 0.55 + fi * 1.9) * 26.0, w)
					var my := h * (0.12 + fposmod(fi * 0.17, 0.72)) + cos(clock * 0.7 + fi * 1.3) * 14.0
					var ma := 0.22 + 0.32 * (0.5 + 0.5 * sin(clock * 2.1 + fi * 1.6))
					var mr := 3.0 if i % 3 == 0 else 2.0
					draw_circle(Vector2(mx, my), mr, Color(1.0, 0.94, 0.68, ma))

			"sepia":
				# Cozy storybook vintage parchment wash
				_draw_quad_grad(
					Rect2(Vector2.ZERO, s),
					Color(0.86, 0.72, 0.50, 0.22),
					Color(0.82, 0.66, 0.44, 0.24),
					Color(0.70, 0.52, 0.32, 0.26),
					Color(0.74, 0.56, 0.36, 0.24)
				)
				# Soft warm vignette around all 4 edges
				var vx := w * 0.17
				var vy := h * 0.19
				var vig_edge := Color(0.24, 0.13, 0.05, 0.36)
				var vig_zero := Color(0.24, 0.13, 0.05, 0.0)
				_draw_quad_grad(Rect2(0.0, 0.0, w, vy), vig_edge, vig_edge, vig_zero, vig_zero)
				_draw_quad_grad(Rect2(0.0, h - vy, w, vy), vig_zero, vig_zero, vig_edge, vig_edge)
				_draw_quad_grad(Rect2(0.0, 0.0, vx, h), vig_edge, vig_zero, vig_zero, vig_edge)
				_draw_quad_grad(Rect2(w - vx, 0.0, vx, h), vig_zero, vig_edge, vig_edge, vig_zero)
				# Extra warm corner falloff
				var corner_r := minf(w, h) * 0.22
				for cp: Vector2 in [Vector2(0.0, 0.0), Vector2(w, 0.0), Vector2(0.0, h), Vector2(w, h)]:
					draw_circle(cp, corner_r, Color(0.20, 0.11, 0.04, 0.16))

			"aurora":
				# Cool starlight sheen wash
				_draw_quad_grad(
					Rect2(Vector2.ZERO, s),
					Color(0.10, 0.34, 0.54, 0.22),
					Color(0.18, 0.24, 0.56, 0.22),
					Color(0.18, 0.16, 0.42, 0.14),
					Color(0.12, 0.24, 0.44, 0.14)
				)
				# Dreamy teal-violet northern-lights shimmer curtains along upper sky
				var segs := 18
				var seg_w := w / float(segs)
				for ribbon_idx in range(2):
					var is_teal := ribbon_idx == 0
					var base_y := h * (0.08 if is_teal else 0.14)
					var band_h := h * (0.24 if is_teal else 0.21)
					for i in range(segs):
						var t0 := float(i) / float(segs)
						var t1 := float(i + 1) / float(segs)
						var x0 := float(i) * seg_w
						var x1 := x0 + seg_w + 1.0
						var wave0 := sin(t0 * PI * 2.4 + clock * (0.85 if is_teal else -0.65) + float(ribbon_idx) * 1.7) * 20.0
						var wave1 := sin(t1 * PI * 2.4 + clock * (0.85 if is_teal else -0.65) + float(ribbon_idx) * 1.7) * 20.0
						var env0 := sin(t0 * PI) * (0.65 + 0.35 * sin(t0 * 7.0 + clock * 1.2 + float(ribbon_idx)))
						var env1 := sin(t1 * PI) * (0.65 + 0.35 * sin(t1 * 7.0 + clock * 1.2 + float(ribbon_idx)))
						var c_mid_0 := Color(0.24, 0.96, 0.78, 0.24 * env0) if is_teal else Color(0.64, 0.40, 0.98, 0.22 * env0)
						var c_mid_1 := Color(0.24, 0.96, 0.78, 0.24 * env1) if is_teal else Color(0.64, 0.40, 0.98, 0.22 * env1)
						var c_zero_0 := Color(c_mid_0.r, c_mid_0.g, c_mid_0.b, 0.0)
						var c_zero_1 := Color(c_mid_1.r, c_mid_1.g, c_mid_1.b, 0.0)
						var y0_top := maxf(0.0, base_y + wave0 - band_h * 0.35)
						var y1_top := maxf(0.0, base_y + wave1 - band_h * 0.35)
						var y0_mid := base_y + wave0 + band_h * 0.22
						var y1_mid := base_y + wave1 + band_h * 0.22
						var y0_bot := base_y + wave0 + band_h
						var y1_bot := base_y + wave1 + band_h
						draw_polygon(
							PackedVector2Array([Vector2(x0, y0_top), Vector2(x1, y1_top), Vector2(x1, y1_mid), Vector2(x0, y0_mid)]),
							PackedColorArray([c_zero_0, c_zero_1, c_mid_1, c_mid_0])
						)
						draw_polygon(
							PackedVector2Array([Vector2(x0, y0_mid), Vector2(x1, y1_mid), Vector2(x1, y1_bot), Vector2(x0, y0_bot)]),
							PackedColorArray([c_mid_0, c_mid_1, c_zero_1, c_zero_0])
						)
				# Cool starlight glints in upper sky
				for i in range(16):
					var fi := float(i)
					var sx := lerpf(48.0, w - 48.0, fposmod(fi * 0.29 + 0.07, 1.0))
					var sy := lerpf(26.0, h * 0.36, fposmod(fi * 0.43 + 0.11, 1.0))
					var tw := 0.25 + 0.55 * (0.5 + 0.5 * sin(clock * 2.8 + fi * 1.9))
					var col := Color(0.84, 0.98, 1.0, tw) if i % 2 == 0 else Color(0.88, 0.80, 1.0, tw)
					draw_rect(Rect2(floorf(sx), floorf(sy - 2.0), 1.5, 5.0), col)
					draw_rect(Rect2(floorf(sx - 2.0), floorf(sy), 5.0, 1.5), col)


class PhotoFrameCanvas extends Control:
	var frame_id: String = "oak"
	var zone_title: String = "Деревня Попухово"
	var prestige_unlocked: bool = false
	var clock: float = 0.0
	var bar_visible: bool = true
	var bar_top_y: float = 552.0

	var _ribbon_lbl: Label

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _ready() -> void:
		_ribbon_lbl = PopuhovoTheme.make_label("", 14, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		_ribbon_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_ribbon_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ribbon_lbl.visible = false
		add_child(_ribbon_lbl)
		resized.connect(_sync_ribbon_label)
		_sync_ribbon_label()

	func _compute_ribbon_rect() -> Rect2:
		var s := size
		var w := s.x
		var h := s.y
		var rw := clampf(minf(340.0, w * 0.40), 210.0, 340.0)
		var rh := 26.0
		var rx := roundf((w - rw) * 0.5)
		var ry := roundf(bar_top_y - rh - 10.0) if bar_visible else roundf(h - rh - 18.0)
		ry = clampf(ry, 24.0, maxf(24.0, h - rh - 10.0))
		return Rect2(rx, ry, rw, rh)

	func _sync_ribbon_label() -> void:
		if _ribbon_lbl == null:
			return
		if frame_id == "none" or size.x <= 16.0 or size.y <= 16.0:
			_ribbon_lbl.visible = false
			return
		var rr := _compute_ribbon_rect()
		_ribbon_lbl.visible = true
		_ribbon_lbl.position = Vector2(rr.position.x + 12.0, rr.position.y)
		_ribbon_lbl.size = Vector2(maxf(40.0, rr.size.x - 24.0), rr.size.y)
		var text_col := PopuhovoTheme.INK_DARK
		var outline_col := Color(1.0, 0.96, 0.86, 0.55)
		var label_str := "✦ %s ✦" % zone_title
		match frame_id:
			"spring_blossom":
				text_col = Color("#3D1C34")
				outline_col = Color(1.0, 0.96, 0.99, 0.72)
			"summer_berry":
				text_col = Color("#38180C")
				outline_col = Color(1.0, 0.97, 0.86, 0.65)
			"autumn_maple":
				text_col = Color("#FFF1D6")
				outline_col = Color(0.16, 0.06, 0.02, 0.90)
			"winter_frost":
				text_col = Color("#F2FAFF")
				outline_col = Color(0.06, 0.14, 0.28, 0.90)
			"castle":
				text_col = Color("#FFF4D4")
				outline_col = Color(0.12, 0.05, 0.08, 0.85)
			"rainbow":
				text_col = Color(0.28, 0.14, 0.30, 1.0)
				outline_col = Color(1.0, 0.97, 1.0, 0.65)
			"starfall":
				text_col = Color("#FFF6D6")
				outline_col = Color(0.06, 0.08, 0.22, 0.90)
				label_str = "★ %s ★" % zone_title
			"prestige_gold":
				text_col = Color("#FFF6CC")
				outline_col = Color(0.22, 0.12, 0.02, 0.92)
				label_str = ("★ %s ★" % zone_title) if prestige_unlocked else "Откроется на Короне II"
		_ribbon_lbl.text = label_str
		_ribbon_lbl.add_theme_color_override("font_color", text_col)
		_ribbon_lbl.add_theme_color_override("font_outline_color", outline_col)
		_ribbon_lbl.add_theme_constant_override("outline_size", 1)

	func refresh_visuals() -> void:
		_sync_ribbon_label()
		queue_redraw()

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), maxf(1.0, floorf(w)), maxf(1.0, floorf(h))), col)

	func _draw_sparkle(c: Vector2, r: float, col: Color) -> void:
		var cx := floorf(c.x)
		var cy := floorf(c.y)
		var ri := maxf(1.0, floorf(r))
		draw_rect(Rect2(cx, cy - ri, 2.0, ri * 2.0 + 2.0), col)
		draw_rect(Rect2(cx - ri, cy, ri * 2.0 + 2.0, 2.0), col)

	func _draw_nine_patch_frame(tex: Texture2D, s: Vector2, patch_margin: float = 64.0) -> void:
		var tw: float = float(tex.get_width())
		var th: float = float(tex.get_height())
		if tw <= 2.0 or th <= 2.0:
			return
		var sm_x: float = minf(patch_margin, floorf(tw * 0.45))
		var sm_y: float = minf(patch_margin, floorf(th * 0.45))
		var sc: float = clampf(minf(s.x / tw, s.y / th), 1.0, 2.0)
		var dm_x: float = minf(roundf(sm_x * sc), floorf(s.x * 0.45))
		var dm_y: float = minf(roundf(sm_y * sc), floorf(s.y * 0.45))
		var sw_mid: float = maxf(1.0, tw - sm_x * 2.0)
		var sh_mid: float = maxf(1.0, th - sm_y * 2.0)
		var dw_mid: float = maxf(0.0, s.x - dm_x * 2.0)
		var dh_mid: float = maxf(0.0, s.y - dm_y * 2.0)

		# 4 crisp 1:1 corner motifs (acorns, snowflakes, rubies, roses, moons)
		draw_texture_rect_region(tex, Rect2(0.0, 0.0, dm_x, dm_y), Rect2(0.0, 0.0, sm_x, sm_y))
		draw_texture_rect_region(tex, Rect2(s.x - dm_x, 0.0, dm_x, dm_y), Rect2(tw - sm_x, 0.0, sm_x, sm_y))
		draw_texture_rect_region(tex, Rect2(0.0, s.y - dm_y, dm_x, dm_y), Rect2(0.0, th - sm_y, sm_x, sm_y))
		draw_texture_rect_region(tex, Rect2(s.x - dm_x, s.y - dm_y, dm_x, dm_y), Rect2(tw - sm_x, th - sm_y, sm_x, sm_y))
		# 4 border rails keeping rail thickness 1:1 across 16:9, 16:10, and 21:9
		if dw_mid > 0.0:
			draw_texture_rect_region(tex, Rect2(dm_x, 0.0, dw_mid, dm_y), Rect2(sm_x, 0.0, sw_mid, sm_y))
			draw_texture_rect_region(tex, Rect2(dm_x, s.y - dm_y, dw_mid, dm_y), Rect2(sm_x, th - sm_y, sw_mid, sm_y))
		if dh_mid > 0.0:
			draw_texture_rect_region(tex, Rect2(0.0, dm_y, dm_x, dh_mid), Rect2(0.0, sm_y, sm_x, sh_mid))
			draw_texture_rect_region(tex, Rect2(s.x - dm_x, dm_y, dm_x, dh_mid), Rect2(tw - sm_x, sm_y, sm_x, sh_mid))
		if dw_mid > 0.0 and dh_mid > 0.0:
			draw_texture_rect_region(tex, Rect2(dm_x, dm_y, dw_mid, dh_mid), Rect2(sm_x, sm_y, sw_mid, sh_mid))

	func _draw() -> void:
		if frame_id == "none":
			return
		var s := size
		if s.x <= 16.0 or s.y <= 16.0:
			return

		var tex_raw: Variant = FRAME_TEXTURES.get(frame_id, null)
		var tex: Texture2D = tex_raw as Texture2D if tex_raw is Texture2D else null
		if tex != null:
			_draw_nine_patch_frame(tex, s, 64.0)
		elif frame_id == "spring_blossom":
			_draw_spring_blossom_frame(s)
		elif frame_id == "summer_berry":
			_draw_summer_berry_frame(s)
		elif frame_id == "autumn_maple":
			_draw_autumn_maple_frame(s)
		elif frame_id == "winter_frost":
			_draw_winter_frost_frame(s)
		elif frame_id == "prestige_gold":
			_draw_prestige_gold_frame(s)

		# Subtle animated corner & edge sparkle glints themed to the active carved frame
		var w := s.x
		var h := s.y
		var glint_a := Color(1.0, 0.95, 0.68, 0.9)
		var glint_b := Color(0.76, 0.96, 0.62, 0.85)
		match frame_id:
			"spring_blossom":
				glint_a = Color(1.0, 0.86, 0.96, 0.94)
				glint_b = Color(0.86, 0.74, 1.0, 0.92)
			"summer_berry":
				glint_a = Color(1.0, 0.94, 0.56, 0.94)
				glint_b = Color(1.0, 0.68, 0.72, 0.90)
			"autumn_maple":
				glint_a = Color(1.0, 0.84, 0.36, 0.95)
				glint_b = Color(1.0, 0.56, 0.28, 0.92)
			"winter_frost":
				glint_a = Color(0.86, 0.97, 1.0, 0.96)
				glint_b = Color(0.56, 0.88, 1.0, 0.92)
			"castle":
				glint_a = Color(0.72, 0.92, 1.0, 0.92)
				glint_b = Color(1.0, 0.72, 0.56, 0.92)
			"rainbow":
				glint_a = Color(1.0, 0.90, 0.98, 0.95)
				glint_b = Color(0.72, 0.96, 1.0, 0.92)
			"starfall":
				glint_a = Color(1.0, 0.94, 0.58, 0.96)
				glint_b = Color(0.46, 0.96, 0.86, 0.90)
			"prestige_gold":
				var pa: float = 0.98 if prestige_unlocked else 0.45
				glint_a = Color(1.0, 0.94, 0.52, pa)
				glint_b = Color(1.0, 0.99, 0.84, pa)

		var glint_anchors: Array[Vector2] = [
			Vector2(56.0, 44.0),
			Vector2(w * 0.28, 28.0),
			Vector2(w * 0.72, 28.0),
			Vector2(w - 56.0, 44.0),
			Vector2(34.0, h * 0.50),
			Vector2(w - 34.0, h * 0.50),
			Vector2(56.0, h - 44.0),
			Vector2(w - 56.0, h - 44.0),
		]
		for i in range(glint_anchors.size()):
			var fi := float(i)
			var pulse := 0.30 + 0.70 * (0.5 + 0.5 * sin(clock * 2.6 + fi * 1.45))
			if pulse < 0.42:
				continue
			var base_col := glint_a if (i % 2 == 0) else glint_b
			if frame_id == "castle":
				base_col = glint_a if (glint_anchors[i].x < w * 0.5) else glint_b
			var col := Color(base_col.r, base_col.g, base_col.b, base_col.a * pulse)
			var r := 4.0 if pulse > 0.78 else 2.0
			_draw_sparkle(glint_anchors[i], r, col)

		# Crisp bottom-center zone title ribbon plaque (text rendered by LINEAR child label)
		var rr := _compute_ribbon_rect()
		var bg_col := Color(0.98, 0.94, 0.83, 0.94)
		var border_col := Color("#7B4A20")
		var inner_col := Color("#D8A454")
		match frame_id:
			"spring_blossom":
				bg_col = Color(0.99, 0.95, 0.98, 0.94)
				border_col = Color("#8C5278")
				inner_col = Color("#E8A4CE")
			"summer_berry":
				bg_col = Color(0.99, 0.96, 0.86, 0.94)
				border_col = Color("#A83E30")
				inner_col = Color("#E8B044")
			"autumn_maple":
				bg_col = Color(0.20, 0.09, 0.05, 0.93)
				border_col = Color("#E29032")
				inner_col = Color("#D84A24")
			"winter_frost":
				bg_col = Color(0.08, 0.15, 0.28, 0.93)
				border_col = Color("#8FD4F8")
				inner_col = Color("#E4F8FF")
			"castle":
				bg_col = Color(0.14, 0.10, 0.22, 0.92)
				border_col = Color("#E0AD46")
				inner_col = Color("#C83E4D")
			"rainbow":
				bg_col = Color(0.99, 0.96, 1.0, 0.93)
				border_col = Color("#C884BA")
				inner_col = Color("#8AD8F5")
			"starfall":
				bg_col = Color(0.10, 0.12, 0.30, 0.92)
				border_col = Color("#F5DA7A")
				inner_col = Color("#52C8B8")
			"prestige_gold":
				bg_col = Color(0.20, 0.12, 0.04, 0.94) if prestige_unlocked else Color(0.24, 0.18, 0.12, 0.88)
				border_col = Color("#F7D458") if prestige_unlocked else Color("#B89858")
				inner_col = Color("#FFF4B8") if prestige_unlocked else Color("#D8C290")

		# Subtle drop shadow
		draw_rect(Rect2(rr.position + Vector2(2.0, 2.0), rr.size), Color(0.06, 0.03, 0.02, 0.36))
		draw_rect(rr, bg_col)
		draw_rect(rr, border_col, false, 2.0)
		draw_rect(Rect2(rr.position + Vector2(3.0, 3.0), rr.size - Vector2(6.0, 6.0)), Color(inner_col.r, inner_col.g, inner_col.b, 0.65), false, 1.0)

	func _draw_beveled_wood_rails(s: Vector2, c_ol: Color, c_mid: Color, c_hi: Color, c_trim: Color, thick: float = 20.0) -> void:
		var w: float = s.x
		var h: float = s.y
		# Outer rails filled cleanly as 4 strips
		_px(0.0, 0.0, w, thick, c_mid)
		_px(0.0, h - thick, w, thick, c_mid)
		_px(0.0, 0.0, thick, h, c_mid)
		_px(w - thick, 0.0, thick, h, c_mid)
		# Crisp pixel outlines & warm bevels
		draw_rect(Rect2(1.0, 1.0, w - 2.0, h - 2.0), c_ol, false, 3.0)
		draw_rect(Rect2(5.0, 5.0, w - 10.0, h - 10.0), c_hi, false, 3.0)
		draw_rect(Rect2(thick - 4.0, thick - 4.0, w - (thick - 4.0) * 2.0, h - (thick - 4.0) * 2.0), c_trim, false, 2.0)
		draw_rect(Rect2(thick, thick, w - thick * 2.0, h - thick * 2.0), c_ol, false, 2.0)

	func _draw_pixel_blossom(c: Vector2, petal_col: Color, hi_col: Color, center_col: Color, ol_col: Color, sz: float = 4.0) -> void:
		var cx: float = floorf(c.x)
		var cy: float = floorf(c.y)
		var offsets: Array[Vector2] = [
			Vector2(0.0, -sz),
			Vector2(sz, -sz * 0.25),
			Vector2(sz * 0.65, sz * 0.85),
			Vector2(-sz * 0.65, sz * 0.85),
			Vector2(-sz, -sz * 0.25),
		]
		for off: Vector2 in offsets:
			_px(cx + off.x - sz * 0.5 - 1.0, cy + off.y - sz * 0.5 - 1.0, sz + 2.0, sz + 2.0, ol_col)
		for off: Vector2 in offsets:
			_px(cx + off.x - sz * 0.5, cy + off.y - sz * 0.5, sz, sz, petal_col)
			_px(cx + off.x - sz * 0.5, cy + off.y - sz * 0.5, maxf(2.0, sz * 0.5), maxf(2.0, sz * 0.5), hi_col)
		_px(cx - sz * 0.35, cy - sz * 0.35, maxf(3.0, sz * 0.75), maxf(3.0, sz * 0.75), center_col)

	func _draw_pixel_leaf(c: Vector2, dx: float, dy: float, c_dk: Color, c_lt: Color) -> void:
		var cx: float = floorf(c.x)
		var cy: float = floorf(c.y)
		_px(cx - 4.0, cy - 2.0, 9.0, 5.0, c_dk)
		_px(cx - 2.0 + dx, cy - 1.0 + dy, 5.0, 3.0, c_lt)

	func _draw_spring_blossom_frame(s: Vector2) -> void:
		var w: float = s.x
		var h: float = s.y
		var ol := Color("#4A2B20")
		var bark := Color("#7E543B")
		var bark_hi := Color("#BA8C6A")
		var trim := Color("#F4D4EA")
		_draw_beveled_wood_rails(s, ol, bark, bark_hi, trim, 20.0)

		# Delicate woven spring vine & sprout leaves along top/bottom/side rails
		var leaf_dk := Color("#3E7C38")
		var leaf_lt := Color("#7ED05E")
		for i in range(6):
			var tx: float = lerpf(110.0, w - 110.0, float(i) / 5.0)
			_draw_pixel_leaf(Vector2(tx, 10.0), 1.0, 0.0, leaf_dk, leaf_lt)
			_draw_pixel_leaf(Vector2(tx, h - 10.0), -1.0, 0.0, leaf_dk, leaf_lt)
			if i % 2 == 0:
				_draw_pixel_blossom(Vector2(tx + 18.0, 12.0), Color("#E3B2FA"), Color("#F8E6FF"), Color("#FFE46B"), ol, 3.5)
		for j in range(3):
			var ty: float = lerpf(115.0, h - 115.0, float(j) / 2.0)
			_draw_pixel_leaf(Vector2(10.0, ty), 0.0, 1.0, leaf_dk, leaf_lt)
			_draw_pixel_leaf(Vector2(w - 10.0, ty), 0.0, -1.0, leaf_dk, leaf_lt)

		# Blooming pink & lilac cherry-blossom bouquets in all 4 corners
		var corner_specs: Array[Dictionary] = [
			{"pos": Vector2(28.0, 28.0), "sx": 1.0, "sy": 1.0},
			{"pos": Vector2(w - 28.0, 28.0), "sx": -1.0, "sy": 1.0},
			{"pos": Vector2(28.0, h - 28.0), "sx": 1.0, "sy": -1.0},
			{"pos": Vector2(w - 28.0, h - 28.0), "sx": -1.0, "sy": -1.0},
		]
		for cs: Dictionary in corner_specs:
			var cp_raw: Variant = cs.get("pos", Vector2.ZERO)
			var cp: Vector2 = cp_raw as Vector2 if cp_raw is Vector2 else Vector2.ZERO
			var sx: float = float(cs.get("sx", 1.0))
			var sy: float = float(cs.get("sy", 1.0))
			# Carved twig spray extending from corner
			_px(cp.x - 4.0, cp.y - 4.0, 8.0, 8.0, ol)
			_draw_pixel_leaf(cp + Vector2(sx * 26.0, sy * 4.0), sx, 0.0, leaf_dk, leaf_lt)
			_draw_pixel_leaf(cp + Vector2(sx * 4.0, sy * 26.0), 0.0, sy, leaf_dk, leaf_lt)
			_draw_pixel_leaf(cp + Vector2(sx * 18.0, sy * 18.0), sx, sy, leaf_dk, leaf_lt)
			# Three layered pink & lilac blossoms per corner
			_draw_pixel_blossom(cp + Vector2(sx * 20.0, sy * 2.0), Color("#C992F0"), Color("#EEDBFF"), Color("#FFE574"), ol, 5.0)
			_draw_pixel_blossom(cp + Vector2(sx * 2.0, sy * 20.0), Color("#F49AC4"), Color("#FFD6EA"), Color("#FFE574"), ol, 5.0)
			_draw_pixel_blossom(cp, Color("#FFB0D8"), Color("#FFEBF6"), Color("#FFD94A"), ol, 6.5)

		# Gently drifting spring petals near the rails
		for k in range(8):
			var fk: float = float(k)
			var px_pos: float = fposmod(88.0 + fk * 145.0 + sin(clock * 1.4 + fk) * 14.0, maxf(120.0, w - 80.0))
			var py_pos: float = 28.0 + sin(clock * 2.0 + fk * 1.7) * 5.0 if k < 4 else h - 30.0 + cos(clock * 1.8 + fk) * 5.0
			var pcol: Color = Color("#FFC6E4", 0.88) if k % 2 == 0 else Color("#DFC2FF", 0.88)
			_px(px_pos, py_pos, 4.0, 3.0, pcol)

	func _draw_pixel_strawberry(c: Vector2, ol: Color) -> void:
		var cx: float = floorf(c.x)
		var cy: float = floorf(c.y)
		# Dark outline
		_px(cx - 7.0, cy - 5.0, 14.0, 8.0, ol)
		_px(cx - 5.0, cy + 3.0, 10.0, 4.0, ol)
		_px(cx - 3.0, cy + 7.0, 6.0, 3.0, ol)
		# Glossy ruby berry body
		_px(cx - 5.0, cy - 3.0, 10.0, 6.0, Color("#DC2A42"))
		_px(cx - 3.0, cy + 3.0, 6.0, 4.0, Color("#C41E36"))
		_px(cx - 1.0, cy + 7.0, 2.0, 2.0, Color("#B0162E"))
		# Specular highlight & golden seeds
		_px(cx - 4.0, cy - 2.0, 3.0, 3.0, Color("#FF7484"))
		_px(cx - 1.0, cy - 1.0, 2.0, 2.0, Color("#FFE882"))
		_px(cx + 2.0, cy + 1.0, 2.0, 2.0, Color("#FFE882"))
		_px(cx - 2.0, cy + 3.0, 2.0, 2.0, Color("#FFE882"))
		# Leafy green crown cap
		_px(cx - 6.0, cy - 7.0, 12.0, 3.0, Color("#2E6E28"))
		_px(cx - 5.0, cy - 6.0, 10.0, 2.0, Color("#5AC246"))
		_px(cx - 1.0, cy - 9.0, 2.0, 3.0, Color("#3E8E32"))

	func _draw_pixel_daisy(c: Vector2, ol: Color) -> void:
		var cx: float = floorf(c.x)
		var cy: float = floorf(c.y)
		_px(cx - 2.0, cy - 6.0, 4.0, 12.0, ol)
		_px(cx - 6.0, cy - 2.0, 12.0, 4.0, ol)
		_px(cx - 1.0, cy - 5.0, 2.0, 10.0, Color("#FFFFFF"))
		_px(cx - 5.0, cy - 1.0, 10.0, 2.0, Color("#FFFFFF"))
		_px(cx - 2.0, cy - 2.0, 4.0, 4.0, Color("#FFD438"))

	func _draw_summer_berry_frame(s: Vector2) -> void:
		var w: float = s.x
		var h: float = s.y
		var ol := Color("#4E2910")
		var wood := Color("#A86022")
		var wood_hi := Color("#DE983A")
		var trim := Color("#FFF0AA")
		_draw_beveled_wood_rails(s, ol, wood, wood_hi, trim, 20.0)

		var leaf_dk := Color("#2F762A")
		var leaf_lt := Color("#66C44A")
		# Meadow vines & tiny daisies along top/bottom rails
		for i in range(5):
			var tx: float = lerpf(130.0, w - 130.0, float(i) / 4.0)
			_draw_pixel_leaf(Vector2(tx - 12.0, 10.0), -1.0, 0.0, leaf_dk, leaf_lt)
			_draw_pixel_leaf(Vector2(tx + 12.0, 10.0), 1.0, 0.0, leaf_dk, leaf_lt)
			_draw_pixel_daisy(Vector2(tx, 10.0), ol)
			_draw_pixel_daisy(Vector2(tx, h - 10.0), ol)

		# Glossy pixel strawberries, lush leaves & daisies in all 4 corners
		var corner_specs: Array[Dictionary] = [
			{"pos": Vector2(30.0, 30.0), "sx": 1.0, "sy": 1.0},
			{"pos": Vector2(w - 30.0, 30.0), "sx": -1.0, "sy": 1.0},
			{"pos": Vector2(30.0, h - 30.0), "sx": 1.0, "sy": -1.0},
			{"pos": Vector2(w - 30.0, h - 30.0), "sx": -1.0, "sy": -1.0},
		]
		for cs: Dictionary in corner_specs:
			var cp_raw: Variant = cs.get("pos", Vector2.ZERO)
			var cp: Vector2 = cp_raw as Vector2 if cp_raw is Vector2 else Vector2.ZERO
			var sx: float = float(cs.get("sx", 1.0))
			var sy: float = float(cs.get("sy", 1.0))
			_draw_pixel_leaf(cp + Vector2(sx * 24.0, sy * 2.0), sx, 0.0, leaf_dk, leaf_lt)
			_draw_pixel_leaf(cp + Vector2(sx * 2.0, sy * 24.0), 0.0, sy, leaf_dk, leaf_lt)
			_draw_pixel_daisy(cp + Vector2(sx * 24.0, sy * 14.0), ol)
			_draw_pixel_daisy(cp + Vector2(sx * 14.0, sy * 24.0), ol)
			_draw_pixel_strawberry(cp, ol)

	func _draw_pixel_maple_leaf(c: Vector2, c_ol: Color, c_main: Color, c_hi: Color) -> void:
		var cx: float = floorf(c.x)
		var cy: float = floorf(c.y)
		# Crisp 5-lobe pixel maple leaf
		_px(cx - 3.0, cy - 10.0, 6.0, 18.0, c_ol)
		_px(cx - 10.0, cy - 4.0, 20.0, 8.0, c_ol)
		_px(cx - 7.0, cy - 7.0, 14.0, 12.0, c_ol)
		_px(cx - 2.0, cy - 8.0, 4.0, 14.0, c_main)
		_px(cx - 8.0, cy - 2.0, 16.0, 4.0, c_main)
		_px(cx - 5.0, cy - 5.0, 10.0, 8.0, c_main)
		_px(cx - 2.0, cy - 6.0, 4.0, 6.0, c_hi)
		_px(cx - 6.0, cy - 2.0, 4.0, 2.0, c_hi)
		_px(cx + 2.0, cy - 2.0, 4.0, 2.0, c_hi)
		_px(cx - 1.0, cy + 7.0, 2.0, 5.0, c_ol)

	func _draw_corner_lantern(c: Vector2) -> void:
		var cx: float = floorf(c.x)
		var cy: float = floorf(c.y)
		var flicker: float = 0.80 + 0.20 * sin(clock * 5.2 + cx * 0.05)
		draw_circle(Vector2(cx, cy), 22.0, Color(1.0, 0.72, 0.22, 0.22 * flicker))
		draw_circle(Vector2(cx, cy), 12.0, Color(1.0, 0.86, 0.40, 0.30 * flicker))
		var iron := Color("#2E1A12")
		_px(cx - 6.0, cy - 9.0, 12.0, 3.0, iron)
		_px(cx - 5.0, cy - 6.0, 10.0, 12.0, iron)
		_px(cx - 6.0, cy + 6.0, 12.0, 3.0, iron)
		_px(cx - 3.0, cy - 4.0, 6.0, 8.0, Color(1.0, 0.78, 0.26, 0.96))
		_px(cx - 2.0, cy - 2.0, 4.0, 4.0, Color(1.0, 0.96, 0.74, flicker))

	func _draw_autumn_maple_frame(s: Vector2) -> void:
		var w: float = s.x
		var h: float = s.y
		var ol := Color("#33170A")
		var walnut := Color("#6E3618")
		var amber := Color("#B86222")
		var trim := Color("#F4B242")
		_draw_beveled_wood_rails(s, ol, walnut, amber, trim, 20.0)

		# Scattered golden-crimson maple leaves along top & bottom edges
		for i in range(4):
			var tx: float = lerpf(150.0, w - 150.0, float(i) / 3.0)
			var is_red: bool = (i % 2 == 0)
			_draw_pixel_maple_leaf(
				Vector2(tx, 10.0),
				ol,
				Color("#CC3220") if is_red else Color("#E67A22"),
				Color("#F89832") if is_red else Color("#FFD24C")
			)
			_draw_pixel_maple_leaf(
				Vector2(tx, h - 10.0),
				ol,
				Color("#E67A22") if is_red else Color("#CC3220"),
				Color("#FFD24C") if is_red else Color("#F89832")
			)

		# Glowing lantern corners framed by golden-crimson maple clusters
		var corner_specs: Array[Dictionary] = [
			{"pos": Vector2(28.0, 28.0), "sx": 1.0, "sy": 1.0},
			{"pos": Vector2(w - 28.0, 28.0), "sx": -1.0, "sy": 1.0},
			{"pos": Vector2(28.0, h - 28.0), "sx": 1.0, "sy": -1.0},
			{"pos": Vector2(w - 28.0, h - 28.0), "sx": -1.0, "sy": -1.0},
		]
		for cs: Dictionary in corner_specs:
			var cp_raw: Variant = cs.get("pos", Vector2.ZERO)
			var cp: Vector2 = cp_raw as Vector2 if cp_raw is Vector2 else Vector2.ZERO
			var sx: float = float(cs.get("sx", 1.0))
			var sy: float = float(cs.get("sy", 1.0))
			_draw_pixel_maple_leaf(cp + Vector2(sx * 24.0, sy * 4.0), ol, Color("#D43822"), Color("#FF9E38"))
			_draw_pixel_maple_leaf(cp + Vector2(sx * 4.0, sy * 24.0), ol, Color("#E87C22"), Color("#FFD650"))
			_draw_corner_lantern(cp)

	func _draw_pixel_snowflake(c: Vector2, rad: float, c_sh: Color, c_ice: Color, c_core: Color) -> void:
		var cx: float = floorf(c.x)
		var cy: float = floorf(c.y)
		var r: float = floorf(rad)
		# Shadow cross
		_px(cx - 1.0, cy - r, 4.0, r * 2.0 + 2.0, c_sh)
		_px(cx - r, cy - 1.0, r * 2.0 + 2.0, 4.0, c_sh)
		# Bright main crystal axes
		_px(cx, cy - r, 2.0, r * 2.0 + 2.0, c_ice)
		_px(cx - r, cy, r * 2.0 + 2.0, 2.0, c_ice)
		# Diagonal crystalline tips
		var d: float = floorf(r * 0.62)
		for sgn: Vector2 in [Vector2(-1.0, -1.0), Vector2(1.0, -1.0), Vector2(-1.0, 1.0), Vector2(1.0, 1.0)]:
			_px(cx + sgn.x * d, cy + sgn.y * d, 3.0, 3.0, c_ice)
			_px(cx + sgn.x * floorf(d * 0.55), cy + sgn.y * floorf(d * 0.55), 2.0, 2.0, c_core)
		# Core glint
		_px(cx - 1.0, cy - 1.0, 4.0, 4.0, c_core)

	func _draw_winter_frost_frame(s: Vector2) -> void:
		var w: float = s.x
		var h: float = s.y
		var ol := Color("#1B314E")
		var pine := Color("#4674A0")
		var ice := Color("#8CC6EC")
		var frost := Color("#E8F8FF")
		_draw_beveled_wood_rails(s, ol, pine, ice, frost, 20.0)

		# Twinkling pixel icicles hanging from top inner rim
		var icicle_count: int = 16
		for i in range(icicle_count):
			var ix: float = floorf(lerpf(68.0, w - 68.0, float(i) / float(icicle_count - 1)))
			var ih: float = 10.0 + float((i * 7) % 12)
			var sheen: float = 0.68 + 0.32 * sin(clock * 3.0 + float(i) * 1.1)
			_px(ix - 3.0, 20.0, 6.0, ih * 0.45, Color("#5696CA", 0.92))
			_px(ix - 2.0, 20.0, 4.0, ih * 0.78, Color("#A8E2FF", 0.95))
			_px(ix - 1.0, 20.0 + ih * 0.55, 2.0, ih * 0.45, Color(1.0, 1.0, 1.0, sheen))

		# Small mid-edge snowflakes
		for mx: float in [w * 0.30, w * 0.70]:
			_draw_pixel_snowflake(Vector2(mx, 10.0), 6.0, ol, ice, frost)
			_draw_pixel_snowflake(Vector2(mx, h - 10.0), 6.0, ol, ice, frost)

		# Crystalline snowflakes & frost glow in all 4 corners
		var corners: Array[Vector2] = [
			Vector2(28.0, 28.0),
			Vector2(w - 28.0, 28.0),
			Vector2(28.0, h - 28.0),
			Vector2(w - 28.0, h - 28.0),
		]
		for cp: Vector2 in corners:
			var glow_a: float = 0.22 + 0.12 * sin(clock * 2.8 + cp.x * 0.02)
			draw_circle(cp, 24.0, Color(0.72, 0.94, 1.0, glow_a))
			_draw_pixel_snowflake(cp, 12.0, ol, ice, frost)

	func _draw_prestige_gold_frame(s: Vector2) -> void:
		var w: float = s.x
		var h: float = s.y
		var alpha: float = 1.0 if prestige_unlocked else 0.36
		var deep_gold := Color(0.38, 0.22, 0.04, 0.94 * alpha)
		var rich_gold := Color(0.84, 0.60, 0.14, 0.95 * alpha)
		var bright_gold := Color(0.99, 0.86, 0.38, 0.96 * alpha)
		var sheen_gold := Color(1.0, 0.97, 0.78, 0.88 * alpha)

		# Layered royal gold perimeter frame rails
		draw_rect(Rect2(0.0, 0.0, w, h), deep_gold, false, 22.0)
		draw_rect(Rect2(6.0, 6.0, w - 12.0, h - 12.0), rich_gold, false, 10.0)
		draw_rect(Rect2(12.0, 12.0, w - 24.0, h - 24.0), bright_gold, false, 3.0)
		draw_rect(Rect2(18.0, 18.0, w - 36.0, h - 36.0), deep_gold, false, 2.0)
		draw_rect(Rect2(21.0, 21.0, w - 42.0, h - 42.0), sheen_gold, false, 1.5)

		# Corner royal filigree diamonds & golden studs
		var corners: Array[Vector2] = [
			Vector2(26.0, 26.0),
			Vector2(w - 26.0, 26.0),
			Vector2(26.0, h - 26.0),
			Vector2(w - 26.0, h - 26.0),
		]
		for cp: Vector2 in corners:
			draw_circle(cp, 14.0, Color(1.0, 0.86, 0.32, 0.22 * alpha))
			draw_rect(Rect2(cp.x - 8.0, cp.y - 8.0, 16.0, 16.0), deep_gold)
			draw_rect(Rect2(cp.x - 6.0, cp.y - 6.0, 12.0, 12.0), rich_gold)
			draw_rect(Rect2(cp.x - 3.0, cp.y - 3.0, 6.0, 6.0), sheen_gold)

		# Top-center royal golden crown crest medallion
		var crest_c := Vector2(floorf(w * 0.5), 26.0)
		var crest_pulse: float = 0.82 + 0.18 * sin(clock * 3.4)
		draw_circle(crest_c, 28.0, Color(1.0, 0.88, 0.36, 0.22 * alpha * crest_pulse))
		draw_circle(crest_c, 20.0, deep_gold)
		draw_circle(crest_c, 17.5, rich_gold)
		draw_circle(crest_c, 15.0, Color(0.24, 0.14, 0.04, 0.94 * alpha))
		if STICKER_TEX_CROWN != null:
			draw_texture_rect(
				STICKER_TEX_CROWN,
				Rect2(crest_c.x - 14.0, crest_c.y - 14.0, 28.0, 28.0),
				false,
				Color(1.0, 1.0, 1.0, alpha)
			)

		# Extra sparkling golden star glints sweeping along all 4 gilded edges
		for i in range(12):
			var fi: float = float(i)
			var p: float = 0.25 + 0.75 * (0.5 + 0.5 * sin(clock * 3.2 + fi * 1.15))
			if p < 0.45:
				continue
			var pos := Vector2.ZERO
			if i < 4:
				pos = Vector2(lerpf(96.0, w - 96.0, float(i) / 3.0), 15.0)
			elif i < 8:
				pos = Vector2(lerpf(96.0, w - 96.0, float(i - 4) / 3.0), h - 15.0)
			elif i < 10:
				pos = Vector2(15.0, lerpf(110.0, h - 110.0, float(i - 8)))
			else:
				pos = Vector2(w - 15.0, lerpf(110.0, h - 110.0, float(i - 10)))
			var r: float = 4.5 if p > 0.82 else 2.5
			_draw_sparkle(pos, r, Color(1.0, 0.96, 0.68, p * alpha))


class PhotoStickerLayer extends Control:
	signal stickers_changed(count: int)

	const BASE_STICKER_SIZE := 48.0
	const DEFAULT_STICKER_SCALE := 1.45
	const MIN_STICKER_SCALE := 0.75
	const MAX_STICKER_SCALE := 2.25

	var stickers: Array[Dictionary] = []
	var capture_clean: bool = false
	var active_brush_id: String = ""
	var active_brush_tex: Texture2D = null

	var _drag_idx: int = -1
	var _hover_idx: int = -1
	var _drag_offset: Vector2 = Vector2.ZERO

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _sync_mouse_filter() -> void:
		var need_input: bool = (not stickers.is_empty()) or (not active_brush_id.is_empty() and active_brush_tex != null)
		mouse_filter = Control.MOUSE_FILTER_PASS if need_input else Control.MOUSE_FILTER_IGNORE

	func set_active_brush(sticker_id: String, tex: Texture2D) -> void:
		active_brush_id = sticker_id
		active_brush_tex = tex
		_sync_mouse_filter()
		queue_redraw()

	func clear_brush() -> void:
		active_brush_id = ""
		active_brush_tex = null
		_sync_mouse_filter()
		queue_redraw()

	func get_primary_sticker_id() -> String:
		if not stickers.is_empty():
			return str(stickers[stickers.size() - 1].get("id", ""))
		return active_brush_id

	func add_sticker_at(sticker_id: String, tex: Texture2D, world_pt: Vector2, scale_val: float = DEFAULT_STICKER_SCALE) -> void:
		if tex == null:
			return
		var spawn_pos: Vector2 = _clamp_sticker_pos(world_pt)
		stickers.append({
			"id": sticker_id,
			"tex": tex,
			"pos": spawn_pos,
			"scale": clampf(scale_val, MIN_STICKER_SCALE, MAX_STICKER_SCALE),
		})
		_sync_mouse_filter()
		stickers_changed.emit(stickers.size())
		queue_redraw()

	func stamp_corner_sticker(sticker_id: String, tex: Texture2D) -> void:
		if tex == null:
			return
		var s: Vector2 = size
		if s.x <= 16.0 or s.y <= 16.0:
			s = get_viewport_rect().size
		var corner_idx: int = stickers.size() % 4
		var corner_pt: Vector2 = Vector2(s.x - 86.0, 82.0)
		match corner_idx:
			1:
				corner_pt = Vector2(86.0, 82.0)
			2:
				corner_pt = Vector2(s.x - 86.0, maxf(110.0, s.y - 230.0))
			3:
				corner_pt = Vector2(86.0, maxf(110.0, s.y - 230.0))
		add_sticker_at(sticker_id, tex, corner_pt, DEFAULT_STICKER_SCALE)

	func add_sticker(sticker_id: String, tex: Texture2D) -> void:
		if tex == null:
			return
		var s: Vector2 = size
		if s.x <= 16.0 or s.y <= 16.0:
			s = get_viewport_rect().size
		if stickers.is_empty():
			stamp_corner_sticker(sticker_id, tex)
			return
		var idx: int = stickers.size()
		var center: Vector2 = Vector2(s.x * 0.5, s.y * 0.40)
		var angle: float = float(idx) * 2.39996
		var radius: float = minf(165.0, 52.0 + float(idx) * 14.0)
		var spawn_pos: Vector2 = center + Vector2(cos(angle) * radius, sin(angle) * radius * 0.68)
		spawn_pos.x = clampf(spawn_pos.x, 56.0, maxf(56.0, s.x - 56.0))
		spawn_pos.y = clampf(spawn_pos.y, 56.0, maxf(56.0, s.y - 210.0))
		add_sticker_at(sticker_id, tex, spawn_pos, DEFAULT_STICKER_SCALE)

	func clear_stickers() -> void:
		stickers.clear()
		_drag_idx = -1
		_hover_idx = -1
		mouse_default_cursor_shape = Control.CURSOR_ARROW
		_sync_mouse_filter()
		stickers_changed.emit(0)
		queue_redraw()

	func cancel_interaction() -> void:
		_drag_idx = -1
		_hover_idx = -1
		capture_clean = false
		mouse_default_cursor_shape = Control.CURSOR_ARROW
		queue_redraw()

	func get_sticker_count() -> int:
		return stickers.size()

	func _get_sticker_rect(entry: Dictionary) -> Rect2:
		var pos_raw: Variant = entry.get("pos", Vector2.ZERO)
		var pos: Vector2 = pos_raw as Vector2 if pos_raw is Vector2 else Vector2.ZERO
		var sc: float = clampf(float(entry.get("scale", DEFAULT_STICKER_SCALE)), MIN_STICKER_SCALE, MAX_STICKER_SCALE)
		var dim: float = BASE_STICKER_SIZE * sc
		return Rect2(floorf(pos.x - dim * 0.5), floorf(pos.y - dim * 0.5), dim, dim)

	func _pick_sticker_at(pt: Vector2) -> int:
		for i in range(stickers.size() - 1, -1, -1):
			if _get_sticker_rect(stickers[i]).has_point(pt):
				return i
		return -1

	func _clamp_sticker_pos(pt: Vector2) -> Vector2:
		var s: Vector2 = size
		if s.x <= 16.0 or s.y <= 16.0:
			return pt
		return Vector2(
			clampf(pt.x, 24.0, maxf(24.0, s.x - 24.0)),
			clampf(pt.y, 24.0, maxf(24.0, s.y - 24.0))
		)

	func _notification(what: int) -> void:
		if what == NOTIFICATION_MOUSE_EXIT:
			if _drag_idx < 0 and _hover_idx >= 0:
				_hover_idx = -1
				mouse_default_cursor_shape = Control.CURSOR_ARROW
				queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if stickers.is_empty() and (active_brush_id.is_empty() or active_brush_tex == null):
			return
		if event is InputEventMouseMotion:
			var mm := event as InputEventMouseMotion
			if _drag_idx >= 0 and _drag_idx < stickers.size():
				stickers[_drag_idx]["pos"] = _clamp_sticker_pos(mm.position - _drag_offset)
				mouse_default_cursor_shape = Control.CURSOR_DRAG
				queue_redraw()
				accept_event()
			else:
				var hit: int = _pick_sticker_at(mm.position)
				if hit != _hover_idx:
					_hover_idx = hit
					queue_redraw()
				if hit >= 0:
					mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
				elif not active_brush_id.is_empty() and active_brush_tex != null:
					mouse_default_cursor_shape = Control.CURSOR_CROSS
				else:
					mouse_default_cursor_shape = Control.CURSOR_ARROW
		elif event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.pressed:
					var hit: int = _pick_sticker_at(mb.position)
					if hit >= 0:
						var picked: Dictionary = stickers[hit]
						stickers.remove_at(hit)
						stickers.append(picked)
						_drag_idx = stickers.size() - 1
						_hover_idx = _drag_idx
						var p_raw: Variant = picked.get("pos", mb.position)
						var p_vec: Vector2 = p_raw as Vector2 if p_raw is Vector2 else mb.position
						_drag_offset = mb.position - p_vec
						mouse_default_cursor_shape = Control.CURSOR_DRAG
						AudioSystem.play_ui_click()
						queue_redraw()
						accept_event()
					elif not active_brush_id.is_empty() and active_brush_tex != null:
						add_sticker_at(active_brush_id, active_brush_tex, mb.position, DEFAULT_STICKER_SCALE)
						AudioSystem.play_ui_click()
						accept_event()
				else:
					if _drag_idx >= 0:
						_drag_idx = -1
						_hover_idx = _pick_sticker_at(mb.position)
						mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if _hover_idx >= 0 else (Control.CURSOR_CROSS if not active_brush_id.is_empty() else Control.CURSOR_ARROW)
						queue_redraw()
						accept_event()
			elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
				var hit: int = _pick_sticker_at(mb.position)
				if hit >= 0:
					stickers.remove_at(hit)
					if _drag_idx == hit:
						_drag_idx = -1
					elif _drag_idx > hit:
						_drag_idx -= 1
					_hover_idx = _pick_sticker_at(mb.position)
					mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if _hover_idx >= 0 else Control.CURSOR_ARROW
					AudioSystem.play_ui_click()
					_sync_mouse_filter()
					stickers_changed.emit(stickers.size())
					queue_redraw()
					accept_event()
			elif (mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN) and mb.pressed:
				var target_idx: int = _drag_idx if (_drag_idx >= 0 and _drag_idx < stickers.size()) else _pick_sticker_at(mb.position)
				if target_idx >= 0 and target_idx < stickers.size():
					var cur_sc: float = float(stickers[target_idx].get("scale", DEFAULT_STICKER_SCALE))
					var delta_sc: float = 0.15 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else -0.15
					stickers[target_idx]["scale"] = clampf(cur_sc + delta_sc, MIN_STICKER_SCALE, MAX_STICKER_SCALE)
					queue_redraw()
					accept_event()

	func _draw() -> void:
		for i in range(stickers.size()):
			var entry := stickers[i]
			var tex_raw: Variant = entry.get("tex", null)
			var tex: Texture2D = tex_raw as Texture2D if tex_raw is Texture2D else null
			if tex == null:
				continue
			var rect := _get_sticker_rect(entry)
			if rect.size.x <= 0.0 or rect.size.y <= 0.0:
				continue
			draw_texture_rect(tex, rect, false)
			if not capture_clean and (i == _drag_idx or i == _hover_idx):
				var hi_col := Color(1.0, 0.94, 0.54, 0.92) if i == _drag_idx else Color(1.0, 0.98, 0.84, 0.78)
				var pad_r := rect.grow(3.0)
				draw_rect(pad_r, Color(hi_col.r, hi_col.g, hi_col.b, 0.28), false, 1.5)
				var arm := 8.0
				var x0 := pad_r.position.x
				var y0 := pad_r.position.y
				var x1 := pad_r.position.x + pad_r.size.x
				var y1 := pad_r.position.y + pad_r.size.y
				# Top-left corner bracket
				draw_line(Vector2(x0, y0), Vector2(x0 + arm, y0), hi_col, 2.0)
				draw_line(Vector2(x0, y0), Vector2(x0, y0 + arm), hi_col, 2.0)
				# Top-right corner bracket
				draw_line(Vector2(x1, y0), Vector2(x1 - arm, y0), hi_col, 2.0)
				draw_line(Vector2(x1, y0), Vector2(x1, y0 + arm), hi_col, 2.0)
				# Bottom-left corner bracket
				draw_line(Vector2(x0, y1), Vector2(x0 + arm, y1), hi_col, 2.0)
				draw_line(Vector2(x0, y1), Vector2(x0, y1 - arm), hi_col, 2.0)
				# Bottom-right corner bracket
				draw_line(Vector2(x1, y1), Vector2(x1 - arm, y1), hi_col, 2.0)
				draw_line(Vector2(x1, y1), Vector2(x1, y1 - arm), hi_col, 2.0)


var _filter_overlay: PhotoFilterOverlay
var _frame_canvas: PhotoFrameCanvas
var _sticker_layer: PhotoStickerLayer
var _shutter_flash: ColorRect
var _bar_wrap: Control
var _bottom_bar: PanelContainer
var _show_bar_pill: Button

var _pose_btn: Button
var _frame_btn: Button
var _filter_btn: Button
var _zoom_slider: HSlider
var _zoom_lbl: Label
var _hide_btn: Button
var _yaw_left_btn: Button
var _yaw_reset_btn: Button
var _yaw_right_btn: Button
var _pirouette_btn: Button
var _wings_btn: Button
var _heart_pose_btn: Button
var _hop_btn: Button
var _no_sticker_btn: Button
var _stamp_corner_btn: Button
var _clear_stickers_btn: Button
var _sticker_btns: Dictionary = {}  # sticker_id -> Button

var _active_pose_idx: int = 0
var _active_pose: String = "smile"
var _photo_yaw_deg: int = 0
var _active_sticker_id: String = ""
var _active_frame_idx: int = 1  # Default to "oak" carved 16-bit frame
var _active_filter_idx: int = 0
var _zoom_mult: float = 1.0
var _bar_hidden_manual: bool = false
var _is_capturing: bool = false
var _hud_was_visible: bool = true

var _saved_cam: Camera2D
var _saved_base_zoom: Vector2 = Vector2(2.5, 2.5)
var _current_zone_id: String = "village"
var _clock: float = 0.0
var _pose_refresh_cd: float = 0.0
var _photo_companion: NpcPopushok
var _saved_companion_pos: Vector2 = Vector2.ZERO
var _active_heart_burst: PixelHeartBurst = null


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()

	EventBus.photo_mode_requested.connect(open_photo_mode)
	EventBus.crown_prestige_up.connect(_on_crown_prestige_up)
	EventBus.zone_changed.connect(func(zid: String) -> void:
		if not zid.is_empty():
			_current_zone_id = zid
			if _frame_canvas != null:
				_frame_canvas.zone_title = _get_zone_title(_current_zone_id)
				_frame_canvas.refresh_visuals()
	)
	get_viewport().size_changed.connect(_sync_bar_layout)
	resized.connect(_sync_bar_layout)
	call_deferred("_sync_bar_layout")


func open_photo_mode() -> void:
	if visible or _is_blocked():
		return
	visible = true
	_bar_hidden_manual = false
	_current_zone_id = _detect_current_zone()
	_active_pose_idx = 0
	_active_pose = "smile"
	_photo_yaw_deg = 0
	_active_sticker_id = ""
	_pose_refresh_cd = 0.0

	if _sticker_layer != null:
		_sticker_layer.cancel_interaction()
		_sticker_layer.clear_brush()
		_sticker_layer.clear_stickers()

	_saved_cam = get_viewport().get_camera_2d()
	if _saved_cam != null:
		_saved_base_zoom = _saved_cam.zoom
	else:
		_saved_base_zoom = Vector2(2.5, 2.5)
	_zoom_mult = 1.0
	if _zoom_slider != null:
		_zoom_slider.set_value_no_signal(1.0)
	_sync_zoom_label()

	PopuhovoTheme.sync_modal_lock(get_parent())
	EventBus.ui_modal_changed.emit(true)

	var parent := get_parent()
	if parent != null:
		var hud := parent.get_node_or_null("Hud") as Control
		if hud != null:
			_hud_was_visible = hud.visible
			hud.visible = false

	_apply_photo_yaw(0)
	_apply_pose("smile")
	_position_companion_for_photo()
	_sync_controls_ui()
	AudioSystem.play_page_turn()
	call_deferred("_sync_bar_layout")


func close_photo_mode() -> void:
	if not visible:
		return
	if _sticker_layer != null:
		_sticker_layer.cancel_interaction()
		_sticker_layer.clear_brush()
		_sticker_layer.clear_stickers()
	_active_sticker_id = ""
	_photo_yaw_deg = 0
	if _active_heart_burst != null and is_instance_valid(_active_heart_burst):
		_active_heart_burst.queue_free()
	_active_heart_burst = null
	_restore_camera_zoom()
	_restore_player_pose()
	visible = false

	var parent := get_parent()
	if parent != null:
		var hud := parent.get_node_or_null("Hud") as Control
		if hud != null:
			hud.visible = _hud_was_visible
	PopuhovoTheme.sync_modal_lock(get_parent())


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		if event.is_action_pressed("photo_mode") and not _is_blocked():
			get_viewport().set_input_as_handled()
			open_photo_mode()
		return

	if event.is_action_pressed("toggle_pause") or event.is_action_pressed("photo_mode"):
		get_viewport().set_input_as_handled()
		close_photo_mode()
	elif event.is_action_pressed("puff"):
		get_viewport().set_input_as_handled()
		capture_photo()
	elif event is InputEventKey:
		var kev := event as InputEventKey
		if kev.pressed and not kev.echo and (kev.physical_keycode == KEY_H or kev.keycode == KEY_H):
			get_viewport().set_input_as_handled()
			_toggle_bar_visibility()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and _zoom_slider != null:
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				get_viewport().set_input_as_handled()
				_zoom_slider.value = clampf(_zoom_slider.value + 0.1, 1.0, 2.2)
			elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				get_viewport().set_input_as_handled()
				_zoom_slider.value = clampf(_zoom_slider.value - 0.1, 1.0, 2.2)


func _is_blocked() -> bool:
	var root := get_tree().root
	if root != null and root.get_node_or_null("Main/ParallaxTravelScene") != null:
		return true
	var parent := get_parent()
	if parent == null:
		return false
	for sib_name in BLOCKING_SIBLINGS:
		var n := parent.get_node_or_null(sib_name) as Control
		if n != null and n.visible:
			return true
	var cutscene := parent.get_node_or_null("StoryCutsceneOverlay")
	if cutscene != null and cutscene.has_method("is_modal_open") and bool(cutscene.is_modal_open()):
		return true
	return false


func _build_ui() -> void:
	# 1. Lighting filter overlay (BEFORE carved frame so frame stays crisp & filter bakes into PNG)
	_filter_overlay = PhotoFilterOverlay.new()
	_filter_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_filter_overlay)

	# 2. Carved 16-bit open-center frame & bottom-center zone title ribbon
	_frame_canvas = PhotoFrameCanvas.new()
	_frame_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_frame_canvas)

	# 3. Draggable 16-bit sticker layer (AFTER frame, BEFORE shutter flash & UI bar)
	_sticker_layer = PhotoStickerLayer.new()
	_sticker_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sticker_layer.stickers_changed.connect(_on_stickers_changed)
	add_child(_sticker_layer)

	# 4. Camera shutter flash
	_shutter_flash = ColorRect.new()
	_shutter_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shutter_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shutter_flash.color = Color(1.0, 0.99, 0.95, 0.0)
	_shutter_flash.visible = false
	add_child(_shutter_flash)

	# 5. Bottom control bar wrapper
	_bar_wrap = Control.new()
	_bar_wrap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bar_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bar_wrap)

	_bottom_bar = PanelContainer.new()
	_bottom_bar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_bottom_bar.mouse_filter = Control.MOUSE_FILTER_STOP
	_bottom_bar.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box(34, 28))
	_bar_wrap.add_child(_bottom_bar)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	_bottom_bar.add_child(vbox)

	# Row 1: Pose + Frame + Filter + Zoom + Hide + Capture + Close (clean zero-overflow at 1280x720)
	var row1 := HBoxContainer.new()
	row1.add_theme_constant_override("separation", 6)
	vbox.add_child(row1)

	_pose_btn = _make_bar_btn("Поза: Улыбка", 13, Vector2(138, 36), 10)
	_pose_btn.pressed.connect(_cycle_pose)
	row1.add_child(_pose_btn)

	_frame_btn = _make_bar_btn("Рамка: Дуб и плющ", 13, Vector2(198, 36), 10)
	_frame_btn.pressed.connect(_cycle_frame)
	row1.add_child(_frame_btn)

	_filter_btn = _make_bar_btn("Фильтр: Обычный", 13, Vector2(196, 36), 10)
	_filter_btn.pressed.connect(_cycle_filter)
	row1.add_child(_filter_btn)

	_zoom_lbl = PopuhovoTheme.make_label("1.00x", 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_zoom_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_zoom_lbl.custom_minimum_size = Vector2(44, 0)
	_zoom_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row1.add_child(_zoom_lbl)

	_zoom_slider = HSlider.new()
	_zoom_slider.min_value = 1.0
	_zoom_slider.max_value = 2.2
	_zoom_slider.step = 0.05
	_zoom_slider.value = 1.0
	_zoom_slider.custom_minimum_size = Vector2(82, 24)
	_zoom_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_zoom_slider.focus_mode = Control.FOCUS_NONE
	PopuhovoTheme.style_hslider(_zoom_slider)
	_zoom_slider.value_changed.connect(_on_zoom_changed)
	row1.add_child(_zoom_slider)

	var r1_sp := Control.new()
	r1_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row1.add_child(r1_sp)

	_hide_btn = _make_bar_btn("[H] Скрыть", 13, Vector2(100, 36), 10)
	_hide_btn.pressed.connect(_toggle_bar_visibility)
	row1.add_child(_hide_btn)

	var snap_btn := PopuhovoTheme.make_button("Снять [Space]", ICON_CAMERA_PATH, 14, Vector2(168, 38), 16, true)
	snap_btn.pressed.connect(capture_photo)
	row1.add_child(snap_btn)

	var exit_btn := PopuhovoTheme.make_button("✕ [Esc]", "", 14, Vector2(88, 38), 14)
	exit_btn.pressed.connect(close_photo_mode)
	row1.add_child(exit_btn)

	# Row 2: 360° Pose Turntable + Expressive Pose Bar
	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 6)
	vbox.add_child(row2)

	var turn_lbl := PopuhovoTheme.make_label("Ракурс:", 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	turn_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	turn_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row2.add_child(turn_lbl)

	_yaw_left_btn = _make_bar_btn("◀ -45°", 13, Vector2(78, 34), 8)
	_yaw_left_btn.tooltip_text = "Повернуть Попушка влево на 45°"
	_yaw_left_btn.pressed.connect(func() -> void: _rotate_photo_yaw(-YAW_STEP_DEG))
	row2.add_child(_yaw_left_btn)

	_yaw_reset_btn = _make_bar_btn("0°", 13, Vector2(58, 34), 8)
	_yaw_reset_btn.tooltip_text = "Повернуть Попушка личиком вперёд"
	_yaw_reset_btn.pressed.connect(func() -> void: _apply_photo_yaw(0))
	row2.add_child(_yaw_reset_btn)

	_yaw_right_btn = _make_bar_btn("+45° ▶", 13, Vector2(78, 34), 8)
	_yaw_right_btn.tooltip_text = "Повернуть Попушка вправо на 45°"
	_yaw_right_btn.pressed.connect(func() -> void: _rotate_photo_yaw(YAW_STEP_DEG))
	row2.add_child(_yaw_right_btn)

	var pose_sep := Control.new()
	pose_sep.custom_minimum_size = Vector2(10, 0)
	row2.add_child(pose_sep)

	var expr_lbl := PopuhovoTheme.make_label("Действия:", 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	expr_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	expr_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row2.add_child(expr_lbl)

	_pirouette_btn = _make_bar_btn("Пируэт кругом", 13, Vector2(126, 34), 10)
	_pirouette_btn.tooltip_text = "Озорной пируэт кругом — друзья вокруг тоже улыбнутся!"
	_pirouette_btn.pressed.connect(_trigger_pirouette_pose)
	row2.add_child(_pirouette_btn)

	_wings_btn = _make_bar_btn("Взмах крыльев", 13, Vector2(134, 34), 10)
	_wings_btn.tooltip_text = "Расправить и взмахнуть крылышками"
	_wings_btn.pressed.connect(_trigger_wings_pose)
	row2.add_child(_wings_btn)

	_heart_pose_btn = _make_bar_btn("Сердечко", 13, Vector2(96, 34), 10)
	_heart_pose_btn.tooltip_text = "Выпустить тёплые сердечки над Попушком"
	_heart_pose_btn.pressed.connect(_trigger_heart_pose)
	row2.add_child(_heart_pose_btn)

	_hop_btn = _make_bar_btn("Прыжок", 13, Vector2(88, 34), 10)
	_hop_btn.tooltip_text = "Весёлый радостный прыжок!"
	_hop_btn.pressed.connect(_trigger_hop_pose)
	row2.add_child(_hop_btn)

	var r2_sp := Control.new()
	r2_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row2.add_child(r2_sp)

	var pose_hint := PopuhovoTheme.make_label("★ Поворот и эмоции", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	pose_hint.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	pose_hint.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row2.add_child(pose_hint)

	# Row 3: 16-bit Pixel Sticker Stamps (Без стикера + pixel stamps + corner/clear + hint)
	var row3 := HBoxContainer.new()
	row3.add_theme_constant_override("separation", 4)
	vbox.add_child(row3)

	var sticker_tag := PopuhovoTheme.make_label("Наклейки:", 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	sticker_tag.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	sticker_tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row3.add_child(sticker_tag)

	_no_sticker_btn = _make_bar_btn("Без наклейки", 12, Vector2(110, 34), 8)
	_no_sticker_btn.tooltip_text = "Убрать наклейки и спрятать печать"
	_no_sticker_btn.pressed.connect(_on_no_sticker_pressed)
	row3.add_child(_no_sticker_btn)

	_sticker_btns.clear()
	var specs: Array[Dictionary] = get_sticker_specs()
	for spec: Dictionary in specs:
		var sid: String = str(spec.get("id", ""))
		var stitle: String = str(spec.get("title", sid))
		var stex_raw: Variant = spec.get("tex", null)
		var stex: Texture2D = stex_raw as Texture2D if stex_raw is Texture2D else null
		var sbtn: Button = _make_sticker_btn(stex, stitle)
		sbtn.pressed.connect(func() -> void: _select_and_spawn_sticker(sid, stex))
		row3.add_child(sbtn)
		_sticker_btns[sid] = sbtn

	_stamp_corner_btn = _make_bar_btn("В угол", 12, Vector2(70, 34), 8)
	_stamp_corner_btn.tooltip_text = "Приклеить выбранную наклейку в угол кадра"
	_stamp_corner_btn.visible = false
	_stamp_corner_btn.pressed.connect(_on_stamp_corner_pressed)
	row3.add_child(_stamp_corner_btn)

	_clear_stickers_btn = _make_bar_btn("Очистить", 12, Vector2(82, 34), 8)
	_clear_stickers_btn.visible = false
	_clear_stickers_btn.disabled = true
	_clear_stickers_btn.pressed.connect(_on_clear_stickers_pressed)
	row3.add_child(_clear_stickers_btn)

	var r3_sp := Control.new()
	r3_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row3.add_child(r3_sp)

	var hint_lbl := PopuhovoTheme.make_label(
		"Нажми — клеить/двигать · Правый щелчок — убрать · Колесо — размер",
		12,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_RIGHT,
		false,
		true
	)
	hint_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	hint_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row3.add_child(hint_lbl)

	_show_bar_pill = _make_bar_btn("[H] Показать панель", 13, Vector2(174, 38), 16)
	_show_bar_pill.visible = false
	_show_bar_pill.pressed.connect(_toggle_bar_visibility)
	_bar_wrap.add_child(_show_bar_pill)


func _make_bar_btn(text: String, font_size: int, min_size: Vector2, pad_x: int) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = min_size
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color(0.08, 0.03, 0.01, 1.0))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_disabled_color", Color(0.36, 0.26, 0.18, 0.72))
	btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_button_style("ui_btn_compact_normal.png", pad_x, 8, true))
	btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_button_style("ui_btn_compact_hover.png", pad_x, 8, true))
	var p_bar := PopuhovoTheme.make_button_style("ui_btn_compact_pressed.png", pad_x, 8, true)
	p_bar.content_margin_top += 1
	p_bar.content_margin_bottom = maxf(7.0, p_bar.content_margin_bottom - 1.0)
	btn.add_theme_stylebox_override("pressed", p_bar)
	btn.add_theme_stylebox_override("disabled", PopuhovoTheme.make_button_style("ui_btn_compact_disabled.png", pad_x, 8, true))
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())
	return btn


func _make_sticker_btn(tex: Texture2D, title: String) -> Button:
	var btn := Button.new()
	btn.text = ""
	btn.tooltip_text = title
	btn.custom_minimum_size = Vector2(36, 36)
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_hud_pill_style("ui_hud_pill_normal.png", 3, 3))
	btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_hud_pill_style("ui_hud_pill_hover.png", 3, 3))
	var p_sq := PopuhovoTheme.make_hud_pill_style("ui_hud_pill_pressed.png", 3, 3)
	p_sq.content_margin_top += 1
	p_sq.content_margin_bottom = 2
	btn.add_theme_stylebox_override("pressed", p_sq)
	btn.add_theme_stylebox_override("disabled", PopuhovoTheme.make_hud_pill_style("ui_hud_pill_normal.png", 3, 3))
	if tex != null:
		btn.icon = tex
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		btn.expand_icon = true
	return btn


func _select_and_spawn_sticker(sticker_id: String, tex: Texture2D) -> void:
	AudioSystem.play_ui_click()
	_active_sticker_id = sticker_id
	if _sticker_layer != null:
		_sticker_layer.set_active_brush(sticker_id, tex)
		_sticker_layer.add_sticker(sticker_id, tex)
	_sync_controls_ui()


func _on_no_sticker_pressed() -> void:
	_active_sticker_id = ""
	if _sticker_layer != null:
		_sticker_layer.clear_brush()
		_sticker_layer.clear_stickers()
	_sync_controls_ui()


func _on_stamp_corner_pressed() -> void:
	if _sticker_layer == null or _active_sticker_id.is_empty():
		return
	for spec: Dictionary in get_sticker_specs():
		if str(spec.get("id", "")) == _active_sticker_id:
			var stex_raw: Variant = spec.get("tex", null)
			var stex: Texture2D = stex_raw as Texture2D if stex_raw is Texture2D else null
			if stex != null:
				_sticker_layer.stamp_corner_sticker(_active_sticker_id, stex)
			break


func _on_clear_stickers_pressed() -> void:
	if _sticker_layer != null:
		_sticker_layer.clear_stickers()
	_sync_controls_ui()


func _on_stickers_changed(count: int) -> void:
	if _clear_stickers_btn != null:
		_clear_stickers_btn.visible = count > 0
		_clear_stickers_btn.disabled = count <= 0
	call_deferred("_sync_bar_layout")


func _sync_bar_layout() -> void:
	if _bottom_bar == null:
		return
	var vp := get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	_bottom_bar.reset_size()
	var need := _bottom_bar.get_combined_minimum_size()
	var s := clampf(minf((vp.x - 24.0) / maxf(1.0, need.x), (vp.y - 24.0) / maxf(1.0, need.y)), 0.55, 1.0)
	_bottom_bar.size = need
	_bottom_bar.pivot_offset = Vector2(need.x * 0.5, need.y)
	_bottom_bar.scale = Vector2(s, s)
	_bottom_bar.position = Vector2((vp.x - need.x) * 0.5, vp.y - need.y - 14.0)
	if _show_bar_pill != null:
		_show_bar_pill.position = Vector2(28.0, vp.y - 62.0)
	if _frame_canvas != null:
		var scaled_h := need.y * s
		_frame_canvas.bar_top_y = vp.y - scaled_h - 14.0
		_frame_canvas.refresh_visuals()


func _sync_controls_ui() -> void:
	var pose_title := _active_pose
	for pspec in POSE_SPECS:
		if str(pspec.get("id", "")) == _active_pose:
			pose_title = str(pspec.get("title", _active_pose))
			break
	if _pose_btn != null:
		_pose_btn.text = "Поза: %s" % pose_title

	var frame_id: String = _get_active_frame_id()
	var prestige_ok: bool = _is_prestige_frame_unlocked()
	if _frame_btn != null:
		if frame_id == "prestige_gold":
			if prestige_ok:
				_frame_btn.text = "Рамка: Корона Престижа ★"
				_frame_btn.tooltip_text = "Золотая Корона Престижа ★"
				_frame_btn.modulate = Color(1.0, 0.96, 0.72, 1.0)
			else:
				_frame_btn.text = "Рамка: Корона II (закр.)"
				_frame_btn.tooltip_text = "Золотая Корона Престижа · Откроется на Короне II"
				_frame_btn.modulate = Color(0.90, 0.86, 0.80, 0.92)
		else:
			_frame_btn.text = "Рамка: %s" % str(FRAME_TITLES.get(frame_id, frame_id))
			_frame_btn.tooltip_text = "Открыта бонусная рамка: Золотая Корона Престижа ★" if prestige_ok else "Сменить декоративную рамку"
			_frame_btn.modulate = Color(1.0, 0.98, 0.86, 1.0) if prestige_ok else Color.WHITE

	var filter_id := _get_active_filter_id()
	if _filter_btn != null:
		_filter_btn.text = "Фильтр: %s" % str(FILTER_TITLES.get(filter_id, filter_id))
	if _filter_overlay != null:
		_filter_overlay.filter_id = filter_id
		_filter_overlay.queue_redraw()

	if _bottom_bar != null:
		_bottom_bar.visible = not _bar_hidden_manual
	if _show_bar_pill != null:
		_show_bar_pill.visible = _bar_hidden_manual
	if _frame_canvas != null:
		_frame_canvas.frame_id = frame_id
		_frame_canvas.prestige_unlocked = prestige_ok
		_frame_canvas.zone_title = _get_zone_title(_current_zone_id)
		_frame_canvas.bar_visible = not _bar_hidden_manual
		_frame_canvas.refresh_visuals()

	var sc: int = _sticker_layer.get_sticker_count() if _sticker_layer != null else 0
	if _clear_stickers_btn != null:
		_clear_stickers_btn.visible = sc > 0
		_clear_stickers_btn.disabled = sc <= 0
	if _stamp_corner_btn != null:
		_stamp_corner_btn.visible = not _active_sticker_id.is_empty()
	if _no_sticker_btn != null:
		_no_sticker_btn.modulate = Color(1.0, 0.95, 0.72, 1.0) if (_active_sticker_id.is_empty() and sc == 0) else Color.WHITE
	for sid_k: Variant in _sticker_btns.keys():
		var s_key: String = str(sid_k)
		var sb_raw: Variant = _sticker_btns.get(s_key, null)
		if sb_raw is Button:
			var s_btn: Button = sb_raw as Button
			s_btn.modulate = Color(1.0, 0.94, 0.62, 1.0) if (s_key == _active_sticker_id) else Color.WHITE

	if _yaw_reset_btn != null:
		_yaw_reset_btn.text = "%d°" % _photo_yaw_deg
		_yaw_reset_btn.modulate = Color(1.0, 0.94, 0.66, 1.0) if _photo_yaw_deg != 0 else Color.WHITE
	if _pirouette_btn != null:
		_pirouette_btn.modulate = Color(1.0, 0.94, 0.66, 1.0) if _active_pose == "pirouette" else Color.WHITE
	if _wings_btn != null:
		_wings_btn.modulate = Color(1.0, 0.94, 0.66, 1.0) if _active_pose == "fly" else Color.WHITE
	if _heart_pose_btn != null:
		_heart_pose_btn.modulate = Color(1.0, 0.90, 0.94, 1.0) if _active_pose == "heart" else Color.WHITE
	if _hop_btn != null:
		_hop_btn.modulate = Color(1.0, 0.94, 0.66, 1.0) if _active_pose == "hop" else Color.WHITE


func _normalize_yaw_deg(deg: int) -> int:
	var wrapped: int = posmod(deg, 360)
	return wrapped - 360 if wrapped > 180 else wrapped


func _rotate_photo_yaw(delta_deg: int) -> void:
	_apply_photo_yaw(_normalize_yaw_deg(_photo_yaw_deg + delta_deg))


func _apply_photo_yaw(deg: int) -> void:
	_photo_yaw_deg = _normalize_yaw_deg(deg)
	var p: PlayerPopushok = _get_active_player()
	if p != null and p.visual != null:
		if p.visual.has_method("set_photo_yaw"):
			p.visual.call("set_photo_yaw", deg_to_rad(float(_photo_yaw_deg)))
		elif _photo_yaw_deg != 0:
			p.visual.set_facing(-1.0 if _photo_yaw_deg < 0 else 1.0)
	_sync_controls_ui()


func _collect_nearby_npcs(origin: Vector2, radius: float) -> Array[NpcPopushok]:
	var found: Array[NpcPopushok] = []
	var main_node: Node = get_tree().root.get_node_or_null("Main") if get_tree().root != null else null
	if main_node == null:
		return found
	var stack: Array[Node] = [main_node]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is NpcPopushok:
			var npc: NpcPopushok = cur as NpcPopushok
			if npc.is_visible_in_tree() and npc.global_position.distance_to(origin) <= radius:
				found.append(npc)
		for ch: Node in cur.get_children():
			stack.append(ch)
	return found


func _encourage_nearby_npcs_for_photo(origin: Vector2, celebrate: bool = true) -> void:
	var npcs: Array[NpcPopushok] = _collect_nearby_npcs(origin, 240.0)
	for npc: NpcPopushok in npcs:
		if npc == null or not is_instance_valid(npc) or npc.visual == null:
			continue
		npc.visual.set_sleeping(false)
		npc.visual.set_facing(origin.x - npc.global_position.x)
		npc.visual.play_action("greet", 2.0)
		if celebrate and npc == _photo_companion and npc.visual.has_method("trigger_3d_spin"):
			npc.visual.call("trigger_3d_spin", 0.9, 1.0)


func _spawn_hearts_above_player() -> void:
	var p: PlayerPopushok = _get_active_player()
	if p == null:
		return
	if _active_heart_burst != null and is_instance_valid(_active_heart_burst):
		_active_heart_burst.queue_free()
	var burst := PixelHeartBurst.new()
	p.add_child(burst)
	_active_heart_burst = burst


func _trigger_pirouette_pose() -> void:
	_apply_pose("pirouette")


func _trigger_wings_pose() -> void:
	_apply_pose("fly")


func _trigger_heart_pose() -> void:
	_apply_pose("heart")


func _trigger_hop_pose() -> void:
	_apply_pose("hop")


func _toggle_bar_visibility() -> void:
	_bar_hidden_manual = not _bar_hidden_manual
	_sync_controls_ui()


func _cycle_pose() -> void:
	_active_pose_idx = (_active_pose_idx + 1) % POSE_SPECS.size()
	var pid := str(POSE_SPECS[_active_pose_idx].get("id", "smile"))
	_apply_pose(pid)


func _cycle_frame() -> void:
	_active_frame_idx = (_active_frame_idx + 1) % FRAME_ORDER.size()
	if _get_active_frame_id() == "prestige_gold" and not _is_prestige_frame_unlocked():
		EventBus.toast_message.emit("Золотая Корона Престижа — Откроется на Короне II!")
	_sync_controls_ui()


func _on_crown_prestige_up(_lvl: int) -> void:
	if visible:
		_sync_controls_ui()


func _get_crown_prestige_level() -> int:
	return FluffSystem.crown_prestige_level


func _is_prestige_frame_unlocked() -> bool:
	return FluffSystem.crown_prestige_level >= 1


func _cycle_filter() -> void:
	_active_filter_idx = (_active_filter_idx + 1) % FILTER_ORDER.size()
	_sync_controls_ui()


func _get_active_frame_id() -> String:
	return FRAME_ORDER[posmod(_active_frame_idx, FRAME_ORDER.size())]


func _get_active_filter_id() -> String:
	return FILTER_ORDER[posmod(_active_filter_idx, FILTER_ORDER.size())]


func _on_zoom_changed(val: float) -> void:
	_zoom_mult = clampf(val, 1.0, 2.2)
	_sync_zoom_label()
	if is_instance_valid(_saved_cam):
		_saved_cam.zoom = _saved_base_zoom * _zoom_mult


func _sync_zoom_label() -> void:
	if _zoom_lbl != null:
		_zoom_lbl.text = "%.2fx" % _zoom_mult


func _restore_camera_zoom() -> void:
	if is_instance_valid(_saved_cam):
		_saved_cam.zoom = _saved_base_zoom
	_saved_cam = null


func _get_active_player() -> PlayerPopushok:
	for p in get_tree().get_nodes_in_group("player"):
		if p != null and p is PlayerPopushok and (p as Node2D).is_visible_in_tree():
			return p as PlayerPopushok
	return null


func _get_active_companion() -> NpcPopushok:
	for c in get_tree().get_nodes_in_group("companions"):
		if c != null and c is NpcPopushok and (c as Node2D).is_visible_in_tree():
			return c as NpcPopushok
	return null


func _position_companion_for_photo() -> void:
	_photo_companion = _get_active_companion()
	var p := _get_active_player()
	if _photo_companion != null and is_instance_valid(_photo_companion) and p != null:
		_saved_companion_pos = _photo_companion.position
		_photo_companion.position = p.position + Vector2(22.0, 2.0)
		if _photo_companion.visual != null:
			_photo_companion.visual.is_moving = false
			_photo_companion.visual.set_facing(-1.0)
		_apply_pose_to_visual(_photo_companion.visual, _active_pose, false)


func _apply_pose_to_visual(vis: PopushokVisual, pose_id: String, with_audio: bool) -> void:
	if vis == null:
		return
	match pose_id:
		"smile":
			vis.set_sleeping(false)
			vis.set_flying(false)
			vis.clear_action()
		"puff":
			vis.set_sleeping(false)
			vis.set_flying(false)
			vis.clear_action()
			vis.trigger_puff(DataRegistry.loc("CHIRP_PUFF") if with_audio else "♥")
			if with_audio:
				AudioSystem.play_chirp("trepuh_state" if FluffSystem.is_trepuh_state() else "player_baby")
		"greet":
			vis.set_sleeping(false)
			vis.set_flying(false)
			vis.play_action("greet", 2.4)
		"sing":
			vis.set_sleeping(false)
			vis.set_flying(false)
			vis.play_action("sing", 2.4)
		"sleep":
			vis.clear_action()
			vis.set_sleeping(true)
		"fly":
			vis.set_sleeping(false)
			vis.clear_action()
			vis.set_flying(true)
			if with_audio:
				AudioSystem.play_chirp("player_baby")
		"pirouette":
			vis.set_sleeping(false)
			vis.set_flying(false)
			if vis.has_method("trigger_3d_spin"):
				vis.call("trigger_3d_spin", 1.0, 1.0)
			else:
				vis.play_action("skate_spin", 1.15)
			if with_audio:
				AudioSystem.play_chirp("player_baby")
		"heart":
			vis.set_sleeping(false)
			vis.set_flying(false)
			vis.play_action("greet", 2.4)
			if with_audio:
				AudioSystem.play_purr()
		"hop":
			vis.set_sleeping(false)
			vis.set_flying(false)
			vis.play_action("play", 1.6)
			if with_audio:
				AudioSystem.play_boing()


func _apply_pose(pose_id: String) -> void:
	_active_pose = pose_id
	for i in range(POSE_SPECS.size()):
		if str(POSE_SPECS[i].get("id", "")) == pose_id:
			_active_pose_idx = i
			break
	_pose_refresh_cd = 2.2
	var p: PlayerPopushok = _get_active_player()
	if p != null and p.visual != null:
		_apply_pose_to_visual(p.visual, pose_id, true)
		if pose_id == "pirouette":
			_encourage_nearby_npcs_for_photo(p.global_position, true)
		elif pose_id == "heart":
			_spawn_hearts_above_player()
			_encourage_nearby_npcs_for_photo(p.global_position, false)
	var comp: NpcPopushok = _photo_companion if (_photo_companion != null and is_instance_valid(_photo_companion)) else _get_active_companion()
	if comp != null and comp.visual != null:
		_apply_pose_to_visual(comp.visual, pose_id, false)
	_sync_controls_ui()


func _restore_player_pose() -> void:
	var p: PlayerPopushok = _get_active_player()
	if p != null and p.visual != null:
		if p.visual.has_method("clear_photo_yaw"):
			p.visual.call("clear_photo_yaw")
		p.visual.clear_action()
		p.visual.set_sleeping(p.is_napping or p.is_in_bed)
		p.visual.set_flying(p.is_flying)
	if _photo_companion != null and is_instance_valid(_photo_companion):
		if _photo_companion.visual != null:
			if _photo_companion.visual.has_method("clear_photo_yaw"):
				_photo_companion.visual.call("clear_photo_yaw")
			_photo_companion.visual.clear_action()
			_photo_companion.visual.set_sleeping(false)
			_photo_companion.visual.set_flying(p != null and p.is_flying)
		_photo_companion.position = _saved_companion_pos
	_photo_companion = null


func _detect_current_zone() -> String:
	var root := get_tree().root
	if root != null:
		if root.get_node_or_null("Main/EndlessBurrowsScene") != null:
			return "endless_burrows"
		if root.get_node_or_null("Main/UndergroundDungeonScene") != null:
			return "underground_dungeon"
		if root.get_node_or_null("Main/DragonCastleScene") != null:
			return "dragon_castle"
		if root.get_node_or_null("Main/SeaGrottoScene") != null:
			return "sea_grotto"
		if root.get_node_or_null("Main/CrystalShoreScene") != null:
			return "crystal_shore"
		if root.get_node_or_null("Main/BrambleThicketScene") != null:
			return "bramble_thicket"
		if root.get_node_or_null("Main/MagicMarshesScene") != null:
			return "magic_marshes"
		if root.get_node_or_null("Main/SnowPeaksScene") != null:
			return "snow_peaks"
		if root.get_node_or_null("Main/GladeNestScene") != null:
			return "glade_nest"
		if root.get_node_or_null("Main/NestInteriorScene") != null:
			return "nest_interior"
		if root.get_node_or_null("Main/HozyaiskayaYard") != null:
			return "hozyaiskaya_yard"
		if root.get_node_or_null("Main/HumanEdgeScene") != null:
			return "human_edge"
		if root.get_node_or_null("Main/SchoolClassroomScene") != null:
			return "school_classroom"
		if root.get_node_or_null("Main/PopuhovoVillage") != null or root.get_node_or_null("Main/PopuhovoVillageScene") != null:
			return "village"
	return _current_zone_id


func _get_zone_title(zone_id: String) -> String:
	return str(ZONE_TITLES.get(zone_id, "Деревня Попухово"))


func _capture_photo() -> void:
	capture_photo()


func capture_photo() -> void:
	if _is_capturing or not visible:
		return
	_is_capturing = true

	var prev_bar_vis: bool = _bottom_bar.visible if _bottom_bar != null else false
	var prev_pill_vis: bool = _show_bar_pill.visible if _show_bar_pill != null else false
	var prev_frame_id: String = _frame_canvas.frame_id if _frame_canvas != null else "none"
	var hide_locked_prestige: bool = prev_frame_id == "prestige_gold" and not _is_prestige_frame_unlocked()
	if _bottom_bar != null:
		_bottom_bar.visible = false
	if _show_bar_pill != null:
		_show_bar_pill.visible = false
	if _frame_canvas != null:
		if hide_locked_prestige:
			_frame_canvas.frame_id = "none"
		_frame_canvas.bar_visible = false
		_frame_canvas.refresh_visuals()
	if _sticker_layer != null:
		_sticker_layer.capture_clean = true
		_sticker_layer.queue_redraw()

	await get_tree().process_frame
	await get_tree().process_frame
	if not is_inside_tree():
		if _sticker_layer != null:
			_sticker_layer.capture_clean = false
		_is_capturing = false
		return

	var uid: String = "photo_%d_%d" % [Time.get_ticks_msec(), FluffSystem.photo_count_total + 1]
	var saved_path: String = ""
	var is_web: bool = OS.has_feature("web")

	if DisplayServer.get_name() != "headless":
		var vp_tex: ViewportTexture = get_viewport().get_texture()
		if vp_tex != null:
			var img: Image = vp_tex.get_image()
			if img != null and not img.is_empty():
				var thumb_img: Image = img.duplicate() as Image
				if thumb_img != null and not thumb_img.is_empty():
					thumb_img.resize(320, 180, Image.INTERPOLATE_BILINEAR)
					var thumb_tex: ImageTexture = ImageTexture.create_from_image(thumb_img)
					if thumb_tex != null:
						FluffSystem.register_photo_texture(uid, thumb_tex)
				if not is_web:
					var mk_err: Error = DirAccess.make_dir_recursive_absolute("user://photos")
					if mk_err == OK:
						var unix_ts: int = int(Time.get_unix_time_from_system())
						var file_path: String = "user://photos/popuhovo_%d.png" % unix_ts
						var suffix: int = 1
						while FileAccess.file_exists(file_path):
							file_path = "user://photos/popuhovo_%d_%d.png" % [unix_ts, suffix]
							suffix += 1
						if img.save_png(file_path) == OK:
							saved_path = file_path

	if _shutter_flash != null:
		_shutter_flash.visible = true
		_shutter_flash.color = Color(1.0, 0.99, 0.95, 0.85)
		var tw := create_tween()
		tw.tween_property(_shutter_flash, "color:a", 0.0, 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func() -> void:
			if is_instance_valid(_shutter_flash):
				_shutter_flash.visible = false
		)

	if AudioSystem.has_method("play_camera_shutter"):
		AudioSystem.call("play_camera_shutter")
	else:
		AudioSystem.play_ui_click()

	var zone_id: String = _detect_current_zone()
	var season_id: String = TimeSystem.season_id if TimeSystem != null else "summer"
	var frame_id: String = "none" if hide_locked_prestige else _get_active_frame_id()
	var filter_id: String = _get_active_filter_id()
	var sticker_id: String = _sticker_layer.get_primary_sticker_id() if _sticker_layer != null else _active_sticker_id
	var sticker_count: int = _sticker_layer.get_sticker_count() if _sticker_layer != null else 0
	var pose_title: String = _active_pose
	for pspec: Dictionary in POSE_SPECS:
		if str(pspec.get("id", "")) == _active_pose:
			pose_title = str(pspec.get("title", _active_pose))
			break

	FluffSystem.record_photo_memory({
		"uid": uid,
		"path": saved_path,
		"zone": zone_id,
		"phase": TimeSystem.get_phase(),
		"season": season_id,
		"pose": _active_pose,
		"yaw_deg": _photo_yaw_deg,
		"frame": frame_id,
		"filter": filter_id,
		"sticker": sticker_id,
		"caption": "%s · %s" % [_get_zone_title(zone_id), pose_title],
		"timestamp": Time.get_datetime_string_from_system(false, true),
	})
	if not FluffSystem.photo_album.is_empty():
		FluffSystem.photo_album[0]["filter_id"] = filter_id
		FluffSystem.photo_album[0]["sticker_count"] = sticker_count

	if _sticker_layer != null:
		_sticker_layer.capture_clean = false
		_sticker_layer.queue_redraw()
	if _bottom_bar != null:
		_bottom_bar.visible = prev_bar_vis
	if _show_bar_pill != null:
		_show_bar_pill.visible = prev_pill_vis
	if _frame_canvas != null:
		if hide_locked_prestige:
			_frame_canvas.frame_id = prev_frame_id
		_frame_canvas.bar_visible = prev_bar_vis
		_frame_canvas.refresh_visuals()

	EventBus.toast_message.emit("★ Снимок сохранён в Фотоальбом!")
	_is_capturing = false


func _process(delta: float) -> void:
	if not visible:
		return
	_clock += delta
	if _frame_canvas != null and _frame_canvas.frame_id != "none":
		_frame_canvas.clock = _clock
		_frame_canvas.queue_redraw()
	if _filter_overlay != null and _filter_overlay.filter_id in ["golden", "aurora"]:
		_filter_overlay.clock = _clock
		_filter_overlay.queue_redraw()
	if _active_pose in ["greet", "sing", "heart"]:
		_pose_refresh_cd -= delta
		if _pose_refresh_cd <= 0.0:
			_pose_refresh_cd = 2.2
			var p := _get_active_player()
			var act: String = "greet" if _active_pose == "heart" else _active_pose
			if p != null and p.visual != null:
				p.visual.play_action(act, 2.4)
			if _photo_companion != null and is_instance_valid(_photo_companion) and _photo_companion.visual != null:
				_photo_companion.visual.play_action(act, 2.4)
