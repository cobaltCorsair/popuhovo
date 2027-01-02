class_name CouncilModal
extends Control

## Fairytale Royal Council & Village Decrees modal («Совет Попухово · Королевские указы»).
## Displays all 6 canonical Council Cases, live animated petitioner portraits,
## crowned walnut-oak royal prompt banner, and 3 hand-pixelled botanical Path scrolls.

const ICON_COUNCIL_GAVEL := "res://assets/original/icons/icon_council_gavel.png"
const ICON_PUHTESTAT := "res://assets/original/icons/icon_puhtestat.png"
const ICON_CROWN_GOLD := "res://assets/original/ui/icon_crown_gold.png"
const ICON_RAINBOW_BUTTON := "res://assets/original/icons/icon_rainbow_button.png"

const PATH_ICONS: Dictionary = {
	"care": "res://assets/original/icons/heart_candied_berry.png",
	"mischief": "res://assets/original/icons/treasure_star_dust.png",
	"wisdom": "res://assets/original/icons/icon_larn_storybook.png",
}

const TEX_WAX_SEAL: Texture2D = preload("res://assets/original/ui/ui_mail_seal_badge.png")
const TEX_VN_PROMPT_BAR: Texture2D = preload("res://assets/original/ui/ui_vn_prompt_bar.png")
const TEX_VN_CROWN_CREST: Texture2D = preload("res://assets/original/ui/ui_vn_crown_crest.png")
const TEX_VN_CHOICE_HEARTH: Texture2D = preload("res://assets/original/ui/ui_vn_choice_hearth.png")
const TEX_VN_CHOICE_SPARK: Texture2D = preload("res://assets/original/ui/ui_vn_choice_spark.png")
const TEX_VN_CHOICE_LORE: Texture2D = preload("res://assets/original/ui/ui_vn_choice_lore.png")

const BASE_MODAL_SIZE := Vector2(1060.0, 610.0)

var _scrim: ColorRect
var _book: PanelContainer
var _progress_lbl: Label
var _left_sub_lbl: Label
var _list_scroll: ScrollContainer
var _list_vbox: VBoxContainer
var _right_scroll: ScrollContainer
var _right_vbox: VBoxContainer

var _portrait_stage: PanelContainer
var _portrait_holder: Control
var _active_anim_portrait: AnimatedPopushokPortrait
var _active_visual_portrait: PopushokVisual

var _petitioner_pill_lbl: Label
var _case_status_badge: PanelContainer
var _case_status_lbl: Label
var _case_title_lbl: Label
var _case_summary_lbl: Label

var _confirm_ribbon: PanelContainer
var _confirm_lbl: Label
var _confirm_tween: Tween

var _choices_vbox: VBoxContainer

var _selected_case_id: String = ""
var _last_confirm_case_id: String = ""
var _last_confirm_text: String = ""
var _last_confirm_fresh: bool = false


func _init() -> void:
	name = "CouncilModal"


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()

	if not EventBus.council_requested.is_connected(_on_council_requested):
		EventBus.council_requested.connect(_on_council_requested)
	if not EventBus.council_decree_passed.is_connected(_on_council_decree_passed):
		EventBus.council_decree_passed.connect(_on_council_decree_passed)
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
	if EventBus.council_requested.is_connected(_on_council_requested):
		EventBus.council_requested.disconnect(_on_council_requested)
	if EventBus.council_decree_passed.is_connected(_on_council_decree_passed):
		EventBus.council_decree_passed.disconnect(_on_council_decree_passed)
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

func open_modal(case_id: String = "") -> void:
	var was_open: bool = visible
	visible = true
	if not was_open:
		AudioSystem.play_page_turn()
	AudioSystem.set_music_override("suetun_news")

	var cases: Array[Dictionary] = DataRegistry.get_council_cases()
	if not case_id.is_empty() and not DataRegistry.get_council_case(case_id).is_empty():
		_selected_case_id = case_id
	elif _selected_case_id.is_empty() or DataRegistry.get_council_case(_selected_case_id).is_empty():
		# Default to the first pending case, or the first case overall if all are enacted.
		var chosen_id: String = ""
		for cd: Dictionary in cases:
			var cid: String = str(cd.get("id", ""))
			if not cid.is_empty() and not FluffSystem.council_decrees.has(cid):
				chosen_id = cid
				break
		if chosen_id.is_empty() and not cases.is_empty():
			chosen_id = str(cases[0].get("id", ""))
		_selected_case_id = chosen_id

	_last_confirm_fresh = false
	_refresh_all()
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


func select_case(case_id: String) -> void:
	if case_id.is_empty() or DataRegistry.get_council_case(case_id).is_empty():
		return
	if _selected_case_id != case_id:
		_selected_case_id = case_id
		_last_confirm_fresh = false
	_refresh_all()


# ==============================================================================
# SIGNAL HANDLERS & INPUT
# ==============================================================================

func _on_council_requested() -> void:
	open_modal("")


func _on_council_decree_passed(_case_id: String, _choice_id: String, _trait_id: String) -> void:
	if visible:
		_refresh_all()


func _on_game_state_reset() -> void:
	_selected_case_id = ""
	_last_confirm_case_id = ""
	_last_confirm_text = ""
	_last_confirm_fresh = false
	if visible:
		open_modal("")


func _sync_layout() -> void:
	if _book == null:
		return
	var vp_size: Vector2 = get_viewport_rect().size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		return
	var target_w: float = minf(BASE_MODAL_SIZE.x, maxf(760.0, vp_size.x - 36.0))
	var target_h: float = minf(BASE_MODAL_SIZE.y, maxf(480.0, vp_size.y - 36.0))
	_book.custom_minimum_size = Vector2(target_w, target_h)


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
		if _list_scroll != null and _list_scroll.get_global_rect().has_point(mouse_pos):
			if PopuhovoTheme.handle_scroll_input(_list_scroll, event, 84.0, false):
				get_viewport().set_input_as_handled()
				return
		if _right_scroll != null and _right_scroll.get_global_rect().has_point(mouse_pos):
			if PopuhovoTheme.handle_scroll_input(_right_scroll, event, 84.0, false):
				get_viewport().set_input_as_handled()
				return

	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_ESCAPE or event.is_action_pressed("toggle_pause"):
				get_viewport().set_input_as_handled()
				close_modal()
				return
			if ke.keycode == KEY_1:
				_trigger_choice_by_index(0)
				get_viewport().set_input_as_handled()
				return
			if ke.keycode == KEY_2:
				_trigger_choice_by_index(1)
				get_viewport().set_input_as_handled()
				return
			if ke.keycode == KEY_3:
				_trigger_choice_by_index(2)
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
	_scrim.color = Color(0.05, 0.03, 0.015, 0.54)
	_scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	_scrim.gui_input.connect(_on_scrim_gui_input)
	add_child(_scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_book = PanelContainer.new()
	_book.name = "CouncilJournalFrame"
	_book.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_book.custom_minimum_size = BASE_MODAL_SIZE
	_book.mouse_filter = Control.MOUSE_FILTER_STOP
	_book.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(32, 26))
	center.add_child(_book)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 10)
	_book.add_child(root_vbox)

	_build_header(root_vbox)

	# Warm carved divider line under header
	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(0.0, 2.0)
	divider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	divider.color = Color(0.55, 0.37, 0.20, 0.55)
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_vbox.add_child(divider)

	# Two-column Council ledger split
	var split := HBoxContainer.new()
	split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 16)
	root_vbox.add_child(split)

	_build_left_column(split)
	_build_right_column(split)


func _build_header(parent: VBoxContainer) -> void:
	var hdr := HBoxContainer.new()
	hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_theme_constant_override("separation", 10)
	parent.add_child(hdr)

	var gavel_slot := PanelContainer.new()
	gavel_slot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	gavel_slot.custom_minimum_size = Vector2(40.0, 40.0)
	gavel_slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	gavel_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gavel_slot.add_theme_stylebox_override("panel", PopuhovoTheme.make_slot_style(true))
	hdr.add_child(gavel_slot)

	var gavel_ico := TextureRect.new()
	gavel_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	gavel_ico.custom_minimum_size = Vector2(26.0, 26.0)
	gavel_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gavel_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	gavel_ico.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	gavel_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	gavel_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gavel_ico.texture = _load_tex_fallback(ICON_COUNCIL_GAVEL, ICON_PUHTESTAT)
	gavel_slot.add_child(gavel_ico)

	var title_lbl := PopuhovoTheme.make_label(
		"Совет Попухово · Королевские указы",
		22,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	title_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(title_lbl)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hdr.add_child(spacer)

	# Progress badge pill: Принято указов: X / 6
	var prog_pill := PanelContainer.new()
	prog_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	prog_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var prog_sb := StyleBoxFlat.new()
	prog_sb.bg_color = Color(0.99, 0.94, 0.79, 0.98)
	prog_sb.border_color = Color("#b98229")
	prog_sb.set_border_width_all(2)
	prog_sb.set_corner_radius_all(9)
	prog_sb.content_margin_left = 10
	prog_sb.content_margin_right = 12
	prog_sb.content_margin_top = 5
	prog_sb.content_margin_bottom = 5
	prog_pill.add_theme_stylebox_override("panel", prog_sb)
	hdr.add_child(prog_pill)

	var prog_row := HBoxContainer.new()
	prog_row.add_theme_constant_override("separation", 6)
	prog_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prog_pill.add_child(prog_row)

	var crown_ico := TextureRect.new()
	crown_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	crown_ico.custom_minimum_size = Vector2(20.0, 20.0)
	crown_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crown_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crown_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	crown_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crown_ico.texture = _load_tex_fallback(ICON_CROWN_GOLD, ICON_PUHTESTAT)
	prog_row.add_child(crown_ico)

	_progress_lbl = PopuhovoTheme.make_label(
		"Принято указов: 0 / 6",
		14,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	_progress_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_progress_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prog_row.add_child(_progress_lbl)

	var close_btn: Button = PopuhovoTheme.make_hud_pill_button(
		"✕ [Esc]", "", 14, Vector2(106.0, 36.0), true, 12
	)
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(close_modal)
	hdr.add_child(close_btn)


func _build_left_column(parent: HBoxContainer) -> void:
	var left_col := VBoxContainer.new()
	left_col.custom_minimum_size = Vector2(310.0, 0.0)
	left_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_col.add_theme_constant_override("separation", 6)
	parent.add_child(left_col)

	var left_hdr := HBoxContainer.new()
	left_hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_hdr.add_theme_constant_override("separation", 6)
	left_col.add_child(left_hdr)

	var eyebrow := PopuhovoTheme.make_label(
		"✦ ДЕЛА СОВЕТА",
		13,
		Color("#6b4423"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	eyebrow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	left_hdr.add_child(eyebrow)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left_hdr.add_child(sp)

	_left_sub_lbl = PopuhovoTheme.make_label(
		"",
		12,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_RIGHT,
		false,
		true
	)
	_left_sub_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	left_hdr.add_child(_left_sub_lbl)

	_list_scroll = ScrollContainer.new()
	_list_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_col.add_child(_list_scroll)

	_list_vbox = VBoxContainer.new()
	_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_vbox.add_theme_constant_override("separation", 7)
	PopuhovoTheme.add_scroll_child(_list_scroll, _list_vbox, 10)


func _build_right_column(parent: HBoxContainer) -> void:
	_right_scroll = ScrollContainer.new()
	_right_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_right_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_right_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(_right_scroll)

	_right_vbox = VBoxContainer.new()
	_right_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_right_vbox.add_theme_constant_override("separation", 8)
	PopuhovoTheme.add_scroll_child(_right_scroll, _right_vbox, 10)

	# 1) Petitioner Showcase Card
	var pet_card := PanelContainer.new()
	pet_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var pet_sb := StyleBoxFlat.new()
	pet_sb.bg_color = Color(0.99, 0.96, 0.88, 0.98)
	pet_sb.border_color = Color("#9d6d3b")
	pet_sb.set_border_width_all(2)
	pet_sb.set_corner_radius_all(10)
	pet_sb.content_margin_left = 14
	pet_sb.content_margin_right = 14
	pet_sb.content_margin_top = 11
	pet_sb.content_margin_bottom = 11
	pet_card.add_theme_stylebox_override("panel", pet_sb)
	_right_vbox.add_child(pet_card)

	var pet_row := HBoxContainer.new()
	pet_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pet_row.add_theme_constant_override("separation", 14)
	pet_card.add_child(pet_row)

	# Petitioner ornate portrait frame (166x130 / inner 154x118 fits wide 2x popuhs up to 148x112 with zero clipping!)
	_portrait_stage = PanelContainer.new()
	_portrait_stage.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_portrait_stage.custom_minimum_size = Vector2(166.0, 130.0)
	_portrait_stage.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_portrait_stage.add_theme_stylebox_override("panel", PopuhovoTheme.make_slot_style(true))
	pet_row.add_child(_portrait_stage)

	_portrait_holder = Control.new()
	_portrait_holder.custom_minimum_size = Vector2(154.0, 118.0)
	_portrait_holder.clip_contents = true
	_portrait_holder.mouse_filter = Control.MOUSE_FILTER_PASS
	_portrait_stage.add_child(_portrait_holder)

	var pet_text_col := VBoxContainer.new()
	pet_text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pet_text_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pet_text_col.add_theme_constant_override("separation", 4)
	pet_row.add_child(pet_text_col)

	var top_meta := HBoxContainer.new()
	top_meta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_meta.add_theme_constant_override("separation", 8)
	pet_text_col.add_child(top_meta)

	var pet_pill := PanelContainer.new()
	var pp_sb := StyleBoxFlat.new()
	pp_sb.bg_color = Color(0.93, 0.85, 0.69, 0.95)
	pp_sb.border_color = Color("#b3844d")
	pp_sb.set_border_width_all(1)
	pp_sb.set_corner_radius_all(6)
	pp_sb.content_margin_left = 8
	pp_sb.content_margin_right = 8
	pp_sb.content_margin_top = 2
	pp_sb.content_margin_bottom = 2
	pet_pill.add_theme_stylebox_override("panel", pp_sb)
	top_meta.add_child(pet_pill)

	_petitioner_pill_lbl = PopuhovoTheme.make_label(
		"Проситель",
		12,
		Color("#4a2810"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_petitioner_pill_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	pet_pill.add_child(_petitioner_pill_lbl)

	var meta_sp := Control.new()
	meta_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meta_sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_meta.add_child(meta_sp)

	_case_status_badge = PanelContainer.new()
	top_meta.add_child(_case_status_badge)

	_case_status_lbl = PopuhovoTheme.make_label(
		"",
		12,
		Color("#255c31"),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	_case_status_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_case_status_badge.add_child(_case_status_lbl)

	_case_title_lbl = PopuhovoTheme.make_label(
		"",
		18,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	_case_title_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_case_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pet_text_col.add_child(_case_title_lbl)

	_case_summary_lbl = PopuhovoTheme.make_label(
		"",
		14,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		false
	)
	_case_summary_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_case_summary_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_case_summary_lbl.add_theme_constant_override("line_spacing", 2)
	pet_text_col.add_child(_case_summary_lbl)

	# 2) Golden Royal Seal Confirmation Ribbon
	_confirm_ribbon = PanelContainer.new()
	_confirm_ribbon.visible = false
	_confirm_ribbon.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var conf_sb := StyleBoxFlat.new()
	conf_sb.bg_color = Color(1.0, 0.95, 0.77, 0.98)
	conf_sb.border_color = Color("#c88a1e")
	conf_sb.set_border_width_all(2)
	conf_sb.set_corner_radius_all(8)
	conf_sb.content_margin_left = 12
	conf_sb.content_margin_right = 12
	conf_sb.content_margin_top = 7
	conf_sb.content_margin_bottom = 7
	_confirm_ribbon.add_theme_stylebox_override("panel", conf_sb)
	_right_vbox.add_child(_confirm_ribbon)

	var conf_row := HBoxContainer.new()
	conf_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	conf_row.add_theme_constant_override("separation", 9)
	_confirm_ribbon.add_child(conf_row)

	var conf_seal := TextureRect.new()
	conf_seal.texture = TEX_WAX_SEAL
	conf_seal.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	conf_seal.custom_minimum_size = Vector2(24.0, 24.0)
	conf_seal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	conf_seal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	conf_seal.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	conf_seal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	conf_row.add_child(conf_seal)

	_confirm_lbl = PopuhovoTheme.make_label(
		"",
		13,
		Color("#5a2d08"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_confirm_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_confirm_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_confirm_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	conf_row.add_child(_confirm_lbl)

	# 3) Crowned Walnut-Oak Prompt Banner (matching DialogueBox.gd!)
	var prompt_stage := Control.new()
	prompt_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prompt_stage.custom_minimum_size = Vector2(0.0, 54.0)
	prompt_stage.mouse_filter = Control.MOUSE_FILTER_PASS
	_right_vbox.add_child(prompt_stage)

	var prompt_plaque := PanelContainer.new()
	prompt_plaque.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	prompt_plaque.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	prompt_plaque.offset_left = 4
	prompt_plaque.offset_right = -4
	prompt_plaque.offset_top = 9
	prompt_plaque.offset_bottom = 0
	prompt_plaque.mouse_filter = Control.MOUSE_FILTER_PASS
	prompt_plaque.add_theme_stylebox_override("panel", _make_vn_oak_bar_style(42, 8))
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
	crown_crest.offset_top = -2
	crown_crest.offset_bottom = 19
	crown_crest.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_stage.add_child(crown_crest)

	var prompt_row := HBoxContainer.new()
	prompt_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prompt_row.add_theme_constant_override("separation", 8)
	prompt_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_plaque.add_child(prompt_row)

	var prompt_ico := TextureRect.new()
	prompt_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	prompt_ico.custom_minimum_size = Vector2(20.0, 20.0)
	prompt_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	prompt_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	prompt_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	prompt_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_ico.texture = _load_tex_fallback(ICON_COUNCIL_GAVEL, ICON_PUHTESTAT)
	prompt_row.add_child(prompt_ico)

	var prompt_lbl := PopuhovoTheme.make_label(
		"Какой Королевский указ ты подпишешь?",
		15,
		PopuhovoTheme.GOLD_ACCENT,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	prompt_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	prompt_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prompt_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	prompt_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.94))
	prompt_lbl.add_theme_constant_override("outline_size", 2)
	prompt_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_row.add_child(prompt_lbl)

	var key_hint := PopuhovoTheme.make_label(
		"1 · 2 · 3",
		12,
		Color(0.95, 0.88, 0.72, 0.90),
		HORIZONTAL_ALIGNMENT_RIGHT,
		false,
		true
	)
	key_hint.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	key_hint.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	key_hint.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.90))
	key_hint.add_theme_constant_override("outline_size", 1)
	key_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_row.add_child(key_hint)

	# 4) 3 Authentic 16-bit Botanical Path Scrolls
	_choices_vbox = VBoxContainer.new()
	_choices_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_choices_vbox.add_theme_constant_override("separation", 6)
	_right_vbox.add_child(_choices_vbox)


# ==============================================================================
# STYLE HELPERS
# ==============================================================================

func _make_vn_oak_bar_style(pad_x: int = 44, pad_y: int = 9) -> StyleBoxTexture:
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
	sb.content_margin_left = 52
	sb.content_margin_right = 46
	sb.content_margin_top = 11
	sb.content_margin_bottom = 12
	sb.modulate_color = tint
	return sb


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
	return _load_tex_fallback(ICON_PUHTESTAT, ICON_COUNCIL_GAVEL)


func _has_static_portrait(species_id: String) -> bool:
	if PopuhovoTheme.PORTRAIT_MAP.has(species_id):
		return true
	var candidate: String = "%sportrait_%s.png" % [PopuhovoTheme.UI_DIR, species_id]
	return ResourceLoader.exists(candidate)


func _build_mini_portrait(species_id: String, box_px: float = 46.0) -> Control:
	var frame := PanelContainer.new()
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame.custom_minimum_size = Vector2(box_px, box_px)
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_theme_stylebox_override("panel", PopuhovoTheme.make_slot_style(false))

	var inner_px: float = box_px - 12.0
	if _has_static_portrait(species_id):
		var ppath: String = PopuhovoTheme.get_portrait_path(species_id)
		var direct_path: String = "%sportrait_%s.png" % [PopuhovoTheme.UI_DIR, species_id]
		if not PopuhovoTheme.PORTRAIT_MAP.has(species_id) and ResourceLoader.exists(direct_path):
			ppath = direct_path
		var tex_rect := TextureRect.new()
		tex_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tex_rect.custom_minimum_size = Vector2(inner_px, inner_px)
		tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if ResourceLoader.exists(ppath):
			tex_rect.texture = load(ppath) as Texture2D
		frame.add_child(tex_rect)
	else:
		# Live integer-scaled palette-swapped PopushokVisual portrait (e.g. veseluh!)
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


func _populate_showcase_portrait(species_id: String) -> void:
	if _portrait_holder == null:
		return
	for ch in _portrait_holder.get_children():
		_portrait_holder.remove_child(ch)
		ch.queue_free()
	_active_anim_portrait = null
	_active_visual_portrait = null

	if AnimatedPopushokPortrait.is_bust_species(species_id):
		var wrap := CenterContainer.new()
		wrap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		wrap.mouse_filter = Control.MOUSE_FILTER_PASS
		_portrait_holder.add_child(wrap)

		var bust_bundle: Dictionary = PopuhovoTheme.make_bust_portrait_frame(
			species_id,
			Color(0.22, 0.30, 0.24, 1.0),
			Color("#9c7242"),
			Vector2(114.0, 110.0),
			2,
			true
		)
		var b_frame_v: Variant = bust_bundle.get("frame", null)
		var b_port_v: Variant = bust_bundle.get("portrait", null)
		if b_frame_v is Control:
			wrap.add_child(b_frame_v as Control)
		if b_port_v is AnimatedPopushokPortrait:
			_active_anim_portrait = b_port_v as AnimatedPopushokPortrait
		return

	if _has_static_portrait(species_id):
		var anim_p: AnimatedPopushokPortrait = PopuhovoTheme.make_popushok_portrait(species_id, "", 2, true)
		var holder_sz: Vector2 = _portrait_holder.custom_minimum_size
		var port_sz: Vector2 = anim_p.custom_minimum_size
		var fit: float = 1.0
		if port_sz.x > 0.0 and port_sz.y > 0.0 and holder_sz.x > 0.0 and holder_sz.y > 0.0:
			fit = minf(1.0, minf((holder_sz.x - 4.0) / port_sz.x, (holder_sz.y - 4.0) / port_sz.y))
		if fit < 0.999:
			anim_p.scale = Vector2(fit, fit)
			anim_p.position = Vector2(
				roundf((holder_sz.x - port_sz.x * fit) * 0.5),
				roundf((holder_sz.y - port_sz.y * fit) * 0.5)
			)
			_portrait_holder.add_child(anim_p)
		else:
			var wrap := CenterContainer.new()
			wrap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			wrap.mouse_filter = Control.MOUSE_FILTER_PASS
			_portrait_holder.add_child(wrap)
			wrap.add_child(anim_p)
		_active_anim_portrait = anim_p
		return

	# Integer 3x palette-swapped live PopushokVisual (e.g. veseluh with animated twin tufts!)
	var bg_tint := ColorRect.new()
	bg_tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg_tint.color = Color(0.95, 0.89, 0.77, 0.85)
	bg_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait_holder.add_child(bg_tint)

	var anchor := Node2D.new()
	anchor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	anchor.position = Vector2(77.0, 97.0)
	anchor.scale = Vector2(3.0, 3.0)
	_portrait_holder.add_child(anchor)

	var vis := PopushokVisual.new()
	vis.species_id = species_id
	vis.use_detailed_art = true
	vis.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	anchor.add_child(vis)
	vis.scale = Vector2.ONE
	var amb_v: Variant = vis.get("_ambient_fx")
	if amb_v is CPUParticles2D:
		(amb_v as CPUParticles2D).emitting = false
	_active_visual_portrait = vis


# ==============================================================================
# REFRESH & RENDERING
# ==============================================================================

func _refresh_all() -> void:
	var cases: Array[Dictionary] = DataRegistry.get_council_cases()
	var total_cnt: int = cases.size()
	var enacted_cnt: int = 0
	for cd: Dictionary in cases:
		var cid: String = str(cd.get("id", ""))
		if FluffSystem.council_decrees.has(cid):
			enacted_cnt += 1

	if _progress_lbl != null:
		_progress_lbl.text = "Принято указов: %d / %d" % [enacted_cnt, total_cnt]
	if _left_sub_lbl != null:
		var waiting: int = maxi(0, total_cnt - enacted_cnt)
		_left_sub_lbl.text = "Все приняты ✓" if waiting == 0 else "Ждут: %d" % waiting

	if _selected_case_id.is_empty() and not cases.is_empty():
		_selected_case_id = str(cases[0].get("id", ""))

	_refresh_case_list(cases)
	_refresh_case_detail()


func _refresh_case_list(cases: Array[Dictionary]) -> void:
	if _list_vbox == null:
		return
	for ch in _list_vbox.get_children():
		_list_vbox.remove_child(ch)
		ch.queue_free()

	for cd: Dictionary in cases:
		var cid: String = str(cd.get("id", ""))
		var title: String = str(cd.get("title", cid))
		var pet_species: String = str(cd.get("petitioner_species", "royal_popuh"))
		var is_selected: bool = (cid == _selected_case_id)
		var active_choice_id: String = str(FluffSystem.council_decrees.get(cid, ""))
		var is_enacted: bool = not active_choice_id.is_empty()

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

		var sb := StyleBoxFlat.new()
		if is_selected:
			sb.bg_color = Color(1.0, 0.94, 0.78, 1.0)
			sb.border_color = Color("#cf8b1f")
			sb.set_border_width_all(3)
		elif is_enacted:
			sb.bg_color = Color(0.95, 0.96, 0.88, 0.96)
			sb.border_color = Color("#7d9863")
			sb.set_border_width_all(2)
		else:
			sb.bg_color = Color(0.98, 0.95, 0.89, 0.96)
			sb.border_color = Color("#b58c5e")
			sb.set_border_width_all(2)
		sb.set_corner_radius_all(9)
		sb.content_margin_left = 8
		sb.content_margin_right = 9
		sb.content_margin_top = 7
		sb.content_margin_bottom = 7
		card.add_theme_stylebox_override("panel", sb)

		var captured_cid: String = cid
		card.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton:
				var mb: InputEventMouseButton = ev as InputEventMouseButton
				if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
					AudioSystem.play_ui_click()
					select_case(captured_cid)
					card.accept_event()
		)
		_list_vbox.add_child(card)

		var row := HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override("separation", 8)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(row)

		row.add_child(_build_mini_portrait(pet_species, 46.0))

		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		col.add_theme_constant_override("separation", 3)
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(col)

		var t_lbl := PopuhovoTheme.make_label(
			title,
			13,
			PopuhovoTheme.INK_DARK,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			true
		)
		t_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		t_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t_lbl.add_theme_constant_override("line_spacing", 1)
		t_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(t_lbl)

		var badge_txt: String = "✓ Указ принят" if is_enacted else "★ Ждёт решения"
		var badge_col: Color = Color("#2a6835") if is_enacted else Color("#a64c12")
		var b_lbl := PopuhovoTheme.make_label(
			badge_txt,
			12,
			badge_col,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			true
		)
		b_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		b_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(b_lbl)

	PopuhovoTheme.set_scroll_children_pass(_list_vbox)


func _refresh_case_detail() -> void:
	var case_data: Dictionary = DataRegistry.get_council_case(_selected_case_id)
	if case_data.is_empty():
		return

	var pet_species: String = str(case_data.get("petitioner_species", "royal_popuh"))
	var pet_name: String = str(case_data.get("petitioner_name", "Житель Попухово"))
	var title: String = str(case_data.get("title", ""))
	var summary: String = str(case_data.get("summary", ""))
	var active_choice_id: String = str(FluffSystem.council_decrees.get(_selected_case_id, ""))
	var is_enacted: bool = not active_choice_id.is_empty()

	_populate_showcase_portrait(pet_species)

	if _petitioner_pill_lbl != null:
		_petitioner_pill_lbl.text = "Проситель: %s" % pet_name
	if _case_title_lbl != null:
		_case_title_lbl.text = title
	if _case_summary_lbl != null:
		_case_summary_lbl.text = summary

	# Status badge on petitioner card
	if _case_status_badge != null and _case_status_lbl != null:
		var sb := StyleBoxFlat.new()
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(6)
		sb.content_margin_left = 8
		sb.content_margin_right = 8
		sb.content_margin_top = 2
		sb.content_margin_bottom = 2
		if is_enacted:
			sb.bg_color = Color(0.87, 0.95, 0.84, 0.98)
			sb.border_color = Color("#4d8a4d")
			_case_status_lbl.text = "✓ Действует в деревне"
			_case_status_lbl.add_theme_color_override("font_color", Color("#1e5b2b"))
		else:
			sb.bg_color = Color(0.99, 0.91, 0.77, 0.98)
			sb.border_color = Color("#c87c24")
			_case_status_lbl.text = "★ Ждёт подписи"
			_case_status_lbl.add_theme_color_override("font_color", Color("#8a420c"))
		_case_status_badge.add_theme_stylebox_override("panel", sb)

	# Confirmation / active decree ribbon
	var active_choice_dict: Dictionary = {}
	var choices_raw: Variant = case_data.get("choices", [])
	var choices_arr: Array = choices_raw as Array if typeof(choices_raw) == TYPE_ARRAY else []
	for c_v in choices_arr:
		if typeof(c_v) == TYPE_DICTIONARY and str((c_v as Dictionary).get("id", "")) == active_choice_id:
			active_choice_dict = c_v as Dictionary
			break

	if _confirm_ribbon != null and _confirm_lbl != null:
		if _last_confirm_fresh and _last_confirm_case_id == _selected_case_id and not _last_confirm_text.is_empty():
			_confirm_ribbon.visible = true
			_confirm_lbl.text = _last_confirm_text
		elif is_enacted and not active_choice_dict.is_empty():
			var d_title: String = str(active_choice_dict.get("decree_title", ""))
			var e_desc: String = str(active_choice_dict.get("effect_desc", ""))
			_confirm_ribbon.visible = true
			_confirm_lbl.text = "✓ Действует «%s» · %s (можно переиздать указ в любой момент)" % [d_title, e_desc]
		else:
			_confirm_ribbon.visible = false

	# Rebuild the 3 botanical Path scrolls
	if _choices_vbox == null:
		return
	for ch in _choices_vbox.get_children():
		_choices_vbox.remove_child(ch)
		ch.queue_free()

	for idx in range(choices_arr.size()):
		var c_v: Variant = choices_arr[idx]
		if typeof(c_v) != TYPE_DICTIONARY:
			continue
		var ch_dict: Dictionary = c_v as Dictionary
		var captured_choice_id: String = str(ch_dict.get("id", ""))
		var scroll_card: PanelContainer = _make_decree_scroll_card(
			idx,
			ch_dict,
			active_choice_id,
			is_enacted,
			func() -> void: _on_decree_clicked(captured_choice_id)
		)
		_choices_vbox.add_child(scroll_card)

	PopuhovoTheme.set_scroll_children_pass(_right_vbox)


func _make_decree_scroll_card(
	idx: int,
	ch: Dictionary,
	active_choice_id: String,
	case_already_enacted: bool,
	on_clicked: Callable
) -> PanelContainer:
	var cid: String = str(ch.get("id", ""))
	var label_txt: String = str(ch.get("label", ""))
	var decree_title: String = str(ch.get("decree_title", ""))
	var effect_desc: String = str(ch.get("effect_desc", ""))
	var trait_id: String = str(ch.get("trait", "care"))
	var reward_buttons: int = maxi(1, int(ch.get("reward_buttons", 2)))
	var is_active: bool = (not active_choice_id.is_empty()) and (active_choice_id == cid)

	var tdef: Dictionary = DataRegistry.get_vn_trait(trait_id)
	var trait_name: String = str(tdef.get("name", trait_id))

	var scroll_tex: Texture2D = TEX_VN_CHOICE_HEARTH
	var ink_col := Color("#8b2238")
	var hover_tint := Color(1.07, 1.01, 0.95, 1.0)
	if trait_id == "mischief":
		scroll_tex = TEX_VN_CHOICE_SPARK
		ink_col = Color("#8f5106")
		hover_tint = Color(1.09, 1.03, 0.88, 1.0)
	elif trait_id == "wisdom":
		scroll_tex = TEX_VN_CHOICE_LORE
		ink_col = Color("#244b8f")
		hover_tint = Color(1.02, 1.05, 1.11, 1.0)

	# Auto-sizing PanelContainer guarantees wrapped Russian decree descriptions NEVER clip!
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(0.0, 88.0)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var norm_tint: Color = Color(1.08, 1.02, 0.86, 1.0) if is_active else Color.WHITE
	var norm_sb: StyleBoxTexture = _make_vn_choice_scroll_style(scroll_tex, norm_tint)
	var hov_sb: StyleBoxTexture = _make_vn_choice_scroll_style(scroll_tex, hover_tint)
	var prs_sb: StyleBoxTexture = _make_vn_choice_scroll_style(scroll_tex, Color(0.93, 0.88, 0.78, 1.0))
	card.add_theme_stylebox_override("panel", norm_sb)

	var hbox := HBoxContainer.new()
	hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_theme_constant_override("separation", 10)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(hbox)

	# Crimson wax seal 1 / 2 / 3
	var seal_wrap := Control.new()
	seal_wrap.custom_minimum_size = Vector2(28.0, 28.0)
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

	var num_lbl := PopuhovoTheme.make_label(
		str(idx + 1),
		13,
		Color("#fff6de"),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	num_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	num_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	num_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	num_lbl.add_theme_color_override("font_outline_color", Color(0.28, 0.05, 0.04, 0.95))
	num_lbl.add_theme_constant_override("outline_size", 2)
	num_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	seal_wrap.add_child(num_lbl)

	# Golden woven-basket Path crest medallion
	var crest_socket := PanelContainer.new()
	crest_socket.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	crest_socket.custom_minimum_size = Vector2(38.0, 38.0)
	crest_socket.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	crest_socket.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crest_socket.add_theme_stylebox_override("panel", PopuhovoTheme.make_slot_style(is_active or trait_id == "mischief"))
	hbox.add_child(crest_socket)

	var path_ico := TextureRect.new()
	path_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	path_ico.custom_minimum_size = Vector2(24.0, 24.0)
	path_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	path_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	path_ico.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	path_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	path_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	path_ico.texture = _resolve_path_icon(trait_id)
	crest_socket.add_child(path_ico)

	# Decree typography stack
	var txt_col := VBoxContainer.new()
	txt_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	txt_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	txt_col.add_theme_constant_override("separation", 2)
	txt_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(txt_col)

	var label_lbl := PopuhovoTheme.make_label(
		label_txt,
		14,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	label_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	label_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label_lbl.add_theme_constant_override("line_spacing", 1)
	label_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	txt_col.add_child(label_lbl)

	var meta_row := HBoxContainer.new()
	meta_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meta_row.add_theme_constant_override("separation", 6)
	meta_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	txt_col.add_child(meta_row)

	var reward_str: String = "+1 %s · +%d пуг." % [trait_name, reward_buttons]
	if case_already_enacted and not is_active:
		reward_str = "+1 %s · → Сменить указ" % trait_name
	elif is_active:
		reward_str = "+1 %s" % trait_name

	var sub_lbl := PopuhovoTheme.make_label(
		"✦ %s · %s" % [decree_title, reward_str],
		12,
		ink_col,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	sub_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	sub_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sub_lbl.clip_text = true
	sub_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	meta_row.add_child(sub_lbl)

	if is_active:
		var act_pill := PanelContainer.new()
		act_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ap_sb := StyleBoxFlat.new()
		ap_sb.bg_color = Color(0.84, 0.94, 0.78, 0.98)
		ap_sb.border_color = Color("#3b7c3f")
		ap_sb.set_border_width_all(1)
		ap_sb.set_corner_radius_all(5)
		ap_sb.content_margin_left = 6
		ap_sb.content_margin_right = 6
		ap_sb.content_margin_top = 1
		ap_sb.content_margin_bottom = 1
		act_pill.add_theme_stylebox_override("panel", ap_sb)
		meta_row.add_child(act_pill)

		var act_lbl := PopuhovoTheme.make_label(
			"✓ Действует в деревне",
			11,
			Color("#1c5827"),
			HORIZONTAL_ALIGNMENT_CENTER,
			false,
			true
		)
		act_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		act_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		act_pill.add_child(act_lbl)

	var desc_lbl := PopuhovoTheme.make_label(
		effect_desc,
		12,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		false
	)
	desc_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.add_theme_constant_override("line_spacing", 1)
	desc_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	txt_col.add_child(desc_lbl)

	# Right flourish glyph
	var arrow_lbl := PopuhovoTheme.make_label(
		"✓" if is_active else "❯",
		16,
		Color("#1f642c") if is_active else ink_col,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	arrow_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	arrow_lbl.custom_minimum_size = Vector2(22.0, 0.0)
	arrow_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	arrow_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(arrow_lbl)

	card.mouse_entered.connect(func() -> void:
		card.add_theme_stylebox_override("panel", hov_sb)
		arrow_lbl.text = "✓" if is_active else "✦❯"
		label_lbl.add_theme_color_override("font_color", Color(0.14, 0.05, 0.01, 1.0))
	)
	card.mouse_exited.connect(func() -> void:
		card.add_theme_stylebox_override("panel", norm_sb)
		arrow_lbl.text = "✓" if is_active else "❯"
		label_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	)
	card.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			var mb: InputEventMouseButton = ev as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.pressed:
					card.add_theme_stylebox_override("panel", prs_sb)
					card.accept_event()
					on_clicked.call()
				else:
					card.add_theme_stylebox_override("panel", hov_sb)
	)

	return card


# ==============================================================================
# DECREE SIGNING
# ==============================================================================

func _trigger_choice_by_index(choice_idx: int) -> void:
	var case_data: Dictionary = DataRegistry.get_council_case(_selected_case_id)
	if case_data.is_empty():
		return
	var choices_raw: Variant = case_data.get("choices", [])
	if typeof(choices_raw) != TYPE_ARRAY:
		return
	var choices_arr: Array = choices_raw as Array
	if choice_idx < 0 or choice_idx >= choices_arr.size():
		return
	var c_v: Variant = choices_arr[choice_idx]
	if typeof(c_v) == TYPE_DICTIONARY:
		var cid: String = str((c_v as Dictionary).get("id", ""))
		if not cid.is_empty():
			_on_decree_clicked(cid)


func _on_decree_clicked(choice_id: String) -> void:
	if _selected_case_id.is_empty() or choice_id.is_empty():
		return
	var current_active: String = str(FluffSystem.council_decrees.get(_selected_case_id, ""))
	if current_active == choice_id:
		AudioSystem.play_ui_click()
		var case_data: Dictionary = DataRegistry.get_council_case(_selected_case_id)
		var choices_raw: Variant = case_data.get("choices", [])
		var d_title: String = ""
		if typeof(choices_raw) == TYPE_ARRAY:
			for c_v in (choices_raw as Array):
				if typeof(c_v) == TYPE_DICTIONARY and str((c_v as Dictionary).get("id", "")) == choice_id:
					d_title = str((c_v as Dictionary).get("decree_title", ""))
					break
		_last_confirm_case_id = _selected_case_id
		_last_confirm_text = "✓ Указ «%s» уже действует в деревне! Выбери другой свиток, чтобы сменить облик Попухово." % d_title
		_last_confirm_fresh = true
		_refresh_case_detail()
		_pulse_confirm_ribbon()
		return

	var res: Dictionary = FluffSystem.pass_council_decree(_selected_case_id, choice_id)
	if not bool(res.get("ok", false)):
		return

	if AudioSystem.has_method("play_decree_gavel"):
		AudioSystem.play_decree_gavel()
	else:
		AudioSystem.play_ui_click()

	var is_upd: bool = bool(res.get("is_update", false))
	var eff_desc: String = str(res.get("effect_desc", ""))
	var d_title: String = str(res.get("decree_title", ""))
	var rew_btns: int = int(res.get("reward_buttons", 0))

	_last_confirm_case_id = _selected_case_id
	if is_upd:
		_last_confirm_text = "✦ Указ обновлён! Деревня преобразилась: %s" % (eff_desc if not eff_desc.is_empty() else d_title)
	else:
		_last_confirm_text = "★ Указ подписан! Деревня преобразилась: %s (+%d пуг.)" % [eff_desc if not eff_desc.is_empty() else d_title, rew_btns]
	_last_confirm_fresh = true

	_refresh_all()
	_pulse_confirm_ribbon()

	if _active_anim_portrait != null and is_instance_valid(_active_anim_portrait):
		_active_anim_portrait.trigger_react(0.75)
	elif _active_visual_portrait != null and is_instance_valid(_active_visual_portrait):
		_active_visual_portrait.play_action("play", 0.75)


func _pulse_confirm_ribbon() -> void:
	if _confirm_ribbon == null:
		return
	if _confirm_tween != null and _confirm_tween.is_running():
		_confirm_tween.kill()
	_confirm_ribbon.modulate = Color(1.18, 1.12, 0.92, 0.0)
	_confirm_tween = create_tween()
	_confirm_tween.tween_property(_confirm_ribbon, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
