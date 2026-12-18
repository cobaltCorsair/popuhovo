class_name Hud
extends Control

## Rich 'Birch Bark & Carved Wood' HUD: live hero medallion, 48h sky clock,
## clickable action buttons, 6-slot woven berry basket, and carved interaction badge.

const ITEM_ORDER := [
	"cloudberry", "strawberry", "blueberry", "raspberry",
	"cranberry", "currant", "lingonberry", "gooseberry", "pea",
]

var _hero_wrap: Control
var _medallion_wrap: Control
var _portrait: AnimatedPopushokPortrait
var _hero_card: PanelContainer
var _fluff_title: Label
var _fluff_label: Label
var _fluff_bar: ProgressBar
var _crown_icon: TextureRect
var _crown_label: Label
var _crown_bar: ProgressBar
var _satiety_label: Label
var _pips: Array[TextureRect] = []
var _rested_label: Label
var _hunger_lbl: Label
var _groom_lbl: Label
var _clean_lbl: Label
var _energy_lbl: Label
var _hunger_bar: ProgressBar
var _groom_bar: ProgressBar
var _clean_bar: ProgressBar
var _energy_bar: ProgressBar

var _clock_card: PanelContainer
var _phase_icon: TextureRect
var _time_label: Label
var _day_btn: Button
var _sound_btn: Button
var _weather_btn: Button
var _mail_btn: Button

var _prompt_panel: PanelContainer
var _prompt_label: Label
var _bottom_bar: PanelContainer
var _flight_btn: Button
var _slot_panels: Array[PanelContainer] = []
var _slot_icons: Array[TextureRect] = []
var _slot_counts: Array[Label] = []
var _slot_item_ids: Array[String] = ["", "", "", "", "", ""]

var _toast_panel: PanelContainer
var _toast_label: Label
var _quest_panel: PanelContainer
var _quest_kicker: Label
var _quest_label: Label
var _toast_timer: float = 0.0
var _syncing_toast: bool = false
var _dialogue_open: bool = false
var _last_muted: bool = false
var _last_night: bool = false
var _last_flying: int = -1


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()

	EventBus.fluffiness_changed.connect(func(_v: int, _t: bool) -> void: _refresh())
	EventBus.crown_changed.connect(func(_p: int, _g: bool) -> void: _refresh())
	EventBus.item_collected.connect(func(_i: String, _a: int) -> void:
		_refresh()
		if _portrait != null:
			_portrait.trigger_react(0.55)
	)
	EventBus.item_eaten.connect(func(_i: String) -> void:
		_refresh()
		if _portrait != null:
			_portrait.trigger_react(0.65)
	)
	EventBus.item_crafted.connect(func(_r: String, _i: String, _a: int, _f: bool) -> void:
		_refresh()
	)
	EventBus.hotbar_changed.connect(_refresh)
	EventBus.popushok_puffed.connect(func(_o: Vector2, _s: String) -> void:
		if _portrait != null:
			_portrait.trigger_react(0.65)
	)
	EventBus.trepuh_washed.connect(func(_id: String) -> void:
		if _portrait != null:
			_portrait.trigger_react(0.85)
	)
	EventBus.time_updated.connect(_on_time_updated)
	EventBus.weather_changed.connect(func(_w: String) -> void: _sync_weather_btn())
	EventBus.mailbox_requested.connect(func() -> void: _sync_mail_btn())
	EventBus.festival_changed.connect(func(_a: bool) -> void: _sync_mail_btn())
	EventBus.crown_changed.connect(func(_p: int, _g: bool) -> void: _sync_mail_btn())
	EventBus.well_rested_changed.connect(_on_well_rested_changed)
	EventBus.interact_prompt_changed.connect(_on_prompt_changed)
	EventBus.toast_message.connect(_on_toast)
	EventBus.dialogue_requested.connect(_on_dialogue_requested)
	EventBus.dialogue_closed.connect(_on_dialogue_closed)
	EventBus.flight_unlocked.connect(func() -> void: _sync_flight_button(true))
	EventBus.flight_mode_changed.connect(func(is_flying: bool) -> void: _sync_flight_button(is_flying))
	EventBus.story_stage_changed.connect(func(_s: int, _b: int) -> void: _refresh_story_objective())
	EventBus.story_arc_changed.connect(func(_a: int, _c: int) -> void: _refresh_story_objective())
	EventBus.needs_changed.connect(_on_needs_changed)
	EventBus.trepuh_collapse_triggered.connect(func() -> void:
		if _portrait != null:
			_portrait.trigger_react(1.0)
	)
	get_viewport().size_changed.connect(_on_top_hud_resized)
	_hero_card.resized.connect(_on_top_hud_resized)
	_clock_card.resized.connect(_on_top_hud_resized)
	_quest_panel.resized.connect(_sync_toast_pos)
	_refresh()


func _build_ui() -> void:
	# 1. Top-Left Carved Hero Crest & 1:1 Portrait Medallion
	_hero_wrap = Control.new()
	_hero_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hero_wrap.position = Vector2(10, 8)
	add_child(_hero_wrap)

	_hero_card = PanelContainer.new()
	_hero_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_hero_card.position = Vector2(92, 0)
	var card_style := PopuhovoTheme.make_birch_box(12, 8)
	card_style.content_margin_left = 36
	card_style.content_margin_right = 28
	card_style.content_margin_top = 25
	card_style.content_margin_bottom = 23
	_hero_card.add_theme_stylebox_override("panel", card_style)
	_hero_wrap.add_child(_hero_card)

	var bars_col := VBoxContainer.new()
	bars_col.add_theme_constant_override("separation", 4)
	_hero_card.add_child(bars_col)

	# Fluffiness group
	var fluff_group := VBoxContainer.new()
	fluff_group.add_theme_constant_override("separation", 2)
	bars_col.add_child(fluff_group)

	var fluff_head := HBoxContainer.new()
	fluff_head.add_theme_constant_override("separation", 5)
	fluff_head.alignment = BoxContainer.ALIGNMENT_CENTER
	fluff_group.add_child(fluff_head)

	var f_ico := TextureRect.new()
	f_ico.texture = load("%sicon_fluff.png" % PopuhovoTheme.UI_DIR)
	f_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	f_ico.custom_minimum_size = Vector2(20, 19)
	f_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	f_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fluff_head.add_child(f_ico)

	_fluff_title = PopuhovoTheme.make_label(DataRegistry.loc("HUD_FLUFF"), 14, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_fluff_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fluff_head.add_child(_fluff_title)

	_fluff_label = PopuhovoTheme.make_label("85%", 14, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	fluff_head.add_child(_fluff_label)

	_fluff_bar = ProgressBar.new()
	_fluff_bar.custom_minimum_size = Vector2(174, 16)
	_fluff_bar.max_value = 100
	_fluff_bar.show_percentage = false
	_fluff_bar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var f_styles := PopuhovoTheme.make_bar_styles("ui_bar_fluff.png")
	_fluff_bar.add_theme_stylebox_override("background", f_styles["bg"])
	_fluff_bar.add_theme_stylebox_override("fill", f_styles["fill"])
	fluff_group.add_child(_fluff_bar)

	# Crown group
	var crown_group := VBoxContainer.new()
	crown_group.add_theme_constant_override("separation", 2)
	bars_col.add_child(crown_group)

	var crown_head := HBoxContainer.new()
	crown_head.add_theme_constant_override("separation", 5)
	crown_head.alignment = BoxContainer.ALIGNMENT_CENTER
	crown_head.mouse_filter = Control.MOUSE_FILTER_STOP
	crown_head.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	crown_head.tooltip_text = "Открыть Королевскую грамоту"
	crown_head.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and not _dialogue_open:
			EventBus.journal_open_tab_requested.emit(JournalModal.TAB_PASS)
	)
	crown_group.add_child(crown_head)

	_crown_icon = TextureRect.new()
	_crown_icon.texture = load("%sicon_crown_grey.png" % PopuhovoTheme.UI_DIR)
	_crown_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_crown_icon.custom_minimum_size = Vector2(20, 19)
	_crown_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_crown_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crown_head.add_child(_crown_icon)

	var crown_title := PopuhovoTheme.make_label(DataRegistry.loc("HUD_CROWN"), 14, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	crown_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	crown_head.add_child(crown_title)

	_crown_label = PopuhovoTheme.make_label("10%", 14, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	crown_head.add_child(_crown_label)

	_crown_bar = ProgressBar.new()
	_crown_bar.custom_minimum_size = Vector2(174, 16)
	_crown_bar.max_value = 100
	_crown_bar.show_percentage = false
	_crown_bar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var c_styles := PopuhovoTheme.make_bar_styles("ui_bar_crown.png")
	_crown_bar.add_theme_stylebox_override("background", c_styles["bg"])
	_crown_bar.add_theme_stylebox_override("fill", c_styles["fill"])
	crown_group.add_child(_crown_bar)

	# 4-needs mini bars row: Hunger / Grooming / Cleanliness / Energy
	var needs_row := HBoxContainer.new()
	needs_row.add_theme_constant_override("separation", 4)
	needs_row.alignment = BoxContainer.ALIGNMENT_CENTER
	bars_col.add_child(needs_row)

	var need_specs := [
		["hunger", DataRegistry.loc("HUD_NEED_HUNGER"), "ui_bar_crown.png"],
		["groom", DataRegistry.loc("HUD_NEED_GROOM"), "ui_bar_fluff.png"],
		["clean", DataRegistry.loc("HUD_NEED_CLEAN"), "ui_bar_fluff.png"],
		["energy", DataRegistry.loc("HUD_NEED_ENERGY"), "ui_bar_crown.png"],
	]
	for spec in need_specs:
		var ncol := VBoxContainer.new()
		ncol.add_theme_constant_override("separation", 1)
		ncol.mouse_filter = Control.MOUSE_FILTER_PASS
		needs_row.add_child(ncol)
		var nlbl := PopuhovoTheme.make_label(str(spec[1]), 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		nlbl.mouse_filter = Control.MOUSE_FILTER_PASS
		ncol.add_child(nlbl)
		var nbar := ProgressBar.new()
		nbar.custom_minimum_size = Vector2(42, 10)
		nbar.max_value = 100
		nbar.show_percentage = false
		nbar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		nbar.mouse_filter = Control.MOUSE_FILTER_PASS
		var nb_styles := PopuhovoTheme.make_bar_styles(str(spec[2]))
		nbar.add_theme_stylebox_override("background", nb_styles["bg"])
		nbar.add_theme_stylebox_override("fill", nb_styles["fill"])
		ncol.add_child(nbar)
		match str(spec[0]):
			"hunger":
				_hunger_lbl = nlbl
				_hunger_bar = nbar
			"groom":
				_groom_lbl = nlbl
				_groom_bar = nbar
			"clean":
				_clean_lbl = nlbl
				_clean_bar = nbar
			"energy":
				_energy_lbl = nlbl
				_energy_bar = nbar

	# 3-fruit satiety pips & inline rested timer row
	var pip_row := HBoxContainer.new()
	pip_row.add_theme_constant_override("separation", 4)
	pip_row.alignment = BoxContainer.ALIGNMENT_CENTER
	bars_col.add_child(pip_row)
	_satiety_label = PopuhovoTheme.make_label("%s:" % DataRegistry.loc("HUD_SATIETY"), 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_satiety_label.mouse_filter = Control.MOUSE_FILTER_PASS
	pip_row.add_child(_satiety_label)
	for _i in range(3):
		var pip := TextureRect.new()
		pip.texture = load("%sicon_berry_pip_empty.png" % PopuhovoTheme.UI_DIR)
		pip.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		pip.custom_minimum_size = Vector2(16, 18)
		pip.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pip.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		pip.mouse_filter = Control.MOUSE_FILTER_PASS
		pip_row.add_child(pip)
		_pips.append(pip)

	var pip_spacer := Control.new()
	pip_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pip_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pip_row.add_child(pip_spacer)

	_rested_label = PopuhovoTheme.make_label("", 12, Color(0.62, 0.34, 0.06, 1.0), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_rested_label.visible = false
	_rested_label.tooltip_text = "%s (+25%% шаг)" % DataRegistry.loc("HUD_WELL_RESTED")
	pip_row.add_child(_rested_label)

	# 1:1 Portrait Medallion layered over the left edge of the hero card
	_medallion_wrap = Control.new()
	_medallion_wrap.custom_minimum_size = Vector2(121, 112)
	_medallion_wrap.size = Vector2(121, 112)
	_medallion_wrap.position = Vector2(0, 16)
	_medallion_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hero_wrap.add_child(_medallion_wrap)

	var med_bg := TextureRect.new()
	med_bg.texture = load("%sui_medallion_frame.png" % PopuhovoTheme.UI_DIR)
	med_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	med_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	med_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	med_bg.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	med_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_medallion_wrap.add_child(med_bg)

	var med_center := CenterContainer.new()
	med_center.position = Vector2(25, 20)
	med_center.size = Vector2(71, 72)
	med_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_medallion_wrap.add_child(med_center)

	_portrait = PopuhovoTheme.make_popushok_portrait("player_baby", "crown_grey", 1, true)
	_portrait.tooltip_text = "Погладить попушка"
	med_center.add_child(_portrait)

	# 1b. Carved Story Quest Plaque aligned directly beneath Hero Crest
	_quest_panel = PanelContainer.new()
	_quest_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_quest_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_quest_panel.position = Vector2(14, 156)
	_quest_panel.custom_minimum_size = Vector2(318, 0)
	_quest_panel.size = Vector2(318, 0)
	_quest_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(16, 10))
	add_child(_quest_panel)

	var q_hbox := HBoxContainer.new()
	q_hbox.add_theme_constant_override("separation", 9)
	q_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	q_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_quest_panel.add_child(q_hbox)

	var q_ico := TextureRect.new()
	q_ico.texture = load("%sicon_journal.png" % PopuhovoTheme.UI_DIR)
	q_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	q_ico.custom_minimum_size = Vector2(20, 20)
	q_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	q_ico.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	q_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	q_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	q_hbox.add_child(q_ico)

	var q_vbox := VBoxContainer.new()
	q_vbox.add_theme_constant_override("separation", 1)
	q_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	q_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	q_hbox.add_child(q_vbox)

	_quest_kicker = PopuhovoTheme.make_label("ИСТОРИЯ", 11, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_quest_kicker.add_theme_color_override("font_outline_color", Color(0.16, 0.08, 0.03, 0.9))
	_quest_kicker.add_theme_constant_override("outline_size", 2)
	_quest_kicker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	q_vbox.add_child(_quest_kicker)

	_quest_label = PopuhovoTheme.make_label("", 14, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_quest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quest_label.custom_minimum_size = Vector2(248.0, 0.0)
	_quest_label.add_theme_constant_override("line_spacing", 1)
	_quest_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	q_vbox.add_child(_quest_label)

	# 2. Top-Right Compact 48h Sky Clock & Clickable Controls
	_clock_card = PanelContainer.new()
	_clock_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_clock_card.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_clock_card.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_clock_card.offset_left = -460
	_clock_card.offset_top = 8
	_clock_card.offset_right = -10
	var clock_style := PopuhovoTheme.make_birch_box(12, 8)
	clock_style.content_margin_left = 24
	clock_style.content_margin_right = 24
	clock_style.content_margin_top = 20
	clock_style.content_margin_bottom = 20
	_clock_card.add_theme_stylebox_override("panel", clock_style)
	add_child(_clock_card)

	var clock_vbox := VBoxContainer.new()
	clock_vbox.add_theme_constant_override("separation", 5)
	_clock_card.add_child(clock_vbox)

	var clock_top := HBoxContainer.new()
	clock_top.add_theme_constant_override("separation", 6)
	clock_vbox.add_child(clock_top)

	_phase_icon = TextureRect.new()
	_phase_icon.texture = load("%sicon_day.png" % PopuhovoTheme.UI_DIR)
	_phase_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_phase_icon.custom_minimum_size = Vector2(22, 22)
	_phase_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_phase_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	clock_top.add_child(_phase_icon)

	_time_label = PopuhovoTheme.make_label("День · 12:00 / 48", 18, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_time_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clock_top.add_child(_time_label)

	var zoom_out := PopuhovoTheme.make_icon_button("%sicon_zoom_out.png" % PopuhovoTheme.UI_DIR, Vector2(38, 38))
	zoom_out.tooltip_text = "Отдалить (-)"
	zoom_out.pressed.connect(func() -> void: EventBus.zoom_delta_requested.emit(-0.25))
	clock_top.add_child(zoom_out)

	var zoom_in := PopuhovoTheme.make_icon_button("%sicon_zoom_in.png" % PopuhovoTheme.UI_DIR, Vector2(38, 38))
	zoom_in.tooltip_text = "Приблизить (+)"
	zoom_in.pressed.connect(func() -> void: EventBus.zoom_delta_requested.emit(0.25))
	clock_top.add_child(zoom_in)

	var action_row := HBoxContainer.new()
	action_row.add_theme_constant_override("separation", 4)
	clock_vbox.add_child(action_row)

	_day_btn = PopuhovoTheme.make_button(DataRegistry.loc("HUD_BTN_DAYNIGHT"), "%sicon_night.png" % PopuhovoTheme.UI_DIR, 14, Vector2(104, 40), 30)
	_day_btn.tooltip_text = "День / Ночь [N]"
	_day_btn.pressed.connect(func() -> void: TimeSystem.toggle_day_night())
	action_row.add_child(_day_btn)

	_sound_btn = PopuhovoTheme.make_button(DataRegistry.loc("HUD_BTN_SOUND"), "%sicon_sound_on.png" % PopuhovoTheme.UI_DIR, 14, Vector2(104, 40), 30)
	_sound_btn.tooltip_text = "Звук [M]"
	_sound_btn.pressed.connect(func() -> void:
		AudioSystem.toggle_mute()
		_sync_audio_icon()
	)
	action_row.add_child(_sound_btn)

	var journal_btn := PopuhovoTheme.make_button(DataRegistry.loc("HUD_BTN_JOURNAL"), "%sicon_journal.png" % PopuhovoTheme.UI_DIR, 14, Vector2(116, 40), 30)
	journal_btn.tooltip_text = "Дневник Попухово [J / Tab]"
	journal_btn.pressed.connect(func() -> void: EventBus.journal_toggle_requested.emit())
	action_row.add_child(journal_btn)

	var menu_btn := PopuhovoTheme.make_icon_button("%sicon_menu.png" % PopuhovoTheme.UI_DIR, Vector2(38, 38))
	menu_btn.tooltip_text = "Меню паузы [Esc]"
	menu_btn.pressed.connect(func() -> void: EventBus.pause_toggle_requested.emit())
	action_row.add_child(menu_btn)

	var sub_row := HBoxContainer.new()
	sub_row.add_theme_constant_override("separation", 6)
	clock_vbox.add_child(sub_row)

	_weather_btn = PopuhovoTheme.make_button(DataRegistry.loc("WEATHER_CLEAR"), "", 13, Vector2(142, 32), 14)
	_weather_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_weather_btn.tooltip_text = "Погода в Попухово (нажми чтобы сменить)"
	_weather_btn.pressed.connect(func() -> void:
		var nw := TimeSystem.cycle_weather()
		_sync_weather_btn()
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_WEATHER_" + nw.to_upper()))
	)
	sub_row.add_child(_weather_btn)

	_mail_btn = PopuhovoTheme.make_button(DataRegistry.loc("JOURNAL_BTN_POSTBOX"), "", 13, Vector2(118, 32), 14)
	_mail_btn.tooltip_text = "Открытки Гнездо-почты"
	_mail_btn.pressed.connect(func() -> void: EventBus.mailbox_requested.emit())
	sub_row.add_child(_mail_btn)
	_sync_weather_btn()
	_sync_mail_btn()

	var sub_row2 := HBoxContainer.new()
	sub_row2.add_theme_constant_override("separation", 6)
	clock_vbox.add_child(sub_row2)

	var album_btn := PopuhovoTheme.make_button(DataRegistry.loc("HUD_BTN_ALBUM"), "", 13, Vector2(126, 30), 14)
	album_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	album_btn.tooltip_text = "Альбом достижений и коллекций"
	album_btn.pressed.connect(func() -> void: EventBus.album_requested.emit())
	sub_row2.add_child(album_btn)

	var photo_btn := PopuhovoTheme.make_button("%s [P]" % DataRegistry.loc("HUD_BTN_PHOTO"), "", 13, Vector2(126, 30), 14)
	photo_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	photo_btn.tooltip_text = "Сказочный фоторежим [P]"
	photo_btn.pressed.connect(func() -> void: EventBus.photo_mode_requested.emit())
	sub_row2.add_child(photo_btn)

	# 3. Bottom-Center Compact Interaction Pill + 6-Slot Berry Basket
	var bottom_center := VBoxContainer.new()
	bottom_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_center.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bottom_center.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bottom_center.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bottom_center.offset_left = -400
	bottom_center.offset_right = 400
	bottom_center.offset_top = -128
	bottom_center.offset_bottom = -10
	bottom_center.alignment = BoxContainer.ALIGNMENT_END
	bottom_center.add_theme_constant_override("separation", 6)
	add_child(bottom_center)

	var prompt_center := CenterContainer.new()
	prompt_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_center.add_child(prompt_center)

	_prompt_panel = PanelContainer.new()
	_prompt_panel.visible = false
	_prompt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_prompt_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 5))
	prompt_center.add_child(_prompt_panel)

	_prompt_label = PopuhovoTheme.make_label("", 17, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_CENTER)
	_prompt_panel.add_child(_prompt_label)

	var bar_center := CenterContainer.new()
	bar_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_center.add_child(bar_center)

	_bottom_bar = PanelContainer.new()
	_bottom_bar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_bottom_bar.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_box(10, 6))
	bar_center.add_child(_bottom_bar)

	var bar_hbox := HBoxContainer.new()
	bar_hbox.add_theme_constant_override("separation", 6)
	_bottom_bar.add_child(bar_hbox)

	var puff_btn := PopuhovoTheme.make_button("%s [Space]" % DataRegistry.loc("HUD_BTN_PUFF"), "%sicon_puff.png" % PopuhovoTheme.UI_DIR, 14, Vector2(146, 46), 18)
	puff_btn.pressed.connect(_trigger_player_puff)
	bar_hbox.add_child(puff_btn)

	var groom_btn := PopuhovoTheme.make_button("%s [R]" % DataRegistry.loc("HUD_BTN_GROOM"), "%sicon_fluff.png" % PopuhovoTheme.UI_DIR, 14, Vector2(96, 46), 12)
	groom_btn.tooltip_text = "Подпушиться и расчесаться [R]"
	groom_btn.pressed.connect(_trigger_player_groom)
	bar_hbox.add_child(groom_btn)

	var nap_btn := PopuhovoTheme.make_button("%s [Z]" % DataRegistry.loc("HUD_BTN_NAP"), "%sicon_night.png" % PopuhovoTheme.UI_DIR, 14, Vector2(94, 46), 12)
	nap_btn.tooltip_text = "Вздремнуть на мягком мху [Z] (только не в колючках!)"
	nap_btn.pressed.connect(_trigger_player_nap)
	bar_hbox.add_child(nap_btn)

	_flight_btn = PopuhovoTheme.make_button("%s [F]" % DataRegistry.loc("HUD_BTN_LAND"), "", 14, Vector2(118, 46), 16)
	_flight_btn.visible = FluffSystem.flight_unlocked
	_flight_btn.tooltip_text = "Переключить полёт / ходьбу [F]"
	_flight_btn.pressed.connect(_trigger_toggle_flight)
	bar_hbox.add_child(_flight_btn)

	for i in range(6):
		var slot := PanelContainer.new()
		slot.custom_minimum_size = Vector2(46, 46)
		slot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		slot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		slot.add_theme_stylebox_override("panel", PopuhovoTheme.make_slot_style(false))
		var idx := i
		slot.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
				_activate_slot(idx)
		)
		bar_hbox.add_child(slot)

		var overlay := Control.new()
		overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
		overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(overlay)

		var k_lbl := PopuhovoTheme.make_label(str(i + 1), 12, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, true)
		k_lbl.add_theme_color_override("font_outline_color", Color(0.18, 0.09, 0.04, 0.95))
		k_lbl.add_theme_constant_override("outline_size", 2)
		k_lbl.position = Vector2(2, 0)
		overlay.add_child(k_lbl)

		var ico := TextureRect.new()
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.set_anchors_preset(Control.PRESET_CENTER)
		ico.offset_left = -13
		ico.offset_top = -13
		ico.offset_right = 13
		ico.offset_bottom = 13
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		overlay.add_child(ico)

		var cnt := PopuhovoTheme.make_label("", 13, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_RIGHT, true)
		cnt.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		cnt.offset_left = -28
		cnt.offset_top = -16
		cnt.offset_right = -1
		cnt.offset_bottom = 0
		cnt.add_theme_color_override("font_outline_color", Color(0.16, 0.08, 0.04, 1.0))
		cnt.add_theme_constant_override("outline_size", 2)
		overlay.add_child(cnt)

		_slot_panels.append(slot)
		_slot_icons.append(ico)
		_slot_counts.append(cnt)

	# 4. Top-Center Compact Carved Wood Toast Ribbon
	_toast_panel = PanelContainer.new()
	_toast_panel.visible = false
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_toast_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_toast_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(18, 9))
	add_child(_toast_panel)

	_toast_label = PopuhovoTheme.make_label("", 16, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_toast_label.add_theme_color_override("font_outline_color", Color(0.16, 0.08, 0.03, 0.92))
	_toast_label.add_theme_constant_override("outline_size", 2)
	_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.add_child(_toast_label)


func _unhandled_input(event: InputEvent) -> void:
	if not visible or _dialogue_open:
		return
	for i in range(6):
		if event.is_action_pressed("hotbar_%d" % (i + 1)):
			_activate_slot(i)
			get_viewport().set_input_as_handled()
			return


func _activate_slot(idx: int) -> void:
	if idx < 0 or idx >= _slot_item_ids.size():
		return
	var item_id := _slot_item_ids[idx]
	if item_id.is_empty():
		FluffSystem.eat_first_berry()
	else:
		AudioSystem.play_ui_click()
		FluffSystem.use_item(item_id)


func _trigger_player_puff() -> void:
	var players := get_tree().get_nodes_in_group("player")
	for p in players:
		if p != null and p is Node2D and (p as Node2D).is_visible_in_tree() and p.has_method("_do_puff"):
			p._do_puff()
			return
	var village_player := get_tree().root.find_child("PlayerPopushok", true, false)
	if village_player != null and village_player.has_method("_do_puff"):
		village_player._do_puff()


func _get_active_player() -> Node:
	var main := get_tree().root.get_node_or_null("Main")
	if main != null:
		var interior := main.get_node_or_null("NestInteriorScene")
		if interior != null and interior.visible and interior.get("player") != null:
			return interior.get("player") as Node
		var shore := main.get_node_or_null("CrystalShoreScene")
		if shore != null and shore.visible and shore.get("player") != null:
			return shore.get("player") as Node
		var bramble := main.get_node_or_null("BrambleThicketScene")
		if bramble != null and bramble.visible and bramble.get("player") != null:
			return bramble.get("player") as Node
		var marsh := main.get_node_or_null("MagicMarshesScene")
		if marsh != null and marsh.visible and marsh.get("player") != null:
			return marsh.get("player") as Node
		var village := main.get_node_or_null("PopuhovoVillage")
		if village != null and village.get("player") != null:
			return village.get("player") as Node
	return get_tree().root.find_child("PlayerPopushok", true, false)


func _is_travel_open() -> bool:
	var main := get_tree().root.get_node_or_null("Main")
	return main != null and main.get_node_or_null("ParallaxTravelScene") != null


func _trigger_toggle_flight() -> void:
	var active_p := _get_active_player()
	if active_p != null and active_p.has_method("toggle_flight_mode"):
		active_p.toggle_flight_mode()


func _trigger_player_groom() -> void:
	var active_p := _get_active_player()
	if active_p != null and active_p.has_method("do_groom"):
		active_p.do_groom()


func _trigger_player_nap() -> void:
	var active_p := _get_active_player()
	if active_p != null and active_p.has_method("do_nap"):
		active_p.do_nap()


func _sync_flight_button(is_flying: bool) -> void:
	_last_flying = 1 if is_flying else 0
	if _flight_btn == null:
		return
	_flight_btn.visible = FluffSystem.flight_unlocked
	_flight_btn.text = "%s [F]" % DataRegistry.loc("HUD_BTN_LAND" if is_flying else "HUD_BTN_FLY")


func _refresh() -> void:
	var is_trepuh := FluffSystem.is_trepuh_state()
	var is_gold := FluffSystem.is_gold_crown()
	if _flight_btn != null:
		_flight_btn.visible = FluffSystem.flight_unlocked

	# Update live portrait medallion
	if is_trepuh:
		PopuhovoTheme.update_popushok_portrait(_portrait, "trepuh_state", "trepuh_burrs")
	else:
		PopuhovoTheme.update_popushok_portrait(_portrait, "player_baby", "crown_gold" if is_gold else "crown_grey")

	# Update fluffiness label, color & bar fill
	_fluff_label.text = "%d%%" % FluffSystem.fluffiness
	var fluff_col := PopuhovoTheme.WARN_TEXT if is_trepuh else PopuhovoTheme.INK_DARK
	if _fluff_title != null:
		_fluff_title.add_theme_color_override("font_color", fluff_col)
	_fluff_label.add_theme_color_override("font_color", fluff_col)
	_fluff_bar.value = FluffSystem.fluffiness
	var f_fill := PopuhovoTheme.make_bar_styles("ui_bar_warn.png" if is_trepuh else "ui_bar_fluff.png")
	_fluff_bar.add_theme_stylebox_override("fill", f_fill["fill"])

	# Update crown
	_crown_icon.texture = load("%s%s" % [PopuhovoTheme.UI_DIR, "icon_crown_gold.png" if is_gold else "icon_crown_grey.png"])
	_crown_label.text = "%d%% ★" % FluffSystem.crown_progress if is_gold else "%d%%" % FluffSystem.crown_progress
	_crown_label.add_theme_color_override("font_color", Color(0.64, 0.38, 0.04, 1.0) if is_gold else PopuhovoTheme.INK_DARK)
	_crown_bar.value = FluffSystem.crown_progress

	# Update 3-fruit streak pips, warning tint & hover tooltip
	var streak := clampi(FluffSystem.fruit_streak, 0, 3)
	var tip_text := "Фрукты подряд: 0 / 3 — животик спокоен. Не ешь 3 фрукта подряд!"
	var sat_col := PopuhovoTheme.INK_MUTED
	if streak == 1:
		tip_text = "Фрукты подряд: 1 / 3 — можно съесть ещё один фрукт."
	elif streak == 2:
		sat_col = Color(0.62, 0.34, 0.06, 1.0)
		tip_text = "Фрукты подряд: 2 / 3 — осторожно! 3-й подряд вызовет боль в животике. Сброс: чай, горох, ванночка или сон."
	elif streak >= 3:
		sat_col = PopuhovoTheme.WARN_TEXT
		tip_text = "Фрукты подряд: 3 / 3 — животик болит! Выпей чаю, съешь горошек или умойся у ванночки."
	if _satiety_label != null:
		_satiety_label.add_theme_color_override("font_color", sat_col)
		_satiety_label.tooltip_text = tip_text
	for i in range(3):
		_pips[i].tooltip_text = tip_text
		if i < streak:
			var fname := "icon_berry_pip_warn.png" if (i >= 2 or streak >= 3) else "icon_berry_pip_full.png"
			_pips[i].texture = load("%s%s" % [PopuhovoTheme.UI_DIR, fname])
		else:
			_pips[i].texture = load("%sicon_berry_pip_empty.png" % PopuhovoTheme.UI_DIR)

	# Populate 6-slot woven quick hotbar (pinned first, then dishes/crafts/berries)
	var hotbar_ids := FluffSystem.get_hotbar_slots()
	for i in range(6):
		var item_id := hotbar_ids[i] if i < hotbar_ids.size() else ""
		if not item_id.is_empty():
			var count := int(FluffSystem.inventory.get(item_id, 0))
			var def := DataRegistry.get_item(item_id)
			var icon_path := str(def.get("icon", ""))
			var item_name := DataRegistry.loc(str(def.get("name_key", item_id)))
			var pin_tag := "★ " if FluffSystem.is_hotbar_pinned(item_id) else ""
			var tip_parts: Array[String] = []
			if int(def.get("hunger", 0)) > 0:
				tip_parts.append("+%d%% сыт." % int(def.get("hunger", 0)))
			if int(def.get("energy", 0)) > 0:
				tip_parts.append("+%d%% энерг." % int(def.get("energy", 0)))
			if int(def.get("fluff_delta", 0)) != 0:
				tip_parts.append("%+d%% пуш." % int(def.get("fluff_delta", 0)))
			var eff_s := (" (%s)" % ", ".join(tip_parts)) if not tip_parts.is_empty() else ""
			_slot_item_ids[i] = item_id
			_slot_icons[i].texture = load(icon_path) if ResourceLoader.exists(icon_path) else null
			_slot_icons[i].visible = true
			_slot_counts[i].text = "×%d" % count
			_slot_panels[i].add_theme_stylebox_override("panel", PopuhovoTheme.make_slot_style(true))
			_slot_panels[i].tooltip_text = "%s%s%s — [%d]" % [pin_tag, item_name, eff_s, i + 1]
		else:
			_slot_item_ids[i] = ""
			_slot_icons[i].texture = null
			_slot_icons[i].visible = false
			_slot_counts[i].text = ""
			_slot_panels[i].add_theme_stylebox_override("panel", PopuhovoTheme.make_slot_style(false))
			_slot_panels[i].tooltip_text = "%s [%d]" % [DataRegistry.loc("HUD_BERRIES"), i + 1]

	_on_needs_changed(int(round(FluffSystem.hunger)), int(round(FluffSystem.groom)), int(round(FluffSystem.cleanliness)), int(round(FluffSystem.energy)))
	_on_well_rested_changed(FluffSystem.is_well_rested(), FluffSystem.well_rested_timer)
	_refresh_story_objective()


func _on_needs_changed(h: int, g: int, c: int, e: int) -> void:
	var entries := [
		[_hunger_lbl, _hunger_bar, h, "ui_bar_crown.png", "Сытость: %d%% — кушай ягодки (1–6), пироги или чай"],
		[_groom_lbl, _groom_bar, g, "ui_bar_fluff.png", "Подпушённость: %d%% — жми [R] или кнопку «Пух», чтобы распушиться"],
		[_clean_lbl, _clean_bar, c, "ui_bar_fluff.png", "Чистота: %d%% — искупайся в ванночке, источнике или Салоне"],
		[_energy_lbl, _energy_bar, e, "ui_bar_crown.png", "Энергия и сон: %d%% — отдохни в гнёздышке или на мягком мху [Z] (не в колючках!)"],
	]
	for entry in entries:
		var lbl := entry[0] as Label
		var bar := entry[1] as ProgressBar
		var val := int(entry[2])
		var low := val < FluffSystem.NEED_LOW_THRESHOLD
		var tip := str(entry[4]) % val
		if lbl != null:
			lbl.add_theme_color_override("font_color", PopuhovoTheme.WARN_TEXT if low else PopuhovoTheme.INK_MUTED)
			lbl.tooltip_text = tip
		if bar != null:
			bar.value = val
			bar.tooltip_text = tip
			var fill_file := "ui_bar_warn.png" if low else str(entry[3])
			bar.add_theme_stylebox_override("fill", PopuhovoTheme.make_bar_styles(fill_file)["fill"])


func _refresh_story_objective() -> void:
	if _quest_label == null or _quest_panel == null:
		return
	var arc := FluffSystem.story_arc
	if _quest_kicker != null:
		match arc:
			1:
				_quest_kicker.text = "ГЛАВА I · ОБУЧЕНИЕ"
			2:
				_quest_kicker.text = "ГЛАВА II · ХРУСТАЛЬНЫЙ БЕРЕГ"
			3:
				_quest_kicker.text = "ГЛАВА III · ТЕРНОВАЯ ЧАЩА"
			4:
				_quest_kicker.text = "ГЛАВА IV · ВОЛШЕБНЫЕ БОЛОТА"
			5:
				_quest_kicker.text = "ГЛАВА V · СЕВЕРНЫЕ ВЕРШИНЫ"
			6:
				_quest_kicker.text = "ГЛАВА VI · ЗАМОК ЛАРНА И ОЦИ"
			_:
				_quest_kicker.text = "★ ФИНАЛ · КОРОНА ПОПУХОВО" if FluffSystem.is_gold_crown() else "★ ЭПИЛОГ · КОРОНА"

	if FluffSystem.trepuh_leading_to_bath and not FluffSystem.is_snezhinka_rescued():
		_quest_label.text = "Доведи трепуха до ванночки (он бежит пешком!)"
	elif arc == 1:
		match FluffSystem.story_stage:
			0:
				_quest_label.text = "Выйди из садика Гнездюха в Попухово"
			1:
				_quest_label.text = "Животик урчит! Собери ягодки (%d / %d) и жми [R]" % [FluffSystem.story_berries_gathered, FluffSystem.STORY_BERRY_GOAL]
			2:
				_quest_label.text = "Кто-то пищит в колючках на юго-востоке..."
			3:
				_quest_label.text = "Проводи маленькую Снежинку в садик Гнездюха"
			_:
				_quest_label.text = "Снежинка в садике! Поговори с Гнездюхом"
	elif arc == 2:
		if not FluffSystem.has_arc_flag("arc2_visited"):
			_quest_label.text = "Перелети на Хрустальный берег через восточную арку"
		elif not FluffSystem.has_arc_flag("arc2_mint_talked"):
			_quest_label.text = "Поговори с Мятным попухом на Хрустальном берегу"
		else:
			_quest_label.text = "Послушай звон Поющих кристаллов [E]"
	elif arc == 3:
		if not FluffSystem.has_arc_flag("arc3_visited"):
			_quest_label.text = "Перелети в Терновую чащу через юго-восточную арку"
		elif not FluffSystem.has_arc_flag("arc3_trepuh_talked"):
			_quest_label.text = "Познакомься с местными трепухами или Ягодкой"
		else:
			_quest_label.text = "Позвони в терновый колокольчик на северной поляне [E]"
	elif arc == 4:
		if not FluffSystem.has_arc_flag("arc4_visited"):
			_quest_label.text = "Перелети на Волшебные болота через северо-восточную арку"
		elif not FluffSystem.has_arc_flag("arc4_keeper_talked"):
			_quest_label.text = "Поговори с Хранителем болот за дощатым мостиком"
		else:
			_quest_label.text = "Зажги древнее Сердце Ивы [E]"
	elif arc == 5:
		if not FluffSystem.has_arc_flag("arc5_visited"):
			_quest_label.text = "Перелети на Северные вершины через Ледяную арку на севере"
		elif not FluffSystem.has_arc_flag("arc5_elder_talked"):
			_quest_label.text = "Поговори со Старейшиной или Снежиками за озером"
		else:
			_quest_label.text = "Зажги Маяк Северного сияния [E]"
	elif arc == 6:
		if not FluffSystem.has_arc_flag("arc6_visited"):
			_quest_label.text = "Войди в Проход Ларна на западной поляне"
		elif not FluffSystem.has_arc_flag("arc6_trepuhokos_done"):
			_quest_label.text = "Отмой загадочного Трепухокоса на столе Оци"
		elif not FluffSystem.has_arc_flag("arc6_mirror_called"):
			_quest_label.text = "Позвони в Попухово по зеркальцу Оци"
		else:
			_quest_label.text = "Заверши Пироговый суд Хозяина Болот"
	else:
		if FluffSystem.is_gold_crown():
			_quest_label.text = "Все 6 глав пройдены! Корона сияет золотом!"
		else:
			_quest_label.text = "Все главы открыты! Наполни Корону (%d%% / %d%%)" % [FluffSystem.crown_progress, FluffSystem.GOLD_CROWN_THRESHOLD]

	_quest_panel.reset_size()
	_quest_panel.size.x = 318.0
	call_deferred("_sync_quest_pill_pos")


func _on_top_hud_resized() -> void:
	_sync_quest_pill_pos()
	_sync_toast_pos()


func _sync_quest_pill_pos() -> void:
	if _hero_card == null or _hero_wrap == null:
		return
	var card_h := maxf(_hero_card.size.y, _hero_card.get_combined_minimum_size().y)
	if _medallion_wrap != null:
		_medallion_wrap.position.y = roundf((card_h - 112.0) * 0.5)
	if _quest_panel != null:
		var med_bottom := (_medallion_wrap.position.y + 112.0) if _medallion_wrap != null else 112.0
		var bottom_y := _hero_wrap.position.y + maxf(_hero_card.position.y + card_h, med_bottom)
		_quest_panel.position = Vector2(14.0, roundf(bottom_y + 8.0))
		_quest_panel.custom_minimum_size = Vector2(318.0, 0.0)
		_quest_panel.size.x = 318.0


func _on_well_rested_changed(is_active: bool, remaining_sec: float) -> void:
	if _rested_label == null:
		return
	if not is_active or remaining_sec <= 0.0:
		_rested_label.visible = false
		call_deferred("_sync_quest_pill_pos")
		return
	var sec := int(ceil(remaining_sec))
	var mins := sec / 60
	var rem := sec % 60
	_rested_label.text = "☀ %d:%02d" % [mins, rem]
	_rested_label.visible = true
	call_deferred("_sync_quest_pill_pos")


func _on_time_updated(hour_48: float, phase: String, is_night: bool) -> void:
	var hh := int(floor(hour_48))
	var mm := int(floor((hour_48 - hh) * 60.0))
	var tag := DataRegistry.loc("HUD_NIGHT") if is_night else DataRegistry.loc("HUD_DAY")
	if phase == "morning":
		tag = DataRegistry.loc("HUD_MORNING")
	elif phase == "evening":
		tag = DataRegistry.loc("HUD_EVENING")
	_time_label.text = "%s · %02d:%02d / 48" % [tag, hh, mm]

	var ico_name := "icon_day.png"
	if phase == "night":
		ico_name = "icon_night.png"
	elif phase == "morning":
		ico_name = "icon_morning.png"
	elif phase == "evening":
		ico_name = "icon_evening.png"
	_phase_icon.texture = load("%s%s" % [PopuhovoTheme.UI_DIR, ico_name])

	if is_night != _last_night:
		_last_night = is_night
		_day_btn.icon = load("%s%s" % [PopuhovoTheme.UI_DIR, "icon_day.png" if is_night else "icon_night.png"])


func _sync_audio_icon() -> void:
	_last_muted = AudioSystem.muted
	_sound_btn.icon = load("%s%s" % [PopuhovoTheme.UI_DIR, "icon_sound_off.png" if AudioSystem.muted else "icon_sound_on.png"])


func _sync_weather_btn() -> void:
	if _weather_btn != null:
		_weather_btn.text = DataRegistry.loc("WEATHER_" + TimeSystem.weather_id.to_upper())


func _sync_mail_btn() -> void:
	if _mail_btn != null:
		var unread := FluffSystem.get_unread_letter_count()
		_mail_btn.text = "%s (%d)" % [DataRegistry.loc("JOURNAL_BTN_POSTBOX"), unread] if unread > 0 else DataRegistry.loc("JOURNAL_BTN_POSTBOX")


func _on_prompt_changed(text: String) -> void:
	var show := (not _dialogue_open) and (not text.is_empty())
	_prompt_label.text = text
	_prompt_panel.visible = show


func _on_dialogue_requested(_id: String, _npc: Node) -> void:
	_dialogue_open = true
	_prompt_panel.visible = false
	_bottom_bar.visible = false


func _on_dialogue_closed() -> void:
	_dialogue_open = false
	_bottom_bar.visible = true


func _on_toast(text: String) -> void:
	_toast_label.text = text
	_toast_panel.visible = true
	_toast_timer = 2.8
	_sync_toast_pos()
	call_deferred("_sync_toast_pos")


func _set_toast_box_width(target_w: float, pad_x: float) -> void:
	var inner_w := maxf(80.0, target_w - pad_x)
	_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_label.custom_minimum_size = Vector2(inner_w, 0.0)
	_toast_panel.custom_minimum_size = Vector2(target_w, 0.0)
	_toast_panel.size = Vector2(target_w, 0.0)
	_toast_panel.reset_size()


func _sync_toast_pos() -> void:
	if _syncing_toast or _toast_panel == null or not _toast_panel.visible:
		return
	_syncing_toast = true
	var vp_w := get_viewport_rect().size.x
	var hero_w := maxf(_hero_card.size.x, _hero_card.get_combined_minimum_size().x) if _hero_card != null else 238.0
	var left_bound := (_hero_wrap.position.x + _hero_card.position.x + hero_w + 14.0) if (_hero_wrap != null and _hero_card != null) else 354.0

	var clock_w := maxf(_clock_card.size.x, _clock_card.get_combined_minimum_size().x) if _clock_card != null else 480.0
	var clock_h := maxf(_clock_card.size.y, _clock_card.get_combined_minimum_size().y) if _clock_card != null else 124.0
	var clock_left := minf(_clock_card.position.x, vp_w - 10.0 - clock_w) if _clock_card != null else (vp_w - 490.0)
	var clock_bottom := (_clock_card.position.y + clock_h) if _clock_card != null else 132.0
	var right_bound := clock_left - 14.0
	var gap := right_bound - left_bound

	var style := _toast_panel.get_theme_stylebox("panel")
	var pad_x := (style.content_margin_left + style.content_margin_right) if style != null else 36.0
	var font := _toast_label.get_theme_font("font")
	var fsize := _toast_label.get_theme_font_size("font_size")
	var text_w := font.get_string_size(_toast_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x if font != null else float(_toast_label.text.length() * 9)
	var natural_w := ceilf(text_w + pad_x + 14.0)

	var q_right := (_quest_panel.position.x + maxf(_quest_panel.size.x, 318.0)) if (_quest_panel != null and _quest_panel.visible) else 0.0
	var q_bottom := (_quest_panel.position.y + maxf(_quest_panel.size.y, _quest_panel.get_combined_minimum_size().y)) if (_quest_panel != null and _quest_panel.visible) else 0.0

	if gap >= 220.0:
		var max_w := minf(380.0, gap)
		var target_w := clampf(natural_w, minf(180.0, max_w), max_w)
		_set_toast_box_width(target_w, pad_x)
		var final_w := maxf(target_w, _toast_panel.size.x)
		var tx := clampf(roundf(left_bound + (gap - final_w) * 0.5), left_bound, maxf(left_bound, right_bound - final_w))
		_toast_panel.position = Vector2(tx, 14.0)
	else:
		var max_w := clampf(vp_w - 32.0, 180.0, 380.0)
		var target_w := clampf(natural_w, minf(180.0, max_w), max_w)
		_set_toast_box_width(target_w, pad_x)
		var final_w := maxf(target_w, _toast_panel.size.x)
		var below_y := clock_bottom + 8.0
		var tx := roundf((vp_w - final_w) * 0.5)
		if q_right > 0.0 and tx < q_right + 10.0:
			var right_slot := vp_w - 16.0 - (q_right + 10.0)
			if right_slot >= final_w:
				tx = roundf(q_right + 10.0 + (right_slot - final_w) * 0.5)
			else:
				below_y = maxf(below_y, q_bottom + 8.0)
		_toast_panel.position = Vector2(tx, roundf(below_y))
	_syncing_toast = false


func _process(delta: float) -> void:
	if AudioSystem.muted != _last_muted:
		_sync_audio_icon()
	var traveling := _is_travel_open()
	if _bottom_bar != null:
		_bottom_bar.visible = (not _dialogue_open) and (not traveling)
	if traveling and _prompt_panel != null:
		_prompt_panel.visible = false
	var active_p := _get_active_player()
	if active_p != null:
		var flying_state := 1 if bool(active_p.get("is_flying")) else 0
		if flying_state != _last_flying:
			_sync_flight_button(flying_state == 1)
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			_toast_panel.visible = false
