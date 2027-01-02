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
var _fluff_bar: RoyalVitalGauge
var _crown_icon: TextureRect
var _crown_title: Label
var _crown_label: Label
var _crown_bar: RoyalVitalGauge
var _satiety_label: Label
var _satiety_pill: PanelContainer
var _pips: Array[TextureRect] = []
var _rested_wrap: HBoxContainer
var _rested_label: Label
var _needs_row: HBoxContainer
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
var _journal_btn: Button
var _mail_wrap: Control
var _mail_btn: Button
var _mail_badge_wrap: Control
var _mail_badge_label: Label
var _gazette_wrap: Control
var _gazette_btn: Button
var _gazette_dot: Panel
var _gazette_pulse_t: float = 0.0
var _album_btn: Button
var _photo_btn: Button
var _culinary_btn: Button
var _don_btn: Button
var _mischief_btn: Button
var _lilac_btn: Button
var _rose_btn: Button
var _drawer_row_core: HBoxContainer
var _drawer_row_mw7: HBoxContainer
var _drawer_row_mw8: HBoxContainer
var _drawer_row_mw9: HBoxContainer
var _drawer_row_games: HBoxContainer
var _buttons_pill: Button
var _calendar_btn: Button
var _lore_btn: Button
var _music_btn: Button
var _games_hub_btn: Button
var _catch_trepuh_btn: Button
var _fair_btn: Button
var _upgrades_btn: Button
var _museum_btn: Button
var _flock_btn: Button
var _menu_wrap: Control
var _menu_toggle_btn: Button
var _menu_toggle_dot: Panel
var _menu_drawer: PanelContainer
var _menu_drawer_open: bool = false
var _menu_drawer_tween: Tween
var _controls_help_btn: Button
var _controls_help_panel: PanelContainer
var _controls_help_body: Label

var _prompt_panel: PanelContainer
var _prompt_key_badge: PanelContainer
var _prompt_key_label: Label
var _prompt_label: Label
var _slot_hover_pill: PanelContainer
var _slot_hover_label: Label
var _combo_pill: PanelContainer
var _combo_label: Label
var _combo_pulse_t: float = 0.0
var _bottom_bar: PanelContainer
var _puff_btn: Button
var _groom_btn: Button
var _nap_btn: Button
var _flight_btn: Button
var _sandbox_btn: Button
var _crest_divider: Control
var _hotbar_hbox: HBoxContainer
var _stage0_hint_lbl: Label
var _sandbox_buff_pill: PanelContainer
var _sandbox_buff_lbl: Label
var _bio_status_row: HBoxContainer
var _bio_tex_cache: Dictionary = {}
var _bio_tick_accum: float = 0.0
var _slot_panels: Array[PanelContainer] = []
var _slot_icons: Array[TextureRect] = []
var _slot_counts: Array[Label] = []
var _slot_count_bgs: Array[PanelContainer] = []
var _slot_pin_stars: Array[Label] = []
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
var _last_sandbox_open: int = -1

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
	EventBus.fluff_combo_changed.connect(set_fluff_combo_banner)
	EventBus.companion_flock_changed.connect(_on_hud_flock_changed)
	EventBus.village_upgrade_changed.connect(_on_hud_village_upgrade_changed)
	EventBus.museum_updated.connect(_sync_mw7_quick_bar)
	EventBus.story_stage_changed.connect(_on_hud_story_stage_changed)
	EventBus.story_arc_changed.connect(_on_hud_story_arc_changed)
	EventBus.onboarding_progression_changed.connect(_sync_onboarding_hud)
	EventBus.villager_met.connect(_on_hud_villager_met)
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
	_sync_onboarding_hud()
	call_deferred("_sync_onboarding_hud")


func _build_ui() -> void:
	# 1. Top-Left Royal Hero Portrait Medallion, Carved Vital Plaque & 4-Need Dock
	_hero_wrap = Control.new()
	_hero_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hero_wrap.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_hero_wrap.position = Vector2(10, 6)
	_hero_wrap.custom_minimum_size = Vector2(392, 170)
	_hero_wrap.size = Vector2(392, 170)
	add_child(_hero_wrap)

	# 1a. Right-extending Sculpted Royal Walnut & Antique-Brass Vital Plaque (tucked seamlessly behind left Hero Medallion)
	_hero_card = PanelContainer.new()
	_hero_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_hero_card.position = Vector2(70, 9)
	_hero_card.custom_minimum_size = Vector2(322, 114)
	_hero_card.size = Vector2(322, 114)
	var card_style := StyleBoxTexture.new()
	card_style.texture = load("%sui_vital_plaque.png" % PopuhovoTheme.UI_DIR)
	card_style.content_margin_left = 72
	card_style.content_margin_right = 24
	card_style.content_margin_top = 17
	card_style.content_margin_bottom = 17
	_hero_card.add_theme_stylebox_override("panel", card_style)
	_hero_wrap.add_child(_hero_card)

	var bars_col := VBoxContainer.new()
	bars_col.add_theme_constant_override("separation", 6)
	bars_col.alignment = BoxContainer.ALIGNMENT_CENTER
	_hero_card.add_child(bars_col)

	var pct_pill_sb := StyleBoxFlat.new()
	pct_pill_sb.bg_color = Color(0.14, 0.07, 0.03, 0.92)
	pct_pill_sb.border_color = Color(0.84, 0.65, 0.30, 0.90)
	pct_pill_sb.set_border_width_all(1)
	pct_pill_sb.set_corner_radius_all(4)
	pct_pill_sb.content_margin_left = 6
	pct_pill_sb.content_margin_right = 6
	pct_pill_sb.content_margin_top = 0
	pct_pill_sb.content_margin_bottom = 0

	# Fluffiness chamber
	var fluff_group := VBoxContainer.new()
	fluff_group.add_theme_constant_override("separation", 2)
	bars_col.add_child(fluff_group)

	var fluff_head := HBoxContainer.new()
	fluff_head.add_theme_constant_override("separation", 5)
	fluff_head.alignment = BoxContainer.ALIGNMENT_CENTER
	fluff_group.add_child(fluff_head)

	var f_ico := TextureRect.new()
	f_ico.texture = load("%sicon_vital_fluff.png" % PopuhovoTheme.UI_DIR)
	f_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	f_ico.custom_minimum_size = Vector2(20, 20)
	f_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	f_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fluff_head.add_child(f_ico)

	_fluff_title = PopuhovoTheme.make_label(DataRegistry.loc("HUD_FLUFF"), 13, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_LEFT, true)
	_fluff_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fluff_title.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.96))
	_fluff_title.add_theme_constant_override("outline_size", 2)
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

	_rested_label = PopuhovoTheme.make_label("", 11, Color(1.0, 0.88, 0.50, 1.0), HORIZONTAL_ALIGNMENT_RIGHT, true)
	_rested_label.add_theme_color_override("font_outline_color", Color(0.12, 0.05, 0.02, 0.95))
	_rested_label.add_theme_constant_override("outline_size", 2)
	_rested_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rested_wrap.add_child(_rested_label)

	var fluff_val_pill := PanelContainer.new()
	fluff_val_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fluff_val_pill.add_theme_stylebox_override("panel", pct_pill_sb)
	fluff_head.add_child(fluff_val_pill)

	_fluff_label = PopuhovoTheme.make_label("85%", 12, Color(1.0, 0.86, 0.90, 1.0), HORIZONTAL_ALIGNMENT_RIGHT, true)
	_fluff_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fluff_val_pill.add_child(_fluff_label)

	_fluff_bar = RoyalVitalGauge.new()
	_fluff_bar.custom_minimum_size = Vector2(226, 18)
	_fluff_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fluff_bar.set_mode("fluff")
	_fluff_bar.set_value_instant(85.0)
	fluff_group.add_child(_fluff_bar)

	# Crown chamber (clickable -> opens Royal Charter tab in Journal)
	var crown_group := VBoxContainer.new()
	crown_group.add_theme_constant_override("separation", 2)
	crown_group.mouse_filter = Control.MOUSE_FILTER_STOP
	crown_group.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	crown_group.tooltip_text = "Открыть Королевскую грамоту"
	crown_group.mouse_entered.connect(func() -> void: crown_group.modulate = Color(1.08, 1.04, 0.94, 1.0))
	crown_group.mouse_exited.connect(func() -> void: crown_group.modulate = Color.WHITE)
	crown_group.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and not _dialogue_open:
			AudioSystem.play_ui_click()
			EventBus.journal_open_tab_requested.emit(5) # JournalModal.TAB_PASS
	)
	bars_col.add_child(crown_group)

	var crown_head := HBoxContainer.new()
	crown_head.add_theme_constant_override("separation", 5)
	crown_head.alignment = BoxContainer.ALIGNMENT_CENTER
	crown_head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crown_group.add_child(crown_head)

	_crown_icon = TextureRect.new()
	_crown_icon.texture = load("%sicon_vital_crown_silver.png" % PopuhovoTheme.UI_DIR)
	_crown_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_crown_icon.custom_minimum_size = Vector2(20, 20)
	_crown_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_crown_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_crown_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crown_head.add_child(_crown_icon)

	_crown_title = PopuhovoTheme.make_label(DataRegistry.loc("HUD_CROWN"), 13, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_LEFT, true)
	_crown_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_crown_title.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.96))
	_crown_title.add_theme_constant_override("outline_size", 2)
	_crown_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crown_head.add_child(_crown_title)

	var crown_val_pill := PanelContainer.new()
	crown_val_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crown_val_pill.add_theme_stylebox_override("panel", pct_pill_sb)
	crown_head.add_child(crown_val_pill)

	_crown_label = PopuhovoTheme.make_label("8%", 12, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_RIGHT, true)
	_crown_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crown_val_pill.add_child(_crown_label)

	_crown_bar = RoyalVitalGauge.new()
	_crown_bar.custom_minimum_size = Vector2(226, 18)
	_crown_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_crown_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_crown_bar.set_mode("crown_silver")
	_crown_bar.set_value_instant(8.0)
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
	_needs_row = HBoxContainer.new()
	_needs_row.position = Vector2(0, 132)
	_needs_row.size = Vector2(392, 34)
	_needs_row.custom_minimum_size = Vector2(392, 34)
	_needs_row.add_theme_constant_override("separation", 5)
	_needs_row.alignment = BoxContainer.ALIGNMENT_BEGIN
	_hero_wrap.add_child(_needs_row)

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
		_needs_row.add_child(badge)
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

	# 1d. Carved Dark-Oak & Antique-Brass Story Quest Ribbon aligned flush beneath Hero Crest (clickable -> Quests!)
	_quest_panel = PanelContainer.new()
	_quest_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_quest_panel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_quest_panel.tooltip_text = "Открыть главы и поручения в Мухвнике [J]"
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
			EventBus.journal_open_tab_requested.emit(7) # JournalModal.TAB_QUESTS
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
	_clock_card.offset_bottom = 158.0
	_clock_card.custom_minimum_size = Vector2(462, 150)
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
	zoom_out.tooltip_text = "Отдалить обзор (-)"
	zoom_out.pressed.connect(func() -> void: EventBus.zoom_delta_requested.emit(-0.25))
	clock_top.add_child(zoom_out)

	var zoom_in := PopuhovoTheme.make_hud_square_button("%sicon_zoom_in.png" % PopuhovoTheme.UI_DIR, Vector2(28, 28))
	zoom_in.tooltip_text = "Приблизить обзор (+)"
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

	# Mini Sun/Moon crest badge on the bottom rim of the Celestial Medallion
	var sky_crest := PanelContainer.new()
	sky_crest.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sky_crest.position = Vector2(41, 84)
	sky_crest.custom_minimum_size = Vector2(29, 22)
	sky_crest.size = Vector2(29, 22)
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

	_day_btn = Button.new()
	_day_btn.flat = true
	_day_btn.position = Vector2.ZERO
	_day_btn.size = Vector2(111, 108)
	_day_btn.focus_mode = Control.FOCUS_NONE
	_day_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_day_btn.tooltip_text = "Сменить День / Ночь"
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

	# 2c. Compact Always-Visible Quick Bar directly below Clock Plaque: Мухвник · Почта · Пуговки · Меню ▾
	var dock_row := HBoxContainer.new()
	dock_row.position = Vector2(0, 114)
	dock_row.size = Vector2(462, 34)
	dock_row.custom_minimum_size = Vector2(462, 34)
	dock_row.add_theme_constant_override("separation", 5)
	dock_row.alignment = BoxContainer.ALIGNMENT_END
	_clock_card.add_child(dock_row)

	_journal_btn = PopuhovoTheme.make_hud_pill_button(
		_clean_hud_text(DataRegistry.loc("HUD_BTN_JOURNAL")),
		"%sicon_hud_journal.png" % PopuhovoTheme.UI_DIR,
		12,
		Vector2(104, 34),
		false,
		6
	)
	_set_dock_icon_size(_journal_btn, 18)
	_journal_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_journal_btn.tooltip_text = "Мухвник Попухово [J / Tab]"
	_journal_btn.pressed.connect(func() -> void:
		set_menu_drawer_open(false)
		_on_journal_btn_pressed()
	)
	dock_row.add_child(_journal_btn)

	_mail_wrap = Control.new()
	_mail_wrap.custom_minimum_size = Vector2(92, 34)
	_mail_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mail_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dock_row.add_child(_mail_wrap)

	_mail_btn = PopuhovoTheme.make_hud_pill_button(
		_clean_hud_text(DataRegistry.loc("JOURNAL_BTN_POSTBOX")),
		"%sicon_hud_mail.png" % PopuhovoTheme.UI_DIR,
		12,
		Vector2(92, 34),
		false,
		6
	)
	_set_dock_icon_size(_mail_btn, 18)
	_mail_btn.set_anchors_preset(Control.PRESET_FULL_RECT)
	_mail_btn.tooltip_text = "Открытки Гнездо-почты"
	_mail_btn.pressed.connect(func() -> void:
		set_menu_drawer_open(false)
		_on_mail_btn_pressed()
	)
	_mail_wrap.add_child(_mail_btn)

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
	_mail_wrap.add_child(_mail_badge_wrap)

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

	_buttons_pill = PopuhovoTheme.make_hud_pill_button(
		"0",
		"res://assets/original/icons/icon_rainbow_button.png",
		13,
		Vector2(76, 34),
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
	_buttons_pill.tooltip_text = "Радужные пуговки"
	_buttons_pill.pressed.connect(func() -> void:
		set_menu_drawer_open(false)
		if FluffSystem.is_feature_unlocked("gazette"):
			_on_gazette_btn_pressed()
		else:
			AudioSystem.play_ui_click()
			EventBus.toast_message.emit("Радужные пуговки: %d · %s" % [FluffSystem.rainbow_buttons, FluffSystem.get_feature_lock_hint("gazette")])
	)
	dock_row.add_child(_buttons_pill)

	_menu_wrap = Control.new()
	_menu_wrap.custom_minimum_size = Vector2(130, 34)
	_menu_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_menu_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dock_row.add_child(_menu_wrap)

	_menu_toggle_btn = PopuhovoTheme.make_hud_pill_button(
		"Разделы ▾",
		"res://assets/original/icons/icon_larn_storybook.png",
		12,
		Vector2(130, 34),
		true,
		7,
		false
	)
	_set_dock_icon_size(_menu_toggle_btn, 16)
	_menu_toggle_btn.set_anchors_preset(Control.PRESET_FULL_RECT)
	if _menu_toggle_btn.has_meta("pill_label"):
		var mt_lbl_var: Variant = _menu_toggle_btn.get_meta("pill_label")
		if mt_lbl_var is Label:
			var mt_lbl := mt_lbl_var as Label
			mt_lbl.add_theme_color_override("font_color", PopuhovoTheme.GOLD_ACCENT)
			mt_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.94))
			mt_lbl.add_theme_constant_override("outline_size", 1)
	_menu_toggle_btn.tooltip_text = "Раскрыть или свернуть панель разделов и занятий Попухово"
	_menu_toggle_btn.pressed.connect(_on_menu_toggle_pressed)
	_menu_wrap.add_child(_menu_toggle_btn)

	_menu_toggle_dot = Panel.new()
	_menu_toggle_dot.anchor_left = 1.0
	_menu_toggle_dot.anchor_right = 1.0
	_menu_toggle_dot.anchor_top = 0.0
	_menu_toggle_dot.anchor_bottom = 0.0
	_menu_toggle_dot.offset_left = -9.0
	_menu_toggle_dot.offset_right = 3.0
	_menu_toggle_dot.offset_top = -3.0
	_menu_toggle_dot.offset_bottom = 9.0
	_menu_toggle_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_menu_toggle_dot.visible = false
	var mdot_sb := StyleBoxFlat.new()
	mdot_sb.bg_color = Color("#f2b632")
	mdot_sb.border_color = Color("#fff6c8")
	mdot_sb.set_border_width_all(2)
	mdot_sb.set_corner_radius_all(6)
	_menu_toggle_dot.add_theme_stylebox_override("panel", mdot_sb)
	_menu_wrap.add_child(_menu_toggle_dot)

	# Always-visible compact '?' Controls Help toggle button
	_controls_help_btn = PopuhovoTheme.make_hud_pill_button(
		"?",
		"",
		14,
		Vector2(34, 34),
		false,
		6,
		false
	)
	_controls_help_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	_controls_help_btn.tooltip_text = "Подсказка по управлению (какие кнопки уже открыты)"
	_controls_help_btn.pressed.connect(_on_controls_help_toggle_pressed)
	dock_row.add_child(_controls_help_btn)

	# Collapsible Parchment Controls Help Card
	_controls_help_panel = PanelContainer.new()
	_controls_help_panel.name = "ControlsHelpPanel"
	_controls_help_panel.position = Vector2(118, 152)
	_controls_help_panel.size = Vector2(344, 0)
	_controls_help_panel.custom_minimum_size = Vector2(344, 0)
	_controls_help_panel.visible = false
	_controls_help_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var help_sb := StyleBoxFlat.new()
	help_sb.bg_color = Color(0.98, 0.95, 0.87, 0.97)
	help_sb.border_color = Color(0.68, 0.46, 0.20, 0.95)
	help_sb.set_border_width_all(2)
	help_sb.set_corner_radius_all(10)
	help_sb.content_margin_left = 12
	help_sb.content_margin_right = 12
	help_sb.content_margin_top = 10
	help_sb.content_margin_bottom = 10
	help_sb.shadow_color = Color(0.05, 0.02, 0.01, 0.42)
	help_sb.shadow_size = 6
	help_sb.shadow_offset = Vector2(0, 3)
	_controls_help_panel.add_theme_stylebox_override("panel", help_sb)
	_clock_card.add_child(_controls_help_panel)

	var help_vbox := VBoxContainer.new()
	help_vbox.add_theme_constant_override("separation", 6)
	_controls_help_panel.add_child(help_vbox)

	var help_hdr := HBoxContainer.new()
	help_vbox.add_child(help_hdr)
	var help_title := Label.new()
	help_title.text = "✦ Управление"
	help_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	help_title.add_theme_font_size_override("font_size", 14)
	help_title.add_theme_color_override("font_color", Color("#5b3416"))
	help_hdr.add_child(help_title)
	var help_close := Button.new()
	help_close.text = "×"
	help_close.custom_minimum_size = Vector2(26, 24)
	help_close.focus_mode = Control.FOCUS_NONE
	help_close.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	help_close.add_theme_font_size_override("font_size", 15)
	help_close.add_theme_color_override("font_color", Color("#5b3416"))
	help_close.add_theme_color_override("font_hover_color", Color("#2a1504"))
	var hc_norm := StyleBoxFlat.new()
	hc_norm.bg_color = Color("#f3dfb0")
	hc_norm.border_color = Color("#a87836")
	hc_norm.set_border_width_all(1)
	hc_norm.set_corner_radius_all(5)
	hc_norm.content_margin_left = 4
	hc_norm.content_margin_right = 4
	hc_norm.content_margin_top = 0
	hc_norm.content_margin_bottom = 1
	var hc_hov := hc_norm.duplicate() as StyleBoxFlat
	hc_hov.bg_color = Color("#ffecc0")
	help_close.add_theme_stylebox_override("normal", hc_norm)
	help_close.add_theme_stylebox_override("hover", hc_hov)
	help_close.add_theme_stylebox_override("pressed", hc_norm)
	help_close.pressed.connect(func() -> void:
		AudioSystem.play_ui_click()
		_controls_help_panel.visible = false
	)
	help_hdr.add_child(help_close)

	_controls_help_body = Label.new()
	_controls_help_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_controls_help_body.add_theme_font_size_override("font_size", 12)
	_controls_help_body.add_theme_color_override("font_color", Color("#3f2918"))
	help_vbox.add_child(_controls_help_body)

	var help_foot := Label.new()
	help_foot.text = "Остальные кнопки открываются постепенно по главам (или сразу в Паузе → Открыть всю песочницу)."
	help_foot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help_foot.add_theme_font_size_override("font_size", 11)
	help_foot.add_theme_color_override("font_color", Color("#7c5838"))
	help_vbox.add_child(help_foot)

	# 2d. Collapsible 16-bit Storybook Dropdown Drawer (collapsed by default to keep screen open!)
	_menu_drawer = PanelContainer.new()
	_menu_drawer.name = "TopRightMenuDrawer"
	_menu_drawer.position = Vector2(0, 152)
	_menu_drawer.size = Vector2(462, 182)
	_menu_drawer.custom_minimum_size = Vector2(462, 0)
	_menu_drawer.visible = false
	_menu_drawer.modulate.a = 0.0
	_menu_drawer.mouse_filter = Control.MOUSE_FILTER_STOP
	var drawer_sb := StyleBoxFlat.new()
	drawer_sb.bg_color = Color(0.18, 0.10, 0.06, 0.94)
	drawer_sb.border_color = Color("#D4A84B")
	drawer_sb.set_border_width_all(2)
	drawer_sb.set_corner_radius_all(10)
	drawer_sb.content_margin_left = 8
	drawer_sb.content_margin_right = 8
	drawer_sb.content_margin_top = 8
	drawer_sb.content_margin_bottom = 8
	drawer_sb.shadow_color = Color(0.04, 0.02, 0.01, 0.55)
	drawer_sb.shadow_size = 6
	drawer_sb.shadow_offset = Vector2(0, 3)
	_menu_drawer.add_theme_stylebox_override("panel", drawer_sb)
	_clock_card.add_child(_menu_drawer)

	var drawer_vbox := VBoxContainer.new()
	drawer_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	drawer_vbox.add_theme_constant_override("separation", 5)
	_menu_drawer.add_child(drawer_vbox)

	# Drawer Top Strip: Full-width Calendar & Upcoming Event Pill (plenty of room, zero ellipsis clipping!)
	_calendar_btn = PopuhovoTheme.make_hud_pill_button(
		"",
		"",
		12,
		Vector2(444, 28),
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
	_calendar_btn.pressed.connect(func() -> void:
		set_menu_drawer_open(false)
		_on_calendar_btn_pressed()
	)
	drawer_vbox.add_child(_calendar_btn)

	# Drawer Row 1: Вестник · Альбом · Фото · Хроники [L]
	_drawer_row_core = HBoxContainer.new()
	_drawer_row_core.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_drawer_row_core.custom_minimum_size = Vector2(0, 30)
	_drawer_row_core.add_theme_constant_override("separation", 4)
	drawer_vbox.add_child(_drawer_row_core)

	_gazette_wrap = Control.new()
	_gazette_wrap.custom_minimum_size = Vector2(102, 30)
	_gazette_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gazette_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_drawer_row_core.add_child(_gazette_wrap)

	_gazette_btn = PopuhovoTheme.make_hud_pill_button(
		"Вестник",
		"res://assets/original/icons/icon_puh_gazette.png",
		11,
		Vector2(102, 30),
		false,
		6
	)
	_set_dock_icon_size(_gazette_btn, 16)
	_gazette_btn.set_anchors_preset(Control.PRESET_FULL_RECT)
	_gazette_btn.tooltip_text = "Вестник Попухово, поручения дня, Детский сад и Летопись [N]"
	_gazette_btn.pressed.connect(func() -> void:
		set_menu_drawer_open(false)
		_on_gazette_btn_pressed()
	)
	_gazette_wrap.add_child(_gazette_btn)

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
	_gazette_wrap.add_child(_gazette_dot)

	_album_btn = PopuhovoTheme.make_hud_pill_button(
		_clean_hud_text(DataRegistry.loc("HUD_BTN_ALBUM")),
		"%sicon_hud_album.png" % PopuhovoTheme.UI_DIR,
		11,
		Vector2(100, 30),
		false,
		6
	)
	_set_dock_icon_size(_album_btn, 16)
	_album_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_album_btn.tooltip_text = "Альбом достижений и коллекций"
	_album_btn.pressed.connect(func() -> void:
		set_menu_drawer_open(false)
		_on_album_btn_pressed()
	)
	_drawer_row_core.add_child(_album_btn)

	_photo_btn = PopuhovoTheme.make_hud_pill_button(
		_clean_hud_text(DataRegistry.loc("HUD_BTN_PHOTO")),
		"%sicon_hud_camera.png" % PopuhovoTheme.UI_DIR,
		11,
		Vector2(92, 30),
		false,
		6
	)
	_set_dock_icon_size(_photo_btn, 16)
	_photo_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_photo_btn.tooltip_text = "Сказочный фоторежим [P]"
	_photo_btn.pressed.connect(func() -> void:
		set_menu_drawer_open(false)
		_on_photo_btn_pressed()
	)
	_drawer_row_core.add_child(_photo_btn)

	_lore_btn = PopuhovoTheme.make_hud_pill_button(
		"Хроники [L]",
		"res://assets/original/icons/icon_larn_storybook.png",
		11,
		Vector2(118, 30),
		false,
		6
	)
	_set_dock_icon_size(_lore_btn, 16)
	_lore_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lore_btn.tooltip_text = "Хроники Попухово: Пух-Пикс, Театр, Библиотека Ларна и Журнал мод [L]"
	_lore_btn.pressed.connect(func() -> void:
		set_menu_drawer_open(false)
		_on_lore_btn_pressed()
	)
	_drawer_row_core.add_child(_lore_btn)

	_music_btn = PopuhovoTheme.make_hud_pill_button(
		"♪ Песни",
		"res://assets/original/icons/icon_deep_relic_musicbox.png",
		11,
		Vector2(92, 30),
		false,
		6
	)
	_set_dock_icon_size(_music_btn, 16)
	_music_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_music_btn.tooltip_text = "Шкатулка песен Попухово — 34 мелодии и песни"
	_music_btn.pressed.connect(func() -> void:
		set_menu_drawer_open(false)
		EventBus.music_box_modal_requested.emit()
	)
	_drawer_row_core.add_child(_music_btn)

	# Drawer Row 2: Кулинария · Ярмарка · Развитие
	_drawer_row_mw7 = HBoxContainer.new()
	_drawer_row_mw7.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_drawer_row_mw7.custom_minimum_size = Vector2(0, 28)
	_drawer_row_mw7.add_theme_constant_override("separation", 4)
	_drawer_row_mw7.alignment = BoxContainer.ALIGNMENT_CENTER
	drawer_vbox.add_child(_drawer_row_mw7)

	_culinary_btn = PopuhovoTheme.make_hud_pill_button(
		"Кулинария",
		"res://assets/original/icons/dish_strawberry_cake.png",
		11,
		Vector2(138, 28),
		true,
		6,
		false
	)
	_set_dock_icon_size(_culinary_btn, 15)
	_culinary_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_culinary_btn.tooltip_text = "Кулинарная мастерская: Пекарня, Мороженое Снежинки, Варенье и Книга дегустаций"
	_culinary_btn.pressed.connect(func() -> void:
		set_menu_drawer_open(false)
		EventBus.culinary_kitchen_requested.emit(0)
	)
	_drawer_row_mw7.add_child(_culinary_btn)

	_fair_btn = PopuhovoTheme.make_hud_pill_button(
		"Ярмарка",
		"res://assets/original/icons/dish_berry_pie.png",
		11,
		Vector2(138, 28),
		true,
		6,
		false
	)
	_set_dock_icon_size(_fair_btn, 15)
	_fair_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fair_btn.tooltip_text = "Утренняя пух-ярмарка у Пекарни Гнездюха (45с, чаевые и пуговки)"
	_fair_btn.pressed.connect(func() -> void:
		set_menu_drawer_open(false)
		EventBus.morning_fair_requested.emit()
	)
	_drawer_row_mw7.add_child(_fair_btn)

	_upgrades_btn = PopuhovoTheme.make_hud_pill_button(
		"Развитие",
		"%sicon_hud_crown_gold.png" % PopuhovoTheme.UI_DIR,
		11,
		Vector2(138, 28),
		true,
		6,
		false
	)
	_set_dock_icon_size(_upgrades_btn, 15)
	_upgrades_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_upgrades_btn.tooltip_text = "Обустройство и расцвет деревни Попухово (Пекарня, Пруд, Оранжерея, Площадь)"
	_upgrades_btn.pressed.connect(func() -> void:
		set_menu_drawer_open(false)
		EventBus.village_upgrades_requested.emit()
	)
	_drawer_row_mw7.add_child(_upgrades_btn)

	# Drawer Row 3: Зал Чудес · Стайка · Дон
	_drawer_row_mw8 = HBoxContainer.new()
	_drawer_row_mw8.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_drawer_row_mw8.custom_minimum_size = Vector2(0, 28)
	_drawer_row_mw8.add_theme_constant_override("separation", 4)
	_drawer_row_mw8.alignment = BoxContainer.ALIGNMENT_CENTER
	drawer_vbox.add_child(_drawer_row_mw8)

	_museum_btn = PopuhovoTheme.make_hud_pill_button(
		"Зал Чудес",
		"res://assets/original/icons/treasure_star_dust.png",
		11,
		Vector2(138, 28),
		true,
		6,
		false
	)
	_set_dock_icon_size(_museum_btn, 15)
	_museum_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_museum_btn.tooltip_text = "Зал Чудес Попухово — коллекция диковинок и чудесные дары (вход в зал — у башни в деревне!)"
	_museum_btn.pressed.connect(func() -> void:
		set_menu_drawer_open(false)
		EventBus.museum_donate_requested.emit()
	)
	_drawer_row_mw8.add_child(_museum_btn)

	_flock_btn = PopuhovoTheme.make_hud_pill_button(
		"Стайка 0/2",
		"%sicon_action_puff.png" % PopuhovoTheme.UI_DIR,
		11,
		Vector2(138, 28),
		true,
		6,
		false
	)
	_set_dock_icon_size(_flock_btn, 15)
	_flock_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_flock_btn.tooltip_text = "Пушистая стайка — позови до 2 друзей с особыми талантами!"
	_flock_btn.pressed.connect(func() -> void:
		set_menu_drawer_open(false)
		EventBus.companion_flock_requested.emit()
	)
	_drawer_row_mw8.add_child(_flock_btn)

	_don_btn = PopuhovoTheme.make_hud_pill_button(
		"Дон",
		"res://assets/original/icons/icon_deep_relic_musicbox.png",
		11,
		Vector2(138, 28),
		true,
		6,
		false
	)
	_set_dock_icon_size(_don_btn, 15)
	_don_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_don_btn.tooltip_text = "Мастерская Дона: музыкальная шкатулка, тыквенный паровозик, мельница и мыльная ловушка"
	_don_btn.pressed.connect(func() -> void:
		set_menu_drawer_open(false)
		EventBus.don_workshop_requested.emit()
	)
	_drawer_row_mw8.add_child(_don_btn)

	# Drawer Row 4: Шалости · Сирень ♥ · Розовый Замок
	_drawer_row_mw9 = HBoxContainer.new()
	_drawer_row_mw9.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_drawer_row_mw9.custom_minimum_size = Vector2(0, 28)
	_drawer_row_mw9.add_theme_constant_override("separation", 4)
	_drawer_row_mw9.alignment = BoxContainer.ALIGNMENT_CENTER
	drawer_vbox.add_child(_drawer_row_mw9)

	_mischief_btn = PopuhovoTheme.make_hud_pill_button(
		"Шалости",
		"res://assets/original/icons/dish_berry_jam.png",
		11,
		Vector2(138, 28),
		true,
		6,
		false
	)
	_set_dock_icon_size(_mischief_btn, 15)
	_mischief_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mischief_btn.tooltip_text = "Озорные происшествия: спаси попушка из банки с вареньем и поймай с люстры!"
	_mischief_btn.pressed.connect(func() -> void:
		set_menu_drawer_open(false)
		EventBus.mischief_event_requested.emit("")
	)
	_drawer_row_mw9.add_child(_mischief_btn)

	_lilac_btn = PopuhovoTheme.make_hud_pill_button(
		"Сирень ♥",
		"res://assets/original/icons/heart_candied_berry.png",
		11,
		Vector2(138, 28),
		true,
		6,
		false
	)
	_set_dock_icon_size(_lilac_btn, 15)
	_lilac_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lilac_btn.tooltip_text = "Свидания в сирени для 4 влюблённых пар Попухово"
	_lilac_btn.pressed.connect(func() -> void:
		set_menu_drawer_open(false)
		EventBus.lilac_date_requested.emit("")
	)
	_drawer_row_mw9.add_child(_lilac_btn)

	_rose_btn = PopuhovoTheme.make_hud_pill_button(
		"Розовый Замок",
		"res://assets/original/icons/clue_snowflake.png",
		11,
		Vector2(138, 28),
		true,
		6,
		false
	)
	_set_dock_icon_size(_rose_btn, 15)
	_rose_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rose_btn.tooltip_text = "Северное Королевство Альтаира — Замок из розового камня"
	_rose_btn.pressed.connect(func() -> void:
		set_menu_drawer_open(false)
		EventBus.rose_kingdom_travel_requested.emit()
	)
	_drawer_row_mw9.add_child(_rose_btn)

	# Drawer Row 5: Каталог игр (по уровням сложности) · Поймай трепуха!
	_drawer_row_games = HBoxContainer.new()
	_drawer_row_games.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_drawer_row_games.custom_minimum_size = Vector2(0, 28)
	_drawer_row_games.add_theme_constant_override("separation", 4)
	_drawer_row_games.alignment = BoxContainer.ALIGNMENT_CENTER
	drawer_vbox.add_child(_drawer_row_games)

	_games_hub_btn = PopuhovoTheme.make_hud_pill_button(
		"★ Каталог игр",
		"res://assets/original/icons/icon_puhtestat.png",
		11,
		Vector2(208, 28),
		true,
		6,
		false
	)
	_set_dock_icon_size(_games_hub_btn, 15)
	_games_hub_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_games_hub_btn.tooltip_text = "Все мини-игры Попухово по сложности (★ Лёгкие, ★★ Средние, ★★★ Сложные)"
	_games_hub_btn.pressed.connect(func() -> void:
		set_menu_drawer_open(false)
		EventBus.minigame_requested.emit("hub")
	)
	_drawer_row_games.add_child(_games_hub_btn)

	_catch_trepuh_btn = PopuhovoTheme.make_hud_pill_button(
		"★ Поймай трепуха!",
		"res://assets/original/ui/portrait_bramble_trepuh.png",
		11,
		Vector2(208, 28),
		true,
		6,
		false
	)
	_set_dock_icon_size(_catch_trepuh_btn, 16)
	_catch_trepuh_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_catch_trepuh_btn.tooltip_text = "Новая игра «Поймай трепуха!»: 3 уровня сложности, корзинка Суетуна и Трепухокосы"
	_catch_trepuh_btn.pressed.connect(func() -> void:
		set_menu_drawer_open(false)
		EventBus.catch_trepuh_requested.emit(-1)
	)
	_drawer_row_games.add_child(_catch_trepuh_btn)

	for qb in [_culinary_btn, _fair_btn, _upgrades_btn, _museum_btn, _flock_btn, _don_btn, _mischief_btn, _lilac_btn, _rose_btn, _games_hub_btn, _catch_trepuh_btn]:
		if qb != null and qb.has_meta("pill_label"):
			var ql_v: Variant = qb.get_meta("pill_label")
			if ql_v is Label:
				var ql := ql_v as Label
				ql.add_theme_color_override("font_color", PopuhovoTheme.CREAM_LIGHT)
				ql.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.94))
				ql.add_theme_constant_override("outline_size", 1)

	_sync_weather_btn()
	_sync_season_btn()
	_sync_calendar_btn()
	_sync_mail_btn()
	_sync_gazette_and_buttons()
	_sync_mw7_quick_bar()

	# 3. Bottom-Center Sculpted Storybook Action & Berry-Basket Dock
	var bottom_center := VBoxContainer.new()
	bottom_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_center.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bottom_center.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bottom_center.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bottom_center.offset_left = -560
	bottom_center.offset_right = 560
	bottom_center.offset_top = -182
	bottom_center.offset_bottom = -6
	bottom_center.alignment = BoxContainer.ALIGNMENT_END
	bottom_center.add_theme_constant_override("separation", 6)
	add_child(bottom_center)

	# 3a. Live Combo Banner ("Пушистый поток ×3!") — shown above dock when chaining actions
	var combo_center := CenterContainer.new()
	combo_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_center.add_child(combo_center)

	_combo_pill = PanelContainer.new()
	_combo_pill.visible = false
	_combo_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var combo_sb := StyleBoxFlat.new()
	combo_sb.bg_color = Color(0.24, 0.12, 0.05, 0.94)
	combo_sb.border_color = Color(1.0, 0.84, 0.34, 0.98)
	combo_sb.set_border_width_all(2)
	combo_sb.set_corner_radius_all(9)
	combo_sb.content_margin_left = 14
	combo_sb.content_margin_right = 14
	combo_sb.content_margin_top = 4
	combo_sb.content_margin_bottom = 4
	combo_sb.shadow_color = Color(0.08, 0.03, 0.01, 0.45)
	combo_sb.shadow_size = 4
	combo_sb.shadow_offset = Vector2(0, 2)
	_combo_pill.add_theme_stylebox_override("panel", combo_sb)
	combo_center.add_child(_combo_pill)

	_combo_label = PopuhovoTheme.make_label("", 14, Color(1.0, 0.92, 0.56, 1.0), HORIZONTAL_ALIGNMENT_CENTER, true)
	_combo_label.add_theme_color_override("font_outline_color", Color(0.16, 0.07, 0.02, 0.96))
	_combo_label.add_theme_constant_override("outline_size", 2)
	_combo_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combo_pill.add_child(_combo_label)

	# 3b. Floating Hovered Hotbar Item Tag (quick cozy readout above dock)
	var hover_tag_center := CenterContainer.new()
	hover_tag_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_center.add_child(hover_tag_center)

	_slot_hover_pill = PanelContainer.new()
	_slot_hover_pill.visible = false
	_slot_hover_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var htag_sb := StyleBoxFlat.new()
	htag_sb.bg_color = Color(0.20, 0.11, 0.06, 0.93)
	htag_sb.border_color = Color(0.88, 0.69, 0.34, 0.94)
	htag_sb.set_border_width_all(1)
	htag_sb.set_corner_radius_all(7)
	htag_sb.content_margin_left = 12
	htag_sb.content_margin_right = 12
	htag_sb.content_margin_top = 4
	htag_sb.content_margin_bottom = 4
	htag_sb.shadow_color = Color(0.06, 0.02, 0.01, 0.42)
	htag_sb.shadow_size = 3
	htag_sb.shadow_offset = Vector2(0, 2)
	_slot_hover_pill.add_theme_stylebox_override("panel", htag_sb)
	hover_tag_center.add_child(_slot_hover_pill)

	_slot_hover_label = PopuhovoTheme.make_label("", 13, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_slot_hover_label.add_theme_color_override("font_outline_color", Color(0.12, 0.05, 0.02, 0.92))
	_slot_hover_label.add_theme_constant_override("outline_size", 1)
	_slot_hover_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_slot_hover_pill.add_child(_slot_hover_label)

	# 3c. Sculpted Interaction Prompt Ribbon with Brass [E] Keycap
	var prompt_center := CenterContainer.new()
	prompt_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_center.add_child(prompt_center)

	_prompt_panel = PanelContainer.new()
	_prompt_panel.visible = false
	_prompt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt_panel.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var prompt_sb := StyleBoxFlat.new()
	prompt_sb.bg_color = Color(0.21, 0.11, 0.06, 0.94)
	prompt_sb.border_color = Color(0.87, 0.66, 0.30, 0.96)
	prompt_sb.set_border_width_all(2)
	prompt_sb.set_corner_radius_all(9)
	prompt_sb.content_margin_left = 10
	prompt_sb.content_margin_right = 14
	prompt_sb.content_margin_top = 6
	prompt_sb.content_margin_bottom = 6
	prompt_sb.shadow_color = Color(0.06, 0.02, 0.01, 0.50)
	prompt_sb.shadow_size = 5
	prompt_sb.shadow_offset = Vector2(0, 2)
	_prompt_panel.add_theme_stylebox_override("panel", prompt_sb)
	prompt_center.add_child(_prompt_panel)

	var prompt_hbox := HBoxContainer.new()
	prompt_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	prompt_hbox.add_theme_constant_override("separation", 8)
	_prompt_panel.add_child(prompt_hbox)

	_prompt_key_badge = PanelContainer.new()
	_prompt_key_badge.visible = false
	_prompt_key_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pkey_sb := StyleBoxFlat.new()
	pkey_sb.bg_color = Color(0.95, 0.78, 0.36, 1.0)
	pkey_sb.border_color = Color(0.32, 0.16, 0.06, 1.0)
	pkey_sb.set_border_width_all(1)
	pkey_sb.set_corner_radius_all(5)
	pkey_sb.content_margin_left = 7
	pkey_sb.content_margin_right = 7
	pkey_sb.content_margin_top = 2
	pkey_sb.content_margin_bottom = 2
	_prompt_key_badge.add_theme_stylebox_override("panel", pkey_sb)
	prompt_hbox.add_child(_prompt_key_badge)

	_prompt_key_label = PopuhovoTheme.make_label("E", 14, Color(0.18, 0.08, 0.03, 1.0), HORIZONTAL_ALIGNMENT_CENTER, true)
	_prompt_key_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt_key_badge.add_child(_prompt_key_label)

	_prompt_label = PopuhovoTheme.make_label("", 16, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_prompt_label.add_theme_color_override("font_outline_color", Color(0.12, 0.05, 0.02, 0.94))
	_prompt_label.add_theme_constant_override("outline_size", 2)
	_prompt_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_hbox.add_child(_prompt_label)

	# 3d. Sculpted Dark-Walnut & Antique-Brass Main Bottom Dock
	var bar_center := CenterContainer.new()
	bar_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_center.add_child(bar_center)

	_bottom_bar = PanelContainer.new()
	_bottom_bar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_bottom_bar.mouse_filter = Control.MOUSE_FILTER_STOP
	_bottom_bar.mouse_force_pass_scroll_events = false
	_bottom_bar.add_theme_stylebox_override("panel", _make_dock_frame_style())
	_bottom_bar.gui_input.connect(func(ev: InputEvent) -> void:
		_on_hotbar_scroll_input(ev, _bottom_bar)
	)
	bar_center.add_child(_bottom_bar)

	var bar_hbox := HBoxContainer.new()
	bar_hbox.mouse_filter = Control.MOUSE_FILTER_PASS
	bar_hbox.add_theme_constant_override("separation", 7)
	bar_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_bottom_bar.add_child(bar_hbox)

	# Left Wing: 5 Sculpted Action Medallion Tiles with Bespoke 16-bit Icons + Brass Keycaps
	var actions_hbox := HBoxContainer.new()
	actions_hbox.mouse_filter = Control.MOUSE_FILTER_PASS
	actions_hbox.add_theme_constant_override("separation", 5)
	actions_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	bar_hbox.add_child(actions_hbox)

	_puff_btn = _make_dock_action_btn(
		DataRegistry.loc("HUD_BTN_PUFF"),
		"Прб",
		"%sicon_action_pi.png" % PopuhovoTheme.UI_DIR,
		Vector2(66, 56),
		"Пискнуть и позвать друзей [Пробел]"
	)
	_puff_btn.pressed.connect(_trigger_player_puff)
	actions_hbox.add_child(_puff_btn)

	_groom_btn = _make_dock_action_btn(
		DataRegistry.loc("HUD_BTN_GROOM"),
		"R",
		"%sicon_action_puff.png" % PopuhovoTheme.UI_DIR,
		Vector2(66, 56),
		"Подпушиться и расчесаться [R]"
	)
	_groom_btn.pressed.connect(_trigger_player_groom)
	actions_hbox.add_child(_groom_btn)

	_nap_btn = _make_dock_action_btn(
		DataRegistry.loc("HUD_BTN_NAP"),
		"Z",
		"%sicon_action_sleep.png" % PopuhovoTheme.UI_DIR,
		Vector2(66, 56),
		"Вздремнуть на мягком мху [Z] (только не в колючках!)"
	)
	_nap_btn.pressed.connect(_trigger_player_nap)
	actions_hbox.add_child(_nap_btn)

	_flight_btn = _make_dock_action_btn(
		DataRegistry.loc("HUD_BTN_FLY"),
		"F",
		"%sicon_action_fly.png" % PopuhovoTheme.UI_DIR,
		Vector2(76, 56),
		"Переключить полёт / ходьбу [F]"
	)
	_flight_btn.visible = true
	_flight_btn.pressed.connect(_trigger_toggle_flight)
	actions_hbox.add_child(_flight_btn)

	_sandbox_btn = _make_dock_action_btn(
		"Песочница",
		"V",
		"%sicon_action_sandbox.png" % PopuhovoTheme.UI_DIR,
		Vector2(80, 56),
		_get_sandbox_btn_tooltip()
	)
	_sandbox_btn.pressed.connect(_trigger_toggle_sandbox)
	actions_hbox.add_child(_sandbox_btn)

	# Calm Stage-0 Controls Hint Strip (shown beside Flight [F] while hotbar is hidden)
	_stage0_hint_lbl = PopuhovoTheme.make_label(
		"WASD / стрелки — ходить  ·  E — поговорить или выйти  ·  F — полёт",
		13,
		Color(0.96, 0.90, 0.75, 1.0),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	_stage0_hint_lbl.add_theme_color_override("font_outline_color", Color(0.12, 0.05, 0.02, 0.90))
	_stage0_hint_lbl.add_theme_constant_override("outline_size", 1)
	_stage0_hint_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage0_hint_lbl.visible = false
	bar_hbox.add_child(_stage0_hint_lbl)

	# Center Ornamental Pawprint & Brass Divider Crest
	_crest_divider = TextureRect.new()
	_crest_divider.texture = load("%sicon_dock_crest.png" % PopuhovoTheme.UI_DIR)
	_crest_divider.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_crest_divider.custom_minimum_size = Vector2(20, 56)
	_crest_divider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_crest_divider.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_crest_divider.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_crest_divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_hbox.add_child(_crest_divider)

	# Right Wing: Carved Woven Berry-Basket Hotbar (< [1][2][3][4][5][6] > [Basket 1/1])
	_hotbar_hbox = HBoxContainer.new()
	_hotbar_hbox.mouse_filter = Control.MOUSE_FILTER_PASS
	_hotbar_hbox.add_theme_constant_override("separation", 5)
	_hotbar_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	bar_hbox.add_child(_hotbar_hbox)

	_hotbar_prev_btn = _make_dock_arrow_btn("left", "Предыдущая страница корзинки (колёсико мыши)")
	_hotbar_prev_btn.pressed.connect(func() -> void: _step_hotbar_page(-1))
	_hotbar_prev_btn.gui_input.connect(func(ev: InputEvent) -> void:
		_on_hotbar_scroll_input(ev, _hotbar_prev_btn)
	)
	_hotbar_hbox.add_child(_hotbar_prev_btn)

	var hover_box_style := StyleBoxFlat.new()
	hover_box_style.draw_center = false
	hover_box_style.border_color = Color(1.0, 0.90, 0.44, 0.98)
	hover_box_style.set_border_width_all(2)
	hover_box_style.set_corner_radius_all(5)

	var slot_num_sb := StyleBoxFlat.new()
	slot_num_sb.bg_color = Color(0.16, 0.08, 0.03, 0.88)
	slot_num_sb.border_color = Color(0.84, 0.65, 0.30, 0.86)
	slot_num_sb.set_border_width_all(1)
	slot_num_sb.set_corner_radius_all(3)
	slot_num_sb.content_margin_left = 3
	slot_num_sb.content_margin_right = 3
	slot_num_sb.content_margin_top = 0
	slot_num_sb.content_margin_bottom = 0

	var count_bg_sb := StyleBoxFlat.new()
	count_bg_sb.bg_color = Color(0.15, 0.07, 0.03, 0.90)
	count_bg_sb.border_color = Color(0.76, 0.56, 0.26, 0.80)
	count_bg_sb.set_border_width_all(1)
	count_bg_sb.set_corner_radius_all(4)
	count_bg_sb.content_margin_left = 4
	count_bg_sb.content_margin_right = 4
	count_bg_sb.content_margin_top = 0
	count_bg_sb.content_margin_bottom = 0

	for i in range(6):
		var slot := PanelContainer.new()
		slot.custom_minimum_size = Vector2(56, 56)
		slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		slot.mouse_filter = Control.MOUSE_FILTER_STOP
		slot.mouse_force_pass_scroll_events = false
		slot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		slot.add_theme_stylebox_override("panel", _make_dock_slot_style(false))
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
		_hotbar_hbox.add_child(slot)

		var overlay := Control.new()
		overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
		overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(overlay)

		var hover_frame := Panel.new()
		hover_frame.visible = false
		hover_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hover_frame.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		hover_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
		hover_frame.offset_left = -3.0
		hover_frame.offset_top = -3.0
		hover_frame.offset_right = 3.0
		hover_frame.offset_bottom = 3.0
		hover_frame.add_theme_stylebox_override("panel", hover_box_style)
		overlay.add_child(hover_frame)

		var k_badge := PanelContainer.new()
		k_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		k_badge.position = Vector2(5, 5)
		k_badge.add_theme_stylebox_override("panel", slot_num_sb)
		overlay.add_child(k_badge)

		var k_lbl := PopuhovoTheme.make_label(str(i + 1), 10, Color(1.0, 0.90, 0.56, 1.0), HORIZONTAL_ALIGNMENT_CENTER, true)
		k_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		k_badge.add_child(k_lbl)

		var pin_star := PopuhovoTheme.make_label("★", 11, Color(1.0, 0.88, 0.34, 1.0), HORIZONTAL_ALIGNMENT_RIGHT, true)
		pin_star.visible = false
		pin_star.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pin_star.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		pin_star.offset_left = -18
		pin_star.offset_top = 3
		pin_star.offset_right = -5
		pin_star.offset_bottom = 16
		pin_star.add_theme_color_override("font_outline_color", Color(0.18, 0.08, 0.02, 0.96))
		pin_star.add_theme_constant_override("outline_size", 2)
		overlay.add_child(pin_star)

		var ico := TextureRect.new()
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.set_anchors_preset(Control.PRESET_CENTER)
		ico.offset_left = -15
		ico.offset_top = -15
		ico.offset_right = 15
		ico.offset_bottom = 15
		ico.pivot_offset = Vector2(15, 15)
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		overlay.add_child(ico)

		var cnt_bg := PanelContainer.new()
		cnt_bg.visible = false
		cnt_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cnt_bg.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		cnt_bg.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		cnt_bg.grow_vertical = Control.GROW_DIRECTION_BEGIN
		cnt_bg.offset_left = -30
		cnt_bg.offset_top = -18
		cnt_bg.offset_right = -4
		cnt_bg.offset_bottom = -4
		cnt_bg.add_theme_stylebox_override("panel", count_bg_sb)
		overlay.add_child(cnt_bg)

		var cnt := PopuhovoTheme.make_label("", 11, Color(1.0, 0.96, 0.84, 1.0), HORIZONTAL_ALIGNMENT_RIGHT, true)
		cnt.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cnt_bg.add_child(cnt)

		_slot_panels.append(slot)
		_slot_icons.append(ico)
		_slot_counts.append(cnt)
		_slot_count_bgs.append(cnt_bg)
		_slot_pin_stars.append(pin_star)
		_slot_hover_frames.append(hover_frame)

	_hotbar_next_btn = _make_dock_arrow_btn("right", "Следующая страница корзинки (колёсико мыши)")
	_hotbar_next_btn.pressed.connect(func() -> void: _step_hotbar_page(1))
	_hotbar_next_btn.gui_input.connect(func(ev: InputEvent) -> void:
		_on_hotbar_scroll_input(ev, _hotbar_next_btn)
	)
	_hotbar_hbox.add_child(_hotbar_next_btn)

	# Woven Berry-Basket Inventory & Page Medallion
	_hotbar_page_pill = PanelContainer.new()
	_hotbar_page_pill.custom_minimum_size = Vector2(56, 56)
	_hotbar_page_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_hotbar_page_pill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_hotbar_page_pill.mouse_filter = Control.MOUSE_FILTER_STOP
	_hotbar_page_pill.mouse_force_pass_scroll_events = false
	_hotbar_page_pill.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_hotbar_page_pill.add_theme_stylebox_override("panel", _make_dock_btn_style("ui_dock_btn_normal.png", 4, 3))
	_hotbar_page_pill.mouse_entered.connect(func() -> void:
		_hotbar_page_pill.add_theme_stylebox_override("panel", _make_dock_btn_style("ui_dock_btn_hover.png", 4, 3))
	)
	_hotbar_page_pill.mouse_exited.connect(func() -> void:
		_hotbar_page_pill.add_theme_stylebox_override("panel", _make_dock_btn_style("ui_dock_btn_normal.png", 4, 3))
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
	_hotbar_hbox.add_child(_hotbar_page_pill)

	var page_col := VBoxContainer.new()
	page_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page_col.alignment = BoxContainer.ALIGNMENT_CENTER
	page_col.add_theme_constant_override("separation", 1)
	_hotbar_page_pill.add_child(page_col)

	var page_ico := TextureRect.new()
	page_ico.texture = load("%sicon_dock_basket.png" % PopuhovoTheme.UI_DIR)
	page_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	page_ico.custom_minimum_size = Vector2(28, 28)
	page_ico.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	page_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	page_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	page_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page_col.add_child(page_ico)

	var page_badge := PanelContainer.new()
	page_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page_badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var pbg := StyleBoxFlat.new()
	pbg.bg_color = Color(0.20, 0.10, 0.04, 0.92)
	pbg.border_color = Color(0.84, 0.65, 0.30, 0.88)
	pbg.set_border_width_all(1)
	pbg.set_corner_radius_all(4)
	pbg.content_margin_left = 5
	pbg.content_margin_right = 5
	pbg.content_margin_top = 0
	pbg.content_margin_bottom = 0
	page_badge.add_theme_stylebox_override("panel", pbg)
	page_col.add_child(page_badge)

	_hotbar_page_lbl = PopuhovoTheme.make_label("1/1", 10, Color(1.0, 0.93, 0.68, 1.0), HORIZONTAL_ALIGNMENT_CENTER, true)
	_hotbar_page_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page_badge.add_child(_hotbar_page_lbl)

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


func _make_dock_frame_style() -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = load("%sui_dock_frame.png" % PopuhovoTheme.UI_DIR)
	sb.texture_margin_left = 30
	sb.texture_margin_right = 30
	sb.texture_margin_top = 18
	sb.texture_margin_bottom = 18
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	return sb


func _make_dock_slot_style(filled: bool) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = load("%s%s" % [PopuhovoTheme.UI_DIR, "ui_dock_slot_active.png" if filled else "ui_dock_slot_empty.png"])
	sb.texture_margin_left = 9
	sb.texture_margin_right = 9
	sb.texture_margin_top = 9
	sb.texture_margin_bottom = 9
	sb.content_margin_left = 0
	sb.content_margin_right = 0
	sb.content_margin_top = 0
	sb.content_margin_bottom = 0
	return sb


func _make_dock_btn_style(tex_name: String, pad_x: int = 4, pad_y: int = 3) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = load("%s%s" % [PopuhovoTheme.UI_DIR, tex_name])
	sb.texture_margin_left = 9
	sb.texture_margin_right = 9
	sb.texture_margin_top = 9
	sb.texture_margin_bottom = 9
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


func _make_dock_action_btn(title: String, key_hint: String, icon_path: String, min_sz: Vector2, tip: String) -> Button:
	var btn := Button.new()
	btn.text = ""
	btn.custom_minimum_size = min_sz
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.tooltip_text = tip
	btn.add_theme_stylebox_override("normal", _make_dock_btn_style("ui_dock_btn_normal.png", 3, 2))
	btn.add_theme_stylebox_override("hover", _make_dock_btn_style("ui_dock_btn_hover.png", 3, 2))
	btn.add_theme_stylebox_override("pressed", _make_dock_btn_style("ui_dock_btn_pressed.png", 3, 2))
	btn.add_theme_stylebox_override("disabled", _make_dock_btn_style("ui_dock_btn_normal.png", 3, 2))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	var wrap := Control.new()
	wrap.set_anchors_preset(Control.PRESET_FULL_RECT)
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(wrap)

	var col := VBoxContainer.new()
	col.set_anchors_preset(Control.PRESET_FULL_RECT)
	col.offset_left = 4
	col.offset_right = -4
	col.offset_top = 6
	col.offset_bottom = -3
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 1)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrap.add_child(col)

	var ico := TextureRect.new()
	ico.texture = load(icon_path) if ResourceLoader.exists(icon_path) else null
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.custom_minimum_size = Vector2(26, 26)
	ico.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(ico)

	var lbl := PopuhovoTheme.make_label(title, 11, Color(0.20, 0.10, 0.04, 1.0), HORIZONTAL_ALIGNMENT_CENTER, true)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(lbl)

	if not key_hint.is_empty():
		var kcap := PanelContainer.new()
		kcap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		kcap.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		kcap.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		kcap.offset_left = -28
		kcap.offset_top = 5
		kcap.offset_right = -5
		kcap.offset_bottom = 17
		var ksb := StyleBoxFlat.new()
		ksb.bg_color = Color(0.20, 0.10, 0.04, 0.94)
		ksb.border_color = Color(0.88, 0.68, 0.30, 0.92)
		ksb.set_border_width_all(1)
		ksb.set_corner_radius_all(3)
		ksb.content_margin_left = 3
		ksb.content_margin_right = 3
		ksb.content_margin_top = 0
		ksb.content_margin_bottom = 0
		kcap.add_theme_stylebox_override("panel", ksb)
		wrap.add_child(kcap)

		var kl := PopuhovoTheme.make_label(key_hint, 9, Color(1.0, 0.92, 0.64, 1.0), HORIZONTAL_ALIGNMENT_CENTER, true)
		kl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		kcap.add_child(kl)

	btn.set_meta("dock_icon", ico)
	btn.set_meta("dock_label", lbl)
	return btn


func _set_dock_action_active(btn: Button, is_active: bool) -> void:
	if btn == null:
		return
	var norm_tex := "ui_dock_btn_active.png" if is_active else "ui_dock_btn_normal.png"
	btn.add_theme_stylebox_override("normal", _make_dock_btn_style(norm_tex, 3, 2))
	if btn.has_meta("dock_label"):
		var lbl := btn.get_meta("dock_label") as Label
		if lbl != null:
			lbl.add_theme_color_override("font_color", Color(0.36, 0.16, 0.02, 1.0) if is_active else Color(0.20, 0.10, 0.04, 1.0))


func _make_dock_arrow_btn(dir_name: String, tip: String) -> Button:
	var btn := Button.new()
	btn.text = ""
	btn.tooltip_text = tip
	btn.custom_minimum_size = Vector2(26, 52)
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.mouse_force_pass_scroll_events = false
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	for st in ["normal", "hover", "pressed", "disabled"]:
		var sb := StyleBoxTexture.new()
		sb.texture = load("%sui_dock_arrow_%s_%s.png" % [PopuhovoTheme.UI_DIR, dir_name, st])
		btn.add_theme_stylebox_override(st, sb)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return btn


func _apply_slot_hover_visual(idx: int) -> void:
	if idx < 0 or idx >= _slot_panels.size():
		return
	var has_item: bool = idx < _slot_item_ids.size() and not _slot_item_ids[idx].is_empty()
	var is_hov: bool = idx < _slot_hovered.size() and _slot_hovered[idx] and has_item
	_slot_panels[idx].self_modulate = Color(1.12, 1.08, 0.96, 1.0) if is_hov else Color.WHITE
	if idx < _slot_icons.size() and _slot_icons[idx] != null:
		_slot_icons[idx].scale = Vector2(1.12, 1.12) if is_hov else Vector2.ONE
	if idx < _slot_hover_frames.size() and _slot_hover_frames[idx] != null:
		_slot_hover_frames[idx].visible = is_hov
	_refresh_slot_hover_tag()


func _refresh_slot_hover_tag() -> void:
	if _slot_hover_pill == null or _slot_hover_label == null:
		return
	if _ui_locked or _dialogue_open or (_prompt_panel != null and _prompt_panel.visible):
		_slot_hover_pill.visible = false
		return
	var hovered_idx := -1
	for i in range(_slot_hovered.size()):
		if _slot_hovered[i] and i < _slot_item_ids.size() and not _slot_item_ids[i].is_empty():
			hovered_idx = i
			break
	if hovered_idx < 0:
		_slot_hover_pill.visible = false
		return
	var iid: String = _slot_item_ids[hovered_idx]
	var cnt: int = int(FluffSystem.inventory.get(iid, 0))
	var def: Dictionary = DataRegistry.get_item(iid)
	var item_name: String = DataRegistry.loc(str(def.get("name_key", iid)))
	var parts: Array[String] = []
	if int(def.get("hunger", 0)) > 0:
		parts.append("+%d%% сыт." % int(def.get("hunger", 0)))
	if int(def.get("energy", 0)) > 0:
		parts.append("+%d%% энерг." % int(def.get("energy", 0)))
	if int(def.get("fluff_delta", 0)) != 0:
		parts.append("%+d%% пуш." % int(def.get("fluff_delta", 0)))
	var pin_s := "★ " if FluffSystem.is_hotbar_pinned(iid) else ""
	var eff_s := (" · " + ", ".join(parts)) if not parts.is_empty() else ""
	_slot_hover_label.text = "%s%s ×%d%s  ·  [%d]" % [pin_s, item_name, cnt, eff_s, hovered_idx + 1]
	_slot_hover_pill.visible = true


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
	if toybar == null:
		var main_node := p.get_parent()
		var lazy_mgr := main_node.get_node_or_null("LazyModalManager") if main_node != null else null
		if lazy_mgr != null and lazy_mgr.has_method("ensure_modal"):
			toybar = lazy_mgr.call("ensure_modal", "SandboxToybarOverlay") as Node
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
			txt = "★ Ускорение · %dс" % sec
		"fizz_bubbles":
			txt = "✦ Пузырьки · %dс" % sec
		"prickly_hair":
			txt = "◆ Колючий пух · %dс" % sec
		_:
			txt = "♥ Чары · %dс" % sec
	_sandbox_buff_lbl.text = txt
	_sandbox_buff_pill.visible = true
	_sync_left_status_pills_pos()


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
	if _flight_btn.has_meta("dock_label"):
		var lbl := _flight_btn.get_meta("dock_label") as Label
		if lbl != null:
			lbl.text = DataRegistry.loc("HUD_BTN_LAND" if is_flying else "HUD_BTN_FLY")
	if _flight_btn.has_meta("dock_icon"):
		var ico := _flight_btn.get_meta("dock_icon") as TextureRect
		if ico != null:
			ico.texture = load("%s%s" % [PopuhovoTheme.UI_DIR, "icon_action_land.png" if is_flying else "icon_action_fly.png"])
	_set_dock_action_active(_flight_btn, is_flying)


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

	# Update fluffiness label, color & live crystal gauge
	_fluff_label.text = "%d%%" % FluffSystem.fluffiness
	var fluff_title_col := Color(1.0, 0.56, 0.44, 1.0) if is_trepuh else PopuhovoTheme.CREAM_LIGHT
	var fluff_val_col := Color(1.0, 0.62, 0.46, 1.0) if is_trepuh else Color(1.0, 0.86, 0.90, 1.0)
	if _fluff_title != null:
		_fluff_title.add_theme_color_override("font_color", fluff_title_col)
	_fluff_label.add_theme_color_override("font_color", fluff_val_col)
	_fluff_bar.value = float(FluffSystem.fluffiness)
	_fluff_bar.set_mode("warn" if is_trepuh else "fluff")

	# Update crown + Prestige Stars & live crystal gauge
	var prestige_lvl: int = FluffSystem.crown_prestige_level
	var crown_gold_visual: bool = is_gold or prestige_lvl >= 1
	_crown_icon.texture = load("%s%s" % [PopuhovoTheme.UI_DIR, "icon_vital_crown_gold.png" if crown_gold_visual else "icon_vital_crown_silver.png"])
	if _crown_title != null:
		if prestige_lvl >= 1:
			_crown_title.text = "Корона %s ★" % FluffSystem.get_crown_roman_numeral()
			_crown_title.add_theme_color_override("font_color", Color(1.0, 0.91, 0.46, 1.0))
		else:
			_crown_title.text = DataRegistry.loc("HUD_CROWN")
			_crown_title.add_theme_color_override("font_color", Color(1.0, 0.93, 0.60, 1.0) if crown_gold_visual else PopuhovoTheme.CREAM_LIGHT)
	_crown_label.text = "%d%% ★" % FluffSystem.crown_progress if crown_gold_visual else "%d%%" % FluffSystem.crown_progress
	_crown_label.add_theme_color_override("font_color", Color(1.0, 0.93, 0.46, 1.0) if crown_gold_visual else PopuhovoTheme.GOLD_ACCENT)
	_crown_bar.value = float(FluffSystem.crown_progress)
	_crown_bar.set_mode("crown_gold" if crown_gold_visual else "crown_silver")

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

	# Populate paginated 6-slot carved woven berry-basket hotbar (pinned first, then berries, dishes, crafts)
	var page_count: int = FluffSystem.get_hotbar_page_count(6)
	_hotbar_page = clampi(_hotbar_page, 0, page_count - 1)
	var multi_page: bool = page_count > 1
	if _hotbar_prev_btn != null:
		_hotbar_prev_btn.visible = true
		_hotbar_prev_btn.disabled = not multi_page
		_hotbar_prev_btn.modulate = Color.WHITE
		_hotbar_prev_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if multi_page else Control.CURSOR_ARROW
		_hotbar_prev_btn.tooltip_text = (
			"Предыдущая страница корзинки (%d/%d · колёсико мыши)" % [_hotbar_page + 1, page_count]
			if multi_page
			else "Здесь перематываются ягодки, когда их больше 6"
		)
	if _hotbar_next_btn != null:
		_hotbar_next_btn.visible = true
		_hotbar_next_btn.disabled = not multi_page
		_hotbar_next_btn.modulate = Color.WHITE
		_hotbar_next_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if multi_page else Control.CURSOR_ARROW
		_hotbar_next_btn.tooltip_text = (
			"Следующая страница корзинки (%d/%d · колёсико мыши)" % [_hotbar_page + 1, page_count]
			if multi_page
			else "Здесь перематываются ягодки, когда их больше 6"
		)
	if _hotbar_page_lbl != null:
		_hotbar_page_lbl.text = "%d/%d" % [_hotbar_page + 1, page_count]
		_hotbar_page_lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.54, 1.0) if multi_page else Color(0.92, 0.84, 0.66, 0.95))
	if _hotbar_page_pill != null:
		_hotbar_page_pill.visible = true
		_hotbar_page_pill.modulate = Color.WHITE
		_hotbar_page_pill.tooltip_text = (
			"Личные вещи: страница %d из %d\nСтрелки или колёсико — листать\nНажми — открыть «Личные вещи» в Мухвнике [J]" % [_hotbar_page + 1, page_count]
			if multi_page
			else "Личные вещи: страница 1 из 1\nНажми — открыть «Личные вещи» в Мухвнике [J]"
		)

	var hotbar_ids: Array[String] = FluffSystem.get_hotbar_slots(_hotbar_page, 6)
	for i in range(6):
		var item_id: String = hotbar_ids[i] if i < hotbar_ids.size() else ""
		if not item_id.is_empty():
			var count: int = int(FluffSystem.inventory.get(item_id, 0))
			var def: Dictionary = DataRegistry.get_item(item_id)
			var icon_path: String = str(def.get("icon", ""))
			var item_name: String = DataRegistry.loc(str(def.get("name_key", item_id)))
			var is_pinned: bool = FluffSystem.is_hotbar_pinned(item_id)
			var pin_tag: String = "★ " if is_pinned else ""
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
				"Нажми или [%d] — съесть" % (i + 1)
				if (cat == "berry" or cat == "dish")
				else "Нажми или [%d] — съесть / использовать" % (i + 1)
			)
			_slot_item_ids[i] = item_id
			_slot_icons[i].texture = load(icon_path) if ResourceLoader.exists(icon_path) else null
			_slot_icons[i].visible = true
			_slot_counts[i].text = "×%d" % count
			if i < _slot_count_bgs.size():
				_slot_count_bgs[i].visible = true
			if i < _slot_pin_stars.size():
				_slot_pin_stars[i].visible = is_pinned
			_slot_panels[i].add_theme_stylebox_override("panel", _make_dock_slot_style(true))
			_slot_panels[i].tooltip_text = "%s%s (×%d)%s\n%s\nСтрелки или колёсико — листать" % [
				pin_tag, item_name, count, eff_s, action_hint
			]
		else:
			_slot_item_ids[i] = ""
			_slot_icons[i].texture = null
			_slot_icons[i].visible = false
			_slot_counts[i].text = ""
			if i < _slot_count_bgs.size():
				_slot_count_bgs[i].visible = false
			if i < _slot_pin_stars.size():
				_slot_pin_stars[i].visible = false
			_slot_panels[i].add_theme_stylebox_override("panel", _make_dock_slot_style(false))
			_slot_panels[i].tooltip_text = "Пустой кармашек · Нажми, чтобы открыть «Личные вещи» в Мухвнике [J]"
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
				_quest_kicker.text = "★ ОСНОВНАЯ ЦЕЛЬ · ГЛАВА I"
			2:
				_quest_kicker.text = "★ ОСНОВНАЯ ЦЕЛЬ · ГЛАВА II"
			3:
				_quest_kicker.text = "★ ОСНОВНАЯ ЦЕЛЬ · ГЛАВА III"
			4:
				_quest_kicker.text = "★ ОСНОВНАЯ ЦЕЛЬ · ГЛАВА IV"
			5:
				_quest_kicker.text = "★ ОСНОВНАЯ ЦЕЛЬ · ГЛАВА V"
			6:
				_quest_kicker.text = "★ ОСНОВНАЯ ЦЕЛЬ · ГЛАВА VI"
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
				_quest_label.text = "Кто-то пищит в колючках на юго-востоке (иди вниз и вправо)..."
			3:
				_quest_label.text = "Проводи маленькую Снежинку в садик Гнездюха"
			_:
				_quest_label.text = "Снежинка в садике! Поговори с Гнездюхом"
	elif arc == 2:
		if not FluffSystem.has_arc_flag("arc2_swamp_talked"):
			if FluffSystem.get_vn_choice("vn_ep1_gnezdyuh_first_wing").is_empty() and not FluffSystem.has_arc_flag("arc2_swamp_coffee_asked"):
				_quest_label.text = "Поговори с Гнездюхом в его садике (★ Сюжетная беседа)"
			elif not FluffSystem.has_arc_flag("arc2_swamp_coffee_asked"):
				_quest_label.text = "Познакомься с Хозяином Болот у западного барьера (налево от садика)"
			elif FluffSystem.get_item_count("mint_coffee") >= 1:
				_quest_label.text = "Отнеси горячий «Кофе с мятой» Хозяину Болот у западного барьера"
			elif FluffSystem.get_item_count("mint") < 1:
				_quest_label.text = "Сорви свежую мяту у тропинки (0 / 1) для кофе Хозяина Болот"
			else:
				_quest_label.text = "Свари «Кофе с мятой» на печке в садике Гнездюха [E]"
		elif not FluffSystem.has_arc_flag("witness_suetun_done"):
			_quest_label.text = "Поговори с Суетуном у Западного края (Улика 1/5)"
		elif not FluffSystem.is_villager_met("strawberry_popuh") or not FluffSystem.is_villager_met("blueberry_popuh"):
			var rem_friends: Array[String] = []
			if not FluffSystem.is_villager_met("strawberry_popuh"):
				rem_friends.append("Клубничной (южный луг)")
			if not FluffSystem.is_villager_met("blueberry_popuh"):
				rem_friends.append("Черничным (у Кладовой)")
			_quest_label.text = "Расспроси о трепушащихся малышах: %s" % " и ".join(rem_friends)
		elif not FluffSystem.has_arc_flag("arc2_visited"):
			_quest_label.text = "Перелети на Хрустальный берег через восточную арку"
		elif not FluffSystem.has_arc_flag("arc2_mint_talked"):
			_quest_label.text = "Поговори с Дождинкой на Хрустальном берегу"
		elif not FluffSystem.has_arc_flag("witness_rain_done"):
			_quest_label.text = "Выслушай Дождинку у берега (Улика 2/5)"
		else:
			_quest_label.text = "Послушай звон Поющих кристаллов [E]"
	elif arc == 3:
		if FluffSystem.has_arc_flag("witness_bramble_done") and not FluffSystem.has_arc_flag("healer_seed_checked"):
			_quest_label.text = "Покажи семя Хмари Лечебному попуху"
		elif not FluffSystem.has_arc_flag("arc3_visited"):
			_quest_label.text = "Перелети в Терновую чащу через юго-восточную арку"
		elif not FluffSystem.has_arc_flag("arc3_trepuh_talked"):
			_quest_label.text = "Познакомься с местными трепухами или Ягодкой"
		elif not FluffSystem.has_arc_flag("witness_bramble_done"):
			_quest_label.text = "Поговори с Терновым попухом об игле и Хмари (Улика 3/5)"
		else:
			_quest_label.text = "Позвони в терновый колокольчик на северной поляне [E]"
	elif arc == 4:
		if FluffSystem.has_arc_flag("witness_marsh_done") and not FluffSystem.has_arc_flag("swamp_cornelius_revealed"):
			_quest_label.text = "Покажи обрывок чертежа Хозяину Болот"
		elif not FluffSystem.has_arc_flag("arc4_visited"):
			_quest_label.text = "Перелети на Волшебные болота через северо-восточную арку"
		elif not FluffSystem.has_arc_flag("arc4_keeper_talked"):
			_quest_label.text = "Поговори с Хранителем болот за дощатым мостиком"
		elif not FluffSystem.has_arc_flag("witness_marsh_done"):
			_quest_label.text = "Выслушай Хранителя болот у дальней гати (Улика 4/5)"
		else:
			_quest_label.text = "Зажги древнее Сердце Ивы [E]"
	elif arc == 5:
		if not FluffSystem.has_arc_flag("arc5_visited"):
			_quest_label.text = "Перелети на Северные вершины через Ледяную арку на севере"
		elif not FluffSystem.has_arc_flag("arc5_elder_talked"):
			_quest_label.text = "Поговори со Старейшиной или Снежиками за озером"
		elif not FluffSystem.has_arc_flag("witness_aurora_done"):
			_quest_label.text = "Выслушай Сияющую Снежинку о северной облаве (Улика 5/5)"
		else:
			_quest_label.text = "Зажги Маяк Северного сияния [E]"
	elif arc == 6:
		if FluffSystem.get_barrier_clues_found_count() >= 5 and not FluffSystem.has_arc_flag("larn_cornelius_deduced"):
			_quest_label.text = "Покажи все 5 улик Дракону Ларну"
		elif FluffSystem.has_arc_flag("larn_cornelius_deduced") and not FluffSystem.has_arc_flag("barrier_finale_done"):
			_quest_label.text = "Лети к Западному Барьеру: останови замысел Корнелия!"
		elif FluffSystem.has_arc_flag("barrier_finale_done") and not FluffSystem.has_arc_flag("arc6_trial_done"):
			_quest_label.text = "Заверши Пироговый суд Хозяина Болот"
		elif not FluffSystem.has_arc_flag("arc6_visited"):
			_quest_label.text = "Войди в Проход Ларна на западной поляне"
		elif not FluffSystem.has_arc_flag("arc6_trepuhokos_done"):
			_quest_label.text = "Отмой загадочного Трепухокоса на столе Оци"
		elif not FluffSystem.has_arc_flag("arc6_mirror_called"):
			_quest_label.text = "Позвони в Попухово по зеркальцу Оци"
		elif not FluffSystem.has_arc_flag("arc6_trial_done"):
			_quest_label.text = "Заверши Пироговый суд Хозяина Болот"
		else:
			_quest_label.text = "Замысел Корнелия остановлен! Празднуй победу в Попухово!"
	else:
		if FluffSystem.get_barrier_clues_found_count() >= 5 and not FluffSystem.has_arc_flag("larn_cornelius_deduced"):
			_quest_label.text = "Покажи все 5 улик Дракону Ларну"
		elif FluffSystem.has_arc_flag("larn_cornelius_deduced") and not FluffSystem.has_arc_flag("barrier_finale_done"):
			_quest_label.text = "Лети к Западному Барьеру: останови замысел Корнелия!"
		elif FluffSystem.has_arc_flag("barrier_finale_done") and not FluffSystem.has_arc_flag("arc6_trial_done"):
			_quest_label.text = "Заверши Пироговый суд Хозяина Болот"
		elif FluffSystem.is_gold_crown():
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
	_sync_left_status_pills_pos()


func _sync_left_status_pills_pos() -> void:
	var base_x: float = _hero_wrap.position.x if _hero_wrap != null else 10.0
	var next_y: float = 182.0
	if _quest_panel != null and _quest_panel.visible:
		next_y = _quest_panel.position.y + maxf(54.0, _quest_panel.size.y) + 6.0
	elif _hero_wrap != null:
		var wrap_h: float = maxf(_hero_wrap.size.y, _hero_wrap.custom_minimum_size.y)
		next_y = _hero_wrap.position.y + wrap_h + 6.0
	if _bio_status_row != null and _bio_status_row.visible:
		_bio_status_row.position = Vector2(base_x, roundf(next_y))
		var bio_h: float = maxf(_bio_status_row.size.y, _bio_status_row.get_combined_minimum_size().y)
		next_y += maxf(28.0, bio_h) + 5.0
	if _sandbox_buff_pill != null and _sandbox_buff_pill.visible:
		_sandbox_buff_pill.position = Vector2(base_x, roundf(next_y))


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
	var clean := text.strip_edges()
	if clean.begins_with("[") and clean.find("]") > 1 and clean.find("]") <= 7:
		var close_idx := clean.find("]")
		var ktxt := clean.substr(1, close_idx - 1).strip_edges()
		var rest := clean.substr(close_idx + 1).strip_edges()
		if _prompt_key_badge != null and _prompt_key_label != null:
			_prompt_key_label.text = ktxt
			_prompt_key_badge.visible = true
		_prompt_label.text = rest
	else:
		if _prompt_key_badge != null:
			_prompt_key_badge.visible = false
		_prompt_label.text = clean
	_prompt_panel.visible = show
	_refresh_slot_hover_tag()


func _is_sandbox_toybar_open() -> bool:
	var p := get_parent()
	if p == null:
		return false
	var toybar := p.get_node_or_null("SandboxToybarOverlay")
	return toybar != null and toybar is CanvasItem and (toybar as CanvasItem).visible


func set_fluff_combo_banner(mult: int, streak: int, time_ratio: float) -> void:
	if _combo_pill == null or _combo_label == null:
		return
	if mult <= 1 or streak < 2 or time_ratio <= 0.01:
		_combo_pill.visible = false
		return
	var title := "★ ПУШИСТЫЙ ПОТОК ×%d · серия %d" % [mult, streak]
	if mult >= 5:
		title = "★ КОРОЛЕВСКИЙ ПОТОК ×%d! · серия %d" % [mult, streak]
	_combo_label.text = title
	_combo_pill.visible = true


func _on_dialogue_requested(_id: String, _npc: Node) -> void:
	_dialogue_open = true
	_prompt_panel.visible = false
	if _slot_hover_pill != null:
		_slot_hover_pill.visible = false
	_bottom_bar.visible = false


func _on_dialogue_closed() -> void:
	_dialogue_open = false
	_bottom_bar.visible = true


func _on_toast(text: String) -> void:
	if text.is_empty() or _ui_locked or _is_travel_open():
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
	if (traveling or _ui_locked) and _toast_panel != null and _toast_panel.visible:
		_toast_panel.visible = false
		_toast_timer = 0.0
	var active_p := _get_active_player()
	if active_p != null:
		var flying_state := 1 if bool(active_p.get("is_flying")) else 0
		if flying_state != _last_flying:
			_sync_flight_button(flying_state == 1)
	var sb_open := 1 if _is_sandbox_toybar_open() else 0
	if sb_open != _last_sandbox_open:
		_last_sandbox_open = sb_open
		_set_dock_action_active(_sandbox_btn, sb_open == 1)
	if _combo_pill != null and _combo_pill.visible:
		_combo_pulse_t += delta
		var cp: float = 0.96 + 0.04 * sin(_combo_pulse_t * 6.0)
		_combo_pill.modulate = Color(1.0, cp, 0.88 + 0.12 * cp, 1.0)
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
	_sync_mw7_quick_bar()


func _on_hud_calendar_event_changed(_e: String) -> void:
	_sync_calendar_btn()
	_sync_mail_btn()
	_sync_gazette_and_buttons()
	_sync_mw7_quick_bar()


func _on_hud_birthday_celebrated(_sp: String, _is_player: bool) -> void:
	_sync_calendar_btn()
	_sync_mail_btn()


func _on_hud_mailbox_requested() -> void:
	_sync_mail_btn()


func _on_hud_ui_modal_changed(is_blocking: bool) -> void:
	_ui_locked = is_blocking
	if is_blocking:
		set_menu_drawer_open(false, true)
		if _toast_panel != null:
			_toast_panel.visible = false
		_toast_timer = 0.0
		for i in range(_slot_hovered.size()):
			_slot_hovered[i] = false
			_apply_slot_hover_visual(i)
	_sync_mail_btn()
	_sync_gazette_and_buttons()
	_sync_mw7_quick_bar()


func _on_menu_toggle_pressed() -> void:
	AudioSystem.play_ui_click()
	if not _menu_drawer_open and _controls_help_panel != null:
		_controls_help_panel.visible = false
	set_menu_drawer_open(not _menu_drawer_open, false)


func set_menu_drawer_open(open: bool, instant: bool = false) -> void:
	_menu_drawer_open = open
	if _menu_toggle_btn != null:
		var lbl: String = "Свернуть ▴" if open else "Разделы ▾"
		PopuhovoTheme.set_hud_pill_content(_menu_toggle_btn, lbl, "res://assets/original/icons/icon_larn_storybook.png")
		if _menu_toggle_btn.has_meta("pill_label"):
			var mt_v: Variant = _menu_toggle_btn.get_meta("pill_label")
			if mt_v is Label:
				var mt_l := mt_v as Label
				mt_l.add_theme_color_override("font_color", PopuhovoTheme.GOLD_ACCENT)
				mt_l.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.94))
				mt_l.add_theme_constant_override("outline_size", 1)
	if _menu_drawer == null:
		return
	if _menu_drawer_tween != null and is_instance_valid(_menu_drawer_tween):
		_menu_drawer_tween.kill()
	if _clock_card != null:
		_clock_card.offset_bottom = 312.0 if open else 158.0
	if instant:
		_menu_drawer.visible = open
		_menu_drawer.modulate.a = 1.0 if open else 0.0
		_menu_drawer.position = Vector2(0.0, 152.0 if open else 142.0)
		_sync_menu_toggle_dot()
		return
	if open:
		_menu_drawer.visible = true
		_menu_drawer.position = Vector2(0.0, 142.0)
		_menu_drawer.modulate.a = 0.0
		_menu_drawer_tween = create_tween()
		_menu_drawer_tween.set_parallel(true)
		_menu_drawer_tween.tween_property(_menu_drawer, "position:y", 152.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_menu_drawer_tween.tween_property(_menu_drawer, "modulate:a", 1.0, 0.15)
	else:
		_menu_drawer_tween = create_tween()
		_menu_drawer_tween.set_parallel(true)
		_menu_drawer_tween.tween_property(_menu_drawer, "position:y", 142.0, 0.13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		_menu_drawer_tween.tween_property(_menu_drawer, "modulate:a", 0.0, 0.12)
		_menu_drawer_tween.chain().tween_callback(func() -> void:
			if _menu_drawer != null and not _menu_drawer_open:
				_menu_drawer.visible = false
		)
	_sync_menu_toggle_dot()


func _sync_menu_toggle_dot() -> void:
	if _menu_toggle_dot == null:
		return
	if _menu_drawer_open:
		_menu_toggle_dot.visible = false
		return
	var has_alert: bool = _has_gazette_attention() or (
		FluffSystem.is_feature_unlocked("museum")
		and FluffSystem.get_museum_donatable_entries().size() > 0
	)
	if not has_alert and FluffSystem.is_feature_unlocked("upgrades"):
		for bid in ["bakery", "pond", "greenhouse", "plaza"]:
			if FluffSystem.can_upgrade_village_building(bid):
				has_alert = true
				break
	_menu_toggle_dot.visible = has_alert


func _on_hud_game_reset() -> void:
	_hotbar_page = 0
	_refresh()
	_sync_weather_btn()
	_sync_season_btn()
	_sync_calendar_btn()
	_sync_mail_btn()
	_sync_gazette_and_buttons()
	_sync_mw7_quick_bar()
	_sync_onboarding_hud()


func _on_controls_help_toggle_pressed() -> void:
	if _controls_help_panel == null:
		return
	var next_vis: bool = not _controls_help_panel.visible
	if next_vis and _menu_drawer_open:
		set_menu_drawer_open(false, true)
	_controls_help_panel.visible = next_vis
	_sync_controls_help_text()


func _sync_controls_help_text() -> void:
	if _controls_help_body == null:
		return
	var lines: Array[String] = [
		"• WASD / стрелки — ходить",
		"• E — поговорить, войти или собрать",
		"• F — взлететь и опуститься",
		"• Esc — пауза и сохранение",
	]
	if FluffSystem.is_feature_unlocked("hotbar"):
		lines.append("• 1–6 — скушать ягодку или угощение")
		lines.append("• R — причесаться · Z — вздремнуть")
	if FluffSystem.is_feature_unlocked("journal"):
		lines.append("• Пробел — позвать «Пи!»")
		if FluffSystem.is_feature_unlocked("valley_map"):
			lines.append("• J — Мухвник (вещи, задания, главы и карта)")
		else:
			lines.append("• J — Мухвник (личные вещи, задания и главы)")
	if FluffSystem.is_feature_unlocked("nest_build"):
		lines.append("• B — Обустройство гнёздышка и дворика")
	if FluffSystem.is_feature_unlocked("sandbox"):
		lines.append("• V — Песочница и игрушки")
	_controls_help_body.text = "\n".join(lines)


func _sync_onboarding_hud() -> void:
	var needs_open: bool = FluffSystem.is_feature_unlocked("needs_bars")
	if _needs_row != null:
		_needs_row.visible = needs_open
	if _hero_wrap != null:
		var target_h: float = 170.0 if needs_open else 128.0
		_hero_wrap.custom_minimum_size = Vector2(392, target_h)
		_hero_wrap.size = Vector2(392, target_h)

	if _journal_btn != null:
		var j_open: bool = FluffSystem.is_feature_unlocked("journal")
		_journal_btn.visible = j_open
		var row_full: bool = FluffSystem.is_feature_unlocked("mail")
		_journal_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL if row_full else Control.SIZE_SHRINK_END
	if _mail_wrap != null:
		_mail_wrap.visible = FluffSystem.is_feature_unlocked("mail")
	if _buttons_pill != null:
		_buttons_pill.visible = FluffSystem.is_feature_unlocked("buttons")
	if _menu_wrap != null:
		var drawer_ok: bool = FluffSystem.is_feature_unlocked("menu_drawer")
		_menu_wrap.visible = drawer_ok
		if not drawer_ok and _menu_drawer_open:
			set_menu_drawer_open(false, true)
	if _controls_help_btn != null:
		_controls_help_btn.visible = true

	# Drawer buttons & rows
	if _calendar_btn != null:
		_calendar_btn.visible = FluffSystem.is_feature_unlocked("calendar")
	if _gazette_wrap != null:
		_gazette_wrap.visible = FluffSystem.is_feature_unlocked("gazette")
	if _album_btn != null:
		_album_btn.visible = FluffSystem.is_feature_unlocked("album")
	if _photo_btn != null:
		_photo_btn.visible = FluffSystem.is_feature_unlocked("photo")
	if _lore_btn != null:
		_lore_btn.visible = FluffSystem.is_feature_unlocked("lore")
	if _music_btn != null:
		_music_btn.visible = FluffSystem.is_feature_unlocked("music_box")
	if _games_hub_btn != null:
		_games_hub_btn.visible = FluffSystem.is_feature_unlocked("minigames_hub")
	if _catch_trepuh_btn != null:
		_catch_trepuh_btn.visible = FluffSystem.is_feature_unlocked("catch_trepuh")
	if _culinary_btn != null:
		_culinary_btn.visible = FluffSystem.is_feature_unlocked("culinary")
	if _fair_btn != null:
		_fair_btn.visible = FluffSystem.is_feature_unlocked("fair")
	if _upgrades_btn != null:
		_upgrades_btn.visible = FluffSystem.is_feature_unlocked("upgrades")
	if _museum_btn != null:
		_museum_btn.visible = FluffSystem.is_feature_unlocked("museum")
	if _flock_btn != null:
		_flock_btn.visible = FluffSystem.is_feature_unlocked("flock")
	if _don_btn != null:
		_don_btn.visible = FluffSystem.is_feature_unlocked("don")
	if _mischief_btn != null:
		_mischief_btn.visible = FluffSystem.is_feature_unlocked("mischief")
	if _lilac_btn != null:
		_lilac_btn.visible = FluffSystem.is_feature_unlocked("lilac")
	if _rose_btn != null:
		_rose_btn.visible = FluffSystem.is_feature_unlocked("rose_kingdom")

	if _drawer_row_core != null:
		_drawer_row_core.visible = (
			(_gazette_wrap != null and _gazette_wrap.visible)
			or (_album_btn != null and _album_btn.visible)
			or (_photo_btn != null and _photo_btn.visible)
			or (_lore_btn != null and _lore_btn.visible)
			or (_music_btn != null and _music_btn.visible)
		)
	if _drawer_row_mw7 != null:
		_drawer_row_mw7.visible = (
			(_culinary_btn != null and _culinary_btn.visible)
			or (_fair_btn != null and _fair_btn.visible)
			or (_upgrades_btn != null and _upgrades_btn.visible)
		)
	if _drawer_row_mw8 != null:
		_drawer_row_mw8.visible = (
			(_museum_btn != null and _museum_btn.visible)
			or (_flock_btn != null and _flock_btn.visible)
			or (_don_btn != null and _don_btn.visible)
		)
	if _drawer_row_mw9 != null:
		_drawer_row_mw9.visible = (
			(_mischief_btn != null and _mischief_btn.visible)
			or (_lilac_btn != null and _lilac_btn.visible)
			or (_rose_btn != null and _rose_btn.visible)
		)
	if _drawer_row_games != null:
		_drawer_row_games.visible = (
			(_games_hub_btn != null and _games_hub_btn.visible)
			or (_catch_trepuh_btn != null and _catch_trepuh_btn.visible)
		)
	_sync_gazette_and_buttons()

	# Bottom dock — Flight [F] stays visible from stage 0 per user request!
	if _flight_btn != null:
		_flight_btn.visible = true
	if _puff_btn != null:
		_puff_btn.visible = FluffSystem.is_feature_unlocked("puff_action")
	if _groom_btn != null:
		_groom_btn.visible = FluffSystem.is_feature_unlocked("groom_action")
	if _nap_btn != null:
		_nap_btn.visible = FluffSystem.is_feature_unlocked("nap_action")
	if _sandbox_btn != null:
		_sandbox_btn.visible = FluffSystem.is_feature_unlocked("sandbox")
		_sandbox_btn.tooltip_text = _get_sandbox_btn_tooltip()
	var hotbar_open: bool = FluffSystem.is_feature_unlocked("hotbar")
	if _hotbar_hbox != null:
		_hotbar_hbox.visible = hotbar_open
	if _crest_divider != null:
		_crest_divider.visible = hotbar_open
	if _stage0_hint_lbl != null:
		_stage0_hint_lbl.visible = not hotbar_open
	if _bottom_bar != null:
		_bottom_bar.reset_size()

	_sync_controls_help_text()
	_refresh_story_objective()
	call_deferred("_sync_quest_pill_pos")


func _get_sandbox_btn_tooltip() -> String:
	if FluffSystem.is_feature_unlocked("nest_build"):
		return "Песочница: стройка [B], пикник, клубок, пузыри и свирель [Q]"
	return "Песочница: пикник, клубок, пузыри и свирель [Q]"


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
	_sync_onboarding_hud()


func _on_hud_story_arc_changed(_a: int, _c: int) -> void:
	_sync_onboarding_hud()


func _on_hud_villager_met(_villager_id: String) -> void:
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


func _on_hud_flock_changed(_flock_ids: Array) -> void:
	_sync_mw7_quick_bar()


func _on_hud_village_upgrade_changed(_bid: String, _lvl: int) -> void:
	_sync_mw7_quick_bar()


func _sync_mw7_quick_bar() -> void:
	if _flock_btn != null:
		var cnt: int = FluffSystem.companion_flock.size()
		var max_sz: int = FluffSystem.get_companion_flock_max_size()
		PopuhovoTheme.set_hud_pill_content(_flock_btn, "Стайка %d/%d" % [cnt, max_sz], "%sicon_action_puff.png" % PopuhovoTheme.UI_DIR)
	if _museum_btn != null:
		var don_cnt: int = FluffSystem.get_museum_donatable_entries().size()
		var mlbl: String = "Зал ★+%d" % don_cnt if don_cnt > 0 else "Зал Чудес"
		PopuhovoTheme.set_hud_pill_content(_museum_btn, mlbl, "res://assets/original/icons/treasure_star_dust.png")
	if _upgrades_btn != null:
		var can_any: bool = false
		for bid in ["bakery", "pond", "greenhouse", "plaza"]:
			if FluffSystem.can_upgrade_village_building(bid):
				can_any = true
				break
		PopuhovoTheme.set_hud_pill_content(_upgrades_btn, "Развитие ★" if can_any else "Развитие", "%sicon_hud_crown_gold.png" % PopuhovoTheme.UI_DIR)
	_sync_menu_toggle_dot()


func _has_gazette_attention() -> bool:
	if FluffSystem.is_feature_unlocked("gazette"):
		for ord: Dictionary in FluffSystem.daily_orders:
			if not bool(ord.get("completed", false)):
				return true
	if FluffSystem.is_feature_unlocked("nursery"):
		var baby: Dictionary = FluffSystem.active_baby
		if not baby.is_empty():
			var today: int = TimeSystem.total_days
			if int(baby.get("fed_day", -1)) != today or int(baby.get("fluffed_day", -1)) != today or int(baby.get("played_day", -1)) != today:
				return true
	return false


func _sync_gazette_and_buttons() -> void:
	var rb_count: int = FluffSystem.rainbow_buttons
	var gaz_open: bool = FluffSystem.is_feature_unlocked("gazette")
	if _buttons_pill != null:
		PopuhovoTheme.set_hud_pill_content(_buttons_pill, str(rb_count))
		_buttons_pill.tooltip_text = (
			"Радужные пуговки: %d · Открыть Вестник Попухово [N]" % rb_count
			if gaz_open
			else "Радужные пуговки: %d · Награда за задания и мини-игры Попухово" % rb_count
		)
	if _gazette_dot != null:
		var needs_att: bool = _has_gazette_attention()
		_gazette_dot.visible = needs_att
		if not needs_att:
			_gazette_dot.scale = Vector2.ONE
			_gazette_dot.modulate = Color.WHITE
	if _gazette_btn != null:
		var parts: Array[String] = ["Вестник Попухово и поручения дня"]
		if FluffSystem.is_feature_unlocked("nursery"):
			parts.append("Детский сад")
		if FluffSystem.is_feature_unlocked("almanac"):
			parts.append("Летопись Года")
		var att_note: String = "\n★ Есть невыполненные поручения или малыш ждёт заботы!" if (_gazette_dot != null and _gazette_dot.visible) else ""
		_gazette_btn.tooltip_text = "%s [N]%s" % [", ".join(parts), att_note]
	_sync_menu_toggle_dot()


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


class RoyalVitalGauge:
	extends Control

	var value: float = 85.0
	var _display_val: float = 85.0
	var _mode: String = "fluff"
	var _t: float = 0.0
	var _frame_tex: Texture2D

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_frame_tex = load("%sui_vital_gauge_frame.png" % PopuhovoTheme.UI_DIR)

	func set_mode(m: String) -> void:
		if _mode != m:
			_mode = m
			queue_redraw()

	func set_value_instant(v: float) -> void:
		value = clampf(v, 0.0, 100.0)
		_display_val = value
		queue_redraw()

	func _process(delta: float) -> void:
		_t += delta
		var target := clampf(value, 0.0, 100.0)
		if absf(_display_val - target) > 0.05:
			_display_val = lerpf(_display_val, target, clampf(delta * 8.5, 0.0, 1.0))
		else:
			_display_val = target
		queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var inner_x := 8.0
		var inner_y := 5.0
		var inner_w := maxf(4.0, w - 16.0)
		var inner_h := maxf(4.0, h - 10.0)

		# 1. Deep velvet-espresso recessed glass trough
		draw_rect(Rect2(inner_x, inner_y, inner_w, inner_h), Color(0.12, 0.05, 0.03, 1.0))
		draw_rect(Rect2(inner_x, inner_y, inner_w, 2.0), Color(0.07, 0.03, 0.01, 0.92))
		draw_rect(Rect2(inner_x, inner_y + inner_h - 1.0, inner_w, 1.0), Color(0.24, 0.13, 0.07, 0.80))

		# Subtle engraved quarter-segment tick grooves inside empty trough
		for q in [0.25, 0.50, 0.75]:
			var qx := floorf(inner_x + inner_w * float(q))
			draw_line(Vector2(qx, inner_y + 1.0), Vector2(qx, inner_y + inner_h - 1.0), Color(0.32, 0.19, 0.10, 0.45), 1.0)

		# 2. Live 16-bit Multi-Band Crystal Fill
		var frac := clampf(_display_val / 100.0, 0.0, 1.0)
		var fill_w := floorf(inner_w * frac)
		if fill_w >= 2.0:
			var c_spec: Color
			var c_hi: Color
			var c_core: Color
			var c_deep: Color
			var c_tip: Color
			var pulse_spd: float = 2.4
			match _mode:
				"warn":
					var wp := 0.5 + 0.5 * sin(_t * 6.0)
					c_spec = Color(1.0, 0.88, 0.68, 1.0)
					c_hi = Color(1.0, 0.54 + 0.18 * wp, 0.28, 1.0)
					c_core = Color(0.88, 0.24 + 0.10 * wp, 0.16, 1.0)
					c_deep = Color(0.56, 0.10, 0.08, 1.0)
					c_tip = Color(1.0, 0.92, 0.64, 1.0)
					pulse_spd = 4.6
				"crown_gold":
					c_spec = Color(1.0, 0.99, 0.84, 1.0)
					c_hi = Color(1.0, 0.88, 0.34, 1.0)
					c_core = Color(0.92, 0.64, 0.12, 1.0)
					c_deep = Color(0.62, 0.36, 0.06, 1.0)
					c_tip = Color(1.0, 0.99, 0.82, 1.0)
					pulse_spd = 3.2
				"crown_silver":
					c_spec = Color(1.0, 0.95, 0.72, 1.0)
					c_hi = Color(0.99, 0.78, 0.30, 1.0)
					c_core = Color(0.86, 0.54, 0.14, 1.0)
					c_deep = Color(0.56, 0.30, 0.07, 1.0)
					c_tip = Color(1.0, 0.94, 0.68, 1.0)
				_:
					# "fluff": lush radiant rose-berry & cream fluff crystal
					c_spec = Color(1.0, 0.91, 0.94, 1.0)
					c_hi = Color(1.0, 0.66, 0.75, 1.0)
					c_core = Color(0.91, 0.42, 0.54, 1.0)
					c_deep = Color(0.64, 0.21, 0.33, 1.0)
					c_tip = Color(1.0, 0.95, 0.96, 1.0)

			# Core + bottom depth + glossy top highlight bands
			draw_rect(Rect2(inner_x, inner_y, fill_w, inner_h), c_core)
			draw_rect(Rect2(inner_x, inner_y, fill_w, 3.0), c_hi)
			draw_rect(Rect2(inner_x, inner_y + 1.0, fill_w, 1.0), c_spec)
			draw_rect(Rect2(inner_x, inner_y + inner_h - 2.0, fill_w, 2.0), c_deep)

			# Subtle diagonal moving crystal sheen wave
			var sheen_x := fmod(_t * 42.0 * (pulse_spd / 2.4), inner_w + 48.0) - 24.0
			for sx in range(int(maxf(0.0, sheen_x)), int(minf(fill_w, sheen_x + 14.0))):
				var dist_c := absf(float(sx) - (sheen_x + 7.0)) / 7.0
				var sa := (1.0 - dist_c) * 0.34
				draw_rect(Rect2(inner_x + float(sx), inner_y, 1.0, inner_h - 1.0), Color(1.0, 0.98, 0.88, sa))

			# Subtle jewel-cut segment glints over filled portion at 25/50/75%
			for q in [0.25, 0.50, 0.75]:
				var qx := floorf(inner_x + inner_w * float(q))
				if qx < inner_x + fill_w - 2.0:
					draw_line(Vector2(qx, inner_y), Vector2(qx, inner_y + inner_h), Color(0.28, 0.12, 0.06, 0.32), 1.0)
					draw_line(Vector2(qx + 1.0, inner_y), Vector2(qx + 1.0, inner_y + 3.0), Color(1.0, 0.97, 0.88, 0.35), 1.0)

			# Twinkling tiny motes drifting along the glowing fill
			for mi in range(3):
				var mx := fmod(float(mi) * 63.0 + _t * (12.0 + float(mi) * 4.0), maxf(8.0, fill_w - 4.0))
				var my := inner_y + 2.0 + float((mi * 3) % int(maxf(3.0, inner_h - 3.0)))
				var ma := 0.35 + 0.55 * (0.5 + 0.5 * sin(_t * 4.8 + float(mi) * 2.1))
				draw_rect(Rect2(floorf(inner_x + mx), floorf(my), 2.0, 2.0), Color(1.0, 0.98, 0.90, ma))

			# Luminous crystal edge highlight bead at exact fill tip
			if fill_w < inner_w - 1.0:
				var tip_x := inner_x + fill_w - 2.0
				draw_rect(Rect2(tip_x, inner_y, 2.0, inner_h), c_tip)
				draw_rect(Rect2(tip_x + 2.0, inner_y, 1.0, inner_h), Color(0.10, 0.04, 0.02, 0.70))

		# 3. Sculpted Antique-Brass Finial Bezel Frame drawn crisply on top
		if _frame_tex != null:
			draw_texture_rect(_frame_tex, Rect2(Vector2.ZERO, size), false)
