class_name EndlessHubModal
extends Control

## Endless Cozy Life Hub («Вестник Попухово», «Детский сад Гнездюха», «Летопись Года») ([N]).
## Handcrafted 16-bit carved wood, birch-scroll, and parchment storybook modal with:
## - Tab 0 (TAB_GAZETTE): Morning Newspaper «Вестник Попухово», Daily Event, Streak, Nest Guest,
##                        and 3 Daily Procedural Order Cards with Rainbow Button rewards.
## - Tab 1 (TAB_NURSERY): Gnezdyuh's Nursery with animated tinted Baby Popushok Cradle,
##                        3 daily care actions, and «Книга поколений» Graduated Babies Hall of Fame.
## - Tab 2 (TAB_ALMANAC): «Летопись Года и Рекорды Попухово» with Year Selector, Golden Trophy,
##                        Crown Prestige badge, and 2-column annual/all-time milestone ledger.

const TAB_GAZETTE := 0
const TAB_NURSERY := 1
const TAB_ALMANAC := 2
const PANEL_SIZE := Vector2(980.0, 612.0)

# New Endless 16-bit Icons
const TEX_RAINBOW_BTN: Texture2D = preload("res://assets/original/icons/icon_rainbow_button.png")
const TEX_GAZETTE: Texture2D = preload("res://assets/original/icons/icon_puh_gazette.png")
const TEX_STAR_TROPHY: Texture2D = preload("res://assets/original/icons/icon_star_trophy.png")
const TEX_BABY_RATTLE: Texture2D = preload("res://assets/original/icons/icon_baby_rattle.png")
const TEX_STAR_BERRY_GOLD: Texture2D = preload("res://assets/original/icons/icon_star_berry_gold.png")
const TEX_NEST_GUEST_TEA: Texture2D = preload("res://assets/original/icons/icon_nest_guest_tea.png")

# Supporting Popuhovo Icons
const TEX_ICON_FLUFF: Texture2D = preload("res://assets/original/ui/icon_hud_fluff.png")
const TEX_ICON_CROWN_GOLD: Texture2D = preload("res://assets/original/ui/icon_hud_crown_gold.png")
const TEX_ICON_CROWN_GREY: Texture2D = preload("res://assets/original/ui/icon_hud_crown_grey.png")
const TEX_ICON_CROP: Texture2D = preload("res://assets/original/icons/crop_golden_honeyberry.png")
const TEX_ICON_DISH: Texture2D = preload("res://assets/original/icons/dish_berry_jam.png")
const TEX_ICON_BURROW: Texture2D = preload("res://assets/original/icons/icon_amethyst_gem.png")

# Native Popuhovo Carved Wood, Parchment & Birch-Scroll UI Textures
const TEX_CELL_NORMAL: Texture2D = preload("res://assets/original/ui/cal_cell_normal.png")
const TEX_CELL_FESTIVAL: Texture2D = preload("res://assets/original/ui/cal_cell_festival.png")
const TEX_CELL_BIRTHDAY: Texture2D = preload("res://assets/original/ui/cal_cell_birthday.png")
const TEX_CELL_TODAY: Texture2D = preload("res://assets/original/ui/cal_cell_today.png")

const TEX_DARKPILL_NORMAL: Texture2D = preload("res://assets/original/ui/ui_hud_darkpill_normal.png")
const TEX_DARKPILL_HOVER: Texture2D = preload("res://assets/original/ui/ui_hud_darkpill_hover.png")
const TEX_DARKPILL_PRESSED: Texture2D = preload("res://assets/original/ui/ui_hud_darkpill_pressed.png")

const TEX_PILL_NORMAL: Texture2D = preload("res://assets/original/ui/ui_hud_pill_normal.png")
const TEX_PILL_HOVER: Texture2D = preload("res://assets/original/ui/ui_hud_pill_hover.png")
const TEX_PILL_PRESSED: Texture2D = preload("res://assets/original/ui/ui_hud_pill_pressed.png")

const TEX_BTN_NORMAL: Texture2D = preload("res://assets/original/ui/ui_btn_normal.png")
const TEX_BTN_HOVER: Texture2D = preload("res://assets/original/ui/ui_btn_hover.png")
const TEX_BTN_PRESSED: Texture2D = preload("res://assets/original/ui/ui_btn_pressed.png")
const TEX_BTN_DISABLED: Texture2D = preload("res://assets/original/ui/ui_btn_disabled.png")

const TEX_BTN_COMPACT_NORMAL: Texture2D = preload("res://assets/original/ui/ui_btn_compact_normal.png")
const TEX_BTN_COMPACT_HOVER: Texture2D = preload("res://assets/original/ui/ui_btn_compact_hover.png")
const TEX_BTN_COMPACT_PRESSED: Texture2D = preload("res://assets/original/ui/ui_btn_compact_pressed.png")
const TEX_BTN_COMPACT_DISABLED: Texture2D = preload("res://assets/original/ui/ui_btn_compact_disabled.png")

const TEX_PORTRAIT_WREATH: Texture2D = preload("res://assets/original/ui/ui_portrait_wreath.png")

const BLOCKING_SIBLINGS: Array[String] = [
	"TitleMenu",
	"PauseMenu",
	"JournalModal",
	"DialogueBox",
	"PuhflixOverlay",
	"SalonWardrobeModal",
	"MinigamesModal",
	"GreenhouseGardenModal",
	"PostboxModal",
	"AlbumModal",
	"CalendarModal",
	"PhotoModeOverlay",
	"SwampMasterModal",
	"DragonCastleModal",
	"WanderingTraderModal",
	"CauldronModal",
	"BuildModeOverlay",
	"LoreActivitiesModal",
	"CouncilModal",
	"PuhVestnikModal",
	"SchoolLessonModal",
	"BelyashMinigameOverlay",
	"OrchestraModal",
]

const BABY_STAGE_NAMES: Array[String] = [
	"Крошечный пушочек",
	"Любопытный малыш",
	"Игривый непоседа",
	"Почти взрослый!",
]

const CARE_SPECS: Array[Dictionary] = [
	{
		"action": "feed",
		"label": "Покормить ягодкой",
		"done_label": "✓ Покормлен ягодкой",
		"icon": TEX_STAR_BERRY_GOLD,
		"tooltip": "Угостить малыша сладкой ягодкой (+рост и радость)",
	},
	{
		"action": "fluff",
		"label": "Распушить шёрстку",
		"done_label": "✓ Шёрстка распушена",
		"icon": TEX_ICON_FLUFF,
		"tooltip": "Аккуратно причесать и подпушить мягкую шёрстку малыша",
	},
	{
		"action": "play",
		"label": "Поиграть погремушкой",
		"done_label": "✓ Поиграли погремушкой",
		"icon": TEX_BABY_RATTLE,
		"tooltip": "Позвенеть ягодной погремушкой и развеселить малыша",
	},
]


## Custom animated baby Popushok preview for both the Cradle (full size) and Hall of Fame (mini badge).
class BabyPopushokPreview extends Control:
	var tint_color: Color = Color("#f6c4d4")
	var accent_color: Color = Color("#ffe599")
	var stage: int = 1
	var mini_mode: bool = false
	var interactive_pet: bool = true

	var _clock: float = 0.0
	var _blink_timer: float = 0.0
	var _blink_cooldown: float = 2.4
	var _hop_timer: float = 0.0
	var _hearts: Array[Dictionary] = []

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_clock = randf() * 5.0
		_blink_cooldown = randf_range(1.6, 3.8)
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func configure(tint_hex: String, accent_hex: String, growth_stage: int, is_mini: bool = false) -> void:
		tint_color = Color.from_string(tint_hex, Color("#f6c4d4")) if not tint_hex.is_empty() else Color("#f6c4d4")
		accent_color = Color.from_string(accent_hex, Color("#ffe599")) if not accent_hex.is_empty() else Color("#ffe599")
		stage = clampi(growth_stage, 1, 4)
		mini_mode = is_mini
		interactive_pet = not is_mini
		mouse_filter = Control.MOUSE_FILTER_IGNORE if is_mini else Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_ARROW if is_mini else Control.CURSOR_POINTING_HAND
		queue_redraw()

	func trigger_love_burst(count: int = 7) -> void:
		_hop_timer = 0.65
		var c := size * 0.5
		if c.x <= 1.0:
			c = Vector2(92.0, 68.0)
		for i in range(count):
			var spread_x := randf_range(-38.0, 38.0)
			var spread_y := randf_range(-16.0, 8.0)
			var is_star := (i % 3 == 0)
			_hearts.append({
				"pos": c + Vector2(spread_x, spread_y - 12.0),
				"vel": Vector2(randf_range(-14.0, 14.0), randf_range(-42.0, -24.0)),
				"life": 0.0,
				"max_life": randf_range(0.85, 1.35),
				"is_star": is_star,
				"col": Color("#ffd859") if is_star else Color("#ee5d7a").lerp(accent_color, 0.25),
				"sz": randf_range(4.2, 6.4),
			})
		queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if not interactive_pet:
			return
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				AudioSystem.play_chirp("player_baby")
				trigger_love_burst(5)
				accept_event()

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_clock += delta
		if _blink_timer > 0.0:
			_blink_timer = maxf(0.0, _blink_timer - delta)
		else:
			_blink_cooldown -= delta
			if _blink_cooldown <= 0.0:
				_blink_timer = 0.16
				_blink_cooldown = randf_range(2.2, 4.4)
		if _hop_timer > 0.0:
			_hop_timer = maxf(0.0, _hop_timer - delta)
		for i in range(_hearts.size() - 1, -1, -1):
			var h: Dictionary = _hearts[i]
			h["life"] = float(h["life"]) + delta
			if float(h["life"]) >= float(h["max_life"]):
				_hearts.remove_at(i)
			else:
				var p: Vector2 = h["pos"]
				var v: Vector2 = h["vel"]
				h["pos"] = p + v * delta
		queue_redraw()

	func _draw() -> void:
		if size.x < 4.0 or size.y < 4.0:
			return
		if mini_mode:
			_draw_mini()
		else:
			_draw_cradle_baby()

	func _draw_pixel_spark(pos: Vector2, r: float, col: Color) -> void:
		var px: float = floorf(pos.x)
		var py: float = floorf(pos.y)
		var arm: float = maxf(1.5, floorf(r))
		draw_rect(Rect2(px - 1.0, py - arm, 2.0, maxf(2.0, arm * 2.0)), col)
		draw_rect(Rect2(px - arm, py - 1.0, maxf(2.0, arm * 2.0), 2.0), col)
		draw_rect(Rect2(px - 1.0, py - 1.0, 2.0, 2.0), Color(1.0, 0.99, 0.92, col.a))

	func _draw_mini() -> void:
		var c: Vector2 = size * 0.5
		var bob: float = sin(_clock * 2.4) * 1.0
		var bc := Vector2(floorf(c.x), floorf(c.y + 1.0 + bob))
		var outline: Color = tint_color.darkened(0.56)
		var shade: Color = tint_color.darkened(0.16)
		var highlight: Color = tint_color.lightened(0.24)
		var belly: Color = accent_color.lerp(Color(1.0, 0.98, 0.92, 1.0), 0.50)
		var wing_col: Color = accent_color.lerp(Color.WHITE, 0.36)

		# Cozy warm medallion hearth glow & tiny woven nest contact shadow
		draw_circle(c, 18.5, Color(1.0, 0.94, 0.74, 0.28))
		draw_circle(c, 13.5, Color(accent_color.r, accent_color.g, accent_color.b, 0.18))
		draw_set_transform(Vector2(c.x, c.y + 14.5), 0.0, Vector2(1.0, 0.36))
		draw_circle(Vector2.ZERO, 14.0, Color(0.32, 0.18, 0.06, 0.24))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Feathered mini angel wings
		var flap: float = sin(_clock * 4.5) * 1.4
		for side: float in [-1.0, 1.0]:
			var wp := bc + Vector2(side * 13.5, -0.5 - flap)
			draw_circle(wp, 4.6, outline)
			draw_circle(wp + Vector2(side * 2.0, -2.5), 3.2, outline)
			draw_circle(wp, 3.5, wing_col)
			draw_circle(wp + Vector2(side * 2.0, -2.5), 2.2, wing_col.lightened(0.18))

		# Cozy rounded-tuft ears
		for side: float in [-1.0, 1.0]:
			var ep := bc + Vector2(side * 7.8, -10.8)
			draw_circle(ep, 5.2, outline)
			draw_circle(ep, 4.0, tint_color)
			draw_circle(ep + Vector2(0.0, 0.8), 2.2, accent_color.lerp(Color("#ffd8de"), 0.35))

		# Plump shaded fluffy body
		draw_circle(bc, 13.6, outline)
		draw_circle(bc + Vector2(-7.2, 4.2), 5.8, outline)
		draw_circle(bc + Vector2(7.2, 4.2), 5.8, outline)
		draw_circle(bc, 12.2, tint_color)
		draw_circle(bc + Vector2(-7.0, 4.2), 4.8, tint_color)
		draw_circle(bc + Vector2(7.0, 4.2), 4.8, tint_color)
		draw_circle(bc + Vector2(0.0, 3.4), 10.0, shade)
		draw_circle(bc + Vector2(-2.0, -3.5), 8.6, tint_color)
		draw_circle(bc + Vector2(-2.5, -5.8), 5.2, highlight)
		draw_circle(bc + Vector2(0.0, 4.4), 6.8, belly)

		# Little top curl tuft
		draw_circle(bc + Vector2(0.0, -12.6), 3.8, outline)
		draw_circle(bc + Vector2(0.0, -12.6), 2.8, accent_color)

		# Expressive eyes & rosy cheeks
		var eye_col := Color(0.14, 0.08, 0.08, 1.0)
		if _blink_timer > 0.0:
			draw_arc(bc + Vector2(-4.8, -0.5), 2.2, PI + 0.3, TAU - 0.3, 6, eye_col, 1.6)
			draw_arc(bc + Vector2(4.8, -0.5), 2.2, PI + 0.3, TAU - 0.3, 6, eye_col, 1.6)
		else:
			draw_circle(bc + Vector2(-4.8, -1.2), 2.4, eye_col)
			draw_circle(bc + Vector2(4.8, -1.2), 2.4, eye_col)
			draw_rect(Rect2(floorf(bc.x - 5.8), floorf(bc.y - 2.6), 1.5, 1.5), Color.WHITE)
			draw_rect(Rect2(floorf(bc.x + 3.8), floorf(bc.y - 2.6), 1.5, 1.5), Color.WHITE)

		draw_circle(bc + Vector2(-8.2, 2.0), 2.1, Color(0.98, 0.56, 0.64, 0.65))
		draw_circle(bc + Vector2(8.2, 2.0), 2.1, Color(0.98, 0.56, 0.64, 0.65))
		draw_arc(bc + Vector2(0.0, 1.6), 2.1, 0.25, PI - 0.25, 8, eye_col, 1.3)

	func _draw_cradle_baby() -> void:
		var c: Vector2 = size * 0.5
		var stage_scale: float = 0.88 + float(stage - 1) * 0.065
		var breathe: float = sin(_clock * 2.6) * 2.0
		var hop: float = 0.0
		if _hop_timer > 0.0:
			var hp: float = 1.0 - (_hop_timer / 0.65)
			hop = -sin(hp * PI) * 12.0
		var bc := Vector2(floorf(c.x), floorf(c.y + 2.0 + breathe + hop))

		# 1. Full-stage warm storybook nursery alcove & golden hearth glow
		var stage_w: float = size.x
		var stage_h: float = size.y
		var glow_pulse: float = 0.5 + 0.5 * sin(_clock * 2.2)
		# Soft warm parchment-to-hearth nursery backdrop & cozy wooden floor shelf
		draw_rect(Rect2(0.0, 0.0, stage_w, stage_h), Color("#fbf2dc"))
		var floor_y: float = floorf(c.y + 26.0)
		draw_rect(Rect2(0.0, floor_y, stage_w, maxf(2.0, stage_h - floor_y)), Color("#ebd7b2"))
		draw_rect(Rect2(0.0, floor_y, stage_w, 2.0), Color("#cfa76a", 0.65))
		draw_rect(Rect2(0.0, floor_y + 2.0, stage_w, 3.0), Color("#b48344", 0.16))

		var hearth_center := Vector2(c.x, c.y + 4.0)
		draw_set_transform(hearth_center, 0.0, Vector2(1.55, 0.96))
		draw_circle(Vector2.ZERO, 86.0, Color(0.98, 0.80, 0.42, 0.13 + 0.04 * glow_pulse))
		draw_circle(Vector2.ZERO, 62.0, Color(1.0, 0.89, 0.58, 0.22 + 0.05 * glow_pulse))
		draw_circle(Vector2.ZERO, 40.0, Color(1.0, 0.96, 0.80, 0.34))
		draw_circle(Vector2.ZERO, 24.0, Color(accent_color.r, accent_color.g, accent_color.b, 0.14))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Subtle floating golden hearth dust motes & corner nursery twinkle stars
		for mi in range(9):
			var mx: float = c.x + sin(_clock * 0.80 + float(mi) * 1.45) * minf(stage_w * 0.42, 54.0 + float(mi % 3) * 28.0)
			var my: float = c.y + 24.0 - fmod(_clock * 10.5 + float(mi) * 17.0, maxf(54.0, stage_h * 0.64))
			var ma: float = 0.24 + 0.42 * (0.5 + 0.5 * sin(_clock * 3.0 + float(mi) * 1.9))
			if mi % 3 == 0:
				_draw_pixel_spark(Vector2(mx, my), 2.2, Color(0.95, 0.78, 0.32, ma))
			else:
				draw_rect(Rect2(floorf(mx), floorf(my), 2.0, 2.0), Color(0.96, 0.82, 0.44, ma))

		# 2. Handcrafted Woven Willow & Quilted Moss Nest Cradle
		var cradle_y: float = floorf(c.y + 34.0)
		# Soft grounded basket shadow
		draw_set_transform(Vector2(c.x, cradle_y + 7.0), 0.0, Vector2(1.0, 0.34))
		draw_circle(Vector2.ZERO, 66.0, Color(0.24, 0.13, 0.05, 0.26))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Outer dark-walnut woven basket body (base + warm oak mid-layer)
		draw_set_transform(Vector2(c.x, cradle_y), 0.0, Vector2(1.0, 0.42))
		draw_circle(Vector2.ZERO, 62.0, Color("#3e210e"))
		draw_circle(Vector2(0.0, -3.0), 58.0, Color("#6b401e"))
		draw_circle(Vector2(0.0, -7.0), 54.0, Color("#965f2e"))
		draw_circle(Vector2(0.0, -10.0), 49.0, Color("#c48f48"))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Braided 16-bit wicker weave pattern wrapping around the front rim of the cradle
		for wi in range(13):
			var ang: float = lerpf(0.14, PI - 0.14, float(wi) / 12.0)
			var rx_w: float = cos(ang) * 53.0
			var ry_w: float = sin(ang) * 18.0
			var wx_px: float = floorf(c.x + rx_w)
			var wy_px: float = floorf(cradle_y - 2.0 + ry_w)
			var weave_col := Color("#d8a85e") if (wi % 2 == 0) else Color("#7d4d24")
			draw_rect(Rect2(wx_px - 3.0, wy_px - 2.0, 6.0, 4.0), weave_col)
			draw_rect(Rect2(wx_px - 3.0, wy_px + 2.0, 6.0, 2.0), Color("#4c2a12", 0.72))

		# Plush moss & cream quilted cushion tucked snugly inside the basket
		draw_set_transform(Vector2(c.x, cradle_y - 4.0), 0.0, Vector2(1.0, 0.38))
		draw_circle(Vector2.ZERO, 45.0, Color("#567e46"))
		draw_circle(Vector2(0.0, -2.0), 41.0, Color("#88b468"))
		draw_circle(Vector2(0.0, -4.0), 35.0, Color("#cfe0a2"))
		draw_circle(Vector2(0.0, -5.0), 26.0, Color("#f7eed0"))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Little cozy scalloped moss tufts & embroidered accent blanket edge on the cradle rim
		for ti in range(7):
			var ta: float = lerpf(0.24, PI - 0.24, float(ti) / 6.0)
			var tx: float = floorf(c.x + cos(ta) * 44.0)
			var ty: float = floorf(cradle_y - 5.0 + sin(ta) * 14.0)
			draw_circle(Vector2(tx, ty), 4.6, Color("#5e884a"))
			draw_circle(Vector2(tx - 0.5, ty - 1.0), 3.4, Color("#9ac674"))
			if ti % 2 == 1:
				draw_rect(Rect2(tx - 1.0, ty - 1.0, 2.0, 2.0), accent_color.lightened(0.22))

		# Cozy silk ribbon bow pinned at front-center of the willow cradle
		var bow_c := Vector2(floorf(c.x), floorf(cradle_y + 16.0))
		var bow_ol: Color = accent_color.darkened(0.45)
		draw_circle(bow_c + Vector2(-5.5, 0.0), 4.6, bow_ol)
		draw_circle(bow_c + Vector2(5.5, 0.0), 4.6, bow_ol)
		draw_circle(bow_c + Vector2(-5.5, 0.0), 3.2, accent_color)
		draw_circle(bow_c + Vector2(5.5, 0.0), 3.2, accent_color)
		draw_circle(bow_c, 3.2, Color("#ffd859"))
		draw_rect(Rect2(bow_c.x - 1.0, bow_c.y - 1.0, 2.0, 2.0), Color("#fff7cf"))

		# Soft contact shadow beneath baby Popushok (shrinks smoothly during happy hop!)
		var hop_shrink: float = clampf(1.0 + hop * 0.025, 0.65, 1.0)
		draw_set_transform(Vector2(c.x, cradle_y - 6.0), 0.0, Vector2(hop_shrink, 0.34 * hop_shrink))
		draw_circle(Vector2.ZERO, 24.0 * stage_scale, Color(0.26, 0.16, 0.08, 0.30))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# 3. Pixel-shaded Cozy Baby Popushok (warm rim light, layered feathers & plush fluff)
		var outline: Color = tint_color.darkened(0.56)
		var deep_sh: Color = tint_color.darkened(0.24)
		var shade: Color = tint_color.darkened(0.11)
		var highlight: Color = tint_color.lightened(0.26)
		var rim_gold: Color = tint_color.lerp(Color("#fff6d6"), 0.52)
		var belly: Color = accent_color.lerp(Color(1.0, 0.98, 0.92, 1.0), 0.52)

		# Feathered fluttering wings (3 layered feather tips per side)
		var wing_flap: float = sin(_clock * 5.2) * 4.2 + (5.5 if _hop_timer > 0.0 else 0.0)
		var wx: float = 30.5 * stage_scale
		for side: float in [-1.0, 1.0]:
			var wp := bc + Vector2(side * wx, -3.0 - wing_flap * 0.45)
			var wing_col: Color = accent_color.lerp(Color.WHITE, 0.34)
			var wing_hi: Color = wing_col.lightened(0.22)
			draw_circle(wp, 10.2 * stage_scale, outline)
			draw_circle(wp + Vector2(side * 4.5, -5.0) * stage_scale, 7.0 * stage_scale, outline)
			draw_circle(wp + Vector2(side * 3.5, 4.0) * stage_scale, 5.8 * stage_scale, outline)
			draw_circle(wp, 8.4 * stage_scale, wing_col)
			draw_circle(wp + Vector2(side * 4.5, -5.0) * stage_scale, 5.4 * stage_scale, wing_hi)
			draw_circle(wp + Vector2(side * 3.5, 4.0) * stage_scale, 4.2 * stage_scale, wing_col.darkened(0.08))

		# Plush tufted ears with playful gentle wiggle
		var ear_wiggle: float = sin(_clock * 3.1) * 1.4
		for side: float in [-1.0, 1.0]:
			var ep := bc + Vector2(side * 17.5 * stage_scale, -24.5 * stage_scale + side * ear_wiggle)
			draw_circle(ep, 11.4 * stage_scale, outline)
			draw_circle(ep + Vector2(side * 2.0, -5.0 * stage_scale), 5.6 * stage_scale, outline)
			draw_circle(ep, 9.5 * stage_scale, tint_color)
			draw_circle(ep + Vector2(side * 2.0, -5.0 * stage_scale), 4.0 * stage_scale, highlight)
			draw_circle(ep + Vector2(0.0, 1.4), 5.4 * stage_scale, accent_color.lerp(Color("#ffd6dc"), 0.32))
			draw_circle(ep + Vector2(0.0, 3.0), 3.0 * stage_scale, accent_color.darkened(0.12))

		# Fluffy scalloped body silhouette with rich 3-tone shading + golden top rim light
		var br: float = 28.5 * stage_scale
		var puffs: Array[Vector2] = [
			Vector2(-20.5, 6.0),
			Vector2(20.5, 6.0),
			Vector2(-15.0, 16.5),
			Vector2(15.0, 16.5),
			Vector2(0.0, 19.5),
			Vector2(-18.5, -8.5),
			Vector2(18.5, -8.5),
		]
		for pf: Vector2 in puffs:
			draw_circle(bc + pf * stage_scale, 13.2 * stage_scale, outline)
		draw_circle(bc, br + 2.2, outline)

		# Lower deep cozy shade pass
		for pf: Vector2 in puffs:
			draw_circle(bc + pf * stage_scale, 11.4 * stage_scale, shade)
		draw_circle(bc + Vector2(0.0, 8.0 * stage_scale), br * 0.88, deep_sh)
		# Main warm fur pass
		draw_circle(bc + Vector2(0.0, -1.0 * stage_scale), br * 0.96, tint_color)
		draw_circle(bc + Vector2(-17.0 * stage_scale, 4.0 * stage_scale), 10.5 * stage_scale, tint_color)
		draw_circle(bc + Vector2(17.0 * stage_scale, 4.0 * stage_scale), 10.5 * stage_scale, tint_color)
		# Soft top sunlit/hearth rim highlight
		draw_circle(bc + Vector2(-5.0 * stage_scale, -11.0 * stage_scale), br * 0.56, highlight)
		draw_circle(bc + Vector2(4.0 * stage_scale, -13.0 * stage_scale), br * 0.42, rim_gold)

		# Soft belly cream-accent patch + tiny chest fluff scallops
		draw_circle(bc + Vector2(0.0, 10.5 * stage_scale), 14.5 * stage_scale, belly)
		draw_circle(bc + Vector2(-6.5 * stage_scale, 8.5 * stage_scale), 5.5 * stage_scale, belly.lightened(0.08))
		draw_circle(bc + Vector2(6.5 * stage_scale, 8.5 * stage_scale), 5.5 * stage_scale, belly.lightened(0.08))

		# Head tuft curl (+ stage 3-4 glowing golden star charm!)
		draw_circle(bc + Vector2(-3.0, -br - 1.0), 6.2 * stage_scale, outline)
		draw_circle(bc + Vector2(3.5, -br - 2.0), 5.0 * stage_scale, outline)
		draw_circle(bc + Vector2(-3.0, -br - 1.0), 4.6 * stage_scale, accent_color)
		draw_circle(bc + Vector2(3.5, -br - 2.0), 3.6 * stage_scale, highlight)
		if stage >= 3:
			var star_c := bc + Vector2(12.0 * stage_scale, -23.0 * stage_scale)
			var star_r: float = 5.4 if stage >= 4 else 4.2
			draw_circle(star_c, star_r + 3.0, Color(1.0, 0.90, 0.44, 0.28 + 0.14 * glow_pulse))
			_draw_four_point_star(star_c, star_r, Color("#ffd84d"), Color("#9a5b08"))

		# Expressive twinkling 16-bit eyes with subtle iris tint (happy arcs when blinking/petted)
		var eye_col := Color(0.13, 0.07, 0.08, 1.0)
		var iris_col: Color = accent_color.darkened(0.28)
		var eye_y: float = bc.y - 2.0 * stage_scale
		var eye_dx: float = 10.8 * stage_scale
		if _blink_timer > 0.0 or _hop_timer > 0.0:
			draw_arc(Vector2(bc.x - eye_dx, eye_y + 1.0), 4.8 * stage_scale, PI + 0.35, TAU - 0.35, 10, eye_col, 2.4)
			draw_arc(Vector2(bc.x + eye_dx, eye_y + 1.0), 4.8 * stage_scale, PI + 0.35, TAU - 0.35, 10, eye_col, 2.4)
		else:
			var er: float = 5.1 * stage_scale
			draw_circle(Vector2(bc.x - eye_dx, eye_y), er, eye_col)
			draw_circle(Vector2(bc.x + eye_dx, eye_y), er, eye_col)
			draw_circle(Vector2(bc.x - eye_dx, eye_y + 1.1), er * 0.62, iris_col)
			draw_circle(Vector2(bc.x + eye_dx, eye_y + 1.1), er * 0.62, iris_col)
			draw_circle(Vector2(bc.x - eye_dx, eye_y - 0.2), er * 0.48, eye_col)
			draw_circle(Vector2(bc.x + eye_dx, eye_y - 0.2), er * 0.48, eye_col)
			# Crisp pixel-art catchlights
			draw_rect(Rect2(floorf(bc.x - eye_dx - 2.6), floorf(eye_y - 3.0), 2.5, 2.5), Color.WHITE)
			draw_rect(Rect2(floorf(bc.x + eye_dx - 2.6), floorf(eye_y - 3.0), 2.5, 2.5), Color.WHITE)
			draw_rect(Rect2(floorf(bc.x - eye_dx + 1.2), floorf(eye_y + 1.2), 1.5, 1.5), Color(1.0, 0.96, 0.85, 0.88))
			draw_rect(Rect2(floorf(bc.x + eye_dx + 1.2), floorf(eye_y + 1.2), 1.5, 1.5), Color(1.0, 0.96, 0.85, 0.88))

		# Warm blushing cheeks & cozy cat-smile
		draw_circle(bc + Vector2(-17.5 * stage_scale, 4.5 * stage_scale), 4.6 * stage_scale, Color(0.98, 0.54, 0.62, 0.64))
		draw_circle(bc + Vector2(17.5 * stage_scale, 4.5 * stage_scale), 4.6 * stage_scale, Color(0.98, 0.54, 0.62, 0.64))
		draw_rect(Rect2(floorf(bc.x - 1.5), floorf(bc.y + 1.5 * stage_scale), 3.0, 2.0), Color("#d46a7e"))
		draw_arc(bc + Vector2(-2.4 * stage_scale, 4.2 * stage_scale), 2.8 * stage_scale, 0.15, PI - 0.15, 8, eye_col, 1.8)
		draw_arc(bc + Vector2(2.4 * stage_scale, 4.2 * stage_scale), 2.8 * stage_scale, 0.15, PI - 0.15, 8, eye_col, 1.8)

		# Little cozy tucked paws with warm highlight toe-beans
		for side: float in [-1.0, 1.0]:
			var pp := bc + Vector2(side * 12.2 * stage_scale, 22.8 * stage_scale)
			draw_circle(pp, 5.4 * stage_scale, outline)
			draw_circle(pp, 4.0 * stage_scale, accent_color.lerp(tint_color, 0.42))
			draw_circle(pp + Vector2(-0.8, -1.0), 1.8 * stage_scale, highlight)

		# Floating hearts & golden sparkles
		for h: Dictionary in _hearts:
			var prog: float = clampf(float(h["life"]) / maxf(0.01, float(h["max_life"])), 0.0, 1.0)
			var alpha: float = 1.0 - pow(prog, 1.7)
			var col: Color = h["col"] as Color
			col.a = alpha
			var hp: Vector2 = h["pos"] as Vector2
			var sz: float = float(h["sz"]) * (0.85 + 0.3 * sin(prog * PI))
			if bool(h["is_star"]):
				_draw_four_point_star(hp, sz, col, Color(0.45, 0.24, 0.04, alpha * 0.8))
			else:
				_draw_mini_heart(hp, sz, col)

	func _draw_mini_heart(pos: Vector2, r: float, col: Color) -> void:
		var lobe := r * 0.52
		draw_circle(pos + Vector2(-lobe * 0.85, -lobe * 0.35), lobe, col)
		draw_circle(pos + Vector2(lobe * 0.85, -lobe * 0.35), lobe, col)
		var pts := PackedVector2Array([
			pos + Vector2(-r * 0.92, -lobe * 0.05),
			pos + Vector2(r * 0.92, -lobe * 0.05),
			pos + Vector2(0.0, r * 1.15),
		])
		draw_colored_polygon(pts, col)

	func _draw_four_point_star(pos: Vector2, r: float, fill_col: Color, rim_col: Color) -> void:
		var inner := r * 0.36
		var pts := PackedVector2Array([
			pos + Vector2(0.0, -r),
			pos + Vector2(inner, -inner),
			pos + Vector2(r, 0.0),
			pos + Vector2(inner, inner),
			pos + Vector2(0.0, r),
			pos + Vector2(-inner, inner),
			pos + Vector2(-r, 0.0),
			pos + Vector2(-inner, -inner),
		])
		draw_colored_polygon(pts, fill_col)
		var closed := PackedVector2Array(pts)
		closed.append(pts[0])
		draw_polyline(closed, rim_col, 1.0)


# ==============================================================================
# STATE & WIDGET REFERENCES
# ==============================================================================

var _book: PanelContainer
var _buttons_lbl: Label
var _tab_buttons: Array[Button] = []
var _tab_pages: Array[Control] = []
var _active_tab: int = TAB_GAZETTE

# Tab 0: Gazette & Daily Orders
var _gazette_masthead_lbl: Label
var _daily_event_title_lbl: Label
var _daily_event_desc_lbl: Label
var _streak_lbl: Label
var _guest_name_lbl: Label
var _guest_status_lbl: Label
var _orders_done_pill_lbl: Label
var _orders_scroll: ScrollContainer
var _orders_vbox: VBoxContainer

# Tab 1: Nursery & Book of Generations
var _baby_stage_badge_lbl: Label
var _baby_preview: BabyPopushokPreview
var _baby_name_lbl: Label
var _baby_color_swatch: ColorRect
var _baby_color_lbl: Label
var _baby_trait_lbl: Label
var _baby_progress_title_lbl: Label
var _baby_progress_pct_lbl: Label
var _baby_progress_bar: ProgressBar
var _care_buttons: Dictionary = {}  # action_id -> Button
var _hall_count_lbl: Label
var _hall_up_btn: Button
var _hall_page_lbl: Label
var _hall_down_btn: Button
var _hall_scroll: ScrollContainer
var _hall_grid: GridContainer
var _hall_empty_wrap: Control

# Tab 2: Yearly Almanac
var _selected_almanac_year: int = 1
var _year_strip: HBoxContainer
var _almanac_title_lbl: Label
var _almanac_sub_lbl: Label
var _prestige_ico: TextureRect
var _prestige_rank_lbl: Label
var _prestige_sub_lbl: Label
var _almanac_scroll: ScrollContainer
var _almanac_grid: GridContainer


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_force_pass_scroll_events = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_selected_almanac_year = TimeSystem.year
	_build_ui()

	# Core & Endless Mode EventBus connections (named methods only!)
	EventBus.endless_hub_requested.connect(open_modal)
	EventBus.year_ended.connect(_on_year_ended)
	EventBus.rainbow_buttons_changed.connect(_on_rainbow_buttons_changed)
	EventBus.daily_orders_changed.connect(_on_daily_orders_changed)
	EventBus.baby_nursery_changed.connect(_on_baby_nursery_changed)
	EventBus.crown_prestige_up.connect(_on_crown_prestige_up)
	EventBus.deep_burrow_progress_changed.connect(_on_deep_burrow_changed)
	EventBus.nest_guest_hosted.connect(_on_nest_guest_hosted)
	EventBus.day_changed.connect(_on_day_changed)
	EventBus.item_collected.connect(_on_item_collected)
	EventBus.item_crafted.connect(_on_item_crafted)
	EventBus.item_eaten.connect(_on_item_eaten)
	EventBus.crown_changed.connect(_on_crown_changed)
	EventBus.return_to_title_requested.connect(close_modal)
	EventBus.game_loaded.connect(_on_game_state_reset)
	EventBus.new_game_started.connect(_on_game_state_reset)

	get_viewport().size_changed.connect(_sync_layout)
	resized.connect(_sync_layout)
	call_deferred("_sync_layout")


func _on_year_ended(completed_year: int) -> void:
	_selected_almanac_year = maxi(1, completed_year)
	open_modal(TAB_ALMANAC)


func _on_rainbow_buttons_changed(_amount: int) -> void:
	_refresh_header()
	if visible and _active_tab == TAB_ALMANAC:
		_refresh_almanac_tab()


func _on_daily_orders_changed() -> void:
	if visible:
		_refresh_header()
		if _active_tab == TAB_GAZETTE:
			_refresh_gazette_tab()
		elif _active_tab == TAB_ALMANAC:
			_refresh_almanac_tab()


func _on_baby_nursery_changed() -> void:
	if visible:
		_refresh_header()
		if _active_tab == TAB_NURSERY:
			_refresh_nursery_tab()
		elif _active_tab == TAB_ALMANAC:
			_refresh_almanac_tab()


func _on_crown_prestige_up(_prestige_level: int) -> void:
	if visible and _active_tab == TAB_ALMANAC:
		_refresh_almanac_tab()


func _on_deep_burrow_changed(_depth: int) -> void:
	if visible and _active_tab == TAB_ALMANAC:
		_refresh_almanac_tab()


func _on_nest_guest_hosted(_species_id: String) -> void:
	if visible:
		_refresh_header()
		if _active_tab == TAB_GAZETTE:
			_refresh_gazette_tab()
		elif _active_tab == TAB_ALMANAC:
			_refresh_almanac_tab()


func _on_day_changed(_day: int, _season: String, _total: int, year_num: int) -> void:
	if _selected_almanac_year < 1:
		_selected_almanac_year = year_num
	if visible:
		_refresh_all()


func _on_item_collected(_iid: String, _amt: int) -> void:
	if visible and _active_tab == TAB_GAZETTE:
		_refresh_orders_list()


func _on_item_crafted(_r: String, _i: String, _a: int, _f: bool) -> void:
	if visible and _active_tab == TAB_GAZETTE:
		_refresh_orders_list()


func _on_item_eaten(_iid: String) -> void:
	if visible and _active_tab == TAB_GAZETTE:
		_refresh_orders_list()


func _on_crown_changed(_pct: int, _gold: bool) -> void:
	if visible and _active_tab == TAB_ALMANAC:
		_refresh_almanac_tab()


func _on_game_state_reset() -> void:
	_selected_almanac_year = TimeSystem.year
	if visible:
		_refresh_all()


func _on_hall_scroll_val_changed(_v: float) -> void:
	if is_instance_valid(_hall_scroll):
		_sync_scroll_nav(_hall_scroll, _hall_up_btn, _hall_down_btn, _hall_page_lbl)


func _on_hall_scroll_changed() -> void:
	if is_instance_valid(_hall_scroll):
		_sync_scroll_nav(_hall_scroll, _hall_up_btn, _hall_down_btn, _hall_page_lbl)


func open_modal(tab_idx: int = TAB_GAZETTE) -> void:
	var was_open: bool = visible
	if not was_open and tab_idx != TAB_ALMANAC:
		_selected_almanac_year = TimeSystem.year
	visible = true
	if not was_open:
		AudioSystem.play_page_turn()
	switch_tab(tab_idx)
	PopuhovoTheme.sync_modal_lock(get_parent())
	EventBus.ui_modal_changed.emit(true)
	call_deferred("_sync_layout")


func close_modal() -> void:
	if not visible:
		return
	visible = false
	AudioSystem.play_ui_click()
	PopuhovoTheme.sync_modal_lock(get_parent())


func switch_tab(tab_idx: int) -> void:
	_active_tab = clampi(tab_idx, TAB_GAZETTE, TAB_ALMANAC)
	for i in range(_tab_pages.size()):
		_tab_pages[i].visible = (i == _active_tab)
	for i in range(_tab_buttons.size()):
		_style_mode_tab_button(_tab_buttons[i], i == _active_tab)
	_refresh_header()
	match _active_tab:
		TAB_GAZETTE:
			_refresh_gazette_tab()
		TAB_NURSERY:
			_refresh_nursery_tab()
		TAB_ALMANAC:
			_refresh_almanac_tab()


func _is_blocked() -> bool:
	var root := get_tree().root
	if root != null and root.get_node_or_null("Main/ParallaxTravelScene") != null:
		return true
	var parent := get_parent()
	if parent == null:
		return false
	for sib_name: String in BLOCKING_SIBLINGS:
		var n := parent.get_node_or_null(sib_name) as Control
		if n != null and n.visible:
			return true
	var cutscene := parent.get_node_or_null("StoryCutsceneOverlay")
	if cutscene != null and cutscene.has_method("is_modal_open") and bool(cutscene.is_modal_open()):
		return true
	return false


func _is_toggle_shortcut(event: InputEvent) -> bool:
	if InputMap.has_action("toggle_endless_hub") and event.is_action_pressed("toggle_endless_hub"):
		return true
	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo and ke.physical_keycode == KEY_N and not ke.ctrl_pressed and not ke.meta_pressed and not ke.alt_pressed:
			return true
	return false


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton or event is InputEventPanGesture:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			var is_wheel: bool = (
				mb.button_index == MOUSE_BUTTON_WHEEL_UP
				or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN
				or mb.button_index == MOUSE_BUTTON_WHEEL_LEFT
				or mb.button_index == MOUSE_BUTTON_WHEEL_RIGHT
			)
			if not is_wheel:
				return
			if not mb.pressed:
				get_viewport().set_input_as_handled()
				return
		var handled: bool = false
		if _active_tab == TAB_GAZETTE and _is_event_over_control(_orders_scroll, event):
			handled = PopuhovoTheme.handle_scroll_input(_orders_scroll, event, 84.0)
		elif _active_tab == TAB_NURSERY and _is_event_over_control(_hall_scroll, event):
			handled = PopuhovoTheme.handle_scroll_input(_hall_scroll, event, 84.0)
			_sync_scroll_nav(_hall_scroll, _hall_up_btn, _hall_down_btn, _hall_page_lbl)
		elif _active_tab == TAB_ALMANAC and _is_event_over_control(_almanac_scroll, event):
			handled = PopuhovoTheme.handle_scroll_input(_almanac_scroll, event, 84.0)
		if handled or event is InputEventMouseButton:
			get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if visible:
		if event.is_action_pressed("toggle_pause") or _is_toggle_shortcut(event):
			get_viewport().set_input_as_handled()
			close_modal()
	else:
		if _is_toggle_shortcut(event) and not _is_blocked():
			get_viewport().set_input_as_handled()
			open_modal(TAB_GAZETTE)


func _is_event_over_control(ctrl: Control, event: InputEvent) -> bool:
	if ctrl == null or not ctrl.visible or not ctrl.is_visible_in_tree():
		return false
	var rect := Rect2(Vector2.ZERO, ctrl.size)
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		var lp: Vector2 = ctrl.get_global_transform_with_canvas().affine_inverse() * mb.position
		return rect.has_point(lp)
	if event is InputEventPanGesture:
		var pan := event as InputEventPanGesture
		var lp2: Vector2 = ctrl.get_global_transform_with_canvas().affine_inverse() * pan.position
		return rect.has_point(lp2)
	return false


# ==============================================================================
# UI CONSTRUCTION
# ==============================================================================

func _build_ui() -> void:
	var scrim := ColorRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.06, 0.04, 0.05, 0.60)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	scrim.mouse_force_pass_scroll_events = false
	add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_book = PanelContainer.new()
	_book.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_book.custom_minimum_size = PANEL_SIZE
	_book.mouse_filter = Control.MOUSE_FILTER_STOP
	_book.mouse_force_pass_scroll_events = false
	_book.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(34, 28))
	center.add_child(_book)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 8)
	_book.add_child(root_vbox)

	# ── Header Row: Title + Rainbow Buttons Balance Pill + 3 Mode Tabs + Close [Esc / N] ──
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 7)
	hdr.alignment = BoxContainer.ALIGNMENT_CENTER
	root_vbox.add_child(hdr)

	var title_lbl := PopuhovoTheme.make_label(
		"Вестник Попухово",
		19,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_lbl.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.85, 0.60))
	title_lbl.add_theme_constant_override("outline_size", 1)
	title_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(title_lbl)

	# Dark-Oak Rainbow Buttons Balance Pill
	var rb_pill := PanelContainer.new()
	rb_pill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rb_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rb_pill.tooltip_text = "Радужные пуговки — особая валюта за поручения дня, садик и рекорды"
	rb_pill.add_theme_stylebox_override("panel", _make_darkpill_style("normal", 10, 5))
	hdr.add_child(rb_pill)

	var rb_row := HBoxContainer.new()
	rb_row.add_theme_constant_override("separation", 5)
	rb_row.alignment = BoxContainer.ALIGNMENT_CENTER
	rb_pill.add_child(rb_row)

	var rb_ico := TextureRect.new()
	rb_ico.texture = TEX_RAINBOW_BTN
	rb_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rb_ico.custom_minimum_size = Vector2(18, 18)
	rb_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rb_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rb_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rb_row.add_child(rb_ico)

	_buttons_lbl = PopuhovoTheme.make_label(
		"0",
		14,
		PopuhovoTheme.GOLD_ACCENT,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_buttons_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.92))
	_buttons_lbl.add_theme_constant_override("outline_size", 1)
	_buttons_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rb_row.add_child(_buttons_lbl)

	var hdr_sp := Control.new()
	hdr_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(hdr_sp)

	var tab_gaz_btn := _make_carved_icon_button("Вестник и заказы", TEX_GAZETTE, 13, Vector2(166, 38), true, false)
	tab_gaz_btn.pressed.connect(_on_tab_gazette_pressed)
	hdr.add_child(tab_gaz_btn)
	_tab_buttons.append(tab_gaz_btn)

	var tab_nur_btn := _make_carved_icon_button("Детский сад", TEX_BABY_RATTLE, 13, Vector2(134, 38), true, false)
	tab_nur_btn.pressed.connect(_on_tab_nursery_pressed)
	hdr.add_child(tab_nur_btn)
	_tab_buttons.append(tab_nur_btn)

	var tab_alm_btn := _make_carved_icon_button("Летопись Года", TEX_STAR_TROPHY, 13, Vector2(146, 38), true, false)
	tab_alm_btn.pressed.connect(_on_tab_almanac_pressed)
	hdr.add_child(tab_alm_btn)
	_tab_buttons.append(tab_alm_btn)

	var close_btn := _make_compact_button("✕ [Esc / N]", 13, Vector2(104, 38), 11)
	close_btn.pressed.connect(close_modal)
	hdr.add_child(close_btn)

	# Carved Wood & Gold Divider
	var hdr_div := ColorRect.new()
	hdr_div.custom_minimum_size = Vector2(0, 2)
	hdr_div.color = Color(0.58, 0.40, 0.20, 0.52)
	root_vbox.add_child(hdr_div)

	# Pages Holder
	var pages_holder := Control.new()
	pages_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pages_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(pages_holder)

	_build_gazette_tab(pages_holder)
	_build_nursery_tab(pages_holder)
	_build_almanac_tab(pages_holder)
	_refresh_all()


func _on_tab_gazette_pressed() -> void:
	switch_tab(TAB_GAZETTE)


func _on_tab_nursery_pressed() -> void:
	switch_tab(TAB_NURSERY)


func _on_tab_almanac_pressed() -> void:
	switch_tab(TAB_ALMANAC)


# ==============================================================================
# TAB 0: «ВЕСТНИК ПОПУХОВО» & ЕЖЕДНЕВНАЯ ДОСКА ПОРУЧЕНИЙ
# ==============================================================================

func _build_gazette_tab(parent: Control) -> void:
	var page := VBoxContainer.new()
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.add_theme_constant_override("separation", 8)
	parent.add_child(page)
	_tab_pages.append(page)

	# ── Top Morning Newspaper Banner Card (Carved Golden Frame) ──
	var banner := PanelContainer.new()
	banner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	banner.custom_minimum_size = Vector2(0, 122)
	banner.add_theme_stylebox_override("panel", _make_cell_frame_style("festival", 18, 14, true))
	page.add_child(banner)

	var b_row := HBoxContainer.new()
	b_row.add_theme_constant_override("separation", 12)
	b_row.alignment = BoxContainer.ALIGNMENT_CENTER
	banner.add_child(b_row)

	var gaz_ico := TextureRect.new()
	gaz_ico.texture = TEX_GAZETTE
	gaz_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	gaz_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gaz_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	gaz_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var gaz_med := _make_wreath_medallion(gaz_ico, 66, 13)
	gaz_med.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b_row.add_child(gaz_med)

	var news_col := VBoxContainer.new()
	news_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	news_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	news_col.add_theme_constant_override("separation", 3)
	b_row.add_child(news_col)

	_gazette_masthead_lbl = PopuhovoTheme.make_label(
		"Вестник Попухово · Лето, день 1 · Год 1",
		16,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	news_col.add_child(_gazette_masthead_lbl)

	_daily_event_title_lbl = PopuhovoTheme.make_label(
		"★ Событие дня: Уютное утро в Попухово",
		13,
		Color("#7b430b"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_daily_event_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	news_col.add_child(_daily_event_title_lbl)

	_daily_event_desc_lbl = PopuhovoTheme.make_label(
		"Жители готовят утренние поручения, а в садике Гнездюха ждёт малыш.",
		12,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	_daily_event_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_daily_event_desc_lbl.max_lines_visible = 2
	_daily_event_desc_lbl.add_theme_constant_override("line_spacing", 1)
	news_col.add_child(_daily_event_desc_lbl)

	# Right Side of Banner: Daily Streak Badge + Today's Nest Guest Hint
	var right_meta := VBoxContainer.new()
	right_meta.custom_minimum_size = Vector2(268, 0)
	right_meta.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	right_meta.add_theme_constant_override("separation", 5)
	b_row.add_child(right_meta)

	var streak_pill := PanelContainer.new()
	streak_pill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	streak_pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	streak_pill.add_theme_stylebox_override("panel", _make_darkpill_style("normal", 10, 4))
	right_meta.add_child(streak_pill)

	_streak_lbl = PopuhovoTheme.make_label(
		"★ Серия дней: 1",
		12,
		PopuhovoTheme.GOLD_ACCENT,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	_streak_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.90))
	_streak_lbl.add_theme_constant_override("outline_size", 1)
	streak_pill.add_child(_streak_lbl)

	var guest_card := PanelContainer.new()
	guest_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	guest_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	guest_card.add_theme_stylebox_override("panel", _make_pill_style("normal", 8, 5, Color(1.02, 0.98, 0.90, 1.0)))
	right_meta.add_child(guest_card)

	var g_row := HBoxContainer.new()
	g_row.add_theme_constant_override("separation", 7)
	g_row.alignment = BoxContainer.ALIGNMENT_CENTER
	guest_card.add_child(g_row)

	var g_slot := _make_wooden_slot_icon(TEX_NEST_GUEST_TEA, 32, 22, true)
	g_slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	g_row.add_child(g_slot)

	var g_col := VBoxContainer.new()
	g_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g_col.add_theme_constant_override("separation", 1)
	g_row.add_child(g_col)

	_guest_name_lbl = PopuhovoTheme.make_label(
		"Гость в гнезде сегодня: —",
		11,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_guest_name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_guest_name_lbl.max_lines_visible = 2
	g_col.add_child(_guest_name_lbl)

	_guest_status_lbl = PopuhovoTheme.make_label(
		"Загляни в гнёздышко на чаепитие!",
		10,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	_guest_status_lbl.clip_text = true
	_guest_status_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	g_col.add_child(_guest_status_lbl)

	# ── Orders Section Header ──
	var ord_hdr := HBoxContainer.new()
	ord_hdr.add_theme_constant_override("separation", 8)
	ord_hdr.alignment = BoxContainer.ALIGNMENT_CENTER
	page.add_child(ord_hdr)

	var ord_title := PopuhovoTheme.make_label(
		"Ежедневная доска поручений",
		15,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	ord_hdr.add_child(ord_title)

	var done_badge := PanelContainer.new()
	done_badge.add_theme_stylebox_override("panel", _make_parchment_inset_style(Color("#4a2c16"), Color("#d6a444"), 8, 2, 6))
	ord_hdr.add_child(done_badge)

	_orders_done_pill_lbl = PopuhovoTheme.make_label("0 / 3", 11, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	done_badge.add_child(_orders_done_pill_lbl)

	var ord_sp := Control.new()
	ord_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ord_hdr.add_child(ord_sp)

	var vestnik_jump_btn := _make_compact_button("★ Газета «Попух-Вестник»", 12, Vector2(184, 30), 10)
	vestnik_jump_btn.tooltip_text = "Открыть свежий иллюстрированный выпуск от Суетуна и Внимуна"
	vestnik_jump_btn.pressed.connect(func() -> void:
		close_modal()
		EventBus.newspaper_requested.emit()
	)
	ord_hdr.add_child(vestnik_jump_btn)

	var council_jump_btn := _make_compact_button("★ Совет Попухово", 12, Vector2(146, 30), 10)
	council_jump_btn.tooltip_text = "Открыть Совет Попухово и Королевские указы"
	council_jump_btn.pressed.connect(func() -> void:
		close_modal()
		EventBus.council_requested.emit()
	)
	ord_hdr.add_child(council_jump_btn)

	# ── Orders List (Flush Wooden Scroll Well) ──
	var ord_well := PanelContainer.new()
	ord_well.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ord_well.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ord_well.add_theme_stylebox_override("panel", _make_scroll_well_style())
	page.add_child(ord_well)

	_orders_scroll = ScrollContainer.new()
	_orders_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_orders_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_orders_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ord_well.add_child(_orders_scroll)

	_orders_vbox = VBoxContainer.new()
	_orders_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_orders_vbox.add_theme_constant_override("separation", 7)
	_attach_flush_scroll_child(_orders_scroll, _orders_vbox, 6)


# ==============================================================================
# TAB 1: «ДЕТСКИЙ САД ГНЕЗДЮХА · МАЛЫШИ-ПОПУШОЧКИ»
# ==============================================================================

func _build_nursery_tab(parent: Control) -> void:
	var page := HBoxContainer.new()
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.add_theme_constant_override("separation", 14)
	page.visible = false
	parent.add_child(page)
	_tab_pages.append(page)

	# ── Left Panel (~46%): Active Foundling Baby Cradle ──
	var cradle_card := PanelContainer.new()
	cradle_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cradle_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cradle_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cradle_card.size_flags_stretch_ratio = 46.0
	cradle_card.add_theme_stylebox_override("panel", _make_cell_frame_style("today", 16, 14, false))
	page.add_child(cradle_card)

	var left_col := VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_col.add_theme_constant_override("separation", 6)
	cradle_card.add_child(left_col)

	# Cradle Dark-Oak Ribbon Header
	var c_ribbon := PanelContainer.new()
	c_ribbon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	c_ribbon.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c_ribbon.add_theme_stylebox_override("panel", _make_darkpill_style("normal", 10, 5))
	left_col.add_child(c_ribbon)

	var c_hdr := HBoxContainer.new()
	c_hdr.add_theme_constant_override("separation", 6)
	c_hdr.alignment = BoxContainer.ALIGNMENT_CENTER
	c_ribbon.add_child(c_hdr)

	var cr_ico := TextureRect.new()
	cr_ico.texture = TEX_BABY_RATTLE
	cr_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cr_ico.custom_minimum_size = Vector2(20, 20)
	cr_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cr_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	c_hdr.add_child(cr_ico)

	var cr_title := PopuhovoTheme.make_label("Колыбелька Гнездюха", 15, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, true)
	cr_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cr_title.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.92))
	cr_title.add_theme_constant_override("outline_size", 1)
	c_hdr.add_child(cr_title)

	var stage_pill := PanelContainer.new()
	stage_pill.add_theme_stylebox_override("panel", _make_parchment_inset_style(Color("#f6cd58"), Color("#8e5610"), 7, 1, 6))
	c_hdr.add_child(stage_pill)

	_baby_stage_badge_lbl = PopuhovoTheme.make_label("Этап 1 / 4", 11, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	stage_pill.add_child(_baby_stage_badge_lbl)

	# Animated Baby Popushok Cradle Stage
	var stage_panel := PanelContainer.new()
	stage_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage_panel.custom_minimum_size = Vector2(0, 146)
	stage_panel.add_theme_stylebox_override(
		"panel",
		_make_parchment_inset_style(Color(0.992, 0.964, 0.885, 0.96), Color("#c69342"), 6, 4, 10)
	)
	left_col.add_child(stage_panel)

	_baby_preview = BabyPopushokPreview.new()
	_baby_preview.custom_minimum_size = Vector2(190, 132)
	_baby_preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_baby_preview.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_baby_preview.clip_contents = true
	_baby_preview.tooltip_text = "Погладить малыша-попушочка"
	stage_panel.add_child(_baby_preview)

	# Baby Name + Rare Color Badge + Trait
	var id_row := HBoxContainer.new()
	id_row.alignment = BoxContainer.ALIGNMENT_CENTER
	id_row.add_theme_constant_override("separation", 8)
	left_col.add_child(id_row)

	_baby_name_lbl = PopuhovoTheme.make_label("Пушинка", 17, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, true)
	id_row.add_child(_baby_name_lbl)

	var color_pill := PanelContainer.new()
	color_pill.add_theme_stylebox_override("panel", _make_parchment_inset_style(Color(0.955, 0.905, 0.795, 0.95), Color("#a87b3e"), 7, 2, 6))
	id_row.add_child(color_pill)

	var cp_row := HBoxContainer.new()
	cp_row.add_theme_constant_override("separation", 5)
	cp_row.alignment = BoxContainer.ALIGNMENT_CENTER
	color_pill.add_child(cp_row)

	_baby_color_swatch = ColorRect.new()
	_baby_color_swatch.custom_minimum_size = Vector2(11, 11)
	_baby_color_swatch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_baby_color_swatch.color = Color("#f6c4d4")
	cp_row.add_child(_baby_color_swatch)

	_baby_color_lbl = PopuhovoTheme.make_label("Нежный окрас", 11, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	cp_row.add_child(_baby_color_lbl)

	_baby_trait_lbl = PopuhovoTheme.make_label("Характер: Любит тёплые лучики", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER)
	_baby_trait_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left_col.add_child(_baby_trait_lbl)

	# Growth Progress Bar
	var prog_hdr := HBoxContainer.new()
	prog_hdr.add_theme_constant_override("separation", 6)
	left_col.add_child(prog_hdr)

	_baby_progress_title_lbl = PopuhovoTheme.make_label("Рост · Крошечный пушочек", 12, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_baby_progress_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prog_hdr.add_child(_baby_progress_title_lbl)

	_baby_progress_pct_lbl = PopuhovoTheme.make_label("0%", 12, Color("#7a440c"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	prog_hdr.add_child(_baby_progress_pct_lbl)

	_baby_progress_bar = ProgressBar.new()
	_baby_progress_bar.custom_minimum_size = Vector2(0, 15)
	_baby_progress_bar.max_value = 100.0
	_baby_progress_bar.value = 0.0
	_baby_progress_bar.show_percentage = false
	_baby_progress_bar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var bar_styles := PopuhovoTheme.make_hud_bar_styles("ui_hud_bar_crown.png")
	_baby_progress_bar.add_theme_stylebox_override("background", bar_styles["bg"])
	_baby_progress_bar.add_theme_stylebox_override("fill", bar_styles["fill"])
	left_col.add_child(_baby_progress_bar)

	# 3 Interactive Daily Care Buttons
	var care_vbox := VBoxContainer.new()
	care_vbox.add_theme_constant_override("separation", 5)
	left_col.add_child(care_vbox)

	for spec: Dictionary in CARE_SPECS:
		var act_id: String = str(spec["action"])
		var btn := _make_carved_icon_button(
			str(spec["label"]),
			spec["icon"] as Texture2D,
			13,
			Vector2(0, 36),
			true,
			true
		)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.tooltip_text = str(spec["tooltip"])
		btn.pressed.connect(_on_care_action_pressed.bind(act_id))
		care_vbox.add_child(btn)
		_care_buttons[act_id] = btn

	# ── Right Panel (~54%): «Книга поколений» (Graduated Babies Hall of Fame) ──
	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.size_flags_stretch_ratio = 54.0
	right_col.add_theme_constant_override("separation", 7)
	page.add_child(right_col)

	var hall_hdr := HBoxContainer.new()
	hall_hdr.add_theme_constant_override("separation", 6)
	hall_hdr.alignment = BoxContainer.ALIGNMENT_CENTER
	right_col.add_child(hall_hdr)

	var hall_title := PopuhovoTheme.make_label("Книга поколений", 16, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	hall_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hall_hdr.add_child(hall_title)

	var hc_pill := PanelContainer.new()
	hc_pill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hc_pill.add_theme_stylebox_override("panel", _make_darkpill_style("normal", 8, 3))
	hall_hdr.add_child(hc_pill)

	_hall_count_lbl = PopuhovoTheme.make_label("Выпущено: 0", 11, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	hc_pill.add_child(_hall_count_lbl)

	_hall_up_btn = PopuhovoTheme.make_arrow_button("▲", "Прокрутить Книгу поколений вверх", Vector2(30, 28))
	_hall_up_btn.pressed.connect(_on_hall_scroll_up)
	hall_hdr.add_child(_hall_up_btn)

	_hall_page_lbl = PopuhovoTheme.make_label("1/1", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_hall_page_lbl.custom_minimum_size = Vector2(32, 0)
	hall_hdr.add_child(_hall_page_lbl)

	_hall_down_btn = PopuhovoTheme.make_arrow_button("▼", "Прокрутить Книгу поколений вниз", Vector2(30, 28))
	_hall_down_btn.pressed.connect(_on_hall_scroll_down)
	hall_hdr.add_child(_hall_down_btn)

	var hall_sub := PopuhovoTheme.make_label(
		"Каждый малыш, выросший до 100%, отправляется в большое путешествие и приносит Радужные пуговки!",
		12,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	hall_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right_col.add_child(hall_sub)

	var hall_well := PanelContainer.new()
	hall_well.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hall_well.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hall_well.add_theme_stylebox_override("panel", _make_scroll_well_style())
	right_col.add_child(hall_well)

	var hall_stack := Control.new()
	hall_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hall_stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hall_well.add_child(hall_stack)

	_hall_scroll = ScrollContainer.new()
	_hall_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hall_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hall_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_hall_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	hall_stack.add_child(_hall_scroll)

	_hall_grid = GridContainer.new()
	_hall_grid.columns = 2
	_hall_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hall_grid.add_theme_constant_override("h_separation", 8)
	_hall_grid.add_theme_constant_override("v_separation", 8)
	_attach_flush_scroll_child(_hall_scroll, _hall_grid, 6)
	var h_vbar := _hall_scroll.get_v_scroll_bar()
	if h_vbar != null:
		h_vbar.value_changed.connect(_on_hall_scroll_val_changed)
		h_vbar.changed.connect(_on_hall_scroll_changed)

	# Warm Inviting Empty-State Card
	_hall_empty_wrap = CenterContainer.new()
	_hall_empty_wrap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hall_empty_wrap.visible = false
	hall_stack.add_child(_hall_empty_wrap)

	var emp_col := VBoxContainer.new()
	emp_col.alignment = BoxContainer.ALIGNMENT_CENTER
	emp_col.add_theme_constant_override("separation", 10)
	_hall_empty_wrap.add_child(emp_col)

	var emp_ico_c := CenterContainer.new()
	emp_col.add_child(emp_ico_c)

	var emp_ico := TextureRect.new()
	emp_ico.texture = TEX_BABY_RATTLE
	emp_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	emp_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emp_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var emp_med := _make_wreath_medallion(emp_ico, 68, 15)
	emp_ico_c.add_child(emp_med)

	var emp_title := PopuhovoTheme.make_label(
		"Первая страничка ждёт своего героя!",
		15,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_CENTER,
		true
	)
	emp_col.add_child(emp_title)

	var emp_body := PopuhovoTheme.make_label(
		"Корми, распушай и весели малыша в колыбельке слева каждый день.\nКогда шкала роста дойдёт до 100%, его памятный портрет навсегда появится в Книге поколений!",
		13,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_CENTER
	)
	emp_body.custom_minimum_size = Vector2(356, 0)
	emp_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	emp_col.add_child(emp_body)


func _on_hall_scroll_up() -> void:
	_scroll_by(_hall_scroll, -140, _hall_up_btn, _hall_down_btn, _hall_page_lbl)


func _on_hall_scroll_down() -> void:
	_scroll_by(_hall_scroll, 140, _hall_up_btn, _hall_down_btn, _hall_page_lbl)


# ==============================================================================
# TAB 2: «ЛЕТОПИСЬ ГОДА И РЕКОРДЫ ПОПУХОВО»
# ==============================================================================

func _build_almanac_tab(parent: Control) -> void:
	var page := VBoxContainer.new()
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.add_theme_constant_override("separation", 8)
	page.visible = false
	parent.add_child(page)
	_tab_pages.append(page)

	# Year Selector Strip (visible cleanly when multiple years exist)
	_year_strip = HBoxContainer.new()
	_year_strip.add_theme_constant_override("separation", 6)
	_year_strip.alignment = BoxContainer.ALIGNMENT_CENTER
	page.add_child(_year_strip)

	# Centered Golden «Кубок Года» Banner + Crown Prestige Rank Plaque
	var trophy_card := PanelContainer.new()
	trophy_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	trophy_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	trophy_card.custom_minimum_size = Vector2(0, 98)
	trophy_card.add_theme_stylebox_override("panel", _make_cell_frame_style("festival", 18, 13, true))
	page.add_child(trophy_card)

	var t_row := HBoxContainer.new()
	t_row.add_theme_constant_override("separation", 14)
	t_row.alignment = BoxContainer.ALIGNMENT_CENTER
	trophy_card.add_child(t_row)

	var trophy_ico := TextureRect.new()
	trophy_ico.texture = TEX_STAR_TROPHY
	trophy_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	trophy_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	trophy_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	trophy_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var trophy_med := _make_wreath_medallion(trophy_ico, 64, 12)
	trophy_med.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t_row.add_child(trophy_med)

	var t_col := VBoxContainer.new()
	t_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t_col.add_theme_constant_override("separation", 3)
	t_row.add_child(t_col)

	_almanac_title_lbl = PopuhovoTheme.make_label(
		"Кубок Года 1 · Летопись Попухово",
		18,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	t_col.add_child(_almanac_title_lbl)

	_almanac_sub_lbl = PopuhovoTheme.make_label(
		"Все главные подвиги, рекорды и тёплые воспоминания в сказочной деревне",
		12,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	_almanac_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t_col.add_child(_almanac_sub_lbl)

	# Crown Prestige Rank Badge
	var prestige_pill := PanelContainer.new()
	prestige_pill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	prestige_pill.custom_minimum_size = Vector2(226, 0)
	prestige_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	prestige_pill.add_theme_stylebox_override("panel", _make_darkpill_style("normal", 12, 7))
	t_row.add_child(prestige_pill)

	var p_row := HBoxContainer.new()
	p_row.add_theme_constant_override("separation", 8)
	p_row.alignment = BoxContainer.ALIGNMENT_CENTER
	prestige_pill.add_child(p_row)

	_prestige_ico = TextureRect.new()
	_prestige_ico.texture = TEX_ICON_CROWN_GOLD
	_prestige_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_prestige_ico.custom_minimum_size = Vector2(26, 26)
	_prestige_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_prestige_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_prestige_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p_row.add_child(_prestige_ico)

	var p_col := VBoxContainer.new()
	p_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p_col.add_theme_constant_override("separation", 1)
	p_row.add_child(p_col)

	_prestige_rank_lbl = PopuhovoTheme.make_label(
		"Корона I",
		14,
		PopuhovoTheme.GOLD_ACCENT,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	_prestige_rank_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.92))
	_prestige_rank_lbl.add_theme_constant_override("outline_size", 1)
	p_col.add_child(_prestige_rank_lbl)

	_prestige_sub_lbl = PopuhovoTheme.make_label(
		"Прогресс Короны: 5%",
		11,
		PopuhovoTheme.CREAM_LIGHT,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	p_col.add_child(_prestige_sub_lbl)

	# 2-Column Carved Storybook Ledger
	var alm_well := PanelContainer.new()
	alm_well.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	alm_well.size_flags_vertical = Control.SIZE_EXPAND_FILL
	alm_well.add_theme_stylebox_override("panel", _make_scroll_well_style())
	page.add_child(alm_well)

	_almanac_scroll = ScrollContainer.new()
	_almanac_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_almanac_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_almanac_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	alm_well.add_child(_almanac_scroll)

	_almanac_grid = GridContainer.new()
	_almanac_grid.columns = 2
	_almanac_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_almanac_grid.add_theme_constant_override("h_separation", 10)
	_almanac_grid.add_theme_constant_override("v_separation", 8)
	_attach_flush_scroll_child(_almanac_scroll, _almanac_grid, 6)


# ==============================================================================
# REFRESH LOGIC
# ==============================================================================

func _refresh_all() -> void:
	_refresh_header()
	_refresh_gazette_tab()
	_refresh_nursery_tab()
	_refresh_almanac_tab()


func _refresh_header() -> void:
	if _buttons_lbl != null:
		_buttons_lbl.text = str(FluffSystem.rainbow_buttons)


func _refresh_gazette_tab() -> void:
	FluffSystem.ensure_daily_orders_and_gazette()
	var s_title: String = TimeSystem.get_season_title(TimeSystem.season_id)
	if _gazette_masthead_lbl != null:
		_gazette_masthead_lbl.text = "Вестник Попухово · %s, день %d · Год %d" % [
			s_title, TimeSystem.day_of_season, TimeSystem.year
		]

	var ev: Dictionary = FluffSystem.get_daily_event_def()
	var ev_title: String = str(ev.get("title", "Светлый день под Тёплым куполом"))
	var ev_tag: String = str(ev.get("short_tag", ""))
	var ev_desc: String = str(ev.get("desc", "Жители готовят утренние поручения, а в садике Гнездюха ждёт малыш."))

	if _daily_event_title_lbl != null:
		_daily_event_title_lbl.text = (
			"★ Событие дня: %s · [%s]" % [ev_title, ev_tag]
			if not ev_tag.is_empty()
			else "★ Событие дня: %s" % ev_title
		)
	if _daily_event_desc_lbl != null:
		_daily_event_desc_lbl.text = ev_desc

	var streak: int = FluffSystem.daily_order_streak
	if _streak_lbl != null:
		_streak_lbl.text = "★ Серия дней: %d" % streak

	var guest_sp: String = FluffSystem.get_today_nest_guest()
	var guest_name: String = _get_villager_name(guest_sp) if not guest_sp.is_empty() else "Тихий день"
	var guest_served: bool = FluffSystem.is_today_nest_guest_served()
	var has_guest: bool = not guest_sp.is_empty()
	if _guest_name_lbl != null:
		_guest_name_lbl.text = "Гость в гнезде сегодня: %s" % guest_name
	if _guest_status_lbl != null:
		if not has_guest:
			_guest_status_lbl.text = "Гость заглянет завтра к чаю"
			_guest_status_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)
		elif guest_served:
			_guest_status_lbl.text = "✓ Уютное чаепитие уже состоялось"
			_guest_status_lbl.add_theme_color_override("font_color", Color("#2d6233"))
		else:
			_guest_status_lbl.text = "Ждёт тебя дома на тёплое чаепитие!"
			_guest_status_lbl.add_theme_color_override("font_color", Color("#7c460e"))

	_refresh_orders_list()


func _refresh_orders_list() -> void:
	if _orders_vbox == null:
		return
	for ch in _orders_vbox.get_children():
		ch.queue_free()

	FluffSystem.ensure_daily_orders_and_gazette()
	var orders: Array[Dictionary] = FluffSystem.daily_orders
	var done_cnt: int = 0
	for ord: Dictionary in orders:
		if bool(ord.get("completed", false)):
			done_cnt += 1

	if _orders_done_pill_lbl != null:
		_orders_done_pill_lbl.text = "Выполнено: %d / %d" % [done_cnt, maxi(3, orders.size())]

	if orders.is_empty():
		var emp_card := PanelContainer.new()
		emp_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		emp_card.custom_minimum_size = Vector2(0, 140)
		emp_card.add_theme_stylebox_override("panel", _make_cell_frame_style("normal", 20, 18, false))
		_orders_vbox.add_child(emp_card)

		var emp_lbl := PopuhovoTheme.make_label(
			"Утренние поручения от жителей появятся здесь с началом нового дня в Попухово!",
			14,
			PopuhovoTheme.INK_MUTED,
			HORIZONTAL_ALIGNMENT_CENTER
		)
		emp_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		emp_card.add_child(emp_lbl)
		return

	for i in range(orders.size()):
		_add_daily_order_card(i, orders[i])

	PopuhovoTheme.set_scroll_children_pass(_orders_vbox)


func _add_daily_order_card(idx: int, ord: Dictionary) -> void:
	var req_species: String = str(ord.get("species_id", "gnezdyuh"))
	var req_item: String = str(ord.get("item_id", ""))
	var req_qty: int = maxi(1, int(ord.get("required", 1)))
	var have_qty: int = FluffSystem.get_item_count(req_item) if not req_item.is_empty() else 0
	var is_done: bool = bool(ord.get("completed", false))
	var is_ready: bool = (not is_done) and (not req_item.is_empty()) and (have_qty >= req_qty)

	var item_name: String = _get_item_name(req_item)
	var villager_name: String = str(ord.get("speaker_name", _get_villager_name(req_species)))
	var order_title: String = str(ord.get("title", ""))
	if order_title.is_empty():
		order_title = "Поручение: %s" % item_name
	var order_note: String = str(ord.get("desc", ""))

	var btn_rew: int = maxi(1, int(ord.get("reward_buttons", 2)))
	var heart_rew: int = int(ord.get("hearts_reward", 2))
	var crown_rew: int = maxi(0, int(ord.get("reward_crown", 1)))

	var frame_kind: String = "festival" if is_ready else "normal"
	var frame_tint: Color = Color(0.91, 0.99, 0.90, 1.0) if is_done else Color.WHITE

	var card := PanelContainer.new()
	card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.custom_minimum_size = Vector2(0, 98)
	card.add_theme_stylebox_override("panel", _make_cell_frame_style(frame_kind, 16, 12, false, frame_tint))
	_orders_vbox.add_child(card)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(row)

	# Left: Villager Portrait (Animated Popushok or Bust Frame for Larn / Otsi / Swamp Master)
	if AnimatedPopushokPortrait.is_bust_species(req_species):
		var bust_slot: Dictionary = PopuhovoTheme.make_bust_portrait_frame(
			req_species,
			Color(0.95, 0.91, 0.82, 1.0),
			Color(0.42, 0.25, 0.12, 1.0),
			Vector2(68.0, 66.0),
			1,
			false
		)
		var b_frame := bust_slot.get("frame", null) as Control
		if b_frame != null:
			b_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			row.add_child(b_frame)
	else:
		var anim_p := PopuhovoTheme.make_popushok_portrait(req_species, "", 1, true)
		var med := _make_wreath_medallion(anim_p, 66, 6, true)
		med.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(med)

	# Middle: Title, Requester, Wooden Mini-Slot with Requested Item (have / required)
	var mid_col := VBoxContainer.new()
	mid_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mid_col.add_theme_constant_override("separation", 4)
	row.add_child(mid_col)

	var top_line := HBoxContainer.new()
	top_line.add_theme_constant_override("separation", 7)
	top_line.alignment = BoxContainer.ALIGNMENT_BEGIN
	mid_col.add_child(top_line)

	var title_lbl := PopuhovoTheme.make_label(order_title, 14, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	title_lbl.clip_text = true
	title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_line.add_child(title_lbl)

	var req_pill := _make_badge_pill(
		villager_name,
		Color(0.935, 0.870, 0.740, 0.95),
		Color("#9c6d36"),
		PopuhovoTheme.INK_DARK,
		11
	)
	req_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top_line.add_child(req_pill)

	if not order_note.is_empty():
		var note_lbl := PopuhovoTheme.make_label(order_note, 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
		note_lbl.clip_text = true
		note_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		mid_col.add_child(note_lbl)

	var req_row := HBoxContainer.new()
	req_row.add_theme_constant_override("separation", 8)
	req_row.alignment = BoxContainer.ALIGNMENT_CENTER
	mid_col.add_child(req_row)

	var item_slot := _make_wooden_slot_icon(_get_item_icon(req_item), 34, 24, is_ready)
	item_slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	req_row.add_child(item_slot)

	var item_lbl := PopuhovoTheme.make_label(item_name, 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	item_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	item_lbl.clip_text = true
	item_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	req_row.add_child(item_lbl)

	var count_bg := Color("#2d5e34") if (is_done or have_qty >= req_qty) else Color("#5c3a1e")
	var count_bd := Color("#88d07c") if (is_done or have_qty >= req_qty) else Color("#b8864a")
	var count_txt := "%d / %d ✓" % [req_qty, req_qty] if is_done else "%d / %d" % [have_qty, req_qty]
	var count_pill := _make_badge_pill(count_txt, count_bg, count_bd, PopuhovoTheme.CREAM_LIGHT, 12)
	count_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	req_row.add_child(count_pill)

	# Right: Rewards Badge + Birch-Scroll «Выполнить» Button / «✓ Выполнено» Badge
	var right_col := VBoxContainer.new()
	right_col.custom_minimum_size = Vector2(216, 0)
	right_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	right_col.add_theme_constant_override("separation", 6)
	row.add_child(right_col)

	var rew_pill := PanelContainer.new()
	rew_pill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rew_pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rew_pill.add_theme_stylebox_override("panel", _make_darkpill_style("normal", 8, 4))
	right_col.add_child(rew_pill)

	var rew_row := HBoxContainer.new()
	rew_row.alignment = BoxContainer.ALIGNMENT_CENTER
	rew_row.add_theme_constant_override("separation", 5)
	rew_pill.add_child(rew_row)

	var r_ico := TextureRect.new()
	r_ico.texture = TEX_RAINBOW_BTN
	r_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r_ico.custom_minimum_size = Vector2(16, 16)
	r_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rew_row.add_child(r_ico)

	var rew_parts: Array[String] = ["+%d" % maxi(1, btn_rew)]
	if heart_rew > 0:
		rew_parts.append("+%d ♥" % heart_rew)
	if crown_rew > 0:
		rew_parts.append("+%d%% Корона" % crown_rew)
	var rew_lbl := PopuhovoTheme.make_label(" · ".join(rew_parts), 11, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	rew_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.90))
	rew_lbl.add_theme_constant_override("outline_size", 1)
	rew_row.add_child(rew_lbl)

	if is_done:
		var done_box := _make_badge_pill("✓ Выполнено", Color("#2d5e34"), Color("#86ce7a"), PopuhovoTheme.CREAM_LIGHT, 13)
		done_box.custom_minimum_size = Vector2(0, 34)
		done_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		right_col.add_child(done_box)
	else:
		var action_btn := _make_carved_icon_button(
			"Выполнить",
			TEX_RAINBOW_BTN if is_ready else null,
			13,
			Vector2(0, 36),
			true,
			is_ready
		)
		action_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		action_btn.disabled = not is_ready
		action_btn.tooltip_text = (
			"Отдать %s ×%d и получить награду!" % [item_name, req_qty]
			if is_ready
			else "Нужно ещё %d шт. «%s»" % [maxi(1, req_qty - have_qty), item_name]
		)
		action_btn.pressed.connect(_on_complete_order_pressed.bind(idx))
		right_col.add_child(action_btn)


func _on_complete_order_pressed(idx: int) -> void:
	var res: Dictionary = FluffSystem.complete_daily_order(idx)
	if bool(res.get("ok", false)):
		AudioSystem.play_celebrate_chord()
		_refresh_header()
		_refresh_gazette_tab()


# ==============================================================================
# TAB 1: NURSERY REFRESH
# ==============================================================================

func _refresh_nursery_tab() -> void:
	var baby: Dictionary = FluffSystem.ensure_active_baby()
	var b_name: String = str(baby.get("name", "Малыш-пушочек"))
	var tint_hex: String = str(baby.get("tint_hex", "#ffb7c8"))
	var accent_hex: String = str(baby.get("accent_hex", "#e85d82"))
	var trait_txt: String = str(baby.get("trait", "Любит сказки и сладкие ягодки"))
	var color_name: String = str(baby.get("palette_label", "Редкий пушок"))
	var care_xp: int = clampi(int(baby.get("care_xp", 0)), 0, 100)
	var stage: int = clampi(int(baby.get("stage", 1 + int(floor(float(care_xp) / 25.0)))), 1, 4)
	var stage_name: String = BABY_STAGE_NAMES[clampi(stage - 1, 0, BABY_STAGE_NAMES.size() - 1)]

	if _baby_stage_badge_lbl != null:
		_baby_stage_badge_lbl.text = "Этап %d / 4" % stage
	if _baby_preview != null:
		_baby_preview.configure(tint_hex, accent_hex, stage, false)
	if _baby_name_lbl != null:
		_baby_name_lbl.text = b_name
	if _baby_color_swatch != null:
		_baby_color_swatch.color = Color.from_string(tint_hex, Color("#ffb7c8"))
	if _baby_color_lbl != null:
		_baby_color_lbl.text = color_name
	if _baby_trait_lbl != null:
		_baby_trait_lbl.text = "Характер: %s" % trait_txt
	if _baby_progress_title_lbl != null:
		_baby_progress_title_lbl.text = "Этап %d / 4 · %s" % [stage, stage_name]
	if _baby_progress_pct_lbl != null:
		_baby_progress_pct_lbl.text = "%d%%" % care_xp
	if _baby_progress_bar != null:
		_baby_progress_bar.value = float(care_xp)

	for spec: Dictionary in CARE_SPECS:
		var act_id: String = str(spec["action"])
		var btn: Button = _care_buttons.get(act_id) as Button
		if btn == null:
			continue
		var done_today: bool = _is_baby_action_done_today(baby, act_id)
		btn.disabled = done_today
		_set_carved_icon_button(
			btn,
			str(spec["done_label"]) if done_today else str(spec["label"]),
			spec["icon"] as Texture2D
		)

	_refresh_hall_of_fame()


func _on_care_action_pressed(action_id: String) -> void:
	var res: Dictionary = FluffSystem.care_for_baby(action_id)
	if bool(res.get("ok", false)):
		var graduated: bool = bool(res.get("graduated", false))
		if graduated:
			AudioSystem.play_celebrate_chord()
			if _baby_preview != null:
				_baby_preview.trigger_love_burst(14)
		else:
			if action_id == "fluff":
				AudioSystem.play_purr()
			else:
				AudioSystem.play_chirp("player_baby")
				AudioSystem.play_pickup()
			if _baby_preview != null:
				_baby_preview.trigger_love_burst(8)
		_refresh_header()
		_refresh_nursery_tab()


func _refresh_hall_of_fame() -> void:
	if _hall_grid == null:
		return
	for ch in _hall_grid.get_children():
		ch.queue_free()

	var babies: Array[Dictionary] = FluffSystem.graduated_babies
	if _hall_count_lbl != null:
		_hall_count_lbl.text = "Выпущено: %d" % babies.size()

	var is_empty: bool = babies.is_empty()
	if _hall_empty_wrap != null:
		_hall_empty_wrap.visible = is_empty
	if _hall_scroll != null:
		_hall_scroll.visible = not is_empty
	if is_empty:
		call_deferred("_sync_hall_scroll_nav")
		return

	# Show newest graduates first
	for idx in range(babies.size() - 1, -1, -1):
		var b: Dictionary = babies[idx]
		var b_name: String = str(b.get("name", "Малыш"))
		var b_trait: String = str(b.get("trait", "Ласковый пушочек"))
		var tint_hex: String = str(b.get("tint_hex", "#ffb7c8"))
		var accent_hex: String = str(b.get("accent_hex", "#e85d82"))
		var tint_col: Color = Color.from_string(tint_hex, Color("#ffb7c8"))

		var gy: int = int(b.get("graduated_year", 1))
		var gs: String = str(b.get("graduated_season", "summer"))
		var gd_raw: int = maxi(1, int(b.get("graduated_day", 1)))
		var gd_season: int = posmod(gd_raw - 1, TimeSystem.DAYS_PER_SEASON) + 1
		var grad_date: String = "Год %d · %s, д.%d" % [gy, TimeSystem.get_season_title(gs), gd_season]

		var card := PanelContainer.new()
		card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(0, 78)
		var card_tint: Color = tint_col.lerp(Color.WHITE, 0.86)
		card.add_theme_stylebox_override("panel", _make_pill_style("normal", 8, 7, card_tint))
		_hall_grid.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		card.add_child(row)

		# Mini Tinted Popushok Medallion
		var med := PanelContainer.new()
		med.custom_minimum_size = Vector2(50, 50)
		med.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var m_sb := StyleBoxFlat.new()
		m_sb.bg_color = Color(0.995, 0.968, 0.895, 0.96)
		m_sb.border_color = tint_col.darkened(0.32)
		m_sb.set_border_width_all(2)
		m_sb.set_corner_radius_all(25)
		m_sb.content_margin_left = 2
		m_sb.content_margin_right = 2
		m_sb.content_margin_top = 2
		m_sb.content_margin_bottom = 2
		med.add_theme_stylebox_override("panel", m_sb)
		row.add_child(med)

		var mini_p := BabyPopushokPreview.new()
		mini_p.custom_minimum_size = Vector2(44, 44)
		mini_p.configure(tint_hex, accent_hex, 4, true)
		med.add_child(mini_p)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		info.add_theme_constant_override("separation", 2)
		row.add_child(info)

		var n_lbl := PopuhovoTheme.make_label(b_name, 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		n_lbl.clip_text = true
		n_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		info.add_child(n_lbl)

		var t_lbl := PopuhovoTheme.make_label(b_trait, 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
		t_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t_lbl.max_lines_visible = 2
		t_lbl.add_theme_constant_override("line_spacing", -1)
		info.add_child(t_lbl)

		var d_lbl := PopuhovoTheme.make_label("★ %s" % grad_date, 10, Color("#7b4610"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
		d_lbl.clip_text = true
		d_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		info.add_child(d_lbl)

	PopuhovoTheme.set_scroll_children_pass(_hall_grid)
	call_deferred("_sync_hall_scroll_nav")


func _sync_hall_scroll_nav() -> void:
	_sync_scroll_nav(_hall_scroll, _hall_up_btn, _hall_down_btn, _hall_page_lbl)


# ==============================================================================
# TAB 2: YEARLY ALMANAC REFRESH
# ==============================================================================

func _refresh_almanac_tab() -> void:
	var avail_years: Array[int] = _get_available_almanac_years()
	if not avail_years.has(_selected_almanac_year):
		_selected_almanac_year = avail_years[avail_years.size() - 1] if not avail_years.is_empty() else TimeSystem.year

	# Rebuild Year Selector Strip when multiple years exist
	if _year_strip != null:
		for ch in _year_strip.get_children():
			ch.queue_free()
		_year_strip.visible = avail_years.size() > 1
		if avail_years.size() > 1:
			var y_lbl := PopuhovoTheme.make_label("Выбери год летописи:", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
			_year_strip.add_child(y_lbl)
			for y_num: int in avail_years:
				var is_sel: bool = (y_num == _selected_almanac_year)
				var y_btn := _make_compact_button("Год %d" % y_num, 12, Vector2(82, 30), 10)
				if is_sel:
					y_btn.add_theme_stylebox_override("normal", _make_darkpill_style("normal", 10, 4))
					y_btn.add_theme_stylebox_override("hover", _make_darkpill_style("hover", 10, 4))
					y_btn.add_theme_stylebox_override("pressed", _make_darkpill_style("pressed", 10, 4))
					y_btn.add_theme_color_override("font_color", PopuhovoTheme.GOLD_ACCENT)
					y_btn.add_theme_color_override("font_hover_color", PopuhovoTheme.GOLD_ACCENT)
				y_btn.pressed.connect(_on_select_almanac_year.bind(y_num))
				_year_strip.add_child(y_btn)

	var snap: Dictionary = FluffSystem.get_year_almanac_snapshot(_selected_almanac_year)
	var is_current_year: bool = (_selected_almanac_year == TimeSystem.year)

	if _almanac_title_lbl != null:
		_almanac_title_lbl.text = "Кубок Года %d · Летопись Попухово" % _selected_almanac_year
	if _almanac_sub_lbl != null:
		if is_current_year:
			_almanac_sub_lbl.text = "%s, день %d · Прожито дней в Попухово: %d" % [
				TimeSystem.get_season_title(TimeSystem.season_id),
				TimeSystem.day_of_season,
				TimeSystem.total_days,
			]
		else:
			_almanac_sub_lbl.text = "Памятная страница завершённого %d-го года жизни в Попухово" % _selected_almanac_year

	# Crown Prestige Rank Header
	var prestige_lvl: int = FluffSystem.crown_prestige_level
	var roman: String = FluffSystem.get_crown_roman_numeral()
	if _prestige_ico != null:
		_prestige_ico.texture = TEX_ICON_CROWN_GOLD if (prestige_lvl >= 1 or FluffSystem.is_gold_crown()) else TEX_ICON_CROWN_GREY
	if _prestige_rank_lbl != null:
		if prestige_lvl >= 1:
			var stars: String = "★".repeat(mini(5, prestige_lvl))
			_prestige_rank_lbl.text = "Корона %s %s" % [roman, stars]
		else:
			_prestige_rank_lbl.text = "Корона I ★" if FluffSystem.is_gold_crown() else "Корона I"
	if _prestige_sub_lbl != null:
		if prestige_lvl >= 1:
			_prestige_sub_lbl.text = "Престиж %d · %d%%" % [prestige_lvl, FluffSystem.crown_progress]
		else:
			_prestige_sub_lbl.text = "Сияние Короны: %d%%" % FluffSystem.crown_progress

	# Populate 2-Column Carved Storybook Ledger
	if _almanac_grid == null:
		return
	for ch in _almanac_grid.get_children():
		ch.queue_free()

	var crops_val: int = int(snap.get("harvests", 0))
	var dishes_val: int = int(snap.get("dishes", 0))
	var orders_val: int = int(snap.get("orders", 0))
	var babies_val: int = int(snap.get("babies", 0))
	var depth_val: int = maxi(int(snap.get("max_depth", 0)), FluffSystem.deep_burrow_max_depth if is_current_year else 0)
	var shiny_val: int = int(snap.get("star3", 0))
	var teas_val: int = FluffSystem.nest_guests_hosted
	var trepuhs_val: int = int(snap.get("trepuhs", 0))
	var trepuhs_all: int = FluffSystem.washed_npcs.size() + FluffSystem.get_groomed_wild_count() + FluffSystem.deep_burrow_trepuhs_calmed
	var best_friend_info: Dictionary = _resolve_best_friend(snap)
	var rb_earned: int = int(snap.get("buttons", 0))

	var entries: Array[Dictionary] = [
		{
			"title": "Урожай с грядок",
			"sub": "Собранные плоды Оранжереи за год",
			"val": str(crops_val),
			"icon": TEX_ICON_CROP,
		},
		{
			"title": "Приготовлено блюд",
			"sub": "Рецептов открыто всего: %d" % FluffSystem.crafted_recipes.size(),
			"val": str(dishes_val),
			"icon": TEX_ICON_DISH,
		},
		{
			"title": "Выполнено поручений дня",
			"sub": "Всего за всё время: %d" % FluffSystem.daily_orders_total_done,
			"val": str(orders_val),
			"icon": TEX_GAZETTE,
		},
		{
			"title": "Выращено малышей",
			"sub": "В Книге поколений: %d" % FluffSystem.graduated_babies.size(),
			"val": str(babies_val),
			"icon": TEX_BABY_RATTLE,
		},
		{
			"title": "Макс. глубина Корневых Нор",
			"sub": "Рекорд за всё время: этаж %d" % FluffSystem.deep_burrow_max_depth if FluffSystem.deep_burrow_max_depth > 0 else "Экспедиции вглубь подземелья",
			"val": ("Этаж %d" % depth_val) if depth_val > 0 else "—",
			"icon": TEX_ICON_BURROW,
		},
		{
			"title": "Сияющих находок ★★★",
			"sub": "Всего Сияющих (★★★): %d" % FluffSystem.star_three_count,
			"val": str(shiny_val),
			"icon": TEX_STAR_BERRY_GOLD,
		},
		{
			"title": "Чаепитий с гостями в гнезде",
			"sub": "Тёплые встречи у домашнего самовара",
			"val": str(teas_val),
			"icon": TEX_NEST_GUEST_TEA,
		},
		{
			"title": "Спасённых трепухов",
			"sub": "Всего отмыто и причёсано: %d" % trepuhs_all,
			"val": str(maxi(trepuhs_val, trepuhs_all) if is_current_year and trepuhs_val == 0 else trepuhs_val),
			"icon": TEX_ICON_FLUFF,
		},
		{
			"title": "Лучший друг года",
			"sub": str(best_friend_info.get("sub", "Самая крепкая дружба в деревне")),
			"val": str(best_friend_info.get("name", "Ещё впереди")),
			"icon": best_friend_info.get("icon", TEX_STAR_TROPHY) as Texture2D,
			"highlight": true,
		},
		{
			"title": "Радужных пуговок",
			"sub": "Серия дней: %d · Баланс: %d" % [FluffSystem.daily_order_streak, FluffSystem.rainbow_buttons],
			"val": "+%d" % rb_earned if rb_earned > 0 else str(FluffSystem.rainbow_buttons),
			"icon": TEX_RAINBOW_BTN,
		},
	]

	for entry: Dictionary in entries:
		_add_almanac_tile(entry)

	PopuhovoTheme.set_scroll_children_pass(_almanac_grid)


func _add_almanac_tile(entry: Dictionary) -> void:
	var is_hi: bool = bool(entry.get("highlight", false))
	var card := PanelContainer.new()
	card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.custom_minimum_size = Vector2(0, 62)
	var tint := Color(1.04, 0.99, 0.86, 1.0) if is_hi else Color.WHITE
	card.add_theme_stylebox_override("panel", _make_pill_style("normal", 10, 7, tint))
	_almanac_grid.add_child(card)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(row)

	var slot := _make_wooden_slot_icon(entry.get("icon", TEX_STAR_TROPHY) as Texture2D, 38, 26, is_hi)
	slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(slot)

	var mid := VBoxContainer.new()
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mid.add_theme_constant_override("separation", 1)
	row.add_child(mid)

	var t_lbl := PopuhovoTheme.make_label(str(entry.get("title", "")), 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	t_lbl.clip_text = true
	t_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	mid.add_child(t_lbl)

	var s_lbl := PopuhovoTheme.make_label(str(entry.get("sub", "")), 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
	s_lbl.clip_text = true
	s_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	mid.add_child(s_lbl)

	var val_str: String = str(entry.get("val", "0"))
	var val_pill := PanelContainer.new()
	val_pill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	val_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	val_pill.add_theme_stylebox_override("panel", _make_darkpill_style("normal", 10, 4))
	row.add_child(val_pill)

	var v_lbl := PopuhovoTheme.make_label(
		val_str,
		13 if val_str.length() <= 10 else 11,
		PopuhovoTheme.GOLD_ACCENT,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	v_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.90))
	v_lbl.add_theme_constant_override("outline_size", 1)
	val_pill.add_child(v_lbl)


func _on_select_almanac_year(year_num: int) -> void:
	_selected_almanac_year = maxi(1, year_num)
	_refresh_almanac_tab()


# ==============================================================================
# FLUFFSYSTEM HELPERS
# ==============================================================================

func _is_baby_action_done_today(baby: Dictionary, action_id: String) -> bool:
	var today: int = TimeSystem.total_days
	match action_id:
		"feed":
			return int(baby.get("fed_day", -1)) == today
		"fluff":
			return int(baby.get("fluffed_day", -1)) == today
		"play":
			return int(baby.get("played_day", -1)) == today
	return false


func _get_available_almanac_years() -> Array[int]:
	var years: Array[int] = []
	for ch: Dictionary in FluffSystem.yearly_chronicles:
		var yn: int = int(ch.get("year", 0))
		if yn >= 1 and not years.has(yn):
			years.append(yn)
	if not years.has(TimeSystem.year):
		years.append(TimeSystem.year)
	years.sort()
	return years


func _resolve_best_friend(snap: Dictionary) -> Dictionary:
	var sid: String = str(snap.get("best_friend_id", ""))
	var snap_name: String = str(snap.get("best_friend_name", ""))
	var hearts: int = FluffSystem.get_villager_hearts(sid) if not sid.is_empty() else 0

	if sid.is_empty():
		return {
			"name": snap_name if not snap_name.is_empty() else "Ещё впереди",
			"sub": "Угощай жителей и дари подарки!",
			"icon": TEX_STAR_TROPHY,
		}

	var v_name: String = snap_name if not snap_name.is_empty() else _get_villager_name(sid)
	var p_path: String = PopuhovoTheme.get_portrait_path(sid, "")
	var p_tex: Texture2D = load(p_path) as Texture2D if ResourceLoader.exists(p_path) else TEX_STAR_TROPHY
	var hearts_str: String = "♥".repeat(clampi(hearts, 1, 5)) if hearts > 0 else "Верный друг"
	return {
		"name": v_name,
		"sub": "Дружба: %s (%d / 5)" % [hearts_str, hearts] if hearts > 0 else "Самый близкий друг года",
		"icon": p_tex,
	}


# ==============================================================================
# STORYBOOK STYLE & WIDGET FACTORIES (MATCHING CALENDARMODAL 16-BIT LANGUAGE)
# ==============================================================================

func _make_cell_frame_style(
	kind: String,
	pad_x: int = 13,
	pad_y: int = 10,
	tile_edges: bool = false,
	tint: Color = Color.WHITE
) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	match kind:
		"today":
			s.texture = TEX_CELL_TODAY
			s.texture_margin_left = 26
			s.texture_margin_right = 26
			s.texture_margin_top = 26
			s.texture_margin_bottom = 26
		"festival":
			s.texture = TEX_CELL_FESTIVAL
			s.texture_margin_left = 26
			s.texture_margin_right = 26
			s.texture_margin_top = 26
			s.texture_margin_bottom = 26
		"birthday":
			s.texture = TEX_CELL_BIRTHDAY
			s.texture_margin_left = 30
			s.texture_margin_right = 30
			s.texture_margin_top = 30
			s.texture_margin_bottom = 30
		_:
			s.texture = TEX_CELL_NORMAL
			s.texture_margin_left = 36
			s.texture_margin_right = 36
			s.texture_margin_top = 24
			s.texture_margin_bottom = 24
	var mode := StyleBoxTexture.AXIS_STRETCH_MODE_TILE if tile_edges else StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	s.axis_stretch_horizontal = mode
	s.axis_stretch_vertical = mode
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = pad_y
	s.content_margin_bottom = pad_y
	s.modulate_color = tint
	return s


func _make_darkpill_style(
	state: String = "normal",
	pad_x: int = 8,
	pad_y: int = 4,
	tint: Color = Color.WHITE
) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	match state:
		"hover":
			s.texture = TEX_DARKPILL_HOVER
		"pressed":
			s.texture = TEX_DARKPILL_PRESSED
		_:
			s.texture = TEX_DARKPILL_NORMAL
	s.texture_margin_left = 10
	s.texture_margin_right = 10
	s.texture_margin_top = 9
	s.texture_margin_bottom = 9
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = pad_y
	s.content_margin_bottom = pad_y
	s.modulate_color = tint
	return s


func _make_pill_style(
	state: String = "normal",
	pad_x: int = 8,
	pad_y: int = 6,
	tint: Color = Color.WHITE
) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	match state:
		"hover":
			s.texture = TEX_PILL_HOVER
		"pressed":
			s.texture = TEX_PILL_PRESSED
		_:
			s.texture = TEX_PILL_NORMAL
	s.texture_margin_left = 10
	s.texture_margin_right = 10
	s.texture_margin_top = 9
	s.texture_margin_bottom = 9
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = pad_y
	s.content_margin_bottom = pad_y
	s.modulate_color = tint
	return s


func _make_scroll_button_style(
	state: String,
	compact: bool,
	pad_x: int,
	pad_y: int,
	tint: Color = Color.WHITE
) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	if compact:
		match state:
			"hover":
				s.texture = TEX_BTN_COMPACT_HOVER
			"pressed":
				s.texture = TEX_BTN_COMPACT_PRESSED
			"disabled":
				s.texture = TEX_BTN_COMPACT_DISABLED
			_:
				s.texture = TEX_BTN_COMPACT_NORMAL
		s.texture_margin_left = 12
		s.texture_margin_right = 12
		s.texture_margin_top = 10
		s.texture_margin_bottom = 12
	else:
		match state:
			"hover":
				s.texture = TEX_BTN_HOVER
			"pressed":
				s.texture = TEX_BTN_PRESSED
			"disabled":
				s.texture = TEX_BTN_DISABLED
			_:
				s.texture = TEX_BTN_NORMAL
		s.texture_margin_left = 26
		s.texture_margin_right = 26
		s.texture_margin_top = 10
		s.texture_margin_bottom = 12
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = pad_y
	s.content_margin_bottom = pad_y
	s.modulate_color = tint
	return s


func _make_scroll_well_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.938, 0.888, 0.790, 0.90)
	sb.border_color = Color("#8f6236")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 8
	sb.content_margin_right = 4
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb


func _make_parchment_inset_style(
	bg: Color,
	border: Color,
	pad_x: int = 10,
	pad_y: int = 8,
	radius: int = 7
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


func _attach_flush_scroll_child(sc: ScrollContainer, child: Control, right_pad: int = 6) -> MarginContainer:
	var m := PopuhovoTheme.add_scroll_child(sc, child, right_pad)
	m.add_theme_constant_override("margin_right", right_pad)
	m.add_theme_constant_override("margin_top", 2)
	m.add_theme_constant_override("margin_bottom", 4)
	var vbar := sc.get_v_scroll_bar()
	if vbar != null:
		vbar.custom_minimum_size.x = 20.0
	return m


func _make_wooden_slot_icon(
	tex: Texture2D,
	slot_px: int = 36,
	icon_px: int = 24,
	active: bool = false
) -> PanelContainer:
	var slot := PanelContainer.new()
	slot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	slot.custom_minimum_size = Vector2(slot_px, slot_px)
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s_sb := PopuhovoTheme.make_slot_style(active)
	var pad := maxi(3, int(round(float(slot_px - icon_px) * 0.5)))
	s_sb.content_margin_left = pad
	s_sb.content_margin_right = pad
	s_sb.content_margin_top = pad
	s_sb.content_margin_bottom = pad
	slot.add_theme_stylebox_override("panel", s_sb)

	var ico := TextureRect.new()
	ico.texture = tex
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(ico)
	return slot


func _make_wreath_medallion(
	inner_ctrl: Control,
	size_px: int = 64,
	inset_px: int = 14,
	center_child: bool = false
) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(size_px, size_px)
	holder.size = Vector2(size_px, size_px)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var bg := TextureRect.new()
	bg.texture = TEX_PORTRAIT_WREATH
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(bg)

	if center_child:
		var cc := CenterContainer.new()
		cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cc.offset_left = inset_px
		cc.offset_top = inset_px
		cc.offset_right = -inset_px
		cc.offset_bottom = -inset_px
		cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cc.add_child(inner_ctrl)
		holder.add_child(cc)
	else:
		inner_ctrl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		inner_ctrl.offset_left = inset_px
		inner_ctrl.offset_top = inset_px
		inner_ctrl.offset_right = -inset_px
		inner_ctrl.offset_bottom = -inset_px
		holder.add_child(inner_ctrl)

	return holder


func _make_compact_button(label_text: String, font_size: int = 13, min_size: Vector2 = Vector2(96, 36), pad_x: int = 12) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.custom_minimum_size = min_size
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color(0.08, 0.03, 0.01, 1.0))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_disabled_color", Color(0.42, 0.32, 0.24, 0.78))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.86, 0.45))
	btn.add_theme_constant_override("outline_size", 1)
	btn.add_theme_stylebox_override("normal", _make_scroll_button_style("normal", true, pad_x, 6))
	btn.add_theme_stylebox_override("hover", _make_scroll_button_style("hover", true, pad_x, 6))
	var p_sb := _make_scroll_button_style("pressed", true, pad_x, 6)
	p_sb.content_margin_top += 1
	p_sb.content_margin_bottom = maxf(5.0, p_sb.content_margin_bottom - 1.0)
	btn.add_theme_stylebox_override("pressed", p_sb)
	btn.add_theme_stylebox_override("disabled", _make_scroll_button_style("disabled", true, pad_x, 6))
	btn.pressed.connect(_play_click_sfx)
	return btn


func _play_click_sfx() -> void:
	AudioSystem.play_ui_click()


func _make_carved_icon_button(
	label_text: String,
	icon_tex: Texture2D,
	font_size: int = 14,
	min_size: Vector2 = Vector2(140, 40),
	compact: bool = false,
	golden_glaze: bool = false
) -> Button:
	var btn := Button.new()
	btn.text = ""
	btn.custom_minimum_size = min_size
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(_play_click_sfx)

	var tint := Color(1.06, 0.97, 0.76, 1.0) if golden_glaze else Color.WHITE
	var hover_tint := Color(1.09, 1.01, 0.82, 1.0) if golden_glaze else Color.WHITE
	var pad_x := 10 if compact else 24
	btn.add_theme_stylebox_override("normal", _make_scroll_button_style("normal", compact, pad_x, 6, tint))
	btn.add_theme_stylebox_override("hover", _make_scroll_button_style("hover", compact, pad_x, 6, hover_tint))
	btn.add_theme_stylebox_override("pressed", _make_scroll_button_style("pressed", compact, pad_x, 6, tint))
	btn.add_theme_stylebox_override("disabled", _make_scroll_button_style("normal", compact, pad_x, 6, Color(0.92, 0.87, 0.78, 0.88)))

	var mc := MarginContainer.new()
	mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mc.add_theme_constant_override("margin_left", 9 if compact else 24)
	mc.add_theme_constant_override("margin_right", 9 if compact else 24)
	mc.add_theme_constant_override("margin_top", 4)
	mc.add_theme_constant_override("margin_bottom", 4)
	btn.add_child(mc)

	var hbox := HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 6)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mc.add_child(hbox)

	var ico := TextureRect.new()
	ico.texture = icon_tex
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.custom_minimum_size = Vector2(20, 20)
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ico.visible = (icon_tex != null)
	hbox.add_child(ico)

	var lbl := PopuhovoTheme.make_label(label_text, font_size, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	lbl.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.86, 0.50))
	lbl.add_theme_constant_override("outline_size", 1)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(lbl)

	btn.button_down.connect(_on_carved_btn_down.bind(mc))
	btn.button_up.connect(_on_carved_btn_up.bind(mc))

	btn.set_meta("it_icon", ico)
	btn.set_meta("it_label", lbl)
	btn.set_meta("it_base_font_size", font_size)
	return btn


func _on_carved_btn_down(mc: MarginContainer) -> void:
	mc.add_theme_constant_override("margin_top", 5)
	mc.add_theme_constant_override("margin_bottom", 3)


func _on_carved_btn_up(mc: MarginContainer) -> void:
	mc.add_theme_constant_override("margin_top", 4)
	mc.add_theme_constant_override("margin_bottom", 4)


func _set_carved_icon_button(btn: Button, label_text: String, icon_tex: Texture2D) -> void:
	if btn == null:
		return
	if btn.has_meta("it_label"):
		var lbl := btn.get_meta("it_label") as Label
		if lbl != null:
			lbl.text = label_text
			var base_sz: int = int(btn.get_meta("it_base_font_size", 14))
			lbl.add_theme_font_size_override("font_size", base_sz - 1 if label_text.length() > 34 else base_sz)
			lbl.add_theme_color_override("font_color", Color(0.32, 0.22, 0.14, 0.88) if btn.disabled else PopuhovoTheme.INK_DARK)
	if btn.has_meta("it_icon"):
		var ico := btn.get_meta("it_icon") as TextureRect
		if ico != null:
			ico.texture = icon_tex
			ico.visible = (icon_tex != null)
			ico.modulate = Color(1.0, 1.0, 1.0, 0.72) if btn.disabled else Color.WHITE


func _style_mode_tab_button(btn: Button, active: bool) -> void:
	if btn == null:
		return
	if active:
		btn.add_theme_stylebox_override("normal", _make_darkpill_style("normal", 0, 0))
		btn.add_theme_stylebox_override("hover", _make_darkpill_style("hover", 0, 0))
		btn.add_theme_stylebox_override("pressed", _make_darkpill_style("pressed", 0, 0))
		btn.add_theme_stylebox_override("disabled", _make_darkpill_style("normal", 0, 0))
	else:
		btn.add_theme_stylebox_override("normal", _make_scroll_button_style("normal", true, 8, 5))
		btn.add_theme_stylebox_override("hover", _make_scroll_button_style("hover", true, 8, 5))
		btn.add_theme_stylebox_override("pressed", _make_scroll_button_style("pressed", true, 8, 5))
		btn.add_theme_stylebox_override("disabled", _make_scroll_button_style("disabled", true, 8, 5))

	if btn.has_meta("it_label"):
		var lbl := btn.get_meta("it_label") as Label
		if lbl != null:
			lbl.add_theme_color_override("font_color", PopuhovoTheme.GOLD_ACCENT if active else PopuhovoTheme.INK_DARK)
			lbl.add_theme_color_override(
				"font_outline_color",
				Color(0.10, 0.04, 0.01, 0.90) if active else Color(1.0, 0.96, 0.86, 0.45)
			)
			lbl.add_theme_constant_override("outline_size", 1)


func _make_badge_pill(text: String, bg: Color, border: Color, text_col: Color, font_size: int = 11) -> PanelContainer:
	var pill := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 7
	sb.content_margin_right = 7
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	pill.add_theme_stylebox_override("panel", sb)

	var lbl := PopuhovoTheme.make_label(text, font_size, text_col, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_child(lbl)
	return pill


func _sync_layout() -> void:
	if _book == null:
		return
	var vp: Vector2 = get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var bsz: Vector2 = _book.size if _book.size.x > 0.0 else PANEL_SIZE
	var s: float = clampf(minf((vp.x - 24.0) / bsz.x, (vp.y - 24.0) / bsz.y), 0.45, 1.0)
	_book.pivot_offset = bsz * 0.5
	_book.scale = Vector2(s, s)


func _scroll_by(sc: ScrollContainer, delta_px: int, up_btn: Button, down_btn: Button, page_lbl: Label) -> void:
	if sc == null:
		return
	AudioSystem.play_ui_click()
	var vbar := sc.get_v_scroll_bar()
	var max_v: int = int(maxf(0.0, vbar.max_value - vbar.page)) if vbar != null else 0
	sc.scroll_vertical = clampi(sc.scroll_vertical + delta_px, 0, max_v)
	_sync_scroll_nav(sc, up_btn, down_btn, page_lbl)


func _sync_scroll_nav(sc: ScrollContainer, up_btn: Button, down_btn: Button, page_lbl: Label) -> void:
	if sc == null:
		return
	var vbar := sc.get_v_scroll_bar()
	var page_h: float = maxf(1.0, vbar.page) if vbar != null else 1.0
	var max_scroll: float = maxf(0.0, vbar.max_value - vbar.page) if vbar != null else 0.0
	var cur: float = float(sc.scroll_vertical)
	var total_pages: int = maxi(1, int(ceil(vbar.max_value / page_h))) if (vbar != null and max_scroll > 2.0) else 1
	var cur_page: int = 1
	if total_pages > 1 and max_scroll > 2.0:
		cur_page = clampi(int(round((cur / max_scroll) * float(total_pages - 1))) + 1, 1, total_pages)
	if page_lbl != null:
		page_lbl.text = "%d/%d" % [cur_page, total_pages]
	if up_btn != null:
		up_btn.disabled = (cur <= 1.0)
	if down_btn != null:
		down_btn.disabled = (cur >= max_scroll - 1.0)


func _get_villager_name(species_id: String) -> String:
	var pdef: Dictionary = DataRegistry.get_popushok(species_id)
	if not pdef.is_empty():
		var nkey: String = str(pdef.get("name_key", ""))
		if not nkey.is_empty():
			var loc_v: String = DataRegistry.loc(nkey)
			if not loc_v.is_empty() and loc_v != nkey:
				return loc_v
	return species_id


func _get_item_name(item_id: String) -> String:
	var idef: Dictionary = DataRegistry.get_item(item_id)
	if not idef.is_empty():
		var nkey: String = str(idef.get("name_key", ""))
		if not nkey.is_empty():
			var loc_v: String = DataRegistry.loc(nkey)
			if not loc_v.is_empty() and loc_v != nkey:
				return loc_v
	return item_id


func _get_item_icon(item_id: String) -> Texture2D:
	var idef: Dictionary = DataRegistry.get_item(item_id)
	var ipath: String = str(idef.get("icon", ""))
	if ipath.is_empty():
		ipath = "res://assets/original/icons/%s.png" % item_id
	if not ipath.is_empty() and ResourceLoader.exists(ipath):
		return load(ipath) as Texture2D
	return TEX_STAR_BERRY_GOLD
