class_name TitleMenu
extends Control

## Live-village Title Screen featuring the carved mossy signboard crest over Popuhovo.

var _continue_btn: Button
var _sound_btn: Button
var _last_muted: bool = false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	EventBus.return_to_title_requested.connect(_open_title)
	call_deferred("_on_shown_sync")


func _build_ui() -> void:
	var scrim := ColorRect.new()
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.06, 0.08, 0.05, 0.34)
	add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var stack := VBoxContainer.new()
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 18)
	center.add_child(stack)

	# Carved mossy title crest with crisp engine text centered inside the scroll
	var crest_holder := Control.new()
	crest_holder.custom_minimum_size = Vector2(538, 296)
	stack.add_child(crest_holder)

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
	scroll_box.offset_top = 60
	scroll_box.offset_bottom = -58
	scroll_box.alignment = BoxContainer.ALIGNMENT_CENTER
	scroll_box.add_theme_constant_override("separation", 4)
	crest_holder.add_child(scroll_box)

	var title_lbl := PopuhovoTheme.make_label(
		DataRegistry.loc("TITLE_MAIN"), 58, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, true
	)
	title_lbl.add_theme_color_override("font_outline_color", PopuhovoTheme.GOLD_ACCENT)
	title_lbl.add_theme_constant_override("outline_size", 4)
	scroll_box.add_child(title_lbl)

	var sub_lbl := PopuhovoTheme.make_label(
		DataRegistry.loc("TITLE_SUB"), 19, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, true
	)
	scroll_box.add_child(sub_lbl)

	# Button card
	var card_center := CenterContainer.new()
	stack.add_child(card_center)

	var card := PanelContainer.new()
	card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	card.custom_minimum_size = Vector2(304, 0)
	card.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_box(20, 18))
	card_center.add_child(card)

	var btns := VBoxContainer.new()
	btns.add_theme_constant_override("separation", 10)
	card.add_child(btns)

	var play_btn := PopuhovoTheme.make_button(
		DataRegistry.loc("UI_PLAY"), "%sicon_fluff.png" % PopuhovoTheme.UI_DIR, 23, Vector2(268, 58), 30
	)
	play_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	play_btn.pressed.connect(_start_new_game)
	btns.add_child(play_btn)

	_continue_btn = PopuhovoTheme.make_button(
		DataRegistry.loc("UI_CONTINUE"), "%sicon_load.png" % PopuhovoTheme.UI_DIR, 22, Vector2(268, 56), 30
	)
	_continue_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_continue_btn.pressed.connect(func() -> void:
		SaveSystem.load_game()
		_close_title()
	)
	btns.add_child(_continue_btn)

	var journal_btn := PopuhovoTheme.make_button(
		DataRegistry.loc("HUD_BTN_JOURNAL"), "%sicon_journal.png" % PopuhovoTheme.UI_DIR, 22, Vector2(268, 56), 30
	)
	journal_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	journal_btn.pressed.connect(func() -> void: EventBus.journal_toggle_requested.emit())
	btns.add_child(journal_btn)

	_sound_btn = PopuhovoTheme.make_button(
		_sound_label_text(), "%sicon_sound_on.png" % PopuhovoTheme.UI_DIR, 21, Vector2(268, 56), 30
	)
	_sound_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_sound_btn.pressed.connect(func() -> void:
		AudioSystem.toggle_mute()
		_refresh_buttons()
	)
	btns.add_child(_sound_btn)

	var quit_btn := PopuhovoTheme.make_button(
		DataRegistry.loc("UI_QUIT"), "", 21, Vector2(268, 56), 30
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


func _open_title() -> void:
	visible = true
	_on_shown_sync()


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
