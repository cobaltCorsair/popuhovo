class_name GreenhouseGardenModal
extends Control

## Cozy Sunlit Greenhouse Garden modal for planting, watering, fertilizing with Starlight Dust,
## cross-breeding adjacent 2x2 hybrids, growing Giant Champion Pumpkins, and harvesting 4 planter beds.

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
		custom_minimum_size = Vector2(138, 136)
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
			# Subtle iridescent twilight conservatory veil
			var veil_a: float = 0.14 + 0.04 * sin(clock * 2.1 + float(bed_index))
			draw_rect(Rect2(Vector2.ZERO, s), Color(0.56, 0.42, 0.96, veil_a))
			draw_rect(Rect2(0.0, 0.0, s.x, s.y * 0.48), Color(0.58, 0.94, 1.0, 0.08 + 0.03 * cos(clock * 1.8 + float(bed_index))))
		else:
			# Warm golden sunlit conservatory shimmer + delicate diagonal sunbeam shafts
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

		# 2. Carved oak raised planter resting on the sunlit stone floor (exact aspect ratio)
		var planter_tex: Texture2D = PLANTER_WET_TEX if watered else PLANTER_DRY_TEX
		var planter_w: float = roundf(minf(112.0, s.x - 14.0))
		var planter_h: float = roundf(planter_w * (float(planter_tex.get_height()) / float(planter_tex.get_width())))
		var planter_x: float = roundf((s.x - planter_w) * 0.5)
		var planter_y: float = roundf(s.y - 3.0 - planter_h)
		var unit_scale: float = planter_w / 72.0
		var soil_y: float = planter_y + planter_h * 0.46

		# Soft contact shadow grounding the planter on the stone tiles
		draw_colored_polygon(
			_make_oval_poly(Vector2(cx, planter_y + planter_h - 1.5), planter_w * 0.51, 5.5, 22),
			Color(0.16, 0.09, 0.04, 0.28)
		)
		# Subtle cyan starlight glow beneath fertilized planter
		if fertilized:
			var fg_a: float = 0.20 + 0.10 * sin(clock * 3.1 + float(bed_index))
			draw_colored_polygon(
				_make_oval_poly(Vector2(cx, planter_y + planter_h - 3.0), planter_w * 0.54, 7.5, 24),
				Color(0.42, 0.94, 1.0, fg_a)
			)

		draw_texture_rect(planter_tex, Rect2(planter_x, planter_y, planter_w, planter_h), false)

		# Subtle wet-soil dew glints when watered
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

		# 3. Growth stage sprites nested organically inside the planter soil
		if crop_id.is_empty() or stage <= 0:
			# Stage 0: tiny sparkling soil glint dancing across tilled soil
			var glint_t: float = 0.5 + 0.5 * sin(clock * 3.2 + float(bed_index) * 1.7)
			if glint_t > 0.35:
				var gl_x: float = cx + sin(clock * 0.8 + float(bed_index) * 2.0) * (planter_w * 0.22)
				var gl_y: float = soil_y + cos(clock * 1.1 + float(bed_index)) * 4.0
				var gl_col: Color = Color(0.68, 0.95, 1.0, (glint_t - 0.35) * 1.35) if watered else Color(1.0, 0.96, 0.72, (glint_t - 0.35) * 1.30)
				_draw_pixel_sparkle(Vector2(gl_x, gl_y), 3.0, gl_col)
		elif stage == 1:
			# Stage 1: cute emerald baby seedling sprouts with gentle breathing sway
			var sway: float = sin(phase) * 1.8
			var breathe: float = sin(phase * 1.15) * 1.2
			var sp_w: float = roundf(float(STAGE1_SPROUTS_TEX.get_width()) * unit_scale)
			var sp_h: float = roundf(float(STAGE1_SPROUTS_TEX.get_height()) * unit_scale + breathe)
			var sp_pos := Vector2(roundf(cx - sp_w * 0.5 + sway), roundf(soil_y + 7.0 - sp_h))
			draw_texture_rect(STAGE1_SPROUTS_TEX, Rect2(sp_pos, Vector2(sp_w, sp_h)), false)
		elif stage == 2:
			# Stage 2: plump blooming bush with gentle sway + crop-colored blossom sparkles
			var sway: float = sin(phase * 0.9) * 1.5
			var breathe: float = sin(phase * 1.05) * 1.0
			var bl_w: float = roundf(float(STAGE2_BLOOM_TEX.get_width()) * unit_scale)
			var bl_h: float = roundf(float(STAGE2_BLOOM_TEX.get_height()) * unit_scale + breathe)
			var bl_pos := Vector2(roundf(cx - bl_w * 0.5 + sway), roundf(soil_y + 10.0 - bl_h))
			draw_texture_rect(STAGE2_BLOOM_TEX, Rect2(bl_pos, Vector2(bl_w, bl_h)), false)

			var bud_col: Color = _get_bud_color(crop_id)
			var bud_pts: Array[Vector2] = [
				Vector2(cx - 22.0 + sway, bl_pos.y + bl_h * 0.38),
				Vector2(cx - 5.0 + sway, bl_pos.y + bl_h * 0.22),
				Vector2(cx + 15.0 + sway, bl_pos.y + bl_h * 0.32),
				Vector2(cx + 23.0 + sway, bl_pos.y + bl_h * 0.56),
			]
			for bi in range(bud_pts.size()):
				var bp: Vector2 = bud_pts[bi]
				var tw: float = 0.45 + 0.55 * sin(clock * 4.0 + float(bi) * 1.7 + float(bed_index))
				var col_a := Color(bud_col.r, bud_col.g, bud_col.b, 0.55 + 0.40 * tw)
				_draw_pixel_sparkle(bp, 2.5 if tw > 0.6 else 1.8, col_a)
		else:
			# Stage 3: lush ripe harvest showcase!
			var sway: float = sin(phase * 0.85) * 1.2
			var aura_a: float = 0.20 + 0.11 * sin(clock * 3.0 + float(bed_index))

			if is_giant:
				# Giant Champion Pumpkin on lush foliage bed
				draw_circle(Vector2(cx, soil_y - 26.0), 42.0, Color(1.0, 0.86, 0.32, aura_a + 0.06))
				draw_circle(Vector2(cx, soil_y - 26.0), 27.0, Color(1.0, 0.96, 0.72, aura_a + 0.12))
				if is_hybrid_ripe:
					draw_circle(Vector2(cx, soil_y - 28.0), 48.0, Color(0.64, 0.54, 1.0, aura_a * 0.65))

				var bed_tex: Texture2D = STAGE3_HERB_TEX if hybrid_id == "moon_clover" else STAGE3_BUSH_TEX
				var bed_w: float = roundf(float(bed_tex.get_width()) * unit_scale)
				var bed_h: float = roundf(float(bed_tex.get_height()) * unit_scale)
				var bed_bottom: float = soil_y + (18.0 if bed_tex == STAGE3_HERB_TEX else 12.0)
				var bed_pos := Vector2(roundf(cx - bed_w * 0.5 + sway * 0.6), roundf(bed_bottom - bed_h))
				draw_texture_rect(bed_tex, Rect2(bed_pos, Vector2(bed_w, bed_h)), false)

				if giant_tex != null:
					var g_bob: float = sin(clock * 2.6 + float(bed_index)) * 1.4
					var g_sz := Vector2(46.0, 46.0)
					var g_pos := Vector2(roundf(cx - g_sz.x * 0.5 + sway * 0.35), roundf(bed_pos.y + 3.0 + g_bob))
					draw_colored_polygon(
						_make_oval_poly(Vector2(g_pos.x + g_sz.x * 0.5, g_pos.y + g_sz.y - 4.0), 19.0, 5.0, 18),
						Color(0.10, 0.22, 0.08, 0.34)
					)
					draw_texture_rect(giant_tex, Rect2(g_pos, g_sz), false)
					# Tiny glowing championship star glint on the pumpkin shoulder
					var star_p := Vector2(g_pos.x + g_sz.x - 8.0, g_pos.y + 8.0)
					var star_arm: float = 3.5 + 1.5 * sin(clock * 5.2 + float(bed_index))
					_draw_pixel_sparkle(star_p, star_arm, Color(1.0, 0.97, 0.68, 0.96))
					draw_rect(Rect2(floorf(star_p.x) - 1.0, floorf(star_p.y) - 1.0, 2.0, 2.0), Color(1.0, 1.0, 1.0, 0.98))

				# If simultaneously a hybrid, showcase compact glowing hybrid badge alongside
				if is_hybrid_ripe and hybrid_tex != null:
					var hb_bob: float = sin(clock * 3.3 + float(bed_index) + 0.8) * 2.0
					var h_pos := Vector2(roundf(cx + 15.0), roundf(maxf(12.0, bed_pos.y - 12.0) + hb_bob))
					draw_circle(h_pos + Vector2(13.0, 13.0), 14.0, Color(0.68, 0.92, 1.0, 0.42))
					draw_texture_rect(hybrid_tex, Rect2(h_pos, Vector2(26.0, 26.0)), false)

				# Warm golden championship sparkles
				for gi in range(6):
					var fgi: float = float(gi)
					var lift: float = fmod(clock * 14.0 + fgi * 8.5 + float(bed_index) * 5.0, 36.0)
					var sx: float = cx + sin(clock * 1.8 + fgi * 2.0) * (24.0 + fgi * 3.0)
					var sy: float = (soil_y - 14.0) - lift
					var sp_a: float = 0.40 + 0.56 * (0.5 + 0.5 * sin(clock * 4.6 + fgi * 1.9))
					var sp_col: Color = Color(1.0, 0.94, 0.44, sp_a) if gi % 2 == 0 else Color(1.0, 0.82, 0.26, sp_a)
					_draw_pixel_sparkle(Vector2(sx, sy), 3.0, sp_col)
			elif is_hybrid_ripe and hybrid_tex != null:
				# Iridescent Rare Hybrid showcase!
				var hue: float = fmod(clock * 0.25 + float(bed_index) * 0.2, 1.0)
				var irid_col: Color = Color.from_hsv(hue, 0.48, 1.0, aura_a + 0.08)
				draw_circle(Vector2(cx, soil_y - 30.0), 44.0, Color(0.66, 0.50, 1.0, aura_a + 0.06))
				draw_circle(Vector2(cx, soil_y - 30.0), 30.0, irid_col.lerp(Color(0.52, 0.95, 1.0, aura_a + 0.14), 0.50))

				var use_herb: bool = (hybrid_id == "moon_clover")
				var fol_tex: Texture2D = STAGE3_HERB_TEX if use_herb else STAGE3_BUSH_TEX
				var fol_w: float = roundf(float(fol_tex.get_width()) * unit_scale)
				var fol_h: float = roundf(float(fol_tex.get_height()) * unit_scale)
				var fol_bottom: float = soil_y + (18.0 if use_herb else 12.0)
				var fol_pos := Vector2(roundf(cx - fol_w * 0.5 + sway * 0.8), roundf(fol_bottom - fol_h))
				var fol_tint: Color = _get_foliage_tint(crop_id, hybrid_id)
				draw_texture_rect(fol_tex, Rect2(fol_pos, Vector2(fol_w, fol_h)), false, fol_tint)

				# Crisp 38x38 hybrid icon nestled/floating prominently at center-top
				var bob_y: float = sin(clock * 3.0 + float(bed_index)) * 2.4
				var h_sz := Vector2(38.0, 38.0)
				var h_pos := Vector2(roundf(cx - h_sz.x * 0.5), roundf(maxf(14.0, fol_pos.y - 6.0) + bob_y))
				draw_circle(h_pos + h_sz * 0.5, 22.0, Color(0.95, 0.96, 1.0, 0.42))
				draw_circle(h_pos + h_sz * 0.5, 16.0, Color(0.70, 0.95, 1.0, 0.34))
				draw_texture_rect(hybrid_tex, Rect2(h_pos, h_sz), false)

				# Dancing rainbow & cyan sparkles
				for hi in range(6):
					var fhi: float = float(hi)
					var lift: float = fmod(clock * 14.5 + fhi * 9.0 + float(bed_index) * 4.0, 38.0)
					var sx: float = cx + sin(clock * 1.9 + fhi * 2.1) * (24.0 + fhi * 3.2)
					var sy: float = (soil_y - 16.0) - lift
					var sp_a: float = 0.45 + 0.52 * (0.5 + 0.5 * sin(clock * 4.8 + fhi * 2.0))
					var sh: float = fmod(clock * 0.40 + fhi * 0.17, 1.0)
					var sp_col: Color = Color(0.62, 0.96, 1.0, sp_a) if hi % 2 == 0 else Color.from_hsv(sh, 0.62, 1.0, sp_a)
					_draw_pixel_sparkle(Vector2(sx, sy), 3.0, sp_col)
			else:
				# Standard ripe crop: authentic 16-bit trellis/herb/bush + 3 crisp 18x18 crop icons!
				draw_circle(Vector2(cx, soil_y - 24.0), 40.0, Color(1.0, 0.88, 0.38, aura_a))
				draw_circle(Vector2(cx, soil_y - 24.0), 26.0, Color(1.0, 0.96, 0.70, aura_a + 0.06))

				var fol_tex: Texture2D = STAGE3_BUSH_TEX
				var fol_bottom: float = soil_y + 11.0
				if crop_id == "pea":
					fol_tex = STAGE3_TRELLIS_TEX
					fol_bottom = soil_y + 6.0
				elif crop_id == "mint":
					fol_tex = STAGE3_HERB_TEX
					fol_bottom = soil_y + 18.0

				var fol_w: float = roundf(float(fol_tex.get_width()) * unit_scale)
				var fol_h: float = roundf(float(fol_tex.get_height()) * unit_scale)
				var fol_pos := Vector2(roundf(cx - fol_w * 0.5 + sway * 0.8), roundf(fol_bottom - fol_h))
				var fol_tint: Color = _get_foliage_tint(crop_id, "")
				draw_texture_rect(fol_tex, Rect2(fol_pos, Vector2(fol_w, fol_h)), false, fol_tint)

				# Nestle 3 crisp 18x18 crop icons organically across the shrub/herb/trellis
				var crop_tex: Texture2D = _get_crop_texture(crop_id)
				if crop_tex != null:
					var fol_cy: float = fol_pos.y + fol_h * 0.48
					var fruit_pts: Array[Vector2] = []
					if crop_id == "pea":
						fruit_pts = [
							Vector2(cx - 17.0 + sway * 0.7, fol_cy - 10.0),
							Vector2(cx + 15.0 + sway * 0.7, fol_cy - 15.0),
							Vector2(cx + 1.0 + sway * 0.7, fol_cy + 10.0),
						]
					elif crop_id == "mint":
						fruit_pts = [
							Vector2(cx - 17.0 + sway * 0.8, fol_cy - 3.0),
							Vector2(cx + 1.0 + sway * 0.8, fol_cy - 14.0),
							Vector2(cx + 17.0 + sway * 0.8, fol_cy - 1.0),
						]
					else:
						fruit_pts = [
							Vector2(cx - 20.0 + sway * 0.8, fol_cy + 3.0),
							Vector2(cx + 1.0 + sway * 0.8, fol_cy - 13.0),
							Vector2(cx + 19.0 + sway * 0.8, fol_cy + 4.0),
						]
					var icon_sz := Vector2(18.0, 18.0)
					for fi in range(fruit_pts.size()):
						var fp: Vector2 = fruit_pts[fi]
						var fbob: float = sin(clock * 2.6 + float(fi) * 1.9 + float(bed_index)) * 0.8
						var fpos := Vector2(roundf(fp.x - 9.0), roundf(fp.y - 9.0 + fbob))
						# Soft 1px pixel shadow behind each fruit for lush depth
						draw_texture_rect(crop_tex, Rect2(fpos + Vector2(1.0, 1.5), icon_sz), false, Color(0.08, 0.14, 0.06, 0.36))
						draw_texture_rect(crop_tex, Rect2(fpos, icon_sz), false)

				# Gentle floating golden harvest sparkles
				for si in range(5):
					var fsi: float = float(si)
					var lift: float = fmod(clock * 13.0 + fsi * 9.5 + float(bed_index) * 5.0, 34.0)
					var sx: float = cx + sin(clock * 1.7 + fsi * 1.9) * (20.0 + fsi * 3.5)
					var sy: float = (soil_y - 16.0) - lift
					var sp_a: float = 0.35 + 0.58 * (0.5 + 0.5 * sin(clock * 4.2 + fsi * 2.1))
					_draw_pixel_sparkle(Vector2(sx, sy), 2.5, Color(1.0, 0.93, 0.42, sp_a))

		# 4. Twinkling cyan Starlight Dust motes + compact badge when fertilized (any stage!)
		if fertilized:
			for fi in range(4):
				var ffi: float = float(fi)
				var lift: float = fmod(clock * 11.5 + ffi * 10.5 + float(bed_index) * 3.0, 30.0)
				var fx: float = cx + cos(clock * 1.6 + ffi * 2.1) * 28.0
				var fy: float = (soil_y - 2.0) - lift
				var fa: float = 0.45 + 0.50 * (0.5 + 0.5 * sin(clock * 5.0 + ffi * 1.8))
				_draw_pixel_sparkle(Vector2(fx, fy), 2.5, Color(0.45, 0.95, 1.0, fa))
			# Compact cyan star-dust medallion top-left
			var stx: float = 15.0
			var sty: float = 15.0 + cos(clock * 3.0 + float(bed_index)) * 1.1
			draw_circle(Vector2(stx, sty), 9.5, Color(0.24, 0.14, 0.06, 0.72))
			draw_circle(Vector2(stx, sty), 8.0, Color(0.12, 0.56, 0.72, 0.90))
			_draw_pixel_sparkle(Vector2(stx, sty), 4.2, Color("c8fbff"))
			draw_rect(Rect2(floorf(stx) - 1.0, floorf(sty) - 1.0, 2.0, 2.0), Color(1.0, 1.0, 1.0, 0.96))

		# 5. Cozy copper watering-can badge + blue dew glint when watered
		if watered:
			var bx: float = s.x - 16.0
			var by: float = 15.0 + sin(clock * 3.0 + float(bed_index)) * 1.2
			draw_circle(Vector2(bx, by), 11.5, Color(0.24, 0.14, 0.06, 0.72))
			draw_circle(Vector2(bx, by), 10.0, Color(0.26, 0.66, 0.88, 0.82))
			draw_texture_rect(WATERING_CAN_TEX, Rect2(roundf(bx - 9.0), roundf(by - 9.0), 18.0, 18.0), false)
			var dew_a: float = 0.55 + 0.42 * sin(clock * 4.5 + float(bed_index))
			_draw_pixel_sparkle(Vector2(bx - 8.0, by + 6.0), 2.2, Color(0.75, 0.96, 1.0, dew_a))

		# 6. Subtle 1px dark-oak recessed inner window bevel
		draw_rect(Rect2(0.0, 0.0, s.x, 1.0), Color(0.18, 0.10, 0.04, 0.55))
		draw_rect(Rect2(0.0, 0.0, 1.0, s.y), Color(0.18, 0.10, 0.04, 0.45))
		draw_rect(Rect2(0.0, s.y - 1.0, s.x, 1.0), Color(0.95, 0.82, 0.58, 0.30))
		draw_rect(Rect2(s.x - 1.0, 0.0, 1.0, s.y), Color(0.95, 0.82, 0.58, 0.25))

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


var _book: PanelContainer
var _selected_seed: String = "strawberry"
var _seed_btns: Dictionary = {}
var _counter_lbl: Label
var _dust_strip_lbl: Label
var _bed_views: Array[Dictionary] = []
var _last_bed_states: Array[String] = ["", "", "", ""]
var _clock: float = 0.0
var _hybrid_tex_cache: Dictionary = {}
var _giant_tex: Texture2D = GIANT_PUMPKIN_TEX
var _slot_normal_sb: StyleBoxTexture = null
var _slot_ripe_sb: StyleBoxTexture = null
var _seed_pill_styles: Dictionary = {}


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_preload_garden_textures()
	_build_ui()
	get_viewport().size_changed.connect(_sync_book_scale)
	call_deferred("_sync_book_scale")
	EventBus.garden_requested.connect(_open_garden)
	EventBus.garden_changed.connect(_on_garden_changed)
	EventBus.item_collected.connect(_on_item_collected)


func _preload_garden_textures() -> void:
	_hybrid_tex_cache["ice_strawberry"] = HYBRID_ICE_STRAWBERRY_TEX
	_hybrid_tex_cache["moon_clover"] = HYBRID_MOON_CLOVER_TEX
	_hybrid_tex_cache["golden_honeyberry"] = HYBRID_GOLDEN_HONEYBERRY_TEX
	_hybrid_tex_cache["twilight_berry"] = HYBRID_TWILIGHT_BERRY_TEX
	_giant_tex = GIANT_PUMPKIN_TEX
	_slot_normal_sb = PopuhovoTheme.make_slot_style(false)
	_slot_ripe_sb = PopuhovoTheme.make_slot_style(true)
	_seed_pill_styles = {
		"sel_norm": _make_seed_pill_style(true, false),
		"sel_hov": _make_seed_pill_style(true, true),
		"unsel_norm": _make_seed_pill_style(false, false),
		"unsel_hov": _make_seed_pill_style(false, true),
		"press": _make_seed_pill_style(true, false, true),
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


func _build_ui() -> void:
	var scrim := ColorRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.06, 0.04, 0.06, 0.60)
	add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_book = PanelContainer.new()
	_book.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_book.custom_minimum_size = Vector2(1012, 668)
	_book.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(34, 24))
	center.add_child(_book)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 8)
	_book.add_child(root_vbox)

	# Header Row
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	root_vbox.add_child(hdr)

	var title_lbl := PopuhovoTheme.make_label(
		"🌿 Волшебная оранжерея · Грядки попушочка",
		21,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(title_lbl)

	var hdr_sp := Control.new()
	hdr_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(hdr_sp)

	_counter_lbl = PopuhovoTheme.make_label("", 14, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_counter_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(_counter_lbl)

	var close_btn := PopuhovoTheme.make_button("✕ [Esc]", "", 14, Vector2(118, 38), 24)
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(_close_garden)
	hdr.add_child(close_btn)

	# Top Seed Selector Row (6 cozy pill buttons with crisp NEAREST pixel icons + LINEAR labels)
	var seed_row := HBoxContainer.new()
	seed_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	seed_row.add_theme_constant_override("separation", 8)
	root_vbox.add_child(seed_row)

	_seed_btns.clear()
	for cid in CROP_IDS:
		var item_cfg: Dictionary = DataRegistry.get_item(cid)
		var crop_name: String = DataRegistry.loc(str(item_cfg.get("name_key", cid)))

		var pbtn := Button.new()
		pbtn.text = ""
		pbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pbtn.custom_minimum_size = Vector2(0, 38)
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
		p_mc.add_theme_constant_override("margin_left", 8)
		p_mc.add_theme_constant_override("margin_right", 8)
		p_mc.add_theme_constant_override("margin_top", 4)
		p_mc.add_theme_constant_override("margin_bottom", 4)
		pbtn.add_child(p_mc)

		var p_row := HBoxContainer.new()
		p_row.alignment = BoxContainer.ALIGNMENT_CENTER
		p_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p_row.add_theme_constant_override("separation", 6)
		p_mc.add_child(p_row)

		var p_ico := TextureRect.new()
		p_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		p_ico.custom_minimum_size = Vector2(20, 20)
		p_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		p_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		p_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p_ico.texture = _get_crop_icon_texture(cid)
		p_row.add_child(p_ico)

		var p_lbl := PopuhovoTheme.make_label(crop_name, 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
		p_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		p_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p_row.add_child(p_lbl)

		_seed_btns[cid] = pbtn

	# Adjacency Clarity & Starlight Dust Strip
	var adj_row := HBoxContainer.new()
	adj_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	adj_row.add_theme_constant_override("separation", 10)
	root_vbox.add_child(adj_row)

	var adj_lbl := PopuhovoTheme.make_label(
		"🌱 Соседние грядки (по горизонтали и вертикали) скрещиваются!",
		13,
		Color("4e3c24"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	adj_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	adj_row.add_child(adj_lbl)

	var dust_box := HBoxContainer.new()
	dust_box.add_theme_constant_override("separation", 5)
	adj_row.add_child(dust_box)

	var dust_ico := TextureRect.new()
	dust_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	dust_ico.custom_minimum_size = Vector2(18, 18)
	dust_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dust_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	dust_ico.texture = STAR_DUST_TEX
	dust_box.add_child(dust_ico)

	_dust_strip_lbl = PopuhovoTheme.make_label(
		"Звёздная пыльца: ×0 · Звездопад / Шустрик-Меняла",
		12,
		Color("1f6a82"),
		HORIZONTAL_ALIGNMENT_RIGHT,
		false,
		true
	)
	_dust_strip_lbl.tooltip_text = STAR_DUST_TOOLTIP
	dust_box.add_child(_dust_strip_lbl)

	# 2x2 Grid of 4 Sunlit Garden Bed Cards (0-1 top row, 2-3 bottom row)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 10)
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
		hbox.add_theme_constant_override("separation", 10)
		card.add_child(hbox)

		var canvas_frame := PanelContainer.new()
		canvas_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		canvas_frame.custom_minimum_size = Vector2(150, 148)
		canvas_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		canvas_frame.add_theme_stylebox_override("panel", _slot_normal_sb)
		hbox.add_child(canvas_frame)

		var canvas := GardenBedCanvas.new()
		canvas.bed_index = idx
		canvas.giant_tex = _giant_tex
		canvas_frame.add_child(canvas)

		var info_col := VBoxContainer.new()
		info_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
		info_col.add_theme_constant_override("separation", 4)
		hbox.add_child(info_col)

		var top_row := HBoxContainer.new()
		top_row.add_theme_constant_override("separation", 6)
		info_col.add_child(top_row)

		var hybrid_ico := TextureRect.new()
		hybrid_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		hybrid_ico.custom_minimum_size = Vector2(22, 22)
		hybrid_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		hybrid_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		hybrid_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hybrid_ico.visible = false
		top_row.add_child(hybrid_ico)

		var crop_lbl := PopuhovoTheme.make_label("Пустая грядка", 16, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		crop_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		crop_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		top_row.add_child(crop_lbl)

		var bed_tag := PopuhovoTheme.make_label("Грядка %d" % (idx + 1), 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
		top_row.add_child(bed_tag)

		# Sandbox Mutation / Fertilizer Badge Strip (✨ ГИБРИД!, 🏆 +Чемпионская тыква!, ✦ Удобрено пыльцой)
		var badge_row := HFlowContainer.new()
		badge_row.add_theme_constant_override("h_separation", 5)
		badge_row.add_theme_constant_override("v_separation", 3)
		badge_row.visible = false
		info_col.add_child(badge_row)

		var hybrid_pill := _make_badge_pill("✨ ГИБРИД!", Color(0.93, 0.88, 1.0, 1.0), Color("8e56d6"), Color("4a1f8c"))
		hybrid_pill.visible = false
		badge_row.add_child(hybrid_pill)

		var giant_pill := _make_badge_pill("🏆 +Чемпионская тыква!", Color(1.0, 0.93, 0.68, 1.0), Color("cf8a18"), Color("784106"))
		giant_pill.visible = false
		badge_row.add_child(giant_pill)

		var fert_pill := _make_badge_pill("✦ Удобрено пыльцой", Color(0.84, 0.97, 0.99, 1.0), Color("2aa2bd"), Color("115d73"))
		fert_pill.visible = false
		badge_row.add_child(fert_pill)

		var status_lbl := PopuhovoTheme.make_label("Пустая грядка", 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info_col.add_child(status_lbl)

		var hint_lbl := PopuhovoTheme.make_label("", 12, PopuhovoTheme.INK_MUTED)
		hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info_col.add_child(hint_lbl)

		var pbar := ProgressBar.new()
		pbar.custom_minimum_size = Vector2(0, 14)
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

		var plant_btn := _make_garden_action_btn("Посадить", SPROUTS_ICON_TEX, 13, Vector2(138, 36))
		plant_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		plant_btn.pressed.connect(func() -> void:
			if FluffSystem.plant_garden_crop(captured_idx, _selected_seed):
				_refresh_all()
		)
		btn_row.add_child(plant_btn)

		var water_btn := _make_garden_action_btn("Полить", WATERING_CAN_ICON_TEX, 13, Vector2(106, 36), Color(0.95, 0.99, 1.0, 1.0))
		water_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		water_btn.pressed.connect(func() -> void:
			var plots: Array[Dictionary] = FluffSystem.garden_plots
			var is_watered: bool = captured_idx < plots.size() and bool(plots[captured_idx].get("watered", false))
			if not is_watered and FluffSystem.water_garden_plot(captured_idx):
				_refresh_all()
		)
		btn_row.add_child(water_btn)

		var fert_btn := _make_garden_action_btn(
			"Пыльца (×0)",
			STAR_DUST_TEX,
			12,
			Vector2(124, 36),
			Color(0.84, 0.97, 1.0, 1.0),
			Color("0c485c"),
			false
		)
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

		var harvest_btn := _make_garden_action_btn("★ Собрать урожай", null, 13, Vector2(168, 36), Color(1.0, 0.96, 0.80, 1.0))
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

	# Compact Bottom Hybrid Guide Strip (2x2 mini-grid with crisp pixel icons)
	var guide_panel := PanelContainer.new()
	guide_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var gp_sb := StyleBoxFlat.new()
	gp_sb.bg_color = Color(0.955, 0.925, 0.855, 0.96)
	gp_sb.border_color = Color("bfa06e")
	gp_sb.set_border_width_all(2)
	gp_sb.set_corner_radius_all(9)
	gp_sb.content_margin_left = 12
	gp_sb.content_margin_right = 12
	gp_sb.content_margin_top = 6
	gp_sb.content_margin_bottom = 6
	guide_panel.add_theme_stylebox_override("panel", gp_sb)
	root_vbox.add_child(guide_panel)

	var guide_vbox := VBoxContainer.new()
	guide_vbox.add_theme_constant_override("separation", 4)
	guide_panel.add_child(guide_vbox)

	var guide_hdr := PopuhovoTheme.make_label(
		"✨ Памятка гибридов · сажай пары рядом (слева/справа или сверху/снизу)",
		12,
		Color("6c4412"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	guide_vbox.add_child(guide_hdr)

	var guide_grid := GridContainer.new()
	guide_grid.columns = 2
	guide_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	guide_grid.add_theme_constant_override("h_separation", 18)
	guide_grid.add_theme_constant_override("v_separation", 4)
	guide_vbox.add_child(guide_grid)

	for rspec: Dictionary in HYBRID_GUIDE_RECIPES:
		var item_row := HBoxContainer.new()
		item_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		item_row.add_theme_constant_override("separation", 6)
		guide_grid.add_child(item_row)

		var g_ico := TextureRect.new()
		g_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		g_ico.custom_minimum_size = Vector2(20, 20)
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
			12,
			PopuhovoTheme.INK_DARK,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			true
		)
		g_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		item_row.add_child(g_lbl)

	_refresh_all()


func _sync_book_scale() -> void:
	if _book == null or not is_inside_tree():
		return
	var vp: Vector2 = get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var base := Vector2(1012.0, 668.0)
	var sc: float = clampf(minf((vp.x - 24.0) / base.x, (vp.y - 24.0) / base.y), 0.55, 1.0)
	_book.pivot_offset = _book.size * 0.5
	_book.scale = Vector2(sc, sc)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("toggle_pause"):
		get_viewport().set_input_as_handled()
		_close_garden()


func _open_garden() -> void:
	visible = true
	AudioSystem.play_page_turn()
	_refresh_all()
	_sync_book_scale()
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


func _make_badge_pill(text: String, bg: Color, border: Color, text_col: Color) -> PanelContainer:
	var pill := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 7
	sb.content_margin_right = 7
	sb.content_margin_top = 1
	sb.content_margin_bottom = 1
	pill.add_theme_stylebox_override("panel", sb)
	var lbl := PopuhovoTheme.make_label(text, 11, text_col, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	pill.add_child(lbl)
	return pill


func _make_garden_action_btn(
	label_text: String,
	icon_tex: Texture2D,
	font_size: int,
	min_sz: Vector2,
	tint: Color = Color.WHITE,
	font_col: Color = PopuhovoTheme.INK_DARK,
	play_click: bool = true
) -> Button:
	var btn := Button.new()
	btn.text = ""
	btn.custom_minimum_size = min_sz
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE

	var norm_sb: StyleBoxTexture = PopuhovoTheme.make_button_style("ui_btn_compact_normal.png", 8, 5, true)
	norm_sb.modulate_color = tint
	var hov_sb: StyleBoxTexture = PopuhovoTheme.make_button_style("ui_btn_compact_hover.png", 8, 5, true)
	hov_sb.modulate_color = tint
	var prs_sb: StyleBoxTexture = PopuhovoTheme.make_button_style("ui_btn_compact_pressed.png", 8, 5, true)
	prs_sb.modulate_color = tint
	var dis_sb: StyleBoxTexture = PopuhovoTheme.make_button_style("ui_btn_compact_disabled.png", 8, 5, true)

	btn.add_theme_stylebox_override("normal", norm_sb)
	btn.add_theme_stylebox_override("hover", hov_sb)
	btn.add_theme_stylebox_override("pressed", prs_sb)
	btn.add_theme_stylebox_override("disabled", dis_sb)

	var mc := MarginContainer.new()
	mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mc.add_theme_constant_override("margin_left", 14)
	mc.add_theme_constant_override("margin_right", 14)
	mc.add_theme_constant_override("margin_top", 4)
	mc.add_theme_constant_override("margin_bottom", 4)
	btn.add_child(mc)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 4)
	mc.add_child(row)

	var ico := TextureRect.new()
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.custom_minimum_size = Vector2(16, 16)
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
	lbl.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.86, 0.45))
	lbl.add_theme_constant_override("outline_size", 1)
	row.add_child(lbl)

	btn.set_meta("btn_label", lbl)
	btn.set_meta("btn_icon", ico)
	btn.set_meta("btn_font_color", font_col)

	btn.button_down.connect(func() -> void:
		if not btn.disabled:
			mc.add_theme_constant_override("margin_top", 5)
			mc.add_theme_constant_override("margin_bottom", 3)
	)
	btn.button_up.connect(func() -> void:
		mc.add_theme_constant_override("margin_top", 4)
		mc.add_theme_constant_override("margin_bottom", 4)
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
		lbl.add_theme_color_override("font_color", Color(0.38, 0.30, 0.22, 0.72) if is_disabled else base_col)
	var ico: TextureRect = btn.get_meta("btn_icon", null) as TextureRect
	if ico != null:
		if icon_tex != null:
			ico.texture = icon_tex
			ico.visible = true
		ico.modulate = Color(0.75, 0.72, 0.68, 0.65) if is_disabled else Color.WHITE


func _make_seed_pill_style(selected: bool, hover: bool = false, pressed: bool = false) -> StyleBoxTexture:
	var fname: String = "ui_hud_pill_pressed.png" if pressed else ("ui_hud_pill_hover.png" if (hover or selected) else "ui_hud_pill_normal.png")
	var sb: StyleBoxTexture = PopuhovoTheme.make_hud_pill_style(fname, 0, 0)
	if selected:
		sb.modulate_color = Color(1.0, 0.96, 0.76, 1.0)
	elif hover:
		sb.modulate_color = Color(1.0, 0.98, 0.90, 1.0)
	else:
		sb.modulate_color = Color(0.93, 0.90, 0.85, 0.95)
	return sb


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
		btn.modulate = Color(1.0, 1.0, 1.0, 1.0) if selected else Color(0.94, 0.91, 0.86, 0.96)


func _make_bed_card_style(stage: int, watered: bool, has_hybrid: bool, fertilized: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	if stage >= 3 and has_hybrid:
		sb.bg_color = Color(0.965, 0.945, 1.0, 1.0)
		sb.border_color = Color("945ad9")
		sb.set_border_width_all(3)
	elif stage >= 3:
		sb.bg_color = Color(1.0, 0.965, 0.855, 1.0)
		sb.border_color = Color("d89a2c")
		sb.set_border_width_all(3)
	elif stage >= 1 and fertilized:
		sb.bg_color = Color(0.925, 0.975, 0.985, 1.0)
		sb.border_color = Color("369db8")
		sb.set_border_width_all(2)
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
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb


func _refresh_beds(from_process: bool) -> void:
	var plots: Array[Dictionary] = FluffSystem.garden_plots
	var dust_count: int = FluffSystem.get_item_count("star_dust")
	var planted_count: int = 0
	var ready_count: int = 0

	if _dust_strip_lbl != null:
		_dust_strip_lbl.text = "Звёздная пыльца: ×%d · Звездопад / Шустрик-Меняла" % dust_count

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
		var canvas_frame: PanelContainer = view["canvas_frame"] as PanelContainer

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
			status_lbl.text = "Пустая грядка"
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
			status_lbl.text = "✨ Редкий гибрид созрел!" if has_hybrid else "★ Созрело! Можно собирать"
			pbar.visible = true
			pbar.value = 100.0

		var state_sig: String = "%s|%d|%s|%s|%s|%s|%d" % [
			crop, stage, str(watered), hybrid_id, str(is_giant), str(fertilized), dust_count,
		]
		if not from_process or _last_bed_states[idx] != state_sig:
			_last_bed_states[idx] = state_sig
			card.add_theme_stylebox_override("panel", _make_bed_card_style(stage, watered, has_hybrid, fertilized))
			if canvas_frame != null:
				canvas_frame.add_theme_stylebox_override("panel", _slot_ripe_sb if stage >= 3 else _slot_normal_sb)

			# Hybrid pixel icon next to title
			if has_hybrid and stage >= 1:
				var htex: Texture2D = _get_hybrid_texture(hybrid_id)
				hybrid_ico.texture = htex
				hybrid_ico.visible = htex != null
			else:
				hybrid_ico.visible = false

			# Sparkling mutation & fertilizer badges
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
				status_lbl.add_theme_color_override("font_color", Color("1b6d85") if fertilized else Color("367339"))
				if fertilized:
					hint_lbl.text = "✦ Удобрено пыльцой · ускоренный рост и шанс гибрида 100%!"
					hint_lbl.add_theme_color_override("font_color", Color("16657c"))
					_set_garden_action_btn(water_btn, "Полито", true, WATERING_CAN_ICON_TEX)
				elif watered:
					hint_lbl.text = "💧 Полито · растёт быстрее (+3 шт.)"
					hint_lbl.add_theme_color_override("font_color", Color("2c6e8f"))
					_set_garden_action_btn(water_btn, "Полито", true, WATERING_CAN_ICON_TEX)
				else:
					hint_lbl.text = "☀ Полей или посыпь пыльцой для ускорения и гибридов"
					hint_lbl.add_theme_color_override("font_color", Color("8a5a2b"))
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
				crop_lbl.add_theme_color_override("font_color", Color("50228a") if has_hybrid else PopuhovoTheme.INK_DARK)
				status_lbl.add_theme_color_override("font_color", Color("7a35c4") if has_hybrid else Color("b56d14"))
				var harvest_ico: Texture2D = _giant_tex if is_giant else (_get_hybrid_texture(hybrid_id) if has_hybrid else _get_crop_icon_texture(crop))
				if has_hybrid:
					var h_qty: int = 2 if watered else 1
					hint_lbl.text = "Урожай: %d× %s + 1× %s" % [h_qty, hybrid_name, base_name]
					hint_lbl.add_theme_color_override("font_color", Color("4d2a7d"))
					_set_garden_action_btn(harvest_btn, "✨ Собрать гибрид", false, harvest_ico)
				else:
					hint_lbl.text = "Урожай: %d шт." % (3 if watered else 2)
					hint_lbl.add_theme_color_override("font_color", Color("2c6a38"))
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
