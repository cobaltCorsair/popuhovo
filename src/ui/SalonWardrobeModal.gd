class_name SalonWardrobeModal
extends Control

## Cozy Salon «Пухмух» Wardrobe & Customization modal with live AnimatedPopushokPortrait
## mirror stage, 4 accessory slot tabs, instant equip/unequip, randomize, and unlock tracking.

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
		custom_minimum_size = Vector2(48, 48)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		WardrobeArt.draw_item_icon(self, item_id, size, clock)


class MirrorStageCanvas extends Control:
	var pulse: float = 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var s := size
		# Soft rosy-gold salon vanity backdrop glow
		draw_circle(Vector2(s.x * 0.5, s.y * 0.54), 68.0 + sin(pulse * 1.8) * 3.0, Color(1.0, 0.88, 0.92, 0.42))
		draw_circle(Vector2(s.x * 0.5, s.y * 0.54), 46.0, Color(1.0, 0.95, 0.86, 0.55))
		draw_circle(Vector2(s.x * 0.5, s.y * 0.86), 54.0, Color(0.84, 0.64, 0.72, 0.28))
		var aura_cfg := WardrobeArt.get_aura_config(FluffSystem.get_equipped_wardrobe("aura"))
		var spark_col: Color = aura_cfg.get("primary", Color(1.0, 0.88, 0.48))
		for i in range(8):
			var fi := float(i)
			var ang := pulse * 0.7 + fi * TAU / 8.0
			var rx := s.x * 0.5 + cos(ang) * 76.0
			var ry := s.y * 0.52 + sin(ang) * 62.0
			var a := 0.35 + 0.55 * (0.5 + 0.5 * sin(pulse * 2.6 + fi * 1.3))
			draw_rect(Rect2(floorf(rx), floorf(ry), 3.0, 3.0), Color(spark_col.r, spark_col.g, spark_col.b, a))


var _active_slot: String = "head"
var _slot_btns: Dictionary = {}
var _items_grid: GridContainer
var _items_scroll: ScrollContainer
var _mirror_portrait: AnimatedPopushokPortrait
var _mirror_stage: MirrorStageCanvas
var _unlocked_lbl: Label
var _equipped_lbl: Label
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
	book.custom_minimum_size = Vector2(930, 560)
	book.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(30, 22))
	center.add_child(book)

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 12)
	book.add_child(root_vbox)

	# Header Row
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	root_vbox.add_child(hdr)

	var title_lbl := PopuhovoTheme.make_label(DataRegistry.loc("SALON_MODAL_TITLE"), 26, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	hdr.add_child(title_lbl)

	var hdr_sp := Control.new()
	hdr_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(hdr_sp)

	_unlocked_lbl = PopuhovoTheme.make_label("", 17, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	hdr.add_child(_unlocked_lbl)

	var close_btn := PopuhovoTheme.make_button("✕ [Esc]", "", 17, Vector2(102, 40), 12)
	close_btn.pressed.connect(_close_salon)
	hdr.add_child(close_btn)

	# Main Split: Left Mirror Stage | Right Category Tabs + Grid
	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 18)
	root_vbox.add_child(split)

	# Left Column: Mirror Stage + Controls
	var left_col := VBoxContainer.new()
	left_col.custom_minimum_size = Vector2(288, 0)
	left_col.add_theme_constant_override("separation", 10)
	split.add_child(left_col)

	var mirror_frame := PanelContainer.new()
	mirror_frame.custom_minimum_size = Vector2(284, 240)
	var m_sb := StyleBoxFlat.new()
	m_sb.bg_color = Color(0.99, 0.94, 0.96, 1.0)
	m_sb.border_color = Color("d8a45c")
	m_sb.set_border_width_all(3)
	m_sb.set_corner_radius_all(12)
	mirror_frame.add_theme_stylebox_override("panel", m_sb)
	left_col.add_child(mirror_frame)

	var mirror_box := Control.new()
	mirror_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	mirror_box.clip_contents = true
	mirror_frame.add_child(mirror_box)

	_mirror_stage = MirrorStageCanvas.new()
	_mirror_stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	mirror_box.add_child(_mirror_stage)

	var mirror_center := CenterContainer.new()
	mirror_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	mirror_box.add_child(mirror_center)

	_mirror_portrait = PopuhovoTheme.make_popushok_portrait("player_baby", "crown_grey", 3, true)
	_mirror_portrait.tooltip_text = "Погладить попушка"
	mirror_center.add_child(_mirror_portrait)

	_equipped_lbl = PopuhovoTheme.make_label("", 15, PopuhovoTheme.INK_DARK)
	_equipped_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_equipped_lbl.custom_minimum_size = Vector2(280, 94)
	left_col.add_child(_equipped_lbl)

	var act_grid := HBoxContainer.new()
	act_grid.add_theme_constant_override("separation", 8)
	left_col.add_child(act_grid)

	var rand_btn := PopuhovoTheme.make_button(DataRegistry.loc("SALON_BTN_RANDOM"), "", 15, Vector2(138, 40), 10)
	rand_btn.pressed.connect(func() -> void:
		FluffSystem.randomize_wardrobe()
		AudioSystem.play_chirp("player_baby")
		if _mirror_portrait != null:
			_mirror_portrait.trigger_react(0.70)
	)
	act_grid.add_child(rand_btn)

	var clear_btn := PopuhovoTheme.make_button(DataRegistry.loc("SALON_BTN_CLEAR"), "", 15, Vector2(138, 40), 10)
	clear_btn.pressed.connect(func() -> void:
		FluffSystem.clear_wardrobe()
	)
	act_grid.add_child(clear_btn)

	var puff_btn := PopuhovoTheme.make_button(DataRegistry.loc("SALON_BTN_PUFF"), "", 15, Vector2(284, 40), 10)
	puff_btn.pressed.connect(func() -> void:
		AudioSystem.play_chirp("trepuh_state" if FluffSystem.is_trepuh_state() else "player_baby")
		if _mirror_portrait != null:
			_mirror_portrait.trigger_react(0.85)
	)
	left_col.add_child(puff_btn)

	# Right Column: Category Tabs + Wardrobe Cards
	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 10)
	split.add_child(right_col)

	var slot_bar := HBoxContainer.new()
	slot_bar.add_theme_constant_override("separation", 8)
	right_col.add_child(slot_bar)

	for slot_id in SLOT_ORDER:
		var sbtn := PopuhovoTheme.make_button(DataRegistry.loc(str(SLOT_KEYS[slot_id])), "", 16, Vector2(130, 40), 12)
		sbtn.pressed.connect(func() -> void: _switch_slot(slot_id))
		slot_bar.add_child(sbtn)
		_slot_btns[slot_id] = sbtn

	_items_scroll = ScrollContainer.new()
	_items_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_items_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.add_child(_items_scroll)

	_items_grid = GridContainer.new()
	_items_grid.columns = 2
	_items_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_items_grid.add_theme_constant_override("h_separation", 12)
	_items_grid.add_theme_constant_override("v_separation", 12)
	_items_scroll.add_child(_items_grid)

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
	if _equipped_lbl == null:
		return
	var lines: Array[String] = []
	for slot_id in SLOT_ORDER:
		var sname := DataRegistry.loc(str(SLOT_KEYS[slot_id]))
		var eq_id := FluffSystem.get_equipped_wardrobe(slot_id)
		var val_txt := "—"
		if not eq_id.is_empty():
			var wd := DataRegistry.get_wardrobe_item(eq_id)
			val_txt = DataRegistry.loc(str(wd.get("name_key", eq_id)))
		lines.append("%s: %s" % [sname, val_txt])
	_equipped_lbl.text = "\n".join(lines)


func _refresh_items_grid() -> void:
	if _items_grid == null:
		return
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
		var card_sb := StyleBoxFlat.new()
		card_sb.bg_color = Color(1.0, 0.95, 0.84, 1.0) if equipped else (Color(0.98, 0.95, 0.89, 1.0) if unlocked else Color(0.89, 0.86, 0.82, 0.92))
		card_sb.border_color = Color("d89a2c") if equipped else (Color("b59068") if unlocked else Color("9e9488"))
		card_sb.set_border_width_all(3 if equipped else 2)
		card_sb.set_corner_radius_all(8)
		card_sb.content_margin_left = 12
		card_sb.content_margin_right = 12
		card_sb.content_margin_top = 10
		card_sb.content_margin_bottom = 10
		card.add_theme_stylebox_override("panel", card_sb)
		_items_grid.add_child(card)

		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 10)
		card.add_child(hbox)

		var ico := WardrobeIconControl.new()
		ico.item_id = wid
		hbox.add_child(ico)

		var vcol := VBoxContainer.new()
		vcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vcol.add_theme_constant_override("separation", 4)
		hbox.add_child(vcol)

		var title_txt := DataRegistry.loc(str(wd.get("name_key", wid)))
		if not unlocked:
			title_txt = DataRegistry.loc("SALON_LOCKED_PREFIX") + title_txt
		var n_lbl := PopuhovoTheme.make_label(title_txt, 16, PopuhovoTheme.INK_DARK if unlocked else PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		n_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vcol.add_child(n_lbl)

		var desc_key := str(wd.get("desc_key", "")) if unlocked else str(wd.get("lock_key", ""))
		var d_lbl := PopuhovoTheme.make_label(DataRegistry.loc(desc_key), 13, PopuhovoTheme.INK_MUTED)
		d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vcol.add_child(d_lbl)

		var btn := PopuhovoTheme.make_button(
			DataRegistry.loc("SALON_UNEQUIP" if equipped else "SALON_EQUIP") if unlocked else "Закрыто",
			"",
			14,
			Vector2(108, 32),
			10
		)
		btn.disabled = not unlocked
		btn.pressed.connect(func() -> void:
			var next_id := "" if equipped else wid
			FluffSystem.set_equipped_wardrobe(_active_slot, next_id)
			if _mirror_portrait != null and not next_id.is_empty():
				_mirror_portrait.trigger_react(0.55)
		)
		vcol.add_child(btn)


func _process(delta: float) -> void:
	if not visible:
		return
	_clock += delta
	if _mirror_stage != null:
		_mirror_stage.pulse = _clock
		_mirror_stage.queue_redraw()
	if _items_grid != null:
		for card in _items_grid.get_children():
			for child in card.get_children():
				if child is HBoxContainer:
					for sub in child.get_children():
						if sub is WardrobeIconControl:
							(sub as WardrobeIconControl).clock = _clock
							(sub as WardrobeIconControl).queue_redraw()
