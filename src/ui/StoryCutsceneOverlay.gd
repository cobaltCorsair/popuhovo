class_name StoryCutsceneOverlay
extends Control

## Chapter transition banner + multi-mode storybook cutscene player:
## - "popuhovo_origin": 5 illustrated fairy-tale paintings with Ken Burns pan/zoom,
##   crossfades, atmospheric sparks/mist & narration introducing the world of Popuhovo.
## - "magic_marshes_legend": 4 animated 16-bit pixel-art scenes for Chapter IV.
## - "royal_coronation": 3 illustrated Grand Finale paintings with Ken Burns pan/zoom,
##   golden pollen/snowflake/aurora particles, and Royal Harp Fanfare.

const CUTSCENE_MARSH := "magic_marshes_legend"
const CUTSCENE_ORIGIN := "popuhovo_origin"
const CUTSCENE_CORONATION := "royal_coronation"
const CUTSCENE_OTSI_EPILOGUE := "otsi_head_epilogue"

const SLIDE_DURATION_MARSH := 7.5
const SLIDE_DURATION_ORIGIN := 9.5
const SLIDE_DURATION_CORONATION := 10.0
const SLIDE_DURATION_OTSI_EPILOGUE := 9.5

const OTSI_EPILOGUE_IMAGE := "res://assets/original/cutscenes/otsi_head_epilogue.png"
const OTSI_EPILOGUE_FALLBACK_IMAGE := "res://assets/original/cutscenes/coronation_1.png"

const MARSH_SLIDES := [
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
		"mood": "gold",
		"zoom_from": 1.04,
		"zoom_to": 1.13,
		"pan_from": Vector2(-10.0, 4.0),
		"pan_to": Vector2(10.0, -6.0),
	},
	{
		"title_key": "CUTSCENE_ORIGIN_S1_TITLE",
		"body_key": "CUTSCENE_ORIGIN_S1_BODY",
		"image": "res://assets/original/cutscenes/origin_1.png",
		"mood": "meadow",
		"zoom_from": 1.03,
		"zoom_to": 1.12,
		"pan_from": Vector2(12.0, 2.0),
		"pan_to": Vector2(-12.0, -4.0),
	},
	{
		"title_key": "CUTSCENE_ORIGIN_S2_TITLE",
		"body_key": "CUTSCENE_ORIGIN_S2_BODY",
		"image": "res://assets/original/cutscenes/origin_2.png",
		"mood": "gloom",
		"zoom_from": 1.11,
		"zoom_to": 1.03,
		"pan_from": Vector2(-8.0, -6.0),
		"pan_to": Vector2(10.0, 4.0),
	},
	{
		"title_key": "CUTSCENE_ORIGIN_S3_TITLE",
		"body_key": "CUTSCENE_ORIGIN_S3_BODY",
		"image": "res://assets/original/cutscenes/origin_3.png",
		"mood": "dusk",
		"zoom_from": 1.04,
		"zoom_to": 1.12,
		"pan_from": Vector2(8.0, 4.0),
		"pan_to": Vector2(-8.0, -4.0),
	},
	{
		"title_key": "CUTSCENE_ORIGIN_S4_TITLE",
		"body_key": "CUTSCENE_ORIGIN_S4_BODY",
		"image": "res://assets/original/cutscenes/origin_4.png",
		"mood": "dawn",
		"zoom_from": 1.03,
		"zoom_to": 1.13,
		"pan_from": Vector2(0.0, 8.0),
		"pan_to": Vector2(0.0, -6.0),
	},
]

const CORONATION_SLIDES: Array[Dictionary] = [
	{
		"title_key": "CORONATION_SLIDE_0_TITLE",
		"body_key": "CORONATION_SLIDE_0_TEXT",
		"image": "res://assets/original/cutscenes/coronation_0.png",
		"mood": "coronation_gold",
		"zoom_from": 1.03,
		"zoom_to": 1.12,
		"pan_from": Vector2(-8.0, 6.0),
		"pan_to": Vector2(8.0, -5.0),
	},
	{
		"title_key": "CORONATION_SLIDE_1_TITLE",
		"body_key": "CORONATION_SLIDE_1_TEXT",
		"image": "res://assets/original/cutscenes/coronation_1.png",
		"mood": "coronation_snow",
		"zoom_from": 1.00,
		"zoom_to": 1.05,
		"pan_from": Vector2(2.0, 28.0),
		"pan_to": Vector2(-2.0, 32.0),
	},
	{
		"title_key": "CORONATION_SLIDE_2_TITLE",
		"body_key": "CORONATION_SLIDE_2_TEXT",
		"image": "res://assets/original/cutscenes/coronation_2.png",
		"mood": "coronation_aurora",
		"zoom_from": 1.12,
		"zoom_to": 1.03,
		"pan_from": Vector2(0.0, -6.0),
		"pan_to": Vector2(0.0, 5.0),
	},
]

const OTSI_EPILOGUE_SLIDES: Array[Dictionary] = [
	{
		"title": "Королевские гости без приглашения",
		"body": "После коронации и свершения судьбы Попухово Королевский попушок и Снежинка сами прилетели в Замок Драконов — без единого уговора.",
		"image": OTSI_EPILOGUE_IMAGE,
		"fallback_image": OTSI_EPILOGUE_FALLBACK_IMAGE,
		"mood": "coronation_gold",
		"zoom_from": 1.03,
		"zoom_to": 1.11,
		"pan_from": Vector2(-10.0, 6.0),
		"pan_to": Vector2(8.0, -4.0),
	},
	{
		"title": "Самый тёплый королевский трон",
		"body": "Два тёплых пушистых комочка мягко опустились прямо на макушку Оци. Дракон замер, боясь даже чихнуть, а Ларн тихо улыбнулся над раскрытой летописью.",
		"image": OTSI_EPILOGUE_IMAGE,
		"fallback_image": OTSI_EPILOGUE_FALLBACK_IMAGE,
		"mood": "coronation_snow",
		"zoom_from": 1.06,
		"zoom_to": 1.14,
		"pan_from": Vector2(8.0, -6.0),
		"pan_to": Vector2(-6.0, 4.0),
	},
	{
		"title": "Двойной королевский уют",
		"body": "«Значит, я всё-таки заслужил самое главное сокровище!» — прошептал Оци. Отныне в Замке Драконов навсегда царит двойной королевский уют.",
		"image": OTSI_EPILOGUE_IMAGE,
		"fallback_image": OTSI_EPILOGUE_FALLBACK_IMAGE,
		"mood": "coronation_aurora",
		"zoom_from": 1.12,
		"zoom_to": 1.03,
		"pan_from": Vector2(0.0, -5.0),
		"pan_to": Vector2(0.0, 5.0),
	},
]


class OriginStoryCanvas extends Control:
	var slide_idx: int = 0
	var slide_t: float = 0.0
	var t: float = 0.0
	var fade_alpha: float = 0.0
	var prev_slide_idx: int = -1
	var _slides: Array[Dictionary] = []
	var _slide_duration: float = SLIDE_DURATION_ORIGIN
	var _textures: Array[Texture2D] = []
	var _texture_cache: Dictionary = {}

	func _init() -> void:
		clip_contents = true
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		set_slides(ORIGIN_SLIDES, SLIDE_DURATION_ORIGIN)

	func set_slides(slides: Array[Dictionary], slide_dur: float) -> void:
		_slides = slides
		_slide_duration = maxf(1.0, slide_dur)
		_textures.clear()
		for s: Dictionary in _slides:
			var path: String = str(s.get("image", ""))
			var fallback_path: String = str(s.get("fallback_image", ""))
			var resolved_path: String = path
			if resolved_path.is_empty() or not ResourceLoader.exists(resolved_path):
				if not fallback_path.is_empty() and ResourceLoader.exists(fallback_path):
					resolved_path = fallback_path
			var tex: Texture2D = null
			if not resolved_path.is_empty():
				if _texture_cache.has(resolved_path):
					tex = _texture_cache[resolved_path] as Texture2D
				elif ResourceLoader.exists(resolved_path):
					tex = load(resolved_path) as Texture2D
					_texture_cache[resolved_path] = tex
			_textures.append(tex)
		slide_idx = 0
		prev_slide_idx = -1
		fade_alpha = 0.0
		slide_t = 0.0

	func _draw_fitted_ken_burns(tex: Texture2D, idx: int, norm_prog: float, alpha: float) -> void:
		if tex == null or alpha <= 0.01 or idx < 0 or idx >= _slides.size():
			return
		var w := size.x
		var h := size.y
		var spec: Dictionary = _slides[idx]
		var z := lerpf(float(spec.get("zoom_from", 1.04)), float(spec.get("zoom_to", 1.12)), norm_prog)
		var pan := (spec.get("pan_from", Vector2.ZERO) as Vector2).lerp(spec.get("pan_to", Vector2.ZERO) as Vector2, norm_prog)
		var tw := float(tex.get_width())
		var th := float(tex.get_height())
		var cover := maxf(w / maxf(1.0, tw), h / maxf(1.0, th))
		var dw := tw * cover * z
		var dh := th * cover * z
		var dx := clampf((w - dw) * 0.5 + pan.x, w - dw, 0.0)
		var dy := clampf((h - dh) * 0.5 + pan.y, h - dh, 0.0)
		draw_texture_rect(tex, Rect2(dx, dy, dw, dh), false, Color(1.0, 1.0, 1.0, alpha))

	func _draw_glint(pos: Vector2, r: float, col: Color) -> void:
		draw_line(pos + Vector2(-r, 0.0), pos + Vector2(r, 0.0), col, 1.3)
		draw_line(pos + Vector2(0.0, -r), pos + Vector2(0.0, r), col, 1.3)

	func _draw() -> void:
		var s := size
		if s.x <= 4.0 or s.y <= 4.0 or _slides.is_empty():
			return
		var w := s.x
		var h := s.y
		draw_rect(Rect2(0, 0, w, h), Color(0.08, 0.06, 0.05, 1.0))

		var clamped_idx := clampi(slide_idx, 0, _slides.size() - 1)
		var norm_p := clampf(slide_t / maxf(1.0, _slide_duration), 0.0, 1.0)
		if prev_slide_idx >= 0 and prev_slide_idx < _textures.size() and fade_alpha > 0.01:
			_draw_fitted_ken_burns(_textures[prev_slide_idx], prev_slide_idx, 1.0, fade_alpha)
		if clamped_idx >= 0 and clamped_idx < _textures.size():
			_draw_fitted_ken_burns(_textures[clamped_idx], clamped_idx, norm_p, 1.0 - fade_alpha * 0.65)

		# Subtle storybook painterly vignette around outer frame
		draw_rect(Rect2(0, 0, w, 16), Color(0.06, 0.04, 0.03, 0.34))
		draw_rect(Rect2(0, h - 18, w, 18), Color(0.06, 0.04, 0.03, 0.38))
		draw_rect(Rect2(0, 0, 14, h), Color(0.06, 0.04, 0.03, 0.28))
		draw_rect(Rect2(w - 14, 0, 14, h), Color(0.06, 0.04, 0.03, 0.28))

		var mood: String = str(_slides[clamped_idx].get("mood", "gold"))
		if mood == "gloom" or mood == "dusk":
			for m_i in range(3):
				var my := h * (0.58 + float(m_i) * 0.12) + sin(t * 0.7 + float(m_i)) * 5.0
				draw_rect(Rect2(0, my, w, 14.0), Color(0.28, 0.22, 0.36, 0.10))
			for j in range(12):
				var wx := fmod(float(j * 83) + t * 9.0 + sin(t * 0.9 + float(j)) * 16.0, w)
				var wy := h * 0.20 + fmod(float(j * 47), h * 0.65) + cos(t * 1.1 + float(j)) * 9.0
				var p := 0.3 + 0.7 * absf(sin(t * 2.1 + float(j) * 1.3))
				draw_circle(Vector2(wx, wy), 4.0, Color(0.62, 0.96, 0.84, 0.16 * p))
				draw_circle(Vector2(wx, wy), 1.6, Color(0.86, 1.0, 0.90, 0.65 * p))
		elif mood == "coronation_gold":
			# Radiant golden pollen motes, crown glints, and drifting blossom petals
			for k in range(22):
				var fx := fmod(float(k * 67) + t * (12.0 + float(k % 3) * 3.0) + sin(t * 0.8 + float(k)) * 10.0, w)
				var fy := fmod(float(k * 49) - t * (10.0 + float(k % 3) * 2.5) + h * 6.0, h)
				var p := 0.35 + 0.65 * absf(sin(t * 2.5 + float(k) * 1.15))
				draw_circle(Vector2(fx, fy), 4.6, Color(1.0, 0.88, 0.40, 0.20 * p))
				_draw_glint(Vector2(fx, fy), 2.4 + 1.2 * p, Color(1.0, 0.96, 0.76, 0.86 * p))
			for p_i in range(9):
				var px := fmod(float(p_i * 89) + t * 18.0 + sin(t * 1.4 + float(p_i)) * 14.0, w)
				var py := fmod(float(p_i * 41) + t * (14.0 + float(p_i % 2) * 5.0), h)
				var drift := sin(t * 2.3 + float(p_i)) * 2.0
				draw_circle(Vector2(px, py), 2.6, Color(1.0, 0.74, 0.82, 0.72))
				draw_circle(Vector2(px + 2.0, py + drift * 0.4), 1.8, Color(1.0, 0.86, 0.90, 0.62))
		elif mood == "coronation_snow":
			# Gentle shimmering frost snowflakes + warm golden sparks
			for sf_i in range(18):
				var sx := fmod(float(sf_i * 61) + t * 11.0 + sin(t * 1.1 + float(sf_i)) * 12.0, w)
				var sy := fmod(float(sf_i * 37) + t * (16.0 + float(sf_i % 3) * 5.0), h)
				var pulse := 0.45 + 0.55 * absf(sin(t * 2.2 + float(sf_i) * 1.3))
				draw_circle(Vector2(sx, sy), 3.6, Color(0.76, 0.93, 1.0, 0.16 * pulse))
				_draw_glint(Vector2(sx, sy), 2.6, Color(0.94, 0.99, 1.0, 0.85 * pulse))
			for g_i in range(12):
				var gx := fmod(float(g_i * 79) + t * 9.0, w)
				var gy := fmod(float(g_i * 53) - t * 11.0 + h * 5.0, h)
				var gp := 0.35 + 0.65 * absf(sin(t * 2.8 + float(g_i)))
				draw_circle(Vector2(gx, gy), 3.5, Color(1.0, 0.86, 0.42, 0.22 * gp))
				draw_circle(Vector2(gx, gy), 1.4, Color(1.0, 0.96, 0.78, 0.88 * gp))
		elif mood == "coronation_aurora":
			# Soft translucent aurora waves across upper sky + warm banquet fireflies
			for r_idx in range(2):
				var base_y := h * (0.11 + float(r_idx) * 0.08)
				var pts := PackedVector2Array()
				for step in range(10):
					var fx := w * (0.06 + float(step) * 0.098)
					var fy := base_y + sin(t * 0.85 + float(step) * 0.65 + float(r_idx) * 1.8) * 9.0
					pts.append(Vector2(fx, fy))
				for step in range(9, -1, -1):
					var fx := w * (0.06 + float(step) * 0.098)
					var fy := base_y + 14.0 + sin(t * 0.85 + float(step) * 0.65 + float(r_idx) * 1.8) * 7.0
					pts.append(Vector2(fx, fy))
				var col := Color(0.32, 0.95, 0.82, 0.10) if r_idx == 0 else Color(0.68, 0.56, 1.0, 0.09)
				draw_polygon(pts, PackedColorArray([col]))
			for f_i in range(18):
				var fx := fmod(float(f_i * 73) + sin(t * 0.85 + float(f_i)) * 22.0 + t * 6.0, w)
				var fy := h * 0.28 + fmod(float(f_i * 41), h * 0.62) + cos(t * 1.15 + float(f_i)) * 10.0
				var fp := 0.35 + 0.65 * absf(sin(t * 2.3 + float(f_i) * 1.5))
				draw_circle(Vector2(fx, fy), 4.8, Color(1.0, 0.86, 0.36, 0.22 * fp))
				draw_circle(Vector2(fx, fy), 1.6, Color(1.0, 0.97, 0.78, 0.90 * fp))
		else:
			for k in range(18):
				var fx := fmod(float(k * 71) + t * (10.0 + float(k % 3) * 3.0), w)
				var fy := fmod(float(k * 53) - t * (8.0 + float(k % 2) * 3.0) + h * 4.0, h)
				var p := 0.35 + 0.65 * absf(sin(t * 2.4 + float(k) * 1.1))
				draw_circle(Vector2(fx, fy), 4.2, Color(1.0, 0.88, 0.44, 0.18 * p))
				draw_circle(Vector2(fx, fy), 1.5, Color(1.0, 0.96, 0.76, 0.85 * p))


class MarshCutsceneCanvas extends Control:
	var slide_idx: int = 0
	var t: float = 0.0
	var trans_fx: float = 0.0

	var l0_sky: Texture2D
	var l1_peaks: Texture2D
	var l2_clouds: Texture2D
	var l3_hills: Texture2D
	var l4_trees: Texture2D
	var l5_ground: Texture2D
	var l6_canopy: Texture2D

	var tex_arch: Texture2D
	var tex_heart: Texture2D
	var tex_reeds: Texture2D
	var tex_mush: Texture2D
	var tex_cloudberry: Texture2D

	var anim_baby: Dictionary = {}
	var anim_gold: Dictionary = {}
	var anim_mint: Dictionary = {}
	var tex_moth: Array[Texture2D] = []
	var tex_dragonfly: Array[Texture2D] = []

	func _init() -> void:
		clip_contents = true
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		var pm := "res://assets/original/parallax_marsh/"
		l0_sky = load("%slayer_0_sky.png" % pm)
		l1_peaks = load("%slayer_1_peaks.png" % pm)
		l2_clouds = load("%slayer_2_clouds.png" % pm)
		l3_hills = load("%slayer_3_hills.png" % pm)
		l4_trees = load("%slayer_4_trees.png" % pm)
		l5_ground = load("%slayer_5_ground.png" % pm)
		l6_canopy = load("%slayer_6_canopy.png" % pm)

		var gd := "res://assets/placeholder/glade_nest/"
		tex_arch = load("%svillage/landmark_marsh_arch.png" % gd)
		tex_heart = load("%svillage/prop_marsh_heart.png" % gd)
		tex_reeds = load("%sbushes/bush_bog_cotton_reeds.png" % gd)
		tex_mush = load("%sbushes/bush_bog_mushrooms.png" % gd)
		tex_cloudberry = load("%sbushes/bush_cloudberry_full.png" % gd)

		var pfx := "res://assets/original/puhflix/"
		anim_baby = _load_anim_set(pfx, "player_baby")
		anim_gold = _load_anim_set(pfx, "player_gold")
		anim_mint = _load_anim_set(pfx, "mint_popuh")

		var wl := "res://assets/original/wildlife/"
		tex_moth = [load("%smoth_luna_0.png" % wl), load("%smoth_luna_1.png" % wl)]
		tex_dragonfly = [load("%sdragonfly_0.png" % wl), load("%sdragonfly_1.png" % wl)]

	func _load_anim_set(dir: String, sp: String) -> Dictionary:
		var fly_frames: Array[Texture2D] = [
			load("%sanim_%s_fly_0.png" % [dir, sp]),
			load("%sanim_%s_fly_1.png" % [dir, sp]),
			load("%sanim_%s_fly_2.png" % [dir, sp]),
		]
		return {
			"idle": load("%sanim_%s_idle.png" % [dir, sp]),
			"blink": load("%sanim_%s_blink.png" % [dir, sp]),
			"talk": load("%sanim_%s_talk.png" % [dir, sp]),
			"sway": load("%sanim_%s_sway.png" % [dir, sp]),
			"fly": fly_frames,
		}

	func _pick_fly_tex(anim: Dictionary, clock: float, flap_hz: float = 5.6) -> Texture2D:
		var frames: Array[Texture2D] = anim.get("fly", [])
		if frames.is_empty():
			return anim.get("idle", null)
		var seq: Array[int] = [0, 1, 2, 1]
		return frames[seq[int(floor(clock * flap_hz)) % 4]]

	func _pick_calm_tex(anim: Dictionary, clock: float, talking: bool = false, blink_offset: float = 0.0) -> Texture2D:
		var cyc := fmod(clock + blink_offset, 3.3)
		if cyc < 0.17:
			return anim.get("blink", anim.get("idle", null))
		if talking:
			return anim.get("talk", anim.get("idle", null)) if fmod(clock * 2.4, 1.0) < 0.52 else anim.get("idle", null)
		return anim.get("sway", anim.get("idle", null)) if fmod(clock + blink_offset, 2.4) > 1.2 else anim.get("idle", null)

	func _draw_tiled(tex: Texture2D, w: float, h: float, scroll_x: float, tint: Color = Color.WHITE) -> void:
		if tex == null:
			return
		var aspect := w / 384.0
		var scaled_w := 384.0 * aspect
		var scaled_h := 216.0 * aspect
		var y_off := (h - scaled_h) * 0.5
		var shift := fmod(scroll_x, scaled_w)
		if shift > 0.0:
			shift -= scaled_w
		for k in range(3):
			var dx := shift + float(k) * scaled_w
			if dx + scaled_w >= -4.0 and dx <= w + 4.0:
				draw_texture_rect(tex, Rect2(dx, y_off, scaled_w, scaled_h), false, tint)

	func _draw_spr(tex: Texture2D, center: Vector2, scale_vec: Vector2, flip_x: bool = false, col: Color = Color.WHITE) -> void:
		if tex == null:
			return
		var sx := -scale_vec.x if flip_x else scale_vec.x
		var sy := scale_vec.y
		var tw := float(tex.get_width())
		var th := float(tex.get_height())
		draw_set_transform(Vector2(roundf(center.x), roundf(center.y)), 0.0, Vector2(sx, sy))
		draw_texture_rect(tex, Rect2(-tw * 0.5, -th * 0.5, tw, th), false, col)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _draw() -> void:
		var s := size
		if s.x <= 4.0 or s.y <= 4.0:
			return
		var w := s.x
		var h := s.y

		var pan := t * (14.0 if slide_idx == 0 else (20.0 if slide_idx == 3 else 7.0))
		_draw_tiled(l0_sky, w, h, -pan * 0.05)
		_draw_tiled(l1_peaks, w, h, -pan * 0.14)
		_draw_tiled(l2_clouds, w, h, -pan * 0.28)
		_draw_tiled(l3_hills, w, h, -pan * 0.48)
		_draw_tiled(l4_trees, w, h, -pan * 0.72)
		_draw_tiled(l5_ground, w, h, -pan * 1.0)

		if slide_idx == 0:
			_draw_scene_horizon(w, h)
		elif slide_idx == 1:
			_draw_scene_wisps(w, h)
		elif slide_idx == 2:
			_draw_scene_willow_heart(w, h)
		else:
			_draw_scene_flight_gate(w, h)

		_draw_tiled(l6_canopy, w, h, -pan * 1.25, Color(0.95, 1.0, 0.96, 0.92))

		for m_i in range(4):
			var my := h * (0.62 + float(m_i) * 0.08) + sin(t * 0.8 + float(m_i)) * 4.0
			draw_rect(Rect2(0, my, w, 10.0), Color(0.58, 0.96, 0.84, 0.08))

		for w_i in range(14):
			var wx := fmod(float(w_i * 71) + t * 14.0 + sin(t * 1.1 + float(w_i)) * 18.0, w)
			var wy := h * 0.24 + fmod(float(w_i * 43), h * 0.56) + cos(t * 1.4 + float(w_i)) * 10.0
			var pulse := 0.35 + 0.65 * absf(sin(t * 2.3 + float(w_i) * 1.4))
			draw_circle(Vector2(wx, wy), 5.0, Color(0.56, 1.0, 0.84, 0.22 * pulse))
			draw_rect(Rect2(roundf(wx) - 1.0, roundf(wy) - 1.0, 2.5, 2.5), Color(0.90, 1.0, 0.88, pulse))

		if trans_fx > 0.0:
			draw_rect(Rect2(0, 0, w, h), Color(0.64, 0.98, 0.86, trans_fx * 0.35))

	func _draw_scene_horizon(w: float, h: float) -> void:
		_draw_spr(tex_reeds, Vector2(w * 0.20, h * 0.78), Vector2(1.4, 1.4))
		_draw_spr(tex_reeds, Vector2(w * 0.80, h * 0.78), Vector2(1.4, 1.4), true)
		var mint_tex := _pick_fly_tex(anim_mint, t, 4.6)
		var mx := w * 0.50 + sin(t * 0.9) * 34.0
		var my := h * 0.46 + cos(t * 1.7) * 9.0
		_draw_spr(mint_tex, Vector2(mx, my), Vector2(1.15, 1.15), cos(t * 0.9) < 0.0)
		var m_tex := tex_moth[int(t * 4.0) % tex_moth.size()]
		_draw_spr(m_tex, Vector2(w * 0.32 + cos(t * 1.3) * 18.0, h * 0.34 + sin(t * 1.8) * 8.0), Vector2(1.3, 1.3), false)

	func _draw_scene_wisps(w: float, h: float) -> void:
		_draw_spr(tex_cloudberry, Vector2(w * 0.22, h * 0.76), Vector2(1.45, 1.45))
		_draw_spr(tex_mush, Vector2(w * 0.78, h * 0.78), Vector2(1.5, 1.5))
		_draw_spr(tex_reeds, Vector2(w * 0.50, h * 0.80), Vector2(1.4, 1.4))
		var df_x := w * 0.50 + sin(t * 1.2) * (w * 0.26)
		var df_y := h * 0.56 + cos(t * 2.2) * 10.0
		var df_tex := tex_dragonfly[int(t * 8.0) % tex_dragonfly.size()]
		_draw_spr(df_tex, Vector2(df_x, df_y), Vector2(1.45, 1.45), cos(t * 1.2) < 0.0)
		for l_i in range(2):
			var lx := w * (0.28 + float(l_i) * 0.44) + cos(t * 1.4 + float(l_i) * 2.0) * 22.0
			var ly := h * 0.38 + sin(t * 1.9 + float(l_i)) * 12.0
			var moth_tex := tex_moth[int(t * 4.5 + float(l_i)) % tex_moth.size()]
			_draw_spr(moth_tex, Vector2(lx, ly), Vector2(1.5, 1.5), sin(t * 1.4 + float(l_i) * 2.0) > 0.0)

	func _draw_scene_willow_heart(w: float, h: float) -> void:
		_draw_spr(tex_mush, Vector2(w * 0.32, h * 0.79), Vector2(1.3, 1.3))
		_draw_spr(tex_reeds, Vector2(w * 0.72, h * 0.79), Vector2(1.3, 1.3))
		var pulse := 0.55 + 0.45 * sin(t * 2.4)
		draw_circle(Vector2(w * 0.52, h * 0.58), 32.0 + pulse * 8.0, Color(0.52, 1.0, 0.82, 0.16 * pulse))
		_draw_spr(tex_heart, Vector2(w * 0.52, h * 0.62), Vector2(1.55, 1.55))

		var hero_anim := anim_gold if FluffSystem.is_gold_crown() else anim_baby
		var h_tex := _pick_calm_tex(hero_anim, t, true, 0.2)
		var breath := 1.0 + 0.025 * sin(t * 2.6)
		_draw_spr(h_tex, Vector2(w * 0.26, h * 0.74), Vector2(1.35 * breath, 1.35 * (2.0 - breath)), false)

	func _draw_scene_flight_gate(w: float, h: float) -> void:
		draw_circle(Vector2(w * 0.74, h * 0.60), 34.0 + sin(t * 3.0) * 5.0, Color(0.56, 1.0, 0.86, 0.18))
		_draw_spr(tex_arch, Vector2(w * 0.74, h * 0.64), Vector2(1.45, 1.45))
		_draw_spr(tex_cloudberry, Vector2(w * 0.18, h * 0.78), Vector2(1.35, 1.35))

		var hero_anim := anim_gold if FluffSystem.is_gold_crown() else anim_baby
		var prog := fmod(t * 0.28, 1.0)
		var px := lerpf(w * 0.16, w * 0.72, prog)
		var py := h * 0.56 - sin(prog * PI) * 24.0
		var fly_tex := _pick_fly_tex(hero_anim, t, 6.2)
		_draw_spr(fly_tex, Vector2(px, py), Vector2(1.32, 1.32), false)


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
	_banner_kicker.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_banner_kicker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_banner_kicker)

	_banner_title = PopuhovoTheme.make_label("", 22, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_CENTER, true)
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
	badge.add_child(_header_lbl)

	var screen_box := PanelContainer.new()
	screen_box.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 12))
	vbox.add_child(screen_box)

	_canvas = MarshCutsceneCanvas.new()
	_canvas.custom_minimum_size = Vector2(620, 290)
	screen_box.add_child(_canvas)

	_origin_canvas = OriginStoryCanvas.new()
	_origin_canvas.custom_minimum_size = Vector2(624, 316)
	_origin_canvas.visible = false
	screen_box.add_child(_origin_canvas)

	_prog_bar = ProgressBar.new()
	_prog_bar.custom_minimum_size = Vector2(0, 8)
	_prog_bar.max_value = 100.0
	_prog_bar.show_percentage = false
	var bar_styles := PopuhovoTheme.make_bar_styles("ui_bar_crown.png")
	_prog_bar.add_theme_stylebox_override("background", bar_styles["bg"])
	_prog_bar.add_theme_stylebox_override("fill", bar_styles["fill"])
	vbox.add_child(_prog_bar)

	_caption_lbl = PopuhovoTheme.make_label("", 18, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER)
	_caption_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_caption_lbl.add_theme_constant_override("line_spacing", 2)
	_caption_lbl.custom_minimum_size = Vector2(640, 108)
	vbox.add_child(_caption_lbl)

	_dots_lbl = PopuhovoTheme.make_label("", 15, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false, true)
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

	var close_btn := PopuhovoTheme.make_button(DataRegistry.loc("CUTSCENE_BTN_CLOSE"), "", 17, Vector2(178, 48), 30)
	close_btn.pressed.connect(_close_cutscene)
	btns.add_child(close_btn)


func _sync_modal_scale() -> void:
	if _frame == null or not is_modal_open():
		return
	var vp := get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	_frame.reset_size()
	var need := _frame.get_combined_minimum_size()
	need.x = maxf(need.x, 732.0)
	var s := clampf(minf((vp.x - 32.0) / need.x, (vp.y - 24.0) / maxf(1.0, need.y)), 0.50, 1.0)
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


func _active_slides() -> Array:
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
	var p := get_parent()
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
		var ctrl := p.get_node_or_null(modal_name) as Control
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
	var cid := _pending_cutscene_id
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
	_banner_kicker.text = DataRegistry.loc("ARC_COMPLETE_BADGE_%d" % completed_arc)
	if current_arc >= 6:
		_banner_title.text = DataRegistry.loc("ARC_UNLOCK_BANNER_6" if current_arc == 6 else "ARC_UNLOCK_FINALE")
	elif current_arc == 5:
		_banner_title.text = DataRegistry.loc("ARC_UNLOCK_FINALE")
	else:
		_banner_title.text = DataRegistry.loc("ARC_UNLOCK_BANNER_%d" % current_arc)
	_banner_panel.visible = true
	_banner_panel.modulate.a = 0.0
	_banner_timer = 5.4
	var tw := create_tween()
	tw.tween_property(_banner_panel, "modulate:a", 1.0, 0.25)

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
	var is_illustrated := _is_illustrated_cutscene()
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
			_origin_canvas.set_slides(slide_deck, _active_duration())
	_modal_root.visible = true
	_sync_slide()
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


func _sync_slide() -> void:
	var slides := _active_slides()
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
			_origin_canvas.slide_t = 0.0
			_origin_canvas.fade_alpha = 1.0 if _origin_canvas.prev_slide_idx >= 0 else 0.0
			_origin_canvas.queue_redraw()
	else:
		if _canvas != null:
			_canvas.slide_idx = _slide_idx
			_canvas.trans_fx = 1.0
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
		for i in range(slides.size()):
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
		_sync_slide()


func _next_slide() -> void:
	var slides := _active_slides()
	if _slide_idx < slides.size() - 1:
		if _origin_canvas != null:
			_origin_canvas.prev_slide_idx = _slide_idx
		_slide_idx += 1
		_slide_timer = 0.0
		AudioSystem.play_page_turn()
		_sync_slide()
	else:
		_close_cutscene()


func _close_cutscene() -> void:
	if not is_modal_open():
		return
	var finished_id := _active_cutscene_id
	_modal_root.visible = false
	PopuhovoTheme.sync_modal_lock(get_parent())
	if finished_id == CUTSCENE_OTSI_EPILOGUE and not FluffSystem.otsi_head_epilogue_done:
		FluffSystem.complete_otsi_head_epilogue()
	EventBus.story_cutscene_finished.emit(finished_id)


func _process(delta: float) -> void:
	if _banner_panel != null and _banner_panel.visible:
		_banner_timer -= delta
		if _banner_timer <= 0.45 and _banner_timer > 0.0:
			_banner_panel.modulate.a = clampf(_banner_timer / 0.45, 0.0, 1.0)
		elif _banner_timer <= 0.0:
			_banner_panel.visible = false

	if is_modal_open():
		var dur := _active_duration()
		match _active_cutscene_id:
			CUTSCENE_ORIGIN, CUTSCENE_CORONATION, CUTSCENE_OTSI_EPILOGUE:
				if _origin_canvas != null:
					_origin_canvas.t += delta
					_origin_canvas.slide_t += delta
					_origin_canvas.fade_alpha = maxf(0.0, _origin_canvas.fade_alpha - delta * 1.8)
					_origin_canvas.queue_redraw()
			_:
				if _canvas != null:
					_canvas.t += delta
					_canvas.trans_fx = maxf(0.0, _canvas.trans_fx - delta * 2.2)
					_canvas.queue_redraw()

		_slide_timer += delta
		if _prog_bar != null:
			_prog_bar.value = clampf((_slide_timer / dur) * 100.0, 0.0, 100.0)
		if _slide_timer >= dur:
			_slide_timer = 0.0
			var slides := _active_slides()
			if _slide_idx < slides.size() - 1:
				if _origin_canvas != null:
					_origin_canvas.prev_slide_idx = _slide_idx
				_slide_idx += 1
				AudioSystem.play_page_turn()
				_sync_slide()


func _unhandled_input(event: InputEvent) -> void:
	if not is_modal_open():
		return
	if event.is_action_pressed("toggle_pause"):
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
