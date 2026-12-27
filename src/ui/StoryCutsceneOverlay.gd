class_name StoryCutsceneOverlay
extends Control

## Chapter transition banner + living 16-bit animated storybook cutscene player:
## - "popuhovo_origin": 5 living multi-layered 16-bit animated chapters introducing Popuhovo.
## - "magic_marshes_legend": 4 living 16-bit animated scenes for Chapter IV with Popushok3DAnimator cast.
## - "royal_coronation": 3 grand animated finale scenes culminating in the 360-degree Golden Crown spin.
## - "otsi_head_epilogue": 3 adorable canonical Dragon Castle epilogue scenes with Otsi, Larn,
##   Royal Gold Popushok, and Snezhinka perched cozily on Otsi's head.

signal cutscene_finished(cutscene_id: String)

const CUTSCENE_MARSH := "magic_marshes_legend"
const CUTSCENE_ORIGIN := "popuhovo_origin"
const CUTSCENE_CORONATION := "royal_coronation"
const CUTSCENE_OTSI_EPILOGUE := "otsi_head_epilogue"

const SLIDE_DURATION_MARSH := 7.5
const SLIDE_DURATION_ORIGIN := 9.5
const SLIDE_DURATION_CORONATION := 10.0
const SLIDE_DURATION_OTSI_EPILOGUE := 9.5

const MARSH_SLIDES: Array[Dictionary] = [
	{"title_key": "CUTSCENE_MARSH_S0_TITLE", "body_key": "CUTSCENE_MARSH_S0_BODY"},
	{"title_key": "CUTSCENE_MARSH_S1_TITLE", "body_key": "CUTSCENE_MARSH_S1_BODY"},
	{"title_key": "CUTSCENE_MARSH_S2_TITLE", "body_key": "CUTSCENE_MARSH_S2_BODY"},
	{"title_key": "CUTSCENE_MARSH_S3_TITLE", "body_key": "CUTSCENE_MARSH_S3_BODY"},
]

const ORIGIN_SLIDES: Array[Dictionary] = [
	{
		"title_key": "CUTSCENE_ORIGIN_S0_TITLE",
		"body_key": "CUTSCENE_ORIGIN_S0_BODY",
		"image": "res://assets/original/cutscenes/origin_0.png",
		"mood": "meadow_gold",
	},
	{
		"title_key": "CUTSCENE_ORIGIN_S1_TITLE",
		"body_key": "CUTSCENE_ORIGIN_S1_BODY",
		"image": "res://assets/original/cutscenes/origin_1.png",
		"mood": "oak_glade",
	},
	{
		"title_key": "CUTSCENE_ORIGIN_S2_TITLE",
		"body_key": "CUTSCENE_ORIGIN_S2_BODY",
		"image": "res://assets/original/cutscenes/origin_2.png",
		"mood": "bramble_gloom",
	},
	{
		"title_key": "CUTSCENE_ORIGIN_S3_TITLE",
		"body_key": "CUTSCENE_ORIGIN_S3_BODY",
		"image": "res://assets/original/cutscenes/origin_3.png",
		"mood": "dusk_horizon",
	},
	{
		"title_key": "CUTSCENE_ORIGIN_S4_TITLE",
		"body_key": "CUTSCENE_ORIGIN_S4_BODY",
		"image": "res://assets/original/cutscenes/origin_4.png",
		"mood": "dawn_legend",
	},
]

const CORONATION_SLIDES: Array[Dictionary] = [
	{
		"title_key": "CORONATION_SLIDE_0_TITLE",
		"body_key": "CORONATION_SLIDE_0_TEXT",
		"mood": "coronation_gathering",
	},
	{
		"title_key": "CORONATION_SLIDE_1_TITLE",
		"body_key": "CORONATION_SLIDE_1_TEXT",
		"mood": "coronation_crown",
	},
	{
		"title_key": "CORONATION_SLIDE_2_TITLE",
		"body_key": "CORONATION_SLIDE_2_TEXT",
		"mood": "coronation_aurora",
	},
]

const OTSI_EPILOGUE_SLIDES: Array[Dictionary] = [
	{
		"title": "Королевские гости без приглашения",
		"body": "После коронации и свершения судьбы Попухово Королевский попушок и Снежинка сами прилетели в Замок Драконов — без единого уговора.",
		"mood": "epilogue_terrace",
	},
	{
		"title": "Самый тёплый королевский трон",
		"body": "Два тёплых пушистых комочка мягко опустились прямо на макушку Оци. Дракон замер, боясь даже чихнуть, а Ларн тихо улыбнулся над раскрытой летописью.",
		"mood": "epilogue_throne",
	},
	{
		"title": "Двойной королевский уют",
		"body": "«Значит, я всё-таки заслужил самое главное сокровище!» — прошептал Оци. Отныне в Замке Драконов навсегда царит двойной королевский уют.",
		"mood": "epilogue_cozy",
	},
]


class CutsceneStageArt extends RefCounted:
	static var _tex_cache: Dictionary = {}

	static func _safe_load_tex(path: String) -> Texture2D:
		if path.is_empty():
			return null
		if _tex_cache.has(path):
			var cached_v: Variant = _tex_cache.get(path, null)
			if cached_v is Texture2D:
				return cached_v as Texture2D
		var result: Texture2D = null
		if ResourceLoader.exists(path):
			var loaded: Variant = load(path)
			if loaded is Texture2D:
				result = loaded as Texture2D
		if result == null:
			var abs_path: String = ProjectSettings.globalize_path(path)
			if FileAccess.file_exists(abs_path):
				var img := Image.load_from_file(abs_path)
				if img != null and not img.is_empty():
					result = ImageTexture.create_from_image(img)
		if result != null:
			_tex_cache[path] = result
		return result

	static func _load_portrait_bundle(species_key: String) -> Dictionary:
		var ui_dir := "res://assets/original/ui/"
		return {
			"idle": _safe_load_tex("%sportrait_%s.png" % [ui_dir, species_key]),
			"blink": _safe_load_tex("%sportrait_%s_blink.png" % [ui_dir, species_key]),
			"talk": _safe_load_tex("%sportrait_%s_talk.png" % [ui_dir, species_key]),
		}

	static func _load_parallax_layers(dir_path: String) -> Array[Texture2D]:
		var names: Array[String] = [
			"layer_0_sky.png",
			"layer_1_peaks.png",
			"layer_2_clouds.png",
			"layer_3_hills.png",
			"layer_4_trees.png",
			"layer_5_ground.png",
			"layer_6_canopy.png",
		]
		var out: Array[Texture2D] = []
		for fname: String in names:
			out.append(_safe_load_tex("%s%s" % [dir_path, fname]))
		return out

	static func _draw_pixel_heart_at(ci: CanvasItem, center: Vector2, r: float, col: Color) -> void:
		if col.a <= 0.01 or r <= 0.5:
			return
		ci.draw_circle(center + Vector2(-r * 0.48, -r * 0.12), r * 0.54, col)
		ci.draw_circle(center + Vector2(r * 0.48, -r * 0.12), r * 0.54, col)
		var tri := PackedVector2Array([
			center + Vector2(-r * 0.98, r * 0.04),
			center + Vector2(r * 0.98, r * 0.04),
			center + Vector2(0.0, r * 1.18),
		])
		ci.draw_colored_polygon(tri, col)

	static func _draw_star_glint_at(ci: CanvasItem, center: Vector2, r: float, col: Color) -> void:
		if col.a <= 0.01 or r <= 0.5:
			return
		SparkleFx.draw_star_glint(ci, center, maxf(6.0, r * 2.5), col, r >= 4.0)

	static func _draw_snowflake_at(ci: CanvasItem, center: Vector2, r: float, col: Color) -> void:
		if col.a <= 0.01 or r <= 0.5:
			return
		SparkleFx.draw_snowflake(ci, center, maxf(6.0, r * 2.4), col.a)

	static func _draw_aurora_ribbons_at(ci: CanvasItem, w: float, h: float, clock: float, base_y_frac: float, alpha_mul: float = 1.0) -> void:
		if alpha_mul <= 0.01:
			return
		var ribbon_cols: Array[Color] = [
			Color(0.28, 0.96, 0.80, 0.14 * alpha_mul),
			Color(0.56, 0.72, 1.0, 0.12 * alpha_mul),
			Color(0.86, 0.58, 0.98, 0.09 * alpha_mul),
		]
		for r_idx: int in range(ribbon_cols.size()):
			var by: float = h * (base_y_frac + float(r_idx) * 0.072)
			var band_h: float = 18.0 + float(r_idx) * 4.0
			var pts := PackedVector2Array()
			for step: int in range(13):
				var fx: float = w * (-0.04 + float(step) * 0.09)
				var wave: float = sin(clock * (0.72 + float(r_idx) * 0.18) + float(step) * 0.55 + float(r_idx) * 1.9) * 11.0
				pts.append(Vector2(fx, by + wave))
			for step: int in range(12, -1, -1):
				var fx: float = w * (-0.04 + float(step) * 0.09)
				var wave: float = sin(clock * (0.72 + float(r_idx) * 0.18) + float(step) * 0.55 + float(r_idx) * 1.9) * 8.0
				pts.append(Vector2(fx, by + band_h + wave))
			var pulse: float = 0.78 + 0.22 * sin(clock * 1.2 + float(r_idx) * 1.7)
			var base_c: Color = ribbon_cols[r_idx]
			ci.draw_colored_polygon(pts, Color(base_c.r, base_c.g, base_c.b, base_c.a * pulse))

	static func _draw_warm_dome_at(
		ci: CanvasItem,
		center: Vector2,
		radius: float,
		clock: float,
		col_outer: Color,
		col_inner: Color,
		alpha_mul: float = 1.0
	) -> void:
		if alpha_mul <= 0.01 or radius <= 8.0:
			return
		var pulse: float = 0.85 + 0.15 * sin(clock * 2.4)
		var r_eff: float = radius * (0.985 + 0.015 * sin(clock * 1.9))
		# Soft luminous dome fill
		var dome_pts := PackedVector2Array()
		for seg: int in range(25):
			var ang: float = PI + (float(seg) / 24.0) * PI
			dome_pts.append(center + Vector2(cos(ang) * r_eff, sin(ang) * r_eff))
		ci.draw_colored_polygon(dome_pts, Color(col_inner.r, col_inner.g, col_inner.b, col_inner.a * 0.14 * pulse * alpha_mul))
		ci.draw_arc(center, r_eff + 3.0, PI, TAU, 36, Color(col_outer.r, col_outer.g, col_outer.b, 0.24 * pulse * alpha_mul), 6.0)
		ci.draw_arc(center, r_eff, PI, TAU, 36, Color(col_outer.r, col_outer.g, col_outer.b, 0.78 * pulse * alpha_mul), 2.4)
		ci.draw_arc(center, r_eff - 4.0, PI, TAU, 36, Color(col_inner.r, col_inner.g, col_inner.b, 0.42 * pulse * alpha_mul), 1.4)
		for g_i: int in range(7):
			var a: float = PI + 0.14 + fmod(float(g_i) * 0.42 + clock * 0.16, PI - 0.28)
			var gp: Vector2 = center + Vector2(cos(a) * r_eff, sin(a) * r_eff)
			var gp_a: float = (0.45 + 0.55 * absf(sin(clock * 2.8 + float(g_i) * 1.3))) * alpha_mul
			_draw_star_glint_at(ci, gp, 3.6, Color(1.0, 0.96, 0.78, gp_a))

	static func _draw_tiled_parallax_layer(
		ci: CanvasItem,
		tex: Texture2D,
		w: float,
		h: float,
		scroll_x: float,
		tint: Color = Color.WHITE
	) -> void:
		if tex == null:
			return
		var aspect: float = maxf(w / 384.0, h / 216.0)
		var scaled_w: float = 384.0 * aspect
		var scaled_h: float = 216.0 * aspect
		var y_off: float = (h - scaled_h) * 0.5
		var shift: float = fmod(scroll_x, scaled_w)
		if shift > 0.0:
			shift -= scaled_w
		for k: int in range(3):
			var dx: float = shift + float(k) * scaled_w
			if dx + scaled_w >= -4.0 and dx <= w + 4.0:
				ci.draw_texture_rect(tex, Rect2(dx, y_off, scaled_w, scaled_h), false, tint)

	static func _draw_spr_pixel(
		ci: CanvasItem,
		tex: Texture2D,
		center: Vector2,
		scale_vec: Vector2,
		flip_x: bool = false,
		col: Color = Color.WHITE
	) -> void:
		if tex == null:
			return
		var sx: float = -scale_vec.x if flip_x else scale_vec.x
		var sy: float = scale_vec.y
		var tw: float = float(tex.get_width())
		var th: float = float(tex.get_height())
		ci.draw_set_transform(Vector2(roundf(center.x), roundf(center.y)), 0.0, Vector2(sx, sy))
		ci.draw_texture_rect(tex, Rect2(-tw * 0.5, -th * 0.5, tw, th), false, col)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	static func _draw_popushok_bundle(
		ci: CanvasItem,
		bundle: Dictionary,
		pos: Vector2,
		draw_sz: Vector2,
		rig: Popushok3DAnimator.TurnRig,
		mode: String,
		extra_opts: Dictionary = {}
	) -> void:
		var idle_v: Variant = bundle.get("idle", null)
		var blink_v: Variant = bundle.get("blink", null)
		var talk_v: Variant = bundle.get("talk", null)
		var idle_tex: Texture2D = idle_v as Texture2D if idle_v is Texture2D else null
		var blink_tex: Texture2D = blink_v as Texture2D if blink_v is Texture2D else null
		var talk_tex: Texture2D = talk_v as Texture2D if talk_v is Texture2D else null
		var opts: Dictionary = {
			"draw_wings": true,
			"draw_paws": mode == "hop" or mode == "run" or mode == "walk",
			"draw_shadow": true,
			"slices": 10,
		}
		if blink_tex != null:
			opts["blink_tex"] = blink_tex
		if talk_tex != null:
			opts["talk_tex"] = talk_tex
		for k: Variant in extra_opts.keys():
			opts[k] = extra_opts[k]
		Popushok3DAnimator.draw_popushok_3d(ci, idle_tex, pos, draw_sz, rig, mode, opts)


class OriginStoryCanvas extends Control:
	var cutscene_id: String = CUTSCENE_ORIGIN
	var slide_idx: int = 0
	var slide_t: float = 0.0
	var t: float = 0.0
	var fade_alpha: float = 0.0
	var prev_slide_idx: int = -1
	var _slides: Array[Dictionary] = []
	var _slide_duration: float = SLIDE_DURATION_ORIGIN

	# Canonical 16-bit portrait bundles & sprite sheets
	var _p_baby: Dictionary = {}
	var _p_gold: Dictionary = {}
	var _p_snezhik: Dictionary = {}
	var _p_gnezdyuh: Dictionary = {}
	var _p_strawberry: Dictionary = {}
	var _p_mint: Dictionary = {}
	var _tex_trepuh_muddy: Texture2D
	var _tex_larn_sheet: Texture2D
	var _tex_otsi_sheet: Texture2D
	var _tex_swamp_sheet: Texture2D

	# Static watercolor storybook plates for the Popuhovo Origin intro (5 canonical illustrations)
	var _origin_static_textures: Array[Texture2D] = []

	# 16-bit parallax layers & scenery props
	var _px_meadow: Array[Texture2D] = []
	var _px_bramble: Array[Texture2D] = []
	var _tex_snow_sky: Texture2D
	var _tex_horizon_bg: Texture2D
	var _tex_tea_set: Texture2D
	var _tex_castle_terrace: Texture2D
	var _tex_castle_hall: Texture2D
	var _tex_dragon_arch: Texture2D
	var _tex_swamp_hut: Texture2D
	var _tex_nest_tower: Texture2D
	var _tex_altar: Texture2D
	var _tex_lantern: Texture2D
	var _tex_bramble_shrine: Texture2D
	var _tex_campfire: Texture2D
	var _tex_blossom_shrub: Texture2D
	var _tex_strawberry_bush: Texture2D
	var _tex_mint_bush: Texture2D
	var _tex_mush: Texture2D
	var _tex_reeds: Texture2D
	var _tex_berry_pie: Texture2D

	# Persistent 3D animation rigs stepped every frame
	var _rig_hero: Popushok3DAnimator.TurnRig
	var _rig_snezhik: Popushok3DAnimator.TurnRig
	var _rig_gnezdyuh: Popushok3DAnimator.TurnRig
	var _rig_strawberry: Popushok3DAnimator.TurnRig
	var _rig_mint: Popushok3DAnimator.TurnRig
	var _rig_trepuh_a: Popushok3DAnimator.TurnRig
	var _rig_trepuh_b: Popushok3DAnimator.TurnRig
	var _rig_swamp: Popushok3DAnimator.TurnRig
	var _rig_larn: Popushok3DAnimator.TurnRig
	var _rig_otsi: Popushok3DAnimator.TurnRig

	# Per-slide choreography timers & states
	var _coronation_spin_started: bool = false
	var _coronation_is_gold: bool = false
	var _epilogue_landed: bool = false
	var _hero_spin_timer: float = 0.0
	var _crowd_spin_timer: float = 0.0
	var _crowd_spin_cursor: int = 0
	var _hero_pos: Vector2 = Vector2(312.0, 150.0)
	var _snezhik_pos: Vector2 = Vector2(440.0, 180.0)
	var _gnez_pos: Vector2 = Vector2(200.0, 200.0)
	var _straw_pos: Vector2 = Vector2(480.0, 210.0)
	var _mint_pos: Vector2 = Vector2(140.0, 210.0)
	var _trepuh_a_pos: Vector2 = Vector2(430.0, 200.0)
	var _trepuh_b_pos: Vector2 = Vector2(540.0, 215.0)
	var _swamp_pos: Vector2 = Vector2(126.0, 210.0)
	var _larn_pos: Vector2 = Vector2(455.0, 212.0)
	var _otsi_pos: Vector2 = Vector2(270.0, 212.0)

	func _init() -> void:
		clip_contents = true
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		_p_baby = CutsceneStageArt._load_portrait_bundle("player_baby")
		_p_gold = CutsceneStageArt._load_portrait_bundle("player_gold")
		_p_snezhik = CutsceneStageArt._load_portrait_bundle("snezhik")
		_p_gnezdyuh = CutsceneStageArt._load_portrait_bundle("gnezdyuh")
		_p_strawberry = CutsceneStageArt._load_portrait_bundle("strawberry_popuh")
		_p_mint = CutsceneStageArt._load_portrait_bundle("mint_popuh")
		_tex_trepuh_muddy = CutsceneStageArt._safe_load_tex("res://assets/original/ui/wash_trepuh_muddy.png")
		_tex_larn_sheet = CutsceneStageArt._safe_load_tex("res://assets/original/sprites/species/larn_anim_sheet.png")
		_tex_otsi_sheet = CutsceneStageArt._safe_load_tex("res://assets/original/sprites/species/otsi_anim_sheet.png")
		_tex_swamp_sheet = CutsceneStageArt._safe_load_tex("res://assets/original/sprites/species/swamp_master_48x64.png")

		_origin_static_textures.clear()
		for ospec: Dictionary in ORIGIN_SLIDES:
			_origin_static_textures.append(CutsceneStageArt._safe_load_tex(str(ospec.get("image", ""))))

		_px_meadow = CutsceneStageArt._load_parallax_layers("res://assets/original/parallax/")
		_px_bramble = CutsceneStageArt._load_parallax_layers("res://assets/original/parallax_bramble/")
		_tex_snow_sky = CutsceneStageArt._safe_load_tex("res://assets/original/parallax_snow/layer_0_sky.png")
		_tex_horizon_bg = CutsceneStageArt._safe_load_tex("res://assets/original/ui/cutscene_origin_horizon_bg.png")
		_tex_tea_set = CutsceneStageArt._safe_load_tex("res://assets/original/sandbox/sandbox_tea_set.png")
		_tex_castle_terrace = CutsceneStageArt._safe_load_tex("res://assets/original/puhflix/bg_cosmos.png")
		_tex_castle_hall = CutsceneStageArt._safe_load_tex("res://assets/original/ui/minigame_castle_ballroom_bg.png")
		_tex_dragon_arch = CutsceneStageArt._safe_load_tex("res://assets/original/buildings/dragon_castle_arch.png")
		_tex_swamp_hut = CutsceneStageArt._safe_load_tex("res://assets/original/buildings/swamp_master_hut.png")
		_tex_nest_tower = CutsceneStageArt._safe_load_tex("res://assets/original/buildings/nest_tower_3story.png")
		_tex_berry_pie = CutsceneStageArt._safe_load_tex("res://assets/original/icons/otsi_berry_pie.png")

		var gd := "res://assets/placeholder/glade_nest/"
		_tex_altar = CutsceneStageArt._safe_load_tex("%svillage/altar_puhaltar.png" % gd)
		_tex_lantern = CutsceneStageArt._safe_load_tex("%svillage/lantern_post.png" % gd)
		_tex_bramble_shrine = CutsceneStageArt._safe_load_tex("%svillage/prop_bramble_shrine.png" % gd)
		_tex_campfire = CutsceneStageArt._safe_load_tex("%svillage/village_campfire.png" % gd)
		_tex_blossom_shrub = CutsceneStageArt._safe_load_tex("%sbushes/bush_white_blossom_shrub.png" % gd)
		_tex_strawberry_bush = CutsceneStageArt._safe_load_tex("%sbushes/bush_strawberry_full.png" % gd)
		_tex_mint_bush = CutsceneStageArt._safe_load_tex("%sbushes/bush_herbs_mint.png" % gd)
		_tex_mush = CutsceneStageArt._safe_load_tex("%sbushes/bush_bog_mushrooms.png" % gd)
		_tex_reeds = CutsceneStageArt._safe_load_tex("%sbushes/bush_bog_cotton_reeds.png" % gd)

		_rig_hero = Popushok3DAnimator.TurnRig.new("player_baby", 1.0)
		_rig_snezhik = Popushok3DAnimator.TurnRig.new("snezhik", -1.0)
		_rig_gnezdyuh = Popushok3DAnimator.TurnRig.new("gnezdyuh", 1.0)
		_rig_strawberry = Popushok3DAnimator.TurnRig.new("strawberry_popuh", -1.0)
		_rig_mint = Popushok3DAnimator.TurnRig.new("mint_popuh", 1.0)
		_rig_trepuh_a = Popushok3DAnimator.TurnRig.new("trepuh_muddy", -1.0)
		_rig_trepuh_b = Popushok3DAnimator.TurnRig.new("trepuh_muddy", -1.0)
		_rig_swamp = Popushok3DAnimator.TurnRig.new("swamp_master", 1.0)
		_rig_larn = Popushok3DAnimator.TurnRig.new("larn", -1.0)
		_rig_otsi = Popushok3DAnimator.TurnRig.new("otsi", 1.0)

		set_cutscene(CUTSCENE_ORIGIN, ORIGIN_SLIDES, SLIDE_DURATION_ORIGIN)

	func set_slides(slides: Array[Dictionary], slide_dur: float) -> void:
		_slides = slides
		_slide_duration = maxf(1.0, slide_dur)
		slide_idx = 0
		prev_slide_idx = -1
		fade_alpha = 0.0
		slide_t = 0.0
		on_slide_entered(true)

	func set_cutscene(cid: String, slides: Array[Dictionary], slide_dur: float) -> void:
		cutscene_id = cid
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if cid == CUTSCENE_ORIGIN else CanvasItem.TEXTURE_FILTER_NEAREST
		set_slides(slides, slide_dur)

	func _reset_all_rigs() -> void:
		var all_rigs: Array[Popushok3DAnimator.TurnRig] = [
			_rig_hero,
			_rig_snezhik,
			_rig_gnezdyuh,
			_rig_strawberry,
			_rig_mint,
			_rig_trepuh_a,
			_rig_trepuh_b,
			_rig_swamp,
			_rig_larn,
			_rig_otsi,
		]
		for r: Popushok3DAnimator.TurnRig in all_rigs:
			r.last_pos = Vector2.INF
			r.vel = Vector2.ZERO
			r.spin_remaining = 0.0
			r.squash = Vector2.ONE
			r.tilt_rad = 0.0
			r.hop_px = 0.0
			r.auto_face_velocity = false

	func on_slide_entered(immediate: bool = false) -> void:
		slide_t = 0.0
		fade_alpha = 0.0 if immediate else (1.0 if prev_slide_idx >= 0 else 0.0)
		_reset_all_rigs()
		_coronation_spin_started = false
		_coronation_is_gold = false
		_epilogue_landed = false
		_hero_spin_timer = 0.8
		_crowd_spin_timer = 0.55
		_crowd_spin_cursor = 0

		# Configure canonical hero crown species for each cutscene & slide
		if cutscene_id == CUTSCENE_OTSI_EPILOGUE:
			_rig_hero.apply_species_palette("player_gold")
			_coronation_is_gold = true
		elif cutscene_id == CUTSCENE_CORONATION:
			if slide_idx >= 2:
				_rig_hero.apply_species_palette("player_gold")
				_coronation_is_gold = true
			else:
				_rig_hero.apply_species_palette("player_baby")
				_coronation_is_gold = false
		else:
			_rig_hero.apply_species_palette("player_baby")
			_coronation_is_gold = false

		# Prime initial 3D orientations per scene
		if cutscene_id == CUTSCENE_ORIGIN:
			if slide_idx == 0:
				_rig_hero.set_yaw_direct(1.42)
				_rig_mint.set_yaw_direct(0.58)
				_rig_strawberry.set_yaw_direct(-0.62)
			elif slide_idx == 1:
				_rig_gnezdyuh.set_yaw_direct(0.82)
				_rig_hero.set_yaw_direct(-0.68)
				_rig_snezhik.set_yaw_direct(-0.92)
			elif slide_idx == 2:
				_rig_hero.set_yaw_direct(0.88)
				_rig_trepuh_a.set_yaw_direct(-1.55)
				_rig_trepuh_b.set_yaw_direct(-2.25)
			elif slide_idx == 3:
				_rig_swamp.set_yaw_direct(0.45)
				_rig_larn.set_yaw_direct(-0.42)
				_rig_otsi.set_yaw_direct(-0.35)
				_rig_hero.set_yaw_direct(1.52)
			else:
				_rig_hero.set_yaw_direct(0.35)
				_rig_hero.trigger_spin(1.0, 1.0, 7.6)
				_rig_gnezdyuh.set_yaw_direct(0.65)
				_rig_snezhik.set_yaw_direct(-0.65)
		elif cutscene_id == CUTSCENE_CORONATION:
			if slide_idx == 0:
				_rig_hero.set_yaw_direct(1.38)
				_rig_gnezdyuh.set_yaw_direct(0.68)
				_rig_snezhik.set_yaw_direct(-0.68)
				_rig_strawberry.set_yaw_direct(0.74)
				_rig_mint.set_yaw_direct(-0.74)
			elif slide_idx == 1:
				_rig_hero.set_yaw_direct(0.28)
				_rig_snezhik.set_yaw_direct(-1.12)
				_rig_otsi.set_yaw_direct(0.36)
				_rig_larn.set_yaw_direct(-0.36)
			else:
				_rig_hero.set_yaw_direct(1.35)
				_rig_snezhik.set_yaw_direct(1.35)
				_rig_otsi.set_yaw_direct(0.38)
				_rig_larn.set_yaw_direct(-0.32)
		elif cutscene_id == CUTSCENE_OTSI_EPILOGUE:
			if slide_idx == 0:
				_rig_otsi.set_yaw_direct(0.48)
				_rig_larn.set_yaw_direct(-0.46)
				_rig_hero.set_yaw_direct(-1.52)
				_rig_snezhik.set_yaw_direct(-1.52)
			elif slide_idx == 1:
				_rig_otsi.set_yaw_direct(0.20)
				_rig_larn.set_yaw_direct(-0.48)
				_rig_hero.set_yaw_direct(1.36)
				_rig_snezhik.set_yaw_direct(-1.36)
			else:
				_rig_otsi.set_yaw_direct(0.14)
				_rig_larn.set_yaw_direct(-0.48)
				_rig_hero.set_yaw_direct(0.26)
				_rig_snezhik.set_yaw_direct(-0.26)

		step_animation(0.016)

	func _stage_size() -> Vector2:
		var s: Vector2 = size
		if s.x < 32.0 or s.y < 32.0:
			return Vector2(624.0, 316.0)
		return s

	func step_animation(delta: float) -> void:
		var dt: float = clampf(delta, 0.0, 0.08)
		t += dt
		slide_t += dt
		fade_alpha = maxf(0.0, fade_alpha - dt * 2.4)

		var st: Vector2 = _stage_size()
		var w: float = st.x
		var h: float = st.y

		if cutscene_id == CUTSCENE_ORIGIN:
			_step_origin(dt, w, h)
		elif cutscene_id == CUTSCENE_CORONATION:
			_step_coronation(dt, w, h)
		else:
			_step_epilogue(dt, w, h)

	func _step_origin(dt: float, w: float, h: float) -> void:
		if slide_idx == 0:
			# Cozy World of Popuhovo: Baby Royal Popushok gliding in 3D Side Profile + Front-3/4, Mint & Strawberry dancing
			var orb: float = slide_t * 0.92
			var hx: float = w * 0.50 + sin(orb) * (w * 0.25)
			var hy: float = h * 0.37 + sin(orb * 2.0) * 20.0
			var vx: float = cos(orb)
			_hero_pos = Vector2(hx, hy)
			var side_mag: float = lerpf(0.62, 1.54, clampf(absf(vx) * 1.25, 0.0, 1.0))
			_rig_hero.set_facing(1.0 if vx >= 0.0 else -1.0, side_mag)
			_rig_hero.step(dt, _hero_pos, "fly")

			_mint_pos = Vector2(w * 0.23 + sin(slide_t * 1.3) * 14.0, h * 0.72)
			_rig_mint.set_facing(1.0 if _hero_pos.x >= _mint_pos.x else -1.0, 0.62)
			_rig_mint.step(dt, _mint_pos, "hop")

			_straw_pos = Vector2(w * 0.77 + cos(slide_t * 1.2) * 14.0, h * 0.72)
			_rig_strawberry.set_facing(1.0 if _hero_pos.x >= _straw_pos.x else -1.0, 0.64)
			_crowd_spin_timer -= dt
			if _crowd_spin_timer <= 0.0:
				_crowd_spin_timer = 3.0
				if _crowd_spin_cursor % 2 == 0:
					_rig_strawberry.trigger_spin(1.0, -1.0, 9.6)
				else:
					_rig_mint.trigger_spin(1.0, 1.0, 9.6)
				_crowd_spin_cursor += 1
			_rig_strawberry.step(dt, _straw_pos, "sing")

		elif slide_idx == 1:
			# Gnezdyuh's Warm Glade: Gnezdyuh turning warmly in 3D showing his big bushy squirrel tail!
			_gnez_pos = Vector2(w * 0.34, h * 0.69)
			var gn_ang: float = 0.52 + 0.54 * (0.5 + 0.5 * sin(slide_t * 1.25))
			_rig_gnezdyuh.set_facing(1.0, gn_ang)
			_rig_gnezdyuh.step(dt, _gnez_pos, "sing")

			var approach: float = clampf(slide_t / 1.8, 0.0, 1.0)
			var ease_a: float = 1.0 - pow(1.0 - approach, 3.0)
			_hero_pos = Vector2(lerpf(w * 0.66, w * 0.56, ease_a), h * 0.72)
			var hero_look: float = -0.78 if fmod(slide_t, 4.2) < 2.8 else 0.72
			_rig_hero.set_facing(1.0 if hero_look >= 0.0 else -1.0, absf(hero_look))
			_rig_hero.step(dt, _hero_pos, "hop")

			_snezhik_pos = Vector2(lerpf(w * 0.86, w * 0.73, ease_a), h * 0.60 + sin(slide_t * 2.4) * 9.0)
			_rig_snezhik.set_facing(-1.0, 0.92 + sin(slide_t * 1.6) * 0.28)
			_rig_snezhik.step(dt, _snezhik_pos, "fly")

		elif slide_idx == 2:
			# Whispering Shadows & Muddy Trepuhs: scurrying playfully in 3D Side/Back while Baby Popushok shines golden spark
			_hero_pos = Vector2(w * 0.27 + sin(slide_t * 1.6) * 8.0, h * 0.60 + cos(slide_t * 2.4) * 7.0)
			_rig_hero.set_facing(1.0, 0.84 + sin(slide_t * 1.3) * 0.16)
			_rig_hero.step(dt, _hero_pos, "fly")

			var scurry_cyc: float = slide_t * 1.65
			var tx: float = w * 0.66 + sin(scurry_cyc) * (w * 0.14)
			var ty: float = h * 0.69 - absf(sin(scurry_cyc * 2.0)) * 18.0
			var tvx: float = cos(scurry_cyc)
			_trepuh_a_pos = Vector2(tx, ty)
			# Alternate crisp Side Profile (1.55) and playful Back-3/4 (2.32) scurrying!
			var trep_yaw_mag: float = 2.28 if sin(scurry_cyc * 0.5) < -0.25 else 1.54
			_rig_trepuh_a.set_facing(1.0 if tvx >= 0.0 else -1.0, trep_yaw_mag)
			_rig_trepuh_a.step(dt, _trepuh_a_pos, "run")

			_trepuh_b_pos = Vector2(w * 0.84 + cos(slide_t * 1.3) * 16.0, h * 0.73)
			var b_yaw: float = 2.38 if sin(slide_t * 1.1) > 0.0 else 1.48
			_rig_trepuh_b.set_facing(-1.0 if sin(slide_t * 1.3) >= 0.0 else 1.0, b_yaw)
			_rig_trepuh_b.step(dt, _trepuh_b_pos, "hop")

		elif slide_idx == 3:
			# Journey Beyond — Marshes & Dragon Castle: Swamp Master on left willow bank, Larn & Otsi on right stone terrace, Hero flying across aurora!
			_swamp_pos = Vector2(w * 0.19, h * 0.70)
			_rig_swamp.set_facing(1.0, 0.42 + sin(slide_t * 1.1) * 0.14)
			_rig_swamp.step(dt, _swamp_pos, "idle")

			_larn_pos = Vector2(w * 0.72, h * 0.66)
			_rig_larn.set_facing(-1.0, 0.40 + cos(slide_t * 0.9) * 0.12)
			_rig_larn.step(dt, _larn_pos, "idle")

			_otsi_pos = Vector2(w * 0.83, h * 0.67)
			_rig_otsi.set_facing(-1.0, 0.48 + sin(slide_t * 1.2) * 0.14)
			_rig_otsi.step(dt, _otsi_pos, "idle")

			var fly_p: float = fmod(slide_t * 0.16 + 0.12, 1.0)
			var px: float = lerpf(w * 0.16, w * 0.84, fly_p)
			var py: float = h * 0.30 - sin(fly_p * PI) * 22.0 + sin(slide_t * 3.1) * 5.0
			_hero_pos = Vector2(px, py)
			_rig_hero.set_facing(1.0, 1.54)
			_rig_hero.step(dt, _hero_pos, "fly")

		else:
			# Slide 4 — Dawn of a New Legend: Baby Popushok ascending in joyful 360-degree 3D flight spin!
			var rise: float = clampf(slide_t / 2.2, 0.0, 1.0)
			var rise_e: float = 1.0 - pow(1.0 - rise, 2.5)
			_hero_pos = Vector2(w * 0.50 + sin(slide_t * 1.4) * 14.0, lerpf(h * 0.56, h * 0.34, rise_e) + sin(slide_t * 2.8) * 6.0)
			_hero_spin_timer -= dt
			if _hero_spin_timer <= 0.0 and not _rig_hero.is_spinning():
				_hero_spin_timer = 2.6
				_rig_hero.trigger_spin(1.0, 1.0, 8.2)
			if not _rig_hero.is_spinning():
				_rig_hero.set_facing(1.0 if cos(slide_t * 1.4) >= 0.0 else -1.0, 0.45)
			_rig_hero.step(dt, _hero_pos, "fly")

			_gnez_pos = Vector2(w * 0.28, h * 0.71)
			_rig_gnezdyuh.set_facing(1.0, 0.68 + sin(slide_t * 1.5) * 0.18)
			_rig_gnezdyuh.step(dt, _gnez_pos, "sing")

			_snezhik_pos = Vector2(w * 0.72, h * 0.73)
			_rig_snezhik.set_facing(-1.0, 0.66 + cos(slide_t * 1.7) * 0.18)
			_crowd_spin_timer -= dt
			if _crowd_spin_timer <= 0.0:
				_crowd_spin_timer = 3.2
				_rig_snezhik.trigger_spin(1.0, -1.0, 9.8)
			_rig_snezhik.step(dt, _snezhik_pos, "hop")

	func _step_coronation(dt: float, w: float, h: float) -> void:
		if slide_idx == 0:
			# The Golden Gathering: Festive twilight square; friends cheering with 3D spins while Hero glides to dais!
			var glide_p: float = clampf(slide_t / 2.4, 0.0, 1.0)
			var gp_e: float = 1.0 - pow(1.0 - glide_p, 3.0)
			var hx: float = lerpf(w * 0.18, w * 0.50, gp_e) + sin(slide_t * 1.6) * (4.0 if glide_p >= 1.0 else 0.0)
			var hy: float = lerpf(h * 0.24, h * 0.49, gp_e) - sin(glide_p * PI) * 20.0 + sin(slide_t * 2.8) * 4.0
			_hero_pos = Vector2(hx, hy)
			if glide_p < 0.78:
				_rig_hero.set_facing(1.0, 1.48)
			else:
				_rig_hero.set_facing(1.0 if sin(slide_t * 1.1) >= 0.0 else -1.0, 0.42)
			_rig_hero.step(dt, _hero_pos, "fly")

			_straw_pos = Vector2(w * 0.16, h * 0.74)
			_gnez_pos = Vector2(w * 0.30, h * 0.71)
			_snezhik_pos = Vector2(w * 0.70, h * 0.74)
			_mint_pos = Vector2(w * 0.84, h * 0.74)

			_rig_strawberry.set_facing(1.0, 0.72)
			_rig_gnezdyuh.set_facing(1.0, 0.66)
			_rig_snezhik.set_facing(-1.0, 0.68)
			_rig_mint.set_facing(-1.0, 0.74)

			_crowd_spin_timer -= dt
			if _crowd_spin_timer <= 0.0:
				_crowd_spin_timer = 1.35
				var slot: int = _crowd_spin_cursor % 4
				if slot == 0:
					_rig_snezhik.trigger_spin(1.0, -1.0, 10.2)
				elif slot == 1:
					_rig_strawberry.trigger_spin(1.0, 1.0, 10.0)
				elif slot == 2:
					_rig_mint.trigger_spin(1.0, -1.0, 10.0)
				else:
					_rig_gnezdyuh.trigger_spin(1.0, 1.0, 8.6)
				_crowd_spin_cursor += 1

			_rig_strawberry.step(dt, _straw_pos, "hop")
			_rig_gnezdyuh.step(dt, _gnez_pos, "sing")
			_rig_snezhik.step(dt, _snezhik_pos, "hop")
			_rig_mint.step(dt, _mint_pos, "hop")

		elif slide_idx == 1:
			# The Crown of Gold: Radiant sky-beam! Hero rises in 360-deg spin and transforms mid-spin to player_gold!
			var lift_p: float = clampf(slide_t / 1.8, 0.0, 1.0)
			var lift_e: float = 1.0 - pow(1.0 - lift_p, 2.6)
			_hero_pos = Vector2(w * 0.50, lerpf(h * 0.54, h * 0.37, lift_e) + sin(slide_t * 3.0) * 5.0)

			if not _coronation_spin_started and slide_t >= 0.45:
				_coronation_spin_started = true
				_rig_hero.trigger_spin(2.0, 1.0, 9.8)
			if not _coronation_is_gold and slide_t >= 1.28:
				_coronation_is_gold = true
				_rig_hero.apply_species_palette("player_gold")
				_rig_hero.trigger_hop_squash(0.92, 1.08)
			# Periodic joyous celebratory shimmer spin after coronation!
			if _coronation_is_gold and slide_t > 3.2:
				_hero_spin_timer -= dt
				if _hero_spin_timer <= 0.0 and not _rig_hero.is_spinning():
					_hero_spin_timer = 3.4
					_rig_hero.trigger_spin(1.0, 1.0, 8.8)
			if not _rig_hero.is_spinning():
				_rig_hero.set_facing(1.0 if sin(slide_t * 1.2) >= 0.0 else -1.0, 0.34)
			_rig_hero.step(dt, _hero_pos, "fly")

			# Snezhinka spiraling joyfully beside the golden beam
			var sn_ang: float = slide_t * 1.5
			_snezhik_pos = Vector2(w * 0.68 + cos(sn_ang) * 20.0, h * 0.42 + sin(sn_ang * 1.3) * 14.0)
			_rig_snezhik.set_facing(-1.0 if sin(sn_ang) >= -0.3 else 1.0, 0.96)
			_rig_snezhik.step(dt, _snezhik_pos, "fly")

			_otsi_pos = Vector2(w * 0.22, h * 0.71)
			_rig_otsi.set_facing(1.0, 0.42 + sin(slide_t * 1.4) * 0.12)
			_rig_otsi.step(dt, _otsi_pos, "idle")

			_larn_pos = Vector2(w * 0.80, h * 0.71)
			_rig_larn.set_facing(-1.0, 0.42 + cos(slide_t * 1.2) * 0.12)
			_rig_larn.step(dt, _larn_pos, "idle")

		else:
			# Slide 2 — Aurora Crown Over Popuhovo: Royal Gold Popushok & Snezhinka soaring side-by-side over Dragon Castle balcony!
			var soar_a: float = slide_t * 0.86
			var center_x: float = w * 0.50 + sin(soar_a) * (w * 0.22)
			var vx: float = cos(soar_a)
			var f_dir: float = 1.0 if vx >= 0.0 else -1.0
			var bank_mag: float = lerpf(0.58, 1.50, clampf(absf(vx) * 1.2, 0.0, 1.0))

			_hero_pos = Vector2(center_x - f_dir * 26.0, h * 0.30 + sin(soar_a * 2.0) * 14.0)
			_snezhik_pos = Vector2(center_x + f_dir * 32.0, h * 0.35 + cos(soar_a * 2.0) * 12.0)

			_hero_spin_timer -= dt
			if _hero_spin_timer <= 0.0 and not _rig_hero.is_spinning():
				_hero_spin_timer = 3.8
				_rig_hero.trigger_spin(1.0, f_dir, 9.2)
				_rig_snezhik.trigger_spin(1.0, -f_dir, 9.2)

			if not _rig_hero.is_spinning():
				_rig_hero.set_facing(f_dir, bank_mag)
			if not _rig_snezhik.is_spinning():
				_rig_snezhik.set_facing(f_dir, bank_mag)
			_rig_hero.step(dt, _hero_pos, "fly")
			_rig_snezhik.step(dt, _snezhik_pos, "fly")

			_otsi_pos = Vector2(w * 0.34, h * 0.69)
			_rig_otsi.set_facing(1.0 if _hero_pos.x >= _otsi_pos.x else -1.0, 0.42)
			_rig_otsi.step(dt, _otsi_pos, "idle")

			_larn_pos = Vector2(w * 0.66, h * 0.69)
			_rig_larn.set_facing(1.0 if _hero_pos.x >= _larn_pos.x else -1.0, 0.40)
			_rig_larn.step(dt, _larn_pos, "idle")

	func _step_epilogue(dt: float, w: float, h: float) -> void:
		if slide_idx == 0:
			# Uninvited Royal Guests: Otsi & Larn chatting on terrace while Royal Gold Popushok & Snezhinka fly in from right!
			_otsi_pos = Vector2(w * 0.27, h * 0.68)
			_rig_otsi.set_facing(1.0, 0.48 + sin(slide_t * 1.4) * 0.14)
			_rig_otsi.step(dt, _otsi_pos, "idle")

			_larn_pos = Vector2(w * 0.44, h * 0.68)
			_rig_larn.set_facing(-1.0 if fmod(slide_t, 5.2) < 3.4 else 1.0, 0.44)
			_rig_larn.step(dt, _larn_pos, "idle")

			var arrive: float = clampf(slide_t / 2.4, 0.0, 1.0)
			var arr_e: float = 1.0 - pow(1.0 - arrive, 2.4)
			_hero_pos = Vector2(
				lerpf(w * 0.94, w * 0.68, arr_e) + sin(slide_t * 1.6) * 8.0,
				lerpf(h * 0.28, h * 0.40, arr_e) + sin(slide_t * 3.0) * 6.0
			)
			_snezhik_pos = Vector2(
				lerpf(w * 1.04, w * 0.80, arr_e) + cos(slide_t * 1.5) * 8.0,
				lerpf(h * 0.35, h * 0.45, arr_e) + cos(slide_t * 2.8) * 6.0
			)
			_rig_hero.set_facing(-1.0, 1.52)
			_rig_snezhik.set_facing(-1.0, 1.52)
			_rig_hero.step(dt, _hero_pos, "fly")
			_rig_snezhik.step(dt, _snezhik_pos, "fly")

		elif slide_idx == 1:
			# The Warmest Royal Throne: Swoop down in smooth 3D arcs and perch RIGHT on top of Otsi's head!
			_otsi_pos = Vector2(w * 0.41, h * 0.67)
			var otsi_h: float = 128.0
			var head_top_y: float = _otsi_pos.y - otsi_h * 0.352
			var perch_hero := Vector2(_otsi_pos.x - 14.0, head_top_y - 12.5)
			var perch_snezh := Vector2(_otsi_pos.x + 14.0, head_top_y - 11.5)

			var land_t: float = clampf(slide_t / 1.50, 0.0, 1.0)
			var land_e: float = 1.0 - pow(1.0 - land_t, 3.0)

			if land_t < 1.0:
				var arc_lift: float = sin(land_t * PI) * 44.0
				_hero_pos = Vector2(w * 0.16, h * 0.24).lerp(perch_hero, land_e) + Vector2(0.0, -arc_lift)
				_snezhik_pos = Vector2(w * 0.84, h * 0.24).lerp(perch_snezh, land_e) + Vector2(0.0, -arc_lift * 0.92)
				_rig_hero.set_facing(1.0, lerpf(1.48, 0.32, land_e))
				_rig_snezhik.set_facing(-1.0, lerpf(1.48, 0.32, land_e))
				_rig_hero.step(dt, _hero_pos, "fly")
				_rig_snezhik.step(dt, _snezhik_pos, "fly")
				_rig_otsi.set_facing(1.0, 0.22)
				_rig_otsi.step(dt, _otsi_pos, "idle")
			else:
				if not _epilogue_landed:
					_epilogue_landed = true
					_rig_hero.trigger_hop_squash(1.07, 0.93)
					_rig_snezhik.trigger_hop_squash(1.07, 0.93)
					_rig_otsi.trigger_hop_squash(1.04, 0.96)
				# Otsi freezes happily; both Popushki nestle cozily on his head with tiny breathing/flutter!
				_rig_otsi.set_facing(1.0, 0.14)
				_rig_otsi.step(dt, _otsi_pos, "idle")
				var cozy_y: float = -_rig_otsi.hop_px
				_hero_pos = perch_hero + Vector2(0.0, cozy_y)
				_snezhik_pos = perch_snezh + Vector2(0.0, cozy_y)
				_rig_hero.set_facing(1.0, 0.26 + sin(slide_t * 1.5) * 0.12)
				_rig_snezhik.set_facing(-1.0, 0.26 + cos(slide_t * 1.4) * 0.12)
				_rig_hero.step(dt, _hero_pos, "idle")
				_rig_snezhik.step(dt, _snezhik_pos, "idle")

			_larn_pos = Vector2(w * 0.72, h * 0.68)
			_rig_larn.set_facing(-1.0, 0.46 + sin(slide_t * 0.9) * 0.08)
			_rig_larn.step(dt, _larn_pos, "idle")

		else:
			# Slide 2 — Double Royal Coziness: Otsi proudly balancing both Royal Gold Popushok & Snezhinka nestled on his head!
			_otsi_pos = Vector2(w * 0.43, h * 0.68)
			var otsi_h: float = 144.0
			var head_top_y: float = _otsi_pos.y - otsi_h * 0.352
			_rig_otsi.set_facing(1.0, 0.12 + sin(slide_t * 0.9) * 0.08)
			_rig_otsi.step(dt, _otsi_pos, "idle")

			var sway_x: float = sin(slide_t * 1.1) * 1.6
			_hero_pos = Vector2(_otsi_pos.x - 16.0 + sway_x, head_top_y - 14.5 - _rig_otsi.hop_px)
			_snezhik_pos = Vector2(_otsi_pos.x + 16.0 + sway_x, head_top_y - 13.5 - _rig_otsi.hop_px)

			_rig_hero.set_facing(1.0 if sin(slide_t * 0.85) >= -0.35 else -1.0, 0.24 + absf(sin(slide_t * 1.2)) * 0.18)
			_rig_snezhik.set_facing(-1.0 if cos(slide_t * 0.85) >= -0.35 else 1.0, 0.24 + absf(cos(slide_t * 1.1)) * 0.18)
			_rig_hero.step(dt, _hero_pos, "idle")
			_rig_snezhik.step(dt, _snezhik_pos, "idle")

			_larn_pos = Vector2(w * 0.74, h * 0.68)
			_rig_larn.set_facing(-1.0, 0.48 + sin(slide_t * 0.8) * 0.08)
			_rig_larn.step(dt, _larn_pos, "idle")

	# --------------------------------------------------------------------------
	# SHARED STAGE BACKDROP & FX DRAWING HELPERS
	# --------------------------------------------------------------------------
	func _draw_cover_bg(tex: Texture2D, w: float, h: float, zoom: float = 1.0, pan: Vector2 = Vector2.ZERO, tint: Color = Color.WHITE) -> void:
		if tex == null:
			return
		var tw: float = float(tex.get_width())
		var th: float = float(tex.get_height())
		var cover: float = maxf(w / maxf(1.0, tw), h / maxf(1.0, th)) * zoom
		var dw: float = tw * cover
		var dh: float = th * cover
		var dx: float = clampf((w - dw) * 0.5 + pan.x, w - dw, 0.0)
		var dy: float = clampf((h - dh) * 0.5 + pan.y, h - dh, 0.0)
		draw_texture_rect(tex, Rect2(dx, dy, dw, dh), false, tint)

	func _draw_parallax_biome(
		layers: Array[Texture2D],
		w: float,
		h: float,
		pan: float,
		sky_tint: Color = Color.WHITE,
		env_tint: Color = Color.WHITE,
		draw_canopy: bool = true
	) -> void:
		var speeds: Array[float] = [0.04, 0.12, 0.26, 0.44, 0.70, 1.0, 1.24]
		var max_i: int = mini(layers.size(), 7 if draw_canopy else 6)
		for i: int in range(max_i):
			var layer_tex: Texture2D = layers[i]
			if layer_tex == null:
				continue
			var tint: Color = sky_tint if i <= 2 else env_tint
			CutsceneStageArt._draw_tiled_parallax_layer(self, layer_tex, w, h, -pan * speeds[i], tint)

	func _draw_sky_gradient(w: float, h: float, top_c: Color, mid_c: Color, bot_c: Color) -> void:
		var bands: int = 16
		var band_h: float = ceilf(h / float(bands)) + 1.0
		for i: int in range(bands):
			var f: float = float(i) / float(bands - 1)
			var c: Color = top_c.lerp(mid_c, f * 2.0) if f < 0.5 else mid_c.lerp(bot_c, (f - 0.5) * 2.0)
			draw_rect(Rect2(0.0, float(i) * (h / float(bands)), w, band_h), c)

	func _draw_sunbeams(w: float, h: float, origin: Vector2, count: int, col: Color) -> void:
		for i: int in range(count):
			var frac: float = (float(i) + 0.5) / float(maxi(1, count))
			var target_x: float = w * (0.06 + frac * 0.88) + sin(t * 0.55 + float(i) * 1.4) * 18.0
			var beam_w: float = 28.0 + float(i % 2) * 14.0
			var pulse: float = 0.65 + 0.35 * sin(t * 1.2 + float(i) * 1.7)
			var pts := PackedVector2Array([
				origin + Vector2(-8.0, 0.0),
				origin + Vector2(8.0, 0.0),
				Vector2(target_x + beam_w, h),
				Vector2(target_x - beam_w, h),
			])
			draw_colored_polygon(pts, Color(col.r, col.g, col.b, col.a * pulse))

	func _draw_lantern_garland(w: float, y_top: float, sag: float, bulb_count: int) -> void:
		var cord := PackedVector2Array()
		for seg: int in range(25):
			var u: float = float(seg) / 24.0
			var x: float = u * w
			var y: float = y_top + sin(u * PI) * sag
			cord.append(Vector2(x, y))
		draw_polyline(cord, Color(0.28, 0.16, 0.10, 0.85), 2.0)
		for b_i: int in range(bulb_count):
			var u: float = (float(b_i) + 0.5) / float(maxi(1, bulb_count))
			var bx: float = u * w
			var by: float = y_top + sin(u * PI) * sag + 5.0
			var p: float = 0.78 + 0.22 * sin(t * 2.8 + float(b_i) * 1.2)
			var warm_c: Color = Color(1.0, 0.82, 0.34) if (b_i % 2 == 0) else Color(1.0, 0.68, 0.44)
			draw_circle(Vector2(bx, by), 14.0 * p, Color(warm_c.r, warm_c.g, warm_c.b, 0.18 * p))
			draw_circle(Vector2(bx, by), 4.6, Color(warm_c.r, warm_c.g, warm_c.b, 0.92))
			draw_circle(Vector2(bx, by - 0.8), 2.1, Color(1.0, 0.98, 0.86, 0.95))

	func _draw_cherry_petals(w: float, h: float, count: int, alpha_mul: float = 1.0) -> void:
		for i: int in range(count):
			var px: float = fmod(float(i * 83) + t * (18.0 + float(i % 3) * 5.0) + sin(t * 1.4 + float(i)) * 16.0, w)
			var py: float = fmod(float(i * 47) + t * (16.0 + float(i % 3) * 4.5), h)
			var drift: float = sin(t * 2.5 + float(i) * 1.3) * 2.0
			draw_circle(Vector2(px, py), 2.7, Color(1.0, 0.76, 0.86, 0.78 * alpha_mul))
			draw_circle(Vector2(px + 2.0, py + drift * 0.45), 1.9, Color(1.0, 0.90, 0.94, 0.68 * alpha_mul))

	func _draw_fireflies(w: float, h: float, count: int, glow_c: Color, core_c: Color) -> void:
		for i: int in range(count):
			var fx: float = fmod(float(i * 73) + t * (8.0 + float(i % 3) * 3.0) + sin(t * 1.0 + float(i)) * 18.0, w)
			var fy: float = h * 0.16 + fmod(float(i * 43), h * 0.68) + cos(t * 1.2 + float(i) * 1.1) * 9.0
			var p: float = 0.32 + 0.68 * absf(sin(t * 2.3 + float(i) * 1.4))
			draw_circle(Vector2(fx, fy), 5.2, Color(glow_c.r, glow_c.g, glow_c.b, 0.22 * p))
			draw_rect(Rect2(roundf(fx) - 1.0, roundf(fy) - 1.0, 2.4, 2.4), Color(core_c.r, core_c.g, core_c.b, 0.92 * p))

	func _draw_snowflakes(w: float, h: float, count: int, alpha_mul: float = 1.0) -> void:
		for i: int in range(count):
			var sx: float = fmod(float(i * 61) + t * (10.0 + float(i % 2) * 4.0) + sin(t * 1.1 + float(i)) * 12.0, w)
			var sy: float = fmod(float(i * 39) + t * (15.0 + float(i % 3) * 5.0), h)
			var p: float = (0.45 + 0.55 * absf(sin(t * 2.1 + float(i) * 1.3))) * alpha_mul
			draw_circle(Vector2(sx, sy), 3.4, Color(0.76, 0.92, 1.0, 0.15 * p))
			CutsceneStageArt._draw_snowflake_at(self, Vector2(sx, sy), 2.8, Color(0.95, 0.99, 1.0, 0.85 * p))

	func _draw_rising_hearts(origin: Vector2, spread_x: float, count: int, speed: float = 0.42) -> void:
		for i: int in range(count):
			var p: float = fmod(t * speed + float(i) / float(maxi(1, count)), 1.0)
			var hx: float = origin.x + sin(t * 1.9 + float(i) * 2.1) * spread_x
			var hy: float = origin.y - p * 68.0
			var alpha: float = sin(p * PI) * 0.92
			var col: Color = Color(1.0, 0.46, 0.62, alpha) if (i % 2 == 0) else Color(1.0, 0.80, 0.44, alpha)
			CutsceneStageArt._draw_pixel_heart_at(self, Vector2(hx, hy), 4.2 + sin(p * PI) * 1.6, col)

	func _draw_storybook_vignette(w: float, h: float) -> void:
		draw_rect(Rect2(0.0, 0.0, w, 12.0), Color(0.05, 0.03, 0.03, 0.34))
		draw_rect(Rect2(0.0, h - 14.0, w, 14.0), Color(0.05, 0.03, 0.03, 0.38))
		draw_rect(Rect2(0.0, 0.0, 10.0, h), Color(0.05, 0.03, 0.03, 0.26))
		draw_rect(Rect2(w - 10.0, 0.0, 10.0, h), Color(0.05, 0.03, 0.03, 0.26))

	# --------------------------------------------------------------------------
	# MAIN DRAW DISPATCH
	# --------------------------------------------------------------------------
	func _draw() -> void:
		var s: Vector2 = size
		if s.x <= 4.0 or s.y <= 4.0 or _slides.is_empty():
			return
		var w: float = s.x
		var h: float = s.y
		draw_rect(Rect2(0.0, 0.0, w, h), Color(0.07, 0.06, 0.09, 1.0))

		if cutscene_id == CUTSCENE_ORIGIN:
			_draw_origin_static_plate(w, h)
		elif cutscene_id == CUTSCENE_CORONATION:
			if slide_idx == 0:
				_draw_coronation_s0_gathering(w, h)
			elif slide_idx == 1:
				_draw_coronation_s1_crown(w, h)
			else:
				_draw_coronation_s2_aurora(w, h)
		else:
			if slide_idx == 0:
				_draw_epilogue_s0_guests(w, h)
			elif slide_idx == 1:
				_draw_epilogue_s1_throne(w, h)
			else:
				_draw_epilogue_s2_coziness(w, h)

		_draw_storybook_vignette(w, h)

		if fade_alpha > 0.01 and cutscene_id != CUTSCENE_ORIGIN:
			draw_rect(Rect2(0.0, 0.0, w, h), Color(0.10, 0.07, 0.05, fade_alpha * 0.65))

	func _draw_origin_static_plate(w: float, h: float) -> void:
		# Crisp static watercolor storybook plate (exact 16:9, zero Ken Burns distortion or sprite puppets)
		var cur_tex: Texture2D = _origin_static_textures[slide_idx] if (slide_idx >= 0 and slide_idx < _origin_static_textures.size()) else null
		if cur_tex != null:
			_draw_cover_bg(cur_tex, w, h, 1.0, Vector2.ZERO, Color.WHITE)
		# Smooth gentle book-page cross-fade when turning between intro slides
		if fade_alpha > 0.01 and prev_slide_idx >= 0 and prev_slide_idx < _origin_static_textures.size() and prev_slide_idx != slide_idx:
			var prev_tex: Texture2D = _origin_static_textures[prev_slide_idx]
			if prev_tex != null:
				_draw_cover_bg(prev_tex, w, h, 1.0, Vector2.ZERO, Color(1.0, 1.0, 1.0, fade_alpha))
		# Subtle golden storybook plate hairline border inside the wooden frame
		draw_rect(Rect2(2.0, 2.0, w - 4.0, h - 4.0), Color(0.96, 0.86, 0.62, 0.28), false, 1.5)

	# ==========================================================================
	# CUTSCENE 1: POPUHOVO ORIGIN (5 LIVING 16-BIT CHAPTERS)
	# ==========================================================================
	func _draw_origin_s0_meadow(w: float, h: float) -> void:
		var pan: float = t * 14.0
		_draw_parallax_biome(_px_meadow, w, h, pan, Color(1.0, 0.98, 0.90), Color(1.0, 0.98, 0.93), false)
		_draw_sunbeams(w, h, Vector2(w * 0.78, -12.0), 4, Color(1.0, 0.93, 0.62, 0.13))

		# Cozy Popuhovo meadow landmark & berry shrubs
		CutsceneStageArt._draw_spr_pixel(self, _tex_nest_tower, Vector2(w * 0.12, h * 0.63), Vector2(1.45, 1.45))
		CutsceneStageArt._draw_spr_pixel(self, _tex_blossom_shrub, Vector2(w * 0.87, h * 0.73), Vector2(1.35, 1.35))
		CutsceneStageArt._draw_spr_pixel(self, _tex_mint_bush, Vector2(w * 0.17, h * 0.79), Vector2(1.25, 1.25))
		CutsceneStageArt._draw_spr_pixel(self, _tex_strawberry_bush, Vector2(w * 0.83, h * 0.79), Vector2(1.25, 1.25))

		# Grounded dancing Mint & Strawberry Popushki
		CutsceneStageArt._draw_popushok_bundle(self, _p_mint, _mint_pos, Vector2(58.0, 50.0), _rig_mint, "hop")
		CutsceneStageArt._draw_popushok_bundle(self, _p_strawberry, _straw_pos, Vector2(58.0, 50.0), _rig_strawberry, "sing")

		# Baby Royal Popushok gliding joyfully in 3D Side Profile + Front-3/4 with golden trail
		for tr_i: int in range(5):
			var tr_t: float = maxf(0.0, slide_t - float(tr_i + 1) * 0.13) * 0.92
			var tr_p := Vector2(w * 0.50 + sin(tr_t) * (w * 0.25), h * 0.37 + sin(tr_t * 2.0) * 20.0)
			var ta: float = (1.0 - float(tr_i) / 5.5) * 0.68
			CutsceneStageArt._draw_star_glint_at(self, tr_p, 4.2 - float(tr_i) * 0.5, Color(1.0, 0.94, 0.60, ta))
		var hero_alt: float = maxf(0.0, h * 0.78 - _hero_pos.y - 26.0)
		CutsceneStageArt._draw_popushok_bundle(
			self,
			_p_baby,
			_hero_pos,
			Vector2(62.0, 58.0),
			_rig_hero,
			"fly",
			{"altitude_px": hero_alt, "shadow_y_offset": 24.0}
		)

		if _px_meadow.size() >= 7:
			CutsceneStageArt._draw_tiled_parallax_layer(self, _px_meadow[6], w, h, -pan * 1.24, Color(1.0, 0.98, 0.92, 0.92))
		_draw_cherry_petals(w, h, 14, 0.92)
		_draw_fireflies(w, h, 10, Color(1.0, 0.90, 0.45), Color(1.0, 0.98, 0.80))

	func _draw_origin_s1_glade(w: float, h: float) -> void:
		var pan: float = t * 6.0
		_draw_parallax_biome(_px_meadow, w, h, pan, Color(1.0, 0.88, 0.72), Color(1.0, 0.92, 0.80), false)
		_draw_sunbeams(w, h, Vector2(w * 0.48, -16.0), 4, Color(1.0, 0.86, 0.48, 0.12))

		# Cozy oak nest glade props & warm glowing woodland lanterns
		CutsceneStageArt._draw_spr_pixel(self, _tex_nest_tower, Vector2(w * 0.16, h * 0.62), Vector2(1.55, 1.55))
		CutsceneStageArt._draw_spr_pixel(self, _tex_blossom_shrub, Vector2(w * 0.88, h * 0.72), Vector2(1.4, 1.4))
		CutsceneStageArt._draw_spr_pixel(self, _tex_altar, Vector2(w * 0.48, h * 0.76), Vector2(1.22, 1.22))
		CutsceneStageArt._draw_spr_pixel(self, _tex_campfire, Vector2(w * 0.46, h * 0.81), Vector2(1.3, 1.3))
		CutsceneStageArt._draw_spr_pixel(self, _tex_lantern, Vector2(w * 0.24, h * 0.69), Vector2(1.5, 1.5))
		CutsceneStageArt._draw_spr_pixel(self, _tex_lantern, Vector2(w * 0.80, h * 0.69), Vector2(1.5, 1.5), true)

		# Pulsing warm lantern & hearth halos
		var lp: float = 0.82 + 0.18 * sin(t * 2.9)
		draw_circle(Vector2(w * 0.46, h * 0.79), 34.0 * lp, Color(1.0, 0.72, 0.28, 0.18 * lp))
		for lx_frac: float in [0.215, 0.825]:
			var lpos := Vector2(w * lx_frac, h * 0.64)
			draw_circle(lpos, 38.0 * lp, Color(1.0, 0.80, 0.34, 0.15 * lp))
			draw_circle(lpos, 18.0 * lp, Color(1.0, 0.92, 0.58, 0.24 * lp))

		# Warm golden aura around welcoming Gnezdyuh (showing off his bushy squirrel tail in 3D!)
		draw_circle(_gnez_pos + Vector2(0.0, -4.0), 54.0, Color(1.0, 0.86, 0.44, 0.14 + 0.04 * sin(t * 2.2)))
		CutsceneStageArt._draw_popushok_bundle(
			self,
			_p_gnezdyuh,
			_gnez_pos,
			Vector2(86.0, 70.0),
			_rig_gnezdyuh,
			"sing",
			{"is_talking": true}
		)
		CutsceneStageArt._draw_popushok_bundle(
			self,
			_p_baby,
			_hero_pos,
			Vector2(58.0, 54.0),
			_rig_hero,
			"hop"
		)
		var sn_alt: float = maxf(0.0, h * 0.78 - _snezhik_pos.y - 24.0)
		CutsceneStageArt._draw_popushok_bundle(
			self,
			_p_snezhik,
			_snezhik_pos,
			Vector2(56.0, 52.0),
			_rig_snezhik,
			"fly",
			{"altitude_px": sn_alt, "shadow_y_offset": 24.0}
		)

		_draw_rising_hearts(Vector2(w * 0.48, h * 0.54), 56.0, 6, 0.36)
		if _px_meadow.size() >= 7:
			CutsceneStageArt._draw_tiled_parallax_layer(self, _px_meadow[6], w, h, -pan * 1.24, Color(0.98, 0.92, 0.82, 0.90))
		_draw_lantern_garland(w, 6.0, 26.0, 8)
		_draw_fireflies(w, h, 14, Color(1.0, 0.86, 0.40), Color(1.0, 0.98, 0.82))

	func _draw_origin_s2_bramble(w: float, h: float) -> void:
		var pan: float = t * 10.0
		_draw_parallax_biome(_px_bramble, w, h, pan, Color(0.86, 0.80, 0.96), Color(0.86, 0.84, 0.94), false)

		# Twilight misty bramble props
		CutsceneStageArt._draw_spr_pixel(self, _tex_bramble_shrine, Vector2(w * 0.78, h * 0.67), Vector2(1.4, 1.4))
		CutsceneStageArt._draw_spr_pixel(self, _tex_mush, Vector2(w * 0.56, h * 0.78), Vector2(1.35, 1.35))
		CutsceneStageArt._draw_spr_pixel(self, _tex_reeds, Vector2(w * 0.14, h * 0.77), Vector2(1.35, 1.35))

		# Drifting purple twilight mist bands on the shadow side
		for m_i: int in range(3):
			var my: float = h * (0.58 + float(m_i) * 0.10) + sin(t * 0.9 + float(m_i) * 1.4) * 5.0
			draw_rect(Rect2(w * 0.36, my, w * 0.64, 14.0), Color(0.28, 0.18, 0.42, 0.18))

		# Baby Popushok's brave golden fluff spark & warm protective light rings pushing back shadows!
		var spark_p: float = 0.82 + 0.18 * sin(t * 4.2)
		var spark_pos: Vector2 = _hero_pos + Vector2(36.0, -4.0)
		draw_circle(_hero_pos, 66.0 * spark_p, Color(1.0, 0.86, 0.38, 0.12 * spark_p))
		draw_circle(spark_pos, 42.0 * spark_p, Color(1.0, 0.90, 0.48, 0.22 * spark_p))
		draw_arc(spark_pos, 24.0 + fmod(t * 28.0, 38.0), 0.0, TAU, 28, Color(1.0, 0.92, 0.54, 0.34 * (1.0 - fmod(t * 0.74, 1.0))), 2.0)
		CutsceneStageArt._draw_star_glint_at(self, spark_pos, 10.5 * spark_p, Color(1.0, 0.98, 0.82, 0.96))

		# Brave Baby Royal Popushok hovering left-center
		var hero_alt: float = maxf(0.0, h * 0.78 - _hero_pos.y - 24.0)
		CutsceneStageArt._draw_popushok_bundle(
			self,
			_p_baby,
			_hero_pos,
			Vector2(62.0, 58.0),
			_rig_hero,
			"fly",
			{"altitude_px": hero_alt, "shadow_y_offset": 24.0}
		)

		# Playful Muddy Trepuhs scurrying in 3D Side Profile & Back-3/4 with shaggy fluttering wings!
		Popushok3DAnimator.draw_popushok_3d(
			self,
			_tex_trepuh_muddy,
			_trepuh_b_pos,
			Vector2(54.0, 50.0),
			_rig_trepuh_b,
			"hop",
			{"draw_wings": true, "draw_paws": true, "draw_shadow": true, "slices": 10}
		)
		var ta_alt: float = maxf(0.0, h * 0.77 - _trepuh_a_pos.y - 26.0)
		Popushok3DAnimator.draw_popushok_3d(
			self,
			_tex_trepuh_muddy,
			_trepuh_a_pos,
			Vector2(68.0, 64.0),
			_rig_trepuh_a,
			"run",
			{"draw_wings": true, "draw_paws": true, "draw_shadow": true, "altitude_px": ta_alt, "slices": 10}
		)

		if _px_bramble.size() >= 7:
			CutsceneStageArt._draw_tiled_parallax_layer(self, _px_bramble[6], w, h, -pan * 1.24, Color(0.84, 0.78, 0.94, 0.92))
		_draw_fireflies(w, h, 14, Color(0.68, 0.56, 1.0), Color(0.92, 0.88, 1.0))

	func _draw_origin_s3_horizon(w: float, h: float) -> void:
		# Dusk aurora skyline: full painted 16-bit panorama with willow marsh left, moonlit lake center, stone castle terrace right
		if _tex_horizon_bg != null:
			_draw_cover_bg(_tex_horizon_bg, w, h, 1.04, Vector2(-sin(t * 0.25) * 8.0, 0.0))
		else:
			_draw_sky_gradient(w, h, Color(0.06, 0.08, 0.22), Color(0.14, 0.18, 0.36), Color(0.24, 0.22, 0.34))
			if _tex_snow_sky != null:
				_draw_cover_bg(_tex_snow_sky, w, h, 1.04, Vector2(-sin(t * 0.25) * 10.0, 0.0), Color(1.0, 1.0, 1.0, 0.65))

		# Delicate shimmering aurora & lake reflections via crisp 16-bit sparkle textures
		var orb_tex: Texture2D = SparkleFx.TEX_ORB
		var steam_tex: Texture2D = SparkleFx.TEX_STEAM
		for gi: int in range(6):
			var gx: float = w * (0.41 + float(gi) * 0.036) + sin(t * 1.2 + float(gi) * 1.3) * 6.0
			var gy: float = h * (0.66 + float(gi % 3) * 0.095)
			var tw: float = 0.25 + 0.75 * pow(0.5 + 0.5 * sin(t * 2.3 + float(gi) * 1.5), 2.0)
			SparkleFx.draw_star_glint(self, Vector2(gx, gy), 5.5 + tw * 4.5, Color(0.68, 0.98, 0.90, 0.56 * tw), gi % 2 == 0)

		# Swamp Master brewing glowing emerald tea on the left mossy willow bank
		var sm_frame: int = int(floor(t * 2.2)) % 4
		var brew_pos: Vector2 = _swamp_pos + Vector2(38.0, 26.0)
		var brew_p: float = 0.82 + 0.18 * sin(t * 3.4)
		if orb_tex != null:
			var glow_r: float = 30.0 * brew_p
			draw_texture_rect(orb_tex, Rect2(brew_pos - Vector2(glow_r, glow_r), Vector2(glow_r * 2.0, glow_r * 2.0)), false, Color(0.34, 0.98, 0.78, 0.32 * brew_p))
		if _tex_tea_set != null:
			CutsceneStageArt._draw_spr_pixel(self, _tex_tea_set, brew_pos, Vector2(1.15, 1.15), false, Color(0.92, 1.0, 0.96, 1.0))
		for st_i: int in range(4):
			var sp: float = fmod(t * 0.48 + float(st_i) * 0.25, 1.0)
			var sx: float = brew_pos.x + sin(t * 2.4 + float(st_i) * 1.7) * 7.0
			var sy: float = brew_pos.y - 10.0 - sp * 34.0
			var st_alpha: float = sin(sp * PI) * 0.62
			if steam_tex != null:
				var sr: float = 6.5 + sp * 7.5
				draw_texture_rect(steam_tex, Rect2(sx - sr, sy - sr, sr * 2.0, sr * 2.0), false, Color(0.62, 1.0, 0.88, st_alpha))
			else:
				draw_circle(Vector2(sx, sy), 3.0 - sp * 1.2, Color(0.62, 1.0, 0.88, st_alpha))

		Popushok3DAnimator.draw_sheet_actor_3d(
			self,
			_tex_swamp_sheet,
			sm_frame,
			0,
			4,
			1,
			_swamp_pos,
			Vector2(66.0, 88.0),
			_rig_swamp,
			{"default_faces_right": true, "draw_shadow": true, "slices": 6}
		)

		# Dragon Larn & Otsi standing on the ancient mossy stone terrace beneath the northern lights
		var larn_col: int = int(floor(t * 1.8)) % 4
		var otsi_col: int = 1 if fmod(t, 3.0) < 1.5 else 2
		if orb_tex != null:
			var lg_r: float = 34.0 + 4.0 * sin(t * 2.4)
			var og_r: float = 30.0 + 4.0 * cos(t * 3.1)
			draw_texture_rect(orb_tex, Rect2(_larn_pos + Vector2(-8.0, -8.0) - Vector2(lg_r, lg_r), Vector2(lg_r * 2.0, lg_r * 2.0)), false, Color(0.46, 0.88, 1.0, 0.22))
			draw_texture_rect(orb_tex, Rect2(_otsi_pos + Vector2(-6.0, -6.0) - Vector2(og_r, og_r), Vector2(og_r * 2.0, og_r * 2.0)), false, Color(1.0, 0.66, 0.34, 0.20))
		Popushok3DAnimator.draw_sheet_actor_3d(
			self,
			_tex_larn_sheet,
			larn_col,
			2,
			4,
			4,
			_larn_pos,
			Vector2(72.0, 96.0),
			_rig_larn,
			{"default_faces_right": true, "draw_shadow": true, "slices": 6, "modulate": Color(0.84, 0.90, 1.0, 1.0)}
		)
		Popushok3DAnimator.draw_sheet_actor_3d(
			self,
			_tex_otsi_sheet,
			otsi_col,
			3,
			4,
			4,
			_otsi_pos,
			Vector2(72.0, 96.0),
			_rig_otsi,
			{"default_faces_right": true, "draw_shadow": true, "slices": 6, "modulate": Color(0.88, 0.90, 1.0, 1.0)}
		)

		# Royal Popushok flying gracefully across the aurora horizon with stardust trail!
		for tr_i: int in range(6):
			var dx_tr: float = float(tr_i + 1) * 16.0
			var tp := Vector2(_hero_pos.x - dx_tr, _hero_pos.y + sin(t * 4.0 + float(tr_i)) * 4.0)
			if tp.x > 8.0:
				CutsceneStageArt._draw_star_glint_at(self, tp, 4.0 - float(tr_i) * 0.45, Color(1.0, 0.92, 0.56, 0.80 - float(tr_i) * 0.12))
		CutsceneStageArt._draw_popushok_bundle(
			self,
			_p_baby,
			_hero_pos,
			Vector2(58.0, 54.0),
			_rig_hero,
			"fly",
			{"draw_shadow": false}
		)

		_draw_fireflies(w, h, 14, Color(0.46, 0.98, 0.82), Color(0.90, 1.0, 0.94))

	func _draw_origin_s4_dawn(w: float, h: float) -> void:
		# Golden sunrise over Popuhovo!
		_draw_sky_gradient(w, h, Color(0.32, 0.24, 0.48), Color(0.92, 0.56, 0.42), Color(1.0, 0.86, 0.50))
		var sun_c := Vector2(w * 0.50, h * 0.44)
		var sp: float = 0.92 + 0.08 * sin(t * 2.2)
		draw_circle(sun_c, 96.0 * sp, Color(1.0, 0.84, 0.42, 0.16))
		draw_circle(sun_c, 58.0 * sp, Color(1.0, 0.92, 0.62, 0.28))
		draw_circle(sun_c, 32.0 * sp, Color(1.0, 0.98, 0.84, 0.62))
		_draw_sunbeams(w, h, sun_c, 6, Color(1.0, 0.92, 0.56, 0.12))

		var pan: float = t * 8.0
		for i: int in range(1, mini(_px_meadow.size(), 6)):
			var layer_tex: Texture2D = _px_meadow[i]
			if layer_tex != null:
				CutsceneStageArt._draw_tiled_parallax_layer(self, layer_tex, w, h, -pan * (0.12 * float(i)), Color(1.0, 0.92, 0.78))

		CutsceneStageArt._draw_spr_pixel(self, _tex_altar, Vector2(w * 0.50, h * 0.76), Vector2(1.28, 1.28))
		CutsceneStageArt._draw_spr_pixel(self, _tex_blossom_shrub, Vector2(w * 0.12, h * 0.75), Vector2(1.3, 1.3))
		CutsceneStageArt._draw_spr_pixel(self, _tex_blossom_shrub, Vector2(w * 0.88, h * 0.75), Vector2(1.3, 1.3), true)

		# Gnezdyuh & Snezhinka cheering warmly below!
		CutsceneStageArt._draw_popushok_bundle(
			self,
			_p_gnezdyuh,
			_gnez_pos,
			Vector2(82.0, 68.0),
			_rig_gnezdyuh,
			"sing",
			{"is_talking": true}
		)
		CutsceneStageArt._draw_popushok_bundle(
			self,
			_p_snezhik,
			_snezhik_pos,
			Vector2(58.0, 54.0),
			_rig_snezhik,
			"hop"
		)

		# Ascending Baby Royal Popushok in joyful 360-degree 3D flight spin!
		draw_circle(_hero_pos, 46.0, Color(1.0, 0.94, 0.60, 0.22 + 0.06 * sin(t * 3.8)))
		for st_i: int in range(6):
			var ang: float = t * 2.2 + float(st_i) * (TAU / 6.0)
			var gp: Vector2 = _hero_pos + Vector2(cos(ang) * 44.0, sin(ang) * 28.0)
			CutsceneStageArt._draw_star_glint_at(self, gp, 4.4, Color(1.0, 0.97, 0.78, 0.88))

		var hero_alt: float = maxf(0.0, h * 0.78 - _hero_pos.y - 26.0)
		CutsceneStageArt._draw_popushok_bundle(
			self,
			_p_baby,
			_hero_pos,
			Vector2(66.0, 62.0),
			_rig_hero,
			"fly",
			{"altitude_px": hero_alt, "shadow_y_offset": 26.0}
		)

		_draw_cherry_petals(w, h, 14, 0.95)
		_draw_fireflies(w, h, 14, Color(1.0, 0.90, 0.42), Color(1.0, 0.99, 0.84))

	# ==========================================================================
	# CUTSCENE 3: ROYAL CORONATION (3 GRAND ANIMATED FINALE SCENES)
	# ==========================================================================
	func _draw_coronation_s0_gathering(w: float, h: float) -> void:
		# Festive twilight square with glowing golden Barrier Dome, lantern garlands & ceremonial dais!
		_draw_sky_gradient(w, h, Color(0.11, 0.12, 0.30), Color(0.26, 0.22, 0.44), Color(0.56, 0.38, 0.44))
		CutsceneStageArt._draw_aurora_ribbons_at(self, w, h, t, 0.08, 0.75)

		var pan: float = t * 5.0
		for i: int in range(3, mini(_px_meadow.size(), 6)):
			var layer_tex: Texture2D = _px_meadow[i]
			if layer_tex != null:
				CutsceneStageArt._draw_tiled_parallax_layer(self, layer_tex, w, h, -pan * (0.25 * float(i - 2)), Color(0.84, 0.80, 0.94))

		# Radiant Golden Barrier Dome arching over festive Popuhovo square
		CutsceneStageArt._draw_warm_dome_at(
			self,
			Vector2(w * 0.50, h * 0.82),
			w * 0.44,
			t,
			Color(1.0, 0.86, 0.38, 1.0),
			Color(1.0, 0.95, 0.70, 1.0),
			0.95
		)

		# Ceremonial lanterns & golden dais
		CutsceneStageArt._draw_spr_pixel(self, _tex_lantern, Vector2(w * 0.08, h * 0.67), Vector2(1.45, 1.45))
		CutsceneStageArt._draw_spr_pixel(self, _tex_lantern, Vector2(w * 0.92, h * 0.67), Vector2(1.45, 1.45), true)
		var dais_c := Vector2(w * 0.50, h * 0.76)
		draw_circle(dais_c + Vector2(0.0, -14.0), 56.0, Color(1.0, 0.86, 0.38, 0.18 + 0.06 * sin(t * 3.0)))
		CutsceneStageArt._draw_spr_pixel(self, _tex_altar, dais_c, Vector2(1.45, 1.45))

		# Cheering friends with alternating 3D spins!
		CutsceneStageArt._draw_popushok_bundle(self, _p_strawberry, _straw_pos, Vector2(54.0, 48.0), _rig_strawberry, "hop")
		CutsceneStageArt._draw_popushok_bundle(self, _p_gnezdyuh, _gnez_pos, Vector2(80.0, 66.0), _rig_gnezdyuh, "sing", {"is_talking": true})
		CutsceneStageArt._draw_popushok_bundle(self, _p_snezhik, _snezhik_pos, Vector2(56.0, 52.0), _rig_snezhik, "hop")
		CutsceneStageArt._draw_popushok_bundle(self, _p_mint, _mint_pos, Vector2(54.0, 48.0), _rig_mint, "hop")

		# Royal Popushok gliding majestically onto the golden dais
		var hero_alt: float = maxf(0.0, h * 0.74 - _hero_pos.y - 24.0)
		draw_circle(_hero_pos, 34.0, Color(1.0, 0.90, 0.48, 0.20))
		CutsceneStageArt._draw_popushok_bundle(
			self,
			_p_baby,
			_hero_pos,
			Vector2(62.0, 58.0),
			_rig_hero,
			"fly",
			{"altitude_px": hero_alt, "shadow_y_offset": 24.0}
		)

		_draw_lantern_garland(w, 8.0, 30.0, 9)
		_draw_cherry_petals(w, h, 10, 0.85)
		_draw_fireflies(w, h, 16, Color(1.0, 0.88, 0.38), Color(1.0, 0.98, 0.80))

	func _draw_coronation_s1_crown(w: float, h: float) -> void:
		# Radiant northern aurora & castle terrace + descending golden sky-beam + 360-deg Baby -> Gold Crown transformation!
		_draw_cover_bg(_tex_castle_terrace, w, h, 1.04, Vector2(0.0, 8.0), Color(0.92, 0.94, 1.0))
		CutsceneStageArt._draw_aurora_ribbons_at(self, w, h, t, 0.06, 1.35)

		# Descending radiant golden sky-beam
		var beam_in: float = clampf(slide_t / 0.55, 0.25, 1.0)
		var beam_pulse: float = 0.88 + 0.12 * sin(t * 4.6)
		var cx: float = w * 0.50
		var outer_beam := PackedVector2Array([
			Vector2(cx - 48.0 * beam_in, 0.0),
			Vector2(cx + 48.0 * beam_in, 0.0),
			Vector2(cx + 96.0 * beam_in, h * 0.86),
			Vector2(cx - 96.0 * beam_in, h * 0.86),
		])
		var inner_beam := PackedVector2Array([
			Vector2(cx - 22.0 * beam_in, 0.0),
			Vector2(cx + 22.0 * beam_in, 0.0),
			Vector2(cx + 46.0 * beam_in, h * 0.86),
			Vector2(cx - 46.0 * beam_in, h * 0.86),
		])
		draw_colored_polygon(outer_beam, Color(1.0, 0.86, 0.34, 0.22 * beam_pulse))
		draw_colored_polygon(inner_beam, Color(1.0, 0.96, 0.72, 0.30 * beam_pulse))

		# Otsi & Larn cheering warmly from the terrace flanks
		Popushok3DAnimator.draw_sheet_actor_3d(
			self,
			_tex_otsi_sheet,
			2,
			3,
			4,
			4,
			_otsi_pos,
			Vector2(74.0, 98.0),
			_rig_otsi,
			{"default_faces_right": true, "draw_shadow": true, "slices": 6}
		)
		var larn_col: int = 2 if fmod(t, 2.6) < 1.3 else 3
		Popushok3DAnimator.draw_sheet_actor_3d(
			self,
			_tex_larn_sheet,
			larn_col,
			2,
			4,
			4,
			_larn_pos,
			Vector2(74.0, 98.0),
			_rig_larn,
			{"default_faces_right": true, "draw_shadow": true, "slices": 6}
		)

		# Bursting golden starburst ring at transformation moment (peaks right around slide_t = 1.28..2.3s)
		var burst_age: float = slide_t - 1.18
		if burst_age >= 0.0:
			var ring_p: float = clampf(burst_age / 1.1, 0.0, 1.0)
			if ring_p < 1.0:
				var ring_r: float = lerpf(16.0, 124.0, ring_p)
				draw_arc(_hero_pos, ring_r, 0.0, TAU, 36, Color(1.0, 0.94, 0.56, (1.0 - ring_p) * 0.85), 3.4)
				draw_circle(_hero_pos, lerpf(54.0, 10.0, ring_p), Color(1.0, 0.98, 0.80, (1.0 - ring_p) * 0.55))
			# Continuous orbiting golden coronation stars once crowned!
			for st_i: int in range(10):
				var ang: float = t * 2.1 + float(st_i) * (TAU / 10.0)
				var rad: float = 42.0 + float(st_i % 2) * 18.0 + sin(t * 3.0 + float(st_i)) * 5.0
				var sp: Vector2 = _hero_pos + Vector2(cos(ang) * rad, sin(ang) * (rad * 0.68))
				CutsceneStageArt._draw_star_glint_at(self, sp, 4.5 + float(st_i % 2) * 2.2, Color(1.0, 0.94, 0.56, 0.92))

		# Hero mid-spin transformation from player_baby (silver crown) -> player_gold (golden crown!)
		var hero_bundle: Dictionary = _p_gold if _coronation_is_gold else _p_baby
		var hero_glow_r: float = 54.0 if _coronation_is_gold else 38.0
		draw_circle(_hero_pos, hero_glow_r, Color(1.0, 0.88, 0.40, 0.26 if _coronation_is_gold else 0.16))
		CutsceneStageArt._draw_popushok_bundle(
			self,
			hero_bundle,
			_hero_pos,
			Vector2(72.0, 66.0),
			_rig_hero,
			"fly",
			{"draw_shadow": false}
		)

		# Snezhinka cheering and spiraling beside the newly crowned Royal Gold Popushok!
		CutsceneStageArt._draw_popushok_bundle(
			self,
			_p_snezhik,
			_snezhik_pos,
			Vector2(56.0, 52.0),
			_rig_snezhik,
			"fly",
			{"draw_shadow": false}
		)

		_draw_snowflakes(w, h, 14, 0.85)
		_draw_fireflies(w, h, 18, Color(1.0, 0.90, 0.40), Color(1.0, 0.99, 0.82))

	func _draw_coronation_s2_aurora(w: float, h: float) -> void:
		# Royal Gold Popushok & Snezhinka soaring side-by-side beneath shimmering northern aurora while Larn & Otsi applaud on balcony!
		_draw_cover_bg(_tex_castle_terrace, w, h, 1.05, Vector2(sin(t * 0.25) * 6.0, 0.0), Color.WHITE)
		CutsceneStageArt._draw_aurora_ribbons_at(self, w, h, t, 0.06, 1.45)

		# Shooting golden stars streaking across aurora sky
		for m_i: int in range(2):
			var cyc: float = fmod(t * 0.36 + float(m_i) * 0.48, 1.0)
			if cyc < 0.36:
				var mp: float = cyc / 0.36
				var p0 := Vector2(w * (0.80 - float(m_i) * 0.22), h * (0.07 + float(m_i) * 0.05))
				var p1: Vector2 = p0 + Vector2(-w * 0.32, h * 0.20)
				var hd: Vector2 = p0.lerp(p1, mp)
				var tl: Vector2 = p0.lerp(p1, maxf(0.0, mp - 0.25))
				var ma: float = sin(mp * PI)
				draw_line(tl, hd, Color(1.0, 0.90, 0.48, 0.55 * ma), 2.4)
				CutsceneStageArt._draw_star_glint_at(self, hd, 4.8 * ma, Color(1.0, 0.98, 0.80, ma))

		# Warm terrace lantern pulse
		var lamp_p: float = 0.84 + 0.16 * sin(t * 3.2)
		draw_circle(Vector2(w * 0.845, h * 0.50), 28.0 * lamp_p, Color(1.0, 0.80, 0.34, 0.18 * lamp_p))

		# Otsi & Larn applauding/celebrating warmly on the castle terrace balcony!
		var otsi_row: int = 3 if fmod(t, 5.2) < 2.8 else 2
		var otsi_col: int = 2
		var larn_row: int = 2 if fmod(t, 5.2) < 2.6 else 0
		var larn_col: int = 2 if larn_row == 2 else 0
		Popushok3DAnimator.draw_sheet_actor_3d(
			self,
			_tex_otsi_sheet,
			otsi_col,
			otsi_row,
			4,
			4,
			_otsi_pos,
			Vector2(78.0, 104.0),
			_rig_otsi,
			{"default_faces_right": true, "draw_shadow": true, "slices": 6}
		)
		Popushok3DAnimator.draw_sheet_actor_3d(
			self,
			_tex_larn_sheet,
			larn_col,
			larn_row,
			4,
			4,
			_larn_pos,
			Vector2(78.0, 104.0),
			_rig_larn,
			{"default_faces_right": true, "draw_shadow": true, "slices": 6}
		)
		CutsceneStageArt._draw_spr_pixel(self, _tex_berry_pie, Vector2(w * 0.50, h * 0.79), Vector2(1.25, 1.25))

		# Royal Gold Popushok & Snezhinka soaring side-by-side beneath aurora!
		draw_circle(_hero_pos, 34.0, Color(1.0, 0.88, 0.40, 0.22))
		draw_circle(_snezhik_pos, 28.0, Color(0.76, 0.94, 1.0, 0.20))
		CutsceneStageArt._draw_popushok_bundle(
			self,
			_p_gold,
			_hero_pos,
			Vector2(64.0, 60.0),
			_rig_hero,
			"fly",
			{"draw_shadow": false}
		)
		CutsceneStageArt._draw_popushok_bundle(
			self,
			_p_snezhik,
			_snezhik_pos,
			Vector2(58.0, 54.0),
			_rig_snezhik,
			"fly",
			{"draw_shadow": false}
		)

		_draw_snowflakes(w, h, 14, 0.88)
		_draw_fireflies(w, h, 16, Color(1.0, 0.88, 0.38), Color(1.0, 0.98, 0.80))

	# ==========================================================================
	# CUTSCENE 4: OTSI HEAD EPILOGUE (3 ADORABLE CANONICAL SCENES)
	# ==========================================================================
	func _draw_epilogue_s0_guests(w: float, h: float) -> void:
		# Dragon Castle grand terrace under aurora & golden lanterns; Otsi & Larn chatting as Royal Gold & Snezhinka fly in!
		_draw_cover_bg(_tex_castle_terrace, w, h, 1.04, Vector2(-sin(t * 0.22) * 5.0, 0.0), Color.WHITE)
		CutsceneStageArt._draw_aurora_ribbons_at(self, w, h, t, 0.06, 1.25)

		var lp: float = 0.84 + 0.16 * sin(t * 3.0)
		draw_circle(Vector2(w * 0.845, h * 0.50), 30.0 * lp, Color(1.0, 0.82, 0.36, 0.22 * lp))

		# Otsi & Larn chatting warmly on the left-center terrace with smooth 3D turns
		var otsi_col: int = 0 if fmod(t, 2.8) < 1.4 else 1
		var larn_col: int = 1 if fmod(t, 3.2) < 1.6 else 2
		Popushok3DAnimator.draw_sheet_actor_3d(
			self,
			_tex_otsi_sheet,
			otsi_col,
			0,
			4,
			4,
			_otsi_pos,
			Vector2(84.0, 112.0),
			_rig_otsi,
			{"default_faces_right": true, "draw_shadow": true, "slices": 6}
		)
		Popushok3DAnimator.draw_sheet_actor_3d(
			self,
			_tex_larn_sheet,
			larn_col,
			3,
			4,
			4,
			_larn_pos,
			Vector2(84.0, 112.0),
			_rig_larn,
			{"default_faces_right": true, "draw_shadow": true, "slices": 6}
		)

		# Royal Gold Popushok & Snezhinka gliding gracefully in from the right in crisp 3D Side Profile!
		for tr_i: int in range(4):
			var off_x: float = float(tr_i + 1) * 16.0
			CutsceneStageArt._draw_star_glint_at(self, _hero_pos + Vector2(off_x, sin(t * 3.4 + float(tr_i)) * 4.0), 3.6 - float(tr_i) * 0.4, Color(1.0, 0.92, 0.52, 0.72 - float(tr_i) * 0.14))
			CutsceneStageArt._draw_snowflake_at(self, _snezhik_pos + Vector2(off_x, cos(t * 3.1 + float(tr_i)) * 4.0), 3.0 - float(tr_i) * 0.3, Color(0.88, 0.97, 1.0, 0.72 - float(tr_i) * 0.14))

		CutsceneStageArt._draw_popushok_bundle(
			self,
			_p_gold,
			_hero_pos,
			Vector2(56.0, 52.0),
			_rig_hero,
			"fly",
			{"draw_shadow": false}
		)
		CutsceneStageArt._draw_popushok_bundle(
			self,
			_p_snezhik,
			_snezhik_pos,
			Vector2(54.0, 50.0),
			_rig_snezhik,
			"fly",
			{"draw_shadow": false}
		)

		_draw_snowflakes(w, h, 14, 0.85)
		_draw_fireflies(w, h, 12, Color(1.0, 0.86, 0.38), Color(1.0, 0.98, 0.82))

	func _draw_epilogue_s1_throne(w: float, h: float) -> void:
		# The Warmest Royal Throne: Grand Dragon Castle hall; Popushki swoop down and perch RIGHT on Otsi's head!
		_draw_cover_bg(_tex_castle_hall, w, h, 1.03, Vector2(0.0, -4.0), Color.WHITE)
		# Warm chandelier glow halos
		var ch_p: float = 0.88 + 0.12 * sin(t * 2.6)
		for cx_f: float in [0.24, 0.50, 0.76]:
			draw_circle(Vector2(w * cx_f, h * 0.21), 46.0 * ch_p, Color(1.0, 0.84, 0.42, 0.13 * ch_p))

		var landed: bool = slide_t >= 1.50
		# Otsi freezes with beaming closed-eyes smile (Row 0 Col 2) on landing!
		var otsi_col: int = 2 if landed else 0
		Popushok3DAnimator.draw_sheet_actor_3d(
			self,
			_tex_otsi_sheet,
			otsi_col,
			0,
			4,
			4,
			_otsi_pos,
			Vector2(96.0, 128.0),
			_rig_otsi,
			{"default_faces_right": true, "draw_shadow": true, "slices": 6}
		)

		# Happy rosy blush on Otsi's cheeks when the fluffballs land!
		if landed:
			var blush_a: float = clampf((slide_t - 1.50) / 0.35, 0.0, 1.0) * 0.52
			var b_y: float = _otsi_pos.y - 24.5 - _rig_otsi.hop_px
			draw_circle(Vector2(_otsi_pos.x - 9.5, b_y), 4.4, Color(1.0, 0.42, 0.56, blush_a))
			draw_circle(Vector2(_otsi_pos.x + 9.5, b_y), 4.4, Color(1.0, 0.42, 0.56, blush_a))

		# Larn smiling warmly over his open chronicle book (Row 3 Col 2-3)!
		var larn_col: int = 3 if landed else 2
		draw_circle(_larn_pos + Vector2(6.0, 2.0), 22.0, Color(1.0, 0.90, 0.54, 0.14 + 0.05 * sin(t * 2.8)))
		Popushok3DAnimator.draw_sheet_actor_3d(
			self,
			_tex_larn_sheet,
			larn_col,
			3,
			4,
			4,
			_larn_pos,
			Vector2(94.0, 125.0),
			_rig_larn,
			{"default_faces_right": true, "draw_shadow": true, "slices": 6}
		)

		# Royal Gold Popushok & Snezhinka swooping in smooth 3D arcs -> perched right on top of Otsi's head!
		var p_mode: String = "idle" if landed else "fly"
		CutsceneStageArt._draw_popushok_bundle(
			self,
			_p_gold,
			_hero_pos,
			Vector2(45.0, 41.0),
			_rig_hero,
			p_mode,
			{"draw_wings": true, "draw_paws": false, "draw_shadow": false}
		)
		CutsceneStageArt._draw_popushok_bundle(
			self,
			_p_snezhik,
			_snezhik_pos,
			Vector2(43.0, 39.0),
			_rig_snezhik,
			p_mode,
			{"draw_wings": true, "draw_paws": false, "draw_shadow": false}
		)

		if landed:
			_draw_rising_hearts(Vector2(_otsi_pos.x, _otsi_pos.y - 68.0), 34.0, 7, 0.44)
			# Subtle golden warmth halo framing Otsi's double-crowned head
			draw_circle(Vector2(_otsi_pos.x, _otsi_pos.y - 56.0), 42.0, Color(1.0, 0.88, 0.46, 0.14 + 0.04 * sin(t * 3.0)))

		_draw_snowflakes(w, h, 10, 0.72)
		_draw_fireflies(w, h, 12, Color(1.0, 0.86, 0.44), Color(1.0, 0.98, 0.82))

	func _draw_epilogue_s2_coziness(w: float, h: float) -> void:
		# Double Royal Coziness: Warm close-up of Otsi proudly balancing Royal Gold Popushok & Snezhinka nestled on his head!
		_draw_cover_bg(_tex_castle_hall, w, h, 1.12, Vector2(0.0, -8.0), Color(1.0, 0.98, 0.96))

		# Cozy golden candlelight spotlight behind Otsi & his perched royal fluffballs
		var sp: float = 0.90 + 0.10 * sin(t * 2.4)
		draw_circle(Vector2(_otsi_pos.x, _otsi_pos.y - 26.0), 104.0 * sp, Color(1.0, 0.86, 0.44, 0.14 * sp))
		draw_circle(Vector2(_otsi_pos.x, _otsi_pos.y - 54.0), 54.0 * sp, Color(1.0, 0.92, 0.60, 0.16 * sp))

		# Proud happy Otsi balancing both royal guests (alternating beaming Row 0 Col 2 & warm smile Row 0 Col 3)
		var otsi_col: int = 2 if fmod(t, 4.4) < 3.0 else 3
		Popushok3DAnimator.draw_sheet_actor_3d(
			self,
			_tex_otsi_sheet,
			otsi_col,
			0,
			4,
			4,
			_otsi_pos,
			Vector2(108.0, 144.0),
			_rig_otsi,
			{"default_faces_right": true, "draw_shadow": true, "slices": 6}
		)
		# Rosy happy blush on Otsi's cheeks
		var b_y: float = _otsi_pos.y - 27.5 - _rig_otsi.hop_px
		draw_circle(Vector2(_otsi_pos.x - 10.5, b_y), 4.8, Color(1.0, 0.42, 0.56, 0.50))
		draw_circle(Vector2(_otsi_pos.x + 10.5, b_y), 4.8, Color(1.0, 0.42, 0.56, 0.50))

		# Larn smiling warmly beside him with open chronicle
		Popushok3DAnimator.draw_sheet_actor_3d(
			self,
			_tex_larn_sheet,
			3,
			3,
			4,
			4,
			_larn_pos,
			Vector2(98.0, 130.0),
			_rig_larn,
			{"default_faces_right": true, "draw_shadow": true, "slices": 6}
		)

		# Both Royal Gold Popushok & Snezhinka nestled right on top of Otsi's head — breathing, blinking, fluttering wings in 3D!
		CutsceneStageArt._draw_popushok_bundle(
			self,
			_p_gold,
			_hero_pos,
			Vector2(50.0, 46.0),
			_rig_hero,
			"idle",
			{"draw_wings": true, "draw_paws": false, "draw_shadow": false}
		)
		CutsceneStageArt._draw_popushok_bundle(
			self,
			_p_snezhik,
			_snezhik_pos,
			Vector2(48.0, 44.0),
			_rig_snezhik,
			"idle",
			{"draw_wings": true, "draw_paws": false, "draw_shadow": false}
		)

		# Tiny pulsing golden-pink heart floating right between Royal Gold Popushok & Snezhinka!
		var mid_heart := Vector2(_otsi_pos.x, _hero_pos.y - 26.0 + sin(t * 3.0) * 3.0)
		CutsceneStageArt._draw_pixel_heart_at(self, mid_heart, 5.2 + sin(t * 3.8) * 0.8, Color(1.0, 0.48, 0.64, 0.95))

		# Drifting golden stars, rising hearts, and delicate snowflakes across the grand hall!
		_draw_rising_hearts(Vector2(_otsi_pos.x, _otsi_pos.y - 72.0), 46.0, 8, 0.38)
		for g_i: int in range(14):
			var gx: float = fmod(float(g_i * 67) + t * 11.0 + sin(t * 0.9 + float(g_i)) * 14.0, w)
			var gy: float = fmod(float(g_i * 43) - t * 9.0 + h * 4.0, h)
			var gp: float = 0.35 + 0.65 * absf(sin(t * 2.6 + float(g_i) * 1.2))
			CutsceneStageArt._draw_star_glint_at(self, Vector2(gx, gy), 3.6 + 1.6 * gp, Color(1.0, 0.94, 0.60, 0.88 * gp))
		_draw_snowflakes(w, h, 14, 0.84)


class MarshCutsceneCanvas extends Control:
	var slide_idx: int = 0
	var slide_t: float = 0.0
	var t: float = 0.0
	var trans_fx: float = 0.0

	var _px_marsh: Array[Texture2D] = []
	var tex_arch: Texture2D
	var tex_heart: Texture2D
	var tex_reeds: Texture2D
	var tex_mush: Texture2D
	var tex_cloudberry: Texture2D
	var tex_swamp_hut: Texture2D
	var tex_moth: Array[Texture2D] = []
	var tex_dragonfly: Array[Texture2D] = []

	# Canonical 3D actor bundles & humanoid sheet
	var _p_baby: Dictionary = {}
	var _p_gold: Dictionary = {}
	var _p_gnezdyuh: Dictionary = {}
	var _p_snezhik: Dictionary = {}
	var _p_mint: Dictionary = {}
	var _tex_trepuh_muddy: Texture2D
	var _tex_trepuh_clean: Texture2D
	var _tex_swamp_sheet: Texture2D

	# Persistent Popushok3DAnimator rigs stepped smoothly every frame
	var _rig_hero: Popushok3DAnimator.TurnRig
	var _rig_gnezdyuh: Popushok3DAnimator.TurnRig
	var _rig_snezhik: Popushok3DAnimator.TurnRig
	var _rig_mint: Popushok3DAnimator.TurnRig
	var _rig_trepuh_muddy: Popushok3DAnimator.TurnRig
	var _rig_trepuh_clean: Popushok3DAnimator.TurnRig
	var _rig_swamp: Popushok3DAnimator.TurnRig

	var _hero_pos: Vector2 = Vector2(180.0, 210.0)
	var _gnez_pos: Vector2 = Vector2(120.0, 212.0)
	var _snezhik_pos: Vector2 = Vector2(300.0, 150.0)
	var _mint_pos: Vector2 = Vector2(310.0, 140.0)
	var _muddy_pos: Vector2 = Vector2(460.0, 218.0)
	var _clean_pos: Vector2 = Vector2(510.0, 215.0)
	var _swamp_pos: Vector2 = Vector2(456.0, 200.0)

	func _init() -> void:
		clip_contents = true
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		_px_marsh = CutsceneStageArt._load_parallax_layers("res://assets/original/parallax_marsh/")
		var gd := "res://assets/placeholder/glade_nest/"
		tex_arch = CutsceneStageArt._safe_load_tex("%svillage/landmark_marsh_arch.png" % gd)
		tex_heart = CutsceneStageArt._safe_load_tex("%svillage/prop_marsh_heart.png" % gd)
		tex_reeds = CutsceneStageArt._safe_load_tex("%sbushes/bush_bog_cotton_reeds.png" % gd)
		tex_mush = CutsceneStageArt._safe_load_tex("%sbushes/bush_bog_mushrooms.png" % gd)
		tex_cloudberry = CutsceneStageArt._safe_load_tex("%sbushes/bush_cloudberry_full.png" % gd)
		tex_swamp_hut = CutsceneStageArt._safe_load_tex("res://assets/original/buildings/swamp_master_hut.png")

		var wl := "res://assets/original/wildlife/"
		tex_moth = [
			CutsceneStageArt._safe_load_tex("%smoth_luna_0.png" % wl),
			CutsceneStageArt._safe_load_tex("%smoth_luna_1.png" % wl),
		]
		tex_dragonfly = [
			CutsceneStageArt._safe_load_tex("%sdragonfly_0.png" % wl),
			CutsceneStageArt._safe_load_tex("%sdragonfly_1.png" % wl),
		]

		_p_baby = CutsceneStageArt._load_portrait_bundle("player_baby")
		_p_gold = CutsceneStageArt._load_portrait_bundle("player_gold")
		_p_gnezdyuh = CutsceneStageArt._load_portrait_bundle("gnezdyuh")
		_p_snezhik = CutsceneStageArt._load_portrait_bundle("snezhik")
		_p_mint = CutsceneStageArt._load_portrait_bundle("mint_popuh")
		_tex_trepuh_muddy = CutsceneStageArt._safe_load_tex("res://assets/original/ui/wash_trepuh_muddy.png")
		_tex_trepuh_clean = CutsceneStageArt._safe_load_tex("res://assets/original/ui/wash_trepuh_clean.png")
		_tex_swamp_sheet = CutsceneStageArt._safe_load_tex("res://assets/original/sprites/species/swamp_master_48x64.png")

		_rig_hero = Popushok3DAnimator.TurnRig.new("player_baby", 1.0)
		_rig_gnezdyuh = Popushok3DAnimator.TurnRig.new("gnezdyuh", 1.0)
		_rig_snezhik = Popushok3DAnimator.TurnRig.new("snezhik", 1.0)
		_rig_mint = Popushok3DAnimator.TurnRig.new("mint_popuh", 1.0)
		_rig_trepuh_muddy = Popushok3DAnimator.TurnRig.new("trepuh_muddy", -1.0)
		_rig_trepuh_clean = Popushok3DAnimator.TurnRig.new("trepuh_clean", -1.0)
		_rig_swamp = Popushok3DAnimator.TurnRig.new("swamp_master", -1.0)

		on_slide_entered(true)

	func _hero_species() -> String:
		return "player_gold" if FluffSystem.is_gold_crown() else "player_baby"

	func _hero_bundle() -> Dictionary:
		return _p_gold if FluffSystem.is_gold_crown() else _p_baby

	func _stage_size() -> Vector2:
		var s: Vector2 = size
		if s.x < 32.0 or s.y < 32.0:
			return Vector2(624.0, 316.0)
		return s

	func on_slide_entered(immediate: bool = false) -> void:
		slide_t = 0.0
		trans_fx = 0.0 if immediate else 1.0
		_rig_hero.apply_species_palette(_hero_species())
		var all_rigs: Array[Popushok3DAnimator.TurnRig] = [
			_rig_hero,
			_rig_gnezdyuh,
			_rig_snezhik,
			_rig_mint,
			_rig_trepuh_muddy,
			_rig_trepuh_clean,
			_rig_swamp,
		]
		for r: Popushok3DAnimator.TurnRig in all_rigs:
			r.last_pos = Vector2.INF
			r.vel = Vector2.ZERO
			r.spin_remaining = 0.0
			r.squash = Vector2.ONE
			r.auto_face_velocity = false
		if slide_idx == 3:
			_rig_hero.set_yaw_direct(1.52)
			_rig_snezhik.set_yaw_direct(1.52)
		step_animation(0.016)

	func step_animation(delta: float) -> void:
		var dt: float = clampf(delta, 0.0, 0.08)
		t += dt
		slide_t += dt
		trans_fx = maxf(0.0, trans_fx - dt * 2.4)

		var st: Vector2 = _stage_size()
		var w: float = st.x
		var h: float = st.y

		if slide_idx == 0:
			# Beyond the Northern Mist: Mint gliding in 3D Side Profile, Gnezdyuh watching, Muddy Trepuh darting among reeds!
			var ma: float = slide_t * 0.95
			_mint_pos = Vector2(w * 0.50 + sin(ma) * (w * 0.18), h * 0.42 + cos(ma * 2.0) * 12.0)
			var mvx: float = cos(ma)
			_rig_mint.set_facing(1.0 if mvx >= 0.0 else -1.0, lerpf(0.68, 1.52, clampf(absf(mvx) * 1.25, 0.0, 1.0)))
			_rig_mint.step(dt, _mint_pos, "fly")

			_gnez_pos = Vector2(w * 0.20, h * 0.71)
			_rig_gnezdyuh.set_facing(1.0, 0.64 + sin(slide_t * 1.2) * 0.18)
			_rig_gnezdyuh.step(dt, _gnez_pos, "sing")

			_muddy_pos = Vector2(w * 0.76 + sin(slide_t * 1.5) * 24.0, h * 0.72)
			var tvx: float = cos(slide_t * 1.5)
			_rig_trepuh_muddy.set_facing(1.0 if tvx >= 0.0 else -1.0, 1.54 if absf(tvx) > 0.35 else 2.25)
			_rig_trepuh_muddy.step(dt, _muddy_pos, "run")

		elif slide_idx == 1:
			# Lights of the Cloudberry Bog: Snezhinka fluttering after fireflies + Muddy & Clean Trepuh hopping joyfully!
			var sa: float = slide_t * 1.05
			_snezhik_pos = Vector2(w * 0.46 + sin(sa) * (w * 0.18), h * 0.40 + cos(sa * 1.8) * 14.0)
			var svx: float = cos(sa)
			_rig_snezhik.set_facing(1.0 if svx >= 0.0 else -1.0, lerpf(0.62, 1.52, clampf(absf(svx) * 1.25, 0.0, 1.0)))
			_rig_snezhik.step(dt, _snezhik_pos, "fly")

			_muddy_pos = Vector2(w * 0.30 + sin(slide_t * 1.3) * 16.0, h * 0.73)
			_rig_trepuh_muddy.set_facing(1.0, 0.85 + sin(slide_t * 1.8) * 0.35)
			_rig_trepuh_muddy.step(dt, _muddy_pos, "hop")

			_clean_pos = Vector2(w * 0.72 + cos(slide_t * 1.4) * 18.0, h * 0.72)
			_rig_trepuh_clean.set_facing(-1.0, 0.72 + cos(slide_t * 1.6) * 0.30)
			_rig_trepuh_clean.step(dt, _clean_pos, "hop")

		elif slide_idx == 2:
			# Ancient Willow-Heart: Royal Popushok approaching Willow-Heart & Swamp Master under shimmering Warm Dome arc!
			var app: float = clampf(slide_t / 1.8, 0.0, 1.0)
			_hero_pos = Vector2(lerpf(w * 0.16, w * 0.28, 1.0 - pow(1.0 - app, 2.5)), h * 0.71)
			_rig_hero.set_facing(1.0, 0.68 + sin(slide_t * 1.3) * 0.16)
			_rig_hero.step(dt, _hero_pos, "sing")

			_swamp_pos = Vector2(w * 0.76, h * 0.66)
			_rig_swamp.set_facing(-1.0, 0.44 + sin(slide_t * 1.0) * 0.14)
			_rig_swamp.step(dt, _swamp_pos, "idle")

		else:
			# Slide 3 — Marsh Archway Opens: Royal Popushok & Snezhinka soaring in 3D Side Profile toward emerald Archway!
			var prog: float = fmod(slide_t * 0.22 + 0.08, 1.0)
			_hero_pos = Vector2(lerpf(w * 0.22, w * 0.74, prog), h * 0.46 - sin(prog * PI) * 28.0)
			_snezhik_pos = Vector2(lerpf(w * 0.12, w * 0.64, prog), h * 0.54 - sin(prog * PI) * 22.0 + sin(slide_t * 3.0) * 4.0)
			_rig_hero.set_facing(1.0, 1.54)
			_rig_snezhik.set_facing(1.0, 1.52)
			_rig_hero.step(dt, _hero_pos, "fly")
			_rig_snezhik.step(dt, _snezhik_pos, "fly")

			_gnez_pos = Vector2(w * 0.16, h * 0.73)
			_rig_gnezdyuh.set_facing(1.0, 0.66)
			_rig_gnezdyuh.step(dt, _gnez_pos, "sing")

			_swamp_pos = Vector2(w * 0.42, h * 0.69)
			_rig_swamp.set_facing(1.0, 0.42)
			_rig_swamp.step(dt, _swamp_pos, "idle")

	func _draw() -> void:
		var s: Vector2 = size
		if s.x <= 4.0 or s.y <= 4.0:
			return
		var w: float = s.x
		var h: float = s.y

		var pan: float = t * (14.0 if slide_idx == 0 else (20.0 if slide_idx == 3 else 7.0))
		var speeds: Array[float] = [0.05, 0.14, 0.28, 0.48, 0.72, 1.0]
		for i: int in range(mini(_px_marsh.size(), 6)):
			CutsceneStageArt._draw_tiled_parallax_layer(self, _px_marsh[i], w, h, -pan * speeds[i])

		if slide_idx == 0:
			_draw_scene_horizon(w, h)
		elif slide_idx == 1:
			_draw_scene_wisps(w, h)
		elif slide_idx == 2:
			_draw_scene_willow_heart(w, h)
		else:
			_draw_scene_flight_gate(w, h)

		if _px_marsh.size() >= 7:
			CutsceneStageArt._draw_tiled_parallax_layer(self, _px_marsh[6], w, h, -pan * 1.25, Color(0.95, 1.0, 0.96, 0.92))

		# Drifting bioluminescent marsh mist bands
		for m_i: int in range(4):
			var my: float = h * (0.62 + float(m_i) * 0.08) + sin(t * 0.8 + float(m_i)) * 4.0
			draw_rect(Rect2(0.0, my, w, 10.0), Color(0.58, 0.96, 0.84, 0.08))

		# Rising willow fireflies
		for w_i: int in range(18):
			var wx: float = fmod(float(w_i * 71) + t * 14.0 + sin(t * 1.1 + float(w_i)) * 18.0, w)
			var wy: float = h * 0.18 + fmod(float(w_i * 43) - t * 6.0 + h * 4.0, h * 0.64) + cos(t * 1.4 + float(w_i)) * 10.0
			var pulse: float = 0.35 + 0.65 * absf(sin(t * 2.3 + float(w_i) * 1.4))
			draw_circle(Vector2(wx, wy), 5.2, Color(0.56, 1.0, 0.84, 0.24 * pulse))
			draw_rect(Rect2(roundf(wx) - 1.0, roundf(wy) - 1.0, 2.5, 2.5), Color(0.90, 1.0, 0.88, pulse))

		if trans_fx > 0.0:
			draw_rect(Rect2(0.0, 0.0, w, h), Color(0.64, 0.98, 0.86, trans_fx * 0.35))

	func _draw_scene_horizon(w: float, h: float) -> void:
		CutsceneStageArt._draw_spr_pixel(self, tex_reeds, Vector2(w * 0.12, h * 0.78), Vector2(1.4, 1.4))
		CutsceneStageArt._draw_spr_pixel(self, tex_reeds, Vector2(w * 0.88, h * 0.78), Vector2(1.4, 1.4), true)
		CutsceneStageArt._draw_spr_pixel(self, tex_mush, Vector2(w * 0.64, h * 0.80), Vector2(1.3, 1.3))

		if not tex_moth.is_empty():
			var m_tex: Texture2D = tex_moth[int(t * 4.5) % tex_moth.size()]
			CutsceneStageArt._draw_spr_pixel(self, m_tex, Vector2(w * 0.34 + cos(t * 1.3) * 20.0, h * 0.30 + sin(t * 1.8) * 9.0), Vector2(1.35, 1.35))

		CutsceneStageArt._draw_popushok_bundle(self, _p_gnezdyuh, _gnez_pos, Vector2(78.0, 64.0), _rig_gnezdyuh, "sing", {"is_talking": true})
		Popushok3DAnimator.draw_popushok_3d(
			self,
			_tex_trepuh_muddy,
			_muddy_pos,
			Vector2(62.0, 58.0),
			_rig_trepuh_muddy,
			"run",
			{"draw_wings": true, "draw_paws": true, "draw_shadow": true, "slices": 10}
		)
		var mint_alt: float = maxf(0.0, h * 0.78 - _mint_pos.y - 24.0)
		CutsceneStageArt._draw_popushok_bundle(
			self,
			_p_mint,
			_mint_pos,
			Vector2(58.0, 52.0),
			_rig_mint,
			"fly",
			{"altitude_px": mint_alt, "shadow_y_offset": 24.0}
		)

	func _draw_scene_wisps(w: float, h: float) -> void:
		CutsceneStageArt._draw_spr_pixel(self, tex_cloudberry, Vector2(w * 0.16, h * 0.77), Vector2(1.45, 1.45))
		CutsceneStageArt._draw_spr_pixel(self, tex_mush, Vector2(w * 0.84, h * 0.78), Vector2(1.5, 1.5))
		CutsceneStageArt._draw_spr_pixel(self, tex_reeds, Vector2(w * 0.52, h * 0.80), Vector2(1.4, 1.4))

		if not tex_dragonfly.is_empty():
			var df_x: float = w * 0.50 + sin(t * 1.2) * (w * 0.26)
			var df_y: float = h * 0.54 + cos(t * 2.2) * 10.0
			var df_tex: Texture2D = tex_dragonfly[int(t * 8.0) % tex_dragonfly.size()]
			CutsceneStageArt._draw_spr_pixel(self, df_tex, Vector2(df_x, df_y), Vector2(1.45, 1.45), cos(t * 1.2) < 0.0)
		if not tex_moth.is_empty():
			for l_i: int in range(2):
				var lx: float = w * (0.26 + float(l_i) * 0.48) + cos(t * 1.4 + float(l_i) * 2.0) * 22.0
				var ly: float = h * 0.32 + sin(t * 1.9 + float(l_i)) * 12.0
				var moth_tex: Texture2D = tex_moth[int(t * 4.5 + float(l_i)) % tex_moth.size()]
				CutsceneStageArt._draw_spr_pixel(self, moth_tex, Vector2(lx, ly), Vector2(1.45, 1.45), sin(t * 1.4 + float(l_i) * 2.0) > 0.0)

		# Playful Muddy & sparkling Clean Trepuh hopping on mossy tussocks!
		Popushok3DAnimator.draw_popushok_3d(
			self,
			_tex_trepuh_muddy,
			_muddy_pos,
			Vector2(60.0, 56.0),
			_rig_trepuh_muddy,
			"hop",
			{"draw_wings": true, "draw_paws": true, "draw_shadow": true, "slices": 10}
		)
		draw_circle(_clean_pos, 30.0, Color(0.64, 1.0, 0.90, 0.16 + 0.05 * sin(t * 3.0)))
		Popushok3DAnimator.draw_popushok_3d(
			self,
			_tex_trepuh_clean,
			_clean_pos,
			Vector2(60.0, 56.0),
			_rig_trepuh_clean,
			"hop",
			{"draw_wings": true, "draw_paws": true, "draw_shadow": true, "slices": 10}
		)

		var sn_alt: float = maxf(0.0, h * 0.78 - _snezhik_pos.y - 24.0)
		CutsceneStageArt._draw_popushok_bundle(
			self,
			_p_snezhik,
			_snezhik_pos,
			Vector2(56.0, 52.0),
			_rig_snezhik,
			"fly",
			{"altitude_px": sn_alt, "shadow_y_offset": 24.0}
		)

	func _draw_scene_willow_heart(w: float, h: float) -> void:
		CutsceneStageArt._draw_spr_pixel(self, tex_swamp_hut, Vector2(w * 0.88, h * 0.59), Vector2(0.85, 0.85))
		CutsceneStageArt._draw_spr_pixel(self, tex_mush, Vector2(w * 0.36, h * 0.79), Vector2(1.3, 1.3))
		CutsceneStageArt._draw_spr_pixel(self, tex_reeds, Vector2(w * 0.64, h * 0.79), Vector2(1.3, 1.3))

		# Glowing Warm Dome arc arching over the Willow-Heart sanctuary!
		CutsceneStageArt._draw_warm_dome_at(
			self,
			Vector2(w * 0.52, h * 0.80),
			w * 0.38,
			t,
			Color(0.56, 1.0, 0.84, 1.0),
			Color(1.0, 0.92, 0.58, 1.0),
			0.95
		)

		var pulse: float = 0.55 + 0.45 * sin(t * 2.4)
		draw_circle(Vector2(w * 0.52, h * 0.58), 38.0 + pulse * 10.0, Color(0.52, 1.0, 0.82, 0.22 * pulse))
		CutsceneStageArt._draw_spr_pixel(self, tex_heart, Vector2(w * 0.52, h * 0.62), Vector2(1.55, 1.55))

		# Swamp Master turning gently in 3D via draw_sheet_actor_3d with emerald tea steam!
		var sm_frame: int = int(floor(t * 2.0)) % 4
		draw_circle(_swamp_pos + Vector2(-18.0, 4.0), 18.0, Color(0.46, 0.98, 0.78, 0.18 + 0.06 * sin(t * 2.8)))
		Popushok3DAnimator.draw_sheet_actor_3d(
			self,
			_tex_swamp_sheet,
			sm_frame,
			0,
			4,
			1,
			_swamp_pos,
			Vector2(76.0, 100.0),
			_rig_swamp,
			{"default_faces_right": true, "draw_shadow": true, "slices": 6}
		)

		# Royal Popushok rekindling the Willow-Heart in 3D!
		draw_circle(_hero_pos, 32.0, Color(1.0, 0.90, 0.48, 0.16 + 0.05 * sin(t * 2.6)))
		CutsceneStageArt._draw_popushok_bundle(
			self,
			_hero_bundle(),
			_hero_pos,
			Vector2(62.0, 58.0),
			_rig_hero,
			"sing",
			{"is_talking": true}
		)

	func _draw_scene_flight_gate(w: float, h: float) -> void:
		CutsceneStageArt._draw_spr_pixel(self, tex_cloudberry, Vector2(w * 0.10, h * 0.79), Vector2(1.35, 1.35))
		CutsceneStageArt._draw_spr_pixel(self, tex_reeds, Vector2(w * 0.58, h * 0.80), Vector2(1.3, 1.3))

		# Glowing emerald portal halo & Warm Dome energy arc framing the Willow Archway!
		var arch_c := Vector2(w * 0.80, h * 0.63)
		CutsceneStageArt._draw_warm_dome_at(
			self,
			Vector2(w * 0.80, h * 0.78),
			96.0,
			t,
			Color(0.48, 1.0, 0.80, 1.0),
			Color(0.86, 1.0, 0.72, 1.0),
			0.92
		)
		draw_circle(arch_c, 42.0 + sin(t * 3.0) * 6.0, Color(0.56, 1.0, 0.86, 0.24))
		CutsceneStageArt._draw_spr_pixel(self, tex_arch, arch_c, Vector2(1.48, 1.48))

		# Gnezdyuh & Swamp Master cheering warmly from the marsh bank!
		CutsceneStageArt._draw_popushok_bundle(self, _p_gnezdyuh, _gnez_pos, Vector2(74.0, 62.0), _rig_gnezdyuh, "sing", {"is_talking": true})
		var sm_frame: int = int(floor(t * 2.2)) % 4
		Popushok3DAnimator.draw_sheet_actor_3d(
			self,
			_tex_swamp_sheet,
			sm_frame,
			0,
			4,
			1,
			_swamp_pos,
			Vector2(68.0, 90.0),
			_rig_swamp,
			{"default_faces_right": true, "draw_shadow": true, "slices": 6}
		)

		# Royal Popushok & Snezhinka soaring side-by-side in 3D Side Profile toward the glowing Archway!
		for tr_i: int in range(4):
			var off_x: float = float(tr_i + 1) * 14.0
			CutsceneStageArt._draw_star_glint_at(self, _hero_pos + Vector2(-off_x, 0.0), 3.6 - float(tr_i) * 0.5, Color(1.0, 0.94, 0.60, 0.74 - float(tr_i) * 0.14))
		CutsceneStageArt._draw_popushok_bundle(
			self,
			_p_snezhik,
			_snezhik_pos,
			Vector2(54.0, 50.0),
			_rig_snezhik,
			"fly",
			{"draw_shadow": false}
		)
		CutsceneStageArt._draw_popushok_bundle(
			self,
			_hero_bundle(),
			_hero_pos,
			Vector2(60.0, 56.0),
			_rig_hero,
			"fly",
			{"draw_shadow": false}
		)


var _banner_panel: PanelContainer
var _banner_kicker: Label
var _banner_title: Label
var _banner_timer: float = 0.0

var _modal_root: Control
var _frame: PanelContainer
var _canvas: MarshCutsceneCanvas
var _origin_canvas: OriginStoryCanvas
var _header_lbl: Label
var _caption_lbl: Label
var _dots_lbl: Label
var _prog_bar: ProgressBar
var _next_btn: Button
var _prev_btn: Button
var _active_cutscene_id: String = CUTSCENE_MARSH
var _slide_idx: int = 0
var _slide_timer: float = 0.0
var _pending_cutscene_id: String = ""
var _dialogue_open: bool = false
var _modal_blocking: bool = false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_banner()
	_build_cutscene_modal()

	EventBus.story_arc_changed.connect(_on_story_arc_changed)
	EventBus.crown_changed.connect(_on_crown_changed)
	EventBus.story_cutscene_requested.connect(play_cutscene)
	EventBus.vn_choice_made.connect(_on_vn_choice_made)
	EventBus.dialogue_requested.connect(func(_id: String, _n: Node) -> void: _dialogue_open = true)
	EventBus.dialogue_closed.connect(_on_dialogue_closed)
	EventBus.ui_modal_changed.connect(_on_ui_modal_changed)
	EventBus.return_to_title_requested.connect(func() -> void: _pending_cutscene_id = "")
	EventBus.new_game_started.connect(func() -> void: _pending_cutscene_id = "")
	get_viewport().size_changed.connect(_sync_modal_scale)


func is_modal_open() -> bool:
	return _modal_root != null and _modal_root.visible


func show_chapter_banner(kicker: String, title: String, duration: float = 5.4) -> void:
	if _banner_panel == null or _banner_kicker == null or _banner_title == null:
		return
	_banner_kicker.text = kicker
	_banner_title.text = title
	_banner_panel.visible = true
	_banner_panel.modulate.a = 0.0
	_banner_timer = maxf(1.2, duration)
	var tw: Tween = create_tween()
	tw.tween_property(_banner_panel, "modulate:a", 1.0, 0.25)


func _build_banner() -> void:
	var banner_center := CenterContainer.new()
	banner_center.set_anchors_preset(Control.PRESET_TOP_WIDE)
	banner_center.offset_top = 160
	banner_center.offset_bottom = 256
	banner_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(banner_center)

	_banner_panel = PanelContainer.new()
	_banner_panel.visible = false
	_banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_banner_panel.custom_minimum_size = Vector2(520, 0)
	_banner_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(24, 12))
	banner_center.add_child(_banner_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 5)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_panel.add_child(vbox)

	_banner_kicker = PopuhovoTheme.make_label("", 15, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_banner_kicker.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_banner_kicker.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_banner_kicker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_banner_kicker)

	_banner_title = PopuhovoTheme.make_label("", 22, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_CENTER, true)
	_banner_title.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_banner_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_banner_title.add_theme_color_override("font_outline_color", Color(0.14, 0.08, 0.03, 0.96))
	_banner_title.add_theme_constant_override("outline_size", 2)
	_banner_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_banner_title)


func _build_cutscene_modal() -> void:
	_modal_root = Control.new()
	_modal_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_root.visible = false
	_modal_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_modal_root)

	var scrim := ColorRect.new()
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.02, 0.04, 0.05, 0.76)
	_modal_root.add_child(scrim)

	_frame = PanelContainer.new()
	_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_frame.custom_minimum_size = Vector2(732, 0)
	_frame.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box(36, 28))
	_modal_root.add_child(_frame)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	_frame.add_child(vbox)

	var hdr_wrap := CenterContainer.new()
	vbox.add_child(hdr_wrap)
	var badge := PanelContainer.new()
	badge.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(26, 10))
	hdr_wrap.add_child(badge)
	_header_lbl = PopuhovoTheme.make_label("", 20, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, true)
	_header_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	badge.add_child(_header_lbl)

	var screen_box := PanelContainer.new()
	screen_box.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 12))
	vbox.add_child(screen_box)

	_canvas = MarshCutsceneCanvas.new()
	_canvas.custom_minimum_size = Vector2(624, 316)
	screen_box.add_child(_canvas)

	_origin_canvas = OriginStoryCanvas.new()
	_origin_canvas.custom_minimum_size = Vector2(624, 351)
	_origin_canvas.visible = false
	screen_box.add_child(_origin_canvas)

	_prog_bar = ProgressBar.new()
	_prog_bar.custom_minimum_size = Vector2(0, 8)
	_prog_bar.max_value = 100.0
	_prog_bar.show_percentage = false
	var bar_styles: Dictionary = PopuhovoTheme.make_bar_styles("ui_bar_crown.png")
	var bg_v: Variant = bar_styles.get("bg", null)
	var fill_v: Variant = bar_styles.get("fill", null)
	if bg_v is StyleBox:
		_prog_bar.add_theme_stylebox_override("background", bg_v as StyleBox)
	if fill_v is StyleBox:
		_prog_bar.add_theme_stylebox_override("fill", fill_v as StyleBox)
	vbox.add_child(_prog_bar)

	_caption_lbl = PopuhovoTheme.make_label("", 18, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER)
	_caption_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_caption_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_caption_lbl.add_theme_constant_override("line_spacing", 2)
	_caption_lbl.custom_minimum_size = Vector2(640, 108)
	vbox.add_child(_caption_lbl)

	_dots_lbl = PopuhovoTheme.make_label("", 15, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_dots_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	vbox.add_child(_dots_lbl)

	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 12)
	vbox.add_child(btns)

	_prev_btn = PopuhovoTheme.make_button(DataRegistry.loc("CUTSCENE_BTN_PREV"), "", 17, Vector2(156, 48), 30)
	_prev_btn.pressed.connect(_prev_slide)
	btns.add_child(_prev_btn)

	_next_btn = PopuhovoTheme.make_button(DataRegistry.loc("CUTSCENE_BTN_NEXT"), "", 17, Vector2(232, 48), 30)
	_next_btn.pressed.connect(_next_slide)
	btns.add_child(_next_btn)

	var close_btn: Button = PopuhovoTheme.make_button(DataRegistry.loc("CUTSCENE_BTN_CLOSE"), "", 17, Vector2(178, 48), 30)
	close_btn.pressed.connect(_close_cutscene)
	btns.add_child(close_btn)


func _sync_modal_scale() -> void:
	if _frame == null or not is_modal_open():
		return
	var vp: Vector2 = get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	_frame.reset_size()
	var need: Vector2 = _frame.get_combined_minimum_size()
	need.x = maxf(need.x, 732.0)
	var s: float = clampf(minf((vp.x - 32.0) / need.x, (vp.y - 24.0) / maxf(1.0, need.y)), 0.50, 1.0)
	_frame.size = need
	_frame.pivot_offset = need * 0.5
	_frame.scale = Vector2(s, s)
	_frame.position = (vp - need) * 0.5


func _is_illustrated_cutscene() -> bool:
	return (
		_active_cutscene_id == CUTSCENE_ORIGIN
		or _active_cutscene_id == CUTSCENE_CORONATION
		or _active_cutscene_id == CUTSCENE_OTSI_EPILOGUE
	)


func _active_slides() -> Array[Dictionary]:
	match _active_cutscene_id:
		CUTSCENE_ORIGIN:
			return ORIGIN_SLIDES
		CUTSCENE_CORONATION:
			return CORONATION_SLIDES
		CUTSCENE_OTSI_EPILOGUE:
			return OTSI_EPILOGUE_SLIDES
		_:
			return MARSH_SLIDES


func _active_duration() -> float:
	match _active_cutscene_id:
		CUTSCENE_ORIGIN:
			return SLIDE_DURATION_ORIGIN
		CUTSCENE_CORONATION:
			return SLIDE_DURATION_CORONATION
		CUTSCENE_OTSI_EPILOGUE:
			return SLIDE_DURATION_OTSI_EPILOGUE
		_:
			return SLIDE_DURATION_MARSH


func _is_other_modal_open() -> bool:
	if _dialogue_open or is_modal_open():
		return true
	var p: Node = get_parent()
	if p == null:
		return _modal_blocking
	for modal_name: String in [
		"TitleMenu",
		"PauseMenu",
		"JournalModal",
		"PuhflixOverlay",
		"SalonWardrobeModal",
		"MinigamesModal",
		"GreenhouseGardenModal",
		"PostboxModal",
		"AlbumModal",
		"CalendarModal",
		"PhotoModeOverlay",
		"SwampMasterModal",
		"DragonCastleModal",
		"WanderingTraderModal",
	]:
		var ctrl: Control = p.get_node_or_null(modal_name) as Control
		if ctrl != null and ctrl.visible:
			return true
	return false


func _queue_or_play_cutscene(cutscene_id: String) -> void:
	if FluffSystem.seen_cutscenes.has(cutscene_id):
		return
	if _is_other_modal_open():
		_pending_cutscene_id = cutscene_id
	else:
		play_cutscene(cutscene_id)


func _try_flush_pending_cutscene() -> void:
	if _pending_cutscene_id.is_empty() or _is_other_modal_open():
		return
	var cid: String = _pending_cutscene_id
	_pending_cutscene_id = ""
	if not FluffSystem.seen_cutscenes.has(cid):
		call_deferred("play_cutscene", cid)


func _on_crown_changed(progress_pct: int, _is_gold: bool) -> void:
	if progress_pct >= 100 and not FluffSystem.seen_cutscenes.has(CUTSCENE_CORONATION):
		_queue_or_play_cutscene(CUTSCENE_CORONATION)


func _on_vn_choice_made(episode_id: String, _choice_id: String, _trait_id: String) -> void:
	if episode_id == "ep11_otsi_head_epilogue" and not FluffSystem.seen_cutscenes.has(CUTSCENE_OTSI_EPILOGUE):
		_queue_or_play_cutscene(CUTSCENE_OTSI_EPILOGUE)


func _on_story_arc_changed(current_arc: int, completed_arc: int) -> void:
	if completed_arc <= 0:
		return
	AudioSystem.play_celebrate_chord()
	var kicker: String = DataRegistry.loc("ARC_COMPLETE_BADGE_%d" % completed_arc)
	var title: String = ""
	if current_arc >= 6:
		title = DataRegistry.loc("ARC_UNLOCK_BANNER_6" if current_arc == 6 else "ARC_UNLOCK_FINALE")
	elif current_arc == 5:
		title = DataRegistry.loc("ARC_UNLOCK_FINALE")
	else:
		title = DataRegistry.loc("ARC_UNLOCK_BANNER_%d" % current_arc)
	show_chapter_banner(kicker, title, 5.4)

	if completed_arc == 3 and current_arc == 4 and not FluffSystem.seen_cutscenes.has(CUTSCENE_MARSH):
		_queue_or_play_cutscene(CUTSCENE_MARSH)
	elif (
		completed_arc == 6
		and FluffSystem.crown_progress >= FluffSystem.GOLD_CROWN_THRESHOLD
		and not FluffSystem.seen_cutscenes.has(CUTSCENE_CORONATION)
	):
		_queue_or_play_cutscene(CUTSCENE_CORONATION)


func _on_dialogue_closed() -> void:
	_dialogue_open = false
	_try_flush_pending_cutscene()


func _on_ui_modal_changed(is_blocking: bool) -> void:
	_modal_blocking = is_blocking
	if not is_blocking:
		_try_flush_pending_cutscene()


func play_cutscene(cutscene_id: String = CUTSCENE_MARSH) -> void:
	match cutscene_id:
		CUTSCENE_ORIGIN:
			_active_cutscene_id = CUTSCENE_ORIGIN
		CUTSCENE_CORONATION:
			_active_cutscene_id = CUTSCENE_CORONATION
		CUTSCENE_OTSI_EPILOGUE:
			_active_cutscene_id = CUTSCENE_OTSI_EPILOGUE
		_:
			_active_cutscene_id = CUTSCENE_MARSH
	FluffSystem.mark_cutscene_seen(_active_cutscene_id)
	_slide_idx = 0
	_slide_timer = 0.0
	var is_illustrated: bool = _is_illustrated_cutscene()
	if _canvas != null:
		_canvas.visible = not is_illustrated
	if _origin_canvas != null:
		_origin_canvas.visible = is_illustrated
		if is_illustrated:
			var slide_deck: Array[Dictionary] = ORIGIN_SLIDES
			if _active_cutscene_id == CUTSCENE_CORONATION:
				slide_deck = CORONATION_SLIDES
			elif _active_cutscene_id == CUTSCENE_OTSI_EPILOGUE:
				slide_deck = OTSI_EPILOGUE_SLIDES
			_origin_canvas.set_cutscene(_active_cutscene_id, slide_deck, _active_duration())
	_modal_root.visible = true
	_sync_slide(true)
	call_deferred("_sync_modal_scale")
	match _active_cutscene_id:
		CUTSCENE_ORIGIN:
			AudioSystem.play_celebrate_chord()
		CUTSCENE_CORONATION:
			AudioSystem.play_coronation_fanfare()
		CUTSCENE_OTSI_EPILOGUE:
			AudioSystem.play_celebrate_chord()
		_:
			AudioSystem.play_chirp("mint_popuh")
	PopuhovoTheme.sync_modal_lock(get_parent())


func set_slide_for_preview(idx: int, prime_sec: float = 1.75) -> void:
	var slides: Array[Dictionary] = _active_slides()
	if slides.is_empty():
		return
	var clamped: int = clampi(idx, 0, slides.size() - 1)
	if _origin_canvas != null:
		_origin_canvas.prev_slide_idx = -1
	_slide_idx = clamped
	_slide_timer = clampf(prime_sec, 0.0, _active_duration() * 0.65)
	_sync_slide(true)
	var steps: int = maxi(1, int(ceilf(maxf(0.0, prime_sec) / 0.05)))
	var step_dt: float = maxf(0.0, prime_sec) / float(steps)
	if _is_illustrated_cutscene():
		if _origin_canvas != null:
			for _i: int in range(steps):
				_origin_canvas.step_animation(step_dt)
			_origin_canvas.fade_alpha = 0.0
			_origin_canvas.queue_redraw()
	else:
		if _canvas != null:
			for _i: int in range(steps):
				_canvas.step_animation(step_dt)
			_canvas.trans_fx = 0.0
			_canvas.queue_redraw()
	if _prog_bar != null:
		_prog_bar.value = clampf((_slide_timer / _active_duration()) * 100.0, 0.0, 100.0)


func _sync_slide(immediate: bool = false) -> void:
	var slides: Array[Dictionary] = _active_slides()
	if slides.is_empty():
		return
	_slide_idx = clampi(_slide_idx, 0, slides.size() - 1)
	var spec: Dictionary = slides[_slide_idx]
	var header_text: String = DataRegistry.loc("CUTSCENE_MARSH_HEADER")
	match _active_cutscene_id:
		CUTSCENE_ORIGIN:
			header_text = DataRegistry.loc("CUTSCENE_ORIGIN_HEADER")
		CUTSCENE_CORONATION:
			header_text = DataRegistry.loc("CUTSCENE_CORONATION_BADGE")
		CUTSCENE_OTSI_EPILOGUE:
			header_text = "★ Эпилог Замка Драконов"
		_:
			header_text = DataRegistry.loc("CUTSCENE_MARSH_HEADER")

	if _is_illustrated_cutscene():
		if _origin_canvas != null:
			_origin_canvas.slide_idx = _slide_idx
			_origin_canvas.on_slide_entered(immediate)
			_origin_canvas.queue_redraw()
	else:
		if _canvas != null:
			_canvas.slide_idx = _slide_idx
			_canvas.on_slide_entered(immediate)
			_canvas.queue_redraw()

	var slide_title: String = str(spec.get("title", ""))
	if slide_title.is_empty():
		slide_title = DataRegistry.loc(str(spec.get("title_key", "")))
	var slide_body: String = str(spec.get("body", ""))
	if slide_body.is_empty():
		slide_body = DataRegistry.loc(str(spec.get("body_key", "")))

	if _header_lbl != null:
		_header_lbl.text = "%s — %s" % [header_text, slide_title]
	if _caption_lbl != null:
		_caption_lbl.text = slide_body
	if _dots_lbl != null:
		var dots := ""
		for i: int in range(slides.size()):
			dots += ("● " if i == _slide_idx else "○ ")
		_dots_lbl.text = "%s (%d / %d)" % [dots.strip_edges(), _slide_idx + 1, slides.size()]
	if _prev_btn != null:
		_prev_btn.disabled = (_slide_idx <= 0)
	if _next_btn != null:
		_next_btn.text = DataRegistry.loc("CUTSCENE_BTN_FINISH" if _slide_idx >= slides.size() - 1 else "CUTSCENE_BTN_NEXT")
	call_deferred("_sync_modal_scale")


func _prev_slide() -> void:
	if _slide_idx > 0:
		if _origin_canvas != null:
			_origin_canvas.prev_slide_idx = _slide_idx
		_slide_idx -= 1
		_slide_timer = 0.0
		_sync_slide(false)


func _next_slide() -> void:
	var slides: Array[Dictionary] = _active_slides()
	if _slide_idx < slides.size() - 1:
		if _origin_canvas != null:
			_origin_canvas.prev_slide_idx = _slide_idx
		_slide_idx += 1
		_slide_timer = 0.0
		AudioSystem.play_page_turn()
		_sync_slide(false)
	else:
		_close_cutscene()


func _close_cutscene() -> void:
	if not is_modal_open():
		return
	var finished_id: String = _active_cutscene_id
	_modal_root.visible = false
	PopuhovoTheme.sync_modal_lock(get_parent())
	if finished_id == CUTSCENE_OTSI_EPILOGUE and not FluffSystem.otsi_head_epilogue_done:
		FluffSystem.complete_otsi_head_epilogue()
	cutscene_finished.emit(finished_id)
	EventBus.story_cutscene_finished.emit(finished_id)


func _process(delta: float) -> void:
	if _banner_panel != null and _banner_panel.visible:
		_banner_timer -= delta
		if _banner_timer <= 0.45 and _banner_timer > 0.0:
			_banner_panel.modulate.a = clampf(_banner_timer / 0.45, 0.0, 1.0)
		elif _banner_timer <= 0.0:
			_banner_panel.visible = false

	if is_modal_open():
		var dur: float = _active_duration()
		match _active_cutscene_id:
			CUTSCENE_ORIGIN, CUTSCENE_CORONATION, CUTSCENE_OTSI_EPILOGUE:
				if _origin_canvas != null:
					_origin_canvas.step_animation(delta)
					_origin_canvas.queue_redraw()
			_:
				if _canvas != null:
					_canvas.step_animation(delta)
					_canvas.queue_redraw()

		_slide_timer += delta
		if _prog_bar != null:
			_prog_bar.value = clampf((_slide_timer / dur) * 100.0, 0.0, 100.0)
		if _slide_timer >= dur:
			_slide_timer = 0.0
			var slides: Array[Dictionary] = _active_slides()
			if _slide_idx < slides.size() - 1:
				if _origin_canvas != null:
					_origin_canvas.prev_slide_idx = _slide_idx
				_slide_idx += 1
				AudioSystem.play_page_turn()
				_sync_slide(false)


func _unhandled_input(event: InputEvent) -> void:
	if not is_modal_open():
		return
	if event.is_action_pressed("toggle_pause") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close_cutscene()
	elif event.is_action_pressed("interact") or event.is_action_pressed("puff") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_next_slide()
	elif event.is_action_pressed("move_left"):
		get_viewport().set_input_as_handled()
		_prev_slide()
	elif event.is_action_pressed("move_right"):
		get_viewport().set_input_as_handled()
		_next_slide()
