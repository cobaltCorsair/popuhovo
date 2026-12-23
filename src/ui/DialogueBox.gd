class_name DialogueBox
extends Control

## Cozy carved birch-and-wood dialogue frame with live portraits & typewriter reveal.

const TYPE_SPEED := 54.0
const GIFT_ITEMS_PER_PAGE := 8
const GIFT_GRID_COLUMNS := 4

const GIFT_BOX_ICONS: Dictionary = {
	"wrap_berry_bow": preload("res://assets/original/icons/gift_box_berry.png"),
	"wrap_moss_ribbon": preload("res://assets/original/icons/gift_box_moss.png"),
	"wrap_frost_silk": preload("res://assets/original/icons/gift_box_frost.png"),
	"wrap_royal_gold": preload("res://assets/original/icons/gift_box_gold.png"),
}

const UNIVERSAL_GIFT_TREASURES: Array[String] = [
	"birthday_cake",
	"river_pearl",
	"rainbow_pebble",
	"holiday_honey",
]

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
	"dungeon_tablet_1": "res://assets/original/dungeon/dungeon_lore_tablet.png",
	"dungeon_tablet_2": "res://assets/original/dungeon/dungeon_lore_tablet.png",
	"dungeon_tablet_3": "res://assets/original/dungeon/dungeon_lore_tablet.png",
	"dungeon_tablet_4": "res://assets/original/dungeon/dungeon_lore_tablet.png",
	"dungeon_tablet_5": "res://assets/original/dungeon/dungeon_lore_tablet.png",
	"dungeon_tablet_6": "res://assets/original/dungeon/dungeon_lore_tablet.png",
	"dungeon_shrine_locked": "res://assets/original/dungeon/dungeon_root_shrine.png",
	"dungeon_shrine_awakened": "res://assets/original/dungeon/dungeon_root_shrine.png",
	"dungeon_shrine_ready": "res://assets/original/dungeon/dungeon_root_shrine.png",
	"dungeon_shrine_lit": "res://assets/original/dungeon/dungeon_root_shrine.png",
	"dungeon_iron_grate_egg": "res://assets/original/dungeon/dungeon_iron_grate.png",
}

const CUSTOM_PORTRAIT_MAP: Dictionary = {
	"dungeon_elder_mole_greet": "res://assets/original/portraits/elder_mole_portrait.png",
	"agent_puhpuher_greet": "res://assets/original/ui/portrait_agent_puhpuher.png",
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
	"dungeon_earth_greet": "earth_popuh",
	"dungeon_midnight_greet": "midnight_popuh",
	"dungeon_gribunchik_greet": "gribunchik",
	"dungeon_trepuh_king_shy": "labyrinth_trepuh_king",
	"dungeon_trepuh_king_fluffy": "labyrinth_trepuh_king",
	"suetun_greet": "suetun",
	"vnimun_greet": "vnimun",
	"veseluh_greet": "veseluh",
	"agent_puhpuher_greet": "agent_puhpuher",
	"star_snezhik_greet": "star_snezhik",
	"super_snezh_greet": "super_snezh",
	"sea_popuh_greet": "sea_popuh",
}

var _panel: PanelContainer
var _portrait_popushok: AnimatedPopushokPortrait
var _portrait_bust_frame: Control
var _portrait_bust: AnimatedPopushokPortrait
var _portrait_custom_bust: TextureRect
var _portrait_prop_frame: Control
var _portrait_prop: TextureRect
var _speaker: Label
var _hearts_lbl: Label
var _body: Label
var _gift_tray: PanelContainer
var _gift_tray_title_lbl: Label
var _gift_page_lbl: Label
var _gift_prev_btn: Button
var _gift_next_btn: Button
var _gift_grid: GridContainer
var _gift_owned_cache: Array[Dictionary] = []
var _gift_page: int = 0
var _gift_pan_accum: float = 0.0
var _gift_scroll_cd: float = 0.0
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
	mouse_force_pass_scroll_events = false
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
	dlg_root.offset_top = -300
	dlg_root.offset_bottom = -14
	add_child(dlg_root)

	_panel = PanelContainer.new()
	_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_panel.mouse_force_pass_scroll_events = false
	_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_panel.offset_left = 48
	_panel.offset_right = 0
	_panel.offset_top = -224
	_panel.offset_bottom = 0
	var dlg_style := PopuhovoTheme.make_dialogue_box(28, 26)
	dlg_style.content_margin_left = 134
	dlg_style.content_margin_right = 40
	dlg_style.content_margin_top = 36
	dlg_style.content_margin_bottom = 32
	_panel.add_theme_stylebox_override("panel", dlg_style)
	dlg_root.add_child(_panel)

	var right_vbox := VBoxContainer.new()
	right_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_vbox.add_theme_constant_override("separation", 6)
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
		Vector2(160.0, 156.0),
		2,
		false
	)
	_portrait_bust_frame = bust_slot["frame"]
	_portrait_bust = bust_slot["portrait"]
	var bust_clip: Control = bust_slot.get("clip_panel", null) as Control
	if bust_clip != null:
		_portrait_custom_bust = TextureRect.new()
		_portrait_custom_bust.name = "CustomBustTexture"
		_portrait_custom_bust.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_portrait_custom_bust.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_portrait_custom_bust.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_portrait_custom_bust.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_portrait_custom_bust.visible = false
		bust_clip.add_child(_portrait_custom_bust)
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
	nameplate.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(18, 9))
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
	_gift_tray.mouse_filter = Control.MOUSE_FILTER_STOP
	_gift_tray.mouse_force_pass_scroll_events = false
	_gift_tray.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_gift_tray.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_gift_tray.offset_left = 142
	_gift_tray.offset_right = 0
	_gift_tray.offset_top = -230
	_gift_tray.offset_bottom = -230
	_gift_tray.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(16, 10))
	_gift_tray.gui_input.connect(_on_gift_tray_gui_input)
	dlg_root.add_child(_gift_tray)

	var tray_vbox := VBoxContainer.new()
	tray_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tray_vbox.add_theme_constant_override("separation", 6)
	tray_vbox.mouse_filter = Control.MOUSE_FILTER_PASS
	_gift_tray.add_child(tray_vbox)

	var tray_hdr := HBoxContainer.new()
	tray_hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tray_hdr.add_theme_constant_override("separation", 8)
	tray_hdr.mouse_filter = Control.MOUSE_FILTER_PASS
	tray_vbox.add_child(tray_hdr)

	_gift_tray_title_lbl = PopuhovoTheme.make_label("🍓 Угостить", 13, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_gift_tray_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gift_tray_title_lbl.add_theme_color_override("font_outline_color", Color(0.14, 0.06, 0.02, 0.92))
	_gift_tray_title_lbl.add_theme_constant_override("outline_size", 1)
	_gift_tray_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tray_hdr.add_child(_gift_tray_title_lbl)

	_gift_page_lbl = PopuhovoTheme.make_label("1/1", 13, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_gift_page_lbl.custom_minimum_size = Vector2(44, 0)
	_gift_page_lbl.add_theme_color_override("font_outline_color", Color(0.14, 0.06, 0.02, 0.92))
	_gift_page_lbl.add_theme_constant_override("outline_size", 1)
	_gift_page_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tray_hdr.add_child(_gift_page_lbl)

	var tray_body_row := HBoxContainer.new()
	tray_body_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tray_body_row.add_theme_constant_override("separation", 8)
	tray_body_row.alignment = BoxContainer.ALIGNMENT_CENTER
	tray_body_row.mouse_filter = Control.MOUSE_FILTER_PASS
	tray_vbox.add_child(tray_body_row)

	_gift_prev_btn = PopuhovoTheme.make_arrow_button("◀", "Предыдущая страница подарков", Vector2(34, 46))
	_gift_prev_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_gift_prev_btn.pressed.connect(func() -> void: _step_gift_page(-1))
	tray_body_row.add_child(_gift_prev_btn)

	_gift_grid = GridContainer.new()
	_gift_grid.columns = GIFT_GRID_COLUMNS
	_gift_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gift_grid.add_theme_constant_override("h_separation", 6)
	_gift_grid.add_theme_constant_override("v_separation", 6)
	_gift_grid.mouse_filter = Control.MOUSE_FILTER_PASS
	tray_body_row.add_child(_gift_grid)

	_gift_next_btn = PopuhovoTheme.make_arrow_button("▶", "Следующая страница подарков", Vector2(34, 46))
	_gift_next_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_gift_next_btn.pressed.connect(func() -> void: _step_gift_page(1))
	tray_body_row.add_child(_gift_next_btn)

	var btn_row := HFlowContainer.new()
	btn_row.alignment = FlowContainer.ALIGNMENT_END
	btn_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_row.add_theme_constant_override("h_separation", 8)
	btn_row.add_theme_constant_override("v_separation", 6)
	right_vbox.add_child(btn_row)

	_order_btn = _make_dlg_btn(DataRegistry.loc("DLG_BTN_ORDER"), Vector2(132, 42))
	_order_btn.visible = false
	_order_btn.pressed.connect(_on_order_pressed)
	btn_row.add_child(_order_btn)

	_gift_btn = _make_dlg_btn(DataRegistry.loc("DLG_BTN_GIFT"), Vector2(118, 42))
	_gift_btn.visible = false
	_gift_btn.pressed.connect(_toggle_gift_tray)
	btn_row.add_child(_gift_btn)

	_care_btn = _make_dlg_btn(DataRegistry.loc("DLG_BTN_CARE"), Vector2(142, 42))
	_care_btn.visible = false
	_care_btn.pressed.connect(_on_care_btn_pressed)
	btn_row.add_child(_care_btn)

	_companion_btn = _make_dlg_btn(DataRegistry.loc("DLG_BTN_COMPANION_INVITE"), Vector2(136, 42))
	_companion_btn.visible = false
	_companion_btn.pressed.connect(_on_companion_btn_pressed)
	btn_row.add_child(_companion_btn)

	_action_btn = PopuhovoTheme.make_button("", "", 15, Vector2(148, 46), 30)
	_action_btn.visible = false
	_action_btn.pressed.connect(_on_action_pressed)
	btn_row.add_child(_action_btn)

	_next_btn = PopuhovoTheme.make_button("%s [E / Space]" % DataRegistry.loc("DLG_NEXT"), "", 15, Vector2(198, 46), 30)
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

	var custom_bust_path: String = _resolve_custom_portrait_path(dialogue_id)
	var prop_icon_path: String = _resolve_prop_portrait_path(dialogue_id)
	if not custom_bust_path.is_empty() and ResourceLoader.exists(custom_bust_path):
		_show_custom_bust_portrait(custom_bust_path)
	elif POPUSHOK_PORTRAIT_MAP.has(dialogue_id):
		var sp_id := str(POPUSHOK_PORTRAIT_MAP[dialogue_id])
		var acc_id := ("crown_gold" if FluffSystem.is_gold_crown() else "crown_grey") if sp_id == "player_baby" else ""
		_set_speaker_portrait(sp_id, acc_id)
	elif not prop_icon_path.is_empty() and ResourceLoader.exists(prop_icon_path):
		_portrait_prop.texture = load(prop_icon_path)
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
	_gift_owned_cache.clear()
	_gift_page = 0
	_gift_pan_accum = 0.0
	_gift_scroll_cd = 0.0
	_current_npc_species = ""
	_active_order_id = ""
	if npc_ref != null and (npc_ref is NpcPopushok or (npc_ref.get("species_id") != null and not str(npc_ref.get("species_id")).is_empty())):
		_current_npc_species = str(npc_ref.get("species_id"))
	elif POPUSHOK_PORTRAIT_MAP.has(dialogue_id):
		var mapped_sp := str(POPUSHOK_PORTRAIT_MAP[dialogue_id])
		if mapped_sp in ["larn", "otsi", "swamp_master"]:
			_current_npc_species = mapped_sp
	var giftable := (not _current_npc_species.is_empty()) and (dialogue_id != "trepuh_dirty" and dialogue_id != "trepuh_follow_to_bath")
	if _hearts_lbl != null:
		_hearts_lbl.visible = giftable
	if _gift_btn != null:
		_gift_btn.visible = giftable
	if giftable:
		_refresh_hearts_and_gift_cue()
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


func _resolve_custom_portrait_path(dialogue_id: String) -> String:
	if CUSTOM_PORTRAIT_MAP.has(dialogue_id):
		return str(CUSTOM_PORTRAIT_MAP[dialogue_id])
	if dialogue_id.begins_with("dungeon_elder_mole"):
		return "res://assets/original/portraits/elder_mole_portrait.png"
	if dialogue_id.begins_with("agent_puhpuher"):
		return "res://assets/original/ui/portrait_agent_puhpuher.png"
	return ""


func _resolve_prop_portrait_path(dialogue_id: String) -> String:
	if NEST_ICON_MAP.has(dialogue_id):
		return str(NEST_ICON_MAP[dialogue_id])
	if dialogue_id.begins_with("dungeon_shrine_"):
		return "res://assets/original/dungeon/dungeon_root_shrine.png"
	if dialogue_id.begins_with("dungeon_tablet_"):
		return "res://assets/original/dungeon/dungeon_lore_tablet.png"
	return ""


func _show_custom_bust_portrait(tex_path: String) -> void:
	if _portrait_prop_frame != null:
		_portrait_prop_frame.visible = false
	if _portrait_popushok != null:
		_portrait_popushok.visible = false
	if _portrait_bust_frame == null:
		return
	PopuhovoTheme.apply_bust_frame_theme(_portrait_bust_frame, "swamp_master")
	var bg_rect: TextureRect = _portrait_bust_frame.get_node_or_null("ClipPanel/BgRect") as TextureRect
	if bg_rect != null:
		if tex_path.ends_with("portrait_agent_puhpuher.png"):
			bg_rect.modulate = Color(0.92, 0.84, 0.70, 1.0)
		else:
			bg_rect.modulate = Color(0.54, 0.48, 0.42, 1.0)
	if _portrait_bust != null:
		_portrait_bust.visible = false
	if _portrait_custom_bust != null:
		var tex: Texture2D = load(tex_path) as Texture2D if ResourceLoader.exists(tex_path) else null
		_portrait_custom_bust.texture = tex
		var clip_panel: Control = _portrait_bust_frame.get_node_or_null("ClipPanel") as Control
		var clip_sz: Vector2 = clip_panel.size if clip_panel != null else Vector2(120.0, 118.0)
		var draw_dim: float = minf(clip_sz.x, clip_sz.y)
		_portrait_custom_bust.size = Vector2(draw_dim, draw_dim)
		_portrait_custom_bust.position = Vector2(
			roundf((clip_sz.x - draw_dim) * 0.5),
			roundf(clip_sz.y - draw_dim)
		)
		_portrait_custom_bust.visible = (tex != null)
	_portrait_bust_frame.visible = true


func _set_speaker_portrait(sp_id: String, acc_id: String = "") -> void:
	if sp_id == "elder_mole":
		_show_custom_bust_portrait("res://assets/original/portraits/elder_mole_portrait.png")
		return
	if sp_id == "agent_puhpuher":
		_show_custom_bust_portrait("res://assets/original/ui/portrait_agent_puhpuher.png")
		return
	if _portrait_prop_frame != null:
		_portrait_prop_frame.visible = false
	if _portrait_custom_bust != null:
		_portrait_custom_bust.visible = false
	if _portrait_bust_frame != null:
		var bg_rect: TextureRect = _portrait_bust_frame.get_node_or_null("ClipPanel/BgRect") as TextureRect
		if bg_rect != null:
			bg_rect.modulate = Color.WHITE
	if AnimatedPopushokPortrait.is_bust_species(sp_id) and _portrait_bust_frame != null:
		PopuhovoTheme.update_popushok_portrait(_portrait_bust, sp_id, acc_id)
		PopuhovoTheme.apply_bust_frame_theme(_portrait_bust_frame, sp_id)
		if _portrait_bust != null:
			_portrait_bust.visible = true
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
		_portrait_bust_frame.position = Vector2(8.0, _panel.position.y + roundf((_panel.size.y - 156.0) * 0.5))
	if _portrait_prop_frame != null:
		_portrait_prop_frame.position = Vector2(14.0, _panel.position.y + roundf((_panel.size.y - 148.0) * 0.5))
	if _gift_tray != null and _gift_tray.get_parent_control() != null:
		var rel_bottom := _panel.position.y - _gift_tray.get_parent_control().size.y - 8.0
		var tray_h := maxf(54.0, _gift_tray.get_combined_minimum_size().y)
		_gift_tray.offset_bottom = rel_bottom
		_gift_tray.offset_top = rel_bottom - tray_h


func _make_dlg_btn(label: String, min_sz: Vector2) -> Button:
	var btn := Button.new()
	btn.text = label
	btn.custom_minimum_size = min_sz
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color(0.08, 0.03, 0.01, 1.0))
	btn.add_theme_color_override("font_disabled_color", Color(0.35, 0.24, 0.16, 0.78))
	btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_button_style("ui_btn_compact_normal.png", 16, 9, true))
	btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_button_style("ui_btn_compact_hover.png", 16, 9, true))
	var p_dlg := PopuhovoTheme.make_button_style("ui_btn_compact_pressed.png", 16, 9, true)
	p_dlg.content_margin_top += 1
	p_dlg.content_margin_bottom = maxf(8.0, p_dlg.content_margin_bottom - 1.0)
	btn.add_theme_stylebox_override("pressed", p_dlg)
	btn.add_theme_stylebox_override("disabled", PopuhovoTheme.make_button_style("ui_btn_compact_disabled.png", 16, 9, true))
	return btn


func _format_hearts(hearts: int) -> String:
	var s := ""
	for i in range(5):
		s += "♥" if i < hearts else "♡"
	return s


func _refresh_hearts_and_gift_cue() -> void:
	if _current_npc_species.is_empty():
		return
	var hearts: int = FluffSystem.get_villager_hearts(_current_npc_species)
	var is_bday: bool = FluffSystem.is_villager_birthday_today(_current_npc_species)
	var already_gifted: bool = FluffSystem.has_gifted_birthday_this_year(_current_npc_species)
	if _hearts_lbl != null:
		if is_bday:
			_hearts_lbl.text = "%s (%d/5) · ★ ДЕНЬ РОЖДЕНИЯ!" % [_format_hearts(hearts), hearts]
			_hearts_lbl.add_theme_color_override("font_color", Color(0.72, 0.38, 0.02, 1.0))
			_hearts_lbl.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.82, 0.92))
			_hearts_lbl.add_theme_constant_override("outline_size", 1)
		else:
			_hearts_lbl.text = _format_hearts(hearts)
			_hearts_lbl.add_theme_color_override("font_color", Color(0.84, 0.22, 0.34, 1.0))
			_hearts_lbl.add_theme_constant_override("outline_size", 0)
	if _gift_btn != null:
		var highlight_bday: bool = is_bday and not already_gifted
		if is_bday:
			if already_gifted:
				_gift_btn.text = "Подарить ✓"
				_gift_btn.tooltip_text = "Именинный подарок уже вручён в этом году — можно подарить ещё!"
			else:
				_gift_btn.text = "Подарить (×2 ♥!)"
				_gift_btn.tooltip_text = "Сегодня День рождения! Первый подарок принесёт ×2 ♥ и ответный сюрприз!"
		else:
			_gift_btn.text = DataRegistry.loc("DLG_BTN_GIFT")
			_gift_btn.tooltip_text = "Подарить угощение или упакованный подарок"
		var n_sb := _gift_btn.get_theme_stylebox("normal") as StyleBoxTexture
		var h_sb := _gift_btn.get_theme_stylebox("hover") as StyleBoxTexture
		if n_sb != null:
			n_sb.modulate_color = Color(1.06, 0.96, 0.62, 1.0) if highlight_bday else Color.WHITE
		if h_sb != null:
			h_sb.modulate_color = Color(1.10, 1.00, 0.70, 1.0) if highlight_bday else Color.WHITE


func _toggle_gift_tray() -> void:
	if _gift_tray == null:
		return
	AudioSystem.play_ui_click()
	if _gift_tray.visible and _tray_mode == "gift":
		_gift_tray.visible = false
		return
	_tray_mode = "gift"
	_gift_page = 0
	_gift_pan_accum = 0.0
	_gift_scroll_cd = 0.0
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


func _clear_gift_grid() -> void:
	if _gift_grid == null:
		return
	for ch in _gift_grid.get_children():
		_gift_grid.remove_child(ch)
		ch.queue_free()


func _populate_care_tray() -> void:
	if _gift_grid == null:
		return
	_clear_gift_grid()
	if _gift_tray_title_lbl != null:
		_gift_tray_title_lbl.text = "✨ Уход за пухом"
	if _gift_page_lbl != null:
		_gift_page_lbl.visible = false
	if _gift_prev_btn != null:
		_gift_prev_btn.visible = false
	if _gift_next_btn != null:
		_gift_next_btn.visible = false

	var care_owned: Array[String] = FluffSystem.get_owned_care_items()
	if care_owned.is_empty():
		_gift_grid.columns = 1
		var empty_lbl := PopuhovoTheme.make_label("Нет средств ухода — загляни в «Рецепты»!", 14, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_CENTER)
		empty_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_gift_grid.add_child(empty_lbl)
		call_deferred("_sync_portrait_anchors")
		return

	_gift_grid.columns = mini(3, maxi(1, care_owned.size()))
	for cid in care_owned:
		var def: Dictionary = DataRegistry.get_item(cid)
		var cname: String = DataRegistry.loc(str(def.get("name_key", cid)))
		var cnt: int = int(FluffSystem.inventory.get(cid, 0))
		var h_hint: String = "+3 ♥" if cid == "silk_shampoo" else "+2 ♥"
		var cbtn: Button = _make_treat_card_btn(cid, "%s · %s" % [cname, h_hint], cnt, false)
		cbtn.tooltip_text = "Применить %s для бережного ухода за пухом" % cname
		var chosen: String = cid
		cbtn.pressed.connect(func() -> void: _on_care_chosen(chosen))
		_gift_grid.add_child(cbtn)
	call_deferred("_sync_portrait_anchors")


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
	_refresh_hearts_and_gift_cue()
	_refresh_companion_button()
	AudioSystem.play_celebrate_chord()
	_full_text = str(res.get("reply", "Пиии-мух! Спасибо за мягкий и чистый пух!"))
	_body.text = _full_text
	_body.visible_characters = -1


func _get_gift_total_pages() -> int:
	if _gift_owned_cache.is_empty():
		return 1
	return maxi(1, int(ceil(float(_gift_owned_cache.size()) / float(GIFT_ITEMS_PER_PAGE))))


func _populate_gift_tray() -> void:
	if _gift_grid == null:
		return
	var entries: Array[Dictionary] = []

	# 1. Wrapped gifts ALWAYS appear at the very top of the gift tray
	for wg: Dictionary in FluffSystem.wrapped_gifts:
		var w_uid: String = str(wg.get("uid", ""))
		var w_iid: String = str(wg.get("item_id", ""))
		var w_style: String = str(wg.get("wrap_style", "wrap_berry_bow"))
		if w_uid.is_empty() or w_iid.is_empty():
			continue
		entries.append({
			"kind": "wrapped",
			"uid": w_uid,
			"item_id": w_iid,
			"wrap_style": w_style,
		})

	# 2. Regular inventory items (keepsakes/treasures, dishes, crafts, berries & non-usable treasures)
	var treasures: Array[String] = []
	var dishes: Array[String] = []
	var crafts: Array[String] = []
	var others: Array[String] = []
	for k in FluffSystem.inventory.keys():
		var iid: String = str(k)
		if int(FluffSystem.inventory.get(k, 0)) <= 0:
			continue
		var def: Dictionary = DataRegistry.get_item(iid)
		var cat: String = str(def.get("category", "berry"))
		if UNIVERSAL_GIFT_TREASURES.has(iid) or cat == "treasure" or cat == "gift":
			treasures.append(iid)
		elif cat == "dish":
			dishes.append(iid)
		elif cat == "craft":
			crafts.append(iid)
		else:
			others.append(iid)
	treasures.sort()
	dishes.sort()
	crafts.sort()
	others.sort()
	var ordered_ids: Array[String] = []
	ordered_ids.append_array(treasures)
	ordered_ids.append_array(dishes)
	ordered_ids.append_array(crafts)
	ordered_ids.append_array(others)
	for iid: String in ordered_ids:
		var cnt: int = int(FluffSystem.inventory.get(iid, 0))
		if cnt <= 0:
			continue
		entries.append({
			"kind": "item",
			"item_id": iid,
			"count": cnt,
		})

	_gift_owned_cache = entries

	var total_pages: int = _get_gift_total_pages()
	_gift_page = clampi(_gift_page, 0, total_pages - 1)
	_render_gift_page()


func _render_gift_page() -> void:
	if _gift_grid == null:
		return
	_clear_gift_grid()
	var is_bday: bool = (not _current_npc_species.is_empty()) and FluffSystem.is_villager_birthday_today(_current_npc_species)
	if _gift_tray_title_lbl != null:
		_gift_tray_title_lbl.text = (
			"★ День рождения — выбери подарок (×2 ♥!)"
			if is_bday
			else "★ Угостить — выбери подарок"
		)

	if _gift_owned_cache.is_empty():
		_gift_grid.columns = 1
		if _gift_page_lbl != null:
			_gift_page_lbl.visible = false
		if _gift_prev_btn != null:
			_gift_prev_btn.visible = false
		if _gift_next_btn != null:
			_gift_next_btn.visible = false
		var empty_lbl := PopuhovoTheme.make_label("Корзинка пуста — собери ягоды или приготовь блюдо!", 14, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_CENTER)
		empty_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_gift_grid.add_child(empty_lbl)
		call_deferred("_sync_portrait_anchors")
		return

	var total_pages: int = _get_gift_total_pages()
	_gift_page = clampi(_gift_page, 0, total_pages - 1)

	if _gift_page_lbl != null:
		_gift_page_lbl.visible = true
		_gift_page_lbl.text = "%d/%d" % [_gift_page + 1, total_pages]
	if _gift_prev_btn != null:
		_gift_prev_btn.visible = true
		_gift_prev_btn.disabled = (_gift_page <= 0)
	if _gift_next_btn != null:
		_gift_next_btn.visible = true
		_gift_next_btn.disabled = (_gift_page >= total_pages - 1)

	_gift_grid.columns = GIFT_GRID_COLUMNS
	var start_idx: int = _gift_page * GIFT_ITEMS_PER_PAGE
	var end_idx: int = mini(_gift_owned_cache.size(), start_idx + GIFT_ITEMS_PER_PAGE)
	var favs: Array = FluffSystem.get_discovered_favorites(_current_npc_species)
	var rendered_count: int = 0

	for idx in range(start_idx, end_idx):
		var entry: Dictionary = _gift_owned_cache[idx]
		var kind: String = str(entry.get("kind", "item"))
		if kind == "wrapped":
			var wbtn: Button = _make_wrapped_gift_card_btn(entry)
			var chosen_uid: String = str(entry.get("uid", ""))
			wbtn.pressed.connect(func() -> void: _on_wrapped_gift_chosen(chosen_uid))
			_gift_grid.add_child(wbtn)
		else:
			var iid: String = str(entry.get("item_id", ""))
			var def: Dictionary = DataRegistry.get_item(iid)
			var iname: String = DataRegistry.loc(str(def.get("name_key", iid)))
			var cnt: int = int(FluffSystem.inventory.get(iid, int(entry.get("count", 1))))
			var is_fav: bool = favs.has(iid)
			var gbtn: Button = _make_treat_card_btn(iid, iname, cnt, is_fav)
			gbtn.tooltip_text = "%s%s (%d шт.) — подарить" % ["★ Любимое! " if is_fav else "", iname, cnt]
			var chosen: String = iid
			gbtn.pressed.connect(func() -> void: _on_gift_chosen(chosen))
			_gift_grid.add_child(gbtn)
		rendered_count += 1

	# Pad partial pages with invisible spacers so arrow buttons & card widths never jump
	var target_slots: int = GIFT_ITEMS_PER_PAGE if total_pages > 1 else (GIFT_ITEMS_PER_PAGE if rendered_count > GIFT_GRID_COLUMNS else GIFT_GRID_COLUMNS)
	for _pad in range(rendered_count, target_slots):
		var spacer := Control.new()
		spacer.custom_minimum_size = Vector2(0, 42)
		spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_gift_grid.add_child(spacer)

	PopuhovoTheme.set_scroll_children_pass(_gift_grid)
	call_deferred("_sync_portrait_anchors")


func _make_wrapped_gift_card_btn(wrap_entry: Dictionary) -> Button:
	var item_id: String = str(wrap_entry.get("item_id", ""))
	var wrap_style: String = str(wrap_entry.get("wrap_style", "wrap_berry_bow"))
	var idef: Dictionary = DataRegistry.get_item(item_id)
	var iname: String = DataRegistry.loc(str(idef.get("name_key", item_id)))
	var ws_def: Dictionary = DataRegistry.get_wrap_style(wrap_style)
	var ws_name: String = str(ws_def.get("name", "Праздничная лента"))

	var btn := Button.new()
	btn.text = ""
	btn.custom_minimum_size = Vector2(144, 42)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_filter = Control.MOUSE_FILTER_PASS
	btn.mouse_force_pass_scroll_events = true
	btn.tooltip_text = "Упакованный подарок (%s)\nВнутри: %s\nДаёт бонус +1 ♥ (в День Рождения ×2 ♥!)" % [ws_name, iname]

	var norm_sb := StyleBoxFlat.new()
	norm_sb.bg_color = Color(1.0, 0.96, 0.80, 0.98)
	norm_sb.border_color = Color(0.86, 0.60, 0.12, 1.0)
	norm_sb.set_border_width_all(2)
	norm_sb.set_corner_radius_all(8)

	var hov_sb := StyleBoxFlat.new()
	hov_sb.bg_color = Color(1.0, 0.98, 0.88, 1.0)
	hov_sb.border_color = Color(0.98, 0.74, 0.18, 1.0)
	hov_sb.set_border_width_all(2)
	hov_sb.set_corner_radius_all(8)

	var prs_sb := StyleBoxFlat.new()
	prs_sb.bg_color = Color(0.95, 0.88, 0.68, 0.98)
	prs_sb.border_color = Color(0.76, 0.50, 0.08, 1.0)
	prs_sb.set_border_width_all(2)
	prs_sb.set_corner_radius_all(8)

	btn.add_theme_stylebox_override("normal", norm_sb)
	btn.add_theme_stylebox_override("hover", hov_sb)
	btn.add_theme_stylebox_override("pressed", prs_sb)
	btn.add_theme_stylebox_override("disabled", prs_sb)

	var mc := MarginContainer.new()
	mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mc.add_theme_constant_override("margin_left", 8)
	mc.add_theme_constant_override("margin_right", 8)
	mc.add_theme_constant_override("margin_top", 4)
	mc.add_theme_constant_override("margin_bottom", 4)
	btn.add_child(mc)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 5)
	hbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mc.add_child(hbox)

	var tex_var: Variant = GIFT_BOX_ICONS.get(wrap_style, GIFT_BOX_ICONS["wrap_berry_bow"])
	var box_tex: Texture2D = tex_var as Texture2D
	if box_tex != null:
		var ico := TextureRect.new()
		ico.texture = box_tex
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.custom_minimum_size = Vector2(24, 24)
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_child(ico)

	var name_lbl := PopuhovoTheme.make_label(
		"Подарок: %s" % iname,
		12,
		Color("5e2c04"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	name_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	name_lbl.clip_text = true
	name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(name_lbl)

	var badge_pill := PanelContainer.new()
	badge_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var bp_sb := StyleBoxFlat.new()
	bp_sb.bg_color = Color(0.98, 0.80, 0.34, 0.98)
	bp_sb.border_color = Color(0.74, 0.44, 0.08, 1.0)
	bp_sb.set_border_width_all(1)
	bp_sb.set_corner_radius_all(6)
	bp_sb.content_margin_left = 5
	bp_sb.content_margin_right = 5
	bp_sb.content_margin_top = 0
	bp_sb.content_margin_bottom = 0
	badge_pill.add_theme_stylebox_override("panel", bp_sb)
	hbox.add_child(badge_pill)

	var badge_lbl := PopuhovoTheme.make_label("+1♥", 11, Color("5a1f06"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	badge_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	badge_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_pill.add_child(badge_lbl)

	return btn


func _make_treat_card_btn(item_id: String, label_text: String, cnt: int, is_fav: bool) -> Button:
	var btn := Button.new()
	btn.text = ""
	btn.custom_minimum_size = Vector2(144, 42)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_filter = Control.MOUSE_FILTER_PASS
	btn.mouse_force_pass_scroll_events = true

	var norm_sb: StyleBoxTexture = PopuhovoTheme.make_button_style("ui_btn_compact_normal.png", 8, 6, true)
	var hov_sb: StyleBoxTexture = PopuhovoTheme.make_button_style("ui_btn_compact_hover.png", 8, 6, true)
	var prs_sb: StyleBoxTexture = PopuhovoTheme.make_button_style("ui_btn_compact_pressed.png", 8, 6, true)
	var dis_sb: StyleBoxTexture = PopuhovoTheme.make_button_style("ui_btn_compact_disabled.png", 8, 6, true)
	if is_fav:
		norm_sb.modulate_color = Color(1.0, 0.96, 0.78, 1.0)
		hov_sb.modulate_color = Color(1.0, 0.98, 0.84, 1.0)
	btn.add_theme_stylebox_override("normal", norm_sb)
	btn.add_theme_stylebox_override("hover", hov_sb)
	btn.add_theme_stylebox_override("pressed", prs_sb)
	btn.add_theme_stylebox_override("disabled", dis_sb)

	var mc := MarginContainer.new()
	mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mc.add_theme_constant_override("margin_left", 8)
	mc.add_theme_constant_override("margin_right", 8)
	mc.add_theme_constant_override("margin_top", 4)
	mc.add_theme_constant_override("margin_bottom", 4)
	btn.add_child(mc)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 5)
	hbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mc.add_child(hbox)

	var def: Dictionary = DataRegistry.get_item(item_id)
	var ip: String = str(def.get("icon", ""))
	if not ip.is_empty() and ResourceLoader.exists(ip):
		var ico := TextureRect.new()
		ico.texture = load(ip) as Texture2D
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.custom_minimum_size = Vector2(24, 24)
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_child(ico)

	var name_lbl := PopuhovoTheme.make_label(
		"%s%s" % ["★ " if is_fav else "", label_text],
		12,
		Color("6e3406") if is_fav else PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	name_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	name_lbl.clip_text = true
	name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(name_lbl)

	var cnt_pill := PanelContainer.new()
	cnt_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cnt_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var cp_sb := StyleBoxFlat.new()
	cp_sb.bg_color = Color(0.955, 0.875, 0.695, 0.96)
	cp_sb.border_color = Color("be904b")
	cp_sb.set_border_width_all(1)
	cp_sb.set_corner_radius_all(6)
	cp_sb.content_margin_left = 5
	cp_sb.content_margin_right = 5
	cp_sb.content_margin_top = 0
	cp_sb.content_margin_bottom = 0
	cnt_pill.add_theme_stylebox_override("panel", cp_sb)
	hbox.add_child(cnt_pill)

	var cnt_lbl := PopuhovoTheme.make_label("×%d" % cnt, 11, Color("5a3412"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	cnt_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	cnt_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cnt_pill.add_child(cnt_lbl)

	return btn


func _step_gift_page(delta: int) -> void:
	if _tray_mode != "gift" or _gift_owned_cache.is_empty():
		return
	var total_pages: int = _get_gift_total_pages()
	var next_page: int = clampi(_gift_page + delta, 0, total_pages - 1)
	if next_page == _gift_page:
		return
	_gift_page = next_page
	AudioSystem.play_ui_click()
	_render_gift_page()


func _handle_gift_pan_gesture(pan: InputEventPanGesture) -> void:
	if _tray_mode != "gift" or _gift_owned_cache.is_empty() or _gift_scroll_cd > 0.0:
		return
	var d: float = pan.delta.x if absf(pan.delta.x) >= absf(pan.delta.y) else pan.delta.y
	if absf(d) <= 0.01:
		return
	_gift_pan_accum += d
	if absf(_gift_pan_accum) >= 2.2:
		var dir: int = 1 if _gift_pan_accum > 0.0 else -1
		_gift_pan_accum = 0.0
		_gift_scroll_cd = 0.22
		_step_gift_page(dir)


func _is_event_over_gift_tray(event: InputEvent) -> bool:
	if _gift_tray == null or not _gift_tray.visible or not _gift_tray.is_visible_in_tree():
		return false
	var local_rect := Rect2(Vector2.ZERO, _gift_tray.size)
	if event is InputEventMouse:
		var m_ev: InputEventMouse = event as InputEventMouse
		var local_pos: Vector2 = _gift_tray.get_global_transform_with_canvas().affine_inverse() * m_ev.position
		return local_rect.has_point(local_pos)
	if event is InputEventPanGesture:
		if local_rect.has_point(_gift_tray.get_local_mouse_position()):
			return true
		var p_ev: InputEventPanGesture = event as InputEventPanGesture
		var local_p: Vector2 = _gift_tray.get_global_transform_with_canvas().affine_inverse() * p_ev.position
		return local_rect.has_point(local_p)
	return false


func _on_gift_tray_gui_input(event: InputEvent) -> void:
	if not visible or _gift_tray == null or not _gift_tray.visible:
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_LEFT, MOUSE_BUTTON_WHEEL_RIGHT]:
			if mb.pressed and _tray_mode == "gift":
				if mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_LEFT:
					_step_gift_page(-1)
				else:
					_step_gift_page(1)
			_gift_tray.accept_event()
			get_viewport().set_input_as_handled()
	elif event is InputEventPanGesture:
		if _tray_mode == "gift":
			_handle_gift_pan_gesture(event as InputEventPanGesture)
		_gift_tray.accept_event()
		get_viewport().set_input_as_handled()


func _on_gift_chosen(item_id: String) -> void:
	if _current_npc_species.is_empty():
		return
	var res: Dictionary = FluffSystem.give_gift_to_villager(_current_npc_species, item_id)
	_apply_gift_result(res)


func _on_wrapped_gift_chosen(wrap_uid: String) -> void:
	if _current_npc_species.is_empty() or wrap_uid.is_empty():
		return
	var res: Dictionary = FluffSystem.give_wrapped_gift_to_villager(_current_npc_species, wrap_uid)
	_apply_gift_result(res)


func _apply_gift_result(res: Dictionary) -> void:
	if not bool(res.get("ok", false)):
		return
	if _gift_tray != null:
		_gift_tray.visible = false
	_refresh_hearts_and_gift_cue()
	_refresh_companion_button()
	var tier: String = str(res.get("tier", "normal"))
	var is_bday: bool = bool(res.get("is_birthday", false))
	var is_wrapped: bool = bool(res.get("wrapped", false))
	if is_bday or is_wrapped or tier == "love":
		AudioSystem.play_celebrate_chord()
	else:
		AudioSystem.play_berry_pick()
	if _npc_ref != null and _npc_ref.get("visual") != null:
		_npc_ref.visual.play_action("sing" if (is_bday or is_wrapped or tier == "love") else "greet", 1.25 if is_bday else 1.1)
	var reply_txt: String = str(res.get("reply", "Спасибо за подарок!"))
	if is_bday:
		var rg_id: String = str(res.get("return_gift", ""))
		if not rg_id.is_empty():
			var rg_def: Dictionary = DataRegistry.get_item(rg_id)
			var rg_name: String = DataRegistry.loc(str(rg_def.get("name_key", rg_id)))
			reply_txt += "\n★ Ответный подарок: %s! (×2 ♥)" % rg_name
		else:
			reply_txt += "\n★ С Днём рождения! (×2 ♥)"
	_full_text = reply_txt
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
	_refresh_hearts_and_gift_cue()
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
	if _gift_scroll_cd > 0.0:
		_gift_scroll_cd = maxf(0.0, _gift_scroll_cd - delta)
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


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_LEFT, MOUSE_BUTTON_WHEEL_RIGHT]:
			if mb.pressed and _tray_mode == "gift" and _is_event_over_gift_tray(event):
				if mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_LEFT:
					_step_gift_page(-1)
				else:
					_step_gift_page(1)
			get_viewport().set_input_as_handled()
			return
	elif event is InputEventPanGesture:
		if _tray_mode == "gift" and _is_event_over_gift_tray(event):
			_handle_gift_pan_gesture(event as InputEventPanGesture)
		get_viewport().set_input_as_handled()
		return


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_LEFT, MOUSE_BUTTON_WHEEL_RIGHT]:
			get_viewport().set_input_as_handled()
			return
	elif event is InputEventPanGesture:
		get_viewport().set_input_as_handled()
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
	var act: String = _action_id
	var npc: Node = _npc_ref
	if act == "wash_trepuh" and npc != null:
		if npc.has_method("start_leading_to_bath"):
			npc.start_leading_to_bath()
		elif npc.has_method("wash_into_clean_popushok"):
			npc.wash_into_clean_popushok()
	elif act == "open_swamp_master":
		_close()
		EventBus.swamp_master_requested.emit(0)
		return
	elif act == "open_dragon_castle":
		_close()
		EventBus.dragon_castle_requested.emit(0)
		return
	elif act == "open_dragon_castle_trepuhokos":
		_close()
		EventBus.dragon_castle_requested.emit(1)
		return
	elif act == "open_dragon_castle_trial":
		_close()
		EventBus.dragon_castle_requested.emit(3)
		return
	elif act == "open_puhpix_board":
		_close()
		EventBus.lore_hub_requested.emit(0)
		return
	elif act == "open_theater":
		_close()
		EventBus.lore_hub_requested.emit(1)
		return
	elif act == "open_larn_library":
		_close()
		EventBus.lore_hub_requested.emit(2)
		return
	elif act == "open_fashion_mag":
		_close()
		EventBus.lore_hub_requested.emit(3)
		return
	elif act == "befriend_sea_popuh":
		_close()
		if npc != null and is_instance_valid(npc) and npc.has_method("perform_action"):
			npc.perform_action("befriend_sea_popuh")
		else:
			FluffSystem.befriend_sea_popushki()
		return
	elif act in ["mole_trade_root", "gribunchik_quiz_pass", "trepuh_coax_berry"]:
		_close()
		if npc != null and is_instance_valid(npc) and npc.has_method("perform_action"):
			npc.perform_action(act)
		return
	elif not act.is_empty() and npc != null and is_instance_valid(npc) and npc.has_method("perform_action"):
		_close()
		npc.perform_action(act)
		return
	_close()


func _close() -> void:
	var closing_id := _current_dialogue_id
	_current_dialogue_id = ""
	_current_npc_species = ""
	_active_order_id = ""
	if _gift_tray != null:
		_gift_tray.visible = false
	_gift_owned_cache.clear()
	_gift_page = 0
	_gift_pan_accum = 0.0
	_gift_scroll_cd = 0.0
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
