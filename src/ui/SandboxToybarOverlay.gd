class_name SandboxToybarOverlay
extends Control

## Non-blocking floating storybook Sandbox Toybar ([V]) & expandable Pocket Crystal Flute ([Q]).
## Allows live walking, kicking yarn, popping bubbles, and playing 8-note flute melodies without locking the world.

const ICON_BUILD := "res://assets/original/ui/icon_sandbox_build.png"
const ICON_PICNIC := "res://assets/original/ui/icon_sandbox_picnic.png"
const ICON_TEA_SET := "res://assets/original/sandbox/sandbox_tea_set.png"
const ICON_YARN := "res://assets/original/sandbox/sandbox_yarn_ball.png"
const ICON_BUBBLES := "res://assets/original/sandbox/sandbox_bubble_wand.png"
const ICON_FLUTE := "res://assets/original/sandbox/sandbox_flute.png"

const TEA_GUEST_MAX := 3
const TEA_GUEST_CATALOG: Array[Dictionary] = [
	{"id": "larn", "name": "Ларн"},
	{"id": "otsi", "name": "Оци"},
	{"id": "swamp_master", "name": "Хозяин болот"},
	{"id": "gnezdyuh", "name": "Гнездюх"},
	{"id": "snezhik", "name": "Снежинка", "requires_snezhik": true},
	{"id": "strawberry_popuh", "name": "Клубничная"},
	{"id": "royal_popuh", "name": "Королевский"},
	{"id": "mint_popuh", "name": "Мятный"},
	{"id": "frost_elder", "name": "Морозный старейшина"},
]

const FLUTE_FREQS: Array[float] = [
	523.25, 587.33, 659.25, 698.46, 783.99, 880.00, 987.77, 1046.50,
]
const FLUTE_NOTES: Array[String] = [
	"До", "Ре", "Ми", "Фа", "Соль", "Ля", "Си", "До²",
]
const FLUTE_KEY_TINTS: Array[Color] = [
	Color(1.0, 0.72, 0.72, 1.0),
	Color(1.0, 0.84, 0.66, 1.0),
	Color(1.0, 0.94, 0.66, 1.0),
	Color(0.76, 0.96, 0.78, 1.0),
	Color(0.70, 0.92, 1.0, 1.0),
	Color(0.76, 0.82, 1.0, 1.0),
	Color(0.90, 0.76, 1.0, 1.0),
	Color(1.0, 0.90, 0.68, 1.0),
]

const SECRET_MELODIES: Array[Dictionary] = [
	{
		"id": "sun_song",
		"title": "Песнь солнца",
		"icon": "★",
		"hint": "1-3-5-8",
		"notes": [0, 2, 4, 7],
		"desc": "Солнечное кольцо цветов и радужные лепестки",
	},
	{
		"id": "friends_call",
		"title": "Зов друзей",
		"icon": "♥",
		"hint": "5-6-5-3",
		"notes": [4, 5, 4, 2],
		"desc": "Созывает ближайших друзей и дарит сердечки",
	},
	{
		"id": "firefly_dance",
		"title": "Танец светлячков",
		"icon": "✦",
		"hint": "3-5-6-8",
		"notes": [2, 4, 5, 7],
		"desc": "Закружит 14 золотисто-бирюзовых светлячков",
	},
]

const BLOCKING_SIBLINGS: Array[String] = [
	"TitleMenu",
	"JournalModal",
	"DialogueBox",
	"PauseMenu",
	"AlbumModal",
	"CalendarModal",
	"SalonWardrobeModal",
	"MinigamesModal",
	"GreenhouseGardenModal",
	"PostboxModal",
	"PuhflixOverlay",
	"SwampMasterModal",
	"DragonCastleModal",
	"WanderingTraderModal",
	"PhotoModeOverlay",
	"CauldronModal",
	"BuildModeOverlay",
	"EndlessHubModal",
	"LoreActivitiesModal",
	"CouncilModal",
	"PuhVestnikModal",
	"SchoolLessonModal",
	"BelyashMinigameOverlay",
	"OrchestraModal",
]

var _dock_vbox: VBoxContainer
var _guest_center: CenterContainer
var _guest_panel: PanelContainer
var _guest_grid: GridContainer
var _guest_count_lbl: Label
var _guest_hint_lbl: Label
var _guest_invite_btn: Button
var _guests_btn: Button
var _guest_card_btns: Dictionary = {}  # species_id -> Button
var _flute_center: CenterContainer
var _flute_panel: PanelContainer
var _toybar_panel: PanelContainer
var _flute_btn: Button
var _flute_status_lbl: Label
var _flute_count_lbl: Label
var _note_btns: Array[Button] = []
var _note_key_glows: Array[float] = []
var _note_hint_glows: Array[float] = []
var _legend_btns: Array[Button] = []

var _guest_picker_open: bool = false
var _selected_tea_guests: Array[String] = []
var _flute_open: bool = false
var _recent_notes: Array[int] = []
var _ui_modal_open: bool = false
var _dialogue_open: bool = false
var _hovered_melody_idx: int = -1
var _preview_seq_id: int = 0
var _last_hud_anchor_y: float = -1.0
var _clock: float = 0.0


func _ready() -> void:
	name = "SandboxToybarOverlay"
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()

	EventBus.flute_requested.connect(_on_flute_requested)
	EventBus.ui_modal_changed.connect(_on_ui_modal_changed)
	EventBus.dialogue_requested.connect(_on_dialogue_requested)
	EventBus.dialogue_closed.connect(_on_dialogue_closed)
	EventBus.build_mode_requested.connect(func(_zone_kind: String) -> void: close_bar())
	EventBus.return_to_title_requested.connect(close_bar)
	EventBus.game_loaded.connect(_on_state_refreshed)
	EventBus.new_game_started.connect(_on_state_refreshed)
	EventBus.story_stage_changed.connect(func(_s: int, _b: int) -> void: _refresh_guest_picker())
	EventBus.friendship_changed.connect(func(_sid: String, _h: int, _d: int) -> void:
		if _guest_picker_open:
			_refresh_guest_picker()
	)

	get_viewport().size_changed.connect(_sync_dock_layout)
	resized.connect(_sync_dock_layout)
	call_deferred("_sync_dock_layout")


# ==============================================================================
# PUBLIC API
# ==============================================================================

func open_bar() -> void:
	if not FluffSystem.is_feature_unlocked("sandbox"):
		AudioSystem.play_ui_click()
		EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint("sandbox"))
		return
	if _is_blocked():
		return
	if not visible:
		visible = true
		AudioSystem.play_ui_click()
	_sync_flute_drawer_state()
	_sync_guest_picker_state()
	_refresh_melody_legend()
	call_deferred("_sync_dock_layout")


func close_bar() -> void:
	_flute_open = false
	_guest_picker_open = false
	_hovered_melody_idx = -1
	_preview_seq_id += 1
	_recent_notes.clear()
	if _flute_panel != null:
		_flute_panel.visible = false
	if _guest_panel != null:
		_guest_panel.visible = false
	_sync_guest_picker_state()
	visible = false


func toggle_bar() -> void:
	if visible:
		AudioSystem.play_ui_click()
		close_bar()
	else:
		if not FluffSystem.is_feature_unlocked("sandbox"):
			AudioSystem.play_ui_click()
			EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint("sandbox"))
			return
		open_bar()


func open_flute() -> void:
	if _is_blocked():
		return
	var was_visible := visible
	visible = true
	_guest_picker_open = false
	_flute_open = true
	_sync_guest_picker_state()
	_sync_flute_drawer_state()
	_refresh_melody_legend()
	if not was_visible:
		AudioSystem.play_page_turn()
	call_deferred("_sync_dock_layout")


func open_guest_picker() -> void:
	if _is_blocked():
		return
	var was_visible := visible
	visible = true
	_flute_open = false
	_guest_picker_open = true
	_sync_flute_drawer_state()
	_refresh_guest_picker()
	_sync_guest_picker_state()
	if not was_visible:
		AudioSystem.play_page_turn()
	call_deferred("_sync_dock_layout")


func toggle_guest_picker() -> void:
	if _guest_picker_open:
		_guest_picker_open = false
		_sync_guest_picker_state()
		call_deferred("_sync_dock_layout")
	else:
		open_guest_picker()


func _on_state_refreshed() -> void:
	_selected_tea_guests.clear()
	_refresh_melody_legend()
	_refresh_guest_picker()


func play_note(idx: int) -> void:
	if idx < 0 or idx >= FLUTE_FREQS.size():
		return
	var freq: float = FLUTE_FREQS[idx]
	var note_name: String = FLUTE_NOTES[idx]
	AudioSystem.play_flute_note(freq)

	if idx < _note_key_glows.size():
		_note_key_glows[idx] = 1.0
	_pulse_note_button(idx)

	_recent_notes.append(idx)
	while _recent_notes.size() > 8:
		_recent_notes.pop_front()

	var player_pos := _get_active_player_pos()
	var matched: Dictionary = _match_secret_melody()
	if not matched.is_empty():
		var melody_id: String = str(matched.get("id", ""))
		var melody_title: String = str(matched.get("title", ""))
		var notes_raw: Variant = matched.get("notes", [])
		var freqs: Array[float] = []
		if notes_raw is Array:
			for n_val in (notes_raw as Array):
				var ni := int(n_val)
				if ni >= 0 and ni < FLUTE_FREQS.size():
					freqs.append(FLUTE_FREQS[ni])
					if ni < _note_key_glows.size():
						_note_key_glows[ni] = 1.25
		AudioSystem.play_flute_melody(freqs)
		FluffSystem.record_flute_melody(melody_id, melody_title)
		EventBus.flute_played.emit(player_pos, idx, freq, melody_title)
		_recent_notes.clear()
		if _flute_status_lbl != null:
			_flute_status_lbl.text = "✦ %s!" % melody_title
			_flute_status_lbl.add_theme_color_override("font_color", PopuhovoTheme.GOLD_ACCENT)
		_refresh_melody_legend()
	else:
		EventBus.flute_played.emit(player_pos, idx, freq, "")
		if _flute_status_lbl != null:
			_flute_status_lbl.text = "♪ %s [%d]" % [note_name, idx + 1]
			_flute_status_lbl.add_theme_color_override("font_color", PopuhovoTheme.CREAM_LIGHT)
	_update_prefix_hints()


# ==============================================================================
# INPUT HANDLING
# ==============================================================================

func _input(event: InputEvent) -> void:
	# Consume 1-8 ONLY when the flute drawer is open so normal hotbar still works when flute is closed!
	if not visible or not _flute_open or _is_blocked():
		return
	if event is InputEventKey:
		var kev := event as InputEventKey
		if kev.pressed and not kev.echo and not kev.ctrl_pressed and not kev.meta_pressed and not kev.alt_pressed:
			var note_idx := _keycode_to_note_idx(kev.physical_keycode)
			if note_idx < 0:
				note_idx = _keycode_to_note_idx(kev.keycode)
			if note_idx >= 0:
				get_viewport().set_input_as_handled()
				play_note(note_idx)


func _unhandled_input(event: InputEvent) -> void:
	if _is_blocked():
		return
	if event.is_action_pressed("toggle_sandbox"):
		get_viewport().set_input_as_handled()
		toggle_bar()
	elif event.is_action_pressed("toggle_flute"):
		get_viewport().set_input_as_handled()
		if visible and _flute_open:
			AudioSystem.play_ui_click()
			_flute_open = false
			_sync_flute_drawer_state()
			call_deferred("_sync_dock_layout")
		else:
			open_flute()


func _keycode_to_note_idx(code: Key) -> int:
	match code:
		KEY_1, KEY_KP_1:
			return 0
		KEY_2, KEY_KP_2:
			return 1
		KEY_3, KEY_KP_3:
			return 2
		KEY_4, KEY_KP_4:
			return 3
		KEY_5, KEY_KP_5:
			return 4
		KEY_6, KEY_KP_6:
			return 5
		KEY_7, KEY_KP_7:
			return 6
		KEY_8, KEY_KP_8:
			return 7
	return -1


# ==============================================================================
# SIGNAL HANDLERS & GUARDS
# ==============================================================================

func _on_flute_requested() -> void:
	if _is_blocked():
		return
	open_flute()


func _on_ui_modal_changed(is_blocking: bool) -> void:
	_ui_modal_open = is_blocking
	if is_blocking and visible:
		close_bar()


func _on_dialogue_requested(_id: String, _npc: Node) -> void:
	_dialogue_open = true
	if visible:
		close_bar()


func _on_dialogue_closed() -> void:
	_dialogue_open = false


func _is_blocked() -> bool:
	if _ui_modal_open or _dialogue_open:
		return true
	var root := get_tree().root
	if root != null and root.get_node_or_null("Main/ParallaxTravelScene") != null:
		return true
	var parent := get_parent()
	if parent == null:
		return false
	for sib_name in BLOCKING_SIBLINGS:
		var n := parent.get_node_or_null(sib_name) as Control
		if n != null and n.visible:
			return true
	var cutscene := parent.get_node_or_null("StoryCutsceneOverlay")
	if cutscene != null and cutscene.has_method("is_modal_open") and bool(cutscene.is_modal_open()):
		return true
	return false


func _get_active_player_pos() -> Vector2:
	for p in get_tree().get_nodes_in_group("player"):
		if p != null and is_instance_valid(p) and p is Node2D and (p as Node2D).is_visible_in_tree():
			return (p as Node2D).global_position
	return Vector2.ZERO


# ==============================================================================
# UI CONSTRUCTION
# ==============================================================================

func _build_ui() -> void:
	_dock_vbox = VBoxContainer.new()
	_dock_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dock_vbox.alignment = BoxContainer.ALIGNMENT_END
	_dock_vbox.add_theme_constant_override("separation", 8)
	add_child(_dock_vbox)

	# 0. Expandable Cozy Tea Party Guest Picker Popover (sits above the toybar)
	_guest_center = CenterContainer.new()
	_guest_center.visible = false
	_guest_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dock_vbox.add_child(_guest_center)

	_guest_panel = PanelContainer.new()
	_guest_panel.visible = false
	_guest_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_guest_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_guest_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(16, 12))
	_guest_center.add_child(_guest_panel)

	var guest_vbox := VBoxContainer.new()
	guest_vbox.add_theme_constant_override("separation", 8)
	_guest_panel.add_child(guest_vbox)

	var g_head := HBoxContainer.new()
	g_head.add_theme_constant_override("separation", 8)
	g_head.alignment = BoxContainer.ALIGNMENT_CENTER
	guest_vbox.add_child(g_head)

	var g_ico := TextureRect.new()
	g_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	g_ico.custom_minimum_size = Vector2(24, 24)
	g_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	g_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists(ICON_TEA_SET):
		g_ico.texture = load(ICON_TEA_SET) as Texture2D
	g_head.add_child(g_ico)

	var g_title := PopuhovoTheme.make_label(
		"Гости на чаепитие",
		16,
		PopuhovoTheme.GOLD_ACCENT,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	g_title.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	g_title.add_theme_color_override("font_outline_color", Color(0.14, 0.06, 0.02, 0.92))
	g_title.add_theme_constant_override("outline_size", 2)
	g_head.add_child(g_title)

	var g_spacer := Control.new()
	g_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g_head.add_child(g_spacer)

	_guest_count_lbl = PopuhovoTheme.make_label(
		"Выбрано: 0 / 3",
		13,
		PopuhovoTheme.CREAM_LIGHT,
		HORIZONTAL_ALIGNMENT_RIGHT,
		false,
		true
	)
	_guest_count_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	g_head.add_child(_guest_count_lbl)

	var g_close_btn := Button.new()
	g_close_btn.text = "✕"
	g_close_btn.custom_minimum_size = Vector2(28, 28)
	g_close_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	g_close_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	g_close_btn.focus_mode = Control.FOCUS_NONE
	g_close_btn.tooltip_text = "Свернуть выбор гостей"
	g_close_btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	g_close_btn.add_theme_font_size_override("font_size", 13)
	g_close_btn.add_theme_color_override("font_color", PopuhovoTheme.CREAM_LIGHT)
	g_close_btn.add_theme_color_override("font_hover_color", PopuhovoTheme.GOLD_ACCENT)
	g_close_btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_normal.png", 4, 2))
	g_close_btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_hover.png", 4, 2))
	g_close_btn.add_theme_stylebox_override("pressed", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_pressed.png", 4, 2))
	g_close_btn.pressed.connect(func() -> void:
		AudioSystem.play_ui_click()
		_guest_picker_open = false
		_sync_guest_picker_state()
		call_deferred("_sync_dock_layout")
	)
	g_head.add_child(g_close_btn)

	_guest_grid = GridContainer.new()
	_guest_grid.columns = 3
	_guest_grid.add_theme_constant_override("h_separation", 6)
	_guest_grid.add_theme_constant_override("v_separation", 6)
	guest_vbox.add_child(_guest_grid)

	_guest_hint_lbl = PopuhovoTheme.make_label(
		"Выберите до 3 друзей — плед расстелется сам, а гости принесут +1♥!",
		12,
		Color(0.93, 0.87, 0.74, 0.94),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		false
	)
	_guest_hint_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	guest_vbox.add_child(_guest_hint_lbl)

	var g_actions := HBoxContainer.new()
	g_actions.add_theme_constant_override("separation", 8)
	g_actions.alignment = BoxContainer.ALIGNMENT_CENTER
	guest_vbox.add_child(g_actions)

	var preset_larn_otsi := PopuhovoTheme.make_hud_pill_button(
		"✦ Позвать Ларна и Оци",
		"",
		13,
		Vector2(214, 36),
		true,
		10
	)
	preset_larn_otsi.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	preset_larn_otsi.tooltip_text = "Мгновенно позвать Ларна и Оци на уютное чаепитие!"
	preset_larn_otsi.pressed.connect(func() -> void:
		_emit_tea_party_invite(["larn", "otsi"])
	)
	g_actions.add_child(preset_larn_otsi)

	_guest_invite_btn = PopuhovoTheme.make_hud_pill_button(
		"Позвать на чаепитие!",
		ICON_TEA_SET,
		13,
		Vector2(252, 36),
		false,
		10
	)
	_guest_invite_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if _guest_invite_btn.has_meta("pill_icon"):
		var inv_ico := _guest_invite_btn.get_meta("pill_icon") as TextureRect
		if inv_ico != null:
			inv_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			inv_ico.custom_minimum_size = Vector2(22, 22)
	_guest_invite_btn.tooltip_text = "Пригласить выбранных друзей за чайный плед"
	_guest_invite_btn.pressed.connect(func() -> void:
		if _selected_tea_guests.is_empty():
			return
		_emit_tea_party_invite(_selected_tea_guests.duplicate())
	)
	g_actions.add_child(_guest_invite_btn)

	# 1. Expandable Pocket Crystal Flute Drawer (sits directly above the toybar)
	_flute_center = CenterContainer.new()
	_flute_center.visible = false
	_flute_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dock_vbox.add_child(_flute_center)

	_flute_panel = PanelContainer.new()
	_flute_panel.visible = false
	_flute_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_flute_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_flute_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(16, 11))
	_flute_center.add_child(_flute_panel)

	var flute_vbox := VBoxContainer.new()
	flute_vbox.add_theme_constant_override("separation", 7)
	_flute_panel.add_child(flute_vbox)

	# Flute header row
	var head_row := HBoxContainer.new()
	head_row.add_theme_constant_override("separation", 8)
	head_row.alignment = BoxContainer.ALIGNMENT_CENTER
	flute_vbox.add_child(head_row)

	var f_ico := TextureRect.new()
	f_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	f_ico.custom_minimum_size = Vector2(24, 24)
	f_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	f_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists(ICON_FLUTE):
		f_ico.texture = load(ICON_FLUTE) as Texture2D
	head_row.add_child(f_ico)

	var title_lbl := PopuhovoTheme.make_label(
		"Карманная хрустальная свирелька",
		16,
		PopuhovoTheme.GOLD_ACCENT,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	title_lbl.add_theme_color_override("font_outline_color", Color(0.14, 0.06, 0.02, 0.92))
	title_lbl.add_theme_constant_override("outline_size", 2)
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head_row.add_child(title_lbl)

	var orch_jump_btn := PopuhovoTheme.make_hud_pill_button(
		"♪ Оркестр Попухово",
		"",
		12,
		Vector2(154, 28),
		false,
		8
	)
	orch_jump_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	orch_jump_btn.tooltip_text = "Открыть музыкальную полянку и хор из 5 попушков"
	orch_jump_btn.pressed.connect(func() -> void:
		close_bar()
		EventBus.orchestra_requested.emit()
	)
	head_row.add_child(orch_jump_btn)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head_row.add_child(spacer)

	_flute_status_lbl = PopuhovoTheme.make_label(
		"[1]–[8]",
		13,
		PopuhovoTheme.CREAM_LIGHT,
		HORIZONTAL_ALIGNMENT_RIGHT,
		false,
		true
	)
	_flute_status_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	head_row.add_child(_flute_status_lbl)

	_flute_count_lbl = PopuhovoTheme.make_label(
		"0/3 ♪",
		12,
		PopuhovoTheme.GOLD_ACCENT,
		HORIZONTAL_ALIGNMENT_RIGHT,
		false,
		true
	)
	_flute_count_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	head_row.add_child(_flute_count_lbl)

	# 8-note C-major scale crystal keys
	var keys_row := HBoxContainer.new()
	keys_row.add_theme_constant_override("separation", 6)
	keys_row.alignment = BoxContainer.ALIGNMENT_CENTER
	flute_vbox.add_child(keys_row)

	for i in range(FLUTE_NOTES.size()):
		var kbtn := _make_flute_key_button(i)
		keys_row.add_child(kbtn)
		_note_btns.append(kbtn)
		_note_key_glows.append(0.0)
		_note_hint_glows.append(0.0)

	# Compact secret melodies legend & quick-play hint row
	var legend_row := HBoxContainer.new()
	legend_row.add_theme_constant_override("separation", 6)
	legend_row.alignment = BoxContainer.ALIGNMENT_CENTER
	flute_vbox.add_child(legend_row)

	var hint_lead := PopuhovoTheme.make_label(
		"Мелодии:",
		12,
		Color(0.92, 0.84, 0.68, 0.92),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	hint_lead.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	legend_row.add_child(hint_lead)

	for m_idx in range(SECRET_MELODIES.size()):
		var m_def: Dictionary = SECRET_MELODIES[m_idx]
		var lbtn := _make_legend_pill_button(m_idx, m_def)
		legend_row.add_child(lbtn)
		_legend_btns.append(lbtn)
		if m_idx < SECRET_MELODIES.size() - 1:
			var dot_lbl := PopuhovoTheme.make_label("·", 13, Color(0.84, 0.72, 0.52, 0.80), HORIZONTAL_ALIGNMENT_CENTER, false, true)
			dot_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			legend_row.add_child(dot_lbl)

	# 2. Row 1: Sandbox Toybar Dock
	var bar_center := CenterContainer.new()
	bar_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dock_vbox.add_child(bar_center)

	_toybar_panel = PanelContainer.new()
	_toybar_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_toybar_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_toybar_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 8))
	bar_center.add_child(_toybar_panel)

	var bar_hbox := HBoxContainer.new()
	bar_hbox.add_theme_constant_override("separation", 6)
	bar_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_toybar_panel.add_child(bar_hbox)

	var build_btn := _make_toybar_button(
		_loc_or_fallback("SANDBOX_BTN_BUILD", "Стройка [B]"),
		ICON_BUILD,
		"Открыть режим украшения двора и дома [B]",
		124.0
	)
	build_btn.pressed.connect(func() -> void:
		if not FluffSystem.is_feature_unlocked("nest_build"):
			AudioSystem.play_ui_click()
			EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint("nest_build"))
			return
		close_bar()
		EventBus.build_mode_requested.emit("")
	)
	bar_hbox.add_child(build_btn)

	var picnic_btn := _make_toybar_button(
		_loc_or_fallback("SANDBOX_BTN_PICNIC", "Пикник"),
		ICON_PICNIC,
		"Расстелить уютный плед с фарфоровым сервизом (нажми рядом снова, чтобы сложить)",
		102.0
	)
	picnic_btn.pressed.connect(func() -> void:
		EventBus.picnic_requested.emit()
	)
	bar_hbox.add_child(picnic_btn)

	_guests_btn = _make_toybar_button(
		"Гости",
		ICON_TEA_SET,
		"Выбрать до 3 друзей (включая Ларна, Оци и Хозяина болот!) и позвать на чаепитие",
		114.0
	)
	_guests_btn.pressed.connect(func() -> void:
		toggle_guest_picker()
	)
	bar_hbox.add_child(_guests_btn)

	var yarn_btn := _make_toybar_button(
		_loc_or_fallback("SANDBOX_BTN_BALL", "Клубок"),
		ICON_YARN,
		"Бросить вязаный клубок — пинай его вместе с друзьями!",
		102.0
	)
	yarn_btn.pressed.connect(func() -> void:
		EventBus.toy_spawn_requested.emit("yarn_ball")
	)
	bar_hbox.add_child(yarn_btn)

	var bubbles_btn := _make_toybar_button(
		_loc_or_fallback("SANDBOX_BTN_BUBBLES", "Пузыри"),
		ICON_BUBBLES,
		"Надуть радужные мыльные пузырьки волшебной палочкой и лопать их в полёте!",
		104.0
	)
	bubbles_btn.pressed.connect(func() -> void:
		EventBus.toy_spawn_requested.emit("bubbles")
	)
	bar_hbox.add_child(bubbles_btn)

	_flute_btn = _make_toybar_button(
		_loc_or_fallback("SANDBOX_BTN_FLUTE", "Свирелька [Q]"),
		ICON_FLUTE,
		"Открыть Карманную хрустальную свирельку и сыграть тайные мелодии [Q]",
		140.0
	)
	_flute_btn.pressed.connect(func() -> void:
		_flute_open = not _flute_open
		if _flute_open:
			_guest_picker_open = false
			_sync_guest_picker_state()
		_sync_flute_drawer_state()
		call_deferred("_sync_dock_layout")
	)
	bar_hbox.add_child(_flute_btn)

	var close_btn := _make_close_button()
	close_btn.pressed.connect(close_bar)
	bar_hbox.add_child(close_btn)

	_refresh_guest_picker()


func _loc_or_fallback(key: String, fallback: String) -> String:
	var val := DataRegistry.loc(key)
	return fallback if val == key or val.is_empty() else val


func _make_toybar_button(label_text: String, icon_path: String, tip: String, min_w: float = 104.0) -> Button:
	var btn := PopuhovoTheme.make_hud_pill_button(
		label_text,
		icon_path,
		13,
		Vector2(min_w, 40),
		false,
		9
	)
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if btn.has_meta("pill_icon"):
		var ico := btn.get_meta("pill_icon") as TextureRect
		if ico != null:
			ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			ico.custom_minimum_size = Vector2(24, 24)
	btn.tooltip_text = tip
	return btn


func _make_close_button() -> Button:
	var btn := Button.new()
	btn.text = "✕"
	btn.custom_minimum_size = Vector2(38, 40)
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.tooltip_text = "Скрыть панель песочницы [V]"
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", 15)
	btn.add_theme_color_override("font_color", PopuhovoTheme.CREAM_LIGHT)
	btn.add_theme_color_override("font_hover_color", PopuhovoTheme.GOLD_ACCENT)
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.GOLD_ACCENT)
	btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_normal.png", 6, 4))
	btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_hover.png", 6, 4))
	btn.add_theme_stylebox_override("pressed", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_pressed.png", 6, 4))
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())
	return btn


func _make_flute_key_style(bg_col: Color, border_col: Color, pressed_offset: bool = false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.border_width_left = 2
	sb.border_width_right = 2
	sb.border_width_top = 2
	sb.border_width_bottom = 3 if not pressed_offset else 2
	sb.corner_radius_top_left = 6
	sb.corner_radius_top_right = 6
	sb.corner_radius_bottom_left = 6
	sb.corner_radius_bottom_right = 6
	sb.content_margin_left = 4
	sb.content_margin_right = 4
	sb.content_margin_top = 4 if not pressed_offset else 5
	sb.content_margin_bottom = 4 if not pressed_offset else 3
	return sb


func _make_flute_key_button(idx: int) -> Button:
	var tint := FLUTE_KEY_TINTS[idx % FLUTE_KEY_TINTS.size()]
	var base_bg := Color(0.98, 0.95, 0.87, 1.0).lerp(tint, 0.24)
	var hover_bg := Color(1.0, 0.98, 0.92, 1.0).lerp(tint, 0.36)
	var press_bg := Color(1.0, 0.94, 0.72, 1.0).lerp(tint, 0.45)

	var btn := Button.new()
	btn.text = ""
	btn.custom_minimum_size = Vector2(58, 48)
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.tooltip_text = "%s [%d]" % [FLUTE_NOTES[idx], idx + 1]
	btn.add_theme_stylebox_override("normal", _make_flute_key_style(base_bg, Color(0.46, 0.28, 0.14, 0.95), false))
	btn.add_theme_stylebox_override("hover", _make_flute_key_style(hover_bg, Color(0.86, 0.62, 0.20, 1.0), false))
	btn.add_theme_stylebox_override("pressed", _make_flute_key_style(press_bg, Color(0.98, 0.78, 0.24, 1.0), true))

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 0)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(vbox)

	var num_lbl := PopuhovoTheme.make_label(
		str(idx + 1),
		11,
		Color(0.52, 0.30, 0.12, 0.92),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	num_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	num_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(num_lbl)

	var note_lbl := PopuhovoTheme.make_label(
		FLUTE_NOTES[idx],
		15,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	note_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	note_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(note_lbl)

	var note_index := idx
	btn.pressed.connect(func() -> void: play_note(note_index))
	return btn


func _make_legend_pill_button(m_idx: int, m_def: Dictionary) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, 24)
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.flat = true
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", 12)
	btn.add_theme_color_override("font_color", PopuhovoTheme.CREAM_LIGHT)
	btn.add_theme_color_override("font_hover_color", PopuhovoTheme.GOLD_ACCENT)
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.GOLD_ACCENT)
	btn.text = "%s %s" % [str(m_def.get("icon", "♪")), str(m_def.get("hint", ""))]
	btn.tooltip_text = "%s (%s) — %s. Нажми, чтобы подсветить ноты!" % [
		str(m_def.get("title", "")),
		str(m_def.get("hint", "")),
		str(m_def.get("desc", "")),
	]

	var hover_sb := StyleBoxFlat.new()
	hover_sb.bg_color = Color(0.99, 0.85, 0.38, 0.18)
	hover_sb.corner_radius_top_left = 4
	hover_sb.corner_radius_top_right = 4
	hover_sb.corner_radius_bottom_left = 4
	hover_sb.corner_radius_bottom_right = 4
	hover_sb.content_margin_left = 5
	hover_sb.content_margin_right = 5
	var empty_sb := StyleBoxEmpty.new()
	empty_sb.content_margin_left = 5
	empty_sb.content_margin_right = 5
	btn.add_theme_stylebox_override("normal", empty_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", hover_sb)

	var idx_copy := m_idx
	btn.mouse_entered.connect(func() -> void: _hovered_melody_idx = idx_copy)
	btn.mouse_exited.connect(func() -> void:
		if _hovered_melody_idx == idx_copy:
			_hovered_melody_idx = -1
	)
	btn.pressed.connect(func() -> void: _preview_melody_hint(idx_copy))
	return btn


# ==============================================================================
# FLUTE MELODY LOGIC, FEEDBACK & LAYOUT
# ==============================================================================

func _match_secret_melody() -> Dictionary:
	if _recent_notes.size() < 4:
		return {}
	var start := _recent_notes.size() - 4
	for m_def in SECRET_MELODIES:
		var notes_raw: Variant = m_def.get("notes", [])
		if not (notes_raw is Array) or (notes_raw as Array).size() != 4:
			continue
		var seq := notes_raw as Array
		var matched := true
		for i in range(4):
			if _recent_notes[start + i] != int(seq[i]):
				matched = false
				break
		if matched:
			return m_def
	return {}


func _update_prefix_hints() -> void:
	for i in range(_note_hint_glows.size()):
		_note_hint_glows[i] = 0.0
	if _recent_notes.is_empty():
		return
	for m_def in SECRET_MELODIES:
		var notes_raw: Variant = m_def.get("notes", [])
		if not (notes_raw is Array) or (notes_raw as Array).size() != 4:
			continue
		var seq := notes_raw as Array
		for plen in range(mini(3, _recent_notes.size()), 0, -1):
			var ok := true
			var offset := _recent_notes.size() - plen
			for j in range(plen):
				if _recent_notes[offset + j] != int(seq[j]):
					ok = false
					break
			if ok:
				var next_key := int(seq[plen])
				if next_key >= 0 and next_key < _note_hint_glows.size():
					_note_hint_glows[next_key] = maxf(_note_hint_glows[next_key], 0.85)
				break


func _preview_melody_hint(m_idx: int) -> void:
	if m_idx < 0 or m_idx >= SECRET_MELODIES.size():
		return
	var m_def: Dictionary = SECRET_MELODIES[m_idx]
	var notes_raw: Variant = m_def.get("notes", [])
	if not (notes_raw is Array):
		return
	var seq := notes_raw as Array
	_preview_seq_id += 1
	var my_seq_id := _preview_seq_id
	if _flute_status_lbl != null:
		_flute_status_lbl.text = "%s %s (%s)" % [
			str(m_def.get("icon", "♪")),
			str(m_def.get("title", "")),
			str(m_def.get("hint", "")),
		]
		_flute_status_lbl.add_theme_color_override("font_color", PopuhovoTheme.GOLD_ACCENT)

	for step_i in range(seq.size()):
		var k_idx := int(seq[step_i])
		var delay := float(step_i) * 0.24
		var timer := get_tree().create_timer(delay)
		timer.timeout.connect(func() -> void:
			if not is_instance_valid(self) or not visible or not _flute_open or _preview_seq_id != my_seq_id:
				return
			if k_idx >= 0 and k_idx < FLUTE_FREQS.size():
				AudioSystem.play_flute_note(FLUTE_FREQS[k_idx], 0.22, 0.11)
				_note_key_glows[k_idx] = 0.95
				_pulse_note_button(k_idx)
		)


func _pulse_note_button(idx: int) -> void:
	if idx < 0 or idx >= _note_btns.size():
		return
	var btn := _note_btns[idx]
	if btn == null or not is_instance_valid(btn):
		return
	btn.pivot_offset = btn.size * 0.5
	var tw := create_tween()
	tw.tween_property(btn, "scale", Vector2(1.08, 1.08), 0.07).set_trans(Tween.TRANS_SINE)
	tw.tween_property(btn, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_SINE)


func _sync_flute_drawer_state() -> void:
	if _flute_center != null:
		_flute_center.visible = _flute_open
	if _flute_panel != null:
		_flute_panel.visible = _flute_open
	if _flute_btn != null:
		_flute_btn.modulate = Color(1.12, 1.06, 0.84, 1.0) if _flute_open else Color.WHITE


func _sync_guest_picker_state() -> void:
	if _guest_center != null:
		_guest_center.visible = _guest_picker_open
	if _guest_panel != null:
		_guest_panel.visible = _guest_picker_open
	if _guests_btn != null:
		_guests_btn.modulate = Color(1.12, 1.06, 0.84, 1.0) if _guest_picker_open else Color.WHITE


func _make_guest_card_style(selected: bool, hovered: bool = false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	if selected:
		sb.bg_color = Color(0.99, 0.94, 0.78, 1.0) if not hovered else Color(1.0, 0.97, 0.84, 1.0)
		sb.border_color = Color(0.95, 0.72, 0.20, 1.0)
	else:
		sb.bg_color = Color(0.28, 0.18, 0.12, 0.94) if not hovered else Color(0.36, 0.24, 0.16, 0.98)
		sb.border_color = Color(0.62, 0.44, 0.28, 0.85) if not hovered else Color(0.86, 0.66, 0.34, 0.95)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(7)
	sb.content_margin_left = 7
	sb.content_margin_right = 7
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	return sb


func _refresh_guest_picker() -> void:
	if _guest_grid == null:
		return
	var rescued_snezhik := FluffSystem.is_snezhinka_rescued()
	if not rescued_snezhik and _selected_tea_guests.has("snezhik"):
		_selected_tea_guests.erase("snezhik")

	for ch in _guest_grid.get_children():
		_guest_grid.remove_child(ch)
		ch.queue_free()
	_guest_card_btns.clear()

	for entry in TEA_GUEST_CATALOG:
		var sid := str(entry.get("id", ""))
		if bool(entry.get("requires_snezhik", false)) and not rescued_snezhik:
			continue
		var label_name := str(entry.get("name", sid))
		var is_sel := _selected_tea_guests.has(sid)
		var hearts := FluffSystem.get_villager_hearts(sid)

		var btn := Button.new()
		btn.text = ""
		btn.custom_minimum_size = Vector2(188, 36)
		btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.focus_mode = Control.FOCUS_NONE
		btn.tooltip_text = "%s (%d/5 ♥) — нажми, чтобы %s" % [
			label_name,
			hearts,
			"убрать из списка" if is_sel else "пригласить на чаепитие",
		]
		btn.add_theme_stylebox_override("normal", _make_guest_card_style(is_sel, false))
		btn.add_theme_stylebox_override("hover", _make_guest_card_style(is_sel, true))
		btn.add_theme_stylebox_override("pressed", _make_guest_card_style(true, true))

		var row := HBoxContainer.new()
		row.set_anchors_preset(Control.PRESET_FULL_RECT)
		row.add_theme_constant_override("separation", 6)
		row.alignment = BoxContainer.ALIGNMENT_BEGIN
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(row)

		var pad_l := Control.new()
		pad_l.custom_minimum_size = Vector2(4, 0)
		pad_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(pad_l)

		var p_ico := TextureRect.new()
		p_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		p_ico.custom_minimum_size = Vector2(24, 24)
		p_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		p_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		p_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		p_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var p_path := PopuhovoTheme.get_portrait_path(sid)
		if ResourceLoader.exists(p_path):
			p_ico.texture = load(p_path) as Texture2D
		row.add_child(p_ico)

		var name_lbl := PopuhovoTheme.make_label(
			label_name,
			13,
			PopuhovoTheme.INK_DARK if is_sel else PopuhovoTheme.CREAM_LIGHT,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			true
		)
		name_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(name_lbl)

		var badge_lbl := PopuhovoTheme.make_label(
			"✓" if is_sel else "♥%d" % hearts,
			12,
			Color(0.56, 0.30, 0.04, 1.0) if is_sel else Color(0.95, 0.78, 0.66, 0.85),
			HORIZONTAL_ALIGNMENT_RIGHT,
			false,
			true
		)
		badge_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		badge_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		badge_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(badge_lbl)

		var pad_r := Control.new()
		pad_r.custom_minimum_size = Vector2(6, 0)
		pad_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(pad_r)

		var sid_copy := sid
		btn.pressed.connect(func() -> void: _toggle_tea_guest(sid_copy))
		_guest_grid.add_child(btn)
		_guest_card_btns[sid] = btn

	_sync_guest_picker_footer()


func _toggle_tea_guest(species_id: String) -> void:
	AudioSystem.play_ui_click()
	if _selected_tea_guests.has(species_id):
		_selected_tea_guests.erase(species_id)
		if _guest_hint_lbl != null:
			_guest_hint_lbl.text = "Выберите до 3 друзей — плед расстелется сам, а гости принесут +1♥!"
			_guest_hint_lbl.add_theme_color_override("font_color", Color(0.93, 0.87, 0.74, 0.94))
	elif _selected_tea_guests.size() >= TEA_GUEST_MAX:
		if _guest_hint_lbl != null:
			_guest_hint_lbl.text = "Можно выбрать не больше 3 гостей — снимите галочку, чтобы заменить друга!"
			_guest_hint_lbl.add_theme_color_override("font_color", PopuhovoTheme.GOLD_ACCENT)
	else:
		_selected_tea_guests.append(species_id)
		if _guest_hint_lbl != null:
			_guest_hint_lbl.text = "Отличная компания! Нажмите «Позвать на чаепитие!», чтобы начать."
			_guest_hint_lbl.add_theme_color_override("font_color", Color(0.93, 0.87, 0.74, 0.94))
	_refresh_guest_picker()


func _sync_guest_picker_footer() -> void:
	var cnt := _selected_tea_guests.size()
	if _guest_count_lbl != null:
		_guest_count_lbl.text = "Выбрано: %d / %d" % [cnt, TEA_GUEST_MAX]
		_guest_count_lbl.add_theme_color_override("font_color", PopuhovoTheme.GOLD_ACCENT if cnt > 0 else PopuhovoTheme.CREAM_LIGHT)
	if _guest_invite_btn != null:
		_guest_invite_btn.disabled = (cnt == 0)
		var txt := "Позвать на чаепитие!" if cnt == 0 else "Позвать на чаепитие! (%d)" % cnt
		PopuhovoTheme.set_hud_pill_content(_guest_invite_btn, txt)
		_guest_invite_btn.modulate = Color(1.0, 1.0, 1.0, 1.0) if cnt > 0 else Color(0.75, 0.70, 0.64, 0.75)


func _emit_tea_party_invite(chosen_ids: Array) -> void:
	if chosen_ids.is_empty():
		return
	_guest_picker_open = false
	_sync_guest_picker_state()
	call_deferred("_sync_dock_layout")
	EventBus.tea_party_invite_requested.emit(chosen_ids)


func _refresh_melody_legend() -> void:
	var known := FluffSystem.flute_melodies_played
	var discovered_count := 0
	for i in range(mini(_legend_btns.size(), SECRET_MELODIES.size())):
		var m_def: Dictionary = SECRET_MELODIES[i]
		var mid := str(m_def.get("id", ""))
		var found := known.has(mid)
		if found:
			discovered_count += 1
		var btn := _legend_btns[i]
		if btn != null:
			var mark := " ✓" if found else ""
			btn.text = "%s %s%s" % [str(m_def.get("icon", "♪")), str(m_def.get("hint", "")), mark]
			btn.add_theme_color_override("font_color", PopuhovoTheme.GOLD_ACCENT if found else PopuhovoTheme.CREAM_LIGHT)
	if _flute_count_lbl != null:
		_flute_count_lbl.text = "%d/%d ♪" % [discovered_count, SECRET_MELODIES.size()]


func _compute_bottom_clearance_y() -> float:
	var vp_h := get_viewport_rect().size.y
	var default_bottom := vp_h - 118.0
	var parent := get_parent()
	if parent == null:
		return default_bottom
	var hud := parent.get_node_or_null("Hud") as Control
	if hud == null or not hud.visible:
		return vp_h - 24.0

	var top_y := default_bottom
	var bbar_val: Variant = hud.get("_bottom_bar")
	if bbar_val is Control and is_instance_valid(bbar_val):
		var bbar := bbar_val as Control
		if bbar.visible and bbar.size.y > 10.0:
			top_y = minf(top_y, bbar.global_position.y - 8.0)

	var prompt_val: Variant = hud.get("_prompt_panel")
	if prompt_val is Control and is_instance_valid(prompt_val):
		var prompt := prompt_val as Control
		if prompt.visible and prompt.size.y > 8.0:
			top_y = minf(top_y, prompt.global_position.y - 8.0)

	return clampf(top_y, 120.0, vp_h - 24.0)


func _sync_dock_layout() -> void:
	if _dock_vbox == null:
		return
	var vp := get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	_dock_vbox.reset_size()
	var need := _dock_vbox.get_combined_minimum_size()
	var s := clampf(minf((vp.x - 24.0) / maxf(1.0, need.x), (vp.y - 160.0) / maxf(1.0, need.y)), 0.65, 1.0)
	var bottom_y := _compute_bottom_clearance_y()
	_last_hud_anchor_y = bottom_y
	_dock_vbox.size = need
	_dock_vbox.pivot_offset = Vector2(need.x * 0.5, need.y)
	_dock_vbox.scale = Vector2(s, s)
	_dock_vbox.position = Vector2(roundf((vp.x - need.x) * 0.5), roundf(bottom_y - need.y))


func _process(delta: float) -> void:
	if not visible:
		return
	_clock += delta

	# Keep dock positioned cleanly above HUD bottom bar & interact prompt
	var target_bottom := _compute_bottom_clearance_y()
	if absf(target_bottom - _last_hud_anchor_y) > 2.0:
		_sync_dock_layout()

	if not _flute_open:
		return

	# Animate crystal key play glow + gentle melody hint highlight
	var hover_notes: Array[int] = []
	if _hovered_melody_idx >= 0 and _hovered_melody_idx < SECRET_MELODIES.size():
		var nr: Variant = SECRET_MELODIES[_hovered_melody_idx].get("notes", [])
		if nr is Array:
			for nv in (nr as Array):
				hover_notes.append(int(nv))

	var pulse := 0.55 + 0.45 * sin(_clock * 6.0)
	for i in range(_note_btns.size()):
		if _note_key_glows[i] > 0.0:
			_note_key_glows[i] = maxf(0.0, _note_key_glows[i] - delta * 2.6)
		var g := _note_key_glows[i]
		var hint_g := _note_hint_glows[i]
		if hover_notes.has(i):
			hint_g = maxf(hint_g, 0.90)
		var btn := _note_btns[i]
		if btn == null:
			continue
		if g > 0.02:
			btn.modulate = Color(1.0 + g * 0.22, 1.0 + g * 0.16, 1.0 - g * 0.12, 1.0)
		elif hint_g > 0.02:
			var a := hint_g * pulse
			btn.modulate = Color(1.0 + a * 0.14, 1.0 + a * 0.10, 1.0 - a * 0.16, 1.0)
		else:
			btn.modulate = Color.WHITE
