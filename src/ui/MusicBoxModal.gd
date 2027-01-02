class_name MusicBoxModal
extends CanvasLayer

## «Шкатулка песен Попухово» — Cozy 34-track storybook jukebox for all Suno songs & music-box melodies.

const PATH_ICON_MUSICBOX := "res://assets/original/icons/icon_deep_relic_musicbox.png"

const FILTER_TABS: Array[Dictionary] = [
	{"id": "all", "label": "Все (34)"},
	{"id": "home", "label": "Шкатулка и дом"},
	{"id": "world", "label": "Локации"},
	{"id": "fest", "label": "Праздники и сказки"},
]

var _root: Control
var _panel: PanelContainer
var _now_title_lbl: Label
var _now_cat_lbl: Label
var _play_toggle_btn: Button
var _return_bgm_btn: Button
var _filter_btns: Dictionary = {}
var _track_grid: GridContainer
var _track_btns: Dictionary = {}
var _scroll: ScrollContainer
var _active_filter: String = "all"
var _last_selected_track: String = "tin_nyan"
var _anim_clock: float = 0.0
var _note_badge_lbl: Label


func _init() -> void:
	name = "MusicBoxModal"
	layer = 22


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()

	if not EventBus.music_box_modal_requested.is_connected(open_modal):
		EventBus.music_box_modal_requested.connect(open_modal)
	if not EventBus.music_box_state_changed.is_connected(_on_music_box_state_changed):
		EventBus.music_box_state_changed.connect(_on_music_box_state_changed)
	if not EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.connect(close_modal)


func _exit_tree() -> void:
	if EventBus.music_box_modal_requested.is_connected(open_modal):
		EventBus.music_box_modal_requested.disconnect(open_modal)
	if EventBus.music_box_state_changed.is_connected(_on_music_box_state_changed):
		EventBus.music_box_state_changed.disconnect(_on_music_box_state_changed)
	if EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.disconnect(close_modal)


func is_modal_open() -> bool:
	return visible


func open_modal() -> void:
	visible = true
	AudioSystem.play_page_turn()
	_refresh_ui()
	_sync_lock()


func close_modal() -> void:
	if not visible:
		return
	visible = false
	AudioSystem.play_ui_click()
	_sync_lock()


func _sync_lock() -> void:
	var parent_node := get_parent()
	if parent_node != null:
		var ui_layer := parent_node.get_node_or_null("UILayer")
		if ui_layer != null:
			PopuhovoTheme.sync_modal_lock(ui_layer)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		var kc: Key = (event as InputEventKey).keycode
		if kc == KEY_ESCAPE:
			close_modal()
			get_viewport().set_input_as_handled()
		elif kc == KEY_LEFT:
			AudioSystem.prev_music_box_track()
			get_viewport().set_input_as_handled()
		elif kc == KEY_RIGHT:
			AudioSystem.next_music_box_track()
			get_viewport().set_input_as_handled()
		elif kc == KEY_SPACE:
			_on_play_toggle_pressed()
			get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not visible:
		return
	_anim_clock += delta
	if _note_badge_lbl != null:
		if AudioSystem.is_music_box_playing():
			var frames: Array[String] = ["♪ ♫", "♫ ♪", "♪ ✦ ♫", "♫ ✦ ♪"]
			var idx: int = int(floorf(_anim_clock * 2.4)) % frames.size()
			_note_badge_lbl.text = frames[idx]
		else:
			_note_badge_lbl.text = "♪"


func _build_ui() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var scrim := ColorRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.08, 0.04, 0.02, 0.62)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	scrim.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			close_modal()
	)
	_root.add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(820.0, 540.0)
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_box(18, 14))
	center.add_child(_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	_panel.add_child(vbox)

	# Header
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	vbox.add_child(hdr)

	if ResourceLoader.exists(PATH_ICON_MUSICBOX):
		var ico := TextureRect.new()
		ico.texture = load(PATH_ICON_MUSICBOX) as Texture2D
		ico.custom_minimum_size = Vector2(34.0, 34.0)
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		hdr.add_child(ico)

	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_theme_constant_override("separation", 1)
	hdr.add_child(title_box)

	var title_lbl := PopuhovoTheme.make_label("Шкатулка песен Попухово", 20, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	title_box.add_child(title_lbl)
	var sub_lbl := PopuhovoTheme.make_label("Включай любую песню — она продолжит играть, даже если закрыть шкатулку!", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
	title_box.add_child(sub_lbl)

	var close_btn := PopuhovoTheme.make_button("✕ [Esc]", "", 13, Vector2(90, 36), 14)
	close_btn.pressed.connect(close_modal)
	hdr.add_child(close_btn)

	# Now-Playing Wood Console
	var console := PanelContainer.new()
	console.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(14, 10))
	vbox.add_child(console)

	var c_vbox := VBoxContainer.new()
	c_vbox.add_theme_constant_override("separation", 8)
	console.add_child(c_vbox)

	var np_row := HBoxContainer.new()
	np_row.add_theme_constant_override("separation", 10)
	c_vbox.add_child(np_row)

	_note_badge_lbl = PopuhovoTheme.make_label("♪", 18, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, true, true)
	_note_badge_lbl.custom_minimum_size = Vector2(56.0, 24.0)
	np_row.add_child(_note_badge_lbl)

	var np_text := VBoxContainer.new()
	np_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	np_text.add_theme_constant_override("separation", 2)
	np_row.add_child(np_text)

	_now_title_lbl = PopuhovoTheme.make_label("Сейчас играет музыка локации", 15, Color("#fff5dc"), HORIZONTAL_ALIGNMENT_LEFT, true, true)
	np_text.add_child(_now_title_lbl)
	_now_cat_lbl = PopuhovoTheme.make_label("Выбери мелодию из списка ниже или нажми «Включить»", 12, Color("#dfd2b8"), HORIZONTAL_ALIGNMENT_LEFT)
	np_text.add_child(_now_cat_lbl)

	var ctrl_row := HBoxContainer.new()
	ctrl_row.add_theme_constant_override("separation", 8)
	ctrl_row.alignment = BoxContainer.ALIGNMENT_CENTER
	c_vbox.add_child(ctrl_row)

	var prev_btn := PopuhovoTheme.make_button("⏮ Пред.", "", 12, Vector2(104, 36), 14)
	prev_btn.pressed.connect(func() -> void:
		AudioSystem.prev_music_box_track()
	)
	ctrl_row.add_child(prev_btn)

	_play_toggle_btn = PopuhovoTheme.make_button("▶ Включить шкатулку", "", 13, Vector2(180, 36), 16)
	_play_toggle_btn.pressed.connect(_on_play_toggle_pressed)
	ctrl_row.add_child(_play_toggle_btn)

	var next_btn := PopuhovoTheme.make_button("След. ⏭", "", 12, Vector2(104, 36), 14)
	next_btn.pressed.connect(func() -> void:
		AudioSystem.next_music_box_track()
	)
	ctrl_row.add_child(next_btn)

	_return_bgm_btn = PopuhovoTheme.make_button("Вернуть музыку мира", "", 12, Vector2(174, 36), 16)
	_return_bgm_btn.pressed.connect(func() -> void:
		AudioSystem.stop_music_box(true)
	)
	ctrl_row.add_child(_return_bgm_btn)

	# Category Filter Row
	var filter_row := HBoxContainer.new()
	filter_row.add_theme_constant_override("separation", 6)
	filter_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(filter_row)

	_filter_btns.clear()
	for ft: Dictionary in FILTER_TABS:
		var fid: String = str(ft["id"])
		var btn := PopuhovoTheme.make_button(str(ft["label"]), "", 12, Vector2(140, 36), 12)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var cap_id: String = fid
		btn.pressed.connect(func() -> void:
			AudioSystem.play_ui_click()
			_active_filter = cap_id
			_rebuild_track_grid()
			_refresh_ui()
		)
		filter_row.add_child(btn)
		_filter_btns[fid] = btn

	# Track List Scroll Area
	var list_panel := PanelContainer.new()
	list_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(10, 8))
	vbox.add_child(list_panel)

	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	list_panel.add_child(_scroll)

	_track_grid = GridContainer.new()
	_track_grid.columns = 2
	_track_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_track_grid.add_theme_constant_override("h_separation", 8)
	_track_grid.add_theme_constant_override("v_separation", 6)
	_scroll.add_child(_track_grid)

	_rebuild_track_grid()
	_refresh_ui()


func _rebuild_track_grid() -> void:
	if _track_grid == null:
		return
	for ch in _track_grid.get_children():
		ch.queue_free()
	_track_btns.clear()

	var tracks: Array[Dictionary] = AudioSystem.get_jukebox_tracks()
	var idx: int = 0
	for tr: Dictionary in tracks:
		var cat: String = str(tr.get("category", "world"))
		if _active_filter != "all" and cat != _active_filter:
			continue
		idx += 1
		var tid: String = str(tr.get("id", ""))
		var title: String = str(tr.get("title", tid))
		var btn := PopuhovoTheme.make_button("♪ %s" % title, "", 12, Vector2(340, 38), 14)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.clip_text = true
		btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		var cap_tid: String = tid
		btn.pressed.connect(func() -> void:
			_last_selected_track = cap_tid
			if AudioSystem.is_music_box_playing() and AudioSystem.get_music_box_track_id() == cap_tid:
				AudioSystem.stop_music_box(true)
			else:
				AudioSystem.start_music_box(cap_tid, true)
		)
		_track_grid.add_child(btn)
		_track_btns[tid] = btn


func _on_play_toggle_pressed() -> void:
	if AudioSystem.is_music_box_playing():
		AudioSystem.stop_music_box(true)
	else:
		AudioSystem.start_music_box(_last_selected_track, true)


func _on_music_box_state_changed(_is_playing: bool, track_id: String, _title: String) -> void:
	if not track_id.is_empty():
		_last_selected_track = track_id
	if visible:
		_refresh_ui()


func _refresh_ui() -> void:
	var playing: bool = AudioSystem.is_music_box_playing()
	var info: Dictionary = AudioSystem.get_music_box_track_info()
	var active_id: String = str(info.get("id", ""))
	if playing and not active_id.is_empty():
		_last_selected_track = active_id
		_now_title_lbl.text = "▶ %s" % str(info.get("title", active_id))
		_now_cat_lbl.text = "%s · Фоновая музыка локации приглушена" % str(info.get("subtitle", "Мелодия Попухово"))
		_play_toggle_btn.text = "⏹ Остановить"
		_return_bgm_btn.disabled = false
	else:
		_now_title_lbl.text = "Сейчас играет музыка текущей локации"
		_now_cat_lbl.text = "Выбери любую из 34 песен — она заиграет сразу!"
		_play_toggle_btn.text = "▶ Включить шкатулку"
		_return_bgm_btn.disabled = true

	for fid: String in _filter_btns.keys():
		var fb: Button = _filter_btns[fid] as Button
		if fb != null:
			fb.modulate = Color(1.0, 0.94, 0.72) if fid == _active_filter else Color(0.86, 0.82, 0.76)

	for tid: String in _track_btns.keys():
		var tb: Button = _track_btns[tid] as Button
		if tb == null:
			continue
		var tr_info: Dictionary = AudioSystem.get_jukebox_track_by_id(tid)
		var base_title: String = str(tr_info.get("title", tid))
		if playing and tid == active_id:
			tb.text = "▶ %s" % base_title
			tb.modulate = Color(1.0, 0.92, 0.62)
		else:
			tb.text = "♪ %s" % base_title
			tb.modulate = Color(1.0, 1.0, 1.0)
