class_name PauseMenu
extends Control

## Cozy wooden Pause Menu overlay toggled by Esc or the top-right HUD menu button.

var _card: PanelContainer
var _sound_btn: Button
var _load_btn: Button
var _day_btn: Button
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
	_card.custom_minimum_size = Vector2(332, 0)
	_card.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_box(22, 20))
	add_child(_card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	_card.add_child(vbox)

	var head_center := CenterContainer.new()
	vbox.add_child(head_center)
	var badge := PanelContainer.new()
	badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	badge.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(28, 8))
	head_center.add_child(badge)
	var pause_lbl := PopuhovoTheme.make_label(DataRegistry.loc("UI_PAUSE"), 30, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, true)
	pause_lbl.add_theme_color_override("font_outline_color", Color(0.18, 0.09, 0.04, 1.0))
	pause_lbl.add_theme_constant_override("outline_size", 3)
	badge.add_child(pause_lbl)

	var resume_btn := PopuhovoTheme.make_button(
		DataRegistry.loc("UI_RESUME"), "%sicon_fluff.png" % PopuhovoTheme.UI_DIR, 22, Vector2(268, 56), 22
	)
	resume_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	resume_btn.pressed.connect(_close_pause)
	vbox.add_child(resume_btn)

	var save_btn := PopuhovoTheme.make_button(
		DataRegistry.loc("UI_SAVE"), "%sicon_save.png" % PopuhovoTheme.UI_DIR, 20, Vector2(268, 54), 22
	)
	save_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	save_btn.pressed.connect(func() -> void:
		SaveSystem.save_game()
		_refresh_buttons()
	)
	vbox.add_child(save_btn)

	_load_btn = PopuhovoTheme.make_button(
		DataRegistry.loc("UI_LOAD"), "%sicon_load.png" % PopuhovoTheme.UI_DIR, 20, Vector2(268, 54), 22
	)
	_load_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_load_btn.pressed.connect(func() -> void:
		SaveSystem.load_game()
		_close_pause()
	)
	vbox.add_child(_load_btn)

	_day_btn = PopuhovoTheme.make_button(
		"День / Ночь [N]", "%sicon_night.png" % PopuhovoTheme.UI_DIR, 20, Vector2(268, 54), 22
	)
	_day_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_day_btn.pressed.connect(func() -> void:
		TimeSystem.toggle_day_night()
		_refresh_buttons()
	)
	vbox.add_child(_day_btn)

	_sound_btn = PopuhovoTheme.make_button(
		"Звук: Вкл [M]", "%sicon_sound_on.png" % PopuhovoTheme.UI_DIR, 20, Vector2(268, 54), 22
	)
	_sound_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_sound_btn.pressed.connect(func() -> void:
		AudioSystem.toggle_mute()
		_refresh_buttons()
	)
	vbox.add_child(_sound_btn)

	var title_btn := PopuhovoTheme.make_button(
		DataRegistry.loc("UI_TO_TITLE"), "%sicon_menu.png" % PopuhovoTheme.UI_DIR, 20, Vector2(268, 54), 22
	)
	title_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	title_btn.pressed.connect(func() -> void:
		_close_pause()
		EventBus.return_to_title_requested.emit()
	)
	vbox.add_child(title_btn)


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
	for sibling_name in ["TitleMenu", "JournalModal", "DialogueBox", "PuhflixOverlay", "SalonWardrobeModal", "MinigamesModal", "GreenhouseGardenModal", "PostboxModal"]:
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


func _process(_delta: float) -> void:
	if visible and (AudioSystem.muted != _last_muted or TimeSystem.is_night() != _last_night):
		_refresh_buttons()
