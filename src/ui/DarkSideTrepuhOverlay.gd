class_name DarkSideTrepuhOverlay
extends Control

## «На тёмной стороне! · Один вечер глазами трепуха»
## Cozy humorous 16-bit playable flip-chapter where you play as a cheeky grumpy Trepuh in Trepuhovo:
## snatch sweet berries, tumble-dash («Фыр-перекат!») past shimmering soap bubbles from Solar &
## Midnight Popuh, and end in a joyful «Мыльный обнимаш!» and berry-pie reconciliation!

const PANEL_SIZE := Vector2(980.0, 600.0)
const STAGE_SIZE := Vector2(880.0, 340.0)

const ROUND_DURATION := 30.0
const MAX_SOAP_HITS := 3
const DASH_DURATION := 0.34
const DASH_COOLDOWN := 1.6
const GRACE_DURATION := 1.1
const STREAK_WINDOW := 3.6
const FINALE_HUG_DURATION := 2.05

const GLADE_MIN_X := 70.0
const GLADE_MAX_X := 810.0
const GLADE_MIN_Y := 78.0
const GLADE_MAX_Y := 286.0

const SOLAR_PATROL_X := 58.0
const MIDNIGHT_PATROL_X := 822.0

# 16-Bit Pixel Art Paths (runtime-loaded safely with Image.load_from_file fallback)
const PATH_DARKSIDE_BG := "res://assets/original/ui/minigame_darkside_bg.png"
const PATH_TREPUH_PLAYER := "res://assets/original/ui/darkside_trepuh_player.png"
const PATH_TREPUH_CLEAN := "res://assets/original/ui/wash_trepuh_clean.png"
const PATH_SOLAR_PATROL := "res://assets/original/ui/darkside_solar_patrol.png"
const PATH_MIDNIGHT_PATROL := "res://assets/original/ui/darkside_midnight_patrol.png"
const PATH_SOAP_BUBBLE := "res://assets/original/ui/darkside_soap_bubble.png"
const PATH_BERRY_STASH := "res://assets/original/ui/darkside_berry_stash.png"

const TEX_RAINBOW_BTN: Texture2D = preload("res://assets/original/icons/icon_rainbow_button.png")
const TEX_STAR_TROPHY: Texture2D = preload("res://assets/original/icons/icon_star_trophy.png")
const TEX_BERRY_PIE: Texture2D = preload("res://assets/original/icons/dish_berry_pie.png")
const TEX_STRAWBERRY: Texture2D = preload("res://assets/original/icons/berry_strawberry.png")
const TEX_CLEAN_POPUSHOK: Texture2D = preload("res://assets/original/ui/portrait_player_baby.png")
const TEX_CLEAN_GOLD_POPUSHOK: Texture2D = preload("res://assets/original/ui/portrait_player_gold.png")

const INTRO_TEXT := "Вредный трепушок пробрался в терновник за сладкими ягодками! Убегай от мыльных пузырей Солнечного и Полуночного, делай [Space] «Фыр-перекат!» и натаскай как можно больше вкусняшек... пока тебя всё равно не отмоют и не обнимут!"

const DASH_QUOTES: Array[String] = [
	"Фыр-фыр! Не поймаете!",
	"Перекат-уворот! Хи-хи!",
	"Мимо! Я слишком юркий!",
	"Шурх в клевер — и след простыл!",
]

const BERRY_QUOTES: Array[String] = [
	"Хи-хи, клубничка моя!",
	"Ещё чернички в тайник!",
	"Сладенько! Никому не отдам!",
	"Какая спелая горсточка!",
	"Всё в лапки — и бегом дальше!",
]

const HIT_QUOTES: Array[String] = [
	"Ай! Пенка в нос попала!",
	"Фыр-апчхи! Я же блестеть начал!",
	"Ой-ой, только не мятный шампунь!",
]

const SOLAR_PATROL_QUOTES: Array[String] = [
	"Стой, чумазик, пора в ванночку!",
	"За помывку дадим брусничный пирог!",
	"Тёплая пенка уже летит, пушистик!",
	"Носик в клубнике — сейчас умоем!",
]

const MIDNIGHT_PATROL_QUOTES: Array[String] = [
	"От нас не убежишь, пушистик!",
	"Лунный пузырь несёт мягкий уют!",
	"После ванны — звёздный чай и пирог!",
	"Пушистая пена догонит любого шалуна!",
]


# ==============================================================================
# SHARED 16-BIT ART, TEXTURE CACHE & WALNUT-GOLD PLAQUE HELPERS
# ==============================================================================

class DarkSideArt extends RefCounted:
	static var _cache: Dictionary = {}

	static func load_texture_safe(path: String, fallback_tex: Texture2D = null) -> Texture2D:
		if not path.is_empty():
			if _cache.has(path):
				var cached: Texture2D = _cache.get(path, null) as Texture2D
				if cached != null:
					return cached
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
		return load_texture_safe(PATH_DARKSIDE_BG)

	static func get_trepuh_tex() -> Texture2D:
		return load_texture_safe(PATH_TREPUH_PLAYER)

	static func get_clean_trepuh_tex() -> Texture2D:
		return load_texture_safe(PATH_TREPUH_CLEAN, TEX_CLEAN_POPUSHOK)

	static func get_solar_tex() -> Texture2D:
		return load_texture_safe(PATH_SOLAR_PATROL)

	static func get_midnight_tex() -> Texture2D:
		return load_texture_safe(PATH_MIDNIGHT_PATROL)

	static func get_bubble_tex() -> Texture2D:
		return load_texture_safe(PATH_SOAP_BUBBLE)

	static func get_berry_stash_tex() -> Texture2D:
		return load_texture_safe(PATH_BERRY_STASH, TEX_STRAWBERRY)

	static func draw_walnut_plaque(
		ci: CanvasItem,
		rect: Rect2,
		fill_col: Color = Color(0.220, 0.132, 0.082, 0.92),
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
		ci.draw_rect(Rect2(x, y + 2.0, rw, rh), Color(0.06, 0.03, 0.05, 0.42 * a))
		ci.draw_rect(r, Color(fill_col.r, fill_col.g, fill_col.b, fill_col.a * a))
		ci.draw_rect(Rect2(x + 3.0, y + 3.0, maxf(1.0, rw - 6.0), 2.0), Color(1.0, 0.93, 0.74, 0.18 * a))
		ci.draw_rect(Rect2(x + 3.0, y + rh - 5.0, maxf(1.0, rw - 6.0), 2.0), Color(0.08, 0.04, 0.03, 0.26 * a))
		ci.draw_rect(r, Color(0.21, 0.11, 0.06, 0.98 * a), false, 2.0)
		ci.draw_rect(Rect2(x + 2.0, y + 2.0, maxf(2.0, rw - 4.0), maxf(2.0, rh - 4.0)), Color(gold_col.r, gold_col.g, gold_col.b, gold_col.a * a), false, 1.5)
		var stud_col := Color(minf(1.0, gold_col.r + 0.14), minf(1.0, gold_col.g + 0.14), minf(1.0, gold_col.b + 0.12), 0.98 * a)
		var stud_sh := Color(0.16, 0.08, 0.04, 0.72 * a)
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
		ci.draw_rect(Rect2(1.5, 1.5, w - 3.0, h - 3.0), Color("#361f12", 0.95), false, 3.0)
		ci.draw_rect(Rect2(4.0, 4.0, w - 8.0, h - 8.0), Color("#c9983c", 0.62), false, 1.0)
		var stud_col := Color("#e4ba5e", 0.90)
		for cp: Vector2 in [
			Vector2(4.0, 4.0),
			Vector2(w - 7.0, 4.0),
			Vector2(4.0, h - 7.0),
			Vector2(w - 7.0, h - 7.0),
		]:
			ci.draw_rect(Rect2(cp.x, cp.y, 3.0, 3.0), stud_col)


# ==============================================================================
# CRISP LINEAR CYRILLIC TEXT LAYER FOR THE TREPUHOVO STAGE
# ==============================================================================

class DarkSideStageTextLayer extends Control:
	var owner_stage: Control

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		set_anchors_preset(Control.PRESET_FULL_RECT)

	func _draw_pill(rect: Rect2, fill_col: Color, border_col: Color, txt: String, font: Font, fsz: int, text_col: Color) -> void:
		DarkSideArt.draw_walnut_plaque(self, rect, fill_col, border_col, 1.0)
		var base_y: float = rect.position.y + rect.size.y * 0.5 + float(fsz) * 0.34
		draw_string(font, Vector2(rect.position.x + 7.0, base_y + 1.0), txt, HORIZONTAL_ALIGNMENT_CENTER, maxf(10.0, rect.size.x - 14.0), fsz, Color(0.05, 0.02, 0.04, 0.85))
		draw_string(font, Vector2(rect.position.x + 6.0, base_y), txt, HORIZONTAL_ALIGNMENT_CENTER, maxf(10.0, rect.size.x - 14.0), fsz, text_col)

	func _draw_speech_bubble(anchor: Vector2, text: String, alpha: float, fill_col: Color, rim_col: Color, txt_col: Color) -> void:
		if text.is_empty() or alpha <= 0.02:
			return
		var b_font: Font = PopuhovoTheme.get_body_font()
		if b_font == null:
			b_font = PopuhovoTheme.get_bold_font()
		if b_font == null:
			return
		var w: float = size.x
		var h: float = size.y
		var bw: float = clampf(float(text.length()) * 7.4 + 26.0, 152.0, 336.0)
		var bh: float = 29.0
		var bx: float = clampf(anchor.x - bw * 0.5, 12.0, w - bw - 12.0)
		var by: float = clampf(anchor.y - bh - (1.0 - alpha) * 8.0, 46.0, h - bh - 12.0)
		var brect := Rect2(bx, by, bw, bh)
		DarkSideArt.draw_walnut_plaque(self, brect, fill_col, rim_col, alpha)
		draw_string(
			b_font,
			Vector2(brect.position.x + 8.0, brect.position.y + 19.5),
			text,
			HORIZONTAL_ALIGNMENT_CENTER,
			bw - 16.0,
			13,
			Color(txt_col.r, txt_col.g, txt_col.b, alpha)
		)

	func _draw() -> void:
		if owner_stage == null:
			return
		var st := owner_stage as DarkSideStageCanvas
		if st == null:
			return
		var w: float = size.x
		var h: float = size.y
		if w <= 16.0 or h <= 16.0:
			return
		var bold_font: Font = PopuhovoTheme.get_bold_font()
		if bold_font == null:
			return

		var plaque_bg := Color(0.225, 0.130, 0.075, 0.92)
		var gold_trim := Color("#e0b248")
		var bubble_trim := Color("#88e0ff")

		# Top-Left Walnut-Gold Plaque: «Ягодки: X» (+ subtle score / streak)
		var left_rect := Rect2(12.0, 10.0, 214.0, 32.0)
		var left_txt: String = "Ягодки: %d · ★%d" % [st.berries_collected, st.score]
		if st.streak >= 2 and st.phase == "playing":
			left_txt = "Ягодки: %d · ×%d ★%d" % [st.berries_collected, st.streak, st.score]
		_draw_pill(left_rect, plaque_bg, gold_trim, left_txt, bold_font, 14, Color("#ffe9a6"))

		# Top-Center Walnut-Gold Plaque: «Время: XXс» with twilight progress track
		var sec_left: int = clampi(int(ceil(st.time_remaining)), 0, int(ROUND_DURATION))
		var mid_w: float = 258.0
		var mid_rect := Rect2((w - mid_w) * 0.5, 10.0, mid_w, 32.0)
		var time_ratio: float = clampf(st.time_remaining / ROUND_DURATION, 0.0, 1.0)
		var time_trim: Color = Color("#f2c85c") if sec_left <= 6 else gold_trim
		DarkSideArt.draw_walnut_plaque(self, mid_rect, plaque_bg, time_trim, 1.0)
		var time_lbl: String = "Время: %dс" % sec_left
		draw_string(bold_font, Vector2(mid_rect.position.x + 10.0, mid_rect.position.y + 21.0), time_lbl, HORIZONTAL_ALIGNMENT_LEFT, 96.0, 14, Color("#fff3cf"))
		var track_x: float = mid_rect.position.x + 106.0
		var track_w: float = mid_w - 120.0
		var track_y: float = mid_rect.position.y + 12.5
		draw_rect(Rect2(track_x, track_y, track_w, 7.0), Color(0.08, 0.05, 0.11, 0.92))
		var fill_w: float = track_w * time_ratio
		if fill_w > 1.0:
			var bar_col: Color = Color("#92e6ff") if sec_left <= 6 else Color("#f0be4a")
			draw_rect(Rect2(track_x + 1.0, track_y + 1.0, maxf(1.0, fill_w - 2.0), 5.0), bar_col)
			draw_rect(Rect2(track_x + 1.0, track_y + 1.0, maxf(1.0, fill_w - 2.0), 2.0), Color(1.0, 0.98, 0.85, 0.65))
		draw_rect(Rect2(track_x, track_y, track_w, 7.0), Color("#c9983a", 0.78), false, 1.0)

		# Top-Right Walnut-Gold Plaque: «Чистота: X/3 мыльных пузыря»
		var right_w: float = 264.0
		var right_rect := Rect2(w - right_w - 12.0, 10.0, right_w, 32.0)
		var clean_txt: String = "Чистота: %d/3 мыльных пузыря" % st.soap_hits
		var right_border: Color = Color("#ff9ce2") if st.soap_hits >= 3 else (bubble_trim if st.soap_hits >= 1 else gold_trim)
		var right_col: Color = Color("#ffd4f5") if st.soap_hits >= 3 else (Color("#b8f2ff") if st.soap_hits >= 1 else Color("#d9f5c4"))
		_draw_pill(right_rect, plaque_bg, right_border, clean_txt, bold_font, 14, right_col)

		# Patrol Name Tags during intro/playing (tiny subtle carved labels)
		if st.phase == "intro" or st.phase == "playing":
			draw_string(bold_font, Vector2(st.solar_pos.x - 52.0, st.solar_pos.y + 49.0), "Солнечный", HORIZONTAL_ALIGNMENT_CENTER, 104.0, 11, Color(0.08, 0.04, 0.04, 0.88))
			draw_string(bold_font, Vector2(st.solar_pos.x - 53.0, st.solar_pos.y + 48.0), "Солнечный", HORIZONTAL_ALIGNMENT_CENTER, 104.0, 11, Color("#ffe894", 0.94))
			draw_string(bold_font, Vector2(st.midnight_pos.x - 56.0, st.midnight_pos.y + 49.0), "Полуночный", HORIZONTAL_ALIGNMENT_CENTER, 112.0, 11, Color(0.05, 0.04, 0.09, 0.88))
			draw_string(bold_font, Vector2(st.midnight_pos.x - 57.0, st.midnight_pos.y + 48.0), "Полуночный", HORIZONTAL_ALIGNMENT_CENTER, 112.0, 11, Color("#c7dcff", 0.94))

		# Solar / Midnight patrol speech bubble
		if st.patrol_bubble_timer > 0.0 and not st.patrol_bubble_text.is_empty():
			var p_alpha: float = clampf(minf(st.patrol_bubble_timer * 2.4, 1.0), 0.0, 1.0)
			var is_solar: bool = st.patrol_bubble_speaker == "solar"
			var p_anchor: Vector2 = (st.solar_pos if is_solar else st.midnight_pos) + Vector2(68.0 if is_solar else -68.0, -40.0)
			var p_fill: Color = Color(0.99, 0.96, 0.84, 0.96) if is_solar else Color(0.89, 0.93, 1.0, 0.96)
			var p_rim: Color = Color("#d99a32") if is_solar else Color("#6a84d4")
			var p_ink: Color = Color("#2d1808") if is_solar else Color("#161d42")
			_draw_speech_bubble(p_anchor, st.patrol_bubble_text, p_alpha, p_fill, p_rim, p_ink)

		# Trepuh hero speech bubble
		if st.hero_bubble_timer > 0.0 and not st.hero_bubble_text.is_empty():
			var h_alpha: float = clampf(minf(st.hero_bubble_timer * 2.5, 1.0), 0.0, 1.0)
			var h_anchor: Vector2 = st.player_pos + Vector2(0.0, -42.0)
			var h_fill: Color = Color(0.98, 0.94, 0.86, 0.96) if not st.transformed_clean else Color(0.94, 0.99, 0.95, 0.96)
			var h_rim: Color = Color("#8f6c47") if not st.transformed_clean else Color("#6cc48c")
			_draw_speech_bubble(h_anchor, st.hero_bubble_text, h_alpha, h_fill, h_rim, Color("#24150c"))

		# Floating score / dash / foam popups
		for pp: Dictionary in st.popups:
			var age: float = float(pp.get("age", 0.0))
			var max_age: float = maxf(0.01, float(pp.get("max_age", 0.95)))
			var t: float = clampf(age / max_age, 0.0, 1.0)
			var px: float = float(pp.get("x", 0.0))
			var py: float = float(pp.get("y", 0.0)) - t * 30.0
			var txt: String = str(pp.get("text", ""))
			var col: Color = pp.get("color", Color.WHITE) as Color
			var fsz: int = int(pp.get("size", 15))
			var alpha: float = 1.0 - pow(t, 1.75)
			draw_string(bold_font, Vector2(px - 119.0, py + 1.0), txt, HORIZONTAL_ALIGNMENT_CENTER, 240.0, fsz, Color(0.06, 0.03, 0.05, 0.88 * alpha))
			draw_string(bold_font, Vector2(px - 120.0, py), txt, HORIZONTAL_ALIGNMENT_CENTER, 240.0, fsz, Color(col.r, col.g, col.b, alpha))

		# Celebratory banner during «Мыльный обнимаш!» hug animation!
		if st.phase == "finale_hug":
			var hug_t: float = clampf(st.finale_elapsed / FINALE_HUG_DURATION, 0.0, 1.0)
			var ban_a: float = clampf(sin(minf(hug_t * 2.5, 1.0) * PI * 0.5), 0.0, 1.0)
			var bw: float = 340.0
			var brect := Rect2((w - bw) * 0.5, 56.0, bw, 36.0)
			DarkSideArt.draw_walnut_plaque(self, brect, Color(0.24, 0.14, 0.16, 0.94), Color("#ffaadf"), ban_a)
			draw_string(
				bold_font,
				Vector2(brect.position.x + 8.0, brect.position.y + 24.0),
				"♥ Мыльный обнимаш и ягодный пирог! ♥",
				HORIZONTAL_ALIGNMENT_CENTER,
				bw - 16.0,
				15,
				Color(1.0, 0.95, 0.80, ban_a)
			)


# ==============================================================================
# 16-BIT TREPUHOVO PLAYABLE STAGE CANVAS
# ==============================================================================

class DarkSideStageCanvas extends Control:
	signal run_started()
	signal run_finished(final_score: int, berries: int, soap_hits: int, survived_full: bool)
	signal state_changed()

	var phase: String = "intro"  # "intro" | "playing" | "finale_hug" | "finished"
	var clock: float = 0.0
	var time_remaining: float = ROUND_DURATION
	var score: int = 0
	var berries_collected: int = 0
	var streak: int = 0
	var streak_timer: float = 0.0
	var max_streak: int = 0
	var soap_hits: int = 0
	var survived_full: bool = false

	# Player Trepuh kinematics
	var player_pos: Vector2 = Vector2(440.0, 198.0)
	var player_vel: Vector2 = Vector2.ZERO
	var player_facing: float = 1.0
	var walk_clock: float = 0.0
	var dash_timer: float = 0.0
	var dash_cooldown: float = 0.0
	var dash_dir: Vector2 = Vector2.RIGHT
	var grace_timer: float = 0.0
	var squash_pop: float = 0.0
	var transformed_clean: bool = false
	var transform_flash: float = 0.0

	# Patrols (Solar on left, Midnight on right)
	var solar_pos: Vector2 = Vector2(SOLAR_PATROL_X, 168.0)
	var midnight_pos: Vector2 = Vector2(MIDNIGHT_PATROL_X, 196.0)
	var solar_wand_anim: float = 0.0
	var midnight_wand_anim: float = 0.0
	var finale_elapsed: float = 0.0
	var finale_start_player: Vector2 = Vector2.ZERO
	var finale_start_solar: Vector2 = Vector2.ZERO
	var finale_start_midnight: Vector2 = Vector2.ZERO
	var _finale_cleaned_triggered: bool = false

	# Input state
	var hold_up: bool = false
	var hold_down: bool = false
	var hold_left: bool = false
	var hold_right: bool = false
	var mouse_steering: bool = false
	var mouse_target: Vector2 = Vector2(440.0, 198.0)

	# Speech bubbles
	var hero_bubble_text: String = ""
	var hero_bubble_timer: float = 0.0
	var patrol_bubble_text: String = ""
	var patrol_bubble_timer: float = 0.0
	var patrol_bubble_speaker: String = "solar"

	# Entities & VFX
	var berry_stashes: Array[Dictionary] = []  # {pos, phase, pop_in}
	var soap_bubbles: Array[Dictionary] = []   # {pos, vel, base_y, r, phase, wobble_amp, wobble_spd, age, from_solar}
	var particles: Array[Dictionary] = []      # {x, y, vx, vy, col, sz, age, max_age, kind}
	var popups: Array[Dictionary] = []         # {x, y, text, color, age, max_age, size}

	var _bubble_spawn_cd: float = 1.15
	var _berry_respawn_cd: float = 0.0
	var _next_shooter_solar: bool = true
	var _dash_quote_idx: int = 0
	var _berry_quote_idx: int = 0
	var _solar_quote_idx: int = 0
	var _midnight_quote_idx: int = 0
	var _patrol_chatter_cd: float = 1.4
	var _text_layer: DarkSideStageTextLayer

	# Persistent 3D Volumetric TurnRigs for playable Trepuh + Solar & Midnight Patrols
	var _hero_rig: Popushok3DAnimator.TurnRig
	var _solar_rig: Popushok3DAnimator.TurnRig
	var _midnight_rig: Popushok3DAnimator.TurnRig
	var _hero_species: String = "trepuh_muddy"
	var _prev_solar_pos: Vector2 = Vector2(SOLAR_PATROL_X, 168.0)
	var _prev_midnight_pos: Vector2 = Vector2(MIDNIGHT_PATROL_X, 196.0)
	var _finale_spin_cd: float = 2.4

	func _init() -> void:
		clip_contents = true
		custom_minimum_size = STAGE_SIZE
		size = STAGE_SIZE
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_hero_rig = Popushok3DAnimator.TurnRig.new("trepuh_muddy", 1.0)
		_hero_rig.auto_face_velocity = false
		_solar_rig = Popushok3DAnimator.TurnRig.new("solar_popuh", 1.0)
		_solar_rig.auto_face_velocity = false
		_midnight_rig = Popushok3DAnimator.TurnRig.new("midnight_popuh", -1.0)
		_midnight_rig.auto_face_velocity = false
		_text_layer = DarkSideStageTextLayer.new()
		_text_layer.owner_stage = self
		add_child(_text_layer)

	func _set_hero_species(sp_id: String) -> void:
		if _hero_rig == null:
			_hero_rig = Popushok3DAnimator.TurnRig.new(sp_id, player_facing)
			_hero_rig.auto_face_velocity = false
			_hero_species = sp_id
			return
		if _hero_species != sp_id:
			_hero_species = sp_id
			_hero_rig.apply_species_palette(sp_id)

	func reset_to_intro() -> void:
		phase = "intro"
		time_remaining = ROUND_DURATION
		score = 0
		berries_collected = 0
		streak = 0
		streak_timer = 0.0
		max_streak = 0
		soap_hits = 0
		survived_full = false
		player_pos = Vector2(440.0, 206.0)
		player_vel = Vector2.ZERO
		player_facing = 1.0
		walk_clock = 0.0
		dash_timer = 0.0
		dash_cooldown = 0.0
		grace_timer = 0.0
		squash_pop = 0.0
		transformed_clean = false
		transform_flash = 0.0
		solar_pos = Vector2(SOLAR_PATROL_X, 168.0)
		midnight_pos = Vector2(MIDNIGHT_PATROL_X, 198.0)
		_prev_solar_pos = solar_pos
		_prev_midnight_pos = midnight_pos
		solar_wand_anim = 0.0
		midnight_wand_anim = 0.0
		finale_elapsed = 0.0
		_finale_cleaned_triggered = false
		_finale_spin_cd = 2.4
		_set_hero_species("trepuh_muddy")
		if _hero_rig != null:
			_hero_rig.set_yaw_direct(0.45)
			_hero_rig.last_pos = Vector2.INF
			_hero_rig.vel = Vector2.ZERO
			_hero_rig.squash = Vector2.ONE
		if _solar_rig != null:
			_solar_rig.set_yaw_direct(0.95)
			_solar_rig.last_pos = Vector2.INF
			_solar_rig.vel = Vector2.ZERO
			_solar_rig.squash = Vector2.ONE
		if _midnight_rig != null:
			_midnight_rig.set_yaw_direct(-0.95)
			_midnight_rig.last_pos = Vector2.INF
			_midnight_rig.vel = Vector2.ZERO
			_midnight_rig.squash = Vector2.ONE
		clear_inputs()
		hero_bubble_text = ""
		hero_bubble_timer = 0.0
		patrol_bubble_text = ""
		patrol_bubble_timer = 0.0
		berry_stashes.clear()
		soap_bubbles.clear()
		particles.clear()
		popups.clear()
		_bubble_spawn_cd = 1.05
		_berry_respawn_cd = 0.0
		_patrol_chatter_cd = 1.1
		# Decorative berry piles visible in the glade during intro preview!
		for pt: Vector2 in [Vector2(246.0, 146.0), Vector2(634.0, 150.0), Vector2(290.0, 254.0), Vector2(604.0, 252.0)]:
			berry_stashes.append({"pos": pt, "phase": randf_range(0.0, TAU), "pop_in": 1.0})
		queue_redraw()
		if _text_layer != null:
			_text_layer.queue_redraw()
		state_changed.emit()

	func clear_inputs() -> void:
		hold_up = false
		hold_down = false
		hold_left = false
		hold_right = false
		mouse_steering = false

	func start_run() -> void:
		reset_to_intro()
		phase = "playing"
		berry_stashes.clear()
		for _i in range(4):
			_spawn_berry_stash()
		show_hero_bubble("Хи-хи! Пора натаскать вкусных ягодок!", 2.2)
		AudioSystem.play_chirp("trepuh_state")
		run_started.emit()
		state_changed.emit()

	func trigger_dash() -> bool:
		if phase != "playing" or dash_cooldown > 0.0 or dash_timer > 0.0:
			return false
		var move_in := _get_keyboard_dir()
		if move_in.length_squared() > 0.01:
			dash_dir = move_in.normalized()
		elif mouse_steering and mouse_target.distance_to(player_pos) > 8.0:
			dash_dir = (mouse_target - player_pos).normalized()
		elif player_vel.length_squared() > 25.0:
			dash_dir = player_vel.normalized()
		else:
			dash_dir = Vector2(player_facing, 0.0)
		if absf(dash_dir.x) > 0.15:
			player_facing = 1.0 if dash_dir.x > 0.0 else -1.0
		dash_timer = DASH_DURATION
		dash_cooldown = DASH_COOLDOWN
		squash_pop = 1.0
		if _hero_rig != null:
			var spin_dir: float = (1.0 if dash_dir.x >= 0.0 else -1.0) if absf(dash_dir.x) > 0.1 else player_facing
			_hero_rig.trigger_spin(1.0, spin_dir, 15.0)
		var q: String = DASH_QUOTES[_dash_quote_idx % DASH_QUOTES.size()]
		_dash_quote_idx += 1
		show_hero_bubble(q, 1.55)
		add_popup(player_pos.x, player_pos.y - 34.0, "Фыр-перекат!", Color("#d8f5a2"), 15)
		AudioSystem.play_boing()
		# Earthy dirt & clover leaf dust puffs!
		var dust_cols: Array[Color] = [Color("#8c7662"), Color("#b8a088"), Color("#63a858"), Color("#4b7d47")]
		for i in range(14):
			var ang: float = randf_range(0.0, TAU)
			var spd: float = randf_range(35.0, 125.0)
			particles.append({
				"x": player_pos.x - dash_dir.x * 8.0 + randf_range(-8.0, 8.0),
				"y": player_pos.y + 8.0 + randf_range(-6.0, 6.0),
				"vx": cos(ang) * spd - dash_dir.x * 55.0,
				"vy": sin(ang) * spd - 20.0,
				"col": dust_cols[i % dust_cols.size()],
				"sz": randf_range(3.5, 6.0),
				"age": 0.0,
				"max_age": randf_range(0.35, 0.65),
				"kind": "dust",
			})
		state_changed.emit()
		return true

	func show_hero_bubble(txt: String, dur: float = 1.9) -> void:
		hero_bubble_text = txt
		hero_bubble_timer = dur

	func show_patrol_bubble(speaker: String, txt: String, dur: float = 2.1) -> void:
		patrol_bubble_speaker = speaker
		patrol_bubble_text = txt
		patrol_bubble_timer = dur

	func add_popup(x: float, y: float, txt: String, col: Color, fsz: int = 15) -> void:
		popups.append({
			"x": x,
			"y": y,
			"text": txt,
			"color": col,
			"age": 0.0,
			"max_age": 1.0,
			"size": fsz,
		})

	func _get_keyboard_dir() -> Vector2:
		var v := Vector2.ZERO
		if hold_left:
			v.x -= 1.0
		if hold_right:
			v.x += 1.0
		if hold_up:
			v.y -= 1.0
		if hold_down:
			v.y += 1.0
		return v

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.pressed:
					if phase == "playing":
						mouse_steering = true
						mouse_target = Vector2(
							clampf(mb.position.x, GLADE_MIN_X, GLADE_MAX_X),
							clampf(mb.position.y, GLADE_MIN_Y, GLADE_MAX_Y)
						)
					accept_event()
				else:
					mouse_steering = false
			elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
				if phase == "playing":
					trigger_dash()
					accept_event()
		elif event is InputEventMouseMotion and mouse_steering and phase == "playing":
			var mm := event as InputEventMouseMotion
			mouse_target = Vector2(
				clampf(mm.position.x, GLADE_MIN_X, GLADE_MAX_X),
				clampf(mm.position.y, GLADE_MIN_Y, GLADE_MAX_Y)
			)

	func _spawn_berry_stash() -> void:
		var best_pos := Vector2(randf_range(136.0, 744.0), randf_range(102.0, 266.0))
		for _attempt in range(18):
			var cand := Vector2(randf_range(136.0, 744.0), randf_range(102.0, 266.0))
			if cand.distance_to(player_pos) < 88.0:
				continue
			var too_close: bool = false
			for bs: Dictionary in berry_stashes:
				var bp: Vector2 = bs.get("pos", Vector2.ZERO) as Vector2
				if cand.distance_to(bp) < 92.0:
					too_close = true
					break
			if not too_close:
				best_pos = cand
				break
		berry_stashes.append({
			"pos": best_pos,
			"phase": randf_range(0.0, TAU),
			"pop_in": 0.0,
		})

	func _spawn_patrol_bubble(from_solar: bool) -> void:
		var origin: Vector2 = solar_pos + Vector2(30.0, -14.0) if from_solar else midnight_pos + Vector2(-30.0, -14.0)
		if from_solar:
			solar_wand_anim = 1.0
			if _solar_rig != null:
				_solar_rig.trigger_hop_squash(0.88, 1.14)
		else:
			midnight_wand_anim = 1.0
			if _midnight_rig != null:
				_midnight_rig.trigger_hop_squash(0.88, 1.14)

		# Gentle aimed float toward Trepuh with charming scatter so dodging feels fun & fair!
		var elapsed_frac: float = clampf(1.0 - (time_remaining / ROUND_DURATION), 0.0, 1.0)
		var speed: float = lerpf(118.0, 174.0, elapsed_frac) + randf_range(-14.0, 16.0)
		var aim_target: Vector2 = player_pos + Vector2(randf_range(-42.0, 42.0), randf_range(-56.0, 56.0))
		var dir: Vector2 = (aim_target - origin).normalized()
		# Guarantee clear horizontal drift across the clearing
		if from_solar and dir.x < 0.55:
			dir.x = 0.65
			dir = dir.normalized()
		elif not from_solar and dir.x > -0.55:
			dir.x = -0.65
			dir = dir.normalized()

		var bub_r: float = randf_range(17.0, 21.5)
		soap_bubbles.append({
			"pos": origin,
			"vel": dir * speed,
			"r": bub_r,
			"phase": randf_range(0.0, TAU),
			"wobble_amp": randf_range(16.0, 32.0),
			"wobble_spd": randf_range(2.6, 4.1),
			"age": 0.0,
			"from_solar": from_solar,
		})

		# Wand launch shimmer sparkles
		var sp_col: Color = Color("#ffe88a") if from_solar else Color("#a6dcff")
		for k in range(6):
			var a: float = randf_range(0.0, TAU)
			particles.append({
				"x": origin.x,
				"y": origin.y,
				"vx": cos(a) * randf_range(25.0, 75.0),
				"vy": sin(a) * randf_range(25.0, 75.0),
				"col": sp_col if (k % 2 == 0) else Color("#ffffff"),
				"sz": 3.5,
				"age": 0.0,
				"max_age": 0.42,
				"kind": "sparkle",
			})

		AudioSystem.play_bubble_pop()

		if _patrol_chatter_cd <= 0.0:
			_patrol_chatter_cd = randf_range(3.6, 5.2)
			if from_solar:
				var sq: String = SOLAR_PATROL_QUOTES[_solar_quote_idx % SOLAR_PATROL_QUOTES.size()]
				_solar_quote_idx += 1
				show_patrol_bubble("solar", sq, 2.3)
			else:
				var mq: String = MIDNIGHT_PATROL_QUOTES[_midnight_quote_idx % MIDNIGHT_PATROL_QUOTES.size()]
				_midnight_quote_idx += 1
				show_patrol_bubble("midnight", mq, 2.3)

	func _spawn_foam_burst(center: Vector2, count: int, with_hearts: bool = false) -> void:
		var foam_cols: Array[Color] = [
			Color("#ffffff"),
			Color("#9bf0ff"),
			Color("#ffc2ef"),
			Color("#c8b8ff"),
			Color("#a8ffe4"),
		]
		for i in range(count):
			var ang: float = randf_range(0.0, TAU)
			var spd: float = randf_range(36.0, 150.0)
			var is_heart: bool = with_hearts and (i % 4 == 0)
			particles.append({
				"x": center.x + randf_range(-10.0, 10.0),
				"y": center.y + randf_range(-10.0, 10.0),
				"vx": cos(ang) * spd,
				"vy": sin(ang) * spd - (36.0 if is_heart else 18.0),
				"col": Color("#ff7eb6") if is_heart else foam_cols[i % foam_cols.size()],
				"sz": 6.5 if is_heart else randf_range(3.5, 6.5),
				"age": 0.0,
				"max_age": randf_range(0.65, 1.25) if is_heart else randf_range(0.42, 0.85),
				"kind": "heart" if is_heart else "foam",
			})

	func _begin_finale(survived: bool) -> void:
		survived_full = survived
		phase = "finale_hug"
		finale_elapsed = 0.0
		_finale_cleaned_triggered = false
		finale_start_player = player_pos
		finale_start_solar = solar_pos
		finale_start_midnight = midnight_pos
		dash_timer = 0.0
		grace_timer = 0.0
		hero_bubble_timer = 0.0
		clear_inputs()

		# Pop any remaining drifting soap bubbles into joyful festive foam!
		for b: Dictionary in soap_bubbles:
			var bp: Vector2 = b.get("pos", Vector2.ZERO) as Vector2
			_spawn_foam_burst(bp, 7, false)
		soap_bubbles.clear()

		if survived:
			score += 60
			add_popup(player_pos.x, player_pos.y - 36.0, "+60 ★ Шустрый шалун!", Color("#ffe875"), 16)
			show_patrol_bubble("solar", "Ну и ловкач! Всё равно — мыльный обнимаш!", 2.4)
		else:
			show_patrol_bubble("midnight", "Поймали, чумазик! Время обнимашек и пирога!", 2.4)
		AudioSystem.play_wash_splash()
		state_changed.emit()

	func step(delta: float) -> void:
		clock += delta
		if hero_bubble_timer > 0.0:
			hero_bubble_timer = maxf(0.0, hero_bubble_timer - delta)
		if patrol_bubble_timer > 0.0:
			patrol_bubble_timer = maxf(0.0, patrol_bubble_timer - delta)
		if dash_cooldown > 0.0:
			dash_cooldown = maxf(0.0, dash_cooldown - delta)
		if grace_timer > 0.0:
			grace_timer = maxf(0.0, grace_timer - delta)
		if squash_pop > 0.0:
			squash_pop = maxf(0.0, squash_pop - delta * 3.8)
		if solar_wand_anim > 0.0:
			solar_wand_anim = maxf(0.0, solar_wand_anim - delta * 3.2)
		if midnight_wand_anim > 0.0:
			midnight_wand_anim = maxf(0.0, midnight_wand_anim - delta * 3.2)
		if transform_flash > 0.0:
			transform_flash = maxf(0.0, transform_flash - delta * 2.2)

		# Step particles & popups
		for i in range(particles.size() - 1, -1, -1):
			var p: Dictionary = particles[i]
			var age: float = float(p.get("age", 0.0)) + delta
			var max_age: float = float(p.get("max_age", 0.6))
			if age >= max_age:
				particles.remove_at(i)
				continue
			p["age"] = age
			var vx: float = float(p.get("vx", 0.0))
			var vy: float = float(p.get("vy", 0.0))
			var kind: String = str(p.get("kind", "sparkle"))
			if kind == "crumb":
				vy += 240.0 * delta
			elif kind == "foam" or kind == "heart":
				vy -= 32.0 * delta
				vx *= pow(0.35, delta)
			elif kind == "dust":
				vx *= pow(0.18, delta)
				vy *= pow(0.25, delta)
			p["x"] = float(p.get("x", 0.0)) + vx * delta
			p["y"] = float(p.get("y", 0.0)) + vy * delta
			p["vx"] = vx
			p["vy"] = vy

		for i in range(popups.size() - 1, -1, -1):
			var pp: Dictionary = popups[i]
			var age: float = float(pp.get("age", 0.0)) + delta
			if age >= float(pp.get("max_age", 1.0)):
				popups.remove_at(i)
			else:
				pp["age"] = age

		match phase:
			"intro":
				_prev_solar_pos = solar_pos
				_prev_midnight_pos = midnight_pos
				solar_pos = Vector2(SOLAR_PATROL_X + sin(clock * 1.3) * 6.0, 172.0 + sin(clock * 1.7) * 32.0)
				midnight_pos = Vector2(MIDNIGHT_PATROL_X + cos(clock * 1.25) * 6.0, 184.0 + cos(clock * 1.55) * 32.0)
				player_pos = Vector2(440.0 + sin(clock * 1.2) * 18.0, 214.0 + sin(clock * 2.6) * 5.0)
				walk_clock += delta * 4.0
				_step_patrol_rigs_along_path(delta)
				if _hero_rig != null:
					var intro_dir: float = 1.0 if cos(clock * 1.2) >= 0.0 else -1.0
					player_facing = intro_dir
					_hero_rig.set_facing(intro_dir, 0.72, false)
					_hero_rig.step(delta, player_pos, "walk", 28.0)
			"playing":
				_step_playing(delta)
			"finale_hug":
				_step_finale_hug(delta)
			"finished":
				# Gentle celebratory idle bounce & periodic 360° joy spins for the reconciled trio!
				walk_clock += delta * 4.5
				_finale_spin_cd -= delta
				if _finale_spin_cd <= 0.0:
					_finale_spin_cd = 3.0
					if _hero_rig != null and not _hero_rig.is_spinning():
						_hero_rig.trigger_spin(1.0, 1.0, 10.0)
					if _solar_rig != null and not _solar_rig.is_spinning():
						_solar_rig.trigger_spin(1.0, 1.0, 9.6)
					if _midnight_rig != null and not _midnight_rig.is_spinning():
						_midnight_rig.trigger_spin(1.0, -1.0, 9.6)
				if _hero_rig != null:
					if not _hero_rig.is_spinning():
						_hero_rig.target_yaw = sin(clock * 1.8) * 0.42
					_hero_rig.step(delta, Vector2.INF, "hop", 0.0)
				if _solar_rig != null:
					if not _solar_rig.is_spinning():
						_solar_rig.target_yaw = 0.72 + sin(clock * 2.1) * 0.25
					_solar_rig.step(delta, Vector2.INF, "fly", 0.0)
				if _midnight_rig != null:
					if not _midnight_rig.is_spinning():
						_midnight_rig.target_yaw = -0.72 - sin(clock * 2.1) * 0.25
					_midnight_rig.step(delta, Vector2.INF, "fly", 0.0)
				if randf() < delta * 4.2:
					particles.append({
						"x": 440.0 + randf_range(-62.0, 62.0),
						"y": 196.0 + randf_range(-24.0, 12.0),
						"vx": randf_range(-16.0, 16.0),
						"vy": randf_range(-42.0, -18.0),
						"col": Color("#ff94c8") if randf() < 0.55 else Color("#fff09c"),
						"sz": 5.5,
						"age": 0.0,
						"max_age": 1.15,
						"kind": "heart" if randf() < 0.5 else "sparkle",
					})

		queue_redraw()
		if _text_layer != null:
			_text_layer.queue_redraw()

	func _step_patrol_rigs_along_path(delta: float) -> void:
		var dt: float = maxf(0.001, delta)
		var solar_vel: Vector2 = (solar_pos - _prev_solar_pos) / dt
		var midnight_vel: Vector2 = (midnight_pos - _prev_midnight_pos) / dt
		if _solar_rig != null:
			if not _solar_rig.is_spinning():
				if solar_wand_anim > 0.25:
					var aim_s: Vector2 = player_pos - solar_pos
					_solar_rig.target_yaw = atan2(maxf(28.0, aim_s.x), aim_s.y + 42.0)
				else:
					# Continuous 3D patrol sweep: Front-Right -> Side Profile -> Fluffy Back -> Side -> Front
					_solar_rig.target_yaw = atan2(46.0 + solar_vel.x * 0.35, solar_vel.y)
				_solar_rig.facing_sign = 1.0
			_solar_rig.step(delta, solar_pos, "fly", maxf(55.0, solar_vel.length()))
		if _midnight_rig != null:
			if not _midnight_rig.is_spinning():
				if midnight_wand_anim > 0.25:
					var aim_m: Vector2 = player_pos - midnight_pos
					_midnight_rig.target_yaw = atan2(minf(-28.0, aim_m.x), aim_m.y + 42.0)
				else:
					# Continuous 3D patrol sweep: Front-Left -> Side Profile -> Fluffy Back -> Side -> Front
					_midnight_rig.target_yaw = atan2(-46.0 + midnight_vel.x * 0.35, midnight_vel.y)
				_midnight_rig.facing_sign = -1.0
			_midnight_rig.step(delta, midnight_pos, "fly", maxf(55.0, midnight_vel.length()))

	func _step_playing(delta: float) -> void:
		time_remaining = maxf(0.0, time_remaining - delta)
		if streak_timer > 0.0:
			streak_timer = maxf(0.0, streak_timer - delta)
			if streak_timer <= 0.0:
				streak = 0
		if _patrol_chatter_cd > 0.0:
			_patrol_chatter_cd = maxf(0.0, _patrol_chatter_cd - delta)

		# Patrol smooth vertical glide along left & right borders
		_prev_solar_pos = solar_pos
		_prev_midnight_pos = midnight_pos
		solar_pos.x = SOLAR_PATROL_X + sin(clock * 1.3) * 6.0
		solar_pos.y = 182.0 + sin(clock * 1.45) * 74.0
		midnight_pos.x = MIDNIGHT_PATROL_X + cos(clock * 1.25) * 6.0
		midnight_pos.y = 182.0 + cos(clock * 1.38 + 0.8) * 74.0
		_step_patrol_rigs_along_path(delta)

		# Player 2D movement (WASD / Arrows / Mouse hold + «Фыр-перекат!» dash)
		var prev_facing: float = player_facing
		if dash_timer > 0.0:
			dash_timer = maxf(0.0, dash_timer - delta)
			var dash_spd: float = 475.0
			player_vel = dash_dir * dash_spd
			player_pos += player_vel * delta
			walk_clock += delta * 18.0
			if randf() < delta * 36.0:
				particles.append({
					"x": player_pos.x + randf_range(-6.0, 6.0),
					"y": player_pos.y + 10.0 + randf_range(-4.0, 4.0),
					"vx": -dash_dir.x * randf_range(20.0, 55.0),
					"vy": randf_range(-18.0, 12.0),
					"col": Color("#a8947e") if randf() < 0.6 else Color("#6ec45e"),
					"sz": 3.5,
					"age": 0.0,
					"max_age": 0.32,
					"kind": "dust",
				})
		else:
			var max_spd: float = 228.0
			var kb_dir: Vector2 = _get_keyboard_dir()
			var desired_vel := Vector2.ZERO
			if kb_dir.length_squared() > 0.01:
				desired_vel = kb_dir.normalized() * max_spd
			elif mouse_steering:
				var to_m: Vector2 = mouse_target - player_pos
				if to_m.length() > 6.0:
					desired_vel = to_m.normalized() * minf(max_spd, to_m.length() * 6.5)
			player_vel = player_vel.lerp(desired_vel, clampf(delta * 13.5, 0.0, 1.0))
			player_pos += player_vel * delta
			if absf(player_vel.x) > 16.0:
				player_facing = 1.0 if player_vel.x > 0.0 else -1.0
			if player_vel.length() > 14.0:
				walk_clock += delta * 11.5

		# Clamp cleanly inside playable glade bounds (x = 70..810, y = 78..286)
		player_pos.x = clampf(player_pos.x, GLADE_MIN_X, GLADE_MAX_X)
		player_pos.y = clampf(player_pos.y, GLADE_MIN_Y, GLADE_MAX_Y)

		# Step playable Trepuh's 3D TurnRig (smooth velocity-driven 3D turns & tumble roll)
		if _hero_rig != null:
			var hero_spd: float = player_vel.length()
			if dash_timer > 0.0:
				_hero_rig.step(delta, player_pos, "tumble", 475.0)
			elif hero_spd > 18.0:
				if not _hero_rig.is_spinning():
					_hero_rig.target_yaw = atan2(player_vel.x, player_vel.y)
					if absf(player_vel.x) > 16.0:
						_hero_rig.facing_sign = player_facing
						if player_facing * prev_facing < 0.0:
							_hero_rig.trigger_hop_squash(0.89, 1.12)
				_hero_rig.step(delta, player_pos, "run", hero_spd)
			else:
				if not _hero_rig.is_spinning():
					_hero_rig.target_yaw = 0.38 * player_facing
				_hero_rig.step(delta, player_pos, "idle", 0.0)

		# Subtle cleanliness sparkle motes orbiting Trepuh once soapy!
		if soap_hits >= 1 and randf() < delta * (3.5 + float(soap_hits) * 3.0):
			particles.append({
				"x": player_pos.x + randf_range(-18.0, 18.0),
				"y": player_pos.y + randf_range(-18.0, 14.0),
				"vx": randf_range(-14.0, 14.0),
				"vy": randf_range(-34.0, -14.0),
				"col": Color("#a6f2ff") if randf() < 0.6 else Color("#ffd4f5"),
				"sz": 3.5,
				"age": 0.0,
				"max_age": 0.55,
				"kind": "foam",
			})

		# Maintain 3-4 collectible berry stashes around the clearing
		if berry_stashes.size() < 3:
			_spawn_berry_stash()
		elif berry_stashes.size() < 4:
			_berry_respawn_cd -= delta
			if _berry_respawn_cd <= 0.0:
				_spawn_berry_stash()
				_berry_respawn_cd = 0.65

		# Check Berry Stash snatching!
		var pickup_r: float = 42.0 if dash_timer > 0.0 else 36.0
		for i in range(berry_stashes.size() - 1, -1, -1):
			var bs: Dictionary = berry_stashes[i]
			bs["pop_in"] = minf(1.0, float(bs.get("pop_in", 1.0)) + delta * 4.5)
			var bpos: Vector2 = bs.get("pos", Vector2.ZERO) as Vector2
			if player_pos.distance_to(bpos) <= pickup_r:
				berry_stashes.remove_at(i)
				berries_collected += 1
				streak = streak + 1 if streak_timer > 0.0 else 1
				streak_timer = STREAK_WINDOW
				max_streak = maxi(max_streak, streak)
				var streak_bonus: int = mini(20, (streak - 1) * 5)
				var gained: int = 10 + streak_bonus
				score += gained
				squash_pop = 0.85
				if _hero_rig != null:
					_hero_rig.trigger_hop_squash(0.84, 1.18)
					if not _hero_rig.is_spinning() and (streak >= 2 or berries_collected % 2 == 0):
						_hero_rig.trigger_spin(1.0, player_facing, 15.0)
				_berry_respawn_cd = 0.35
				AudioSystem.play_berry_pick()
				var pop_txt: String = "+%d Ягодки!" % gained if streak <= 1 else "+%d ×%d Вкусняшка!" % [gained, streak]
				add_popup(bpos.x, bpos.y - 16.0, pop_txt, Color("#ffe680") if streak >= 2 else Color("#ffb3c6"), 15)
				if berries_collected == 1 or berries_collected % 2 == 0:
					var bq: String = BERRY_QUOTES[_berry_quote_idx % BERRY_QUOTES.size()]
					_berry_quote_idx += 1
					show_hero_bubble(bq, 1.65)
				# Yummy strawberry & blueberry crumb burst!
				var berry_cols: Array[Color] = [Color("#ff475a"), Color("#567cff"), Color("#7be067"), Color("#ffe875")]
				for k in range(12):
					var ang: float = randf_range(0.0, TAU)
					var spd: float = randf_range(40.0, 130.0)
					particles.append({
						"x": bpos.x + randf_range(-6.0, 6.0),
						"y": bpos.y + randf_range(-6.0, 6.0),
						"vx": cos(ang) * spd,
						"vy": sin(ang) * spd - 45.0,
						"col": berry_cols[k % berry_cols.size()],
						"sz": randf_range(3.0, 5.0),
						"age": 0.0,
						"max_age": randf_range(0.45, 0.85),
						"kind": "crumb",
					})

		# Spawn shimmering soap bubbles alternately from Solar & Midnight patrols!
		var elapsed_frac: float = clampf(1.0 - (time_remaining / ROUND_DURATION), 0.0, 1.0)
		_bubble_spawn_cd -= delta
		if _bubble_spawn_cd <= 0.0 and soap_bubbles.size() < 9:
			_spawn_patrol_bubble(_next_shooter_solar)
			_next_shooter_solar = not _next_shooter_solar
			var min_cd: float = lerpf(1.22, 0.72, elapsed_frac)
			var max_cd: float = lerpf(1.62, 1.02, elapsed_frac)
			_bubble_spawn_cd = randf_range(min_cd, max_cd)

		# Step Soap Bubbles & check gentle collisions!
		var is_invuln: bool = dash_timer > 0.0 or grace_timer > 0.0
		for i in range(soap_bubbles.size() - 1, -1, -1):
			var b: Dictionary = soap_bubbles[i]
			var bpos: Vector2 = b.get("pos", Vector2.ZERO) as Vector2
			var bvel: Vector2 = b.get("vel", Vector2.ZERO) as Vector2
			var age: float = float(b.get("age", 0.0)) + delta
			var ph: float = float(b.get("phase", 0.0))
			var w_amp: float = float(b.get("wobble_amp", 22.0))
			var w_spd: float = float(b.get("wobble_spd", 3.0))
			bpos += bvel * delta
			bpos.y += cos(age * w_spd + ph) * w_amp * delta
			# Softly bounce bubbles inside clearing ceiling/floor
			if bpos.y < 64.0:
				bpos.y = 64.0
				bvel.y = absf(bvel.y) * 0.85
			elif bpos.y > 304.0:
				bpos.y = 304.0
				bvel.y = -absf(bvel.y) * 0.85
			b["pos"] = bpos
			b["vel"] = bvel
			b["age"] = age

			if bpos.x < -36.0 or bpos.x > size.x + 36.0 or age > 10.5:
				soap_bubbles.remove_at(i)
				continue

			var br: float = float(b.get("r", 18.0))
			var hit_dist: float = br + 16.0
			if not is_invuln and player_pos.distance_to(bpos) <= hit_dist:
				soap_bubbles.remove_at(i)
				soap_hits = mini(MAX_SOAP_HITS, soap_hits + 1)
				grace_timer = GRACE_DURATION
				squash_pop = 1.0
				if _hero_rig != null:
					_hero_rig.trigger_hop_squash(1.20, 0.82)
					if soap_hits < MAX_SOAP_HITS:
						_hero_rig.trigger_spin(1.0, -player_facing, 13.0)
				_spawn_foam_burst(bpos, 18, soap_hits >= MAX_SOAP_HITS)
				AudioSystem.play_bubble_pop()
				AudioSystem.play_wash_splash()
				var hq: String = HIT_QUOTES[clampi(soap_hits - 1, 0, HIT_QUOTES.size() - 1)]
				show_hero_bubble(hq, 1.85)
				add_popup(player_pos.x, player_pos.y - 36.0, "Плюх! Чистота %d/3" % soap_hits, Color("#9ef2ff"), 16)
				if soap_hits >= MAX_SOAP_HITS:
					_begin_finale(false)
					return

		# Check 30-second survival victory!
		if time_remaining <= 0.0:
			time_remaining = 0.0
			_begin_finale(true)
			return

		state_changed.emit()

	func _step_finale_hug(delta: float) -> void:
		finale_elapsed += delta
		var t: float = clampf(finale_elapsed / FINALE_HUG_DURATION, 0.0, 1.0)
		var ease_t: float = 1.0 - pow(1.0 - t, 3.0)

		player_pos = finale_start_player.lerp(Vector2(440.0, 200.0), ease_t)
		solar_pos = finale_start_solar.lerp(Vector2(368.0, 196.0), ease_t)
		midnight_pos = finale_start_midnight.lerp(Vector2(512.0, 196.0), ease_t)
		player_facing = 1.0
		walk_clock += delta * 8.0

		if not _finale_cleaned_triggered and t >= 0.48:
			_finale_cleaned_triggered = true
			transformed_clean = true
			transform_flash = 1.0
			squash_pop = 1.0
			_set_hero_species("trepuh_clean")
			if _hero_rig != null:
				_hero_rig.trigger_spin(1.0, 1.0, 10.5)
			if _solar_rig != null:
				_solar_rig.trigger_spin(1.0, 1.0, 9.8)
			if _midnight_rig != null:
				_midnight_rig.trigger_spin(1.0, -1.0, 9.8)
			_finale_spin_cd = 2.6
			_spawn_foam_burst(Vector2(440.0, 198.0), 30, true)
			show_hero_bubble("Мурр... ладно, пирог и обнимашки того стоили!", 3.5)
			AudioSystem.play_purr()
			AudioSystem.play_celebrate_chord()

		if _hero_rig != null:
			if not _hero_rig.is_spinning():
				_hero_rig.target_yaw = 0.0
			_hero_rig.step(delta, player_pos, "hop" if transformed_clean else "run", 120.0 if not transformed_clean else 0.0)
		if _solar_rig != null:
			if not _solar_rig.is_spinning():
				_solar_rig.target_yaw = 1.12 if not transformed_clean else 0.68
			_solar_rig.step(delta, solar_pos, "fly", 160.0 if not transformed_clean else 24.0)
		if _midnight_rig != null:
			if not _midnight_rig.is_spinning():
				_midnight_rig.target_yaw = -1.12 if not transformed_clean else -0.68
			_midnight_rig.step(delta, midnight_pos, "fly", 160.0 if not transformed_clean else 24.0)

		if finale_elapsed >= FINALE_HUG_DURATION:
			phase = "finished"
			run_finished.emit(score, berries_collected, soap_hits, survived_full)
			state_changed.emit()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 8.0 or h <= 8.0:
			return

		# 1. Exact 2x integer-scaled 16-bit Trepuhovo Twilight Background (440x170 -> 880x340)!
		var bg_tex: Texture2D = DarkSideArt.get_bg_tex()
		if bg_tex != null:
			draw_texture_rect(bg_tex, Rect2(0.0, 0.0, w, h), false)
		else:
			draw_rect(Rect2(0.0, 0.0, w, h), Color("#2a3d33"))

		# Subtle warm lantern shimmer pulses matching the 3 painted fence lanterns in minigame_darkside_bg.png
		var lantern_pulse: float = 0.84 + 0.16 * sin(clock * 3.1)
		var l_sz: float = 48.0 * lantern_pulse
		for lx_frac: float in [0.248, 0.500, 0.752]:
			var lpos := Vector2(w * lx_frac, h * 0.185)
			draw_texture_rect(
				SparkleFx.TEX_ORB,
				Rect2(lpos - Vector2(l_sz * 0.5, l_sz * 0.5), Vector2(l_sz, l_sz)),
				false,
				Color(1.0, 0.86, 0.44, 0.30 * lantern_pulse)
			)

		# 2. Sparkling Collectible Berry Stashes
		var berry_tex: Texture2D = DarkSideArt.get_berry_stash_tex()
		for bs: Dictionary in berry_stashes:
			var bp: Vector2 = bs.get("pos", Vector2.ZERO) as Vector2
			var ph: float = float(bs.get("phase", 0.0))
			var pop_s: float = clampf(float(bs.get("pop_in", 1.0)), 0.0, 1.0)
			var bob_y: float = sin(clock * 4.2 + ph) * 2.6
			var aura_r: float = (18.0 + sin(clock * 5.0 + ph) * 2.5) * pop_s
			draw_circle(bp + Vector2(0.0, 12.0), 16.0 * pop_s, Color(0.08, 0.05, 0.06, 0.28))
			draw_circle(bp + Vector2(0.0, bob_y), aura_r, Color("#ffe88a", 0.16 * pop_s))
			if berry_tex != null:
				var draw_s: float = 42.0 * pop_s
				draw_texture_rect(
					berry_tex,
					Rect2(floorf(bp.x - draw_s * 0.5), floorf(bp.y + bob_y - draw_s * 0.5), draw_s, draw_s),
					false
				)

		# 3. Solar & Midnight Hygiene Patrols
		_draw_patrol_sprite(DarkSideArt.get_solar_tex(), solar_pos, true, solar_wand_anim)
		_draw_patrol_sprite(DarkSideArt.get_midnight_tex(), midnight_pos, false, midnight_wand_anim)

		# 4. Playable Trepuh Hero (or Sparkling Clean Popushok during «Мыльный обнимаш!» Finale!)
		_draw_hero_sprite()

		# 5. Berry Pie Reconciliation Feast Prop during Finale!
		if (phase == "finale_hug" and transformed_clean) or phase == "finished":
			var pie_pos := Vector2(440.0, 246.0)
			draw_circle(pie_pos + Vector2(0.0, 10.0), 26.0, Color(0.10, 0.06, 0.06, 0.30))
			draw_circle(pie_pos, 26.0, Color("#ffe58a", 0.22 + 0.06 * sin(clock * 4.0)))
			draw_texture_rect(TEX_BERRY_PIE, Rect2(floorf(pie_pos.x - 20.0), floorf(pie_pos.y - 20.0), 40.0, 40.0), false)

		# 6. Iridescent Shimmering Soap Bubbles
		var bubble_tex: Texture2D = DarkSideArt.get_bubble_tex()
		for b: Dictionary in soap_bubbles:
			var bp: Vector2 = b.get("pos", Vector2.ZERO) as Vector2
			var br: float = float(b.get("r", 18.0))
			var ph: float = float(b.get("phase", 0.0))
			var age: float = float(b.get("age", 0.0))
			var grow: float = clampf(age * 4.5, 0.25, 1.0)
			var squish_x: float = (1.0 + sin(clock * 6.0 + ph) * 0.06) * grow
			var squish_y: float = (1.0 - sin(clock * 6.0 + ph) * 0.06) * grow
			var bw: float = br * 2.35 * squish_x
			var bh: float = br * 2.35 * squish_y
			draw_circle(bp + Vector2(0.0, 18.0), br * 0.65 * grow, Color(0.08, 0.10, 0.14, 0.16))
			draw_circle(bp, br * 1.05 * grow, Color("#9eeeff", 0.12))
			if bubble_tex != null:
				draw_texture_rect(
					bubble_tex,
					Rect2(floorf(bp.x - bw * 0.5), floorf(bp.y - bh * 0.5), bw, bh),
					false
				)

		# 7. Particles (dirt/leaf dust, berry crumbs, soap foam, pixel hearts, star sparkles)
		for p: Dictionary in particles:
			var age: float = float(p.get("age", 0.0))
			var max_age: float = maxf(0.01, float(p.get("max_age", 0.6)))
			var alpha: float = 1.0 - (age / max_age)
			var col: Color = p.get("col", Color.WHITE) as Color
			var sz: float = float(p.get("sz", 4.0))
			var px: float = floorf(float(p.get("x", 0.0)))
			var py: float = floorf(float(p.get("y", 0.0)))
			var kind: String = str(p.get("kind", "sparkle"))
			if kind == "foam":
				draw_circle(Vector2(px, py), sz * (0.75 + (1.0 - alpha) * 0.4), Color(col.r, col.g, col.b, alpha * 0.85))
				draw_circle(Vector2(px - sz * 0.25, py - sz * 0.25), maxf(1.2, sz * 0.28), Color(1.0, 1.0, 1.0, alpha * 0.9))
			elif kind == "heart":
				_draw_pixel_heart(Vector2(px, py), sz, Color(col.r, col.g, col.b, alpha))
			else:
				draw_rect(Rect2(px - sz * 0.5, py - sz * 0.5, sz, sz), Color(col.r, col.g, col.b, alpha))

		# Cleanliness transformation radial sparkle flash!
		if transform_flash > 0.01:
			draw_circle(Vector2(440.0, 198.0), 68.0 * (1.35 - transform_flash * 0.45), Color(0.95, 0.99, 1.0, transform_flash * 0.48))

		# 8. Carved inner walnut-gold bezel
		DarkSideArt.draw_inner_bezel(self, w, h)

	func _draw_pixel_heart(center: Vector2, r: float, col: Color) -> void:
		var s: float = maxf(2.0, floorf(r * 0.42))
		var x: float = floorf(center.x)
		var y: float = floorf(center.y)
		draw_rect(Rect2(x - s * 2.0, y - s, s * 1.5, s * 1.5), col)
		draw_rect(Rect2(x + s * 0.5, y - s, s * 1.5, s * 1.5), col)
		draw_rect(Rect2(x - s * 1.5, y, s * 3.0, s * 1.2), col)
		draw_rect(Rect2(x - s * 0.7, y + s, s * 1.4, s), col)

	func _draw_patrol_sprite(tex: Texture2D, pos: Vector2, is_solar: bool, wand_anim: float) -> void:
		var bob: float = sin(clock * 3.0 + (0.0 if is_solar else 1.8)) * 2.5
		var draw_pos := Vector2(pos.x, pos.y + bob)
		# Radiant day/moonlight patrol aura
		var aura_col: Color = Color("#ffe582", 0.16 + wand_anim * 0.18) if is_solar else Color("#9ec8ff", 0.16 + wand_anim * 0.18)
		draw_circle(draw_pos, 36.0 + wand_anim * 8.0, aura_col)
		var tilt: float = (1.0 if is_solar else -1.0) * sin(wand_anim * PI) * 0.24
		var rig: Popushok3DAnimator.TurnRig = _solar_rig if is_solar else _midnight_rig
		var is_speaking: bool = patrol_bubble_timer > 0.0 and patrol_bubble_speaker == ("solar" if is_solar else "midnight")
		var opts: Dictionary = {
			"draw_wings": true,
			"draw_paws": true,
			"draw_shadow": true,
			"altitude_px": 14.0 - bob,
			"shadow_y_offset": 24.0,
			"shadow_color": Color(0.08, 0.05, 0.08, 0.25),
			"modulate": Color.WHITE,
			"flip_y": false,
			"extra_rot": tilt,
			"is_talking": is_speaking,
			"slices": 10,
		}
		Popushok3DAnimator.draw_popushok_3d(self, tex, draw_pos, Vector2(84.0, 84.0), rig, "fly", opts)

	func _draw_hero_sprite() -> void:
		var is_dashing: bool = dash_timer > 0.0
		var blink_alpha: float = 1.0
		if grace_timer > 0.0 and int(floor(grace_timer * 18.0)) % 2 == 0:
			blink_alpha = 0.52

		# Cleanliness glow builds visibly as soap hits rise (0 -> 1 -> 2 -> 3)!
		if soap_hits >= 1 or transformed_clean:
			var glow_strength: float = 0.12 + float(soap_hits) * 0.08
			if transformed_clean:
				glow_strength = 0.32
			var glow_r: float = 28.0 + float(soap_hits) * 4.5 + sin(clock * 5.0) * 3.0
			draw_circle(player_pos, glow_r, Color("#b8f5ff", glow_strength))

		# Dash invulnerability ring!
		if is_dashing:
			draw_arc(player_pos, 32.0, 0.0, TAU, 20, Color("#d4ff9c", 0.72), 2.0)

		var draw_mode: String = "idle"
		var extra_rot: float = 0.0
		if is_dashing:
			draw_mode = "tumble"
			var dash_t: float = 1.0 - (dash_timer / DASH_DURATION)
			extra_rot = sin(dash_t * PI) * 0.22 * player_facing
		elif phase == "finished" or (phase == "finale_hug" and transformed_clean):
			draw_mode = "hop"
		elif phase == "intro":
			draw_mode = "walk"
		elif phase == "finale_hug" or player_vel.length() > 18.0:
			draw_mode = "run"

		var front_tex: Texture2D = DarkSideArt.get_clean_trepuh_tex() if transformed_clean else DarkSideArt.get_trepuh_tex()
		var draw_size: Vector2 = Vector2(74.0, 70.0) if transformed_clean else Vector2(76.0, 70.0)
		var opts: Dictionary = {
			"draw_wings": true,
			"draw_paws": true,
			"draw_shadow": true,
			"altitude_px": 0.0,
			"shadow_y_offset": 28.0,
			"shadow_color": Color(0.07, 0.04, 0.05, 0.30),
			"modulate": Color(1.0, 1.0, 1.0, blink_alpha),
			"flip_y": false,
			"extra_rot": extra_rot,
			"is_talking": hero_bubble_timer > 0.0,
			"slices": 10,
		}
		Popushok3DAnimator.draw_popushok_3d(self, front_tex, player_pos, draw_size, _hero_rig, draw_mode, opts)


# ==============================================================================
# MODAL CONTROLLER
# ==============================================================================

var _book: PanelContainer
var _record_lbl: Label
var _stage: DarkSideStageCanvas
var _dash_bar: ProgressBar
var _dash_status_lbl: Label
var _mood_lbl: Label
var _dash_btn: Button
var _action_btn: Button

# Warm Comedic Intro Overlay Card
var _intro_overlay: CenterContainer
var _intro_start_btn: Button

# Heartwarming Finale Result Card
var _result_overlay: CenterContainer
var _result_title_lbl: Label
var _result_sub_lbl: Label
var _result_reward_lbl: Label
var _result_stats_lbl: Label
var _result_replay_btn: Button
var _rewards_granted: bool = false


func _init() -> void:
	name = "DarkSideTrepuhOverlay"


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()

	if EventBus.has_signal("dark_side_trepuh_requested"):
		if not EventBus.is_connected("dark_side_trepuh_requested", open_modal):
			EventBus.connect("dark_side_trepuh_requested", open_modal)
	if not EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.connect(close_modal)
	if not EventBus.game_loaded.is_connected(_on_state_reset):
		EventBus.game_loaded.connect(_on_state_reset)
	if not EventBus.new_game_started.is_connected(_on_state_reset):
		EventBus.new_game_started.connect(_on_state_reset)


func _exit_tree() -> void:
	if EventBus.has_signal("dark_side_trepuh_requested"):
		if EventBus.is_connected("dark_side_trepuh_requested", open_modal):
			EventBus.disconnect("dark_side_trepuh_requested", open_modal)
	if EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.disconnect(close_modal)
	if EventBus.game_loaded.is_connected(_on_state_reset):
		EventBus.game_loaded.disconnect(_on_state_reset)
	if EventBus.new_game_started.is_connected(_on_state_reset):
		EventBus.new_game_started.disconnect(_on_state_reset)


func _on_state_reset() -> void:
	_rewards_granted = false
	if _stage != null:
		_stage.reset_to_intro()
	if _intro_overlay != null:
		_intro_overlay.visible = true
	if _result_overlay != null:
		_result_overlay.visible = false
	_refresh_record_badge()
	_refresh_controls_hud()


func open_modal() -> void:
	var was_open: bool = visible
	visible = true
	_rewards_granted = false
	if not was_open:
		AudioSystem.play_page_turn()
	if _intro_overlay != null:
		_intro_overlay.visible = true
	if _result_overlay != null:
		_result_overlay.visible = false
	if _stage != null:
		_stage.reset_to_intro()
	_refresh_record_badge()
	_refresh_controls_hud()
	PopuhovoTheme.sync_modal_lock(get_parent())
	EventBus.ui_modal_changed.emit(true)


func close_modal() -> void:
	if not visible:
		return
	if _stage != null:
		_stage.clear_inputs()
		_stage.reset_to_intro()
	if _intro_overlay != null:
		_intro_overlay.visible = false
	if _result_overlay != null:
		_result_overlay.visible = false
	visible = false
	AudioSystem.play_ui_click()
	PopuhovoTheme.sync_modal_lock(get_parent())


func _process(delta: float) -> void:
	if not visible or _stage == null:
		return
	_stage.step(delta)
	_refresh_controls_hud()


func _input(event: InputEvent) -> void:
	if not visible:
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
			var is_up: bool = phys == KEY_W or phys == KEY_UP or logk == KEY_W or logk == KEY_UP
			var is_down: bool = phys == KEY_S or phys == KEY_DOWN or logk == KEY_S or logk == KEY_DOWN
			var is_left: bool = phys == KEY_A or phys == KEY_LEFT or logk == KEY_A or logk == KEY_LEFT
			var is_right: bool = phys == KEY_D or phys == KEY_RIGHT or logk == KEY_D or logk == KEY_RIGHT
			var is_space: bool = phys == KEY_SPACE or logk == KEY_SPACE
			var is_enter: bool = phys == KEY_ENTER or phys == KEY_KP_ENTER or logk == KEY_ENTER or logk == KEY_KP_ENTER

			if is_up:
				_stage.hold_up = kev.pressed
				get_viewport().set_input_as_handled()
				return
			if is_down:
				_stage.hold_down = kev.pressed
				get_viewport().set_input_as_handled()
				return
			if is_left:
				_stage.hold_left = kev.pressed
				get_viewport().set_input_as_handled()
				return
			if is_right:
				_stage.hold_right = kev.pressed
				get_viewport().set_input_as_handled()
				return

			if kev.pressed and not kev.echo:
				if is_space:
					if _stage.phase == "intro" or _stage.phase == "finished":
						_on_start_or_replay_pressed()
					elif _stage.phase == "playing":
						_stage.trigger_dash()
					get_viewport().set_input_as_handled()
					return
				if is_enter:
					if _stage.phase == "intro" or _stage.phase == "finished":
						_on_start_or_replay_pressed()
					get_viewport().set_input_as_handled()
					return

		# Block all other gameplay hotkeys while modal is open
		get_viewport().set_input_as_handled()


# ==============================================================================
# UI CONSTRUCTION
# ==============================================================================

func _build_ui() -> void:
	# Cozy twilight backdrop scrim
	var scrim := ColorRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.07, 0.05, 0.11, 0.68)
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
	root_vbox.add_theme_constant_override("separation", 8)
	_book.add_child(root_vbox)

	# ── Header Row ──
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	root_vbox.add_child(hdr)

	var ico := TextureRect.new()
	ico.texture = DarkSideArt.get_trepuh_tex()
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.custom_minimum_size = Vector2(36, 34)
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(ico)

	var title_lbl := PopuhovoTheme.make_label(
		"На тёмной стороне! · Один вечер глазами трепуха",
		20,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(title_lbl)

	# Best Record Badge
	var rec_pill := PanelContainer.new()
	rec_pill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rec_pill.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 6))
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

	_record_lbl = PopuhovoTheme.make_label("Рекорд: 0", 13, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	rec_row.add_child(_record_lbl)

	var close_btn := _make_compact_btn("✕ [Esc]", Vector2(82, 36), 13)
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(close_modal)
	hdr.add_child(close_btn)

	# ── Carved Walnut Bezel + 880×340 16-Bit Stage ──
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

	_stage = DarkSideStageCanvas.new()
	_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stage.run_started.connect(_on_run_started)
	_stage.run_finished.connect(_on_run_finished)
	_stage.state_changed.connect(_refresh_controls_hud)
	stage_stack.add_child(_stage)

	# ── Warm Comedic Intro Prologue Overlay Card ──
	_intro_overlay = CenterContainer.new()
	_intro_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_intro_overlay.visible = true
	_intro_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	stage_stack.add_child(_intro_overlay)

	var intro_card := PanelContainer.new()
	intro_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	intro_card.custom_minimum_size = Vector2(586.0, 214.0)
	intro_card.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(24, 16))
	_intro_overlay.add_child(intro_card)

	var intro_vb := VBoxContainer.new()
	intro_vb.add_theme_constant_override("separation", 10)
	intro_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	intro_card.add_child(intro_vb)

	var intro_hdr := HBoxContainer.new()
	intro_hdr.alignment = BoxContainer.ALIGNMENT_CENTER
	intro_hdr.add_theme_constant_override("separation", 10)
	intro_vb.add_child(intro_hdr)

	var intro_berry := TextureRect.new()
	intro_berry.texture = DarkSideArt.get_berry_stash_tex()
	intro_berry.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	intro_berry.custom_minimum_size = Vector2(28, 28)
	intro_berry.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	intro_berry.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	intro_hdr.add_child(intro_berry)

	var intro_title := PopuhovoTheme.make_label("★ Глава-перевёртыш: Трепухово в сумерках ★", 18, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, true)
	intro_hdr.add_child(intro_title)

	var intro_bub := TextureRect.new()
	intro_bub.texture = DarkSideArt.get_bubble_tex()
	intro_bub.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	intro_bub.custom_minimum_size = Vector2(24, 24)
	intro_bub.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	intro_bub.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	intro_hdr.add_child(intro_bub)

	var intro_body := PopuhovoTheme.make_label(INTRO_TEXT, 14, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_CENTER, false, false)
	intro_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro_vb.add_child(intro_body)

	var intro_btn_row := HBoxContainer.new()
	intro_btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	intro_vb.add_child(intro_btn_row)

	_intro_start_btn = _make_compact_btn("▶ Начать шалость! [Space]", Vector2(252, 42), 15)
	_intro_start_btn.pressed.connect(_on_start_or_replay_pressed)
	intro_btn_row.add_child(_intro_start_btn)

	# ── Heartwarming Finale Result Banner Overlay ──
	_result_overlay = CenterContainer.new()
	_result_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_result_overlay.visible = false
	_result_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	stage_stack.add_child(_result_overlay)

	var res_card := PanelContainer.new()
	res_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	res_card.custom_minimum_size = Vector2(610.0, 224.0)
	res_card.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(22, 16))
	_result_overlay.add_child(res_card)

	var res_vb := VBoxContainer.new()
	res_vb.add_theme_constant_override("separation", 8)
	res_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	res_card.add_child(res_vb)

	_result_title_lbl = PopuhovoTheme.make_label("", 18, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, true)
	_result_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_result_title_lbl.add_theme_color_override("font_outline_color", Color(0.14, 0.06, 0.04, 0.95))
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

	var pie_ico := TextureRect.new()
	pie_ico.texture = TEX_BERRY_PIE
	pie_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pie_ico.custom_minimum_size = Vector2(20, 20)
	pie_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pie_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rew_row.add_child(pie_ico)

	_result_stats_lbl = PopuhovoTheme.make_label("", 13, Color("#dbd2c2"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	res_vb.add_child(_result_stats_lbl)

	var res_btns := HBoxContainer.new()
	res_btns.alignment = BoxContainer.ALIGNMENT_CENTER
	res_btns.add_theme_constant_override("separation", 12)
	res_vb.add_child(res_btns)

	_result_replay_btn = _make_compact_btn("Сыграть ещё", Vector2(186, 40), 15)
	_result_replay_btn.pressed.connect(_on_start_or_replay_pressed)
	res_btns.add_child(_result_replay_btn)

	var res_close_btn := _make_compact_btn("Закрыть [Esc]", Vector2(148, 40), 14)
	res_close_btn.pressed.connect(close_modal)
	res_btns.add_child(res_close_btn)

	# ── Bottom Dash & Cleanliness Status Strip ──
	var meter_panel := PanelContainer.new()
	meter_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	meter_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(14, 8))
	root_vbox.add_child(meter_panel)

	var meter_row := HBoxContainer.new()
	meter_row.add_theme_constant_override("separation", 10)
	meter_panel.add_child(meter_row)

	var m_ico := TextureRect.new()
	m_ico.texture = DarkSideArt.get_berry_stash_tex()
	m_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	m_ico.custom_minimum_size = Vector2(22, 22)
	m_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	m_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	m_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	meter_row.add_child(m_ico)

	var m_lbl := PopuhovoTheme.make_label("Заряд «Фыр-переката»:", 14, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	m_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	meter_row.add_child(m_lbl)

	_dash_bar = ProgressBar.new()
	_dash_bar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_dash_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dash_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_dash_bar.custom_minimum_size = Vector2(230, 22)
	_dash_bar.min_value = 0.0
	_dash_bar.max_value = 100.0
	_dash_bar.value = 100.0
	_dash_bar.show_percentage = false
	var bar_styles: Dictionary = PopuhovoTheme.make_bar_styles("ui_bar_crown.png")
	var bg_style: StyleBoxTexture = bar_styles.get("bg", null) as StyleBoxTexture
	var fill_style: StyleBoxTexture = bar_styles.get("fill", null) as StyleBoxTexture
	if bg_style != null:
		_dash_bar.add_theme_stylebox_override("background", bg_style)
	if fill_style != null:
		_dash_bar.add_theme_stylebox_override("fill", fill_style)
	meter_row.add_child(_dash_bar)

	_dash_status_lbl = PopuhovoTheme.make_label("Готов!", 14, Color("#c8f5b8"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_dash_status_lbl.custom_minimum_size = Vector2(76, 0)
	_dash_status_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	meter_row.add_child(_dash_status_lbl)

	_mood_lbl = PopuhovoTheme.make_label("Трепушок готовится к шалости!", 13, Color("#f2e6c2"), HORIZONTAL_ALIGNMENT_RIGHT, false, false)
	_mood_lbl.custom_minimum_size = Vector2(236, 0)
	_mood_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	meter_row.add_child(_mood_lbl)

	# ── Action Buttons Row + Controls Legend ──
	var act_row := HBoxContainer.new()
	act_row.add_theme_constant_override("separation", 10)
	root_vbox.add_child(act_row)

	_dash_btn = _make_compact_btn("Фыр-перекат! [Space]", Vector2(218, 40), 14)
	_dash_btn.pressed.connect(_on_dash_btn_pressed)
	act_row.add_child(_dash_btn)

	_action_btn = _make_compact_btn("▶ Начать шалость!", Vector2(198, 40), 14)
	_action_btn.pressed.connect(_on_start_or_replay_pressed)
	act_row.add_child(_action_btn)

	var hint_lbl := PopuhovoTheme.make_label(
		"[WASD] / [↑↓←→] / мышь — бег · [Space] / Правый щелчок — Фыр-перекат · 0 проигрышей!",
		12,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_RIGHT,
		false,
		true
	)
	hint_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	act_row.add_child(hint_lbl)


func _make_compact_btn(text: String, min_size: Vector2 = Vector2(120, 38), font_size: int = 14) -> Button:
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
	btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_button_style("ui_btn_compact_normal.png", 14, 8, true))
	btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_button_style("ui_btn_compact_hover.png", 14, 8, true))
	var p_st := PopuhovoTheme.make_button_style("ui_btn_compact_pressed.png", 14, 8, true)
	p_st.content_margin_top += 1
	p_st.content_margin_bottom = maxf(8.0, p_st.content_margin_bottom - 1.0)
	btn.add_theme_stylebox_override("pressed", p_st)
	btn.add_theme_stylebox_override("disabled", PopuhovoTheme.make_button_style("ui_btn_compact_disabled.png", 14, 8, true))
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())
	return btn


# ==============================================================================
# ACTIONS, FINALE REWARDS & HUD SYNC
# ==============================================================================

func _on_dash_btn_pressed() -> void:
	if _stage != null and _stage.phase == "playing":
		_stage.trigger_dash()


func _on_start_or_replay_pressed() -> void:
	_rewards_granted = false
	if _intro_overlay != null:
		_intro_overlay.visible = false
	if _result_overlay != null:
		_result_overlay.visible = false
	if _stage != null:
		_stage.start_run()


func _on_run_started() -> void:
	if _intro_overlay != null:
		_intro_overlay.visible = false
	if _result_overlay != null:
		_result_overlay.visible = false
	_refresh_controls_hud()


func _on_run_finished(final_score: int, berries: int, final_soap_hits: int, survived: bool) -> void:
	var reward_buttons: int = 3 if berries < 10 else 5
	var btn_word: String = "радужные пуговки" if reward_buttons == 3 else "радужных пуговок"
	var is_new_best: bool = false
	var first_milestone: bool = false
	if not _rewards_granted:
		_rewards_granted = true
		FluffSystem.add_rainbow_buttons(reward_buttons)
		FluffSystem.add_item("strawberry", 2, true)
		is_new_best = FluffSystem.record_minigame_score("dark_side_trepuh", final_score)
		first_milestone = FluffSystem.award_crown_milestone("minigame_dark_side_first", 2)
		var toast_txt: String = "♥ На тёмной стороне! Мыльный обнимаш: +%d %s и Клубника ×2!" % [reward_buttons, btn_word]
		if first_milestone:
			toast_txt += " (+2% Короны!)"
		EventBus.toast_message.emit(toast_txt)

	if survived:
		_result_title_lbl.text = "★ Король проказников — но всё равно обнят и накормлен пирогом! ★"
		_result_title_lbl.add_theme_color_override("font_color", Color("#ffe86b"))
		_result_sub_lbl.text = "Ты продержался все 30 секунд в терновнике! Солнечный и Полуночный в восторге от твоей ловкости, всё равно устроили «Мыльный обнимаш!» и принесли тёплый ягодный пирог!"
	else:
		_result_title_lbl.text = "♥ Отмыт до блеска и зацелован до пушистости! ♥"
		_result_title_lbl.add_theme_color_override("font_color", Color("#ffc2eb"))
		_result_sub_lbl.text = "Три мыльных пузыря сделали своё доброе дело! Ворчливый трепушок сияет чистотой, мурчит в объятьях Солнечного и Полуночного и делит с ними сладкий ягодный пирог!"

	var mile_suffix: String = " · +2% Короны!" if first_milestone else ""
	_result_reward_lbl.text = "+%d %s · Клубника ×2%s" % [reward_buttons, btn_word, mile_suffix]

	var best_sc: int = int(FluffSystem.minigame_best_scores.get("dark_side_trepuh", final_score))
	var best_tag: String = " ★ Новый рекорд!" if is_new_best else ""
	_result_stats_lbl.text = "Счёт: %d · Рекорд: %d%s · Ягодок: %d · Чистота: %d/3" % [
		final_score,
		best_sc,
		best_tag,
		berries,
		final_soap_hits,
	]

	if _result_overlay != null:
		_result_overlay.visible = true
	_refresh_record_badge()
	_refresh_controls_hud()


func _refresh_record_badge() -> void:
	if _record_lbl != null:
		var best_sc: int = int(FluffSystem.minigame_best_scores.get("dark_side_trepuh", 0))
		_record_lbl.text = "Рекорд: %d" % best_sc


func _refresh_controls_hud() -> void:
	if _stage == null:
		return
	var cd_pct: float = clampf(1.0 - (_stage.dash_cooldown / DASH_COOLDOWN), 0.0, 1.0) * 100.0
	if _dash_bar != null:
		_dash_bar.value = cd_pct
	if _dash_status_lbl != null:
		if _stage.dash_timer > 0.0:
			_dash_status_lbl.text = "Кувырк!"
			_dash_status_lbl.add_theme_color_override("font_color", Color("#ffe875"))
		elif _stage.dash_cooldown <= 0.0:
			_dash_status_lbl.text = "Готов!"
			_dash_status_lbl.add_theme_color_override("font_color", Color("#c8f5b8"))
		else:
			_dash_status_lbl.text = "%.1fс" % _stage.dash_cooldown
			_dash_status_lbl.add_theme_color_override("font_color", Color("#b8e8ff"))

	if _mood_lbl != null:
		if _stage.phase == "intro":
			_mood_lbl.text = "Трепушок готовится к шалости!"
			_mood_lbl.add_theme_color_override("font_color", Color("#f2e6c2"))
		elif _stage.phase == "finale_hug" or _stage.phase == "finished":
			_mood_lbl.text = "Мыльный обнимаш и ягодный пирог!"
			_mood_lbl.add_theme_color_override("font_color", Color("#ffc8ec"))
		elif _stage.soap_hits == 0:
			_mood_lbl.text = "Хитрый чумазик на охоте за ягодами!"
			_mood_lbl.add_theme_color_override("font_color", Color("#d4f5be"))
		elif _stage.soap_hits == 1:
			_mood_lbl.text = "Чуть в пенке — зато пахнет мятой!"
			_mood_lbl.add_theme_color_override("font_color", Color("#b8f0ff"))
		else:
			_mood_lbl.text = "Почти сияет чистотой! Держись!"
			_mood_lbl.add_theme_color_override("font_color", Color("#ffd4f5"))

	var playing: bool = _stage.phase == "playing"
	if _dash_btn != null:
		_dash_btn.disabled = (not playing) or _stage.dash_cooldown > 0.0 or _stage.dash_timer > 0.0
		_dash_btn.text = "Фыр-перекат! [Space]" if _stage.dash_cooldown <= 0.0 else "Перекат (%.1fс)" % _stage.dash_cooldown
	if _action_btn != null:
		if _stage.phase == "intro":
			_action_btn.text = "▶ Начать шалость!"
		elif _stage.phase == "playing" or _stage.phase == "finale_hug":
			_action_btn.text = "← Заново"
		else:
			_action_btn.text = "Сыграть ещё"
