class_name CauldronMixPanel
extends Control

## Cozy freeform Cauldron Experiment panel designed to embed cleanly inside JournalModal Tab 1.
## Toss 2-3 owned berries, herbs, forage, or dishes into the bubbling cauldron to discover
## signature experimental treats or craft exact official recipes.

signal brewed(result: Dictionary)

const MAX_SLOTS := 3
const FALLBACK_ICON_PATH := "res://assets/original/ui/icon_berry_pip_full.png"
const HEARTH_BG_TEX: Texture2D = preload("res://assets/original/ui/cauldron_hearth_bg.png")
const CAULDRON_POT_TEX: Texture2D = preload("res://assets/original/ui/cauldron_pot.png")

const EXPERIMENTAL_DISHES: Array[Dictionary] = [
	{
		"id": "fizzy_lemonade",
		"short": "Лимонад",
		"hint": "Подсказка: сладкие ягоды + прохладный дар (клюква, кокос, пыльца) или мята",
	},
	{
		"id": "dreamy_cupcake",
		"short": "Мятный кекс",
		"hint": "Подсказка: мята или лунный клевер + черника, горошек или морошка",
	},
	{
		"id": "fire_cookie",
		"short": "Пряник",
		"hint": "Подсказка: тёплый орешек, шишка или шиповник + сладкая ягода или пыльца",
	},
	{
		"id": "prickly_porridge",
		"short": "Колючая каша",
		"hint": "Подсказка: добавь колючку, крыжовник, пушицу, кокос или дождевик",
	},
]

const BERRY_TINT_IDS: Array[String] = [
	"strawberry", "raspberry", "currant", "blueberry", "cranberry",
	"lingonberry", "cloudberry", "twilight_berry", "southern_peach",
	"berry_jam", "berry_pie", "strawberry_cake", "otsi_berry_pie", "berry_pancakes",
]
const MINT_TINT_IDS: Array[String] = [
	"mint", "moon_clover", "clover", "pea", "gooseberry", "meadow_tea",
	"dreamy_cupcake", "tummy_broth",
]
const WARM_TINT_IDS: Array[String] = [
	"hazelnut", "cedar_cone", "rosehip", "golden_honeyberry", "fire_cookie",
	"warm_bun", "nut_berry_mix", "giant_prize_pumpkin",
]
const STARLIGHT_TINT_IDS: Array[String] = [
	"star_dust", "ice_crystal", "frost_cranberry", "ice_strawberry",
	"sweet_coconut_water", "glow_rain_shroom", "aurora_tea", "frost_cookie",
	"snow_icecream", "fizzy_lemonade",
]
const PRICKLY_TINT_IDS: Array[String] = [
	"thorn_bud", "bog_cotton", "bog_mushroom", "coconut_trepuhokos",
	"moss_bundle", "prickly_porridge",
]


class CauldronStageCanvas extends Control:
	var _clean_pot_tex: Texture2D = null
	var _clean_pot_checked: bool = false

	var broth_color: Color = Color("6bb5ad")
	var broth_highlight: Color = Color("b7ece4")
	var item_count: int = 0
	var has_starlight: bool = false
	var clock: float = 0.0
	var flash: float = 0.0
	var slot_icons: Array[Texture2D] = []

	func _init() -> void:
		custom_minimum_size = Vector2(280, 148)
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _get_pot_texture() -> Texture2D:
		if _clean_pot_checked:
			return _clean_pot_tex if _clean_pot_tex != null else CAULDRON_POT_TEX
		_clean_pot_checked = true
		if CAULDRON_POT_TEX == null:
			return null
		var src_img: Image = CAULDRON_POT_TEX.get_image()
		if src_img == null:
			_clean_pot_tex = CAULDRON_POT_TEX
			return _clean_pot_tex
		var img: Image = src_img.duplicate() as Image
		if img == null:
			_clean_pot_tex = CAULDRON_POT_TEX
			return _clean_pot_tex
		if img.is_compressed():
			img.decompress()
		if img.get_format() != Image.FORMAT_RGBA8:
			img.convert(Image.FORMAT_RGBA8)
		# Clear any stray chroma-key magenta pixels inside the two brass loop handle holes
		var iw: int = img.get_width()
		var ih: int = img.get_height()
		var y_min: int = maxi(0, 25)
		var y_max: int = mini(ih - 1, 33)
		for y in range(y_min, y_max + 1):
			for x in range(4, mini(iw, 12)):
				var c: Color = img.get_pixel(x, y)
				if c.a > 0.0 and c.r > 0.35 and c.b > 0.35 and c.g < minf(c.r, c.b) - 0.14:
					img.set_pixel(x, y, Color(0.0, 0.0, 0.0, 0.0))
			for x in range(maxi(0, iw - 12), mini(iw, iw - 4)):
				var c2: Color = img.get_pixel(x, y)
				if c2.a > 0.0 and c2.r > 0.35 and c2.b > 0.35 and c2.g < minf(c2.r, c2.b) - 0.14:
					img.set_pixel(x, y, Color(0.0, 0.0, 0.0, 0.0))
		_clean_pot_tex = ImageTexture.create_from_image(img)
		return _clean_pot_tex

	func _draw_ellipse_filled(center: Vector2, rx: float, ry: float, col: Color, segments: int = 28) -> void:
		if rx <= 0.25 or ry <= 0.25 or col.a <= 0.002:
			return
		var pts := PackedVector2Array()
		pts.resize(segments)
		for i in range(segments):
			var ang: float = TAU * float(i) / float(segments)
			pts[i] = Vector2(center.x + cos(ang) * rx, center.y + sin(ang) * ry)
		draw_colored_polygon(pts, col)

	func _draw_star_4pt(px: float, py: float, arm: float, col: Color, core_col: Color) -> void:
		var sx: float = floorf(px)
		var sy: float = floorf(py)
		var half: float = maxf(1.0, floorf(arm))
		draw_rect(Rect2(sx - 1.0, sy - half, 2.0, half * 2.0), col)
		draw_rect(Rect2(sx - half, sy - 1.0, half * 2.0, 2.0), col)
		draw_rect(Rect2(sx - 1.0, sy - 1.0, 2.0, 2.0), core_col)

	func _draw() -> void:
		var s: Vector2 = size
		if s.x <= 8.0 or s.y <= 8.0:
			return

		# 1. Cozy 16-bit apothecary stone hearth background (clean aspect-covered crop, zero distortion)
		var bg_sc: float = 1.0
		var src_x: float = 0.0
		var src_y: float = 0.0
		if HEARTH_BG_TEX != null:
			var bg_sz: Vector2 = HEARTH_BG_TEX.get_size()
			bg_sc = maxf(s.x / maxf(1.0, bg_sz.x), s.y / maxf(1.0, bg_sz.y))
			var src_w: float = s.x / bg_sc
			var src_h: float = s.y / bg_sc
			src_x = (bg_sz.x - src_w) * 0.5
			src_y = (bg_sz.y - src_h) * 0.56
			draw_texture_rect_region(HEARTH_BG_TEX, Rect2(Vector2.ZERO, s), Rect2(src_x, src_y, src_w, src_h))
		else:
			draw_rect(Rect2(Vector2.ZERO, s), Color("2c1b12"))

		var cx: float = floorf(s.x * 0.5)
		var hearth_floor_y: float = (163.0 - src_y) * bg_sc
		var logs_y: float = clampf((151.0 - src_y) * bg_sc, s.y * 0.72, s.y - 8.0)

		# Subtle warm breathing glow on the left wall brass lantern (if visible in frame)
		var lantern_x: float = (24.8 - src_x) * bg_sc
		var lantern_y: float = (70.0 - src_y) * bg_sc
		if lantern_x > 2.0 and lantern_x < s.x * 0.35 and lantern_y > 4.0 and lantern_y < s.y - 4.0:
			var lan_pulse: float = 0.78 + 0.22 * sin(clock * 5.2 + 0.8)
			_draw_ellipse_filled(Vector2(lantern_x, lantern_y), 14.0 * bg_sc, 16.0 * bg_sc, Color(1.0, 0.78, 0.32, 0.11 * lan_pulse), 20)

		# 2. Cauldron geometry inside the recessed stone hearth arch (exact 96:98 aspect ratio)
		var pot_tex: Texture2D = _get_pot_texture()
		var pot_aspect: float = 96.0 / 98.0
		if pot_tex != null:
			var pt_sz: Vector2 = pot_tex.get_size()
			if pt_sz.y > 0.0:
				pot_aspect = pt_sz.x / pt_sz.y

		var pot_h: float = floorf(s.y * 0.69)
		var pot_w: float = floorf(pot_h * pot_aspect)
		var pot_bottom: float = minf(s.y - 4.0, maxf(s.y * 0.85, hearth_floor_y))
		var pot_x: float = floorf(cx - pot_w * 0.5)
		var pot_y: float = floorf(pot_bottom - pot_h)

		# 3. Localized warm hearth ember flicker + grounded contact shadow beneath the cauldron feet
		var fire_pulse: float = 0.84 + 0.16 * sin(clock * 7.4) + 0.06 * sin(clock * 13.1)
		_draw_ellipse_filled(Vector2(cx, logs_y), pot_w * 0.38, pot_h * 0.115, Color(1.0, 0.42, 0.08, 0.17 * fire_pulse), 24)
		_draw_ellipse_filled(Vector2(cx, logs_y + 1.0), pot_w * 0.22, pot_h * 0.068, Color(1.0, 0.76, 0.24, 0.24 * fire_pulse), 20)

		# Tiny animated pixel flame licks tucked inside the firewood pile underneath the pot belly
		for fi in range(3):
			var ff: float = float(fi) - 1.0
			var fx: float = floorf(cx + ff * (pot_w * 0.11) + sin(clock * 6.5 + ff * 2.1) * 1.5)
			var fh: float = floorf(4.0 + 2.5 * sin(clock * 9.5 + ff * 2.3) + (1.5 if item_count >= 2 else 0.0))
			var fy_base: float = floorf(logs_y + 2.0)
			draw_rect(Rect2(fx - 2.0, fy_base - fh, 4.0, fh), Color(0.96, 0.40, 0.10, 0.72 * fire_pulse))
			draw_rect(Rect2(fx - 1.0, fy_base - maxf(2.0, fh - 2.0), 2.0, maxf(2.0, fh - 2.0)), Color(1.0, 0.84, 0.34, 0.85 * fire_pulse))

		# Grounded shadow where the 3 curved cast-iron feet rest on the hearth slab
		_draw_ellipse_filled(Vector2(cx, pot_bottom - 2.0), pot_w * 0.37, 4.0, Color(0.08, 0.04, 0.02, 0.32), 20)

		# 4-5 tiny rising pixel ember sparks drifting up from the glowing logs
		for ei in range(5):
			var fe: float = float(ei)
			var elife: float = fmod(clock * 0.58 + fe * 0.21, 1.0)
			var side: float = -1.0 if (ei % 2 == 0) else 1.0
			var ex: float = floorf(cx + side * (pot_w * (0.14 + fmod(fe * 0.07, 0.18))) + sin(clock * 3.1 + fe * 2.4) * 5.0)
			var ey: float = floorf(logs_y - elife * (pot_h * 0.48))
			var ea: float = sin(elife * PI) * 0.88
			var ecol: Color = Color(1.0, 0.78, 0.28, ea) if (ei % 2 == 0) else Color(1.0, 0.48, 0.14, ea)
			draw_rect(Rect2(ex, ey, 2.0, 2.0), ecol)

		# 4. Detailed 16-bit cast-iron fairytale cauldron
		if pot_tex != null:
			draw_texture_rect(pot_tex, Rect2(pot_x, pot_y, pot_w, pot_h), false)

		# 5. Animated glowing magical broth tucked 100% INSIDE the open oval iron mouth
		# Measured exact inner opening of cauldron_pot.png (96x98): cx=0.495, cy=0.197, rx=0.292, ry=0.063
		var mouth_cx: float = pot_x + pot_w * 0.495
		var mouth_cy: float = pot_y + pot_h * 0.197
		var mouth_rx: float = pot_w * 0.292
		var mouth_ry: float = pot_h * 0.063

		# Subtle localized broth luminescence hugging only the rim area
		var rim_glow_a: float = (0.09 if item_count == 0 else (0.14 if item_count == 1 else 0.19)) + 0.035 * sin(clock * 3.6)
		_draw_ellipse_filled(Vector2(mouth_cx, mouth_cy - 1.5), mouth_rx * 1.18, mouth_ry * 2.15, Color(broth_color.r, broth_color.g, broth_color.b, rim_glow_a), 26)

		# Layered 3D liquid surface inside the dark iron rim
		var deep_broth: Color = broth_color.darkened(0.30)
		deep_broth.a = 0.96
		var mid_broth: Color = Color(broth_color.r, broth_color.g, broth_color.b, 0.98)
		var core_broth: Color = broth_color.lerp(broth_highlight, 0.50)
		core_broth.a = 0.88
		_draw_ellipse_filled(Vector2(mouth_cx, mouth_cy), mouth_rx, mouth_ry, deep_broth, 28)
		_draw_ellipse_filled(Vector2(mouth_cx, mouth_cy), mouth_rx * 0.90, mouth_ry * 0.85, mid_broth, 28)
		var simmer_pulse: float = 0.65 + 0.05 * sin(clock * 3.8)
		_draw_ellipse_filled(Vector2(mouth_cx + sin(clock * 2.1) * 1.4, mouth_cy), mouth_rx * simmer_pulse, mouth_ry * 0.58, core_broth, 24)

		# Swaying shimmering liquid specular ripples (strictly inside broth bounds)
		var wave_dx: float = sin(clock * 3.4) * (mouth_rx * 0.16)
		_draw_ellipse_filled(
			Vector2(mouth_cx - mouth_rx * 0.20 + wave_dx, mouth_cy - mouth_ry * 0.10),
			mouth_rx * 0.30,
			mouth_ry * 0.26,
			Color(broth_highlight.r, broth_highlight.g, broth_highlight.b, 0.72),
			18
		)
		_draw_ellipse_filled(
			Vector2(mouth_cx + mouth_rx * 0.24 - wave_dx * 0.7, mouth_cy + mouth_ry * 0.12),
			mouth_rx * 0.18,
			mouth_ry * 0.18,
			Color(1.0, 0.99, 0.95, 0.48),
			14
		)

		# Gentle popping simmer rings right on the broth surface
		for rbi in range(3):
			var fr: float = float(rbi)
			var rlife: float = fmod(clock * (0.65 + float(item_count) * 0.18) + fr * 0.37, 1.0)
			var rbx: float = mouth_cx + (fr - 1.0) * (mouth_rx * 0.44) + sin(fr * 2.7) * 2.0
			var rby: float = mouth_cy + cos(fr * 3.1) * (mouth_ry * 0.28)
			var rrad: float = 1.4 + rlife * 2.8
			var ralpha: float = sin(rlife * PI) * 0.75
			draw_arc(Vector2(rbx, rby), rrad, 0.0, TAU, 12, Color(broth_highlight.r, broth_highlight.g, broth_highlight.b, ralpha), 1.0)

		# 6. Delicate warm curling steam wisps rising gently into the stone arch
		for si in range(4):
			var fs: float = float(si)
			var sl: float = fmod(clock * 0.38 + fs * 0.25, 1.0)
			var sx: float = mouth_cx + (fs - 1.5) * (mouth_rx * 0.36) + sin(clock * 2.0 + fs * 2.1) * 5.0
			var sy: float = (mouth_cy - 5.0) - sl * (s.y * 0.30)
			var sa: float = sin(sl * PI) * (0.14 + float(item_count) * 0.02)
			var wisp_col: Color = Color(1.0, 0.97, 0.91).lerp(broth_highlight, 0.22)
			wisp_col.a = sa
			_draw_ellipse_filled(Vector2(sx, sy), 5.0 + sl * 6.0, 3.5 + sl * 4.0, wisp_col, 14)

		# 7. Crisp animated rising pixel bubbles
		var bubble_cnt: int = 5 + item_count * 2
		var speed_mul: float = 1.0 + float(item_count) * 0.32
		for bi in range(bubble_cnt):
			var fb: float = float(bi)
			var life: float = fmod(clock * (0.68 * speed_mul) + fb * 0.29, 1.0)
			var spread_x: float = sin(fb * 2.45 + clock * 1.75) * (mouth_rx * 0.68 * (1.0 - life * 0.25))
			var bx: float = floorf(mouth_cx + spread_x)
			var by: float = floorf((mouth_cy - 2.0) - life * (24.0 + float(item_count) * 6.0))
			var bsz: float = 4.0 if (bi % 3 == 0 and life < 0.72) else 3.0
			var ba: float = sin(life * PI) * 0.92
			draw_rect(Rect2(bx - floorf(bsz * 0.5), by - floorf(bsz * 0.5), bsz, bsz), Color(broth_color.r, broth_color.g, broth_color.b, ba * 0.90))
			draw_rect(Rect2(bx - floorf(bsz * 0.5) + 1.0, by - floorf(bsz * 0.5) + 1.0, maxf(1.0, bsz - 2.0), maxf(1.0, bsz - 2.0)), Color(broth_highlight.r, broth_highlight.g, broth_highlight.b, ba))
			draw_rect(Rect2(bx - floorf(bsz * 0.5), by - floorf(bsz * 0.5), 1.0, 1.0), Color(1.0, 0.99, 0.96, ba))

		# 8. Softly hovering 22x22 orbiting ingredient icons above the cauldron rim
		if not slot_icons.is_empty():
			var icon_cnt: int = slot_icons.size()
			var base_iy: float = maxf(16.0, mouth_cy - 29.0)
			for idx in range(icon_cnt):
				var tex: Texture2D = slot_icons[idx]
				if tex == null:
					continue
				var spread: float = float(idx) - float(icon_cnt - 1) * 0.5
				var ix: float = mouth_cx + spread * 30.0 + cos(clock * 1.8 + float(idx) * 2.1) * 1.8
				var iy: float = base_iy + sin(clock * 2.8 + float(idx) * 1.9) * 2.6
				# Soft dark-warm backing + luminous broth aura so 22x22 jewel icons pop over stone bricks
				draw_circle(Vector2(ix, iy + 1.0), 13.5, Color(0.10, 0.06, 0.04, 0.34))
				draw_circle(Vector2(ix, iy), 12.5, Color(broth_highlight.r, broth_highlight.g, broth_highlight.b, 0.25))
				draw_arc(Vector2(ix, iy), 12.5, 0.0, TAU, 20, Color(1.0, 0.94, 0.74, 0.34), 1.0)
				draw_texture_rect(tex, Rect2(floorf(ix - 11.0), floorf(iy - 11.0), 22.0, 22.0), false)

		# 9. Twinkling 4-point pixel star sparkles when 2-3 ingredients or starlight is inside
		if item_count >= 2 or has_starlight:
			var sp_cnt: int = 9 if has_starlight else 6
			for ki in range(sp_cnt):
				var fk: float = float(ki)
				var sp_a: float = 0.28 + 0.70 * (0.5 + 0.5 * sin(clock * 4.8 + fk * 1.65))
				var sp_x: float = mouth_cx + cos(clock * 1.2 + fk * 1.45) * (mouth_rx * 1.08 + fmod(fk * 5.0, 14.0))
				var sp_y: float = maxf(8.0, mouth_cy - 6.0 - fmod(clock * 11.0 + fk * 8.5, 38.0))
				var sp_c: Color = Color(0.58, 0.96, 1.0, sp_a) if has_starlight else Color(1.0, 0.90, 0.44, sp_a)
				var arm: float = 3.0 if (ki % 2 == 0) else 2.0
				_draw_star_4pt(sp_x, sp_y, arm, sp_c, Color(1.0, 0.99, 0.94, sp_a))

		# 10. Crisp celebratory golden starburst flash right after brewing!
		if flash > 0.0:
			var fa: float = clampf(flash / 1.5, 0.0, 1.0)
			var burst_center := Vector2(mouth_cx, mouth_cy - 6.0)
			var ring_r: float = 16.0 + (1.0 - fa) * 52.0
			draw_arc(burst_center, ring_r, 0.0, TAU, 32, Color(1.0, 0.90, 0.42, fa * 0.65), 2.0)
			_draw_ellipse_filled(burst_center, 38.0 * (0.75 + 0.35 * fa), 22.0 * (0.75 + 0.35 * fa), Color(1.0, 0.95, 0.66, fa * 0.34), 24)
			for si in range(10):
				var ang: float = float(si) * (TAU / 10.0) + (1.0 - fa) * 1.6
				var dist: float = 14.0 + (1.0 - fa) * 56.0
				var px: float = burst_center.x + cos(ang) * dist
				var py: float = burst_center.y + sin(ang) * dist * 0.62
				var star_c := Color(1.0, 0.92, 0.42, fa)
				_draw_star_4pt(px, py, 4.0 if (si % 2 == 0) else 3.0, star_c, Color(1.0, 0.99, 0.92, fa))
			for mi in range(8):
				var mang: float = float(mi) * (TAU / 8.0) + 0.35 - (1.0 - fa) * 1.1
				var mdist: float = 8.0 + (1.0 - fa) * 44.0
				var mx: float = floorf(burst_center.x + cos(mang) * mdist)
				var my: float = floorf(burst_center.y + sin(mang) * mdist * 0.58)
				draw_rect(Rect2(mx, my, 2.0, 2.0), Color(1.0, 0.97, 0.72, fa * 0.92))

		# 11. Subtle inner beveled shadow & antique brass hairline framing the hearth vignette
		draw_rect(Rect2(0.0, 0.0, s.x, s.y), Color(0.08, 0.04, 0.02, 0.70), false, 2.0)
		draw_rect(Rect2(1.5, 1.5, s.x - 3.0, s.y - 3.0), Color(0.76, 0.56, 0.28, 0.36), false, 1.0)


var _selected_items: Array[String] = []
var _last_result: Dictionary = {}
var _ui_built: bool = false
var _clock: float = 0.0
var _flash_timer: float = 0.0

var _discovery_counter_lbl: Label
var _cauldron_canvas: CauldronStageCanvas
var _slot_views: Array[Dictionary] = []
var _brew_btn: Button
var _clear_btn: Button
var _result_card: PanelContainer
var _result_icon_wrap: PanelContainer
var _result_icon: TextureRect
var _result_title_lbl: Label
var _result_effect_lbl: Label
var _discovery_badges: Array[Dictionary] = []

var _basket_status_lbl: Label
var _basket_nav_row: HBoxContainer
var _basket_scroll_up_btn: Button
var _basket_scroll_down_btn: Button
var _basket_page_lbl: Label
var _basket_scroll: ScrollContainer
var _basket_grid: GridContainer
var _empty_hint_panel: PanelContainer
var _empty_hint_lbl: Label
var _pending_basket_scroll: int = -1


func _init() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL


func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_build_ui()
	EventBus.item_collected.connect(_on_inventory_changed_2)
	EventBus.item_eaten.connect(_on_inventory_changed_1)
	EventBus.item_crafted.connect(_on_inventory_changed_4)
	refresh()


func _on_inventory_changed_1(_item_id: String) -> void:
	if is_visible_in_tree():
		refresh()


func _on_inventory_changed_2(_item_id: String, _amount: int) -> void:
	if is_visible_in_tree():
		refresh()


func _on_inventory_changed_4(_rid: String, _item_id: String, _amount: int, _first: bool) -> void:
	if is_visible_in_tree():
		refresh()


func _build_ui() -> void:
	if _ui_built:
		return
	_ui_built = true

	var root_vbox := VBoxContainer.new()
	root_vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 4)
	add_child(root_vbox)

	# Top Title + Experimental Discovery Counter Strip
	var hdr_bar := PanelContainer.new()
	hdr_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var hdr_sb := StyleBoxFlat.new()
	hdr_sb.bg_color = Color(0.972, 0.938, 0.862, 0.98)
	hdr_sb.border_color = Color("b68a50")
	hdr_sb.set_border_width_all(2)
	hdr_sb.set_corner_radius_all(8)
	hdr_sb.content_margin_left = 12
	hdr_sb.content_margin_right = 12
	hdr_sb.content_margin_top = 2
	hdr_sb.content_margin_bottom = 2
	hdr_bar.add_theme_stylebox_override("panel", hdr_sb)
	root_vbox.add_child(hdr_bar)

	var hdr_row := HBoxContainer.new()
	hdr_row.add_theme_constant_override("separation", 10)
	hdr_bar.add_child(hdr_row)

	var title_lbl := PopuhovoTheme.make_label(
		"✦ Волшебный котёл · Свободные эксперименты",
		15,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_row.add_child(title_lbl)

	var disc_pill := PanelContainer.new()
	var dp_sb := StyleBoxFlat.new()
	dp_sb.bg_color = Color(0.995, 0.945, 0.775, 1.0)
	dp_sb.border_color = Color("c58b2c")
	dp_sb.set_border_width_all(1)
	dp_sb.set_corner_radius_all(11)
	dp_sb.content_margin_left = 10
	dp_sb.content_margin_right = 10
	dp_sb.content_margin_top = 2
	dp_sb.content_margin_bottom = 2
	disc_pill.add_theme_stylebox_override("panel", dp_sb)
	hdr_row.add_child(disc_pill)

	_discovery_counter_lbl = PopuhovoTheme.make_label(
		"Открыто новинок: 0 / 4",
		13,
		Color("663c0a"),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	disc_pill.add_child(_discovery_counter_lbl)

	# Two Balanced Columns: Left = Cauldron Hearth Stage, Right = Ingredient Basket
	var columns := HBoxContainer.new()
	columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 10)
	root_vbox.add_child(columns)

	# ── LEFT COLUMN: Cauldron Stage ──
	var left_card := PanelContainer.new()
	left_card.custom_minimum_size = Vector2(442, 0)
	left_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_card.size_flags_stretch_ratio = 0.96
	left_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_card.add_theme_stylebox_override("panel", _make_parchment_card_style(Color(0.980, 0.952, 0.890, 0.99), Color("b88d56")))
	columns.add_child(left_card)

	var left_vbox := VBoxContainer.new()
	left_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_vbox.add_theme_constant_override("separation", 3)
	left_card.add_child(left_vbox)

	# Dark-Walnut Beveled Frame housing the 16-bit Alchemy Hearth Showcase (capped to ~422x204 matching 2.087 AR!)
	var canvas_frame := PanelContainer.new()
	canvas_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	canvas_frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	canvas_frame.custom_minimum_size = Vector2(280, 204)
	var cf_sb := StyleBoxFlat.new()
	cf_sb.bg_color = Color("23140c")
	cf_sb.border_color = Color("6b4222")
	cf_sb.border_width_left = 3
	cf_sb.border_width_right = 3
	cf_sb.border_width_top = 3
	cf_sb.border_width_bottom = 4
	cf_sb.set_corner_radius_all(8)
	cf_sb.shadow_color = Color(0.18, 0.09, 0.03, 0.26)
	cf_sb.shadow_size = 2
	cf_sb.content_margin_left = 2
	cf_sb.content_margin_right = 2
	cf_sb.content_margin_top = 2
	cf_sb.content_margin_bottom = 2
	canvas_frame.add_theme_stylebox_override("panel", cf_sb)
	left_vbox.add_child(canvas_frame)

	_cauldron_canvas = CauldronStageCanvas.new()
	_cauldron_canvas.custom_minimum_size = Vector2(276, 200)
	_cauldron_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cauldron_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	canvas_frame.add_child(_cauldron_canvas)

	# 3 Cozy Cauldron Ingredient Slots ([ + Слот 1 ] [ + Слот 2 ] [ + Слот 3 ])
	var slots_row := HBoxContainer.new()
	slots_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slots_row.add_theme_constant_override("separation", 6)
	left_vbox.add_child(slots_row)

	_slot_views.clear()
	for slot_idx in range(MAX_SLOTS):
		var slot_btn := Button.new()
		slot_btn.text = ""
		slot_btn.custom_minimum_size = Vector2(0, 52)
		slot_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slot_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		slot_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		slot_btn.focus_mode = Control.FOCUS_NONE
		var captured_idx: int = slot_idx
		slot_btn.pressed.connect(func() -> void: _on_slot_clicked(captured_idx))
		slots_row.add_child(slot_btn)

		var mc := MarginContainer.new()
		mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mc.add_theme_constant_override("margin_left", 5)
		mc.add_theme_constant_override("margin_right", 5)
		mc.add_theme_constant_override("margin_top", 2)
		mc.add_theme_constant_override("margin_bottom", 2)
		slot_btn.add_child(mc)

		var sv := VBoxContainer.new()
		sv.alignment = BoxContainer.ALIGNMENT_CENTER
		sv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sv.add_theme_constant_override("separation", 1)
		mc.add_child(sv)

		# Recessed jewel medallion inside each cauldron slot (holds '+' when empty or 24x24 icon when filled)
		var slot_medallion := PanelContainer.new()
		slot_medallion.custom_minimum_size = Vector2(28, 28)
		slot_medallion.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		slot_medallion.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slot_medallion.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sv.add_child(slot_medallion)

		var med_center := CenterContainer.new()
		med_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_medallion.add_child(med_center)

		var plus_lbl := PopuhovoTheme.make_label("+", 16, Color("9a774b"), HORIZONTAL_ALIGNMENT_CENTER, true)
		plus_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		med_center.add_child(plus_lbl)

		var ico := TextureRect.new()
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.custom_minimum_size = Vector2(24, 24)
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ico.visible = false
		med_center.add_child(ico)

		var name_lbl := PopuhovoTheme.make_label("Ячейка %d" % (slot_idx + 1), 11, Color("7e603d"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_lbl.clip_text = true
		name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sv.add_child(name_lbl)

		# Neat top-right remove badge shown only when slot is filled
		var rem_overlay := MarginContainer.new()
		rem_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		rem_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rem_overlay.add_theme_constant_override("margin_top", 3)
		rem_overlay.add_theme_constant_override("margin_right", 4)
		slot_btn.add_child(rem_overlay)

		var rem_row := HBoxContainer.new()
		rem_row.alignment = BoxContainer.ALIGNMENT_END
		rem_row.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		rem_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rem_overlay.add_child(rem_row)

		var rem_pill := PanelContainer.new()
		rem_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rem_pill.visible = false
		var rp_sb := StyleBoxFlat.new()
		rp_sb.bg_color = Color(0.96, 0.87, 0.72, 0.94)
		rp_sb.border_color = Color("c58c44")
		rp_sb.set_border_width_all(1)
		rp_sb.set_corner_radius_all(6)
		rp_sb.content_margin_left = 4
		rp_sb.content_margin_right = 4
		rp_sb.content_margin_top = 0
		rp_sb.content_margin_bottom = 0
		rem_pill.add_theme_stylebox_override("panel", rp_sb)
		rem_row.add_child(rem_pill)

		var rem_tag := PopuhovoTheme.make_label("✕", 10, Color("8e3d24"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
		rem_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rem_pill.add_child(rem_tag)

		_slot_views.append({
			"btn": slot_btn,
			"medallion": slot_medallion,
			"plus_lbl": plus_lbl,
			"ico": ico,
			"rem_pill": rem_pill,
			"name_lbl": name_lbl,
		})

	# Action Row: Polished PopuhovoTheme Scroll Brew Button + Clear Button
	var act_row := HBoxContainer.new()
	act_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	act_row.add_theme_constant_override("separation", 8)
	left_vbox.add_child(act_row)

	_brew_btn = _make_golden_scroll_button("✦ Сварить (2–3 шт.)", Vector2(210, 34))
	_brew_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_brew_btn.pressed.connect(func() -> void: brew_current())
	act_row.add_child(_brew_btn)

	_clear_btn = _make_secondary_action_button("Очистить", Vector2(106, 34))
	_clear_btn.pressed.connect(_on_clear_pressed)
	act_row.add_child(_clear_btn)

	# Compact Storybook Result Banner
	_result_card = PanelContainer.new()
	_result_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_result_card.custom_minimum_size = Vector2(0, 38)
	_result_card.add_theme_stylebox_override("panel", _make_result_card_style(false, 0.0))
	left_vbox.add_child(_result_card)

	var res_hbox := HBoxContainer.new()
	res_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	res_hbox.add_theme_constant_override("separation", 8)
	_result_card.add_child(res_hbox)

	_result_icon_wrap = PanelContainer.new()
	_result_icon_wrap.custom_minimum_size = Vector2(32, 32)
	_result_icon_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_result_icon_wrap.visible = false
	_result_icon_wrap.add_theme_stylebox_override("panel", _make_medallion_style(true))
	res_hbox.add_child(_result_icon_wrap)

	var res_ico_center := CenterContainer.new()
	_result_icon_wrap.add_child(res_ico_center)

	_result_icon = TextureRect.new()
	_result_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_result_icon.custom_minimum_size = Vector2(26, 26)
	_result_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_result_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	res_ico_center.add_child(_result_icon)

	var res_txt_col := VBoxContainer.new()
	res_txt_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	res_txt_col.add_theme_constant_override("separation", 1)
	res_hbox.add_child(res_txt_col)

	_result_title_lbl = PopuhovoTheme.make_label(
		"Брось 2–3 дара в котёл и свари новое угощение!",
		12,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_result_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	res_txt_col.add_child(_result_title_lbl)

	_result_effect_lbl = PopuhovoTheme.make_label(
		"Точные рецепты тоже работают прямо в котле.",
		11,
		Color("6a5036"),
		HORIZONTAL_ALIGNMENT_LEFT
	)
	_result_effect_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	res_txt_col.add_child(_result_effect_lbl)

	# Discovery Shelf: 4 Signature Experimental Dishes (24x24 icons + parchment/gold framing)
	var disc_row := HBoxContainer.new()
	disc_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	disc_row.add_theme_constant_override("separation", 6)
	left_vbox.add_child(disc_row)

	_discovery_badges.clear()
	for spec: Dictionary in EXPERIMENTAL_DISHES:
		var badge := PanelContainer.new()
		badge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		badge.custom_minimum_size = Vector2(0, 48)
		disc_row.add_child(badge)

		var bv := VBoxContainer.new()
		bv.alignment = BoxContainer.ALIGNMENT_CENTER
		bv.add_theme_constant_override("separation", 1)
		badge.add_child(bv)

		var b_ico := TextureRect.new()
		b_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		b_ico.custom_minimum_size = Vector2(24, 24)
		b_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		b_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		b_ico.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		bv.add_child(b_ico)

		var b_lbl := PopuhovoTheme.make_label("???", 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		b_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b_lbl.clip_text = true
		b_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		bv.add_child(b_lbl)

		_discovery_badges.append({
			"id": str(spec.get("id", "")),
			"short": str(spec.get("short", "")),
			"hint": str(spec.get("hint", "")),
			"panel": badge,
			"ico": b_ico,
			"lbl": b_lbl,
		})

	# ── RIGHT COLUMN: Scrollable Ingredient Basket ──
	var right_card := PanelContainer.new()
	right_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_card.size_flags_stretch_ratio = 1.08
	right_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_card.add_theme_stylebox_override("panel", _make_parchment_card_style(Color(0.984, 0.958, 0.900, 0.99), Color("be9b68")))
	columns.add_child(right_card)

	var right_vbox := VBoxContainer.new()
	right_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_vbox.add_theme_constant_override("separation", 6)
	right_card.add_child(right_vbox)

	var b_hdr := HBoxContainer.new()
	b_hdr.add_theme_constant_override("separation", 6)
	right_vbox.add_child(b_hdr)

	var b_title := PopuhovoTheme.make_label("◆ Корзинка ингредиентов", 14, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	b_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b_title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b_title.clip_text = true
	b_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b_hdr.add_child(b_title)

	_basket_status_lbl = PopuhovoTheme.make_label("В котле: 0 / 3", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_basket_status_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b_hdr.add_child(_basket_status_lbl)

	_basket_nav_row = HBoxContainer.new()
	_basket_nav_row.add_theme_constant_override("separation", 4)
	_basket_nav_row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b_hdr.add_child(_basket_nav_row)

	_basket_scroll_up_btn = PopuhovoTheme.make_arrow_button("▲", "Прокрутить корзинку вверх", Vector2(32, 30))
	_basket_scroll_up_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_basket_scroll_up_btn.pressed.connect(func() -> void: _scroll_basket_by(-1))
	_basket_nav_row.add_child(_basket_scroll_up_btn)

	_basket_page_lbl = PopuhovoTheme.make_label("1/1", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_basket_page_lbl.custom_minimum_size = Vector2(34, 0)
	_basket_page_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_basket_nav_row.add_child(_basket_page_lbl)

	_basket_scroll_down_btn = PopuhovoTheme.make_arrow_button("▼", "Прокрутить корзинку вниз", Vector2(32, 30))
	_basket_scroll_down_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_basket_scroll_down_btn.pressed.connect(func() -> void: _scroll_basket_by(1))
	_basket_nav_row.add_child(_basket_scroll_down_btn)

	# Friendly centered hint (shown when basket has < 2 ingredients or all are in cauldron)
	_empty_hint_panel = PanelContainer.new()
	_empty_hint_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_empty_hint_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_empty_hint_panel.visible = false
	var eh_sb := StyleBoxFlat.new()
	eh_sb.bg_color = Color(0.948, 0.906, 0.824, 0.92)
	eh_sb.border_color = Color("c4a678")
	eh_sb.set_border_width_all(1)
	eh_sb.set_corner_radius_all(8)
	eh_sb.content_margin_left = 18
	eh_sb.content_margin_right = 18
	eh_sb.content_margin_top = 18
	eh_sb.content_margin_bottom = 18
	_empty_hint_panel.add_theme_stylebox_override("panel", eh_sb)
	right_vbox.add_child(_empty_hint_panel)

	var eh_center := CenterContainer.new()
	eh_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	eh_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_empty_hint_panel.add_child(eh_center)

	_empty_hint_lbl = PopuhovoTheme.make_label(
		"«Собери хотя бы 2 любых ягодки, травки или орешка в деревне, чтобы начать опыты!»",
		14,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	_empty_hint_lbl.custom_minimum_size = Vector2(320, 0)
	_empty_hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	eh_center.add_child(_empty_hint_lbl)

	# Scrollable 3-column ingredient grid
	_basket_scroll = ScrollContainer.new()
	_basket_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_basket_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_basket_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_vbox.add_child(_basket_scroll)

	_basket_grid = GridContainer.new()
	_basket_grid.columns = 3
	_basket_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_basket_grid.add_theme_constant_override("h_separation", 8)
	_basket_grid.add_theme_constant_override("v_separation", 8)
	PopuhovoTheme.add_scroll_child(_basket_scroll, _basket_grid, 10)
	_basket_scroll.gui_input.connect(_on_basket_scroll_gui_input)
	_basket_scroll.sort_children.connect(_on_basket_scroll_sorted)
	_basket_scroll.resized.connect(_update_basket_scroll_controls)
	var basket_vbar: VScrollBar = _basket_scroll.get_v_scroll_bar()
	if basket_vbar != null:
		basket_vbar.value_changed.connect(func(_v: float) -> void: _update_basket_scroll_controls())
		basket_vbar.changed.connect(_update_basket_scroll_controls)


func refresh() -> void:
	if not _ui_built:
		return
	_prune_selected_to_inventory()
	_refresh_visuals()


func select_ingredients_for_test(ids: Array[String]) -> void:
	_selected_items.clear()
	for iid in ids:
		if _selected_items.size() >= MAX_SLOTS:
			break
		if not iid.is_empty():
			_selected_items.append(iid)
	if _ui_built:
		_refresh_visuals()


func brew_current() -> Dictionary:
	var res: Dictionary = FluffSystem.brew_cauldron(_selected_items)
	if bool(res.get("ok", false)):
		AudioSystem.play_bubble_pop()
		AudioSystem.play_celebrate_chord()
		_last_result = res.duplicate(true)
		_flash_timer = 1.6
		_selected_items.clear()
		if _ui_built:
			refresh()
		brewed.emit(res)
	else:
		AudioSystem.play_ui_click()
	return res


func _prune_selected_to_inventory() -> void:
	var kept: Array[String] = []
	var used: Dictionary = {}
	for iid in _selected_items:
		var owned: int = FluffSystem.get_item_count(iid)
		var already: int = int(used.get(iid, 0))
		if already < owned and kept.size() < MAX_SLOTS:
			kept.append(iid)
			used[iid] = already + 1
	_selected_items = kept


func _on_add_ingredient(item_id: String) -> void:
	if _selected_items.size() >= MAX_SLOTS:
		return
	var selected_of_id: int = _count_selected(item_id)
	if FluffSystem.get_item_count(item_id) - selected_of_id <= 0:
		return
	AudioSystem.play_ui_click()
	_selected_items.append(item_id)
	_refresh_visuals()


func _on_slot_clicked(slot_idx: int) -> void:
	if slot_idx < 0 or slot_idx >= _selected_items.size():
		return
	AudioSystem.play_ui_click()
	_selected_items.remove_at(slot_idx)
	_refresh_visuals()


func _on_clear_pressed() -> void:
	if _selected_items.is_empty():
		return
	AudioSystem.play_ui_click()
	_selected_items.clear()
	_refresh_visuals()


func _count_selected(item_id: String) -> int:
	var c: int = 0
	for s in _selected_items:
		if s == item_id:
			c += 1
	return c


func _is_cauldron_ingredient(item_id: String) -> bool:
	var def: Dictionary = DataRegistry.get_item(item_id)
	if def.is_empty():
		return true
	var cat: String = str(def.get("category", "berry"))
	return cat in ["berry", "forage", "dish"]


func _load_item_texture(item_id: String) -> Texture2D:
	var def: Dictionary = DataRegistry.get_item(item_id)
	var ipath: String = str(def.get("icon", ""))
	if not ipath.is_empty() and ResourceLoader.exists(ipath):
		return load(ipath) as Texture2D
	if ResourceLoader.exists(FALLBACK_ICON_PATH):
		return load(FALLBACK_ICON_PATH) as Texture2D
	return null


func _refresh_visuals() -> void:
	_refresh_discovery_shelf()
	_refresh_slots()
	_refresh_cauldron_colors()
	_refresh_action_buttons()
	_refresh_result_banner()
	_refresh_basket_grid()


func _refresh_discovery_shelf() -> void:
	var disc_count: int = 0
	for spec: Dictionary in EXPERIMENTAL_DISHES:
		var did: String = str(spec.get("id", ""))
		if FluffSystem.discovered_cauldron_combos.has(did):
			disc_count += 1
	if _discovery_counter_lbl != null:
		_discovery_counter_lbl.text = "Открыто новинок: %d / %d" % [disc_count, EXPERIMENTAL_DISHES.size()]

	for entry: Dictionary in _discovery_badges:
		var did: String = str(entry.get("id", ""))
		var short_name: String = str(entry.get("short", did))
		var hint_str: String = str(entry.get("hint", ""))
		var panel: PanelContainer = entry["panel"] as PanelContainer
		var ico: TextureRect = entry["ico"] as TextureRect
		var lbl: Label = entry["lbl"] as Label
		var discovered: bool = FluffSystem.discovered_cauldron_combos.has(did)

		var def: Dictionary = DataRegistry.get_item(did)
		var full_name: String = DataRegistry.loc(str(def.get("name_key", did)))
		ico.texture = _load_item_texture(did)

		var sb := StyleBoxFlat.new()
		sb.set_corner_radius_all(8)
		sb.content_margin_left = 4
		sb.content_margin_right = 4
		sb.content_margin_top = 4
		sb.content_margin_bottom = 3
		if discovered:
			sb.bg_color = Color(1.0, 0.968, 0.848, 1.0)
			sb.border_color = Color("d59426")
			sb.set_border_width_all(2)
			sb.shadow_color = Color(0.84, 0.60, 0.16, 0.22)
			sb.shadow_size = 2
			ico.modulate = Color(1.0, 1.0, 1.0, 1.0)
			lbl.text = short_name
			lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
			panel.tooltip_text = "%s\n%s" % [full_name, _format_dish_effects(did, def)]
		else:
			sb.bg_color = Color(0.918, 0.872, 0.782, 0.96)
			sb.border_color = Color("bfa074")
			sb.set_border_width_all(1)
			ico.modulate = Color(0.24, 0.15, 0.08, 0.56)
			lbl.text = "???"
			lbl.add_theme_color_override("font_color", Color("7a5b3b"))
			panel.tooltip_text = "Неоткрытое блюдо котла\n%s" % hint_str
		panel.add_theme_stylebox_override("panel", sb)


func _refresh_slots() -> void:
	for i in range(MAX_SLOTS):
		if i >= _slot_views.size():
			break
		var view: Dictionary = _slot_views[i]
		var btn: Button = view["btn"] as Button
		var medallion: PanelContainer = view["medallion"] as PanelContainer
		var plus_lbl: Label = view["plus_lbl"] as Label
		var ico: TextureRect = view["ico"] as TextureRect
		var rem_pill: PanelContainer = view["rem_pill"] as PanelContainer
		var name_lbl: Label = view["name_lbl"] as Label

		var filled: bool = i < _selected_items.size()
		btn.add_theme_stylebox_override("normal", _make_slot_btn_style(filled, false))
		btn.add_theme_stylebox_override("hover", _make_slot_btn_style(filled, true))
		btn.add_theme_stylebox_override("pressed", _make_slot_btn_style(filled, true))
		btn.add_theme_stylebox_override("disabled", _make_slot_btn_style(false, false))
		medallion.add_theme_stylebox_override("panel", _make_slot_medallion_style(filled))

		if filled:
			var iid: String = _selected_items[i]
			var def: Dictionary = DataRegistry.get_item(iid)
			var iname: String = DataRegistry.loc(str(def.get("name_key", iid)))
			plus_lbl.visible = false
			ico.visible = true
			rem_pill.visible = true
			ico.texture = _load_item_texture(iid)
			name_lbl.text = iname
			name_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
			btn.tooltip_text = "%s — нажми, чтобы убрать из котла" % iname
		else:
			plus_lbl.visible = true
			ico.visible = false
			rem_pill.visible = false
			name_lbl.text = "Ячейка %d" % (i + 1)
			name_lbl.add_theme_color_override("font_color", Color("7e603d"))
			btn.tooltip_text = "Выбери ингредиент из корзинки справа"


func _refresh_cauldron_colors() -> void:
	if _cauldron_canvas == null:
		return
	var icons: Array[Texture2D] = []
	var has_star: bool = false
	var r_sum: float = 0.0
	var g_sum: float = 0.0
	var b_sum: float = 0.0
	var w_sum: float = 0.0

	for iid in _selected_items:
		var tex: Texture2D = _load_item_texture(iid)
		if tex != null:
			icons.append(tex)
		var tint: Color = Color("c9629c")
		if STARLIGHT_TINT_IDS.has(iid):
			tint = Color("3ad9ef")
			has_star = true
		elif MINT_TINT_IDS.has(iid):
			tint = Color("34c478")
		elif WARM_TINT_IDS.has(iid):
			tint = Color("f29a2c")
		elif PRICKLY_TINT_IDS.has(iid):
			tint = Color("9958e0")
		elif BERRY_TINT_IDS.has(iid):
			tint = Color("d84e8c")
		r_sum += tint.r
		g_sum += tint.g
		b_sum += tint.b
		w_sum += 1.0

	if w_sum <= 0.0:
		_cauldron_canvas.broth_color = Color("6bb5ad")
		_cauldron_canvas.broth_highlight = Color("b7ece4")
	else:
		var base := Color(r_sum / w_sum, g_sum / w_sum, b_sum / w_sum, 1.0)
		_cauldron_canvas.broth_color = base
		_cauldron_canvas.broth_highlight = base.lightened(0.45)

	_cauldron_canvas.item_count = _selected_items.size()
	_cauldron_canvas.has_starlight = has_star
	_cauldron_canvas.slot_icons = icons
	_cauldron_canvas.queue_redraw()


func _refresh_action_buttons() -> void:
	var can_brew: bool = _selected_items.size() >= 2 and _selected_items.size() <= MAX_SLOTS
	if _brew_btn != null:
		_brew_btn.disabled = not can_brew
		_brew_btn.text = "✦ Сварить (2–3 шт.)"
		_brew_btn.modulate = Color(1.0, 0.98, 0.90, 1.0) if can_brew else Color(0.92, 0.89, 0.85, 0.88)
	if _clear_btn != null:
		_clear_btn.disabled = _selected_items.is_empty()
	if _basket_status_lbl != null:
		_basket_status_lbl.text = "В котле: %d / %d" % [_selected_items.size(), MAX_SLOTS]


func _refresh_result_banner() -> void:
	if _result_card == null:
		return
	var has_res: bool = bool(_last_result.get("ok", false))
	_result_card.add_theme_stylebox_override("panel", _make_result_card_style(has_res, _flash_timer))
	if not has_res:
		_result_icon_wrap.visible = false
		_result_title_lbl.text = "Брось 2–3 дара в котёл и свари новое угощение!"
		_result_title_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)
		_result_effect_lbl.text = "Сочетай ягоды, мяту, орешки и звёздную пыльцу."
		_result_effect_lbl.add_theme_color_override("font_color", Color("6e5539"))
		return

	var res_id: String = str(_last_result.get("result_item", ""))
	var def: Dictionary = DataRegistry.get_item(res_id)
	var rname: String = DataRegistry.loc(str(def.get("name_key", res_id)))
	var is_first: bool = bool(_last_result.get("first_discovery", false))
	var is_recipe: bool = bool(_last_result.get("is_recipe", false))
	var amt: int = maxi(1, int(_last_result.get("amount", 1)))
	var qty_suffix: String = " ×%d" % amt if amt > 1 else ""

	_result_icon.texture = _load_item_texture(res_id)
	_result_icon_wrap.visible = _result_icon.texture != null
	if is_first:
		_result_title_lbl.text = "✦ Новинка: %s%s!" % [rname, qty_suffix]
		_result_title_lbl.add_theme_color_override("font_color", Color("964f06"))
	elif is_recipe:
		_result_title_lbl.text = "★ Рецепт: %s%s!" % [rname, qty_suffix]
		_result_title_lbl.add_theme_color_override("font_color", Color("266134"))
	else:
		_result_title_lbl.text = "◆ Сварено: %s%s!" % [rname, qty_suffix]
		_result_title_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)

	_result_effect_lbl.text = _format_dish_effects(res_id, def)
	_result_effect_lbl.add_theme_color_override("font_color", Color("29633a"))


func _refresh_basket_grid() -> void:
	if _basket_grid == null:
		return
	var saved_scroll: int = _basket_scroll.scroll_vertical if _basket_scroll != null else 0
	for ch in _basket_grid.get_children():
		_basket_grid.remove_child(ch)
		ch.queue_free()

	var total_owned_ingredients: int = 0
	var entries: Array[Dictionary] = []

	for key_var in FluffSystem.inventory.keys():
		var iid: String = str(key_var)
		var owned: int = int(FluffSystem.inventory.get(key_var, 0))
		if owned <= 0 or DataRegistry.get_item(iid).is_empty() or not _is_cauldron_ingredient(iid):
			continue
		total_owned_ingredients += owned
		var rem: int = owned - _count_selected(iid)
		if rem <= 0:
			continue
		var def: Dictionary = DataRegistry.get_item(iid)
		var cat: String = str(def.get("category", "berry"))
		var rank: int = 0 if cat == "berry" else (1 if cat == "forage" else 2)
		var iname: String = DataRegistry.loc(str(def.get("name_key", iid)))
		entries.append({
			"id": iid,
			"name": iname,
			"rem": rem,
			"rank": rank,
		})

	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ra: int = int(a.get("rank", 9))
		var rb: int = int(b.get("rank", 9))
		if ra != rb:
			return ra < rb
		return str(a.get("name", "")) < str(b.get("name", ""))
	)

	if total_owned_ingredients < 2:
		_pending_basket_scroll = -1
		_basket_scroll.visible = false
		_empty_hint_panel.visible = true
		_empty_hint_lbl.text = "«Собери хотя бы 2 любых ягодки, травки или орешка в деревне, чтобы начать опыты!»"
		_update_basket_scroll_controls()
		return

	if entries.is_empty():
		_pending_basket_scroll = -1
		_basket_scroll.visible = false
		_empty_hint_panel.visible = true
		_empty_hint_lbl.text = "Все собранные ингредиенты уже в котле! Нажми «✦ Сварить» или на ячейку, чтобы вернуть обратно."
		_update_basket_scroll_controls()
		return

	_empty_hint_panel.visible = false
	_basket_scroll.visible = true

	var slots_full: bool = _selected_items.size() >= MAX_SLOTS
	for entry: Dictionary in entries:
		var iid: String = str(entry.get("id", ""))
		var iname: String = str(entry.get("name", iid))
		var rem: int = int(entry.get("rem", 0))

		var card_btn := Button.new()
		card_btn.text = ""
		card_btn.custom_minimum_size = Vector2(0, 88)
		card_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		card_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card_btn.focus_mode = Control.FOCUS_NONE
		card_btn.disabled = slots_full
		card_btn.add_theme_stylebox_override("normal", _make_ingredient_card_style(false, false))
		card_btn.add_theme_stylebox_override("hover", _make_ingredient_card_style(true, false))
		card_btn.add_theme_stylebox_override("pressed", _make_ingredient_card_style(true, true))
		card_btn.add_theme_stylebox_override("disabled", _make_ingredient_card_style(false, false, true))
		card_btn.tooltip_text = "Котёл полон (макс. 3 ингредиента)" if slots_full else ("Добавить «%s» в котёл" % iname)
		var captured_id: String = iid
		card_btn.pressed.connect(func() -> void: _on_add_ingredient(captured_id))
		_basket_grid.add_child(card_btn)

		var mc := MarginContainer.new()
		mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mc.add_theme_constant_override("margin_left", 6)
		mc.add_theme_constant_override("margin_right", 6)
		mc.add_theme_constant_override("margin_top", 6)
		mc.add_theme_constant_override("margin_bottom", 5)
		card_btn.add_child(mc)

		var vb := VBoxContainer.new()
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_theme_constant_override("separation", 4)
		mc.add_child(vb)

		# 40x40 warm recessed medallion showcasing the crisp 32x32 pixel-art ingredient
		var med := PanelContainer.new()
		med.custom_minimum_size = Vector2(40, 40)
		med.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		med.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		med.mouse_filter = Control.MOUSE_FILTER_IGNORE
		med.add_theme_stylebox_override("panel", _make_medallion_style(not slots_full))
		vb.add_child(med)

		var med_center := CenterContainer.new()
		med_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		med.add_child(med_center)

		var ico := TextureRect.new()
		ico.texture = _load_item_texture(iid)
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.custom_minimum_size = Vector2(32, 32)
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ico.modulate.a = 0.64 if slots_full else 1.0
		med_center.add_child(ico)

		var name_lbl := PopuhovoTheme.make_label(iname, 12, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		name_lbl.modulate.a = 0.72 if slots_full else 1.0
		vb.add_child(name_lbl)

		# Crisp ×N count pill tucked neatly at top-right corner
		var pill_overlay := MarginContainer.new()
		pill_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		pill_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pill_overlay.add_theme_constant_override("margin_top", 4)
		pill_overlay.add_theme_constant_override("margin_right", 5)
		card_btn.add_child(pill_overlay)

		var pill_row := HBoxContainer.new()
		pill_row.alignment = BoxContainer.ALIGNMENT_END
		pill_row.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		pill_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pill_overlay.add_child(pill_row)

		var cnt_pill := PanelContainer.new()
		cnt_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cnt_pill.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		var cp_sb := StyleBoxFlat.new()
		cp_sb.bg_color = Color(0.955, 0.875, 0.695, 0.96) if not slots_full else Color(0.91, 0.86, 0.76, 0.88)
		cp_sb.border_color = Color("be904b") if not slots_full else Color("bfa988")
		cp_sb.set_border_width_all(1)
		cp_sb.set_corner_radius_all(8)
		cp_sb.content_margin_left = 5
		cp_sb.content_margin_right = 5
		cp_sb.content_margin_top = 0
		cp_sb.content_margin_bottom = 0
		cnt_pill.add_theme_stylebox_override("panel", cp_sb)
		pill_row.add_child(cnt_pill)

		var cnt_lbl := PopuhovoTheme.make_label("×%d" % rem, 11, Color("5a3412"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
		cnt_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cnt_lbl.modulate.a = 0.72 if slots_full else 1.0
		cnt_pill.add_child(cnt_lbl)

	PopuhovoTheme.set_scroll_children_pass(_basket_grid)
	_pending_basket_scroll = saved_scroll
	_basket_scroll.scroll_vertical = saved_scroll
	call_deferred("_apply_pending_basket_scroll")


func _on_basket_scroll_sorted() -> void:
	if _pending_basket_scroll >= 0:
		_apply_pending_basket_scroll()
	else:
		_update_basket_scroll_controls()


func _apply_pending_basket_scroll() -> void:
	if _basket_scroll == null or not is_instance_valid(_basket_scroll):
		return
	if _pending_basket_scroll >= 0:
		var target: int = _pending_basket_scroll
		_pending_basket_scroll = -1
		var vbar: VScrollBar = _basket_scroll.get_v_scroll_bar()
		var max_v: int = int(maxf(0.0, vbar.max_value - vbar.page)) if vbar != null else target
		_basket_scroll.scroll_vertical = clampi(target, 0, max_v)
	_update_basket_scroll_controls()


func _scroll_basket_by(direction: int) -> void:
	if _basket_scroll == null or not _basket_scroll.visible:
		return
	AudioSystem.play_ui_click()
	_pending_basket_scroll = -1
	var vbar: VScrollBar = _basket_scroll.get_v_scroll_bar()
	var page_h: float = vbar.page if (vbar != null and vbar.page > 0.0) else _basket_scroll.size.y
	var step: int = maxi(96, int(round(maxf(96.0, page_h * 0.80))))
	var max_v: int = int(maxf(0.0, vbar.max_value - vbar.page)) if vbar != null else (_basket_scroll.scroll_vertical + step)
	_basket_scroll.scroll_vertical = clampi(_basket_scroll.scroll_vertical + direction * step, 0, max_v)
	_update_basket_scroll_controls()


func _update_basket_scroll_controls() -> void:
	if _basket_nav_row == null or _basket_scroll_up_btn == null or _basket_scroll_down_btn == null or _basket_page_lbl == null:
		return
	var show_nav: bool = _basket_scroll != null and _basket_scroll.visible
	_basket_nav_row.visible = show_nav
	if not show_nav:
		return
	var vbar: VScrollBar = _basket_scroll.get_v_scroll_bar()
	var page_h: float = maxf(96.0, vbar.page if (vbar != null and vbar.page > 0.0) else _basket_scroll.size.y)
	var max_v: float = maxf(0.0, vbar.max_value - vbar.page) if vbar != null else 0.0
	var cur_v: float = float(_basket_scroll.scroll_vertical)
	if max_v <= 2.0:
		_basket_page_lbl.text = "1/1"
		_basket_page_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)
		_basket_scroll_up_btn.disabled = true
		_basket_scroll_down_btn.disabled = true
		return
	var total_pages: int = maxi(2, int(ceil(vbar.max_value / page_h)))
	var frac: float = clampf(cur_v / max_v, 0.0, 1.0)
	var cur_page: int = clampi(1 + int(round(frac * float(total_pages - 1))), 1, total_pages)
	_basket_page_lbl.text = "%d/%d" % [cur_page, total_pages]
	_basket_page_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	_basket_scroll_up_btn.disabled = (cur_v <= 1.0)
	_basket_scroll_down_btn.disabled = (cur_v >= max_v - 1.0)


func _is_event_over_basket(event: InputEvent) -> bool:
	if _basket_scroll == null or not _basket_scroll.visible or not _basket_scroll.is_visible_in_tree():
		return false
	var local_rect := Rect2(Vector2.ZERO, _basket_scroll.size)
	if event is InputEventMouse:
		var m_ev: InputEventMouse = event as InputEventMouse
		var local_pos: Vector2 = _basket_scroll.get_global_transform_with_canvas().affine_inverse() * m_ev.position
		return local_rect.has_point(local_pos)
	if event is InputEventPanGesture:
		if local_rect.has_point(_basket_scroll.get_local_mouse_position()):
			return true
		var p_ev: InputEventPanGesture = event as InputEventPanGesture
		var local_p: Vector2 = _basket_scroll.get_global_transform_with_canvas().affine_inverse() * p_ev.position
		return local_rect.has_point(local_p)
	return false


func _input(event: InputEvent) -> void:
	if not visible or not is_visible_in_tree():
		return
	if not (event is InputEventMouseButton or event is InputEventPanGesture):
		return
	if not _is_event_over_basket(event):
		return
	if PopuhovoTheme.handle_scroll_input(_basket_scroll, event, 96.0):
		_pending_basket_scroll = -1
		_update_basket_scroll_controls()
		get_viewport().set_input_as_handled()


func _on_basket_scroll_gui_input(event: InputEvent) -> void:
	if PopuhovoTheme.handle_scroll_input(_basket_scroll, event, 96.0):
		_pending_basket_scroll = -1
		_update_basket_scroll_controls()
		_basket_scroll.accept_event()
		get_viewport().set_input_as_handled()


func _format_dish_effects(item_id: String, def: Dictionary) -> String:
	var parts: Array[String] = []
	var sb_id: String = str(def.get("sandbox_buff", ""))
	var sb_sec: int = int(round(float(def.get("sandbox_buff_sec", 0.0))))
	if sb_id == "speed_cookie":
		parts.append("+35%% скорости (%dс)!" % maxi(1, sb_sec))
	elif sb_id == "fizz_bubbles":
		parts.append("Радужные пузырьки (%dс)!" % maxi(1, sb_sec))
	elif sb_id == "prickly_hair":
		parts.append("Колючий пух на %dс!" % maxi(1, sb_sec))
	elif item_id == "dreamy_cupcake":
		parts.append("Сладкая бодрость!")

	var wr: int = int(round(float(def.get("well_rested_sec", 0.0))))
	if wr > 0 and item_id != "dreamy_cupcake":
		parts.append("бодрость %dс" % wr)
	elif wr > 0 and item_id == "dreamy_cupcake":
		parts.append("%dс бодрости" % wr)

	var hg: int = int(def.get("hunger", 0))
	var eg: int = int(def.get("energy", 0))
	var fd: int = int(def.get("fluff_delta", 0))
	if hg > 0:
		parts.append("+%d%% сыт." % hg)
	if eg > 0:
		parts.append("+%d%% энерг." % eg)
	if fd > 0 and parts.size() < 3:
		parts.append("+%d%% пуш." % fd)
	if bool(def.get("cures_trepuh", false)):
		parts.append("снимает репьи")
	return " · ".join(parts) if not parts.is_empty() else "Ароматное угощение из котла!"


func _make_parchment_card_style(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 5
	sb.content_margin_bottom = 5
	return sb


func _make_medallion_style(active: bool = true) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	if active:
		sb.bg_color = Color(0.922, 0.862, 0.750, 1.0)
		sb.border_color = Color("c99a52")
		sb.shadow_color = Color(0.46, 0.30, 0.12, 0.14)
		sb.shadow_size = 1
	else:
		sb.bg_color = Color(0.905, 0.862, 0.785, 0.85)
		sb.border_color = Color("c4ad86")
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(9)
	sb.content_margin_left = 3
	sb.content_margin_right = 3
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	return sb


func _make_slot_medallion_style(filled: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	if filled:
		sb.bg_color = Color(0.935, 0.878, 0.762, 1.0)
		sb.border_color = Color("cf9842")
	else:
		sb.bg_color = Color(0.902, 0.844, 0.734, 0.92)
		sb.border_color = Color("c4a678")
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 2
	sb.content_margin_right = 2
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	return sb


func _make_slot_btn_style(filled: bool, hovered: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	if filled:
		sb.bg_color = Color(1.0, 0.968, 0.848, 1.0) if hovered else Color(0.996, 0.960, 0.870, 1.0)
		sb.border_color = Color("db9322") if hovered else Color("c98f36")
		sb.set_border_width_all(2)
	else:
		sb.bg_color = Color(0.958, 0.916, 0.824, 0.98) if hovered else Color("efe3ca")
		sb.border_color = Color("b69058") if hovered else Color("c4a678")
		sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	return sb


func _make_ingredient_card_style(hovered: bool, pressed: bool, disabled: bool = false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	if disabled:
		sb.bg_color = Color(0.935, 0.898, 0.825, 0.78)
		sb.border_color = Color("cbb592")
		sb.set_border_width_all(1)
	elif pressed:
		sb.bg_color = Color(0.985, 0.918, 0.745, 1.0)
		sb.border_color = Color("c6821e")
		sb.set_border_width_all(2)
	elif hovered:
		sb.bg_color = Color(1.0, 0.968, 0.858, 1.0)
		sb.border_color = Color("d8982c")
		sb.set_border_width_all(2)
		sb.shadow_color = Color(0.84, 0.60, 0.18, 0.18)
		sb.shadow_size = 2
	else:
		sb.bg_color = Color(0.994, 0.974, 0.922, 1.0)
		sb.border_color = Color("cdb388")
		sb.set_border_width_all(2)
	sb.set_corner_radius_all(9)
	return sb


func _make_result_card_style(has_result: bool, flash_t: float) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	if has_result:
		var glow: float = clampf(flash_t / 1.6, 0.0, 1.0)
		sb.bg_color = Color(0.994, 0.962, 0.852, 1.0).lerp(Color(1.0, 0.98, 0.74, 1.0), glow)
		sb.border_color = Color("c98b26").lerp(Color("f5b62c"), glow)
		sb.set_border_width_all(2)
	else:
		sb.bg_color = Color(0.954, 0.920, 0.846, 0.95)
		sb.border_color = Color("c6ab80")
		sb.set_border_width_all(1)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	return sb


func _make_golden_scroll_button(label_text: String, min_sz: Vector2) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.custom_minimum_size = min_sz
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_color_override("font_color", Color("2a1203"))
	btn.add_theme_color_override("font_hover_color", Color("1a0901"))
	btn.add_theme_color_override("font_pressed_color", Color("2a1203"))
	btn.add_theme_color_override("font_disabled_color", Color(0.42, 0.31, 0.21, 0.76))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.95, 0.74, 0.62))
	btn.add_theme_constant_override("outline_size", 1)

	var normal_sb: StyleBoxTexture = PopuhovoTheme.make_button_style("ui_btn_normal.png", 24, 7, false)
	normal_sb.content_margin_top = 7
	normal_sb.content_margin_bottom = 8
	normal_sb.modulate_color = Color(1.0, 0.93, 0.68, 1.0)

	var hover_sb: StyleBoxTexture = PopuhovoTheme.make_button_style("ui_btn_hover.png", 24, 7, false)
	hover_sb.content_margin_top = 7
	hover_sb.content_margin_bottom = 8
	hover_sb.modulate_color = Color(1.0, 0.96, 0.74, 1.0)

	var press_sb: StyleBoxTexture = PopuhovoTheme.make_button_style("ui_btn_pressed.png", 24, 7, false)
	press_sb.content_margin_top = 8
	press_sb.content_margin_bottom = 7
	press_sb.modulate_color = Color(0.96, 0.87, 0.60, 1.0)

	var dis_sb: StyleBoxTexture = PopuhovoTheme.make_button_style("ui_btn_disabled.png", 24, 7, false)
	dis_sb.content_margin_top = 7
	dis_sb.content_margin_bottom = 8
	dis_sb.modulate_color = Color(0.93, 0.89, 0.83, 0.88)

	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", press_sb)
	btn.add_theme_stylebox_override("disabled", dis_sb)
	return btn


func _make_secondary_action_button(label_text: String, min_sz: Vector2) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.custom_minimum_size = min_sz
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", 13)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color(0.08, 0.03, 0.01, 1.0))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_disabled_color", Color(0.42, 0.32, 0.24, 0.70))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.86, 0.45))
	btn.add_theme_constant_override("outline_size", 1)

	var normal_sb: StyleBoxTexture = PopuhovoTheme.make_button_style("ui_btn_compact_normal.png", 14, 7, true)
	normal_sb.content_margin_top = 7
	normal_sb.content_margin_bottom = 8
	var hover_sb: StyleBoxTexture = PopuhovoTheme.make_button_style("ui_btn_compact_hover.png", 14, 7, true)
	hover_sb.content_margin_top = 7
	hover_sb.content_margin_bottom = 8
	var press_sb: StyleBoxTexture = PopuhovoTheme.make_button_style("ui_btn_compact_pressed.png", 14, 7, true)
	press_sb.content_margin_top = 8
	press_sb.content_margin_bottom = 7
	var dis_sb: StyleBoxTexture = PopuhovoTheme.make_button_style("ui_btn_compact_disabled.png", 14, 7, true)
	dis_sb.content_margin_top = 7
	dis_sb.content_margin_bottom = 8

	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", press_sb)
	btn.add_theme_stylebox_override("disabled", dis_sb)
	return btn


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_clock += delta
	if _flash_timer > 0.0:
		_flash_timer = maxf(0.0, _flash_timer - delta)
		if _result_card != null and bool(_last_result.get("ok", false)):
			_result_card.add_theme_stylebox_override("panel", _make_result_card_style(true, _flash_timer))

	if _cauldron_canvas != null:
		_cauldron_canvas.clock = _clock
		_cauldron_canvas.flash = _flash_timer
		_cauldron_canvas.queue_redraw()
