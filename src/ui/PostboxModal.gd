class_name PostboxModal
extends Control

## Royal Storybook Postbox modal («Гнездо-почта · Письма и открытки») for Popuhovo
## friend postcards, unread badges, blueberry paw-print wax stamp, and gift claiming.

const BASE_MODAL_SIZE: Vector2 = Vector2(944.0, 596.0)

const PATH_WING_BANNER_BG: String = "res://assets/original/ui/museum_wing_banner_bg.png"
const PATH_CARD_WOOD: String = "res://assets/original/ui/ui_card_frame_wood.png"
const PATH_CARD_GOLD: String = "res://assets/original/ui/ui_card_frame_gold.png"
const PATH_CARD_ROYAL: String = "res://assets/original/ui/ui_card_frame_royal.png"
const PATH_PORTRAIT_FRAME_GOLD: String = "res://assets/original/ui/ui_flock_portrait_frame_gold.png"
const PATH_BTN_GOLD_NORMAL: String = "res://assets/original/ui/museum_btn_gold_normal.png"
const PATH_BTN_GOLD_HOVER: String = "res://assets/original/ui/museum_btn_gold_hover.png"
const PATH_BTN_PARCH_NORMAL: String = "res://assets/original/ui/ui_btn_parchment_normal.png"
const PATH_BTN_PARCH_HOVER: String = "res://assets/original/ui/ui_btn_parchment_hover.png"
const PATH_BADGE_IN_HALL: String = "res://assets/original/ui/museum_badge_in_hall.png"
const PATH_BADGE_LOCKED: String = "res://assets/original/ui/museum_badge_locked.png"
const PATH_ICON_MAIL: String = "res://assets/original/ui/icon_hud_journal.png"

const PARCHMENT_BACKING: Color = Color("#F6EBD4")


class BlueberryPawStampCanvas extends Control:
	func _init() -> void:
		custom_minimum_size = Vector2(64, 64)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		tooltip_text = "Печать лапки в черничном воске"

	func _draw() -> void:
		var c := size * 0.5
		var wax_dark := Color(0.16, 0.12, 0.34, 1.0)
		var wax_base := Color(0.27, 0.22, 0.54, 1.0)
		var wax_mid := Color(0.36, 0.30, 0.66, 1.0)
		var wax_deep := Color(0.20, 0.16, 0.43, 1.0)
		var paw_col := Color(0.78, 0.73, 0.97, 0.92)
		var glint := Color(0.92, 0.88, 1.0, 0.42)

		# Soft drop shadow on parchment
		draw_circle(c + Vector2(1.5, 2.5), 26.0, Color(0.12, 0.08, 0.18, 0.22))

		# Scalloped wax seal lobes
		for i in range(12):
			var ang := float(i) * TAU / 12.0
			var lobe_pos := c + Vector2(cos(ang), sin(ang)) * 21.5
			draw_circle(lobe_pos, 6.2, wax_dark)
		draw_circle(c, 24.5, wax_dark)

		for i in range(12):
			var ang := float(i) * TAU / 12.0
			var lobe_pos := c + Vector2(cos(ang), sin(ang)) * 20.5
			draw_circle(lobe_pos, 5.2, wax_base)
		draw_circle(c, 23.0, wax_base)

		# Inner embossed rim & recessed seal bed
		draw_circle(c, 19.5, wax_mid)
		draw_circle(c, 16.5, wax_deep)
		draw_arc(c, 18.0, -PI * 0.85, -PI * 0.20, 14, glint, 1.5)

		# Tilted Popushok paw-print impression
		var tilt := -0.18
		var rot := func(v: Vector2) -> Vector2:
			return Vector2(v.x * cos(tilt) - v.y * sin(tilt), v.x * sin(tilt) + v.y * cos(tilt))

		# Main pad (soft 3-lobe cushion)
		draw_circle(c + rot.call(Vector2(0.0, 4.5)), 5.8, paw_col)
		draw_circle(c + rot.call(Vector2(-3.2, 5.2)), 4.0, paw_col)
		draw_circle(c + rot.call(Vector2(3.2, 5.2)), 4.0, paw_col)

		# Four toe beans
		var toes: Array[Vector2] = [
			Vector2(-8.2, -2.6),
			Vector2(-3.0, -6.8),
			Vector2(3.0, -6.8),
			Vector2(8.2, -2.6),
		]
		for tp in toes:
			draw_circle(c + rot.call(tp), 2.5, paw_col)


var _tex_cache: Dictionary = {}
var _book: PanelContainer
var _selected_id: String = ""
var _summary_lbl: Label
var _list_vbox: VBoxContainer
var _list_scroll: ScrollContainer
var _portrait: AnimatedPopushokPortrait
var _portrait_frame_box: Control
var _portrait_wrap: CenterContainer
var _bust_frame: Control
var _bust_portrait: AnimatedPopushokPortrait
var _sender_lbl: Label
var _title_lbl: Label
var _body_lbl: Label
var _body_scroll: ScrollContainer
var _gift_panel: PanelContainer
var _gift_icon: TextureRect
var _gift_lbl: Label
var _claim_btn: Button
var _empty_lbl: Label
var _postcard_content: VBoxContainer


func _init() -> void:
	name = "PostboxModal"


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()

	if not EventBus.mailbox_requested.is_connected(_open_mailbox):
		EventBus.mailbox_requested.connect(_open_mailbox)
	if not EventBus.return_to_title_requested.is_connected(_close_mailbox):
		EventBus.return_to_title_requested.connect(_close_mailbox)

	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_sync_layout):
		vp.size_changed.connect(_sync_layout)
	if not resized.is_connected(_sync_layout):
		resized.connect(_sync_layout)
	call_deferred("_sync_layout")


func _exit_tree() -> void:
	if EventBus.mailbox_requested.is_connected(_open_mailbox):
		EventBus.mailbox_requested.disconnect(_open_mailbox)
	if EventBus.return_to_title_requested.is_connected(_close_mailbox):
		EventBus.return_to_title_requested.disconnect(_close_mailbox)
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


func _make_card_style(kind: String, pad_x: float = 14.0, pad_y: float = 12.0) -> StyleBox:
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
		return _make_9slice(tex, 18.0, 18.0, 14.0, 14.0, 16.0, 16.0, 9.0, 9.0)
	return PopuhovoTheme.make_wood_box(16, 9)


func _style_gold_button(btn: Button, font_size: int = 14, min_sz: Vector2 = Vector2(204.0, 40.0)) -> void:
	btn.custom_minimum_size = min_sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", Color("#2D1404"))
	btn.add_theme_color_override("font_hover_color", Color("#1C0B02"))
	btn.add_theme_color_override("font_pressed_color", Color("#2D1404"))
	btn.add_theme_color_override("font_disabled_color", Color("#FFF8DE"))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.97, 0.78, 0.72))
	btn.add_theme_constant_override("outline_size", 1)
	var t_norm: Texture2D = _get_cached_tex(PATH_BTN_GOLD_NORMAL)
	var t_hov: Texture2D = _get_cached_tex(PATH_BTN_GOLD_HOVER)
	var t_done: Texture2D = _get_cached_tex(PATH_BADGE_IN_HALL)
	if t_norm != null:
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 12.0, 12.0, 9.0, 9.0, 14.0, 14.0, 6.0, 6.0))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_norm, 12.0, 12.0, 9.0, 9.0, 14.0, 14.0, 7.0, 5.0))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 12.0, 12.0, 9.0, 9.0, 14.0, 14.0, 6.0, 6.0))
	if t_done != null:
		btn.add_theme_stylebox_override("disabled", _make_9slice(t_done, 12.0, 12.0, 8.0, 8.0, 14.0, 14.0, 6.0, 6.0))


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
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 12.0, 12.0, 9.0, 9.0, 14.0, 14.0, 6.0, 6.0))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_norm, 12.0, 12.0, 9.0, 9.0, 14.0, 14.0, 7.0, 5.0))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 12.0, 12.0, 9.0, 9.0, 14.0, 14.0, 6.0, 6.0))
	if t_dis != null:
		btn.add_theme_stylebox_override("disabled", _make_9slice(t_dis, 12.0, 12.0, 8.0, 8.0, 14.0, 14.0, 6.0, 6.0))


func _make_framed_medallion(box_size: Vector2, patch_px: int = 12) -> Dictionary:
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
	frame.texture = _get_cached_tex(PATH_PORTRAIT_FRAME_GOLD)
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
	var scrim := ColorRect.new()
	scrim.name = "BackdropScrim"
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.06, 0.035, 0.03, 0.64)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	scrim.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			var mb: InputEventMouseButton = ev as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				get_viewport().set_input_as_handled()
				_close_mailbox()
	)
	add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_book = PanelContainer.new()
	_book.name = "PostboxBook"
	_book.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_book.custom_minimum_size = BASE_MODAL_SIZE
	_book.mouse_filter = Control.MOUSE_FILTER_STOP
	_book.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(26, 20))
	center.add_child(_book)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 10)
	_book.add_child(root_vbox)

	# --- ROYAL HEADER BANNER ---
	var header_banner := PanelContainer.new()
	header_banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_banner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	header_banner.add_theme_stylebox_override("panel", _make_banner_style())
	root_vbox.add_child(header_banner)

	var hdr := HBoxContainer.new()
	hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_theme_constant_override("separation", 12)
	header_banner.add_child(hdr)

	var mail_ico := TextureRect.new()
	mail_ico.texture = _get_cached_tex(PATH_ICON_MAIL)
	mail_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mail_ico.custom_minimum_size = Vector2(30.0, 30.0)
	mail_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mail_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mail_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mail_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hdr.add_child(mail_ico)

	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_col.add_theme_constant_override("separation", 2)
	hdr.add_child(title_col)

	var title_lbl := PopuhovoTheme.make_label(
		"Гнездо-почта · Письма и открытки",
		20,
		Color("#FFF7DE"),
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_col.add_child(title_lbl)

	var sub_lbl := PopuhovoTheme.make_label(
		"Тёплые весточки, приглашения в гости и редкие гостинцы от друзей",
		12,
		Color("#F2DFBA"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false
	)
	title_col.add_child(sub_lbl)

	var summary_pill := PanelContainer.new()
	summary_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	summary_pill.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 6))
	hdr.add_child(summary_pill)

	_summary_lbl = PopuhovoTheme.make_label(
		"Открыток: 0 / 0 · Новых: 0",
		13,
		Color("#FFE070"),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	summary_pill.add_child(_summary_lbl)

	var close_btn := Button.new()
	close_btn.text = "Закрыть [Esc]"
	_style_parchment_button(close_btn, 14, Vector2(126.0, 38.0))
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(func() -> void:
		AudioSystem.play_ui_click()
		_close_mailbox()
	)
	hdr.add_child(close_btn)

	# --- MAIN SPLIT: LEFT POSTCARD LIST (316px) | RIGHT ROYAL POSTCARD VIEWER ---
	var split := HBoxContainer.new()
	split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 12)
	root_vbox.add_child(split)

	# Left Pane: Storybook List Scroll
	var left_pane := Control.new()
	left_pane.custom_minimum_size = Vector2(316.0, 0.0)
	left_pane.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_child(left_pane)

	_list_scroll = ScrollContainer.new()
	_list_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_pane.add_child(_list_scroll)

	_list_vbox = VBoxContainer.new()
	_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_vbox.add_theme_constant_override("separation", 8)
	PopuhovoTheme.add_scroll_child(_list_scroll, _list_vbox, 12)

	# Right Pane: Royal Framed Illustrated Postcard
	var postcard_panel := PanelContainer.new()
	postcard_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	postcard_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	postcard_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	postcard_panel.add_theme_stylebox_override("panel", _make_card_style("royal", 18.0, 14.0))
	split.add_child(postcard_panel)

	_empty_lbl = PopuhovoTheme.make_label(
		"Пока нет открыток. Подружись с попушками в деревне — они обязательно напишут!",
		16,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_CENTER
	)
	_empty_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_empty_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_empty_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_empty_lbl.visible = false
	postcard_panel.add_child(_empty_lbl)

	_postcard_content = VBoxContainer.new()
	_postcard_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_postcard_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_postcard_content.add_theme_constant_override("separation", 9)
	postcard_panel.add_child(_postcard_content)

	# Sender Row: Framed Portrait Medallion + Sender Name + Blueberry Paw-Print Wax Stamp
	var sender_row := HBoxContainer.new()
	sender_row.add_theme_constant_override("separation", 12)
	_postcard_content.add_child(sender_row)

	var p_medallion: Dictionary = _make_framed_medallion(Vector2(162.0, 126.0), 12)
	_portrait_frame_box = p_medallion["root"] as Control
	_portrait_wrap = p_medallion["center"] as CenterContainer
	sender_row.add_child(_portrait_frame_box)

	_portrait = PopuhovoTheme.make_popushok_portrait("gnezdyuh", "", 2, true)
	_portrait_wrap.add_child(_portrait)

	var pb_slot := PopuhovoTheme.make_bust_portrait_frame(
		"larn",
		PARCHMENT_BACKING,
		Color(0.42, 0.25, 0.12, 1.0),
		Vector2(138.0, 130.0),
		2,
		false
	)
	_bust_frame = pb_slot["frame"]
	_bust_portrait = pb_slot["portrait"]
	_bust_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_bust_frame.visible = false
	sender_row.add_child(_bust_frame)

	var sender_col := VBoxContainer.new()
	sender_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sender_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sender_col.add_theme_constant_override("separation", 3)
	sender_row.add_child(sender_col)

	var from_tag := PopuhovoTheme.make_label("От кого:", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	sender_col.add_child(from_tag)

	_sender_lbl = PopuhovoTheme.make_label("", 18, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true, true)
	_sender_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sender_col.add_child(_sender_lbl)

	_title_lbl = PopuhovoTheme.make_label("", 17, Color("#5A2E0E"), HORIZONTAL_ALIGNMENT_LEFT, true, true)
	_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sender_col.add_child(_title_lbl)

	var stamp := BlueberryPawStampCanvas.new()
	stamp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sender_row.add_child(stamp)

	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(0.0, 2.0)
	divider.color = Color(0.68, 0.50, 0.24, 0.62)
	_postcard_content.add_child(divider)

	# Scrollable Warm Letter Body
	var body_card := PanelContainer.new()
	body_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var body_sb := StyleBoxFlat.new()
	body_sb.bg_color = Color("#FAF2DF")
	body_sb.border_color = Color("#C9A974")
	body_sb.set_border_width_all(1)
	body_sb.set_corner_radius_all(6)
	body_sb.content_margin_left = 14
	body_sb.content_margin_right = 10
	body_sb.content_margin_top = 10
	body_sb.content_margin_bottom = 10
	body_card.add_theme_stylebox_override("panel", body_sb)
	_postcard_content.add_child(body_card)

	_body_scroll = ScrollContainer.new()
	_body_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body_card.add_child(_body_scroll)

	_body_lbl = PopuhovoTheme.make_label("", 15, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, false)
	_body_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body_lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_lbl.add_theme_constant_override("line_spacing", 4)
	PopuhovoTheme.add_scroll_child(_body_scroll, _body_lbl, 12)
	PopuhovoTheme.set_scroll_children_pass(_body_lbl)

	# Bottom Gift Box Row (9-slice Gold/Wood Card)
	_gift_panel = PanelContainer.new()
	_gift_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_gift_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gift_panel.add_theme_stylebox_override("panel", _make_card_style("gold", 14.0, 10.0))
	_postcard_content.add_child(_gift_panel)

	var gift_row := HBoxContainer.new()
	gift_row.add_theme_constant_override("separation", 12)
	_gift_panel.add_child(gift_row)

	var g_med: Dictionary = _make_framed_medallion(Vector2(48.0, 48.0), 10)
	gift_row.add_child(g_med["root"] as Control)
	var g_center: CenterContainer = g_med["center"] as CenterContainer

	_gift_icon = TextureRect.new()
	_gift_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_gift_icon.custom_minimum_size = Vector2(30.0, 30.0)
	_gift_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_gift_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_gift_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g_center.add_child(_gift_icon)

	_gift_lbl = PopuhovoTheme.make_label("", 15, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_gift_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gift_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_gift_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	gift_row.add_child(_gift_lbl)

	_claim_btn = Button.new()
	_claim_btn.text = "★ Забрать подарок"
	_style_gold_button(_claim_btn, 14, Vector2(204.0, 40.0))
	_claim_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_claim_btn.pressed.connect(_on_claim_pressed)
	gift_row.add_child(_claim_btn)


# ==============================================================================
# LAYOUT, INPUT & PUBLIC API
# ==============================================================================

func _sync_layout() -> void:
	if _book == null:
		return
	var vp_size: Vector2 = get_viewport_rect().size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		return
	var target_w: float = minf(BASE_MODAL_SIZE.x, maxf(760.0, vp_size.x - 36.0))
	var target_h: float = minf(BASE_MODAL_SIZE.y, maxf(500.0, vp_size.y - 36.0))
	_book.custom_minimum_size = Vector2(target_w, target_h)
	_book.size = Vector2(target_w, target_h)


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton or event is InputEventPanGesture:
		var mouse_pos: Vector2 = get_viewport().get_mouse_position()
		if _list_scroll != null and _list_scroll.get_global_rect().has_point(mouse_pos):
			if PopuhovoTheme.handle_scroll_input(_list_scroll, event, 84.0, false):
				get_viewport().set_input_as_handled()
				return
		if _body_scroll != null and _body_scroll.get_global_rect().has_point(mouse_pos):
			if PopuhovoTheme.handle_scroll_input(_body_scroll, event, 72.0, false):
				get_viewport().set_input_as_handled()
				return
	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_ESCAPE or event.is_action_pressed("toggle_pause"):
				get_viewport().set_input_as_handled()
				_close_mailbox()
				return


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("toggle_pause") or (event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo and (event as InputEventKey).keycode == KEY_ESCAPE):
		get_viewport().set_input_as_handled()
		_close_mailbox()


func is_modal_open() -> bool:
	return visible


func open_modal() -> void:
	_open_mailbox()


func close_modal() -> void:
	_close_mailbox()


func _open_mailbox() -> void:
	visible = true
	AudioSystem.play_page_turn()

	var unlocked := FluffSystem.get_unlocked_letters()
	var target_id := ""
	for ld: Dictionary in unlocked:
		var lid := str(ld.get("id", ""))
		if not lid.is_empty() and not FluffSystem.read_letter_ids.has(lid):
			target_id = lid
			break
	if target_id.is_empty() and not unlocked.is_empty():
		target_id = str(unlocked[0].get("id", ""))

	if not target_id.is_empty():
		_select_letter(target_id)
	else:
		_selected_id = ""
		_refresh_all()

	PopuhovoTheme.sync_modal_lock(get_parent())
	call_deferred("_sync_layout")


func _close_mailbox() -> void:
	if not visible:
		return
	visible = false
	PopuhovoTheme.sync_modal_lock(get_parent())


func _select_letter(letter_id: String) -> void:
	_selected_id = letter_id
	if not letter_id.is_empty():
		FluffSystem.mark_letter_read(letter_id)
	_refresh_all()
	if _body_scroll != null:
		_body_scroll.scroll_vertical = 0


func _on_claim_pressed() -> void:
	if _selected_id.is_empty():
		return
	var res := FluffSystem.claim_letter_gift(_selected_id)
	if bool(res.get("ok", false)):
		AudioSystem.play_gift_wrap()
		AudioSystem.play_postcard_delight()
	_refresh_all()


func _get_sender_display_name(sender_id: String) -> String:
	var pop_def := DataRegistry.get_popushok(sender_id)
	var name_key := str(pop_def.get("name_key", sender_id))
	return DataRegistry.loc(name_key)


# ==============================================================================
# REFRESH
# ==============================================================================

func _refresh_all() -> void:
	var unlocked := FluffSystem.get_unlocked_letters()
	var total_letters := DataRegistry.letters.size()
	var unread_count := FluffSystem.get_unread_letter_count()

	if _summary_lbl != null:
		_summary_lbl.text = "Открыток: %d / %d · Новых: %d" % [unlocked.size(), total_letters, unread_count]

	_refresh_list(unlocked)
	_refresh_postcard(unlocked)


func _refresh_list(unlocked: Array[Dictionary]) -> void:
	if _list_vbox == null:
		return
	for ch in _list_vbox.get_children():
		_list_vbox.remove_child(ch)
		ch.queue_free()

	var ordered: Array[Dictionary] = []
	var unread_list: Array[Dictionary] = []
	var gift_list: Array[Dictionary] = []
	var read_list: Array[Dictionary] = []
	for ld_raw: Dictionary in unlocked:
		var lid_raw := str(ld_raw.get("id", ""))
		var g_raw := str(ld_raw.get("gift_item", ""))
		var u_raw := not FluffSystem.read_letter_ids.has(lid_raw)
		var c_raw := (not g_raw.is_empty()) and (not FluffSystem.claimed_letter_ids.has(lid_raw))
		if u_raw:
			unread_list.append(ld_raw)
		elif c_raw:
			gift_list.append(ld_raw)
		else:
			read_list.append(ld_raw)
	ordered.append_array(unread_list)
	ordered.append_array(gift_list)
	ordered.append_array(read_list)

	for ld: Dictionary in ordered:
		var lid := str(ld.get("id", ""))
		var sender := str(ld.get("sender", ""))
		var title := str(ld.get("title", ""))
		var gift_item := str(ld.get("gift_item", ""))
		var is_selected := (lid == _selected_id)
		var is_unread := not FluffSystem.read_letter_ids.has(lid)
		var has_unclaimed_gift := (not gift_item.is_empty()) and (not FluffSystem.claimed_letter_ids.has(lid))

		var card := PanelContainer.new()
		card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.mouse_filter = Control.MOUSE_FILTER_PASS
		card.mouse_force_pass_scroll_events = true
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var card_kind := "gold" if is_selected else ("royal" if is_unread else "wood")
		card.add_theme_stylebox_override("panel", _make_card_style(card_kind, 14.0, 11.0))
		card.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton:
				var mb := ev as InputEventMouseButton
				if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
					AudioSystem.play_ui_click()
					_select_letter(lid)
					card.accept_event()
		)
		_list_vbox.add_child(card)

		var col := VBoxContainer.new()
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_theme_constant_override("separation", 3)
		card.add_child(col)

		var top_row := HBoxContainer.new()
		top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_row.add_theme_constant_override("separation", 6)
		col.add_child(top_row)

		if is_unread:
			var dot_lbl := PopuhovoTheme.make_label("●", 12, Color("#3C3386"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
			dot_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			dot_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			top_row.add_child(dot_lbl)

		var sender_lbl := PopuhovoTheme.make_label(
			_get_sender_display_name(sender),
			14,
			PopuhovoTheme.INK_DARK if (is_selected or is_unread) else PopuhovoTheme.INK_MUTED,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			true
		)
		sender_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sender_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sender_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		top_row.add_child(sender_lbl)

		if has_unclaimed_gift:
			var gift_pill := PanelContainer.new()
			gift_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var gp_sb := StyleBoxFlat.new()
			gp_sb.bg_color = Color("#FFE8A6")
			gp_sb.border_color = Color("#C88A24")
			gp_sb.set_border_width_all(1)
			gp_sb.set_corner_radius_all(4)
			gp_sb.content_margin_left = 5
			gp_sb.content_margin_right = 5
			gp_sb.content_margin_top = 1
			gp_sb.content_margin_bottom = 1
			gift_pill.add_theme_stylebox_override("panel", gp_sb)
			top_row.add_child(gift_pill)

			var gift_badge := PopuhovoTheme.make_label("★ Дар", 10, Color("#7A3E06"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
			gift_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			gift_pill.add_child(gift_badge)

		var title_lbl := PopuhovoTheme.make_label(
			title,
			13,
			PopuhovoTheme.INK_DARK,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			is_unread or is_selected
		)
		title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		col.add_child(title_lbl)

	PopuhovoTheme.set_scroll_children_pass(_list_vbox)


func _refresh_postcard(unlocked: Array[Dictionary]) -> void:
	var ld := DataRegistry.get_letter(_selected_id) if not _selected_id.is_empty() else {}
	if ld.is_empty() and not unlocked.is_empty():
		ld = unlocked[0]
		_selected_id = str(ld.get("id", ""))

	if ld.is_empty():
		_empty_lbl.visible = true
		_postcard_content.visible = false
		return

	_empty_lbl.visible = false
	_postcard_content.visible = true

	var lid := str(ld.get("id", ""))
	var sender := str(ld.get("sender", ""))
	var title := str(ld.get("title", ""))
	var body := str(ld.get("body", ""))
	var gift_item := str(ld.get("gift_item", ""))
	var gift_amount := maxi(1, int(ld.get("gift_amount", 1)))

	if AnimatedPopushokPortrait.is_bust_species(sender) and _bust_frame != null:
		PopuhovoTheme.update_popushok_portrait(_bust_portrait, sender, "")
		PopuhovoTheme.apply_bust_frame_theme(_bust_frame, sender)
		_bust_frame.visible = true
		if _portrait_frame_box != null:
			_portrait_frame_box.visible = false
	else:
		PopuhovoTheme.update_popushok_portrait(_portrait, sender, "")
		if _portrait_frame_box != null:
			_portrait_frame_box.visible = true
		if _bust_frame != null:
			_bust_frame.visible = false

	_sender_lbl.text = _get_sender_display_name(sender)
	_title_lbl.text = title
	_body_lbl.text = body

	if gift_item.is_empty():
		_gift_panel.visible = false
	else:
		_gift_panel.visible = true
		var item_def := DataRegistry.get_item(gift_item)
		var icon_path := str(item_def.get("icon", ""))
		var item_name := DataRegistry.loc(str(item_def.get("name_key", gift_item)))
		var g_tex: Texture2D = _get_cached_tex(icon_path)
		_gift_icon.texture = g_tex
		_gift_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if (g_tex != null and g_tex.get_width() >= 100) else CanvasItem.TEXTURE_FILTER_NEAREST
		_gift_lbl.text = "%s ×%d" % [item_name, gift_amount]

		var claimed := FluffSystem.claimed_letter_ids.has(lid)
		_gift_panel.add_theme_stylebox_override("panel", _make_card_style("wood" if claimed else "gold", 14.0, 10.0))
		_claim_btn.disabled = claimed
		_claim_btn.text = "✓ Подарок в корзинке" if claimed else "★ Забрать подарок"
