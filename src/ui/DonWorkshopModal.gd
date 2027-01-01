class_name DonWorkshopModal
extends CanvasLayer

## «Мастерская изобретателя Дона» — Cozy 16-bit storybook workshop modal with 4 interactive stations:
## 1. «Шкатулка пушистых мелодий» (8-step x 5-note pentatonic brass music-box composer)
## 2. «Тыквенный паровозик» (Don's miniature pumpkin railway rides & lore)
## 3. «Мыльная ловушка» (3-click lilac bubble-pop mini-game washing muddied stray Trepuhs)
## 4. «Водяная мельница» (Grinding sweet berry flour for Popuhovo's bakery)

const BASE_MODAL_SIZE: Vector2 = Vector2(900.0, 570.0)

const PATH_PORTRAIT_DON := "res://assets/original/ui/portrait_don_inventor.png"
const PATH_PORTRAIT_FRAME_GOLD := "res://assets/original/ui/ui_flock_portrait_frame_gold.png"
const PATH_BANNER_BG := "res://assets/original/ui/museum_wing_banner_bg.png"
const PATH_CARD_WOOD := "res://assets/original/ui/ui_card_frame_wood.png"
const PATH_CARD_GOLD := "res://assets/original/ui/ui_card_frame_gold.png"
const PATH_BTN_GOLD_NORMAL := "res://assets/original/ui/museum_btn_gold_normal.png"
const PATH_BTN_GOLD_HOVER := "res://assets/original/ui/museum_btn_gold_hover.png"
const PATH_BTN_PARCH_NORMAL := "res://assets/original/ui/ui_btn_parchment_normal.png"
const PATH_BTN_PARCH_HOVER := "res://assets/original/ui/ui_btn_parchment_hover.png"

const PATH_ICON_MUSICBOX := "res://assets/original/icons/icon_deep_relic_musicbox.png"
const PATH_PROP_TRAIN := "res://assets/original/props/mw8_pumpkin_train.png"
const PATH_PROP_LOCO := "res://assets/original/props/mw8_pumpkin_loco.png"
const PATH_PROP_WAGON := "res://assets/original/props/mw8_pumpkin_wagon.png"
const PATH_PROP_SOAP_TRAP := "res://assets/original/props/mw8_soap_trap.png"
const PATH_PROP_WATERMILL := "res://assets/original/props/mw8_watermill.png"
const PATH_PROP_WATERWHEEL := "res://assets/original/props/mw8_watermill_wheel.png"
const PATH_TREPUH_MUDDY := "res://assets/original/ui/wash_trepuh_muddy.png"
const PATH_TREPUH_SOAPY := "res://assets/original/ui/wash_trepuh_soapy.png"
const PATH_TREPUH_CLEAN := "res://assets/original/ui/wash_trepuh_clean.png"
const PATH_ICON_BUTTON := "res://assets/original/icons/icon_rainbow_button.png"
const PATH_ICON_BERRY := "res://assets/original/icons/berry_strawberry.png"

const MUSIC_STEPS: int = 8
const NOTE_FREQS: Array[float] = [523.25, 587.33, 659.25, 783.99, 880.0]
const NOTE_NAMES: Array[String] = ["До", "Ре", "Ми", "Соль", "Ля"]
const NOTE_CODES: Array[String] = ["C5", "D5", "E5", "G5", "A5"]
const STEP_PLAY_INTERVAL: float = 0.25

const TAB_TITLES: Array[String] = [
	"Шкатулка мелодий",
	"Тыквенный паровозик",
	"Мыльная ловушка",
	"Водяная мельница",
]
const TAB_ICONS: Array[String] = [
	PATH_ICON_MUSICBOX,
	PATH_PROP_TRAIN,
	PATH_PROP_SOAP_TRAP,
	PATH_PROP_WATERMILL,
]
const DON_TAB_LINES: Array[String] = [
	"«Поверни золотые штифты в шкатулке — каждая нота звенит, как колокольчик над лугом!»",
	"«Мой тыквенный паровозик объезжает полянку без устали и пахнет тёплой карамелью!»",
	"«Никаких жёстких силков — только мягкие сиреневые пузыри, чтобы отмыть заблудившегося трепуха!»",
	"«Колесо крутится ровно, а из сладких ягод получается пушистая мука для нашей пекарни!»",
]
const RANDOM_MELODY_TITLES: Array[String] = [
	"Утро в Попухово",
	"Вальс пушинок",
	"Перезвон мельницы",
	"Песенка паровозика",
	"Сиреневые пузыри",
	"Луговая шкатулка",
	"Звёздный перебор",
	"Ягодный колокольчик",
]

var _tex_cache: Dictionary = {}
var _root_ctrl: Control
var _scrim: ColorRect
var _book: PanelContainer

var _don_speech_lbl: Label
var _stats_strip_lbl: Label
var _tab_buttons: Array[Button] = []
var _tab_panels: Array[Control] = []
var _active_tab: int = 0

# Tab 0: Music Box Composer state
var _music_grid: Array[Array] = [] # [step 0..7][note_idx 0..4] -> bool
var _pin_buttons: Array[Array] = [] # [step 0..7][note_idx 0..4] -> Button
var _step_headers: Array[PanelContainer] = []
var _step_header_lbls: Array[Label] = []
var _is_playing_box: bool = false
var _play_step_idx: int = -1
var _play_step_timer: float = 0.0
var _play_btn: Button
var _melody_title_edit: LineEdit
var _music_saved_count_lbl: Label
var _music_saved_list_box: VBoxContainer
var _music_status_lbl: Label

# Tab 1: Pumpkin Train state
var _train_rides_lbl: Label
var _train_feedback_lbl: Label
var _train_preview: _TrainPreviewCanvas

# Tab 2: Soap Trap mini-game state
var _soap_catches_lbl: Label
var _soap_stage_lbl: Label
var _soap_feedback_lbl: Label
var _soap_action_btn: Button
var _soap_pop_btns: Array[Button] = []
var _soap_pops_done: int = 0
var _soap_just_cleaned_timer: float = 0.0
var _soap_preview: _SoapTrapPreviewCanvas

# Tab 3: Watermill state
var _mill_flour_lbl: Label
var _mill_feedback_lbl: Label
var _mill_preview: _WatermillPreviewCanvas


# ==============================================================================
# ANIMATED 16-BIT STATION PREVIEW CANVASES
# ==============================================================================

class _TrainPreviewCanvas extends Control:
	var train_tex: Texture2D
	var loco_tex: Texture2D
	var wagon_tex: Texture2D
	var clock: float = 0.0
	var boost_timer: float = 0.0
	var puffs: Array[Dictionary] = []
	var _puff_accum: float = 0.0

	func _init() -> void:
		custom_minimum_size = Vector2(240.0, 152.0)
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _chimney_pos() -> Vector2:
		var w: float = maxf(240.0, size.x)
		var h: float = maxf(152.0, size.y)
		if loco_tex != null and wagon_tex != null:
			var rail_y: float = roundf(h * 0.72 + 4.0)
			var loco_x: float = roundf(w * 0.5 + 32.0)
			return Vector2(loco_x + 21.5, rail_y - 66.0)
		return Vector2(156.0, 46.0)

	func trigger_boost() -> void:
		boost_timer = 3.2
		var cp: Vector2 = _chimney_pos()
		for i: int in range(5):
			puffs.append({
				"x": cp.x + randf_range(-6.0, 6.0),
				"y": cp.y + randf_range(-4.0, 4.0),
				"vx": randf_range(-28.0, -14.0),
				"vy": randf_range(-26.0, -14.0),
				"age": float(i) * 0.05,
				"life": 1.1,
				"gold": true,
			})

	func step(delta: float) -> void:
		clock += delta
		if boost_timer > 0.0:
			boost_timer = maxf(0.0, boost_timer - delta)
		_puff_accum += delta
		var interval: float = 0.14 if boost_timer > 0.0 else 0.34
		if _puff_accum >= interval:
			_puff_accum = 0.0
			var cp: Vector2 = _chimney_pos()
			puffs.append({
				"x": cp.x,
				"y": cp.y,
				"vx": -24.0 if boost_timer > 0.0 else -16.0,
				"vy": randf_range(-20.0, -12.0),
				"age": 0.0,
				"life": 1.05,
				"gold": boost_timer > 0.0,
			})
		for i: int in range(puffs.size() - 1, -1, -1):
			var p: Dictionary = puffs[i]
			var age: float = float(p.get("age", 0.0)) + delta
			if age >= float(p.get("life", 1.0)):
				puffs.remove_at(i)
			else:
				p["age"] = age
				p["x"] = float(p.get("x", 0.0)) + float(p.get("vx", -16.0)) * delta
				p["y"] = float(p.get("y", 0.0)) + float(p.get("vy", -14.0)) * delta
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 8.0 or h <= 8.0:
			return
		# Cozy sunlit meadow backdrop
		draw_rect(Rect2(0.0, 0.0, w, h * 0.56), Color("#d7ecff"))
		draw_rect(Rect2(0.0, h * 0.56, w, h * 0.44), Color("#7eb356"))
		draw_rect(Rect2(0.0, h * 0.72, w, 16.0), Color("#7d5d38", 0.45))
		# Scrolling wooden sleepers + twin brass rails
		var speed: float = 92.0 if boost_timer > 0.0 else 38.0
		var scroll_x: float = fmod(clock * speed, 18.0)
		var sx: float = -scroll_x
		while sx < w + 18.0:
			draw_rect(Rect2(roundf(sx), h * 0.72 + 2.0, 6.0, 12.0), Color("#3d2210"))
			draw_rect(Rect2(roundf(sx + 1.0), h * 0.72 + 3.0, 4.0, 10.0), Color("#704422"))
			sx += 18.0
		draw_rect(Rect2(0.0, h * 0.72 + 4.0, w, 2.0), Color("#b98c3e"))
		draw_rect(Rect2(0.0, h * 0.72 + 10.0, w, 2.0), Color("#b98c3e"))

		# Steam puffs
		for p: Dictionary in puffs:
			var t: float = clampf(float(p.get("age", 0.0)) / maxf(0.01, float(p.get("life", 1.0))), 0.0, 1.0)
			var a: float = sin(minf(t * 4.0, 1.0) * PI * 0.5) * (1.0 - t)
			var px: float = float(p.get("x", 0.0))
			var py: float = float(p.get("y", 0.0))
			var rad: float = lerpf(4.0, 10.0, t)
			var is_gold: bool = bool(p.get("gold", false))
			var c: Color = Color(1.0, 0.90, 0.42, a * 0.92) if is_gold else Color(1.0, 0.98, 0.92, a * 0.88)
			draw_circle(Vector2(px, py), rad, c)

		# Level articulated 2-car train sitting flush on the horizontal rails
		var bob_freq: float = 14.0 if boost_timer > 0.0 else 8.5
		if loco_tex != null and wagon_tex != null:
			var rail_y: float = roundf(h * 0.72 + 4.0)
			var loco_bob: float = absf(sin(clock * bob_freq)) * (-1.6)
			var wagon_bob: float = absf(sin(clock * bob_freq + 1.1)) * (-1.4)
			var lw: float = float(loco_tex.get_width())
			var lh: float = float(loco_tex.get_height())
			var ww: float = float(wagon_tex.get_width())
			var wh: float = float(wagon_tex.get_height())
			var loco_cx: float = roundf(w * 0.5 + 32.0)
			var wagon_cx: float = roundf(loco_cx - 82.0)
			# Brass coupler bar linking wagon & locomotive
			var coup_y: float = rail_y - 10.0
			draw_line(Vector2(wagon_cx + ww * 0.42, coup_y), Vector2(loco_cx - lw * 0.42, coup_y), Color("#2d1909"), 6.0)
			draw_line(Vector2(wagon_cx + ww * 0.42, coup_y), Vector2(loco_cx - lw * 0.42, coup_y), Color("#d1a347"), 3.0)
			draw_texture_rect(wagon_tex, Rect2(roundf(wagon_cx - ww * 0.5), roundf(rail_y - wh + wagon_bob), ww, wh), false)
			draw_texture_rect(loco_tex, Rect2(roundf(loco_cx - lw * 0.5), roundf(rail_y - lh + loco_bob), lw, lh), false)
		elif train_tex != null:
			var bob: float = absf(sin(clock * bob_freq)) * (-3.0)
			var tw: float = 136.0
			var th: float = 88.0
			var tx: float = roundf((w - tw) * 0.5)
			var ty: float = roundf(h * 0.72 - th + 12.0 + bob)
			draw_texture_rect(train_tex, Rect2(tx, ty, tw, th), false)

		draw_rect(Rect2(0.0, 0.0, w, h), Color("#5a3719"), false, 2.0)


class _SoapTrapPreviewCanvas extends Control:
	var trap_tex: Texture2D
	var muddy_tex: Texture2D
	var soapy_tex: Texture2D
	var clean_tex: Texture2D
	var stage: int = 0 # 0=muddy, 1..2=soapy, 3=clean
	var clock: float = 0.0

	func _init() -> void:
		custom_minimum_size = Vector2(240.0, 152.0)
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func step(delta: float) -> void:
		clock += delta
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 8.0 or h <= 8.0:
			return
		draw_rect(Rect2(0.0, 0.0, w, h * 0.62), Color("#e6e0fa"))
		draw_rect(Rect2(0.0, h * 0.62, w, h * 0.38), Color("#8ec072"))

		# Left: Don's soap trap (2x crisp = 88x88)
		if trap_tex != null:
			var bounce: float = sin(clock * 3.0) * 1.5
			draw_texture_rect(trap_tex, Rect2(18.0, 46.0 + bounce, 88.0, 88.0), false)

		# Right: Stray Trepuh transitioning from muddy -> soapy -> clean!
		var t_tex: Texture2D = muddy_tex
		if stage >= 3 and clean_tex != null:
			t_tex = clean_tex
		elif stage >= 1 and soapy_tex != null:
			t_tex = soapy_tex
		if t_tex != null:
			var hop: float = absf(sin(clock * (5.5 if stage >= 3 else 2.6))) * (-4.5 if stage >= 3 else -1.5)
			draw_texture_rect(t_tex, Rect2(126.0, 44.0 + hop, 92.0, 92.0), false)

		# Floating iridescent soap bubbles rising across the scene
		var bubble_cols: Array[Color] = [
			Color("#8ceeff"),
			Color("#e5b8ff"),
			Color("#ffb8dc"),
			Color("#a8ffdb"),
		]
		var b_count: int = 6 + stage * 2
		for i: int in range(b_count):
			var phase: float = fmod(clock * 0.42 + float(i) * 0.19, 1.0)
			var bx: float = 38.0 + fmod(float(i * 41 + 17), w - 76.0) + sin(clock * 2.8 + float(i)) * 8.0
			var by: float = h - 18.0 - phase * (h - 24.0)
			var br: float = 5.0 + float(i % 3) * 2.5
			var alpha: float = sin(phase * PI) * 0.85
			var col: Color = bubble_cols[i % bubble_cols.size()]
			draw_circle(Vector2(bx, by), br, Color(col.r, col.g, col.b, alpha * 0.30))
			draw_arc(Vector2(bx, by), br, 0.0, TAU, 14, Color(col.r, col.g, col.b, alpha), 1.3)
			draw_rect(Rect2(roundf(bx - br * 0.4), roundf(by - br * 0.4), 2.0, 2.0), Color(1.0, 1.0, 1.0, alpha))

		draw_rect(Rect2(0.0, 0.0, w, h), Color("#5a3719"), false, 2.0)


class _WatermillPreviewCanvas extends Control:
	var mill_tex: Texture2D
	var wheel_tex: Texture2D
	var clock: float = 0.0
	var wheel_angle: float = 0.0
	var boost_timer: float = 0.0

	func _init() -> void:
		custom_minimum_size = Vector2(240.0, 152.0)
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func trigger_grind_boost() -> void:
		boost_timer = 2.8

	func step(delta: float) -> void:
		clock += delta
		if boost_timer > 0.0:
			boost_timer = maxf(0.0, boost_timer - delta)
		var spd: float = 3.6 if boost_timer > 0.0 else 1.45
		wheel_angle = fmod(wheel_angle + spd * delta, TAU)
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 8.0 or h <= 8.0:
			return
		# Sky, sunlit meadow & sparkling stream channel
		draw_rect(Rect2(0.0, 0.0, w, h * 0.54), Color("#d7f0ff"))
		draw_rect(Rect2(0.0, h * 0.54, w, h * 0.46), Color("#7ab558"))
		draw_rect(Rect2(0.0, h * 0.78, w, h * 0.22), Color("#63c5e8"))

		# Crisp HD 3/4 Watermill (includes built-in oak paddle wheel & flour sacks!)
		var mill_w: float = 148.0
		var mill_h: float = 136.0
		var center := Vector2(w * 0.50, h * 0.50)
		if mill_tex != null:
			draw_texture_rect(
				mill_tex,
				Rect2(center.x - mill_w * 0.5, center.y - mill_h * 0.5, mill_w, mill_h),
				false
			)

		# Sparkling animated splash droplets below built-in waterwheel
		var splash_c: Vector2 = center + Vector2(36.0, 44.0)
		for i: int in range(6):
			var ph: float = fmod(clock * (2.6 if boost_timer > 0.0 else 1.6) + float(i) * 0.17, 1.0)
			var dx: float = splash_c.x + sin(float(i) * 2.3) * 16.0 * ph
			var dy: float = splash_c.y - sin(ph * PI) * 14.0
			draw_rect(Rect2(roundf(dx), roundf(dy), 3.0, 3.0), Color(0.92, 0.99, 1.0, sin(ph * PI) * 0.92))

		draw_rect(Rect2(0.0, 0.0, w, h), Color("#5a3719"), false, 2.0)


# ==============================================================================
# TEXTURE & STYLE HELPERS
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


func _make_outer_panel_style() -> StyleBox:
	return PopuhovoTheme.make_journal_box(24, 18)


func _make_card_style(gold: bool) -> StyleBox:
	var tex: Texture2D = _get_cached_tex(PATH_CARD_GOLD if gold else PATH_CARD_WOOD)
	if tex != null:
		return _make_9slice(tex, 20, 20, 20, 20, 14, 14, 14, 14)
	return PopuhovoTheme.make_birch_box(14, 14)


func _style_gold_button(btn: Button, font_size: int = 13, min_sz: Vector2 = Vector2(140.0, 36.0)) -> void:
	btn.custom_minimum_size = min_sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", Color("#2D1404"))
	btn.add_theme_color_override("font_hover_color", Color("#1C0B02"))
	btn.add_theme_color_override("font_pressed_color", Color("#2D1404"))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.97, 0.78, 0.72))
	btn.add_theme_constant_override("outline_size", 1)
	var t_norm: Texture2D = _get_cached_tex(PATH_BTN_GOLD_NORMAL)
	var t_hov: Texture2D = _get_cached_tex(PATH_BTN_GOLD_HOVER)
	if t_norm != null:
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 10, 10, 8, 8, 10, 10, 5, 5))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_norm, 10, 10, 8, 8, 10, 10, 6, 4))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 10, 10, 8, 8, 10, 10, 5, 5))


func _style_parchment_button(btn: Button, font_size: int = 13, min_sz: Vector2 = Vector2(120.0, 36.0)) -> void:
	btn.custom_minimum_size = min_sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color("#261004"))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_constant_override("outline_size", 0)
	var t_norm: Texture2D = _get_cached_tex(PATH_BTN_PARCH_NORMAL)
	var t_hov: Texture2D = _get_cached_tex(PATH_BTN_PARCH_HOVER)
	if t_norm != null:
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 10, 10, 8, 8, 10, 10, 5, 5))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_norm, 10, 10, 8, 8, 10, 10, 6, 4))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 10, 10, 8, 8, 10, 10, 5, 5))


func _make_inset_box(bg_col: Color, border_col: Color, pad_x: int = 10, pad_y: int = 7) -> StyleBoxFlat:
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


# ==============================================================================
# LIFECYCLE
# ==============================================================================

func _init() -> void:
	name = "DonWorkshopModal"
	layer = 62
	visible = false


func _ready() -> void:
	layer = 62
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_init_default_melody()
	_build_ui()

	if not EventBus.don_workshop_requested.is_connected(open_modal):
		EventBus.don_workshop_requested.connect(open_modal)
	if not EventBus.canon_expansion_updated.is_connected(_on_canon_updated):
		EventBus.canon_expansion_updated.connect(_on_canon_updated)
	if not EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.connect(close_modal)
	if not EventBus.game_loaded.is_connected(_on_state_reset):
		EventBus.game_loaded.connect(_on_state_reset)
	if not EventBus.new_game_started.is_connected(_on_state_reset):
		EventBus.new_game_started.connect(_on_state_reset)

	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_sync_layout):
		vp.size_changed.connect(_sync_layout)
	call_deferred("_sync_layout")


func _exit_tree() -> void:
	if EventBus.don_workshop_requested.is_connected(open_modal):
		EventBus.don_workshop_requested.disconnect(open_modal)
	if EventBus.canon_expansion_updated.is_connected(_on_canon_updated):
		EventBus.canon_expansion_updated.disconnect(_on_canon_updated)
	if EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.disconnect(close_modal)
	if EventBus.game_loaded.is_connected(_on_state_reset):
		EventBus.game_loaded.disconnect(_on_state_reset)
	if EventBus.new_game_started.is_connected(_on_state_reset):
		EventBus.new_game_started.disconnect(_on_state_reset)
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_sync_layout):
		vp.size_changed.disconnect(_sync_layout)


func _init_default_melody() -> void:
	_music_grid.clear()
	for s: int in range(MUSIC_STEPS):
		var col: Array[bool] = [false, false, false, false, false]
		_music_grid.append(col)
	# Warm cheerful starter pentatonic tune (C5 - E5 - G5 - A5 - G5 - E5 - D5 - C5)
	var starter: Array[int] = [0, 2, 3, 4, 3, 2, 1, 0]
	for s: int in range(MUSIC_STEPS):
		_music_grid[s][starter[s]] = true


# ==============================================================================
# PUBLIC API
# ==============================================================================

func is_modal_open() -> bool:
	return visible


func _on_canon_updated() -> void:
	if visible:
		_refresh()


func open_modal() -> void:
	var was_open: bool = visible
	visible = true
	if not was_open:
		AudioSystem.play_page_turn()
	AudioSystem.set_music_override("don_workshop")
	_sync_layout()
	_refresh()
	EventBus.ui_modal_changed.emit(true)


func close_modal() -> void:
	if not visible:
		return
	_stop_music_box_playback()
	visible = false
	AudioSystem.set_music_override("")
	AudioSystem.play_ui_click()
	var ui_layer: Node = _find_ui_layer()
	if ui_layer != null:
		PopuhovoTheme.sync_modal_lock(ui_layer)
	else:
		EventBus.ui_modal_changed.emit(false)


func select_tab(tab_idx: int) -> void:
	var clamped: int = clampi(tab_idx, 0, TAB_TITLES.size() - 1)
	if clamped != 0 and _is_playing_box:
		_stop_music_box_playback()
	_active_tab = clamped
	if _don_speech_lbl != null:
		_don_speech_lbl.text = DON_TAB_LINES[_active_tab]
	_refresh_tabs()


func _find_ui_layer() -> Node:
	var p: Node = get_parent()
	if p != null and p.name == "UILayer":
		return p
	var tree: SceneTree = get_tree()
	if tree != null and tree.root != null:
		return tree.root.get_node_or_null("Main/UILayer")
	return null


func _on_state_reset() -> void:
	_stop_music_box_playback()
	_soap_pops_done = 0
	_soap_just_cleaned_timer = 0.0
	if visible:
		_refresh()


func _sync_layout() -> void:
	if _book == null:
		return
	var vp: Viewport = get_viewport()
	if vp == null:
		return
	var vp_size: Vector2 = vp.get_visible_rect().size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		return
	var target_w: float = minf(BASE_MODAL_SIZE.x, maxf(760.0, vp_size.x - 36.0))
	var target_h: float = minf(BASE_MODAL_SIZE.y, maxf(500.0, vp_size.y - 36.0))
	_book.custom_minimum_size = Vector2(target_w, target_h)
	_book.size = Vector2(target_w, target_h)


# ==============================================================================
# INPUT & PROCESS LOOP
# ==============================================================================

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_ESCAPE or event.is_action_pressed("toggle_pause"):
				get_viewport().set_input_as_handled()
				close_modal()
				return


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if ke.pressed and not ke.echo and (ke.keycode == KEY_ESCAPE or event.is_action_pressed("toggle_pause")):
			get_viewport().set_input_as_handled()
			close_modal()
			return
	if event is InputEventKey or event is InputEventMouseButton:
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not visible:
		return

	# Music box live sequencer playback
	if _is_playing_box:
		_play_step_timer -= delta
		if _play_step_timer <= 0.0:
			_play_step_idx += 1
			if _play_step_idx >= MUSIC_STEPS:
				_stop_music_box_playback()
			else:
				_play_step_timer = STEP_PLAY_INTERVAL
				_play_music_step(_play_step_idx)
				_refresh_music_grid_visuals()

	# Soap trap clean celebration timer
	if _soap_just_cleaned_timer > 0.0:
		_soap_just_cleaned_timer = maxf(0.0, _soap_just_cleaned_timer - delta)
		if _soap_just_cleaned_timer <= 0.0 and _soap_pops_done == 0 and _soap_preview != null:
			_soap_preview.stage = 0

	# Animate active station preview canvas
	if _active_tab == 1 and _train_preview != null:
		_train_preview.step(delta)
	elif _active_tab == 2 and _soap_preview != null:
		_soap_preview.step(delta)
	elif _active_tab == 3 and _mill_preview != null:
		_mill_preview.step(delta)


# ==============================================================================
# UI CONSTRUCTION
# ==============================================================================

func _build_ui() -> void:
	_root_ctrl = Control.new()
	_root_ctrl.name = "DonWorkshopRoot"
	_root_ctrl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root_ctrl.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root_ctrl)

	_scrim = ColorRect.new()
	_scrim.name = "BackdropScrim"
	_scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_scrim.color = Color(0.06, 0.035, 0.02, 0.66)
	_scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	_scrim.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			var mb: InputEventMouseButton = ev as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				get_viewport().set_input_as_handled()
				close_modal()
	)
	_root_ctrl.add_child(_scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_ctrl.add_child(center)

	_book = PanelContainer.new()
	_book.name = "DonWorkshopBook"
	_book.custom_minimum_size = BASE_MODAL_SIZE
	_book.mouse_filter = Control.MOUSE_FILTER_STOP
	_book.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_book.add_theme_stylebox_override("panel", _make_outer_panel_style())
	center.add_child(_book)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 8)
	_book.add_child(root_vbox)

	# 1. Header Banner with Don's Framed Portrait & Close Button
	root_vbox.add_child(_build_header_banner())

	# 2. 4-Station Tab Bar
	root_vbox.add_child(_build_tab_bar())

	# 3. Main Station Content Host
	var content_host := Control.new()
	content_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_host.mouse_filter = Control.MOUSE_FILTER_PASS
	root_vbox.add_child(content_host)

	var p0: Control = _build_music_box_tab()
	var p1: Control = _build_pumpkin_train_tab()
	var p2: Control = _build_soap_trap_tab()
	var p3: Control = _build_watermill_tab()
	_tab_panels = [p0, p1, p2, p3]
	for p: Control in _tab_panels:
		p.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		content_host.add_child(p)

	select_tab(0)
	_refresh()


func _build_header_banner() -> PanelContainer:
	var banner := PanelContainer.new()
	banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	banner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var t_bg: Texture2D = _get_cached_tex(PATH_BANNER_BG)
	if t_bg != null:
		banner.add_theme_stylebox_override("panel", _make_9slice(t_bg, 18, 18, 14, 14, 14, 14, 8, 8))
	else:
		banner.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(14, 8))

	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 12)
	banner.add_child(row)

	# Framed Portrait of Inventor Don (76x70 gold medallion matching 68x64 bust proportion)
	var port_root := Control.new()
	port_root.custom_minimum_size = Vector2(76.0, 70.0)
	port_root.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	port_root.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	port_root.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			var mb: InputEventMouseButton = ev as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				AudioSystem.play_flute_note(783.99, 0.24, 0.18)
				if _don_speech_lbl != null:
					_don_speech_lbl.text = "«Хе-хе! Мои очки всегда блестят, когда рождается новая задумка!»"
	)
	row.add_child(port_root)

	var port_bg := ColorRect.new()
	port_bg.position = Vector2(4.0, 4.0)
	port_bg.size = Vector2(68.0, 62.0)
	port_bg.color = Color("#f2e4c4")
	port_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	port_root.add_child(port_bg)

	var port_clip := Control.new()
	port_clip.position = Vector2(4.0, 4.0)
	port_clip.size = Vector2(68.0, 62.0)
	port_clip.clip_contents = true
	port_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	port_root.add_child(port_clip)

	var port_img := TextureRect.new()
	port_img.texture = _get_cached_tex(PATH_PORTRAIT_DON)
	port_img.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	port_img.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	port_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	port_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	port_img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	port_clip.add_child(port_img)

	var port_frame := TextureRect.new()
	port_frame.texture = _get_cached_tex(PATH_PORTRAIT_FRAME_GOLD)
	port_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	port_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	port_frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	port_frame.stretch_mode = TextureRect.STRETCH_SCALE
	port_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	port_root.add_child(port_frame)

	# Center title, speech line & live counter strip
	var info_col := VBoxContainer.new()
	info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info_col.add_theme_constant_override("separation", 2)
	row.add_child(info_col)

	var title_lbl: Label = PopuhovoTheme.make_label(
		"Мастерская изобретателя Дона",
		19,
		Color("#FFF7DE"),
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	info_col.add_child(title_lbl)

	_don_speech_lbl = PopuhovoTheme.make_label(
		DON_TAB_LINES[0],
		12,
		Color("#F2DFBA"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false
	)
	_don_speech_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_col.add_child(_don_speech_lbl)

	_stats_strip_lbl = PopuhovoTheme.make_label(
		"♪ Шкатулок: 0  ·  ★ Поездок: 0  ·  ✦ Трепухов отмыто: 0  ·  ♥ Муки: 0",
		11,
		Color("#FFE070"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	info_col.add_child(_stats_strip_lbl)

	# Close button
	var close_btn := Button.new()
	close_btn.text = "Закрыть [Esc]"
	_style_parchment_button(close_btn, 13, Vector2(124.0, 38.0))
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(close_modal)
	row.add_child(close_btn)

	return banner


func _build_tab_bar() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 7)
	_tab_buttons.clear()

	for i: int in range(TAB_TITLES.size()):
		var btn := Button.new()
		btn.text = TAB_TITLES[i]
		btn.icon = _get_cached_tex(TAB_ICONS[i])
		btn.expand_icon = true
		btn.add_theme_constant_override("icon_max_width", 22)
		btn.add_theme_constant_override("h_separation", 6)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_parchment_button(btn, 13, Vector2(140.0, 38.0))
		var idx_cap: int = i
		btn.pressed.connect(func() -> void:
			AudioSystem.play_ui_click()
			select_tab(idx_cap)
		)
		row.add_child(btn)
		_tab_buttons.append(btn)

	return row


# ==============================================================================
# TAB 0: «Шкатулка пушистых мелодий» (8-Step x 5-Note Music Box Composer)
# ==============================================================================

func _build_music_box_tab() -> Control:
	var hbox := HBoxContainer.new()
	hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hbox.add_theme_constant_override("separation", 10)

	# Left Card: Golden brass 8x5 Music Box Pin Grid
	var grid_card := PanelContainer.new()
	grid_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	grid_card.add_theme_stylebox_override("panel", _make_card_style(true))
	hbox.add_child(grid_card)

	var gvbox := VBoxContainer.new()
	gvbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gvbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gvbox.add_theme_constant_override("separation", 6)
	grid_card.add_child(gvbox)

	var grid_hdr := HBoxContainer.new()
	grid_hdr.add_theme_constant_override("separation", 6)
	gvbox.add_child(grid_hdr)

	var g_title: Label = PopuhovoTheme.make_label(
		"♪ Шкатулка пушистых мелодий",
		16,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	g_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid_hdr.add_child(g_title)

	var g_hint: Label = PopuhovoTheme.make_label(
		"Нажимай на латунные штифты",
		11,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_RIGHT,
		false
	)
	grid_hdr.add_child(g_hint)

	# Brass Cylinder Grid Box
	var cylinder_box := PanelContainer.new()
	cylinder_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cylinder_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cylinder_box.add_theme_stylebox_override("panel", _make_inset_box(Color("#2d1b10", 0.94), Color("#c8973a", 0.92), 8, 8))
	gvbox.add_child(cylinder_box)

	var matrix_vbox := VBoxContainer.new()
	matrix_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	matrix_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	matrix_vbox.add_theme_constant_override("separation", 5)
	cylinder_box.add_child(matrix_vbox)

	# Top Step Indicator Row (1..8)
	var step_row := HBoxContainer.new()
	step_row.add_theme_constant_override("separation", 5)
	matrix_vbox.add_child(step_row)

	var corner_spacer := Label.new()
	corner_spacer.text = "Нота"
	corner_spacer.custom_minimum_size = Vector2(54.0, 22.0)
	corner_spacer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	corner_spacer.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	corner_spacer.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	corner_spacer.add_theme_font_size_override("font_size", 11)
	corner_spacer.add_theme_color_override("font_color", Color("#d8bc88"))
	step_row.add_child(corner_spacer)

	_step_headers.clear()
	_step_header_lbls.clear()
	for s: int in range(MUSIC_STEPS):
		var sp_panel := PanelContainer.new()
		sp_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sp_panel.custom_minimum_size = Vector2(44.0, 22.0)
		sp_panel.add_theme_stylebox_override("panel", _make_inset_box(Color("#3d2516"), Color("#78562b"), 2, 1))
		step_row.add_child(sp_panel)

		var slbl: Label = PopuhovoTheme.make_label(str(s + 1), 11, Color("#e8d4ad"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
		sp_panel.add_child(slbl)
		_step_headers.append(sp_panel)
		_step_header_lbls.append(slbl)

	# Initialize 8x5 button storage
	_pin_buttons.clear()
	for s: int in range(MUSIC_STEPS):
		var col_btns: Array[Button] = [null, null, null, null, null]
		_pin_buttons.append(col_btns)

	# 5 Note Rows (top = A5 highest pitch down to bottom = C5 lowest pitch)
	for display_row: int in range(NOTE_FREQS.size() - 1, -1, -1):
		var note_idx: int = display_row
		var row_hbox := HBoxContainer.new()
		row_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		row_hbox.add_theme_constant_override("separation", 5)
		matrix_vbox.add_child(row_hbox)

		var note_lbl: Label = PopuhovoTheme.make_label(
			"%s %s" % [NOTE_NAMES[note_idx], NOTE_CODES[note_idx]],
			11,
			Color("#ffeaad"),
			HORIZONTAL_ALIGNMENT_CENTER,
			false,
			true
		)
		note_lbl.custom_minimum_size = Vector2(54.0, 32.0)
		row_hbox.add_child(note_lbl)

		for s: int in range(MUSIC_STEPS):
			var pin_btn := Button.new()
			pin_btn.text = "·"
			pin_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			pin_btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
			pin_btn.custom_minimum_size = Vector2(44.0, 34.0)
			pin_btn.focus_mode = Control.FOCUS_NONE
			pin_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			pin_btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			pin_btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
			pin_btn.add_theme_font_size_override("font_size", 14)
			var cap_s: int = s
			var cap_n: int = note_idx
			pin_btn.pressed.connect(func() -> void: _on_music_pin_pressed(cap_s, cap_n))
			row_hbox.add_child(pin_btn)
			_pin_buttons[s][note_idx] = pin_btn

	_music_status_lbl = PopuhovoTheme.make_label(
		"Пентатоника Дона: любая комбинация штифтов звучит нежно и складно!",
		11,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT,
		false
	)
	gvbox.add_child(_music_status_lbl)

	# Right Card: Title, Controls & Saved Music Boxes
	var ctrl_card := PanelContainer.new()
	ctrl_card.custom_minimum_size = Vector2(262.0, 0.0)
	ctrl_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ctrl_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ctrl_card.add_theme_stylebox_override("panel", _make_card_style(false))
	hbox.add_child(ctrl_card)

	var cvbox := VBoxContainer.new()
	cvbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cvbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cvbox.add_theme_constant_override("separation", 5)
	ctrl_card.add_child(cvbox)

	var name_hdr: Label = PopuhovoTheme.make_label("Название мелодии:", 12, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	cvbox.add_child(name_hdr)

	_melody_title_edit = LineEdit.new()
	_melody_title_edit.text = RANDOM_MELODY_TITLES[0]
	_melody_title_edit.placeholder_text = "Введи название..."
	_melody_title_edit.max_length = 28
	_melody_title_edit.custom_minimum_size = Vector2(0.0, 30.0)
	_melody_title_edit.add_theme_font_override("font", PopuhovoTheme.get_body_font())
	_melody_title_edit.add_theme_font_size_override("font_size", 13)
	_melody_title_edit.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	_melody_title_edit.add_theme_stylebox_override("normal", _make_inset_box(Color("#fff9ea"), Color("#8d6134"), 8, 3))
	_melody_title_edit.add_theme_stylebox_override("focus", _make_inset_box(Color("#fffdf2"), Color("#c8973a"), 8, 3))
	cvbox.add_child(_melody_title_edit)

	_play_btn = Button.new()
	_play_btn.text = "♪ Послушать"
	_style_parchment_button(_play_btn, 13, Vector2(0.0, 32.0))
	_play_btn.pressed.connect(_on_toggle_play_music_box)
	cvbox.add_child(_play_btn)

	var rand_btn := Button.new()
	rand_btn.text = "✦ Случайная мелодия"
	_style_parchment_button(rand_btn, 13, Vector2(0.0, 32.0))
	rand_btn.pressed.connect(_on_randomize_melody)
	cvbox.add_child(rand_btn)

	var save_btn := Button.new()
	save_btn.text = "★ Собрать шкатулку!"
	_style_gold_button(save_btn, 14, Vector2(0.0, 36.0))
	save_btn.pressed.connect(_on_save_music_box)
	cvbox.add_child(save_btn)

	var saved_box := PanelContainer.new()
	saved_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	saved_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	saved_box.add_theme_stylebox_override("panel", _make_inset_box(Color("#f4e8ce", 0.94), Color("#b38b54", 0.85), 8, 6))
	cvbox.add_child(saved_box)

	var svbox := VBoxContainer.new()
	svbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	svbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	svbox.add_theme_constant_override("separation", 4)
	saved_box.add_child(svbox)

	_music_saved_count_lbl = PopuhovoTheme.make_label(
		"Собранные шкатулки: 0",
		12,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	svbox.add_child(_music_saved_count_lbl)

	_music_saved_list_box = VBoxContainer.new()
	_music_saved_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_music_saved_list_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_music_saved_list_box.add_theme_constant_override("separation", 3)
	svbox.add_child(_music_saved_list_box)

	return hbox


# ==============================================================================
# TAB 1: «Тыквенный паровозик»
# ==============================================================================

func _build_pumpkin_train_tab() -> Control:
	var hbox := HBoxContainer.new()
	hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hbox.add_theme_constant_override("separation", 12)

	# Left Showcase Card
	var left_card := PanelContainer.new()
	left_card.custom_minimum_size = Vector2(292.0, 0.0)
	left_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	left_card.add_theme_stylebox_override("panel", _make_card_style(true))
	hbox.add_child(left_card)

	var lvbox := VBoxContainer.new()
	lvbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lvbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lvbox.alignment = BoxContainer.ALIGNMENT_CENTER
	lvbox.add_theme_constant_override("separation", 10)
	left_card.add_child(lvbox)

	_train_preview = _TrainPreviewCanvas.new()
	_train_preview.train_tex = _get_cached_tex(PATH_PROP_TRAIN)
	_train_preview.loco_tex = _get_cached_tex(PATH_PROP_LOCO)
	_train_preview.wagon_tex = _get_cached_tex(PATH_PROP_WAGON)
	_train_preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lvbox.add_child(_train_preview)

	var cap_lbl: Label = PopuhovoTheme.make_label(
		"Тыквенный экспресс Попухово",
		14,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_CENTER,
		true
	)
	lvbox.add_child(cap_lbl)

	var rides_badge := PanelContainer.new()
	rides_badge.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 6))
	lvbox.add_child(rides_badge)

	_train_rides_lbl = PopuhovoTheme.make_label(
		"★ Поездок с ветерком: 0",
		13,
		PopuhovoTheme.GOLD_ACCENT,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	rides_badge.add_child(_train_rides_lbl)

	# Right Lore & Action Card
	var right_card := PanelContainer.new()
	right_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	right_card.add_theme_stylebox_override("panel", _make_card_style(false))
	hbox.add_child(right_card)

	var rvbox := VBoxContainer.new()
	rvbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rvbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rvbox.add_theme_constant_override("separation", 10)
	right_card.add_child(rvbox)

	var r_title: Label = PopuhovoTheme.make_label(
		"Железная дорога изобретателя Дона",
		18,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	rvbox.add_child(r_title)

	var lore_lbl: Label = PopuhovoTheme.make_label(
		"Дон смастерил крошечный паровозик из спелой золотой тыквы, латунной трубы и березовых шпал. Паровозик деловито пыхтит ягодным паром и катает пушистых гостей по замкнутому кольцу вокруг полянки Попухово.",
		13,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		false
	)
	lore_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rvbox.add_child(lore_lbl)

	var reward_box := PanelContainer.new()
	reward_box.add_theme_stylebox_override("panel", _make_inset_box(Color("#f7ebd0"), Color("#c39445"), 12, 8))
	rvbox.add_child(reward_box)

	var reward_lbl: Label = PopuhovoTheme.make_label(
		"★ За весёлую поездку: +10 пушёности  ·  +3 пуговки  ·  +3 к Короне",
		12,
		Color("#4a2408"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	reward_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	reward_box.add_child(reward_lbl)

	_train_feedback_lbl = PopuhovoTheme.make_label(
		"Котёл прогрет, латунный свисток блестит — можно отправляться в путь!",
		12,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT,
		false
	)
	_train_feedback_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_train_feedback_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rvbox.add_child(_train_feedback_lbl)

	var ride_btn := Button.new()
	ride_btn.text = "★ Прокатиться с ветерком!"
	_style_gold_button(ride_btn, 15, Vector2(260.0, 44.0))
	ride_btn.pressed.connect(_on_ride_pumpkin_train)
	rvbox.add_child(ride_btn)

	return hbox


# ==============================================================================
# TAB 2: «Мыльная ловушка» (3-Click Bubble-Pop Mini-Game)
# ==============================================================================

func _build_soap_trap_tab() -> Control:
	var hbox := HBoxContainer.new()
	hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hbox.add_theme_constant_override("separation", 12)

	# Left Showcase Card
	var left_card := PanelContainer.new()
	left_card.custom_minimum_size = Vector2(292.0, 0.0)
	left_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	left_card.add_theme_stylebox_override("panel", _make_card_style(true))
	hbox.add_child(left_card)

	var lvbox := VBoxContainer.new()
	lvbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lvbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lvbox.alignment = BoxContainer.ALIGNMENT_CENTER
	lvbox.add_theme_constant_override("separation", 10)
	left_card.add_child(lvbox)

	_soap_preview = _SoapTrapPreviewCanvas.new()
	_soap_preview.trap_tex = _get_cached_tex(PATH_PROP_SOAP_TRAP)
	_soap_preview.muddy_tex = _get_cached_tex(PATH_TREPUH_MUDDY)
	_soap_preview.soapy_tex = _get_cached_tex(PATH_TREPUH_SOAPY)
	_soap_preview.clean_tex = _get_cached_tex(PATH_TREPUH_CLEAN)
	_soap_preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lvbox.add_child(_soap_preview)

	var cap_lbl: Label = PopuhovoTheme.make_label(
		"Ароматная сиреневая пена",
		14,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_CENTER,
		true
	)
	lvbox.add_child(cap_lbl)

	var catch_badge := PanelContainer.new()
	catch_badge.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 6))
	lvbox.add_child(catch_badge)

	_soap_catches_lbl = PopuhovoTheme.make_label(
		"✦ Трепухов отмыто: 0",
		13,
		Color("#a8f2ff"),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	catch_badge.add_child(_soap_catches_lbl)

	# Right Mini-Game Card
	var right_card := PanelContainer.new()
	right_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	right_card.add_theme_stylebox_override("panel", _make_card_style(false))
	hbox.add_child(right_card)

	var rvbox := VBoxContainer.new()
	rvbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rvbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rvbox.add_theme_constant_override("separation", 9)
	right_card.add_child(rvbox)

	var r_title: Label = PopuhovoTheme.make_label(
		"Мыльная ловушка для трепухов",
		18,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	rvbox.add_child(r_title)

	var lore_lbl: Label = PopuhovoTheme.make_label(
		"Добрая ловушка Дона мягко подхватывает перемазанных в грязи трепухов в облако тёплой сиреневой пены и отмывает каждое пёрышко до блеска! Лопни 3 мыльных пузыря подряд, чтобы бережно умыть гостя.",
		13,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		false
	)
	lore_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rvbox.add_child(lore_lbl)

	# 3 Interactive Pastel Bubble-Pop Buttons
	var bub_box := PanelContainer.new()
	bub_box.add_theme_stylebox_override("panel", _make_inset_box(Color("#efe6fb"), Color("#997ac4"), 10, 8))
	rvbox.add_child(bub_box)

	var bub_vbox := VBoxContainer.new()
	bub_vbox.add_theme_constant_override("separation", 6)
	bub_box.add_child(bub_vbox)

	_soap_stage_lbl = PopuhovoTheme.make_label(
		"Пузырьки для умывания: 0 / 3",
		12,
		Color("#3e245c"),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	bub_vbox.add_child(_soap_stage_lbl)

	var bub_row := HBoxContainer.new()
	bub_row.alignment = BoxContainer.ALIGNMENT_CENTER
	bub_row.add_theme_constant_override("separation", 10)
	bub_vbox.add_child(bub_row)

	_soap_pop_btns.clear()
	var bubble_names: Array[String] = ["Сиреневый", "Лазурный", "Мятный"]
	for i: int in range(3):
		var bbtn := Button.new()
		bbtn.text = "✦ %s" % bubble_names[i]
		bbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_parchment_button(bbtn, 12, Vector2(110.0, 34.0))
		bbtn.pressed.connect(_on_soap_bubble_click)
		bub_row.add_child(bbtn)
		_soap_pop_btns.append(bbtn)

	_soap_feedback_lbl = PopuhovoTheme.make_label(
		"Награда за чистого трепуха: +14 пушёности · +6 пуговок · +4 к Короне",
		12,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT,
		false
	)
	_soap_feedback_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_soap_feedback_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rvbox.add_child(_soap_feedback_lbl)

	_soap_action_btn = Button.new()
	_soap_action_btn.text = "✦ Запустить мыльные пузыри!"
	_style_gold_button(_soap_action_btn, 14, Vector2(260.0, 42.0))
	_soap_action_btn.pressed.connect(_on_soap_bubble_click)
	rvbox.add_child(_soap_action_btn)

	return hbox


# ==============================================================================
# TAB 3: «Водяная мельница»
# ==============================================================================

func _build_watermill_tab() -> Control:
	var hbox := HBoxContainer.new()
	hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hbox.add_theme_constant_override("separation", 12)

	# Left Showcase Card
	var left_card := PanelContainer.new()
	left_card.custom_minimum_size = Vector2(292.0, 0.0)
	left_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	left_card.add_theme_stylebox_override("panel", _make_card_style(true))
	hbox.add_child(left_card)

	var lvbox := VBoxContainer.new()
	lvbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lvbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lvbox.alignment = BoxContainer.ALIGNMENT_CENTER
	lvbox.add_theme_constant_override("separation", 10)
	left_card.add_child(lvbox)

	_mill_preview = _WatermillPreviewCanvas.new()
	_mill_preview.mill_tex = _get_cached_tex(PATH_PROP_WATERMILL)
	_mill_preview.wheel_tex = _get_cached_tex(PATH_PROP_WATERWHEEL)
	_mill_preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lvbox.add_child(_mill_preview)

	var cap_lbl: Label = PopuhovoTheme.make_label(
		"Речная мельница у полянки",
		14,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_CENTER,
		true
	)
	lvbox.add_child(cap_lbl)

	var flour_badge := PanelContainer.new()
	flour_badge.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 6))
	lvbox.add_child(flour_badge)

	_mill_flour_lbl = PopuhovoTheme.make_label(
		"♥ Мешочков муки смолото: 0",
		13,
		PopuhovoTheme.GOLD_ACCENT,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	flour_badge.add_child(_mill_flour_lbl)

	# Right Lore & Grind Action Card
	var right_card := PanelContainer.new()
	right_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	right_card.add_theme_stylebox_override("panel", _make_card_style(false))
	hbox.add_child(right_card)

	var rvbox := VBoxContainer.new()
	rvbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rvbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rvbox.add_theme_constant_override("separation", 10)
	right_card.add_child(rvbox)

	var r_title: Label = PopuhovoTheme.make_label(
		"Водяная мельница Дона",
		18,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	rvbox.add_child(r_title)

	var lore_lbl: Label = PopuhovoTheme.make_label(
		"Широкое дубовое колесо крутится от лесного ручья и перетирает сушёные пух-ягоды в нежную сладкую муку. Из неё в пекарне Попухово пекут самые пышные булочки и румяные пироги!",
		13,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		false
	)
	lore_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rvbox.add_child(lore_lbl)

	var reward_box := PanelContainer.new()
	reward_box.add_theme_stylebox_override("panel", _make_inset_box(Color("#f7ebd0"), Color("#c39445"), 12, 8))
	rvbox.add_child(reward_box)

	var rew_row := HBoxContainer.new()
	rew_row.add_theme_constant_override("separation", 8)
	reward_box.add_child(rew_row)

	var b_ico := TextureRect.new()
	b_ico.texture = _get_cached_tex(PATH_ICON_BERRY)
	b_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	b_ico.custom_minimum_size = Vector2(20.0, 20.0)
	b_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	b_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rew_row.add_child(b_ico)

	var btn_ico := TextureRect.new()
	btn_ico.texture = _get_cached_tex(PATH_ICON_BUTTON)
	btn_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn_ico.custom_minimum_size = Vector2(20.0, 20.0)
	btn_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	btn_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rew_row.add_child(btn_ico)

	var reward_lbl: Label = PopuhovoTheme.make_label(
		"За каждый помол: +1 пух-ягода  ·  +4 пуговки  ·  +2 к Короне",
		12,
		Color("#4a2408"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	reward_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reward_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rew_row.add_child(reward_lbl)

	_mill_feedback_lbl = PopuhovoTheme.make_label(
		"Жернова наготове, ручей журчит ровно — засыпай зёрнышки и ягоды!",
		12,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT,
		false
	)
	_mill_feedback_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mill_feedback_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rvbox.add_child(_mill_feedback_lbl)

	var grind_btn := Button.new()
	grind_btn.text = "★ Смолоть мешочек муки"
	_style_gold_button(grind_btn, 15, Vector2(260.0, 44.0))
	grind_btn.pressed.connect(_on_grind_watermill_flour)
	rvbox.add_child(grind_btn)

	return hbox


# ==============================================================================
# INTERACTION HANDLERS
# ==============================================================================

func _on_music_pin_pressed(step_idx: int, note_idx: int) -> void:
	if step_idx < 0 or step_idx >= MUSIC_STEPS:
		return
	if note_idx < 0 or note_idx >= NOTE_FREQS.size():
		return
	var cur: bool = bool(_music_grid[step_idx][note_idx])
	_music_grid[step_idx][note_idx] = not cur
	var freq: float = NOTE_FREQS[note_idx]
	AudioSystem.play_flute_note(freq, 0.24, 0.22)
	_refresh_music_grid_visuals()


func _play_music_step(step_idx: int) -> void:
	if step_idx < 0 or step_idx >= MUSIC_STEPS:
		return
	var played_any: bool = false
	for note_idx: int in range(NOTE_FREQS.size()):
		if bool(_music_grid[step_idx][note_idx]):
			AudioSystem.play_flute_note(NOTE_FREQS[note_idx], 0.24, 0.22)
			played_any = true
	if not played_any:
		AudioSystem.play_ui_click()


func _on_toggle_play_music_box() -> void:
	if _is_playing_box:
		_stop_music_box_playback()
		return
	_is_playing_box = true
	_play_step_idx = 0
	_play_step_timer = STEP_PLAY_INTERVAL
	_play_music_step(0)
	if _play_btn != null:
		_play_btn.text = "Остановить"
	_refresh_music_grid_visuals()


func _stop_music_box_playback() -> void:
	_is_playing_box = false
	_play_step_idx = -1
	_play_step_timer = 0.0
	if _play_btn != null:
		_play_btn.text = "♪ Послушать"
	_refresh_music_grid_visuals()


func _on_randomize_melody() -> void:
	_stop_music_box_playback()
	var prev_note: int = randi() % NOTE_FREQS.size()
	for s: int in range(MUSIC_STEPS):
		for n: int in range(NOTE_FREQS.size()):
			_music_grid[s][n] = false
		var delta_n: int = (randi() % 3) - 1
		var chosen: int = clampi(prev_note + delta_n, 0, NOTE_FREQS.size() - 1)
		if randf() < 0.28:
			chosen = randi() % NOTE_FREQS.size()
		_music_grid[s][chosen] = true
		if s == 0 or s == 4 or s == 7:
			var harmony: int = (chosen + 2) % NOTE_FREQS.size()
			if randf() < 0.45:
				_music_grid[s][harmony] = true
		prev_note = chosen

	if _melody_title_edit != null:
		_melody_title_edit.text = RANDOM_MELODY_TITLES[randi() % RANDOM_MELODY_TITLES.size()]
	AudioSystem.play_flute_melody([523.25, 659.25, 783.99], 0.09)
	if _music_status_lbl != null:
		_music_status_lbl.text = "✦ Новая узорная мелодия готова — нажми «Послушать»!"
	_refresh_music_grid_visuals()


func _collect_serialized_notes() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for s: int in range(MUSIC_STEPS):
		var step_notes: Array[int] = []
		var step_freqs: Array[float] = []
		for n: int in range(NOTE_FREQS.size()):
			if bool(_music_grid[s][n]):
				step_notes.append(n)
				step_freqs.append(NOTE_FREQS[n])
		out.append({
			"step": s,
			"indices": step_notes,
			"freqs": step_freqs,
		})
	return out


func _on_save_music_box() -> void:
	_stop_music_box_playback()
	var title_str: String = "Мелодия Попухово"
	if _melody_title_edit != null:
		var cleaned: String = _melody_title_edit.text.strip_edges()
		if not cleaned.is_empty():
			title_str = cleaned

	var notes_payload: Array[Dictionary] = _collect_serialized_notes()
	var has_any_pin: bool = false
	for item: Dictionary in notes_payload:
		var idxs_v: Variant = item.get("indices", [])
		if idxs_v is Array and not (idxs_v as Array).is_empty():
			has_any_pin = true
			break
	if not has_any_pin:
		_music_grid[0][0] = true
		_music_grid[2][2] = true
		_music_grid[4][3] = true
		_music_grid[6][4] = true
		notes_payload = _collect_serialized_notes()

	FluffSystem.record_don_activity("music_box", {
		"title": title_str,
		"notes": notes_payload,
	})
	AudioSystem.play_celebrate_chord()
	EventBus.toast_message.emit("♪ Собрана шкатулка «%s»! (+12 пушёности, +5 пуговок)" % title_str)
	if _don_speech_lbl != null:
		_don_speech_lbl.text = "«Великолепно! Шкатулка «%s» звучит так уютно, что даже трепухи улыбаются!»" % title_str
	if _music_status_lbl != null:
		_music_status_lbl.text = "✓ Шкатулка «%s» добавлена в коллекцию Дона!" % title_str
	_refresh()


func _load_saved_music_box(box_entry: Dictionary) -> void:
	_stop_music_box_playback()
	for s: int in range(MUSIC_STEPS):
		for n: int in range(NOTE_FREQS.size()):
			_music_grid[s][n] = false

	var notes_v: Variant = box_entry.get("notes", [])
	if notes_v is Array:
		var notes_arr: Array = notes_v as Array
		for i: int in range(mini(MUSIC_STEPS, notes_arr.size())):
			var entry_v: Variant = notes_arr[i]
			if entry_v is Dictionary:
				var d: Dictionary = entry_v as Dictionary
				var st: int = clampi(int(d.get("step", i)), 0, MUSIC_STEPS - 1)
				var idxs_v: Variant = d.get("indices", [])
				if idxs_v is Array:
					for n_v: Variant in (idxs_v as Array):
						var ni: int = int(n_v)
						if ni >= 0 and ni < NOTE_FREQS.size():
							_music_grid[st][ni] = true
			elif entry_v is int or entry_v is float:
				var ni2: int = clampi(int(entry_v), 0, NOTE_FREQS.size() - 1)
				_music_grid[i][ni2] = true

	var box_title: String = str(box_entry.get("title", "Мелодия Попухово"))
	if _melody_title_edit != null:
		_melody_title_edit.text = box_title
	_refresh_music_grid_visuals()
	_on_toggle_play_music_box()


func _on_ride_pumpkin_train() -> void:
	FluffSystem.record_don_activity("train_ride")
	AudioSystem.play_flute_melody([587.33, 739.99, 880.0], 0.14)
	if _train_preview != null:
		_train_preview.trigger_boost()
	EventBus.toast_message.emit("★ Чух-чух! Ты прокатился на тыквенном паровозике Дона! (+10 пушёности, +3 пуговки)")
	if _don_speech_lbl != null:
		_don_speech_lbl.text = "«Чух-чух! Свисток звенит на весь луг — тыквенный экспресс мчится полным ходом!»"
	if _train_feedback_lbl != null:
		_train_feedback_lbl.text = "✓ Поездка №%d прошла с ветерком! (+10 пушёности, +3 пуговки, +3 к Короне)" % FluffSystem.don_train_rides
	_refresh()


func _on_soap_bubble_click() -> void:
	AudioSystem.play_bubble_pop()
	_soap_pops_done += 1
	if _soap_preview != null:
		_soap_preview.stage = mini(_soap_pops_done, 3)

	if _soap_pops_done < 3:
		if _soap_feedback_lbl != null:
			_soap_feedback_lbl.text = "✦ Хлоп! Сиреневая пена окутывает трепуха — осталось лопнуть ещё %d!" % (3 - _soap_pops_done)
		if _don_speech_lbl != null:
			_don_speech_lbl.text = "«Отлично! Ещё чуточку ароматной пены — и трепух станет чистым пушистиком!»"
		_refresh_soap_controls()
		return

	# Completed 3 quick bubble-pop clicks -> stray Trepuh washed spotless!
	_soap_pops_done = 0
	_soap_just_cleaned_timer = 2.6
	if _soap_preview != null:
		_soap_preview.stage = 3
	FluffSystem.record_don_activity("soap_trap")
	AudioSystem.play_wash_splash()
	EventBus.toast_message.emit("✦ Мыльная ловушка Дона отмыла заблудившегося трепуха до блеска! (+14 пушёности, +6 пуговок)")
	if _don_speech_lbl != null:
		_don_speech_lbl.text = "«Чистота и сиреневый аромат! Ещё один трепух снова сияет пушистостью!»"
	if _soap_feedback_lbl != null:
		_soap_feedback_lbl.text = "✓ Трепух отмыт до сияния! (+14 пушёности, +6 пуговок, +4 к Короне)"
	_refresh()


func _on_grind_watermill_flour() -> void:
	FluffSystem.record_don_activity("watermill")
	AudioSystem.play_pickup()
	AudioSystem.play_flute_note(659.25, 0.22, 0.16)
	if _mill_preview != null:
		_mill_preview.trigger_grind_boost()
	EventBus.toast_message.emit("★ Мельница Дона смолола мешочек ягодной муки! (+1 пух-ягода, +4 пуговки)")
	if _don_speech_lbl != null:
		_don_speech_lbl.text = "«Ах, какой запах! Свежий мешочек сладкой ягодной муки уже готов для пекарни!»"
	if _mill_feedback_lbl != null:
		_mill_feedback_lbl.text = "✓ Смолот мешочек №%d! (+1 пух-ягода, +4 пуговки, +2 к Короне)" % FluffSystem.don_watermill_flour
	_refresh()


# ==============================================================================
# REFRESH VIEWS
# ==============================================================================

func _refresh() -> void:
	if _stats_strip_lbl != null:
		_stats_strip_lbl.text = "♪ Шкатулок: %d  ·  ★ Поездок: %d  ·  ✦ Трепухов отмыто: %d  ·  ♥ Муки: %d" % [
			FluffSystem.don_music_boxes.size(),
			FluffSystem.don_train_rides,
			FluffSystem.don_soap_trap_catches,
			FluffSystem.don_watermill_flour,
		]
	_refresh_tabs()
	_refresh_music_grid_visuals()
	_refresh_saved_music_boxes()
	if _train_rides_lbl != null:
		_train_rides_lbl.text = "★ Поездок с ветерком: %d" % FluffSystem.don_train_rides
	if _soap_catches_lbl != null:
		_soap_catches_lbl.text = "✦ Трепухов отмыто: %d" % FluffSystem.don_soap_trap_catches
	_refresh_soap_controls()
	if _mill_flour_lbl != null:
		_mill_flour_lbl.text = "♥ Мешочков муки смолото: %d" % FluffSystem.don_watermill_flour


func _refresh_tabs() -> void:
	for i: int in range(_tab_panels.size()):
		_tab_panels[i].visible = (i == _active_tab)
	for i: int in range(_tab_buttons.size()):
		var btn: Button = _tab_buttons[i]
		if i == _active_tab:
			_style_gold_button(btn, 13, Vector2(140.0, 38.0))
		else:
			_style_parchment_button(btn, 13, Vector2(140.0, 38.0))


func _refresh_music_grid_visuals() -> void:
	var gold_norm_tex: Texture2D = _get_cached_tex(PATH_BTN_GOLD_NORMAL)
	var gold_hov_tex: Texture2D = _get_cached_tex(PATH_BTN_GOLD_HOVER)

	for s: int in range(MUSIC_STEPS):
		var is_cur_step: bool = _is_playing_box and (_play_step_idx == s)
		if s < _step_headers.size() and s < _step_header_lbls.size():
			var h_bg: Color = Color("#e0a938") if is_cur_step else Color("#3d2516")
			var h_rim: Color = Color("#fff3b0") if is_cur_step else Color("#78562b")
			_step_headers[s].add_theme_stylebox_override("panel", _make_inset_box(h_bg, h_rim, 2, 1))
			_step_header_lbls[s].add_theme_color_override("font_color", Color("#261002") if is_cur_step else Color("#e8d4ad"))

		if s >= _pin_buttons.size():
			continue
		for n: int in range(NOTE_FREQS.size()):
			var btn: Button = _pin_buttons[s][n] as Button
			if btn == null:
				continue
			var active: bool = bool(_music_grid[s][n])
			if active:
				btn.text = "♪"
				btn.add_theme_color_override("font_color", Color("#261002"))
				btn.add_theme_color_override("font_hover_color", Color("#180800"))
				if is_cur_step:
					var glow_sb: StyleBoxFlat = _make_inset_box(Color("#fff3a0"), Color("#ffffff"), 4, 2)
					glow_sb.set_border_width_all(2)
					btn.add_theme_stylebox_override("normal", glow_sb)
					btn.add_theme_stylebox_override("hover", glow_sb)
					btn.add_theme_stylebox_override("pressed", glow_sb)
				elif gold_norm_tex != null and gold_hov_tex != null:
					btn.add_theme_stylebox_override("normal", _make_9slice(gold_norm_tex, 8, 8, 6, 6, 4, 4, 2, 2))
					btn.add_theme_stylebox_override("hover", _make_9slice(gold_hov_tex, 8, 8, 6, 6, 4, 4, 2, 2))
					btn.add_theme_stylebox_override("pressed", _make_9slice(gold_norm_tex, 8, 8, 6, 6, 4, 4, 2, 2))
				else:
					var act_sb: StyleBoxFlat = _make_inset_box(Color("#e8b842"), Color("#fff0a6"), 4, 2)
					btn.add_theme_stylebox_override("normal", act_sb)
					btn.add_theme_stylebox_override("hover", act_sb)
					btn.add_theme_stylebox_override("pressed", act_sb)
			else:
				btn.text = "·"
				btn.add_theme_color_override("font_color", Color("#a98c68"))
				btn.add_theme_color_override("font_hover_color", Color("#ffe39a"))
				var bg_off: Color = Color("#573720") if is_cur_step else Color("#3d2517")
				var rim_off: Color = Color("#c8973a") if is_cur_step else Color("#664527")
				var off_sb: StyleBoxFlat = _make_inset_box(bg_off, rim_off, 4, 2)
				var off_hov: StyleBoxFlat = _make_inset_box(Color("#5c3a22"), Color("#c8973a"), 4, 2)
				btn.add_theme_stylebox_override("normal", off_sb)
				btn.add_theme_stylebox_override("hover", off_hov)
				btn.add_theme_stylebox_override("pressed", off_sb)


func _refresh_saved_music_boxes() -> void:
	var boxes: Array[Dictionary] = FluffSystem.don_music_boxes
	if _music_saved_count_lbl != null:
		_music_saved_count_lbl.text = "Собранные шкатулки: %d" % boxes.size()
	if _music_saved_list_box == null:
		return
	for ch: Node in _music_saved_list_box.get_children():
		_music_saved_list_box.remove_child(ch)
		ch.queue_free()

	if boxes.is_empty():
		var empty_lbl: Label = PopuhovoTheme.make_label(
			"Пока пусто — собери свою первую пушистую мелодию!",
			11,
			PopuhovoTheme.INK_MUTED,
			HORIZONTAL_ALIGNMENT_LEFT,
			false
		)
		empty_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_music_saved_list_box.add_child(empty_lbl)
		return

	# Show up to 2 most recently crafted music boxes with instant replay button
	var start_idx: int = maxi(0, boxes.size() - 2)
	for i: int in range(boxes.size() - 1, start_idx - 1, -1):
		var entry: Dictionary = boxes[i]
		var title_txt: String = str(entry.get("title", "Мелодия Попухово"))
		var b_btn := Button.new()
		b_btn.text = "♪ %s" % title_txt
		b_btn.clip_text = true
		b_btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		b_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_parchment_button(b_btn, 11, Vector2(0.0, 24.0))
		var captured_entry: Dictionary = entry.duplicate(true)
		b_btn.pressed.connect(func() -> void: _load_saved_music_box(captured_entry))
		_music_saved_list_box.add_child(b_btn)


func _refresh_soap_controls() -> void:
	if _soap_stage_lbl != null:
		if _soap_just_cleaned_timer > 0.0 and _soap_pops_done == 0:
			_soap_stage_lbl.text = "✓ Трепух чист и благоухает сиренью! (3 / 3)"
		else:
			_soap_stage_lbl.text = "Пузырьки для умывания: %d / 3" % _soap_pops_done

	var bubble_names: Array[String] = ["Сиреневый", "Лазурный", "Мятный"]
	for i: int in range(_soap_pop_btns.size()):
		var bbtn: Button = _soap_pop_btns[i]
		var popped: bool = i < _soap_pops_done
		if popped:
			bbtn.text = "✓ Хлоп!"
			_style_gold_button(bbtn, 12, Vector2(110.0, 34.0))
		else:
			bbtn.text = "✦ %s" % bubble_names[i]
			_style_parchment_button(bbtn, 12, Vector2(110.0, 34.0))

	if _soap_action_btn != null:
		match _soap_pops_done:
			0:
				_soap_action_btn.text = "✦ Запустить мыльные пузыри!"
			1:
				_soap_action_btn.text = "✦ Лопнуть пузырь! (1 / 3)"
			_:
				_soap_action_btn.text = "✦ Финальный пузырь! (2 / 3)"
