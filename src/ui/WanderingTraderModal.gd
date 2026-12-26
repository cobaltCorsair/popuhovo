class_name WanderingTraderModal
extends Control

## Cozy Royal Storybook barter stall modal for «Шустрик-Меняла · Лавка диковинок».
## Opens on EventBus.trader_requested and trades berries/forage/rainbow buttons for
## yard blueprints, starlight dust, mystery bundles, and seasonal treats.

const BASE_MODAL_SIZE: Vector2 = Vector2(864.0, 590.0)

const PATH_WING_BANNER_BG: String = "res://assets/original/ui/museum_wing_banner_bg.png"
const PATH_CARD_WOOD: String = "res://assets/original/ui/ui_card_frame_wood.png"
const PATH_CARD_GOLD: String = "res://assets/original/ui/ui_card_frame_gold.png"
const PATH_CARD_ROYAL: String = "res://assets/original/ui/ui_card_frame_royal.png"
const PATH_PORTRAIT_FRAME: String = "res://assets/original/ui/ui_flock_portrait_frame.png"
const PATH_PORTRAIT_FRAME_GOLD: String = "res://assets/original/ui/ui_flock_portrait_frame_gold.png"
const PATH_BTN_GOLD_NORMAL: String = "res://assets/original/ui/museum_btn_gold_normal.png"
const PATH_BTN_GOLD_HOVER: String = "res://assets/original/ui/museum_btn_gold_hover.png"
const PATH_BTN_PARCH_NORMAL: String = "res://assets/original/ui/ui_btn_parchment_normal.png"
const PATH_BTN_PARCH_HOVER: String = "res://assets/original/ui/ui_btn_parchment_hover.png"
const PATH_BADGE_IN_HALL: String = "res://assets/original/ui/museum_badge_in_hall.png"
const PATH_BADGE_LOCKED: String = "res://assets/original/ui/museum_badge_locked.png"

const PARCHMENT_BACKING: Color = Color("#F6EBD4")

const FALLBACK_ICON := "res://assets/original/ui/icon_berry_pip_full.png"
const TEX_RAINBOW_BUTTON: Texture2D = preload("res://assets/original/icons/icon_rainbow_button.png")
const GREETING_LINES: Array[String] = [
	"«Ягоды и радужные пуговки на чертежи, диковинки и сезонный завоз — меняемся без монет!»",
	"«Свежий сезонный завоз! Приноси сладкие ягоды и пуговки, а я поделюсь чудесами!»",
	"«У Шустрика всё по-честному: дары леса и радужные пуговки за редкие сокровища!»",
]
const THANK_YOU_LINES: Array[String] = [
	"«По рукам, пушочек! Забирай диковинку — носи и пользуйся на радость!»",
	"«Ох, какие отборные дары! С таким обменом и день сразу светлее!»",
	"«Сделка века в Попухово! Заглядывай ещё — у меня в рюкзаке полно чудес!»",
]

var _tex_cache: Dictionary = {}
var _scrim: ColorRect
var _panel: PanelContainer
var _portrait_rect: TextureRect
var _subtitle_lbl: Label
var _buttons_lbl: Label
var _season_badge: PanelContainer
var _season_badge_lbl: Label
var _trades_lbl: Label
var _scroll: ScrollContainer
var _offers_vbox: VBoxContainer
var _greeting_idx: int = 0
var _thanks_idx: int = 0


func _init() -> void:
	name = "WanderingTraderModal"


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()

	if not EventBus.trader_requested.is_connected(open_modal):
		EventBus.trader_requested.connect(open_modal)
	if not EventBus.item_collected.is_connected(_on_inventory_changed):
		EventBus.item_collected.connect(_on_inventory_changed)
	if not EventBus.yard_decor_changed.is_connected(_on_yard_decor_changed):
		EventBus.yard_decor_changed.connect(_on_yard_decor_changed)
	if not EventBus.season_changed.is_connected(_on_season_changed):
		EventBus.season_changed.connect(_on_season_changed)
	if not EventBus.day_changed.is_connected(_on_day_changed):
		EventBus.day_changed.connect(_on_day_changed)
	if not EventBus.rainbow_buttons_changed.is_connected(_on_rainbow_buttons_changed):
		EventBus.rainbow_buttons_changed.connect(_on_rainbow_buttons_changed)
	if not EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.connect(close_modal)

	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_sync_layout):
		vp.size_changed.connect(_sync_layout)
	if not resized.is_connected(_sync_layout):
		resized.connect(_sync_layout)
	call_deferred("_sync_layout")


func _exit_tree() -> void:
	if EventBus.trader_requested.is_connected(open_modal):
		EventBus.trader_requested.disconnect(open_modal)
	if EventBus.item_collected.is_connected(_on_inventory_changed):
		EventBus.item_collected.disconnect(_on_inventory_changed)
	if EventBus.yard_decor_changed.is_connected(_on_yard_decor_changed):
		EventBus.yard_decor_changed.disconnect(_on_yard_decor_changed)
	if EventBus.season_changed.is_connected(_on_season_changed):
		EventBus.season_changed.disconnect(_on_season_changed)
	if EventBus.day_changed.is_connected(_on_day_changed):
		EventBus.day_changed.disconnect(_on_day_changed)
	if EventBus.rainbow_buttons_changed.is_connected(_on_rainbow_buttons_changed):
		EventBus.rainbow_buttons_changed.disconnect(_on_rainbow_buttons_changed)
	if EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.disconnect(close_modal)
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_sync_layout):
		vp.size_changed.disconnect(_sync_layout)


# ==============================================================================
# 9-SLICE STORYBOOK STYLE HELPERS
# ==============================================================================

func _get_cached_tex(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	if ResourceLoader.exists(path):
		var res: Resource = load(path)
		if res is Texture2D:
			_tex_cache[path] = res
			return res as Texture2D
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


func _make_card_style(kind: String, pad_x: float = 14.0, pad_y: float = 11.0) -> StyleBox:
	var path: String = PATH_CARD_WOOD
	if kind == "gold":
		path = PATH_CARD_GOLD
	elif kind == "royal":
		path = PATH_CARD_ROYAL
	var tex: Texture2D = _get_cached_tex(path)
	if tex != null:
		return _make_9slice(tex, 20.0, 20.0, 20.0, 20.0, pad_x, pad_x, pad_y, pad_y)
	return PopuhovoTheme.make_birch_box(int(pad_x), int(pad_y))


func _make_banner_style() -> StyleBox:
	var tex: Texture2D = _get_cached_tex(PATH_WING_BANNER_BG)
	if tex != null:
		return _make_9slice(tex, 18.0, 18.0, 14.0, 14.0, 14.0, 14.0, 10.0, 10.0)
	return PopuhovoTheme.make_wood_box(14, 10)


func _make_owned_badge_style() -> StyleBox:
	var tex: Texture2D = _get_cached_tex(PATH_BADGE_IN_HALL)
	if tex != null:
		return _make_9slice(tex, 12.0, 12.0, 8.0, 8.0, 12.0, 12.0, 6.0, 6.0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#24683C")
	sb.border_color = Color("#E8C050")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 7
	sb.content_margin_bottom = 7
	return sb


func _style_gold_button(btn: Button, font_size: int = 14, min_sz: Vector2 = Vector2(126.0, 40.0)) -> void:
	btn.custom_minimum_size = min_sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", Color("#2D1404"))
	btn.add_theme_color_override("font_hover_color", Color("#1C0B02"))
	btn.add_theme_color_override("font_pressed_color", Color("#2D1404"))
	btn.add_theme_color_override("font_disabled_color", Color("#6B5540"))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.97, 0.78, 0.72))
	btn.add_theme_constant_override("outline_size", 1)
	var t_norm: Texture2D = _get_cached_tex(PATH_BTN_GOLD_NORMAL)
	var t_hov: Texture2D = _get_cached_tex(PATH_BTN_GOLD_HOVER)
	var t_dis: Texture2D = _get_cached_tex(PATH_BADGE_LOCKED)
	if t_norm != null:
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 12.0, 12.0, 9.0, 9.0, 12.0, 12.0, 6.0, 6.0))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_norm, 12.0, 12.0, 9.0, 9.0, 12.0, 12.0, 7.0, 5.0))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 12.0, 12.0, 9.0, 9.0, 12.0, 12.0, 6.0, 6.0))
	if t_dis != null:
		btn.add_theme_stylebox_override("disabled", _make_9slice(t_dis, 12.0, 12.0, 8.0, 8.0, 12.0, 12.0, 6.0, 6.0))


func _style_parchment_button(btn: Button, font_size: int = 13, min_sz: Vector2 = Vector2(120.0, 36.0)) -> void:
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
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 12.0, 12.0, 9.0, 9.0, 12.0, 12.0, 5.0, 5.0))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_norm, 12.0, 12.0, 9.0, 9.0, 12.0, 12.0, 6.0, 4.0))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 12.0, 12.0, 9.0, 9.0, 12.0, 12.0, 5.0, 5.0))
	if t_dis != null:
		btn.add_theme_stylebox_override("disabled", _make_9slice(t_dis, 12.0, 12.0, 8.0, 8.0, 12.0, 12.0, 5.0, 5.0))


func _make_framed_medallion(box_size: Vector2, is_gold: bool = true, patch_px: int = 12) -> Dictionary:
	var outer := Control.new()
	outer.custom_minimum_size = box_size
	outer.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	outer.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.offset_left = 5.0
	bg.offset_top = 5.0
	bg.offset_right = -5.0
	bg.offset_bottom = -5.0
	bg.color = PARCHMENT_BACKING
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outer.add_child(bg)

	var clip := Control.new()
	clip.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	clip.offset_left = 6.0
	clip.offset_top = 6.0
	clip.offset_right = -6.0
	clip.offset_bottom = -6.0
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outer.add_child(clip)

	var center_box := CenterContainer.new()
	center_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.add_child(center_box)

	var frame := NinePatchRect.new()
	frame.texture = _get_cached_tex(PATH_PORTRAIT_FRAME_GOLD if is_gold else PATH_PORTRAIT_FRAME)
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.patch_margin_left = patch_px
	frame.patch_margin_right = patch_px
	frame.patch_margin_top = patch_px
	frame.patch_margin_bottom = patch_px
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outer.add_child(frame)

	return {"root": outer, "center": center_box, "bg": bg, "frame": frame}


# ==============================================================================
# UI CONSTRUCTION
# ==============================================================================

func _build_ui() -> void:
	_scrim = ColorRect.new()
	_scrim.name = "BackdropScrim"
	_scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_scrim.color = Color(0.06, 0.035, 0.03, 0.64)
	_scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	_scrim.gui_input.connect(_on_scrim_gui_input)
	add_child(_scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_panel = PanelContainer.new()
	_panel.name = "TraderPanel"
	_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_panel.custom_minimum_size = BASE_MODAL_SIZE
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(24, 18))
	center.add_child(_panel)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 10)
	_panel.add_child(root_vbox)

	# --- ROYAL HEADER BANNER ---
	var header_banner := PanelContainer.new()
	header_banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_banner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	header_banner.add_theme_stylebox_override("panel", _make_banner_style())
	root_vbox.add_child(header_banner)

	var hdr := HBoxContainer.new()
	hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_theme_constant_override("separation", 14)
	header_banner.add_child(hdr)

	# Ornate Gold Portrait Medallion over Soft Warm Parchment (#F6EBD4)
	var p_med: Dictionary = _make_framed_medallion(Vector2(96.0, 82.0), true, 12)
	hdr.add_child(p_med["root"] as Control)
	var p_center: CenterContainer = p_med["center"] as CenterContainer

	_portrait_rect = TextureRect.new()
	_portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait_rect.custom_minimum_size = Vector2(68.0, 62.0)
	_portrait_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ppath: String = PopuhovoTheme.get_portrait_path("shustrik_trader")
	var ptex: Texture2D = _get_cached_tex(ppath)
	_portrait_rect.texture = ptex
	_portrait_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if (ptex != null and ptex.get_width() >= 100) else CanvasItem.TEXTURE_FILTER_NEAREST
	p_center.add_child(_portrait_rect)

	var hdr_col := VBoxContainer.new()
	hdr_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr_col.add_theme_constant_override("separation", 4)
	hdr.add_child(hdr_col)

	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 8)
	hdr_col.add_child(title_row)

	var title_lbl := PopuhovoTheme.make_label(
		"Шустрик-Меняла · Лавка диковинок",
		20,
		Color("#FFF7DE"),
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title_row.add_child(title_lbl)

	var close_btn := Button.new()
	close_btn.text = "Закрыть [Esc]"
	_style_parchment_button(close_btn, 13, Vector2(120.0, 36.0))
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(func() -> void:
		AudioSystem.play_ui_click()
		close_modal()
	)
	title_row.add_child(close_btn)

	_subtitle_lbl = PopuhovoTheme.make_label(
		GREETING_LINES[0],
		12,
		Color("#F2DFBA"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		false
	)
	_subtitle_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_subtitle_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hdr_col.add_child(_subtitle_lbl)

	var status_row := HFlowContainer.new()
	status_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_row.add_theme_constant_override("h_separation", 8)
	status_row.add_theme_constant_override("v_separation", 4)
	hdr_col.add_child(status_row)

	# Iridescent Rainbow Buttons balance pill
	var buttons_pill := PanelContainer.new()
	buttons_pill.add_theme_stylebox_override("panel", _make_buttons_pill_style())
	status_row.add_child(buttons_pill)

	var buttons_hb := HBoxContainer.new()
	buttons_hb.add_theme_constant_override("separation", 5)
	buttons_pill.add_child(buttons_hb)

	var buttons_ico := TextureRect.new()
	buttons_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	buttons_ico.texture = TEX_RAINBOW_BUTTON
	buttons_ico.custom_minimum_size = Vector2(18.0, 18.0)
	buttons_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	buttons_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	buttons_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	buttons_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	buttons_hb.add_child(buttons_ico)

	_buttons_lbl = PopuhovoTheme.make_label(
		"Радужные пуговки: 0",
		12,
		Color("#5B2C6F"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_buttons_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	buttons_hb.add_child(_buttons_lbl)

	# Seasonal stock badge
	_season_badge = PanelContainer.new()
	_season_badge.add_theme_stylebox_override("panel", _make_season_badge_style(TimeSystem.season_id))
	status_row.add_child(_season_badge)

	_season_badge_lbl = PopuhovoTheme.make_label(
		"Сезонный завоз · %s" % TimeSystem.get_season_title(),
		12,
		Color("#4A3418"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_season_badge_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_season_badge.add_child(_season_badge_lbl)

	var trades_pill := PanelContainer.new()
	trades_pill.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(9, 3))
	status_row.add_child(trades_pill)

	_trades_lbl = PopuhovoTheme.make_label(
		"Обменов: 0",
		12,
		Color("#FFE070"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_trades_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	trades_pill.add_child(_trades_lbl)

	# --- SCROLLABLE OFFER CARDS ---
	_scroll = ScrollContainer.new()
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_vbox.add_child(_scroll)

	_offers_vbox = VBoxContainer.new()
	_offers_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_offers_vbox.add_theme_constant_override("separation", 9)
	PopuhovoTheme.add_scroll_child(_scroll, _offers_vbox, 12)

	_refresh_offers()


# ==============================================================================
# LAYOUT, INPUT & PUBLIC API
# ==============================================================================

func _sync_layout() -> void:
	if _panel == null:
		return
	var vp_size: Vector2 = get_viewport_rect().size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		return
	var target_w: float = minf(BASE_MODAL_SIZE.x, maxf(720.0, vp_size.x - 36.0))
	var target_h: float = minf(BASE_MODAL_SIZE.y, maxf(480.0, vp_size.y - 36.0))
	_panel.custom_minimum_size = Vector2(target_w, target_h)
	_panel.size = Vector2(target_w, target_h)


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
	var is_esc: bool = event.is_action_pressed("toggle_pause")
	if not is_esc and event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo and ke.keycode == KEY_ESCAPE:
			is_esc = true
	if is_esc:
		get_viewport().set_input_as_handled()
		close_modal()


func _on_scrim_gui_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			get_viewport().set_input_as_handled()
			close_modal()


func is_modal_open() -> bool:
	return visible


func open_modal() -> void:
	visible = true
	AudioSystem.play_page_turn()
	if _subtitle_lbl != null:
		_subtitle_lbl.text = GREETING_LINES[_greeting_idx % GREETING_LINES.size()]
		_greeting_idx += 1
	_refresh_offers()
	PopuhovoTheme.sync_modal_lock(get_parent())
	call_deferred("_sync_layout")


func close_modal() -> void:
	if not visible:
		return
	visible = false
	PopuhovoTheme.sync_modal_lock(get_parent())


func _on_inventory_changed(_item_id: String, _amount: int) -> void:
	if visible:
		_refresh_offers()


func _on_yard_decor_changed() -> void:
	if visible:
		_refresh_offers()


func _on_season_changed(_season_id: String) -> void:
	_refresh_header_pills()
	if visible:
		_refresh_offers()


func _on_day_changed(_day: int, _season: String, _total: int, _year: int) -> void:
	_refresh_header_pills()
	if visible:
		_refresh_offers()


func _on_rainbow_buttons_changed(_amount: int) -> void:
	_refresh_header_pills()
	if visible:
		_refresh_offers()


func _get_rainbow_buttons() -> int:
	return FluffSystem.rainbow_buttons


func _make_buttons_pill_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.97, 0.92, 1.0, 0.98)
	sb.border_color = Color("#9F6CC8")
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(7)
	sb.content_margin_left = 7
	sb.content_margin_right = 8
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	return sb


func _make_season_badge_style(season_id: String) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	match season_id:
		"spring":
			sb.bg_color = Color(0.96, 0.92, 0.95, 0.96)
			sb.border_color = Color("#C87DA0")
		"autumn":
			sb.bg_color = Color(0.99, 0.93, 0.84, 0.96)
			sb.border_color = Color("#CC8438")
		"winter":
			sb.bg_color = Color(0.90, 0.96, 1.0, 0.96)
			sb.border_color = Color("#6C9EC8")
		_:
			sb.bg_color = Color(0.99, 0.96, 0.84, 0.96)
			sb.border_color = Color("#C29B38")
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(7)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	return sb


func _make_reward_chip_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.99, 0.95, 0.82, 0.98)
	sb.border_color = Color("#C8932C")
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 6
	sb.content_margin_right = 7
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	return sb


func _refresh_header_pills() -> void:
	if _buttons_lbl != null:
		_buttons_lbl.text = "Радужные пуговки: %d" % _get_rainbow_buttons()
	if _season_badge != null:
		_season_badge.add_theme_stylebox_override("panel", _make_season_badge_style(TimeSystem.season_id))
	if _season_badge_lbl != null:
		_season_badge_lbl.text = "Сезонный завоз · %s" % TimeSystem.get_season_title()
	if _trades_lbl != null:
		_trades_lbl.text = "Обменов: %d" % FluffSystem.trader_trades_done


func _make_cost_chip_style(satisfied: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	if satisfied:
		sb.bg_color = Color(0.89, 0.96, 0.89, 0.95)
		sb.border_color = Color("#6BA676")
	else:
		sb.bg_color = Color(0.98, 0.91, 0.89, 0.95)
		sb.border_color = Color("#CC8B82")
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 6
	sb.content_margin_right = 7
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	return sb


func _refresh_offers() -> void:
	_refresh_header_pills()

	if _offers_vbox == null:
		return
	for ch: Node in _offers_vbox.get_children():
		_offers_vbox.remove_child(ch)
		ch.queue_free()

	var have_buttons: int = _get_rainbow_buttons()
	var offers: Array[Dictionary] = FluffSystem.get_trader_offers()
	for offer: Dictionary in offers:
		var offer_id: String = str(offer.get("id", ""))
		var title: String = str(offer.get("title", offer_id))
		var desc: String = str(offer.get("desc", ""))
		var icon_path: String = str(offer.get("icon", ""))
		var owned: bool = bool(offer.get("owned", false))
		var cost: Dictionary = offer.get("cost", {})
		var cost_buttons: int = int(offer.get("cost_buttons", 0))
		var reward_buttons: int = int(offer.get("reward_buttons", 0))
		var rtype: String = str(offer.get("reward_type", ""))
		var rid_str: String = str(offer.get("reward_id", ""))
		if reward_buttons <= 0 and (rtype == "buttons" or rtype == "rainbow_buttons" or rid_str == "rainbow_buttons"):
			reward_buttons = int(offer.get("reward_qty", 0))
		var affordable: bool = FluffSystem.can_afford_trader_offer(offer) and (have_buttons >= cost_buttons)
		var is_season_hl: bool = bool(offer.get("seasonal_highlight", false))

		var card := PanelContainer.new()
		card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var card_kind := "gold" if (owned or (is_season_hl and affordable)) else ("royal" if affordable else "wood")
		card.add_theme_stylebox_override("panel", _make_card_style(card_kind, 14.0, 11.0))
		_offers_vbox.add_child(card)

		var row := HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override("separation", 12)
		card.add_child(row)

		# Left: Crisp reward icon inside warm parchment medallion (#F6EBD4)
		var t_med: Dictionary = _make_framed_medallion(Vector2(58.0, 58.0), owned or affordable, 10)
		row.add_child(t_med["root"] as Control)
		var t_center: CenterContainer = t_med["center"] as CenterContainer

		var thumb_ico := TextureRect.new()
		thumb_ico.custom_minimum_size = Vector2(38.0, 38.0)
		thumb_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		thumb_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		thumb_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var t_tex: Texture2D = null
		if not icon_path.is_empty():
			t_tex = _get_cached_tex(icon_path)
		if t_tex == null and reward_buttons > 0:
			t_tex = TEX_RAINBOW_BUTTON
		if t_tex == null:
			t_tex = _get_cached_tex(FALLBACK_ICON)
		thumb_ico.texture = t_tex
		thumb_ico.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if (t_tex != null and t_tex.get_width() >= 100) else CanvasItem.TEXTURE_FILTER_NEAREST
		t_center.add_child(thumb_ico)

		# Center: Offer title, description, reward badge & required cost chips
		var info_col := VBoxContainer.new()
		info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		info_col.add_theme_constant_override("separation", 3)
		row.add_child(info_col)

		var offer_title_row := HFlowContainer.new()
		offer_title_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		offer_title_row.add_theme_constant_override("h_separation", 6)
		offer_title_row.add_theme_constant_override("v_separation", 2)
		info_col.add_child(offer_title_row)

		var offer_title := PopuhovoTheme.make_label(
			title,
			15,
			PopuhovoTheme.INK_DARK,
			HORIZONTAL_ALIGNMENT_LEFT,
			true,
			true
		)
		offer_title.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		offer_title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		offer_title_row.add_child(offer_title)

		if reward_buttons > 0:
			var r_chip := PanelContainer.new()
			r_chip.add_theme_stylebox_override("panel", _make_reward_chip_style())
			offer_title_row.add_child(r_chip)

			var r_hb := HBoxContainer.new()
			r_hb.add_theme_constant_override("separation", 4)
			r_chip.add_child(r_hb)

			var r_ico := TextureRect.new()
			r_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			r_ico.texture = TEX_RAINBOW_BUTTON
			r_ico.custom_minimum_size = Vector2(15.0, 15.0)
			r_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			r_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			r_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			r_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
			r_hb.add_child(r_ico)

			var r_lbl := PopuhovoTheme.make_label(
				"+%d пуговок" % reward_buttons,
				11,
				Color("#6A3F08"),
				HORIZONTAL_ALIGNMENT_LEFT,
				false,
				true
			)
			r_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			r_hb.add_child(r_lbl)

		if is_season_hl or bool(offer.get("seasonal", false)) or not str(offer.get("season", "")).is_empty():
			var s_tag := PanelContainer.new()
			var offer_season: String = str(offer.get("season", TimeSystem.season_id))
			s_tag.add_theme_stylebox_override("panel", _make_season_badge_style(offer_season))
			offer_title_row.add_child(s_tag)

			var stag_text: String = ("★ Хит сезона · %s" % TimeSystem.get_season_title(offer_season)) if is_season_hl else TimeSystem.get_season_title(offer_season)
			var s_lbl := PopuhovoTheme.make_label(
				stag_text,
				11,
				Color("#5A3B18"),
				HORIZONTAL_ALIGNMENT_LEFT,
				false,
				true
			)
			s_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			s_tag.add_child(s_lbl)

		var offer_desc := PopuhovoTheme.make_label(
			desc,
			12,
			PopuhovoTheme.INK_MUTED,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			false
		)
		offer_desc.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		offer_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info_col.add_child(offer_desc)

		var req_row := HFlowContainer.new()
		req_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		req_row.add_theme_constant_override("h_separation", 6)
		req_row.add_theme_constant_override("v_separation", 4)
		info_col.add_child(req_row)

		# Iridescent Rainbow Button cost chip
		if cost_buttons > 0:
			var btn_ok: bool = have_buttons >= cost_buttons
			var bchip := PanelContainer.new()
			bchip.add_theme_stylebox_override("panel", _make_cost_chip_style(btn_ok))
			bchip.tooltip_text = "Радужные пуговки: есть %d / нужно %d" % [have_buttons, cost_buttons]
			req_row.add_child(bchip)

			var bchip_hb := HBoxContainer.new()
			bchip_hb.add_theme_constant_override("separation", 4)
			bchip.add_child(bchip_hb)

			var bico := TextureRect.new()
			bico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			bico.texture = TEX_RAINBOW_BUTTON
			bico.custom_minimum_size = Vector2(16.0, 16.0)
			bico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			bico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			bico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			bico.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bchip_hb.add_child(bico)

			var bcnt_col: Color = Color("#1E7A3C") if btn_ok else Color("#A6302A")
			var bcnt_lbl := PopuhovoTheme.make_label(
				"×%d пуговок" % cost_buttons,
				12,
				bcnt_col,
				HORIZONTAL_ALIGNMENT_LEFT,
				false,
				true
			)
			bcnt_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			bchip_hb.add_child(bcnt_lbl)

		for ing_k in cost.keys():
			var ing_id: String = str(ing_k)
			var need: int = int(cost[ing_k])
			var have: int = FluffSystem.get_item_count(ing_id)
			var ok: bool = have >= need
			var idef: Dictionary = DataRegistry.get_item(ing_id)
			var iname: String = DataRegistry.loc(str(idef.get("name_key", ing_id)))
			var iicon: String = str(idef.get("icon", ""))

			var chip := PanelContainer.new()
			chip.add_theme_stylebox_override("panel", _make_cost_chip_style(ok))
			req_row.add_child(chip)

			var chip_hb := HBoxContainer.new()
			chip_hb.add_theme_constant_override("separation", 4)
			chip.add_child(chip_hb)

			var i_tex: Texture2D = _get_cached_tex(iicon)
			if i_tex != null:
				var ico := TextureRect.new()
				ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				ico.texture = i_tex
				ico.custom_minimum_size = Vector2(16.0, 16.0)
				ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
				chip_hb.add_child(ico)

			var cnt_col: Color = Color("#1E7A3C") if ok else Color("#A6302A")
			var cnt_lbl := PopuhovoTheme.make_label(
				"%s %d/%d" % [iname, have, need],
				12,
				cnt_col,
				HORIZONTAL_ALIGNMENT_LEFT,
				false,
				true
			)
			cnt_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			chip_hb.add_child(cnt_lbl)

		# Right: Gilded Trade Button or Royal Emerald Owned Seal
		var action_wrap := VBoxContainer.new()
		action_wrap.custom_minimum_size = Vector2(130.0, 0.0)
		action_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		action_wrap.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_child(action_wrap)

		if owned:
			var badge := PanelContainer.new()
			badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			badge.add_theme_stylebox_override("panel", _make_owned_badge_style())
			action_wrap.add_child(badge)

			var badge_lbl := PopuhovoTheme.make_label(
				"✓ Открыто",
				13,
				Color("#FFF9DF"),
				HORIZONTAL_ALIGNMENT_CENTER,
				false,
				true
			)
			badge_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			badge.add_child(badge_lbl)
		else:
			var trade_btn := Button.new()
			trade_btn.text = "Обменять"
			_style_gold_button(trade_btn, 14, Vector2(126.0, 40.0))
			trade_btn.disabled = not affordable
			trade_btn.pressed.connect(func() -> void:
				AudioSystem.play_ui_click()
				_on_trade_pressed(offer_id)
			)
			action_wrap.add_child(trade_btn)

	PopuhovoTheme.set_scroll_children_pass(_offers_vbox)


func _on_trade_pressed(offer_id: String) -> void:
	var res: Dictionary = FluffSystem.execute_trader_offer(offer_id)
	if not bool(res.get("ok", false)):
		return
	AudioSystem.play_celebrate_chord()
	if _subtitle_lbl != null:
		_subtitle_lbl.text = THANK_YOU_LINES[_thanks_idx % THANK_YOU_LINES.size()]
		_thanks_idx += 1
	if _portrait_rect != null:
		_portrait_rect.pivot_offset = _portrait_rect.size * 0.5
		var tw := create_tween()
		tw.tween_property(_portrait_rect, "scale", Vector2(1.08, 1.08), 0.10)
		tw.tween_property(_portrait_rect, "scale", Vector2.ONE, 0.14)
	_refresh_offers()
