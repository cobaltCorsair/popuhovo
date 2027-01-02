class_name SchoolLessonModal
extends Control

## Interactive Popushkola Classroom Lesson, Chalkboard Comics & 6-Stamp Пухтестат Modal.
## Connects to EventBus.school_lesson_requested -> open_modal(teacher_id: String = "").
## Supports all 6 canonical teachers (2-question scenario mini-lessons + chalk comic memos)
## AND a full Honor Roll / Пухтестат overview when opened with teacher_id == "" or via the header badge.

const PANEL_SIZE: Vector2 = Vector2(1040.0, 600.0)

const TEX_PUHTESTAT: Texture2D = preload("res://assets/original/icons/icon_puhtestat.png")
const PATH_SCHOOL_BERET: String = "res://assets/original/icons/icon_school_beret.png"
const TEX_RAINBOW_BTN: Texture2D = preload("res://assets/original/icons/icon_rainbow_button.png")
const TEX_STAR_TROPHY: Texture2D = preload("res://assets/original/icons/icon_star_trophy.png")

const TEACHER_ORDER: Array[String] = [
	"chistyushok",
	"travnichok",
	"pirozhochek",
	"veterok",
	"nest_teacher",
	"strict_white_teacher",
]

const TEACHER_SHORT_LABELS: Dictionary = {
	"chistyushok": "Чистюшок",
	"travnichok": "Травничок",
	"pirozhochek": "Пирожочек",
	"veterok": "Ветерок",
	"nest_teacher": "Гнёздышко",
	"strict_white_teacher": "Белый учитель",
}

const TEACHER_FALLBACK_SPECIES: Dictionary = {
	"chistyushok": "mint_popuh",
	"travnichok": "marsh_popuh",
	"pirozhochek": "solar_popuh",
	"veterok": "blueberry_popuh",
	"nest_teacher": "gnezdyuh",
	"strict_white_teacher": "snezhik",
}


class ChalkComicSketch extends Control:
	var teacher_id: String = "chistyushok"
	var is_stamped: bool = false

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(248.0, 74.0)

	func setup(tid: String, stamped: bool) -> void:
		teacher_id = tid
		is_stamped = stamped
		queue_redraw()

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), floorf(w), floorf(h)), col)

	func _draw() -> void:
		var w: float = size.x if size.x > 8.0 else 248.0
		var h: float = size.y if size.y > 8.0 else 74.0
		# Slate chalkboard inner card
		_px(0.0, 0.0, w, h, Color("#183324"))
		_px(2.0, 2.0, w - 4.0, h - 4.0, Color("#20422E"))
		# Faint chalk dust smudges
		_px(12.0, 8.0, w * 0.45, 10.0, Color(0.86, 0.96, 0.88, 0.06))
		_px(w * 0.42, h - 18.0, w * 0.48, 8.0, Color(0.86, 0.96, 0.88, 0.05))
		# Chalk dashed border
		var dash_c := Color(0.95, 0.94, 0.84, 0.25)
		for dx in range(6, int(w) - 8, 10):
			_px(float(dx), 4.0, 6.0, 1.0, dash_c)
			_px(float(dx), h - 5.0, 6.0, 1.0, dash_c)

		var cx: float = floorf(w * 0.5)
		var cy: float = floorf(h * 0.5)
		var cw := Color(0.96, 0.97, 0.90, 0.92)
		var cyel := Color(0.99, 0.88, 0.46, 0.95)
		var cgrn := Color(0.68, 0.96, 0.72, 0.92)
		var cpnk := Color(0.98, 0.72, 0.74, 0.92)
		var cblu := Color(0.72, 0.91, 1.0, 0.92)

		match teacher_id:
			"chistyushok":
				# Left: fluffy popushok + brush; Right: prickly thorn bush with chalk X
				_px(cx - 86.0, cy - 12.0, 32.0, 10.0, cyel)
				_px(cx - 54.0, cy - 8.0, 18.0, 5.0, cyel)
				for bi in range(6):
					_px(cx - 84.0 + float(bi) * 5.0, cy - 2.0, 3.0, 10.0, cw)
				# Sparkle bubbles
				_px(cx - 18.0, cy - 16.0, 6.0, 6.0, cblu)
				_px(cx - 6.0, cy - 6.0, 4.0, 4.0, cw)
				# Thorn bush + chalk crossed warning
				_px(cx + 26.0, cy - 10.0, 36.0, 22.0, cpnk)
				_px(cx + 20.0, cy - 2.0, 48.0, 6.0, cpnk)
				_px(cx + 42.0, cy - 18.0, 4.0, 36.0, cpnk)
				_px(cx + 68.0, cy - 16.0, 4.0, 14.0, cyel)
				_px(cx + 68.0, cy + 2.0, 4.0, 4.0, cyel)
			"travnichok":
				# Tall waving grass blades + north compass star + clover
				for gi in range(9):
					var gx: float = cx - 86.0 + float(gi) * 14.0
					var gh: float = 20.0 + float((gi * 7) % 18)
					_px(gx, cy + 22.0 - gh, 5.0, gh, cgrn if gi % 2 == 0 else cw)
					_px(gx + 3.0, cy + 18.0 - gh, 5.0, 6.0, cgrn)
				# Glowing compass star on the right
				_px(cx + 58.0, cy - 20.0, 4.0, 32.0, cyel)
				_px(cx + 44.0, cy - 6.0, 32.0, 4.0, cyel)
				_px(cx + 54.0, cy - 10.0, 12.0, 12.0, cw)
			"pirozhochek":
				# Steaming woven pie basket + warning arrow
				_px(cx - 46.0, cy - 2.0, 62.0, 24.0, cyel)
				for rx in range(5):
					_px(cx - 42.0 + float(rx) * 12.0, cy + 2.0, 8.0, 16.0, Color("#20422E"))
					_px(cx - 40.0 + float(rx) * 12.0, cy + 8.0, 6.0, 4.0, cyel)
				# Pie dome + berries + curly steam
				_px(cx - 38.0, cy - 14.0, 46.0, 12.0, cpnk)
				_px(cx - 30.0, cy - 18.0, 30.0, 5.0, cyel)
				for si in range(3):
					var sx: float = cx - 28.0 + float(si) * 16.0
					_px(sx, cy - 29.0, 3.0, 9.0, cw)
					_px(sx + 3.0, cy - 26.0, 3.0, 5.0, cw)
				# Little chef hat icon to the right
				_px(cx + 34.0, cy - 14.0, 26.0, 16.0, cw)
				_px(cx + 38.0, cy + 2.0, 18.0, 10.0, cw)
				_px(cx + 38.0, cy + 6.0, 18.0, 2.0, cyel)
			"veterok":
				# Outstretched wing + flowing warm air currents
				_px(cx - 72.0, cy - 12.0, 44.0, 7.0, cblu)
				_px(cx - 62.0, cy - 4.0, 48.0, 7.0, cblu)
				_px(cx - 50.0, cy + 4.0, 42.0, 7.0, cw)
				_px(cx - 36.0, cy + 12.0, 30.0, 6.0, cw)
				# Swirl wind streams
				_px(cx + 12.0, cy - 16.0, 52.0, 3.0, cw)
				_px(cx + 58.0, cy - 22.0, 8.0, 8.0, cw)
				_px(cx + 18.0, cy - 2.0, 64.0, 3.0, cblu)
				_px(cx + 74.0, cy - 8.0, 8.0, 8.0, cblu)
				_px(cx + 10.0, cy + 12.0, 48.0, 3.0, cyel)
			"nest_teacher":
				# Braided twig nest with fluffy pillows & lavender sprig
				_px(cx - 54.0, cy + 2.0, 84.0, 20.0, cyel)
				_px(cx - 46.0, cy + 8.0, 68.0, 16.0, cyel)
				for ni in range(6):
					_px(cx - 46.0 + float(ni) * 12.0, cy + 10.0, 6.0, 3.0, Color("#20422E"))
				# Moss lining + plump podUhi pillows
				_px(cx - 42.0, cy - 4.0, 60.0, 8.0, cgrn)
				_px(cx - 34.0, cy - 14.0, 24.0, 12.0, cw)
				_px(cx - 6.0, cy - 12.0, 24.0, 10.0, cpnk)
				# Lavender star sprig
				_px(cx + 46.0, cy - 18.0, 4.0, 34.0, cgrn)
				_px(cx + 42.0, cy - 22.0, 12.0, 10.0, cpnk)
			"strict_white_teacher":
				# Wooden dough bowl + giant mushrooming yeast dough cloud + "!!"
				_px(cx - 46.0, cy + 6.0, 68.0, 18.0, cyel)
				_px(cx - 40.0, cy + 12.0, 56.0, 10.0, Color("#20422E"))
				_px(cx - 38.0, cy + 14.0, 52.0, 6.0, cyel)
				# Giant puffed rising dough cloud
				_px(cx - 54.0, cy - 12.0, 84.0, 20.0, cw)
				_px(cx - 42.0, cy - 22.0, 60.0, 14.0, cw)
				_px(cx - 24.0, cy - 28.0, 24.0, 8.0, cw)
				# Double exclamation mark
				_px(cx + 46.0, cy - 20.0, 5.0, 22.0, cpnk)
				_px(cx + 46.0, cy + 6.0, 5.0, 5.0, cpnk)
				_px(cx + 58.0, cy - 20.0, 5.0, 22.0, cyel)
				_px(cx + 58.0, cy + 6.0, 5.0, 5.0, cyel)

		# Small corner wax seal check if already stamped
		if is_stamped:
			_px(w - 22.0, 6.0, 16.0, 16.0, Color("#E7B83C"))
			_px(w - 20.0, 8.0, 12.0, 12.0, Color("#2E8E50"))
			_px(w - 17.0, 13.0, 2.0, 4.0, Color("#FFFBF0"))
			_px(w - 15.0, 15.0, 2.0, 2.0, Color("#FFFBF0"))
			_px(w - 13.0, 11.0, 2.0, 5.0, Color("#FFFBF0"))


class StampMedallion extends Control:
	var teacher_id: String = ""
	var is_stamped: bool = false
	var _lbl: Label

	func _init() -> void:
		custom_minimum_size = Vector2(26.0, 26.0)
		size = Vector2(26.0, 26.0)
		mouse_filter = Control.MOUSE_FILTER_PASS
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func _ready() -> void:
		_lbl = PopuhovoTheme.make_label("★", 12, Color("#6C5236"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
		_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
		_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_lbl)
		set_stamped(is_stamped)

	func set_stamped(done: bool) -> void:
		is_stamped = done
		if _lbl != null:
			_lbl.text = "✓" if done else "★"
			_lbl.add_theme_color_override("font_color", Color("#FFFDF2") if done else Color("#806343"))
		queue_redraw()

	func _draw() -> void:
		var c: Vector2 = size * 0.5
		if is_stamped:
			draw_circle(c, 12.0, Color("#4D2B14"))
			draw_circle(c, 10.6, Color("#F2C242"))
			draw_circle(c, 8.2, Color("#2E8D4F"))
		else:
			draw_circle(c, 11.5, Color("#4D3520"))
			draw_circle(c, 9.8, Color("#C6AD86"))
			draw_circle(c, 7.6, Color("#DFCEAE"))


var _why_banner: PanelContainer
var _panel: PanelContainer
var _stamp_count_lbl: Label
var _medallions: Array[StampMedallion] = []
var _overview_btn: Button
var _tab_buttons: Dictionary = {}  # teacher_id -> Button

# Two main content views: Teacher Lesson Stage vs Full Пухтестат Honor Board Overview
var _lesson_stage: HBoxContainer
var _overview_stage: VBoxContainer
var _overview_scroll: ScrollContainer
var _overview_grid: GridContainer
var _overview_diploma_box: PanelContainer

# Left panel widgets (300px)
var _portrait_tex: TextureRect
var _portrait_fallback: AnimatedPopushokPortrait
var _teacher_name_lbl: Label
var _teacher_title_lbl: Label
var _chalk_sketch: ChalkComicSketch
var _rule_motto_lbl: Label
var _comic_note_lbl: Label
var _stamp_status_panel: PanelContainer
var _stamp_status_lbl: Label

# Right panel widgets (expand)
var _right_scroll: ScrollContainer
var _intro_lbl: Label
var _progress_lbl: Label
var _question_lbl: Label
var _choice_buttons: Array[Button] = []
var _feedback_panel: PanelContainer
var _feedback_lbl: Label
var _next_action_btn: Button
var _complete_box: PanelContainer
var _complete_title_lbl: Label
var _complete_desc_lbl: Label
var _next_teacher_btn: Button
var _retry_lesson_btn: Button
var _diploma_ribbon: PanelContainer
var _diploma_ribbon_lbl: Label

# Lesson state
var _showing_overview: bool = false
var _active_teacher_id: String = ""
var _active_teacher: Dictionary = {}
var _active_questions: Array[Dictionary] = []
var _question_idx: int = 0
var _question_solved: bool = false
var _lesson_finished: bool = false
var _last_completion_res: Dictionary = {}
var _beret_tex_cache: Texture2D


static func _load_texture_safe(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if ResourceLoader.exists(path):
		var loaded: Resource = load(path)
		if loaded is Texture2D:
			return loaded as Texture2D
	var abs_path: String = ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_path):
		var img := Image.new()
		if img.load(abs_path) == OK:
			return ImageTexture.create_from_image(img)
	return null


func _get_beret_texture() -> Texture2D:
	if _beret_tex_cache == null:
		_beret_tex_cache = _load_texture_safe(PATH_SCHOOL_BERET)
		if _beret_tex_cache == null:
			_beret_tex_cache = TEX_STAR_TROPHY
	return _beret_tex_cache


func _ready() -> void:
	visible = false
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()

	EventBus.school_lesson_requested.connect(_on_school_lesson_requested)
	EventBus.school_stamp_earned.connect(_on_school_stamp_earned)
	EventBus.return_to_title_requested.connect(close_modal)
	EventBus.game_loaded.connect(close_modal)


func _exit_tree() -> void:
	if EventBus.school_lesson_requested.is_connected(_on_school_lesson_requested):
		EventBus.school_lesson_requested.disconnect(_on_school_lesson_requested)
	if EventBus.school_stamp_earned.is_connected(_on_school_stamp_earned):
		EventBus.school_stamp_earned.disconnect(_on_school_stamp_earned)
	if EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.disconnect(close_modal)
	if EventBus.game_loaded.is_connected(close_modal):
		EventBus.game_loaded.disconnect(close_modal)


func is_modal_open() -> bool:
	return visible


func _on_school_lesson_requested(teacher_id: String) -> void:
	open_modal(teacher_id)


func _on_school_stamp_earned(_teacher_id: String) -> void:
	if visible:
		_refresh_header_and_tabs()
		if _showing_overview:
			_rebuild_overview_board()
		else:
			_refresh_left_stamp_badge()
			_refresh_diploma_ribbon()


func open_modal(teacher_id: String = "") -> void:
	var was_open: bool = visible
	visible = true
	if not was_open:
		AudioSystem.play_page_turn()

	_sync_panel_size()
	PopuhovoTheme.sync_why_tip_banner(_why_banner, "why_school")
	if teacher_id.is_empty():
		show_overview_board()
	else:
		select_teacher(teacher_id)

	PopuhovoTheme.sync_modal_lock(get_parent())
	EventBus.ui_modal_changed.emit(true)


func close_modal() -> void:
	if not visible:
		return
	visible = false
	AudioSystem.play_ui_click()
	PopuhovoTheme.sync_modal_lock(get_parent())


func show_overview_board() -> void:
	_showing_overview = true
	_active_teacher_id = ""
	if _lesson_stage != null:
		_lesson_stage.visible = false
	if _overview_stage != null:
		_overview_stage.visible = true
	_refresh_header_and_tabs()
	_rebuild_overview_board()
	if _overview_scroll != null:
		_overview_scroll.scroll_vertical = 0


func select_teacher(teacher_id: String) -> void:
	var t_data: Dictionary = DataRegistry.get_school_teacher(teacher_id)
	if t_data.is_empty():
		var all_teachers: Array[Dictionary] = DataRegistry.get_school_teachers()
		if all_teachers.is_empty():
			show_overview_board()
			return
		t_data = all_teachers[0]
		teacher_id = str(t_data.get("id", "chistyushok"))

	_showing_overview = false
	_active_teacher_id = teacher_id
	_active_teacher = t_data
	_active_questions.clear()
	var q_raw: Variant = t_data.get("questions", [])
	if typeof(q_raw) == TYPE_ARRAY:
		var prev_c: int = -1
		for q_entry in (q_raw as Array):
			if typeof(q_entry) == TYPE_DICTIONARY:
				var qd: Dictionary = (q_entry as Dictionary).duplicate(true)
				var ch_raw: Array = qd.get("choices", []) as Array
				if ch_raw.size() >= 2:
					var old_c: int = clampi(int(qd.get("correct_idx", 0)), 0, ch_raw.size() - 1)
					var idxs: Array[int] = []
					for ci in range(ch_raw.size()):
						idxs.append(ci)
					idxs.shuffle()
					var new_c: int = idxs.find(old_c)
					if prev_c >= 0 and new_c == prev_c and idxs.size() >= 2:
						var sw: int = (new_c + 1) % idxs.size()
						var tmp: int = idxs[new_c]
						idxs[new_c] = idxs[sw]
						idxs[sw] = tmp
						new_c = sw
					var new_ch: Array = []
					for oi: int in idxs:
						new_ch.append(ch_raw[oi])
					qd["choices"] = new_ch
					qd["correct_idx"] = new_c
					prev_c = new_c
				_active_questions.append(qd)

	_question_idx = 0
	_question_solved = false
	_lesson_finished = false
	_last_completion_res = {}

	if _overview_stage != null:
		_overview_stage.visible = false
	if _lesson_stage != null:
		_lesson_stage.visible = true

	_refresh_header_and_tabs()
	_refresh_left_teacher_panel()
	_refresh_right_question_panel()
	if _right_scroll != null:
		_right_scroll.scroll_vertical = 0


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("toggle_pause"):
		get_viewport().set_input_as_handled()
		close_modal()
		return
	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_ESCAPE:
				get_viewport().set_input_as_handled()
				close_modal()
				return
			if not _showing_overview:
				if not _lesson_finished and not _question_solved:
					if ke.keycode == KEY_1 or ke.keycode == KEY_KP_1:
						get_viewport().set_input_as_handled()
						_on_choice_pressed(0)
						return
					elif ke.keycode == KEY_2 or ke.keycode == KEY_KP_2:
						get_viewport().set_input_as_handled()
						_on_choice_pressed(1)
						return
					elif ke.keycode == KEY_3 or ke.keycode == KEY_KP_3:
						get_viewport().set_input_as_handled()
						_on_choice_pressed(2)
						return
				elif _question_solved and not _lesson_finished and _next_action_btn != null and _next_action_btn.visible:
					if ke.keycode == KEY_ENTER or ke.keycode == KEY_KP_ENTER or ke.keycode == KEY_SPACE:
						get_viewport().set_input_as_handled()
						_on_next_action_pressed()
						return


func _sync_panel_size() -> void:
	if _panel == null:
		return
	var vp: Vector2 = get_viewport_rect().size
	var target_w: float = minf(PANEL_SIZE.x, maxf(760.0, vp.x - 48.0))
	var target_h: float = minf(PANEL_SIZE.y, maxf(500.0, vp.y - 44.0))
	_panel.custom_minimum_size = Vector2(target_w, target_h)
	_panel.size = Vector2(target_w, target_h)


# ==============================================================================
# UI CONSTRUCTION
# ==============================================================================

func _build_ui() -> void:
	# Warm dusk backdrop
	var scrim := ColorRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.08, 0.05, 0.04, 0.68)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	# Main Journal Spread Frame (1040x600)
	_panel = PanelContainer.new()
	_panel.custom_minimum_size = PANEL_SIZE
	_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(32, 26))
	center.add_child(_panel)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 10)
	_panel.add_child(root_vbox)

	# ── 1. Top Header Bar ──
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	root_vbox.add_child(header)

	_why_banner = PopuhovoTheme.make_why_tip_banner(
		"why_school",
		"Школа Попухово",
		"Занятия у учителей приносят печати в Пухтестат, опыт для серебряной короны и открывают новые секреты деревни."
	)
	root_vbox.add_child(_why_banner)

	var icon_rect := TextureRect.new()
	icon_rect.texture = TEX_PUHTESTAT
	icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon_rect.custom_minimum_size = Vector2(32.0, 32.0)
	icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(icon_rect)

	var title_lbl := PopuhovoTheme.make_label("Школа попушков · Уроки и Пухтестат", 22, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true, false)
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title_lbl)

	# Stamp Counter + 6 Visual Medallions pill
	var stamp_box := PanelContainer.new()
	stamp_box.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stamp_box.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 5))
	header.add_child(stamp_box)

	var stamp_row := HBoxContainer.new()
	stamp_row.add_theme_constant_override("separation", 6)
	stamp_box.add_child(stamp_row)

	_stamp_count_lbl = PopuhovoTheme.make_label("Печатей: 0 / 6", 14, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	stamp_row.add_child(_stamp_count_lbl)

	_medallions.clear()
	for tid: String in TEACHER_ORDER:
		var med := StampMedallion.new()
		med.teacher_id = tid
		var td: Dictionary = DataRegistry.get_school_teacher(tid)
		med.tooltip_text = "%s — %s" % [str(td.get("name", tid)), str(td.get("stamp_name", "Печать"))]
		med.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton:
				var mb := ev as InputEventMouseButton
				if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
					AudioSystem.play_ui_click()
					select_teacher(tid)
		)
		stamp_row.add_child(med)
		_medallions.append(med)

	_overview_btn = PopuhovoTheme.make_hud_pill_button("Пухтестат", "res://assets/original/icons/icon_puhtestat.png", 13, Vector2(104.0, 36.0), true, 8)
	_overview_btn.pressed.connect(func() -> void: show_overview_board())
	header.add_child(_overview_btn)

	var close_btn := PopuhovoTheme.make_hud_pill_button("✕ [Esc]", "", 13, Vector2(82.0, 36.0), true, 10)
	close_btn.pressed.connect(close_modal)
	header.add_child(close_btn)

	# ── 2. Top Teacher Selector Strip (6 compact carved-wood tabs) ──
	var tab_strip := HBoxContainer.new()
	tab_strip.add_theme_constant_override("separation", 6)
	root_vbox.add_child(tab_strip)

	_tab_buttons.clear()
	for tid: String in TEACHER_ORDER:
		var short_name: String = str(TEACHER_SHORT_LABELS.get(tid, tid))
		var tbtn := Button.new()
		tbtn.text = "★ " + short_name
		tbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tbtn.custom_minimum_size = Vector2(0.0, 36.0)
		tbtn.focus_mode = Control.FOCUS_NONE
		tbtn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tbtn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		tbtn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
		tbtn.add_theme_font_size_override("font_size", 14)
		var captured_id: String = tid
		tbtn.pressed.connect(func() -> void:
			AudioSystem.play_ui_click()
			select_teacher(captured_id)
		)
		tab_strip.add_child(tbtn)
		_tab_buttons[tid] = tbtn

	# Subtle divider line
	var div := ColorRect.new()
	div.custom_minimum_size = Vector2(0.0, 2.0)
	div.color = Color(0.55, 0.36, 0.19, 0.45)
	div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_vbox.add_child(div)

	# ── 3A. Main Teacher Chalkboard & Lesson Stage ──
	_lesson_stage = HBoxContainer.new()
	_lesson_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lesson_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_lesson_stage.add_theme_constant_override("separation", 16)
	root_vbox.add_child(_lesson_stage)

	_build_left_teacher_panel()
	_build_right_lesson_panel()

	# ── 3B. Full Пухтестат & Chalkboard Honor Roll Overview ──
	_build_overview_stage(root_vbox)


func _build_left_teacher_panel() -> void:
	var left_col := VBoxContainer.new()
	left_col.custom_minimum_size = Vector2(300.0, 0.0)
	left_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_col.add_theme_constant_override("separation", 8)
	_lesson_stage.add_child(left_col)

	# Portrait + Name/Title top card
	var portrait_card := PanelContainer.new()
	portrait_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var pc_sb := StyleBoxFlat.new()
	pc_sb.bg_color = Color("#F5E6C4")
	pc_sb.border_color = Color("#9F6B36")
	pc_sb.set_border_width_all(2)
	pc_sb.set_corner_radius_all(8)
	pc_sb.content_margin_left = 10
	pc_sb.content_margin_right = 10
	pc_sb.content_margin_top = 8
	pc_sb.content_margin_bottom = 8
	portrait_card.add_theme_stylebox_override("panel", pc_sb)
	left_col.add_child(portrait_card)

	var p_hbox := HBoxContainer.new()
	p_hbox.add_theme_constant_override("separation", 10)
	portrait_card.add_child(p_hbox)

	# Golden-wood frame around 96x96 teacher portrait
	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(98.0, 98.0)
	frame.clip_contents = true
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var f_sb := StyleBoxFlat.new()
	f_sb.bg_color = Color("#342113")
	f_sb.border_color = Color("#E8B944")
	f_sb.set_border_width_all(3)
	f_sb.set_corner_radius_all(8)
	f_sb.content_margin_left = 3
	f_sb.content_margin_right = 3
	f_sb.content_margin_top = 3
	f_sb.content_margin_bottom = 3
	frame.add_theme_stylebox_override("panel", f_sb)
	p_hbox.add_child(frame)

	var frame_stack := CenterContainer.new()
	frame_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame_stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frame.add_child(frame_stack)

	_portrait_tex = TextureRect.new()
	_portrait_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_portrait_tex.custom_minimum_size = Vector2(88.0, 88.0)
	_portrait_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	frame_stack.add_child(_portrait_tex)

	_portrait_fallback = PopuhovoTheme.make_popushok_portrait("mint_popuh", "", 1, false)
	_portrait_fallback.visible = false
	frame_stack.add_child(_portrait_fallback)

	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_col.add_theme_constant_override("separation", 4)
	p_hbox.add_child(title_col)

	_teacher_name_lbl = PopuhovoTheme.make_label("", 17, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true, false)
	_teacher_name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_col.add_child(_teacher_name_lbl)

	_teacher_title_lbl = PopuhovoTheme.make_label("", 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, false)
	_teacher_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_col.add_child(_teacher_title_lbl)

	# Green Slate Chalkboard Box (chalk sketch + rule_motto + comic_note)
	var slate_box := PanelContainer.new()
	slate_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var slate_sb := StyleBoxFlat.new()
	slate_sb.bg_color = Color("#1F422E")
	slate_sb.border_color = Color("#875329")
	slate_sb.set_border_width_all(4)
	slate_sb.set_corner_radius_all(8)
	slate_sb.content_margin_left = 10
	slate_sb.content_margin_right = 10
	slate_sb.content_margin_top = 8
	slate_sb.content_margin_bottom = 8
	slate_box.add_theme_stylebox_override("panel", slate_sb)
	left_col.add_child(slate_box)

	var slate_scroll := ScrollContainer.new()
	slate_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slate_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	slate_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	slate_box.add_child(slate_scroll)

	var slate_inner := VBoxContainer.new()
	slate_inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slate_inner.add_theme_constant_override("separation", 6)
	PopuhovoTheme.add_scroll_child(slate_scroll, slate_inner, 6)

	var chalk_hdr := PopuhovoTheme.make_label("✦ Школьная памятка на доске", 12, Color("#B9E8BE"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	slate_inner.add_child(chalk_hdr)

	_chalk_sketch = ChalkComicSketch.new()
	_chalk_sketch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slate_inner.add_child(_chalk_sketch)

	_rule_motto_lbl = PopuhovoTheme.make_label("", 14, Color("#FFF4C2"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_rule_motto_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	slate_inner.add_child(_rule_motto_lbl)

	_comic_note_lbl = PopuhovoTheme.make_label("", 13, Color("#E3F2E2"), HORIZONTAL_ALIGNMENT_LEFT, false, false)
	_comic_note_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	slate_inner.add_child(_comic_note_lbl)

	# Bottom Stamp Status Pill
	_stamp_status_panel = PanelContainer.new()
	_stamp_status_panel.custom_minimum_size = Vector2(0.0, 38.0)
	left_col.add_child(_stamp_status_panel)

	_stamp_status_lbl = PopuhovoTheme.make_label("", 14, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_stamp_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_stamp_status_panel.add_child(_stamp_status_lbl)


func _build_right_lesson_panel() -> void:
	_right_scroll = ScrollContainer.new()
	_right_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_right_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_right_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_lesson_stage.add_child(_right_scroll)

	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 10)
	PopuhovoTheme.add_scroll_child(_right_scroll, right_col, 10)

	# Teacher's warm lesson_intro speech box
	var intro_box := PanelContainer.new()
	var intro_sb := StyleBoxFlat.new()
	intro_sb.bg_color = Color("#FCF4DF")
	intro_sb.border_color = Color("#B58044")
	intro_sb.set_border_width_all(2)
	intro_sb.set_corner_radius_all(8)
	intro_sb.content_margin_left = 14
	intro_sb.content_margin_right = 14
	intro_sb.content_margin_top = 10
	intro_sb.content_margin_bottom = 10
	intro_box.add_theme_stylebox_override("panel", intro_sb)
	right_col.add_child(intro_box)

	_intro_lbl = PopuhovoTheme.make_label("", 15, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, false)
	_intro_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro_box.add_child(_intro_lbl)

	# Question Card
	var quiz_box := PanelContainer.new()
	var quiz_sb := StyleBoxFlat.new()
	quiz_sb.bg_color = Color("#F5E7C8")
	quiz_sb.border_color = Color("#9B6834")
	quiz_sb.set_border_width_all(2)
	quiz_sb.set_corner_radius_all(8)
	quiz_sb.content_margin_left = 14
	quiz_sb.content_margin_right = 14
	quiz_sb.content_margin_top = 10
	quiz_sb.content_margin_bottom = 12
	quiz_box.add_theme_stylebox_override("panel", quiz_sb)
	right_col.add_child(quiz_box)

	var quiz_v := VBoxContainer.new()
	quiz_v.add_theme_constant_override("separation", 8)
	quiz_box.add_child(quiz_v)

	_progress_lbl = PopuhovoTheme.make_label("Вопрос 1 из 2 · [1] / [2] / [3]", 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	quiz_v.add_child(_progress_lbl)

	_question_lbl = PopuhovoTheme.make_label("", 17, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_question_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quiz_v.add_child(_question_lbl)

	# 3 Clickable Woodland Choice Buttons (keys 1 / 2 / 3)
	_choice_buttons.clear()
	for ci in range(3):
		var cbtn := Button.new()
		cbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cbtn.custom_minimum_size = Vector2(0.0, 48.0)
		cbtn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		cbtn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cbtn.focus_mode = Control.FOCUS_NONE
		cbtn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		cbtn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		cbtn.add_theme_font_override("font", PopuhovoTheme.get_body_font())
		cbtn.add_theme_font_size_override("font_size", 15)
		cbtn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
		cbtn.add_theme_color_override("font_hover_color", Color("#1C0C04"))
		cbtn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
		cbtn.add_theme_color_override("font_disabled_color", Color(0.35, 0.25, 0.16, 0.72))
		_apply_choice_button_state(cbtn, "normal")
		var idx_cap: int = ci
		cbtn.pressed.connect(func() -> void: _on_choice_pressed(idx_cap))
		quiz_v.add_child(cbtn)
		_choice_buttons.append(cbtn)

	# Teacher Immediate Feedback Box
	_feedback_panel = PanelContainer.new()
	_feedback_panel.visible = false
	quiz_v.add_child(_feedback_panel)

	_feedback_lbl = PopuhovoTheme.make_label("", 15, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, false)
	_feedback_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_feedback_panel.add_child(_feedback_lbl)

	# Next Question / Claim Stamp Button
	var action_row := HBoxContainer.new()
	action_row.alignment = BoxContainer.ALIGNMENT_END
	quiz_v.add_child(action_row)

	_next_action_btn = PopuhovoTheme.make_button("Следующий вопрос ▸", "", 16, Vector2(220.0, 46.0), 22, false)
	_next_action_btn.visible = false
	_next_action_btn.pressed.connect(_on_next_action_pressed)
	action_row.add_child(_next_action_btn)

	# Lesson Completed Celebration Card
	_complete_box = PanelContainer.new()
	_complete_box.visible = false
	var comp_sb := StyleBoxFlat.new()
	comp_sb.bg_color = Color("#E8F5DF")
	comp_sb.border_color = Color("#3A8C4E")
	comp_sb.set_border_width_all(3)
	comp_sb.set_corner_radius_all(8)
	comp_sb.content_margin_left = 14
	comp_sb.content_margin_right = 14
	comp_sb.content_margin_top = 12
	comp_sb.content_margin_bottom = 12
	_complete_box.add_theme_stylebox_override("panel", comp_sb)
	right_col.add_child(_complete_box)

	var comp_v := VBoxContainer.new()
	comp_v.add_theme_constant_override("separation", 8)
	_complete_box.add_child(comp_v)

	_complete_title_lbl = PopuhovoTheme.make_label("✓ Урок пройден!", 18, Color("#1D562E"), HORIZONTAL_ALIGNMENT_LEFT, true, false)
	_complete_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	comp_v.add_child(_complete_title_lbl)

	_complete_desc_lbl = PopuhovoTheme.make_label("", 15, Color("#243E28"), HORIZONTAL_ALIGNMENT_LEFT, false, false)
	_complete_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	comp_v.add_child(_complete_desc_lbl)

	var comp_btns := HBoxContainer.new()
	comp_btns.add_theme_constant_override("separation", 10)
	comp_v.add_child(comp_btns)

	_next_teacher_btn = PopuhovoTheme.make_button("Следующий учитель ▸", "", 15, Vector2(210.0, 44.0), 18, false)
	_next_teacher_btn.pressed.connect(_on_next_teacher_pressed)
	comp_btns.add_child(_next_teacher_btn)

	_retry_lesson_btn = PopuhovoTheme.make_hud_pill_button("Пройти ещё раз", "", 14, Vector2(144.0, 42.0), false, 12)
	_retry_lesson_btn.pressed.connect(func() -> void: select_teacher(_active_teacher_id))
	comp_btns.add_child(_retry_lesson_btn)

	# Festive 6/6 Golden Diploma Ribbon (visible when 6/6 stamps earned!)
	_diploma_ribbon = _make_diploma_ribbon_panel()
	right_col.add_child(_diploma_ribbon)


func _make_diploma_ribbon_panel() -> PanelContainer:
	var rib := PanelContainer.new()
	rib.visible = false
	var r_sb := StyleBoxFlat.new()
	r_sb.bg_color = Color("#FFF4C9")
	r_sb.border_color = Color("#D99B26")
	r_sb.set_border_width_all(3)
	r_sb.set_corner_radius_all(8)
	r_sb.content_margin_left = 14
	r_sb.content_margin_right = 14
	r_sb.content_margin_top = 10
	r_sb.content_margin_bottom = 10
	rib.add_theme_stylebox_override("panel", r_sb)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	rib.add_child(h)

	var scroll_ico := TextureRect.new()
	scroll_ico.texture = TEX_PUHTESTAT
	scroll_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	scroll_ico.custom_minimum_size = Vector2(36.0, 36.0)
	scroll_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scroll_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	scroll_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(scroll_ico)

	var lbl := PopuhovoTheme.make_label(
		"★ Золотой Пухтестат с отличием! Открыт Школьный берет Отличника!",
		16,
		Color("#5E3407"),
		HORIZONTAL_ALIGNMENT_LEFT,
		true,
		false
	)
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	h.add_child(lbl)
	_diploma_ribbon_lbl = lbl

	var beret_ico := TextureRect.new()
	beret_ico.texture = _get_beret_texture()
	beret_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	beret_ico.custom_minimum_size = Vector2(42.0, 42.0)
	beret_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	beret_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	beret_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(beret_ico)

	return rib


func _build_overview_stage(parent_vbox: VBoxContainer) -> void:
	_overview_stage = VBoxContainer.new()
	_overview_stage.visible = false
	_overview_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_overview_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_overview_stage.add_theme_constant_override("separation", 10)
	parent_vbox.add_child(_overview_stage)

	var top_banner := PanelContainer.new()
	var tb_sb := StyleBoxFlat.new()
	tb_sb.bg_color = Color("#1F422E")
	tb_sb.border_color = Color("#8D582E")
	tb_sb.set_border_width_all(3)
	tb_sb.set_corner_radius_all(8)
	tb_sb.content_margin_left = 14
	tb_sb.content_margin_right = 14
	tb_sb.content_margin_top = 8
	tb_sb.content_margin_bottom = 8
	top_banner.add_theme_stylebox_override("panel", tb_sb)
	_overview_stage.add_child(top_banner)

	var tb_lbl := PopuhovoTheme.make_label(
		"✦ Доска Почёта и памятки Школы попушков — собери все 6 печатей учителей, чтобы получить Золотой Пухтестат и Школьный берет Отличника!",
		14,
		Color("#FFF4C9"),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	tb_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	top_banner.add_child(tb_lbl)

	_overview_diploma_box = PanelContainer.new()
	_overview_diploma_box.visible = false
	var od_sb := StyleBoxFlat.new()
	od_sb.bg_color = Color("#FFF4C9")
	od_sb.border_color = Color("#D99B26")
	od_sb.set_border_width_all(3)
	od_sb.set_corner_radius_all(8)
	od_sb.content_margin_left = 14
	od_sb.content_margin_right = 14
	od_sb.content_margin_top = 8
	od_sb.content_margin_bottom = 8
	_overview_diploma_box.add_theme_stylebox_override("panel", od_sb)
	_overview_stage.add_child(_overview_diploma_box)

	var od_h := HBoxContainer.new()
	od_h.add_theme_constant_override("separation", 12)
	_overview_diploma_box.add_child(od_h)

	var od_ico := TextureRect.new()
	od_ico.texture = TEX_STAR_TROPHY
	od_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	od_ico.custom_minimum_size = Vector2(32.0, 32.0)
	od_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	od_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	od_h.add_child(od_ico)

	var od_lbl := PopuhovoTheme.make_label(
		"★ Золотой Пухтестат с отличием! Открыт Школьный берет Отличника! (Примерь его в салоне «Пухмух»!)",
		15,
		Color("#5E3407"),
		HORIZONTAL_ALIGNMENT_LEFT,
		true,
		false
	)
	od_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	od_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	od_h.add_child(od_lbl)

	var od_beret := TextureRect.new()
	od_beret.texture = _get_beret_texture()
	od_beret.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	od_beret.custom_minimum_size = Vector2(38.0, 38.0)
	od_beret.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	od_beret.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	od_h.add_child(od_beret)

	_overview_scroll = ScrollContainer.new()
	_overview_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_overview_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_overview_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_overview_stage.add_child(_overview_scroll)

	_overview_grid = GridContainer.new()
	_overview_grid.columns = 3
	_overview_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_overview_grid.add_theme_constant_override("h_separation", 10)
	_overview_grid.add_theme_constant_override("v_separation", 10)
	PopuhovoTheme.add_scroll_child(_overview_scroll, _overview_grid, 10)


# ==============================================================================
# REFRESH & STATE LOGIC
# ==============================================================================

func _refresh_header_and_tabs() -> void:
	var count: int = FluffSystem.get_school_stamp_count()
	var total: int = maxi(6, TEACHER_ORDER.size())
	if _stamp_count_lbl != null:
		_stamp_count_lbl.text = "Печатей: %d / %d" % [count, total]

	for i in range(_medallions.size()):
		var med: StampMedallion = _medallions[i]
		var stamped: bool = bool(FluffSystem.school_stamps.get(med.teacher_id, false))
		med.set_stamped(stamped)

	for tid: String in TEACHER_ORDER:
		var btn_v: Variant = _tab_buttons.get(tid, null)
		if not (btn_v is Button):
			continue
		var btn: Button = btn_v as Button
		var short_name: String = str(TEACHER_SHORT_LABELS.get(tid, tid))
		var stamped: bool = bool(FluffSystem.school_stamps.get(tid, false))
		var active: bool = (not _showing_overview) and (_active_teacher_id == tid)
		btn.text = ("✓ " if stamped else "★ ") + short_name
		_style_teacher_tab_button(btn, active, stamped)


func _style_teacher_tab_button(btn: Button, active: bool, stamped: bool) -> void:
	if active:
		btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_hud_pill_style("ui_hud_pill_normal.png", 6, 4))
		btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_hud_pill_style("ui_hud_pill_hover.png", 6, 4))
		btn.add_theme_stylebox_override("pressed", PopuhovoTheme.make_hud_pill_style("ui_hud_pill_pressed.png", 6, 4))
		btn.add_theme_color_override("font_color", Color("#1F4C2A") if stamped else PopuhovoTheme.INK_DARK)
		btn.add_theme_color_override("font_hover_color", PopuhovoTheme.INK_DARK)
		btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	else:
		btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_normal.png", 6, 4))
		btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_hover.png", 6, 4))
		btn.add_theme_stylebox_override("pressed", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_pressed.png", 6, 4))
		btn.add_theme_color_override("font_color", Color("#A6F0B4") if stamped else PopuhovoTheme.CREAM_LIGHT)
		btn.add_theme_color_override("font_hover_color", PopuhovoTheme.GOLD_ACCENT)
		btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.GOLD_ACCENT)


func _refresh_left_teacher_panel() -> void:
	var tid: String = _active_teacher_id
	var t_name: String = str(_active_teacher.get("name", tid))
	var t_title: String = str(_active_teacher.get("title", ""))
	var p_path: String = str(_active_teacher.get("portrait_path", "res://assets/original/ui/portrait_teacher_%s.png" % tid))
	var motto: String = str(_active_teacher.get("rule_motto", ""))
	var comic_note: String = str(_active_teacher.get("comic_note", ""))
	var stamped: bool = bool(FluffSystem.school_stamps.get(tid, false))

	var p_tex: Texture2D = _load_texture_safe(p_path)
	if p_tex != null:
		_portrait_tex.texture = p_tex
		_portrait_tex.visible = true
		_portrait_fallback.visible = false
	else:
		_portrait_tex.visible = false
		_portrait_fallback.visible = true
		_portrait_fallback.set_species(str(TEACHER_FALLBACK_SPECIES.get(tid, "mint_popuh")), "")

	_teacher_name_lbl.text = t_name
	_teacher_title_lbl.text = t_title
	_chalk_sketch.setup(tid, stamped)
	_rule_motto_lbl.text = "«%s»" % motto
	_comic_note_lbl.text = comic_note
	_refresh_left_stamp_badge()


func _refresh_left_stamp_badge() -> void:
	var tid: String = _active_teacher_id
	var stamped: bool = bool(FluffSystem.school_stamps.get(tid, false))
	var stamp_name: String = str(_active_teacher.get("stamp_name", "Школьная печать"))

	var sb := StyleBoxFlat.new()
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	if stamped:
		sb.bg_color = Color("#266B3B")
		sb.border_color = Color("#EBC148")
		_stamp_status_lbl.text = "✓ Печать получена! · %s" % stamp_name
		_stamp_status_lbl.add_theme_color_override("font_color", Color("#FFF9DF"))
	else:
		sb.bg_color = Color("#5A371C")
		sb.border_color = Color("#C48A45")
		_stamp_status_lbl.text = "★ Пройди урок для печати"
		_stamp_status_lbl.add_theme_color_override("font_color", Color("#FFE8A6"))
	_stamp_status_panel.add_theme_stylebox_override("panel", sb)


func _refresh_right_question_panel() -> void:
	_intro_lbl.text = "«%s»" % str(_active_teacher.get("lesson_intro", ""))
	_complete_box.visible = _lesson_finished
	_refresh_diploma_ribbon()

	if _lesson_finished or _active_questions.is_empty():
		_progress_lbl.text = "✓ Урок завершён!"
		_question_lbl.text = "Все вопросы урока «%s» успешно пройдены!" % str(_active_teacher.get("title", ""))
		for btn: Button in _choice_buttons:
			btn.visible = false
		_feedback_panel.visible = false
		_next_action_btn.visible = false
		return

	var q_total: int = _active_questions.size()
	var q_dict: Dictionary = _active_questions[clampi(_question_idx, 0, q_total - 1)]
	var pip_str: String = ""
	for pi in range(q_total):
		pip_str += "✓ " if pi < _question_idx else ("★ " if pi == _question_idx else "· ")
	_progress_lbl.text = "%s Вопрос %d из %d  (выбор: 1 / 2 / 3)" % [pip_str.strip_edges(), _question_idx + 1, q_total]
	_question_lbl.text = str(q_dict.get("question", ""))

	var choices_raw: Variant = q_dict.get("choices", [])
	var choices: Array = choices_raw as Array if typeof(choices_raw) == TYPE_ARRAY else []
	for ci in range(_choice_buttons.size()):
		var btn: Button = _choice_buttons[ci]
		if ci < choices.size():
			btn.visible = true
			btn.disabled = false
			btn.text = "[%d]  %s" % [ci + 1, str(choices[ci])]
			_apply_choice_button_state(btn, "normal")
		else:
			btn.visible = false

	_question_solved = false
	_feedback_panel.visible = false
	_next_action_btn.visible = false


func _apply_choice_button_state(btn: Button, state_kind: String) -> void:
	match state_kind:
		"right":
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color("#D7F0CE")
			sb.border_color = Color("#348A49")
			sb.set_border_width_all(3)
			sb.set_corner_radius_all(6)
			sb.content_margin_left = 14
			sb.content_margin_right = 14
			sb.content_margin_top = 8
			sb.content_margin_bottom = 8
			btn.add_theme_stylebox_override("normal", sb)
			btn.add_theme_stylebox_override("hover", sb)
			btn.add_theme_stylebox_override("pressed", sb)
			btn.add_theme_stylebox_override("disabled", sb)
			btn.add_theme_color_override("font_disabled_color", Color("#194D25"))
		"wrong":
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color("#F5DEC8")
			sb.border_color = Color("#B8673C")
			sb.set_border_width_all(2)
			sb.set_corner_radius_all(6)
			sb.content_margin_left = 14
			sb.content_margin_right = 14
			sb.content_margin_top = 8
			sb.content_margin_bottom = 8
			btn.add_theme_stylebox_override("normal", sb)
			btn.add_theme_stylebox_override("hover", sb)
			btn.add_theme_stylebox_override("pressed", sb)
			btn.add_theme_stylebox_override("disabled", sb)
			btn.add_theme_color_override("font_disabled_color", Color("#6B3A22"))
		_:
			btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_button_style("ui_btn_normal.png", 18, 8))
			btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_button_style("ui_btn_hover.png", 18, 8))
			btn.add_theme_stylebox_override("pressed", PopuhovoTheme.make_button_style("ui_btn_pressed.png", 18, 8))
			btn.add_theme_stylebox_override("disabled", PopuhovoTheme.make_button_style("ui_btn_disabled.png", 18, 8))
			btn.add_theme_color_override("font_disabled_color", Color(0.36, 0.26, 0.16, 0.72))


func _on_choice_pressed(choice_idx: int) -> void:
	if _lesson_finished or _question_solved or _active_questions.is_empty():
		return
	if choice_idx < 0 or choice_idx >= _choice_buttons.size():
		return
	var btn: Button = _choice_buttons[choice_idx]
	if not btn.visible or btn.disabled:
		return

	var q_dict: Dictionary = _active_questions[clampi(_question_idx, 0, _active_questions.size() - 1)]
	var correct_idx: int = int(q_dict.get("correct_idx", 0))
	var is_right: bool = (choice_idx == correct_idx)

	var fb_sb := StyleBoxFlat.new()
	fb_sb.set_border_width_all(2)
	fb_sb.set_corner_radius_all(6)
	fb_sb.content_margin_left = 12
	fb_sb.content_margin_right = 12
	fb_sb.content_margin_top = 8
	fb_sb.content_margin_bottom = 8

	if is_right:
		_question_solved = true
		for i in range(_choice_buttons.size()):
			_choice_buttons[i].disabled = true
			if i == choice_idx:
				_apply_choice_button_state(_choice_buttons[i], "right")
		fb_sb.bg_color = Color("#E4F5DC")
		fb_sb.border_color = Color("#3D9152")
		_feedback_panel.add_theme_stylebox_override("panel", fb_sb)
		_feedback_lbl.text = "✓ " + str(q_dict.get("right_reply", "Молодец, верно!"))
		_feedback_lbl.add_theme_color_override("font_color", Color("#1C5229"))
		_feedback_panel.visible = true

		var is_last_q: bool = (_question_idx >= _active_questions.size() - 1)
		if is_last_q:
			AudioSystem.play_celebrate_chord()
			var already_stamped: bool = bool(FluffSystem.school_stamps.get(_active_teacher_id, false))
			_next_action_btn.text = "Обновить печать Пухтестата ★" if already_stamped else "Получить печать Пухтестата! ★"
		else:
			AudioSystem.play_berry_pick()
			_next_action_btn.text = "Следующий вопрос ▸"
		_next_action_btn.visible = true
	else:
		btn.disabled = true
		_apply_choice_button_state(btn, "wrong")
		fb_sb.bg_color = Color("#FCEBD6")
		fb_sb.border_color = Color("#C2743B")
		_feedback_panel.add_theme_stylebox_override("panel", fb_sb)
		_feedback_lbl.text = "✦ " + str(q_dict.get("wrong_reply", "Попробуй ещё раз — ты почти угадал!"))
		_feedback_lbl.add_theme_color_override("font_color", Color("#6B3618"))
		_feedback_panel.visible = true
		AudioSystem.play_ui_click()
		AudioSystem.play_popushok_chirp_pitch(350.0)


func _on_next_action_pressed() -> void:
	if not _question_solved:
		return
	if _question_idx < _active_questions.size() - 1:
		_question_idx += 1
		_refresh_right_question_panel()
		if _right_scroll != null:
			_right_scroll.scroll_vertical = 0
		return

	# Complete the teacher's lesson and award the Пухтестат stamp!
	var res: Dictionary = FluffSystem.complete_school_lesson(_active_teacher_id)
	_last_completion_res = res
	_lesson_finished = true

	var beret_unlocked: bool = bool(res.get("beret_unlocked", false))
	if beret_unlocked:
		AudioSystem.play_coronation_fanfare()
	else:
		AudioSystem.play_school_stamp()

	_refresh_header_and_tabs()
	_refresh_left_teacher_panel()
	_refresh_right_question_panel()

	var stamp_name: String = str(res.get("stamp_name", _active_teacher.get("stamp_name", "Школьная печать")))
	var is_new: bool = bool(res.get("is_new", false))
	var rew_btns: int = int(res.get("reward_buttons", 1))
	var stamp_count: int = int(res.get("stamp_count", FluffSystem.get_school_stamp_count()))
	var total_t: int = int(res.get("total_teachers", 6))

	_complete_title_lbl.text = "✓ Получена %s!" % stamp_name if is_new else "✓ Урок закреплён · %s" % stamp_name
	if is_new:
		_complete_desc_lbl.text = "Награда: +%d Радужные пуговки, +2%% к Золотой Короне и +10 пушёности! Собрано печатей Пухтестата: %d из %d." % [rew_btns, stamp_count, total_t]
	else:
		_complete_desc_lbl.text = "Отличное повторение! Награда: +%d Радужная пуговка и +6 пушёности. Собрано печатей: %d из %d." % [rew_btns, stamp_count, total_t]

	var next_tid: String = _find_next_unstamped_teacher(_active_teacher_id)
	if next_tid.is_empty():
		_next_teacher_btn.text = "Открыть Доску Пухтестата ★"
	else:
		var next_name: String = str(TEACHER_SHORT_LABELS.get(next_tid, next_tid))
		_next_teacher_btn.text = "К учителю: %s ▸" % next_name
	_complete_box.visible = true
	_refresh_diploma_ribbon()


func _find_next_unstamped_teacher(current_id: String) -> String:
	var start_idx: int = TEACHER_ORDER.find(current_id)
	for step in range(1, TEACHER_ORDER.size() + 1):
		var cand: String = TEACHER_ORDER[(start_idx + step) % TEACHER_ORDER.size()]
		if not bool(FluffSystem.school_stamps.get(cand, false)):
			return cand
	return ""


func _on_next_teacher_pressed() -> void:
	var next_tid: String = _find_next_unstamped_teacher(_active_teacher_id)
	if next_tid.is_empty():
		show_overview_board()
	else:
		select_teacher(next_tid)


func _refresh_diploma_ribbon() -> void:
	var count: int = FluffSystem.get_school_stamp_count()
	var total: int = maxi(6, TEACHER_ORDER.size())
	var honor_done: bool = count >= total
	if _diploma_ribbon != null:
		_diploma_ribbon.visible = honor_done


func _rebuild_overview_board() -> void:
	if _overview_grid == null:
		return
	for ch in _overview_grid.get_children():
		_overview_grid.remove_child(ch)
		ch.queue_free()

	var count: int = FluffSystem.get_school_stamp_count()
	var total: int = maxi(6, TEACHER_ORDER.size())
	if _overview_diploma_box != null:
		_overview_diploma_box.visible = (count >= total)

	for tid: String in TEACHER_ORDER:
		var td: Dictionary = DataRegistry.get_school_teacher(tid)
		if td.is_empty():
			continue
		var stamped: bool = bool(FluffSystem.school_stamps.get(tid, false))

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var csb := StyleBoxFlat.new()
		csb.bg_color = Color("#1F422E") if stamped else Color("#243E30")
		csb.border_color = Color("#E8B944") if stamped else Color("#7C502B")
		csb.set_border_width_all(3 if stamped else 2)
		csb.set_corner_radius_all(8)
		csb.content_margin_left = 10
		csb.content_margin_right = 10
		csb.content_margin_top = 8
		csb.content_margin_bottom = 8
		card.add_theme_stylebox_override("panel", csb)
		_overview_grid.add_child(card)

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 6)
		card.add_child(cv)

		# Portrait + Teacher Name header
		var chdr := HBoxContainer.new()
		chdr.add_theme_constant_override("separation", 8)
		cv.add_child(chdr)

		var p_path: String = str(td.get("portrait_path", "res://assets/original/ui/portrait_teacher_%s.png" % tid))
		var p_ico := TextureRect.new()
		p_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		p_ico.custom_minimum_size = Vector2(46.0, 46.0)
		p_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		p_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var p_tex_ov: Texture2D = _load_texture_safe(p_path)
		if p_tex_ov != null:
			p_ico.texture = p_tex_ov
		chdr.add_child(p_ico)

		var nbox := VBoxContainer.new()
		nbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nbox.add_theme_constant_override("separation", 2)
		chdr.add_child(nbox)

		var nlbl := PopuhovoTheme.make_label(
			("%s %s" % ["✓" if stamped else "★", str(td.get("name", tid))]),
			14,
			Color("#FFEFA8") if stamped else Color("#FFF6E0"),
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			true
		)
		nlbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nbox.add_child(nlbl)

		var slbl := PopuhovoTheme.make_label(
			str(td.get("stamp_name", "Школьная печать")),
			12,
			Color("#A8E8B4") if stamped else Color("#C8D8C6"),
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			false
		)
		slbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nbox.add_child(slbl)

		# Chalk comic reminder sketch
		var sk := ChalkComicSketch.new()
		sk.custom_minimum_size = Vector2(220.0, 62.0)
		sk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sk.setup(tid, stamped)
		cv.add_child(sk)

		var motto_lbl := PopuhovoTheme.make_label("«%s»" % str(td.get("rule_motto", "")), 12, Color("#FFF3C4"), HORIZONTAL_ALIGNMENT_LEFT, false, false)
		motto_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cv.add_child(motto_lbl)

		var go_btn := PopuhovoTheme.make_hud_pill_button(
			"Повторить урок ▸" if stamped else "Пройти урок ★",
			"",
			13,
			Vector2(0.0, 34.0),
			not stamped,
			10
		)
		go_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var cap_tid: String = tid
		go_btn.pressed.connect(func() -> void: select_teacher(cap_tid))
		cv.add_child(go_btn)
