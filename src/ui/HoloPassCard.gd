class_name HoloPassCard
extends Control

## Interactive 3D-tilting Holographic Popuhovo Charter ("Королевская грамота")
## with carved oak & parchment Day face, Magic Marshes Night lenticular flip,
## pointer-trailing pixel glitter, iridescent foil, and wax/crystal seals.

const SHADER_PATH := "res://shaders/holo_pass.gdshader"
const PASS_SIZE := Vector2i(320, 480)
const ART_WINDOW_SIZE := Vector2(264, 162)


class DayArtCanvas extends Control:
	var pulse: float = 0.0

	func _draw() -> void:
		var s := size
		# Soft warm golden meadow aura behind the Popushok portrait for crisp contrast
		var aura_c := Vector2(s.x * 0.5, s.y * 0.58)
		draw_circle(aura_c, 66.0 + sin(pulse * 1.6) * 2.5, Color(1.0, 0.94, 0.72, 0.24))
		draw_circle(aura_c, 46.0, Color(1.0, 0.96, 0.80, 0.30))
		draw_circle(Vector2(s.x * 0.5, s.y * 0.86), 38.0, Color(0.16, 0.24, 0.08, 0.26))

		# Drifting golden pollen & Rainbow Dome sparkles
		for i in range(10):
			var fi := float(i)
			var px := fmod(26.0 + fi * 27.0 + sin(pulse * 0.7 + fi * 1.3) * 10.0, s.x - 16.0) + 8.0
			var py := fmod(22.0 + fi * 17.0 + cos(pulse * 0.9 + fi * 0.9) * 8.0, s.y - 24.0) + 10.0
			var a := 0.35 + 0.45 * (0.5 + 0.5 * sin(pulse * 2.4 + fi * 1.7))
			draw_circle(Vector2(px, py), 3.0, Color(1.0, 0.92, 0.52, a * 0.35))
			draw_rect(Rect2(px - 1.0, py - 1.0, 2.0, 2.0), Color(1.0, 0.97, 0.76, a))


class NightArtCanvas extends Control:
	var pulse: float = 0.0

	func _draw() -> void:
		var s := size
		# Subtle twilight vignette + moonlit turquoise aura behind the Popushok portrait
		draw_rect(Rect2(0.0, 0.0, s.x, 18.0), Color(0.03, 0.06, 0.10, 0.36))
		draw_rect(Rect2(0.0, s.y - 24.0, s.x, 24.0), Color(0.03, 0.07, 0.10, 0.48))
		var aura_c := Vector2(s.x * 0.5, s.y * 0.58)
		draw_circle(aura_c, 66.0 + sin(pulse * 1.8) * 2.5, Color(0.28, 0.92, 0.76, 0.20))
		draw_circle(aura_c, 45.0, Color(0.54, 0.96, 0.88, 0.26))
		draw_circle(Vector2(s.x * 0.5, s.y * 0.86), 38.0, Color(0.02, 0.06, 0.08, 0.36))

		# Twinkling pixel stars & glowing marsh fireflies
		for i in range(11):
			var fi := float(i)
			var px := fmod(18.0 + fi * 24.0 + cos(pulse * 0.6 + fi * 1.5) * 9.0, s.x - 16.0) + 8.0
			var py := fmod(16.0 + fi * 15.0 + sin(pulse * 0.8 + fi * 1.1) * 7.0, s.y - 20.0) + 8.0
			var a := 0.35 + 0.55 * (0.5 + 0.5 * sin(pulse * 2.6 + fi * 1.9))
			var col := Color(0.42, 0.96, 0.80, a) if i % 2 == 0 else Color(0.68, 0.78, 1.0, a)
			draw_circle(Vector2(px, py), 3.2, Color(col.r, col.g, col.b, a * 0.32))
			draw_rect(Rect2(px - 1.0, py - 1.0, 2.0, 2.0), col)


class StorybookFrameCanvas extends Control:
	var is_night: bool = false
	var is_gold: bool = false

	func _draw() -> void:
		var s := size

		# 1. Storybook parchment or twilight marsh card stock (outer bark & double filigree are drawn in shader along the die-cut SDF)
		var stock_col := Color("111c26") if is_night else Color("f5e9cd")
		draw_rect(Rect2(Vector2.ZERO, s), stock_col)

		# Subtle parchment flecks / faint twilight dust
		var speck_col := Color(0.62, 0.88, 0.92, 0.10) if is_night else Color(0.48, 0.32, 0.14, 0.08)
		for i in range(28):
			var fx := fmod(23.0 + float(i) * 47.0, s.x - 56.0) + 28.0
			var fy := fmod(31.0 + float(i) * 71.0, s.y - 72.0) + 36.0
			draw_rect(Rect2(fx, fy, 2.0, 2.0), speck_col)

		# Filigree palette synced with night & crown state
		var fil_main: Color
		var fil_hi: Color
		if is_night:
			fil_main = Color("d8b24c") if is_gold else Color("4ad8b4")
			fil_hi = Color("ffe68a") if is_gold else Color("9bf7e0")
		else:
			fil_main = Color("d8a42e") if is_gold else Color("c99738")
			fil_hi = Color("ffe888") if is_gold else Color("f5dc82")

		# 2. Four corner botanical clusters tucked neatly inside the concave corner curves
		var corners := [
			[Vector2(34.0, 48.0), Vector2(1.0, 1.0)],
			[Vector2(s.x - 34.0, 48.0), Vector2(-1.0, 1.0)],
			[Vector2(34.0, s.y - 56.0), Vector2(1.0, -1.0)],
			[Vector2(s.x - 34.0, s.y - 56.0), Vector2(-1.0, -1.0)],
		]
		var leaf_a := Color("1b353c") if is_night else Color("467a32")
		var leaf_b := Color("2d5860") if is_night else Color("6ca644")
		var bud_a := Color("52f0c8") if is_night else Color("d93f3f")
		var bud_b := Color("94a8ff") if is_night else Color("f6cf55")
		for c_pair in corners:
			var origin: Vector2 = c_pair[0]
			var dir: Vector2 = c_pair[1]
			_draw_px_cluster(origin, dir, leaf_a, leaf_b, bud_a, bud_b)

		# 3. Top royal arch header ornamental rules + crest halo flanking centered crown/moon icon (below eyelet)
		var cx := s.x * 0.5
		draw_circle(Vector2(cx, 36.0), 10.5, Color(fil_main.r, fil_main.g, fil_main.b, 0.16))
		draw_arc(Vector2(cx, 36.0), 10.0, 0.0, TAU, 24, Color(fil_main.r, fil_main.g, fil_main.b, 0.72), 1.2)
		draw_line(Vector2(54.0, 36.0), Vector2(142.0, 36.0), fil_main, 1.2)
		draw_line(Vector2(178.0, 36.0), Vector2(266.0, 36.0), fil_main, 1.2)
		_draw_diamond(Vector2(54.0, 36.0), 2.8, fil_hi)
		_draw_diamond(Vector2(142.0, 36.0), 2.8, fil_hi)
		_draw_diamond(Vector2(178.0, 36.0), 2.8, fil_hi)
		_draw_diamond(Vector2(266.0, 36.0), 2.8, fil_hi)

		# 4. Nameplate scroll ribbon tucked cleanly between the twin waist die-cut notches (y = 240..276)
		var rib_bg := Color("152d38") if is_night else Color("fbf2dc")
		var rib_bd := fil_main
		var rib_curl := Color("0f222b") if is_night else Color("e6d2a6")
		# Rolled scroll-end tabs on left & right
		draw_rect(Rect2(38.0, 244.0, 7.0, 28.0), rib_curl)
		draw_rect(Rect2(38.0, 244.0, 7.0, 28.0), rib_bd, false, 1.5)
		draw_rect(Rect2(275.0, 244.0, 7.0, 28.0), rib_curl)
		draw_rect(Rect2(275.0, 244.0, 7.0, 28.0), rib_bd, false, 1.5)
		# Main scroll banner
		var rib_rect := Rect2(44.0, 240.0, 232.0, 36.0)
		draw_rect(rib_rect, rib_bg)
		draw_rect(rib_rect, rib_bd, false, 2.0)
		draw_rect(Rect2(47.0, 243.0, 226.0, 30.0), Color(fil_hi.r, fil_hi.g, fil_hi.b, 0.45), false, 1.0)

		# 5. Ledger filigree dividers (y = 286..382)
		var div_col := Color(fil_main.r, fil_main.g, fil_main.b, 0.55)
		draw_line(Vector2(34.0, 334.0), Vector2(286.0, 334.0), div_col, 1.0)
		draw_line(Vector2(cx, 286.0), Vector2(cx, 382.0), div_col, 1.0)
		_draw_diamond(Vector2(cx, 334.0), 3.5, fil_main)

		# 6. Bottom-center wax / crystal seal medallion + oak-leaf flourishes inside the lower seal boss
		var sc := Vector2(cx, 434.0)
		draw_line(Vector2(56.0, 434.0), Vector2(126.0, 434.0), div_col, 1.2)
		draw_line(Vector2(194.0, 434.0), Vector2(264.0, 434.0), div_col, 1.2)
		for lx in [72.0, 94.0, 114.0]:
			draw_rect(Rect2(lx - 2.0, 429.0, 5.0, 3.0), leaf_b)
			draw_rect(Rect2(lx - 2.0, 436.0, 5.0, 3.0), leaf_a)
			draw_rect(Rect2(s.x - lx - 3.0, 429.0, 5.0, 3.0), leaf_b)
			draw_rect(Rect2(s.x - lx - 3.0, 436.0, 5.0, 3.0), leaf_a)
		_draw_diamond(Vector2(56.0, 434.0), 3.0, bud_a)
		_draw_diamond(Vector2(264.0, 434.0), 3.0, bud_a)

		var font := PopuhovoTheme.get_bold_font()
		if is_night:
			# Octagonal glowing Crystal Shore medallion
			var bezel := Color("c89830") if is_gold else Color("184a54")
			var facet_a := Color("36c9a8")
			var facet_b := Color("7af5db")
			var oct_pts := PackedVector2Array()
			for k in range(8):
				var ang := float(k) * TAU / 8.0 + PI / 8.0
				oct_pts.append(sc + Vector2(cos(ang), sin(ang)) * 23.0)
			draw_colored_polygon(oct_pts, bezel)
			var inner_oct := PackedVector2Array()
			for k in range(8):
				var ang := float(k) * TAU / 8.0 + PI / 8.0
				inner_oct.append(sc + Vector2(cos(ang), sin(ang)) * 18.0)
			draw_colored_polygon(inner_oct, facet_a)
			draw_arc(sc, 14.0, 0.0, TAU, 24, Color("b8fff0"), 1.3)
			if font != null:
				draw_string(font, sc + Vector2(-9.0, 6.0), "★" if is_gold else "✦", HORIZONTAL_ALIGNMENT_CENTER, 18, 16, facet_b)
		else:
			# Scalloped crimson-ruby (or gilded amber) wax seal
			var wax_rim := Color("a87416") if is_gold else Color("851c24")
			var wax_body := Color("d99e26") if is_gold else Color("c4353e")
			var wax_emboss := Color("fff0a0") if is_gold else Color("f2c65a")
			for lobe in range(10):
				var ang := float(lobe) * TAU / 10.0
				draw_circle(sc + Vector2(cos(ang), sin(ang)) * 18.5, 5.2, wax_rim)
			draw_circle(sc, 19.5, wax_rim)
			draw_circle(sc, 16.5, wax_body)
			draw_arc(sc, 13.0, 0.0, TAU, 24, wax_emboss, 1.4)
			if font != null:
				draw_string(font, sc + Vector2(-9.0, 6.0), "♛" if is_gold else "★", HORIZONTAL_ALIGNMENT_CENTER, 18, 15, wax_emboss)

	func _draw_px_cluster(origin: Vector2, dir: Vector2, leaf_a: Color, leaf_b: Color, bud_a: Color, bud_b: Color) -> void:
		var pts := [
			[Vector2(2, 2), 6.0, leaf_a],
			[Vector2(8, 2), 5.0, leaf_b],
			[Vector2(2, 8), 5.0, leaf_b],
			[Vector2(14, 2), 4.0, leaf_a],
			[Vector2(2, 14), 4.0, leaf_a],
			[Vector2(6, 7), 4.0, bud_a],
			[Vector2(12, 4), 3.0, bud_b],
			[Vector2(4, 12), 3.0, bud_b],
		]
		for p in pts:
			var off: Vector2 = p[0]
			var sz: float = p[1]
			var col: Color = p[2]
			var rx := origin.x + off.x * dir.x - (sz if dir.x < 0.0 else 0.0)
			var ry := origin.y + off.y * dir.y - (sz if dir.y < 0.0 else 0.0)
			draw_rect(Rect2(rx, ry, sz, sz), col)

	func _draw_diamond(c: Vector2, r: float, col: Color) -> void:
		var pts := PackedVector2Array([
			c + Vector2(0.0, -r), c + Vector2(r, 0.0),
			c + Vector2(0.0, r), c + Vector2(-r, 0.0),
		])
		draw_colored_polygon(pts, col)


var demo_playing: bool = true
var force_night: bool = false

var _display: ColorRect
var _mat: ShaderMaterial
var _day_vp: SubViewport
var _night_vp: SubViewport
var _day_art: DayArtCanvas
var _night_art: NightArtCanvas

var _day_frame: StorybookFrameCanvas
var _day_crest_icon: TextureRect
var _day_portrait: AnimatedPopushokPortrait
var _day_owner_val: Label
var _day_crown_icon: TextureRect
var _day_crown_val: Label
var _day_fluff_val: Label
var _day_arcs_val: Label
var _day_clues_val: Label

var _night_frame: StorybookFrameCanvas
var _night_portrait: AnimatedPopushokPortrait
var _night_owner_val: Label
var _night_call_val: Label
var _night_state_val: Label
var _night_berries_val: Label
var _night_time_val: Label

var _tilt: Vector2 = Vector2.ZERO
var _target_tilt: Vector2 = Vector2.ZERO
var _pointer: Vector2 = Vector2(0.5, 0.5)
var _target_pointer: Vector2 = Vector2(0.5, 0.5)
var _hovering: bool = false
var _dragging: bool = false
var _demo_clock: float = 0.0
var _key_tilt: Vector2 = Vector2.ZERO
var _active_rendering: bool = false
var _last_time_txt: String = "День"


func _ready() -> void:
	custom_minimum_size = Vector2(400, 455)
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_build_viewports()
	_build_shader_stage()
	EventBus.time_updated.connect(_on_time_updated)
	EventBus.wardrobe_changed.connect(refresh_data)
	refresh_data()
	set_active_rendering(false)


func _on_time_updated(hour_48: float, phase: String, _is_night: bool) -> void:
	var hh := int(floor(hour_48))
	var mm := int(floor((hour_48 - hh) * 60.0))
	var phase_ru := "День"
	if phase == "morning":
		phase_ru = "Утро"
	elif phase == "evening":
		phase_ru = "Вечер"
	elif phase == "night":
		phase_ru = "Ночь"
	_last_time_txt = "%s · %02d:%02d" % [phase_ru, hh, mm]
	if _night_time_val != null and _active_rendering:
		_night_time_val.text = _last_time_txt


func _build_viewports() -> void:
	# Day face SubViewport
	_day_vp = SubViewport.new()
	_day_vp.size = PASS_SIZE
	_day_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_day_vp.transparent_bg = false
	add_child(_day_vp)

	var d_root := Control.new()
	d_root.size = Vector2(PASS_SIZE)
	_day_vp.add_child(d_root)

	_day_frame = StorybookFrameCanvas.new()
	_day_frame.size = Vector2(PASS_SIZE)
	_day_frame.is_night = false
	d_root.add_child(_day_frame)

	var d_kicker := PopuhovoTheme.make_label("✦  С К А З О Ч Н О Е   П О П У Х О В О  ✦", 10, Color("7a542c"), HORIZONTAL_ALIGNMENT_CENTER, true)
	d_kicker.position = Vector2(24, 50)
	d_kicker.size = Vector2(272, 15)
	d_root.add_child(d_kicker)

	_day_crest_icon = _make_px_icon("res://assets/original/ui/icon_crown_grey.png", Rect2(152, 28, 16, 16))
	d_root.add_child(_day_crest_icon)

	_day_art = DayArtCanvas.new()
	_day_portrait = _build_art_window(d_root, "res://assets/original/cutscenes/origin_1.png", Color("b88430"), _day_art)

	_day_owner_val = PopuhovoTheme.make_label("Юный Королевский", 18, Color("261106"), HORIZONTAL_ALIGNMENT_CENTER, true)
	_day_owner_val.position = Vector2(50, 245)
	_day_owner_val.size = Vector2(220, 26)
	_day_owner_val.clip_text = true
	_day_owner_val.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	d_root.add_child(_day_owner_val)

	var crown_cell := _add_ledger_item(d_root, Vector2(30, 286), "res://assets/original/ui/icon_crown_grey.png", "КОРОНА", "10% · Серебро", false)
	_day_crown_icon = crown_cell["icon"]
	_day_crown_val = crown_cell["label"]
	_day_fluff_val = _add_ledger_item(d_root, Vector2(166, 286), "res://assets/original/ui/icon_fluff.png", "ПУХЁНОСТЬ", "90%", false)["label"]
	_day_arcs_val = _add_ledger_item(d_root, Vector2(30, 342), "res://assets/original/ui/icon_journal.png", "ЛЕТОПИСЬ", "Главы I", false)["label"]
	_day_clues_val = _add_ledger_item(d_root, Vector2(166, 342), "res://assets/original/icons/clue_snowflake.png", "ТАЙНЫ ЛЕСА", "0 из 2", false)["label"]

	var d_motto := PopuhovoTheme.make_label("ПОД РАДУЖНЫМ КУПОЛОМ", 9, Color("7a542c"), HORIZONTAL_ALIGNMENT_CENTER, true)
	d_motto.position = Vector2(24, 389)
	d_motto.size = Vector2(272, 14)
	d_root.add_child(d_motto)

	# Night face SubViewport (Magic Marshes Twilight Charter)
	_night_vp = SubViewport.new()
	_night_vp.size = PASS_SIZE
	_night_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_night_vp.transparent_bg = false
	add_child(_night_vp)

	var n_root := Control.new()
	n_root.size = Vector2(PASS_SIZE)
	_night_vp.add_child(n_root)

	_night_frame = StorybookFrameCanvas.new()
	_night_frame.size = Vector2(PASS_SIZE)
	_night_frame.is_night = true
	n_root.add_child(_night_frame)

	var n_kicker := PopuhovoTheme.make_label("✦  В О Л Ш Е Б Н Ы Е   Б О Л О Т А  ✦", 10, Color("82e0cc"), HORIZONTAL_ALIGNMENT_CENTER, true)
	n_kicker.position = Vector2(24, 50)
	n_kicker.size = Vector2(272, 15)
	n_root.add_child(n_kicker)

	n_root.add_child(_make_px_icon("res://assets/original/ui/icon_night.png", Rect2(152, 28, 16, 16)))

	_night_art = NightArtCanvas.new()
	_night_portrait = _build_art_window(n_root, "res://assets/original/cutscenes/origin_2.png", Color("4ad8b4"), _night_art)

	_night_owner_val = PopuhovoTheme.make_label("Хранитель Искр", 18, Color("e4fff7"), HORIZONTAL_ALIGNMENT_CENTER, true)
	_night_owner_val.position = Vector2(50, 245)
	_night_owner_val.size = Vector2(220, 26)
	_night_owner_val.clip_text = true
	_night_owner_val.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	n_root.add_child(_night_owner_val)

	_night_call_val = _add_ledger_item(n_root, Vector2(30, 286), "res://assets/original/ui/icon_night.png", "ЗОВ ЧАЩИ", "Свет болот", true)["label"]
	_night_state_val = _add_ledger_item(n_root, Vector2(166, 286), "res://assets/original/ui/icon_fluff.png", "ПУХЁНОСТЬ", "90%", true)["label"]
	_night_berries_val = _add_ledger_item(n_root, Vector2(30, 342), "res://assets/original/icons/berry_cloudberry.png", "ЗАПАС ЯГОД", "0 шт.", true)["label"]
	_night_time_val = _add_ledger_item(n_root, Vector2(166, 342), "res://assets/original/ui/icon_day.png", "ЧАС СУТОК", "Утро", true)["label"]

	var n_motto := PopuhovoTheme.make_label("СВЕТ ХРУСТАЛЬНОГО БЕРЕГА", 9, Color("7ad4c2"), HORIZONTAL_ALIGNMENT_CENTER, true)
	n_motto.position = Vector2(24, 389)
	n_motto.size = Vector2(272, 14)
	n_root.add_child(n_motto)


func _build_art_window(parent: Control, img_path: String, border_col: Color, canvas: Control) -> AnimatedPopushokPortrait:
	var clip_panel := Panel.new()
	clip_panel.position = Vector2(28, 70)
	clip_panel.size = ART_WINDOW_SIZE
	clip_panel.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	var clip_sb := StyleBoxFlat.new()
	clip_sb.bg_color = Color(0.08, 0.06, 0.05, 1.0)
	clip_sb.corner_radius_top_left = 30
	clip_sb.corner_radius_top_right = 30
	clip_sb.corner_radius_bottom_left = 8
	clip_sb.corner_radius_bottom_right = 8
	clip_sb.corner_detail = 12
	clip_panel.add_theme_stylebox_override("panel", clip_sb)
	parent.add_child(clip_panel)

	var bg_tex := TextureRect.new()
	if ResourceLoader.exists(img_path):
		bg_tex.texture = load(img_path)
	bg_tex.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg_tex.size = ART_WINDOW_SIZE
	clip_panel.add_child(bg_tex)

	canvas.position = Vector2.ZERO
	canvas.size = ART_WINDOW_SIZE
	clip_panel.add_child(canvas)

	var portrait := AnimatedPopushokPortrait.new()
	portrait.pixel_scale = 2
	portrait.set_species("player_baby")
	clip_panel.add_child(portrait)
	_center_portrait(portrait, ART_WINDOW_SIZE)

	var border_panel := Panel.new()
	border_panel.position = Vector2(26, 68)
	border_panel.size = Vector2(268, 166)
	border_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var border_sb := StyleBoxFlat.new()
	border_sb.draw_center = false
	border_sb.set_border_width_all(2)
	border_sb.border_color = border_col
	border_sb.corner_radius_top_left = 32
	border_sb.corner_radius_top_right = 32
	border_sb.corner_radius_bottom_left = 10
	border_sb.corner_radius_bottom_right = 10
	border_sb.corner_detail = 12
	border_panel.add_theme_stylebox_override("panel", border_sb)
	parent.add_child(border_panel)
	return portrait


func _center_portrait(portrait: AnimatedPopushokPortrait, win_size: Vector2) -> void:
	if portrait == null:
		return
	var ps := portrait.custom_minimum_size
	if ps.x <= 0.0:
		ps = portrait.size
	portrait.position = Vector2(round((win_size.x - ps.x) * 0.5), round(win_size.y - ps.y - 8.0))


func _make_px_icon(path: String, rect: Rect2) -> TextureRect:
	var tr := TextureRect.new()
	if ResourceLoader.exists(path):
		tr.texture = load(path)
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.position = rect.position
	tr.size = rect.size
	return tr


func _add_ledger_item(parent: Control, pos: Vector2, icon_path: String, kicker: String, value: String, dark: bool) -> Dictionary:
	var icon := _make_px_icon(icon_path, Rect2(pos + Vector2(0, 6), Vector2(16, 16)))
	parent.add_child(icon)

	var k_col := Color("6bb8a8") if dark else Color("846238")
	var v_col := Color("ebfff8") if dark else Color("261106")
	var k_lbl := PopuhovoTheme.make_label(kicker, 9, k_col, HORIZONTAL_ALIGNMENT_LEFT, true)
	k_lbl.position = pos + Vector2(22, 0)
	parent.add_child(k_lbl)

	var v_lbl := PopuhovoTheme.make_label(value, 13, v_col, HORIZONTAL_ALIGNMENT_LEFT, true)
	v_lbl.position = pos + Vector2(22, 13)
	v_lbl.size = Vector2(102, 20)
	v_lbl.clip_text = true
	v_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	parent.add_child(v_lbl)
	return {"icon": icon, "label": v_lbl}


func _build_shader_stage() -> void:
	_display = ColorRect.new()
	_display.set_anchors_preset(Control.PRESET_FULL_RECT)
	_display.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat = ShaderMaterial.new()
	_mat.shader = load(SHADER_PATH)
	_mat.set_shader_parameter("u_day_tex", _day_vp.get_texture())
	_mat.set_shader_parameter("u_night_tex", _night_vp.get_texture())
	_display.material = _mat
	add_child(_display)


func set_active_rendering(active: bool) -> void:
	_active_rendering = active
	var mode := SubViewport.UPDATE_ALWAYS if active else SubViewport.UPDATE_DISABLED
	if _day_vp != null:
		_day_vp.render_target_update_mode = mode
	if _night_vp != null:
		_night_vp.render_target_update_mode = mode


func set_demo_playing(enabled: bool) -> void:
	demo_playing = enabled


func set_force_night(enabled: bool) -> void:
	force_night = enabled
	if _mat != null:
		_mat.set_shader_parameter("u_force_night", 1.0 if enabled else 0.0)


func refresh_data() -> void:
	var is_gold := FluffSystem.is_gold_crown()
	var is_trep := FluffSystem.is_trepuh_state()
	var acc := "crown_gold" if is_gold else "crown_grey"
	var sp := "trepuh_state" if is_trep else ("player_gold" if is_gold else "player_baby")
	var sp_acc := "trepuh_burrs" if is_trep else acc
	if _day_portrait != null:
		_day_portrait.set_species(sp, sp_acc)
		_center_portrait(_day_portrait, ART_WINDOW_SIZE)
	if _night_portrait != null:
		_night_portrait.set_species(sp, sp_acc)
		_center_portrait(_night_portrait, ART_WINDOW_SIZE)

	var crown_ico_path := "res://assets/original/ui/%s.png" % ("icon_crown_gold" if is_gold else "icon_crown_grey")
	if ResourceLoader.exists(crown_ico_path):
		var crown_tex := load(crown_ico_path)
		if _day_crest_icon != null:
			_day_crest_icon.texture = crown_tex
		if _day_crown_icon != null:
			_day_crown_icon.texture = crown_tex

	if _day_owner_val != null:
		_day_owner_val.text = "Королевский попух" if is_gold else ("Затрепушённый..." if is_trep else "Юный Королевский")
	if _day_crown_val != null:
		_day_crown_val.text = "%d%% · %s" % [FluffSystem.crown_progress, "Золото" if is_gold else "Серебро"]
	if _day_fluff_val != null:
		_day_fluff_val.text = "%d%%" % FluffSystem.fluffiness

	var roman := ["I", "II", "III", "IV", "V", "VI"]
	var max_arc := clampi(FluffSystem.story_arc, 1, 6)
	var arc_span := "I" if max_arc <= 1 else ("I–%s" % roman[max_arc - 1])
	if _day_arcs_val != null:
		_day_arcs_val.text = "Главы %s%s" % [arc_span, " ★" if (FluffSystem.story_arc >= 7 or FluffSystem.completed_arcs.has(6)) else ""]

	var sq_done := 0
	if FluffSystem.poetry_quest_stage >= 5:
		sq_done += 1
	if FluffSystem.snowflake_quest_stage >= 3:
		sq_done += 1
	if _day_clues_val != null:
		_day_clues_val.text = "%d из 2" % sq_done

	if _day_frame != null:
		_day_frame.is_gold = is_gold
		_day_frame.queue_redraw()
	if _night_frame != null:
		_night_frame.is_gold = is_gold
		_night_frame.queue_redraw()

	if _night_owner_val != null:
		_night_owner_val.text = "Дитя Терновника" if is_trep else ("Владыка Купола" if is_gold else "Хранитель Искр")
	if _night_call_val != null:
		_night_call_val.text = "Шёпот репьёв" if is_trep else ("Золотой свет" if is_gold else "Свет болот")
	if _night_state_val != null:
		_night_state_val.text = "%d%% %s" % [FluffSystem.fluffiness, "(трепух!)" if is_trep else ""]
	var total_berries := 0
	for k in FluffSystem.inventory.keys():
		total_berries += int(FluffSystem.inventory[k])
	if _night_berries_val != null:
		_night_berries_val.text = "%d шт." % total_berries
	if _night_time_val != null:
		_night_time_val.text = _last_time_txt

	if _mat != null:
		_mat.set_shader_parameter("u_is_gold", 1.0 if is_gold else 0.0)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		_hovering = true
		var safe_sz := Vector2(maxf(1.0, size.x), maxf(1.0, size.y))
		var uv := mm.position / safe_sz
		_target_pointer = Vector2(clampf((uv.x - 0.165) / 0.67, 0.0, 1.0), clampf((uv.y - 0.055) / 0.89, 0.0, 1.0))
		var raw_x := clampf((uv.x - 0.5) * 2.3, -1.0, 1.0)
		var raw_y := clampf((uv.y - 0.5) * 2.1, -1.0, 1.0)
		# Responsive curve: crisp specular reaction near center while keeping extreme tilts smooth
		var t_x := signf(raw_x) * pow(absf(raw_x), 0.86)
		var t_y := signf(raw_y) * pow(absf(raw_y), 0.88)
		_target_tilt = Vector2(t_x, t_y)
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_dragging = mb.pressed
			grab_focus()


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT:
		_hovering = false
		_dragging = false


func _process(delta: float) -> void:
	if not _active_rendering or not is_visible_in_tree():
		return

	_demo_clock += delta
	# Read arrow keys gently while visible
	var kx := Input.get_axis("ui_left", "ui_right")
	var ky := Input.get_axis("ui_up", "ui_down")
	_key_tilt = _key_tilt.lerp(Vector2(kx * 0.85, ky * 0.72), minf(1.0, delta * 9.0))

	if not _hovering and not _dragging:
		if absf(kx) > 0.05 or absf(ky) > 0.05:
			_target_tilt = _key_tilt
			_target_pointer = Vector2(0.5 + _key_tilt.x * 0.35, 0.5 + _key_tilt.y * 0.35)
		elif demo_playing:
			# 12s smooth choreography: gentle specular sweep -> glitter drift -> steep left lenticular night flip -> rest
			var p := fmod(_demo_clock, 12.0)
			if p < 4.0:
				var k := sin(p / 4.0 * PI)
				_target_tilt = Vector2(0.68 * k, -0.22 * sin(p * 1.4))
				_target_pointer = Vector2(0.25 + 0.55 * (p / 4.0), 0.30 + 0.25 * k)
			elif p < 8.5:
				var k2 := sin((p - 4.0) / 4.5 * PI)
				_target_tilt = Vector2(-0.78 * k2, 0.18 * sin(p * 1.2))
				_target_pointer = Vector2(0.80 - 0.60 * ((p - 4.0) / 4.5), 0.45)
			else:
				_target_tilt = Vector2(sin(p * 1.8) * 0.14, cos(p * 1.5) * 0.10)
				_target_pointer = Vector2(0.5 + sin(p * 1.6) * 0.22, 0.38 + cos(p * 1.3) * 0.16)
		else:
			_target_tilt = Vector2.ZERO
			_target_pointer = Vector2(0.5, 0.5)

	_tilt = _tilt.lerp(_target_tilt, minf(1.0, delta * 11.5))
	_pointer = _pointer.lerp(_target_pointer, minf(1.0, delta * 16.0))

	if _day_art != null:
		_day_art.pulse = _demo_clock
		_day_art.queue_redraw()
	if _night_art != null:
		_night_art.pulse = _demo_clock
		_night_art.queue_redraw()

	if _mat != null:
		_mat.set_shader_parameter("u_tilt", _tilt)
		_mat.set_shader_parameter("u_pointer", _pointer)
		_mat.set_shader_parameter("u_time", _demo_clock)
