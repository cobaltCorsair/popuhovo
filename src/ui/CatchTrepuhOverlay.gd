class_name CatchTrepuhOverlay
extends CanvasLayer

## «Поймай трепуха!» — Canonical peaceful trepuh-catching woodland arcade minigame
## with 3 difficulty tiers (Easy / Medium / Hard Night Patrol), bush rustle telegraphs,
## running trepuhs, Suetun's Berry Basket Bait, and funny Clean-Popushok & Trepuhokos decoys!

const PATH_BG := "res://assets/original/ui/minigame_catch_trepuh_bg.png"
const PATH_TREPUHOKOS := "res://assets/original/ui/catch_trepuh_trepuhokos.png"
const PATH_BASKET := "res://assets/original/props/mw11_pantry_dried_basket.png"

const SPOT_DEFS: Array[Dictionary] = [
	{"nx": 0.21, "ny": 0.43, "sprite": "res://assets/placeholder/glade_nest/bushes/bush_bramble.png", "scale": 1.45, "key": 1},
	{"nx": 0.50, "ny": 0.39, "sprite": "res://assets/placeholder/glade_nest/bushes/bush_giant_fern.png", "scale": 1.40, "key": 2},
	{"nx": 0.79, "ny": 0.43, "sprite": "res://assets/placeholder/glade_nest/bushes/bush_blueberry_full.png", "scale": 1.45, "key": 3},
	{"nx": 0.33, "ny": 0.62, "sprite": "res://assets/original/terrain/prop_mossy_log.png", "scale": 1.25, "key": 4},
	{"nx": 0.67, "ny": 0.62, "sprite": "res://assets/placeholder/glade_nest/bushes/bush_bog_mushrooms.png", "scale": 1.42, "key": 5},
	{"nx": 0.22, "ny": 0.81, "sprite": "res://assets/placeholder/glade_nest/bushes/bush_raspberry_full.png", "scale": 1.50, "key": 6},
	{"nx": 0.78, "ny": 0.81, "sprite": "res://assets/placeholder/glade_nest/bushes/bush_hazelnut.png", "scale": 1.50, "key": 7},
]

const DIFFICULTIES: Array[Dictionary] = [
	{
		"id": "easy",
		"tier": 0,
		"stars": "★",
		"title": "Лёгкий · Утренняя полянка",
		"short": "★ Лёгкий",
		"duration": 35.0,
		"goal": 8,
		"spawn_cd": 1.05,
		"rustle_dur": 0.58,
		"peek_dur": 2.45,
		"max_active": 2,
		"runner_chance": 0.0,
		"king_chance": 0.08,
		"decoy_chance": 0.14,
		"night": false,
		"bgm": "song_20",
		"reward_buttons": 4,
		"reward_crown_key": "catch_trepuh_easy",
		"reward_crown_pct": 2,
		"desc": "Спокойный темп, долгие выглядывания, цель — поймать 8 трепухов.",
	},
	{
		"id": "medium",
		"tier": 1,
		"stars": "★★",
		"title": "Средний · Терновая чаща",
		"short": "★★ Средний",
		"duration": 40.0,
		"goal": 13,
		"spawn_cd": 0.80,
		"rustle_dur": 0.48,
		"peek_dur": 1.85,
		"max_active": 3,
		"runner_chance": 0.24,
		"king_chance": 0.18,
		"decoy_chance": 0.24,
		"night": false,
		"bgm": "caribbean_swamp",
		"reward_buttons": 7,
		"reward_crown_key": "catch_trepuh_medium",
		"reward_crown_pct": 3,
		"desc": "Шустрые перебежчики, Короли-трепухи и хитрые Трепухокосы! Цель — 13.",
	},
	{
		"id": "hard",
		"tier": 2,
		"stars": "★★★",
		"title": "Сложный · Ночной патруль",
		"short": "★★★ Сложный",
		"duration": 45.0,
		"goal": 18,
		"spawn_cd": 0.62,
		"rustle_dur": 0.40,
		"peek_dur": 1.40,
		"max_active": 4,
		"runner_chance": 0.36,
		"king_chance": 0.26,
		"decoy_chance": 0.30,
		"night": true,
		"bgm": "song_17",
		"reward_buttons": 11,
		"reward_crown_key": "catch_trepuh_hard",
		"reward_crown_pct": 4,
		"desc": "Ночной дозор Полуночного: молниеносные трепухи, светлячки и приманка! Цель — 18.",
	},
]

const TREPUH_KINDS: Array[Dictionary] = [
	{"id": "wild_trepuh", "name": "Дикий трепух", "portrait": "res://assets/original/ui/wash_trepuh_muddy.png", "pts": 10, "is_trepuh": true, "speed": 1.0},
	{"id": "bramble_trepuh", "name": "Терновый трепух", "portrait": "res://assets/original/ui/portrait_bramble_trepuh.png", "pts": 10, "is_trepuh": true, "speed": 1.05},
	{"id": "pine_trepuh", "name": "Хвойный трепух", "portrait": "res://assets/original/ui/portrait_pine_trepuh.png", "pts": 12, "is_trepuh": true, "speed": 1.12},
	{"id": "healer_trepuh", "name": "Растрёпанный трепух", "portrait": "res://assets/original/ui/portrait_healer_trepuh.png", "pts": 12, "is_trepuh": true, "speed": 0.96},
	{"id": "bog_trepuh", "name": "Болотный трепух", "portrait": "res://assets/original/ui/portrait_bog_trepuh.png", "pts": 12, "is_trepuh": true, "speed": 1.0},
]

const KING_KIND: Dictionary = {
	"id": "labyrinth_trepuh_king",
	"name": "Король-трепух!",
	"portrait": "res://assets/original/ui/portrait_labyrinth_trepuh_king.png",
	"pts": 30,
	"is_trepuh": true,
	"is_king": true,
	"speed": 1.32,
}

const DECOY_KINDS: Array[Dictionary] = [
	{"id": "trepuhokos", "name": "Трепухокос!", "portrait": PATH_TREPUHOKOS, "pts": -5, "is_trepuh": false, "is_coconut": true, "msg": "Ой! Это же кокос-Трепухокос!"},
	{"id": "strawberry_popuh", "name": "Клубничная", "portrait": "res://assets/original/ui/portrait_strawberry_popuh.png", "pts": -5, "is_trepuh": false, "msg": "Мух! Я же чистенькая!"},
	{"id": "snezhik", "name": "Снежинка", "portrait": "res://assets/original/ui/portrait_snezhik.png", "pts": -5, "is_trepuh": false, "msg": "Пи-и! Не лови чистых!"},
	{"id": "honey_popuh", "name": "Медовый", "portrait": "res://assets/original/ui/portrait_honey_popuh.png", "pts": -5, "is_trepuh": false, "msg": "Жуж-мух! Я просто за мёдом!"},
]


class _CatchArenaCanvas extends Control:
	signal spot_clicked(spot_idx: int, click_pos: Vector2)
	signal runner_clicked(runner_idx: int, click_pos: Vector2)
	signal miss_clicked(click_pos: Vector2)

	var bg_tex: Texture2D
	var basket_tex: Texture2D
	var spot_texs: Array[Texture2D] = []
	var creature_texs: Dictionary = {}

	var spots: Array[Dictionary] = []
	var runners: Array[Dictionary] = []
	var popups: Array[Dictionary] = []
	var particles: Array[Dictionary] = []
	var net_swooshes: Array[Dictionary] = []
	var fireflies: Array[Dictionary] = []

	var clock: float = 0.0
	var is_playing: bool = false
	var is_finished: bool = false
	var is_night: bool = false
	var bait_active_timer: float = 0.0
	var score: int = 0
	var caught_count: int = 0
	var goal_count: int = 8
	var combo: int = 0
	var diff_title: String = ""
	var diff_desc: String = ""
	var result_summary: String = ""
	var hover_pos: Vector2 = Vector2(-999.0, -999.0)

	func _init() -> void:
		custom_minimum_size = Vector2(880.0, 360.0)
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		for i in range(18):
			fireflies.append({
				"nx": randf_range(0.06, 0.94),
				"ny": randf_range(0.14, 0.88),
				"phase": randf_range(0.0, TAU),
				"spd": randf_range(0.8, 1.8),
			})

	func get_spot_center(idx: int) -> Vector2:
		if idx < 0 or idx >= SPOT_DEFS.size():
			return size * 0.5
		var d: Dictionary = SPOT_DEFS[idx]
		return Vector2(size.x * float(d["nx"]), size.y * float(d["ny"]))

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseMotion:
			hover_pos = (event as InputEventMouseMotion).position
			if is_playing:
				queue_redraw()
		elif event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and is_playing:
				var pos := mb.position
				# 1. Check dashing runners first (rewarding mid-run catches!)
				for r_i in range(runners.size() - 1, -1, -1):
					var rn: Dictionary = runners[r_i]
					if bool(rn.get("caught", false)):
						continue
					var rpos: Vector2 = rn["pos"] as Vector2
					if pos.distance_to(rpos + Vector2(0.0, -14.0)) <= 44.0:
						runner_clicked.emit(r_i, pos)
						accept_event()
						return
				# 2. Check the 7 hiding spots (closest active hit within radius)
				var best_idx: int = -1
				var best_dist: float = 62.0
				for i in range(spots.size()):
					var center: Vector2 = get_spot_center(i)
					var sp: Dictionary = spots[i]
					var state: String = str(sp.get("state", "empty"))
					var hit_center: Vector2 = center + Vector2(0.0, -24.0 if state == "peeking" else -10.0)
					var dist: float = pos.distance_to(hit_center)
					if dist < best_dist:
						best_dist = dist
						best_idx = i
				if best_idx >= 0:
					spot_clicked.emit(best_idx, pos)
				else:
					miss_clicked.emit(pos)
				accept_event()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 8.0 or h <= 8.0:
			return

		# 1. Lush storybook woodland clearing background
		if bg_tex != null:
			var tw: float = maxf(1.0, float(bg_tex.get_width()))
			var th: float = maxf(1.0, float(bg_tex.get_height()))
			var sc: float = maxf(w / tw, h / th)
			var src_sz := Vector2(w / sc, h / sc)
			var tint := Color(0.54, 0.62, 0.86, 1.0) if is_night else Color.WHITE
			draw_texture_rect_region(bg_tex, Rect2(Vector2.ZERO, size), Rect2((Vector2(tw, th) - src_sz) * 0.5, src_sz), tint)
		else:
			draw_rect(Rect2(Vector2.ZERO, size), Color("#3c5e34") if not is_night else Color("#1e2948"))

		# Night starry twilight glow & fireflies on Hard mode
		if is_night:
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.06, 0.10, 0.26, 0.28))
			for ff: Dictionary in fireflies:
				var ph: float = float(ff["phase"]) + clock * float(ff["spd"])
				var fx: float = w * float(ff["nx"]) + sin(ph * 1.1) * 14.0
				var fy: float = h * float(ff["ny"]) + cos(ph * 0.8) * 10.0
				var a: float = 0.42 + 0.52 * (0.5 + 0.5 * sin(ph * 2.4))
				draw_circle(Vector2(fx, fy), 6.5, Color(0.86, 0.98, 0.52, a * 0.22))
				draw_circle(Vector2(fx, fy), 2.2, Color(1.0, 0.98, 0.72, a))

		# 2. Suetun's Berry Basket Bait in the center when active!
		if bait_active_timer > 0.0:
			var bc := Vector2(w * 0.5, h * 0.58)
			var pulse: float = 1.0 + 0.08 * sin(clock * 8.0)
			draw_circle(bc, 54.0 * pulse, Color(1.0, 0.86, 0.36, 0.20))
			draw_circle(bc, 34.0 * pulse, Color(1.0, 0.62, 0.56, 0.24))
			if basket_tex != null:
				var bw := 58.0 * pulse
				var bh := 50.0 * pulse
				draw_texture_rect(basket_tex, Rect2(bc.x - bw * 0.5, bc.y - bh * 0.6, bw, bh), false)
			var bf: Font = PopuhovoTheme.get_bold_font()
			if bf != null:
				draw_string(bf, Vector2(bc.x - 110.0, bc.y + 28.0), "★ ПРИМАНКА СУЕТУНА (×2 ОЧКИ · %.1fс) ★" % bait_active_timer, HORIZONTAL_ALIGNMENT_CENTER, 220.0, 12, Color("#fff5b8"))

		# 3. Draw all 7 hiding spots & peeking creatures (sorted top-to-bottom by Y!)
		var font_b: Font = PopuhovoTheme.get_bold_font()
		for i in range(spots.size()):
			var sp: Dictionary = spots[i]
			var center: Vector2 = get_spot_center(i)
			var state: String = str(sp.get("state", "empty"))
			var shake_x: float = 0.0
			if state == "rustling":
				shake_x = sin(clock * 46.0 + float(i) * 1.9) * 4.2
			elif state == "peeking":
				shake_x = sin(clock * 12.0 + float(i)) * 1.2

			# Ground contact shadow
			draw_circle(center + Vector2(0.0, 10.0), 34.0, Color(0.05, 0.12, 0.04, 0.28))

			# Peeking creature emerges behind the bush top!
			if state == "peeking":
				var emerge: float = clampf(float(sp.get("emerge", 1.0)), 0.0, 1.0)
				var kind: Dictionary = sp.get("kind", {})
				var kid: String = str(kind.get("id", ""))
				var ctex: Texture2D = creature_texs.get(kid, null) as Texture2D
				var bounce: float = absf(sin(clock * 7.5 + float(i))) * 3.5
				var cy: float = center.y - 10.0 - emerge * 36.0 - bounce
				var is_king: bool = bool(kind.get("is_king", false))
				var is_trepuh: bool = bool(kind.get("is_trepuh", true))

				if is_king:
					draw_circle(Vector2(center.x, cy), 34.0, Color(1.0, 0.84, 0.24, 0.34))
				elif is_trepuh:
					# Unmistakable spiky thorn-burr aura behind real Trepuhi so players never mix them up with clean friends!
					draw_circle(Vector2(center.x, cy), 30.0, Color(0.54, 0.28, 0.42, 0.30 if bait_active_timer <= 0.0 else 0.40))
					for spk in range(6):
						var ang: float = clock * 2.2 + float(spk) * (TAU / 6.0)
						var p_in := Vector2(center.x + cos(ang) * 24.0, cy + sin(ang) * 22.0)
						var p_out := Vector2(center.x + cos(ang) * 32.0, cy + sin(ang) * 29.0)
						draw_line(p_in, p_out, Color("#a06852"), 2.0)
				else:
					draw_circle(Vector2(center.x, cy), 30.0, Color(1.0, 0.88, 0.94, 0.30))

				if ctex != null:
					var cw: float = 68.0 if is_king else 62.0
					var ch: float = 64.0 if is_king else 58.0
					var cx0: float = center.x - cw * 0.5 + shake_x * 0.5
					var cy0: float = cy - ch * 0.55
					draw_texture_rect(ctex, Rect2(cx0, cy0, cw, ch), false)
				if font_b != null and is_king:
					draw_string(font_b, Vector2(center.x - 56.0, cy - 35.0), "★ КОРОЛЬ +30 ★", HORIZONTAL_ALIGNMENT_CENTER, 112.0, 11, Color("#ffe86b"))
				elif font_b != null and is_trepuh:
					draw_rect(Rect2(center.x - 28.0, cy - 45.0, 56.0, 15.0), Color(0.28, 0.12, 0.10, 0.88))
					draw_string(font_b, Vector2(center.x - 36.0, cy - 34.0), "ТРРР!", HORIZONTAL_ALIGNMENT_CENTER, 72.0, 11, Color("#ffae72"))
				elif font_b != null and not is_trepuh:
					var tag := "КОКОС!" if bool(kind.get("is_coconut", false)) else "ДРУГ ♥"
					draw_rect(Rect2(center.x - 30.0, cy - 45.0, 60.0, 15.0), Color(0.18, 0.32, 0.22, 0.88))
					draw_string(font_b, Vector2(center.x - 45.0, cy - 34.0), tag, HORIZONTAL_ALIGNMENT_CENTER, 90.0, 10, Color("#ffe4ee"))

			# Bush / stump foreground hiding cover
			var btex: Texture2D = spot_texs[i] if i < spot_texs.size() else null
			if btex != null:
				var sc_b: float = float(SPOT_DEFS[i]["scale"])
				var bw: float = float(btex.get_width()) * sc_b
				var bh: float = float(btex.get_height()) * sc_b
				var tint_b := Color(0.76, 0.82, 0.96, 1.0) if is_night else Color.WHITE
				if state == "rustling":
					tint_b = tint_b.lerp(Color(1.0, 0.96, 0.70, 1.0), 0.28)
				draw_texture_rect(btex, Rect2(center.x - bw * 0.5 + shake_x, center.y - bh * 0.58, bw, bh), false, tint_b)

			# Rustle alert exclamation when bush shakes!
			if state == "rustling" and font_b != null:
				var pulse_y: float = sin(clock * 20.0) * 3.0
				draw_circle(center + Vector2(0.0, -34.0 + pulse_y), 11.0, Color(0.24, 0.14, 0.06, 0.88))
				draw_string(font_b, center + Vector2(-14.0, -29.0 + pulse_y), "!", HORIZONTAL_ALIGNMENT_CENTER, 28.0, 15, Color("#ffe566"))

			# Key hint badge [1]..[7]
			if font_b != null:
				var badge_pos := center + Vector2(-11.0, 12.0)
				draw_rect(Rect2(badge_pos, Vector2(22.0, 17.0)), Color(0.18, 0.10, 0.05, 0.84))
				draw_rect(Rect2(badge_pos, Vector2(22.0, 17.0)), Color(0.86, 0.68, 0.34, 0.90), false, 1.0)
				draw_string(font_b, badge_pos + Vector2(0.0, 13.0), str(SPOT_DEFS[i]["key"]), HORIZONTAL_ALIGNMENT_CENTER, 22.0, 11, Color("#fff5d8"))

		# 4. Dashing Runner Trepuhs crossing the meadow!
		for rn: Dictionary in runners:
			if bool(rn.get("caught", false)):
				continue
			var rpos: Vector2 = rn["pos"] as Vector2
			var hop: float = absf(sin(clock * 15.0 + float(rn.get("seed", 0.0)))) * 9.0
			draw_circle(rpos + Vector2(0.0, 4.0), 18.0, Color(0.06, 0.10, 0.04, 0.34))
			var kid: String = str(rn.get("kind", {}).get("id", "bramble_trepuh"))
			var rtex: Texture2D = creature_texs.get(kid, null) as Texture2D
			if rtex != null:
				var face_l: bool = bool(rn.get("facing_left", false))
				var rect := Rect2(rpos.x - 28.0, rpos.y - 46.0 - hop, 56.0, 52.0)
				if face_l:
					draw_set_transform(Vector2(rpos.x, 0.0), 0.0, Vector2(-1.0, 1.0))
					draw_texture_rect(rtex, Rect2(-28.0, rpos.y - 46.0 - hop, 56.0, 52.0), false)
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				else:
					draw_texture_rect(rtex, rect, false)
			if font_b != null:
				draw_string(font_b, rpos + Vector2(-46.0, -50.0 - hop), "БЕЖИТ! +20", HORIZONTAL_ALIGNMENT_CENTER, 92.0, 10, Color("#ffe978"))

		# 5. Soft woven vine-net catch swooshes
		for sw: Dictionary in net_swooshes:
			var t: float = clampf(float(sw["age"]) / maxf(0.01, float(sw["life"])), 0.0, 1.0)
			var a: float = 1.0 - t
			var p: Vector2 = sw["pos"] as Vector2
			var ok: bool = bool(sw["hit"])
			var r: float = lerpf(22.0, 42.0, t)
			var col := Color(0.98, 0.86, 0.42, a) if ok else Color(0.84, 0.78, 0.66, a * 0.72)
			draw_arc(p, r, 0.0, TAU, 20, col, 3.0)
			draw_arc(p, r * 0.68, 0.0, TAU, 16, Color(0.56, 0.84, 0.42, a * 0.75), 1.5)

		# 6. Leaf & star burst particles
		for pt: Dictionary in particles:
			var t: float = clampf(float(pt["age"]) / maxf(0.01, float(pt["life"])), 0.0, 1.0)
			var a: float = 1.0 - t
			var col: Color = pt["col"] as Color
			draw_circle(pt["pos"] as Vector2, float(pt["r"]) * (1.0 - t * 0.4), Color(col.r, col.g, col.b, a))

		# 7. Floating score & speech popups
		if font_b != null:
			for pp: Dictionary in popups:
				var t: float = clampf(float(pp["age"]) / maxf(0.01, float(pp["life"])), 0.0, 1.0)
				var a: float = sin(minf(t * 4.0, 1.0) * PI * 0.5) * (1.0 - pow(t, 1.8))
				var p: Vector2 = pp["pos"] as Vector2
				var col: Color = pp["col"] as Color
				var txt: String = str(pp["text"])
				var fsz: int = int(pp["size"])
				draw_string(font_b, p + Vector2(-119.0, 1.0), txt, HORIZONTAL_ALIGNMENT_CENTER, 240.0, fsz, Color(0.08, 0.04, 0.02, a * 0.9))
				draw_string(font_b, p + Vector2(-120.0, 0.0), txt, HORIZONTAL_ALIGNMENT_CENTER, 240.0, fsz, Color(col.r, col.g, col.b, a))

		# 8. Soft aiming ring cursor when playing
		if is_playing and hover_pos.x >= 0.0 and hover_pos.y >= 0.0 and hover_pos.x <= w and hover_pos.y <= h:
			draw_arc(hover_pos, 22.0, 0.0, TAU, 18, Color(1.0, 0.94, 0.66, 0.55), 1.8)
			draw_arc(hover_pos, 14.0, 0.0, TAU, 14, Color(0.62, 0.92, 0.52, 0.45), 1.2)

		# 9. Idle / Finished Storybook Banner Overlay
		if not is_playing:
			var box_w: float = minf(620.0, w - 40.0)
			var box_h: float = 152.0 if is_finished else 136.0
			var br := Rect2((w - box_w) * 0.5, (h - box_h) * 0.5, box_w, box_h)
			draw_rect(br, Color(0.14, 0.08, 0.04, 0.88))
			draw_rect(br, Color(0.86, 0.68, 0.32, 0.95), false, 2.5)
			if font_b != null:
				if is_finished:
					var won := caught_count >= goal_count
					var headline := "★ Победа! Трепухи пойманы и отправлены в баньку! ★" if won else "Раунд завершён! Попробуй ещё — трепухи шустрые!"
					draw_string(font_b, br.position + Vector2(12.0, 36.0), headline, HORIZONTAL_ALIGNMENT_CENTER, box_w - 24.0, 16, Color("#ffe978") if won else Color("#ffd8b0"))
					draw_string(font_b, br.position + Vector2(12.0, 68.0), "Поймано: %d / %d  ·  Очки: %d" % [caught_count, goal_count, score], HORIZONTAL_ALIGNMENT_CENTER, box_w - 24.0, 15, Color("#fff7e2"))
					draw_string(font_b, br.position + Vector2(12.0, 102.0), result_summary, HORIZONTAL_ALIGNMENT_CENTER, box_w - 24.0, 13, Color("#bcefb4"))
					draw_string(font_b, br.position + Vector2(12.0, 134.0), "Выбери сложность выше или нажми «▶ Играть снова»", HORIZONTAL_ALIGNMENT_CENTER, box_w - 24.0, 12, Color("#dfd2b8"))
				else:
					draw_string(font_b, br.position + Vector2(12.0, 34.0), "Поймай трепуха! · %s" % diff_title, HORIZONTAL_ALIGNMENT_CENTER, box_w - 24.0, 17, Color("#ffe978"))
					draw_string(font_b, br.position + Vector2(12.0, 64.0), diff_desc, HORIZONTAL_ALIGNMENT_CENTER, box_w - 24.0, 13, Color("#fff5dc"))
					draw_string(font_b, br.position + Vector2(12.0, 92.0), "Кликай по кустам (или жми 1–7) мягким сачком. Не хватай чистых попушков и Трепухокосы!", HORIZONTAL_ALIGNMENT_CENTER, box_w - 24.0, 12, Color("#d4e9c4"))
					draw_string(font_b, br.position + Vector2(12.0, 120.0), "Нажми «▶ Старт» · [Space] — Ягодная приманка Суетуна", HORIZONTAL_ALIGNMENT_CENTER, box_w - 24.0, 12, Color("#ffdf8e"))


var _root: Control
var _arena: _CatchArenaCanvas
var _diff_btns: Array[Button] = []
var _score_lbl: Label
var _goal_lbl: Label
var _time_lbl: Label
var _best_lbl: Label
var _start_btn: Button
var _bait_btn: Button

var _difficulty_idx: int = 0
var _is_playing: bool = false
var _is_finished: bool = false
var _time_left: float = 35.0
var _spawn_cd: float = 0.0
var _score: int = 0
var _caught_count: int = 0
var _combo: int = 0
var _max_combo: int = 0
var _bait_charge: int = 0  # 0..4
var _bait_timer: float = 0.0
var _spots: Array[Dictionary] = []
var _runners: Array[Dictionary] = []


func _init() -> void:
	name = "CatchTrepuhOverlay"
	layer = 23


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_select_difficulty(0, false)

	if not EventBus.catch_trepuh_requested.is_connected(open_modal):
		EventBus.catch_trepuh_requested.connect(open_modal)
	if not EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.connect(close_modal)


func _exit_tree() -> void:
	if EventBus.catch_trepuh_requested.is_connected(open_modal):
		EventBus.catch_trepuh_requested.disconnect(open_modal)
	if EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.disconnect(close_modal)


func is_modal_open() -> bool:
	return visible


func open_modal(difficulty: int = -1) -> void:
	if difficulty >= 0 and difficulty < DIFFICULTIES.size():
		_difficulty_idx = difficulty
	visible = true
	AudioSystem.play_page_turn()
	_select_difficulty(_difficulty_idx, false)
	_sync_lock()


func close_modal() -> void:
	if not visible:
		return
	_is_playing = false
	if _arena != null:
		_arena.is_playing = false
	AudioSystem.set_music_override("")
	visible = false
	AudioSystem.play_ui_click()
	_sync_lock()


func _sync_lock() -> void:
	var p := get_parent()
	if p != null:
		var ui := p.get_node_or_null("UILayer")
		if ui != null:
			PopuhovoTheme.sync_modal_lock(ui)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		var kc: Key = (event as InputEventKey).keycode
		if kc == KEY_ESCAPE:
			close_modal()
			get_viewport().set_input_as_handled()
		elif kc == KEY_SPACE:
			if _is_playing:
				_activate_bait()
			else:
				_start_round()
			get_viewport().set_input_as_handled()
		elif _is_playing and kc >= KEY_1 and kc <= KEY_7:
			var idx: int = int(kc) - int(KEY_1)
			if _arena != null:
				_on_spot_clicked(idx, _arena.get_spot_center(idx) + Vector2(0.0, -24.0))
			get_viewport().set_input_as_handled()


func _load_tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null


func _build_ui() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var scrim := ColorRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.07, 0.04, 0.02, 0.66)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(936.0, 560.0)
	panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_box(16, 12))
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	panel.add_child(vbox)

	# Row 1: Title + Difficulty Pills + Close
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	vbox.add_child(hdr)

	var title_lbl := PopuhovoTheme.make_label("Поймай трепуха!", 20, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(title_lbl)

	_diff_btns.clear()
	for i in range(DIFFICULTIES.size()):
		var d: Dictionary = DIFFICULTIES[i]
		var b := PopuhovoTheme.make_button(str(d["short"]), "", 12, Vector2(116, 36), 14)
		b.tooltip_text = str(d["desc"])
		var cap_i: int = i
		b.pressed.connect(func() -> void: _select_difficulty(cap_i, true))
		hdr.add_child(b)
		_diff_btns.append(b)

	var close_btn := PopuhovoTheme.make_button("✕ [Esc]", "", 13, Vector2(88, 36), 14)
	close_btn.pressed.connect(close_modal)
	hdr.add_child(close_btn)

	# Row 2: Live HUD strip (Score, Goal, Best, Timer, Bait, Start)
	var hud_bar := PanelContainer.new()
	hud_bar.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 6))
	vbox.add_child(hud_bar)

	var hrow := HBoxContainer.new()
	hrow.add_theme_constant_override("separation", 12)
	hud_bar.add_child(hrow)

	_goal_lbl = PopuhovoTheme.make_label("Поймано: 0 / 8", 14, Color("#fff5d8"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	hrow.add_child(_goal_lbl)

	_score_lbl = PopuhovoTheme.make_label("Очки: 0", 14, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	hrow.add_child(_score_lbl)

	_best_lbl = PopuhovoTheme.make_label("Рекорд: 0", 13, Color("#d8cbb0"), HORIZONTAL_ALIGNMENT_LEFT)
	_best_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hrow.add_child(_best_lbl)

	_time_lbl = PopuhovoTheme.make_label("35.0с", 15, Color("#fff4cc"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_time_lbl.custom_minimum_size = Vector2(56.0, 0.0)
	hrow.add_child(_time_lbl)

	_bait_btn = PopuhovoTheme.make_button("🍓 Приманка 0/4", "", 12, Vector2(154, 36), 12)
	_bait_btn.tooltip_text = "Корзинка Суетуна [Space]: замедляет трепухов и даёт ×2 очков на 4.5с!"
	_bait_btn.pressed.connect(_activate_bait)
	hrow.add_child(_bait_btn)

	_start_btn = PopuhovoTheme.make_button("▶ Старт", "", 13, Vector2(126, 36), 14)
	_start_btn.pressed.connect(_start_round)
	hrow.add_child(_start_btn)

	# Row 3: Arena Stage
	var stage_bezel := PanelContainer.new()
	stage_bezel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_bezel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage_bezel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(8, 8))
	vbox.add_child(stage_bezel)

	_arena = _CatchArenaCanvas.new()
	_arena.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_arena.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_arena.bg_tex = _load_tex(PATH_BG)
	_arena.basket_tex = _load_tex(PATH_BASKET)
	for sd: Dictionary in SPOT_DEFS:
		_arena.spot_texs.append(_load_tex(str(sd["sprite"])))
	for k: Dictionary in TREPUH_KINDS:
		_arena.creature_texs[str(k["id"])] = _load_tex(str(k["portrait"]))
	_arena.creature_texs[str(KING_KIND["id"])] = _load_tex(str(KING_KIND["portrait"]))
	for d: Dictionary in DECOY_KINDS:
		_arena.creature_texs[str(d["id"])] = _load_tex(str(d["portrait"]))
	_arena.spot_clicked.connect(_on_spot_clicked)
	_arena.runner_clicked.connect(_on_runner_clicked)
	_arena.miss_clicked.connect(_on_miss_clicked)
	stage_bezel.add_child(_arena)

	# Row 4: Legend hint strip
	var tip := PopuhovoTheme.make_label(
		"★ Трепухи (+10..12) · Король-трепух (+30) · Бегущий трепух (+20) · Чистые попушки и Трепухокос (не хватай!) · 4 комбо = Приманка [Space]",
		11,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_CENTER
	)
	vbox.add_child(tip)


func _select_difficulty(idx: int, play_sound: bool) -> void:
	_difficulty_idx = clampi(idx, 0, DIFFICULTIES.size() - 1)
	if play_sound:
		AudioSystem.play_ui_click()
	_is_playing = false
	_is_finished = false
	AudioSystem.set_music_override("")
	var cfg: Dictionary = DIFFICULTIES[_difficulty_idx]
	_time_left = float(cfg["duration"])
	_score = 0
	_caught_count = 0
	_combo = 0
	_max_combo = 0
	_bait_charge = 0
	_bait_timer = 0.0
	_reset_spots()
	_runners.clear()

	for i in range(_diff_btns.size()):
		_diff_btns[i].modulate = Color(1.0, 0.92, 0.60) if i == _difficulty_idx else Color(0.84, 0.80, 0.74)

	if _arena != null:
		_arena.is_playing = false
		_arena.is_finished = false
		_arena.is_night = bool(cfg["night"])
		_arena.diff_title = str(cfg["title"])
		_arena.diff_desc = str(cfg["desc"])
		_arena.goal_count = int(cfg["goal"])
		_arena.score = 0
		_arena.caught_count = 0
		_arena.combo = 0
		_arena.bait_active_timer = 0.0
		_arena.spots = _spots
		_arena.runners = _runners
		_arena.popups.clear()
		_arena.particles.clear()
		_arena.net_swooshes.clear()
		_arena.queue_redraw()

	if _start_btn != null:
		_start_btn.text = "▶ Старт"
	_refresh_hud()


func _reset_spots() -> void:
	_spots.clear()
	for i in range(SPOT_DEFS.size()):
		_spots.append({
			"state": "empty",
			"timer": 0.0,
			"dur": 0.0,
			"emerge": 0.0,
			"kind": {},
		})


func _start_round() -> void:
	var cfg: Dictionary = DIFFICULTIES[_difficulty_idx]
	_is_playing = true
	_is_finished = false
	_time_left = float(cfg["duration"])
	_spawn_cd = 0.35
	_score = 0
	_caught_count = 0
	_combo = 0
	_max_combo = 0
	_bait_charge = 0
	_bait_timer = 0.0
	_reset_spots()
	_runners.clear()
	if _arena != null:
		_arena.is_playing = true
		_arena.is_finished = false
		_arena.is_night = bool(cfg["night"])
		_arena.goal_count = int(cfg["goal"])
		_arena.score = 0
		_arena.caught_count = 0
		_arena.combo = 0
		_arena.bait_active_timer = 0.0
		_arena.spots = _spots
		_arena.runners = _runners
		_arena.popups.clear()
		_arena.particles.clear()
		_arena.net_swooshes.clear()
		_arena.queue_redraw()
	if _start_btn != null:
		_start_btn.text = "✦ Заново"
	AudioSystem.set_music_override(str(cfg["bgm"]))
	AudioSystem.play_chirp("bramble_trepuh")
	_refresh_hud()


func _activate_bait() -> void:
	if not _is_playing or _bait_charge < 4 or _bait_timer > 0.0:
		return
	_bait_charge = 0
	_bait_timer = 4.5
	AudioSystem.play_berry_pick()
	AudioSystem.play_celebrate_chord()
	if _arena != null:
		_arena.bait_active_timer = _bait_timer
		var bc := _arena.size * Vector2(0.5, 0.56)
		_spawn_popup("🍓 ПРИМАНКА! ×2 ОЧКИ!", bc + Vector2(0.0, -34.0), Color("#ffe86b"), 17)
		_spawn_burst(bc, Color(1.0, 0.84, 0.36), 16)
	# Immediately lure up to 2 extra trepuhs out of empty bushes!
	_try_spawn_spot(true)
	_try_spawn_spot(true)
	_refresh_hud()


func _process(delta: float) -> void:
	if not visible or _arena == null:
		return
	_arena.clock += delta

	# Step visual FX even after round finishes
	_step_fx(delta)

	if not _is_playing:
		_arena.queue_redraw()
		return

	var cfg: Dictionary = DIFFICULTIES[_difficulty_idx]
	_time_left = maxf(0.0, _time_left - delta)
	if _bait_timer > 0.0:
		_bait_timer = maxf(0.0, _bait_timer - delta)
		_arena.bait_active_timer = _bait_timer

	var slow_mult: float = 0.48 if _bait_timer > 0.0 else 1.0

	# Step spots
	var active_cnt: int = 0
	for i in range(_spots.size()):
		var sp: Dictionary = _spots[i]
		var st: String = str(sp["state"])
		if st == "empty":
			continue
		active_cnt += 1
		var rate: float = slow_mult if (st == "peeking" and bool(sp.get("kind", {}).get("is_trepuh", true))) else 1.0
		sp["timer"] = float(sp["timer"]) - delta * rate
		if st == "rustling":
			if float(sp["timer"]) <= 0.0:
				sp["state"] = "peeking"
				var kind: Dictionary = sp["kind"]
				var kspd: float = float(kind.get("speed", 1.0))
				var dur: float = float(cfg["peek_dur"]) / maxf(0.5, kspd)
				sp["dur"] = dur
				sp["timer"] = dur
				sp["emerge"] = 0.1
				if bool(kind.get("is_trepuh", true)):
					AudioSystem.play_chirp(str(kind.get("id", "bramble_trepuh")))
		elif st == "peeking":
			sp["emerge"] = minf(1.0, float(sp["emerge"]) + delta * 6.5)
			if float(sp["timer"]) <= 0.0:
				var kind: Dictionary = sp["kind"]
				# Chance for an uncaught trepuh on Medium/Hard to dash across the clearing as a Runner!
				if bool(kind.get("is_trepuh", true)) and _bait_timer <= 0.0 and _runners.size() < 2 and randf() < float(cfg["runner_chance"]):
					_spawn_runner_from(i, kind)
				sp["state"] = "empty"
				sp["kind"] = {}

	# Step dashing runners
	for r_i in range(_runners.size() - 1, -1, -1):
		var rn: Dictionary = _runners[r_i]
		if bool(rn.get("caught", false)):
			_runners.remove_at(r_i)
			continue
		var pos: Vector2 = rn["pos"] as Vector2
		var target: Vector2 = rn["target"] as Vector2
		var spd: float = float(rn["speed"]) * (0.45 if _bait_timer > 0.0 else 1.0)
		var to_t: Vector2 = target - pos
		if to_t.length() <= spd * delta + 4.0:
			_runners.remove_at(r_i)
		else:
			rn["pos"] = pos + to_t.normalized() * spd * delta

	# Spawn new bush rustle
	_spawn_cd -= delta * (1.45 if _bait_timer > 0.0 else 1.0)
	if _spawn_cd <= 0.0 and active_cnt < int(cfg["max_active"]):
		_try_spawn_spot(false)
		_spawn_cd = float(cfg["spawn_cd"]) * randf_range(0.82, 1.16)

	if _time_left <= 0.0:
		_finish_round()

	_refresh_hud()
	_arena.queue_redraw()


func _try_spawn_spot(force_trepuh: bool) -> void:
	var free_idxs: Array[int] = []
	for i in range(_spots.size()):
		if str(_spots[i]["state"]) == "empty":
			free_idxs.append(i)
	if free_idxs.is_empty():
		return
	var pick: int = free_idxs[randi() % free_idxs.size()]
	var cfg: Dictionary = DIFFICULTIES[_difficulty_idx]
	var kind: Dictionary
	var roll: float = randf()
	if not force_trepuh and _bait_timer <= 0.0 and roll < float(cfg["decoy_chance"]):
		kind = DECOY_KINDS[randi() % DECOY_KINDS.size()]
	elif randf() < float(cfg["king_chance"]):
		kind = KING_KIND
	else:
		kind = TREPUH_KINDS[randi() % TREPUH_KINDS.size()]

	_spots[pick] = {
		"state": "rustling",
		"timer": float(cfg["rustle_dur"]),
		"dur": float(cfg["rustle_dur"]),
		"emerge": 0.0,
		"kind": kind,
	}
	if _arena != null:
		_spawn_burst(_arena.get_spot_center(pick) + Vector2(0.0, -10.0), Color(0.54, 0.78, 0.36), 6)
	AudioSystem.play_berry_pick()


func _spawn_runner_from(src_idx: int, kind: Dictionary) -> void:
	if _arena == null:
		return
	var dst_idx: int = (src_idx + 2 + randi() % (SPOT_DEFS.size() - 3)) % SPOT_DEFS.size()
	var p0: Vector2 = _arena.get_spot_center(src_idx)
	var p1: Vector2 = _arena.get_spot_center(dst_idx)
	var spd: float = 135.0 if _difficulty_idx == 1 else 172.0
	_runners.append({
		"pos": p0,
		"target": p1,
		"speed": spd,
		"kind": kind,
		"facing_left": p1.x < p0.x,
		"caught": false,
		"seed": randf_range(0.0, 6.28),
	})


func _on_spot_clicked(idx: int, click_pos: Vector2) -> void:
	if not _is_playing or idx < 0 or idx >= _spots.size():
		return
	var sp: Dictionary = _spots[idx]
	var st: String = str(sp["state"])
	if st != "peeking":
		_on_miss_clicked(click_pos)
		return

	var kind: Dictionary = sp["kind"]
	sp["state"] = "empty"
	sp["kind"] = {}
	var is_trepuh: bool = bool(kind.get("is_trepuh", true))
	var center: Vector2 = _arena.get_spot_center(idx) + Vector2(0.0, -28.0)

	if is_trepuh:
		_award_catch(kind, center, false)
	else:
		_combo = 0
		_score = maxi(0, _score + int(kind.get("pts", -5)))
		_add_swoosh(click_pos, false)
		_spawn_burst(center, Color(1.0, 0.62, 0.56), 10)
		var msg: String = str(kind.get("msg", "Ой, не того!"))
		_spawn_popup(msg, center + Vector2(0.0, -14.0), Color("#ff9c9c"), 14)
		if bool(kind.get("is_coconut", false)):
			AudioSystem.play_boing()
		else:
			AudioSystem.play_sneeze()
	_refresh_hud()


func _on_runner_clicked(r_idx: int, click_pos: Vector2) -> void:
	if not _is_playing or r_idx < 0 or r_idx >= _runners.size():
		return
	var rn: Dictionary = _runners[r_idx]
	if bool(rn.get("caught", false)):
		return
	rn["caught"] = true
	var rpos: Vector2 = rn["pos"] as Vector2
	var kind: Dictionary = rn.get("kind", TREPUH_KINDS[0])
	_award_catch(kind, rpos + Vector2(0.0, -20.0), true)
	_refresh_hud()


func _on_miss_clicked(click_pos: Vector2) -> void:
	_add_swoosh(click_pos, false)
	AudioSystem.play_ui_click()


func _award_catch(kind: Dictionary, pos: Vector2, is_runner: bool) -> void:
	_caught_count += 1
	_combo += 1
	_max_combo = maxi(_max_combo, _combo)
	if _bait_timer <= 0.0:
		_bait_charge = mini(4, _bait_charge + (2 if is_runner else 1))

	var base_pts: int = 20 if is_runner else int(kind.get("pts", 10))
	var combo_mult: int = 1 if _combo < 3 else (2 if _combo < 7 else 3)
	var bait_mult: int = 2 if _bait_timer > 0.0 else 1
	var gained: int = base_pts * combo_mult * bait_mult
	_score += gained

	_add_swoosh(pos, true)
	var burst_col := Color(1.0, 0.88, 0.34) if bool(kind.get("is_king", false)) else Color(0.68, 0.96, 0.62)
	_spawn_burst(pos, burst_col, 14 if bool(kind.get("is_king", false)) else 9)

	var label := "НА ЛЕТУ! +%d" % gained if is_runner else ("★ КОРОЛЬ! +%d" % gained if bool(kind.get("is_king", false)) else "+%d" % gained)
	if combo_mult > 1:
		label += " (×%d)" % combo_mult
	_spawn_popup(label, pos + Vector2(0.0, -14.0), Color("#ffe86b") if (is_runner or bool(kind.get("is_king", false))) else Color("#d2ffbe"), 15)

	if bool(kind.get("is_king", false)):
		AudioSystem.play_celebrate_chord()
	else:
		AudioSystem.play_bubble_pop()


func _finish_round() -> void:
	_is_playing = false
	_is_finished = true
	_bait_timer = 0.0
	AudioSystem.set_music_override("")

	var cfg: Dictionary = DIFFICULTIES[_difficulty_idx]
	var goal: int = int(cfg["goal"])
	var won: bool = _caught_count >= goal

	FluffSystem.record_minigame_score("catch_trepuh", _score)
	FluffSystem.record_minigame_score("catch_trepuh_%s" % str(cfg["id"]), _score)

	var earned_btns: int = int(cfg["reward_buttons"]) if won else maxi(1, int(_caught_count / 3))
	FluffSystem.add_rainbow_buttons(earned_btns)
	FluffSystem.change_fluffiness(12 if won else 5)
	var reward_parts: Array[String] = ["+%d пуговок" % earned_btns]

	if won:
		FluffSystem.add_item("strawberry", 2)
		reward_parts.append("+2 клубники")
		if _difficulty_idx == 1:
			FluffSystem.add_item("river_pearl", 1, true)
			reward_parts.append("+1 Речная жемчужинка")
		elif _difficulty_idx >= 2:
			FluffSystem.add_item("river_pearl", 1, true)
			FluffSystem.add_item("rainbow_pebble", 1, true)
			reward_parts.append("+1 Жемчужинка и +1 Радужный камешек")
		var ckey: String = str(cfg["reward_crown_key"])
		var cpct: int = int(cfg["reward_crown_pct"])
		if FluffSystem.award_crown_milestone(ckey, cpct):
			reward_parts.append("+%d%% Короны" % cpct)
		AudioSystem.play_celebrate_chord()
	else:
		AudioSystem.play_berry_pick()

	if _arena != null:
		_arena.is_playing = false
		_arena.is_finished = true
		_arena.bait_active_timer = 0.0
		_arena.score = _score
		_arena.caught_count = _caught_count
		_arena.result_summary = "Награда: %s  ·  Макс. комбо: ×%d" % [", ".join(reward_parts), _max_combo]
		_arena.queue_redraw()
	if _start_btn != null:
		_start_btn.text = "▶ Играть снова"
	_refresh_hud()


func _add_swoosh(pos: Vector2, hit: bool) -> void:
	if _arena != null:
		_arena.net_swooshes.append({"pos": pos, "hit": hit, "age": 0.0, "life": 0.28})


func _spawn_popup(text: String, pos: Vector2, col: Color, fsz: int = 14) -> void:
	if _arena != null:
		_arena.popups.append({"text": text, "pos": pos, "col": col, "size": fsz, "age": 0.0, "life": 1.05})


func _spawn_burst(pos: Vector2, col: Color, count: int) -> void:
	if _arena == null:
		return
	for _i in range(count):
		var ang := randf_range(0.0, TAU)
		var spd := randf_range(30.0, 95.0)
		_arena.particles.append({
			"pos": pos,
			"vel": Vector2(cos(ang) * spd, sin(ang) * spd - 24.0),
			"col": col,
			"r": randf_range(2.2, 4.4),
			"age": 0.0,
			"life": randf_range(0.35, 0.72),
		})


func _step_fx(delta: float) -> void:
	for i in range(_arena.net_swooshes.size() - 1, -1, -1):
		var sw: Dictionary = _arena.net_swooshes[i]
		sw["age"] = float(sw["age"]) + delta
		if float(sw["age"]) >= float(sw["life"]):
			_arena.net_swooshes.remove_at(i)
	for i in range(_arena.particles.size() - 1, -1, -1):
		var pt: Dictionary = _arena.particles[i]
		pt["age"] = float(pt["age"]) + delta
		if float(pt["age"]) >= float(pt["life"]):
			_arena.particles.remove_at(i)
		else:
			var vel: Vector2 = pt["vel"] as Vector2
			vel.y += 140.0 * delta
			pt["vel"] = vel
			pt["pos"] = (pt["pos"] as Vector2) + vel * delta
	for i in range(_arena.popups.size() - 1, -1, -1):
		var pp: Dictionary = _arena.popups[i]
		pp["age"] = float(pp["age"]) + delta
		if float(pp["age"]) >= float(pp["life"]):
			_arena.popups.remove_at(i)
		else:
			pp["pos"] = (pp["pos"] as Vector2) + Vector2(0.0, -28.0 * delta)


func _refresh_hud() -> void:
	var cfg: Dictionary = DIFFICULTIES[_difficulty_idx]
	var goal: int = int(cfg["goal"])
	if _goal_lbl != null:
		_goal_lbl.text = "Поймано: %d / %d" % [_caught_count, goal]
	if _score_lbl != null:
		_score_lbl.text = "Очки: %d" % _score if _combo < 2 else "Очки: %d (комбо ×%d)" % [_score, _combo]
	if _best_lbl != null:
		var best: int = int(FluffSystem.minigame_best_scores.get("catch_trepuh_%s" % str(cfg["id"]), 0))
		_best_lbl.text = "Рекорд (%s): %d" % [str(cfg["stars"]), maxi(best, _score)]
	if _time_lbl != null:
		_time_lbl.text = "%.1fс" % _time_left
	if _bait_btn != null:
		if _bait_timer > 0.0:
			_bait_btn.text = "🍓 Активна %.1fс" % _bait_timer
			_bait_btn.disabled = true
			_bait_btn.modulate = Color(1.0, 0.94, 0.54)
		elif _bait_charge >= 4 and _is_playing:
			_bait_btn.text = "🍓 Бросить! [Space]"
			_bait_btn.disabled = false
			_bait_btn.modulate = Color(1.0, 0.92, 0.56)
		else:
			_bait_btn.text = "🍓 Приманка %d/4" % _bait_charge
			_bait_btn.disabled = true
			_bait_btn.modulate = Color(0.84, 0.80, 0.76)
	if _arena != null:
		_arena.score = _score
		_arena.caught_count = _caught_count
		_arena.combo = _combo
