class_name TitleMenu
extends Control

## Live-village Title Screen featuring the carved mossy signboard crest over Popuhovo.

var _stack: VBoxContainer
var _continue_btn: Button
var _sound_btn: Button
var _last_muted: bool = false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	EventBus.return_to_title_requested.connect(_open_title)
	get_viewport().size_changed.connect(_sync_layout)
	resized.connect(_sync_layout)
	if _stack != null:
		_stack.resized.connect(_sync_layout)
	call_deferred("_on_shown_sync")
	call_deferred("_sync_layout")


func _build_ui() -> void:
	var scrim := ColorRect.new()
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.06, 0.08, 0.05, 0.34)
	add_child(scrim)

	_stack = VBoxContainer.new()
	_stack.alignment = BoxContainer.ALIGNMENT_CENTER
	_stack.add_theme_constant_override("separation", 10)
	add_child(_stack)

	# Carved mossy title crest with crisp engine text centered inside the scroll
	var crest_holder := Control.new()
	crest_holder.custom_minimum_size = Vector2(460, 253)
	_stack.add_child(crest_holder)

	var crest_tex := TextureRect.new()
	crest_tex.texture = load("%sui_title_crest.png" % PopuhovoTheme.UI_DIR)
	crest_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	crest_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	crest_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crest_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crest_holder.add_child(crest_tex)

	var scroll_box := VBoxContainer.new()
	scroll_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll_box.offset_left = 88
	scroll_box.offset_right = -88
	scroll_box.offset_top = 74
	scroll_box.offset_bottom = -62
	scroll_box.alignment = BoxContainer.ALIGNMENT_CENTER
	scroll_box.add_theme_constant_override("separation", 5)
	crest_holder.add_child(scroll_box)

	var title_lbl := PopuhovoTheme.make_label(
		DataRegistry.loc("TITLE_MAIN"), 42, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, true
	)
	title_lbl.add_theme_color_override("font_outline_color", PopuhovoTheme.GOLD_ACCENT)
	title_lbl.add_theme_constant_override("outline_size", 3)
	scroll_box.add_child(title_lbl)

	var sub_lbl := PopuhovoTheme.make_label(
		DataRegistry.loc("TITLE_SUB"), 14, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, true
	)
	scroll_box.add_child(sub_lbl)

	# Button card
	var card_center := CenterContainer.new()
	_stack.add_child(card_center)

	var card := PanelContainer.new()
	card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	card.custom_minimum_size = Vector2(334, 0)
	card.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box(34, 28))
	card_center.add_child(card)

	var btns := VBoxContainer.new()
	btns.add_theme_constant_override("separation", 9)
	card.add_child(btns)

	var play_btn := PopuhovoTheme.make_button(
		DataRegistry.loc("UI_PLAY"), "%sicon_fluff.png" % PopuhovoTheme.UI_DIR, 21, Vector2(266, 50), 30
	)
	play_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	play_btn.pressed.connect(_start_new_game)
	btns.add_child(play_btn)

	_continue_btn = PopuhovoTheme.make_button(
		DataRegistry.loc("UI_CONTINUE"), "%sicon_load.png" % PopuhovoTheme.UI_DIR, 20, Vector2(266, 48), 30
	)
	_continue_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_continue_btn.pressed.connect(func() -> void:
		SaveSystem.load_game()
		_close_title()
	)
	btns.add_child(_continue_btn)

	var journal_btn := PopuhovoTheme.make_button(
		DataRegistry.loc("HUD_BTN_JOURNAL"), "%sicon_journal.png" % PopuhovoTheme.UI_DIR, 20, Vector2(266, 48), 30
	)
	journal_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	journal_btn.pressed.connect(func() -> void: EventBus.journal_toggle_requested.emit())
	btns.add_child(journal_btn)

	_sound_btn = PopuhovoTheme.make_button(
		_sound_label_text(), "%sicon_sound_on.png" % PopuhovoTheme.UI_DIR, 19, Vector2(266, 48), 30
	)
	_sound_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_sound_btn.pressed.connect(func() -> void:
		AudioSystem.toggle_mute()
		_refresh_buttons()
	)
	btns.add_child(_sound_btn)

	var quit_btn := PopuhovoTheme.make_button(
		DataRegistry.loc("UI_QUIT"), "", 19, Vector2(266, 48), 30
	)
	quit_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	quit_btn.visible = not OS.has_feature("web")
	quit_btn.pressed.connect(func() -> void: get_tree().quit())
	btns.add_child(quit_btn)


func _sound_label_text() -> String:
	var state := "Выкл" if AudioSystem.muted else "Вкл"
	return "%s: %s" % [DataRegistry.loc("HUD_BTN_SOUND"), state]


func _refresh_buttons() -> void:
	if _continue_btn != null:
		_continue_btn.disabled = not SaveSystem.has_save()
	if _sound_btn != null:
		_last_muted = AudioSystem.muted
		_sound_btn.text = _sound_label_text()
		_sound_btn.icon = load("%s%s" % [PopuhovoTheme.UI_DIR, "icon_sound_off.png" if AudioSystem.muted else "icon_sound_on.png"])


func _sync_layout() -> void:
	if _stack == null:
		return
	var vp := get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var need := _stack.get_combined_minimum_size()
	if need.x <= 0.0 or need.y <= 0.0:
		return
	var s := clampf(minf((vp.x - 32.0) / need.x, (vp.y - 32.0) / need.y), 0.45, 1.0)
	_stack.size = need
	_stack.pivot_offset = need * 0.5
	_stack.scale = Vector2(s, s)
	_stack.position = (vp - need) * 0.5


func _open_title() -> void:
	visible = true
	_on_shown_sync()
	call_deferred("_sync_layout")


func _on_shown_sync() -> void:
	_refresh_buttons()
	PopuhovoTheme.sync_modal_lock(get_parent())


func _start_new_game() -> void:
	FluffSystem.reset_for_new_game()
	_close_title()
	EventBus.new_game_started.emit()


func _close_title() -> void:
	visible = false
	PopuhovoTheme.sync_modal_lock(get_parent())


func _process(_delta: float) -> void:
	if visible and AudioSystem.muted != _last_muted:
		_refresh_buttons()
