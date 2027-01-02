class_name PuhVestnikModal
extends Control

## Living 16-bit fairytale broadsheet newspaper modal («Попух-Вестник»).
## Features an aged newsprint masthead with espresso double-rules, archive navigation,
## Suetun's front-page lead story + contextual 16-bit pixel illustration,
## Vnimun's analytical village fact-check, Veseluh's comic gossip corner,
## and a bottom ticker strip of recent player deeds + upcoming calendar reminder.

const ICON_NEWSPAPER := "res://assets/original/icons/icon_newspaper_vestnik.png"
const ICON_GAZETTE_FALLBACK := "res://assets/original/icons/icon_puh_gazette.png"
const ICON_COUNCIL_GAVEL := "res://assets/original/icons/icon_council_gavel.png"
const ICON_PUHTESTAT := "res://assets/original/icons/icon_puhtestat.png"
const ICON_FLUFF_COMB := "res://assets/original/icons/craft_fluff_comb.png"
const ICON_CROWN_GOLD := "res://assets/original/ui/icon_crown_gold.png"
const ICON_BIRTHDAY_CAKE := "res://assets/original/icons/birthday_cake.png"
const ICON_THEATER_POSTER := "res://assets/original/icons/icon_theater_poster.png"

const PATH_ICONS: Dictionary = {
	"care": "res://assets/original/icons/heart_candied_berry.png",
	"mischief": "res://assets/original/icons/treasure_star_dust.png",
	"wisdom": "res://assets/original/icons/icon_larn_storybook.png",
}

const SEASON_ICONS: Dictionary = {
	"spring": "res://assets/original/ui/icon_season_spring.png",
	"summer": "res://assets/original/ui/icon_season_summer.png",
	"autumn": "res://assets/original/ui/icon_season_autumn.png",
	"winter": "res://assets/original/ui/icon_season_winter.png",
}

const WEATHER_ICONS: Dictionary = {
	"clear": "res://assets/original/ui/icon_weather_clear.png",
	"mushroom_rain": "res://assets/original/ui/icon_weather_mushroom_rain.png",
	"mist": "res://assets/original/ui/icon_weather_mist.png",
	"starfall": "res://assets/original/ui/icon_weather_starfall.png",
}

const WEATHER_TITLES: Dictionary = {
	"clear": "Ясно",
	"mushroom_rain": "Грибной дождь",
	"mist": "Мягкий туман",
	"starfall": "Звездопад",
}

const SEASON_TITLES: Dictionary = {
	"spring": "Весна",
	"summer": "Лето",
	"autumn": "Осень",
	"winter": "Зима",
}

const VESELUH_COMIC_SNIPPETS: Array[String] = [
	"Говорят, Дракон Ларн три часа читал Оци трактат об этикете, а Оци всё это время прикидывал, поместится ли на драконьем хвосте ещё один ягодный пирог!",
	"Сорока-модница примерила к своему гнезду три пуговки и колокольчик — теперь её ветка звенит громче оркестра на Театральной!",
	"Древний Пух-пух у Барьера поклялся, что не любит сладости, но его усы подозрительно пахнут брусничным пирогом из Пекарни в дупле!",
	"Редакция провела эксперимент с горячим беляшом: из десяти добровольцев девять надкусили его ещё до поворота к пруду, а десятый просто забыл, куда шёл!",
	"Оци уверяет, что на его голове идеальный климат для королевских гостей — Ларн лишь качает головой и прячет в крыле запасную подушечку.",
	"По слухам, Сорока-модница открыла тайный клуб ценителей сырных ломтиков: вход строго по блестящей пуговке и с чистым пухом!",
]

const BASE_MODAL_SIZE := Vector2(1040.0, 652.0)

const NEWSPRINT_BG := Color(0.97, 0.93, 0.83, 0.99)
const NEWSPRINT_CARD_BG := Color(0.99, 0.96, 0.89, 0.99)
const NEWSPRINT_RULE := Color(0.23, 0.14, 0.08, 0.92)
const NEWSPRINT_SUBRULE := Color(0.49, 0.34, 0.21, 0.65)
const NEWSPRINT_INK := Color(0.14, 0.07, 0.03, 1.0)
const NEWSPRINT_MUTED := Color(0.36, 0.23, 0.14, 1.0)
const NEWSPRINT_CRIMSON := Color(0.56, 0.15, 0.11, 1.0)

var _scrim: ColorRect
var _frame: PanelContainer
var _sheet_root: VBoxContainer

var _issue_badge_lbl: Label
var _season_ico: TextureRect
var _weather_ico: TextureRect
var _meta_ribbon_lbl: Label

var _prev_btn: Button
var _next_btn: Button
var _nav_counter_lbl: Label
var _fresh_btn: Button
var _fresh_flash_lbl: Label

var _lead_headline_lbl: Label
var _lead_illus_medallion: PanelContainer
var _lead_illus_rect: TextureRect
var _lead_illus_caption_lbl: Label
var _lead_scroll: ScrollContainer
var _lead_body_lbl: Label
var _lead_decree_box: PanelContainer
var _lead_decree_lbl: Label
var _suetun_quote_lbl: Label
var _edition_stats_lbl: Label

var _vnimun_scroll: ScrollContainer
var _vnimun_path_ico: TextureRect
var _vnimun_path_lbl: Label
var _vnimun_decrees_lbl: Label
var _vnimun_school_lbl: Label
var _vnimun_village_lbl: Label
var _vnimun_note_lbl: Label

var _veseluh_scroll: ScrollContainer
var _veseluh_joke_lbl: Label
var _veseluh_extra_lbl: Label

var _deeds_grid: GridContainer
var _cal_ico: TextureRect
var _cal_eyebrow_lbl: Label
var _cal_title_lbl: Label
var _cal_sub_lbl: Label

var _current_issue_idx: int = -1
var _flash_tween: Tween


func _init() -> void:
	name = "PuhVestnikModal"


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()

	if not EventBus.newspaper_requested.is_connected(_on_newspaper_requested):
		EventBus.newspaper_requested.connect(_on_newspaper_requested)
	if not EventBus.newspaper_published.is_connected(_on_newspaper_published):
		EventBus.newspaper_published.connect(_on_newspaper_published)
	if not EventBus.council_decree_passed.is_connected(_on_world_news_updated):
		EventBus.council_decree_passed.connect(_on_world_news_updated)
	if not EventBus.day_changed.is_connected(_on_day_changed):
		EventBus.day_changed.connect(_on_day_changed)
	if not EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.connect(close_modal)
	if not EventBus.game_loaded.is_connected(_on_game_state_reset):
		EventBus.game_loaded.connect(_on_game_state_reset)
	if not EventBus.new_game_started.is_connected(_on_game_state_reset):
		EventBus.new_game_started.connect(_on_game_state_reset)

	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_sync_layout):
		vp.size_changed.connect(_sync_layout)
	if not resized.is_connected(_sync_layout):
		resized.connect(_sync_layout)
	call_deferred("_sync_layout")


func _exit_tree() -> void:
	if EventBus.newspaper_requested.is_connected(_on_newspaper_requested):
		EventBus.newspaper_requested.disconnect(_on_newspaper_requested)
	if EventBus.newspaper_published.is_connected(_on_newspaper_published):
		EventBus.newspaper_published.disconnect(_on_newspaper_published)
	if EventBus.council_decree_passed.is_connected(_on_world_news_updated):
		EventBus.council_decree_passed.disconnect(_on_world_news_updated)
	if EventBus.day_changed.is_connected(_on_day_changed):
		EventBus.day_changed.disconnect(_on_day_changed)
	if EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.disconnect(close_modal)
	if EventBus.game_loaded.is_connected(_on_game_state_reset):
		EventBus.game_loaded.disconnect(_on_game_state_reset)
	if EventBus.new_game_started.is_connected(_on_game_state_reset):
		EventBus.new_game_started.disconnect(_on_game_state_reset)
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_sync_layout):
		vp.size_changed.disconnect(_sync_layout)


# ==============================================================================
# PUBLIC API
# ==============================================================================

func open_modal(issue_idx: int = -1) -> void:
	FluffSystem.ensure_today_newspaper()
	FluffSystem.mark_newspaper_read()

	var was_open: bool = visible
	visible = true
	if not was_open:
		if AudioSystem.has_method("play_newspaper_rustle"):
			AudioSystem.play_newspaper_rustle()
		else:
			AudioSystem.play_page_turn()
	AudioSystem.set_music_override("suetun_news")

	var total_issues: int = FluffSystem.newspaper_issues.size()
	if issue_idx >= 0 and issue_idx < total_issues:
		_current_issue_idx = issue_idx
	else:
		_current_issue_idx = maxi(0, total_issues - 1)

	if _fresh_flash_lbl != null:
		_fresh_flash_lbl.visible = false

	_refresh_issue()
	PopuhovoTheme.sync_modal_lock(get_parent())
	EventBus.ui_modal_changed.emit(true)
	call_deferred("_sync_layout")


func close_modal() -> void:
	if not visible:
		return
	visible = false
	AudioSystem.set_music_override("")
	AudioSystem.play_ui_click()
	PopuhovoTheme.sync_modal_lock(get_parent())


func show_issue(issue_idx: int) -> void:
	var total: int = FluffSystem.newspaper_issues.size()
	if total <= 0:
		FluffSystem.ensure_today_newspaper()
		total = FluffSystem.newspaper_issues.size()
	var clamped: int = clampi(issue_idx, 0, maxi(0, total - 1))
	if clamped != _current_issue_idx:
		_current_issue_idx = clamped
		if AudioSystem.has_method("play_newspaper_rustle"):
			AudioSystem.play_newspaper_rustle()
		else:
			AudioSystem.play_page_turn()
	_refresh_issue()


func refresh_today_edition() -> void:
	var prev_count: int = FluffSystem.newspaper_issues.size()
	FluffSystem.ensure_today_newspaper()
	FluffSystem.mark_newspaper_read()
	var total: int = FluffSystem.newspaper_issues.size()
	_current_issue_idx = maxi(0, total - 1)

	if AudioSystem.has_method("play_newspaper_rustle"):
		AudioSystem.play_newspaper_rustle()
	else:
		AudioSystem.play_page_turn()

	_refresh_issue()

	if _fresh_flash_lbl != null:
		_fresh_flash_lbl.text = "★ Новый номер!" if total > prev_count else "★ Обновлено!"
		_fresh_flash_lbl.visible = true
		_fresh_flash_lbl.modulate = Color(1.0, 1.0, 1.0, 1.0)
		if _flash_tween != null and _flash_tween.is_running():
			_flash_tween.kill()
		_flash_tween = create_tween()
		_flash_tween.tween_interval(1.9)
		_flash_tween.tween_property(_fresh_flash_lbl, "modulate:a", 0.0, 0.45)
		_flash_tween.tween_callback(func() -> void:
			if _fresh_flash_lbl != null:
				_fresh_flash_lbl.visible = false
		)


# ==============================================================================
# SIGNAL HANDLERS & INPUT
# ==============================================================================

func _on_newspaper_requested() -> void:
	open_modal(-1)


func _on_newspaper_published(_issue_num: int) -> void:
	if visible:
		_current_issue_idx = maxi(0, FluffSystem.newspaper_issues.size() - 1)
		FluffSystem.mark_newspaper_read()
		_refresh_issue()


func _on_world_news_updated(_case_id: String, _choice_id: String, _trait_id: String) -> void:
	if visible:
		_refresh_issue()


func _on_day_changed(_day: int, _season: String, _total: int, _year_num: int) -> void:
	if visible:
		FluffSystem.ensure_today_newspaper()
		FluffSystem.mark_newspaper_read()
		_current_issue_idx = maxi(0, FluffSystem.newspaper_issues.size() - 1)
		_refresh_issue()


func _on_game_state_reset() -> void:
	_current_issue_idx = -1
	if visible:
		open_modal(-1)


func _sync_layout() -> void:
	if _frame == null:
		return
	var vp_size: Vector2 = get_viewport_rect().size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		return
	var target_w: float = minf(BASE_MODAL_SIZE.x, maxf(760.0, vp_size.x - 36.0))
	var target_h: float = minf(BASE_MODAL_SIZE.y, maxf(480.0, vp_size.y - 36.0))
	_frame.custom_minimum_size = Vector2(target_w, target_h)


func _on_scrim_gui_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			get_viewport().set_input_as_handled()
			close_modal()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton or event is InputEventPanGesture:
		var mouse_pos: Vector2 = get_viewport().get_mouse_position()
		for sc: ScrollContainer in [_lead_scroll, _vnimun_scroll, _veseluh_scroll]:
			if sc != null and sc.get_global_rect().has_point(mouse_pos):
				if PopuhovoTheme.handle_scroll_input(sc, event, 76.0, false):
					get_viewport().set_input_as_handled()
					return

	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_ESCAPE or event.is_action_pressed("toggle_pause"):
				get_viewport().set_input_as_handled()
				close_modal()
				return
			if ke.keycode == KEY_LEFT:
				if _current_issue_idx > 0:
					show_issue(_current_issue_idx - 1)
				get_viewport().set_input_as_handled()
				return
			if ke.keycode == KEY_RIGHT:
				var total: int = FluffSystem.newspaper_issues.size()
				if _current_issue_idx < total - 1:
					show_issue(_current_issue_idx + 1)
				get_viewport().set_input_as_handled()
				return


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if ke.pressed and not ke.echo and (ke.keycode == KEY_ESCAPE or event.is_action_pressed("toggle_pause")):
			get_viewport().set_input_as_handled()
			close_modal()
			return
	if event is InputEventKey or event is InputEventMouseButton:
		get_viewport().set_input_as_handled()


# ==============================================================================
# UI CONSTRUCTION
# ==============================================================================

func _build_ui() -> void:
	_scrim = ColorRect.new()
	_scrim.name = "BackdropScrim"
	_scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_scrim.color = Color(0.06, 0.04, 0.025, 0.58)
	_scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	_scrim.gui_input.connect(_on_scrim_gui_input)
	add_child(_scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_frame = PanelContainer.new()
	_frame.name = "BroadsheetOuterFrame"
	_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_frame.custom_minimum_size = BASE_MODAL_SIZE
	_frame.mouse_filter = Control.MOUSE_FILTER_STOP
	_frame.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box(34, 26))
	center.add_child(_frame)

	# Aged cream newsprint sheet inside birch card frame
	var sheet_panel := PanelContainer.new()
	sheet_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sheet_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var sheet_sb := StyleBoxFlat.new()
	sheet_sb.bg_color = NEWSPRINT_BG
	sheet_sb.border_color = NEWSPRINT_RULE
	sheet_sb.set_border_width_all(2)
	sheet_sb.set_corner_radius_all(6)
	sheet_sb.content_margin_left = 14
	sheet_sb.content_margin_right = 14
	sheet_sb.content_margin_top = 8
	sheet_sb.content_margin_bottom = 8
	sheet_panel.add_theme_stylebox_override("panel", sheet_sb)
	_frame.add_child(sheet_panel)

	_sheet_root = VBoxContainer.new()
	_sheet_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sheet_root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_sheet_root.add_theme_constant_override("separation", 6)
	sheet_panel.add_child(_sheet_root)

	_build_masthead(_sheet_root)
	_build_archive_nav_row(_sheet_root)
	_build_broadsheet_body(_sheet_root)
	_build_bottom_chronicle_strip(_sheet_root)


func _make_double_rule(parent: VBoxContainer) -> void:
	var rule_box := VBoxContainer.new()
	rule_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rule_box.add_theme_constant_override("separation", 2)
	rule_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(rule_box)

	var thick := ColorRect.new()
	thick.custom_minimum_size = Vector2(0.0, 2.0)
	thick.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	thick.color = NEWSPRINT_RULE
	thick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule_box.add_child(thick)

	var thin := ColorRect.new()
	thin.custom_minimum_size = Vector2(0.0, 1.0)
	thin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	thin.color = NEWSPRINT_SUBRULE
	thin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule_box.add_child(thin)


func _build_masthead(parent: VBoxContainer) -> void:
	var mast_wrap := VBoxContainer.new()
	mast_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mast_wrap.add_theme_constant_override("separation", 4)
	parent.add_child(mast_wrap)

	_make_double_rule(mast_wrap)

	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 10)
	mast_wrap.add_child(row)

	# Left: Newspaper emblem + Issue stamp
	var left_cluster := HBoxContainer.new()
	left_cluster.add_theme_constant_override("separation", 8)
	left_cluster.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(left_cluster)

	var emblem_slot := PanelContainer.new()
	emblem_slot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	emblem_slot.custom_minimum_size = Vector2(44.0, 44.0)
	emblem_slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	emblem_slot.add_theme_stylebox_override("panel", PopuhovoTheme.make_slot_style(true))
	left_cluster.add_child(emblem_slot)

	var emblem_ico := TextureRect.new()
	emblem_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	emblem_ico.custom_minimum_size = Vector2(28.0, 28.0)
	emblem_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem_ico.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	emblem_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	emblem_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	emblem_ico.texture = _load_tex_fallback(ICON_NEWSPAPER, ICON_GAZETTE_FALLBACK)
	emblem_slot.add_child(emblem_ico)

	var issue_stamp := PanelContainer.new()
	issue_stamp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var is_sb := StyleBoxFlat.new()
	is_sb.bg_color = Color(0.93, 0.86, 0.70, 0.98)
	is_sb.border_color = NEWSPRINT_RULE
	is_sb.set_border_width_all(1)
	is_sb.set_corner_radius_all(5)
	is_sb.content_margin_left = 8
	is_sb.content_margin_right = 8
	is_sb.content_margin_top = 4
	is_sb.content_margin_bottom = 4
	issue_stamp.add_theme_stylebox_override("panel", is_sb)
	left_cluster.add_child(issue_stamp)

	_issue_badge_lbl = PopuhovoTheme.make_label(
		"Выпуск №1",
		13,
		NEWSPRINT_CRIMSON,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	_issue_badge_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	issue_stamp.add_child(_issue_badge_lbl)

	# Center: Big Serif Display Masthead Title + Editorial Subtitle
	var center_col := VBoxContainer.new()
	center_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	center_col.add_theme_constant_override("separation", 1)
	row.add_child(center_col)

	var mast_title := PopuhovoTheme.make_label(
		"✦  ПОПУХ-ВЕСТНИК  ✦",
		23,
		NEWSPRINT_INK,
		HORIZONTAL_ALIGNMENT_CENTER,
		true
	)
	mast_title.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	center_col.add_child(mast_title)

	var mast_sub := PopuhovoTheme.make_label(
		"Ежедневная газета деревни Попухово · Редакция: Суетун, Внимун и Веселух",
		12,
		NEWSPRINT_MUTED,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		false
	)
	mast_sub.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	mast_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	center_col.add_child(mast_sub)

	# Right: Season / Day / Weather ribbon + Close button
	var right_cluster := HBoxContainer.new()
	right_cluster.add_theme_constant_override("separation", 8)
	right_cluster.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(right_cluster)

	var weather_pill := PanelContainer.new()
	weather_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var wp_sb := StyleBoxFlat.new()
	wp_sb.bg_color = Color(0.95, 0.89, 0.76, 0.98)
	wp_sb.border_color = NEWSPRINT_SUBRULE
	wp_sb.set_border_width_all(1)
	wp_sb.set_corner_radius_all(6)
	wp_sb.content_margin_left = 7
	wp_sb.content_margin_right = 8
	wp_sb.content_margin_top = 4
	wp_sb.content_margin_bottom = 4
	weather_pill.add_theme_stylebox_override("panel", wp_sb)
	right_cluster.add_child(weather_pill)

	var wp_row := HBoxContainer.new()
	wp_row.add_theme_constant_override("separation", 5)
	weather_pill.add_child(wp_row)

	_season_ico = TextureRect.new()
	_season_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_season_ico.custom_minimum_size = Vector2(18.0, 18.0)
	_season_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_season_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_season_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	wp_row.add_child(_season_ico)

	_weather_ico = TextureRect.new()
	_weather_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_weather_ico.custom_minimum_size = Vector2(18.0, 18.0)
	_weather_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_weather_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_weather_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	wp_row.add_child(_weather_ico)

	_meta_ribbon_lbl = PopuhovoTheme.make_label(
		"Лето, Д.1 · Ясно",
		12,
		NEWSPRINT_INK,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_meta_ribbon_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	wp_row.add_child(_meta_ribbon_lbl)

	var close_btn: Button = PopuhovoTheme.make_hud_pill_button(
		"✕ [Esc]", "", 13, Vector2(92.0, 34.0), true, 10
	)
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(close_modal)
	right_cluster.add_child(close_btn)

	_make_double_rule(mast_wrap)


func _build_archive_nav_row(parent: VBoxContainer) -> void:
	var nav_bar := PanelContainer.new()
	nav_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var nb_sb := StyleBoxFlat.new()
	nb_sb.bg_color = Color(0.92, 0.86, 0.72, 0.92)
	nb_sb.border_color = NEWSPRINT_SUBRULE
	nb_sb.set_border_width_all(1)
	nb_sb.set_corner_radius_all(6)
	nb_sb.content_margin_left = 8
	nb_sb.content_margin_right = 8
	nb_sb.content_margin_top = 4
	nb_sb.content_margin_bottom = 4
	nav_bar.add_theme_stylebox_override("panel", nb_sb)
	parent.add_child(nav_bar)

	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 8)
	nav_bar.add_child(row)

	_prev_btn = PopuhovoTheme.make_hud_pill_button(
		"◀ Предыдущий выпуск", "", 12, Vector2(154.0, 30.0), true, 9
	)
	_prev_btn.pressed.connect(func() -> void: show_issue(_current_issue_idx - 1))
	row.add_child(_prev_btn)

	_nav_counter_lbl = PopuhovoTheme.make_label(
		"Выпуск 1 из 1",
		13,
		NEWSPRINT_INK,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	_nav_counter_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_nav_counter_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_nav_counter_lbl.clip_text = true
	_nav_counter_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	row.add_child(_nav_counter_lbl)

	_fresh_flash_lbl = PopuhovoTheme.make_label(
		"",
		12,
		Color("#236830"),
		HORIZONTAL_ALIGNMENT_RIGHT,
		false,
		true
	)
	_fresh_flash_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_fresh_flash_lbl.visible = false
	row.add_child(_fresh_flash_lbl)

	_next_btn = PopuhovoTheme.make_hud_pill_button(
		"Следующий выпуск ▶", "", 12, Vector2(150.0, 30.0), true, 9
	)
	_next_btn.pressed.connect(func() -> void: show_issue(_current_issue_idx + 1))
	row.add_child(_next_btn)

	_fresh_btn = PopuhovoTheme.make_hud_pill_button(
		"★ Свежая заметка", ICON_NEWSPAPER, 12, Vector2(148.0, 30.0), false, 9
	)
	_fresh_btn.pressed.connect(refresh_today_edition)
	row.add_child(_fresh_btn)


func _build_broadsheet_body(parent: VBoxContainer) -> void:
	var grid := HBoxContainer.new()
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("separation", 10)
	parent.add_child(grid)

	# LEFT WIDE COLUMN: Suetun's Front-Page Lead Story
	var lead_card := PanelContainer.new()
	lead_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lead_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lead_card.size_flags_stretch_ratio = 1.34
	var lead_sb := StyleBoxFlat.new()
	lead_sb.bg_color = NEWSPRINT_CARD_BG
	lead_sb.border_color = NEWSPRINT_RULE
	lead_sb.set_border_width_all(2)
	lead_sb.set_corner_radius_all(6)
	lead_sb.content_margin_left = 12
	lead_sb.content_margin_right = 12
	lead_sb.content_margin_top = 9
	lead_sb.content_margin_bottom = 9
	lead_card.add_theme_stylebox_override("panel", lead_sb)
	grid.add_child(lead_card)

	var lead_vbox := VBoxContainer.new()
	lead_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lead_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lead_vbox.add_theme_constant_override("separation", 6)
	lead_card.add_child(lead_vbox)

	# Kicker strip
	var kicker_row := HBoxContainer.new()
	kicker_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kicker_row.add_theme_constant_override("separation", 8)
	lead_vbox.add_child(kicker_row)

	var kicker_lbl := PopuhovoTheme.make_label(
		"★ ГЛАВНАЯ НОВОСТЬ ДНЯ",
		12,
		NEWSPRINT_CRIMSON,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	kicker_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	kicker_row.add_child(kicker_lbl)

	var k_sp := Control.new()
	k_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	k_sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kicker_row.add_child(k_sp)

	var byline_lbl := PopuhovoTheme.make_label(
		"Репортаж: Суетун",
		12,
		NEWSPRINT_MUTED,
		HORIZONTAL_ALIGNMENT_RIGHT,
		false,
		true
	)
	byline_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	kicker_row.add_child(byline_lbl)

	# Screaming front-page headline
	_lead_headline_lbl = PopuhovoTheme.make_label(
		"",
		18,
		NEWSPRINT_INK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	_lead_headline_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_lead_headline_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lead_headline_lbl.add_theme_constant_override("line_spacing", 1)
	lead_vbox.add_child(_lead_headline_lbl)

	var lead_rule := ColorRect.new()
	lead_rule.custom_minimum_size = Vector2(0.0, 1.0)
	lead_rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lead_rule.color = NEWSPRINT_SUBRULE
	lead_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lead_vbox.add_child(lead_rule)

	# Split inside Lead Story: Left (16-bit framed pixel illustration + Suetun badge) | Right (Article text)
	var lead_split := HBoxContainer.new()
	lead_split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lead_split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lead_split.add_theme_constant_override("separation", 11)
	lead_vbox.add_child(lead_split)

	var media_col := VBoxContainer.new()
	media_col.custom_minimum_size = Vector2(152.0, 0.0)
	media_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	media_col.add_theme_constant_override("separation", 6)
	lead_split.add_child(media_col)

	# Framed 16-bit Front-Page Illustration
	var illus_frame := PanelContainer.new()
	illus_frame.custom_minimum_size = Vector2(150.0, 114.0)
	var il_sb := StyleBoxFlat.new()
	il_sb.bg_color = Color(0.93, 0.87, 0.74, 1.0)
	il_sb.border_color = NEWSPRINT_RULE
	il_sb.set_border_width_all(2)
	il_sb.set_corner_radius_all(4)
	il_sb.content_margin_left = 6
	il_sb.content_margin_right = 6
	il_sb.content_margin_top = 6
	il_sb.content_margin_bottom = 5
	illus_frame.add_theme_stylebox_override("panel", il_sb)
	media_col.add_child(illus_frame)

	var illus_inner := VBoxContainer.new()
	illus_inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	illus_inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	illus_inner.add_theme_constant_override("separation", 3)
	illus_frame.add_child(illus_inner)

	_lead_illus_medallion = PanelContainer.new()
	_lead_illus_medallion.clip_contents = true
	_lead_illus_medallion.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lead_illus_medallion.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_lead_illus_medallion.custom_minimum_size = Vector2(72.0, 72.0)
	_lead_illus_medallion.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lead_illus_medallion.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	illus_inner.add_child(_lead_illus_medallion)

	_lead_illus_rect = TextureRect.new()
	_lead_illus_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_lead_illus_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lead_illus_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_lead_illus_rect.custom_minimum_size = Vector2(72.0, 72.0)
	_lead_illus_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_lead_illus_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_lead_illus_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lead_illus_medallion.add_child(_lead_illus_rect)

	_lead_illus_caption_lbl = PopuhovoTheme.make_label(
		"Гравюра выпуска",
		11,
		NEWSPRINT_MUTED,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	_lead_illus_caption_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_lead_illus_caption_lbl.clip_text = true
	_lead_illus_caption_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	illus_inner.add_child(_lead_illus_caption_lbl)

	# Suetun Reporter Mini Card (tightly hugs portrait & title — zero giant blank rectangle)
	var suetun_card := PanelContainer.new()
	suetun_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	suetun_card.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var sc_sb := StyleBoxFlat.new()
	sc_sb.bg_color = Color(0.93, 0.91, 0.87, 0.92)
	sc_sb.border_color = Color("#5d6a82")
	sc_sb.set_border_width_all(1)
	sc_sb.set_corner_radius_all(6)
	sc_sb.content_margin_left = 7
	sc_sb.content_margin_right = 7
	sc_sb.content_margin_top = 6
	sc_sb.content_margin_bottom = 6
	suetun_card.add_theme_stylebox_override("panel", sc_sb)
	media_col.add_child(suetun_card)

	var suetun_row := HBoxContainer.new()
	suetun_row.add_theme_constant_override("separation", 6)
	suetun_card.add_child(suetun_row)

	suetun_row.add_child(_make_editor_portrait("suetun", 44.0))

	var suetun_meta := VBoxContainer.new()
	suetun_meta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	suetun_meta.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	suetun_meta.add_theme_constant_override("separation", 1)
	suetun_row.add_child(suetun_meta)

	var suetun_name := PopuhovoTheme.make_label(
		"Суетун",
		13,
		Color("#253754"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	suetun_name.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	suetun_meta.add_child(suetun_name)

	var suetun_role := PopuhovoTheme.make_label(
		"Главный\nрепортёр",
		11,
		NEWSPRINT_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		false
	)
	suetun_role.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	suetun_meta.add_child(suetun_role)

	# Cozy Editorial Press-Desk Stamp beneath Suetun («Срочно в номер!»)
	var press_card := PanelContainer.new()
	press_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	press_card.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var pc_sb := StyleBoxFlat.new()
	pc_sb.bg_color = Color(0.96, 0.91, 0.79, 0.94)
	pc_sb.border_color = NEWSPRINT_SUBRULE
	pc_sb.set_border_width_all(1)
	pc_sb.set_corner_radius_all(5)
	pc_sb.content_margin_left = 7
	pc_sb.content_margin_right = 7
	pc_sb.content_margin_top = 5
	pc_sb.content_margin_bottom = 5
	press_card.add_theme_stylebox_override("panel", pc_sb)
	media_col.add_child(press_card)

	var press_vbox := VBoxContainer.new()
	press_vbox.add_theme_constant_override("separation", 2)
	press_card.add_child(press_vbox)

	var press_hdr := PopuhovoTheme.make_label(
		"★ Срочно в номер!",
		11,
		NEWSPRINT_CRIMSON,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	press_hdr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	press_vbox.add_child(press_hdr)

	_edition_stats_lbl = PopuhovoTheme.make_label(
		"Тираж: вся долина\nАрхив: 1 вып.",
		11,
		NEWSPRINT_MUTED,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		false
	)
	_edition_stats_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_edition_stats_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_edition_stats_lbl.add_theme_constant_override("line_spacing", 1)
	press_vbox.add_child(_edition_stats_lbl)

	# Scrollable Lead Article Body
	_lead_scroll = ScrollContainer.new()
	_lead_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lead_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_lead_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lead_split.add_child(_lead_scroll)

	var lead_text_vbox := VBoxContainer.new()
	lead_text_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lead_text_vbox.add_theme_constant_override("separation", 7)
	PopuhovoTheme.add_scroll_child(_lead_scroll, lead_text_vbox, 10)

	_lead_body_lbl = PopuhovoTheme.make_label(
		"",
		14,
		NEWSPRINT_INK,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		false
	)
	_lead_body_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_lead_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lead_body_lbl.add_theme_constant_override("line_spacing", 2)
	lead_text_vbox.add_child(_lead_body_lbl)

	# Active decree spotlight box inside Lead Story
	_lead_decree_box = PanelContainer.new()
	_lead_decree_box.visible = false
	_lead_decree_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ld_sb := StyleBoxFlat.new()
	ld_sb.bg_color = Color(0.99, 0.94, 0.80, 0.96)
	ld_sb.border_color = Color("#b5802b")
	ld_sb.set_border_width_all(1)
	ld_sb.set_corner_radius_all(6)
	ld_sb.content_margin_left = 8
	ld_sb.content_margin_right = 8
	ld_sb.content_margin_top = 5
	ld_sb.content_margin_bottom = 5
	_lead_decree_box.add_theme_stylebox_override("panel", ld_sb)
	lead_text_vbox.add_child(_lead_decree_box)

	var ld_row := HBoxContainer.new()
	ld_row.add_theme_constant_override("separation", 6)
	_lead_decree_box.add_child(ld_row)

	var ld_ico := TextureRect.new()
	ld_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ld_ico.custom_minimum_size = Vector2(18.0, 18.0)
	ld_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ld_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ld_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ld_ico.texture = _load_tex_fallback(ICON_COUNCIL_GAVEL, ICON_PUHTESTAT)
	ld_row.add_child(ld_ico)

	_lead_decree_lbl = PopuhovoTheme.make_label(
		"",
		12,
		Color("#5a320c"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_lead_decree_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_lead_decree_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lead_decree_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ld_row.add_child(_lead_decree_lbl)

	# Suetun's fiery quote callout
	var quote_box := PanelContainer.new()
	quote_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var qb_sb := StyleBoxFlat.new()
	qb_sb.bg_color = Color(0.94, 0.89, 0.78, 0.90)
	qb_sb.border_color = NEWSPRINT_SUBRULE
	qb_sb.border_width_left = 3
	qb_sb.border_width_top = 1
	qb_sb.border_width_right = 1
	qb_sb.border_width_bottom = 1
	qb_sb.set_corner_radius_all(4)
	qb_sb.content_margin_left = 9
	qb_sb.content_margin_right = 8
	qb_sb.content_margin_top = 5
	qb_sb.content_margin_bottom = 5
	quote_box.add_theme_stylebox_override("panel", qb_sb)
	lead_text_vbox.add_child(quote_box)

	_suetun_quote_lbl = PopuhovoTheme.make_label(
		"",
		12,
		Color("#2e3f5c"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_suetun_quote_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_suetun_quote_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quote_box.add_child(_suetun_quote_lbl)

	# RIGHT COLUMN: Single clean scrollable column holding Vnimun Fact-Check + Veseluh Comic Corner
	var right_scroll := ScrollContainer.new()
	right_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_scroll.size_flags_stretch_ratio = 1.04
	right_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	grid.add_child(right_scroll)

	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 5)
	PopuhovoTheme.add_scroll_child(right_scroll, right_col, 8)
	_vnimun_scroll = right_scroll
	_veseluh_scroll = right_scroll

	_build_vnimun_card(right_col)
	_build_veseluh_card(right_col)

	var right_bottom_spacer := Control.new()
	right_bottom_spacer.custom_minimum_size = Vector2(0.0, 14.0)
	right_bottom_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right_col.add_child(right_bottom_spacer)


func _build_vnimun_card(parent: VBoxContainer) -> void:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.95, 0.95, 0.86, 0.98)
	sb.border_color = Color("#4d6240")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 5
	sb.content_margin_bottom = 5
	card.add_theme_stylebox_override("panel", sb)
	parent.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 3)
	card.add_child(vbox)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 7)
	vbox.add_child(hdr)

	hdr.add_child(_make_editor_portrait("vnimun", 36.0))

	var hcol := VBoxContainer.new()
	hcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hcol.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hcol.add_theme_constant_override("separation", 0)
	hdr.add_child(hcol)

	var title_lbl := PopuhovoTheme.make_label(
		"Сверка фактов Внимуна",
		14,
		Color("#274728"),
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	hcol.add_child(title_lbl)

	var sub_lbl := PopuhovoTheme.make_label(
		"Точные сводки деревни и прогноз",
		11,
		NEWSPRINT_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	sub_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	hcol.add_child(sub_lbl)

	# 2x2 Live Stats Chips Grid
	var stats_grid := GridContainer.new()
	stats_grid.columns = 2
	stats_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats_grid.add_theme_constant_override("h_separation", 6)
	stats_grid.add_theme_constant_override("v_separation", 4)
	vbox.add_child(stats_grid)

	var path_chip: Dictionary = _make_stat_chip(ICON_CROWN_GOLD, "Путь Короны")
	stats_grid.add_child(path_chip["panel"] as Control)
	_vnimun_path_ico = path_chip["icon"] as TextureRect
	_vnimun_path_lbl = path_chip["label"] as Label

	var dec_chip: Dictionary = _make_stat_chip(ICON_COUNCIL_GAVEL, "Указы: 0/6")
	stats_grid.add_child(dec_chip["panel"] as Control)
	_vnimun_decrees_lbl = dec_chip["label"] as Label

	var sch_chip: Dictionary = _make_stat_chip(ICON_PUHTESTAT, "Школа: 0/6")
	stats_grid.add_child(sch_chip["panel"] as Control)
	_vnimun_school_lbl = sch_chip["label"] as Label

	var vil_chip: Dictionary = _make_stat_chip(ICON_FLUFF_COMB, "Трепухи: 0/7")
	stats_grid.add_child(vil_chip["panel"] as Control)
	_vnimun_village_lbl = vil_chip["label"] as Label

	_vnimun_note_lbl = PopuhovoTheme.make_label(
		"",
		11,
		NEWSPRINT_INK,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		false
	)
	_vnimun_note_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_vnimun_note_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_vnimun_note_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_vnimun_note_lbl.add_theme_constant_override("line_spacing", 0)
	vbox.add_child(_vnimun_note_lbl)


func _build_veseluh_card(parent: VBoxContainer) -> void:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.99, 0.93, 0.84, 0.98)
	sb.border_color = Color("#8f4f2b")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 5
	sb.content_margin_bottom = 6
	card.add_theme_stylebox_override("panel", sb)
	parent.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 3)
	card.add_child(vbox)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 7)
	vbox.add_child(hdr)

	hdr.add_child(_make_editor_portrait("veseluh", 36.0))

	var hcol := VBoxContainer.new()
	hcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hcol.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hcol.add_theme_constant_override("separation", 0)
	hdr.add_child(hcol)

	var title_lbl := PopuhovoTheme.make_label(
		"Уголок Веселуха",
		14,
		Color("#6e2e52"),
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	hcol.add_child(title_lbl)

	var sub_lbl := PopuhovoTheme.make_label(
		"Деревенские байки, шутки и курьёзы",
		11,
		NEWSPRINT_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	sub_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	hcol.add_child(sub_lbl)

	var v_body := VBoxContainer.new()
	v_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v_body.add_theme_constant_override("separation", 3)
	vbox.add_child(v_body)

	_veseluh_joke_lbl = PopuhovoTheme.make_label(
		"",
		11,
		NEWSPRINT_INK,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		false
	)
	_veseluh_joke_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_veseluh_joke_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_veseluh_joke_lbl.add_theme_constant_override("line_spacing", 0)
	v_body.add_child(_veseluh_joke_lbl)

	_veseluh_extra_lbl = PopuhovoTheme.make_label(
		"",
		11,
		Color("#6a334e"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_veseluh_extra_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_veseluh_extra_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_veseluh_extra_lbl.add_theme_constant_override("line_spacing", 0)
	v_body.add_child(_veseluh_extra_lbl)


func _build_bottom_chronicle_strip(parent: VBoxContainer) -> void:
	var strip := PanelContainer.new()
	strip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	strip.custom_minimum_size = Vector2(0.0, 68.0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.95, 0.89, 0.76, 0.96)
	sb.border_color = NEWSPRINT_RULE
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	strip.add_theme_stylebox_override("panel", sb)
	parent.add_child(strip)

	var hbox := HBoxContainer.new()
	hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_theme_constant_override("separation", 10)
	strip.add_child(hbox)

	# Left (~70%): Recent deeds 2x2 ticker grid
	var deeds_col := VBoxContainer.new()
	deeds_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	deeds_col.size_flags_stretch_ratio = 2.3
	deeds_col.add_theme_constant_override("separation", 4)
	hbox.add_child(deeds_col)

	var d_hdr := PopuhovoTheme.make_label(
		"✦ ХРОНИКА ПОСЛЕДНИХ СОБЫТИЙ",
		12,
		NEWSPRINT_CRIMSON,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	d_hdr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	deeds_col.add_child(d_hdr)

	_deeds_grid = GridContainer.new()
	_deeds_grid.columns = 2
	_deeds_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_deeds_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_deeds_grid.add_theme_constant_override("h_separation", 8)
	_deeds_grid.add_theme_constant_override("v_separation", 4)
	deeds_col.add_child(_deeds_grid)

	# Vertical rule between deeds & calendar reminder
	var vrule := ColorRect.new()
	vrule.custom_minimum_size = Vector2(2.0, 0.0)
	vrule.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vrule.color = NEWSPRINT_SUBRULE
	vrule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(vrule)

	# Right (~30%): Upcoming birthday / festival reminder
	var cal_col := VBoxContainer.new()
	cal_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cal_col.size_flags_stretch_ratio = 1.0
	cal_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cal_col.add_theme_constant_override("separation", 3)
	hbox.add_child(cal_col)

	var cal_top := HBoxContainer.new()
	cal_top.add_theme_constant_override("separation", 6)
	cal_col.add_child(cal_top)

	_cal_ico = TextureRect.new()
	_cal_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_cal_ico.custom_minimum_size = Vector2(22.0, 22.0)
	_cal_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cal_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_cal_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cal_top.add_child(_cal_ico)

	_cal_eyebrow_lbl = PopuhovoTheme.make_label(
		"♥ АФИША КАЛЕНДАРЯ",
		12,
		Color("#7a2c3a"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_cal_eyebrow_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	cal_top.add_child(_cal_eyebrow_lbl)

	_cal_title_lbl = PopuhovoTheme.make_label(
		"",
		13,
		NEWSPRINT_INK,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_cal_title_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_cal_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cal_col.add_child(_cal_title_lbl)

	_cal_sub_lbl = PopuhovoTheme.make_label(
		"",
		11,
		NEWSPRINT_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		false
	)
	_cal_sub_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_cal_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cal_col.add_child(_cal_sub_lbl)


# ==============================================================================
# WIDGET & ASSET HELPERS
# ==============================================================================

func _make_stat_chip(icon_path: String, initial_text: String) -> Dictionary:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.99, 0.98, 0.92, 0.96)
	sb.border_color = Color("#8f9d78")
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(5)
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	panel.add_theme_stylebox_override("panel", sb)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	panel.add_child(row)

	var ico := TextureRect.new()
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.custom_minimum_size = Vector2(16.0, 16.0)
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ico.texture = _load_tex_fallback(icon_path, ICON_PUHTESTAT)
	row.add_child(ico)

	var lbl := PopuhovoTheme.make_label(
		initial_text,
		11,
		NEWSPRINT_INK,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.clip_text = true
	lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	row.add_child(lbl)

	return {"panel": panel, "icon": ico, "label": lbl}


func _make_editor_portrait(species_id: String, box_px: float = 44.0) -> Control:
	var frame := PanelContainer.new()
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame.custom_minimum_size = Vector2(box_px, box_px)
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_theme_stylebox_override("panel", PopuhovoTheme.make_slot_style(true))

	var inner_px: float = box_px - 12.0
	var direct_path: String = "%sportrait_%s.png" % [PopuhovoTheme.UI_DIR, species_id]
	if PopuhovoTheme.PORTRAIT_MAP.has(species_id) or ResourceLoader.exists(direct_path):
		var ppath: String = PopuhovoTheme.get_portrait_path(species_id) if PopuhovoTheme.PORTRAIT_MAP.has(species_id) else direct_path
		var is_bust: bool = _is_flat_bottom_bust_path(ppath)
		var tex_rect := TextureRect.new()
		tex_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tex_rect.custom_minimum_size = Vector2(inner_px, inner_px)
		tex_rect.clip_contents = true
		tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if is_bust else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if ResourceLoader.exists(ppath):
			tex_rect.texture = load(ppath) as Texture2D
		frame.add_child(tex_rect)
	else:
		# Crisp integer-scaled live palette-swapped PopushokVisual portrait for Suetun / Vnimun / Veseluh!
		var clip := Control.new()
		clip.custom_minimum_size = Vector2(inner_px, inner_px)
		clip.clip_contents = true
		clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.add_child(clip)

		var anchor := Node2D.new()
		anchor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		anchor.position = Vector2(roundf(inner_px * 0.5), roundf(inner_px * 0.5 + 21.0))
		anchor.scale = Vector2(2.0, 2.0)
		clip.add_child(anchor)

		var vis := PopushokVisual.new()
		vis.species_id = species_id
		vis.use_detailed_art = true
		vis.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		anchor.add_child(vis)
		vis.scale = Vector2.ONE
		var amb_v: Variant = vis.get("_ambient_fx")
		if amb_v is CPUParticles2D:
			(amb_v as CPUParticles2D).emitting = false
	return frame


func _load_tex_fallback(primary_path: String, fallback_path: String) -> Texture2D:
	if not primary_path.is_empty() and ResourceLoader.exists(primary_path):
		return load(primary_path) as Texture2D
	if not fallback_path.is_empty() and ResourceLoader.exists(fallback_path):
		return load(fallback_path) as Texture2D
	return null


func _resolve_path_icon(trait_id: String) -> Texture2D:
	var direct: String = str(PATH_ICONS.get(trait_id, ""))
	if not direct.is_empty() and ResourceLoader.exists(direct):
		return load(direct) as Texture2D
	var tdef: Dictionary = DataRegistry.get_vn_trait(trait_id)
	var reg_icon: String = str(tdef.get("icon", ""))
	if not reg_icon.is_empty() and ResourceLoader.exists(reg_icon):
		return load(reg_icon) as Texture2D
	return _load_tex_fallback(ICON_PUHTESTAT, ICON_NEWSPAPER)


func _is_flat_bottom_bust_path(tex_path: String) -> bool:
	var low: String = tex_path.to_lower()
	return (
		low.find("portrait_otsi_") >= 0
		or low.find("portrait_larn_") >= 0
		or low.find("portrait_swamp_master") >= 0
		or low.find("portrait_don_inventor") >= 0
	)


func _apply_lead_illus_framing(tex_path: String) -> void:
	if _lead_illus_medallion == null or _lead_illus_rect == null:
		return
	if _is_flat_bottom_bust_path(tex_path):
		# Dock flat-bottom bust portraits flush inside a snug clipped warm medallion frame
		var med_sb := StyleBoxFlat.new()
		med_sb.bg_color = Color("#ead8b8")
		med_sb.border_color = Color("#8a5a24")
		med_sb.set_border_width_all(2)
		med_sb.set_corner_radius_all(4)
		med_sb.content_margin_left = 2
		med_sb.content_margin_right = 2
		med_sb.content_margin_top = 2
		med_sb.content_margin_bottom = 2
		_lead_illus_medallion.add_theme_stylebox_override("panel", med_sb)
		_lead_illus_medallion.size_flags_horizontal = Control.SIZE_EXPAND | Control.SIZE_SHRINK_CENTER
		_lead_illus_medallion.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_CENTER
		_lead_illus_medallion.custom_minimum_size = Vector2(88.0, 82.0)
		_lead_illus_rect.custom_minimum_size = Vector2.ZERO
		_lead_illus_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	else:
		_lead_illus_medallion.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		_lead_illus_medallion.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_lead_illus_medallion.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_lead_illus_medallion.custom_minimum_size = Vector2(72.0, 72.0)
		_lead_illus_rect.custom_minimum_size = Vector2(72.0, 72.0)
		_lead_illus_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED


func _pick_lead_illustration(topic_text: String) -> Dictionary:
	var low: String = topic_text.to_lower()
	if low.find("оци") >= 0:
		return {"path": "res://assets/original/ui/portrait_otsi_crowned.png", "caption": "Репортаж из Замка Оци"}
	if low.find("ларн") >= 0 or low.find("дракон") >= 0:
		return {"path": "res://assets/original/ui/portrait_larn_happy.png", "caption": "Хроники Замка Ларна"}
	if low.find("сорок") >= 0 or low.find("брошк") >= 0 or low.find("бус") >= 0:
		return {"path": "res://assets/original/ui/portrait_magpie_fashionista.png", "caption": "Сорока-модница на ветке"}
	if low.find("беляш") >= 0:
		return {"path": "res://assets/original/icons/item_belyash_hot.png", "caption": "Горячий беляш дня"}
	if low.find("горох") >= 0 or low.find("переполох") >= 0 or low.find("ловушк") >= 0:
		return {"path": "res://assets/original/icons/item_sweet_pea_pod.png", "caption": "Вести у Барьера"}
	if low.find("школ") >= 0 or low.find("пухтестат") >= 0 or low.find("берет") >= 0 or low.find("печат") >= 0:
		return {"path": "res://assets/original/icons/icon_puhtestat.png", "caption": "Школа Попухово"}
	if low.find("оркестр") >= 0 or low.find("гимн") >= 0 or low.find("концерт") >= 0 or low.find("флейт") >= 0:
		return {"path": "res://assets/original/icons/icon_orchestra_lyre.png", "caption": "Оркестр Попухово"}
	if low.find("пекарн") >= 0 or low.find("сковород") >= 0 or low.find("пирог") >= 0:
		return {"path": "res://assets/original/icons/dish_berry_pie.png", "caption": "Пекарня в дупле"}
	if low.find("указ") >= 0 or low.find("совет") >= 0:
		return {"path": ICON_COUNCIL_GAVEL, "caption": "Заседание Совета"}
	if low.find("котёл") >= 0 or low.find("казан") >= 0 or low.find("варень") >= 0:
		return {"path": "res://assets/original/ui/cauldron_pot.png", "caption": "Чудеса котла"}
	if low.find("трепух") >= 0 or low.find("баньк") >= 0 or low.find("причёс") >= 0:
		return {"path": "res://assets/original/ui/portrait_wild_trepuh.png", "caption": "Забота о пухе"}
	if low.find("попуховик") >= 0 or low.find("снеж") >= 0:
		return {"path": "res://assets/original/ui/portrait_snezhik.png", "caption": "Зимние рекорды"}
	if low.find("пухстевал") >= 0 or low.find("праздник") >= 0 or low.find("ярмарк") >= 0 or low.find("театр") >= 0:
		return {"path": ICON_THEATER_POSTER, "caption": "Праздник в долине"}
	return {"path": "res://assets/original/ui/prop_newspaper_stand.png", "caption": "Киоск «Попух-Вестника»"}


# ==============================================================================
# ISSUE RENDERING
# ==============================================================================

func _refresh_issue() -> void:
	if FluffSystem.newspaper_issues.is_empty():
		FluffSystem.ensure_today_newspaper()
	var total: int = FluffSystem.newspaper_issues.size()
	if total <= 0:
		return
	_current_issue_idx = clampi(_current_issue_idx, 0, total - 1)
	var issue: Dictionary = (FluffSystem.newspaper_issues[_current_issue_idx] as Dictionary).duplicate(true)
	var is_latest_today: bool = (_current_issue_idx == total - 1) and (int(issue.get("day", -1)) == TimeSystem.total_days)

	# 1) Masthead metadata
	var issue_num: int = int(issue.get("issue_num", _current_issue_idx + 1))
	var year_num: int = int(issue.get("year", TimeSystem.year))
	var season_id: String = str(issue.get("season_id", TimeSystem.season_id))
	var season_name: String = str(issue.get("season_name", SEASON_TITLES.get(season_id, "Лето")))
	var day_of_season: int = int(issue.get("day_of_season", TimeSystem.day_of_season))
	var weather_id: String = str(issue.get("weather_id", TimeSystem.weather_id))
	if is_latest_today:
		weather_id = TimeSystem.weather_id
	var weather_ru: String = str(WEATHER_TITLES.get(weather_id, "Ясно"))

	if _issue_badge_lbl != null:
		_issue_badge_lbl.text = "Выпуск №%d" % issue_num
	if _season_ico != null:
		_season_ico.texture = _load_tex_fallback(str(SEASON_ICONS.get(season_id, "")), ICON_NEWSPAPER)
	if _weather_ico != null:
		_weather_ico.texture = _load_tex_fallback(str(WEATHER_ICONS.get(weather_id, "")), ICON_NEWSPAPER)
	if _meta_ribbon_lbl != null:
		_meta_ribbon_lbl.text = "Г.%d · %s, Д.%d · %s" % [year_num, season_name, day_of_season, weather_ru]

	# 2) Archive nav controls
	if _prev_btn != null:
		_prev_btn.disabled = (_current_issue_idx <= 0)
	if _next_btn != null:
		_next_btn.disabled = (_current_issue_idx >= total - 1)
	if _nav_counter_lbl != null:
		var fresh_tag: String = " · ★ Свежий" if (_current_issue_idx == total - 1) else ""
		_nav_counter_lbl.text = "Выпуск %d из %d · %s, Д.%d%s" % [
			_current_issue_idx + 1,
			total,
			season_name,
			day_of_season,
			fresh_tag,
		]

	# 3) Gather recent deeds (merge live deeds when reading today's latest issue!)
	var deeds: Array[String] = []
	if is_latest_today and not FluffSystem.daily_news_events.is_empty():
		var start_i: int = maxi(0, FluffSystem.daily_news_events.size() - 4)
		for idx in range(FluffSystem.daily_news_events.size() - 1, start_i - 1, -1):
			deeds.append(FluffSystem.daily_news_events[idx])
	else:
		var deeds_raw: Variant = issue.get("recent_deeds", issue.get("deeds", []))
		if typeof(deeds_raw) == TYPE_ARRAY:
			for d_v in (deeds_raw as Array):
				var ds: String = str(d_v).strip_edges()
				if not ds.is_empty():
					deeds.append(ds)
	if deeds.is_empty():
		deeds.append("Гнездюх проветрил мягкие подУхи и заварил свежий чай с клевером.")

	# 4) Lead Story (Suetun)
	var headline: String = str(issue.get("lead_headline", issue.get("headline", "")))
	var lead_body: String = str(issue.get("lead_body", issue.get("lead_story", "")))
	var decree_note: String = str(issue.get("decree_note", ""))
	if is_latest_today and not FluffSystem.daily_news_events.is_empty():
		var newest_deed: String = FluffSystem.daily_news_events[FluffSystem.daily_news_events.size() - 1]
		if not newest_deed.is_empty() and headline != newest_deed:
			headline = newest_deed
			lead_body = "Срочно в номер «Попух-Вестника»! %s Жители Попухово уже обсуждают это на Центральной площади и у самовара в садике Гнездюха." % newest_deed
	if is_latest_today and decree_note.is_empty() and not FluffSystem.council_decrees.is_empty():
		decree_note = _get_latest_decree_note()

	if _lead_headline_lbl != null:
		_lead_headline_lbl.text = headline if not headline.is_empty() else "Доброе утро, Попухово!"
	if _lead_body_lbl != null:
		_lead_body_lbl.text = lead_body

	if _lead_decree_box != null and _lead_decree_lbl != null:
		if not decree_note.is_empty():
			_lead_decree_box.visible = true
			_lead_decree_lbl.text = decree_note
		else:
			_lead_decree_box.visible = false

	var suetun_q: String = str(issue.get("suetun_quote", "Суетун: «Срочно в номер! Самый модный пух сегодня — чистый и искристый!»"))
	if _suetun_quote_lbl != null:
		_suetun_quote_lbl.text = suetun_q
	if _edition_stats_lbl != null:
		_edition_stats_lbl.text = "Тираж: вся долина\nАрхив: %d вып. · %s" % [total, weather_ru]

	var illus_pick: Dictionary = _pick_lead_illustration("%s %s %s" % [headline, lead_body, decree_note])
	var illus_path: String = str(illus_pick.get("path", ""))
	if _lead_illus_rect != null:
		_lead_illus_rect.texture = _load_tex_fallback(illus_path, ICON_NEWSPAPER)
	_apply_lead_illus_framing(illus_path)
	if _lead_illus_caption_lbl != null:
		_lead_illus_caption_lbl.text = str(illus_pick.get("caption", "Гравюра выпуска"))

	# 5) Vnimun's Analytical Fact-Check Column
	var dom_trait: String = FluffSystem.get_dominant_vn_trait()
	var dom_def: Dictionary = DataRegistry.get_vn_trait(dom_trait)
	var dom_name: String = str(dom_def.get("name", "Сердце Уюта"))
	var dom_score: int = int(FluffSystem.vn_traits.get(dom_trait, 0))
	var decrees_cnt: int = FluffSystem.council_decrees.size()
	var decrees_tot: int = maxi(6, DataRegistry.get_council_cases().size())
	var stamps_cnt: int = FluffSystem.get_school_stamp_count()
	var stamps_tot: int = maxi(6, DataRegistry.get_school_teachers().size())
	var groomed_cnt: int = FluffSystem.get_groomed_wild_count()
	var cauldron_cnt: int = FluffSystem.discovered_cauldron_combos.size()

	if _vnimun_path_ico != null:
		_vnimun_path_ico.texture = _resolve_path_icon(dom_trait)
	if _vnimun_path_lbl != null:
		_vnimun_path_lbl.text = "%s (%d)" % [dom_name, dom_score]
	if _vnimun_decrees_lbl != null:
		_vnimun_decrees_lbl.text = "Указы: %d / %d" % [decrees_cnt, decrees_tot]
	if _vnimun_school_lbl != null:
		_vnimun_school_lbl.text = "Школа: %d / %d" % [stamps_cnt, stamps_tot]
	if _vnimun_village_lbl != null:
		_vnimun_village_lbl.text = "Трепухи: %d/7 · Котёл: %d" % [groomed_cnt, cauldron_cnt]

	var vnimun_note: String = str(issue.get("vnimun_note", issue.get("vnimun_quote", "")))
	var records_note: String = str(issue.get("records_note", ""))
	var weather_note: String = str(issue.get("weather_note", ""))
	var vnimun_lines: Array[String] = []
	if not vnimun_note.is_empty():
		vnimun_lines.append(vnimun_note)
	if not records_note.is_empty():
		vnimun_lines.append("✦ Рекорды: %s" % records_note)
	if not weather_note.is_empty():
		vnimun_lines.append("✦ Прогноз: %s" % weather_note)
	if _vnimun_note_lbl != null:
		_vnimun_note_lbl.text = "\n".join(vnimun_lines)

	# 6) Veseluh's Comic / Gossip Corner
	var veseluh_joke: String = str(issue.get("veseluh_joke", issue.get("veseluh_quote", "")))
	var comic_snippet: String = _pick_veseluh_comic(issue_num)
	if _veseluh_joke_lbl != null:
		_veseluh_joke_lbl.text = veseluh_joke
	if _veseluh_extra_lbl != null:
		_veseluh_extra_lbl.text = "✦ Байка дня: %s" % comic_snippet

	# 7) Bottom Strip: Recent Deeds + Upcoming Birthday/Festival Reminder
	_refresh_deeds_strip(deeds)
	_refresh_calendar_reminder()

	PopuhovoTheme.set_scroll_children_pass(_lead_scroll)
	PopuhovoTheme.set_scroll_children_pass(_vnimun_scroll)
	PopuhovoTheme.set_scroll_children_pass(_veseluh_scroll)


func _get_latest_decree_note() -> String:
	var keys: Array = FluffSystem.council_decrees.keys()
	if keys.is_empty():
		return ""
	var last_case_id: String = str(keys[keys.size() - 1])
	var last_choice_id: String = str(FluffSystem.council_decrees.get(last_case_id, ""))
	var cdef: Dictionary = DataRegistry.get_council_case(last_case_id)
	var choices_raw: Variant = cdef.get("choices", [])
	if typeof(choices_raw) == TYPE_ARRAY:
		for c_v in (choices_raw as Array):
			if typeof(c_v) == TYPE_DICTIONARY and str((c_v as Dictionary).get("id", "")) == last_choice_id:
				var cd: Dictionary = c_v as Dictionary
				return "Указ Совета · %s: %s" % [str(cd.get("decree_title", "")), str(cd.get("effect_desc", ""))]
	return ""


func _pick_veseluh_comic(issue_num: int) -> String:
	if FluffSystem.otsi_head_epilogue_done and (issue_num % 2 == 0):
		return "Оци в восторге ходит по Замку на цыпочках — боится разбудить Королевского попушка и Снежинку у себя на макушке! Ларн только смеётся в усы."
	if FluffSystem.belyash_best_score > 0 and (issue_num % 3 == 0):
		return "После забега с горячим беляшом (рекорд: %d очк.) пекари спорят, сколько секунд обычный попушок способен смотреть на румяную корочку и не сделать «хрум»!" % FluffSystem.belyash_best_score
	var idx: int = posmod(issue_num + TimeSystem.day_of_season, VESELUH_COMIC_SNIPPETS.size())
	return VESELUH_COMIC_SNIPPETS[idx]


func _refresh_deeds_strip(deeds: Array[String]) -> void:
	if _deeds_grid == null:
		return
	for ch in _deeds_grid.get_children():
		_deeds_grid.remove_child(ch)
		ch.queue_free()

	var max_items: int = mini(4, deeds.size())
	_deeds_grid.columns = 1 if max_items <= 2 else 2
	for i in range(max_items):
		var item_panel := PanelContainer.new()
		item_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var isb := StyleBoxFlat.new()
		isb.bg_color = Color(0.99, 0.96, 0.89, 0.92)
		isb.border_color = Color("#b89566")
		isb.set_border_width_all(1)
		isb.set_corner_radius_all(4)
		isb.content_margin_left = 7
		isb.content_margin_right = 7
		isb.content_margin_top = 3
		isb.content_margin_bottom = 3
		item_panel.add_theme_stylebox_override("panel", isb)
		_deeds_grid.add_child(item_panel)

		var lbl := PopuhovoTheme.make_label(
			"✦ %s" % deeds[i],
			11,
			NEWSPRINT_INK,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			false
		)
		lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if max_items == 1:
			lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			lbl.clip_text = false
		else:
			lbl.clip_text = true
			lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		lbl.tooltip_text = deeds[i]
		item_panel.add_child(lbl)


func _refresh_calendar_reminder() -> void:
	if _cal_title_lbl == null or _cal_sub_lbl == null:
		return
	var sid: String = TimeSystem.season_id
	var day_num: int = TimeSystem.day_of_season

	var today_fest: Dictionary = DataRegistry.get_festival_for_date(sid, day_num)
	if not today_fest.is_empty():
		var ftitle: String = str(today_fest.get("title", "Праздник Попухово"))
		if _cal_ico != null:
			_cal_ico.texture = _load_tex_fallback(ICON_THEATER_POSTER, ICON_NEWSPAPER)
		if _cal_eyebrow_lbl != null:
			_cal_eyebrow_lbl.text = "★ СЕГОДНЯ ПРАЗДНИК!"
		_cal_title_lbl.text = ftitle
		_cal_sub_lbl.text = "Загляни на Центральную площадь!"
		return

	var today_bds: Array[Dictionary] = DataRegistry.get_birthdays_for_date(sid, day_num)
	if not today_bds.is_empty():
		var bd0: Dictionary = today_bds[0]
		var btitle: String = str(bd0.get("title", "День рождения в Попухово"))
		if _cal_ico != null:
			_cal_ico.texture = _load_tex_fallback(ICON_BIRTHDAY_CAKE, ICON_NEWSPAPER)
		if _cal_eyebrow_lbl != null:
			_cal_eyebrow_lbl.text = "♥ СЕГОДНЯ ДЕНЬ РОЖДЕНИЯ!"
		_cal_title_lbl.text = btitle
		_cal_sub_lbl.text = "Подарок принесёт двойную радость ♥"
		return

	var hl: Dictionary = DataRegistry.get_next_calendar_highlight(sid, day_num)
	if hl.is_empty():
		if _cal_ico != null:
			_cal_ico.texture = _load_tex_fallback(str(SEASON_ICONS.get(sid, "")), ICON_NEWSPAPER)
		if _cal_eyebrow_lbl != null:
			_cal_eyebrow_lbl.text = "♥ АФИША КАЛЕНДАРЯ"
		_cal_title_lbl.text = "Тихие дни в Попухово"
		_cal_sub_lbl.text = "Время для прогулок, чая и указов Совета."
		return

	var hl_kind: String = str(hl.get("kind", "festival"))
	var hl_days: int = int(hl.get("days_away", 1))
	var hl_data_v: Variant = hl.get("data", {})
	var hl_data: Dictionary = hl_data_v as Dictionary if typeof(hl_data_v) == TYPE_DICTIONARY else {}
	var hl_season: String = str(hl_data.get("season", sid))
	var hl_day: int = int(hl_data.get("day", 1))
	var hl_title: String = str(hl_data.get("title", "Ближайший праздник"))

	if _cal_ico != null:
		var ico_path: String = ICON_BIRTHDAY_CAKE if hl_kind == "birthday" else ICON_THEATER_POSTER
		_cal_ico.texture = _load_tex_fallback(ico_path, ICON_NEWSPAPER)
	if _cal_eyebrow_lbl != null:
		_cal_eyebrow_lbl.text = "♥ СКОРО ДЕНЬ РОЖДЕНИЯ" if hl_kind == "birthday" else "★ СКОРО ПРАЗДНИК"
	_cal_title_lbl.text = hl_title
	var season_ru: String = TimeSystem.get_season_title(hl_season)
	_cal_sub_lbl.text = "%s, день %d (через %d дн.)" % [season_ru, hl_day, hl_days]
