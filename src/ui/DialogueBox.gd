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
	"elder_mole": "res://assets/original/portraits/elder_mole_portrait.png",
	"dungeon_elder_mole": "res://assets/original/portraits/elder_mole_portrait.png",
	"agent_puhpuher_greet": "res://assets/original/ui/portrait_agent_puhpuher.png",
	"agent_puhpuher": "res://assets/original/ui/portrait_agent_puhpuher.png",
	"barrier_finale_cornelius": "res://assets/original/ui/portrait_cornelius.png",
	"cornelius": "res://assets/original/ui/portrait_cornelius.png",
}

const VN_PROMPT_ICON_PATH := "res://assets/original/icons/icon_puhtestat.png"
const VN_HISTORY_ICON_PATH := "res://assets/original/icons/icon_larn_storybook.png"
const PERSONAL_TROPHY_ICON_PATH := "res://assets/original/icons/icon_star_trophy.png"
const PERSONAL_BUTTON_ICON_PATH := "res://assets/original/icons/icon_rainbow_button.png"
const TEX_WAX_SEAL: Texture2D = preload("res://assets/original/ui/ui_mail_seal_badge.png")
const TEX_BIRCH_SPREAD: Texture2D = preload("res://assets/original/ui/ui_panel_birch.png")
const TEX_VN_PROMPT_BAR: Texture2D = preload("res://assets/original/ui/ui_vn_prompt_bar.png")
const TEX_VN_CROWN_CREST: Texture2D = preload("res://assets/original/ui/ui_vn_crown_crest.png")
const TEX_VN_CHOICE_HEARTH: Texture2D = preload("res://assets/original/ui/ui_vn_choice_hearth.png")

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
	"snezhinka_wait_swamp_master": "snezhik",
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
	"swamp_master_coffee_request": "swamp_master",
	"swamp_master_coffee_waiting": "swamp_master_coffee",
	"swamp_master_coffee_delivered": "swamp_master_coffee",
	"swamp_master_suetun_clue": "swamp_master",
	"gnezdyuh_coffee_hint": "gnezdyuh",
	"gnezdyuh_build_tutorial": "gnezdyuh",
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
	"suetun_festival_crisis": "suetun",
	"suetun_festival_ready": "suetun",
	"veseluh_festival_crisis": "veseluh",
	"veseluh_festival_ready": "veseluh",
	"vnimun_greet": "vnimun",
	"veseluh_greet": "veseluh",
	"veseluh_wind_rings_intro": "veseluh",
	"agent_puhpuher_greet": "agent_puhpuher",
	"star_snezhik_greet": "star_snezhik",
	"super_snezh_greet": "super_snezh",
	"sea_popuh_greet": "sea_popuh",
	"crystal_shore_rain": "rain_popuh",
	"dungeon_lunar_greet": "lunar_popuh",
	"honey_popuh_greet": "honey_popuh",
	"mnemo_museum_greet": "mnemo_popuh",
	"krasotun_museum_greet": "krasotun",
	"eclipse_burrows_greet": "eclipse_popuh",
	"witness_suetun_barrier": "suetun",
	"witness_rain_barrier": "rain_popuh",
	"witness_bramble_barrier": "bramble_trepuh",
	"healer_inspect_gloom_seed": "healer_popuh",
	"witness_marsh_barrier": "marsh_popuh",
	"swamp_master_cornelius_truth": "swamp_master",
	"witness_aurora_barrier": "aurora_snezhik",
	"larn_cornelius_deduction": "larn_book",
	"barrier_finale_cornelius": "cornelius",
}

var _dlg_root: Control
var _panel: PanelContainer
var _portrait_popushok_frame: Control
var _portrait_popushok_clip: Control
var _portrait_popushok_bg: TextureRect
var _portrait_popushok_shadow: Control
var _portrait_popushok_overlay: TextureRect
var _portrait_popushok: AnimatedPopushokPortrait
var _portrait_species_id: String = "player_baby"
var _portrait_content_metrics: Dictionary = {}
var _portrait_bust_frame: Control
var _portrait_bust: AnimatedPopushokPortrait
var _portrait_custom_bust: TextureRect
var _custom_bust_idle: Texture2D = null
var _custom_bust_blink: Texture2D = null
var _custom_bust_talk: Texture2D = null
var _custom_bust_blink_cd: float = 2.6
var _custom_bust_blink_timer: float = 0.0
var _custom_bust_talk_clock: float = 0.0
var _portrait_prop_frame: Control
var _portrait_prop: TextureRect
var _portrait_partner_frame: PanelContainer
var _portrait_partner_tex: TextureRect
var _speaker: Label
var _hearts_lbl: Label
var _vn_header_pill: PanelContainer
var _vn_header_lbl: Label
var _vn_header_style_normal: StyleBoxTexture
var _vn_header_style_callback: StyleBoxTexture
var _history_btn: Button
var _body: Label
var _gift_tray: PanelContainer
var _gift_tray_hdr: HBoxContainer
var _gift_tray_title_lbl: Label
var _gift_page_lbl: Label
var _gift_prev_btn: Button
var _gift_next_btn: Button
var _gift_grid: GridContainer
var _gift_owned_cache: Array[Dictionary] = []
var _gift_page: int = 0
var _gift_pan_accum: float = 0.0
var _gift_scroll_cd: float = 0.0
var _vn_scrim: ColorRect
var _vn_memory_banner: PanelContainer
var _vn_memory_icon: TextureRect
var _vn_memory_lbl: Label
var _vn_memory_banner_active: bool = false
var _vn_choices_panel: PanelContainer
var _vn_prompt_lbl: Label
var _vn_key_hint_lbl: Label
var _vn_choices_list: VBoxContainer
var _history_panel: PanelContainer
var _history_count_lbl: Label
var _history_scroll: ScrollContainer
var _history_list: VBoxContainer
var _order_btn: Button
var _gift_btn: Button
var _vn_story_btn: Button
var _personal_story_btn: Button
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

var _vn_active: bool = false
var _vn_episode_id: String = ""
var _vn_episode: Dictionary = {}
var _vn_phase: String = ""
var _vn_lines: Array[Dictionary] = []
var _vn_backlog: Array[Dictionary] = []
var _pending_vn_episode_id: String = ""

var _personal_active: bool = false
var _personal_arc_id: String = ""
var _personal_arc: Dictionary = {}
var _personal_stage_idx: int = 0
var _personal_stage_def: Dictionary = {}
var _personal_phase: String = ""
var _pending_personal_arc_id: String = ""


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_force_pass_scroll_events = false
	visible = false
	_build_ui()
	EventBus.dialogue_requested.connect(_on_dialogue_requested)
	EventBus.vn_episode_requested.connect(_on_vn_episode_requested)
	EventBus.personal_story_dialogue_requested.connect(_on_personal_story_requested)


func _exit_tree() -> void:
	if EventBus.dialogue_requested.is_connected(_on_dialogue_requested):
		EventBus.dialogue_requested.disconnect(_on_dialogue_requested)
	if EventBus.vn_episode_requested.is_connected(_on_vn_episode_requested):
		EventBus.vn_episode_requested.disconnect(_on_vn_episode_requested)
	if EventBus.personal_story_dialogue_requested.is_connected(_on_personal_story_requested):
		EventBus.personal_story_dialogue_requested.disconnect(_on_personal_story_requested)


func _build_ui() -> void:
	_vn_scrim = ColorRect.new()
	_vn_scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_vn_scrim.color = Color(0.05, 0.028, 0.015, 0.46)
	_vn_scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vn_scrim.visible = false
	add_child(_vn_scrim)

	var dlg_root := Control.new()
	_dlg_root = dlg_root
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
	_panel.offset_left = 0
	_panel.offset_right = 0
	_panel.offset_top = -224
	_panel.offset_bottom = 0
	var dlg_style := PopuhovoTheme.make_dialogue_box(28, 26)
	dlg_style.content_margin_left = 198
	dlg_style.content_margin_right = 38
	dlg_style.content_margin_top = 30
	dlg_style.content_margin_bottom = 26
	_panel.add_theme_stylebox_override("panel", dlg_style)
	_panel.gui_input.connect(_on_panel_gui_input)
	dlg_root.add_child(_panel)

	var right_vbox := VBoxContainer.new()
	right_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_vbox.add_theme_constant_override("separation", 8)
	_panel.add_child(right_vbox)

	# Ornate 16-bit storybook portrait frame + scenic biome backdrop sitting cleanly INSIDE left dialogue parchment
	_portrait_popushok_frame = Control.new()
	_portrait_popushok_frame.name = "PopushokPortraitFrame"
	_portrait_popushok_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_portrait_popushok_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait_popushok_frame.custom_minimum_size = Vector2(154, 150)
	_portrait_popushok_frame.size = Vector2(154, 150)
	dlg_root.add_child(_portrait_popushok_frame)

	_portrait_popushok_clip = Control.new()
	_portrait_popushok_clip.name = "PopushokPortraitClip"
	_portrait_popushok_clip.clip_contents = true
	_portrait_popushok_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait_popushok_clip.position = Vector2(16, 18)
	_portrait_popushok_clip.size = Vector2(122, 114)
	_portrait_popushok_frame.add_child(_portrait_popushok_clip)

	_portrait_popushok_bg = TextureRect.new()
	_portrait_popushok_bg.name = "PopushokPortraitBg"
	_portrait_popushok_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_portrait_popushok_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_popushok_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_portrait_popushok_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait_popushok_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_portrait_popushok_clip.add_child(_portrait_popushok_bg)

	_portrait_popushok_shadow = Control.new()
	_portrait_popushok_shadow.name = "PopushokPortraitShadow"
	_portrait_popushok_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait_popushok_shadow.set_anchors_preset(Control.PRESET_FULL_RECT)
	_portrait_popushok_shadow.draw.connect(_draw_popushok_portrait_shadow)
	_portrait_popushok_clip.add_child(_portrait_popushok_shadow)

	_portrait_popushok = PopuhovoTheme.make_popushok_portrait("player_baby", "crown_grey", 3)
	_portrait_popushok.position = Vector2.ZERO
	_portrait_popushok_clip.add_child(_portrait_popushok)

	_portrait_popushok_overlay = TextureRect.new()
	_portrait_popushok_overlay.name = "PopushokPortraitOverlay"
	_portrait_popushok_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_portrait_popushok_overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_popushok_overlay.stretch_mode = TextureRect.STRETCH_SCALE
	_portrait_popushok_overlay.position = Vector2.ZERO
	_portrait_popushok_overlay.size = Vector2(154, 150)
	_portrait_popushok_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait_popushok_frame.add_child(_portrait_popushok_overlay)
	_apply_popushok_portrait_theme("player_baby")

	# Clipped bottom-aligned bust portrait frame for humanoid speakers (Larn, Otsi, Swamp Master)
	var bust_slot := PopuhovoTheme.make_bust_portrait_frame(
		"larn",
		Color(0.95, 0.91, 0.82, 1.0),
		Color(0.42, 0.25, 0.12, 1.0),
		Vector2(154.0, 150.0),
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

	_portrait_partner_frame = PanelContainer.new()
	_portrait_partner_frame.visible = false
	_portrait_partner_frame.custom_minimum_size = Vector2(56, 56)
	_portrait_partner_frame.size = Vector2(56, 56)
	_portrait_partner_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_portrait_partner_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var p_sb := StyleBoxFlat.new()
	p_sb.bg_color = Color("#fbf2dc")
	p_sb.border_color = Color("#c88a24")
	p_sb.set_border_width_all(2)
	p_sb.set_corner_radius_all(9)
	p_sb.content_margin_left = 4
	p_sb.content_margin_right = 4
	p_sb.content_margin_top = 4
	p_sb.content_margin_bottom = 4
	_portrait_partner_frame.add_theme_stylebox_override("panel", p_sb)
	dlg_root.add_child(_portrait_partner_frame)

	_portrait_partner_tex = TextureRect.new()
	_portrait_partner_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_portrait_partner_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_partner_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait_partner_tex.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_portrait_partner_tex.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_portrait_partner_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait_partner_frame.add_child(_portrait_partner_tex)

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

	_vn_header_style_normal = PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_normal.png", 12, 5)
	_vn_header_style_normal.modulate_color = Color(1.06, 0.96, 0.80, 1.0)

	_vn_header_style_callback = PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_normal.png", 12, 5)
	_vn_header_style_callback.modulate_color = Color(0.58, 0.84, 1.42, 1.0)

	_vn_header_pill = PanelContainer.new()
	_vn_header_pill.visible = false
	_vn_header_pill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_vn_header_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_vn_header_pill.add_theme_stylebox_override("panel", _vn_header_style_normal)
	name_row.add_child(_vn_header_pill)

	_vn_header_lbl = PopuhovoTheme.make_label("", 13, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_vn_header_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_vn_header_lbl.add_theme_color_override("font_outline_color", Color(0.12, 0.05, 0.02, 0.94))
	_vn_header_lbl.add_theme_constant_override("outline_size", 1)
	_vn_header_pill.add_child(_vn_header_lbl)

	var name_spacer := Control.new()
	name_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	name_row.add_child(name_spacer)

	_history_btn = Button.new()
	_history_btn.text = "История [H]"
	_history_btn.tooltip_text = "Открыть журнал реплик этой беседы [H]"
	_history_btn.custom_minimum_size = Vector2(114, 30)
	_history_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_history_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_history_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_history_btn.focus_mode = Control.FOCUS_NONE
	_history_btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	_history_btn.add_theme_font_size_override("font_size", 13)
	_history_btn.add_theme_color_override("font_color", PopuhovoTheme.CREAM_LIGHT)
	_history_btn.add_theme_color_override("font_hover_color", PopuhovoTheme.GOLD_ACCENT)
	_history_btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.GOLD_ACCENT)
	_history_btn.add_theme_color_override("font_outline_color", Color(0.12, 0.05, 0.02, 0.92))
	_history_btn.add_theme_constant_override("outline_size", 1)
	_history_btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_normal.png", 10, 4))
	_history_btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_hover.png", 10, 4))
	_history_btn.add_theme_stylebox_override("pressed", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_pressed.png", 10, 4))
	_history_btn.pressed.connect(_toggle_history_panel)
	name_row.add_child(_history_btn)

	_body = PopuhovoTheme.make_label("", 18, PopuhovoTheme.INK_DARK)
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.add_theme_constant_override("line_spacing", 4)
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_vbox.add_child(_body)

	_gift_tray = PanelContainer.new()
	_gift_tray.visible = false
	_gift_tray.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_gift_tray.mouse_filter = Control.MOUSE_FILTER_STOP
	_gift_tray.mouse_force_pass_scroll_events = false
	_gift_tray.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_gift_tray.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_gift_tray.offset_left = 156
	_gift_tray.offset_right = 0
	_gift_tray.offset_top = -230
	_gift_tray.offset_bottom = -230
	_gift_tray.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(18, 12))
	_gift_tray.gui_input.connect(_on_gift_tray_gui_input)
	dlg_root.add_child(_gift_tray)

	var tray_vbox := VBoxContainer.new()
	tray_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tray_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tray_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	tray_vbox.add_theme_constant_override("separation", 6)
	tray_vbox.mouse_filter = Control.MOUSE_FILTER_PASS
	_gift_tray.add_child(tray_vbox)

	_gift_tray_hdr = HBoxContainer.new()
	_gift_tray_hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gift_tray_hdr.add_theme_constant_override("separation", 8)
	_gift_tray_hdr.mouse_filter = Control.MOUSE_FILTER_PASS
	tray_vbox.add_child(_gift_tray_hdr)

	_gift_tray_title_lbl = PopuhovoTheme.make_label("♥ Угостить", 13, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_gift_tray_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gift_tray_title_lbl.add_theme_color_override("font_outline_color", Color(0.14, 0.06, 0.02, 0.92))
	_gift_tray_title_lbl.add_theme_constant_override("outline_size", 1)
	_gift_tray_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gift_tray_hdr.add_child(_gift_tray_title_lbl)

	_gift_page_lbl = PopuhovoTheme.make_label("1/1", 13, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_gift_page_lbl.custom_minimum_size = Vector2(44, 0)
	_gift_page_lbl.add_theme_color_override("font_outline_color", Color(0.14, 0.06, 0.02, 0.92))
	_gift_page_lbl.add_theme_constant_override("outline_size", 1)
	_gift_page_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gift_tray_hdr.add_child(_gift_page_lbl)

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

	_vn_story_btn = _make_dlg_btn("★ Сюжетная беседа", Vector2(168, 42))
	_vn_story_btn.visible = false
	_vn_story_btn.pressed.connect(_on_vn_story_btn_pressed)
	btn_row.add_child(_vn_story_btn)

	_personal_story_btn = _make_dlg_btn("★ Личная история: Глава I", Vector2(198, 42))
	_personal_story_btn.visible = false
	_personal_story_btn.pressed.connect(_on_personal_story_btn_pressed)
	btn_row.add_child(_personal_story_btn)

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

	_build_vn_memory_banner(dlg_root)
	_build_vn_choices_panel(dlg_root)
	_build_history_panel(dlg_root)


func _make_vn_oak_bar_style(pad_x: int = 44, pad_y: int = 10) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = TEX_VN_PROMPT_BAR
	sb.texture_margin_left = 50
	sb.texture_margin_right = 50
	sb.texture_margin_top = 18
	sb.texture_margin_bottom = 18
	sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


func _make_vn_choice_scroll_style(tex: Texture2D, tint: Color = Color.WHITE) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = 50
	sb.texture_margin_right = 50
	sb.texture_margin_top = 14
	sb.texture_margin_bottom = 14
	sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	sb.modulate_color = tint
	return sb


func _build_vn_memory_banner(dlg_root: Control) -> void:
	_vn_memory_banner = PanelContainer.new()
	_vn_memory_banner.visible = false
	_vn_memory_banner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_vn_memory_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vn_memory_banner.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_vn_memory_banner.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_vn_memory_banner.offset_left = 114
	_vn_memory_banner.offset_right = -114
	_vn_memory_banner.offset_top = -234
	_vn_memory_banner.offset_bottom = -234
	_vn_memory_banner.add_theme_stylebox_override("panel", _make_vn_oak_bar_style(44, 14))
	dlg_root.add_child(_vn_memory_banner)

	var hbox := HBoxContainer.new()
	hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_theme_constant_override("separation", 10)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vn_memory_banner.add_child(hbox)

	var icon_socket := PanelContainer.new()
	icon_socket.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon_socket.custom_minimum_size = Vector2(34, 34)
	icon_socket.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon_socket.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_socket.add_theme_stylebox_override("panel", PopuhovoTheme.make_slot_style(true))
	hbox.add_child(icon_socket)

	_vn_memory_icon = TextureRect.new()
	_vn_memory_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_vn_memory_icon.custom_minimum_size = Vector2(22, 22)
	_vn_memory_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_vn_memory_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_vn_memory_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_vn_memory_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_vn_memory_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_socket.add_child(_vn_memory_icon)

	_vn_memory_lbl = PopuhovoTheme.make_label("", 14, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_vn_memory_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_vn_memory_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_vn_memory_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_vn_memory_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_vn_memory_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.94))
	_vn_memory_lbl.add_theme_constant_override("outline_size", 1)
	_vn_memory_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(_vn_memory_lbl)


func _build_vn_choices_panel(dlg_root: Control) -> void:
	# Authentic centered woodland storybook composition:
	# Crowned carved walnut-oak prompt ribbon + 3 path-themed botanical rolled parchment scrolls!
	_vn_choices_panel = PanelContainer.new()
	_vn_choices_panel.visible = false
	_vn_choices_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	_vn_choices_panel.mouse_force_pass_scroll_events = false
	_vn_choices_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_vn_choices_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_vn_choices_panel.offset_left = 124
	_vn_choices_panel.offset_right = -124
	_vn_choices_panel.offset_top = -236
	_vn_choices_panel.offset_bottom = -236
	var empty_sb := StyleBoxEmpty.new()
	empty_sb.content_margin_left = 0
	empty_sb.content_margin_right = 0
	empty_sb.content_margin_top = 0
	empty_sb.content_margin_bottom = 2
	_vn_choices_panel.add_theme_stylebox_override("panel", empty_sb)
	dlg_root.add_child(_vn_choices_panel)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 5)
	vbox.mouse_filter = Control.MOUSE_FILTER_PASS
	_vn_choices_panel.add_child(vbox)

	# Crowned walnut-oak prompt ribbon wrapper (allows the 16-bit royal crown crest to rise cleanly above the rim!)
	var prompt_stage := Control.new()
	prompt_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prompt_stage.custom_minimum_size = Vector2(0, 56)
	prompt_stage.mouse_filter = Control.MOUSE_FILTER_PASS
	vbox.add_child(prompt_stage)

	var prompt_plaque := PanelContainer.new()
	prompt_plaque.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	prompt_plaque.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	prompt_plaque.offset_left = 14
	prompt_plaque.offset_right = -14
	prompt_plaque.offset_top = 10
	prompt_plaque.offset_bottom = 0
	prompt_plaque.mouse_filter = Control.MOUSE_FILTER_STOP
	prompt_plaque.add_theme_stylebox_override("panel", _make_vn_oak_bar_style(44, 9))
	prompt_stage.add_child(prompt_plaque)

	var crown_crest := TextureRect.new()
	crown_crest.texture = TEX_VN_CROWN_CREST
	crown_crest.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	crown_crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crown_crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crown_crest.anchor_left = 0.5
	crown_crest.anchor_right = 0.5
	crown_crest.anchor_top = 0.0
	crown_crest.anchor_bottom = 0.0
	crown_crest.offset_left = -46
	crown_crest.offset_right = 46
	crown_crest.offset_top = -1
	crown_crest.offset_bottom = 20
	crown_crest.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_stage.add_child(crown_crest)

	var prompt_row := HBoxContainer.new()
	prompt_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prompt_row.add_theme_constant_override("separation", 8)
	prompt_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_plaque.add_child(prompt_row)

	var prompt_ico := TextureRect.new()
	prompt_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	prompt_ico.custom_minimum_size = Vector2(20, 20)
	prompt_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	prompt_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	prompt_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	prompt_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(VN_PROMPT_ICON_PATH):
		prompt_ico.texture = load(VN_PROMPT_ICON_PATH) as Texture2D
	prompt_row.add_child(prompt_ico)

	_vn_prompt_lbl = PopuhovoTheme.make_label("Твой выбор:", 15, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, true)
	_vn_prompt_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_vn_prompt_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_vn_prompt_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_vn_prompt_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_vn_prompt_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.94))
	_vn_prompt_lbl.add_theme_constant_override("outline_size", 2)
	_vn_prompt_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_row.add_child(_vn_prompt_lbl)

	_vn_key_hint_lbl = PopuhovoTheme.make_label("1 · 2 · 3", 12, Color(0.95, 0.88, 0.72, 0.88), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_vn_key_hint_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_vn_key_hint_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_vn_key_hint_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.90))
	_vn_key_hint_lbl.add_theme_constant_override("outline_size", 1)
	_vn_key_hint_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_row.add_child(_vn_key_hint_lbl)

	_vn_choices_list = VBoxContainer.new()
	_vn_choices_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_vn_choices_list.add_theme_constant_override("separation", 4)
	_vn_choices_list.mouse_filter = Control.MOUSE_FILTER_PASS
	vbox.add_child(_vn_choices_list)


func _build_history_panel(dlg_root: Control) -> void:
	_history_panel = PanelContainer.new()
	_history_panel.visible = false
	_history_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_history_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_history_panel.mouse_force_pass_scroll_events = false
	_history_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_history_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_history_panel.offset_left = 124
	_history_panel.offset_right = -124
	_history_panel.offset_top = -236
	_history_panel.offset_bottom = -236

	# Authentic mossy carved oak-and-birch storybook scroll frame (ui_panel_birch.png)!
	var hist_sb := StyleBoxTexture.new()
	hist_sb.texture = TEX_BIRCH_SPREAD
	hist_sb.texture_margin_left = 52
	hist_sb.texture_margin_right = 52
	hist_sb.texture_margin_top = 32
	hist_sb.texture_margin_bottom = 32
	hist_sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	hist_sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	hist_sb.content_margin_left = 34
	hist_sb.content_margin_right = 34
	hist_sb.content_margin_top = 26
	hist_sb.content_margin_bottom = 26
	_history_panel.add_theme_stylebox_override("panel", hist_sb)
	dlg_root.add_child(_history_panel)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 6)
	_history_panel.add_child(vbox)

	var hdr := HBoxContainer.new()
	hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_theme_constant_override("separation", 8)
	vbox.add_child(hdr)

	var hist_ico := TextureRect.new()
	hist_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hist_ico.custom_minimum_size = Vector2(20, 20)
	hist_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hist_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hist_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hist_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(VN_HISTORY_ICON_PATH):
		hist_ico.texture = load(VN_HISTORY_ICON_PATH) as Texture2D
	hdr.add_child(hist_ico)

	var title_lbl := PopuhovoTheme.make_label("История беседы", 16, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	title_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	hdr.add_child(title_lbl)

	_history_count_lbl = PopuhovoTheme.make_label("", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, false)
	_history_count_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_history_count_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(_history_count_lbl)

	var hdr_spacer := Control.new()
	hdr_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hdr.add_child(hdr_spacer)

	var close_btn := Button.new()
	close_btn.text = "✕ [Esc / H]"
	close_btn.custom_minimum_size = Vector2(96, 26)
	close_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	close_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	close_btn.add_theme_font_size_override("font_size", 12)
	close_btn.add_theme_color_override("font_color", PopuhovoTheme.CREAM_LIGHT)
	close_btn.add_theme_color_override("font_hover_color", PopuhovoTheme.GOLD_ACCENT)
	close_btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_normal.png", 8, 3))
	close_btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_hover.png", 8, 3))
	close_btn.add_theme_stylebox_override("pressed", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_pressed.png", 8, 3))
	close_btn.pressed.connect(_close_history_panel)
	hdr.add_child(close_btn)

	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(0, 1)
	divider.color = Color(0.68, 0.54, 0.36, 0.55)
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(divider)

	_history_scroll = ScrollContainer.new()
	_history_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_history_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_history_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(_history_scroll)

	_history_list = VBoxContainer.new()
	_history_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_history_list.add_theme_constant_override("separation", 6)
	PopuhovoTheme.add_scroll_child(_history_scroll, _history_list, 10)


func _on_dialogue_requested(dialogue_id: String, npc_ref: Node) -> void:
	var cfg := DataRegistry.get_dialogue(dialogue_id)
	if cfg.is_empty():
		return
	_vn_active = false
	_vn_episode_id = ""
	_vn_episode = {}
	_vn_phase = ""
	_vn_lines.clear()
	_vn_backlog.clear()
	_lines = []
	_line_speakers = []
	_line_idx = 0
	_full_text = ""
	_reveal_pos = 0.0
	if _body != null:
		_body.text = ""
		_body.visible_characters = -1
	_pending_vn_episode_id = ""
	_personal_active = false
	_personal_arc_id = ""
	_personal_arc = {}
	_personal_stage_idx = 0
	_personal_stage_def = {}
	_personal_phase = ""
	_pending_personal_arc_id = ""
	_vn_memory_banner_active = false
	if _portrait_partner_frame != null:
		_portrait_partner_frame.visible = false
	if _personal_story_btn != null:
		_personal_story_btn.visible = false
	if _vn_scrim != null:
		_vn_scrim.visible = false
	if _vn_header_pill != null:
		_vn_header_pill.visible = false
	if _vn_choices_panel != null:
		_vn_choices_panel.visible = false
	if _vn_memory_banner != null:
		_vn_memory_banner.visible = false
	if _history_panel != null:
		_history_panel.visible = false
	if _next_btn != null:
		_next_btn.visible = true
		_next_btn.text = "%s [E / Space]" % DataRegistry.loc("DLG_NEXT")

	_npc_ref = npc_ref
	_current_dialogue_id = dialogue_id
	_lines = (cfg.get("lines", []) as Array).duplicate(true)
	_line_speakers = (cfg.get("line_speakers", []) as Array).duplicate(true)
	_line_idx = 0
	_full_text = ""
	_reveal_pos = 0.0
	_body.text = ""
	_body.visible_characters = 0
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
		if _portrait_popushok_frame != null:
			_portrait_popushok_frame.visible = false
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
	var met_sp: String = _current_npc_species
	if met_sp.is_empty() and POPUSHOK_PORTRAIT_MAP.has(dialogue_id):
		var mapped_p: String = str(POPUSHOK_PORTRAIT_MAP[dialogue_id])
		if mapped_p != "player_baby" and not mapped_p.is_empty():
			met_sp = mapped_p
	if not met_sp.is_empty() and not met_sp.begins_with("cornelius"):
		FluffSystem.mark_villager_met(met_sp, false)
	var giftable := (not _current_npc_species.is_empty()) and (not _current_npc_species.begins_with("cornelius")) and (not dialogue_id in [
		"trepuh_dirty",
		"trepuh_follow_to_bath",
		"snezhinka_wait_swamp_master",
		"swamp_master_coffee_request",
		"swamp_master_coffee_waiting",
		"swamp_master_coffee_delivered",
		"swamp_master_suetun_clue",
		"veseluh_wind_rings_intro",
		"gnezdyuh_coffee_hint",
		"gnezdyuh_build_tutorial",
		"barrier_finale_cornelius",
	])
	if _hearts_lbl != null:
		_hearts_lbl.visible = giftable
	if _gift_btn != null:
		_gift_btn.visible = giftable
	if giftable:
		_refresh_hearts_and_gift_cue()
	_refresh_vn_story_button(dialogue_id, npc_ref)
	_refresh_personal_story_button(dialogue_id, npc_ref)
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
					_order_btn.text = "◆ Отдать: %s" % req_name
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
	if dialogue_id.begins_with("cornelius"):
		return "res://assets/original/ui/portrait_cornelius.png"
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
	if _portrait_popushok_frame != null:
		_portrait_popushok_frame.visible = false
	if _portrait_popushok != null:
		_portrait_popushok.visible = false
	if _portrait_bust_frame == null:
		return
	var is_cornelius: bool = tex_path.contains("portrait_cornelius")
	PopuhovoTheme.apply_bust_frame_theme(_portrait_bust_frame, "larn" if is_cornelius else "swamp_master")
	var bg_rect: TextureRect = _portrait_bust_frame.get_node_or_null("ClipPanel/BgRect") as TextureRect
	if bg_rect != null:
		if is_cornelius:
			bg_rect.modulate = Color(0.68, 0.72, 0.86, 1.0)
		elif tex_path.ends_with("portrait_agent_puhpuher.png"):
			bg_rect.modulate = Color(0.92, 0.84, 0.70, 1.0)
		else:
			bg_rect.modulate = Color(0.54, 0.48, 0.42, 1.0)
	if _portrait_bust != null:
		_portrait_bust.visible = false
	if _portrait_custom_bust != null:
		var tex: Texture2D = load(tex_path) as Texture2D if ResourceLoader.exists(tex_path) else null
		var base_path: String = tex_path.trim_suffix(".png")
		var blink_path: String = "%s_blink.png" % base_path
		var talk_path: String = "%s_talk.png" % base_path
		_custom_bust_idle = tex
		_custom_bust_blink = (load(blink_path) as Texture2D) if ResourceLoader.exists(blink_path) else tex
		_custom_bust_talk = (load(talk_path) as Texture2D) if ResourceLoader.exists(talk_path) else tex
		_custom_bust_blink_cd = randf_range(1.8, 3.8)
		_custom_bust_blink_timer = 0.0
		_custom_bust_talk_clock = 0.0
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
	if sp_id == "elder_mole" or sp_id == "dungeon_elder_mole":
		_show_custom_bust_portrait("res://assets/original/portraits/elder_mole_portrait.png")
		return
	if sp_id == "agent_puhpuher":
		_show_custom_bust_portrait("res://assets/original/ui/portrait_agent_puhpuher.png")
		return
	if sp_id == "cornelius" or sp_id.begins_with("cornelius"):
		var cornelius_path := "res://assets/original/ui/portrait_cornelius.png"
		if ResourceLoader.exists(cornelius_path):
			_show_custom_bust_portrait(cornelius_path)
		elif _portrait_bust_frame != null:
			_custom_bust_idle = null
			_custom_bust_blink = null
			_custom_bust_talk = null
			if _portrait_prop_frame != null:
				_portrait_prop_frame.visible = false
			if _portrait_popushok_frame != null:
				_portrait_popushok_frame.visible = false
			if _portrait_popushok != null:
				_portrait_popushok.visible = false
			if _portrait_custom_bust != null:
				_portrait_custom_bust.visible = false
			PopuhovoTheme.update_popushok_portrait(_portrait_bust, "larn", "")
			PopuhovoTheme.apply_bust_frame_theme(_portrait_bust_frame, "larn")
			if _portrait_bust != null:
				_portrait_bust.visible = true
			_portrait_bust_frame.visible = true
		return
	if CUSTOM_PORTRAIT_MAP.has(sp_id):
		var mapped_custom: String = str(CUSTOM_PORTRAIT_MAP[sp_id])
		if ResourceLoader.exists(mapped_custom):
			_show_custom_bust_portrait(mapped_custom)
			return
	var resolved_acc: String = acc_id
	if sp_id == "player_baby" and resolved_acc.is_empty():
		resolved_acc = "crown_gold" if FluffSystem.is_gold_crown() else "crown_grey"
	if _portrait_prop_frame != null:
		_portrait_prop_frame.visible = false
	if _portrait_custom_bust != null:
		_portrait_custom_bust.visible = false
	if _portrait_bust_frame != null:
		var bg_rect: TextureRect = _portrait_bust_frame.get_node_or_null("ClipPanel/BgRect") as TextureRect
		if bg_rect != null:
			bg_rect.modulate = Color.WHITE
	_portrait_species_id = sp_id
	if AnimatedPopushokPortrait.is_bust_species(sp_id) and _portrait_bust_frame != null:
		PopuhovoTheme.update_popushok_portrait(_portrait_bust, sp_id, resolved_acc)
		PopuhovoTheme.apply_bust_frame_theme(_portrait_bust_frame, sp_id)
		if _portrait_bust != null:
			_portrait_bust.visible = true
		_portrait_bust_frame.visible = true
		if _portrait_popushok_frame != null:
			_portrait_popushok_frame.visible = false
		if _portrait_popushok != null:
			_portrait_popushok.visible = false
	else:
		PopuhovoTheme.update_popushok_portrait(_portrait_popushok, sp_id, resolved_acc)
		_apply_popushok_portrait_theme(sp_id)
		if _portrait_popushok_frame != null:
			_portrait_popushok_frame.visible = true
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
		_append_backlog(_speaker.text, _full_text, "line")
	else:
		_full_text = ""
		_reveal_pos = 0.0
		_body.text = ""
		_body.visible_characters = -1
	_sync_portrait_anchors()
	call_deferred("_sync_portrait_anchors")


func _get_popushok_portrait_theme(sp_id: String) -> Dictionary:
	var ui_dir := "res://assets/original/ui/"
	# 1. Royal / Starlight Twilight (Ugolyok, Midnight, Star, Eclipse)
	if sp_id in ["player_baby", "player_gold", "royal_popuh", "midnight_popuh", "star_snezhik", "eclipse_popuh", "lunar_popuh", "mnemo_popuh"]:
		return {
			"frame": "%sui_portrait_frame_royal.png" % ui_dir,
			"bg": "%sui_portrait_bg_royal.png" % ui_dir,
			"clip": Rect2(17.0 / 160.0, 21.0 / 156.0, 126.0 / 160.0, 118.0 / 156.0),
		}
	# 2. Snow & Northern Aurora (Snezhinka, Frost Elder, Aurora, Pine, SuperSnezh, Sea)
	if sp_id in ["snezhik", "snezhik_nostar", "frost_elder", "aurora_snezhik", "pine_snezhik", "super_snezh", "sea_popuh", "rain_popuh", "dozhdinka"]:
		return {
			"frame": "%sui_portrait_frame_larn.png" % ui_dir,
			"bg": "%sui_portrait_bg_snow.png" % ui_dir,
			"clip": Rect2(12.0 / 160.0, 19.0 / 156.0, 136.0 / 160.0, 120.0 / 156.0),
		}
	# 3. Berry & Fairy Garden (Strawberry, Blueberry, Mint, Lingon, Solar, Fire, Veseluh, Honey, Krasotun)
	if sp_id in ["strawberry_popuh", "blueberry_popuh", "mint_popuh", "lingon_popuh", "solar_popuh", "fire_popuh", "veseluh", "honey_popuh", "krasotun", "shustrik_trader"]:
		return {
			"frame": "%sui_portrait_frame_berry.png" % ui_dir,
			"bg": "%sui_portrait_bg_berry.png" % ui_dir,
			"clip": Rect2(20.0 / 160.0, 20.0 / 156.0, 120.0 / 160.0, 116.0 / 156.0),
		}
	# 4. Magical Marshes & Thicket (Marsh, Healer, Suetun, all Trepuhi)
	if sp_id in ["marsh_popuh", "healer_popuh", "healer_trepuh", "suetun", "trepuh", "wild_trepuh", "trepuh_state"] or sp_id.contains("trepuh"):
		return {
			"frame": "%sui_portrait_frame_swamp.png" % ui_dir,
			"bg": "%sui_portrait_bg_marsh.png" % ui_dir,
			"clip": Rect2(20.0 / 160.0, 22.0 / 156.0, 120.0 / 160.0, 116.0 / 156.0),
		}
	# 5. Cozy Oak Nursery & Woodland Glade (Gnezdyuh, Earth, Gribunchik, Vnimun, Teachers, Nursery babies)
	return {
		"frame": "%sui_portrait_frame_swamp.png" % ui_dir,
		"bg": "%sui_portrait_bg_nursery.png" % ui_dir,
		"clip": Rect2(20.0 / 160.0, 22.0 / 156.0, 120.0 / 160.0, 116.0 / 156.0),
	}


func _apply_popushok_portrait_theme(sp_id: String) -> void:
	if _portrait_popushok_frame == null or _portrait_popushok_clip == null:
		return
	var theme_d: Dictionary = _get_popushok_portrait_theme(sp_id)
	var outer: Vector2 = _portrait_popushok_frame.size
	if outer.x <= 4.0:
		outer = _portrait_popushok_frame.custom_minimum_size
	var clip_n: Rect2 = theme_d["clip"] as Rect2
	_portrait_popushok_clip.position = Vector2(roundf(outer.x * clip_n.position.x), roundf(outer.y * clip_n.position.y))
	_portrait_popushok_clip.size = Vector2(roundf(outer.x * clip_n.size.x), roundf(outer.y * clip_n.size.y))
	if _portrait_popushok_bg != null:
		var bg_p: String = str(theme_d["bg"])
		_portrait_popushok_bg.texture = load(bg_p) as Texture2D if ResourceLoader.exists(bg_p) else null
	if _portrait_popushok_shadow != null:
		_portrait_popushok_shadow.queue_redraw()
	if _portrait_popushok_overlay != null:
		var fr_p: String = str(theme_d["frame"])
		_portrait_popushok_overlay.texture = load(fr_p) as Texture2D if ResourceLoader.exists(fr_p) else null
		_portrait_popushok_overlay.position = Vector2.ZERO
		_portrait_popushok_overlay.size = outer


func _draw_popushok_portrait_shadow() -> void:
	if _portrait_popushok_shadow == null:
		return
	var sz: Vector2 = _portrait_popushok_shadow.size
	if sz.x <= 4.0 or sz.y <= 4.0:
		return
	var scx: float = roundf(sz.x * 0.5)
	var scy: float = roundf(sz.y - 9.0)
	_portrait_popushok_shadow.draw_set_transform(Vector2(scx, scy), 0.0, Vector2(1.0, 0.28))
	_portrait_popushok_shadow.draw_circle(Vector2.ZERO, 38.0, Color(0.06, 0.05, 0.08, 0.30))
	_portrait_popushok_shadow.draw_circle(Vector2.ZERO, 24.0, Color(0.04, 0.03, 0.06, 0.26))
	_portrait_popushok_shadow.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _get_species_portrait_target_height(sp_id: String) -> float:
	# Canonical in-lore relative Popushok heights inside the ~116px ornate portrait window:
	# Gnezdyuh & Elder Guardians fill the frame warmly; Ugolyok & Snezhinka are visibly smaller & cuter!
	if sp_id == "gnezdyuh":
		return 98.0
	if sp_id == "frost_elder" or sp_id == "labyrinth_trepuh_king":
		return 94.0
	if sp_id in ["player_baby", "player_gold", "royal_popuh", "trepuh_state"]:
		return 76.0
	if sp_id in ["snezhik", "snezhik_nostar", "aurora_snezhik", "pine_snezhik", "star_snezhik", "super_snezh", "gribunchik"] \
			or sp_id.begins_with("baby_") or sp_id.begins_with("nursery_"):
		return 70.0
	return 85.0


func _get_portrait_content_metrics(tex: Texture2D) -> Dictionary:
	if tex == null:
		return {"w": 64.0, "h": 54.0, "cx": 32.0, "bottom": 52.0}
	var key: String = tex.resource_path
	if not key.is_empty() and _portrait_content_metrics.has(key):
		return _portrait_content_metrics[key] as Dictionary
	var tw: float = float(tex.get_width())
	var th: float = float(tex.get_height())
	var metrics: Dictionary = {"w": tw, "h": th, "cx": tw * 0.5, "bottom": th - 1.0}
	var img: Image = tex.get_image()
	if img != null and not img.is_empty():
		var used: Rect2i = img.get_used_rect()
		if used.size.x > 0 and used.size.y > 0:
			metrics = {
				"w": float(used.size.x),
				"h": float(used.size.y),
				"cx": float(used.position.x) + float(used.size.x) * 0.5,
				"bottom": float(used.position.y + used.size.y),
			}
	if not key.is_empty():
		_portrait_content_metrics[key] = metrics
	return metrics


func _sync_portrait_anchors() -> void:
	if _panel == null:
		return
	var inner_left_x := 30.0
	var panel_cy := _panel.position.y + _panel.size.y * 0.5
	if _portrait_popushok_frame != null:
		_portrait_popushok_frame.position = Vector2(
			inner_left_x,
			roundf(panel_cy - _portrait_popushok_frame.size.y * 0.5)
		)
	if _portrait_popushok != null and _portrait_popushok_clip != null:
		var clip_sz: Vector2 = _portrait_popushok_clip.size
		if clip_sz.x <= 4.0:
			clip_sz = Vector2(118.0, 114.0)
		var p_scale: float = float(maxi(1, _portrait_popushok.pixel_scale))
		var cur_tex: Texture2D = _portrait_popushok._tex_idle
		var m: Dictionary = _get_portrait_content_metrics(cur_tex)
		var content_w: float = maxf(16.0, float(m["w"]))
		var content_h: float = maxf(16.0, float(m["h"]))
		var content_cx: float = float(m["cx"])
		var content_bot: float = float(m["bottom"])
		var target_h: float = _get_species_portrait_target_height(_portrait_species_id)
		var desired_px_mul: float = target_h / content_h
		var max_w_mul: float = (clip_sz.x - 10.0) / content_w
		var max_h_mul: float = (clip_sz.y - 12.0) / content_h
		var final_px_mul: float = minf(desired_px_mul, minf(max_w_mul, max_h_mul))
		var fit: float = clampf(final_px_mul / p_scale, 0.25, 1.05)
		_portrait_popushok.scale = Vector2(fit, fit)
		var ground_y: float = clip_sz.y - 8.0
		_portrait_popushok.position = Vector2(
			roundf(clip_sz.x * 0.5 - content_cx * p_scale * fit),
			roundf(ground_y - content_bot * p_scale * fit)
		)
		if _portrait_popushok_shadow != null:
			_portrait_popushok_shadow.queue_redraw()
	if _portrait_bust_frame != null:
		_portrait_bust_frame.position = Vector2(
			inner_left_x,
			roundf(panel_cy - _portrait_bust_frame.size.y * 0.5)
		)
	if _portrait_prop_frame != null:
		_portrait_prop_frame.position = Vector2(
			inner_left_x + 4.0,
			roundf(panel_cy - _portrait_prop_frame.size.y * 0.5)
		)
	if _portrait_partner_frame != null:
		_portrait_partner_frame.position = Vector2(
			inner_left_x + 106.0,
			roundf(_panel.position.y + _panel.size.y - 68.0)
		)
	var parent_ctrl: Control = _panel.get_parent_control()
	if parent_ctrl != null:
		var rel_bottom: float = _panel.position.y - parent_ctrl.size.y - 6.0
		if _gift_tray != null:
			var tray_h: float = maxf(54.0, _gift_tray.get_combined_minimum_size().y)
			_gift_tray.offset_left = 156.0
			_gift_tray.offset_right = 0.0
			_gift_tray.offset_bottom = rel_bottom
			_gift_tray.offset_top = rel_bottom - tray_h
		if _vn_memory_banner != null:
			var mem_h: float = maxf(52.0, _vn_memory_banner.get_combined_minimum_size().y)
			_vn_memory_banner.offset_bottom = rel_bottom
			_vn_memory_banner.offset_top = rel_bottom - mem_h
		if _vn_choices_panel != null:
			var ch_h: float = maxf(184.0, _vn_choices_panel.get_combined_minimum_size().y)
			_vn_choices_panel.offset_bottom = rel_bottom + 2.0
			_vn_choices_panel.offset_top = rel_bottom + 2.0 - ch_h
		if _history_panel != null:
			var hist_h: float = 248.0
			_history_panel.offset_bottom = rel_bottom
			_history_panel.offset_top = rel_bottom - hist_h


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
	if _history_panel != null and _history_panel.visible:
		_history_panel.visible = false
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
	var show_care := FluffSystem.is_wild_trepuh_species(_current_npc_species) and not FluffSystem.is_wild_popushok_groomed(_current_npc_species) and _current_dialogue_id != "bramble_snowflake_thief" and _current_dialogue_id != "witness_bramble_barrier"
	_care_btn.visible = show_care
	if not show_care:
		return
	var care_owned := FluffSystem.get_owned_care_items()
	if care_owned.is_empty():
		_care_btn.disabled = true
		_care_btn.text = DataRegistry.loc("DLG_BTN_CARE_NEED")
		_care_btn.tooltip_text = "Смастери Пуховую чесалку, Мятный бальзам или Шёлковый шампунь у печки Гнездюха"
	elif care_owned.size() == 1:
		var cid := care_owned[0]
		var cdef := DataRegistry.get_item(cid)
		var cname := DataRegistry.loc(str(cdef.get("name_key", cid)))
		_care_btn.disabled = false
		_care_btn.text = "✦ %s" % cname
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
	if _history_panel != null and _history_panel.visible:
		_history_panel.visible = false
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
		_gift_tray_title_lbl.text = "✦ Уход за пухом"
	if _gift_page_lbl != null:
		_gift_page_lbl.visible = false
	if _gift_prev_btn != null:
		_gift_prev_btn.visible = false
	if _gift_next_btn != null:
		_gift_next_btn.visible = false

	var care_owned: Array[String] = FluffSystem.get_owned_care_items()
	if care_owned.is_empty():
		if _gift_tray_hdr != null:
			_gift_tray_hdr.visible = false
		_gift_grid.columns = 1
		var empty_lbl := PopuhovoTheme.make_label("✦ Уход за пухом · Нет средств ухода — смастери их у печки Гнездюха!", 14, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		empty_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		empty_lbl.custom_minimum_size = Vector2(0, 32)
		empty_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		empty_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_gift_grid.add_child(empty_lbl)
		call_deferred("_sync_portrait_anchors")
		return
	if _gift_tray_hdr != null:
		_gift_tray_hdr.visible = true

	_gift_grid.columns = mini(3, maxi(1, care_owned.size()))
	for cid in care_owned:
		var def: Dictionary = DataRegistry.get_item(cid)
		var cname: String = DataRegistry.loc(str(def.get("name_key", cid)))
		var cnt: int = int(FluffSystem.inventory.get(cid, 0))
		var h_hint: String = "+3 ♥" if cid == "silk_shampoo" else "+2 ♥"
		var cbtn: Button = _make_treat_card_btn(cid, "%s · %s" % [cname, h_hint], cnt, false)
		cbtn.tooltip_text = "Применить %s для бережного ухода за пухом\nПКМ — от чего помогает" % cname
		var chosen: String = cid
		cbtn.pressed.connect(func() -> void: _on_care_chosen(chosen))
		cbtn.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT:
				ItemGuidePopup.show_for_item(self, chosen, get_viewport().get_mouse_position())
				cbtn.accept_event()
		)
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
	_append_backlog(_speaker.text, _full_text, "line")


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
		if _gift_tray_hdr != null:
			_gift_tray_hdr.visible = false
		_gift_grid.columns = 1
		if _gift_page_lbl != null:
			_gift_page_lbl.visible = false
		if _gift_prev_btn != null:
			_gift_prev_btn.visible = false
		if _gift_next_btn != null:
			_gift_next_btn.visible = false
		var empty_lbl := PopuhovoTheme.make_label("★ Угостить · Корзинка пуста — собери ягоды или приготовь блюдо!", 14, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		empty_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		empty_lbl.custom_minimum_size = Vector2(0, 32)
		empty_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		empty_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_gift_grid.add_child(empty_lbl)
		call_deferred("_sync_portrait_anchors")
		return

	if _gift_tray_hdr != null:
		_gift_tray_hdr.visible = true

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
			gbtn.tooltip_text = "%s%s (%d шт.) — подарить\nПКМ — от чего помогает" % ["★ Любимое! " if is_fav else "", iname, cnt]
			var chosen: String = iid
			gbtn.pressed.connect(func() -> void: _on_gift_chosen(chosen))
			gbtn.gui_input.connect(func(ev: InputEvent) -> void:
				if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT:
					ItemGuidePopup.show_for_item(self, chosen, get_viewport().get_mouse_position())
					gbtn.accept_event()
			)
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
	_append_backlog(_speaker.text, _full_text, "line")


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
	_append_backlog(_speaker.text, _full_text, "line")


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
			_on_line_fully_revealed()
		else:
			typing = true
	if _portrait_popushok != null:
		_portrait_popushok.is_talking = typing and _portrait_popushok.visible
	if _portrait_bust != null:
		_portrait_bust.is_talking = typing and _portrait_bust_frame != null and _portrait_bust_frame.visible
	if _portrait_custom_bust != null and _portrait_custom_bust.visible and _portrait_bust_frame != null and _portrait_bust_frame.visible and _custom_bust_idle != null:
		if _custom_bust_blink_timer > 0.0:
			_custom_bust_blink_timer -= delta
		else:
			_custom_bust_blink_cd -= delta
			if _custom_bust_blink_cd <= 0.0:
				_custom_bust_blink_timer = 0.16
				_custom_bust_blink_cd = randf_range(2.4, 4.6)
		var active_ctex: Texture2D = _custom_bust_idle
		if typing:
			_custom_bust_talk_clock += delta
			var talk_on: bool = fmod(_custom_bust_talk_clock * 4.5, 1.0) < 0.52
			active_ctex = _custom_bust_talk if (talk_on and _custom_bust_talk != null) else _custom_bust_idle
		else:
			_custom_bust_talk_clock = 0.0
			if _custom_bust_blink_timer > 0.0 and _custom_bust_blink != null:
				active_ctex = _custom_bust_blink
		if _portrait_custom_bust.texture != active_ctex:
			_portrait_custom_bust.texture = active_ctex


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_LEFT, MOUSE_BUTTON_WHEEL_RIGHT]:
			if _history_panel != null and _history_panel.visible and _is_event_over_control(_history_panel, event):
				PopuhovoTheme.handle_scroll_input(_history_scroll, event, 72.0, false)
			elif mb.pressed and _tray_mode == "gift" and _is_event_over_gift_tray(event):
				if mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_LEFT:
					_step_gift_page(-1)
				else:
					_step_gift_page(1)
			get_viewport().set_input_as_handled()
			return
	elif event is InputEventPanGesture:
		if _history_panel != null and _history_panel.visible and _is_event_over_control(_history_panel, event):
			PopuhovoTheme.handle_scroll_input(_history_scroll, event, 72.0, false)
		elif _tray_mode == "gift" and _is_event_over_gift_tray(event):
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
		if _history_panel != null and _history_panel.visible:
			_close_history_panel()
		else:
			_close()
		return
	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if kev.pressed and not kev.echo:
			var phys: Key = kev.physical_keycode
			var logi: Key = kev.keycode
			if phys == KEY_H or logi == KEY_H:
				get_viewport().set_input_as_handled()
				_toggle_history_panel()
				return
			if _vn_active and _vn_phase == "choosing" and (_history_panel == null or not _history_panel.visible):
				if phys == KEY_1 or logi == KEY_1 or phys == KEY_KP_1:
					get_viewport().set_input_as_handled()
					_on_vn_choice_selected(0)
					return
				if phys == KEY_2 or logi == KEY_2 or phys == KEY_KP_2:
					get_viewport().set_input_as_handled()
					_on_vn_choice_selected(1)
					return
				if phys == KEY_3 or logi == KEY_3 or phys == KEY_KP_3:
					get_viewport().set_input_as_handled()
					_on_vn_choice_selected(2)
					return
			if _personal_active and _personal_phase == "choosing" and (_history_panel == null or not _history_panel.visible):
				if phys == KEY_1 or logi == KEY_1 or phys == KEY_KP_1:
					get_viewport().set_input_as_handled()
					_on_personal_choice_selected(0)
					return
				if phys == KEY_2 or logi == KEY_2 or phys == KEY_KP_2:
					get_viewport().set_input_as_handled()
					_on_personal_choice_selected(1)
					return
				if phys == KEY_3 or logi == KEY_3 or phys == KEY_KP_3:
					get_viewport().set_input_as_handled()
					_on_personal_choice_selected(2)
					return
			if (_vn_active or _personal_active) and (phys in [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6] or logi in [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6]):
				get_viewport().set_input_as_handled()
				return
	if event.is_action_pressed("interact") or event.is_action_pressed("puff") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		if _history_panel != null and _history_panel.visible:
			return
		if _vn_active and _vn_phase == "choosing":
			return
		if _personal_active and _personal_phase == "choosing":
			return
		_advance_or_skip()


func _on_panel_gui_input(event: InputEvent) -> void:
	if not visible or not _personal_active:
		return
	if _history_panel != null and _history_panel.visible:
		return
	if _personal_phase == "choosing":
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			_advance_or_skip()
			_panel.accept_event()


func _advance_or_skip() -> void:
	if _history_panel != null and _history_panel.visible:
		return
	if _personal_active:
		if _personal_phase == "choosing":
			return
		if _body.visible_characters != -1 and _body.visible_characters < _full_text.length():
			_body.visible_characters = -1
			_on_line_fully_revealed()
			return
		if _personal_phase == "intro":
			_enter_personal_choice_phase()
			return
		if _personal_phase == "reply" or _personal_phase == "epilogue":
			_close()
			return
	if _vn_active:
		if _vn_phase == "choosing":
			return
		if _body.visible_characters != -1 and _body.visible_characters < _full_text.length():
			_body.visible_characters = -1
			_on_line_fully_revealed()
			return
		if _vn_phase == "intro":
			if _line_idx >= _vn_lines.size() - 1:
				_enter_vn_choice_phase()
			else:
				_line_idx += 1
				_show_vn_line()
			return
		if _vn_phase == "reply":
			_line_idx += 1
			if _line_idx >= _vn_lines.size():
				_close()
			else:
				_show_vn_line()
			return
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
	# Temporarily disabled in ordinary NPC dialogues so players cannot pull busy NPCs onto walks.
	# Scripted story escorts (e.g., Snezhinka in Chapter 1) do not use this button and remain unaffected.
	_companion_btn.visible = false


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
	ItemGuidePopup.hide_popup(self)
	var closing_id := _current_dialogue_id
	var was_vn: bool = _vn_active or _personal_active
	_current_dialogue_id = ""
	_current_npc_species = ""
	_active_order_id = ""
	_vn_active = false
	_vn_episode_id = ""
	_vn_episode = {}
	_vn_phase = ""
	_vn_lines.clear()
	_vn_backlog.clear()
	_lines = []
	_line_speakers = []
	_line_idx = 0
	_full_text = ""
	_reveal_pos = 0.0
	if _body != null:
		_body.text = ""
		_body.visible_characters = -1
	_pending_vn_episode_id = ""
	_personal_active = false
	_personal_arc_id = ""
	_personal_arc = {}
	_personal_stage_idx = 0
	_personal_stage_def = {}
	_personal_phase = ""
	_pending_personal_arc_id = ""
	_vn_memory_banner_active = false
	if _vn_scrim != null:
		_vn_scrim.visible = false
	if _gift_tray != null:
		_gift_tray.visible = false
	if _vn_choices_panel != null:
		_vn_choices_panel.visible = false
	if _vn_memory_banner != null:
		_vn_memory_banner.visible = false
	if _vn_header_pill != null:
		_vn_header_pill.visible = false
	if _history_panel != null:
		_history_panel.visible = false
	if _vn_story_btn != null:
		_vn_story_btn.visible = false
	if _personal_story_btn != null:
		_personal_story_btn.visible = false
	if _portrait_partner_frame != null:
		_portrait_partner_frame.visible = false
	if _next_btn != null:
		_next_btn.visible = true
		_next_btn.text = "%s [E / Space]" % DataRegistry.loc("DLG_NEXT")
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
	if was_vn:
		PopuhovoTheme.sync_modal_lock(get_parent())
	if closing_id == "intro_wings_ready":
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_INTRO_HINT"))
	elif closing_id == "swamp_master_coffee_request":
		FluffSystem.start_swamp_coffee_quest()
	elif closing_id == "swamp_master_coffee_delivered":
		var was_swamp_talked: bool = FluffSystem.has_arc_flag("arc2_swamp_talked")
		FluffSystem.complete_swamp_coffee_quest()
		if not was_swamp_talked:
			EventBus.toast_message.emit("★ Хозяин Болот подарил Карту долины в Мухвник и открыл новые знакомства!")
	elif closing_id == "gnezdyuh_build_tutorial":
		if not FluffSystem.has_arc_flag("gnezdyuh_build_tutorial_done"):
			FluffSystem.set_arc_flag("gnezdyuh_build_tutorial_done")
			EventBus.onboarding_progression_changed.emit()
			AudioSystem.play_celebrate_chord()
			EventBus.toast_message.emit("★ Гнездюх обучил тебя обустраивать гнёздышко! Нажми [B], чтобы украсить комнату и дворик!")
	elif closing_id == "witness_suetun_barrier":
		if FluffSystem.record_barrier_witness("witness_suetun_done", "clue_copper_feather", 2):
			AudioSystem.play_story_chime()
			EventBus.toast_message.emit("★ Улика 1/5: Проволочка и чёрное перо добавлены в Мухвник! (+2% Короны)")
	elif closing_id == "swamp_master_suetun_clue":
		FluffSystem.mark_arc_flag("swamp_suetun_clue_shown")
	elif closing_id == "veseluh_wind_rings_intro":
		FluffSystem.mark_arc_flag("wind_rings_explained")
	elif closing_id == "witness_rain_barrier":
		FluffSystem.mark_arc_flag("arc2_mint_talked")
		if FluffSystem.record_barrier_witness("witness_rain_done", "clue_scratched_crystal", 2):
			AudioSystem.play_story_chime()
			EventBus.toast_message.emit("★ Улика 2/5: Поцарапанный осколок кристалла в Мухвнике! (+2% Короны)")
	elif closing_id == "witness_bramble_barrier":
		FluffSystem.mark_arc_flag("arc3_trepuh_talked")
		if FluffSystem.record_barrier_witness("witness_bramble_done", "clue_gloom_needle", 3):
			AudioSystem.play_story_chime()
			EventBus.toast_message.emit("★ Улика 3/5: Игла-осушитель и семя Хмари в Мухвнике! Покажи семя Лечебному попуху! (+3% Короны)")
	elif closing_id == "healer_inspect_gloom_seed":
		if not FluffSystem.has_arc_flag("healer_seed_checked"):
			FluffSystem.mark_arc_flag("healer_seed_checked")
			FluffSystem.award_crown_milestone("barrier_healer_seed", 2)
			AudioSystem.play_story_chime()
			EventBus.toast_message.emit("★ Лечебный попух разгадал природу семян Хмари! (+2% Короны)")
	elif closing_id == "witness_marsh_barrier":
		FluffSystem.mark_arc_flag("arc4_keeper_talked")
		if FluffSystem.record_barrier_witness("witness_marsh_done", "clue_barrier_blueprint", 3):
			AudioSystem.play_story_chime()
			EventBus.toast_message.emit("★ Улика 4/5: Обрывок чертежа Барьера! Покажи его Хозяину Болот! (+3% Короны)")
	elif closing_id == "swamp_master_cornelius_truth":
		if not FluffSystem.has_arc_flag("swamp_cornelius_revealed"):
			FluffSystem.mark_arc_flag("swamp_cornelius_revealed")
			FluffSystem.award_crown_milestone("barrier_cornelius_truth", 3)
			AudioSystem.play_story_chime()
			EventBus.toast_message.emit("★ Тайна Мастера Корнелия раскрыта! Проверь северный Барьер на Снежных пиках! (+3% Короны)")
	elif closing_id == "witness_aurora_barrier":
		FluffSystem.mark_arc_flag("arc5_elder_talked")
		if FluffSystem.record_barrier_witness("witness_aurora_done", "clue_raven_ring", 3):
			AudioSystem.play_story_chime()
			EventBus.toast_message.emit("★ Улика 5/5: Медное колечко ворона! Отнеси все улики Дракону Ларну! (+3% Короны)")
	elif closing_id == "larn_cornelius_deduction":
		if not FluffSystem.has_arc_flag("larn_cornelius_deduced"):
			FluffSystem.mark_arc_flag("larn_cornelius_deduced")
			FluffSystem.award_crown_milestone("barrier_larn_deduction", 2)
			AudioSystem.play_story_chime()
			EventBus.toast_message.emit("★ Мастер Корнелий у Западного Барьера! Скорее лети в Попухово к Западному камню!")
	elif closing_id == "barrier_finale_cornelius":
		if not FluffSystem.has_arc_flag("barrier_finale_done"):
			FluffSystem.mark_arc_flag("barrier_finale_done")
			FluffSystem.award_crown_milestone("barrier_finale_warm_dome", 8)
			AudioSystem.play_coronation_fanfare()
			EventBus.toast_message.emit("★ «Напев Тёплого Купола»! Барьер затянулся, ворон улетел вольным, а Корнелий навсегда забыл дорогу в Попухово! (+8% Короны)")
	elif closing_id == "crystal_shore_mint" or closing_id == "crystal_shore_rain":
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


# ── Visual Novel Story Mode, Branching Choices & Conversation Backlog ──

func _resolve_vn_species_id(dialogue_id: String, npc_ref: Node) -> String:
	if dialogue_id in [
		"trepuh_dirty",
		"trepuh_follow_to_bath",
		"snezhinka_rescued",
		"snezhinka_escort_chat",
		"snezhinka_arrived_gnezdyuh",
		"snezhinka_wait_swamp_master",
		"swamp_master_coffee_request",
		"swamp_master_coffee_waiting",
		"swamp_master_coffee_delivered",
		"swamp_master_suetun_clue",
		"veseluh_wind_rings_intro",
		"gnezdyuh_coffee_hint",
		"gnezdyuh_build_tutorial",
		"intro_wings_ready",
		"story_tummy_rumble",
		"story_heard_squeak",
		"witness_suetun_barrier",
		"witness_rain_barrier",
		"witness_bramble_barrier",
		"healer_inspect_gloom_seed",
		"witness_marsh_barrier",
		"swamp_master_cornelius_truth",
		"witness_aurora_barrier",
		"larn_cornelius_deduction",
		"barrier_finale_cornelius",
	]:
		return ""
	if not _current_npc_species.is_empty():
		return _normalize_vn_species(_current_npc_species)
	if npc_ref != null and is_instance_valid(npc_ref):
		var sp_v: Variant = npc_ref.get("species_id")
		if sp_v != null and not str(sp_v).is_empty():
			return _normalize_vn_species(str(sp_v))
	if dialogue_id.begins_with("dungeon_elder_mole"):
		return "elder_mole"
	if dialogue_id.begins_with("agent_puhpuher"):
		return "agent_puhpuher"
	if POPUSHOK_PORTRAIT_MAP.has(dialogue_id):
		var mapped: String = str(POPUSHOK_PORTRAIT_MAP[dialogue_id])
		if mapped != "player_baby":
			return _normalize_vn_species(mapped)
	return ""


func _normalize_vn_species(sp_id: String) -> String:
	if sp_id.begins_with("swamp_master"):
		return "swamp_master"
	if sp_id.begins_with("larn"):
		return "larn"
	if sp_id.begins_with("otsi"):
		return "otsi"
	if sp_id == "dungeon_elder_mole":
		return "elder_mole"
	return sp_id


func _refresh_vn_story_button(dialogue_id: String, npc_ref: Node) -> void:
	if _vn_story_btn == null:
		return
	var vn_sp: String = _resolve_vn_species_id(dialogue_id, npc_ref)
	if vn_sp.is_empty():
		_pending_vn_episode_id = ""
		_vn_story_btn.visible = false
		return
	var avail_ep: Dictionary = FluffSystem.get_available_vn_episode_for_npc(vn_sp)
	var any_ep: Dictionary = FluffSystem.get_any_unlocked_vn_episode_for_npc(vn_sp)
	var n_sb: StyleBoxTexture = _vn_story_btn.get_theme_stylebox("normal") as StyleBoxTexture
	var h_sb: StyleBoxTexture = _vn_story_btn.get_theme_stylebox("hover") as StyleBoxTexture
	var p_sb: StyleBoxTexture = _vn_story_btn.get_theme_stylebox("pressed") as StyleBoxTexture
	if not avail_ep.is_empty():
		_pending_vn_episode_id = str(avail_ep.get("id", ""))
		_vn_story_btn.text = "★ Сюжетная беседа"
		_vn_story_btn.tooltip_text = "%s — твой выбор повлияет на сюжет!" % str(avail_ep.get("title", ""))
		_vn_story_btn.add_theme_color_override("font_color", Color(0.24, 0.10, 0.01, 1.0))
		_vn_story_btn.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.78, 0.75))
		_vn_story_btn.add_theme_constant_override("outline_size", 1)
		if n_sb != null:
			n_sb.modulate_color = Color(1.08, 0.94, 0.56, 1.0)
		if h_sb != null:
			h_sb.modulate_color = Color(1.14, 1.00, 0.66, 1.0)
		if p_sb != null:
			p_sb.modulate_color = Color(0.98, 0.84, 0.46, 1.0)
		_vn_story_btn.visible = true
	elif not any_ep.is_empty():
		_pending_vn_episode_id = str(any_ep.get("id", ""))
		_vn_story_btn.text = "▶ Беседа по душам"
		_vn_story_btn.tooltip_text = "Переиграть сюжетную беседу: %s" % str(any_ep.get("title", ""))
		_vn_story_btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
		_vn_story_btn.add_theme_constant_override("outline_size", 0)
		if n_sb != null:
			n_sb.modulate_color = Color(1.0, 0.98, 0.92, 1.0)
		if h_sb != null:
			h_sb.modulate_color = Color(1.04, 1.01, 0.95, 1.0)
		if p_sb != null:
			p_sb.modulate_color = Color(0.94, 0.91, 0.85, 1.0)
		_vn_story_btn.visible = true
	else:
		_pending_vn_episode_id = ""
		_vn_story_btn.visible = false


func _on_vn_story_btn_pressed() -> void:
	if _pending_vn_episode_id.is_empty():
		return
	AudioSystem.play_ui_click()
	var ep_id: String = _pending_vn_episode_id
	var npc: Node = _npc_ref
	_start_vn_episode(ep_id, npc)


func _on_vn_episode_requested(episode_id: String, npc_ref: Node) -> void:
	if npc_ref != null and npc_ref.get("species_id") != null and not str(npc_ref.get("species_id")).is_empty():
		FluffSystem.mark_villager_met(str(npc_ref.get("species_id")), false)
	_start_vn_episode(episode_id, npc_ref)


func _start_vn_episode(episode_id: String, npc_ref: Node) -> void:
	var ep: Dictionary = DataRegistry.get_vn_episode(episode_id)
	if ep.is_empty():
		return
	var intro_lines: Array[Dictionary] = FluffSystem.build_vn_intro_lines(episode_id)
	if intro_lines.is_empty():
		return

	_current_dialogue_id = ""
	_current_npc_species = ""
	_active_order_id = ""
	_action_id = ""
	_pending_vn_episode_id = ""
	_personal_active = false
	_personal_arc_id = ""
	_personal_arc = {}
	_personal_stage_idx = 0
	_personal_stage_def = {}
	_personal_phase = ""
	_pending_personal_arc_id = ""
	_lines = []
	_line_speakers = []
	_gift_owned_cache.clear()
	_gift_page = 0
	_gift_pan_accum = 0.0
	_gift_scroll_cd = 0.0

	if _gift_tray != null:
		_gift_tray.visible = false
	if _order_btn != null:
		_order_btn.visible = false
	if _gift_btn != null:
		_gift_btn.visible = false
	if _vn_story_btn != null:
		_vn_story_btn.visible = false
	if _personal_story_btn != null:
		_personal_story_btn.visible = false
	if _portrait_partner_frame != null:
		_portrait_partner_frame.visible = false
	if _care_btn != null:
		_care_btn.visible = false
	if _companion_btn != null:
		_companion_btn.visible = false
	if _action_btn != null:
		_action_btn.visible = false
	if _hearts_lbl != null:
		_hearts_lbl.visible = false
	if _vn_scrim != null:
		_vn_scrim.visible = false
	if _vn_choices_panel != null:
		_vn_choices_panel.visible = false
	if _vn_memory_banner != null:
		_vn_memory_banner.visible = false
	if _history_panel != null:
		_history_panel.visible = false

	_vn_active = true
	_vn_episode_id = episode_id
	_vn_episode = ep
	_vn_phase = "intro"
	_vn_lines = intro_lines
	_vn_backlog.clear()
	_vn_memory_banner_active = false
	_line_idx = 0
	_npc_ref = npc_ref

	if _next_btn != null:
		_next_btn.visible = true
		_next_btn.text = "%s [E / Space]" % DataRegistry.loc("DLG_NEXT")

	EventBus.ui_modal_changed.emit(true)
	call_deferred("_ensure_vn_modal_lock")
	_show_vn_line()
	visible = true


func _ensure_vn_modal_lock() -> void:
	if _vn_active and visible:
		EventBus.ui_modal_changed.emit(true)


func _show_vn_line() -> void:
	if _line_idx < 0 or _line_idx >= _vn_lines.size():
		return
	var ld: Dictionary = _vn_lines[_line_idx]
	var ep_title: String = str(_vn_episode.get("title", ""))
	var sp_name: String = str(ld.get("speaker", _vn_episode.get("speaker_name", "")))
	var port_id: String = str(ld.get("portrait", _vn_episode.get("portrait", "player_baby")))
	var line_text: String = str(ld.get("text", ""))
	var is_cb: bool = bool(ld.get("is_callback", false))

	_speaker.text = sp_name
	_set_speaker_portrait(port_id)

	if _vn_header_pill != null and _vn_header_lbl != null:
		_vn_header_pill.visible = true
		if is_cb:
			_vn_header_pill.add_theme_stylebox_override("panel", _vn_header_style_callback)
			_vn_header_lbl.text = "★ Память прошлого выбора"
			_vn_header_lbl.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0, 1.0))
		else:
			_vn_header_pill.add_theme_stylebox_override("panel", _vn_header_style_normal)
			_vn_header_lbl.text = "★ Новелла · %s" % ep_title
			_vn_header_lbl.add_theme_color_override("font_color", PopuhovoTheme.GOLD_ACCENT)

	if _next_btn != null:
		_next_btn.visible = true
		if _vn_phase == "reply" and _line_idx >= _vn_lines.size() - 1:
			_next_btn.text = "Завершить [E / Space]"
		else:
			_next_btn.text = "%s [E / Space]" % DataRegistry.loc("DLG_NEXT")

	_full_text = line_text
	_reveal_pos = 0.0
	_body.text = _full_text
	if _full_text.is_empty():
		_body.visible_characters = -1
		_on_line_fully_revealed()
	else:
		_body.visible_characters = 0

	_append_backlog(sp_name, line_text, "callback" if is_cb else "line")
	call_deferred("_sync_portrait_anchors")


func _on_line_fully_revealed() -> void:
	if _personal_active and _personal_phase == "intro":
		_enter_personal_choice_phase()
		return
	if _vn_active and _vn_phase == "intro" and _line_idx >= _vn_lines.size() - 1:
		_enter_vn_choice_phase()


func _enter_vn_choice_phase() -> void:
	if not _vn_active or _vn_phase == "choosing":
		return
	_vn_phase = "choosing"
	if _next_btn != null:
		_next_btn.visible = false
	_populate_vn_choices()
	if _vn_choices_panel != null and (_history_panel == null or not _history_panel.visible):
		if _vn_scrim != null:
			_vn_scrim.visible = true
			_vn_scrim.modulate.a = 0.0
			var sc_tw: Tween = create_tween()
			sc_tw.tween_property(_vn_scrim, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_vn_choices_panel.visible = true
		_vn_choices_panel.modulate.a = 0.0
		var tw: Tween = create_tween()
		tw.tween_property(_vn_choices_panel, "modulate:a", 1.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	call_deferred("_sync_portrait_anchors")


func _populate_vn_choices() -> void:
	if _vn_choices_list == null:
		return
	for ch_node in _vn_choices_list.get_children():
		_vn_choices_list.remove_child(ch_node)
		ch_node.queue_free()

	if _vn_prompt_lbl != null:
		_vn_prompt_lbl.text = str(_vn_episode.get("prompt", "Твой выбор:"))
	if _vn_key_hint_lbl != null:
		_vn_key_hint_lbl.text = "1 · 2 · 3"

	var prev_choice_id: String = FluffSystem.get_vn_choice(_vn_episode_id)
	var choices_raw: Variant = _vn_episode.get("choices", [])
	if typeof(choices_raw) != TYPE_ARRAY:
		return
	var choices_arr: Array = choices_raw as Array
	for idx in range(choices_arr.size()):
		var c_v: Variant = choices_arr[idx]
		if typeof(c_v) != TYPE_DICTIONARY:
			continue
		var ch_dict: Dictionary = c_v as Dictionary
		var card_btn: Button = _make_vn_choice_card(idx, ch_dict, prev_choice_id)
		var captured_idx: int = idx
		card_btn.pressed.connect(func() -> void: _on_vn_choice_selected(captured_idx))
		_vn_choices_list.add_child(card_btn)
	call_deferred("_sync_portrait_anchors")


func _make_vn_choice_card(idx: int, ch: Dictionary, prev_choice_id: String) -> Button:
	var cid: String = str(ch.get("id", ""))
	var label_txt: String = str(ch.get("label", ""))
	var hint_txt: String = str(ch.get("hint", ""))
	var trait_id: String = str(ch.get("trait", "care"))
	var trait_def: Dictionary = DataRegistry.get_vn_trait(trait_id)
	var trait_name: String = str(trait_def.get("name", trait_id))
	var is_prev: bool = (not prev_choice_id.is_empty()) and (prev_choice_id == cid)

	var clean_hint: String = hint_txt
	if not trait_name.is_empty():
		clean_hint = clean_hint.replace("+1 %s · " % trait_name, "").replace("+1 %s" % trait_name, "").strip_edges()

	var scroll_tex: Texture2D = TEX_VN_CHOICE_HEARTH
	var ink_col := Color("#7b4316")
	var hover_tint := Color(1.07, 1.02, 0.94, 1.0)

	var btn := Button.new()
	btn.text = ""
	btn.custom_minimum_size = Vector2(0, 60)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	if not clean_hint.is_empty():
		btn.tooltip_text = clean_hint

	var norm_tint := Color(1.04, 0.99, 0.88, 1.0) if is_prev else Color.WHITE
	var norm_sb: StyleBoxTexture = _make_vn_choice_scroll_style(scroll_tex, norm_tint)
	var hov_sb: StyleBoxTexture = _make_vn_choice_scroll_style(scroll_tex, hover_tint)
	var prs_sb: StyleBoxTexture = _make_vn_choice_scroll_style(scroll_tex, Color(0.93, 0.88, 0.78, 1.0))
	btn.add_theme_stylebox_override("normal", norm_sb)
	btn.add_theme_stylebox_override("hover", hov_sb)
	btn.add_theme_stylebox_override("pressed", prs_sb)
	btn.add_theme_stylebox_override("disabled", prs_sb)

	var mc := MarginContainer.new()
	mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mc.add_theme_constant_override("margin_left", 52)
	mc.add_theme_constant_override("margin_right", 48)
	mc.add_theme_constant_override("margin_top", 8)
	mc.add_theme_constant_override("margin_bottom", 9)
	btn.add_child(mc)

	var hbox := HBoxContainer.new()
	hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_theme_constant_override("separation", 10)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mc.add_child(hbox)

	# Authentic 16-bit crimson wax seal numbered 1 / 2 / 3
	var seal_wrap := Control.new()
	seal_wrap.custom_minimum_size = Vector2(28, 28)
	seal_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	seal_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(seal_wrap)

	var seal_tex := TextureRect.new()
	seal_tex.texture = TEX_WAX_SEAL
	seal_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	seal_tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	seal_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	seal_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	seal_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	seal_wrap.add_child(seal_tex)

	var kc_lbl := PopuhovoTheme.make_label(str(idx + 1), 13, Color("#fff6de"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	kc_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	kc_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	kc_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	kc_lbl.add_theme_color_override("font_outline_color", Color(0.28, 0.05, 0.04, 0.95))
	kc_lbl.add_theme_constant_override("outline_size", 2)
	kc_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	seal_wrap.add_child(kc_lbl)

	# Natural situational dialogue choice text (no artificial mood/tone framing)
	var txt_col := VBoxContainer.new()
	txt_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	txt_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	txt_col.add_theme_constant_override("separation", 1)
	txt_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(txt_col)

	var text_lbl := PopuhovoTheme.make_label(label_txt, 15, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	text_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_lbl.add_theme_constant_override("line_spacing", 1)
	text_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	txt_col.add_child(text_lbl)

	var sub_parts: Array[String] = []
	if is_prev:
		sub_parts.append("✓ Твой прошлый выбор")
	if not clean_hint.is_empty():
		sub_parts.append(clean_hint)
	var sub_txt: String = " · ".join(sub_parts)
	if not sub_txt.is_empty():
		var sub_lbl := PopuhovoTheme.make_label(sub_txt, 12, ink_col, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		sub_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		sub_lbl.clip_text = true
		sub_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		txt_col.add_child(sub_lbl)

	# Subtle storybook flourish arrow on the right (brightens on hover!)
	var arrow_lbl := PopuhovoTheme.make_label("✓" if is_prev else "❯", 16, ink_col, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	arrow_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	arrow_lbl.custom_minimum_size = Vector2(22, 0)
	arrow_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	arrow_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(arrow_lbl)

	btn.mouse_entered.connect(func() -> void:
		arrow_lbl.text = "✦" if is_prev else "✦❯"
		text_lbl.add_theme_color_override("font_color", Color(0.14, 0.05, 0.01, 1.0))
	)
	btn.mouse_exited.connect(func() -> void:
		arrow_lbl.text = "✓" if is_prev else "❯"
		text_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	)

	return btn


func _on_vn_choice_selected(choice_idx: int) -> void:
	if not _vn_active or _vn_phase != "choosing":
		return
	var choices_raw: Variant = _vn_episode.get("choices", [])
	if typeof(choices_raw) != TYPE_ARRAY:
		return
	var choices_arr: Array = choices_raw as Array
	if choice_idx < 0 or choice_idx >= choices_arr.size():
		return
	var c_v: Variant = choices_arr[choice_idx]
	if typeof(c_v) != TYPE_DICTIONARY:
		return
	var ch: Dictionary = c_v as Dictionary
	var choice_id: String = str(ch.get("id", ""))
	var choice_label: String = str(ch.get("label", ""))
	if choice_id.is_empty():
		return

	var res: Dictionary = FluffSystem.apply_vn_choice(_vn_episode_id, choice_id)
	if not bool(res.get("ok", false)):
		return

	AudioSystem.play_celebrate_chord()
	_trigger_active_portrait_react(0.85)

	if _vn_choices_panel != null:
		_vn_choices_panel.visible = false
	if _vn_scrim != null:
		_vn_scrim.visible = false

	_append_backlog("Твой выбор", choice_label, "choice")
	_show_vn_memory_banner(res)

	var reply_raw: Variant = res.get("reply_lines", [])
	var reply_lines: Array[Dictionary] = []
	if typeof(reply_raw) == TYPE_ARRAY:
		for rl_v in (reply_raw as Array):
			if typeof(rl_v) == TYPE_DICTIONARY:
				reply_lines.append(rl_v as Dictionary)

	_vn_phase = "reply"
	_vn_lines = reply_lines
	_line_idx = 0
	if _next_btn != null:
		_next_btn.visible = true

	if _vn_lines.is_empty():
		_close()
	else:
		_show_vn_line()


func _show_vn_memory_banner(res: Dictionary) -> void:
	if _vn_memory_banner == null or _vn_memory_lbl == null:
		return
	var icon_path: String = VN_HISTORY_ICON_PATH
	var memory_note: String = str(res.get("memory_note", ""))
	var reward_summary: String = str(res.get("reward_summary", ""))
	var ending_id: String = str(res.get("ending_id", ""))

	var banner_text: String = ""
	if not ending_id.is_empty():
		var end_def: Dictionary = DataRegistry.get_vn_ending(ending_id)
		var end_title: String = str(end_def.get("title", ""))
		var end_icon: String = str(end_def.get("icon", ""))
		if not end_icon.is_empty():
			icon_path = end_icon
		banner_text = "★ Открыт финал: %s!" % end_title
		if not reward_summary.is_empty():
			banner_text += " · %s" % reward_summary
	else:
		var parts: Array[String] = []
		if not memory_note.is_empty():
			parts.append("★ %s" % memory_note)
		if not reward_summary.is_empty():
			parts.append(reward_summary)
		banner_text = " · ".join(parts)

	if _vn_memory_icon != null:
		if not icon_path.is_empty() and ResourceLoader.exists(icon_path):
			_vn_memory_icon.texture = load(icon_path) as Texture2D
			_vn_memory_icon.visible = true
		else:
			_vn_memory_icon.visible = false

	_vn_memory_lbl.text = banner_text
	_vn_memory_banner_active = true
	if _history_panel == null or not _history_panel.visible:
		_vn_memory_banner.visible = true
		_vn_memory_banner.modulate.a = 0.0
		var tw: Tween = create_tween()
		tw.tween_property(_vn_memory_banner, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_append_backlog("Память выбора", banner_text, "memory")
	call_deferred("_sync_portrait_anchors")


func _trigger_active_portrait_react(duration: float = 0.85) -> void:
	if _portrait_popushok != null and _portrait_popushok.visible:
		_portrait_popushok.trigger_react(duration)
	if _portrait_bust != null and _portrait_bust_frame != null and _portrait_bust_frame.visible and _portrait_bust.visible:
		_portrait_bust.trigger_react(duration)
	if _portrait_custom_bust != null and _portrait_custom_bust.visible and _portrait_bust_frame != null and _portrait_bust_frame.visible:
		var base_y: float = _portrait_custom_bust.position.y
		var tw: Tween = create_tween()
		tw.tween_property(_portrait_custom_bust, "position:y", base_y - 5.0, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(_portrait_custom_bust, "position:y", base_y, 0.20).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	if _npc_ref != null and is_instance_valid(_npc_ref):
		var vis_v: Variant = _npc_ref.get("visual")
		if vis_v != null and vis_v is Object and (vis_v as Object).has_method("play_action"):
			(vis_v as Object).call("play_action", "sing", 1.2)


func _append_backlog(speaker: String, text: String, kind: String = "line") -> void:
	var clean_text: String = text.strip_edges()
	if clean_text.is_empty():
		return
	if not _vn_backlog.is_empty():
		var last: Dictionary = _vn_backlog[_vn_backlog.size() - 1]
		if str(last.get("speaker", "")) == speaker and str(last.get("text", "")) == clean_text and str(last.get("kind", "")) == kind:
			return
	_vn_backlog.append({
		"speaker": speaker,
		"text": clean_text,
		"kind": kind,
	})
	if _history_panel != null and _history_panel.visible:
		_rebuild_history_list()


func _toggle_history_panel() -> void:
	if _history_panel == null:
		return
	AudioSystem.play_ui_click()
	if _history_panel.visible:
		_close_history_panel()
		return
	if _gift_tray != null:
		_gift_tray.visible = false
	if _vn_choices_panel != null:
		_vn_choices_panel.visible = false
	if _vn_memory_banner != null:
		_vn_memory_banner.visible = false
	_rebuild_history_list()
	if _vn_scrim != null:
		_vn_scrim.visible = true
		_vn_scrim.modulate.a = 1.0
	_history_panel.visible = true
	call_deferred("_sync_portrait_anchors")
	call_deferred("_scroll_history_to_bottom")


func _close_history_panel() -> void:
	if _history_panel == null or not _history_panel.visible:
		return
	_history_panel.visible = false
	var show_choices: bool = ((_vn_active and _vn_phase == "choosing") or (_personal_active and _personal_phase == "choosing")) and _vn_choices_panel != null
	if show_choices:
		_vn_choices_panel.visible = true
		_vn_choices_panel.modulate.a = 1.0
	if _vn_scrim != null:
		_vn_scrim.visible = show_choices
	if (_vn_active or _personal_active) and _vn_memory_banner_active and _vn_memory_banner != null:
		_vn_memory_banner.visible = true
		_vn_memory_banner.modulate.a = 1.0
	call_deferred("_sync_portrait_anchors")


func _rebuild_history_list() -> void:
	if _history_list == null:
		return
	for ch in _history_list.get_children():
		_history_list.remove_child(ch)
		ch.queue_free()

	if _history_count_lbl != null:
		_history_count_lbl.text = "(%d)" % _vn_backlog.size() if not _vn_backlog.is_empty() else ""

	if _vn_backlog.is_empty():
		var empty_lbl := PopuhovoTheme.make_label("Пока нет записанных реплик.", 14, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER)
		empty_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_history_list.add_child(empty_lbl)
		return

	for entry: Dictionary in _vn_backlog:
		var kind: String = str(entry.get("kind", "line"))
		var sp: String = str(entry.get("speaker", ""))
		var txt: String = str(entry.get("text", ""))

		var row_card := PanelContainer.new()
		row_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row_card.mouse_filter = Control.MOUSE_FILTER_PASS
		if kind == "memory":
			row_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			row_card.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(14, 11))
		else:
			var rsb := StyleBoxFlat.new()
			rsb.set_corner_radius_all(6)
			rsb.border_width_left = 4
			rsb.border_width_top = 1
			rsb.border_width_right = 1
			rsb.border_width_bottom = 1
			rsb.content_margin_left = 12
			rsb.content_margin_right = 12
			rsb.content_margin_top = 7
			rsb.content_margin_bottom = 7
			if kind == "choice":
				rsb.bg_color = Color(0.985, 0.935, 0.785, 0.96)
				rsb.border_color = Color(0.76, 0.48, 0.14, 0.95)
			elif kind == "callback":
				rsb.bg_color = Color(0.91, 0.94, 0.99, 0.96)
				rsb.border_color = Color(0.28, 0.48, 0.80, 0.92)
			else:
				rsb.bg_color = Color(0.955, 0.910, 0.805, 0.92)
				rsb.border_color = Color(0.66, 0.50, 0.32, 0.78)
			row_card.add_theme_stylebox_override("panel", rsb)
		_history_list.add_child(row_card)

		var rv := VBoxContainer.new()
		rv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rv.add_theme_constant_override("separation", 2)
		rv.mouse_filter = Control.MOUSE_FILTER_PASS
		row_card.add_child(rv)

		var hdr_text: String = sp
		var hdr_col: Color = Color(0.42, 0.22, 0.08, 1.0)
		if kind == "choice":
			hdr_text = "✦ Твой выбор"
			hdr_col = Color(0.56, 0.28, 0.02, 1.0)
		elif kind == "callback":
			hdr_text = "★ Память · %s" % sp
			hdr_col = Color(0.18, 0.34, 0.62, 1.0)
		elif kind == "memory":
			hdr_text = "★ Память выбора"
			hdr_col = PopuhovoTheme.GOLD_ACCENT

		if not hdr_text.is_empty():
			var sp_lbl := PopuhovoTheme.make_label(hdr_text, 12, hdr_col, HORIZONTAL_ALIGNMENT_LEFT, false, true)
			sp_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			sp_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			rv.add_child(sp_lbl)

		var body_col: Color = PopuhovoTheme.CREAM_LIGHT if kind == "memory" else PopuhovoTheme.INK_DARK
		var txt_lbl := PopuhovoTheme.make_label(txt, 14, body_col, HORIZONTAL_ALIGNMENT_LEFT, false, kind == "choice")
		txt_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		txt_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		txt_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		txt_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rv.add_child(txt_lbl)

	PopuhovoTheme.set_scroll_children_pass(_history_list)


func _scroll_history_to_bottom() -> void:
	if _history_scroll == null:
		return
	var vbar: VScrollBar = _history_scroll.get_v_scroll_bar()
	if vbar != null:
		_history_scroll.scroll_vertical = int(vbar.max_value)


func _is_event_over_control(ctrl: Control, event: InputEvent) -> bool:
	if ctrl == null or not ctrl.visible or not ctrl.is_visible_in_tree():
		return false
	var local_rect := Rect2(Vector2.ZERO, ctrl.size)
	if event is InputEventMouse:
		var m_ev: InputEventMouse = event as InputEventMouse
		var local_pos: Vector2 = ctrl.get_global_transform_with_canvas().affine_inverse() * m_ev.position
		return local_rect.has_point(local_pos)
	if event is InputEventPanGesture:
		if local_rect.has_point(ctrl.get_local_mouse_position()):
			return true
		var p_ev: InputEventPanGesture = event as InputEventPanGesture
		var local_p: Vector2 = ctrl.get_global_transform_with_canvas().affine_inverse() * p_ev.position
		return local_rect.has_point(local_p)
	return false


# ── Personal Resident Story Arcs (Illustrated Branching VN Player & Discovery Hints) ──

func _roman_chapter(num: int) -> String:
	match num:
		1:
			return "I"
		2:
			return "II"
		3:
			return "III"
		_:
			return str(num)


func _canonical_personal_species(sp_id: String) -> String:
	var norm: String = _normalize_vn_species(sp_id)
	if norm == "healer_popuh":
		return "healer_trepuh"
	if norm == "snezhik_nostar":
		return "snezhik"
	return norm


func _find_incomplete_personal_arc_for_species(sp_id: String) -> Dictionary:
	var canon_sp: String = _canonical_personal_species(sp_id)
	if canon_sp.is_empty():
		return {}
	for arc: Dictionary in FluffSystem.PERSONAL_STORY_ARCS:
		var aid: String = str(arc.get("id", ""))
		if aid.is_empty() or FluffSystem.get_personal_story_stage(aid) >= 3 or not FluffSystem.is_personal_story_unlocked(aid):
			continue
		var speakers_v: Variant = arc.get("speakers", [])
		if typeof(speakers_v) != TYPE_ARRAY:
			continue
		for s_v in (speakers_v as Array):
			if _canonical_personal_species(str(s_v)) == canon_sp:
				return arc
	return {}


func _refresh_personal_story_button(dialogue_id: String, npc_ref: Node) -> void:
	if _personal_story_btn == null:
		return
	var vn_sp: String = _resolve_vn_species_id(dialogue_id, npc_ref)
	if vn_sp.is_empty():
		_pending_personal_arc_id = ""
		_personal_story_btn.visible = false
		return
	var arc: Dictionary = _find_incomplete_personal_arc_for_species(vn_sp)
	if arc.is_empty():
		_pending_personal_arc_id = ""
		_personal_story_btn.visible = false
		return
	var arc_id: String = str(arc.get("id", ""))
	var stage_idx: int = FluffSystem.get_personal_story_stage(arc_id)
	var roman: String = _roman_chapter(stage_idx + 1)
	_pending_personal_arc_id = arc_id
	_personal_story_btn.text = "★ Личная история: Глава %s" % roman
	_personal_story_btn.tooltip_text = "%s — продолжить (Глава %s из III)" % [str(arc.get("title", "")), roman]
	_personal_story_btn.add_theme_color_override("font_color", Color(0.24, 0.10, 0.01, 1.0))
	_personal_story_btn.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.78, 0.78))
	_personal_story_btn.add_theme_constant_override("outline_size", 1)
	var n_sb: StyleBoxTexture = _personal_story_btn.get_theme_stylebox("normal") as StyleBoxTexture
	var h_sb: StyleBoxTexture = _personal_story_btn.get_theme_stylebox("hover") as StyleBoxTexture
	var p_sb: StyleBoxTexture = _personal_story_btn.get_theme_stylebox("pressed") as StyleBoxTexture
	if n_sb != null:
		n_sb.modulate_color = Color(1.08, 0.94, 0.54, 1.0)
	if h_sb != null:
		h_sb.modulate_color = Color(1.14, 1.00, 0.64, 1.0)
	if p_sb != null:
		p_sb.modulate_color = Color(0.98, 0.84, 0.44, 1.0)
	_personal_story_btn.visible = true


func _on_personal_story_btn_pressed() -> void:
	if _pending_personal_arc_id.is_empty():
		return
	AudioSystem.play_ui_click()
	var arc_id: String = _pending_personal_arc_id
	var keep_npc: Node = _npc_ref
	start_personal_story_episode(arc_id)
	_npc_ref = keep_npc


func _on_personal_story_requested(arc_id: String) -> void:
	start_personal_story_episode(arc_id)


func _species_id_from_portrait_path(tex_path: String) -> String:
	if tex_path.is_empty():
		return ""
	var fname: String = tex_path.get_file()
	for sp_k in PopuhovoTheme.PORTRAIT_MAP.keys():
		if str(PopuhovoTheme.PORTRAIT_MAP[sp_k]) == fname:
			return str(sp_k)
	return ""


func _apply_personal_story_portraits(arc_def: Dictionary, speaker_name: String) -> String:
	var primary_path: String = str(arc_def.get("portrait", ""))
	var secondary_path: String = str(arc_def.get("secondary_portrait", ""))
	var sp_lower: String = speaker_name.to_lower()
	# Focus the secondary partner as primary portrait when that partner speaks solo
	if not secondary_path.is_empty():
		var swap_to_secondary: bool = (
			(sp_lower == "оци")
			or (sp_lower.find("черничн") >= 0 and sp_lower.find("клубнич") < 0)
			or (sp_lower.find("огонёч") >= 0 and sp_lower.find("лечебн") < 0)
		)
		if swap_to_secondary:
			var tmp_p: String = primary_path
			primary_path = secondary_path
			secondary_path = tmp_p

	var resolved_sp: String = _species_id_from_portrait_path(primary_path)
	if not resolved_sp.is_empty():
		_set_speaker_portrait(resolved_sp)
	elif not primary_path.is_empty() and ResourceLoader.exists(primary_path):
		_show_custom_bust_portrait(primary_path)
	else:
		_set_speaker_portrait("player_baby")

	if _portrait_partner_frame != null and _portrait_partner_tex != null:
		if not secondary_path.is_empty() and ResourceLoader.exists(secondary_path):
			_portrait_partner_tex.texture = load(secondary_path) as Texture2D
			_portrait_partner_frame.visible = true
		else:
			_portrait_partner_tex.texture = null
			_portrait_partner_frame.visible = false

	return resolved_sp if not resolved_sp.is_empty() else "player_baby"


func _ensure_personal_modal_lock() -> void:
	if _personal_active and visible:
		EventBus.ui_modal_changed.emit(true)


func start_personal_story_episode(arc_id: String) -> void:
	var arc_def: Dictionary = FluffSystem.get_personal_story_arc_def(arc_id)
	if arc_def.is_empty():
		return
	var stage_idx: int = FluffSystem.get_personal_story_stage(arc_id)

	_current_dialogue_id = ""
	_current_npc_species = ""
	_active_order_id = ""
	_action_id = ""
	_pending_vn_episode_id = ""
	_pending_personal_arc_id = ""
	_vn_active = false
	_vn_episode_id = ""
	_vn_episode = {}
	_vn_phase = ""
	_vn_lines.clear()
	_lines = []
	_line_speakers = []
	_gift_owned_cache.clear()
	_gift_page = 0
	_gift_pan_accum = 0.0
	_gift_scroll_cd = 0.0
	_npc_ref = null

	if _gift_tray != null:
		_gift_tray.visible = false
	if _order_btn != null:
		_order_btn.visible = false
	if _gift_btn != null:
		_gift_btn.visible = false
	if _vn_story_btn != null:
		_vn_story_btn.visible = false
	if _personal_story_btn != null:
		_personal_story_btn.visible = false
	if _care_btn != null:
		_care_btn.visible = false
	if _companion_btn != null:
		_companion_btn.visible = false
	if _action_btn != null:
		_action_btn.visible = false
	if _hearts_lbl != null:
		_hearts_lbl.visible = false
	if _vn_scrim != null:
		_vn_scrim.visible = false
	if _vn_choices_panel != null:
		_vn_choices_panel.visible = false
	if _vn_memory_banner != null:
		_vn_memory_banner.visible = false
	if _history_panel != null:
		_history_panel.visible = false

	_personal_active = true
	_personal_arc_id = arc_id
	_personal_arc = arc_def
	_personal_stage_idx = stage_idx
	_personal_stage_def = {}
	_vn_backlog.clear()
	_vn_memory_banner_active = false

	var arc_title: String = str(arc_def.get("title", arc_id))
	var souvenir_name: String = str(arc_def.get("souvenir_name", ""))
	var stages_raw: Variant = arc_def.get("stages", [])
	var stages_arr: Array = stages_raw as Array if typeof(stages_raw) == TYPE_ARRAY else []

	EventBus.ui_modal_changed.emit(true)
	call_deferred("_ensure_personal_modal_lock")

	if stage_idx >= 3:
		_personal_phase = "epilogue"
		var finale_speaker: String = arc_title
		var finale_quote: String = ""
		if stages_arr.size() >= 3 and typeof(stages_arr[2]) == TYPE_DICTIONARY:
			var last_st: Dictionary = stages_arr[2] as Dictionary
			var l_sp: String = str(last_st.get("speaker_name", ""))
			if not l_sp.is_empty():
				finale_speaker = l_sp
			var saved_choices: Array = FluffSystem.get_personal_story_choices(arc_id)
			var last_choice_id: String = str(saved_choices[saved_choices.size() - 1]) if not saved_choices.is_empty() else ""
			var last_choices_v: Variant = last_st.get("choices", [])
			if typeof(last_choices_v) == TYPE_ARRAY:
				for c_v in (last_choices_v as Array):
					if typeof(c_v) == TYPE_DICTIONARY:
						var cd: Dictionary = c_v as Dictionary
						if last_choice_id.is_empty() or str(cd.get("id", "")) == last_choice_id:
							finale_quote = str(cd.get("reply", ""))
							if not last_choice_id.is_empty():
								break

		_speaker.text = finale_speaker
		var chirp_sp: String = _apply_personal_story_portraits(arc_def, finale_speaker)
		AudioSystem.play_chirp(chirp_sp)

		if _vn_header_pill != null and _vn_header_lbl != null:
			_vn_header_pill.visible = true
			_vn_header_pill.add_theme_stylebox_override("panel", _vn_header_style_normal)
			_vn_header_lbl.text = "★ История завершена · %s" % arc_title
			_vn_header_lbl.add_theme_color_override("font_color", PopuhovoTheme.GOLD_ACCENT)

		_show_personal_reward_banner(
			"★ Сувенир получен: %s · Все 3 главы пройдены!" % souvenir_name,
			PERSONAL_TROPHY_ICON_PATH
		)

		var epilogue_txt: String = "«%s» — тёплая глава, навсегда вписанная в летопись Попухово! Сувенир «%s» хранит память о вашей дружбе." % [arc_title, souvenir_name]
		if not finale_quote.is_empty():
			epilogue_txt += "\n%s" % finale_quote

		_full_text = epilogue_txt
		_reveal_pos = 0.0
		_body.text = _full_text
		_body.visible_characters = 0
		_append_backlog(finale_speaker, epilogue_txt, "line")

		if _next_btn != null:
			_next_btn.visible = true
			_next_btn.text = "Продолжить [Space / Клик]"

		visible = true
		call_deferred("_sync_portrait_anchors")
		return

	if stage_idx < 0 or stage_idx >= stages_arr.size() or typeof(stages_arr[stage_idx]) != TYPE_DICTIONARY:
		_close()
		return

	var stage_def: Dictionary = stages_arr[stage_idx] as Dictionary
	_personal_stage_def = stage_def
	_personal_phase = "intro"

	var sp_name: String = str(stage_def.get("speaker_name", arc_title))
	var st_title: String = str(stage_def.get("title", "Глава %s" % _roman_chapter(stage_idx + 1)))
	var npc_line: String = str(stage_def.get("npc_line", ""))

	_speaker.text = sp_name
	var active_sp: String = _apply_personal_story_portraits(arc_def, sp_name)
	AudioSystem.play_chirp(active_sp)

	if _vn_header_pill != null and _vn_header_lbl != null:
		_vn_header_pill.visible = true
		_vn_header_pill.add_theme_stylebox_override("panel", _vn_header_style_normal)
		_vn_header_lbl.text = "★ %s" % st_title
		_vn_header_lbl.add_theme_color_override("font_color", PopuhovoTheme.GOLD_ACCENT)

	if _next_btn != null:
		_next_btn.visible = true
		_next_btn.text = "Выбрать ответ [Space / Клик]"

	_full_text = npc_line
	_reveal_pos = 0.0
	_body.text = _full_text
	if _full_text.is_empty():
		_body.visible_characters = -1
		_on_line_fully_revealed()
	else:
		_body.visible_characters = 0

	_append_backlog(sp_name, npc_line, "line")
	visible = true
	call_deferred("_sync_portrait_anchors")


func _enter_personal_choice_phase() -> void:
	if not _personal_active or _personal_phase == "choosing":
		return
	_personal_phase = "choosing"
	if _next_btn != null:
		_next_btn.visible = false
	_populate_personal_choices()
	if _vn_choices_panel != null and (_history_panel == null or not _history_panel.visible):
		if _vn_scrim != null:
			_vn_scrim.visible = true
			_vn_scrim.modulate.a = 0.0
			var sc_tw: Tween = create_tween()
			sc_tw.tween_property(_vn_scrim, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_vn_choices_panel.visible = true
		_vn_choices_panel.modulate.a = 0.0
		var tw: Tween = create_tween()
		tw.tween_property(_vn_choices_panel, "modulate:a", 1.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	call_deferred("_sync_portrait_anchors")


func _populate_personal_choices() -> void:
	if _vn_choices_list == null:
		return
	for ch_node in _vn_choices_list.get_children():
		_vn_choices_list.remove_child(ch_node)
		ch_node.queue_free()

	var st_title: String = str(_personal_stage_def.get("title", "Личная история"))
	if _vn_prompt_lbl != null:
		_vn_prompt_lbl.text = "%s — твой выбор:" % st_title

	var choices_raw: Variant = _personal_stage_def.get("choices", [])
	if typeof(choices_raw) != TYPE_ARRAY:
		return
	var choices_arr: Array = choices_raw as Array
	var key_parts: Array[String] = []
	for idx in range(choices_arr.size()):
		var c_v: Variant = choices_arr[idx]
		if typeof(c_v) != TYPE_DICTIONARY:
			continue
		var ch_dict: Dictionary = c_v as Dictionary
		key_parts.append(str(idx + 1))
		var card_btn: Button = _make_personal_choice_card(idx, ch_dict)
		var captured_idx: int = idx
		card_btn.pressed.connect(func() -> void: _on_personal_choice_selected(captured_idx))
		_vn_choices_list.add_child(card_btn)

	if _vn_key_hint_lbl != null:
		_vn_key_hint_lbl.text = " · ".join(key_parts) if not key_parts.is_empty() else "1 · 2"
	call_deferred("_sync_portrait_anchors")


func _make_personal_choice_card(idx: int, ch: Dictionary) -> Button:
	var label_txt: String = str(ch.get("label", ""))
	var scroll_tex: Texture2D = TEX_VN_CHOICE_HEARTH
	var ink_col := Color("#7b4316")
	var hover_tint := Color(1.07, 1.02, 0.94, 1.0)

	var btn := Button.new()
	btn.text = ""
	btn.custom_minimum_size = Vector2(0, 58)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE

	btn.add_theme_stylebox_override("normal", _make_vn_choice_scroll_style(scroll_tex, Color.WHITE))
	btn.add_theme_stylebox_override("hover", _make_vn_choice_scroll_style(scroll_tex, hover_tint))
	btn.add_theme_stylebox_override("pressed", _make_vn_choice_scroll_style(scroll_tex, Color(0.93, 0.88, 0.78, 1.0)))
	btn.add_theme_stylebox_override("disabled", _make_vn_choice_scroll_style(scroll_tex, Color(0.93, 0.88, 0.78, 1.0)))

	var mc := MarginContainer.new()
	mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mc.add_theme_constant_override("margin_left", 52)
	mc.add_theme_constant_override("margin_right", 48)
	mc.add_theme_constant_override("margin_top", 8)
	mc.add_theme_constant_override("margin_bottom", 9)
	btn.add_child(mc)

	var hbox := HBoxContainer.new()
	hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_theme_constant_override("separation", 10)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mc.add_child(hbox)

	# Crimson wax seal numbered 1 / 2
	var seal_wrap := Control.new()
	seal_wrap.custom_minimum_size = Vector2(28, 28)
	seal_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	seal_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(seal_wrap)

	var seal_tex := TextureRect.new()
	seal_tex.texture = TEX_WAX_SEAL
	seal_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	seal_tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	seal_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	seal_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	seal_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	seal_wrap.add_child(seal_tex)

	var kc_lbl := PopuhovoTheme.make_label(str(idx + 1), 13, Color("#fff6de"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	kc_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	kc_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	kc_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	kc_lbl.add_theme_color_override("font_outline_color", Color(0.28, 0.05, 0.04, 0.95))
	kc_lbl.add_theme_constant_override("outline_size", 2)
	kc_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	seal_wrap.add_child(kc_lbl)

	# Natural situational choice text (without artificial mood/trait pill badges)
	var text_lbl := PopuhovoTheme.make_label(label_txt, 15, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	text_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_lbl.add_theme_constant_override("line_spacing", 1)
	text_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	text_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(text_lbl)

	var arrow_lbl := PopuhovoTheme.make_label("❯", 16, ink_col, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	arrow_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	arrow_lbl.custom_minimum_size = Vector2(22, 0)
	arrow_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	arrow_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(arrow_lbl)

	btn.mouse_entered.connect(func() -> void:
		arrow_lbl.text = "✦❯"
		text_lbl.add_theme_color_override("font_color", Color(0.14, 0.05, 0.01, 1.0))
	)
	btn.mouse_exited.connect(func() -> void:
		arrow_lbl.text = "❯"
		text_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	)

	return btn


func _on_personal_choice_selected(choice_idx: int) -> void:
	if not _personal_active or _personal_phase != "choosing":
		return
	var choices_raw: Variant = _personal_stage_def.get("choices", [])
	if typeof(choices_raw) != TYPE_ARRAY:
		return
	var choices_arr: Array = choices_raw as Array
	if choice_idx < 0 or choice_idx >= choices_arr.size():
		return
	var c_v: Variant = choices_arr[choice_idx]
	if typeof(c_v) != TYPE_DICTIONARY:
		return
	var ch: Dictionary = c_v as Dictionary
	var choice_id: String = str(ch.get("id", ""))
	var choice_label: String = str(ch.get("label", ""))
	var trait_id: String = str(ch.get("trait", "kind"))
	var reply_text: String = str(ch.get("reply", ""))
	if choice_id.is_empty():
		return

	var res: Dictionary = FluffSystem.advance_personal_story(_personal_arc_id, choice_id, trait_id)
	var completed: bool = bool(res.get("completed", false))
	var buttons_won: int = int(res.get("buttons", 4 if completed else 1))
	var next_stage: int = int(res.get("stage", _personal_stage_idx + 1))
	var souvenir_name: String = str(res.get("souvenir_name", _personal_arc.get("souvenir_name", "")))

	if completed:
		AudioSystem.play_celebrate_chord()
	else:
		AudioSystem.play_ui_click()
	_trigger_active_portrait_react(0.85)

	if _vn_choices_panel != null:
		_vn_choices_panel.visible = false
	if _vn_scrim != null:
		_vn_scrim.visible = false

	_append_backlog("Твой выбор", choice_label, "choice")

	var reward_banner_txt: String = ""
	var reward_icon_p: String = PERSONAL_BUTTON_ICON_PATH
	if completed:
		reward_icon_p = PERSONAL_TROPHY_ICON_PATH
		reward_banner_txt = "★ Сувенир получен: %s · +%d радужные пуговки!" % [souvenir_name, buttons_won]
	else:
		reward_banner_txt = "+%d пуговка · +1 ♥ · Глава %s завершена!" % [buttons_won, _roman_chapter(next_stage)]
	_show_personal_reward_banner(reward_banner_txt, reward_icon_p)

	_personal_phase = "reply"
	_full_text = reply_text
	_reveal_pos = 0.0
	_body.text = _full_text
	_body.visible_characters = 0
	_append_backlog(_speaker.text, reply_text, "line")

	if _next_btn != null:
		_next_btn.visible = true
		_next_btn.text = "Продолжить [Space / Клик]"
	call_deferred("_sync_portrait_anchors")


func _show_personal_reward_banner(banner_text: String, icon_path: String) -> void:
	if _vn_memory_banner == null or _vn_memory_lbl == null:
		return
	if _vn_memory_icon != null:
		if not icon_path.is_empty() and ResourceLoader.exists(icon_path):
			_vn_memory_icon.texture = load(icon_path) as Texture2D
			_vn_memory_icon.visible = true
		else:
			_vn_memory_icon.visible = false
	_vn_memory_lbl.text = banner_text
	_vn_memory_banner_active = true
	if _history_panel == null or not _history_panel.visible:
		_vn_memory_banner.visible = true
		_vn_memory_banner.modulate.a = 0.0
		var tw: Tween = create_tween()
		tw.tween_property(_vn_memory_banner, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_append_backlog("Награда", banner_text, "memory")
	call_deferred("_sync_portrait_anchors")
