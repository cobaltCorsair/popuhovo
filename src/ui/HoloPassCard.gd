class_name HoloPassCard
extends Control

## Interactive 3D-tilting Holographic Popuhovo Pass ("Пухо-паспорт") with dual
## Day Meadow / Night Magic Marshes lenticular flip, pointer-trailing pixel glitter,
## iridescent foil badges, and smooth mouse/drag/arrow-key/demo tilt physics.

const SHADER_PATH := "res://shaders/holo_pass.gdshader"
const PASS_SIZE := Vector2i(320, 480)


class DayArtCanvas extends Control:
	var pulse: float = 0.0

	func _draw() -> void:
		var s := size
		# Dawn-to-pastel meadow sky gradient bands
		var sky_bands := [
			Color("c6d8ff"),
			Color("d6e6ff"),
			Color("e8ecff"),
			Color("fae2ee"),
			Color("ffe6c8"),
		]
		var bh := s.y * 0.68 / float(sky_bands.size())
		for i in range(sky_bands.size()):
			draw_rect(Rect2(0.0, float(i) * bh, s.x, bh + 1.0), sky_bands[i])

		# Glowing warm sun with soft concentric rings
		var sun_c := Vector2(s.x * 0.76, s.y * 0.36)
		draw_circle(sun_c, 48.0 + sin(pulse * 2.0) * 2.0, Color(1.0, 0.90, 0.56, 0.20))
		draw_circle(sun_c, 34.0, Color(1.0, 0.88, 0.44, 0.36))
		draw_circle(sun_c, 22.0, Color("ffe26e"))
		draw_circle(sun_c, 15.0, Color("fff7b8"))

		# Rolling blue-lavender distant ridges & sunlit Popuhovo meadow hills
		var ridge := PackedVector2Array([
			Vector2(0, s.y * 0.66), Vector2(s.x * 0.20, s.y * 0.52),
			Vector2(s.x * 0.44, s.y * 0.62), Vector2(s.x * 0.72, s.y * 0.49),
			Vector2(s.x, s.y * 0.60), Vector2(s.x, s.y), Vector2(0, s.y),
		])
		draw_colored_polygon(ridge, Color("8a9ce0"))

		var meadow_back := PackedVector2Array([
			Vector2(0, s.y * 0.72), Vector2(s.x * 0.28, s.y * 0.62),
			Vector2(s.x * 0.56, s.y * 0.73), Vector2(s.x * 0.86, s.y * 0.64),
			Vector2(s.x, s.y * 0.70), Vector2(s.x, s.y), Vector2(0, s.y),
		])
		draw_colored_polygon(meadow_back, Color("66b46a"))

		var meadow_front := PackedVector2Array([
			Vector2(0, s.y * 0.80), Vector2(s.x * 0.36, s.y * 0.76),
			Vector2(s.x * 0.68, s.y * 0.82), Vector2(s.x, s.y * 0.75),
			Vector2(s.x, s.y), Vector2(0, s.y),
		])
		draw_colored_polygon(meadow_front, Color("4b9454"))


class NightArtCanvas extends Control:
	var pulse: float = 0.0

	func _draw() -> void:
		var s := size
		# Deep Magic Marshes twilight gradient
		var sky_bands := [
			Color("090d1c"),
			Color("111b34"),
			Color("172844"),
			Color("19364a"),
		]
		var bh := s.y * 0.74 / float(sky_bands.size())
		for i in range(sky_bands.size()):
			draw_rect(Rect2(0.0, float(i) * bh, s.x, bh + 1.0), sky_bands[i])

		# Emerald-teal-violet Aurora Borealis ribbons
		for band in range(3):
			var base_y := s.y * (0.20 + float(band) * 0.09)
			var col := Color(0.28, 0.94, 0.74, 0.22) if band != 1 else Color(0.62, 0.50, 1.0, 0.18)
			var pts := PackedVector2Array()
			for step in range(13):
				var t := float(step) / 12.0
				var x := t * s.x
				var y := base_y + sin(t * 5.2 + float(band) * 1.4 + pulse * 0.8) * 14.0
				pts.append(Vector2(x, y))
			for step in range(12, -1, -1):
				var t := float(step) / 12.0
				var x := t * s.x
				var y := base_y + 24.0 + sin(t * 5.2 + float(band) * 1.4 + pulse * 0.8) * 10.0
				pts.append(Vector2(x, y))
			draw_colored_polygon(pts, col)

		# Crisp twinkling pixel stars
		var star_coords := [
			Vector2(28, 22), Vector2(64, 38), Vector2(106, 18), Vector2(154, 42),
			Vector2(198, 26), Vector2(262, 30), Vector2(46, 72), Vector2(138, 66),
			Vector2(212, 82), Vector2(276, 68),
		]
		for sc: Vector2 in star_coords:
			draw_rect(Rect2(sc.x, sc.y, 2.0, 2.0), Color(0.86, 0.96, 1.0, 0.82))

		# Luminous crescent moon
		var moon_c := Vector2(s.x * 0.79, s.y * 0.28)
		draw_circle(moon_c, 32.0, Color(0.62, 0.96, 0.88, 0.16))
		draw_circle(moon_c, 18.0, Color("e8fff8"))
		draw_circle(moon_c + Vector2(6.0, -4.0), 15.0, Color("111b34"))

		# Dark twilight hills & marsh fireflies
		var hill := PackedVector2Array([
			Vector2(0, s.y * 0.68), Vector2(s.x * 0.24, s.y * 0.58),
			Vector2(s.x * 0.56, s.y * 0.69), Vector2(s.x * 0.84, s.y * 0.56),
			Vector2(s.x, s.y * 0.66), Vector2(s.x, s.y), Vector2(0, s.y),
		])
		draw_colored_polygon(hill, Color("0f2228"))

		var fg := PackedVector2Array([
			Vector2(0, s.y * 0.78), Vector2(s.x * 0.42, s.y * 0.74),
			Vector2(s.x * 0.75, s.y * 0.80), Vector2(s.x, s.y * 0.74),
			Vector2(s.x, s.y), Vector2(0, s.y),
		])
		draw_colored_polygon(fg, Color("0a171c"))

		for fpos: Vector2 in [Vector2(34, s.y * 0.76), Vector2(82, s.y * 0.82), Vector2(218, s.y * 0.78), Vector2(264, s.y * 0.72)]:
			draw_circle(fpos, 4.0, Color(0.56, 1.0, 0.82, 0.34))
			draw_rect(Rect2(fpos.x - 1.0, fpos.y - 1.0, 2.0, 2.0), Color("c4ffe8"))


class BarcodeAndSealCanvas extends Control:
	var is_night: bool = false
	var is_gold: bool = false

	func _draw() -> void:
		var s := size
		# Bottom-left retro barcode bars
		var bar_col := Color("d6e6ff") if is_night else Color("2a221c")
		var pattern := [3, 1, 2, 1, 1, 3, 2, 1, 3, 1, 1, 2, 3, 1, 2, 2, 1, 3, 1, 2]
		var bx := 16.0
		var by := s.y - 44.0
		for i in range(pattern.size()):
			var w := float(pattern[i]) * 2.0
			if i % 2 == 0:
				draw_rect(Rect2(bx, by, w, 24.0), bar_col)
			bx += w + 2.0
		var font := PopuhovoTheme.get_bold_font()
		if font != null:
			draw_string(font, Vector2(16.0, s.y - 10.0), "POP-2026-001", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(bar_col.r, bar_col.g, bar_col.b, 0.72))

		# Bottom-right circular foil seal
		var sc := Vector2(s.x - 48.0, s.y - 36.0)
		var ring_col := Color("ffd65c") if is_gold else (Color("74f0cb") if is_night else Color("d882a6"))
		draw_circle(sc, 21.0, Color(ring_col.r, ring_col.g, ring_col.b, 0.25))
		draw_arc(sc, 20.0, 0.0, TAU, 32, ring_col, 2.0)
		draw_arc(sc, 15.0, 0.0, TAU, 24, Color(1.0, 1.0, 1.0, 0.65), 1.2)
		if font != null:
			draw_string(font, sc + Vector2(-9.0, 5.0), "★" if is_gold else "✦", HORIZONTAL_ALIGNMENT_CENTER, 18, 16, ring_col)


var demo_playing: bool = true
var force_night: bool = false

var _display: ColorRect
var _mat: ShaderMaterial
var _day_vp: SubViewport
var _night_vp: SubViewport
var _day_art: DayArtCanvas
var _night_art: NightArtCanvas

var _day_chip_lbl: Label
var _day_portrait: AnimatedPopushokPortrait
var _day_owner_val: Label
var _day_crown_val: Label
var _day_arcs_val: Label
var _day_clues_val: Label
var _day_stamp_lbl: Label
var _day_seal: BarcodeAndSealCanvas

var _night_chip_lbl: Label
var _night_portrait: AnimatedPopushokPortrait
var _night_owner_val: Label
var _night_state_val: Label
var _night_berries_val: Label
var _night_time_val: Label
var _night_seal: BarcodeAndSealCanvas

var _tilt: Vector2 = Vector2.ZERO
var _target_tilt: Vector2 = Vector2.ZERO
var _pointer: Vector2 = Vector2(0.5, 0.5)
var _hovering: bool = false
var _dragging: bool = false
var _demo_clock: float = 0.0
var _key_tilt: Vector2 = Vector2.ZERO
var _active_rendering: bool = false
var _last_time_txt: String = "День"


func _ready() -> void:
	custom_minimum_size = Vector2(440, 500)
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_build_viewports()
	_build_shader_stage()
	EventBus.time_updated.connect(_on_time_updated)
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

	var d_root := ColorRect.new()
	d_root.size = Vector2(PASS_SIZE)
	d_root.color = Color("f3f1ec")
	_day_vp.add_child(d_root)

	_day_seal = BarcodeAndSealCanvas.new()
	_day_seal.size = Vector2(PASS_SIZE)
	d_root.add_child(_day_seal)

	var d_hdr := PopuhovoTheme.make_label("ПОПУХОВО · ПАСПОРТ", 11, Color("6c5c4e"))
	d_hdr.position = Vector2(18, 12)
	d_root.add_child(d_hdr)

	var d_no := PopuhovoTheme.make_label("№ 001", 11, Color("6c5c4e"), HORIZONTAL_ALIGNMENT_RIGHT)
	d_no.position = Vector2(212, 12)
	d_no.size = Vector2(90, 16)
	d_root.add_child(d_no)

	var d_chip := PanelContainer.new()
	d_chip.position = Vector2(18, 32)
	d_chip.custom_minimum_size = Vector2(120, 22)
	var d_chip_sb := StyleBoxFlat.new()
	d_chip_sb.bg_color = Color("e8dced")
	d_chip_sb.set_corner_radius_all(6)
	d_chip_sb.set_border_width_all(1)
	d_chip_sb.border_color = Color("b696c4")
	d_chip_sb.content_margin_left = 8
	d_chip_sb.content_margin_right = 8
	d_chip.add_theme_stylebox_override("panel", d_chip_sb)
	d_root.add_child(d_chip)
	_day_chip_lbl = PopuhovoTheme.make_label("КОРОЛЕВСКИЙ", 11, Color("3c2848"), HORIZONTAL_ALIGNMENT_CENTER, true)
	d_chip.add_child(_day_chip_lbl)

	var d_art_bg := Panel.new()
	d_art_bg.position = Vector2(16, 62)
	d_art_bg.size = Vector2(288, 186)
	var d_art_sb := StyleBoxFlat.new()
	d_art_sb.bg_color = Color("d8e6ff")
	d_art_sb.set_corner_radius_all(8)
	d_art_sb.set_border_width_all(2)
	d_art_sb.border_color = Color("cfc5b4")
	d_art_bg.add_theme_stylebox_override("panel", d_art_sb)
	d_root.add_child(d_art_bg)

	_day_art = DayArtCanvas.new()
	_day_art.position = Vector2(2, 2)
	_day_art.size = Vector2(284, 182)
	d_art_bg.add_child(_day_art)

	_day_portrait = AnimatedPopushokPortrait.new()
	_day_portrait.pixel_scale = 2
	_day_portrait.set_species("player_baby")
	d_art_bg.add_child(_day_portrait)
	_day_portrait.position = Vector2(84, 54)

	var d_title := PopuhovoTheme.make_label("Попухово", 30, Color("221c18"), HORIZONTAL_ALIGNMENT_LEFT, true)
	d_title.position = Vector2(18, 254)
	d_root.add_child(d_title)

	_day_stamp_lbl = PopuhovoTheme.make_label("'26", 26, Color("b4648c"), HORIZONTAL_ALIGNMENT_RIGHT, true)
	_day_stamp_lbl.position = Vector2(228, 256)
	_day_stamp_lbl.size = Vector2(74, 34)
	d_root.add_child(_day_stamp_lbl)

	var d_sep := ColorRect.new()
	d_sep.position = Vector2(18, 294)
	d_sep.size = Vector2(284, 1)
	d_sep.color = Color("d4ccc0")
	d_root.add_child(d_sep)

	_day_owner_val = _add_meta_pair(d_root, Vector2(18, 304), "ВЛАДЕЛЕЦ", "Юный Королевский", false)
	_day_crown_val = _add_meta_pair(d_root, Vector2(180, 304), "КОРОНА", "10% · Скромная", false)
	_day_arcs_val = _add_meta_pair(d_root, Vector2(18, 352), "ОТКРЫТЫЕ ГЛАВЫ", "I", false)
	_day_clues_val = _add_meta_pair(d_root, Vector2(180, 352), "ПОРУЧЕНИЯ", "0 / 2", false)

	# Night face SubViewport (Magic Marshes Aurora Pass)
	_night_vp = SubViewport.new()
	_night_vp.size = PASS_SIZE
	_night_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_night_vp.transparent_bg = false
	add_child(_night_vp)

	var n_root := ColorRect.new()
	n_root.size = Vector2(PASS_SIZE)
	n_root.color = Color("0d1222")
	_night_vp.add_child(n_root)

	_night_seal = BarcodeAndSealCanvas.new()
	_night_seal.size = Vector2(PASS_SIZE)
	_night_seal.is_night = true
	n_root.add_child(_night_seal)

	var n_hdr := PopuhovoTheme.make_label("НОЧНОЙ ДОЗОР · БОЛОТА", 11, Color("86b8c4"))
	n_hdr.position = Vector2(18, 12)
	n_root.add_child(n_hdr)

	var n_no := PopuhovoTheme.make_label("★ 001", 11, Color("86b8c4"), HORIZONTAL_ALIGNMENT_RIGHT)
	n_no.position = Vector2(212, 12)
	n_no.size = Vector2(90, 16)
	n_root.add_child(n_no)

	var n_chip := PanelContainer.new()
	n_chip.position = Vector2(18, 32)
	n_chip.custom_minimum_size = Vector2(128, 22)
	var n_chip_sb := StyleBoxFlat.new()
	n_chip_sb.bg_color = Color("183846")
	n_chip_sb.set_corner_radius_all(6)
	n_chip_sb.set_border_width_all(1)
	n_chip_sb.border_color = Color("56e8c2")
	n_chip_sb.content_margin_left = 8
	n_chip_sb.content_margin_right = 8
	n_chip.add_theme_stylebox_override("panel", n_chip_sb)
	n_root.add_child(n_chip)
	_night_chip_lbl = PopuhovoTheme.make_label("НОЧНОЙ ПРОПУСК", 11, Color("a6ffe6"), HORIZONTAL_ALIGNMENT_CENTER, true)
	n_chip.add_child(_night_chip_lbl)

	var n_art_bg := Panel.new()
	n_art_bg.position = Vector2(16, 62)
	n_art_bg.size = Vector2(288, 186)
	var n_art_sb := StyleBoxFlat.new()
	n_art_sb.bg_color = Color("0c1324")
	n_art_sb.set_corner_radius_all(8)
	n_art_sb.set_border_width_all(2)
	n_art_sb.border_color = Color("367888")
	n_art_bg.add_theme_stylebox_override("panel", n_art_sb)
	n_root.add_child(n_art_bg)

	_night_art = NightArtCanvas.new()
	_night_art.position = Vector2(2, 2)
	_night_art.size = Vector2(284, 182)
	n_art_bg.add_child(_night_art)

	_night_portrait = AnimatedPopushokPortrait.new()
	_night_portrait.pixel_scale = 2
	_night_portrait.set_species("player_baby")
	n_art_bg.add_child(_night_portrait)
	_night_portrait.position = Vector2(84, 54)

	var n_title := PopuhovoTheme.make_label("Свет Болот", 28, Color("e8fff8"), HORIZONTAL_ALIGNMENT_LEFT, true)
	n_title.position = Vector2(18, 254)
	n_root.add_child(n_title)

	var n_stamp := PopuhovoTheme.make_label("'26", 26, Color("66f2cb"), HORIZONTAL_ALIGNMENT_RIGHT, true)
	n_stamp.position = Vector2(228, 256)
	n_stamp.size = Vector2(74, 34)
	n_root.add_child(n_stamp)

	var n_sep := ColorRect.new()
	n_sep.position = Vector2(18, 294)
	n_sep.size = Vector2(284, 1)
	n_sep.color = Color("243c4c")
	n_root.add_child(n_sep)

	_night_owner_val = _add_meta_pair(n_root, Vector2(18, 304), "ОБЛИК В ЧАЩЕ", "Королевский", true)
	_night_state_val = _add_meta_pair(n_root, Vector2(180, 304), "ПУХЁНОСТЬ", "90%", true)
	_night_berries_val = _add_meta_pair(n_root, Vector2(18, 352), "ЗАПАС ЯГОД", "0 шт.", true)
	_night_time_val = _add_meta_pair(n_root, Vector2(180, 352), "СУТКИ В МИРЕ", "Утро", true)


func _add_meta_pair(parent: Control, pos: Vector2, kicker: String, value: String, dark: bool) -> Label:
	var k_col := Color("6e9aa8") if dark else Color("7d7265")
	var v_col := Color("ecfff8") if dark else Color("241e19")
	var k_lbl := PopuhovoTheme.make_label(kicker, 10, k_col)
	k_lbl.position = pos
	parent.add_child(k_lbl)

	var v_lbl := PopuhovoTheme.make_label(value, 14, v_col, HORIZONTAL_ALIGNMENT_LEFT, true)
	v_lbl.position = pos + Vector2(0, 14)
	v_lbl.size = Vector2(132, 22)
	parent.add_child(v_lbl)
	return v_lbl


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
	if _day_portrait != null:
		_day_portrait.set_species("trepuh_state" if is_trep else ("player_gold" if is_gold else "player_baby"), acc if not is_trep else "trepuh_burrs")
		_day_portrait.position = Vector2(84, 54)
	if _night_portrait != null:
		_night_portrait.set_species("trepuh_state" if is_trep else ("player_gold" if is_gold else "player_baby"), acc if not is_trep else "trepuh_burrs")
		_night_portrait.position = Vector2(84, 54)

	var title_txt := "Королевский попух" if is_gold else ("Затрепушённый..." if is_trep else "Юный Королевский")
	if _day_owner_val != null:
		_day_owner_val.text = title_txt
	if _day_chip_lbl != null:
		_day_chip_lbl.text = "★ ЗОЛОТОЙ СТАТУС" if is_gold else "КОРОЛЕВСКИЙ"
	if _day_crown_val != null:
		_day_crown_val.text = "%d%% · %s" % [FluffSystem.crown_progress, "Золотая" if is_gold else "Обычная"]

	var roman := ["I", "II", "III", "IV"]
	var unlocked_arcs: Array[String] = []
	for i in range(clampi(FluffSystem.story_arc, 1, 4)):
		unlocked_arcs.append(roman[i])
	if _day_arcs_val != null:
		_day_arcs_val.text = " · ".join(unlocked_arcs) + ("  ★" if (FluffSystem.story_arc >= 5 or FluffSystem.completed_arcs.has(4)) else "")

	var sq_done := 0
	if FluffSystem.poetry_quest_stage >= 5:
		sq_done += 1
	if FluffSystem.snowflake_quest_stage >= 3:
		sq_done += 1
	if _day_clues_val != null:
		_day_clues_val.text = "%d / 2 расслед." % sq_done

	if _day_seal != null:
		_day_seal.is_gold = is_gold
		_day_seal.queue_redraw()
	if _night_seal != null:
		_night_seal.is_gold = is_gold
		_night_seal.queue_redraw()

	if _night_owner_val != null:
		_night_owner_val.text = "Трепух в репьях" if is_trep else ("Золотой страж" if is_gold else "Хранитель искр")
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
		_pointer = Vector2(clampf((uv.x - 0.16) / 0.68, 0.0, 1.0), clampf((uv.y - 0.045) / 0.91, 0.0, 1.0))
		var t_x := clampf((uv.x - 0.5) * 2.2, -1.0, 1.0)
		var t_y := clampf((uv.y - 0.5) * 2.0, -1.0, 1.0)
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
			_pointer = Vector2(0.5 + _key_tilt.x * 0.35, 0.5 + _key_tilt.y * 0.35)
		elif demo_playing:
			# 12s smooth choreography: gentle specular sweep -> glitter drift -> steep left lenticular night flip -> rest
			var p := fmod(_demo_clock, 12.0)
			if p < 4.0:
				var k := sin(p / 4.0 * PI)
				_target_tilt = Vector2(0.68 * k, -0.22 * sin(p * 1.4))
				_pointer = Vector2(0.25 + 0.55 * (p / 4.0), 0.30 + 0.25 * k)
			elif p < 8.5:
				var k2 := sin((p - 4.0) / 4.5 * PI)
				_target_tilt = Vector2(-0.78 * k2, 0.18 * sin(p * 1.2))
				_pointer = Vector2(0.80 - 0.60 * ((p - 4.0) / 4.5), 0.45)
			else:
				_target_tilt = Vector2(sin(p * 1.8) * 0.14, cos(p * 1.5) * 0.10)
				_pointer = Vector2(0.5 + sin(p * 1.6) * 0.22, 0.38 + cos(p * 1.3) * 0.16)
		else:
			_target_tilt = Vector2.ZERO

	_tilt = _tilt.lerp(_target_tilt, minf(1.0, delta * 9.5))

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
