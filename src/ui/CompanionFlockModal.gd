class_name CompanionFlockModal
extends Control

## «Пушистая стайка · Друзья-помощники» — Cozy 16-bit royal modal for choosing up to 2
## active world companions, inspecting their live superpowers & friendship hearts,
## and viewing the combined active flock bonuses in a crisp, zero-overflow 3x2 grid.

const BASE_MODAL_SIZE := Vector2(952.0, 616.0)
const ICON_CROWN_GOLD := "res://assets/original/ui/icon_vital_crown_gold.png"
const ICON_STAR_TROPHY := "res://assets/original/icons/icon_star_trophy.png"
const PATH_MIDNIGHT_PORTRAIT := "res://assets/original/ui/turn3d/midnight_popuh_front34.png"
const PATH_BTN_GOLD_NORMAL := "res://assets/original/ui/museum_btn_gold_normal.png"
const PATH_BTN_GOLD_HOVER := "res://assets/original/ui/museum_btn_gold_hover.png"
const PATH_BTN_PARCH_NORMAL := "res://assets/original/ui/ui_btn_parchment_normal.png"
const PATH_BTN_PARCH_HOVER := "res://assets/original/ui/ui_btn_parchment_hover.png"
const PATH_WING_BANNER_BG := "res://assets/original/ui/museum_wing_banner_bg.png"
const PATH_CARD_WOOD := "res://assets/original/ui/ui_card_frame_wood.png"
const PATH_CARD_GOLD := "res://assets/original/ui/ui_card_frame_gold.png"
const PATH_PORTRAIT_FRAME := "res://assets/original/ui/ui_flock_portrait_frame.png"
const PATH_PORTRAIT_FRAME_GOLD := "res://assets/original/ui/ui_flock_portrait_frame_gold.png"

const SHORT_BONUS_LABELS: Dictionary = {
	"snezhik": "Ледяной перезвон и замедление горошин",
	"mint_popuh": "Сам собирает ягодки и травы",
	"strawberry_popuh": "+50% к потоку и щедрые гости ярмарки",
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
var _tex_cache: Dictionary = {}


func _init() -> void:
	name = "CompanionFlockModal"


func _get_cached_tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	if path.is_empty():
		return null
	if ResourceLoader.exists(path):
		var res: Resource = load(path)
		if res is Texture2D:
			_tex_cache[path] = res as Texture2D
			return res as Texture2D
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
	if visible:
		_refresh()


func _on_companion_changed(_species_id: String) -> void:
	if visible:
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
	var target_w: float = minf(BASE_MODAL_SIZE.x, maxf(780.0, vp_size.x - 36.0))
	var target_h: float = minf(BASE_MODAL_SIZE.y, maxf(520.0, vp_size.y - 36.0))
	_book.custom_minimum_size = Vector2(target_w, target_h)
	_book.size = Vector2(target_w, target_h)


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
	_scrim.color = Color(0.06, 0.035, 0.02, 0.64)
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
	_book.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(26, 20))
	center.add_child(_book)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 9)
	_book.add_child(root_vbox)

	# --- HEADER ROW ---
	var header_row := HBoxContainer.new()
	header_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_theme_constant_override("separation", 10)
	root_vbox.add_child(header_row)

	var crest_ico := TextureRect.new()
	crest_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	crest_ico.custom_minimum_size = Vector2(30.0, 30.0)
	crest_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crest_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crest_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	crest_ico.texture = _get_cached_tex(ICON_CROWN_GOLD)
	header_row.add_child(crest_ico)

	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.add_theme_constant_override("separation", 1)
	header_row.add_child(title_col)

	var title_lbl: Label = PopuhovoTheme.make_label(
		"«Пушистая стайка Попухово»",
		21,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_col.add_child(title_lbl)

	var sub_lbl: Label = PopuhovoTheme.make_label(
		"Друзья-помощники гуляют рядом по Попухово и сразу дарят свои суперсилы",
		12,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT,
		false
	)
	title_col.add_child(sub_lbl)

	_flock_badge_panel = PanelContainer.new()
	_flock_badge_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_flock_badge_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_flock_badge_panel.add_theme_stylebox_override("panel", _make_badge_style(false))
	header_row.add_child(_flock_badge_panel)

	_flock_badge_lbl = PopuhovoTheme.make_label(
		"★ В стайке: 0 / 2",
		14,
		PopuhovoTheme.CREAM_LIGHT,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	_flock_badge_panel.add_child(_flock_badge_lbl)

	var close_btn: Button = PopuhovoTheme.make_button("Закрыть [Esc]", "", 14, Vector2(120.0, 38.0), 14, false)
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(close_modal)
	header_row.add_child(close_btn)

	# --- LIVE COMBINED BONUS SUMMARY STRIP (royal velvet & gold 9-slice!) ---
	var summary_bar := PanelContainer.new()
	summary_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary_bar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var t_wb: Texture2D = _get_cached_tex(PATH_WING_BANNER_BG)
	if t_wb != null:
		summary_bar.add_theme_stylebox_override("panel", _make_9slice(t_wb, 18, 18, 14, 14, 14, 14, 8, 8))
	else:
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
	sum_ico.texture = _get_cached_tex(ICON_STAR_TROPHY)
	sum_row.add_child(sum_ico)

	_bonus_summary_lbl = PopuhovoTheme.make_label(
		"Стайка отдыхает — позови до 2 пушистых друзей!",
		13,
		Color("#FFE070"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_bonus_summary_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bonus_summary_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sum_row.add_child(_bonus_summary_lbl)

	# --- 3x2 GRID OF ALL 6 COMPANION POWER CARDS (fits cleanly with ZERO cut-off!) ---
	_grid_scroll = ScrollContainer.new()
	_grid_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_grid_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	PopuhovoTheme.style_scroll_container(_grid_scroll, 6)
	root_vbox.add_child(_grid_scroll)

	var grid_margin := MarginContainer.new()
	grid_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid_margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid_margin.mouse_filter = Control.MOUSE_FILTER_PASS
	grid_margin.add_theme_constant_override("margin_right", 2)
	grid_margin.add_theme_constant_override("margin_top", 2)
	grid_margin.add_theme_constant_override("margin_bottom", 2)
	_grid_scroll.add_child(grid_margin)

	_cards_grid = GridContainer.new()
	_cards_grid.columns = 3
	_cards_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cards_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_cards_grid.add_theme_constant_override("h_separation", 10)
	_cards_grid.add_theme_constant_override("v_separation", 10)
	_cards_grid.mouse_filter = Control.MOUSE_FILTER_PASS
	grid_margin.add_child(_cards_grid)

	_build_companion_cards()
	PopuhovoTheme.set_scroll_children_pass(_cards_grid)
	_refresh()


func _make_badge_style(is_active: bool) -> StyleBox:
	if is_active:
		var t_gold: Texture2D = _get_cached_tex(PATH_BTN_GOLD_NORMAL)
		if t_gold != null:
			return _make_9slice(t_gold, 10, 10, 8, 8, 14, 14, 6, 6)
	return PopuhovoTheme.make_wood_box(14, 6)


func _make_card_frame_style(active: bool) -> StyleBoxTexture:
	# 100% 4-way symmetrical zero-stretch-artifact 9-slice frame (20px protected jewel corners!)
	var tex: Texture2D = _get_cached_tex(PATH_CARD_GOLD if active else PATH_CARD_WOOD)
	return _make_9slice(tex, 20, 20, 20, 20, 14, 14, 13, 13)


func _make_power_banner_style(aura_col: Color, active: bool) -> StyleBoxFlat:
	# Symmetrical uniform 1px border (no crooked lopsided left=4 corner curves!)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(
		lerpf(0.97, aura_col.r, 0.24 if active else 0.14),
		lerpf(0.93, aura_col.g, 0.24 if active else 0.14),
		lerpf(0.84, aura_col.b, 0.24 if active else 0.14),
		0.96
	)
	sb.border_color = Color(aura_col.r * 0.66, aura_col.g * 0.66, aura_col.b * 0.66, 0.90 if active else 0.65)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 9
	sb.content_margin_right = 9
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	return sb


func _make_parchment_toggle_style(hover: bool) -> StyleBox:
	var tex: Texture2D = _get_cached_tex(PATH_BTN_PARCH_HOVER if hover else PATH_BTN_PARCH_NORMAL)
	if tex != null:
		return _make_9slice(tex, 10, 10, 8, 8, 10, 10, 5, 5)
	return PopuhovoTheme.make_button_style("ui_btn_normal.png", 10, 5, true)


func _make_active_toggle_style(hover: bool) -> StyleBox:
	var tex: Texture2D = _get_cached_tex(PATH_BTN_GOLD_HOVER if hover else PATH_BTN_GOLD_NORMAL)
	if tex != null:
		return _make_9slice(tex, 10, 10, 8, 8, 10, 10, 5, 5)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1.0, 0.86, 0.36, 1.0) if hover else Color(0.95, 0.76, 0.24, 1.0)
	sb.border_color = Color(0.46, 0.26, 0.04, 1.0)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(7)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 5
	sb.content_margin_bottom = 5
	return sb


func _build_companion_portrait(cid: String, aura_col: Color) -> Dictionary:
	# 90x70 native 1:1 framed medallion (78x58 inner window fits even 74x56 Blueberry & Solar with ZERO clipping!)
	var outer := Control.new()
	outer.custom_minimum_size = Vector2(90.0, 70.0)
	outer.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	outer.mouse_filter = Control.MOUSE_FILTER_PASS

	var bg_rect := ColorRect.new()
	bg_rect.position = Vector2(5.0, 5.0)
	bg_rect.size = Vector2(80.0, 60.0)
	bg_rect.color = Color(
		lerpf(0.96, aura_col.r, 0.28),
		lerpf(0.92, aura_col.g, 0.28),
		lerpf(0.84, aura_col.b, 0.28),
		1.0
	)
	bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outer.add_child(bg_rect)

	var inner_clip := Control.new()
	inner_clip.position = Vector2(6.0, 6.0)
	inner_clip.size = Vector2(78.0, 58.0)
	inner_clip.clip_contents = true
	inner_clip.mouse_filter = Control.MOUSE_FILTER_PASS
	outer.add_child(inner_clip)

	var wrap := CenterContainer.new()
	wrap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wrap.mouse_filter = Control.MOUSE_FILTER_PASS
	inner_clip.add_child(wrap)

	var anim_p: AnimatedPopushokPortrait = null
	if PopuhovoTheme.PORTRAIT_MAP.has(cid):
		anim_p = PopuhovoTheme.make_popushok_portrait(cid, "", 1, true)
		anim_p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		wrap.add_child(anim_p)
	else:
		var mid_tex: Texture2D = _get_cached_tex(PATH_MIDNIGHT_PORTRAIT)
		if mid_tex != null:
			var spr_rect := TextureRect.new()
			spr_rect.texture = mid_tex
			spr_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			spr_rect.custom_minimum_size = Vector2(52.0, 52.0)
			spr_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			spr_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			spr_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			wrap.add_child(spr_rect)
			outer.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			outer.gui_input.connect(func(ev: InputEvent) -> void:
				if ev is InputEventMouseButton:
					var mb: InputEventMouseButton = ev as InputEventMouseButton
					if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
						AudioSystem.play_chirp(cid)
			)

	var frame_ov := TextureRect.new()
	frame_ov.texture = _get_cached_tex(PATH_PORTRAIT_FRAME)
	frame_ov.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame_ov.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame_ov.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame_ov.stretch_mode = TextureRect.STRETCH_SCALE
	frame_ov.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outer.add_child(frame_ov)

	return {"root": outer, "bg_rect": bg_rect, "frame_ov": frame_ov, "anim_portrait": anim_p, "visual": null}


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
		card.custom_minimum_size = Vector2(260.0, 212.0)
		card.mouse_filter = Control.MOUSE_FILTER_PASS
		card.add_theme_stylebox_override("panel", _make_card_frame_style(false))
		_cards_grid.add_child(card)

		var card_vbox := VBoxContainer.new()
		card_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		card_vbox.add_theme_constant_override("separation", 6)
		card_vbox.mouse_filter = Control.MOUSE_FILTER_PASS
		card.add_child(card_vbox)

		# Top row: 1:1 framed 90x70 companion portrait + name / role / hearts & active pill
		var top_row := HBoxContainer.new()
		top_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top_row.add_theme_constant_override("separation", 10)
		top_row.mouse_filter = Control.MOUSE_FILTER_PASS
		card_vbox.add_child(top_row)

		var port_bundle: Dictionary = _build_companion_portrait(cid, aura_col)
		var port_root: Control = port_bundle.get("root", null) as Control
		if port_root != null:
			top_row.add_child(port_root)

		var info_col := VBoxContainer.new()
		info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		info_col.add_theme_constant_override("separation", 2)
		info_col.mouse_filter = Control.MOUSE_FILTER_PASS
		top_row.add_child(info_col)

		var name_lbl: Label = PopuhovoTheme.make_label(
			cname,
			15,
			PopuhovoTheme.INK_DARK,
			HORIZONTAL_ALIGNMENT_LEFT,
			true
		)
		name_lbl.clip_text = true
		name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info_col.add_child(name_lbl)

		var role_lbl: Label = PopuhovoTheme.make_label(
			crole,
			11,
			PopuhovoTheme.INK_MUTED,
			HORIZONTAL_ALIGNMENT_LEFT,
			false
		)
		role_lbl.clip_text = true
		role_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		role_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info_col.add_child(role_lbl)

		var status_row := HBoxContainer.new()
		status_row.add_theme_constant_override("separation", 6)
		status_row.mouse_filter = Control.MOUSE_FILTER_PASS
		info_col.add_child(status_row)

		var hearts_lbl: Label = PopuhovoTheme.make_label(
			"♥ 0",
			12,
			Color(0.76, 0.16, 0.28, 1.0),
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			true
		)
		hearts_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		status_row.add_child(hearts_lbl)

		var active_pill := PanelContainer.new()
		active_pill.visible = false
		active_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ap_sb := StyleBoxFlat.new()
		ap_sb.bg_color = Color("#24683C")
		ap_sb.border_color = Color("#E8C050")
		ap_sb.set_border_width_all(1)
		ap_sb.set_corner_radius_all(4)
		ap_sb.content_margin_left = 6
		ap_sb.content_margin_right = 6
		ap_sb.content_margin_top = 1
		ap_sb.content_margin_bottom = 1
		active_pill.add_theme_stylebox_override("panel", ap_sb)
		status_row.add_child(active_pill)

		var active_tag: Label = PopuhovoTheme.make_label(
			"✓ В стайке",
			10,
			Color("#FFF9DF"),
			HORIZONTAL_ALIGNMENT_CENTER,
			false,
			true
		)
		active_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		active_pill.add_child(active_tag)

		# Power Description Inset (strictly inside the card borders!)
		var power_banner := PanelContainer.new()
		power_banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		power_banner.size_flags_vertical = Control.SIZE_EXPAND_FILL
		power_banner.mouse_filter = Control.MOUSE_FILTER_PASS
		power_banner.add_theme_stylebox_override("panel", _make_power_banner_style(aura_col, false))
		card_vbox.add_child(power_banner)

		var p_vbox := VBoxContainer.new()
		p_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		p_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		p_vbox.add_theme_constant_override("separation", 2)
		p_vbox.mouse_filter = Control.MOUSE_FILTER_PASS
		power_banner.add_child(p_vbox)

		var p_title_lbl: Label = PopuhovoTheme.make_label(
			"★ %s" % ptitle,
			12,
			Color(0.20, 0.11, 0.04, 1.0),
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			true
		)
		p_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		p_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p_vbox.add_child(p_title_lbl)

		var p_desc_lbl: Label = PopuhovoTheme.make_label(
			pdesc,
			11,
			Color(0.32, 0.21, 0.11, 1.0),
			HORIZONTAL_ALIGNMENT_LEFT,
			false
		)
		p_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		p_desc_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p_vbox.add_child(p_desc_lbl)

		# Riveted Symmetrical Toggle Button (aligned flush with power box above!)
		var toggle_btn := Button.new()
		toggle_btn.text = "Позвать в стайку"
		toggle_btn.custom_minimum_size = Vector2(120.0, 34.0)
		toggle_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		toggle_btn.focus_mode = Control.FOCUS_NONE
		toggle_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		toggle_btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		toggle_btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
		toggle_btn.add_theme_font_size_override("font_size", 12)
		toggle_btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
		toggle_btn.add_theme_color_override("font_hover_color", Color("#261004"))
		toggle_btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
		var def_norm: StyleBox = _make_parchment_toggle_style(false)
		var def_hov: StyleBox = _make_parchment_toggle_style(true)
		toggle_btn.add_theme_stylebox_override("normal", def_norm)
		toggle_btn.add_theme_stylebox_override("hover", def_hov)
		toggle_btn.add_theme_stylebox_override("pressed", def_norm)
		var cid_captured: String = cid
		toggle_btn.pressed.connect(func() -> void: _on_toggle_companion(cid_captured))
		card_vbox.add_child(toggle_btn)

		_card_entries[cid] = {
			"card": card,
			"port_bg": port_bundle.get("bg_rect", null),
			"port_frame": port_bundle.get("frame_ov", null),
			"power_banner": power_banner,
			"hearts_lbl": hearts_lbl,
			"active_pill": active_pill,
			"toggle_btn": toggle_btn,
			"aura_color": aura_col,
			"anim_portrait": port_bundle.get("anim_portrait", null),
			"visual": port_bundle.get("visual", null),
			"default_normal": def_norm,
			"default_hover": def_hov,
			"default_pressed": def_norm,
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
			Color("#2D1404") if not flock.is_empty() else PopuhovoTheme.CREAM_LIGHT
		)
	if _flock_badge_panel != null:
		_flock_badge_panel.add_theme_stylebox_override("panel", _make_badge_style(not flock.is_empty()))

	# Update live combined bonus summary line
	if _bonus_summary_lbl != null:
		if flock.is_empty():
			_bonus_summary_lbl.text = "Стайка отдыхает — выбери до %d друзей, чтобы их суперсилы заработали в Попухово!" % max_sz
			_bonus_summary_lbl.add_theme_color_override("font_color", Color("#F4E4C4"))
		else:
			var parts: Array[String] = []
			for cid: String in flock:
				var short_txt: String = str(SHORT_BONUS_LABELS.get(cid, cid))
				parts.append(short_txt)
			_bonus_summary_lbl.text = "✦ Активно: %s" % " · ".join(parts)
			_bonus_summary_lbl.add_theme_color_override("font_color", Color("#FFE070"))

	# Update every card's active styling, hearts count, and toggle button
	for cid_key in _card_entries.keys():
		var cid: String = str(cid_key)
		var entry: Dictionary = _card_entries[cid] as Dictionary
		var is_active: bool = flock.has(cid)
		var aura_col: Color = entry.get("aura_color", Color.WHITE) as Color

		var card: PanelContainer = entry.get("card", null) as PanelContainer
		if card != null:
			card.add_theme_stylebox_override("panel", _make_card_frame_style(is_active))

		var port_bg: ColorRect = entry.get("port_bg", null) as ColorRect
		if port_bg != null:
			port_bg.color = Color(
				lerpf(0.96, aura_col.r, 0.36 if is_active else 0.24),
				lerpf(0.92, aura_col.g, 0.36 if is_active else 0.24),
				lerpf(0.84, aura_col.b, 0.36 if is_active else 0.24),
				1.0
			)

		var port_frame: TextureRect = entry.get("port_frame", null) as TextureRect
		if port_frame != null:
			port_frame.texture = _get_cached_tex(PATH_PORTRAIT_FRAME_GOLD if is_active else PATH_PORTRAIT_FRAME)

		var power_banner: PanelContainer = entry.get("power_banner", null) as PanelContainer
		if power_banner != null:
			power_banner.add_theme_stylebox_override("panel", _make_power_banner_style(aura_col, is_active))

		var hearts_val: int = FluffSystem.get_villager_hearts(cid)
		var hearts_lbl: Label = entry.get("hearts_lbl", null) as Label
		if hearts_lbl != null:
			hearts_lbl.text = "♥ %d" % hearts_val

		var active_pill: PanelContainer = entry.get("active_pill", null) as PanelContainer
		if active_pill != null:
			active_pill.visible = is_active

		var btn: Button = entry.get("toggle_btn", null) as Button
		if btn != null:
			if is_active:
				btn.text = "★ В стайке (Убрать)"
				btn.add_theme_color_override("font_color", Color("#2D1404"))
				btn.add_theme_color_override("font_hover_color", Color("#1C0B02"))
				btn.add_theme_stylebox_override("normal", _make_active_toggle_style(false))
				btn.add_theme_stylebox_override("hover", _make_active_toggle_style(true))
				btn.add_theme_stylebox_override("pressed", _make_active_toggle_style(false))
			else:
				btn.text = "Позвать в стайку"
				btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
				btn.add_theme_color_override("font_hover_color", Color("#261004"))
				var def_n: Variant = entry.get("default_normal", null)
				var def_h: Variant = entry.get("default_hover", null)
				var def_p: Variant = entry.get("default_pressed", null)
				if def_n is StyleBox:
					btn.add_theme_stylebox_override("normal", def_n as StyleBox)
				if def_h is StyleBox:
					btn.add_theme_stylebox_override("hover", def_h as StyleBox)
				if def_p is StyleBox:
					btn.add_theme_stylebox_override("pressed", def_p as StyleBox)
