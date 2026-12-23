class_name WanderingTraderModal
extends Control

## Cozy storybook barter stall modal for «Шустрик-Меняла · Лавка диковинок».
## Opens on EventBus.trader_requested and trades berries/forage for yard blueprints,
## starlight dust, mystery bundles, and sandbox treats.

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
	_panel.custom_minimum_size = Vector2(704.0, 540.0)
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
		Color("#5b2c6f"),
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
		Color("#4a3418"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_season_badge_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_season_badge.add_child(_season_badge_lbl)

	_trades_lbl = PopuhovoTheme.make_label(
		"",
		12,
		Color("#7c4f1d"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_trades_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_trades_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	status_row.add_child(_trades_lbl)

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
	sb.border_color = Color("#9f6cc8")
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
			sb.border_color = Color("#c87da0")
		"autumn":
			sb.bg_color = Color(0.99, 0.93, 0.84, 0.96)
			sb.border_color = Color("#cc8438")
		"winter":
			sb.bg_color = Color(0.90, 0.96, 1.0, 0.96)
			sb.border_color = Color("#6c9ec8")
		_:
			sb.bg_color = Color(0.99, 0.96, 0.84, 0.96)
			sb.border_color = Color("#c29b38")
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
	sb.border_color = Color("#c8932c")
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
	_refresh_header_pills()

	if _offers_vbox == null:
		return
	for ch: Node in _offers_vbox.get_children():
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
		if not icon_path.is_empty() and ResourceLoader.exists(icon_path):
			thumb_ico.texture = load(icon_path) as Texture2D
		elif reward_buttons > 0:
			thumb_ico.texture = TEX_RAINBOW_BUTTON
		elif ResourceLoader.exists(FALLBACK_ICON):
			thumb_ico.texture = load(FALLBACK_ICON) as Texture2D
		thumb_frame.add_child(thumb_ico)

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
			false,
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
				Color("#6a3f08"),
				HORIZONTAL_ALIGNMENT_LEFT,
				false,
				true
			)
			r_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			r_hb.add_child(r_lbl)

		var is_season_hl: bool = bool(offer.get("seasonal_highlight", false))
		if is_season_hl or bool(offer.get("seasonal", false)) or not str(offer.get("season", "")).is_empty():
			var s_tag := PanelContainer.new()
			var offer_season: String = str(offer.get("season", TimeSystem.season_id))
			s_tag.add_theme_stylebox_override("panel", _make_season_badge_style(offer_season))
			offer_title_row.add_child(s_tag)

			var stag_text: String = ("Хит сезона · %s" % TimeSystem.get_season_title(offer_season)) if is_season_hl else TimeSystem.get_season_title(offer_season)
			var s_lbl := PopuhovoTheme.make_label(
				stag_text,
				11,
				Color("#5a3b18"),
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

		# Iridescent Rainbow Button cost chip (alongside or instead of berry/gem costs)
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

			var bcnt_col: Color = Color("#1e7a3c") if btn_ok else Color("#a6302a")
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
