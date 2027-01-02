class_name CalendarModal
extends Control

## 4-Season Fairytale Storybook Almanac & Gift-Wrapping Workshop ([K]).
## Handcrafted 16-bit carved wood, birch-scroll, and watercolor/pixel-art modal with:
## - Tab 0: 4-Season 12-day Calendar Grid (panoramic seasonal banner, ornate 9-slice day cards,
##          festivals, villager & player birthdays, sandbox day jump)
## - Tab 1: Gift-Wrapping Workshop (4 carved wrap style cards, 2-column readable basket picker
##          with flush wooden scrollbar, ready gifts shelf)

const TAB_CALENDAR := 0
const TAB_GIFT_WRAP := 1
const PANEL_SIZE := Vector2(980.0, 612.0)
const CAL_CARDS_DIR := "res://assets/original/ui/cal_cards/"

# Season & Gift Icons
const TEX_SEASON_SPRING: Texture2D = preload("res://assets/original/ui/icon_season_spring.png")
const TEX_SEASON_SUMMER: Texture2D = preload("res://assets/original/ui/icon_season_summer.png")
const TEX_SEASON_AUTUMN: Texture2D = preload("res://assets/original/ui/icon_season_autumn.png")
const TEX_SEASON_WINTER: Texture2D = preload("res://assets/original/ui/icon_season_winter.png")

const TEX_GIFT_BERRY: Texture2D = preload("res://assets/original/icons/gift_box_berry.png")
const TEX_GIFT_MOSS: Texture2D = preload("res://assets/original/icons/gift_box_moss.png")
const TEX_GIFT_FROST: Texture2D = preload("res://assets/original/icons/gift_box_frost.png")
const TEX_GIFT_GOLD: Texture2D = preload("res://assets/original/icons/gift_box_gold.png")
const TEX_BIRTHDAY_CAKE: Texture2D = preload("res://assets/original/icons/birthday_cake.png")

# 4 Seasonal Panoramic Illustrated Banners (480x136 RGB)
const TEX_BANNER_SPRING: Texture2D = preload("res://assets/original/ui/cal_banner_spring.png")
const TEX_BANNER_SUMMER: Texture2D = preload("res://assets/original/ui/cal_banner_summer.png")
const TEX_BANNER_AUTUMN: Texture2D = preload("res://assets/original/ui/cal_banner_autumn.png")
const TEX_BANNER_WINTER: Texture2D = preload("res://assets/original/ui/cal_banner_winter.png")

# 4 Ornate 9-Slice Calendar Day Card Frames (96x96 RGBA)
const TEX_CELL_NORMAL: Texture2D = preload("res://assets/original/ui/cal_cell_normal.png")
const TEX_CELL_FESTIVAL: Texture2D = preload("res://assets/original/ui/cal_cell_festival.png")
const TEX_CELL_BIRTHDAY: Texture2D = preload("res://assets/original/ui/cal_cell_birthday.png")
const TEX_CELL_TODAY: Texture2D = preload("res://assets/original/ui/cal_cell_today.png")

# Native Popuhovo Carved Wood & Birch-Scroll UI Textures
const TEX_DARKPILL_NORMAL: Texture2D = preload("res://assets/original/ui/ui_hud_darkpill_normal.png")
const TEX_DARKPILL_HOVER: Texture2D = preload("res://assets/original/ui/ui_hud_darkpill_hover.png")
const TEX_DARKPILL_PRESSED: Texture2D = preload("res://assets/original/ui/ui_hud_darkpill_pressed.png")

const TEX_PILL_NORMAL: Texture2D = preload("res://assets/original/ui/ui_hud_pill_normal.png")
const TEX_PILL_HOVER: Texture2D = preload("res://assets/original/ui/ui_hud_pill_hover.png")
const TEX_PILL_PRESSED: Texture2D = preload("res://assets/original/ui/ui_hud_pill_pressed.png")

const TEX_BTN_NORMAL: Texture2D = preload("res://assets/original/ui/ui_btn_normal.png")
const TEX_BTN_HOVER: Texture2D = preload("res://assets/original/ui/ui_btn_hover.png")
const TEX_BTN_PRESSED: Texture2D = preload("res://assets/original/ui/ui_btn_pressed.png")
const TEX_BTN_DISABLED: Texture2D = preload("res://assets/original/ui/ui_btn_disabled.png")

const TEX_BTN_COMPACT_NORMAL: Texture2D = preload("res://assets/original/ui/ui_btn_compact_normal.png")
const TEX_BTN_COMPACT_HOVER: Texture2D = preload("res://assets/original/ui/ui_btn_compact_hover.png")
const TEX_BTN_COMPACT_PRESSED: Texture2D = preload("res://assets/original/ui/ui_btn_compact_pressed.png")
const TEX_BTN_COMPACT_DISABLED: Texture2D = preload("res://assets/original/ui/ui_btn_compact_disabled.png")

const TEX_PORTRAIT_WREATH: Texture2D = preload("res://assets/original/ui/ui_portrait_wreath.png")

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
		"cozy_note": "Весной под Тёплым куполом распускаются первоцветы, тает звонкий ручеёк, а попушочки готовят веночки и румяные блинчики к праздникам.",
	},
	"summer": {
		"accent": Color("#c98820"),
		"cozy_note": "Тёплый летний день в Попухово! В ягодниках зреет сладкая клубника и черника, а вечером над площадью танцуют золотые светлячки.",
	},
	"autumn": {
		"accent": Color("#b85d22"),
		"cozy_note": "Золотая осень укрывает тропинки тёплым листом. Из пекарни тянет ароматом ягодных пирогов, пряного мёда и сладкой тыквы!",
	},
	"winter": {
		"accent": Color("#427eb5"),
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

const SHORT_FESTIVAL_CELL_NAMES: Dictionary = {
	"fluff_contest": "Конкурс талантов",
	"strawberry_fire_days": "Попушинки и огонь",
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

class SeasonBannerCanvas extends Control:
	var texture: Texture2D:
		set(value):
			texture = value
			queue_redraw()
	var y_bias: float = 0.62:
		set(value):
			y_bias = clampf(value, 0.0, 1.0)
			queue_redraw()

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		if texture == null or size.x <= 1.0 or size.y <= 1.0:
			return
		var tex_sz: Vector2 = texture.get_size()
		if tex_sz.x <= 0.0 or tex_sz.y <= 0.0:
			return
		var sc: float = maxf(size.x / tex_sz.x, size.y / tex_sz.y)
		var src_w: float = minf(tex_sz.x, size.x / sc)
		var src_h: float = minf(tex_sz.y, size.y / sc)
		var src_x: float = maxf(0.0, (tex_sz.x - src_w) * 0.5)
		var src_y: float = maxf(0.0, (tex_sz.y - src_h) * y_bias)
		draw_texture_rect_region(texture, Rect2(Vector2.ZERO, size), Rect2(src_x, src_y, src_w, src_h))


# Tab 0: Calendar state & controls
var _selected_season: String = "summer"
var _selected_day: int = 1
var _season_btns: Dictionary = {}  # season_id -> Button
var _season_banner_tex: SeasonBannerCanvas
var _season_summary_lbl: Label
var _calendar_grid: GridContainer
var _detail_card: PanelContainer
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

# Safe Texture & Tight-Cropped Portrait Caches (works before & after Godot --import)
var _tex_cache: Dictionary = {}  # res_path -> Texture2D
var _tight_portrait_cache: Dictionary = {}  # res_path -> Texture2D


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
	EventBus.calendar_event_changed.connect(_on_calendar_event_changed)
	EventBus.gift_wrapped.connect(_on_gift_wrapped_changed)
	EventBus.birthday_celebrated.connect(_on_birthday_celebrated_changed)
	EventBus.item_collected.connect(_on_item_collected_changed)
	EventBus.item_crafted.connect(_on_item_crafted_changed)
	EventBus.return_to_title_requested.connect(close_modal)
	EventBus.game_loaded.connect(_on_game_state_reset)
	EventBus.new_game_started.connect(_on_game_state_reset)

	get_viewport().size_changed.connect(_sync_layout)
	resized.connect(_sync_layout)
	call_deferred("_sync_layout")


func _on_calendar_state_changed(_day: int, _season: String, _total: int, _year: int) -> void:
	if visible:
		_refresh_header()
		_refresh_calendar_tab()


func _on_calendar_event_changed(_eid: String) -> void:
	if visible:
		_refresh_all()


func _on_gift_wrapped_changed(_entry: Dictionary) -> void:
	if visible:
		_refresh_header()
		_refresh_gift_workshop()


func _on_birthday_celebrated_changed(_sid: String, _is_pl: bool) -> void:
	if visible:
		_refresh_calendar_tab()


func _on_item_collected_changed(_iid: String, _amt: int) -> void:
	if visible and _active_tab == TAB_GIFT_WRAP:
		_refresh_inventory_grid()
		_refresh_wrap_button()


func _on_item_crafted_changed(_r: String, _i: String, _a: int, _f: bool) -> void:
	if visible and _active_tab == TAB_GIFT_WRAP:
		_refresh_inventory_grid()
		_refresh_wrap_button()


func _on_game_state_reset() -> void:
	_selected_season = TimeSystem.season_id
	_selected_day = TimeSystem.day_of_season
	if visible:
		_refresh_all()


func _on_inv_scroll_val_changed(_v: float) -> void:
	if is_instance_valid(_inv_scroll):
		_sync_scroll_nav(_inv_scroll, _inv_up_btn, _inv_down_btn, _inv_page_lbl)


func _on_inv_scroll_changed() -> void:
	if is_instance_valid(_inv_scroll):
		_sync_scroll_nav(_inv_scroll, _inv_up_btn, _inv_down_btn, _inv_page_lbl)


func _on_shelf_scroll_val_changed(_v: float) -> void:
	if is_instance_valid(_shelf_scroll):
		_sync_scroll_nav(_shelf_scroll, _shelf_up_btn, _shelf_down_btn, _shelf_page_lbl)


func _on_shelf_scroll_changed() -> void:
	if is_instance_valid(_shelf_scroll):
		_sync_scroll_nav(_shelf_scroll, _shelf_up_btn, _shelf_down_btn, _shelf_page_lbl)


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
	scrim.color = Color(0.06, 0.04, 0.05, 0.60)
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
	root_vbox.add_theme_constant_override("separation", 8)
	_book.add_child(root_vbox)

	# ── Header Row (Carved Oak Date Badge + Birch-Scroll Mode Tabs) ──
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 7)
	hdr.alignment = BoxContainer.ALIGNMENT_CENTER
	root_vbox.add_child(hdr)

	_title_lbl = PopuhovoTheme.make_label(
		"Календарь Попухово · Год 1",
		19,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	_title_lbl.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.85, 0.60))
	_title_lbl.add_theme_constant_override("outline_size", 1)
	_title_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(_title_lbl)

	# Live Date Dark-Oak Badge
	var date_pill := PanelContainer.new()
	date_pill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	date_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	date_pill.add_theme_stylebox_override("panel", _make_darkpill_style("normal", 10, 5))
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
		PopuhovoTheme.GOLD_ACCENT,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_today_date_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.90))
	_today_date_lbl.add_theme_constant_override("outline_size", 1)
	_today_date_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dp_row.add_child(_today_date_lbl)

	var hdr_sp := Control.new()
	hdr_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(hdr_sp)

	var tab_cal_btn := _make_carved_icon_button("Календарь праздников", TEX_SEASON_SPRING, 13, Vector2(190, 38), true, false)
	tab_cal_btn.pressed.connect(func() -> void: switch_tab(TAB_CALENDAR))
	hdr.add_child(tab_cal_btn)
	_tab_buttons.append(tab_cal_btn)

	var tab_wrap_btn := _make_carved_icon_button("Упаковка подарков", TEX_GIFT_BERRY, 13, Vector2(172, 38), true, false)
	tab_wrap_btn.pressed.connect(func() -> void: switch_tab(TAB_GIFT_WRAP))
	hdr.add_child(tab_wrap_btn)
	_tab_buttons.append(tab_wrap_btn)

	var close_btn := _make_compact_button("✕ [Esc / K]", 13, Vector2(104, 38), 12)
	close_btn.pressed.connect(close_modal)
	hdr.add_child(close_btn)

	# Carved Wood & Gold Divider
	var hdr_div := ColorRect.new()
	hdr_div.custom_minimum_size = Vector2(0, 2)
	hdr_div.color = Color(0.58, 0.40, 0.20, 0.52)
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

	# ── Left Side (~59%, ~530px): Season Switcher + Panoramic Banner + 4x3 Ornate Grid ──
	var left_col := VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_col.size_flags_stretch_ratio = 59.0
	left_col.add_theme_constant_override("separation", 5)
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

	# Lush Seasonal Panoramic Banner framed in dark oak + gold trim
	var banner_outer := PanelContainer.new()
	banner_outer.custom_minimum_size = Vector2(0, 118)
	banner_outer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var bo_sb := StyleBoxFlat.new()
	bo_sb.bg_color = Color("#4a2c16")
	bo_sb.border_color = Color("#2e180a")
	bo_sb.set_border_width_all(2)
	bo_sb.set_corner_radius_all(6)
	bo_sb.content_margin_left = 3
	bo_sb.content_margin_right = 3
	bo_sb.content_margin_top = 3
	bo_sb.content_margin_bottom = 3
	banner_outer.add_theme_stylebox_override("panel", bo_sb)
	left_col.add_child(banner_outer)

	var banner_gold := PanelContainer.new()
	banner_gold.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	banner_gold.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var bg_sb := StyleBoxFlat.new()
	bg_sb.bg_color = Color("#2a160a")
	bg_sb.border_color = Color("#d8ac5a")
	bg_sb.set_border_width_all(1)
	bg_sb.set_corner_radius_all(4)
	bg_sb.content_margin_left = 1
	bg_sb.content_margin_right = 1
	bg_sb.content_margin_top = 1
	bg_sb.content_margin_bottom = 1
	banner_gold.add_theme_stylebox_override("panel", bg_sb)
	banner_outer.add_child(banner_gold)

	var banner_clip := Control.new()
	banner_clip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	banner_clip.size_flags_vertical = Control.SIZE_EXPAND_FILL
	banner_clip.clip_contents = true
	banner_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner_gold.add_child(banner_clip)

	_season_banner_tex = SeasonBannerCanvas.new()
	_season_banner_tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_season_banner_tex.y_bias = 0.62
	banner_clip.add_child(_season_banner_tex)

	# Bottom semi-opaque dark-oak ribbon strip inside the banner
	var ribbon := PanelContainer.new()
	ribbon.anchor_left = 0.0
	ribbon.anchor_right = 1.0
	ribbon.anchor_top = 1.0
	ribbon.anchor_bottom = 1.0
	ribbon.offset_top = -22.0
	ribbon.offset_bottom = 0.0
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rb_sb := StyleBoxFlat.new()
	rb_sb.bg_color = Color(36.0 / 255.0, 20.0 / 255.0, 10.0 / 255.0, 0.80)
	rb_sb.border_color = Color(0.847, 0.675, 0.353, 0.58)
	rb_sb.border_width_top = 1
	rb_sb.content_margin_left = 10
	rb_sb.content_margin_right = 10
	rb_sb.content_margin_top = 2
	rb_sb.content_margin_bottom = 2
	ribbon.add_theme_stylebox_override("panel", rb_sb)
	banner_clip.add_child(ribbon)

	var ribbon_row := HBoxContainer.new()
	ribbon_row.add_theme_constant_override("separation", 8)
	ribbon_row.alignment = BoxContainer.ALIGNMENT_CENTER
	ribbon_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ribbon.add_child(ribbon_row)

	_season_summary_lbl = PopuhovoTheme.make_label("", 11, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_season_summary_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_season_summary_lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.01, 0.90))
	_season_summary_lbl.add_theme_constant_override("outline_size", 1)
	_season_summary_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ribbon_row.add_child(_season_summary_lbl)

	var legend_lbl := PopuhovoTheme.make_label("★ Сегодня · ✓ Пройдено", 11, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	legend_lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.04, 0.01, 0.90))
	legend_lbl.add_theme_constant_override("outline_size", 1)
	legend_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ribbon_row.add_child(legend_lbl)

	# 4 columns x 3 rows Ornate 9-Slice Calendar Grid (Days 1..12)
	_calendar_grid = GridContainer.new()
	_calendar_grid.columns = 4
	_calendar_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_calendar_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_calendar_grid.add_theme_constant_override("h_separation", 6)
	_calendar_grid.add_theme_constant_override("v_separation", 5)
	left_col.add_child(_calendar_grid)

	# ── Right Side (~41%, ~368px): Carved Wood-and-Parchment Selected Day Folio ──
	_detail_card = PanelContainer.new()
	_detail_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_detail_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_detail_card.size_flags_stretch_ratio = 41.0
	_detail_card.add_theme_stylebox_override("panel", _make_cell_frame_style("normal", 18, 17, false))
	page.add_child(_detail_card)

	var detail_root := VBoxContainer.new()
	detail_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail_root.add_theme_constant_override("separation", 6)
	_detail_card.add_child(detail_root)

	# Ornate Dark-Oak Detail Header Ribbon
	var d_ribbon := PanelContainer.new()
	d_ribbon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	d_ribbon.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	d_ribbon.add_theme_stylebox_override("panel", _make_darkpill_style("normal", 10, 6))
	detail_root.add_child(d_ribbon)

	var d_hdr := HBoxContainer.new()
	d_hdr.add_theme_constant_override("separation", 7)
	d_hdr.alignment = BoxContainer.ALIGNMENT_CENTER
	d_ribbon.add_child(d_hdr)

	_detail_season_ico = TextureRect.new()
	_detail_season_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_detail_season_ico.custom_minimum_size = Vector2(22, 22)
	_detail_season_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_detail_season_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_detail_season_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	d_hdr.add_child(_detail_season_ico)

	_detail_date_lbl = PopuhovoTheme.make_label("Лето · День 1", 16, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, true)
	_detail_date_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.92))
	_detail_date_lbl.add_theme_constant_override("outline_size", 1)
	_detail_date_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail_date_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	d_hdr.add_child(_detail_date_lbl)

	_detail_today_pill = _make_badge_pill("★ Сегодня", Color("#f6cd58"), Color("#8e5610"), PopuhovoTheme.INK_DARK, 11)
	_detail_today_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	d_hdr.add_child(_detail_today_pill)

	# Scrollable Detail Content Area (flush wooden scrollbar)
	_detail_scroll = ScrollContainer.new()
	_detail_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_detail_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	detail_root.add_child(_detail_scroll)

	_detail_vbox = VBoxContainer.new()
	_detail_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail_vbox.add_theme_constant_override("separation", 6)
	_attach_flush_scroll_child(_detail_scroll, _detail_vbox, 6)

	var d_div := ColorRect.new()
	d_div.custom_minimum_size = Vector2(0, 1)
	d_div.color = Color(0.64, 0.48, 0.28, 0.50)
	detail_root.add_child(d_div)

	# Bottom Carved Birch-Scroll Action Buttons
	var btn_box := VBoxContainer.new()
	btn_box.add_theme_constant_override("separation", 6)
	detail_root.add_child(btn_box)

	_jump_day_btn = _make_carved_icon_button("Перейти к этому дню", TEX_SEASON_SUMMER, 14, Vector2(0, 40), false, true)
	_jump_day_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_jump_day_btn.pressed.connect(_on_jump_to_selected_day)
	btn_box.add_child(_jump_day_btn)

	_goto_wrap_btn = _make_carved_icon_button("Упаковать подарок", TEX_GIFT_GOLD, 14, Vector2(0, 40), false, false)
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

	# ── Left Column (~59%): Carved Wrap Style Picker + 2-Col Readable Basket + Birch-Scroll Wrap Button ──
	var left_col := VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_col.size_flags_stretch_ratio = 59.0
	left_col.add_theme_constant_override("separation", 7)
	page.add_child(left_col)

	var style_hdr := PopuhovoTheme.make_label("1. Выбери праздничную упаковку", 15, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	left_col.add_child(style_hdr)

	_wrap_styles_grid = GridContainer.new()
	_wrap_styles_grid.columns = 2
	_wrap_styles_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_wrap_styles_grid.add_theme_constant_override("h_separation", 8)
	_wrap_styles_grid.add_theme_constant_override("v_separation", 6)
	left_col.add_child(_wrap_styles_grid)

	# Basket Header + Dark-Oak Scroll Arrows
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

	# Single Warm Inset Basket Scroll Well (Flush Scrollbar, Zero Floating Gap!)
	var inv_panel := PanelContainer.new()
	inv_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inv_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inv_panel.add_theme_stylebox_override("panel", _make_scroll_well_style())
	left_col.add_child(inv_panel)

	var inv_stack := Control.new()
	inv_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inv_stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inv_panel.add_child(inv_stack)

	_inv_scroll = ScrollContainer.new()
	_inv_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_inv_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inv_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_inv_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	inv_stack.add_child(_inv_scroll)

	_inv_grid = GridContainer.new()
	_inv_grid.columns = 2
	_inv_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inv_grid.add_theme_constant_override("h_separation", 8)
	_inv_grid.add_theme_constant_override("v_separation", 6)
	_attach_flush_scroll_child(_inv_scroll, _inv_grid, 6)
	var inv_vbar := _inv_scroll.get_v_scroll_bar()
	if inv_vbar != null:
		inv_vbar.value_changed.connect(_on_inv_scroll_val_changed)
		inv_vbar.changed.connect(_on_inv_scroll_changed)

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

	# Prominent Carved Birch-Scroll Golden Wrap Button
	_wrap_btn = _make_carved_icon_button("Упаковать выбранное (+1 ♥)", TEX_GIFT_GOLD, 14, Vector2(0, 44), false, true)
	_wrap_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_wrap_btn.pressed.connect(_on_wrap_selected_pressed)
	left_col.add_child(_wrap_btn)

	# ── Right Column (~41%): Ready Wrapped Gifts Shelf (Flush Scrollbar) + Dark-Oak Tip Plaque ──
	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.size_flags_stretch_ratio = 41.0
	right_col.add_theme_constant_override("separation", 7)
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

	# Flush Warm Inset Shelf Well
	var shelf_panel := PanelContainer.new()
	shelf_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shelf_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	shelf_panel.add_theme_stylebox_override("panel", _make_scroll_well_style())
	right_col.add_child(shelf_panel)

	_shelf_scroll = ScrollContainer.new()
	_shelf_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_shelf_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_shelf_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	shelf_panel.add_child(_shelf_scroll)

	_shelf_vbox = VBoxContainer.new()
	_shelf_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_shelf_vbox.add_theme_constant_override("separation", 6)
	_attach_flush_scroll_child(_shelf_scroll, _shelf_vbox, 6)
	var shelf_vbar := _shelf_scroll.get_v_scroll_bar()
	if shelf_vbar != null:
		shelf_vbar.value_changed.connect(_on_shelf_scroll_val_changed)
		shelf_vbar.changed.connect(_on_shelf_scroll_changed)

	# Dark-Oak Storybook Tip Plaque
	var tip_card := PanelContainer.new()
	tip_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tip_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tip_card.add_theme_stylebox_override("panel", _make_darkpill_style("normal", 10, 8))
	right_col.add_child(tip_card)

	var tip_row := HBoxContainer.new()
	tip_row.add_theme_constant_override("separation", 9)
	tip_row.alignment = BoxContainer.ALIGNMENT_CENTER
	tip_card.add_child(tip_row)

	var tip_slot := _make_wooden_slot_icon(TEX_GIFT_BERRY, 34, 24, true)
	tip_slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tip_row.add_child(tip_slot)

	var tip_lbl := PopuhovoTheme.make_label(
		"Вручай упакованные подарки в диалоге с жителями (кнопка «Угостить»): +1 ♥ бонус, а в День Рождения — ×2 ♥ и ответный подарок!",
		12,
		PopuhovoTheme.CREAM_LIGHT,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		false
	)
	tip_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.85))
	tip_lbl.add_theme_constant_override("outline_size", 1)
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
	if _season_banner_tex != null:
		_season_banner_tex.texture = _get_season_banner(_selected_season)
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

		if is_active:
			btn.add_theme_stylebox_override("normal", _make_darkpill_style("normal", 0, 0))
			btn.add_theme_stylebox_override("hover", _make_darkpill_style("hover", 0, 0))
			btn.add_theme_stylebox_override("pressed", _make_darkpill_style("pressed", 0, 0))
			btn.add_theme_stylebox_override("disabled", _make_darkpill_style("normal", 0, 0))
		else:
			btn.add_theme_stylebox_override("normal", _make_scroll_button_style("normal", true, 6, 4))
			btn.add_theme_stylebox_override("hover", _make_scroll_button_style("hover", true, 6, 4))
			btn.add_theme_stylebox_override("pressed", _make_scroll_button_style("pressed", true, 6, 4))
			btn.add_theme_stylebox_override("disabled", _make_scroll_button_style("disabled", true, 6, 4))

		if btn.has_meta("season_label"):
			var slbl := btn.get_meta("season_label") as Label
			if slbl != null:
				slbl.add_theme_color_override("font_color", PopuhovoTheme.GOLD_ACCENT if is_active else PopuhovoTheme.INK_DARK)
				slbl.add_theme_color_override(
					"font_outline_color",
					Color(0.10, 0.04, 0.01, 0.90) if is_active else Color(1.0, 0.96, 0.85, 0.45)
				)
				slbl.add_theme_constant_override("outline_size", 1)

		if btn.has_meta("now_star"):
			var star_lbl := btn.get_meta("now_star") as Label
			if star_lbl != null:
				star_lbl.visible = is_now
				star_lbl.add_theme_color_override("font_color", PopuhovoTheme.GOLD_ACCENT if is_active else Color("#b87410"))


func _refresh_calendar_grid() -> void:
	if _calendar_grid == null:
		return
	for ch in _calendar_grid.get_children():
		ch.queue_free()

	var fest_count: int = 0
	var bday_count: int = 0
	var quiet_seq: int = 0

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
		cell.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		cell.custom_minimum_size = Vector2(118, 91)
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.size_flags_vertical = Control.SIZE_EXPAND_FILL
		cell.mouse_filter = Control.MOUSE_FILTER_STOP
		cell.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

		# Ornate 9-slice frame selection
		var frame_kind: String = "normal"
		if is_selected or is_today:
			frame_kind = "today"
		elif has_fest:
			frame_kind = "festival"
		elif has_bday:
			frame_kind = "birthday"

		var cell_pad_x: int = 12
		var cell_pad_y: int = 12
		var cell_pad_bottom: int = 12
		match frame_kind:
			"normal":
				cell_pad_x = 15
				cell_pad_y = 15
				cell_pad_bottom = 16
			"festival":
				cell_pad_x = 13
				cell_pad_y = 13
				cell_pad_bottom = 13
			_:
				cell_pad_x = 12
				cell_pad_y = 12
				cell_pad_bottom = 12

		var base_tint := Color(1.04, 1.01, 0.94, 1.0) if is_selected else Color.WHITE
		var base_sb: StyleBoxTexture = _make_cell_frame_style(frame_kind, cell_pad_x, cell_pad_y, false, base_tint, cell_pad_bottom)
		var hover_sb: StyleBoxTexture = _make_cell_frame_style(
			frame_kind,
			cell_pad_x,
			cell_pad_y,
			false,
			Color(1.08, 1.05, 0.99, 1.0) if is_selected else Color(1.06, 1.04, 1.00, 1.0),
			cell_pad_bottom
		)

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

		# Full-bleed clipped interior stage flush with the carved inner wood molding
		var cell_stage := Control.new()
		cell_stage.clip_contents = true
		cell_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
		cell.add_child(cell_stage)

		if has_fest:
			var fest_card_tex: Texture2D = _get_festival_card_tex(fest_id)
			if fest_card_tex != null:
				var fest_bg := TextureRect.new()
				fest_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				fest_bg.texture = fest_card_tex
				fest_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				fest_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				fest_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
				fest_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
				cell_stage.add_child(fest_bg)
			else:
				var fb_fill := ColorRect.new()
				fb_fill.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				fb_fill.color = Color(0.99, 0.94, 0.78, 1.0)
				fb_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
				cell_stage.add_child(fb_fill)

				var f_ico := TextureRect.new()
				f_ico.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				f_ico.offset_left = 10
				f_ico.offset_right = -10
				f_ico.offset_top = 8
				f_ico.offset_bottom = -20
				f_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				f_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				f_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				f_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
				var f_path: String = str(fest.get("icon", ""))
				f_ico.texture = _load_tex_safe(f_path, null)
				cell_stage.add_child(f_ico)

			cell_stage.add_child(_make_inner_recess_border(
				Color(0.98, 0.84, 0.36, 0.72) if is_selected else Color(0.14, 0.07, 0.02, 0.36)
			))

			var short_t: String = str(SHORT_FESTIVAL_CELL_NAMES.get(
				fest_id,
				str(fest.get("short_title", fest.get("title", "Праздник")))
			))
			var f_pill := _make_cell_nameplate(
				short_t,
				Color(34.0 / 255.0, 18.0 / 255.0, 9.0 / 255.0, 0.88),
				Color(0.90, 0.72, 0.34, 0.78),
				PopuhovoTheme.CREAM_LIGHT
			)
			cell_stage.add_child(f_pill)

		elif has_bday:
			var bday_bg_tex: Texture2D = _get_birthday_bg_tex(_selected_season, is_player_bday)
			if bday_bg_tex != null:
				var b_bg := TextureRect.new()
				b_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				b_bg.texture = bday_bg_tex
				b_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				b_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				b_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
				b_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
				cell_stage.add_child(b_bg)
			else:
				var b_fill := ColorRect.new()
				b_fill.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				b_fill.color = Color("#f9e7b8") if is_player_bday else Color("#f8e0e6")
				b_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
				cell_stage.add_child(b_fill)

			# Soft grounding ellipse behind portraits right above the bottom nameplate
			var ground_sh := Panel.new()
			ground_sh.anchor_left = 0.16
			ground_sh.anchor_right = 0.84
			ground_sh.anchor_top = 1.0
			ground_sh.anchor_bottom = 1.0
			ground_sh.offset_top = -25.0
			ground_sh.offset_bottom = -13.0
			ground_sh.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var g_sb := StyleBoxFlat.new()
			g_sb.bg_color = Color(0.14, 0.06, 0.04, 0.24)
			g_sb.set_corner_radius_all(8)
			g_sb.shadow_color = Color(0.14, 0.06, 0.04, 0.18)
			g_sb.shadow_size = 3
			ground_sh.add_theme_stylebox_override("panel", g_sb)
			cell_stage.add_child(ground_sh)

			if bdays.size() == 1:
				var bd0: Dictionary = bdays[0]
				var sid0: String = str(bd0.get("species_id", "player_baby"))
				var is_pl0: bool = bool(bd0.get("is_player_birthday", false))
				var p_path0: String = PopuhovoTheme.get_portrait_path(sid0, "crown_gold" if is_pl0 else "")
				var p_tex0: Texture2D = _get_tight_portrait_tex(p_path0, null)
				var is_bust0: bool = AnimatedPopushokPortrait.is_bust_species(sid0)
				var top_off0: float = 6.0 if is_bust0 else 4.0
				var bot_off0: float = -14.0 if is_bust0 else -16.0

				_add_shadowed_portrait_layer(
					cell_stage,
					p_tex0,
					0.0,
					1.0,
					3.0 if is_bust0 else 4.0,
					-3.0 if is_bust0 else -4.0,
					top_off0,
					bot_off0
				)
			else:
				# Dual birthday duo (e.g., Winter Day 9: Frost Elder + Aurora Snezhik)
				for bd_idx in range(mini(2, bdays.size())):
					var bd_i: Dictionary = bdays[bd_idx]
					var sid_i: String = str(bd_i.get("species_id", "player_baby"))
					var is_pl_i: bool = bool(bd_i.get("is_player_birthday", false))
					var p_path_i: String = PopuhovoTheme.get_portrait_path(sid_i, "crown_gold" if is_pl_i else "")
					var p_tex_i: Texture2D = _get_tight_portrait_tex(p_path_i, null)
					var a_left: float = 0.0 if bd_idx == 0 else 0.40
					var a_right: float = 0.60 if bd_idx == 0 else 1.0
					var o_left: float = 1.0 if bd_idx == 0 else 0.0
					var o_right: float = 0.0 if bd_idx == 0 else -1.0
					var o_top: float = 10.0 if bd_idx == 0 else 12.0
					_add_shadowed_portrait_layer(cell_stage, p_tex_i, a_left, a_right, o_left, o_right, o_top, -15.0)

			cell_stage.add_child(_make_inner_recess_border(
				Color(0.98, 0.84, 0.36, 0.72) if is_selected else Color(0.16, 0.07, 0.05, 0.32)
			))

			var pill_text: String = ""
			if is_player_bday:
				pill_text = "★ Твой ДР!"
			elif bdays.size() == 1:
				var sid_lbl: String = str(bdays[0].get("species_id", ""))
				pill_text = _get_short_villager_name(sid_lbl)
			else:
				pill_text = "%d друга" % bdays.size()

			var plate_bg: Color = Color(62.0 / 255.0, 35.0 / 255.0, 10.0 / 255.0, 0.90) if is_player_bday else Color(68.0 / 255.0, 24.0 / 255.0, 40.0 / 255.0, 0.88)
			var plate_bd: Color = Color(0.95, 0.78, 0.36, 0.86) if is_player_bday else Color(0.92, 0.62, 0.70, 0.80)
			var text_col: Color = PopuhovoTheme.GOLD_ACCENT if is_player_bday else PopuhovoTheme.CREAM_LIGHT
			var b_pill := _make_cell_nameplate(pill_text, plate_bg, plate_bd, text_col)
			cell_stage.add_child(b_pill)
		else:
			quiet_seq += 1
			var quiet_tex: Texture2D = _get_quiet_card_tex(_selected_season, quiet_seq)
			if quiet_tex != null:
				var q_bg := TextureRect.new()
				q_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				q_bg.texture = quiet_tex
				q_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				q_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				q_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
				q_bg.modulate = Color(1.0, 0.99, 0.96, 0.84)
				q_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
				cell_stage.add_child(q_bg)

				var glaze := ColorRect.new()
				glaze.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				glaze.color = Color(0.98, 0.94, 0.84, 0.18)
				glaze.mouse_filter = Control.MOUSE_FILTER_IGNORE
				cell_stage.add_child(glaze)

				cell_stage.add_child(_make_inner_recess_border(
					Color(0.98, 0.84, 0.36, 0.72) if is_selected else Color(0.22, 0.14, 0.06, 0.28)
				))
			else:
				var calm_wrap := CenterContainer.new()
				calm_wrap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				calm_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
				cell_stage.add_child(calm_wrap)

				var calm_ico := TextureRect.new()
				calm_ico.texture = _get_season_texture(_selected_season)
				calm_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				calm_ico.custom_minimum_size = Vector2(36, 36)
				calm_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				calm_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				calm_ico.modulate = Color(1.0, 1.0, 1.0, 0.32)
				calm_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE

				var calm_med := _make_cell_medallion(
					calm_ico,
					Vector2(48, 48),
					Color(0.90, 0.80, 0.60, 0.16),
					Color(0.76, 0.62, 0.40, 0.16),
					1
				)
				calm_wrap.add_child(calm_med)

		# Top Corner Overlay: Crisp Day-Number Badge (top-left, 2px inset) + ★ / ✓ Mini-Badge (top-right)
		var top_row := HBoxContainer.new()
		top_row.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
		top_row.offset_left = 2.0
		top_row.offset_right = -2.0
		top_row.offset_top = 2.0
		top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_row.add_theme_constant_override("separation", 3)
		cell_stage.add_child(top_row)

		var num_badge := _make_day_number_badge(d_idx, is_selected, is_today)
		num_badge.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		top_row.add_child(num_badge)

		var top_sp := Control.new()
		top_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top_sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_row.add_child(top_sp)

		var is_done: bool = fest_done or bday_done
		if is_today and is_done:
			var td_badge := _make_badge_pill("★ ✓", Color("#3d2110"), Color("#e8c264"), PopuhovoTheme.GOLD_ACCENT, 10, true)
			td_badge.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			td_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			top_row.add_child(td_badge)
		elif is_today:
			var t_badge := _make_badge_pill("★", Color("#3d2110"), Color("#e8c264"), PopuhovoTheme.GOLD_ACCENT, 10, true)
			t_badge.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			t_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			top_row.add_child(t_badge)
		elif is_done:
			var ok_badge := _make_badge_pill("✓", Color("#234f28"), Color("#8ad480"), PopuhovoTheme.CREAM_LIGHT, 10, true)
			ok_badge.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			ok_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			top_row.add_child(ok_badge)

	if _season_summary_lbl != null:
		_season_summary_lbl.text = "%s · Праздников: %d · Дней рождения: %d" % [
			TimeSystem.get_season_title(_selected_season), fest_count, bday_count
		]


func _refresh_detail_card() -> void:
	if _detail_vbox == null:
		return
	var is_today: bool = (_selected_season == TimeSystem.season_id and _selected_day == TimeSystem.day_of_season)
	var fest: Dictionary = DataRegistry.get_festival_for_date(_selected_season, _selected_day)
	var bdays: Array[Dictionary] = DataRegistry.get_birthdays_for_date(_selected_season, _selected_day)

	# Harmonize folio frame with the selected day's category
	if _detail_card != null:
		var folio_kind: String = "normal"
		var tile_edges: bool = false
		if is_today:
			folio_kind = "today"
		elif not fest.is_empty():
			folio_kind = "festival"
			tile_edges = true
		elif not bdays.is_empty():
			folio_kind = "birthday"
		_detail_card.add_theme_stylebox_override("panel", _make_cell_frame_style(folio_kind, 18, 17, tile_edges))

	if _detail_season_ico != null:
		_detail_season_ico.texture = _get_season_texture(_selected_season)
	if _detail_date_lbl != null:
		_detail_date_lbl.text = "%s · День %d" % [TimeSystem.get_season_title(_selected_season), _selected_day]
	if _detail_today_pill != null:
		_detail_today_pill.visible = is_today

	if _jump_day_btn != null:
		_jump_day_btn.disabled = is_today
		_set_carved_icon_button(
			_jump_day_btn,
			"✓ Вы уже в этом дне" if is_today else "Перейти к этому дню",
			_get_season_texture(_selected_season)
		)

	for ch in _detail_vbox.get_children():
		ch.queue_free()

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
	var fest_card_tex: Texture2D = _get_festival_card_tex(fid)
	var f_ico_tex: Texture2D = _load_tex_safe(f_icon_path, null)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	_detail_vbox.add_child(top)

	if fest_card_tex != null:
		# Exact 1:1 native 112x96 uncropped festival painting inside carved oak-and-gold bezel
		var mini := _make_detail_miniature_frame(fest_card_tex, Vector2(120.0, 104.0))
		mini.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		top.add_child(mini)
	else:
		var ico := TextureRect.new()
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ico.texture = f_ico_tex
		var medallion := _make_wreath_medallion(ico, 56, 12)
		medallion.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		top.add_child(medallion)

	var t_col := VBoxContainer.new()
	t_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t_col.add_theme_constant_override("separation", 5)
	top.add_child(t_col)

	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 5)
	title_row.alignment = BoxContainer.ALIGNMENT_BEGIN
	t_col.add_child(title_row)

	if f_ico_tex != null and fest_card_tex != null:
		var tiny_ico := TextureRect.new()
		tiny_ico.texture = f_ico_tex
		tiny_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tiny_ico.custom_minimum_size = Vector2(20, 20)
		tiny_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tiny_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tiny_ico.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		tiny_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		title_row.add_child(tiny_ico)

	var title_lbl := PopuhovoTheme.make_label(f_title, 14, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_lbl.add_theme_constant_override("line_spacing", 1)
	title_row.add_child(title_lbl)

	var st_wrap := HBoxContainer.new()
	t_col.add_child(st_wrap)
	var st_pill := _make_badge_pill(
		"Пройдено в этом году ✓" if done_this_year else "✦ Ждёт тебя на площади!",
		Color("#2e5d34") if done_this_year else Color("#5c3618"),
		Color("#82c878") if done_this_year else Color("#e2b046"),
		PopuhovoTheme.CREAM_LIGHT if done_this_year else PopuhovoTheme.GOLD_ACCENT,
		11
	)
	st_wrap.add_child(st_pill)

	# Lore summary
	var lore_lbl := PopuhovoTheme.make_label(f_summary, 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT)
	lore_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lore_lbl.add_theme_constant_override("line_spacing", 1)
	_detail_vbox.add_child(lore_lbl)

	if not f_act_title.is_empty():
		var act_card := PanelContainer.new()
		act_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		act_card.add_theme_stylebox_override("panel", _make_parchment_inset_style(Color(0.955, 0.905, 0.790, 0.90), Color("#b28240"), 9, 4, 6))
		_detail_vbox.add_child(act_card)

		var act_lbl := PopuhovoTheme.make_label("★ Событие на площади: %s" % f_act_title, 12, Color("#6b3c10"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
		act_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		act_card.add_child(act_lbl)

	# Rewards Preview Box with Carved Wooden Mini-Slots
	var r_raw: Variant = fest.get("reward_items", [])
	var r_list: Array = r_raw as Array if typeof(r_raw) == TYPE_ARRAY else []
	if not r_list.is_empty() or crown_bonus > 0:
		var rew_card := PanelContainer.new()
		rew_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rew_card.add_theme_stylebox_override("panel", _make_parchment_inset_style(Color(0.945, 0.892, 0.785, 0.92), Color("#9c6e38"), 10, 6, 7))
		_detail_vbox.add_child(rew_card)

		var rc_col := VBoxContainer.new()
		rc_col.add_theme_constant_override("separation", 4)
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
			r_row.add_theme_constant_override("separation", 7)
			r_row.alignment = BoxContainer.ALIGNMENT_CENTER
			rc_col.add_child(r_row)

			var r_slot := _make_wooden_slot_icon(_get_item_icon(rid), 26, 18, false)
			r_slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			r_row.add_child(r_slot)

			var r_lbl := PopuhovoTheme.make_label("%s ×%d" % [_get_item_name(rid), amt], 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
			r_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			r_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			r_row.add_child(r_lbl)

		if crown_bonus > 0:
			var cr_lbl := PopuhovoTheme.make_label("★ +%d%% прогресса Золотой короны" % crown_bonus, 12, Color("#8b520e"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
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
	var card_bg := Color(0.975, 0.935, 0.835, 0.90) if is_pl else Color(0.975, 0.922, 0.928, 0.88)
	var card_bd := Color("#c48628") if is_pl else Color("#b6748c")
	card.add_theme_stylebox_override("panel", _make_parchment_inset_style(card_bg, card_bd, 10, 9, 8))
	_detail_vbox.add_child(card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 7)
	card.add_child(col)

	# Carved Medallion / Bust Portrait over painted seasonal birthday backdrop + Title Row
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	col.add_child(top)

	var bday_bg_tex: Texture2D = _get_birthday_bg_tex(_selected_season, is_pl)
	if AnimatedPopushokPortrait.is_bust_species(sid):
		var b_slot: Dictionary = PopuhovoTheme.make_bust_portrait_frame(
			sid,
			Color(0.95, 0.91, 0.82, 1.0),
			Color(0.42, 0.25, 0.12, 1.0),
			Vector2(88.0, 84.0),
			1,
			false
		)
		if bday_bg_tex != null:
			var b_bg_rect := b_slot.get("bg_rect", null) as TextureRect
			if b_bg_rect != null:
				b_bg_rect.texture = bday_bg_tex
		var b_frame := b_slot.get("frame", null) as Control
		if b_frame != null:
			b_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			top.add_child(b_frame)
	else:
		var p_path: String = PopuhovoTheme.get_portrait_path(sid, "crown_gold" if is_pl else "")
		var p_ctrl: Control = null
		if ResourceLoader.exists(p_path):
			p_ctrl = PopuhovoTheme.make_popushok_portrait(sid, "crown_gold" if is_pl else "", 1, true)
		else:
			var raw_p := TextureRect.new()
			raw_p.texture = _get_tight_portrait_tex(p_path, _load_tex_safe("res://assets/original/ui/portrait_snezhik.png", null))
			raw_p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			raw_p.custom_minimum_size = Vector2(60, 56)
			raw_p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			raw_p.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			raw_p.mouse_filter = Control.MOUSE_FILTER_IGNORE
			p_ctrl = raw_p

		if bday_bg_tex != null:
			var bday_frame := _make_birthday_portrait_frame(p_ctrl, bday_bg_tex, is_pl, Vector2(98.0, 88.0))
			bday_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			top.add_child(bday_frame)
		else:
			var medallion := _make_wreath_medallion(p_ctrl, 76, 8, true)
			medallion.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			top.add_child(medallion)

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
		Color("#2e5d34") if already_done else Color("#5c3618"),
		Color("#82c878") if already_done else Color("#e2b046"),
		PopuhovoTheme.CREAM_LIGHT if already_done else PopuhovoTheme.GOLD_ACCENT,
		11
	)
	badges_row.add_child(st_pill)

	if is_shy:
		var shy_pill := _make_badge_pill("Тсс · Стесняется шума", Color("#3b4c6e"), Color("#8eb0e0"), PopuhovoTheme.CREAM_LIGHT, 10)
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
		fav_box.add_theme_stylebox_override("panel", _make_parchment_inset_style(Color(0.948, 0.900, 0.805, 0.94), Color("#a87b42"), 8, 5, 6))
		col.add_child(fav_box)

		var fav_lbl := PopuhovoTheme.make_label("★ %s" % fav_hint, 12, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		fav_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		fav_box.add_child(fav_lbl)

	# Birthday Bonus Callout with Carved Wooden Mini-Slot
	var bonus_box := PanelContainer.new()
	bonus_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bonus_box.add_theme_stylebox_override("panel", _make_parchment_inset_style(Color(0.980, 0.918, 0.790, 0.96), Color("#c27b22"), 8, 6, 6))
	col.add_child(bonus_box)

	var bonus_row := HBoxContainer.new()
	bonus_row.add_theme_constant_override("separation", 7)
	bonus_row.alignment = BoxContainer.ALIGNMENT_CENTER
	bonus_box.add_child(bonus_row)

	var b_slot := _make_wooden_slot_icon(TEX_BIRTHDAY_CAKE if is_pl else TEX_GIFT_BERRY, 30, 20, true)
	b_slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bonus_row.add_child(b_slot)

	var callout_text: String = (
		"На площади ждёт именинный торт, поздравления и открытки!"
		if is_pl
		else "×2 ♥ за подарок в этот день + ответный сувенир!"
	)
	var bonus_lbl := PopuhovoTheme.make_label(callout_text, 12, Color("#6e2e0e"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	bonus_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bonus_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bonus_row.add_child(bonus_lbl)


func _populate_ordinary_day_detail() -> void:
	var smeta: Dictionary = SEASON_META.get(_selected_season, {}) as Dictionary
	var cozy_note: String = str(smeta.get("cozy_note", "Спокойный, уютный день в деревне Попухово."))
	var quiet_seq: int = _get_quiet_sequence_index(_selected_season, _selected_day)
	var quiet_tex: Texture2D = _get_quiet_card_tex(_selected_season, quiet_seq)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	_detail_vbox.add_child(top)

	if quiet_tex != null:
		var mini := _make_detail_miniature_frame(quiet_tex, Vector2(120.0, 104.0))
		mini.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		top.add_child(mini)
	else:
		var s_ico := TextureRect.new()
		s_ico.texture = _get_season_texture(_selected_season)
		s_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		s_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		s_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		s_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var medallion := _make_wreath_medallion(s_ico, 58, 13)
		medallion.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		top.add_child(medallion)

	var t_col := VBoxContainer.new()
	t_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t_col.add_theme_constant_override("separation", 4)
	top.add_child(t_col)

	var c_title := PopuhovoTheme.make_label("Уютный день в Попухово", 14, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	c_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t_col.add_child(c_title)
	var c_sub := PopuhovoTheme.make_label("Время для прогулок, чаепитий и подарков", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	c_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t_col.add_child(c_sub)

	var note_lbl := PopuhovoTheme.make_label(cozy_note, 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT)
	note_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note_lbl.add_theme_constant_override("line_spacing", 2)
	_detail_vbox.add_child(note_lbl)

	# Upcoming Highlight Hint Card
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
			hi_card.add_theme_stylebox_override("panel", _make_parchment_inset_style(Color(0.950, 0.898, 0.790, 0.94), Color("#a87b3c"), 10, 8, 7))
			_detail_vbox.add_child(hi_card)

			var hc_col := VBoxContainer.new()
			hc_col.add_theme_constant_override("separation", 6)
			hi_card.add_child(hc_col)

			var k_lbl := PopuhovoTheme.make_label(
				"★ Ближайшее событие · через %d дн." % days_away,
				12,
				Color("#7c480e"),
				HORIZONTAL_ALIGNMENT_LEFT,
				false,
				true
			)
			hc_col.add_child(k_lbl)

			var h_row := HBoxContainer.new()
			h_row.add_theme_constant_override("separation", 8)
			h_row.alignment = BoxContainer.ALIGNMENT_CENTER
			hc_col.add_child(h_row)

			var h_tex: Texture2D = null
			if kind == "festival":
				var ip: String = str(ndata.get("icon", ""))
				h_tex = _load_tex_safe(ip, null)
			else:
				var bsid: String = str(ndata.get("species_id", "player_baby"))
				var is_pl: bool = bool(ndata.get("is_player_birthday", false))
				var pp: String = PopuhovoTheme.get_portrait_path(bsid, "crown_gold" if is_pl else "")
				h_tex = _get_tight_portrait_tex(pp, null)

			var h_slot := _make_wooden_slot_icon(h_tex, 42, 30, true)
			h_slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			h_row.add_child(h_slot)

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

			var preview_btn := _make_compact_button("Показать →", 12, Vector2(104, 32), 10)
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
	if not DataRegistry.get_birthdays_for_date(_selected_season, _selected_day).is_empty():
		AudioSystem.play_birthday_popper()
	else:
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

		var card := PanelContainer.new()
		card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(0, 86)
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

		var frame_kind: String = _get_wrap_frame_kind(wid, is_active)
		var frame_tint: Color = _get_wrap_frame_tint(wid, is_active)
		var base_sb: StyleBoxTexture = _make_cell_frame_style(frame_kind, 18, 13, false, frame_tint)
		var hover_sb: StyleBoxTexture = _make_cell_frame_style(
			frame_kind,
			18,
			13,
			false,
			Color(minf(1.12, frame_tint.r + 0.06), minf(1.12, frame_tint.g + 0.05), minf(1.12, frame_tint.b + 0.04), 1.0)
		)
		card.add_theme_stylebox_override("panel", base_sb)
		card.mouse_entered.connect(func() -> void: card.add_theme_stylebox_override("panel", hover_sb))
		card.mouse_exited.connect(func() -> void: card.add_theme_stylebox_override("panel", base_sb))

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
		row.add_theme_constant_override("separation", 10)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		card.add_child(row)

		var ico_slot := _make_wooden_slot_icon(_get_wrap_texture(wid), 38, 28, is_active)
		ico_slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(ico_slot)

		var t_col := VBoxContainer.new()
		t_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		t_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t_col.add_theme_constant_override("separation", 1)
		row.add_child(t_col)

		var title_txt: String = ("★ %s" % wname) if is_active else wname
		var n_lbl := PopuhovoTheme.make_label(title_txt, 12, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		n_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		n_lbl.clip_text = true
		n_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		t_col.add_child(n_lbl)

		var d_lbl := PopuhovoTheme.make_label(wdesc, 10, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
		d_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		d_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		d_lbl.custom_minimum_size = Vector2(120, 0)
		d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d_lbl.add_theme_constant_override("line_spacing", -1)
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
		tile.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile.custom_minimum_size = Vector2(0, 56)
		tile.mouse_filter = Control.MOUSE_FILTER_PASS
		tile.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tile.tooltip_text = "%s (×%d)" % [iname, cnt]

		var base_sb: StyleBoxTexture = _make_pill_style("hover" if is_sel else "normal", 8, 7, Color(1.03, 0.99, 0.88, 1.0) if is_sel else Color.WHITE)
		var hover_sb: StyleBoxTexture = _make_pill_style("hover", 8, 7, Color(1.04, 1.01, 0.94, 1.0))
		tile.add_theme_stylebox_override("panel", base_sb)
		tile.mouse_entered.connect(func() -> void: tile.add_theme_stylebox_override("panel", hover_sb))
		tile.mouse_exited.connect(func() -> void: tile.add_theme_stylebox_override("panel", base_sb))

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
		row.add_theme_constant_override("separation", 7)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		tile.add_child(row)

		var ico_slot := _make_wooden_slot_icon(_get_item_icon(iid), 36, 26, is_sel)
		ico_slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(ico_slot)

		var n_lbl := PopuhovoTheme.make_label(iname, 12, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		n_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		n_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		n_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		n_lbl.max_lines_visible = 2
		n_lbl.add_theme_constant_override("line_spacing", -1)
		n_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(n_lbl)

		var qty_pill := _make_badge_pill(
			"×%d" % cnt,
			Color("#4a2c16") if is_sel else Color("#6e4928"),
			Color("#e0b248") if is_sel else Color("#a67a44"),
			PopuhovoTheme.GOLD_ACCENT if is_sel else PopuhovoTheme.CREAM_LIGHT,
			11
		)
		qty_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		qty_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(qty_pill)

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
	_set_carved_icon_button(_wrap_btn, btn_text, _get_wrap_texture(_selected_wrap_style))


func _on_wrap_selected_pressed() -> void:
	if _selected_item_id.is_empty():
		return
	var res: Dictionary = FluffSystem.wrap_item_as_gift(_selected_item_id, _selected_wrap_style)
	if bool(res.get("ok", false)):
		AudioSystem.play_gift_wrap()
		AudioSystem.play_postcard_delight()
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
		emp_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		emp_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		emp_ico.modulate = Color(1.0, 1.0, 1.0, 0.72)
		var emp_med := _make_wreath_medallion(emp_ico, 64, 14)
		ico_c.add_child(emp_med)

		var emp_lbl := PopuhovoTheme.make_label(
			"Полка подарков пока пуста.\nВыбери стиль и предмет слева, чтобы создать праздничный свёрток!",
			13,
			PopuhovoTheme.INK_MUTED,
			HORIZONTAL_ALIGNMENT_CENTER
		)
		emp_lbl.custom_minimum_size = Vector2(268, 0)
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
		card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var tint := accent_col.lerp(Color.WHITE, 0.86)
		card.add_theme_stylebox_override("panel", _make_pill_style("normal", 8, 7, tint))
		_shelf_vbox.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		card.add_child(row)

		# Composite Carved Wooden Slot: Wrapped Gift Box + Inner Item Mini-Badge
		var comp := Control.new()
		comp.custom_minimum_size = Vector2(48, 44)
		comp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		comp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(comp)

		var box_slot := _make_wooden_slot_icon(_get_wrap_texture(wstyle), 40, 28, true)
		box_slot.position = Vector2(0, 2)
		box_slot.size = Vector2(40, 40)
		comp.add_child(box_slot)

		var inner_badge := PanelContainer.new()
		inner_badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		inner_badge.position = Vector2(24, 21)
		inner_badge.size = Vector2(23, 23)
		inner_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ib_sb := StyleBoxFlat.new()
		ib_sb.bg_color = Color(0.99, 0.95, 0.84, 1.0)
		ib_sb.border_color = Color("#7d4f20")
		ib_sb.set_border_width_all(2)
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
		info.add_theme_constant_override("separation", 1)
		row.add_child(info)

		var item_lbl := PopuhovoTheme.make_label(_get_item_name(iid), 12, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		item_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		item_lbl.max_lines_visible = 2
		item_lbl.add_theme_constant_override("line_spacing", -1)
		info.add_child(item_lbl)

		var style_lbl := PopuhovoTheme.make_label("%s · +1 ♥" % ws_name, 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
		style_lbl.clip_text = true
		style_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		info.add_child(style_lbl)

		var unwrap_btn := _make_compact_button("Развернуть", 12, Vector2(92, 34), 10)
		unwrap_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		unwrap_btn.pressed.connect(func() -> void:
			if FluffSystem.unwrap_gift(uid):
				_refresh_gift_workshop()
		)
		row.add_child(unwrap_btn)

	PopuhovoTheme.set_scroll_children_pass(_shelf_vbox)
	call_deferred("_sync_all_scroll_navs")


# ==============================================================================
# STORYBOOK STYLE & WIDGET FACTORIES
# ==============================================================================

func _make_cell_frame_style(
	kind: String,
	pad_x: int = 13,
	pad_y: int = 10,
	tile_edges: bool = false,
	tint: Color = Color.WHITE,
	pad_bottom: int = -1
) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	match kind:
		"today":
			s.texture = TEX_CELL_TODAY
			s.texture_margin_left = 26
			s.texture_margin_right = 26
			s.texture_margin_top = 26
			s.texture_margin_bottom = 26
		"festival":
			s.texture = TEX_CELL_FESTIVAL
			s.texture_margin_left = 26
			s.texture_margin_right = 26
			s.texture_margin_top = 26
			s.texture_margin_bottom = 26
		"birthday":
			s.texture = TEX_CELL_BIRTHDAY
			s.texture_margin_left = 30
			s.texture_margin_right = 30
			s.texture_margin_top = 30
			s.texture_margin_bottom = 30
		_:
			s.texture = TEX_CELL_NORMAL
			s.texture_margin_left = 36
			s.texture_margin_right = 36
			s.texture_margin_top = 24
			s.texture_margin_bottom = 24
	var mode := StyleBoxTexture.AXIS_STRETCH_MODE_TILE if tile_edges else StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	s.axis_stretch_horizontal = mode
	s.axis_stretch_vertical = mode
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = pad_y
	s.content_margin_bottom = pad_bottom if pad_bottom >= 0 else pad_y
	s.modulate_color = tint
	return s


func _make_darkpill_style(
	state: String = "normal",
	pad_x: int = 8,
	pad_y: int = 4,
	tint: Color = Color.WHITE
) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	match state:
		"hover":
			s.texture = TEX_DARKPILL_HOVER
		"pressed":
			s.texture = TEX_DARKPILL_PRESSED
		_:
			s.texture = TEX_DARKPILL_NORMAL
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
	s.modulate_color = tint
	return s


func _make_pill_style(
	state: String = "normal",
	pad_x: int = 8,
	pad_y: int = 6,
	tint: Color = Color.WHITE
) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	match state:
		"hover":
			s.texture = TEX_PILL_HOVER
		"pressed":
			s.texture = TEX_PILL_PRESSED
		_:
			s.texture = TEX_PILL_NORMAL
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
	s.modulate_color = tint
	return s


func _make_scroll_button_style(
	state: String,
	compact: bool,
	pad_x: int,
	pad_y: int,
	tint: Color = Color.WHITE
) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	if compact:
		match state:
			"hover":
				s.texture = TEX_BTN_COMPACT_HOVER
			"pressed":
				s.texture = TEX_BTN_COMPACT_PRESSED
			"disabled":
				s.texture = TEX_BTN_COMPACT_DISABLED
			_:
				s.texture = TEX_BTN_COMPACT_NORMAL
		s.texture_margin_left = 14
		s.texture_margin_right = 14
		s.texture_margin_top = 12
		s.texture_margin_bottom = 14
	else:
		match state:
			"hover":
				s.texture = TEX_BTN_HOVER
			"pressed":
				s.texture = TEX_BTN_PRESSED
			"disabled":
				s.texture = TEX_BTN_DISABLED
			_:
				s.texture = TEX_BTN_NORMAL
		s.texture_margin_left = 30
		s.texture_margin_right = 30
		s.texture_margin_top = 12
		s.texture_margin_bottom = 14
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = pad_y
	s.content_margin_bottom = pad_y
	s.modulate_color = tint
	return s


func _make_scroll_well_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.938, 0.888, 0.790, 0.90)
	sb.border_color = Color("#8f6236")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 8
	sb.content_margin_right = 4
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb


func _make_parchment_inset_style(
	bg: Color,
	border: Color,
	pad_x: int = 10,
	pad_y: int = 8,
	radius: int = 7
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


func _attach_flush_scroll_child(sc: ScrollContainer, child: Control, right_pad: int = 6) -> MarginContainer:
	var m := PopuhovoTheme.add_scroll_child(sc, child, right_pad)
	m.add_theme_constant_override("margin_right", right_pad)
	m.add_theme_constant_override("margin_top", 2)
	m.add_theme_constant_override("margin_bottom", 4)
	var vbar := sc.get_v_scroll_bar()
	if vbar != null:
		vbar.custom_minimum_size.x = 20.0
	return m


func _make_wooden_slot_icon(
	tex: Texture2D,
	slot_px: int = 36,
	icon_px: int = 24,
	active: bool = false
) -> PanelContainer:
	var slot := PanelContainer.new()
	slot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	slot.custom_minimum_size = Vector2(slot_px, slot_px)
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s_sb := PopuhovoTheme.make_slot_style(active)
	var pad := maxi(3, int(round(float(slot_px - icon_px) * 0.5)))
	s_sb.content_margin_left = pad
	s_sb.content_margin_right = pad
	s_sb.content_margin_top = pad
	s_sb.content_margin_bottom = pad
	slot.add_theme_stylebox_override("panel", s_sb)

	var ico := TextureRect.new()
	ico.texture = tex
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(ico)
	return slot


func _make_wreath_medallion(
	inner_ctrl: Control,
	size_px: int = 64,
	inset_px: int = 14,
	center_child: bool = false
) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(size_px, size_px)
	holder.size = Vector2(size_px, size_px)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var bg := TextureRect.new()
	bg.texture = TEX_PORTRAIT_WREATH
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(bg)

	if center_child:
		var cc := CenterContainer.new()
		cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cc.offset_left = inset_px
		cc.offset_top = inset_px
		cc.offset_right = -inset_px
		cc.offset_bottom = -inset_px
		cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cc.add_child(inner_ctrl)
		holder.add_child(cc)
	else:
		inner_ctrl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		inner_ctrl.offset_left = inset_px
		inner_ctrl.offset_top = inset_px
		inner_ctrl.offset_right = -inset_px
		inner_ctrl.offset_bottom = -inset_px
		holder.add_child(inner_ctrl)

	return holder


func _make_cell_medallion(
	inner_ctrl: Control,
	med_size: Vector2,
	bg_col: Color,
	border_col: Color,
	border_w: int = 1,
	glow_col: Color = Color(0.0, 0.0, 0.0, 0.0),
	glow_px: int = 0
) -> PanelContainer:
	var disc := PanelContainer.new()
	disc.custom_minimum_size = med_size
	disc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	disc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	disc.clip_contents = false
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(int(floor(minf(med_size.x, med_size.y) * 0.5)))
	sb.corner_detail = 12
	sb.anti_aliasing = true
	sb.anti_aliasing_size = 1.0
	sb.content_margin_left = 0
	sb.content_margin_right = 0
	sb.content_margin_top = 0
	sb.content_margin_bottom = 0
	if glow_px > 0 and glow_col.a > 0.0:
		sb.shadow_color = glow_col
		sb.shadow_size = glow_px
		sb.shadow_offset = Vector2.ZERO
	disc.add_theme_stylebox_override("panel", sb)

	var cc := CenterContainer.new()
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cc.add_child(inner_ctrl)
	disc.add_child(cc)
	return disc


func _make_day_number_badge(day_num: int, is_selected: bool, is_today: bool) -> PanelContainer:
	var badge := PanelContainer.new()
	badge.custom_minimum_size = Vector2(20, 16)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	if is_selected or is_today:
		sb.bg_color = Color("#3d2110")
		sb.border_color = Color("#e8c264")
		sb.shadow_color = Color(0.06, 0.03, 0.01, 0.55)
	else:
		sb.bg_color = Color("#fbf1d8")
		sb.border_color = Color("#5e3818")
		sb.shadow_color = Color(0.08, 0.04, 0.01, 0.45)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(5)
	sb.shadow_size = 2
	sb.shadow_offset = Vector2(0, 1)
	sb.content_margin_left = 5
	sb.content_margin_right = 5
	sb.content_margin_top = 0
	sb.content_margin_bottom = 1
	badge.add_theme_stylebox_override("panel", sb)

	var text_col: Color = PopuhovoTheme.GOLD_ACCENT if (is_selected or is_today) else PopuhovoTheme.INK_DARK
	var lbl := PopuhovoTheme.make_label(str(day_num), 11, text_col, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	if is_selected or is_today:
		lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.03, 0.01, 0.90))
		lbl.add_theme_constant_override("outline_size", 1)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_child(lbl)
	return badge


func _make_cell_nameplate(text: String, bg_col: Color, border_col: Color, text_col: Color) -> PanelContainer:
	var ribbon := PanelContainer.new()
	ribbon.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	ribbon.offset_left = 0.0
	ribbon.offset_right = 0.0
	ribbon.offset_top = 0.0
	ribbon.offset_bottom = 0.0
	ribbon.grow_vertical = Control.GROW_DIRECTION_BEGIN
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.border_width_top = 1
	sb.content_margin_left = 4
	sb.content_margin_right = 4
	sb.content_margin_top = 1
	sb.content_margin_bottom = 2
	ribbon.add_theme_stylebox_override("panel", sb)

	var bold_font: Font = PopuhovoTheme.get_bold_font()
	var w10: float = bold_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x if bold_font != null else float(text.length()) * 6.0
	var font_sz: int = 9 if w10 > 88.0 else 10
	var lbl := PopuhovoTheme.make_label(text, font_sz, text_col, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.03, 0.01, 0.92))
	lbl.add_theme_constant_override("outline_size", 1)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.clip_text = true
	lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	ribbon.add_child(lbl)
	return ribbon


func _make_inner_recess_border(border_col: Color) -> Panel:
	var frame := Panel.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	sb.border_color = border_col
	sb.set_border_width_all(1)
	frame.add_theme_stylebox_override("panel", sb)
	return frame


func _add_shadowed_portrait_layer(
	parent: Control,
	tex: Texture2D,
	anchor_l: float,
	anchor_r: float,
	off_l: float,
	off_r: float,
	off_t: float,
	off_b: float
) -> void:
	if tex == null:
		return
	var shadow := TextureRect.new()
	shadow.anchor_left = anchor_l
	shadow.anchor_right = anchor_r
	shadow.anchor_top = 0.0
	shadow.anchor_bottom = 1.0
	shadow.offset_left = off_l + 2.0
	shadow.offset_right = off_r + 2.0
	shadow.offset_top = off_t + 2.0
	shadow.offset_bottom = off_b + 2.0
	shadow.texture = tex
	shadow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shadow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	shadow.modulate = Color(0.08, 0.03, 0.02, 0.34)
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(shadow)

	var fg := TextureRect.new()
	fg.anchor_left = anchor_l
	fg.anchor_right = anchor_r
	fg.anchor_top = 0.0
	fg.anchor_bottom = 1.0
	fg.offset_left = off_l
	fg.offset_right = off_r
	fg.offset_top = off_t
	fg.offset_bottom = off_b
	fg.texture = tex
	fg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(fg)


func _make_detail_miniature_frame(
	tex: Texture2D,
	frame_size: Vector2 = Vector2(120.0, 104.0)
) -> PanelContainer:
	var outer := PanelContainer.new()
	outer.custom_minimum_size = frame_size
	outer.mouse_filter = Control.MOUSE_FILTER_PASS
	var o_sb := StyleBoxFlat.new()
	o_sb.bg_color = Color("#4a2c16")
	o_sb.border_color = Color("#2e180a")
	o_sb.set_border_width_all(2)
	o_sb.set_corner_radius_all(6)
	o_sb.content_margin_left = 3
	o_sb.content_margin_right = 3
	o_sb.content_margin_top = 3
	o_sb.content_margin_bottom = 3
	outer.add_theme_stylebox_override("panel", o_sb)

	var gold := PanelContainer.new()
	gold.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gold.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gold.mouse_filter = Control.MOUSE_FILTER_PASS
	var g_sb := StyleBoxFlat.new()
	g_sb.bg_color = Color("#2a160a")
	g_sb.border_color = Color("#d8ac5a")
	g_sb.set_border_width_all(1)
	g_sb.set_corner_radius_all(4)
	g_sb.content_margin_left = 1
	g_sb.content_margin_right = 1
	g_sb.content_margin_top = 1
	g_sb.content_margin_bottom = 1
	gold.add_theme_stylebox_override("panel", g_sb)
	outer.add_child(gold)

	var clip := Control.new()
	clip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clip.size_flags_vertical = Control.SIZE_EXPAND_FILL
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gold.add_child(clip)

	var img_rect := TextureRect.new()
	img_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	img_rect.texture = tex
	img_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	img_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	img_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.add_child(img_rect)

	return outer


func _make_birthday_portrait_frame(
	portrait_ctrl: Control,
	bg_tex: Texture2D,
	is_royal: bool,
	frame_size: Vector2 = Vector2(98.0, 88.0)
) -> PanelContainer:
	var frame := PanelContainer.new()
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame.custom_minimum_size = frame_size
	frame.mouse_filter = Control.MOUSE_FILTER_PASS
	frame.add_theme_stylebox_override("panel", _make_cell_frame_style("today" if is_royal else "birthday", 12, 12, false))

	var stage := Control.new()
	stage.clip_contents = true
	stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(stage)

	var bg := TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.texture = bg_tex
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(bg)

	var ground := Panel.new()
	ground.anchor_left = 0.18
	ground.anchor_right = 0.82
	ground.anchor_top = 1.0
	ground.anchor_bottom = 1.0
	ground.offset_top = -14.0
	ground.offset_bottom = -4.0
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var g_sb := StyleBoxFlat.new()
	g_sb.bg_color = Color(0.14, 0.06, 0.04, 0.24)
	g_sb.set_corner_radius_all(6)
	ground.add_theme_stylebox_override("panel", g_sb)
	stage.add_child(ground)

	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cc.add_child(portrait_ctrl)
	stage.add_child(cc)

	stage.add_child(_make_inner_recess_border(Color(0.18, 0.09, 0.05, 0.30)))
	return frame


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
	btn.custom_minimum_size = Vector2(0, 38)
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())

	var mc := MarginContainer.new()
	mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mc.add_theme_constant_override("margin_left", 8)
	mc.add_theme_constant_override("margin_right", 8)
	mc.add_theme_constant_override("margin_top", 3)
	mc.add_theme_constant_override("margin_bottom", 3)
	btn.add_child(mc)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mc.add_child(row)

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

	btn.button_down.connect(func() -> void:
		mc.add_theme_constant_override("margin_top", 4)
		mc.add_theme_constant_override("margin_bottom", 2)
	)
	btn.button_up.connect(func() -> void:
		mc.add_theme_constant_override("margin_top", 3)
		mc.add_theme_constant_override("margin_bottom", 3)
	)
	btn.set_meta("season_label", lbl)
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
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.86, 0.45))
	btn.add_theme_constant_override("outline_size", 1)
	btn.add_theme_stylebox_override("normal", _make_scroll_button_style("normal", true, pad_x, 6))
	btn.add_theme_stylebox_override("hover", _make_scroll_button_style("hover", true, pad_x, 6))
	var p_sb := _make_scroll_button_style("pressed", true, pad_x, 6)
	p_sb.content_margin_top += 1
	p_sb.content_margin_bottom = maxf(5.0, p_sb.content_margin_bottom - 1.0)
	btn.add_theme_stylebox_override("pressed", p_sb)
	btn.add_theme_stylebox_override("disabled", _make_scroll_button_style("disabled", true, pad_x, 6))
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())
	return btn


func _make_carved_icon_button(
	label_text: String,
	icon_tex: Texture2D,
	font_size: int = 14,
	min_size: Vector2 = Vector2(140, 40),
	compact: bool = false,
	golden_glaze: bool = false
) -> Button:
	var btn := Button.new()
	btn.text = ""
	btn.custom_minimum_size = min_size
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())

	var tint := Color(1.06, 0.97, 0.76, 1.0) if golden_glaze else Color.WHITE
	var hover_tint := Color(1.09, 1.01, 0.82, 1.0) if golden_glaze else Color.WHITE
	var pad_x := 10 if compact else 24
	btn.add_theme_stylebox_override("normal", _make_scroll_button_style("normal", compact, pad_x, 6, tint))
	btn.add_theme_stylebox_override("hover", _make_scroll_button_style("hover", compact, pad_x, 6, hover_tint))
	btn.add_theme_stylebox_override("pressed", _make_scroll_button_style("pressed", compact, pad_x, 6, tint))
	btn.add_theme_stylebox_override("disabled", _make_scroll_button_style("normal", compact, pad_x, 6, Color(0.92, 0.87, 0.78, 0.90)))

	var mc := MarginContainer.new()
	mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mc.add_theme_constant_override("margin_left", 10 if compact else 24)
	mc.add_theme_constant_override("margin_right", 10 if compact else 24)
	mc.add_theme_constant_override("margin_top", 4)
	mc.add_theme_constant_override("margin_bottom", 4)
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
	lbl.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.86, 0.50))
	lbl.add_theme_constant_override("outline_size", 1)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(lbl)

	btn.button_down.connect(func() -> void:
		mc.add_theme_constant_override("margin_top", 5)
		mc.add_theme_constant_override("margin_bottom", 3)
	)
	btn.button_up.connect(func() -> void:
		mc.add_theme_constant_override("margin_top", 4)
		mc.add_theme_constant_override("margin_bottom", 4)
	)

	btn.set_meta("it_icon", ico)
	btn.set_meta("it_label", lbl)
	btn.set_meta("it_base_font_size", font_size)
	return btn


func _set_carved_icon_button(btn: Button, label_text: String, icon_tex: Texture2D) -> void:
	if btn == null:
		return
	if btn.has_meta("it_label"):
		var lbl := btn.get_meta("it_label") as Label
		if lbl != null:
			lbl.text = label_text
			var base_sz: int = int(btn.get_meta("it_base_font_size", 14))
			lbl.add_theme_font_size_override("font_size", base_sz - 1 if label_text.length() > 36 else base_sz)
			lbl.add_theme_color_override("font_color", Color(0.32, 0.22, 0.14, 0.90) if btn.disabled else PopuhovoTheme.INK_DARK)
	if btn.has_meta("it_icon"):
		var ico := btn.get_meta("it_icon") as TextureRect
		if ico != null:
			ico.texture = icon_tex
			ico.visible = (icon_tex != null)
			ico.modulate = Color(1.0, 1.0, 1.0, 0.85) if btn.disabled else Color.WHITE


func _style_mode_tab_button(btn: Button, active: bool) -> void:
	if btn == null:
		return
	if active:
		btn.add_theme_stylebox_override("normal", _make_darkpill_style("normal", 0, 0))
		btn.add_theme_stylebox_override("hover", _make_darkpill_style("hover", 0, 0))
		btn.add_theme_stylebox_override("pressed", _make_darkpill_style("pressed", 0, 0))
		btn.add_theme_stylebox_override("disabled", _make_darkpill_style("normal", 0, 0))
	else:
		btn.add_theme_stylebox_override("normal", _make_scroll_button_style("normal", true, 8, 5))
		btn.add_theme_stylebox_override("hover", _make_scroll_button_style("hover", true, 8, 5))
		btn.add_theme_stylebox_override("pressed", _make_scroll_button_style("pressed", true, 8, 5))
		btn.add_theme_stylebox_override("disabled", _make_scroll_button_style("disabled", true, 8, 5))

	if btn.has_meta("it_label"):
		var lbl := btn.get_meta("it_label") as Label
		if lbl != null:
			lbl.add_theme_color_override("font_color", PopuhovoTheme.GOLD_ACCENT if active else PopuhovoTheme.INK_DARK)
			lbl.add_theme_color_override(
				"font_outline_color",
				Color(0.10, 0.04, 0.01, 0.90) if active else Color(1.0, 0.96, 0.86, 0.45)
			)
			lbl.add_theme_constant_override("outline_size", 1)


func _make_badge_pill(
	text: String,
	bg: Color,
	border: Color,
	text_col: Color,
	font_size: int = 11,
	with_shadow: bool = false
) -> PanelContainer:
	var pill := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	if with_shadow:
		sb.shadow_color = Color(0.06, 0.03, 0.01, 0.50)
		sb.shadow_size = 2
		sb.shadow_offset = Vector2(0, 1)
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	pill.add_theme_stylebox_override("panel", sb)

	var lbl := PopuhovoTheme.make_label(text, font_size, text_col, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_child(lbl)
	return pill


func _load_tex_safe(path: String, fallback: Texture2D = null) -> Texture2D:
	if path.is_empty():
		return fallback
	if _tex_cache.has(path):
		var cached: Texture2D = _tex_cache.get(path, null) as Texture2D
		return cached if cached != null else fallback
	if ResourceLoader.exists(path):
		var loaded: Texture2D = load(path) as Texture2D
		if loaded != null:
			_tex_cache[path] = loaded
			return loaded
	var abs_path: String = ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_path):
		var img: Image = Image.load_from_file(abs_path)
		if img != null and not img.is_empty():
			var itex: ImageTexture = ImageTexture.create_from_image(img)
			if itex != null:
				_tex_cache[path] = itex
				return itex
	return fallback


func _get_tight_portrait_tex(res_path: String, fallback: Texture2D = null) -> Texture2D:
	if res_path.is_empty():
		return fallback
	if _tight_portrait_cache.has(res_path):
		var cached: Texture2D = _tight_portrait_cache.get(res_path, null) as Texture2D
		return cached if cached != null else fallback
	var base_tex: Texture2D = _load_tex_safe(res_path, fallback)
	if base_tex == null:
		return fallback
	var img: Image = base_tex.get_image()
	if img == null or img.is_empty():
		_tight_portrait_cache[res_path] = base_tex
		return base_tex
	var used: Rect2i = img.get_used_rect()
	if used.size.x <= 0 or used.size.y <= 0:
		_tight_portrait_cache[res_path] = base_tex
		return base_tex
	var w: int = img.get_width()
	var h: int = img.get_height()
	var x0: int = maxi(0, used.position.x - 1)
	var y0: int = maxi(0, used.position.y - 1)
	var x1: int = mini(w, used.position.x + used.size.x + 1)
	var y1: int = mini(h, used.position.y + used.size.y + 1)
	var atlas := AtlasTexture.new()
	atlas.atlas = base_tex
	atlas.region = Rect2(float(x0), float(y0), float(x1 - x0), float(y1 - y0))
	atlas.filter_clip = true
	_tight_portrait_cache[res_path] = atlas
	return atlas


func _get_festival_card_tex(fest_id: String) -> Texture2D:
	if fest_id.is_empty():
		return null
	return _load_tex_safe("%scal_fest_%s.png" % [CAL_CARDS_DIR, fest_id], null)


func _get_quiet_sequence_index(season_id: String, target_day: int) -> int:
	var seq: int = 0
	for d in range(1, target_day + 1):
		var f: Dictionary = DataRegistry.get_festival_for_date(season_id, d)
		var b: Array[Dictionary] = DataRegistry.get_birthdays_for_date(season_id, d)
		if f.is_empty() and b.is_empty():
			seq += 1
	return maxi(1, seq)


func _get_quiet_card_tex(season_id: String, quiet_seq: int) -> Texture2D:
	var variant: int = 1 if (quiet_seq % 2 == 1) else 2
	var primary: Texture2D = _load_tex_safe("%scal_quiet_%s_%d.png" % [CAL_CARDS_DIR, season_id, variant], null)
	if primary != null:
		return primary
	return _load_tex_safe("%scal_quiet_%s_%d.png" % [CAL_CARDS_DIR, season_id, 3 - variant], null)


func _get_birthday_bg_tex(season_id: String, is_player_bday: bool) -> Texture2D:
	if is_player_bday:
		var royal: Texture2D = _load_tex_safe("%scal_bday_bg_royal.png" % CAL_CARDS_DIR, null)
		if royal != null:
			return royal
	return _load_tex_safe("%scal_bday_bg_%s.png" % [CAL_CARDS_DIR, season_id], null)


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


func _get_season_banner(sid: String) -> Texture2D:
	match sid:
		"spring":
			return TEX_BANNER_SPRING
		"summer":
			return TEX_BANNER_SUMMER
		"autumn":
			return TEX_BANNER_AUTUMN
		"winter":
			return TEX_BANNER_WINTER
	return TEX_BANNER_SUMMER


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


func _get_wrap_frame_kind(wrap_style: String, is_active: bool) -> String:
	if is_active:
		return "today"
	match wrap_style:
		"wrap_berry_bow":
			return "birthday"
		"wrap_moss_ribbon":
			return "normal"
		"wrap_frost_silk":
			return "normal"
		"wrap_royal_gold":
			return "festival"
	return "normal"


func _get_wrap_frame_tint(wrap_style: String, is_active: bool) -> Color:
	if is_active:
		return Color(1.04, 1.01, 0.94, 1.0)
	if wrap_style == "wrap_frost_silk":
		return Color(0.92, 0.97, 1.05, 1.0)
	return Color.WHITE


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
