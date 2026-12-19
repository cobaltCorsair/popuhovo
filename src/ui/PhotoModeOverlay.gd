class_name PhotoModeOverlay
extends Control

## Fairytale Photo Mode Overlay ([P]) with live storybook frames, Camera2D zoom,
## 6 Popushok poses, panel hide toggle ([H]), shutter flash, and PNG capture.

const FRAME_ORDER: Array[String] = [
	"oak_postcard",
	"rainbow_dome",
	"starfall_night",
	"puhsteval",
	"none",
]

const FRAME_TITLES: Dictionary = {
	"oak_postcard": "Дубовая открытка",
	"rainbow_dome": "Радужный купол",
	"starfall_night": "Звездопад",
	"puhsteval": "Пухстеваль",
	"none": "Без рамки",
}

const POSE_SPECS: Array[Dictionary] = [
	{"id": "smile", "title": "Улыбка"},
	{"id": "puff", "title": "Пух!"},
	{"id": "greet", "title": "Привет"},
	{"id": "sing", "title": "Пение"},
	{"id": "sleep", "title": "Дрёма"},
	{"id": "fly", "title": "Полёт"},
]

const ZONE_TITLES: Dictionary = {
	"village": "Деревня Попухово",
	"glade_nest": "Уютное гнёздышко",
	"nest_interior": "Внутри гнёздышка",
	"crystal_shore": "Хрустальный берег",
	"bramble_thicket": "Терновая чаща",
	"magic_marshes": "Волшебные болота",
	"snow_peaks": "Снежные пики",
	"dragon_castle": "Замок Дракона",
	"hozyaiskaya_yard": "Хозяйский двор",
}

const BLOCKING_SIBLINGS: Array[String] = [
	"TitleMenu",
	"JournalModal",
	"DialogueBox",
	"PauseMenu",
	"AlbumModal",
	"SalonWardrobeModal",
	"MinigamesModal",
	"GreenhouseGardenModal",
	"PostboxModal",
	"PuhflixOverlay",
	"SwampMasterModal",
	"DragonCastleModal",
	"WanderingTraderModal",
]


class FrameOverlayCanvas extends Control:
	var frame_id: String = "oak_postcard"
	var zone_title: String = "Деревня Попухово"
	var clock: float = 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw_sparkle(c: Vector2, r: float, col: Color) -> void:
		var cx := floorf(c.x)
		var cy := floorf(c.y)
		var ri := floorf(r)
		draw_rect(Rect2(cx, cy - ri, 1.0, ri * 2.0 + 1.0), col)
		draw_rect(Rect2(cx - ri, cy, ri * 2.0 + 1.0, 1.0), col)

	func _draw() -> void:
		if frame_id == "none":
			return
		var s := size
		if s.x <= 16.0 or s.y <= 16.0:
			return
		var w := s.x
		var h := s.y
		var display_font := PopuhovoTheme.get_display_font()
		var bold_font := PopuhovoTheme.get_bold_font()

		match frame_id:
			"oak_postcard":
				# Carved warm oak border & inner gilt filigree
				draw_rect(Rect2(0.0, 0.0, w, 14.0), Color(0.32, 0.17, 0.08, 0.88))
				draw_rect(Rect2(0.0, h - 14.0, w, 14.0), Color(0.32, 0.17, 0.08, 0.88))
				draw_rect(Rect2(0.0, 0.0, 14.0, h), Color(0.32, 0.17, 0.08, 0.88))
				draw_rect(Rect2(w - 14.0, 0.0, 14.0, h), Color(0.32, 0.17, 0.08, 0.88))
				draw_rect(Rect2(14.0, 14.0, w - 28.0, h - 28.0), Color("d8a454"), false, 3.0)
				draw_rect(Rect2(19.0, 19.0, w - 38.0, h - 38.0), Color(1.0, 0.94, 0.78, 0.45), false, 1.5)

				# Carved oak corners
				for cp: Vector2 in [
					Vector2(20.0, 20.0),
					Vector2(w - 44.0, 20.0),
					Vector2(20.0, h - 44.0),
					Vector2(w - 44.0, h - 44.0),
				]:
					draw_rect(Rect2(cp, Vector2(24.0, 24.0)), Color(0.45, 0.25, 0.11, 0.92))
					draw_rect(Rect2(cp + Vector2(3.0, 3.0), Vector2(18.0, 18.0)), Color("e6b662"), false, 2.0)
					draw_circle(cp + Vector2(12.0, 12.0), 4.0, Color("f6d47e"))

				# Top parchment ribbon «Сказочное Попухово»
				var rib_w := minf(320.0, w * 0.42)
				var rib_x := (w - rib_w) * 0.5
				draw_rect(Rect2(rib_x, 8.0, rib_w, 34.0), Color(0.98, 0.93, 0.82, 0.95))
				draw_rect(Rect2(rib_x, 8.0, rib_w, 34.0), Color("7b4a20"), false, 2.5)
				if display_font != null:
					draw_string(display_font, Vector2(rib_x, 31.0), "«Сказочное Попухово»", HORIZONTAL_ALIGNMENT_CENTER, rib_w, 19, PopuhovoTheme.INK_DARK)

				# Top-right zone postcard stamp (clears both corner ornament and bottom control bar!)
				if bold_font != null:
					var badge_w := minf(240.0, w * 0.34)
					var bx := w - badge_w - 54.0
					var by := 20.0
					draw_rect(Rect2(bx, by, badge_w, 28.0), Color(0.98, 0.94, 0.84, 0.92))
					draw_rect(Rect2(bx, by, badge_w, 28.0), Color("8e5a2b"), false, 2.0)
					draw_string(bold_font, Vector2(bx + 8.0, by + 19.0), zone_title, HORIZONTAL_ALIGNMENT_CENTER, badge_w - 16.0, 14, PopuhovoTheme.INK_DARK)

			"rainbow_dome":
				# Pastel prismatic border glow
				var pastel := [
					Color(1.0, 0.66, 0.82, 0.55),
					Color(1.0, 0.88, 0.54, 0.50),
					Color(0.62, 0.96, 0.82, 0.45),
					Color(0.64, 0.84, 1.0, 0.42),
				]
				for i in range(pastel.size()):
					var off := float(i) * 5.0 + 3.0
					draw_rect(Rect2(off, off, w - off * 2.0, h - off * 2.0), pastel[i], false, 4.0)

				# Floating corner sparkles
				for i in range(12):
					var fi := float(i)
					var corner_idx := i % 4
					var base := Vector2(38.0, 38.0)
					if corner_idx == 1:
						base = Vector2(w - 38.0, 38.0)
					elif corner_idx == 2:
						base = Vector2(38.0, h - 38.0)
					elif corner_idx == 3:
						base = Vector2(w - 38.0, h - 38.0)
					var sp := base + Vector2(cos(clock * 1.4 + fi * 1.7) * 18.0, sin(clock * 1.8 + fi * 2.1) * 14.0)
					var a := 0.45 + 0.50 * (0.5 + 0.5 * sin(clock * 3.0 + fi))
					_draw_sparkle(sp, 4.0 if i % 2 == 0 else 3.0, Color(1.0, 0.96, 0.78, a))

				# Soft pastel bottom caption pill
				if bold_font != null:
					var cap := "✦ %s · Под радужным куполом ✦" % zone_title
					var cw := minf(420.0, w * 0.56)
					var cx := (w - cw) * 0.5
					var cy := h - 48.0
					draw_rect(Rect2(cx, cy, cw, 28.0), Color(0.99, 0.96, 1.0, 0.88))
					draw_rect(Rect2(cx, cy, cw, 28.0), Color(0.86, 0.62, 0.84, 0.92), false, 2.0)
					draw_string(bold_font, Vector2(cx + 8.0, cy + 19.0), cap, HORIZONTAL_ALIGNMENT_CENTER, cw - 16.0, 14, Color(0.28, 0.14, 0.30, 1.0))

			"starfall_night":
				# Deep indigo twilight vignette & starlight border
				draw_rect(Rect2(0.0, 0.0, w, 24.0), Color(0.07, 0.08, 0.24, 0.78))
				draw_rect(Rect2(0.0, h - 24.0, w, 24.0), Color(0.07, 0.08, 0.24, 0.78))
				draw_rect(Rect2(0.0, 0.0, 24.0, h), Color(0.07, 0.08, 0.24, 0.78))
				draw_rect(Rect2(w - 24.0, 0.0, 24.0, h), Color(0.07, 0.08, 0.24, 0.78))
				draw_rect(Rect2(14.0, 14.0, w - 28.0, h - 28.0), Color(0.54, 0.66, 0.98, 0.75), false, 2.0)
				draw_rect(Rect2(20.0, 20.0, w - 40.0, h - 40.0), Color(0.98, 0.88, 0.48, 0.55), false, 1.5)

				# Crescent moon top-left
				var moon_c := Vector2(46.0, 44.0)
				draw_circle(moon_c, 15.0, Color(1.0, 0.94, 0.66, 0.95))
				draw_circle(moon_c + Vector2(6.0, -3.0), 13.0, Color(0.09, 0.11, 0.28, 0.95))

				# Twinkling stars along border
				for i in range(18):
					var fi := float(i)
					var sx := lerpf(78.0, w - 42.0, fi / 17.0)
					var sy := 22.0 if i % 2 == 0 else (h - 22.0)
					var tw := 0.4 + 0.6 * (0.5 + 0.5 * sin(clock * 3.4 + fi * 1.3))
					_draw_sparkle(Vector2(sx, sy), 3.0 if i % 3 == 0 else 2.0, Color(1.0, 0.94, 0.62, tw))

				if bold_font != null:
					var cw := minf(340.0, w * 0.44)
					var cx := (w - cw) * 0.5
					draw_rect(Rect2(cx, 12.0, cw, 26.0), Color(0.10, 0.12, 0.30, 0.88))
					draw_rect(Rect2(cx, 12.0, cw, 26.0), Color(0.98, 0.88, 0.48, 0.72), false, 1.5)
					draw_string(bold_font, Vector2(cx + 8.0, 30.0), "★ Ночь звездопада · %s" % zone_title, HORIZONTAL_ALIGNMENT_CENTER, cw - 16.0, 14, Color(1.0, 0.95, 0.76, 1.0))

			"puhsteval":
				# Festive gold-and-berry border & bunting garlands
				draw_rect(Rect2(8.0, 8.0, w - 16.0, h - 16.0), Color("c4324c"), false, 5.0)
				draw_rect(Rect2(14.0, 14.0, w - 28.0, h - 28.0), Color("f5c542"), false, 2.5)

				var bunting_cols := [
					Color("e84a5f"),
					Color("ffd166"),
					Color("62d99b"),
					Color("73b5ff"),
					Color("f78fb3"),
				]
				var count := 14
				var step_x := (w - 60.0) / float(count)
				for i in range(count):
					var bx := 30.0 + float(i) * step_x
					var sag := sin((float(i) + 0.5) / float(count) * PI) * 14.0
					var top_y := 16.0 + sag
					var mid_x := bx + step_x * 0.5
					var tip_y := top_y + 20.0 + sin(clock * 2.5 + float(i)) * 1.5
					var pts := PackedVector2Array([
						Vector2(bx + 2.0, top_y),
						Vector2(bx + step_x - 2.0, top_y),
						Vector2(mid_x, tip_y),
					])
					draw_colored_polygon(pts, bunting_cols[i % bunting_cols.size()])

				# Floating confetti dots along left/right edges
				for i in range(10):
					var fi := float(i)
					var ex := 24.0 if i % 2 == 0 else (w - 24.0)
					var ey := 56.0 + fi * ((h - 110.0) / 10.0) + sin(clock * 2.0 + fi) * 4.0
					draw_rect(Rect2(ex - 3.0, ey - 3.0, 6.0, 6.0), bunting_cols[(i + 2) % bunting_cols.size()])

				if display_font != null:
					var rw := minf(320.0, w * 0.42)
					var rx := (w - rw) * 0.5
					var ry := h - 50.0
					draw_rect(Rect2(rx, ry, rw, 30.0), Color(0.99, 0.94, 0.80, 0.94))
					draw_rect(Rect2(rx, ry, rw, 30.0), Color("c4324c"), false, 2.0)
					draw_string(display_font, Vector2(rx + 8.0, ry + 21.0), "🎉 Пухстеваль · %s" % zone_title, HORIZONTAL_ALIGNMENT_CENTER, rw - 16.0, 15, PopuhovoTheme.INK_DARK)


var _frame_canvas: FrameOverlayCanvas
var _shutter_flash: ColorRect
var _bar_wrap: Control
var _bottom_bar: PanelContainer
var _show_bar_pill: Button

var _pose_btns: Dictionary = {}
var _frame_btn: Button
var _zoom_slider: HSlider
var _zoom_lbl: Label
var _hide_btn: Button

var _active_pose: String = "smile"
var _active_frame_idx: int = 0
var _zoom_mult: float = 1.0
var _bar_hidden_manual: bool = false
var _is_capturing: bool = false
var _hud_was_visible: bool = true

var _saved_cam: Camera2D
var _saved_base_zoom: Vector2 = Vector2(2.5, 2.5)
var _current_zone_id: String = "village"
var _clock: float = 0.0
var _pose_refresh_cd: float = 0.0
var _photo_companion: NpcPopushok
var _saved_companion_pos: Vector2 = Vector2.ZERO


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()

	EventBus.photo_mode_requested.connect(open_photo_mode)
	EventBus.zone_changed.connect(func(zid: String) -> void:
		if not zid.is_empty():
			_current_zone_id = zid
			if _frame_canvas != null:
				_frame_canvas.zone_title = _get_zone_title(_current_zone_id)
				_frame_canvas.queue_redraw()
	)
	get_viewport().size_changed.connect(_sync_bar_layout)
	resized.connect(_sync_bar_layout)
	call_deferred("_sync_bar_layout")


func open_photo_mode() -> void:
	if visible or _is_blocked():
		return
	visible = true
	_bar_hidden_manual = false
	_current_zone_id = _detect_current_zone()
	_active_pose = "smile"
	_pose_refresh_cd = 0.0

	_saved_cam = get_viewport().get_camera_2d()
	if _saved_cam != null:
		_saved_base_zoom = _saved_cam.zoom
	else:
		_saved_base_zoom = Vector2(2.5, 2.5)
	_zoom_mult = 1.0
	if _zoom_slider != null:
		_zoom_slider.set_value_no_signal(1.0)
	_sync_zoom_label()

	PopuhovoTheme.sync_modal_lock(get_parent())
	EventBus.ui_modal_changed.emit(true)

	var parent := get_parent()
	if parent != null:
		var hud := parent.get_node_or_null("Hud") as Control
		if hud != null:
			_hud_was_visible = hud.visible
			hud.visible = false

	_apply_pose("smile")
	_position_companion_for_photo()
	_sync_controls_ui()
	AudioSystem.play_page_turn()
	call_deferred("_sync_bar_layout")


func close_photo_mode() -> void:
	if not visible:
		return
	_restore_camera_zoom()
	_restore_player_pose()
	visible = false

	var parent := get_parent()
	if parent != null:
		var hud := parent.get_node_or_null("Hud") as Control
		if hud != null:
			hud.visible = _hud_was_visible
	PopuhovoTheme.sync_modal_lock(get_parent())


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		if event.is_action_pressed("photo_mode") and not _is_blocked():
			get_viewport().set_input_as_handled()
			open_photo_mode()
		return

	if event.is_action_pressed("toggle_pause") or event.is_action_pressed("photo_mode"):
		get_viewport().set_input_as_handled()
		close_photo_mode()
	elif event.is_action_pressed("puff"):
		get_viewport().set_input_as_handled()
		capture_photo()
	elif event is InputEventKey:
		var kev := event as InputEventKey
		if kev.pressed and not kev.echo and (kev.physical_keycode == KEY_H or kev.keycode == KEY_H):
			get_viewport().set_input_as_handled()
			_toggle_bar_visibility()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and _zoom_slider != null:
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				get_viewport().set_input_as_handled()
				_zoom_slider.value = clampf(_zoom_slider.value + 0.1, 1.0, 2.2)
			elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				get_viewport().set_input_as_handled()
				_zoom_slider.value = clampf(_zoom_slider.value - 0.1, 1.0, 2.2)


func _is_blocked() -> bool:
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


func _build_ui() -> void:
	_frame_canvas = FrameOverlayCanvas.new()
	_frame_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_frame_canvas)

	_shutter_flash = ColorRect.new()
	_shutter_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shutter_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shutter_flash.color = Color(1.0, 0.99, 0.95, 0.0)
	_shutter_flash.visible = false
	add_child(_shutter_flash)

	_bar_wrap = Control.new()
	_bar_wrap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bar_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bar_wrap)

	_bottom_bar = PanelContainer.new()
	_bottom_bar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_bottom_bar.mouse_filter = Control.MOUSE_FILTER_STOP
	_bottom_bar.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box(34, 28))
	_bar_wrap.add_child(_bottom_bar)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	_bottom_bar.add_child(vbox)

	# Row 1: 6 Pose buttons + Frame Selector
	var row1 := HBoxContainer.new()
	row1.add_theme_constant_override("separation", 6)
	vbox.add_child(row1)

	var pose_tag := PopuhovoTheme.make_label("Поза:", 14, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	pose_tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row1.add_child(pose_tag)

	for pspec in POSE_SPECS:
		var pid := str(pspec["id"])
		var pbtn := _make_bar_btn(str(pspec["title"]), 14, Vector2(88, 38), 16)
		pbtn.pressed.connect(func() -> void: _apply_pose(pid))
		row1.add_child(pbtn)
		_pose_btns[pid] = pbtn

	var r1_sp := Control.new()
	r1_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row1.add_child(r1_sp)

	_frame_btn = _make_bar_btn("Рамка: Дубовая открытка", 14, Vector2(236, 38), 16)
	_frame_btn.pressed.connect(_cycle_frame)
	row1.add_child(_frame_btn)

	# Row 2: Zoom slider + Hide Panel + Capture + Exit
	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 8)
	vbox.add_child(row2)

	_zoom_lbl = PopuhovoTheme.make_label("Зум: 1.0x", 14, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_zoom_lbl.custom_minimum_size = Vector2(78, 0)
	_zoom_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row2.add_child(_zoom_lbl)

	_zoom_slider = HSlider.new()
	_zoom_slider.min_value = 1.0
	_zoom_slider.max_value = 2.2
	_zoom_slider.step = 0.05
	_zoom_slider.value = 1.0
	_zoom_slider.custom_minimum_size = Vector2(150, 24)
	_zoom_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_zoom_slider.focus_mode = Control.FOCUS_NONE
	PopuhovoTheme.style_hslider(_zoom_slider)
	_zoom_slider.value_changed.connect(_on_zoom_changed)
	row2.add_child(_zoom_slider)

	var r2_sp := Control.new()
	r2_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row2.add_child(r2_sp)

	_hide_btn = _make_bar_btn("[H] Скрыть панель", 14, Vector2(168, 38), 16)
	_hide_btn.pressed.connect(_toggle_bar_visibility)
	row2.add_child(_hide_btn)

	var snap_btn := PopuhovoTheme.make_button("📸 Снять кадр [Space]", "", 15, Vector2(228, 40), 28, true)
	snap_btn.pressed.connect(capture_photo)
	row2.add_child(snap_btn)

	var exit_btn := PopuhovoTheme.make_button("✕ [Esc]", "", 15, Vector2(114, 40), 28)
	exit_btn.pressed.connect(close_photo_mode)
	row2.add_child(exit_btn)

	_show_bar_pill = _make_bar_btn("[H] Показать панель", 13, Vector2(174, 38), 16)
	_show_bar_pill.visible = false
	_show_bar_pill.pressed.connect(_toggle_bar_visibility)
	_bar_wrap.add_child(_show_bar_pill)


func _make_bar_btn(text: String, font_size: int, min_size: Vector2, pad_x: int) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = min_size
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color(0.08, 0.03, 0.01, 1.0))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_button_style("ui_btn_compact_normal.png", pad_x, 9, true))
	btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_button_style("ui_btn_compact_hover.png", pad_x, 9, true))
	var p_bar := PopuhovoTheme.make_button_style("ui_btn_compact_pressed.png", pad_x, 9, true)
	p_bar.content_margin_top += 1
	p_bar.content_margin_bottom = maxf(8.0, p_bar.content_margin_bottom - 1.0)
	btn.add_theme_stylebox_override("pressed", p_bar)
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())
	return btn


func _sync_bar_layout() -> void:
	if _bottom_bar == null:
		return
	var vp := get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	_bottom_bar.reset_size()
	var need := _bottom_bar.get_combined_minimum_size()
	var s := clampf(minf((vp.x - 24.0) / maxf(1.0, need.x), (vp.y - 24.0) / maxf(1.0, need.y)), 0.55, 1.0)
	_bottom_bar.size = need
	_bottom_bar.pivot_offset = Vector2(need.x * 0.5, need.y)
	_bottom_bar.scale = Vector2(s, s)
	_bottom_bar.position = Vector2((vp.x - need.x) * 0.5, vp.y - need.y - 16.0)
	if _show_bar_pill != null:
		_show_bar_pill.position = Vector2(28.0, vp.y - 62.0)


func _sync_controls_ui() -> void:
	for pid_k in _pose_btns.keys():
		var pid := str(pid_k)
		var btn: Button = _pose_btns[pid_k]
		if btn != null:
			btn.modulate = Color(1.0, 0.96, 0.72, 1.0) if pid == _active_pose else Color(0.88, 0.84, 0.80, 0.90)
	var frame_id := _get_active_frame_id()
	if _frame_btn != null:
		_frame_btn.text = "Рамка: %s" % str(FRAME_TITLES.get(frame_id, frame_id))
	if _frame_canvas != null:
		_frame_canvas.frame_id = frame_id
		_frame_canvas.zone_title = _get_zone_title(_current_zone_id)
		_frame_canvas.queue_redraw()
	if _bottom_bar != null:
		_bottom_bar.visible = not _bar_hidden_manual
	if _show_bar_pill != null:
		_show_bar_pill.visible = _bar_hidden_manual


func _toggle_bar_visibility() -> void:
	_bar_hidden_manual = not _bar_hidden_manual
	_sync_controls_ui()


func _cycle_frame() -> void:
	_active_frame_idx = (_active_frame_idx + 1) % FRAME_ORDER.size()
	_sync_controls_ui()


func _get_active_frame_id() -> String:
	return FRAME_ORDER[posmod(_active_frame_idx, FRAME_ORDER.size())]


func _on_zoom_changed(val: float) -> void:
	_zoom_mult = clampf(val, 1.0, 2.2)
	_sync_zoom_label()
	if is_instance_valid(_saved_cam):
		_saved_cam.zoom = _saved_base_zoom * _zoom_mult


func _sync_zoom_label() -> void:
	if _zoom_lbl != null:
		_zoom_lbl.text = "Зум: %.2fx" % _zoom_mult


func _restore_camera_zoom() -> void:
	if is_instance_valid(_saved_cam):
		_saved_cam.zoom = _saved_base_zoom
	_saved_cam = null


func _get_active_player() -> PlayerPopushok:
	for p in get_tree().get_nodes_in_group("player"):
		if p != null and p is PlayerPopushok and (p as Node2D).is_visible_in_tree():
			return p as PlayerPopushok
	return null


func _get_active_companion() -> NpcPopushok:
	for c in get_tree().get_nodes_in_group("companions"):
		if c != null and c is NpcPopushok and (c as Node2D).is_visible_in_tree():
			return c as NpcPopushok
	return null


func _position_companion_for_photo() -> void:
	_photo_companion = _get_active_companion()
	var p := _get_active_player()
	if _photo_companion != null and is_instance_valid(_photo_companion) and p != null:
		_saved_companion_pos = _photo_companion.position
		_photo_companion.position = p.position + Vector2(22.0, 2.0)
		if _photo_companion.visual != null:
			_photo_companion.visual.is_moving = false
			_photo_companion.visual.set_facing(-1.0)
		_apply_pose_to_visual(_photo_companion.visual, _active_pose, false)


func _apply_pose_to_visual(vis: PopushokVisual, pose_id: String, with_audio: bool) -> void:
	if vis == null:
		return
	match pose_id:
		"smile":
			vis.set_sleeping(false)
			vis.set_flying(false)
			vis.clear_action()
		"puff":
			vis.set_sleeping(false)
			vis.set_flying(false)
			vis.clear_action()
			vis.trigger_puff(DataRegistry.loc("CHIRP_PUFF") if with_audio else "♥")
			if with_audio:
				AudioSystem.play_chirp("trepuh_state" if FluffSystem.is_trepuh_state() else "player_baby")
		"greet":
			vis.set_sleeping(false)
			vis.set_flying(false)
			vis.play_action("greet", 2.4)
		"sing":
			vis.set_sleeping(false)
			vis.set_flying(false)
			vis.play_action("sing", 2.4)
		"sleep":
			vis.clear_action()
			vis.set_sleeping(true)
		"fly":
			vis.set_sleeping(false)
			vis.clear_action()
			vis.set_flying(true)


func _apply_pose(pose_id: String) -> void:
	_active_pose = pose_id
	_pose_refresh_cd = 2.2
	var p := _get_active_player()
	if p != null and p.visual != null:
		_apply_pose_to_visual(p.visual, pose_id, true)
	var comp := _photo_companion if (_photo_companion != null and is_instance_valid(_photo_companion)) else _get_active_companion()
	if comp != null and comp.visual != null:
		_apply_pose_to_visual(comp.visual, pose_id, false)
	_sync_controls_ui()


func _restore_player_pose() -> void:
	var p := _get_active_player()
	if p != null and p.visual != null:
		p.visual.clear_action()
		p.visual.set_sleeping(p.is_napping or p.is_in_bed)
		p.visual.set_flying(p.is_flying)
	if _photo_companion != null and is_instance_valid(_photo_companion):
		if _photo_companion.visual != null:
			_photo_companion.visual.clear_action()
			_photo_companion.visual.set_sleeping(false)
			_photo_companion.visual.set_flying(p != null and p.is_flying)
		_photo_companion.position = _saved_companion_pos
	_photo_companion = null


func _detect_current_zone() -> String:
	var root := get_tree().root
	if root != null:
		if root.get_node_or_null("Main/DragonCastleScene") != null:
			return "dragon_castle"
		if root.get_node_or_null("Main/CrystalShoreScene") != null:
			return "crystal_shore"
		if root.get_node_or_null("Main/BrambleThicketScene") != null:
			return "bramble_thicket"
		if root.get_node_or_null("Main/MagicMarshesScene") != null:
			return "magic_marshes"
		if root.get_node_or_null("Main/SnowPeaksScene") != null:
			return "snow_peaks"
		if root.get_node_or_null("Main/GladeNestScene") != null:
			return "glade_nest"
		if root.get_node_or_null("Main/NestInteriorScene") != null:
			return "nest_interior"
		if root.get_node_or_null("Main/HozyaiskayaYard") != null:
			return "hozyaiskaya_yard"
		if root.get_node_or_null("Main/PopuhovoVillage") != null or root.get_node_or_null("Main/PopuhovoVillageScene") != null:
			return "village"
	return _current_zone_id


func _get_zone_title(zone_id: String) -> String:
	return str(ZONE_TITLES.get(zone_id, "Деревня Попухово"))


func capture_photo() -> void:
	if _is_capturing or not visible:
		return
	_is_capturing = true

	var prev_bar_vis := _bottom_bar.visible if _bottom_bar != null else false
	var prev_pill_vis := _show_bar_pill.visible if _show_bar_pill != null else false
	if _bottom_bar != null:
		_bottom_bar.visible = false
	if _show_bar_pill != null:
		_show_bar_pill.visible = false

	await get_tree().process_frame
	await get_tree().process_frame
	if not is_inside_tree():
		_is_capturing = false
		return

	var saved_path := ""
	DirAccess.make_dir_recursive_absolute("user://photos")
	var unix_ts := int(Time.get_unix_time_from_system())
	var file_path := "user://photos/popuhovo_%d.png" % unix_ts
	var suffix := 1
	while FileAccess.file_exists(file_path):
		file_path = "user://photos/popuhovo_%d_%d.png" % [unix_ts, suffix]
		suffix += 1

	if DisplayServer.get_name() != "headless":
		var vp_tex := get_viewport().get_texture()
		if vp_tex != null:
			var img := vp_tex.get_image()
			if img != null and not img.is_empty():
				if img.save_png(file_path) == OK:
					saved_path = file_path

	if _shutter_flash != null:
		_shutter_flash.visible = true
		_shutter_flash.color = Color(1.0, 0.99, 0.95, 0.85)
		var tw := create_tween()
		tw.tween_property(_shutter_flash, "color:a", 0.0, 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func() -> void:
			if is_instance_valid(_shutter_flash):
				_shutter_flash.visible = false
		)

	if AudioSystem.has_method("play_camera_shutter"):
		AudioSystem.call("play_camera_shutter")
	else:
		AudioSystem.play_ui_click()

	var zone_id := _detect_current_zone()
	var frame_id := _get_active_frame_id()
	var pose_title := _active_pose
	for pspec in POSE_SPECS:
		if str(pspec["id"]) == _active_pose:
			pose_title = str(pspec["title"])
			break

	FluffSystem.record_photo_memory({
		"path": saved_path,
		"zone": zone_id,
		"phase": TimeSystem.get_phase(),
		"pose": _active_pose,
		"frame": frame_id,
		"caption": "%s · %s" % [_get_zone_title(zone_id), pose_title],
		"timestamp": Time.get_datetime_string_from_system(false, true),
	})

	if _bottom_bar != null:
		_bottom_bar.visible = prev_bar_vis
	if _show_bar_pill != null:
		_show_bar_pill.visible = prev_pill_vis

	EventBus.toast_message.emit("📸 Снимок сохранён в Фотоальбом!")
	_is_capturing = false


func _process(delta: float) -> void:
	if not visible:
		return
	_clock += delta
	if _frame_canvas != null and _frame_canvas.frame_id in ["rainbow_dome", "starfall_night", "puhsteval"]:
		_frame_canvas.clock = _clock
		_frame_canvas.queue_redraw()
	if _active_pose in ["greet", "sing"]:
		_pose_refresh_cd -= delta
		if _pose_refresh_cd <= 0.0:
			_pose_refresh_cd = 2.2
			var p := _get_active_player()
			if p != null and p.visual != null:
				p.visual.play_action(_active_pose, 2.4)
			if _photo_companion != null and is_instance_valid(_photo_companion) and _photo_companion.visual != null:
				_photo_companion.visual.play_action(_active_pose, 2.4)
