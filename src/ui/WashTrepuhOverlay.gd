class_name WashTrepuhOverlay
extends Control

## «Отмой трепуха! · Банный уход Попухово»
## Tactile 16-bit 5-stage care arcade minigame:
##   1. Поймай корзинкой! (Catch)
##   2. Намыль пушистой пеной! (Soap Lather)
##   3. Вычеши перламутровым гребнем! (Comb Fluff)
##   4. Просуши в тёплой сушилке! (Fluff-Dry)
##   5. Угости ягодным пирогом! (Pie Reward & Finale)

const PANEL_SIZE := Vector2(980.0, 600.0)
const STAGE_SIZE := Vector2(880.0, 340.0)

const TUB_CENTER := Vector2(440.0, 212.0)
const DRYER_POS := Vector2(664.0, 212.0)
const DRYER_HOOD_MOUTH := Vector2(664.0, 122.0)
const PIE_STAGE_TREPUH_POS := Vector2(396.0, 232.0)
const PIE_SERVE_POS := Vector2(546.0, 250.0)
const CATCH_Y := 258.0
const CATCH_MIN_X := 140.0
const CATCH_MAX_X := 740.0
const SWEET_TEMP_MIN := 38.0
const SWEET_TEMP_MAX := 72.0

# 16-Bit Pixel Textures (loaded safely even before Godot creates .import sidecars)
const PATH_BG := "res://assets/original/ui/minigame_wash_trepuh_bg.png"
const PATH_TREPUH_MUDDY := "res://assets/original/ui/wash_trepuh_muddy.png"
const PATH_TREPUH_SOAPY := "res://assets/original/ui/wash_trepuh_soapy.png"
const PATH_TREPUH_CLEAN := "res://assets/original/ui/wash_trepuh_clean.png"
const PATH_TOOL_BASKET := "res://assets/original/ui/wash_tool_basket.png"
const PATH_TOOL_SOAP := "res://assets/original/ui/wash_tool_soap.png"
const PATH_TOOL_COMB := "res://assets/original/ui/wash_tool_comb.png"
const PATH_TOOL_DRYER := "res://assets/original/ui/wash_tool_dryer.png"
const PATH_TOOL_PIE := "res://assets/original/ui/wash_tool_pie.png"

const TEX_RAINBOW_BTN: Texture2D = preload("res://assets/original/icons/icon_rainbow_button.png")
const TEX_STAR_TROPHY: Texture2D = preload("res://assets/original/icons/icon_star_trophy.png")

const STEP_META: Array[Dictionary] = [
	{"idx": 1, "short": "1. Корзинка", "title": "Поймай корзинкой!", "tool": "basket"},
	{"idx": 2, "short": "2. Пенка", "title": "Намыль пушистой пеной!", "tool": "soap"},
	{"idx": 3, "short": "3. Гребень", "title": "Вычеши перламутровым гребнем!", "tool": "comb"},
	{"idx": 4, "short": "4. Сушилка", "title": "Просуши в тёплой сушилке!", "tool": "dryer"},
	{"idx": 5, "short": "5. Пирог", "title": "Угости ягодным пирогом!", "tool": "pie"},
]

const CATCH_TAUNTS: Array[String] = [
	"Фыр! Не пойду в таз!",
	"Я сам отмоюсь!",
	"Хи-хи, вода мокрая!",
	"Только не мыло! Фыр-фыр!",
]

const SOAP_QUOTES: Array[String] = [
	"Ой, щекотно! Пузырьки на носике!",
	"М-м, пахнет лесной ягодкой!",
	"Бульк! Тёплая водичка!",
	"Хватит пены, я стал облачком!",
]

const COMB_QUOTES: Array[String] = [
	"Мрр... пушисто!",
	"Ещё за ушком, пожалуйста!",
	"Узелок распутался! Ура!",
	"Шёрстка становится мягкой-мягкой!",
]

const DRY_QUOTES_SWEET: Array[String] = [
	"Ооо, как тепло и пушисто!",
	"Пух-пух-пух! Становлюсь облачком!",
	"Мррр, золотой ветерок!",
]


# ==============================================================================
# SHARED 16-BIT ART, SAFE TEXTURE CACHE & WALNUT-GOLD PLAQUE HELPERS
# ==============================================================================

class WashTrepuhArt extends RefCounted:
	static var _cache: Dictionary = {}

	static func load_texture_safe(path: String, fallback_tex: Texture2D = null) -> Texture2D:
		if not path.is_empty():
			if _cache.has(path):
				var cached_val: Variant = _cache.get(path, null)
				if cached_val is Texture2D:
					return cached_val as Texture2D
			if ResourceLoader.exists(path):
				var loaded: Resource = ResourceLoader.load(path)
				if loaded is Texture2D:
					_cache[path] = loaded
					return loaded as Texture2D
			var abs_path: String = ProjectSettings.globalize_path(path)
			if FileAccess.file_exists(abs_path):
				var img: Image = Image.load_from_file(abs_path)
				if img != null and not img.is_empty():
					var tex: ImageTexture = ImageTexture.create_from_image(img)
					_cache[path] = tex
					return tex
		return fallback_tex

	static func get_bg_tex() -> Texture2D:
		return load_texture_safe(PATH_BG)

	static func get_muddy_tex() -> Texture2D:
		return load_texture_safe(PATH_TREPUH_MUDDY)

	static func get_soapy_tex() -> Texture2D:
		return load_texture_safe(PATH_TREPUH_SOAPY)

	static func get_clean_tex() -> Texture2D:
		return load_texture_safe(PATH_TREPUH_CLEAN)

	static func get_tool_tex(tool_key: String) -> Texture2D:
		match tool_key:
			"basket":
				return load_texture_safe(PATH_TOOL_BASKET)
			"soap":
				return load_texture_safe(PATH_TOOL_SOAP)
			"comb":
				return load_texture_safe(PATH_TOOL_COMB)
			"dryer":
				return load_texture_safe(PATH_TOOL_DRYER)
			"pie":
				return load_texture_safe(PATH_TOOL_PIE)
		return load_texture_safe(PATH_TOOL_SOAP)

	static func draw_walnut_plaque(
		ci: CanvasItem,
		rect: Rect2,
		fill_col: Color = Color(0.245, 0.135, 0.068, 0.92),
		gold_col: Color = Color(0.865, 0.680, 0.285, 0.96),
		alpha_mul: float = 1.0
	) -> void:
		if ci == null or rect.size.x < 8.0 or rect.size.y < 8.0:
			return
		var a: float = clampf(alpha_mul, 0.0, 1.0)
		if a <= 0.01:
			return
		var x: float = floorf(rect.position.x)
		var y: float = floorf(rect.position.y)
		var rw: float = floorf(rect.size.x)
		var rh: float = floorf(rect.size.y)
		var r := Rect2(x, y, rw, rh)
		ci.draw_rect(Rect2(x, y + 2.0, rw, rh), Color(0.08, 0.04, 0.02, 0.36 * a))
		ci.draw_rect(r, Color(fill_col.r, fill_col.g, fill_col.b, fill_col.a * a))
		ci.draw_rect(Rect2(x + 3.0, y + 3.0, maxf(1.0, rw - 6.0), 2.0), Color(1.0, 0.93, 0.72, 0.18 * a))
		ci.draw_rect(Rect2(x + 3.0, y + rh - 5.0, maxf(1.0, rw - 6.0), 2.0), Color(0.09, 0.04, 0.02, 0.24 * a))
		ci.draw_rect(r, Color(0.231, 0.118, 0.052, 0.98 * a), false, 2.0)
		ci.draw_rect(Rect2(x + 2.0, y + 2.0, maxf(2.0, rw - 4.0), maxf(2.0, rh - 4.0)), Color(gold_col.r, gold_col.g, gold_col.b, gold_col.a * a), false, 1.5)
		var stud_col := Color(minf(1.0, gold_col.r + 0.14), minf(1.0, gold_col.g + 0.14), minf(1.0, gold_col.b + 0.12), 0.98 * a)
		var stud_sh := Color(0.18, 0.09, 0.03, 0.72 * a)
		for cp: Vector2 in [
			Vector2(x + 4.0, y + 4.0),
			Vector2(x + rw - 6.0, y + 4.0),
			Vector2(x + 4.0, y + rh - 6.0),
			Vector2(x + rw - 6.0, y + rh - 6.0),
		]:
			ci.draw_rect(Rect2(cp.x + 1.0, cp.y + 1.0, 2.0, 2.0), stud_sh)
			ci.draw_rect(Rect2(cp.x, cp.y, 2.0, 2.0), stud_col)

	static func draw_inner_bezel(ci: CanvasItem, w: float, h: float) -> void:
		if ci == null or w < 12.0 or h < 12.0:
			return
		ci.draw_rect(Rect2(1.5, 1.5, w - 3.0, h - 3.0), Color("#3b2010", 0.94), false, 3.0)
		ci.draw_rect(Rect2(4.0, 4.0, w - 8.0, h - 8.0), Color("#c8973a", 0.58), false, 1.0)
		var stud_col := Color("#e2b75a", 0.88)
		for cp: Vector2 in [
			Vector2(4.0, 4.0),
			Vector2(w - 7.0, 4.0),
			Vector2(4.0, h - 7.0),
			Vector2(w - 7.0, h - 7.0),
		]:
			ci.draw_rect(Rect2(cp.x, cp.y, 3.0, 3.0), stud_col)


# ==============================================================================
# CRISP LINEAR CYRILLIC TEXT & GAUGE OVERLAY FOR THE PIXEL STAGE
# ==============================================================================

class WashTrepuhStageTextLayer extends Control:
	var owner_stage: Control

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		set_anchors_preset(Control.PRESET_FULL_RECT)

	func _draw_pill(rect: Rect2, fill_col: Color, border_col: Color, txt: String, font: Font, fsz: int, text_col: Color) -> void:
		WashTrepuhArt.draw_walnut_plaque(self, rect, fill_col, border_col, 1.0)
		var base_y: float = rect.position.y + rect.size.y * 0.5 + float(fsz) * 0.34
		draw_string(font, Vector2(rect.position.x + 7.0, base_y + 1.0), txt, HORIZONTAL_ALIGNMENT_CENTER, maxf(10.0, rect.size.x - 14.0), fsz, Color(0.05, 0.02, 0.03, 0.82))
		draw_string(font, Vector2(rect.position.x + 6.0, base_y), txt, HORIZONTAL_ALIGNMENT_CENTER, maxf(10.0, rect.size.x - 14.0), fsz, text_col)

	func _draw() -> void:
		if owner_stage == null:
			return
		var st := owner_stage as WashTrepuhStageCanvas
		if st == null:
			return
		var w: float = size.x
		var h: float = size.y
		if w <= 16.0 or h <= 16.0:
			return
		var bold_font: Font = PopuhovoTheme.get_bold_font()
		var body_font: Font = PopuhovoTheme.get_body_font()
		if bold_font == null:
			return

		var plaque_bg := Color(0.245, 0.135, 0.068, 0.92)
		var gold_trim := Color("#e0b248")

		# Active gameplay top HUD pills
		if st.stage_idx >= 1 and st.phase != "finished":
			var left_rect := Rect2(12.0, 10.0, 214.0, 32.0)
			var left_txt: String = "Счёт: %d · Этап %d/5" % [st.score, mini(st.stage_idx, 5)]
			_draw_pill(left_rect, plaque_bg, gold_trim, left_txt, bold_font, 14, Color(1.0, 0.95, 0.78, 1.0))

			var mid_rect := Rect2((w - 300.0) * 0.5, 10.0, 300.0, 32.0)
			var step_title: String = st.get_current_step_title()
			_draw_pill(mid_rect, plaque_bg, Color("#efc258"), step_title, bold_font, 14, Color(1.0, 0.95, 0.74, 1.0))

			var right_rect := Rect2(w - 224.0, 10.0, 212.0, 32.0)
			var right_txt: String = st.get_stage_objective_text()
			var right_col: Color = Color("#c9f5be") if st.stage_progress >= 0.99 else Color("#ffe8a6")
			_draw_pill(right_rect, plaque_bg, gold_trim, right_txt, bold_font, 14, right_col)

		# Stage 4: Cozy Warm-Breeze Temperature Gauge (0..100) + Golden Sweet-Spot (38..72)
		if st.stage_idx == 4 and st.phase == "playing":
			_draw_dryer_gauge(st, bold_font, body_font)

		# Stage 5: Inviting Berry Pie Click Prompt Pill (before served)
		if st.stage_idx == 5 and st.phase == "playing" and not st.pie_served:
			var pulse: float = 0.5 + 0.5 * sin(st.clock * 5.2)
			var pw: float = 250.0
			var ph: float = 30.0
			var prect := Rect2(PIE_SERVE_POS.x - pw * 0.5, PIE_SERVE_POS.y - 78.0 - pulse * 4.0, pw, ph)
			_draw_pill(prect, Color(0.245, 0.135, 0.068, 0.94), Color("#f6cc5c"), "Угости пирогом! [Клик / Space]", bold_font, 13, Color("#fff4c4"))

		# Trepuh Speech Bubble (crisp parchment-gold plaque)
		if st.bubble_timer > 0.0 and not st.bubble_text.is_empty():
			var b_alpha: float = clampf(minf(st.bubble_timer * 2.5, 1.0), 0.0, 1.0)
			var bw: float = clampf(float(st.bubble_text.length()) * 7.6 + 28.0, 152.0, 344.0)
			var bh: float = 30.0
			var bx: float = clampf(st.trepuh_pos.x - bw * 0.5, 14.0, w - bw - 14.0)
			var by: float = clampf(st.trepuh_pos.y - 98.0 - (1.0 - b_alpha) * 8.0, 48.0, h - bh - 44.0)
			var brect := Rect2(bx, by, bw, bh)
			WashTrepuhArt.draw_walnut_plaque(
				self,
				brect,
				Color(0.99, 0.95, 0.85, 0.96),
				Color("#b87c2e"),
				b_alpha
			)
			var b_font: Font = body_font if body_font != null else bold_font
			draw_string(b_font, Vector2(brect.position.x + 8.0, brect.position.y + 20.0), st.bubble_text, HORIZONTAL_ALIGNMENT_CENTER, bw - 16.0, 13, Color(0.16, 0.08, 0.03, b_alpha))

		# Floating score / feedback popups
		for pp: Dictionary in st.popups:
			var age: float = float(pp.get("age", 0.0))
			var max_age: float = maxf(0.01, float(pp.get("max_age", 1.0)))
			var t: float = clampf(age / max_age, 0.0, 1.0)
			var px: float = float(pp.get("x", 0.0))
			var py: float = float(pp.get("y", 0.0)) - t * 34.0
			var txt: String = str(pp.get("text", ""))
			var col: Color = pp.get("color", Color.WHITE) as Color
			var fsz: int = int(pp.get("size", 15))
			var alpha: float = 1.0 - pow(t, 1.7)
			draw_string(bold_font, Vector2(px - 129.0, py + 1.0), txt, HORIZONTAL_ALIGNMENT_CENTER, 260.0, fsz, Color(0.08, 0.04, 0.03, 0.88 * alpha))
			draw_string(bold_font, Vector2(px - 130.0, py), txt, HORIZONTAL_ALIGNMENT_CENTER, 260.0, fsz, Color(col.r, col.g, col.b, alpha))

		# Stage 0 — Ready / Intro Dark-Walnut Plaque inside the stage
		if st.phase == "ready":
			var rw: float = 592.0
			var rh: float = 150.0
			var rrect := Rect2((w - rw) * 0.5, 22.0, rw, rh)
			WashTrepuhArt.draw_walnut_plaque(self, rrect, Color(0.20, 0.11, 0.055, 0.94), Color("#e5b84c"), 1.0)
			var fbody: Font = body_font if body_font != null else bold_font
			draw_string(bold_font, Vector2(rrect.position.x + 16.0, rrect.position.y + 30.0), "★ Банный ритуал Попухово: Отмой трепуха! ★", HORIZONTAL_ALIGNMENT_CENTER, rw - 32.0, 17, Color("#ffe88a"))
			draw_string(fbody, Vector2(rrect.position.x + 16.0, rrect.position.y + 56.0), "Озорной трепух испачкался в репейниках и не хочет в таз! Проведи его через 5 шагов заботы:", HORIZONTAL_ALIGNMENT_CENTER, rw - 32.0, 13, Color("#fff5df"))
			draw_string(bold_font, Vector2(rrect.position.x + 16.0, rrect.position.y + 80.0), "1. Поймай корзинкой  →  2. Намыль пенкой  →  3. Вычеши гребнем  →  4. Просуши  →  5. Угости пирогом!", HORIZONTAL_ALIGNMENT_CENTER, rw - 32.0, 12, Color("#f7d682"))
			draw_string(fbody, Vector2(rrect.position.x + 16.0, rrect.position.y + 102.0), "Управление: мышь (двигай, три, зажимай) или клавиатура [A/D] + [Space]", HORIZONTAL_ALIGNMENT_CENTER, rw - 32.0, 12, Color("#d9ccb2"))

			# Interactive clickable golden plaque button inside intro card
			var btn_r: Rect2 = st.get_intro_start_button_rect()
			var hovered: bool = btn_r.has_point(st.cursor_pos)
			var btn_fill: Color = Color(0.95, 0.78, 0.34, 0.98) if hovered else Color(0.84, 0.64, 0.25, 0.96)
			WashTrepuhArt.draw_walnut_plaque(self, btn_r, btn_fill, Color("#fff2b2"), 1.0)
			draw_string(bold_font, Vector2(btn_r.position.x + 6.0, btn_r.position.y + 22.0), "▶ Начать!  [Space / Клик]", HORIZONTAL_ALIGNMENT_CENTER, btn_r.size.x - 12.0, 15, Color("#2b1406"))

	func _draw_dryer_gauge(st: WashTrepuhStageCanvas, bold_font: Font, body_font: Font) -> void:
		var panel_r := Rect2(44.0, 62.0, 444.0, 114.0)
		var in_sweet: bool = st.dryer_temp >= SWEET_TEMP_MIN and st.dryer_temp <= SWEET_TEMP_MAX
		var border_col: Color = Color("#ffe26e") if in_sweet else (Color("#ff7c58") if st.dryer_temp > SWEET_TEMP_MAX else Color("#8fd8f5"))
		WashTrepuhArt.draw_walnut_plaque(self, panel_r, Color(0.21, 0.115, 0.06, 0.93), border_col, 1.0)

		var px: float = panel_r.position.x + 16.0
		var py: float = panel_r.position.y
		var inner_w: float = panel_r.size.x - 32.0

		var status_txt: String = "★ Золотое тепло! Шёрстка пушится!" if in_sweet else ("Горячо! Отпусти кнопку!" if st.dryer_temp > SWEET_TEMP_MAX else "Прохладно! Зажми [Клик / Space]!")
		var status_col: Color = Color("#ffe87a") if in_sweet else (Color("#ffa98a") if st.dryer_temp > SWEET_TEMP_MAX else Color("#a6e4ff"))
		draw_string(bold_font, Vector2(px, py + 24.0), status_txt, HORIZONTAL_ALIGNMENT_LEFT, inner_w - 72.0, 14, status_col)
		draw_string(bold_font, Vector2(px + inner_w - 72.0, py + 24.0), "%d°" % int(round(st.dryer_temp)), HORIZONTAL_ALIGNMENT_RIGHT, 72.0, 15, Color("#fff5d8"))

		# Temperature track (0..100) with cool / golden sweet-spot (38..72) / hot zones
		var track := Rect2(px, py + 34.0, inner_w, 22.0)
		draw_rect(track, Color(0.10, 0.06, 0.04, 0.95))
		var cool_w: float = inner_w * (SWEET_TEMP_MIN / 100.0)
		var sweet_x: float = track.position.x + cool_w
		var sweet_w: float = inner_w * ((SWEET_TEMP_MAX - SWEET_TEMP_MIN) / 100.0)
		var hot_x: float = sweet_x + sweet_w
		var hot_w: float = track.position.x + inner_w - hot_x
		draw_rect(Rect2(track.position.x + 2.0, track.position.y + 2.0, maxf(1.0, cool_w - 2.0), track.size.y - 4.0), Color("#386c8c", 0.85))
		draw_rect(Rect2(sweet_x, track.position.y + 2.0, sweet_w, track.size.y - 4.0), Color("#f2bd46", 0.95 if in_sweet else 0.78))
		draw_rect(Rect2(sweet_x, track.position.y + 2.0, sweet_w, 5.0), Color("#fff2a8", 0.65))
		draw_rect(Rect2(hot_x, track.position.y + 2.0, maxf(1.0, hot_w - 2.0), track.size.y - 4.0), Color("#b84434", 0.85))
		draw_rect(track, Color("#e2b75a", 0.9), false, 1.5)
		draw_line(Vector2(sweet_x, track.position.y - 2.0), Vector2(sweet_x, track.position.y + track.size.y + 2.0), Color("#fff5c0"), 2.0)
		draw_line(Vector2(hot_x, track.position.y - 2.0), Vector2(hot_x, track.position.y + track.size.y + 2.0), Color("#fff5c0"), 2.0)

		# Live brass needle
		var nx: float = track.position.x + inner_w * clampf(st.dryer_temp / 100.0, 0.0, 1.0)
		draw_rect(Rect2(nx - 4.0, track.position.y - 5.0, 8.0, track.size.y + 10.0), Color("#2b1408"))
		draw_rect(Rect2(nx - 2.5, track.position.y - 3.5, 5.0, track.size.y + 7.0), Color("#fff4c4") if in_sweet else Color("#f2c468"))

		# Fluff-dry progress bar inside gauge card
		var fbody: Font = body_font if body_font != null else bold_font
		var pct: int = clampi(int(round(st.stage_progress * 100.0)), 0, 100)
		draw_string(fbody, Vector2(px, py + 76.0), "Сушка и пушёность шёрстки:", HORIZONTAL_ALIGNMENT_LEFT, 260.0, 12, Color("#f2e4c4"))
		draw_string(bold_font, Vector2(px + inner_w - 80.0, py + 76.0), "%d%%" % pct, HORIZONTAL_ALIGNMENT_RIGHT, 80.0, 13, Color("#ffe88a"))
		var pbar := Rect2(px, py + 84.0, inner_w, 14.0)
		draw_rect(pbar, Color(0.08, 0.05, 0.04, 0.92))
		var pfill: float = (inner_w - 4.0) * clampf(st.stage_progress, 0.0, 1.0)
		if pfill > 1.0:
			draw_rect(Rect2(pbar.position.x + 2.0, pbar.position.y + 2.0, pfill, pbar.size.y - 4.0), Color("#f6c24a"))
			draw_rect(Rect2(pbar.position.x + 2.0, pbar.position.y + 2.0, pfill, 4.0), Color("#fff4b2", 0.72))
		draw_rect(pbar, Color("#c8973a", 0.82), false, 1.0)


# ==============================================================================
# 16-BIT PIXEL STAGE CANVAS (5 INTERACTIVE TACTILE CARE STAGES)
# ==============================================================================

class WashTrepuhStageCanvas extends Control:
	signal run_started()
	signal stage_changed(new_stage: int)
	signal run_finished(final_score: int, rating_title: String, elapsed_sec: float, care_accuracy: int)
	signal hud_dirty()

	var phase: String = "ready"  # "ready" | "playing" | "transition" | "celebrating" | "finished"
	var stage_idx: int = 0       # 0=ready, 1..5 active stages
	var clock: float = 0.0
	var run_elapsed: float = 0.0
	var score: int = 0
	var stage_progress: float = 0.0
	var transition_timer: float = 0.0
	var next_stage_pending: int = 0
	var celebrate_timer: float = 0.0

	# Care accuracy tracking
	var catch_misses: int = 0
	var overheat_sec: float = 0.0

	# Trepuh visual rig
	var trepuh_pos := Vector2(440.0, CATCH_Y)
	var trepuh_facing: float = 1.0
	var trepuh_scale := Vector2.ONE
	var trepuh_rot: float = 0.0
	var trepuh_wiggle: float = 0.0
	var trepuh_hop_phase: float = 0.0
	var muddy_to_soapy_blend: float = 0.0
	var soapy_to_clean_blend: float = 0.0
	var _trepuh_rig: Popushok3DAnimator.TurnRig
	var _trepuh_species: String = "trepuh_muddy"
	var _tub_sway_timer: float = 1.2
	var _tub_sway_dir: float = 1.0
	var _dryer_sway_timer: float = 1.1
	var _dryer_sway_dir: float = 1.0
	var _stage5_twirl_cd: float = 2.8

	# Stage 1 (Catch) state
	var catch_hits: int = 0
	var catch_vx: float = 175.0
	var catch_dir_timer: float = 1.4
	var catch_dodge_timer: float = 0.0
	var catch_scoop_anim: float = 0.0
	var catch_scoop_from := Vector2.ZERO
	var catch_scoop_flying: bool = false
	var catch_scoop_t: float = 0.0
	var basket_x: float = 440.0
	var basket_swoop: float = 0.0
	var hold_left: bool = false
	var hold_right: bool = false

	# Stage 2 (Soap Lather) state — 6 scrubbable mud splats & burrs
	var mud_spots: Array[Dictionary] = []
	var soap_scrub_cd: float = 0.0
	var soap_quote_idx: int = 0
	var key_scrub_angle: float = 0.0

	# Stage 3 (Comb Fluff) state — 5 spiky tangled twigs/knots
	var comb_knots: Array[Dictionary] = []
	var comb_last_x: float = 440.0
	var comb_stroke_acc: float = 0.0
	var comb_sound_cd: float = 0.0
	var comb_quote_idx: int = 0
	var comb_anim_t: float = 0.0

	# Stage 4 (Fluff-Dry) state — golden sweet-spot temperature gauge
	var dryer_temp: float = 48.0
	var dryer_blowing: bool = false
	var dryer_quote_cd: float = 0.0
	var dryer_quote_idx: int = 0
	var dryer_wind_cd: float = 0.0
	var dryer_sound_cd: float = 0.0

	# Stage 5 (Pie Reward) state
	var pie_served: bool = false
	var pie_arc_t: float = 0.0
	var pie_eaten: bool = false

	# Pointer & keyboard hold state
	var cursor_pos := Vector2(440.0, 210.0)
	var mouse_down: bool = false
	var key_action_held: bool = false
	var pointer_inside: bool = false

	# Speech bubble & VFX
	var bubble_text: String = ""
	var bubble_timer: float = 0.0
	var taunt_cd: float = 1.5
	var taunt_idx: int = 0
	var particles: Array[Dictionary] = []
	var wind_ribbons: Array[Dictionary] = []
	var popups: Array[Dictionary] = []
	var ambient_steam_cd: float = 0.0
	var fireflies: Array[Dictionary] = []

	var _text_layer: WashTrepuhStageTextLayer

	func _init() -> void:
		clip_contents = true
		custom_minimum_size = STAGE_SIZE
		size = STAGE_SIZE
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_trepuh_rig = Popushok3DAnimator.TurnRig.new("trepuh_muddy", 1.0)
		_trepuh_rig.auto_face_velocity = false
		_init_ambient()
		_text_layer = WashTrepuhStageTextLayer.new()
		_text_layer.owner_stage = self
		add_child(_text_layer)

	func _set_trepuh_species(sp_id: String) -> void:
		if _trepuh_rig == null:
			_trepuh_rig = Popushok3DAnimator.TurnRig.new(sp_id, trepuh_facing)
			_trepuh_rig.auto_face_velocity = false
			_trepuh_species = sp_id
			return
		if _trepuh_species != sp_id:
			_trepuh_species = sp_id
			_trepuh_rig.apply_species_palette(sp_id)

	func _init_ambient() -> void:
		fireflies.clear()
		for i in range(10):
			fireflies.append({
				"x": randf_range(50.0, STAGE_SIZE.x - 50.0),
				"y": randf_range(40.0, STAGE_SIZE.y - 90.0),
				"phase": randf_range(0.0, TAU),
				"spd": randf_range(0.8, 1.8),
				"r": randf_range(8.0, 22.0),
			})

	func get_intro_start_button_rect() -> Rect2:
		return Rect2((STAGE_SIZE.x - 244.0) * 0.5, 128.0, 244.0, 34.0)

	func get_current_step_title() -> String:
		if stage_idx >= 1 and stage_idx <= STEP_META.size():
			return str(STEP_META[stage_idx - 1].get("title", ""))
		return "Отмой трепуха!"

	func get_stage_objective_text() -> String:
		match stage_idx:
			1:
				return "Поймано: %d / 2" % catch_hits
			2:
				var rem_mud: int = _count_active(mud_spots)
				return "Пена: %d%% · Пятен: %d" % [clampi(int(round(stage_progress * 100.0)), 0, 100), rem_mud]
			3:
				var rem_knots: int = _count_active(comb_knots)
				return "Шёрстка: %d%% · Узелков: %d" % [clampi(int(round(stage_progress * 100.0)), 0, 100), rem_knots]
			4:
				return "Сушка: %d%%" % clampi(int(round(stage_progress * 100.0)), 0, 100)
			5:
				return "Пирог съеден! ★" if pie_eaten else "Угости пирогом!"
		return ""

	func _count_active(items: Array[Dictionary]) -> int:
		var n: int = 0
		for it: Dictionary in items:
			if float(it.get("hp", 0.0)) > 0.01:
				n += 1
		return n

	func reset_to_ready() -> void:
		phase = "ready"
		stage_idx = 0
		run_elapsed = 0.0
		score = 0
		stage_progress = 0.0
		transition_timer = 0.0
		next_stage_pending = 0
		celebrate_timer = 0.0
		catch_misses = 0
		overheat_sec = 0.0
		trepuh_pos = Vector2(440.0, CATCH_Y)
		trepuh_facing = 1.0
		trepuh_scale = Vector2.ONE
		trepuh_rot = 0.0
		trepuh_wiggle = 0.0
		muddy_to_soapy_blend = 0.0
		soapy_to_clean_blend = 0.0
		_set_trepuh_species("trepuh_muddy")
		if _trepuh_rig != null:
			_trepuh_rig.set_yaw_direct(1.10)
			_trepuh_rig.last_pos = Vector2.INF
			_trepuh_rig.vel = Vector2.ZERO
			_trepuh_rig.squash = Vector2.ONE
		_tub_sway_timer = 1.2
		_tub_sway_dir = 1.0
		_dryer_sway_timer = 1.1
		_dryer_sway_dir = 1.0
		_stage5_twirl_cd = 2.8
		catch_hits = 0
		catch_vx = 175.0
		catch_dodge_timer = 0.0
		catch_scoop_flying = false
		basket_x = 440.0
		basket_swoop = 0.0
		hold_left = false
		hold_right = false
		mouse_down = false
		key_action_held = false
		dryer_blowing = false
		dryer_temp = 48.0
		pie_served = false
		pie_eaten = false
		pie_arc_t = 0.0
		mud_spots.clear()
		comb_knots.clear()
		particles.clear()
		wind_ribbons.clear()
		popups.clear()
		bubble_text = ""
		bubble_timer = 0.0
		taunt_cd = 1.4
		queue_redraw()
		if _text_layer != null:
			_text_layer.queue_redraw()
		stage_changed.emit(0)
		hud_dirty.emit()

	func start_game() -> void:
		reset_to_ready()
		AudioSystem.play_chirp("trepuh")
		run_started.emit()
		_enter_stage(1)

	func _enter_stage(idx: int) -> void:
		stage_idx = idx
		phase = "playing"
		stage_progress = 0.0
		trepuh_rot = 0.0
		trepuh_scale = Vector2.ONE
		dryer_blowing = false
		wind_ribbons.clear()

		match idx:
			1:
				catch_hits = 0
				trepuh_pos = Vector2(260.0, CATCH_Y)
				trepuh_facing = 1.0
				catch_vx = 195.0
				catch_dir_timer = 1.35
				catch_dodge_timer = 0.0
				catch_scoop_flying = false
				basket_x = clampf(cursor_pos.x, CATCH_MIN_X, CATCH_MAX_X)
				muddy_to_soapy_blend = 0.0
				soapy_to_clean_blend = 0.0
				_set_trepuh_species("trepuh_muddy")
				if _trepuh_rig != null:
					_trepuh_rig.last_pos = Vector2.INF
					_trepuh_rig.set_yaw_direct(1.25)
				show_bubble("Фыр! Не пойду в таз!", 2.2)
			2:
				trepuh_pos = TUB_CENTER
				muddy_to_soapy_blend = 0.0
				soapy_to_clean_blend = 0.0
				_set_trepuh_species("trepuh_muddy")
				_tub_sway_timer = 1.3
				_tub_sway_dir = 1.0
				if _trepuh_rig != null:
					_trepuh_rig.last_pos = Vector2.INF
					_trepuh_rig.set_yaw_direct(0.0)
					_trepuh_rig.trigger_hop_squash(1.16, 0.86)
				_spawn_mud_spots()
				show_bubble("Плюх!.. Ой, а водичка тёплая!", 2.2)
				AudioSystem.play_wash_splash()
			3:
				trepuh_pos = Vector2(TUB_CENTER.x, TUB_CENTER.y - 6.0)
				muddy_to_soapy_blend = 1.0
				soapy_to_clean_blend = 0.0
				_set_trepuh_species("trepuh_muddy")
				_tub_sway_timer = 1.25
				_tub_sway_dir = -1.0
				if _trepuh_rig != null:
					_trepuh_rig.last_pos = Vector2.INF
					_trepuh_rig.set_yaw_direct(0.0)
					_trepuh_rig.trigger_hop_squash(0.90, 1.12)
				_spawn_comb_knots()
				comb_last_x = cursor_pos.x
				comb_stroke_acc = 0.0
				show_bubble("Ой, сколько репейников осталось!", 2.1)
				AudioSystem.play_bubble_pop()
			4:
				trepuh_pos = DRYER_POS
				muddy_to_soapy_blend = 1.0
				soapy_to_clean_blend = 0.0
				dryer_temp = 48.0
				dryer_quote_cd = 1.2
				_set_trepuh_species("trepuh_muddy")
				_dryer_sway_timer = 1.15
				_dryer_sway_dir = 1.0
				if _trepuh_rig != null:
					_trepuh_rig.last_pos = Vector2.INF
					_trepuh_rig.set_yaw_direct(-0.42)
					_trepuh_rig.trigger_hop_squash(0.90, 1.12)
				show_bubble("Ого, тёплая дубовая сушилка!", 2.1)
				AudioSystem.play_chirp("snezhik")
			5:
				trepuh_pos = PIE_STAGE_TREPUH_POS
				muddy_to_soapy_blend = 1.0
				soapy_to_clean_blend = 1.0
				pie_served = false
				pie_eaten = false
				pie_arc_t = 0.0
				_set_trepuh_species("trepuh_clean")
				_stage5_twirl_cd = 2.8
				if _trepuh_rig != null:
					_trepuh_rig.last_pos = Vector2.INF
					_trepuh_rig.set_yaw_direct(0.0)
					_trepuh_rig.trigger_spin(1.0, 1.0, 9.5)
				show_bubble("Вау! Я сияю! А там ягодный пирог?!", 2.6)
				AudioSystem.play_celebrate_chord()

		stage_changed.emit(stage_idx)
		hud_dirty.emit()

	func _spawn_mud_spots() -> void:
		mud_spots.clear()
		var offsets: Array[Dictionary] = [
			{"dx": -34.0, "dy": -14.0, "r": 14.0, "kind": "burr"},
			{"dx": 28.0, "dy": -20.0, "r": 13.0, "kind": "burr"},
			{"dx": -26.0, "dy": 14.0, "r": 15.0, "kind": "mud"},
			{"dx": 24.0, "dy": 12.0, "r": 15.0, "kind": "mud"},
			{"dx": 0.0, "dy": -32.0, "r": 13.0, "kind": "twig"},
			{"dx": 2.0, "dy": 22.0, "r": 16.0, "kind": "mud"},
		]
		for o: Dictionary in offsets:
			mud_spots.append({
				"dx": float(o.get("dx", 0.0)),
				"dy": float(o.get("dy", 0.0)),
				"r": float(o.get("r", 14.0)),
				"kind": str(o.get("kind", "mud")),
				"hp": 1.0,
				"wobble": randf_range(0.0, TAU),
			})

	func _spawn_comb_knots() -> void:
		comb_knots.clear()
		var offsets: Array[Dictionary] = [
			{"dx": -42.0, "dy": -12.0, "ang": -0.45},
			{"dx": 42.0, "dy": -10.0, "ang": 0.40},
			{"dx": -18.0, "dy": -36.0, "ang": -0.25},
			{"dx": 20.0, "dy": -34.0, "ang": 0.35},
			{"dx": -32.0, "dy": 20.0, "ang": -0.55},
		]
		for o: Dictionary in offsets:
			comb_knots.append({
				"dx": float(o.get("dx", 0.0)),
				"dy": float(o.get("dy", 0.0)),
				"ang": float(o.get("ang", 0.0)),
				"hp": 1.0,
			})

	func _queue_stage_transition(next_idx: int, delay_sec: float = 0.85) -> void:
		phase = "transition"
		transition_timer = delay_sec
		next_stage_pending = next_idx
		dryer_blowing = false
		hud_dirty.emit()

	func show_bubble(txt: String, dur: float = 2.0) -> void:
		bubble_text = txt
		bubble_timer = dur

	func add_popup(x: float, y: float, txt: String, col: Color, fsz: int = 15) -> void:
		popups.append({
			"x": x,
			"y": y,
			"text": txt,
			"color": col,
			"age": 0.0,
			"max_age": 1.05,
			"size": fsz,
		})

	func _spawn_particles(origin: Vector2, count: int, kind: String, cols: Array[Color], speed_min: float = 40.0, speed_max: float = 125.0) -> void:
		for i in range(count):
			var ang: float = randf_range(-PI, PI)
			var spd: float = randf_range(speed_min, speed_max)
			var col: Color = cols[i % cols.size()]
			particles.append({
				"x": origin.x + randf_range(-10.0, 10.0),
				"y": origin.y + randf_range(-10.0, 10.0),
				"vx": cos(ang) * spd,
				"vy": sin(ang) * spd - (38.0 if kind != "bubble" else 52.0),
				"col": col,
				"sz": randf_range(4.0, 8.0) if kind == "bubble" else randf_range(3.5, 6.5),
				"age": 0.0,
				"max_age": randf_range(0.55, 1.15),
				"kind": kind,
			})

	# ── Primary Tactile Action Trigger (Space / Click / Bottom Button) ──
	func trigger_primary_action() -> void:
		if phase == "ready":
			start_game()
			return
		if phase != "playing":
			return
		match stage_idx:
			1:
				_attempt_basket_catch()
			2:
				_scrub_auto_burst(0.45)
			3:
				_comb_auto_stroke(1.0)
			4:
				dryer_blowing = true
			5:
				_serve_berry_pie()

	func _attempt_basket_catch() -> void:
		if catch_scoop_flying or basket_swoop > 0.15:
			return
		basket_swoop = 1.0
		var dx: float = absf(basket_x - trepuh_pos.x)
		if dx <= 72.0:
			catch_hits += 1
			trepuh_wiggle = 1.0
			if catch_hits == 1:
				score += 120
				catch_dodge_timer = 0.55
				catch_vx = -signf(catch_vx) * 235.0
				trepuh_facing = 1.0 if catch_vx >= 0.0 else -1.0
				if _trepuh_rig != null:
					_trepuh_rig.set_facing(trepuh_facing, 1.25, true)
					_trepuh_rig.trigger_hop_squash(0.84, 1.18)
				show_bubble("Ой! Почти поймал! Хи-хи!", 1.8)
				add_popup(trepuh_pos.x, trepuh_pos.y - 54.0, "+120 Почти в корзинке!", Color("#ffe88a"), 15)
				_spawn_particles(trepuh_pos, 14, "star", [Color("#ffe578"), Color("#fff7cf"), Color("#9ee8ff")])
				AudioSystem.play_boing()
				AudioSystem.play_chirp("trepuh")
			else:
				score += 180
				stage_progress = 1.0
				catch_scoop_flying = true
				catch_scoop_from = trepuh_pos
				catch_scoop_t = 0.0
				if _trepuh_rig != null:
					_trepuh_rig.trigger_hop_squash(0.84, 1.18)
					_trepuh_rig.trigger_spin(1.0, trepuh_facing, 10.5)
				show_bubble("Ой! Поймали! Лечу в тёплый таз!", 1.8)
				add_popup(trepuh_pos.x, trepuh_pos.y - 58.0, "+180 Пойман! ★", Color("#b8f5a8"), 16)
				_spawn_particles(trepuh_pos, 22, "star", [Color("#ffe578"), Color("#fff8d6"), Color("#ffb8de"), Color("#9aeaff")], 60.0, 160.0)
				AudioSystem.play_pickup()
				AudioSystem.play_celebrate_chord()
			hud_dirty.emit()
		else:
			catch_misses += 1
			if _trepuh_rig != null and dx <= 140.0:
				_trepuh_rig.trigger_hop_squash(0.90, 1.12)
			show_bubble("Мимо! Не поймаешь!", 1.2)
			add_popup(basket_x, CATCH_Y - 46.0, "Мимо! Подлови момент!", Color("#ffc29a"), 13)
			_spawn_particles(Vector2(basket_x, CATCH_Y + 12.0), 6, "dust", [Color("#d9c89e"), Color("#a69a74")], 25.0, 65.0)
			AudioSystem.play_ui_click()

	func _scrub_at(pos: Vector2, power: float) -> void:
		if phase != "playing" or stage_idx != 2:
			return
		var hit_any: bool = false
		var cleared_now: int = 0
		for sp: Dictionary in mud_spots:
			var hp: float = float(sp.get("hp", 0.0))
			if hp <= 0.0:
				continue
			var sx: float = trepuh_pos.x + float(sp.get("dx", 0.0))
			var sy: float = trepuh_pos.y + float(sp.get("dy", 0.0))
			var rad: float = float(sp.get("r", 14.0)) + 34.0
			if pos.distance_to(Vector2(sx, sy)) <= rad:
				var next_hp: float = maxf(0.0, hp - power)
				sp["hp"] = next_hp
				hit_any = true
				if next_hp <= 0.0:
					cleared_now += 1
					score += 50
					add_popup(sx, sy - 16.0, "+50 Бульк!", Color("#a8f2ff"), 14)
					_spawn_particles(Vector2(sx, sy), 12, "bubble", [Color("#c4f4ff"), Color("#ffd8f4"), Color("#ffffff")], 30.0, 95.0)

		if hit_any or pos.distance_to(trepuh_pos) <= 84.0:
			trepuh_wiggle = maxf(trepuh_wiggle, 0.45)
			if soap_scrub_cd <= 0.0:
				soap_scrub_cd = 0.11
				if _trepuh_rig != null:
					var scrub_side: float = 1.0 if pos.x >= trepuh_pos.x else -1.0
					_trepuh_rig.set_facing(scrub_side, 0.56, false)
					_trepuh_rig.trigger_hop_squash(1.11, 0.90)
				_spawn_particles(pos, 5, "bubble", [Color("#d4f7ff"), Color("#ffe0f4"), Color("#ffffff")], 22.0, 72.0)
				_spawn_particles(Vector2(trepuh_pos.x + randf_range(-36.0, 36.0), trepuh_pos.y + 18.0), 3, "splash", [Color("#8ee6f2"), Color("#e8fbff")], 30.0, 82.0)
				AudioSystem.play_bubble_pop()

		if cleared_now > 0:
			if _trepuh_rig != null:
				_trepuh_rig.trigger_hop_squash(0.86, 1.16)
			var q: String = SOAP_QUOTES[soap_quote_idx % SOAP_QUOTES.size()]
			soap_quote_idx += 1
			show_bubble(q, 1.7)
			AudioSystem.play_wash_splash()

		_recalc_soap_progress()

	func _scrub_auto_burst(power: float) -> void:
		if phase != "playing" or stage_idx != 2:
			return
		var target_pos: Vector2 = trepuh_pos
		for sp: Dictionary in mud_spots:
			if float(sp.get("hp", 0.0)) > 0.0:
				target_pos = Vector2(trepuh_pos.x + float(sp.get("dx", 0.0)), trepuh_pos.y + float(sp.get("dy", 0.0)))
				break
		key_scrub_angle += 1.4
		cursor_pos = target_pos + Vector2(cos(key_scrub_angle) * 12.0, sin(key_scrub_angle) * 10.0)
		_scrub_at(target_pos, power)

	func _recalc_soap_progress() -> void:
		if mud_spots.is_empty():
			return
		var total_hp: float = 0.0
		for sp: Dictionary in mud_spots:
			total_hp += float(sp.get("hp", 0.0))
		stage_progress = clampf(1.0 - (total_hp / float(mud_spots.size())), 0.0, 1.0)
		muddy_to_soapy_blend = stage_progress
		hud_dirty.emit()
		if stage_progress >= 0.999 and phase == "playing":
			score += 180
			if _trepuh_rig != null:
				_trepuh_rig.trigger_spin(1.0, 1.0, 10.0)
			show_bubble("Фух, вся грязь смылась! Теперь гребень!", 1.8)
			add_popup(trepuh_pos.x, trepuh_pos.y - 62.0, "★ +180 Пенная чистота!", Color("#ffe88a"), 16)
			_spawn_particles(trepuh_pos, 26, "bubble", [Color("#c2f4ff"), Color("#ffd4f4"), Color("#fff8d6"), Color("#ffffff")], 45.0, 145.0)
			AudioSystem.play_celebrate_chord()
			_queue_stage_transition(3, 0.90)

	func _apply_comb_stroke(pos: Vector2, stroke_strength: float) -> void:
		if phase != "playing" or stage_idx != 3:
			return
		# Find closest remaining knot (generous brush hit radius!)
		var target_idx: int = -1
		var best_dist: float = 115.0
		for i in range(comb_knots.size()):
			var kn: Dictionary = comb_knots[i]
			if float(kn.get("hp", 0.0)) <= 0.0:
				continue
			var kpos := Vector2(trepuh_pos.x + float(kn.get("dx", 0.0)), trepuh_pos.y + float(kn.get("dy", 0.0)))
			var d: float = pos.distance_to(kpos)
			if d < best_dist:
				best_dist = d
				target_idx = i

		if target_idx < 0:
			# Still allow general brushing anywhere on Trepuh to help the next knot
			if pos.distance_to(trepuh_pos) <= 98.0:
				for i in range(comb_knots.size()):
					if float(comb_knots[i].get("hp", 0.0)) > 0.0:
						target_idx = i
						break

		if target_idx < 0:
			return

		var knot: Dictionary = comb_knots[target_idx]
		var prev_hp: float = float(knot.get("hp", 0.0))
		var next_hp: float = maxf(0.0, prev_hp - stroke_strength)
		knot["hp"] = next_hp
		trepuh_wiggle = maxf(trepuh_wiggle, 0.55)
		comb_anim_t = 1.0
		if _trepuh_rig != null:
			var comb_side: float = 1.0 if pos.x >= trepuh_pos.x else -1.0
			_trepuh_rig.set_facing(comb_side, 0.62, false)
			_trepuh_rig.trigger_hop_squash(1.09, 0.92)

		var kworld := Vector2(trepuh_pos.x + float(knot.get("dx", 0.0)), trepuh_pos.y + float(knot.get("dy", 0.0)))
		_spawn_particles(pos.lerp(kworld, 0.5), 4, "star", [Color("#ffffff"), Color("#c2f4ff"), Color("#ffe88a"), Color("#ffd4f0")], 28.0, 88.0)

		if comb_sound_cd <= 0.0:
			comb_sound_cd = 0.20
			AudioSystem.play_flute_note(520.0 + stage_progress * 260.0, 0.16, 0.14)

		if next_hp <= 0.0 and prev_hp > 0.0:
			score += 65
			if _trepuh_rig != null:
				_trepuh_rig.trigger_hop_squash(0.85, 1.17)
			var q: String = COMB_QUOTES[comb_quote_idx % COMB_QUOTES.size()]
			comb_quote_idx += 1
			show_bubble(q, 1.7)
			add_popup(kworld.x, kworld.y - 16.0, "+65 Расчесали!", Color("#ffe894"), 14)
			_spawn_particles(kworld, 12, "star", [Color("#ffe87a"), Color("#ffffff"), Color("#a8eeff")], 45.0, 120.0)
			AudioSystem.play_purr()

		var rem_hp: float = 0.0
		for kn: Dictionary in comb_knots:
			rem_hp += float(kn.get("hp", 0.0))
		stage_progress = clampf(1.0 - (rem_hp / float(maxi(1, comb_knots.size()))), 0.0, 1.0)
		soapy_to_clean_blend = stage_progress * 0.28
		hud_dirty.emit()

		if stage_progress >= 0.999 and phase == "playing":
			score += 200
			if _trepuh_rig != null:
				_trepuh_rig.trigger_hop_squash(0.84, 1.18)
			show_bubble("Мррр... ни одного узелка! Пора в сушилку!", 1.8)
			add_popup(trepuh_pos.x, trepuh_pos.y - 64.0, "★ +200 Шёлковая шёрстка!", Color("#ffe88a"), 16)
			_spawn_particles(trepuh_pos, 26, "star", [Color("#ffe87a"), Color("#ffffff"), Color("#b8f4ff"), Color("#ffd0ee")], 55.0, 155.0)
			AudioSystem.play_celebrate_chord()
			_queue_stage_transition(4, 0.90)

	func _comb_auto_stroke(dir_sign: float) -> void:
		if phase != "playing" or stage_idx != 3:
			return
		var target_pos: Vector2 = trepuh_pos
		for kn: Dictionary in comb_knots:
			if float(kn.get("hp", 0.0)) > 0.0:
				target_pos = Vector2(trepuh_pos.x + float(kn.get("dx", 0.0)), trepuh_pos.y + float(kn.get("dy", 0.0)))
				break
		cursor_pos = target_pos + Vector2(dir_sign * 18.0, randf_range(-8.0, 8.0))
		_apply_comb_stroke(target_pos, 0.52)

	func _serve_berry_pie() -> void:
		if phase != "playing" or stage_idx != 5 or pie_served:
			return
		pie_served = true
		pie_arc_t = 0.0
		if _trepuh_rig != null:
			_trepuh_rig.set_facing(1.0, 0.52, false)
			_trepuh_rig.trigger_hop_squash(0.86, 1.16)
		AudioSystem.play_pickup()
		show_bubble("Ягодный пирог! Ням-ням!", 1.5)
		hud_dirty.emit()

	# ── Mouse / Pointer Handling ──
	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseMotion:
			var mm := event as InputEventMouseMotion
			cursor_pos = mm.position
			pointer_inside = true
			if phase == "playing":
				if stage_idx == 1:
					basket_x = clampf(mm.position.x, CATCH_MIN_X, CATCH_MAX_X)
				elif stage_idx == 2 and (mouse_down or mm.position.distance_to(trepuh_pos) <= 94.0):
					var dist_moved: float = mm.relative.length()
					if mouse_down and dist_moved >= 2.0:
						_scrub_at(mm.position, clampf(dist_moved * 0.011, 0.04, 0.24))
				elif stage_idx == 3:
					var dx: float = absf(mm.position.x - comb_last_x)
					comb_last_x = mm.position.x
					if mouse_down and dx >= 2.0 and mm.position.distance_to(trepuh_pos) <= 125.0:
						comb_stroke_acc += dx
						if comb_stroke_acc >= 26.0:
							comb_stroke_acc = 0.0
							_apply_comb_stroke(mm.position, 0.34)
			queue_redraw()
			if _text_layer != null:
				_text_layer.queue_redraw()
		elif event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				cursor_pos = mb.position
				pointer_inside = true
				mouse_down = mb.pressed
				if mb.pressed:
					if phase == "ready":
						start_game()
					elif phase == "playing":
						match stage_idx:
							1:
								basket_x = clampf(mb.position.x, CATCH_MIN_X, CATCH_MAX_X)
								_attempt_basket_catch()
							2:
								_scrub_at(mb.position, 0.38)
							3:
								comb_last_x = mb.position.x
								_apply_comb_stroke(mb.position, 0.42)
							4:
								dryer_blowing = true
							5:
								_serve_berry_pie()
					accept_event()
				else:
					if stage_idx == 4 and not key_action_held:
						dryer_blowing = false

	# ── Main Simulation Tick ──
	func step(delta: float) -> void:
		clock += delta
		if phase == "playing" or phase == "transition":
			run_elapsed += delta
		if bubble_timer > 0.0:
			bubble_timer = maxf(0.0, bubble_timer - delta)
		if soap_scrub_cd > 0.0:
			soap_scrub_cd = maxf(0.0, soap_scrub_cd - delta)
		if comb_sound_cd > 0.0:
			comb_sound_cd = maxf(0.0, comb_sound_cd - delta)
		if comb_anim_t > 0.0:
			comb_anim_t = maxf(0.0, comb_anim_t - delta * 4.0)
		if trepuh_wiggle > 0.0:
			trepuh_wiggle = maxf(0.0, trepuh_wiggle - delta * 2.8)
		if basket_swoop > 0.0:
			basket_swoop = maxf(0.0, basket_swoop - delta * 3.6)

		# Ambient warm tub steam wisps
		ambient_steam_cd -= delta
		if ambient_steam_cd <= 0.0:
			ambient_steam_cd = 0.24
			particles.append({
				"x": TUB_CENTER.x + randf_range(-78.0, 78.0),
				"y": TUB_CENTER.y - randf_range(4.0, 18.0),
				"vx": randf_range(-10.0, 10.0),
				"vy": randf_range(-30.0, -16.0),
				"col": Color("#fff8e8", 0.42),
				"sz": randf_range(5.0, 9.0),
				"age": 0.0,
				"max_age": randf_range(1.1, 1.7),
				"kind": "steam",
			})

		# Update particles
		for i in range(particles.size() - 1, -1, -1):
			var p: Dictionary = particles[i]
			var age: float = float(p.get("age", 0.0)) + delta
			var max_age: float = float(p.get("max_age", 0.7))
			if age >= max_age:
				particles.remove_at(i)
				continue
			p["age"] = age
			var vx: float = float(p.get("vx", 0.0))
			var vy: float = float(p.get("vy", 0.0))
			var kind: String = str(p.get("kind", "star"))
			if kind == "splash" or kind == "crumb" or kind == "dust":
				vy += 260.0 * delta
			elif kind == "bubble":
				vy -= 18.0 * delta
				vx += sin(clock * 6.0 + float(i)) * 18.0 * delta
			elif kind == "steam":
				vy -= 8.0 * delta
				vx += sin(clock * 2.5 + float(i)) * 6.0 * delta
			elif kind == "heart":
				vy -= 22.0 * delta
			p["x"] = float(p.get("x", 0.0)) + vx * delta
			p["y"] = float(p.get("y", 0.0)) + vy * delta
			p["vx"] = vx
			p["vy"] = vy

		# Update wind ribbons (Stage 4)
		for i in range(wind_ribbons.size() - 1, -1, -1):
			var wr: Dictionary = wind_ribbons[i]
			var age: float = float(wr.get("age", 0.0)) + delta
			var max_age: float = float(wr.get("max_age", 0.6))
			if age >= max_age:
				wind_ribbons.remove_at(i)
			else:
				wr["age"] = age
				wr["t"] = clampf(age / max_age, 0.0, 1.0)

		# Update floating popups
		for i in range(popups.size() - 1, -1, -1):
			var pp: Dictionary = popups[i]
			var age: float = float(pp.get("age", 0.0)) + delta
			if age >= float(pp.get("max_age", 1.0)):
				popups.remove_at(i)
			else:
				pp["age"] = age

		match phase:
			"ready":
				_step_ready(delta)
			"playing":
				_step_playing(delta)
			"transition":
				transition_timer -= delta
				trepuh_scale = Vector2.ONE + Vector2(sin(clock * 14.0) * 0.05, -sin(clock * 14.0) * 0.05)
				if _trepuh_rig != null:
					_trepuh_rig.step(delta, Vector2.INF, "sing", 0.0)
				if transition_timer <= 0.0:
					_enter_stage(next_stage_pending)
			"celebrating":
				_step_celebrating(delta)
			"finished":
				trepuh_pos.y = PIE_STAGE_TREPUH_POS.y - absf(sin(clock * 4.2)) * 8.0
				trepuh_scale = Vector2(1.0 + sin(clock * 4.2) * 0.04, 1.0 - sin(clock * 4.2) * 0.04)
				_set_trepuh_species("trepuh_clean")
				if _trepuh_rig != null:
					_stage5_twirl_cd -= delta
					if _stage5_twirl_cd <= 0.0 and not _trepuh_rig.is_spinning():
						_stage5_twirl_cd = 3.0
						_trepuh_rig.trigger_spin(1.0, 1.0 if randf() >= 0.5 else -1.0, 9.2)
					elif not _trepuh_rig.is_spinning():
						_trepuh_rig.target_yaw = sin(clock * 1.9) * 0.46
					_trepuh_rig.step(delta, Vector2.INF, "sing", 0.0)

		queue_redraw()
		if _text_layer != null:
			_text_layer.queue_redraw()

	func _step_ready(delta: float) -> void:
		trepuh_hop_phase += delta * 4.2
		trepuh_pos.x = 440.0 + sin(clock * 0.9) * 150.0
		trepuh_pos.y = CATCH_Y - absf(sin(trepuh_hop_phase)) * 14.0
		trepuh_facing = 1.0 if cos(clock * 0.9) >= 0.0 else -1.0
		trepuh_scale = Vector2(1.0 + absf(sin(trepuh_hop_phase)) * 0.04, 1.0 - absf(sin(trepuh_hop_phase)) * 0.04)
		if _trepuh_rig != null:
			_trepuh_rig.set_facing(trepuh_facing, 1.25, true)
			_trepuh_rig.step(delta, trepuh_pos, "run", 135.0)

	func _step_playing(delta: float) -> void:
		match stage_idx:
			1:
				_step_stage1_catch(delta)
			2:
				_step_stage2_soap(delta)
			3:
				_step_stage3_comb(delta)
			4:
				_step_stage4_dryer(delta)
			5:
				_step_stage5_pie(delta)

	func _step_stage1_catch(delta: float) -> void:
		# Keyboard steering for basket
		var move_dir: float = (1.0 if hold_right else 0.0) - (1.0 if hold_left else 0.0)
		if absf(move_dir) > 0.01:
			basket_x = clampf(basket_x + move_dir * 440.0 * delta, CATCH_MIN_X, CATCH_MAX_X)
			cursor_pos.x = basket_x

		if catch_scoop_flying:
			catch_scoop_t = clampf(catch_scoop_t + delta * 1.55, 0.0, 1.0)
			var mid_pos: Vector2 = catch_scoop_from.lerp(TUB_CENTER, catch_scoop_t)
			var arc_y: float = -sin(catch_scoop_t * PI) * 112.0
			trepuh_pos = Vector2(mid_pos.x, mid_pos.y + arc_y)
			trepuh_rot = sin(catch_scoop_t * TAU) * 0.35
			basket_x = trepuh_pos.x
			if _trepuh_rig != null:
				_trepuh_rig.step(delta, trepuh_pos, "dangle", 160.0)
			if catch_scoop_t >= 1.0:
				catch_scoop_flying = false
				trepuh_rot = 0.0
				_spawn_particles(TUB_CENTER, 20, "splash", [Color("#8ae4f2"), Color("#d4faff"), Color("#ffffff")], 55.0, 145.0)
				AudioSystem.play_wash_splash()
				_queue_stage_transition(2, 0.65)
			return

		# Playful hopping & darting Trepuh
		var spd_mul: float = 1.28 if catch_hits == 1 else 1.0
		if catch_dodge_timer > 0.0:
			catch_dodge_timer = maxf(0.0, catch_dodge_timer - delta)
			trepuh_rot = sin(catch_dodge_timer * 18.0) * 0.42
		else:
			trepuh_rot = lerpf(trepuh_rot, 0.0, clampf(delta * 10.0, 0.0, 1.0))

		catch_dir_timer -= delta
		if catch_dir_timer <= 0.0:
			catch_dir_timer = randf_range(0.95, 1.85)
			if randf() < 0.45:
				catch_vx = -catch_vx

		trepuh_pos.x += catch_vx * spd_mul * delta
		if trepuh_pos.x <= CATCH_MIN_X:
			trepuh_pos.x = CATCH_MIN_X
			catch_vx = absf(catch_vx)
		elif trepuh_pos.x >= CATCH_MAX_X:
			trepuh_pos.x = CATCH_MAX_X
			catch_vx = -absf(catch_vx)

		trepuh_facing = 1.0 if catch_vx >= 0.0 else -1.0
		trepuh_hop_phase += delta * (6.2 * spd_mul)
		var hop_h: float = absf(sin(trepuh_hop_phase)) * (24.0 if catch_dodge_timer > 0.0 else 16.0)
		trepuh_pos.y = CATCH_Y - hop_h
		trepuh_scale = Vector2(1.0 - hop_h * 0.004, 1.0 + hop_h * 0.005)
		stage_progress = float(catch_hits) * 0.5
		if _trepuh_rig != null:
			_trepuh_rig.set_facing(trepuh_facing, 1.25, true)
			_trepuh_rig.step(delta, trepuh_pos, "run", absf(catch_vx) * spd_mul)

		taunt_cd -= delta
		if taunt_cd <= 0.0 and bubble_timer <= 0.0:
			taunt_cd = randf_range(2.2, 3.2)
			var q: String = CATCH_TAUNTS[taunt_idx % CATCH_TAUNTS.size()]
			taunt_idx += 1
			show_bubble(q, 1.8)

	func _step_stage2_soap(delta: float) -> void:
		# Cozy bob & playful 3D shoulder sway inside the warm cedar tub
		trepuh_pos.x = TUB_CENTER.x + sin(clock * 10.0) * trepuh_wiggle * 5.0
		trepuh_pos.y = TUB_CENTER.y + sin(clock * 3.0) * 3.0
		trepuh_scale = Vector2(1.0 + sin(clock * 14.0) * trepuh_wiggle * 0.06, 1.0 - sin(clock * 14.0) * trepuh_wiggle * 0.05)
		if key_action_held:
			_scrub_auto_burst(delta * 1.45)
		_tub_sway_timer -= delta
		if _tub_sway_timer <= 0.0:
			_tub_sway_timer = randf_range(1.15, 1.75)
			_tub_sway_dir = -_tub_sway_dir
			if _trepuh_rig != null and not _trepuh_rig.is_spinning():
				_trepuh_rig.set_facing(_tub_sway_dir, 0.52, false)
		if _trepuh_rig != null:
			var tub_mode: String = "sing" if trepuh_wiggle > 0.2 else "idle"
			_trepuh_rig.step(delta, Vector2.INF, tub_mode, 0.0)

	func _step_stage3_comb(delta: float) -> void:
		trepuh_pos.x = TUB_CENTER.x + sin(clock * 9.0) * trepuh_wiggle * 4.0
		trepuh_pos.y = TUB_CENTER.y - 6.0 + sin(clock * 2.8) * 2.5
		trepuh_rot = sin(clock * 8.0) * trepuh_wiggle * 0.08
		trepuh_scale = Vector2(1.0 + trepuh_wiggle * 0.05, 1.0 - trepuh_wiggle * 0.04)
		_tub_sway_timer -= delta
		if _tub_sway_timer <= 0.0:
			_tub_sway_timer = randf_range(1.2, 1.8)
			_tub_sway_dir = -_tub_sway_dir
			if _trepuh_rig != null and not _trepuh_rig.is_spinning():
				_trepuh_rig.set_facing(_tub_sway_dir, 0.54, false)
		if _trepuh_rig != null:
			var comb_mode: String = "sing" if trepuh_wiggle > 0.2 else "idle"
			_trepuh_rig.step(delta, Vector2.INF, comb_mode, 0.0)

	func _step_stage4_dryer(delta: float) -> void:
		var blowing_now: bool = dryer_blowing or mouse_down or key_action_held
		dryer_blowing = blowing_now

		# Cozy thermal physics with gentle natural breeze sway
		var sway: float = sin(clock * 2.6) * 5.5
		if blowing_now:
			dryer_temp = clampf(dryer_temp + (43.0 + sway) * delta, 0.0, 100.0)
		else:
			dryer_temp = clampf(dryer_temp + (-31.0 + sway * 0.7) * delta, 0.0, 100.0)

		var in_sweet: bool = dryer_temp >= SWEET_TEMP_MIN and dryer_temp <= SWEET_TEMP_MAX
		var dryer_mode: String = "idle"
		if in_sweet:
			dryer_mode = "hop" if stage_progress >= 0.45 else "sing"
			stage_progress = clampf(stage_progress + delta * 0.245, 0.0, 1.0)
			soapy_to_clean_blend = clampf(0.28 + stage_progress * 0.72, 0.0, 1.0)
			if soapy_to_clean_blend >= 0.62:
				_set_trepuh_species("trepuh_clean")
			var puff: float = 1.0 + stage_progress * 0.12 + sin(clock * 16.0) * 0.03
			trepuh_scale = Vector2(puff, 1.0 + stage_progress * 0.08 - sin(clock * 16.0) * 0.025)
			trepuh_pos = DRYER_POS + Vector2(sin(clock * 18.0) * 2.0, -sin(clock * 5.0) * 2.5)
			_dryer_sway_timer -= delta
			if _dryer_sway_timer <= 0.0:
				_dryer_sway_timer = 1.25
				_dryer_sway_dir = -_dryer_sway_dir
				if _trepuh_rig != null and not _trepuh_rig.is_spinning():
					_trepuh_rig.set_facing(_dryer_sway_dir, 1.38, false)
					_trepuh_rig.trigger_hop_squash(1.12, 0.89)
			dryer_quote_cd -= delta
			if dryer_quote_cd <= 0.0 and bubble_timer <= 0.0:
				dryer_quote_cd = 2.0
				show_bubble(DRY_QUOTES_SWEET[dryer_quote_idx % DRY_QUOTES_SWEET.size()], 1.6)
				dryer_quote_idx += 1
		elif dryer_temp > SWEET_TEMP_MAX:
			dryer_mode = "hop"
			overheat_sec += delta
			trepuh_pos = DRYER_POS + Vector2(sin(clock * 26.0) * 4.0, 0.0)
			if _trepuh_rig != null and not _trepuh_rig.is_spinning():
				_trepuh_rig.target_yaw = sin(clock * 11.0) * 0.56
			if bubble_timer <= 0.0:
				show_bubble("Ой, горячо! Отпусти чуть-чуть!", 1.2)
		else:
			dryer_mode = "idle"
			trepuh_pos = DRYER_POS + Vector2(0.0, sin(clock * 3.0) * 2.0)
			trepuh_scale = trepuh_scale.lerp(Vector2(1.0 + stage_progress * 0.10, 1.0 + stage_progress * 0.06), clampf(delta * 6.0, 0.0, 1.0))
			if _trepuh_rig != null and not _trepuh_rig.is_spinning():
				_trepuh_rig.target_yaw = sin(clock * 1.5) * 0.44

		if _trepuh_rig != null:
			_trepuh_rig.step(delta, Vector2.INF, dryer_mode, 0.0)

		# Swirling warm air ribbons & fluff sparkles while blowing or in sweet zone
		dryer_wind_cd -= delta
		if (blowing_now or in_sweet) and dryer_wind_cd <= 0.0:
			dryer_wind_cd = 0.09 if blowing_now else 0.20
			wind_ribbons.append({
				"x_off": randf_range(-28.0, 28.0),
				"age": 0.0,
				"max_age": randf_range(0.42, 0.62),
				"t": 0.0,
				"hot": dryer_temp > SWEET_TEMP_MAX,
			})
			if in_sweet:
				_spawn_particles(DRYER_POS + Vector2(randf_range(-34.0, 34.0), randf_range(-24.0, 18.0)), 2, "star", [Color("#fff4b8"), Color("#ffe070"), Color("#ffffff")], 25.0, 72.0)

		if blowing_now:
			dryer_sound_cd -= delta
			if dryer_sound_cd <= 0.0:
				dryer_sound_cd = 0.28
				AudioSystem.play_flute_note(340.0 + dryer_temp * 3.4, 0.18, 0.09)

		hud_dirty.emit()
		if stage_progress >= 0.999 and phase == "playing":
			score += 240
			soapy_to_clean_blend = 1.0
			trepuh_scale = Vector2(1.16, 1.12)
			_set_trepuh_species("trepuh_clean")
			if _trepuh_rig != null:
				_trepuh_rig.trigger_spin(1.0, 1.0, 10.5)
				_trepuh_rig.trigger_hop_squash(1.18, 0.86)
			show_bubble("Поф! Я пушистый и сияющий как облачко!", 1.9)
			add_popup(DRYER_POS.x, DRYER_POS.y - 68.0, "★ +240 Идеальная сушка!", Color("#ffe88a"), 16)
			_spawn_particles(DRYER_POS, 30, "star", [Color("#ffe56b"), Color("#ffffff"), Color("#a8f2ff"), Color("#ffd2f0")], 60.0, 175.0)
			AudioSystem.play_celebrate_chord()
			_queue_stage_transition(5, 0.95)

	func _step_stage5_pie(delta: float) -> void:
		trepuh_pos = PIE_STAGE_TREPUH_POS + Vector2(0.0, -absf(sin(clock * 5.2)) * 10.0)
		trepuh_scale = Vector2(1.0 + sin(clock * 5.2) * 0.04, 1.0 - sin(clock * 5.2) * 0.04)
		_set_trepuh_species("trepuh_clean")
		if _trepuh_rig != null:
			_stage5_twirl_cd -= delta
			if _stage5_twirl_cd <= 0.0 and not _trepuh_rig.is_spinning() and not pie_served:
				_stage5_twirl_cd = 3.0
				_trepuh_rig.trigger_spin(1.0, 1.0 if randf() >= 0.5 else -1.0, 9.2)
			elif not _trepuh_rig.is_spinning() and not pie_served:
				_trepuh_rig.target_yaw = sin(clock * 2.0) * 0.48
			_trepuh_rig.step(delta, Vector2.INF, "sing", 0.0)
		if pie_served and not pie_eaten:
			pie_arc_t = clampf(pie_arc_t + delta * 2.1, 0.0, 1.0)
			if pie_arc_t >= 1.0:
				pie_eaten = true
				stage_progress = 1.0
				score += 260
				phase = "celebrating"
				celebrate_timer = 1.55
				if _trepuh_rig != null:
					_trepuh_rig.trigger_spin(1.0, 1.0, 9.5)
					_trepuh_rig.trigger_hop_squash(0.84, 1.18)
				_stage5_twirl_cd = 1.4
				show_bubble("Пиии! Я снова пушистый и сытый! Спасибо!", 3.2)
				add_popup(trepuh_pos.x, trepuh_pos.y - 74.0, "★ +260 Ягодный пирог! ♥", Color("#ffe88a"), 17)
				_spawn_particles(trepuh_pos, 18, "heart", [Color("#ff789a"), Color("#ffa8c4"), Color("#ff5c82")], 45.0, 130.0)
				_spawn_particles(trepuh_pos, 26, "star", [Color("#ffe56b"), Color("#ffffff"), Color("#9eeeff"), Color("#d2b4ff")], 65.0, 185.0)
				_spawn_particles(trepuh_pos + Vector2(16.0, 12.0), 12, "crumb", [Color("#f0be58"), Color("#c83e68"), Color("#ffe094")], 35.0, 110.0)
				AudioSystem.play_belyash_bite()
				AudioSystem.play_celebrate_chord()
				AudioSystem.play_purr()
				hud_dirty.emit()

	func _step_celebrating(delta: float) -> void:
		celebrate_timer -= delta
		var hop: float = absf(sin(clock * 8.5)) * 22.0
		trepuh_pos = PIE_STAGE_TREPUH_POS + Vector2(0.0, -hop)
		trepuh_scale = Vector2(1.08 - hop * 0.003, 1.04 + hop * 0.004)
		_set_trepuh_species("trepuh_clean")
		if _trepuh_rig != null:
			_stage5_twirl_cd -= delta
			if _stage5_twirl_cd <= 0.0 and not _trepuh_rig.is_spinning():
				_stage5_twirl_cd = 1.4
				_trepuh_rig.trigger_spin(1.0, -1.0, 9.5)
			_trepuh_rig.step(delta, Vector2.INF, "hop", 0.0)
		if randf() < delta * 12.0:
			_spawn_particles(trepuh_pos + Vector2(randf_range(-42.0, 42.0), randf_range(-46.0, 10.0)), 2, "heart" if randf() < 0.45 else "star", [Color("#ff88a8"), Color("#ffe67a"), Color("#ffffff")], 20.0, 75.0)
		if celebrate_timer <= 0.0:
			phase = "finished"
			# Speed & care accuracy bonuses
			var speed_bonus: int = clampi(int(round(maxf(0.0, 52.0 - run_elapsed) * 6.5)), 0, 240)
			var care_penalty: int = catch_misses * 28 + int(round(overheat_sec * 40.0))
			var care_bonus: int = clampi(220 - care_penalty, 40, 220)
			var care_accuracy: int = clampi(int(round(float(care_bonus) / 220.0 * 100.0)), 50, 100)
			score += speed_bonus + care_bonus
			var rating: String = "Мух! Идеальный уход!"
			if score < 2120:
				rating = "Блестящий банный мастер!"
			if score < 1960:
				rating = "Уютный пушистый уход!"
			hud_dirty.emit()
			run_finished.emit(score, rating, run_elapsed, care_accuracy)

	# ==========================================================================
	# 16-BIT PIXEL STAGE RENDERING
	# ==========================================================================

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 16.0 or h <= 16.0:
			return

		# 1. Lush 16-bit Bathhouse Clearing Background (440x170 -> exact 2x 880x340!)
		var bg_tex: Texture2D = WashTrepuhArt.get_bg_tex()
		if bg_tex != null:
			draw_texture_rect(bg_tex, Rect2(0.0, 0.0, w, h), false)
		else:
			draw_rect(Rect2(0.0, 0.0, w, h), Color("#38563a"))

		# 2. Living ambient lantern halos, dryer beam glow, water shimmer & fireflies
		_draw_ambient_glows()

		# 3. Stage-specific ground cues (targeting ring, pie coaster, dryer heat beam)
		_draw_stage_underlays()

		# 4. Trepuh / Popushok sprite (with smooth muddy -> soapy -> clean morph!)
		_draw_trepuh_character()

		# 5. Water ripple & foam collar over waist when sitting inside cedar tub (Stages 2 & 3)
		if stage_idx == 2 or stage_idx == 3:
			_draw_tub_water_overlap()

		# 6. Interactive stage props: mud splats/burrs, comb knots, flying berry pie, active tool cursor!
		_draw_stage_overlays()

		# 7. Swirling warm wind ribbons (Stage 4) & particles
		_draw_wind_ribbons()
		_draw_particles()

		# 8. Carved walnut & gold inner bezel
		WashTrepuhArt.draw_inner_bezel(self, w, h)

	func _draw_ambient_glows() -> void:
		var flicker: float = 0.88 + 0.12 * sin(clock * 5.4)
		# Left & Right glowing brass lanterns
		draw_circle(Vector2(134.0, 52.0), 42.0 * flicker, Color("#ffcf68", 0.14))
		draw_circle(Vector2(134.0, 52.0), 22.0 * flicker, Color("#fff0a8", 0.16))
		draw_circle(Vector2(766.0, 48.0), 42.0 * flicker, Color("#ffcf68", 0.14))
		draw_circle(Vector2(766.0, 48.0), 22.0 * flicker, Color("#fff0a8", 0.16))

		# Animated turquoise water shimmer ripples inside cedar tub
		var rip: float = sin(clock * 3.2) * 5.0
		draw_line(Vector2(382.0 + rip, 198.0), Vector2(418.0 + rip, 198.0), Color("#d8fbff", 0.48), 2.0)
		draw_line(Vector2(458.0 - rip, 206.0), Vector2(496.0 - rip, 206.0), Color("#d8fbff", 0.42), 2.0)
		draw_line(Vector2(414.0 + rip * 0.6, 214.0), Vector2(462.0 + rip * 0.6, 214.0), Color("#ffffff", 0.35), 2.0)

		# Gentle woodland fireflies
		for ff: Dictionary in fireflies:
			var fx: float = float(ff.get("x", 0.0)) + cos(clock * float(ff.get("spd", 1.0)) + float(ff.get("phase", 0.0))) * float(ff.get("r", 12.0))
			var fy: float = float(ff.get("y", 0.0)) + sin(clock * float(ff.get("spd", 1.0)) * 1.3 + float(ff.get("phase", 0.0))) * 8.0
			var glow: float = 0.35 + 0.45 * absf(sin(clock * 2.4 + float(ff.get("phase", 0.0))))
			draw_circle(Vector2(fx, fy), 4.0, Color("#ffe882", glow * 0.25))
			draw_rect(Rect2(floorf(fx) - 1.0, floorf(fy) - 1.0, 2.0, 2.0), Color("#fff6c4", glow))

	func _draw_stage_underlays() -> void:
		if stage_idx == 1 and phase == "playing" and not catch_scoop_flying:
			# Aim indicator ring under catching basket
			var aligned: bool = absf(basket_x - trepuh_pos.x) <= 72.0
			var ring_col: Color = Color("#ffe86b", 0.85) if aligned else Color("#f2e4c4", 0.48)
			draw_arc(Vector2(basket_x, CATCH_Y + 44.0), 42.0, 0.0, TAU, 24, ring_col, 2.5 if aligned else 1.5)
			if aligned:
				draw_circle(Vector2(basket_x, CATCH_Y + 44.0), 38.0, Color("#ffe86b", 0.14))

		elif stage_idx == 4 and (phase == "playing" or phase == "transition"):
			# Warm golden dryer light cone pouring down from the brass hood onto Trepuh!
			var in_sweet: bool = dryer_temp >= SWEET_TEMP_MIN and dryer_temp <= SWEET_TEMP_MAX
			var hot: bool = dryer_temp > SWEET_TEMP_MAX
			var cone_alpha: float = 0.28 if dryer_blowing else 0.14
			var cone_col: Color = Color("#ff8a54", cone_alpha) if hot else (Color("#ffe47a", cone_alpha + 0.08) if in_sweet else Color("#ffe29a", cone_alpha))
			var pts := PackedVector2Array([
				DRYER_HOOD_MOUTH + Vector2(-24.0, -4.0),
				DRYER_HOOD_MOUTH + Vector2(24.0, -4.0),
				DRYER_POS + Vector2(68.0, 48.0),
				DRYER_POS + Vector2(-68.0, 48.0),
			])
			draw_colored_polygon(pts, cone_col)

		elif stage_idx == 5:
			# Glowing golden coaster for the steaming pie!
			if not pie_served:
				var pulse: float = 0.5 + 0.5 * sin(clock * 5.0)
				draw_circle(PIE_SERVE_POS + Vector2(0.0, 12.0), 44.0 + pulse * 6.0, Color("#ffe47a", 0.22 + pulse * 0.14))
				draw_arc(PIE_SERVE_POS + Vector2(0.0, 12.0), 42.0 + pulse * 5.0, 0.0, TAU, 24, Color("#fff2a8", 0.85), 2.5)
				draw_circle(PIE_SERVE_POS + Vector2(0.0, 16.0), 34.0, Color("#4a2814", 0.72))
				draw_arc(PIE_SERVE_POS + Vector2(0.0, 16.0), 34.0, 0.0, TAU, 24, Color("#e2b75a", 0.92), 2.0)

	func _get_trepuh_draw_mode() -> String:
		if phase == "celebrating":
			return "hop"
		if phase == "finished" or phase == "transition":
			return "sing"
		if stage_idx <= 1:
			return "dangle" if catch_scoop_flying else "run"
		if stage_idx == 2 or stage_idx == 3:
			return "sing" if trepuh_wiggle > 0.2 else "idle"
		if stage_idx == 4:
			var in_sweet: bool = dryer_temp >= SWEET_TEMP_MIN and dryer_temp <= SWEET_TEMP_MAX
			if in_sweet:
				return "hop" if stage_progress >= 0.45 else "sing"
			return "hop" if dryer_temp > SWEET_TEMP_MAX else "idle"
		return "sing"

	func _draw_trepuh_character() -> void:
		var muddy_tex: Texture2D = WashTrepuhArt.get_muddy_tex()
		var soapy_tex: Texture2D = WashTrepuhArt.get_soapy_tex()
		var clean_tex: Texture2D = WashTrepuhArt.get_clean_tex()

		var puff_mul: float = (1.0 + stage_progress * 0.10) if stage_idx == 4 else 1.0
		var draw_size := Vector2(144.0 * puff_mul, 136.0 * puff_mul)  # Exact 2x integer pixel scale of 72x68!

		# Radiant clean halo in Stage 4 completion & Stage 5!
		if soapy_to_clean_blend >= 0.85:
			var halo_a: float = clampf((soapy_to_clean_blend - 0.85) / 0.15, 0.0, 1.0) * (0.20 + 0.08 * sin(clock * 4.5))
			draw_circle(trepuh_pos, 72.0, Color("#fff2a8", halo_a))

		var rig: Popushok3DAnimator.TurnRig = _trepuh_rig
		if rig == null:
			rig = Popushok3DAnimator.TurnRig.new(_trepuh_species, trepuh_facing)
			_trepuh_rig = rig

		var in_tub: bool = (stage_idx == 2 or stage_idx == 3)
		var want_paws: bool = not in_tub
		var want_shadow: bool = not in_tub
		var alt_px: float = 0.0
		var shadow_y_off: float = 48.0
		if stage_idx <= 1:
			alt_px = maxf(0.0, CATCH_Y - trepuh_pos.y)
			shadow_y_off = 46.0
		elif stage_idx == 4:
			alt_px = maxf(0.0, DRYER_POS.y - trepuh_pos.y)
			shadow_y_off = 52.0
		elif stage_idx == 5:
			alt_px = maxf(0.0, PIE_STAGE_TREPUH_POS.y - trepuh_pos.y)
			shadow_y_off = 52.0

		var draw_mode: String = _get_trepuh_draw_mode()
		var shadow_col := Color(0.08, 0.12, 0.06, 0.28)
		var y_ang: float = wrapf(rig.yaw, -PI, PI)
		var is_front_hemi: bool = cos(y_ang) >= Popushok3DAnimator.FRONT_COS_MIN
		var talking_now: bool = bubble_timer > 0.0

		var base_opts: Dictionary = {
			"draw_wings": true,
			"draw_paws": want_paws,
			"draw_shadow": want_shadow,
			"shadow_y_offset": shadow_y_off,
			"shadow_color": shadow_col,
			"altitude_px": alt_px,
			"modulate": Color.WHITE,
			"flip_y": false,
			"extra_rot": trepuh_rot,
			"is_talking": talking_now,
			"slices": 10,
		}

		if is_front_hemi and soapy_to_clean_blend > 0.01 and soapy_to_clean_blend < 0.99:
			var a_soapy: float = 1.0 - soapy_to_clean_blend
			if soapy_tex != null and a_soapy > 0.01:
				var opts_from: Dictionary = base_opts.duplicate()
				opts_from["modulate"] = Color(1.0, 1.0, 1.0, a_soapy)
				Popushok3DAnimator.draw_popushok_3d(self, soapy_tex, trepuh_pos, draw_size, rig, draw_mode, opts_from)
			if clean_tex != null:
				var opts_to: Dictionary = base_opts.duplicate()
				opts_to["draw_shadow"] = false
				opts_to["modulate"] = Color(1.0, 1.0, 1.0, soapy_to_clean_blend)
				Popushok3DAnimator.draw_popushok_3d(self, clean_tex, trepuh_pos, draw_size, rig, draw_mode, opts_to)
		elif is_front_hemi and soapy_to_clean_blend <= 0.01 and muddy_to_soapy_blend > 0.01 and muddy_to_soapy_blend < 0.99:
			var a_muddy: float = 1.0 - muddy_to_soapy_blend
			if muddy_tex != null and a_muddy > 0.01:
				var opts_from: Dictionary = base_opts.duplicate()
				opts_from["modulate"] = Color(1.0, 1.0, 1.0, a_muddy)
				Popushok3DAnimator.draw_popushok_3d(self, muddy_tex, trepuh_pos, draw_size, rig, draw_mode, opts_from)
			if soapy_tex != null:
				var opts_to: Dictionary = base_opts.duplicate()
				opts_to["draw_shadow"] = false
				opts_to["modulate"] = Color(1.0, 1.0, 1.0, muddy_to_soapy_blend)
				Popushok3DAnimator.draw_popushok_3d(self, soapy_tex, trepuh_pos, draw_size, rig, draw_mode, opts_to)
		else:
			var active_tex: Texture2D = muddy_tex
			if soapy_to_clean_blend >= 0.5:
				active_tex = clean_tex
			elif muddy_to_soapy_blend >= 0.5:
				active_tex = soapy_tex
			Popushok3DAnimator.draw_popushok_3d(self, active_tex, trepuh_pos, draw_size, rig, draw_mode, base_opts)

	func _draw_tub_water_overlap() -> void:
		# Subtle shimmering turquoise water surface + foam collar across lower belly so Trepuh sits IN the tub!
		var wy: float = TUB_CENTER.y + 34.0
		var rip: float = sin(clock * 4.0) * 3.0
		draw_rect(Rect2(TUB_CENTER.x - 62.0, wy, 124.0, 12.0), Color("#7ad4de", 0.36))
		draw_line(Vector2(TUB_CENTER.x - 56.0 + rip, wy + 2.0), Vector2(TUB_CENTER.x + 56.0 + rip, wy + 2.0), Color("#d8fbff", 0.65), 2.0)
		if muddy_to_soapy_blend > 0.15:
			var fa: float = clampf(muddy_to_soapy_blend * 0.88, 0.0, 0.88)
			for i in range(6):
				var fx: float = TUB_CENTER.x - 46.0 + float(i) * 18.4 + sin(clock * 2.5 + float(i)) * 2.0
				var fy: float = wy + 1.0 + cos(clock * 3.1 + float(i)) * 2.0
				draw_circle(Vector2(fx, fy), 7.5, Color("#eaf9ff", fa))
				draw_circle(Vector2(fx - 2.0, fy - 2.0), 3.0, Color("#ffffff", fa))

	func _draw_stage_overlays() -> void:
		# Stage 1: Hovering woven willow catching basket
		if stage_idx == 1 and (phase == "playing" or phase == "transition"):
			var b_tex: Texture2D = WashTrepuhArt.get_tool_tex("basket")
			if b_tex != null:
				var by: float = (CATCH_Y - 78.0 + sin(basket_swoop * PI) * 62.0) if not catch_scoop_flying else (trepuh_pos.y + 18.0)
				var bx: float = basket_x
				var tilt: float = sin(clock * 4.0) * 0.07 + sin(basket_swoop * PI) * 0.25
				draw_set_transform(Vector2(bx, by), tilt, Vector2.ONE)
				draw_texture_rect(b_tex, Rect2(-34.0, -34.0, 68.0, 68.0), false)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Stage 2: 6 clickable/scrubbable mud splats & burrs + foaming soap sponge cursor
		elif stage_idx == 2 and phase == "playing":
			for sp: Dictionary in mud_spots:
				var hp: float = float(sp.get("hp", 0.0))
				if hp <= 0.01:
					continue
				var sx: float = trepuh_pos.x + float(sp.get("dx", 0.0))
				var sy: float = trepuh_pos.y + float(sp.get("dy", 0.0))
				var r: float = float(sp.get("r", 14.0)) * (0.45 + 0.55 * hp)
				var kind: String = str(sp.get("kind", "mud"))
				if kind == "burr":
					draw_circle(Vector2(sx, sy), r * 0.85, Color("#4c4220", 0.95))
					draw_circle(Vector2(sx, sy), r * 0.65, Color("#7a6e38", 0.95))
					for k in range(8):
						var ang: float = float(k) * TAU / 8.0 + float(sp.get("wobble", 0.0))
						draw_line(Vector2(sx, sy), Vector2(sx + cos(ang) * (r + 3.0), sy + sin(ang) * (r + 3.0)), Color("#3b3216", 0.95), 2.0)
				elif kind == "twig":
					draw_line(Vector2(sx - r, sy + 4.0), Vector2(sx + r, sy - 6.0), Color("#4a2a14", 0.95), 4.0)
					draw_line(Vector2(sx - r + 2.0, sy + 3.0), Vector2(sx + r - 2.0, sy - 6.0), Color("#7d4c28", 0.95), 2.0)
					draw_circle(Vector2(sx + r * 0.5, sy - 6.0), 5.0 * hp, Color("#6b8234", 0.95))
				else:
					draw_circle(Vector2(sx, sy), r, Color("#4a301e", 0.92))
					draw_circle(Vector2(sx - 2.0, sy - 2.0), r * 0.72, Color("#6e4930", 0.92))
					draw_circle(Vector2(sx + r * 0.45, sy + r * 0.45), r * 0.36, Color("#563824", 0.90))
				# Pulsing subtle click/scrub highlight ring
				var pulse_r: float = r + 3.0 + sin(clock * 6.0 + float(sp.get("wobble", 0.0))) * 2.0
				draw_arc(Vector2(sx, sy), pulse_r, 0.0, TAU, 16, Color("#fff5c2", 0.55), 1.5)

			var soap_tex: Texture2D = WashTrepuhArt.get_tool_tex("soap")
			if soap_tex != null:
				var spos: Vector2 = cursor_pos if (pointer_inside or key_action_held) else (trepuh_pos + Vector2(68.0, -24.0))
				var scrub_wobble: float = sin(clock * 18.0) * (0.22 if (mouse_down or key_action_held) else 0.05)
				draw_set_transform(spos, scrub_wobble, Vector2.ONE)
				draw_texture_rect(soap_tex, Rect2(-32.0, -32.0, 64.0, 64.0), false)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Stage 3: 5 spiky twigs/knots + shimmering mother-of-pearl comb cursor
		elif stage_idx == 3 and phase == "playing":
			for kn: Dictionary in comb_knots:
				var hp: float = float(kn.get("hp", 0.0))
				if hp <= 0.01:
					continue
				var kx: float = trepuh_pos.x + float(kn.get("dx", 0.0))
				var ky: float = trepuh_pos.y + float(kn.get("dy", 0.0))
				var ang: float = float(kn.get("ang", 0.0))
				var len_k: float = 15.0 * (0.45 + 0.55 * hp)
				var dir := Vector2(cos(ang), sin(ang))
				var perp := Vector2(-dir.y, dir.x)
				# Spiky tangled tuft + twig
				draw_line(Vector2(kx, ky) - dir * len_k, Vector2(kx, ky) + dir * len_k, Color("#4a2d18", 0.96), 4.0)
				draw_line(Vector2(kx, ky) - dir * len_k * 0.85, Vector2(kx, ky) + dir * len_k * 0.85, Color("#8a5a32", 0.96), 2.0)
				draw_line(Vector2(kx, ky), Vector2(kx, ky) + (dir + perp) * (len_k * 0.65), Color("#5c3a20", 0.95), 2.5)
				draw_circle(Vector2(kx, ky), 6.0 * hp, Color("#736634", 0.92))
				draw_arc(Vector2(kx, ky), 12.0 + sin(clock * 6.5) * 2.0, 0.0, TAU, 16, Color("#c8f4ff", 0.72), 1.5)

			var comb_tex: Texture2D = WashTrepuhArt.get_tool_tex("comb")
			if comb_tex != null:
				var cpos: Vector2 = cursor_pos if (pointer_inside or comb_anim_t > 0.01) else (trepuh_pos + Vector2(72.0, -28.0))
				var comb_rot: float = -0.22 + sin(clock * 14.0) * 0.14 * maxf(comb_anim_t, 0.3 if mouse_down else 0.0)
				draw_set_transform(cpos, comb_rot, Vector2.ONE)
				draw_texture_rect(comb_tex, Rect2(-32.0, -32.0, 64.0, 64.0), false)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Stage 4: Cozy oak-and-brass fluff-dryer badge hovering beside gauge when blowing
		elif stage_idx == 4 and phase == "playing":
			var d_tex: Texture2D = WashTrepuhArt.get_tool_tex("dryer")
			if d_tex != null:
				var vib: float = sin(clock * 36.0) * (2.5 if dryer_blowing else 0.0)
				draw_set_transform(Vector2(546.0 + vib, 160.0), 0.18 if dryer_blowing else 0.06, Vector2.ONE)
				draw_texture_rect(d_tex, Rect2(-32.0, -32.0, 64.0, 64.0), false)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Stage 5: Steaming golden berry pie (sitting on coaster -> arcing into Popushok's paws!)
		elif stage_idx == 5 and not pie_eaten:
			var pie_tex: Texture2D = WashTrepuhArt.get_tool_tex("pie")
			if pie_tex != null:
				var ppos: Vector2 = PIE_SERVE_POS
				if pie_served:
					ppos = PIE_SERVE_POS.lerp(trepuh_pos + Vector2(18.0, 18.0), pie_arc_t)
					ppos.y -= sin(pie_arc_t * PI) * 86.0
				else:
					ppos.y += sin(clock * 3.8) * 3.0
				var pscale: float = 1.0 - pie_arc_t * 0.35 if pie_served else (1.06 if cursor_pos.distance_to(PIE_SERVE_POS) <= 56.0 else 1.0)
				draw_set_transform(ppos, sin(pie_arc_t * PI) * -0.25, Vector2(pscale, pscale))
				draw_texture_rect(pie_tex, Rect2(-40.0, -40.0, 80.0, 80.0), false)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _draw_wind_ribbons() -> void:
		for wr: Dictionary in wind_ribbons:
			var t: float = float(wr.get("t", 0.0))
			var x_off: float = float(wr.get("x_off", 0.0))
			var is_hot: bool = bool(wr.get("hot", false))
			var p0 := Vector2(DRYER_HOOD_MOUTH.x + x_off * 0.45, DRYER_HOOD_MOUTH.y + 4.0)
			var p1 := Vector2(DRYER_POS.x + x_off * 1.4, DRYER_POS.y + 28.0)
			var head: Vector2 = p0.lerp(p1, t)
			var tail: Vector2 = p0.lerp(p1, maxf(0.0, t - 0.28))
			var wave: float = sin(t * 10.0 + x_off) * 7.0
			var col: Color = Color("#ff9a68", (1.0 - t) * 0.85) if is_hot else Color("#fff0a6", (1.0 - t) * 0.88)
			draw_line(tail + Vector2(wave, 0.0), head + Vector2(-wave, 0.0), col, 3.0)

	func _draw_particles() -> void:
		for p: Dictionary in particles:
			var age: float = float(p.get("age", 0.0))
			var max_age: float = maxf(0.01, float(p.get("max_age", 0.6)))
			var t: float = clampf(age / max_age, 0.0, 1.0)
			var alpha: float = (1.0 - t) * (p.get("col", Color.WHITE) as Color).a
			var base_col: Color = p.get("col", Color.WHITE) as Color
			var col := Color(base_col.r, base_col.g, base_col.b, alpha)
			var x: float = float(p.get("x", 0.0))
			var y: float = float(p.get("y", 0.0))
			var sz: float = float(p.get("sz", 4.0))
			var kind: String = str(p.get("kind", "star"))

			if kind == "bubble":
				draw_circle(Vector2(x, y), sz, Color(col.r, col.g, col.b, alpha * 0.55))
				draw_arc(Vector2(x, y), sz, 0.0, TAU, 12, Color("#ffffff", alpha * 0.88), 1.5)
				draw_rect(Rect2(x - sz * 0.4, y - sz * 0.4, 2.0, 2.0), Color("#ffffff", alpha))
			elif kind == "heart":
				# Crisp 16-bit pixel heart
				var hsz: float = maxf(2.0, floorf(sz * 0.55))
				draw_rect(Rect2(x - hsz * 1.5, y - hsz, hsz, hsz), col)
				draw_rect(Rect2(x + hsz * 0.5, y - hsz, hsz, hsz), col)
				draw_rect(Rect2(x - hsz * 1.5, y, hsz * 3.0, hsz), col)
				draw_rect(Rect2(x - hsz * 0.5, y + hsz, hsz, hsz), col)
			elif kind == "star":
				# Crisp 4-point pixel sparkle
				var r: float = maxf(2.0, sz * (1.0 - t * 0.35))
				draw_rect(Rect2(x - r, y - 1.0, r * 2.0, 2.0), col)
				draw_rect(Rect2(x - 1.0, y - r, 2.0, r * 2.0), col)
				draw_rect(Rect2(x - 1.0, y - 1.0, 2.0, 2.0), Color("#ffffff", alpha))
			elif kind == "steam":
				draw_circle(Vector2(x, y), sz * (1.0 + t * 0.8), Color(col.r, col.g, col.b, alpha * 0.48))
			else:
				draw_rect(Rect2(floorf(x - sz * 0.5), floorf(y - sz * 0.5), sz, sz), col)


# ==============================================================================
# MODAL CONTROLLER
# ==============================================================================

var _book: PanelContainer
var _record_lbl: Label
var _stage: WashTrepuhStageCanvas
var _step_panels: Array[PanelContainer] = []
var _step_labels: Array[Label] = []
var _step_style_idle: StyleBoxFlat
var _step_style_active: StyleBoxFlat
var _step_style_done: StyleBoxFlat
var _progress_bar: ProgressBar
var _progress_pct_lbl: Label
var _action_btn: Button
var _restart_btn: Button
var _hint_lbl: Label

var _result_overlay: CenterContainer
var _result_title_lbl: Label
var _result_sub_lbl: Label
var _result_reward_lbl: Label
var _result_stats_lbl: Label
var _result_replay_btn: Button

var _session_washed_count: int = 0


func _init() -> void:
	name = "WashTrepuhOverlay"


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()

	if EventBus.has_signal("wash_trepuh_requested") and not EventBus.is_connected("wash_trepuh_requested", open_modal):
		EventBus.connect("wash_trepuh_requested", open_modal)
	if not EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.connect(close_modal)
	if not EventBus.game_loaded.is_connected(_on_state_reset):
		EventBus.game_loaded.connect(_on_state_reset)
	if not EventBus.new_game_started.is_connected(_on_state_reset):
		EventBus.new_game_started.connect(_on_state_reset)


func _exit_tree() -> void:
	if EventBus.has_signal("wash_trepuh_requested") and EventBus.is_connected("wash_trepuh_requested", open_modal):
		EventBus.disconnect("wash_trepuh_requested", open_modal)
	if EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.disconnect(close_modal)
	if EventBus.game_loaded.is_connected(_on_state_reset):
		EventBus.game_loaded.disconnect(_on_state_reset)
	if EventBus.new_game_started.is_connected(_on_state_reset):
		EventBus.new_game_started.disconnect(_on_state_reset)


func _on_state_reset() -> void:
	if _stage != null:
		_stage.reset_to_ready()
	if _result_overlay != null:
		_result_overlay.visible = false
	_refresh_record_badge()
	_refresh_step_strip()
	_refresh_bottom_hud()


func open_modal() -> void:
	var was_open: bool = visible
	visible = true
	if not was_open:
		AudioSystem.play_page_turn()
	if _result_overlay != null:
		_result_overlay.visible = false
	if _stage != null:
		_stage.reset_to_ready()
	_refresh_record_badge()
	_refresh_step_strip()
	_refresh_bottom_hud()
	PopuhovoTheme.sync_modal_lock(get_parent())
	EventBus.ui_modal_changed.emit(true)


func close_modal() -> void:
	if not visible:
		return
	if _stage != null:
		_stage.hold_left = false
		_stage.hold_right = false
		_stage.mouse_down = false
		_stage.key_action_held = false
		_stage.dryer_blowing = false
		_stage.reset_to_ready()
	if _result_overlay != null:
		_result_overlay.visible = false
	visible = false
	AudioSystem.play_ui_click()
	PopuhovoTheme.sync_modal_lock(get_parent())


func _process(delta: float) -> void:
	if not visible or _stage == null:
		return
	_stage.step(delta)
	_refresh_bottom_hud()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton:
		var gmb := event as InputEventMouseButton
		if gmb.button_index == MOUSE_BUTTON_LEFT and not gmb.pressed and _stage != null:
			_stage.mouse_down = false
			if _stage.stage_idx == 4 and not _stage.key_action_held:
				_stage.dryer_blowing = false
		return
	if event is InputEventKey:
		var kev := event as InputEventKey
		if kev.meta_pressed or kev.ctrl_pressed or kev.alt_pressed:
			return
		var phys: Key = kev.physical_keycode
		var logk: Key = kev.keycode
		if kev.pressed and not kev.echo:
			if event.is_action_pressed("toggle_pause") or phys == KEY_ESCAPE or logk == KEY_ESCAPE:
				get_viewport().set_input_as_handled()
				close_modal()
				return
			if event.is_action_pressed("toggle_mute"):
				return

		if _stage != null:
			var is_left: bool = phys == KEY_A or phys == KEY_LEFT or logk == KEY_A or logk == KEY_LEFT
			var is_right: bool = phys == KEY_D or phys == KEY_RIGHT or logk == KEY_D or logk == KEY_RIGHT
			var is_space: bool = phys == KEY_SPACE or logk == KEY_SPACE
			var is_enter: bool = phys == KEY_ENTER or phys == KEY_KP_ENTER or logk == KEY_ENTER or logk == KEY_KP_ENTER

			if is_left:
				_stage.hold_left = kev.pressed
				if kev.pressed and not kev.echo and _stage.phase == "playing" and _stage.stage_idx == 3:
					_stage._comb_auto_stroke(-1.0)
				get_viewport().set_input_as_handled()
				return
			if is_right:
				_stage.hold_right = kev.pressed
				if kev.pressed and not kev.echo and _stage.phase == "playing" and _stage.stage_idx == 3:
					_stage._comb_auto_stroke(1.0)
				get_viewport().set_input_as_handled()
				return
			if is_space:
				_stage.key_action_held = kev.pressed
				if kev.pressed and not kev.echo:
					if _stage.phase == "finished":
						_on_replay_pressed()
					else:
						_stage.trigger_primary_action()
				elif not kev.pressed:
					if _stage.stage_idx == 4 and not _stage.mouse_down:
						_stage.dryer_blowing = false
				get_viewport().set_input_as_handled()
				return
			if is_enter and kev.pressed and not kev.echo:
				if _stage.phase == "ready" or _stage.phase == "finished":
					_on_replay_pressed()
				elif _stage.phase == "playing":
					_stage.trigger_primary_action()
				get_viewport().set_input_as_handled()
				return

		# Swallow all other gameplay hotkeys while modal is open
		get_viewport().set_input_as_handled()


# ==============================================================================
# UI CONSTRUCTION (980x600 Carved Storybook Modal + 880x340 Pixel Stage)
# ==============================================================================

func _build_ui() -> void:
	var scrim := ColorRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.09, 0.05, 0.06, 0.64)
	add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_book = PanelContainer.new()
	_book.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_book.custom_minimum_size = PANEL_SIZE
	_book.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(30, 24))
	center.add_child(_book)

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 6)
	_book.add_child(root_vbox)

	# ── 1. Top Header Row ──
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	root_vbox.add_child(hdr)

	var ico := TextureRect.new()
	ico.texture = WashTrepuhArt.get_tool_tex("soap")
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.custom_minimum_size = Vector2(32, 32)
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(ico)

	var title_lbl := PopuhovoTheme.make_label(
		"Отмой трепуха! · Банный уход Попухово",
		19,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(title_lbl)

	# Best Score / Washed Count Pill
	var rec_pill := PanelContainer.new()
	rec_pill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rec_pill.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 5))
	rec_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(rec_pill)

	var rec_row := HBoxContainer.new()
	rec_row.add_theme_constant_override("separation", 6)
	rec_pill.add_child(rec_row)

	var trophy_ico := TextureRect.new()
	trophy_ico.texture = TEX_STAR_TROPHY
	trophy_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	trophy_ico.custom_minimum_size = Vector2(18, 18)
	trophy_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	trophy_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	trophy_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rec_row.add_child(trophy_ico)

	_record_lbl = PopuhovoTheme.make_label("Рекорд: 0 · Отмыто: 0", 13, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	rec_row.add_child(_record_lbl)

	var close_btn := _make_compact_btn("✕ [Esc]", Vector2(82, 34), 13)
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(close_modal)
	hdr.add_child(close_btn)

	# ── 2. 5-Step Progress Indicator Strip ──
	_init_step_styles()
	var strip_panel := PanelContainer.new()
	strip_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	strip_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(10, 5))
	root_vbox.add_child(strip_panel)

	var strip_row := HBoxContainer.new()
	strip_row.add_theme_constant_override("separation", 5)
	strip_row.alignment = BoxContainer.ALIGNMENT_CENTER
	strip_panel.add_child(strip_row)

	_step_panels.clear()
	_step_labels.clear()
	for i in range(STEP_META.size()):
		var meta: Dictionary = STEP_META[i]
		var sp := PanelContainer.new()
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sp.add_theme_stylebox_override("panel", _step_style_idle)
		strip_row.add_child(sp)
		_step_panels.append(sp)

		var sh := HBoxContainer.new()
		sh.alignment = BoxContainer.ALIGNMENT_CENTER
		sh.add_theme_constant_override("separation", 5)
		sp.add_child(sh)

		var t_ico := TextureRect.new()
		t_ico.texture = WashTrepuhArt.get_tool_tex(str(meta.get("tool", "soap")))
		t_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		t_ico.custom_minimum_size = Vector2(20, 20)
		t_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sh.add_child(t_ico)

		var sl := PopuhovoTheme.make_label(str(meta.get("short", "")), 12, Color("#dfd2b6"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
		sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sh.add_child(sl)
		_step_labels.append(sl)

		if i < STEP_META.size() - 1:
			var arr := PopuhovoTheme.make_label("→", 13, Color("#c8973a"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
			arr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			strip_row.add_child(arr)

	# ── 3. Carved Walnut Bezel + 880x340 Pixel Stage ──
	var stage_center := CenterContainer.new()
	stage_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(stage_center)

	var stage_bezel := PanelContainer.new()
	stage_bezel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stage_bezel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(10, 8))
	stage_center.add_child(stage_bezel)

	var stage_stack := Control.new()
	stage_stack.custom_minimum_size = STAGE_SIZE
	stage_stack.size = STAGE_SIZE
	stage_bezel.add_child(stage_stack)

	_stage = WashTrepuhStageCanvas.new()
	_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stage.run_started.connect(_on_run_started)
	_stage.stage_changed.connect(_on_stage_changed)
	_stage.run_finished.connect(_on_run_finished)
	_stage.hud_dirty.connect(_refresh_bottom_hud)
	stage_stack.add_child(_stage)

	# Result Overlay Card (hidden until Stage 5 pie finale finishes)
	_result_overlay = CenterContainer.new()
	_result_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_result_overlay.visible = false
	_result_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	stage_stack.add_child(_result_overlay)

	var res_card := PanelContainer.new()
	res_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	res_card.custom_minimum_size = Vector2(564.0, 224.0)
	res_card.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(22, 16))
	_result_overlay.add_child(res_card)

	var res_vb := VBoxContainer.new()
	res_vb.add_theme_constant_override("separation", 8)
	res_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	res_card.add_child(res_vb)

	_result_title_lbl = PopuhovoTheme.make_label("★ Мух! Идеальный уход! ★", 20, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, true)
	_result_title_lbl.add_theme_color_override("font_outline_color", Color(0.14, 0.06, 0.02, 0.95))
	_result_title_lbl.add_theme_constant_override("outline_size", 2)
	res_vb.add_child(_result_title_lbl)

	_result_sub_lbl = PopuhovoTheme.make_label("", 14, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_CENTER, false, false)
	_result_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	res_vb.add_child(_result_sub_lbl)

	var rew_row := HBoxContainer.new()
	rew_row.alignment = BoxContainer.ALIGNMENT_CENTER
	rew_row.add_theme_constant_override("separation", 8)
	res_vb.add_child(rew_row)

	var rew_ico := TextureRect.new()
	rew_ico.texture = TEX_RAINBOW_BTN
	rew_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rew_ico.custom_minimum_size = Vector2(20, 20)
	rew_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rew_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rew_row.add_child(rew_ico)

	_result_reward_lbl = PopuhovoTheme.make_label("", 14, Color("#ffe88a"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	rew_row.add_child(_result_reward_lbl)

	_result_stats_lbl = PopuhovoTheme.make_label("", 13, Color("#d9d0bd"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	res_vb.add_child(_result_stats_lbl)

	var res_btns := HBoxContainer.new()
	res_btns.alignment = BoxContainer.ALIGNMENT_CENTER
	res_btns.add_theme_constant_override("separation", 12)
	res_vb.add_child(res_btns)

	_result_replay_btn = _make_compact_btn("Отмыть ещё!", Vector2(180, 38), 15)
	_result_replay_btn.pressed.connect(_on_replay_pressed)
	res_btns.add_child(_result_replay_btn)

	var res_close_btn := _make_compact_btn("Закрыть [Esc]", Vector2(146, 38), 14)
	res_close_btn.pressed.connect(close_modal)
	res_btns.add_child(res_close_btn)

	# ── 4. Bottom Stage Progress Bar + Interactive Action Bar & Cozy Instructions ──
	var bottom_panel := PanelContainer.new()
	bottom_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bottom_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 7))
	root_vbox.add_child(bottom_panel)

	var bot_vbox := VBoxContainer.new()
	bot_vbox.add_theme_constant_override("separation", 6)
	bottom_panel.add_child(bot_vbox)

	# Row A: Stage Progress Meter + Cozy Dynamic Instruction
	var meter_row := HBoxContainer.new()
	meter_row.add_theme_constant_override("separation", 10)
	bot_vbox.add_child(meter_row)

	var prog_lbl := PopuhovoTheme.make_label("Прогресс этапа:", 13, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	prog_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	meter_row.add_child(prog_lbl)

	_progress_bar = ProgressBar.new()
	_progress_bar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_progress_bar.custom_minimum_size = Vector2(210, 18)
	_progress_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_progress_bar.min_value = 0.0
	_progress_bar.max_value = 100.0
	_progress_bar.value = 0.0
	_progress_bar.show_percentage = false
	var bar_styles: Dictionary = PopuhovoTheme.make_bar_styles("ui_bar_crown.png")
	var bg_st: StyleBoxTexture = bar_styles.get("bg", null) as StyleBoxTexture
	var fill_st: StyleBoxTexture = bar_styles.get("fill", null) as StyleBoxTexture
	if bg_st != null:
		_progress_bar.add_theme_stylebox_override("background", bg_st)
	if fill_st != null:
		_progress_bar.add_theme_stylebox_override("fill", fill_st)
	meter_row.add_child(_progress_bar)

	_progress_pct_lbl = PopuhovoTheme.make_label("0%", 13, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_progress_pct_lbl.custom_minimum_size = Vector2(40, 0)
	_progress_pct_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	meter_row.add_child(_progress_pct_lbl)

	_hint_lbl = PopuhovoTheme.make_label(
		"Нажми «Начать!» или [Space], чтобы поймать озорного трепуха и устроить ему банный день!",
		12,
		Color("#f4e8ca"),
		HORIZONTAL_ALIGNMENT_RIGHT,
		false,
		false
	)
	_hint_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hint_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint_lbl.max_lines_visible = 2
	_hint_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_hint_lbl.add_theme_constant_override("line_spacing", -2)
	meter_row.add_child(_hint_lbl)

	# Row B: Interactive Tactile Action Button + Restart Button + Keybind Guide
	var act_row := HBoxContainer.new()
	act_row.add_theme_constant_override("separation", 10)
	bot_vbox.add_child(act_row)

	_action_btn = _make_compact_btn("▶ Начать! [Space / Клик]", Vector2(280, 36), 14)
	_action_btn.button_down.connect(_on_action_btn_down)
	_action_btn.button_up.connect(_on_action_btn_up)
	act_row.add_child(_action_btn)

	_restart_btn = _make_compact_btn("← Заново", Vector2(120, 36), 13)
	_restart_btn.pressed.connect(_on_replay_pressed)
	act_row.add_child(_restart_btn)

	var keys_lbl := PopuhovoTheme.make_label(
		"Мышь (движение / натирание / удержание) или [A/D] + [Space] · [Esc] выход",
		12,
		Color("#d6c5a3"),
		HORIZONTAL_ALIGNMENT_RIGHT,
		false,
		true
	)
	keys_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	keys_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	act_row.add_child(keys_lbl)


func _init_step_styles() -> void:
	_step_style_idle = StyleBoxFlat.new()
	_step_style_idle.bg_color = Color(0.16, 0.09, 0.05, 0.72)
	_step_style_idle.border_color = Color(0.45, 0.30, 0.16, 0.75)
	_step_style_idle.set_border_width_all(1)
	_step_style_idle.set_corner_radius_all(5)
	_step_style_idle.content_margin_left = 6
	_step_style_idle.content_margin_right = 6
	_step_style_idle.content_margin_top = 3
	_step_style_idle.content_margin_bottom = 3

	_step_style_active = StyleBoxFlat.new()
	_step_style_active.bg_color = Color(0.36, 0.21, 0.08, 0.96)
	_step_style_active.border_color = Color("#f4cb58")
	_step_style_active.set_border_width_all(2)
	_step_style_active.set_corner_radius_all(5)
	_step_style_active.content_margin_left = 6
	_step_style_active.content_margin_right = 6
	_step_style_active.content_margin_top = 3
	_step_style_active.content_margin_bottom = 3

	_step_style_done = StyleBoxFlat.new()
	_step_style_done.bg_color = Color(0.17, 0.26, 0.14, 0.88)
	_step_style_done.border_color = Color("#8cd47e")
	_step_style_done.set_border_width_all(1)
	_step_style_done.set_corner_radius_all(5)
	_step_style_done.content_margin_left = 6
	_step_style_done.content_margin_right = 6
	_step_style_done.content_margin_top = 3
	_step_style_done.content_margin_bottom = 3


func _make_compact_btn(text: String, min_size: Vector2 = Vector2(120, 36), font_size: int = 14) -> Button:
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
	btn.add_theme_color_override("font_disabled_color", Color(0.36, 0.25, 0.16, 0.78))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.86, 0.45))
	btn.add_theme_constant_override("outline_size", 1)
	btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_button_style("ui_btn_compact_normal.png", 14, 7, true))
	btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_button_style("ui_btn_compact_hover.png", 14, 7, true))
	var p_st := PopuhovoTheme.make_button_style("ui_btn_compact_pressed.png", 14, 7, true)
	p_st.content_margin_top += 1
	p_st.content_margin_bottom = maxf(7.0, p_st.content_margin_bottom - 1.0)
	btn.add_theme_stylebox_override("pressed", p_st)
	btn.add_theme_stylebox_override("disabled", PopuhovoTheme.make_button_style("ui_btn_compact_disabled.png", 14, 7, true))
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())
	return btn


# ==============================================================================
# ACTIONS, PROGRESSION & REWARDS
# ==============================================================================

func _on_action_btn_down() -> void:
	if _stage == null:
		return
	if _stage.phase == "finished":
		_on_replay_pressed()
		return
	if _stage.stage_idx == 4 and _stage.phase == "playing":
		_stage.key_action_held = true
		_stage.dryer_blowing = true
	else:
		_stage.trigger_primary_action()


func _on_action_btn_up() -> void:
	if _stage == null:
		return
	if _stage.stage_idx == 4:
		_stage.key_action_held = false
		if not _stage.mouse_down:
			_stage.dryer_blowing = false


func _on_replay_pressed() -> void:
	if _result_overlay != null:
		_result_overlay.visible = false
	if _stage != null:
		_stage.start_game()


func _on_run_started() -> void:
	if _result_overlay != null:
		_result_overlay.visible = false
	_refresh_step_strip()
	_refresh_bottom_hud()


func _on_stage_changed(_new_stage: int) -> void:
	_refresh_step_strip()
	_refresh_bottom_hud()


func _on_run_finished(final_score: int, rating_title: String, elapsed_sec: float, care_accuracy: int) -> void:
	_session_washed_count += 1

	var is_new_best: bool = false
	var first_milestone: bool = false
	if FluffSystem.has_method("add_rainbow_buttons"):
		FluffSystem.add_rainbow_buttons(3)
	if FluffSystem.has_method("change_fluffiness"):
		FluffSystem.change_fluffiness(12)
	if FluffSystem.has_method("record_minigame_score"):
		is_new_best = bool(FluffSystem.record_minigame_score("wash_trepuh", final_score))
	if FluffSystem.has_method("award_crown_milestone"):
		first_milestone = bool(FluffSystem.award_crown_milestone("minigame_wash_trepuh_first", 2))

	var best_sc: int = _get_best_score()
	var toast_txt: String = "Отмыли трепуха! +3 радужные пуговки · +12 пушёности · Счёт: %d" % final_score
	if first_milestone:
		toast_txt += " · +2% к Золотой Короне!"
	EventBus.toast_message.emit(toast_txt)

	_result_title_lbl.text = "★ %s ★" % rating_title
	_result_title_lbl.add_theme_color_override("font_color", Color("#ffe86b") if final_score >= 2120 else Color("#c8f5b8"))
	_result_sub_lbl.text = "«Пиии! Я снова пушистый и сытый! Спасибо!» — сияющий попушок радостно мурлычет после тёплой бани и ягодного пирога!"
	var rew_txt: String = "+3 радужные пуговки · +12 пушёности"
	if first_milestone:
		rew_txt += " · +2% к Короне (первая победа!)"
	_result_reward_lbl.text = rew_txt
	var best_tag: String = " ★ Новый рекорд!" if is_new_best else ""
	_result_stats_lbl.text = "Счёт: %d · Рекорд: %d%s · Время: %.1fс · Бережность: %d%%" % [
		final_score,
		best_sc,
		best_tag,
		elapsed_sec,
		care_accuracy,
	]

	if _result_overlay != null:
		_result_overlay.visible = true
	_refresh_record_badge()
	_refresh_step_strip()
	_refresh_bottom_hud()


func _get_best_score() -> int:
	if FluffSystem != null and FluffSystem.minigame_best_scores is Dictionary:
		return int(FluffSystem.minigame_best_scores.get("wash_trepuh", 0))
	return 0


func _refresh_record_badge() -> void:
	if _record_lbl != null:
		_record_lbl.text = "Рекорд: %d · Отмыто: %d" % [_get_best_score(), _session_washed_count]


func _refresh_step_strip() -> void:
	if _stage == null:
		return
	var cur: int = _stage.stage_idx
	var all_done: bool = _stage.phase == "finished" or _stage.phase == "celebrating"
	for i in range(_step_panels.size()):
		var step_num: int = i + 1
		var panel: PanelContainer = _step_panels[i]
		var lbl: Label = _step_labels[i]
		var base_txt: String = str(STEP_META[i].get("short", ""))
		if all_done or step_num < cur:
			panel.add_theme_stylebox_override("panel", _step_style_done)
			lbl.text = "✓ " + base_txt
			lbl.add_theme_color_override("font_color", Color("#c6f5ba"))
		elif step_num == cur and _stage.phase != "ready":
			panel.add_theme_stylebox_override("panel", _step_style_active)
			lbl.text = "★ " + base_txt
			lbl.add_theme_color_override("font_color", Color("#ffec94"))
		else:
			panel.add_theme_stylebox_override("panel", _step_style_idle)
			lbl.text = base_txt
			lbl.add_theme_color_override("font_color", Color("#cbbca0"))


func _refresh_bottom_hud() -> void:
	if _stage == null:
		return
	var pct: int = clampi(int(round(_stage.stage_progress * 100.0)), 0, 100)
	if _progress_bar != null:
		_progress_bar.value = float(pct)
	if _progress_pct_lbl != null:
		_progress_pct_lbl.text = "%d%%" % pct

	if _action_btn == null or _hint_lbl == null:
		return

	if _stage.phase == "ready":
		_action_btn.text = "▶ Начать! [Space / Клик]"
		_action_btn.disabled = false
		_hint_lbl.text = "Проведи озорного трепуха через 5 уютных этапов банного ухода!"
		return
	if _stage.phase == "finished":
		_action_btn.text = "Отмыть ещё! [Space]"
		_action_btn.disabled = false
		_hint_lbl.text = "Попушок чистый, пушистый и сытый! Хочешь побить рекорд?"
		return
	if _stage.phase == "transition" or _stage.phase == "celebrating":
		_action_btn.text = "★ Отлично! ★"
		_action_btn.disabled = true
		_hint_lbl.text = "Переходим к следующему этапу заботы..."
		return

	_action_btn.disabled = false
	match _stage.stage_idx:
		1:
			_action_btn.text = "Поймать корзинкой! [Space]"
			_hint_lbl.text = "Наведи корзинку мышкой или [A/D] на трепуха и кликни / нажми [Space] (2 раза)!"
		2:
			_action_btn.text = "Намылить пенкой! [Space]"
			_hint_lbl.text = "Три мышкой по грязным пятнышкам и репейникам (или нажимай [Space]) до 100%!"
		3:
			_action_btn.text = "Вычесать гребнем! [A/D / Space]"
			_hint_lbl.text = "Проводи гребнем влево-вправо по 5 узелкам (или жми [A/D] / [Space])!"
		4:
			_action_btn.text = "Дуть тёплым ветерком! [Зажми]"
			_hint_lbl.text = "Зажимай и отпускай [Клик / Space], чтобы держать стрелку в золотом тепле (38–72)!"
		5:
			_action_btn.text = "Угостить ягодным пирогом! [Space]"
			_hint_lbl.text = "Кликни по горячему ягодному пирогу (или нажми [Space]) — заслуженная награда!"
