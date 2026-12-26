class_name IceCreamParlorTab
extends MarginContainer

## «Лавка снежного пломбира Снежинки» — Interactive 16-bit frozen-treat parlor tab
## for Popuhovo's Culinary Workshop (fits strictly inside a 930x456 tab area).
## Choose vessel, berry/mint syrup, and garnish, then churn fluffy snow ice cream
## in the enchanted frost-swirl rhythm mini-game to earn `snezhinka_sundae`!

signal sundae_crafted(result: Dictionary)

const PATH_FROST_HALL_BG := "res://assets/original/interior/rose_castle_altair_bg.png"
const PATH_CARD_WOOD := "res://assets/original/ui/ui_card_frame_wood.png"
const PATH_CARD_GOLD := "res://assets/original/ui/ui_card_frame_gold.png"
const PATH_CARD_ROYAL := "res://assets/original/ui/ui_card_frame_royal.png"
const PATH_PORTRAIT_FRAME_GOLD := "res://assets/original/ui/ui_flock_portrait_frame_gold.png"
const PATH_BTN_GOLD_NORMAL := "res://assets/original/ui/museum_btn_gold_normal.png"
const PATH_BTN_GOLD_HOVER := "res://assets/original/ui/museum_btn_gold_hover.png"
const PATH_BTN_PARCH_NORMAL := "res://assets/original/ui/ui_btn_parchment_normal.png"
const PATH_BTN_PARCH_HOVER := "res://assets/original/ui/ui_btn_parchment_hover.png"

const CHURN_DURATION: float = 4.5
const STAR_1_THRESHOLD: float = 0.40
const STAR_2_THRESHOLD: float = 0.72
const STAR_3_THRESHOLD: float = 0.90
const ORDER_BONUS_BUTTONS: int = 4

const WINTER_CHIME_NOTES: Array[float] = [783.99, 880.0, 987.77, 1174.66, 1318.51]

const VESSELS: Array[Dictionary] = [
	{
		"id": "cone",
		"label": "Вафельный рожок",
		"short": "Рожок",
		"in_prep": "в вафельном рожке",
	},
	{
		"id": "cup",
		"label": "Хрустальная креманка",
		"short": "Креманка",
		"in_prep": "в хрустальной креманке",
	},
]

const FLAVORS: Array[Dictionary] = [
	{
		"id": "strawberry",
		"label": "Клубничный",
		"short": "Клубничный",
		"base": Color("#FF7EA8"),
		"light": Color("#FFD6E6"),
		"dark": Color("#C24774"),
		"syrup": Color("#E83B6F"),
		"syrup_hi": Color("#FFB6CF"),
	},
	{
		"id": "cloudberry",
		"label": "Морошковый",
		"short": "Морошковый",
		"base": Color("#FFB84C"),
		"light": Color("#FFE8AE"),
		"dark": Color("#C6751A"),
		"syrup": Color("#EC8618"),
		"syrup_hi": Color("#FFD78A"),
	},
	{
		"id": "blueberry",
		"label": "Черничный",
		"short": "Черничный",
		"base": Color("#7E72E8"),
		"light": Color("#CCC6FF"),
		"dark": Color("#4B3FA6"),
		"syrup": Color("#5A49CF"),
		"syrup_hi": Color("#B8B0FF"),
	},
	{
		"id": "mint",
		"label": "Морозно-мятный",
		"short": "Морозная мята",
		"base": Color("#6EE6C8"),
		"light": Color("#CFFCF0"),
		"dark": Color("#30A188"),
		"syrup": Color("#38CFAF"),
		"syrup_hi": Color("#B9FFF0"),
	},
]

const TOPPINGS: Array[Dictionary] = [
	{
		"id": "pine_nuts",
		"label": "Кедровые орешки",
		"short": "Кедровые орешки",
		"with_label": "с кедровыми орешками",
	},
	{
		"id": "stardust",
		"label": "Звёздная крошка",
		"short": "Звёздная крошка",
		"with_label": "со звёздной крошкой",
	},
	{
		"id": "berry",
		"label": "Спелая ягодка",
		"short": "Спелая ягодка",
		"with_label": "со спелой ягодкой",
	},
]

const RESIDENT_ORDERS: Array[Dictionary] = [
	{
		"id": "takashi",
		"name": "Такаши",
		"species": "healer_popuh",
		"portrait": "res://assets/original/ui/portrait_healer_popuh.png",
		"tint": Color.WHITE,
		"vessel": "cup",
		"flavors": ["strawberry", "cloudberry"],
		"flavor_hint": "Клубника/Морошка",
		"topping": "pine_nuts",
		"request": "«Меня успокаивает креманка пломбира с кедровыми орешками...»",
		"thanks_match": "«Прохладная сладость и кедр... Вся тревога растаяла, как снежок!»",
		"thanks_custom": "«Освежает, спасибо! В другой раз захвати и кедровых орешков.»",
	},
	{
		"id": "fire_popuh",
		"name": "Огонёчек",
		"species": "fire_popuh",
		"portrait": "res://assets/original/ui/portrait_fire_popuh.png",
		"tint": Color.WHITE,
		"vessel": "cone",
		"flavors": ["mint"],
		"flavor_hint": "Морозная мята",
		"topping": "stardust",
		"request": "«Рожок с морозной мятой и звёздной крошкой — обожаю искорки!»",
		"thanks_match": "«Ого-го, искры на макушке зазвенели! Лучший морозный рожок!»",
		"thanks_custom": "«Вкуснота! С морозной мятой и звёздочками было бы ещё круче!»",
	},
	{
		"id": "snezhinka",
		"name": "Снежинка",
		"species": "snezhik",
		"portrait": "res://assets/original/ui/portrait_snezhik.png",
		"tint": Color.WHITE,
		"vessel": "cup",
		"flavors": ["blueberry"],
		"flavor_hint": "Черничный",
		"topping": "stardust",
		"request": "«Взобьём черничный снег в креманке со звёздной крошкой!»",
		"thanks_match": "«Снежное чудо! Прямо северное сияние в хрустальной креманке!»",
		"thanks_custom": "«Пышный и сказочный пломбир! Я всё равно в полном восторге!»",
	},
	{
		"id": "strawberry_popuh",
		"name": "Клубничка",
		"species": "strawberry_popuh",
		"portrait": "res://assets/original/ui/portrait_strawberry_popuh.png",
		"tint": Color.WHITE,
		"vessel": "cup",
		"flavors": ["strawberry"],
		"flavor_hint": "Клубничный",
		"topping": "berry",
		"request": "«Мне сладкую клубничную креманку и спелую ягодку сверху!»",
		"thanks_match": "«Сладенько-пресладенько! Настоящее ягодное облачко, спасибочки!»",
		"thanks_custom": "«М-м, нежно! А в другой раз устроим клубнично-ягодный праздник!»",
	},
	{
		"id": "gnezdyuh",
		"name": "Гнездюх",
		"species": "gnezdyuh",
		"portrait": "res://assets/original/ui/portrait_gnezdyuh.png",
		"tint": Color.WHITE,
		"vessel": "cone",
		"flavors": ["cloudberry"],
		"flavor_hint": "Морошковый",
		"topping": "pine_nuts",
		"request": "«После садика мечтаю о рожке с морошкой и кедровыми орешками!»",
		"thanks_match": "«Пышнее не бывает! Вот это угощение — и хрустит, и душу греет!»",
		"thanks_custom": "«Благодарю от всего хвоста! Славный пломбир, малыши оценят!»",
	},
	{
		"id": "suetun",
		"name": "Суетун",
		"species": "suetun",
		"portrait": "res://assets/original/ui/portrait_snezhik_nostar.png",
		"tint": Color("#e4eeff"),
		"vessel": "cone",
		"flavors": ["blueberry"],
		"flavor_hint": "Черничный",
		"topping": "berry",
		"request": "«Срочно! Вафельный рожок, черничный сироп и спелую ягодку!»",
		"thanks_match": "«Минута в минуту! Ставлю три галочки в блокноте — идеальный рожок!»",
		"thanks_custom": "«Вкусно! Записал в расписание: вернуться за черничным рожком!»",
	},
]

enum ParlorState {
	IDLE,
	CHURNING,
	CRAFTED,
	RETRY,
}


# ==============================================================================
# LIVE ENCHANTED FROST PARLOR STAGE CANVAS
# ==============================================================================

class IceCreamStageCanvas extends Control:
	signal hold_input_changed(held: bool)

	var bg_tex: Texture2D
	var vessel_id: String = "cup"
	var flavor_id: String = "strawberry"
	var topping_id: String = "pine_nuts"

	var is_churning: bool = false
	var is_holding: bool = false
	var is_in_zone: bool = false
	var churn_time_left: float = CHURN_DURATION
	var marker_pos: float = 0.50
	var zone_center: float = 0.52
	var zone_half_h: float = 0.15
	var fluffiness: float = 0.0
	var crafted_stars: int = 0
	var order_matched: bool = false
	var recipe_caption: String = ""
	var crafted_banner: String = ""
	var clock: float = 0.0
	var preview_pop: float = 0.0
	var swirl_angle: float = 0.0
	var snowflakes: Array[Dictionary] = []
	var burst_particles: Array[Dictionary] = []

	var _bg_layer: _FrostHallBackdropLayer
	var _art_layer: _FrostParlorArtLayer
	var _text_layer: _FrostStageTextLayer
	var _mouse_down_here: bool = false

	class _FrostHallBackdropLayer extends Control:
		var owner_stage: IceCreamStageCanvas

		func _init() -> void:
			set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			mouse_filter = Control.MOUSE_FILTER_IGNORE
			texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

		func _draw() -> void:
			if owner_stage == null:
				return
			owner_stage._draw_backdrop(self)

	class _FrostParlorArtLayer extends Control:
		var owner_stage: IceCreamStageCanvas

		func _init() -> void:
			set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			mouse_filter = Control.MOUSE_FILTER_IGNORE
			texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		func _draw() -> void:
			if owner_stage == null:
				return
			owner_stage._draw_parlor_art(self)

	class _FrostStageTextLayer extends Control:
		var owner_stage: IceCreamStageCanvas

		func _init() -> void:
			set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			mouse_filter = Control.MOUSE_FILTER_IGNORE
			texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

		func _draw() -> void:
			if owner_stage == null:
				return
			owner_stage._draw_stage_text(self)

	func _init() -> void:
		custom_minimum_size = Vector2(486.0, 392.0)
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func _ready() -> void:
		_bg_layer = _FrostHallBackdropLayer.new()
		_bg_layer.owner_stage = self
		add_child(_bg_layer)

		_art_layer = _FrostParlorArtLayer.new()
		_art_layer.owner_stage = self
		add_child(_art_layer)

		_text_layer = _FrostStageTextLayer.new()
		_text_layer.owner_stage = self
		add_child(_text_layer)

		_seed_snowflakes()
		redraw_all()

	func _seed_snowflakes() -> void:
		snowflakes.clear()
		for i: int in range(26):
			snowflakes.append({
				"x": randf_range(0.03, 0.97),
				"y": randf_range(0.02, 0.72),
				"spd": randf_range(0.045, 0.115),
				"drift": randf_range(0.012, 0.036),
				"phase": randf_range(0.0, TAU),
				"kind": i % 3, # 0=dot, 1=4pt glint, 2=6-arm crystal
				"rad": randf_range(2.4, 4.4),
			})

	func trigger_choice_pop(accent_col: Color) -> void:
		preview_pop = 1.0
		var w: float = maxf(size.x, 486.0)
		var h: float = maxf(size.y, 410.0)
		var cx: float = w * 0.50
		var cy: float = h - 208.0
		for i: int in range(10):
			var ang: float = TAU * float(i) / 10.0 + randf_range(-0.2, 0.2)
			var spd: float = randf_range(34.0, 82.0)
			var life: float = randf_range(0.45, 0.80)
			burst_particles.append({
				"pos": Vector2(cx + randf_range(-20.0, 20.0), cy + randf_range(-22.0, 14.0)),
				"vel": Vector2(cos(ang) * spd, sin(ang) * spd - 20.0),
				"life": life,
				"max_life": life,
				"col": accent_col if (i % 2 == 0) else Color("#E6FCFF"),
				"kind": 1 if (i % 2 == 0) else 0,
				"sz": randf_range(2.5, 4.2),
			})
		redraw_all()

	func trigger_celebration(big: bool, with_hearts: bool = false) -> void:
		var w: float = maxf(size.x, 486.0)
		var h: float = maxf(size.y, 410.0)
		var cx: float = w * 0.50
		var cy: float = h - 216.0
		var count: int = 34 if big else 18
		var fl: Dictionary = _get_flavor_dict()
		var fl_col: Color = fl.get("base", Color("#FF7EA8")) as Color
		var palette: Array[Color] = [
			Color("#FFE66D"),
			Color("#8FF7FF"),
			fl_col,
			Color("#FFFFFF"),
			Color("#FFB6D6"),
		]
		for i: int in range(count):
			var ang: float = randf_range(-PI * 0.95, -PI * 0.05)
			var spd: float = randf_range(52.0, 155.0) if big else randf_range(38.0, 105.0)
			var life: float = randf_range(0.95, 1.85)
			var kind: int = 2 if (with_hearts and i % 3 == 0) else (1 if i % 2 == 0 else 0)
			burst_particles.append({
				"pos": Vector2(cx + randf_range(-34.0, 34.0), cy + randf_range(-24.0, 18.0)),
				"vel": Vector2(cos(ang) * spd, sin(ang) * spd),
				"life": life,
				"max_life": life,
				"col": palette[i % palette.size()],
				"kind": kind,
				"sz": randf_range(2.8, 4.8),
			})
		redraw_all()

	func step_visuals(delta: float) -> void:
		clock += delta
		if preview_pop > 0.0:
			preview_pop = maxf(0.0, preview_pop - delta * 3.8)
		var swirl_spd: float = (6.8 if is_in_zone else 3.6) if is_churning else 0.9
		swirl_angle = fmod(swirl_angle + delta * swirl_spd, TAU)

		var snow_mul: float = 2.6 if is_churning else 1.0
		for sf: Dictionary in snowflakes:
			var ny: float = float(sf.get("y", 0.3)) + float(sf.get("spd", 0.06)) * snow_mul * delta
			var nx: float = float(sf.get("x", 0.5)) + sin(clock * 1.9 + float(sf.get("phase", 0.0))) * float(sf.get("drift", 0.02)) * delta
			if is_churning:
				nx += (0.58 - nx) * delta * 0.14
			if ny > 0.72:
				ny = 0.02
				nx = randf_range(0.04, 0.96)
			if nx < 0.02:
				nx = 0.96
			elif nx > 0.98:
				nx = 0.04
			sf["x"] = nx
			sf["y"] = ny

		if is_churning and is_in_zone and randf() < delta * 14.0:
			var w: float = maxf(size.x, 486.0)
			var h: float = maxf(size.y, 410.0)
			var cx: float = w * 0.50
			var ang: float = randf_range(0.0, TAU)
			burst_particles.append({
				"pos": Vector2(cx + cos(ang) * randf_range(32.0, 64.0), (h - 204.0) + sin(ang) * 32.0),
				"vel": Vector2(-sin(ang) * 32.0, randf_range(-34.0, -12.0)),
				"life": 0.65,
				"max_life": 0.65,
				"col": Color("#FFE97D") if randf() < 0.45 else Color("#9AF6FF"),
				"kind": 1,
				"sz": randf_range(2.2, 3.4),
			})

		for idx: int in range(burst_particles.size() - 1, -1, -1):
			var p: Dictionary = burst_particles[idx]
			var life: float = float(p.get("life", 0.0)) - delta
			if life <= 0.0:
				burst_particles.remove_at(idx)
				continue
			p["life"] = life
			var vel: Vector2 = p.get("vel", Vector2.ZERO) as Vector2
			vel.y += 58.0 * delta
			vel.x *= 0.98
			p["vel"] = vel
			p["pos"] = (p.get("pos", Vector2.ZERO) as Vector2) + vel * delta

		redraw_all()

	func redraw_all() -> void:
		if _bg_layer != null:
			_bg_layer.queue_redraw()
		if _art_layer != null:
			_art_layer.queue_redraw()
		if _text_layer != null:
			_text_layer.queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb: InputEventMouseButton = event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.pressed:
					_mouse_down_here = true
					hold_input_changed.emit(true)
					accept_event()
				elif _mouse_down_here:
					_mouse_down_here = false
					hold_input_changed.emit(false)
					accept_event()

	func release_mouse_hold() -> void:
		if _mouse_down_here:
			_mouse_down_here = false
			hold_input_changed.emit(false)

	func _get_flavor_dict() -> Dictionary:
		for f: Dictionary in FLAVORS:
			if str(f.get("id", "")) == flavor_id:
				return f
		return FLAVORS[0]

	func _get_meter_rect(_w: float, h: float) -> Rect2:
		var top_y: float = 40.0
		var bot_y: float = maxf(top_y + 150.0, h - 118.0)
		return Rect2(16.0, top_y, 28.0, bot_y - top_y)

	func _get_fluff_bar_rect(w: float, h: float) -> Rect2:
		var bar_y: float = h - 44.0
		return Rect2(18.0, bar_y, maxf(120.0, w - 36.0), 20.0)

	# ------------------------------------------------------------------
	# LAYER 0: LINEAR FROSTED NORTHERN HALL BACKDROP
	# ------------------------------------------------------------------
	func _draw_backdrop(canvas: Control) -> void:
		var w: float = canvas.size.x
		var h: float = canvas.size.y
		if w <= 8.0 or h <= 8.0:
			return

		canvas.draw_rect(Rect2(0.0, 0.0, w, h), Color("#252d48"))

		var counter_y: float = floorf(h - 104.0)
		if bg_tex != null:
			var tsz: Vector2 = bg_tex.get_size()
			# Focus cleanly on the upper frosted northern hall wall: 3 gothic aurora windows + snowflake banners
			var crop_y: float = tsz.y * 0.032
			var crop_h: float = tsz.y * 0.545
			var desired_aspect: float = w / maxf(1.0, counter_y + 8.0)
			var crop_w: float = minf(tsz.x * 0.88, crop_h * desired_aspect)
			var crop_x: float = (tsz.x - crop_w) * 0.5
			var dest_h: float = counter_y + 8.0
			# Soft glacial twilight tint over the northern hall
			var frost_tint := Color(0.84, 0.91, 1.0, 1.0)
			canvas.draw_texture_rect_region(
				bg_tex,
				Rect2(0.0, 0.0, w, dest_h),
				Rect2(crop_x, crop_y, crop_w, crop_h),
				frost_tint
			)
			# Soft twilight frost atmosphere glaze + gentle aurora shimmer on arched windows
			var aurora_pulse: float = 0.5 + 0.5 * sin(clock * 1.8)
			canvas.draw_rect(Rect2(0.0, 0.0, w, dest_h * 0.42), Color(0.42, 0.76, 0.98, 0.11 + 0.04 * aurora_pulse))
			canvas.draw_rect(Rect2(0.0, dest_h * 0.62, w, dest_h * 0.38), Color(0.12, 0.17, 0.30, 0.22))
		else:
			canvas.draw_rect(Rect2(0.0, 0.0, w, counter_y + 8.0), Color("#314266"))

		# Subtle luminous northern-window glow centered behind the hero sundae
		var win_cx: float = w * 0.50
		var win_cy: float = counter_y * 0.48
		var glow_a: float = 0.14 + 0.05 * sin(clock * 2.3) + (0.09 if is_churning and is_in_zone else 0.0)
		_draw_soft_ellipse(canvas, Vector2(win_cx, win_cy), 86.0, 88.0, Color(0.62, 0.95, 1.0, glow_a), 24)

	# ------------------------------------------------------------------
	# LAYER 1: CRISP 16-BIT PARLOR COUNTER, SHELVES, SUNDAE & METERS
	# ------------------------------------------------------------------
	func _draw_parlor_art(canvas: Control) -> void:
		var w: float = canvas.size.x
		var h: float = canvas.size.y
		if w <= 8.0 or h <= 8.0:
			return

		var counter_y: float = floorf(h - 104.0)
		var sundae_cx: float = floorf(w * 0.50)

		# 1. Delicate top frost crystal garland along the upper eaves
		_draw_frost_garland(canvas, w)

		# 2. Twin frosted-birch wall shelves on the right side (100% clear of the left frost meter & central aurora window!)
		var right_shelf_x: float = w - 128.0
		_draw_syrup_shelf(canvas, right_shelf_x, 128.0)
		_draw_topping_shelf(canvas, right_shelf_x + 5.0, 206.0)

		# 3. Drifting crystalline snowflakes (background layer)
		_draw_snowflakes(canvas, w, h, true)

		# 4. Rich frosted-birch parlor counter & dark carved wood front
		_draw_parlor_counter(canvas, w, h, counter_y, sundae_cx)

		# 5. Silver frost-churning bowl on the left side of the counter
		var bowl_cx: float = floorf(w * 0.255)
		_draw_frost_bowl(canvas, bowl_cx, counter_y + 13.0)

		# 6. Swirling frost ribbons behind sundae when churning
		if is_churning:
			_draw_churn_swirl(canvas, sundae_cx, counter_y - 92.0, bowl_cx, counter_y + 4.0, true)

		# 7. LIVE MULTI-SCOOP 16-BIT SUNDAE / CONE PREVIEW (centered in front of the gothic aurora window!)
		_draw_hero_sundae(canvas, sundae_cx, counter_y + 16.0)

		# 8. Foreground swirling frost ribbons around sundae when churning
		if is_churning:
			_draw_churn_swirl(canvas, sundae_cx, counter_y - 92.0, bowl_cx, counter_y + 4.0, false)

		# 9. Drifting crystalline snowflakes (foreground glints) + celebration burst particles
		_draw_snowflakes(canvas, w, h, false)
		_draw_burst_particles(canvas)

		# 10. Left Vertical Frost-Swirl Churning Meter
		_draw_vertical_frost_meter(canvas, w, h)

		# 11. Bottom Horizontal «Пышность пломбира» Bar
		_draw_fluffiness_bar(canvas, w, h)

		# 12. Crisp dark-gold inner frame trim around the stage
		canvas.draw_rect(Rect2(0.0, 0.0, w, h), Color("#593a21"), false, 2.0)
		canvas.draw_rect(Rect2(2.0, 2.0, w - 4.0, h - 4.0), Color(0.84, 0.94, 1.0, 0.30), false, 1.0)

	func _draw_frost_garland(canvas: Control, w: float) -> void:
		var seg_w: float = 56.0
		var x: float = 52.0
		while x < w - 12.0:
			var x2: float = minf(w - 8.0, x + seg_w)
			var mid_x: float = (x + x2) * 0.5
			var droop: float = 12.0
			canvas.draw_line(Vector2(x, 3.0), Vector2(mid_x, 3.0 + droop), Color(0.82, 0.95, 1.0, 0.55), 2.0)
			canvas.draw_line(Vector2(mid_x, 3.0 + droop), Vector2(x2, 3.0), Color(0.82, 0.95, 1.0, 0.55), 2.0)
			var tw: float = 0.6 + 0.4 * sin(clock * 3.1 + x * 0.07)
			canvas.draw_rect(Rect2(floorf(mid_x - 1.0), floorf(4.0 + droop), 2.0, 6.0), Color(0.85, 0.97, 1.0, 0.72 * tw))
			canvas.draw_rect(Rect2(floorf(mid_x - 2.0), floorf(7.0 + droop), 4.0, 2.0), Color(1.0, 0.93, 0.68, 0.62 * tw))
			x = x2

	func _draw_syrup_shelf(canvas: Control, sx: float, sy: float) -> void:
		var shelf_w: float = 114.0
		# Brackets
		canvas.draw_rect(Rect2(sx + 8.0, sy + 6.0, 5.0, 12.0), Color("#5c3a22"))
		canvas.draw_rect(Rect2(sx + shelf_w - 13.0, sy + 6.0, 5.0, 12.0), Color("#5c3a22"))
		# Frosted birch shelf plank
		canvas.draw_rect(Rect2(sx, sy, shelf_w, 7.0), Color("#54351e"))
		canvas.draw_rect(Rect2(sx + 1.0, sy + 1.0, shelf_w - 2.0, 5.0), Color("#dfd3be"))
		canvas.draw_rect(Rect2(sx + 1.0, sy + 1.0, shelf_w - 2.0, 2.0), Color("#eef9ff"))

		# 4 sparkling glass syrup decanters for strawberry, cloudberry, blueberry, mint
		for i: int in range(FLAVORS.size()):
			var fl: Dictionary = FLAVORS[i]
			var fid: String = str(fl.get("id", ""))
			var is_sel: bool = (fid == flavor_id)
			var base_c: Color = fl.get("base", Color.WHITE) as Color
			var hi_c: Color = fl.get("light", Color.WHITE) as Color
			var bx: float = floorf(sx + 10.0 + float(i) * 26.0)
			var bob: float = floorf(sin(clock * 4.2) * 1.5) if is_sel else 0.0
			var by: float = sy - 27.0 + bob

			if is_sel:
				_draw_soft_ellipse(canvas, Vector2(bx + 8.0, by + 15.0), 15.0, 18.0, Color(base_c.r, base_c.g, base_c.b, 0.34), 16)
				_draw_soft_ellipse(canvas, Vector2(bx + 8.0, by + 15.0), 11.0, 13.0, Color(1.0, 0.96, 0.72, 0.25), 14)

			# Cork stopper & neck
			canvas.draw_rect(Rect2(bx + 5.0, by - 2.0, 6.0, 4.0), Color("#a87544"))
			canvas.draw_rect(Rect2(bx + 4.0, by + 2.0, 8.0, 6.0), Color("#cfefff", 0.85))
			# Glass bottle body outline + frosted glass wall
			canvas.draw_rect(Rect2(bx + 1.0, by + 7.0, 14.0, 20.0), Color("#26354d"))
			canvas.draw_rect(Rect2(bx + 2.0, by + 8.0, 12.0, 18.0), Color("#d7f3ff", 0.52))
			# Luminous berry/mint syrup inside
			canvas.draw_rect(Rect2(bx + 3.0, by + 12.0, 10.0, 13.0), base_c)
			canvas.draw_rect(Rect2(bx + 3.0, by + 12.0, 10.0, 3.0), hi_c)
			# Crisp glass specular shine
			canvas.draw_rect(Rect2(bx + 4.0, by + 9.0, 2.0, 14.0), Color(1.0, 1.0, 1.0, 0.75))
			# Tiny golden label tag
			canvas.draw_rect(Rect2(bx + 5.0, by + 17.0, 6.0, 4.0), Color("#fff5d8"))
			if is_sel:
				_draw_sparkle_4pt(canvas, Vector2(bx + 14.0, by + 2.0), 3.0, Color("#ffe87a"), Color.WHITE)

	func _draw_topping_shelf(canvas: Control, sx: float, sy: float) -> void:
		var shelf_w: float = 104.0
		canvas.draw_rect(Rect2(sx + 8.0, sy + 6.0, 5.0, 12.0), Color("#5c3a22"))
		canvas.draw_rect(Rect2(sx + shelf_w - 13.0, sy + 6.0, 5.0, 12.0), Color("#5c3a22"))
		canvas.draw_rect(Rect2(sx, sy, shelf_w, 7.0), Color("#54351e"))
		canvas.draw_rect(Rect2(sx + 1.0, sy + 1.0, shelf_w - 2.0, 5.0), Color("#dfd3be"))
		canvas.draw_rect(Rect2(sx + 1.0, sy + 1.0, shelf_w - 2.0, 2.0), Color("#eef9ff"))

		var jar_specs: Array[Dictionary] = [
			{"id": "pine_nuts", "fill": Color("#e4b366"), "dot": Color("#8c531e"), "glow": Color("#ffd27d")},
			{"id": "stardust", "fill": Color("#b396ff"), "dot": Color("#fff08a"), "glow": Color("#d8c2ff")},
			{"id": "berry", "fill": Color("#e63e66"), "dot": Color("#ff9cb6"), "glow": Color("#ff88a8")},
		]
		for i: int in range(jar_specs.size()):
			var js: Dictionary = jar_specs[i]
			var tid: String = str(js.get("id", ""))
			var is_sel: bool = (tid == topping_id)
			var jx: float = floorf(sx + 9.0 + float(i) * 31.0)
			var bob: float = floorf(sin(clock * 4.2 + 0.8) * 1.5) if is_sel else 0.0
			var jy: float = sy - 23.0 + bob
			var glow_c: Color = js.get("glow", Color.WHITE) as Color

			if is_sel:
				_draw_soft_ellipse(canvas, Vector2(jx + 11.0, jy + 12.0), 16.0, 16.0, Color(glow_c.r, glow_c.g, glow_c.b, 0.34), 16)

			# Brass lid
			canvas.draw_rect(Rect2(jx + 3.0, jy, 16.0, 4.0), Color("#c6923a"))
			canvas.draw_rect(Rect2(jx + 4.0, jy + 1.0, 14.0, 2.0), Color("#ffe48c"))
			# Crystal apothecary jar
			canvas.draw_rect(Rect2(jx + 1.0, jy + 4.0, 20.0, 19.0), Color("#26354d"))
			canvas.draw_rect(Rect2(jx + 2.0, jy + 5.0, 18.0, 17.0), Color("#dcf4ff", 0.50))
			canvas.draw_rect(Rect2(jx + 3.0, jy + 10.0, 16.0, 11.0), js.get("fill", Color.WHITE) as Color)
			# Little contents dots
			var dc: Color = js.get("dot", Color.WHITE) as Color
			canvas.draw_rect(Rect2(jx + 5.0, jy + 12.0, 3.0, 3.0), dc)
			canvas.draw_rect(Rect2(jx + 11.0, jy + 14.0, 3.0, 3.0), dc)
			canvas.draw_rect(Rect2(jx + 14.0, jy + 11.0, 3.0, 3.0), dc)
			canvas.draw_rect(Rect2(jx + 4.0, jy + 6.0, 2.0, 13.0), Color(1.0, 1.0, 1.0, 0.72))
			if is_sel:
				_draw_sparkle_4pt(canvas, Vector2(jx + 18.0, jy), 3.0, Color("#ffe87a"), Color.WHITE)

	func _draw_parlor_counter(canvas: Control, w: float, h: float, cy: float, sundae_cx: float) -> void:
		# Frosted birch countertop slab
		canvas.draw_rect(Rect2(0.0, cy - 2.0, w, 2.0), Color("#634128"))
		canvas.draw_rect(Rect2(0.0, cy, w, 26.0), Color("#ede3d0"))
		canvas.draw_rect(Rect2(0.0, cy, w, 5.0), Color("#e8f8ff"))
		# Delicate birch bark grain dashes on tabletop
		for gi: int in range(7):
			var gx: float = fmod(38.0 + float(gi) * 74.0, w - 32.0)
			var gy: float = cy + 8.0 + float(gi % 3) * 5.0
			canvas.draw_rect(Rect2(gx, gy, 18.0, 2.0), Color("#d4c3a7"))
		# Counter lip trim + icicle lace scallops
		canvas.draw_rect(Rect2(0.0, cy + 24.0, w, 4.0), Color("#b98a42"))
		canvas.draw_rect(Rect2(0.0, cy + 28.0, w, 2.0), Color("#4f2f1a"))

		# Dark carved wood front apron (provides crisp high-contrast ground for fluffiness meter)
		var apron_y: float = cy + 30.0
		var apron_h: float = maxf(20.0, h - apron_y)
		canvas.draw_rect(Rect2(0.0, apron_y, w, apron_h), Color("#382319"))
		canvas.draw_rect(Rect2(6.0, apron_y + 4.0, w - 12.0, apron_h - 8.0), Color("#492d1f"))
		canvas.draw_rect(Rect2(8.0, apron_y + 6.0, w - 16.0, apron_h - 12.0), Color("#70492e"), false, 1.0)

		# Delicate frosted icicle scallops tucked just below counter lip
		var ix: float = 54.0
		while ix < w - 14.0:
			var ih: float = 5.0 if (int(ix) % 24 == 0) else 3.0
			canvas.draw_rect(Rect2(ix, apron_y, 6.0, 2.0), Color(0.84, 0.96, 1.0, 0.72))
			canvas.draw_rect(Rect2(ix + 2.0, apron_y + 2.0, 2.0, ih), Color(0.75, 0.94, 1.0, 0.62))
			ix += 14.0

		# Lacy crystalline snowflake doily under the sundae
		_draw_soft_ellipse(canvas, Vector2(sundae_cx, cy + 15.0), 62.0, 10.0, Color(0.82, 0.95, 1.0, 0.75), 24)
		_draw_soft_ellipse(canvas, Vector2(sundae_cx, cy + 15.0), 54.0, 8.0, Color(0.98, 0.99, 1.0, 0.88), 22)
		# Soft grounded shadow beneath the vessel
		_draw_soft_ellipse(canvas, Vector2(sundae_cx, cy + 15.0), 32.0, 5.5, Color(0.20, 0.14, 0.24, 0.32), 20)

	func _draw_frost_bowl(canvas: Control, cx: float, base_y: float) -> void:
		# Ground shadow
		_draw_soft_ellipse(canvas, Vector2(cx, base_y + 2.0), 26.0, 5.0, Color(0.22, 0.16, 0.22, 0.28), 16)
		# Fluffy magic snow mound inside the bowl
		var snow_bob: float = sin(clock * 14.0) * 1.5 if is_churning else 0.0
		_draw_soft_ellipse(canvas, Vector2(cx, base_y - 16.0 + snow_bob), 21.0, 10.0, Color("#e8faff"), 18)
		_draw_soft_ellipse(canvas, Vector2(cx - 5.0, base_y - 18.0 + snow_bob), 11.0, 6.0, Color.WHITE, 14)
		# Silver frost-churning bowl body
		var bowl_pts := PackedVector2Array([
			Vector2(cx - 25.0, base_y - 15.0),
			Vector2(cx + 25.0, base_y - 15.0),
			Vector2(cx + 18.0, base_y + 1.0),
			Vector2(cx - 18.0, base_y + 1.0),
		])
		canvas.draw_colored_polygon(bowl_pts, Color("#6e8da8"))
		var inner_pts := PackedVector2Array([
			Vector2(cx - 21.0, base_y - 13.0),
			Vector2(cx + 12.0, base_y - 13.0),
			Vector2(cx + 8.0, base_y - 1.0),
			Vector2(cx - 15.0, base_y - 1.0),
		])
		canvas.draw_colored_polygon(inner_pts, Color("#a5c7e0"))
		canvas.draw_rect(Rect2(cx - 26.0, base_y - 17.0, 52.0, 4.0), Color("#d6ecfa"))
		canvas.draw_rect(Rect2(cx - 26.0, base_y - 17.0, 52.0, 1.0), Color("#324760"))
		# Enchanted whisk handle (wiggles happily while churning!)
		var whisk_tilt: float = sin(clock * 18.0) * 7.0 if is_churning else -8.0
		var handle_top := Vector2(cx + 14.0 + whisk_tilt, base_y - 42.0)
		var handle_bot := Vector2(cx + 2.0, base_y - 16.0)
		canvas.draw_line(handle_bot, handle_top, Color("#563218"), 4.0)
		canvas.draw_line(handle_bot, handle_top, Color("#d49e52"), 2.0)

	func _draw_churn_swirl(canvas: Control, cx: float, cy: float, bowl_cx: float, bowl_y: float, back_pass: bool) -> void:
		var boost: float = 1.0 if is_in_zone else 0.55
		# Snowy stream arcing from the frost bowl to the sundae
		if back_pass:
			for si: int in range(6):
				var t: float = fmod(clock * (1.8 if is_in_zone else 1.1) + float(si) / 6.0, 1.0)
				var px: float = lerpf(bowl_cx, cx, t)
				var py: float = lerpf(bowl_y - 18.0, cy + 6.0, t) - sin(t * PI) * 48.0
				var pa: float = sin(t * PI) * 0.85 * boost
				canvas.draw_circle(Vector2(px, py), 3.2 + (1.0 - t) * 2.0, Color(0.84, 0.98, 1.0, pa))

		# Swirling spiral rings orbiting the sundae
		for ri: int in range(3):
			var ring_y: float = cy - 28.0 + float(ri) * 28.0
			var rx: float = 52.0 + float(ri) * 10.0
			var ry: float = 12.0
			var ang_start: float = swirl_angle + float(ri) * 2.1
			var steps: int = 12
			var prev_pt: Vector2 = Vector2.ZERO
			var has_prev: bool = false
			for k: int in range(steps):
				var frac: float = float(k) / float(steps - 1)
				var a: float = ang_start + frac * PI * 1.15
				var is_back: bool = sin(a) < 0.0
				if is_back != back_pass:
					has_prev = false
					continue
				var pt := Vector2(cx + cos(a) * rx, ring_y + sin(a) * ry)
				if has_prev:
					var col: Color = Color(1.0, 0.92, 0.55, 0.72 * boost) if (is_in_zone and ri == 1) else Color(0.76, 0.96, 1.0, 0.68 * boost)
					canvas.draw_line(prev_pt, pt, col, 2.5 if is_in_zone else 1.8)
				prev_pt = pt
				has_prev = true

	func _draw_hero_sundae(canvas: Control, cx: float, base_y: float) -> void:
		var fl: Dictionary = _get_flavor_dict()
		var fl_base: Color = fl.get("base", Color("#FF7EA8")) as Color
		var fl_light: Color = fl.get("light", Color("#FFD6E6")) as Color
		var fl_dark: Color = fl.get("dark", Color("#C24774")) as Color
		var syrup_col: Color = fl.get("syrup", Color("#E83B6F")) as Color
		var syrup_hi: Color = fl.get("syrup_hi", Color("#FFB6CF")) as Color

		var pop_scale: float = 1.0 + sin(preview_pop * PI) * 0.07
		var bob_y: float = sin(clock * 2.4) * 1.2
		var churn_shake_x: float = sin(clock * 24.0) * (1.8 if is_in_zone else 1.0) if is_churning else 0.0
		var scx: float = floorf(cx + churn_shake_x)

		# Radiant frost-and-flavor halo behind the treat
		var halo_a: float = 0.22 if (crafted_stars >= 3 or (is_churning and is_in_zone)) else 0.14
		var halo_col: Color = Color(1.0, 0.90, 0.45, halo_a) if crafted_stars >= 3 else Color(fl_light.r, fl_light.g, fl_light.b, halo_a)
		_draw_soft_ellipse(canvas, Vector2(scx, base_y - 98.0 + bob_y), 68.0, 68.0, halo_col, 24)

		# Scoop fullness grows live during churning (and shows full lush preview in idle/done!)
		var puff: float = 1.18
		if is_churning:
			puff = lerpf(0.76, 1.26, fluffiness)
		elif crafted_stars >= 3:
			puff = 1.26
		elif crafted_stars == 2:
			puff = 1.22
		puff *= pop_scale

		# 1. VESSEL (Waffle Cone in brass stand OR Faceted Crystal Cup)
		var rim_y: float = base_y - 96.0 + bob_y
		if vessel_id == "cone":
			_draw_waffle_cone(canvas, scx, base_y, rim_y)
		else:
			_draw_crystal_cup(canvas, scx, base_y, rim_y)

		# 2. MULTI-SCOOP SWIRLED ICE CREAM (3 generous fluffy scoops!)
		var lower_y: float = rim_y - 9.0 * puff
		var side_dx: float = 21.0 * puff
		var side_r: float = 23.0 * puff
		var mid_r: float = 25.0 * puff
		var top_r: float = 26.0 * puff
		var top_y: float = rim_y - 38.0 * puff

		# Back-left & back-right scoops
		_draw_icecream_scoop(canvas, Vector2(scx - side_dx, lower_y), side_r, fl_base, fl_light, fl_dark, false)
		_draw_icecream_scoop(canvas, Vector2(scx + side_dx, lower_y), side_r, fl_base, fl_light, fl_dark, false)
		# Center front cushion scoop with cute scalloped cream ruffle along the rim
		_draw_icecream_scoop(canvas, Vector2(scx, lower_y + 4.0), mid_r, fl_base, fl_light, fl_dark, true)

		# Glowing Snowflake Wafer tucked jauntily behind-right of the top scoop
		_draw_snowflake_wafer(canvas, Vector2(scx + 25.0 * puff, top_y - 14.0 * puff), puff)

		# Tall crowned top scoop with soft-serve swirl peak
		_draw_icecream_scoop(canvas, Vector2(scx, top_y), top_r, fl_base, fl_light, fl_dark, false)
		# Soft-serve whipped curl peak
		var peak_y: float = top_y - top_r + 2.0
		_draw_soft_ellipse(canvas, Vector2(scx, peak_y + 2.0), 12.0 * puff, 9.0 * puff, fl_dark, 16)
		_draw_soft_ellipse(canvas, Vector2(scx, peak_y + 1.0), 10.5 * puff, 7.5 * puff, fl_base, 16)
		_draw_soft_ellipse(canvas, Vector2(scx - 2.0, peak_y - 1.0), 7.0 * puff, 4.5 * puff, fl_light, 14)
		var curl_pts := PackedVector2Array([
			Vector2(scx - 6.0 * puff, peak_y),
			Vector2(scx + 2.0 * puff, peak_y - 11.0 * puff),
			Vector2(scx + 7.0 * puff, peak_y - 1.0),
		])
		canvas.draw_colored_polygon(curl_pts, fl_light)

		# 3. GLOSSY BERRY / MINT SYRUP DRIPS over the top scoop
		_draw_syrup_glaze(canvas, Vector2(scx, top_y), top_r, puff, syrup_col, syrup_hi)

		# 4. TOPPING GARNISH (Pine Nuts, Stardust, or Ripe Berry)
		match topping_id:
			"pine_nuts":
				_draw_pine_nuts_topping(canvas, scx, top_y, lower_y, puff)
			"stardust":
				_draw_stardust_topping(canvas, scx, top_y, lower_y, puff)
			"berry":
				_draw_berry_topping(canvas, scx, peak_y - 6.0 * puff, lower_y, puff)

		# 5. Subtle front rim overlap for crystal cup so scoops look nestled INSIDE the glass!
		if vessel_id == "cup":
			canvas.draw_arc(Vector2(scx, rim_y + 1.0), 47.0, 0.14, PI - 0.14, 22, Color(0.88, 0.98, 1.0, 0.72), 2.0)

		# 6. Royal ★★★ floating golden star halo when crafted at 3 stars
		if crafted_stars >= 3:
			for si: int in range(3):
				var a: float = clock * 2.0 + float(si) * (TAU / 3.0)
				var sx: float = scx + cos(a) * 66.0
				var sy: float = top_y - 8.0 + sin(a) * 20.0
				_draw_sparkle_4pt(canvas, Vector2(sx, sy), 4.5, Color("#ffe66d"), Color.WHITE)

	func _draw_waffle_cone(canvas: Control, cx: float, base_y: float, rim_y: float) -> void:
		# Charming brass tabletop cone-holder stand resting on the doily
		canvas.draw_rect(Rect2(cx - 25.0, base_y - 6.0, 50.0, 6.0), Color("#7d5220"))
		canvas.draw_rect(Rect2(cx - 23.0, base_y - 5.0, 46.0, 4.0), Color("#eab853"))
		canvas.draw_rect(Rect2(cx - 4.5, base_y - 32.0, 9.0, 27.0), Color("#b98434"))
		canvas.draw_rect(Rect2(cx - 2.0, base_y - 32.0, 3.0, 27.0), Color("#ffe48c"))
		# Back half of brass ring
		canvas.draw_rect(Rect2(cx - 22.0, base_y - 35.0, 44.0, 4.0), Color("#8a5c22"))

		# Tapered crisp golden waffle cone polygon
		var cone_top_hw: float = 39.0
		var tip_y: float = base_y - 10.0
		var cone_outline := PackedVector2Array([
			Vector2(cx - cone_top_hw - 2.0, rim_y),
			Vector2(cx + cone_top_hw + 2.0, rim_y),
			Vector2(cx + 3.0, tip_y + 2.0),
			Vector2(cx - 3.0, tip_y + 2.0),
		])
		canvas.draw_colored_polygon(cone_outline, Color("#572f13"))

		var cone_body := PackedVector2Array([
			Vector2(cx - cone_top_hw, rim_y + 2.0),
			Vector2(cx + cone_top_hw, rim_y + 2.0),
			Vector2(cx + 1.5, tip_y),
			Vector2(cx - 1.5, tip_y),
		])
		canvas.draw_colored_polygon(cone_body, Color("#dfa04a"))

		# Left warm honey highlight & right toasted caramel shade
		var cone_hi := PackedVector2Array([
			Vector2(cx - cone_top_hw + 2.0, rim_y + 2.0),
			Vector2(cx - 4.0, rim_y + 2.0),
			Vector2(cx - 1.0, tip_y - 2.0),
		])
		canvas.draw_colored_polygon(cone_hi, Color("#f5c874"))
		var cone_sh := PackedVector2Array([
			Vector2(cx + 8.0, rim_y + 2.0),
			Vector2(cx + cone_top_hw, rim_y + 2.0),
			Vector2(cx + 1.5, tip_y),
		])
		canvas.draw_colored_polygon(cone_sh, Color("#ba762c"))

		# Crisp diamond cross-hatched waffle pattern clipped cleanly inside cone bounds
		var cone_h: float = maxf(10.0, tip_y - (rim_y + 4.0))
		for row: int in range(1, 7):
			var frac: float = float(row) / 7.0
			var y_pos: float = rim_y + 4.0 + frac * cone_h
			var hw: float = cone_top_hw * (1.0 - frac) - 2.0
			if hw < 4.0:
				continue
			# Diagonal waffle hatch strokes
			var step_x: float = 10.0
			var x_pos: float = cx - hw
			while x_pos <= cx + hw - 4.0:
				var end_y: float = minf(tip_y - 3.0, y_pos + 8.0)
				var end_frac: float = clampf((end_y - (rim_y + 4.0)) / cone_h, 0.0, 1.0)
				var end_hw: float = cone_top_hw * (1.0 - end_frac) - 2.0
				var nx1: float = clampf(x_pos + 7.0, cx - end_hw, cx + end_hw)
				var nx2: float = clampf(x_pos - 7.0, cx - end_hw, cx + end_hw)
				canvas.draw_line(Vector2(x_pos, y_pos), Vector2(nx1, end_y), Color("#8e4f1a", 0.72), 1.4)
				if x_pos - cx > -hw + 5.0:
					canvas.draw_line(Vector2(x_pos, y_pos), Vector2(nx2, end_y), Color("#8e4f1a", 0.65), 1.4)
				x_pos += step_x

		# Rolled golden waffle lip collar at top
		canvas.draw_rect(Rect2(cx - cone_top_hw - 3.0, rim_y - 3.0, (cone_top_hw + 3.0) * 2.0, 7.0), Color("#5c3114"))
		canvas.draw_rect(Rect2(cx - cone_top_hw - 2.0, rim_y - 2.0, (cone_top_hw + 2.0) * 2.0, 5.0), Color("#f4c66c"))
		canvas.draw_rect(Rect2(cx - cone_top_hw, rim_y - 2.0, cone_top_hw * 1.4, 2.0), Color("#ffe9a6"))

		# Front half of brass stand ring hugging cone
		canvas.draw_rect(Rect2(cx - 18.0, base_y - 29.0, 36.0, 5.0), Color("#7d5220"))
		canvas.draw_rect(Rect2(cx - 17.0, base_y - 28.0, 34.0, 3.0), Color("#f6ca63"))

	func _draw_crystal_cup(canvas: Control, cx: float, base_y: float, rim_y: float) -> void:
		# Footed ice-crystal goblet base
		var foot_out := PackedVector2Array([
			Vector2(cx - 32.0, base_y),
			Vector2(cx + 32.0, base_y),
			Vector2(cx + 25.0, base_y - 9.0),
			Vector2(cx - 25.0, base_y - 9.0),
		])
		canvas.draw_colored_polygon(foot_out, Color("#3a6a91"))
		var foot_in := PackedVector2Array([
			Vector2(cx - 29.0, base_y - 1.0),
			Vector2(cx + 29.0, base_y - 1.0),
			Vector2(cx + 23.0, base_y - 8.0),
			Vector2(cx - 23.0, base_y - 8.0),
		])
		canvas.draw_colored_polygon(foot_in, Color("#b9ebff"))
		canvas.draw_rect(Rect2(cx - 23.0, base_y - 7.0, 21.0, 2.0), Color("#f2fcff"))

		# Fluted crystal stem + golden collar knop
		canvas.draw_rect(Rect2(cx - 7.0, base_y - 38.0, 14.0, 30.0), Color("#4277a0"))
		canvas.draw_rect(Rect2(cx - 6.0, base_y - 38.0, 12.0, 30.0), Color("#a9e5ff"))
		canvas.draw_rect(Rect2(cx - 3.5, base_y - 37.0, 3.5, 28.0), Color("#effcff"))
		_draw_soft_ellipse(canvas, Vector2(cx, base_y - 23.0), 10.5, 5.0, Color("#e4b24e"), 14)
		_draw_soft_ellipse(canvas, Vector2(cx - 2.0, base_y - 24.0), 4.5, 2.2, Color("#fff2a8"), 10)

		# Wide faceted glacial crystal bowl
		var bowl_out := PackedVector2Array([
			Vector2(cx - 50.0, rim_y),
			Vector2(cx + 50.0, rim_y),
			Vector2(cx + 40.0, rim_y + 34.0),
			Vector2(cx + 18.0, base_y - 36.0),
			Vector2(cx - 18.0, base_y - 36.0),
			Vector2(cx - 40.0, rim_y + 34.0),
		])
		canvas.draw_colored_polygon(bowl_out, Color("#386b94"))

		var bowl_glass := PackedVector2Array([
			Vector2(cx - 47.0, rim_y + 2.0),
			Vector2(cx + 47.0, rim_y + 2.0),
			Vector2(cx + 38.0, rim_y + 33.0),
			Vector2(cx + 16.0, base_y - 38.0),
			Vector2(cx - 16.0, base_y - 38.0),
			Vector2(cx - 38.0, rim_y + 33.0),
		])
		canvas.draw_colored_polygon(bowl_glass, Color("#95dbfa", 0.90))

		# Translucent faceted crystal ribs & bright specular glints
		var facet_l := PackedVector2Array([
			Vector2(cx - 41.0, rim_y + 4.0),
			Vector2(cx - 18.0, rim_y + 4.0),
			Vector2(cx - 9.0, base_y - 39.0),
			Vector2(cx - 30.0, rim_y + 31.0),
		])
		canvas.draw_colored_polygon(facet_l, Color("#ddf7ff", 0.85))
		var facet_c := PackedVector2Array([
			Vector2(cx - 9.0, rim_y + 5.0),
			Vector2(cx + 9.0, rim_y + 5.0),
			Vector2(cx + 6.0, base_y - 40.0),
			Vector2(cx - 6.0, base_y - 40.0),
		])
		canvas.draw_colored_polygon(facet_c, Color("#c7f0ff", 0.65))
		var facet_r := PackedVector2Array([
			Vector2(cx + 18.0, rim_y + 4.0),
			Vector2(cx + 41.0, rim_y + 4.0),
			Vector2(cx + 31.0, rim_y + 31.0),
			Vector2(cx + 12.0, base_y - 39.0),
		])
		canvas.draw_colored_polygon(facet_r, Color("#6ab7e2", 0.68))

		# Scalloped golden filigree rim on the crystal goblet
		canvas.draw_rect(Rect2(cx - 51.0, rim_y - 2.0, 102.0, 5.0), Color("#b47f2d"))
		canvas.draw_rect(Rect2(cx - 50.0, rim_y - 1.0, 100.0, 3.0), Color("#ffe288"))
		# Tiny crystal twinkle on goblet side
		_draw_sparkle_4pt(canvas, Vector2(cx - 32.0, rim_y + 16.0), 3.2, Color("#ffffff"), Color("#d2f8ff"))

	func _draw_icecream_scoop(
		canvas: Control,
		center: Vector2,
		rad: float,
		base_c: Color,
		light_c: Color,
		dark_c: Color,
		with_ruffle: bool
	) -> void:
		var outline_c: Color = dark_c.darkened(0.36)
		canvas.draw_circle(center, rad + 2.0, outline_c)
		canvas.draw_circle(center, rad, dark_c)
		canvas.draw_circle(Vector2(center.x - rad * 0.06, center.y - rad * 0.08), rad * 0.90, base_c)
		# Soft fluffy creamy dome highlight on upper-left
		_draw_soft_ellipse(canvas, Vector2(center.x - rad * 0.24, center.y - rad * 0.28), rad * 0.56, rad * 0.44, light_c, 18)
		# Crisp bright specular crescent dot
		_draw_soft_ellipse(canvas, Vector2(center.x - rad * 0.36, center.y - rad * 0.38), rad * 0.22, rad * 0.14, Color(1.0, 1.0, 1.0, 0.72), 12)
		# Subtle swirled whip ridge curves
		canvas.draw_arc(Vector2(center.x, center.y + rad * 0.10), rad * 0.62, PI * 1.15, PI * 1.78, 12, Color(light_c.r, light_c.g, light_c.b, 0.55), 1.8)
		if with_ruffle:
			# Scalloped bottom skirt puffs hugging the vessel rim
			for k: int in range(-2, 3):
				var rx: float = center.x + float(k) * (rad * 0.44)
				var ry: float = center.y + rad * 0.62
				canvas.draw_circle(Vector2(rx, ry), rad * 0.28 + 1.5, outline_c)
				canvas.draw_circle(Vector2(rx, ry), rad * 0.28, base_c)
				canvas.draw_circle(Vector2(rx - 1.5, ry - 1.5), rad * 0.16, light_c)

	func _draw_syrup_glaze(
		canvas: Control,
		top_center: Vector2,
		top_r: float,
		puff: float,
		syrup_c: Color,
		syrup_hi: Color
	) -> void:
		var glaze_dark: Color = syrup_c.darkened(0.28)
		# Glossy cap curving across the upper crown of the top scoop
		_draw_soft_ellipse(
			canvas,
			Vector2(top_center.x, top_center.y - top_r * 0.42),
			top_r * 0.84,
			top_r * 0.46,
			glaze_dark,
			20
		)
		_draw_soft_ellipse(
			canvas,
			Vector2(top_center.x, top_center.y - top_r * 0.46),
			top_r * 0.78,
			top_r * 0.40,
			syrup_c,
			20
		)
		# 5 sculpted glossy syrup drips cascading down the scoop
		var drips: Array[Array] = [
			[-0.64, 0.56, 4.6],
			[-0.32, 0.92, 5.2],
			[0.02, 0.72, 4.8],
			[0.34, 1.04, 5.0],
			[0.64, 0.54, 4.4],
		]
		for d: Array in drips:
			var dx: float = top_center.x + float(d[0]) * top_r
			var dlen: float = float(d[1]) * top_r
			var dw: float = float(d[2]) * puff
			var sy0: float = top_center.y - top_r * 0.34
			var sy1: float = sy0 + dlen
			canvas.draw_line(Vector2(dx, sy0), Vector2(dx, sy1), glaze_dark, dw + 2.0)
			canvas.draw_circle(Vector2(dx, sy1), (dw + 2.0) * 0.5, glaze_dark)
			canvas.draw_line(Vector2(dx, sy0), Vector2(dx, sy1), syrup_c, dw)
			canvas.draw_circle(Vector2(dx, sy1), dw * 0.5, syrup_c)
			# Crisp white syrup shine drop
			canvas.draw_circle(Vector2(dx - dw * 0.18, sy1 - dw * 0.12), maxf(1.2, dw * 0.22), Color(1.0, 1.0, 1.0, 0.85))

		# Upper curved syrup highlight
		_draw_soft_ellipse(
			canvas,
			Vector2(top_center.x - top_r * 0.24, top_center.y - top_r * 0.58),
			top_r * 0.34,
			top_r * 0.14,
			Color(syrup_hi.r, syrup_hi.g, syrup_hi.b, 0.82),
			14
		)

		# Mint syrup extra frosty sparks
		if flavor_id == "mint":
			for mi: int in range(4):
				var ma: float = clock * 2.4 + float(mi) * 1.6
				var mx: float = top_center.x + cos(ma) * (top_r * 0.95)
				var my: float = top_center.y + sin(ma * 1.2) * (top_r * 0.55)
				_draw_sparkle_4pt(canvas, Vector2(mx, my), 2.5, Color("#b8fff4"), Color.WHITE)

	func _draw_snowflake_wafer(canvas: Control, pos: Vector2, puff: float) -> void:
		var r: float = 15.0 * puff
		# Soft frost glow around the crisp wafer
		canvas.draw_circle(pos, r + 4.0, Color(0.68, 0.95, 1.0, 0.28 + 0.10 * sin(clock * 3.5)))
		# Hexagonal toasted-frost wafer disc
		var outer := PackedVector2Array()
		var inner := PackedVector2Array()
		for i: int in range(6):
			var a: float = -0.35 + TAU * float(i) / 6.0
			outer.append(Vector2(pos.x + cos(a) * (r + 1.5), pos.y + sin(a) * (r + 1.5)))
			inner.append(Vector2(pos.x + cos(a) * r, pos.y + sin(a) * r))
		canvas.draw_colored_polygon(outer, Color("#734521"))
		canvas.draw_colored_polygon(inner, Color("#f4d799"))
		canvas.draw_circle(pos, r * 0.78, Color("#e8f9ff"))
		# Glowing 6-arm snowflake emblem embossed on wafer
		_draw_snowflake_6arm(canvas, pos, r * 0.62, Color("#4bc8ec"), 1.6)
		_draw_snowflake_6arm(canvas, pos, r * 0.45, Color("#ffffff"), 1.0)

	func _draw_pine_nuts_topping(canvas: Control, cx: float, top_y: float, lower_y: float, puff: float) -> void:
		# Fresh green cedar needles tucked beside the snowflake wafer
		var nbase := Vector2(cx + 15.0 * puff, top_y - 18.0 * puff)
		canvas.draw_line(nbase, nbase + Vector2(18.0 * puff, -16.0 * puff), Color("#2d6e46"), 2.5)
		canvas.draw_line(nbase, nbase + Vector2(23.0 * puff, -8.0 * puff), Color("#46995e"), 2.0)
		canvas.draw_line(nbase, nbase + Vector2(11.0 * puff, -22.0 * puff), Color("#46995e"), 2.0)

		# 9 toasted golden teardrop pine nuts nestled across the scoops
		var nuts: Array[Array] = [
			[-14.0, -14.0, -0.4],
			[4.0, -17.0, 0.3],
			[-22.0, 4.0, -0.6],
			[-4.0, -2.0, 0.2],
			[15.0, -3.0, 0.5],
			[-26.0, 26.0, -0.3],
			[-8.0, 24.0, 0.4],
			[12.0, 25.0, -0.2],
			[25.0, 24.0, 0.5],
		]
		for n: Array in nuts:
			var nx: float = cx + float(n[0]) * puff
			var ny: float = (top_y + float(n[1]) * puff) if float(n[1]) < 15.0 else (lower_y + (float(n[1]) - 24.0) * puff)
			var ang: float = float(n[2])
			var dir := Vector2(cos(ang), sin(ang))
			var perp := Vector2(-dir.y, dir.x)
			var tip := Vector2(nx, ny) + dir * (4.8 * puff)
			var back := Vector2(nx, ny) - dir * (4.2 * puff)
			var poly := PackedVector2Array([
				tip,
				Vector2(nx, ny) + perp * (3.0 * puff),
				back,
				Vector2(nx, ny) - perp * (3.0 * puff),
			])
			canvas.draw_colored_polygon(poly, Color("#734219"))
			var inner := PackedVector2Array([
				Vector2(nx, ny) + dir * (3.2 * puff),
				Vector2(nx, ny) + perp * (2.1 * puff),
				Vector2(nx, ny) - dir * (3.0 * puff),
				Vector2(nx, ny) - perp * (2.1 * puff),
			])
			canvas.draw_colored_polygon(inner, Color("#f5d28e"))
			canvas.draw_circle(Vector2(nx, ny) - dir * (1.2 * puff), 1.3 * puff, Color("#fff5d2"))
			canvas.draw_circle(tip, 1.1 * puff, Color("#562d10"))

	func _draw_stardust_topping(canvas: Control, cx: float, top_y: float, lower_y: float, puff: float) -> void:
		var stars: Array[Array] = [
			[-15.0, -15.0, Color("#ffe86e"), 4.2],
			[5.0, -18.0, Color("#a6f6ff"), 4.4],
			[16.0, -4.0, Color("#e4b4ff"), 3.8],
			[-4.0, -3.0, Color("#ffe86e"), 4.6],
			[-20.0, 5.0, Color("#a6f6ff"), 3.8],
			[-25.0, 24.0, Color("#e4b4ff"), 4.0],
			[-8.0, 26.0, Color("#ffe86e"), 4.4],
			[10.0, 25.0, Color("#a6f6ff"), 4.0],
			[25.0, 22.0, Color("#ffe86e"), 3.8],
		]
		for i: int in range(stars.size()):
			var st: Array = stars[i]
			var sx: float = cx + float(st[0]) * puff
			var sy: float = (top_y + float(st[1]) * puff) if float(st[1]) < 15.0 else (lower_y + (float(st[1]) - 24.0) * puff)
			var tw: float = 0.78 + 0.22 * sin(clock * 5.0 + float(i) * 1.1)
			var col: Color = st[2] as Color
			var arm: float = float(st[3]) * puff * tw
			canvas.draw_circle(Vector2(sx, sy), maxf(2.0, arm * 0.55), Color(0.24, 0.14, 0.36, 0.45))
			_draw_sparkle_4pt(canvas, Vector2(sx, sy), arm, col, Color.WHITE)

		# Orbiting magical sugar-star motes
		for k: int in range(5):
			var ang: float = clock * 1.8 + float(k) * (TAU / 5.0)
			var ox: float = cx + cos(ang) * (42.0 * puff)
			var oy: float = top_y + 4.0 + sin(ang * 1.5) * (24.0 * puff)
			var oc: Color = Color("#ffe97d") if (k % 2 == 0) else Color("#b6f6ff")
			_draw_sparkle_4pt(canvas, Vector2(ox, oy), 2.8, oc, Color.WHITE)

	func _draw_berry_topping(canvas: Control, cx: float, crown_y: float, lower_y: float, puff: float) -> void:
		# Two fresh emerald mint leaves under the crown berry
		var l_leaf := PackedVector2Array([
			Vector2(cx - 2.0, crown_y + 6.0 * puff),
			Vector2(cx - 18.0 * puff, crown_y + 1.0 * puff),
			Vector2(cx - 13.0 * puff, crown_y + 11.0 * puff),
		])
		var r_leaf := PackedVector2Array([
			Vector2(cx + 2.0, crown_y + 6.0 * puff),
			Vector2(cx + 18.0 * puff, crown_y + 1.0 * puff),
			Vector2(cx + 13.0 * puff, crown_y + 11.0 * puff),
		])
		canvas.draw_colored_polygon(l_leaf, Color("#297343"))
		canvas.draw_colored_polygon(r_leaf, Color("#3a9858"))

		# Plump glossy ruby berry perched right on the very top peak
		var br: float = 10.0 * puff
		canvas.draw_circle(Vector2(cx, crown_y), br + 1.8, Color("#6b142d"))
		canvas.draw_circle(Vector2(cx, crown_y), br, Color("#e42c5c"))
		canvas.draw_circle(Vector2(cx - br * 0.18, crown_y - br * 0.16), br * 0.72, Color("#ff5b84"))
		# Tiny golden seeds & sunlit gloss dot
		canvas.draw_circle(Vector2(cx - br * 0.34, crown_y - br * 0.32), br * 0.24, Color("#fff2f6"))
		canvas.draw_rect(Rect2(cx + 2.0, crown_y - 1.0, 2.0, 2.0), Color("#ffe48a"))
		canvas.draw_rect(Rect2(cx - 4.0, crown_y + 3.0, 2.0, 2.0), Color("#ffe48a"))
		canvas.draw_rect(Rect2(cx + 3.0, crown_y + 4.0, 2.0, 2.0), Color("#ffe48a"))

		# Two cute accent berries tucked into the lower scoops
		for side: float in [-1.0, 1.0]:
			var bx: float = cx + side * 22.0 * puff
			var by: float = lower_y - 2.0 * puff
			canvas.draw_circle(Vector2(bx, by), 5.6 * puff, Color("#6b142d"))
			canvas.draw_circle(Vector2(bx, by), 4.4 * puff, Color("#e42c5c"))
			canvas.draw_circle(Vector2(bx - 1.4, by - 1.4), 1.6 * puff, Color("#ffd6e4"))

	func _draw_snowflakes(canvas: Control, w: float, h: float, back_only: bool) -> void:
		for i: int in range(snowflakes.size()):
			var is_back: bool = (i % 2 == 0)
			if is_back != back_only:
				continue
			var sf: Dictionary = snowflakes[i]
			var sx: float = float(sf.get("x", 0.5)) * w
			var sy: float = float(sf.get("y", 0.3)) * h
			var kind: int = int(sf.get("kind", 0))
			var rad: float = float(sf.get("rad", 3.0))
			var alpha: float = (0.45 if is_back else 0.85) * (0.75 + 0.25 * sin(clock * 2.8 + float(sf.get("phase", 0.0))))
			var col := Color(0.90, 0.98, 1.0, alpha)
			if kind == 0:
				canvas.draw_rect(Rect2(floorf(sx), floorf(sy), 2.0, 2.0), col)
			elif kind == 1:
				_draw_sparkle_4pt(canvas, Vector2(sx, sy), rad * 0.75, col, Color(1.0, 1.0, 1.0, alpha))
			else:
				_draw_snowflake_6arm(canvas, Vector2(sx, sy), rad, col, 1.1)

	func _draw_burst_particles(canvas: Control) -> void:
		for p: Dictionary in burst_particles:
			var life: float = float(p.get("life", 0.0))
			var mlife: float = maxf(0.01, float(p.get("max_life", 1.0)))
			var a: float = clampf(life / mlife, 0.0, 1.0)
			var pos: Vector2 = p.get("pos", Vector2.ZERO) as Vector2
			var col: Color = p.get("col", Color.WHITE) as Color
			col.a *= a
			var sz: float = float(p.get("sz", 3.0))
			var kind: int = int(p.get("kind", 0))
			if kind == 2:
				_draw_pixel_heart(canvas, pos, maxf(1.0, sz * 0.38), col)
			elif kind == 1:
				_draw_sparkle_4pt(canvas, pos, sz, col, Color(1.0, 1.0, 1.0, a))
			else:
				_draw_snowflake_6arm(canvas, pos, sz, col, 1.2)

	func _draw_vertical_frost_meter(canvas: Control, w: float, h: float) -> void:
		var r: Rect2 = _get_meter_rect(w, h)
		var active_alpha: float = 1.0 if is_churning else 0.72

		# Soft outer aura when churning in sweet zone
		if is_churning and is_in_zone:
			var pulse: float = 0.5 + 0.5 * sin(clock * 9.0)
			canvas.draw_rect(
				Rect2(r.position.x - 4.0, r.position.y - 4.0, r.size.x + 8.0, r.size.y + 8.0),
				Color(0.45, 0.95, 1.0, 0.24 + 0.14 * pulse)
			)

		# Ornate frost-glass tube frame
		canvas.draw_rect(Rect2(r.position.x - 2.0, r.position.y - 2.0, r.size.x + 4.0, r.size.y + 4.0), Color(0.28, 0.17, 0.09, active_alpha))
		canvas.draw_rect(r, Color(0.08, 0.14, 0.24, 0.90 * active_alpha))

		# Subtle crystal tick notches along inside glass
		for ti: int in range(1, 10):
			var ty: float = r.position.y + r.size.y * (float(ti) / 10.0)
			canvas.draw_rect(Rect2(r.position.x + 2.0, floorf(ty), 5.0, 1.0), Color(0.64, 0.88, 1.0, 0.30 * active_alpha))

		# Shimmering cyan-and-gold «Воздушный пломбир» Sweet Zone
		var z_top_norm: float = clampf(zone_center + zone_half_h, 0.0, 1.0)
		var z_bot_norm: float = clampf(zone_center - zone_half_h, 0.0, 1.0)
		var zy0: float = r.position.y + (1.0 - z_top_norm) * r.size.y
		var zy1: float = r.position.y + (1.0 - z_bot_norm) * r.size.y
		var zh: float = maxf(8.0, zy1 - zy0)
		var zone_rect := Rect2(r.position.x + 2.0, zy0, r.size.x - 4.0, zh)

		var zone_fill := Color(0.32, 0.88, 0.98, (0.58 if is_in_zone else 0.36) * active_alpha)
		canvas.draw_rect(zone_rect, zone_fill)
		# Golden center resonance strip inside sweet zone
		var mid_band := Rect2(zone_rect.position.x + 2.0, zy0 + zh * 0.28, zone_rect.size.x - 4.0, zh * 0.44)
		canvas.draw_rect(mid_band, Color(1.0, 0.88, 0.42, (0.52 if is_in_zone else 0.24) * active_alpha))
		# Glowing gold brackets top & bottom of sweet zone
		var z_border_col := Color(1.0, 0.88, 0.40, (0.98 if is_in_zone else 0.78) * active_alpha)
		canvas.draw_rect(Rect2(r.position.x, zy0, r.size.x, 3.0), z_border_col)
		canvas.draw_rect(Rect2(r.position.x, zy1 - 3.0, r.size.x, 3.0), z_border_col)
		canvas.draw_rect(zone_rect, Color(0.75, 0.98, 1.0, 0.78 * active_alpha), false, 1.0)

		# Gold-wood endcaps top & bottom of tube
		canvas.draw_rect(Rect2(r.position.x - 4.0, r.position.y - 6.0, r.size.x + 8.0, 7.0), Color("#b47f2d"))
		canvas.draw_rect(Rect2(r.position.x - 3.0, r.position.y - 5.0, r.size.x + 6.0, 3.0), Color("#ffe388"))
		canvas.draw_rect(Rect2(r.position.x - 4.0, r.end.y - 1.0, r.size.x + 8.0, 7.0), Color("#b47f2d"))
		canvas.draw_rect(Rect2(r.position.x - 3.0, r.end.y, r.size.x + 6.0, 3.0), Color("#ffe388"))

		# Floating Glowing Snowflake Marker
		var my: float = r.position.y + (1.0 - clampf(marker_pos, 0.0, 1.0)) * r.size.y
		var mx: float = r.position.x + r.size.x * 0.5
		if is_churning and is_holding:
			# Tactile upward frost-lift chevrons beneath the snowflake
			var lift_col := Color(0.68, 0.98, 1.0, 0.85)
			canvas.draw_line(Vector2(mx - 6.0, my + 13.0), Vector2(mx, my + 8.0), lift_col, 2.0)
			canvas.draw_line(Vector2(mx + 6.0, my + 13.0), Vector2(mx, my + 8.0), lift_col, 2.0)

		var halo_c := Color(1.0, 0.92, 0.48, 0.52) if (is_churning and is_in_zone) else Color(0.56, 0.94, 1.0, 0.36 * active_alpha)
		canvas.draw_circle(Vector2(mx, my), 12.5, halo_c)
		canvas.draw_circle(Vector2(mx, my), 8.5, Color(0.14, 0.25, 0.42, 0.85 * active_alpha))
		var sf_col := Color("#fff8c6") if (is_churning and is_in_zone) else Color(0.86, 0.98, 1.0, active_alpha)
		_draw_snowflake_6arm(canvas, Vector2(mx, my), 8.5, sf_col, 1.8)
		canvas.draw_circle(Vector2(mx, my), 2.2, Color.WHITE)

		# Glass specular reflection bar down left edge of tube
		canvas.draw_rect(Rect2(r.position.x + 3.0, r.position.y + 4.0, 2.0, r.size.y - 8.0), Color(1.0, 1.0, 1.0, 0.22 * active_alpha))

	func _draw_fluffiness_bar(canvas: Control, w: float, h: float) -> void:
		var br: Rect2 = _get_fluff_bar_rect(w, h)
		# Dark recessed trough + gold border
		canvas.draw_rect(Rect2(br.position.x - 2.0, br.position.y - 2.0, br.size.x + 4.0, br.size.y + 4.0), Color("#26150c"))
		canvas.draw_rect(br, Color("#182133"))

		# Shimmering progress fill (icy cyan -> pearly cream -> royal gold at 90%+)
		var fill_ratio: float = clampf(fluffiness, 0.0, 1.0)
		var fill_w: float = floorf((br.size.x - 4.0) * fill_ratio)
		if fill_w >= 2.0:
			var fill_rect := Rect2(br.position.x + 2.0, br.position.y + 2.0, fill_w, br.size.y - 4.0)
			var base_fill: Color = Color("#5ad8f2")
			var top_fill: Color = Color("#c8f8ff")
			if fill_ratio >= STAR_3_THRESHOLD:
				base_fill = Color("#f2be42")
				top_fill = Color("#fff4a8")
			elif fill_ratio >= STAR_2_THRESHOLD:
				base_fill = Color("#72e8cf")
				top_fill = Color("#d8fff4")
			canvas.draw_rect(fill_rect, base_fill)
			canvas.draw_rect(Rect2(fill_rect.position.x, fill_rect.position.y, fill_rect.size.x, 5.0), top_fill)
			# Sweeping animated frost gleam
			var gleam_x: float = fill_rect.position.x + fmod(clock * 110.0, maxf(24.0, fill_rect.size.x + 28.0)) - 14.0
			var gx0: float = clampf(gleam_x, fill_rect.position.x, fill_rect.end.x)
			var gx1: float = clampf(gleam_x + 12.0, fill_rect.position.x, fill_rect.end.x)
			if gx1 - gx0 > 1.0:
				canvas.draw_rect(Rect2(gx0, fill_rect.position.y, gx1 - gx0, fill_rect.size.y), Color(1.0, 1.0, 1.0, 0.34))

		# Threshold ticks at 40% (★), 72% (★★), 90% (★★★)
		for thresh: float in [STAR_1_THRESHOLD, STAR_2_THRESHOLD, STAR_3_THRESHOLD]:
			var tx: float = floorf(br.position.x + br.size.x * thresh)
			var reached: bool = fill_ratio >= thresh
			var tcol: Color = Color("#ffe775") if reached else Color(0.82, 0.90, 1.0, 0.55)
			canvas.draw_rect(Rect2(tx - 1.0, br.position.y - 2.0, 2.0, br.size.y + 4.0), tcol)

		# Gold frame border around bar
		canvas.draw_rect(br, Color("#c99944"), false, 1.5)

	# ------------------------------------------------------------------
	# LAYER 2: RAZOR-SHARP LINEAR TRUETYPE OVERLAY LABELS
	# ------------------------------------------------------------------
	func _draw_stage_text(canvas: Control) -> void:
		var w: float = canvas.size.x
		var h: float = canvas.size.y
		if w <= 8.0 or h <= 8.0:
			return

		var bold_font: Font = PopuhovoTheme.get_bold_font()
		var body_font: Font = PopuhovoTheme.get_body_font()
		if bold_font == null:
			return

		# Top floating header badge (clear of the vertical tube on the left)
		var hdr_text: String = "❄ Лавка снежного пломбира Снежинки"
		var hdr_col: Color = Color("#FFF7DE")
		if is_churning:
			hdr_text = "❄ Взбиваем пломбир! Осталось %.1f с" % maxf(0.0, churn_time_left)
			hdr_col = Color("#FFE97D") if is_in_zone else Color("#D8F6FF")
		elif not crafted_banner.is_empty():
			hdr_text = crafted_banner
			hdr_col = Color("#FFE97D")

		var hdr_bg := Rect2(56.0, 7.0, w - 68.0, 23.0)
		canvas.draw_rect(hdr_bg, Color(0.10, 0.15, 0.27, 0.82))
		canvas.draw_rect(hdr_bg, Color(0.76, 0.88, 1.0, 0.45), false, 1.0)
		canvas.draw_string(
			bold_font,
			Vector2(hdr_bg.position.x + 8.0, hdr_bg.position.y + 16.0),
			hdr_text,
			HORIZONTAL_ALIGNMENT_LEFT,
			hdr_bg.size.x - 16.0,
			13,
			hdr_col
		)

		# Sweet-zone callout tag next to the vertical frost tube
		var mr: Rect2 = _get_meter_rect(w, h)
		var zy_mid: float = clampf(
			mr.position.y + (1.0 - zone_center) * mr.size.y,
			mr.position.y + 16.0,
			mr.end.y - 16.0
		)
		var tag_w: float = 138.0
		var tag_h: float = 20.0
		var tag_rect := Rect2(mr.end.x + 6.0, floorf(zy_mid - tag_h * 0.5), tag_w, tag_h)
		var tag_alpha: float = 0.92 if is_churning else 0.72
		canvas.draw_rect(tag_rect, Color(0.10, 0.18, 0.30, 0.82 * tag_alpha))
		var tag_border: Color = Color(1.0, 0.88, 0.42, tag_alpha) if (is_churning and is_in_zone) else Color(0.55, 0.88, 0.98, 0.78 * tag_alpha)
		canvas.draw_rect(tag_rect, tag_border, false, 1.0)
		var tag_txt_col: Color = Color("#FFF4B2") if (is_churning and is_in_zone) else Color(0.84, 0.97, 1.0, tag_alpha)
		canvas.draw_string(
			bold_font,
			Vector2(tag_rect.position.x + 5.0, tag_rect.position.y + 14.0),
			"◀ Воздушный пломбир",
			HORIZONTAL_ALIGNMENT_LEFT,
			tag_w - 8.0,
			11,
			tag_txt_col
		)

		# Bottom «Пышность пломбира» bar header + live percentage / recipe caption
		var br: Rect2 = _get_fluff_bar_rect(w, h)
		var pct: int = int(round(clampf(fluffiness, 0.0, 1.0) * 100.0))
		canvas.draw_string(
			bold_font,
			Vector2(br.position.x, br.position.y - 6.0),
			"Пышность пломбира",
			HORIZONTAL_ALIGNMENT_LEFT,
			170.0,
			12,
			Color("#FFEBC2")
		)

		var right_txt: String = recipe_caption
		var right_col: Color = Color("#E8F6FF")
		if is_churning or fluffiness > 0.005:
			var tier_str: String = ""
			if fluffiness >= STAR_3_THRESHOLD:
				tier_str = " · ★★★ Королевский сорт!"
				right_col = Color("#FFE875")
			elif fluffiness >= STAR_2_THRESHOLD:
				tier_str = " · ★★ Воздушный"
				right_col = Color("#A8FFEE")
			elif fluffiness >= STAR_1_THRESHOLD:
				tier_str = " · ★ Снежный"
				right_col = Color("#C4EEFF")
			right_txt = "%d%%%s" % [pct, tier_str]

		canvas.draw_string(
			bold_font,
			Vector2(br.position.x + 150.0, br.position.y - 6.0),
			right_txt,
			HORIZONTAL_ALIGNMENT_RIGHT,
			br.size.x - 150.0,
			12,
			right_col
		)

		# Crisp threshold labels directly beneath the bar (40% ★, 72% ★★, 90% ★★★)
		var foot_font: Font = body_font if body_font != null else bold_font
		var foot_y: float = br.end.y + 14.0
		var m1_x: float = br.position.x + br.size.x * STAR_1_THRESHOLD
		var m2_x: float = br.position.x + br.size.x * STAR_2_THRESHOLD
		var m3_x: float = br.position.x + br.size.x * STAR_3_THRESHOLD
		canvas.draw_string(
			foot_font,
			Vector2(m1_x - 26.0, foot_y),
			"★ 40%",
			HORIZONTAL_ALIGNMENT_CENTER,
			52.0,
			11,
			Color("#FFE875") if fluffiness >= STAR_1_THRESHOLD else Color("#D5C9B6")
		)
		canvas.draw_string(
			foot_font,
			Vector2(m2_x - 30.0, foot_y),
			"★★ 72%",
			HORIZONTAL_ALIGNMENT_CENTER,
			60.0,
			11,
			Color("#FFE875") if fluffiness >= STAR_2_THRESHOLD else Color("#D5C9B6")
		)
		canvas.draw_string(
			foot_font,
			Vector2(m3_x - 36.0, foot_y),
			"★★★ 90%",
			HORIZONTAL_ALIGNMENT_CENTER,
			72.0,
			11,
			Color("#FFE875") if fluffiness >= STAR_3_THRESHOLD else Color("#D5C9B6")
		)

	# ------------------------------------------------------------------
	# DRAWING PRIMITIVES
	# ------------------------------------------------------------------
	func _draw_soft_ellipse(canvas: Control, center: Vector2, rx: float, ry: float, col: Color, segs: int = 20) -> void:
		if rx <= 0.3 or ry <= 0.3 or col.a <= 0.002:
			return
		var pts := PackedVector2Array()
		pts.resize(segs)
		for i: int in range(segs):
			var a: float = TAU * float(i) / float(segs)
			pts[i] = Vector2(center.x + cos(a) * rx, center.y + sin(a) * ry)
		canvas.draw_colored_polygon(pts, col)

	func _draw_sparkle_4pt(canvas: Control, center: Vector2, arm: float, col: Color, core: Color) -> void:
		var cx: float = floorf(center.x)
		var cy: float = floorf(center.y)
		var h: float = maxf(1.5, floorf(arm))
		canvas.draw_rect(Rect2(cx - 1.0, cy - h, 2.0, h * 2.0), col)
		canvas.draw_rect(Rect2(cx - h, cy - 1.0, h * 2.0, 2.0), col)
		canvas.draw_rect(Rect2(cx - 1.0, cy - 1.0, 2.0, 2.0), core)

	func _draw_snowflake_6arm(canvas: Control, center: Vector2, rad: float, col: Color, width: float = 1.4) -> void:
		for i: int in range(3):
			var a: float = float(i) * (PI / 3.0)
			var d := Vector2(cos(a) * rad, sin(a) * rad)
			canvas.draw_line(center - d, center + d, col, width)

	func _draw_pixel_heart(canvas: Control, center: Vector2, u: float, col: Color) -> void:
		var cx: float = floorf(center.x)
		var cy: float = floorf(center.y)
		var s: float = maxf(1.0, floorf(u))
		canvas.draw_rect(Rect2(cx - 2.0 * s, cy - 2.0 * s, 2.0 * s, 2.0 * s), col)
		canvas.draw_rect(Rect2(cx + 1.0 * s, cy - 2.0 * s, 2.0 * s, 2.0 * s), col)
		canvas.draw_rect(Rect2(cx - 3.0 * s, cy - 1.0 * s, 7.0 * s, 2.0 * s), col)
		canvas.draw_rect(Rect2(cx - 2.0 * s, cy + 1.0 * s, 5.0 * s, 1.0 * s), col)
		canvas.draw_rect(Rect2(cx - 1.0 * s, cy + 2.0 * s, 3.0 * s, 1.0 * s), col)
		canvas.draw_rect(Rect2(cx, cy + 3.0 * s, 1.0 * s, 1.0 * s), col)


# ==============================================================================
# STATE & UI REFERENCES
# ==============================================================================

var _tex_cache: Dictionary = {}
var _swatch_cache: Dictionary = {}

var _state: int = ParlorState.IDLE
var _vessel_id: String = "cup"
var _flavor_id: String = "strawberry"
var _topping_id: String = "pine_nuts"
var _order_idx: int = 0

# Churning physics state
var _churn_elapsed: float = 0.0
var _zone_phase: float = 0.0
var _marker_pos: float = 0.50
var _marker_vel: float = 0.0
var _zone_center: float = 0.52
var _fluffiness: float = 0.0
var _chime_cd: float = 0.0
var _chime_step: int = 0

var _space_held: bool = false
var _btn_held: bool = false
var _stage_held: bool = false
var _is_holding_churn: bool = false

# Crafted & presentation state
var _last_crafted: Dictionary = {}
var _last_presented: bool = false
var _next_guest_timer: float = 0.0
var _session_crafted_count: int = 0

# UI nodes
var _stage_canvas: IceCreamStageCanvas
var _order_card: PanelContainer
var _portrait_img: TextureRect
var _order_name_lbl: Label
var _order_quote_lbl: Label
var _match_pill_panel: PanelContainer
var _match_pill_lbl: Label
var _cycle_guest_btn: Button

var _vessel_btns: Dictionary = {}
var _flavor_btns: Dictionary = {}
var _topping_btns: Dictionary = {}

var _churn_btn: Button
var _result_box: PanelContainer
var _result_title_lbl: Label
var _result_desc_lbl: Label
var _result_actions_row: HBoxContainer
var _serve_guest_btn: Button
var _nest_table_btn: Button


# ==============================================================================
# LIFECYCLE
# ==============================================================================

func _init() -> void:
	name = "IceCreamParlorTab"
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("margin_left", 5)
	add_theme_constant_override("margin_right", 5)
	add_theme_constant_override("margin_top", 3)
	add_theme_constant_override("margin_bottom", 3)


func _ready() -> void:
	_build_ui()
	refresh_tab()


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and not visible:
		_clear_all_holds()
		if _state == ParlorState.CHURNING:
			_cancel_churn_to_idle()


func _process(delta: float) -> void:
	if not visible or not is_visible_in_tree():
		return

	if _next_guest_timer > 0.0:
		_next_guest_timer = maxf(0.0, _next_guest_timer - delta)
		if _next_guest_timer <= 0.0:
			_advance_to_next_order()

	if _state == ParlorState.CHURNING:
		_step_churn_minigame(delta)

	if _stage_canvas != null:
		_stage_canvas.step_visuals(delta)


# ==============================================================================
# PUBLIC API
# ==============================================================================

func refresh_tab() -> void:
	_clear_all_holds()
	if _state == ParlorState.CHURNING:
		_cancel_churn_to_idle()
	_sync_order_ui()
	_sync_builder_pills()
	_sync_action_and_result_ui()
	_sync_stage_state()


func handle_action_key(pressed: bool) -> bool:
	if not visible or not is_visible_in_tree():
		if not pressed and _space_held:
			_space_held = false
			_refresh_hold_state(false)
		return false

	if pressed:
		if _state == ParlorState.CHURNING:
			var was_down: bool = _space_held
			_space_held = true
			if not was_down:
				_refresh_hold_state(true)
			return true
		_start_churning()
		_space_held = true
		_refresh_hold_state(true)
		return true

	if _space_held:
		_space_held = false
		_refresh_hold_state(false)
		return true
	return false


# ==============================================================================
# UI CONSTRUCTION (STRICTLY BUDGETED FOR 930x456 TAB AREA)
# ==============================================================================

func _build_ui() -> void:
	var root_hbox := HBoxContainer.new()
	root_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_hbox.add_theme_constant_override("separation", 10)
	add_child(root_hbox)

	# ------------------------------------------------------------------
	# LEFT SIDE (~510px wide): Live Enchanted Frost Parlor Stage
	# ------------------------------------------------------------------
	var stage_card := PanelContainer.new()
	stage_card.custom_minimum_size = Vector2(510.0, 440.0)
	stage_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage_card.size_flags_stretch_ratio = 1.30
	stage_card.add_theme_stylebox_override("panel", _make_card_style(PATH_CARD_ROYAL, 10, 10, 10, 10))
	root_hbox.add_child(stage_card)

	_stage_canvas = IceCreamStageCanvas.new()
	_stage_canvas.bg_tex = _get_cached_tex(PATH_FROST_HALL_BG)
	_stage_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stage_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_stage_canvas.hold_input_changed.connect(_on_stage_hold_changed)
	stage_card.add_child(_stage_canvas)

	# ------------------------------------------------------------------
	# RIGHT SIDE (~390px wide): Resident Order + Builder Controls + Action
	# ------------------------------------------------------------------
	var right_col := VBoxContainer.new()
	right_col.custom_minimum_size = Vector2(390.0, 440.0)
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.size_flags_stretch_ratio = 1.0
	right_col.add_theme_constant_override("separation", 5)
	root_hbox.add_child(right_col)

	_build_order_card(right_col)
	_build_builder_card(right_col)
	_build_action_result_card(right_col)


func _build_order_card(parent: VBoxContainer) -> void:
	_order_card = PanelContainer.new()
	_order_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_order_card.add_theme_stylebox_override("panel", _make_card_style(PATH_CARD_WOOD, 9, 9, 6, 6))
	parent.add_child(_order_card)

	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 4)
	_order_card.add_child(v)

	var top_row := HBoxContainer.new()
	top_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_theme_constant_override("separation", 8)
	v.add_child(top_row)

	# Framed villager portrait over warm #F6EBD4 parchment inside ui_flock_portrait_frame_gold.png
	var port_root := Control.new()
	port_root.custom_minimum_size = Vector2(74.0, 58.0)
	port_root.size = Vector2(74.0, 58.0)
	port_root.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	port_root.mouse_filter = Control.MOUSE_FILTER_STOP
	port_root.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	port_root.gui_input.connect(_on_portrait_gui_input)
	top_row.add_child(port_root)

	var port_bg := ColorRect.new()
	port_bg.position = Vector2(4.0, 4.0)
	port_bg.size = Vector2(66.0, 50.0)
	port_bg.color = Color("#F6EBD4")
	port_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	port_root.add_child(port_bg)

	var port_clip := Control.new()
	port_clip.position = Vector2(5.0, 4.0)
	port_clip.size = Vector2(64.0, 50.0)
	port_clip.clip_contents = true
	port_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	port_root.add_child(port_clip)

	_portrait_img = TextureRect.new()
	_portrait_img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_portrait_img.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_portrait_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait_img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	port_clip.add_child(_portrait_img)

	var port_frame := TextureRect.new()
	port_frame.texture = _get_cached_tex(PATH_PORTRAIT_FRAME_GOLD)
	port_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	port_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	port_frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	port_frame.stretch_mode = TextureRect.STRETCH_SCALE
	port_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	port_root.add_child(port_frame)

	# Order text column
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info.add_theme_constant_override("separation", 1)
	top_row.add_child(info)

	var hdr_row := HBoxContainer.new()
	hdr_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_row.add_theme_constant_override("separation", 6)
	info.add_child(hdr_row)

	_order_name_lbl = PopuhovoTheme.make_label("Заказ: Такаши", 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_order_name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_row.add_child(_order_name_lbl)

	_cycle_guest_btn = Button.new()
	_cycle_guest_btn.text = "Другой ↻"
	_style_parchment_pill(_cycle_guest_btn, 10, Vector2(72.0, 22.0))
	_cycle_guest_btn.pressed.connect(_on_cycle_guest_pressed)
	hdr_row.add_child(_cycle_guest_btn)

	_order_quote_lbl = PopuhovoTheme.make_label("", 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, false)
	_order_quote_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_order_quote_lbl.add_theme_constant_override("line_spacing", -1)
	_order_quote_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(_order_quote_lbl)

	# Bottom clear match indicator strip
	_match_pill_panel = PanelContainer.new()
	_match_pill_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_match_pill_panel.add_theme_stylebox_override("panel", _make_inset_box(Color("#efe2c3"), Color("#b89152"), 6, 2))
	v.add_child(_match_pill_panel)

	_match_pill_lbl = PopuhovoTheme.make_label("", 11, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_match_pill_lbl.clip_text = true
	_match_pill_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_match_pill_panel.add_child(_match_pill_lbl)


func _build_builder_card(parent: VBoxContainer) -> void:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _make_card_style(PATH_CARD_WOOD, 9, 9, 6, 6))
	parent.add_child(card)

	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 4)
	card.add_child(v)

	# Row 1: Посуда (inline label + 2 pills saves vertical height and looks crisp!)
	var vessel_row := HBoxContainer.new()
	vessel_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vessel_row.add_theme_constant_override("separation", 5)
	v.add_child(vessel_row)

	var vessel_lbl := PopuhovoTheme.make_label("Посуда:", 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	vessel_lbl.custom_minimum_size = Vector2(48.0, 0.0)
	vessel_row.add_child(vessel_lbl)

	for item: Dictionary in VESSELS:
		var vid: String = str(item.get("id", ""))
		var btn := Button.new()
		btn.text = str(item.get("label", ""))
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_parchment_pill(btn, 11, Vector2(112.0, 26.0))
		btn.pressed.connect(_on_vessel_selected.bind(vid))
		vessel_row.add_child(btn)
		_vessel_btns[vid] = btn

	# Row 2: Сироп (4 pills in crisp 2x2 grid)
	var syrup_lbl := PopuhovoTheme.make_label("Вкус-сироп:", 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	syrup_lbl.add_theme_constant_override("line_spacing", -1)
	v.add_child(syrup_lbl)

	var flavor_grid := GridContainer.new()
	flavor_grid.columns = 2
	flavor_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	flavor_grid.add_theme_constant_override("h_separation", 6)
	flavor_grid.add_theme_constant_override("v_separation", 3)
	v.add_child(flavor_grid)

	for fl: Dictionary in FLAVORS:
		var fid: String = str(fl.get("id", ""))
		var fcol: Color = fl.get("base", Color.WHITE) as Color
		var btn := Button.new()
		btn.text = str(fl.get("label", ""))
		btn.icon = _make_color_swatch_icon(fid, fcol)
		btn.expand_icon = false
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_constant_override("h_separation", 5)
		_style_parchment_pill(btn, 11, Vector2(120.0, 25.0))
		btn.pressed.connect(_on_flavor_selected.bind(fid))
		flavor_grid.add_child(btn)
		_flavor_btns[fid] = btn

	# Row 3: Посыпка (3 pills)
	var top_lbl := PopuhovoTheme.make_label("Посыпка:", 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	top_lbl.add_theme_constant_override("line_spacing", -1)
	v.add_child(top_lbl)

	var topping_row := HBoxContainer.new()
	topping_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topping_row.add_theme_constant_override("separation", 4)
	v.add_child(topping_row)

	for top: Dictionary in TOPPINGS:
		var tid: String = str(top.get("id", ""))
		var btn := Button.new()
		btn.text = str(top.get("label", ""))
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_parchment_pill(btn, 10, Vector2(88.0, 26.0))
		btn.pressed.connect(_on_topping_selected.bind(tid))
		topping_row.add_child(btn)
		_topping_btns[tid] = btn

	var magic_note := PopuhovoTheme.make_label(
		"❄ Волшебный снег Снежинки всегда в запасе — твори без ограничений!",
		10,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		false
	)
	v.add_child(magic_note)


func _build_action_result_card(parent: VBoxContainer) -> void:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _make_card_style(PATH_CARD_ROYAL, 9, 9, 6, 6))
	parent.add_child(card)

	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 5)
	card.add_child(v)

	# Big gilded primary button: supports click-to-start AND hold-to-churn!
	_churn_btn = Button.new()
	_churn_btn.text = "❄ Взбить пломбир! [Удерживай Пробел]"
	_churn_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_gold_button(_churn_btn, 13, Vector2(260.0, 35.0))
	_churn_btn.button_down.connect(_on_churn_btn_down)
	_churn_btn.button_up.connect(_on_churn_btn_up)
	v.add_child(_churn_btn)

	# Result / serving banner box
	_result_box = PanelContainer.new()
	_result_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_result_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_result_box.add_theme_stylebox_override("panel", _make_inset_box(Color("#f7ebd0"), Color("#c39c58"), 7, 4))
	v.add_child(_result_box)

	var rv := VBoxContainer.new()
	rv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rv.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rv.alignment = BoxContainer.ALIGNMENT_CENTER
	rv.add_theme_constant_override("separation", 3)
	_result_box.add_child(rv)

	_result_title_lbl = PopuhovoTheme.make_label("", 12, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_result_title_lbl.clip_text = true
	_result_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rv.add_child(_result_title_lbl)

	_result_desc_lbl = PopuhovoTheme.make_label("", 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, false)
	_result_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_result_desc_lbl.add_theme_constant_override("line_spacing", -1)
	_result_desc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rv.add_child(_result_desc_lbl)

	_result_actions_row = HBoxContainer.new()
	_result_actions_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_result_actions_row.add_theme_constant_override("separation", 6)
	_result_actions_row.visible = false
	rv.add_child(_result_actions_row)

	_serve_guest_btn = Button.new()
	_serve_guest_btn.text = "Подать гостю!"
	_serve_guest_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_gold_button(_serve_guest_btn, 11, Vector2(120.0, 25.0))
	_serve_guest_btn.pressed.connect(_on_serve_guest_pressed)
	_result_actions_row.add_child(_serve_guest_btn)

	_nest_table_btn = Button.new()
	_nest_table_btn.text = "На стол в гнезде!"
	_nest_table_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_parchment_pill(_nest_table_btn, 11, Vector2(120.0, 25.0))
	_nest_table_btn.pressed.connect(_on_place_nest_table_pressed)
	_result_actions_row.add_child(_nest_table_btn)


# ==============================================================================
# BUILDER & ORDER LOGIC
# ==============================================================================

func _get_current_order() -> Dictionary:
	return RESIDENT_ORDERS[_order_idx % RESIDENT_ORDERS.size()]


func _is_order_matched() -> bool:
	var order: Dictionary = _get_current_order()
	if _vessel_id != str(order.get("vessel", "")):
		return false
	if _topping_id != str(order.get("topping", "")):
		return false
	var allowed: Array = order.get("flavors", []) as Array
	return allowed.has(_flavor_id)


func _get_vessel_dict(vid: String) -> Dictionary:
	for v: Dictionary in VESSELS:
		if str(v.get("id", "")) == vid:
			return v
	return VESSELS[0]


func _get_flavor_dict(fid: String) -> Dictionary:
	for f: Dictionary in FLAVORS:
		if str(f.get("id", "")) == fid:
			return f
	return FLAVORS[0]


func _get_topping_dict(tid: String) -> Dictionary:
	for t: Dictionary in TOPPINGS:
		if str(t.get("id", "")) == tid:
			return t
	return TOPPINGS[0]


func _build_dish_title() -> String:
	var f_name: String = str(_get_flavor_dict(_flavor_id).get("label", "Снежный"))
	var v_prep: String = str(_get_vessel_dict(_vessel_id).get("in_prep", "в креманке"))
	return "%s пломбир %s" % [f_name, v_prep]


func _build_recipe_short_caption() -> String:
	var v_s: String = str(_get_vessel_dict(_vessel_id).get("short", ""))
	var f_s: String = str(_get_flavor_dict(_flavor_id).get("short", ""))
	var t_s: String = str(_get_topping_dict(_topping_id).get("short", ""))
	return "%s · %s · %s" % [v_s, f_s, t_s]


func _on_vessel_selected(vid: String) -> void:
	if _state == ParlorState.CHURNING or _vessel_id == vid:
		return
	_vessel_id = vid
	_reset_after_edit()
	_play_ui_select_sfx()
	if _stage_canvas != null:
		_stage_canvas.vessel_id = _vessel_id
		_stage_canvas.trigger_choice_pop(Color("#d8f6ff"))
	_sync_order_ui()
	_sync_builder_pills()
	_sync_action_and_result_ui()
	_sync_stage_state()


func _on_flavor_selected(fid: String) -> void:
	if _state == ParlorState.CHURNING or _flavor_id == fid:
		return
	_flavor_id = fid
	_reset_after_edit()
	if AudioSystem != null and AudioSystem.has_method("play_berry_pick"):
		AudioSystem.play_berry_pick()
	else:
		_play_ui_select_sfx()
	if _stage_canvas != null:
		_stage_canvas.flavor_id = _flavor_id
		var fl: Dictionary = _get_flavor_dict(_flavor_id)
		_stage_canvas.trigger_choice_pop(fl.get("base", Color("#FF7EA8")) as Color)
	_sync_order_ui()
	_sync_builder_pills()
	_sync_action_and_result_ui()
	_sync_stage_state()


func _on_topping_selected(tid: String) -> void:
	if _state == ParlorState.CHURNING or _topping_id == tid:
		return
	_topping_id = tid
	_reset_after_edit()
	if AudioSystem != null and AudioSystem.has_method("play_bubble_pop"):
		AudioSystem.play_bubble_pop()
	else:
		_play_ui_select_sfx()
	if _stage_canvas != null:
		_stage_canvas.topping_id = _topping_id
		var accent: Color = Color("#ffe47a") if tid == "stardust" else (Color("#ff6b94") if tid == "berry" else Color("#f2c87a"))
		_stage_canvas.trigger_choice_pop(accent)
	_sync_order_ui()
	_sync_builder_pills()
	_sync_action_and_result_ui()
	_sync_stage_state()


func _reset_after_edit() -> void:
	if _state == ParlorState.CRAFTED or _state == ParlorState.RETRY:
		_state = ParlorState.IDLE
		_fluffiness = 0.0
		_last_crafted = {}
		_last_presented = false
		_next_guest_timer = 0.0


func _on_cycle_guest_pressed() -> void:
	if _state == ParlorState.CHURNING:
		return
	_play_ui_select_sfx()
	_next_guest_timer = 0.0
	_advance_to_next_order()


func _advance_to_next_order() -> void:
	_order_idx = (_order_idx + 1) % RESIDENT_ORDERS.size()
	if _state == ParlorState.CRAFTED and _last_presented:
		_state = ParlorState.IDLE
		_fluffiness = 0.0
		_last_crafted = {}
		_last_presented = false
	_sync_order_ui()
	_sync_action_and_result_ui()
	_sync_stage_state()


func _on_portrait_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			var order: Dictionary = _get_current_order()
			if AudioSystem != null and AudioSystem.has_method("play_chirp"):
				AudioSystem.play_chirp(str(order.get("species", "snezhik")))


# ==============================================================================
# FROST-SWIRL CHURNING MINI-GAME (4.5 SECONDS)
# ==============================================================================

func _on_churn_btn_down() -> void:
	if _state == ParlorState.CHURNING:
		_btn_held = true
		_refresh_hold_state(true)
		return
	_start_churning()
	_btn_held = true
	_refresh_hold_state(true)


func _on_churn_btn_up() -> void:
	if _btn_held:
		_btn_held = false
		_refresh_hold_state(false)


func _on_stage_hold_changed(held: bool) -> void:
	if held:
		if _state != ParlorState.CHURNING:
			return
		_stage_held = true
		_refresh_hold_state(true)
	else:
		if _stage_held:
			_stage_held = false
			_refresh_hold_state(false)


func _refresh_hold_state(fresh_press: bool) -> void:
	var prev: bool = _is_holding_churn
	_is_holding_churn = _space_held or _btn_held or _stage_held
	if _state == ParlorState.CHURNING and fresh_press and not prev:
		# Crisp buoyant micro-lift so both rhythmic tapping and steady holding feel silky!
		_marker_vel = maxf(_marker_vel + 0.16, 0.14)
	if _stage_canvas != null:
		_stage_canvas.is_holding = _is_holding_churn


func _clear_all_holds() -> void:
	_space_held = false
	_btn_held = false
	_stage_held = false
	_is_holding_churn = false
	if _stage_canvas != null:
		_stage_canvas.release_mouse_hold()
		_stage_canvas.is_holding = false


func _start_churning() -> void:
	if _next_guest_timer > 0.0:
		_next_guest_timer = 0.0
		_order_idx = (_order_idx + 1) % RESIDENT_ORDERS.size()
	_state = ParlorState.CHURNING
	_churn_elapsed = 0.0
	_zone_phase = randf_range(0.0, TAU)
	_zone_center = 0.52
	_marker_pos = 0.50
	_marker_vel = 0.06
	_fluffiness = 0.0
	_chime_cd = 0.12
	_chime_step = 0
	_last_crafted = {}
	_last_presented = false

	if AudioSystem != null and AudioSystem.has_method("play_flute_note"):
		AudioSystem.play_flute_note(659.25, 0.18, 0.12)

	_sync_order_ui()
	_sync_builder_pills()
	_sync_action_and_result_ui()
	_sync_stage_state()


func _cancel_churn_to_idle() -> void:
	_state = ParlorState.IDLE
	_churn_elapsed = 0.0
	_fluffiness = 0.0
	_clear_all_holds()


func _step_churn_minigame(delta: float) -> void:
	_churn_elapsed += delta

	# Gentle flowing multi-wave drift for the «Воздушный пломбир» sweet zone
	_zone_center = clampf(
		0.52 + 0.17 * sin(_churn_elapsed * 1.45 + _zone_phase) + 0.055 * sin(_churn_elapsed * 2.75),
		0.24,
		0.78
	)
	var half_h: float = 0.15

	# Smooth buoyant frost physics for the floating snowflake marker
	var accel: float = 2.65 if _is_holding_churn else -2.20
	_marker_vel += accel * delta
	_marker_vel -= _marker_vel * 2.8 * delta
	_marker_vel = clampf(_marker_vel, -1.15, 1.15)
	_marker_pos += _marker_vel * delta

	if _marker_pos < 0.04:
		_marker_pos = 0.04
		_marker_vel = absf(_marker_vel) * 0.25
	elif _marker_pos > 0.96:
		_marker_pos = 0.96
		_marker_vel = -absf(_marker_vel) * 0.25

	var dist: float = absf(_marker_pos - _zone_center)
	var in_zone: bool = dist <= half_h
	if in_zone:
		# ~3.1s inside sweet zone reaches 90%+ (★★★ Королевский сорт!)
		_fluffiness = clampf(_fluffiness + 0.295 * delta, 0.0, 1.0)
		_chime_cd -= delta
		if _chime_cd <= 0.0:
			_chime_cd = 0.34
			if AudioSystem != null and AudioSystem.has_method("play_flute_note"):
				var note: float = WINTER_CHIME_NOTES[_chime_step % WINTER_CHIME_NOTES.size()]
				AudioSystem.play_flute_note(note, 0.18, 0.07)
			_chime_step += 1
	elif dist <= half_h + 0.08:
		# Generous near-edge frost cushion
		_fluffiness = clampf(_fluffiness + 0.075 * delta, 0.0, 1.0)
	else:
		_fluffiness = clampf(_fluffiness - 0.04 * delta, 0.0, 1.0)

	if _stage_canvas != null:
		_stage_canvas.is_churning = true
		_stage_canvas.is_holding = _is_holding_churn
		_stage_canvas.is_in_zone = in_zone
		_stage_canvas.churn_time_left = maxf(0.0, CHURN_DURATION - _churn_elapsed)
		_stage_canvas.marker_pos = _marker_pos
		_stage_canvas.zone_center = _zone_center
		_stage_canvas.zone_half_h = half_h
		_stage_canvas.fluffiness = _fluffiness

	if _churn_elapsed >= CHURN_DURATION:
		_finish_churning()


func _finish_churning() -> void:
	_clear_all_holds()

	var stars: int = 0
	var rank_title: String = ""
	if _fluffiness >= STAR_3_THRESHOLD:
		stars = 3
		rank_title = "Королевский сорт"
	elif _fluffiness >= STAR_2_THRESHOLD:
		stars = 2
		rank_title = "Воздушный пломбир"
	elif _fluffiness >= STAR_1_THRESHOLD:
		stars = 1
		rank_title = "Снежное угощение"

	if stars <= 0:
		_state = ParlorState.RETRY
		if AudioSystem != null and AudioSystem.has_method("play_boing"):
			AudioSystem.play_boing()
		_sync_builder_pills()
		_sync_action_and_result_ui()
		_sync_stage_state()
		return

	_state = ParlorState.CRAFTED
	_last_presented = false
	_session_crafted_count += 1

	var order: Dictionary = _get_current_order()
	var matched: bool = _is_order_matched()
	var dish_title: String = _build_dish_title()
	var fluff_pct: int = int(round(_fluffiness * 100.0))
	var fl_dict: Dictionary = _get_flavor_dict(_flavor_id)
	var fl_col: Color = fl_dict.get("base", Color("#FF7EA8")) as Color

	var spec: Dictionary = {
		"vessel": _vessel_id,
		"vessel_name": str(_get_vessel_dict(_vessel_id).get("label", "")),
		"flavor": _flavor_id,
		"flavor_name": str(fl_dict.get("label", "")),
		"flavor_color": "#%s" % fl_col.to_html(false),
		"topping": _topping_id,
		"topping_name": str(_get_topping_dict(_topping_id).get("label", "")),
		"title": dish_title,
		"rank_title": rank_title,
		"stars": stars,
		"fluffiness_pct": fluff_pct,
		"guest_id": str(order.get("id", "")),
		"guest_name": str(order.get("name", "")),
		"order_matched": matched,
	}

	if FluffSystem != null and FluffSystem.has_method("record_culinary_dish"):
		FluffSystem.call("record_culinary_dish", "snezhinka_sundae", stars, "icecream", spec, matched)
	elif FluffSystem != null:
		if FluffSystem.has_method("add_item"):
			FluffSystem.add_item("snow_icecream", 1, true)
		if matched and FluffSystem.has_method("add_rainbow_buttons"):
			FluffSystem.add_rainbow_buttons(ORDER_BONUS_BUTTONS)

	var result: Dictionary = {
		"dish_id": "snezhinka_sundae",
		"station": "icecream",
		"stars": stars,
		"rank_title": rank_title,
		"fluffiness_pct": fluff_pct,
		"vessel": _vessel_id,
		"flavor": _flavor_id,
		"topping": _topping_id,
		"spec": spec,
		"order_matched": matched,
		"guest_id": str(order.get("id", "")),
		"guest_name": str(order.get("name", "")),
		"bonus_buttons": ORDER_BONUS_BUTTONS if matched else 0,
		"title": dish_title,
	}
	_last_crafted = result
	sundae_crafted.emit(result)

	if AudioSystem != null:
		if stars >= 3 and AudioSystem.has_method("play_coronation_fanfare"):
			AudioSystem.play_coronation_fanfare()
		elif AudioSystem.has_method("play_celebrate_chord"):
			AudioSystem.play_celebrate_chord()

	if _stage_canvas != null:
		_stage_canvas.trigger_celebration(stars >= 3, matched)

	_sync_builder_pills()
	_sync_action_and_result_ui()
	_sync_stage_state()


# ==============================================================================
# SERVING TO GUEST / PLACING ON NEST TABLE
# ==============================================================================

func _on_serve_guest_pressed() -> void:
	if _state != ParlorState.CRAFTED or _last_presented:
		return
	_last_presented = true
	var order: Dictionary = _get_current_order()
	var matched: bool = bool(_last_crafted.get("order_matched", false))
	var guest_name: String = str(order.get("name", "Гость"))
	var reply: String = str(order.get("thanks_match" if matched else "thanks_custom", "Спасибо за чудесный пломбир!"))

	if AudioSystem != null:
		if AudioSystem.has_method("play_chirp"):
			AudioSystem.play_chirp(str(order.get("species", "snezhik")))
		if AudioSystem.has_method("play_celebrate_chord"):
			AudioSystem.play_celebrate_chord()

	if _stage_canvas != null:
		_stage_canvas.trigger_celebration(true, true)

	if EventBus != null and EventBus.has_signal("toast_message"):
		var bonus_note: String = " (+%d пуговки!)" % ORDER_BONUS_BUTTONS if matched else ""
		EventBus.toast_message.emit("❄ %s пробует пломбир с восторгом!%s" % [guest_name, bonus_note])

	_result_title_lbl.text = "♥ Подано гостю: %s!" % guest_name
	_result_title_lbl.add_theme_color_override("font_color", Color("#2a5d34"))
	_result_desc_lbl.text = reply
	_result_actions_row.visible = false
	_next_guest_timer = 1.9


func _on_place_nest_table_pressed() -> void:
	if _state != ParlorState.CRAFTED or _last_presented:
		return
	_last_presented = true
	var dish_title: String = str(_last_crafted.get("title", "Снежный пломбир"))
	var spec: Dictionary = _last_crafted.get("spec", {}) as Dictionary

	if FluffSystem != null:
		if FluffSystem.has_method("place_treat_on_nest_table"):
			FluffSystem.place_treat_on_nest_table("snezhinka_sundae", dish_title, spec)
		elif FluffSystem.has_method("place_nest_table_dish"):
			FluffSystem.call("place_nest_table_dish", "snezhinka_sundae", spec)
		elif FluffSystem.has_method("set_nest_table_dish"):
			FluffSystem.call("set_nest_table_dish", "snezhinka_sundae", spec)

	if AudioSystem != null and AudioSystem.has_method("play_nest_guest_bell"):
		AudioSystem.play_nest_guest_bell()
	else:
		_play_ui_select_sfx()

	if _stage_canvas != null:
		_stage_canvas.trigger_celebration(true, false)

	if EventBus != null and EventBus.has_signal("toast_message"):
		EventBus.toast_message.emit("❄ «%s» украшает уютный столик в гнезде!" % dish_title)

	_result_title_lbl.text = "✦ На столе в уютном гнезде!"
	_result_title_lbl.add_theme_color_override("font_color", Color("#4e3315"))
	_result_desc_lbl.text = "«%s» ждёт друзей за домашним столиком!" % dish_title
	_result_actions_row.visible = false


# ==============================================================================
# UI SYNC HELPERS
# ==============================================================================

func _sync_order_ui() -> void:
	var order: Dictionary = _get_current_order()
	var matched: bool = _is_order_matched()

	if _order_card != null:
		var card_path: String = PATH_CARD_GOLD if matched else PATH_CARD_WOOD
		_order_card.add_theme_stylebox_override("panel", _make_card_style(card_path, 9, 9, 6, 6))

	if _portrait_img != null:
		_portrait_img.texture = _get_cached_tex(str(order.get("portrait", "")))
		_portrait_img.modulate = order.get("tint", Color.WHITE) as Color

	if _order_name_lbl != null:
		_order_name_lbl.text = "Заказ: %s" % str(order.get("name", ""))

	if _order_quote_lbl != null:
		_order_quote_lbl.text = str(order.get("request", ""))

	if _cycle_guest_btn != null:
		_cycle_guest_btn.disabled = (_state == ParlorState.CHURNING)

	if _match_pill_panel != null and _match_pill_lbl != null:
		if matched:
			_match_pill_panel.add_theme_stylebox_override("panel", _make_inset_box(Color("#dff3d6"), Color("#5ea25a"), 6, 2))
			_match_pill_lbl.add_theme_color_override("font_color", Color("#1e5928"))
			_match_pill_lbl.text = "✓ Заказ совпадает! +%d пуговки бонус!" % ORDER_BONUS_BUTTONS
		else:
			_match_pill_panel.add_theme_stylebox_override("panel", _make_inset_box(Color("#f3e6c8"), Color("#c39d5c"), 6, 2))
			_match_pill_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)
			var req_v_ok: bool = (_vessel_id == str(order.get("vessel", "")))
			var allowed_f: Array = order.get("flavors", []) as Array
			var req_f_ok: bool = allowed_f.has(_flavor_id)
			var req_t_ok: bool = (_topping_id == str(order.get("topping", "")))
			var v_txt: String = str(_get_vessel_dict(str(order.get("vessel", ""))).get("short", ""))
			var f_txt: String = str(order.get("flavor_hint", ""))
			var t_txt: String = str(_get_topping_dict(str(order.get("topping", ""))).get("short", ""))
			_match_pill_lbl.text = "%s %s · %s %s · %s %s" % [
				"✓" if req_v_ok else "○", v_txt,
				"✓" if req_f_ok else "○", f_txt,
				"✓" if req_t_ok else "○", t_txt,
			]


func _sync_builder_pills() -> void:
	var locked: bool = (_state == ParlorState.CHURNING)
	for vid: String in _vessel_btns.keys():
		var btn: Button = _vessel_btns[vid] as Button
		if btn == null:
			continue
		btn.disabled = locked
		if vid == _vessel_id:
			_style_gold_button(btn, 11, Vector2(112.0, 26.0))
		else:
			_style_parchment_pill(btn, 11, Vector2(112.0, 26.0))

	for fid: String in _flavor_btns.keys():
		var btn: Button = _flavor_btns[fid] as Button
		if btn == null:
			continue
		btn.disabled = locked
		if fid == _flavor_id:
			_style_gold_button(btn, 11, Vector2(120.0, 25.0))
		else:
			_style_parchment_pill(btn, 11, Vector2(120.0, 25.0))

	for tid: String in _topping_btns.keys():
		var btn: Button = _topping_btns[tid] as Button
		if btn == null:
			continue
		btn.disabled = locked
		if tid == _topping_id:
			_style_gold_button(btn, 10, Vector2(88.0, 26.0))
		else:
			_style_parchment_pill(btn, 10, Vector2(88.0, 26.0))


func _sync_action_and_result_ui() -> void:
	if _churn_btn == null or _result_title_lbl == null or _result_desc_lbl == null:
		return

	match _state:
		ParlorState.IDLE:
			_churn_btn.text = "❄ Взбить пломбир! [Удерживай Пробел]"
			_result_title_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
			_result_title_lbl.text = _build_dish_title()
			_result_desc_lbl.text = "Удерживай [Пробел] или кнопку, чтобы удержать снежинку в зоне «Воздушный пломбир»!"
			_result_actions_row.visible = false
		ParlorState.CHURNING:
			_churn_btn.text = "❄ Удерживай! Взбиваем снежок..."
			_result_title_lbl.add_theme_color_override("font_color", Color("#1e4c6b"))
			_result_title_lbl.text = "Лови ритм снежной метели!"
			_result_desc_lbl.text = "Держи снежинку в сияющей зоне: ★ 40% · ★★ 72% · ★★★ 90%+"
			_result_actions_row.visible = false
		ParlorState.RETRY:
			_churn_btn.text = "❄ Взбить ещё раз! [Удерживай Пробел]"
			_result_title_lbl.add_theme_color_override("font_color", PopuhovoTheme.WARN_TEXT)
			_result_title_lbl.text = "Снежок чуть осел (%d%%)" % int(round(_fluffiness * 100.0))
			_result_desc_lbl.text = "Для ★ нужно 40% пышности — удерживай [Пробел] в золотой зоне!"
			_result_actions_row.visible = false
		ParlorState.CRAFTED:
			_churn_btn.text = "❄ Взбить новую порцию! [Пробел]"
			if not _last_presented:
				var stars: int = int(_last_crafted.get("stars", 1))
				var star_str: String = "★".repeat(stars)
				var rank_t: String = str(_last_crafted.get("rank_title", "Снежное угощение"))
				var matched: bool = bool(_last_crafted.get("order_matched", false))
				var bonus_str: String = " · +%d пуговки!" % ORDER_BONUS_BUTTONS if matched else ""
				_result_title_lbl.add_theme_color_override("font_color", Color("#7c4708") if stars >= 3 else PopuhovoTheme.INK_DARK)
				_result_title_lbl.text = "%s %s!%s" % [star_str, rank_t, bonus_str]
				_result_desc_lbl.text = "%s %s" % [
					str(_last_crafted.get("title", "")),
					str(_get_topping_dict(str(_last_crafted.get("topping", _topping_id))).get("with_label", "")),
				]
				_result_actions_row.visible = true


func _sync_stage_state() -> void:
	if _stage_canvas == null:
		return
	_stage_canvas.vessel_id = _vessel_id
	_stage_canvas.flavor_id = _flavor_id
	_stage_canvas.topping_id = _topping_id
	_stage_canvas.is_churning = (_state == ParlorState.CHURNING)
	_stage_canvas.is_holding = _is_holding_churn
	_stage_canvas.fluffiness = _fluffiness
	_stage_canvas.order_matched = _is_order_matched()
	_stage_canvas.recipe_caption = _build_recipe_short_caption()

	if _state == ParlorState.CRAFTED:
		var stars: int = int(_last_crafted.get("stars", 1))
		_stage_canvas.crafted_stars = stars
		_stage_canvas.crafted_banner = "%s %s — пломбир готов!" % ["★".repeat(stars), str(_last_crafted.get("rank_title", ""))]
	else:
		_stage_canvas.crafted_stars = 0
		_stage_canvas.crafted_banner = ""
		if _state == ParlorState.IDLE:
			_stage_canvas.marker_pos = 0.50
			_stage_canvas.zone_center = 0.52
			_stage_canvas.is_in_zone = false
	_stage_canvas.redraw_all()


# ==============================================================================
# STORYBOOK STYLING & ASSET CACHE HELPERS
# ==============================================================================

func _get_cached_tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	if path.is_empty():
		return null
	if ResourceLoader.exists(path):
		var res: Resource = load(path)
		if res is Texture2D:
			_tex_cache[path] = res as Texture2D
			return res as Texture2D
	var abs_path: String = ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_path):
		var img := Image.new()
		if img.load(abs_path) == OK:
			var itex: ImageTexture = ImageTexture.create_from_image(img)
			_tex_cache[path] = itex
			return itex
	return null


func _make_color_swatch_icon(key: String, col: Color) -> Texture2D:
	if _swatch_cache.has(key):
		return _swatch_cache[key] as Texture2D
	var img := Image.create(12, 12, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	var border := col.darkened(0.45)
	var hi := col.lightened(0.45)
	for y: int in range(12):
		for x: int in range(12):
			var dx: float = float(x) - 5.5
			var dy: float = float(y) - 5.5
			var d: float = sqrt(dx * dx + dy * dy)
			if d <= 4.3:
				img.set_pixel(x, y, hi if (dx < -0.8 and dy < -0.8) else col)
			elif d <= 5.4:
				img.set_pixel(x, y, border)
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_swatch_cache[key] = tex
	return tex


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


func _make_card_style(path: String, cl: int, cr: int, ct: int, cb: int) -> StyleBox:
	var tex: Texture2D = _get_cached_tex(path)
	if tex != null:
		return _make_9slice(tex, 18, 18, 18, 18, cl, cr, ct, cb)
	return PopuhovoTheme.make_birch_box(cl, ct)


func _make_inset_box(bg_col: Color, border_col: Color, pad_x: int = 8, pad_y: int = 4) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


func _style_gold_button(btn: Button, font_size: int = 12, min_sz: Vector2 = Vector2(120.0, 30.0)) -> void:
	btn.custom_minimum_size = min_sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", Color("#2D1404"))
	btn.add_theme_color_override("font_hover_color", Color("#1C0B02"))
	btn.add_theme_color_override("font_pressed_color", Color("#2D1404"))
	btn.add_theme_color_override("font_disabled_color", Color("#6e5339"))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.97, 0.78, 0.65))
	btn.add_theme_constant_override("outline_size", 1)
	var t_norm: Texture2D = _get_cached_tex(PATH_BTN_GOLD_NORMAL)
	var t_hov: Texture2D = _get_cached_tex(PATH_BTN_GOLD_HOVER)
	if t_norm != null:
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 10, 10, 8, 8, 6, 6, 3, 3))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_norm, 10, 10, 8, 8, 6, 6, 4, 2))
		btn.add_theme_stylebox_override("disabled", _make_9slice(t_norm, 10, 10, 8, 8, 6, 6, 3, 3))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 10, 10, 8, 8, 6, 6, 3, 3))


func _style_parchment_pill(btn: Button, font_size: int = 12, min_sz: Vector2 = Vector2(100.0, 28.0)) -> void:
	btn.custom_minimum_size = min_sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color("#261004"))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_disabled_color", Color("#7c6852"))
	btn.add_theme_constant_override("outline_size", 0)
	var t_norm: Texture2D = _get_cached_tex(PATH_BTN_PARCH_NORMAL)
	var t_hov: Texture2D = _get_cached_tex(PATH_BTN_PARCH_HOVER)
	if t_norm != null:
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 10, 10, 8, 8, 5, 5, 2, 2))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_norm, 10, 10, 8, 8, 5, 5, 3, 1))
		btn.add_theme_stylebox_override("disabled", _make_9slice(t_norm, 10, 10, 8, 8, 5, 5, 2, 2))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 10, 10, 8, 8, 5, 5, 2, 2))


func _play_ui_select_sfx() -> void:
	if AudioSystem != null and AudioSystem.has_method("play_ui_click"):
		AudioSystem.play_ui_click()
