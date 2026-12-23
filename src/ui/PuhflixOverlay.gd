class_name PuhflixOverlay
extends Control

## Animated Magic Mirror «Пухфликс» modal with 5 live scenic pixel-art broadcasts.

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


class PuhflixScreenCanvas extends Control:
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

	var tex_but_swallow: Array[Texture2D] = []
	var tex_but_blue: Array[Texture2D] = []
	var tex_moth: Array[Texture2D] = []
	var tex_dragonfly: Array[Texture2D] = []
	var tex_bullfinch: Array[Texture2D] = []
	var tex_seed: Texture2D

	func _init() -> void:
		clip_contents = true
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		var pfx := "res://assets/original/puhflix/"
		bg_ballet = load("%sbg_ballet.png" % pfx)
		bg_pond = load("%sbg_pond.png" % pfx)
		bg_puhraoke = load("%sbg_puhraoke.png" % pfx)
		if ResourceLoader.exists("%sbg_kitchen.png" % pfx):
			bg_kitchen = load("%sbg_kitchen.png" % pfx)
		if ResourceLoader.exists("%sbg_cosmos.png" % pfx):
			bg_cosmos = load("%sbg_cosmos.png" % pfx)

		anim_snezhik = _load_anim_set(pfx, "snezhik")
		anim_baby = _load_anim_set(pfx, "player_baby")
		anim_gold = _load_anim_set(pfx, "player_gold")
		anim_royal = _load_anim_set(pfx, "royal_popuh")
		anim_mint = _load_anim_set(pfx, "mint_popuh")

		tex_otsi_sheet = TEX_OTSI_ANIM
		tex_larn_sheet = TEX_LARN_ANIM
		tex_swamp_sheet = TEX_SWAMP_SHEET

		var ui_dir := "res://assets/original/ui/"
		if ResourceLoader.exists("%sportrait_gnezdyuh.png" % ui_dir):
			tex_gnezdyuh_idle = load("%sportrait_gnezdyuh.png" % ui_dir)
		if ResourceLoader.exists("%sportrait_gnezdyuh_blink.png" % ui_dir):
			tex_gnezdyuh_blink = load("%sportrait_gnezdyuh_blink.png" % ui_dir)
		if ResourceLoader.exists("%sportrait_gnezdyuh_talk.png" % ui_dir):
			tex_gnezdyuh_talk = load("%sportrait_gnezdyuh_talk.png" % ui_dir)

		var pie_path := "res://assets/original/icons/dish_berry_pie.png"
		if ResourceLoader.exists(pie_path):
			tex_berry_pie = load(pie_path)

		var wl := "res://assets/original/wildlife/"
		tex_but_swallow = [
			load("%sbutterfly_swallowtail_0.png" % wl),
			load("%sbutterfly_swallowtail_1.png" % wl),
			load("%sbutterfly_swallowtail_2.png" % wl),
		]
		tex_but_blue = [
			load("%sbutterfly_blue_0.png" % wl),
			load("%sbutterfly_blue_1.png" % wl),
			load("%sbutterfly_blue_2.png" % wl),
		]
		tex_moth = [
			load("%smoth_luna_0.png" % wl),
			load("%smoth_luna_1.png" % wl),
		]
		tex_dragonfly = [
			load("%sdragonfly_0.png" % wl),
			load("%sdragonfly_1.png" % wl),
		]
		tex_bullfinch = [
			load("%sbird_bullfinch_fly0.png" % wl),
			load("%sbird_bullfinch_fly1.png" % wl),
		]
		tex_seed = load("%sdandelion_seed.png" % wl)

	func refresh_coronated_sprites() -> void:
		tex_otsi_sheet = TEX_OTSI_ANIM
		tex_larn_sheet = TEX_LARN_ANIM
		queue_redraw()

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
		var idx: int = seq[int(floor(clock * flap_hz)) % 4]
		return frames[idx]

	func _pick_calm_tex(anim: Dictionary, clock: float, talking: bool = false, blink_offset: float = 0.0) -> Texture2D:
		var cyc := fmod(clock + blink_offset, 3.3)
		if cyc < 0.17:
			return anim.get("blink", anim.get("idle", null))
		if talking:
			return anim.get("talk", anim.get("idle", null)) if fmod(clock * 2.6, 1.0) < 0.52 else anim.get("idle", null)
		return anim.get("sway", anim.get("idle", null)) if fmod(clock + blink_offset, 2.4) > 1.2 else anim.get("idle", null)

	func _smoothstep01(x: float) -> float:
		var c := clampf(x, 0.0, 1.0)
		return c * c * (3.0 - 2.0 * c)

	func _draw() -> void:
		var s := size
		if s.x <= 4.0 or s.y <= 4.0:
			return
		var w := s.x
		var h := s.y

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

		_draw_mirror_polish(w, h)

	func _draw_channel_ballet(w: float, h: float) -> void:
		if bg_ballet != null:
			draw_texture_rect(bg_ballet, Rect2(0, 0, w, h), false)
		else:
			draw_rect(Rect2(0, 0, w, h), Color(0.11, 0.16, 0.30, 1.0))

		# Subtle aurora ribbons swaying across the night sky
		for r_idx in range(2):
			var base_y := h * (0.14 + float(r_idx) * 0.09)
			var pts := PackedVector2Array()
			for step in range(9):
				var fx := w * (0.12 + float(step) * 0.095)
				var fy := base_y + sin(t * 0.9 + float(step) * 0.7 + float(r_idx) * 1.6) * 9.0
				pts.append(Vector2(fx, fy))
			for step in range(8, -1, -1):
				var fx := w * (0.12 + float(step) * 0.095)
				var fy := base_y + 12.0 + sin(t * 0.9 + float(step) * 0.7 + float(r_idx) * 1.6) * 7.0
				pts.append(Vector2(fx, fy))
			var col := Color(0.30, 0.92, 0.80, 0.11) if r_idx == 0 else Color(0.72, 0.54, 0.98, 0.10)
			draw_polygon(pts, PackedColorArray([col]))

		# Twinkling 4-point sky stars
		for st_i in range(8):
			var sx := w * (0.22 + float((st_i * 37) % 58) * 0.01)
			var sy := h * (0.07 + float((st_i * 23) % 24) * 0.01)
			var pulse := 0.35 + 0.65 * absf(sin(t * 2.1 + float(st_i) * 1.3))
			_draw_sparkle_star(Vector2(sx, sy), 2.5 + 1.5 * pulse, Color(0.92, 0.97, 1.0, 0.78 * pulse))

		# Distant background Snezhik gliding gracefully across the aurora sky
		var bg_theta := t * 0.85
		var bg_x := w * 0.50 + sin(bg_theta) * (w * 0.28)
		var bg_y := h * 0.27 + cos(bg_theta * 2.0) * 9.0
		var bg_tex := _pick_fly_tex(anim_snezhik, t + 0.3, 4.8)
		_draw_spr_ex(bg_tex, Vector2(bg_x, bg_y), Vector2(0.82, 0.82), cos(bg_theta) < 0.0, Color(0.88, 0.95, 1.0, 0.92))

		# Continuous 10-second aerial duet flight -> smooth landing -> cozy encore -> smooth takeoff
		var phase := fmod(t, 10.0)
		var ground_blend := 0.0
		if phase >= 5.0 and phase < 6.2:
			ground_blend = _smoothstep01((phase - 5.0) / 1.2)
		elif phase >= 6.2 and phase < 8.8:
			ground_blend = 1.0
		elif phase >= 8.8:
			ground_blend = 1.0 - _smoothstep01((phase - 8.8) / 1.2)

		var flight_theta := (phase / 10.0) * TAU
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

		var sn_pos := sn_air.lerp(sn_ice, ground_blend)
		var bb_pos := bb_air.lerp(bb_ice, ground_blend)
		var airborne := ground_blend < 0.85

		var sn_vx := cos(flight_theta)
		var bb_vx := -cos(flight_theta)
		var sn_flip := sn_vx < 0.0 if ground_blend < 0.45 else false
		var bb_flip := bb_vx < 0.0 if ground_blend < 0.45 else true

		var sn_alt := maxf(0.0, sn_ice.y - sn_pos.y)
		var bb_alt := maxf(0.0, bb_ice.y - bb_pos.y)

		var sn_breath := 1.0 + 0.025 * sin(t * 2.4)
		var bb_breath := 1.0 + 0.025 * cos(t * 2.4)
		var sn_scale := Vector2(1.42 * sn_breath, 1.42 * (2.0 - sn_breath))
		var bb_scale := Vector2(1.28 * bb_breath, 1.28 * (2.0 - bb_breath))

		# Theater spotlight beams tracking lead dancers smoothly
		_draw_spotlight(Vector2(w * 0.22, 12.0), Vector2(sn_pos.x, sn_ice.y + 10.0), 34.0, Color(0.84, 0.95, 1.0, 0.10))
		_draw_spotlight(Vector2(w * 0.78, 12.0), Vector2(bb_pos.x, bb_ice.y + 10.0), 30.0, Color(1.0, 0.92, 0.68, 0.10))

		# Expanding icy landing rings after smooth touchdown
		if phase >= 5.9 and phase <= 7.2:
			var ring_p := clampf((phase - 5.9) / 1.0, 0.0, 1.0)
			var ra := (1.0 - ring_p) * 0.72
			_draw_ellipse_ring(Vector2(sn_ice.x, sn_ice.y + 22.0), 14.0 + ring_p * 26.0, 4.0 + ring_p * 7.0, Color(0.82, 0.96, 1.0, ra))
			_draw_ellipse_ring(Vector2(bb_ice.x, bb_ice.y + 20.0), 12.0 + ring_p * 24.0, 4.0 + ring_p * 6.0, Color(0.82, 0.96, 1.0, ra))

		# Ground shadows + ice reflections directly below each dancer's floor projection
		var sn_ref_alpha := clampf(0.26 - sn_alt * 0.0025, 0.07, 0.26)
		var bb_ref_alpha := clampf(0.24 - bb_alt * 0.0025, 0.07, 0.24)
		_draw_ground_shadow(Vector2(sn_pos.x, sn_ice.y + 22.0), maxf(10.0, 22.0 - sn_alt * 0.14), 5.0, sn_ref_alpha)
		_draw_ground_shadow(Vector2(bb_pos.x, bb_ice.y + 20.0), maxf(9.0, 20.0 - bb_alt * 0.14), 4.5, bb_ref_alpha)

		var baby_anim := anim_gold if FluffSystem.is_gold_crown() else anim_baby
		var encore_smile := ground_blend > 0.85
		var sn_tex := _pick_fly_tex(anim_snezhik, t, 5.8) if airborne else _pick_calm_tex(anim_snezhik, t, encore_smile, 0.0)
		var bb_tex := _pick_fly_tex(baby_anim, t + 0.18, 5.8) if airborne else _pick_calm_tex(baby_anim, t, encore_smile, 1.1)

		_draw_spr_ex(sn_tex, Vector2(sn_pos.x, sn_ice.y + 30.0 + sn_alt * 0.12), Vector2(sn_scale.x, sn_scale.y * 0.42), sn_flip, Color(0.75, 0.92, 1.0, sn_ref_alpha), true)
		_draw_spr_ex(bb_tex, Vector2(bb_pos.x, bb_ice.y + 28.0 + bb_alt * 0.12), Vector2(bb_scale.x, bb_scale.y * 0.42), bb_flip, Color(0.75, 0.92, 1.0, bb_ref_alpha), true)

		# Foreground ballet dancers
		if sn_pos.y <= bb_pos.y:
			_draw_spr_ex(sn_tex, sn_pos, sn_scale, sn_flip, Color.WHITE)
			_draw_spr_ex(bb_tex, bb_pos, bb_scale, bb_flip, Color.WHITE)
		else:
			_draw_spr_ex(bb_tex, bb_pos, bb_scale, bb_flip, Color.WHITE)
			_draw_spr_ex(sn_tex, sn_pos, sn_scale, sn_flip, Color.WHITE)

		# Gentle celebratory notes rising during encore
		if encore_smile:
			var font := PopuhovoTheme.get_bold_font()
			for n_i in range(4):
				var np := clampf((phase - 6.3 - float(n_i) * 0.30) / 1.8, 0.0, 1.0)
				if np > 0.0 and np < 1.0 and font != null:
					var nx := (sn_pos.x if n_i % 2 == 0 else bb_pos.x) + sin(t * 2.6 + float(n_i)) * 10.0
					var ny := h * 0.56 - np * 36.0
					draw_string(font, Vector2(nx, ny), "♪" if n_i % 2 == 0 else "✦", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1.0, 0.92, 0.48, sin(np * PI)))

		# 2 luna moths circling upper lanterns
		for m_i in range(2):
			var cx := w * (0.18 if m_i == 0 else 0.82) + cos(t * 1.4 + float(m_i) * 2.1) * 18.0
			var cy := h * 0.24 + sin(t * 2.0 + float(m_i)) * 10.0
			var m_tex: Texture2D = tex_moth[int(t * 4.5 + float(m_i)) % tex_moth.size()]
			_draw_spr_ex(m_tex, Vector2(cx, cy), Vector2(1.4, 1.4), sin(t * 1.4 + float(m_i) * 2.1) > 0.0, Color(0.95, 1.0, 0.95, 0.94))

		# Multi-depth snowfall
		for i in range(22):
			var fx := fmod(float(i * 47) + t * 10.0 + sin(t + float(i)) * 7.0, w)
			var fy := fmod(float(i * 29) + t * (14.0 + float(i % 3) * 5.0), h)
			draw_rect(Rect2(roundf(fx), roundf(fy), 2.0, 2.0), Color(0.86, 0.95, 1.0, 0.62))
		for i in range(9):
			var fx := fmod(float(i * 73) + t * 15.0 + cos(t * 0.9 + float(i)) * 9.0, w)
			var fy := fmod(float(i * 41) + t * (21.0 + float(i % 2) * 7.0), h)
			_draw_sparkle_star(Vector2(fx, fy), 2.3, Color(0.95, 0.99, 1.0, 0.82))

	func _draw_channel_pond(w: float, h: float) -> void:
		if bg_pond != null:
			draw_texture_rect(bg_pond, Rect2(0, 0, w, h), false)
		else:
			draw_rect(Rect2(0, 0, w, h), Color(0.42, 0.68, 0.32, 1.0))

		# Animated sunlit pond shimmer bars + concentric water ripples
		for sh_i in range(9):
			var shx := w * (0.36 + float((sh_i * 19) % 52) * 0.01) + sin(t * 1.4 + float(sh_i)) * 8.0
			var shy := h * (0.58 + float(sh_i % 5) * 0.05)
			var shw := 10.0 + sin(t * 2.5 + float(sh_i)) * 5.0
			var sha := 0.22 + 0.18 * sin(t * 2.8 + float(sh_i) * 1.2)
			draw_rect(Rect2(roundf(shx), roundf(shy), roundf(shw), 2.0), Color(0.90, 1.0, 0.96, maxf(0.05, sha)))

		var ripple_spots := [Vector2(w * 0.62, h * 0.72), Vector2(w * 0.78, h * 0.66), Vector2(w * 0.50, h * 0.76)]
		for r_i in range(ripple_spots.size()):
			var rp := fmod(t * 0.55 + float(r_i) * 0.34, 1.0)
			var spot: Vector2 = ripple_spots[r_i]
			_draw_ellipse_ring(spot, 6.0 + rp * 20.0, 2.0 + rp * 6.0, Color(0.86, 0.98, 1.0, (1.0 - rp) * 0.45))

		# Bullfinch flying gracefully across the upper sky
		var bfx := w - fmod(t * 34.0, w + 56.0) + 28.0
		var bfy := h * 0.18 + sin(t * 2.2) * 7.0
		var bf_tex: Texture2D = tex_bullfinch[int(t * 6.0) % tex_bullfinch.size()]
		_draw_spr_ex(bf_tex, Vector2(bfx, bfy), Vector2(1.5, 1.5), true, Color.WHITE)

		# Anchor (Королевский / Суетун) reporting steadily from left mossy bank (no boxy artifacts!)
		var roy_talk := fmod(t, 4.6) < 3.4
		var roy_tex := _pick_calm_tex(anim_royal, t, roy_talk, 0.4)
		var roy_breath := 1.0 + 0.025 * sin(t * 2.8)
		var roy_pos := Vector2(w * 0.21, h * 0.64)
		var roy_sq := Vector2(1.45 * roy_breath, 1.45 * (2.0 - roy_breath))
		_draw_ground_shadow(Vector2(w * 0.21, h * 0.77), 24.0, 5.5, 0.30)
		_draw_spr_ex(roy_tex, roy_pos, roy_sq, false, Color.WHITE)

		# Gentle expressive speech cue floating above anchor
		var pop_p := fmod(t, 3.6) / 3.6
		var font := PopuhovoTheme.get_bold_font()
		if pop_p < 0.44 and font != null:
			var qa := sin((pop_p / 0.44) * PI)
			var quote := "«Пи-пи!»" if int(t / 3.6) % 2 == 0 else "«Мух!»"
			draw_string(font, Vector2(w * 0.17, h * 0.42 - pop_p * 14.0), quote, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1.0, 0.96, 0.78, qa))

		# Мятный попух flying smoothly in figure-8 glide over the pond & pink lilies
		var mp_ang := t * 0.95
		var mx := w * 0.70 + sin(mp_ang) * (w * 0.12)
		var my := h * 0.43 + sin(mp_ang * 2.0) * 11.0
		var mint_tex := _pick_fly_tex(anim_mint, t, 5.4)
		var m_alt := maxf(0.0, h * 0.70 - my)
		_draw_ground_shadow(Vector2(mx, h * 0.71), maxf(10.0, 20.0 - m_alt * 0.12), 4.5, 0.20)
		_draw_spr_ex(mint_tex, Vector2(mx, h * 0.75), Vector2(1.12, 0.42), cos(mp_ang) < 0.0, Color(0.75, 0.95, 1.0, 0.20), true)
		_draw_spr_ex(mint_tex, Vector2(mx, my), Vector2(1.15, 1.15), cos(mp_ang) < 0.0, Color.WHITE)

		# 2 calm butterflies gliding over water lilies
		var flap_seq: Array[int] = [0, 1, 2, 1]
		var bx1 := w * 0.56 + cos(t * 1.1) * 42.0
		var by1 := h * 0.54 + sin(t * 2.0) * 12.0
		var f1: int = flap_seq[int(t * 3.6) % 4]
		_draw_spr_ex(tex_but_swallow[f1], Vector2(bx1, by1), Vector2(1.45, 1.45), sin(t * 1.1) > 0.0, Color.WHITE)

		var bx2 := w * 0.74 + sin(t * 0.9 + 1.4) * 34.0
		var by2 := h * 0.50 + cos(t * 1.7) * 10.0
		var f2: int = flap_seq[int(t * 3.2 + 2.0) % 4]
		_draw_spr_ex(tex_but_blue[f2], Vector2(bx2, by2), Vector2(1.4, 1.4), cos(t * 0.9 + 1.4) < 0.0, Color.WHITE)

		# Dragonfly hovering smoothly over pond
		var df_t := fmod(t, 5.2)
		var df_x := lerpf(w * 0.38, w * 0.84, _smoothstep01(df_t / 2.2)) if df_t < 2.2 else (w * 0.84 if df_t < 3.6 else lerpf(w * 0.84, w * 0.38, _smoothstep01((df_t - 3.6) / 1.6)))
		var df_y := h * 0.62 + sin(t * 4.0) * 3.0
		var df_tex: Texture2D = tex_dragonfly[int(t * 9.0) % tex_dragonfly.size()]
		_draw_spr_ex(df_tex, Vector2(df_x, df_y), Vector2(1.3, 1.3), df_t >= 3.6, Color.WHITE)

		# 8 drifting dandelion seeds
		for ds_i in range(8):
			var dx := fmod(float(ds_i * 67) + t * (12.0 + float(ds_i % 3) * 3.0), w + 24.0) - 12.0
			var dy := fmod(float(ds_i * 31) + sin(t * 1.2 + float(ds_i)) * 14.0 + t * 5.0, h - 28.0)
			_draw_spr_ex(tex_seed, Vector2(dx, dy), Vector2(1.2, 1.2), false, Color(1.0, 1.0, 0.94, 0.82))

		# Live TV badge top-left
		draw_rect(Rect2(10, 10, 136, 22), Color(0.11, 0.07, 0.04, 0.82))
		draw_rect(Rect2(10, 10, 136, 22), Color(0.95, 0.78, 0.34, 0.85), false, 1.5)
		var rec_a := 0.45 + 0.55 * absf(sin(t * 2.8))
		draw_circle(Vector2(21, 21), 4.0, Color(0.96, 0.24, 0.20, rec_a))
		if font != null:
			draw_string(font, Vector2(30, 26), "ПРЯМОЙ ЭФИР", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.96, 0.86, 1.0))

		# Bottom news ticker ribbon
		draw_rect(Rect2(0, h - 24, w, 24), Color(0.14, 0.08, 0.04, 0.88))
		draw_rect(Rect2(0, h - 25, w, 2), Color(0.94, 0.78, 0.34, 0.85))
		var ticker := "ПУХ-НОВОСТИ: У Волшебного пруда распустились розовые кувшинки  •  В пекарне испекли свежий брусничный пирог  •  Вечером ждут лунных мотыльков  •  Погода в Попухово: пушисто и тепло!     "
		if font != null:
			var tw := maxf(400.0, font.get_string_size(ticker, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x)
			var offset := fmod(t * 48.0, tw)
			draw_string(font, Vector2(-offset, h - 7), ticker, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1.0, 0.94, 0.76, 1.0))
			draw_string(font, Vector2(tw - offset, h - 7), ticker, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1.0, 0.94, 0.76, 1.0))

	func _draw_channel_puhraoke(w: float, h: float) -> void:
		if bg_puhraoke != null:
			draw_texture_rect(bg_puhraoke, Rect2(0, 0, w, h), false)
		else:
			draw_rect(Rect2(0, 0, w, h), Color(0.18, 0.14, 0.30, 1.0))

		var beat := t * 2.8

		# 3 sweeping stage spotlights synchronized with melody
		var beam_specs := [
			[Vector2(w * 0.30, 22.0), w * 0.46 + sin(t * 1.2) * 48.0, Color(1.0, 0.84, 0.38, 0.11)],
			[Vector2(w * 0.50, 16.0), w * 0.50 + cos(t * 1.0) * 24.0, Color(1.0, 0.64, 0.82, 0.10)],
			[Vector2(w * 0.70, 22.0), w * 0.54 - sin(t * 1.2) * 48.0, Color(0.56, 0.88, 1.0, 0.10)],
		]
		for bs: Array in beam_specs:
			_draw_spotlight(bs[0] as Vector2, Vector2(float(bs[1]), h * 0.66), 34.0, bs[2] as Color)

		# Lead singer (Мятный мио-тенор): calm verse singing on stage -> celebratory hovering flight during chorus
		var c_phase := fmod(t, 8.0)
		var hover_lift := 0.0
		var is_hovering := false
		if c_phase >= 4.0 and c_phase <= 7.0:
			is_hovering = true
			hover_lift = sin(((c_phase - 4.0) / 3.0) * PI) * 26.0

		var sing_sway := sin(t * 1.8) * 9.0
		var mx := w * 0.50 + sing_sway
		var my := h * 0.52 - hover_lift
		var m_tex := _pick_fly_tex(anim_mint, t, 6.0) if is_hovering else _pick_calm_tex(anim_mint, t, true, 0.2)
		var m_breath := 1.0 + 0.03 * sin(beat * 2.0)
		var sq := Vector2(1.38 * m_breath, 1.38 * (2.0 - m_breath))

		_draw_ground_shadow(Vector2(mx, h * 0.63), maxf(10.0, 20.0 - hover_lift * 0.25), 5.0, clampf(0.32 - hover_lift * 0.005, 0.12, 0.32))
		_draw_spr_ex(m_tex, Vector2(mx, my), sq, false, Color.WHITE)

		# Expanding golden vocal sound rings & rising musical notes
		var wave_p := fmod(t * 1.4, 1.0)
		draw_arc(Vector2(mx, my - 10.0), 18.0 + wave_p * 26.0, -PI * 0.85, -PI * 0.15, 16, Color(1.0, 0.90, 0.44, (1.0 - wave_p) * 0.52), 2.0)

		var font := PopuhovoTheme.get_bold_font()
		var note_cols := [
			Color(1.0, 0.88, 0.36, 0.95),
			Color(0.68, 0.94, 1.0, 0.95),
			Color(1.0, 0.68, 0.86, 0.95),
		]
		for i in range(7):
			var np := fmod(t * 0.40 + float(i) * 0.15, 1.0)
			var nx := w * 0.40 + float(i) * (w * 0.035) + sin(t * 2.2 + float(i)) * 11.0
			var ny := h * 0.46 - np * (h * 0.34)
			if font != null:
				var col: Color = note_cols[i % note_cols.size()]
				col.a = sin(np * PI) * 0.95
				draw_string(font, Vector2(nx, ny), "♪" if i % 2 == 0 else "♫", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, col)

		# Cheering Popushok audience swaying smoothly along foreground clearing
		var baby_anim := anim_gold if FluffSystem.is_gold_crown() else anim_baby
		var audience := [
			[w * 0.17, 0.0, anim_snezhik, false],
			[w * 0.33, 1.1, baby_anim, false],
			[w * 0.82, 2.2, anim_mint, true],
		]
		for a_idx in range(audience.size()):
			var aud: Array = audience[a_idx]
			var ax := float(aud[0])
			var ph := float(aud[1])
			var ay := h * 0.75 + sin(beat + ph) * 2.5
			var a_anim: Dictionary = aud[2]
			var atex := _pick_calm_tex(a_anim, t, false, ph)
			_draw_ground_shadow(Vector2(ax, h * 0.84), 14.0, 4.0, 0.28)
			_draw_spr_ex(atex, Vector2(ax, ay), Vector2(0.98, 0.98), bool(aud[3]), Color.WHITE)
			var cp := fmod(t * 0.55 + ph * 0.3, 1.0)
			if cp < 0.55 and font != null:
				var ca := sin((cp / 0.55) * PI)
				draw_string(font, Vector2(ax - 4.0, ay - 22.0 - cp * 24.0), "★" if a_idx % 2 == 0 else "♥", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.82, 0.48, ca))

		# Fireflies & luna moths
		for m_i in range(2):
			var lx := w * (0.20 if m_i == 0 else 0.80) + cos(t * 1.4 + float(m_i) * 2.0) * 16.0
			var ly := h * 0.35 + sin(t * 2.0 + float(m_i)) * 8.0
			var moth_tex: Texture2D = tex_moth[int(t * 4.2 + float(m_i)) % tex_moth.size()]
			_draw_spr_ex(moth_tex, Vector2(lx, ly), Vector2(1.3, 1.3), sin(t * 1.4 + float(m_i) * 2.0) > 0.0, Color.WHITE)

		for j in range(14):
			var fx := fmod(float(j * 59) + sin(t * 0.9 + float(j)) * 22.0, w)
			var fy := h * 0.24 + fmod(float(j * 37), h * 0.56) + cos(t * 1.3 + float(j)) * 12.0
			var fa := 0.35 + 0.65 * absf(sin(t * 2.2 + float(j) * 1.7))
			draw_circle(Vector2(fx, fy), 4.0, Color(1.0, 0.86, 0.34, 0.20 * fa))
			draw_rect(Rect2(roundf(fx) - 1.0, roundf(fy) - 1.0, 2.0, 2.0), Color(1.0, 0.96, 0.68, fa))

		# Karaoke sing-along lyric bar
		draw_rect(Rect2(0, h - 24, w, 24), Color(0.10, 0.06, 0.14, 0.88))
		draw_rect(Rect2(0, h - 25, w, 2), Color(0.94, 0.78, 0.34, 0.85))
		if font != null:
			var lyric := "♪ Пиии-мух-мух, пушистый луг — поёт Попухово вокруг! ♪"
			var l_size := font.get_string_size(lyric, HORIZONTAL_ALIGNMENT_LEFT, -1, 14)
			var lx := roundf((w - l_size.x) * 0.5)
			var ly := h - 7.0
			draw_string(font, Vector2(lx, ly), lyric, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.90, 0.84, 0.72, 0.70))
			var kp := fmod(t * 0.16, 1.0)
			var k_count := int(roundf(kp * float(lyric.length())))
			if k_count > 0:
				draw_string(font, Vector2(lx, ly), lyric.substr(0, k_count), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1.0, 0.90, 0.42, 1.0))

	func _draw_channel_kitchen(w: float, h: float) -> void:
		if bg_kitchen != null:
			draw_texture_rect(bg_kitchen, Rect2(0, 0, w, h), false)
		else:
			draw_rect(Rect2(0, 0, w, h), Color(0.28, 0.16, 0.09, 1.0))

		# Flickering warm brick-oven firelight on the left + cozy wall sconce halos
		var flicker := 0.72 + 0.28 * sin(t * 7.4) * cos(t * 4.9)
		var oven_pos := Vector2(w * 0.195, h * 0.575)
		draw_circle(oven_pos, 46.0 + flicker * 8.0, Color(1.0, 0.54, 0.16, 0.13 * flicker))
		draw_circle(oven_pos, 26.0 + flicker * 5.0, Color(1.0, 0.74, 0.26, 0.20 * flicker))
		draw_circle(oven_pos + Vector2(0.0, 4.0), 13.0 + flicker * 3.0, Color(1.0, 0.92, 0.56, 0.24 * flicker))
		for s_x: float in [w * 0.33, w * 0.67]:
			draw_circle(Vector2(s_x, h * 0.42), 14.0 + flicker * 3.0, Color(1.0, 0.80, 0.36, 0.14 * flicker))

		# Tiny glowing embers drifting gently upward from the brick oven
		for e_i in range(8):
			var ep := fmod(t * 0.55 + float(e_i) * 0.14, 1.0)
			var ex := oven_pos.x + sin(t * 2.8 + float(e_i) * 1.9) * 14.0 + (float(e_i % 3) - 1.0) * 6.0
			var ey := oven_pos.y + 8.0 - ep * 42.0
			var ea := sin(ep * PI) * 0.85
			draw_rect(Rect2(roundf(ex), roundf(ey), 2.0, 2.0), Color(1.0, 0.84, 0.34, ea))

		# Otsi baking behind the oak pastry counter — animated Row 2 (pie_bake: hold -> sniff -> beam -> chuckle)
		var otsi_bob := sin(t * 2.8) * 2.0
		var otsi_breath := 1.0 + 0.020 * sin(t * 2.8)
		var otsi_cyc := fmod(t, 3.4)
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
		var gn_talk := fmod(t, 4.0) < 2.3
		var gn_cyc := fmod(t + 0.7, 3.4)
		var gn_tex: Texture2D = tex_gnezdyuh_idle
		if gn_cyc < 0.16 and tex_gnezdyuh_blink != null:
			gn_tex = tex_gnezdyuh_blink
		elif gn_talk and fmod(t * 2.6, 1.0) < 0.50 and tex_gnezdyuh_talk != null:
			gn_tex = tex_gnezdyuh_talk
		var gn_bob := sin(t * 2.5 + 1.1) * 2.2
		var gn_breath := 1.0 + 0.024 * cos(t * 2.5)
		var gn_pos := Vector2(w * 0.665, h * 0.655 + gn_bob)
		if gn_tex != null:
			_draw_spr_ex(gn_tex, gn_pos, Vector2(1.26 * gn_breath, 1.26 * (2.0 - gn_breath)), true, Color.WHITE)
		else:
			var fallback_tex := _pick_calm_tex(anim_royal, t, gn_talk, 0.5)
			_draw_spr_ex(fallback_tex, gn_pos, Vector2(1.25, 1.25), true, Color.WHITE)

		# Playful little Popushok helper fluttering near the upper bakery rafters
		var helper_anim := anim_gold if FluffSystem.is_gold_crown() else anim_baby
		var h_ang := t * 1.15
		var hx := w * 0.79 + sin(h_ang) * 22.0
		var hy := h * 0.34 + cos(h_ang * 2.0) * 7.0
		var helper_tex := _pick_fly_tex(helper_anim, t, 5.8)
		_draw_spr_ex(helper_tex, Vector2(hx, hy), Vector2(0.88, 0.88), cos(h_ang) < 0.0, Color.WHITE)

		# Steaming golden berry pie presented center-counter with warm aura & aroma swirls
		var pie_lift := sin(t * 2.2) * 1.8
		var pie_pos := Vector2(w * 0.55, h * 0.765 - absf(pie_lift))
		_draw_ground_shadow(Vector2(w * 0.55, h * 0.805), 22.0, 5.0, 0.28)
		draw_circle(pie_pos, 26.0, Color(1.0, 0.86, 0.42, 0.14 + 0.05 * sin(t * 3.0)))
		if tex_berry_pie != null:
			_draw_spr_ex(tex_berry_pie, pie_pos, Vector2(1.48, 1.48), false, Color.WHITE)

		# Rising golden aroma swirls above the fresh berry pie and side loaves
		for sw_i in range(4):
			var sp_prog := fmod(t * 0.42 + float(sw_i) * 0.25, 1.0)
			var base_x := pie_pos.x + (float(sw_i) - 1.5) * 9.0
			var base_y := pie_pos.y - 12.0 - sp_prog * 34.0
			var swirl_pts := PackedVector2Array()
			for seg in range(7):
				var sy := base_y - float(seg) * 4.5
				var sx := base_x + sin(t * 3.2 + float(sw_i) * 1.4 + float(seg) * 0.85) * 5.0
				swirl_pts.append(Vector2(sx, sy))
			var sw_alpha := sin(sp_prog * PI) * 0.56
			draw_polyline(swirl_pts, Color(1.0, 0.93, 0.70, sw_alpha), 1.8)

		# Floating culinary sparkles & cozy exclamations
		var font := PopuhovoTheme.get_bold_font()
		var cue_p := fmod(t, 3.8) / 3.8
		if cue_p < 0.55 and font != null:
			var ca := sin((cue_p / 0.55) * PI)
			var cue_idx := int(t / 3.8) % 3
			var cue_txt := "✦ Мята!" if cue_idx == 0 else ("✦ Корица!" if cue_idx == 1 else "♪ Ммм, пирог!")
			var cue_x := w * 0.50 if cue_idx == 2 else w * 0.62
			draw_string(font, Vector2(cue_x, h * 0.43 - cue_p * 18.0), cue_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.94, 0.66, ca))

		for sp_k in range(6):
			var kp := fmod(t * 0.48 + float(sp_k) * 0.17, 1.0)
			var kx := pie_pos.x + sin(t * 2.0 + float(sp_k) * 1.7) * 34.0
			var ky := pie_pos.y - 14.0 - kp * 46.0
			_draw_sparkle_star(Vector2(kx, ky), 2.5, Color(1.0, 0.92, 0.54, sin(kp * PI) * 0.85))

		# Live TV badge top-left: «В ЭФИРЕ · ПЕКАРНЯ»
		draw_rect(Rect2(10, 10, 178, 22), Color(0.16, 0.08, 0.04, 0.84))
		draw_rect(Rect2(10, 10, 178, 22), Color(0.96, 0.76, 0.34, 0.88), false, 1.5)
		var live_a := 0.45 + 0.55 * absf(sin(t * 3.0))
		draw_circle(Vector2(21, 21), 4.0, Color(0.98, 0.30, 0.18, live_a))
		if font != null:
			draw_string(font, Vector2(30, 26), "В ЭФИРЕ · ПЕКАРНЯ", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.95, 0.82, 1.0))

		# Slim cozy recipe ticker along the wooden counter front
		draw_rect(Rect2(0, h - 22, w, 22), Color(0.14, 0.07, 0.03, 0.88))
		draw_rect(Rect2(0, h - 23, w, 2), Color(0.96, 0.78, 0.34, 0.85))
		if font != null:
			var ticker := (
				"КУХНЯ ОЦИ И ГНЕЗДЮХА · ВЫПУСК КОРОНАЦИИ: Праздничный брусничный пирог для Золотого Короля и Снежинки  •  Щепотка мяты и корицы  •  Главный секрет теста — капля пушистой радости!     "
				if FluffSystem.is_coronated()
				else "КУХНЯ ОЦИ И ГНЕЗДЮХА: Свежий брусничный пирог из печи  •  Щепотка мяты и корицы  •  Главный секрет теста — капля пушистой радости!     "
			)
			var tw := maxf(400.0, font.get_string_size(ticker, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x)
			var offset := fmod(t * 44.0, tw)
			draw_string(font, Vector2(-offset, h - 6), ticker, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.93, 0.74, 1.0))
			draw_string(font, Vector2(tw - offset, h - 6), ticker, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.93, 0.74, 1.0))

	func _draw_channel_cosmos(w: float, h: float) -> void:
		if bg_cosmos != null:
			draw_texture_rect(bg_cosmos, Rect2(0, 0, w, h), false)
		else:
			draw_rect(Rect2(0, 0, w, h), Color(0.07, 0.10, 0.22, 1.0))

		# Gently shimmering translucent aurora wave overlay across the night sky
		for r_idx in range(2):
			var base_y := h * (0.13 + float(r_idx) * 0.095)
			var pts := PackedVector2Array()
			for step in range(10):
				var fx := w * (0.06 + float(step) * 0.098)
				var fy := base_y + sin(t * 0.8 + float(step) * 0.65 + float(r_idx) * 1.7) * 8.5
				pts.append(Vector2(fx, fy))
			for step in range(9, -1, -1):
				var fx := w * (0.06 + float(step) * 0.098)
				var fy := base_y + 13.0 + sin(t * 0.8 + float(step) * 0.65 + float(r_idx) * 1.7) * 6.5
				pts.append(Vector2(fx, fy))
			var pulse_a := 0.08 + 0.05 * sin(t * 1.2 + float(r_idx) * 1.5)
			var col := Color(0.28, 0.96, 0.82, pulse_a) if r_idx == 0 else Color(0.68, 0.54, 1.0, pulse_a)
			draw_polygon(pts, PackedColorArray([col]))

		# Twinkling stars across the northern horizon
		for st_i in range(10):
			var sx := w * (0.14 + float((st_i * 41) % 74) * 0.01)
			var sy := h * (0.06 + float((st_i * 19) % 28) * 0.01)
			var sp := 0.35 + 0.65 * absf(sin(t * 2.0 + float(st_i) * 1.4))
			_draw_sparkle_star(Vector2(sx, sy), 2.0 + 1.5 * sp, Color(0.92, 0.97, 1.0, 0.80 * sp))

		# Animated streaking golden shooting stars across the night sky
		for m_i in range(3):
			var cyc := fmod(t * 0.34 + float(m_i) * 0.37, 1.0)
			if cyc < 0.38:
				var mp := cyc / 0.38
				var start_p := Vector2(w * (0.76 - float(m_i) * 0.16), h * (0.07 + float(m_i) * 0.04))
				var end_p := start_p + Vector2(-w * 0.34, h * 0.24)
				var head := start_p.lerp(end_p, mp)
				var tail := start_p.lerp(end_p, maxf(0.0, mp - 0.24))
				var ma := sin(mp * PI)
				draw_line(tail, head, Color(1.0, 0.88, 0.46, 0.42 * ma), 2.4)
				draw_line(tail.lerp(head, 0.55), head, Color(1.0, 0.97, 0.82, 0.88 * ma), 1.4)
				_draw_sparkle_star(head, 3.8 * ma, Color(1.0, 0.96, 0.72, ma))

		# Warm pulsing terrace lantern glow on the right pillar
		var lamp_pos := Vector2(w * 0.845, h * 0.505)
		var lamp_p := 0.82 + 0.18 * sin(t * 3.1)
		draw_circle(lamp_pos, 24.0 * lamp_p, Color(1.0, 0.78, 0.34, 0.14 * lamp_p))
		draw_circle(lamp_pos, 11.0 * lamp_p, Color(1.0, 0.92, 0.60, 0.22 * lamp_p))

		# Swamp Master whispering starry tales on the left of the observatory terrace
		var sm_pos := Vector2(w * 0.365, h * 0.625)
		var sm_breath := 1.0 + 0.02 * sin(t * 2.1)
		var sm_frame := int(floor(t * 1.8)) % 4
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
		var larn_breath := 1.0 + 0.02 * cos(t * 2.0)
		var larn_cyc := fmod(t, 8.0)
		var larn_row: int = 3
		var larn_col: int = 0
		var frost_boost := 0.0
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
			var f_t := larn_cyc - 4.4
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
		var hero_anim := anim_gold if FluffSystem.is_gold_crown() else anim_baby
		var p_ang := t * 0.85
		var px := w * 0.505 + sin(p_ang) * 24.0
		var py := h * 0.455 + sin(p_ang * 2.0) * 8.5
		var p_tex := _pick_fly_tex(hero_anim, t, 4.8)
		_draw_ground_shadow(Vector2(px, h * 0.815), 14.0, 4.0, 0.22)
		draw_circle(Vector2(px, py - 4.0), 22.0, Color(1.0, 0.90, 0.48, 0.13 + 0.05 * sin(t * 2.6)))
		_draw_spr_ex(p_tex, Vector2(px, py), Vector2(1.08, 1.08), cos(p_ang) < 0.0, Color.WHITE)

		# Luna moth gently circling the warm observatory lantern
		if not tex_moth.is_empty():
			var mx := lamp_pos.x + cos(t * 1.5) * 18.0
			var my := lamp_pos.y - 6.0 + sin(t * 2.2) * 10.0
			var m_tex: Texture2D = tex_moth[int(t * 4.2) % tex_moth.size()]
			_draw_spr_ex(m_tex, Vector2(mx, my), Vector2(1.25, 1.25), sin(t * 1.5) > 0.0, Color(0.96, 1.0, 0.94, 0.92))

		# Soft glowing fireflies drifting across the night terrace
		for f_i in range(14):
			var fx := fmod(float(f_i * 63) + sin(t * 0.85 + float(f_i)) * 20.0 + t * 4.5, w)
			var fy := h * 0.28 + fmod(float(f_i * 39), h * 0.52) + cos(t * 1.2 + float(f_i)) * 10.0
			var fa := 0.30 + 0.70 * absf(sin(t * 2.1 + float(f_i) * 1.6))
			var f_col := Color(0.56, 0.98, 0.86, 0.20 * fa) if f_i % 2 == 0 else Color(1.0, 0.88, 0.44, 0.20 * fa)
			var c_col := Color(0.88, 1.0, 0.96, fa) if f_i % 2 == 0 else Color(1.0, 0.97, 0.76, fa)
			draw_circle(Vector2(fx, fy), 4.2, f_col)
			draw_rect(Rect2(roundf(fx) - 1.0, roundf(fy) - 1.0, 2.0, 2.0), c_col)

		# Soft whispered fairytale cue above Swamp Master
		var font := PopuhovoTheme.get_bold_font()
		var story_p := fmod(t, 4.8) / 4.8
		if story_p < 0.52 and font != null:
			var sa := sin((story_p / 0.52) * PI)
			var story_txt := "✦ Новые короны зажигаются..." if int(t / 4.8) % 2 == 0 else "✦ Загадай желание!"
			draw_string(font, Vector2(w * 0.22, h * 0.36 - story_p * 14.0), story_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.86, 0.96, 1.0, sa))

		# Night broadcast badge top-left: «НОЧНОЙ ЭФИР · ЗВЕЗДОПАД»
		draw_rect(Rect2(10, 10, 214, 22), Color(0.06, 0.08, 0.18, 0.84))
		draw_rect(Rect2(10, 10, 214, 22), Color(0.58, 0.90, 0.96, 0.84), false, 1.5)
		var star_a := 0.50 + 0.50 * absf(sin(t * 2.4))
		_draw_sparkle_star(Vector2(21, 21), 4.2, Color(1.0, 0.92, 0.48, star_a))
		if font != null:
			draw_string(font, Vector2(30, 26), "НОЧНОЙ ЭФИР · ЗВЕЗДОПАД", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.92, 0.97, 1.0, 1.0))

		# Bottom starry night caption bar
		draw_rect(Rect2(0, h - 22, w, 22), Color(0.05, 0.07, 0.16, 0.88))
		draw_rect(Rect2(0, h - 23, w, 2), Color(0.56, 0.88, 0.96, 0.78))
		if font != null:
			var night_line := "✦ Ночная обсерватория · Сказки Хозяина болот и Ларна под звездопадом ✦"
			var n_size := font.get_string_size(night_line, HORIZONTAL_ALIGNMENT_LEFT, -1, 13)
			var nx := roundf((w - n_size.x) * 0.5)
			draw_string(font, Vector2(nx, h - 6), night_line, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.90, 0.96, 1.0, 0.96))

	func _draw_mirror_polish(w: float, h: float) -> void:
		var sheen_t := fmod(t, 5.5)
		if sheen_t < 1.1:
			var sx := lerpf(-80.0, w + 80.0, sheen_t / 1.1)
			var pts := PackedVector2Array([
				Vector2(sx, 0),
				Vector2(sx + 26.0, 0),
				Vector2(sx - 54.0, h),
				Vector2(sx - 80.0, h),
			])
			draw_polygon(pts, PackedColorArray([Color(1.0, 1.0, 1.0, 0.12)]))
		else:
			draw_line(Vector2(18, 8), Vector2(58, 48), Color(1.0, 1.0, 1.0, 0.12), 2.5)
			draw_line(Vector2(36, 8), Vector2(54, 26), Color(1.0, 1.0, 1.0, 0.09), 1.5)

		if switch_fx > 0.0:
			draw_rect(Rect2(0, 0, w, h), Color(0.68, 0.92, 1.0, switch_fx * 0.34))
			for sp_i in range(8):
				var sp_x := w * (0.14 + float((sp_i * 29) % 72) * 0.01)
				var sp_y := h * (0.18 + float((sp_i * 41) % 64) * 0.01)
				_draw_sparkle_star(Vector2(sp_x, sp_y), 5.0 * switch_fx, Color(1.0, 0.95, 0.72, switch_fx))

		# Channel indicator pips top-right (● ○ ○ ○ ○)
		var pip_count: int = CHANNELS.size()
		var pip_step: float = 11.0
		var box_w: float = float(pip_count) * pip_step + 16.0
		var box_x: float = w - box_w - 10.0
		draw_rect(Rect2(box_x, 10.0, box_w, 18.0), Color(0.08, 0.06, 0.10, 0.76))
		draw_rect(Rect2(box_x, 10.0, box_w, 18.0), Color(0.95, 0.78, 0.34, 0.45), false, 1.0)
		for c_i in range(pip_count):
			var px := box_x + 13.0 + float(c_i) * pip_step
			var active := c_i == channel
			draw_circle(Vector2(px, 19.0), 3.2 if active else 2.2, Color(1.0, 0.88, 0.38, 0.98) if active else Color(0.75, 0.82, 0.90, 0.55))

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
		var c_cnt := maxi(1, cols)
		var r_cnt := maxi(1, rows)
		var fw := float(sheet.get_width()) / float(c_cnt)
		var fh := float(sheet.get_height()) / float(r_cnt)
		var keep_h := fh * clampf(1.0 - crop_bottom_ratio, 0.1, 1.0)
		var src := Rect2(float(posmod(col_idx, c_cnt)) * fw, float(clampi(row_idx, 0, r_cnt - 1)) * fh, fw, keep_h)
		var sx := -scale_vec.x if flip_x else scale_vec.x
		var sy := scale_vec.y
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
		var cols := maxi(1, hframes)
		var fw := float(sheet.get_width()) / float(cols)
		var fh := float(sheet.get_height())
		var keep_h := fh * clampf(1.0 - crop_bottom_ratio, 0.1, 1.0)
		var src := Rect2(float(frame_idx % cols) * fw, 0.0, fw, keep_h)
		var sx := -scale_vec.x if flip_x else scale_vec.x
		var sy := scale_vec.y
		draw_set_transform(Vector2(roundf(center.x), roundf(center.y)), 0.0, Vector2(sx, sy))
		draw_texture_rect_region(sheet, Rect2(-fw * 0.5, -fh * 0.5, fw, keep_h), src, col)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _draw_spr_ex(tex: Texture2D, center: Vector2, scale_vec: Vector2, flip_x: bool, col: Color = Color.WHITE, flip_y: bool = false) -> void:
		if tex == null:
			return
		var sx := -scale_vec.x if flip_x else scale_vec.x
		var sy := -scale_vec.y if flip_y else scale_vec.y
		var tw := float(tex.get_width())
		var th := float(tex.get_height())
		draw_set_transform(Vector2(roundf(center.x), roundf(center.y)), 0.0, Vector2(sx, sy))
		draw_texture_rect(tex, Rect2(-tw * 0.5, -th * 0.5, tw, th), false, col)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _draw_ground_shadow(center: Vector2, rx: float, ry: float, alpha: float) -> void:
		var col := Color(0.05, 0.08, 0.14, alpha)
		for dy in range(-int(ry), int(ry) + 1):
			var half_w := floorf(rx * sqrt(maxf(0.0, 1.0 - pow(float(dy) / maxf(1.0, ry), 2.0))))
			if half_w >= 1.0:
				draw_rect(Rect2(roundf(center.x - half_w), roundf(center.y + float(dy)), half_w * 2.0, 1.0), col)

	func _draw_ellipse_ring(center: Vector2, rx: float, ry: float, col: Color) -> void:
		var pts := PackedVector2Array()
		for i in range(21):
			var ang := float(i) / 20.0 * TAU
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
		var r := maxf(1.5, radius)
		draw_line(pos + Vector2(-r, 0), pos + Vector2(r, 0), col, 1.5)
		draw_line(pos + Vector2(0, -r), pos + Vector2(0, r), col, 1.5)


var _screen: PuhflixScreenCanvas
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
	frame.custom_minimum_size = Vector2(676, 0)
	frame.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box(34, 28))
	center.add_child(frame)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 11)
	frame.add_child(vbox)

	var header_center := CenterContainer.new()
	vbox.add_child(header_center)
	var badge := PanelContainer.new()
	badge.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(26, 10))
	header_center.add_child(badge)
	_title_lbl = PopuhovoTheme.make_label("", 22, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, true)
	badge.add_child(_title_lbl)

	var mirror_center := CenterContainer.new()
	vbox.add_child(mirror_center)
	var mirror_box := PanelContainer.new()
	mirror_box.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 12))
	mirror_center.add_child(mirror_box)

	_screen = PuhflixScreenCanvas.new()
	_screen.custom_minimum_size = Vector2(540, 270)
	mirror_box.add_child(_screen)

	var pills_row := HBoxContainer.new()
	pills_row.alignment = BoxContainer.ALIGNMENT_CENTER
	pills_row.add_theme_constant_override("separation", 6)
	vbox.add_child(pills_row)
	_channel_pills.clear()
	for ch_idx in range(CHANNELS.size()):
		var spec: Dictionary = CHANNELS[ch_idx]
		var pill_txt: String = str(spec.get("pill_label", "Канал %d" % (ch_idx + 1)))
		var pill_btn := PopuhovoTheme.make_hud_pill_button(pill_txt, "", 13, Vector2(106, 32), false, 8)
		var target_ch: int = ch_idx
		pill_btn.pressed.connect(func() -> void: _select_channel(target_ch))
		pills_row.add_child(pill_btn)
		_channel_pills.append(pill_btn)

	_desc_lbl = PopuhovoTheme.make_label("", 17, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER)
	_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_lbl.add_theme_constant_override("line_spacing", 2)
	_desc_lbl.custom_minimum_size = Vector2(560, 54)
	vbox.add_child(_desc_lbl)

	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 12)
	vbox.add_child(btns)

	var prev_btn := PopuhovoTheme.make_button("◀ Канал", "", 17, Vector2(146, 48), 22)
	prev_btn.pressed.connect(_prev_channel)
	btns.add_child(prev_btn)

	var next_btn := PopuhovoTheme.make_button(DataRegistry.loc("PUHFLIX_BTN_NEXT"), "", 17, Vector2(220, 48), 24)
	next_btn.pressed.connect(_next_channel)
	btns.add_child(next_btn)

	var close_btn := PopuhovoTheme.make_button(DataRegistry.loc("PUHFLIX_BTN_CLOSE"), "", 17, Vector2(204, 48), 24)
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


func _select_channel(idx: int) -> void:
	var target := clampi(idx, 0, CHANNELS.size() - 1)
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
	if _title_lbl != null:
		_title_lbl.text = "%s — %s" % [DataRegistry.loc("CHAR_PUHFLIX"), DataRegistry.loc(str(spec.get("title_key", "")))]
	if _desc_lbl != null:
		_desc_lbl.text = DataRegistry.loc(str(spec.get("desc_key", "")))
	for i in range(_channel_pills.size()):
		var pill: Button = _channel_pills[i]
		if pill == null:
			continue
		var is_active := (i == _channel)
		if is_active:
			pill.add_theme_stylebox_override("normal", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_normal.png", 0, 0))
			pill.add_theme_stylebox_override("hover", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_hover.png", 0, 0))
			pill.add_theme_stylebox_override("pressed", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_pressed.png", 0, 0))
		else:
			pill.add_theme_stylebox_override("normal", PopuhovoTheme.make_hud_pill_style("ui_hud_pill_normal.png", 0, 0))
			pill.add_theme_stylebox_override("hover", PopuhovoTheme.make_hud_pill_style("ui_hud_pill_hover.png", 0, 0))
			pill.add_theme_stylebox_override("pressed", PopuhovoTheme.make_hud_pill_style("ui_hud_pill_pressed.png", 0, 0))
		if pill.has_meta("pill_label"):
			var plbl := pill.get_meta("pill_label") as Label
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
	if visible and _screen != null:
		_screen.t += delta
		_screen.switch_fx = maxf(0.0, _screen.switch_fx - delta * 2.2)
		_screen.queue_redraw()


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
