class_name SalonWardrobeModal
extends Control

## Cozy Salon «Пухмух» Wardrobe & Customization modal with live AnimatedPopushokPortrait
## mirror stage, 4 accessory slot tabs, ledger summary, and grid-aligned cards.

const SLOT_ORDER: Array[String] = ["head", "neck", "face", "aura"]
const SLOT_KEYS: Dictionary = {
	"head": "SALON_SLOT_HEAD",
	"neck": "SALON_SLOT_NECK",
	"face": "SALON_SLOT_FACE",
	"aura": "SALON_SLOT_AURA",
}


class WardrobeIconControl extends Control:
	var item_id: String = ""
	var clock: float = 0.0

	func _init() -> void:
		custom_minimum_size = Vector2(40, 40)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		WardrobeArt.draw_item_icon(self, item_id, size, clock)


const SALON_MIRROR_BG_PATH := "res://assets/original/ui/salon_mirror_bg.png"
const SALON_MIRROR_FRAME_PATH := "res://assets/original/ui/salon_mirror_frame.png"

class MirrorStageCanvas extends Control:
	var pulse: float = 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		var s := size
		if s.x <= 8.0 or s.y <= 8.0:
			return
		var cx := s.x * 0.5
		var cy := s.y * 0.54
		var aura_cfg := WardrobeArt.get_aura_config(FluffSystem.get_equipped_wardrobe("aura"))
		var spark_col: Color = aura_cfg.get("primary", Color(1.0, 0.88, 0.52))
		var sec_col: Color = aura_cfg.get("secondary", Color(1.0, 0.72, 0.84))

		# Warm soft dressing-mirror spotlight glow behind Popushok (high contrast for dark fur & pastel accessories)
		draw_circle(Vector2(cx, cy - 4.0), 74.0 + sin(pulse * 1.6) * 3.0, Color(spark_col.r, spark_col.g, spark_col.b, 0.14))
		draw_circle(Vector2(cx, cy - 4.0), 48.0 + sin(pulse * 2.1) * 2.0, Color(1.0, 0.94, 0.80, 0.18))

		# Subtle oval contact shadow resting directly on the tufted lavender vanity cushion
		draw_set_transform(Vector2(cx, s.y * 0.80), 0.0, Vector2(1.0, 0.28))
		draw_circle(Vector2.ZERO, 42.0, Color(0.10, 0.04, 0.12, 0.48))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Diagonal silky mirror-glass sheen streaks
		var sheen_col := Color(1.0, 0.96, 0.90, 0.055)
		draw_colored_polygon(PackedVector2Array([
			Vector2(s.x * 0.14, s.y * 0.15),
			Vector2(s.x * 0.25, s.y * 0.15),
			Vector2(s.x * 0.15, s.y * 0.82),
			Vector2(s.x * 0.09, s.y * 0.82),
		]), sheen_col)
		draw_colored_polygon(PackedVector2Array([
			Vector2(s.x * 0.28, s.y * 0.15),
			Vector2(s.x * 0.32, s.y * 0.15),
			Vector2(s.x * 0.22, s.y * 0.82),
			Vector2(s.x * 0.19, s.y * 0.82),
		]), Color(1.0, 0.96, 0.90, 0.035))

		# Twinkling pixel-art 4-point star sparkles around the Popushok
		for i in range(10):
			var fi := float(i)
			var ang := pulse * 0.55 + fi * TAU / 10.0
			var rx := floorf(cx + cos(ang) * (72.0 + float(i % 2) * 14.0))
			var ry := floorf(cy - 6.0 + sin(ang) * (50.0 + float(i % 3) * 7.0))
			var tw := 0.28 + 0.68 * (0.5 + 0.5 * sin(pulse * 2.8 + fi * 1.45))
			var col := spark_col if (i % 2 == 0) else sec_col
			var sc := Color(col.r, col.g, col.b, tw)
			if i % 3 == 0:
				draw_rect(Rect2(rx - 1.0, ry - 4.0, 2.0, 8.0), sc)
				draw_rect(Rect2(rx - 4.0, ry - 1.0, 8.0, 2.0), sc)
				draw_rect(Rect2(rx - 1.0, ry - 1.0, 2.0, 2.0), Color(1.0, 0.99, 0.92, tw))
			else:
				draw_rect(Rect2(rx, ry, 2.0, 2.0), sc)


var _active_slot: String = "head"
var _slot_btns: Dictionary = {}
var _slot_value_lbls: Dictionary = {}
var _icon_controls: Array[WardrobeIconControl] = []
var _items_grid: GridContainer
var _items_scroll: ScrollContainer
var _mirror_portrait: AnimatedPopushokPortrait
var _mirror_stage: MirrorStageCanvas
var _unlocked_lbl: Label
var _clock: float = 0.0


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	EventBus.salon_wardrobe_requested.connect(_open_salon)
	EventBus.wardrobe_changed.connect(_on_wardrobe_changed)
	EventBus.fluffiness_changed.connect(func(_v: int, _t: bool) -> void:
		if visible:
			_refresh_mirror_portrait()
	)
	EventBus.crown_changed.connect(func(_p: int, _g: bool) -> void:
		if visible:
			_refresh_mirror_portrait()
	)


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
	book.custom_minimum_size = Vector2(972, 596)
	book.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(34, 28))
	center.add_child(book)

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 12)
	book.add_child(root_vbox)

	# Header Row (all vertically centered cleanly)
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	root_vbox.add_child(hdr)

	var title_lbl := PopuhovoTheme.make_label(DataRegistry.loc("SALON_MODAL_TITLE"), 25, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	title_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(title_lbl)

	var hdr_sp := Control.new()
	hdr_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(hdr_sp)

	_unlocked_lbl = PopuhovoTheme.make_label("", 16, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_unlocked_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(_unlocked_lbl)

	var close_btn := PopuhovoTheme.make_button("✕ [Esc]", "", 16, Vector2(118, 40), 28)
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(_close_salon)
	hdr.add_child(close_btn)

	# Main Split: Left Mirror Column (292px) | Right Category Tabs + 2-Col Grid
	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 18)
	root_vbox.add_child(split)

	# Left Column: Mirror Stage + Parchment Outfit Ledger + Uniform Action Buttons
	var left_col := VBoxContainer.new()
	left_col.custom_minimum_size = Vector2(318, 0)
	left_col.add_theme_constant_override("separation", 10)
	split.add_child(left_col)

	var mirror_frame := Control.new()
	mirror_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mirror_frame.custom_minimum_size = Vector2(318, 234)
	mirror_frame.clip_contents = true
	left_col.add_child(mirror_frame)

	if ResourceLoader.exists(SALON_MIRROR_BG_PATH):
		var bg_rect := TextureRect.new()
		bg_rect.texture = load(SALON_MIRROR_BG_PATH)
		bg_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg_rect.stretch_mode = TextureRect.STRETCH_SCALE
		bg_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mirror_frame.add_child(bg_rect)

	_mirror_stage = MirrorStageCanvas.new()
	_mirror_stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	mirror_frame.add_child(_mirror_stage)

	var mirror_pad := MarginContainer.new()
	mirror_pad.set_anchors_preset(Control.PRESET_FULL_RECT)
	mirror_pad.add_theme_constant_override("margin_top", 40)
	mirror_pad.add_theme_constant_override("margin_bottom", 4)
	mirror_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mirror_frame.add_child(mirror_pad)

	var mirror_center := CenterContainer.new()
	mirror_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mirror_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mirror_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mirror_pad.add_child(mirror_center)

	_mirror_portrait = PopuhovoTheme.make_popushok_portrait("player_baby", "crown_grey", 2, true)
	_mirror_portrait.tooltip_text = "Погладить попушка"
	mirror_center.add_child(_mirror_portrait)

	if ResourceLoader.exists(SALON_MIRROR_FRAME_PATH):
		var frame_ov := TextureRect.new()
		frame_ov.texture = load(SALON_MIRROR_FRAME_PATH)
		frame_ov.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		frame_ov.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		frame_ov.stretch_mode = TextureRect.STRETCH_SCALE
		frame_ov.set_anchors_preset(Control.PRESET_FULL_RECT)
		frame_ov.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mirror_frame.add_child(frame_ov)

	# Parchment Outfit Summary Ledger Plaque (flush width with mirror)
	var summary_card := PanelContainer.new()
	summary_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var s_sb := StyleBoxFlat.new()
	s_sb.bg_color = Color(0.985, 0.955, 0.895, 1.0)
	s_sb.border_color = Color("c8ae7e")
	s_sb.set_border_width_all(2)
	s_sb.set_corner_radius_all(8)
	s_sb.content_margin_left = 12
	s_sb.content_margin_right = 12
	s_sb.content_margin_top = 8
	s_sb.content_margin_bottom = 8
	summary_card.add_theme_stylebox_override("panel", s_sb)
	left_col.add_child(summary_card)

	var summary_grid := GridContainer.new()
	summary_grid.columns = 2
	summary_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	summary_grid.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	summary_grid.add_theme_constant_override("h_separation", 8)
	summary_grid.add_theme_constant_override("v_separation", 4)
	summary_card.add_child(summary_grid)

	_slot_value_lbls.clear()
	for slot_id in SLOT_ORDER:
		var k_lbl := PopuhovoTheme.make_label(DataRegistry.loc(str(SLOT_KEYS[slot_id])), 14, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		k_lbl.custom_minimum_size = Vector2(72, 0)
		summary_grid.add_child(k_lbl)

		var v_lbl := PopuhovoTheme.make_label("—", 14, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_RIGHT)
		v_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		summary_grid.add_child(v_lbl)
		_slot_value_lbls[slot_id] = v_lbl

	var act_grid := HBoxContainer.new()
	act_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	act_grid.add_theme_constant_override("separation", 8)
	left_col.add_child(act_grid)

	var rand_btn := PopuhovoTheme.make_button(DataRegistry.loc("SALON_BTN_RANDOM"), "", 14, Vector2(150, 40), 28)
	rand_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rand_btn.pressed.connect(func() -> void:
		FluffSystem.randomize_wardrobe()
		AudioSystem.play_chirp("player_baby")
		if _mirror_portrait != null:
			_mirror_portrait.trigger_react(0.70)
	)
	act_grid.add_child(rand_btn)

	var clear_btn := PopuhovoTheme.make_button(DataRegistry.loc("SALON_BTN_CLEAR"), "", 14, Vector2(146, 40), 28)
	clear_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clear_btn.pressed.connect(func() -> void:
		FluffSystem.clear_wardrobe()
	)
	act_grid.add_child(clear_btn)

	var puff_btn := PopuhovoTheme.make_button(DataRegistry.loc("SALON_BTN_PUFF"), "", 15, Vector2(318, 40), 28)
	puff_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	puff_btn.pressed.connect(func() -> void:
		AudioSystem.play_chirp("trepuh_state" if FluffSystem.is_trepuh_state() else "player_baby")
		if _mirror_portrait != null:
			_mirror_portrait.trigger_react(0.85)
	)
	left_col.add_child(puff_btn)

	# Right Column: Category Tabs (flush full width) + Scrollable 2-Column Cards
	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 10)
	split.add_child(right_col)

	var slot_bar := HBoxContainer.new()
	slot_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slot_bar.add_theme_constant_override("separation", 8)
	right_col.add_child(slot_bar)

	for slot_id in SLOT_ORDER:
		var sbtn := PopuhovoTheme.make_button(DataRegistry.loc(str(SLOT_KEYS[slot_id])), "", 15, Vector2(114, 40), 28)
		sbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sbtn.pressed.connect(func() -> void: _switch_slot(slot_id))
		slot_bar.add_child(sbtn)
		_slot_btns[slot_id] = sbtn

	_items_scroll = ScrollContainer.new()
	_items_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_items_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_items_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_col.add_child(_items_scroll)

	_items_grid = GridContainer.new()
	_items_grid.columns = 2
	_items_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_items_grid.add_theme_constant_override("h_separation", 12)
	_items_grid.add_theme_constant_override("v_separation", 12)
	PopuhovoTheme.add_scroll_child(_items_scroll, _items_grid, 10)

	_refresh_all()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("toggle_pause"):
		get_viewport().set_input_as_handled()
		_close_salon()


func _open_salon() -> void:
	visible = true
	AudioSystem.play_page_turn()
	_refresh_all()
	PopuhovoTheme.sync_modal_lock(get_parent())


func _close_salon() -> void:
	visible = false
	PopuhovoTheme.sync_modal_lock(get_parent())


func _switch_slot(slot_id: String) -> void:
	_active_slot = slot_id
	_refresh_slot_tabs()
	_refresh_items_grid()


func _on_wardrobe_changed() -> void:
	_refresh_mirror_portrait()
	if visible:
		_refresh_equipped_summary()
		_refresh_items_grid()


func _refresh_all() -> void:
	_refresh_mirror_portrait()
	_refresh_slot_tabs()
	_refresh_equipped_summary()
	_refresh_items_grid()


func _refresh_mirror_portrait() -> void:
	if _mirror_portrait == null:
		return
	var is_gold := FluffSystem.is_gold_crown()
	var is_trep := FluffSystem.is_trepuh_state()
	var sp := "trepuh_state" if is_trep else "player_baby"
	var acc := "trepuh_burrs" if is_trep else ("crown_gold" if is_gold else "crown_grey")
	_mirror_portrait.set_species(sp, acc)


func _refresh_slot_tabs() -> void:
	for slot_id in SLOT_ORDER:
		var btn: Button = _slot_btns.get(slot_id, null)
		if btn != null:
			btn.modulate = Color(1.0, 0.96, 0.78, 1.0) if slot_id == _active_slot else Color(0.88, 0.84, 0.80, 0.90)


func _refresh_equipped_summary() -> void:
	if _unlocked_lbl != null:
		_unlocked_lbl.text = "Открыто: %d / %d" % [FluffSystem.get_unlocked_wardrobe_count(), DataRegistry.wardrobe_items.size()]
	for slot_id in SLOT_ORDER:
		var v_lbl: Label = _slot_value_lbls.get(slot_id, null)
		if v_lbl == null:
			continue
		var eq_id := FluffSystem.get_equipped_wardrobe(slot_id)
		if eq_id.is_empty():
			v_lbl.text = "—"
			v_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)
		else:
			var wd := DataRegistry.get_wardrobe_item(eq_id)
			v_lbl.text = DataRegistry.loc(str(wd.get("name_key", eq_id)))
			v_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)


func _refresh_items_grid() -> void:
	if _items_grid == null:
		return
	_icon_controls.clear()
	for ch in _items_grid.get_children():
		ch.queue_free()

	var slot_items := DataRegistry.get_wardrobe_for_slot(_active_slot)
	var eq_id := FluffSystem.get_equipped_wardrobe(_active_slot)

	for wd: Dictionary in slot_items:
		var wid := str(wd.get("id", ""))
		var unlocked := FluffSystem.is_wardrobe_unlocked(wid)
		var equipped := (eq_id == wid)

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(0, 198)
		var card_sb := StyleBoxFlat.new()
		card_sb.bg_color = Color(1.0, 0.955, 0.855, 1.0) if equipped else (Color(0.98, 0.955, 0.90, 1.0) if unlocked else Color(0.90, 0.87, 0.83, 0.92))
		card_sb.border_color = Color("d89a2c") if equipped else (Color("b59068") if unlocked else Color("9e9488"))
		card_sb.set_border_width_all(3 if equipped else 2)
		card_sb.set_corner_radius_all(8)
		card_sb.content_margin_left = 14
		card_sb.content_margin_right = 14
		card_sb.content_margin_top = 12
		card_sb.content_margin_bottom = 12
		card.add_theme_stylebox_override("panel", card_sb)
		_items_grid.add_child(card)

		var vcol := VBoxContainer.new()
		vcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vcol.size_flags_vertical = Control.SIZE_EXPAND_FILL
		vcol.add_theme_constant_override("separation", 8)
		card.add_child(vcol)

		# 1. Top Header: Rounded Cream Swatch + Title/Status
		var top_row := HBoxContainer.new()
		top_row.add_theme_constant_override("separation", 10)
		vcol.add_child(top_row)

		var swatch := PanelContainer.new()
		swatch.custom_minimum_size = Vector2(48, 48)
		var sw_sb := StyleBoxFlat.new()
		sw_sb.bg_color = Color(0.96, 0.91, 0.82, 1.0) if unlocked else Color(0.84, 0.81, 0.77, 1.0)
		sw_sb.border_color = Color("cfa968") if equipped else Color("d4bd94")
		sw_sb.set_border_width_all(2)
		sw_sb.set_corner_radius_all(8)
		swatch.add_theme_stylebox_override("panel", sw_sb)
		top_row.add_child(swatch)

		var sw_center := CenterContainer.new()
		sw_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sw_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
		swatch.add_child(sw_center)

		var ico := WardrobeIconControl.new()
		ico.item_id = wid
		sw_center.add_child(ico)
		_icon_controls.append(ico)

		var title_col := VBoxContainer.new()
		title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		title_col.add_theme_constant_override("separation", 2)
		top_row.add_child(title_col)

		var n_lbl := PopuhovoTheme.make_label(
			DataRegistry.loc(str(wd.get("name_key", wid))),
			16,
			PopuhovoTheme.INK_DARK if unlocked else PopuhovoTheme.INK_MUTED,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			true
		)
		n_lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		n_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		title_col.add_child(n_lbl)

		var status_txt := "✓ Надето" if equipped else ("Доступно" if unlocked else "🔒 Закрыто")
		var status_col := Color("2c6a38") if equipped else (Color("8a5a2b") if unlocked else PopuhovoTheme.INK_MUTED)
		var st_lbl := PopuhovoTheme.make_label(status_txt, 12, status_col, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		st_lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		title_col.add_child(st_lbl)

		# 2. Full-Width Body Description
		var desc_key := str(wd.get("desc_key", "")) if unlocked else str(wd.get("lock_key", ""))
		var d_lbl := PopuhovoTheme.make_label(DataRegistry.loc(desc_key), 14, PopuhovoTheme.INK_MUTED)
		d_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		d_lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vcol.add_child(d_lbl)

		# 3. Centered Footer Action Button
		var btn_wrap := CenterContainer.new()
		btn_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vcol.add_child(btn_wrap)

		var btn := PopuhovoTheme.make_button(
			DataRegistry.loc("SALON_UNEQUIP" if equipped else "SALON_EQUIP") if unlocked else "Закрыто",
			"",
			14,
			Vector2(158, 40),
			28
		)
		btn.disabled = not unlocked
		btn.pressed.connect(func() -> void:
			var next_id := "" if equipped else wid
			FluffSystem.set_equipped_wardrobe(_active_slot, next_id)
			if _mirror_portrait != null and not next_id.is_empty():
				_mirror_portrait.trigger_react(0.55)
		)
		btn_wrap.add_child(btn)


func _process(delta: float) -> void:
	if not visible:
		return
	_clock += delta
	if _mirror_stage != null:
		_mirror_stage.pulse = _clock
		_mirror_stage.queue_redraw()
	for ico in _icon_controls:
		if is_instance_valid(ico):
			ico.clock = _clock
			ico.queue_redraw()
