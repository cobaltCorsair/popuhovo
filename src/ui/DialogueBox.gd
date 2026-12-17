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
}

var _panel: PanelContainer
var _portrait_popushok: AnimatedPopushokPortrait
var _portrait_prop_frame: Control
var _portrait_prop: TextureRect
var _speaker: Label
var _body: Label
var _action_btn: Button
var _next_btn: Button

var _lines: Array = []
var _line_speakers: Array = []
var _current_dialogue_id: String = ""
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

	_portrait_prop_frame = PopuhovoTheme.make_prop_medallion("", 148)
	_portrait_prop_frame.visible = false
	_portrait_prop_frame.position = Vector2(18, 10)
	dlg_root.add_child(_portrait_prop_frame)
	_portrait_prop = _portrait_prop_frame.get_node("Icon") as TextureRect

	var name_row := HBoxContainer.new()
	right_vbox.add_child(name_row)

	var nameplate := PanelContainer.new()
	nameplate.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	nameplate.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(16, 4))
	name_row.add_child(nameplate)

	_speaker = PopuhovoTheme.make_label("", 20, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, true)
	_speaker.add_theme_color_override("font_outline_color", Color(0.16, 0.08, 0.03, 0.95))
	_speaker.add_theme_constant_override("outline_size", 2)
	nameplate.add_child(_speaker)

	_body = PopuhovoTheme.make_label("", 18, PopuhovoTheme.INK_DARK)
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.add_theme_constant_override("line_spacing", 2)
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_vbox.add_child(_body)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_END
	btn_row.add_theme_constant_override("separation", 10)
	right_vbox.add_child(btn_row)

	_action_btn = PopuhovoTheme.make_button("", "", 15, Vector2(140, 42), 30)
	_action_btn.visible = false
	_action_btn.pressed.connect(_on_action_pressed)
	btn_row.add_child(_action_btn)

	_next_btn = PopuhovoTheme.make_button("%s [E / Space]" % DataRegistry.loc("DLG_NEXT"), "", 15, Vector2(184, 42), 30)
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
		PopuhovoTheme.update_popushok_portrait(_portrait_popushok, sp_id, acc_id)
		_portrait_popushok.visible = true
		_portrait_prop_frame.visible = false
	elif NEST_ICON_MAP.has(dialogue_id) and ResourceLoader.exists(str(NEST_ICON_MAP[dialogue_id])):
		_portrait_prop.texture = load(str(NEST_ICON_MAP[dialogue_id]))
		_portrait_prop_frame.visible = true
		_portrait_popushok.visible = false
	else:
		PopuhovoTheme.update_popushok_portrait(_portrait_popushok, "player_baby", "crown_gold" if FluffSystem.is_gold_crown() else "crown_grey")
		_portrait_popushok.visible = true
		_portrait_prop_frame.visible = false

	var act: Dictionary = cfg.get("action", {})
	if not act.is_empty():
		_action_id = str(act.get("id", ""))
		_action_btn.text = DataRegistry.loc(str(act.get("label_key", "")))
		_action_btn.visible = true
	else:
		_action_id = ""
		_action_btn.visible = false

	_show_current_line()
	visible = true


func _show_current_line() -> void:
	if _line_idx < _line_speakers.size():
		var ls: Dictionary = _line_speakers[_line_idx]
		var sp_key := str(ls.get("speaker_key", ""))
		if not sp_key.is_empty():
			_speaker.text = DataRegistry.loc(sp_key)
		var port_id := str(ls.get("portrait", "player_baby"))
		var acc_id := str(ls.get("acc", ""))
		PopuhovoTheme.update_popushok_portrait(_portrait_popushok, port_id, acc_id)
		_portrait_popushok.visible = true
		_portrait_prop_frame.visible = false
	if _line_idx < _lines.size():
		_full_text = DataRegistry.loc(str(_lines[_line_idx]))
		_reveal_pos = 0.0
		_body.text = _full_text
		_body.visible_characters = 0
	call_deferred("_sync_portrait_anchors")


func _sync_portrait_anchors() -> void:
	if _panel == null:
		return
	if _portrait_popushok != null:
		_portrait_popushok.position = Vector2(2.0, _panel.position.y + 4.0)
	if _portrait_prop_frame != null:
		_portrait_prop_frame.position = Vector2(18.0, _panel.position.y + 10.0)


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
		_portrait_popushok.is_talking = typing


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


func _on_action_pressed() -> void:
	if _action_id == "wash_trepuh" and _npc_ref != null:
		if _npc_ref.has_method("start_leading_to_bath"):
			_npc_ref.start_leading_to_bath()
		elif _npc_ref.has_method("wash_into_clean_popushok"):
			_npc_ref.wash_into_clean_popushok()
	elif not _action_id.is_empty() and _npc_ref != null and _npc_ref.has_method("perform_action"):
		_npc_ref.perform_action(_action_id)
	_close()


func _close() -> void:
	var closing_id := _current_dialogue_id
	_current_dialogue_id = ""
	if _portrait_popushok != null:
		_portrait_popushok.is_talking = false
	visible = false
	_npc_ref = null
	EventBus.dialogue_closed.emit()
	if closing_id == "intro_wings_ready":
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_INTRO_HINT"))
	elif closing_id == "crystal_shore_mint":
		FluffSystem.mark_arc_flag("arc2_mint_talked")
	elif closing_id in ["bramble_thicket_berry", "bramble_trepuh_grump", "bramble_trepuh_shy", "bramble_trepuh_fire", "bramble_trepuh_grove", "bramble_trepuh_sleepy"]:
		FluffSystem.mark_arc_flag("arc3_trepuh_talked")
	elif closing_id == "marsh_keeper_greet":
		FluffSystem.mark_arc_flag("arc4_keeper_talked")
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
