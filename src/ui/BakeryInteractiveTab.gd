class_name BakeryInteractiveTab
extends MarginContainer

## «Пекарня в дупле» — Interactive 16-bit storybook baking mini-game tab for the Culinary Workshop.
## Designed to fit cleanly inside a 930x456 tab content area (zero clipping at 1280x720).
## Supports two modes:
##   1. «Собрать свой торт» — live multi-layered 16-bit custom cake builder (Sponge / Cream / Topping)
##   2. «Рецепты пекарни» — 6 signature Popuhovo baked treats with real 16-bit icons & star records
## Features a 2-step tactile baking mini-game: Whisking (3 cheerful taps) -> Oven Golden Crust timing bar.

signal dish_baked(result: Dictionary)

const MODE_CUSTOM := 0
const MODE_CLASSIC := 1

const PHASE_IDLE := 0
const PHASE_WHISK := 1
const PHASE_OVEN := 2
const PHASE_RESULT := 3

const WHISK_GOAL := 3

const PATH_BG_BAKERY := "res://assets/original/interior/bakery_rect_interior_base.png"
const PATH_PROP_OVEN := "res://assets/original/interior/prop_bakery_oven.png"
const PATH_PROP_TABLE := "res://assets/original/interior/prop_bakery_dough_table.png"
const PATH_PIROZHOCHEK := "res://assets/original/ui/portrait_teacher_pirozhochek.png"

const PATH_CARD_WOOD := "res://assets/original/ui/ui_card_frame_wood.png"
const PATH_CARD_GOLD := "res://assets/original/ui/ui_card_frame_gold.png"
const PATH_CARD_ROYAL := "res://assets/original/ui/ui_card_frame_royal.png"
const PATH_BTN_GOLD_NORMAL := "res://assets/original/ui/museum_btn_gold_normal.png"
const PATH_BTN_GOLD_HOVER := "res://assets/original/ui/museum_btn_gold_hover.png"
const PATH_BTN_PARCH_NORMAL := "res://assets/original/ui/ui_btn_parchment_normal.png"
const PATH_BTN_PARCH_HOVER := "res://assets/original/ui/ui_btn_parchment_hover.png"

const PATH_ICON_STRAWBERRY := "res://assets/original/icons/berry_strawberry.png"
const PATH_ICON_CLOUDBERRY := "res://assets/original/icons/berry_cloudberry.png"
const PATH_ICON_CROWN := "res://assets/original/ui/icon_crown_gold.png"

const SPONGE_DEFS: Array[Dictionary] = [
	{
		"id": "honey",
		"label": "Медовый",
		"cake_adj": "Медовый торт",
		"color": Color("#E5A852"),
		"hi": Color("#F8CF82"),
		"shade": Color("#B67628"),
		"crumb": Color("#C98834"),
	},
	{
		"id": "chocolate",
		"label": "Шоколадный",
		"cake_adj": "Шоколадный торт",
		"color": Color("#6B3A26"),
		"hi": Color("#91573E"),
		"shade": Color("#452113"),
		"crumb": Color("#542B1B"),
	},
	{
		"id": "berry",
		"label": "Ягодный",
		"cake_adj": "Ягодный торт",
		"color": Color("#D46888"),
		"hi": Color("#F094AF"),
		"shade": Color("#9E3D5C"),
		"crumb": Color("#B84F70"),
	},
]

const CREAM_DEFS: Array[Dictionary] = [
	{
		"id": "vanilla",
		"label": "Ванильный",
		"with_phrase": "с ванильным кремом",
		"color": Color("#FFF6DF"),
		"hi": Color("#FFFFFF"),
		"shade": Color("#E5D1A8"),
	},
	{
		"id": "strawberry",
		"label": "Клубничный",
		"with_phrase": "с клубничным кремом",
		"color": Color("#FFB8CE"),
		"hi": Color("#FFE2EC"),
		"shade": Color("#DD82A0"),
	},
	{
		"id": "snow",
		"label": "Снежный",
		"with_phrase": "со снежным кремом",
		"color": Color("#DDF6FF"),
		"hi": Color("#FFFFFF"),
		"shade": Color("#A3D8EE"),
	},
]

const TOPPING_DEFS: Array[Dictionary] = [
	{
		"id": "strawberry",
		"label": "Земляника",
		"full_label": "Земляника",
		"with_phrase": "и земляникой",
		"icon": PATH_ICON_STRAWBERRY,
	},
	{
		"id": "cloudberry",
		"label": "Морошка",
		"full_label": "Морошка",
		"with_phrase": "и морошкой",
		"icon": PATH_ICON_CLOUDBERRY,
	},
	{
		"id": "crown",
		"label": "Корона",
		"full_label": "Золотая корона",
		"with_phrase": "и золотой короной",
		"icon": PATH_ICON_CROWN,
	},
]

const CLASSIC_RECIPES: Array[Dictionary] = [
	{
		"item_id": "berry_pie",
		"recipe_id": "berry_pie",
		"short": "Пирог под Куполом",
		"icon": "res://assets/original/icons/dish_berry_pie.png",
		"note": "Сочная начинка из лесных ягод под хрустящей решёткой.",
		"dough_color": Color("#E6B368"),
		"boost_berries": ["strawberry", "blueberry", "currant"],
	},
	{
		"item_id": "strawberry_cake",
		"recipe_id": "strawberry_cake",
		"short": "Клубничный тортик",
		"icon": "res://assets/original/icons/dish_strawberry_cake.png",
		"note": "Воздушный бисквит со сладкой земляникой и нежным кремом.",
		"dough_color": Color("#F2C4C9"),
		"boost_berries": ["strawberry", "cloudberry"],
	},
	{
		"item_id": "berry_pancakes",
		"recipe_id": "berry_pancakes",
		"short": "Лесные оладушки",
		"icon": "res://assets/original/icons/dish_berry_pancakes.png",
		"note": "Пышные золотистые оладушки с капелькой тёплого ягодного сока.",
		"dough_color": Color("#EBC073"),
		"boost_berries": ["raspberry", "lingonberry", "strawberry"],
	},
	{
		"item_id": "frost_cookie",
		"recipe_id": "frost_cookie",
		"short": "Снежное печенье",
		"icon": "res://assets/original/icons/craft_frost_cookie.png",
		"note": "Хрустящее зимнее печенье с сахарной снежинкой из глазури.",
		"dough_color": Color("#DFC9A6"),
		"boost_berries": ["frost_cranberry", "cloudberry", "strawberry"],
	},
	{
		"item_id": "warm_bun",
		"recipe_id": "warm_bun",
		"short": "Ореховая плюшка",
		"icon": "res://assets/original/icons/dish_warm_bun.png",
		"note": "Мягкая сдобная булочка с медовым блеском прямо из печки.",
		"dough_color": Color("#E4A856"),
		"boost_berries": ["hazelnut", "strawberry", "cloudberry"],
	},
	{
		"item_id": "mushroom_pie",
		"recipe_id": "recipe_mushroom_pie",
		"short": "Грибной пирог",
		"icon": "res://assets/original/icons/icon_mushroom_pie.png",
		"note": "Душистый пирог по рецепту Грибунчика с румяной корочкой.",
		"dough_color": Color("#D8A464"),
		"boost_berries": ["chanterelle_shroom", "blueberry", "strawberry"],
	},
]


# ==============================================================================
# BAKERY STAGE BACKDROP (LINEAR FILTERED REMASTERED INTERIOR)
# ==============================================================================

class _BakeryInteriorBackdrop extends Control:
	var bg_tex: Texture2D
	var clock: float = 0.0
	var oven_heat: float = 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		clip_contents = true

	func _draw() -> void:
		var s: Vector2 = size
		if s.x <= 8.0 or s.y <= 8.0:
			return
		if bg_tex != null:
			# Crop strictly inside the sunlit timber room (excluding black outer frame & bottom doorway arch)
			var crop := Rect2(82.0, 38.0, 476.0, 270.0)
			var sc: float = maxf(s.x / crop.size.x, s.y / crop.size.y)
			var src_w: float = s.x / sc
			var src_h: float = s.y / sc
			var src_x: float = crop.position.x + (crop.size.x - src_w) * 0.5
			var src_y: float = crop.position.y + (crop.size.y - src_h) * 0.30
			draw_texture_rect_region(bg_tex, Rect2(Vector2.ZERO, s), Rect2(src_x, src_y, src_w, src_h))
		else:
			draw_rect(Rect2(Vector2.ZERO, s), Color("#a86e3b"))

		# Gentle animated warm sunlight wash from the upper bakery windows
		var sun_a: float = 0.055 + 0.020 * sin(clock * 1.4)
		var left_beam := PackedVector2Array([
			Vector2(s.x * 0.10, 0.0),
			Vector2(s.x * 0.34, 0.0),
			Vector2(s.x * 0.44, s.y * 0.86),
			Vector2(s.x * 0.04, s.y * 0.86),
		])
		draw_colored_polygon(left_beam, Color(1.0, 0.94, 0.72, sun_a))

		var right_beam := PackedVector2Array([
			Vector2(s.x * 0.66, 0.0),
			Vector2(s.x * 0.88, 0.0),
			Vector2(s.x * 0.96, s.y * 0.82),
			Vector2(s.x * 0.56, s.y * 0.82),
		])
		draw_colored_polygon(right_beam, Color(1.0, 0.92, 0.68, sun_a * 0.85))

		# Subtle cozy hearth glow wash on the right when oven is baking
		if oven_heat > 0.01:
			var glow_a: float = clampf(oven_heat * 0.18, 0.0, 0.22) * (0.88 + 0.12 * sin(clock * 8.5))
			draw_rect(Rect2(s.x * 0.45, 0.0, s.x * 0.55, s.y), Color(1.0, 0.54, 0.14, glow_a))


# ==============================================================================
# LIVE INTERACTIVE 16-BIT BAKERY STAGE CANVAS
# ==============================================================================

class BakeryStageCanvas extends Control:
	signal stage_clicked

	var oven_tex: Texture2D
	var table_tex: Texture2D
	var pirozhochek_tex: Texture2D
	var classic_dish_tex: Texture2D

	var mode: int = MODE_CUSTOM
	var phase: int = PHASE_IDLE

	var sponge_idx: int = 0
	var cream_idx: int = 0
	var topping_idx: int = 0
	var classic_dough_color: Color = Color("#E6B368")

	var whisk_count: int = 0
	var whisk_anim: float = 0.0
	var preview_pop: float = 0.0
	var pirozh_hop: float = 0.0

	var oven_slide_t: float = 0.0
	var oven_sweet_proximity: float = 0.0
	var result_stars: int = 0
	var result_timer: float = 0.0

	var clock: float = 0.0
	var flour_puffs: Array[Dictionary] = []
	var sparkles: Array[Dictionary] = []

	func _init() -> void:
		clip_contents = true
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mouse_filter = Control.MOUSE_FILTER_PASS

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				if phase == PHASE_WHISK or phase == PHASE_OVEN:
					stage_clicked.emit()
					accept_event()

	func trigger_preview_pop() -> void:
		preview_pop = 1.0
		var s: Vector2 = size
		if s.x > 16.0 and s.y > 16.0:
			var dish_pos := Vector2(s.x * 0.43, s.y * 0.61)
			spawn_sparkles(dish_pos, 7, false)

	func trigger_whisk_burst(new_count: int) -> void:
		whisk_count = new_count
		whisk_anim = 1.0
		pirozh_hop = 0.85
		var s: Vector2 = size
		var cx: float = s.x * 0.43 if s.x > 16.0 else 210.0
		var cy: float = s.y * 0.62 if s.y > 16.0 else 186.0
		for i: int in range(14):
			var ang: float = TAU * float(i) / 14.0 + randf_range(-0.22, 0.22)
			var spd: float = randf_range(34.0, 92.0)
			flour_puffs.append({
				"x": cx + cos(ang) * randf_range(4.0, 14.0),
				"y": cy + sin(ang) * randf_range(2.0, 8.0),
				"vx": cos(ang) * spd,
				"vy": sin(ang) * spd * 0.65 - randf_range(18.0, 42.0),
				"r": randf_range(3.0, 6.0),
				"age": 0.0,
				"life": randf_range(0.45, 0.82),
			})
		spawn_sparkles(Vector2(cx, cy - 8.0), 8, false)

	func trigger_result_celebration(stars: int) -> void:
		result_stars = stars
		result_timer = 0.0
		pirozh_hop = 1.15
		preview_pop = 1.0
		var s: Vector2 = size
		var cx: float = s.x * 0.44 if s.x > 16.0 else 215.0
		var cy: float = s.y * 0.58 if s.y > 16.0 else 174.0
		spawn_sparkles(Vector2(cx, cy), 12 + stars * 6, stars >= 3)

	func spawn_sparkles(origin: Vector2, count: int, royal: bool) -> void:
		for i: int in range(count):
			var ang: float = TAU * float(i) / float(maxi(1, count)) + randf_range(-0.3, 0.3)
			var spd: float = randf_range(28.0, 88.0 if royal else 68.0)
			sparkles.append({
				"x": origin.x + randf_range(-10.0, 10.0),
				"y": origin.y + randf_range(-10.0, 8.0),
				"vx": cos(ang) * spd,
				"vy": sin(ang) * spd * 0.72 - randf_range(22.0, 48.0),
				"age": 0.0,
				"life": randf_range(0.55, 1.10),
				"arm": randf_range(3.0, 5.5 if royal else 4.2),
				"gold": royal or (i % 2 == 0),
			})

	func step(delta: float) -> void:
		clock += delta
		if whisk_anim > 0.0:
			whisk_anim = maxf(0.0, whisk_anim - delta * 2.8)
		if preview_pop > 0.0:
			preview_pop = maxf(0.0, preview_pop - delta * 3.2)
		if pirozh_hop > 0.0:
			pirozh_hop = maxf(0.0, pirozh_hop - delta * 2.6)

		var target_slide: float = 1.0 if phase == PHASE_OVEN else 0.0
		oven_slide_t = move_toward(oven_slide_t, target_slide, delta * 2.4)

		if phase == PHASE_RESULT:
			result_timer += delta
			if result_stars >= 2 and randf() < delta * (4.2 if result_stars >= 3 else 2.2):
				var s: Vector2 = size
				sparkles.append({
					"x": s.x * 0.44 + randf_range(-44.0, 44.0),
					"y": s.y * 0.60 + randf_range(-28.0, 12.0),
					"vx": randf_range(-12.0, 12.0),
					"vy": randf_range(-34.0, -18.0),
					"age": 0.0,
					"life": randf_range(0.65, 1.05),
					"arm": randf_range(3.0, 4.8),
					"gold": true,
				})

		for i: int in range(flour_puffs.size() - 1, -1, -1):
			var p: Dictionary = flour_puffs[i]
			var age: float = float(p["age"]) + delta
			if age >= float(p["life"]):
				flour_puffs.remove_at(i)
			else:
				p["age"] = age
				p["x"] = float(p["x"]) + float(p["vx"]) * delta
				p["y"] = float(p["y"]) + float(p["vy"]) * delta
				p["vx"] = float(p["vx"]) * (1.0 - delta * 2.2)
				p["vy"] = float(p["vy"]) * (1.0 - delta * 1.4) + 18.0 * delta

		for i: int in range(sparkles.size() - 1, -1, -1):
			var sp: Dictionary = sparkles[i]
			var age: float = float(sp["age"]) + delta
			if age >= float(sp["life"]):
				sparkles.remove_at(i)
			else:
				sp["age"] = age
				sp["x"] = float(sp["x"]) + float(sp["vx"]) * delta
				sp["y"] = float(sp["y"]) + float(sp["vy"]) * delta
				sp["vx"] = float(sp["vx"]) * (1.0 - delta * 1.8)
				sp["vy"] = float(sp["vy"]) - 6.0 * delta

		queue_redraw()

	func _draw_ellipse(center: Vector2, rx: float, ry: float, col: Color, segs: int = 20) -> void:
		if rx <= 0.3 or ry <= 0.3 or col.a <= 0.004:
			return
		var pts := PackedVector2Array()
		pts.resize(segs)
		for i: int in range(segs):
			var a: float = TAU * float(i) / float(segs)
			pts[i] = Vector2(center.x + cos(a) * rx, center.y + sin(a) * ry)
		draw_colored_polygon(pts, col)

	func _draw_star_4pt(px: float, py: float, arm: float, col: Color, core_col: Color) -> void:
		var sx: float = floorf(px)
		var sy: float = floorf(py)
		var h: float = maxf(1.0, floorf(arm))
		draw_rect(Rect2(sx - 1.0, sy - h, 2.0, h * 2.0), col)
		draw_rect(Rect2(sx - h, sy - 1.0, h * 2.0, 2.0), col)
		draw_rect(Rect2(sx - 1.0, sy - 1.0, 2.0, 2.0), core_col)

	func _draw_pixel_star_5pt(center: Vector2, outer_r: float, fill_col: Color, outline_col: Color) -> void:
		var pts := PackedVector2Array()
		pts.resize(10)
		var inner_r: float = outer_r * 0.46
		for i: int in range(10):
			var ang: float = -PI * 0.5 + float(i) * PI / 5.0
			var rad: float = outer_r if (i % 2 == 0) else inner_r
			pts[i] = Vector2(center.x + cos(ang) * rad, center.y + sin(ang) * rad)
		draw_colored_polygon(pts, fill_col)
		var closed := PackedVector2Array(pts)
		closed.append(pts[0])
		draw_polyline(closed, outline_col, 1.5)

	func _draw() -> void:
		var s: Vector2 = size
		if s.x <= 12.0 or s.y <= 12.0:
			return

		# === 1. Brick Hearth Oven (Right Side) ===
		var oven_w: float = 132.0
		var oven_h: float = 162.0
		var oven_x: float = floorf(s.x * 0.80 - oven_w * 0.5)
		var oven_y: float = floorf(s.y * 0.905 - oven_h)

		# Grounded oven floor shadow
		_draw_ellipse(Vector2(oven_x + oven_w * 0.48, oven_y + oven_h - 4.0), oven_w * 0.47, 11.0, Color(0.16, 0.08, 0.03, 0.34), 22)

		# Gentle chimney smoke puffs rising from the brick chimney top
		var chim_x: float = oven_x + oven_w * 0.44
		var chim_y: float = oven_y + 4.0
		for ci: int in range(4):
			var clife: float = fmod(clock * (0.58 if phase == PHASE_OVEN else 0.34) + float(ci) * 0.25, 1.0)
			var cx_p: float = chim_x + sin(clock * 2.2 + float(ci) * 1.9) * (6.0 + clife * 9.0)
			var cy_p: float = chim_y - clife * 40.0
			var cr: float = 4.5 + clife * 8.0
			var ca: float = sin(clife * PI) * (0.36 if phase == PHASE_OVEN else 0.24)
			_draw_ellipse(Vector2(cx_p, cy_p), cr * 1.2, cr * 0.85, Color(1.0, 0.96, 0.88, ca), 14)

		if oven_tex != null:
			draw_texture_rect(oven_tex, Rect2(oven_x, oven_y, oven_w, oven_h), false)

		# Animated warm flickering fire embers strictly inside the oven's brick firebox arch
		var fb_cx: float = oven_x + oven_w * 0.44
		var fb_cy: float = oven_y + oven_h * 0.545
		var heat_boost: float = 1.0 + (0.65 + oven_sweet_proximity * 0.55 if phase == PHASE_OVEN else 0.0)
		var flicker: float = 0.82 + 0.18 * sin(clock * 9.4) + 0.08 * sin(clock * 16.3)

		_draw_ellipse(
			Vector2(fb_cx, fb_cy + 1.0),
			24.0 * heat_boost * 0.85,
			15.0 * heat_boost * 0.78,
			Color(1.0, 0.48, 0.08, clampf(0.24 * flicker * heat_boost, 0.0, 0.56)),
			20
		)
		_draw_ellipse(
			Vector2(fb_cx, fb_cy + 2.0),
			15.0,
			9.0,
			Color(1.0, 0.78, 0.22, clampf(0.45 * flicker, 0.0, 0.78)),
			16
		)
		# Crisp dancing pixel flames inside the brick firebox
		for fi: int in range(3):
			var ff: float = float(fi - 1)
			var fx: float = floorf(fb_cx + ff * 6.5 + sin(clock * 8.2 + ff * 2.1) * 1.6)
			var fh: float = floorf((8.0 + 3.5 * sin(clock * 11.4 + ff * 1.7)) * (1.28 if phase == PHASE_OVEN else 0.95))
			draw_rect(Rect2(fx - 2.0, floorf(fb_cy + 5.0 - fh), 4.0, fh), Color(0.98, 0.40, 0.08, 0.86))
			var inner_h: float = maxf(3.0, fh - 3.0)
			draw_rect(Rect2(fx - 1.0, floorf(fb_cy + 5.0 - inner_h), 2.0, inner_h), Color(1.0, 0.92, 0.42, 0.95))

		# Tiny glowing ember sparks floating out of firebox
		var ember_cnt: int = 7 if phase == PHASE_OVEN else 4
		for ei: int in range(ember_cnt):
			var fe: float = float(ei)
			var elife: float = fmod(clock * (0.95 if phase == PHASE_OVEN else 0.55) + fe * 0.17, 1.0)
			var ex: float = floorf(fb_cx + sin(clock * 3.8 + fe * 2.5) * 15.0 + (fe - float(ember_cnt) * 0.5) * 2.6)
			var ey: float = floorf(fb_cy + 2.0 - elife * (38.0 if phase == PHASE_OVEN else 24.0))
			var ea: float = sin(elife * PI) * 0.92
			var ecol: Color = Color(1.0, 0.86, 0.34, ea) if (ei % 2 == 0) else Color(1.0, 0.48, 0.12, ea)
			draw_rect(Rect2(ex, ey, 2.0, 2.0), ecol)

		# === 2. Baker Teacher Pirozhochek (Left Side, gently cheering!) ===
		var pir_sz: float = 104.0
		var bob: float = sin(clock * 2.6) * 2.0
		var hop_y: float = -sin(clampf(pirozh_hop, 0.0, 1.0) * PI) * 13.0
		var pir_x: float = floorf(s.x * 0.14 - pir_sz * 0.5)
		var pir_y: float = floorf(s.y * 0.915 - pir_sz + bob + hop_y)

		_draw_ellipse(Vector2(pir_x + pir_sz * 0.50, s.y * 0.905), 32.0, 8.0, Color(0.18, 0.09, 0.03, 0.30), 18)
		if pirozhochek_tex != null:
			draw_texture_rect(pirozhochek_tex, Rect2(pir_x, pir_y, pir_sz, pir_sz), false)

		# === 3. Wooden Flour-Dusted Dough Table (Center-Left Foreground) ===
		var tbl_w: float = 174.0
		var tbl_h: float = 130.0
		var tbl_x: float = floorf(s.x * 0.445 - tbl_w * 0.5)
		var tbl_y: float = floorf(s.y * 0.96 - tbl_h)

		_draw_ellipse(Vector2(tbl_x + tbl_w * 0.5, tbl_y + tbl_h - 4.0), tbl_w * 0.48, 11.0, Color(0.16, 0.08, 0.03, 0.34), 22)
		if table_tex != null:
			draw_texture_rect(table_tex, Rect2(tbl_x, tbl_y, tbl_w, tbl_h), false)

		# === 4. Active Dish / Custom 16-bit Cake / Dough Bowl ===
		var table_anchor := Vector2(tbl_x + tbl_w * 0.50, tbl_y + 28.0)
		var oven_anchor := Vector2(fb_cx - 2.0, fb_cy + 14.0)
		var ease_t: float = smoothstep(0.0, 1.0, oven_slide_t)
		var arc_lift: float = sin(ease_t * PI) * -20.0
		var dish_pos: Vector2 = table_anchor.lerp(oven_anchor, ease_t) + Vector2(0.0, arc_lift)

		var pop_scale: float = 1.0 + sin(clampf(preview_pop, 0.0, 1.0) * PI) * 0.14
		var dish_scale: float = lerpf(1.12, 0.80, ease_t) * pop_scale

		# During Oven phase: draw wooden baker's peel beneath the dish
		if ease_t > 0.02:
			_draw_bakers_peel(dish_pos + Vector2(0.0, 8.0), ease_t)

		# Result celebration sunburst glow behind dish
		if phase == PHASE_RESULT:
			var halo_pulse: float = 0.85 + 0.15 * sin(clock * 4.6)
			var halo_col: Color = Color(1.0, 0.88, 0.34, 0.30 * halo_pulse) if result_stars >= 3 else Color(1.0, 0.82, 0.48, 0.20 * halo_pulse)
			_draw_ellipse(dish_pos + Vector2(0.0, -14.0), 54.0 * halo_pulse, 42.0 * halo_pulse, halo_col, 24)
			if result_stars >= 3:
				for ray_i: int in range(8):
					var ang: float = clock * 0.7 + float(ray_i) * TAU / 8.0
					var p1: Vector2 = dish_pos + Vector2(0.0, -16.0) + Vector2(cos(ang), sin(ang)) * 18.0
					var p2: Vector2 = dish_pos + Vector2(0.0, -16.0) + Vector2(cos(ang), sin(ang)) * 46.0
					draw_line(p1, p2, Color(1.0, 0.94, 0.56, 0.34), 2.0)

		if phase == PHASE_WHISK:
			_draw_whisking_bowl(table_anchor)
		else:
			if mode == MODE_CUSTOM:
				_draw_custom_cake(dish_pos, dish_scale)
			else:
				_draw_classic_dish(dish_pos, dish_scale)

			# Warm golden crust aura when inside oven sweet spot
			if phase == PHASE_OVEN and oven_sweet_proximity > 0.15:
				var aura_a: float = clampf(oven_sweet_proximity * 0.45, 0.0, 0.45) * (0.85 + 0.15 * sin(clock * 12.0))
				_draw_ellipse(dish_pos + Vector2(0.0, -12.0), 34.0, 26.0, Color(1.0, 0.90, 0.36, aura_a), 20)

		# Warm rising steam ribbons when baking or freshly baked
		if phase == PHASE_OVEN or phase == PHASE_RESULT:
			var steam_origin: Vector2 = dish_pos + Vector2(0.0, -48.0 if mode == MODE_CUSTOM else -34.0)
			for si: int in range(3):
				var slife: float = fmod(clock * 0.65 + float(si) * 0.33, 1.0)
				var sx_s: float = steam_origin.x + float(si - 1) * 16.0 + sin(clock * 3.2 + float(si) * 2.1 + slife * 4.0) * 5.0
				var sy_s: float = steam_origin.y - slife * 32.0
				var sa: float = sin(slife * PI) * 0.52
				_draw_ellipse(Vector2(sx_s, sy_s), 5.0 + slife * 4.0, 3.0 + slife * 2.5, Color(1.0, 0.98, 0.92, sa), 12)

		# Floating earned stars above dish during Result Celebration (cleanly above crown/berries!)
		if phase == PHASE_RESULT and result_stars > 0:
			var star_y_base: float = dish_pos.y - (88.0 if mode == MODE_CUSTOM else 68.0)
			for st_i: int in range(result_stars):
				var offset_idx: float = float(st_i) - float(result_stars - 1) * 0.5
				var sx_st: float = dish_pos.x + offset_idx * 26.0
				var sy_st: float = star_y_base - absf(offset_idx) * 4.0 + sin(clock * 4.0 + float(st_i) * 1.1) * 3.0
				var enter_sc: float = clampf((result_timer - float(st_i) * 0.09) * 5.0, 0.0, 1.0)
				if enter_sc > 0.05:
					var rad: float = (11.0 if result_stars >= 3 else 9.5) * (0.5 + 0.5 * enter_sc)
					_draw_pixel_star_5pt(Vector2(sx_st, sy_st), rad, Color("#FFE15A"), Color("#8A4E0B"))

		# === 5. Flour Cloud Puffs & Celebration Sparkles ===
		for p: Dictionary in flour_puffs:
			var prog: float = float(p["age"]) / maxf(0.01, float(p["life"]))
			var alpha: float = (1.0 - prog) * 0.88
			var rad: float = float(p["r"]) * (0.7 + prog * 0.95)
			_draw_ellipse(Vector2(float(p["x"]), float(p["y"])), rad * 1.15, rad * 0.9, Color(1.0, 0.98, 0.93, alpha), 10)

		for sp: Dictionary in sparkles:
			var prog: float = float(sp["age"]) / maxf(0.01, float(sp["life"]))
			var alpha: float = sin(prog * PI) * 0.95
			var arm: float = float(sp["arm"]) * (0.7 + 0.4 * sin(prog * PI))
			var col: Color = Color(1.0, 0.86, 0.32, alpha) if bool(sp["gold"]) else Color(1.0, 0.78, 0.86, alpha)
			_draw_star_4pt(float(sp["x"]), float(sp["y"]), arm, col, Color(1.0, 1.0, 0.96, alpha))

		# Subtle warm darkwood inner border around stage
		draw_rect(Rect2(1.0, 1.0, s.x - 2.0, s.y - 2.0), Color("#5a3214"), false, 2.0)

	func _draw_bakers_peel(pos: Vector2, alpha_t: float) -> void:
		var a: float = clampf(alpha_t * 2.0, 0.0, 1.0)
		# Wooden handle pointing toward the dough table
		draw_line(pos + Vector2(-42.0, 10.0), pos + Vector2(-12.0, 2.0), Color(0.56, 0.34, 0.16, a), 5.0)
		draw_line(pos + Vector2(-42.0, 9.0), pos + Vector2(-12.0, 1.0), Color(0.76, 0.52, 0.28, a), 2.0)
		# Flat wooden paddle beneath the pastry
		_draw_ellipse(pos + Vector2(0.0, 2.0), 32.0, 9.0, Color(0.45, 0.25, 0.11, a), 18)
		_draw_ellipse(pos, 30.0, 7.5, Color(0.75, 0.50, 0.26, a), 18)

	func _draw_whisking_bowl(anchor: Vector2) -> void:
		var p: float = 2.0
		var squish: float = sin(clampf(whisk_anim, 0.0, 1.0) * PI) * 0.18
		var puff_growth: float = float(whisk_count) * 4.5
		var bx: float = floorf(anchor.x)
		var by: float = floorf(anchor.y + 4.0)

		# Bowl shadow
		_draw_ellipse(Vector2(bx, by + 10.0), 34.0, 8.0, Color(0.20, 0.10, 0.04, 0.32), 18)

		# Puffy dough mound rising higher with each whisk tap!
		var dough_col: Color = SPONGE_DEFS[clampi(sponge_idx, 0, SPONGE_DEFS.size() - 1)]["color"] if mode == MODE_CUSTOM else classic_dough_color
		var dough_hi: Color = dough_col.lightened(0.28)
		var dough_rx: float = (22.0 + puff_growth * 0.55) * (1.0 + squish)
		var dough_ry: float = (11.0 + puff_growth * 0.72) * (1.0 - squish * 0.5)
		var dough_y: float = by - 12.0 - puff_growth * 0.55
		_draw_ellipse(Vector2(bx, dough_y), dough_rx + 2.0, dough_ry + 2.0, Color("#5a3319"), 20)
		_draw_ellipse(Vector2(bx, dough_y), dough_rx, dough_ry, dough_col, 20)
		_draw_ellipse(Vector2(bx - 5.0, dough_y - dough_ry * 0.28), dough_rx * 0.45, dough_ry * 0.38, dough_hi, 14)

		# Cozy ceramic honey-glazed mixing bowl (16-bit stepped pixels)
		var bowl_out := Color("#542d16")
		var bowl_main := Color("#f5dfb4")
		var bowl_stripe := Color("#d85c54")
		var bowl_shade := Color("#d5b683")
		draw_rect(Rect2(bx - 30.0, by - 12.0, 60.0, 4.0), bowl_out)
		draw_rect(Rect2(bx - 28.0, by - 10.0, 56.0, 10.0), bowl_main)
		draw_rect(Rect2(bx - 26.0, by, 52.0, 8.0), bowl_main)
		draw_rect(Rect2(bx - 22.0, by + 8.0, 44.0, 4.0), bowl_shade)
		draw_rect(Rect2(bx - 27.0, by - 4.0, 54.0, 3.0), bowl_stripe)
		# Crisp pixel rim highlight & outline
		draw_rect(Rect2(bx - 28.0, by - 10.0, 56.0, p), Color("#fff9ea"))
		draw_rect(Rect2(bx - 30.0, by - 10.0, p, 12.0), bowl_out)
		draw_rect(Rect2(bx + 28.0, by - 10.0, p, 12.0), bowl_out)
		draw_rect(Rect2(bx - 26.0, by + 2.0, p, 8.0), bowl_out)
		draw_rect(Rect2(bx + 24.0, by + 2.0, p, 8.0), bowl_out)
		draw_rect(Rect2(bx - 22.0, by + 10.0, 44.0, p), bowl_out)

		# Animated wooden-handle balloon whisk swinging briskly on each tap!
		var swing: float = sin(whisk_anim * PI * 3.0) * 16.0 + sin(clock * 3.4) * 2.5
		var w_base := Vector2(bx + 6.0 + swing * 0.55, dough_y - 2.0)
		var w_top := Vector2(bx + 24.0 + swing, dough_y - 34.0)
		# Wire loops dipping into the batter
		var wire_col := Color("#dce3eb")
		var wire_dark := Color("#667382")
		for wi: int in range(-1, 2):
			var off_x: float = float(wi) * 5.0
			draw_line(w_base + Vector2(off_x, 2.0), w_base.lerp(w_top, 0.44) + Vector2(off_x * 0.35, 0.0), wire_dark, 3.0)
			draw_line(w_base + Vector2(off_x, 2.0), w_base.lerp(w_top, 0.44) + Vector2(off_x * 0.35, 0.0), wire_col, 1.5)
		# Warm oak handle
		var h_start: Vector2 = w_base.lerp(w_top, 0.42)
		draw_line(h_start, w_top, Color("#4b260f"), 7.0)
		draw_line(h_start, w_top, Color("#b9743a"), 4.0)
		draw_line(h_start + Vector2(-1.0, 0.0), w_top + Vector2(-1.0, 0.0), Color("#e5a560"), 1.5)

	func _draw_classic_dish(pos: Vector2, sc: float) -> void:
		var cx: float = floorf(pos.x)
		var cy: float = floorf(pos.y)
		# Grounded plate shadow & ruffled porcelain dish
		_draw_ellipse(Vector2(cx, cy + 8.0 * sc), 34.0 * sc, 9.0 * sc, Color(0.18, 0.09, 0.03, 0.30), 18)
		_draw_ellipse(Vector2(cx, cy + 4.0 * sc), 32.0 * sc, 10.0 * sc, Color("#6b4423"), 20)
		_draw_ellipse(Vector2(cx, cy + 2.5 * sc), 29.0 * sc, 8.5 * sc, Color("#fff7e8"), 20)
		_draw_ellipse(Vector2(cx, cy + 2.5 * sc), 22.0 * sc, 6.0 * sc, Color("#f2dfbe"), 18)

		# Real 16-bit dish icon crisp NEAREST-scaled
		var ico_sz: float = floorf(56.0 * sc)
		if classic_dish_tex != null:
			draw_texture_rect(
				classic_dish_tex,
				Rect2(floorf(cx - ico_sz * 0.5), floorf(cy - ico_sz * 0.78), ico_sz, ico_sz),
				false
			)
		else:
			_draw_ellipse(Vector2(cx, cy - 12.0 * sc), 20.0 * sc, 12.0 * sc, classic_dough_color, 16)

	func _draw_custom_cake(pos: Vector2, sc: float) -> void:
		var p: float = maxf(1.5, 2.0 * sc)
		var cx: float = floorf(pos.x)
		var cy: float = floorf(pos.y + 3.0 * sc)

		var sp: Dictionary = SPONGE_DEFS[clampi(sponge_idx, 0, SPONGE_DEFS.size() - 1)]
		var cr: Dictionary = CREAM_DEFS[clampi(cream_idx, 0, CREAM_DEFS.size() - 1)]
		var top_id: String = str(TOPPING_DEFS[clampi(topping_idx, 0, TOPPING_DEFS.size() - 1)]["id"])

		var sp_col: Color = sp["color"]
		var sp_hi: Color = sp["hi"]
		var sp_sh: Color = sp["shade"]
		var sp_cr: Color = sp["crumb"]

		var cr_col: Color = cr["color"]
		var cr_hi: Color = cr["hi"]
		var cr_sh: Color = cr["shade"]

		var outline := Color("#462311")

		# 1. Porcelain cake stand & scalloped doily plate
		_draw_ellipse(Vector2(cx, cy + 4.5 * p), 21.0 * p, 5.2 * p, Color(0.16, 0.08, 0.03, 0.30), 20)
		_draw_ellipse(Vector2(cx, cy + 2.5 * p), 19.5 * p, 5.4 * p, outline, 22)
		_draw_ellipse(Vector2(cx, cy + 1.8 * p), 18.2 * p, 4.6 * p, Color("#fff8eb"), 22)
		_draw_ellipse(Vector2(cx, cy + 1.8 * p), 14.5 * p, 3.4 * p, Color("#f2dfb8"), 18)

		# 2. Bottom Sponge Tier
		var b_w: float = 28.0 * p
		var b_h: float = 11.0 * p
		var b_x: float = floorf(cx - b_w * 0.5)
		var b_y: float = floorf(cy - b_h + 1.0 * p)

		draw_rect(Rect2(b_x - p, b_y - p, b_w + 2.0 * p, b_h + 2.0 * p), outline)
		draw_rect(Rect2(b_x, b_y, b_w, b_h), sp_col)
		# Left sunlit highlight & right shading for rich 16-bit depth
		draw_rect(Rect2(b_x, b_y, 5.0 * p, b_h), sp_hi)
		draw_rect(Rect2(b_x + b_w - 6.0 * p, b_y, 6.0 * p, b_h), sp_sh)
		# Middle cream filling layer stripe
		var fill_y: float = floorf(b_y + b_h * 0.52)
		draw_rect(Rect2(b_x, fill_y, b_w, 2.0 * p), cr_col)
		draw_rect(Rect2(b_x + b_w - 6.0 * p, fill_y, 6.0 * p, 2.0 * p), cr_sh)
		# Tiny sponge crumb pixels
		draw_rect(Rect2(b_x + 7.0 * p, b_y + 7.5 * p, p, p), sp_cr)
		draw_rect(Rect2(b_x + 15.0 * p, b_y + 8.0 * p, p, p), sp_cr)
		draw_rect(Rect2(b_x + 20.0 * p, b_y + 7.5 * p, p, p), sp_cr)

		# 3. Bottom Tier Scalloped Dripping Cream Blanket
		var drip_depths: Array[float] = [3.0, 5.0, 3.5, 5.5, 3.0, 4.5, 3.5]
		var seg_w: float = b_w / float(drip_depths.size())
		draw_rect(Rect2(b_x - p, b_y - 2.0 * p, b_w + 2.0 * p, 3.0 * p), outline)
		draw_rect(Rect2(b_x, b_y - p, b_w, 2.5 * p), cr_hi)
		for di: int in range(drip_depths.size()):
			var dx: float = floorf(b_x + float(di) * seg_w)
			var dh: float = drip_depths[di] * p
			var d_col: Color = cr_sh if di >= drip_depths.size() - 2 else cr_col
			draw_rect(Rect2(dx, b_y + p, ceilf(seg_w), dh), d_col)
			draw_rect(Rect2(dx, b_y + p + dh, ceilf(seg_w), p * 0.75), outline)
			if di < 2:
				draw_rect(Rect2(dx + p * 0.5, b_y + p, p, dh * 0.5), cr_hi)

		# 4. Upper Sponge Tier
		var u_w: float = 20.0 * p
		var u_h: float = 9.0 * p
		var u_x: float = floorf(cx - u_w * 0.5)
		var u_y: float = floorf(b_y - u_h - p)

		draw_rect(Rect2(u_x - p, u_y - p, u_w + 2.0 * p, u_h + 2.0 * p), outline)
		draw_rect(Rect2(u_x, u_y, u_w, u_h), sp_col)
		draw_rect(Rect2(u_x, u_y, 4.0 * p, u_h), sp_hi)
		draw_rect(Rect2(u_x + u_w - 4.5 * p, u_y, 4.5 * p, u_h), sp_sh)
		var u_fill_y: float = floorf(u_y + u_h * 0.54)
		draw_rect(Rect2(u_x, u_fill_y, u_w, 1.5 * p), cr_col)
		draw_rect(Rect2(u_x + u_w - 4.5 * p, u_fill_y, 4.5 * p, 1.5 * p), cr_sh)

		# 5. Upper Tier Lush Frosting Crown & Piped Cream Swirls
		var u_drips: Array[float] = [2.5, 4.2, 2.8, 4.4, 2.6]
		var u_seg_w: float = u_w / float(u_drips.size())
		draw_rect(Rect2(u_x - p, u_y - 2.5 * p, u_w + 2.0 * p, 3.5 * p), outline)
		draw_rect(Rect2(u_x, u_y - 1.5 * p, u_w, 3.0 * p), cr_hi)
		for ui: int in range(u_drips.size()):
			var ux: float = floorf(u_x + float(ui) * u_seg_w)
			var udh: float = u_drips[ui] * p
			var u_dcol: Color = cr_sh if ui == u_drips.size() - 1 else cr_col
			draw_rect(Rect2(ux, u_y + p, ceilf(u_seg_w), udh), u_dcol)
			draw_rect(Rect2(ux, u_y + p + udh, ceilf(u_seg_w), p * 0.75), outline)

		# Little piped cream dollops along lower ledge
		for pi: int in range(3):
			var px_d: float = b_x + (2.2 + float(pi) * 11.8) * p
			if pi == 1:
				continue
			_draw_ellipse(Vector2(px_d, b_y - 1.2 * p), 2.3 * p, 1.8 * p, outline, 10)
			_draw_ellipse(Vector2(px_d, b_y - 1.5 * p), 1.8 * p, 1.3 * p, cr_hi, 10)

		# 6. Signature 16-bit Pixel Topping!
		var top_y: float = floorf(u_y - 2.0 * p)
		match top_id:
			"strawberry":
				_draw_pixel_strawberry(Vector2(cx - 5.5 * p, top_y - 1.5 * p), p * 0.92)
				_draw_pixel_strawberry(Vector2(cx + 5.5 * p, top_y - 1.5 * p), p * 0.92)
				_draw_pixel_strawberry(Vector2(cx, top_y - 3.6 * p), p * 1.12)
			"cloudberry":
				_draw_pixel_cloudberry(Vector2(cx - 5.5 * p, top_y - 1.4 * p), p * 0.92)
				_draw_pixel_cloudberry(Vector2(cx + 5.5 * p, top_y - 1.4 * p), p * 0.92)
				_draw_pixel_cloudberry(Vector2(cx, top_y - 3.4 * p), p * 1.12)
			"crown":
				_draw_pixel_gold_crown(Vector2(cx, top_y - 1.0 * p), p, cr_hi)

	func _draw_pixel_strawberry(center: Vector2, p: float) -> void:
		var x: float = floorf(center.x)
		var y: float = floorf(center.y)
		# Emerald pixel leaves at base
		draw_rect(Rect2(x - 3.2 * p, y - 0.5 * p, 6.4 * p, 1.8 * p), Color("#266024"))
		draw_rect(Rect2(x - 2.6 * p, y - 0.2 * p, 5.2 * p, 1.2 * p), Color("#4eb545"))
		# Plump ruby berry body
		draw_rect(Rect2(x - 2.6 * p, y - 3.8 * p, 5.2 * p, 4.2 * p), Color("#6d0e22"))
		draw_rect(Rect2(x - 2.0 * p, y - 3.4 * p, 4.0 * p, 3.4 * p), Color("#e42c49"))
		draw_rect(Rect2(x - 1.4 * p, y - 4.4 * p, 2.8 * p, 1.4 * p), Color("#e42c49"))
		# Bright gloss & tiny golden strawberry seeds
		draw_rect(Rect2(x - 1.4 * p, y - 3.2 * p, 1.2 * p, 1.2 * p), Color("#ff9bb0"))
		draw_rect(Rect2(x + 0.5 * p, y - 2.6 * p, 0.8 * p, 0.8 * p), Color("#ffe47c"))
		draw_rect(Rect2(x - 0.8 * p, y - 1.4 * p, 0.8 * p, 0.8 * p), Color("#ffe47c"))
		draw_rect(Rect2(x + 0.9 * p, y - 1.2 * p, 0.8 * p, 0.8 * p), Color("#ffe47c"))

	func _draw_pixel_cloudberry(center: Vector2, p: float) -> void:
		var x: float = floorf(center.x)
		var y: float = floorf(center.y)
		# Mint-green northern leaves
		draw_rect(Rect2(x - 3.4 * p, y - 0.4 * p, 6.8 * p, 1.8 * p), Color("#2d6330"))
		draw_rect(Rect2(x - 2.8 * p, y - 0.1 * p, 5.6 * p, 1.1 * p), Color("#59b45a"))
		# Clustered amber-gold drupelets (characteristic cloudberry silhouette!)
		var drups: Array[Vector2] = [
			Vector2(-1.6, -1.2), Vector2(0.0, -1.0), Vector2(1.6, -1.2),
			Vector2(-1.1, -2.8), Vector2(1.1, -2.8), Vector2(0.0, -3.7),
		]
		for d: Vector2 in drups:
			draw_rect(Rect2(x + (d.x - 1.1) * p, y + (d.y - 1.1) * p, 2.2 * p, 2.2 * p), Color("#8c4308"))
		for d: Vector2 in drups:
			draw_rect(Rect2(x + (d.x - 0.8) * p, y + (d.y - 0.8) * p, 1.6 * p, 1.6 * p), Color("#ffad2b"))
			draw_rect(Rect2(x + (d.x - 0.6) * p, y + (d.y - 0.6) * p, 0.7 * p, 0.7 * p), Color("#fff09c"))

	func _draw_pixel_gold_crown(base: Vector2, p: float, cushion_col: Color) -> void:
		var x: float = floorf(base.x)
		var y: float = floorf(base.y)
		# Soft whipped cream cushion under crown
		_draw_ellipse(Vector2(x, y - 0.5 * p), 6.2 * p, 2.2 * p, Color("#462311"), 12)
		_draw_ellipse(Vector2(x, y - 0.8 * p), 5.5 * p, 1.8 * p, cushion_col, 12)
		# Royal golden crown outline + body
		var out_c := Color("#613506")
		var gold_d := Color("#cc8412")
		var gold_m := Color("#ffd447")
		var gold_h := Color("#fff7b8")
		# Base band
		draw_rect(Rect2(x - 6.0 * p, y - 4.2 * p, 12.0 * p, 3.4 * p), out_c)
		draw_rect(Rect2(x - 5.2 * p, y - 3.6 * p, 10.4 * p, 2.2 * p), gold_m)
		draw_rect(Rect2(x + 2.0 * p, y - 3.6 * p, 3.2 * p, 2.2 * p), gold_d)
		# 3 Royal spires
		draw_rect(Rect2(x - 6.0 * p, y - 7.4 * p, 2.8 * p, 3.8 * p), out_c)
		draw_rect(Rect2(x - 5.2 * p, y - 6.8 * p, 1.6 * p, 3.4 * p), gold_h)
		draw_rect(Rect2(x - 1.8 * p, y - 8.8 * p, 3.6 * p, 5.2 * p), out_c)
		draw_rect(Rect2(x - 1.1 * p, y - 8.0 * p, 2.2 * p, 4.6 * p), gold_m)
		draw_rect(Rect2(x - 1.1 * p, y - 8.0 * p, 1.0 * p, 4.0 * p), gold_h)
		draw_rect(Rect2(x + 3.2 * p, y - 7.4 * p, 2.8 * p, 3.8 * p), out_c)
		draw_rect(Rect2(x + 3.8 * p, y - 6.8 * p, 1.6 * p, 3.4 * p), gold_d)
		# Crown pearls on spire tips & ruby center jewel
		draw_rect(Rect2(x - 5.2 * p, y - 8.0 * p, 1.4 * p, 1.4 * p), Color("#fffcf0"))
		draw_rect(Rect2(x - 0.7 * p, y - 9.6 * p, 1.5 * p, 1.5 * p), Color("#fffcf0"))
		draw_rect(Rect2(x + 3.8 * p, y - 8.0 * p, 1.4 * p, 1.4 * p), Color("#fffcf0"))
		draw_rect(Rect2(x - 1.0 * p, y - 3.2 * p, 2.0 * p, 1.5 * p), Color("#e62b4f"))
		# Animated royal twinkle glint
		var glint: float = 0.55 + 0.45 * sin(clock * 4.8)
		_draw_star_4pt(x - 0.5 * p, y - 9.2 * p, 2.4 * p * glint, Color(1.0, 0.96, 0.60, glint), Color(1.0, 1.0, 1.0, glint))


# ==============================================================================
# STEP 2: OVEN TIMING BAR («ЗОЛОТАЯ КОРОЧКА В ПЕЧКЕ»)
# ==============================================================================

class OvenTimingBar extends Control:
	signal bar_clicked

	var pointer_pos: float = 0.5
	var sweet_center: float = 0.5
	var gold_half: float = 0.115
	var amber_half: float = 0.27
	var clock: float = 0.0
	var locked_pos: float = -1.0

	func _init() -> void:
		custom_minimum_size = Vector2(260.0, 42.0)
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				bar_clicked.emit()
				accept_event()

	func evaluate_stars() -> int:
		var dist: float = absf(pointer_pos - sweet_center)
		if dist <= gold_half:
			return 3
		if dist <= amber_half:
			return 2
		return 1

	func get_sweet_proximity() -> float:
		var dist: float = absf(pointer_pos - sweet_center)
		if dist <= gold_half:
			return 1.0
		if dist <= amber_half:
			return clampf(1.0 - (dist - gold_half) / maxf(0.01, amber_half - gold_half), 0.0, 1.0) * 0.65
		return 0.0

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 16.0 or h <= 10.0:
			return

		var pad_x: float = 10.0
		var track_y: float = 13.0
		var track_h: float = h - 22.0
		var track_w: float = w - pad_x * 2.0

		# Carved oak outer bezel
		draw_rect(Rect2(pad_x - 3.0, track_y - 3.0, track_w + 6.0, track_h + 6.0), Color("#4c2810"))
		draw_rect(Rect2(pad_x - 2.0, track_y - 2.0, track_w + 4.0, track_h + 4.0), Color("#8c5729"))

		# Base warm-to-toasted hearth gradient segments (pale dough -> toasted crust)
		draw_rect(Rect2(pad_x, track_y, track_w * 0.5, track_h), Color("#e5cca0"))
		draw_rect(Rect2(pad_x + track_w * 0.5, track_y, track_w * 0.5, track_h), Color("#b56c3b"))

		# ★★ Румяный amber band
		var a_l: float = clampf(sweet_center - amber_half, 0.0, 1.0)
		var a_r: float = clampf(sweet_center + amber_half, 0.0, 1.0)
		draw_rect(Rect2(pad_x + a_l * track_w, track_y, (a_r - a_l) * track_w, track_h), Color("#e8a43c"))

		# ★★★ Королевский сорт radiant golden honey sweet spot
		var g_l: float = clampf(sweet_center - gold_half, 0.0, 1.0)
		var g_r: float = clampf(sweet_center + gold_half, 0.0, 1.0)
		var gx: float = pad_x + g_l * track_w
		var gw: float = (g_r - g_l) * track_w
		var shimmer: float = 0.85 + 0.15 * sin(clock * 6.0)
		draw_rect(Rect2(gx, track_y, gw, track_h), Color(1.0, 0.88 * shimmer + 0.12, 0.34, 1.0))
		draw_rect(Rect2(gx + 2.0, track_y + 2.0, maxf(2.0, gw - 4.0), 4.0), Color(1.0, 0.98, 0.78, 0.88))
		# Crisp gold sweet-spot edge ticks
		draw_line(Vector2(gx, track_y), Vector2(gx, track_y + track_h), Color("#8a4b09"), 1.5)
		draw_line(Vector2(gx + gw, track_y), Vector2(gx + gw, track_y + track_h), Color("#8a4b09"), 1.5)

		# Subtle top glass sheen on the whole track
		draw_rect(Rect2(pad_x, track_y, track_w, 3.0), Color(1.0, 0.97, 0.88, 0.25))

		# Center crown pip above sweet spot
		var scx: float = pad_x + sweet_center * track_w
		draw_colored_polygon(
			PackedVector2Array([
				Vector2(scx, track_y - 2.0),
				Vector2(scx - 5.0, track_y - 9.0),
				Vector2(scx + 5.0, track_y - 9.0),
			]),
			Color("#ffd84a")
		)

		# Gliding brass & flame heat pointer
		var px: float = pad_x + clampf(pointer_pos, 0.0, 1.0) * track_w
		var in_gold: bool = absf(pointer_pos - sweet_center) <= gold_half
		var ptr_col: Color = Color("#fff4a3") if in_gold else Color("#ff8a2b")
		var ptr_rim := Color("#461e06")

		# Pointer vertical glowing bar
		draw_rect(Rect2(px - 3.5, track_y - 3.0, 7.0, track_h + 6.0), ptr_rim)
		draw_rect(Rect2(px - 2.0, track_y - 2.0, 4.0, track_h + 4.0), ptr_col)

		# Pointer top & bottom triangular brass nibs
		draw_colored_polygon(
			PackedVector2Array([Vector2(px, track_y + 1.0), Vector2(px - 7.0, track_y - 8.0), Vector2(px + 7.0, track_y - 8.0)]),
			ptr_rim
		)
		draw_colored_polygon(
			PackedVector2Array([Vector2(px, track_y - 1.0), Vector2(px - 5.0, track_y - 7.0), Vector2(px + 5.0, track_y - 7.0)]),
			ptr_col
		)
		draw_colored_polygon(
			PackedVector2Array([Vector2(px, track_y + track_h - 1.0), Vector2(px - 6.0, track_y + track_h + 7.0), Vector2(px + 6.0, track_y + track_h + 7.0)]),
			ptr_rim
		)
		draw_colored_polygon(
			PackedVector2Array([Vector2(px, track_y + track_h + 1.0), Vector2(px - 4.0, track_y + track_h + 6.0), Vector2(px + 4.0, track_y + track_h + 6.0)]),
			ptr_col
		)


# ==============================================================================
# STATE & UI REFERENCES
# ==============================================================================

var _tex_cache: Dictionary = {}

var _mode: int = MODE_CUSTOM
var _phase: int = PHASE_IDLE

var _sel_sponge: int = 0
var _sel_cream: int = 0
var _sel_topping: int = 0
var _use_berry_boost: bool = true

var _sel_classic_idx: int = 0

var _whisk_taps: int = 0
var _oven_t: float = 0.0
var _oven_speed: float = 1.65
var _oven_dir: float = 1.0
var _active_boost_berry: String = ""

var _last_result: Dictionary = {}
var _placed_on_table: bool = false
var _session_custom_bakes: int = 0

# Left side widgets
var _backdrop: _BakeryInteriorBackdrop
var _stage: BakeryStageCanvas
var _speech_lbl: Label
var _stage_title_lbl: Label

var _hearth_idle_box: Control
var _hearth_idle_bonus_lbl: Label

var _hearth_whisk_box: Control
var _whisk_pip_panels: Array[PanelContainer] = []
var _whisk_pip_lbls: Array[Label] = []
var _whisk_bonus_lbl: Label

var _hearth_oven_box: Control
var _oven_bar: OvenTimingBar
var _oven_hint_lbl: Label

var _hearth_result_box: Control
var _res_stars_lbl: Label
var _res_dish_lbl: Label
var _res_rewards_lbl: Label
var _nest_table_btn: Button

# Right side widgets
var _mode_custom_btn: Button
var _mode_classic_btn: Button

var _custom_panel: VBoxContainer
var _sponge_btns: Array[Button] = []
var _cream_btns: Array[Button] = []
var _topping_btns: Array[Button] = []
var _berry_boost_btn: Button
var _berry_stock_lbl: Label
var _custom_name_lbl: Label
var _custom_layers_lbl: Label
var _custom_record_lbl: Label

var _classic_panel: VBoxContainer
var _classic_scroll: ScrollContainer
var _classic_cards: Array[Dictionary] = []
var _classic_title_lbl: Label
var _classic_desc_lbl: Label
var _classic_pantry_lbl: Label

var _primary_btn: Button


# ==============================================================================
# LIFECYCLE
# ==============================================================================

func _init() -> void:
	name = "BakeryInteractiveTab"
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL


func _ready() -> void:
	add_theme_constant_override("margin_left", 4)
	add_theme_constant_override("margin_right", 4)
	add_theme_constant_override("margin_top", 2)
	add_theme_constant_override("margin_bottom", 2)
	_build_ui()
	refresh_tab()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var dt: float = minf(delta, 0.05)

	if _phase == PHASE_OVEN and _oven_bar != null:
		_oven_t += dt * _oven_speed * _oven_dir
		if _oven_t >= 1.0:
			_oven_t = 1.0
			_oven_dir = -1.0
		elif _oven_t <= 0.0:
			_oven_t = 0.0
			_oven_dir = 1.0
		# Soft smoothstep easing near the ends makes the timing feel cozy and responsive
		_oven_bar.pointer_pos = smoothstep(0.0, 1.0, _oven_t)
		_oven_bar.clock += dt
		_oven_bar.queue_redraw()
		if _stage != null:
			_stage.oven_sweet_proximity = _oven_bar.get_sweet_proximity()
		if _backdrop != null:
			_backdrop.oven_heat = 0.65 + _oven_bar.get_sweet_proximity() * 0.45
	else:
		if _backdrop != null:
			_backdrop.oven_heat = move_toward(_backdrop.oven_heat, 0.0, dt * 1.8)
		if _stage != null:
			_stage.oven_sweet_proximity = 0.0

	if _backdrop != null:
		_backdrop.clock += dt
		_backdrop.queue_redraw()
	if _stage != null:
		_stage.step(dt)


# ==============================================================================
# PUBLIC API
# ==============================================================================

func refresh_tab() -> void:
	if _stage == null:
		return
	_sync_stage_preview()
	_refresh_mode_tabs()
	_refresh_custom_controls()
	_refresh_classic_cards()
	_refresh_hearth_strip()
	_refresh_primary_button()
	_refresh_speech_and_badge()


func handle_action_key() -> bool:
	if not is_visible_in_tree():
		return false
	_on_primary_action_pressed()
	return true


# ==============================================================================
# TEXTURE & STORYBOOK STYLE HELPERS
# ==============================================================================

func _get_tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	if path.is_empty():
		return null
	if ResourceLoader.exists(path):
		var res: Resource = load(path)
		if res is Texture2D:
			_tex_cache[path] = res as Texture2D
			return res as Texture2D
	var abs_p: String = ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_p):
		var img := Image.new()
		if img.load(abs_p) == OK:
			var itex: ImageTexture = ImageTexture.create_from_image(img)
			_tex_cache[path] = itex
			return itex
	return null


func _make_9slice(tex: Texture2D, ml: int, mr: int, mt: int, mb: int, cl: int, cr: int, ct: int, cb: int) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = tex
	s.texture_margin_left = ml
	s.texture_margin_right = mr
	s.texture_margin_top = mt
	s.texture_margin_bottom = mb
	s.content_margin_left = cl
	s.content_margin_right = cr
	s.content_margin_top = ct
	s.content_margin_bottom = cb
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	return s


func _make_card_style(kind: String, pad_x: int = 10, pad_y: int = 9) -> StyleBox:
	var path: String = PATH_CARD_WOOD
	if kind == "gold":
		path = PATH_CARD_GOLD
	elif kind == "royal":
		path = PATH_CARD_ROYAL
	var tex: Texture2D = _get_tex(path)
	if tex != null:
		return _make_9slice(tex, 20, 20, 20, 20, pad_x, pad_x, pad_y, pad_y)
	return PopuhovoTheme.make_birch_box(pad_x, pad_y)


func _make_inset_style(bg_col: Color, border_col: Color, pad_x: int = 9, pad_y: int = 6, radius: int = 6) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


func _style_button_gold(btn: Button, font_size: int = 13, min_sz: Vector2 = Vector2(96.0, 34.0)) -> void:
	btn.custom_minimum_size = min_sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", Color("#2D1404"))
	btn.add_theme_color_override("font_hover_color", Color("#1C0B02"))
	btn.add_theme_color_override("font_pressed_color", Color("#2D1404"))
	btn.add_theme_color_override("font_disabled_color", Color(0.28, 0.14, 0.04, 0.85))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.97, 0.78, 0.75))
	btn.add_theme_constant_override("outline_size", 1)
	var t_norm: Texture2D = _get_tex(PATH_BTN_GOLD_NORMAL)
	var t_hov: Texture2D = _get_tex(PATH_BTN_GOLD_HOVER)
	if t_norm != null:
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 10, 10, 8, 8, 8, 8, 4, 4))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_norm, 10, 10, 8, 8, 8, 8, 5, 3))
		btn.add_theme_stylebox_override("disabled", _make_9slice(t_norm, 10, 10, 8, 8, 8, 8, 4, 4))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 10, 10, 8, 8, 8, 8, 4, 4))


func _style_button_parchment(btn: Button, font_size: int = 12, min_sz: Vector2 = Vector2(80.0, 32.0)) -> void:
	btn.custom_minimum_size = min_sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color("#220D03"))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_disabled_color", Color(0.42, 0.30, 0.20, 0.70))
	btn.add_theme_constant_override("outline_size", 0)
	var t_norm: Texture2D = _get_tex(PATH_BTN_PARCH_NORMAL)
	var t_hov: Texture2D = _get_tex(PATH_BTN_PARCH_HOVER)
	if t_norm != null:
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 10, 10, 8, 8, 7, 7, 4, 4))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_norm, 10, 10, 8, 8, 7, 7, 5, 3))
		btn.add_theme_stylebox_override("disabled", _make_9slice(t_norm, 10, 10, 8, 8, 7, 7, 4, 4))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 10, 10, 8, 8, 7, 7, 4, 4))


func _make_color_swatch_icon(col: Color) -> ImageTexture:
	var img := Image.create(12, 12, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var rim := Color("#4e2a13")
	for y: int in range(12):
		for x: int in range(12):
			var dx: float = float(x) - 5.5
			var dy: float = float(y) - 5.5
			var d: float = sqrt(dx * dx + dy * dy)
			if d <= 4.3:
				img.set_pixel(x, y, col.lightened(0.18) if (x < 5 and y < 5) else col)
			elif d <= 5.5:
				img.set_pixel(x, y, rim)
	return ImageTexture.create_from_image(img)


func _make_small_texture_icon(path: String, px: int = 16) -> Texture2D:
	var base: Texture2D = _get_tex(path)
	if base == null:
		return null
	var src: Image = base.get_image()
	if src == null:
		return base
	var dup: Image = src.duplicate() as Image
	if dup == null:
		return base
	if dup.is_compressed():
		dup.decompress()
	dup.resize(px, px, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(dup)


# ==============================================================================
# UI CONSTRUCTION (STRICTLY FITS 930 x 456)
# ==============================================================================

func _build_ui() -> void:
	var root_hb := HBoxContainer.new()
	root_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_hb.add_theme_constant_override("separation", 10)
	add_child(root_hb)

	# --------------------------------------------------------------------------
	# LEFT SIDE (~514px): Live Interactive 16-bit Bakery Stage + Hearth Bar
	# --------------------------------------------------------------------------
	var left_frame := PanelContainer.new()
	left_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_frame.size_flags_stretch_ratio = 1.32
	left_frame.custom_minimum_size = Vector2(496.0, 438.0)
	left_frame.add_theme_stylebox_override("panel", _make_card_style("wood", 10, 10))
	root_hb.add_child(left_frame)

	var left_vb := VBoxContainer.new()
	left_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_vb.add_theme_constant_override("separation", 7)
	left_frame.add_child(left_vb)

	# Stage container (Backdrop LINEAR + StageCanvas NEAREST + Speech Bubble + Live Badge)
	var stage_holder := Control.new()
	stage_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage_holder.custom_minimum_size = Vector2(468.0, 294.0)
	stage_holder.clip_contents = true
	left_vb.add_child(stage_holder)

	_backdrop = _BakeryInteriorBackdrop.new()
	_backdrop.bg_tex = _get_tex(PATH_BG_BAKERY)
	_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	stage_holder.add_child(_backdrop)

	_stage = BakeryStageCanvas.new()
	_stage.oven_tex = _get_tex(PATH_PROP_OVEN)
	_stage.table_tex = _get_tex(PATH_PROP_TABLE)
	_stage.pirozhochek_tex = _get_tex(PATH_PIROZHOCHEK)
	_stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	_stage.stage_clicked.connect(_on_stage_clicked)
	stage_holder.add_child(_stage)

	# Top overlay bar inside stage (Pirozhochek speech tip + current dish tag)
	var overlay_margin := MarginContainer.new()
	overlay_margin.set_anchors_preset(Control.PRESET_TOP_WIDE)
	overlay_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay_margin.add_theme_constant_override("margin_left", 8)
	overlay_margin.add_theme_constant_override("margin_right", 8)
	overlay_margin.add_theme_constant_override("margin_top", 7)
	stage_holder.add_child(overlay_margin)

	var overlay_hb := HBoxContainer.new()
	overlay_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay_hb.add_theme_constant_override("separation", 6)
	overlay_margin.add_child(overlay_hb)

	var speech_pill := PanelContainer.new()
	speech_pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	speech_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	speech_pill.add_theme_stylebox_override(
		"panel",
		_make_inset_style(Color(0.99, 0.95, 0.85, 0.92), Color("#8c5625"), 9, 4, 8)
	)
	overlay_hb.add_child(speech_pill)

	_speech_lbl = PopuhovoTheme.make_label("", 12, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, false)
	_speech_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_speech_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	speech_pill.add_child(_speech_lbl)

	var tag_pill := PanelContainer.new()
	tag_pill.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	tag_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag_pill.add_theme_stylebox_override(
		"panel",
		_make_inset_style(Color(0.24, 0.13, 0.06, 0.90), Color("#d7a347"), 8, 4, 7)
	)
	overlay_hb.add_child(tag_pill)

	_stage_title_lbl = PopuhovoTheme.make_label("", 11, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_stage_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag_pill.add_child(_stage_title_lbl)

	# Bottom Hearth Strip inside Left Frame (fixed compact height ~106px)
	var hearth_panel := PanelContainer.new()
	hearth_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hearth_panel.custom_minimum_size = Vector2(0.0, 106.0)
	hearth_panel.add_theme_stylebox_override(
		"panel",
		_make_inset_style(Color(0.97, 0.92, 0.81, 0.96), Color("#a87033"), 10, 7, 8)
	)
	left_vb.add_child(hearth_panel)

	var hearth_stack := MarginContainer.new()
	hearth_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hearth_stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hearth_panel.add_child(hearth_stack)

	_build_hearth_idle_view(hearth_stack)
	_build_hearth_whisk_view(hearth_stack)
	_build_hearth_oven_view(hearth_stack)
	_build_hearth_result_view(hearth_stack)

	# --------------------------------------------------------------------------
	# RIGHT SIDE (~392px): Mode Tabs, Customizer / Classic Recipes, Big Bake CTA
	# --------------------------------------------------------------------------
	var right_frame := PanelContainer.new()
	right_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_frame.size_flags_stretch_ratio = 1.0
	right_frame.custom_minimum_size = Vector2(376.0, 438.0)
	right_frame.add_theme_stylebox_override("panel", _make_card_style("gold", 10, 10))
	root_hb.add_child(right_frame)

	var right_vb := VBoxContainer.new()
	right_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_vb.add_theme_constant_override("separation", 6)
	right_frame.add_child(right_vb)

	# Top toggle pills: «Собрать свой торт» | «Рецепты пекарни»
	var toggle_hb := HBoxContainer.new()
	toggle_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	toggle_hb.add_theme_constant_override("separation", 6)
	right_vb.add_child(toggle_hb)

	_mode_custom_btn = Button.new()
	_mode_custom_btn.text = "Собрать свой торт"
	_mode_custom_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mode_custom_btn.pressed.connect(func() -> void: _set_mode(MODE_CUSTOM))
	toggle_hb.add_child(_mode_custom_btn)

	_mode_classic_btn = Button.new()
	_mode_classic_btn.text = "Рецепты пекарни"
	_mode_classic_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mode_classic_btn.pressed.connect(func() -> void: _set_mode(MODE_CLASSIC))
	toggle_hb.add_child(_mode_classic_btn)

	# Center body stack (Custom Cake panel / Classic Recipes panel)
	var body_holder := MarginContainer.new()
	body_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_vb.add_child(body_holder)

	_build_custom_cake_panel(body_holder)
	_build_classic_recipes_panel(body_holder)

	# Big gilded primary action button at bottom
	_primary_btn = Button.new()
	_primary_btn.text = "Начать замес! [Пробел]"
	_primary_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_button_gold(_primary_btn, 15, Vector2(200.0, 44.0))
	_primary_btn.pressed.connect(_on_primary_action_pressed)
	right_vb.add_child(_primary_btn)


func _build_hearth_idle_view(parent: Control) -> void:
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 5)
	parent.add_child(vb)
	_hearth_idle_box = vb

	var steps_hb := HBoxContainer.new()
	steps_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	steps_hb.add_theme_constant_override("separation", 8)
	vb.add_child(steps_hb)

	for step_text: String in [
		"① Замес теста · 3 весёлых взмаха венчиком",
		"② Печка · поймай золотую корочку ★★★",
	]:
		var pill := PanelContainer.new()
		pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pill.add_theme_stylebox_override(
			"panel",
			_make_inset_style(Color(1.0, 0.97, 0.90, 0.95), Color("#c28a46"), 8, 5, 6)
		)
		steps_hb.add_child(pill)
		var lbl := PopuhovoTheme.make_label(step_text, 11, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		pill.add_child(lbl)

	_hearth_idle_bonus_lbl = PopuhovoTheme.make_label("", 12, Color("#6b3c14"), HORIZONTAL_ALIGNMENT_CENTER, false, false)
	_hearth_idle_bonus_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(_hearth_idle_bonus_lbl)


func _build_hearth_whisk_view(parent: Control) -> void:
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 6)
	vb.visible = false
	parent.add_child(vb)
	_hearth_whisk_box = vb

	var title_lbl := PopuhovoTheme.make_label(
		"Шаг 1 из 2 · Замес теста — жми Пробел или кликай по миске!",
		12, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false, true
	)
	vb.add_child(title_lbl)

	var pips_hb := HBoxContainer.new()
	pips_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pips_hb.add_theme_constant_override("separation", 8)
	vb.add_child(pips_hb)

	_whisk_pip_panels.clear()
	_whisk_pip_lbls.clear()
	for i: int in range(WHISK_GOAL):
		var p := PanelContainer.new()
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.custom_minimum_size = Vector2(0.0, 28.0)
		pips_hb.add_child(p)
		var l := PopuhovoTheme.make_label("Взмах %d" % (i + 1), 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		p.add_child(l)
		_whisk_pip_panels.append(p)
		_whisk_pip_lbls.append(l)

	_whisk_bonus_lbl = PopuhovoTheme.make_label("", 11, Color("#734112"), HORIZONTAL_ALIGNMENT_CENTER, false, false)
	vb.add_child(_whisk_bonus_lbl)


func _build_hearth_oven_view(parent: Control) -> void:
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 3)
	vb.visible = false
	parent.add_child(vb)
	_hearth_oven_box = vb

	var top_lbl := PopuhovoTheme.make_label(
		"Шаг 2 из 2 · Золотая корочка в печке! Поймай сияющую середину:",
		12, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false, true
	)
	vb.add_child(top_lbl)

	_oven_bar = OvenTimingBar.new()
	_oven_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_oven_bar.bar_clicked.connect(_pull_from_oven)
	vb.add_child(_oven_bar)

	_oven_hint_lbl = PopuhovoTheme.make_label(
		"★ Тёплый   ·   ★★ Румяный   ·   ★★★ Королевский сорт!",
		11, Color("#7a4612"), HORIZONTAL_ALIGNMENT_CENTER, false, true
	)
	vb.add_child(_oven_hint_lbl)


func _build_hearth_result_view(parent: Control) -> void:
	var hb := HBoxContainer.new()
	hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 10)
	hb.visible = false
	parent.add_child(hb)
	_hearth_result_box = hb

	var info_vb := VBoxContainer.new()
	info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info_vb.add_theme_constant_override("separation", 2)
	hb.add_child(info_vb)

	_res_stars_lbl = PopuhovoTheme.make_label("★★★ Королевский сорт!", 14, Color("#9a5804"), HORIZONTAL_ALIGNMENT_LEFT, true, true)
	info_vb.add_child(_res_stars_lbl)

	_res_dish_lbl = PopuhovoTheme.make_label("", 12, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_res_dish_lbl.clip_text = true
	info_vb.add_child(_res_dish_lbl)

	_res_rewards_lbl = PopuhovoTheme.make_label("", 11, Color("#5f3715"), HORIZONTAL_ALIGNMENT_LEFT, false, false)
	info_vb.add_child(_res_rewards_lbl)

	_nest_table_btn = Button.new()
	_nest_table_btn.text = "На стол в гнезде!"
	_nest_table_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_style_button_gold(_nest_table_btn, 12, Vector2(146.0, 38.0))
	_nest_table_btn.pressed.connect(_on_place_on_nest_table_pressed)
	hb.add_child(_nest_table_btn)


func _build_custom_cake_panel(parent: Control) -> void:
	_custom_panel = VBoxContainer.new()
	_custom_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_custom_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_custom_panel.add_theme_constant_override("separation", 5)
	parent.add_child(_custom_panel)

	# Row 1: Корж (Sponge)
	_sponge_btns = _build_option_row(_custom_panel, "Корж:", SPONGE_DEFS, true, func(idx: int) -> void:
		_select_sponge(idx)
	)
	# Row 2: Крем (Cream)
	_cream_btns = _build_option_row(_custom_panel, "Крем:", CREAM_DEFS, true, func(idx: int) -> void:
		_select_cream(idx)
	)
	# Row 3: Украшение (Topping)
	_topping_btns = _build_option_row(_custom_panel, "Украшение:", TOPPING_DEFS, false, func(idx: int) -> void:
		_select_topping(idx)
	)

	# Flour & Fresh Berry Boost Card (never soft-locks!)
	var flour_card := PanelContainer.new()
	flour_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	flour_card.add_theme_stylebox_override(
		"panel",
		_make_inset_style(Color(0.98, 0.94, 0.84, 0.95), Color("#b98443"), 9, 5, 7)
	)
	_custom_panel.add_child(flour_card)

	var flour_vb := VBoxContainer.new()
	flour_vb.add_theme_constant_override("separation", 3)
	flour_card.add_child(flour_vb)

	var flour_title := PopuhovoTheme.make_label(
		"Мука с мельницы Дона · всегда под рукой",
		12, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true
	)
	flour_vb.add_child(flour_title)

	var boost_hb := HBoxContainer.new()
	boost_hb.add_theme_constant_override("separation", 6)
	flour_vb.add_child(boost_hb)

	_berry_boost_btn = Button.new()
	_berry_boost_btn.text = "Ягодка к тесту: ВКЛ"
	_berry_boost_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_berry_boost_btn.pressed.connect(_on_toggle_berry_boost)
	boost_hb.add_child(_berry_boost_btn)

	_berry_stock_lbl = PopuhovoTheme.make_label("", 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, false)
	_berry_stock_lbl.clip_text = true
	flour_vb.add_child(_berry_stock_lbl)

	# Royal Cake Summary Card (rich storybook recipe preview — fits strictly within 456px!)
	var preview_card := PanelContainer.new()
	preview_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	preview_card.add_theme_stylebox_override("panel", _make_card_style("royal", 10, 6))
	_custom_panel.add_child(preview_card)

	var pv_vb := VBoxContainer.new()
	pv_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	pv_vb.add_theme_constant_override("separation", 3)
	preview_card.add_child(pv_vb)

	_custom_name_lbl = PopuhovoTheme.make_label("", 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, true, true)
	_custom_name_lbl.clip_text = true
	pv_vb.add_child(_custom_name_lbl)

	var layers_pill := PanelContainer.new()
	layers_pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layers_pill.add_theme_stylebox_override(
		"panel",
		_make_inset_style(Color(0.99, 0.96, 0.88, 0.94), Color("#cfa059"), 7, 3, 6)
	)
	pv_vb.add_child(layers_pill)

	_custom_layers_lbl = PopuhovoTheme.make_label("", 11, Color("#563012"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	layers_pill.add_child(_custom_layers_lbl)

	var reward_note := PopuhovoTheme.make_label(
		"★ +2 пуг.  ·  ★★ +4 пуг.  ·  ★★★ +7 пуг. и +3 короны",
		11, Color("#7d4812"), HORIZONTAL_ALIGNMENT_CENTER, false, false
	)
	pv_vb.add_child(reward_note)

	_custom_record_lbl = PopuhovoTheme.make_label("", 11, Color("#6e4318"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	pv_vb.add_child(_custom_record_lbl)


func _build_option_row(parent: Control, heading: String, defs: Array[Dictionary], use_swatch: bool, on_pick: Callable) -> Array[Button]:
	var out: Array[Button] = []
	var sec_vb := VBoxContainer.new()
	sec_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sec_vb.add_theme_constant_override("separation", 2)
	parent.add_child(sec_vb)

	var lbl := PopuhovoTheme.make_label(heading, 12, Color("#4a260a"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	sec_vb.add_child(lbl)

	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 5)
	sec_vb.add_child(row)

	for i: int in range(defs.size()):
		var d: Dictionary = defs[i]
		var btn := Button.new()
		btn.text = str(d["label"])
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_constant_override("h_separation", 4)
		if use_swatch and d.has("color"):
			btn.icon = _make_color_swatch_icon(d["color"])
			btn.expand_icon = false
		elif d.has("icon"):
			btn.icon = _make_small_texture_icon(str(d["icon"]), 16)
			btn.expand_icon = false
		var pick_idx: int = i
		btn.pressed.connect(func() -> void: on_pick.call(pick_idx))
		row.add_child(btn)
		out.append(btn)
	return out


func _build_classic_recipes_panel(parent: Control) -> void:
	_classic_panel = VBoxContainer.new()
	_classic_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_classic_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_classic_panel.add_theme_constant_override("separation", 5)
	_classic_panel.visible = false
	parent.add_child(_classic_panel)

	_classic_scroll = ScrollContainer.new()
	_classic_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_classic_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_classic_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	PopuhovoTheme.style_scroll_container(_classic_scroll, 6)
	_classic_panel.add_child(_classic_scroll)

	var grid_pad := MarginContainer.new()
	grid_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid_pad.add_theme_constant_override("margin_right", 6)
	grid_pad.add_theme_constant_override("margin_top", 2)
	grid_pad.add_theme_constant_override("margin_bottom", 2)
	_classic_scroll.add_child(grid_pad)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	grid_pad.add_child(grid)

	_classic_cards.clear()
	for i: int in range(CLASSIC_RECIPES.size()):
		var rdef: Dictionary = CLASSIC_RECIPES[i]
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(0.0, 90.0)
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var r_idx: int = i
		card.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton:
				var mb := ev as InputEventMouseButton
				if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
					_select_classic_recipe(r_idx)
		)
		grid.add_child(card)

		var chb := HBoxContainer.new()
		chb.add_theme_constant_override("separation", 8)
		chb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(chb)

		var ico := TextureRect.new()
		ico.texture = _get_tex(str(rdef["icon"]))
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.custom_minimum_size = Vector2(42.0, 42.0)
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chb.add_child(ico)

		var cvb := VBoxContainer.new()
		cvb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cvb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		cvb.add_theme_constant_override("separation", 2)
		cvb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chb.add_child(cvb)

		var name_lbl := PopuhovoTheme.make_label(str(rdef["short"]), 12, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cvb.add_child(name_lbl)

		var meta_hb := HBoxContainer.new()
		meta_hb.add_theme_constant_override("separation", 4)
		meta_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cvb.add_child(meta_hb)

		var stars_lbl := PopuhovoTheme.make_label("☆☆☆", 12, Color("#b87c14"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
		stars_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		meta_hb.add_child(stars_lbl)

		var count_lbl := PopuhovoTheme.make_label("×0", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
		count_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		count_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		meta_hb.add_child(count_lbl)

		_classic_cards.append({
			"panel": card,
			"name_lbl": name_lbl,
			"stars_lbl": stars_lbl,
			"count_lbl": count_lbl,
		})

	PopuhovoTheme.set_scroll_children_pass(grid_pad)

	# Selected classic recipe detail strip (royal storybook card)
	var info_card := PanelContainer.new()
	info_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_card.add_theme_stylebox_override("panel", _make_card_style("royal", 12, 9))
	_classic_panel.add_child(info_card)

	var ivb := VBoxContainer.new()
	ivb.add_theme_constant_override("separation", 3)
	info_card.add_child(ivb)

	_classic_title_lbl = PopuhovoTheme.make_label("", 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true, true)
	ivb.add_child(_classic_title_lbl)

	_classic_desc_lbl = PopuhovoTheme.make_label("", 11, Color("#492910"), HORIZONTAL_ALIGNMENT_LEFT, false, false)
	_classic_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ivb.add_child(_classic_desc_lbl)

	_classic_pantry_lbl = PopuhovoTheme.make_label("", 11, Color("#7c460e"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_classic_pantry_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ivb.add_child(_classic_pantry_lbl)


# ==============================================================================
# SELECTION & MODE ACTIONS
# ==============================================================================

func _set_mode(new_mode: int) -> void:
	if _mode == new_mode and _phase == PHASE_IDLE:
		return
	AudioSystem.play_ui_click()
	_mode = new_mode
	_reset_to_idle(false)


func _select_sponge(idx: int) -> void:
	if _phase == PHASE_WHISK or _phase == PHASE_OVEN:
		return
	_sel_sponge = clampi(idx, 0, SPONGE_DEFS.size() - 1)
	if _phase == PHASE_RESULT:
		_phase = PHASE_IDLE
	AudioSystem.play_berry_pick()
	_sync_stage_preview()
	_stage.trigger_preview_pop()
	refresh_tab()


func _select_cream(idx: int) -> void:
	if _phase == PHASE_WHISK or _phase == PHASE_OVEN:
		return
	_sel_cream = clampi(idx, 0, CREAM_DEFS.size() - 1)
	if _phase == PHASE_RESULT:
		_phase = PHASE_IDLE
	AudioSystem.play_berry_pick()
	_sync_stage_preview()
	_stage.trigger_preview_pop()
	refresh_tab()


func _select_topping(idx: int) -> void:
	if _phase == PHASE_WHISK or _phase == PHASE_OVEN:
		return
	_sel_topping = clampi(idx, 0, TOPPING_DEFS.size() - 1)
	if _phase == PHASE_RESULT:
		_phase = PHASE_IDLE
	AudioSystem.play_berry_pick()
	_sync_stage_preview()
	_stage.trigger_preview_pop()
	refresh_tab()


func _on_toggle_berry_boost() -> void:
	if _phase == PHASE_WHISK or _phase == PHASE_OVEN:
		return
	AudioSystem.play_ui_click()
	_use_berry_boost = not _use_berry_boost
	refresh_tab()


func _select_classic_recipe(idx: int) -> void:
	if _phase == PHASE_WHISK or _phase == PHASE_OVEN:
		return
	_sel_classic_idx = clampi(idx, 0, CLASSIC_RECIPES.size() - 1)
	if _phase == PHASE_RESULT:
		_phase = PHASE_IDLE
	AudioSystem.play_berry_pick()
	_sync_stage_preview()
	_stage.trigger_preview_pop()
	refresh_tab()


# ==============================================================================
# INTERACTIVE 2-STEP BAKING MINI-GAME FLOW
# ==============================================================================

func _on_stage_clicked() -> void:
	if _phase == PHASE_WHISK:
		_do_whisk_tap()
	elif _phase == PHASE_OVEN:
		_pull_from_oven()


func _on_primary_action_pressed() -> void:
	match _phase:
		PHASE_IDLE:
			_start_baking()
		PHASE_WHISK:
			_do_whisk_tap()
		PHASE_OVEN:
			_pull_from_oven()
		PHASE_RESULT:
			_reset_to_idle(true)


func _reset_to_idle(play_sfx: bool = true) -> void:
	if play_sfx:
		AudioSystem.play_ui_click()
	_phase = PHASE_IDLE
	_whisk_taps = 0
	_active_boost_berry = ""
	_placed_on_table = false
	_sync_stage_preview()
	refresh_tab()


func _find_available_boost_berry() -> String:
	if _mode == MODE_CUSTOM:
		if not _use_berry_boost:
			return ""
		var top_id: String = str(TOPPING_DEFS[_sel_topping]["id"])
		if top_id == "cloudberry" and FluffSystem.get_item_count("cloudberry") > 0:
			return "cloudberry"
		if FluffSystem.get_item_count("strawberry") > 0:
			return "strawberry"
		if FluffSystem.get_item_count("cloudberry") > 0:
			return "cloudberry"
		return ""
	else:
		var rdef: Dictionary = CLASSIC_RECIPES[_sel_classic_idx]
		var candidates: Array = rdef.get("boost_berries", [])
		for c_v: Variant in candidates:
			var cid: String = str(c_v)
			if FluffSystem.get_item_count(cid) > 0:
				return cid
		return ""


func _start_baking() -> void:
	_phase = PHASE_WHISK
	_whisk_taps = 0
	_placed_on_table = false
	_active_boost_berry = _find_available_boost_berry()
	AudioSystem.play_ui_click()
	_sync_stage_preview()
	_stage.whisk_count = 0
	_stage.pirozh_hop = 0.6
	refresh_tab()


func _do_whisk_tap() -> void:
	if _phase != PHASE_WHISK:
		return
	_whisk_taps = mini(WHISK_GOAL, _whisk_taps + 1)
	_stage.trigger_whisk_burst(_whisk_taps)
	if _whisk_taps < WHISK_GOAL:
		AudioSystem.play_bubble_pop()
		refresh_tab()
	else:
		AudioSystem.play_pickup()
		_begin_oven_step()


func _begin_oven_step() -> void:
	_phase = PHASE_OVEN
	_oven_t = 0.08
	_oven_dir = 1.0
	_oven_speed = 1.52 if _mode == MODE_CUSTOM else 1.62
	if _oven_bar != null:
		_oven_bar.sweet_center = randf_range(0.45, 0.55)
		var base_gold: float = 0.068
		var whisk_bonus: float = float(_whisk_taps) * 0.017
		var berry_bonus: float = 0.025 if not _active_boost_berry.is_empty() else 0.0
		_oven_bar.gold_half = clampf(base_gold + whisk_bonus + berry_bonus, 0.08, 0.165)
		_oven_bar.amber_half = clampf(_oven_bar.gold_half + 0.155, 0.24, 0.34)
		_oven_bar.pointer_pos = 0.08
		_oven_bar.clock = 0.0
		_oven_bar.queue_redraw()
	AudioSystem.play_cauldron_bubble()
	_sync_stage_preview()
	refresh_tab()


func _pull_from_oven() -> void:
	if _phase != PHASE_OVEN:
		return
	var stars: int = _oven_bar.evaluate_stars() if _oven_bar != null else 2
	var used_berry: String = ""
	if not _active_boost_berry.is_empty() and FluffSystem.get_item_count(_active_boost_berry) > 0:
		if FluffSystem.remove_item(_active_boost_berry, 1):
			used_berry = _active_boost_berry

	var item_id: String = _get_current_item_id()
	var recipe_id: String = ""
	var dish_title: String = _get_current_dish_title()
	var custom_spec: Dictionary = {}

	if _mode == MODE_CUSTOM:
		_session_custom_bakes += 1
		var sp: Dictionary = SPONGE_DEFS[_sel_sponge]
		var cr: Dictionary = CREAM_DEFS[_sel_cream]
		var tp: Dictionary = TOPPING_DEFS[_sel_topping]
		custom_spec = {
			"sponge": str(sp["id"]),
			"cream": str(cr["id"]),
			"topping": str(tp["id"]),
			"title": dish_title,
			"sponge_label": str(sp["label"]),
			"sponge_color": (sp["color"] as Color).to_html(false),
			"cream_label": str(cr["label"]),
			"cream_color": (cr["color"] as Color).to_html(false),
			"topping_label": str(tp["full_label"]),
			"berry_boost": used_berry,
		}
	else:
		recipe_id = str(CLASSIC_RECIPES[_sel_classic_idx]["recipe_id"])

	# Default generous cozy rewards (adjusted if FluffSystem.record_culinary_dish returns exact values)
	var reward_buttons: int = (2 + stars * 2) + (2 if not used_berry.is_empty() else 0)
	var reward_fluff: int = 8 + stars * 6
	var reward_crown: int = stars + (1 if stars >= 3 else 0)

	if FluffSystem.has_method("record_culinary_dish"):
		var rec_res: Variant = FluffSystem.call("record_culinary_dish", item_id, stars, "bakery", custom_spec, false)
		if typeof(rec_res) == TYPE_DICTIONARY:
			var rd: Dictionary = rec_res as Dictionary
			if rd.has("buttons"):
				reward_buttons = int(rd["buttons"])
			elif rd.has("rainbow_buttons"):
				reward_buttons = int(rd["rainbow_buttons"])
			elif rd.has("buttons_reward"):
				reward_buttons = int(rd["buttons_reward"])
			if rd.has("fluff"):
				reward_fluff = int(rd["fluff"])
			elif rd.has("fluffiness"):
				reward_fluff = int(rd["fluffiness"])
			elif rd.has("fluff_delta"):
				reward_fluff = int(rd["fluff_delta"])
			if rd.has("crown"):
				reward_crown = int(rd["crown"])
			elif rd.has("crown_progress"):
				reward_crown = int(rd["crown_progress"])
			elif rd.has("crown_delta"):
				reward_crown = int(rd["crown_delta"])
		# Extra berry-boost button bonus if a fresh berry from inventory was added
		if not used_berry.is_empty():
			FluffSystem.add_rainbow_buttons(2)
			reward_buttons += 2
	else:
		# Safe fallback using existing FluffSystem APIs so the tab works standalone right away
		FluffSystem.add_item(item_id, 1, true)
		var prev_st: int = FluffSystem.get_item_best_stars(item_id)
		FluffSystem.item_best_stars[item_id] = maxi(prev_st, stars)
		FluffSystem.add_rainbow_buttons(reward_buttons)
		FluffSystem.change_fluffiness(reward_fluff)
		FluffSystem.add_crown_progress(reward_crown)

	_phase = PHASE_RESULT
	_placed_on_table = false
	_last_result = {
		"station": "bakery",
		"item_id": item_id,
		"recipe_id": recipe_id,
		"title": dish_title,
		"stars": stars,
		"is_custom": _mode == MODE_CUSTOM,
		"custom_spec": custom_spec,
		"buttons": reward_buttons,
		"fluff": reward_fluff,
		"crown": reward_crown,
		"used_berry": used_berry,
		"placed_on_table": false,
	}

	if stars >= 3:
		AudioSystem.play_story_chime()
	elif stars == 2:
		AudioSystem.play_celebrate_chord()
	else:
		AudioSystem.play_pickup()

	_sync_stage_preview()
	_stage.trigger_result_celebration(stars)
	refresh_tab()
	dish_baked.emit(_last_result.duplicate(true))


func _on_place_on_nest_table_pressed() -> void:
	if _placed_on_table or _last_result.is_empty():
		return
	var item_id: String = str(_last_result.get("item_id", "berry_pie"))
	var custom_spec: Dictionary = _last_result.get("custom_spec", {})
	var dish_title: String = str(_last_result.get("title", "Выпечка"))

	var ok: bool = _call_place_treat_on_nest_table(item_id, dish_title, custom_spec)
	if ok:
		_placed_on_table = true
		_last_result["placed_on_table"] = true
		AudioSystem.play_nest_guest_bell()
		if _stage != null:
			_stage.pirozh_hop = 0.8
			_stage.spawn_sparkles(Vector2(_stage.size.x * 0.44, _stage.size.y * 0.56), 10, true)
		refresh_tab()


func _call_place_treat_on_nest_table(item_id: String, dish_title: String, custom_spec: Dictionary) -> bool:
	if FluffSystem.has_method("place_treat_on_nest_table"):
		var res: Variant = FluffSystem.call("place_treat_on_nest_table", item_id, dish_title, custom_spec)
		return bool(res) if typeof(res) == TYPE_BOOL else true
	EventBus.toast_message.emit("Угощение «%s» ждёт на столе в гнезде!" % dish_title)
	return true


# ==============================================================================
# DISPLAY & STATE SYNC HELPERS
# ==============================================================================

func _get_custom_cake_item_id() -> String:
	return "custom_royal_cake"


func _get_best_stars(item_id: String) -> int:
	var best: int = FluffSystem.get_item_best_stars(item_id)
	if FluffSystem.has_method("get_dish_best_stars"):
		best = maxi(best, int(FluffSystem.call("get_dish_best_stars", item_id)))
	return clampi(best, 0, 3)


func _get_current_item_id() -> String:
	if _mode == MODE_CUSTOM:
		return _get_custom_cake_item_id()
	return str(CLASSIC_RECIPES[_sel_classic_idx]["item_id"])


func _get_current_dish_title() -> String:
	if _mode == MODE_CUSTOM:
		var sp: Dictionary = SPONGE_DEFS[_sel_sponge]
		var cr: Dictionary = CREAM_DEFS[_sel_cream]
		var tp: Dictionary = TOPPING_DEFS[_sel_topping]
		return "%s %s %s" % [str(sp["cake_adj"]), str(cr["with_phrase"]), str(tp["with_phrase"])]
	var rdef: Dictionary = CLASSIC_RECIPES[_sel_classic_idx]
	var item_id: String = str(rdef["item_id"])
	var idef: Dictionary = DataRegistry.get_item(item_id)
	if not idef.is_empty():
		return DataRegistry.loc(str(idef.get("name_key", item_id)))
	return str(rdef["short"])


func _get_short_stage_badge() -> String:
	if _mode == MODE_CUSTOM:
		var sp: Dictionary = SPONGE_DEFS[_sel_sponge]
		var tp: Dictionary = TOPPING_DEFS[_sel_topping]
		return "%s · %s" % [str(sp["cake_adj"]), str(tp["full_label"])]
	return str(CLASSIC_RECIPES[_sel_classic_idx]["short"])


func _format_stars(count: int) -> String:
	var c: int = clampi(count, 0, 3)
	return "★".repeat(c) + "☆".repeat(3 - c)


func _get_item_display_name(item_id: String) -> String:
	var idef: Dictionary = DataRegistry.get_item(item_id)
	if not idef.is_empty():
		return DataRegistry.loc(str(idef.get("name_key", item_id)))
	return item_id


func _sync_stage_preview() -> void:
	if _stage == null:
		return
	_stage.mode = _mode
	_stage.phase = _phase
	_stage.sponge_idx = _sel_sponge
	_stage.cream_idx = _sel_cream
	_stage.topping_idx = _sel_topping
	var rdef: Dictionary = CLASSIC_RECIPES[_sel_classic_idx]
	_stage.classic_dish_tex = _get_tex(str(rdef["icon"]))
	_stage.classic_dough_color = rdef["dough_color"] as Color
	_stage.queue_redraw()


func _refresh_mode_tabs() -> void:
	var is_custom: bool = _mode == MODE_CUSTOM
	if is_custom:
		_style_button_gold(_mode_custom_btn, 12, Vector2(0.0, 34.0))
		_style_button_parchment(_mode_classic_btn, 12, Vector2(0.0, 34.0))
	else:
		_style_button_parchment(_mode_custom_btn, 12, Vector2(0.0, 34.0))
		_style_button_gold(_mode_classic_btn, 12, Vector2(0.0, 34.0))
	_custom_panel.visible = is_custom
	_classic_panel.visible = not is_custom


func _refresh_custom_controls() -> void:
	var busy: bool = _phase == PHASE_WHISK or _phase == PHASE_OVEN
	for i: int in range(_sponge_btns.size()):
		var btn: Button = _sponge_btns[i]
		btn.disabled = busy
		if i == _sel_sponge:
			_style_button_gold(btn, 12, Vector2(0.0, 31.0))
		else:
			_style_button_parchment(btn, 12, Vector2(0.0, 31.0))

	for i: int in range(_cream_btns.size()):
		var btn: Button = _cream_btns[i]
		btn.disabled = busy
		if i == _sel_cream:
			_style_button_gold(btn, 12, Vector2(0.0, 31.0))
		else:
			_style_button_parchment(btn, 12, Vector2(0.0, 31.0))

	for i: int in range(_topping_btns.size()):
		var btn: Button = _topping_btns[i]
		btn.disabled = busy
		if i == _sel_topping:
			_style_button_gold(btn, 12, Vector2(0.0, 31.0))
		else:
			_style_button_parchment(btn, 12, Vector2(0.0, 31.0))

	var straw_cnt: int = FluffSystem.get_item_count("strawberry")
	var cloud_cnt: int = FluffSystem.get_item_count("cloudberry")
	var has_berry: bool = (straw_cnt > 0) or (cloud_cnt > 0)

	_berry_boost_btn.disabled = busy or not has_berry
	if not has_berry:
		_berry_boost_btn.text = "Печём на муке Дона (бесплатно)"
		_style_button_parchment(_berry_boost_btn, 11, Vector2(0.0, 29.0))
		_berry_stock_lbl.text = "В корзинке пока нет ягод — пекарня всегда открыта с мукой Дона!"
	elif _use_berry_boost:
		_berry_boost_btn.text = "★ Свежая ягода: ВКЛ (+зона и +2 пуговки)"
		_style_button_gold(_berry_boost_btn, 11, Vector2(0.0, 29.0))
		_berry_stock_lbl.text = "Клубника: %d  ·  Морошка: %d  (возьмём 1 ягодку при выпечке)" % [straw_cnt, cloud_cnt]
	else:
		_berry_boost_btn.text = "Добавить свежую ягодку (+бонус)"
		_style_button_parchment(_berry_boost_btn, 11, Vector2(0.0, 29.0))
		_berry_stock_lbl.text = "Клубника: %d  ·  Морошка: %d  ·  Сейчас без траты ягод" % [straw_cnt, cloud_cnt]

	_custom_name_lbl.text = _get_current_dish_title()
	if _custom_layers_lbl != null:
		var sp_l: String = str(SPONGE_DEFS[_sel_sponge]["label"])
		var cr_l: String = str(CREAM_DEFS[_sel_cream]["label"])
		var tp_l: String = str(TOPPING_DEFS[_sel_topping]["full_label"])
		_custom_layers_lbl.text = "Корж: %s  ·  Крем: %s  ·  Верх: %s" % [sp_l, cr_l, tp_l]
	var cake_id: String = _get_custom_cake_item_id()
	var best_st: int = _get_best_stars(cake_id)
	var owned_cnt: int = FluffSystem.get_item_count(cake_id)
	var star_str: String = _format_stars(best_st)
	if _session_custom_bakes > 0:
		_custom_record_lbl.text = "Лучший сорт: %s  ·  В сумке: %d  ·  Испечено: %d" % [star_str, owned_cnt, _session_custom_bakes]
	else:
		_custom_record_lbl.text = "Лучший сорт: %s  ·  Тортов в сумке: %d" % [star_str, owned_cnt]


func _refresh_classic_cards() -> void:
	for i: int in range(CLASSIC_RECIPES.size()):
		if i >= _classic_cards.size():
			break
		var rdef: Dictionary = CLASSIC_RECIPES[i]
		var entry: Dictionary = _classic_cards[i]
		var item_id: String = str(rdef["item_id"])
		var is_sel: bool = (i == _sel_classic_idx)
		var best_st: int = _get_best_stars(item_id)
		var cnt: int = FluffSystem.get_item_count(item_id)

		var panel: PanelContainer = entry["panel"] as PanelContainer
		panel.add_theme_stylebox_override("panel", _make_card_style("gold" if is_sel else "wood", 8, 6))

		var stars_lbl: Label = entry["stars_lbl"] as Label
		stars_lbl.text = _format_stars(best_st)
		stars_lbl.add_theme_color_override("font_color", Color("#b87206") if best_st > 0 else Color("#8a7459"))

		var count_lbl: Label = entry["count_lbl"] as Label
		count_lbl.text = "×%d" % cnt

	var sel_def: Dictionary = CLASSIC_RECIPES[_sel_classic_idx]
	if _classic_title_lbl != null:
		_classic_title_lbl.text = _get_current_dish_title()
	_classic_desc_lbl.text = str(sel_def["note"])
	var boost_id: String = _find_available_boost_berry()
	if not boost_id.is_empty():
		var bname: String = _get_item_display_name(boost_id)
		_classic_pantry_lbl.text = "★ Свежий припас (%s): шире золотая зона и +2 пуговки!" % bname
	else:
		_classic_pantry_lbl.text = "Мука с мельницы Дона · рецепт всегда доступен без траты припасов!"


func _refresh_hearth_strip() -> void:
	_hearth_idle_box.visible = (_phase == PHASE_IDLE)
	_hearth_whisk_box.visible = (_phase == PHASE_WHISK)
	_hearth_oven_box.visible = (_phase == PHASE_OVEN)
	_hearth_result_box.visible = (_phase == PHASE_RESULT)

	if _phase == PHASE_IDLE:
		var preview_boost: String = _find_available_boost_berry()
		if not preview_boost.is_empty():
			var bname: String = _get_item_display_name(preview_boost)
			_hearth_idle_bonus_lbl.text = "★ Свежий аромат (%s) расширит золотую корочку и принесёт +2 пуговки!" % bname
		else:
			_hearth_idle_bonus_lbl.text = "Печём на душистой муке с мельницы Дона — нажми Пробел, чтобы начать!"
	elif _phase == PHASE_WHISK:
		for i: int in range(_whisk_pip_panels.size()):
			var done: bool = i < _whisk_taps
			var p: PanelContainer = _whisk_pip_panels[i]
			var l: Label = _whisk_pip_lbls[i]
			if done:
				p.add_theme_stylebox_override("panel", _make_inset_style(Color("#ffe17d"), Color("#a66712"), 6, 3, 6))
				l.text = "★ Взмах %d!" % (i + 1)
				l.add_theme_color_override("font_color", Color("#3b1c04"))
			else:
				p.add_theme_stylebox_override("panel", _make_inset_style(Color(0.95, 0.89, 0.78, 0.90), Color("#b48956"), 6, 3, 6))
				l.text = "Взмах %d" % (i + 1)
				l.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)
		var pct: int = _whisk_taps * 12
		_whisk_bonus_lbl.text = "Пышность теста: +%d%% к золотой зоне печки!" % pct
	elif _phase == PHASE_OVEN:
		var bonus_note: String = "  ·  ★ Ягодный жар!" if not _active_boost_berry.is_empty() else ""
		_oven_hint_lbl.text = "★ Тёплый  ·  ★★ Румяный  ·  ★★★ Королевский сорт!%s" % bonus_note
	elif _phase == PHASE_RESULT:
		var stars: int = int(_last_result.get("stars", 2))
		var grade_txt: String = "★★★ Королевский сорт!" if stars >= 3 else ("★★ Румяная выпечка!" if stars == 2 else "★ Домашняя выпечка!")
		_res_stars_lbl.text = grade_txt
		_res_stars_lbl.add_theme_color_override("font_color", Color("#a65e04") if stars >= 3 else Color("#7d4612"))
		_res_dish_lbl.text = str(_last_result.get("title", "Свежая выпечка"))
		var r_btn: int = int(_last_result.get("buttons", 4))
		var r_fluff: int = int(_last_result.get("fluff", 14))
		var r_crown: int = int(_last_result.get("crown", 2))
		_res_rewards_lbl.text = "+%d пуговки   ·   +%d пушёность   ·   +%d корона" % [r_btn, r_fluff, r_crown]
		if _placed_on_table:
			_nest_table_btn.text = "На столе в гнезде! ✓"
			_nest_table_btn.disabled = true
			_style_button_parchment(_nest_table_btn, 12, Vector2(150.0, 38.0))
		else:
			_nest_table_btn.text = "На стол в гнезде!"
			_nest_table_btn.disabled = false
			_style_button_gold(_nest_table_btn, 12, Vector2(150.0, 38.0))


func _refresh_primary_button() -> void:
	match _phase:
		PHASE_IDLE:
			_primary_btn.text = "Начать замес! [Пробел]"
		PHASE_WHISK:
			_primary_btn.text = "Взбить тесто! (%d/%d) [Пробел]" % [_whisk_taps + 1, WHISK_GOAL]
		PHASE_OVEN:
			_primary_btn.text = "Вынуть из печки! [Пробел]"
		PHASE_RESULT:
			_primary_btn.text = "Испечь ещё! [Пробел]"


func _refresh_speech_and_badge() -> void:
	_stage_title_lbl.text = _get_short_stage_badge()
	match _phase:
		PHASE_IDLE:
			if _mode == MODE_CUSTOM:
				_speech_lbl.text = "Пирожочек: «Собери свой тортик — корж, крем и украшение — и за дело!»"
			else:
				_speech_lbl.text = "Пирожочек: «Классика пекарни в дупле! Выбирай угощение и жми Пробел!»"
		PHASE_WHISK:
			if _whisk_taps == 0:
				_speech_lbl.text = "Пирожочек: «Три весёлых взмаха венчиком сделают тесто воздушным!»"
			elif _whisk_taps == 1:
				_speech_lbl.text = "Пирожочек: «Ого, какие облачка муки! Ещё два взмаха!»"
			else:
				_speech_lbl.text = "Пирожочек: «Почти пышное облако! Последний взмах — и в печку!»"
		PHASE_OVEN:
			_speech_lbl.text = "Пирожочек: «Лови золотую середину жара — тогда выйдет Королевский сорт!»"
		PHASE_RESULT:
			var stars: int = int(_last_result.get("stars", 2))
			if _placed_on_table:
				_speech_lbl.text = "Пирожочек: «Красота! Угощение уже красуется на столе в твоём гнезде!»"
			elif stars >= 3:
				_speech_lbl.text = "Пирожочек: «Королевский сорт! Сам Гнездюх почует этот аромат с луга!»"
			elif stars == 2:
				_speech_lbl.text = "Пирожочек: «Румяная прелесть! Хрустит и пахнет на всё Попухово!»"
			else:
				_speech_lbl.text = "Пирожочек: «Тёплая домашняя выпечка — с травяным чаем просто чудо!»"
