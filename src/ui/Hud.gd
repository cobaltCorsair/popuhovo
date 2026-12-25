class_name Hud
extends Control

## Rich 'Birch Bark & Carved Wood' HUD: live hero medallion, 48h sky clock,
## clickable action buttons, 6-slot woven berry basket, and carved interaction badge.

const ITEM_ORDER := [
	"cloudberry", "strawberry", "blueberry", "raspberry",
	"cranberry", "currant", "lingonberry", "gooseberry", "pea",
]

const SEASON_ICONS: Dictionary = {
	"spring": preload("res://assets/original/ui/icon_season_spring.png"),
	"summer": preload("res://assets/original/ui/icon_season_summer.png"),
	"autumn": preload("res://assets/original/ui/icon_season_autumn.png"),
	"winter": preload("res://assets/original/ui/icon_season_winter.png"),
}

const TEX_RAINBOW_BUTTON: Texture2D = preload("res://assets/original/icons/icon_rainbow_button.png")
const TEX_PUH_GAZETTE: Texture2D = preload("res://assets/original/icons/icon_puh_gazette.png")
const TEX_LARN_STORYBOOK: Texture2D = preload("res://assets/original/icons/icon_larn_storybook.png")

var _hero_wrap: Control
var _medallion_wrap: Control
var _portrait: AnimatedPopushokPortrait
var _hero_card: PanelContainer
var _fluff_title: Label
var _fluff_label: Label
var _fluff_bar: ProgressBar
var _crown_icon: TextureRect
var _crown_title: Label
var _crown_label: Label
var _crown_bar: ProgressBar
var _satiety_label: Label
var _satiety_pill: PanelContainer
var _pips: Array[TextureRect] = []
var _rested_wrap: HBoxContainer
var _rested_label: Label
var _need_badges: Dictionary = {}
var _hunger_lbl: Label
var _groom_lbl: Label
var _clean_lbl: Label
var _energy_lbl: Label
var _hunger_bar: ProgressBar
var _groom_bar: ProgressBar
var _clean_bar: ProgressBar
var _energy_bar: ProgressBar

var _clock_card: Control
var _clock_plaque: PanelContainer
var _sky_medallion_wrap: Control
var _sky_disc: TextureRect
var _sky_dial_overlay: Control
var _phase_icon: TextureRect
var _time_label: Label
var _time_cap_label: Label
var _day_btn: Button
var _sound_btn: Button
var _weather_btn: Button
var _season_btn: Button
var _mail_btn: Button
var _mail_badge_wrap: Control
var _mail_badge_label: Label
var _gazette_btn: Button
var _gazette_dot: Panel
var _gazette_pulse_t: float = 0.0
var _buttons_pill: Button
var _calendar_btn: Button
var _lore_btn: Button

var _prompt_panel: PanelContainer
var _prompt_label: Label
var _bottom_bar: PanelContainer
var _flight_btn: Button
var _sandbox_btn: Button
var _sandbox_buff_pill: PanelContainer
var _sandbox_buff_lbl: Label
var _bio_status_row: HBoxContainer
var _bio_tex_cache: Dictionary = {}
var _bio_tick_accum: float = 0.0
var _slot_panels: Array[PanelContainer] = []
var _slot_icons: Array[TextureRect] = []
var _slot_counts: Array[Label] = []
var _slot_hover_frames: Array[Panel] = []
var _slot_item_ids: Array[String] = ["", "", "", "", "", ""]
var _slot_hovered: Array[bool] = [false, false, false, false, false, false]
var _hotbar_page: int = 0
var _hotbar_prev_btn: Button
var _hotbar_next_btn: Button
var _hotbar_page_pill: PanelContainer
var _hotbar_page_lbl: Label
var _hotbar_pan_accum: float = 0.0
var _ui_locked: bool = false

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

	EventBus.fluffiness_changed.connect(_on_hud_fluffiness_changed)
	EventBus.crown_changed.connect(_on_hud_crown_changed)
	EventBus.item_collected.connect(_on_hud_item_collected)
	EventBus.item_eaten.connect(_on_hud_item_eaten)
	EventBus.item_crafted.connect(_on_hud_item_crafted)
	EventBus.hotbar_changed.connect(_refresh)
	EventBus.popushok_puffed.connect(_on_hud_popushok_puffed)
	EventBus.trepuh_washed.connect(_on_hud_trepuh_washed)
	EventBus.time_updated.connect(_on_time_updated)
	EventBus.weather_changed.connect(_on_hud_weather_changed)
	EventBus.season_changed.connect(_on_hud_season_changed)
	EventBus.day_changed.connect(_on_hud_day_changed)
	EventBus.calendar_event_changed.connect(_on_hud_calendar_event_changed)
	EventBus.birthday_celebrated.connect(_on_hud_birthday_celebrated)
	EventBus.mailbox_requested.connect(_on_hud_mailbox_requested)
	EventBus.ui_modal_changed.connect(_on_hud_ui_modal_changed)
	EventBus.game_loaded.connect(_on_hud_game_reset)
	EventBus.new_game_started.connect(_on_hud_game_reset)
	EventBus.festival_changed.connect(_on_hud_festival_changed)
	EventBus.well_rested_changed.connect(_on_well_rested_changed)
	EventBus.sandbox_buff_changed.connect(_on_sandbox_buff_changed)
	if EventBus.has_signal("biology_status_changed"):
		EventBus.connect("biology_status_changed", _refresh_biology_statuses)
	EventBus.wardrobe_changed.connect(_refresh_biology_statuses)
	EventBus.interact_prompt_changed.connect(_on_prompt_changed)
	EventBus.toast_message.connect(_on_toast)
	EventBus.dialogue_requested.connect(_on_dialogue_requested)
	EventBus.dialogue_closed.connect(_on_dialogue_closed)
	EventBus.flight_unlocked.connect(_on_hud_flight_unlocked)
	EventBus.flight_mode_changed.connect(_on_hud_flight_mode_changed)
	EventBus.story_stage_changed.connect(_on_hud_story_stage_changed)
	EventBus.story_arc_changed.connect(_on_hud_story_arc_changed)
	EventBus.needs_changed.connect(_on_needs_changed)
	EventBus.trepuh_collapse_triggered.connect(_on_hud_trepuh_collapse)
	EventBus.rainbow_buttons_changed.connect(_on_hud_rainbow_buttons_changed)
	EventBus.daily_orders_changed.connect(_on_endless_hud_changed)
	EventBus.baby_nursery_changed.connect(_on_endless_hud_changed)
	EventBus.crown_prestige_up.connect(_on_crown_prestige_up)
	EventBus.nest_guest_hosted.connect(_on_hud_nest_guest_hosted)
	get_viewport().size_changed.connect(_on_top_hud_resized)
	_hero_card.resized.connect(_on_top_hud_resized)
	_clock_card.resized.connect(_on_top_hud_resized)
	_quest_panel.resized.connect(_sync_toast_pos)
	_refresh()
	_sync_gazette_and_buttons()


func _build_ui() -> void:
	# 1. Top-Left Royal Hero Portrait Medallion, Carved Vital Plaque & 4-Need Dock
	_hero_wrap = Control.new()
	_hero_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hero_wrap.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_hero_wrap.position = Vector2(10, 6)
	_hero_wrap.custom_minimum_size = Vector2(392, 170)
	_hero_wrap.size = Vector2(392, 170)
	add_child(_hero_wrap)

	# 1a. Right-extending Carved Birch Vital Plaque (tucked seamlessly behind left Hero Medallion)
	_hero_card = PanelContainer.new()
	_hero_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_hero_card.position = Vector2(74, 12)
	_hero_card.custom_minimum_size = Vector2(318, 104)
	_hero_card.size = Vector2(318, 104)
	var card_style := PopuhovoTheme.make_birch_box(12, 8)
	card_style.content_margin_left = 74
	card_style.content_margin_right = 26
	card_style.content_margin_top = 21
	card_style.content_margin_bottom = 20
	_hero_card.add_theme_stylebox_override("panel", card_style)
	_hero_wrap.add_child(_hero_card)

	var bars_col := VBoxContainer.new()
	bars_col.add_theme_constant_override("separation", 3)
	bars_col.alignment = BoxContainer.ALIGNMENT_CENTER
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
	f_ico.texture = load("%sicon_hud_fluff.png" % PopuhovoTheme.UI_DIR)
	f_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	f_ico.custom_minimum_size = Vector2(18, 18)
	f_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	f_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fluff_head.add_child(f_ico)

	_fluff_title = PopuhovoTheme.make_label(DataRegistry.loc("HUD_FLUFF"), 14, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_fluff_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fluff_head.add_child(_fluff_title)

	_rested_wrap = HBoxContainer.new()
	_rested_wrap.add_theme_constant_override("separation", 2)
	_rested_wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	_rested_wrap.visible = false
	_rested_wrap.tooltip_text = "%s (+25%% шаг)" % DataRegistry.loc("HUD_WELL_RESTED")
	fluff_head.add_child(_rested_wrap)

	var rested_ico := TextureRect.new()
	rested_ico.texture = load("%sicon_hud_rested.png" % PopuhovoTheme.UI_DIR)
	rested_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rested_ico.custom_minimum_size = Vector2(14, 14)
	rested_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rested_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rested_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rested_wrap.add_child(rested_ico)

	_rested_label = PopuhovoTheme.make_label("", 11, Color(0.62, 0.34, 0.06, 1.0), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_rested_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rested_wrap.add_child(_rested_label)

	_fluff_label = PopuhovoTheme.make_label("85%", 14, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	fluff_head.add_child(_fluff_label)

	_fluff_bar = ProgressBar.new()
	_fluff_bar.custom_minimum_size = Vector2(208, 12)
	_fluff_bar.max_value = 100
	_fluff_bar.show_percentage = false
	_fluff_bar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var f_styles := PopuhovoTheme.make_hud_bar_styles("ui_hud_bar_fluff.png")
	_fluff_bar.add_theme_stylebox_override("background", f_styles["bg"])
	_fluff_bar.add_theme_stylebox_override("fill", f_styles["fill"])
	fluff_group.add_child(_fluff_bar)

	# Crown group (clickable -> opens Royal Charter tab in Journal)
	var crown_group := VBoxContainer.new()
	crown_group.add_theme_constant_override("separation", 2)
	crown_group.mouse_filter = Control.MOUSE_FILTER_STOP
	crown_group.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	crown_group.tooltip_text = "Открыть Королевскую грамоту"
	crown_group.mouse_entered.connect(func() -> void: crown_group.modulate = Color(1.06, 1.03, 0.96, 1.0))
	crown_group.mouse_exited.connect(func() -> void: crown_group.modulate = Color.WHITE)
	crown_group.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and not _dialogue_open:
			AudioSystem.play_ui_click()
			EventBus.journal_open_tab_requested.emit(JournalModal.TAB_PASS)
	)
	bars_col.add_child(crown_group)

	var crown_head := HBoxContainer.new()
	crown_head.add_theme_constant_override("separation", 5)
	crown_head.alignment = BoxContainer.ALIGNMENT_CENTER
	crown_head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crown_group.add_child(crown_head)

	_crown_icon = TextureRect.new()
	_crown_icon.texture = load("%sicon_hud_crown_grey.png" % PopuhovoTheme.UI_DIR)
	_crown_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_crown_icon.custom_minimum_size = Vector2(18, 18)
	_crown_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_crown_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_crown_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crown_head.add_child(_crown_icon)

	_crown_title = PopuhovoTheme.make_label(DataRegistry.loc("HUD_CROWN"), 14, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_crown_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_crown_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crown_head.add_child(_crown_title)

	_crown_label = PopuhovoTheme.make_label("10%", 14, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_crown_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crown_head.add_child(_crown_label)

	_crown_bar = ProgressBar.new()
	_crown_bar.custom_minimum_size = Vector2(208, 12)
	_crown_bar.max_value = 100
	_crown_bar.show_percentage = false
	_crown_bar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_crown_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var c_styles := PopuhovoTheme.make_hud_bar_styles("ui_hud_bar_crown.png")
	_crown_bar.add_theme_stylebox_override("background", c_styles["bg"])
	_crown_bar.add_theme_stylebox_override("fill", c_styles["fill"])
	crown_group.add_child(_crown_bar)

	# 1b. Left Overlapping Royal Hero Portrait Medallion (enlarged 140x128 so ears, crown, wings, tail & tall hats never clip)
	_medallion_wrap = Control.new()
	_medallion_wrap.custom_minimum_size = Vector2(140, 128)
	_medallion_wrap.size = Vector2(140, 128)
	_medallion_wrap.position = Vector2(0, 0)
	_medallion_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hero_wrap.add_child(_medallion_wrap)

	var med_bg := TextureRect.new()
	med_bg.texture = load("%sui_hero_medallion_bg.png" % PopuhovoTheme.UI_DIR)
	med_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	med_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	med_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	med_bg.position = Vector2(21, 18)
	med_bg.size = Vector2(98, 98)
	med_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_medallion_wrap.add_child(med_bg)

	var med_center := CenterContainer.new()
	med_center.position = Vector2(34, 38)
	med_center.size = Vector2(67, 62)
	med_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_medallion_wrap.add_child(med_center)

	_portrait = PopuhovoTheme.make_popushok_portrait("player_baby", "crown_grey", 1, true)
	_portrait.react_hop_px = 3.0
	_portrait.tooltip_text = "Погладить попушка"
	med_center.add_child(_portrait)

	var med_frame := TextureRect.new()
	med_frame.texture = load("%sui_hero_medallion_frame.png" % PopuhovoTheme.UI_DIR)
	med_frame.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	med_frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	med_frame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	med_frame.position = Vector2.ZERO
	med_frame.size = Vector2(140, 128)
	med_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_medallion_wrap.add_child(med_frame)

	# Bottom-center Dark-Oak 3-Berry Satiety Crest Pill (exact mirror of [N] crest on Right Medallion!)
	_satiety_pill = PanelContainer.new()
	_satiety_pill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_satiety_pill.position = Vector2(37, 102)
	_satiety_pill.custom_minimum_size = Vector2(66, 24)
	_satiety_pill.size = Vector2(66, 24)
	_satiety_pill.mouse_filter = Control.MOUSE_FILTER_STOP
	_satiety_pill.add_theme_stylebox_override("panel", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_normal.png", 6, 3))
	_medallion_wrap.add_child(_satiety_pill)

	var pip_row := HBoxContainer.new()
	pip_row.add_theme_constant_override("separation", 3)
	pip_row.alignment = BoxContainer.ALIGNMENT_CENTER
	pip_row.mouse_filter = Control.MOUSE_FILTER_PASS
	_satiety_pill.add_child(pip_row)
	for _i in range(3):
		var pip := TextureRect.new()
		pip.texture = load("%sicon_hud_pip_empty.png" % PopuhovoTheme.UI_DIR)
		pip.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		pip.custom_minimum_size = Vector2(16, 16)
		pip.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pip.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pip.mouse_filter = Control.MOUSE_FILTER_PASS
		pip_row.add_child(pip)
		_pips.append(pip)

	# 1c. Bottom 4 Carved Birch & Brass Needs Badges (392x34, flush beneath Hero Crest)
	var needs_row := HBoxContainer.new()
	needs_row.position = Vector2(0, 132)
	needs_row.size = Vector2(392, 34)
	needs_row.custom_minimum_size = Vector2(392, 34)
	needs_row.add_theme_constant_override("separation", 5)
	needs_row.alignment = BoxContainer.ALIGNMENT_BEGIN
	_hero_wrap.add_child(needs_row)

	var need_specs := [
		["hunger", DataRegistry.loc("HUD_NEED_HUNGER"), "icon_need_hunger.png", "ui_hud_bar_crown.png"],
		["groom", DataRegistry.loc("HUD_NEED_GROOM"), "icon_need_groom.png", "ui_hud_bar_fluff.png"],
		["clean", DataRegistry.loc("HUD_NEED_CLEAN"), "icon_need_clean.png", "ui_hud_bar_fluff.png"],
		["energy", DataRegistry.loc("HUD_NEED_ENERGY"), "icon_need_energy.png", "ui_hud_bar_crown.png"],
	]
	for spec in need_specs:
		var badge := PanelContainer.new()
		badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		badge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		badge.custom_minimum_size = Vector2(86, 34)
		badge.mouse_filter = Control.MOUSE_FILTER_STOP
		badge.add_theme_stylebox_override("panel", PopuhovoTheme.make_hud_pill_style("ui_hud_pill_normal.png", 6, 4))
		needs_row.add_child(badge)
		_need_badges[str(spec[0])] = badge

		var nhbox := HBoxContainer.new()
		nhbox.add_theme_constant_override("separation", 4)
		nhbox.alignment = BoxContainer.ALIGNMENT_CENTER
		nhbox.mouse_filter = Control.MOUSE_FILTER_PASS
		badge.add_child(nhbox)

		var nico := TextureRect.new()
		nico.texture = load("%s%s" % [PopuhovoTheme.UI_DIR, str(spec[2])])
		nico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		nico.custom_minimum_size = Vector2(18, 18)
		nico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		nico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		nico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		nico.mouse_filter = Control.MOUSE_FILTER_PASS
		nhbox.add_child(nico)

		var ncol := VBoxContainer.new()
		ncol.add_theme_constant_override("separation", 2)
		ncol.alignment = BoxContainer.ALIGNMENT_CENTER
		ncol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ncol.mouse_filter = Control.MOUSE_FILTER_PASS
		nhbox.add_child(ncol)

		var nlbl := PopuhovoTheme.make_label(str(spec[1]), 11, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		nlbl.mouse_filter = Control.MOUSE_FILTER_PASS
		ncol.add_child(nlbl)

		var nbar := ProgressBar.new()
		nbar.custom_minimum_size = Vector2(46, 8)
		nbar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nbar.max_value = 100
		nbar.show_percentage = false
		nbar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		nbar.mouse_filter = Control.MOUSE_FILTER_PASS
		var nb_styles := PopuhovoTheme.make_hud_bar_styles(str(spec[3]))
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

	# 1d. Carved Dark-Oak & Antique-Brass Story Quest Ribbon aligned flush beneath Hero Crest (clickable -> Chapters!)
	_quest_panel = PanelContainer.new()
	_quest_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_quest_panel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_quest_panel.tooltip_text = "Открыть главы и поручения в Дневнике [J]"
	_quest_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_quest_panel.position = Vector2(10, 182)
	_quest_panel.custom_minimum_size = Vector2(392, 0)
	_quest_panel.size = Vector2(392, 0)
	var q_normal := PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_normal.png", 12, 8)
	var q_hover := PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_hover.png", 12, 8)
	_quest_panel.add_theme_stylebox_override("panel", q_normal)
	_quest_panel.mouse_entered.connect(func() -> void: _quest_panel.add_theme_stylebox_override("panel", q_hover))
	_quest_panel.mouse_exited.connect(func() -> void: _quest_panel.add_theme_stylebox_override("panel", q_normal))
	_quest_panel.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and not _dialogue_open:
			AudioSystem.play_ui_click()
			EventBus.journal_open_tab_requested.emit(JournalModal.TAB_CHAPTERS)
	)
	add_child(_quest_panel)

	var q_hbox := HBoxContainer.new()
	q_hbox.add_theme_constant_override("separation", 9)
	q_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	q_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_quest_panel.add_child(q_hbox)

	var q_ico := TextureRect.new()
	q_ico.texture = load("%sicon_hud_journal.png" % PopuhovoTheme.UI_DIR)
	q_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	q_ico.custom_minimum_size = Vector2(20, 20)
	q_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	q_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	q_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	q_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	q_hbox.add_child(q_ico)

	var q_vbox := VBoxContainer.new()
	q_vbox.add_theme_constant_override("separation", 1)
	q_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	q_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	q_hbox.add_child(q_vbox)

	_quest_kicker = PopuhovoTheme.make_label("ИСТОРИЯ", 11, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_quest_kicker.add_theme_color_override("font_outline_color", Color(0.14, 0.06, 0.02, 0.90))
	_quest_kicker.add_theme_constant_override("outline_size", 1)
	_quest_kicker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	q_vbox.add_child(_quest_kicker)

	_quest_label = PopuhovoTheme.make_label("", 13, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_quest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quest_label.custom_minimum_size = Vector2(328.0, 0.0)
	_quest_label.add_theme_constant_override("line_spacing", 1)
	_quest_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	q_vbox.add_child(_quest_label)

	# 2. Top-Right Celestial Sky Clock Medallion, Carved Birch Plaque & Quick-Action Dock
	_clock_card = Control.new()
	_clock_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clock_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_clock_card.anchor_left = 1.0
	_clock_card.anchor_right = 1.0
	_clock_card.anchor_top = 0.0
	_clock_card.anchor_bottom = 0.0
	_clock_card.offset_left = -472.0
	_clock_card.offset_right = -10.0
	_clock_card.offset_top = 8.0
	_clock_card.offset_bottom = 194.0
	_clock_card.custom_minimum_size = Vector2(462, 186)
	add_child(_clock_card)

	# 2a. Left Carved Birch Time, Weather & Season Plaque (tucked seamlessly behind right Celestial Medallion)
	_clock_plaque = PanelContainer.new()
	_clock_plaque.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_clock_plaque.position = Vector2(0, 2)
	_clock_plaque.custom_minimum_size = Vector2(402, 104)
	_clock_plaque.size = Vector2(402, 104)
	var clock_style := PopuhovoTheme.make_birch_box(12, 8)
	clock_style.content_margin_left = 26
	clock_style.content_margin_right = 62
	clock_style.content_margin_top = 20
	clock_style.content_margin_bottom = 20
	_clock_plaque.add_theme_stylebox_override("panel", clock_style)
	_clock_card.add_child(_clock_plaque)

	var clock_vbox := VBoxContainer.new()
	clock_vbox.add_theme_constant_override("separation", 4)
	clock_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_clock_plaque.add_child(clock_vbox)

	# Row 1: Phase Icon + 48h Time Readout + Compact [-][+] Zoom Buttons
	var clock_top := HBoxContainer.new()
	clock_top.add_theme_constant_override("separation", 4)
	clock_top.alignment = BoxContainer.ALIGNMENT_CENTER
	clock_vbox.add_child(clock_top)

	_phase_icon = TextureRect.new()
	_phase_icon.texture = load("%sicon_day.png" % PopuhovoTheme.UI_DIR)
	_phase_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_phase_icon.custom_minimum_size = Vector2(20, 20)
	_phase_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_phase_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	clock_top.add_child(_phase_icon)

	_time_label = PopuhovoTheme.make_label("День · 12:00", 17, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	clock_top.add_child(_time_label)

	_time_cap_label = PopuhovoTheme.make_label("/48", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_time_cap_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clock_top.add_child(_time_cap_label)

	var zoom_out := PopuhovoTheme.make_hud_square_button("%sicon_zoom_out.png" % PopuhovoTheme.UI_DIR, Vector2(28, 28))
	zoom_out.tooltip_text = "Отдалить камеру (-)"
	zoom_out.pressed.connect(func() -> void: EventBus.zoom_delta_requested.emit(-0.25))
	clock_top.add_child(zoom_out)

	var zoom_in := PopuhovoTheme.make_hud_square_button("%sicon_zoom_in.png" % PopuhovoTheme.UI_DIR, Vector2(28, 28))
	zoom_in.tooltip_text = "Приблизить камеру (+)"
	zoom_in.pressed.connect(func() -> void: EventBus.zoom_delta_requested.emit(0.25))
	clock_top.add_child(zoom_in)

	# Row 2: Clickable Dark-Oak Weather Pill + Season Switcher + Sound [M] + Pause Menu [Esc]
	var utility_row := HBoxContainer.new()
	utility_row.add_theme_constant_override("separation", 4)
	utility_row.alignment = BoxContainer.ALIGNMENT_CENTER
	clock_vbox.add_child(utility_row)

	_weather_btn = PopuhovoTheme.make_hud_pill_button(
		_clean_hud_text(DataRegistry.loc("WEATHER_CLEAR")),
		"%sicon_weather_clear.png" % PopuhovoTheme.UI_DIR,
		12,
		Vector2(150, 30),
		true,
		6,
		true,
		"%sicon_hud_cycle.png" % PopuhovoTheme.UI_DIR
	)
	_weather_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_weather_btn.tooltip_text = "Погода в Попухово (нажми, чтобы сменить)"
	_weather_btn.pressed.connect(func() -> void:
		var nw := TimeSystem.cycle_weather()
		_sync_weather_btn()
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_WEATHER_" + nw.to_upper()))
	)
	utility_row.add_child(_weather_btn)

	_season_btn = PopuhovoTheme.make_hud_pill_button(
		TimeSystem.get_season_title(),
		"",
		12,
		Vector2(88, 30),
		true,
		6,
		false
	)
	_season_btn.tooltip_text = "Сезон в Попухово (нажми, чтобы сменить)"
	# Note: make_hud_pill_button already connects AudioSystem.play_ui_click() on pressed
	_season_btn.pressed.connect(func() -> void:
		var ns := TimeSystem.cycle_season()
		_sync_season_btn()
		EventBus.toast_message.emit(_season_toast_text(ns))
	)
	utility_row.add_child(_season_btn)

	_sound_btn = PopuhovoTheme.make_hud_square_button("%sicon_sound_on.png" % PopuhovoTheme.UI_DIR, Vector2(30, 30))
	_sound_btn.tooltip_text = "%s [M]" % DataRegistry.loc("HUD_BTN_SOUND")
	_sound_btn.pressed.connect(func() -> void:
		AudioSystem.toggle_mute()
		_sync_audio_icon()
	)
	utility_row.add_child(_sound_btn)

	var menu_btn := PopuhovoTheme.make_hud_square_button("%sicon_hud_gear.png" % PopuhovoTheme.UI_DIR, Vector2(30, 30))
	menu_btn.tooltip_text = "Меню паузы [Esc]"
	menu_btn.pressed.connect(func() -> void: EventBus.pause_toggle_requested.emit())
	utility_row.add_child(menu_btn)

	# 2b. Right Overlapping Celestial Sky Clock Medallion (Day/Night [N] Interactive Dial)
	_sky_medallion_wrap = Control.new()
	_sky_medallion_wrap.position = Vector2(351, 0)
	_sky_medallion_wrap.size = Vector2(111, 108)
	_sky_medallion_wrap.custom_minimum_size = Vector2(111, 108)
	_sky_medallion_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clock_card.add_child(_sky_medallion_wrap)

	_sky_disc = TextureRect.new()
	_sky_disc.texture = load("%sui_sky_day.png" % PopuhovoTheme.UI_DIR)
	_sky_disc.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sky_disc.position = Vector2(14, 14)
	_sky_disc.size = Vector2(82, 82)
	_sky_disc.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	_sky_disc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sky_medallion_wrap.add_child(_sky_disc)

	_sky_dial_overlay = SkyClockDialOverlay.new()
	_sky_dial_overlay.position = Vector2(14, 14)
	_sky_dial_overlay.size = Vector2(82, 82)
	_sky_dial_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sky_medallion_wrap.add_child(_sky_dial_overlay)

	var sky_frame := TextureRect.new()
	sky_frame.texture = load("%sui_sky_clock_frame.png" % PopuhovoTheme.UI_DIR)
	sky_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sky_frame.position = Vector2.ZERO
	sky_frame.size = Vector2(111, 108)
	sky_frame.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	sky_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sky_medallion_wrap.add_child(sky_frame)

	# Mini Sun/Moon [N] crest badge on the bottom rim of the Celestial Medallion
	var sky_crest := PanelContainer.new()
	sky_crest.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sky_crest.position = Vector2(35, 84)
	sky_crest.custom_minimum_size = Vector2(41, 22)
	sky_crest.size = Vector2(41, 22)
	sky_crest.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sky_crest.add_theme_stylebox_override("panel", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_normal.png", 5, 2))
	_sky_medallion_wrap.add_child(sky_crest)

	var crest_hbox := HBoxContainer.new()
	crest_hbox.add_theme_constant_override("separation", 3)
	crest_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	crest_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sky_crest.add_child(crest_hbox)

	var crest_ico := TextureRect.new()
	crest_ico.texture = load("%sicon_hud_daynight.png" % PopuhovoTheme.UI_DIR)
	crest_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	crest_ico.custom_minimum_size = Vector2(16, 16)
	crest_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crest_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crest_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crest_hbox.add_child(crest_ico)

	var crest_lbl := PopuhovoTheme.make_label("N", 11, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	crest_lbl.add_theme_color_override("font_outline_color", Color(0.12, 0.05, 0.02, 0.95))
	crest_lbl.add_theme_constant_override("outline_size", 2)
	crest_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crest_hbox.add_child(crest_lbl)

	_day_btn = Button.new()
	_day_btn.flat = true
	_day_btn.position = Vector2.ZERO
	_day_btn.size = Vector2(111, 108)
	_day_btn.focus_mode = Control.FOCUS_NONE
	_day_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_day_btn.tooltip_text = "Небесные часы · Сменить День / Ночь [N]"
	var empty_sb := StyleBoxEmpty.new()
	for st in ["normal", "hover", "pressed", "disabled", "focus"]:
		_day_btn.add_theme_stylebox_override(st, empty_sb)
	_day_btn.mouse_entered.connect(func() -> void:
		_sky_medallion_wrap.modulate = Color(1.07, 1.05, 0.99, 1.0)
	)
	_day_btn.mouse_exited.connect(func() -> void:
		_sky_medallion_wrap.modulate = Color.WHITE
	)
	_day_btn.button_down.connect(func() -> void:
		_sky_medallion_wrap.modulate = Color(0.92, 0.90, 0.86, 1.0)
	)
	_day_btn.button_up.connect(func() -> void:
		_sky_medallion_wrap.modulate = Color(1.07, 1.05, 0.99, 1.0)
	)
	_day_btn.pressed.connect(func() -> void:
		AudioSystem.play_ui_click()
		TimeSystem.toggle_day_night()
	)
	_sky_medallion_wrap.add_child(_day_btn)

	# 2c. Bottom Storybook Quick-Action Dock: Journal [J] · Gazette [N] · Postbox · Album · Photo [P]
	var dock_row := HBoxContainer.new()
	dock_row.position = Vector2(0, 114)
	dock_row.size = Vector2(462, 34)
	dock_row.custom_minimum_size = Vector2(462, 34)
	dock_row.add_theme_constant_override("separation", 4)
	dock_row.alignment = BoxContainer.ALIGNMENT_END
	_clock_card.add_child(dock_row)

	var journal_btn := PopuhovoTheme.make_hud_pill_button(
		_clean_hud_text(DataRegistry.loc("HUD_BTN_JOURNAL")),
		"%sicon_hud_journal.png" % PopuhovoTheme.UI_DIR,
		12,
		Vector2(86, 34),
		false,
		6
	)
	_set_dock_icon_size(journal_btn, 18)
	journal_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	journal_btn.tooltip_text = "Дневник Попухово [J / Tab]"
	journal_btn.pressed.connect(_on_journal_btn_pressed)
	dock_row.add_child(journal_btn)

	var gazette_wrap := Control.new()
	gazette_wrap.custom_minimum_size = Vector2(88, 34)
	gazette_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gazette_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dock_row.add_child(gazette_wrap)

	_gazette_btn = PopuhovoTheme.make_hud_pill_button(
		"Вестник",
		"res://assets/original/icons/icon_puh_gazette.png",
		12,
		Vector2(88, 34),
		false,
		6
	)
	_set_dock_icon_size(_gazette_btn, 18)
	_gazette_btn.set_anchors_preset(Control.PRESET_FULL_RECT)
	_gazette_btn.tooltip_text = "Вестник Попухово, поручения дня, Детский сад и Летопись [N]"
	_gazette_btn.pressed.connect(_on_gazette_btn_pressed)
	gazette_wrap.add_child(_gazette_btn)

	_gazette_dot = Panel.new()
	_gazette_dot.anchor_left = 1.0
	_gazette_dot.anchor_right = 1.0
	_gazette_dot.anchor_top = 0.0
	_gazette_dot.anchor_bottom = 0.0
	_gazette_dot.offset_left = -9.0
	_gazette_dot.offset_right = 3.0
	_gazette_dot.offset_top = -3.0
	_gazette_dot.offset_bottom = 9.0
	_gazette_dot.pivot_offset = Vector2(6.0, 6.0)
	_gazette_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gazette_dot.visible = false
	var dot_sb := StyleBoxFlat.new()
	dot_sb.bg_color = Color("#f06434")
	dot_sb.border_color = Color("#fff1a8")
	dot_sb.set_border_width_all(2)
	dot_sb.set_corner_radius_all(6)
	_gazette_dot.add_theme_stylebox_override("panel", dot_sb)
	gazette_wrap.add_child(_gazette_dot)

	var mail_wrap := Control.new()
	mail_wrap.custom_minimum_size = Vector2(74, 34)
	mail_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mail_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dock_row.add_child(mail_wrap)

	_mail_btn = PopuhovoTheme.make_hud_pill_button(
		_clean_hud_text(DataRegistry.loc("JOURNAL_BTN_POSTBOX")),
		"%sicon_hud_mail.png" % PopuhovoTheme.UI_DIR,
		12,
		Vector2(74, 34),
		false,
		6
	)
	_set_dock_icon_size(_mail_btn, 18)
	_mail_btn.set_anchors_preset(Control.PRESET_FULL_RECT)
	_mail_btn.tooltip_text = "Открытки Гнездо-почты"
	_mail_btn.pressed.connect(_on_mail_btn_pressed)
	mail_wrap.add_child(_mail_btn)

	_mail_badge_wrap = Control.new()
	_mail_badge_wrap.anchor_left = 1.0
	_mail_badge_wrap.anchor_right = 1.0
	_mail_badge_wrap.anchor_top = 0.0
	_mail_badge_wrap.anchor_bottom = 0.0
	_mail_badge_wrap.offset_left = -18.0
	_mail_badge_wrap.offset_right = 4.0
	_mail_badge_wrap.offset_top = -6.0
	_mail_badge_wrap.offset_bottom = 16.0
	_mail_badge_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mail_wrap.add_child(_mail_badge_wrap)

	var seal_tex := TextureRect.new()
	seal_tex.texture = load("%sui_mail_seal_badge.png" % PopuhovoTheme.UI_DIR)
	seal_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	seal_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	seal_tex.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	seal_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mail_badge_wrap.add_child(seal_tex)

	_mail_badge_label = PopuhovoTheme.make_label("1", 12, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_mail_badge_label.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_mail_badge_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_mail_badge_label.offset_top = -1.0
	_mail_badge_label.add_theme_color_override("font_outline_color", Color(0.24, 0.03, 0.03, 0.96))
	_mail_badge_label.add_theme_constant_override("outline_size", 1)
	_mail_badge_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mail_badge_wrap.add_child(_mail_badge_label)

	var album_btn := PopuhovoTheme.make_hud_pill_button(
		_clean_hud_text(DataRegistry.loc("HUD_BTN_ALBUM")),
		"%sicon_hud_album.png" % PopuhovoTheme.UI_DIR,
		12,
		Vector2(80, 34),
		false,
		6
	)
	_set_dock_icon_size(album_btn, 18)
	album_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	album_btn.tooltip_text = "Альбом достижений и коллекций"
	album_btn.pressed.connect(_on_album_btn_pressed)
	dock_row.add_child(album_btn)

	var photo_btn := PopuhovoTheme.make_hud_pill_button(
		_clean_hud_text(DataRegistry.loc("HUD_BTN_PHOTO")),
		"%sicon_hud_camera.png" % PopuhovoTheme.UI_DIR,
		12,
		Vector2(66, 34),
		false,
		6
	)
	_set_dock_icon_size(photo_btn, 18)
	photo_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	photo_btn.tooltip_text = "Сказочный фоторежим [P]"
	photo_btn.pressed.connect(_on_photo_btn_pressed)
	dock_row.add_child(photo_btn)

	# 2d. Calendar Pill + Lore Chronicles Pill + Rainbow Buttons Mini-Pill Row directly below dock_row
	var cal_row := HBoxContainer.new()
	cal_row.position = Vector2(0, 152)
	cal_row.size = Vector2(462, 30)
	cal_row.custom_minimum_size = Vector2(462, 30)
	cal_row.add_theme_constant_override("separation", 4)
	cal_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_clock_card.add_child(cal_row)

	_calendar_btn = PopuhovoTheme.make_hud_pill_button(
		"",
		"",
		12,
		Vector2(254, 30),
		true,
		8,
		false
	)
	_calendar_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if _calendar_btn.has_meta("pill_label"):
		var cal_lbl_var: Variant = _calendar_btn.get_meta("pill_label")
		if cal_lbl_var is Label:
			var cal_lbl := cal_lbl_var as Label
			cal_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			cal_lbl.clip_text = true
			cal_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			cal_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_calendar_btn.pressed.connect(_on_calendar_btn_pressed)
	cal_row.add_child(_calendar_btn)

	_lore_btn = PopuhovoTheme.make_hud_pill_button(
		"Хроники [L]",
		"res://assets/original/icons/icon_larn_storybook.png",
		12,
		Vector2(122, 30),
		true,
		7,
		false
	)
	_set_dock_icon_size(_lore_btn, 16)
	if _lore_btn.has_meta("pill_label"):
		var lore_lbl_var: Variant = _lore_btn.get_meta("pill_label")
		if lore_lbl_var is Label:
			var lore_lbl: Label = lore_lbl_var as Label
			lore_lbl.add_theme_color_override("font_color", PopuhovoTheme.CREAM_LIGHT)
			lore_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.94))
			lore_lbl.add_theme_constant_override("outline_size", 1)
	_lore_btn.tooltip_text = "Хроники Попухово: Пух-Пикс, Театр, Библиотека Ларна и Журнал мод [L]"
	_lore_btn.pressed.connect(_on_lore_btn_pressed)
	cal_row.add_child(_lore_btn)

	_buttons_pill = PopuhovoTheme.make_hud_pill_button(
		"0",
		"res://assets/original/icons/icon_rainbow_button.png",
		13,
		Vector2(72, 30),
		true,
		7,
		false
	)
	_set_dock_icon_size(_buttons_pill, 18)
	if _buttons_pill.has_meta("pill_label"):
		var rb_lbl_var: Variant = _buttons_pill.get_meta("pill_label")
		if rb_lbl_var is Label:
			var rb_lbl := rb_lbl_var as Label
			rb_lbl.add_theme_color_override("font_color", PopuhovoTheme.GOLD_ACCENT)
			rb_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.94))
			rb_lbl.add_theme_constant_override("outline_size", 1)
	_buttons_pill.tooltip_text = "Радужные пуговки · Нажми, чтобы открыть Вестник Попухово [N]"
	_buttons_pill.pressed.connect(_on_gazette_btn_pressed)
	cal_row.add_child(_buttons_pill)

	_sync_weather_btn()
	_sync_season_btn()
	_sync_calendar_btn()
	_sync_mail_btn()
	_sync_gazette_and_buttons()

	# 3. Bottom-Center Compact Interaction Pill + 6-Slot Berry Basket
	var bottom_center := VBoxContainer.new()
	bottom_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_center.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bottom_center.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bottom_center.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bottom_center.offset_left = -560
	bottom_center.offset_right = 560
	bottom_center.offset_top = -148
	bottom_center.offset_bottom = -8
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
	_prompt_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(18, 9))
	prompt_center.add_child(_prompt_panel)

	_prompt_label = PopuhovoTheme.make_label("", 17, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_CENTER)
	_prompt_panel.add_child(_prompt_label)

	var bar_center := CenterContainer.new()
	bar_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_center.add_child(bar_center)

	_bottom_bar = PanelContainer.new()
	_bottom_bar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_bottom_bar.mouse_filter = Control.MOUSE_FILTER_STOP
	_bottom_bar.mouse_force_pass_scroll_events = false
	_bottom_bar.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_box(24, 18))
	_bottom_bar.gui_input.connect(func(ev: InputEvent) -> void:
		_on_hotbar_scroll_input(ev, _bottom_bar)
	)
	bar_center.add_child(_bottom_bar)

	var bar_hbox := HBoxContainer.new()
	bar_hbox.mouse_filter = Control.MOUSE_FILTER_PASS
	bar_hbox.add_theme_constant_override("separation", 6)
	bar_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_bottom_bar.add_child(bar_hbox)

	var puff_btn := PopuhovoTheme.make_hud_pill_button("%s [Space]" % DataRegistry.loc("HUD_BTN_PUFF"), "%sicon_puff.png" % PopuhovoTheme.UI_DIR, 14, Vector2(124, 44), false, 10)
	puff_btn.pressed.connect(_trigger_player_puff)
	bar_hbox.add_child(puff_btn)

	var groom_btn := PopuhovoTheme.make_hud_pill_button("%s [R]" % DataRegistry.loc("HUD_BTN_GROOM"), "%sicon_hud_fluff.png" % PopuhovoTheme.UI_DIR, 14, Vector2(96, 44), false, 10)
	groom_btn.tooltip_text = "Подпушиться и расчесаться [R]"
	groom_btn.pressed.connect(_trigger_player_groom)
	bar_hbox.add_child(groom_btn)

	var nap_btn := PopuhovoTheme.make_hud_pill_button("%s [Z]" % DataRegistry.loc("HUD_BTN_NAP"), "%sicon_need_energy.png" % PopuhovoTheme.UI_DIR, 14, Vector2(94, 44), false, 10)
	nap_btn.tooltip_text = "Вздремнуть на мягком мху [Z] (только не в колючках!)"
	nap_btn.pressed.connect(_trigger_player_nap)
	bar_hbox.add_child(nap_btn)

	_flight_btn = PopuhovoTheme.make_hud_pill_button("%s [F]" % DataRegistry.loc("HUD_BTN_LAND"), "", 14, Vector2(118, 44), false, 10)
	_flight_btn.visible = FluffSystem.flight_unlocked
	_flight_btn.tooltip_text = "Переключить полёт / ходьбу [F]"
	_flight_btn.pressed.connect(_trigger_toggle_flight)
	bar_hbox.add_child(_flight_btn)

	_sandbox_btn = PopuhovoTheme.make_hud_pill_button(DataRegistry.loc("HUD_BTN_SANDBOX"), "res://assets/original/ui/icon_sandbox_picnic.png", 13, Vector2(126, 44), false, 8)
	_sandbox_btn.tooltip_text = "Песочница: стройка [B], пикник, клубок, пузыри и свирель [Q]"
	_sandbox_btn.pressed.connect(_trigger_toggle_sandbox)
	bar_hbox.add_child(_sandbox_btn)

	var hotbar_hbox := HBoxContainer.new()
	hotbar_hbox.mouse_filter = Control.MOUSE_FILTER_PASS
	hotbar_hbox.add_theme_constant_override("separation", 4)
	hotbar_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	bar_hbox.add_child(hotbar_hbox)

	_hotbar_prev_btn = PopuhovoTheme.make_arrow_button(
		"◀",
		"Предыдущая страница ягодок (колёсико мыши)",
		Vector2(32, 48)
	)
	_style_hotbar_arrow(_hotbar_prev_btn)
	_hotbar_prev_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_hotbar_prev_btn.mouse_force_pass_scroll_events = false
	_hotbar_prev_btn.pressed.connect(func() -> void: _step_hotbar_page(-1))
	_hotbar_prev_btn.gui_input.connect(func(ev: InputEvent) -> void:
		_on_hotbar_scroll_input(ev, _hotbar_prev_btn)
	)
	hotbar_hbox.add_child(_hotbar_prev_btn)

	var hover_box_style := StyleBoxFlat.new()
	hover_box_style.draw_center = false
	hover_box_style.border_color = Color(1.0, 0.89, 0.42, 0.96)
	hover_box_style.set_border_width_all(2)
	hover_box_style.set_corner_radius_all(5)

	for i in range(6):
		var slot := PanelContainer.new()
		slot.custom_minimum_size = Vector2(50, 50)
		slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		slot.mouse_filter = Control.MOUSE_FILTER_STOP
		slot.mouse_force_pass_scroll_events = false
		slot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		slot.add_theme_stylebox_override("panel", PopuhovoTheme.make_slot_style(false))
		var idx := i
		slot.mouse_entered.connect(func() -> void:
			_slot_hovered[idx] = true
			_apply_slot_hover_visual(idx)
		)
		slot.mouse_exited.connect(func() -> void:
			_slot_hovered[idx] = false
			_apply_slot_hover_visual(idx)
		)
		slot.gui_input.connect(func(ev: InputEvent) -> void:
			if _on_hotbar_scroll_input(ev, slot):
				return
			if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
				_activate_slot(idx)
				slot.accept_event()
		)
		hotbar_hbox.add_child(slot)

		var overlay := Control.new()
		overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
		overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(overlay)

		var hover_frame := Panel.new()
		hover_frame.visible = false
		hover_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hover_frame.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		hover_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
		hover_frame.offset_left = -5.0
		hover_frame.offset_top = -5.0
		hover_frame.offset_right = 5.0
		hover_frame.offset_bottom = 5.0
		hover_frame.add_theme_stylebox_override("panel", hover_box_style)
		overlay.add_child(hover_frame)

		var k_lbl := PopuhovoTheme.make_label(str(i + 1), 12, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, true)
		k_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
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
		cnt.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cnt.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		cnt.offset_left = -36
		cnt.offset_top = -16
		cnt.offset_right = -1
		cnt.offset_bottom = 0
		cnt.add_theme_color_override("font_outline_color", Color(0.16, 0.08, 0.04, 1.0))
		cnt.add_theme_constant_override("outline_size", 2)
		overlay.add_child(cnt)

		_slot_panels.append(slot)
		_slot_icons.append(ico)
		_slot_counts.append(cnt)
		_slot_hover_frames.append(hover_frame)

	_hotbar_next_btn = PopuhovoTheme.make_arrow_button(
		"▶",
		"Следующая страница ягодок (колёсико мыши)",
		Vector2(32, 48)
	)
	_style_hotbar_arrow(_hotbar_next_btn)
	_hotbar_next_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_hotbar_next_btn.mouse_force_pass_scroll_events = false
	_hotbar_next_btn.pressed.connect(func() -> void: _step_hotbar_page(1))
	_hotbar_next_btn.gui_input.connect(func(ev: InputEvent) -> void:
		_on_hotbar_scroll_input(ev, _hotbar_next_btn)
	)
	hotbar_hbox.add_child(_hotbar_next_btn)

	_hotbar_page_pill = PanelContainer.new()
	_hotbar_page_pill.custom_minimum_size = Vector2(40, 48)
	_hotbar_page_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_hotbar_page_pill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_hotbar_page_pill.mouse_filter = Control.MOUSE_FILTER_STOP
	_hotbar_page_pill.mouse_force_pass_scroll_events = false
	_hotbar_page_pill.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_hotbar_page_pill.add_theme_stylebox_override("panel", PopuhovoTheme.make_hud_pill_style("ui_hud_pill_normal.png", 5, 3))
	_hotbar_page_pill.mouse_entered.connect(func() -> void:
		_hotbar_page_pill.self_modulate = Color(1.06, 1.03, 0.96, 1.0)
	)
	_hotbar_page_pill.mouse_exited.connect(func() -> void:
		_hotbar_page_pill.self_modulate = Color.WHITE
	)
	_hotbar_page_pill.gui_input.connect(func(ev: InputEvent) -> void:
		if _on_hotbar_scroll_input(ev, _hotbar_page_pill):
			return
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			if not _ui_locked and not _dialogue_open and not _is_travel_open():
				AudioSystem.play_ui_click()
				EventBus.journal_open_tab_requested.emit(0)
			_hotbar_page_pill.accept_event()
	)
	hotbar_hbox.add_child(_hotbar_page_pill)

	var page_col := VBoxContainer.new()
	page_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page_col.alignment = BoxContainer.ALIGNMENT_CENTER
	page_col.add_theme_constant_override("separation", 1)
	_hotbar_page_pill.add_child(page_col)

	var page_ico := TextureRect.new()
	page_ico.texture = load("%sicon_berry_pip_full.png" % PopuhovoTheme.UI_DIR)
	page_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	page_ico.custom_minimum_size = Vector2(14, 14)
	page_ico.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	page_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	page_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	page_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page_col.add_child(page_ico)

	_hotbar_page_lbl = PopuhovoTheme.make_label("1/1", 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_hotbar_page_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page_col.add_child(_hotbar_page_lbl)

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

	# 5. Compact Living Biology & Seasonal Footwear Status Row (below quest card)
	_bio_status_row = HBoxContainer.new()
	_bio_status_row.name = "BiologyStatusRow"
	_bio_status_row.visible = false
	_bio_status_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bio_status_row.position = Vector2(10, 236)
	_bio_status_row.add_theme_constant_override("separation", 5)
	add_child(_bio_status_row)

	# 6. Subtle Active Sandbox Buff Pill (below hero/biology cards)
	_sandbox_buff_pill = PanelContainer.new()
	_sandbox_buff_pill.visible = false
	_sandbox_buff_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sandbox_buff_pill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sandbox_buff_pill.position = Vector2(10, 182)
	_sandbox_buff_pill.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 6))
	add_child(_sandbox_buff_pill)

	_sandbox_buff_lbl = PopuhovoTheme.make_label("", 13, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_sandbox_buff_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sandbox_buff_pill.add_child(_sandbox_buff_lbl)
	_on_sandbox_buff_changed(FluffSystem.sandbox_buff_id, FluffSystem.sandbox_buff_timer)


func _style_hotbar_arrow(btn: Button) -> void:
	if btn == null:
		return
	btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_normal.png", 4, 4))
	btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_hover.png", 4, 4))
	btn.add_theme_stylebox_override("pressed", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_pressed.png", 4, 4))
	btn.add_theme_stylebox_override("disabled", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_normal.png", 4, 4))


func _apply_slot_hover_visual(idx: int) -> void:
	if idx < 0 or idx >= _slot_panels.size():
		return
	var has_item: bool = idx < _slot_item_ids.size() and not _slot_item_ids[idx].is_empty()
	var is_hov: bool = idx < _slot_hovered.size() and _slot_hovered[idx] and has_item
	_slot_panels[idx].self_modulate = Color(1.15, 1.10, 0.94, 1.0) if is_hov else Color.WHITE
	if idx < _slot_hover_frames.size() and _slot_hover_frames[idx] != null:
		_slot_hover_frames[idx].visible = is_hov


func _step_hotbar_page(delta: int) -> void:
	var page_count: int = FluffSystem.get_hotbar_page_count(6)
	if page_count <= 1:
		return
	_hotbar_page = posmod(_hotbar_page + delta, page_count)
	AudioSystem.play_ui_click()
	_refresh()


func _on_hotbar_scroll_input(event: InputEvent, ctrl: Control) -> bool:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_LEFT:
			if mb.pressed:
				_step_hotbar_page(-1)
			ctrl.accept_event()
			return true
		if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN or mb.button_index == MOUSE_BUTTON_WHEEL_RIGHT:
			if mb.pressed:
				_step_hotbar_page(1)
			ctrl.accept_event()
			return true
	elif event is InputEventPanGesture:
		var pan := event as InputEventPanGesture
		_hotbar_pan_accum += pan.delta.y + pan.delta.x
		if _hotbar_pan_accum >= 1.2:
			_hotbar_pan_accum = 0.0
			_step_hotbar_page(1)
		elif _hotbar_pan_accum <= -1.2:
			_hotbar_pan_accum = 0.0
			_step_hotbar_page(-1)
		ctrl.accept_event()
		return true
	return false


func _unhandled_input(event: InputEvent) -> void:
	if not visible or _ui_locked or _dialogue_open or _is_travel_open() or _is_build_open():
		return
	for i in range(6):
		if event.is_action_pressed("hotbar_%d" % (i + 1)):
			_activate_slot(i)
			get_viewport().set_input_as_handled()
			return


func _activate_slot(idx: int) -> void:
	if _ui_locked or _dialogue_open or _is_travel_open():
		return
	if idx < 0 or idx >= 6:
		return
	var page_count: int = FluffSystem.get_hotbar_page_count(6)
	_hotbar_page = clampi(_hotbar_page, 0, page_count - 1)
	var slots: Array[String] = FluffSystem.get_hotbar_slots(_hotbar_page, 6)
	var item_id: String = slots[idx] if idx < slots.size() else ""
	if item_id.is_empty():
		AudioSystem.play_ui_click()
		EventBus.journal_open_tab_requested.emit(0)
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
	for p in get_tree().get_nodes_in_group("player"):
		if p != null and p is Node2D and (p as Node2D).is_visible_in_tree():
			return p
	var main := get_tree().root.get_node_or_null("Main")
	if main != null:
		var interior := main.get_node_or_null("NestInteriorScene")
		if interior != null and interior.visible and interior.get("player") != null:
			return interior.get("player") as Node
		var shore := main.get_node_or_null("CrystalShoreScene")
		if shore != null and shore.visible and shore.get("player") != null:
			return shore.get("player") as Node
		var grotto: Node = main.get_node_or_null("SeaGrottoScene")
		if grotto != null and grotto.visible and grotto.get("player") != null:
			return grotto.get("player") as Node
		var bramble := main.get_node_or_null("BrambleThicketScene")
		if bramble != null and bramble.visible and bramble.get("player") != null:
			return bramble.get("player") as Node
		var marsh := main.get_node_or_null("MagicMarshesScene")
		if marsh != null and marsh.visible and marsh.get("player") != null:
			return marsh.get("player") as Node
		var snow := main.get_node_or_null("SnowPeaksScene")
		if snow != null and snow.visible and snow.get("player") != null:
			return snow.get("player") as Node
		var castle := main.get_node_or_null("DragonCastleScene")
		if castle != null and castle.visible and castle.get("player") != null:
			return castle.get("player") as Node
		var dungeon := main.get_node_or_null("UndergroundDungeonScene")
		if dungeon != null and dungeon.visible and dungeon.get("player") != null:
			return dungeon.get("player") as Node
		var burrows := main.get_node_or_null("EndlessBurrowsScene")
		if burrows != null and burrows.visible and burrows.get("player") != null:
			return burrows.get("player") as Node
		var village := main.get_node_or_null("PopuhovoVillage")
		if village != null and village.get("player") != null:
			return village.get("player") as Node
	return get_tree().root.find_child("PlayerPopushok", true, false)


func _trigger_toggle_sandbox() -> void:
	var p := get_parent()
	if p == null:
		return
	var toybar := p.get_node_or_null("SandboxToybarOverlay")
	if toybar != null and toybar.has_method("toggle_bar"):
		toybar.call("toggle_bar")


func _on_sandbox_buff_changed(buff_id: String, remaining_sec: float) -> void:
	if _sandbox_buff_pill == null or _sandbox_buff_lbl == null:
		return
	if buff_id.is_empty() or remaining_sec <= 0.1:
		_sandbox_buff_pill.visible = false
		return
	var sec := int(ceilf(remaining_sec))
	var txt := ""
	match buff_id:
		"speed_cookie":
			txt = "🔥 Ускорение · %dс" % sec
		"fizz_bubbles":
			txt = "🫧 Пузырьки · %dс" % sec
		"prickly_hair":
			txt = "🦔 Колючий пух · %dс" % sec
		_:
			txt = "✨ Эффект · %dс" % sec
	_sandbox_buff_lbl.text = txt
	if _quest_panel != null and _quest_panel.visible:
		_sandbox_buff_pill.position = Vector2(10.0, _quest_panel.position.y + maxf(54.0, _quest_panel.size.y) + 6.0)
	else:
		_sandbox_buff_pill.position = Vector2(10.0, 182.0)
	_sandbox_buff_pill.visible = true


func _is_travel_open() -> bool:
	var main := get_tree().root.get_node_or_null("Main")
	return main != null and main.get_node_or_null("ParallaxTravelScene") != null


func _is_build_open() -> bool:
	var p := get_parent()
	if p == null:
		return false
	var build_ov := p.get_node_or_null("BuildModeOverlay")
	return build_ov != null and build_ov.has_method("is_build_active") and bool(build_ov.call("is_build_active"))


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
	PopuhovoTheme.set_hud_pill_content(_flight_btn, "%s [F]" % DataRegistry.loc("HUD_BTN_LAND" if is_flying else "HUD_BTN_FLY"))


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
	var f_fill := PopuhovoTheme.make_hud_bar_styles("ui_hud_bar_warn.png" if is_trepuh else "ui_hud_bar_fluff.png")
	_fluff_bar.add_theme_stylebox_override("fill", f_fill["fill"])

	# Update crown + Prestige Stars (Pillar 5)
	var prestige_lvl: int = FluffSystem.crown_prestige_level
	var crown_gold_visual: bool = is_gold or prestige_lvl >= 1
	_crown_icon.texture = load("%s%s" % [PopuhovoTheme.UI_DIR, "icon_hud_crown_gold.png" if crown_gold_visual else "icon_hud_crown_grey.png"])
	if _crown_title != null:
		if prestige_lvl >= 1:
			_crown_title.text = "Корона %s ★" % FluffSystem.get_crown_roman_numeral()
			_crown_title.add_theme_color_override("font_color", Color(0.76, 0.48, 0.04, 1.0))
			_crown_title.add_theme_color_override("font_outline_color", Color(1.0, 0.94, 0.62, 0.78))
			_crown_title.add_theme_constant_override("outline_size", 1)
		else:
			_crown_title.text = DataRegistry.loc("HUD_CROWN")
			_crown_title.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
			_crown_title.add_theme_constant_override("outline_size", 0)
	_crown_label.text = "%d%% ★" % FluffSystem.crown_progress if crown_gold_visual else "%d%%" % FluffSystem.crown_progress
	_crown_label.add_theme_color_override("font_color", Color(0.64, 0.38, 0.04, 1.0) if crown_gold_visual else PopuhovoTheme.INK_DARK)
	_crown_bar.value = FluffSystem.crown_progress

	# Update 3-fruit streak pips, warning tint & hover tooltip
	var streak := clampi(FluffSystem.fruit_streak, 0, 3)
	var tip_text := "Фрукты подряд: 0 / 3 — животик спокоен. Не ешь 3 фрукта подряд!"
	if streak == 1:
		tip_text = "Фрукты подряд: 1 / 3 — можно съесть ещё один фрукт."
	elif streak == 2:
		tip_text = "Фрукты подряд: 2 / 3 — осторожно! 3-й подряд вызовет боль в животике. Сброс: чай, горох, ванночка или сон."
	elif streak >= 3:
		tip_text = "Фрукты подряд: 3 / 3 — животик болит! Выпей чаю, съешь горошек или умойся у ванночки."
	if _satiety_pill != null:
		_satiety_pill.tooltip_text = tip_text
		_satiety_pill.modulate = Color(1.12, 0.88, 0.84, 1.0) if streak >= 3 else (Color(1.06, 0.98, 0.88, 1.0) if streak == 2 else Color.WHITE)
	for i in range(3):
		_pips[i].tooltip_text = tip_text
		if i < streak:
			var fname := "icon_hud_pip_warn.png" if (i >= 2 or streak >= 3) else "icon_hud_pip_full.png"
			_pips[i].texture = load("%s%s" % [PopuhovoTheme.UI_DIR, fname])
		else:
			_pips[i].texture = load("%sicon_hud_pip_empty.png" % PopuhovoTheme.UI_DIR)

	# Populate paginated 6-slot woven quick hotbar (pinned first, then berries, dishes, crafts)
	var page_count: int = FluffSystem.get_hotbar_page_count(6)
	_hotbar_page = clampi(_hotbar_page, 0, page_count - 1)
	var multi_page: bool = page_count > 1
	if _hotbar_prev_btn != null:
		_hotbar_prev_btn.visible = true
		_hotbar_prev_btn.disabled = not multi_page
		_hotbar_prev_btn.modulate = Color.WHITE if multi_page else Color(1.0, 1.0, 1.0, 0.58)
		_hotbar_prev_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if multi_page else Control.CURSOR_ARROW
		_hotbar_prev_btn.tooltip_text = (
			"Предыдущая страница ягодок (%d/%d · колёсико мыши)" % [_hotbar_page + 1, page_count]
			if multi_page
			else "Здесь перематываются ягодки, когда их больше 6"
		)
	if _hotbar_next_btn != null:
		_hotbar_next_btn.visible = true
		_hotbar_next_btn.disabled = not multi_page
		_hotbar_next_btn.modulate = Color.WHITE if multi_page else Color(1.0, 1.0, 1.0, 0.58)
		_hotbar_next_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if multi_page else Control.CURSOR_ARROW
		_hotbar_next_btn.tooltip_text = (
			"Следующая страница ягодок (%d/%d · колёсико мыши)" % [_hotbar_page + 1, page_count]
			if multi_page
			else "Здесь перематываются ягодки, когда их больше 6"
		)
	if _hotbar_page_lbl != null:
		_hotbar_page_lbl.text = "%d/%d" % [_hotbar_page + 1, page_count]
		_hotbar_page_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK if multi_page else PopuhovoTheme.INK_MUTED)
	if _hotbar_page_pill != null:
		_hotbar_page_pill.visible = true
		_hotbar_page_pill.modulate = Color.WHITE if multi_page else Color(1.0, 1.0, 1.0, 0.82)
		_hotbar_page_pill.tooltip_text = (
			"Страница корзинки: %d из %d\nСтрелки ◀ ▶ или колёсико — листать\nКлик — открыть Корзинку [J]" % [_hotbar_page + 1, page_count]
			if multi_page
			else "Страница корзинки: 1 из 1\nКлик — открыть Корзинку [J]"
		)

	var hotbar_ids: Array[String] = FluffSystem.get_hotbar_slots(_hotbar_page, 6)
	for i in range(6):
		var item_id: String = hotbar_ids[i] if i < hotbar_ids.size() else ""
		if not item_id.is_empty():
			var count: int = int(FluffSystem.inventory.get(item_id, 0))
			var def: Dictionary = DataRegistry.get_item(item_id)
			var icon_path: String = str(def.get("icon", ""))
			var item_name: String = DataRegistry.loc(str(def.get("name_key", item_id)))
			var pin_tag: String = "★ " if FluffSystem.is_hotbar_pinned(item_id) else ""
			var cat: String = str(def.get("category", "berry"))
			var tip_parts: Array[String] = []
			if int(def.get("hunger", 0)) > 0:
				tip_parts.append("+%d%% сыт." % int(def.get("hunger", 0)))
			if int(def.get("energy", 0)) > 0:
				tip_parts.append("+%d%% энерг." % int(def.get("energy", 0)))
			if int(def.get("fluff_delta", 0)) != 0:
				tip_parts.append("%+d%% пуш." % int(def.get("fluff_delta", 0)))
			var eff_s: String = (" (%s)" % ", ".join(tip_parts)) if not tip_parts.is_empty() else ""
			var action_hint: String = (
				"ЛКМ или [%d] — съесть" % (i + 1)
				if (cat == "berry" or cat == "dish")
				else "ЛКМ или [%d] — съесть / использовать" % (i + 1)
			)
			_slot_item_ids[i] = item_id
			_slot_icons[i].texture = load(icon_path) if ResourceLoader.exists(icon_path) else null
			_slot_icons[i].visible = true
			_slot_counts[i].text = "×%d" % count
			_slot_panels[i].add_theme_stylebox_override("panel", PopuhovoTheme.make_slot_style(true))
			_slot_panels[i].tooltip_text = "%s%s (×%d)%s\n%s\nСтрелки ◀ ▶ или колёсико — листать" % [
				pin_tag, item_name, count, eff_s, action_hint
			]
		else:
			_slot_item_ids[i] = ""
			_slot_icons[i].texture = null
			_slot_icons[i].visible = false
			_slot_counts[i].text = ""
			_slot_panels[i].add_theme_stylebox_override("panel", PopuhovoTheme.make_slot_style(false))
			_slot_panels[i].tooltip_text = "Пустой слот · Клик — открыть Корзинку [J]"
		_apply_slot_hover_visual(i)

	_on_needs_changed(int(round(FluffSystem.hunger)), int(round(FluffSystem.groom)), int(round(FluffSystem.cleanliness)), int(round(FluffSystem.energy)))
	_on_well_rested_changed(FluffSystem.is_well_rested(), FluffSystem.well_rested_timer)
	_refresh_story_objective()
	_refresh_biology_statuses()


func _on_needs_changed(h: int, g: int, c: int, e: int) -> void:
	var entries := [
		["hunger", _hunger_lbl, _hunger_bar, h, "ui_hud_bar_crown.png", "Сытость: %d%% — кушай ягодки (1–6), пироги или чай"],
		["groom", _groom_lbl, _groom_bar, g, "ui_hud_bar_fluff.png", "Подпушённость: %d%% — жми [R] или кнопку «Пух», чтобы распушиться"],
		["clean", _clean_lbl, _clean_bar, c, "ui_hud_bar_fluff.png", "Чистота: %d%% — искупайся в ванночке, источнике или Салоне"],
		["energy", _energy_lbl, _energy_bar, e, "ui_hud_bar_crown.png", "Энергия и сон: %d%% — отдохни в гнёздышке или на мягком мху [Z] (не в колючках!)"],
	]
	for entry in entries:
		var key := str(entry[0])
		var lbl := entry[1] as Label
		var bar := entry[2] as ProgressBar
		var val := int(entry[3])
		var low := val < FluffSystem.NEED_LOW_THRESHOLD
		var tip := str(entry[5]) % val
		var badge := _need_badges.get(key) as PanelContainer
		if badge != null:
			badge.tooltip_text = tip
			badge.modulate = Color(1.06, 0.90, 0.86, 1.0) if low else Color.WHITE
		if lbl != null:
			lbl.add_theme_color_override("font_color", PopuhovoTheme.WARN_TEXT if low else PopuhovoTheme.INK_DARK)
			lbl.tooltip_text = tip
		if bar != null:
			bar.value = val
			bar.tooltip_text = tip
			var fill_file := "ui_hud_bar_warn.png" if low else str(entry[4])
			bar.add_theme_stylebox_override("fill", PopuhovoTheme.make_hud_bar_styles(fill_file)["fill"])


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
	_quest_panel.size.x = 392.0
	call_deferred("_sync_quest_pill_pos")


func _on_top_hud_resized() -> void:
	_sync_quest_pill_pos()
	_sync_toast_pos()


func _sync_quest_pill_pos() -> void:
	if _hero_wrap == null or _quest_panel == null:
		return
	var wrap_w := maxf(_hero_wrap.size.x, _hero_wrap.get_combined_minimum_size().x)
	var wrap_h := maxf(_hero_wrap.size.y, _hero_wrap.get_combined_minimum_size().y)
	var bottom_y := _hero_wrap.position.y + wrap_h
	_quest_panel.position = Vector2(_hero_wrap.position.x, roundf(bottom_y + 6.0))
	_quest_panel.custom_minimum_size = Vector2(wrap_w, 0.0)
	_quest_panel.size.x = wrap_w
	var next_y: float = _quest_panel.position.y + maxf(54.0, _quest_panel.size.y) + 6.0
	if _bio_status_row != null and _bio_status_row.visible:
		_bio_status_row.position = Vector2(_hero_wrap.position.x, roundf(next_y))
		next_y += maxf(28.0, _bio_status_row.get_combined_minimum_size().y) + 5.0
	if _sandbox_buff_pill != null and _sandbox_buff_pill.visible:
		_sandbox_buff_pill.position = Vector2(_hero_wrap.position.x, roundf(next_y))


func _load_bio_icon(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if _bio_tex_cache.has(path):
		return _bio_tex_cache[path] as Texture2D
	if ResourceLoader.exists(path):
		var t: Texture2D = load(path) as Texture2D
		if t != null:
			_bio_tex_cache[path] = t
			return t
	var abs_p: String = ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_p):
		var img := Image.new()
		if img.load(abs_p) == OK and not img.is_empty():
			var itex := ImageTexture.create_from_image(img)
			_bio_tex_cache[path] = itex
			return itex
	return null


func _refresh_biology_statuses() -> void:
	if _bio_status_row == null:
		return
	for ch in _bio_status_row.get_children():
		ch.queue_free()
	if not FluffSystem.has_method("get_active_biology_statuses"):
		_bio_status_row.visible = false
		return
	var raw_list: Variant = FluffSystem.call("get_active_biology_statuses")
	var statuses: Array = raw_list as Array if typeof(raw_list) == TYPE_ARRAY else []
	if statuses.is_empty():
		_bio_status_row.visible = false
		_sync_quest_pill_pos()
		return
	for entry_v: Variant in statuses:
		if not (entry_v is Dictionary):
			continue
		var st := entry_v as Dictionary
		var st_id: String = str(st.get("id", ""))
		var label_txt: String = str(st.get("label", ""))
		var hint_txt: String = str(st.get("hint", label_txt))
		var icon_path: String = str(st.get("icon_path", ""))
		var is_pos: bool = bool(st.get("is_positive", true))
		var rem_sec: float = float(st.get("remaining_sec", 0.0))

		var pill := PanelContainer.new()
		pill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		pill.mouse_filter = Control.MOUSE_FILTER_PASS
		pill.tooltip_text = hint_txt
		var sb := StyleBoxFlat.new()
		if not is_pos:
			sb.bg_color = Color("#4d1e24", 0.92) if st_id == "bellyache" else Color("#362b42", 0.92)
			sb.border_color = Color("#eb8888", 0.92) if st_id == "bellyache" else Color("#b6a2d8", 0.92)
		elif st_id == "winter_fluff":
			sb.bg_color = Color("#1d354c", 0.90)
			sb.border_color = Color("#88d8f6", 0.88)
		else:
			sb.bg_color = Color("#2e2012", 0.90)
			sb.border_color = Color("#d8ac5a", 0.88)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(6)
		sb.content_margin_left = 6
		sb.content_margin_right = 8
		sb.content_margin_top = 3
		sb.content_margin_bottom = 3
		pill.add_theme_stylebox_override("panel", sb)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 5)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pill.add_child(row)

		var tex: Texture2D = _load_bio_icon(icon_path)
		if tex != null:
			var ico := TextureRect.new()
			ico.texture = tex
			ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			ico.custom_minimum_size = Vector2(18, 18)
			ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(ico)

		var disp_txt: String = "%s (%dс)" % [label_txt, int(ceil(rem_sec))] if (not is_pos and rem_sec > 0.5) else label_txt
		var txt_col: Color = Color("#ffd0d0") if (not is_pos and st_id == "bellyache") else (Color("#e4d6ff") if not is_pos else (Color("#cdefff") if st_id == "winter_fluff" else PopuhovoTheme.GOLD_ACCENT))
		var lbl := PopuhovoTheme.make_label(disp_txt, 11, txt_col, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.03, 0.01, 0.90))
		lbl.add_theme_constant_override("outline_size", 1)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(lbl)

		_bio_status_row.add_child(pill)

	_bio_status_row.visible = _bio_status_row.get_child_count() > 0
	_sync_quest_pill_pos()


func _on_well_rested_changed(is_active: bool, remaining_sec: float) -> void:
	if _rested_wrap == null or _rested_label == null:
		return
	if not is_active or remaining_sec <= 0.0:
		_rested_wrap.visible = false
		return
	var sec := int(ceil(remaining_sec))
	var mins := sec / 60
	var rem := sec % 60
	_rested_label.text = "%d:%02d" % [mins, rem]
	_rested_wrap.visible = true


func _clean_hud_text(raw: String) -> String:
	var s := raw.strip_edges()
	var sp := s.find(" ")
	if sp > 0 and sp <= 4:
		var prefix := s.substr(0, sp)
		var has_letter := false
		for i in range(prefix.length()):
			var code := prefix.unicode_at(i)
			if (code >= 65 and code <= 90) or (code >= 97 and code <= 122) or (code >= 1040 and code <= 1105):
				has_letter = true
				break
		if not has_letter:
			return s.substr(sp + 1).strip_edges()
	return s


func _on_time_updated(hour_48: float, phase: String, is_night: bool) -> void:
	var hh := int(floor(hour_48))
	var mm := int(floor((hour_48 - hh) * 60.0))
	var tag := DataRegistry.loc("HUD_NIGHT") if is_night else DataRegistry.loc("HUD_DAY")
	if phase == "morning":
		tag = DataRegistry.loc("HUD_MORNING")
	elif phase == "evening":
		tag = DataRegistry.loc("HUD_EVENING")
	if _time_label != null:
		_time_label.text = "%s · %02d:%02d" % [tag, hh, mm]

	var ico_name := "icon_day.png"
	var sky_name := "ui_sky_day.png"
	if phase == "night":
		ico_name = "icon_night.png"
		sky_name = "ui_sky_night.png"
	elif phase == "morning":
		ico_name = "icon_morning.png"
		sky_name = "ui_sky_morning.png"
	elif phase == "evening":
		ico_name = "icon_evening.png"
		sky_name = "ui_sky_evening.png"
	if _phase_icon != null:
		_phase_icon.texture = load("%s%s" % [PopuhovoTheme.UI_DIR, ico_name])
	if _sky_disc != null:
		var sky_tex := load("%s%s" % [PopuhovoTheme.UI_DIR, sky_name]) as Texture2D
		if _sky_disc.texture != sky_tex:
			_sky_disc.texture = sky_tex
	if _sky_dial_overlay != null:
		_sky_dial_overlay.call("set_hour_48", hour_48)
	_last_night = is_night


func _sync_audio_icon() -> void:
	_last_muted = AudioSystem.muted
	if _sound_btn != null:
		_sound_btn.icon = load("%s%s" % [PopuhovoTheme.UI_DIR, "icon_sound_off.png" if AudioSystem.muted else "icon_sound_on.png"])


func _sync_weather_btn() -> void:
	if _weather_btn != null:
		var wid := TimeSystem.weather_id
		var w_ico := "%sicon_weather_%s.png" % [PopuhovoTheme.UI_DIR, wid]
		PopuhovoTheme.set_hud_pill_content(
			_weather_btn,
			_clean_hud_text(DataRegistry.loc("WEATHER_" + wid.to_upper())),
			w_ico if ResourceLoader.exists(w_ico) else ""
		)


func _sync_season_btn() -> void:
	if _season_btn == null:
		return
	var sid: String = TimeSystem.season_id
	var title: String = TimeSystem.get_season_title(sid)
	var tex_var: Variant = SEASON_ICONS.get(sid, SEASON_ICONS["summer"])
	var tex: Texture2D = tex_var as Texture2D
	if _season_btn.has_meta("pill_label"):
		var lbl_var: Variant = _season_btn.get_meta("pill_label")
		if lbl_var is Label:
			var lbl := lbl_var as Label
			lbl.text = title
			lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if _season_btn.has_meta("pill_icon"):
		var ico_var: Variant = _season_btn.get_meta("pill_icon")
		if ico_var is TextureRect:
			var ico := ico_var as TextureRect
			ico.texture = tex
			ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			ico.visible = tex != null
	_season_btn.tooltip_text = "Сезон: %s (нажми, чтобы сменить)" % title


func _season_toast_text(sid: String) -> String:
	match sid:
		"spring":
			return "Сезон: Весна — над Попухово поплыли нежные лепестки!"
		"summer":
			return "Сезон: Лето — в воздухе закружилась тёплая золотая пыльца!"
		"autumn":
			return "Сезон: Осень — закружились золотые и алые листья!"
		"winter":
			return "Сезон: Зима — посыпались мягкие хрустальные снежинки!"
	return "Сезон: %s" % TimeSystem.get_season_title(sid)


func _sync_calendar_btn() -> void:
	if _calendar_btn == null:
		return
	var sid: String = TimeSystem.season_id
	var day_num: int = TimeSystem.day_of_season
	var date_short: String = "%s, Д.%d" % [TimeSystem.get_season_title(sid), day_num]
	var active_fest: Dictionary = FluffSystem.get_active_festival_def()
	var today_bdays: Array[Dictionary] = FluffSystem.get_today_birthdays()
	var text: String = ""
	var tip: String = ""
	var mode: String = "normal"

	if not active_fest.is_empty():
		mode = "festival"
		var fest_short: String = str(active_fest.get("short_title", active_fest.get("title", "Праздник")))
		var fest_full: String = str(active_fest.get("title", fest_short))
		text = "★ %s · Сегодня: %s! [K]" % [date_short, fest_short]
		tip = "%s (Год %d)\nСегодня праздник: %s!\nНажми, чтобы открыть Календарь [K]" % [
			TimeSystem.get_date_label(),
			TimeSystem.year,
			fest_full,
		]
	elif not today_bdays.is_empty():
		mode = "birthday"
		if FluffSystem.is_player_birthday_today():
			text = "★ %s · Твой День Рождения! [K]" % date_short
			tip = "%s (Год %d)\nТвой День Королевского Пушения!\nЗагляни на площадь и в Календарь [K]" % [
				TimeSystem.get_date_label(),
				TimeSystem.year,
			]
		else:
			var b_names: Array[String] = []
			for bd: Dictionary in today_bdays:
				var bsid: String = str(bd.get("species_id", ""))
				var pdef: Dictionary = DataRegistry.get_popushok(bsid)
				var bname: String = DataRegistry.loc(str(pdef.get("name_key", bsid)))
				b_names.append(bname)
			var display_bname: String = b_names[0] if b_names.size() == 1 else "%s (+%d)" % [b_names[0], b_names.size() - 1]
			text = "♥ %s · День рождения: %s! [K]" % [date_short, display_bname]
			tip = "%s (Год %d)\nСегодня День рождения: %s!\nПодарок принесёт ×2 ♥ · Открыть Календарь [K]" % [
				TimeSystem.get_date_label(),
				TimeSystem.year,
				", ".join(b_names),
			]
	else:
		mode = "normal"
		var hl: Dictionary = DataRegistry.get_next_calendar_highlight(sid, day_num)
		if not hl.is_empty():
			var hl_kind: String = str(hl.get("kind", ""))
			var hl_days: int = int(hl.get("days_away", 1))
			var hl_data_var: Variant = hl.get("data", {})
			var hl_data: Dictionary = hl_data_var as Dictionary if hl_data_var is Dictionary else {}
			var hl_season: String = str(hl_data.get("season", sid))
			var hl_day: int = int(hl_data.get("day", 1))
			var hl_name: String = ""
			var hl_full: String = ""
			if hl_kind == "festival":
				hl_name = str(hl_data.get("short_title", hl_data.get("title", "Праздник")))
				hl_full = str(hl_data.get("title", hl_name))
			else:
				if bool(hl_data.get("is_player_birthday", false)):
					hl_name = "Твой ДР"
					hl_full = str(hl_data.get("title", "Твой День Рождения"))
				else:
					var bd_title: String = str(hl_data.get("title", ""))
					hl_full = bd_title
					if bd_title.begins_with("День рождения "):
						hl_name = "ДР " + bd_title.substr("День рождения ".length())
					else:
						var bsid2: String = str(hl_data.get("species_id", ""))
						var pdef2: Dictionary = DataRegistry.get_popushok(bsid2)
						hl_name = "ДР: %s" % DataRegistry.loc(str(pdef2.get("name_key", bsid2)))
			if hl_season == sid:
				text = "%s · Скоро: %s (Д.%d) [K]" % [date_short, hl_name, hl_day]
			else:
				text = "%s · Скоро: %s (%s, Д.%d) [K]" % [date_short, hl_name, TimeSystem.get_season_title(hl_season), hl_day]
			tip = "%s (Год %d)\nБлижайшее событие: %s — %s, день %d (через %d дн.)\nНажми, чтобы открыть Календарь [K]" % [
				TimeSystem.get_date_label(),
				TimeSystem.year,
				hl_full,
				TimeSystem.get_season_title(hl_season),
				hl_day,
				hl_days,
			]
		else:
			text = "%s · Календарь Попухово [K]" % date_short
			tip = "%s (Год %d)\nНажми, чтобы открыть Календарь [K]" % [TimeSystem.get_date_label(), TimeSystem.year]

	PopuhovoTheme.set_hud_pill_content(_calendar_btn, text)
	_calendar_btn.tooltip_text = tip
	_apply_calendar_pill_theme(mode)


func _apply_calendar_pill_theme(mode: String) -> void:
	if _calendar_btn == null:
		return
	var sb_n: StyleBoxTexture = PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_normal.png", 0, 0)
	var sb_h: StyleBoxTexture = PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_hover.png", 0, 0)
	var sb_p: StyleBoxTexture = PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_pressed.png", 0, 0)
	var lbl_col: Color = PopuhovoTheme.CREAM_LIGHT
	var out_col: Color = Color(0.12, 0.05, 0.02, 0.90)
	var out_sz: int = 1

	if mode == "festival":
		sb_n.modulate_color = Color(1.30, 1.04, 0.56, 1.0)
		sb_h.modulate_color = Color(1.40, 1.12, 0.64, 1.0)
		sb_p.modulate_color = Color(1.16, 0.92, 0.48, 1.0)
		lbl_col = Color(1.0, 0.94, 0.64, 1.0)
		out_col = Color(0.16, 0.07, 0.01, 0.96)
		out_sz = 2
	elif mode == "birthday":
		sb_n.modulate_color = Color(1.32, 0.78, 0.90, 1.0)
		sb_h.modulate_color = Color(1.42, 0.86, 0.98, 1.0)
		sb_p.modulate_color = Color(1.18, 0.68, 0.80, 1.0)
		lbl_col = Color(1.0, 0.93, 0.72, 1.0)
		out_col = Color(0.24, 0.04, 0.10, 0.96)
		out_sz = 2

	_calendar_btn.add_theme_stylebox_override("normal", sb_n)
	_calendar_btn.add_theme_stylebox_override("hover", sb_h)
	_calendar_btn.add_theme_stylebox_override("pressed", sb_p)
	_calendar_btn.add_theme_stylebox_override("disabled", sb_n)
	if _calendar_btn.has_meta("pill_label"):
		var cal_lbl_var: Variant = _calendar_btn.get_meta("pill_label")
		if cal_lbl_var is Label:
			var cal_lbl := cal_lbl_var as Label
			cal_lbl.add_theme_color_override("font_color", lbl_col)
			cal_lbl.add_theme_color_override("font_outline_color", out_col)
			cal_lbl.add_theme_constant_override("outline_size", out_sz)


func _sync_mail_btn() -> void:
	if _mail_btn != null:
		PopuhovoTheme.set_hud_pill_content(
			_mail_btn,
			_clean_hud_text(DataRegistry.loc("JOURNAL_BTN_POSTBOX")),
			"%sicon_hud_mail.png" % PopuhovoTheme.UI_DIR
		)
		var unread := FluffSystem.get_unread_letter_count()
		if _mail_badge_wrap != null:
			_mail_badge_wrap.visible = unread > 0
		if _mail_badge_label != null and unread > 0:
			_mail_badge_label.text = "9+" if unread > 9 else str(unread)
		_mail_btn.tooltip_text = (
			"Открытки Гнездо-почты (новых: %d)" % unread
			if unread > 0
			else "Открытки Гнездо-почты"
		)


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
	if text.is_empty() or _is_travel_open():
		return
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
	var hero_w := maxf(_hero_wrap.size.x, _hero_wrap.get_combined_minimum_size().x) if _hero_wrap != null else 392.0
	var left_bound := (_hero_wrap.position.x + hero_w + 14.0) if _hero_wrap != null else 416.0

	var clock_w := maxf(_clock_card.size.x, _clock_card.get_combined_minimum_size().x) if _clock_card != null else 462.0
	var clock_h := maxf(_clock_card.size.y, _clock_card.get_combined_minimum_size().y) if _clock_card != null else 186.0
	var clock_left := minf(_clock_card.position.x, vp_w - 10.0 - clock_w) if _clock_card != null else (vp_w - 472.0)
	var clock_bottom := (_clock_card.position.y + clock_h) if _clock_card != null else 194.0
	var right_bound := clock_left - 14.0
	var gap := right_bound - left_bound

	var style := _toast_panel.get_theme_stylebox("panel")
	var pad_x := (style.content_margin_left + style.content_margin_right) if style != null else 36.0
	var font := _toast_label.get_theme_font("font")
	var fsize := _toast_label.get_theme_font_size("font_size")
	var text_w := font.get_string_size(_toast_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x if font != null else float(_toast_label.text.length() * 9)
	var natural_w := ceilf(text_w + pad_x + 14.0)

	var q_right := (_quest_panel.position.x + maxf(_quest_panel.size.x, 392.0)) if (_quest_panel != null and _quest_panel.visible) else 0.0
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
	var building := _is_build_open()
	if _bottom_bar != null:
		_bottom_bar.visible = (not _dialogue_open) and (not traveling) and (not building)
	if (traveling or building) and _prompt_panel != null:
		_prompt_panel.visible = false
	if traveling and _toast_panel != null and _toast_panel.visible:
		_toast_panel.visible = false
		_toast_timer = 0.0
	var active_p := _get_active_player()
	if active_p != null:
		var flying_state := 1 if bool(active_p.get("is_flying")) else 0
		if flying_state != _last_flying:
			_sync_flight_button(flying_state == 1)
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			_toast_panel.visible = false
	if _gazette_dot != null and _gazette_dot.visible:
		_gazette_pulse_t += delta
		var p_s: float = 0.88 + 0.20 * (0.5 + 0.5 * sin(_gazette_pulse_t * 3.6))
		_gazette_dot.scale = Vector2(p_s, p_s)
		_gazette_dot.modulate.a = 0.78 + 0.22 * (0.5 + 0.5 * sin(_gazette_pulse_t * 3.6))
	if FluffSystem.bellyache_timer > 0.0 or FluffSystem.fluff_stress_timer > 0.0:
		_bio_tick_accum += delta
		if _bio_tick_accum >= 1.0:
			_bio_tick_accum = 0.0
			_refresh_biology_statuses()
	else:
		_bio_tick_accum = 0.0


func _set_dock_icon_size(btn: Button, px: int) -> void:
	if btn != null and btn.has_meta("pill_icon"):
		var ico := btn.get_meta("pill_icon") as TextureRect
		if ico != null:
			ico.custom_minimum_size = Vector2(px, px)


func _on_hud_fluffiness_changed(_v: int, _t: bool) -> void:
	_refresh()


func _on_hud_item_collected(_i: String, _a: int) -> void:
	_refresh()
	if _portrait != null:
		_portrait.trigger_react(0.55)


func _on_hud_item_eaten(_i: String) -> void:
	_refresh()
	if _portrait != null:
		_portrait.trigger_react(0.65)


func _on_hud_item_crafted(_r: String, _i: String, _a: int, _f: bool) -> void:
	_refresh()


func _on_hud_popushok_puffed(_o: Vector2, _s: String) -> void:
	if _portrait != null:
		_portrait.trigger_react(0.65)


func _on_hud_trepuh_washed(_id: String) -> void:
	if _portrait != null:
		_portrait.trigger_react(0.85)


func _on_hud_weather_changed(_w: String) -> void:
	_sync_weather_btn()
	_refresh_biology_statuses()


func _on_hud_season_changed(_s: String) -> void:
	_sync_season_btn()
	_sync_calendar_btn()
	_sync_mail_btn()
	_refresh_biology_statuses()


func _on_hud_day_changed(_d: int, _s: String, _t: int, _y: int) -> void:
	_sync_season_btn()
	_sync_calendar_btn()
	_sync_mail_btn()
	_sync_gazette_and_buttons()


func _on_hud_calendar_event_changed(_e: String) -> void:
	_sync_calendar_btn()
	_sync_mail_btn()
	_sync_gazette_and_buttons()


func _on_hud_birthday_celebrated(_sp: String, _is_player: bool) -> void:
	_sync_calendar_btn()
	_sync_mail_btn()


func _on_hud_mailbox_requested() -> void:
	_sync_mail_btn()


func _on_hud_ui_modal_changed(is_blocking: bool) -> void:
	_ui_locked = is_blocking
	if is_blocking:
		for i in range(_slot_hovered.size()):
			_slot_hovered[i] = false
			_apply_slot_hover_visual(i)
	_sync_mail_btn()
	_sync_gazette_and_buttons()


func _on_hud_game_reset() -> void:
	_hotbar_page = 0
	_refresh()
	_sync_weather_btn()
	_sync_season_btn()
	_sync_calendar_btn()
	_sync_mail_btn()
	_sync_gazette_and_buttons()


func _on_hud_festival_changed(_a: bool) -> void:
	_sync_calendar_btn()
	_sync_mail_btn()


func _on_hud_crown_changed(_p: int, _g: bool) -> void:
	_refresh()
	_sync_mail_btn()


func _on_hud_flight_unlocked() -> void:
	_sync_flight_button(true)


func _on_hud_flight_mode_changed(is_flying: bool) -> void:
	_sync_flight_button(is_flying)


func _on_hud_story_stage_changed(_s: int, _b: int) -> void:
	_refresh_story_objective()


func _on_hud_story_arc_changed(_a: int, _c: int) -> void:
	_refresh_story_objective()


func _on_hud_trepuh_collapse() -> void:
	if _portrait != null:
		_portrait.trigger_react(1.0)


func _on_hud_rainbow_buttons_changed(_amount: int) -> void:
	_sync_gazette_and_buttons()


func _on_hud_nest_guest_hosted(_species_id: String) -> void:
	_sync_gazette_and_buttons()


func _on_endless_hud_changed() -> void:
	_sync_gazette_and_buttons()


func _on_crown_prestige_up(_prestige_level: int) -> void:
	_refresh()


func _on_journal_btn_pressed() -> void:
	EventBus.journal_toggle_requested.emit()


func _on_mail_btn_pressed() -> void:
	EventBus.mailbox_requested.emit()


func _on_album_btn_pressed() -> void:
	EventBus.album_requested.emit()


func _on_photo_btn_pressed() -> void:
	EventBus.photo_mode_requested.emit()


func _on_calendar_btn_pressed() -> void:
	EventBus.calendar_requested.emit(0)


func _on_gazette_btn_pressed() -> void:
	EventBus.endless_hub_requested.emit(0)


func _on_lore_btn_pressed() -> void:
	EventBus.lore_hub_requested.emit(0)


func _has_gazette_attention() -> bool:
	for ord: Dictionary in FluffSystem.daily_orders:
		if not bool(ord.get("completed", false)):
			return true
	var baby: Dictionary = FluffSystem.active_baby
	if not baby.is_empty():
		var today: int = TimeSystem.total_days
		if int(baby.get("fed_day", -1)) != today or int(baby.get("fluffed_day", -1)) != today or int(baby.get("played_day", -1)) != today:
			return true
	return false


func _sync_gazette_and_buttons() -> void:
	var rb_count: int = FluffSystem.rainbow_buttons
	if _buttons_pill != null:
		PopuhovoTheme.set_hud_pill_content(_buttons_pill, str(rb_count))
		_buttons_pill.tooltip_text = "Радужные пуговки: %d · Открыть Вестник Попухово [N]" % rb_count
	if _gazette_dot != null:
		var needs_att: bool = _has_gazette_attention()
		_gazette_dot.visible = needs_att
		if not needs_att:
			_gazette_dot.scale = Vector2.ONE
			_gazette_dot.modulate = Color.WHITE
	if _gazette_btn != null:
		var att_note: String = "\n★ Есть невыполненные поручения или малыш ждёт заботы!" if (_gazette_dot != null and _gazette_dot.visible) else ""
		_gazette_btn.tooltip_text = "Вестник Попухово, поручения дня, Детский сад и Летопись [N]%s" % att_note


class SkyClockDialOverlay:
	extends Control

	var _hour_48: float = 12.0

	func set_hour_48(h: float) -> void:
		if absf(h - _hour_48) > 0.02:
			_hour_48 = h
			queue_redraw()

	func _draw() -> void:
		var c := size * 0.5
		# 24:00 (high noon of 48h cycle) points straight UP toward the sun crest; 00:00 points DOWN.
		var ang := (_hour_48 / 48.0) * TAU + PI * 0.5
		var dir := Vector2(cos(ang), sin(ang))
		var tail := c - dir * 4.0
		var tip := c + dir * 20.0
		draw_line(tail, tip, Color(0.14, 0.06, 0.02, 0.90), 3.0, false)
		draw_line(tail, tip, Color(1.0, 0.87, 0.44, 0.96), 1.4, false)
		draw_circle(c, 3.6, Color(0.14, 0.06, 0.02, 0.95))
		draw_circle(c, 2.4, Color(0.96, 0.78, 0.34, 1.0))
		draw_circle(c + Vector2(-0.5, -0.5), 1.1, Color(0.86, 0.20, 0.18, 1.0))
