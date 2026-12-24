class_name PuhflixOverlay
extends Control

## Animated Magic Mirror «Пухфликс» modal with 5 live 16-bit pixel-art broadcasts,
## an ornate carved oak-and-gold Magic Mirror bezel, HiDPI Cyrillic broadcast plaques,
## jeweled pixel note particles, and interactive mirror-glass click magic.

const MIRROR_FRAME_SIZE := Vector2(588.0, 318.0)
const MIRROR_SCREEN_POS := Vector2(24.0, 24.0)
const MIRROR_SCREEN_SIZE := Vector2(540.0, 270.0)

const PATH_MIRROR_FRAME := "res://assets/original/puhflix/puhflix_mirror_frame.png"
const PATH_NOTE_SPRITES: Array[String] = [
	"res://assets/original/ui/puhraoke_note_0.png",
	"res://assets/original/ui/puhraoke_note_1.png",
	"res://assets/original/ui/puhraoke_note_2.png",
	"res://assets/original/ui/puhraoke_note_3.png",
]

const TEX_OTSI_ANIM: Texture2D = preload("res://assets/original/sprites/species/otsi_anim_sheet.png")
const TEX_LARN_ANIM: Texture2D = preload("res://assets/original/sprites/species/larn_anim_sheet.png")
const TEX_SWAMP_SHEET: Texture2D = preload("res://assets/original/sprites/species/swamp_master_48x64.png")

const CHANNELS: Array[Dictionary] = [
	{
		"title_key": "PUHFLIX_CH0_TITLE",
		"desc_key": "DLG_PUHFLIX_1",
		"pill_label": "1 · Балет",
	},
	{
		"title_key": "PUHFLIX_CH1_TITLE",
		"desc_key": "DLG_PUHFLIX_2",
		"pill_label": "2 · Новости",
	},
	{
		"title_key": "PUHFLIX_CH2_TITLE",
		"desc_key": "DLG_PUHFLIX_3",
		"pill_label": "3 · Пухраоке",
	},
	{
		"title_key": "PUHFLIX_CH3_TITLE",
		"desc_key": "DLG_PUHFLIX_4",
		"pill_label": "4 · Пекарня",
	},
	{
		"title_key": "PUHFLIX_CH4_TITLE",
		"desc_key": "DLG_PUHFLIX_5",
		"pill_label": "5 · Звездопад",
	},
]


# ==============================================================================
# SHARED 16-BIT SAFE TEXTURE LOADER & CARVED WALNUT-AND-GOLD PLAQUE HELPERS
# ==============================================================================

class PuhflixArt extends RefCounted:
	static var _tex_cache: Dictionary = {}

	static func load_texture_safe(path: String, fallback_tex: Texture2D = null, expect_size: Vector2i = Vector2i.ZERO) -> Texture2D:
		if path.is_empty():
			return fallback_tex
		if _tex_cache.has(path):
			var cached_tex: Texture2D = _tex_cache.get(path, null) as Texture2D
			if cached_tex != null:
				return cached_tex
		var result: Texture2D = null
		if ResourceLoader.exists(path):
			var loaded: Resource = ResourceLoader.load(path)
			if loaded is Texture2D:
				var tex: Texture2D = loaded as Texture2D
				if expect_size == Vector2i.ZERO or (tex.get_width() == expect_size.x and tex.get_height() == expect_size.y):
					result = tex
		if result == null:
			var abs_path: String = ProjectSettings.globalize_path(path)
			if FileAccess.file_exists(abs_path):
				var img := Image.new()
				if img.load(abs_path) == OK and not img.is_empty():
					result = ImageTexture.create_from_image(img)
		if result == null and ResourceLoader.exists(path):
			var loaded_fb: Resource = ResourceLoader.load(path)
			if loaded_fb is Texture2D:
				result = loaded_fb as Texture2D
		if result != null:
			_tex_cache[path] = result
			return result
		return fallback_tex

	static func draw_walnut_plaque(
		ci: CanvasItem,
		rect: Rect2,
		fill_col: Color = Color(0.165, 0.090, 0.052, 0.90),
		gold_col: Color = Color(0.865, 0.678, 0.282, 0.96),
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
		# Soft drop shadow
		ci.draw_rect(Rect2(x, y + 2.0, rw, rh), Color(0.05, 0.025, 0.02, 0.42 * a))
		# Carved walnut body fill
		ci.draw_rect(r, Color(fill_col.r, fill_col.g, fill_col.b, fill_col.a * a))
		# Top warm sheen & bottom bevel shade
		ci.draw_rect(Rect2(x + 3.0, y + 3.0, maxf(1.0, rw - 6.0), 2.0), Color(1.0, 0.93, 0.74, 0.16 * a))
		ci.draw_rect(Rect2(x + 3.0, y + rh - 5.0, maxf(1.0, rw - 6.0), 2.0), Color(0.04, 0.02, 0.02, 0.28 * a))
		# 2px dark walnut outer border + 1px inner gold trim
		ci.draw_rect(r, Color(0.231, 0.118, 0.052, 0.98 * a), false, 2.0)
		ci.draw_rect(
			Rect2(x + 2.0, y + 2.0, maxf(2.0, rw - 4.0), maxf(2.0, rh - 4.0)),
			Color(gold_col.r, gold_col.g, gold_col.b, gold_col.a * a),
			false,
			1.0
		)
		# 4 corner gold studs with 1px shadow
		var stud_col := Color(
			minf(1.0, gold_col.r + 0.14),
			minf(1.0, gold_col.g + 0.14),
			minf(1.0, gold_col.b + 0.12),
			0.98 * a
		)
		var stud_sh := Color(0.14, 0.07, 0.03, 0.75 * a)
		for cp: Vector2 in [
			Vector2(x + 4.0, y + 4.0),
			Vector2(x + rw - 6.0, y + 4.0),
			Vector2(x + 4.0, y + rh - 6.0),
			Vector2(x + rw - 6.0, y + rh - 6.0),
		]:
			ci.draw_rect(Rect2(cp.x + 1.0, cp.y + 1.0, 2.0, 2.0), stud_sh)
			ci.draw_rect(Rect2(cp.x, cp.y, 2.0, 2.0), stud_col)

	static func draw_walnut_ribbon(
		ci: CanvasItem,
		w: float,
		h: float,
		ribbon_h: float,
		fill_col: Color,
		gold_col: Color
	) -> void:
		if ci == null or w < 16.0 or ribbon_h < 12.0:
			return
		var y0: float = floorf(h - ribbon_h)
		# Subtle upper shadow cast onto the broadcast scene
		ci.draw_rect(Rect2(0.0, y0 - 3.0, w, 3.0), Color(0.04, 0.02, 0.03, 0.34))
		# Main walnut ribbon body
		ci.draw_rect(Rect2(0.0, y0, w, ribbon_h), fill_col)
		# Inner top sheen and bottom shadow band
		ci.draw_rect(Rect2(0.0, y0 + 3.0, w, 2.0), Color(1.0, 0.93, 0.74, 0.12))
		ci.draw_rect(Rect2(0.0, h - 3.0, w, 3.0), Color(0.04, 0.02, 0.02, 0.36))
		# 2px dark walnut molding + 1.5px burnished gold rail along top edge
		ci.draw_rect(Rect2(0.0, y0 - 1.0, w, 2.0), Color(0.231, 0.118, 0.052, 0.98))
		ci.draw_rect(Rect2(0.0, y0 + 1.0, w, 1.5), gold_col)
		# End corner gold studs so the ribbon integrates cleanly with the mirror bezel
		var stud_col := Color(
			minf(1.0, gold_col.r + 0.14),
			minf(1.0, gold_col.g + 0.14),
			minf(1.0, gold_col.b + 0.12),
			0.95
		)
		for cp: Vector2 in [
			Vector2(4.0, y0 + 4.0),
			Vector2(w - 6.0, y0 + 4.0),
			Vector2(4.0, h - 6.0),
			Vector2(w - 6.0, h - 6.0),
		]:
			ci.draw_rect(Rect2(cp.x, cp.y, 2.0, 2.0), stud_col)

	static func draw_crisp_text(
		ci: CanvasItem,
		font: Font,
		pos: Vector2,
		txt: String,
		fsz: int,
		col: Color,
		align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT,
		max_w: float = -1.0
	) -> void:
		if ci == null or font == null or txt.is_empty():
			return
		var px: float = roundf(pos.x)
		var py: float = roundf(pos.y)
		var sh_a: float = clampf(col.a * 0.85, 0.0, 0.88)
		ci.draw_string(font, Vector2(px + 1.0, py + 1.0), txt, align, max_w, fsz, Color(0.05, 0.025, 0.03, sh_a))
		ci.draw_string(font, Vector2(px, py), txt, align, max_w, fsz, col)


# ==============================================================================
# PIXEL-ART 16-BIT BROADCAST STAGE CANVAS (TEXTURE_FILTER_NEAREST)
# ==============================================================================

class PuhflixScreenCanvas extends Control:
	signal mirror_tapped(local_pos: Vector2)

	var channel: int = 0
	var t: float = 0.0
	var switch_fx: float = 0.0

	var bg_ballet: Texture2D
	var bg_pond: Texture2D
	var bg_puhraoke: Texture2D
	var bg_kitchen: Texture2D
	var bg_cosmos: Texture2D

	var anim_snezhik: Dictionary = {}
	var anim_baby: Dictionary = {}
	var anim_gold: Dictionary = {}
	var anim_royal: Dictionary = {}
	var anim_mint: Dictionary = {}

	var tex_otsi_sheet: Texture2D
	var tex_larn_sheet: Texture2D
	var tex_swamp_sheet: Texture2D
	var tex_gnezdyuh_idle: Texture2D
	var tex_gnezdyuh_blink: Texture2D
	var tex_gnezdyuh_talk: Texture2D
	var tex_berry_pie: Texture2D
	var tex_notes: Array[Texture2D] = []

	var tex_but_swallow: Array[Texture2D] = []
	var tex_but_blue: Array[Texture2D] = []
	var tex_moth: Array[Texture2D] = []
	var tex_dragonfly: Array[Texture2D] = []
	var tex_bullfinch: Array[Texture2D] = []
	var tex_seed: Texture2D

	var _magic_particles: Array[Dictionary] = []
	var _magic_ripples: Array[Dictionary] = []
	var _rng := RandomNumberGenerator.new()

	func _init() -> void:
		clip_contents = true
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_rng.randomize()

		var pfx := "res://assets/original/puhflix/"
		var bg_sz := Vector2i(270, 135)
		bg_ballet = PuhflixArt.load_texture_safe("%sbg_ballet.png" % pfx, null, bg_sz)
		bg_pond = PuhflixArt.load_texture_safe("%sbg_pond.png" % pfx, null, bg_sz)
		bg_puhraoke = PuhflixArt.load_texture_safe("%sbg_puhraoke.png" % pfx, null, bg_sz)
		bg_kitchen = PuhflixArt.load_texture_safe("%sbg_kitchen.png" % pfx, null, bg_sz)
		bg_cosmos = PuhflixArt.load_texture_safe("%sbg_cosmos.png" % pfx, null, bg_sz)

		anim_snezhik = _load_anim_set(pfx, "snezhik")
		anim_baby = _load_anim_set(pfx, "player_baby")
		anim_gold = _load_anim_set(pfx, "player_gold")
		anim_royal = _load_anim_set(pfx, "royal_popuh")
		anim_mint = _load_anim_set(pfx, "mint_popuh")

		tex_otsi_sheet = TEX_OTSI_ANIM
		tex_larn_sheet = TEX_LARN_ANIM
		tex_swamp_sheet = TEX_SWAMP_SHEET

		var ui_dir := "res://assets/original/ui/"
		tex_gnezdyuh_idle = PuhflixArt.load_texture_safe("%sportrait_gnezdyuh.png" % ui_dir)
		tex_gnezdyuh_blink = PuhflixArt.load_texture_safe("%sportrait_gnezdyuh_blink.png" % ui_dir)
		tex_gnezdyuh_talk = PuhflixArt.load_texture_safe("%sportrait_gnezdyuh_talk.png" % ui_dir)
		tex_berry_pie = PuhflixArt.load_texture_safe("res://assets/original/icons/dish_berry_pie.png")

		tex_notes.clear()
		for note_path: String in PATH_NOTE_SPRITES:
			var ntex: Texture2D = PuhflixArt.load_texture_safe(note_path)
			if ntex != null:
				tex_notes.append(ntex)

		var wl := "res://assets/original/wildlife/"
		tex_but_swallow = [
			PuhflixArt.load_texture_safe("%sbutterfly_swallowtail_0.png" % wl),
			PuhflixArt.load_texture_safe("%sbutterfly_swallowtail_1.png" % wl),
			PuhflixArt.load_texture_safe("%sbutterfly_swallowtail_2.png" % wl),
		]
		tex_but_blue = [
			PuhflixArt.load_texture_safe("%sbutterfly_blue_0.png" % wl),
			PuhflixArt.load_texture_safe("%sbutterfly_blue_1.png" % wl),
			PuhflixArt.load_texture_safe("%sbutterfly_blue_2.png" % wl),
		]
		tex_moth = [
			PuhflixArt.load_texture_safe("%smoth_luna_0.png" % wl),
			PuhflixArt.load_texture_safe("%smoth_luna_1.png" % wl),
		]
		tex_dragonfly = [
			PuhflixArt.load_texture_safe("%sdragonfly_0.png" % wl),
			PuhflixArt.load_texture_safe("%sdragonfly_1.png" % wl),
		]
		tex_bullfinch = [
			PuhflixArt.load_texture_safe("%sbird_bullfinch_fly0.png" % wl),
			PuhflixArt.load_texture_safe("%sbird_bullfinch_fly1.png" % wl),
		]
		tex_seed = PuhflixArt.load_texture_safe("%sdandelion_seed.png" % wl)

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
				accept_event()
				spawn_magic_burst(mb.position)
				mirror_tapped.emit(mb.position)

	func spawn_magic_burst(origin: Vector2) -> void:
		var palette: Array[Color] = _get_channel_magic_palette()
		_magic_ripples.append({
			"pos": origin,
			"age": 0.0,
			"dur": 0.62,
			"col": palette[0],
		})
		var count: int = 16
		for i in range(count):
			var ang: float = (TAU * float(i) / float(count)) + _rng.randf_range(-0.22, 0.22)
			var spd: float = _rng.randf_range(26.0, 88.0)
			var kind: String = "star"
			if i % 4 == 0:
				kind = "heart"
			elif (channel == 0 or channel == 2) and i % 5 == 1 and not tex_notes.is_empty():
				kind = "note"
			elif i % 3 == 2:
				kind = "spark"
			var col: Color = palette[i % palette.size()]
			_magic_particles.append({
				"pos": origin + Vector2(_rng.randf_range(-4.0, 4.0), _rng.randf_range(-4.0, 4.0)),
				"vel": Vector2(cos(ang) * spd, sin(ang) * spd - _rng.randf_range(16.0, 34.0)),
				"age": 0.0,
				"dur": _rng.randf_range(0.68, 1.18),
				"kind": kind,
				"col": col,
				"note_idx": i % maxi(1, tex_notes.size()),
				"phase": _rng.randf_range(0.0, TAU),
				"scale": _rng.randf_range(0.85, 1.25),
			})
		while _magic_particles.size() > 72:
			_magic_particles.pop_front()
		while _magic_ripples.size() > 6:
			_magic_ripples.pop_front()

	func _get_channel_magic_palette() -> Array[Color]:
		match channel:
			0:
				return [
					Color(0.56, 0.96, 1.0, 1.0),
					Color(1.0, 0.92, 0.56, 1.0),
					Color(0.86, 0.72, 1.0, 1.0),
					Color(1.0, 0.76, 0.88, 1.0),
				]
			1:
				return [
					Color(1.0, 0.90, 0.44, 1.0),
					Color(0.54, 0.96, 0.82, 1.0),
					Color(1.0, 0.68, 0.80, 1.0),
					Color(0.98, 0.98, 0.82, 1.0),
				]
			2:
				return [
					Color(1.0, 0.88, 0.38, 1.0),
					Color(1.0, 0.62, 0.84, 1.0),
					Color(0.58, 0.94, 1.0, 1.0),
					Color(0.68, 1.0, 0.78, 1.0),
				]
			3:
				return [
					Color(1.0, 0.84, 0.38, 1.0),
					Color(1.0, 0.64, 0.46, 1.0),
					Color(1.0, 0.72, 0.82, 1.0),
					Color(1.0, 0.96, 0.74, 1.0),
				]
			_:
				return [
					Color(0.52, 0.98, 0.88, 1.0),
					Color(0.82, 0.66, 1.0, 1.0),
					Color(1.0, 0.92, 0.50, 1.0),
					Color(0.94, 0.98, 1.0, 1.0),
				]

	func step_fx(delta: float) -> void:
		t += delta
		switch_fx = maxf(0.0, switch_fx - delta * 2.2)

		var keep_p: Array[Dictionary] = []
		for p: Dictionary in _magic_particles:
			var age: float = float(p.get("age", 0.0)) + delta
			var dur: float = float(p.get("dur", 1.0))
			if age < dur:
				var vel: Vector2 = p.get("vel", Vector2.ZERO) as Vector2
				var pos: Vector2 = p.get("pos", Vector2.ZERO) as Vector2
				vel *= pow(0.18, delta)
				vel.y -= 20.0 * delta
				pos += vel * delta
				p["age"] = age
				p["vel"] = vel
				p["pos"] = pos
				keep_p.append(p)
		_magic_particles = keep_p

		var keep_r: Array[Dictionary] = []
		for rp: Dictionary in _magic_ripples:
			var age: float = float(rp.get("age", 0.0)) + delta
			var dur: float = float(rp.get("dur", 0.6))
			if age < dur:
				rp["age"] = age
				keep_r.append(rp)
		_magic_ripples = keep_r

	func refresh_coronated_sprites() -> void:
		tex_otsi_sheet = TEX_OTSI_ANIM
		tex_larn_sheet = TEX_LARN_ANIM
		queue_redraw()

	func _load_anim_set(dir: String, sp: String) -> Dictionary:
		var fly_frames: Array[Texture2D] = [
			PuhflixArt.load_texture_safe("%sanim_%s_fly_0.png" % [dir, sp]),
			PuhflixArt.load_texture_safe("%sanim_%s_fly_1.png" % [dir, sp]),
			PuhflixArt.load_texture_safe("%sanim_%s_fly_2.png" % [dir, sp]),
		]
		return {
			"idle": PuhflixArt.load_texture_safe("%sanim_%s_idle.png" % [dir, sp]),
			"blink": PuhflixArt.load_texture_safe("%sanim_%s_blink.png" % [dir, sp]),
			"talk": PuhflixArt.load_texture_safe("%sanim_%s_talk.png" % [dir, sp]),
			"sway": PuhflixArt.load_texture_safe("%sanim_%s_sway.png" % [dir, sp]),
			"fly": fly_frames,
		}

	func _pick_fly_tex(anim: Dictionary, clock: float, flap_hz: float = 5.6) -> Texture2D:
		var frames_var: Variant = anim.get("fly", [])
		var idle_tex: Texture2D = anim.get("idle", null) as Texture2D
		if not (frames_var is Array):
			return idle_tex
		var frames: Array = frames_var as Array
		if frames.is_empty():
			return idle_tex
		var seq: Array[int] = [0, 1, 2, 1]
		var idx: int = seq[int(floor(clock * flap_hz)) % 4]
		if idx >= 0 and idx < frames.size():
			var picked: Texture2D = frames[idx] as Texture2D
			if picked != null:
				return picked
		return idle_tex

	func _pick_calm_tex(anim: Dictionary, clock: float, talking: bool = false, blink_offset: float = 0.0) -> Texture2D:
		var idle_tex: Texture2D = anim.get("idle", null) as Texture2D
		var cyc: float = fmod(clock + blink_offset, 3.3)
		if cyc < 0.17:
			var blink_tex: Texture2D = anim.get("blink", idle_tex) as Texture2D
			return blink_tex if blink_tex != null else idle_tex
		if talking:
			if fmod(clock * 2.6, 1.0) < 0.52:
				var talk_tex: Texture2D = anim.get("talk", idle_tex) as Texture2D
				return talk_tex if talk_tex != null else idle_tex
			return idle_tex
		if fmod(clock + blink_offset, 2.4) > 1.2:
			var sway_tex: Texture2D = anim.get("sway", idle_tex) as Texture2D
			return sway_tex if sway_tex != null else idle_tex
		return idle_tex

	func _smoothstep01(x: float) -> float:
		var c: float = clampf(x, 0.0, 1.0)
		return c * c * (3.0 - 2.0 * c)

	func _draw() -> void:
		var s: Vector2 = size
		if s.x <= 4.0 or s.y <= 4.0:
			return
		var w: float = s.x
		var h: float = s.y

		match channel:
			0:
				_draw_channel_ballet(w, h)
			1:
				_draw_channel_pond(w, h)
			2:
				_draw_channel_puhraoke(w, h)
			3:
				_draw_channel_kitchen(w, h)
			4:
				_draw_channel_cosmos(w, h)
			_:
				_draw_channel_ballet(w, h)

		_draw_interactive_magic()
		_draw_mirror_polish(w, h)

	func _draw_channel_ballet(w: float, h: float) -> void:
		if bg_ballet != null:
			draw_texture_rect(bg_ballet, Rect2(0.0, 0.0, w, h), false)
		else:
			draw_rect(Rect2(0.0, 0.0, w, h), Color(0.11, 0.16, 0.30, 1.0))

		# Subtle aurora ribbons swaying across the night sky
		for r_idx in range(2):
			var base_y: float = h * (0.14 + float(r_idx) * 0.09)
			var pts := PackedVector2Array()
			for step in range(9):
				var fx: float = w * (0.12 + float(step) * 0.095)
				var fy: float = base_y + sin(t * 0.9 + float(step) * 0.7 + float(r_idx) * 1.6) * 9.0
				pts.append(Vector2(fx, fy))
			for step in range(8, -1, -1):
				var fx: float = w * (0.12 + float(step) * 0.095)
				var fy: float = base_y + 12.0 + sin(t * 0.9 + float(step) * 0.7 + float(r_idx) * 1.6) * 7.0
				pts.append(Vector2(fx, fy))
			var col: Color = Color(0.30, 0.94, 0.82, 0.11) if r_idx == 0 else Color(0.72, 0.54, 0.98, 0.10)
			draw_polygon(pts, PackedColorArray([col]))

		# Warm pulsing lantern halos on left & right frosted boughs
		var lantern_flicker: float = 0.84 + 0.16 * sin(t * 3.8)
		for l_pos: Vector2 in [
			Vector2(w * 0.055, h * 0.19),
			Vector2(w * 0.125, h * 0.16),
			Vector2(w * 0.205, h * 0.12),
			Vector2(w * 0.795, h * 0.12),
			Vector2(w * 0.875, h * 0.16),
			Vector2(w * 0.945, h * 0.19),
		]:
			draw_circle(l_pos, 15.0 * lantern_flicker, Color(1.0, 0.78, 0.32, 0.12 * lantern_flicker))

		# Twinkling 4-point sky stars
		for st_i in range(8):
			var sx: float = w * (0.24 + float((st_i * 37) % 52) * 0.01)
			var sy: float = h * (0.07 + float((st_i * 23) % 24) * 0.01)
			var pulse: float = 0.35 + 0.65 * absf(sin(t * 2.1 + float(st_i) * 1.3))
			_draw_sparkle_star(Vector2(sx, sy), 2.5 + 1.5 * pulse, Color(0.92, 0.97, 1.0, 0.80 * pulse))

		# Distant background Snezhik gliding gracefully across the aurora sky
		var bg_theta: float = t * 0.85
		var bg_x: float = w * 0.50 + sin(bg_theta) * (w * 0.28)
		var bg_y: float = h * 0.27 + cos(bg_theta * 2.0) * 9.0
		var bg_tex: Texture2D = _pick_fly_tex(anim_snezhik, t + 0.3, 4.8)
		_draw_spr_ex(bg_tex, Vector2(bg_x, bg_y), Vector2(0.82, 0.82), cos(bg_theta) < 0.0, Color(0.88, 0.95, 1.0, 0.92))

		# Continuous 10-second aerial duet flight -> smooth landing -> cozy encore -> smooth takeoff
		var phase: float = fmod(t, 10.0)
		var ground_blend: float = 0.0
		if phase >= 5.0 and phase < 6.2:
			ground_blend = _smoothstep01((phase - 5.0) / 1.2)
		elif phase >= 6.2 and phase < 8.8:
			ground_blend = 1.0
		elif phase >= 8.8:
			ground_blend = 1.0 - _smoothstep01((phase - 8.8) / 1.2)

		var flight_theta: float = (phase / 10.0) * TAU
		var sn_air := Vector2(
			w * 0.36 + sin(flight_theta) * (w * 0.14),
			h * 0.44 + sin(flight_theta * 2.0) * 11.0
		)
		var bb_air := Vector2(
			w * 0.64 - sin(flight_theta) * (w * 0.14),
			h * 0.46 - sin(flight_theta * 2.0) * 11.0
		)
		var sn_ice := Vector2(w * 0.37, h * 0.72)
		var bb_ice := Vector2(w * 0.63, h * 0.73)

		var sn_pos: Vector2 = sn_air.lerp(sn_ice, ground_blend)
		var bb_pos: Vector2 = bb_air.lerp(bb_ice, ground_blend)
		var airborne: bool = ground_blend < 0.85

		var sn_vx: float = cos(flight_theta)
		var bb_vx: float = -cos(flight_theta)
		var sn_flip: bool = sn_vx < 0.0 if ground_blend < 0.45 else false
		var bb_flip: bool = bb_vx < 0.0 if ground_blend < 0.45 else true

		var sn_alt: float = maxf(0.0, sn_ice.y - sn_pos.y)
		var bb_alt: float = maxf(0.0, bb_ice.y - bb_pos.y)

		var sn_breath: float = 1.0 + 0.025 * sin(t * 2.4)
		var bb_breath: float = 1.0 + 0.025 * cos(t * 2.4)
		var sn_scale := Vector2(1.42 * sn_breath, 1.42 * (2.0 - sn_breath))
		var bb_scale := Vector2(1.28 * bb_breath, 1.28 * (2.0 - bb_breath))

		# Theater spotlight beams tracking lead dancers smoothly
		_draw_spotlight(Vector2(w * 0.22, 12.0), Vector2(sn_pos.x, sn_ice.y + 10.0), 34.0, Color(0.84, 0.95, 1.0, 0.10))
		_draw_spotlight(Vector2(w * 0.78, 12.0), Vector2(bb_pos.x, bb_ice.y + 10.0), 30.0, Color(1.0, 0.92, 0.68, 0.10))

		# Expanding icy landing rings after smooth touchdown
		if phase >= 5.9 and phase <= 7.2:
			var ring_p: float = clampf((phase - 5.9) / 1.0, 0.0, 1.0)
			var ra: float = (1.0 - ring_p) * 0.72
			_draw_ellipse_ring(Vector2(sn_ice.x, sn_ice.y + 22.0), 14.0 + ring_p * 26.0, 4.0 + ring_p * 7.0, Color(0.82, 0.96, 1.0, ra))
			_draw_ellipse_ring(Vector2(bb_ice.x, bb_ice.y + 20.0), 12.0 + ring_p * 24.0, 4.0 + ring_p * 6.0, Color(0.82, 0.96, 1.0, ra))

		# Ground shadows + ice reflections directly below each dancer's floor projection
		var sn_ref_alpha: float = clampf(0.26 - sn_alt * 0.0025, 0.07, 0.26)
		var bb_ref_alpha: float = clampf(0.24 - bb_alt * 0.0025, 0.07, 0.24)
		_draw_ground_shadow(Vector2(sn_pos.x, sn_ice.y + 22.0), maxf(10.0, 22.0 - sn_alt * 0.14), 5.0, sn_ref_alpha)
		_draw_ground_shadow(Vector2(bb_pos.x, bb_ice.y + 20.0), maxf(9.0, 20.0 - bb_alt * 0.14), 4.5, bb_ref_alpha)

		var baby_anim: Dictionary = anim_gold if FluffSystem.is_gold_crown() else anim_baby
		var encore_smile: bool = ground_blend > 0.85
		var sn_tex: Texture2D = _pick_fly_tex(anim_snezhik, t, 5.8) if airborne else _pick_calm_tex(anim_snezhik, t, encore_smile, 0.0)
		var bb_tex: Texture2D = _pick_fly_tex(baby_anim, t + 0.18, 5.8) if airborne else _pick_calm_tex(baby_anim, t, encore_smile, 1.1)

		_draw_spr_ex(sn_tex, Vector2(sn_pos.x, sn_ice.y + 30.0 + sn_alt * 0.12), Vector2(sn_scale.x, sn_scale.y * 0.42), sn_flip, Color(0.75, 0.92, 1.0, sn_ref_alpha), true)
		_draw_spr_ex(bb_tex, Vector2(bb_pos.x, bb_ice.y + 28.0 + bb_alt * 0.12), Vector2(bb_scale.x, bb_scale.y * 0.42), bb_flip, Color(0.75, 0.92, 1.0, bb_ref_alpha), true)

		# Foreground ballet dancers
		if sn_pos.y <= bb_pos.y:
			_draw_spr_ex(sn_tex, sn_pos, sn_scale, sn_flip, Color.WHITE)
			_draw_spr_ex(bb_tex, bb_pos, bb_scale, bb_flip, Color.WHITE)
		else:
			_draw_spr_ex(bb_tex, bb_pos, bb_scale, bb_flip, Color.WHITE)
			_draw_spr_ex(sn_tex, sn_pos, sn_scale, sn_flip, Color.WHITE)

		# Celebratory jeweled pixel notes & crystal stars rising during encore
		if encore_smile:
			for n_i in range(4):
				var np: float = clampf((phase - 6.25 - float(n_i) * 0.28) / 1.9, 0.0, 1.0)
				if np > 0.0 and np < 1.0:
					var nx: float = (sn_pos.x if n_i % 2 == 0 else bb_pos.x) + sin(t * 2.8 + float(n_i) * 1.4) * 14.0
					var ny: float = h * 0.56 - np * 42.0
					var na: float = sin(np * PI)
					if n_i % 2 == 0 and not tex_notes.is_empty():
						var n_tex: Texture2D = tex_notes[(n_i + 1) % tex_notes.size()]
						var ns: float = 0.36 + 0.05 * sin(t * 4.5 + float(n_i))
						draw_circle(Vector2(nx, ny), 10.0, Color(0.84, 0.96, 1.0, 0.16 * na))
						_draw_spr_ex(n_tex, Vector2(nx, ny), Vector2(ns, ns), false, Color(1.0, 1.0, 1.0, na))
					else:
						_draw_pixel_star(Vector2(nx, ny), 2.0, Color(1.0, 0.94, 0.54, na))

		# 2 luna moths circling upper lanterns
		if not tex_moth.is_empty():
			for m_i in range(2):
				var cx: float = w * (0.18 if m_i == 0 else 0.82) + cos(t * 1.4 + float(m_i) * 2.1) * 18.0
				var cy: float = h * 0.24 + sin(t * 2.0 + float(m_i)) * 10.0
				var m_tex: Texture2D = tex_moth[int(t * 4.5 + float(m_i)) % tex_moth.size()]
				_draw_spr_ex(m_tex, Vector2(cx, cy), Vector2(1.4, 1.4), sin(t * 1.4 + float(m_i) * 2.1) > 0.0, Color(0.95, 1.0, 0.95, 0.94))

		# Multi-depth snowfall
		for i in range(22):
			var fx: float = fmod(float(i * 47) + t * 10.0 + sin(t + float(i)) * 7.0, w)
			var fy: float = fmod(float(i * 29) + t * (14.0 + float(i % 3) * 5.0), h)
			draw_rect(Rect2(roundf(fx), roundf(fy), 2.0, 2.0), Color(0.86, 0.95, 1.0, 0.62))
		for i in range(9):
			var fx: float = fmod(float(i * 73) + t * 15.0 + cos(t * 0.9 + float(i)) * 9.0, w)
			var fy: float = fmod(float(i * 41) + t * (21.0 + float(i % 2) * 7.0), h)
			_draw_sparkle_star(Vector2(fx, fy), 2.3, Color(0.95, 0.99, 1.0, 0.82))

	func _draw_channel_pond(w: float, h: float) -> void:
		if bg_pond != null:
			draw_texture_rect(bg_pond, Rect2(0.0, 0.0, w, h), false)
		else:
			draw_rect(Rect2(0.0, 0.0, w, h), Color(0.42, 0.68, 0.32, 1.0))

		# Animated sunlit pond shimmer bars + concentric water ripples
		for sh_i in range(9):
			var shx: float = w * (0.36 + float((sh_i * 19) % 52) * 0.01) + sin(t * 1.4 + float(sh_i)) * 8.0
			var shy: float = h * (0.58 + float(sh_i % 5) * 0.05)
			var shw: float = 10.0 + sin(t * 2.5 + float(sh_i)) * 5.0
			var sha: float = 0.22 + 0.18 * sin(t * 2.8 + float(sh_i) * 1.2)
			draw_rect(Rect2(roundf(shx), roundf(shy), roundf(shw), 2.0), Color(0.90, 1.0, 0.96, maxf(0.05, sha)))

		var ripple_spots: Array[Vector2] = [Vector2(w * 0.62, h * 0.72), Vector2(w * 0.78, h * 0.66), Vector2(w * 0.50, h * 0.76)]
		for r_i in range(ripple_spots.size()):
			var rp: float = fmod(t * 0.55 + float(r_i) * 0.34, 1.0)
			var spot: Vector2 = ripple_spots[r_i]
			_draw_ellipse_ring(spot, 6.0 + rp * 20.0, 2.0 + rp * 6.0, Color(0.86, 0.98, 1.0, (1.0 - rp) * 0.45))

		# Bullfinch flying gracefully across the upper sky
		if not tex_bullfinch.is_empty():
			var bfx: float = w - fmod(t * 34.0, w + 56.0) + 28.0
			var bfy: float = h * 0.18 + sin(t * 2.2) * 7.0
			var bf_tex: Texture2D = tex_bullfinch[int(t * 6.0) % tex_bullfinch.size()]
			_draw_spr_ex(bf_tex, Vector2(bfx, bfy), Vector2(1.5, 1.5), true, Color.WHITE)

		# Anchor (Королевский / Суетун) reporting steadily from left mossy bank
		var roy_talk: bool = fmod(t, 4.6) < 3.4
		var roy_tex: Texture2D = _pick_calm_tex(anim_royal, t, roy_talk, 0.4)
		var roy_breath: float = 1.0 + 0.025 * sin(t * 2.8)
		var roy_pos := Vector2(w * 0.21, h * 0.64)
		var roy_sq := Vector2(1.45 * roy_breath, 1.45 * (2.0 - roy_breath))
		_draw_ground_shadow(Vector2(w * 0.21, h * 0.77), 24.0, 5.5, 0.30)
		_draw_spr_ex(roy_tex, roy_pos, roy_sq, false, Color.WHITE)

		# Мятный попух flying smoothly in figure-8 glide over the pond & pink lilies
		var mp_ang: float = t * 0.95
		var mx: float = w * 0.70 + sin(mp_ang) * (w * 0.12)
		var my: float = h * 0.43 + sin(mp_ang * 2.0) * 11.0
		var mint_tex: Texture2D = _pick_fly_tex(anim_mint, t, 5.4)
		var m_alt: float = maxf(0.0, h * 0.70 - my)
		_draw_ground_shadow(Vector2(mx, h * 0.71), maxf(10.0, 20.0 - m_alt * 0.12), 4.5, 0.20)
		_draw_spr_ex(mint_tex, Vector2(mx, h * 0.75), Vector2(1.12, 0.42), cos(mp_ang) < 0.0, Color(0.75, 0.95, 1.0, 0.20), true)
		_draw_spr_ex(mint_tex, Vector2(mx, my), Vector2(1.15, 1.15), cos(mp_ang) < 0.0, Color.WHITE)

		# 2 calm butterflies gliding over water lilies
		var flap_seq: Array[int] = [0, 1, 2, 1]
		if tex_but_swallow.size() >= 3:
			var bx1: float = w * 0.56 + cos(t * 1.1) * 42.0
			var by1: float = h * 0.54 + sin(t * 2.0) * 12.0
			var f1: int = flap_seq[int(t * 3.6) % 4]
			_draw_spr_ex(tex_but_swallow[f1], Vector2(bx1, by1), Vector2(1.45, 1.45), sin(t * 1.1) > 0.0, Color.WHITE)

		if tex_but_blue.size() >= 3:
			var bx2: float = w * 0.74 + sin(t * 0.9 + 1.4) * 34.0
			var by2: float = h * 0.50 + cos(t * 1.7) * 10.0
			var f2: int = flap_seq[int(t * 3.2 + 2.0) % 4]
			_draw_spr_ex(tex_but_blue[f2], Vector2(bx2, by2), Vector2(1.4, 1.4), cos(t * 0.9 + 1.4) < 0.0, Color.WHITE)

		# Dragonfly hovering smoothly over pond
		if not tex_dragonfly.is_empty():
			var df_t: float = fmod(t, 5.2)
			var df_x: float = lerpf(w * 0.38, w * 0.84, _smoothstep01(df_t / 2.2)) if df_t < 2.2 else (w * 0.84 if df_t < 3.6 else lerpf(w * 0.84, w * 0.38, _smoothstep01((df_t - 3.6) / 1.6)))
			var df_y: float = h * 0.62 + sin(t * 4.0) * 3.0
			var df_tex: Texture2D = tex_dragonfly[int(t * 9.0) % tex_dragonfly.size()]
			_draw_spr_ex(df_tex, Vector2(df_x, df_y), Vector2(1.3, 1.3), df_t >= 3.6, Color.WHITE)

		# 8 drifting dandelion seeds
		if tex_seed != null:
			for ds_i in range(8):
				var dx: float = fmod(float(ds_i * 67) + t * (12.0 + float(ds_i % 3) * 3.0), w + 24.0) - 12.0
				var dy: float = fmod(float(ds_i * 31) + sin(t * 1.2 + float(ds_i)) * 14.0 + t * 5.0, h - 28.0)
				_draw_spr_ex(tex_seed, Vector2(dx, dy), Vector2(1.2, 1.2), false, Color(1.0, 1.0, 0.94, 0.82))

	func _draw_channel_puhraoke(w: float, h: float) -> void:
		if bg_puhraoke != null:
			draw_texture_rect(bg_puhraoke, Rect2(0.0, 0.0, w, h), false)
		else:
			draw_rect(Rect2(0.0, 0.0, w, h), Color(0.18, 0.14, 0.30, 1.0))

		var beat: float = t * 2.8

		# 3 sweeping stage spotlights synchronized with melody
		var beam_starts: Array[Vector2] = [
			Vector2(w * 0.30, 22.0),
			Vector2(w * 0.50, 16.0),
			Vector2(w * 0.70, 22.0),
		]
		var beam_xs: Array[float] = [
			w * 0.46 + sin(t * 1.2) * 48.0,
			w * 0.50 + cos(t * 1.0) * 24.0,
			w * 0.54 - sin(t * 1.2) * 48.0,
		]
		var beam_cols: Array[Color] = [
			Color(1.0, 0.84, 0.38, 0.11),
			Color(1.0, 0.64, 0.82, 0.10),
			Color(0.56, 0.88, 1.0, 0.10),
		]
		for b_i in range(3):
			_draw_spotlight(beam_starts[b_i], Vector2(beam_xs[b_i], h * 0.66), 34.0, beam_cols[b_i])

		# Lead singer (Мятный мио-тенор): calm verse singing on stage -> celebratory hovering flight during chorus
		var c_phase: float = fmod(t, 8.0)
		var hover_lift: float = 0.0
		var is_hovering: bool = false
		if c_phase >= 4.0 and c_phase <= 7.0:
			is_hovering = true
			hover_lift = sin(((c_phase - 4.0) / 3.0) * PI) * 26.0

		var sing_sway: float = sin(t * 1.8) * 9.0
		var mx: float = w * 0.50 + sing_sway
		var my: float = h * 0.52 - hover_lift
		var m_tex: Texture2D = _pick_fly_tex(anim_mint, t, 6.0) if is_hovering else _pick_calm_tex(anim_mint, t, true, 0.2)
		var m_breath: float = 1.0 + 0.03 * sin(beat * 2.0)
		var sq := Vector2(1.38 * m_breath, 1.38 * (2.0 - m_breath))

		_draw_ground_shadow(Vector2(mx, h * 0.63), maxf(10.0, 20.0 - hover_lift * 0.25), 5.0, clampf(0.32 - hover_lift * 0.005, 0.12, 0.32))
		_draw_spr_ex(m_tex, Vector2(mx, my), sq, false, Color.WHITE)

		# Expanding golden vocal sound rings
		var wave_p: float = fmod(t * 1.4, 1.0)
		draw_arc(Vector2(mx, my - 10.0), 18.0 + wave_p * 26.0, -PI * 0.85, -PI * 0.15, 16, Color(1.0, 0.90, 0.44, (1.0 - wave_p) * 0.52), 2.0)

		# Rising jeweled Popuhovo pixel note sprites (puhraoke_note_0..3.png)
		var glow_cols: Array[Color] = [
			Color(1.0, 0.62, 0.84, 0.22),
			Color(1.0, 0.88, 0.36, 0.22),
			Color(0.50, 0.96, 0.78, 0.22),
			Color(0.58, 0.82, 1.0, 0.22),
		]
		for i in range(6):
			var np: float = fmod(t * 0.38 + float(i) * 0.167, 1.0)
			var nx: float = w * 0.39 + float(i) * (w * 0.044) + sin(t * 2.2 + float(i) * 1.3) * 12.0
			var ny: float = h * 0.46 - np * (h * 0.36)
			var na: float = sin(np * PI)
			if not tex_notes.is_empty():
				var note_idx: int = i % tex_notes.size()
				var n_tex: Texture2D = tex_notes[note_idx]
				var n_scale: float = 0.40 + 0.06 * sin(beat + float(i))
				var gc: Color = glow_cols[note_idx % glow_cols.size()]
				draw_circle(Vector2(nx, ny), 10.5, Color(gc.r, gc.g, gc.b, gc.a * na))
				_draw_spr_ex(n_tex, Vector2(nx, ny), Vector2(n_scale, n_scale), false, Color(1.0, 1.0, 1.0, na * 0.96))
			else:
				_draw_pixel_star(Vector2(nx, ny), 2.0, Color(1.0, 0.90, 0.44, na))

		# Cheering Popushok audience swaying smoothly along foreground clearing
		var baby_anim: Dictionary = anim_gold if FluffSystem.is_gold_crown() else anim_baby
		var aud_x: Array[float] = [w * 0.17, w * 0.33, w * 0.82]
		var aud_ph: Array[float] = [0.0, 1.1, 2.2]
		var aud_anims: Array[Dictionary] = [anim_snezhik, baby_anim, anim_mint]
		var aud_flips: Array[bool] = [false, false, true]
		for a_idx in range(3):
			var ax: float = aud_x[a_idx]
			var ph: float = aud_ph[a_idx]
			var ay: float = h * 0.74 + sin(beat + ph) * 2.5
			var atex: Texture2D = _pick_calm_tex(aud_anims[a_idx], t, false, ph)
			_draw_ground_shadow(Vector2(ax, h * 0.83), 14.0, 4.0, 0.28)
			_draw_spr_ex(atex, Vector2(ax, ay), Vector2(0.98, 0.98), aud_flips[a_idx], Color.WHITE)
			var cp: float = fmod(t * 0.55 + ph * 0.3, 1.0)
			if cp < 0.58:
				var ca: float = sin((cp / 0.58) * PI)
				var cy: float = ay - 24.0 - cp * 22.0
				if a_idx % 2 == 0:
					_draw_pixel_star(Vector2(ax, cy), 1.8, Color(1.0, 0.88, 0.42, ca))
				else:
					_draw_pixel_heart(Vector2(ax, cy), 2.0, Color(1.0, 0.54, 0.70, ca))

		# Fireflies & luna moths
		if not tex_moth.is_empty():
			for m_i in range(2):
				var lx: float = w * (0.20 if m_i == 0 else 0.80) + cos(t * 1.4 + float(m_i) * 2.0) * 16.0
				var ly: float = h * 0.35 + sin(t * 2.0 + float(m_i)) * 8.0
				var moth_tex: Texture2D = tex_moth[int(t * 4.2 + float(m_i)) % tex_moth.size()]
				_draw_spr_ex(moth_tex, Vector2(lx, ly), Vector2(1.3, 1.3), sin(t * 1.4 + float(m_i) * 2.0) > 0.0, Color.WHITE)

		for j in range(14):
			var fx: float = fmod(float(j * 59) + sin(t * 0.9 + float(j)) * 22.0, w)
			var fy: float = h * 0.24 + fmod(float(j * 37), h * 0.54) + cos(t * 1.3 + float(j)) * 12.0
			var fa: float = 0.35 + 0.65 * absf(sin(t * 2.2 + float(j) * 1.7))
			draw_circle(Vector2(fx, fy), 4.0, Color(1.0, 0.86, 0.34, 0.20 * fa))
			draw_rect(Rect2(roundf(fx) - 1.0, roundf(fy) - 1.0, 2.0, 2.0), Color(1.0, 0.96, 0.68, fa))

	func _draw_channel_kitchen(w: float, h: float) -> void:
		if bg_kitchen != null:
			draw_texture_rect(bg_kitchen, Rect2(0.0, 0.0, w, h), false)
		else:
			draw_rect(Rect2(0.0, 0.0, w, h), Color(0.28, 0.16, 0.09, 1.0))

		# Flickering warm brick-oven firelight on the left + cozy wall sconce halos
		var flicker: float = 0.72 + 0.28 * sin(t * 7.4) * cos(t * 4.9)
		var oven_pos := Vector2(w * 0.195, h * 0.575)
		draw_circle(oven_pos, 46.0 + flicker * 8.0, Color(1.0, 0.54, 0.16, 0.13 * flicker))
		draw_circle(oven_pos, 26.0 + flicker * 5.0, Color(1.0, 0.74, 0.26, 0.20 * flicker))
		draw_circle(oven_pos + Vector2(0.0, 4.0), 13.0 + flicker * 3.0, Color(1.0, 0.92, 0.56, 0.24 * flicker))
		for s_x: float in [w * 0.33, w * 0.67]:
			draw_circle(Vector2(s_x, h * 0.42), 14.0 + flicker * 3.0, Color(1.0, 0.80, 0.36, 0.14 * flicker))

		# Tiny glowing embers drifting gently upward from the brick oven
		for e_i in range(8):
			var ep: float = fmod(t * 0.55 + float(e_i) * 0.14, 1.0)
			var ex: float = oven_pos.x + sin(t * 2.8 + float(e_i) * 1.9) * 14.0 + (float(e_i % 3) - 1.0) * 6.0
			var ey: float = oven_pos.y + 8.0 - ep * 42.0
			var ea: float = sin(ep * PI) * 0.85
			draw_rect(Rect2(roundf(ex), roundf(ey), 2.0, 2.0), Color(1.0, 0.84, 0.34, ea))

		# Otsi baking behind the oak pastry counter — animated Row 2 (pie_bake)
		var otsi_bob: float = sin(t * 2.8) * 2.0
		var otsi_breath: float = 1.0 + 0.020 * sin(t * 2.8)
		var otsi_cyc: float = fmod(t, 3.4)
		var otsi_col: int = 0
		if otsi_cyc < 0.75:
			otsi_col = 0
		elif otsi_cyc < 1.65:
			otsi_col = 1
		elif otsi_cyc < 2.60:
			otsi_col = 2
		else:
			otsi_col = 3
		var otsi_pos := Vector2(w * 0.43, h * 0.675 + otsi_bob)
		_draw_sheet_cell(
			tex_otsi_sheet,
			otsi_col,
			2,
			4,
			4,
			otsi_pos,
			Vector2(1.01 * otsi_breath, 1.01 * (2.0 - otsi_breath)),
			false,
			Color.WHITE,
			0.32
		)

		# Gnezdyuh eagerly inspecting the mint & cinnamon aroma behind the right counter
		var gn_talk: bool = fmod(t, 4.0) < 2.3
		var gn_cyc: float = fmod(t + 0.7, 3.4)
		var gn_tex: Texture2D = tex_gnezdyuh_idle
		if gn_cyc < 0.16 and tex_gnezdyuh_blink != null:
			gn_tex = tex_gnezdyuh_blink
		elif gn_talk and fmod(t * 2.6, 1.0) < 0.50 and tex_gnezdyuh_talk != null:
			gn_tex = tex_gnezdyuh_talk
		var gn_bob: float = sin(t * 2.5 + 1.1) * 2.2
		var gn_breath: float = 1.0 + 0.024 * cos(t * 2.5)
		var gn_pos := Vector2(w * 0.665, h * 0.655 + gn_bob)
		if gn_tex != null:
			_draw_spr_ex(gn_tex, gn_pos, Vector2(1.26 * gn_breath, 1.26 * (2.0 - gn_breath)), true, Color.WHITE)
		else:
			var fallback_tex: Texture2D = _pick_calm_tex(anim_royal, t, gn_talk, 0.5)
			_draw_spr_ex(fallback_tex, gn_pos, Vector2(1.25, 1.25), true, Color.WHITE)

		# Playful little Popushok helper fluttering near the upper bakery rafters
		var helper_anim: Dictionary = anim_gold if FluffSystem.is_gold_crown() else anim_baby
		var h_ang: float = t * 1.15
		var hx: float = w * 0.79 + sin(h_ang) * 22.0
		var hy: float = h * 0.34 + cos(h_ang * 2.0) * 7.0
		var helper_tex: Texture2D = _pick_fly_tex(helper_anim, t, 5.8)
		_draw_spr_ex(helper_tex, Vector2(hx, hy), Vector2(0.88, 0.88), cos(h_ang) < 0.0, Color.WHITE)

		# Steaming golden berry pie presented center-counter with warm aura & aroma swirls
		var pie_lift: float = sin(t * 2.2) * 1.8
		var pie_pos := Vector2(w * 0.55, h * 0.765 - absf(pie_lift))
		_draw_ground_shadow(Vector2(w * 0.55, h * 0.805), 22.0, 5.0, 0.28)
		draw_circle(pie_pos, 26.0, Color(1.0, 0.86, 0.42, 0.14 + 0.05 * sin(t * 3.0)))
		if tex_berry_pie != null:
			_draw_spr_ex(tex_berry_pie, pie_pos, Vector2(1.48, 1.48), false, Color.WHITE)

		# Rising golden aroma swirls above the fresh berry pie
		for sw_i in range(4):
			var sp_prog: float = fmod(t * 0.42 + float(sw_i) * 0.25, 1.0)
			var base_x: float = pie_pos.x + (float(sw_i) - 1.5) * 9.0
			var base_y: float = pie_pos.y - 12.0 - sp_prog * 34.0
			var swirl_pts := PackedVector2Array()
			for seg in range(7):
				var sy: float = base_y - float(seg) * 4.5
				var sx: float = base_x + sin(t * 3.2 + float(sw_i) * 1.4 + float(seg) * 0.85) * 5.0
				swirl_pts.append(Vector2(sx, sy))
			var sw_alpha: float = sin(sp_prog * PI) * 0.56
			draw_polyline(swirl_pts, Color(1.0, 0.93, 0.70, sw_alpha), 1.8)

		for sp_k in range(6):
			var kp: float = fmod(t * 0.48 + float(sp_k) * 0.17, 1.0)
			var kx: float = pie_pos.x + sin(t * 2.0 + float(sp_k) * 1.7) * 34.0
			var ky: float = pie_pos.y - 14.0 - kp * 46.0
			_draw_sparkle_star(Vector2(kx, ky), 2.5, Color(1.0, 0.92, 0.54, sin(kp * PI) * 0.85))

	func _draw_channel_cosmos(w: float, h: float) -> void:
		if bg_cosmos != null:
			draw_texture_rect(bg_cosmos, Rect2(0.0, 0.0, w, h), false)
		else:
			draw_rect(Rect2(0.0, 0.0, w, h), Color(0.07, 0.10, 0.22, 1.0))

		# Gently shimmering translucent aurora wave overlay across the night sky
		for r_idx in range(2):
			var base_y: float = h * (0.13 + float(r_idx) * 0.095)
			var pts := PackedVector2Array()
			for step in range(10):
				var fx: float = w * (0.06 + float(step) * 0.098)
				var fy: float = base_y + sin(t * 0.8 + float(step) * 0.65 + float(r_idx) * 1.7) * 8.5
				pts.append(Vector2(fx, fy))
			for step in range(9, -1, -1):
				var fx: float = w * (0.06 + float(step) * 0.098)
				var fy: float = base_y + 13.0 + sin(t * 0.8 + float(step) * 0.65 + float(r_idx) * 1.7) * 6.5
				pts.append(Vector2(fx, fy))
			var pulse_a: float = 0.08 + 0.05 * sin(t * 1.2 + float(r_idx) * 1.5)
			var col: Color = Color(0.28, 0.96, 0.82, pulse_a) if r_idx == 0 else Color(0.68, 0.54, 1.0, pulse_a)
			draw_polygon(pts, PackedColorArray([col]))

		# Twinkling stars across the northern horizon
		for st_i in range(10):
			var sx: float = w * (0.14 + float((st_i * 41) % 74) * 0.01)
			var sy: float = h * (0.06 + float((st_i * 19) % 28) * 0.01)
			var sp: float = 0.35 + 0.65 * absf(sin(t * 2.0 + float(st_i) * 1.4))
			_draw_sparkle_star(Vector2(sx, sy), 2.0 + 1.5 * sp, Color(0.92, 0.97, 1.0, 0.80 * sp))

		# Animated streaking golden shooting stars across the night sky
		for m_i in range(3):
			var cyc: float = fmod(t * 0.34 + float(m_i) * 0.37, 1.0)
			if cyc < 0.38:
				var mp: float = cyc / 0.38
				var start_p := Vector2(w * (0.76 - float(m_i) * 0.16), h * (0.07 + float(m_i) * 0.04))
				var end_p := start_p + Vector2(-w * 0.34, h * 0.24)
				var head: Vector2 = start_p.lerp(end_p, mp)
				var tail: Vector2 = start_p.lerp(end_p, maxf(0.0, mp - 0.24))
				var ma: float = sin(mp * PI)
				draw_line(tail, head, Color(1.0, 0.88, 0.46, 0.42 * ma), 2.4)
				draw_line(tail.lerp(head, 0.55), head, Color(1.0, 0.97, 0.82, 0.88 * ma), 1.4)
				_draw_sparkle_star(head, 3.8 * ma, Color(1.0, 0.96, 0.72, ma))

		# Warm pulsing terrace lantern glow on the right pillar
		var lamp_pos := Vector2(w * 0.845, h * 0.505)
		var lamp_p: float = 0.82 + 0.18 * sin(t * 3.1)
		draw_circle(lamp_pos, 24.0 * lamp_p, Color(1.0, 0.78, 0.34, 0.14 * lamp_p))
		draw_circle(lamp_pos, 11.0 * lamp_p, Color(1.0, 0.92, 0.60, 0.22 * lamp_p))

		# Swamp Master whispering starry tales on the left of the observatory terrace
		var sm_pos := Vector2(w * 0.365, h * 0.625)
		var sm_breath: float = 1.0 + 0.02 * sin(t * 2.1)
		var sm_frame: int = int(floor(t * 1.8)) % 4
		_draw_ground_shadow(Vector2(sm_pos.x, h * 0.835), 22.0, 5.5, 0.34)
		draw_circle(sm_pos + Vector2(14.0, 8.0), 16.0, Color(0.46, 0.98, 0.78, 0.14 + 0.06 * sin(t * 2.5)))
		_draw_sheet_frame(
			tex_swamp_sheet,
			sm_frame,
			4,
			sm_pos,
			Vector2(1.82 * sm_breath, 1.82 * (2.0 - sm_breath)),
			false,
			Color.WHITE
		)

		# Larn alternating Row 3 (chronicle_read) and Row 2 (magic_frost) beneath the aurora
		var larn_pos := Vector2(w * 0.645, h * 0.625)
		var larn_breath: float = 1.0 + 0.02 * cos(t * 2.0)
		var larn_cyc: float = fmod(t, 8.0)
		var larn_row: int = 3
		var larn_col: int = 0
		var frost_boost: float = 0.0
		if larn_cyc < 4.4:
			larn_row = 3
			if larn_cyc < 1.0:
				larn_col = 0
			elif larn_cyc < 2.0:
				larn_col = 1
			elif larn_cyc < 3.4:
				larn_col = 2
			else:
				larn_col = 3
		else:
			larn_row = 2
			var f_t: float = larn_cyc - 4.4
			if f_t < 0.75:
				larn_col = 0
			elif f_t < 1.55:
				larn_col = 1
				frost_boost = 0.08
			elif f_t < 2.75:
				larn_col = 2
				frost_boost = 0.16
			else:
				larn_col = 3
				frost_boost = 0.06
		_draw_ground_shadow(Vector2(larn_pos.x, h * 0.835), 22.0, 5.5, 0.34)
		draw_circle(larn_pos + Vector2(-18.0, -4.0), 13.0 + frost_boost * 42.0, Color(0.58, 0.88, 1.0, 0.16 + frost_boost + 0.06 * cos(t * 2.8)))
		_draw_sheet_cell(
			tex_larn_sheet,
			larn_col,
			larn_row,
			4,
			4,
			larn_pos,
			Vector2(0.91 * larn_breath, 0.91 * (2.0 - larn_breath)),
			false,
			Color.WHITE
		)

		# Floating crowned Popushok gazing up at the falling stars in the center
		var hero_anim: Dictionary = anim_gold if FluffSystem.is_gold_crown() else anim_baby
		var p_ang: float = t * 0.85
		var px: float = w * 0.505 + sin(p_ang) * 24.0
		var py: float = h * 0.455 + sin(p_ang * 2.0) * 8.5
		var p_tex: Texture2D = _pick_fly_tex(hero_anim, t, 4.8)
		_draw_ground_shadow(Vector2(px, h * 0.815), 14.0, 4.0, 0.22)
		draw_circle(Vector2(px, py - 4.0), 22.0, Color(1.0, 0.90, 0.48, 0.13 + 0.05 * sin(t * 2.6)))
		_draw_spr_ex(p_tex, Vector2(px, py), Vector2(1.08, 1.08), cos(p_ang) < 0.0, Color.WHITE)

		# Luna moth gently circling the warm observatory lantern
		if not tex_moth.is_empty():
			var mx: float = lamp_pos.x + cos(t * 1.5) * 18.0
			var my: float = lamp_pos.y - 6.0 + sin(t * 2.2) * 10.0
			var m_tex: Texture2D = tex_moth[int(t * 4.2) % tex_moth.size()]
			_draw_spr_ex(m_tex, Vector2(mx, my), Vector2(1.25, 1.25), sin(t * 1.5) > 0.0, Color(0.96, 1.0, 0.94, 0.92))

		# Soft glowing fireflies drifting across the night terrace
		for f_i in range(14):
			var fx: float = fmod(float(f_i * 63) + sin(t * 0.85 + float(f_i)) * 20.0 + t * 4.5, w)
			var fy: float = h * 0.28 + fmod(float(f_i * 39), h * 0.50) + cos(t * 1.2 + float(f_i)) * 10.0
			var fa: float = 0.30 + 0.70 * absf(sin(t * 2.1 + float(f_i) * 1.6))
			var f_col: Color = Color(0.56, 0.98, 0.86, 0.20 * fa) if f_i % 2 == 0 else Color(1.0, 0.88, 0.44, 0.20 * fa)
			var c_col: Color = Color(0.88, 1.0, 0.96, fa) if f_i % 2 == 0 else Color(1.0, 0.97, 0.76, fa)
			draw_circle(Vector2(fx, fy), 4.2, f_col)
			draw_rect(Rect2(roundf(fx) - 1.0, roundf(fy) - 1.0, 2.0, 2.0), c_col)

	func _draw_interactive_magic() -> void:
		for rp: Dictionary in _magic_ripples:
			var pos: Vector2 = rp.get("pos", Vector2.ZERO) as Vector2
			var age: float = float(rp.get("age", 0.0))
			var dur: float = maxf(0.05, float(rp.get("dur", 0.6)))
			var prog: float = clampf(age / dur, 0.0, 1.0)
			var base_col: Color = rp.get("col", Color(1.0, 0.92, 0.56, 1.0)) as Color
			var alpha: float = (1.0 - prog) * 0.78
			var rad: float = 6.0 + prog * 38.0
			draw_arc(pos, rad, 0.0, TAU, 24, Color(base_col.r, base_col.g, base_col.b, alpha), 2.0)
			draw_arc(pos, rad * 0.62, 0.0, TAU, 18, Color(1.0, 0.98, 0.86, alpha * 0.65), 1.0)

		for p: Dictionary in _magic_particles:
			var pos: Vector2 = p.get("pos", Vector2.ZERO) as Vector2
			var age: float = float(p.get("age", 0.0))
			var dur: float = maxf(0.05, float(p.get("dur", 1.0)))
			var prog: float = clampf(age / dur, 0.0, 1.0)
			var alpha: float = sin(prog * PI) if prog < 0.22 else clampf(1.0 - (prog - 0.22) / 0.78, 0.0, 1.0)
			var col: Color = p.get("col", Color(1.0, 0.92, 0.56, 1.0)) as Color
			var kind: String = str(p.get("kind", "star"))
			var sc: float = float(p.get("scale", 1.0))
			var ph: float = float(p.get("phase", 0.0))
			var draw_col := Color(col.r, col.g, col.b, alpha)
			if kind == "heart":
				_draw_pixel_heart(pos, 2.0 * sc, draw_col)
			elif kind == "note" and not tex_notes.is_empty():
				var n_idx: int = int(p.get("note_idx", 0)) % tex_notes.size()
				var n_sc: float = 0.34 * sc * (0.92 + 0.10 * sin(t * 7.0 + ph))
				draw_circle(pos, 8.0, Color(col.r, col.g, col.b, alpha * 0.20))
				_draw_spr_ex(tex_notes[n_idx], pos, Vector2(n_sc, n_sc), false, Color(1.0, 1.0, 1.0, alpha))
			elif kind == "spark":
				var px: float = roundf(pos.x)
				var py: float = roundf(pos.y)
				draw_rect(Rect2(px - 1.0, py - 1.0, 2.0, 2.0), draw_col)
				draw_rect(Rect2(px, py, 2.0, 2.0), Color(1.0, 1.0, 0.96, alpha * 0.9))
			else:
				_draw_pixel_star(pos, 1.8 * sc, draw_col)

	func _draw_mirror_polish(w: float, h: float) -> void:
		# Periodic silky glass sheen diagonal sweep
		var sheen_t: float = fmod(t, 6.2)
		if sheen_t < 1.15:
			var sx: float = lerpf(-84.0, w + 84.0, sheen_t / 1.15)
			var pts := PackedVector2Array([
				Vector2(sx, 0.0),
				Vector2(sx + 24.0, 0.0),
				Vector2(sx - 56.0, h),
				Vector2(sx - 80.0, h),
			])
			draw_polygon(pts, PackedColorArray([Color(1.0, 0.99, 0.94, 0.10)]))
		else:
			draw_line(Vector2(14.0, 6.0), Vector2(48.0, 40.0), Color(1.0, 0.98, 0.92, 0.09), 2.0)
			draw_line(Vector2(30.0, 6.0), Vector2(46.0, 22.0), Color(1.0, 0.98, 0.92, 0.07), 1.5)

		# Subtle enchanted inner glass corner shadow so the scene sits recessed inside the carved bezel
		draw_rect(Rect2(0.0, 0.0, w, 2.0), Color(0.04, 0.02, 0.06, 0.26))
		draw_rect(Rect2(0.0, 0.0, 2.0, h), Color(0.04, 0.02, 0.06, 0.22))
		draw_rect(Rect2(w - 2.0, 0.0, 2.0, h), Color(0.04, 0.02, 0.06, 0.22))
		draw_rect(Rect2(0.0, h - 2.0, w, 2.0), Color(0.04, 0.02, 0.06, 0.26))

		# Channel-switch enchanted crystal flash
		if switch_fx > 0.0:
			draw_rect(Rect2(0.0, 0.0, w, h), Color(0.68, 0.92, 1.0, switch_fx * 0.30))
			for sp_i in range(9):
				var sp_x: float = w * (0.12 + float((sp_i * 29) % 76) * 0.01)
				var sp_y: float = h * (0.16 + float((sp_i * 41) % 66) * 0.01)
				_draw_pixel_star(Vector2(sp_x, sp_y), 2.4 * switch_fx, Color(1.0, 0.96, 0.72, switch_fx))

	func _draw_sheet_cell(
		sheet: Texture2D,
		col_idx: int,
		row_idx: int,
		cols: int,
		rows: int,
		center: Vector2,
		scale_vec: Vector2,
		flip_x: bool = false,
		col: Color = Color.WHITE,
		crop_bottom_ratio: float = 0.0
	) -> void:
		if sheet == null:
			return
		var c_cnt: int = maxi(1, cols)
		var r_cnt: int = maxi(1, rows)
		var fw: float = float(sheet.get_width()) / float(c_cnt)
		var fh: float = float(sheet.get_height()) / float(r_cnt)
		var keep_h: float = fh * clampf(1.0 - crop_bottom_ratio, 0.1, 1.0)
		var src := Rect2(float(posmod(col_idx, c_cnt)) * fw, float(clampi(row_idx, 0, r_cnt - 1)) * fh, fw, keep_h)
		var sx: float = -scale_vec.x if flip_x else scale_vec.x
		var sy: float = scale_vec.y
		draw_set_transform(Vector2(roundf(center.x), roundf(center.y)), 0.0, Vector2(sx, sy))
		draw_texture_rect_region(sheet, Rect2(-fw * 0.5, -fh * 0.5, fw, keep_h), src, col)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _draw_sheet_frame(
		sheet: Texture2D,
		frame_idx: int,
		hframes: int,
		center: Vector2,
		scale_vec: Vector2,
		flip_x: bool = false,
		col: Color = Color.WHITE,
		crop_bottom_ratio: float = 0.0
	) -> void:
		if sheet == null:
			return
		var cols: int = maxi(1, hframes)
		var fw: float = float(sheet.get_width()) / float(cols)
		var fh: float = float(sheet.get_height())
		var keep_h: float = fh * clampf(1.0 - crop_bottom_ratio, 0.1, 1.0)
		var src := Rect2(float(frame_idx % cols) * fw, 0.0, fw, keep_h)
		var sx: float = -scale_vec.x if flip_x else scale_vec.x
		var sy: float = scale_vec.y
		draw_set_transform(Vector2(roundf(center.x), roundf(center.y)), 0.0, Vector2(sx, sy))
		draw_texture_rect_region(sheet, Rect2(-fw * 0.5, -fh * 0.5, fw, keep_h), src, col)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _draw_spr_ex(tex: Texture2D, center: Vector2, scale_vec: Vector2, flip_x: bool, col: Color = Color.WHITE, flip_y: bool = false) -> void:
		if tex == null:
			return
		var sx: float = -scale_vec.x if flip_x else scale_vec.x
		var sy: float = -scale_vec.y if flip_y else scale_vec.y
		var tw: float = float(tex.get_width())
		var th: float = float(tex.get_height())
		draw_set_transform(Vector2(roundf(center.x), roundf(center.y)), 0.0, Vector2(sx, sy))
		draw_texture_rect(tex, Rect2(-tw * 0.5, -th * 0.5, tw, th), false, col)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _draw_ground_shadow(center: Vector2, rx: float, ry: float, alpha: float) -> void:
		var col := Color(0.05, 0.08, 0.14, alpha)
		for dy in range(-int(ry), int(ry) + 1):
			var half_w: float = floorf(rx * sqrt(maxf(0.0, 1.0 - pow(float(dy) / maxf(1.0, ry), 2.0))))
			if half_w >= 1.0:
				draw_rect(Rect2(roundf(center.x - half_w), roundf(center.y + float(dy)), half_w * 2.0, 1.0), col)

	func _draw_ellipse_ring(center: Vector2, rx: float, ry: float, col: Color) -> void:
		var pts := PackedVector2Array()
		for i in range(21):
			var ang: float = float(i) / 20.0 * TAU
			pts.append(Vector2(center.x + cos(ang) * rx, center.y + sin(ang) * ry))
		draw_polyline(pts, col, 1.5)

	func _draw_spotlight(top_pos: Vector2, foot_pos: Vector2, half_w: float, col: Color) -> void:
		var pts := PackedVector2Array([
			top_pos + Vector2(-4.0, 0.0),
			top_pos + Vector2(4.0, 0.0),
			foot_pos + Vector2(half_w, 0.0),
			foot_pos + Vector2(-half_w, 0.0),
		])
		draw_polygon(pts, PackedColorArray([col]))

	func _draw_sparkle_star(pos: Vector2, radius: float, col: Color) -> void:
		var r: float = maxf(1.5, radius)
		draw_line(pos + Vector2(-r, 0.0), pos + Vector2(r, 0.0), col, 1.5)
		draw_line(pos + Vector2(0.0, -r), pos + Vector2(0.0, r), col, 1.5)

	func _draw_pixel_star(pos: Vector2, unit: float, col: Color) -> void:
		var u: float = maxf(1.0, roundf(unit))
		var cx: float = roundf(pos.x)
		var cy: float = roundf(pos.y)
		draw_rect(Rect2(cx - u * 0.5, cy - u * 2.5, u, u * 5.0), col)
		draw_rect(Rect2(cx - u * 2.5, cy - u * 0.5, u * 5.0, u), col)
		draw_rect(Rect2(cx - u * 0.5, cy - u * 0.5, u, u), Color(1.0, 0.99, 0.94, col.a))

	func _draw_pixel_heart(pos: Vector2, unit: float, col: Color) -> void:
		var u: float = maxf(1.0, roundf(unit))
		var cx: float = roundf(pos.x)
		var cy: float = roundf(pos.y)
		var hi := Color(minf(1.0, col.r + 0.26), minf(1.0, col.g + 0.26), minf(1.0, col.b + 0.26), col.a)
		draw_rect(Rect2(cx - u * 2.0, cy - u * 2.0, u * 2.0, u), col)
		draw_rect(Rect2(cx + u * 1.0, cy - u * 2.0, u * 2.0, u), col)
		draw_rect(Rect2(cx - u * 3.0, cy - u * 1.0, u * 7.0, u * 2.0), col)
		draw_rect(Rect2(cx - u * 2.0, cy + u * 1.0, u * 5.0, u), col)
		draw_rect(Rect2(cx - u * 1.0, cy + u * 2.0, u * 3.0, u), col)
		draw_rect(Rect2(cx, cy + u * 3.0, u, u), col)
		draw_rect(Rect2(cx - u * 2.0, cy - u * 1.0, u, u), hi)


# ==============================================================================
# CRISP HiDPI BROADCAST TEXT & CARVED WALNUT-GOLD PLAQUE OVERLAY (LINEAR FILTER)
# ==============================================================================

class PuhflixBroadcastTextLayer extends Control:
	var screen_ref: PuhflixScreenCanvas

	func _init() -> void:
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	func _draw() -> void:
		if screen_ref == null:
			return
		var w: float = size.x
		var h: float = size.y
		if w <= 8.0 or h <= 8.0:
			return
		var ch: int = screen_ref.channel
		var t: float = screen_ref.t
		var font: Font = PopuhovoTheme.get_bold_font()

		match ch:
			1:
				_draw_pond_overlay(w, h, t, font)
			2:
				_draw_puhraoke_overlay(w, h, t, font)
			3:
				_draw_kitchen_overlay(w, h, t, font)
			4:
				_draw_cosmos_overlay(w, h, t, font)

		_draw_channel_pips_plaque(w, ch, t)

	func _draw_pond_overlay(w: float, h: float, t: float, font: Font) -> void:
		# Floating crisp speech cue above Royal Popushok anchor
		var pop_p: float = fmod(t, 3.6) / 3.6
		if pop_p < 0.46 and font != null:
			var qa: float = sin((pop_p / 0.46) * PI)
			var quote: String = "«Пи-пи!»" if int(t / 3.6) % 2 == 0 else "«Мух!»"
			PuhflixArt.draw_crisp_text(
				self,
				font,
				Vector2(w * 0.165, h * 0.42 - pop_p * 14.0),
				quote,
				15,
				Color(1.0, 0.97, 0.80, qa)
			)

		# Top-left carved walnut-and-gold LIVE badge
		var badge_rect := Rect2(9.0, 9.0, 146.0, 26.0)
		PuhflixArt.draw_walnut_plaque(
			self,
			badge_rect,
			Color(0.155, 0.088, 0.048, 0.90),
			Color(0.92, 0.74, 0.30, 0.96)
		)
		var rec_a: float = 0.48 + 0.52 * absf(sin(t * 2.8))
		draw_circle(Vector2(22.0, 22.0), 5.5, Color(0.98, 0.24, 0.20, 0.28 * rec_a))
		draw_circle(Vector2(22.0, 22.0), 3.6, Color(0.98, 0.28, 0.22, rec_a))
		draw_circle(Vector2(21.0, 21.0), 1.3, Color(1.0, 0.86, 0.80, rec_a))
		PuhflixArt.draw_crisp_text(self, font, Vector2(32.0, 27.0), "ПРЯМОЙ ЭФИР", 13, Color(1.0, 0.96, 0.86, 1.0))

		# Bottom carved walnut-and-gold news ticker ribbon
		PuhflixArt.draw_walnut_ribbon(
			self,
			w,
			h,
			26.0,
			Color(0.145, 0.082, 0.042, 0.92),
			Color(0.93, 0.76, 0.32, 0.95)
		)
		if font != null:
			var ticker := "ПУХ-НОВОСТИ: У Волшебного пруда распустились розовые кувшинки  •  В пекарне испекли свежий брусничный пирог  •  Вечером ждут лунных мотыльков  •  Погода в Попухово: пушисто и тепло!     "
			var tw: float = maxf(400.0, font.get_string_size(ticker, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x)
			var offset: float = fmod(t * 48.0, tw)
			PuhflixArt.draw_crisp_text(self, font, Vector2(-offset, h - 7.0), ticker, 14, Color(1.0, 0.95, 0.78, 1.0))
			PuhflixArt.draw_crisp_text(self, font, Vector2(tw - offset, h - 7.0), ticker, 14, Color(1.0, 0.95, 0.78, 1.0))
			# Clean walnut marquee endcaps keeping scrolling letters clear of bottom corner mirror clasps
			draw_rect(Rect2(0.0, h - 24.0, 18.0, 24.0), Color(0.145, 0.082, 0.042, 0.98))
			draw_rect(Rect2(w - 18.0, h - 24.0, 18.0, 24.0), Color(0.145, 0.082, 0.042, 0.98))
			draw_rect(Rect2(17.0, h - 22.0, 1.0, 19.0), Color(0.93, 0.76, 0.32, 0.50))
			draw_rect(Rect2(w - 18.0, h - 22.0, 1.0, 19.0), Color(0.93, 0.76, 0.32, 0.50))

	func _draw_puhraoke_overlay(w: float, h: float, t: float, font: Font) -> void:
		# Carved walnut-and-gold karaoke sing-along lyric ribbon
		PuhflixArt.draw_walnut_ribbon(
			self,
			w,
			h,
			26.0,
			Color(0.125, 0.068, 0.145, 0.92),
			Color(0.93, 0.76, 0.34, 0.95)
		)
		if font != null:
			var lyric := "♪ Пиии-мух-мух, пушистый луг — поёт Попухово вокруг! ♪"
			var l_size: Vector2 = font.get_string_size(lyric, HORIZONTAL_ALIGNMENT_LEFT, -1, 14)
			var lx: float = roundf((w - l_size.x) * 0.5)
			var ly: float = roundf(h - 7.0)
			PuhflixArt.draw_crisp_text(self, font, Vector2(lx, ly), lyric, 14, Color(0.90, 0.84, 0.74, 0.72))
			var kp: float = fmod(t * 0.16, 1.0)
			var k_count: int = int(roundf(kp * float(lyric.length())))
			if k_count > 0:
				draw_string(font, Vector2(lx, ly), lyric.substr(0, k_count), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1.0, 0.90, 0.42, 1.0))

	func _draw_kitchen_overlay(w: float, h: float, t: float, font: Font) -> void:
		# Floating crisp culinary cues above counter
		var cue_p: float = fmod(t, 3.8) / 3.8
		if cue_p < 0.55 and font != null:
			var ca: float = sin((cue_p / 0.55) * PI)
			var cue_idx: int = int(t / 3.8) % 3
			var cue_txt: String = "✦ Мята!" if cue_idx == 0 else ("✦ Корица!" if cue_idx == 1 else "♪ Ммм, пирог!")
			var cue_x: float = w * 0.49 if cue_idx == 2 else w * 0.61
			PuhflixArt.draw_crisp_text(
				self,
				font,
				Vector2(cue_x, h * 0.43 - cue_p * 18.0),
				cue_txt,
				14,
				Color(1.0, 0.95, 0.68, ca)
			)

		# Top-left carved walnut-and-gold bakery badge
		var badge_rect := Rect2(9.0, 9.0, 186.0, 26.0)
		PuhflixArt.draw_walnut_plaque(
			self,
			badge_rect,
			Color(0.175, 0.088, 0.044, 0.90),
			Color(0.95, 0.75, 0.32, 0.96)
		)
		var live_a: float = 0.48 + 0.52 * absf(sin(t * 3.0))
		draw_circle(Vector2(22.0, 22.0), 5.5, Color(1.0, 0.38, 0.18, 0.30 * live_a))
		draw_circle(Vector2(22.0, 22.0), 3.6, Color(0.98, 0.34, 0.18, live_a))
		draw_circle(Vector2(21.0, 21.0), 1.3, Color(1.0, 0.90, 0.72, live_a))
		PuhflixArt.draw_crisp_text(self, font, Vector2(32.0, 27.0), "В ЭФИРЕ · ПЕКАРНЯ", 13, Color(1.0, 0.96, 0.84, 1.0))

		# Bottom carved walnut-and-gold recipe ticker
		PuhflixArt.draw_walnut_ribbon(
			self,
			w,
			h,
			25.0,
			Color(0.155, 0.078, 0.038, 0.92),
			Color(0.95, 0.76, 0.32, 0.95)
		)
		if font != null:
			var ticker: String = (
				"КУХНЯ ОЦИ И ГНЕЗДЮХА · ВЫПУСК КОРОНАЦИИ: Праздничный брусничный пирог для Золотого Короля и Снежинки  •  Щепотка мяты и корицы  •  Главный секрет теста — капля пушистой радости!     "
				if FluffSystem.is_coronated()
				else "КУХНЯ ОЦИ И ГНЕЗДЮХА: Свежий брусничный пирог из печи  •  Щепотка мяты и корицы  •  Главный секрет теста — капля пушистой радости!     "
			)
			var tw: float = maxf(400.0, font.get_string_size(ticker, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x)
			var offset: float = fmod(t * 44.0, tw)
			PuhflixArt.draw_crisp_text(self, font, Vector2(-offset, h - 7.0), ticker, 13, Color(1.0, 0.94, 0.76, 1.0))
			PuhflixArt.draw_crisp_text(self, font, Vector2(tw - offset, h - 7.0), ticker, 13, Color(1.0, 0.94, 0.76, 1.0))
			# Clean walnut marquee endcaps keeping scrolling letters clear of bottom corner mirror clasps
			draw_rect(Rect2(0.0, h - 23.0, 18.0, 23.0), Color(0.155, 0.078, 0.038, 0.98))
			draw_rect(Rect2(w - 18.0, h - 23.0, 18.0, 23.0), Color(0.155, 0.078, 0.038, 0.98))
			draw_rect(Rect2(17.0, h - 21.0, 1.0, 18.0), Color(0.95, 0.76, 0.32, 0.50))
			draw_rect(Rect2(w - 18.0, h - 21.0, 1.0, 18.0), Color(0.95, 0.76, 0.32, 0.50))

	func _draw_cosmos_overlay(w: float, h: float, t: float, font: Font) -> void:
		# Soft crisp whispered fairytale cue above Swamp Master
		var story_p: float = fmod(t, 4.8) / 4.8
		if story_p < 0.54 and font != null:
			var sa: float = sin((story_p / 0.54) * PI)
			var story_txt: String = "✦ Новые короны зажигаются..." if int(t / 4.8) % 2 == 0 else "✦ Загадай желание!"
			PuhflixArt.draw_crisp_text(
				self,
				font,
				Vector2(w * 0.21, h * 0.36 - story_p * 14.0),
				story_txt,
				14,
				Color(0.88, 0.97, 1.0, sa)
			)

		# Top-left carved walnut-and-gold night observatory badge
		var badge_rect := Rect2(9.0, 9.0, 224.0, 26.0)
		PuhflixArt.draw_walnut_plaque(
			self,
			badge_rect,
			Color(0.082, 0.095, 0.195, 0.90),
			Color(0.82, 0.78, 0.42, 0.94)
		)
		var star_a: float = 0.52 + 0.48 * absf(sin(t * 2.4))
		var sp := Vector2(22.0, 22.0)
		draw_circle(sp, 5.0, Color(0.56, 0.94, 1.0, 0.22 * star_a))
		draw_line(sp + Vector2(-4.2, 0.0), sp + Vector2(4.2, 0.0), Color(1.0, 0.93, 0.50, star_a), 1.6)
		draw_line(sp + Vector2(0.0, -4.2), sp + Vector2(0.0, 4.2), Color(1.0, 0.93, 0.50, star_a), 1.6)
		PuhflixArt.draw_crisp_text(self, font, Vector2(32.0, 27.0), "НОЧНОЙ ЭФИР · ЗВЕЗДОПАД", 13, Color(0.92, 0.97, 1.0, 1.0))

		# Bottom carved starry night caption ribbon
		PuhflixArt.draw_walnut_ribbon(
			self,
			w,
			h,
			25.0,
			Color(0.072, 0.085, 0.175, 0.92),
			Color(0.76, 0.84, 0.56, 0.92)
		)
		if font != null:
			var night_line := "✦ Ночная обсерватория · Сказки Хозяина болот и Ларна под звездопадом ✦"
			var n_size: Vector2 = font.get_string_size(night_line, HORIZONTAL_ALIGNMENT_LEFT, -1, 13)
			var nx: float = roundf((w - n_size.x) * 0.5)
			PuhflixArt.draw_crisp_text(self, font, Vector2(nx, h - 7.0), night_line, 13, Color(0.92, 0.97, 1.0, 0.98))

	func _draw_channel_pips_plaque(w: float, active_ch: int, t: float) -> void:
		var pip_count: int = CHANNELS.size()
		var pip_step: float = 12.0
		var box_w: float = float(pip_count) * pip_step + 22.0
		var box_h: float = 22.0
		var box_x: float = floorf(w - box_w - 9.0)
		var box_y: float = 9.0
		var fill_c: Color = Color(0.095, 0.105, 0.205, 0.88) if active_ch == 4 else Color(0.145, 0.085, 0.055, 0.88)
		PuhflixArt.draw_walnut_plaque(self, Rect2(box_x, box_y, box_w, box_h), fill_c, Color(0.90, 0.72, 0.30, 0.94))
		var pulse: float = 0.82 + 0.18 * sin(t * 3.6)
		for c_i in range(pip_count):
			var px: float = box_x + 17.0 + float(c_i) * pip_step
			var py: float = box_y + box_h * 0.5
			var active: bool = (c_i == active_ch)
			if active:
				draw_circle(Vector2(px, py), 5.0 * pulse, Color(1.0, 0.86, 0.34, 0.26 * pulse))
				draw_circle(Vector2(px, py), 3.3, Color(1.0, 0.88, 0.36, 0.98))
				draw_circle(Vector2(px - 0.8, py - 0.8), 1.1, Color(1.0, 0.99, 0.88, 0.96))
			else:
				draw_circle(Vector2(px, py), 2.3, Color(0.56, 0.44, 0.32, 0.65))
				draw_circle(Vector2(px - 0.5, py - 0.5), 0.9, Color(0.86, 0.78, 0.64, 0.45))


# ==============================================================================
# ANIMATED GOLDEN CRYSTAL SPARKLE PULSE AT THE 4 MIRROR CORNER GEMS & CREST
# ==============================================================================

class PuhflixFrameGemFx extends Control:
	var t: float = 0.0
	var boost: float = 0.0

	# Exact 2x integer coordinates of the 4 faceted corner gems & crescent star on puhflix_mirror_frame.png (294x159 -> 588x318)
	const GEM_POSITIONS: Array[Vector2] = [
		Vector2(13.0, 13.0),    # Top-Left Turquoise
		Vector2(575.0, 13.0),   # Top-Right Amethyst
		Vector2(13.0, 305.0),   # Bottom-Left Amethyst
		Vector2(575.0, 305.0),  # Bottom-Right Turquoise
	]
	const GEM_COLORS: Array[Color] = [
		Color(0.46, 0.96, 0.94, 1.0),
		Color(0.84, 0.60, 1.0, 1.0),
		Color(0.84, 0.60, 1.0, 1.0),
		Color(0.46, 0.96, 0.94, 1.0),
	]

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func trigger_pulse() -> void:
		boost = 1.0
		queue_redraw()

	func step_fx(delta: float) -> void:
		t += delta
		boost = maxf(0.0, boost - delta * 1.9)
		queue_redraw()

	func _draw() -> void:
		for i in range(GEM_POSITIONS.size()):
			var pos: Vector2 = GEM_POSITIONS[i]
			var base_col: Color = GEM_COLORS[i]
			var wave: float = 0.5 + 0.5 * sin(t * 2.3 + float(i) * 1.57)
			var glint: float = clampf(pow(wave, 3.0) * 0.78 + boost * 0.85, 0.0, 1.0)
			# Soft colored gem aura
			var aura_a: float = (0.14 + 0.14 * wave + 0.24 * boost)
			draw_circle(pos, 9.0 + boost * 4.0, Color(base_col.r, base_col.g, base_col.b, aura_a))
			# Golden crystal 4-point pixel sparkle cross
			if glint > 0.14:
				var arm: float = roundf(3.0 + glint * 5.0)
				var gx: float = roundf(pos.x)
				var gy: float = roundf(pos.y)
				var gold_glint := Color(1.0, 0.94, 0.62, glint * 0.92)
				draw_rect(Rect2(gx - 1.0, gy - arm, 2.0, arm * 2.0), gold_glint)
				draw_rect(Rect2(gx - arm, gy - 1.0, arm * 2.0, 2.0), gold_glint)
				draw_rect(Rect2(gx - 1.0, gy - 1.0, 2.0, 2.0), Color(1.0, 1.0, 0.98, glint))

		# Subtle twinkle on the top-center Crescent Moon star (pixel 149, 5.5 -> 298, 11 at 2x)
		var moon_star := Vector2(298.0, 11.0)
		var mw: float = 0.5 + 0.5 * sin(t * 1.9 + 0.8)
		var mg: float = clampf(pow(mw, 4.0) * 0.85 + boost * 0.75, 0.0, 1.0)
		draw_circle(moon_star, 6.0 + boost * 3.0, Color(0.56, 0.96, 1.0, 0.12 + 0.18 * mg))
		if mg > 0.20:
			var arm_m: float = roundf(2.0 + mg * 4.0)
			draw_rect(Rect2(moon_star.x - 1.0, moon_star.y - arm_m, 2.0, arm_m * 2.0), Color(1.0, 0.96, 0.76, mg))
			draw_rect(Rect2(moon_star.x - arm_m, moon_star.y - 1.0, arm_m * 2.0, 2.0), Color(1.0, 0.96, 0.76, mg))
			draw_rect(Rect2(moon_star.x - 1.0, moon_star.y - 1.0, 2.0, 2.0), Color(1.0, 1.0, 1.0, mg))

		# Brief shimmer on the mid-side clasps during channel switch / click magic
		if boost > 0.05:
			for sp: Vector2 in [Vector2(9.0, 159.0), Vector2(579.0, 159.0)]:
				draw_circle(sp, 6.0 + boost * 3.0, Color(1.0, 0.92, 0.58, boost * 0.34))
				draw_rect(Rect2(sp.x - 1.0, sp.y - 4.0, 2.0, 8.0), Color(1.0, 0.96, 0.78, boost * 0.85))
				draw_rect(Rect2(sp.x - 4.0, sp.y - 1.0, 8.0, 2.0), Color(1.0, 0.96, 0.78, boost * 0.85))


# ==============================================================================
# MODAL CONTROLLER
# ==============================================================================

var _screen: PuhflixScreenCanvas
var _text_layer: PuhflixBroadcastTextLayer
var _frame_fx: PuhflixFrameGemFx
var _title_lbl: Label
var _desc_lbl: Label
var _channel_pills: Array[Button] = []
var _channel: int = 0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	if _screen != null:
		_screen.refresh_coronated_sprites()
	EventBus.puhflix_requested.connect(_open_puhflix)
	EventBus.coronation_state_changed.connect(_on_coronation_state_changed)


func _build_ui() -> void:
	var scrim := ColorRect.new()
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.03, 0.04, 0.08, 0.62)
	add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var frame := PanelContainer.new()
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame.custom_minimum_size = Vector2(684.0, 0.0)
	frame.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box(34, 24))
	center.add_child(frame)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 9)
	frame.add_child(vbox)

	# Title Plaque
	var header_center := CenterContainer.new()
	vbox.add_child(header_center)
	var badge := PanelContainer.new()
	badge.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(26, 9))
	header_center.add_child(badge)
	_title_lbl = PopuhovoTheme.make_label("", 22, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, true)
	badge.add_child(_title_lbl)

	# Ornate 16-bit Magic Mirror Showcase (588x318 outer bezel around exact 2x 540x270 glass)
	var mirror_center := CenterContainer.new()
	vbox.add_child(mirror_center)

	var mirror_stage := Control.new()
	mirror_stage.custom_minimum_size = MIRROR_FRAME_SIZE
	mirror_stage.size = MIRROR_FRAME_SIZE
	mirror_center.add_child(mirror_stage)

	# Subtle warm shadow under the carved oak frame
	var mirror_shadow := ColorRect.new()
	mirror_shadow.position = Vector2(10.0, 12.0)
	mirror_shadow.size = MIRROR_FRAME_SIZE - Vector2(20.0, 18.0)
	mirror_shadow.color = Color(0.07, 0.04, 0.03, 0.34)
	mirror_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mirror_stage.add_child(mirror_shadow)

	# Back dark mirror glass panel (540x270 at 24, 24)
	var glass_back := ColorRect.new()
	glass_back.position = MIRROR_SCREEN_POS
	glass_back.size = MIRROR_SCREEN_SIZE
	glass_back.color = Color(0.05, 0.06, 0.11, 1.0)
	glass_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mirror_stage.add_child(glass_back)

	# Crisp 16-bit pixel broadcast canvas (540x270 at 24, 24, TEXTURE_FILTER_NEAREST)
	_screen = PuhflixScreenCanvas.new()
	_screen.position = MIRROR_SCREEN_POS
	_screen.size = MIRROR_SCREEN_SIZE
	_screen.custom_minimum_size = MIRROR_SCREEN_SIZE
	_screen.mirror_tapped.connect(_on_mirror_tapped)
	mirror_stage.add_child(_screen)

	# Crisp HiDPI Cyrillic broadcast text & walnut-gold plaque layer (540x270 at 24, 24, TEXTURE_FILTER_LINEAR)
	_text_layer = PuhflixBroadcastTextLayer.new()
	_text_layer.screen_ref = _screen
	_text_layer.position = MIRROR_SCREEN_POS
	_text_layer.size = MIRROR_SCREEN_SIZE
	mirror_stage.add_child(_text_layer)

	# Ornate 16-bit carved oak & gold Magic Mirror foreground bezel (294x159 -> exact 2x 588x318)
	var frame_tex: Texture2D = PuhflixArt.load_texture_safe(PATH_MIRROR_FRAME, null, Vector2i(294, 159))
	if frame_tex != null:
		var bezel_rect := TextureRect.new()
		bezel_rect.texture = frame_tex
		bezel_rect.position = Vector2.ZERO
		bezel_rect.size = MIRROR_FRAME_SIZE
		bezel_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bezel_rect.stretch_mode = TextureRect.STRETCH_SCALE
		bezel_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bezel_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mirror_stage.add_child(bezel_rect)

	# Animated golden crystal sparkle pulse on the 4 corner gems & crescent crest
	_frame_fx = PuhflixFrameGemFx.new()
	_frame_fx.position = Vector2.ZERO
	_frame_fx.size = MIRROR_FRAME_SIZE
	mirror_stage.add_child(_frame_fx)

	# 5 Channel Pill Buttons
	var pills_row := HBoxContainer.new()
	pills_row.alignment = BoxContainer.ALIGNMENT_CENTER
	pills_row.add_theme_constant_override("separation", 6)
	vbox.add_child(pills_row)
	_channel_pills.clear()
	for ch_idx in range(CHANNELS.size()):
		var spec: Dictionary = CHANNELS[ch_idx]
		var pill_txt: String = str(spec.get("pill_label", "Канал %d" % (ch_idx + 1)))
		var pill_btn := PopuhovoTheme.make_hud_pill_button(pill_txt, "", 13, Vector2(108, 32), false, 8)
		var target_ch: int = ch_idx
		pill_btn.pressed.connect(func() -> void: _select_channel(target_ch))
		pills_row.add_child(pill_btn)
		_channel_pills.append(pill_btn)

	# Channel Description
	_desc_lbl = PopuhovoTheme.make_label("", 17, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER)
	_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_lbl.add_theme_constant_override("line_spacing", 2)
	_desc_lbl.custom_minimum_size = Vector2(588.0, 48.0)
	vbox.add_child(_desc_lbl)

	# Prev / Next / Close Buttons
	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 12)
	vbox.add_child(btns)

	var prev_btn := PopuhovoTheme.make_button("◀ Канал", "", 17, Vector2(146, 46), 22)
	prev_btn.pressed.connect(_prev_channel)
	btns.add_child(prev_btn)

	var next_btn := PopuhovoTheme.make_button(DataRegistry.loc("PUHFLIX_BTN_NEXT"), "", 17, Vector2(220, 46), 24)
	next_btn.pressed.connect(_next_channel)
	btns.add_child(next_btn)

	var close_btn := PopuhovoTheme.make_button(DataRegistry.loc("PUHFLIX_BTN_CLOSE"), "", 17, Vector2(204, 46), 24)
	close_btn.pressed.connect(_close_puhflix)
	btns.add_child(close_btn)


func _open_puhflix() -> void:
	if _screen != null:
		_screen.refresh_coronated_sprites()
	_sync_channel()
	visible = true
	_play_channel_sound()
	PopuhovoTheme.sync_modal_lock(get_parent())


func _on_coronation_state_changed(_is_coronated: bool) -> void:
	if _screen != null:
		_screen.refresh_coronated_sprites()
	if _text_layer != null:
		_text_layer.queue_redraw()


func _on_mirror_tapped(_local_pos: Vector2) -> void:
	if _frame_fx != null:
		_frame_fx.trigger_pulse()
	_play_mirror_tap_sound()


func _play_mirror_tap_sound() -> void:
	match _channel:
		0:
			AudioSystem.play_chirp("snezhik")
		1:
			AudioSystem.play_chirp("royal_popuh")
		2:
			AudioSystem.play_chirp("veseluh")
		3:
			AudioSystem.play_chirp("gribunchik")
		4:
			AudioSystem.play_chirp("star_snezhik")
		_:
			AudioSystem.play_chirp("snezhik")


func _select_channel(idx: int) -> void:
	var target: int = clampi(idx, 0, CHANNELS.size() - 1)
	if target == _channel:
		return
	_channel = target
	_sync_channel()
	_play_channel_sound()


func _prev_channel() -> void:
	_channel = (_channel - 1 + CHANNELS.size()) % CHANNELS.size()
	_sync_channel()
	_play_channel_sound()


func _next_channel() -> void:
	_channel = (_channel + 1) % CHANNELS.size()
	_sync_channel()
	_play_channel_sound()


func _play_channel_sound() -> void:
	match _channel:
		0:
			AudioSystem.play_chirp("snezhik")
		1:
			AudioSystem.play_chirp("royal_popuh")
		2:
			AudioSystem.play_celebrate_chord()
		3:
			AudioSystem.play_cauldron_bubble()
		4:
			AudioSystem.play_flute_melody([659.25, 783.99, 987.77, 1318.51], 0.085)
		_:
			AudioSystem.play_ui_click()


func _sync_channel() -> void:
	var spec: Dictionary = CHANNELS[_channel]
	if _screen != null:
		_screen.channel = _channel
		_screen.switch_fx = 1.0
		_screen.queue_redraw()
	if _text_layer != null:
		_text_layer.queue_redraw()
	if _frame_fx != null:
		_frame_fx.trigger_pulse()
	if _title_lbl != null:
		_title_lbl.text = "%s — %s" % [DataRegistry.loc("CHAR_PUHFLIX"), DataRegistry.loc(str(spec.get("title_key", "")))]
	if _desc_lbl != null:
		_desc_lbl.text = DataRegistry.loc(str(spec.get("desc_key", "")))
	for i in range(_channel_pills.size()):
		var pill: Button = _channel_pills[i]
		if pill == null:
			continue
		var is_active: bool = (i == _channel)
		if is_active:
			pill.add_theme_stylebox_override("normal", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_normal.png", 0, 0))
			pill.add_theme_stylebox_override("hover", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_hover.png", 0, 0))
			pill.add_theme_stylebox_override("pressed", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_pressed.png", 0, 0))
		else:
			pill.add_theme_stylebox_override("normal", PopuhovoTheme.make_hud_pill_style("ui_hud_pill_normal.png", 0, 0))
			pill.add_theme_stylebox_override("hover", PopuhovoTheme.make_hud_pill_style("ui_hud_pill_hover.png", 0, 0))
			pill.add_theme_stylebox_override("pressed", PopuhovoTheme.make_hud_pill_style("ui_hud_pill_pressed.png", 0, 0))
		if pill.has_meta("pill_label"):
			var plbl: Label = pill.get_meta("pill_label") as Label
			if plbl != null:
				plbl.add_theme_color_override("font_color", PopuhovoTheme.GOLD_ACCENT if is_active else PopuhovoTheme.INK_DARK)
				plbl.add_theme_color_override(
					"font_outline_color",
					Color(0.12, 0.05, 0.02, 0.90) if is_active else Color(1.0, 0.96, 0.86, 0.45)
				)


func _close_puhflix() -> void:
	visible = false
	PopuhovoTheme.sync_modal_lock(get_parent())


func _process(delta: float) -> void:
	if not visible:
		return
	if _screen != null:
		_screen.step_fx(delta)
		_screen.queue_redraw()
	if _text_layer != null:
		_text_layer.queue_redraw()
	if _frame_fx != null:
		_frame_fx.step_fx(delta)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("toggle_pause") or event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_close_puhflix()
	elif event.is_action_pressed("puff") or event.is_action_pressed("move_right"):
		get_viewport().set_input_as_handled()
		_next_channel()
	elif event.is_action_pressed("move_left"):
		get_viewport().set_input_as_handled()
		_prev_channel()
