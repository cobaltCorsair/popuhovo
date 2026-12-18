class_name PostboxModal
extends Control

## Birch-bark Postbox modal for Popuhovo friend postcards, unread badges,
## blueberry paw-print wax stamp, and gift claiming.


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


var _selected_id: String = ""
var _summary_lbl: Label
var _list_vbox: VBoxContainer
var _list_scroll: ScrollContainer
var _portrait: AnimatedPopushokPortrait
var _portrait_wrap: CenterContainer
var _bust_frame: Control
var _bust_portrait: AnimatedPopushokPortrait
var _bust_clip: Panel
var _bust_border: Panel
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


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	EventBus.mailbox_requested.connect(_open_mailbox)


func _build_ui() -> void:
	var scrim := ColorRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.06, 0.04, 0.06, 0.60)
	add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var book := PanelContainer.new()
	book.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	book.custom_minimum_size = Vector2(920, 550)
	book.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(30, 22))
	center.add_child(book)

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 12)
	book.add_child(root_vbox)

	# Header Row
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	root_vbox.add_child(hdr)

	var title_lbl := PopuhovoTheme.make_label(
		"✉ Гнездо-почта · Письма и открытки",
		24,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(title_lbl)

	var hdr_sp := Control.new()
	hdr_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(hdr_sp)

	_summary_lbl = PopuhovoTheme.make_label(
		"",
		15,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_RIGHT,
		false,
		true
	)
	_summary_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(_summary_lbl)

	var close_btn := PopuhovoTheme.make_button("✕ [Esc]", "", 16, Vector2(98, 38), 16)
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(_close_mailbox)
	hdr.add_child(close_btn)

	# Main Split: Left Postcard List (310px) | Right Birch-Bark Postcard Viewer
	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 16)
	root_vbox.add_child(split)

	# Left Pane
	var left_pane := Control.new()
	left_pane.custom_minimum_size = Vector2(310, 0)
	left_pane.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_child(left_pane)

	_list_scroll = ScrollContainer.new()
	_list_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_pane.add_child(_list_scroll)

	_list_vbox = VBoxContainer.new()
	_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_vbox.add_theme_constant_override("separation", 8)
	_list_scroll.add_child(_list_vbox)

	# Right Pane: Birch-Bark Illustrated Postcard
	var postcard_panel := PanelContainer.new()
	postcard_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	postcard_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	postcard_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	postcard_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_box(20, 16))
	split.add_child(postcard_panel)

	_empty_lbl = PopuhovoTheme.make_label(
		"Пока нет открыток. Подружись с попушками в деревне!",
		16,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_CENTER
	)
	_empty_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_empty_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_empty_lbl.visible = false
	postcard_panel.add_child(_empty_lbl)

	_postcard_content = VBoxContainer.new()
	_postcard_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_postcard_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_postcard_content.add_theme_constant_override("separation", 10)
	postcard_panel.add_child(_postcard_content)

	# Sender Row: Portrait + Sender Name + Blueberry Paw-Print Wax Stamp
	var sender_row := HBoxContainer.new()
	sender_row.add_theme_constant_override("separation", 12)
	_postcard_content.add_child(sender_row)

	_portrait_wrap = CenterContainer.new()
	_portrait_wrap.custom_minimum_size = Vector2(144.0, 136.0)
	_portrait_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sender_row.add_child(_portrait_wrap)

	_portrait = PopuhovoTheme.make_popushok_portrait("gnezdyuh", "", 2)
	_portrait_wrap.add_child(_portrait)

	var pb_slot := PopuhovoTheme.make_bust_portrait_frame(
		"larn",
		Color(0.95, 0.91, 0.82, 1.0),
		Color(0.42, 0.25, 0.12, 1.0),
		Vector2(144.0, 136.0),
		2,
		false
	)
	_bust_frame = pb_slot["frame"]
	_bust_portrait = pb_slot["portrait"]
	_bust_clip = pb_slot["clip_panel"]
	_bust_border = pb_slot["border_panel"]
	_bust_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_bust_frame.visible = false
	sender_row.add_child(_bust_frame)

	var sender_col := VBoxContainer.new()
	sender_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sender_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sender_col.add_theme_constant_override("separation", 2)
	sender_row.add_child(sender_col)

	var from_tag := PopuhovoTheme.make_label("От кого:", 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	sender_col.add_child(from_tag)

	_sender_lbl = PopuhovoTheme.make_label("", 18, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true, true)
	_sender_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sender_col.add_child(_sender_lbl)

	var stamp := BlueberryPawStampCanvas.new()
	stamp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sender_row.add_child(stamp)

	# Letter Title (20px display bold)
	_title_lbl = PopuhovoTheme.make_label("", 20, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true, true)
	_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_postcard_content.add_child(_title_lbl)

	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(0, 2)
	divider.color = Color(0.76, 0.64, 0.46, 0.55)
	_postcard_content.add_child(divider)

	# Scrollable Warm Letter Body (16px)
	var body_card := PanelContainer.new()
	body_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var body_sb := StyleBoxFlat.new()
	body_sb.bg_color = Color(0.99, 0.965, 0.905, 0.72)
	body_sb.border_color = Color(0.80, 0.69, 0.51, 0.55)
	body_sb.set_border_width_all(1)
	body_sb.set_corner_radius_all(8)
	body_sb.content_margin_left = 14
	body_sb.content_margin_right = 14
	body_sb.content_margin_top = 10
	body_sb.content_margin_bottom = 10
	body_card.add_theme_stylebox_override("panel", body_sb)
	_postcard_content.add_child(body_card)

	_body_scroll = ScrollContainer.new()
	_body_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body_card.add_child(_body_scroll)

	_body_lbl = PopuhovoTheme.make_label("", 16, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, false)
	_body_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body_lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_lbl.add_theme_constant_override("line_spacing", 4)
	_body_scroll.add_child(_body_lbl)

	# Bottom Gift Box Row
	_gift_panel = PanelContainer.new()
	_gift_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gift_panel.add_theme_stylebox_override("panel", _make_gift_box_style(false))
	_postcard_content.add_child(_gift_panel)

	var gift_row := HBoxContainer.new()
	gift_row.add_theme_constant_override("separation", 10)
	_gift_panel.add_child(gift_row)

	var icon_frame := PanelContainer.new()
	icon_frame.custom_minimum_size = Vector2(42, 42)
	var ico_sb := StyleBoxFlat.new()
	ico_sb.bg_color = Color(0.96, 0.91, 0.82, 1.0)
	ico_sb.border_color = Color("cfa968")
	ico_sb.set_border_width_all(2)
	ico_sb.set_corner_radius_all(6)
	ico_sb.content_margin_left = 4
	ico_sb.content_margin_right = 4
	ico_sb.content_margin_top = 4
	ico_sb.content_margin_bottom = 4
	icon_frame.add_theme_stylebox_override("panel", ico_sb)
	gift_row.add_child(icon_frame)

	_gift_icon = TextureRect.new()
	_gift_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_gift_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_gift_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_gift_icon.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gift_icon.size_flags_vertical = Control.SIZE_EXPAND_FILL
	icon_frame.add_child(_gift_icon)

	_gift_lbl = PopuhovoTheme.make_label("", 16, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_gift_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gift_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_gift_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	gift_row.add_child(_gift_lbl)

	_claim_btn = PopuhovoTheme.make_button("🎁 Забрать подарок", "", 15, Vector2(204, 40), 16)
	_claim_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_claim_btn.pressed.connect(_on_claim_pressed)
	gift_row.add_child(_claim_btn)


func _make_gift_box_style(claimed: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.95, 0.93, 0.88, 0.85) if claimed else Color(1.0, 0.96, 0.86, 1.0)
	sb.border_color = Color("b5a48a") if claimed else Color("d89a2c")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("toggle_pause"):
		get_viewport().set_input_as_handled()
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


func _close_mailbox() -> void:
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
		AudioSystem.play_celebrate_chord()
	_refresh_all()


func _get_sender_display_name(sender_id: String) -> String:
	var pop_def := DataRegistry.get_popushok(sender_id)
	var name_key := str(pop_def.get("name_key", sender_id))
	return DataRegistry.loc(name_key)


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
		ch.queue_free()

	for ld: Dictionary in unlocked:
		var lid := str(ld.get("id", ""))
		var sender := str(ld.get("sender", ""))
		var title := str(ld.get("title", ""))
		var gift_item := str(ld.get("gift_item", ""))
		var is_selected := (lid == _selected_id)
		var is_unread := not FluffSystem.read_letter_ids.has(lid)
		var has_unclaimed_gift := (not gift_item.is_empty()) and (not FluffSystem.claimed_letter_ids.has(lid))

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(1.0, 0.955, 0.845, 1.0) if is_selected else (Color(0.99, 0.97, 0.92, 1.0) if is_unread else Color(0.955, 0.925, 0.87, 0.95))
		sb.border_color = Color("d89a2c") if is_selected else Color("b59068")
		sb.set_border_width_all(3 if is_selected else 2)
		sb.set_corner_radius_all(8)
		sb.content_margin_left = 12
		sb.content_margin_right = 12
		sb.content_margin_top = 9
		sb.content_margin_bottom = 9
		card.add_theme_stylebox_override("panel", sb)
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
			var dot_lbl := PopuhovoTheme.make_label("●", 13, Color("3c3386"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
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
			var gift_badge := PopuhovoTheme.make_label("🎁", 14, Color("c46a18"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
			gift_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			gift_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			top_row.add_child(gift_badge)

		var title_lbl := PopuhovoTheme.make_label(
			title,
			14,
			PopuhovoTheme.INK_DARK,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			is_unread
		)
		title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		col.add_child(title_lbl)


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
		var bg_col := Color(0.95, 0.91, 0.82, 1.0)
		var border_col := Color(0.42, 0.25, 0.12, 1.0)
		if sender.begins_with("larn"):
			bg_col = Color(0.89, 0.93, 0.98, 1.0)
			border_col = Color(0.30, 0.44, 0.66, 0.96)
		elif sender.begins_with("otsi"):
			bg_col = Color(0.98, 0.92, 0.86, 1.0)
			border_col = Color(0.66, 0.24, 0.24, 0.96)
		elif sender.begins_with("swamp_master"):
			bg_col = Color(0.86, 0.92, 0.82, 1.0)
			border_col = Color(0.32, 0.46, 0.28, 0.96)
		var csb := _bust_clip.get_theme_stylebox("panel") as StyleBoxFlat
		if csb != null:
			csb.bg_color = bg_col
		var bsb := _bust_border.get_theme_stylebox("panel") as StyleBoxFlat
		if bsb != null:
			bsb.border_color = border_col
		PopuhovoTheme.update_popushok_portrait(_bust_portrait, sender, "")
		_bust_frame.visible = true
		_portrait_wrap.visible = false
	else:
		PopuhovoTheme.update_popushok_portrait(_portrait, sender, "")
		if _portrait_wrap != null:
			_portrait_wrap.visible = true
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
		_gift_icon.texture = load(icon_path) if (not icon_path.is_empty() and ResourceLoader.exists(icon_path)) else null
		_gift_lbl.text = "%s ×%d" % [item_name, gift_amount]

		var claimed := FluffSystem.claimed_letter_ids.has(lid)
		_gift_panel.add_theme_stylebox_override("panel", _make_gift_box_style(claimed))
		_claim_btn.disabled = claimed
		_claim_btn.text = "✓ Подарок в корзинке" if claimed else "🎁 Забрать подарок"
