class_name BelyashMinigameOverlay
extends Control

## «Испытание беляшами · Донеси горячую корзинку!»
## Interactive 16-bit side-scrolling flight arcade modal where the Popushok carries a steaming
## belyash basket from the Hollow Bakery to Puhsteval Square while fighting the Temptation Meter!

const PANEL_SIZE := Vector2(980.0, 600.0)
const STAGE_SIZE := Vector2(880.0, 340.0)
const COURSE_DURATION := 28.0
const MAX_BITES := 4
const RESIST_COOLDOWN_SEC := 0.55
const RESIST_REDUCE_PCT := 28.0

# 16-Bit Pixel Textures (runtime-loaded safely for newly added PNGs without .import sidecars yet)
const PATH_BELYASH_ICON := "res://assets/original/icons/item_belyash_hot.png"
const PATH_BELYASH_BASKET := "res://assets/original/ui/prop_belyash_basket.png"
const PATH_SKY_BG := "res://assets/original/ui/minigame_belyash_sky_bg.png"
const PATH_HILLS_MID := "res://assets/original/ui/minigame_belyash_hills_mid.png"
const PATH_GROUND_STRIP := "res://assets/original/ui/minigame_belyash_ground_strip.png"
const PATH_AROMA_CLOUD := "res://assets/original/ui/minigame_belyash_aroma_cloud.png"
const PATH_BRANCH_PROP := "res://assets/original/ui/minigame_belyash_branch.png"

const TEX_RAINBOW_BTN: Texture2D = preload("res://assets/original/icons/icon_rainbow_button.png")
const TEX_STAR_TROPHY: Texture2D = preload("res://assets/original/icons/icon_star_trophy.png")
const TEX_CEDAR_CONE: Texture2D = preload("res://assets/original/icons/forage_cedar_cone.png")
const TEX_MOSS_PILLOW: Texture2D = preload("res://assets/original/interior/decor_moss_pillow.png")
const TEX_STAR_BERRY: Texture2D = preload("res://assets/original/icons/icon_star_berry_gold.png")
const TEX_BAKERY_NEST: Texture2D = preload("res://assets/placeholder/glade_nest/nest_stump_bakery.png")
const TEX_STAGE_SQUARE: Texture2D = preload("res://assets/placeholder/glade_nest/village/stage_teatralnaya.png")
const TEX_LANTERN_POST: Texture2D = preload("res://assets/placeholder/glade_nest/village/lantern_post.png")
const TEX_FEAST_TABLE: Texture2D = preload("res://assets/original/interior/prop_berry_table.png")

const VILLAGE_SKYLINE_NESTS: Array[Texture2D] = [
	preload("res://assets/placeholder/glade_nest/nest_royal_snezhik.png"),
	preload("res://assets/placeholder/glade_nest/nest_gnezdyuh_kindergarten.png"),
	preload("res://assets/placeholder/glade_nest/nest_mushroom_healer.png"),
	preload("res://assets/placeholder/glade_nest/nest_pumpkin_autumn.png"),
	preload("res://assets/placeholder/glade_nest/nest_post_office.png"),
	preload("res://assets/placeholder/glade_nest/village/landmark_school_house.png"),
]

const VILLAGE_SKYLINE_TREES: Array[Texture2D] = [
	preload("res://assets/placeholder/glade_nest/tree_blossom_elder.png"),
	preload("res://assets/placeholder/glade_nest/tree_maple_amber.png"),
	preload("res://assets/placeholder/glade_nest/tree_birch_tall.png"),
	preload("res://assets/placeholder/glade_nest/tree_pine_ancient.png"),
	preload("res://assets/placeholder/glade_nest/tree_rowan_berries.png"),
]

const TEX_BABY_FLY: Array[Texture2D] = [
	preload("res://assets/original/ui/portrait_player_baby.png"),
	preload("res://assets/original/ui/portrait_player_baby.png"),
	preload("res://assets/original/ui/portrait_player_baby.png"),
]
const TEX_BABY_IDLE: Texture2D = preload("res://assets/original/ui/portrait_player_baby.png")
const TEX_BABY_BLINK: Texture2D = preload("res://assets/original/ui/portrait_player_baby_blink.png")
const TEX_BABY_TALK: Texture2D = preload("res://assets/original/ui/portrait_player_baby_talk.png")

const TEX_GOLD_FLY: Array[Texture2D] = [
	preload("res://assets/original/ui/portrait_player_gold.png"),
	preload("res://assets/original/ui/portrait_player_gold.png"),
	preload("res://assets/original/ui/portrait_player_gold.png"),
]
const TEX_GOLD_IDLE: Texture2D = preload("res://assets/original/ui/portrait_player_gold.png")
const TEX_GOLD_BLINK: Texture2D = preload("res://assets/original/ui/portrait_player_gold_blink.png")
const TEX_GOLD_TALK: Texture2D = preload("res://assets/original/ui/portrait_player_gold_talk.png")

const BITE_QUOTES: Array[String] = [
	"Ням-ням... ой, крылышки потяжелели!",
	"Крохотный кусочек не считается... ой, пузико!",
	"Ещё один кусь — и я круглый колобок!",
	"Ик!.. Зато самый вкусный полёт в жизни!",
]

const RESIST_QUOTES: Array[String] = [
	"Отвожу клювик! Сила воли!",
	"Не смотреть на корочку! Фух!",
	"Держусь! Донесу до площади!",
	"Аромат силён, но я сильнее!",
]

const CONE_QUOTES: Array[String] = [
	"Ой! Шишка-озорница!",
	"Ай! Корзинка встряхнулась!",
	"Осторожнее, веточка!",
]

# ==============================================================================
# SHARED 16-BIT ART, TEXTURE & WALNUT-GOLD PLAQUE HELPERS
# ==============================================================================

class BelyashArt extends RefCounted:
	static var _cached_belyash_icon: Texture2D
	static var _cached_belyash_basket: Texture2D
	static var _cached_sky_bg: Texture2D
	static var _cached_hills_mid: Texture2D
	static var _cached_ground_strip: Texture2D
	static var _cached_aroma_cloud: Texture2D
	static var _cached_branch_prop: Texture2D

	static func load_texture_safe(path: String, fallback_tex: Texture2D = null) -> Texture2D:
		if not path.is_empty():
			if ResourceLoader.exists(path):
				var loaded: Resource = ResourceLoader.load(path)
				if loaded is Texture2D:
					return loaded as Texture2D
			var abs_path: String = ProjectSettings.globalize_path(path)
			if FileAccess.file_exists(abs_path):
				var img := Image.new()
				if img.load(abs_path) == OK and not img.is_empty():
					return ImageTexture.create_from_image(img)
		return fallback_tex

	static func get_belyash_icon_tex() -> Texture2D:
		if _cached_belyash_icon == null:
			_cached_belyash_icon = load_texture_safe(PATH_BELYASH_ICON, TEX_STAR_TROPHY)
		return _cached_belyash_icon

	static func get_belyash_basket_tex() -> Texture2D:
		if _cached_belyash_basket == null:
			_cached_belyash_basket = load_texture_safe(PATH_BELYASH_BASKET, get_belyash_icon_tex())
		return _cached_belyash_basket

	static func get_sky_bg_tex() -> Texture2D:
		if _cached_sky_bg == null:
			_cached_sky_bg = load_texture_safe(PATH_SKY_BG)
		return _cached_sky_bg

	static func get_hills_mid_tex() -> Texture2D:
		if _cached_hills_mid == null:
			_cached_hills_mid = load_texture_safe(PATH_HILLS_MID)
		return _cached_hills_mid

	static func get_ground_strip_tex() -> Texture2D:
		if _cached_ground_strip == null:
			_cached_ground_strip = load_texture_safe(PATH_GROUND_STRIP)
		return _cached_ground_strip

	static func get_aroma_cloud_tex() -> Texture2D:
		if _cached_aroma_cloud == null:
			_cached_aroma_cloud = load_texture_safe(PATH_AROMA_CLOUD)
		return _cached_aroma_cloud

	static func get_branch_prop_tex() -> Texture2D:
		if _cached_branch_prop == null:
			_cached_branch_prop = load_texture_safe(PATH_BRANCH_PROP)
		return _cached_branch_prop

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


static func get_belyash_icon_tex() -> Texture2D:
	return BelyashArt.get_belyash_icon_tex()


static func get_belyash_basket_tex() -> Texture2D:
	return BelyashArt.get_belyash_basket_tex()


# ==============================================================================
# CRISP LINEAR CYRILLIC TEXT OVERLAY FOR THE FLIGHT STAGE
# ==============================================================================

class BelyashStageTextLayer extends Control:
	var owner_stage: Control

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		set_anchors_preset(Control.PRESET_FULL_RECT)

	func _draw_pill(rect: Rect2, fill_col: Color, border_col: Color, txt: String, font: Font, fsz: int, text_col: Color) -> void:
		BelyashArt.draw_walnut_plaque(self, rect, fill_col, border_col, 1.0)
		var base_y: float = rect.position.y + rect.size.y * 0.5 + float(fsz) * 0.34
		draw_string(font, Vector2(rect.position.x + 7.0, base_y + 1.0), txt, HORIZONTAL_ALIGNMENT_CENTER, maxf(10.0, rect.size.x - 14.0), fsz, Color(0.05, 0.02, 0.03, 0.82))
		draw_string(font, Vector2(rect.position.x + 6.0, base_y), txt, HORIZONTAL_ALIGNMENT_CENTER, maxf(10.0, rect.size.x - 14.0), fsz, text_col)

	func _draw() -> void:
		if owner_stage == null:
			return
		var st := owner_stage as BelyashFlightStageCanvas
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
		var warn_trim := Color("#e06848")

		# Top-Left: Score & Stars
		var left_rect := Rect2(12.0, 10.0, 198.0, 32.0)
		var left_txt: String = "Счёт: %d · ★%d" % [st.score, st.stars_collected]
		_draw_pill(left_rect, plaque_bg, gold_trim, left_txt, bold_font, 14, Color(1.0, 0.95, 0.78, 1.0))

		# Top-Center: Bakery -> Puhsteval Square progress bar
		var pct: int = clampi(int(round(st.progress * 100.0)), 0, 100)
		var mid_w: float = 360.0
		var mid_rect := Rect2((w - mid_w) * 0.5, 10.0, mid_w, 32.0)
		BelyashArt.draw_walnut_plaque(self, mid_rect, plaque_bg, Color("#e2b44b") if pct >= 90 else gold_trim, 1.0)
		var track_x: float = mid_rect.position.x + 74.0
		var track_w: float = mid_w - 176.0
		var track_y: float = mid_rect.position.y + 13.0
		draw_rect(Rect2(track_x, track_y, track_w, 7.0), Color(0.06, 0.04, 0.07, 0.92))
		var fill_w: float = track_w * clampf(st.progress, 0.0, 1.0)
		if fill_w > 1.0:
			draw_rect(Rect2(track_x + 1.0, track_y + 1.0, maxf(1.0, fill_w - 2.0), 5.0), Color("#f0be4a"))
			draw_rect(Rect2(track_x + 1.0, track_y + 1.0, maxf(1.0, fill_w - 2.0), 2.0), Color("#fff0a8", 0.7))
		draw_rect(Rect2(track_x, track_y, track_w, 7.0), Color("#c8973a", 0.75), false, 1.0)
		var marker_x: float = track_x + fill_w
		draw_circle(Vector2(marker_x, track_y + 3.5), 5.0, Color("#fff3bd"))
		draw_circle(Vector2(marker_x, track_y + 3.5), 3.0, Color("#d46a2c"))
		var lbl_y: float = mid_rect.position.y + 21.0
		draw_string(bold_font, Vector2(mid_rect.position.x + 8.0, lbl_y), "Пекарня", HORIZONTAL_ALIGNMENT_LEFT, 64.0, 12, Color(0.96, 0.89, 0.74, 0.95))
		draw_string(bold_font, Vector2(mid_rect.position.x + mid_w - 98.0, lbl_y), "Площадь %d%%" % pct, HORIZONTAL_ALIGNMENT_RIGHT, 90.0, 12, Color(1.0, 0.94, 0.68, 1.0))

		# Top-Right: Bites & Weight indicator
		var right_rect := Rect2(w - 216.0, 10.0, 204.0, 32.0)
		var weight_txt: String = "Укусов: %d/4 · Вес +%d" % [st.bites, st.bites]
		var right_border: Color = warn_trim if st.bites >= 3 else (Color("#e5a545") if st.bites >= 1 else gold_trim)
		var right_col: Color = Color("#ffbfa8") if st.bites >= 3 else (Color("#ffe2a8") if st.bites >= 1 else Color("#c9f5be"))
		_draw_pill(right_rect, plaque_bg, right_border, weight_txt, bold_font, 14, right_col)

		# Subtle aroma labels on approaching steam clouds
		for cl: Dictionary in st.aroma_clouds:
			var cx: float = float(cl.get("x", 0.0))
			var cy: float = float(cl.get("y", 0.0))
			var cr: float = float(cl.get("r", 34.0))
			if cx > -60.0 and cx < w + 60.0:
				var ctxt: String = "Аромат беляша!"
				draw_string(bold_font, Vector2(cx - 59.0, cy - cr - 5.0), ctxt, HORIZONTAL_ALIGNMENT_CENTER, 120.0, 11, Color(0.18, 0.09, 0.03, 0.80))
				draw_string(bold_font, Vector2(cx - 60.0, cy - cr - 6.0), ctxt, HORIZONTAL_ALIGNMENT_CENTER, 120.0, 11, Color(1.0, 0.92, 0.65, 0.95))

		# Popushok funny speech bubble
		if st.bubble_timer > 0.0 and not st.bubble_text.is_empty():
			var b_alpha: float = clampf(minf(st.bubble_timer * 2.5, 1.0), 0.0, 1.0)
			var bw: float = clampf(float(st.bubble_text.length()) * 7.6 + 26.0, 156.0, 320.0)
			var bh: float = 30.0
			var bx: float = clampf(st.player_x - bw * 0.35, 14.0, w - bw - 14.0)
			var by: float = clampf(st.player_y - 68.0 - (1.0 - b_alpha) * 10.0, 48.0, h - bh - 56.0)
			var brect := Rect2(bx, by, bw, bh)
			BelyashArt.draw_walnut_plaque(
				self,
				brect,
				Color(0.99, 0.95, 0.85, 0.96),
				Color("#b87c2e"),
				b_alpha
			)
			var b_font: Font = body_font if body_font != null else bold_font
			var by_text: float = brect.position.y + 20.0
			draw_string(b_font, Vector2(brect.position.x + 8.0, by_text), st.bubble_text, HORIZONTAL_ALIGNMENT_CENTER, bw - 16.0, 13, Color(0.16, 0.08, 0.03, b_alpha))

		# Floating score / star / willpower popups
		for pp: Dictionary in st.popups:
			var age: float = float(pp.get("age", 0.0))
			var max_age: float = maxf(0.01, float(pp.get("max_age", 0.95)))
			var t: float = clampf(age / max_age, 0.0, 1.0)
			var px: float = float(pp.get("x", 0.0))
			var py: float = float(pp.get("y", 0.0)) - t * 32.0
			var txt: String = str(pp.get("text", ""))
			var col: Color = pp.get("color", Color.WHITE) as Color
			var fsz: int = int(pp.get("size", 15))
			var alpha: float = 1.0 - pow(t, 1.7)
			draw_string(bold_font, Vector2(px - 119.0, py + 1.0), txt, HORIZONTAL_ALIGNMENT_CENTER, 240.0, fsz, Color(0.08, 0.04, 0.03, 0.86 * alpha))
			draw_string(bold_font, Vector2(px - 120.0, py), txt, HORIZONTAL_ALIGNMENT_CENTER, 240.0, fsz, Color(col.r, col.g, col.b, alpha))

		# Ready-to-launch inviting warm storybook parchment scroll card (clear of Bakery & Popushok!)
		if st.phase == "ready":
			var rw: float = 474.0
			var rh: float = 92.0
			var rrect := Rect2(w * 0.5 - rw * 0.5 + 86.0, 68.0, rw, rh)
			BelyashArt.draw_walnut_plaque(self, rrect, Color(0.985, 0.948, 0.855, 0.95), Color("#c99234"), 1.0)
			var r_title := "Донеси горячие беляши до Площади Пухстеваля!"
			var r_sub := "Нажми [Space], [W/S] или кликни по небу, чтобы взлететь!"
			var r_tip := "Обходи облака аромата и шишки · [R] отводит клювик · ★ дают ветерок"
			draw_string(bold_font, Vector2(rrect.position.x + 12.0, rrect.position.y + 30.0), r_title, HORIZONTAL_ALIGNMENT_CENTER, rw - 24.0, 16, Color("#4a240e"))
			var fsub: Font = body_font if body_font != null else bold_font
			draw_string(fsub, Vector2(rrect.position.x + 12.0, rrect.position.y + 54.0), r_sub, HORIZONTAL_ALIGNMENT_CENTER, rw - 24.0, 14, Color("#2f1a0d"))
			draw_string(fsub, Vector2(rrect.position.x + 12.0, rrect.position.y + 76.0), r_tip, HORIZONTAL_ALIGNMENT_CENTER, rw - 24.0, 12, Color("#6b4524"))

		# Bakery / Square landmark signposts when visible in frame (carved wood tag pill!)
		var bakery_sx: float = 78.0 - st.distance_px * 0.95
		if bakery_sx > -90.0 and bakery_sx < w + 60.0:
			var bx_tag: float = clampf(bakery_sx - 64.0, 12.0, w - 144.0)
			var btag := Rect2(bx_tag, h - 196.0, 128.0, 22.0)
			BelyashArt.draw_walnut_plaque(self, btag, Color(0.24, 0.13, 0.06, 0.88), Color("#dfb048"), 1.0)
			draw_string(bold_font, Vector2(btag.position.x + 6.0, btag.position.y + 15.0), "Пекарня в дупле", HORIZONTAL_ALIGNMENT_CENTER, btag.size.x - 12.0, 11, Color(1.0, 0.94, 0.74, 1.0))

		var sq_sx: float = st.get_square_screen_x()
		if sq_sx > -120.0 and sq_sx < w + 60.0:
			var sx_tag: float = clampf(sq_sx - 92.0, 12.0, w - 196.0)
			var stag := Rect2(sx_tag, h - 198.0, 184.0, 24.0)
			BelyashArt.draw_walnut_plaque(self, stag, Color(0.24, 0.13, 0.06, 0.90), Color("#f2c852"), 1.0)
			draw_string(bold_font, Vector2(stag.position.x + 6.0, stag.position.y + 16.0), "★ Площадь Пухстеваля ★", HORIZONTAL_ALIGNMENT_CENTER, stag.size.x - 12.0, 12, Color(1.0, 0.94, 0.60, 1.0))


# ==============================================================================
# 16-BIT SIDE-SCROLLING FLIGHT STAGE CANVAS
# ==============================================================================

class BelyashFlightStageCanvas extends Control:
	signal run_started()
	signal run_finished(score: int, bites: int, delivered: bool)
	signal state_changed()

	var phase: String = "ready"  # "ready" | "playing" | "pillow_landing" | "square_landing" | "finished"
	var clock: float = 0.0
	var run_elapsed: float = 0.0
	var progress: float = 0.0
	var distance_px: float = 0.0
	var score: int = 0
	var stars_collected: int = 0
	var bites: int = 0
	var temptation: float = 0.0
	var resist_cooldown: float = 0.0
	var invuln_timer: float = 0.0
	var in_aroma_cloud: bool = false

	# Player flight kinematics
	var player_x: float = 152.0
	var player_y: float = 172.0
	var player_vy: float = 0.0
	var player_rot: float = 0.0
	var wing_clock: float = 0.0
	var chubby_scale_x: float = 1.0
	var chubby_scale_y: float = 1.0
	var target_scale_x: float = 1.0
	var target_scale_y: float = 1.0
	var bite_squish: float = 0.0
	var sweat_timer: float = 0.0
	var basket_swing: float = 0.0
	var pillow_x: float = 340.0
	var pillow_bounce_t: float = 0.0
	var landing_elapsed: float = 0.0
	var landing_start_pos: Vector2 = Vector2.ZERO
	var finish_delivered: bool = false

	# Input flags driven by parent & mouse
	var hold_up: bool = false
	var hold_down: bool = false
	var hold_flap: bool = false
	var mouse_steering: bool = false
	var mouse_target_y: float = 172.0

	# Speech bubble
	var bubble_text: String = ""
	var bubble_timer: float = 0.0

	# Spawned entities & VFX
	var aroma_clouds: Array[Dictionary] = []  # {x, y, r, vx, phase, amp}
	var obstacles: Array[Dictionary] = []     # {x, y, vx, vy, r, kind, rot, hit}
	var stars: Array[Dictionary] = []         # {x, y, vx, phase, collected}
	var particles: Array[Dictionary] = []     # {x, y, vx, vy, col, sz, age, max_age, kind}
	var popups: Array[Dictionary] = []        # {x, y, text, color, age, max_age, size}
	var bg_clouds: Array[Dictionary] = []
	var nest_props: Array[Dictionary] = []
	var wildflowers: Array[Dictionary] = []

	var _spawn_aroma_cd: float = 1.6
	var _spawn_obs_cd: float = 2.4
	var _spawn_star_cd: float = 1.4
	var _passive_score_acc: float = 0.0
	var _steam_cd: float = 0.0
	var _bite_quote_idx: int = 0
	var _resist_quote_idx: int = 0
	var _hero_rig: Popushok3DAnimator.TurnRig
	var _resist_turn_timer: float = 0.0
	var _bite_look_timer: float = 0.0
	var _flap_boost_timer: float = 0.0
	var _text_layer: BelyashStageTextLayer

	func _init() -> void:
		clip_contents = true
		custom_minimum_size = STAGE_SIZE
		size = STAGE_SIZE
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_init_scenery()
		_sync_hero_rig(true)
		_text_layer = BelyashStageTextLayer.new()
		_text_layer.owner_stage = self
		add_child(_text_layer)

	func _sync_hero_rig(reset_pose: bool = false) -> void:
		var want_species: String = "player_gold" if FluffSystem.is_gold_crown() else "player_baby"
		if _hero_rig == null:
			_hero_rig = Popushok3DAnimator.TurnRig.new(want_species, 1.0)
			_hero_rig.auto_face_velocity = false
			_hero_rig.set_facing(1.0, 0.72, false)
			_hero_rig.last_pos = Vector2(player_x, player_y)
		else:
			if _hero_rig.species_id != want_species:
				_hero_rig.apply_species_palette(want_species)
			_hero_rig.auto_face_velocity = false
			if reset_pose:
				_hero_rig.spin_remaining = 0.0
				_hero_rig.squash = Vector2.ONE
				_hero_rig.set_yaw_direct(0.72)
				_hero_rig.last_pos = Vector2(player_x, player_y)

	func _get_hero_anim_mode() -> String:
		match phase:
			"ready", "playing", "square_landing":
				return "fly"
			"pillow_landing":
				return "tumble"
			"finished":
				return "hop" if finish_delivered else "idle"
			_:
				return "fly"

	func on_flap_visual() -> void:
		if phase != "playing":
			return
		_sync_hero_rig(false)
		_hero_rig.trigger_hop_squash(0.88, 1.14)
		_hero_rig.wing_phase = fmod(_hero_rig.wing_phase + 1.55, TAU * 16.0)
		_flap_boost_timer = 0.24

	func _init_scenery() -> void:
		bg_clouds.clear()
		nest_props.clear()
		# Curated repeating Popuhovo village skyline (real hand-pixelled nests + fairytale trees!)
		for i in range(6):
			nest_props.append({
				"x": 265.0 + float(i) * 235.0,
				"nest_idx": i % VILLAGE_SKYLINE_NESTS.size(),
				"tree_idx": i % VILLAGE_SKYLINE_TREES.size(),
				"tree_dx": -88.0 if (i % 2 == 0) else 86.0,
				"has_lantern": (i % 2 == 0),
			})
		wildflowers.clear()

	func reset_to_ready() -> void:
		phase = "ready"
		run_elapsed = 0.0
		progress = 0.0
		distance_px = 0.0
		score = 0
		stars_collected = 0
		bites = 0
		temptation = 0.0
		resist_cooldown = 0.0
		invuln_timer = 0.0
		in_aroma_cloud = false
		player_x = 188.0
		player_y = 152.0
		player_vy = 0.0
		player_rot = 0.0
		chubby_scale_x = 1.0
		chubby_scale_y = 1.0
		target_scale_x = 1.0
		target_scale_y = 1.0
		bite_squish = 0.0
		sweat_timer = 0.0
		basket_swing = 0.0
		landing_elapsed = 0.0
		pillow_bounce_t = 0.0
		finish_delivered = false
		hold_up = false
		hold_down = false
		hold_flap = false
		mouse_steering = false
		bubble_text = ""
		bubble_timer = 0.0
		aroma_clouds.clear()
		obstacles.clear()
		stars.clear()
		particles.clear()
		popups.clear()
		_spawn_aroma_cd = 1.2
		_spawn_obs_cd = 2.0
		_spawn_star_cd = 0.9
		_passive_score_acc = 0.0
		_bite_quote_idx = 0
		_resist_quote_idx = 0
		_resist_turn_timer = 0.0
		_bite_look_timer = 0.0
		_flap_boost_timer = 0.0
		_sync_hero_rig(true)
		queue_redraw()
		if _text_layer != null:
			_text_layer.queue_redraw()
		state_changed.emit()

	func start_run() -> void:
		reset_to_ready()
		phase = "playing"
		player_vy = -70.0
		_sync_hero_rig(false)
		_hero_rig.set_facing(1.0, 1.05, false)
		_hero_rig.trigger_hop_squash(0.88, 1.14)
		_flap_boost_timer = 0.26
		show_bubble("Вылетаем! Держу корзинку крепко!", 2.2)
		AudioSystem.play_chirp("royal_popuh")
		run_started.emit()
		state_changed.emit()

	func flap_impulse() -> void:
		if phase == "ready":
			start_run()
			return
		if phase != "playing":
			return
		var lift: float = -175.0 + float(bites) * 16.0
		player_vy = minf(player_vy - 110.0, lift)
		on_flap_visual()
		_spawn_wing_feathers(3)

	func resist_temptation() -> bool:
		if phase != "playing" or resist_cooldown > 0.0:
			return false
		resist_cooldown = RESIST_COOLDOWN_SEC
		var before: float = temptation
		temptation = maxf(0.0, temptation - RESIST_REDUCE_PCT)
		sweat_timer = 0.95
		_bite_look_timer = 0.0
		_resist_turn_timer = 0.72
		_sync_hero_rig(false)
		_hero_rig.set_facing(-1.0, 1.52, false)
		var q: String = RESIST_QUOTES[_resist_quote_idx % RESIST_QUOTES.size()]
		_resist_quote_idx += 1
		show_bubble(q, 1.5)
		var reduced: int = int(round(before - temptation))
		if reduced > 0:
			add_popup(player_x + 12.0, player_y - 36.0, "-%d%% соблазна!" % reduced, Color("#8ce8ff"), 14)
		else:
			add_popup(player_x + 12.0, player_y - 36.0, "Крепкая воля!", Color("#b4f7c5"), 14)
		for i in range(6):
			var ang: float = -PI * 0.8 + float(i) * 0.32
			particles.append({
				"x": player_x + randf_range(-10.0, 12.0),
				"y": player_y - 16.0 + randf_range(-6.0, 6.0),
				"vx": cos(ang) * randf_range(38.0, 76.0),
				"vy": sin(ang) * randf_range(38.0, 76.0) - 24.0,
				"col": Color("#8ce6ff") if (i % 2 == 0) else Color("#eefaff"),
				"sz": 4.0,
				"age": 0.0,
				"max_age": 0.65,
				"kind": "sweat",
			})
		AudioSystem.play_chirp("snezhik")
		state_changed.emit()
		return true

	func take_bite(voluntary: bool = false) -> void:
		if phase != "playing":
			return
		bites = mini(MAX_BITES, bites + 1)
		temptation = 0.0
		target_scale_x = 1.0 + float(bites) * 0.16
		target_scale_y = 1.0 + float(bites) * 0.06
		bite_squish = 1.0
		player_vy += 45.0
		_resist_turn_timer = 0.0
		_bite_look_timer = 0.62
		_sync_hero_rig(false)
		_hero_rig.set_facing(1.0, 0.35, false)
		_hero_rig.trigger_hop_squash(1.22, 0.82)
		AudioSystem.play_belyash_bite()

		# Golden pastry crumbs + rosy cheek sparkles
		var crumb_cols: Array[Color] = [Color("#f2be5c"), Color("#d68934"), Color("#ffdf94"), Color("#b86426")]
		for i in range(18):
			var ang: float = randf_range(-PI, PI)
			var spd: float = randf_range(45.0, 145.0)
			particles.append({
				"x": player_x + 8.0 + randf_range(-8.0, 8.0),
				"y": player_y + 12.0 + randf_range(-6.0, 8.0),
				"vx": cos(ang) * spd,
				"vy": sin(ang) * spd - 35.0,
				"col": crumb_cols[i % crumb_cols.size()],
				"sz": randf_range(3.0, 5.5),
				"age": 0.0,
				"max_age": randf_range(0.55, 1.05),
				"kind": "crumb",
			})

		var q_idx: int = clampi(bites - 1, 0, BITE_QUOTES.size() - 1)
		show_bubble(BITE_QUOTES[q_idx], 2.2)
		var pop_label: String = "Хрум! Вес +%d" % bites if not voluntary else "Ням! Добровольный кусь!"
		add_popup(player_x, player_y - 42.0, pop_label, Color("#ffd17a"), 16)

		if bites >= MAX_BITES:
			# Transform into a blissfully round rolling fluff-ball and gently land on a soft pillow!
			phase = "pillow_landing"
			finish_delivered = false
			landing_elapsed = 0.0
			landing_start_pos = Vector2(player_x, player_y)
			pillow_x = clampf(player_x + 165.0, 260.0, size.x - 160.0)
			target_scale_x = 1.62
			target_scale_y = 1.32
			hold_up = false
			hold_down = false
			hold_flap = false
			mouse_steering = false
			AudioSystem.play_purr()
		state_changed.emit()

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

	func get_square_screen_x() -> float:
		# Scrolls gracefully onto the right side as progress approaches 1.0
		var rem: float = 1.0 - progress
		return size.x - 140.0 + rem * 1850.0

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.pressed:
					if phase == "ready":
						start_run()
					if phase == "playing":
						mouse_steering = true
						mouse_target_y = clampf(mb.position.y, 64.0, size.y - 68.0)
						flap_impulse()
					accept_event()
				else:
					mouse_steering = false
		elif event is InputEventMouseMotion and mouse_steering and phase == "playing":
			var mm := event as InputEventMouseMotion
			mouse_target_y = clampf(mm.position.y, 64.0, size.y - 68.0)

	func _spawn_wing_feathers(count: int) -> void:
		for _i in range(count):
			particles.append({
				"x": player_x - 16.0 + randf_range(-8.0, 8.0),
				"y": player_y + randf_range(-10.0, 10.0),
				"vx": randf_range(-95.0, -45.0),
				"vy": randf_range(-25.0, 25.0),
				"col": Color("#fff8e0"),
				"sz": 3.5,
				"age": 0.0,
				"max_age": 0.45,
				"kind": "sparkle",
			})

	func _spawn_aroma_cloud() -> void:
		var y_min: float = 78.0
		var y_max: float = maxf(y_min + 20.0, size.y - 98.0)
		aroma_clouds.append({
			"x": size.x + 68.0,
			"y": randf_range(y_min, y_max),
			"base_y": 0.0,
			"r": randf_range(30.0, 40.0),
			"vx": randf_range(122.0, 164.0),
			"phase": randf_range(0.0, TAU),
			"amp": randf_range(10.0, 22.0),
		})
		aroma_clouds[aroma_clouds.size() - 1]["base_y"] = float(aroma_clouds[aroma_clouds.size() - 1]["y"])

	func _spawn_obstacle() -> void:
		var y_min: float = 72.0
		var y_max: float = maxf(y_min + 20.0, size.y - 90.0)
		var kind: String = "cone" if randf() < 0.65 else "branch"
		obstacles.append({
			"x": size.x + 48.0,
			"y": randf_range(y_min, y_max),
			"vx": randf_range(172.0, 225.0),
			"vy": randf_range(-24.0, 24.0),
			"r": 16.0 if kind == "cone" else 18.0,
			"kind": kind,
			"rot": randf_range(-0.3, 0.3),
			"hit": false,
		})

	func _spawn_star() -> void:
		var y_min: float = 68.0
		var y_max: float = maxf(y_min + 20.0, size.y - 92.0)
		stars.append({
			"x": size.x + 42.0,
			"y": randf_range(y_min, y_max),
			"vx": randf_range(148.0, 182.0),
			"phase": randf_range(0.0, TAU),
			"collected": false,
		})

	func step(delta: float) -> void:
		clock += delta
		wing_clock += delta * (9.5 - float(bites) * 0.9)
		if bubble_timer > 0.0:
			bubble_timer = maxf(0.0, bubble_timer - delta)
		if resist_cooldown > 0.0:
			resist_cooldown = maxf(0.0, resist_cooldown - delta)
		if invuln_timer > 0.0:
			invuln_timer = maxf(0.0, invuln_timer - delta)
		if sweat_timer > 0.0:
			sweat_timer = maxf(0.0, sweat_timer - delta)
		if bite_squish > 0.0:
			bite_squish = maxf(0.0, bite_squish - delta * 2.8)
		if _flap_boost_timer > 0.0:
			_flap_boost_timer = maxf(0.0, _flap_boost_timer - delta)

		_sync_hero_rig(false)

		chubby_scale_x = lerpf(chubby_scale_x, target_scale_x + sin(bite_squish * PI) * 0.14, clampf(delta * 9.0, 0.0, 1.0))
		chubby_scale_y = lerpf(chubby_scale_y, target_scale_y - sin(bite_squish * PI) * 0.10, clampf(delta * 9.0, 0.0, 1.0))

		# Drift background clouds softly in all phases
		var cloud_mul: float = 1.0 if phase == "playing" else 0.35
		for c: Dictionary in bg_clouds:
			var nx: float = float(c.get("x", 0.0)) - float(c.get("spd", 15.0)) * delta * cloud_mul
			var cw: float = float(c.get("w", 70.0))
			if nx < -cw - 24.0:
				nx = size.x + 40.0
			c["x"] = nx

		# Update particles & popups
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
				vy += 260.0 * delta
			elif kind == "steam":
				vy -= 18.0 * delta
				vx *= (1.0 - delta * 0.8)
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

		# Basket steam wisps
		_steam_cd -= delta
		if _steam_cd <= 0.0 and phase != "finished":
			_steam_cd = 0.14 if phase == "playing" else 0.24
			particles.append({
				"x": player_x + 4.0 + randf_range(-6.0, 6.0),
				"y": player_y + 22.0 * chubby_scale_y,
				"vx": randf_range(-42.0, -14.0) if phase == "playing" else randf_range(-10.0, 10.0),
				"vy": randf_range(-34.0, -18.0),
				"col": Color("#fff5d4", 0.72),
				"sz": randf_range(4.0, 7.0),
				"age": 0.0,
				"max_age": 0.95,
				"kind": "steam",
			})

		match phase:
			"ready":
				player_y = 152.0 + sin(clock * 3.0) * 7.0
				player_rot = sin(clock * 2.4) * 0.04
				basket_swing = sin(clock * 3.0 - 0.6) * 0.08
				var sway_yaw: float = 0.66 + sin(clock * 1.45) * 0.36
				_hero_rig.target_yaw = sway_yaw
				_hero_rig.facing_sign = 1.0
				_hero_rig.step(delta, Vector2(player_x, player_y), "fly", 48.0)
				_hero_rig.gait_phase = fmod(_hero_rig.gait_phase + delta * 5.2, TAU * 16.0)
			"playing":
				_step_playing(delta)
			"pillow_landing":
				_step_pillow_landing(delta)
			"square_landing":
				_step_square_landing(delta)
			"finished":
				if finish_delivered:
					if not _hero_rig.is_spinning():
						var cel_yaw: float = sin(clock * 2.1) * 0.44
						_hero_rig.target_yaw = cel_yaw
						_hero_rig.facing_sign = 1.0 if cel_yaw >= 0.0 else -1.0
					_hero_rig.step(delta, Vector2(player_x, player_y), "hop", 0.0)
				else:
					_hero_rig.target_yaw = 0.24 + sin(clock * 1.3) * 0.14
					_hero_rig.facing_sign = 1.0
					_hero_rig.step(delta, Vector2(player_x, player_y), "idle", 0.0)

		queue_redraw()
		if _text_layer != null:
			_text_layer.queue_redraw()

	func _step_playing(delta: float) -> void:
		run_elapsed += delta
		var speed_mul: float = clampf(1.0 - float(bites) * 0.11, 0.56, 1.0)
		var scroll_speed: float = 155.0 * speed_mul
		distance_px += scroll_speed * delta
		progress = clampf(progress + (delta / COURSE_DURATION) * speed_mul, 0.0, 1.0)

		# Passive flight points
		_passive_score_acc += delta * (6.0 * speed_mul)
		if _passive_score_acc >= 1.0:
			var add_pts: int = int(floor(_passive_score_acc))
			_passive_score_acc -= float(add_pts)
			score += add_pts

		# Scroll village skyline nests & trees gracefully across the hills
		for np: Dictionary in nest_props:
			var nx: float = float(np.get("x", 0.0)) - scroll_speed * 0.58 * delta
			if nx < -150.0:
				nx += 6.0 * 235.0
			np["x"] = nx

		# Vertical kinematics — heavier & slower as bites grow!
		var gravity: float = 72.0 + float(bites) * 52.0
		var max_vy: float = 245.0 - float(bites) * 24.0
		var steer_accel: float = 690.0 - float(bites) * 75.0
		if hold_up:
			player_vy -= steer_accel * delta
		elif hold_down:
			player_vy += steer_accel * delta
		elif hold_flap:
			player_vy -= (steer_accel * 0.88) * delta
		elif mouse_steering:
			var dy: float = mouse_target_y - player_y
			var desired_vy: float = clampf(dy * 5.2, -max_vy, max_vy)
			player_vy = lerpf(player_vy, desired_vy, clampf(delta * (7.5 - float(bites) * 0.9), 0.0, 1.0))
		else:
			player_vy += gravity * delta
			player_vy *= pow(0.32, delta)

		player_vy = clampf(player_vy, -max_vy, max_vy)
		player_y += player_vy * delta
		var min_y: float = 64.0
		var max_y: float = size.y - 68.0
		if player_y < min_y:
			player_y = min_y
			player_vy = maxf(0.0, player_vy * 0.25)
		elif player_y > max_y:
			player_y = max_y
			player_vy = minf(0.0, player_vy * 0.25)

		player_rot = clampf(player_vy * 0.0014, -0.26, 0.28)
		basket_swing = lerpf(basket_swing, clampf(-player_vy * 0.0018, -0.24, 0.24), clampf(delta * 7.0, 0.0, 1.0))

		# Drive persistent 3D TurnRig cruising yaw, resist-away turn, bite look-down & wing boost
		var was_resisting: bool = _resist_turn_timer > 0.0
		if _resist_turn_timer > 0.0:
			_resist_turn_timer = maxf(0.0, _resist_turn_timer - delta)
			if _resist_turn_timer <= 0.0 and was_resisting and _bite_look_timer <= 0.0:
				_hero_rig.set_facing(1.0, 1.05, false)
		var was_biting: bool = _bite_look_timer > 0.0
		if _bite_look_timer > 0.0:
			_bite_look_timer = maxf(0.0, _bite_look_timer - delta)
			if _bite_look_timer <= 0.0 and was_biting and _resist_turn_timer <= 0.0:
				_hero_rig.set_facing(1.0, 1.05, false)
		if _resist_turn_timer <= 0.0 and _bite_look_timer <= 0.0 and not _hero_rig.is_spinning():
			_hero_rig.facing_sign = 1.0
			_hero_rig.target_yaw = 1.05
		_hero_rig.step(delta, Vector2(player_x, player_y), "fly", 160.0)
		_hero_rig.gait_phase = fmod(_hero_rig.gait_phase + delta * 5.8, TAU * 16.0)
		if _flap_boost_timer > 0.0:
			_hero_rig.wing_phase = fmod(_hero_rig.wing_phase + delta * 14.0, TAU * 16.0)

		# Spawn clouds, obstacles, and wind-gust stars (pause spawns near finish square)
		if progress < 0.90:
			_spawn_aroma_cd -= delta
			if _spawn_aroma_cd <= 0.0:
				_spawn_aroma_cloud()
				_spawn_aroma_cd = randf_range(1.85, 2.85)

			_spawn_obs_cd -= delta
			if _spawn_obs_cd <= 0.0:
				_spawn_obstacle()
				_spawn_obs_cd = randf_range(2.15, 3.25)

			_spawn_star_cd -= delta
			if _spawn_star_cd <= 0.0:
				_spawn_star()
				_spawn_star_cd = randf_range(1.65, 2.45)

		# Passive tempting aroma from the warm basket in our own paws
		var passive_aroma: float = 4.6 + float(bites) * 0.55
		in_aroma_cloud = false
		var p_pos := Vector2(player_x, player_y)
		var p_hit_r: float = 24.0 + float(bites) * 3.0

		# Step Aroma Clouds
		for i in range(aroma_clouds.size() - 1, -1, -1):
			var cl: Dictionary = aroma_clouds[i]
			var cx: float = float(cl.get("x", 0.0)) - float(cl.get("vx", 140.0)) * speed_mul * delta
			var ph: float = float(cl.get("phase", 0.0)) + delta * 1.9
			var cy: float = float(cl.get("base_y", 150.0)) + sin(ph) * float(cl.get("amp", 14.0))
			var cr: float = float(cl.get("r", 34.0))
			cl["x"] = cx
			cl["y"] = cy
			cl["phase"] = ph
			if cx < -cr - 45.0:
				aroma_clouds.remove_at(i)
				continue
			if p_pos.distance_to(Vector2(cx, cy)) <= cr + p_hit_r * 0.72:
				in_aroma_cloud = true

		if in_aroma_cloud:
			temptation += (passive_aroma + 24.0) * delta
		else:
			temptation += passive_aroma * delta

		# Step Pine-cones & Twigs
		for i in range(obstacles.size() - 1, -1, -1):
			var ob: Dictionary = obstacles[i]
			var ox: float = float(ob.get("x", 0.0)) - float(ob.get("vx", 190.0)) * speed_mul * delta
			var oy: float = float(ob.get("y", 150.0)) + float(ob.get("vy", 0.0)) * delta
			ob["x"] = ox
			ob["y"] = oy
			ob["rot"] = float(ob.get("rot", 0.0)) + delta * 2.6
			if ox < -50.0:
				obstacles.remove_at(i)
				continue
			var already_hit: bool = bool(ob.get("hit", false))
			if not already_hit and invuln_timer <= 0.0:
				var obr: float = float(ob.get("r", 16.0))
				if p_pos.distance_to(Vector2(ox, oy)) <= obr + p_hit_r * 0.78:
					ob["hit"] = true
					invuln_timer = 0.90
					temptation = minf(100.0, temptation + 14.0)
					score = maxi(0, score - 10)
					player_vy = -125.0 if player_y > oy else 115.0
					_hero_rig.trigger_hop_squash(1.20, 0.82)
					AudioSystem.play_boing()
					var cq: String = CONE_QUOTES[randi() % CONE_QUOTES.size()]
					show_bubble(cq, 1.5)
					add_popup(ox, oy - 18.0, "Ой! +14% соблазна", Color("#ffb085"), 14)
					for _k in range(8):
						particles.append({
							"x": ox,
							"y": oy,
							"vx": randf_range(-90.0, 90.0),
							"vy": randf_range(-90.0, 40.0),
							"col": Color("#8b5a2b") if (_k % 2 == 0) else Color("#6ea854"),
							"sz": 4.0,
							"age": 0.0,
							"max_age": 0.55,
							"kind": "crumb",
						})

		# Step Golden Wind-Gust Stars
		for i in range(stars.size() - 1, -1, -1):
			var st_d: Dictionary = stars[i]
			var sx: float = float(st_d.get("x", 0.0)) - float(st_d.get("vx", 165.0)) * speed_mul * delta
			var ph: float = float(st_d.get("phase", 0.0)) + delta * 4.2
			var sy: float = float(st_d.get("y", 140.0)) + sin(ph) * 0.45
			st_d["x"] = sx
			st_d["y"] = sy
			st_d["phase"] = ph
			if sx < -40.0 or bool(st_d.get("collected", false)):
				stars.remove_at(i)
				continue
			if p_pos.distance_to(Vector2(sx, sy)) <= 22.0 + p_hit_r:
				st_d["collected"] = true
				stars_collected += 1
				score += 25
				temptation = maxf(0.0, temptation - 10.0)
				progress = minf(1.0, progress + 0.015)
				_resist_turn_timer = 0.0
				_bite_look_timer = 0.0
				_hero_rig.facing_sign = 1.0
				_hero_rig.target_yaw = 1.05
				_hero_rig.trigger_spin(1.0, 1.0, 12.5)
				AudioSystem.play_berry_pick()
				add_popup(sx, sy - 16.0, "+25 ★ Ветерок!", Color("#ffe875"), 15)
				for k in range(10):
					var ang: float = float(k) * (TAU / 10.0)
					particles.append({
						"x": sx,
						"y": sy,
						"vx": cos(ang) * randf_range(50.0, 110.0),
						"vy": sin(ang) * randf_range(50.0, 110.0),
						"col": Color("#fff08a") if (k % 2 == 0) else Color("#ffffff"),
						"sz": 4.0,
						"age": 0.0,
						"max_age": 0.55,
						"kind": "sparkle",
					})

		# Check Temptation == 100% -> Chubby Bite!
		if temptation >= 100.0:
			take_bite(false)
			if phase != "playing":
				return

		# Check Square Delivery (100%)
		if progress >= 1.0:
			progress = 1.0
			phase = "square_landing"
			finish_delivered = true
			landing_elapsed = 0.0
			landing_start_pos = Vector2(player_x, player_y)
			hold_up = false
			hold_down = false
			hold_flap = false
			mouse_steering = false
			_resist_turn_timer = 0.0
			_bite_look_timer = 0.0
			_hero_rig.facing_sign = 1.0
			_hero_rig.target_yaw = 0.34
			_hero_rig.trigger_spin(1.0, 1.0, 10.0)
			if bites == 0:
				score += 120
				show_bubble("Ура!! Ни единого укуса — идеальная доставка!", 3.2)
				add_popup(player_x + 40.0, player_y - 44.0, "+120 ★ Стойкость!", Color("#ffe86b"), 17)
			else:
				score += maxi(20, 70 - bites * 15)
				show_bubble("Долетели! Корзинка почти целая!", 3.2)
			AudioSystem.play_celebrate_chord()
			for k in range(22):
				var ang: float = randf_range(0.0, TAU)
				particles.append({
					"x": player_x + 30.0,
					"y": player_y,
					"vx": cos(ang) * randf_range(60.0, 160.0),
					"vy": sin(ang) * randf_range(60.0, 150.0) - 40.0,
					"col": Color("#ffea70") if (k % 3 == 0) else (Color("#ff9ec4") if (k % 3 == 1) else Color("#9cf5c8")),
					"sz": 5.0,
					"age": 0.0,
					"max_age": 1.15,
					"kind": "sparkle",
				})
		state_changed.emit()

	func _step_pillow_landing(delta: float) -> void:
		landing_elapsed += delta
		var dur: float = 1.45
		var t: float = clampf(landing_elapsed / dur, 0.0, 1.0)
		var ground_y: float = size.y - 68.0
		var ease_t: float = 1.0 - pow(1.0 - t, 2.0)
		player_x = lerpf(landing_start_pos.x, pillow_x, ease_t)
		var arc_y: float = lerpf(landing_start_pos.y, ground_y, t)
		var bounce: float = 0.0
		if t > 0.65:
			var bt: float = (t - 0.65) / 0.35
			bounce = -absf(sin(bt * PI * 2.0)) * (1.0 - bt) * 26.0
		player_y = arc_y + bounce
		player_rot = sin(t * PI * 4.0) * 0.28 * (1.0 - t)
		_hero_rig.step(delta, Vector2(player_x, player_y), "tumble", 120.0)
		if landing_elapsed >= dur:
			phase = "finished"
			player_rot = 0.0
			_bite_look_timer = 0.0
			_resist_turn_timer = 0.0
			_hero_rig.spin_remaining = 0.0
			_hero_rig.set_facing(1.0, 0.24, false)
			_hero_rig.trigger_hop_squash(1.24, 0.78)
			show_bubble("Хрр-пух... мягкая подушка и тёплый животик!", 4.0)
			run_finished.emit(score, bites, false)

	func _step_square_landing(delta: float) -> void:
		landing_elapsed += delta
		var dur: float = 1.15
		var t: float = clampf(landing_elapsed / dur, 0.0, 1.0)
		var ease_t: float = 1.0 - pow(1.0 - t, 3.0)
		var target_x: float = minf(size.x - 195.0, get_square_screen_x() - 36.0)
		var target_y: float = size.y - 78.0
		player_x = lerpf(landing_start_pos.x, target_x, ease_t)
		player_y = lerpf(landing_start_pos.y, target_y, ease_t)
		player_rot = lerpf(player_rot, 0.0, clampf(delta * 8.0, 0.0, 1.0))
		_hero_rig.step(delta, Vector2(player_x, player_y), "fly", 110.0)
		if landing_elapsed >= dur:
			phase = "finished"
			_hero_rig.facing_sign = 1.0
			_hero_rig.target_yaw = 0.25
			_hero_rig.trigger_spin(1.0, 1.0, 10.0)
			run_finished.emit(score, bites, true)

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 8.0 or h <= 8.0:
			return

		# 1. Bespoke 16-bit golden-morning Popuhovo sky + volumetric clouds + misty fairy peaks
		var sky_tex: Texture2D = BelyashArt.get_sky_bg_tex()
		if sky_tex != null:
			draw_texture_rect(sky_tex, Rect2(0.0, 0.0, w, h), false)
		else:
			draw_rect(Rect2(0.0, 0.0, w, h), Color("#8ecce6"))

		# Subtle animated warm golden sun pulse over the painted sun
		var sun_pos := Vector2(w * (358.0 / 440.0), h * (52.0 / 170.0))
		var sun_pulse: float = 0.85 + 0.15 * sin(clock * 2.0)
		draw_circle(sun_pos, 42.0 * sun_pulse, Color(1.0, 0.96, 0.72, 0.12))

		# 2. Seamlessly tiling midground rolling emerald woodland hills (parallax 0.28x)
		var hills_tex: Texture2D = BelyashArt.get_hills_mid_tex()
		if hills_tex != null:
			var hill_w: float = w
			var hill_h: float = 208.0
			var hill_y: float = h - hill_h
			var hill_shift: float = fmod(distance_px * 0.28, hill_w)
			draw_texture_rect(hills_tex, Rect2(-hill_shift, hill_y, hill_w, hill_h), false)
			draw_texture_rect(hills_tex, Rect2(hill_w - hill_shift, hill_y, hill_w, hill_h), false)

		# 3. Foreground lush 16-bit meadow strip & cobblestone Popuhovo lane (parallax 1.0x)
		var ground_tex: Texture2D = BelyashArt.get_ground_strip_tex()
		if ground_tex != null:
			var g_w: float = w
			var g_h: float = 108.0
			var g_y: float = h - g_h
			var g_shift: float = fmod(distance_px * 1.0, g_w)
			draw_texture_rect(ground_tex, Rect2(-g_shift, g_y, g_w, g_h), false)
			draw_texture_rect(ground_tex, Rect2(g_w - g_shift, g_y, g_w, g_h), false)

		# 4. REAL Hand-Pixelled Popuhovo Village Skyline (trees, lanterns & canonical nests!)
		var ridge_y: float = h - 76.0
		var sq_x: float = get_square_screen_x()
		var bakery_x: float = 78.0 - distance_px * 0.95
		for np: Dictionary in nest_props:
			var nx: float = floorf(float(np.get("x", 0.0)))
			if nx < -140.0 or nx > w + 140.0:
				continue
			# Keep clear breathing room around starting Bakery and destination Square!
			if absf(nx - bakery_x) < 125.0 or absf(nx - sq_x) < 145.0:
				continue
			var t_idx: int = int(np.get("tree_idx", 0)) % VILLAGE_SKYLINE_TREES.size()
			var t_tex: Texture2D = VILLAGE_SKYLINE_TREES[t_idx]
			if t_tex != null:
				var tw: float = float(t_tex.get_width()) * 0.62
				var th: float = float(t_tex.get_height()) * 0.62
				var tx: float = nx + float(np.get("tree_dx", -84.0))
				draw_circle(Vector2(tx, ridge_y - 2.0), tw * 0.30, Color(0.10, 0.20, 0.08, 0.22))
				draw_texture_rect(t_tex, Rect2(floorf(tx - tw * 0.5), floorf(ridge_y - th + 6.0), tw, th), false)

			var n_idx: int = int(np.get("nest_idx", 0)) % VILLAGE_SKYLINE_NESTS.size()
			var n_tex: Texture2D = VILLAGE_SKYLINE_NESTS[n_idx]
			if n_tex != null:
				var sc: float = 0.62
				var nw: float = float(n_tex.get_width()) * sc
				var nh: float = float(n_tex.get_height()) * sc
				draw_circle(Vector2(nx, ridge_y), nw * 0.36, Color(0.10, 0.20, 0.08, 0.24))
				draw_texture_rect(n_tex, Rect2(floorf(nx - nw * 0.5), floorf(ridge_y - nh + 8.0), nw, nh), false)

			if bool(np.get("has_lantern", false)) and TEX_LANTERN_POST != null:
				var lw: float = float(TEX_LANTERN_POST.get_width()) * 0.72
				var lh: float = float(TEX_LANTERN_POST.get_height()) * 0.72
				var lx: float = nx + 44.0
				draw_texture_rect(TEX_LANTERN_POST, Rect2(floorf(lx - lw * 0.5), floorf(ridge_y - lh + 12.0), lw, lh), false)
				draw_circle(Vector2(lx, ridge_y - lh + 20.0), 10.0, Color(1.0, 0.90, 0.50, 0.20))

		# 5. Starting Hollow-Oak Bakery (REAL nest_stump_bakery.png + animated chimney smoke!)
		if bakery_x > -130.0:
			var by: float = h - 72.0
			var bw: float = float(TEX_BAKERY_NEST.get_width()) * 0.92
			var bh: float = float(TEX_BAKERY_NEST.get_height()) * 0.92
			draw_circle(Vector2(bakery_x, by + 2.0), bw * 0.42, Color(0.10, 0.20, 0.08, 0.26))
			draw_texture_rect(TEX_BAKERY_NEST, Rect2(floorf(bakery_x - bw * 0.5), floorf(by - bh + 12.0), bw, bh), false)
			# Cozy curling bakery chimney puffs drifting up into morning sky
			for s_i in range(4):
				var sp: float = fmod(clock * 0.35 + float(s_i) * 0.25, 1.0)
				var smx: float = bakery_x - 16.0 + sin(clock * 2.2 + float(s_i)) * 4.0 - sp * 14.0
				var smy: float = by - bh + 10.0 - sp * 34.0
				var sm_a: float = sin(sp * PI) * 0.58
				draw_circle(Vector2(smx, smy), 4.0 + sp * 5.0, Color(1.0, 0.97, 0.88, sm_a))

		# 6. Destination Puhsteval Square (REAL stage_teatralnaya.png + feast table + lanterns + bunting!)
		if sq_x < w + 160.0:
			var sy: float = h - 72.0
			var stw: float = float(TEX_STAGE_SQUARE.get_width()) * 1.35
			var sth: float = float(TEX_STAGE_SQUARE.get_height()) * 1.35
			draw_circle(Vector2(sq_x, sy + 2.0), stw * 0.44, Color(0.10, 0.20, 0.08, 0.26))
			draw_texture_rect(TEX_STAGE_SQUARE, Rect2(floorf(sq_x - stw * 0.5), floorf(sy - sth + 12.0), stw, sth), false)
			# Flanking glowing festival lanterns + overhead festive pennant garland
			var lw: float = float(TEX_LANTERN_POST.get_width()) * 0.92
			var lh: float = float(TEX_LANTERN_POST.get_height()) * 0.92
			for lx: float in [sq_x - 68.0, sq_x + 68.0]:
				draw_texture_rect(TEX_LANTERN_POST, Rect2(floorf(lx - lw * 0.5), floorf(sy - lh + 10.0), lw, lh), false)
				draw_circle(Vector2(lx, sy - lh + 20.0), 16.0, Color(1.0, 0.90, 0.52, 0.28))
			var bunt_cols: Array[Color] = [Color("#f06c7a"), Color("#ffd966"), Color("#7be0a0"), Color("#74c7f0")]
			var prev_b := Vector2(sq_x - 66.0, sy - lh + 22.0)
			for bi in range(1, 9):
				var t_b: float = float(bi) / 8.0
				var bx_b: float = lerpf(sq_x - 66.0, sq_x + 66.0, t_b)
				var by_b: float = sy - lh + 22.0 + sin(t_b * PI) * 14.0
				var cur_b := Vector2(bx_b, by_b)
				draw_line(prev_b, cur_b, Color("#5c3618"), 1.5)
				if bi < 8:
					var flag := PackedVector2Array([cur_b + Vector2(-5.0, 0.0), cur_b + Vector2(5.0, 0.0), cur_b + Vector2(0.0, 9.0)])
					draw_colored_polygon(flag, bunt_cols[bi % bunt_cols.size()])
				prev_b = cur_b
			# Welcoming berry feast table in front of stage
			if TEX_FEAST_TABLE != null:
				var ftw: float = float(TEX_FEAST_TABLE.get_width()) * 1.15
				var fth: float = float(TEX_FEAST_TABLE.get_height()) * 1.15
				draw_texture_rect(TEX_FEAST_TABLE, Rect2(floorf(sq_x - ftw * 0.5), floorf(sy - fth + 18.0), ftw, fth), false)

		# 7. Soft Mossy Pillow if in 4-bite landing or pillow finish
		if (phase == "pillow_landing" or (phase == "finished" and not finish_delivered)):
			var py_pil: float = h - 56.0
			draw_circle(Vector2(pillow_x, py_pil + 10.0), 38.0, Color(0.12, 0.24, 0.08, 0.35))
			draw_texture_rect(TEX_MOSS_PILLOW, Rect2(pillow_x - 44.0, py_pil - 26.0, 88.0, 56.0), false)

		# 8. Hand-Pixelled Golden Aroma Temptation Clouds
		var aroma_cloud_tex: Texture2D = BelyashArt.get_aroma_cloud_tex()
		var aroma_belyash_tex: Texture2D = BelyashArt.get_belyash_icon_tex()
		for cl: Dictionary in aroma_clouds:
			var cx: float = float(cl.get("x", 0.0))
			var cy: float = float(cl.get("y", 0.0))
			var cr: float = float(cl.get("r", 34.0))
			var pulse: float = 0.94 + 0.06 * sin(clock * 4.5 + float(cl.get("phase", 0.0)))
			var cw: float = cr * 2.75 * pulse
			var ch: float = cr * 2.05 * pulse
			draw_circle(Vector2(cx, cy), cr * 1.15 * pulse, Color("#ffd478", 0.16))
			if aroma_cloud_tex != null:
				draw_texture_rect(aroma_cloud_tex, Rect2(floorf(cx - cw * 0.5), floorf(cy - ch * 0.5), cw, ch), false, Color(1.0, 1.0, 1.0, 0.92))
			if aroma_belyash_tex != null:
				draw_texture_rect(aroma_belyash_tex, Rect2(floorf(cx - 13.0), floorf(cy - 10.0), 26.0, 26.0), false, Color(1.0, 0.98, 0.90, 0.84))

		# 9. Golden Wind-Gust Stars (16-bit golden star-berry collectible + pulsing aura & wind ribbons!)
		var star_tex: Texture2D = TEX_STAR_BERRY if TEX_STAR_BERRY != null else TEX_STAR_TROPHY
		for st_d: Dictionary in stars:
			var sx: float = float(st_d.get("x", 0.0))
			var sy: float = float(st_d.get("y", 0.0))
			var ph: float = float(st_d.get("phase", 0.0))
			for w_i in range(3):
				var wy: float = sy + (float(w_i) - 1.0) * 6.0 + sin(ph + float(w_i)) * 2.0
				draw_line(Vector2(sx + 15.0, wy), Vector2(sx + 42.0 - float(w_i) * 6.0, wy), Color("#fff8c9", 0.72), 2.0)
			var pulse: float = sin(ph * 1.6)
			var glow_r: float = 19.0 + pulse * 3.0
			draw_circle(Vector2(sx, sy), glow_r, Color("#ffdf5a", 0.28))
			draw_circle(Vector2(sx, sy), glow_r * 0.68, Color("#fff7bd", 0.36))
			if star_tex != null:
				var tilt: float = sin(ph * 1.3) * 0.11
				draw_set_transform(Vector2(floorf(sx), floorf(sy)), tilt, Vector2.ONE)
				draw_texture_rect(star_tex, Rect2(-15.0, -15.0, 30.0, 30.0), false)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			# Tiny twinkling 4-point pixel sparkle crosses around the star so it pops vividly against the sky
			var sp_a1: float = clampf(0.55 + 0.45 * sin(ph * 2.4), 0.0, 1.0)
			var sp1 := Vector2(floorf(sx - 12.0), floorf(sy - 11.0))
			draw_rect(Rect2(sp1.x - 1.0, sp1.y - 3.0, 2.0, 7.0), Color(1.0, 0.98, 0.76, sp_a1))
			draw_rect(Rect2(sp1.x - 3.0, sp1.y - 1.0, 7.0, 2.0), Color(1.0, 0.98, 0.76, sp_a1))
			var sp_a2: float = clampf(0.45 + 0.50 * cos(ph * 2.1), 0.0, 1.0)
			var sp2 := Vector2(floorf(sx + 12.0), floorf(sy + 9.0))
			draw_rect(Rect2(sp2.x, sp2.y - 2.0, 2.0, 5.0), Color(1.0, 1.0, 0.90, sp_a2))
			draw_rect(Rect2(sp2.x - 2.0, sp2.y, 5.0, 2.0), Color(1.0, 1.0, 0.90, sp_a2))

		# 10. Cheeky Gliding Pine-Cones & Hand-Pixelled Leafy Oak Twigs
		var branch_tex: Texture2D = BelyashArt.get_branch_prop_tex()
		for ob: Dictionary in obstacles:
			var ox: float = float(ob.get("x", 0.0))
			var oy: float = float(ob.get("y", 0.0))
			var kind: String = str(ob.get("kind", "cone"))
			var hit_alpha: float = 0.45 if bool(ob.get("hit", false)) else 1.0
			if kind == "cone":
				draw_set_transform(Vector2(ox, oy), float(ob.get("rot", 0.0)), Vector2.ONE)
				draw_texture_rect(TEX_CEDAR_CONE, Rect2(-18.0, -18.0, 36.0, 36.0), false, Color(1.0, 1.0, 1.0, hit_alpha))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			else:
				draw_set_transform(Vector2(ox, oy), sin(clock * 4.0 + ox * 0.05) * 0.14, Vector2.ONE)
				if branch_tex != null:
					draw_texture_rect(branch_tex, Rect2(-32.0, -16.0, 64.0, 32.0), false, Color(1.0, 1.0, 1.0, hit_alpha))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# 11. Winged Flying Popushok + Prominent Steaming Belyash Basket!
		_draw_player_popushok()

		# 12. Particles (steam, golden crumbs, willpower sweat drops, star sparkles)
		for p: Dictionary in particles:
			var age: float = float(p.get("age", 0.0))
			var max_age: float = maxf(0.01, float(p.get("max_age", 0.6)))
			var alpha: float = 1.0 - (age / max_age)
			var col: Color = p.get("col", Color.WHITE) as Color
			var sz: float = float(p.get("sz", 4.0))
			var px: float = floorf(float(p.get("x", 0.0)))
			var py: float = floorf(float(p.get("y", 0.0)))
			var kind: String = str(p.get("kind", "sparkle"))
			if kind == "steam":
				draw_circle(Vector2(px, py), sz * (0.8 + (1.0 - alpha) * 0.8), Color(col.r, col.g, col.b, col.a * alpha))
			elif kind == "sweat":
				draw_rect(Rect2(px - sz * 0.5, py - sz * 0.7, sz, sz * 1.4), Color(col.r, col.g, col.b, alpha))
			else:
				draw_rect(Rect2(px - sz * 0.5, py - sz * 0.5, sz, sz), Color(col.r, col.g, col.b, alpha))

		# 13. Inner carved walnut-gold bezel frame
		BelyashArt.draw_inner_bezel(self, w, h)

	func _draw_player_popushok() -> void:
		_sync_hero_rig(false)
		var is_gold: bool = FluffSystem.is_gold_crown()
		var hero_tex: Texture2D = TEX_GOLD_IDLE if is_gold else TEX_BABY_IDLE
		var hero_blink: Texture2D = TEX_GOLD_BLINK if is_gold else TEX_BABY_BLINK
		var hero_talk: Texture2D = TEX_GOLD_TALK if is_gold else TEX_BABY_TALK

		var blink_alpha: float = 1.0
		if invuln_timer > 0.0 and int(floor(invuln_timer * 18.0)) % 2 == 0:
			blink_alpha = 0.55

		var hero_pos := Vector2(player_x, player_y)
		var hero_draw_size := Vector2(68.0 * chubby_scale_x, 68.0 * chubby_scale_y)
		var tint := Color(1.0, 1.0, 1.0, blink_alpha)
		if in_aroma_cloud:
			tint = Color(1.0, 0.94, 0.88, blink_alpha)

		var ground_y: float = size.y - 34.0
		var active_mode: String = _get_hero_anim_mode()
		var climb_tilt: float = clampf(player_vy * 0.0010, -0.20, 0.22) if phase == "playing" else player_rot
		var is_talking_now: bool = (bubble_timer > 0.0) or (_bite_look_timer > 0.0)

		var draw_opts: Dictionary = {
			"draw_wings": true,
			"draw_paws": true,
			"draw_shadow": true,
			"altitude_px": maxf(0.0, ground_y - hero_pos.y),
			"shadow_y_offset": 0.0,
			"shadow_color": Color(0.14, 0.12, 0.08, 0.28 * blink_alpha),
			"modulate": tint,
			"extra_rot": climb_tilt,
			"is_talking": is_talking_now,
			"blink_tex": hero_blink,
			"talk_tex": hero_talk,
			"slices": 10,
		}
		Popushok3DAnimator.draw_popushok_3d(self, hero_tex, hero_pos, hero_draw_size, _hero_rig, active_mode, draw_opts)

		var pivot_y: float = hero_pos.y - _hero_rig.hop_px
		var body_rot: float = _hero_rig.tilt_rad + climb_tilt
		var yaw_cos: float = cos(wrapf(_hero_rig.yaw, -PI, PI))
		var yaw_sin: float = sin(wrapf(_hero_rig.yaw, -PI, PI))

		# Rosy happy blush cheeks (only when front face is visible, tracking 3D yaw!)
		if bites >= 1 and yaw_cos >= Popushok3DAnimator.FRONT_COS_MIN:
			draw_set_transform(Vector2(player_x, pivot_y), body_rot, Vector2.ONE)
			var blush_a: float = clampf((0.26 + float(bites) * 0.12) * yaw_cos, 0.0, 0.72)
			var shift_x: float = yaw_sin * 9.0 * chubby_scale_x
			draw_circle(Vector2(-10.0 * chubby_scale_x + shift_x, 4.0), 4.5 + float(bites), Color("#ff7e9c", blush_a))
			draw_circle(Vector2(14.0 * chubby_scale_x + shift_x, 4.0), 4.5 + float(bites), Color("#ff7e9c", blush_a))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Heroic willpower sweat-drop near the temple!
		if sweat_timer > 0.0 or temptation >= 70.0:
			draw_set_transform(Vector2(player_x, pivot_y), body_rot, Vector2.ONE)
			var sw_side: float = -1.0 if _resist_turn_timer > 0.0 else 1.0
			var sw_y: float = -18.0 + fmod(clock * 22.0, 9.0)
			draw_circle(Vector2(20.0 * chubby_scale_x * sw_side, sw_y), 4.5, Color("#73d9ff", 0.92))
			draw_circle(Vector2(20.0 * chubby_scale_x * sw_side - 1.0, sw_y - 1.0), 1.8, Color("#ffffff", 0.95))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Prominent steaming woven belyash picnic basket suspended by golden twine beneath kicking paws!
		var basket_tex: Texture2D = BelyashArt.get_belyash_basket_tex()
		if not (phase == "finished" and not finish_delivered):
			var paw_y: float = pivot_y + 24.0 * chubby_scale_y
			var paw_l := Vector2(player_x - 7.0, paw_y)
			var paw_r := Vector2(player_x + 11.0, paw_y)
			var b_pos := Vector2(player_x + 3.0 + basket_swing * 18.0, pivot_y + 40.0 * chubby_scale_y)
			draw_line(paw_l, b_pos + Vector2(-8.0, -14.0), Color("#d9a23b", blink_alpha), 2.0)
			draw_line(paw_r, b_pos + Vector2(8.0, -14.0), Color("#d9a23b", blink_alpha), 2.0)
			draw_set_transform(b_pos, basket_swing, Vector2.ONE)
			if basket_tex != null:
				draw_texture_rect(basket_tex, Rect2(-22.0, -22.0, 44.0, 44.0), false, Color(1.0, 1.0, 1.0, blink_alpha))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			if basket_tex != null:
				draw_texture_rect(basket_tex, Rect2(pillow_x + 36.0, size.y - 72.0, 38.0, 38.0), false)


# ==============================================================================
# MODAL CONTROLLER
# ==============================================================================

var _book: PanelContainer
var _record_lbl: Label
var _stage: BelyashFlightStageCanvas
var _tempt_bar: ProgressBar
var _tempt_pct_lbl: Label
var _tempt_mood_lbl: Label
var _resist_btn: Button
var _bite_btn: Button
var _launch_btn: Button
var _bar_style_calm: StyleBoxTexture
var _bar_style_warn: StyleBoxTexture
var _using_warn_bar: bool = false

# Crisp result banner overlay layered over the stage on finish
var _result_overlay: CenterContainer
var _result_title_lbl: Label
var _result_sub_lbl: Label
var _result_reward_lbl: Label
var _result_stats_lbl: Label
var _result_replay_btn: Button


func _init() -> void:
	name = "BelyashMinigameOverlay"


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()

	if not EventBus.belyash_minigame_requested.is_connected(open_modal):
		EventBus.belyash_minigame_requested.connect(open_modal)
	if not EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.connect(close_modal)
	if not EventBus.game_loaded.is_connected(_on_state_reset):
		EventBus.game_loaded.connect(_on_state_reset)
	if not EventBus.new_game_started.is_connected(_on_state_reset):
		EventBus.new_game_started.connect(_on_state_reset)


func _exit_tree() -> void:
	if EventBus.belyash_minigame_requested.is_connected(open_modal):
		EventBus.belyash_minigame_requested.disconnect(open_modal)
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
	_refresh_controls_hud()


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
	_refresh_controls_hud()
	PopuhovoTheme.sync_modal_lock(get_parent())
	EventBus.ui_modal_changed.emit(true)


func close_modal() -> void:
	if not visible:
		return
	if _stage != null:
		_stage.hold_up = false
		_stage.hold_down = false
		_stage.hold_flap = false
		_stage.mouse_steering = false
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

		# Flight controls (pressed & released)
		if _stage != null:
			var is_up: bool = phys == KEY_W or phys == KEY_UP or logk == KEY_W or logk == KEY_UP
			var is_down: bool = phys == KEY_S or phys == KEY_DOWN or logk == KEY_S or logk == KEY_DOWN
			var is_space: bool = phys == KEY_SPACE or logk == KEY_SPACE
			if is_up:
				_stage.hold_up = kev.pressed
				if kev.pressed and not kev.echo:
					if _stage.phase == "ready":
						_stage.start_run()
					elif _stage.phase == "playing":
						_stage.on_flap_visual()
				get_viewport().set_input_as_handled()
				return
			if is_down:
				_stage.hold_down = kev.pressed
				if kev.pressed and not kev.echo and _stage.phase == "ready":
					_stage.start_run()
				get_viewport().set_input_as_handled()
				return
			if is_space:
				_stage.hold_flap = kev.pressed
				if kev.pressed and not kev.echo:
					if _stage.phase == "finished":
						_on_replay_pressed()
					else:
						_stage.flap_impulse()
				get_viewport().set_input_as_handled()
				return

			if kev.pressed and not kev.echo:
				if phys == KEY_R or phys == KEY_F or logk == KEY_R or logk == KEY_F:
					_on_resist_pressed()
					get_viewport().set_input_as_handled()
					return
				if phys == KEY_B or logk == KEY_B:
					_on_bite_pressed()
					get_viewport().set_input_as_handled()
					return
				if phys == KEY_ENTER or phys == KEY_KP_ENTER or logk == KEY_ENTER or logk == KEY_KP_ENTER:
					if _stage.phase == "ready" or _stage.phase == "finished":
						_on_replay_pressed()
					get_viewport().set_input_as_handled()
					return

		# Block all other gameplay hotkeys while modal is open
		get_viewport().set_input_as_handled()


# ==============================================================================
# UI CONSTRUCTION
# ==============================================================================

func _build_ui() -> void:
	# Warm dusk backdrop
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
	root_vbox.add_theme_constant_override("separation", 8)
	_book.add_child(root_vbox)

	# ── Header Row ──
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	root_vbox.add_child(hdr)

	var ico := TextureRect.new()
	ico.texture = get_belyash_icon_tex()
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.custom_minimum_size = Vector2(34, 34)
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(ico)

	var title_lbl := PopuhovoTheme.make_label(
		"Испытание беляшами · Донеси горячую корзинку!",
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

	_record_lbl = PopuhovoTheme.make_label("Рекорд: 0 · Чистых: 0", 13, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	rec_row.add_child(_record_lbl)

	var close_btn := _make_compact_btn("✕ [Esc]", Vector2(82, 36), 13)
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(close_modal)
	hdr.add_child(close_btn)

	# ── Carved Walnut Bezel + 880×340 Flight Arcade Stage ──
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

	_stage = BelyashFlightStageCanvas.new()
	_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stage.run_started.connect(_on_run_started)
	_stage.run_finished.connect(_on_run_finished)
	_stage.state_changed.connect(_refresh_controls_hud)
	stage_stack.add_child(_stage)

	# Result Banner Overlay (hidden until run finishes)
	_result_overlay = CenterContainer.new()
	_result_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_result_overlay.visible = false
	_result_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	stage_stack.add_child(_result_overlay)

	var res_card := PanelContainer.new()
	res_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	res_card.custom_minimum_size = Vector2(540.0, 214.0)
	res_card.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(22, 16))
	_result_overlay.add_child(res_card)

	var res_vb := VBoxContainer.new()
	res_vb.add_theme_constant_override("separation", 8)
	res_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	res_card.add_child(res_vb)

	_result_title_lbl = PopuhovoTheme.make_label("★ Идеальный Стойкий Беляшеносец! ★", 20, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, true)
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

	_result_replay_btn = _make_compact_btn("✦ Сыграть ещё", Vector2(184, 40), 15)
	_result_replay_btn.pressed.connect(_on_replay_pressed)
	res_btns.add_child(_result_replay_btn)

	var res_close_btn := _make_compact_btn("Закрыть [Esc]", Vector2(146, 40), 14)
	res_close_btn.pressed.connect(close_modal)
	res_btns.add_child(res_close_btn)

	# ── Temptation Meter Row («Шкала соблазна») ──
	var meter_panel := PanelContainer.new()
	meter_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	meter_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(14, 8))
	root_vbox.add_child(meter_panel)

	var meter_row := HBoxContainer.new()
	meter_row.add_theme_constant_override("separation", 10)
	meter_panel.add_child(meter_row)

	var m_ico := TextureRect.new()
	m_ico.texture = get_belyash_icon_tex()
	m_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	m_ico.custom_minimum_size = Vector2(22, 22)
	m_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	m_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	m_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	meter_row.add_child(m_ico)

	var m_lbl := PopuhovoTheme.make_label("Шкала соблазна:", 15, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	m_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	meter_row.add_child(m_lbl)

	_tempt_bar = ProgressBar.new()
	_tempt_bar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_tempt_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tempt_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_tempt_bar.custom_minimum_size = Vector2(260, 22)
	_tempt_bar.min_value = 0.0
	_tempt_bar.max_value = 100.0
	_tempt_bar.value = 0.0
	_tempt_bar.show_percentage = false
	var calm_styles: Dictionary = PopuhovoTheme.make_bar_styles("ui_bar_crown.png")
	var warn_styles: Dictionary = PopuhovoTheme.make_bar_styles("ui_bar_warn.png")
	_bar_style_calm = calm_styles.get("fill", null) as StyleBoxTexture
	_bar_style_warn = warn_styles.get("fill", null) as StyleBoxTexture
	var bg_style: StyleBoxTexture = calm_styles.get("bg", null) as StyleBoxTexture
	if bg_style != null:
		_tempt_bar.add_theme_stylebox_override("background", bg_style)
	if _bar_style_calm != null:
		_tempt_bar.add_theme_stylebox_override("fill", _bar_style_calm)
	meter_row.add_child(_tempt_bar)

	_tempt_pct_lbl = PopuhovoTheme.make_label("0%", 15, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_tempt_pct_lbl.custom_minimum_size = Vector2(46, 0)
	_tempt_pct_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	meter_row.add_child(_tempt_pct_lbl)

	_tempt_mood_lbl = PopuhovoTheme.make_label("Спокойный носик", 13, Color("#d4e8bc"), HORIZONTAL_ALIGNMENT_RIGHT, false, false)
	_tempt_mood_lbl.custom_minimum_size = Vector2(182, 0)
	_tempt_mood_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	meter_row.add_child(_tempt_mood_lbl)

	# ── Action Buttons Row + Crisp Controls Legend ──
	var act_row := HBoxContainer.new()
	act_row.add_theme_constant_override("separation", 10)
	root_vbox.add_child(act_row)

	_resist_btn = _make_compact_btn("Отвести клювик! [R]  (-28%)", Vector2(246, 40), 14)
	_resist_btn.pressed.connect(_on_resist_pressed)
	act_row.add_child(_resist_btn)

	_bite_btn = _make_compact_btn("Откусить кусочек! [B]", Vector2(204, 40), 14)
	_bite_btn.pressed.connect(_on_bite_pressed)
	act_row.add_child(_bite_btn)

	_launch_btn = _make_compact_btn("▶ В полёт! [Space]", Vector2(182, 40), 14)
	_launch_btn.pressed.connect(_on_launch_or_replay_pressed)
	act_row.add_child(_launch_btn)

	var hint_lbl := PopuhovoTheme.make_label(
		"[W/S] / [↑/↓] / [Space] / мышь — полёт · ★ звёзды охлаждают соблазн",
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
# ACTIONS & HUD SYNC
# ==============================================================================

func _on_resist_pressed() -> void:
	if _stage != null and _stage.phase == "playing":
		_stage.resist_temptation()


func _on_bite_pressed() -> void:
	if _stage != null and _stage.phase == "playing":
		_stage.take_bite(true)


func _on_launch_or_replay_pressed() -> void:
	if _stage == null:
		return
	if _stage.phase == "playing":
		_stage.start_run()
	else:
		_on_replay_pressed()


func _on_replay_pressed() -> void:
	if _result_overlay != null:
		_result_overlay.visible = false
	if _stage != null:
		_stage.start_run()


func _on_run_started() -> void:
	if _result_overlay != null:
		_result_overlay.visible = false
	_refresh_controls_hud()


func _on_run_finished(final_score: int, final_bites: int, delivered: bool) -> void:
	var res: Dictionary = FluffSystem.record_belyash_run(final_score, final_bites, delivered)
	var is_new_best: bool = bool(res.get("is_new_best", false))
	var best_sc: int = int(res.get("best_score", FluffSystem.belyash_best_score))
	var total_btns: int = int(res.get("reward_buttons", 0))

	# Clean 0-bite delivery grants full canonical grand prize: +5 rainbow buttons & belyash_hot ×2
	if delivered and final_bites == 0:
		if total_btns < 5:
			var extra_btns: int = 5 - total_btns
			FluffSystem.add_rainbow_buttons(extra_btns)
			total_btns = 5
		FluffSystem.add_item("belyash_hot", 1, true)
		_result_title_lbl.text = "★ Идеальный Стойкий Беляшеносец! ★"
		_result_title_lbl.add_theme_color_override("font_color", Color("#ffe86b"))
		_result_sub_lbl.text = "Ни единого укуса! Горячая корзинка долетела до Площади Пухстеваля с пылу с жару!"
		_result_reward_lbl.text = "+%d радужных пуговок · Горячий беляш ×2 · Достижение «Стойкий Беляшеносец»!" % total_btns
	elif delivered:
		_result_title_lbl.text = "✓ Корзинка долетела почти целой!"
		_result_title_lbl.add_theme_color_override("font_color", Color("#b8f5aa"))
		_result_sub_lbl.text = "Укусов в пути: %d — пекарь весело смеётся, а беляши всё ещё горячие и румяные!" % final_bites
		_result_reward_lbl.text = "+%d радужных пуговки · Горячий беляш ×1" % total_btns
	else:
		_result_title_lbl.text = "♥ Уютная посадка на мягкую подушку!"
		_result_title_lbl.add_theme_color_override("font_color", Color("#ffc896"))
		_result_sub_lbl.text = "После 4 сытных укусов попушок стал круглым пушистым колобком и счастливо приземлился на подушку!"
		_result_reward_lbl.text = "Утешительный уют: +12 пушёности и полный сытый животик!"

	var best_tag: String = " ★ Новый рекорд!" if is_new_best else ""
	_result_stats_lbl.text = "Счёт: %d · Рекорд: %d%s · Звёзд: ★%d · Укусов: %d/4" % [
		final_score,
		best_sc,
		best_tag,
		_stage.stars_collected if _stage != null else 0,
		final_bites,
	]
	if _result_overlay != null:
		_result_overlay.visible = true
	_refresh_record_badge()
	_refresh_controls_hud()


func _refresh_record_badge() -> void:
	if _record_lbl != null:
		_record_lbl.text = "Рекорд: %d · Чистых: %d" % [FluffSystem.belyash_best_score, FluffSystem.belyash_clean_deliveries]


func _refresh_controls_hud() -> void:
	if _stage == null:
		return
	var pct: float = clampf(_stage.temptation, 0.0, 100.0)
	if _tempt_bar != null:
		_tempt_bar.value = pct
		var should_warn: bool = pct >= 65.0
		if should_warn != _using_warn_bar:
			_using_warn_bar = should_warn
			var chosen: StyleBoxTexture = _bar_style_warn if should_warn else _bar_style_calm
			if chosen != null:
				_tempt_bar.add_theme_stylebox_override("fill", chosen)
	if _tempt_pct_lbl != null:
		_tempt_pct_lbl.text = "%d%%" % int(round(pct))
		_tempt_pct_lbl.add_theme_color_override("font_color", Color("#ff9c7a") if pct >= 70.0 else PopuhovoTheme.CREAM_LIGHT)
	if _tempt_mood_lbl != null:
		if pct >= 80.0:
			_tempt_mood_lbl.text = "Вот-вот куснёт! Жми [R]!"
			_tempt_mood_lbl.add_theme_color_override("font_color", Color("#ff9d80"))
		elif pct >= 50.0:
			_tempt_mood_lbl.text = "Пахнет невыносимо вкусно!"
			_tempt_mood_lbl.add_theme_color_override("font_color", Color("#ffe08a"))
		elif pct >= 20.0:
			_tempt_mood_lbl.text = "Тёплый аромат щекочет нос..."
			_tempt_mood_lbl.add_theme_color_override("font_color", Color("#f2e6bc"))
		else:
			_tempt_mood_lbl.text = "Спокойный стойкий клювик"
			_tempt_mood_lbl.add_theme_color_override("font_color", Color("#c6ebb2"))

	var playing: bool = _stage.phase == "playing"
	if _resist_btn != null:
		_resist_btn.disabled = (not playing) or _stage.resist_cooldown > 0.0
		_resist_btn.text = "Отвести клювик! [R]  (-28%)" if _stage.resist_cooldown <= 0.0 else "Перевод дыхания..."
	if _bite_btn != null:
		_bite_btn.disabled = not playing
	if _launch_btn != null:
		if _stage.phase == "ready":
			_launch_btn.text = "▶ В полёт! [Space]"
		elif _stage.phase == "playing":
			_launch_btn.text = "✦ Сначала"
		else:
			_launch_btn.text = "✦ Сыграть ещё"
