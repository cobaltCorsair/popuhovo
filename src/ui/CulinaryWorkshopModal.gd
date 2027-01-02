class_name CulinaryWorkshopModal
extends CanvasLayer

## «Кулинарная мастерская Попухово» — Unified Royal Storybook 16-bit culinary hub modal:
##   Tab 0: «Пекарня»         -> BakeryInteractiveTab (custom cake builder + 6 recipes)
##   Tab 1: «Мороженое»       -> IceCreamParlorTab (snow sundae parlor & guest orders)
##   Tab 2: «Варенье и Каша»  -> JamAndSolarTab (copper jam basin, solar dryer, morning porridge)
##   Tab 3: «На зиму»         -> WinterPantryTab (underground root cellar & winter canning)
##   Tab 4: «Дегустации»      -> Tasting Book (canonical villagers) & Nest Treat Table

const BASE_MODAL_SIZE: Vector2 = Vector2(980.0, 612.0)

const BakeryTabScript: Script = preload("res://src/ui/BakeryInteractiveTab.gd")
const IceCreamTabScript: Script = preload("res://src/ui/IceCreamParlorTab.gd")
const JamTabScript: Script = preload("res://src/ui/JamAndSolarTab.gd")
const WinterPantryTabScript: Script = preload("res://src/ui/WinterPantryTab.gd")

const INK_WARM := Color("#4D2D15")

const PATH_BANNER_BG := "res://assets/original/ui/museum_wing_banner_bg.png"
const PATH_CARD_WOOD := "res://assets/original/ui/ui_card_frame_wood.png"
const PATH_CARD_GOLD := "res://assets/original/ui/ui_card_frame_gold.png"
const PATH_CARD_ROYAL := "res://assets/original/ui/ui_card_frame_royal.png"
const PATH_PORTRAIT_FRAME_GOLD := "res://assets/original/ui/ui_flock_portrait_frame_gold.png"
const PATH_BTN_GOLD_NORMAL := "res://assets/original/ui/museum_btn_gold_normal.png"
const PATH_BTN_GOLD_HOVER := "res://assets/original/ui/museum_btn_gold_hover.png"
const PATH_BTN_PARCH_NORMAL := "res://assets/original/ui/ui_btn_parchment_normal.png"
const PATH_BTN_PARCH_HOVER := "res://assets/original/ui/ui_btn_parchment_hover.png"

const PATH_ICON_CAKE := "res://assets/original/icons/dish_strawberry_cake.png"
const PATH_ICON_ICECREAM := "res://assets/original/icons/dish_snow_icecream.png"
const PATH_ICON_JAM := "res://assets/original/icons/dish_berry_jam.png"
const PATH_ICON_WINTER_PANTRY := "res://assets/original/icons/icon_winter_pantry_jars.png"
const PATH_ICON_TASTING := "res://assets/original/icons/icon_nest_guest_tea.png"
const PATH_DEFAULT_PORTRAIT := "res://assets/original/ui/portrait_snezhik.png"

const PARCHMENT_PORTRAIT_BG := Color("#F6EBD4")
const PORTRAIT_MEDALLION_BG := Color("#EAD7B4")
const PORTRAIT_MEDALLION_BORDER := Color("#9E6E28")

const TAB_TITLES: Array[String] = [
	"Пекарня",
	"Мороженое",
	"Варенье и Каша",
	"На зиму",
	"Дегустации",
]

const TAB_ICONS: Array[String] = [
	PATH_ICON_CAKE,
	PATH_ICON_ICECREAM,
	PATH_ICON_JAM,
	PATH_ICON_WINTER_PANTRY,
	PATH_ICON_TASTING,
]

const CULINARY_DISH_IDS: Array[String] = [
	"custom_royal_cake",
	"snezhinka_sundae",
	"amber_berry_jam",
	"solar_dried_mix",
	"morning_milk_porridge",
	"autumn_savory_jelly",
	"cellar_potatoes_shrooms",
	"frosted_winter_berries",
	"berry_pie",
	"strawberry_cake",
	"berry_pancakes",
	"frost_cookie",
	"warm_bun",
	"mushroom_pie",
	"snow_icecream",
	"berry_jam",
	"maslenitsa_blini",
	"birthday_cake",
	"aurora_tea",
]

var _tex_cache: Dictionary = {}
var _root_ctrl: Control
var _scrim: ColorRect
var _why_banner: PanelContainer
var _book: PanelContainer

var _stats_pill_lbl: Label
var _tab_buttons: Array[Button] = []
var _tab_panels: Array[Control] = []
var _active_tab: int = 0

var _bakery_tab: MarginContainer
var _icecream_tab: MarginContainer
var _jam_tab: MarginContainer
var _winter_pantry_tab: Control
var _tasting_tab_root: Control

# Tab 3 («Книга дегустаций и Стол угощений») state & widgets
var _selected_dish_id: String = "custom_royal_cake"
var _last_tasting_result: Dictionary = {}

var _nest_table_card: PanelContainer
var _nest_table_servings_pill: Label
var _nest_table_icon: TextureRect
var _nest_table_title_lbl: Label
var _nest_table_meta_lbl: Label

var _pantry_scroll: ScrollContainer
var _pantry_rows: Dictionary = {}  # dish_id -> {panel, title_lbl, stars_lbl, count_lbl}
var _place_table_btn: Button

var _reaction_portrait_img: TextureRect
var _reaction_title_lbl: Label
var _reaction_reward_pill: PanelContainer
var _reaction_reward_lbl: Label
var _reaction_quote_lbl: Label

var _tasters_scroll: ScrollContainer
var _taster_cards: Array[Dictionary] = []  # [{id, taster, panel, stamps_lbl, fav_lbl, taste_btn}]


# ==============================================================================
# LIFECYCLE
# ==============================================================================

func _init() -> void:
	name = "CulinaryWorkshopModal"
	layer = 24
	visible = false


func _ready() -> void:
	layer = 24
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()

	if not EventBus.culinary_kitchen_requested.is_connected(open_modal):
		EventBus.culinary_kitchen_requested.connect(open_modal)
	if not EventBus.culinary_updated.is_connected(_on_culinary_updated):
		EventBus.culinary_updated.connect(_on_culinary_updated)
	if not EventBus.winter_pantry_updated.is_connected(_on_winter_pantry_updated):
		EventBus.winter_pantry_updated.connect(_on_winter_pantry_updated)
	if not EventBus.nest_treat_table_changed.is_connected(_on_culinary_updated):
		EventBus.nest_treat_table_changed.connect(_on_culinary_updated)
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
	if EventBus.culinary_kitchen_requested.is_connected(open_modal):
		EventBus.culinary_kitchen_requested.disconnect(open_modal)
	if EventBus.culinary_updated.is_connected(_on_culinary_updated):
		EventBus.culinary_updated.disconnect(_on_culinary_updated)
	if EventBus.winter_pantry_updated.is_connected(_on_winter_pantry_updated):
		EventBus.winter_pantry_updated.disconnect(_on_winter_pantry_updated)
	if EventBus.nest_treat_table_changed.is_connected(_on_culinary_updated):
		EventBus.nest_treat_table_changed.disconnect(_on_culinary_updated)
	if EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.disconnect(close_modal)
	if EventBus.game_loaded.is_connected(_on_state_reset):
		EventBus.game_loaded.disconnect(_on_state_reset)
	if EventBus.new_game_started.is_connected(_on_state_reset):
		EventBus.new_game_started.disconnect(_on_state_reset)
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_sync_layout):
		vp.size_changed.disconnect(_sync_layout)


# ==============================================================================
# PUBLIC API
# ==============================================================================

func is_modal_open() -> bool:
	return visible


func open_modal(tab_idx: int = 0) -> void:
	var was_open: bool = visible
	visible = true
	if not was_open and AudioSystem != null and AudioSystem.has_method("play_page_turn"):
		AudioSystem.play_page_turn()
	_sync_layout()
	PopuhovoTheme.sync_why_tip_banner(_why_banner, "why_culinary")
	_ensure_best_selected_dish()
	select_tab(tab_idx)
	_refresh_header_stats()
	_refresh_tasting_tab()
	EventBus.ui_modal_changed.emit(true)


func close_modal() -> void:
	if not visible:
		return
	if _icecream_tab != null and _icecream_tab.has_method("handle_action_key"):
		_icecream_tab.call("handle_action_key", false)
	visible = false
	if AudioSystem != null and AudioSystem.has_method("play_ui_click"):
		AudioSystem.play_ui_click()
	var ui_layer: Node = _find_ui_layer()
	if ui_layer != null:
		PopuhovoTheme.sync_modal_lock(ui_layer)
	else:
		EventBus.ui_modal_changed.emit(false)


func select_tab(tab_idx: int) -> void:
	var clamped: int = clampi(tab_idx, 0, TAB_TITLES.size() - 1)
	if _active_tab == 1 and clamped != 1 and _icecream_tab != null and _icecream_tab.has_method("handle_action_key"):
		_icecream_tab.call("handle_action_key", false)
	_active_tab = clamped

	for i: int in range(_tab_panels.size()):
		if _tab_panels[i] != null:
			_tab_panels[i].visible = (i == _active_tab)

	for i: int in range(_tab_buttons.size()):
		var btn: Button = _tab_buttons[i]
		if btn == null:
			continue
		if i == _active_tab:
			_style_gold_button(btn, 13, Vector2(138.0, 38.0))
		else:
			_style_parchment_button(btn, 13, Vector2(138.0, 38.0))

	if _active_tab == 0 and _bakery_tab != null and _bakery_tab.has_method("refresh_tab"):
		_bakery_tab.call("refresh_tab")
	elif _active_tab == 1 and _icecream_tab != null and _icecream_tab.has_method("refresh_tab"):
		_icecream_tab.call("refresh_tab")
	elif _active_tab == 2 and _jam_tab != null and _jam_tab.has_method("refresh_tab"):
		_jam_tab.call("refresh_tab")
	elif _active_tab == 3 and _winter_pantry_tab != null and _winter_pantry_tab.has_method("open_and_refresh"):
		_winter_pantry_tab.call("open_and_refresh")
	elif _active_tab == 4:
		_ensure_best_selected_dish()
		_refresh_tasting_tab()


func _find_ui_layer() -> Node:
	var p: Node = get_parent()
	if p != null and p.name == "UILayer":
		return p
	var tree: SceneTree = get_tree()
	if tree != null and tree.root != null:
		return tree.root.get_node_or_null("Main/UILayer")
	return null


func _on_state_reset() -> void:
	_last_tasting_result = {}
	_selected_dish_id = "custom_royal_cake"
	if visible:
		_refresh_header_stats()
		_refresh_tasting_tab()
		if _bakery_tab != null and _bakery_tab.has_method("refresh_tab"):
			_bakery_tab.call("refresh_tab")
		if _icecream_tab != null and _icecream_tab.has_method("refresh_tab"):
			_icecream_tab.call("refresh_tab")
		if _jam_tab != null and _jam_tab.has_method("refresh_tab"):
			_jam_tab.call("refresh_tab")
		if _winter_pantry_tab != null and _winter_pantry_tab.has_method("open_and_refresh"):
			_winter_pantry_tab.call("open_and_refresh")


func _on_culinary_updated() -> void:
	if not visible:
		return
	_refresh_header_stats()
	_refresh_tasting_tab()


func _on_winter_pantry_updated() -> void:
	if not visible:
		return
	_refresh_header_stats()
	if _winter_pantry_tab != null and _winter_pantry_tab.has_method("open_and_refresh"):
		var busy: bool = _winter_pantry_tab.has_method("is_busy") and bool(_winter_pantry_tab.call("is_busy"))
		if not busy:
			_winter_pantry_tab.call("open_and_refresh")
	_refresh_tasting_tab()


func _on_tab_dish_crafted(result: Dictionary) -> void:
	var item_id: String = str(result.get("item_id", result.get("dish_id", "")))
	if not item_id.is_empty() and CULINARY_DISH_IDS.has(item_id):
		_selected_dish_id = item_id
	_refresh_header_stats()
	_refresh_tasting_tab()


func _sync_layout() -> void:
	if _book == null:
		return
	var vp: Viewport = get_viewport()
	if vp == null:
		return
	var vp_size: Vector2 = vp.get_visible_rect().size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		return
	var target_w: float = minf(BASE_MODAL_SIZE.x, maxf(860.0, vp_size.x - 36.0))
	var target_h: float = minf(BASE_MODAL_SIZE.y, maxf(540.0, vp_size.y - 36.0))
	_book.custom_minimum_size = Vector2(target_w, target_h)
	_book.size = Vector2(target_w, target_h)


# ==============================================================================
# INPUT ROUTING (ESC, SPACE PRESS & RELEASE, SCROLL)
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
		if ke.keycode == KEY_SPACE:
			if _active_tab == 1 and _icecream_tab != null and _icecream_tab.has_method("handle_action_key"):
				if ke.pressed and not ke.echo:
					if bool(_icecream_tab.call("handle_action_key", true)):
						get_viewport().set_input_as_handled()
						return
				elif not ke.pressed:
					if bool(_icecream_tab.call("handle_action_key", false)):
						get_viewport().set_input_as_handled()
						return
				else:
					get_viewport().set_input_as_handled()
					return
			elif ke.pressed and not ke.echo:
				if _active_tab == 0 and _bakery_tab != null and _bakery_tab.has_method("handle_action_key"):
					if bool(_bakery_tab.call("handle_action_key")):
						get_viewport().set_input_as_handled()
						return
				elif _active_tab == 2 and _jam_tab != null and _jam_tab.has_method("handle_action_key"):
					if bool(_jam_tab.call("handle_action_key")):
						get_viewport().set_input_as_handled()
						return
				elif _active_tab == 3 and _winter_pantry_tab != null and _winter_pantry_tab.has_method("handle_space_action"):
					if bool(_winter_pantry_tab.call("handle_space_action")):
						get_viewport().set_input_as_handled()
						return
	elif _active_tab == 4 and (event is InputEventMouseButton or event is InputEventPanGesture):
		var vp: Viewport = get_viewport()
		if vp != null:
			var mpos: Vector2 = vp.get_mouse_position()
			if _pantry_scroll != null and _pantry_scroll.get_global_rect().has_point(mpos):
				if PopuhovoTheme.handle_scroll_input(_pantry_scroll, event, 84.0, false):
					vp.set_input_as_handled()
					return
			if _tasters_scroll != null and _tasters_scroll.get_global_rect().has_point(mpos):
				if PopuhovoTheme.handle_scroll_input(_tasters_scroll, event, 92.0, false):
					vp.set_input_as_handled()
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
# UI CONSTRUCTION (980x612 ROYAL STORYBOOK HUB, 936x466 TAB AREA)
# ==============================================================================

func _build_ui() -> void:
	_root_ctrl = Control.new()
	_root_ctrl.name = "CulinaryWorkshopRoot"
	_root_ctrl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root_ctrl.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root_ctrl)

	_scrim = ColorRect.new()
	_scrim.name = "BackdropScrim"
	_scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_scrim.color = Color(0.04, 0.02, 0.015, 0.72)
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
	_book.name = "CulinaryWorkshopBook"
	_book.custom_minimum_size = BASE_MODAL_SIZE
	_book.mouse_filter = Control.MOUSE_FILTER_STOP
	_book.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_book.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(22, 16))
	center.add_child(_book)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 5)
	_book.add_child(root_vbox)

	# 1. Header Banner (60px)
	root_vbox.add_child(_build_header_banner())

	_why_banner = PopuhovoTheme.make_why_tip_banner(
		"why_culinary",
		"Кулинарная мастерская",
		"Готовь выпечку, мороженое и варенье на зиму: угощения дают долгие бонусы, радуют друзей в подарках и хорошо продаются на ярмарке."
	)
	root_vbox.add_child(_why_banner)

	# 2. 5-Tab Navigation Row (38px)
	root_vbox.add_child(_build_tab_bar())

	# 3. Main Content Host (936x466 — fits all 5 tabs cleanly with zero clipping!)
	var content_host := Control.new()
	content_host.name = "TabContentHost"
	content_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_host.mouse_filter = Control.MOUSE_FILTER_PASS
	root_vbox.add_child(content_host)

	_bakery_tab = BakeryTabScript.new() as MarginContainer
	_bakery_tab.name = "BakeryInteractiveTab"
	_bakery_tab.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if _bakery_tab.has_signal("dish_baked"):
		_bakery_tab.connect("dish_baked", _on_tab_dish_crafted)
	content_host.add_child(_bakery_tab)

	_icecream_tab = IceCreamTabScript.new() as MarginContainer
	_icecream_tab.name = "IceCreamParlorTab"
	_icecream_tab.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if _icecream_tab.has_signal("sundae_crafted"):
		_icecream_tab.connect("sundae_crafted", _on_tab_dish_crafted)
	content_host.add_child(_icecream_tab)

	_jam_tab = JamTabScript.new() as MarginContainer
	_jam_tab.name = "JamAndSolarTab"
	_jam_tab.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if _jam_tab.has_signal("treat_cooked"):
		_jam_tab.connect("treat_cooked", _on_tab_dish_crafted)
	content_host.add_child(_jam_tab)

	_winter_pantry_tab = WinterPantryTabScript.new() as Control
	_winter_pantry_tab.name = "WinterPantryTab"
	_winter_pantry_tab.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content_host.add_child(_winter_pantry_tab)

	_tasting_tab_root = _build_tasting_book_tab()
	_tasting_tab_root.name = "TastingBookTab"
	_tasting_tab_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content_host.add_child(_tasting_tab_root)

	_tab_panels = [_bakery_tab, _icecream_tab, _jam_tab, _winter_pantry_tab, _tasting_tab_root]
	select_tab(0)
	_refresh_header_stats()
	_refresh_tasting_tab()


func _build_header_banner() -> PanelContainer:
	var banner := PanelContainer.new()
	banner.custom_minimum_size = Vector2(0.0, 60.0)
	banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	banner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var t_bg: Texture2D = _get_tex(PATH_BANNER_BG)
	if t_bg != null:
		banner.add_theme_stylebox_override("panel", _make_9slice(t_bg, 18, 18, 14, 14, 14, 14, 7, 7))
	else:
		banner.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(14, 7))

	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_theme_constant_override("separation", 10)
	banner.add_child(row)

	# Crisp 16-bit cake emblem over warm tinted medallion
	var ico_box := PanelContainer.new()
	ico_box.custom_minimum_size = Vector2(44.0, 44.0)
	ico_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ico_box.add_theme_stylebox_override("panel", _make_inset_box(PORTRAIT_MEDALLION_BG, PORTRAIT_MEDALLION_BORDER, 4, 4, 8, 2))
	row.add_child(ico_box)

	var ico_rect := TextureRect.new()
	ico_rect.texture = _get_tex(PATH_ICON_CAKE)
	ico_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico_rect.custom_minimum_size = Vector2(34.0, 34.0)
	ico_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ico_box.add_child(ico_rect)

	# Title
	var title_lbl: Label = PopuhovoTheme.make_label(
		"Кулинарная мастерская Попухово",
		19,
		Color("#FFF7DE"),
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_lbl.clip_text = true
	title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	row.add_child(title_lbl)

	# Compact live stats pill
	var stats_pill := PanelContainer.new()
	stats_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	stats_pill.add_theme_stylebox_override("panel", _make_inset_box(Color(0.16, 0.08, 0.04, 0.88), Color("#DDA94B"), 10, 5, 8))
	row.add_child(stats_pill)

	_stats_pill_lbl = PopuhovoTheme.make_label(
		"Блюд: 0 · Зима: 0% · Штампов: 0",
		12,
		Color("#FFE482"),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	stats_pill.add_child(_stats_pill_lbl)

	# Riveted parchment Close button
	var close_btn := Button.new()
	close_btn.text = "Закрыть [Esc]"
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_style_parchment_button(close_btn, 12, Vector2(122.0, 36.0))
	close_btn.pressed.connect(close_modal)
	row.add_child(close_btn)

	return banner


func _build_tab_bar() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 6)
	_tab_buttons.clear()

	for i: int in range(TAB_TITLES.size()):
		var btn := Button.new()
		btn.text = TAB_TITLES[i]
		btn.icon = _get_tex(TAB_ICONS[i])
		btn.expand_icon = true
		btn.add_theme_constant_override("icon_max_width", 22)
		btn.add_theme_constant_override("h_separation", 6)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_parchment_button(btn, 13, Vector2(138.0, 38.0))
		var idx_cap: int = i
		btn.pressed.connect(func() -> void:
			if AudioSystem != null and AudioSystem.has_method("play_ui_click"):
				AudioSystem.play_ui_click()
			select_tab(idx_cap)
		)
		row.add_child(btn)
		_tab_buttons.append(btn)

	return row


# ==============================================================================
# TAB 3: «Книга дегустаций и Стол угощений» (930x456, ZERO CLIPPING)
# ==============================================================================

func _build_tasting_book_tab() -> Control:
	var root_hbox := HBoxContainer.new()
	root_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_hbox.add_theme_constant_override("separation", 12)

	# ------------------------------------------------------------------
	# LEFT COLUMN (~370px): Nest Treat Table + Scrollable Dish Pantry + Place Button
	# ------------------------------------------------------------------
	var left_col := VBoxContainer.new()
	left_col.custom_minimum_size = Vector2(370.0, 0.0)
	left_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_col.add_theme_constant_override("separation", 8)
	root_hbox.add_child(left_col)

	# 1. Compact «Стол угощений в гнёздышке» banner card
	_nest_table_card = PanelContainer.new()
	_nest_table_card.custom_minimum_size = Vector2(370.0, 92.0)
	_nest_table_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_nest_table_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_nest_table_card.add_theme_stylebox_override("panel", _make_card_style(PATH_CARD_WOOD, 11, 11, 8, 8))
	left_col.add_child(_nest_table_card)

	var nt_vbox := VBoxContainer.new()
	nt_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nt_vbox.add_theme_constant_override("separation", 5)
	_nest_table_card.add_child(nt_vbox)

	var nt_hdr := HBoxContainer.new()
	nt_hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nt_hdr.add_theme_constant_override("separation", 6)
	nt_vbox.add_child(nt_hdr)

	var nt_heading: Label = PopuhovoTheme.make_label(
		"Стол угощений в гнёздышке",
		13,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	nt_heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nt_hdr.add_child(nt_heading)

	var nt_pill_wrap := PanelContainer.new()
	nt_pill_wrap.add_theme_stylebox_override("panel", _make_inset_box(Color("#efe0bc"), Color("#c3974d"), 7, 2, 5))
	nt_hdr.add_child(nt_pill_wrap)

	_nest_table_servings_pill = PopuhovoTheme.make_label("Пуст", 11, INK_WARM, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	nt_pill_wrap.add_child(_nest_table_servings_pill)

	var nt_body := HBoxContainer.new()
	nt_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nt_body.add_theme_constant_override("separation", 8)
	nt_vbox.add_child(nt_body)

	var nt_ico_bg := PanelContainer.new()
	nt_ico_bg.custom_minimum_size = Vector2(44.0, 44.0)
	nt_ico_bg.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	nt_ico_bg.add_theme_stylebox_override("panel", _make_inset_box(PORTRAIT_MEDALLION_BG, PORTRAIT_MEDALLION_BORDER, 4, 4, 6))
	nt_body.add_child(nt_ico_bg)

	_nest_table_icon = TextureRect.new()
	_nest_table_icon.texture = _get_tex(PATH_ICON_TASTING)
	_nest_table_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_nest_table_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_nest_table_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_nest_table_icon.custom_minimum_size = Vector2(34.0, 34.0)
	_nest_table_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nt_ico_bg.add_child(_nest_table_icon)

	var nt_text_col := VBoxContainer.new()
	nt_text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nt_text_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	nt_text_col.add_theme_constant_override("separation", 2)
	nt_body.add_child(nt_text_col)

	_nest_table_title_lbl = PopuhovoTheme.make_label(
		"Стол пока пуст",
		12,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_nest_table_title_lbl.clip_text = true
	_nest_table_title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	nt_text_col.add_child(_nest_table_title_lbl)

	_nest_table_meta_lbl = PopuhovoTheme.make_label(
		"Выбери угощение ниже и поставь его дома!",
		11,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT,
		false
	)
	_nest_table_meta_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nt_text_col.add_child(_nest_table_meta_lbl)

	# 2. Scrollable Dish Pantry List
	var pantry_card := PanelContainer.new()
	pantry_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pantry_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pantry_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pantry_card.add_theme_stylebox_override("panel", _make_card_style(PATH_CARD_WOOD, 10, 10, 8, 8))
	left_col.add_child(pantry_card)

	var pantry_vbox := VBoxContainer.new()
	pantry_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pantry_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pantry_vbox.add_theme_constant_override("separation", 5)
	pantry_card.add_child(pantry_vbox)

	var pantry_hdr := HBoxContainer.new()
	pantry_hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pantry_vbox.add_child(pantry_hdr)

	var p_lbl: Label = PopuhovoTheme.make_label("Кладовая угощений", 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	p_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pantry_hdr.add_child(p_lbl)

	var p_hint: Label = PopuhovoTheme.make_label("Выбери блюдо", 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, false)
	pantry_hdr.add_child(p_hint)

	_pantry_scroll = ScrollContainer.new()
	_pantry_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pantry_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_pantry_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pantry_vbox.add_child(_pantry_scroll)

	var pantry_list := VBoxContainer.new()
	pantry_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pantry_list.add_theme_constant_override("separation", 4)
	PopuhovoTheme.add_scroll_child(_pantry_scroll, pantry_list, 8)

	_pantry_rows.clear()
	for dish_id: String in CULINARY_DISH_IDS:
		var row_entry: Dictionary = _create_pantry_dish_row(dish_id)
		pantry_list.add_child(row_entry["panel"] as Control)
		_pantry_rows[dish_id] = row_entry

	PopuhovoTheme.set_scroll_children_pass(pantry_list)

	# 3. Bottom gilded button: «Поставить на стол в гнезде!»
	_place_table_btn = Button.new()
	_place_table_btn.text = "Поставить на стол в гнезде!"
	_place_table_btn.icon = _get_tex(PATH_ICON_TASTING)
	_place_table_btn.expand_icon = true
	_place_table_btn.add_theme_constant_override("icon_max_width", 20)
	_place_table_btn.add_theme_constant_override("h_separation", 6)
	_place_table_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_gold_button(_place_table_btn, 13, Vector2(0.0, 38.0))
	_place_table_btn.pressed.connect(_on_place_on_nest_table_pressed)
	left_col.add_child(_place_table_btn)

	# ------------------------------------------------------------------
	# RIGHT COLUMN (~550px): Tasting Reaction Banner + 8 Canonical Tasters Grid (2x4)
	# ------------------------------------------------------------------
	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 8)
	root_hbox.add_child(right_col)

	# 1. Top Tasting Reaction Banner (`ui_card_frame_royal.png`)
	var reaction_card := PanelContainer.new()
	reaction_card.custom_minimum_size = Vector2(0.0, 96.0)
	reaction_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reaction_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	reaction_card.add_theme_stylebox_override("panel", _make_card_style(PATH_CARD_ROYAL, 12, 12, 8, 8))
	right_col.add_child(reaction_card)

	var react_hbox := HBoxContainer.new()
	react_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	react_hbox.add_theme_constant_override("separation", 10)
	reaction_card.add_child(react_hbox)

	var react_port_holder: Dictionary = _build_framed_portrait(PATH_DEFAULT_PORTRAIT, 68.0)
	_reaction_portrait_img = react_port_holder["img"] as TextureRect
	react_hbox.add_child(react_port_holder["root"] as Control)

	var react_v := VBoxContainer.new()
	react_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	react_v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	react_v.add_theme_constant_override("separation", 3)
	react_hbox.add_child(react_v)

	var react_top_row := HBoxContainer.new()
	react_top_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	react_top_row.add_theme_constant_override("separation", 6)
	react_v.add_child(react_top_row)

	_reaction_title_lbl = PopuhovoTheme.make_label(
		"Книга дегустаций Попухово",
		14,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_reaction_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_reaction_title_lbl.clip_text = true
	_reaction_title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	react_top_row.add_child(_reaction_title_lbl)

	_reaction_reward_pill = PanelContainer.new()
	_reaction_reward_pill.visible = false
	_reaction_reward_pill.add_theme_stylebox_override("panel", _make_inset_box(Color("#dff3d6"), Color("#569a4e"), 8, 2, 6))
	react_top_row.add_child(_reaction_reward_pill)

	_reaction_reward_lbl = PopuhovoTheme.make_label("", 11, Color("#1d5724"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_reaction_reward_pill.add_child(_reaction_reward_lbl)

	_reaction_quote_lbl = PopuhovoTheme.make_label(
		"Выбери готовое блюдо в кладовой слева и нажми «Угостить!» у любого жителя — собирай вкусные штампики лапок и узнавай любимые угощения друзей!",
		12,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		false
	)
	_reaction_quote_lbl.add_theme_color_override("font_color", INK_WARM)
	_reaction_quote_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	react_v.add_child(_reaction_quote_lbl)

	# 2. Scrollable 8 Canonical Tasters Cards (2 columns x 4 rows)
	_tasters_scroll = ScrollContainer.new()
	_tasters_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tasters_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tasters_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_col.add_child(_tasters_scroll)

	var tasters_grid := GridContainer.new()
	tasters_grid.columns = 2
	tasters_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tasters_grid.add_theme_constant_override("h_separation", 8)
	tasters_grid.add_theme_constant_override("v_separation", 8)
	PopuhovoTheme.add_scroll_child(_tasters_scroll, tasters_grid, 8)

	_taster_cards.clear()
	var tasters: Array[Dictionary] = FluffSystem.get_culinary_tasters()
	for taster: Dictionary in tasters:
		var card_entry: Dictionary = _create_taster_card(taster)
		tasters_grid.add_child(card_entry["panel"] as Control)
		_taster_cards.append(card_entry)

	PopuhovoTheme.set_scroll_children_pass(tasters_grid)
	return root_hbox


func _create_pantry_dish_row(dish_id: String) -> Dictionary:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(0.0, 38.0)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.mouse_filter = Control.MOUSE_FILTER_PASS
	panel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	panel.add_theme_stylebox_override("panel", _make_inset_box(PARCHMENT_PORTRAIT_BG, Color("#c7a268"), 7, 4, 6))

	var did_cap: String = dish_id
	var dish_guide: Dictionary = PopuhovoTheme.build_item_guide_info(dish_id)
	panel.tooltip_text = str(dish_guide.get("full_tooltip", ""))
	panel.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			var mb: InputEventMouseButton = ev as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				_select_dish(did_cap)
			elif mb.pressed and mb.button_index == MOUSE_BUTTON_RIGHT:
				ItemGuidePopup.show_for_item(self, did_cap, get_viewport().get_mouse_position())
				panel.accept_event()
	)

	var hbox := HBoxContainer.new()
	hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_theme_constant_override("separation", 7)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(hbox)

	var idef: Dictionary = DataRegistry.get_item(dish_id)
	var ico_path: String = str(idef.get("icon", PATH_ICON_CAKE))

	var ico := TextureRect.new()
	ico.texture = _get_tex(ico_path)
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.custom_minimum_size = Vector2(26.0, 26.0)
	ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(ico)

	var title_lbl: Label = PopuhovoTheme.make_label(
		_get_dish_title(dish_id),
		12,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_lbl.clip_text = true
	title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(title_lbl)

	var stars_lbl: Label = PopuhovoTheme.make_label(
		"☆☆☆",
		12,
		Color("#9a856b"),
		HORIZONTAL_ALIGNMENT_RIGHT,
		false,
		true
	)
	stars_lbl.custom_minimum_size = Vector2(40.0, 0.0)
	stars_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	stars_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(stars_lbl)

	var count_lbl: Label = PopuhovoTheme.make_label(
		"×0",
		12,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_RIGHT,
		false,
		true
	)
	count_lbl.custom_minimum_size = Vector2(30.0, 0.0)
	count_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	count_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(count_lbl)

	return {
		"panel": panel,
		"title_lbl": title_lbl,
		"stars_lbl": stars_lbl,
		"count_lbl": count_lbl,
	}


func _create_taster_card(taster: Dictionary) -> Dictionary:
	var vid: String = str(taster.get("id", ""))
	var vname: String = str(taster.get("name", vid))
	var vsub: String = str(taster.get("subtitle", ""))
	var vport: String = str(taster.get("portrait", PATH_DEFAULT_PORTRAIT))

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(248.0, 122.0)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panel.add_theme_stylebox_override("panel", _make_card_style(PATH_CARD_WOOD, 9, 9, 8, 8))

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 5)
	panel.add_child(vbox)

	# Top row: Framed portrait over rich warm #EAD7B4 medallion + name/stamps/subtitle
	var top_h := HBoxContainer.new()
	top_h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	top_h.add_theme_constant_override("separation", 8)
	vbox.add_child(top_h)

	var port_holder: Dictionary = _build_framed_portrait(vport, 58.0)
	top_h.add_child(port_holder["root"] as Control)

	var info_v := VBoxContainer.new()
	info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info_v.add_theme_constant_override("separation", 2)
	top_h.add_child(info_v)

	var name_row := HBoxContainer.new()
	name_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_row.add_theme_constant_override("separation", 4)
	info_v.add_child(name_row)

	var name_lbl: Label = PopuhovoTheme.make_label(
		vname,
		13,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_lbl.clip_text = true
	name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_row.add_child(name_lbl)

	var stamp_pill := PanelContainer.new()
	stamp_pill.add_theme_stylebox_override("panel", _make_inset_box(Color("#f2e3c2"), Color("#c79b52"), 5, 1, 5))
	name_row.add_child(stamp_pill)

	var stamps_lbl: Label = PopuhovoTheme.make_label("★ 0", 10, INK_WARM, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	stamp_pill.add_child(stamps_lbl)

	var sub_lbl: Label = PopuhovoTheme.make_label(
		vsub,
		10,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT,
		false
	)
	sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub_lbl.add_theme_constant_override("line_spacing", 0)
	info_v.add_child(sub_lbl)

	# Bottom row: favorite dish hint (clean 2-line wrap, zero truncation) + gilded «Угостить!» button
	var bot_h := HBoxContainer.new()
	bot_h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bot_h.add_theme_constant_override("separation", 6)
	vbox.add_child(bot_h)

	var fav_lbl: Label = PopuhovoTheme.make_label(
		"",
		10,
		Color("#7c4616"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	fav_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fav_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fav_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fav_lbl.add_theme_constant_override("line_spacing", 0)
	bot_h.add_child(fav_lbl)

	var taste_btn := Button.new()
	taste_btn.text = "Угостить!"
	taste_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_style_gold_button(taste_btn, 11, Vector2(82.0, 28.0))
	var vid_cap: String = vid
	taste_btn.pressed.connect(func() -> void:
		_on_taste_with_villager_pressed(vid_cap)
	)
	bot_h.add_child(taste_btn)

	return {
		"id": vid,
		"taster": taster,
		"panel": panel,
		"stamps_lbl": stamps_lbl,
		"fav_lbl": fav_lbl,
		"taste_btn": taste_btn,
	}


func _apply_portrait_framing(img: TextureRect, portrait_path: String) -> void:
	if img == null:
		return
	img.texture = _get_tex(portrait_path)
	img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var lower: String = portrait_path.to_lower()
	var is_bust_portrait: bool = (
		lower.contains("larn")
		or lower.contains("otsi")
		or lower.contains("swamp_master")
		or lower.contains("don_inventor")
		or lower.contains("pirozhochek")
	)
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if is_bust_portrait else TextureRect.STRETCH_KEEP_ASPECT_CENTERED


func _build_framed_portrait(portrait_path: String, size_px: float) -> Dictionary:
	var root := Control.new()
	root.custom_minimum_size = Vector2(size_px, size_px)
	root.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var inset: float = 3.0
	var bg_box := PanelContainer.new()
	bg_box.position = Vector2(inset, inset)
	bg_box.size = Vector2(size_px - inset * 2.0, size_px - inset * 2.0)
	bg_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg_box.add_theme_stylebox_override("panel", _make_inset_box(PORTRAIT_MEDALLION_BG, PORTRAIT_MEDALLION_BORDER, 0, 0, 4, 1))
	root.add_child(bg_box)

	var clip := Control.new()
	clip.position = Vector2(inset + 1.0, inset + 1.0)
	clip.size = Vector2(size_px - (inset + 1.0) * 2.0, size_px - (inset + 1.0) * 2.0)
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(clip)

	var img := TextureRect.new()
	img.position = Vector2(-1.0, -1.0)
	img.size = clip.size + Vector2(2.0, 2.0)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_apply_portrait_framing(img, portrait_path)
	clip.add_child(img)

	var frame := NinePatchRect.new()
	frame.texture = _get_tex(PATH_PORTRAIT_FRAME_GOLD)
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.patch_margin_left = 14
	frame.patch_margin_right = 14
	frame.patch_margin_top = 14
	frame.patch_margin_bottom = 14
	frame.axis_stretch_horizontal = NinePatchRect.AXIS_STRETCH_MODE_TILE
	frame.axis_stretch_vertical = NinePatchRect.AXIS_STRETCH_MODE_TILE
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(frame)

	return {"root": root, "img": img}


# ==============================================================================
# TAB 3 ACTIONS & LIVE REFRESH
# ==============================================================================

func _select_dish(dish_id: String) -> void:
	if not CULINARY_DISH_IDS.has(dish_id):
		return
	_selected_dish_id = dish_id
	if AudioSystem != null and AudioSystem.has_method("play_ui_click"):
		AudioSystem.play_ui_click()
	_refresh_tasting_tab()


func _ensure_best_selected_dish() -> void:
	if not _selected_dish_id.is_empty() and FluffSystem.get_item_count(_selected_dish_id) > 0:
		return
	for did: String in CULINARY_DISH_IDS:
		if FluffSystem.get_item_count(did) > 0:
			_selected_dish_id = did
			return
	if _selected_dish_id.is_empty():
		_selected_dish_id = CULINARY_DISH_IDS[0]


func _on_place_on_nest_table_pressed() -> void:
	if _selected_dish_id.is_empty() or FluffSystem.get_item_count(_selected_dish_id) <= 0:
		if EventBus != null:
			EventBus.toast_message.emit("В корзинке пока нет этого блюда — приготовь его на соседней вкладке!")
		return

	var dish_title: String = _get_dish_title(_selected_dish_id)
	var custom_spec: Dictionary = {}
	if _selected_dish_id == "custom_royal_cake":
		custom_spec = FluffSystem.custom_cake_spec.duplicate(true)

	var ok: bool = FluffSystem.place_treat_on_nest_table(_selected_dish_id, dish_title, custom_spec)
	if ok:
		if AudioSystem != null and AudioSystem.has_method("play_nest_guest_bell"):
			AudioSystem.play_nest_guest_bell()
		elif AudioSystem != null and AudioSystem.has_method("play_celebrate_chord"):
			AudioSystem.play_celebrate_chord()
		_refresh_header_stats()
		_refresh_tasting_tab()


func _on_taste_with_villager_pressed(vid: String) -> void:
	if _selected_dish_id.is_empty() or FluffSystem.get_item_count(_selected_dish_id) <= 0:
		if EventBus != null:
			EventBus.toast_message.emit("В корзинке нет выбранного угощения — сперва приготовь его!")
		return

	var res: Dictionary = FluffSystem.taste_dish_with_villager(vid, _selected_dish_id)
	if not bool(res.get("ok", false)):
		if EventBus != null and not str(res.get("msg", "")).is_empty():
			EventBus.toast_message.emit(str(res.get("msg", "")))
		return

	_last_tasting_result = res
	if AudioSystem != null:
		if AudioSystem.has_method("play_chirp"):
			AudioSystem.play_chirp(vid)
		if bool(res.get("is_favorite", false)) and bool(res.get("is_new_stamp", false)) and AudioSystem.has_method("play_coronation_fanfare"):
			AudioSystem.play_coronation_fanfare()
		elif AudioSystem.has_method("play_celebrate_chord"):
			AudioSystem.play_celebrate_chord()

	_refresh_header_stats()
	_refresh_tasting_tab()


func _refresh_header_stats() -> void:
	if _stats_pill_lbl == null:
		return
	var stamps_total: int = _count_total_stamps()
	var winter_pct: int = int(FluffSystem.get_winter_pantry_summary().get("readiness_pct", 0))
	_stats_pill_lbl.text = "Блюд: %d · Зима: %d%% · Штампов: %d" % [
		FluffSystem.culinary_total_cooked,
		winter_pct,
		stamps_total,
	]


func _refresh_tasting_tab() -> void:
	if _nest_table_card == null:
		return

	# 1. Nest Treat Table banner card
	var ntt: Dictionary = FluffSystem.nest_treat_table
	var servings: int = int(ntt.get("servings", 0))
	if not ntt.is_empty() and servings > 0:
		var max_s: int = maxi(servings, int(ntt.get("max_servings", servings)))
		var stars: int = clampi(int(ntt.get("stars", 1)), 1, 3)
		var star_str: String = _format_stars(stars)
		var q_lbl: String = FluffSystem.get_dish_quality_label(stars)
		var icon_p: String = str(ntt.get("icon", PATH_ICON_TASTING))
		_nest_table_card.add_theme_stylebox_override("panel", _make_card_style(PATH_CARD_GOLD, 11, 11, 8, 8))
		_nest_table_servings_pill.text = "%d / %d порц." % [servings, max_s]
		_nest_table_icon.texture = _get_tex(icon_p)
		_nest_table_title_lbl.text = str(ntt.get("title", "Угощение"))
		_nest_table_meta_lbl.text = "%s (%s) · осталось %d порц." % [star_str, q_lbl, servings]
		_nest_table_meta_lbl.add_theme_color_override("font_color", Color("#7c4708"))
	else:
		_nest_table_card.add_theme_stylebox_override("panel", _make_card_style(PATH_CARD_WOOD, 11, 11, 8, 8))
		_nest_table_servings_pill.text = "Пуст"
		_nest_table_icon.texture = _get_tex(PATH_ICON_TASTING)
		_nest_table_title_lbl.text = "Стол пока пуст"
		_nest_table_meta_lbl.text = "Стол пока пуст — выбери угощение ниже и поставь его дома!"
		_nest_table_meta_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)

	# 2. Dish Pantry List rows
	for dish_id: String in CULINARY_DISH_IDS:
		if not _pantry_rows.has(dish_id):
			continue
		var entry: Dictionary = _pantry_rows[dish_id] as Dictionary
		var panel: PanelContainer = entry["panel"] as PanelContainer
		var title_lbl: Label = entry["title_lbl"] as Label
		var stars_lbl: Label = entry["stars_lbl"] as Label
		var count_lbl: Label = entry["count_lbl"] as Label

		var cnt: int = FluffSystem.get_item_count(dish_id)
		var best: int = FluffSystem.get_dish_best_stars(dish_id)
		var is_sel: bool = (dish_id == _selected_dish_id)

		title_lbl.text = _get_dish_title(dish_id)
		stars_lbl.text = _format_stars(best)
		stars_lbl.add_theme_color_override("font_color", Color("#b86e08") if best > 0 else Color("#9a856b"))
		count_lbl.text = "×%d" % cnt
		count_lbl.add_theme_color_override("font_color", Color("#1e6129") if cnt > 0 else PopuhovoTheme.INK_MUTED)

		if is_sel:
			panel.add_theme_stylebox_override("panel", _make_inset_box(Color("#fff2c9"), Color("#cf8d1c"), 7, 4, 6, 2))
		elif cnt > 0:
			panel.add_theme_stylebox_override("panel", _make_inset_box(PARCHMENT_PORTRAIT_BG, Color("#c39b5e"), 7, 4, 6, 1))
		else:
			panel.add_theme_stylebox_override("panel", _make_inset_box(Color("#ede3cd"), Color("#cbb388"), 7, 4, 6, 1))

	# 3. Bottom «Поставить на стол в гнезде!» button
	var sel_cnt: int = FluffSystem.get_item_count(_selected_dish_id)
	var sel_title: String = _get_dish_title(_selected_dish_id)
	_place_table_btn.disabled = (sel_cnt <= 0)
	if sel_cnt > 0:
		_place_table_btn.text = "Поставить на стол в гнезде!"
		_place_table_btn.tooltip_text = "Поставить «%s» на уютный домашний столик в гнёздышке (в корзинке: %d)" % [sel_title, sel_cnt]
		_style_gold_button(_place_table_btn, 13, Vector2(0.0, 38.0))
	else:
		_place_table_btn.text = "Поставить на стол в гнезде! (нет в корзинке)"
		_place_table_btn.tooltip_text = "Приготовь «%s» в мастерской, чтобы поставить на домашний столик!" % sel_title
		_style_parchment_button(_place_table_btn, 12, Vector2(0.0, 38.0))

	# 4. Top Tasting Reaction Banner
	if _last_tasting_result.is_empty():
		_apply_portrait_framing(_reaction_portrait_img, PATH_DEFAULT_PORTRAIT)
		_reaction_title_lbl.text = "Книга дегустаций Попухово"
		_reaction_title_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
		_reaction_reward_pill.visible = false
		_reaction_quote_lbl.text = "Выбери готовое блюдо в кладовой слева и нажми «Угостить!» у любого жителя — собирай вкусные штампики лапок и узнавай любимые угощения друзей!"
	else:
		var r_port: String = str(_last_tasting_result.get("portrait", PATH_DEFAULT_PORTRAIT))
		var r_name: String = str(_last_tasting_result.get("villager_name", "Житель"))
		var r_fav: bool = bool(_last_tasting_result.get("is_favorite", false))
		var r_new: bool = bool(_last_tasting_result.get("is_new_stamp", false))
		var r_line: String = str(_last_tasting_result.get("line", "Очень вкусно, спасибо!"))
		var r_btn: int = int(_last_tasting_result.get("buttons", 0))
		var r_fluff: int = int(_last_tasting_result.get("fluff", 0))
		var r_hearts: int = int(_last_tasting_result.get("hearts_gain", 1))

		_apply_portrait_framing(_reaction_portrait_img, r_port)
		var tag: String = "♥♥ Любимое блюдо!" if r_fav else "♥ Вкусная дегустация!"
		if r_new:
			tag += " · Новый штампик ★"
		_reaction_title_lbl.text = "%s · %s" % [r_name, tag]
		_reaction_title_lbl.add_theme_color_override("font_color", Color("#8a2346") if r_fav else PopuhovoTheme.INK_DARK)
		_reaction_reward_pill.visible = true
		_reaction_reward_lbl.text = "+%d пуг. · +%d пух · +%d ♥" % [r_btn, r_fluff, r_hearts]
		_reaction_quote_lbl.text = "«%s»" % r_line

	# 5. 8 Canonical Tasters Cards
	for entry: Dictionary in _taster_cards:
		var vid: String = str(entry["id"])
		var taster: Dictionary = entry["taster"] as Dictionary
		var panel: PanelContainer = entry["panel"] as PanelContainer
		var stamps_lbl: Label = entry["stamps_lbl"] as Label
		var fav_lbl: Label = entry["fav_lbl"] as Label
		var taste_btn: Button = entry["taste_btn"] as Button

		var stamps_cnt: int = _count_taster_stamps(vid)
		var favs: Array = taster.get("favorites", []) as Array if typeof(taster.get("favorites", [])) == TYPE_ARRAY else []
		var is_sel_fav: bool = favs.has(_selected_dish_id)
		var stamped_sel: bool = int(FluffSystem.culinary_tastings.get("%s:%s" % [vid, _selected_dish_id], 0)) > 0

		stamps_lbl.text = "★ %d" % stamps_cnt
		stamps_lbl.add_theme_color_override("font_color", Color("#8c4f05") if stamps_cnt > 0 else PopuhovoTheme.INK_MUTED)

		var use_gold_card: bool = is_sel_fav or stamped_sel
		panel.add_theme_stylebox_override("panel", _make_card_style(PATH_CARD_GOLD if use_gold_card else PATH_CARD_WOOD, 9, 9, 8, 8))

		if is_sel_fav:
			fav_lbl.text = "♥ Обожает это угощение!"
			fav_lbl.add_theme_color_override("font_color", Color("#942449"))
		elif not favs.is_empty():
			var top_fav_id: String = str(favs[0])
			fav_lbl.text = "♥ Любит: %s" % _get_dish_title(top_fav_id)
			fav_lbl.add_theme_color_override("font_color", Color("#7c4616"))
		else:
			fav_lbl.text = "♥ Ценит домашний уют"
			fav_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)

		taste_btn.disabled = (sel_cnt <= 0)
		if sel_cnt > 0:
			taste_btn.text = "Угостить!"
			taste_btn.tooltip_text = "Угостить %s блюдом «%s»" % [str(taster.get("name", vid)), sel_title]
			_style_gold_button(taste_btn, 11, Vector2(82.0, 28.0))
		else:
			taste_btn.text = "Нет блюда"
			taste_btn.tooltip_text = "Сначала приготовь блюдо в мастерской"
			_style_parchment_button(taste_btn, 10, Vector2(82.0, 28.0))


# ==============================================================================
# HELPERS & ROYAL STORYBOOK STYLING
# ==============================================================================

func _get_dish_title(dish_id: String) -> String:
	if dish_id == "custom_royal_cake":
		var custom_t: String = str(FluffSystem.custom_cake_spec.get("title", "")).strip_edges()
		if not custom_t.is_empty():
			return custom_t
	var idef: Dictionary = DataRegistry.get_item(dish_id)
	var name_key: String = str(idef.get("name_key", dish_id))
	return DataRegistry.loc(name_key)


func _format_stars(stars: int) -> String:
	var s: int = clampi(stars, 0, 3)
	return "★".repeat(s) + "☆".repeat(3 - s)


func _count_taster_stamps(vid: String) -> int:
	var count: int = 0
	var prefix: String = "%s:" % vid
	for k: Variant in FluffSystem.culinary_tastings.keys():
		if str(k).begins_with(prefix) and int(FluffSystem.culinary_tastings[k]) > 0:
			count += 1
	return count


func _count_total_stamps() -> int:
	var count: int = 0
	for k: Variant in FluffSystem.culinary_tastings.keys():
		if int(FluffSystem.culinary_tastings[k]) > 0:
			count += 1
	return count


func _get_tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	if path.is_empty():
		return null
	if ResourceLoader.exists(path):
		var res: Resource = load(path)
		if res is Texture2D:
			_tex_cache[path] = res as Texture2D
			return res as Texture2D
	var abs_p: String = ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_p):
		var img := Image.new()
		if img.load(abs_p) == OK:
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


func _make_card_style(path: String, cl: int, cr: int, ct: int, cb: int) -> StyleBox:
	var tex: Texture2D = _get_tex(path)
	if tex != null:
		return _make_9slice(tex, 18, 18, 18, 18, cl, cr, ct, cb)
	return PopuhovoTheme.make_birch_box(cl, ct)


func _make_inset_box(bg_col: Color, border_col: Color, pad_x: int = 8, pad_y: int = 4, radius: int = 6, border_w: int = 1) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


func _style_gold_button(btn: Button, font_size: int = 13, min_sz: Vector2 = Vector2(120.0, 34.0)) -> void:
	btn.custom_minimum_size = min_sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", Color("#2D1404"))
	btn.add_theme_color_override("font_hover_color", Color("#1C0B02"))
	btn.add_theme_color_override("font_pressed_color", Color("#2D1404"))
	btn.add_theme_color_override("font_disabled_color", Color("#6e5339"))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.97, 0.78, 0.68))
	btn.add_theme_constant_override("outline_size", 1)
	var t_norm: Texture2D = _get_tex(PATH_BTN_GOLD_NORMAL)
	var t_hov: Texture2D = _get_tex(PATH_BTN_GOLD_HOVER)
	if t_norm != null:
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 10, 10, 8, 8, 8, 8, 4, 4))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_norm, 10, 10, 8, 8, 8, 8, 5, 3))
		btn.add_theme_stylebox_override("disabled", _make_9slice(t_norm, 10, 10, 8, 8, 8, 8, 4, 4))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 10, 10, 8, 8, 8, 8, 4, 4))


func _style_parchment_button(btn: Button, font_size: int = 12, min_sz: Vector2 = Vector2(110.0, 34.0)) -> void:
	btn.custom_minimum_size = min_sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color("#261004"))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_disabled_color", Color("#7c6852"))
	btn.add_theme_constant_override("outline_size", 0)
	var t_norm: Texture2D = _get_tex(PATH_BTN_PARCH_NORMAL)
	var t_hov: Texture2D = _get_tex(PATH_BTN_PARCH_HOVER)
	if t_norm != null:
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 10, 10, 8, 8, 8, 8, 4, 4))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_norm, 10, 10, 8, 8, 8, 8, 5, 3))
		btn.add_theme_stylebox_override("disabled", _make_9slice(t_norm, 10, 10, 8, 8, 8, 8, 4, 4))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 10, 10, 8, 8, 8, 8, 4, 4))
