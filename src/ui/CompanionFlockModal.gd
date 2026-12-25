class_name CompanionFlockModal
extends Control

## «Пушистая стайка · Друзья-помощники» — Cozy royal modal for choosing up to 2
## active world companions, inspecting their live superpowers & friendship hearts,
## and viewing the combined active flock bonuses.

const BASE_MODAL_SIZE := Vector2(920.0, 600.0)
const ICON_CROWN_GOLD := "res://assets/original/ui/icon_crown_gold.png"
const ICON_STAR_TROPHY := "res://assets/original/icons/icon_star_trophy.png"

const SHORT_BONUS_LABELS: Dictionary = {
	"snezhik": "Ледяной перезвон и замедление горошин",
	"mint_popuh": "Авто-сбор ягод и трав",
	"strawberry_popuh": "+50% комбо и щедрые гости ярмарки",
	"blueberry_popuh": "Искры-подсказки к кладам",
	"solar_popuh": "+22% скорости бега и полёта",
	"midnight_popuh": "Щит пушёности и заряд Короны",
}

var _scrim: ColorRect
var _book: PanelContainer
var _flock_badge_panel: PanelContainer
var _flock_badge_lbl: Label
var _bonus_summary_lbl: Label
var _grid_scroll: ScrollContainer
var _cards_grid: GridContainer
var _card_entries: Dictionary = {}  # species_id -> Dictionary of card widget refs


func _init() -> void:
	name = "CompanionFlockModal"


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()

	if not EventBus.companion_flock_requested.is_connected(open_modal):
		EventBus.companion_flock_requested.connect(open_modal)
	if not EventBus.companion_flock_changed.is_connected(_on_flock_changed):
		EventBus.companion_flock_changed.connect(_on_flock_changed)
	if not EventBus.companion_changed.is_connected(_on_companion_changed):
		EventBus.companion_changed.connect(_on_companion_changed)
	if not EventBus.friendship_changed.is_connected(_on_friendship_changed):
		EventBus.friendship_changed.connect(_on_friendship_changed)
	if not EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.connect(close_modal)
	if not EventBus.game_loaded.is_connected(_on_state_reset):
		EventBus.game_loaded.connect(_on_state_reset)
	if not EventBus.new_game_started.is_connected(_on_state_reset):
		EventBus.new_game_started.connect(_on_state_reset)

	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_sync_layout):
		vp.size_changed.connect(_sync_layout)
	if not resized.is_connected(_sync_layout):
		resized.connect(_sync_layout)
	call_deferred("_sync_layout")


func _exit_tree() -> void:
	if EventBus.companion_flock_requested.is_connected(open_modal):
		EventBus.companion_flock_requested.disconnect(open_modal)
	if EventBus.companion_flock_changed.is_connected(_on_flock_changed):
		EventBus.companion_flock_changed.disconnect(_on_flock_changed)
	if EventBus.companion_changed.is_connected(_on_companion_changed):
		EventBus.companion_changed.disconnect(_on_companion_changed)
	if EventBus.friendship_changed.is_connected(_on_friendship_changed):
		EventBus.friendship_changed.disconnect(_on_friendship_changed)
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
func open_modal() -> void:
	var was_open: bool = visible
	visible = true
	if not was_open:
		AudioSystem.play_page_turn()
	_refresh()
	PopuhovoTheme.sync_modal_lock(get_parent())
	EventBus.ui_modal_changed.emit(true)
	call_deferred("_sync_layout")


func close_modal() -> void:
	if not visible:
		return
	visible = false
	AudioSystem.play_ui_click()
	PopuhovoTheme.sync_modal_lock(get_parent())


func refresh() -> void:
	_refresh()


# ==============================================================================
# SIGNAL & INPUT HANDLERS
# ==============================================================================
func _on_flock_changed(_flock_ids: Array) -> void:
	_refresh()


func _on_companion_changed(_species_id: String) -> void:
	_refresh()


func _on_friendship_changed(_species_id: String, _hearts: int, _delta: int) -> void:
	if visible:
		_refresh()


func _on_state_reset() -> void:
	if visible:
		_refresh()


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
		if _grid_scroll != null:
			var mouse_pos: Vector2 = get_viewport().get_mouse_position()
			if _grid_scroll.get_global_rect().has_point(mouse_pos):
				if PopuhovoTheme.handle_scroll_input(_grid_scroll, event, 84.0, false):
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
	_scrim.color = Color(0.05, 0.03, 0.015, 0.56)
	_scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	_scrim.gui_input.connect(_on_scrim_gui_input)
	add_child(_scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_book = PanelContainer.new()
	_book.name = "CompanionFlockBook"
	_book.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_book.custom_minimum_size = BASE_MODAL_SIZE
	_book.mouse_filter = Control.MOUSE_FILTER_STOP
	_book.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(30, 24))
	center.add_child(_book)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 8)
	_book.add_child(root_vbox)

	# --- HEADER ROW ---
	var header_row := HBoxContainer.new()
	header_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_theme_constant_override("separation", 10)
	root_vbox.add_child(header_row)

	var crest_ico := TextureRect.new()
	crest_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	crest_ico.custom_minimum_size = Vector2(32.0, 32.0)
	crest_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crest_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crest_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if ResourceLoader.exists(ICON_CROWN_GOLD):
		crest_ico.texture = load(ICON_CROWN_GOLD) as Texture2D
	header_row.add_child(crest_ico)

	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.add_theme_constant_override("separation", 1)
	header_row.add_child(title_col)

	var title_lbl: Label = PopuhovoTheme.make_label(
		"«Пушистая стайка Попухово»",
		23,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_col.add_child(title_lbl)

	var sub_lbl: Label = PopuhovoTheme.make_label(
		"Друзья-помощники следуют рядом в 3D и сразу дарят свои суперсилы",
		13,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT,
		false
	)
	title_col.add_child(sub_lbl)

	_flock_badge_panel = PanelContainer.new()
	_flock_badge_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_flock_badge_panel.add_theme_stylebox_override("panel", _make_badge_style(false))
	header_row.add_child(_flock_badge_panel)

	_flock_badge_lbl = PopuhovoTheme.make_label(
		"★ В стайке: 0 / 2",
		15,
		PopuhovoTheme.CREAM_LIGHT,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	_flock_badge_panel.add_child(_flock_badge_lbl)

	var close_btn: Button = PopuhovoTheme.make_button("Закрыть [Esc]", "", 14, Vector2(128.0, 40.0), 16)
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(close_modal)
	header_row.add_child(close_btn)

	# --- LIVE COMBINED BONUS SUMMARY STRIP ---
	var summary_bar := PanelContainer.new()
	summary_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary_bar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	summary_bar.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(14, 7))
	root_vbox.add_child(summary_bar)

	var sum_row := HBoxContainer.new()
	sum_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sum_row.add_theme_constant_override("separation", 8)
	summary_bar.add_child(sum_row)

	var sum_ico := TextureRect.new()
	sum_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sum_ico.custom_minimum_size = Vector2(20.0, 20.0)
	sum_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sum_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sum_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if ResourceLoader.exists(ICON_STAR_TROPHY):
		sum_ico.texture = load(ICON_STAR_TROPHY) as Texture2D
	sum_row.add_child(sum_ico)

	_bonus_summary_lbl = PopuhovoTheme.make_label(
		"Стайка отдыхает — позови до 2 пушистых друзей!",
		14,
		PopuhovoTheme.GOLD_ACCENT,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_bonus_summary_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bonus_summary_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sum_row.add_child(_bonus_summary_lbl)

	# --- 3x2 GRID OF ALL 6 COMPANION POWER CARDS ---
	_grid_scroll = ScrollContainer.new()
	_grid_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_grid_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_vbox.add_child(_grid_scroll)

	_cards_grid = GridContainer.new()
	_cards_grid.columns = 3
	_cards_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cards_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_cards_grid.add_theme_constant_override("h_separation", 10)
	_cards_grid.add_theme_constant_override("v_separation", 10)
	PopuhovoTheme.add_scroll_child(_grid_scroll, _cards_grid, 8)

	_build_companion_cards()
	PopuhovoTheme.set_scroll_children_pass(_cards_grid)
	_refresh()


func _make_badge_style(is_full_or_active: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.42, 0.25, 0.08, 0.96) if is_full_or_active else Color(0.24, 0.16, 0.10, 0.92)
	sb.border_color = Color(0.99, 0.84, 0.36, 0.98) if is_full_or_active else Color(0.66, 0.52, 0.34, 0.85)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	return sb


func _make_card_birch_style(active: bool, aura_col: Color) -> StyleBoxTexture:
	var sb: StyleBoxTexture = PopuhovoTheme.make_birch_card_box(22, 18)
	sb.content_margin_left = 20
	sb.content_margin_right = 20
	sb.content_margin_top = 16
	sb.content_margin_bottom = 16
	if active:
		sb.modulate_color = Color(
			lerpf(1.04, aura_col.r * 0.22 + 0.88, 0.45),
			lerpf(1.01, aura_col.g * 0.20 + 0.88, 0.45),
			lerpf(0.92, aura_col.b * 0.18 + 0.84, 0.35),
			1.0
		)
	else:
		sb.modulate_color = Color.WHITE
	return sb


func _make_aura_frame_style(aura_col: Color, active: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(aura_col.r, aura_col.g, aura_col.b, 0.34 if active else 0.18)
	sb.border_color = Color(1.0, 0.86, 0.36, 1.0) if active else Color(aura_col.r * 0.82, aura_col.g * 0.82, aura_col.b * 0.82, 0.90)
	sb.set_border_width_all(3 if active else 2)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 3
	sb.content_margin_right = 3
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	return sb


func _make_power_banner_style(aura_col: Color, active: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(
		lerpf(0.97, aura_col.r, 0.26 if active else 0.15),
		lerpf(0.93, aura_col.g, 0.26 if active else 0.15),
		lerpf(0.84, aura_col.b, 0.26 if active else 0.15),
		0.95
	)
	sb.border_color = Color(aura_col.r * 0.72, aura_col.g * 0.72, aura_col.b * 0.72, 0.95 if active else 0.65)
	sb.border_width_left = 4
	sb.border_width_top = 1
	sb.border_width_right = 1
	sb.border_width_bottom = 1
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 8
	sb.content_margin_right = 7
	sb.content_margin_top = 5
	sb.content_margin_bottom = 5
	return sb


func _make_active_toggle_style(hover: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1.0, 0.86, 0.36, 1.0) if hover else Color(0.95, 0.76, 0.24, 1.0)
	sb.border_color = Color(0.46, 0.26, 0.04, 1.0)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(7)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	return sb


func _build_companion_portrait(cid: String) -> Dictionary:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(76.0, 62.0)
	holder.clip_contents = true
	holder.mouse_filter = Control.MOUSE_FILTER_PASS

	if PopuhovoTheme.PORTRAIT_MAP.has(cid):
		var wrap := CenterContainer.new()
		wrap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		wrap.mouse_filter = Control.MOUSE_FILTER_PASS
		holder.add_child(wrap)

		var anim_p: AnimatedPopushokPortrait = PopuhovoTheme.make_popushok_portrait(cid, "", 1, true)
		anim_p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		wrap.add_child(anim_p)
		return {"root": holder, "anim_portrait": anim_p, "visual": null}

	# Live crisp 2x PopushokVisual for species without a static portrait file (e.g. midnight_popuh)
	var anchor := Node2D.new()
	anchor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	anchor.position = Vector2(38.0, 52.0)
	anchor.scale = Vector2(2.0, 2.0)
	holder.add_child(anchor)

	var vis := PopushokVisual.new()
	vis.species_id = cid
	vis.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	anchor.add_child(vis)
	vis.scale = Vector2.ONE
	var amb_v: Variant = vis.get("_ambient_fx")
	if amb_v is CPUParticles2D:
		(amb_v as CPUParticles2D).emitting = false

	holder.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	holder.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			var mb: InputEventMouseButton = ev as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				if is_instance_valid(vis) and vis.is_node_ready():
					vis.trigger_puff("")
					vis.play_action("greet", 0.55)
				AudioSystem.play_chirp(cid)
	)
	return {"root": holder, "anim_portrait": null, "visual": vis}


func _build_companion_cards() -> void:
	for ch in _cards_grid.get_children():
		_cards_grid.remove_child(ch)
		ch.queue_free()
	_card_entries.clear()

	var defs: Array[Dictionary] = FluffSystem.get_companion_power_defs()
	for d: Dictionary in defs:
		var cid: String = str(d.get("id", ""))
		if cid.is_empty():
			continue
		var cname: String = str(d.get("name", cid))
		var crole: String = str(d.get("role", ""))
		var ptitle: String = str(d.get("power_title", ""))
		var pdesc: String = str(d.get("power_desc", ""))
		var aura_v: Variant = d.get("aura_color", Color(0.75, 0.88, 1.0, 0.92))
		var aura_col: Color = aura_v as Color if aura_v is Color else Color(0.75, 0.88, 1.0, 0.92)

		var card := PanelContainer.new()
		card.name = "CompanionCard_%s" % cid
		card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(252.0, 204.0)
		card.add_theme_stylebox_override("panel", _make_card_birch_style(false, aura_col))
		_cards_grid.add_child(card)

		var card_vbox := VBoxContainer.new()
		card_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		card_vbox.add_theme_constant_override("separation", 6)
		card.add_child(card_vbox)

		# Top row: aura portrait frame + name/role/hearts
		var top_row := HBoxContainer.new()
		top_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top_row.add_theme_constant_override("separation", 8)
		card_vbox.add_child(top_row)

		var aura_frame := PanelContainer.new()
		aura_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		aura_frame.add_theme_stylebox_override("panel", _make_aura_frame_style(aura_col, false))
		top_row.add_child(aura_frame)

		var port_bundle: Dictionary = _build_companion_portrait(cid)
		var port_root: Control = port_bundle.get("root", null) as Control
		if port_root != null:
			aura_frame.add_child(port_root)

		var info_col := VBoxContainer.new()
		info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		info_col.add_theme_constant_override("separation", 2)
		top_row.add_child(info_col)

		var name_lbl: Label = PopuhovoTheme.make_label(
			cname,
			16,
			PopuhovoTheme.INK_DARK,
			HORIZONTAL_ALIGNMENT_LEFT,
			true
		)
		name_lbl.clip_text = true
		info_col.add_child(name_lbl)

		var role_lbl: Label = PopuhovoTheme.make_label(
			crole,
			12,
			PopuhovoTheme.INK_MUTED,
			HORIZONTAL_ALIGNMENT_LEFT,
			false
		)
		role_lbl.clip_text = true
		info_col.add_child(role_lbl)

		var status_row := HBoxContainer.new()
		status_row.add_theme_constant_override("separation", 6)
		info_col.add_child(status_row)

		var hearts_lbl: Label = PopuhovoTheme.make_label(
			"♥ 0",
			13,
			Color(0.76, 0.16, 0.28, 1.0),
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			true
		)
		status_row.add_child(hearts_lbl)

		var active_tag: Label = PopuhovoTheme.make_label(
			"✓ В стайке",
			11,
			Color(0.46, 0.26, 0.02, 1.0),
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			true
		)
		active_tag.visible = false
		status_row.add_child(active_tag)

		# Glowing Power Banner
		var power_banner := PanelContainer.new()
		power_banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		power_banner.size_flags_vertical = Control.SIZE_EXPAND_FILL
		power_banner.add_theme_stylebox_override("panel", _make_power_banner_style(aura_col, false))
		card_vbox.add_child(power_banner)

		var p_vbox := VBoxContainer.new()
		p_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p_vbox.add_theme_constant_override("separation", 2)
		power_banner.add_child(p_vbox)

		var p_title_lbl: Label = PopuhovoTheme.make_label(
			"★ %s" % ptitle,
			13,
			Color(0.18, 0.10, 0.04, 1.0),
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			true
		)
		p_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		p_vbox.add_child(p_title_lbl)

		var p_desc_lbl: Label = PopuhovoTheme.make_label(
			pdesc,
			11,
			PopuhovoTheme.INK_MUTED,
			HORIZONTAL_ALIGNMENT_LEFT,
			false
		)
		p_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		p_vbox.add_child(p_desc_lbl)

		# Toggle Button
		var toggle_btn: Button = PopuhovoTheme.make_button(
			"Позвать в стайку",
			"",
			13,
			Vector2(120.0, 36.0),
			14
		)
		toggle_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var cid_captured: String = cid
		toggle_btn.pressed.connect(func() -> void: _on_toggle_companion(cid_captured))
		card_vbox.add_child(toggle_btn)

		_card_entries[cid] = {
			"card": card,
			"aura_frame": aura_frame,
			"power_banner": power_banner,
			"hearts_lbl": hearts_lbl,
			"active_tag": active_tag,
			"toggle_btn": toggle_btn,
			"aura_color": aura_col,
			"anim_portrait": port_bundle.get("anim_portrait", null),
			"visual": port_bundle.get("visual", null),
			"default_normal": toggle_btn.get_theme_stylebox("normal"),
			"default_hover": toggle_btn.get_theme_stylebox("hover"),
			"default_pressed": toggle_btn.get_theme_stylebox("pressed"),
		}


# ==============================================================================
# INTERACTION & REFRESH
# ==============================================================================
func _on_toggle_companion(cid: String) -> void:
	var joined: bool = FluffSystem.toggle_companion_in_flock(cid)
	AudioSystem.play_chirp(cid)

	if _card_entries.has(cid):
		var entry: Dictionary = _card_entries[cid] as Dictionary
		var anim_v: Variant = entry.get("anim_portrait", null)
		if anim_v is AnimatedPopushokPortrait and is_instance_valid(anim_v as AnimatedPopushokPortrait):
			(anim_v as AnimatedPopushokPortrait).trigger_react(0.68)
		var vis_v: Variant = entry.get("visual", null)
		if vis_v is PopushokVisual and is_instance_valid(vis_v as PopushokVisual):
			var pv: PopushokVisual = vis_v as PopushokVisual
			if pv.is_node_ready():
				pv.trigger_puff("")
				pv.play_action("greet" if joined else "peek", 0.55)

	_refresh()


func _get_effective_flock() -> Array[String]:
	var out: Array[String] = []
	var max_sz: int = FluffSystem.get_companion_flock_max_size()
	for cid_v in FluffSystem.companion_flock:
		var cid: String = str(cid_v)
		if not cid.is_empty() and not out.has(cid):
			out.append(cid)
			if out.size() >= max_sz:
				break
	if out.is_empty() and not FluffSystem.active_companion_id.is_empty():
		out.append(FluffSystem.active_companion_id)
	return out


func _refresh() -> void:
	var flock: Array[String] = _get_effective_flock()
	var max_sz: int = FluffSystem.get_companion_flock_max_size()

	if _flock_badge_lbl != null:
		_flock_badge_lbl.text = "★ В стайке: %d / %d" % [flock.size(), max_sz]
		_flock_badge_lbl.add_theme_color_override(
			"font_color",
			PopuhovoTheme.GOLD_ACCENT if not flock.is_empty() else PopuhovoTheme.CREAM_LIGHT
		)
	if _flock_badge_panel != null:
		_flock_badge_panel.add_theme_stylebox_override("panel", _make_badge_style(not flock.is_empty()))

	# Update live combined bonus summary line
	if _bonus_summary_lbl != null:
		if flock.is_empty():
			_bonus_summary_lbl.text = "Стайка отдыхает — выбери до %d друзей, чтобы их суперсилы заработали в Попухово!" % max_sz
			_bonus_summary_lbl.add_theme_color_override("font_color", PopuhovoTheme.CREAM_LIGHT)
		else:
			var parts: Array[String] = []
			for cid: String in flock:
				var short_txt: String = str(SHORT_BONUS_LABELS.get(cid, cid))
				parts.append(short_txt)
			_bonus_summary_lbl.text = "✦ Активно: %s" % " · ".join(parts)
			_bonus_summary_lbl.add_theme_color_override("font_color", PopuhovoTheme.GOLD_ACCENT)

	# Update every card's active styling, hearts count, and toggle button
	for cid_key in _card_entries.keys():
		var cid: String = str(cid_key)
		var entry: Dictionary = _card_entries[cid] as Dictionary
		var is_active: bool = flock.has(cid)
		var aura_col: Color = entry.get("aura_color", Color.WHITE) as Color

		var card: PanelContainer = entry.get("card", null) as PanelContainer
		if card != null:
			card.add_theme_stylebox_override("panel", _make_card_birch_style(is_active, aura_col))

		var aura_frame: PanelContainer = entry.get("aura_frame", null) as PanelContainer
		if aura_frame != null:
			aura_frame.add_theme_stylebox_override("panel", _make_aura_frame_style(aura_col, is_active))

		var power_banner: PanelContainer = entry.get("power_banner", null) as PanelContainer
		if power_banner != null:
			power_banner.add_theme_stylebox_override("panel", _make_power_banner_style(aura_col, is_active))

		var hearts_val: int = FluffSystem.get_villager_hearts(cid)
		var hearts_lbl: Label = entry.get("hearts_lbl", null) as Label
		if hearts_lbl != null:
			hearts_lbl.text = "♥ %d" % hearts_val

		var active_tag: Label = entry.get("active_tag", null) as Label
		if active_tag != null:
			active_tag.visible = is_active

		var btn: Button = entry.get("toggle_btn", null) as Button
		if btn != null:
			if is_active:
				btn.text = "★ В стайке! (Убрать)"
				btn.add_theme_stylebox_override("normal", _make_active_toggle_style(false))
				btn.add_theme_stylebox_override("hover", _make_active_toggle_style(true))
				btn.add_theme_stylebox_override("pressed", _make_active_toggle_style(false))
			else:
				btn.text = "Позвать в стайку"
				var def_n: Variant = entry.get("default_normal", null)
				var def_h: Variant = entry.get("default_hover", null)
				var def_p: Variant = entry.get("default_pressed", null)
				if def_n is StyleBox:
					btn.add_theme_stylebox_override("normal", def_n as StyleBox)
				if def_h is StyleBox:
					btn.add_theme_stylebox_override("hover", def_h as StyleBox)
				if def_p is StyleBox:
					btn.add_theme_stylebox_override("pressed", def_p as StyleBox)
