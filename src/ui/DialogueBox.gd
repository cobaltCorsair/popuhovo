class_name DialogueBox
extends Control

## Cozy carved birch-and-wood dialogue frame with live portraits & typewriter reveal.

const TYPE_SPEED := 54.0

const NEST_ICON_MAP := {
	"nest_royal_door": "res://assets/placeholder/glade_nest/nest_royal_snezhik.png",
	"nest_kindergarten_door": "res://assets/placeholder/glade_nest/nest_kindergarten_twin.png",
	"nest_herbalist_door": "res://assets/placeholder/glade_nest/nest_mushroom_healer.png",
	"nest_post_door": "res://assets/placeholder/glade_nest/nest_post_office.png",
	"nest_pumpkin_door": "res://assets/placeholder/glade_nest/nest_pumpkin_autumn.png",
	"nest_bakery_door": "res://assets/placeholder/glade_nest/nest_stump_bakery.png",
	"nest_burrow_door": "res://assets/placeholder/glade_nest/nest_burrow_low.png",
	"barter_stump_interact": "res://assets/placeholder/glade_nest/village/barter_stump_pie.png",
	"village_signpost": "res://assets/placeholder/glade_nest/village/street_signpost.png",
	"altar_puhaltar": "res://assets/placeholder/glade_nest/village/altar_puhaltar.png",
	"stage_teatralnaya": "res://assets/placeholder/glade_nest/village/stage_teatralnaya.png",
	"magic_pond_shore": "res://assets/placeholder/glade_nest/bushes/bush_bog_cotton_reeds.png",
	"barrier_edge": "res://assets/placeholder/glade_nest/mossy_boulder.png",
	"bramble_hollow": "res://assets/placeholder/glade_nest/bushes/bush_bramble.png",
	"landmark_school": "res://assets/placeholder/glade_nest/village/landmark_school_class.png",
	"landmark_hot_spring": "res://assets/placeholder/glade_nest/village/landmark_hot_spring.png",
	"landmark_sandbox": "res://assets/placeholder/glade_nest/village/landmark_puhdyuna_sandbox.png",
	"landmark_greenhouse": "res://assets/placeholder/glade_nest/village/landmark_greenhouse.png",
	"puhflix_1": "res://assets/original/interior/prop_puhflix_mirror.png",
	"puhflix_2": "res://assets/original/interior/prop_puhflix_mirror.png",
	"puhflix_3": "res://assets/original/interior/prop_puhflix_mirror.png",
	"nest_diary_royal": "res://assets/original/interior/prop_bookshelf_diary.png",
	"nest_diary_kindergarten": "res://assets/original/interior/prop_bookshelf_diary.png",
	"nest_diary_bakery": "res://assets/original/interior/prop_bookshelf_diary.png",
	"nest_diary_herbalist": "res://assets/original/interior/prop_bookshelf_diary.png",
	"nest_diary_post": "res://assets/original/interior/prop_bookshelf_diary.png",
	"nest_diary_pumpkin": "res://assets/original/interior/prop_bookshelf_diary.png",
	"nest_diary_burrow": "res://assets/original/interior/prop_bookshelf_diary.png",
	"nest_diary_school": "res://assets/original/interior/prop_bookshelf_diary.png",
	"nest_diary_wigwam": "res://assets/original/interior/prop_bookshelf_diary.png",
}

const POPUSHOK_PORTRAIT_MAP := {
	"intro_wings_ready": "player_baby",
	"story_tummy_rumble": "player_baby",
	"story_heard_squeak": "player_baby",
	"trepuh_dirty": "wild_trepuh",
	"trepuh_follow_to_bath": "wild_trepuh",
	"trepuh_clean": "snezhik",
	"snezhinka_rescued": "snezhik",
	"snezhinka_escort_chat": "snezhik",
	"snezhinka_arrived_gnezdyuh": "gnezdyuh",
	"mint_school_greet": "mint_popuh",
	"solar_spring_greet": "solar_popuh",
	"gnezdyuh_sandbox_greet": "gnezdyuh",
	"strawberry_greenhouse_greet": "strawberry_popuh",
	"crystal_shore_mint": "mint_popuh",
	"bramble_thicket_berry": "lingon_popuh",
	"bramble_trepuh_grump": "bramble_trepuh",
	"bramble_trepuh_shy": "plum_trepuh",
	"bramble_trepuh_fire": "pine_trepuh",
	"bramble_trepuh_grove": "grove_trepuh",
	"bramble_trepuh_sleepy": "sleepy_trepuh",
	"marsh_keeper_greet": "marsh_popuh",
	"marsh_trepuh_wisps": "bog_trepuh",
	"marsh_trepuh_berry": "bog_berry_trepuh",
	"fire_popuh_greet": "fire_popuh",
	"fire_popuh_healer_clean": "fire_popuh",
	"blueberry_quest_start": "blueberry_popuh",
	"blueberry_wait_poem": "blueberry_popuh",
	"blueberry_check_pawprint": "blueberry_popuh",
	"blueberry_wait_strawberry": "blueberry_popuh",
	"blueberry_quest_complete": "blueberry_popuh",
	"blueberry_happy_after": "blueberry_popuh",
	"strawberry_give_poem": "strawberry_popuh",
	"strawberry_still_upset": "strawberry_popuh",
	"strawberry_forgive_blueberry": "strawberry_popuh",
	"strawberry_happy_after": "strawberry_popuh",
	"healer_grumble_poem": "healer_trepuh",
	"healer_confront_culprit": "healer_trepuh",
	"healer_after_confess": "healer_trepuh",
	"healer_clean_after": "healer_popuh",
	"snezhinka_snowflake_stolen": "snezhik_nostar",
	"snezhinka_wait_snowflake": "snezhik_nostar",
	"snezhinka_snowflake_returned": "snezhik",
	"bramble_snowflake_thief": "bramble_trepuh",
	"bramble_trepuh_grump_clean": "bramble_trepuh",
	"bramble_trepuh_shy_clean": "plum_trepuh",
	"bramble_trepuh_fire_clean": "pine_trepuh",
	"bramble_trepuh_grove_clean": "grove_trepuh",
	"bramble_trepuh_sleepy_clean": "sleepy_trepuh",
	"marsh_trepuh_wisps_clean": "bog_trepuh",
	"marsh_trepuh_berry_clean": "bog_berry_trepuh",
	"snow_elder_greet": "frost_elder",
	"snow_elder_beacon_lit": "frost_elder",
	"snow_aurora_greet": "aurora_snezhik",
	"snow_aurora_beacon_lit": "aurora_snezhik",
	"snow_pine_greet": "pine_snezhik",
	"snow_pine_beacon_lit": "pine_snezhik",
	"gnezdyuh_kindergarten_greet": "gnezdyuh",
	"fire_spring_quest_start": "fire_popuh",
	"fire_spring_wait_stone": "fire_popuh",
	"fire_spring_quest_complete": "fire_popuh",
	"fire_spring_happy_after": "fire_popuh",
	"pie_festival_quest_start": "gnezdyuh",
	"pie_festival_wait_ingredients": "gnezdyuh",
	"pie_festival_quest_complete": "gnezdyuh",
	"pie_festival_happy_after": "gnezdyuh",
	"school_book_quest_start": "mint_popuh",
	"school_book_wait_clue": "mint_popuh",
	"school_book_quest_complete": "mint_popuh",
	"school_book_happy_after": "mint_popuh",
	"swamp_master_greet": "swamp_master",
	"swamp_master_blessed": "swamp_master_happy",
	"larn_greet": "larn",
	"otsi_greet": "otsi",
	"castle_pie_basket_intro": "otsi_pie",
	"castle_trepuhokos_inspect": "otsi_dramatic",
	"castle_mirror_call": "otsi_dramatic",
	"castle_pie_trial": "swamp_master_happy",
	"castle_play_4acts": "otsi_happy",
}

var _panel: PanelContainer
var _portrait_popushok: AnimatedPopushokPortrait
var _portrait_bust_frame: Control
var _portrait_bust: AnimatedPopushokPortrait
var _portrait_bust_clip: Panel
var _portrait_bust_border: Panel
var _portrait_prop_frame: Control
var _portrait_prop: TextureRect
var _speaker: Label
var _hearts_lbl: Label
var _body: Label
var _gift_tray: PanelContainer
var _gift_flow: HFlowContainer
var _order_btn: Button
var _gift_btn: Button
var _care_btn: Button
var _companion_btn: Button
var _action_btn: Button
var _next_btn: Button

var _lines: Array = []
var _line_speakers: Array = []
var _current_dialogue_id: String = ""
var _current_npc_species: String = ""
var _active_order_id: String = ""
var _tray_mode: String = "gift"
var _line_idx: int = 0
var _full_text: String = ""
var _reveal_pos: float = 0.0
var _npc_ref: Node = null
var _action_id: String = ""


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	_build_ui()
	EventBus.dialogue_requested.connect(_on_dialogue_requested)


func _build_ui() -> void:
	var dlg_root := Control.new()
	dlg_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dlg_root.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	dlg_root.grow_vertical = Control.GROW_DIRECTION_BEGIN
	dlg_root.offset_left = 96
	dlg_root.offset_right = -96
	dlg_root.offset_top = -240
	dlg_root.offset_bottom = -14
	add_child(dlg_root)

	_panel = PanelContainer.new()
	_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_panel.offset_left = 48
	_panel.offset_right = 0
	_panel.offset_top = -172
	_panel.offset_bottom = 0
	var dlg_style := PopuhovoTheme.make_dialogue_box(18, 10)
	dlg_style.content_margin_left = 132
	dlg_style.content_margin_top = 18
	dlg_style.content_margin_bottom = 16
	_panel.add_theme_stylebox_override("panel", dlg_style)
	dlg_root.add_child(_panel)

	var right_vbox := VBoxContainer.new()
	right_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_vbox.add_theme_constant_override("separation", 5)
	_panel.add_child(right_vbox)

	# Compact frameless speaker portrait sitting cleanly on the left edge
	_portrait_popushok = PopuhovoTheme.make_popushok_portrait("player_baby", "crown_grey", 3)
	_portrait_popushok.position = Vector2(2, 4)
	_portrait_popushok.scale = Vector2(0.84, 0.84)
	dlg_root.add_child(_portrait_popushok)

	# Clipped bottom-aligned bust portrait frame for humanoid speakers (Larn, Otsi, Swamp Master)
	var bust_slot := PopuhovoTheme.make_bust_portrait_frame(
		"larn",
		Color(0.95, 0.91, 0.82, 1.0),
		Color(0.42, 0.25, 0.12, 1.0),
		Vector2(144.0, 142.0),
		2,
		false
	)
	_portrait_bust_frame = bust_slot["frame"]
	_portrait_bust = bust_slot["portrait"]
	_portrait_bust_clip = bust_slot["clip_panel"]
	_portrait_bust_border = bust_slot["border_panel"]
	_portrait_bust_frame.visible = false
	dlg_root.add_child(_portrait_bust_frame)

	_portrait_prop_frame = PopuhovoTheme.make_prop_medallion("", 148)
	_portrait_prop_frame.visible = false
	_portrait_prop_frame.position = Vector2(14, 10)
	dlg_root.add_child(_portrait_prop_frame)
	_portrait_prop = _portrait_prop_frame.get_node("Icon") as TextureRect

	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 10)
	right_vbox.add_child(name_row)

	var nameplate := PanelContainer.new()
	nameplate.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	nameplate.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(16, 4))
	name_row.add_child(nameplate)

	_speaker = PopuhovoTheme.make_label("", 20, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, true)
	_speaker.add_theme_color_override("font_outline_color", Color(0.16, 0.08, 0.03, 0.95))
	_speaker.add_theme_constant_override("outline_size", 2)
	nameplate.add_child(_speaker)

	_hearts_lbl = PopuhovoTheme.make_label("", 17, Color(0.84, 0.22, 0.34, 1.0), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_hearts_lbl.visible = false
	name_row.add_child(_hearts_lbl)

	_body = PopuhovoTheme.make_label("", 18, PopuhovoTheme.INK_DARK)
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.add_theme_constant_override("line_spacing", 2)
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_vbox.add_child(_body)

	_gift_tray = PanelContainer.new()
	_gift_tray.visible = false
	_gift_tray.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_gift_tray.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_gift_tray.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_gift_tray.offset_left = 142
	_gift_tray.offset_right = 0
	_gift_tray.offset_top = -242
	_gift_tray.offset_bottom = -176
	_gift_tray.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_box(12, 8))
	dlg_root.add_child(_gift_tray)

	_gift_flow = HFlowContainer.new()
	_gift_flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gift_flow.add_theme_constant_override("h_separation", 6)
	_gift_flow.add_theme_constant_override("v_separation", 6)
	_gift_tray.add_child(_gift_flow)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_END
	btn_row.add_theme_constant_override("separation", 8)
	right_vbox.add_child(btn_row)

	_order_btn = _make_dlg_btn(DataRegistry.loc("DLG_BTN_ORDER"), Vector2(126, 40))
	_order_btn.visible = false
	_order_btn.pressed.connect(_on_order_pressed)
	btn_row.add_child(_order_btn)

	_gift_btn = _make_dlg_btn(DataRegistry.loc("DLG_BTN_GIFT"), Vector2(114, 40))
	_gift_btn.visible = false
	_gift_btn.pressed.connect(_toggle_gift_tray)
	btn_row.add_child(_gift_btn)

	_care_btn = _make_dlg_btn(DataRegistry.loc("DLG_BTN_CARE"), Vector2(138, 40))
	_care_btn.visible = false
	_care_btn.pressed.connect(_on_care_btn_pressed)
	btn_row.add_child(_care_btn)

	_companion_btn = _make_dlg_btn(DataRegistry.loc("DLG_BTN_COMPANION_INVITE"), Vector2(132, 40))
	_companion_btn.visible = false
	_companion_btn.pressed.connect(_on_companion_btn_pressed)
	btn_row.add_child(_companion_btn)

	_action_btn = PopuhovoTheme.make_button("", "", 15, Vector2(140, 42), 30)
	_action_btn.visible = false
	_action_btn.pressed.connect(_on_action_pressed)
	btn_row.add_child(_action_btn)

	_next_btn = PopuhovoTheme.make_button("%s [E / Space]" % DataRegistry.loc("DLG_NEXT"), "", 15, Vector2(176, 42), 26)
	_next_btn.pressed.connect(_advance_or_skip)
	btn_row.add_child(_next_btn)


func _on_dialogue_requested(dialogue_id: String, npc_ref: Node) -> void:
	var cfg := DataRegistry.get_dialogue(dialogue_id)
	if cfg.is_empty():
		return
	_npc_ref = npc_ref
	_current_dialogue_id = dialogue_id
	_lines = cfg.get("lines", [])
	_line_speakers = cfg.get("line_speakers", [])
	_line_idx = 0
	_speaker.text = DataRegistry.loc(str(cfg.get("speaker_key", "")))

	if POPUSHOK_PORTRAIT_MAP.has(dialogue_id):
		var sp_id := str(POPUSHOK_PORTRAIT_MAP[dialogue_id])
		var acc_id := ("crown_gold" if FluffSystem.is_gold_crown() else "crown_grey") if sp_id == "player_baby" else ""
		_set_speaker_portrait(sp_id, acc_id)
	elif NEST_ICON_MAP.has(dialogue_id) and ResourceLoader.exists(str(NEST_ICON_MAP[dialogue_id])):
		_portrait_prop.texture = load(str(NEST_ICON_MAP[dialogue_id]))
		_portrait_prop_frame.visible = true
		_portrait_popushok.visible = false
		if _portrait_bust_frame != null:
			_portrait_bust_frame.visible = false
	else:
		_set_speaker_portrait("player_baby", "crown_gold" if FluffSystem.is_gold_crown() else "crown_grey")

	var act: Dictionary = cfg.get("action", {})
	if not act.is_empty():
		_action_id = str(act.get("id", ""))
		_action_btn.text = DataRegistry.loc(str(act.get("label_key", "")))
		_action_btn.visible = true
	else:
		_action_id = ""
		_action_btn.visible = false

	if _gift_tray != null:
		_gift_tray.visible = false
	_current_npc_species = ""
	_active_order_id = ""
	if npc_ref != null and (npc_ref is NpcPopushok or (npc_ref.get("species_id") != null and not str(npc_ref.get("species_id")).is_empty())):
		_current_npc_species = str(npc_ref.get("species_id"))
	var giftable := (not _current_npc_species.is_empty()) and (dialogue_id != "trepuh_dirty" and dialogue_id != "trepuh_follow_to_bath")
	if _hearts_lbl != null:
		_hearts_lbl.visible = giftable
		if giftable:
			_hearts_lbl.text = _format_hearts(FluffSystem.get_villager_hearts(_current_npc_species))
	if _gift_btn != null:
		_gift_btn.visible = giftable
	_refresh_care_button()
	_refresh_companion_button()
	if _order_btn != null:
		_order_btn.visible = false
		if giftable:
			var ord := FluffSystem.get_active_order_for_villager(_current_npc_species)
			if not ord.is_empty():
				var oid := str(ord.get("id", ""))
				if FluffSystem.can_complete_order(oid):
					_active_order_id = oid
					var req_def := DataRegistry.get_item(str(ord.get("item_id", "")))
					var req_name := DataRegistry.loc(str(req_def.get("name_key", "")))
					_order_btn.text = "📦 Отдать: %s" % req_name
					_order_btn.visible = true

	_show_current_line()
	visible = true


func _set_speaker_portrait(sp_id: String, acc_id: String = "") -> void:
	if _portrait_prop_frame != null:
		_portrait_prop_frame.visible = false
	if AnimatedPopushokPortrait.is_bust_species(sp_id) and _portrait_bust_frame != null:
		var bg_col := Color(0.95, 0.91, 0.82, 1.0)
		var border_col := Color(0.42, 0.25, 0.12, 1.0)
		if sp_id.begins_with("larn"):
			bg_col = Color(0.89, 0.93, 0.98, 1.0)
			border_col = Color(0.30, 0.44, 0.66, 0.96)
		elif sp_id.begins_with("otsi"):
			bg_col = Color(0.98, 0.92, 0.86, 1.0)
			border_col = Color(0.66, 0.24, 0.24, 0.96)
		elif sp_id.begins_with("swamp_master"):
			bg_col = Color(0.86, 0.92, 0.82, 1.0)
			border_col = Color(0.32, 0.46, 0.28, 0.96)
		if _portrait_bust_clip != null:
			var csb := _portrait_bust_clip.get_theme_stylebox("panel") as StyleBoxFlat
			if csb != null:
				csb.bg_color = bg_col
		if _portrait_bust_border != null:
			var bsb := _portrait_bust_border.get_theme_stylebox("panel") as StyleBoxFlat
			if bsb != null:
				bsb.border_color = border_col
		PopuhovoTheme.update_popushok_portrait(_portrait_bust, sp_id, acc_id)
		_portrait_bust_frame.visible = true
		if _portrait_popushok != null:
			_portrait_popushok.visible = false
	else:
		PopuhovoTheme.update_popushok_portrait(_portrait_popushok, sp_id, acc_id)
		if _portrait_popushok != null:
			_portrait_popushok.visible = true
		if _portrait_bust_frame != null:
			_portrait_bust_frame.visible = false


func _show_current_line() -> void:
	if _line_idx < _line_speakers.size():
		var ls: Dictionary = _line_speakers[_line_idx]
		var sp_key := str(ls.get("speaker_key", ""))
		if not sp_key.is_empty():
			_speaker.text = DataRegistry.loc(sp_key)
		var port_id := str(ls.get("portrait", "player_baby"))
		var acc_id := str(ls.get("acc", ""))
		_set_speaker_portrait(port_id, acc_id)
	if _line_idx < _lines.size():
		_full_text = DataRegistry.loc(str(_lines[_line_idx]))
		_reveal_pos = 0.0
		_body.text = _full_text
		_body.visible_characters = 0
	call_deferred("_sync_portrait_anchors")


func _sync_portrait_anchors() -> void:
	if _panel == null:
		return
	var slot_cx := 88.0
	var panel_cy := _panel.position.y + _panel.size.y * 0.5
	if _portrait_popushok != null:
		var ps := _portrait_popushok.custom_minimum_size
		if ps.x <= 0.0:
			ps = _portrait_popushok.size
		var fit := minf(0.86, minf(152.0 / maxf(1.0, ps.x), 146.0 / maxf(1.0, ps.y)))
		_portrait_popushok.scale = Vector2(fit, fit)
		_portrait_popushok.position = Vector2(
			roundf(slot_cx - ps.x * fit * 0.5),
			roundf(panel_cy - ps.y * fit * 0.5)
		)
	if _portrait_bust_frame != null:
		_portrait_bust_frame.position = Vector2(16.0, _panel.position.y + roundf((_panel.size.y - 142.0) * 0.5))
	if _portrait_prop_frame != null:
		_portrait_prop_frame.position = Vector2(14.0, _panel.position.y + roundf((_panel.size.y - 148.0) * 0.5))
	if _gift_tray != null and _gift_tray.get_parent_control() != null:
		var rel_bottom := _panel.position.y - _gift_tray.get_parent_control().size.y - 6.0
		_gift_tray.offset_bottom = rel_bottom
		_gift_tray.offset_top = rel_bottom - 48.0


func _make_dlg_btn(label: String, min_sz: Vector2) -> Button:
	var btn := Button.new()
	btn.text = label
	btn.custom_minimum_size = min_sz
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color(0.08, 0.03, 0.01, 1.0))
	btn.add_theme_color_override("font_disabled_color", Color(0.35, 0.24, 0.16, 0.78))
	btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_button_style("ui_btn_compact_normal.png", 16, 7, true))
	btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_button_style("ui_btn_compact_hover.png", 16, 7, true))
	btn.add_theme_stylebox_override("pressed", PopuhovoTheme.make_button_style("ui_btn_compact_pressed.png", 16, 8, true))
	btn.add_theme_stylebox_override("disabled", PopuhovoTheme.make_button_style("ui_btn_compact_disabled.png", 16, 7, true))
	return btn


func _format_hearts(hearts: int) -> String:
	var s := ""
	for i in range(5):
		s += "♥" if i < hearts else "♡"
	return s


func _toggle_gift_tray() -> void:
	if _gift_tray == null:
		return
	AudioSystem.play_ui_click()
	if _gift_tray.visible and _tray_mode == "gift":
		_gift_tray.visible = false
		return
	_tray_mode = "gift"
	_gift_tray.visible = true
	_populate_gift_tray()


func _refresh_care_button() -> void:
	if _care_btn == null:
		return
	var show_care := FluffSystem.is_wild_trepuh_species(_current_npc_species) and not FluffSystem.is_wild_popushok_groomed(_current_npc_species) and _current_dialogue_id != "bramble_snowflake_thief"
	_care_btn.visible = show_care
	if not show_care:
		return
	var care_owned := FluffSystem.get_owned_care_items()
	if care_owned.is_empty():
		_care_btn.disabled = true
		_care_btn.text = DataRegistry.loc("DLG_BTN_CARE_NEED")
		_care_btn.tooltip_text = "Смастери Пуховую чесалку, Мятный бальзам или Шёлковый шампунь во вкладке «Рецепты»"
	elif care_owned.size() == 1:
		var cid := care_owned[0]
		var cdef := DataRegistry.get_item(cid)
		var cname := DataRegistry.loc(str(cdef.get("name_key", cid)))
		_care_btn.disabled = false
		_care_btn.text = "✨ %s" % cname
		_care_btn.tooltip_text = "Применить %s для ухода за пухом" % cname
	else:
		_care_btn.disabled = false
		_care_btn.text = DataRegistry.loc("DLG_BTN_CARE")
		_care_btn.tooltip_text = "Выбрать средство ухода (чесалка, бальзам или шампунь)"


func _on_care_btn_pressed() -> void:
	var care_owned := FluffSystem.get_owned_care_items()
	if care_owned.is_empty():
		return
	if care_owned.size() == 1:
		_on_care_chosen(care_owned[0])
		return
	if _gift_tray == null:
		return
	AudioSystem.play_ui_click()
	if _gift_tray.visible and _tray_mode == "care":
		_gift_tray.visible = false
		return
	_tray_mode = "care"
	_gift_tray.visible = true
	_populate_care_tray()


func _populate_care_tray() -> void:
	if _gift_flow == null:
		return
	for ch in _gift_flow.get_children():
		ch.queue_free()
	var care_owned := FluffSystem.get_owned_care_items()
	if care_owned.is_empty():
		_gift_flow.add_child(PopuhovoTheme.make_label("Нет средств ухода — загляни в «Рецепты»!", 14, PopuhovoTheme.INK_MUTED))
		return
	for cid in care_owned:
		var def := DataRegistry.get_item(cid)
		var cname := DataRegistry.loc(str(def.get("name_key", cid)))
		var cnt := int(FluffSystem.inventory.get(cid, 0))
		var h_hint := "+3 ♥" if cid == "silk_shampoo" else "+2 ♥"
		var cbtn := _make_dlg_btn("%s (×%d · %s)" % [cname, cnt, h_hint], Vector2(0, 36))
		var ip := str(def.get("icon", ""))
		if ResourceLoader.exists(ip):
			cbtn.icon = load(ip)
		cbtn.tooltip_text = "Применить %s для бережного ухода за пухом" % cname
		var chosen := cid
		cbtn.pressed.connect(func() -> void: _on_care_chosen(chosen))
		_gift_flow.add_child(cbtn)


func _on_care_chosen(care_item_id: String) -> void:
	if _current_npc_species.is_empty():
		return
	var res := FluffSystem.groom_wild_popushok(_current_npc_species, care_item_id)
	if not bool(res.get("ok", false)):
		return
	if _gift_tray != null:
		_gift_tray.visible = false
	if _care_btn != null:
		_care_btn.visible = false
	if _hearts_lbl != null:
		_hearts_lbl.text = _format_hearts(int(res.get("hearts", 0)))
	AudioSystem.play_celebrate_chord()
	_full_text = str(res.get("reply", "Пиии-мух! Спасибо за мягкий и чистый пух!"))
	_body.text = _full_text
	_body.visible_characters = -1


func _populate_gift_tray() -> void:
	if _gift_flow == null:
		return
	for ch in _gift_flow.get_children():
		ch.queue_free()

	var dishes: Array[String] = []
	var crafts: Array[String] = []
	var others: Array[String] = []
	for k in FluffSystem.inventory.keys():
		var iid := str(k)
		if int(FluffSystem.inventory[k]) <= 0:
			continue
		var def := DataRegistry.get_item(iid)
		var cat := str(def.get("category", "berry"))
		if cat == "dish":
			dishes.append(iid)
		elif cat == "craft":
			crafts.append(iid)
		else:
			others.append(iid)
	dishes.sort()
	crafts.sort()
	others.sort()
	var owned := dishes
	owned.append_array(crafts)
	owned.append_array(others)

	if owned.is_empty():
		_gift_flow.add_child(PopuhovoTheme.make_label("Корзинка пуста — собери ягоды или приготовь блюдо!", 14, PopuhovoTheme.INK_MUTED))
		return

	var favs := FluffSystem.get_discovered_favorites(_current_npc_species)
	for iid in owned:
		var def := DataRegistry.get_item(iid)
		var iname := DataRegistry.loc(str(def.get("name_key", iid)))
		var cnt := int(FluffSystem.inventory.get(iid, 0))
		var is_fav := favs.has(iid)
		var gbtn := _make_dlg_btn("%s×%d" % ["★ " if is_fav else "", cnt], Vector2(64, 34))
		var ip := str(def.get("icon", ""))
		if ResourceLoader.exists(ip):
			gbtn.icon = load(ip)
		gbtn.tooltip_text = "%s (%d шт.) — подарить" % [iname, cnt]
		var chosen := iid
		gbtn.pressed.connect(func() -> void: _on_gift_chosen(chosen))
		_gift_flow.add_child(gbtn)


func _on_gift_chosen(item_id: String) -> void:
	if _current_npc_species.is_empty():
		return
	var res := FluffSystem.give_gift_to_villager(_current_npc_species, item_id)
	if not bool(res.get("ok", false)):
		return
	if _gift_tray != null:
		_gift_tray.visible = false
	if _hearts_lbl != null:
		_hearts_lbl.text = _format_hearts(int(res.get("hearts", 0)))
	var tier := str(res.get("tier", "normal"))
	if tier == "love":
		AudioSystem.play_celebrate_chord()
	else:
		AudioSystem.play_berry_pick()
	if _npc_ref != null and _npc_ref.get("visual") != null:
		_npc_ref.visual.play_action("sing" if tier == "love" else "greet", 1.1)
	_full_text = str(res.get("reply", "Спасибо за подарок!"))
	_body.text = _full_text
	_body.visible_characters = -1


func _on_order_pressed() -> void:
	if _active_order_id.is_empty():
		return
	var res := FluffSystem.complete_order(_active_order_id)
	if not bool(res.get("ok", false)):
		return
	var od: Dictionary = res.get("order", {})
	_active_order_id = ""
	if _order_btn != null:
		_order_btn.visible = false
	if _hearts_lbl != null and not _current_npc_species.is_empty():
		_hearts_lbl.text = _format_hearts(FluffSystem.get_villager_hearts(_current_npc_species))
	AudioSystem.play_celebrate_chord()
	if _npc_ref != null and _npc_ref.get("visual") != null:
		_npc_ref.visual.play_action("sing", 1.2)
	var bdef := DataRegistry.get_item(str(od.get("reward_item", "")))
	var bname := DataRegistry.loc(str(bdef.get("name_key", "")))
	_full_text = "Ура, мой заказ «%s» готов! Вот благодарность для тебя (+%d ♥, +%d%% Короны, +%d %s)!" % [
		str(od.get("title", "")),
		int(od.get("hearts_reward", 2)),
		int(od.get("crown_reward", 2)),
		int(od.get("reward_count", 1)),
		bname,
	]
	_body.text = _full_text
	_body.visible_characters = -1


func _process(delta: float) -> void:
	if not visible:
		return
	_sync_portrait_anchors()
	var typing := false
	if _body.visible_characters != -1 and _body.visible_characters < _full_text.length():
		_reveal_pos += TYPE_SPEED * delta
		_body.visible_characters = mini(int(_reveal_pos), _full_text.length())
		if _body.visible_characters >= _full_text.length():
			_body.visible_characters = -1
		else:
			typing = true
	if _portrait_popushok != null:
		_portrait_popushok.is_talking = typing and _portrait_popushok.visible
	if _portrait_bust != null:
		_portrait_bust.is_talking = typing and _portrait_bust_frame != null and _portrait_bust_frame.visible


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("toggle_pause"):
		get_viewport().set_input_as_handled()
		_close()
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("puff") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_advance_or_skip()


func _advance_or_skip() -> void:
	if _body.visible_characters != -1 and _body.visible_characters < _full_text.length():
		_body.visible_characters = -1
		return
	_line_idx += 1
	if _line_idx >= _lines.size():
		_close()
	else:
		_show_current_line()


func _refresh_companion_button() -> void:
	if _companion_btn == null:
		return
	var ok := (not _current_npc_species.is_empty()) and FluffSystem.can_invite_companion(_current_npc_species)
	_companion_btn.visible = ok
	if ok:
		var is_cur := FluffSystem.active_companion_id == _current_npc_species
		_companion_btn.text = DataRegistry.loc("DLG_BTN_COMPANION_DISMISS" if is_cur else "DLG_BTN_COMPANION_INVITE")


func _on_companion_btn_pressed() -> void:
	if _current_npc_species.is_empty():
		return
	var is_cur := FluffSystem.active_companion_id == _current_npc_species
	FluffSystem.set_companion("" if is_cur else _current_npc_species)
	_refresh_companion_button()


func _on_action_pressed() -> void:
	if _action_id == "wash_trepuh" and _npc_ref != null:
		if _npc_ref.has_method("start_leading_to_bath"):
			_npc_ref.start_leading_to_bath()
		elif _npc_ref.has_method("wash_into_clean_popushok"):
			_npc_ref.wash_into_clean_popushok()
	elif _action_id == "open_swamp_master":
		_close()
		EventBus.swamp_master_requested.emit(0)
		return
	elif _action_id == "open_dragon_castle":
		_close()
		EventBus.dragon_castle_requested.emit(0)
		return
	elif _action_id == "open_dragon_castle_trepuhokos":
		_close()
		EventBus.dragon_castle_requested.emit(1)
		return
	elif _action_id == "open_dragon_castle_trial":
		_close()
		EventBus.dragon_castle_requested.emit(3)
		return
	elif not _action_id.is_empty() and _npc_ref != null and _npc_ref.has_method("perform_action"):
		_npc_ref.perform_action(_action_id)
	_close()


func _close() -> void:
	var closing_id := _current_dialogue_id
	_current_dialogue_id = ""
	_current_npc_species = ""
	_active_order_id = ""
	if _gift_tray != null:
		_gift_tray.visible = false
	if _portrait_popushok != null:
		_portrait_popushok.is_talking = false
	if _portrait_bust != null:
		_portrait_bust.is_talking = false
	visible = false
	_npc_ref = null
	EventBus.dialogue_closed.emit()
	if closing_id == "intro_wings_ready":
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_INTRO_HINT"))
	elif closing_id == "crystal_shore_mint":
		FluffSystem.mark_arc_flag("arc2_mint_talked")
	elif closing_id in ["bramble_thicket_berry", "bramble_trepuh_grump", "bramble_trepuh_shy", "bramble_trepuh_fire", "bramble_trepuh_grove", "bramble_trepuh_sleepy", "bramble_trepuh_grump_clean", "bramble_trepuh_shy_clean", "bramble_trepuh_fire_clean", "bramble_trepuh_grove_clean", "bramble_trepuh_sleepy_clean"]:
		FluffSystem.mark_arc_flag("arc3_trepuh_talked")
	elif closing_id == "marsh_keeper_greet" or (closing_id in ["swamp_master_greet", "swamp_master_blessed"] and get_tree().root.get_node_or_null("Main/MagicMarshesScene") != null):
		FluffSystem.mark_arc_flag("arc4_keeper_talked")
	elif closing_id in ["snow_elder_greet", "snow_elder_beacon_lit", "snow_aurora_greet", "snow_aurora_beacon_lit", "snow_pine_greet", "snow_pine_beacon_lit"]:
		FluffSystem.mark_arc_flag("arc5_elder_talked")
	elif closing_id == "blueberry_quest_start":
		FluffSystem.advance_poetry_quest(1)
	elif closing_id == "strawberry_give_poem":
		FluffSystem.advance_poetry_quest(2, "clue_poem")
	elif closing_id == "blueberry_check_pawprint":
		FluffSystem.advance_poetry_quest(2, "clue_pawprint")
	elif closing_id == "healer_confront_culprit":
		FluffSystem.advance_poetry_quest(3, "clue_confession")
	elif closing_id == "strawberry_forgive_blueberry":
		FluffSystem.advance_poetry_quest(4)
	elif closing_id == "blueberry_quest_complete":
		FluffSystem.advance_poetry_quest(5)
	elif closing_id == "snezhinka_snowflake_stolen":
		FluffSystem.advance_snowflake_quest(1)
	elif closing_id == "snezhinka_snowflake_returned":
		FluffSystem.advance_snowflake_quest(3)
	elif closing_id == "fire_spring_quest_start":
		FluffSystem.advance_fire_spring_quest(1)
	elif closing_id == "fire_spring_warm_stone":
		FluffSystem.advance_fire_spring_quest(2)
	elif closing_id == "fire_spring_quest_complete":
		FluffSystem.advance_fire_spring_quest(3)
	elif closing_id == "pie_festival_quest_start":
		FluffSystem.advance_pie_festival_quest(1)
	elif closing_id == "pie_festival_bake":
		FluffSystem.advance_pie_festival_quest(2)
	elif closing_id == "pie_festival_quest_complete":
		FluffSystem.advance_pie_festival_quest(3)
	elif closing_id == "school_book_quest_start":
		FluffSystem.advance_school_book_quest(1)
	elif closing_id == "school_book_found_pond":
		FluffSystem.advance_school_book_quest(2)
	elif closing_id == "school_book_quest_complete":
		FluffSystem.advance_school_book_quest(3)
	elif closing_id == "castle_play_4acts":
		FluffSystem.mark_castle_play_watched()
