class_name PopuhovoTheme
extends RefCounted

## Shared ornate fairytale UI builders, storybook typography, and frameless Popushok portraits.

const UI_DIR := "res://assets/original/ui/"
const FONT_DISPLAY_PATH := "res://assets/original/fonts/Philosopher-Bold.ttf"
const FONT_BOLD_PATH := "res://assets/original/fonts/Philosopher-Bold.ttf"
const FONT_BODY_PATH := "res://assets/original/fonts/Kurale-Regular.ttf"
const FONT_SYMBOLS_PATH := "res://assets/original/fonts/NotoSansSymbols-UI.ttf"
const FONT_SYMBOLS2_PATH := "res://assets/original/fonts/NotoSansSymbols2-UI.ttf"

static var _display_font: Font
static var _bold_font: Font
static var _body_font: Font
static var _symbols_font: Font
static var _symbols2_font: Font
static var _scroll_theme: Theme

const INK_DARK := Color(0.13, 0.06, 0.02, 1.0)
const INK_MUTED := Color(0.36, 0.23, 0.14, 1.0)
const CREAM_LIGHT := Color(1.0, 0.97, 0.88, 1.0)
const GOLD_ACCENT := Color(0.99, 0.85, 0.38, 1.0)
const WARN_TEXT := Color(0.74, 0.22, 0.12, 1.0)

const PORTRAIT_MAP := {
	"player_baby": "portrait_player_baby.png",
	"player_gold": "portrait_player_gold.png",
	"snezhik": "portrait_snezhik.png",
	"royal_popuh": "portrait_royal_popuh.png",
	"trepuh_state": "portrait_trepuh.png",
	"wild_trepuh": "portrait_wild_trepuh.png",
	"mint_popuh": "portrait_mint_popuh.png",
	"gnezdyuh": "portrait_gnezdyuh.png",
	"solar_popuh": "portrait_solar_popuh.png",
	"fire_popuh": "portrait_fire_popuh.png",
	"strawberry_popuh": "portrait_strawberry_popuh.png",
	"lingon_popuh": "portrait_lingon_popuh.png",
	"blueberry_popuh": "portrait_blueberry_popuh.png",
	"healer_trepuh": "portrait_healer_trepuh.png",
	"healer_popuh": "portrait_healer_popuh.png",
	"marsh_popuh": "portrait_marsh_popuh.png",
	"snezhik_nostar": "portrait_snezhik_nostar.png",
	"bramble_trepuh": "portrait_bramble_trepuh.png",
	"plum_trepuh": "portrait_plum_trepuh.png",
	"bog_trepuh": "portrait_bog_trepuh.png",
	"pine_trepuh": "portrait_pine_trepuh.png",
	"sleepy_trepuh": "portrait_sleepy_trepuh.png",
	"grove_trepuh": "portrait_grove_trepuh.png",
	"bog_berry_trepuh": "portrait_bog_berry_trepuh.png",
	"swamp_master": "portrait_swamp_master.png",
	"swamp_master_happy": "portrait_swamp_master_happy.png",
	"swamp_master_coffee": "portrait_swamp_master_coffee.png",
	"swamp_master_mischief": "portrait_swamp_master_mischief.png",
	"larn": "portrait_larn.png",
	"larn_happy": "portrait_larn_happy.png",
	"larn_book": "portrait_larn_book.png",
	"larn_amused": "portrait_larn_amused.png",
	"otsi": "portrait_otsi.png",
	"otsi_happy": "portrait_otsi_happy.png",
	"otsi_pie": "portrait_otsi_pie.png",
	"otsi_dramatic": "portrait_otsi_dramatic.png",
	"otsi_crowned": "portrait_otsi_happy.png",
	"otsi_happy_crowned": "portrait_otsi_happy.png",
	"otsi_pie_crowned": "portrait_otsi_pie.png",
	"otsi_dramatic_crowned": "portrait_otsi_dramatic.png",
	"frost_elder": "portrait_frost_elder.png",
	"aurora_snezhik": "portrait_aurora_snezhik.png",
	"pine_snezhik": "portrait_pine_snezhik.png",
	"shustrik_trader": "portrait_shustrik_trader.png",
	"veseluh": "portrait_veseluh.png",
	"suetun": "portrait_suetun.png",
	"vnimun": "portrait_vnimun.png",
	"agent_puhpuher": "portrait_agent_puhpuher.png",
	"star_snezhik": "portrait_star_snezhik.png",
	"super_snezh": "portrait_super_snezh.png",
	"sea_popuh": "portrait_sea_popuh.png",
	"earth_popuh": "portrait_earth_popuh.png",
	"midnight_popuh": "portrait_midnight_popuh.png",
	"gribunchik": "portrait_gribunchik.png",
	"labyrinth_trepuh_king": "portrait_labyrinth_trepuh_king.png",
	"rain_popuh": "portrait_rain_popuh.png",
	"mnemo_popuh": "portrait_mnemo_popuh.png",
	"krasotun": "portrait_krasotun.png",
	"lunar_popuh": "portrait_lunar_popuh.png",
	"eclipse_popuh": "portrait_eclipse_popuh.png",
	"honey_popuh": "portrait_honey_popuh.png",
}


static func _make_font_with_fallback(path: String) -> Font:
	var base := load(path) as Font
	if _symbols_font == null and ResourceLoader.exists(FONT_SYMBOLS_PATH):
		_symbols_font = load(FONT_SYMBOLS_PATH) as Font
	if _symbols2_font == null and ResourceLoader.exists(FONT_SYMBOLS2_PATH):
		_symbols2_font = load(FONT_SYMBOLS2_PATH) as Font
	if base == null:
		return _symbols_font if _symbols_font != null else _symbols2_font
	var fv := FontVariation.new()
	fv.base_font = base
	var fbs: Array[Font] = []
	if _symbols_font != null:
		fbs.append(_symbols_font)
	if _symbols2_font != null:
		fbs.append(_symbols2_font)
	fv.fallbacks = fbs
	return fv


static func get_display_font() -> Font:
	if _display_font == null:
		_display_font = _make_font_with_fallback(FONT_DISPLAY_PATH)
	return _display_font


static func get_bold_font() -> Font:
	if _bold_font == null:
		_bold_font = _make_font_with_fallback(FONT_BOLD_PATH)
	return _bold_font


static func get_body_font() -> Font:
	if _body_font == null:
		_body_font = _make_font_with_fallback(FONT_BODY_PATH)
	return _body_font


static func get_portrait_path(species_id: String, override_acc: String = "") -> String:
	var key := species_id
	if species_id == "player_baby" and override_acc == "crown_gold":
		key = "player_gold"
	elif species_id == "snezhik" and override_acc == "none":
		key = "snezhik_nostar"
	var fname := str(PORTRAIT_MAP.get(key, "portrait_player_baby.png"))
	var full_path := "%s%s" % [UI_DIR, fname]
	if key in ["frost_elder", "aurora_snezhik", "pine_snezhik"]:
		if not ResourceLoader.exists(full_path) and not FileAccess.file_exists(ProjectSettings.globalize_path(full_path)):
			return "%sportrait_snezhik.png" % UI_DIR
	return full_path


static func make_birch_box(pad_x: int = 24, pad_y: int = 18) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load("%sui_hud_frame.png" % UI_DIR)
	s.texture_margin_left = 54
	s.texture_margin_right = 54
	s.texture_margin_top = 34
	s.texture_margin_bottom = 34
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	s.content_margin_left = maxi(pad_x + 8, 32)
	s.content_margin_right = maxi(pad_x + 8, 32)
	s.content_margin_top = maxi(pad_y + 8, 26)
	s.content_margin_bottom = maxi(pad_y + 8, 26)
	return s


static func make_birch_card_box(pad_x: int = 34, pad_y: int = 28) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load("%sui_hud_frame.png" % UI_DIR)
	s.texture_margin_left = 54
	s.texture_margin_right = 54
	s.texture_margin_top = 34
	s.texture_margin_bottom = 34
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	s.content_margin_left = maxi(pad_x, 34)
	s.content_margin_right = maxi(pad_x, 34)
	s.content_margin_top = maxi(pad_y, 28)
	s.content_margin_bottom = maxi(pad_y, 28)
	return s


static func make_dialogue_box(pad_x: int = 28, pad_y: int = 26) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load("%sui_dialogue_frame.png" % UI_DIR)
	s.texture_margin_left = 80
	s.texture_margin_right = 68
	s.texture_margin_top = 32
	s.texture_margin_bottom = 32
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	s.content_margin_left = maxi(pad_x + 10, 38)
	s.content_margin_right = maxi(pad_x + 10, 38)
	s.content_margin_top = maxi(pad_y + 10, 36)
	s.content_margin_bottom = maxi(pad_y + 10, 32)
	return s


static func make_wood_box(pad_x: int = 18, pad_y: int = 10) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load("%sui_panel_darkwood.png" % UI_DIR)
	s.texture_margin_left = 12
	s.texture_margin_right = 12
	s.texture_margin_top = 12
	s.texture_margin_bottom = 12
	s.content_margin_left = maxi(pad_x, 12)
	s.content_margin_right = maxi(pad_x, 12)
	s.content_margin_top = maxi(pad_y, 9)
	s.content_margin_bottom = maxi(pad_y, 9)
	return s


static func make_prompt_ribbon_box(pad_x: int = 44, pad_y: int = 10) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load("%sui_vn_prompt_bar.png" % UI_DIR)
	s.texture_margin_left = 50
	s.texture_margin_right = 50
	s.texture_margin_top = 15
	s.texture_margin_bottom = 15
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	s.content_margin_left = maxi(pad_x, 42)
	s.content_margin_right = maxi(pad_x + 4, 46)
	s.content_margin_top = maxi(pad_y, 9)
	s.content_margin_bottom = maxi(pad_y, 9)
	return s


static func make_keycap_badge_box() -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load("%sui_hud_pill_normal.png" % UI_DIR)
	s.texture_margin_left = 9
	s.texture_margin_right = 9
	s.texture_margin_top = 7
	s.texture_margin_bottom = 7
	s.modulate_color = Color(1.04, 0.93, 0.66, 1.0)
	s.content_margin_left = 9
	s.content_margin_right = 9
	s.content_margin_top = 3
	s.content_margin_bottom = 3
	return s


static func make_journal_box(pad_x: int = 34, pad_y: int = 28) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load("%sui_journal_spread.png" % UI_DIR)
	s.texture_margin_left = 54
	s.texture_margin_right = 54
	s.texture_margin_top = 34
	s.texture_margin_bottom = 34
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	s.content_margin_left = maxi(pad_x, 34)
	s.content_margin_right = maxi(pad_x, 34)
	s.content_margin_top = maxi(pad_y, 28)
	s.content_margin_bottom = maxi(pad_y, 28)
	return s


static func make_slot_style(active: bool = false) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load("%s%s" % [UI_DIR, "ui_slot_active.png" if active else "ui_slot_normal.png"])
	s.texture_margin_left = 12
	s.texture_margin_right = 12
	s.texture_margin_top = 12
	s.texture_margin_bottom = 12
	s.content_margin_left = 6
	s.content_margin_right = 6
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	return s


static func make_bar_styles(fill_filename: String) -> Dictionary:
	var bg := StyleBoxTexture.new()
	bg.texture = load("%sui_bar_bg.png" % UI_DIR)
	bg.texture_margin_left = 4
	bg.texture_margin_right = 4
	bg.texture_margin_top = 4
	bg.texture_margin_bottom = 4

	var fill := StyleBoxTexture.new()
	fill.texture = load("%s%s" % [UI_DIR, fill_filename])
	fill.texture_margin_left = 5
	fill.texture_margin_right = 5
	fill.texture_margin_top = 5
	fill.texture_margin_bottom = 5
	return {"bg": bg, "fill": fill}


static func make_button_style(state_file: String, pad_x: int = 30, pad_y: int = 10, compact: bool = false) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load("%s%s" % [UI_DIR, state_file])
	var is_compact_tex: bool = state_file.contains("compact") or (s.texture != null and s.texture.get_width() <= 64)
	if is_compact_tex:
		s.texture_margin_left = 14
		s.texture_margin_right = 14
		s.texture_margin_top = 12
		s.texture_margin_bottom = 14
	else:
		s.texture_margin_left = 30
		s.texture_margin_right = 30
		s.texture_margin_top = 12
		s.texture_margin_bottom = 14
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	if compact:
		s.content_margin_left = maxi(pad_x, 14)
		s.content_margin_right = maxi(pad_x, 14)
		s.content_margin_top = maxi(pad_y, 9)
		s.content_margin_bottom = maxi(pad_y + 1, 10)
	else:
		s.content_margin_left = maxi(pad_x, 28)
		s.content_margin_right = maxi(pad_x, 28)
		s.content_margin_top = maxi(pad_y, 10)
		s.content_margin_bottom = maxi(pad_y + 1, 11)
	return s


static func make_button(
	text: String,
	icon_path: String = "",
	font_size: int = 21,
	min_size: Vector2 = Vector2(104, 54),
	pad_x: int = 30,
	is_display: bool = false
) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(maxf(min_size.x, 88.0), maxf(min_size.y, 40.0))
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", get_display_font() if is_display else get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", Color(0.13, 0.06, 0.02, 1.0))
	btn.add_theme_color_override("font_hover_color", Color(0.08, 0.03, 0.01, 1.0))
	btn.add_theme_color_override("font_pressed_color", Color(0.14, 0.06, 0.02, 1.0))
	btn.add_theme_color_override("font_disabled_color", Color(0.32, 0.22, 0.14, 0.85))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.86, 0.45))
	btn.add_theme_constant_override("outline_size", 1)
	btn.add_theme_constant_override("h_separation", 6)
	var py := 10
	btn.add_theme_stylebox_override("normal", make_button_style("ui_btn_normal.png", pad_x, py))
	btn.add_theme_stylebox_override("hover", make_button_style("ui_btn_hover.png", pad_x, py))
	var pressed_style := make_button_style("ui_btn_pressed.png", pad_x, py)
	pressed_style.content_margin_top += 1
	pressed_style.content_margin_bottom = maxf(9.0, pressed_style.content_margin_bottom - 1.0)
	btn.add_theme_stylebox_override("pressed", pressed_style)
	btn.add_theme_stylebox_override("disabled", make_button_style("ui_btn_disabled.png", pad_x, py))
	if not icon_path.is_empty() and ResourceLoader.exists(icon_path):
		btn.icon = load(icon_path)
		btn.expand_icon = false
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())
	return btn


static func make_icon_button(icon_path: String, min_size: Vector2 = Vector2(50, 50)) -> Button:
	var btn := Button.new()
	btn.text = ""
	btn.custom_minimum_size = min_size
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	var ipad := 10 if min_size.x <= 42.0 else 12
	btn.add_theme_stylebox_override("normal", make_button_style("ui_btn_compact_normal.png", ipad, ipad, true))
	btn.add_theme_stylebox_override("hover", make_button_style("ui_btn_compact_hover.png", ipad, ipad, true))
	var p_ico := make_button_style("ui_btn_compact_pressed.png", ipad, ipad, true)
	p_ico.content_margin_top += 1
	p_ico.content_margin_bottom = maxf(8.0, p_ico.content_margin_bottom - 1.0)
	btn.add_theme_stylebox_override("pressed", p_ico)
	btn.add_theme_stylebox_override("disabled", make_button_style("ui_btn_compact_disabled.png", ipad, ipad, true))
	if not icon_path.is_empty() and ResourceLoader.exists(icon_path):
		btn.icon = load(icon_path)
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		btn.expand_icon = false
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())
	return btn


static func make_hud_bar_styles(fill_filename: String) -> Dictionary:
	var bg := StyleBoxTexture.new()
	bg.texture = load("%sui_hud_bar_bg.png" % UI_DIR)
	bg.texture_margin_left = 5
	bg.texture_margin_right = 5
	bg.texture_margin_top = 4
	bg.texture_margin_bottom = 4
	bg.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	bg.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH

	var fill := StyleBoxTexture.new()
	fill.texture = load("%s%s" % [UI_DIR, fill_filename])
	fill.texture_margin_left = 4
	fill.texture_margin_right = 4
	fill.texture_margin_top = 4
	fill.texture_margin_bottom = 4
	fill.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	fill.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	fill.expand_margin_left = -1
	fill.expand_margin_right = -1
	fill.expand_margin_top = -1
	fill.expand_margin_bottom = -1
	return {"bg": bg, "fill": fill}


static func make_hud_pill_style(state_file: String, pad_x: int = 8, pad_y: int = 5) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = load("%s%s" % [UI_DIR, state_file])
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
	return s


static func make_hud_pill_button(
	text: String,
	icon_path: String = "",
	font_size: int = 13,
	min_size: Vector2 = Vector2(78, 34),
	dark_wood: bool = false,
	pad_x: int = 8,
	align_left: bool = false,
	right_icon_path: String = ""
) -> Button:
	var btn := Button.new()
	btn.text = ""
	btn.custom_minimum_size = min_size
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	if dark_wood:
		btn.add_theme_stylebox_override("normal", make_hud_pill_style("ui_hud_darkpill_normal.png", 0, 0))
		btn.add_theme_stylebox_override("hover", make_hud_pill_style("ui_hud_darkpill_hover.png", 0, 0))
		btn.add_theme_stylebox_override("pressed", make_hud_pill_style("ui_hud_darkpill_pressed.png", 0, 0))
		btn.add_theme_stylebox_override("disabled", make_hud_pill_style("ui_hud_darkpill_normal.png", 0, 0))
	else:
		btn.add_theme_stylebox_override("normal", make_hud_pill_style("ui_hud_pill_normal.png", 0, 0))
		btn.add_theme_stylebox_override("hover", make_hud_pill_style("ui_hud_pill_hover.png", 0, 0))
		btn.add_theme_stylebox_override("pressed", make_hud_pill_style("ui_hud_pill_pressed.png", 0, 0))
		btn.add_theme_stylebox_override("disabled", make_hud_pill_style("ui_hud_pill_normal.png", 0, 0))

	# Inner content row keeps pixel icons NEAREST while keeping TrueType typography crisp LINEAR!
	var mc := MarginContainer.new()
	mc.set_anchors_preset(Control.PRESET_FULL_RECT)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mc.add_theme_constant_override("margin_left", pad_x)
	mc.add_theme_constant_override("margin_right", pad_x)
	mc.add_theme_constant_override("margin_top", 4)
	mc.add_theme_constant_override("margin_bottom", 4)
	btn.add_child(mc)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 5)
	hbox.alignment = BoxContainer.ALIGNMENT_BEGIN if align_left else BoxContainer.ALIGNMENT_CENTER
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mc.add_child(hbox)

	var ico := TextureRect.new()
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.custom_minimum_size = Vector2(20, 20)
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not icon_path.is_empty() and ResourceLoader.exists(icon_path):
		ico.texture = load(icon_path)
		ico.visible = true
	else:
		ico.visible = false
	hbox.add_child(ico)

	var lbl := make_label(
		text,
		font_size,
		CREAM_LIGHT if dark_wood else INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT if align_left else HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if align_left:
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if dark_wood:
		lbl.add_theme_color_override("font_outline_color", Color(0.12, 0.05, 0.02, 0.90))
		lbl.add_theme_constant_override("outline_size", 1)
	else:
		lbl.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.86, 0.45))
		lbl.add_theme_constant_override("outline_size", 1)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(lbl)

	if not right_icon_path.is_empty() and ResourceLoader.exists(right_icon_path):
		var r_ico := TextureRect.new()
		r_ico.texture = load(right_icon_path)
		r_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		r_ico.custom_minimum_size = Vector2(14, 14)
		r_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		r_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		r_ico.modulate = Color(1.0, 0.96, 0.85, 0.85)
		r_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_child(r_ico)

	btn.set_meta("pill_icon", ico)
	btn.set_meta("pill_label", lbl)
	btn.button_down.connect(func() -> void:
		mc.add_theme_constant_override("margin_top", 5)
		mc.add_theme_constant_override("margin_bottom", 3)
	)
	btn.button_up.connect(func() -> void:
		mc.add_theme_constant_override("margin_top", 4)
		mc.add_theme_constant_override("margin_bottom", 4)
	)
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())
	return btn


static func set_hud_pill_content(btn: Button, text: String, icon_path: String = "") -> void:
	if btn == null:
		return
	if btn.has_meta("pill_label"):
		var lbl := btn.get_meta("pill_label") as Label
		if lbl != null:
			lbl.text = text
	else:
		btn.text = text
	if not icon_path.is_empty() and ResourceLoader.exists(icon_path):
		if btn.has_meta("pill_icon"):
			var ico := btn.get_meta("pill_icon") as TextureRect
			if ico != null:
				ico.texture = load(icon_path)
				ico.visible = true
		else:
			btn.icon = load(icon_path)


static func make_hud_square_button(
	icon_path: String, min_size: Vector2 = Vector2(28, 28), dark_wood: bool = false
) -> Button:
	var btn := Button.new()
	btn.text = ""
	btn.custom_minimum_size = min_size
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	var prefix := "ui_hud_darkpill" if dark_wood else "ui_hud_pill"
	btn.add_theme_stylebox_override("normal", make_hud_pill_style("%s_normal.png" % prefix, 4, 4))
	btn.add_theme_stylebox_override("hover", make_hud_pill_style("%s_hover.png" % prefix, 4, 4))
	var p_sq := make_hud_pill_style("%s_pressed.png" % prefix, 4, 4)
	p_sq.content_margin_top += 1
	p_sq.content_margin_bottom = 3
	btn.add_theme_stylebox_override("pressed", p_sq)
	btn.add_theme_stylebox_override("disabled", make_hud_pill_style("%s_normal.png" % prefix, 4, 4))
	if not icon_path.is_empty() and ResourceLoader.exists(icon_path):
		btn.icon = load(icon_path)
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		btn.expand_icon = true
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())
	return btn


static func make_label(
	text: String,
	size_px: int = 20,
	color: Color = INK_DARK,
	align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT,
	is_display: bool = false,
	is_bold: bool = false
) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var font := get_display_font() if is_display else (get_bold_font() if is_bold else get_body_font())
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size_px)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("line_spacing", 2 if not (is_display or is_bold) else 1)
	return l


static func make_popushok_portrait(
	species_id: String, override_acc: String = "", pixel_scale: int = 2, allow_pet: bool = false
) -> AnimatedPopushokPortrait:
	var p := AnimatedPopushokPortrait.new()
	p.pixel_scale = maxi(1, pixel_scale)
	p.allow_pet_click = allow_pet
	p.set_species(species_id, override_acc)
	return p


static func get_bust_frame_assets(species_id: String) -> Dictionary:
	if species_id.begins_with("larn"):
		return {
			"frame": "%sui_portrait_frame_larn.png" % UI_DIR,
			"bg": "%sui_portrait_bg_larn.png" % UI_DIR,
			"clip": Rect2(11.0 / 160.0, 19.0 / 156.0, 138.0 / 160.0, 122.0 / 156.0),
			"fit_mul": 1.0,
		}
	if species_id.begins_with("otsi"):
		return {
			"frame": "%sui_portrait_frame_otsi.png" % UI_DIR,
			"bg": "%sui_portrait_bg_otsi.png" % UI_DIR,
			"clip": Rect2(17.0 / 160.0, 21.0 / 156.0, 126.0 / 160.0, 119.0 / 156.0),
			"fit_mul": 0.94,
		}
	return {
		"frame": "%sui_portrait_frame_swamp.png" % UI_DIR,
		"bg": "%sui_portrait_bg_swamp.png" % UI_DIR,
		"clip": Rect2(20.0 / 160.0, 24.0 / 156.0, 120.0 / 160.0, 118.0 / 156.0),
		"fit_mul": 0.90,
	}


static func apply_bust_frame_theme(frame_root: Control, species_id: String) -> void:
	if frame_root == null:
		return
	var meta := get_bust_frame_assets(species_id)
	var outer := frame_root.size if frame_root.size.x > 0.0 else frame_root.custom_minimum_size
	var clip_n: Rect2 = meta["clip"]
	var clip_rect := Rect2(
		roundf(outer.x * clip_n.position.x),
		roundf(outer.y * clip_n.position.y),
		roundf(outer.x * clip_n.size.x),
		roundf(outer.y * clip_n.size.y)
	)
	var clip_panel := frame_root.get_node_or_null("ClipPanel") as Control
	var bg_rect := frame_root.get_node_or_null("ClipPanel/BgRect") as TextureRect
	var portrait := frame_root.get_node_or_null("ClipPanel/BustPortrait") as AnimatedPopushokPortrait
	var frame_overlay := frame_root.get_node_or_null("FrameOverlay") as TextureRect

	if clip_panel != null:
		clip_panel.position = clip_rect.position
		clip_panel.size = clip_rect.size
	if bg_rect != null:
		var bp := str(meta["bg"])
		if ResourceLoader.exists(bp):
			bg_rect.texture = load(bp)
		bg_rect.position = Vector2.ZERO
		bg_rect.size = clip_rect.size
	if portrait != null:
		var ps := portrait.custom_minimum_size
		if ps.x <= 0.0:
			ps = Vector2(136.0, 128.0)
		var fit := minf(float(meta["fit_mul"]), minf((clip_rect.size.x + 2.0) / ps.x, clip_rect.size.y / ps.y))
		fit = clampf(fit, 0.56, 1.0)
		portrait.scale = Vector2(fit, fit)
		var scaled_w := ps.x * fit
		var scaled_h := ps.y * fit
		portrait.position = Vector2(
			roundf((clip_rect.size.x - scaled_w) * 0.5),
			maxf(0.0, roundf(clip_rect.size.y - scaled_h + 1.0))
		)
	if frame_overlay != null:
		var fp := str(meta["frame"])
		if ResourceLoader.exists(fp):
			frame_overlay.texture = load(fp)
		frame_overlay.position = Vector2.ZERO
		frame_overlay.size = outer


static func make_bust_portrait_frame(
	species_id: String,
	_bg_col: Color,
	_border_col: Color,
	outer_size: Vector2 = Vector2(160.0, 156.0),
	pixel_scale: int = 2,
	allow_pet: bool = false
) -> Dictionary:
	var root := Control.new()
	root.custom_minimum_size = outer_size
	root.size = outer_size
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var clip_panel := Control.new()
	clip_panel.name = "ClipPanel"
	clip_panel.clip_contents = true
	clip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(clip_panel)

	var bg_rect := TextureRect.new()
	bg_rect.name = "BgRect"
	bg_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_panel.add_child(bg_rect)

	var portrait := AnimatedPopushokPortrait.new()
	portrait.name = "BustPortrait"
	portrait.pixel_scale = maxi(1, pixel_scale)
	portrait.show_player_wardrobe = false
	portrait.align_bottom = true
	portrait.allow_pet_click = allow_pet
	portrait.position = Vector2.ZERO
	portrait.set_species(species_id, "")
	clip_panel.add_child(portrait)

	var frame_overlay := TextureRect.new()
	frame_overlay.name = "FrameOverlay"
	frame_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame_overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame_overlay.stretch_mode = TextureRect.STRETCH_SCALE
	frame_overlay.position = Vector2.ZERO
	frame_overlay.size = outer_size
	frame_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(frame_overlay)

	apply_bust_frame_theme(root, species_id)
	return {"frame": root, "portrait": portrait, "clip_panel": clip_panel, "bg_rect": bg_rect, "frame_overlay": frame_overlay}


static func get_scroll_theme() -> Theme:
	if _scroll_theme != null:
		return _scroll_theme
	var t := Theme.new()

	var v_track := StyleBoxTexture.new()
	v_track.texture = load("%sui_scroll_v_track.png" % UI_DIR)
	v_track.texture_margin_left = 4
	v_track.texture_margin_right = 4
	v_track.texture_margin_top = 4
	v_track.texture_margin_bottom = 4
	v_track.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	v_track.content_margin_left = 10
	v_track.content_margin_right = 10
	v_track.content_margin_top = 2
	v_track.content_margin_bottom = 2

	var h_track := StyleBoxTexture.new()
	h_track.texture = load("%sui_scroll_h_track.png" % UI_DIR)
	h_track.texture_margin_left = 4
	h_track.texture_margin_right = 4
	h_track.texture_margin_top = 4
	h_track.texture_margin_bottom = 4
	h_track.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	h_track.content_margin_left = 2
	h_track.content_margin_right = 2
	h_track.content_margin_top = 10
	h_track.content_margin_bottom = 10

	for state_pair in [
		["grabber", "ui_scroll_v_grabber.png", "ui_scroll_h_grabber.png"],
		["grabber_highlight", "ui_scroll_v_grabber_hover.png", "ui_scroll_h_grabber_hover.png"],
		["grabber_pressed", "ui_scroll_v_grabber_pressed.png", "ui_scroll_h_grabber_pressed.png"],
	]:
		var sname := str(state_pair[0])
		var vg := StyleBoxTexture.new()
		vg.texture = load("%s%s" % [UI_DIR, str(state_pair[1])])
		vg.texture_margin_left = 4
		vg.texture_margin_right = 4
		vg.texture_margin_top = 12
		vg.texture_margin_bottom = 12
		vg.expand_margin_left = -1
		vg.expand_margin_right = -1
		vg.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		t.set_stylebox(sname, "VScrollBar", vg)

		var hg := StyleBoxTexture.new()
		hg.texture = load("%s%s" % [UI_DIR, str(state_pair[2])])
		hg.texture_margin_left = 12
		hg.texture_margin_right = 12
		hg.texture_margin_top = 4
		hg.texture_margin_bottom = 4
		hg.expand_margin_top = -1
		hg.expand_margin_bottom = -1
		hg.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		t.set_stylebox(sname, "HScrollBar", hg)

	t.set_stylebox("scroll", "VScrollBar", v_track)
	t.set_stylebox("scroll_focus", "VScrollBar", StyleBoxEmpty.new())
	t.set_stylebox("scroll", "HScrollBar", h_track)
	t.set_stylebox("scroll_focus", "HScrollBar", StyleBoxEmpty.new())
	t.set_stylebox("panel", "ScrollContainer", StyleBoxEmpty.new())

	t.set_icon("decrement", "VScrollBar", load("%sui_scroll_arrow_up.png" % UI_DIR))
	t.set_icon("decrement_highlight", "VScrollBar", load("%sui_scroll_arrow_up_hover.png" % UI_DIR))
	t.set_icon("decrement_pressed", "VScrollBar", load("%sui_scroll_arrow_up_hover.png" % UI_DIR))
	t.set_icon("increment", "VScrollBar", load("%sui_scroll_arrow_down.png" % UI_DIR))
	t.set_icon("increment_highlight", "VScrollBar", load("%sui_scroll_arrow_down_hover.png" % UI_DIR))
	t.set_icon("increment_pressed", "VScrollBar", load("%sui_scroll_arrow_down_hover.png" % UI_DIR))

	t.set_icon("decrement", "HScrollBar", load("%sui_scroll_arrow_left.png" % UI_DIR))
	t.set_icon("decrement_highlight", "HScrollBar", load("%sui_scroll_arrow_left_hover.png" % UI_DIR))
	t.set_icon("decrement_pressed", "HScrollBar", load("%sui_scroll_arrow_left_hover.png" % UI_DIR))
	t.set_icon("increment", "HScrollBar", load("%sui_scroll_arrow_right.png" % UI_DIR))
	t.set_icon("increment_highlight", "HScrollBar", load("%sui_scroll_arrow_right_hover.png" % UI_DIR))
	t.set_icon("increment_pressed", "HScrollBar", load("%sui_scroll_arrow_right_hover.png" % UI_DIR))

	_scroll_theme = t
	return _scroll_theme


static func style_scroll_container(sc: ScrollContainer, _right_pad: int = 10) -> void:
	if sc == null:
		return
	sc.theme = get_scroll_theme()
	sc.scroll_vertical_custom_step = 96.0
	sc.scroll_horizontal_custom_step = 96.0
	sc.scroll_deadzone = 8
	sc.mouse_force_pass_scroll_events = false
	var vbar := sc.get_v_scroll_bar()
	if vbar != null:
		vbar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		vbar.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		vbar.custom_minimum_size.x = 20.0
		vbar.custom_step = 96.0
	var hbar := sc.get_h_scroll_bar()
	if hbar != null:
		hbar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		hbar.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		hbar.custom_minimum_size.y = 20.0
		hbar.custom_step = 96.0


static func add_scroll_child(sc: ScrollContainer, child: Control, right_pad: int = 10) -> MarginContainer:
	style_scroll_container(sc, right_pad)
	var m := MarginContainer.new()
	m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m.size_flags_vertical = child.size_flags_vertical
	m.mouse_filter = Control.MOUSE_FILTER_PASS
	m.add_theme_constant_override("margin_right", maxi(right_pad, 10))
	m.add_theme_constant_override("margin_top", 3)
	m.add_theme_constant_override("margin_bottom", 6)
	m.add_child(child)
	sc.add_child(m)
	return m


static func set_scroll_children_pass(node: Node) -> void:
	if node == null:
		return
	if node is Control:
		var ctrl := node as Control
		if ctrl.mouse_filter == Control.MOUSE_FILTER_STOP:
			ctrl.mouse_filter = Control.MOUSE_FILTER_PASS
		ctrl.mouse_force_pass_scroll_events = true
	for ch in node.get_children():
		if ch is ScrollBar:
			continue
		set_scroll_children_pass(ch)


static func handle_scroll_input(sc: ScrollContainer, event: InputEvent, step_px: float = 96.0, horizontal: bool = false) -> bool:
	if sc == null or not sc.visible or not sc.is_visible_in_tree():
		return false
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if not mb.pressed:
			return false
		if horizontal:
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_LEFT:
				sc.scroll_horizontal = maxi(0, sc.scroll_horizontal - int(round(step_px)))
				return true
			if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN or mb.button_index == MOUSE_BUTTON_WHEEL_RIGHT:
				var hbar := sc.get_h_scroll_bar()
				var max_h := int(maxf(0.0, hbar.max_value - hbar.page)) if hbar != null else (sc.scroll_horizontal + int(round(step_px)))
				sc.scroll_horizontal = mini(max_h, sc.scroll_horizontal + int(round(step_px)))
				return true
		else:
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				sc.scroll_vertical = maxi(0, sc.scroll_vertical - int(round(step_px)))
				return true
			if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				var vbar := sc.get_v_scroll_bar()
				var max_v := int(maxf(0.0, vbar.max_value - vbar.page)) if vbar != null else (sc.scroll_vertical + int(round(step_px)))
				sc.scroll_vertical = mini(max_v, sc.scroll_vertical + int(round(step_px)))
				return true
	elif event is InputEventPanGesture:
		var pan := event as InputEventPanGesture
		if horizontal:
			var delta_h := pan.delta.x if absf(pan.delta.x) >= absf(pan.delta.y) else pan.delta.y
			if absf(delta_h) > 0.01:
				var hbar := sc.get_h_scroll_bar()
				var max_h := int(maxf(0.0, hbar.max_value - hbar.page)) if hbar != null else (sc.scroll_horizontal + 200)
				sc.scroll_horizontal = clampi(sc.scroll_horizontal + int(round(delta_h * 28.0)), 0, max_h)
				return true
		else:
			if absf(pan.delta.y) > 0.01:
				var vbar := sc.get_v_scroll_bar()
				var max_v := int(maxf(0.0, vbar.max_value - vbar.page)) if vbar != null else (sc.scroll_vertical + 200)
				sc.scroll_vertical = clampi(sc.scroll_vertical + int(round(pan.delta.y * 28.0)), 0, max_v)
				return true
	return false


static func make_arrow_button(label_text: String, tooltip: String = "", min_size: Vector2 = Vector2(36, 36)) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.tooltip_text = tooltip
	btn.custom_minimum_size = min_size
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.add_theme_font_override("font", get_bold_font())
	btn.add_theme_font_size_override("font_size", 16)
	btn.add_theme_color_override("font_color", CREAM_LIGHT)
	btn.add_theme_color_override("font_hover_color", GOLD_ACCENT)
	btn.add_theme_color_override("font_pressed_color", GOLD_ACCENT)
	btn.add_theme_color_override("font_disabled_color", Color(0.68, 0.58, 0.46, 0.55))
	btn.add_theme_stylebox_override("normal", make_hud_pill_style("ui_hud_darkpill_normal.png", 6, 4))
	btn.add_theme_stylebox_override("hover", make_hud_pill_style("ui_hud_darkpill_hover.png", 6, 4))
	btn.add_theme_stylebox_override("pressed", make_hud_pill_style("ui_hud_darkpill_pressed.png", 6, 4))
	btn.add_theme_stylebox_override("disabled", make_hud_pill_style("ui_hud_darkpill_normal.png", 6, 4))
	return btn


static func style_hslider(slider: HSlider) -> void:
	if slider == null:
		return
	slider.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	slider.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	slider.focus_mode = Control.FOCUS_NONE
	slider.custom_minimum_size.y = maxf(slider.custom_minimum_size.y, 20.0)

	var track_bg := StyleBoxTexture.new()
	track_bg.texture = load("%sui_bar_bg.png" % UI_DIR)
	track_bg.texture_margin_left = 4
	track_bg.texture_margin_right = 4
	track_bg.texture_margin_top = 4
	track_bg.texture_margin_bottom = 4
	track_bg.content_margin_top = 5
	track_bg.content_margin_bottom = 5

	var fill_area := StyleBoxTexture.new()
	fill_area.texture = load("%sui_bar_crown.png" % UI_DIR)
	fill_area.texture_margin_left = 5
	fill_area.texture_margin_right = 5
	fill_area.texture_margin_top = 4
	fill_area.texture_margin_bottom = 4
	fill_area.content_margin_top = 5
	fill_area.content_margin_bottom = 5

	var knob := load("%sui_slider_grabber.png" % UI_DIR) as Texture2D
	var knob_hov := load("%sui_slider_grabber_hover.png" % UI_DIR) as Texture2D
	slider.add_theme_stylebox_override("slider", track_bg)
	slider.add_theme_stylebox_override("grabber_area", fill_area)
	slider.add_theme_stylebox_override("grabber_area_highlight", fill_area)
	if knob != null:
		slider.add_theme_icon_override("grabber", knob)
		slider.add_theme_icon_override("grabber_disabled", knob)
	if knob_hov != null:
		slider.add_theme_icon_override("grabber_highlight", knob_hov)


static func update_popushok_portrait(ctrl: Control, species_id: String, override_acc: String = "") -> void:
	if ctrl is AnimatedPopushokPortrait:
		(ctrl as AnimatedPopushokPortrait).set_species(species_id, override_acc)
	elif ctrl is TextureRect:
		var path := get_portrait_path(species_id, override_acc)
		if ResourceLoader.exists(path):
			(ctrl as TextureRect).texture = load(path)


static func make_prop_medallion(icon_path: String = "", size_px: int = 176) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(size_px, size_px)
	holder.size = Vector2(size_px, size_px)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var bg := TextureRect.new()
	bg.texture = load("%sui_portrait_wreath.png" % UI_DIR)
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(bg)

	var inset := int(round(float(size_px) * 0.20))
	var ico := TextureRect.new()
	ico.name = "Icon"
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.set_anchors_preset(Control.PRESET_FULL_RECT)
	ico.offset_left = inset
	ico.offset_top = inset
	ico.offset_right = -inset
	ico.offset_bottom = -inset
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not icon_path.is_empty() and ResourceLoader.exists(icon_path):
		ico.texture = load(icon_path)
	holder.add_child(ico)
	return holder


static func sync_modal_lock(ui_layer: Node) -> void:
	if ui_layer == null:
		return
	var title := ui_layer.get_node_or_null("TitleMenu") as Control
	var pause := ui_layer.get_node_or_null("PauseMenu") as Control
	var journal := ui_layer.get_node_or_null("JournalModal") as Control
	var puhflix := ui_layer.get_node_or_null("PuhflixOverlay") as Control
	var cutscene := ui_layer.get_node_or_null("StoryCutsceneOverlay")
	var salon := ui_layer.get_node_or_null("SalonWardrobeModal") as Control
	var minigames := ui_layer.get_node_or_null("MinigamesModal") as Control
	var garden := ui_layer.get_node_or_null("GreenhouseGardenModal") as Control
	var postbox := ui_layer.get_node_or_null("PostboxModal") as Control
	var album := ui_layer.get_node_or_null("AlbumModal") as Control
	var calendar := ui_layer.get_node_or_null("CalendarModal") as Control
	var photo := ui_layer.get_node_or_null("PhotoModeOverlay") as Control
	var swamp := ui_layer.get_node_or_null("SwampMasterModal") as Control
	var castle := ui_layer.get_node_or_null("DragonCastleModal") as Control
	var trader := ui_layer.get_node_or_null("WanderingTraderModal") as Control
	var endless_hub := ui_layer.get_node_or_null("EndlessHubModal") as Control
	var lore_hub := ui_layer.get_node_or_null("LoreActivitiesModal") as Control
	var council := ui_layer.get_node_or_null("CouncilModal") as Control
	var vestnik := ui_layer.get_node_or_null("PuhVestnikModal") as Control
	var school_lesson := ui_layer.get_node_or_null("SchoolLessonModal") as Control
	var belyash := ui_layer.get_node_or_null("BelyashMinigameOverlay") as Control
	var orchestra := ui_layer.get_node_or_null("OrchestraModal") as Control
	var wash_ov := ui_layer.get_node_or_null("WashTrepuhOverlay") as Control
	var dark_ov := ui_layer.get_node_or_null("DarkSideTrepuhOverlay") as Control
	var day_summary := ui_layer.get_node_or_null("DaySummaryOverlay") as Control
	var morning_fair := ui_layer.get_node_or_null("MorningFairOverlay") as Control
	var village_up := ui_layer.get_node_or_null("VillageUpgradeModal") as Control
	var museum_don := ui_layer.get_node_or_null("MuseumDonateModal") as Control
	var comp_flock := ui_layer.get_node_or_null("CompanionFlockModal") as Control
	var hud := ui_layer.get_node_or_null("Hud") as Control

	var title_open := title != null and title.visible
	var pause_open := pause != null and pause.visible
	var journal_open := journal != null and journal.visible
	var puhflix_open := puhflix != null and puhflix.visible
	var cutscene_open := cutscene != null and cutscene.has_method("is_modal_open") and bool(cutscene.is_modal_open())
	var salon_open := salon != null and salon.visible
	var mini_open := minigames != null and minigames.visible
	var garden_open := garden != null and garden.visible
	var post_open := postbox != null and postbox.visible
	var album_open := album != null and album.visible
	var calendar_open := calendar != null and calendar.visible
	var photo_open := photo != null and photo.visible
	var swamp_open := swamp != null and swamp.visible
	var castle_open := castle != null and castle.visible
	var trader_open := trader != null and trader.visible
	var endless_open := endless_hub != null and endless_hub.visible
	var lore_open := lore_hub != null and lore_hub.visible
	var council_open := council != null and council.visible
	var vestnik_open := vestnik != null and vestnik.visible
	var school_open := school_lesson != null and school_lesson.visible
	var belyash_open := belyash != null and belyash.visible
	var orchestra_open := orchestra != null and orchestra.visible
	var wash_open := wash_ov != null and wash_ov.visible
	var dark_open := dark_ov != null and dark_ov.visible
	var day_sum_open := day_summary != null and day_summary.visible
	var fair_open := morning_fair != null and morning_fair.visible
	var up_open := village_up != null and village_up.visible
	var museum_open := museum_don != null and museum_don.visible
	var flock_open := comp_flock != null and comp_flock.visible
	var standalone_open: bool = false
	var scene_root: Node = ui_layer.get_parent()
	if scene_root != null:
		for modal_name: String in [
			"CulinaryWorkshopModal",
			"DonWorkshopModal",
			"SpiritWitchModal",
			"LilacDatesModal",
			"MischiefEventsOverlay",
			"MusicBoxModal",
			"CatchTrepuhOverlay",
		]:
			var sibling: Node = scene_root.get_node_or_null(modal_name)
			if sibling == null:
				continue
			if sibling.has_method("is_modal_open"):
				if bool(sibling.call("is_modal_open")):
					standalone_open = true
					break
			elif sibling is CanvasLayer and (sibling as CanvasLayer).visible:
				standalone_open = true
				break
			elif sibling is CanvasItem and (sibling as CanvasItem).visible:
				standalone_open = true
				break
	var blocking := title_open or pause_open or journal_open or puhflix_open or cutscene_open or salon_open or mini_open or garden_open or post_open or album_open or calendar_open or photo_open or swamp_open or castle_open or trader_open or endless_open or lore_open or council_open or vestnik_open or school_open or belyash_open or orchestra_open or wash_open or dark_open or day_sum_open or fair_open or up_open or museum_open or flock_open or standalone_open

	if hud != null:
		hud.visible = (not title_open) and (not photo_open) and (not day_sum_open)
	EventBus.ui_modal_changed.emit(blocking)


static func make_why_tip_banner(tip_id: String, title: String, explanation: String) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = "WhyTipBanner_%s" % tip_id
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.set_meta("why_tip_id", tip_id)

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.99, 0.96, 0.87, 0.96)
	sb.border_color = Color(0.76, 0.56, 0.24, 0.85)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 5
	sb.content_margin_bottom = 5
	panel.add_theme_stylebox_override("panel", sb)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(row)

	var text_col := VBoxContainer.new()
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.add_theme_constant_override("separation", 1)
	row.add_child(text_col)

	var title_lbl := Label.new()
	title_lbl.text = "✦ Зачем это нужно? · %s" % title
	title_lbl.add_theme_font_size_override("font_size", 12)
	title_lbl.add_theme_color_override("font_color", Color("#5b3416"))
	title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_col.add_child(title_lbl)

	var body_lbl := Label.new()
	body_lbl.text = explanation
	body_lbl.add_theme_font_size_override("font_size", 11)
	body_lbl.add_theme_color_override("font_color", Color("#4a3220"))
	body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_col.add_child(body_lbl)

	var ok_btn := Button.new()
	ok_btn.text = "Понятно ✓"
	ok_btn.custom_minimum_size = Vector2(96, 28)
	ok_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ok_btn.focus_mode = Control.FOCUS_NONE
	ok_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	ok_btn.add_theme_font_size_override("font_size", 12)
	ok_btn.add_theme_color_override("font_color", Color("#4b2c12"))
	ok_btn.add_theme_color_override("font_hover_color", Color("#321a06"))
	ok_btn.add_theme_color_override("font_pressed_color", Color("#2a1504"))
	var ok_norm := StyleBoxFlat.new()
	ok_norm.bg_color = Color("#f6e4b4")
	ok_norm.border_color = Color("#b48136")
	ok_norm.set_border_width_all(2)
	ok_norm.set_corner_radius_all(6)
	ok_norm.content_margin_left = 10
	ok_norm.content_margin_right = 10
	ok_norm.content_margin_top = 3
	ok_norm.content_margin_bottom = 3
	var ok_hov := ok_norm.duplicate() as StyleBoxFlat
	ok_hov.bg_color = Color("#ffeec2")
	ok_hov.border_color = Color("#cf9438")
	var ok_prs := ok_norm.duplicate() as StyleBoxFlat
	ok_prs.bg_color = Color("#e8cf90")
	ok_btn.add_theme_stylebox_override("normal", ok_norm)
	ok_btn.add_theme_stylebox_override("hover", ok_hov)
	ok_btn.add_theme_stylebox_override("pressed", ok_prs)
	ok_btn.pressed.connect(func() -> void:
		AudioSystem.play_ui_click()
		FluffSystem.mark_why_tip_seen(tip_id)
		panel.visible = false
	)
	row.add_child(ok_btn)

	panel.visible = not FluffSystem.has_seen_why_tip(tip_id)
	return panel


static func sync_why_tip_banner(panel: Control, tip_id: String) -> void:
	if panel != null:
		panel.visible = not FluffSystem.has_seen_why_tip(tip_id)


static func build_item_guide_info(item_id: String, recipe_id: String = "") -> Dictionary:
	var def: Dictionary = DataRegistry.get_item(item_id)
	var title: String = DataRegistry.loc(str(def.get("name_key", item_id)))
	if item_id == "custom_royal_cake" and FluffSystem != null:
		var c_title: String = str(FluffSystem.custom_cake_spec.get("title", "")).strip_edges()
		if not c_title.is_empty():
			title = c_title
	var icon_path: String = str(def.get("icon", ""))
	var cat: String = str(def.get("category", "berry"))
	var usable: bool = bool(def.get("usable", true))
	var is_fruit: bool = FluffSystem.is_raw_fruit_item(item_id, def) if FluffSystem != null else bool(def.get("is_fruit", false))
	var is_pea: bool = bool(def.get("is_pea", false))
	var is_soothing: bool = FluffSystem.is_soothing_infusion_item(item_id, def) if FluffSystem != null else false
	var cures_trepuh: bool = bool(def.get("cures_trepuh", false))
	var is_mystery: bool = bool(def.get("is_mystery_bundle", false))
	var is_clue: bool = bool(def.get("is_story_clue", false)) or cat == "quest"
	var hg: int = int(def.get("hunger", 0))
	var eg: int = int(def.get("energy", 0))
	var gg: int = int(def.get("groom", 0))
	var cg: int = int(def.get("cleanliness", 0))
	var fd: int = int(def.get("fluff_delta", 0))
	var wr: int = int(round(float(def.get("well_rested_sec", 0.0))))
	var crown_b: int = int(def.get("crown_bonus", 0))
	var sb_id: String = str(def.get("sandbox_buff", ""))
	var sb_sec: int = int(round(float(def.get("sandbox_buff_sec", 0.0))))

	var desc_key: String = str(def.get("desc_key", ""))
	var loc_desc: String = ""
	if not desc_key.is_empty():
		var cand: String = DataRegistry.loc(desc_key)
		if not cand.is_empty() and cand != desc_key:
			loc_desc = cand

	var badge: String = "Угощение"
	var badge_color: Color = Color("#7E5120")
	var helps_with: String = ""
	var short_hover: String = ""
	var caution: String = ""
	var is_remedy: bool = false

	if item_id == "mint_coffee":
		badge = "Бодрящий напиток"
		badge_color = Color("#7A4A18")
		helps_with = "Для бодрости и дальних полётов: быстро возвращает энергию, даёт «Бодрость» на %d с и благодаря мяте мгновенно успокаивает животик и стресс пуха." % maxi(wr, 90)
		if FluffSystem != null and FluffSystem.is_swamp_coffee_quest_active():
			helps_with += " Первый стаканчик ждёт Хозяин Болот у западного барьера!"
		short_hover = "бодрость, энергия и мята"
		is_remedy = true
	elif is_pea:
		badge = "От боли в животике"
		badge_color = Color("#2C7846")
		helps_with = "Первое средство от боли в животике! Мгновенно снимает боль после 3 сладких ягод и сбрасывает счётчик сырых ягод."
		if item_id == "pea":
			helps_with += " (Немного снижает пушёность — попушки едят его как лекарство.)"
		short_hover = "снимает боль в животике"
		is_remedy = true
	elif is_soothing:
		badge = "Лечебный отвар"
		badge_color = Color("#2B7A4B")
		var extra_wr: String = (" Ещё и даёт долгую «Бодрость» на %d с!" % wr) if wr > 0 else ""
		helps_with = "Мгновенно лечит боль в животике и снимает «стресс пуха» (после дождя или испуга). Восстанавливает энергию и сбрасывает счётчик сладких ягод.%s" % extra_wr
		short_hover = "лечит животик и стресс"
		is_remedy = true
	elif cures_trepuh:
		badge = "Средство от репьёв"
		badge_color = Color("#5A4B8C")
		helps_with = "Выводит из состояния «Трепух», отмывает и расчёсывает шёрстку, снимает «стресс пуха» и сбрасывает счётчик сладкого. Можно применять и для ухода за дикими попушками!"
		if wr > 0:
			helps_with += " Дарит «Бодрость» на %d с." % wr
		short_hover = "снимает репьи и стресс"
		is_remedy = true
	elif item_id == "fluff_comb":
		badge = "Уход за пухом"
		badge_color = Color("#6A4B8A")
		helps_with = "Бережно вычёсывает подпушек (+%d%%) и поднимает пушёность. Подходит и для ухода за дикими попушками в чаще и на болотах." % gg
		short_hover = "вычёсывает подпушек"
		is_remedy = true
	elif item_id == "moss_pillow":
		badge = "От усталости"
		badge_color = Color("#2D7352")
		helps_with = "Быстро снимает усталость в дороге (+%d%% энергии) и даёт «Бодрость» на %d с — удобно без возвращения в гнёздышко." % [eg, wr]
		short_hover = "энергия и бодрость"
		is_remedy = true
	elif item_id == "marsh_charm":
		badge = "Талисман бодрости"
		badge_color = Color("#2F6E78")
		helps_with = "Даёт мощный запас энергии (+%d%%), очищает шёрстку и включает долгую «Бодрость» на %d с (×1.5 к росту пушёности)." % [eg, wr]
		short_hover = "долгая бодрость и чистота"
		is_remedy = true
	elif is_mystery:
		badge = "Сюрприз"
		badge_color = Color("#9B5A1C")
		helps_with = "Таинственный свёрток-подарок: нажми ЛКМ, чтобы развернуть и получить случайную ягодку, угощение или редкость!"
		short_hover = "открыть сюрприз"
	elif sb_id == "speed_cookie":
		badge = "Ускорение"
		badge_color = Color("#B5471D")
		helps_with = "Для быстрого бега! Возвращает сытость и энергию, сбрасывает счётчик ягод и ускоряет попушка на %d с." % sb_sec
		short_hover = "ускорение бега и энергия"
	elif sb_id == "fizz_bubbles":
		badge = "Освежающий напиток"
		badge_color = Color("#2B749B")
		helps_with = "Освежает, очищает пух, бодрит и запускает весёлые шипучие пузырьки вокруг попушка на %d с. Сбрасывает счётчик сладких ягод." % sb_sec
		short_hover = "энергия, чистота и пузырьки"
	elif sb_id == "prickly_hair":
		badge = "Шутливое блюдо"
		badge_color = Color("#8B5A2B")
		helps_with = "Сытная каша, которая на %d с смешно топорщит шёрстку «ёжиком»! Сбрасывает счётчик сладких ягод и облегчает животик (−15 с)." % sb_sec
		short_hover = "сытость и пух «ёжиком»"
	elif is_clue:
		badge = "Улика Барьера"
		badge_color = Color("#2A7B47")
		helps_with = loc_desc if not loc_desc.is_empty() else "Сюжетная улика расследования Западного Барьера — покажи её Дракону Ларну в Замке."
		short_hover = "сюжетная улика"
	elif is_fruit:
		badge = "Сладкая ягода"
		badge_color = Color("#A83B32")
		helps_with = "Быстрый лесной перекус: утоляет голод и поднимает пушёность. Также годится для варенья, пирогов и угощения друзей."
		caution = "⚠ Осторожно: 3 сырые ягодки подряд вызывают боль в животике на 45 с! Чередуй с блюдом, чаем, орешком или зелёным горошком."
		short_hover = "перекус (3 подряд = животик)"
	elif usable and cat == "dish":
		badge = "Тёплое блюдо" if wr <= 0 else "Сытное блюдо + бодрость"
		badge_color = Color("#8A5616")
		var parts_h: Array[String] = []
		if hg >= 45 and eg >= 30:
			parts_h.append("Очень сытное и бодрящее угощение: хорошо восстанавливает силы и пушёность.")
		elif eg >= 35:
			parts_h.append("Отлично возвращает энергию и поднимает настроение.")
		else:
			parts_h.append("Вкусное угощение для сытости и пушёности.")
		if bool(def.get("resets_streak", false)):
			parts_h.append("Сбрасывает счётчик сырых ягод и облегчает боль в животике (−15 с).")
		if wr > 0:
			parts_h.append("Дарит «Бодрость» на %d с (×1.5 к росту пушёности)." % wr)
		if cg > 0:
			parts_h.append("Освежает и очищает шёрстку.")
		if gg > 0:
			parts_h.append("Ухаживает за подпушком.")
		if crown_b > 0:
			parts_h.append("Приближает Золотую Корону (+%d%%)." % crown_b)
		if not loc_desc.is_empty():
			parts_h.append(loc_desc)
		helps_with = " ".join(parts_h)
		short_hover = "сытость и бодрость" if wr > 0 else ("бодрость и сытость" if eg >= 30 else "сытость и сброс ягод")
	elif usable:
		badge = "Лесной дар"
		badge_color = Color("#3F6D34")
		var f_parts: Array[String] = []
		if item_id in ["hazelnut", "cedar_cone"]:
			f_parts.append("Полезный хрустящий перекус: сбрасывает счётчик сладких ягод и не вызывает боли в животике.")
		elif wr > 0:
			f_parts.append("Редкий дар долины: восстанавливает силы, сбрасывает счётчик ягод и дарит «Бодрость» на %d с." % wr)
		else:
			f_parts.append("Полезный природный перекус: восстанавливает силы и сбрасывает счётчик сладких ягод.")
		if cg > 0:
			f_parts.append("Приятно очищает шёрстку.")
		if gg > 0:
			f_parts.append("Придаёт блеск подпушку.")
		if not loc_desc.is_empty():
			f_parts.append(loc_desc)
		helps_with = " ".join(f_parts)
		short_hover = "полезный дар и сброс ягод"
	elif cat == "forage":
		badge = "Ингредиент"
		badge_color = Color("#466D36")
		helps_with = loc_desc if not loc_desc.is_empty() else "Природный ингредиент для готовки в «Рецептах», у очага, в Пекарне или в Лечебной."
		short_hover = "ингредиент для рецептов"
	else:
		badge = "Редкость / подарок"
		badge_color = Color("#7E5520")
		helps_with = loc_desc if not loc_desc.is_empty() else "Ценная находка Попухово: можно подарить друзьям («Угостить» в диалоге), обменять или отнести в музей."
		short_hover = "подарок или редкость"

	# Build crisp numeric stats line
	var stat_parts: Array[String] = []
	if hg > 0:
		stat_parts.append("+%d%% сытость" % hg)
	if eg > 0:
		stat_parts.append("+%d%% энергия" % eg)
	if gg > 0:
		stat_parts.append("+%d%% подпушек" % gg)
	if cg > 0:
		stat_parts.append("+%d%% чистота" % cg)
	if fd != 0:
		stat_parts.append("%+d%% пушёность" % fd)
	if wr > 0:
		stat_parts.append("Бодрость %d с" % wr)
	if crown_b > 0:
		stat_parts.append("+%d%% Короны" % crown_b)
	var stats_line: String = " · ".join(stat_parts)

	# Build recipe usage / recipe ingredients hint
	var recipes_hint: String = ""
	if not recipe_id.is_empty():
		var rec: Dictionary = DataRegistry.get_recipe(recipe_id)
		if not rec.is_empty():
			var ings: Dictionary = rec.get("ingredients", {})
			var ing_names: Array[String] = []
			for ik in ings.keys():
				var idf: Dictionary = DataRegistry.get_item(str(ik))
				var iname: String = DataRegistry.loc(str(idf.get("name_key", str(ik))))
				ing_names.append("%s ×%d" % [iname, int(ings[ik])])
			if not ing_names.is_empty():
				recipes_hint = "Состав рецепта: %s" % ", ".join(ing_names)
	elif not usable or cat == "forage" or is_fruit:
		var used_in: Array[String] = []
		for r_val in DataRegistry.recipes:
			if not (r_val is Dictionary):
				continue
			var rec_d: Dictionary = r_val as Dictionary
			var ings_d: Dictionary = rec_d.get("ingredients", {})
			if ings_d.has(item_id):
				var out_id: String = str(rec_d.get("result_item", rec_d.get("id", "")))
				var odef: Dictionary = DataRegistry.get_item(out_id)
				var oname: String = DataRegistry.loc(str(odef.get("name_key", out_id)))
				if not used_in.has(oname):
					used_in.append(oname)
				if used_in.size() >= 4:
					break
		if not used_in.is_empty():
			recipes_hint = "Идёт в рецепты: %s" % ", ".join(used_in)

	var tooltip_lines: Array[String] = ["%s (%s)" % [title, badge], helps_with]
	if not stats_line.is_empty():
		tooltip_lines.append(stats_line)
	if not caution.is_empty():
		tooltip_lines.append(caution)
	tooltip_lines.append("ПКМ — открыть подробную карточку")

	return {
		"item_id": item_id,
		"title": title,
		"icon": icon_path,
		"badge": badge,
		"badge_color": badge_color,
		"helps_with": helps_with,
		"stats_line": stats_line,
		"caution": caution,
		"recipes_hint": recipes_hint,
		"short_hover": short_hover,
		"usable": usable,
		"category": cat,
		"is_remedy": is_remedy,
		"full_tooltip": "\n".join(tooltip_lines),
	}
