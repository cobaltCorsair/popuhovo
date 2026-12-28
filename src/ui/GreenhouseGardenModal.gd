class_name GreenhouseGardenModal
extends Control

## Cozy Sunlit Greenhouse Garden Royal Storybook modal («Волшебная оранжерея · Грядки попушочка»)
## for planting, watering, fertilizing with Starlight Dust, cross-breeding adjacent 2x2 hybrids,
## growing Giant Champion Pumpkins, and harvesting 4 planter beds.

const BASE_MODAL_SIZE: Vector2 = Vector2(964.0, 606.0)

const PATH_WING_BANNER_BG: String = "res://assets/original/ui/museum_wing_banner_bg.png"
const PATH_CARD_WOOD: String = "res://assets/original/ui/ui_card_frame_wood.png"
const PATH_CARD_GOLD: String = "res://assets/original/ui/ui_card_frame_gold.png"
const PATH_CARD_ROYAL: String = "res://assets/original/ui/ui_card_frame_royal.png"
const PATH_PORTRAIT_FRAME: String = "res://assets/original/ui/ui_flock_portrait_frame.png"
const PATH_PORTRAIT_FRAME_GOLD: String = "res://assets/original/ui/ui_flock_portrait_frame_gold.png"
const PATH_BTN_GOLD_NORMAL: String = "res://assets/original/ui/museum_btn_gold_normal.png"
const PATH_BTN_GOLD_HOVER: String = "res://assets/original/ui/museum_btn_gold_hover.png"
const PATH_BTN_PARCH_NORMAL: String = "res://assets/original/ui/ui_btn_parchment_normal.png"
const PATH_BTN_PARCH_HOVER: String = "res://assets/original/ui/ui_btn_parchment_hover.png"
const PATH_BADGE_LOCKED: String = "res://assets/original/ui/museum_badge_locked.png"

const PARCHMENT_BACKING: Color = Color("#F6EBD4")

const CROP_IDS: Array[String] = [
	"strawberry",
	"cloudberry",
	"blueberry",
	"frost_cranberry",
	"mint",
	"pea",
]
const FALLBACK_ICON_PATH := "res://assets/original/ui/icon_berry_pip_full.png"
const STAR_DUST_ICON_PATH := "res://assets/original/icons/treasure_star_dust.png"
const GIANT_PUMPKIN_ICON_PATH := "res://assets/original/icons/crop_giant_pumpkin.png"
const STAR_DUST_TEX: Texture2D = preload("res://assets/original/icons/treasure_star_dust.png")
const GIANT_PUMPKIN_TEX: Texture2D = preload("res://assets/original/icons/crop_giant_pumpkin.png")
const WATERING_CAN_ICON_TEX: Texture2D = preload("res://assets/original/ui/garden_watering_can.png")
const SPROUTS_ICON_TEX: Texture2D = preload("res://assets/original/ui/garden_stage1_sprouts.png")
const FALLBACK_ICON_TEX: Texture2D = preload("res://assets/original/ui/icon_berry_pip_full.png")
const HYBRID_ICE_STRAWBERRY_TEX: Texture2D = preload("res://assets/original/icons/crop_ice_strawberry.png")
const HYBRID_MOON_CLOVER_TEX: Texture2D = preload("res://assets/original/icons/crop_moon_clover.png")
const HYBRID_GOLDEN_HONEYBERRY_TEX: Texture2D = preload("res://assets/original/icons/crop_golden_honeyberry.png")
const HYBRID_TWILIGHT_BERRY_TEX: Texture2D = preload("res://assets/original/icons/crop_twilight_berry.png")
const HYBRID_ICONS := {
	"ice_strawberry": "res://assets/original/icons/crop_ice_strawberry.png",
	"moon_clover": "res://assets/original/icons/crop_moon_clover.png",
	"golden_honeyberry": "res://assets/original/icons/crop_golden_honeyberry.png",
	"twilight_berry": "res://assets/original/icons/crop_twilight_berry.png",
}
const HYBRID_GUIDE_RECIPES: Array[Dictionary] = [
	{
		"id": "ice_strawberry",
		"icon": "res://assets/original/icons/crop_ice_strawberry.png",
		"text": "Клубника + Морозная клюква → Ледяная земляника",
	},
	{
		"id": "moon_clover",
		"icon": "res://assets/original/icons/crop_moon_clover.png",
		"text": "Мята + Горошек (или Ночь) → Лунный клевер",
	},
	{
		"id": "golden_honeyberry",
		"icon": "res://assets/original/icons/crop_golden_honeyberry.png",
		"text": "Морошка + Клубника → Золотая медовка",
	},
	{
		"id": "twilight_berry",
		"icon": "res://assets/original/icons/crop_twilight_berry.png",
		"text": "Черника + Мята → Сумеречная ягодка",
	},
]
const STAR_DUST_TOOLTIP := "Звёздная пыльца ускоряет рост (+55%) и гарантирует редкий гибрид! Падает в Звездопад или обменивается у Шустрика-Менялы."


class GardenBedCanvas extends Control:
	const GREENHOUSE_BG_TEX: Texture2D = preload("res://assets/original/ui/greenhouse_bed_bg.png")
	const PLANTER_DRY_TEX: Texture2D = preload("res://assets/original/ui/garden_planter_dry.png")
	const PLANTER_WET_TEX: Texture2D = preload("res://assets/original/ui/garden_planter_wet.png")
	const STAGE1_SPROUTS_TEX: Texture2D = preload("res://assets/original/ui/garden_stage1_sprouts.png")
	const STAGE2_BLOOM_TEX: Texture2D = preload("res://assets/original/ui/garden_stage2_bloom.png")
	const STAGE3_BUSH_TEX: Texture2D = preload("res://assets/original/ui/garden_stage3_bush.png")
	const STAGE3_HERB_TEX: Texture2D = preload("res://assets/original/ui/garden_stage3_herb.png")
	const STAGE3_TRELLIS_TEX: Texture2D = preload("res://assets/original/ui/garden_stage3_trellis.png")
	const WATERING_CAN_TEX: Texture2D = preload("res://assets/original/ui/garden_watering_can.png")

	const CROP_STRAWBERRY_TEX: Texture2D = preload("res://assets/original/icons/berry_strawberry.png")
	const CROP_CLOUDBERRY_TEX: Texture2D = preload("res://assets/original/icons/berry_cloudberry.png")
	const CROP_BLUEBERRY_TEX: Texture2D = preload("res://assets/original/icons/berry_blueberry.png")
	const CROP_FROST_CRANBERRY_TEX: Texture2D = preload("res://assets/original/icons/forage_frost_cranberry.png")
	const CROP_MINT_TEX: Texture2D = preload("res://assets/original/icons/forage_mint.png")
	const CROP_PEA_TEX: Texture2D = preload("res://assets/original/icons/pea.png")

	var crop_id: String = ""
	var stage: int = 0
	var watered: bool = false
	var fertilized: bool = false
	var hybrid_id: String = ""
	var is_giant: bool = false
	var progress: float = 0.0
	var clock: float = 0.0
	var bed_index: int = 0
	var hybrid_tex: Texture2D = null
	var giant_tex: Texture2D = null

	func _init() -> void:
		custom_minimum_size = Vector2(126, 122)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		var s: Vector2 = size
		if s.x <= 4.0 or s.y <= 4.0:
			return

		var cx: float = s.x * 0.5
		var phase: float = clock * 2.2 + float(bed_index) * 1.35
		var is_hybrid_ripe: bool = (stage >= 3 and not hybrid_id.is_empty())

		# 1. Sunlit glasshouse conservatory backdrop
		draw_texture_rect(GREENHOUSE_BG_TEX, Rect2(Vector2.ZERO, s), false)

		if is_hybrid_ripe:
			var veil_a: float = 0.14 + 0.04 * sin(clock * 2.1 + float(bed_index))
			draw_rect(Rect2(Vector2.ZERO, s), Color(0.56, 0.42, 0.96, veil_a))
			draw_rect(Rect2(0.0, 0.0, s.x, s.y * 0.48), Color(0.58, 0.94, 1.0, 0.08 + 0.03 * cos(clock * 1.8 + float(bed_index))))
		else:
			var sun_a: float = 0.04 + 0.03 * sin(clock * 1.5 + float(bed_index))
			draw_rect(Rect2(Vector2.ZERO, s), Color(1.0, 0.95, 0.72, sun_a))
			var beam1 := PackedVector2Array([
				Vector2(s.x * 0.08, 0.0),
				Vector2(s.x * 0.34, 0.0),
				Vector2(s.x * 0.66, s.y * 0.80),
				Vector2(s.x * 0.40, s.y * 0.80),
			])
			draw_colored_polygon(beam1, Color(1.0, 0.98, 0.80, 0.09 + 0.03 * sin(clock * 1.4 + float(bed_index))))
			var beam2 := PackedVector2Array([
				Vector2(s.x * 0.56, 0.0),
				Vector2(s.x * 0.74, 0.0),
				Vector2(s.x * 0.96, s.y * 0.64),
				Vector2(s.x * 0.78, s.y * 0.64),
			])
			draw_colored_polygon(beam2, Color(1.0, 0.97, 0.82, 0.07))
			if stage >= 3 and is_giant:
				draw_rect(Rect2(Vector2.ZERO, s), Color(1.0, 0.88, 0.42, 0.07 + 0.03 * sin(clock * 2.2)))

		# 2. Carved oak raised planter resting on the sunlit stone floor
		var planter_tex: Texture2D = PLANTER_WET_TEX if watered else PLANTER_DRY_TEX
		var planter_w: float = roundf(minf(104.0, s.x - 12.0))
		var planter_h: float = roundf(planter_w * (float(planter_tex.get_height()) / float(planter_tex.get_width())))
		var planter_x: float = roundf((s.x - planter_w) * 0.5)
		var planter_y: float = roundf(s.y - 3.0 - planter_h)
		var unit_scale: float = planter_w / 72.0
		var soil_y: float = planter_y + planter_h * 0.46

		draw_colored_polygon(
			_make_oval_poly(Vector2(cx, planter_y + planter_h - 1.5), planter_w * 0.51, 5.0, 22),
			Color(0.16, 0.09, 0.04, 0.28)
		)
		if fertilized:
			var fg_a: float = 0.20 + 0.10 * sin(clock * 3.1 + float(bed_index))
			draw_colored_polygon(
				_make_oval_poly(Vector2(cx, planter_y + planter_h - 3.0), planter_w * 0.54, 7.0, 24),
				Color(0.42, 0.94, 1.0, fg_a)
			)

		draw_texture_rect(planter_tex, Rect2(planter_x, planter_y, planter_w, planter_h), false)

		if watered:
			for di in range(3):
				var fdi: float = float(di)
				var tw: float = 0.5 + 0.5 * sin(clock * 3.8 + fdi * 2.1 + float(bed_index))
				if tw > 0.42:
					var gx: float = floorf(planter_x + planter_w * (0.26 + fdi * 0.24))
					var gy: float = floorf(soil_y + (-4.0 if di == 1 else 3.0))
					var ga: float = (tw - 0.42) * 1.45
					draw_rect(Rect2(gx, gy, 2.0, 2.0), Color(0.72, 0.96, 1.0, ga))
					if tw > 0.76:
						draw_rect(Rect2(gx + 2.0, gy - 2.0, 1.5, 1.5), Color(0.96, 1.0, 1.0, ga * 0.9))

		# 3. Growth stage artwork nested inside planter soil
		if crop_id.is_empty() or stage <= 0:
			var glint_t: float = 0.5 + 0.5 * sin(clock * 3.2 + float(bed_index) * 1.7)
			if glint_t > 0.35:
				var gl_x: float = cx + sin(clock * 0.8 + float(bed_index) * 2.0) * (planter_w * 0.22)
				var gl_y: float = soil_y + cos(clock * 1.1 + float(bed_index)) * 4.0
				var gl_col: Color = Color(0.68, 0.95, 1.0, (glint_t - 0.35) * 1.35) if watered else Color(1.0, 0.96, 0.72, (glint_t - 0.35) * 1.30)
				_draw_pixel_sparkle(Vector2(gl_x, gl_y), 3.0, gl_col)
		elif stage == 1:
			var sway: float = sin(phase) * 1.8
			var breathe: float = sin(phase * 1.15) * 1.2
			var sp_w: float = roundf(float(STAGE1_SPROUTS_TEX.get_width()) * unit_scale)
			var sp_h: float = roundf(float(STAGE1_SPROUTS_TEX.get_height()) * unit_scale + breathe)
			var sp_pos := Vector2(roundf(cx - sp_w * 0.5 + sway), roundf(soil_y + 7.0 - sp_h))
			draw_texture_rect(STAGE1_SPROUTS_TEX, Rect2(sp_pos, Vector2(sp_w, sp_h)), false)
		elif stage == 2:
			var sway: float = sin(phase * 0.9) * 1.5
			var breathe: float = sin(phase * 1.05) * 1.0
			var bl_w: float = roundf(float(STAGE2_BLOOM_TEX.get_width()) * unit_scale)
			var bl_h: float = roundf(float(STAGE2_BLOOM_TEX.get_height()) * unit_scale + breathe)
			var bl_pos := Vector2(roundf(cx - bl_w * 0.5 + sway), roundf(soil_y + 10.0 - bl_h))
			draw_texture_rect(STAGE2_BLOOM_TEX, Rect2(bl_pos, Vector2(bl_w, bl_h)), false)

			var bud_col: Color = _get_bud_color(crop_id)
			var bud_pts: Array[Vector2] = [
				Vector2(cx - 20.0 + sway, bl_pos.y + bl_h * 0.38),
				Vector2(cx - 4.0 + sway, bl_pos.y + bl_h * 0.22),
				Vector2(cx + 14.0 + sway, bl_pos.y + bl_h * 0.32),
				Vector2(cx + 21.0 + sway, bl_pos.y + bl_h * 0.56),
			]
			for bi in range(bud_pts.size()):
				var bp: Vector2 = bud_pts[bi]
				var tw: float = 0.45 + 0.55 * sin(clock * 4.0 + float(bi) * 1.7 + float(bed_index))
				var col_a := Color(bud_col.r, bud_col.g, bud_col.b, 0.55 + 0.40 * tw)
				_draw_pixel_sparkle(bp, 2.5 if tw > 0.6 else 1.8, col_a)
		else:
			var sway: float = sin(phase * 0.85) * 1.2
			var aura_a: float = 0.20 + 0.11 * sin(clock * 3.0 + float(bed_index))

			if is_giant:
				draw_circle(Vector2(cx, soil_y - 24.0), 38.0, Color(1.0, 0.86, 0.32, aura_a + 0.06))
				draw_circle(Vector2(cx, soil_y - 24.0), 25.0, Color(1.0, 0.96, 0.72, aura_a + 0.12))
				if is_hybrid_ripe:
					draw_circle(Vector2(cx, soil_y - 26.0), 44.0, Color(0.64, 0.54, 1.0, aura_a * 0.65))

				var bed_tex: Texture2D = STAGE3_HERB_TEX if hybrid_id == "moon_clover" else STAGE3_BUSH_TEX
				var bed_w: float = roundf(float(bed_tex.get_width()) * unit_scale)
				var bed_h: float = roundf(float(bed_tex.get_height()) * unit_scale)
				var bed_bottom: float = soil_y + (16.0 if bed_tex == STAGE3_HERB_TEX else 11.0)
				var bed_pos := Vector2(roundf(cx - bed_w * 0.5 + sway * 0.6), roundf(bed_bottom - bed_h))
				draw_texture_rect(bed_tex, Rect2(bed_pos, Vector2(bed_w, bed_h)), false)

				if giant_tex != null:
					var g_bob: float = sin(clock * 2.6 + float(bed_index)) * 1.4
					var g_sz := Vector2(44.0, 44.0)
					var g_pos := Vector2(roundf(cx - g_sz.x * 0.5 + sway * 0.35), roundf(bed_pos.y + 3.0 + g_bob))
					draw_colored_polygon(
						_make_oval_poly(Vector2(g_pos.x + g_sz.x * 0.5, g_pos.y + g_sz.y - 4.0), 18.0, 5.0, 18),
						Color(0.10, 0.22, 0.08, 0.34)
					)
					draw_texture_rect(giant_tex, Rect2(g_pos, g_sz), false)
					var star_p := Vector2(g_pos.x + g_sz.x - 8.0, g_pos.y + 8.0)
					var star_arm: float = 3.5 + 1.5 * sin(clock * 5.2 + float(bed_index))
					_draw_pixel_sparkle(star_p, star_arm, Color(1.0, 0.97, 0.68, 0.96))
					draw_rect(Rect2(floorf(star_p.x) - 1.0, floorf(star_p.y) - 1.0, 2.0, 2.0), Color(1.0, 1.0, 1.0, 0.98))

				if is_hybrid_ripe and hybrid_tex != null:
					var hb_bob: float = sin(clock * 3.3 + float(bed_index) + 0.8) * 2.0
					var h_pos := Vector2(roundf(cx + 14.0), roundf(maxf(10.0, bed_pos.y - 10.0) + hb_bob))
					draw_circle(h_pos + Vector2(12.0, 12.0), 13.0, Color(0.68, 0.92, 1.0, 0.42))
					draw_texture_rect(hybrid_tex, Rect2(h_pos, Vector2(24.0, 24.0)), false)

				for gi in range(6):
					var fgi: float = float(gi)
					var lift: float = fmod(clock * 14.0 + fgi * 8.5 + float(bed_index) * 5.0, 34.0)
					var sx: float = cx + sin(clock * 1.8 + fgi * 2.0) * (22.0 + fgi * 2.8)
					var sy: float = (soil_y - 14.0) - lift
					var sp_a: float = 0.40 + 0.56 * (0.5 + 0.5 * sin(clock * 4.6 + fgi * 1.9))
					var sp_col: Color = Color(1.0, 0.94, 0.44, sp_a) if gi % 2 == 0 else Color(1.0, 0.82, 0.26, sp_a)
					_draw_pixel_sparkle(Vector2(sx, sy), 3.0, sp_col)
			elif is_hybrid_ripe and hybrid_tex != null:
				var hue: float = fmod(clock * 0.25 + float(bed_index) * 0.2, 1.0)
				var irid_col: Color = Color.from_hsv(hue, 0.48, 1.0, aura_a + 0.08)
				draw_circle(Vector2(cx, soil_y - 28.0), 40.0, Color(0.66, 0.50, 1.0, aura_a + 0.06))
				draw_circle(Vector2(cx, soil_y - 28.0), 28.0, irid_col.lerp(Color(0.52, 0.95, 1.0, aura_a + 0.14), 0.50))

				var use_herb: bool = (hybrid_id == "moon_clover")
				var fol_tex: Texture2D = STAGE3_HERB_TEX if use_herb else STAGE3_BUSH_TEX
				var fol_w: float = roundf(float(fol_tex.get_width()) * unit_scale)
				var fol_h: float = roundf(float(fol_tex.get_height()) * unit_scale)
				var fol_bottom: float = soil_y + (16.0 if use_herb else 11.0)
				var fol_pos := Vector2(roundf(cx - fol_w * 0.5 + sway * 0.8), roundf(fol_bottom - fol_h))
				var fol_tint: Color = _get_foliage_tint(crop_id, hybrid_id)
				draw_texture_rect(fol_tex, Rect2(fol_pos, Vector2(fol_w, fol_h)), false, fol_tint)

				var bob_y: float = sin(clock * 3.0 + float(bed_index)) * 2.2
				var h_sz := Vector2(36.0, 36.0)
				var h_pos := Vector2(roundf(cx - h_sz.x * 0.5), roundf(maxf(12.0, fol_pos.y - 6.0) + bob_y))
				draw_circle(h_pos + h_sz * 0.5, 20.0, Color(0.95, 0.96, 1.0, 0.42))
				draw_circle(h_pos + h_sz * 0.5, 15.0, Color(0.70, 0.95, 1.0, 0.34))
				draw_texture_rect(hybrid_tex, Rect2(h_pos, h_sz), false)

				for hi in range(6):
					var fhi: float = float(hi)
					var lift: float = fmod(clock * 14.5 + fhi * 9.0 + float(bed_index) * 4.0, 34.0)
					var sx: float = cx + sin(clock * 1.9 + fhi * 2.1) * (22.0 + fhi * 2.8)
					var sy: float = (soil_y - 16.0) - lift
					var sp_a: float = 0.45 + 0.52 * (0.5 + 0.5 * sin(clock * 4.8 + fhi * 2.0))
					var sh: float = fmod(clock * 0.40 + fhi * 0.17, 1.0)
					var sp_col: Color = Color(0.62, 0.96, 1.0, sp_a) if hi % 2 == 0 else Color.from_hsv(sh, 0.62, 1.0, sp_a)
					_draw_pixel_sparkle(Vector2(sx, sy), 3.0, sp_col)
			else:
				draw_circle(Vector2(cx, soil_y - 22.0), 36.0, Color(1.0, 0.88, 0.38, aura_a))
				draw_circle(Vector2(cx, soil_y - 22.0), 24.0, Color(1.0, 0.96, 0.70, aura_a + 0.06))

				var fol_tex: Texture2D = STAGE3_BUSH_TEX
				var fol_bottom: float = soil_y + 10.0
				if crop_id == "pea":
					fol_tex = STAGE3_TRELLIS_TEX
					fol_bottom = soil_y + 5.0
				elif crop_id == "mint":
					fol_tex = STAGE3_HERB_TEX
					fol_bottom = soil_y + 16.0

				var fol_w: float = roundf(float(fol_tex.get_width()) * unit_scale)
				var fol_h: float = roundf(float(fol_tex.get_height()) * unit_scale)
				var fol_pos := Vector2(roundf(cx - fol_w * 0.5 + sway * 0.8), roundf(fol_bottom - fol_h))
				var fol_tint: Color = _get_foliage_tint(crop_id, "")
				draw_texture_rect(fol_tex, Rect2(fol_pos, Vector2(fol_w, fol_h)), false, fol_tint)

				var crop_tex: Texture2D = _get_crop_texture(crop_id)
				if crop_tex != null:
					var fol_cy: float = fol_pos.y + fol_h * 0.48
					var fruit_pts: Array[Vector2] = []
					if crop_id == "pea":
						fruit_pts = [
							Vector2(cx - 16.0 + sway * 0.7, fol_cy - 10.0),
							Vector2(cx + 14.0 + sway * 0.7, fol_cy - 14.0),
							Vector2(cx + 1.0 + sway * 0.7, fol_cy + 9.0),
						]
					elif crop_id == "mint":
						fruit_pts = [
							Vector2(cx - 16.0 + sway * 0.8, fol_cy - 3.0),
							Vector2(cx + 1.0 + sway * 0.8, fol_cy - 13.0),
							Vector2(cx + 16.0 + sway * 0.8, fol_cy - 1.0),
						]
					else:
						fruit_pts = [
							Vector2(cx - 18.0 + sway * 0.8, fol_cy + 3.0),
							Vector2(cx + 1.0 + sway * 0.8, fol_cy - 12.0),
							Vector2(cx + 18.0 + sway * 0.8, fol_cy + 4.0),
						]
					var icon_sz := Vector2(18.0, 18.0)
					for fi in range(fruit_pts.size()):
						var fp: Vector2 = fruit_pts[fi]
						var fbob: float = sin(clock * 2.6 + float(fi) * 1.9 + float(bed_index)) * 0.8
						var fpos := Vector2(roundf(fp.x - 9.0), roundf(fp.y - 9.0 + fbob))
						draw_texture_rect(crop_tex, Rect2(fpos + Vector2(1.0, 1.5), icon_sz), false, Color(0.08, 0.14, 0.06, 0.36))
						draw_texture_rect(crop_tex, Rect2(fpos, icon_sz), false)

				for si in range(5):
					var fsi: float = float(si)
					var lift: float = fmod(clock * 13.0 + fsi * 9.5 + float(bed_index) * 5.0, 32.0)
					var sx: float = cx + sin(clock * 1.7 + fsi * 1.9) * (18.0 + fsi * 3.0)
					var sy: float = (soil_y - 16.0) - lift
					var sp_a: float = 0.35 + 0.58 * (0.5 + 0.5 * sin(clock * 4.2 + fsi * 2.1))
					_draw_pixel_sparkle(Vector2(sx, sy), 2.5, Color(1.0, 0.93, 0.42, sp_a))

		# 4. Twinkling cyan Starlight Dust motes + compact badge when fertilized
		if fertilized:
			for fi in range(4):
				var ffi: float = float(fi)
				var lift: float = fmod(clock * 11.5 + ffi * 10.5 + float(bed_index) * 3.0, 28.0)
				var fx: float = cx + cos(clock * 1.6 + ffi * 2.1) * 26.0
				var fy: float = (soil_y - 2.0) - lift
				var fa: float = 0.45 + 0.50 * (0.5 + 0.5 * sin(clock * 5.0 + ffi * 1.8))
				_draw_pixel_sparkle(Vector2(fx, fy), 2.5, Color(0.45, 0.95, 1.0, fa))
			var stx: float = 14.0
			var sty: float = 14.0 + cos(clock * 3.0 + float(bed_index)) * 1.1
			draw_circle(Vector2(stx, sty), 9.0, Color(0.24, 0.14, 0.06, 0.72))
			draw_circle(Vector2(stx, sty), 7.5, Color(0.12, 0.56, 0.72, 0.90))
			_draw_pixel_sparkle(Vector2(stx, sty), 4.0, Color("c8fbff"))
			draw_rect(Rect2(floorf(stx) - 1.0, floorf(sty) - 1.0, 2.0, 2.0), Color(1.0, 1.0, 1.0, 0.96))

		# 5. Cozy copper watering-can badge + blue dew glint when watered
		if watered:
			var bx: float = s.x - 15.0
			var by: float = 14.0 + sin(clock * 3.0 + float(bed_index)) * 1.2
			draw_circle(Vector2(bx, by), 11.0, Color(0.24, 0.14, 0.06, 0.72))
			draw_circle(Vector2(bx, by), 9.5, Color(0.26, 0.66, 0.88, 0.82))
			draw_texture_rect(WATERING_CAN_TEX, Rect2(roundf(bx - 8.5), roundf(by - 8.5), 17.0, 17.0), false)
			var dew_a: float = 0.55 + 0.42 * sin(clock * 4.5 + float(bed_index))
			_draw_pixel_sparkle(Vector2(bx - 7.5, by + 5.5), 2.2, Color(0.75, 0.96, 1.0, dew_a))

	func _get_crop_texture(cid: String) -> Texture2D:
		match cid:
			"strawberry":
				return CROP_STRAWBERRY_TEX
			"cloudberry":
				return CROP_CLOUDBERRY_TEX
			"blueberry":
				return CROP_BLUEBERRY_TEX
			"frost_cranberry":
				return CROP_FROST_CRANBERRY_TEX
			"mint":
				return CROP_MINT_TEX
			"pea":
				return CROP_PEA_TEX
		return null

	func _get_foliage_tint(cid: String, hid: String) -> Color:
		if hid == "ice_strawberry" or cid == "frost_cranberry":
			return Color(0.86, 0.98, 1.0, 1.0)
		if hid == "twilight_berry":
			return Color(0.86, 0.84, 1.0, 1.0)
		return Color.WHITE

	func _get_bud_color(cid: String) -> Color:
		match cid:
			"strawberry":
				return Color(1.0, 0.74, 0.82)
			"cloudberry":
				return Color(1.0, 0.88, 0.48)
			"blueberry":
				return Color(0.68, 0.82, 1.0)
			"frost_cranberry":
				return Color(0.94, 0.72, 0.88)
			"mint":
				return Color(0.62, 1.0, 0.84)
			"pea":
				return Color(0.86, 1.0, 0.66)
		return Color(1.0, 0.96, 0.88)

	func _make_oval_poly(center: Vector2, rx: float, ry: float, segments: int) -> PackedVector2Array:
		var pts := PackedVector2Array()
		pts.resize(segments)
		for i in range(segments):
			var ang: float = (float(i) / float(segments)) * TAU
			pts[i] = Vector2(center.x + cos(ang) * rx, center.y + sin(ang) * ry)
		return pts

	func _draw_pixel_sparkle(pos: Vector2, arm: float, col: Color) -> void:
		var px: float = floorf(pos.x)
		var py: float = floorf(pos.y)
		var a: float = maxf(1.0, roundf(arm))
		draw_rect(Rect2(px - 1.0, py - a, 2.0, a * 2.0), col)
		draw_rect(Rect2(px - a, py - 1.0, a * 2.0, 2.0), col)


var _tex_cache: Dictionary = {}
var _book: PanelContainer
var _why_banner: PanelContainer
var _grid_scroll: ScrollContainer
var _selected_seed: String = "strawberry"
var _seed_btns: Dictionary = {}
var _counter_lbl: Label
var _dust_strip_lbl: Label
var _bed_views: Array[Dictionary] = []
var _last_bed_states: Array[String] = ["", "", "", ""]
var _clock: float = 0.0
var _hybrid_tex_cache: Dictionary = {}
var _giant_tex: Texture2D = GIANT_PUMPKIN_TEX
var _seed_pill_styles: Dictionary = {}


func _init() -> void:
	name = "GreenhouseGardenModal"


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_preload_garden_textures()
	_build_ui()

	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_sync_layout):
		vp.size_changed.connect(_sync_layout)
	if not resized.is_connected(_sync_layout):
		resized.connect(_sync_layout)
	call_deferred("_sync_layout")

	if not EventBus.garden_requested.is_connected(_open_garden):
		EventBus.garden_requested.connect(_open_garden)
	if not EventBus.garden_changed.is_connected(_on_garden_changed):
		EventBus.garden_changed.connect(_on_garden_changed)
	if not EventBus.item_collected.is_connected(_on_item_collected):
		EventBus.item_collected.connect(_on_item_collected)
	if not EventBus.return_to_title_requested.is_connected(_close_garden):
		EventBus.return_to_title_requested.connect(_close_garden)


func _exit_tree() -> void:
	if EventBus.garden_requested.is_connected(_open_garden):
		EventBus.garden_requested.disconnect(_open_garden)
	if EventBus.garden_changed.is_connected(_on_garden_changed):
		EventBus.garden_changed.disconnect(_on_garden_changed)
	if EventBus.item_collected.is_connected(_on_item_collected):
		EventBus.item_collected.disconnect(_on_item_collected)
	if EventBus.return_to_title_requested.is_connected(_close_garden):
		EventBus.return_to_title_requested.disconnect(_close_garden)
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_sync_layout):
		vp.size_changed.disconnect(_sync_layout)


# ==============================================================================
# 9-SLICE STORYBOOK STYLE HELPERS
# ==============================================================================

func _get_cached_tex(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	if ResourceLoader.exists(path):
		var res: Resource = load(path)
		if res is Texture2D:
			_tex_cache[path] = res
			return res as Texture2D
	return null


func _make_9slice(
	tex: Texture2D,
	ml: float,
	mr: float,
	mt: float,
	mb: float,
	cl: float,
	cr: float,
	ct: float,
	cb: float
) -> StyleBoxTexture:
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


func _make_card_style(kind: String, pad_x: float = 13.0, pad_y: float = 11.0) -> StyleBox:
	var path: String = PATH_CARD_WOOD
	if kind == "gold":
		path = PATH_CARD_GOLD
	elif kind == "royal":
		path = PATH_CARD_ROYAL
	var tex: Texture2D = _get_cached_tex(path)
	if tex != null:
		return _make_9slice(tex, 20.0, 20.0, 20.0, 20.0, pad_x, pad_x, pad_y, pad_y)
	return PopuhovoTheme.make_birch_box(int(pad_x), int(pad_y))


func _make_banner_style() -> StyleBox:
	var tex: Texture2D = _get_cached_tex(PATH_WING_BANNER_BG)
	if tex != null:
		return _make_9slice(tex, 18.0, 18.0, 14.0, 14.0, 14.0, 14.0, 7.0, 7.0)
	return PopuhovoTheme.make_wood_box(14, 7)


func _style_parchment_button(btn: Button, font_size: int = 13, min_sz: Vector2 = Vector2(120.0, 36.0)) -> void:
	btn.custom_minimum_size = min_sz
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color("#1C0B02"))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_disabled_color", Color("#6B5540"))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.86, 0.55))
	btn.add_theme_constant_override("outline_size", 1)
	var t_norm: Texture2D = _get_cached_tex(PATH_BTN_PARCH_NORMAL)
	var t_hov: Texture2D = _get_cached_tex(PATH_BTN_PARCH_HOVER)
	var t_dis: Texture2D = _get_cached_tex(PATH_BADGE_LOCKED)
	if t_norm != null:
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 12.0, 12.0, 9.0, 9.0, 12.0, 12.0, 5.0, 5.0))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_norm, 12.0, 12.0, 9.0, 9.0, 12.0, 12.0, 6.0, 4.0))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 12.0, 12.0, 9.0, 9.0, 12.0, 12.0, 5.0, 5.0))
	if t_dis != null:
		btn.add_theme_stylebox_override("disabled", _make_9slice(t_dis, 12.0, 12.0, 8.0, 8.0, 12.0, 12.0, 5.0, 5.0))


func _preload_garden_textures() -> void:
	_hybrid_tex_cache["ice_strawberry"] = HYBRID_ICE_STRAWBERRY_TEX
	_hybrid_tex_cache["moon_clover"] = HYBRID_MOON_CLOVER_TEX
	_hybrid_tex_cache["golden_honeyberry"] = HYBRID_GOLDEN_HONEYBERRY_TEX
	_hybrid_tex_cache["twilight_berry"] = HYBRID_TWILIGHT_BERRY_TEX
	_giant_tex = GIANT_PUMPKIN_TEX

	var t_gn: Texture2D = _get_cached_tex(PATH_BTN_GOLD_NORMAL)
	var t_gh: Texture2D = _get_cached_tex(PATH_BTN_GOLD_HOVER)
	var t_pn: Texture2D = _get_cached_tex(PATH_BTN_PARCH_NORMAL)
	var t_ph: Texture2D = _get_cached_tex(PATH_BTN_PARCH_HOVER)
	_seed_pill_styles = {
		"sel_norm": _make_9slice(t_gn, 10.0, 10.0, 8.0, 8.0, 0.0, 0.0, 0.0, 0.0) if t_gn != null else PopuhovoTheme.make_hud_pill_style("ui_hud_pill_hover.png", 0, 0),
		"sel_hov": _make_9slice(t_gh, 10.0, 10.0, 8.0, 8.0, 0.0, 0.0, 0.0, 0.0) if t_gh != null else PopuhovoTheme.make_hud_pill_style("ui_hud_pill_hover.png", 0, 0),
		"unsel_norm": _make_9slice(t_pn, 10.0, 10.0, 8.0, 8.0, 0.0, 0.0, 0.0, 0.0) if t_pn != null else PopuhovoTheme.make_hud_pill_style("ui_hud_pill_normal.png", 0, 0),
		"unsel_hov": _make_9slice(t_ph, 10.0, 10.0, 8.0, 8.0, 0.0, 0.0, 0.0, 0.0) if t_ph != null else PopuhovoTheme.make_hud_pill_style("ui_hud_pill_hover.png", 0, 0),
		"press": _make_9slice(t_gn, 10.0, 10.0, 8.0, 8.0, 0.0, 0.0, 0.0, 0.0) if t_gn != null else PopuhovoTheme.make_hud_pill_style("ui_hud_pill_pressed.png", 0, 0),
	}


func _get_crop_icon_texture(cid: String) -> Texture2D:
	match cid:
		"strawberry":
			return GardenBedCanvas.CROP_STRAWBERRY_TEX
		"cloudberry":
			return GardenBedCanvas.CROP_CLOUDBERRY_TEX
		"blueberry":
			return GardenBedCanvas.CROP_BLUEBERRY_TEX
		"frost_cranberry":
			return GardenBedCanvas.CROP_FROST_CRANBERRY_TEX
		"mint":
			return GardenBedCanvas.CROP_MINT_TEX
		"pea":
			return GardenBedCanvas.CROP_PEA_TEX
	return FALLBACK_ICON_TEX


func _get_hybrid_texture(hybrid_id: String) -> Texture2D:
	if _hybrid_tex_cache.has(hybrid_id):
		return _hybrid_tex_cache[hybrid_id] as Texture2D
	var hdef: Dictionary = DataRegistry.get_item(hybrid_id)
	var ipath: String = str(hdef.get("icon", HYBRID_ICONS.get(hybrid_id, "")))
	if not ipath.is_empty() and ResourceLoader.exists(ipath):
		var tex: Texture2D = load(ipath) as Texture2D
		_hybrid_tex_cache[hybrid_id] = tex
		return tex
	return null


func _on_garden_changed() -> void:
	if visible:
		_refresh_beds(false)


func _on_item_collected(_item_id: String, _amount: int) -> void:
	if visible:
		_refresh_beds(false)


# ==============================================================================
# UI CONSTRUCTION
# ==============================================================================

func _build_ui() -> void:
	var scrim := ColorRect.new()
	scrim.name = "BackdropScrim"
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.06, 0.04, 0.05, 0.62)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	scrim.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			var mb: InputEventMouseButton = ev as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				get_viewport().set_input_as_handled()
				_close_garden()
	)
	add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_book = PanelContainer.new()
	_book.name = "GreenhouseBook"
	_book.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_book.custom_minimum_size = BASE_MODAL_SIZE
	_book.mouse_filter = Control.MOUSE_FILTER_STOP
	_book.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(24, 18))
	center.add_child(_book)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 7)
	_book.add_child(root_vbox)

	# --- ROYAL HEADER BANNER ---
	var header_banner := PanelContainer.new()
	header_banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_banner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	header_banner.add_theme_stylebox_override("panel", _make_banner_style())
	root_vbox.add_child(header_banner)

	_why_banner = PopuhovoTheme.make_why_tip_banner(
		"why_greenhouse",
		"Оранжерея и грядки",
		"Сажай редкие ягоды и травы, чтобы не искать их по всему лесу — урожай пригодится для чая, пирогов, варенья и подарков."
	)
	root_vbox.add_child(_why_banner)

	var hdr := HBoxContainer.new()
	hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_theme_constant_override("separation", 10)
	header_banner.add_child(hdr)

	var crest_ico := TextureRect.new()
	crest_ico.texture = SPROUTS_ICON_TEX
	crest_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	crest_ico.custom_minimum_size = Vector2(28.0, 28.0)
	crest_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crest_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crest_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	crest_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hdr.add_child(crest_ico)

	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_col.add_theme_constant_override("separation", 1)
	hdr.add_child(title_col)

	var title_lbl := PopuhovoTheme.make_label(
		"Волшебная оранжерея · Грядки попушочка",
		19,
		Color("#FFF7DE"),
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title_col.add_child(title_lbl)

	var adj_lbl := PopuhovoTheme.make_label(
		"Соседние грядки (по горизонтали и вертикали) скрещиваются!",
		11,
		Color("#EEDBB8"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false
	)
	adj_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title_col.add_child(adj_lbl)

	var dust_pill := PanelContainer.new()
	dust_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dust_pill.tooltip_text = STAR_DUST_TOOLTIP
	dust_pill.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(10, 5))
	hdr.add_child(dust_pill)

	var dust_hb := HBoxContainer.new()
	dust_hb.add_theme_constant_override("separation", 5)
	dust_pill.add_child(dust_hb)

	var dust_ico := TextureRect.new()
	dust_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	dust_ico.custom_minimum_size = Vector2(18.0, 18.0)
	dust_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dust_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	dust_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dust_ico.texture = STAR_DUST_TEX
	dust_hb.add_child(dust_ico)

	_dust_strip_lbl = PopuhovoTheme.make_label(
		"Пыльца: ×0",
		12,
		Color("#8BEBFF"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	dust_hb.add_child(_dust_strip_lbl)

	var counter_pill := PanelContainer.new()
	counter_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	counter_pill.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(10, 5))
	hdr.add_child(counter_pill)

	_counter_lbl = PopuhovoTheme.make_label("Созрело: 0/4", 12, Color("#FFE070"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	counter_pill.add_child(_counter_lbl)

	var close_btn := Button.new()
	close_btn.text = "Закрыть [Esc]"
	_style_parchment_button(close_btn, 13, Vector2(120.0, 36.0))
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(func() -> void:
		AudioSystem.play_ui_click()
		_close_garden()
	)
	hdr.add_child(close_btn)

	# --- TOP SEED SELECTOR ROW (6 royal storybook seed pills) ---
	var seed_row := HBoxContainer.new()
	seed_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	seed_row.add_theme_constant_override("separation", 7)
	root_vbox.add_child(seed_row)

	_seed_btns.clear()
	for cid in CROP_IDS:
		var item_cfg: Dictionary = DataRegistry.get_item(cid)
		var crop_name: String = DataRegistry.loc(str(item_cfg.get("name_key", cid)))

		var pbtn := Button.new()
		pbtn.text = ""
		pbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pbtn.custom_minimum_size = Vector2(0.0, 36.0)
		pbtn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		pbtn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		pbtn.focus_mode = Control.FOCUS_NONE
		var captured_cid: String = cid
		pbtn.pressed.connect(func() -> void:
			AudioSystem.play_ui_click()
			_select_seed(captured_cid)
		)
		seed_row.add_child(pbtn)

		var p_mc := MarginContainer.new()
		p_mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		p_mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p_mc.add_theme_constant_override("margin_left", 7)
		p_mc.add_theme_constant_override("margin_right", 7)
		p_mc.add_theme_constant_override("margin_top", 3)
		p_mc.add_theme_constant_override("margin_bottom", 3)
		pbtn.add_child(p_mc)

		var p_row := HBoxContainer.new()
		p_row.alignment = BoxContainer.ALIGNMENT_CENTER
		p_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p_row.add_theme_constant_override("separation", 5)
		p_mc.add_child(p_row)

		var p_ico := TextureRect.new()
		p_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		p_ico.custom_minimum_size = Vector2(18.0, 18.0)
		p_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		p_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		p_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p_ico.texture = _get_crop_icon_texture(cid)
		p_row.add_child(p_ico)

		var p_lbl := PopuhovoTheme.make_label(crop_name, 12, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		p_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		p_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p_row.add_child(p_lbl)

		_seed_btns[cid] = pbtn

	# --- 2x2 GRID OF 4 SUNLIT GARDEN BED CARDS (Scrollable on compact viewports) ---
	_grid_scroll = ScrollContainer.new()
	_grid_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_grid_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	PopuhovoTheme.style_scroll_container(_grid_scroll, 6)
	root_vbox.add_child(_grid_scroll)

	var grid_margin := MarginContainer.new()
	grid_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid_margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid_margin.mouse_filter = Control.MOUSE_FILTER_PASS
	grid_margin.add_theme_constant_override("margin_right", 4)
	grid_margin.add_theme_constant_override("margin_top", 2)
	grid_margin.add_theme_constant_override("margin_bottom", 2)
	_grid_scroll.add_child(grid_margin)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8)
	grid.mouse_filter = Control.MOUSE_FILTER_PASS
	grid_margin.add_child(grid)

	_bed_views.clear()
	for idx in range(4):
		var card := PanelContainer.new()
		card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		card.mouse_filter = Control.MOUSE_FILTER_PASS
		card.add_theme_stylebox_override("panel", _make_card_style("wood", 13.0, 10.0))
		grid.add_child(card)

		var hbox := HBoxContainer.new()
		hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		hbox.add_theme_constant_override("separation", 10)
		hbox.mouse_filter = Control.MOUSE_FILTER_PASS
		card.add_child(hbox)

		# Ornate Framed Conservatory Bed Window over soft warm parchment backing
		var canvas_holder := Control.new()
		canvas_holder.custom_minimum_size = Vector2(138.0, 134.0)
		canvas_holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		canvas_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_child(canvas_holder)

		var canvas_bg := ColorRect.new()
		canvas_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		canvas_bg.offset_left = 5.0
		canvas_bg.offset_top = 5.0
		canvas_bg.offset_right = -5.0
		canvas_bg.offset_bottom = -5.0
		canvas_bg.color = PARCHMENT_BACKING
		canvas_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		canvas_holder.add_child(canvas_bg)

		var canvas_clip := Control.new()
		canvas_clip.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		canvas_clip.offset_left = 6.0
		canvas_clip.offset_top = 6.0
		canvas_clip.offset_right = -6.0
		canvas_clip.offset_bottom = -6.0
		canvas_clip.clip_contents = true
		canvas_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		canvas_holder.add_child(canvas_clip)

		var canvas := GardenBedCanvas.new()
		canvas.bed_index = idx
		canvas.giant_tex = _giant_tex
		canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		canvas_clip.add_child(canvas)

		var canvas_frame := NinePatchRect.new()
		canvas_frame.texture = _get_cached_tex(PATH_PORTRAIT_FRAME)
		canvas_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		canvas_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		canvas_frame.patch_margin_left = 12
		canvas_frame.patch_margin_right = 12
		canvas_frame.patch_margin_top = 12
		canvas_frame.patch_margin_bottom = 12
		canvas_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		canvas_holder.add_child(canvas_frame)

		var info_col := VBoxContainer.new()
		info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
		info_col.add_theme_constant_override("separation", 3)
		info_col.mouse_filter = Control.MOUSE_FILTER_PASS
		hbox.add_child(info_col)

		var top_row := HBoxContainer.new()
		top_row.add_theme_constant_override("separation", 5)
		top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info_col.add_child(top_row)

		var hybrid_ico := TextureRect.new()
		hybrid_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		hybrid_ico.custom_minimum_size = Vector2(20.0, 20.0)
		hybrid_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		hybrid_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		hybrid_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hybrid_ico.visible = false
		top_row.add_child(hybrid_ico)

		var crop_lbl := PopuhovoTheme.make_label("Пустая грядка", 15, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true, true)
		crop_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		crop_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		top_row.add_child(crop_lbl)

		var bed_tag := PopuhovoTheme.make_label("Грядка %d" % (idx + 1), 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
		top_row.add_child(bed_tag)

		# Mutation & Fertilizer Badge Strip
		var badge_row := HFlowContainer.new()
		badge_row.add_theme_constant_override("h_separation", 4)
		badge_row.add_theme_constant_override("v_separation", 2)
		badge_row.visible = false
		info_col.add_child(badge_row)

		var hybrid_pill := _make_badge_pill("✦ ГИБРИД!", Color(0.93, 0.88, 1.0, 1.0), Color("#8E56D6"), Color("#4A1F8C"))
		hybrid_pill.visible = false
		badge_row.add_child(hybrid_pill)

		var giant_pill := _make_badge_pill("★ Чемпионская тыква!", Color(1.0, 0.93, 0.68, 1.0), Color("#CF8A18"), Color("#784106"))
		giant_pill.visible = false
		badge_row.add_child(giant_pill)

		var fert_pill := _make_badge_pill("✦ Удобрено пыльцой", Color(0.84, 0.97, 0.99, 1.0), Color("#2AA2BD"), Color("#115D73"))
		fert_pill.visible = false
		badge_row.add_child(fert_pill)

		var status_lbl := PopuhovoTheme.make_label("Пустая грядка", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info_col.add_child(status_lbl)

		var hint_lbl := PopuhovoTheme.make_label("", 11, PopuhovoTheme.INK_MUTED)
		hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info_col.add_child(hint_lbl)

		var pbar := ProgressBar.new()
		pbar.custom_minimum_size = Vector2(0.0, 13.0)
		pbar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pbar.max_value = 100.0
		pbar.show_percentage = false
		pbar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var bar_styles: Dictionary = PopuhovoTheme.make_bar_styles("ui_bar_fluff.png")
		pbar.add_theme_stylebox_override("background", bar_styles["bg"] as StyleBox)
		pbar.add_theme_stylebox_override("fill", bar_styles["fill"] as StyleBox)
		info_col.add_child(pbar)

		var sp := Control.new()
		sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
		info_col.add_child(sp)

		var btn_row := HBoxContainer.new()
		btn_row.add_theme_constant_override("separation", 6)
		info_col.add_child(btn_row)

		var captured_idx: int = idx

		var plant_btn := _make_garden_action_btn("Посадить", SPROUTS_ICON_TEX, 13, Vector2(130.0, 34.0), true, Color("#2D1404"))
		plant_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		plant_btn.pressed.connect(func() -> void:
			if FluffSystem.plant_garden_crop(captured_idx, _selected_seed):
				_refresh_all()
		)
		btn_row.add_child(plant_btn)

		var water_btn := _make_garden_action_btn("Полить", WATERING_CAN_ICON_TEX, 12, Vector2(100.0, 34.0), false, PopuhovoTheme.INK_DARK)
		water_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		water_btn.pressed.connect(func() -> void:
			var plots: Array[Dictionary] = FluffSystem.garden_plots
			var is_watered: bool = captured_idx < plots.size() and bool(plots[captured_idx].get("watered", false))
			if not is_watered and FluffSystem.water_garden_plot(captured_idx):
				_refresh_all()
		)
		btn_row.add_child(water_btn)

		var fert_btn := _make_garden_action_btn("Пыльца (×0)", STAR_DUST_TEX, 12, Vector2(114.0, 34.0), false, Color("#0C485C"), false)
		fert_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fert_btn.tooltip_text = STAR_DUST_TOOLTIP
		fert_btn.pressed.connect(func() -> void:
			if FluffSystem.fertilize_garden_plot(captured_idx):
				var plots: Array[Dictionary] = FluffSystem.garden_plots
				var st_now: int = int(plots[captured_idx].get("stage", 1)) if captured_idx < plots.size() else 1
				if st_now >= 3:
					AudioSystem.play_celebrate_chord()
				else:
					AudioSystem.play_berry_pick()
				_refresh_all()
		)
		btn_row.add_child(fert_btn)

		var harvest_btn := _make_garden_action_btn("★ Собрать урожай", null, 13, Vector2(154.0, 34.0), true, Color("#2D1404"))
		harvest_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		harvest_btn.pressed.connect(func() -> void:
			var res: Dictionary = FluffSystem.harvest_garden_plot(captured_idx)
			if bool(res.get("ok", false)):
				AudioSystem.play_celebrate_chord()
				_refresh_all()
		)
		btn_row.add_child(harvest_btn)

		_bed_views.append({
			"card": card,
			"canvas_frame": canvas_frame,
			"canvas": canvas,
			"hybrid_ico": hybrid_ico,
			"crop_lbl": crop_lbl,
			"badge_row": badge_row,
			"hybrid_pill": hybrid_pill,
			"giant_pill": giant_pill,
			"fert_pill": fert_pill,
			"status_lbl": status_lbl,
			"hint_lbl": hint_lbl,
			"pbar": pbar,
			"plant_btn": plant_btn,
			"water_btn": water_btn,
			"fert_btn": fert_btn,
			"harvest_btn": harvest_btn,
		})

	PopuhovoTheme.set_scroll_children_pass(grid)

	# --- COMPACT BOTTOM HYBRID GUIDE CARD (9-slice carved wood frame) ---
	var guide_panel := PanelContainer.new()
	guide_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	guide_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	guide_panel.add_theme_stylebox_override("panel", _make_card_style("wood", 14.0, 8.0))
	root_vbox.add_child(guide_panel)

	var guide_vbox := VBoxContainer.new()
	guide_vbox.add_theme_constant_override("separation", 3)
	guide_panel.add_child(guide_vbox)

	var guide_hdr := PopuhovoTheme.make_label(
		"✦ Памятка гибридов · Звёздная пыльца (Звездопад / Шустрик-Меняла) гарантирует редкий гибрид!",
		11,
		Color("#6C4412"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	guide_vbox.add_child(guide_hdr)

	var guide_grid := GridContainer.new()
	guide_grid.columns = 2
	guide_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	guide_grid.add_theme_constant_override("h_separation", 18)
	guide_grid.add_theme_constant_override("v_separation", 2)
	guide_vbox.add_child(guide_grid)

	for rspec: Dictionary in HYBRID_GUIDE_RECIPES:
		var item_row := HBoxContainer.new()
		item_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		item_row.add_theme_constant_override("separation", 6)
		guide_grid.add_child(item_row)

		var g_ico := TextureRect.new()
		g_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		g_ico.custom_minimum_size = Vector2(18.0, 18.0)
		g_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		g_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		g_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var g_id: String = str(rspec.get("id", ""))
		var g_tex: Texture2D = _get_hybrid_texture(g_id)
		if g_tex != null:
			g_ico.texture = g_tex
		item_row.add_child(g_ico)

		var g_lbl := PopuhovoTheme.make_label(
			str(rspec.get("text", "")),
			11,
			PopuhovoTheme.INK_DARK,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			true
		)
		g_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		item_row.add_child(g_lbl)

	_refresh_all()


# ==============================================================================
# LAYOUT, INPUT & PUBLIC API
# ==============================================================================

func _sync_layout() -> void:
	if _book == null or not is_inside_tree():
		return
	var vp: Vector2 = get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var target_w: float = minf(BASE_MODAL_SIZE.x, maxf(780.0, vp.x - 36.0))
	var target_h: float = minf(BASE_MODAL_SIZE.y, maxf(520.0, vp.y - 36.0))
	_book.custom_minimum_size = Vector2(target_w, target_h)
	_book.size = Vector2(target_w, target_h)


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton or event is InputEventPanGesture:
		if _grid_scroll != null:
			var mouse_pos: Vector2 = get_viewport().get_mouse_position()
			if _grid_scroll.get_global_rect().has_point(mouse_pos):
				if PopuhovoTheme.handle_scroll_input(_grid_scroll, event, 84.0, false):
					get_viewport().set_input_as_handled()
					return
	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_ESCAPE or event.is_action_pressed("toggle_pause"):
				get_viewport().set_input_as_handled()
				_close_garden()
				return


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("toggle_pause") or (event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo and (event as InputEventKey).keycode == KEY_ESCAPE)):
		get_viewport().set_input_as_handled()
		_close_garden()


func is_modal_open() -> bool:
	return visible


func open_modal() -> void:
	_open_garden()


func close_modal() -> void:
	_close_garden()


func _open_garden() -> void:
	visible = true
	AudioSystem.play_page_turn()
	PopuhovoTheme.sync_why_tip_banner(_why_banner, "why_greenhouse")
	_refresh_all()
	_sync_layout()
	PopuhovoTheme.sync_modal_lock(get_parent())


func _close_garden() -> void:
	if not visible:
		return
	visible = false
	PopuhovoTheme.sync_modal_lock(get_parent())


func _select_seed(cid: String) -> void:
	_selected_seed = cid
	_refresh_seed_pills()


func _refresh_all() -> void:
	_refresh_seed_pills()
	_refresh_beds(false)


# ==============================================================================
# WIDGET FACTORIES & REFRESH
# ==============================================================================

func _make_badge_pill(text: String, bg: Color, border: Color, text_col: Color) -> PanelContainer:
	var pill := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 1
	sb.content_margin_bottom = 1
	pill.add_theme_stylebox_override("panel", sb)
	var lbl := PopuhovoTheme.make_label(text, 10, text_col, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	pill.add_child(lbl)
	return pill


func _make_garden_action_btn(
	label_text: String,
	icon_tex: Texture2D,
	font_size: int,
	min_sz: Vector2,
	is_gold: bool = false,
	font_col: Color = PopuhovoTheme.INK_DARK,
	play_click: bool = true
) -> Button:
	var btn := Button.new()
	btn.text = ""
	btn.custom_minimum_size = min_sz
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE

	var t_norm: Texture2D = _get_cached_tex(PATH_BTN_GOLD_NORMAL if is_gold else PATH_BTN_PARCH_NORMAL)
	var t_hov: Texture2D = _get_cached_tex(PATH_BTN_GOLD_HOVER if is_gold else PATH_BTN_PARCH_HOVER)
	var t_dis: Texture2D = _get_cached_tex(PATH_BADGE_LOCKED)
	if t_norm != null:
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 10.0, 10.0, 8.0, 8.0, 0.0, 0.0, 0.0, 0.0))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_norm, 10.0, 10.0, 8.0, 8.0, 0.0, 0.0, 0.0, 0.0))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 10.0, 10.0, 8.0, 8.0, 0.0, 0.0, 0.0, 0.0))
	if t_dis != null:
		btn.add_theme_stylebox_override("disabled", _make_9slice(t_dis, 10.0, 10.0, 8.0, 8.0, 0.0, 0.0, 0.0, 0.0))

	var mc := MarginContainer.new()
	mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mc.add_theme_constant_override("margin_left", 8)
	mc.add_theme_constant_override("margin_right", 8)
	mc.add_theme_constant_override("margin_top", 3)
	mc.add_theme_constant_override("margin_bottom", 3)
	btn.add_child(mc)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 4)
	mc.add_child(row)

	var ico := TextureRect.new()
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.custom_minimum_size = Vector2(16.0, 16.0)
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ico.texture = icon_tex
	ico.visible = icon_tex != null
	row.add_child(ico)

	var lbl := PopuhovoTheme.make_label(label_text, font_size, font_col, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.84, 0.55))
	lbl.add_theme_constant_override("outline_size", 1)
	row.add_child(lbl)

	btn.set_meta("btn_label", lbl)
	btn.set_meta("btn_icon", ico)
	btn.set_meta("btn_font_color", font_col)

	btn.button_down.connect(func() -> void:
		if not btn.disabled:
			mc.add_theme_constant_override("margin_top", 4)
			mc.add_theme_constant_override("margin_bottom", 2)
	)
	btn.button_up.connect(func() -> void:
		mc.add_theme_constant_override("margin_top", 3)
		mc.add_theme_constant_override("margin_bottom", 3)
	)
	if play_click:
		btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())
	return btn


func _set_garden_action_btn(btn: Button, text: String, is_disabled: bool, icon_tex: Texture2D = null) -> void:
	if btn == null:
		return
	btn.disabled = is_disabled
	var lbl: Label = btn.get_meta("btn_label", null) as Label
	if lbl != null:
		lbl.text = text
		var base_col: Color = btn.get_meta("btn_font_color", PopuhovoTheme.INK_DARK) as Color
		lbl.add_theme_color_override("font_color", Color(0.42, 0.34, 0.25, 0.78) if is_disabled else base_col)
	var ico: TextureRect = btn.get_meta("btn_icon", null) as TextureRect
	if ico != null:
		if icon_tex != null:
			ico.texture = icon_tex
			ico.visible = true
		ico.modulate = Color(0.75, 0.72, 0.68, 0.65) if is_disabled else Color.WHITE


func _refresh_seed_pills() -> void:
	for cid in CROP_IDS:
		var btn: Button = _seed_btns.get(cid, null) as Button
		if btn == null:
			continue
		var selected: bool = (cid == _selected_seed)
		var norm_sb: StyleBox = _seed_pill_styles.get("sel_norm" if selected else "unsel_norm", null) as StyleBox
		var hov_sb: StyleBox = _seed_pill_styles.get("sel_hov" if selected else "unsel_hov", null) as StyleBox
		var press_sb: StyleBox = _seed_pill_styles.get("press", null) as StyleBox
		if norm_sb != null:
			btn.add_theme_stylebox_override("normal", norm_sb)
		if hov_sb != null:
			btn.add_theme_stylebox_override("hover", hov_sb)
		if press_sb != null:
			btn.add_theme_stylebox_override("pressed", press_sb)


func _refresh_beds(from_process: bool) -> void:
	var plots: Array[Dictionary] = FluffSystem.garden_plots
	var dust_count: int = FluffSystem.get_item_count("star_dust")
	var planted_count: int = 0
	var ready_count: int = 0

	if _dust_strip_lbl != null:
		_dust_strip_lbl.text = "Пыльца: ×%d" % dust_count

	for idx in range(4):
		if idx >= _bed_views.size():
			break
		var view: Dictionary = _bed_views[idx]
		var p: Dictionary = plots[idx] if idx < plots.size() else {
			"crop": "",
			"stage": 0,
			"watered": false,
			"progress": 0.0,
			"hybrid_id": "",
			"is_giant": false,
			"fertilized": false,
		}
		var crop: String = str(p.get("crop", ""))
		var stage: int = 0 if crop.is_empty() else int(p.get("stage", 1))
		var watered: bool = bool(p.get("watered", false))
		var fertilized: bool = bool(p.get("fertilized", false))
		var hybrid_id: String = str(p.get("hybrid_id", ""))
		var is_giant: bool = bool(p.get("is_giant", false))
		var prog: float = clampf(float(p.get("progress", 0.0)), 0.0, 1.0)

		if not crop.is_empty():
			planted_count += 1
			if stage >= 3:
				ready_count += 1

		var canvas: GardenBedCanvas = view["canvas"] as GardenBedCanvas
		canvas.crop_id = crop
		canvas.stage = stage
		canvas.watered = watered
		canvas.fertilized = fertilized
		canvas.hybrid_id = hybrid_id
		canvas.is_giant = is_giant
		canvas.hybrid_tex = _get_hybrid_texture(hybrid_id) if not hybrid_id.is_empty() else null
		canvas.giant_tex = _giant_tex
		canvas.progress = prog
		canvas.clock = _clock
		canvas.queue_redraw()

		var hybrid_ico: TextureRect = view["hybrid_ico"] as TextureRect
		var crop_lbl: Label = view["crop_lbl"] as Label
		var badge_row: HFlowContainer = view["badge_row"] as HFlowContainer
		var hybrid_pill: PanelContainer = view["hybrid_pill"] as PanelContainer
		var giant_pill: PanelContainer = view["giant_pill"] as PanelContainer
		var fert_pill: PanelContainer = view["fert_pill"] as PanelContainer
		var status_lbl: Label = view["status_lbl"] as Label
		var hint_lbl: Label = view["hint_lbl"] as Label
		var pbar: ProgressBar = view["pbar"] as ProgressBar
		var plant_btn: Button = view["plant_btn"] as Button
		var water_btn: Button = view["water_btn"] as Button
		var fert_btn: Button = view["fert_btn"] as Button
		var harvest_btn: Button = view["harvest_btn"] as Button
		var card: PanelContainer = view["card"] as PanelContainer
		var canvas_frame: NinePatchRect = view["canvas_frame"] as NinePatchRect

		var base_cfg: Dictionary = DataRegistry.get_item(crop) if not crop.is_empty() else {}
		var base_name: String = DataRegistry.loc(str(base_cfg.get("name_key", crop))) if not crop.is_empty() else ""
		var has_hybrid: bool = not hybrid_id.is_empty()
		var hybrid_name: String = ""
		if has_hybrid:
			var hdef: Dictionary = DataRegistry.get_item(hybrid_id)
			hybrid_name = DataRegistry.loc(str(hdef.get("name_key", hybrid_id)))

		var pct: int = int(round(prog * 100.0))
		if crop.is_empty() or stage <= 0:
			crop_lbl.text = "Пустая грядка"
			status_lbl.text = "Готова к посадке"
			pbar.visible = false
		elif stage == 1:
			crop_lbl.text = base_name
			status_lbl.text = "Росток · %d%%" % pct
			pbar.visible = true
			pbar.value = prog * 100.0
		elif stage == 2:
			crop_lbl.text = base_name
			status_lbl.text = "Бутоны · %d%%" % pct
			pbar.visible = true
			pbar.value = prog * 100.0
		else:
			crop_lbl.text = hybrid_name if has_hybrid else base_name
			status_lbl.text = "✦ Редкий гибрид созрел!" if has_hybrid else "★ Созрело! Можно собирать"
			pbar.visible = true
			pbar.value = 100.0

		var state_sig: String = "%s|%d|%s|%s|%s|%s|%d" % [
			crop, stage, str(watered), hybrid_id, str(is_giant), str(fertilized), dust_count,
		]
		if not from_process or _last_bed_states[idx] != state_sig:
			_last_bed_states[idx] = state_sig

			var card_kind: String = "wood"
			if stage >= 3 and has_hybrid:
				card_kind = "royal"
			elif stage >= 3:
				card_kind = "gold"
			elif stage >= 1 and fertilized:
				card_kind = "royal"
			card.add_theme_stylebox_override("panel", _make_card_style(card_kind, 13.0, 10.0))

			if canvas_frame != null:
				canvas_frame.texture = _get_cached_tex(PATH_PORTRAIT_FRAME_GOLD if stage >= 3 else PATH_PORTRAIT_FRAME)

			if has_hybrid and stage >= 1:
				var htex: Texture2D = _get_hybrid_texture(hybrid_id)
				hybrid_ico.texture = htex
				hybrid_ico.visible = htex != null
			else:
				hybrid_ico.visible = false

			var show_h: bool = has_hybrid and stage >= 1
			var show_g: bool = is_giant and stage >= 1
			var show_f: bool = fertilized and stage >= 1
			hybrid_pill.visible = show_h
			giant_pill.visible = show_g
			fert_pill.visible = show_f
			badge_row.visible = show_h or show_g or show_f

			if stage <= 0:
				crop_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)
				status_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)
				hint_lbl.text = "Выбери культуру сверху и посади"
				hint_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)
				plant_btn.visible = true
				water_btn.visible = false
				fert_btn.visible = false
				harvest_btn.visible = false
			elif stage < 3:
				crop_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
				status_lbl.add_theme_color_override("font_color", Color("#1B6D85") if fertilized else Color("#367339"))
				if fertilized:
					hint_lbl.text = "✦ Удобрено пыльцой · ускоренный рост и шанс гибрида 100%!"
					hint_lbl.add_theme_color_override("font_color", Color("#16657C"))
					_set_garden_action_btn(water_btn, "Полито", true, WATERING_CAN_ICON_TEX)
				elif watered:
					hint_lbl.text = "Полито · растёт быстрее (+3 шт.)"
					hint_lbl.add_theme_color_override("font_color", Color("#2C6E8F"))
					_set_garden_action_btn(water_btn, "Полито", true, WATERING_CAN_ICON_TEX)
				else:
					hint_lbl.text = "Полей или посыпь пыльцой для ускорения и гибридов"
					hint_lbl.add_theme_color_override("font_color", Color("#8A5A2B"))
					_set_garden_action_btn(water_btn, "Полить", false, WATERING_CAN_ICON_TEX)

				_set_garden_action_btn(fert_btn, "Пыльца (×%d)" % dust_count, dust_count <= 0, STAR_DUST_TEX)
				fert_btn.tooltip_text = STAR_DUST_TOOLTIP

				var fl_styles: Dictionary = PopuhovoTheme.make_bar_styles("ui_bar_fluff.png")
				pbar.add_theme_stylebox_override("fill", fl_styles["fill"] as StyleBox)
				plant_btn.visible = false
				water_btn.visible = true
				fert_btn.visible = not fertilized
				harvest_btn.visible = false
			else:
				crop_lbl.add_theme_color_override("font_color", Color("#50228A") if has_hybrid else PopuhovoTheme.INK_DARK)
				status_lbl.add_theme_color_override("font_color", Color("#7A35C4") if has_hybrid else Color("#B56D14"))
				var harvest_ico: Texture2D = _giant_tex if is_giant else (_get_hybrid_texture(hybrid_id) if has_hybrid else _get_crop_icon_texture(crop))
				if has_hybrid:
					var h_qty: int = 2 if watered else 1
					hint_lbl.text = "Урожай: %d× %s + 1× %s" % [h_qty, hybrid_name, base_name]
					hint_lbl.add_theme_color_override("font_color", Color("#4D2A7D"))
					_set_garden_action_btn(harvest_btn, "✦ Собрать гибрид", false, harvest_ico)
				else:
					hint_lbl.text = "Урожай: %d шт." % (3 if watered else 2)
					hint_lbl.add_theme_color_override("font_color", Color("#2C6A38"))
					_set_garden_action_btn(harvest_btn, "★ Собрать урожай", false, harvest_ico)
				var cr_styles: Dictionary = PopuhovoTheme.make_bar_styles("ui_bar_crown.png")
				pbar.add_theme_stylebox_override("fill", cr_styles["fill"] as StyleBox)
				plant_btn.visible = false
				water_btn.visible = false
				fert_btn.visible = false
				harvest_btn.visible = true

	if _counter_lbl != null:
		_counter_lbl.text = "Созрело: %d/4 · Посажено: %d/4" % [ready_count, planted_count]


func _process(delta: float) -> void:
	if not visible:
		return
	_clock += delta
	_refresh_beds(true)
