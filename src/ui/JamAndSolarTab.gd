class_name JamAndSolarTab
extends MarginContainer

## «Медный таз Вареничка, Солнечная сушилка и Утренняя каша»
## Cozy 16-bit Royal Storybook culinary tab fitting strictly within 930x456.
## Three lorebook-canonical woodland cooking activities:
##   1. «Медный таз Вареничка» -> amber_berry_jam (skim rising sweet foam & keep amber heat)
##   2. «Солнечная сушилка Огонька» -> solar_dried_mix (catch golden sun-glints without scorching)
##   3. «Утренняя каша Хозяина и Дона» -> morning_milk_porridge (3-step rhythmic warmth ring)

signal treat_cooked(result: Dictionary)
@warning_ignore("unused_signal")
signal serve_on_table_requested(result: Dictionary)

const MODE_JAM := "jam"
const MODE_SOLAR := "solar"
const MODE_PORRIDGE := "porridge"

const MODE_ORDER: Array[String] = [MODE_JAM, MODE_SOLAR, MODE_PORRIDGE]

# Royal Storybook UI assets
const PATH_CARD_WOOD := "res://assets/original/ui/ui_card_frame_wood.png"
const PATH_CARD_GOLD := "res://assets/original/ui/ui_card_frame_gold.png"
const PATH_CARD_ROYAL := "res://assets/original/ui/ui_card_frame_royal.png"
const PATH_PORTRAIT_FRAME_GOLD := "res://assets/original/ui/ui_flock_portrait_frame_gold.png"
const PATH_BTN_GOLD_NORMAL := "res://assets/original/ui/museum_btn_gold_normal.png"
const PATH_BTN_GOLD_HOVER := "res://assets/original/ui/museum_btn_gold_hover.png"
const PATH_BTN_PARCH_NORMAL := "res://assets/original/ui/ui_btn_parchment_normal.png"
const PATH_BTN_PARCH_HOVER := "res://assets/original/ui/ui_btn_parchment_hover.png"

# Stage backgrounds & 16-bit hero props
const PATH_BG_JAM := "res://assets/original/ui/mischief_jam_jar_bg.png"
const PATH_BG_SOLAR := "res://assets/original/ui/mw11_solar_dryer_bg.png"
const PATH_BG_HEARTH := "res://assets/original/ui/cauldron_hearth_bg.png"
const PATH_PROP_JAM_BASIN := "res://assets/original/props/mw11_copper_jam_basin.png"
const PATH_PROP_SOLAR_TRAY := "res://assets/original/props/mw11_solar_drying_tray.png"
const PATH_PROP_PORRIDGE_CHUGUNOK := "res://assets/original/props/mw11_porridge_chugunok.png"
const PATH_PROP_PANTRY_JAM_JARS := "res://assets/original/props/mw11_pantry_jam_jars.png"
const PATH_PROP_PANTRY_DRIED_BASKET := "res://assets/original/props/mw11_pantry_dried_basket.png"

# Portraits
const PATH_PORTRAIT_VARENICHEK := "res://assets/original/ui/mw11_varenichek_portrait.png"
const PATH_PORTRAIT_OGONEK := "res://assets/original/ui/portrait_fire_popuh.png"
const PATH_PORTRAIT_DON := "res://assets/original/ui/portrait_don_inventor.png"
const PATH_PORTRAIT_SWAMP := "res://assets/original/ui/portrait_swamp_master.png"

# Culinary & ingredient icons
const PATH_ICON_STRAWBERRY := "res://assets/original/icons/berry_strawberry.png"
const PATH_ICON_CLOUDBERRY := "res://assets/original/icons/berry_cloudberry.png"
const PATH_ICON_BLUEBERRY := "res://assets/original/icons/berry_blueberry.png"
const PATH_ICON_HAZELNUT := "res://assets/original/icons/forage_hazelnut.png"
const PATH_ICON_MUSHROOM := "res://assets/original/icons/forage_bog_mushroom.png"
const PATH_ICON_HONEY := "res://assets/original/icons/holiday_honey.png"
const PATH_ICON_JAM := "res://assets/original/icons/dish_berry_jam.png"
const PATH_ICON_SOLAR_MIX := "res://assets/original/icons/dish_nut_berry_mix.png"
const PATH_ICON_PORRIDGE := "res://assets/original/icons/dish_prickly_porridge.png"
const PATH_ICON_NEST_TABLE := "res://assets/original/icons/icon_nest_guest_tea.png"
const PATH_ICON_WINTER_PANTRY := "res://assets/original/icons/icon_winter_pantry_jars.png"

const PARCHMENT_PORTRAIT_BG := Color("#EAD8B8")
const INK_DARK := Color("#2B1406")
const INK_WARM := Color("#4D2D15")
const INK_MUTED := Color("#6D492A")
const GOLD_BRIGHT := Color("#FFE278")

const JAM_DURATION_SEC := 6.2
const JAM_TARGET_SKIMS := 5
const JAM_HEAT_MIN_GOLD := 0.34
const JAM_HEAT_MAX_GOLD := 0.78

const SOLAR_GOAL_TOASTS := 6
const SOLAR_SPOT_DURATION := 2.75
const SOLAR_GOLD_START := 0.20
const SOLAR_GOLD_END := 0.80

const PORRIDGE_RING_TARGET_R := 54.0
const PORRIDGE_RING_PERFECT_TOL := 13.0
const PORRIDGE_RING_GOOD_TOL := 24.0
const PORRIDGE_RING_SPEED := 3.55

const BERRY_BASES: Array[Dictionary] = [
	{
		"id": "strawberry",
		"name": "Клубника",
		"color": Color("#DC3B5E"),
		"highlight": Color("#FF9BB0"),
		"deep": Color("#8A1A36"),
		"icon": PATH_ICON_STRAWBERRY,
	},
	{
		"id": "cloudberry",
		"name": "Морошка",
		"color": Color("#EE9C28"),
		"highlight": Color("#FFE08E"),
		"deep": Color("#9A5508"),
		"icon": PATH_ICON_CLOUDBERRY,
	},
	{
		"id": "blueberry",
		"name": "Черника",
		"color": Color("#5848B8"),
		"highlight": Color("#B6AAFF"),
		"deep": Color("#2E216F"),
		"icon": PATH_ICON_BLUEBERRY,
	},
	{
		"id": "assorted",
		"name": "Лесное ассорти",
		"color": Color("#B8387A"),
		"highlight": Color("#F699C8"),
		"deep": Color("#6C1844"),
		"icon": PATH_ICON_JAM,
	},
]

const PORRIDGE_STEPS: Array[Dictionary] = [
	{
		"idx": 0,
		"short": "1. Молочко",
		"action": "Влить молочко! [Пробел]",
		"tip": "Шаг 1: вливай парное молочко, когда светящееся колечко совпадёт с золотым ободком!",
		"color": Color("#FFF9EC"),
		"note": 523.25,
		"cheer": "Хозяин: «М-м, молочко пошло ровно в пар!»",
	},
	{
		"idx": 1,
		"short": "2. Медок",
		"action": "Добавить медок! [Пробел]",
		"tip": "Шаг 2: тяни тонкую ниточку цветочного медка точно в золотое колечко пара!",
		"color": Color("#F4B835"),
		"note": 659.25,
		"cheer": "Дон: «Медок лёг как по часам, блеск!»",
	},
	{
		"idx": 2,
		"short": "3. Ягодки морошки!",
		"action": "Всыпать морошку! [Пробел]",
		"tip": "Шаг 3: бросай спелые ягодки морошки — и утренний завтрак засияет золотом!",
		"color": Color("#F29A26"),
		"note": 783.99,
		"cheer": "Вместе: «Вот это каша! Настоящее утро в Попухово!»",
	},
]

const SOLAR_TRAY_ITEMS: Array[Dictionary] = [
	{"kind": "apricot", "label": "Абрикосы", "icon": PATH_ICON_CLOUDBERRY},
	{"kind": "strawberry", "label": "Земляника", "icon": PATH_ICON_STRAWBERRY},
	{"kind": "mushroom", "label": "Грибочки", "icon": PATH_ICON_MUSHROOM},
	{"kind": "hazelnut", "label": "Орешки", "icon": PATH_ICON_HAZELNUT},
]

# Exact normalized coordinates of the 12 fruits, mushrooms & nuts painted inside mw11_solar_drying_tray.png
const SOLAR_TRAY_SLOTS_UV: Array[Dictionary] = [
	{"uv": Vector2(0.19, 0.43), "kind": "apricot"},
	{"uv": Vector2(0.28, 0.29), "kind": "apricot"},
	{"uv": Vector2(0.41, 0.21), "kind": "apricot"},
	{"uv": Vector2(0.58, 0.21), "kind": "strawberry"},
	{"uv": Vector2(0.73, 0.27), "kind": "strawberry"},
	{"uv": Vector2(0.47, 0.36), "kind": "strawberry"},
	{"uv": Vector2(0.64, 0.35), "kind": "strawberry"},
	{"uv": Vector2(0.23, 0.64), "kind": "mushroom"},
	{"uv": Vector2(0.34, 0.56), "kind": "mushroom"},
	{"uv": Vector2(0.44, 0.69), "kind": "mushroom"},
	{"uv": Vector2(0.66, 0.56), "kind": "hazelnut"},
	{"uv": Vector2(0.75, 0.69), "kind": "hazelnut"},
]


# ==============================================================================
# ROYAL STORYBOOK PROGRESS METER (WOOD & GOLD TRACK + AMBER-BERRY GLOW FILL)
# ==============================================================================
class _StorybookProgressMeter extends Control:
	var progress: float = 0.0
	var fill_color: Color = Color("#EB9E2C")
	var fill_deep: Color = Color("#B8581C")
	var fill_highlight: Color = Color("#FFF0A8")
	var is_active: bool = false
	var is_golden: bool = false
	var _clock: float = 0.0

	func _init() -> void:
		custom_minimum_size = Vector2(0.0, 18.0)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func step_pulse(dt: float) -> void:
		_clock += dt
		if is_active or progress > 0.0:
			queue_redraw()

	func set_meter_state(pct: float, col: Color, deep_col: Color, hi_col: Color, active: bool, golden: bool) -> void:
		progress = clampf(pct, 0.0, 100.0)
		fill_color = col
		fill_deep = deep_col
		fill_highlight = hi_col
		is_active = active
		is_golden = golden
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w < 16.0 or h < 8.0:
			return

		# Subtle shadow beneath carved track
		draw_rect(Rect2(1.0, 2.0, w - 2.0, h - 1.0), Color(0.12, 0.06, 0.02, 0.30))

		# Carved dark walnut frame & recessed channel
		draw_rect(Rect2(0.0, 0.0, w, h), Color("#3A1D0B"))
		var inner := Rect2(3.0, 3.0, maxf(2.0, w - 6.0), maxf(2.0, h - 6.0))
		draw_rect(inner, Color("#241106"))
		# Recessed inner top bevel shadow & warm lower catch-light
		draw_rect(Rect2(inner.position.x, inner.position.y, inner.size.x, 2.0), Color("#140903"))
		draw_rect(Rect2(inner.position.x, inner.end.y - 1.0, inner.size.x, 1.0), Color(0.55, 0.34, 0.16, 0.50))

		# Cozy subtle golden-wood inlay pattern when waiting at 0% (never a dead brown slab!)
		var stripe_x: float = inner.position.x + 6.0
		while stripe_x < inner.end.x - 4.0:
			draw_line(
				Vector2(stripe_x, inner.end.y - 1.0),
				Vector2(minf(inner.end.x - 1.0, stripe_x + 5.0), inner.position.y + 1.0),
				Color(0.58, 0.38, 0.18, 0.22),
				1.5
			)
			stripe_x += 12.0

		# Glowing amber-berry fill bar
		var ratio: float = clampf(progress / 100.0, 0.0, 1.0)
		var fw: float = inner.size.x * ratio
		if fw >= 1.5:
			var fill_rect := Rect2(inner.position.x, inner.position.y, fw, inner.size.y)
			draw_rect(fill_rect, fill_deep)
			var mid_h: float = maxf(2.0, inner.size.y * 0.72)
			draw_rect(Rect2(fill_rect.position.x, fill_rect.position.y, fw, mid_h), fill_color)
			# Warm glossy top highlight strip
			draw_rect(Rect2(fill_rect.position.x + 1.0, fill_rect.position.y + 1.0, maxf(1.0, fw - 2.0), 3.0), Color(fill_highlight.r, fill_highlight.g, fill_highlight.b, 0.68))
			# Shimmer gleam traveling along active fill
			if is_active or is_golden:
				var sweep: float = fmod(_clock * 0.55, 1.0)
				var sx: float = inner.position.x + sweep * fw
				var sw: float = minf(22.0, maxf(4.0, fw - (sx - inner.position.x)))
				if sw > 2.0:
					draw_rect(Rect2(sx, fill_rect.position.y + 1.0, sw, inner.size.y - 2.0), Color(1.0, 0.96, 0.80, 0.26))
			# Bright golden leading tip spark
			if ratio < 0.99:
				draw_rect(Rect2(inner.position.x + fw - 2.0, inner.position.y, 2.5, inner.size.y), Color("#FFF7C8", 0.88))

		# Subtle gold milestone ticks at 1/3 and 2/3 (★ / ★★ / ★★★)
		for mi: int in range(1, 3):
			var mx: float = floorf(inner.position.x + inner.size.x * (float(mi) / 3.0))
			draw_line(Vector2(mx, inner.position.y), Vector2(mx, inner.end.y), Color(0.95, 0.76, 0.36, 0.48), 1.0)

		# Royal gold outer bezel & 4 brass corner studs
		var border_col: Color = Color("#FFE37A") if is_golden else Color("#D8A042")
		draw_rect(Rect2(1.0, 1.0, w - 2.0, h - 2.0), border_col, false, 1.6)
		var stud_col := Color("#FFF0A6")
		draw_rect(Rect2(2.0, 2.0, 2.0, 2.0), stud_col)
		draw_rect(Rect2(w - 4.0, 2.0, 2.0, 2.0), stud_col)
		draw_rect(Rect2(2.0, h - 4.0, 2.0, 2.0), stud_col)
		draw_rect(Rect2(w - 4.0, h - 4.0, 2.0, 2.0), stud_col)


# ==============================================================================
# CRISP LINEAR CYRILLIC OVERLAY FOR STAGE PLAQUES & FLOATING POPUPS
# ==============================================================================
class _StageTextOverlay extends Control:
	var stage: _CulinaryStageCanvas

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
		draw_rect(Rect2(rx, ry + 2.0, rw, rh), Color(0.05, 0.02, 0.01, 0.40 * fa))
		draw_rect(Rect2(rx, ry, rw, rh), fill_col)
		draw_rect(Rect2(rx, ry, rw, rh), Color(0.18, 0.09, 0.03, 0.94 * fa), false, 2.0)
		draw_rect(Rect2(rx + 2.0, ry + 2.0, maxf(2.0, rw - 4.0), maxf(2.0, rh - 4.0)), border_col, false, 1.4)
		var base_y: float = ry + rh * 0.5 + float(fsz) * 0.34
		var is_light: bool = fill_col.get_luminance() > 0.55
		var shadow_col: Color = Color(1.0, 0.98, 0.90, 0.55 * text_col.a) if is_light else Color(0.05, 0.02, 0.01, 0.88 * text_col.a)
		draw_string(bold_font, Vector2(rx + 7.0, base_y + 1.0), txt, HORIZONTAL_ALIGNMENT_CENTER, maxf(8.0, rw - 14.0), fsz, shadow_col)
		draw_string(bold_font, Vector2(rx + 6.0, base_y), txt, HORIZONTAL_ALIGNMENT_CENTER, maxf(8.0, rw - 14.0), fsz, text_col)

	func _draw() -> void:
		if stage == null:
			return
		var w: float = size.x
		var h: float = size.y
		if w < 24.0 or h < 24.0:
			return

		var bold_font: Font = PopuhovoTheme.get_bold_font()
		var body_font: Font = PopuhovoTheme.get_body_font()

		# Top mode status plaque
		var top_txt: String = stage.get_top_banner_text()
		var top_highlight: bool = stage.is_top_banner_highlighted()
		var top_fill: Color = Color(0.36, 0.21, 0.04, 0.94) if top_highlight else Color(0.16, 0.09, 0.04, 0.90)
		var top_border: Color = Color("#FFE37A") if top_highlight else Color("#D8A64E")
		var top_tcol: Color = Color("#FFFBE0") if top_highlight else Color("#FFF0C4")
		if stage.phase == "done":
			top_fill = Color(0.14, 0.34, 0.14, 0.95)
			top_border = Color("#F8D462")
			top_tcol = Color("#FFF9DB")
		var top_w: float = clampf(w - 140.0 if stage.mode_id == MODE_PORRIDGE else w - 36.0, 210.0, 344.0)
		_draw_plaque(Rect2((w - top_w) * 0.5, 10.0, top_w, 28.0), top_fill, top_border, top_txt, 13, top_tcol)

		# Mode-specific crisp labels on stage
		if stage.mode_id == MODE_JAM:
			# Carved thermometer caption plaque cleanly above wood housing
			if bold_font != null and stage.phase != "done":
				var g_rect: Rect2 = stage.get_jam_gauge_rect()
				var in_gold: bool = stage.is_jam_in_golden_zone()
				var jfill: Color = Color(0.38, 0.22, 0.04, 0.94) if in_gold else Color(0.18, 0.10, 0.04, 0.92)
				var jborder: Color = Color("#FFE47A") if in_gold else Color("#D49F44")
				var jtcol: Color = Color("#FFFBE0") if in_gold else Color("#F7E2BE")
				_draw_plaque(Rect2(g_rect.position.x - 11.0, g_rect.position.y - 31.0, g_rect.size.x + 22.0, 20.0), jfill, jborder, "Жар", 11, jtcol)

				# Label hovering near hovered foam bubble
				if stage.hovered_foam_idx >= 0 and stage.hovered_foam_idx < stage.jam_foams.size():
					var fm: Dictionary = stage.jam_foams[stage.hovered_foam_idx]
					var fp: Vector2 = fm["pos"]
					_draw_plaque(
						Rect2(clampf(fp.x - 42.0, 62.0, w - 92.0), maxf(44.0, fp.y - float(fm["r"]) - 28.0), 84.0, 22.0),
						Color(0.99, 0.94, 0.84, 0.96),
						Color("#E0A038"),
						"Пенка!",
						12,
						INK_DARK
					)

		elif stage.mode_id == MODE_SOLAR:
			if stage.phase == "playing":
				for sp: Dictionary in stage.solar_spots:
					var prog: float = float(sp.get("age", 0.0)) / maxf(0.01, float(sp.get("dur", SOLAR_SPOT_DURATION)))
					var ppos: Vector2 = sp["pos"]
					if prog >= SOLAR_GOLD_START and prog <= SOLAR_GOLD_END:
						_draw_plaque(
							Rect2(clampf(ppos.x - 44.0, 12.0, w - 100.0), maxf(44.0, ppos.y - 52.0), 88.0, 20.0),
							Color(0.38, 0.22, 0.03, 0.92),
							Color("#FFE476"),
							"Лови! ✦",
							11,
							Color("#FFF9D4")
						)
					elif prog > SOLAR_GOLD_END:
						_draw_plaque(
							Rect2(clampf(ppos.x - 46.0, 12.0, w - 104.0), maxf(44.0, ppos.y - 52.0), 92.0, 20.0),
							Color(0.46, 0.14, 0.06, 0.94),
							Color("#FF9B68"),
							"Горячо!",
							11,
							Color("#FFE7D8")
						)

		elif stage.mode_id == MODE_PORRIDGE:
			# Cheering duo name tags below their gold stage medallions
			if bold_font != null:
				_draw_plaque(Rect2(10.0, 72.0, 72.0, 20.0), Color(0.17, 0.10, 0.05, 0.90), Color("#D9A64C"), "Хозяин", 11, Color("#FFF2C8"))
				_draw_plaque(Rect2(w - 82.0, 72.0, 72.0, 20.0), Color(0.17, 0.10, 0.05, 0.90), Color("#D9A64C"), "Дон", 11, Color("#FFF2C8"))

			# Ring ingredient callout when playing
			if stage.phase == "playing" and stage.porridge_step < PORRIDGE_STEPS.size():
				var st_def: Dictionary = PORRIDGE_STEPS[stage.porridge_step]
				var rc: Vector2 = stage.get_porridge_ring_center()
				var in_perf: bool = stage.is_porridge_in_perfect_zone()
				var pcol: Color = Color(0.36, 0.22, 0.04, 0.95) if in_perf else Color(0.18, 0.10, 0.05, 0.90)
				var bcol: Color = Color("#FFE77C") if in_perf else Color("#D8A64E")
				var call_txt: String = ("✦ СЕЙЧАС! %s ✦" % str(st_def["short"])) if in_perf else str(st_def["short"])
				var call_y: float = maxf(46.0, rc.y - 98.0)
				_draw_plaque(Rect2(rc.x - 104.0, call_y, 208.0, 24.0), pcol, bcol, call_txt, 12, Color("#FFF8D4"))

		# Bottom idle/done cozy callout ribbon
		if stage.phase == "idle":
			var hint_txt: String = "Нажми на сцену или [Пробел], чтобы начать!"
			_draw_plaque(Rect2((w - 310.0) * 0.5, h - 38.0, 310.0, 26.0), Color(0.16, 0.09, 0.04, 0.90), Color("#E3B252"), hint_txt, 12, Color("#FFF1C6"))
		elif stage.phase == "done":
			var stars_str: String = stage.get_stars_string()
			var done_txt: String = "%s  %s" % [stars_str, stage.last_dish_title]
			var dw: float = clampf(w - 36.0, 240.0, 410.0)
			_draw_plaque(Rect2((w - dw) * 0.5, h - 42.0, dw, 30.0), Color(0.99, 0.95, 0.85, 0.97), Color("#D89A32"), done_txt, 13, INK_DARK)

		# Speech bubble (for Ogonek / Varenichek / Swamp Master & Don cheers)
		if stage.bubble_timer > 0.0 and not stage.bubble_text.is_empty():
			var alpha: float = clampf(minf(stage.bubble_timer * 2.5, 1.0), 0.0, 1.0)
			var measured_w: float = float(stage.bubble_text.length()) * 6.8 + 26.0
			if body_font != null:
				measured_w = body_font.get_string_size(stage.bubble_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 28.0
			var bw: float = clampf(measured_w, 150.0, w - 26.0)
			var bh: float = 26.0
			var bx: float = clampf(stage.bubble_anchor.x - bw * 0.5, 13.0, w - bw - 13.0)
			var by: float = clampf(stage.bubble_anchor.y - (1.0 - alpha) * 8.0, 44.0, h - bh - 44.0)
			_draw_plaque(
				Rect2(bx, by, bw, bh),
				Color(0.99, 0.95, 0.86, 0.96 * alpha),
				Color(0.84, 0.58, 0.22, 0.96 * alpha),
				stage.bubble_text,
				12,
				Color(0.18, 0.09, 0.04, alpha)
			)

		# Floating popup callouts (+Пенка!, Хруст!, Идеально!)
		if bold_font != null:
			for fp_item: Dictionary in stage.float_popups:
				var fage: float = float(fp_item.get("age", 0.0))
				var flife: float = maxf(0.01, float(fp_item.get("life", 0.9)))
				var ft: float = clampf(fage / flife, 0.0, 1.0)
				var fa: float = sin(minf(ft * 3.5, 1.0) * PI * 0.5) * (1.0 - ft * ft)
				var fpos: Vector2 = fp_item["pos"]
				var ftxt: String = str(fp_item.get("text", ""))
				var fcol: Color = fp_item.get("color", GOLD_BRIGHT)
				var draw_pos := Vector2(fpos.x - 68.0, fpos.y)
				draw_string(bold_font, draw_pos + Vector2(1.0, 1.5), ftxt, HORIZONTAL_ALIGNMENT_CENTER, 136.0, 14, Color(0.08, 0.03, 0.01, 0.92 * fa))
				draw_string(bold_font, draw_pos, ftxt, HORIZONTAL_ALIGNMENT_CENTER, 136.0, 14, Color(fcol.r, fcol.g, fcol.b, fa))


# ==============================================================================
# INTERACTIVE 16-BIT CULINARY STAGE CANVAS (ALL 3 MODES)
# ==============================================================================
class _CulinaryStageCanvas extends Control:
	signal foam_clicked(idx: int)
	signal jam_pot_clicked()
	signal solar_spot_clicked(idx: int)
	signal porridge_beat_clicked()
	signal idle_stage_clicked()

	var owner_tab: JamAndSolarTab
	var mode_id: String = MODE_JAM
	var phase: String = "idle"  # "idle" | "playing" | "done"
	var clock: float = 0.0
	var done_anim: float = 0.0
	var last_stars: int = 3
	var last_dish_title: String = ""

	# Mode 1: Copper Jam Basin state
	var berry_color: Color = Color("#DC3B5E")
	var berry_highlight: Color = Color("#FF9BB0")
	var berry_deep: Color = Color("#8A1A36")
	var berry_id: String = "strawberry"
	var berry_icon_tex: Texture2D
	var jam_heat: float = 0.55
	var jam_elapsed: float = 0.0
	var jam_skims: int = 0
	var jam_stir_angle: float = 0.0
	var jam_stir_boost: float = 0.0
	var jam_foams: Array[Dictionary] = []
	var hovered_foam_idx: int = -1

	# Mode 2: Solar Dryer state
	var solar_tray_slots: Array[Dictionary] = []  # 12 berries/nuts on willow rack
	var solar_spots: Array[Dictionary] = []
	var solar_toasted: int = 0
	var solar_scorches: int = 0
	var hovered_spot_idx: int = -1

	# Mode 3: Morning Porridge state
	var porridge_step: int = 0  # 0..3
	var porridge_ring_phase: float = 0.0
	var porridge_pour_anim: float = 0.0
	var porridge_pour_color: Color = Color("#FFF9EC")
	var porridge_cheer_bounce: float = 0.0
	var porridge_ring_hovered: bool = false

	# Shared VFX & Speech
	var particles: Array[Dictionary] = []
	var float_popups: Array[Dictionary] = []
	var bubble_text: String = ""
	var bubble_timer: float = 0.0
	var bubble_anchor: Vector2 = Vector2(250.0, 96.0)

	# Cached textures
	var tex_bg_jam: Texture2D
	var tex_bg_solar: Texture2D
	var tex_bg_hearth: Texture2D
	var tex_prop_jam_basin: Texture2D
	var tex_prop_solar_tray: Texture2D
	var tex_prop_porridge_chugunok: Texture2D
	var tex_pantry_jam_jars: Texture2D
	var tex_pantry_dried_basket: Texture2D
	var tex_frame_gold: Texture2D
	var tex_don: Texture2D
	var tex_swamp: Texture2D
	var tex_cloudberry: Texture2D
	var tex_honey: Texture2D
	var tex_dish_jam: Texture2D
	var tex_dish_solar: Texture2D
	var tex_dish_porridge: Texture2D

	var _text_overlay: _StageTextOverlay

	func _init() -> void:
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_STOP
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	func _ready() -> void:
		_text_overlay = _StageTextOverlay.new()
		_text_overlay.stage = self
		add_child(_text_overlay)
		_init_solar_tray_slots()

	func _init_solar_tray_slots() -> void:
		solar_tray_slots.clear()
		for i: int in range(SOLAR_TRAY_SLOTS_UV.size()):
			var def: Dictionary = SOLAR_TRAY_SLOTS_UV[i]
			solar_tray_slots.append({
				"idx": i,
				"uv": def["uv"],
				"kind": str(def["kind"]),
				"toasted": false,
				"toast_glow": 0.0,
				"scorched_flash": 0.0,
			})

	func get_solar_tray_rect() -> Rect2:
		var w: float = maxf(size.x, 320.0)
		var h: float = maxf(size.y, 260.0)
		var sc: float = clampf(minf(w / 500.0, h / 425.0), 0.78, 1.08)
		var tw: float = 240.0 * sc
		var th: float = 185.0 * sc
		var cx: float = w * 0.50
		var cy: float = h * 0.62
		return Rect2(cx - tw * 0.5, cy - th * 0.5, tw, th)

	func get_solar_slot_pos(slot_idx: int) -> Vector2:
		var tray: Rect2 = get_solar_tray_rect()
		var uv := Vector2(0.5, 0.5)
		if slot_idx >= 0 and slot_idx < solar_tray_slots.size():
			uv = solar_tray_slots[slot_idx]["uv"]
		return Vector2(tray.position.x + tray.size.x * uv.x, tray.position.y + tray.size.y * uv.y)

	func get_jam_basin_center() -> Vector2:
		var w: float = maxf(size.x, 320.0)
		var h: float = maxf(size.y, 260.0)
		return Vector2(w * 0.54, h * 0.61)

	func get_jam_basin_rect() -> Rect2:
		var w: float = maxf(size.x, 320.0)
		var h: float = maxf(size.y, 260.0)
		var sc: float = clampf(minf(w / 500.0, h / 425.0), 0.78, 1.08)
		var bw: float = 248.0 * sc
		var bh: float = 212.0 * sc
		var bc: Vector2 = get_jam_basin_center()
		return Rect2(bc.x - bw * 0.5, bc.y - bh * 0.5, bw, bh)

	func get_jam_gauge_rect() -> Rect2:
		var h: float = maxf(size.y, 260.0)
		return Rect2(26.0, h * 0.22, 22.0, h * 0.48)

	func get_porridge_pot_rect() -> Rect2:
		var w: float = maxf(size.x, 320.0)
		var h: float = maxf(size.y, 260.0)
		var sc: float = clampf(minf(w / 500.0, h / 425.0), 0.78, 1.08)
		var pw: float = 204.0 * sc
		var ph: float = 248.0 * sc
		var pc := Vector2(w * 0.50, h * 0.61)
		return Rect2(pc.x - pw * 0.5, pc.y - ph * 0.5, pw, ph)

	func get_porridge_ring_center() -> Vector2:
		var pot: Rect2 = get_porridge_pot_rect()
		var h: float = maxf(size.y, 260.0)
		var rim_y: float = pot.position.y + pot.size.y * 0.365
		return Vector2(pot.position.x + pot.size.x * 0.50, clampf(rim_y, 138.0, h - 104.0))

	func get_porridge_pulse_radius() -> float:
		var wave: float = 0.5 - 0.5 * cos(porridge_ring_phase)
		return lerpf(20.0, 84.0, wave)

	func is_porridge_in_perfect_zone() -> bool:
		return absf(get_porridge_pulse_radius() - PORRIDGE_RING_TARGET_R) <= PORRIDGE_RING_PERFECT_TOL

	func is_porridge_in_good_zone() -> bool:
		return absf(get_porridge_pulse_radius() - PORRIDGE_RING_TARGET_R) <= PORRIDGE_RING_GOOD_TOL

	func is_jam_in_golden_zone() -> bool:
		return jam_heat >= JAM_HEAT_MIN_GOLD and jam_heat <= JAM_HEAT_MAX_GOLD

	func get_stars_string() -> String:
		var s: String = ""
		for i: int in range(3):
			s += "★" if i < last_stars else "☆"
		return s

	func get_top_banner_text() -> String:
		if phase == "done":
			return "★ Угощение готово! %s ★" % get_stars_string()
		if mode_id == MODE_JAM:
			if phase == "idle":
				return "Медный таз Вареничка"
			if is_jam_in_golden_zone():
				return "✦ Янтарный жар! Пенка: %d / %d ✦" % [jam_skims, JAM_TARGET_SKIMS]
			if jam_heat > JAM_HEAT_MAX_GOLD:
				return "Жарко! Снимай пенку! (%d / %d)" % [jam_skims, JAM_TARGET_SKIMS]
			return "Помешивай таз · Пенка: %d / %d" % [jam_skims, JAM_TARGET_SKIMS]
		if mode_id == MODE_SOLAR:
			if phase == "idle":
				return "Солнечная сушилка Огонька"
			return "Солнечный хруст: %d / %d" % [solar_toasted, SOLAR_GOAL_TOASTS]
		if phase == "idle":
			return "Утренняя каша Хозяина и Дона"
		return "Котелок: шаг %d / 3" % mini(porridge_step + 1, 3)

	func is_top_banner_highlighted() -> bool:
		if phase != "playing":
			return false
		if mode_id == MODE_JAM:
			return is_jam_in_golden_zone()
		if mode_id == MODE_SOLAR:
			for sp: Dictionary in solar_spots:
				var prog: float = float(sp.get("age", 0.0)) / maxf(0.01, float(sp.get("dur", SOLAR_SPOT_DURATION)))
				if prog >= SOLAR_GOLD_START and prog <= SOLAR_GOLD_END:
					return true
			return false
		return is_porridge_in_perfect_zone()

	func show_bubble(txt: String, anchor: Vector2, dur: float = 2.2) -> void:
		bubble_text = txt
		bubble_anchor = anchor
		bubble_timer = dur

	func add_float_popup(txt: String, pos: Vector2, col: Color) -> void:
		float_popups.append({
			"text": txt,
			"pos": pos,
			"vy": -32.0,
			"age": 0.0,
			"life": 0.95,
			"color": col,
		})

	func spawn_burst(pos: Vector2, col_a: Color, col_b: Color, count: int = 10, speed: float = 75.0) -> void:
		for i: int in range(count):
			var ang: float = TAU * float(i) / float(maxi(1, count)) + randf_range(-0.35, 0.35)
			var spd: float = randf_range(speed * 0.45, speed * 1.15)
			particles.append({
				"pos": pos + Vector2(randf_range(-5.0, 5.0), randf_range(-5.0, 5.0)),
				"vel": Vector2(cos(ang) * spd, sin(ang) * spd - 22.0),
				"age": 0.0,
				"life": randf_range(0.45, 0.90),
				"size": randf_range(2.5, 5.5),
				"color": col_a if (i % 2 == 0) else col_b,
				"star": (i % 3 == 0),
			})

	func step_visuals(delta: float) -> void:
		clock += delta
		if phase == "done":
			done_anim = minf(1.0, done_anim + delta * 2.8)
		else:
			done_anim = 0.0
		if bubble_timer > 0.0:
			bubble_timer = maxf(0.0, bubble_timer - delta)
		if jam_stir_boost > 0.0:
			jam_stir_boost = maxf(0.0, jam_stir_boost - delta * 2.6)
		var stir_speed: float = (1.6 + jam_stir_boost * 4.4) if phase == "playing" else 0.65
		jam_stir_angle = fmod(jam_stir_angle + stir_speed * delta, TAU)

		if porridge_pour_anim > 0.0:
			porridge_pour_anim = maxf(0.0, porridge_pour_anim - delta * 1.85)
		if porridge_cheer_bounce > 0.0:
			porridge_cheer_bounce = maxf(0.0, porridge_cheer_bounce - delta * 2.4)

		for sl: Dictionary in solar_tray_slots:
			if float(sl.get("toast_glow", 0.0)) > 0.0:
				sl["toast_glow"] = maxf(0.0, float(sl["toast_glow"]) - delta * 1.5)
			if float(sl.get("scorched_flash", 0.0)) > 0.0:
				sl["scorched_flash"] = maxf(0.0, float(sl["scorched_flash"]) - delta * 1.6)

		for i: int in range(particles.size() - 1, -1, -1):
			var p: Dictionary = particles[i]
			var age: float = float(p["age"]) + delta
			if age >= float(p["life"]):
				particles.remove_at(i)
			else:
				p["age"] = age
				var vel: Vector2 = p["vel"]
				vel.y += 62.0 * delta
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

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseMotion:
			var mpos: Vector2 = (event as InputEventMouseMotion).position
			_update_hover(mpos)
		elif event is InputEventMouseButton:
			var mb: InputEventMouseButton = event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				_handle_click(mb.position)
				accept_event()

	func _update_hover(mpos: Vector2) -> void:
		hovered_foam_idx = -1
		hovered_spot_idx = -1
		porridge_ring_hovered = false
		var interactive := false

		if phase == "idle":
			interactive = true
		elif phase == "playing":
			if mode_id == MODE_JAM:
				for i: int in range(jam_foams.size() - 1, -1, -1):
					var fm: Dictionary = jam_foams[i]
					if mpos.distance_to(fm["pos"]) <= float(fm["r"]) + 14.0:
						hovered_foam_idx = i
						interactive = true
						break
				if not interactive and mpos.distance_to(get_jam_basin_center()) <= 122.0:
					interactive = true
			elif mode_id == MODE_SOLAR:
				for i: int in range(solar_spots.size() - 1, -1, -1):
					var sp: Dictionary = solar_spots[i]
					if mpos.distance_to(sp["pos"]) <= 44.0:
						hovered_spot_idx = i
						interactive = true
						break
			elif mode_id == MODE_PORRIDGE:
				if mpos.distance_to(get_porridge_ring_center()) <= 115.0 or mpos.y > size.y * 0.30:
					porridge_ring_hovered = true
					interactive = true

		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if interactive else Control.CURSOR_ARROW

	func _handle_click(mpos: Vector2) -> void:
		if phase == "idle":
			idle_stage_clicked.emit()
			return
		if phase != "playing":
			return
		if mode_id == MODE_JAM:
			var best_idx: int = -1
			var best_dist: float = 9999.0
			for i: int in range(jam_foams.size()):
				var fm: Dictionary = jam_foams[i]
				var d: float = mpos.distance_to(fm["pos"])
				if d <= float(fm["r"]) + 18.0 and d < best_dist:
					best_dist = d
					best_idx = i
			if best_idx >= 0:
				foam_clicked.emit(best_idx)
			else:
				jam_pot_clicked.emit()
		elif mode_id == MODE_SOLAR:
			var best_sp: int = -1
			var best_d: float = 9999.0
			for i: int in range(solar_spots.size()):
				var sp: Dictionary = solar_spots[i]
				var d: float = mpos.distance_to(sp["pos"])
				if d <= 48.0 and d < best_d:
					best_d = d
					best_sp = i
			if best_sp >= 0:
				solar_spot_clicked.emit(best_sp)
		elif mode_id == MODE_PORRIDGE:
			porridge_beat_clicked.emit()

	func _draw_ellipse_filled(center: Vector2, rx: float, ry: float, col: Color, segs: int = 28) -> void:
		if rx <= 0.3 or ry <= 0.3 or col.a <= 0.002:
			return
		var pts := PackedVector2Array()
		pts.resize(segs)
		for i: int in range(segs):
			var a: float = TAU * float(i) / float(segs)
			pts[i] = Vector2(center.x + cos(a) * rx, center.y + sin(a) * ry)
		draw_colored_polygon(pts, col)

	func _draw_ellipse_outline(center: Vector2, rx: float, ry: float, col: Color, width: float = 2.0, segs: int = 32) -> void:
		if rx <= 0.3 or ry <= 0.3 or col.a <= 0.002:
			return
		var pts := PackedVector2Array()
		pts.resize(segs + 1)
		for i: int in range(segs + 1):
			var a: float = TAU * float(i) / float(segs)
			pts[i] = Vector2(center.x + cos(a) * rx, center.y + sin(a) * ry)
		draw_polyline(pts, col, width, true)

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
		draw_circle(center, maxf(1.5, arm * 0.22), core_col)

	func _draw_cover_bg(tex: Texture2D, tint: Color = Color.WHITE) -> void:
		var w: float = size.x
		var h: float = size.y
		if tex == null:
			draw_rect(Rect2(0.0, 0.0, w, h), Color("#2B1A10"))
			return
		var tw: float = maxf(1.0, float(tex.get_width()))
		var th: float = maxf(1.0, float(tex.get_height()))
		var sc: float = maxf(w / tw, h / th)
		var dw: float = tw * sc
		var dh: float = th * sc
		draw_texture_rect(tex, Rect2((w - dw) * 0.5, (h - dh) * 0.5, dw, dh), false, tint)

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w < 16.0 or h < 16.0:
			return

		if mode_id == MODE_JAM:
			_draw_jam_scene(w, h)
		elif mode_id == MODE_SOLAR:
			_draw_solar_scene(w, h)
		else:
			_draw_porridge_scene(w, h)

		# Subtle cozy storybook corner frame border
		draw_rect(Rect2(0.0, 0.0, w, h), Color(0.14, 0.07, 0.03, 0.35), false, 4.0)
		draw_rect(Rect2(2.0, 2.0, w - 4.0, h - 4.0), Color(0.92, 0.72, 0.34, 0.36), false, 1.5)

		# Particles on top of scene
		for p: Dictionary in particles:
			var t: float = clampf(float(p["age"]) / maxf(0.01, float(p["life"])), 0.0, 1.0)
			var a: float = sin(minf(t * 4.0, 1.0) * PI * 0.5) * (1.0 - t)
			var col: Color = p["color"]
			var sz: float = float(p["size"]) * (1.0 - t * 0.35)
			if bool(p.get("star", false)):
				_draw_star_4pt(p["pos"], sz * 1.4, Color(col.r, col.g, col.b, a), Color(1.0, 0.99, 0.92, a))
			else:
				draw_circle(p["pos"], sz, Color(col.r, col.g, col.b, a))

	func _draw_pixel_steam_wisps(origin: Vector2, spread_x: float, rise_h: float, count: int, speed: float, tint: Color = Color(1.0, 0.97, 0.90, 1.0)) -> void:
		for wi: int in range(count):
			var fw: float = float(wi)
			var denom: float = maxf(1.0, float(count - 1))
			var lane: float = (fw / denom) * 2.0 - 1.0 if count > 1 else 0.0
			var life: float = fmod(clock * speed + fw * (1.0 / float(maxi(1, count))), 1.0)
			var wx: float = floorf((origin.x + lane * spread_x + sin(clock * 2.6 + fw * 2.1 + life * 4.2) * 8.0) * 0.5) * 2.0
			var wy: float = floorf((origin.y - life * rise_h) * 0.5) * 2.0
			var alpha: float = sin(life * PI) * 0.34
			if alpha <= 0.01:
				continue
			var sz: float = floorf(lerpf(6.0, 13.0, life))
			var col_outer := Color(tint.r, tint.g, tint.b, alpha * 0.65)
			var col_core := Color(1.0, 0.99, 0.95, alpha)
			# Stepped pixel-art scalloped steam puff
			draw_rect(Rect2(wx - sz, wy - sz * 0.4, sz * 2.0, sz * 0.8), col_outer)
			draw_rect(Rect2(wx - sz * 0.65, wy - sz * 0.72, sz * 1.3, sz * 1.1), col_core)
			draw_rect(Rect2(wx + sz * 0.30, wy - sz * 0.52, sz * 0.65, sz * 0.65), col_outer)

	func _draw_completed_showcase_sprite(center: Vector2, sprite_tex: Texture2D, target_w: float, target_h: float) -> void:
		var pop_sc: float = lerpf(0.72, 1.0, minf(1.0, done_anim * 1.25)) + sin(minf(done_anim, 1.0) * PI) * 0.07
		var c: Vector2 = center + Vector2(0.0, sin(clock * 2.8) * 3.0)

		# Soft warm spotlight behind trophy so 16-bit artwork pops vividly
		draw_circle(c, 118.0 * pop_sc, Color(0.14, 0.07, 0.02, 0.38))
		draw_circle(c, 98.0 * pop_sc, Color(1.0, 0.86, 0.38, 0.28))
		draw_circle(c, 70.0 * pop_sc, Color(1.0, 0.94, 0.62, 0.24))

		# Rotating golden radiant starburst rays
		for ri: int in range(12):
			var ra: float = clock * 0.48 + float(ri) * (TAU / 12.0)
			var inner_r: float = (44.0 if ri % 2 == 0 else 52.0) * pop_sc
			var outer_r: float = (106.0 if ri % 2 == 0 else 86.0) * pop_sc
			var p1: Vector2 = c + Vector2(cos(ra), sin(ra)) * inner_r
			var p2: Vector2 = c + Vector2(cos(ra), sin(ra)) * outer_r
			draw_line(p1, p2, Color(1.0, 0.90, 0.48, 0.40 if ri % 2 == 0 else 0.26), 4.0 if ri % 2 == 0 else 2.5)

		# Grounded cozy shadow underneath showcase
		_draw_ellipse_filled(c + Vector2(0.0, target_h * 0.44 * pop_sc), target_w * 0.42 * pop_sc, 14.0 * pop_sc, Color(0.08, 0.04, 0.01, 0.46), 24)

		if sprite_tex != null:
			var dw: float = target_w * pop_sc
			var dh: float = target_h * pop_sc
			draw_texture_rect(sprite_tex, Rect2(c.x - dw * 0.5, c.y - dh * 0.5, dw, dh), false)

		# Sparkling floating stars orbiting the finished culinary treasure
		for si: int in range(6):
			var sa: float = clock * 1.25 + float(si) * (TAU / 6.0)
			var sp: Vector2 = c + Vector2(cos(sa) * (target_w * 0.56) * pop_sc, sin(sa) * (target_h * 0.48) * pop_sc)
			var arm: float = (6.5 + 3.0 * sin(clock * 4.8 + float(si))) * pop_sc
			_draw_star_4pt(sp, arm, Color("#FFE67A"), Color.WHITE)

	# --------------------------------------------------------------------------
	# SCENE 1: VARENICHEK'S COPPER JAM BASIN (16-BIT HERO PROP)
	# --------------------------------------------------------------------------
	func _draw_jam_scene(w: float, h: float) -> void:
		_draw_cover_bg(tex_bg_jam, Color(0.98, 0.94, 0.90, 1.0))
		# Soft warm ambient vignette keeping pantry shelves & braided rug cozy
		draw_rect(Rect2(0.0, 0.0, w, h), Color(0.12, 0.05, 0.02, 0.10))

		var base_rect: Rect2 = get_jam_basin_rect()
		var fire_pulse: float = 0.84 + 0.16 * sin(clock * 7.2) + 0.06 * cos(clock * 12.6)
		var heat_mul: float = clampf(0.62 + jam_heat * 0.70, 0.62, 1.32)

		# Cozy simmer breathing & stir pulse when actively cooking
		var simmer_sc: float = 1.0
		var simmer_off := Vector2.ZERO
		if phase == "playing":
			simmer_sc = 1.0 + 0.008 * sin(clock * 6.4) + jam_stir_boost * 0.022
			simmer_off = Vector2(sin(clock * 11.0) * 1.3 * jam_stir_boost, sin(clock * 7.8) * 1.4)
		var dw: float = base_rect.size.x * simmer_sc
		var dh: float = base_rect.size.y * simmer_sc
		var center: Vector2 = base_rect.get_center() + simmer_off
		var draw_rect_basin := Rect2(center.x - dw * 0.5, center.y - dh * 0.5, dw, dh)

		# 1. Grounded braided-rug shadow & warm pulsing hearth ember glow beneath trivet
		var ember_pos := Vector2(draw_rect_basin.position.x + dw * 0.485, draw_rect_basin.position.y + dh * 0.845)
		_draw_ellipse_filled(ember_pos + Vector2(0.0, 10.0), dw * 0.45, dh * 0.12, Color(0.09, 0.04, 0.02, 0.44), 28)
		_draw_ellipse_filled(ember_pos + Vector2(0.0, 4.0), dw * 0.48, dh * 0.15, Color(1.0, 0.46, 0.10, 0.22 * fire_pulse * heat_mul), 28)
		_draw_ellipse_filled(ember_pos, dw * 0.29, dh * 0.10, Color(1.0, 0.66, 0.18, 0.36 * fire_pulse * heat_mul), 24)

		# 2. Crisp 16-bit Hammered Copper Jam Basin on Wrought-Iron Trivet
		if tex_prop_jam_basin != null:
			draw_texture_rect(tex_prop_jam_basin, draw_rect_basin, false)

		# 3. Subtle translucent glossy berry-glaze oval over ONLY the jam surface area
		var jam_center := Vector2(draw_rect_basin.position.x + dw * 0.492, draw_rect_basin.position.y + dh * 0.382)
		var jam_rx: float = dw * 0.300
		var jam_ry: float = dh * 0.142
		if berry_id == "cloudberry":
			_draw_ellipse_filled(jam_center, jam_rx, jam_ry, Color("#F6AA1E", 0.48), 32)
			_draw_ellipse_filled(jam_center - Vector2(dw * 0.04, dh * 0.02), jam_rx * 0.64, jam_ry * 0.56, Color("#FFE47E", 0.26), 24)
		elif berry_id == "blueberry":
			_draw_ellipse_filled(jam_center, jam_rx, jam_ry, Color("#3B2AA6", 0.50), 32)
			_draw_ellipse_filled(jam_center - Vector2(dw * 0.04, dh * 0.02), jam_rx * 0.60, jam_ry * 0.54, Color("#A494FF", 0.24), 24)
		elif berry_id == "assorted":
			_draw_ellipse_filled(jam_center, jam_rx, jam_ry, Color("#BA2D7E", 0.30), 32)
			_draw_ellipse_filled(jam_center - Vector2(dw * 0.05, dh * 0.02), jam_rx * 0.55, jam_ry * 0.48, Color("#FFB470", 0.16), 22)
		else:
			# Strawberry: whisper-light glossy ruby highlight preserving crisp 16-bit texture
			_draw_ellipse_filled(jam_center - Vector2(dw * 0.03, dh * 0.02), jam_rx * 0.68, jam_ry * 0.55, Color("#FF94AC", 0.12), 24)

		# Subtle simmering surface ripple rings & warm glossy stir shimmer inside the jam surface
		var ripple_cnt: int = 4 if phase == "playing" else 2
		for rbi: int in range(ripple_cnt):
			var fr: float = float(rbi)
			var rl: float = fmod(clock * (0.72 + jam_heat * 0.52) + fr * 0.27, 1.0)
			var rbx: float = jam_center.x + cos(fr * 2.4 + 0.5) * jam_rx * 0.55
			var rby: float = jam_center.y + sin(fr * 3.1) * jam_ry * 0.45
			draw_arc(Vector2(rbx, rby), 2.5 + rl * 5.2, 0.0, TAU, 14, Color(1.0, 0.96, 0.88, sin(rl * PI) * 0.52), 1.3)

		var gleam_pos := Vector2(jam_center.x + cos(jam_stir_angle) * jam_rx * 0.34, jam_center.y + sin(jam_stir_angle) * jam_ry * 0.28)
		_draw_ellipse_filled(gleam_pos, 10.0, 4.5, Color(berry_highlight.r, berry_highlight.g, berry_highlight.b, 0.22 if phase == "playing" else 0.12), 14)

		if jam_stir_boost > 0.05:
			_draw_ellipse_outline(jam_center, jam_rx * (0.55 + (1.0 - jam_stir_boost) * 0.25), jam_ry * 0.55, Color(1.0, 0.95, 0.84, jam_stir_boost * 0.48), 1.8, 26)

		# Rising ember sparks drifting gently past the copper belly
		for ei: int in range(5):
			var fe: float = float(ei)
			var el: float = fmod(clock * 0.52 + fe * 0.21, 1.0)
			var ex: float = floorf(ember_pos.x + sin(fe * 3.4 + clock * 2.3) * (dw * 0.36))
			var ey: float = floorf(ember_pos.y - 4.0 - el * (dh * 0.58))
			var ea: float = sin(el * PI) * 0.82 * heat_mul
			draw_rect(Rect2(ex, ey, 3.0, 3.0), Color(1.0, 0.78, 0.30, ea))

		# 4. Soft pixel-art rising fragrant steam wisps
		_draw_pixel_steam_wisps(Vector2(jam_center.x, jam_center.y - jam_ry * 0.75), jam_rx * 0.72, 86.0, 4, 0.34 if phase == "playing" else 0.24)

		# 5. Interactive Rising Sweet Foam Bubbles («Пенка!»)
		if phase == "playing":
			for fi: int in range(jam_foams.size()):
				var fm: Dictionary = jam_foams[fi]
				var fpos: Vector2 = fm["pos"]
				var frad: float = float(fm["r"])
				var is_hov: bool = (fi == hovered_foam_idx)
				var sc: float = 1.12 if is_hov else (1.0 + 0.05 * sin(clock * 6.0 + float(fi)))
				var r: float = frad * sc
				var alpha: float = clampf(float(fm.get("alpha", 1.0)), 0.0, 1.0)

				# Outer inviting golden glow halo
				if is_hov:
					draw_circle(fpos, r + 9.0, Color(1.0, 0.88, 0.42, 0.34 * alpha))
					draw_arc(fpos, r + 6.0, 0.0, TAU, 24, Color(1.0, 0.90, 0.44, 0.92 * alpha), 2.2)
				else:
					draw_arc(fpos, r + 3.0, 0.0, TAU, 20, Color(1.0, 0.86, 0.56, 0.48 * alpha), 1.4)

				# Fluffy cloud-like sweet foam lobes (cream tinted softly by selected berry)
				var foam_tint: Color = Color("#FFF6E8").lerp(berry_highlight, 0.24)
				foam_tint.a = 0.95 * alpha
				var rim_col: Color = berry_color.darkened(0.32)
				rim_col.a = 0.85 * alpha
				var lobes: Array[Vector3] = [
					Vector3(-r * 0.42, r * 0.14, r * 0.58),
					Vector3(r * 0.44, r * 0.16, r * 0.54),
					Vector3(0.0, -r * 0.22, r * 0.68),
					Vector3(0.0, r * 0.18, r * 0.64),
				]
				for lb: Vector3 in lobes:
					draw_circle(fpos + Vector2(lb.x, lb.y), lb.z + 1.8, rim_col)
				for lb: Vector3 in lobes:
					draw_circle(fpos + Vector2(lb.x, lb.y), lb.z, foam_tint)
				# Glossy sugar-pearl highlights
				draw_circle(fpos + Vector2(-r * 0.24, -r * 0.30), r * 0.20, Color(1.0, 1.0, 1.0, 0.88 * alpha))
				draw_circle(fpos + Vector2(r * 0.22, -r * 0.08), r * 0.12, Color(1.0, 1.0, 1.0, 0.72 * alpha))

		# 6. Carved Wood-and-Brass Glass «Жар» Thermometer
		if phase != "done":
			_draw_jam_heat_gauge()

		# 7. Radiant 16-bit Gingham-Capped Jam Jars Showcase on Completion!
		if phase == "done":
			_draw_completed_jam_jar(Vector2(w * 0.50, h * 0.50))

	func _draw_jam_heat_gauge() -> void:
		var gr: Rect2 = get_jam_gauge_rect()
		var cx: float = gr.position.x + gr.size.x * 0.5
		var in_gold: bool = is_jam_in_golden_zone()
		var is_hot: bool = jam_heat > JAM_HEAT_MAX_GOLD
		var pulse: float = 0.85 + 0.15 * sin(clock * 6.5)

		# Carved walnut wood housing plaque behind glass tube
		var plaque := Rect2(gr.position.x - 8.0, gr.position.y - 8.0, gr.size.x + 16.0, gr.size.y + 30.0)
		draw_rect(Rect2(plaque.position + Vector2(2.0, 3.0), plaque.size), Color(0.06, 0.03, 0.01, 0.45))
		draw_rect(plaque, Color("#3B1E0C"))
		draw_rect(Rect2(plaque.position + Vector2(2.0, 2.0), plaque.size - Vector2(4.0, 4.0)), Color("#5A3015"))
		draw_rect(Rect2(plaque.position + Vector2(2.0, 2.0), plaque.size - Vector2(4.0, 4.0)), Color("#C9943E"), false, 1.6)
		# Brass corner rivets on wood plaque
		for rv: Vector2 in [
			Vector2(plaque.position.x + 5.0, plaque.position.y + 5.0),
			Vector2(plaque.end.x - 5.0, plaque.position.y + 5.0),
			Vector2(plaque.position.x + 5.0, plaque.end.y - 5.0),
			Vector2(plaque.end.x - 5.0, plaque.end.y - 5.0),
		]:
			draw_circle(rv, 1.8, Color("#FFE288"))

		# Recessed glass tube channel with rounded brass cap
		var tube_w: float = 12.0
		var tube := Rect2(cx - tube_w * 0.5, gr.position.y, tube_w, gr.size.y + 6.0)
		draw_circle(Vector2(cx, tube.position.y), tube_w * 0.5 + 2.0, Color("#241106"))
		draw_rect(Rect2(tube.position - Vector2(2.0, 0.0), tube.size + Vector2(4.0, 0.0)), Color("#241106"))
		draw_circle(Vector2(cx, tube.position.y), tube_w * 0.5, Color("#1A0C05"))
		draw_rect(tube, Color("#1A0C05"))

		# Rich amber target zone glow (JAM_HEAT_MIN_GOLD..JAM_HEAT_MAX_GOLD)
		var gold_top_y: float = gr.position.y + gr.size.y * (1.0 - JAM_HEAT_MAX_GOLD)
		var gold_bot_y: float = gr.position.y + gr.size.y * (1.0 - JAM_HEAT_MIN_GOLD)
		var gold_h: float = gold_bot_y - gold_top_y
		var zone_a: float = (0.48 * pulse) if in_gold else 0.24
		draw_rect(Rect2(tube.position.x - 4.0, gold_top_y, tube.size.x + 8.0, gold_h), Color(1.0, 0.80, 0.22, zone_a))
		draw_rect(Rect2(tube.position.x - 4.0, gold_top_y, tube.size.x + 8.0, gold_h), Color("#FFE47A", 0.95 if in_gold else 0.65), false, 1.5)

		# Liquid amber-ember mercury column rising from bulb
		var fill_h: float = gr.size.y * clampf(jam_heat, 0.05, 1.0)
		var liquid_top: float = gr.position.y + gr.size.y - fill_h
		var fill_col: Color = Color("#F5B428") if in_gold else (Color("#E84726") if is_hot else Color("#C47A36"))
		var fill_hi: Color = Color("#FFF0A6") if in_gold else (Color("#FFA876") if is_hot else Color("#ECC07E"))
		draw_rect(Rect2(tube.position.x + 2.0, liquid_top, tube.size.x - 4.0, tube.end.y - liquid_top), fill_col)
		draw_rect(Rect2(tube.position.x + 3.0, liquid_top, 2.5, tube.end.y - liquid_top), Color(fill_hi.r, fill_hi.g, fill_hi.b, 0.82))

		# Glass specular reflection streak down left edge of tube
		draw_rect(Rect2(tube.position.x + 1.5, tube.position.y + 2.0, 1.8, tube.size.y - 4.0), Color(1.0, 0.98, 0.92, 0.26))
		# Brass collar ring at tube-to-bulb neck
		draw_rect(Rect2(cx - 9.0, gr.end.y - 1.0, 18.0, 5.0), Color("#3A1A08"))
		draw_rect(Rect2(cx - 8.0, gr.end.y, 16.0, 3.0), Color("#E3AE48"))

		# Glowing warm ember bulb at base of thermometer
		var bulb_c := Vector2(cx, gr.end.y + 11.0)
		if in_gold or is_hot:
			draw_circle(bulb_c, 16.5, Color(fill_col.r, fill_col.g, fill_col.b, 0.28 * pulse))
		draw_circle(bulb_c, 12.5, Color("#331608"))
		draw_circle(bulb_c, 10.8, Color("#C9923C"))
		draw_circle(bulb_c, 8.8, fill_col.darkened(0.20))
		draw_circle(bulb_c, 7.2, fill_col)
		draw_circle(bulb_c - Vector2(2.2, 2.4), 3.2, Color(fill_hi.r, fill_hi.g, fill_hi.b, 0.92))
		draw_circle(bulb_c - Vector2(3.2, 3.4), 1.4, Color(1.0, 1.0, 0.96, 0.90))

		# Crisp brass tick marks along right side of tube
		for ti: int in range(7):
			var frac: float = float(ti) / 6.0
			var ty: float = gr.position.y + gr.size.y * (1.0 - frac)
			var is_major: bool = (ti == 0 or ti == 3 or ti == 6)
			var tlen: float = 6.5 if is_major else 4.0
			draw_line(Vector2(tube.end.x + 1.5, ty), Vector2(tube.end.x + 1.5 + tlen, ty), Color("#F0C565" if is_major else "#B88436"), 1.6 if is_major else 1.2)

		# Gleaming brass needle pointer indicating exact heat level
		var py: float = gr.position.y + gr.size.y * (1.0 - clampf(jam_heat, 0.0, 1.0))
		var tip_x: float = tube.end.x + 1.0
		var needle_pts := PackedVector2Array([
			Vector2(tip_x, py),
			Vector2(tip_x + 11.0, py - 5.5),
			Vector2(tip_x + 14.0, py),
			Vector2(tip_x + 11.0, py + 5.5),
		])
		draw_colored_polygon(needle_pts, Color("#361808"))
		var inner_needle := PackedVector2Array([
			Vector2(tip_x + 2.0, py),
			Vector2(tip_x + 10.2, py - 3.6),
			Vector2(tip_x + 12.2, py),
			Vector2(tip_x + 10.2, py + 3.6),
		])
		draw_colored_polygon(inner_needle, Color("#FFE47E") if in_gold else Color("#E5AC44"))
		draw_circle(Vector2(tip_x + 9.5, py), 2.2, Color("#FFF9D4") if in_gold else fill_hi)

	func _draw_completed_jam_jar(center: Vector2) -> void:
		var showcase_tex: Texture2D = tex_pantry_jam_jars if tex_pantry_jam_jars != null else tex_dish_jam
		_draw_completed_showcase_sprite(center, showcase_tex, 184.0, 164.0)

	# --------------------------------------------------------------------------
	# SCENE 2: OGONEK'S SOLAR DRYER ON SUN-HEATED RIVER STONES (16-BIT)
	# --------------------------------------------------------------------------
	func _draw_solar_scene(w: float, h: float) -> void:
		_draw_cover_bg(tex_bg_solar, Color(1.0, 0.99, 0.94, 1.0))

		# Gentle animated diagonal forest sunbeam shimmer complementing painted light shafts
		for bi: int in range(3):
			var fb: float = float(bi)
			var sway: float = sin(clock * 0.65 + fb * 1.7) * 10.0
			var bx0: float = 20.0 + fb * (w * 0.24) + sway
			var beam_w: float = 42.0 + float(bi % 2) * 18.0
			var beam_pts := PackedVector2Array([
				Vector2(bx0, 0.0),
				Vector2(bx0 + beam_w, 0.0),
				Vector2(bx0 + beam_w + 128.0, h),
				Vector2(bx0 + 128.0, h),
			])
			var ba: float = 0.055 + 0.025 * sin(clock * 1.5 + fb)
			draw_colored_polygon(beam_pts, Color(1.0, 0.94, 0.58, ba))

		# Floating golden sunlit pollen motes across the clearing
		for mi: int in range(9):
			var fm: float = float(mi)
			var mx: float = fmod(fm * 61.0 + clock * 12.0, w)
			var my: float = fmod(fm * 43.0 + sin(clock * 1.4 + fm) * 16.0 + clock * 6.0, h)
			var ma: float = 0.30 + 0.30 * sin(clock * 2.6 + fm)
			draw_circle(Vector2(mx, my), 2.0, Color(1.0, 0.96, 0.68, ma))

		# 16-bit Hand-Woven Willow Drying Tray seated squarely on the central river stone
		var tray: Rect2 = get_solar_tray_rect()
		var tray_center: Vector2 = tray.get_center()

		# Soft grounded ambient shadow & warm sun-heated stone halo
		_draw_ellipse_filled(tray_center + Vector2(2.0, tray.size.y * 0.36), tray.size.x * 0.48, tray.size.y * 0.22, Color(0.10, 0.06, 0.02, 0.38), 28)
		_draw_ellipse_filled(tray_center + Vector2(0.0, 2.0), tray.size.x * 0.52, tray.size.y * 0.48, Color(1.0, 0.92, 0.54, 0.12 + 0.04 * sin(clock * 2.2)), 28)

		if tex_prop_solar_tray != null:
			draw_texture_rect(tex_prop_solar_tray, tray, false)

		# Subtle warm dappled sunlight shimmer playing gently over the tray rim & produce
		var dap1 := tray_center + Vector2(sin(clock * 0.9) * 28.0 - 24.0, cos(clock * 0.7) * 14.0 - 12.0)
		var dap2 := tray_center + Vector2(cos(clock * 0.8) * 26.0 + 30.0, sin(clock * 1.0) * 12.0 + 14.0)
		_draw_ellipse_filled(dap1, 34.0, 18.0, Color(1.0, 0.95, 0.64, 0.12 + 0.04 * sin(clock * 2.1)), 18)
		_draw_ellipse_filled(dap2, 28.0, 15.0, Color(1.0, 0.93, 0.58, 0.10 + 0.04 * cos(clock * 1.8)), 18)

		# Golden honey-crunch sparkles on toasted fruits, berries, mushrooms & hazelnuts
		for i: int in range(solar_tray_slots.size()):
			var sl: Dictionary = solar_tray_slots[i]
			var spos: Vector2 = get_solar_slot_pos(i)
			var is_toasted: bool = bool(sl.get("toasted", false))
			var tglow: float = float(sl.get("toast_glow", 0.0))
			var sflash: float = float(sl.get("scorched_flash", 0.0))

			if is_toasted:
				var shine: float = 0.20 + 0.10 * sin(clock * 3.8 + float(i)) + tglow * 0.45
				draw_circle(spos, 15.0 + tglow * 6.0, Color(1.0, 0.88, 0.34, shine))
				_draw_star_4pt(spos + Vector2(7.0, -7.0), 4.2 + 1.4 * sin(clock * 5.0 + float(i)), Color("#FFF094"), Color.WHITE)

			if sflash > 0.0:
				draw_circle(spos, 18.0, Color(0.95, 0.36, 0.14, 0.40 * sflash))

		# Interactive Golden Sunbeam Glints right over the apricots, berries, mushrooms & nuts
		if phase == "playing":
			for si: int in range(solar_spots.size()):
				var sp: Dictionary = solar_spots[si]
				var pos: Vector2 = sp["pos"]
				var age: float = float(sp.get("age", 0.0))
				var dur: float = maxf(0.01, float(sp.get("dur", SOLAR_SPOT_DURATION)))
				var prog: float = clampf(age / dur, 0.0, 1.0)
				var is_gold: bool = prog >= SOLAR_GOLD_START and prog <= SOLAR_GOLD_END
				var is_hot: bool = prog > SOLAR_GOLD_END
				var is_hov: bool = (si == hovered_spot_idx)

				# Diagonal mini sun-shaft landing directly on this item
				var shaft := PackedVector2Array([
					Vector2(pos.x - 48.0, 0.0),
					Vector2(pos.x - 14.0, 0.0),
					Vector2(pos.x + 22.0, pos.y + 6.0),
					Vector2(pos.x - 22.0, pos.y + 6.0),
				])
				var shaft_col: Color = Color(1.0, 0.88, 0.34, 0.24) if is_gold else (Color(1.0, 0.48, 0.22, 0.26) if is_hot else Color(1.0, 0.96, 0.72, 0.15))
				draw_colored_polygon(shaft, shaft_col)

				# Radiant tappable sunspot glint & rotating golden rays
				var ring_r: float = 25.0 + (3.5 if is_hov else 0.0) + (2.2 * sin(clock * 9.0) if is_gold else 0.0)
				var disc_col: Color = Color(1.0, 0.86, 0.28, 0.34) if is_gold else (Color(1.0, 0.36, 0.12, 0.34) if is_hot else Color(1.0, 0.96, 0.68, 0.22))
				draw_circle(pos, ring_r, disc_col)

				var ray_col: Color = Color("#FFE772", 0.95) if is_gold else (Color("#FF7A45", 0.94) if is_hot else Color("#FFF5B8", 0.72))
				for ri: int in range(8):
					var ra: float = clock * 2.0 + float(ri) * (TAU / 8.0)
					draw_line(pos + Vector2(cos(ra), sin(ra)) * (ring_r - 2.0), pos + Vector2(cos(ra), sin(ra)) * (ring_r + 7.0), ray_col, 2.0)

				# Ripening progress arc
				draw_arc(pos, ring_r, 0.0, TAU, 28, Color(0.22, 0.12, 0.04, 0.52), 3.8)
				draw_arc(pos, ring_r, -PI * 0.5, -PI * 0.5 + TAU * prog, 28, ray_col, 3.0)
				if is_gold:
					_draw_star_4pt(pos, 6.0 + 1.5 * sin(clock * 8.0), Color("#FFF4A8"), Color.WHITE)

		# Completed Woven Basket of Dried Apricots, Nuts & Mushrooms Showcase
		if phase == "done":
			_draw_completed_solar_platter(Vector2(w * 0.50, h * 0.50))

	func _draw_completed_solar_platter(center: Vector2) -> void:
		var showcase_tex: Texture2D = tex_pantry_dried_basket if tex_pantry_dried_basket != null else tex_dish_solar
		_draw_completed_showcase_sprite(center, showcase_tex, 184.0, 171.0)

	# --------------------------------------------------------------------------
	# SCENE 3: SWAMP MASTER & DON'S MORNING PORRIDGE (16-BIT CHUGUNOK)
	# --------------------------------------------------------------------------
	func _draw_porridge_scene(w: float, h: float) -> void:
		_draw_cover_bg(tex_bg_hearth, Color(0.97, 0.94, 0.90, 1.0))
		draw_rect(Rect2(0.0, 0.0, w, h), Color(0.10, 0.05, 0.02, 0.12))

		# Cheering Duo framed warm gold medallions in upper-left & upper-right corners
		var bounce: float = -sin(porridge_cheer_bounce * PI) * 7.0
		_draw_mini_cheer_portrait(Rect2(14.0, 10.0 + bounce, 64.0, 60.0), tex_swamp)
		_draw_mini_cheer_portrait(Rect2(w - 78.0, 10.0 + bounce, 64.0, 60.0), tex_don)

		# 16-bit Cast-Iron Chugunok centered on the stone hearth
		var base_pot: Rect2 = get_porridge_pot_rect()
		var fire_pulse: float = 0.84 + 0.16 * sin(clock * 7.4) + 0.05 * cos(clock * 11.8)
		var pour_sc: float = 1.0 + sin(porridge_pour_anim * PI) * 0.028
		var pw: float = base_pot.size.x * pour_sc
		var ph: float = base_pot.size.y * pour_sc
		var pc: Vector2 = base_pot.get_center()
		var draw_pot := Rect2(pc.x - pw * 0.5, pc.y - ph * 0.5, pw, ph)

		# Grounded hearthstone shadow & pulsing warm ember glow beneath chugunok
		var ember_pos := Vector2(draw_pot.position.x + pw * 0.50, draw_pot.position.y + ph * 0.855)
		_draw_ellipse_filled(ember_pos + Vector2(0.0, 10.0), pw * 0.52, ph * 0.10, Color(0.06, 0.03, 0.01, 0.52), 26)
		_draw_ellipse_filled(ember_pos + Vector2(0.0, 4.0), pw * 0.56, ph * 0.14, Color(1.0, 0.48, 0.10, 0.24 * fire_pulse), 26)
		_draw_ellipse_filled(ember_pos, pw * 0.32, ph * 0.08, Color(1.0, 0.68, 0.20, 0.40 * fire_pulse), 22)

		if tex_prop_porridge_chugunok != null:
			draw_texture_rect(tex_prop_porridge_chugunok, draw_pot, false)

		# Porridge rim center for pour streams, shimmer & curling steam puffs
		var rim_c := Vector2(draw_pot.position.x + pw * 0.50, draw_pot.position.y + ph * 0.365)

		# Subtle warm golden step shimmer glowing gently on the porridge surface
		if porridge_step >= 1:
			var step_alpha: float = 0.14 + 0.05 * float(porridge_step) + 0.04 * sin(clock * 4.0)
			_draw_ellipse_filled(rim_c, pw * 0.27, ph * 0.09, Color(1.0, 0.90, 0.48, step_alpha), 24)

		# Animated ingredient pour stream arcing into the chugunok rim
		if porridge_pour_anim > 0.0:
			var pt: float = 1.0 - porridge_pour_anim
			var top_p := Vector2(rim_c.x + 18.0 * (1.0 - pt), rim_c.y - 86.0)
			var bot_p := rim_c + Vector2(0.0, 4.0)
			draw_line(top_p, bot_p, Color(porridge_pour_color.r, porridge_pour_color.g, porridge_pour_color.b, porridge_pour_anim * 0.92), 8.5)
			draw_line(top_p, bot_p, Color(1.0, 1.0, 0.96, porridge_pour_anim * 0.65), 3.2)
			_draw_ellipse_outline(bot_p, lerpf(10.0, 34.0, pt), lerpf(4.0, 13.0, pt), Color(1.0, 0.96, 0.82, porridge_pour_anim * 0.72), 2.0, 20)

		# Rising ember sparks around hearth base
		for ei: int in range(4):
			var fe: float = float(ei)
			var el: float = fmod(clock * 0.48 + fe * 0.25, 1.0)
			var ex: float = floorf(ember_pos.x + sin(fe * 3.1 + clock * 2.1) * (pw * 0.42))
			var ey: float = floorf(ember_pos.y - 4.0 - el * (ph * 0.52))
			draw_rect(Rect2(ex, ey, 3.0, 3.0), Color(1.0, 0.78, 0.30, sin(el * PI) * 0.78))

		# Soft curling pixel-art steam puffs rising from the hot chugunok
		_draw_pixel_steam_wisps(Vector2(rim_c.x, rim_c.y - 16.0), pw * 0.24, 82.0, 4, 0.32)

		# Interactive Golden Rhythm Warmth Ring expanding/contracting around the pot rim
		if phase == "playing" and porridge_step < PORRIDGE_STEPS.size():
			_draw_porridge_warmth_ring()

		# Completed Radiant Chugunok Showcase!
		if phase == "done":
			_draw_completed_porridge_bowl(Vector2(w * 0.50, h * 0.50))

	func _draw_mini_cheer_portrait(rect: Rect2, port_tex: Texture2D) -> void:
		# Soft drop shadow
		draw_rect(Rect2(rect.position + Vector2(2.0, 3.0), rect.size), Color(0.08, 0.04, 0.01, 0.46))
		# Warm recessed amber-cream medallion backdrop with rich carved brown-gold border
		var inner := Rect2(rect.position + Vector2(4.0, 4.0), rect.size - Vector2(8.0, 8.0))
		draw_rect(inner, PARCHMENT_PORTRAIT_BG)
		draw_rect(Rect2(inner.position, Vector2(inner.size.x, inner.size.y * 0.42)), Color(1.0, 0.96, 0.86, 0.35))
		draw_rect(inner, Color("#6F3E16"), false, 1.5)

		if port_tex != null:
			var pad := Vector2(2.0, 2.0)
			var fit_rect := Rect2(inner.position + pad, inner.size - pad * 2.0)
			var tw: float = maxf(1.0, float(port_tex.get_width()))
			var th: float = maxf(1.0, float(port_tex.get_height()))
			var sc: float = minf(fit_rect.size.x / tw, fit_rect.size.y / th)
			var dw: float = tw * sc
			var dh: float = th * sc
			var dest := Rect2(
				fit_rect.position.x + (fit_rect.size.x - dw) * 0.5,
				fit_rect.position.y + (fit_rect.size.y - dh) * 0.5,
				dw,
				dh
			)
			draw_texture_rect(port_tex, dest, false)

		if tex_frame_gold != null:
			draw_texture_rect(tex_frame_gold, rect, false)
		else:
			draw_rect(rect, Color("#D9A445"), false, 2.5)

	func _draw_porridge_warmth_ring() -> void:
		var rc: Vector2 = get_porridge_ring_center()
		var pulse_r: float = get_porridge_pulse_radius()
		var in_perf: bool = is_porridge_in_perfect_zone()
		var in_good: bool = is_porridge_in_good_zone()

		# Subtle warm contrast halo behind target ring (light enough to admire the porridge!)
		draw_arc(rc, PORRIDGE_RING_TARGET_R, 0.0, TAU, 44, Color(0.14, 0.07, 0.02, 0.32), PORRIDGE_RING_PERFECT_TOL * 1.9)

		# Golden target sweet-band
		var band_a: float = 0.38 if in_perf else (0.22 if in_good else 0.14)
		draw_arc(rc, PORRIDGE_RING_TARGET_R, 0.0, TAU, 44, Color(1.0, 0.84, 0.30, band_a), PORRIDGE_RING_PERFECT_TOL * 1.5)
		draw_arc(rc, PORRIDGE_RING_TARGET_R, 0.0, TAU, 44, Color("#FFE478", 0.96 if in_perf else 0.72), 3.0 if in_perf else 2.0)

		# 4 cardinal star pips on golden target ring
		for di: int in range(4):
			var da: float = float(di) * (PI * 0.5)
			var dp: Vector2 = rc + Vector2(cos(da), sin(da)) * PORRIDGE_RING_TARGET_R
			_draw_star_4pt(dp, 5.5 if in_perf else 3.8, Color("#FFF0A0") if in_perf else Color("#D8A64E"), Color.WHITE)

		# Animated breathing bubble-beat pulse ring
		var pulse_col: Color = Color("#FFF4A8") if in_perf else (Color("#F7C259") if in_good else Color("#E6C89E"))
		draw_arc(rc, pulse_r, 0.0, TAU, 44, Color(0.16, 0.08, 0.02, 0.74), 5.8)
		draw_arc(rc, pulse_r, 0.0, TAU, 44, pulse_col, 3.4)

		# Compact royal center ingredient medallion
		var med_r: float = 21.0 + (2.0 if porridge_ring_hovered else 0.0)
		draw_circle(rc, med_r + 2.0, Color("#3B1F0C"))
		draw_circle(rc, med_r, Color("#FAF0D6"))
		draw_arc(rc, med_r, 0.0, TAU, 24, Color("#D89A32"), 2.0)

		if porridge_step == 0:
			var drop_pts := PackedVector2Array([
				rc + Vector2(0.0, -12.0),
				rc + Vector2(8.5, 2.0),
				rc + Vector2(7.0, 9.5),
				rc + Vector2(0.0, 12.0),
				rc + Vector2(-7.0, 9.5),
				rc + Vector2(-8.5, 2.0),
			])
			draw_colored_polygon(drop_pts, Color("#B4C8DE"))
			draw_circle(rc + Vector2(0.0, 3.5), 8.0, Color("#FFFDF8"))
			draw_colored_polygon(PackedVector2Array([rc + Vector2(0.0, -10.5), rc + Vector2(7.0, 2.0), rc + Vector2(-7.0, 2.0)]), Color("#FFFDF8"))
			draw_circle(rc + Vector2(-2.5, 2.0), 2.2, Color("#DCEAF8"))
		elif porridge_step == 1 and tex_honey != null:
			draw_texture_rect(tex_honey, Rect2(rc.x - 14.0, rc.y - 14.0, 28.0, 28.0), false)
		elif porridge_step == 2 and tex_cloudberry != null:
			draw_texture_rect(tex_cloudberry, Rect2(rc.x - 14.0, rc.y - 14.0, 28.0, 28.0), false)

	func _draw_completed_porridge_bowl(center: Vector2) -> void:
		var showcase_tex: Texture2D = tex_prop_porridge_chugunok if tex_prop_porridge_chugunok != null else tex_dish_porridge
		_draw_completed_showcase_sprite(center, showcase_tex, 174.0, 212.0)


# ==============================================================================
# TAB STATE & WIDGET REFERENCES
# ==============================================================================
var _ui_built: bool = false
var _tex_cache: Dictionary = {}

var _active_mode: String = MODE_JAM
var _selected_berry_id: String = "strawberry"
var _phase: String = "idle"  # "idle" | "playing" | "done"

# Gameplay counters (Mode 1: Jam)
var _jam_elapsed: float = 0.0
var _jam_heat: float = 0.54
var _jam_gold_time: float = 0.0
var _jam_skims: int = 0
var _jam_spawn_timer: float = 0.0
var _jam_bubble_sfx_cd: float = 0.0

# Gameplay counters (Mode 2: Solar Dryer)
var _solar_toasted: int = 0
var _solar_perfect_toasts: int = 0
var _solar_scorches: int = 0
var _solar_spawn_timer: float = 0.0

# Gameplay counters (Mode 3: Morning Porridge)
var _porridge_step: int = 0
var _porridge_score: int = 0
var _porridge_perfects: int = 0
var _porridge_finish_delay: float = -1.0

# Last cooked dish tracking & local session counts
var _last_result: Dictionary = {}
var _served_current_batch: bool = false
var _session_cooked_counts: Dictionary = {
	"amber_berry_jam": 0,
	"solar_dried_mix": 0,
	"morning_milk_porridge": 0,
}

# UI nodes
var _stage: _CulinaryStageCanvas
var _mode_btns: Dictionary = {}  # mode_id -> Button

var _chef_portrait_rect: TextureRect
var _chef_title_lbl: Label
var _chef_tip_lbl: Label

var _options_card: PanelContainer
var _jam_options_box: VBoxContainer
var _berry_btns: Dictionary = {}  # berry_id -> Button

var _solar_options_box: VBoxContainer
var _porridge_options_box: VBoxContainer
var _porridge_step_badges: Array[PanelContainer] = []
var _porridge_step_lbls: Array[Label] = []

var _status_title_lbl: Label
var _status_counter_lbl: Label
var _progress_meter: _StorybookProgressMeter
var _star_goal_pills: Array[PanelContainer] = []
var _star_goal_lbls: Array[Label] = []
var _status_detail_lbl: Label

var _pantry_summary_card: PanelContainer
var _pantry_owned_lbl: Label
var _pantry_best_lbl: Label
var _pantry_reward_lbl: Label
var _pantry_shelf_lbl: Label
var _pantry_ready_lbl: Label

var _primary_btn: Button
var _serve_table_btn: Button
var _winter_pantry_btn: Button


# ==============================================================================
# LIFECYCLE
# ==============================================================================

func _init() -> void:
	name = "JamAndSolarTab"
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("margin_left", 4)
	add_theme_constant_override("margin_right", 4)
	add_theme_constant_override("margin_top", 4)
	add_theme_constant_override("margin_bottom", 4)


func _ready() -> void:
	_build_ui()
	if EventBus != null:
		if EventBus.has_signal("winter_pantry_updated") and not EventBus.winter_pantry_updated.is_connected(_on_external_pantry_updated):
			EventBus.winter_pantry_updated.connect(_on_external_pantry_updated)
		if EventBus.has_signal("culinary_updated") and not EventBus.culinary_updated.is_connected(_on_external_pantry_updated):
			EventBus.culinary_updated.connect(_on_external_pantry_updated)
	_switch_mode(MODE_JAM, true)


func _exit_tree() -> void:
	if EventBus != null:
		if EventBus.has_signal("winter_pantry_updated") and EventBus.winter_pantry_updated.is_connected(_on_external_pantry_updated):
			EventBus.winter_pantry_updated.disconnect(_on_external_pantry_updated)
		if EventBus.has_signal("culinary_updated") and EventBus.culinary_updated.is_connected(_on_external_pantry_updated):
			EventBus.culinary_updated.disconnect(_on_external_pantry_updated)


func _on_external_pantry_updated() -> void:
	if _ui_built:
		_sync_all_ui()


func _process(delta: float) -> void:
	if not _ui_built or not is_visible_in_tree():
		return
	var dt: float = minf(delta, 0.05)

	if _phase == "playing":
		if _active_mode == MODE_JAM:
			_step_jam_gameplay(dt)
		elif _active_mode == MODE_SOLAR:
			_step_solar_gameplay(dt)
		else:
			_step_porridge_gameplay(dt)

	if _stage != null:
		_stage.step_visuals(dt)
	if _progress_meter != null:
		_progress_meter.step_pulse(dt)


# ==============================================================================
# PUBLIC API
# ==============================================================================

func refresh_tab() -> void:
	if not _ui_built:
		return
	_sync_all_ui()
	if _stage != null:
		_stage.queue_redraw()


func handle_action_key() -> bool:
	if not _ui_built or not is_visible_in_tree():
		return false
	if _phase == "idle" or _phase == "done":
		_start_active_mode()
		return true
	if _active_mode == MODE_JAM:
		_action_jam_skim_or_stir()
		return true
	if _active_mode == MODE_SOLAR:
		_action_solar_catch_best()
		return true
	_action_porridge_add_step()
	return true


# ==============================================================================
# TEXTURE & ROYAL STORYBOOK STYLE HELPERS
# ==============================================================================

func _get_tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	if path.is_empty():
		return null
	if ResourceLoader.exists(path):
		var loaded: Resource = load(path)
		if loaded is Texture2D:
			_tex_cache[path] = loaded as Texture2D
			return loaded as Texture2D
	var abs_path: String = ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_path):
		var img := Image.new()
		if img.load(abs_path) == OK:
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


func _make_card_style(kind: String, pad_x: int = 10, pad_y: int = 8) -> StyleBox:
	var path: String = PATH_CARD_WOOD
	if kind == "gold":
		path = PATH_CARD_GOLD
	elif kind == "royal":
		path = PATH_CARD_ROYAL
	var tex: Texture2D = _get_tex(path)
	if tex != null:
		return _make_9slice(tex, 18, 18, 18, 18, pad_x, pad_x, pad_y, pad_y)
	return PopuhovoTheme.make_wood_box(pad_x, pad_y)


func _make_inset_box(bg_col: Color, border_col: Color, pad_x: int = 8, pad_y: int = 6) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


func _style_button(btn: Button, is_gold: bool, font_size: int = 13, min_sz: Vector2 = Vector2(96.0, 34.0)) -> void:
	btn.custom_minimum_size = min_sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", Color("#2D1404"))
	btn.add_theme_color_override("font_hover_color", Color("#1A0A02"))
	btn.add_theme_color_override("font_pressed_color", Color("#2D1404"))
	btn.add_theme_color_override("font_disabled_color", Color(0.38, 0.27, 0.18, 0.72))
	if is_gold:
		btn.add_theme_color_override("font_outline_color", Color(1.0, 0.97, 0.80, 0.72))
		btn.add_theme_constant_override("outline_size", 1)
	else:
		btn.add_theme_constant_override("outline_size", 0)

	var p_norm: String = PATH_BTN_GOLD_NORMAL if is_gold else PATH_BTN_PARCH_NORMAL
	var p_hov: String = PATH_BTN_GOLD_HOVER if is_gold else PATH_BTN_PARCH_HOVER
	var t_norm: Texture2D = _get_tex(p_norm)
	var t_hov: Texture2D = _get_tex(p_hov)
	if t_norm != null:
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 10, 10, 8, 8, 8, 8, 4, 4))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_norm, 10, 10, 8, 8, 8, 8, 5, 3))
		btn.add_theme_stylebox_override("disabled", _make_9slice(t_norm, 10, 10, 8, 8, 8, 8, 4, 4))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 10, 10, 8, 8, 8, 8, 4, 4))


# ==============================================================================
# UI CONSTRUCTION (STRICTLY <= 930 x 456, ZERO CLIPPING!)
# ==============================================================================

func _build_ui() -> void:
	if _ui_built:
		return
	_ui_built = true

	var main_row := HBoxContainer.new()
	main_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_row.add_theme_constant_override("separation", 10)
	add_child(main_row)

	# ---------------- LEFT: INTERACTIVE CULINARY STAGE (~522 x 448) ----------------
	var stage_frame := PanelContainer.new()
	stage_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage_frame.custom_minimum_size = Vector2(460.0, 420.0)
	stage_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stage_frame.add_theme_stylebox_override("panel", _make_card_style("wood", 10, 10))
	main_row.add_child(stage_frame)

	_stage = _CulinaryStageCanvas.new()
	_stage.owner_tab = self
	_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_stage.tex_bg_jam = _get_tex(PATH_BG_JAM)
	_stage.tex_bg_solar = _get_tex(PATH_BG_SOLAR)
	_stage.tex_bg_hearth = _get_tex(PATH_BG_HEARTH)
	_stage.tex_prop_jam_basin = _get_tex(PATH_PROP_JAM_BASIN)
	_stage.tex_prop_solar_tray = _get_tex(PATH_PROP_SOLAR_TRAY)
	_stage.tex_prop_porridge_chugunok = _get_tex(PATH_PROP_PORRIDGE_CHUGUNOK)
	_stage.tex_pantry_jam_jars = _get_tex(PATH_PROP_PANTRY_JAM_JARS)
	_stage.tex_pantry_dried_basket = _get_tex(PATH_PROP_PANTRY_DRIED_BASKET)
	_stage.tex_frame_gold = _get_tex(PATH_PORTRAIT_FRAME_GOLD)
	_stage.tex_don = _get_tex(PATH_PORTRAIT_DON)
	_stage.tex_swamp = _get_tex(PATH_PORTRAIT_SWAMP)
	_stage.tex_cloudberry = _get_tex(PATH_ICON_CLOUDBERRY)
	_stage.tex_honey = _get_tex(PATH_ICON_HONEY)
	_stage.tex_dish_jam = _get_tex(PATH_ICON_JAM)
	_stage.tex_dish_solar = _get_tex(PATH_ICON_SOLAR_MIX)
	_stage.tex_dish_porridge = _get_tex(PATH_ICON_PORRIDGE)
	_stage.foam_clicked.connect(_on_stage_foam_clicked)
	_stage.jam_pot_clicked.connect(_on_stage_jam_pot_clicked)
	_stage.solar_spot_clicked.connect(_on_stage_solar_spot_clicked)
	_stage.porridge_beat_clicked.connect(_on_stage_porridge_beat_clicked)
	_stage.idle_stage_clicked.connect(_start_active_mode)
	stage_frame.add_child(_stage)

	# ---------------- RIGHT: SIDEBAR (~390px wide, strictly <= 440px tall) ----------------
	var right_col := VBoxContainer.new()
	right_col.custom_minimum_size = Vector2(390.0, 0.0)
	right_col.size_flags_horizontal = Control.SIZE_SHRINK_END
	right_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 5)
	main_row.add_child(right_col)

	# 1. Top Mode Pill Selector (3 crisp pills: Варенье | Сушилка | Каша)
	var pill_row := HBoxContainer.new()
	pill_row.add_theme_constant_override("separation", 6)
	right_col.add_child(pill_row)

	var pill_defs: Array[Dictionary] = [
		{"id": MODE_JAM, "label": "Варенье"},
		{"id": MODE_SOLAR, "label": "Сушилка"},
		{"id": MODE_PORRIDGE, "label": "Каша"},
	]
	for pdef: Dictionary in pill_defs:
		var mid: String = str(pdef["id"])
		var btn := Button.new()
		btn.text = str(pdef["label"])
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_button(btn, mid == MODE_JAM, 12, Vector2(0.0, 30.0))
		btn.pressed.connect(func() -> void:
			AudioSystem.play_ui_click()
			_switch_mode(mid, false)
		)
		pill_row.add_child(btn)
		_mode_btns[mid] = btn

	# 2. Chef Portrait Card (72x72 recessed warm amber-cream frame + carved brown-gold border)
	var chef_card := PanelContainer.new()
	chef_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	chef_card.add_theme_stylebox_override("panel", _make_card_style("gold", 9, 5))
	right_col.add_child(chef_card)

	var chef_row := HBoxContainer.new()
	chef_row.add_theme_constant_override("separation", 9)
	chef_card.add_child(chef_row)

	var port_outer := Control.new()
	port_outer.custom_minimum_size = Vector2(72.0, 72.0)
	port_outer.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	port_outer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chef_row.add_child(port_outer)

	var port_backdrop := Panel.new()
	port_backdrop.position = Vector2(3.0, 3.0)
	port_backdrop.size = Vector2(66.0, 66.0)
	port_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var port_bg_sb := StyleBoxFlat.new()
	port_bg_sb.bg_color = PARCHMENT_PORTRAIT_BG
	port_bg_sb.border_color = Color("#7A4519")
	port_bg_sb.set_border_width_all(2)
	port_bg_sb.set_corner_radius_all(5)
	port_backdrop.add_theme_stylebox_override("panel", port_bg_sb)
	port_outer.add_child(port_backdrop)

	var port_clip := Control.new()
	port_clip.position = Vector2(5.0, 5.0)
	port_clip.size = Vector2(62.0, 62.0)
	port_clip.clip_contents = true
	port_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	port_outer.add_child(port_clip)

	_chef_portrait_rect = TextureRect.new()
	_chef_portrait_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_chef_portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_chef_portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_chef_portrait_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	port_clip.add_child(_chef_portrait_rect)

	var port_frame_tex: Texture2D = _get_tex(PATH_PORTRAIT_FRAME_GOLD)
	var port_frame := Panel.new()
	port_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	port_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	port_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if port_frame_tex != null:
		port_frame.add_theme_stylebox_override("panel", _make_9slice(port_frame_tex, 9, 9, 9, 9, 0, 0, 0, 0))
	else:
		var fb := StyleBoxFlat.new()
		fb.bg_color = Color(0.0, 0.0, 0.0, 0.0)
		fb.border_color = Color("#D8A042")
		fb.set_border_width_all(3)
		fb.set_corner_radius_all(6)
		port_frame.add_theme_stylebox_override("panel", fb)
	port_outer.add_child(port_frame)

	var chef_txt_col := VBoxContainer.new()
	chef_txt_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chef_txt_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	chef_txt_col.add_theme_constant_override("separation", 2)
	chef_row.add_child(chef_txt_col)

	_chef_title_lbl = PopuhovoTheme.make_label("Медный таз Вареничка", 13, INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	chef_txt_col.add_child(_chef_title_lbl)

	_chef_tip_lbl = PopuhovoTheme.make_label("", 11, INK_WARM, HORIZONTAL_ALIGNMENT_LEFT, false, false)
	_chef_tip_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_chef_tip_lbl.add_theme_constant_override("line_spacing", 0)
	chef_txt_col.add_child(_chef_tip_lbl)

	# 3. Mode Options & Styled Royal Storybook Progress Meter Card
	_options_card = PanelContainer.new()
	_options_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_options_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_options_card.add_theme_stylebox_override("panel", _make_card_style("royal", 9, 6))
	right_col.add_child(_options_card)

	var opt_vb := VBoxContainer.new()
	opt_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	opt_vb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	opt_vb.add_theme_constant_override("separation", 5)
	_options_card.add_child(opt_vb)

	# 3a. Jam Berry Base Selector (2x2 crisp berry buttons)
	_jam_options_box = VBoxContainer.new()
	_jam_options_box.add_theme_constant_override("separation", 3)
	opt_vb.add_child(_jam_options_box)

	var berry_hdr := PopuhovoTheme.make_label("Ягодная основа из кладовой:", 11, INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_jam_options_box.add_child(berry_hdr)

	var berry_grid := GridContainer.new()
	berry_grid.columns = 2
	berry_grid.add_theme_constant_override("h_separation", 6)
	berry_grid.add_theme_constant_override("v_separation", 4)
	_jam_options_box.add_child(berry_grid)

	for bdef: Dictionary in BERRY_BASES:
		var bid: String = str(bdef["id"])
		var bbtn := Button.new()
		bbtn.text = str(bdef["name"])
		bbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bbtn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		bbtn.clip_text = true
		bbtn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		bbtn.expand_icon = true
		var bico: Texture2D = _get_tex(str(bdef["icon"]))
		if bico != null:
			bbtn.icon = bico
		_style_button(bbtn, bid == _selected_berry_id, 11, Vector2(0.0, 26.0))
		bbtn.pressed.connect(func() -> void:
			AudioSystem.play_ui_click()
			_select_berry_base(bid)
		)
		berry_grid.add_child(bbtn)
		_berry_btns[bid] = bbtn

	# 3b. Solar Dryer River-Stone Tray Ingredients Strip
	_solar_options_box = VBoxContainer.new()
	_solar_options_box.add_theme_constant_override("separation", 3)
	_solar_options_box.visible = false
	opt_vb.add_child(_solar_options_box)

	var solar_hdr := PopuhovoTheme.make_label("На ивовом подносе на камнях:", 11, INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_solar_options_box.add_child(solar_hdr)

	var solar_row := HBoxContainer.new()
	solar_row.add_theme_constant_override("separation", 4)
	_solar_options_box.add_child(solar_row)

	for sitem: Dictionary in SOLAR_TRAY_ITEMS:
		var chip := PanelContainer.new()
		chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		chip.add_theme_stylebox_override("panel", _make_inset_box(Color("#FAF1DC"), Color("#D2A458"), 3, 3))
		solar_row.add_child(chip)

		var cv := VBoxContainer.new()
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 1)
		chip.add_child(cv)

		var ic := TextureRect.new()
		ic.texture = _get_tex(str(sitem["icon"]))
		ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ic.custom_minimum_size = Vector2(20.0, 20.0)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		cv.add_child(ic)

		var ilbl := PopuhovoTheme.make_label(str(sitem["label"]), 10, INK_WARM, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		cv.add_child(ilbl)

	var solar_note := PopuhovoTheme.make_label("Никаких сковородок — только солнце и тёплые камни!", 10, INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, false)
	_solar_options_box.add_child(solar_note)

	# 3c. Morning Porridge 3-Step Ingredient Checklist
	_porridge_options_box = VBoxContainer.new()
	_porridge_options_box.add_theme_constant_override("separation", 3)
	_porridge_options_box.visible = false
	opt_vb.add_child(_porridge_options_box)

	var por_hdr := PopuhovoTheme.make_label("Порядок утренней каши:", 11, INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_porridge_options_box.add_child(por_hdr)

	_porridge_step_badges.clear()
	_porridge_step_lbls.clear()
	for sdef: Dictionary in PORRIDGE_STEPS:
		var badge := PanelContainer.new()
		badge.add_theme_stylebox_override("panel", _make_inset_box(Color("#FAF1DC"), Color("#C99E58"), 7, 2))
		_porridge_options_box.add_child(badge)

		var slbl := PopuhovoTheme.make_label("○  %s" % str(sdef["short"]), 11, INK_WARM, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		badge.add_child(slbl)
		_porridge_step_badges.append(badge)
		_porridge_step_lbls.append(slbl)

	# 3d. Royal Storybook Progress Meter + ★ / ★★ / ★★★ Goal Badges
	var status_inset := PanelContainer.new()
	status_inset.add_theme_stylebox_override("panel", _make_inset_box(Color("#FAF2DF"), Color("#C99B4E"), 8, 5))
	opt_vb.add_child(status_inset)

	var st_vb := VBoxContainer.new()
	st_vb.add_theme_constant_override("separation", 4)
	status_inset.add_child(st_vb)

	var st_top := HBoxContainer.new()
	st_vb.add_child(st_top)

	_status_title_lbl = PopuhovoTheme.make_label("Готово к варке", 11, INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_status_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	st_top.add_child(_status_title_lbl)

	_status_counter_lbl = PopuhovoTheme.make_label("0 / 5", 11, Color("#8A4E10"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	st_top.add_child(_status_counter_lbl)

	_progress_meter = _StorybookProgressMeter.new()
	st_vb.add_child(_progress_meter)

	var star_row := HBoxContainer.new()
	star_row.add_theme_constant_override("separation", 4)
	st_vb.add_child(star_row)

	_star_goal_pills.clear()
	_star_goal_lbls.clear()
	for gi: int in range(3):
		var gpill := PanelContainer.new()
		gpill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		gpill.add_theme_stylebox_override("panel", _make_inset_box(Color("#F4E6C8"), Color("#C99E58"), 4, 1))
		star_row.add_child(gpill)
		var glbl := PopuhovoTheme.make_label("★", 10, INK_WARM, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		gpill.add_child(glbl)
		_star_goal_pills.append(gpill)
		_star_goal_lbls.append(glbl)

	_status_detail_lbl = PopuhovoTheme.make_label("Ягоды и крупа уже готовы — начинай в любой момент!", 10, INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, false)
	_status_detail_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	st_vb.add_child(_status_detail_lbl)

	# 4. Compact «Урожай и Зимняя кладовая» Storybook Summary Card
	_pantry_summary_card = PanelContainer.new()
	var sum_sb := _make_inset_box(Color("#FBF1DA"), Color("#C6913E"), 9, 5)
	sum_sb.set_border_width_all(2)
	sum_sb.set_corner_radius_all(7)
	_pantry_summary_card.add_theme_stylebox_override("panel", sum_sb)
	right_col.add_child(_pantry_summary_card)

	var sum_vb := VBoxContainer.new()
	sum_vb.add_theme_constant_override("separation", 2)
	_pantry_summary_card.add_child(sum_vb)

	var sum_r1 := HBoxContainer.new()
	sum_vb.add_child(sum_r1)
	var sum_hdr := PopuhovoTheme.make_label("Урожай и Зимняя кладовая", 11, INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	sum_hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sum_r1.add_child(sum_hdr)
	_pantry_owned_lbl = PopuhovoTheme.make_label("В корзинке: 0", 11, Color("#8A4E10"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	sum_r1.add_child(_pantry_owned_lbl)

	var sum_r2 := HBoxContainer.new()
	sum_vb.add_child(sum_r2)
	_pantry_best_lbl = PopuhovoTheme.make_label("Лучший сорт: ещё нет", 11, Color("#8B4D0E"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_pantry_best_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sum_r2.add_child(_pantry_best_lbl)
	_pantry_reward_lbl = PopuhovoTheme.make_label("До +7 пуг. · +14 пух", 10, INK_WARM, HORIZONTAL_ALIGNMENT_RIGHT, false, false)
	sum_r2.add_child(_pantry_reward_lbl)

	var sum_r3 := HBoxContainer.new()
	sum_vb.add_child(sum_r3)
	_pantry_shelf_lbl = PopuhovoTheme.make_label("Полка: 0 / 6", 11, INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, false)
	_pantry_shelf_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pantry_shelf_lbl.clip_text = true
	_pantry_shelf_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	sum_r3.add_child(_pantry_shelf_lbl)
	_pantry_ready_lbl = PopuhovoTheme.make_label("Кладовая: 0%", 11, Color("#2E6424"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	sum_r3.add_child(_pantry_ready_lbl)

	# 5. Bottom Action Deck (Primary Gilded Action + «На стол в гнезде!» & «В Зимнюю кладовую! (+1)»)
	var action_vb := VBoxContainer.new()
	action_vb.add_theme_constant_override("separation", 5)
	right_col.add_child(action_vb)

	_primary_btn = Button.new()
	_primary_btn.text = "Поставить медный таз!"
	_primary_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_button(_primary_btn, true, 13, Vector2(0.0, 36.0))
	_primary_btn.pressed.connect(_on_primary_btn_pressed)
	action_vb.add_child(_primary_btn)

	var bottom_row := HBoxContainer.new()
	bottom_row.add_theme_constant_override("separation", 6)
	action_vb.add_child(bottom_row)

	_serve_table_btn = Button.new()
	_serve_table_btn.text = "На стол в гнезде!"
	_serve_table_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_serve_table_btn.size_flags_stretch_ratio = 0.88
	_serve_table_btn.expand_icon = true
	_serve_table_btn.clip_text = true
	_serve_table_btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var tbl_ico: Texture2D = _get_tex(PATH_ICON_NEST_TABLE)
	if tbl_ico != null:
		_serve_table_btn.icon = tbl_ico
	_style_button(_serve_table_btn, false, 11, Vector2(0.0, 32.0))
	_serve_table_btn.disabled = true
	_serve_table_btn.pressed.connect(_on_serve_table_pressed)
	bottom_row.add_child(_serve_table_btn)

	_winter_pantry_btn = Button.new()
	_winter_pantry_btn.text = "В Зимнюю кладовую! (+1)"
	_winter_pantry_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_winter_pantry_btn.size_flags_stretch_ratio = 1.12
	_winter_pantry_btn.expand_icon = true
	_winter_pantry_btn.clip_text = true
	_winter_pantry_btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var wp_ico: Texture2D = _get_tex(PATH_ICON_WINTER_PANTRY)
	if wp_ico != null:
		_winter_pantry_btn.icon = wp_ico
	_style_button(_winter_pantry_btn, false, 11, Vector2(0.0, 32.0))
	_winter_pantry_btn.disabled = true
	_winter_pantry_btn.pressed.connect(_on_stock_winter_pantry_pressed)
	bottom_row.add_child(_winter_pantry_btn)


# ==============================================================================
# MODE SWITCHING & STATE MANAGEMENT
# ==============================================================================

func _switch_mode(mode_id: String, silent: bool = false) -> void:
	if not MODE_ORDER.has(mode_id):
		return
	_active_mode = mode_id
	_phase = "idle"
	_served_current_batch = false
	_porridge_finish_delay = -1.0

	if _stage != null:
		_stage.mode_id = mode_id
		_stage.phase = "idle"
		_stage.jam_foams.clear()
		_stage.solar_spots.clear()
		_stage.particles.clear()
		_stage.float_popups.clear()
		_stage.bubble_timer = 0.0
		_stage.jam_heat = 0.54
		_stage.jam_skims = 0
		_stage.solar_toasted = 0
		_stage.solar_scorches = 0
		_stage.porridge_step = 0
		_stage.porridge_ring_phase = 0.0
		_stage._init_solar_tray_slots()

	_apply_berry_visuals()
	_sync_all_ui()

	if not silent and _stage != null:
		if mode_id == MODE_JAM:
			_stage.show_bubble("Выбирай ягоду и ставь таз на угольки!", Vector2(250.0, 84.0), 2.2)
		elif mode_id == MODE_SOLAR:
			_stage.show_bubble("Никаких сковородок — только тёплый солнечный свет!", Vector2(250.0, 80.0), 2.5)
		else:
			_stage.show_bubble("Хозяин и Дон уже греют котелок для каши!", Vector2(250.0, 92.0), 2.3)


func _select_berry_base(berry_id: String) -> void:
	if _phase == "playing" and _active_mode == MODE_JAM:
		return
	_selected_berry_id = berry_id
	_apply_berry_visuals()
	_sync_all_ui()


func _get_selected_berry_def() -> Dictionary:
	for bdef: Dictionary in BERRY_BASES:
		if str(bdef["id"]) == _selected_berry_id:
			return bdef
	return BERRY_BASES[0]


func _apply_berry_visuals() -> void:
	var bdef: Dictionary = _get_selected_berry_def()
	if _stage != null:
		_stage.berry_id = str(bdef["id"])
		_stage.berry_color = bdef["color"]
		_stage.berry_highlight = bdef["highlight"]
		_stage.berry_deep = bdef["deep"]
		_stage.berry_icon_tex = _get_tex(str(bdef["icon"]))


func _start_active_mode() -> void:
	_phase = "playing"
	_served_current_batch = false
	_porridge_finish_delay = -1.0
	AudioSystem.play_ui_click()

	if _stage != null:
		_stage.phase = "playing"
		_stage.particles.clear()
		_stage.float_popups.clear()
		_stage.jam_foams.clear()
		_stage.solar_spots.clear()

	if _active_mode == MODE_JAM:
		_jam_elapsed = 0.0
		_jam_heat = 0.55
		_jam_gold_time = 0.0
		_jam_skims = 0
		_jam_spawn_timer = 0.22
		_jam_bubble_sfx_cd = 0.0
		if _stage != null:
			_stage.jam_heat = _jam_heat
			_stage.jam_elapsed = 0.0
			_stage.jam_skims = 0
			_stage.jam_stir_boost = 0.7
			_stage.show_bubble("Снимай сладкую пенку и держи янтарный жар!", Vector2(_stage.size.x * 0.52, 76.0), 2.1)
		AudioSystem.play_cauldron_bubble()

	elif _active_mode == MODE_SOLAR:
		_solar_toasted = 0
		_solar_perfect_toasts = 0
		_solar_scorches = 0
		_solar_spawn_timer = 0.15
		if _stage != null:
			_stage.solar_toasted = 0
			_stage.solar_scorches = 0
			_stage._init_solar_tray_slots()
			_stage.show_bubble("Лови золотые лучики, пока ягодки не подгорели!", Vector2(_stage.size.x * 0.50, 74.0), 2.2)
		AudioSystem.play_flute_note(659.25, 0.24, 0.15)

	else:
		_porridge_step = 0
		_porridge_score = 0
		_porridge_perfects = 0
		if _stage != null:
			_stage.porridge_step = 0
			_stage.porridge_ring_phase = 0.15
			_stage.porridge_pour_anim = 0.0
			_stage.porridge_cheer_bounce = 0.65
			_stage.show_bubble("Шаг 1: поймай золотое колечко для молочка!", Vector2(_stage.size.x * 0.50, 96.0), 2.2)
		AudioSystem.play_cauldron_bubble()

	_sync_all_ui()


# ==============================================================================
# MODE 1 GAMEPLAY: VARENICHEK'S COPPER JAM BASIN
# ==============================================================================

func _step_jam_gameplay(dt: float) -> void:
	_jam_elapsed += dt
	if _jam_bubble_sfx_cd > 0.0:
		_jam_bubble_sfx_cd = maxf(0.0, _jam_bubble_sfx_cd - dt)

	# Gentle natural heating up; extra unskimmed foam pushes heat up faster
	var foam_heat: float = float(_stage.jam_foams.size()) * 0.024 if _stage != null else 0.0
	_jam_heat = clampf(_jam_heat + (0.115 + foam_heat) * dt, 0.14, 0.98)

	if _jam_heat >= JAM_HEAT_MIN_GOLD and _jam_heat <= JAM_HEAT_MAX_GOLD:
		_jam_gold_time += dt

	# Spawn rising interactive foam bubbles regularly
	_jam_spawn_timer -= dt
	if _jam_spawn_timer <= 0.0 and _stage != null:
		if _stage.jam_foams.size() < 4:
			_spawn_jam_foam()
		_jam_spawn_timer = 0.68

	# Drift rising foam bubbles smoothly upward over the basin
	if _stage != null:
		for i: int in range(_stage.jam_foams.size() - 1, -1, -1):
			var fm: Dictionary = _stage.jam_foams[i]
			var age: float = float(fm["age"]) + dt
			var life: float = float(fm["life"])
			if age >= life:
				_stage.jam_foams.remove_at(i)
				if _stage.hovered_foam_idx == i:
					_stage.hovered_foam_idx = -1
			else:
				fm["age"] = age
				var pos: Vector2 = fm["pos"]
				pos.y -= float(fm["vy"]) * dt
				pos.x = float(fm["base_x"]) + sin(age * 3.1 + float(fm["phase"])) * 16.0
				fm["pos"] = pos
				var fade_in: float = minf(1.0, age * 4.5)
				var fade_out: float = clampf((life - age) * 2.5, 0.0, 1.0)
				fm["alpha"] = minf(fade_in, fade_out)

		_stage.jam_heat = _jam_heat
		_stage.jam_elapsed = _jam_elapsed
		_stage.jam_skims = _jam_skims

	_sync_live_progress_only()

	if _jam_elapsed >= JAM_DURATION_SEC:
		_finish_jam_cook()


func _spawn_jam_foam() -> void:
	if _stage == null:
		return
	var br: Rect2 = _stage.get_jam_basin_rect()
	var jam_cx: float = br.position.x + br.size.x * 0.492
	var jam_cy: float = br.position.y + br.size.y * 0.375
	var base_x: float = jam_cx + randf_range(-br.size.x * 0.25, br.size.x * 0.25)
	var start_y: float = jam_cy + randf_range(-8.0, 8.0)
	_stage.jam_foams.append({
		"pos": Vector2(base_x, start_y),
		"base_x": base_x,
		"vy": randf_range(34.0, 48.0),
		"r": randf_range(21.0, 26.0),
		"age": 0.0,
		"life": randf_range(3.0, 3.6),
		"phase": randf_range(0.0, TAU),
		"alpha": 0.1,
	})


func _on_stage_foam_clicked(idx: int) -> void:
	if _phase != "playing" or _active_mode != MODE_JAM or _stage == null:
		return
	if idx < 0 or idx >= _stage.jam_foams.size():
		return
	_skim_foam_at(idx)


func _on_stage_jam_pot_clicked() -> void:
	if _phase != "playing" or _active_mode != MODE_JAM:
		return
	_action_jam_skim_or_stir()


func _action_jam_skim_or_stir() -> void:
	if _stage == null:
		return
	if not _stage.jam_foams.is_empty():
		# Skim the highest / oldest foam bubble automatically!
		var best_idx: int = 0
		var highest_y: float = 99999.0
		for i: int in range(_stage.jam_foams.size()):
			var fy: float = float((_stage.jam_foams[i]["pos"] as Vector2).y)
			if fy < highest_y:
				highest_y = fy
				best_idx = i
		_skim_foam_at(best_idx)
	else:
		# Cozy stir when no bubble is floating yet; brings heat right into golden zone & spawns a bubble soon!
		_stage.jam_stir_boost = 1.0
		if _jam_heat > 0.58:
			_jam_heat = maxf(0.46, _jam_heat - 0.12)
		elif _jam_heat < 0.44:
			_jam_heat = minf(0.54, _jam_heat + 0.08)
		_stage.jam_heat = _jam_heat
		_jam_spawn_timer = minf(_jam_spawn_timer, 0.16)
		var bc: Vector2 = _stage.get_jam_basin_center()
		_stage.spawn_burst(Vector2(bc.x, bc.y - 22.0), _stage.berry_highlight, GOLD_BRIGHT, 6, 52.0)
		_stage.add_float_popup("Помешали!", Vector2(bc.x, bc.y - 46.0), Color("#FFE9A8"))
		if _jam_bubble_sfx_cd <= 0.0:
			AudioSystem.play_cauldron_bubble()
			_jam_bubble_sfx_cd = 0.22


func _skim_foam_at(idx: int) -> void:
	if _stage == null or idx < 0 or idx >= _stage.jam_foams.size():
		return
	var fm: Dictionary = _stage.jam_foams[idx]
	var fpos: Vector2 = fm["pos"]
	_stage.jam_foams.remove_at(idx)
	_stage.hovered_foam_idx = -1

	_jam_skims += 1
	_stage.jam_skims = _jam_skims
	_stage.jam_stir_boost = 1.15

	# Settle heat warmly into the golden «Янтарный жар» zone
	if _jam_heat > 0.56:
		_jam_heat = maxf(0.45, _jam_heat - 0.15)
	elif _jam_heat < 0.42:
		_jam_heat = minf(0.54, _jam_heat + 0.09)
	else:
		_jam_heat = clampf(_jam_heat - 0.05, 0.44, 0.68)
	_stage.jam_heat = _jam_heat

	_stage.spawn_burst(fpos, Color("#FFF7E4"), GOLD_BRIGHT, 11, 78.0)
	var pop_txt: String = "Пенка! ✦" if _jam_skims >= JAM_TARGET_SKIMS else ("Пенка! %d/%d" % [_jam_skims, JAM_TARGET_SKIMS])
	_stage.add_float_popup(pop_txt, fpos - Vector2(0.0, 10.0), Color("#FFF4B8"))
	AudioSystem.play_bubble_pop()

	if _jam_skims == JAM_TARGET_SKIMS:
		_stage.show_bubble("Отлично! Пенка снята — держи янтарный жар!", Vector2(_stage.size.x * 0.52, 74.0), 1.9)
		AudioSystem.play_flute_note(880.0, 0.24, 0.16)

	_sync_live_progress_only()


func _finish_jam_cook() -> void:
	var gold_ratio: float = _jam_gold_time / maxf(0.1, JAM_DURATION_SEC)
	var stars: int = 1
	if (_jam_skims >= JAM_TARGET_SKIMS and gold_ratio >= 0.55) or _jam_skims >= JAM_TARGET_SKIMS + 2:
		stars = 3
	elif _jam_skims >= 3 or gold_ratio >= 0.45:
		stars = 2

	var bdef: Dictionary = _get_selected_berry_def()
	var bname: String = str(bdef.get("name", "Клубника"))
	var full_title: String = "Янтарное варенье Вареничка (%s)" % bname
	_complete_dish(
		"amber_berry_jam",
		"copper_jam_kettle",
		full_title,
		stars,
		PATH_ICON_JAM,
		{"berry_id": _selected_berry_id, "berry_name": bname, "skims": _jam_skims}
	)


# ==============================================================================
# MODE 2 GAMEPLAY: OGONEK'S SOLAR DRYER
# ==============================================================================

func _step_solar_gameplay(dt: float) -> void:
	if _stage == null:
		return

	_solar_spawn_timer -= dt
	var max_spots: int = 2 if _solar_toasted >= 2 else 1
	if _solar_spawn_timer <= 0.0 and _stage.solar_spots.size() < max_spots:
		_spawn_solar_spot()
		_solar_spawn_timer = 0.85

	for i: int in range(_stage.solar_spots.size() - 1, -1, -1):
		var sp: Dictionary = _stage.solar_spots[i]
		var age: float = float(sp["age"]) + dt
		var dur: float = float(sp["dur"])
		if age >= dur:
			# Gently scorched — cozy cinnamon smoke puff, never fails!
			var sidx: int = int(sp["slot_idx"])
			var spos: Vector2 = sp["pos"]
			_stage.solar_spots.remove_at(i)
			if _stage.hovered_spot_idx == i:
				_stage.hovered_spot_idx = -1
			_solar_scorches += 1
			_stage.solar_scorches = _solar_scorches
			if sidx >= 0 and sidx < _stage.solar_tray_slots.size():
				_stage.solar_tray_slots[sidx]["scorched_flash"] = 1.0
			_stage.spawn_burst(spos, Color("#A8846A"), Color("#FF9458"), 7, 50.0)
			_stage.add_float_popup("Чуть подпеклось!", spos - Vector2(0.0, 12.0), Color("#FFB088"))
			_stage.show_bubble("Ой, чуть подрумянилось! Лови следующий лучик!", Vector2(_stage.size.x * 0.50, 74.0), 1.8)
			AudioSystem.play_boing()
			_solar_spawn_timer = minf(_solar_spawn_timer, 0.30)
		else:
			sp["age"] = age
			sp["pos"] = _stage.get_solar_slot_pos(int(sp["slot_idx"]))

	_sync_live_progress_only()


func _spawn_solar_spot() -> void:
	if _stage == null:
		return
	var occupied: Array[int] = []
	for sp: Dictionary in _stage.solar_spots:
		occupied.append(int(sp["slot_idx"]))

	var untasted: Array[int] = []
	var fallback: Array[int] = []
	for i: int in range(_stage.solar_tray_slots.size()):
		if occupied.has(i):
			continue
		fallback.append(i)
		if not bool(_stage.solar_tray_slots[i].get("toasted", false)):
			untasted.append(i)

	var pool: Array[int] = untasted if not untasted.is_empty() else fallback
	if pool.is_empty():
		return
	var chosen_idx: int = pool[randi() % pool.size()]
	_stage.solar_spots.append({
		"slot_idx": chosen_idx,
		"pos": _stage.get_solar_slot_pos(chosen_idx),
		"age": 0.0,
		"dur": SOLAR_SPOT_DURATION,
	})


func _on_stage_solar_spot_clicked(idx: int) -> void:
	if _phase != "playing" or _active_mode != MODE_SOLAR or _stage == null:
		return
	_catch_solar_spot(idx)


func _action_solar_catch_best() -> void:
	if _stage == null:
		return
	if _stage.solar_spots.is_empty():
		_spawn_solar_spot()
		return
	# Prefer a spot currently inside the golden honey-crunch window
	var best_idx: int = 0
	var best_score: float = -1.0
	for i: int in range(_stage.solar_spots.size()):
		var sp: Dictionary = _stage.solar_spots[i]
		var prog: float = float(sp["age"]) / maxf(0.01, float(sp["dur"]))
		var sc: float = 10.0 + prog if (prog >= SOLAR_GOLD_START and prog <= SOLAR_GOLD_END) else prog
		if sc > best_score:
			best_score = sc
			best_idx = i
	_catch_solar_spot(best_idx)


func _catch_solar_spot(idx: int) -> void:
	if _stage == null or idx < 0 or idx >= _stage.solar_spots.size():
		return
	var sp: Dictionary = _stage.solar_spots[idx]
	var sidx: int = int(sp["slot_idx"])
	var spos: Vector2 = sp["pos"]
	var prog: float = float(sp["age"]) / maxf(0.01, float(sp["dur"]))
	_stage.solar_spots.remove_at(idx)
	_stage.hovered_spot_idx = -1

	_solar_toasted += 1
	_stage.solar_toasted = _solar_toasted
	var in_gold: bool = prog >= SOLAR_GOLD_START and prog <= SOLAR_GOLD_END
	if in_gold:
		_solar_perfect_toasts += 1

	if sidx >= 0 and sidx < _stage.solar_tray_slots.size():
		_stage.solar_tray_slots[sidx]["toasted"] = true
		_stage.solar_tray_slots[sidx]["toast_glow"] = 1.0

	_stage.spawn_burst(spos, GOLD_BRIGHT, Color("#FFF7D4"), 12, 82.0)
	var pop_txt: String = "Медовый хруст! ✦" if in_gold else "Подсушено! · %d/%d" % [_solar_toasted, SOLAR_GOAL_TOASTS]
	_stage.add_float_popup(pop_txt, spos - Vector2(0.0, 12.0), Color("#FFF3A8") if in_gold else Color("#FFE3C4"))

	var notes: Array[float] = [523.25, 587.33, 659.25, 783.99, 880.0, 1046.50]
	var note_f: float = notes[clampi(_solar_toasted - 1, 0, notes.size() - 1)]
	AudioSystem.play_flute_note(note_f, 0.25, 0.18)

	if _solar_toasted >= SOLAR_GOAL_TOASTS:
		_finish_solar_cook()
	else:
		_solar_spawn_timer = minf(_solar_spawn_timer, 0.25)
		_sync_live_progress_only()


func _finish_solar_cook() -> void:
	var stars: int = 1
	if _solar_scorches == 0 and _solar_perfect_toasts >= 4:
		stars = 3
	elif _solar_scorches <= 2:
		stars = 2

	_complete_dish(
		"solar_dried_mix",
		"solar_dryer",
		"Солнечная сушка Огонька",
		stars,
		PATH_ICON_SOLAR_MIX,
		{"perfect_toasts": _solar_perfect_toasts, "scorches": _solar_scorches}
	)


# ==============================================================================
# MODE 3 GAMEPLAY: SWAMP MASTER & DON'S MORNING PORRIDGE
# ==============================================================================

func _step_porridge_gameplay(dt: float) -> void:
	if _stage == null:
		return
	if _porridge_finish_delay >= 0.0:
		_porridge_finish_delay -= dt
		if _porridge_finish_delay <= 0.0:
			_porridge_finish_delay = -1.0
			_finish_porridge_cook()
		return

	var spd: float = PORRIDGE_RING_SPEED + float(_porridge_step) * 0.35
	_stage.porridge_ring_phase = fmod(_stage.porridge_ring_phase + spd * dt, TAU)
	_sync_live_progress_only()


func _on_stage_porridge_beat_clicked() -> void:
	if _phase != "playing" or _active_mode != MODE_PORRIDGE:
		return
	_action_porridge_add_step()


func _action_porridge_add_step() -> void:
	if _stage == null or _porridge_step >= PORRIDGE_STEPS.size() or _porridge_finish_delay >= 0.0:
		return

	var st_def: Dictionary = PORRIDGE_STEPS[_porridge_step]
	var in_perf: bool = _stage.is_porridge_in_perfect_zone()
	var in_good: bool = _stage.is_porridge_in_good_zone()
	var rc: Vector2 = _stage.get_porridge_ring_center()

	if in_perf:
		_porridge_score += 2
		_porridge_perfects += 1
		_stage.add_float_popup("Идеально! ★", rc - Vector2(0.0, 26.0), Color("#FFF49E"))
		_stage.spawn_burst(rc, GOLD_BRIGHT, st_def["color"], 14, 90.0)
		AudioSystem.play_flute_note(float(st_def["note"]), 0.32, 0.22)
	elif in_good:
		_porridge_score += 1
		_stage.add_float_popup("Вкусно! ✦", rc - Vector2(0.0, 26.0), Color("#FFE4AC"))
		_stage.spawn_burst(rc, Color("#FFE2A0"), st_def["color"], 9, 68.0)
		AudioSystem.play_flute_note(float(st_def["note"]) * 0.94, 0.26, 0.16)
	else:
		_stage.add_float_popup("Тепло и уютно!", rc - Vector2(0.0, 26.0), Color("#F0D6B4"))
		_stage.spawn_burst(rc, Color("#EAD4B4"), st_def["color"], 6, 48.0)
		AudioSystem.play_cauldron_bubble()

	_stage.porridge_pour_anim = 1.0
	_stage.porridge_pour_color = st_def["color"]
	_stage.porridge_cheer_bounce = 1.0
	_stage.show_bubble(str(st_def["cheer"]), Vector2(_stage.size.x * 0.50, 96.0), 2.0)

	_porridge_step += 1
	_stage.porridge_step = _porridge_step
	_stage.porridge_ring_phase = 0.22

	_sync_all_ui()

	if _porridge_step >= PORRIDGE_STEPS.size():
		_porridge_finish_delay = 0.65


func _finish_porridge_cook() -> void:
	var stars: int = 1
	if _porridge_score >= 5 or _porridge_perfects >= 2:
		stars = 3
	elif _porridge_score >= 3:
		stars = 2

	_complete_dish(
		"morning_milk_porridge",
		"morning_porridge_pot",
		"Утренняя каша Хозяина и Дона",
		stars,
		PATH_ICON_PORRIDGE,
		{"perfects": _porridge_perfects, "score": _porridge_score}
	)


# ==============================================================================
# COMPLETION, FLUFFSYSTEM RECORDING & «НА СТОЛ В ГНЕЗДЕ!»
# ==============================================================================

func _complete_dish(item_id: String, station_id: String, dish_title: String, stars: int, icon_path: String, extra_meta: Dictionary) -> void:
	_phase = "done"
	_served_current_batch = false
	_session_cooked_counts[item_id] = int(_session_cooked_counts.get(item_id, 0)) + 1

	# Safe call to FluffSystem.record_culinary_dish (with cozy fallback if unavailable)
	var fs_result: Dictionary = {}
	if FluffSystem != null and FluffSystem.has_method("record_culinary_dish"):
		var ret: Variant = FluffSystem.call("record_culinary_dish", item_id, stars, station_id, extra_meta, false)
		if ret is Dictionary:
			fs_result = ret
	elif FluffSystem != null:
		if FluffSystem.has_method("add_item"):
			FluffSystem.add_item(item_id, 1, true)
		if FluffSystem.has_method("change_fluffiness"):
			FluffSystem.change_fluffiness(6 + stars * 3)
		if FluffSystem.has_method("add_crown_progress"):
			FluffSystem.add_crown_progress(1 + stars)

	var result: Dictionary = {
		"item_id": item_id,
		"dish_name": dish_title,
		"stars": stars,
		"station_id": station_id,
		"mode": _active_mode,
		"icon_path": icon_path,
		"meta": extra_meta,
		"fs_result": fs_result,
	}
	_last_result = result

	if _stage != null:
		_stage.phase = "done"
		_stage.done_anim = 0.0
		_stage.last_stars = stars
		_stage.last_dish_title = dish_title
		_stage.jam_foams.clear()
		_stage.solar_spots.clear()
		_stage.spawn_burst(Vector2(_stage.size.x * 0.50, _stage.size.y * 0.48), GOLD_BRIGHT, Color("#FFF8DF"), 20, 118.0)

	AudioSystem.play_celebrate_chord()
	_sync_all_ui()
	treat_cooked.emit(result)


func _on_primary_btn_pressed() -> void:
	if _phase == "idle" or _phase == "done":
		_start_active_mode()
		return
	if _active_mode == MODE_JAM:
		_action_jam_skim_or_stir()
	elif _active_mode == MODE_SOLAR:
		_action_solar_catch_best()
	else:
		_action_porridge_add_step()


func _on_serve_table_pressed() -> void:
	if _phase == "playing":
		return
	var item_id: String = _get_active_item_id()
	if _get_owned_dish_count(item_id) <= 0:
		_sync_all_ui()
		return

	var has_matching_last: bool = (not _last_result.is_empty() and str(_last_result.get("item_id", "")) == item_id)
	var dish_name: String = str(_last_result.get("dish_name", "")) if has_matching_last else _get_default_dish_title()
	var stars: int = int(_last_result.get("stars", maxi(1, _get_dish_best_stars(item_id)))) if has_matching_last else maxi(1, _get_dish_best_stars(item_id))
	var meta: Dictionary = (_last_result.get("meta", {}) as Dictionary) if has_matching_last else {}

	var placed_via_fs: bool = _try_place_on_nest_table_safely(item_id, dish_name, meta)
	if FluffSystem != null and FluffSystem.has_method("place_treat_on_nest_table") and not placed_via_fs:
		_sync_all_ui()
		return

	if _phase == "done":
		_served_current_batch = true
	AudioSystem.play_nest_guest_bell()
	if not placed_via_fs:
		var stars_str: String = "★".repeat(clampi(stars, 1, 3))
		if EventBus != null and EventBus.has_signal("toast_message"):
			EventBus.toast_message.emit("«%s» (%s) подано на стол в гнезде!" % [dish_name, stars_str])
	if _stage != null:
		_stage.show_bubble("Подано на стол в гнезде! Гости будут в восторге!", Vector2(_stage.size.x * 0.50, 74.0), 2.4)
		_stage.spawn_burst(Vector2(_stage.size.x * 0.50, _stage.size.y * 0.50), GOLD_BRIGHT, Color("#FFBCE0"), 14, 92.0)

	var emit_payload: Dictionary = _last_result if has_matching_last else {
		"item_id": item_id,
		"dish_name": dish_name,
		"stars": stars,
		"mode": _active_mode,
		"meta": meta,
	}
	serve_on_table_requested.emit(emit_payload)
	_sync_all_ui()


func _on_stock_winter_pantry_pressed() -> void:
	if _phase == "playing":
		return
	var dish_id: String = _get_active_item_id()
	var cat_id: String = _get_active_winter_pantry_cat_id()
	if _get_owned_dish_count(dish_id) <= 0:
		_sync_all_ui()
		return
	if FluffSystem == null or not FluffSystem.has_method("stock_winter_pantry_from_inventory"):
		return

	var ret: Variant = FluffSystem.call("stock_winter_pantry_from_inventory", cat_id, dish_id)
	if ret is Dictionary:
		var res: Dictionary = ret as Dictionary
		if bool(res.get("ok", false)):
			var new_stock: int = int(res.get("new_stock", 0))
			var goal: int = int(res.get("goal", 6))
			var shelf_info: Dictionary = _get_active_winter_pantry_shelf_info()
			var shelf_title: String = str(shelf_info.get("title", "Зимняя кладовая"))
			AudioSystem.play_pickup()
			if _stage != null:
				var sc := Vector2(_stage.size.x * 0.50, _stage.size.y * 0.48)
				_stage.spawn_burst(sc, GOLD_BRIGHT, Color("#B8F2A0"), 14, 96.0)
				_stage.add_float_popup("+1 в кладовую! ★", sc - Vector2(0.0, 22.0), Color("#FFF4A8"))
				_stage.show_bubble("Уложено на полку «%s» (%d / %d)! +4 пуг." % [shelf_title, new_stock, goal], Vector2(_stage.size.x * 0.50, 74.0), 2.5)
			_sync_all_ui()
			return
		var err_msg: String = str(res.get("msg", ""))
		if not err_msg.is_empty() and _stage != null:
			_stage.show_bubble(err_msg, Vector2(_stage.size.x * 0.50, 74.0), 2.0)
	_sync_all_ui()


func _try_place_on_nest_table_safely(item_id: String, dish_title: String, meta: Dictionary) -> bool:
	if FluffSystem == null:
		return false
	if FluffSystem.has_method("place_treat_on_nest_table"):
		var ok: Variant = FluffSystem.call("place_treat_on_nest_table", item_id, dish_title, meta)
		return bool(ok)
	return false


# ==============================================================================
# UI SYNCHRONIZATION & WINTER PANTRY HELPERS
# ==============================================================================

func _get_active_item_id() -> String:
	if _active_mode == MODE_JAM:
		return "amber_berry_jam"
	if _active_mode == MODE_SOLAR:
		return "solar_dried_mix"
	return "morning_milk_porridge"


func _get_default_dish_title() -> String:
	if _active_mode == MODE_JAM:
		return "Янтарное варенье Вареничка"
	if _active_mode == MODE_SOLAR:
		return "Солнечная сушка Огонька"
	return "Утренняя каша Хозяина и Дона"


func _get_active_winter_pantry_cat_id() -> String:
	if _active_mode == MODE_JAM:
		return "jam_jars"
	if _active_mode == MODE_SOLAR:
		return "dried_nuts"
	return "autumn_jelly"


func _get_active_winter_pantry_shelf_info() -> Dictionary:
	var cat_id: String = _get_active_winter_pantry_cat_id()
	var fallback_title: String = "Ягодное варенье"
	if _active_mode == MODE_SOLAR:
		fallback_title = "Сухофрукты и орешки"
	elif _active_mode == MODE_PORRIDGE:
		fallback_title = "Осеннее желе"

	var info: Dictionary = {
		"id": cat_id,
		"title": fallback_title,
		"stock": 0,
		"goal": 6,
		"readiness_pct": 0,
	}
	if FluffSystem != null and FluffSystem.has_method("get_winter_pantry_categories"):
		var cats_var: Variant = FluffSystem.call("get_winter_pantry_categories")
		if cats_var is Array:
			for c_var: Variant in (cats_var as Array):
				if c_var is Dictionary:
					var c: Dictionary = c_var as Dictionary
					if str(c.get("id", "")) == cat_id:
						info["title"] = str(c.get("title", fallback_title))
						info["stock"] = int(c.get("stock", 0))
						info["goal"] = maxi(1, int(c.get("goal", 6)))
						break
	if FluffSystem != null and FluffSystem.has_method("get_winter_pantry_summary"):
		var sum_var: Variant = FluffSystem.call("get_winter_pantry_summary")
		if sum_var is Dictionary:
			info["readiness_pct"] = int((sum_var as Dictionary).get("readiness_pct", 0))
	return info


func _get_dish_best_stars(item_id: String) -> int:
	if FluffSystem != null and FluffSystem.has_method("get_dish_best_stars"):
		return clampi(int(FluffSystem.call("get_dish_best_stars", item_id)), 0, 3)
	return 0


func _get_owned_dish_count(item_id: String) -> int:
	if FluffSystem != null and FluffSystem.has_method("get_item_count") and FluffSystem.has_method("record_culinary_dish"):
		return int(FluffSystem.get_item_count(item_id))
	return int(_session_cooked_counts.get(item_id, 0))


func _set_chef_portrait_layout(tex_path: String, full_bleed_bust: bool, pixel_crisp: bool) -> void:
	_chef_portrait_rect.texture = _get_tex(tex_path)
	_chef_portrait_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if pixel_crisp else CanvasItem.TEXTURE_FILTER_LINEAR
	if full_bleed_bust:
		_chef_portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_chef_portrait_rect.offset_left = 0.0
		_chef_portrait_rect.offset_top = 0.0
		_chef_portrait_rect.offset_right = 0.0
		_chef_portrait_rect.offset_bottom = 0.0
	else:
		# Generous centered framing for Ogonek so wings & head flame fill the warm medallion lushly
		_chef_portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_chef_portrait_rect.offset_left = -4.0
		_chef_portrait_rect.offset_top = -1.0
		_chef_portrait_rect.offset_right = 4.0
		_chef_portrait_rect.offset_bottom = 1.0


func _sync_all_ui() -> void:
	if not _ui_built:
		return

	# 1. Mode pill buttons
	for mid: String in MODE_ORDER:
		var btn: Button = _mode_btns.get(mid) as Button
		if btn != null:
			_style_button(btn, mid == _active_mode, 12, Vector2(0.0, 30.0))

	# 2. Chef portrait (lush full-bleed / generous framing!), title & lore-authentic tip
	if _active_mode == MODE_JAM:
		_set_chef_portrait_layout(PATH_PORTRAIT_VARENICHEK, true, false)
		_chef_title_lbl.text = "Медный таз Вареничка"
		if _phase == "idle":
			_chef_tip_lbl.text = "«Выбери ягоду и ставь медный таз! Снимай сладкую пенку, пока жар в янтарной зоне.»"
		elif _phase == "playing":
			_chef_tip_lbl.text = "«Кликай по облачкам пенки или жми [Пробел] — варенье станет густым, как янтарь!»"
		else:
			var st: int = int(_last_result.get("stars", 2))
			if st >= 3:
				_chef_tip_lbl.text = "«Какое сияние! Янтарное варенье на три звёздочки — хоть сразу в кладовую на зиму!»"
			elif st == 2:
				_chef_tip_lbl.text = "«Душистое, тягучее, с румяной пенкой! Попушки сбегутся на сладкий аромат.»"
			else:
				_chef_tip_lbl.text = "«Тёплое домашнее варенье готово! Сними ещё пару пенок в следующий раз — будет янтарь.»"

	elif _active_mode == MODE_SOLAR:
		_set_chef_portrait_layout(PATH_PORTRAIT_OGONEK, false, true)
		_chef_title_lbl.text = "Солнечная сушилка Огонька"
		if _phase == "idle":
			_chef_tip_lbl.text = "«Никаких сковородок! На тёплых речных камнях ягодки и грибы сохнут под солнцем.»"
		elif _phase == "playing":
			_chef_tip_lbl.text = "«Лови сияющий золотой лучик (или [Пробел]), пока плоды не перегрелись!»"
		else:
			var st2: int = int(_last_result.get("stars", 2))
			if st2 >= 3:
				_chef_tip_lbl.text = "«Хруст-хруст! Ни один кусочек не подгорел — чистый медовый хруст на всю зиму!»"
			elif st2 == 2:
				_chef_tip_lbl.text = "«Отличное лукошко сушки! Абрикосы, грибочки и орешки пахнут тёплым полднем.»"
			else:
				_chef_tip_lbl.text = "«Готово! Пара долек чуть подрумянилась, но с чаем в гнезде всё равно улетит за миг!»"

	else:
		_set_chef_portrait_layout(PATH_PORTRAIT_DON, true, false)
		_chef_title_lbl.text = "Утренняя каша Хозяина и Дона"
		if _phase == "idle":
			_chef_tip_lbl.text = "«Начинаем утро с горячей каши в чугунке! Всыпь три добавки в такт золотому колечку.»"
		elif _phase == "playing":
			var sidx: int = clampi(_porridge_step, 0, PORRIDGE_STEPS.size() - 1)
			_chef_tip_lbl.text = "«%s»" % str(PORRIDGE_STEPS[sidx]["tip"])
		else:
			var st3: int = int(_last_result.get("stars", 2))
			if st3 >= 3:
				_chef_tip_lbl.text = "«Хозяин кивает над кружкой! Воздушная каша с медком и морошкой — идеальное утро!»"
			elif st3 == 2:
				_chef_tip_lbl.text = "«Аромат на весь дом! И Дон, и Хозяин уже потянулись за деревянными ложками.»"
			else:
				_chef_tip_lbl.text = "«Горячая сытная каша поспела! Поймай золотое колечко ещё точнее — выйдет чудо!»"

	# 3. Mode-specific options block visibility
	_jam_options_box.visible = (_active_mode == MODE_JAM)
	_solar_options_box.visible = (_active_mode == MODE_SOLAR)
	_porridge_options_box.visible = (_active_mode == MODE_PORRIDGE)

	if _active_mode == MODE_JAM:
		for bdef: Dictionary in BERRY_BASES:
			var bid: String = str(bdef["id"])
			var bbtn: Button = _berry_btns.get(bid) as Button
			if bbtn != null:
				_style_button(bbtn, bid == _selected_berry_id, 11, Vector2(0.0, 26.0))
				bbtn.disabled = (_phase == "playing")

	elif _active_mode == MODE_PORRIDGE:
		for i: int in range(PORRIDGE_STEPS.size()):
			var sdef: Dictionary = PORRIDGE_STEPS[i]
			var badge: PanelContainer = _porridge_step_badges[i]
			var slbl: Label = _porridge_step_lbls[i]
			if i < _porridge_step:
				badge.add_theme_stylebox_override("panel", _make_inset_box(Color("#E5F4D8"), Color("#5A9B44"), 7, 2))
				slbl.text = "✓  %s" % str(sdef["short"])
				slbl.add_theme_color_override("font_color", Color("#22561B"))
			elif _phase == "playing" and i == _porridge_step:
				badge.add_theme_stylebox_override("panel", _make_inset_box(Color("#FFF2C2"), Color("#D99626"), 7, 2))
				slbl.text = "▶  %s" % str(sdef["short"])
				slbl.add_theme_color_override("font_color", INK_DARK)
			else:
				badge.add_theme_stylebox_override("panel", _make_inset_box(Color("#FAF1DC"), Color("#C99E58"), 7, 2))
				slbl.text = "○  %s" % str(sdef["short"])
				slbl.add_theme_color_override("font_color", INK_WARM)

	# 4. Compact «Урожай и Зимняя кладовая» Summary Card
	var active_item_id: String = _get_active_item_id()
	var owned_cnt: int = _get_owned_dish_count(active_item_id)
	var best_stars: int = _get_dish_best_stars(active_item_id)
	var shelf_info: Dictionary = _get_active_winter_pantry_shelf_info()
	var shelf_title: String = str(shelf_info.get("title", "Зимняя кладовая"))
	var shelf_stock: int = int(shelf_info.get("stock", 0))
	var shelf_goal: int = int(shelf_info.get("goal", 6))
	var ready_pct: int = int(shelf_info.get("readiness_pct", 0))

	_pantry_owned_lbl.text = "В корзинке: %d" % owned_cnt
	if best_stars > 0:
		var stars_vis: String = "★".repeat(best_stars) + "☆".repeat(3 - best_stars)
		_pantry_best_lbl.text = "Лучший сорт: %s" % stars_vis
		_pantry_best_lbl.add_theme_color_override("font_color", Color("#A4620A") if best_stars >= 3 else Color("#8B4D0E"))
	else:
		_pantry_best_lbl.text = "Лучший сорт: ещё нет"
		_pantry_best_lbl.add_theme_color_override("font_color", INK_MUTED)
	_pantry_reward_lbl.text = "До +7 пуг. · +14 пух"
	_pantry_shelf_lbl.text = "Полка «%s»: %d / %d" % [shelf_title, shelf_stock, shelf_goal]
	_pantry_ready_lbl.text = "Кладовая: %d%%" % ready_pct
	_pantry_ready_lbl.add_theme_color_override("font_color", Color("#25641E") if ready_pct >= 50 else Color("#8A4E10"))

	# 5. Primary action button + Bottom Row («На стол в гнезде!» + «В Зимнюю кладовую! (+1)»)
	if _phase == "idle":
		if _active_mode == MODE_JAM:
			_primary_btn.text = "Поставить медный таз!"
		elif _active_mode == MODE_SOLAR:
			_primary_btn.text = "Разложить на камнях!"
		else:
			_primary_btn.text = "Затопить очаг для каши!"
	elif _phase == "playing":
		if _active_mode == MODE_JAM:
			_primary_btn.text = "Снять пенку и помешать [Пробел]"
		elif _active_mode == MODE_SOLAR:
			_primary_btn.text = "Поймать лучик солнца [Пробел]"
		else:
			var step_i: int = clampi(_porridge_step, 0, PORRIDGE_STEPS.size() - 1)
			_primary_btn.text = str(PORRIDGE_STEPS[step_i]["action"])
	else:
		if _active_mode == MODE_JAM:
			_primary_btn.text = "Сварить ещё баночку!"
		elif _active_mode == MODE_SOLAR:
			_primary_btn.text = "Подсушить ещё лукошко!"
		else:
			_primary_btn.text = "Сварить новую порцию!"

	var can_serve: bool = (_phase != "playing" and owned_cnt > 0 and not (_phase == "done" and _served_current_batch))
	_serve_table_btn.disabled = not can_serve
	if _served_current_batch and _phase == "done":
		_serve_table_btn.text = "На столе! ✓"
		_style_button(_serve_table_btn, false, 11, Vector2(0.0, 32.0))
	else:
		_serve_table_btn.text = "На стол в гнезде!"
		_style_button(_serve_table_btn, can_serve and _phase == "done", 11, Vector2(0.0, 32.0))

	var can_stock_pantry: bool = (_phase != "playing" and owned_cnt >= 1 and FluffSystem != null and FluffSystem.has_method("stock_winter_pantry_from_inventory"))
	_winter_pantry_btn.disabled = not can_stock_pantry
	_winter_pantry_btn.text = "В Зимнюю кладовую! (+1)"
	_style_button(_winter_pantry_btn, can_stock_pantry, 11, Vector2(0.0, 32.0))

	_sync_live_progress_only()


func _update_star_goal_badges(labels: Array[String], reached_stars: int) -> void:
	for i: int in range(mini(3, _star_goal_pills.size())):
		var pill: PanelContainer = _star_goal_pills[i]
		var lbl: Label = _star_goal_lbls[i]
		if i < labels.size():
			lbl.text = labels[i]
		var lit: bool = reached_stars >= (i + 1)
		if lit:
			pill.add_theme_stylebox_override("panel", _make_inset_box(Color("#FFF1BC"), Color("#D99626"), 4, 1))
			lbl.add_theme_color_override("font_color", Color("#5C2D05"))
		else:
			pill.add_theme_stylebox_override("panel", _make_inset_box(Color("#F3E5C8"), Color("#C99E58"), 4, 1))
			lbl.add_theme_color_override("font_color", INK_MUTED)


func _sync_live_progress_only() -> void:
	if not _ui_built:
		return

	var jam_goals: Array[String] = ["★ Уютно", "★★ 3+ пенки", "★★★ 5+ и жар"]
	var solar_goals: Array[String] = ["★ Уютно", "★★ ≤2 подп.", "★★★ 4+ золот."]
	var porridge_goals: Array[String] = ["★ Уютно", "★★ Вкусно", "★★★ 2+ точно"]
	var active_goals: Array[String] = jam_goals if _active_mode == MODE_JAM else (solar_goals if _active_mode == MODE_SOLAR else porridge_goals)

	var fill_col: Color = Color("#EB9E2C")
	var deep_col: Color = Color("#B5551B")
	var hi_col: Color = Color("#FFF0A6")
	if _active_mode == MODE_JAM:
		var bdef: Dictionary = _get_selected_berry_def()
		fill_col = (bdef["color"] as Color).lerp(Color("#F2A832"), 0.35)
		deep_col = bdef["deep"] as Color
		hi_col = bdef["highlight"] as Color
	elif _active_mode == MODE_SOLAR:
		fill_col = Color("#F5B62C")
		deep_col = Color("#C26E16")
		hi_col = Color("#FFF4AE")
	else:
		fill_col = Color("#EAA832")
		deep_col = Color("#A86018")
		hi_col = Color("#FFF6C8")

	if _phase == "done":
		var stars: int = int(_last_result.get("stars", 1))
		var stars_str: String = "★".repeat(clampi(stars, 1, 3)) + "☆".repeat(clampi(3 - stars, 0, 2))
		var fs_r: Dictionary = _last_result.get("fs_result", {})
		var q_label: String = str(fs_r.get("quality_label", ""))
		var btns_gain: int = int(fs_r.get("buttons", 0))
		var fluff_gain: int = int(fs_r.get("fluff", 0))
		if not q_label.is_empty():
			_status_title_lbl.text = q_label
			_status_counter_lbl.text = ("+%d пуг. · +%d пух" % [btns_gain, fluff_gain]) if btns_gain > 0 else ""
		else:
			_status_title_lbl.text = "Угощение готово!"
			_status_counter_lbl.text = stars_str
		_progress_meter.set_meter_state(100.0, fill_col, deep_col, hi_col, false, stars >= 3)
		_update_star_goal_badges(active_goals, stars)
		if _served_current_batch:
			_status_detail_lbl.text = "Подано на столик в гнезде — можно сварить ещё или убрать в кладовую!"
		else:
			_status_detail_lbl.text = "Убери в Зимнюю кладовую (+4 пуг.) или подай на столик в гнезде!"
		return

	if _active_mode == MODE_JAM:
		if _phase == "idle":
			var bname: String = str(_get_selected_berry_def().get("name", "Клубника"))
			_status_title_lbl.text = "Основа: %s" % bname
			_status_counter_lbl.text = "Цель: %d+ пенок" % JAM_TARGET_SKIMS
			_progress_meter.set_meter_state(0.0, fill_col, deep_col, hi_col, false, false)
			_update_star_goal_badges(active_goals, 0)
			_status_detail_lbl.text = "Ягоды берутся из кладовой свободно — начинай в любой момент!"
		else:
			var pct: float = clampf((_jam_elapsed / JAM_DURATION_SEC) * 100.0, 0.0, 100.0)
			var in_gold: bool = _jam_heat >= JAM_HEAT_MIN_GOLD and _jam_heat <= JAM_HEAT_MAX_GOLD
			var gold_ratio: float = _jam_gold_time / maxf(0.1, _jam_elapsed)
			var live_st: int = 1
			if (_jam_skims >= JAM_TARGET_SKIMS and gold_ratio >= 0.55) or _jam_skims >= JAM_TARGET_SKIMS + 2:
				live_st = 3
			elif _jam_skims >= 3 or gold_ratio >= 0.45:
				live_st = 2
			_status_title_lbl.text = "Янтарный жар ✦" if in_gold else ("Слишком жарко!" if _jam_heat > JAM_HEAT_MAX_GOLD else "Прогревается...")
			_status_counter_lbl.text = "Пенка: %d / %d" % [_jam_skims, JAM_TARGET_SKIMS]
			_progress_meter.set_meter_state(pct, fill_col, deep_col, hi_col, true, in_gold)
			_update_star_goal_badges(active_goals, live_st)
			_status_detail_lbl.text = "Кликай по облачкам пенки над тазом или жми [Пробел]!"

	elif _active_mode == MODE_SOLAR:
		if _phase == "idle":
			_status_title_lbl.text = "Полянка с тёплыми камнями"
			_status_counter_lbl.text = "Цель: %d лучиков" % SOLAR_GOAL_TOASTS
			_progress_meter.set_meter_state(0.0, fill_col, deep_col, hi_col, false, false)
			_update_star_goal_badges(active_goals, 0)
			_status_detail_lbl.text = "Абрикосы, земляника, грибочки и орешки уже на подносе."
		else:
			var pct_s: float = clampf((float(_solar_toasted) / float(SOLAR_GOAL_TOASTS)) * 100.0, 0.0, 100.0)
			var live_st2: int = 1
			if _solar_scorches == 0 and _solar_perfect_toasts >= 4:
				live_st2 = 3
			elif _solar_scorches <= 2 and _solar_toasted >= 2:
				live_st2 = 2
			_status_title_lbl.text = "Медовый хруст"
			_status_counter_lbl.text = "Лучики: %d / %d" % [_solar_toasted, SOLAR_GOAL_TOASTS]
			_progress_meter.set_meter_state(pct_s, fill_col, deep_col, hi_col, true, _solar_scorches == 0 and _solar_perfect_toasts >= 2)
			_update_star_goal_badges(active_goals, live_st2)
			_status_detail_lbl.text = "Лови золотые лучики на подносе, не давай им перегреться!"

	else:
		if _phase == "idle":
			_status_title_lbl.text = "Очаг и чугунок согреты"
			_status_counter_lbl.text = "3 добавки"
			_progress_meter.set_meter_state(0.0, fill_col, deep_col, hi_col, false, false)
			_update_star_goal_badges(active_goals, 0)
			_status_detail_lbl.text = "Парное молочко, медок и морошка из кладовой уже под рукой."
		else:
			var pct_p: float = clampf((float(_porridge_step) / float(PORRIDGE_STEPS.size())) * 100.0, 0.0, 100.0)
			var live_st3: int = 1
			if _porridge_score >= 5 or _porridge_perfects >= 2:
				live_st3 = 3
			elif _porridge_score >= 3:
				live_st3 = 2
			_status_title_lbl.text = "Утренний ритм пара"
			_status_counter_lbl.text = "Шаг: %d / 3" % mini(_porridge_step + 1, 3)
			_progress_meter.set_meter_state(pct_p, fill_col, deep_col, hi_col, true, _porridge_perfects >= 1)
			_update_star_goal_badges(active_goals, live_st3)
			_status_detail_lbl.text = "Нажми на чугунок или [Пробел], когда колечко станет золотым!"
