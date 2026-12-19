class_name WanderingTraderModal
extends Control

## Cozy storybook barter stall modal for «Шустрик-Меняла · Лавка диковинок».
## Opens on EventBus.trader_requested and trades berries/forage for yard blueprints,
## starlight dust, mystery bundles, and sandbox treats.

const FALLBACK_ICON := "res://assets/original/ui/icon_berry_pip_full.png"
const GREETING_LINES: Array[String] = [
	"«Ягоды на чертежи, пыльцу и таинственные свёртки — меняемся без монет!»",
	"«Свежий обмен дня! Приноси сладкие ягоды, а я поделюсь диковинками!»",
	"«У Шустрика всё по-честному: горсть даров леса за настоящие чудеса!»",
]
const THANK_YOU_LINES: Array[String] = [
	"«По рукам, пушочек! Забирай диковинку — носи и пользуйся на радость!»",
	"«Ох, какие отборные дары! С таким обменом и день сразу светлее!»",
	"«Сделка века в Попухово! Заглядывай ещё — у меня в рюкзаке полно чудес!»",
]

var _scrim: ColorRect
var _panel: PanelContainer
var _portrait_rect: TextureRect
var _subtitle_lbl: Label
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
	_build_ui()
	if not EventBus.trader_requested.is_connected(open_modal):
		EventBus.trader_requested.connect(open_modal)
	if not EventBus.item_collected.is_connected(_on_inventory_changed):
		EventBus.item_collected.connect(_on_inventory_changed)
	if not EventBus.yard_decor_changed.is_connected(_on_yard_decor_changed):
		EventBus.yard_decor_changed.connect(_on_yard_decor_changed)


func _build_ui() -> void:
	_scrim = ColorRect.new()
	_scrim.name = "BackdropScrim"
	_scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_scrim.color = Color(0.06, 0.04, 0.06, 0.62)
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
	_panel.custom_minimum_size = Vector2(680.0, 520.0)
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(30, 24))
	center.add_child(_panel)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 10)
	_panel.add_child(root_vbox)

	# Header Row: Ornate Portrait Frame + Title/Subtitle/Trades Counter + Close Button
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	root_vbox.add_child(hdr)

	var portrait_frame := PanelContainer.new()
	portrait_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait_frame.custom_minimum_size = Vector2(84.0, 80.0)
	portrait_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	portrait_frame.add_theme_stylebox_override("panel", PopuhovoTheme.make_slot_style(true))
	hdr.add_child(portrait_frame)

	_portrait_rect = TextureRect.new()
	_portrait_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait_rect.custom_minimum_size = Vector2(68.0, 64.0)
	_portrait_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ppath: String = PopuhovoTheme.get_portrait_path("shustrik_trader")
	if ResourceLoader.exists(ppath):
		_portrait_rect.texture = load(ppath) as Texture2D
	portrait_frame.add_child(_portrait_rect)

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
		19,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title_row.add_child(title_lbl)

	var close_btn := PopuhovoTheme.make_button("✕ [Esc]", "", 14, Vector2(106.0, 38.0), 18)
	close_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(close_modal)
	title_row.add_child(close_btn)

	_subtitle_lbl = PopuhovoTheme.make_label(
		GREETING_LINES[0],
		13,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		false
	)
	_subtitle_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_subtitle_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hdr_col.add_child(_subtitle_lbl)

	_trades_lbl = PopuhovoTheme.make_label(
		"",
		12,
		Color("#7c4f1d"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_trades_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	hdr_col.add_child(_trades_lbl)

	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(0.0, 2.0)
	divider.color = Color(0.75, 0.62, 0.44, 0.58)
	root_vbox.add_child(divider)

	# Scrollable Offer Cards
	_scroll = ScrollContainer.new()
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_vbox.add_child(_scroll)

	_offers_vbox = VBoxContainer.new()
	_offers_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_offers_vbox.add_theme_constant_override("separation", 9)
	PopuhovoTheme.add_scroll_child(_scroll, _offers_vbox, 10)

	_refresh_offers()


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
			close_modal()


func open_modal() -> void:
	visible = true
	AudioSystem.play_page_turn()
	if _subtitle_lbl != null:
		_subtitle_lbl.text = GREETING_LINES[_greeting_idx % GREETING_LINES.size()]
		_greeting_idx += 1
	_refresh_offers()
	PopuhovoTheme.sync_modal_lock(get_parent())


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


func _make_offer_card_style(owned: bool, affordable: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	if owned:
		sb.bg_color = Color(0.995, 0.965, 0.855, 0.98)
		sb.border_color = Color("#cfa03c")
		sb.set_border_width_all(2)
	elif affordable:
		sb.bg_color = Color(0.975, 0.955, 0.895, 1.0)
		sb.border_color = Color("#88a566")
		sb.set_border_width_all(2)
	else:
		sb.bg_color = Color(0.960, 0.935, 0.880, 0.95)
		sb.border_color = Color("#cab38e")
		sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 9
	sb.content_margin_bottom = 9
	return sb


func _make_cost_chip_style(satisfied: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	if satisfied:
		sb.bg_color = Color(0.89, 0.96, 0.89, 0.95)
		sb.border_color = Color("#6ba676")
	else:
		sb.bg_color = Color(0.98, 0.91, 0.89, 0.95)
		sb.border_color = Color("#cc8b82")
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 6
	sb.content_margin_right = 7
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	return sb


func _make_owned_badge_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1.0, 0.94, 0.72, 1.0)
	sb.border_color = Color("#cc8e22")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 7
	sb.content_margin_bottom = 7
	return sb


func _refresh_offers() -> void:
	if _trades_lbl != null:
		_trades_lbl.text = "Обменов совершено: %d" % FluffSystem.trader_trades_done

	if _offers_vbox == null:
		return
	for ch: Node in _offers_vbox.get_children():
		ch.queue_free()

	var offers: Array[Dictionary] = FluffSystem.get_trader_offers()
	for offer: Dictionary in offers:
		var offer_id: String = str(offer.get("id", ""))
		var title: String = str(offer.get("title", offer_id))
		var desc: String = str(offer.get("desc", ""))
		var icon_path: String = str(offer.get("icon", ""))
		var owned: bool = bool(offer.get("owned", false))
		var affordable: bool = FluffSystem.can_afford_trader_offer(offer)
		var cost: Dictionary = offer.get("cost", {})

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", _make_offer_card_style(owned, affordable))
		_offers_vbox.add_child(card)

		var row := HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override("separation", 11)
		card.add_child(row)

		# Left: Crisp pixel-art reward icon (44x44) inside a warm thumbnail frame
		var thumb_frame := PanelContainer.new()
		thumb_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		thumb_frame.custom_minimum_size = Vector2(56.0, 56.0)
		thumb_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		thumb_frame.add_theme_stylebox_override("panel", PopuhovoTheme.make_slot_style(owned or affordable))
		row.add_child(thumb_frame)

		var thumb_ico := TextureRect.new()
		thumb_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		thumb_ico.custom_minimum_size = Vector2(44.0, 44.0)
		thumb_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		thumb_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		thumb_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var resolved_icon: String = icon_path if (not icon_path.is_empty() and ResourceLoader.exists(icon_path)) else FALLBACK_ICON
		if ResourceLoader.exists(resolved_icon):
			thumb_ico.texture = load(resolved_icon) as Texture2D
		thumb_frame.add_child(thumb_ico)

		# Center: Offer title, description, and required ingredient chips
		var info_col := VBoxContainer.new()
		info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		info_col.add_theme_constant_override("separation", 3)
		row.add_child(info_col)

		var offer_title := PopuhovoTheme.make_label(
			title,
			15,
			PopuhovoTheme.INK_DARK,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			true
		)
		offer_title.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		offer_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info_col.add_child(offer_title)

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

			if not iicon.is_empty() and ResourceLoader.exists(iicon):
				var ico := TextureRect.new()
				ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				ico.texture = load(iicon) as Texture2D
				ico.custom_minimum_size = Vector2(16.0, 16.0)
				ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
				chip_hb.add_child(ico)

			var cnt_col: Color = Color("#1e7a3c") if ok else Color("#a6302a")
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

		# Right: Action button or golden Owned badge
		var action_wrap := VBoxContainer.new()
		action_wrap.custom_minimum_size = Vector2(124.0, 0.0)
		action_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		action_wrap.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_child(action_wrap)

		if owned:
			var badge := PanelContainer.new()
			badge.add_theme_stylebox_override("panel", _make_owned_badge_style())
			action_wrap.add_child(badge)

			var badge_lbl := PopuhovoTheme.make_label(
				"✓ Открыто",
				13,
				Color("#8a540e"),
				HORIZONTAL_ALIGNMENT_CENTER,
				false,
				true
			)
			badge_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			badge.add_child(badge_lbl)
		else:
			var trade_btn := PopuhovoTheme.make_button("Обменять", "", 14, Vector2(122.0, 42.0), 16)
			trade_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			trade_btn.disabled = not affordable
			trade_btn.pressed.connect(_on_trade_pressed.bind(offer_id))
			action_wrap.add_child(trade_btn)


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
