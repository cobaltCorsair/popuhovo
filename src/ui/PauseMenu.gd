class_name PauseMenu
extends Control

## Cozy wooden Pause Menu overlay toggled by Esc or the top-right HUD menu button.

var _card: PanelContainer
var _sound_btn: Button
var _load_btn: Button
var _day_btn: Button
var _music_slider: HSlider
var _amb_slider: HSlider
var _sfx_slider: HSlider
var _music_pct_lbl: Label
var _amb_pct_lbl: Label
var _sfx_pct_lbl: Label
var _grabber_tex: Texture2D
var _last_muted: bool = false
var _last_night: bool = false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	EventBus.pause_toggle_requested.connect(_toggle_pause)
	get_viewport().size_changed.connect(_sync_layout)
	resized.connect(_sync_layout)
	if _card != null:
		_card.resized.connect(_sync_layout)
	call_deferred("_sync_layout")


func _build_ui() -> void:
	var scrim := ColorRect.new()
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.05, 0.06, 0.08, 0.48)
	add_child(scrim)

	_card = PanelContainer.new()
	_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_card.custom_minimum_size = Vector2(360, 0)
	_card.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_box(22, 18))
	add_child(_card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	_card.add_child(vbox)

	var head_center := CenterContainer.new()
	vbox.add_child(head_center)
	var badge := PanelContainer.new()
	badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	badge.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(28, 7))
	head_center.add_child(badge)
	var pause_lbl := PopuhovoTheme.make_label(DataRegistry.loc("UI_PAUSE"), 28, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, true)
	pause_lbl.add_theme_color_override("font_outline_color", Color(0.18, 0.09, 0.04, 1.0))
	pause_lbl.add_theme_constant_override("outline_size", 3)
	badge.add_child(pause_lbl)

	var resume_btn := PopuhovoTheme.make_button(
		DataRegistry.loc("UI_RESUME"), "%sicon_fluff.png" % PopuhovoTheme.UI_DIR, 21, Vector2(288, 50), 22
	)
	resume_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	resume_btn.pressed.connect(_close_pause)
	vbox.add_child(resume_btn)

	var save_btn := PopuhovoTheme.make_button(
		DataRegistry.loc("UI_SAVE"), "%sicon_save.png" % PopuhovoTheme.UI_DIR, 19, Vector2(288, 48), 22
	)
	save_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	save_btn.pressed.connect(func() -> void:
		SaveSystem.save_game()
		_refresh_buttons()
	)
	vbox.add_child(save_btn)

	_load_btn = PopuhovoTheme.make_button(
		DataRegistry.loc("UI_LOAD"), "%sicon_load.png" % PopuhovoTheme.UI_DIR, 19, Vector2(288, 48), 22
	)
	_load_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_load_btn.pressed.connect(func() -> void:
		SaveSystem.load_game()
		_close_pause()
	)
	vbox.add_child(_load_btn)

	_day_btn = PopuhovoTheme.make_button(
		"День / Ночь [N]", "%sicon_night.png" % PopuhovoTheme.UI_DIR, 19, Vector2(288, 48), 22
	)
	_day_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_day_btn.pressed.connect(func() -> void:
		TimeSystem.toggle_day_night()
		_refresh_buttons()
	)
	vbox.add_child(_day_btn)

	_sound_btn = PopuhovoTheme.make_button(
		"Звук: Вкл [M]", "%sicon_sound_on.png" % PopuhovoTheme.UI_DIR, 19, Vector2(288, 48), 22
	)
	_sound_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_sound_btn.pressed.connect(func() -> void:
		AudioSystem.toggle_mute()
		_refresh_buttons()
	)
	vbox.add_child(_sound_btn)

	# Compact volume mixer card above Title button
	var vol_box := PanelContainer.new()
	vol_box.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	vol_box.custom_minimum_size = Vector2(288, 0)
	vol_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vol_box.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 8))
	vbox.add_child(vol_box)

	var vol_vbox := VBoxContainer.new()
	vol_vbox.add_theme_constant_override("separation", 4)
	vol_box.add_child(vol_vbox)

	var vol_title := PopuhovoTheme.make_label("Громкость", 15, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	vol_vbox.add_child(vol_title)

	var m_row := _make_volume_row("Музыка", AudioSystem.music_volume, func(val: float) -> void:
		AudioSystem.set_music_volume(val)
		if _music_pct_lbl != null:
			_music_pct_lbl.text = "%d%%" % int(round(val * 100.0))
	)
	_music_slider = m_row["slider"] as HSlider
	_music_pct_lbl = m_row["pct"] as Label
	vol_vbox.add_child(m_row["row"] as Control)

	var a_row := _make_volume_row("Природа", AudioSystem.ambience_volume, func(val: float) -> void:
		AudioSystem.set_ambience_volume(val)
		if _amb_pct_lbl != null:
			_amb_pct_lbl.text = "%d%%" % int(round(val * 100.0))
	)
	_amb_slider = a_row["slider"] as HSlider
	_amb_pct_lbl = a_row["pct"] as Label
	vol_vbox.add_child(a_row["row"] as Control)

	var s_row := _make_volume_row("Эффекты", AudioSystem.sfx_volume, func(val: float) -> void:
		AudioSystem.set_sfx_volume(val)
		if _sfx_pct_lbl != null:
			_sfx_pct_lbl.text = "%d%%" % int(round(val * 100.0))
	)
	_sfx_slider = s_row["slider"] as HSlider
	_sfx_pct_lbl = s_row["pct"] as Label
	vol_vbox.add_child(s_row["row"] as Control)

	var title_btn := PopuhovoTheme.make_button(
		DataRegistry.loc("UI_TO_TITLE"), "%sicon_menu.png" % PopuhovoTheme.UI_DIR, 19, Vector2(288, 48), 22
	)
	title_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	title_btn.pressed.connect(func() -> void:
		_close_pause()
		EventBus.return_to_title_requested.emit()
	)
	vbox.add_child(title_btn)


func _get_grabber_tex() -> Texture2D:
	if _grabber_tex != null:
		return _grabber_tex
	var img := Image.create(12, 14, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var border := Color(0.24, 0.12, 0.04, 1.0)
	var fill := Color(0.99, 0.85, 0.38, 1.0)
	var hi := Color(1.0, 0.96, 0.78, 1.0)
	for y in range(14):
		for x in range(12):
			if (x == 0 or x == 11) and (y == 0 or y == 13):
				continue
			if x == 0 or x == 11 or y == 0 or y == 13:
				img.set_pixel(x, y, border)
			elif y <= 3:
				img.set_pixel(x, y, hi)
			else:
				img.set_pixel(x, y, fill)
	_grabber_tex = ImageTexture.create_from_image(img)
	return _grabber_tex


func _make_volume_row(label_text: String, initial_val: float, on_change: Callable) -> Dictionary:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)

	var name_lbl := PopuhovoTheme.make_label(label_text, 14, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	name_lbl.custom_minimum_size = Vector2(76, 22)
	row.add_child(name_lbl)

	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = clampf(initial_val, 0.0, 1.0)
	slider.custom_minimum_size = Vector2(124, 22)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.focus_mode = Control.FOCUS_NONE
	slider.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var track_bg := StyleBoxFlat.new()
	track_bg.bg_color = Color(0.14, 0.07, 0.03, 0.95)
	track_bg.border_color = Color(0.42, 0.25, 0.12, 0.9)
	track_bg.set_border_width_all(1)
	track_bg.set_corner_radius_all(3)
	track_bg.content_margin_top = 4
	track_bg.content_margin_bottom = 4

	var fill_area := StyleBoxFlat.new()
	fill_area.bg_color = Color(0.92, 0.75, 0.30, 1.0)
	fill_area.set_corner_radius_all(3)
	fill_area.content_margin_top = 4
	fill_area.content_margin_bottom = 4

	var fill_hi := StyleBoxFlat.new()
	fill_hi.bg_color = Color(0.99, 0.85, 0.38, 1.0)
	fill_hi.set_corner_radius_all(3)
	fill_hi.content_margin_top = 4
	fill_hi.content_margin_bottom = 4

	var grab := _get_grabber_tex()
	slider.add_theme_stylebox_override("slider", track_bg)
	slider.add_theme_stylebox_override("grabber_area", fill_area)
	slider.add_theme_stylebox_override("grabber_area_highlight", fill_hi)
	slider.add_theme_icon_override("grabber", grab)
	slider.add_theme_icon_override("grabber_highlight", grab)
	slider.value_changed.connect(on_change)
	row.add_child(slider)

	var pct_lbl := PopuhovoTheme.make_label("%d%%" % int(round(clampf(initial_val, 0.0, 1.0) * 100.0)), 14, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	pct_lbl.custom_minimum_size = Vector2(44, 22)
	row.add_child(pct_lbl)

	return {"row": row, "slider": slider, "pct": pct_lbl}


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_pause"):
		if _blocking_sibling_open():
			return
		get_viewport().set_input_as_handled()
		_toggle_pause()


func _blocking_sibling_open() -> bool:
	var parent := get_parent()
	if parent == null:
		return false
	for sibling_name in ["TitleMenu", "JournalModal", "DialogueBox", "PuhflixOverlay", "SalonWardrobeModal", "MinigamesModal", "GreenhouseGardenModal", "PostboxModal", "AlbumModal", "PhotoModeOverlay", "SwampMasterModal"]:
		var n := parent.get_node_or_null(sibling_name) as Control
		if n != null and n.visible:
			return true
	return false


func _toggle_pause() -> void:
	if visible:
		_close_pause()
	else:
		var parent := get_parent()
		if parent != null:
			var title := parent.get_node_or_null("TitleMenu") as Control
			if title != null and title.visible:
				return
		visible = true
		_refresh_buttons()
		PopuhovoTheme.sync_modal_lock(get_parent())
		call_deferred("_sync_layout")


func _sync_layout() -> void:
	if _card == null:
		return
	var vp := get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var need := _card.get_combined_minimum_size()
	if need.x <= 0.0 or need.y <= 0.0:
		return
	var s := clampf(minf((vp.x - 32.0) / need.x, (vp.y - 32.0) / need.y), 0.45, 1.0)
	_card.size = need
	_card.pivot_offset = need * 0.5
	_card.scale = Vector2(s, s)
	_card.position = (vp - need) * 0.5


func _close_pause() -> void:
	visible = false
	PopuhovoTheme.sync_modal_lock(get_parent())


func _refresh_buttons() -> void:
	if _load_btn != null:
		_load_btn.disabled = not SaveSystem.has_save()
	if _sound_btn != null:
		_last_muted = AudioSystem.muted
		var state := "Выкл" if AudioSystem.muted else "Вкл"
		_sound_btn.text = "%s: %s [M]" % [DataRegistry.loc("HUD_BTN_SOUND"), state]
		_sound_btn.icon = load("%s%s" % [PopuhovoTheme.UI_DIR, "icon_sound_off.png" if AudioSystem.muted else "icon_sound_on.png"])
	if _day_btn != null:
		_last_night = TimeSystem.is_night()
		var sky := DataRegistry.loc("HUD_NIGHT") if _last_night else DataRegistry.loc("HUD_DAY")
		_day_btn.text = "%s: %s [N]" % [DataRegistry.loc("HUD_BTN_DAYNIGHT"), sky]
		_day_btn.icon = load("%s%s" % [PopuhovoTheme.UI_DIR, "icon_day.png" if _last_night else "icon_night.png"])
	if _music_slider != null:
		_music_slider.set_value_no_signal(AudioSystem.music_volume)
	if _music_pct_lbl != null:
		_music_pct_lbl.text = "%d%%" % int(round(AudioSystem.music_volume * 100.0))
	if _amb_slider != null:
		_amb_slider.set_value_no_signal(AudioSystem.ambience_volume)
	if _amb_pct_lbl != null:
		_amb_pct_lbl.text = "%d%%" % int(round(AudioSystem.ambience_volume * 100.0))
	if _sfx_slider != null:
		_sfx_slider.set_value_no_signal(AudioSystem.sfx_volume)
	if _sfx_pct_lbl != null:
		_sfx_pct_lbl.text = "%d%%" % int(round(AudioSystem.sfx_volume * 100.0))


func _process(_delta: float) -> void:
	if visible and (AudioSystem.muted != _last_muted or TimeSystem.is_night() != _last_night):
		_refresh_buttons()
