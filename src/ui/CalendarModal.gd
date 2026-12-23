class_name CalendarModal
extends Control

## 4-Season Lore Calendar & Gift-Wrapping Workshop ([K]).
## Warm birch-bark storybook modal with:
## - Tab 0: 4-Season 12-day Calendar Grid (festivals, villager & player birthdays, sandbox day jump)
## - Tab 1: Gift-Wrapping Workshop (4 canon wrap styles, scrollable basket picker, ready gifts shelf)

const TAB_CALENDAR := 0
const TAB_GIFT_WRAP := 1
const PANEL_SIZE := Vector2(980.0, 612.0)

const TEX_SEASON_SPRING: Texture2D = preload("res://assets/original/ui/icon_season_spring.png")
const TEX_SEASON_SUMMER: Texture2D = preload("res://assets/original/ui/icon_season_summer.png")
const TEX_SEASON_AUTUMN: Texture2D = preload("res://assets/original/ui/icon_season_autumn.png")
const TEX_SEASON_WINTER: Texture2D = preload("res://assets/original/ui/icon_season_winter.png")

const TEX_GIFT_BERRY: Texture2D = preload("res://assets/original/icons/gift_box_berry.png")
const TEX_GIFT_MOSS: Texture2D = preload("res://assets/original/icons/gift_box_moss.png")
const TEX_GIFT_FROST: Texture2D = preload("res://assets/original/icons/gift_box_frost.png")
const TEX_GIFT_GOLD: Texture2D = preload("res://assets/original/icons/gift_box_gold.png")
const TEX_BIRTHDAY_CAKE: Texture2D = preload("res://assets/original/icons/birthday_cake.png")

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
	"PhotoModeOverlay",
	"SwampMasterModal",
	"DragonCastleModal",
	"WanderingTraderModal",
	"CauldronModal",
	"BuildModeOverlay",
]

const SEASON_META: Dictionary = {
	"spring": {
		"accent": Color("#4d9954"),
		"soft_bg": Color(0.935, 0.975, 0.915, 1.0),
		"fest_bg": Color(0.995, 0.925, 0.935, 1.0),
		"fest_banner": Color(0.94, 0.77, 0.81, 0.95),
		"fest_border": Color("#cf7288"),
		"cozy_note": "Весной под Тёплым куполом распускаются первоцветы, тает звонкий ручеёк, а попушочки готовят веночки и румяные блинчики к праздникам.",
	},
	"summer": {
		"accent": Color("#c98820"),
		"soft_bg": Color(0.995, 0.968, 0.885, 1.0),
		"fest_bg": Color(1.0, 0.948, 0.810, 1.0),
		"fest_banner": Color(0.97, 0.83, 0.46, 0.95),
		"fest_border": Color("#d6972a"),
		"cozy_note": "Тёплый летний день в Попухово! В ягодниках зреет сладкая клубника и черника, а вечером над площадью танцуют золотые светлячки.",
	},
	"autumn": {
		"accent": Color("#b85d22"),
		"soft_bg": Color(0.988, 0.938, 0.865, 1.0),
		"fest_bg": Color(0.995, 0.902, 0.795, 1.0),
		"fest_banner": Color(0.94, 0.72, 0.49, 0.95),
		"fest_border": Color("#c96b2c"),
		"cozy_note": "Золотая осень укрывает тропинки тёплым листом. Из пекарни тянет ароматом ягодных пирогов, пряного мёда и сладкой тыквы!",
	},
	"winter": {
		"accent": Color("#427eb5"),
		"soft_bg": Color(0.920, 0.960, 0.995, 1.0),
		"fest_bg": Color(0.895, 0.945, 0.995, 1.0),
		"fest_banner": Color(0.73, 0.86, 0.97, 0.95),
		"fest_border": Color("#5490c7"),
		"cozy_note": "Мягкий зимний снежок искрится на крышах гнёздышек, а дома так приятно пить горячий чай, греть лапки и упаковывать подарки друзьям.",
	},
}

const SHORT_VILLAGER_NAMES: Dictionary = {
	"gnezdyuh": "Гнездюх",
	"mint_popuh": "Мятный",
	"lingon_popuh": "Брусничный",
	"player_baby": "Твой ДР!",
	"solar_popuh": "Солнечный",
	"blueberry_popuh": "Черничный",
	"strawberry_popuh": "Клубничная",
	"marsh_popuh": "Хранитель",
	"swamp_master": "Хозяин болот",
	"healer_popuh": "Лечебный",
	"otsi": "Оци",
	"pine_snezhik": "Хвойный",
	"snezhik": "Снежинка",
	"larn": "Ларн",
	"frost_elder": "Старейшина",
	"aurora_snezhik": "Сияние",
	"fire_popuh": "Огонёчек",
}

const FALLBACK_ITEM_NAMES: Dictionary = {
	"maslenitsa_blini": "Блинчики Масленицы",
	"holiday_honey": "Праздничный мёд",
	"rainbow_pebble": "Радужный камушек",
	"chocolate_medal": "Шоколадная медалька",
	"river_pearl": "Речная жемчужина",
	"candy_cane": "Новогодний леденец",
	"heart_candied_berry": "Ягода-сердечко",
	"birthday_cake": "Именинный торт",
}

var _book: PanelContainer
var _title_lbl: Label
var _today_season_ico: TextureRect
var _today_date_lbl: Label
var _tab_buttons: Array[Button] = []
var _tab_pages: Array[Control] = []
var _active_tab: int = TAB_CALENDAR

# Tab 0: Calendar state & controls
var _selected_season: String = "summer"
var _selected_day: int = 1
var _season_btns: Dictionary = {}  # season_id -> Button
var _season_summary_lbl: Label
var _calendar_grid: GridContainer
var _detail_season_ico: TextureRect
var _detail_date_lbl: Label
var _detail_today_pill: PanelContainer
var _detail_scroll: ScrollContainer
var _detail_vbox: VBoxContainer
var _jump_day_btn: Button
var _goto_wrap_btn: Button

# Tab 1: Gift-Wrapping Workshop state & controls
var _selected_wrap_style: String = "wrap_berry_bow"
var _selected_item_id: String = ""
var _wrap_styles_grid: GridContainer
var _inv_count_lbl: Label
var _inv_up_btn: Button
var _inv_page_lbl: Label
var _inv_down_btn: Button
var _inv_scroll: ScrollContainer
var _inv_grid: GridContainer
var _inv_empty_lbl: Label
var _wrap_btn: Button
var _shelf_title_lbl: Label
var _shelf_up_btn: Button
var _shelf_page_lbl: Label
var _shelf_down_btn: Button
var _shelf_scroll: ScrollContainer
var _shelf_vbox: VBoxContainer


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_force_pass_scroll_events = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_selected_season = TimeSystem.season_id
	_selected_day = TimeSystem.day_of_season
	_build_ui()

	EventBus.calendar_requested.connect(open_modal)
	EventBus.day_changed.connect(_on_calendar_state_changed)
	EventBus.calendar_event_changed.connect(func(_eid: String) -> void:
		if visible:
			_refresh_all()
	)
	EventBus.gift_wrapped.connect(func(_entry: Dictionary) -> void:
		if visible:
			_refresh_header()
			_refresh_gift_workshop()
	)
	EventBus.birthday_celebrated.connect(func(_sid: String, _is_pl: bool) -> void:
		if visible:
			_refresh_calendar_tab()
	)
	EventBus.item_collected.connect(func(_iid: String, _amt: int) -> void:
		if visible and _active_tab == TAB_GIFT_WRAP:
			_refresh_inventory_grid()
			_refresh_wrap_button()
	)
	EventBus.item_crafted.connect(func(_r: String, _i: String, _a: int, _f: bool) -> void:
		if visible and _active_tab == TAB_GIFT_WRAP:
			_refresh_inventory_grid()
			_refresh_wrap_button()
	)
	EventBus.return_to_title_requested.connect(close_modal)
	EventBus.game_loaded.connect(func() -> void:
		_selected_season = TimeSystem.season_id
		_selected_day = TimeSystem.day_of_season
		if visible:
			_refresh_all()
	)
	EventBus.new_game_started.connect(func() -> void:
		_selected_season = TimeSystem.season_id
		_selected_day = TimeSystem.day_of_season
		if visible:
			_refresh_all()
	)

	get_viewport().size_changed.connect(_sync_layout)
	resized.connect(_sync_layout)
	call_deferred("_sync_layout")


func _on_calendar_state_changed(_day: int, _season: String, _total: int, _year: int) -> void:
	if visible:
		_refresh_header()
		_refresh_calendar_tab()


func open_modal(tab_idx: int = TAB_CALENDAR) -> void:
	var was_open: bool = visible
	if not was_open:
		_selected_season = TimeSystem.season_id
		_selected_day = TimeSystem.day_of_season
	visible = true
	if not was_open:
		AudioSystem.play_page_turn()
	switch_tab(tab_idx)
	PopuhovoTheme.sync_modal_lock(get_parent())
	call_deferred("_sync_layout")


func close_modal() -> void:
	if not visible:
		return
	visible = false
	AudioSystem.play_ui_click()
	PopuhovoTheme.sync_modal_lock(get_parent())


func switch_tab(tab_idx: int) -> void:
	_active_tab = clampi(tab_idx, TAB_CALENDAR, TAB_GIFT_WRAP)
	for i in range(_tab_pages.size()):
		_tab_pages[i].visible = (i == _active_tab)
	for i in range(_tab_buttons.size()):
		_style_mode_tab_button(_tab_buttons[i], i == _active_tab)
	_refresh_header()
	if _active_tab == TAB_CALENDAR:
		_refresh_calendar_tab()
	else:
		_refresh_gift_workshop()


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
		if _active_tab == TAB_CALENDAR and _is_event_over_control(_detail_scroll, event):
			handled = PopuhovoTheme.handle_scroll_input(_detail_scroll, event, 84.0)
		elif _active_tab == TAB_GIFT_WRAP:
			if _is_event_over_control(_inv_scroll, event):
				handled = PopuhovoTheme.handle_scroll_input(_inv_scroll, event, 84.0)
				_sync_scroll_nav(_inv_scroll, _inv_up_btn, _inv_down_btn, _inv_page_lbl)
			elif _is_event_over_control(_shelf_scroll, event):
				handled = PopuhovoTheme.handle_scroll_input(_shelf_scroll, event, 84.0)
				_sync_scroll_nav(_shelf_scroll, _shelf_up_btn, _shelf_down_btn, _shelf_page_lbl)
		if handled or event is InputEventMouseButton:
			get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if visible:
		if event.is_action_pressed("toggle_pause") or event.is_action_pressed("toggle_calendar"):
			get_viewport().set_input_as_handled()
			close_modal()
	else:
		if event.is_action_pressed("toggle_calendar") and not _is_blocked():
			get_viewport().set_input_as_handled()
			open_modal(TAB_CALENDAR)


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
	scrim.color = Color(0.06, 0.04, 0.06, 0.58)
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
	root_vbox.add_theme_constant_override("separation", 10)
	_book.add_child(root_vbox)

	# ── Header Row ──
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	hdr.alignment = BoxContainer.ALIGNMENT_CENTER
	root_vbox.add_child(hdr)

	_title_lbl = PopuhovoTheme.make_label(
		"Календарь Попухово · Год 1",
		20,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	_title_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(_title_lbl)

	# Live Date Pill
	var date_pill := PanelContainer.new()
	date_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var dp_sb := StyleBoxFlat.new()
	dp_sb.bg_color = Color(0.99, 0.945, 0.825, 1.0)
	dp_sb.border_color = Color("#cfa048")
	dp_sb.set_border_width_all(2)
	dp_sb.set_corner_radius_all(8)
	dp_sb.content_margin_left = 8
	dp_sb.content_margin_right = 10
	dp_sb.content_margin_top = 4
	dp_sb.content_margin_bottom = 4
	date_pill.add_theme_stylebox_override("panel", dp_sb)
	hdr.add_child(date_pill)

	var dp_row := HBoxContainer.new()
	dp_row.add_theme_constant_override("separation", 5)
	dp_row.alignment = BoxContainer.ALIGNMENT_CENTER
	date_pill.add_child(dp_row)

	_today_season_ico = TextureRect.new()
	_today_season_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_today_season_ico.custom_minimum_size = Vector2(18, 18)
	_today_season_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_today_season_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_today_season_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dp_row.add_child(_today_season_ico)

	_today_date_lbl = PopuhovoTheme.make_label(
		"Лето, день 1",
		13,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_today_date_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dp_row.add_child(_today_date_lbl)

	var hdr_sp := Control.new()
	hdr_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(hdr_sp)

	var tab_cal_btn := _make_icon_text_button("Календарь праздников", TEX_SEASON_SPRING, 13, Vector2(194, 36), false)
	tab_cal_btn.pressed.connect(func() -> void: switch_tab(TAB_CALENDAR))
	hdr.add_child(tab_cal_btn)
	_tab_buttons.append(tab_cal_btn)

	var tab_wrap_btn := _make_icon_text_button("Упаковка подарков", TEX_GIFT_BERRY, 13, Vector2(174, 36), false)
	tab_wrap_btn.pressed.connect(func() -> void: switch_tab(TAB_GIFT_WRAP))
	hdr.add_child(tab_wrap_btn)
	_tab_buttons.append(tab_wrap_btn)

	var close_btn := _make_compact_button("✕ [Esc / K]", 13, Vector2(106, 36), 12)
	close_btn.pressed.connect(close_modal)
	hdr.add_child(close_btn)

	# Warm divider line
	var hdr_div := ColorRect.new()
	hdr_div.custom_minimum_size = Vector2(0, 2)
	hdr_div.color = Color(0.76, 0.63, 0.44, 0.55)
	root_vbox.add_child(hdr_div)

	# Pages Holder
	var pages_holder := Control.new()
	pages_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pages_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(pages_holder)

	_build_calendar_tab(pages_holder)
	_build_gift_wrap_tab(pages_holder)
	_refresh_all()


func _build_calendar_tab(parent: Control) -> void:
	var page := HBoxContainer.new()
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.add_theme_constant_override("separation", 14)
	parent.add_child(page)
	_tab_pages.append(page)

	# ── Left Side (~58%): Season Switcher + 4x3 Grid ──
	var left_col := VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_col.size_flags_stretch_ratio = 58.0
	left_col.add_theme_constant_override("separation", 8)
	page.add_child(left_col)

	var season_row := HBoxContainer.new()
	season_row.add_theme_constant_override("separation", 6)
	left_col.add_child(season_row)

	for sid: String in TimeSystem.SEASONS:
		var s_id: String = sid
		var sbtn := _make_season_button(s_id)
		sbtn.pressed.connect(func() -> void:
			_selected_season = s_id
			_selected_day = clampi(_selected_day, 1, TimeSystem.DAYS_PER_SEASON)
			_refresh_calendar_tab()
		)
		season_row.add_child(sbtn)
		_season_btns[s_id] = sbtn

	# Compact season info + legend strip
	var info_row := HBoxContainer.new()
	info_row.add_theme_constant_override("separation", 8)
	left_col.add_child(info_row)

	_season_summary_lbl = PopuhovoTheme.make_label("", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_season_summary_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_row.add_child(_season_summary_lbl)

	var legend_lbl := PopuhovoTheme.make_label("★ Сегодня · ✓ Пройдено", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, false, false)
	info_row.add_child(legend_lbl)

	# 4 columns x 3 rows Calendar Grid (Days 1..12)
	_calendar_grid = GridContainer.new()
	_calendar_grid.columns = 4
	_calendar_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_calendar_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_calendar_grid.add_theme_constant_override("h_separation", 8)
	_calendar_grid.add_theme_constant_override("v_separation", 8)
	left_col.add_child(_calendar_grid)

	# ── Right Side (~42%): Selected Day Details Card ──
	var detail_card := PanelContainer.new()
	detail_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail_card.size_flags_stretch_ratio = 42.0
	var dc_sb := StyleBoxFlat.new()
	dc_sb.bg_color = Color(0.992, 0.968, 0.912, 0.98)
	dc_sb.border_color = Color("#c89e5a")
	dc_sb.set_border_width_all(2)
	dc_sb.set_corner_radius_all(10)
	dc_sb.content_margin_left = 14
	dc_sb.content_margin_right = 14
	dc_sb.content_margin_top = 12
	dc_sb.content_margin_bottom = 12
	detail_card.add_theme_stylebox_override("panel", dc_sb)
	page.add_child(detail_card)

	var detail_root := VBoxContainer.new()
	detail_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail_root.add_theme_constant_override("separation", 8)
	detail_card.add_child(detail_root)

	# Detail Header Row
	var d_hdr := HBoxContainer.new()
	d_hdr.add_theme_constant_override("separation", 8)
	d_hdr.alignment = BoxContainer.ALIGNMENT_CENTER
	detail_root.add_child(d_hdr)

	_detail_season_ico = TextureRect.new()
	_detail_season_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_detail_season_ico.custom_minimum_size = Vector2(22, 22)
	_detail_season_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_detail_season_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_detail_season_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	d_hdr.add_child(_detail_season_ico)

	_detail_date_lbl = PopuhovoTheme.make_label("Лето · День 1", 18, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_detail_date_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail_date_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	d_hdr.add_child(_detail_date_lbl)

	_detail_today_pill = _make_badge_pill("★ Сегодня", Color("#f6cd58"), Color("#b87c14"), PopuhovoTheme.INK_DARK, 11)
	_detail_today_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	d_hdr.add_child(_detail_today_pill)

	var d_div1 := ColorRect.new()
	d_div1.custom_minimum_size = Vector2(0, 1)
	d_div1.color = Color(0.76, 0.64, 0.46, 0.50)
	detail_root.add_child(d_div1)

	# Scrollable Detail Content Area
	_detail_scroll = ScrollContainer.new()
	_detail_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_detail_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	detail_root.add_child(_detail_scroll)

	_detail_vbox = VBoxContainer.new()
	_detail_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail_vbox.add_theme_constant_override("separation", 9)
	PopuhovoTheme.add_scroll_child(_detail_scroll, _detail_vbox, 8)

	var d_div2 := ColorRect.new()
	d_div2.custom_minimum_size = Vector2(0, 1)
	d_div2.color = Color(0.76, 0.64, 0.46, 0.50)
	detail_root.add_child(d_div2)

	# Bottom Sandbox Action Buttons
	var btn_box := VBoxContainer.new()
	btn_box.add_theme_constant_override("separation", 6)
	detail_root.add_child(btn_box)

	_jump_day_btn = _make_icon_text_button("Перейти к этому дню", TEX_SEASON_SUMMER, 14, Vector2(0, 38), true)
	_jump_day_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_jump_day_btn.pressed.connect(_on_jump_to_selected_day)
	btn_box.add_child(_jump_day_btn)

	_goto_wrap_btn = _make_icon_text_button("Упаковать подарок", TEX_GIFT_GOLD, 14, Vector2(0, 38), false)
	_goto_wrap_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_goto_wrap_btn.pressed.connect(func() -> void: switch_tab(TAB_GIFT_WRAP))
	btn_box.add_child(_goto_wrap_btn)


func _build_gift_wrap_tab(parent: Control) -> void:
	var page := HBoxContainer.new()
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.add_theme_constant_override("separation", 14)
	page.visible = false
	parent.add_child(page)
	_tab_pages.append(page)

	# ── Left Column (~56%): Wrap Style Picker + Scrollable Basket Grid + Wrap Button ──
	var left_col := VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_col.size_flags_stretch_ratio = 56.0
	left_col.add_theme_constant_override("separation", 8)
	page.add_child(left_col)

	var style_hdr := PopuhovoTheme.make_label("1. Выбери праздничную упаковку", 15, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	left_col.add_child(style_hdr)

	_wrap_styles_grid = GridContainer.new()
	_wrap_styles_grid.columns = 2
	_wrap_styles_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_wrap_styles_grid.add_theme_constant_override("h_separation", 8)
	_wrap_styles_grid.add_theme_constant_override("v_separation", 6)
	left_col.add_child(_wrap_styles_grid)

	# Basket Header + Scroll Arrows
	var inv_hdr := HBoxContainer.new()
	inv_hdr.add_theme_constant_override("separation", 6)
	inv_hdr.alignment = BoxContainer.ALIGNMENT_CENTER
	left_col.add_child(inv_hdr)

	var inv_title := PopuhovoTheme.make_label("2. Выбери предмет из корзинки", 15, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	inv_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inv_hdr.add_child(inv_title)

	_inv_count_lbl = PopuhovoTheme.make_label("0 шт.", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	inv_hdr.add_child(_inv_count_lbl)

	_inv_up_btn = PopuhovoTheme.make_arrow_button("▲", "Прокрутить предметы вверх", Vector2(30, 28))
	_inv_up_btn.pressed.connect(func() -> void: _scroll_by(_inv_scroll, -140, _inv_up_btn, _inv_down_btn, _inv_page_lbl))
	inv_hdr.add_child(_inv_up_btn)

	_inv_page_lbl = PopuhovoTheme.make_label("1/1", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_inv_page_lbl.custom_minimum_size = Vector2(34, 0)
	inv_hdr.add_child(_inv_page_lbl)

	_inv_down_btn = PopuhovoTheme.make_arrow_button("▼", "Прокрутить предметы вниз", Vector2(30, 28))
	_inv_down_btn.pressed.connect(func() -> void: _scroll_by(_inv_scroll, 140, _inv_up_btn, _inv_down_btn, _inv_page_lbl))
	inv_hdr.add_child(_inv_down_btn)

	# Scrollable Basket Box
	var inv_panel := PanelContainer.new()
	inv_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inv_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var ip_sb := StyleBoxFlat.new()
	ip_sb.bg_color = Color(0.968, 0.935, 0.870, 0.95)
	ip_sb.border_color = Color("#c4a272")
	ip_sb.set_border_width_all(2)
	ip_sb.set_corner_radius_all(9)
	ip_sb.content_margin_left = 8
	ip_sb.content_margin_right = 6
	ip_sb.content_margin_top = 6
	ip_sb.content_margin_bottom = 6
	inv_panel.add_theme_stylebox_override("panel", ip_sb)
	left_col.add_child(inv_panel)

	var inv_stack := Control.new()
	inv_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inv_stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inv_panel.add_child(inv_stack)

	_inv_scroll = ScrollContainer.new()
	_inv_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_inv_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	inv_stack.add_child(_inv_scroll)

	_inv_grid = GridContainer.new()
	_inv_grid.columns = 3
	_inv_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inv_grid.add_theme_constant_override("h_separation", 6)
	_inv_grid.add_theme_constant_override("v_separation", 6)
	PopuhovoTheme.add_scroll_child(_inv_scroll, _inv_grid, 8)
	var inv_vbar := _inv_scroll.get_v_scroll_bar()
	if inv_vbar != null:
		inv_vbar.value_changed.connect(func(_v: float) -> void: _sync_scroll_nav(_inv_scroll, _inv_up_btn, _inv_down_btn, _inv_page_lbl))
		inv_vbar.changed.connect(func() -> void: _sync_scroll_nav(_inv_scroll, _inv_up_btn, _inv_down_btn, _inv_page_lbl))

	_inv_empty_lbl = PopuhovoTheme.make_label(
		"В корзинке пока нет предметов для упаковки.\nСобери ягодки или приготовь угощение в деревне!",
		14,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_CENTER
	)
	_inv_empty_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_inv_empty_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_inv_empty_lbl.visible = false
	inv_stack.add_child(_inv_empty_lbl)

	# Prominent Golden Wrap Button
	_wrap_btn = _make_icon_text_button("Упаковать выбранное (+1 ♥)", TEX_GIFT_GOLD, 15, Vector2(0, 44), true)
	_wrap_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_wrap_btn.pressed.connect(_on_wrap_selected_pressed)
	left_col.add_child(_wrap_btn)

	# ── Right Column (~44%): Ready Wrapped Gifts Shelf + Helpful Tip ──
	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.size_flags_stretch_ratio = 44.0
	right_col.add_theme_constant_override("separation", 8)
	page.add_child(right_col)

	var shelf_hdr := HBoxContainer.new()
	shelf_hdr.add_theme_constant_override("separation", 6)
	shelf_hdr.alignment = BoxContainer.ALIGNMENT_CENTER
	right_col.add_child(shelf_hdr)

	_shelf_title_lbl = PopuhovoTheme.make_label("Готовые подарки (0 / 30)", 15, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_shelf_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shelf_hdr.add_child(_shelf_title_lbl)

	_shelf_up_btn = PopuhovoTheme.make_arrow_button("▲", "Прокрутить полку вверх", Vector2(30, 28))
	_shelf_up_btn.pressed.connect(func() -> void: _scroll_by(_shelf_scroll, -140, _shelf_up_btn, _shelf_down_btn, _shelf_page_lbl))
	shelf_hdr.add_child(_shelf_up_btn)

	_shelf_page_lbl = PopuhovoTheme.make_label("1/1", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_shelf_page_lbl.custom_minimum_size = Vector2(34, 0)
	shelf_hdr.add_child(_shelf_page_lbl)

	_shelf_down_btn = PopuhovoTheme.make_arrow_button("▼", "Прокрутить полку вниз", Vector2(30, 28))
	_shelf_down_btn.pressed.connect(func() -> void: _scroll_by(_shelf_scroll, 140, _shelf_up_btn, _shelf_down_btn, _shelf_page_lbl))
	shelf_hdr.add_child(_shelf_down_btn)

	var shelf_panel := PanelContainer.new()
	shelf_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shelf_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var sp_sb := StyleBoxFlat.new()
	sp_sb.bg_color = Color(0.992, 0.968, 0.912, 0.98)
	sp_sb.border_color = Color("#c89e5a")
	sp_sb.set_border_width_all(2)
	sp_sb.set_corner_radius_all(9)
	sp_sb.content_margin_left = 10
	sp_sb.content_margin_right = 6
	sp_sb.content_margin_top = 8
	sp_sb.content_margin_bottom = 8
	shelf_panel.add_theme_stylebox_override("panel", sp_sb)
	right_col.add_child(shelf_panel)

	_shelf_scroll = ScrollContainer.new()
	_shelf_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_shelf_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_shelf_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	shelf_panel.add_child(_shelf_scroll)

	_shelf_vbox = VBoxContainer.new()
	_shelf_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_shelf_vbox.add_theme_constant_override("separation", 6)
	PopuhovoTheme.add_scroll_child(_shelf_scroll, _shelf_vbox, 8)
	var shelf_vbar := _shelf_scroll.get_v_scroll_bar()
	if shelf_vbar != null:
		shelf_vbar.value_changed.connect(func(_v: float) -> void: _sync_scroll_nav(_shelf_scroll, _shelf_up_btn, _shelf_down_btn, _shelf_page_lbl))
		shelf_vbar.changed.connect(func() -> void: _sync_scroll_nav(_shelf_scroll, _shelf_up_btn, _shelf_down_btn, _shelf_page_lbl))

	# Helpful Tip Card
	var tip_card := PanelContainer.new()
	tip_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var tip_sb := StyleBoxFlat.new()
	tip_sb.bg_color = Color(1.0, 0.958, 0.855, 1.0)
	tip_sb.border_color = Color("#d89c36")
	tip_sb.set_border_width_all(2)
	tip_sb.set_corner_radius_all(8)
	tip_sb.content_margin_left = 10
	tip_sb.content_margin_right = 10
	tip_sb.content_margin_top = 8
	tip_sb.content_margin_bottom = 8
	tip_card.add_theme_stylebox_override("panel", tip_sb)
	right_col.add_child(tip_card)

	var tip_row := HBoxContainer.new()
	tip_row.add_theme_constant_override("separation", 8)
	tip_row.alignment = BoxContainer.ALIGNMENT_CENTER
	tip_card.add_child(tip_row)

	var tip_ico := TextureRect.new()
	tip_ico.texture = TEX_GIFT_BERRY
	tip_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tip_ico.custom_minimum_size = Vector2(26, 26)
	tip_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tip_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tip_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tip_row.add_child(tip_ico)

	var tip_lbl := PopuhovoTheme.make_label(
		"Вручай упакованные подарки в диалоге с жителями (кнопка «Угостить»): +1 ♥ бонус, а в День Рождения — ×2 ♥ и ответный подарок!",
		12,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		false
	)
	tip_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tip_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tip_row.add_child(tip_lbl)


# ==============================================================================
# REFRESH LOGIC
# ==============================================================================

func _refresh_all() -> void:
	_refresh_header()
	_refresh_calendar_tab()
	_refresh_gift_workshop()


func _refresh_header() -> void:
	if _title_lbl != null:
		_title_lbl.text = "Календарь Попухово · Год %d" % TimeSystem.year
	if _today_season_ico != null:
		_today_season_ico.texture = _get_season_texture(TimeSystem.season_id)
	if _today_date_lbl != null:
		_today_date_lbl.text = "%s, день %d" % [TimeSystem.get_season_title(TimeSystem.season_id), TimeSystem.day_of_season]


func _refresh_calendar_tab() -> void:
	_refresh_season_buttons()
	_refresh_calendar_grid()
	_refresh_detail_card()


func _refresh_season_buttons() -> void:
	for sid_k in _season_btns.keys():
		var sid: String = str(sid_k)
		var btn: Button = _season_btns[sid] as Button
		if btn == null:
			continue
		var is_active: bool = (sid == _selected_season)
		var is_now: bool = (sid == TimeSystem.season_id)
		var meta: Dictionary = SEASON_META.get(sid, {}) as Dictionary
		var accent: Color = meta.get("accent", Color("#c98820")) as Color if meta.get("accent", null) is Color else Color("#c98820")
		var soft_bg: Color = meta.get("soft_bg", Color(0.97, 0.94, 0.87, 1.0)) as Color if meta.get("soft_bg", null) is Color else Color(0.97, 0.94, 0.87, 1.0)

		var n_sb := StyleBoxFlat.new()
		n_sb.bg_color = Color(1.0, 0.965, 0.845, 1.0) if is_active else soft_bg
		n_sb.border_color = Color("#d99418") if is_active else accent.lerp(Color("#b59b76"), 0.45)
		n_sb.set_border_width_all(3 if is_active else 2)
		n_sb.set_corner_radius_all(8)
		n_sb.content_margin_left = 8
		n_sb.content_margin_right = 8
		n_sb.content_margin_top = 4
		n_sb.content_margin_bottom = 4

		var h_sb := n_sb.duplicate() as StyleBoxFlat
		h_sb.bg_color = n_sb.bg_color.lightened(0.05)
		h_sb.border_color = Color("#e0a224")

		btn.add_theme_stylebox_override("normal", n_sb)
		btn.add_theme_stylebox_override("hover", h_sb)
		btn.add_theme_stylebox_override("pressed", n_sb)

		if btn.has_meta("now_star"):
			var star_lbl := btn.get_meta("now_star") as Label
			if star_lbl != null:
				star_lbl.visible = is_now


func _refresh_calendar_grid() -> void:
	if _calendar_grid == null:
		return
	for ch in _calendar_grid.get_children():
		ch.queue_free()

	var fest_count: int = 0
	var bday_count: int = 0
	var smeta: Dictionary = SEASON_META.get(_selected_season, {}) as Dictionary
	var fest_bg: Color = smeta.get("fest_bg", Color(1.0, 0.95, 0.85, 1.0)) as Color if smeta.get("fest_bg", null) is Color else Color(1.0, 0.95, 0.85, 1.0)
	var fest_banner_col: Color = smeta.get("fest_banner", Color(0.95, 0.82, 0.55, 0.95)) as Color if smeta.get("fest_banner", null) is Color else Color(0.95, 0.82, 0.55, 0.95)
	var fest_border_col: Color = smeta.get("fest_border", Color("#d49638")) as Color if smeta.get("fest_border", null) is Color else Color("#d49638")

	for day_num in range(1, TimeSystem.DAYS_PER_SEASON + 1):
		var d_idx: int = day_num
		var fest: Dictionary = DataRegistry.get_festival_for_date(_selected_season, d_idx)
		var bdays: Array[Dictionary] = DataRegistry.get_birthdays_for_date(_selected_season, d_idx)
		var has_fest: bool = not fest.is_empty()
		var has_bday: bool = not bdays.is_empty()
		if has_fest:
			fest_count += 1
		if has_bday:
			bday_count += bdays.size()

		var is_today: bool = (_selected_season == TimeSystem.season_id and d_idx == TimeSystem.day_of_season)
		var is_selected: bool = (d_idx == _selected_day)
		var is_player_bday: bool = false
		for bd: Dictionary in bdays:
			if bool(bd.get("is_player_birthday", false)):
				is_player_bday = true
				break

		var fest_id: String = str(fest.get("id", ""))
		var fest_done: bool = has_fest and FluffSystem.has_done_festival_activity_this_year(fest_id)
		var bday_done: bool = false
		if has_bday:
			if is_player_bday:
				bday_done = FluffSystem.player_birthday_claimed_years.has(TimeSystem.year)
			else:
				bday_done = true
				for bd: Dictionary in bdays:
					var bsid: String = str(bd.get("species_id", ""))
					if not FluffSystem.has_gifted_birthday_this_year(bsid):
						bday_done = false
						break

		var cell := PanelContainer.new()
		cell.custom_minimum_size = Vector2(124, 112)
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.size_flags_vertical = Control.SIZE_EXPAND_FILL
		cell.mouse_filter = Control.MOUSE_FILTER_STOP
		cell.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

		var bg_col := Color(0.978, 0.950, 0.892, 0.98)
		var bd_col := Color("#c6ab82")
		if has_fest:
			bg_col = fest_bg
			bd_col = fest_border_col
		elif is_player_bday:
			bg_col = Color(1.0, 0.955, 0.815, 1.0)
			bd_col = Color("#d89a22")
		elif has_bday:
			bg_col = Color(0.985, 0.940, 0.960, 0.98)
			bd_col = Color("#c488a2")

		if is_selected:
			bg_col = bg_col.lerp(Color(1.0, 0.968, 0.835, 1.0), 0.48)
			bd_col = Color("#e09914")
		elif is_today:
			bd_col = Color("#d18e1c")

		var base_sb := StyleBoxFlat.new()
		base_sb.bg_color = bg_col
		base_sb.border_color = bd_col
		base_sb.set_border_width_all(3 if is_selected else 2)
		base_sb.set_corner_radius_all(8)
		base_sb.content_margin_left = 7
		base_sb.content_margin_right = 7
		base_sb.content_margin_top = 5
		base_sb.content_margin_bottom = 6

		var hover_sb := base_sb.duplicate() as StyleBoxFlat
		hover_sb.bg_color = bg_col.lightened(0.04)
		hover_sb.border_color = Color("#e5a422") if is_selected else bd_col.darkened(0.14)

		cell.add_theme_stylebox_override("panel", base_sb)
		cell.mouse_entered.connect(func() -> void: cell.add_theme_stylebox_override("panel", hover_sb))
		cell.mouse_exited.connect(func() -> void: cell.add_theme_stylebox_override("panel", base_sb))
		cell.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton:
				var mb := ev as InputEventMouseButton
				if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
					AudioSystem.play_ui_click()
					_selected_day = d_idx
					_refresh_calendar_tab()
					cell.accept_event()
		)
		_calendar_grid.add_child(cell)

		var col := VBoxContainer.new()
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.size_flags_vertical = Control.SIZE_EXPAND_FILL
		col.add_theme_constant_override("separation", 3)
		cell.add_child(col)

		# Top Row: Day number + Today / Done badge
		var top_row := HBoxContainer.new()
		top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_row.add_theme_constant_override("separation", 4)
		col.add_child(top_row)

		var num_lbl := PopuhovoTheme.make_label(
			str(d_idx),
			15,
			PopuhovoTheme.INK_DARK,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			true
		)
		num_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_row.add_child(num_lbl)

		var top_sp := Control.new()
		top_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top_sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_row.add_child(top_sp)

		if is_today:
			var t_badge := _make_badge_pill("★ Сегодня", Color("#f6cd58"), Color("#b87c14"), PopuhovoTheme.INK_DARK, 10)
			t_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			top_row.add_child(t_badge)
		elif fest_done or bday_done:
			var ok_badge := _make_badge_pill("✓", Color("#d8f3cf"), Color("#4b9448"), Color("#1f6426"), 10)
			ok_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			top_row.add_child(ok_badge)

		# Center Content
		var mid := VBoxContainer.new()
		mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
		mid.alignment = BoxContainer.ALIGNMENT_CENTER
		mid.add_theme_constant_override("separation", 4)
		col.add_child(mid)

		if has_fest:
			var ico_center := CenterContainer.new()
			ico_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
			mid.add_child(ico_center)

			var f_ico := TextureRect.new()
			f_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			f_ico.custom_minimum_size = Vector2(32, 32)
			f_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			f_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			f_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var f_path: String = str(fest.get("icon", ""))
			if not f_path.is_empty() and ResourceLoader.exists(f_path):
				f_ico.texture = load(f_path) as Texture2D
			ico_center.add_child(f_ico)

			var short_t: String = str(fest.get("short_title", fest.get("title", "Праздник")))
			if fest_done:
				short_t = "%s ✓" % short_t
			var f_pill := PanelContainer.new()
			f_pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			f_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var fp_sb := StyleBoxFlat.new()
			fp_sb.bg_color = fest_banner_col
			fp_sb.border_color = fest_border_col
			fp_sb.set_border_width_all(1)
			fp_sb.set_corner_radius_all(5)
			fp_sb.content_margin_left = 4
			fp_sb.content_margin_right = 4
			fp_sb.content_margin_top = 2
			fp_sb.content_margin_bottom = 2
			f_pill.add_theme_stylebox_override("panel", fp_sb)
			mid.add_child(f_pill)

			var f_lbl := PopuhovoTheme.make_label(short_t, 11, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
			f_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			f_lbl.clip_text = true
			f_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			f_pill.add_child(f_lbl)

		elif has_bday:
			var p_row := HBoxContainer.new()
			p_row.alignment = BoxContainer.ALIGNMENT_CENTER
			p_row.add_theme_constant_override("separation", 4)
			p_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
			mid.add_child(p_row)

			var p_dim: float = 36.0 if bdays.size() == 1 else 30.0
			for bd_idx in range(mini(2, bdays.size())):
				var bd: Dictionary = bdays[bd_idx]
				var sid: String = str(bd.get("species_id", "player_baby"))
				var is_pl: bool = bool(bd.get("is_player_birthday", false))
				var p_path: String = PopuhovoTheme.get_portrait_path(sid, "crown_gold" if is_pl else "")
				var p_rect := TextureRect.new()
				p_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				p_rect.custom_minimum_size = Vector2(p_dim, p_dim)
				p_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				p_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				p_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
				if ResourceLoader.exists(p_path):
					p_rect.texture = load(p_path) as Texture2D
				p_row.add_child(p_rect)

			var pill_text: String = ""
			if is_player_bday:
				pill_text = "★ Твой ДР!"
			elif bdays.size() == 1:
				var sid0: String = str(bdays[0].get("species_id", ""))
				pill_text = "ДР: %s" % _get_short_villager_name(sid0)
			else:
				pill_text = "ДР: %d друга" % bdays.size()

			var b_pill := PanelContainer.new()
			b_pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var bp_sb := StyleBoxFlat.new()
			bp_sb.bg_color = Color("#fae096") if is_player_bday else Color(0.96, 0.85, 0.90, 0.95)
			bp_sb.border_color = Color("#d4961e") if is_player_bday else Color("#bd7b98")
			bp_sb.set_border_width_all(1)
			bp_sb.set_corner_radius_all(5)
			bp_sb.content_margin_left = 4
			bp_sb.content_margin_right = 4
			bp_sb.content_margin_top = 2
			bp_sb.content_margin_bottom = 2
			b_pill.add_theme_stylebox_override("panel", bp_sb)
			mid.add_child(b_pill)

			var b_lbl := PopuhovoTheme.make_label(pill_text, 11, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
			b_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b_lbl.clip_text = true
			b_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			b_pill.add_child(b_lbl)

		else:
			var calm_lbl := PopuhovoTheme.make_label("✦", 14, Color(0.75, 0.66, 0.52, 0.42), HORIZONTAL_ALIGNMENT_CENTER)
			calm_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			mid.add_child(calm_lbl)

	if _season_summary_lbl != null:
		_season_summary_lbl.text = "%s · Праздники: %d · Дни рождения: %d" % [
			TimeSystem.get_season_title(_selected_season), fest_count, bday_count
		]


func _refresh_detail_card() -> void:
	if _detail_vbox == null:
		return
	var is_today: bool = (_selected_season == TimeSystem.season_id and _selected_day == TimeSystem.day_of_season)
	if _detail_season_ico != null:
		_detail_season_ico.texture = _get_season_texture(_selected_season)
	if _detail_date_lbl != null:
		_detail_date_lbl.text = "%s · День %d" % [TimeSystem.get_season_title(_selected_season), _selected_day]
	if _detail_today_pill != null:
		_detail_today_pill.visible = is_today

	if _jump_day_btn != null:
		_jump_day_btn.disabled = is_today
		_set_icon_text_button(
			_jump_day_btn,
			"✓ Вы уже в этом дне" if is_today else "Перейти к этому дню",
			_get_season_texture(_selected_season)
		)

	for ch in _detail_vbox.get_children():
		ch.queue_free()

	var fest: Dictionary = DataRegistry.get_festival_for_date(_selected_season, _selected_day)
	var bdays: Array[Dictionary] = DataRegistry.get_birthdays_for_date(_selected_season, _selected_day)

	if not fest.is_empty():
		_populate_festival_detail(fest)
	if not bdays.is_empty():
		for bd: Dictionary in bdays:
			_populate_birthday_detail(bd)
	if fest.is_empty() and bdays.is_empty():
		_populate_ordinary_day_detail()

	PopuhovoTheme.set_scroll_children_pass(_detail_vbox)
	if _detail_scroll != null:
		_detail_scroll.scroll_vertical = 0


func _populate_festival_detail(fest: Dictionary) -> void:
	var fid: String = str(fest.get("id", ""))
	var f_title: String = str(fest.get("title", "Праздник"))
	var f_summary: String = str(fest.get("summary", ""))
	var f_act_title: String = str(fest.get("activity_title", ""))
	var f_icon_path: String = str(fest.get("icon", ""))
	var crown_bonus: int = int(fest.get("crown_bonus", 0))
	var done_this_year: bool = FluffSystem.has_done_festival_activity_this_year(fid)

	# Icon + Title + Status Row
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	_detail_vbox.add_child(top)

	var icon_box := PanelContainer.new()
	icon_box.custom_minimum_size = Vector2(58, 58)
	icon_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var ib_sb := StyleBoxFlat.new()
	ib_sb.bg_color = Color(1.0, 0.945, 0.805, 1.0)
	ib_sb.border_color = Color("#d89a2c")
	ib_sb.set_border_width_all(2)
	ib_sb.set_corner_radius_all(10)
	ib_sb.content_margin_left = 7
	ib_sb.content_margin_right = 7
	ib_sb.content_margin_top = 7
	ib_sb.content_margin_bottom = 7
	icon_box.add_theme_stylebox_override("panel", ib_sb)
	top.add_child(icon_box)

	var ico := TextureRect.new()
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if not f_icon_path.is_empty() and ResourceLoader.exists(f_icon_path):
		ico.texture = load(f_icon_path) as Texture2D
	icon_box.add_child(ico)

	var t_col := VBoxContainer.new()
	t_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t_col.add_theme_constant_override("separation", 4)
	top.add_child(t_col)

	var title_lbl := PopuhovoTheme.make_label(f_title, 16, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t_col.add_child(title_lbl)

	var st_wrap := HBoxContainer.new()
	t_col.add_child(st_wrap)
	var st_pill := _make_badge_pill(
		"Пройдено в этом году ✓" if done_this_year else "✦ Ждёт тебя на площади!",
		Color("#d8f3cf") if done_this_year else Color("#fce8b4"),
		Color("#4b9448") if done_this_year else Color("#d29024"),
		Color("#1e6224") if done_this_year else PopuhovoTheme.INK_DARK,
		11
	)
	st_wrap.add_child(st_pill)

	# Lore summary
	var lore_lbl := PopuhovoTheme.make_label(f_summary, 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT)
	lore_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lore_lbl.add_theme_constant_override("line_spacing", 3)
	_detail_vbox.add_child(lore_lbl)

	if not f_act_title.is_empty():
		var act_lbl := PopuhovoTheme.make_label("★ Событие на площади: %s" % f_act_title, 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		act_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_detail_vbox.add_child(act_lbl)

	# Rewards Preview Box
	var r_raw: Variant = fest.get("reward_items", [])
	var r_list: Array = r_raw as Array if typeof(r_raw) == TYPE_ARRAY else []
	if not r_list.is_empty() or crown_bonus > 0:
		var rew_card := PanelContainer.new()
		rew_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var rc_sb := StyleBoxFlat.new()
		rc_sb.bg_color = Color(0.965, 0.928, 0.848, 0.95)
		rc_sb.border_color = Color("#cfa768")
		rc_sb.set_border_width_all(1)
		rc_sb.set_corner_radius_all(8)
		rc_sb.content_margin_left = 10
		rc_sb.content_margin_right = 10
		rc_sb.content_margin_top = 8
		rc_sb.content_margin_bottom = 8
		rew_card.add_theme_stylebox_override("panel", rc_sb)
		_detail_vbox.add_child(rew_card)

		var rc_col := VBoxContainer.new()
		rc_col.add_theme_constant_override("separation", 5)
		rew_card.add_child(rc_col)

		var rc_hdr := PopuhovoTheme.make_label("Награды праздника:", 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		rc_col.add_child(rc_hdr)

		for r_entry in r_list:
			if not (r_entry is Dictionary):
				continue
			var rd := r_entry as Dictionary
			var rid: String = str(rd.get("id", ""))
			var amt: int = maxi(1, int(rd.get("amount", 1)))
			if rid.is_empty():
				continue
			var r_row := HBoxContainer.new()
			r_row.add_theme_constant_override("separation", 6)
			r_row.alignment = BoxContainer.ALIGNMENT_BEGIN
			rc_col.add_child(r_row)

			var r_ico := TextureRect.new()
			r_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			r_ico.custom_minimum_size = Vector2(20, 20)
			r_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			r_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			r_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			r_ico.texture = _get_item_icon(rid)
			r_row.add_child(r_ico)

			var r_lbl := PopuhovoTheme.make_label("%s ×%d" % [_get_item_name(rid), amt], 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, false)
			r_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			r_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			r_row.add_child(r_lbl)

		if crown_bonus > 0:
			var cr_lbl := PopuhovoTheme.make_label("★ +%d%% прогресса Золотой короны" % crown_bonus, 12, Color("#9a6210"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
			rc_col.add_child(cr_lbl)


func _populate_birthday_detail(bd: Dictionary) -> void:
	var sid: String = str(bd.get("species_id", "player_baby"))
	var b_title: String = str(bd.get("title", "День рождения"))
	var lore_note: String = str(bd.get("lore_note", ""))
	var fav_hint: String = str(bd.get("fav_hint", ""))
	var is_pl: bool = bool(bd.get("is_player_birthday", false))
	var is_shy: bool = bool(bd.get("shy_birthday", false))
	var already_done: bool = FluffSystem.player_birthday_claimed_years.has(TimeSystem.year) if is_pl else FluffSystem.has_gifted_birthday_this_year(sid)

	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var c_sb := StyleBoxFlat.new()
	c_sb.bg_color = Color(1.0, 0.962, 0.875, 0.96) if is_pl else Color(0.992, 0.954, 0.962, 0.95)
	c_sb.border_color = Color("#d89a22") if is_pl else Color("#cc92aa")
	c_sb.set_border_width_all(1)
	c_sb.set_corner_radius_all(9)
	c_sb.content_margin_left = 10
	c_sb.content_margin_right = 10
	c_sb.content_margin_top = 10
	c_sb.content_margin_bottom = 10
	card.add_theme_stylebox_override("panel", c_sb)
	_detail_vbox.add_child(card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 7)
	card.add_child(col)

	# Portrait + Title Row
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	col.add_child(top)

	if AnimatedPopushokPortrait.is_bust_species(sid):
		var b_slot: Dictionary = PopuhovoTheme.make_bust_portrait_frame(
			sid,
			Color(0.95, 0.91, 0.82, 1.0),
			Color(0.42, 0.25, 0.12, 1.0),
			Vector2(80.0, 78.0),
			1,
			false
		)
		var b_frame := b_slot.get("frame", null) as Control
		if b_frame != null:
			b_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			top.add_child(b_frame)
	else:
		var p_box := PanelContainer.new()
		p_box.custom_minimum_size = Vector2(76, 76)
		p_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var pb_sb := StyleBoxFlat.new()
		pb_sb.bg_color = Color(0.995, 0.968, 0.895, 1.0)
		pb_sb.border_color = Color("#d89a2c") if is_pl else Color("#c99878")
		pb_sb.set_border_width_all(2)
		pb_sb.set_corner_radius_all(10)
		pb_sb.content_margin_left = 2
		pb_sb.content_margin_right = 2
		pb_sb.content_margin_top = 2
		pb_sb.content_margin_bottom = 2
		p_box.add_theme_stylebox_override("panel", pb_sb)
		top.add_child(p_box)

		var p_center := CenterContainer.new()
		p_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
		p_box.add_child(p_center)

		var anim_p := PopuhovoTheme.make_popushok_portrait(sid, "crown_gold" if is_pl else "", 1, true)
		p_center.add_child(anim_p)

	var hdr_col := VBoxContainer.new()
	hdr_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr_col.add_theme_constant_override("separation", 4)
	top.add_child(hdr_col)

	var t_lbl := PopuhovoTheme.make_label(b_title, 15, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	t_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hdr_col.add_child(t_lbl)

	var badges_row := HBoxContainer.new()
	badges_row.add_theme_constant_override("separation", 4)
	hdr_col.add_child(badges_row)

	var st_text: String = ""
	if is_pl:
		st_text = "Торт получен ✓" if already_done else "★ Твой праздник!"
	else:
		st_text = "Поздравлен в этом году ✓" if already_done else "✦ Именинник дня"
	var st_pill := _make_badge_pill(
		st_text,
		Color("#d8f3cf") if already_done else Color("#fce8b4"),
		Color("#4b9448") if already_done else Color("#d29024"),
		Color("#1e6224") if already_done else PopuhovoTheme.INK_DARK,
		11
	)
	badges_row.add_child(st_pill)

	if is_shy:
		var shy_pill := _make_badge_pill("Тсс · Стесняется шума", Color("#e8eef9"), Color("#7896c8"), Color("#2c466e"), 10)
		col.add_child(shy_pill)

	# Lore Note
	if not lore_note.is_empty():
		var lore_lbl := PopuhovoTheme.make_label(lore_note, 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT)
		lore_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lore_lbl.add_theme_constant_override("line_spacing", 2)
		col.add_child(lore_lbl)

	# Favorite Gifts Hint
	if not fav_hint.is_empty():
		var fav_box := PanelContainer.new()
		fav_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var fb_sb := StyleBoxFlat.new()
		fb_sb.bg_color = Color(0.975, 0.945, 0.875, 0.95)
		fb_sb.border_color = Color("#cfa768")
		fb_sb.set_border_width_all(1)
		fb_sb.set_corner_radius_all(7)
		fb_sb.content_margin_left = 8
		fb_sb.content_margin_right = 8
		fb_sb.content_margin_top = 5
		fb_sb.content_margin_bottom = 5
		fav_box.add_theme_stylebox_override("panel", fb_sb)
		col.add_child(fav_box)

		var fav_lbl := PopuhovoTheme.make_label("★ %s" % fav_hint, 12, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		fav_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		fav_box.add_child(fav_lbl)

	# Birthday Bonus Callout
	var bonus_box := PanelContainer.new()
	bonus_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var bb_sb := StyleBoxFlat.new()
	bb_sb.bg_color = Color(1.0, 0.935, 0.835, 1.0)
	bb_sb.border_color = Color("#d98b2b")
	bb_sb.set_border_width_all(1)
	bb_sb.set_corner_radius_all(7)
	bb_sb.content_margin_left = 8
	bb_sb.content_margin_right = 8
	bb_sb.content_margin_top = 6
	bb_sb.content_margin_bottom = 6
	bonus_box.add_theme_stylebox_override("panel", bb_sb)
	col.add_child(bonus_box)

	var bonus_row := HBoxContainer.new()
	bonus_row.add_theme_constant_override("separation", 6)
	bonus_row.alignment = BoxContainer.ALIGNMENT_CENTER
	bonus_box.add_child(bonus_row)

	var b_ico := TextureRect.new()
	b_ico.texture = TEX_BIRTHDAY_CAKE if is_pl else TEX_GIFT_BERRY
	b_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	b_ico.custom_minimum_size = Vector2(20, 20)
	b_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	b_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	b_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bonus_row.add_child(b_ico)

	var callout_text: String = (
		"На площади ждёт именинный торт, поздравления и открытки!"
		if is_pl
		else "×2 ♥ за подарок в этот день + ответный сувенир!"
	)
	var bonus_lbl := PopuhovoTheme.make_label(callout_text, 12, Color("#8c3e16"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	bonus_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bonus_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bonus_row.add_child(bonus_lbl)


func _populate_ordinary_day_detail() -> void:
	var smeta: Dictionary = SEASON_META.get(_selected_season, {}) as Dictionary
	var cozy_note: String = str(smeta.get("cozy_note", "Спокойный, уютный день в деревне Попухово."))

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	_detail_vbox.add_child(top)

	var ico_wrap := PanelContainer.new()
	ico_wrap.custom_minimum_size = Vector2(52, 52)
	ico_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var iw_sb := StyleBoxFlat.new()
	iw_sb.bg_color = smeta.get("soft_bg", Color(0.96, 0.94, 0.88, 1.0)) as Color if smeta.get("soft_bg", null) is Color else Color(0.96, 0.94, 0.88, 1.0)
	iw_sb.border_color = Color("#c8a268")
	iw_sb.set_border_width_all(2)
	iw_sb.set_corner_radius_all(10)
	iw_sb.content_margin_left = 10
	iw_sb.content_margin_right = 10
	iw_sb.content_margin_top = 10
	iw_sb.content_margin_bottom = 10
	ico_wrap.add_theme_stylebox_override("panel", iw_sb)
	top.add_child(ico_wrap)

	var s_ico := TextureRect.new()
	s_ico.texture = _get_season_texture(_selected_season)
	s_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	s_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico_wrap.add_child(s_ico)

	var t_col := VBoxContainer.new()
	t_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t_col.add_theme_constant_override("separation", 2)
	top.add_child(t_col)

	var c_title := PopuhovoTheme.make_label("Уютный день в Попухово", 16, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	t_col.add_child(c_title)
	var c_sub := PopuhovoTheme.make_label("Время для прогулок, чаепитий и подарков", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	t_col.add_child(c_sub)

	var note_lbl := PopuhovoTheme.make_label(cozy_note, 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT)
	note_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note_lbl.add_theme_constant_override("line_spacing", 3)
	_detail_vbox.add_child(note_lbl)

	# Upcoming Highlight Hint
	var nxt: Dictionary = DataRegistry.get_next_calendar_highlight(_selected_season, _selected_day)
	if not nxt.is_empty():
		var kind: String = str(nxt.get("kind", ""))
		var days_away: int = int(nxt.get("days_away", 1))
		var ndata_raw: Variant = nxt.get("data", {})
		var ndata: Dictionary = ndata_raw as Dictionary if typeof(ndata_raw) == TYPE_DICTIONARY else {}
		if not ndata.is_empty():
			var n_season: String = str(ndata.get("season", _selected_season))
			var n_day: int = int(ndata.get("day", 1))
			var n_title: String = str(ndata.get("title", "Ближайшее событие"))

			var hi_card := PanelContainer.new()
			hi_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var hc_sb := StyleBoxFlat.new()
			hc_sb.bg_color = Color(0.975, 0.940, 0.858, 0.96)
			hc_sb.border_color = Color("#cfa258")
			hc_sb.set_border_width_all(1)
			hc_sb.set_corner_radius_all(8)
			hc_sb.content_margin_left = 10
			hc_sb.content_margin_right = 10
			hc_sb.content_margin_top = 8
			hc_sb.content_margin_bottom = 8
			hi_card.add_theme_stylebox_override("panel", hc_sb)
			_detail_vbox.add_child(hi_card)

			var hc_col := VBoxContainer.new()
			hc_col.add_theme_constant_override("separation", 6)
			hi_card.add_child(hc_col)

			var k_lbl := PopuhovoTheme.make_label(
				"★ Ближайшее событие · через %d дн." % days_away,
				12,
				Color("#8e5814"),
				HORIZONTAL_ALIGNMENT_LEFT,
				false,
				true
			)
			hc_col.add_child(k_lbl)

			var h_row := HBoxContainer.new()
			h_row.add_theme_constant_override("separation", 8)
			h_row.alignment = BoxContainer.ALIGNMENT_CENTER
			hc_col.add_child(h_row)

			var h_ico := TextureRect.new()
			h_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			h_ico.custom_minimum_size = Vector2(32, 32)
			h_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			h_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			h_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			if kind == "festival":
				var ip: String = str(ndata.get("icon", ""))
				if not ip.is_empty() and ResourceLoader.exists(ip):
					h_ico.texture = load(ip) as Texture2D
			else:
				var bsid: String = str(ndata.get("species_id", "player_baby"))
				var is_pl: bool = bool(ndata.get("is_player_birthday", false))
				var pp: String = PopuhovoTheme.get_portrait_path(bsid, "crown_gold" if is_pl else "")
				if ResourceLoader.exists(pp):
					h_ico.texture = load(pp) as Texture2D
			h_row.add_child(h_ico)

			var h_info := VBoxContainer.new()
			h_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h_info.add_theme_constant_override("separation", 2)
			h_row.add_child(h_info)

			var h_name := PopuhovoTheme.make_label(n_title, 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
			h_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			h_info.add_child(h_name)

			var h_date := PopuhovoTheme.make_label(
				"%s · День %d" % [TimeSystem.get_season_title(n_season), n_day],
				12,
				PopuhovoTheme.INK_MUTED,
				HORIZONTAL_ALIGNMENT_LEFT
			)
			h_info.add_child(h_date)

			var preview_btn := _make_compact_button("Показать →", 12, Vector2(96, 30), 10)
			preview_btn.pressed.connect(func() -> void:
				_selected_season = n_season
				_selected_day = n_day
				_refresh_calendar_tab()
			)
			hc_col.add_child(preview_btn)


func _on_jump_to_selected_day() -> void:
	if _selected_season == TimeSystem.season_id and _selected_day == TimeSystem.day_of_season:
		return
	TimeSystem.set_calendar_date(_selected_season, _selected_day)
	AudioSystem.play_celebrate_chord()
	_refresh_header()
	_refresh_calendar_tab()


# ==============================================================================
# TAB 1: GIFT-WRAPPING WORKSHOP REFRESH
# ==============================================================================

func _refresh_gift_workshop() -> void:
	_refresh_wrap_styles()
	_refresh_inventory_grid()
	_refresh_wrap_button()
	_refresh_wrapped_shelf()
	call_deferred("_sync_all_scroll_navs")


func _refresh_wrap_styles() -> void:
	if _wrap_styles_grid == null:
		return
	for ch in _wrap_styles_grid.get_children():
		ch.queue_free()

	var styles: Array[Dictionary] = DataRegistry.gift_wrap_styles
	if not styles.is_empty():
		var found: bool = false
		for ws: Dictionary in styles:
			if str(ws.get("id", "")) == _selected_wrap_style:
				found = true
				break
		if not found:
			_selected_wrap_style = str(styles[0].get("id", "wrap_berry_bow"))

	for ws: Dictionary in styles:
		var wid: String = str(ws.get("id", ""))
		var wname: String = str(ws.get("name", wid))
		var wdesc: String = str(ws.get("desc", ""))
		var is_active: bool = (wid == _selected_wrap_style)
		var accent_col := Color(str(ws.get("color", "#e8b644")))

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(0, 68)
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(1.0, 0.958, 0.835, 1.0) if is_active else Color(0.985, 0.958, 0.902, 0.96)
		sb.border_color = Color("#e09914") if is_active else accent_col.lerp(Color("#b59872"), 0.40)
		sb.set_border_width_all(3 if is_active else 2)
		sb.set_corner_radius_all(8)
		sb.content_margin_left = 8
		sb.content_margin_right = 8
		sb.content_margin_top = 6
		sb.content_margin_bottom = 6
		card.add_theme_stylebox_override("panel", sb)

		card.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton:
				var mb := ev as InputEventMouseButton
				if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
					AudioSystem.play_ui_click()
					_selected_wrap_style = wid
					_refresh_wrap_styles()
					_refresh_wrap_button()
					card.accept_event()
		)
		_wrap_styles_grid.add_child(card)

		var row := HBoxContainer.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_theme_constant_override("separation", 8)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		card.add_child(row)

		var ico_box := PanelContainer.new()
		ico_box.custom_minimum_size = Vector2(40, 40)
		ico_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ico_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ib_sb := StyleBoxFlat.new()
		ib_sb.bg_color = accent_col.lerp(Color(1.0, 0.98, 0.93, 1.0), 0.72)
		ib_sb.border_color = accent_col
		ib_sb.set_border_width_all(1)
		ib_sb.set_corner_radius_all(7)
		ib_sb.content_margin_left = 4
		ib_sb.content_margin_right = 4
		ib_sb.content_margin_top = 4
		ib_sb.content_margin_bottom = 4
		ico_box.add_theme_stylebox_override("panel", ib_sb)
		row.add_child(ico_box)

		var ico := TextureRect.new()
		ico.texture = _get_wrap_texture(wid)
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.custom_minimum_size = Vector2(32, 32)
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ico_box.add_child(ico)

		var t_col := VBoxContainer.new()
		t_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t_col.add_theme_constant_override("separation", 2)
		row.add_child(t_col)

		var title_txt: String = ("★ %s" % wname) if is_active else wname
		var n_lbl := PopuhovoTheme.make_label(title_txt, 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		n_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		n_lbl.clip_text = true
		n_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		t_col.add_child(n_lbl)

		var d_lbl := PopuhovoTheme.make_label(wdesc, 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
		d_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t_col.add_child(d_lbl)


func _refresh_inventory_grid() -> void:
	if _inv_grid == null:
		return
	for ch in _inv_grid.get_children():
		ch.queue_free()

	var entries: Array[Dictionary] = []
	var total_units: int = 0
	for k in FluffSystem.inventory.keys():
		var iid: String = str(k)
		var cnt: int = int(FluffSystem.inventory.get(k, 0))
		if cnt > 0 and not iid.is_empty():
			total_units += cnt
			entries.append({"id": iid, "count": cnt, "name": _get_item_name(iid)})

	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a.get("name", "")) < str(b.get("name", ""))
	)

	if _inv_count_lbl != null:
		_inv_count_lbl.text = "%d вид. (%d шт.)" % [entries.size(), total_units]

	# Maintain selection if still in inventory, else auto-pick first item
	var sel_valid: bool = false
	for e: Dictionary in entries:
		if str(e.get("id", "")) == _selected_item_id:
			sel_valid = true
			break
	if not sel_valid:
		_selected_item_id = str(entries[0].get("id", "")) if not entries.is_empty() else ""

	if _inv_empty_lbl != null:
		_inv_empty_lbl.visible = entries.is_empty()
	if _inv_scroll != null:
		_inv_scroll.visible = not entries.is_empty()

	for e: Dictionary in entries:
		var iid: String = str(e.get("id", ""))
		var cnt: int = int(e.get("count", 0))
		var iname: String = str(e.get("name", iid))
		var is_sel: bool = (iid == _selected_item_id)

		var tile := PanelContainer.new()
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile.custom_minimum_size = Vector2(0, 52)
		tile.mouse_filter = Control.MOUSE_FILTER_PASS
		tile.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tile.tooltip_text = "%s (×%d)" % [iname, cnt]

		var t_sb := StyleBoxFlat.new()
		t_sb.bg_color = Color(1.0, 0.952, 0.815, 1.0) if is_sel else Color(0.992, 0.970, 0.920, 0.98)
		t_sb.border_color = Color("#e09914") if is_sel else Color("#c9ae84")
		t_sb.set_border_width_all(3 if is_sel else 1)
		t_sb.set_corner_radius_all(7)
		t_sb.content_margin_left = 6
		t_sb.content_margin_right = 6
		t_sb.content_margin_top = 5
		t_sb.content_margin_bottom = 5
		tile.add_theme_stylebox_override("panel", t_sb)

		tile.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton:
				var mb := ev as InputEventMouseButton
				if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
					AudioSystem.play_ui_click()
					_selected_item_id = iid
					_refresh_inventory_grid()
					_refresh_wrap_button()
					tile.accept_event()
		)
		_inv_grid.add_child(tile)

		var row := HBoxContainer.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_theme_constant_override("separation", 6)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		tile.add_child(row)

		var ico := TextureRect.new()
		ico.texture = _get_item_icon(iid)
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.custom_minimum_size = Vector2(28, 28)
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(ico)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info.add_theme_constant_override("separation", 1)
		row.add_child(info)

		var n_lbl := PopuhovoTheme.make_label(iname, 12, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		n_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		n_lbl.clip_text = true
		n_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		info.add_child(n_lbl)

		var c_lbl := PopuhovoTheme.make_label("×%d" % cnt, 11, Color("#9a5e14") if is_sel else PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		c_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info.add_child(c_lbl)

	PopuhovoTheme.set_scroll_children_pass(_inv_grid)
	call_deferred("_sync_all_scroll_navs")


func _refresh_wrap_button() -> void:
	if _wrap_btn == null:
		return
	var is_full: bool = FluffSystem.wrapped_gifts.size() >= 30
	var has_item: bool = (not _selected_item_id.is_empty()) and int(FluffSystem.inventory.get(_selected_item_id, 0)) > 0
	_wrap_btn.disabled = (not has_item) or is_full
	var btn_text: String = "Упаковать выбранное (+1 ♥)"
	if is_full:
		btn_text = "Полка заполнена (30 / 30)"
	elif has_item:
		btn_text = "Упаковать: %s (+1 ♥)" % _get_item_name(_selected_item_id)
	_set_icon_text_button(_wrap_btn, btn_text, _get_wrap_texture(_selected_wrap_style))


func _on_wrap_selected_pressed() -> void:
	if _selected_item_id.is_empty():
		return
	var res: Dictionary = FluffSystem.wrap_item_as_gift(_selected_item_id, _selected_wrap_style)
	if bool(res.get("ok", false)):
		AudioSystem.play_celebrate_chord()
		_refresh_gift_workshop()


func _refresh_wrapped_shelf() -> void:
	if _shelf_vbox == null:
		return
	for ch in _shelf_vbox.get_children():
		ch.queue_free()

	var gifts: Array[Dictionary] = FluffSystem.wrapped_gifts
	if _shelf_title_lbl != null:
		_shelf_title_lbl.text = "Готовые подарки (%d / 30)" % gifts.size()

	if gifts.is_empty():
		var emp_center := CenterContainer.new()
		emp_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		emp_center.custom_minimum_size = Vector2(0, 260)
		_shelf_vbox.add_child(emp_center)

		var emp_col := VBoxContainer.new()
		emp_col.alignment = BoxContainer.ALIGNMENT_CENTER
		emp_col.add_theme_constant_override("separation", 8)
		emp_center.add_child(emp_col)

		var ico_c := CenterContainer.new()
		emp_col.add_child(ico_c)
		var emp_ico := TextureRect.new()
		emp_ico.texture = TEX_GIFT_GOLD
		emp_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		emp_ico.custom_minimum_size = Vector2(44, 44)
		emp_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		emp_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		emp_ico.modulate = Color(1.0, 1.0, 1.0, 0.55)
		ico_c.add_child(emp_ico)

		var emp_lbl := PopuhovoTheme.make_label(
			"Полка подарков пока пуста.\nВыбери стиль и предмет слева, чтобы создать праздничный свёрток!",
			13,
			PopuhovoTheme.INK_MUTED,
			HORIZONTAL_ALIGNMENT_CENTER
		)
		emp_lbl.custom_minimum_size = Vector2(280, 0)
		emp_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		emp_col.add_child(emp_lbl)
		call_deferred("_sync_all_scroll_navs")
		return

	for g: Dictionary in gifts:
		var uid: String = str(g.get("uid", ""))
		var iid: String = str(g.get("item_id", ""))
		var wstyle: String = str(g.get("wrap_style", "wrap_berry_bow"))
		var ws_def: Dictionary = DataRegistry.get_wrap_style(wstyle)
		var ws_name: String = str(ws_def.get("name", "Праздничная упаковка"))
		var accent_col := Color(str(ws_def.get("color", "#e8b644")))

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var c_sb := StyleBoxFlat.new()
		c_sb.bg_color = accent_col.lerp(Color(1.0, 0.982, 0.942, 1.0), 0.86)
		c_sb.border_color = accent_col.lerp(Color("#b59062"), 0.35)
		c_sb.set_border_width_all(2)
		c_sb.set_corner_radius_all(8)
		c_sb.content_margin_left = 8
		c_sb.content_margin_right = 8
		c_sb.content_margin_top = 6
		c_sb.content_margin_bottom = 6
		card.add_theme_stylebox_override("panel", c_sb)
		_shelf_vbox.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		card.add_child(row)

		# Composite Icon: Wrapped Gift Box + Tiny Inner Item Badge
		var comp := Control.new()
		comp.custom_minimum_size = Vector2(44, 42)
		comp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		comp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(comp)

		var box_ico := TextureRect.new()
		box_ico.texture = _get_wrap_texture(wstyle)
		box_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		box_ico.position = Vector2(0, 3)
		box_ico.size = Vector2(36, 36)
		box_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		box_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		box_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		comp.add_child(box_ico)

		var inner_badge := PanelContainer.new()
		inner_badge.position = Vector2(22, 20)
		inner_badge.size = Vector2(22, 22)
		inner_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ib_sb := StyleBoxFlat.new()
		ib_sb.bg_color = Color(1.0, 0.98, 0.92, 0.98)
		ib_sb.border_color = Color("#b88a48")
		ib_sb.set_border_width_all(1)
		ib_sb.set_corner_radius_all(5)
		ib_sb.content_margin_left = 2
		ib_sb.content_margin_right = 2
		ib_sb.content_margin_top = 2
		ib_sb.content_margin_bottom = 2
		inner_badge.add_theme_stylebox_override("panel", ib_sb)
		comp.add_child(inner_badge)

		var inner_ico := TextureRect.new()
		inner_ico.texture = _get_item_icon(iid)
		inner_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		inner_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		inner_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		inner_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner_badge.add_child(inner_ico)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		info.add_theme_constant_override("separation", 2)
		row.add_child(info)

		var item_lbl := PopuhovoTheme.make_label(_get_item_name(iid), 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		item_lbl.clip_text = true
		item_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		info.add_child(item_lbl)

		var style_lbl := PopuhovoTheme.make_label("%s · +1 ♥" % ws_name, 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
		style_lbl.clip_text = true
		style_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		info.add_child(style_lbl)

		var unwrap_btn := _make_compact_button("Развернуть", 12, Vector2(92, 32), 8)
		unwrap_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		unwrap_btn.pressed.connect(func() -> void:
			if FluffSystem.unwrap_gift(uid):
				_refresh_gift_workshop()
		)
		row.add_child(unwrap_btn)

	PopuhovoTheme.set_scroll_children_pass(_shelf_vbox)
	call_deferred("_sync_all_scroll_navs")


# ==============================================================================
# HELPERS & WIDGET FACTORIES
# ==============================================================================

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


func _sync_all_scroll_navs() -> void:
	_sync_scroll_nav(_inv_scroll, _inv_up_btn, _inv_down_btn, _inv_page_lbl)
	_sync_scroll_nav(_shelf_scroll, _shelf_up_btn, _shelf_down_btn, _shelf_page_lbl)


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


func _make_season_button(sid: String) -> Button:
	var btn := Button.new()
	btn.text = ""
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(0, 40)
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(center)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(row)

	var ico := TextureRect.new()
	ico.texture = _get_season_texture(sid)
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.custom_minimum_size = Vector2(20, 20)
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(ico)

	var lbl := PopuhovoTheme.make_label(
		TimeSystem.get_season_title(sid),
		14,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(lbl)

	var star := PopuhovoTheme.make_label("★", 12, Color("#c98212"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	star.mouse_filter = Control.MOUSE_FILTER_IGNORE
	star.visible = (sid == TimeSystem.season_id)
	row.add_child(star)

	btn.set_meta("now_star", star)
	return btn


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
	btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_button_style("ui_btn_compact_normal.png", pad_x, 6, true))
	btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_button_style("ui_btn_compact_hover.png", pad_x, 6, true))
	var p_sb := PopuhovoTheme.make_button_style("ui_btn_compact_pressed.png", pad_x, 6, true)
	p_sb.content_margin_top += 1
	p_sb.content_margin_bottom = maxf(5.0, p_sb.content_margin_bottom - 1.0)
	btn.add_theme_stylebox_override("pressed", p_sb)
	btn.add_theme_stylebox_override("disabled", PopuhovoTheme.make_button_style("ui_btn_compact_disabled.png", pad_x, 6, true))
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())
	return btn


func _make_icon_text_button(
	label_text: String,
	icon_tex: Texture2D,
	font_size: int = 14,
	min_size: Vector2 = Vector2(140, 38),
	golden: bool = false
) -> Button:
	var btn := Button.new()
	btn.text = ""
	btn.custom_minimum_size = min_size
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())

	if golden:
		var g_n := StyleBoxFlat.new()
		g_n.bg_color = Color("#f6cd62")
		g_n.border_color = Color("#b37414")
		g_n.set_border_width_all(2)
		g_n.border_width_bottom = 3
		g_n.set_corner_radius_all(8)
		var g_h := g_n.duplicate() as StyleBoxFlat
		g_h.bg_color = Color("#fce084")
		g_h.border_color = Color("#c88416")
		var g_p := g_n.duplicate() as StyleBoxFlat
		g_p.bg_color = Color("#e8ba4c")
		g_p.border_width_bottom = 2
		var g_d := g_n.duplicate() as StyleBoxFlat
		g_d.bg_color = Color(0.89, 0.85, 0.78, 0.90)
		g_d.border_color = Color("#b4a38a")
		g_d.border_width_bottom = 2
		btn.add_theme_stylebox_override("normal", g_n)
		btn.add_theme_stylebox_override("hover", g_h)
		btn.add_theme_stylebox_override("pressed", g_p)
		btn.add_theme_stylebox_override("disabled", g_d)
	else:
		btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_button_style("ui_btn_compact_normal.png", 10, 6, true))
		btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_button_style("ui_btn_compact_hover.png", 10, 6, true))
		btn.add_theme_stylebox_override("pressed", PopuhovoTheme.make_button_style("ui_btn_compact_pressed.png", 10, 6, true))
		btn.add_theme_stylebox_override("disabled", PopuhovoTheme.make_button_style("ui_btn_compact_disabled.png", 10, 6, true))

	var mc := MarginContainer.new()
	mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mc.add_theme_constant_override("margin_left", 10)
	mc.add_theme_constant_override("margin_right", 10)
	mc.add_theme_constant_override("margin_top", 3)
	mc.add_theme_constant_override("margin_bottom", 3)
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
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(lbl)

	btn.set_meta("it_icon", ico)
	btn.set_meta("it_label", lbl)
	return btn


func _set_icon_text_button(btn: Button, label_text: String, icon_tex: Texture2D) -> void:
	if btn == null:
		return
	if btn.has_meta("it_label"):
		var lbl := btn.get_meta("it_label") as Label
		if lbl != null:
			lbl.text = label_text
			lbl.add_theme_color_override("font_color", Color(0.42, 0.34, 0.26, 0.85) if btn.disabled else PopuhovoTheme.INK_DARK)
	if btn.has_meta("it_icon"):
		var ico := btn.get_meta("it_icon") as TextureRect
		if ico != null:
			ico.texture = icon_tex
			ico.visible = (icon_tex != null)


func _style_mode_tab_button(btn: Button, active: bool) -> void:
	if btn == null:
		return
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#f7d46c") if active else Color(0.955, 0.915, 0.835, 0.94)
	sb.border_color = Color("#c88414") if active else Color("#b89a70")
	sb.set_border_width_all(2)
	sb.border_width_bottom = 3 if active else 2
	sb.set_corner_radius_all(8)
	var h_sb := sb.duplicate() as StyleBoxFlat
	h_sb.bg_color = sb.bg_color.lightened(0.05)
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", h_sb)
	btn.add_theme_stylebox_override("pressed", sb)
	btn.modulate = Color.WHITE if active else Color(0.94, 0.91, 0.86, 0.96)


func _make_badge_pill(text: String, bg: Color, border: Color, text_col: Color, font_size: int = 11) -> PanelContainer:
	var pill := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	pill.add_theme_stylebox_override("panel", sb)

	var lbl := PopuhovoTheme.make_label(text, font_size, text_col, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_child(lbl)
	return pill


func _get_season_texture(sid: String) -> Texture2D:
	match sid:
		"spring":
			return TEX_SEASON_SPRING
		"summer":
			return TEX_SEASON_SUMMER
		"autumn":
			return TEX_SEASON_AUTUMN
		"winter":
			return TEX_SEASON_WINTER
	return TEX_SEASON_SUMMER


func _get_wrap_texture(wrap_style: String) -> Texture2D:
	match wrap_style:
		"wrap_berry_bow":
			return TEX_GIFT_BERRY
		"wrap_moss_ribbon":
			return TEX_GIFT_MOSS
		"wrap_frost_silk":
			return TEX_GIFT_FROST
		"wrap_royal_gold":
			return TEX_GIFT_GOLD
	return TEX_GIFT_BERRY


func _get_short_villager_name(species_id: String) -> String:
	if SHORT_VILLAGER_NAMES.has(species_id):
		return str(SHORT_VILLAGER_NAMES[species_id])
	var pdef: Dictionary = DataRegistry.get_popushok(species_id)
	var nkey: String = str(pdef.get("name_key", species_id))
	return DataRegistry.loc(nkey)


func _get_item_name(item_id: String) -> String:
	var idef: Dictionary = DataRegistry.get_item(item_id)
	if not idef.is_empty():
		var nkey: String = str(idef.get("name_key", ""))
		if not nkey.is_empty():
			var loc_val: String = DataRegistry.loc(nkey)
			if not loc_val.is_empty() and loc_val != nkey:
				return loc_val
	if FALLBACK_ITEM_NAMES.has(item_id):
		return str(FALLBACK_ITEM_NAMES[item_id])
	return item_id


func _get_item_icon(item_id: String) -> Texture2D:
	var idef: Dictionary = DataRegistry.get_item(item_id)
	var ipath: String = str(idef.get("icon", ""))
	if ipath.is_empty():
		ipath = "res://assets/original/icons/%s.png" % item_id
	if not ipath.is_empty() and ResourceLoader.exists(ipath):
		return load(ipath) as Texture2D
	return TEX_GIFT_GOLD
