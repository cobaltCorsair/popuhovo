class_name AlbumModal
extends Control

## Birch-bark Popuhovo Album & Encyclopedia Modal with 3 tabs:
## 1) Наклейки (16 Achievements with category filters & progress bars)
## 2) Коллекции (Berries & Forage, Dishes & Remedies, Wild Trepuhs, Moon Moths, Wardrobe)
## 3) Фотоальбом (Captured Photo Mode memories + storybook postcard fallback previews)

const TAB_STICKERS := 0
const TAB_COLLECTIONS := 1
const TAB_PHOTOS := 2

const PANEL_SIZE := Vector2(980.0, 620.0)
const ICON_CAMERA_PATH := "res://assets/original/ui/icon_hud_camera.png"

const TEX_FISHING_SHELL_BADGE: Texture2D = preload("res://assets/original/ui/fishing_shell_badge.png")
const PHOTO_STICKER_TEXTURES: Dictionary = {
	"crown": preload("res://assets/original/ui/photo_sticker_crown.png"),
	"heart": preload("res://assets/original/ui/photo_sticker_heart.png"),
	"snowflake": preload("res://assets/original/ui/photo_sticker_snowflake.png"),
	"belyash": preload("res://assets/original/icons/item_belyash_hot.png"),
	"berries": preload("res://assets/original/ui/photo_sticker_berries.png"),
	"moon": preload("res://assets/original/ui/photo_sticker_moon.png"),
	"paw": preload("res://assets/original/ui/photo_sticker_paw.png"),
	"teacup": preload("res://assets/original/ui/photo_sticker_teacup.png"),
	"lantern": preload("res://assets/original/ui/photo_sticker_lantern.png"),
}
const TEX_STAR_TROPHY: Texture2D = preload("res://assets/original/icons/icon_star_trophy.png")
const TEX_DEEP_RELIC_LANTERN: Texture2D = preload("res://assets/original/icons/icon_deep_relic_lantern.png")
const TEX_DEEP_RELIC_CROWN: Texture2D = preload("res://assets/original/icons/icon_deep_relic_crown.png")
const TEX_DEEP_RELIC_MUSICBOX: Texture2D = preload("res://assets/original/icons/icon_deep_relic_musicbox.png")
const TEX_STAR_BERRY_GOLD: Texture2D = preload("res://assets/original/icons/icon_star_berry_gold.png")
const TEX_PUH_GAZETTE: Texture2D = preload("res://assets/original/icons/icon_puh_gazette.png")
const TEX_BABY_RATTLE: Texture2D = preload("res://assets/original/icons/icon_baby_rattle.png")
const TEX_NEST_GUEST_TEA: Texture2D = preload("res://assets/original/icons/icon_nest_guest_tea.png")
const TEX_PUHPIX_BADGE: Texture2D = preload("res://assets/original/icons/icon_puhpix_badge.png")
const TEX_THEATER_POSTER: Texture2D = preload("res://assets/original/icons/icon_theater_poster.png")
const TEX_PUHTESTAT: Texture2D = preload("res://assets/original/icons/icon_puhtestat.png")
const TEX_LARN_STORYBOOK: Texture2D = preload("res://assets/original/icons/icon_larn_storybook.png")
const TEX_SEA_SHELL_PEARL: Texture2D = preload("res://assets/original/icons/icon_sea_shell_pearl.png")
const TEX_ICE_SKATES: Texture2D = preload("res://assets/original/icons/icon_ice_skates.png")
const TEX_WT_ICONS: Dictionary = {
	"wt_dew_carp": preload("res://assets/original/icons/wt_dew_carp.png"),
	"wt_lily_frog": preload("res://assets/original/icons/wt_lily_frog.png"),
	"wt_moss_bottle": preload("res://assets/original/icons/wt_moss_bottle.png"),
	"wt_moon_lotus": preload("res://assets/original/icons/wt_moon_lotus.png"),
	"wt_crystal_fish": preload("res://assets/original/icons/wt_crystal_fish.png"),
	"wt_pearl_shell": preload("res://assets/original/icons/wt_pearl_shell.png"),
	"wt_star_seahorse": preload("res://assets/original/icons/wt_star_seahorse.png"),
	"wt_aurora_amber": preload("res://assets/original/icons/wt_aurora_amber.png"),
}

const CATEGORY_SPECS := [
	["all", "Все"],
	["story", "Сюжет"],
	["craft", "Ремёсла"],
	["social", "Друзья"],
	["play", "Игры"],
]

const ZONE_NAMES := {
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

const ZONE_SHORT_NAMES := {
	"village": "Попухово",
	"underground_dungeon": "Подземелье",
	"endless_burrows": "Корневые Норы",
	"glade_nest": "Гнёздышко",
	"nest_interior": "В гнёздышке",
	"crystal_shore": "Хруст. берег",
	"sea_grotto": "Морской грот",
	"bramble_thicket": "Терновая чаща",
	"magic_marshes": "Болота",
	"snow_peaks": "Снежные пики",
	"dragon_castle": "Замок Дракона",
	"hozyaiskaya_yard": "Хозяйский двор",
	"human_edge": "Граница Миров",
	"school_classroom": "Школа",
}

const SEASON_NAMES := {
	"spring": "Весна",
	"summer": "Лето",
	"autumn": "Осень",
	"winter": "Зима",
}

const ENDLESS_TREASURY_ITEMS: Array[Dictionary] = [
	{
		"id": "deep_relic_lantern",
		"name": "Фонарь Корневых Глубин",
		"rarity": "реликвия",
		"desc": "Древний кристальный фонарик первооткрывателей; мягко озаряет глубочайшие корни.",
		"tex": TEX_DEEP_RELIC_LANTERN,
	},
	{
		"id": "deep_relic_crown",
		"name": "Древняя Корневая Корона",
		"rarity": "реликвия",
		"desc": "Венец хранителей подземных ярусов, сплетённый из золотых корней и кварца.",
		"tex": TEX_DEEP_RELIC_CROWN,
	},
	{
		"id": "deep_relic_musicbox",
		"name": "Шкатулка Глубинного Эха",
		"rarity": "реликвия",
		"desc": "Поющая шкатулка самоцветных нор, хранящая тихую колыбельную подземелий.",
		"tex": TEX_DEEP_RELIC_MUSICBOX,
	},
	{
		"id": "star_golden_berry",
		"name": "Сияющая звёздная ягода ★★★",
		"rarity": "звёздная",
		"desc": "Редчайшая золотая ягодка высшего сияния ★★★, дарующая звёздный блеск шёрстке.",
		"tex": TEX_STAR_BERRY_GOLD,
	},
]

const PHASE_NAMES := {
	"morning": "Утро",
	"day": "День",
	"evening": "Вечер",
	"night": "Ночь",
}

const POSE_NAMES := {
	"smile": "Улыбка",
	"idle": "Улыбка",
	"puff": "Пух!",
	"greet": "Привет",
	"sing": "Пение",
	"sleep": "Дрёма",
	"fly": "Взмах крыльев",
	"pirouette": "Пируэт кругом",
	"heart": "Сердечко",
	"hop": "Прыжок",
}

const FRAME_NAMES := {
	"oak_postcard": "Дубовая открытка",
	"oak": "Дуб и плющ",
	"spring_blossom": "Весенняя сирень",
	"summer_berry": "Летняя ягодка",
	"autumn_maple": "Осенний клён",
	"winter_frost": "Зимний иней",
	"castle": "Замок Дракона",
	"rainbow": "Радужный купол",
	"rainbow_dome": "Радужный купол",
	"starfall": "Звёздная ночь",
	"starfall_night": "Звездопад",
	"puhsteval": "Пухстеваль",
	"prestige_gold": "Золотая Корона Престижа",
	"none": "Без рамки",
}

const STICKER_NAMES := {
	"crown": "Корона",
	"snowflake": "Снежинка",
	"heart": "Сердечко",
	"belyash": "Беляш",
	"star": "Звезда",
	"note": "Нотка",
	"berries": "Ягодки",
	"moon": "Луна",
	"paw": "Лапка",
	"teacup": "Чашечка",
	"lantern": "Фонарик",
}


static func _get_photo_sticker_texture(sticker_id: String) -> Texture2D:
	if sticker_id.is_empty() or sticker_id == "none":
		return null
	if sticker_id == "star":
		return PhotoModeOverlay.get_star_sticker_texture()
	if sticker_id == "note":
		return PhotoModeOverlay.get_note_sticker_texture()
	var tex_raw: Variant = PHOTO_STICKER_TEXTURES.get(sticker_id, null)
	return tex_raw as Texture2D if tex_raw is Texture2D else null


class WardrobeIconControl extends Control:
	var item_id: String = ""
	var clock: float = 0.0
	var locked: bool = false:
		set(val):
			locked = val
			modulate = Color(0.16, 0.13, 0.12, 0.42) if locked else Color.WHITE

	func _init() -> void:
		custom_minimum_size = Vector2(46, 46)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		WardrobeArt.draw_item_icon(self, item_id, size, clock)


class MothBadgeCanvas extends Control:
	var wing_color: Color = Color("#a2f6ff")
	var accent_color: Color = Color("#ffffff")
	var caught: bool = false
	var clock: float = 0.0

	func _init() -> void:
		custom_minimum_size = Vector2(44, 44)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		var c := size * 0.5
		var w_col := wing_color if caught else Color(0.24, 0.20, 0.18, 0.55)
		var a_col := accent_color if caught else Color(0.36, 0.30, 0.26, 0.50)
		var body_col := Color(0.14, 0.16, 0.24, 0.95) if caught else Color(0.18, 0.14, 0.12, 0.55)
		if caught:
			draw_circle(c, 18.0, Color(w_col.r, w_col.g, w_col.b, 0.22))
		var flap := (0.78 + 0.22 * absf(sin(clock * 5.0))) if caught else 0.72
		var wx := 11.0 * flap
		draw_rect(Rect2(floorf(c.x - wx - 2.0), floorf(c.y - 8.0), ceilf(wx), 10.0), w_col)
		draw_rect(Rect2(floorf(c.x + 2.0), floorf(c.y - 8.0), ceilf(wx), 10.0), w_col)
		draw_rect(Rect2(floorf(c.x - wx * 0.72 - 1.0), floorf(c.y + 2.0), ceilf(wx * 0.68), 6.0), w_col)
		draw_rect(Rect2(floorf(c.x + 1.0), floorf(c.y + 2.0), ceilf(wx * 0.68), 6.0), w_col)
		draw_rect(Rect2(floorf(c.x - wx * 0.62 - 1.0), floorf(c.y - 5.0), 3.0, 3.0), a_col)
		draw_rect(Rect2(floorf(c.x + wx * 0.62 - 2.0), floorf(c.y - 5.0), 3.0, 3.0), a_col)
		draw_rect(Rect2(floorf(c.x - 1.5), floorf(c.y - 6.0), 3.0, 12.0), body_col)
		draw_line(c + Vector2(-1.0, -6.0), c + Vector2(-4.0, -10.0), a_col, 1.5)
		draw_line(c + Vector2(1.0, -6.0), c + Vector2(4.0, -10.0), a_col, 1.5)


class PostcardPreviewCanvas extends Control:
	var photo_texture: Texture2D = null
	var zone_id: String = "village"
	var phase_id: String = "day"
	var season_id: String = "summer"
	var pose_id: String = "smile"
	var frame_id: String = "oak_postcard"
	var sticker_id: String = ""
	var sticker_texture: Texture2D = null
	var is_wall_pinned: bool = false

	func _init() -> void:
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), maxf(1.0, floorf(w)), maxf(1.0, floorf(h))), col)

	func _draw_aspect_covered(tex: Texture2D, target_size: Vector2) -> void:
		var ts: Vector2 = tex.get_size()
		if ts.x <= 1.0 or ts.y <= 1.0:
			draw_texture_rect(tex, Rect2(Vector2.ZERO, target_size), false)
			return
		var target_aspect: float = target_size.x / maxf(1.0, target_size.y)
		var tex_aspect: float = ts.x / ts.y
		var src_rect: Rect2 = Rect2(Vector2.ZERO, ts)
		if tex_aspect > target_aspect:
			var crop_w: float = ts.y * target_aspect
			src_rect = Rect2((ts.x - crop_w) * 0.5, 0.0, crop_w, ts.y)
		elif tex_aspect < target_aspect:
			var crop_h: float = ts.x / target_aspect
			src_rect = Rect2(0.0, (ts.y - crop_h) * 0.5, ts.x, crop_h)
		draw_texture_rect_region(tex, Rect2(Vector2.ZERO, target_size), src_rect)

	func _draw_fallback_postcard(s: Vector2) -> void:
		var w: float = s.x
		var h: float = s.y

		var sky_col := Color(0.58, 0.84, 0.98, 1.0)
		var hill_back := Color(0.42, 0.70, 0.44, 1.0)
		var hill_front := Color(0.32, 0.58, 0.34, 1.0)
		if phase_id == "morning":
			sky_col = Color(0.98, 0.84, 0.70, 1.0)
		elif phase_id == "evening":
			sky_col = Color(0.86, 0.56, 0.64, 1.0)
			hill_back = Color(0.34, 0.46, 0.36, 1.0)
			hill_front = Color(0.24, 0.36, 0.28, 1.0)
		elif phase_id == "night":
			sky_col = Color(0.14, 0.18, 0.36, 1.0)
			hill_back = Color(0.15, 0.28, 0.26, 1.0)
			hill_front = Color(0.10, 0.20, 0.20, 1.0)

		if season_id == "winter" and zone_id in ["village", "glade_nest", "hozyaiskaya_yard"]:
			hill_back = Color(0.76, 0.86, 0.96, 1.0) if phase_id != "night" else Color(0.26, 0.34, 0.50, 1.0)
			hill_front = Color(0.90, 0.95, 1.0, 1.0) if phase_id != "night" else Color(0.34, 0.44, 0.62, 1.0)
		elif season_id == "autumn" and zone_id in ["village", "glade_nest", "hozyaiskaya_yard"]:
			hill_back = Color(0.76, 0.48, 0.24, 1.0) if phase_id != "night" else Color(0.34, 0.22, 0.18, 1.0)
			hill_front = Color(0.64, 0.36, 0.18, 1.0) if phase_id != "night" else Color(0.26, 0.16, 0.14, 1.0)
		elif season_id == "spring" and zone_id in ["village", "glade_nest", "hozyaiskaya_yard"]:
			hill_back = Color(0.56, 0.78, 0.54, 1.0) if phase_id != "night" else Color(0.22, 0.34, 0.32, 1.0)
			hill_front = Color(0.44, 0.70, 0.44, 1.0) if phase_id != "night" else Color(0.16, 0.28, 0.26, 1.0)

		if zone_id == "snow_peaks":
			hill_back = Color(0.76, 0.86, 0.96, 1.0) if phase_id != "night" else Color(0.26, 0.34, 0.50, 1.0)
			hill_front = Color(0.90, 0.95, 1.0, 1.0) if phase_id != "night" else Color(0.34, 0.44, 0.62, 1.0)
		elif zone_id == "magic_marshes":
			hill_back = Color(0.22, 0.44, 0.40, 1.0)
			hill_front = Color(0.16, 0.34, 0.32, 1.0)
		elif zone_id == "crystal_shore":
			hill_back = Color(0.36, 0.68, 0.78, 1.0)
			hill_front = Color(0.46, 0.74, 0.48, 1.0)
		elif zone_id == "sea_grotto":
			sky_col = Color(0.14, 0.56, 0.68, 1.0) if phase_id != "night" else Color(0.08, 0.24, 0.38, 1.0)
			hill_back = Color(0.18, 0.66, 0.64, 1.0)
			hill_front = Color(0.86, 0.48, 0.44, 1.0)
		elif zone_id == "bramble_thicket":
			hill_back = Color(0.28, 0.36, 0.24, 1.0)
			hill_front = Color(0.20, 0.28, 0.18, 1.0)
		elif zone_id == "underground_dungeon":
			sky_col = Color(0.11, 0.13, 0.25, 1.0)
			hill_back = Color(0.15, 0.32, 0.30, 1.0)
			hill_front = Color(0.10, 0.22, 0.22, 1.0)
		elif zone_id == "endless_burrows":
			sky_col = Color(0.08, 0.08, 0.24, 1.0)
			hill_back = Color(0.18, 0.16, 0.42, 1.0)
			hill_front = Color(0.11, 0.22, 0.36, 1.0)
		elif zone_id == "dragon_castle":
			sky_col = Color(0.22, 0.16, 0.36, 1.0)
			hill_back = Color(0.36, 0.28, 0.48, 1.0)
			hill_front = Color(0.28, 0.20, 0.36, 1.0)

		draw_rect(Rect2(Vector2.ZERO, s), sky_col)
		if zone_id == "underground_dungeon":
			draw_circle(Vector2(w * 0.78, h * 0.26), 17.0, Color(0.32, 0.90, 0.74, 0.22))
			draw_circle(Vector2(w * 0.78, h * 0.26), 8.5, Color(0.98, 0.88, 0.44, 0.82))
			for i in range(7):
				var sx: float = 18.0 + float(i) * 30.0
				var sy: float = 14.0 + float((i * 19) % 30)
				var scol: Color = Color(0.46, 0.96, 0.84, 0.84) if (i % 2 == 0) else Color(1.0, 0.88, 0.46, 0.82)
				draw_rect(Rect2(sx, sy, 2.5, 2.5), scol)
		elif zone_id == "endless_burrows":
			draw_circle(Vector2(w * 0.76, h * 0.26), 22.0, Color(0.56, 0.42, 0.98, 0.24))
			draw_circle(Vector2(w * 0.76, h * 0.26), 11.0, Color(0.46, 0.94, 0.98, 0.44))
			draw_circle(Vector2(w * 0.76, h * 0.26), 5.5, Color(1.0, 0.92, 0.56, 0.92))
			for i in range(9):
				var sx: float = 14.0 + float(i) * 24.0
				var sy: float = 10.0 + float((i * 23) % 34)
				var scol: Color = Color(0.68, 0.54, 1.0, 0.88) if (i % 3 == 0) else (Color(0.48, 0.96, 0.96, 0.86) if (i % 3 == 1) else Color(1.0, 0.90, 0.48, 0.90))
				draw_rect(Rect2(sx, sy, 2.5, 2.5), scol)
		elif zone_id == "sea_grotto":
			draw_polygon(
				PackedVector2Array([Vector2(w * 0.22, 0.0), Vector2(w * 0.38, 0.0), Vector2(w * 0.26, h * 0.72), Vector2(w * 0.08, h * 0.72)]),
				PackedColorArray([Color(0.64, 0.98, 0.96, 0.24), Color(0.64, 0.98, 0.96, 0.24), Color(0.64, 0.98, 0.96, 0.0), Color(0.64, 0.98, 0.96, 0.0)])
			)
			draw_polygon(
				PackedVector2Array([Vector2(w * 0.60, 0.0), Vector2(w * 0.78, 0.0), Vector2(w * 0.66, h * 0.76), Vector2(w * 0.48, h * 0.76)]),
				PackedColorArray([Color(0.72, 1.0, 0.96, 0.22), Color(0.72, 1.0, 0.96, 0.22), Color(0.72, 1.0, 0.96, 0.0), Color(0.72, 1.0, 0.96, 0.0)])
			)
			draw_circle(Vector2(w * 0.76, h * 0.24), 14.0, Color(0.98, 0.94, 0.84, 0.26))
			draw_circle(Vector2(w * 0.76, h * 0.24), 6.5, Color(1.0, 0.96, 0.88, 0.78))
			for i in range(8):
				var bx: float = 16.0 + float(i) * 26.0
				var by: float = 14.0 + float((i * 17) % 44)
				var bcol: Color = Color(0.82, 1.0, 1.0, 0.76) if (i % 2 == 0) else Color(1.0, 0.78, 0.72, 0.74)
				draw_circle(Vector2(bx, by), 2.2, bcol)
		elif phase_id == "night":
			draw_circle(Vector2(w * 0.80, h * 0.22), 10.0, Color(1.0, 0.96, 0.78, 0.9))
			for i in range(6):
				draw_rect(Rect2(20.0 + float(i) * 34.0, 14.0 + float(i % 2) * 12.0, 2.0, 2.0), Color(1.0, 0.98, 0.88, 0.8))
		else:
			draw_circle(Vector2(w * 0.80, h * 0.22), 12.0, Color(1.0, 0.92, 0.52, 0.85))

		draw_circle(Vector2(w * 0.24, h * 0.96), w * 0.45, hill_back)
		draw_circle(Vector2(w * 0.76, h * 0.98), w * 0.48, hill_front)
		draw_rect(Rect2(0.0, h * 0.68, w, h * 0.32), hill_front)

		# Cozy miniature Popushok silhouette in center
		var pc := Vector2(w * 0.5, h * 0.64)
		if pose_id == "fly" or pose_id == "hop":
			pc.y -= 14.0
		draw_circle(pc + Vector2(0.0, 10.0), 11.0, Color(0.10, 0.12, 0.10, 0.24))
		draw_circle(pc, 13.0, Color(0.32, 0.30, 0.40, 1.0))
		draw_circle(pc + Vector2(-5.0, -10.0), 4.0, Color(0.32, 0.30, 0.40, 1.0))
		draw_circle(pc + Vector2(5.0, -10.0), 4.0, Color(0.32, 0.30, 0.40, 1.0))
		draw_rect(Rect2(pc.x - 4.0, pc.y - 16.0, 8.0, 4.0), Color(0.98, 0.84, 0.34, 1.0))
		if pose_id == "sleep":
			draw_line(pc + Vector2(-6.0, -1.0), pc + Vector2(-2.0, -1.0), Color(1.0, 0.95, 0.88, 1.0), 1.5)
			draw_line(pc + Vector2(2.0, -1.0), pc + Vector2(6.0, -1.0), Color(1.0, 0.95, 0.88, 1.0), 1.5)
		else:
			draw_circle(pc + Vector2(-4.0, -1.0), 2.0, Color(1.0, 0.88, 0.38, 1.0))
			draw_circle(pc + Vector2(4.0, -1.0), 2.0, Color(1.0, 0.88, 0.38, 1.0))

	func _draw_frame_overlay(s: Vector2) -> void:
		var w: float = s.x
		var h: float = s.y
		var corners: Array[Vector2] = [
			Vector2(10.0, 10.0),
			Vector2(w - 10.0, 10.0),
			Vector2(10.0, h - 10.0),
			Vector2(w - 10.0, h - 10.0),
		]
		match frame_id:
			"oak_postcard", "oak":
				draw_rect(Rect2(0.0, 0.0, w, h), Color("7a4920"), false, 6.0)
				draw_rect(Rect2(3.0, 3.0, w - 6.0, h - 6.0), Color("d4a054"), false, 2.0)
			"spring_blossom":
				draw_rect(Rect2(0.0, 0.0, w, h), Color("#7E543B"), false, 6.0)
				draw_rect(Rect2(3.0, 3.0, w - 6.0, h - 6.0), Color("#F2C4E4"), false, 2.0)
				for cp: Vector2 in corners:
					_px(cp.x - 5.0, cp.y - 3.0, 10.0, 6.0, Color("#F6A4CE"))
					_px(cp.x - 3.0, cp.y - 5.0, 6.0, 10.0, Color("#D69EF6"))
					_px(cp.x - 2.0, cp.y - 2.0, 4.0, 4.0, Color("#FFE264"))
			"summer_berry":
				draw_rect(Rect2(0.0, 0.0, w, h), Color("#A86022"), false, 6.0)
				draw_rect(Rect2(3.0, 3.0, w - 6.0, h - 6.0), Color("#FFE896"), false, 2.0)
				for cp: Vector2 in corners:
					_px(cp.x - 4.0, cp.y - 4.0, 8.0, 3.0, Color("#4AA83E"))
					_px(cp.x - 4.0, cp.y - 1.0, 8.0, 6.0, Color("#DC2A42"))
					_px(cp.x - 2.0, cp.y + 1.0, 2.0, 2.0, Color("#FFE882"))
			"autumn_maple":
				draw_rect(Rect2(0.0, 0.0, w, h), Color("#6E3618"), false, 6.0)
				draw_rect(Rect2(3.0, 3.0, w - 6.0, h - 6.0), Color("#F2A83C"), false, 2.0)
				for cp: Vector2 in corners:
					draw_circle(cp, 8.0, Color(1.0, 0.78, 0.28, 0.28))
					_px(cp.x - 5.0, cp.y - 2.0, 10.0, 4.0, Color("#D43822"))
					_px(cp.x - 2.0, cp.y - 5.0, 4.0, 10.0, Color("#F28224"))
					_px(cp.x - 2.0, cp.y - 2.0, 4.0, 4.0, Color("#FFE678"))
			"winter_frost":
				draw_rect(Rect2(0.0, 0.0, w, h), Color("#4674A0"), false, 6.0)
				draw_rect(Rect2(3.0, 3.0, w - 6.0, h - 6.0), Color("#CBEFFF"), false, 2.0)
				for ix in range(1, 8):
					var x_pos: float = lerpf(24.0, w - 24.0, float(ix) / 8.0)
					_px(x_pos - 1.0, 5.0, 2.0, 5.0 + float((ix * 3) % 4), Color("#B8EBFF", 0.85))
				for cp: Vector2 in corners:
					_px(cp.x - 1.0, cp.y - 5.0, 2.0, 10.0, Color("#FFFFFF"))
					_px(cp.x - 5.0, cp.y - 1.0, 10.0, 2.0, Color("#FFFFFF"))
					_px(cp.x - 3.0, cp.y - 3.0, 6.0, 6.0, Color("#96DCFA", 0.72))
			"castle":
				draw_rect(Rect2(0.0, 0.0, w, h), Color("#3b2248"), false, 6.0)
				draw_rect(Rect2(3.0, 3.0, w - 6.0, h - 6.0), Color("#e0ad46"), false, 2.0)
			"rainbow", "rainbow_dome":
				draw_rect(Rect2(0.0, 0.0, w, h), Color(0.98, 0.64, 0.84, 0.90), false, 5.0)
				draw_rect(Rect2(4.0, 4.0, w - 8.0, h - 8.0), Color(0.58, 0.92, 1.0, 0.80), false, 2.0)
			"starfall", "starfall_night":
				draw_rect(Rect2(0.0, 0.0, w, h), Color(0.16, 0.14, 0.38, 0.95), false, 6.0)
				draw_rect(Rect2(4.0, 4.0, w - 8.0, h - 8.0), Color(0.98, 0.88, 0.46, 0.75), false, 1.5)
			"puhsteval":
				draw_rect(Rect2(0.0, 0.0, w, h), Color("c4384e"), false, 5.0)
				draw_rect(Rect2(4.0, 4.0, w - 8.0, h - 8.0), Color("f4c446"), false, 2.0)
			"prestige_gold":
				draw_rect(Rect2(0.0, 0.0, w, h), Color("#9c630c"), false, 6.0)
				draw_rect(Rect2(3.0, 3.0, w - 6.0, h - 6.0), Color("#f8d85c"), false, 2.5)
				draw_rect(Rect2(6.0, 6.0, w - 12.0, h - 12.0), Color("#fff4be"), false, 1.0)

	func _draw() -> void:
		var s: Vector2 = size
		if s.x <= 4.0 or s.y <= 4.0:
			return
		if photo_texture != null:
			_draw_aspect_covered(photo_texture, s)
		else:
			_draw_fallback_postcard(s)

		_draw_frame_overlay(s)

		# Clean overlaid 16-bit sticker badge in top-right corner
		if sticker_texture != null:
			var badge_dim: float = 34.0 if s.y >= 220.0 else 24.0
			var margin: float = 10.0 if s.y >= 220.0 else 7.0
			var bx: float = floorf(s.x - badge_dim - margin)
			var by: float = floorf(margin)
			var bc: Vector2 = Vector2(bx + badge_dim * 0.5, by + badge_dim * 0.5)
			draw_circle(bc, badge_dim * 0.58, Color(0.18, 0.10, 0.04, 0.55))
			draw_circle(bc, badge_dim * 0.52, Color(0.99, 0.95, 0.84, 0.92))
			draw_arc(bc, badge_dim * 0.52, 0.0, TAU, 20, Color("#C9963A"), 1.5)
			draw_texture_rect(sticker_texture, Rect2(bx + 2.0, by + 2.0, badge_dim - 4.0, badge_dim - 4.0), false)

		# Subtle gold corner accent when pinned on the Nest wall
		if is_wall_pinned:
			draw_rect(Rect2(1.0, 1.0, s.x - 2.0, s.y - 2.0), Color("#F8D452", 0.78), false, 2.0)
			var pc_x: float = 12.0
			var pc_y: float = 12.0
			draw_circle(Vector2(pc_x, pc_y), 8.0, Color("#3A2006", 0.72))
			draw_circle(Vector2(pc_x, pc_y), 6.5, Color("#FFE26A", 0.98))
			_px(pc_x - 1.0, pc_y - 3.0, 2.0, 6.0, Color("#FFFCE0"))
			_px(pc_x - 3.0, pc_y - 1.0, 6.0, 2.0, Color("#FFFCE0"))


var _book: PanelContainer
var _summary_lbl: Label
var _tab_buttons: Array[Button] = []
var _tab_pages: Array[Control] = []
var _active_tab: int = TAB_STICKERS

# Tab 0: Stickers
var _cat_filter: String = "all"
var _cat_btns: Dictionary = {}
var _stickers_count_lbl: Label
var _stickers_grid: GridContainer

# Tab 1: Collections
var _collections_vbox: VBoxContainer
var _wardrobe_icons: Array[WardrobeIconControl] = []
var _moth_badges: Array[MothBadgeCanvas] = []

# Tab 2: Photo Album
var _photos_empty_box: PanelContainer
var _photos_grid: GridContainer
var _photos_count_lbl: Label
var _photo_lightbox: Control
var _lightbox_card: PanelContainer
var _lightbox_canvas: PostcardPreviewCanvas
var _lightbox_caption_lbl: Label
var _lightbox_tags_lbl: Label
var _lightbox_meta_lbl: Label
var _lightbox_pin_holder: Control
var _lightbox_entry: Dictionary = {}

var _clock: float = 0.0


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()

	EventBus.album_requested.connect(func() -> void: open_modal(TAB_STICKERS))
	EventBus.achievement_unlocked.connect(func(_aid: String) -> void:
		if visible:
			_refresh_all()
	)
	EventBus.photo_captured.connect(_on_photo_captured)
	EventBus.wall_photo_changed.connect(_on_wall_photo_changed)
	EventBus.item_collected.connect(func(_id: String, _amt: int) -> void:
		if visible:
			_refresh_summary()
			if _active_tab == TAB_COLLECTIONS:
				_refresh_collections()
	)
	EventBus.item_crafted.connect(func(_r: String, _i: String, _a: int, _f: bool) -> void:
		if visible:
			_refresh_summary()
			if _active_tab == TAB_COLLECTIONS:
				_refresh_collections()
	)
	EventBus.wild_popushok_groomed.connect(func(_s: String, _c: String) -> void:
		if visible:
			_refresh_summary()
			if _active_tab == TAB_COLLECTIONS:
				_refresh_collections()
	)
	EventBus.wardrobe_changed.connect(func() -> void:
		if visible:
			_refresh_summary()
			if _active_tab == TAB_COLLECTIONS:
				_refresh_collections()
	)
	EventBus.water_treasure_caught.connect(func(_tid: String) -> void:
		if visible:
			_refresh_summary()
			if _active_tab == TAB_COLLECTIONS:
				_refresh_collections()
	)
	EventBus.deep_burrow_progress_changed.connect(_on_deep_burrow_progress_changed)
	EventBus.daily_orders_changed.connect(_on_daily_orders_changed)
	EventBus.baby_nursery_changed.connect(_on_baby_nursery_changed)
	EventBus.crown_prestige_up.connect(_on_crown_prestige_up)
	EventBus.nest_guest_hosted.connect(_on_nest_guest_hosted)
	EventBus.crown_changed.connect(_on_endless_crown_changed)
	EventBus.lore_progress_changed.connect(_on_lore_progress_changed)
	EventBus.vn_choice_made.connect(_on_vn_choice_made)
	EventBus.vn_ending_unlocked.connect(_on_vn_ending_unlocked)
	get_viewport().size_changed.connect(_sync_layout)
	resized.connect(_sync_layout)
	call_deferred("_sync_layout")


func _exit_tree() -> void:
	if EventBus != null:
		if EventBus.photo_captured.is_connected(_on_photo_captured):
			EventBus.photo_captured.disconnect(_on_photo_captured)
		if EventBus.wall_photo_changed.is_connected(_on_wall_photo_changed):
			EventBus.wall_photo_changed.disconnect(_on_wall_photo_changed)
		if EventBus.lore_progress_changed.is_connected(_on_lore_progress_changed):
			EventBus.lore_progress_changed.disconnect(_on_lore_progress_changed)
		if EventBus.vn_choice_made.is_connected(_on_vn_choice_made):
			EventBus.vn_choice_made.disconnect(_on_vn_choice_made)
		if EventBus.vn_ending_unlocked.is_connected(_on_vn_ending_unlocked):
			EventBus.vn_ending_unlocked.disconnect(_on_vn_ending_unlocked)


func _on_photo_captured(_entry: Dictionary) -> void:
	if visible:
		_refresh_all()


func _on_wall_photo_changed(_entry: Dictionary) -> void:
	if visible:
		_refresh_photos()
		if _photo_lightbox != null and _photo_lightbox.visible and not _lightbox_entry.is_empty():
			_open_photo_lightbox(_lightbox_entry)


func open_modal(tab_idx: int = 0) -> void:
	visible = true
	_close_photo_lightbox()
	AudioSystem.play_page_turn()
	switch_tab(tab_idx)
	_refresh_summary()
	PopuhovoTheme.sync_modal_lock(get_parent())
	EventBus.ui_modal_changed.emit(true)
	call_deferred("_sync_layout")


func close_modal() -> void:
	_close_photo_lightbox()
	visible = false
	PopuhovoTheme.sync_modal_lock(get_parent())


func switch_tab(tab_idx: int) -> void:
	_active_tab = clampi(tab_idx, TAB_STICKERS, TAB_PHOTOS)
	for i in range(_tab_pages.size()):
		_tab_pages[i].visible = (i == _active_tab)
	for i in range(_tab_buttons.size()):
		_tab_buttons[i].modulate = Color(1.0, 0.96, 0.78, 1.0) if i == _active_tab else Color(0.88, 0.84, 0.80, 0.90)
	if _active_tab == TAB_STICKERS:
		_refresh_stickers()
	elif _active_tab == TAB_COLLECTIONS:
		_refresh_collections()
	elif _active_tab == TAB_PHOTOS:
		_refresh_photos()
	_refresh_summary()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("toggle_pause"):
		get_viewport().set_input_as_handled()
		if _photo_lightbox != null and _photo_lightbox.visible:
			_close_photo_lightbox()
		else:
			close_modal()
	elif event.is_action_pressed("photo_mode"):
		get_viewport().set_input_as_handled()
		_open_photo_mode_from_album()


func _open_photo_mode_from_album() -> void:
	close_modal()
	EventBus.photo_mode_requested.emit()


func _build_ui() -> void:
	var scrim := ColorRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.06, 0.04, 0.06, 0.60)
	add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_book = PanelContainer.new()
	_book.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_book.custom_minimum_size = PANEL_SIZE
	_book.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(34, 28))
	center.add_child(_book)

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 10)
	_book.add_child(root_vbox)

	# Header Row
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	root_vbox.add_child(hdr)

	var title_lbl := PopuhovoTheme.make_label("Альбом Попухово", 25, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	title_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(title_lbl)

	var badge := PanelContainer.new()
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var badge_sb := StyleBoxFlat.new()
	badge_sb.bg_color = Color(0.985, 0.945, 0.865, 1.0)
	badge_sb.border_color = Color("cfa968")
	badge_sb.set_border_width_all(2)
	badge_sb.set_corner_radius_all(8)
	badge_sb.content_margin_left = 12
	badge_sb.content_margin_right = 12
	badge_sb.content_margin_top = 4
	badge_sb.content_margin_bottom = 4
	badge.add_theme_stylebox_override("panel", badge_sb)
	hdr.add_child(badge)

	_summary_lbl = PopuhovoTheme.make_label("Наклейки: 0 / 16 · Коллекции: 0%", 14, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	badge.add_child(_summary_lbl)

	var hdr_sp := Control.new()
	hdr_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(hdr_sp)

	var photo_btn := PopuhovoTheme.make_button("Фоторежим [P]", ICON_CAMERA_PATH, 15, Vector2(188, 40), 22)
	photo_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	photo_btn.pressed.connect(_open_photo_mode_from_album)
	hdr.add_child(photo_btn)

	var close_btn := PopuhovoTheme.make_button("✕ [Esc]", "", 15, Vector2(116, 40), 28)
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(close_modal)
	hdr.add_child(close_btn)

	# 3 Inner Tabs Row
	var tab_row := HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 8)
	root_vbox.add_child(tab_row)

	var tab_titles := ["★ Наклейки", "✦ Коллекции", "✦ Фотоальбом"]
	for i in range(tab_titles.size()):
		var t_idx := i
		var tbtn := _make_pill_btn(tab_titles[i], 16, Vector2(174, 42), 18)
		tbtn.pressed.connect(func() -> void: switch_tab(t_idx))
		tab_row.add_child(tbtn)
		_tab_buttons.append(tbtn)

	# Pages Container
	var pages_holder := Control.new()
	pages_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pages_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(pages_holder)

	# Tab 0: Stickers (Achievements)
	var stickers_page := VBoxContainer.new()
	stickers_page.set_anchors_preset(Control.PRESET_FULL_RECT)
	stickers_page.add_theme_constant_override("separation", 8)
	pages_holder.add_child(stickers_page)

	var filter_row := HBoxContainer.new()
	filter_row.add_theme_constant_override("separation", 6)
	stickers_page.add_child(filter_row)

	for cspec in CATEGORY_SPECS:
		var ckey := str(cspec[0])
		var fbtn := _make_pill_btn(str(cspec[1]), 14, Vector2(96, 38), 16)
		fbtn.pressed.connect(func() -> void:
			_cat_filter = ckey
			_refresh_stickers()
		)
		filter_row.add_child(fbtn)
		_cat_btns[ckey] = fbtn

	var f_sp := Control.new()
	f_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	filter_row.add_child(f_sp)

	_stickers_count_lbl = PopuhovoTheme.make_label("", 14, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	filter_row.add_child(_stickers_count_lbl)

	var st_scroll := ScrollContainer.new()
	st_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	st_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	st_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	stickers_page.add_child(st_scroll)

	_stickers_grid = GridContainer.new()
	_stickers_grid.columns = 2
	_stickers_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stickers_grid.add_theme_constant_override("h_separation", 12)
	_stickers_grid.add_theme_constant_override("v_separation", 10)
	PopuhovoTheme.add_scroll_child(st_scroll, _stickers_grid, 10)
	_tab_pages.append(stickers_page)

	# Tab 1: Collections
	var coll_page := VBoxContainer.new()
	coll_page.set_anchors_preset(Control.PRESET_FULL_RECT)
	coll_page.add_theme_constant_override("separation", 8)
	pages_holder.add_child(coll_page)

	var coll_scroll := ScrollContainer.new()
	coll_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	coll_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	coll_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	coll_page.add_child(coll_scroll)

	_collections_vbox = VBoxContainer.new()
	_collections_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_collections_vbox.add_theme_constant_override("separation", 12)
	PopuhovoTheme.add_scroll_child(coll_scroll, _collections_vbox, 10)
	_tab_pages.append(coll_page)

	# Tab 2: Photo Album
	var photo_page := VBoxContainer.new()
	photo_page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	photo_page.add_theme_constant_override("separation", 8)
	pages_holder.add_child(photo_page)

	var photo_bar := HBoxContainer.new()
	photo_bar.add_theme_constant_override("separation", 10)
	photo_page.add_child(photo_bar)

	_photos_count_lbl = PopuhovoTheme.make_label("Снимки в альбоме: 0 / 16", 14, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	photo_bar.add_child(_photos_count_lbl)

	var ph_sp := Control.new()
	ph_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	photo_bar.add_child(ph_sp)

	var snap_top_btn := _make_pill_btn("✦ Новый снимок [P]", 14, Vector2(178, 38), 16)
	snap_top_btn.pressed.connect(_open_photo_mode_from_album)
	photo_bar.add_child(snap_top_btn)

	var ph_scroll := ScrollContainer.new()
	ph_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ph_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ph_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	photo_page.add_child(ph_scroll)

	var ph_holder := VBoxContainer.new()
	ph_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ph_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ph_holder.add_theme_constant_override("separation", 10)
	PopuhovoTheme.add_scroll_child(ph_scroll, ph_holder, 10)

	_photos_empty_box = PanelContainer.new()
	_photos_empty_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_photos_empty_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_photos_empty_box.custom_minimum_size = Vector2(0, 320)
	var emp_sb := StyleBoxFlat.new()
	emp_sb.bg_color = Color(0.985, 0.955, 0.895, 1.0)
	emp_sb.border_color = Color("cfa968")
	emp_sb.set_border_width_all(2)
	emp_sb.set_corner_radius_all(12)
	emp_sb.content_margin_left = 28
	emp_sb.content_margin_right = 28
	emp_sb.content_margin_top = 28
	emp_sb.content_margin_bottom = 28
	_photos_empty_box.add_theme_stylebox_override("panel", emp_sb)
	ph_holder.add_child(_photos_empty_box)

	var emp_center := CenterContainer.new()
	emp_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	emp_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_photos_empty_box.add_child(emp_center)

	var emp_v := VBoxContainer.new()
	emp_v.add_theme_constant_override("separation", 12)
	emp_center.add_child(emp_v)

	var emp_title := PopuhovoTheme.make_label("✦ Фотоальбом пока пуст", 22, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, true)
	emp_v.add_child(emp_title)

	var emp_desc := PopuhovoTheme.make_label(
		"Выберите позу попушка, сказочную рамку и сохраните тёплое воспоминание из Попухово!",
		15,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_CENTER
	)
	emp_desc.custom_minimum_size = Vector2(460, 0)
	emp_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	emp_v.add_child(emp_desc)

	var emp_btn_wrap := CenterContainer.new()
	emp_v.add_child(emp_btn_wrap)

	var first_shot_btn := PopuhovoTheme.make_button("Сделать первый снимок!", ICON_CAMERA_PATH, 17, Vector2(284, 46), 24, true)
	first_shot_btn.pressed.connect(_open_photo_mode_from_album)
	emp_btn_wrap.add_child(first_shot_btn)

	_photos_grid = GridContainer.new()
	_photos_grid.columns = 3
	_photos_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_photos_grid.add_theme_constant_override("h_separation", 12)
	_photos_grid.add_theme_constant_override("v_separation", 12)
	ph_holder.add_child(_photos_grid)

	_tab_pages.append(photo_page)
	_build_photo_lightbox()
	_refresh_all()


func _make_pill_btn(text: String, font_size: int = 15, min_size: Vector2 = Vector2(96, 38), pad_x: int = 16) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = min_size
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", PopuhovoTheme.get_display_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color(0.08, 0.03, 0.01, 1.0))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_button_style("ui_btn_compact_normal.png", pad_x, 9, true))
	btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_button_style("ui_btn_compact_hover.png", pad_x, 9, true))
	var p_pill := PopuhovoTheme.make_button_style("ui_btn_compact_pressed.png", pad_x, 9, true)
	p_pill.content_margin_top += 1
	p_pill.content_margin_bottom = maxf(8.0, p_pill.content_margin_bottom - 1.0)
	btn.add_theme_stylebox_override("pressed", p_pill)
	btn.add_theme_stylebox_override("disabled", PopuhovoTheme.make_button_style("ui_btn_compact_disabled.png", pad_x, 9, true))
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())
	return btn


func _sync_layout() -> void:
	if _book == null:
		return
	var vp := get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var bsz := _book.size if _book.size.x > 0.0 else PANEL_SIZE
	var s := clampf(minf((vp.x - 24.0) / bsz.x, (vp.y - 24.0) / bsz.y), 0.45, 1.0)
	_book.pivot_offset = bsz * 0.5
	_book.scale = Vector2(s, s)
	if _lightbox_card != null:
		var lsz: Vector2 = _lightbox_card.size if _lightbox_card.size.x > 0.0 else Vector2(640.0, 490.0)
		var ls: float = clampf(minf((vp.x - 24.0) / lsz.x, (vp.y - 24.0) / lsz.y), 0.45, 1.0)
		_lightbox_card.pivot_offset = lsz * 0.5
		_lightbox_card.scale = Vector2(ls, ls)


func _refresh_all() -> void:
	_refresh_summary()
	_refresh_stickers()
	_refresh_collections()
	_refresh_photos()


func _compute_collection_totals() -> Dictionary:
	var found := 0
	var total := 0

	for iid_k in DataRegistry.items.keys():
		var iid := str(iid_k)
		var def := DataRegistry.get_item(iid)
		var cat := str(def.get("category", "berry"))
		if cat in ["berry", "forage", "dish", "craft"]:
			total += 1
			if _is_item_discovered(iid, cat):
				found += 1

	for sp_id in FluffSystem.WILD_TREPUH_SPECIES:
		total += 1
		if FluffSystem.is_wild_popushok_groomed(sp_id):
			found += 1

	for m: Dictionary in DataRegistry.moth_species:
		total += 1
		if FluffSystem.caught_moths.has(str(m.get("id", ""))):
			found += 1

	for wt: Dictionary in FluffSystem.WATER_TREASURES:
		total += 1
		if FluffSystem.caught_water_treasures.has(str(wt.get("id", ""))):
			found += 1

	for wd: Dictionary in DataRegistry.wardrobe_items:
		total += 1
		if FluffSystem.is_wardrobe_unlocked(str(wd.get("id", ""))):
			found += 1

	var pct := int(round((float(found) / float(maxi(1, total))) * 100.0))
	return {"found": found, "total": total, "pct": pct}


func _refresh_endless_view() -> void:
	if visible:
		_refresh_summary()
		if _active_tab == TAB_COLLECTIONS:
			_refresh_collections()


func _on_deep_burrow_progress_changed(_depth: int) -> void:
	_refresh_endless_view()


func _on_daily_orders_changed() -> void:
	_refresh_endless_view()


func _on_baby_nursery_changed() -> void:
	_refresh_endless_view()


func _on_crown_prestige_up(_lvl: int) -> void:
	_refresh_endless_view()


func _on_nest_guest_hosted(_species_id: String) -> void:
	_refresh_endless_view()


func _on_endless_crown_changed(_pct: int, _is_gold: bool) -> void:
	if visible and _active_tab == TAB_COLLECTIONS:
		_refresh_collections()


func _on_lore_progress_changed() -> void:
	_refresh_endless_view()


func _on_vn_choice_made(_episode_id: String, _choice_id: String, _trait_id: String) -> void:
	_refresh_endless_view()


func _on_vn_ending_unlocked(_ending_id: String) -> void:
	_refresh_endless_view()


func _is_endless_treasure_found(item_id: String) -> bool:
	if FluffSystem.deep_relics_found.has(item_id):
		return true
	if FluffSystem.discovered_items.has(item_id) or int(FluffSystem.inventory.get(item_id, 0)) > 0:
		return true
	if item_id == "star_golden_berry" and FluffSystem.has_method("get_item_best_stars"):
		if int(FluffSystem.call("get_item_best_stars", item_id)) >= 1:
			return true
	return false


func _format_crown_prestige_rank(level: int) -> String:
	if level <= 0:
		return "Корона I"
	var roman: String = FluffSystem.get_crown_roman_numeral()
	if not roman.is_empty():
		return "Корона %s" % roman
	return "Корона %d" % (level + 1)


func _is_item_discovered(item_id: String, cat: String) -> bool:
	if FluffSystem.deep_relics_found.has(item_id):
		return true
	if FluffSystem.discovered_items.has(item_id) or int(FluffSystem.inventory.get(item_id, 0)) > 0:
		return true
	if cat in ["dish", "craft"] and FluffSystem.crafted_recipes.has(item_id):
		return true
	return false


func _refresh_summary() -> void:
	if _summary_lbl == null:
		return
	var total_ach := DataRegistry.achievements.size()
	var done_ach := 0
	for ad: Dictionary in DataRegistry.achievements:
		var aid := str(ad.get("id", ""))
		var prog := FluffSystem.get_achievement_progress(aid)
		if bool(prog.get("done", false)):
			done_ach += 1
	var col_info := _compute_collection_totals()
	_summary_lbl.text = "Наклейки: %d / %d · Коллекции: %d%%" % [
		done_ach, maxi(16, total_ach), int(col_info.get("pct", 0))
	]


func _refresh_stickers() -> void:
	if _stickers_grid == null:
		return
	for ck in _cat_btns.keys():
		var cb: Button = _cat_btns[ck]
		if cb != null:
			cb.modulate = Color(1.0, 0.96, 0.72, 1.0) if str(ck) == _cat_filter else Color(0.88, 0.84, 0.80, 0.88)

	for ch in _stickers_grid.get_children():
		ch.queue_free()

	var shown_count := 0
	var done_count := 0
	for ad: Dictionary in DataRegistry.achievements:
		var cat := str(ad.get("category", "story"))
		if _cat_filter != "all" and cat != _cat_filter:
			continue
		shown_count += 1
		var aid := str(ad.get("id", ""))
		var prog := FluffSystem.get_achievement_progress(aid)
		var cur := int(prog.get("current", 0))
		var tgt := maxi(1, int(prog.get("target", 1)))
		var done := bool(prog.get("done", false))
		if done:
			done_count += 1

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var card_sb := StyleBoxFlat.new()
		card_sb.bg_color = Color(1.0, 0.96, 0.86, 1.0) if done else Color(0.955, 0.925, 0.875, 0.96)
		card_sb.border_color = Color("d89a2c") if done else Color("bfa988")
		card_sb.set_border_width_all(3 if done else 2)
		card_sb.set_corner_radius_all(9)
		card_sb.content_margin_left = 12
		card_sb.content_margin_right = 12
		card_sb.content_margin_top = 10
		card_sb.content_margin_bottom = 10
		card.add_theme_stylebox_override("panel", card_sb)
		_stickers_grid.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		card.add_child(row)

		var badge := PanelContainer.new()
		badge.custom_minimum_size = Vector2(54, 54)
		badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var b_sb := StyleBoxFlat.new()
		b_sb.bg_color = Color(1.0, 0.93, 0.72, 1.0) if done else Color(0.87, 0.83, 0.78, 1.0)
		b_sb.border_color = Color("d89a2c") if done else Color("a89b8a")
		b_sb.set_border_width_all(2)
		b_sb.set_corner_radius_all(10)
		b_sb.content_margin_left = 7
		b_sb.content_margin_right = 7
		b_sb.content_margin_top = 7
		b_sb.content_margin_bottom = 7
		badge.add_theme_stylebox_override("panel", b_sb)
		row.add_child(badge)

		var ico := TextureRect.new()
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var icon_path := str(ad.get("icon", ""))
		if not icon_path.is_empty() and ResourceLoader.exists(icon_path):
			ico.texture = load(icon_path)
		ico.modulate = Color.WHITE if done else Color(0.45, 0.40, 0.36, 0.65)
		badge.add_child(ico)

		var body_col := VBoxContainer.new()
		body_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		body_col.add_theme_constant_override("separation", 4)
		row.add_child(body_col)

		var top_line := HBoxContainer.new()
		top_line.add_theme_constant_override("separation", 6)
		body_col.add_child(top_line)

		var title_txt := DataRegistry.loc(str(ad.get("title_key", ad.get("title", aid))))
		var t_lbl := PopuhovoTheme.make_label(title_txt, 16, PopuhovoTheme.INK_DARK if done else PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		t_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		top_line.add_child(t_lbl)

		var stamp := PanelContainer.new()
		stamp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var st_sb := StyleBoxFlat.new()
		st_sb.bg_color = Color("dff4d8") if done else Color("efe7d8")
		st_sb.border_color = Color("4c9646") if done else Color("bfa988")
		st_sb.set_border_width_all(1)
		st_sb.set_corner_radius_all(6)
		st_sb.content_margin_left = 8
		st_sb.content_margin_right = 8
		st_sb.content_margin_top = 3
		st_sb.content_margin_bottom = 3
		stamp.add_theme_stylebox_override("panel", st_sb)
		top_line.add_child(stamp)

		var st_lbl := PopuhovoTheme.make_label(
			"✓ Получено" if done else "В процессе",
			12,
			Color("256828") if done else PopuhovoTheme.INK_MUTED,
			HORIZONTAL_ALIGNMENT_CENTER,
			false,
			true
		)
		stamp.add_child(st_lbl)

		var desc_txt := DataRegistry.loc(str(ad.get("desc_key", ad.get("desc", ""))))
		var d_lbl := PopuhovoTheme.make_label(desc_txt, 13, PopuhovoTheme.INK_MUTED)
		d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body_col.add_child(d_lbl)

		var prog_row := HBoxContainer.new()
		prog_row.add_theme_constant_override("separation", 8)
		body_col.add_child(prog_row)

		var bar := ProgressBar.new()
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bar.custom_minimum_size = Vector2(0, 12)
		bar.max_value = float(tgt)
		bar.value = float(cur)
		bar.show_percentage = false
		bar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var bar_styles := PopuhovoTheme.make_bar_styles("ui_bar_crown.png" if done else "ui_bar_fluff.png")
		bar.add_theme_stylebox_override("background", bar_styles["bg"])
		bar.add_theme_stylebox_override("fill", bar_styles["fill"])
		prog_row.add_child(bar)

		var num_lbl := PopuhovoTheme.make_label("%d / %d" % [cur, tgt], 12, PopuhovoTheme.INK_DARK if done else PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
		num_lbl.custom_minimum_size = Vector2(54, 0)
		prog_row.add_child(num_lbl)

	if _stickers_count_lbl != null:
		_stickers_count_lbl.text = "Открыто: %d / %d" % [done_count, shown_count]


func _refresh_collections() -> void:
	if _collections_vbox == null:
		return
	_wardrobe_icons.clear()
	_moth_badges.clear()
	for ch in _collections_vbox.get_children():
		ch.queue_free()

	# 1. Ягоды и дары
	var berries_forage: Array[Dictionary] = []
	var dishes_crafts: Array[Dictionary] = []
	var sorted_ids: Array[String] = []
	for ik in DataRegistry.items.keys():
		sorted_ids.append(str(ik))
	for iid in sorted_ids:
		var def := DataRegistry.get_item(iid)
		var cat := str(def.get("category", "berry"))
		if cat in ["berry", "forage"]:
			berries_forage.append({"id": iid, "def": def, "cat": cat})
		elif cat in ["dish", "craft"]:
			dishes_crafts.append({"id": iid, "def": def, "cat": cat})

	_add_endless_treasury_section()
	_add_item_collection_section("✦ Ягоды и дары леса", berries_forage)
	_add_item_collection_section("✦ Блюда и снадобья", dishes_crafts)
	_add_wild_popushki_section()
	_add_moths_section()
	_add_water_treasures_section()
	_add_wardrobe_section()


func _make_section_header(title: String, found: int, total: int) -> GridContainer:
	var sec := VBoxContainer.new()
	sec.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sec.add_theme_constant_override("separation", 6)
	_collections_vbox.add_child(sec)

	var hdr_panel := PanelContainer.new()
	hdr_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var h_sb := StyleBoxFlat.new()
	h_sb.bg_color = Color(0.95, 0.90, 0.80, 1.0)
	h_sb.border_color = Color("cfa968")
	h_sb.set_border_width_all(2)
	h_sb.set_corner_radius_all(8)
	h_sb.content_margin_left = 12
	h_sb.content_margin_right = 12
	h_sb.content_margin_top = 7
	h_sb.content_margin_bottom = 7
	hdr_panel.add_theme_stylebox_override("panel", h_sb)
	sec.add_child(hdr_panel)

	var hrow := HBoxContainer.new()
	hdr_panel.add_child(hrow)

	var tl := PopuhovoTheme.make_label(title, 16, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hrow.add_child(tl)

	var cnt := PopuhovoTheme.make_label("%d / %d" % [found, total], 14, Color("256828") if found >= total and total > 0 else PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	hrow.add_child(cnt)

	var grid := GridContainer.new()
	grid.columns = 5
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	sec.add_child(grid)
	return grid


func _make_collection_tile(unlocked: bool) -> Dictionary:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.custom_minimum_size = Vector2(0, 108)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.99, 0.965, 0.905, 1.0) if unlocked else Color(0.90, 0.87, 0.83, 0.88)
	sb.border_color = Color("cfa968") if unlocked else Color("a99d8f")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	card.add_theme_stylebox_override("panel", sb)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 4)
	card.add_child(vbox)

	var icon_wrap := CenterContainer.new()
	icon_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	icon_wrap.custom_minimum_size = Vector2(44, 44)
	vbox.add_child(icon_wrap)

	var lbl := PopuhovoTheme.make_label("", 12, PopuhovoTheme.INK_DARK if unlocked else PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, unlocked)
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	vbox.add_child(lbl)

	return {"card": card, "icon_wrap": icon_wrap, "label": lbl}


func _add_item_collection_section(title: String, entries: Array[Dictionary]) -> void:
	var found := 0
	for e in entries:
		if _is_item_discovered(str(e["id"]), str(e["cat"])):
			found += 1
	var grid := _make_section_header(title, found, entries.size())
	for e in entries:
		var iid := str(e["id"])
		var def: Dictionary = e["def"]
		var cat := str(e["cat"])
		var unlocked := _is_item_discovered(iid, cat)
		var tile := _make_collection_tile(unlocked)
		var card: PanelContainer = tile["card"]
		var icon_wrap: CenterContainer = tile["icon_wrap"]
		var lbl: Label = tile["label"]
		grid.add_child(card)

		var ico := TextureRect.new()
		ico.custom_minimum_size = Vector2(36, 36)
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var ipath := str(def.get("icon", ""))
		if not ipath.is_empty() and ResourceLoader.exists(ipath):
			ico.texture = load(ipath)
		ico.modulate = Color.WHITE if unlocked else Color(0.14, 0.11, 0.10, 0.35)
		icon_wrap.add_child(ico)

		lbl.text = DataRegistry.loc(str(def.get("name_key", iid))) if unlocked else "???"


func _add_wild_popushki_section() -> void:
	var found := 0
	for sp_id in FluffSystem.WILD_TREPUH_SPECIES:
		if FluffSystem.is_wild_popushok_groomed(sp_id):
			found += 1
	var grid := _make_section_header("✦ Дикие попушки", found, FluffSystem.WILD_TREPUH_SPECIES.size())
	for sp_id in FluffSystem.WILD_TREPUH_SPECIES:
		var unlocked := FluffSystem.is_wild_popushok_groomed(sp_id)
		var tile := _make_collection_tile(unlocked)
		var card: PanelContainer = tile["card"]
		var icon_wrap: CenterContainer = tile["icon_wrap"]
		var lbl: Label = tile["label"]
		grid.add_child(card)

		var ico := TextureRect.new()
		ico.custom_minimum_size = Vector2(40, 40)
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var p_path := PopuhovoTheme.get_portrait_path(sp_id)
		if ResourceLoader.exists(p_path):
			ico.texture = load(p_path)
		ico.modulate = Color.WHITE if unlocked else Color(0.14, 0.11, 0.10, 0.35)
		icon_wrap.add_child(ico)

		var pop_def := DataRegistry.get_popushok(sp_id)
		lbl.text = DataRegistry.loc(str(pop_def.get("name_key", sp_id))) if unlocked else "???"


func _add_moths_section() -> void:
	var moths := DataRegistry.moth_species
	var found := 0
	for m: Dictionary in moths:
		if FluffSystem.caught_moths.has(str(m.get("id", ""))):
			found += 1
	var grid := _make_section_header("✦ Лунные мотыльки", found, moths.size())
	for m: Dictionary in moths:
		var mid := str(m.get("id", ""))
		var unlocked := FluffSystem.caught_moths.has(mid)
		var tile := _make_collection_tile(unlocked)
		var card: PanelContainer = tile["card"]
		var icon_wrap: CenterContainer = tile["icon_wrap"]
		var lbl: Label = tile["label"]
		grid.add_child(card)

		var badge := MothBadgeCanvas.new()
		badge.wing_color = Color(str(m.get("color", "#a2f6ff")))
		badge.accent_color = Color(str(m.get("accent", "#ffffff")))
		badge.caught = unlocked
		icon_wrap.add_child(badge)
		_moth_badges.append(badge)

		lbl.text = str(m.get("name", mid)) if unlocked else "???"


func _get_wt_rarity_colors(rarity: String) -> Dictionary:
	match rarity:
		"редкий":
			return {
				"bg": Color("#e8e6fb"),
				"border": Color("#5d5cc2"),
				"text": Color("#3d3b94"),
				"card_border": Color("#6d6ad4"),
			}
		"легендарный":
			return {
				"bg": Color("#fff2c9"),
				"border": Color("#d4921c"),
				"text": Color("#8a5406"),
				"card_border": Color("#d89a28"),
			}
		_:
			return {
				"bg": Color("#dff6ee"),
				"border": Color("#2e8b6f"),
				"text": Color("#1c634d"),
				"card_border": Color("#3f9c7e"),
			}


func _add_water_treasures_section() -> void:
	var treasures: Array[Dictionary] = FluffSystem.WATER_TREASURES
	var found: int = 0
	for wt: Dictionary in treasures:
		if FluffSystem.caught_water_treasures.has(str(wt.get("id", ""))):
			found += 1
	var total: int = treasures.size()

	var sec := VBoxContainer.new()
	sec.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sec.add_theme_constant_override("separation", 6)
	_collections_vbox.add_child(sec)

	var hdr_panel := PanelContainer.new()
	hdr_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var h_sb := StyleBoxFlat.new()
	h_sb.bg_color = Color(0.95, 0.90, 0.80, 1.0)
	h_sb.border_color = Color("cfa968")
	h_sb.set_border_width_all(2)
	h_sb.set_corner_radius_all(8)
	h_sb.content_margin_left = 12
	h_sb.content_margin_right = 12
	h_sb.content_margin_top = 7
	h_sb.content_margin_bottom = 7
	hdr_panel.add_theme_stylebox_override("panel", h_sb)
	sec.add_child(hdr_panel)

	var hrow := HBoxContainer.new()
	hrow.add_theme_constant_override("separation", 8)
	hdr_panel.add_child(hrow)

	var shell_ico := TextureRect.new()
	shell_ico.texture = TEX_FISHING_SHELL_BADGE
	shell_ico.custom_minimum_size = Vector2(24, 24)
	shell_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	shell_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	shell_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shell_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hrow.add_child(shell_ico)

	var tl := PopuhovoTheme.make_label("Водные сокровища (%d / %d)" % [found, total], 16, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hrow.add_child(tl)

	var status_txt: String = "★ Все собраны!" if (found >= total and total > 0) else ("%d / %d" % [found, total])
	var cnt := PopuhovoTheme.make_label(status_txt, 14, Color("256828") if (found >= total and total > 0) else PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	cnt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hrow.add_child(cnt)

	var grid := GridContainer.new()
	grid.columns = 4
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	sec.add_child(grid)

	for wt: Dictionary in treasures:
		var tid: String = str(wt.get("id", ""))
		var tname: String = str(wt.get("name", tid))
		var spot: String = str(wt.get("spot", "pond"))
		var spot_name: String = str(wt.get("spot_name", "Волшебный пруд" if spot == "pond" else "Хрустальный берег"))
		var rarity: String = str(wt.get("rarity", "обычный"))
		var desc: String = str(wt.get("desc", ""))
		var lore: String = str(wt.get("lore_note", ""))
		var unlocked: bool = FluffSystem.caught_water_treasures.has(tid)
		var pal: Dictionary = _get_wt_rarity_colors(rarity)

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(0, 178)
		if unlocked and not lore.is_empty():
			card.tooltip_text = "%s\n%s" % [tname, lore]
		var c_sb := StyleBoxFlat.new()
		c_sb.bg_color = Color(0.992, 0.968, 0.912, 1.0) if unlocked else Color(0.90, 0.87, 0.83, 0.88)
		c_sb.border_color = (pal.get("card_border", Color("cfa968")) as Color) if unlocked else Color("a99d8f")
		c_sb.set_border_width_all(3 if (unlocked and rarity == "легендарный") else 2)
		c_sb.set_corner_radius_all(9)
		c_sb.content_margin_left = 10
		c_sb.content_margin_right = 10
		c_sb.content_margin_top = 10
		c_sb.content_margin_bottom = 10
		card.add_theme_stylebox_override("panel", c_sb)
		grid.add_child(card)

		var vbox := VBoxContainer.new()
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		vbox.add_theme_constant_override("separation", 4)
		card.add_child(vbox)

		var ico_center := CenterContainer.new()
		ico_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vbox.add_child(ico_center)

		var ico_frame := PanelContainer.new()
		ico_frame.custom_minimum_size = Vector2(50, 50)
		var if_sb := StyleBoxFlat.new()
		if_sb.bg_color = (pal.get("bg", Color("#dff6ee")) as Color) if unlocked else Color(0.81, 0.78, 0.74, 0.90)
		if_sb.border_color = (pal.get("border", Color("#2e8b6f")) as Color) if unlocked else Color("a89d90")
		if_sb.set_border_width_all(2 if unlocked else 1)
		if_sb.set_corner_radius_all(9)
		if_sb.content_margin_left = 4
		if_sb.content_margin_right = 4
		if_sb.content_margin_top = 4
		if_sb.content_margin_bottom = 4
		ico_frame.add_theme_stylebox_override("panel", if_sb)
		ico_center.add_child(ico_frame)

		var ico := TextureRect.new()
		ico.custom_minimum_size = Vector2(40, 40)
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var icon_tex: Texture2D = TEX_WT_ICONS.get(tid, null) as Texture2D
		if icon_tex == null:
			var ipath: String = str(wt.get("icon", ""))
			if not ipath.is_empty() and ResourceLoader.exists(ipath):
				icon_tex = load(ipath) as Texture2D
		ico.texture = icon_tex
		ico.modulate = Color.WHITE if unlocked else Color(0.14, 0.14, 0.18, 0.36)
		ico_frame.add_child(ico)

		var name_lbl := PopuhovoTheme.make_label(tname if unlocked else "???", 13, PopuhovoTheme.INK_DARK if unlocked else PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vbox.add_child(name_lbl)

		var badge_center := CenterContainer.new()
		badge_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vbox.add_child(badge_center)

		var r_pill := PanelContainer.new()
		var r_sb := StyleBoxFlat.new()
		r_sb.bg_color = (pal.get("bg", Color("#dff6ee")) as Color) if unlocked else Color(0.85, 0.82, 0.78, 0.90)
		r_sb.border_color = (pal.get("border", Color("#2e8b6f")) as Color) if unlocked else Color("a89d90")
		r_sb.set_border_width_all(1)
		r_sb.set_corner_radius_all(6)
		r_sb.content_margin_left = 7
		r_sb.content_margin_right = 7
		r_sb.content_margin_top = 1
		r_sb.content_margin_bottom = 1
		r_pill.add_theme_stylebox_override("panel", r_sb)
		badge_center.add_child(r_pill)

		var r_lbl := PopuhovoTheme.make_label(
			rarity.capitalize(),
			11,
			(pal.get("text", PopuhovoTheme.INK_DARK) as Color) if unlocked else PopuhovoTheme.INK_MUTED,
			HORIZONTAL_ALIGNMENT_CENTER,
			false,
			unlocked
		)
		r_pill.add_child(r_lbl)

		if unlocked:
			var spot_lbl := PopuhovoTheme.make_label(spot_name, 11, Color("3c5e6e"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
			spot_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			vbox.add_child(spot_lbl)

			var desc_lbl := PopuhovoTheme.make_label(desc, 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER)
			desc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			vbox.add_child(desc_lbl)
		else:
			var hint_txt: String = "Ищи у Волшебного пруда" if spot == "pond" else "Ищи на Хрустальном берегу"
			var hint_lbl := PopuhovoTheme.make_label(hint_txt, 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER)
			hint_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			vbox.add_child(hint_lbl)


func _add_endless_treasury_section() -> void:
	var found: int = 0
	for et: Dictionary in ENDLESS_TREASURY_ITEMS:
		if _is_endless_treasure_found(str(et.get("id", ""))):
			found += 1
	var total: int = ENDLESS_TREASURY_ITEMS.size()

	var sec := VBoxContainer.new()
	sec.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sec.add_theme_constant_override("separation", 8)
	_collections_vbox.add_child(sec)

	var hdr_panel := PanelContainer.new()
	hdr_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var h_sb := StyleBoxFlat.new()
	h_sb.bg_color = Color(0.935, 0.895, 0.835, 1.0)
	h_sb.border_color = Color("7b62b8")
	h_sb.set_border_width_all(2)
	h_sb.set_corner_radius_all(8)
	h_sb.content_margin_left = 12
	h_sb.content_margin_right = 12
	h_sb.content_margin_top = 7
	h_sb.content_margin_bottom = 7
	hdr_panel.add_theme_stylebox_override("panel", h_sb)
	sec.add_child(hdr_panel)

	var hrow := HBoxContainer.new()
	hrow.add_theme_constant_override("separation", 8)
	hdr_panel.add_child(hrow)

	var trophy_ico := TextureRect.new()
	trophy_ico.texture = TEX_STAR_TROPHY
	trophy_ico.custom_minimum_size = Vector2(24, 24)
	trophy_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	trophy_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	trophy_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	trophy_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hrow.add_child(trophy_ico)

	var tl := PopuhovoTheme.make_label("Сокровищница Глубин и Звёздные Рекорды (%d / %d)" % [found, total], 16, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hrow.add_child(tl)

	var status_txt: String = "★ Все реликвии найдены!" if (found >= total and total > 0) else ("%d / %d" % [found, total])
	var cnt := PopuhovoTheme.make_label(status_txt, 14, Color("256828") if (found >= total and total > 0) else PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	cnt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hrow.add_child(cnt)

	var grid := GridContainer.new()
	grid.columns = 4
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	sec.add_child(grid)

	for et: Dictionary in ENDLESS_TREASURY_ITEMS:
		var eid: String = str(et.get("id", ""))
		var item_def: Dictionary = DataRegistry.get_item(eid)
		var loc_name_key: String = str(item_def.get("name_key", ""))
		var loc_name: String = DataRegistry.loc(loc_name_key) if not loc_name_key.is_empty() else ""
		var ename: String = loc_name if (not loc_name.is_empty() and loc_name != loc_name_key) else str(et.get("name", eid))
		var loc_desc_key: String = str(item_def.get("desc_key", ""))
		var loc_desc: String = DataRegistry.loc(loc_desc_key) if not loc_desc_key.is_empty() else ""
		var desc: String = loc_desc if (not loc_desc.is_empty() and loc_desc != loc_desc_key) else str(et.get("desc", ""))
		var rarity: String = str(et.get("rarity", "реликвия"))
		var unlocked: bool = _is_endless_treasure_found(eid)
		var is_star: bool = (rarity == "звёздная")

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(0, 174)
		var c_sb := StyleBoxFlat.new()
		c_sb.bg_color = Color(0.992, 0.968, 0.912, 1.0) if unlocked else Color(0.90, 0.87, 0.83, 0.88)
		c_sb.border_color = (Color("#d89a28") if is_star else Color("#6e58ba")) if unlocked else Color("a99d8f")
		c_sb.set_border_width_all(3 if unlocked else 2)
		c_sb.set_corner_radius_all(9)
		c_sb.content_margin_left = 10
		c_sb.content_margin_right = 10
		c_sb.content_margin_top = 10
		c_sb.content_margin_bottom = 10
		card.add_theme_stylebox_override("panel", c_sb)
		grid.add_child(card)

		var vbox := VBoxContainer.new()
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		vbox.add_theme_constant_override("separation", 4)
		card.add_child(vbox)

		var ico_center := CenterContainer.new()
		ico_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vbox.add_child(ico_center)

		var ico_frame := PanelContainer.new()
		ico_frame.custom_minimum_size = Vector2(50, 50)
		var if_sb := StyleBoxFlat.new()
		if_sb.bg_color = (Color("#fff2c9") if is_star else Color("#ebe6fc")) if unlocked else Color(0.81, 0.78, 0.76, 0.90)
		if_sb.border_color = (Color("#d4921c") if is_star else Color("#5e4ca8")) if unlocked else Color("a89d90")
		if_sb.set_border_width_all(2 if unlocked else 1)
		if_sb.set_corner_radius_all(9)
		if_sb.content_margin_left = 4
		if_sb.content_margin_right = 4
		if_sb.content_margin_top = 4
		if_sb.content_margin_bottom = 4
		ico_frame.add_theme_stylebox_override("panel", if_sb)
		ico_center.add_child(ico_frame)

		var ico := TextureRect.new()
		ico.custom_minimum_size = Vector2(40, 40)
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var tex_raw: Variant = et.get("tex", null)
		if tex_raw is Texture2D:
			ico.texture = tex_raw as Texture2D
		ico.modulate = Color.WHITE if unlocked else Color(0.14, 0.14, 0.22, 0.36)
		ico_frame.add_child(ico)

		var name_lbl := PopuhovoTheme.make_label(ename if unlocked else "???", 13, PopuhovoTheme.INK_DARK if unlocked else PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vbox.add_child(name_lbl)

		var badge_center := CenterContainer.new()
		badge_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vbox.add_child(badge_center)

		var pill := PanelContainer.new()
		var p_sb := StyleBoxFlat.new()
		p_sb.bg_color = Color("#dff4d8") if unlocked else Color(0.86, 0.83, 0.80, 0.90)
		p_sb.border_color = Color("#4c9646") if unlocked else Color("a89d90")
		p_sb.set_border_width_all(1)
		p_sb.set_corner_radius_all(6)
		p_sb.content_margin_left = 7
		p_sb.content_margin_right = 7
		p_sb.content_margin_top = 1
		p_sb.content_margin_bottom = 1
		pill.add_theme_stylebox_override("panel", p_sb)
		badge_center.add_child(pill)

		var pill_lbl := PopuhovoTheme.make_label(
			"Найдено ✓" if unlocked else "Не найдено",
			11,
			Color("#256828") if unlocked else PopuhovoTheme.INK_MUTED,
			HORIZONTAL_ALIGNMENT_CENTER,
			false,
			unlocked
		)
		pill.add_child(pill_lbl)

		var detail_txt: String = desc if unlocked else "В глубинах Корневых Нор"
		var detail_lbl := PopuhovoTheme.make_label(detail_txt, 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		detail_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		detail_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vbox.add_child(detail_lbl)

	# Compact Records Summary Plaque
	var max_depth: int = FluffSystem.deep_burrow_max_depth
	var star_three: int = FluffSystem.star_three_count
	var daily_done: int = FluffSystem.daily_orders_total_done
	var grad_count: int = FluffSystem.graduated_babies.size()
	var guests_hosted: int = FluffSystem.nest_guests_hosted
	var prestige_lvl: int = FluffSystem.crown_prestige_level

	var plaque := PanelContainer.new()
	plaque.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var pl_sb := StyleBoxFlat.new()
	pl_sb.bg_color = Color(0.985, 0.952, 0.875, 1.0)
	pl_sb.border_color = Color("cfa968")
	pl_sb.set_border_width_all(2)
	pl_sb.set_corner_radius_all(9)
	pl_sb.content_margin_left = 14
	pl_sb.content_margin_right = 14
	pl_sb.content_margin_top = 10
	pl_sb.content_margin_bottom = 10
	plaque.add_theme_stylebox_override("panel", pl_sb)
	sec.add_child(plaque)

	var pl_vbox := VBoxContainer.new()
	pl_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pl_vbox.add_theme_constant_override("separation", 8)
	plaque.add_child(pl_vbox)

	var pl_title := PopuhovoTheme.make_label("Рекорды Бесконечного Попухово", 15, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	pl_vbox.add_child(pl_title)

	var stat_grid := GridContainer.new()
	stat_grid.columns = 3
	stat_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stat_grid.add_theme_constant_override("h_separation", 10)
	stat_grid.add_theme_constant_override("v_separation", 6)
	pl_vbox.add_child(stat_grid)

	var stat_specs: Array[Dictionary] = [
		{"label": "Макс. глубина нор", "value": "%d ур." % max_depth, "tex": TEX_DEEP_RELIC_LANTERN},
		{"label": "Сияющих находок ★★★", "value": "%d" % star_three, "tex": TEX_STAR_BERRY_GOLD},
		{"label": "Выполнено поручений дня", "value": "%d" % daily_done, "tex": TEX_PUH_GAZETTE},
		{"label": "Выпускников Детсада", "value": "%d" % grad_count, "tex": TEX_BABY_RATTLE},
		{"label": "Чаепитий в гнезде", "value": "%d" % guests_hosted, "tex": TEX_NEST_GUEST_TEA},
		{"label": "Ранг Короны", "value": _format_crown_prestige_rank(prestige_lvl), "tex": TEX_STAR_TROPHY},
	]
	for sp: Dictionary in stat_specs:
		var chip := PanelContainer.new()
		chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var ch_sb := StyleBoxFlat.new()
		ch_sb.bg_color = Color(0.955, 0.918, 0.835, 1.0)
		ch_sb.border_color = Color("d2b57e")
		ch_sb.set_border_width_all(1)
		ch_sb.set_corner_radius_all(7)
		ch_sb.content_margin_left = 8
		ch_sb.content_margin_right = 8
		ch_sb.content_margin_top = 5
		ch_sb.content_margin_bottom = 5
		chip.add_theme_stylebox_override("panel", ch_sb)
		stat_grid.add_child(chip)

		var ch_row := HBoxContainer.new()
		ch_row.add_theme_constant_override("separation", 7)
		chip.add_child(ch_row)

		var s_ico := TextureRect.new()
		var stex_raw: Variant = sp.get("tex", null)
		if stex_raw is Texture2D:
			s_ico.texture = stex_raw as Texture2D
		s_ico.custom_minimum_size = Vector2(20, 20)
		s_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		s_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		s_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		s_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ch_row.add_child(s_ico)

		var s_lbl := PopuhovoTheme.make_label(str(sp.get("label", "")), 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
		s_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		s_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		s_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ch_row.add_child(s_lbl)

		var s_val := PopuhovoTheme.make_label(str(sp.get("value", "0")), 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
		s_val.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ch_row.add_child(s_val)

	# Compact Canon Lorebook Chronicles & Titles Ribbon
	var cases_solved: int = FluffSystem.puhpix_cases_solved
	var plays_staged: int = FluffSystem.theater_plays_staged.size()
	var puhtestat_str: String = FluffSystem.puhtestat_grade.strip_edges()
	if puhtestat_str.is_empty():
		puhtestat_str = "В учёбе"
	var fashion_covers: int = FluffSystem.fashion_covers_won
	var puhovik_best: int = FluffSystem.puhovik_best_height
	var gem_mosaic_name: String = FluffSystem.gem_mosaic_name.strip_edges()

	var lore_ribbon := PanelContainer.new()
	lore_ribbon.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var lr_sb := StyleBoxFlat.new()
	lr_sb.bg_color = Color(0.968, 0.946, 0.888, 1.0)
	lr_sb.border_color = Color("5c8ca6")
	lr_sb.set_border_width_all(2)
	lr_sb.set_corner_radius_all(9)
	lr_sb.content_margin_left = 14
	lr_sb.content_margin_right = 14
	lr_sb.content_margin_top = 10
	lr_sb.content_margin_bottom = 10
	lore_ribbon.add_theme_stylebox_override("panel", lr_sb)
	sec.add_child(lore_ribbon)

	var lr_vbox := VBoxContainer.new()
	lr_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lr_vbox.add_theme_constant_override("separation", 8)
	lore_ribbon.add_child(lr_vbox)

	var lr_hdr := HBoxContainer.new()
	lr_hdr.add_theme_constant_override("separation", 8)
	lr_vbox.add_child(lr_hdr)

	var lr_ico := TextureRect.new()
	lr_ico.texture = TEX_LARN_STORYBOOK
	lr_ico.custom_minimum_size = Vector2(20, 20)
	lr_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lr_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	lr_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	lr_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	lr_hdr.add_child(lr_ico)

	var lr_title: Label = PopuhovoTheme.make_label("Хроники и Титулы Попухово", 15, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	lr_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lr_hdr.add_child(lr_title)

	if not gem_mosaic_name.is_empty():
		var gem_pill := PanelContainer.new()
		gem_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var gp_sb := StyleBoxFlat.new()
		gp_sb.bg_color = Color(0.99, 0.94, 0.78, 1.0)
		gp_sb.border_color = Color("c88a28")
		gp_sb.set_border_width_all(1)
		gp_sb.set_corner_radius_all(7)
		gp_sb.content_margin_left = 10
		gp_sb.content_margin_right = 10
		gp_sb.content_margin_top = 2
		gp_sb.content_margin_bottom = 2
		gem_pill.add_theme_stylebox_override("panel", gp_sb)
		lr_hdr.add_child(gem_pill)
		var gem_lbl: Label = PopuhovoTheme.make_label("Самоцветное имя: %s" % gem_mosaic_name, 12, Color("6c3a04"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
		gem_pill.add_child(gem_lbl)

	var lore_grid := GridContainer.new()
	lore_grid.columns = 3
	lore_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lore_grid.add_theme_constant_override("h_separation", 10)
	lore_grid.add_theme_constant_override("v_separation", 6)
	lr_vbox.add_child(lore_grid)

	var lore_specs: Array[Dictionary] = [
		{"label": "Дела Пух-Пикса", "value": "%d" % cases_solved, "tex": TEX_PUHPIX_BADGE},
		{"label": "Спектаклей в Театре", "value": "%d" % plays_staged, "tex": TEX_THEATER_POSTER},
		{"label": "Пухтестат", "value": puhtestat_str, "tex": TEX_PUHTESTAT},
		{"label": "Обложек Журнала мод", "value": "%d" % fashion_covers, "tex": TEX_SEA_SHELL_PEARL},
		{"label": "Рекорд Попуховика", "value": "%d" % puhovik_best if puhovik_best > 0 else "0", "tex": TEX_ICE_SKATES},
		{"label": "Самоцветное имя", "value": gem_mosaic_name if not gem_mosaic_name.is_empty() else "Не задано", "tex": TEX_LARN_STORYBOOK},
	]
	for lsp: Dictionary in lore_specs:
		var lchip := PanelContainer.new()
		lchip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var lch_sb := StyleBoxFlat.new()
		lch_sb.bg_color = Color(0.942, 0.916, 0.855, 1.0)
		lch_sb.border_color = Color("8baec2")
		lch_sb.set_border_width_all(1)
		lch_sb.set_corner_radius_all(7)
		lch_sb.content_margin_left = 8
		lch_sb.content_margin_right = 8
		lch_sb.content_margin_top = 5
		lch_sb.content_margin_bottom = 5
		lchip.add_theme_stylebox_override("panel", lch_sb)
		lore_grid.add_child(lchip)

		var lrow := HBoxContainer.new()
		lrow.add_theme_constant_override("separation", 7)
		lchip.add_child(lrow)

		var l_ico := TextureRect.new()
		var ltex_raw: Variant = lsp.get("tex", null)
		if ltex_raw is Texture2D:
			l_ico.texture = ltex_raw as Texture2D
		l_ico.custom_minimum_size = Vector2(20, 20)
		l_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		l_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		l_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		l_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lrow.add_child(l_ico)

		var l_lbl: Label = PopuhovoTheme.make_label(str(lsp.get("label", "")), 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
		l_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		l_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lrow.add_child(l_lbl)

		var l_val: Label = PopuhovoTheme.make_label(str(lsp.get("value", "0")), 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
		l_val.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lrow.add_child(l_val)

	# Visual Novel Royal Destiny Title & Unlocked Endings Ribbon Row
	var vn_title: String = FluffSystem.get_vn_royal_title()
	var vn_done: int = FluffSystem.vn_choices.size()
	var vn_total: int = maxi(1, DataRegistry.vn_episodes.size())
	var vn_endings_done: int = FluffSystem.vn_unlocked_endings.size()
	var vn_endings_total: int = maxi(1, DataRegistry.vn_endings.size())

	var vn_bar := PanelContainer.new()
	vn_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var vnb_sb := StyleBoxFlat.new()
	vnb_sb.bg_color = Color(0.992, 0.962, 0.878, 1.0)
	vnb_sb.border_color = Color("#cfa03c")
	vnb_sb.set_border_width_all(1)
	vnb_sb.set_corner_radius_all(8)
	vnb_sb.content_margin_left = 10
	vnb_sb.content_margin_right = 10
	vnb_sb.content_margin_top = 6
	vnb_sb.content_margin_bottom = 6
	vn_bar.add_theme_stylebox_override("panel", vnb_sb)
	lr_vbox.add_child(vn_bar)

	var vn_vbox := VBoxContainer.new()
	vn_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vn_vbox.add_theme_constant_override("separation", 4)
	vn_bar.add_child(vn_vbox)

	var vn_row := HBoxContainer.new()
	vn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vn_row.add_theme_constant_override("separation", 8)
	vn_vbox.add_child(vn_row)

	var vn_ico := TextureRect.new()
	vn_ico.texture = TEX_PUHTESTAT
	vn_ico.custom_minimum_size = Vector2(20, 20)
	vn_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	vn_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	vn_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vn_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	vn_row.add_child(vn_ico)

	var vn_title_lbl: Label = PopuhovoTheme.make_label("Путь Короля: %s" % vn_title, 13, Color("#5c3608"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	vn_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vn_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vn_row.add_child(vn_title_lbl)

	for vspec: Array in [
		["Развилки: %d / %d" % [vn_done, vn_total], Color("#f4e8ce"), Color("#c29b58"), PopuhovoTheme.INK_DARK],
		["Финалы: %d / %d" % [vn_endings_done, vn_endings_total], Color("#fff0be") if vn_endings_done > 0 else Color("#f1e8d6"), Color("#d4921c") if vn_endings_done > 0 else Color("#bba888"), Color("#7a4604") if vn_endings_done > 0 else PopuhovoTheme.INK_MUTED],
	]:
		var vp := PanelContainer.new()
		vp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var vp_sb := StyleBoxFlat.new()
		vp_sb.bg_color = vspec[1] as Color
		vp_sb.border_color = vspec[2] as Color
		vp_sb.set_border_width_all(1)
		vp_sb.set_corner_radius_all(6)
		vp_sb.content_margin_left = 8
		vp_sb.content_margin_right = 8
		vp_sb.content_margin_top = 2
		vp_sb.content_margin_bottom = 2
		vp.add_theme_stylebox_override("panel", vp_sb)
		vn_row.add_child(vp)
		var vp_lbl: Label = PopuhovoTheme.make_label(str(vspec[0]), 12, vspec[3] as Color, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		vp.add_child(vp_lbl)

	if vn_endings_done > 0:
		var end_titles: Array[String] = []
		for ueid: String in FluffSystem.vn_unlocked_endings:
			var edef: Dictionary = DataRegistry.get_vn_ending(ueid)
			var etitle: String = str(edef.get("title", ueid))
			if not etitle.is_empty():
				end_titles.append(etitle)
		if not end_titles.is_empty():
			var vn_ends_lbl: Label = PopuhovoTheme.make_label("★ Открытые финалы: %s" % ", ".join(end_titles), 12, Color("#6e4918"), HORIZONTAL_ALIGNMENT_LEFT)
			vn_ends_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			vn_vbox.add_child(vn_ends_lbl)


func _add_wardrobe_section() -> void:
	var witems: Array[Dictionary] = DataRegistry.wardrobe_items
	var found: int = FluffSystem.get_unlocked_wardrobe_count()
	var grid := _make_section_header("✦ Гардероб", found, witems.size())
	for wd: Dictionary in witems:
		var wid: String = str(wd.get("id", ""))
		var unlocked: bool = FluffSystem.is_wardrobe_unlocked(wid)
		var tile := _make_collection_tile(unlocked)
		var card: PanelContainer = tile["card"]
		var icon_wrap: CenterContainer = tile["icon_wrap"]
		var lbl: Label = tile["label"]
		card.custom_minimum_size = Vector2(0, 116)
		icon_wrap.custom_minimum_size = Vector2(52, 52)
		grid.add_child(card)

		var medallion := PanelContainer.new()
		medallion.custom_minimum_size = Vector2(52, 52)
		var m_sb := StyleBoxFlat.new()
		if unlocked:
			m_sb.bg_color = Color(0.24, 0.16, 0.27, 1.0)
			m_sb.border_color = Color("c9a25e")
		else:
			m_sb.bg_color = Color(0.75, 0.72, 0.68, 0.92)
			m_sb.border_color = Color("9c938a")
		m_sb.set_border_width_all(2)
		m_sb.set_corner_radius_all(8)
		m_sb.content_margin_left = 2
		m_sb.content_margin_right = 2
		m_sb.content_margin_top = 2
		m_sb.content_margin_bottom = 2
		medallion.add_theme_stylebox_override("panel", m_sb)
		icon_wrap.add_child(medallion)

		var m_center := CenterContainer.new()
		m_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		m_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
		m_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		medallion.add_child(m_center)

		var ico := WardrobeIconControl.new()
		ico.item_id = wid
		ico.locked = not unlocked
		m_center.add_child(ico)
		_wardrobe_icons.append(ico)

		lbl.text = DataRegistry.loc(str(wd.get("name_key", wid))) if unlocked else "???"


func _build_photo_lightbox() -> void:
	_photo_lightbox = Control.new()
	_photo_lightbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_photo_lightbox.mouse_filter = Control.MOUSE_FILTER_STOP
	_photo_lightbox.visible = false
	add_child(_photo_lightbox)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.05, 0.03, 0.05, 0.72)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			var mb := ev as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				_close_photo_lightbox()
	)
	_photo_lightbox.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_photo_lightbox.add_child(center)

	var card := PanelContainer.new()
	_lightbox_card = card
	card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	card.custom_minimum_size = Vector2(640.0, 490.0)
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box(34, 28))
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	card.add_child(vbox)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	vbox.add_child(hdr)

	_lightbox_caption_lbl = PopuhovoTheme.make_label("Сказочное Попухово", 19, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_lightbox_caption_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lightbox_caption_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hdr.add_child(_lightbox_caption_lbl)

	var close_lb := _make_pill_btn("✕ Закрыть", 13, Vector2(106, 36), 12)
	close_lb.pressed.connect(_close_photo_lightbox)
	hdr.add_child(close_lb)

	var frame_box := PanelContainer.new()
	frame_box.custom_minimum_size = Vector2(560.0, 315.0)
	frame_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var fb_sb := StyleBoxFlat.new()
	fb_sb.bg_color = Color(0.14, 0.11, 0.12, 1.0)
	fb_sb.border_color = Color("#8C6638")
	fb_sb.set_border_width_all(3)
	fb_sb.set_corner_radius_all(8)
	fb_sb.content_margin_left = 3
	fb_sb.content_margin_right = 3
	fb_sb.content_margin_top = 3
	fb_sb.content_margin_bottom = 3
	frame_box.add_theme_stylebox_override("panel", fb_sb)
	vbox.add_child(frame_box)

	_lightbox_canvas = PostcardPreviewCanvas.new()
	_lightbox_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame_box.add_child(_lightbox_canvas)

	var tag_pill := PanelContainer.new()
	tag_pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var tp_sb := StyleBoxFlat.new()
	tp_sb.bg_color = Color(0.96, 0.92, 0.83, 1.0)
	tp_sb.border_color = Color("#CFA968")
	tp_sb.set_border_width_all(1)
	tp_sb.set_corner_radius_all(7)
	tp_sb.content_margin_left = 10
	tp_sb.content_margin_right = 10
	tp_sb.content_margin_top = 5
	tp_sb.content_margin_bottom = 5
	tag_pill.add_theme_stylebox_override("panel", tp_sb)
	vbox.add_child(tag_pill)

	_lightbox_tags_lbl = PopuhovoTheme.make_label("", 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_lightbox_tags_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tag_pill.add_child(_lightbox_tags_lbl)

	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 10)
	vbox.add_child(foot)

	_lightbox_meta_lbl = PopuhovoTheme.make_label("", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
	_lightbox_meta_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lightbox_meta_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	foot.add_child(_lightbox_meta_lbl)

	_lightbox_pin_holder = HBoxContainer.new()
	_lightbox_pin_holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	foot.add_child(_lightbox_pin_holder)


func _close_photo_lightbox() -> void:
	if _photo_lightbox != null:
		_photo_lightbox.visible = false
	_lightbox_entry = {}


func _is_entry_pinned_on_wall(entry: Dictionary) -> bool:
	var wall_entry: Dictionary = FluffSystem.get_wall_photo()
	var wall_uid: String = str(wall_entry.get("uid", ""))
	var entry_uid: String = str(entry.get("uid", ""))
	return (not entry_uid.is_empty()) and (wall_uid == entry_uid)


func _format_photo_tag_strip(entry: Dictionary) -> String:
	var zone_id: String = str(entry.get("zone", "village"))
	var season_id: String = str(entry.get("season", TimeSystem.season_id if TimeSystem != null else "summer"))
	var pose_id: String = str(entry.get("pose", "smile"))
	var yaw_deg: int = int(entry.get("yaw_deg", 0))
	var z_short: String = str(ZONE_SHORT_NAMES.get(zone_id, ZONE_NAMES.get(zone_id, zone_id)))
	var s_name: String = str(SEASON_NAMES.get(season_id, "Лето"))
	var po_name: String = str(POSE_NAMES.get(pose_id, pose_id))
	if yaw_deg != 0:
		return "%s · %s · %s · %d°" % [z_short, s_name, po_name, yaw_deg]
	return "%s · %s · %s · 0°" % [z_short, s_name, po_name]


func _make_pinned_gold_badge(expand_fill: bool = true) -> PanelContainer:
	var badge := PanelContainer.new()
	if expand_fill:
		badge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	badge.custom_minimum_size = Vector2(180, 34)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#FFF0B4")
	sb.border_color = Color("#C98A1A")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 5
	sb.content_margin_bottom = 5
	badge.add_theme_stylebox_override("panel", sb)

	var lbl := PopuhovoTheme.make_label("★ Висит в гнёздышке", 13, Color("#6B3B02"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	badge.add_child(lbl)
	return badge


func _pin_photo_to_nest_wall(entry: Dictionary, fallback_idx: int = 0) -> void:
	if entry.is_empty():
		return
	var entry_uid: String = str(entry.get("uid", ""))
	if entry_uid.is_empty():
		entry_uid = "legacy_%s_%s_%d" % [str(entry.get("zone", "village")), str(entry.get("timestamp", "")), fallback_idx]
		entry["uid"] = entry_uid
	FluffSystem.set_wall_photo(entry)
	AudioSystem.play_celebrate_chord()
	EventBus.toast_message.emit("Фотография повешена в рамке на стене вашего гнёздышка!")
	_refresh_photos()
	if _photo_lightbox != null and _photo_lightbox.visible:
		_open_photo_lightbox(entry)


func _open_photo_lightbox(entry: Dictionary) -> void:
	if _photo_lightbox == null or _lightbox_canvas == null or entry.is_empty():
		return
	_lightbox_entry = entry
	var zone_id: String = str(entry.get("zone", "village"))
	var phase_id: String = str(entry.get("phase", "day"))
	var season_id: String = str(entry.get("season", TimeSystem.season_id if TimeSystem != null else "summer"))
	var pose_id: String = str(entry.get("pose", "smile"))
	var frame_id: String = str(entry.get("frame", "oak_postcard"))
	var sticker_id: String = str(entry.get("sticker", ""))
	var is_pinned: bool = _is_entry_pinned_on_wall(entry)

	_lightbox_canvas.photo_texture = FluffSystem.get_photo_texture(entry)
	_lightbox_canvas.zone_id = zone_id
	_lightbox_canvas.phase_id = phase_id
	_lightbox_canvas.season_id = season_id
	_lightbox_canvas.pose_id = pose_id
	_lightbox_canvas.frame_id = frame_id
	_lightbox_canvas.sticker_id = sticker_id
	_lightbox_canvas.sticker_texture = _get_photo_sticker_texture(sticker_id)
	_lightbox_canvas.is_wall_pinned = is_pinned
	_lightbox_canvas.queue_redraw()

	_lightbox_caption_lbl.text = str(entry.get("caption", "Сказочное Попухово"))
	_lightbox_tags_lbl.text = _format_photo_tag_strip(entry)

	var ph_name: String = str(PHASE_NAMES.get(phase_id, phase_id))
	var fr_name: String = str(FRAME_NAMES.get(frame_id, frame_id))
	var st_name: String = str(STICKER_NAMES.get(sticker_id, ""))
	var ts: String = str(entry.get("timestamp", ""))
	var meta_parts: Array[String] = ["Время: %s" % ph_name, "Рамка: %s" % fr_name]
	if not st_name.is_empty():
		meta_parts.append("Наклейка: %s" % st_name)
	if not ts.is_empty():
		meta_parts.append(ts)
	_lightbox_meta_lbl.text = " · ".join(meta_parts)

	for ch in _lightbox_pin_holder.get_children():
		ch.queue_free()
	if is_pinned:
		_lightbox_pin_holder.add_child(_make_pinned_gold_badge(false))
	else:
		var pin_btn: Button = PopuhovoTheme.make_button("Повесить в гнёздышке ★", "", 13, Vector2(220, 38), 16, false)
		var captured_entry: Dictionary = entry
		pin_btn.pressed.connect(func() -> void: _pin_photo_to_nest_wall(captured_entry, 0))
		_lightbox_pin_holder.add_child(pin_btn)

	_photo_lightbox.visible = true


func _refresh_photos() -> void:
	if _photos_grid == null:
		return
	for ch in _photos_grid.get_children():
		ch.queue_free()

	var photos: Array[Dictionary] = FluffSystem.photo_album
	if _photos_count_lbl != null:
		_photos_count_lbl.text = "Снимки в альбоме: %d / 16 (всего снято: %d)" % [photos.size(), FluffSystem.photo_count_total]

	var is_empty: bool = photos.is_empty()
	if _photos_empty_box != null:
		_photos_empty_box.visible = is_empty
	_photos_grid.visible = not is_empty
	if is_empty:
		return

	for idx in range(photos.size()):
		var entry: Dictionary = photos[idx]
		var zone_id: String = str(entry.get("zone", "village"))
		var phase_id: String = str(entry.get("phase", "day"))
		var season_id: String = str(entry.get("season", TimeSystem.season_id if TimeSystem != null else "summer"))
		var pose_id: String = str(entry.get("pose", "smile"))
		var frame_id: String = str(entry.get("frame", "oak_postcard"))
		var sticker_id: String = str(entry.get("sticker", ""))
		var is_pinned: bool = _is_entry_pinned_on_wall(entry)

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var card_sb := StyleBoxFlat.new()
		card_sb.bg_color = Color(1.0, 0.975, 0.895, 1.0) if is_pinned else Color(0.99, 0.965, 0.905, 1.0)
		card_sb.border_color = Color("#D89A28") if is_pinned else Color("cfa968")
		card_sb.set_border_width_all(3 if is_pinned else 2)
		card_sb.set_corner_radius_all(9)
		card_sb.content_margin_left = 10
		card_sb.content_margin_right = 10
		card_sb.content_margin_top = 10
		card_sb.content_margin_bottom = 10
		card.add_theme_stylebox_override("panel", card_sb)
		_photos_grid.add_child(card)

		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_theme_constant_override("separation", 6)
		card.add_child(v)

		var thumb_frame := PanelContainer.new()
		thumb_frame.custom_minimum_size = Vector2(0, 148)
		thumb_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var tf_sb := StyleBoxFlat.new()
		tf_sb.bg_color = Color(0.14, 0.12, 0.14, 1.0)
		tf_sb.border_color = Color("#C9963A") if is_pinned else Color("8c6638")
		tf_sb.set_border_width_all(2)
		tf_sb.set_corner_radius_all(6)
		tf_sb.content_margin_left = 2
		tf_sb.content_margin_right = 2
		tf_sb.content_margin_top = 2
		tf_sb.content_margin_bottom = 2
		thumb_frame.add_theme_stylebox_override("panel", tf_sb)
		v.add_child(thumb_frame)

		var thumb_tex: Texture2D = FluffSystem.get_photo_texture(entry)

		var preview := PostcardPreviewCanvas.new()
		preview.photo_texture = thumb_tex
		preview.zone_id = zone_id
		preview.phase_id = phase_id
		preview.season_id = season_id
		preview.pose_id = pose_id
		preview.frame_id = frame_id
		preview.sticker_id = sticker_id
		preview.sticker_texture = _get_photo_sticker_texture(sticker_id)
		preview.is_wall_pinned = is_pinned
		preview.set_anchors_preset(Control.PRESET_FULL_RECT)
		thumb_frame.add_child(preview)

		# Clickable overlay to enlarge postcard in lightbox preview
		var click_btn := Button.new()
		click_btn.flat = true
		click_btn.focus_mode = Control.FOCUS_NONE
		click_btn.mouse_filter = Control.MOUSE_FILTER_PASS
		click_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		click_btn.tooltip_text = "Открыть снимок крупно"
		click_btn.set_anchors_preset(Control.PRESET_FULL_RECT)
		var empty_sb := StyleBoxEmpty.new()
		click_btn.add_theme_stylebox_override("normal", empty_sb)
		click_btn.add_theme_stylebox_override("hover", empty_sb)
		click_btn.add_theme_stylebox_override("pressed", empty_sb)
		var entry_for_lb: Dictionary = entry
		click_btn.pressed.connect(func() -> void:
			AudioSystem.play_ui_click()
			_open_photo_lightbox(entry_for_lb)
		)
		thumb_frame.add_child(click_btn)

		var cap_lbl := PopuhovoTheme.make_label(str(entry.get("caption", "Сказочное Попухово")), 14, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		cap_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(cap_lbl)

		# Neat Tag Strip: Zone · Season · Pose/Angle
		var tag_strip := PanelContainer.new()
		tag_strip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var ts_sb := StyleBoxFlat.new()
		ts_sb.bg_color = Color(0.955, 0.918, 0.835, 1.0)
		ts_sb.border_color = Color("#D2B27A")
		ts_sb.set_border_width_all(1)
		ts_sb.set_corner_radius_all(6)
		ts_sb.content_margin_left = 7
		ts_sb.content_margin_right = 7
		ts_sb.content_margin_top = 3
		ts_sb.content_margin_bottom = 3
		tag_strip.add_theme_stylebox_override("panel", ts_sb)
		v.add_child(tag_strip)

		var tag_lbl := PopuhovoTheme.make_label(_format_photo_tag_strip(entry), 11, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		tag_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tag_strip.add_child(tag_lbl)

		var ph_name: String = str(PHASE_NAMES.get(phase_id, phase_id))
		var fr_name: String = str(FRAME_NAMES.get(frame_id, frame_id))
		var st_name: String = str(STICKER_NAMES.get(sticker_id, ""))
		var meta_txt: String = "%s · %s" % [ph_name, fr_name]
		if not st_name.is_empty():
			meta_txt += " · %s" % st_name
		var meta_lbl := PopuhovoTheme.make_label(meta_txt, 11, PopuhovoTheme.INK_MUTED)
		meta_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(meta_lbl)

		var ts: String = str(entry.get("timestamp", ""))
		if not ts.is_empty():
			var ts_lbl := PopuhovoTheme.make_label(ts, 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT)
			v.add_child(ts_lbl)

		# Prominent cozy wall-pin button or gold badge
		if is_pinned:
			v.add_child(_make_pinned_gold_badge(true))
		else:
			var pin_btn: Button = _make_pill_btn("Повесить в гнёздышке ★", 12, Vector2(0, 34), 10)
			pin_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var pin_entry: Dictionary = entry
			var pin_idx: int = idx
			pin_btn.pressed.connect(func() -> void: _pin_photo_to_nest_wall(pin_entry, pin_idx))
			v.add_child(pin_btn)

	PopuhovoTheme.set_scroll_children_pass(_photos_grid)


func _process(delta: float) -> void:
	if not visible:
		return
	_clock += delta
	if _active_tab == TAB_COLLECTIONS:
		for ico in _wardrobe_icons:
			if is_instance_valid(ico):
				ico.clock = _clock
				ico.queue_redraw()
		for mb in _moth_badges:
			if is_instance_valid(mb) and mb.caught:
				mb.clock = _clock
				mb.queue_redraw()
