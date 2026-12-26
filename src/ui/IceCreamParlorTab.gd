class_name IceCreamParlorTab
extends MarginContainer

## «Лавка снежного пломбира Снежинки» — Interactive 16-bit frozen-treat parlor tab
## for Popuhovo's Culinary Workshop (fits strictly inside a 930x456 tab area).
## Choose vessel, berry/mint syrup, and garnish, then churn fluffy snow ice cream
## in the enchanted frost-swirl rhythm mini-game to earn `snezhinka_sundae`!

signal sundae_crafted(result: Dictionary)

const PATH_PARLOR_BG := "res://assets/original/ui/mw11_icecream_parlor_bg.png"
const PATH_SUNDAE_CRYSTAL := "res://assets/original/props/mw11_sundae_crystal.png"
const PATH_WAFFLE_CONE := "res://assets/original/props/mw11_waffle_cone.png"
const PATH_ICE_CHURN_BOWL := "res://assets/original/props/mw11_ice_churn_bowl.png"
const PATH_CARD_WOOD := "res://assets/original/ui/ui_card_frame_wood.png"
const PATH_CARD_GOLD := "res://assets/original/ui/ui_card_frame_gold.png"
const PATH_CARD_ROYAL := "res://assets/original/ui/ui_card_frame_royal.png"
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
# COZY FROSTED-SKY PORTRAIT MEDALLION BACKDROP
# ==============================================================================

class _FrostedPortraitBackdrop extends Control:
	func _init() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var s: Vector2 = size
		if s.x <= 4.0 or s.y <= 4.0:
			return
		# Cozy frosted-sky-parchment vertical gradient (#DCEAF8 -> #E6EFF8 -> #F4F1E8)
		var bands: int = 12
		var bh: float = s.y / float(bands)
		for i: int in range(bands):
			var t: float = float(i) / float(bands - 1)
			var col: Color
			if t < 0.55:
				col = Color("#D6E6F6").lerp(Color("#E6EFF8"), t / 0.55)
			else:
				col = Color("#E6EFF8").lerp(Color("#F3EEE2"), (t - 0.55) / 0.45)
			draw_rect(Rect2(0.0, float(i) * bh, s.x, ceilf(bh) + 0.5), col)
		# Delicate winter frost corner glints
		draw_rect(Rect2(6.0, 7.0, 2.0, 6.0), Color(1.0, 1.0, 1.0, 0.72))
		draw_rect(Rect2(4.0, 9.0, 6.0, 2.0), Color(1.0, 1.0, 1.0, 0.72))
		draw_rect(Rect2(s.x - 10.0, 10.0, 2.0, 4.0), Color(1.0, 1.0, 1.0, 0.62))
		draw_rect(Rect2(s.x - 11.0, 11.0, 4.0, 2.0), Color(1.0, 1.0, 1.0, 0.62))


class _FrostedPortraitRimOverlay extends Control:
	func _init() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var s: Vector2 = size
		if s.x <= 4.0 or s.y <= 4.0:
			return
		# Crisp inner gold filigree trim
		draw_rect(Rect2(1.0, 1.0, s.x - 2.0, s.y - 2.0), Color("#D8A84E"), false, 1.5)
		draw_rect(Rect2(2.5, 2.5, s.x - 5.0, s.y - 5.0), Color(1.0, 0.96, 0.80, 0.55), false, 1.0)


# ==============================================================================
# LIVE ENCHANTED FROST PARLOR STAGE CANVAS
# ==============================================================================

class IceCreamStageCanvas extends Control:
	signal hold_input_changed(held: bool)

	var bg_tex: Texture2D
	var sundae_crystal_tex: Texture2D
	var waffle_cone_tex: Texture2D
	var churn_bowl_tex: Texture2D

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
	var churn_morph: float = 0.0
	var snowflakes: Array[Dictionary] = []
	var burst_particles: Array[Dictionary] = []

	var _bg_layer: _FrostHallBackdropLayer
	var _back_fx_layer: _FrostBackFxLayer
	var _hero_layer: _FrostHeroSpriteLayer
	var _art_layer: _FrostParlorArtLayer
	var _text_layer: _FrostStageTextLayer
	var _mouse_down_here: bool = false

	var _wood_frame_box: StyleBoxFlat
	var _brass_inner_box: StyleBoxFlat

	class _FrostHallBackdropLayer extends Control:
		var owner_stage: IceCreamStageCanvas

		func _init() -> void:
			set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			mouse_filter = Control.MOUSE_FILTER_IGNORE
			texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

		func _draw() -> void:
			if owner_stage != null:
				owner_stage._draw_backdrop(self)

	class _FrostBackFxLayer extends Control:
		var owner_stage: IceCreamStageCanvas

		func _init() -> void:
			set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			mouse_filter = Control.MOUSE_FILTER_IGNORE
			texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

		func _draw() -> void:
			if owner_stage != null:
				owner_stage._draw_back_fx(self)

	class _FrostHeroSpriteLayer extends Control:
		var owner_stage: IceCreamStageCanvas

		func _init() -> void:
			set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			mouse_filter = Control.MOUSE_FILTER_IGNORE
			texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

		func _draw() -> void:
			if owner_stage != null:
				owner_stage._draw_hero_sprites(self)

	class _FrostParlorArtLayer extends Control:
		var owner_stage: IceCreamStageCanvas

		func _init() -> void:
			set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			mouse_filter = Control.MOUSE_FILTER_IGNORE
			texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

		func _draw() -> void:
			if owner_stage != null:
				owner_stage._draw_parlor_art(self)

	class _FrostStageTextLayer extends Control:
		var owner_stage: IceCreamStageCanvas

		func _init() -> void:
			set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			mouse_filter = Control.MOUSE_FILTER_IGNORE
			texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

		func _draw() -> void:
			if owner_stage != null:
				owner_stage._draw_stage_text(self)

	func _init() -> void:
		custom_minimum_size = Vector2(486.0, 392.0)
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

		_wood_frame_box = StyleBoxFlat.new()
		_wood_frame_box.bg_color = Color(0.16, 0.13, 0.18, 0.90)
		_wood_frame_box.border_color = Color("#d8a649")
		_wood_frame_box.set_border_width_all(2)
		_wood_frame_box.set_corner_radius_all(7)
		_wood_frame_box.shadow_color = Color(0.06, 0.05, 0.10, 0.42)
		_wood_frame_box.shadow_size = 3

		_brass_inner_box = StyleBoxFlat.new()
		_brass_inner_box.bg_color = Color(0.09, 0.14, 0.25, 0.95)
		_brass_inner_box.border_color = Color("#8eb8dc")
		_brass_inner_box.set_border_width_all(1)
		_brass_inner_box.set_corner_radius_all(4)

	func _ready() -> void:
		_bg_layer = _FrostHallBackdropLayer.new()
		_bg_layer.owner_stage = self
		add_child(_bg_layer)

		_back_fx_layer = _FrostBackFxLayer.new()
		_back_fx_layer.owner_stage = self
		add_child(_back_fx_layer)

		_hero_layer = _FrostHeroSpriteLayer.new()
		_hero_layer.owner_stage = self
		add_child(_hero_layer)

		_art_layer = _FrostParlorArtLayer.new()
		_art_layer.owner_stage = self
		add_child(_art_layer)

		_text_layer = _FrostStageTextLayer.new()
		_text_layer.owner_stage = self
		add_child(_text_layer)

		resized.connect(redraw_all)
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
				"kind": i % 3,
				"rad": randf_range(2.4, 4.4),
			})

	func trigger_choice_pop(accent_col: Color) -> void:
		preview_pop = 1.0
		var w: float = maxf(size.x, 486.0)
		var h: float = maxf(size.y, 410.0)
		var cx: float = w * 0.51
		var cy: float = h * 0.56
		for i: int in range(12):
			var ang: float = TAU * float(i) / 12.0 + randf_range(-0.2, 0.2)
			var spd: float = randf_range(38.0, 90.0)
			var life: float = randf_range(0.45, 0.85)
			burst_particles.append({
				"pos": Vector2(cx + randf_range(-24.0, 24.0), cy + randf_range(-28.0, 18.0)),
				"vel": Vector2(cos(ang) * spd, sin(ang) * spd - 22.0),
				"life": life,
				"max_life": life,
				"col": accent_col if (i % 2 == 0) else Color("#E6FCFF"),
				"kind": 1 if (i % 2 == 0) else 0,
				"sz": randf_range(2.6, 4.4),
			})
		redraw_all()

	func trigger_celebration(big: bool, with_hearts: bool = false) -> void:
		preview_pop = 1.0
		var w: float = maxf(size.x, 486.0)
		var h: float = maxf(size.y, 410.0)
		var cx: float = w * 0.51
		var cy: float = h * 0.54
		var count: int = 36 if big else 20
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
			var spd: float = randf_range(52.0, 160.0) if big else randf_range(38.0, 108.0)
			var life: float = randf_range(0.95, 1.85)
			var kind: int = 2 if (with_hearts and i % 3 == 0) else (1 if i % 2 == 0 else 0)
			burst_particles.append({
				"pos": Vector2(cx + randf_range(-38.0, 38.0), cy + randf_range(-26.0, 20.0)),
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
			preview_pop = maxf(0.0, preview_pop - delta * 3.6)

		var target_morph: float = 1.0 if is_churning else 0.0
		churn_morph = move_toward(churn_morph, target_morph, delta * 4.8)

		var swirl_spd: float = (7.2 if is_in_zone else 3.8) if is_churning else 0.9
		swirl_angle = fmod(swirl_angle + delta * swirl_spd, TAU)

		var snow_mul: float = 2.6 if is_churning else 1.0
		for sf: Dictionary in snowflakes:
			var ny: float = float(sf.get("y", 0.3)) + float(sf.get("spd", 0.06)) * snow_mul * delta
			var nx: float = float(sf.get("x", 0.5)) + sin(clock * 1.9 + float(sf.get("phase", 0.0))) * float(sf.get("drift", 0.02)) * delta
			if is_churning:
				nx += (0.51 - nx) * delta * 0.16
			if ny > 0.72:
				ny = 0.02
				nx = randf_range(0.04, 0.96)
			if nx < 0.02:
				nx = 0.96
			elif nx > 0.98:
				nx = 0.04
			sf["x"] = nx
			sf["y"] = ny

		if is_churning and randf() < delta * (16.0 if is_in_zone else 7.0):
			var w: float = maxf(size.x, 486.0)
			var h: float = maxf(size.y, 410.0)
			var cx: float = w * 0.51
			var cy: float = h * 0.60
			var ang: float = randf_range(0.0, TAU)
			burst_particles.append({
				"pos": Vector2(cx + cos(ang) * randf_range(34.0, 74.0), cy + sin(ang) * 34.0),
				"vel": Vector2(-sin(ang) * 36.0, randf_range(-40.0, -14.0)),
				"life": 0.70,
				"max_life": 0.70,
				"col": Color("#FFE97D") if (is_in_zone and randf() < 0.45) else Color("#A4F8FF"),
				"kind": 1 if randf() < 0.65 else 0,
				"sz": randf_range(2.4, 3.8),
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
		if _back_fx_layer != null:
			_back_fx_layer.queue_redraw()
		if _hero_layer != null:
			_hero_layer.queue_redraw()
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
		var top_y: float = 42.0
		var bot_y: float = maxf(top_y + 150.0, h - 88.0)
		return Rect2(16.0, top_y, 28.0, bot_y - top_y)

	func _get_fluff_bar_rect(w: float, h: float) -> Rect2:
		var bar_y: float = h - 42.0
		return Rect2(20.0, bar_y, maxf(120.0, w - 40.0), 19.0)

	# ------------------------------------------------------------------
	# LAYER 0: BESPOKE 16-BIT SNOWY ICE CREAM PARLOR INTERIOR
	# ------------------------------------------------------------------
	func _draw_backdrop(canvas: Control) -> void:
		var w: float = canvas.size.x
		var h: float = canvas.size.y
		if w <= 8.0 or h <= 8.0:
			return

		if bg_tex != null:
			var tsz: Vector2 = bg_tex.get_size()
			var sc: float = maxf(w / maxf(1.0, tsz.x), h / maxf(1.0, tsz.y))
			var src_w: float = w / sc
			var src_h: float = h / sc
			var src_x: float = (tsz.x - src_w) * 0.5
			var src_y: float = (tsz.y - src_h) * 0.5
			canvas.draw_texture_rect_region(
				bg_tex,
				Rect2(0.0, 0.0, w, h),
				Rect2(src_x, src_y, src_w, src_h)
			)
		else:
			canvas.draw_rect(Rect2(0.0, 0.0, w, h), Color("#314266"))

		# Subtle crystalline shimmer on the frosted central window panes
		var win_cx: float = w * 0.50
		var win_cy: float = h * 0.43
		var glow_a: float = 0.09 + 0.04 * sin(clock * 2.2) + (0.08 if is_churning and is_in_zone else 0.0)
		_draw_soft_ellipse(canvas, Vector2(win_cx, win_cy), 88.0, 82.0, Color(0.76, 0.96, 1.0, glow_a), 24)

	# ------------------------------------------------------------------
	# LAYER 1: BACKGROUND SNOW, MARBLE SHADOWS, CONE-HOLDER BACK & SWIRL
	# ------------------------------------------------------------------
	func _draw_back_fx(canvas: Control) -> void:
		var w: float = canvas.size.x
		var h: float = canvas.size.y
		if w <= 8.0 or h <= 8.0:
			return

		var cx: float = floorf(w * 0.51)
		var counter_rest_y: float = floorf(h * 0.785)

		# Background drifting snowflakes
		_draw_snowflakes(canvas, w, h, true)

		# Flavor aura glow behind the treat / churning bowl
		var fl: Dictionary = _get_flavor_dict()
		var fl_base: Color = fl.get("base", Color("#FF7EA8")) as Color
		var fl_light: Color = fl.get("light", Color("#FFD6E6")) as Color
		var halo_a: float = 0.28 if (crafted_stars >= 3 or (is_churning and is_in_zone)) else 0.18
		var halo_col: Color = Color(1.0, 0.90, 0.44, halo_a) if crafted_stars >= 3 else Color(fl_light.r, fl_light.g, fl_light.b, halo_a)
		_draw_soft_ellipse(canvas, Vector2(cx, counter_rest_y - 94.0), 76.0, 74.0, halo_col, 26)
		_draw_soft_ellipse(canvas, Vector2(cx, counter_rest_y - 86.0), 54.0, 52.0, Color(fl_base.r, fl_base.g, fl_base.b, halo_a * 0.55), 22)

		# Soft cool marble reflection & contact shadow on the pale marble counter
		var bowl_w_mix: float = lerpf(42.0 if vessel_id == "cup" else 34.0, 64.0, churn_morph)
		_draw_soft_ellipse(canvas, Vector2(cx, counter_rest_y + 3.0), bowl_w_mix * 1.25, 11.0, Color(0.46, 0.58, 0.72, 0.24), 22)
		_draw_soft_ellipse(canvas, Vector2(cx, counter_rest_y + 1.0), bowl_w_mix * 0.85, 7.0, Color(0.28, 0.36, 0.48, 0.30), 20)

		# Subtle crystal reflection sheen right on the pale marble under the glass goblet foot
		if vessel_id == "cup" and churn_morph < 0.85:
			var ref_a: float = (1.0 - churn_morph) * 0.34
			_draw_soft_ellipse(canvas, Vector2(cx, counter_rest_y + 5.0), 34.0, 5.5, Color(0.84, 0.96, 1.0, ref_a), 18)

		# Frosted crystal & silver cone-holder back pedestal (drawn BEHIND waffle cone!)
		if vessel_id == "cone" and churn_morph < 0.95:
			_draw_cone_holder_back(canvas, cx, counter_rest_y, 1.0 - churn_morph)

		# Back swirling snow-crystal ribbons while churning
		if churn_morph > 0.04:
			_draw_churn_swirl(canvas, cx, counter_rest_y - 78.0, true, churn_morph)

	# ------------------------------------------------------------------
	# LAYER 2: CRISP 16-BIT HERO SPRITES (SUNDAE / CONE / CHURN BOWL)
	# ------------------------------------------------------------------
	func _draw_hero_sprites(canvas: Control) -> void:
		var w: float = canvas.size.x
		var h: float = canvas.size.y
		if w <= 8.0 or h <= 8.0:
			return

		var cx: float = floorf(w * 0.51)
		var counter_rest_y: float = floorf(h * 0.785)
		var pop_scale: float = 1.0 + sin(preview_pop * PI) * 0.08
		var bob_y: float = sin(clock * 2.5) * 2.0

		var fl: Dictionary = _get_flavor_dict()
		var syrup_col: Color = fl.get("base", Color("#FF7EA8")) as Color
		# Keep sprite bright & vivid with a subtle 22% pastel syrup modulation!
		var flavor_tint: Color = Color.WHITE.lerp(syrup_col, 0.22)

		# 1. Hero Finished Sundae or Waffle Cone (visible when not churning, smooth cross-morph!)
		var treat_alpha: float = clampf(1.0 - churn_morph * 1.15, 0.0, 1.0)
		if treat_alpha > 0.01:
			var treat_scale: float = pop_scale * lerpf(1.0, 0.86, churn_morph)
			var modulate_col := Color(flavor_tint.r, flavor_tint.g, flavor_tint.b, treat_alpha)
			if vessel_id == "cup" and sundae_crystal_tex != null:
				var tsz: Vector2 = sundae_crystal_tex.get_size()
				var draw_h: float = clampf(h * 0.43, 166.0, 182.0) * treat_scale
				var draw_w: float = draw_h * (tsz.x / maxf(1.0, tsz.y))
				var dst := Rect2(cx - draw_w * 0.5, counter_rest_y + 4.0 - draw_h + bob_y, draw_w, draw_h)
				canvas.draw_texture_rect(sundae_crystal_tex, dst, false, modulate_col)
			elif vessel_id == "cone" and waffle_cone_tex != null:
				var csz: Vector2 = waffle_cone_tex.get_size()
				var draw_h2: float = clampf(h * 0.44, 170.0, 186.0) * treat_scale
				var draw_w2: float = draw_h2 * (csz.x / maxf(1.0, csz.y))
				var cone_bot_y: float = counter_rest_y - 10.0
				var dst2 := Rect2(cx - draw_w2 * 0.5, cone_bot_y - draw_h2 + bob_y, draw_w2, draw_h2)
				canvas.draw_texture_rect(waffle_cone_tex, dst2, false, modulate_col)

		# 2. Enchanted Hammered-Silver Snow-Churning Bowl (prominent centered while churning!)
		var bowl_alpha: float = clampf(churn_morph * 1.15, 0.0, 1.0)
		if bowl_alpha > 0.01 and churn_bowl_tex != null:
			var bsz: Vector2 = churn_bowl_tex.get_size()
			var churn_pulse_spd: float = 13.0 if is_in_zone else 7.5
			var pulse_sin: float = sin(clock * churn_pulse_spd)
			var lift_boost: float = 0.05 if is_holding else 0.0
			var sx: float = (1.0 + pulse_sin * 0.055 + lift_boost * 0.4) * lerpf(0.84, 1.04, churn_morph)
			var sy: float = (1.0 - pulse_sin * 0.045 + lift_boost) * lerpf(0.84, 1.04, churn_morph)
			var rock_x: float = sin(clock * (18.0 if is_in_zone else 11.0)) * (3.5 if is_in_zone else 1.8)
			var base_h: float = clampf(h * 0.375, 144.0, 162.0) * lerpf(0.92, 1.06, fluffiness)
			var draw_w3: float = base_h * (bsz.x / maxf(1.0, bsz.y)) * sx
			var draw_h3: float = base_h * sy
			var bowl_tint: Color = Color.WHITE.lerp(syrup_col, 0.14)
			bowl_tint.a = bowl_alpha
			var dst3 := Rect2(
				cx - draw_w3 * 0.5 + rock_x,
				counter_rest_y + 4.0 - draw_h3 - absf(pulse_sin) * 3.0,
				draw_w3,
				draw_h3
			)
			canvas.draw_texture_rect(churn_bowl_tex, dst3, false, bowl_tint)

	# ------------------------------------------------------------------
	# LAYER 3: CONE-HOLDER FRONT, TOPPING SPARKLES, FROST GAUGES & TRIM
	# ------------------------------------------------------------------
	func _draw_parlor_art(canvas: Control) -> void:
		var w: float = canvas.size.x
		var h: float = canvas.size.y
		if w <= 8.0 or h <= 8.0:
			return

		var cx: float = floorf(w * 0.51)
		var counter_rest_y: float = floorf(h * 0.785)

		# Front silver/crystal ring collar hugging the waffle cone
		if vessel_id == "cone" and churn_morph < 0.95:
			_draw_cone_holder_front(canvas, cx, counter_rest_y, 1.0 - churn_morph)

		# Foreground swirling snow-crystal ribbons while churning
		if churn_morph > 0.04:
			_draw_churn_swirl(canvas, cx, counter_rest_y - 78.0, false, churn_morph)

		# Floating topping sparkle aura around the finished treat
		if churn_morph < 0.85:
			_draw_topping_sparkles(canvas, cx, counter_rest_y - 108.0, 1.0 - churn_morph)

		# Royal ★★★ orbiting golden stars when crafted at 3 stars
		if crafted_stars >= 3 and churn_morph < 0.25:
			for si: int in range(3):
				var a: float = clock * 2.0 + float(si) * (TAU / 3.0)
				var sx: float = cx + cos(a) * 68.0
				var sy: float = counter_rest_y - 118.0 + sin(a) * 22.0
				_draw_sparkle_4pt(canvas, Vector2(sx, sy), 4.6, Color("#ffe66d"), Color.WHITE)

		# Foreground drifting crystalline snowflakes + celebration burst particles
		_draw_snowflakes(canvas, w, h, false)
		_draw_burst_particles(canvas)

		# Left Vertical Frost-Control Gauge (carved frosted-wood & brass + sapphire gradient!)
		_draw_vertical_frost_meter(canvas, w, h)

		# Bottom Horizontal «Пышность пломбира» Meter (carved frosted-wood & brass plaque!)
		_draw_fluffiness_bar(canvas, w, h)

		# Crisp dark-wood & frosted-gold inner border around stage
		canvas.draw_rect(Rect2(0.0, 0.0, w, h), Color("#593a21"), false, 2.0)
		canvas.draw_rect(Rect2(2.0, 2.0, w - 4.0, h - 4.0), Color(0.86, 0.95, 1.0, 0.34), false, 1.0)

	func _draw_cone_holder_back(canvas: Control, cx: float, base_y: float, alpha: float) -> void:
		# Frosted crystal & brushed-silver pedestal foot
		_draw_soft_ellipse(canvas, Vector2(cx, base_y - 1.0), 31.0, 7.5, Color(0.28, 0.44, 0.62, 0.92 * alpha), 20)
		_draw_soft_ellipse(canvas, Vector2(cx, base_y - 2.5), 28.0, 6.2, Color(0.76, 0.91, 0.99, 0.95 * alpha), 20)
		_draw_soft_ellipse(canvas, Vector2(cx - 5.0, base_y - 4.0), 14.0, 2.8, Color(0.97, 0.99, 1.0, 0.86 * alpha), 14)

		# Sleek fluted silver stem rising from crystal foot
		canvas.draw_rect(Rect2(cx - 5.5, base_y - 44.0, 11.0, 40.0), Color(0.32, 0.46, 0.62, 0.92 * alpha))
		canvas.draw_rect(Rect2(cx - 4.0, base_y - 44.0, 8.0, 39.0), Color(0.78, 0.90, 0.98, 0.95 * alpha))
		canvas.draw_rect(Rect2(cx - 2.5, base_y - 43.0, 2.5, 37.0), Color(0.98, 1.0, 1.0, 0.90 * alpha))

		# Back half of silver holding ring + curved wire supports (hugging cone snugly!)
		canvas.draw_line(Vector2(cx - 4.0, base_y - 20.0), Vector2(cx - 21.0, base_y - 54.0), Color(0.42, 0.58, 0.74, 0.92 * alpha), 3.0)
		canvas.draw_line(Vector2(cx + 4.0, base_y - 20.0), Vector2(cx + 21.0, base_y - 54.0), Color(0.42, 0.58, 0.74, 0.92 * alpha), 3.0)
		canvas.draw_line(Vector2(cx - 4.0, base_y - 20.0), Vector2(cx - 21.0, base_y - 54.0), Color(0.88, 0.96, 1.0, 0.90 * alpha), 1.4)
		canvas.draw_line(Vector2(cx + 4.0, base_y - 20.0), Vector2(cx + 21.0, base_y - 54.0), Color(0.88, 0.96, 1.0, 0.90 * alpha), 1.4)
		canvas.draw_arc(Vector2(cx, base_y - 54.0), 21.5, PI, TAU, 18, Color(0.36, 0.52, 0.68, 0.90 * alpha), 4.0)
		canvas.draw_arc(Vector2(cx, base_y - 54.0), 21.5, PI, TAU, 18, Color(0.82, 0.94, 1.0, 0.90 * alpha), 2.0)

	func _draw_cone_holder_front(canvas: Control, cx: float, base_y: float, alpha: float) -> void:
		# Front curved frosted-silver ring hugging the waffle cone
		var ring_y: float = base_y - 54.0
		var pts_out := PackedVector2Array()
		var pts_in := PackedVector2Array()
		for i: int in range(15):
			var t: float = float(i) / 14.0
			var a: float = lerpf(0.06, PI - 0.06, t)
			pts_out.append(Vector2(cx + cos(a) * 22.0, ring_y + sin(a) * 6.8))
			pts_in.append(Vector2(cx + cos(a) * 21.0, ring_y + sin(a) * 5.8))
		canvas.draw_polyline(pts_out, Color(0.28, 0.44, 0.60, 0.95 * alpha), 5.0)
		canvas.draw_polyline(pts_in, Color(0.86, 0.96, 1.0, 0.98 * alpha), 2.5)
		# Cute front crystal gem clasp on silver ring
		canvas.draw_circle(Vector2(cx, ring_y + 6.5), 4.0, Color(0.32, 0.52, 0.72, 0.95 * alpha))
		canvas.draw_circle(Vector2(cx, ring_y + 6.5), 2.6, Color(0.82, 0.97, 1.0, 0.98 * alpha))
		_draw_sparkle_4pt(canvas, Vector2(cx - 10.0, ring_y + 4.5), 2.5, Color(1.0, 1.0, 1.0, 0.90 * alpha), Color(0.82, 0.98, 1.0, 0.95 * alpha))

	func _draw_topping_sparkles(canvas: Control, cx: float, cy: float, alpha: float) -> void:
		var fl: Dictionary = _get_flavor_dict()
		var fl_hi: Color = fl.get("light", Color("#FFD6E6")) as Color
		match topping_id:
			"pine_nuts":
				# Warm golden pine-nut diamond glints & honey motes floating gently around the treat
				for i: int in range(6):
					var fi: float = float(i)
					var ang: float = clock * 1.1 + fi * (TAU / 6.0)
					var px: float = cx + cos(ang) * (54.0 + 10.0 * sin(clock * 1.8 + fi))
					var py: float = cy + sin(ang * 1.3) * 42.0
					var tw: float = (0.55 + 0.45 * sin(clock * 3.8 + fi * 1.4)) * alpha
					var d := Vector2(px, py)
					var poly := PackedVector2Array([
						d + Vector2(0.0, -3.5),
						d + Vector2(2.6, 0.0),
						d + Vector2(0.0, 3.5),
						d + Vector2(-2.6, 0.0),
					])
					canvas.draw_colored_polygon(poly, Color(0.96, 0.78, 0.36, tw * 0.90))
					canvas.draw_circle(d + Vector2(-0.5, -0.8), 1.1, Color(1.0, 0.98, 0.84, tw))
			"stardust":
				# Sparkling 4-pt pastel sugar stars orbiting the sundae/cone
				var star_cols: Array[Color] = [Color("#FFE86E"), Color("#9CF4FF"), Color("#E6B8FF")]
				for i: int in range(7):
					var fi: float = float(i)
					var ang: float = clock * 1.45 + fi * (TAU / 7.0)
					var px: float = cx + cos(ang) * (58.0 + 8.0 * sin(clock * 2.2 + fi))
					var py: float = cy - 6.0 + sin(ang * 1.4) * 46.0
					var tw: float = (0.62 + 0.38 * sin(clock * 4.8 + fi * 1.7)) * alpha
					var sc: Color = star_cols[i % star_cols.size()]
					sc.a = tw
					_draw_sparkle_4pt(canvas, Vector2(px, py), 3.6 * (0.75 + 0.35 * tw), sc, Color(1.0, 1.0, 1.0, tw))
			"berry":
				# Lively ruby-rose berry sparkles & pastel glints hovering around the scoops
				for i: int in range(6):
					var fi: float = float(i)
					var ang: float = clock * 1.25 + fi * (TAU / 6.0)
					var px: float = cx + cos(ang) * (54.0 + 9.0 * cos(clock * 2.0 + fi))
					var py: float = cy - 4.0 + sin(ang * 1.3) * 44.0
					var tw: float = (0.58 + 0.42 * sin(clock * 4.2 + fi * 1.5)) * alpha
					var bc: Color = Color("#FF6A94") if (i % 2 == 0) else fl_hi
					bc.a = tw
					_draw_sparkle_4pt(canvas, Vector2(px, py), 3.2, bc, Color(1.0, 0.96, 0.98, tw))

	func _draw_churn_swirl(canvas: Control, cx: float, cy: float, back_pass: bool, morph: float) -> void:
		var boost: float = (1.0 if is_in_zone else 0.58) * morph
		# Orbiting animated snow-crystal ribbons around the silver churning bowl
		for ri: int in range(3):
			var ring_y: float = cy - 30.0 + float(ri) * 28.0
			var rx: float = 68.0 + float(ri) * 11.0
			var ry: float = 14.0
			var ang_start: float = swirl_angle + float(ri) * 2.1
			var steps: int = 14
			var prev_pt: Vector2 = Vector2.ZERO
			var has_prev: bool = false
			for k: int in range(steps):
				var frac: float = float(k) / float(steps - 1)
				var a: float = ang_start + frac * PI * 1.25
				var is_back: bool = sin(a) < 0.0
				if is_back != back_pass:
					has_prev = false
					continue
				var pt := Vector2(cx + cos(a) * rx, ring_y + sin(a) * ry)
				if has_prev:
					var col: Color = Color(1.0, 0.92, 0.52, 0.80 * boost) if (is_in_zone and ri == 1) else Color(0.76, 0.96, 1.0, 0.74 * boost)
					canvas.draw_line(prev_pt, pt, col, 2.8 if is_in_zone else 2.0)
				prev_pt = pt
				has_prev = true

			# Orbiting miniature snowflake crystal riding the swirl front
			if not back_pass:
				var lead_a: float = ang_start + PI * 1.25
				if sin(lead_a) >= 0.0:
					var lead_pt := Vector2(cx + cos(lead_a) * rx, ring_y + sin(lead_a) * ry)
					_draw_snowflake_6arm(canvas, lead_pt, 4.5, Color(0.95, 0.99, 1.0, 0.92 * boost), 1.4)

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
		var active_alpha: float = 1.0 if is_churning else 0.86

		# Radiant sapphire-cyan aura when churning inside the sweet zone
		if is_churning and is_in_zone:
			var pulse: float = 0.5 + 0.5 * sin(clock * 9.0)
			canvas.draw_rect(
				Rect2(r.position.x - 6.0, r.position.y - 8.0, r.size.x + 12.0, r.size.y + 16.0),
				Color(0.45, 0.95, 1.0, 0.24 + 0.14 * pulse)
			)

		# Carved frosted-wood & brass vertical housing
		canvas.draw_style_box(_wood_frame_box, Rect2(r.position.x - 5.0, r.position.y - 5.0, r.size.x + 10.0, r.size.y + 10.0))

		# Sapphire icy gradient glass tube interior
		var tube_segs: int = 16
		var sh: float = r.size.y / float(tube_segs)
		for si: int in range(tube_segs):
			var t: float = float(si) / float(tube_segs - 1)
			var gcol: Color = Color("#2a68aa").lerp(Color("#0c1c3b"), t)
			gcol.a = 0.94 * active_alpha
			canvas.draw_rect(Rect2(r.position.x, r.position.y + float(si) * sh, r.size.x, ceilf(sh) + 0.5), gcol)

		# Fine frosty glass scale ticks
		for ti: int in range(1, 10):
			var ty: float = r.position.y + r.size.y * (float(ti) / 10.0)
			var tw_t: float = 7.0 if (ti % 2 == 0) else 4.0
			canvas.draw_rect(Rect2(r.position.x + 2.0, floorf(ty), tw_t, 1.0), Color(0.76, 0.93, 1.0, 0.40 * active_alpha))

		# Shimmering sapphire-cyan & warm gold «Воздушный пломбир» Sweet Zone
		var z_top_norm: float = clampf(zone_center + zone_half_h, 0.0, 1.0)
		var z_bot_norm: float = clampf(zone_center - zone_half_h, 0.0, 1.0)
		var zy0: float = r.position.y + (1.0 - z_top_norm) * r.size.y
		var zy1: float = r.position.y + (1.0 - z_bot_norm) * r.size.y
		var zh: float = maxf(8.0, zy1 - zy0)
		var zone_rect := Rect2(r.position.x + 2.0, zy0, r.size.x - 4.0, zh)

		canvas.draw_rect(zone_rect, Color(0.32, 0.88, 1.0, (0.62 if is_in_zone else 0.42) * active_alpha))
		var mid_band := Rect2(zone_rect.position.x + 2.0, zy0 + zh * 0.28, zone_rect.size.x - 4.0, zh * 0.44)
		canvas.draw_rect(mid_band, Color(1.0, 0.88, 0.42, (0.56 if is_in_zone else 0.28) * active_alpha))
		var z_border_col := Color(1.0, 0.90, 0.44, (0.98 if is_in_zone else 0.82) * active_alpha)
		canvas.draw_rect(Rect2(r.position.x - 1.0, zy0, r.size.x + 2.0, 3.0), z_border_col)
		canvas.draw_rect(Rect2(r.position.x - 1.0, zy1 - 3.0, r.size.x + 2.0, 3.0), z_border_col)
		canvas.draw_rect(zone_rect, Color(0.84, 0.98, 1.0, 0.80 * active_alpha), false, 1.0)

		# Inner frosty brass rim around glass trough
		canvas.draw_rect(r, Color("#88badf", 0.72), false, 1.0)

		# Ornate riveted brass endcaps (top & bottom)
		for cap_y: float in [r.position.y - 8.0, r.end.y + 1.0]:
			canvas.draw_rect(Rect2(r.position.x - 6.0, cap_y, r.size.x + 12.0, 7.0), Color("#5c3712"))
			canvas.draw_rect(Rect2(r.position.x - 5.0, cap_y + 1.0, r.size.x + 10.0, 5.0), Color("#ce9535"))
			canvas.draw_rect(Rect2(r.position.x - 4.0, cap_y + 1.0, r.size.x + 8.0, 2.0), Color("#ffea9a"))
			canvas.draw_circle(Vector2(r.position.x - 2.0, cap_y + 3.5), 1.4, Color("#fff7cc"))
			canvas.draw_circle(Vector2(r.end.x + 2.0, cap_y + 3.5), 1.4, Color("#fff7cc"))

		# Floating Glowing Snowflake Marker
		var my: float = r.position.y + (1.0 - clampf(marker_pos, 0.0, 1.0)) * r.size.y
		var mx: float = r.position.x + r.size.x * 0.5
		if is_churning and is_holding:
			var lift_col := Color(0.72, 0.98, 1.0, 0.90)
			canvas.draw_line(Vector2(mx - 6.0, my + 13.0), Vector2(mx, my + 8.0), lift_col, 2.0)
			canvas.draw_line(Vector2(mx + 6.0, my + 13.0), Vector2(mx, my + 8.0), lift_col, 2.0)

		var halo_c := Color(1.0, 0.92, 0.48, 0.56) if (is_churning and is_in_zone) else Color(0.56, 0.94, 1.0, 0.42 * active_alpha)
		canvas.draw_circle(Vector2(mx, my), 13.0, halo_c)
		canvas.draw_circle(Vector2(mx, my), 8.5, Color(0.12, 0.24, 0.44, 0.90 * active_alpha))
		canvas.draw_arc(Vector2(mx, my), 8.5, 0.0, TAU, 18, Color("#f2cf70", 0.85 * active_alpha), 1.2)
		var sf_col := Color("#fff8c6") if (is_churning and is_in_zone) else Color(0.88, 0.99, 1.0, active_alpha)
		_draw_snowflake_6arm(canvas, Vector2(mx, my), 8.5, sf_col, 1.8)
		canvas.draw_circle(Vector2(mx, my), 2.2, Color.WHITE)

		# Crisp vertical glass reflection highlight
		canvas.draw_rect(Rect2(r.position.x + 3.0, r.position.y + 4.0, 2.0, r.size.y - 8.0), Color(1.0, 1.0, 1.0, 0.26 * active_alpha))

	func _draw_fluffiness_bar(canvas: Control, w: float, h: float) -> void:
		var br: Rect2 = _get_fluff_bar_rect(w, h)
		# Unified carved frosted-wood & brass instrument plaque resting cleanly on the wood apron
		var plaque_rect := Rect2(10.0, br.position.y - 22.0, w - 20.0, h - (br.position.y - 22.0) - 5.0)
		canvas.draw_style_box(_wood_frame_box, plaque_rect)
		# Tiny brass corner rivets on plaque
		for rx: float in [plaque_rect.position.x + 6.0, plaque_rect.end.x - 6.0]:
			for ry: float in [plaque_rect.position.y + 6.0, plaque_rect.end.y - 6.0]:
				canvas.draw_circle(Vector2(rx, ry), 2.0, Color("#c99132"))
				canvas.draw_circle(Vector2(rx - 0.5, ry - 0.5), 0.9, Color("#fff1a8"))

		# Recessed sapphire trough frame
		canvas.draw_style_box(_brass_inner_box, Rect2(br.position.x - 2.0, br.position.y - 2.0, br.size.x + 4.0, br.size.y + 4.0))

		# Smooth sapphire-to-icy-cyan-to-gold gradient fill
		var fill_ratio: float = clampf(fluffiness, 0.0, 1.0)
		var fill_w: float = floorf((br.size.x - 2.0) * fill_ratio)
		if fill_w >= 2.0:
			var fx0: float = br.position.x + 1.0
			var fy0: float = br.position.y + 1.0
			var fh: float = br.size.y - 2.0
			var grad_steps: int = maxi(4, int(fill_w / 10.0))
			var step_w: float = fill_w / float(grad_steps)
			for gi: int in range(grad_steps):
				var gx: float = fx0 + float(gi) * step_w
				var norm_x: float = clampf((gx - fx0) / maxf(1.0, br.size.x - 2.0), 0.0, 1.0)
				var gcol: Color
				if norm_x < STAR_2_THRESHOLD:
					gcol = Color("#1f64b8").lerp(Color("#54d8f6"), norm_x / STAR_2_THRESHOLD)
				elif norm_x < STAR_3_THRESHOLD:
					gcol = Color("#54d8f6").lerp(Color("#7ff2dc"), (norm_x - STAR_2_THRESHOLD) / maxf(0.01, STAR_3_THRESHOLD - STAR_2_THRESHOLD))
				else:
					gcol = Color("#f2c244").lerp(Color("#fff196"), (norm_x - STAR_3_THRESHOLD) / maxf(0.01, 1.0 - STAR_3_THRESHOLD))
				canvas.draw_rect(Rect2(gx, fy0, ceilf(step_w) + 0.5, fh), gcol)
			# Bright icy glass highlight ribbon across top of fill
			canvas.draw_rect(Rect2(fx0, fy0, fill_w, 4.5), Color(1.0, 1.0, 1.0, 0.42))
			# Animated sweeping frost gleam
			var gleam_x: float = fx0 + fmod(clock * 115.0, maxf(24.0, fill_w + 30.0)) - 15.0
			var gx0: float = clampf(gleam_x, fx0, fx0 + fill_w)
			var gx1: float = clampf(gleam_x + 14.0, fx0, fx0 + fill_w)
			if gx1 - gx0 > 1.0:
				canvas.draw_rect(Rect2(gx0, fy0, gx1 - gx0, fh), Color(1.0, 1.0, 1.0, 0.36))

		# Crisp golden brass star dividers at 40% (★), 72% (★★), 90% (★★★)
		for thresh: float in [STAR_1_THRESHOLD, STAR_2_THRESHOLD, STAR_3_THRESHOLD]:
			var tx: float = floorf(br.position.x + br.size.x * thresh)
			var reached: bool = fill_ratio >= thresh
			var tcol: Color = Color("#ffe978") if reached else Color("#b6cbe0", 0.72)
			canvas.draw_rect(Rect2(tx - 1.5, br.position.y - 3.0, 3.0, br.size.y + 6.0), Color("#2c180b"))
			canvas.draw_rect(Rect2(tx - 0.8, br.position.y - 2.5, 1.6, br.size.y + 5.0), tcol)
			canvas.draw_circle(Vector2(tx, br.position.y - 2.0), 2.2, tcol)
			canvas.draw_circle(Vector2(tx, br.end.y + 2.0), 2.2, tcol)

		# Bright brass inner bezel around bar
		canvas.draw_rect(br, Color("#e2b453"), false, 1.5)

	# ------------------------------------------------------------------
	# LAYER 4: RAZOR-SHARP LINEAR TRUETYPE OVERLAY LABELS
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

		var hdr_bg := Rect2(56.0, 7.0, w - 66.0, 24.0)
		canvas.draw_style_box(_wood_frame_box, hdr_bg)
		canvas.draw_string(
			bold_font,
			Vector2(hdr_bg.position.x + 9.0, hdr_bg.position.y + 16.5),
			hdr_text,
			HORIZONTAL_ALIGNMENT_LEFT,
			hdr_bg.size.x - 18.0,
			12,
			hdr_col
		)

		# Sweet-zone callout tag next to the vertical frost tube
		var mr: Rect2 = _get_meter_rect(w, h)
		var zy_mid: float = clampf(
			mr.position.y + (1.0 - zone_center) * mr.size.y,
			mr.position.y + 16.0,
			mr.end.y - 16.0
		)
		var tag_w: float = 132.0
		var tag_h: float = 20.0
		var tag_rect := Rect2(mr.end.x + 8.0, floorf(zy_mid - tag_h * 0.5), tag_w, tag_h)
		var tag_alpha: float = 0.94 if is_churning else 0.78
		canvas.draw_rect(tag_rect, Color(0.11, 0.19, 0.32, 0.86 * tag_alpha))
		var tag_border: Color = Color(1.0, 0.88, 0.42, tag_alpha) if (is_churning and is_in_zone) else Color(0.68, 0.90, 1.0, 0.82 * tag_alpha)
		canvas.draw_rect(tag_rect, tag_border, false, 1.2)
		var tag_txt_col: Color = Color("#FFF4B2") if (is_churning and is_in_zone) else Color(0.88, 0.98, 1.0, tag_alpha)
		canvas.draw_string(
			bold_font,
			Vector2(tag_rect.position.x + 5.0, tag_rect.position.y + 14.0),
			"◀ Воздушный пломбир",
			HORIZONTAL_ALIGNMENT_LEFT,
			tag_w - 8.0,
			10,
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
			11,
			right_col
		)

		# Crisp star threshold labels directly beneath the bar (★ 40%, ★★ 72%, ★★★ 90%)
		var foot_font: Font = body_font if body_font != null else bold_font
		var foot_y: float = br.end.y + 13.0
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
			Color("#FFE875") if fluffiness >= STAR_1_THRESHOLD else Color("#D8DFEC")
		)
		canvas.draw_string(
			foot_font,
			Vector2(m2_x - 30.0, foot_y),
			"★★ 72%",
			HORIZONTAL_ALIGNMENT_CENTER,
			60.0,
			11,
			Color("#FFE875") if fluffiness >= STAR_2_THRESHOLD else Color("#D8DFEC")
		)
		canvas.draw_string(
			foot_font,
			Vector2(m3_x - 36.0, foot_y),
			"★★★ 90%",
			HORIZONTAL_ALIGNMENT_CENTER,
			72.0,
			11,
			Color("#FFE875") if fluffiness >= STAR_3_THRESHOLD else Color("#D8DFEC")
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
	_stage_canvas.bg_tex = _get_cached_tex(PATH_PARLOR_BG)
	_stage_canvas.sundae_crystal_tex = _get_cached_tex(PATH_SUNDAE_CRYSTAL)
	_stage_canvas.waffle_cone_tex = _get_cached_tex(PATH_WAFFLE_CONE)
	_stage_canvas.churn_bowl_tex = _get_cached_tex(PATH_ICE_CHURN_BOWL)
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
	right_col.add_theme_constant_override("separation", 4)
	root_hbox.add_child(right_col)

	_build_order_card(right_col)
	_build_builder_card(right_col)
	_build_action_result_card(right_col)


func _build_order_card(parent: VBoxContainer) -> void:
	_order_card = PanelContainer.new()
	_order_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_order_card.add_theme_stylebox_override("panel", _make_card_style(PATH_CARD_WOOD, 9, 9, 5, 5))
	parent.add_child(_order_card)

	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 4)
	_order_card.add_child(v)

	var top_row := HBoxContainer.new()
	top_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_theme_constant_override("separation", 8)
	v.add_child(top_row)

	# Cozy 68x68 frosted-sky-parchment portrait medallion with inner gold border & snug character fit
	var port_frame := PanelContainer.new()
	port_frame.custom_minimum_size = Vector2(68.0, 68.0)
	port_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	port_frame.mouse_filter = Control.MOUSE_FILTER_STOP
	port_frame.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	port_frame.gui_input.connect(_on_portrait_gui_input)
	var port_sb := StyleBoxFlat.new()
	port_sb.bg_color = Color("#E6EFF8")
	port_sb.border_color = Color("#B8842E")
	port_sb.set_border_width_all(2)
	port_sb.set_corner_radius_all(9)
	port_sb.shadow_color = Color(0.18, 0.12, 0.06, 0.30)
	port_sb.shadow_size = 2
	port_sb.content_margin_left = 2
	port_sb.content_margin_right = 2
	port_sb.content_margin_top = 2
	port_sb.content_margin_bottom = 2
	port_frame.add_theme_stylebox_override("panel", port_sb)
	top_row.add_child(port_frame)

	var port_clip := Panel.new()
	port_clip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	port_clip.size_flags_vertical = Control.SIZE_EXPAND_FILL
	port_clip.clip_contents = true
	port_clip.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	port_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var clip_sb := StyleBoxFlat.new()
	clip_sb.bg_color = Color("#E6EFF8")
	clip_sb.set_corner_radius_all(7)
	port_clip.add_theme_stylebox_override("panel", clip_sb)
	port_frame.add_child(port_clip)

	var port_bg := _FrostedPortraitBackdrop.new()
	port_clip.add_child(port_bg)

	_portrait_img = TextureRect.new()
	_portrait_img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_portrait_img.anchor_left = 0.0
	_portrait_img.anchor_top = 0.0
	_portrait_img.anchor_right = 1.0
	_portrait_img.anchor_bottom = 1.0
	# Slight negative margin zooms the character snugly so it fills ~80-85% of the 68x68 medallion cleanly!
	_portrait_img.offset_left = -3.0
	_portrait_img.offset_top = -1.0
	_portrait_img.offset_right = 3.0
	_portrait_img.offset_bottom = 3.0
	_portrait_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait_img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	port_clip.add_child(_portrait_img)

	var port_rim := _FrostedPortraitRimOverlay.new()
	port_clip.add_child(port_rim)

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
	_cycle_guest_btn.text = "Другой →"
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
	_match_pill_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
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
	_result_title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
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
		_order_card.add_theme_stylebox_override("panel", _make_card_style(card_path, 9, 9, 5, 5))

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
