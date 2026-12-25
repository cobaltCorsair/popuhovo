class_name VillageUpgradeModal
extends Control

## Royal architectural blueprint modal («Развитие деревни Попухово»).
## Displays all 4 upgradeable Popuhovo landmarks in a 2x2 grid with live resource costs,
## tier pips (Ур. I · Ур. II · Ур. III), active perks, and celebratory upgrade feedback.

const ICON_RAINBOW_BUTTON := "res://assets/original/icons/icon_rainbow_button.png"
const ICON_CROWN_GOLD := "res://assets/original/ui/icon_crown_gold.png"
const ICON_HUD_CROWN := "res://assets/original/ui/icon_hud_crown_gold.png"

const BUILDING_ICON_FALLBACK: Dictionary = {
	"bakery": "res://assets/original/icons/dish_berry_pie.png",
	"pond": "res://assets/original/ui/icon_need_clean.png",
	"greenhouse": "res://assets/original/icons/berry_cloudberry.png",
	"plaza": "res://assets/original/ui/icon_hud_crown_gold.png",
}

const BASE_MODAL_SIZE := Vector2(936.0, 608.0)

const COL_ENOUGH := Color(0.11, 0.45, 0.17, 1.0)
const COL_SHORT := Color(0.74, 0.22, 0.12, 1.0)
const COL_PERK_ACTIVE := Color(0.14, 0.36, 0.17, 1.0)
const COL_TIER_TITLE := Color(0.45, 0.22, 0.05, 1.0)
const COL_GOLD_TEXT := Color(1.0, 0.90, 0.48, 1.0)
const COL_SEAL_SUB := Color(0.95, 0.88, 0.72, 1.0)

var _scrim: ColorRect
var _book: PanelContainer
var _buttons_lbl: Label
var _prosperity_lbl: Label
var _celebration_panel: PanelContainer
var _celebration_lbl: Label
var _celebration_tween: Tween
var _scroll: ScrollContainer
var _grid: GridContainer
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
	var target_w: float = minf(BASE_MODAL_SIZE.x, maxf(760.0, vp_size.x - 36.0))
	var target_h: float = minf(BASE_MODAL_SIZE.y, maxf(480.0, vp_size.y - 36.0))
	_book.custom_minimum_size = Vector2(target_w, target_h)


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
	_scrim.color = Color(0.05, 0.03, 0.018, 0.58)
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
	_book.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(30, 24))
	center.add_child(_book)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 10)
	_book.add_child(root_vbox)

	# --- Header Row ---
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	root_vbox.add_child(header)

	var crest_ico := TextureRect.new()
	crest_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	crest_ico.custom_minimum_size = Vector2(30.0, 30.0)
	crest_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crest_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crest_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if ResourceLoader.exists(ICON_HUD_CROWN):
		crest_ico.texture = load(ICON_HUD_CROWN) as Texture2D
	header.add_child(crest_ico)

	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_col.add_theme_constant_override("separation", 1)
	header.add_child(title_col)

	var title_lbl := PopuhovoTheme.make_label(
		"Развитие деревни Попухово",
		22,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_col.add_child(title_lbl)

	var sub_lbl := PopuhovoTheme.make_label(
		"План развития · Улучшай здания деревни ради новых бонусов и преображения мира",
		12,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	title_col.add_child(sub_lbl)

	# Rainbow Buttons Badge
	var btn_badge := PanelContainer.new()
	btn_badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn_badge.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 6))
	header.add_child(btn_badge)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 6)
	btn_badge.add_child(btn_row)

	var rb_ico := TextureRect.new()
	rb_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rb_ico.custom_minimum_size = Vector2(20.0, 20.0)
	rb_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rb_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rb_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if ResourceLoader.exists(ICON_RAINBOW_BUTTON):
		rb_ico.texture = load(ICON_RAINBOW_BUTTON) as Texture2D
	btn_row.add_child(rb_ico)

	_buttons_lbl = PopuhovoTheme.make_label(
		"0 пуг.",
		15,
		COL_GOLD_TEXT,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_buttons_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.90))
	_buttons_lbl.add_theme_constant_override("outline_size", 1)
	btn_row.add_child(_buttons_lbl)

	# Overall Village Prosperity Badge (4..12 ★)
	var prosp_badge := PanelContainer.new()
	prosp_badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	prosp_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	prosp_badge.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 6))
	header.add_child(prosp_badge)

	_prosperity_lbl = PopuhovoTheme.make_label(
		"4 / 12 ★",
		15,
		PopuhovoTheme.CREAM_LIGHT,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	_prosperity_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.90))
	_prosperity_lbl.add_theme_constant_override("outline_size", 1)
	prosp_badge.add_child(_prosperity_lbl)

	var close_btn := PopuhovoTheme.make_button("[Esc]", "", 15, Vector2(90.0, 40.0), 18)
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(close_modal)
	header.add_child(close_btn)

	# Subtle ornamental divider
	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(0.0, 2.0)
	divider.color = Color(0.70, 0.56, 0.36, 0.55)
	root_vbox.add_child(divider)

	# --- Warm Celebration Banner (shown after building an upgrade) ---
	_celebration_panel = PanelContainer.new()
	_celebration_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_celebration_panel.visible = false
	_celebration_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(14, 7))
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
	if ResourceLoader.exists(ICON_CROWN_GOLD):
		cel_ico.texture = load(ICON_CROWN_GOLD) as Texture2D
	cel_row.add_child(cel_ico)

	_celebration_lbl = PopuhovoTheme.make_label(
		"",
		14,
		COL_GOLD_TEXT,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	_celebration_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_celebration_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cel_row.add_child(_celebration_lbl)

	# --- Scrollable 2x2 Building Cards Grid ---
	_scroll = ScrollContainer.new()
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	PopuhovoTheme.style_scroll_container(_scroll, 10)
	root_vbox.add_child(_scroll)

	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 12)
	_grid.add_theme_constant_override("v_separation", 12)
	PopuhovoTheme.add_scroll_child(_scroll, _grid, 10)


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
	if _prosperity_lbl != null:
		if total_stars >= max_stars and max_stars > 0:
			_prosperity_lbl.text = "★ %d / %d ★ Расцвет!" % [total_stars, max_stars]
			_prosperity_lbl.add_theme_color_override("font_color", COL_GOLD_TEXT)
		else:
			_prosperity_lbl.text = "Процветание: %d / %d ★" % [total_stars, max_stars]
			_prosperity_lbl.add_theme_color_override("font_color", PopuhovoTheme.CREAM_LIGHT)


func _rebuild_building_cards() -> void:
	if _grid == null:
		return
	for ch: Node in _grid.get_children():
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
	var tiers_raw: Variant = bdef.get("tiers", [])
	var tiers: Array = tiers_raw as Array if tiers_raw is Array else []

	var card := PanelContainer.new()
	card.name = "UpgradeCard_%s" % bid
	card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box(22, 18))

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 7)
	card.add_child(vbox)

	# --- Card Top Row: Pixel Icon + Title + Tier Pip Bar ---
	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 10)
	vbox.add_child(top_row)

	var icon_slot := PanelContainer.new()
	icon_slot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon_slot.custom_minimum_size = Vector2(50.0, 50.0)
	icon_slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon_slot.add_theme_stylebox_override("panel", PopuhovoTheme.make_slot_style(level >= 3))
	top_row.add_child(icon_slot)

	var b_ico := TextureRect.new()
	b_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	b_ico.custom_minimum_size = Vector2(34.0, 34.0)
	b_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	b_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	b_ico.texture = _resolve_building_icon(bdef)
	icon_slot.add_child(b_ico)

	var head_col := VBoxContainer.new()
	head_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head_col.add_theme_constant_override("separation", 4)
	top_row.add_child(head_col)

	var title_lbl := PopuhovoTheme.make_label(
		title,
		15,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true,
		true
	)
	title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	head_col.add_child(title_lbl)

	head_col.add_child(_make_tier_pip_bar(level))

	# --- Active Perk Summary (when level >= 2) ---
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
			var active_sb := StyleBoxFlat.new()
			active_sb.bg_color = Color(0.89, 0.95, 0.84, 0.80)
			active_sb.border_color = Color(0.45, 0.66, 0.36, 0.72)
			active_sb.set_border_width_all(1)
			active_sb.set_corner_radius_all(6)
			active_sb.content_margin_left = 9
			active_sb.content_margin_right = 9
			active_sb.content_margin_top = 5
			active_sb.content_margin_bottom = 5
			active_box.add_theme_stylebox_override("panel", active_sb)
			vbox.add_child(active_box)

			var active_lbl := PopuhovoTheme.make_label(
				"\n".join(active_lines),
				12,
				COL_PERK_ACTIVE,
				HORIZONTAL_ALIGNMENT_LEFT,
				false,
				true
			)
			active_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			active_box.add_child(active_lbl)

	# --- Max Level Seal OR Next Tier Preview ---
	if level >= 3:
		var spacer := Control.new()
		spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
		vbox.add_child(spacer)

		var seal := PanelContainer.new()
		seal.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		seal.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 10))
		vbox.add_child(seal)

		var seal_row := HBoxContainer.new()
		seal_row.alignment = BoxContainer.ALIGNMENT_CENTER
		seal_row.add_theme_constant_override("separation", 8)
		seal.add_child(seal_row)

		var crown_ico := TextureRect.new()
		crown_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		crown_ico.custom_minimum_size = Vector2(26.0, 26.0)
		crown_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		crown_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if ResourceLoader.exists(ICON_CROWN_GOLD):
			crown_ico.texture = load(ICON_CROWN_GOLD) as Texture2D
		seal_row.add_child(crown_ico)

		var seal_col := VBoxContainer.new()
		seal_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		seal_col.add_theme_constant_override("separation", 2)
		seal_row.add_child(seal_col)

		var seal_title := PopuhovoTheme.make_label(
			"★ Максимальный уровень! Деревня сияет!",
			14,
			COL_GOLD_TEXT,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			true
		)
		seal_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		seal_col.add_child(seal_title)

		var seal_sub := PopuhovoTheme.make_label(
			"✦ Все архитектурные улучшения и бонусы активны",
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
		var prev_sb := StyleBoxFlat.new()
		prev_sb.bg_color = Color(0.99, 0.96, 0.89, 0.78)
		prev_sb.border_color = Color(0.78, 0.65, 0.45, 0.62)
		prev_sb.set_border_width_all(1)
		prev_sb.set_corner_radius_all(7)
		prev_sb.content_margin_left = 10
		prev_sb.content_margin_right = 10
		prev_sb.content_margin_top = 6
		prev_sb.content_margin_bottom = 6
		preview_box.add_theme_stylebox_override("panel", prev_sb)
		preview_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
		vbox.add_child(preview_box)

		var prev_vbox := VBoxContainer.new()
		prev_vbox.add_theme_constant_override("separation", 4)
		preview_box.add_child(prev_vbox)

		var tier_lbl := PopuhovoTheme.make_label(
			"✦ Ур. %d · %s" % [next_lvl, tier_name],
			13,
			COL_TIER_TITLE,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			true
		)
		tier_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		prev_vbox.add_child(tier_lbl)

		if not visual_desc.is_empty():
			var vis_lbl := PopuhovoTheme.make_label(
				"Вид: %s" % visual_desc,
				12,
				PopuhovoTheme.INK_MUTED,
				HORIZONTAL_ALIGNMENT_LEFT,
				false,
				false
			)
			vis_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			prev_vbox.add_child(vis_lbl)

		if not perk_desc.is_empty():
			var perk_lbl := PopuhovoTheme.make_label(
				"★ Бонус: %s" % perk_desc,
				12,
				COL_PERK_ACTIVE,
				HORIZONTAL_ALIGNMENT_LEFT,
				false,
				true
			)
			perk_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			prev_vbox.add_child(perk_lbl)

		# Cost Row
		var cost_flow := HFlowContainer.new()
		cost_flow.add_theme_constant_override("h_separation", 8)
		cost_flow.add_theme_constant_override("v_separation", 5)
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

		# Upgrade Action Button
		var can_build: bool = FluffSystem.can_upgrade_village_building(bid)
		var btn_text: String = "Построить Ур. %d! ★" % next_lvl
		var build_btn := PopuhovoTheme.make_button(btn_text, "", 14, Vector2(210.0, 42.0), 18)
		build_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		build_btn.disabled = not can_build
		if can_build:
			build_btn.modulate = Color(1.06, 0.99, 0.80, 1.0)
			build_btn.add_theme_color_override("font_color", Color(0.16, 0.07, 0.01, 1.0))
			build_btn.tooltip_text = "Улучшить «%s» до уровня %d (+8 к Короне)" % [title, next_lvl]
		else:
			build_btn.modulate = Color(0.88, 0.84, 0.78, 0.88)
			build_btn.tooltip_text = "Не хватает: %s" % ", ".join(missing_parts)
		var bound_bid: String = bid
		build_btn.pressed.connect(func() -> void: _on_upgrade_pressed(bound_bid))
		vbox.add_child(build_btn)

	return card


func _make_tier_pip_bar(level: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)

	var roman: Array[String] = ["I", "II", "III"]
	for idx: int in range(3):
		var tier_num: int = idx + 1
		var unlocked: bool = level >= tier_num

		var pip := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		if unlocked:
			sb.bg_color = Color(0.28, 0.17, 0.08, 0.96)
			sb.border_color = Color(0.96, 0.78, 0.28, 0.95)
		else:
			sb.bg_color = Color(0.90, 0.85, 0.75, 0.72)
			sb.border_color = Color(0.72, 0.62, 0.46, 0.58)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(5)
		sb.content_margin_left = 7
		sb.content_margin_right = 7
		sb.content_margin_top = 2
		sb.content_margin_bottom = 2
		pip.add_theme_stylebox_override("panel", sb)

		var glyph: String = "★" if unlocked else "✦"
		var txt_col: Color = COL_GOLD_TEXT if unlocked else PopuhovoTheme.INK_MUTED
		var lbl := PopuhovoTheme.make_label(
			"%s Ур. %s" % [glyph, roman[idx]],
			11,
			txt_col,
			HORIZONTAL_ALIGNMENT_CENTER,
			false,
			unlocked
		)
		pip.add_child(lbl)
		row.add_child(pip)

		if idx < 2:
			var sep := PopuhovoTheme.make_label(
				"·",
				12,
				PopuhovoTheme.INK_MUTED,
				HORIZONTAL_ALIGNMENT_CENTER,
				false,
				true
			)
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
	var sb := StyleBoxFlat.new()
	if enough:
		sb.bg_color = Color(0.91, 0.96, 0.87, 0.88)
		sb.border_color = Color(0.42, 0.68, 0.36, 0.78)
	else:
		sb.bg_color = Color(0.98, 0.90, 0.87, 0.90)
		sb.border_color = Color(0.78, 0.38, 0.28, 0.76)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 6
	sb.content_margin_right = 8
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	pill.add_theme_stylebox_override("panel", sb)
	pill.tooltip_text = "%s: есть %d, нужно %d" % [item_label, have_cnt, need_cnt]

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	pill.add_child(row)

	var ico := TextureRect.new()
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.custom_minimum_size = Vector2(18.0, 18.0)
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ico.texture = icon_tex
	row.add_child(ico)

	var status_glyph: String = "✓ " if enough else ""
	var lbl := PopuhovoTheme.make_label(
		"%s%s %d/%d" % [status_glyph, item_label, have_cnt, need_cnt],
		11,
		COL_ENOUGH if enough else COL_SHORT,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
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
	if not raw_icon.is_empty() and ResourceLoader.exists(raw_icon):
		var tex: Texture2D = load(raw_icon) as Texture2D
		if tex != null:
			return tex
	var fb_path: String = str(BUILDING_ICON_FALLBACK.get(bid, ICON_HUD_CROWN))
	return _load_tex_or_fallback(fb_path, bid)


func _resolve_item_icon(item_id: String) -> Texture2D:
	var item_def: Dictionary = DataRegistry.get_item(item_id)
	var icon_path: String = str(item_def.get("icon", ""))
	if not icon_path.is_empty() and ResourceLoader.exists(icon_path):
		var tex: Texture2D = load(icon_path) as Texture2D
		if tex != null:
			return tex
	return _load_tex_or_fallback("", item_id)


func _load_tex_or_fallback(path: String, key: String) -> Texture2D:
	if not path.is_empty() and ResourceLoader.exists(path):
		var loaded: Texture2D = load(path) as Texture2D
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
	var tex := ImageTexture.create_from_image(img)
	_fallback_tex_cache[key] = tex
	return tex
