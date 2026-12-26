class_name WinterPantryTab
extends Control

## «Зимняя кладовая Попухово» — Interactive 16-bit underground root cellar & winter canning tab.
## Fits cleanly inside CulinaryWorkshopModal's TabContentHost (~928x456).
## Left side:  Live 16-bit cobblestone & oak cellar stage with 3 stocked shelves, frosty berry alcove,
##             top readiness ribbon, and interactive foreground canning table («Золотой щелчок закрутки»).
## Right side: Keeper Chernichny card + Daily Winter Ration button, 2x3 clickable shelf grid,
##             and selected-shelf lore/basket status + «Сдать из корзинки» / «Закатать!» actions.

signal pantry_stocked(result: Dictionary)
signal preserve_canned(result: Dictionary)

const PHASE_IDLE := 0
const PHASE_CANNING := 1
const PHASE_RESULT := 2

const CANNING_BEATS_GOAL := 3
const CANNING_PERFECT_NORM := 0.24
const CANNING_GOOD_NORM := 0.48
const RESULT_BANNER_DURATION := 2.25

const PATH_BG_CELLAR := "res://assets/original/ui/mw11_winter_pantry_bg.png"
const PATH_CAULDRON := "res://assets/original/props/mw11_autumn_jelly_cauldron.png"
const PATH_PORTRAIT_BLUEBERRY := "res://assets/original/ui/portrait_blueberry_popuh.png"

const PATH_CARD_WOOD := "res://assets/original/ui/ui_card_frame_wood.png"
const PATH_CARD_GOLD := "res://assets/original/ui/ui_card_frame_gold.png"
const PATH_CARD_ROYAL := "res://assets/original/ui/ui_card_frame_royal.png"
const PATH_PORTRAIT_FRAME_GOLD := "res://assets/original/ui/ui_flock_portrait_frame_gold.png"
const PATH_BTN_GOLD_NORMAL := "res://assets/original/ui/museum_btn_gold_normal.png"
const PATH_BTN_GOLD_HOVER := "res://assets/original/ui/museum_btn_gold_hover.png"
const PATH_BTN_PARCH_NORMAL := "res://assets/original/ui/ui_btn_parchment_normal.png"
const PATH_BTN_PARCH_HOVER := "res://assets/original/ui/ui_btn_parchment_hover.png"

const INK_DARK := Color("#2B1406")
const INK_WARM := Color("#4D2D15")
const INK_MUTED := Color("#6D492A")
const BLUEBERRY_PORTRAIT_BG := Color("#E5DFEE")
const MEDALLION_WARM_BG := Color("#EAD7B4")

const CANNING_SHORT_VERBS: Dictionary = {
	"jam_jars": "Закатать!",
	"dried_nuts": "Собрать сушку!",
	"autumn_jelly": "Варить в котле!",
	"potato_shrooms": "Уложить запас!",
	"frost_berries": "Заморозить!",
	"honey_herbs": "Запечатать мёд!",
}


# ==============================================================================
# CRISP LINEAR CYRILLIC OVERLAY FOR CELLAR STAGE (RIBBON, ARC UI, POPUPS)
# ==============================================================================

class _CellarTextOverlay extends Control:
	var stage: _CellarStageCanvas

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func _draw_plaque(rect: Rect2, fill_col: Color, border_col: Color, txt: String, fsz: int, text_col: Color) -> void:
		var bold_font: Font = PopuhovoTheme.get_bold_font()
		if bold_font == null:
			return
		var rx: float = floorf(rect.position.x)
		var ry: float = floorf(rect.position.y)
		var rw: float = floorf(rect.size.x)
		var rh: float = floorf(rect.size.y)
		var fa: float = clampf(fill_col.a, 0.0, 1.0)
		draw_rect(Rect2(rx, ry + 2.0, rw, rh), Color(0.05, 0.02, 0.01, 0.44 * fa))
		draw_rect(Rect2(rx, ry, rw, rh), fill_col)
		draw_rect(Rect2(rx, ry, rw, rh), Color(0.16, 0.08, 0.03, 0.94 * fa), false, 2.0)
		draw_rect(Rect2(rx + 2.0, ry + 2.0, maxf(2.0, rw - 4.0), maxf(2.0, rh - 4.0)), border_col, false, 1.3)
		var base_y: float = ry + rh * 0.5 + float(fsz) * 0.34
		var is_light: bool = fill_col.get_luminance() > 0.55
		var sh_col: Color = Color(1.0, 0.98, 0.90, 0.55 * text_col.a) if is_light else Color(0.05, 0.02, 0.01, 0.90 * text_col.a)
		draw_string(bold_font, Vector2(rx + 7.0, base_y + 1.0), txt, HORIZONTAL_ALIGNMENT_CENTER, maxf(8.0, rw - 14.0), fsz, sh_col)
		draw_string(bold_font, Vector2(rx + 6.0, base_y), txt, HORIZONTAL_ALIGNMENT_CENTER, maxf(8.0, rw - 14.0), fsz, text_col)

	func _draw_diamond(center: Vector2, r: float, fill_col: Color, border_col: Color) -> void:
		var pts := PackedVector2Array([
			center + Vector2(0.0, -r),
			center + Vector2(r, 0.0),
			center + Vector2(0.0, r),
			center + Vector2(-r, 0.0),
		])
		draw_colored_polygon(pts, fill_col)
		var closed := PackedVector2Array(pts)
		closed.append(pts[0])
		draw_polyline(closed, border_col, 1.3, true)

	func _draw() -> void:
		if stage == null:
			return
		var w: float = size.x
		var h: float = size.y
		if w < 24.0 or h < 24.0:
			return

		var bold_font: Font = PopuhovoTheme.get_bold_font()
		var pct: int = clampi(int(stage.summary.get("readiness_pct", 0)), 0, 100)
		var newcomers: int = clampi(int(stage.summary.get("newcomers_fed", 0)), 0, 10)

		# 1. Top Carved Dark-Wood Readiness Ribbon over ceiling beams
		var rib_x: float = 10.0
		var rib_y: float = 8.0
		var rib_w: float = w - 20.0
		var rib_h: float = 46.0
		draw_rect(Rect2(rib_x, rib_y + 2.0, rib_w, rib_h), Color(0.04, 0.02, 0.01, 0.50))
		draw_rect(Rect2(rib_x, rib_y, rib_w, rib_h), Color(0.14, 0.08, 0.04, 0.92))
		draw_rect(Rect2(rib_x, rib_y, rib_w, rib_h), Color("#3B210E"), false, 2.0)
		draw_rect(Rect2(rib_x + 2.0, rib_y + 2.0, rib_w - 4.0, rib_h - 4.0), Color("#D8A64E"), false, 1.3)

		var hdr_txt: String = "Готовность к зиме: %d%% · Запас на %d/10 новичков" % [pct, newcomers]
		if bold_font != null:
			draw_string(bold_font, Vector2(rib_x + 9.0, rib_y + 20.0), hdr_txt, HORIZONTAL_ALIGNMENT_CENTER, rib_w - 18.0, 12, Color(0.05, 0.02, 0.01, 0.92))
			draw_string(bold_font, Vector2(rib_x + 8.0, rib_y + 19.0), hdr_txt, HORIZONTAL_ALIGNMENT_CENTER, rib_w - 18.0, 12, Color("#FFF4CE"))

		# Emerald-gold sleek progress bar with 4 diamond milestone ticks (25%, 50%, 75%, 100%)
		var bar_x: float = rib_x + 14.0
		var bar_y: float = rib_y + 28.0
		var bar_w: float = rib_w - 28.0
		var bar_h: float = 10.0
		draw_rect(Rect2(bar_x, bar_y, bar_w, bar_h), Color(0.07, 0.04, 0.02, 0.95))
		draw_rect(Rect2(bar_x, bar_y, bar_w, bar_h), Color("#7D5627"), false, 1.2)

		var fill_frac: float = clampf(float(pct) / 100.0, 0.0, 1.0)
		var fill_w: float = maxf(0.0, (bar_w - 2.0) * fill_frac)
		if fill_w > 1.0:
			var segs: int = 12
			var seg_w: float = fill_w / float(segs)
			for si: int in range(segs):
				var t0: float = float(si) / float(segs)
				var col_s: Color = Color("#3FA85B").lerp(Color("#F6CE4B"), t0)
				draw_rect(Rect2(bar_x + 1.0 + float(si) * seg_w, bar_y + 1.0, ceilf(seg_w), bar_h - 2.0), col_s)
			draw_rect(Rect2(bar_x + 1.0, bar_y + 1.0, fill_w, 3.0), Color(1.0, 0.99, 0.88, 0.34))

		var milestones: Array[int] = [25, 50, 75, 100]
		for m_val: int in milestones:
			var mx: float = bar_x + bar_w * (float(m_val) / 100.0)
			var my: float = bar_y + bar_h * 0.5
			var reached: bool = pct >= m_val
			var d_fill: Color = Color("#FFE36E") if reached else Color("#59402B")
			var d_bord: Color = Color("#FFFBE0") if reached else Color("#A58255")
			_draw_diamond(Vector2(mx, my), 5.2 if reached else 4.2, d_fill, d_bord)

		# 2. Hovered shelf tiny tooltip pill (idle only)
		if stage.phase == PHASE_IDLE and not stage.hovered_cat_id.is_empty():
			var h_cat: Dictionary = stage.get_category_by_id(stage.hovered_cat_id)
			if not h_cat.is_empty():
				var hr: Rect2 = stage.get_shelf_hit_rect(stage.hovered_cat_id)
				var pill_txt: String = "%s (%d/%d)" % [str(h_cat.get("title", "")), int(h_cat.get("stock", 0)), int(h_cat.get("goal", 4))]
				var pw: float = clampf(float(pill_txt.length()) * 7.2 + 18.0, 126.0, 210.0)
				var px: float = clampf(hr.get_center().x - pw * 0.5, 10.0, w - pw - 10.0)
				var py: float = clampf(hr.position.y - 22.0, 58.0, h - 74.0)
				_draw_plaque(Rect2(px, py, pw, 20.0), Color(0.16, 0.09, 0.04, 0.92), Color("#E8B956"), pill_txt, 11, Color("#FFF4CE"))

		# 3. Phase-specific foreground ribbons
		if stage.phase == PHASE_IDLE:
			var prompt_txt: String = "Нажми «Закатать» или [Пробел]!"
			var pw_i: float = clampf(w - 56.0, 240.0, 314.0)
			_draw_plaque(
				Rect2((w - pw_i) * 0.5, h - 34.0, pw_i, 26.0),
				Color(0.16, 0.09, 0.04, 0.92),
				Color("#E5B652"),
				prompt_txt,
				12,
				Color("#FFF2C6")
			)
		elif stage.phase == PHASE_CANNING:
			var in_perf: bool = absf(stage.canning_pendulum_norm) <= CANNING_PERFECT_NORM
			var in_good: bool = absf(stage.canning_pendulum_norm) <= CANNING_GOOD_NORM
			var beat_num: int = mini(stage.canning_beat_idx + 1, CANNING_BEATS_GOAL)
			var call_txt: String = ""
			if stage.selected_cat_id == "autumn_jelly":
				call_txt = "✦ ПОМЕШАЙ ЧЕРЕЗ СЕТКУ! (%d/3) ✦" % beat_num if in_perf else "Золотой щелчок: шаг %d / 3 · [Пробел]" % beat_num
			else:
				call_txt = "✦ ЩЁЛК В ЗОЛОТО! (%d/3) ✦" % beat_num if in_perf else "Золотой щелчок закрутки: %d / 3 · [Пробел]" % beat_num
			var fill_c: Color = Color(0.36, 0.22, 0.03, 0.95) if in_perf else (Color(0.24, 0.16, 0.04, 0.93) if in_good else Color(0.15, 0.09, 0.04, 0.92))
			var bord_c: Color = Color("#FFE97D") if in_perf else Color("#D8A64E")
			var pw_c: float = clampf(w - 28.0, 270.0, 368.0)
			_draw_plaque(Rect2((w - pw_c) * 0.5, h - 34.0, pw_c, 26.0), fill_c, bord_c, call_txt, 12, Color("#FFF9DB"))
		elif stage.phase == PHASE_RESULT:
			var star_s: String = "★".repeat(stage.result_stars) + "☆".repeat(3 - stage.result_stars)
			var res_txt: String = "%s  %s (+%d на полку!)" % [star_s, stage.result_banner_label, stage.result_units_added]
			var rw_r: float = clampf(w - 24.0, 260.0, 412.0)
			_draw_plaque(
				Rect2((w - rw_r) * 0.5, h - 40.0, rw_r, 32.0),
				Color(0.99, 0.95, 0.84, 0.97),
				Color("#D69428"),
				res_txt,
				13,
				INK_DARK
			)

		# 4. Floating hit/stock popups
		if bold_font != null:
			for fp: Dictionary in stage.float_popups:
				var fage: float = float(fp.get("age", 0.0))
				var flife: float = maxf(0.01, float(fp.get("life", 0.9)))
				var ft: float = clampf(fage / flife, 0.0, 1.0)
				var fa: float = sin(minf(ft * 3.6, 1.0) * PI * 0.5) * (1.0 - ft * ft)
				var fpos: Vector2 = fp["pos"]
				var ftxt: String = str(fp.get("text", ""))
				var fcol: Color = fp.get("color", Color("#FFE47A"))
				var dpos := Vector2(fpos.x - 84.0, fpos.y)
				draw_string(bold_font, dpos + Vector2(1.0, 1.5), ftxt, HORIZONTAL_ALIGNMENT_CENTER, 168.0, 14, Color(0.06, 0.02, 0.01, 0.92 * fa))
				draw_string(bold_font, dpos, ftxt, HORIZONTAL_ALIGNMENT_CENTER, 168.0, 14, Color(fcol.r, fcol.g, fcol.b, fa))


# ==============================================================================
# LIVE INTERACTIVE 16-BIT CELLAR & CANNING STAGE CANVAS
# ==============================================================================

class _CellarStageCanvas extends Control:
	signal shelf_clicked(cat_id: String)
	signal table_action_clicked()

	# Slight left-wall crop so ALL 3 wooden shelves AND the right frosty stone alcove are 100% visible!
	const BG_SRC_RECT := Rect2(64.0, 0.0, 576.0, 480.0)

	var bg_tex: Texture2D
	var cauldron_tex: Texture2D
	var sprite_by_cat: Dictionary = {}  # cat_id -> Texture2D

	var categories: Array[Dictionary] = []
	var summary: Dictionary = {}
	var selected_cat_id: String = "jam_jars"
	var hovered_cat_id: String = ""

	var phase: int = PHASE_IDLE
	var clock: float = 0.0

	# Canning mini-game state (3-step «Золотой щелчок закрутки»)
	var canning_beat_idx: int = 0
	var canning_pendulum_phase: float = 0.0
	var canning_pendulum_norm: float = 0.0  # -1.0 .. +1.0
	var canning_beat_results: Array[int] = []  # each: 2=perfect, 1=good, 0=ok
	var canning_hit_flash: float = 0.0
	var canning_table_bounce: float = 0.0

	# Result celebration state
	var result_stars: int = 3
	var result_units_added: int = 1
	var result_banner_label: String = "Отличная заготовка!"
	var result_timer: float = 0.0

	# Per-shelf pop anim & shared particles
	var shelf_pop_anim: Dictionary = {}  # cat_id -> float 0..1
	var particles: Array[Dictionary] = []
	var float_popups: Array[Dictionary] = []

	var _text_overlay: _CellarTextOverlay

	func _init() -> void:
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_STOP
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _ready() -> void:
		_text_overlay = _CellarTextOverlay.new()
		_text_overlay.stage = self
		add_child(_text_overlay)

	func get_category_by_id(cat_id: String) -> Dictionary:
		for c: Dictionary in categories:
			if str(c.get("id", "")) == cat_id:
				return c
		return {}

	func get_shelf_hit_rect(cat_id: String) -> Rect2:
		var w: float = maxf(size.x, 320.0)
		var h: float = maxf(size.y, 260.0)
		match cat_id:
			"jam_jars":
				return Rect2(w * 0.145, h * 0.295, w * 0.295, h * 0.125)
			"honey_herbs":
				return Rect2(w * 0.455, h * 0.295, w * 0.295, h * 0.125)
			"dried_nuts":
				return Rect2(w * 0.145, h * 0.425, w * 0.295, h * 0.125)
			"autumn_jelly":
				return Rect2(w * 0.455, h * 0.425, w * 0.295, h * 0.125)
			"potato_shrooms":
				return Rect2(w * 0.145, h * 0.555, w * 0.450, h * 0.128)
			"frost_berries":
				return Rect2(w * 0.832, h * 0.395, w * 0.156, h * 0.245)
			_:
				return Rect2(w * 0.145, h * 0.295, w * 0.295, h * 0.125)

	func get_shelf_anchor_center(cat_id: String) -> Vector2:
		return get_shelf_hit_rect(cat_id).get_center()

	func trigger_shelf_pop(cat_id: String, msg: String = "", col: Color = Color("#FFE37A")) -> void:
		shelf_pop_anim[cat_id] = 1.0
		var pos: Vector2 = get_shelf_anchor_center(cat_id)
		spawn_sparkles(pos, Color("#FFE47A"), Color("#8EE8A4") if cat_id != "frost_berries" else Color("#9EEBFF"), 14, 72.0)
		if not msg.is_empty():
			add_float_popup(msg, pos + Vector2(0.0, -14.0), col)

	func add_float_popup(txt: String, pos: Vector2, col: Color) -> void:
		float_popups.append({
			"text": txt,
			"pos": pos,
			"vy": -34.0,
			"age": 0.0,
			"life": 1.0,
			"color": col,
		})

	func spawn_sparkles(origin: Vector2, col_a: Color, col_b: Color, count: int = 12, speed: float = 78.0) -> void:
		for i: int in range(count):
			var ang: float = TAU * float(i) / float(maxi(1, count)) + randf_range(-0.32, 0.32)
			var spd: float = randf_range(speed * 0.45, speed * 1.15)
			particles.append({
				"pos": origin + Vector2(randf_range(-8.0, 8.0), randf_range(-6.0, 6.0)),
				"vel": Vector2(cos(ang) * spd, sin(ang) * spd - 24.0),
				"age": 0.0,
				"life": randf_range(0.45, 0.95),
				"size": randf_range(2.6, 5.2),
				"color": col_a if (i % 2 == 0) else col_b,
				"star": (i % 2 == 0),
			})

	func step(delta: float) -> void:
		clock += delta
		if canning_hit_flash > 0.0:
			canning_hit_flash = maxf(0.0, canning_hit_flash - delta * 3.4)
		if canning_table_bounce > 0.0:
			canning_table_bounce = maxf(0.0, canning_table_bounce - delta * 3.2)

		for cid: Variant in shelf_pop_anim.keys():
			var v: float = float(shelf_pop_anim[cid])
			if v > 0.0:
				shelf_pop_anim[cid] = maxf(0.0, v - delta * 2.4)

		for i: int in range(particles.size() - 1, -1, -1):
			var p: Dictionary = particles[i]
			var age: float = float(p["age"]) + delta
			if age >= float(p["life"]):
				particles.remove_at(i)
			else:
				p["age"] = age
				var vel: Vector2 = p["vel"]
				vel.y += 58.0 * delta
				p["vel"] = vel
				p["pos"] = p["pos"] + vel * delta

		for i: int in range(float_popups.size() - 1, -1, -1):
			var fp: Dictionary = float_popups[i]
			var age: float = float(fp["age"]) + delta
			if age >= float(fp["life"]):
				float_popups.remove_at(i)
			else:
				fp["age"] = age
				var pos: Vector2 = fp["pos"]
				pos.y += float(fp["vy"]) * delta
				fp["pos"] = pos

		queue_redraw()
		if _text_overlay != null:
			_text_overlay.queue_redraw()

	func _find_shelf_at(mpos: Vector2) -> String:
		for c: Dictionary in categories:
			var cid: String = str(c.get("id", ""))
			if get_shelf_hit_rect(cid).has_point(mpos):
				return cid
		return ""

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseMotion:
			var mpos: Vector2 = (event as InputEventMouseMotion).position
			if phase == PHASE_IDLE:
				hovered_cat_id = _find_shelf_at(mpos)
			else:
				hovered_cat_id = ""
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		elif event is InputEventMouseButton:
			var mb: InputEventMouseButton = event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				if phase == PHASE_CANNING or phase == PHASE_RESULT:
					table_action_clicked.emit()
					accept_event()
					return
				var hit_cat: String = _find_shelf_at(mb.position)
				if not hit_cat.is_empty():
					shelf_clicked.emit(hit_cat)
					accept_event()
					return
				# Clicking anywhere on the oak table or cellar floor starts canning!
				table_action_clicked.emit()
				accept_event()

	func _draw_ellipse(center: Vector2, rx: float, ry: float, col: Color, segs: int = 20) -> void:
		if rx <= 0.3 or ry <= 0.3 or col.a <= 0.004:
			return
		var pts := PackedVector2Array()
		pts.resize(segs)
		for i: int in range(segs):
			var a: float = TAU * float(i) / float(segs)
			pts[i] = Vector2(center.x + cos(a) * rx, center.y + sin(a) * ry)
		draw_colored_polygon(pts, col)

	func _draw_star_4pt(center: Vector2, arm: float, col: Color, core_col: Color) -> void:
		var pts := PackedVector2Array([
			center + Vector2(0.0, -arm),
			center + Vector2(arm * 0.28, -arm * 0.28),
			center + Vector2(arm, 0.0),
			center + Vector2(arm * 0.28, arm * 0.28),
			center + Vector2(0.0, arm),
			center + Vector2(-arm * 0.28, arm * 0.28),
			center + Vector2(-arm, 0.0),
			center + Vector2(-arm * 0.28, -arm * 0.28),
		])
		draw_colored_polygon(pts, col)
		draw_circle(center, maxf(1.4, arm * 0.22), core_col)

	func _draw_corner_brackets(rect: Rect2, col: Color, arm: float = 9.0, width: float = 2.0) -> void:
		var x0: float = rect.position.x
		var y0: float = rect.position.y
		var x1: float = rect.end.x
		var y1: float = rect.end.y
		draw_line(Vector2(x0, y0), Vector2(x0 + arm, y0), col, width)
		draw_line(Vector2(x0, y0), Vector2(x0, y0 + arm), col, width)
		draw_line(Vector2(x1, y0), Vector2(x1 - arm, y0), col, width)
		draw_line(Vector2(x1, y0), Vector2(x1, y0 + arm), col, width)
		draw_line(Vector2(x0, y1), Vector2(x0 + arm, y1), col, width)
		draw_line(Vector2(x0, y1), Vector2(x0, y1 - arm), col, width)
		draw_line(Vector2(x1, y1), Vector2(x1 - arm, y1), col, width)
		draw_line(Vector2(x1, y1), Vector2(x1, y1 - arm), col, width)

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w < 16.0 or h < 16.0:
			return

		# 1. Cellar Background (`mw11_winter_pantry_bg.png`) cleanly framed so shelves & frosty alcove both shine!
		if bg_tex != null:
			draw_texture_rect_region(bg_tex, Rect2(Vector2.ZERO, size), BG_SRC_RECT)
		else:
			draw_rect(Rect2(Vector2.ZERO, size), Color("#2B1C12"))

		# Subtle warm hanging lantern glow pulses along ceiling
		var lantern_xs: Array[float] = [0.163, 0.244, 0.642, 0.724]
		var lantern_ys: Array[float] = [0.225, 0.312, 0.312, 0.225]
		for li: int in range(lantern_xs.size()):
			var fl: float = 0.78 + 0.22 * sin(clock * 3.8 + float(li) * 1.7)
			var lpos := Vector2(w * lantern_xs[li], h * lantern_ys[li])
			_draw_ellipse(lpos, 32.0 * fl, 26.0 * fl, Color(1.0, 0.80, 0.32, 0.14 * fl), 18)

		# Subtle icy shimmer inside the right-wall frosty stone alcove
		var alc_center := Vector2(w * 0.908, h * 0.525)
		var frost_pulse: float = 0.75 + 0.25 * sin(clock * 2.4)
		_draw_ellipse(alc_center, w * 0.068, h * 0.115, Color(0.62, 0.88, 1.0, 0.14 * frost_pulse), 18)
		for fi: int in range(4):
			var flife: float = fmod(clock * 0.42 + float(fi) * 0.25, 1.0)
			var fx: float = w * (0.865 + fmod(float(fi) * 0.31 + sin(clock + float(fi)) * 0.08, 0.095))
			var fy: float = h * (0.42 + flife * 0.20)
			var fa: float = sin(flife * PI) * 0.72
			_draw_star_4pt(Vector2(fx, fy), 2.8, Color(0.84, 0.97, 1.0, fa), Color(1.0, 1.0, 1.0, fa))

		# 2. Live Dynamic 3-Shelf + Frosty Alcove Visual Stocking (all 6 categories!)
		for cat: Dictionary in categories:
			_draw_shelf_category(cat, w, h)

		# 3. Foreground Oak Canning Table Centerpiece & Mini-Game
		_draw_foreground_table_stage(w, h)

		# 4. Particles on top
		for p: Dictionary in particles:
			var t: float = clampf(float(p["age"]) / maxf(0.01, float(p["life"])), 0.0, 1.0)
			var a: float = sin(minf(t * 4.0, 1.0) * PI * 0.5) * (1.0 - t)
			var col: Color = p["color"]
			var sz: float = float(p["size"]) * (1.0 - t * 0.3)
			if bool(p.get("star", false)):
				_draw_star_4pt(p["pos"], sz * 1.45, Color(col.r, col.g, col.b, a), Color(1.0, 0.99, 0.92, a))
			else:
				draw_circle(p["pos"], sz, Color(col.r, col.g, col.b, a))

		# Warm dark-wood inner frame trim
		draw_rect(Rect2(1.0, 1.0, w - 2.0, h - 2.0), Color("#4E2B12"), false, 2.0)

	func _draw_shelf_category(cat: Dictionary, w: float, h: float) -> void:
		var cid: String = str(cat.get("id", ""))
		var stock: int = maxi(0, int(cat.get("stock", 0)))
		var is_sel: bool = (cid == selected_cat_id)
		var is_hov: bool = (cid == hovered_cat_id and phase == PHASE_IDLE)
		var tex: Texture2D = sprite_by_cat.get(cid, null) as Texture2D
		var hit_rect: Rect2 = get_shelf_hit_rect(cid)
		var pop_t: float = float(shelf_pop_anim.get(cid, 0.0))
		var pop_scale: float = 1.0 + sin(clampf(pop_t, 0.0, 1.0) * PI) * 0.24

		# Selected / Hovered lantern glow aura
		if is_sel:
			var pulse: float = 0.78 + 0.22 * sin(clock * 4.2)
			var aura_col: Color = Color(0.65, 0.92, 1.0, 0.24 * pulse) if cid == "frost_berries" else Color(1.0, 0.84, 0.34, 0.24 * pulse)
			_draw_ellipse(hit_rect.get_center(), hit_rect.size.x * 0.52, hit_rect.size.y * 0.54, aura_col, 22)
			var br_col: Color = Color(0.75, 0.96, 1.0, 0.88) if cid == "frost_berries" else Color(1.0, 0.88, 0.42, 0.90)
			_draw_corner_brackets(hit_rect.grow(-2.0), br_col, 8.0, 2.0)
		elif is_hov:
			_draw_ellipse(hit_rect.get_center(), hit_rect.size.x * 0.46, hit_rect.size.y * 0.44, Color(1.0, 0.92, 0.65, 0.14), 18)

		if tex == null:
			return
		var aspect: float = float(tex.get_width()) / maxf(1.0, float(tex.get_height()))

		# Special frosty stone alcove stacking for frost_berries
		if cid == "frost_berries":
			var sill_y: float = h * 0.625
			var cx: float = w * 0.908
			if stock <= 0:
				var gh: float = 34.0
				var gw: float = gh * aspect
				draw_texture_rect(tex, Rect2(floorf(cx - gw * 0.5), floorf(sill_y - gh), gw, gh), false, Color(0.85, 0.96, 1.0, 0.22))
			else:
				var count: int = mini(stock, 4)
				var crate_h: float = 28.0 if count >= 2 else 34.0
				var crate_w: float = crate_h * aspect
				var offsets: Array[Vector2] = []
				if count == 1:
					offsets = [Vector2(0.0, 0.0)]
				elif count == 2:
					offsets = [Vector2(-12.0, 0.0), Vector2(12.0, 1.0)]
				elif count == 3:
					offsets = [Vector2(-13.0, 0.0), Vector2(13.0, 0.0), Vector2(0.0, -21.0)]
				else:
					offsets = [Vector2(-13.0, 0.0), Vector2(13.0, 0.0), Vector2(-11.0, -21.0), Vector2(11.0, -21.0)]
				for idx: int in range(offsets.size()):
					var sc_i: float = pop_scale if idx == offsets.size() - 1 else 1.0
					var dw: float = crate_w * sc_i
					var dh: float = crate_h * sc_i
					var px: float = floorf(cx + offsets[idx].x - dw * 0.5)
					var py: float = floorf(sill_y + offsets[idx].y - dh)
					_draw_ellipse(Vector2(px + dw * 0.5, py + dh - 2.0), dw * 0.42, 3.5, Color(0.06, 0.14, 0.24, 0.42), 12)
					draw_texture_rect(tex, Rect2(px, py, dw, dh), false)
			return

		# Wide oak shelves (jam_jars, honey_herbs, dried_nuts, autumn_jelly, potato_shrooms)
		var shelf_y: float = h * 0.410
		var x_left: float = w * 0.172
		var x_right: float = w * 0.422
		match cid:
			"jam_jars":
				shelf_y = h * 0.410
				x_left = w * 0.172
				x_right = w * 0.422
			"honey_herbs":
				shelf_y = h * 0.410
				x_left = w * 0.482
				x_right = w * 0.728
			"dried_nuts":
				shelf_y = h * 0.542
				x_left = w * 0.172
				x_right = w * 0.422
			"autumn_jelly":
				shelf_y = h * 0.542
				x_left = w * 0.482
				x_right = w * 0.728
			"potato_shrooms":
				shelf_y = h * 0.670
				x_left = w * 0.175
				x_right = w * 0.555

		var base_h: float = 36.0 if cid == "autumn_jelly" else 34.0
		var base_w: float = base_h * aspect

		if stock <= 0:
			# Subtle faint ghost outline showing where preserves will sit!
			var gx: float = floorf((x_left + x_right) * 0.5 - base_w * 0.5)
			var gy: float = floorf(shelf_y - base_h)
			draw_texture_rect(tex, Rect2(gx, gy, base_w, base_h), false, Color(1.0, 0.95, 0.80, 0.19))
			return

		var count_w: int = mini(stock, 4)
		for i: int in range(count_w):
			var frac: float = 0.5 if count_w == 1 else float(i) / float(count_w - 1)
			var pad: float = base_w * 0.36
			var cx_i: float = lerpf(x_left + pad, x_right - pad, frac)
			var stagger_y: float = -1.5 if (i % 2 == 1) else 0.0
			var sc_j: float = pop_scale if i == count_w - 1 else 1.0
			var dw: float = base_w * sc_j
			var dh: float = base_h * sc_j
			var px: float = floorf(cx_i - dw * 0.5)
			var py: float = floorf(shelf_y - dh + stagger_y)
			_draw_ellipse(Vector2(cx_i, shelf_y - 1.5), dw * 0.40, 3.8, Color(0.10, 0.05, 0.02, 0.46), 14)
			draw_texture_rect(tex, Rect2(px, py, dw, dh), false)

	func _draw_foreground_table_stage(w: float, h: float) -> void:
		var tbl_cx: float = w * 0.445
		var tbl_y: float = h * 0.892
		var is_jelly: bool = (selected_cat_id == "autumn_jelly")
		var bounce_y: float = -sin(clampf(canning_table_bounce, 0.0, 1.0) * PI) * 10.0
		var bounce_sc: float = 1.0 + sin(clampf(canning_table_bounce, 0.0, 1.0) * PI) * 0.11

		# Soft lantern/hearth spotlight on foreground oak canning table
		var halo_col: Color = Color(1.0, 0.72, 0.24, 0.24) if is_jelly else Color(1.0, 0.88, 0.46, 0.18)
		if phase == PHASE_RESULT:
			halo_col = Color(1.0, 0.90, 0.36, 0.36)
		_draw_ellipse(Vector2(tbl_cx, tbl_y - 26.0), 74.0, 36.0, halo_col, 24)
		_draw_ellipse(Vector2(tbl_cx, tbl_y + 2.0), 54.0, 10.0, Color(0.10, 0.05, 0.02, 0.46), 20)

		# Centerpiece sprite on the oak foreground table
		if is_jelly and cauldron_tex != null:
			var ch: float = 96.0 * bounce_sc
			var cw: float = ch * (float(cauldron_tex.get_width()) / maxf(1.0, float(cauldron_tex.get_height())))
			var idle_bob: float = sin(clock * 2.5) * 1.4
			var draw_r := Rect2(floorf(tbl_cx - cw * 0.5), floorf(tbl_y - ch + 8.0 + bounce_y + idle_bob), cw, ch)
			draw_texture_rect(cauldron_tex, draw_r, false)

			# Golden-twine protective safety-net shimmer & bubbling steam over the cauldron rim!
			var rim_c := Vector2(tbl_cx, draw_r.position.y + ch * 0.24)
			var net_pulse: float = 0.55 + 0.45 * sin(clock * (7.2 if phase == PHASE_CANNING else 3.2))
			_draw_ellipse(rim_c, cw * 0.34, ch * 0.13, Color(1.0, 0.86, 0.34, 0.18 * net_pulse), 20)
			# Twinkling golden safety-net knots
			for ni: int in range(5):
				var fn: float = float(ni) - 2.0
				var nx: float = rim_c.x + fn * 14.0
				var ny: float = rim_c.y + sin(clock * 4.5 + fn * 1.8) * 3.0
				var na: float = (0.45 + 0.55 * sin(clock * 5.6 + fn * 2.1)) * (1.0 if phase == PHASE_CANNING else 0.72)
				_draw_star_4pt(Vector2(nx, ny), 3.6 if phase == PHASE_CANNING else 2.6, Color(1.0, 0.90, 0.42, na), Color(1.0, 1.0, 0.95, na))

			# Rising warm amber steam & bubbles
			var steam_cnt: int = 5 if phase == PHASE_CANNING else 3
			for si: int in range(steam_cnt):
				var sl: float = fmod(clock * (0.95 if phase == PHASE_CANNING else 0.48) + float(si) * (1.0 / float(steam_cnt)), 1.0)
				var sx: float = rim_c.x + sin(clock * 3.6 + float(si) * 2.2) * 20.0 + (float(si) - float(steam_cnt) * 0.5) * 6.0
				var sy: float = rim_c.y - 4.0 - sl * (42.0 if phase == PHASE_CANNING else 26.0)
				var sa: float = sin(sl * PI) * (0.68 if phase == PHASE_CANNING else 0.42)
				_draw_ellipse(Vector2(sx, sy), 5.0 + sl * 4.0, 3.2 + sl * 2.5, Color(1.0, 0.92, 0.72, sa), 12)
		else:
			var sel_tex: Texture2D = sprite_by_cat.get(selected_cat_id, null) as Texture2D
			if sel_tex != null:
				var sh: float = 68.0 * bounce_sc
				var sw: float = sh * (float(sel_tex.get_width()) / maxf(1.0, float(sel_tex.get_height())))
				var idle_bob: float = sin(clock * 2.8) * 1.8
				draw_texture_rect(
					sel_tex,
					Rect2(floorf(tbl_cx - sw * 0.5), floorf(tbl_y - sh + 2.0 + bounce_y + idle_bob), sw, sh),
					false
				)

		# Active 3-step «Золотой щелчок закрутки» brass pendulum arc gauge during PHASE_CANNING!
		if phase == PHASE_CANNING:
			_draw_canning_pendulum_arc(Vector2(tbl_cx, tbl_y - 34.0))

	func _draw_canning_pendulum_arc(arc_center: Vector2) -> void:
		var radius: float = 70.0
		var ang_start: float = deg_to_rad(-146.0)
		var ang_end: float = deg_to_rad(-34.0)
		var ang_mid: float = deg_to_rad(-90.0)
		var half_span: float = (ang_end - ang_start) * 0.5

		# Soft dark-wood backdrop strip behind arc for instant contrast
		draw_arc(arc_center, radius, ang_start - 0.04, ang_end + 0.04, 36, Color(0.11, 0.06, 0.02, 0.88), 16.0, true)
		draw_arc(arc_center, radius, ang_start, ang_end, 36, Color("#5E3A1C"), 11.0, true)
		draw_arc(arc_center, radius, ang_start, ang_end, 36, Color("#B9843B"), 2.0, true)

		# Good amber zone & Perfect emerald-gold center target zone
		var good_span: float = half_span * CANNING_GOOD_NORM
		var perf_span: float = half_span * CANNING_PERFECT_NORM
		draw_arc(arc_center, radius, ang_mid - good_span, ang_mid + good_span, 24, Color("#E3A336"), 10.0, true)
		draw_arc(arc_center, radius, ang_mid - perf_span, ang_mid + perf_span, 20, Color("#56C468"), 10.0, true)
		draw_arc(arc_center, radius, ang_mid - perf_span * 0.55, ang_mid + perf_span * 0.55, 16, Color("#FFE76A"), 6.0, true)

		# Center gold notch diamond
		var top_pt: Vector2 = arc_center + Vector2(0.0, -radius)
		draw_line(top_pt + Vector2(0.0, -8.0), top_pt + Vector2(0.0, 8.0), Color("#FFFCE0"), 2.2)

		# Sweeping brass pendulum ring / jewel needle
		var needle_ang: float = ang_mid + canning_pendulum_norm * half_span
		var needle_pos: Vector2 = arc_center + Vector2(cos(needle_ang), sin(needle_ang)) * radius
		var in_perf: bool = absf(canning_pendulum_norm) <= CANNING_PERFECT_NORM
		var ring_col: Color = Color("#FFF49A") if in_perf else Color("#FFD564")

		# Brass pendulum arm from pivot
		draw_line(arc_center + Vector2(cos(needle_ang), sin(needle_ang)) * (radius - 22.0), needle_pos, Color("#3A1D0A"), 5.0)
		draw_line(arc_center + Vector2(cos(needle_ang), sin(needle_ang)) * (radius - 22.0), needle_pos, Color("#E7B44C"), 2.4)

		# Gleaming brass ring cursor
		draw_circle(needle_pos, 11.5 + canning_hit_flash * 4.0, Color(0.14, 0.07, 0.02, 0.90))
		draw_circle(needle_pos, 9.0 + canning_hit_flash * 3.0, ring_col)
		draw_circle(needle_pos, 4.5, Color("#FFFFFF") if in_perf else Color("#9C5812"))

		# 3 Beat Pips cleanly centered below the arc
		var pip_y: float = arc_center.y - 18.0
		for bi: int in range(CANNING_BEATS_GOAL):
			var bx: float = arc_center.x + (float(bi) - 1.0) * 24.0
			var bpos := Vector2(bx, pip_y)
			draw_circle(bpos, 8.0, Color(0.12, 0.06, 0.02, 0.90))
			if bi < canning_beat_results.size():
				var score: int = canning_beat_results[bi]
				var pcol: Color = Color("#FFE35A") if score >= 2 else (Color("#64CC70") if score == 1 else Color("#D89D58"))
				draw_circle(bpos, 6.0, pcol)
				if score >= 2:
					_draw_star_4pt(bpos, 4.5, Color("#FFFCE0"), Color("#FFFFFF"))
			elif bi == canning_beat_idx:
				var pulse_r: float = 5.5 + 1.0 * sin(clock * 8.0)
				draw_circle(bpos, pulse_r, Color("#E9B84E"))
			else:
				draw_circle(bpos, 5.2, Color("#4E3522"))


# ==============================================================================
# TAB STATE & WIDGETS
# ==============================================================================

var _tex_cache: Dictionary = {}
var _categories: Array[Dictionary] = []
var _summary: Dictionary = {}
var _selected_cat_id: String = "jam_jars"

var _phase: int = PHASE_IDLE
var _beat_pause_timer: float = 0.0
var _result_timer: float = 0.0

var _stage: _CellarStageCanvas

# Right side widgets
var _keeper_tier_lbl: Label
var _keeper_quote_lbl: Label
var _ration_btn: Button

var _shelf_cards: Dictionary = {}  # cat_id -> {panel, title_lbl, keeper_lbl, badge_panel, badge_lbl}

var _detail_icon: TextureRect
var _detail_title_lbl: Label
var _detail_stock_lbl: Label
var _detail_lore_lbl: Label
var _detail_basket_panel: PanelContainer
var _detail_basket_lbl: Label
var _donate_btn: Button
var _can_btn: Button


func _init() -> void:
	name = "WinterPantryTab"


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_build_ui()
	open_and_refresh()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var dt: float = minf(delta, 0.05)

	if _phase == PHASE_CANNING:
		if _beat_pause_timer > 0.0:
			_beat_pause_timer = maxf(0.0, _beat_pause_timer - dt)
			if _beat_pause_timer <= 0.0 and _stage.canning_beat_idx >= CANNING_BEATS_GOAL:
				_finish_canning_minigame()
		else:
			var speed: float = 2.65 + float(_stage.canning_beat_idx) * 0.34
			_stage.canning_pendulum_phase += dt * speed
			_stage.canning_pendulum_norm = sin(_stage.canning_pendulum_phase)
	elif _phase == PHASE_RESULT:
		_result_timer += dt
		_stage.result_timer = _result_timer
		if _result_timer >= RESULT_BANNER_DURATION:
			_exit_result_to_idle()

	if _stage != null:
		_stage.step(dt)


# ==============================================================================
# PUBLIC API
# ==============================================================================

func is_busy() -> bool:
	return _phase == PHASE_CANNING


func open_and_refresh() -> void:
	_categories = FluffSystem.get_winter_pantry_categories()
	_summary = FluffSystem.get_winter_pantry_summary()

	if _selected_cat_id.is_empty() and not _categories.is_empty():
		_selected_cat_id = str(_categories[0].get("id", "jam_jars"))

	if _stage != null:
		_stage.categories = _categories
		_stage.summary = _summary
		_stage.selected_cat_id = _selected_cat_id
		for cat: Dictionary in _categories:
			var cid: String = str(cat.get("id", ""))
			var sp: String = str(cat.get("sprite_path", ""))
			if not _stage.sprite_by_cat.has(cid):
				_stage.sprite_by_cat[cid] = _get_tex(sp)
		_stage.queue_redraw()

	_refresh_right_panel()


func refresh_tab() -> void:
	open_and_refresh()


func handle_space_action() -> bool:
	if not is_visible_in_tree():
		return false
	if _phase == PHASE_IDLE:
		_start_canning_minigame()
		return true
	if _phase == PHASE_CANNING:
		_trigger_canning_beat()
		return true
	if _phase == PHASE_RESULT:
		if _result_timer >= 0.45:
			_exit_result_to_idle()
		return true
	return false


func handle_action_key() -> bool:
	return handle_space_action()


# ==============================================================================
# UI CONSTRUCTION (~928x456 CLEAN FIT, ZERO SCROLLING, ZERO CLIPPING)
# ==============================================================================

func _build_ui() -> void:
	var root_hbox := HBoxContainer.new()
	root_hbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_hbox.add_theme_constant_override("separation", 10)
	add_child(root_hbox)

	# ------------------------------------------------------------------
	# LEFT SIDE (~464px): Carved Gold-Framed Interactive 16-bit Cellar Stage
	# ------------------------------------------------------------------
	var stage_frame := PanelContainer.new()
	stage_frame.custom_minimum_size = Vector2(464.0, 0.0)
	stage_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stage_frame.add_theme_stylebox_override("panel", _make_card_style(PATH_CARD_GOLD, 6, 6, 6, 6))
	root_hbox.add_child(stage_frame)

	_stage = _CellarStageCanvas.new()
	_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_stage.bg_tex = _get_tex(PATH_BG_CELLAR)
	_stage.cauldron_tex = _get_tex(PATH_CAULDRON)
	_stage.shelf_clicked.connect(_on_shelf_selected)
	_stage.table_action_clicked.connect(_on_stage_table_clicked)
	stage_frame.add_child(_stage)

	# ------------------------------------------------------------------
	# RIGHT SIDE (~454px): Keeper Card + 2x3 Shelf Grid + Detail & Action Box
	# ------------------------------------------------------------------
	var right_col := VBoxContainer.new()
	right_col.custom_minimum_size = Vector2(452.0, 0.0)
	right_col.size_flags_horizontal = Control.SIZE_SHRINK_END
	right_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 7)
	root_hbox.add_child(right_col)

	# 1. Top Card (~84px): Завскладом Черничный + Daily Winter Ration button
	right_col.add_child(_build_keeper_card())

	# 2. Middle 2x3 Grid of 6 Reserve Shelf Cards (~186px, zero scrolling!)
	right_col.add_child(_build_shelf_grid())

	# 3. Bottom Selected-Shelf Detail & Action Box (~164px, expands cleanly)
	right_col.add_child(_build_detail_action_box())


func _build_keeper_card() -> PanelContainer:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(452.0, 84.0)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	card.add_theme_stylebox_override("panel", _make_card_style(PATH_CARD_ROYAL, 10, 10, 7, 7))

	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_theme_constant_override("separation", 9)
	card.add_child(row)

	# Framed portrait of Черничный over twilight-cream #E5DFEE backdrop, full generous framing!
	var port_root := Control.new()
	port_root.custom_minimum_size = Vector2(62.0, 62.0)
	port_root.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	port_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(port_root)

	var bg_panel := PanelContainer.new()
	bg_panel.position = Vector2(3.0, 3.0)
	bg_panel.size = Vector2(56.0, 56.0)
	bg_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg_panel.add_theme_stylebox_override("panel", _make_inset_box(BLUEBERRY_PORTRAIT_BG, Color("#8F7AA8"), 0, 0, 4, 1))
	port_root.add_child(bg_panel)

	var clip := Control.new()
	clip.position = Vector2(4.0, 4.0)
	clip.size = Vector2(54.0, 54.0)
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	port_root.add_child(clip)

	var img := TextureRect.new()
	img.texture = _get_tex(PATH_PORTRAIT_BLUEBERRY)
	img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	img.position = Vector2(-2.0, -1.0)
	img.size = Vector2(58.0, 56.0)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.add_child(img)

	var frame := NinePatchRect.new()
	frame.texture = _get_tex(PATH_PORTRAIT_FRAME_GOLD)
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.patch_margin_left = 14
	frame.patch_margin_right = 14
	frame.patch_margin_top = 14
	frame.patch_margin_bottom = 14
	frame.axis_stretch_horizontal = NinePatchRect.AXIS_STRETCH_MODE_TILE
	frame.axis_stretch_vertical = NinePatchRect.AXIS_STRETCH_MODE_TILE
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	port_root.add_child(frame)

	# Keeper text column
	var info_v := VBoxContainer.new()
	info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info_v.add_theme_constant_override("separation", 2)
	row.add_child(info_v)

	var title_lbl: Label = PopuhovoTheme.make_label(
		"Завскладом Черничный",
		13,
		INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	info_v.add_child(title_lbl)

	_keeper_tier_lbl = PopuhovoTheme.make_label(
		"Пустые полки",
		11,
		Color("#7E4909"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_keeper_tier_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_keeper_tier_lbl.add_theme_constant_override("line_spacing", 0)
	info_v.add_child(_keeper_tier_lbl)

	_keeper_quote_lbl = PopuhovoTheme.make_label(
		"«Запас на 40–50 попухов и ещё 10 новичков!»",
		10,
		INK_WARM,
		HORIZONTAL_ALIGNMENT_LEFT,
		false
	)
	_keeper_quote_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_keeper_quote_lbl.add_theme_constant_override("line_spacing", 0)
	info_v.add_child(_keeper_quote_lbl)

	# Compact right-side Daily Winter Ration button
	_ration_btn = Button.new()
	_ration_btn.text = "Паёк\nс 50%"
	_ration_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_style_parchment_button(_ration_btn, 11, Vector2(108.0, 50.0))
	_ration_btn.pressed.connect(_on_ration_pressed)
	row.add_child(_ration_btn)

	return card


func _build_shelf_grid() -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 7)
	grid.add_theme_constant_override("v_separation", 6)

	_shelf_cards.clear()
	var cats: Array[Dictionary] = FluffSystem.get_winter_pantry_categories()
	for cat: Dictionary in cats:
		var cid: String = str(cat.get("id", ""))
		var card_entry: Dictionary = _create_shelf_card(cat)
		grid.add_child(card_entry["panel"] as Control)
		_shelf_cards[cid] = card_entry

	return grid


func _create_shelf_card(cat: Dictionary) -> Dictionary:
	var cid: String = str(cat.get("id", ""))
	var title: String = str(cat.get("title", cid))
	var keeper: String = str(cat.get("keeper", ""))
	var icon_p: String = str(cat.get("icon_path", ""))

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(220.0, 58.0)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	panel.add_theme_stylebox_override("panel", _make_inset_box(Color("#F6EBD4"), Color("#C39959"), 7, 5, 7, 1))

	var cid_cap: String = cid
	panel.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			var mb: InputEventMouseButton = ev as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				_on_shelf_selected(cid_cap)
	)

	var hbox := HBoxContainer.new()
	hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_theme_constant_override("separation", 6)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(hbox)

	var ico_wrap := PanelContainer.new()
	ico_wrap.custom_minimum_size = Vector2(40.0, 40.0)
	ico_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ico_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ico_wrap.add_theme_stylebox_override("panel", _make_inset_box(MEDALLION_WARM_BG, Color("#B48238"), 3, 3, 6, 1))
	hbox.add_child(ico_wrap)

	var ico := TextureRect.new()
	ico.texture = _get_tex(icon_p)
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.custom_minimum_size = Vector2(34.0, 34.0)
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ico_wrap.add_child(ico)

	var txt_v := VBoxContainer.new()
	txt_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	txt_v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	txt_v.add_theme_constant_override("separation", 1)
	txt_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(txt_v)

	var title_lbl: Label = PopuhovoTheme.make_label(title, 11, INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_lbl.add_theme_constant_override("line_spacing", 0)
	title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	txt_v.add_child(title_lbl)

	var keeper_lbl: Label = PopuhovoTheme.make_label(keeper, 9, INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false)
	keeper_lbl.clip_text = true
	keeper_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	keeper_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	txt_v.add_child(keeper_lbl)

	var badge_panel := PanelContainer.new()
	badge_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	badge_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_panel.add_theme_stylebox_override("panel", _make_inset_box(Color("#EFE0BE"), Color("#C3974D"), 6, 3, 6, 1))
	hbox.add_child(badge_panel)

	var badge_lbl: Label = PopuhovoTheme.make_label("0/4", 11, INK_WARM, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	badge_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_panel.add_child(badge_lbl)

	return {
		"panel": panel,
		"title_lbl": title_lbl,
		"keeper_lbl": keeper_lbl,
		"badge_panel": badge_panel,
		"badge_lbl": badge_lbl,
	}


func _build_detail_action_box() -> PanelContainer:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(452.0, 152.0)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	card.add_theme_stylebox_override("panel", _make_card_style(PATH_CARD_WOOD, 11, 11, 8, 8))

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 5)
	card.add_child(vbox)

	# Header: Icon + Shelf Title/Keeper + Stock badge
	var top_row := HBoxContainer.new()
	top_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_theme_constant_override("separation", 8)
	vbox.add_child(top_row)

	var ico_box := PanelContainer.new()
	ico_box.custom_minimum_size = Vector2(40.0, 40.0)
	ico_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ico_box.add_theme_stylebox_override("panel", _make_inset_box(MEDALLION_WARM_BG, Color("#B48238"), 3, 3, 6, 1))
	top_row.add_child(ico_box)

	_detail_icon = TextureRect.new()
	_detail_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_detail_icon.custom_minimum_size = Vector2(34.0, 34.0)
	_detail_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_detail_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_detail_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ico_box.add_child(_detail_icon)

	var hdr_v := VBoxContainer.new()
	hdr_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr_v.add_theme_constant_override("separation", 1)
	top_row.add_child(hdr_v)

	_detail_title_lbl = PopuhovoTheme.make_label("Ягодное варенье · Вареничек", 13, INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_detail_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hdr_v.add_child(_detail_title_lbl)

	_detail_stock_lbl = PopuhovoTheme.make_label("На полке: 0 / 4", 11, Color("#7E4909"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	hdr_v.add_child(_detail_stock_lbl)

	# Lore note (wrapped cleanly, zero clipping)
	_detail_lore_lbl = PopuhovoTheme.make_label(
		"Сладкие банки с клетчатыми крышками для долгих зимних чаепитий",
		11,
		INK_WARM,
		HORIZONTAL_ALIGNMENT_LEFT,
		false
	)
	_detail_lore_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_lore_lbl.add_theme_constant_override("line_spacing", 0)
	vbox.add_child(_detail_lore_lbl)

	# Basket donation status bar
	_detail_basket_panel = PanelContainer.new()
	_detail_basket_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail_basket_panel.add_theme_stylebox_override("panel", _make_inset_box(Color("#EFE2C2"), Color("#C59C5A"), 8, 4, 6, 1))
	vbox.add_child(_detail_basket_panel)

	_detail_basket_lbl = PopuhovoTheme.make_label(
		"В корзинке пока пусто — закатай на столе!",
		11,
		INK_WARM,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_detail_basket_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_basket_panel.add_child(_detail_basket_lbl)

	# Spacer pushes action buttons flush to bottom cleanly
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(spacer)

	# Two side-by-side action buttons
	var btn_row := HBoxContainer.new()
	btn_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_row.add_theme_constant_override("separation", 8)
	vbox.add_child(btn_row)

	_donate_btn = Button.new()
	_donate_btn.text = "Сдать из корзинки"
	_donate_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_parchment_button(_donate_btn, 12, Vector2(0.0, 36.0))
	_donate_btn.pressed.connect(_on_donate_pressed)
	btn_row.add_child(_donate_btn)

	_can_btn = Button.new()
	_can_btn.text = "Закатать! [Пробел]"
	_can_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_gold_button(_can_btn, 12, Vector2(0.0, 36.0))
	_can_btn.pressed.connect(_on_can_button_pressed)
	btn_row.add_child(_can_btn)

	return card


# ==============================================================================
# INTERACTIONS & 3-STEP «ЗОЛОТОЙ ЩЕЛЧОК ЗАКРУТКИ» MINI-GAME
# ==============================================================================

func _on_shelf_selected(cat_id: String) -> void:
	if _phase == PHASE_CANNING:
		return
	if _phase == PHASE_RESULT:
		_exit_result_to_idle()
	_selected_cat_id = cat_id
	if AudioSystem != null and AudioSystem.has_method("play_ui_click"):
		AudioSystem.play_ui_click()
	if _stage != null:
		_stage.selected_cat_id = _selected_cat_id
		_stage.canning_table_bounce = 0.65
		_stage.queue_redraw()
	_refresh_right_panel()


func _on_stage_table_clicked() -> void:
	if _phase == PHASE_IDLE:
		_start_canning_minigame()
	elif _phase == PHASE_CANNING:
		_trigger_canning_beat()
	elif _phase == PHASE_RESULT and _result_timer >= 0.45:
		_exit_result_to_idle()


func _on_can_button_pressed() -> void:
	if _phase == PHASE_IDLE:
		_start_canning_minigame()
	elif _phase == PHASE_CANNING:
		_trigger_canning_beat()
	elif _phase == PHASE_RESULT:
		_exit_result_to_idle()


func _on_donate_pressed() -> void:
	if _phase == PHASE_CANNING:
		return
	var res: Dictionary = FluffSystem.stock_winter_pantry_from_inventory(_selected_cat_id)
	if not bool(res.get("ok", false)):
		if EventBus != null and not str(res.get("msg", "")).is_empty():
			EventBus.toast_message.emit(str(res.get("msg", "")))
		return

	var newly_unlocked: Array = res.get("newly_unlocked", []) as Array if typeof(res.get("newly_unlocked", [])) == TYPE_ARRAY else []
	if AudioSystem != null:
		if not newly_unlocked.is_empty() and AudioSystem.has_method("play_coronation_fanfare"):
			AudioSystem.play_coronation_fanfare()
		elif AudioSystem.has_method("play_pickup"):
			AudioSystem.play_pickup()
		elif AudioSystem.has_method("play_celebrate_chord"):
			AudioSystem.play_celebrate_chord()

	open_and_refresh()
	if _stage != null:
		_stage.trigger_shelf_pop(_selected_cat_id, "+1 на полку!", Color("#9CF6A4"))
	pantry_stocked.emit(res)


func _on_ration_pressed() -> void:
	if _phase == PHASE_CANNING:
		return
	var res: Dictionary = FluffSystem.claim_winter_pantry_ration()
	if not bool(res.get("ok", false)):
		if EventBus != null and not str(res.get("msg", "")).is_empty():
			EventBus.toast_message.emit(str(res.get("msg", "")))
		return

	if AudioSystem != null:
		if bool(res.get("is_feast", false)) and AudioSystem.has_method("play_coronation_fanfare"):
			AudioSystem.play_coronation_fanfare()
		elif AudioSystem.has_method("play_celebrate_chord"):
			AudioSystem.play_celebrate_chord()
	if _stage != null:
		var s: Vector2 = _stage.size
		_stage.spawn_sparkles(Vector2(s.x * 0.5, s.y * 0.45), Color("#FFE46B"), Color("#94F0A8"), 22, 92.0)
		var label_pop: String = "❄ Пир Нового муха!" if bool(res.get("is_feast", false)) else "★ Зимний паёк!"
		_stage.add_float_popup(label_pop, Vector2(s.x * 0.5, s.y * 0.36), Color("#FFF49B"))
	open_and_refresh()


func _start_canning_minigame() -> void:
	_phase = PHASE_CANNING
	_beat_pause_timer = 0.0
	_result_timer = 0.0
	if _stage != null:
		_stage.phase = PHASE_CANNING
		_stage.canning_beat_idx = 0
		_stage.canning_beat_results.clear()
		_stage.canning_pendulum_phase = randf_range(-1.1, 1.1)
		_stage.canning_pendulum_norm = sin(_stage.canning_pendulum_phase)
		_stage.canning_hit_flash = 0.0
		_stage.canning_table_bounce = 0.85
		if _selected_cat_id == "autumn_jelly":
			_stage.spawn_sparkles(Vector2(_stage.size.x * 0.445, _stage.size.y * 0.78), Color("#FFBE44"), Color("#FFF2A6"), 10, 62.0)
	if AudioSystem != null:
		if _selected_cat_id == "autumn_jelly" and AudioSystem.has_method("play_cauldron_bubble"):
			AudioSystem.play_cauldron_bubble()
		elif AudioSystem.has_method("play_ui_click"):
			AudioSystem.play_ui_click()
	_refresh_right_panel()


func _trigger_canning_beat() -> void:
	if _phase != PHASE_CANNING or _beat_pause_timer > 0.0 or _stage == null:
		return

	var dist: float = absf(_stage.canning_pendulum_norm)
	var score: int = 0
	var pop_txt: String = "Закручено!"
	var pop_col: Color = Color("#F8D48B")
	if dist <= CANNING_PERFECT_NORM:
		score = 2
		pop_txt = "★ Золотой щелчок!" if _selected_cat_id != "autumn_jelly" else "★ Сетка блестит!"
		pop_col = Color("#FFE76A")
	elif dist <= CANNING_GOOD_NORM:
		score = 1
		pop_txt = "✦ Хорошо!"
		pop_col = Color("#9CF4A0")

	_stage.canning_beat_results.append(score)
	_stage.canning_beat_idx += 1
	_stage.canning_hit_flash = 1.0
	_stage.canning_table_bounce = 1.0

	var tbl_pos := Vector2(_stage.size.x * 0.445, _stage.size.y * 0.78)
	var sp_col_b: Color = Color("#88F0A0") if score >= 1 else Color("#F5C478")
	_stage.spawn_sparkles(tbl_pos, pop_col, sp_col_b, 10 + score * 5, 68.0 + float(score) * 16.0)
	_stage.add_float_popup(pop_txt, tbl_pos + Vector2(0.0, -34.0), pop_col)

	if AudioSystem != null:
		var notes: Array[float] = [523.25, 659.25, 783.99]
		var n_idx: int = clampi(_stage.canning_beat_idx - 1, 0, notes.size() - 1)
		if score >= 1 and AudioSystem.has_method("play_flute_note"):
			AudioSystem.play_flute_note(notes[n_idx], 0.24, 0.20)
		if _selected_cat_id == "autumn_jelly" and AudioSystem.has_method("play_cauldron_bubble"):
			AudioSystem.play_cauldron_bubble()
		elif AudioSystem.has_method("play_bubble_pop"):
			AudioSystem.play_bubble_pop()

	if _stage.canning_beat_idx >= CANNING_BEATS_GOAL:
		_beat_pause_timer = 0.24
	else:
		_beat_pause_timer = 0.16
		# Slightly offset pendulum so next beat feels crisp & brisk
		_stage.canning_pendulum_phase += PI * 0.42

	_refresh_right_panel()


func _finish_canning_minigame() -> void:
	var good_hits: int = 0
	var perfect_hits: int = 0
	for sc: int in _stage.canning_beat_results:
		if sc >= 1:
			good_hits += 1
		if sc >= 2:
			perfect_hits += 1

	var stars: int = 1
	var banner_lbl: String = "Уложено в кладовую!"
	if good_hits >= 3 or perfect_hits >= 2:
		stars = 3
		banner_lbl = "Мастер-закрутка!"
	elif good_hits >= 2 or perfect_hits >= 1:
		stars = 2
		banner_lbl = "Отличная заготовка!"

	var res: Dictionary = FluffSystem.record_winter_canning(_selected_cat_id, stars, true)
	var units_added: int = int(res.get("units_added", 2 if stars >= 3 else 1))
	var newly_unlocked: Array = res.get("newly_unlocked", []) as Array if typeof(res.get("newly_unlocked", [])) == TYPE_ARRAY else []

	_phase = PHASE_RESULT
	_result_timer = 0.0
	if _stage != null:
		_stage.phase = PHASE_RESULT
		_stage.result_stars = stars
		_stage.result_units_added = units_added
		_stage.result_banner_label = banner_lbl
		_stage.result_timer = 0.0
		_stage.canning_table_bounce = 1.0

	if AudioSystem != null:
		if (stars >= 3 or not newly_unlocked.is_empty()) and AudioSystem.has_method("play_coronation_fanfare"):
			AudioSystem.play_coronation_fanfare()
		elif AudioSystem.has_method("play_celebrate_chord"):
			AudioSystem.play_celebrate_chord()

	open_and_refresh()
	if _stage != null:
		var shelf_msg: String = "+%d на полку!" % units_added
		_stage.trigger_shelf_pop(_selected_cat_id, shelf_msg, Color("#FFE76A") if stars >= 3 else Color("#9CF6A4"))
		var s: Vector2 = _stage.size
		_stage.spawn_sparkles(Vector2(s.x * 0.445, s.y * 0.78), Color("#FFE36A"), Color("#A6F4AE"), 14 + stars * 6, 88.0)

	preserve_canned.emit(res)


func _exit_result_to_idle() -> void:
	_phase = PHASE_IDLE
	_result_timer = 0.0
	if _stage != null:
		_stage.phase = PHASE_IDLE
		_stage.queue_redraw()
	_refresh_right_panel()


# ==============================================================================
# RIGHT PANEL REFRESH
# ==============================================================================

func _refresh_right_panel() -> void:
	if _keeper_tier_lbl == null:
		return

	var pct: int = clampi(int(_summary.get("readiness_pct", 0)), 0, 100)
	var tier_idx: int = int(_summary.get("tier_idx", 0))
	var tier_title: String = str(_summary.get("tier_title", "Пустые полки"))
	var ration_ok: bool = bool(_summary.get("ration_available_today", false))

	# 1. Keeper Chernichny card
	_keeper_tier_lbl.text = "%s · %d%%" % [tier_title, pct]
	_keeper_tier_lbl.add_theme_color_override("font_color", Color("#1F6B2D") if pct >= 50 else Color("#7E4909"))

	var quote: String = "«Запас на 40–50 попухов и ещё 10 новичков!»"
	if tier_idx >= 4:
		quote = "«Полки полны! Переживём любую вьюгу и пир Нового муха!»"
	elif tier_idx == 3:
		quote = "«Почти весь погреб полон — Ягодное совещание в восторге!»"
	elif tier_idx == 2:
		quote = "«Тёплая кладовая готова! Ежедневный паёк открыт!»"
	elif tier_idx == 1:
		quote = "«Отличное начало! Продолжаем закатывать на зиму!»"
	_keeper_quote_lbl.text = quote

	_ration_btn.disabled = (not ration_ok) or (_phase == PHASE_CANNING)
	if ration_ok:
		if pct >= 100:
			_ration_btn.text = "Пир Нового\nмуха! ❄"
			_ration_btn.tooltip_text = "Устроить пир «Нового муха»: полные силы, +8 пуг. и подарки друзьям!"
		else:
			_ration_btn.text = "Зимний\nпаёк! ★"
			_ration_btn.tooltip_text = "Взять тёплый ежедневный паёк: +45 сытости, +24 пух и варенье!"
		_style_gold_button(_ration_btn, 11, Vector2(108.0, 50.0))
	elif pct < 50:
		_ration_btn.text = "Паёк\nс 50%"
		_ration_btn.tooltip_text = "Заполни Зимнюю кладовую на 50%, чтобы открыть ежедневный паёк!"
		_style_parchment_button(_ration_btn, 11, Vector2(108.0, 50.0))
	else:
		_ration_btn.text = "Взят\nсегодня ✓"
		_ration_btn.tooltip_text = "Сегодняшний зимний паёк уже получен — приходи завтра!"
		_style_parchment_button(_ration_btn, 11, Vector2(108.0, 50.0))

	# 2. 6 Shelf Cards
	var selected_cat: Dictionary = {}
	for cat: Dictionary in _categories:
		var cid: String = str(cat.get("id", ""))
		var stock: int = maxi(0, int(cat.get("stock", 0)))
		var goal: int = maxi(1, int(cat.get("goal", 4)))
		var is_sel: bool = (cid == _selected_cat_id)
		var is_full: bool = (stock >= goal)
		if is_sel:
			selected_cat = cat

		if not _shelf_cards.has(cid):
			continue
		var entry: Dictionary = _shelf_cards[cid] as Dictionary
		var panel: PanelContainer = entry["panel"] as PanelContainer
		var badge_panel: PanelContainer = entry["badge_panel"] as PanelContainer
		var badge_lbl: Label = entry["badge_lbl"] as Label

		if is_sel:
			panel.add_theme_stylebox_override("panel", _make_inset_box(Color("#FFF2C6"), Color("#CF8A18"), 7, 5, 7, 2))
		elif is_full:
			panel.add_theme_stylebox_override("panel", _make_inset_box(Color("#EEF7E2"), Color("#68A352"), 7, 5, 7, 1))
		else:
			panel.add_theme_stylebox_override("panel", _make_inset_box(Color("#F6EBD4"), Color("#C39959"), 7, 5, 7, 1))

		if is_full:
			badge_lbl.text = "✓ %d/%d" % [stock, goal]
			badge_lbl.add_theme_color_override("font_color", Color("#1C5D24"))
			badge_panel.add_theme_stylebox_override("panel", _make_inset_box(Color("#D8F1C8"), Color("#569E4B"), 6, 3, 6, 1))
		else:
			badge_lbl.text = "%d/%d" % [stock, goal]
			badge_lbl.add_theme_color_override("font_color", INK_WARM)
			badge_panel.add_theme_stylebox_override("panel", _make_inset_box(Color("#EFE0BE"), Color("#C3974D"), 6, 3, 6, 1))

	if selected_cat.is_empty() and not _categories.is_empty():
		selected_cat = _categories[0]

	# 3. Bottom Selected-Shelf Detail & Action Box
	if not selected_cat.is_empty():
		var sel_id: String = str(selected_cat.get("id", ""))
		var sel_title: String = str(selected_cat.get("title", ""))
		var sel_keeper: String = str(selected_cat.get("keeper", ""))
		var sel_lore: String = str(selected_cat.get("lore_note", ""))
		var sel_stock: int = maxi(0, int(selected_cat.get("stock", 0)))
		var sel_goal: int = maxi(1, int(selected_cat.get("goal", 4)))
		var best_id: String = str(selected_cat.get("best_item_id", ""))
		var best_cnt: int = int(selected_cat.get("best_item_count", 0))
		var total_match: int = int(selected_cat.get("total_matching_count", 0))
		var canning_verb: String = str(selected_cat.get("canning_verb", "Закатать на зиму"))

		_detail_icon.texture = _get_tex(str(selected_cat.get("icon_path", "")))
		_detail_title_lbl.text = "%s · %s" % [sel_title, sel_keeper]
		if sel_stock >= sel_goal:
			_detail_stock_lbl.text = "Полка заполнена! ✓ (%d / %d)" % [sel_stock, sel_goal]
			_detail_stock_lbl.add_theme_color_override("font_color", Color("#1E6428"))
		else:
			_detail_stock_lbl.text = "На полке: %d / %d" % [sel_stock, sel_goal]
			_detail_stock_lbl.add_theme_color_override("font_color", Color("#7E4909"))
		_detail_lore_lbl.text = sel_lore

		if total_match > 0 and not best_id.is_empty():
			var b_name: String = _get_item_title(best_id)
			var extra: String = " (всего: %d)" % total_match if total_match > best_cnt else ""
			_detail_basket_lbl.text = "В корзинке: %s ×%d%s" % [b_name, best_cnt, extra]
			_detail_basket_lbl.add_theme_color_override("font_color", Color("#1D5B26"))
			_detail_basket_panel.add_theme_stylebox_override("panel", _make_inset_box(Color("#E3F3D8"), Color("#63A456"), 8, 4, 6, 1))
		else:
			_detail_basket_lbl.text = "В корзинке пока пусто — закатай на столе!"
			_detail_basket_lbl.add_theme_color_override("font_color", INK_MUTED)
			_detail_basket_panel.add_theme_stylebox_override("panel", _make_inset_box(Color("#EFE2C2"), Color("#C59C5A"), 8, 4, 6, 1))

		_donate_btn.disabled = (total_match <= 0) or (_phase == PHASE_CANNING)
		if total_match > 0 and _phase != PHASE_CANNING:
			_donate_btn.text = "Сдать из корзинки"
			_donate_btn.tooltip_text = "Переложить «%s» из корзинки на полку кладовой (+1 запас, +4 пуг.)" % _get_item_title(best_id)
			_style_parchment_button(_donate_btn, 12, Vector2(0.0, 36.0))
		else:
			_donate_btn.text = "Сдать из корзинки"
			_donate_btn.tooltip_text = "В корзинке пока нет подходящих припасов для этой полки"
			_style_parchment_button(_donate_btn, 12, Vector2(0.0, 36.0))

		if _phase == PHASE_CANNING:
			var beat_now: int = mini(_stage.canning_beat_idx + 1, CANNING_BEATS_GOAL)
			_can_btn.text = "Щёлк! (%d/3) [Пробел]" % beat_now
			_can_btn.tooltip_text = "Нажми в золотую зону дуги!"
			_style_gold_button(_can_btn, 12, Vector2(0.0, 36.0))
		else:
			var short_v: String = str(CANNING_SHORT_VERBS.get(sel_id, "Закатать!"))
			_can_btn.text = "%s [Пробел]" % short_v
			_can_btn.tooltip_text = "%s (★★★ даёт сразу +2 запаса на полку!)" % canning_verb
			_style_gold_button(_can_btn, 12, Vector2(0.0, 36.0))


# ==============================================================================
# HELPERS & ROYAL STORYBOOK STYLING
# ==============================================================================

func _get_item_title(item_id: String) -> String:
	if item_id == "custom_royal_cake":
		var custom_t: String = str(FluffSystem.custom_cake_spec.get("title", "")).strip_edges()
		if not custom_t.is_empty():
			return custom_t
	var idef: Dictionary = DataRegistry.get_item(item_id)
	var name_key: String = str(idef.get("name_key", item_id))
	return DataRegistry.loc(name_key)


func _get_tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	if path.is_empty():
		return null
	if ResourceLoader.exists(path):
		var res: Resource = load(path)
		if res is Texture2D:
			_tex_cache[path] = res as Texture2D
			return res as Texture2D
	var abs_p: String = ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_p):
		var img := Image.new()
		if img.load(abs_p) == OK:
			var itex: ImageTexture = ImageTexture.create_from_image(img)
			_tex_cache[path] = itex
			return itex
	return null


func _make_9slice(tex: Texture2D, ml: int, mr: int, mt: int, mb: int, cl: int, cr: int, ct: int, cb: int) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = tex
	s.texture_margin_left = ml
	s.texture_margin_right = mr
	s.texture_margin_top = mt
	s.texture_margin_bottom = mb
	s.content_margin_left = cl
	s.content_margin_right = cr
	s.content_margin_top = ct
	s.content_margin_bottom = cb
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	return s


func _make_card_style(path: String, cl: int, cr: int, ct: int, cb: int) -> StyleBox:
	var tex: Texture2D = _get_tex(path)
	if tex != null:
		return _make_9slice(tex, 18, 18, 18, 18, cl, cr, ct, cb)
	return PopuhovoTheme.make_birch_box(cl, ct)


func _make_inset_box(bg_col: Color, border_col: Color, pad_x: int = 8, pad_y: int = 4, radius: int = 6, border_w: int = 1) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


func _style_gold_button(btn: Button, font_size: int = 12, min_sz: Vector2 = Vector2(110.0, 36.0)) -> void:
	btn.custom_minimum_size = min_sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", Color("#2D1404"))
	btn.add_theme_color_override("font_hover_color", Color("#1C0B02"))
	btn.add_theme_color_override("font_pressed_color", Color("#2D1404"))
	btn.add_theme_color_override("font_disabled_color", Color("#6E5339"))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.97, 0.78, 0.68))
	btn.add_theme_constant_override("outline_size", 1)
	var t_norm: Texture2D = _get_tex(PATH_BTN_GOLD_NORMAL)
	var t_hov: Texture2D = _get_tex(PATH_BTN_GOLD_HOVER)
	if t_norm != null:
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 10, 10, 8, 8, 8, 8, 4, 4))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_norm, 10, 10, 8, 8, 8, 8, 5, 3))
		btn.add_theme_stylebox_override("disabled", _make_9slice(t_norm, 10, 10, 8, 8, 8, 8, 4, 4))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 10, 10, 8, 8, 8, 8, 4, 4))


func _style_parchment_button(btn: Button, font_size: int = 12, min_sz: Vector2 = Vector2(110.0, 36.0)) -> void:
	btn.custom_minimum_size = min_sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color("#261004"))
	btn.add_theme_color_override("font_pressed_color", INK_DARK)
	btn.add_theme_color_override("font_disabled_color", Color("#7C6852"))
	btn.add_theme_constant_override("outline_size", 0)
	var t_norm: Texture2D = _get_tex(PATH_BTN_PARCH_NORMAL)
	var t_hov: Texture2D = _get_tex(PATH_BTN_PARCH_HOVER)
	if t_norm != null:
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 10, 10, 8, 8, 8, 8, 4, 4))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_norm, 10, 10, 8, 8, 8, 8, 5, 3))
		btn.add_theme_stylebox_override("disabled", _make_9slice(t_norm, 10, 10, 8, 8, 8, 8, 4, 4))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 10, 10, 8, 8, 8, 8, 4, 4))
