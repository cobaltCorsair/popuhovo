class_name VillageUpgradeModal
extends Control

## «Развитие деревни Попухово» — Symmetrical 16-bit Royal Architectural Ledger.
## Displays all 4 upgradeable Popuhovo landmarks in a balanced, zero-overflow 2x2 grid
## with crisp level stars, morning passive income summary, live resource pills,
## and gilded upgrade seals.

const BASE_MODAL_SIZE := Vector2(972.0, 662.0)

const ICON_RAINBOW_BUTTON := "res://assets/original/icons/icon_rainbow_button.png"
const ICON_CROWN_GOLD := "res://assets/original/ui/icon_vital_crown_gold.png"
const ICON_HUD_CROWN := "res://assets/original/ui/icon_hud_crown_gold.png"
const ICON_STAR_TROPHY := "res://assets/original/icons/icon_star_trophy.png"

const PATH_CARD_WOOD := "res://assets/original/ui/ui_card_frame_wood.png"
const PATH_CARD_GOLD := "res://assets/original/ui/ui_card_frame_gold.png"
const PATH_CARD_ROYAL := "res://assets/original/ui/ui_card_frame_royal.png"
const PATH_WING_BANNER_BG := "res://assets/original/ui/museum_wing_banner_bg.png"
const PATH_BTN_GOLD_NORMAL := "res://assets/original/ui/museum_btn_gold_normal.png"
const PATH_BTN_GOLD_HOVER := "res://assets/original/ui/museum_btn_gold_hover.png"
const PATH_BTN_PARCH_NORMAL := "res://assets/original/ui/ui_btn_parchment_normal.png"
const PATH_BTN_PARCH_HOVER := "res://assets/original/ui/ui_btn_parchment_hover.png"
const PATH_BADGE_IN_HALL := "res://assets/original/ui/museum_badge_in_hall.png"
const PATH_BADGE_LOCKED := "res://assets/original/ui/museum_badge_locked.png"

const BUILDING_ICON_FALLBACK: Dictionary = {
	"bakery": "res://assets/original/icons/dish_berry_pie.png",
	"pond": "res://assets/original/ui/icon_need_clean.png",
	"greenhouse": "res://assets/original/icons/berry_cloudberry.png",
	"plaza": "res://assets/original/ui/icon_hud_crown_gold.png",
}

const COL_ENOUGH := Color(0.11, 0.45, 0.17, 1.0)
const COL_SHORT := Color(0.74, 0.22, 0.12, 1.0)
const COL_PERK_ACTIVE := Color(0.13, 0.37, 0.17, 1.0)
const COL_TIER_TITLE := Color(0.45, 0.22, 0.05, 1.0)
const COL_GOLD_TEXT := Color("#FFE070")
const COL_CREAM_TEXT := Color("#FFF7DE")
const COL_SEAL_SUB := Color("#E8DFC2")

var _scrim: ColorRect
var _book: PanelContainer
var _buttons_badge: PanelContainer
var _buttons_lbl: Label
var _prosperity_badge: PanelContainer
var _prosperity_lbl: Label
var _income_summary_lbl: Label
var _celebration_panel: PanelContainer
var _celebration_lbl: Label
var _celebration_tween: Tween
var _scroll: ScrollContainer
var _grid: GridContainer
var _tex_cache: Dictionary = {}
var _fallback_tex_cache: Dictionary = {}
var _is_upgrading: bool = false


func _init() -> void:
	name = "VillageUpgradeModal"


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()

	if not EventBus.village_upgrades_requested.is_connected(open_modal):
		EventBus.village_upgrades_requested.connect(open_modal)
	if not EventBus.village_upgrade_changed.is_connected(_on_upgrade_changed):
		EventBus.village_upgrade_changed.connect(_on_upgrade_changed)
	if not EventBus.rainbow_buttons_changed.is_connected(_on_buttons_changed):
		EventBus.rainbow_buttons_changed.connect(_on_buttons_changed)
	if not EventBus.item_collected.is_connected(_on_item_collected):
		EventBus.item_collected.connect(_on_item_collected)
	if not EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.connect(close_modal)
	if not EventBus.game_loaded.is_connected(_on_game_state_reset):
		EventBus.game_loaded.connect(_on_game_state_reset)
	if not EventBus.new_game_started.is_connected(_on_game_state_reset):
		EventBus.new_game_started.connect(_on_game_state_reset)

	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_sync_layout):
		vp.size_changed.connect(_sync_layout)
	if not resized.is_connected(_sync_layout):
		resized.connect(_sync_layout)
	call_deferred("_sync_layout")


func _exit_tree() -> void:
	if EventBus.village_upgrades_requested.is_connected(open_modal):
		EventBus.village_upgrades_requested.disconnect(open_modal)
	if EventBus.village_upgrade_changed.is_connected(_on_upgrade_changed):
		EventBus.village_upgrade_changed.disconnect(_on_upgrade_changed)
	if EventBus.rainbow_buttons_changed.is_connected(_on_buttons_changed):
		EventBus.rainbow_buttons_changed.disconnect(_on_buttons_changed)
	if EventBus.item_collected.is_connected(_on_item_collected):
		EventBus.item_collected.disconnect(_on_item_collected)
	if EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.disconnect(close_modal)
	if EventBus.game_loaded.is_connected(_on_game_state_reset):
		EventBus.game_loaded.disconnect(_on_game_state_reset)
	if EventBus.new_game_started.is_connected(_on_game_state_reset):
		EventBus.new_game_started.disconnect(_on_game_state_reset)
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_sync_layout):
		vp.size_changed.disconnect(_sync_layout)


# ==============================================================================
# SHARED 16-BIT TEXTURE & 9-SLICE STYLE HELPERS
# ==============================================================================

func _get_cached_tex(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if _tex_cache.has(path):
		var cached: Variant = _tex_cache.get(path, null)
		return cached as Texture2D if cached is Texture2D else null
	if ResourceLoader.exists(path):
		var res: Resource = load(path)
		if res is Texture2D:
			_tex_cache[path] = res
			return res as Texture2D
	var abs_path: String = ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_path):
		var img: Image = Image.load_from_file(abs_path)
		if img != null and not img.is_empty():
			var tex: ImageTexture = ImageTexture.create_from_image(img)
			_tex_cache[path] = tex
			return tex
	return null


func _make_9slice(
	tex: Texture2D,
	ml: float,
	mr: float,
	mt: float,
	mb: float,
	cl: float,
	cr: float,
	ct: float,
	cb: float
) -> StyleBoxTexture:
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


func _make_card_frame_style(kind: String) -> StyleBox:
	var path: String = PATH_CARD_WOOD
	if kind == "royal":
		path = PATH_CARD_ROYAL
	elif kind == "gold":
		path = PATH_CARD_GOLD
	var tex: Texture2D = _get_cached_tex(path)
	if tex != null:
		return _make_9slice(tex, 20.0, 20.0, 20.0, 20.0, 14.0, 14.0, 12.0, 12.0)
	return PopuhovoTheme.make_wood_box(14, 12)


func _make_banner_style() -> StyleBox:
	var tex: Texture2D = _get_cached_tex(PATH_WING_BANNER_BG)
	if tex != null:
		return _make_9slice(tex, 16.0, 16.0, 16.0, 16.0, 20.0, 20.0, 7.0, 7.0)
	return PopuhovoTheme.make_wood_box(20, 7)


func _make_badge_style(done: bool) -> StyleBox:
	var tex: Texture2D = _get_cached_tex(PATH_BADGE_IN_HALL if done else PATH_BADGE_LOCKED)
	if tex != null:
		return _make_9slice(tex, 12.0, 12.0, 8.0, 8.0, 12.0, 12.0, 5.0, 5.0)
	return PopuhovoTheme.make_wood_box(12, 6)


func _style_gilded_button(btn: Button, font_size: int = 14, min_sz: Vector2 = Vector2(180.0, 36.0)) -> void:
	btn.custom_minimum_size = min_sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", Color("#2D1404"))
	btn.add_theme_color_override("font_hover_color", Color("#1C0B02"))
	btn.add_theme_color_override("font_pressed_color", Color("#2D1404"))
	btn.add_theme_color_override("font_disabled_color", Color("#5B432C"))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.97, 0.78, 0.72))
	btn.add_theme_constant_override("outline_size", 1)
	var t_norm: Texture2D = _get_cached_tex(PATH_BTN_GOLD_NORMAL)
	var t_hov: Texture2D = _get_cached_tex(PATH_BTN_GOLD_HOVER)
	var t_dis: Texture2D = _get_cached_tex(PATH_BADGE_LOCKED)
	if t_norm != null:
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 12.0, 12.0, 10.0, 10.0, 12.0, 12.0, 7.0, 7.0))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_norm, 12.0, 12.0, 10.0, 10.0, 12.0, 12.0, 8.0, 6.0))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 12.0, 12.0, 10.0, 10.0, 12.0, 12.0, 7.0, 7.0))
	if t_dis != null:
		btn.add_theme_stylebox_override("disabled", _make_9slice(t_dis, 12.0, 12.0, 10.0, 10.0, 12.0, 12.0, 7.0, 7.0))


func _style_parchment_button(btn: Button, font_size: int = 14, min_sz: Vector2 = Vector2(124.0, 38.0)) -> void:
	btn.custom_minimum_size = min_sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color("#1C0B02"))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_disabled_color", Color("#6B5540"))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.86, 0.55))
	btn.add_theme_constant_override("outline_size", 1)
	var t_norm: Texture2D = _get_cached_tex(PATH_BTN_PARCH_NORMAL)
	var t_hov: Texture2D = _get_cached_tex(PATH_BTN_PARCH_HOVER)
	var t_dis: Texture2D = _get_cached_tex(PATH_BADGE_LOCKED)
	if t_norm != null:
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 14.0, 14.0, 10.0, 10.0, 14.0, 14.0, 7.0, 7.0))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_norm, 14.0, 14.0, 10.0, 10.0, 14.0, 14.0, 8.0, 6.0))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 14.0, 14.0, 10.0, 10.0, 14.0, 14.0, 7.0, 7.0))
	if t_dis != null:
		btn.add_theme_stylebox_override("disabled", _make_9slice(t_dis, 12.0, 12.0, 10.0, 10.0, 14.0, 14.0, 7.0, 7.0))


func _make_uniform_inset(bg_col: Color, border_col: Color, pad_x: int = 9, pad_y: int = 5) -> StyleBoxFlat:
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
# PUBLIC API
# ==============================================================================

func open_modal() -> void:
	var was_open: bool = visible
	visible = true
	if not was_open:
		AudioSystem.play_page_turn()
		if _celebration_panel != null:
			_celebration_panel.visible = false
	refresh_all()
	PopuhovoTheme.sync_modal_lock(get_parent())
	EventBus.ui_modal_changed.emit(true)
	call_deferred("_sync_layout")


func close_modal() -> void:
	if not visible:
		return
	visible = false
	AudioSystem.play_ui_click()
	PopuhovoTheme.sync_modal_lock(get_parent())


func refresh_all() -> void:
	_update_header_badges()
	_rebuild_building_cards()


# ==============================================================================
# SIGNAL HANDLERS & INPUT
# ==============================================================================

func _on_upgrade_changed(_building_id: String, _new_level: int) -> void:
	if visible and not _is_upgrading:
		refresh_all()


func _on_buttons_changed(_amount: int) -> void:
	if visible and not _is_upgrading:
		refresh_all()


func _on_item_collected(_item_id: String, _amount: int) -> void:
	if visible and not _is_upgrading:
		refresh_all()


func _on_game_state_reset() -> void:
	if _celebration_panel != null:
		_celebration_panel.visible = false
	if visible:
		refresh_all()


func _sync_layout() -> void:
	if _book == null:
		return
	var vp_size: Vector2 = get_viewport_rect().size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		return
	var target_w: float = minf(BASE_MODAL_SIZE.x, maxf(780.0, vp_size.x - 36.0))
	var target_h: float = minf(BASE_MODAL_SIZE.y, maxf(520.0, vp_size.y - 36.0))
	_book.custom_minimum_size = Vector2(target_w, target_h)
	_book.size = Vector2(target_w, target_h)


func _on_scrim_gui_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			get_viewport().set_input_as_handled()
			close_modal()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton or event is InputEventPanGesture:
		if _scroll != null:
			var mouse_pos: Vector2 = get_viewport().get_mouse_position()
			if _scroll.get_global_rect().has_point(mouse_pos):
				if PopuhovoTheme.handle_scroll_input(_scroll, event, 84.0, false):
					get_viewport().set_input_as_handled()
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


# ==============================================================================
# UI CONSTRUCTION
# ==============================================================================

func _build_ui() -> void:
	_scrim = ColorRect.new()
	_scrim.name = "BackdropScrim"
	_scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_scrim.color = Color(0.06, 0.035, 0.02, 0.64)
	_scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	_scrim.gui_input.connect(_on_scrim_gui_input)
	add_child(_scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_book = PanelContainer.new()
	_book.name = "BlueprintBook"
	_book.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_book.custom_minimum_size = BASE_MODAL_SIZE
	_book.mouse_filter = Control.MOUSE_FILTER_STOP
	_book.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(34, 24))
	center.add_child(_book)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 6)
	_book.add_child(root_vbox)

	# --- 1. Royal Header Row ---
	var header := HBoxContainer.new()
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_theme_constant_override("separation", 10)
	root_vbox.add_child(header)

	var crest_ico := TextureRect.new()
	crest_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	crest_ico.custom_minimum_size = Vector2(30.0, 30.0)
	crest_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crest_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crest_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var crown_tex: Texture2D = _get_cached_tex(ICON_CROWN_GOLD)
	if crown_tex == null:
		crown_tex = _get_cached_tex(ICON_HUD_CROWN)
	crest_ico.texture = crown_tex
	header.add_child(crest_ico)

	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_col.add_theme_constant_override("separation", 1)
	header.add_child(title_col)

	var title_lbl: Label = PopuhovoTheme.make_label(
		"«Развитие деревни Попухово»",
		20,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_col.add_child(title_lbl)

	var sub_lbl: Label = PopuhovoTheme.make_label(
		"Улучшай постройки ради утреннего дохода, деревенских бонусов и преображения Попухово",
		12,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT,
		false
	)
	title_col.add_child(sub_lbl)

	# Rainbow Buttons Treasury Pill
	_buttons_badge = PanelContainer.new()
	_buttons_badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_buttons_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var t_gold_pill: Texture2D = _get_cached_tex(PATH_BTN_GOLD_NORMAL)
	if t_gold_pill != null:
		_buttons_badge.add_theme_stylebox_override("panel", _make_9slice(t_gold_pill, 12.0, 12.0, 8.0, 8.0, 12.0, 12.0, 6.0, 6.0))
	else:
		_buttons_badge.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 6))
	header.add_child(_buttons_badge)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 6)
	_buttons_badge.add_child(btn_row)

	var rb_ico := TextureRect.new()
	rb_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rb_ico.custom_minimum_size = Vector2(20.0, 20.0)
	rb_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rb_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rb_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rb_ico.texture = _get_cached_tex(ICON_RAINBOW_BUTTON)
	btn_row.add_child(rb_ico)

	_buttons_lbl = PopuhovoTheme.make_label(
		"0 пуг.",
		14,
		Color("#2D1404"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_buttons_lbl.add_theme_color_override("font_outline_color", Color(1.0, 0.97, 0.78, 0.65))
	_buttons_lbl.add_theme_constant_override("outline_size", 1)
	btn_row.add_child(_buttons_lbl)

	# Secondary Parchment Close Button
	var close_btn := Button.new()
	close_btn.text = "Закрыть [Esc]"
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_style_parchment_button(close_btn, 14, Vector2(124.0, 38.0))
	close_btn.pressed.connect(close_modal)
	header.add_child(close_btn)

	# --- 2. Royal Velvet & Gold Prosperity & Passive Income Banner ---
	var summary_banner := PanelContainer.new()
	summary_banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary_banner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	summary_banner.add_theme_stylebox_override("panel", _make_banner_style())
	root_vbox.add_child(summary_banner)

	var sum_row := HBoxContainer.new()
	sum_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sum_row.add_theme_constant_override("separation", 10)
	summary_banner.add_child(sum_row)

	var sum_ico := TextureRect.new()
	sum_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sum_ico.custom_minimum_size = Vector2(22.0, 22.0)
	sum_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sum_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sum_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sum_ico.texture = _get_cached_tex(ICON_STAR_TROPHY)
	sum_row.add_child(sum_ico)

	_income_summary_lbl = PopuhovoTheme.make_label(
		"✦ Улучшай здания деревни, чтобы открыть утренний доход и новые бонусы!",
		12,
		COL_GOLD_TEXT,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_income_summary_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_income_summary_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_income_summary_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sum_row.add_child(_income_summary_lbl)

	_prosperity_badge = PanelContainer.new()
	_prosperity_badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_prosperity_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_prosperity_badge.add_theme_stylebox_override("panel", _make_badge_style(false))
	sum_row.add_child(_prosperity_badge)

	_prosperity_lbl = PopuhovoTheme.make_label(
		"Процветание: 4 / 12 ★",
		13,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	_prosperity_badge.add_child(_prosperity_lbl)

	# --- 3. Warm Emerald Celebration Banner (revealed after building an upgrade) ---
	_celebration_panel = PanelContainer.new()
	_celebration_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_celebration_panel.visible = false
	_celebration_panel.add_theme_stylebox_override("panel", _make_badge_style(true))
	root_vbox.add_child(_celebration_panel)

	var cel_row := HBoxContainer.new()
	cel_row.alignment = BoxContainer.ALIGNMENT_CENTER
	cel_row.add_theme_constant_override("separation", 8)
	_celebration_panel.add_child(cel_row)

	var cel_ico := TextureRect.new()
	cel_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cel_ico.custom_minimum_size = Vector2(20.0, 20.0)
	cel_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cel_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cel_ico.texture = crown_tex
	cel_row.add_child(cel_ico)

	_celebration_lbl = PopuhovoTheme.make_label(
		"",
		13,
		COL_CREAM_TEXT,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	_celebration_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_celebration_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cel_row.add_child(_celebration_lbl)

	# --- 4. Symmetrical 2x2 Building Cards Grid (fits cleanly with ZERO scrollbar at 1280x720) ---
	_scroll = ScrollContainer.new()
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	PopuhovoTheme.style_scroll_container(_scroll, 6)
	root_vbox.add_child(_scroll)

	var grid_margin := MarginContainer.new()
	grid_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid_margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid_margin.mouse_filter = Control.MOUSE_FILTER_PASS
	grid_margin.add_theme_constant_override("margin_right", 2)
	grid_margin.add_theme_constant_override("margin_top", 2)
	grid_margin.add_theme_constant_override("margin_bottom", 2)
	_scroll.add_child(grid_margin)

	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 12)
	_grid.add_theme_constant_override("v_separation", 8)
	_grid.mouse_filter = Control.MOUSE_FILTER_PASS
	grid_margin.add_child(_grid)


# ==============================================================================
# REFRESH & CARD RENDERING
# ==============================================================================

func _update_header_badges() -> void:
	if _buttons_lbl != null:
		_buttons_lbl.text = "%d пуг." % FluffSystem.rainbow_buttons

	var defs: Array[Dictionary] = FluffSystem.get_village_upgrade_defs()
	var total_stars: int = 0
	var max_stars: int = defs.size() * 3
	for bdef: Dictionary in defs:
		var bid: String = str(bdef.get("id", ""))
		total_stars += FluffSystem.get_village_upgrade_level(bid)

	if _prosperity_lbl != null and _prosperity_badge != null:
		var is_maxed_all: bool = total_stars >= max_stars and max_stars > 0
		_prosperity_badge.add_theme_stylebox_override("panel", _make_badge_style(is_maxed_all))
		if is_maxed_all:
			_prosperity_lbl.text = "★ %d / %d ★ Расцвет!" % [total_stars, max_stars]
			_prosperity_lbl.add_theme_color_override("font_color", COL_GOLD_TEXT)
		else:
			_prosperity_lbl.text = "Процветание: %d / %d ★" % [total_stars, max_stars]
			_prosperity_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)

	if _income_summary_lbl != null:
		var active_perks: Array[String] = []
		var bakery_lv: int = FluffSystem.get_village_upgrade_level("bakery")
		var green_lv: int = FluffSystem.get_village_upgrade_level("greenhouse")
		var pond_lv: int = FluffSystem.get_village_upgrade_level("pond")
		var plaza_lv: int = FluffSystem.get_village_upgrade_level("plaza")
		if bakery_lv >= 3:
			active_perks.append("Утренний доход: +8 пуг./утро")
		elif bakery_lv >= 2:
			active_perks.append("Пекарня: +25% чаевых")
		if green_lv >= 2:
			active_perks.append("Оранжерея: росяной полив утром")
		if pond_lv >= 3:
			active_perks.append("Пруд: +12% скорости")
		elif pond_lv >= 2:
			active_perks.append("Пруд: аура чистоты")
		if plaza_lv >= 3:
			active_perks.append("Площадь: ×2 за поручения")
		elif plaza_lv >= 2:
			active_perks.append("Площадь: +30% за поток")

		if active_perks.is_empty():
			_income_summary_lbl.text = "✦ Улучши Пекарню (Ур. III) для +8 пуг. каждое утро и Оранжерею (Ур. II) для росяного полива!"
			_income_summary_lbl.add_theme_color_override("font_color", Color("#F4E4C4"))
		else:
			_income_summary_lbl.text = "★ Активно в деревне: %s" % " · ".join(active_perks)
			_income_summary_lbl.add_theme_color_override("font_color", COL_GOLD_TEXT)


func _rebuild_building_cards() -> void:
	if _grid == null:
		return
	for ch: Node in _grid.get_children():
		_grid.remove_child(ch)
		ch.queue_free()

	var defs: Array[Dictionary] = FluffSystem.get_village_upgrade_defs()
	for bdef: Dictionary in defs:
		var card: PanelContainer = _create_building_card(bdef)
		_grid.add_child(card)
	PopuhovoTheme.set_scroll_children_pass(_grid)


func _create_building_card(bdef: Dictionary) -> PanelContainer:
	var bid: String = str(bdef.get("id", ""))
	var title: String = str(bdef.get("title", "Здание Попухово"))
	var level: int = FluffSystem.get_village_upgrade_level(bid)
	var can_build: bool = level < 3 and FluffSystem.can_upgrade_village_building(bid)
	var tiers_raw: Variant = bdef.get("tiers", [])
	var tiers: Array = tiers_raw as Array if tiers_raw is Array else []

	var frame_kind: String = "royal" if level >= 3 else ("gold" if can_build else "wood")
	var card := PanelContainer.new()
	card.name = "UpgradeCard_%s" % bid
	card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.custom_minimum_size = Vector2(390.0, 214.0)
	card.mouse_filter = Control.MOUSE_FILTER_PASS
	card.add_theme_stylebox_override("panel", _make_card_frame_style(frame_kind))

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 5)
	vbox.mouse_filter = Control.MOUSE_FILTER_PASS
	card.add_child(vbox)

	# --- Card Top Row: Crisp Uniform 1px Icon Inset + Title + Star Pips + Status Pill ---
	var top_row := HBoxContainer.new()
	top_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_theme_constant_override("separation", 10)
	top_row.mouse_filter = Control.MOUSE_FILTER_PASS
	vbox.add_child(top_row)

	var icon_inset := PanelContainer.new()
	icon_inset.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon_inset.custom_minimum_size = Vector2(48.0, 48.0)
	icon_inset.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon_inset.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ico_bg: Color = Color("#FFF4D2") if (level >= 3 or can_build) else Color("#F8EED8")
	var ico_border: Color = Color("#C8942E") if (level >= 3 or can_build) else Color("#9C764B")
	icon_inset.add_theme_stylebox_override("panel", _make_uniform_inset(ico_bg, ico_border, 6, 6))
	top_row.add_child(icon_inset)

	var b_ico := TextureRect.new()
	b_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	b_ico.custom_minimum_size = Vector2(34.0, 34.0)
	b_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	b_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	b_ico.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b_ico.texture = _resolve_building_icon(bdef)
	icon_inset.add_child(b_ico)

	var head_col := VBoxContainer.new()
	head_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head_col.add_theme_constant_override("separation", 4)
	head_col.mouse_filter = Control.MOUSE_FILTER_PASS
	top_row.add_child(head_col)

	var title_row := HBoxContainer.new()
	title_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_theme_constant_override("separation", 6)
	title_row.mouse_filter = Control.MOUSE_FILTER_PASS
	head_col.add_child(title_row)

	var title_lbl: Label = PopuhovoTheme.make_label(
		title,
		15,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.clip_text = true
	title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_row.add_child(title_lbl)

	# Compact right-side level star badge
	var stars_str: String = ""
	for s_i: int in range(3):
		stars_str += "★" if s_i < level else "✦"
	var star_lbl: Label = PopuhovoTheme.make_label(
		stars_str,
		14,
		Color("#B87408") if level >= 2 else Color("#8C6838"),
		HORIZONTAL_ALIGNMENT_RIGHT,
		false,
		true
	)
	star_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	star_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_row.add_child(star_lbl)

	head_col.add_child(_make_tier_pip_bar(level))

	# --- Active Perk Strip (when level >= 2) ---
	if level >= 2:
		var active_lines: Array[String] = []
		for t_raw: Variant in tiers:
			if t_raw is Dictionary:
				var td: Dictionary = t_raw as Dictionary
				var t_lvl: int = int(td.get("level", 0))
				if t_lvl <= level:
					var perk_txt: String = str(td.get("perk", ""))
					if not perk_txt.is_empty():
						active_lines.append("✓ Ур. %d: %s" % [t_lvl, perk_txt])
		if not active_lines.is_empty():
			var active_box := PanelContainer.new()
			active_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			if level >= 3:
				active_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
			active_box.mouse_filter = Control.MOUSE_FILTER_PASS
			active_box.add_theme_stylebox_override(
				"panel",
				_make_uniform_inset(Color(0.90, 0.96, 0.85, 0.90), Color(0.42, 0.66, 0.36, 0.82), 8, 4)
			)
			vbox.add_child(active_box)

			var active_lbl: Label = PopuhovoTheme.make_label(
				"\n".join(active_lines),
				11,
				COL_PERK_ACTIVE,
				HORIZONTAL_ALIGNMENT_LEFT,
				false,
				true
			)
			active_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			active_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			active_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			active_box.add_child(active_lbl)

	# --- Max Level Royal Emerald Seal OR Next Tier Preview & Upgrade CTA ---
	if level >= 3:
		var seal := PanelContainer.new()
		seal.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		seal.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		seal.add_theme_stylebox_override("panel", _make_badge_style(true))
		vbox.add_child(seal)

		var seal_row := HBoxContainer.new()
		seal_row.alignment = BoxContainer.ALIGNMENT_CENTER
		seal_row.add_theme_constant_override("separation", 8)
		seal.add_child(seal_row)

		var crown_ico := TextureRect.new()
		crown_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		crown_ico.custom_minimum_size = Vector2(22.0, 22.0)
		crown_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		crown_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		crown_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var c_tex: Texture2D = _get_cached_tex(ICON_CROWN_GOLD)
		if c_tex == null:
			c_tex = _get_cached_tex(ICON_HUD_CROWN)
		crown_ico.texture = c_tex
		seal_row.add_child(crown_ico)

		var seal_col := VBoxContainer.new()
		seal_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		seal_col.add_theme_constant_override("separation", 1)
		seal_row.add_child(seal_col)

		var seal_title: Label = PopuhovoTheme.make_label(
			"★ Высший расцвет! Деревня сияет!",
			13,
			COL_GOLD_TEXT,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			true
		)
		seal_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		seal_col.add_child(seal_title)

		var seal_sub: Label = PopuhovoTheme.make_label(
			"✦ Все улучшения и бонусы постройки работают в полную силу",
			11,
			COL_SEAL_SUB,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			false
		)
		seal_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		seal_col.add_child(seal_sub)
	else:
		var next_tier: Dictionary = _find_tier_dict(tiers, level + 1)
		var next_lvl: int = int(next_tier.get("level", level + 1))
		var tier_name: String = str(next_tier.get("name", "Новое улучшение"))
		var visual_desc: String = str(next_tier.get("visual", ""))
		var perk_desc: String = str(next_tier.get("perk", ""))
		var cost_buttons: int = int(next_tier.get("cost_buttons", 0))
		var cost_items_raw: Variant = next_tier.get("cost_items", {})
		var cost_items: Dictionary = cost_items_raw as Dictionary if cost_items_raw is Dictionary else {}

		var preview_box := PanelContainer.new()
		preview_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		preview_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
		preview_box.mouse_filter = Control.MOUSE_FILTER_PASS
		preview_box.add_theme_stylebox_override(
			"panel",
			_make_uniform_inset(
				Color(0.99, 0.96, 0.89, 0.92),
				Color(0.84, 0.66, 0.30, 0.85) if can_build else Color(0.76, 0.63, 0.44, 0.72),
				8,
				4
			)
		)
		vbox.add_child(preview_box)

		var prev_vbox := VBoxContainer.new()
		prev_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		prev_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		prev_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		prev_vbox.add_theme_constant_override("separation", 2)
		prev_vbox.mouse_filter = Control.MOUSE_FILTER_PASS
		preview_box.add_child(prev_vbox)

		var tier_lbl: Label = PopuhovoTheme.make_label(
			"✦ Ур. %d · %s" % [next_lvl, tier_name],
			12,
			COL_TIER_TITLE,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			true
		)
		tier_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tier_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		prev_vbox.add_child(tier_lbl)

		if not perk_desc.is_empty():
			var perk_lbl: Label = PopuhovoTheme.make_label(
				"★ %s" % perk_desc,
				11,
				COL_PERK_ACTIVE,
				HORIZONTAL_ALIGNMENT_LEFT,
				false,
				true
			)
			perk_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			perk_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			prev_vbox.add_child(perk_lbl)

		if not visual_desc.is_empty():
			var vis_lbl: Label = PopuhovoTheme.make_label(
				visual_desc,
				11,
				PopuhovoTheme.INK_MUTED,
				HORIZONTAL_ALIGNMENT_LEFT,
				false,
				false
			)
			vis_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			vis_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			prev_vbox.add_child(vis_lbl)

		# Cost Pills Row
		var cost_flow := HFlowContainer.new()
		cost_flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cost_flow.add_theme_constant_override("h_separation", 6)
		cost_flow.add_theme_constant_override("v_separation", 4)
		cost_flow.mouse_filter = Control.MOUSE_FILTER_PASS
		vbox.add_child(cost_flow)

		var missing_parts: Array[String] = []
		var have_buttons: int = FluffSystem.rainbow_buttons
		var enough_buttons: bool = have_buttons >= cost_buttons
		if not enough_buttons:
			missing_parts.append("Пуговки (%d/%d)" % [have_buttons, cost_buttons])
		cost_flow.add_child(_make_cost_pill(
			_load_tex_or_fallback(ICON_RAINBOW_BUTTON, "button"),
			"Пуговки",
			have_buttons,
			cost_buttons,
			enough_buttons
		))

		for iid_raw: Variant in cost_items.keys():
			var iid: String = str(iid_raw)
			var need_cnt: int = int(cost_items.get(iid_raw, 0))
			var have_cnt: int = FluffSystem.get_item_count(iid)
			var enough_item: bool = have_cnt >= need_cnt
			var item_name: String = _get_localized_item_name(iid)
			if not enough_item:
				missing_parts.append("%s (%d/%d)" % [item_name, have_cnt, need_cnt])
			cost_flow.add_child(_make_cost_pill(
				_resolve_item_icon(iid),
				item_name,
				have_cnt,
				need_cnt,
				enough_item
			))

		# Symmetrical Gilded Upgrade CTA Button (or Locked Stone Seal when short on resources)
		var build_btn := Button.new()
		build_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_gilded_button(build_btn, 13, Vector2(180.0, 32.0))
		build_btn.disabled = not can_build
		if can_build:
			build_btn.text = "★ Построить Ур. %d! ★" % next_lvl
			build_btn.tooltip_text = "Улучшить «%s» до уровня %d (+8 к Короне)" % [title, next_lvl]
		else:
			build_btn.text = "Собери ресурсы для Ур. %d" % next_lvl
			build_btn.add_theme_constant_override("outline_size", 0)
			build_btn.tooltip_text = "Не хватает: %s" % ", ".join(missing_parts)
		var bound_bid: String = bid
		build_btn.pressed.connect(func() -> void: _on_upgrade_pressed(bound_bid))
		vbox.add_child(build_btn)

	return card


func _make_tier_pip_bar(level: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var roman: Array[String] = ["I", "II", "III"]
	for idx: int in range(3):
		var tier_num: int = idx + 1
		var unlocked: bool = level >= tier_num

		var pip := PanelContainer.new()
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var bg_c: Color = Color("#2C190B") if unlocked else Color("#EFE5D2")
		var br_c: Color = Color("#E6B840") if unlocked else Color("#B89E78")
		pip.add_theme_stylebox_override("panel", _make_uniform_inset(bg_c, br_c, 7, 2))

		var glyph: String = "★" if unlocked else "✦"
		var txt_col: Color = COL_GOLD_TEXT if unlocked else PopuhovoTheme.INK_MUTED
		var lbl: Label = PopuhovoTheme.make_label(
			"%s Ур. %s" % [glyph, roman[idx]],
			11,
			txt_col,
			HORIZONTAL_ALIGNMENT_CENTER,
			false,
			unlocked
		)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pip.add_child(lbl)
		row.add_child(pip)

		if idx < 2:
			var sep: Label = PopuhovoTheme.make_label(
				"·",
				11,
				PopuhovoTheme.INK_MUTED,
				HORIZONTAL_ALIGNMENT_CENTER,
				false,
				true
			)
			sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(sep)

	return row


func _make_cost_pill(
	icon_tex: Texture2D,
	item_label: String,
	have_cnt: int,
	need_cnt: int,
	enough: bool
) -> PanelContainer:
	var pill := PanelContainer.new()
	pill.mouse_filter = Control.MOUSE_FILTER_PASS
	var bg_c: Color = Color(0.90, 0.96, 0.86, 0.92) if enough else Color(0.98, 0.90, 0.87, 0.94)
	var br_c: Color = Color(0.42, 0.68, 0.36, 0.82) if enough else Color(0.78, 0.38, 0.28, 0.78)
	pill.add_theme_stylebox_override("panel", _make_uniform_inset(bg_c, br_c, 7, 3))
	pill.tooltip_text = "%s: есть %d, нужно %d" % [item_label, have_cnt, need_cnt]

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_child(row)

	var ico := TextureRect.new()
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.custom_minimum_size = Vector2(17.0, 17.0)
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ico.texture = icon_tex
	row.add_child(ico)

	var status_glyph: String = "✓ " if enough else ""
	var lbl: Label = PopuhovoTheme.make_label(
		"%s%s %d/%d" % [status_glyph, item_label, have_cnt, need_cnt],
		11,
		COL_ENOUGH if enough else COL_SHORT,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(lbl)

	return pill


# ==============================================================================
# UPGRADE ACTION & CELEBRATION
# ==============================================================================

func _on_upgrade_pressed(building_id: String) -> void:
	if not FluffSystem.can_upgrade_village_building(building_id):
		AudioSystem.play_ui_click()
		return
	_is_upgrading = true
	var res: Dictionary = FluffSystem.upgrade_village_building(building_id)
	_is_upgrading = false
	if not bool(res.get("ok", false)):
		return
	AudioSystem.play_celebrate_chord()
	var new_lvl: int = int(res.get("level", FluffSystem.get_village_upgrade_level(building_id)))
	var tier_raw: Variant = res.get("tier", {})
	var tier_dict: Dictionary = tier_raw as Dictionary if tier_raw is Dictionary else {}
	var tier_name: String = str(tier_dict.get("name", ""))
	var b_title: String = _get_building_title(building_id)
	_show_celebration_banner(b_title, tier_name, new_lvl)
	refresh_all()


func _show_celebration_banner(building_title: String, tier_name: String, new_level: int) -> void:
	if _celebration_panel == null or _celebration_lbl == null:
		return
	var suffix: String = " Деревня сияет!" if new_level >= 3 else " Обновления уже видны в деревне!"
	_celebration_lbl.text = "★ Построено: %s — «%s» (Ур. %d)! +8 к Короне!%s" % [
		building_title,
		tier_name,
		new_level,
		suffix,
	]
	_celebration_panel.visible = true
	_celebration_panel.modulate = Color(1.0, 1.0, 1.0, 0.0)
	if _celebration_tween != null and _celebration_tween.is_valid():
		_celebration_tween.kill()
	_celebration_tween = create_tween()
	_celebration_tween.tween_property(_celebration_panel, "modulate:a", 1.0, 0.22)
	_celebration_tween.tween_interval(5.0)
	_celebration_tween.tween_property(_celebration_panel, "modulate:a", 0.0, 0.45)
	_celebration_tween.tween_callback(func() -> void:
		if _celebration_panel != null:
			_celebration_panel.visible = false
	)


# ==============================================================================
# HELPERS & ICON RESOLUTION
# ==============================================================================

func _find_tier_dict(tiers: Array, target_level: int) -> Dictionary:
	for t_raw: Variant in tiers:
		if t_raw is Dictionary:
			var td: Dictionary = t_raw as Dictionary
			if int(td.get("level", 0)) == target_level:
				return td
	return {}


func _get_building_title(building_id: String) -> String:
	for bdef: Dictionary in FluffSystem.get_village_upgrade_defs():
		if str(bdef.get("id", "")) == building_id:
			return str(bdef.get("title", building_id))
	return building_id


func _get_localized_item_name(item_id: String) -> String:
	var item_def: Dictionary = DataRegistry.get_item(item_id)
	var name_key: String = str(item_def.get("name_key", ""))
	if not name_key.is_empty():
		return DataRegistry.loc(name_key)
	return item_id


func _resolve_building_icon(bdef: Dictionary) -> Texture2D:
	var bid: String = str(bdef.get("id", ""))
	var raw_icon: String = str(bdef.get("icon", ""))
	if not raw_icon.is_empty():
		var tex: Texture2D = _get_cached_tex(raw_icon)
		if tex != null:
			return tex
	var fb_path: String = str(BUILDING_ICON_FALLBACK.get(bid, ICON_HUD_CROWN))
	return _load_tex_or_fallback(fb_path, bid)


func _resolve_item_icon(item_id: String) -> Texture2D:
	var item_def: Dictionary = DataRegistry.get_item(item_id)
	var icon_path: String = str(item_def.get("icon", ""))
	if not icon_path.is_empty():
		var tex: Texture2D = _get_cached_tex(icon_path)
		if tex != null:
			return tex
	return _load_tex_or_fallback("", item_id)


func _load_tex_or_fallback(path: String, key: String) -> Texture2D:
	if not path.is_empty():
		var loaded: Texture2D = _get_cached_tex(path)
		if loaded != null:
			return loaded
	if _fallback_tex_cache.has(key):
		return _fallback_tex_cache[key] as Texture2D
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	var accent: Color = Color(0.96, 0.78, 0.30, 1.0)
	if key == "pond":
		accent = Color(0.42, 0.86, 0.96, 1.0)
	elif key == "greenhouse":
		accent = Color(0.48, 0.86, 0.44, 1.0)
	elif key == "bakery":
		accent = Color(0.94, 0.62, 0.30, 1.0)
	for y: int in range(3, 13):
		for x: int in range(3, 13):
			var d: float = Vector2(float(x) - 7.5, float(y) - 7.5).length()
			if d <= 5.2:
				var col: Color = accent if d <= 3.8 else Color(0.24, 0.14, 0.06, 1.0)
				img.set_pixel(x, y, col)
	img.set_pixel(6, 6, Color(1.0, 0.98, 0.86, 1.0))
	img.set_pixel(7, 5, Color(1.0, 0.98, 0.86, 1.0))
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	_fallback_tex_cache[key] = tex
	return tex
