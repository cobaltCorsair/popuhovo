class_name GreenhouseGardenModal
extends Control

## Cozy Sunlit Greenhouse Garden modal for planting, watering, watching growth,
## and harvesting 4 planter beds.

const CROP_IDS: Array[String] = [
	"strawberry",
	"cloudberry",
	"blueberry",
	"frost_cranberry",
	"mint",
	"pea",
]
const FALLBACK_ICON_PATH := "res://assets/original/ui/icon_berry_pip_full.png"


class GardenBedCanvas extends Control:
	var crop_id: String = ""
	var stage: int = 0
	var watered: bool = false
	var progress: float = 0.0
	var clock: float = 0.0
	var bed_index: int = 0

	func _init() -> void:
		custom_minimum_size = Vector2(156, 152)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		var s := size
		if s.x <= 4.0 or s.y <= 4.0:
			return

		# Sunlit glasshouse backdrop
		draw_rect(Rect2(Vector2.ZERO, s), Color(0.97, 0.96, 0.88, 1.0))
		# Soft greenhouse glass panes + diagonal sunbeams
		draw_rect(Rect2(0.0, 0.0, s.x, s.y * 0.42), Color(0.89, 0.96, 0.92, 0.55))
		var beam_pts := PackedVector2Array([
			Vector2(s.x * 0.10, 0.0),
			Vector2(s.x * 0.36, 0.0),
			Vector2(s.x * 0.68, s.y * 0.78),
			Vector2(s.x * 0.42, s.y * 0.78),
		])
		draw_colored_polygon(beam_pts, Color(1.0, 0.98, 0.80, 0.38))
		var beam2_pts := PackedVector2Array([
			Vector2(s.x * 0.56, 0.0),
			Vector2(s.x * 0.76, 0.0),
			Vector2(s.x * 0.98, s.y * 0.62),
			Vector2(s.x * 0.80, s.y * 0.62),
		])
		draw_colored_polygon(beam2_pts, Color(1.0, 0.98, 0.82, 0.28))

		# Planter box geometry
		var box_x := 10.0
		var box_w := s.x - 20.0
		var rim_y := s.y * 0.54
		var box_h := s.y - rim_y - 10.0

		# Soft drop shadow under planter
		draw_rect(Rect2(box_x + 3.0, rim_y + 5.0, box_w, box_h), Color(0.28, 0.18, 0.08, 0.20))

		# Outer warm wood box
		draw_rect(Rect2(box_x, rim_y, box_w, box_h), Color("6d401e"))
		draw_rect(Rect2(box_x + 3.0, rim_y + 3.0, box_w - 6.0, box_h - 6.0), Color("a86b3a"))
		# Front plank highlight & horizontal plank seam
		draw_rect(Rect2(box_x + 3.0, rim_y + 14.0, box_w - 6.0, 3.0), Color("c6864f"))
		draw_rect(Rect2(box_x + 3.0, rim_y + box_h * 0.60, box_w - 6.0, 2.0), Color("7f4c24"))
		# Vertical plank joints & corner pegs
		draw_rect(Rect2(box_x + box_w * 0.34, rim_y + 16.0, 2.0, box_h - 19.0), Color("875229"))
		draw_rect(Rect2(box_x + box_w * 0.67, rim_y + 16.0, 2.0, box_h - 19.0), Color("875229"))
		for px: float in [box_x + 7.0, box_x + box_w - 10.0]:
			draw_rect(Rect2(px, rim_y + 18.0, 3.0, 3.0), Color("5b3315"))
			draw_rect(Rect2(px, rim_y + box_h - 9.0, 3.0, 3.0), Color("5b3315"))

		# Top wooden rim
		draw_rect(Rect2(box_x - 2.0, rim_y - 4.0, box_w + 4.0, 14.0), Color("6d401e"))
		draw_rect(Rect2(box_x, rim_y - 2.0, box_w, 10.0), Color("bd7d47"))

		# Soil bed inside rim
		var soil_rect := Rect2(box_x + 6.0, rim_y, box_w - 12.0, 12.0)
		var soil_base := Color("543722") if watered else Color("8a6242")
		var soil_speck := Color("6b4930") if watered else Color("a17755")
		var soil_dark := Color("3b2415") if watered else Color("6c4a30")
		draw_rect(soil_rect, soil_base)
		for i in range(7):
			var sx := soil_rect.position.x + 8.0 + float(i) * ((soil_rect.size.x - 16.0) / 6.0)
			var sy := soil_rect.position.y + (3.0 if i % 2 == 0 else 7.0)
			draw_rect(Rect2(floorf(sx), floorf(sy), 3.0, 2.0), soil_speck)

		var cx := s.x * 0.5
		var base_y := rim_y + 6.0
		var phase := clock * 2.4 + float(bed_index) * 1.35

		# Stage 0: raked empty soil furrows
		if crop_id.is_empty() or stage <= 0:
			for row in range(3):
				var fy := soil_rect.position.y + 2.0 + float(row) * 3.5
				draw_rect(Rect2(soil_rect.position.x + 8.0, fy, soil_rect.size.x - 16.0, 1.5), soil_dark)
		elif stage == 1:
			# Stage 1: tiny green sprouts emerging from soil mounds
			var sway := sin(phase) * 1.8
			for offset_x: float in [-26.0, 0.0, 26.0]:
				var mx: float = cx + offset_x
				draw_rect(Rect2(mx - 6.0, base_y - 2.0, 12.0, 4.0), soil_dark)
				draw_line(Vector2(mx, base_y), Vector2(mx + sway, base_y - 14.0), Color("3c8c30"), 2.0)
				draw_circle(Vector2(mx + sway - 4.0, base_y - 14.0), 4.0, Color("5eb848"))
				draw_circle(Vector2(mx + sway + 4.0, base_y - 15.0), 4.0, Color("7be05e"))
		elif stage == 2:
			# Stage 2: leafy flowering bush with delicate buds
			var sway := sin(phase * 0.85) * 1.5
			var bud_col := _get_bud_color(crop_id)
			var clusters := [
				Vector2(cx - 28.0, base_y - 14.0),
				Vector2(cx + 28.0, base_y - 13.0),
				Vector2(cx, base_y - 20.0),
			]
			for c in clusters:
				var p := Vector2(c.x + sway * 0.6, c.y)
				draw_circle(p + Vector2(0.0, 4.0), 15.0, Color("2b6e2e"))
				draw_circle(p + Vector2(-7.0, 0.0), 11.0, Color("449c42"))
				draw_circle(p + Vector2(7.0, 1.0), 11.0, Color("449c42"))
				draw_circle(p + Vector2(0.0, -5.0), 11.0, Color("6bc257"))
			# Small flower buds
			var bud_offsets := [
				Vector2(cx - 29.0 + sway, base_y - 24.0),
				Vector2(cx - 8.0 + sway, base_y - 31.0),
				Vector2(cx + 12.0 + sway, base_y - 27.0),
				Vector2(cx + 29.0 + sway, base_y - 22.0),
			]
			for bp in bud_offsets:
				draw_circle(bp, 3.6, bud_col)
				draw_circle(bp, 1.4, Color(1.0, 0.96, 0.62))
		else:
			# Stage 3: ripe glowing crop + floating golden sparkles
			var aura_a := 0.24 + 0.14 * sin(clock * 3.0 + float(bed_index))
			draw_circle(Vector2(cx, base_y - 22.0), 46.0, Color(1.0, 0.88, 0.36, aura_a))
			draw_circle(Vector2(cx, base_y - 22.0), 32.0, Color(1.0, 0.95, 0.68, aura_a + 0.08))

			var sway := sin(phase * 0.8) * 1.4
			_draw_ripe_bush(cx + sway, base_y)

			# Floating golden sparkles
			for i in range(6):
				var fi := float(i)
				var lift := fmod(clock * 14.0 + fi * 9.0 + float(bed_index) * 5.0, 36.0)
				var sx := cx + sin(clock * 1.7 + fi * 1.9) * (24.0 + fi * 4.5)
				var sy := (base_y - 18.0) - lift
				var sp_a := 0.35 + 0.60 * (0.5 + 0.5 * sin(clock * 4.2 + fi * 2.1))
				var sp_col := Color(1.0, 0.92, 0.38, sp_a)
				draw_rect(Rect2(floorf(sx) - 1.0, floorf(sy) - 3.0, 2.0, 6.0), sp_col)
				draw_rect(Rect2(floorf(sx) - 3.0, floorf(sy) - 1.0, 6.0, 2.0), sp_col)

		# Blue water droplet indicator when watered == true
		if watered:
			var dx := s.x - 22.0
			var dy := 18.0 + sin(clock * 3.1 + float(bed_index)) * 1.5
			var drop_pts := PackedVector2Array([
				Vector2(dx, dy - 9.0),
				Vector2(dx + 7.0, dy + 1.0),
				Vector2(dx + 5.0, dy + 7.0),
				Vector2(dx, dy + 9.0),
				Vector2(dx - 5.0, dy + 7.0),
				Vector2(dx - 7.0, dy + 1.0),
			])
			draw_colored_polygon(drop_pts, Color("1d6ca8"))
			var inner_pts := PackedVector2Array([
				Vector2(dx, dy - 6.0),
				Vector2(dx + 5.0, dy + 1.0),
				Vector2(dx + 3.5, dy + 5.5),
				Vector2(dx, dy + 7.0),
				Vector2(dx - 3.5, dy + 5.5),
				Vector2(dx - 5.0, dy + 1.0),
			])
			draw_colored_polygon(inner_pts, Color("48b6ff"))
			draw_rect(Rect2(floorf(dx - 2.5), floorf(dy), 2.0, 3.0), Color(0.92, 0.98, 1.0, 0.92))

	func _get_bud_color(cid: String) -> Color:
		match cid:
			"strawberry":
				return Color(1.0, 0.86, 0.90)
			"cloudberry":
				return Color(1.0, 0.95, 0.78)
			"blueberry":
				return Color(0.84, 0.90, 1.0)
			"frost_cranberry":
				return Color(0.94, 0.88, 0.98)
			"mint":
				return Color(0.82, 1.0, 0.90)
			"pea":
				return Color(0.96, 1.0, 0.84)
		return Color(1.0, 0.96, 0.88)

	func _draw_ripe_bush(cx: float, base_y: float) -> void:
		var leaf_dark := Color("246629")
		var leaf_mid := Color("3b913f")
		var leaf_hi := Color("69c458")
		if crop_id == "frost_cranberry":
			leaf_dark = Color("285d58")
			leaf_mid = Color("3e877e")
			leaf_hi = Color("74c4b6")
		elif crop_id == "mint":
			leaf_dark = Color("1f7553")
			leaf_mid = Color("34b37d")
			leaf_hi = Color("76ebaf")

		var blobs := [
			Vector2(cx - 30.0, base_y - 16.0),
			Vector2(cx + 30.0, base_y - 15.0),
			Vector2(cx - 14.0, base_y - 24.0),
			Vector2(cx + 14.0, base_y - 23.0),
			Vector2(cx, base_y - 28.0),
		]
		for b in blobs:
			draw_circle(b + Vector2(0.0, 4.0), 15.0, leaf_dark)
			draw_circle(b, 13.0, leaf_mid)
			draw_circle(b + Vector2(-2.0, -4.0), 8.5, leaf_hi)

		var berry_spots := [
			Vector2(cx - 31.0, base_y - 16.0),
			Vector2(cx - 17.0, base_y - 26.0),
			Vector2(cx - 4.0, base_y - 16.0),
			Vector2(cx + 8.0, base_y - 29.0),
			Vector2(cx + 21.0, base_y - 18.0),
			Vector2(cx + 32.0, base_y - 23.0),
		]
		match crop_id:
			"strawberry":
				for p in berry_spots:
					draw_circle(p, 5.2, Color("b81d2c"))
					draw_circle(p + Vector2(-0.5, -0.5), 4.2, Color("ef3b4a"))
					draw_rect(Rect2(floorf(p.x - 1.5), floorf(p.y - 1.5), 1.5, 1.5), Color("ffe680"))
					draw_rect(Rect2(floorf(p.x + 1.0), floorf(p.y + 0.5), 1.5, 1.5), Color("ffe680"))
			"cloudberry":
				for p in berry_spots:
					draw_circle(p, 5.0, Color("d47a14"))
					draw_circle(p + Vector2(-1.5, -1.0), 3.0, Color("f5aa2a"))
					draw_circle(p + Vector2(1.5, -1.0), 3.0, Color("ffd45c"))
					draw_circle(p + Vector2(0.0, 1.5), 3.0, Color("f5aa2a"))
			"blueberry":
				for p in berry_spots:
					draw_circle(p, 4.8, Color("26418f"))
					draw_circle(p + Vector2(-0.5, -0.5), 3.8, Color("446ee0"))
					draw_rect(Rect2(floorf(p.x - 1.5), floorf(p.y - 2.0), 2.0, 2.0), Color("a8c7ff"))
			"frost_cranberry":
				for p in berry_spots:
					draw_circle(p, 4.6, Color("9c1d42"))
					draw_circle(p, 3.6, Color("e03c68"))
					draw_rect(Rect2(floorf(p.x - 2.0), floorf(p.y - 3.0), 3.0, 2.0), Color("def8ff"))
			"mint":
				for p in berry_spots:
					draw_circle(p, 5.0, Color("4ee6a6"))
					draw_circle(p + Vector2(2.0, -2.0), 3.5, Color("a6ffd9"))
			"pea":
				for i in range(4):
					var px := cx - 26.0 + float(i) * 17.0
					var py := base_y - (24.0 if i % 2 == 0 else 18.0)
					draw_line(Vector2(px, py - 5.0), Vector2(px + 2.0, py + 7.0), Color("3c8c26"), 5.5)
					draw_line(Vector2(px, py - 4.0), Vector2(px + 1.5, py + 6.0), Color("8be655"), 3.5)
					draw_circle(Vector2(px + 0.5, py - 1.0), 2.0, Color("c4ff8f"))
					draw_circle(Vector2(px + 1.0, py + 3.0), 2.0, Color("c4ff8f"))


var _selected_seed: String = "strawberry"
var _seed_btns: Dictionary = {}
var _counter_lbl: Label
var _bed_views: Array[Dictionary] = []
var _last_bed_states: Array[String] = ["", "", "", ""]
var _clock: float = 0.0


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	EventBus.garden_requested.connect(_open_garden)


func _build_ui() -> void:
	var scrim := ColorRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.06, 0.04, 0.06, 0.60)
	add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var book := PanelContainer.new()
	book.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	book.custom_minimum_size = Vector2(960, 592)
	book.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(36, 30))
	center.add_child(book)

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 12)
	book.add_child(root_vbox)

	# Header Row
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	root_vbox.add_child(hdr)

	var title_lbl := PopuhovoTheme.make_label(
		"🌿 Волшебная оранжерея · Грядки попушочка",
		22,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(title_lbl)

	var hdr_sp := Control.new()
	hdr_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(hdr_sp)

	_counter_lbl = PopuhovoTheme.make_label("", 15, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_counter_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(_counter_lbl)

	var close_btn := PopuhovoTheme.make_button("✕ [Esc]", "", 15, Vector2(124, 40), 28)
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(_close_garden)
	hdr.add_child(close_btn)

	# Top Seed Selector Row (6 cozy pill buttons)
	var seed_row := HBoxContainer.new()
	seed_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	seed_row.add_theme_constant_override("separation", 8)
	root_vbox.add_child(seed_row)

	_seed_btns.clear()
	for cid in CROP_IDS:
		var item_cfg := DataRegistry.get_item(cid)
		var crop_name := DataRegistry.loc(str(item_cfg.get("name_key", cid)))
		var icon_path := str(item_cfg.get("icon", ""))
		if icon_path.is_empty() or not ResourceLoader.exists(icon_path):
			icon_path = FALLBACK_ICON_PATH

		var pbtn := Button.new()
		pbtn.text = crop_name
		pbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pbtn.custom_minimum_size = Vector2(0, 40)
		pbtn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		pbtn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		pbtn.focus_mode = Control.FOCUS_NONE
		pbtn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
		pbtn.add_theme_font_size_override("font_size", 14)
		pbtn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
		pbtn.add_theme_color_override("font_hover_color", Color(0.08, 0.03, 0.01, 1.0))
		pbtn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
		pbtn.add_theme_constant_override("h_separation", 6)
		pbtn.add_theme_constant_override("icon_max_width", 20)
		pbtn.expand_icon = true
		if ResourceLoader.exists(icon_path):
			pbtn.icon = load(icon_path)
		pbtn.pressed.connect(func() -> void:
			AudioSystem.play_ui_click()
			_select_seed(cid)
		)
		seed_row.add_child(pbtn)
		_seed_btns[cid] = pbtn

	# 2x2 Grid of 4 Sunlit Garden Bed Cards
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	root_vbox.add_child(grid)

	_bed_views.clear()
	for idx in range(4):
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		grid.add_child(card)

		var hbox := HBoxContainer.new()
		hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		hbox.add_theme_constant_override("separation", 14)
		card.add_child(hbox)

		var canvas_frame := PanelContainer.new()
		canvas_frame.custom_minimum_size = Vector2(160, 156)
		canvas_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var cf_sb := StyleBoxFlat.new()
		cf_sb.bg_color = Color(0.97, 0.96, 0.88, 1.0)
		cf_sb.border_color = Color("cfa968")
		cf_sb.set_border_width_all(2)
		cf_sb.set_corner_radius_all(8)
		cf_sb.content_margin_left = 2
		cf_sb.content_margin_right = 2
		cf_sb.content_margin_top = 2
		cf_sb.content_margin_bottom = 2
		canvas_frame.add_theme_stylebox_override("panel", cf_sb)
		hbox.add_child(canvas_frame)

		var canvas := GardenBedCanvas.new()
		canvas.bed_index = idx
		canvas_frame.add_child(canvas)

		var info_col := VBoxContainer.new()
		info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
		info_col.add_theme_constant_override("separation", 6)
		hbox.add_child(info_col)

		var top_row := HBoxContainer.new()
		top_row.add_theme_constant_override("separation", 8)
		info_col.add_child(top_row)

		var crop_lbl := PopuhovoTheme.make_label("Пустая грядка", 17, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		crop_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		crop_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		top_row.add_child(crop_lbl)

		var bed_tag := PopuhovoTheme.make_label("Грядка %d" % (idx + 1), 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
		top_row.add_child(bed_tag)

		var status_lbl := PopuhovoTheme.make_label("Пустая грядка", 14, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info_col.add_child(status_lbl)

		var hint_lbl := PopuhovoTheme.make_label("", 12, PopuhovoTheme.INK_MUTED)
		hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info_col.add_child(hint_lbl)

		var pbar := ProgressBar.new()
		pbar.custom_minimum_size = Vector2(0, 16)
		pbar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pbar.max_value = 100.0
		pbar.show_percentage = false
		pbar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var bar_styles := PopuhovoTheme.make_bar_styles("ui_bar_fluff.png")
		pbar.add_theme_stylebox_override("background", bar_styles["bg"])
		pbar.add_theme_stylebox_override("fill", bar_styles["fill"])
		info_col.add_child(pbar)

		var sp := Control.new()
		sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
		info_col.add_child(sp)

		var btn_row := HBoxContainer.new()
		btn_row.add_theme_constant_override("separation", 8)
		info_col.add_child(btn_row)

		var plant_btn := PopuhovoTheme.make_button("🌱 Посадить", "", 14, Vector2(168, 40), 28)
		plant_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		plant_btn.pressed.connect(func() -> void:
			if FluffSystem.plant_garden_crop(idx, _selected_seed):
				_refresh_all()
		)
		btn_row.add_child(plant_btn)

		var water_btn := PopuhovoTheme.make_button("💧 Полить", "", 14, Vector2(168, 40), 28)
		water_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		water_btn.pressed.connect(func() -> void:
			var plots := FluffSystem.garden_plots
			var is_watered := idx < plots.size() and bool(plots[idx].get("watered", false))
			if not is_watered and FluffSystem.water_garden_plot(idx):
				AudioSystem.play_ui_click()
				_refresh_all()
		)
		btn_row.add_child(water_btn)

		var harvest_btn := PopuhovoTheme.make_button("★ Собрать урожай", "", 14, Vector2(194, 40), 28)
		harvest_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		harvest_btn.pressed.connect(func() -> void:
			var res := FluffSystem.harvest_garden_plot(idx)
			if bool(res.get("ok", false)):
				AudioSystem.play_celebrate_chord()
				_refresh_all()
		)
		btn_row.add_child(harvest_btn)

		_bed_views.append({
			"card": card,
			"canvas": canvas,
			"crop_lbl": crop_lbl,
			"status_lbl": status_lbl,
			"hint_lbl": hint_lbl,
			"pbar": pbar,
			"plant_btn": plant_btn,
			"water_btn": water_btn,
			"harvest_btn": harvest_btn,
		})

	_refresh_all()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("toggle_pause"):
		get_viewport().set_input_as_handled()
		_close_garden()


func _open_garden() -> void:
	visible = true
	AudioSystem.play_page_turn()
	_refresh_all()
	PopuhovoTheme.sync_modal_lock(get_parent())


func _close_garden() -> void:
	visible = false
	PopuhovoTheme.sync_modal_lock(get_parent())


func _select_seed(cid: String) -> void:
	_selected_seed = cid
	_refresh_seed_pills()


func _refresh_all() -> void:
	_refresh_seed_pills()
	_refresh_beds(false)


func _make_seed_pill_style(selected: bool, hover: bool = false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	if selected:
		sb.bg_color = Color(1.0, 0.94, 0.72, 1.0)
		sb.border_color = Color("c88a22")
		sb.set_border_width_all(2)
	elif hover:
		sb.bg_color = Color(0.99, 0.96, 0.86, 1.0)
		sb.border_color = Color("b69968")
		sb.set_border_width_all(2)
	else:
		sb.bg_color = Color(0.96, 0.93, 0.85, 0.96)
		sb.border_color = Color("cbb692")
		sb.set_border_width_all(2)
	sb.set_corner_radius_all(18)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 7
	sb.content_margin_bottom = 7
	return sb


func _refresh_seed_pills() -> void:
	for cid in CROP_IDS:
		var btn: Button = _seed_btns.get(cid, null)
		if btn == null:
			continue
		var selected := (cid == _selected_seed)
		btn.add_theme_stylebox_override("normal", _make_seed_pill_style(selected, false))
		btn.add_theme_stylebox_override("hover", _make_seed_pill_style(selected, true))
		btn.add_theme_stylebox_override("pressed", _make_seed_pill_style(true, false))
		btn.modulate = Color(1.0, 1.0, 1.0, 1.0) if selected else Color(0.94, 0.91, 0.86, 0.95)


func _make_bed_card_style(stage: int, watered: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	if stage >= 3:
		sb.bg_color = Color(1.0, 0.965, 0.855, 1.0)
		sb.border_color = Color("d89a2c")
		sb.set_border_width_all(3)
	elif stage >= 1 and watered:
		sb.bg_color = Color(0.955, 0.980, 0.935, 1.0)
		sb.border_color = Color("6b9c6e")
		sb.set_border_width_all(2)
	elif stage >= 1:
		sb.bg_color = Color(0.985, 0.960, 0.900, 1.0)
		sb.border_color = Color("b59068")
		sb.set_border_width_all(2)
	else:
		sb.bg_color = Color(0.965, 0.940, 0.885, 0.96)
		sb.border_color = Color("c8b28e")
		sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	return sb


func _refresh_beds(from_process: bool) -> void:
	var plots := FluffSystem.garden_plots
	var planted_count := 0
	var ready_count := 0

	for idx in range(4):
		if idx >= _bed_views.size():
			break
		var view: Dictionary = _bed_views[idx]
		var p: Dictionary = plots[idx] if idx < plots.size() else {"crop": "", "stage": 0, "watered": false, "progress": 0.0}
		var crop := str(p.get("crop", ""))
		var stage := 0 if crop.is_empty() else int(p.get("stage", 1))
		var watered := bool(p.get("watered", false))
		var prog := clampf(float(p.get("progress", 0.0)), 0.0, 1.0)

		if not crop.is_empty():
			planted_count += 1
			if stage >= 3:
				ready_count += 1

		var canvas := view["canvas"] as GardenBedCanvas
		canvas.crop_id = crop
		canvas.stage = stage
		canvas.watered = watered
		canvas.progress = prog
		canvas.clock = _clock
		canvas.queue_redraw()

		var crop_lbl := view["crop_lbl"] as Label
		var status_lbl := view["status_lbl"] as Label
		var hint_lbl := view["hint_lbl"] as Label
		var pbar := view["pbar"] as ProgressBar
		var plant_btn := view["plant_btn"] as Button
		var water_btn := view["water_btn"] as Button
		var harvest_btn := view["harvest_btn"] as Button
		var card := view["card"] as PanelContainer

		var pct := int(round(prog * 100.0))
		if crop.is_empty() or stage <= 0:
			crop_lbl.text = "Пустая грядка"
			status_lbl.text = "Пустая грядка"
			pbar.visible = false
		elif stage == 1:
			var item_cfg := DataRegistry.get_item(crop)
			crop_lbl.text = DataRegistry.loc(str(item_cfg.get("name_key", crop)))
			status_lbl.text = "Росток · %d%%" % pct
			pbar.visible = true
			pbar.value = prog * 100.0
		elif stage == 2:
			var item_cfg := DataRegistry.get_item(crop)
			crop_lbl.text = DataRegistry.loc(str(item_cfg.get("name_key", crop)))
			status_lbl.text = "Бутоны · %d%%" % pct
			pbar.visible = true
			pbar.value = prog * 100.0
		else:
			var item_cfg := DataRegistry.get_item(crop)
			crop_lbl.text = DataRegistry.loc(str(item_cfg.get("name_key", crop)))
			status_lbl.text = "★ Созрело! Можно собирать"
			pbar.visible = true
			pbar.value = 100.0

		var state_sig := "%s|%d|%s" % [crop, stage, str(watered)]
		if not from_process or _last_bed_states[idx] != state_sig:
			_last_bed_states[idx] = state_sig
			card.add_theme_stylebox_override("panel", _make_bed_card_style(stage, watered))

			if stage <= 0:
				crop_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)
				status_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)
				hint_lbl.text = "Выбери культуру сверху и посади"
				hint_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)
				plant_btn.visible = true
				water_btn.visible = false
				harvest_btn.visible = false
			elif stage < 3:
				crop_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
				status_lbl.add_theme_color_override("font_color", Color("367339"))
				if watered:
					hint_lbl.text = "💧 Полито · растёт быстрее (+3 шт.)"
					hint_lbl.add_theme_color_override("font_color", Color("2c6e8f"))
					water_btn.text = "💧 Полито"
					water_btn.disabled = true
				else:
					hint_lbl.text = "☀ Полей грядку, чтобы ускорить рост"
					hint_lbl.add_theme_color_override("font_color", Color("8a5a2b"))
					water_btn.text = "💧 Полить"
					water_btn.disabled = false
				var bar_file := "ui_bar_fluff.png"
				pbar.add_theme_stylebox_override("fill", PopuhovoTheme.make_bar_styles(bar_file)["fill"])
				plant_btn.visible = false
				water_btn.visible = true
				harvest_btn.visible = false
			else:
				crop_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
				status_lbl.add_theme_color_override("font_color", Color("b56d14"))
				hint_lbl.text = "Урожай: %s шт." % ("3" if watered else "2")
				hint_lbl.add_theme_color_override("font_color", Color("2c6a38"))
				pbar.add_theme_stylebox_override("fill", PopuhovoTheme.make_bar_styles("ui_bar_crown.png")["fill"])
				plant_btn.visible = false
				water_btn.visible = false
				harvest_btn.visible = true

	if _counter_lbl != null:
		_counter_lbl.text = "Созрело: %d/4 · Посажено: %d/4" % [ready_count, planted_count]


func _process(delta: float) -> void:
	if not visible:
		return
	_clock += delta
	_refresh_beds(true)
