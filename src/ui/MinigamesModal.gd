class_name MinigamesModal
extends Control

## Cozy Minigames Pavilion modal with 3 playable Popuhovo activities:
## 1) "puhraoke" — Ритм-сцена Театра «Пухраоке» (4 lanes, 18s musical round)
## 2) "school_quiz" — Урок в Школе Попухово (5-question chalkboard quiz)
## 3) "moth_catch" — Ночной сачок у Волшебного пруда (20s pond moth catching + 6-badge collection)

const MODE_ORDER: Array[String] = ["puhraoke", "school_quiz", "moth_catch"]
const MODE_TITLES: Dictionary = {
	"puhraoke": "🎵 Пухраоке",
	"school_quiz": "📚 Школа",
	"moth_catch": "🦋 Пруд",
}

const PUHRAOKE_DURATION := 18.0
const PUHRAOKE_TRAVEL_SEC := 1.65
const PUHRAOKE_PERFECT_WIN := 0.12
const PUHRAOKE_GOOD_WIN := 0.28
const PUHRAOKE_MISS_PAST := 0.30

const LANE_LABELS: Array[String] = ["[1 / A] Пи!", "[2 / S] Мух!", "[3 / D] Пуфф!", "[4 / F] Тинь!"]
const LANE_WORDS: Array[String] = ["Пи!", "Мух!", "Пуфф!", "Тинь!"]
const LANE_COLORS: Array[Color] = [
	Color("#ff7eb6"),
	Color("#ffd24c"),
	Color("#68e6be"),
	Color("#98b6ff"),
]
const LANE_FREQS: Array[float] = [523.25, 659.25, 783.99, 1046.50]

const MOTH_ROUND_DURATION := 20.0
const MOTH_CATCH_RADIUS := 38.0
const QUIZ_ROUND_SIZE := 5


class PuhraokeStageCanvas extends Control:
	var clock: float = 0.0
	var is_playing: bool = false
	var is_finished: bool = false
	var round_time: float = 0.0
	var score: int = 0
	var combo: int = 0
	var notes: Array[Dictionary] = []  # {lane, hit_time, state: "pending"|"hit"|"missed"}
	var lane_flash: Array[float] = [0.0, 0.0, 0.0, 0.0]
	var feedbacks: Array[Dictionary] = []  # {text, lane, color, age, max_age}
	var cheer_energy: float = 0.0

	func _init() -> void:
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func add_feedback(text: String, lane: int, col: Color) -> void:
		feedbacks.append({
			"text": text,
			"lane": lane,
			"color": col,
			"age": 0.0,
			"max_age": 0.75,
		})

	func step(delta: float) -> void:
		for i in range(4):
			lane_flash[i] = maxf(0.0, lane_flash[i] - delta * 3.8)
		cheer_energy = maxf(0.0, cheer_energy - delta * 1.4)
		for idx in range(feedbacks.size() - 1, -1, -1):
			var fb: Dictionary = feedbacks[idx]
			fb["age"] = float(fb["age"]) + delta
			if float(fb["age"]) >= float(fb["max_age"]):
				feedbacks.remove_at(idx)

	func _draw() -> void:
		var s := size
		if s.x <= 8.0 or s.y <= 8.0:
			return
		var w := s.x
		var h := s.y

		# 1. Cozy velvet theater backdrop & wooden stage floor
		draw_rect(Rect2(0.0, 0.0, w, h), Color(0.14, 0.06, 0.11, 1.0))
		draw_rect(Rect2(0.0, 0.0, w, h * 0.52), Color(0.18, 0.08, 0.15, 0.65))

		# Warm overhead spotlight cones
		var stage_left := w * 0.14
		var stage_w := w * 0.72
		var hit_y := h * 0.73
		var floor_y := h * 0.79

		for i in range(4):
			var lx := stage_left + stage_w * (float(i) + 0.5) / 4.0
			var lcol: Color = LANE_COLORS[i]
			var beam := PackedVector2Array([
				Vector2(lx - 14.0, 0.0),
				Vector2(lx + 14.0, 0.0),
				Vector2(lx + 54.0, floor_y),
				Vector2(lx - 54.0, floor_y),
			])
			var beam_alpha := 0.045 + 0.08 * lane_flash[i]
			draw_colored_polygon(beam, Color(lcol.r, lcol.g, lcol.b, beam_alpha))

		# Wooden stage floor + planks
		draw_rect(Rect2(0.0, floor_y, w, h - floor_y), Color(0.30, 0.17, 0.10, 1.0))
		draw_line(Vector2(0.0, floor_y), Vector2(w, floor_y), Color(0.86, 0.67, 0.34, 0.9), 3.0)
		for p in range(1, 5):
			var py := floor_y + float(p) * (h - floor_y) / 5.0
			draw_line(Vector2(0.0, py), Vector2(w, py), Color(0.20, 0.10, 0.05, 0.65), 1.0)

		# 2. 4 Lane tracks + Hit target line + Receptors
		for i in range(4):
			var lane_x0 := stage_left + stage_w * float(i) / 4.0
			var lane_w := stage_w / 4.0
			var cx := lane_x0 + lane_w * 0.5
			var lcol: Color = LANE_COLORS[i]
			draw_rect(Rect2(lane_x0 + 4.0, 12.0, lane_w - 8.0, hit_y - 12.0), Color(1.0, 0.95, 0.90, 0.04 + 0.06 * lane_flash[i]))
			draw_line(Vector2(lane_x0, 16.0), Vector2(lane_x0, floor_y), Color(0.95, 0.85, 0.72, 0.14), 1.0)

			# Target receptor ring
			var flash := lane_flash[i]
			var rad := 19.0 + flash * 5.0
			draw_circle(Vector2(cx, hit_y), rad + 3.0, Color(lcol.r, lcol.g, lcol.b, 0.25 + 0.45 * flash))
			draw_circle(Vector2(cx, hit_y), rad, Color(0.16, 0.08, 0.13, 0.92))
			draw_arc(Vector2(cx, hit_y), rad, 0.0, TAU, 24, Color(lcol.r, lcol.g, lcol.b, 0.85 + 0.15 * flash), 3.0)

		draw_line(Vector2(stage_left, hit_y), Vector2(stage_left + stage_w, hit_y), Color(1.0, 0.92, 0.66, 0.55), 2.0)

		# 3. Descending colorful musical note badges
		var spawn_y := 24.0
		var bold_font := PopuhovoTheme.get_bold_font()
		var body_font := PopuhovoTheme.get_body_font()
		for note in notes:
			if str(note.get("state", "pending")) != "pending":
				continue
			var hit_t := float(note.get("hit_time", 0.0))
			var dt := hit_t - round_time
			if dt > PUHRAOKE_TRAVEL_SEC or dt < -PUHRAOKE_MISS_PAST:
				continue
			var progress := 1.0 - (dt / PUHRAOKE_TRAVEL_SEC)
			var ny := lerpf(spawn_y, hit_y, progress)
			var lane := int(note.get("lane", 0))
			var lcol: Color = LANE_COLORS[clampi(lane, 0, 3)]
			var cx := stage_left + stage_w * (float(lane) + 0.5) / 4.0
			var bob := sin(clock * 8.0 + float(lane) * 1.3) * 2.0

			# Outer aura + cream rim + colored note badge
			draw_circle(Vector2(cx, ny + bob), 21.0, Color(lcol.r, lcol.g, lcol.b, 0.30))
			draw_circle(Vector2(cx, ny + bob), 16.0, Color(1.0, 0.97, 0.88, 1.0))
			draw_circle(Vector2(cx, ny + bob), 13.0, lcol)
			# Pixel eighth-note glyph inside badge
			draw_circle(Vector2(cx - 2.0, ny + bob + 3.0), 4.0, Color(0.16, 0.07, 0.08, 0.92))
			draw_rect(Rect2(floorf(cx + 1.0), floorf(ny + bob - 8.0), 3.0, 12.0), Color(0.16, 0.07, 0.08, 0.92))
			draw_rect(Rect2(floorf(cx + 1.0), floorf(ny + bob - 8.0), 7.0, 3.0), Color(0.16, 0.07, 0.08, 0.92))

		# 4. Cozy lit stage curtains (left, right, and top valance)
		var curtain_w := w * 0.115
		var sway := sin(clock * 1.4) * 2.5
		var curt_dark := Color(0.45, 0.08, 0.15, 1.0)
		var curt_mid := Color(0.60, 0.12, 0.21, 1.0)
		var curt_gold := Color(0.95, 0.77, 0.32, 1.0)

		draw_rect(Rect2(0.0, 0.0, curtain_w + sway * 0.4, h), curt_dark)
		draw_rect(Rect2(curtain_w * 0.35, 0.0, curtain_w * 0.45, h), curt_mid)
		draw_rect(Rect2(w - curtain_w - sway * 0.4, 0.0, curtain_w + sway * 0.4, h), curt_dark)
		draw_rect(Rect2(w - curtain_w * 0.80, 0.0, curtain_w * 0.45, h), curt_mid)
		# Curtain gold tie-backs
		draw_rect(Rect2(0.0, h * 0.54, curtain_w + 4.0, 5.0), curt_gold)
		draw_rect(Rect2(w - curtain_w - 4.0, h * 0.54, curtain_w + 4.0, 5.0), curt_gold)
		# Top scalloped valance
		draw_rect(Rect2(0.0, 0.0, w, 18.0), curt_dark)
		var scallops := 14
		var sc_step := w / float(scallops)
		for k in range(scallops):
			draw_circle(Vector2((float(k) + 0.5) * sc_step, 18.0), sc_step * 0.48, curt_mid)
			draw_arc(Vector2((float(k) + 0.5) * sc_step, 18.0), sc_step * 0.48, 0.0, PI, 10, curt_gold, 2.0)

		# 5. Pulsing footlights along stage apron
		var bulb_count := 11
		for b in range(bulb_count):
			var bx := stage_left + stage_w * (float(b) + 0.5) / float(bulb_count)
			var by := floor_y + 4.0
			var pulse := 0.55 + 0.45 * sin(clock * 5.2 + float(b) * 0.85)
			var bcol := Color(1.0, 0.84, 0.42, 0.40 + 0.55 * pulse) if (b % 2 == 0) else Color(1.0, 0.62, 0.74, 0.40 + 0.55 * pulse)
			draw_circle(Vector2(bx, by), 7.0 + pulse * 3.0, Color(bcol.r, bcol.g, bcol.b, 0.25))
			draw_circle(Vector2(bx, by), 3.5, bcol)

		# 6. Cheering pixel Popushki silhouettes at the bottom!
		var audience_cols := [
			Color(0.95, 0.84, 0.90, 0.92),
			Color(0.68, 0.92, 0.84, 0.92),
			Color(1.00, 0.88, 0.58, 0.95),
			Color(0.76, 0.84, 1.00, 0.92),
			Color(0.98, 0.74, 0.78, 0.92),
			Color(0.84, 0.94, 0.70, 0.92),
		]
		for a_idx in range(audience_cols.size()):
			var ax := w * (0.20 + float(a_idx) * 0.12)
			var hop_speed := 6.5 + cheer_energy * 5.0
			var hop := absf(sin(clock * hop_speed + float(a_idx) * 1.15)) * (4.0 + cheer_energy * 7.0)
			var ay := h - 18.0 - hop
			var pcol: Color = audience_cols[a_idx]
			# Fluffy pixel Popushok body + little crown tuft + tiny wings
			draw_rect(Rect2(floorf(ax - 9.0), floorf(ay - 10.0), 18.0, 14.0), pcol)
			draw_rect(Rect2(floorf(ax - 7.0), floorf(ay - 14.0), 14.0, 6.0), pcol)
			# Little wing flap
			var wing_dy := -4.0 if sin(clock * 12.0 + float(a_idx)) > 0.0 else 0.0
			draw_rect(Rect2(floorf(ax - 13.0), floorf(ay - 8.0 + wing_dy), 4.0, 7.0), pcol)
			draw_rect(Rect2(floorf(ax + 9.0), floorf(ay - 8.0 + wing_dy), 4.0, 7.0), pcol)
			# Tiny gold crown & eyes
			draw_rect(Rect2(floorf(ax - 4.0), floorf(ay - 17.0), 8.0, 3.0), Color(0.98, 0.82, 0.30, 0.95))
			draw_rect(Rect2(floorf(ax - 4.0), floorf(ay - 9.0), 2.0, 2.0), Color(0.14, 0.06, 0.06, 1.0))
			draw_rect(Rect2(floorf(ax + 2.0), floorf(ay - 9.0), 2.0, 2.0), Color(0.14, 0.06, 0.06, 1.0))

		# 7. Floating hit feedback labels ("Идеально!", "Отлично!", "Мимо")
		if bold_font != null:
			for fb in feedbacks:
				var age := float(fb.get("age", 0.0))
				var max_age := maxf(0.01, float(fb.get("max_age", 0.75)))
				var t := clampf(age / max_age, 0.0, 1.0)
				var lane := int(fb.get("lane", 0))
				var fx := stage_left + stage_w * (float(lane) + 0.5) / 4.0
				var fy := hit_y - 26.0 - t * 34.0
				var fcol: Color = fb.get("color", Color.WHITE)
				var draw_col := Color(fcol.r, fcol.g, fcol.b, 1.0 - t)
				var txt := str(fb.get("text", ""))
				draw_string(bold_font, Vector2(fx - 70.0, fy), txt, HORIZONTAL_ALIGNMENT_CENTER, 140.0, 17, draw_col)

		# 8. Ready / Finished spotlight prompt inside stage
		if not is_playing and bold_font != null:
			var banner_y := h * 0.40
			draw_rect(Rect2(w * 0.16, banner_y - 34.0, w * 0.68, 76.0), Color(0.12, 0.05, 0.09, 0.86))
			draw_rect(Rect2(w * 0.16, banner_y - 34.0, w * 0.68, 76.0), Color(0.95, 0.78, 0.34, 0.85), false, 2.0)
			if is_finished:
				var res_title := "Браво! Итоговый счёт: %d" % score
				var res_sub := "★ Звезда сцены! Набери 8+ для короны и ауры." if score < 8 else "★ Бис! Звёздная аура и награда Короны сияют!"
				draw_string(bold_font, Vector2(w * 0.18, banner_y - 4.0), res_title, HORIZONTAL_ALIGNMENT_CENTER, w * 0.64, 21, Color(1.0, 0.92, 0.58, 1.0))
				if body_font != null:
					draw_string(body_font, Vector2(w * 0.18, banner_y + 24.0), res_sub, HORIZONTAL_ALIGNMENT_CENTER, w * 0.64, 15, Color(0.98, 0.94, 0.86, 0.95))
			else:
				draw_string(bold_font, Vector2(w * 0.18, banner_y - 4.0), "Театральная сцена «Пухраоке»", HORIZONTAL_ALIGNMENT_CENTER, w * 0.64, 20, Color(1.0, 0.92, 0.58, 1.0))
				if body_font != null:
					draw_string(body_font, Vector2(w * 0.18, banner_y + 24.0), "Нажмите «▶ Старт», ловите нотки клавишами 1–4 / A–F или кликом!", HORIZONTAL_ALIGNMENT_CENTER, w * 0.64, 14, Color(0.98, 0.94, 0.86, 0.95))


class MothIconControl extends Control:
	var primary: Color = Color("#a2f6ff")
	var accent: Color = Color("#ffffff")
	var caught: bool = false
	var clock: float = 0.0

	func _init() -> void:
		custom_minimum_size = Vector2(30, 26)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		var cx := size.x * 0.5
		var cy := size.y * 0.5
		var flap := 1.0 if not caught else (0.78 + 0.22 * sin(clock * 7.0))
		var wing_col := primary if caught else Color(0.32, 0.36, 0.38, 0.55)
		var acc_col := accent if caught else Color(0.45, 0.48, 0.50, 0.45)
		if caught:
			draw_circle(Vector2(cx, cy), 12.0, Color(primary.r, primary.g, primary.b, 0.22))
		# Wings
		var wx := 9.0 * flap
		draw_rect(Rect2(floorf(cx - wx - 1.0), floorf(cy - 6.0), ceilf(wx), 9.0), wing_col)
		draw_rect(Rect2(floorf(cx + 1.0), floorf(cy - 6.0), ceilf(wx), 9.0), wing_col)
		draw_rect(Rect2(floorf(cx - wx * 0.7), floorf(cy + 2.0), ceilf(wx * 0.65), 5.0), wing_col)
		draw_rect(Rect2(floorf(cx + 1.0), floorf(cy + 2.0), ceilf(wx * 0.65), 5.0), wing_col)
		# Wing accents & body
		draw_rect(Rect2(floorf(cx - wx * 0.65), floorf(cy - 4.0), 3.0, 3.0), acc_col)
		draw_rect(Rect2(floorf(cx + wx * 0.65 - 2.0), floorf(cy - 4.0), 3.0, 3.0), acc_col)
		draw_rect(Rect2(floorf(cx - 1.0), floorf(cy - 5.0), 2.0, 11.0), Color(0.16, 0.14, 0.20, 0.95) if caught else Color(0.24, 0.26, 0.28, 0.75))


class MothPondCanvas extends Control:
	signal moth_clicked(click_pos: Vector2)

	var clock: float = 0.0
	var is_playing: bool = false
	var is_finished: bool = false
	var score: int = 0
	var moths: Array[Dictionary] = []  # {species: Dict, pos: Vector2, vel: Vector2, phase: float}
	var sparkles: Array[Dictionary] = []  # {pos: Vector2, vel: Vector2, color: Color, age: float, max_age: float}
	var ripples: Array[Dictionary] = []  # {pos: Vector2, age: float, max_age: float, hit: bool}
	var popups: Array[Dictionary] = []  # {text: String, pos: Vector2, color: Color, age: float, max_age: float}

	func _init() -> void:
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				accept_event()
				moth_clicked.emit(mb.position)

	func add_catch_fx(pos: Vector2, col: Color, popup_text: String) -> void:
		ripples.append({"pos": pos, "age": 0.0, "max_age": 0.55, "hit": true})
		popups.append({"text": popup_text, "pos": pos + Vector2(0.0, -14.0), "color": col, "age": 0.0, "max_age": 0.95})
		for i in range(12):
			var ang := float(i) * TAU / 12.0 + randf_range(-0.18, 0.18)
			var spd := randf_range(38.0, 96.0)
			sparkles.append({
				"pos": pos,
				"vel": Vector2(cos(ang), sin(ang)) * spd,
				"color": col if (i % 2 == 0) else Color(1.0, 0.97, 0.80, 1.0),
				"age": 0.0,
				"max_age": randf_range(0.35, 0.65),
			})

	func add_miss_ripple(pos: Vector2) -> void:
		ripples.append({"pos": pos, "age": 0.0, "max_age": 0.45, "hit": false})

	func step(delta: float) -> void:
		var w := maxf(size.x, 320.0)
		var h := maxf(size.y, 180.0)
		var margin_x := 38.0
		var margin_y := 34.0
		for m in moths:
			var pos: Vector2 = m["pos"]
			var vel: Vector2 = m["vel"]
			var ph := float(m["phase"])
			pos += vel * delta
			pos.y += sin(clock * 4.2 + ph) * 18.0 * delta
			if pos.x < margin_x:
				pos.x = margin_x
				vel.x = absf(vel.x)
			elif pos.x > w - margin_x:
				pos.x = w - margin_x
				vel.x = -absf(vel.x)
			if pos.y < margin_y:
				pos.y = margin_y
				vel.y = absf(vel.y)
			elif pos.y > h - margin_y:
				pos.y = h - margin_y
				vel.y = -absf(vel.y)
			m["pos"] = pos
			m["vel"] = vel

		for idx in range(sparkles.size() - 1, -1, -1):
			var sp: Dictionary = sparkles[idx]
			sp["age"] = float(sp["age"]) + delta
			sp["pos"] = (sp["pos"] as Vector2) + (sp["vel"] as Vector2) * delta
			sp["vel"] = (sp["vel"] as Vector2) * (1.0 - minf(delta * 3.0, 0.5))
			if float(sp["age"]) >= float(sp["max_age"]):
				sparkles.remove_at(idx)

		for idx in range(ripples.size() - 1, -1, -1):
			var rp: Dictionary = ripples[idx]
			rp["age"] = float(rp["age"]) + delta
			if float(rp["age"]) >= float(rp["max_age"]):
				ripples.remove_at(idx)

		for idx in range(popups.size() - 1, -1, -1):
			var pp: Dictionary = popups[idx]
			pp["age"] = float(pp["age"]) + delta
			if float(pp["age"]) >= float(pp["max_age"]):
				popups.remove_at(idx)

	func _draw() -> void:
		var s := size
		if s.x <= 8.0 or s.y <= 8.0:
			return
		var w := s.x
		var h := s.y

		# 1. Dark turquoise Magic Pond surface & mossy bank rim
		draw_rect(Rect2(0.0, 0.0, w, h), Color(0.04, 0.16, 0.21, 1.0))
		draw_rect(Rect2(0.0, h * 0.14, w, h * 0.86), Color(0.06, 0.22, 0.27, 0.85))
		draw_rect(Rect2(0.0, h * 0.36, w, h * 0.64), Color(0.08, 0.28, 0.33, 0.65))

		# Shore mist & reeds
		draw_rect(Rect2(0.0, 0.0, w, 14.0), Color(0.05, 0.13, 0.14, 0.95))
		for r_i in range(6):
			var rx_l := 12.0 + float(r_i) * 14.0
			var rx_r := w - 12.0 - float(r_i) * 14.0
			var sway := sin(clock * 1.5 + float(r_i)) * 3.0
			draw_line(Vector2(rx_l, h), Vector2(rx_l + sway, h - 38.0 - float(r_i % 3) * 10.0), Color(0.11, 0.34, 0.26, 0.85), 3.0)
			draw_line(Vector2(rx_r, h), Vector2(rx_r - sway, h - 36.0 - float((r_i + 1) % 3) * 10.0), Color(0.11, 0.34, 0.26, 0.85), 3.0)

		# 2. Moon reflection & shimmering ripples
		var moon_x := w * 0.78
		var moon_y := h * 0.22
		draw_circle(Vector2(moon_x, moon_y), 36.0 + sin(clock * 1.6) * 2.0, Color(0.76, 0.96, 1.0, 0.10))
		draw_circle(Vector2(moon_x, moon_y), 21.0, Color(0.86, 0.98, 1.0, 0.20))
		for s_i in range(6):
			var sy := moon_y + 24.0 + float(s_i) * 14.0
			var sw := 32.0 - float(s_i) * 3.5 + sin(clock * 2.6 + float(s_i)) * 5.0
			var sx := moon_x - sw * 0.5 + sin(clock * 1.9 + float(s_i) * 1.2) * 4.0
			draw_rect(Rect2(sx, sy, maxf(8.0, sw), 3.0), Color(0.84, 0.98, 1.0, 0.22 - float(s_i) * 0.025))

		# 3. Lily pads & tiny water lilies
		var pads := [
			Vector3(w * 0.18, h * 0.70, 26.0),
			Vector3(w * 0.38, h * 0.34, 20.0),
			Vector3(w * 0.55, h * 0.76, 28.0),
			Vector3(w * 0.82, h * 0.68, 24.0),
			Vector3(w * 0.24, h * 0.26, 18.0),
		]
		for p_idx in range(pads.size()):
			var pad: Vector3 = pads[p_idx]
			var bob := sin(clock * 1.3 + float(p_idx) * 1.4) * 1.5
			var pc := Vector2(pad.x, pad.y + bob)
			draw_circle(pc, pad.z, Color(0.11, 0.40, 0.29, 0.92))
			draw_arc(pc, pad.z, 0.0, TAU, 20, Color(0.20, 0.56, 0.40, 0.85), 2.0)
			# Pie-slice notch
			draw_colored_polygon(PackedVector2Array([pc, pc + Vector2(pad.z, -5.0), pc + Vector2(pad.z, 6.0)]), Color(0.06, 0.22, 0.27, 1.0))
			if p_idx % 2 == 0:
				draw_circle(pc + Vector2(-4.0, -3.0), 5.5, Color(1.0, 0.85, 0.92, 0.92))
				draw_circle(pc + Vector2(-4.0, -3.0), 2.0, Color(1.0, 0.90, 0.42, 1.0))

		# 4. Click ripples
		for rp in ripples:
			var age := float(rp["age"])
			var max_age := maxf(0.01, float(rp["max_age"]))
			var t := clampf(age / max_age, 0.0, 1.0)
			var rcol := Color(0.65, 0.98, 1.0, 0.75 * (1.0 - t)) if bool(rp.get("hit", false)) else Color(0.55, 0.82, 0.88, 0.45 * (1.0 - t))
			draw_arc(rp["pos"], 8.0 + t * 28.0, 0.0, TAU, 22, rcol, 2.0)

		# 5. Glowing fluttering moths
		for m in moths:
			var sp: Dictionary = m["species"]
			var pos: Vector2 = m["pos"]
			var ph := float(m["phase"])
			var col := Color(str(sp.get("color", "#a2f6ff")))
			var acc := Color(str(sp.get("accent", "#ffffff")))
			var flap := 0.58 + 0.42 * absf(sin(clock * 11.5 + ph))
			var glow_r := 21.0 + sin(clock * 4.5 + ph) * 3.0

			draw_circle(pos, glow_r, Color(col.r, col.g, col.b, 0.16))
			draw_circle(pos, glow_r * 0.58, Color(col.r, col.g, col.b, 0.28))

			var wx := 13.0 * flap
			# Upper & lower pixel wings
			draw_rect(Rect2(floorf(pos.x - wx - 2.0), floorf(pos.y - 9.0), ceilf(wx), 11.0), col)
			draw_rect(Rect2(floorf(pos.x + 2.0), floorf(pos.y - 9.0), ceilf(wx), 11.0), col)
			draw_rect(Rect2(floorf(pos.x - wx * 0.72 - 1.0), floorf(pos.y + 2.0), ceilf(wx * 0.68), 7.0), col)
			draw_rect(Rect2(floorf(pos.x + 1.0), floorf(pos.y + 2.0), ceilf(wx * 0.68), 7.0), col)
			# Wing accent dots
			draw_rect(Rect2(floorf(pos.x - wx * 0.65 - 1.0), floorf(pos.y - 6.0), 4.0, 4.0), acc)
			draw_rect(Rect2(floorf(pos.x + wx * 0.65 - 2.0), floorf(pos.y - 6.0), 4.0, 4.0), acc)
			# Body & antennae
			draw_rect(Rect2(floorf(pos.x - 2.0), floorf(pos.y - 7.0), 4.0, 14.0), Color(0.14, 0.16, 0.22, 0.95))
			draw_line(pos + Vector2(-1.0, -7.0), pos + Vector2(-5.0, -12.0), acc, 1.5)
			draw_line(pos + Vector2(1.0, -7.0), pos + Vector2(5.0, -12.0), acc, 1.5)

		# 6. Sparkle bursts
		for sp in sparkles:
			var age := float(sp["age"])
			var max_age := maxf(0.01, float(sp["max_age"]))
			var t := clampf(age / max_age, 0.0, 1.0)
			var scol: Color = sp["color"]
			var p: Vector2 = sp["pos"]
			draw_rect(Rect2(floorf(p.x - 2.0), floorf(p.y - 2.0), 4.0, 4.0), Color(scol.r, scol.g, scol.b, 1.0 - t))

		# 7. Floating catch popups
		var bold_font := PopuhovoTheme.get_bold_font()
		if bold_font != null:
			for pp in popups:
				var age := float(pp["age"])
				var max_age := maxf(0.01, float(pp["max_age"]))
				var t := clampf(age / max_age, 0.0, 1.0)
				var pcol: Color = pp["color"]
				var ppos: Vector2 = pp["pos"] + Vector2(0.0, -t * 24.0)
				draw_string(bold_font, ppos + Vector2(-90.0, 0.0), str(pp["text"]), HORIZONTAL_ALIGNMENT_CENTER, 180.0, 16, Color(pcol.r, pcol.g, pcol.b, 1.0 - t))

		# 8. Finished overlay prompt
		if is_finished and bold_font != null:
			var by := h * 0.42
			draw_rect(Rect2(w * 0.16, by - 34.0, w * 0.68, 72.0), Color(0.04, 0.14, 0.18, 0.88))
			draw_rect(Rect2(w * 0.16, by - 34.0, w * 0.68, 72.0), Color(0.64, 0.94, 0.96, 0.85), false, 2.0)
			draw_string(bold_font, Vector2(w * 0.18, by - 2.0), "Ловля завершена! Очки: %d" % score, HORIZONTAL_ALIGNMENT_CENTER, w * 0.64, 21, Color(0.96, 0.99, 0.86, 1.0))
			var body_font := PopuhovoTheme.get_body_font()
			if body_font != null:
				draw_string(body_font, Vector2(w * 0.18, by + 24.0), "Нажмите «↻ Сыграть ещё», чтобы поймать редких мотыльков!", HORIZONTAL_ALIGNMENT_CENTER, w * 0.64, 15, Color(0.76, 0.96, 0.98, 0.95))


var _active_mode: String = "puhraoke"
var _clock: float = 0.0

var _mode_btns: Dictionary = {}
var _mode_containers: Dictionary = {}
var _header_title_lbl: Label

# Mode A: Puhraoke
var _puh_stage: PuhraokeStageCanvas
var _puh_score_lbl: Label
var _puh_best_lbl: Label
var _puh_time_lbl: Label
var _puh_start_btn: Button
var _puh_lane_btns: Array[Button] = []
var _puh_playing: bool = false
var _puh_finished: bool = false
var _puh_time: float = 0.0
var _puh_score: int = 0
var _puh_combo: int = 0
var _puh_notes: Array[Dictionary] = []

# Mode B: School Quiz
var _quiz_progress_lbl: Label
var _quiz_score_lbl: Label
var _quiz_best_lbl: Label
var _quiz_question_lbl: Label
var _quiz_explain_lbl: Label
var _quiz_grade_lbl: Label
var _quiz_choice_btns: Array[Button] = []
var _quiz_next_btn: Button
var _quiz_replay_btn: Button
var _quiz_pool: Array[Dictionary] = []
var _quiz_idx: int = 0
var _quiz_correct: int = 0
var _quiz_answered: bool = false
var _quiz_finished: bool = false
var _quiz_recorded: bool = false

# Mode C: Moth Catch
var _moth_pond: MothPondCanvas
var _moth_score_lbl: Label
var _moth_best_lbl: Label
var _moth_time_lbl: Label
var _moth_replay_btn: Button
var _moth_badge_items: Array[Dictionary] = []  # {id, icon, status_lbl, card}
var _moth_playing: bool = false
var _moth_finished: bool = false
var _moth_time: float = MOTH_ROUND_DURATION
var _moth_score: int = 0
var _moth_caught_count: int = 0
var _moth_spawn_cd: float = 0.0


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	EventBus.minigame_requested.connect(_open_game)


func open_mode(game_id: String) -> void:
	_open_game(game_id)


func _open_game(game_id: String) -> void:
	var target := game_id if MODE_ORDER.has(game_id) else "puhraoke"
	visible = true
	AudioSystem.play_page_turn()
	_switch_mode(target)
	PopuhovoTheme.sync_modal_lock(get_parent())


func _close_modal() -> void:
	_puh_playing = false
	_moth_playing = false
	if _puh_stage != null:
		_puh_stage.is_playing = false
	if _moth_pond != null:
		_moth_pond.is_playing = false
	visible = false
	PopuhovoTheme.sync_modal_lock(get_parent())


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("toggle_pause"):
		get_viewport().set_input_as_handled()
		_close_modal()
		return
	if _active_mode == "puhraoke" and event is InputEventKey:
		var kev := event as InputEventKey
		if kev.pressed and not kev.echo:
			var lane := _keycode_to_lane(kev.physical_keycode, kev.keycode)
			if lane >= 0:
				get_viewport().set_input_as_handled()
				_hit_puhraoke_lane(lane)


func _keycode_to_lane(phys: Key, logical: Key) -> int:
	if phys == KEY_1 or phys == KEY_A or logical == KEY_1 or logical == KEY_A:
		return 0
	if phys == KEY_2 or phys == KEY_S or logical == KEY_2 or logical == KEY_S:
		return 1
	if phys == KEY_3 or phys == KEY_D or logical == KEY_3 or logical == KEY_D:
		return 2
	if phys == KEY_4 or phys == KEY_F or logical == KEY_4 or logical == KEY_F:
		return 3
	return -1


func _build_ui() -> void:
	var scrim := ColorRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.06, 0.04, 0.06, 0.60)
	add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var book := PanelContainer.new()
	book.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	book.custom_minimum_size = Vector2(972, 608)
	book.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(36, 30))
	center.add_child(book)

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 10)
	book.add_child(root_vbox)

	# Header Row: Title + 3 Mode Switch Buttons + Close
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	root_vbox.add_child(hdr)

	_header_title_lbl = PopuhovoTheme.make_label("Игры Попухово", 24, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_header_title_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(_header_title_lbl)

	var hdr_sp := Control.new()
	hdr_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(hdr_sp)

	for mid in MODE_ORDER:
		var mbtn := PopuhovoTheme.make_button(str(MODE_TITLES[mid]), "", 14, Vector2(146, 40), 28)
		mbtn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mbtn.pressed.connect(func() -> void: _switch_mode(mid))
		hdr.add_child(mbtn)
		_mode_btns[mid] = mbtn

	var close_btn := PopuhovoTheme.make_button("✕ [Esc]", "", 14, Vector2(120, 40), 28)
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(_close_modal)
	hdr.add_child(close_btn)

	# Mode Body Stack
	var body_stack := Control.new()
	body_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(body_stack)

	var puh_box := _build_puhraoke_panel()
	body_stack.add_child(puh_box)
	_mode_containers["puhraoke"] = puh_box

	var quiz_box := _build_quiz_panel()
	body_stack.add_child(quiz_box)
	_mode_containers["school_quiz"] = quiz_box

	var moth_box := _build_moth_panel()
	body_stack.add_child(moth_box)
	_mode_containers["moth_catch"] = moth_box


func _switch_mode(mode_id: String) -> void:
	var target := mode_id if MODE_ORDER.has(mode_id) else "puhraoke"
	# Pause active timers when leaving a tab
	if _active_mode != target:
		_puh_playing = false
		_moth_playing = false
		if _puh_stage != null:
			_puh_stage.is_playing = false
		if _moth_pond != null:
			_moth_pond.is_playing = false

	_active_mode = target
	for mid in MODE_ORDER:
		var cont: Control = _mode_containers.get(mid, null)
		if cont != null:
			cont.visible = (mid == _active_mode)
		var btn: Button = _mode_btns.get(mid, null)
		if btn != null:
			btn.modulate = Color(1.0, 0.96, 0.78, 1.0) if mid == _active_mode else Color(0.88, 0.84, 0.80, 0.90)

	match _active_mode:
		"puhraoke":
			_header_title_lbl.text = "Театр «Пухраоке»"
			_reset_puhraoke_idle()
		"school_quiz":
			_header_title_lbl.text = "Школа Попухово"
			_start_quiz_round()
		"moth_catch":
			_header_title_lbl.text = "Волшебный пруд"
			_start_moth_round()


# ==============================================================================
# MODE A: PUHRAOKE RHYTHM STAGE
# ==============================================================================

func _build_puhraoke_panel() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.add_theme_constant_override("separation", 10)

	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 14)
	box.add_child(top_bar)

	var sub_lbl := PopuhovoTheme.make_label("Ритм-сцена: нажимайте 1–4, A/S/D/F или кнопки в такт нотам!", 14, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	sub_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	top_bar.add_child(sub_lbl)

	_puh_score_lbl = PopuhovoTheme.make_label("Счёт: 0", 16, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	top_bar.add_child(_puh_score_lbl)

	_puh_best_lbl = PopuhovoTheme.make_label("Рекорд: 0", 16, Color("8a5a2b"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	top_bar.add_child(_puh_best_lbl)

	_puh_time_lbl = PopuhovoTheme.make_label("18.0с", 16, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_puh_time_lbl.custom_minimum_size = Vector2(60, 0)
	top_bar.add_child(_puh_time_lbl)

	_puh_start_btn = PopuhovoTheme.make_button("▶ Старт", "", 14, Vector2(164, 40), 28)
	_puh_start_btn.pressed.connect(_start_puhraoke_round)
	top_bar.add_child(_puh_start_btn)

	var stage_frame := PanelContainer.new()
	stage_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var st_sb := StyleBoxFlat.new()
	st_sb.bg_color = Color(0.14, 0.06, 0.11, 1.0)
	st_sb.border_color = Color("d8a45c")
	st_sb.set_border_width_all(3)
	st_sb.set_corner_radius_all(10)
	stage_frame.add_theme_stylebox_override("panel", st_sb)
	box.add_child(stage_frame)

	_puh_stage = PuhraokeStageCanvas.new()
	_puh_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage_frame.add_child(_puh_stage)

	var lane_bar := HBoxContainer.new()
	lane_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lane_bar.add_theme_constant_override("separation", 10)
	box.add_child(lane_bar)

	_puh_lane_btns.clear()
	for i in range(4):
		var lane_idx := i
		var lbtn := PopuhovoTheme.make_button(LANE_LABELS[i], "", 15, Vector2(160, 44), 28)
		lbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbtn.modulate = LANE_COLORS[i].lerp(Color.WHITE, 0.45)
		lbtn.pressed.connect(func() -> void: _hit_puhraoke_lane(lane_idx))
		lane_bar.add_child(lbtn)
		_puh_lane_btns.append(lbtn)

	return box


func _reset_puhraoke_idle() -> void:
	_puh_playing = false
	_puh_finished = false
	_puh_time = 0.0
	_puh_score = 0
	_puh_combo = 0
	_puh_notes.clear()
	if _puh_stage != null:
		_puh_stage.is_playing = false
		_puh_stage.is_finished = false
		_puh_stage.round_time = 0.0
		_puh_stage.score = 0
		_puh_stage.combo = 0
		_puh_stage.notes = _puh_notes
		_puh_stage.feedbacks.clear()
		_puh_stage.queue_redraw()
	if _puh_start_btn != null:
		_puh_start_btn.text = "▶ Старт"
	_refresh_puhraoke_hud()


func _start_puhraoke_round() -> void:
	_puh_playing = true
	_puh_finished = false
	_puh_time = 0.0
	_puh_score = 0
	_puh_combo = 0
	_puh_notes = _generate_puhraoke_chart()
	if _puh_stage != null:
		_puh_stage.is_playing = true
		_puh_stage.is_finished = false
		_puh_stage.round_time = 0.0
		_puh_stage.score = 0
		_puh_stage.combo = 0
		_puh_stage.notes = _puh_notes
		_puh_stage.feedbacks.clear()
		_puh_stage.cheer_energy = 0.4
		_puh_stage.queue_redraw()
	if _puh_start_btn != null:
		_puh_start_btn.text = "↻ Заново"
	AudioSystem.play_chirp("player_baby")
	_refresh_puhraoke_hud()


func _generate_puhraoke_chart() -> Array[Dictionary]:
	# 20 scheduled notes across 1.15s .. 16.45s inside an 18s musical round
	var pattern: Array[int] = [0, 1, 2, 3, 2, 1, 0, 2, 1, 3, 0, 2, 1, 3, 2, 0, 1, 2, 3, 1]
	var offsets: Array[float] = [
		1.15, 1.95, 2.75, 3.55, 4.35,
		5.15, 5.95, 6.70, 7.50, 8.25,
		9.05, 9.80, 10.60, 11.35, 12.15,
		12.90, 13.70, 14.55, 15.40, 16.30,
	]
	var out: Array[Dictionary] = []
	for i in range(mini(pattern.size(), offsets.size())):
		out.append({
			"lane": pattern[i],
			"hit_time": offsets[i],
			"state": "pending",
		})
	return out


func _hit_puhraoke_lane(lane: int) -> void:
	if lane < 0 or lane > 3:
		return
	if _puh_stage != null:
		_puh_stage.lane_flash[lane] = 1.0
		_puh_stage.queue_redraw()

	if AudioSystem.has_method("_push_tone"):
		AudioSystem._push_tone(LANE_FREQS[lane], LANE_FREQS[lane] * 1.03, 0.12, 0.18, "sine")

	if not _puh_playing:
		return

	# Find earliest pending note in this lane within hit window
	var best_idx := -1
	var best_dt := 999.0
	for i in range(_puh_notes.size()):
		var n: Dictionary = _puh_notes[i]
		if int(n["lane"]) != lane or str(n["state"]) != "pending":
			continue
		var dt := absf(float(n["hit_time"]) - _puh_time)
		if dt <= PUHRAOKE_GOOD_WIN and dt < best_dt:
			best_dt = dt
			best_idx = i

	if best_idx >= 0:
		_puh_notes[best_idx]["state"] = "hit"
		if best_dt <= PUHRAOKE_PERFECT_WIN:
			_puh_score += 2
			_puh_combo += 1
			if _puh_stage != null:
				_puh_stage.add_feedback("Идеально!", lane, Color("#ffe86b"))
				_puh_stage.cheer_energy = minf(1.0, _puh_stage.cheer_energy + 0.45)
		else:
			_puh_score += 1
			_puh_combo += 1
			if _puh_stage != null:
				_puh_stage.add_feedback("Отлично!", lane, Color("#7ef7c8"))
				_puh_stage.cheer_energy = minf(1.0, _puh_stage.cheer_energy + 0.25)
	else:
		# Pressed with no note in window
		_puh_combo = 0
		if _puh_stage != null:
			_puh_stage.add_feedback("Мимо", lane, Color("#ff8a8a"))
		if AudioSystem.has_method("_push_tone"):
			AudioSystem._push_tone(185.0, 140.0, 0.08, 0.10, "tri")

	_refresh_puhraoke_hud()


func _step_puhraoke(delta: float) -> void:
	if _puh_stage == null:
		return
	_puh_stage.clock = _clock
	_puh_stage.step(delta)
	if _puh_playing:
		_puh_time += delta
		_puh_stage.round_time = _puh_time
		for n in _puh_notes:
			if str(n["state"]) == "pending" and (_puh_time - float(n["hit_time"])) > PUHRAOKE_MISS_PAST:
				n["state"] = "missed"
				_puh_combo = 0
				_puh_stage.add_feedback("Мимо", int(n["lane"]), Color("#ff8a8a"))
		if _puh_time >= PUHRAOKE_DURATION:
			_finish_puhraoke_round()
		else:
			_refresh_puhraoke_hud()
	_puh_stage.queue_redraw()


func _finish_puhraoke_round() -> void:
	_puh_playing = false
	_puh_finished = true
	_puh_time = PUHRAOKE_DURATION
	if _puh_stage != null:
		_puh_stage.is_playing = false
		_puh_stage.is_finished = true
		_puh_stage.round_time = _puh_time
		_puh_stage.score = _puh_score
		_puh_stage.combo = _puh_combo
		_puh_stage.cheer_energy = 1.0 if _puh_score >= 8 else 0.5
		_puh_stage.queue_redraw()
	if _puh_start_btn != null:
		_puh_start_btn.text = "↻ Сыграть ещё"
	FluffSystem.record_minigame_score("puhraoke", _puh_score)
	if _puh_score >= 8:
		AudioSystem.play_celebrate_chord()
	else:
		AudioSystem.play_berry_pick()
	_refresh_puhraoke_hud()


func _refresh_puhraoke_hud() -> void:
	var best := int(FluffSystem.minigame_best_scores.get("puhraoke", 0))
	if _puh_stage != null:
		_puh_stage.score = _puh_score
		_puh_stage.combo = _puh_combo
	if _puh_score_lbl != null:
		_puh_score_lbl.text = "Счёт: %d" % _puh_score if _puh_combo < 2 else "Счёт: %d (×%d)" % [_puh_score, _puh_combo]
	if _puh_best_lbl != null:
		_puh_best_lbl.text = "Рекорд: %d" % maxi(best, _puh_score if _puh_finished else 0)
	if _puh_time_lbl != null:
		var rem := maxf(0.0, PUHRAOKE_DURATION - _puh_time)
		_puh_time_lbl.text = "%.1fс" % rem


# ==============================================================================
# MODE B: SCHOOL QUIZ
# ==============================================================================

func _build_quiz_panel() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.add_theme_constant_override("separation", 12)

	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 14)
	box.add_child(top_bar)

	_quiz_progress_lbl = PopuhovoTheme.make_label("Вопрос 1 / 5", 17, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_quiz_progress_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(_quiz_progress_lbl)

	_quiz_score_lbl = PopuhovoTheme.make_label("Верно: 0 / 5", 17, Color("2c6a38"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	top_bar.add_child(_quiz_score_lbl)

	_quiz_best_lbl = PopuhovoTheme.make_label("Рекорд: 0 / 5", 16, Color("8a5a2b"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	top_bar.add_child(_quiz_best_lbl)

	# Chalkboard-style framed question card
	var board := PanelContainer.new()
	board.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board.custom_minimum_size = Vector2(0, 178)
	var b_sb := StyleBoxFlat.new()
	b_sb.bg_color = Color(0.11, 0.24, 0.18, 1.0)
	b_sb.border_color = Color("b58246")
	b_sb.set_border_width_all(5)
	b_sb.set_corner_radius_all(10)
	b_sb.content_margin_left = 26
	b_sb.content_margin_right = 26
	b_sb.content_margin_top = 18
	b_sb.content_margin_bottom = 18
	board.add_theme_stylebox_override("panel", b_sb)
	box.add_child(board)

	var board_vbox := VBoxContainer.new()
	board_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board_vbox.add_theme_constant_override("separation", 10)
	board.add_child(board_vbox)

	var chalk_tag := PopuhovoTheme.make_label("✦ Школьная доска Попухово ✦", 14, Color(0.82, 0.92, 0.78, 0.85), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	board_vbox.add_child(chalk_tag)

	_quiz_question_lbl = PopuhovoTheme.make_label("", 22, Color(0.97, 0.96, 0.89, 1.0), HORIZONTAL_ALIGNMENT_CENTER, true)
	_quiz_question_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_quiz_question_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	board_vbox.add_child(_quiz_question_lbl)

	_quiz_grade_lbl = PopuhovoTheme.make_label("", 24, Color(1.0, 0.90, 0.45, 1.0), HORIZONTAL_ALIGNMENT_CENTER, true)
	_quiz_grade_lbl.visible = false
	board_vbox.add_child(_quiz_grade_lbl)

	_quiz_explain_lbl = PopuhovoTheme.make_label("", 16, Color(0.86, 0.96, 0.86, 0.96), HORIZONTAL_ALIGNMENT_CENTER)
	_quiz_explain_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quiz_explain_lbl.visible = false
	board_vbox.add_child(_quiz_explain_lbl)

	# 4 Answer Buttons (A / B / C / D) in 2x2 grid
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 10)
	box.add_child(grid)

	_quiz_choice_btns.clear()
	for i in range(4):
		var c_idx := i
		var cbtn := PopuhovoTheme.make_button("", "", 15, Vector2(360, 64), 28)
		cbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cbtn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cbtn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		cbtn.pressed.connect(func() -> void: _answer_quiz(c_idx))
		grid.add_child(cbtn)
		_quiz_choice_btns.append(cbtn)

	# Footer Action Row
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 12)
	box.add_child(foot)

	var foot_sp := Control.new()
	foot_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(foot_sp)

	_quiz_next_btn = PopuhovoTheme.make_button("Следующий вопрос →", "", 15, Vector2(236, 42), 28)
	_quiz_next_btn.visible = false
	_quiz_next_btn.pressed.connect(_advance_quiz)
	foot.add_child(_quiz_next_btn)

	_quiz_replay_btn = PopuhovoTheme.make_button("↻ Новый урок", "", 15, Vector2(194, 42), 28)
	_quiz_replay_btn.pressed.connect(_start_quiz_round)
	foot.add_child(_quiz_replay_btn)

	return box


func _start_quiz_round() -> void:
	var raw := DataRegistry.get_quiz_questions()
	var pool: Array[Dictionary] = []
	for q in raw:
		pool.append(q)
	pool.shuffle()
	_quiz_pool.clear()
	for i in range(mini(QUIZ_ROUND_SIZE, pool.size())):
		_quiz_pool.append(pool[i])

	_quiz_idx = 0
	_quiz_correct = 0
	_quiz_answered = false
	_quiz_finished = _quiz_pool.is_empty()
	_quiz_recorded = false
	_refresh_quiz_view()


func _refresh_quiz_view() -> void:
	var total := _quiz_pool.size()
	var best := int(FluffSystem.minigame_best_scores.get("school_quiz", 0))
	if _quiz_score_lbl != null:
		_quiz_score_lbl.text = "Верно: %d / %d" % [_quiz_correct, maxi(1, total)]
	if _quiz_best_lbl != null:
		_quiz_best_lbl.text = "Рекорд: %d / %d" % [best, QUIZ_ROUND_SIZE]

	if _quiz_finished or _quiz_idx >= total:
		_show_quiz_summary()
		return

	var q: Dictionary = _quiz_pool[_quiz_idx]
	if _quiz_progress_lbl != null:
		_quiz_progress_lbl.text = "Вопрос %d / %d" % [_quiz_idx + 1, total]
	if _quiz_question_lbl != null:
		_quiz_question_lbl.text = str(q.get("question", ""))
	if _quiz_grade_lbl != null:
		_quiz_grade_lbl.visible = false
	if _quiz_explain_lbl != null:
		_quiz_explain_lbl.visible = false
		_quiz_explain_lbl.text = ""
	if _quiz_next_btn != null:
		_quiz_next_btn.visible = false

	var choices: Array = q.get("choices", [])
	var letters := ["A", "B", "C", "D"]
	for i in range(4):
		var btn: Button = _quiz_choice_btns[i]
		btn.visible = i < choices.size()
		btn.disabled = false
		btn.modulate = Color.WHITE
		if i < choices.size():
			btn.text = "%s) %s" % [letters[i], str(choices[i])]


func _answer_quiz(choice_idx: int) -> void:
	if _quiz_answered or _quiz_finished or _quiz_idx >= _quiz_pool.size():
		return
	_quiz_answered = true
	var q: Dictionary = _quiz_pool[_quiz_idx]
	var correct_idx := int(q.get("correct", 0))
	var is_right := (choice_idx == correct_idx)
	if is_right:
		_quiz_correct += 1
		AudioSystem.play_berry_pick()
	else:
		AudioSystem.play_chirp("trepuh_state")

	for i in range(4):
		var btn: Button = _quiz_choice_btns[i]
		btn.disabled = true
		if i == correct_idx:
			btn.modulate = Color(0.72, 1.0, 0.74, 1.0)
		elif i == choice_idx and not is_right:
			btn.modulate = Color(1.0, 0.68, 0.68, 1.0)
		else:
			btn.modulate = Color(0.84, 0.80, 0.76, 0.85)

	var prefix := "✓ Верно! " if is_right else "✗ Почти! "
	if _quiz_explain_lbl != null:
		_quiz_explain_lbl.text = prefix + str(q.get("explain", ""))
		_quiz_explain_lbl.add_theme_color_override("font_color", Color(0.78, 0.98, 0.80, 1.0) if is_right else Color(1.0, 0.86, 0.72, 1.0))
		_quiz_explain_lbl.visible = true

	var total := _quiz_pool.size()
	if _quiz_score_lbl != null:
		_quiz_score_lbl.text = "Верно: %d / %d" % [_quiz_correct, total]

	if _quiz_idx + 1 >= total and not _quiz_recorded:
		_quiz_recorded = true
		FluffSystem.record_minigame_score("school_quiz", _quiz_correct)
		if _quiz_best_lbl != null:
			_quiz_best_lbl.text = "Рекорд: %d / %d" % [int(FluffSystem.minigame_best_scores.get("school_quiz", 0)), QUIZ_ROUND_SIZE]

	if _quiz_next_btn != null:
		_quiz_next_btn.text = "Итоги урока →" if (_quiz_idx + 1 >= total) else "Следующий вопрос →"
		_quiz_next_btn.visible = true


func _advance_quiz() -> void:
	_quiz_idx += 1
	_quiz_answered = false
	if _quiz_idx >= _quiz_pool.size():
		_quiz_finished = true
	_refresh_quiz_view()


func _show_quiz_summary() -> void:
	var total := maxi(1, _quiz_pool.size())
	if not _quiz_recorded and not _quiz_pool.is_empty():
		_quiz_recorded = true
		FluffSystem.record_minigame_score("school_quiz", _quiz_correct)

	var grade := "«Пи!»"
	var grade_col := Color(1.0, 0.82, 0.70, 1.0)
	var remark := "Не беда — перечитаем заметки и попробуем снова!"
	if _quiz_correct >= 4:
		grade = "«Мух!»"
		grade_col = Color(1.0, 0.90, 0.42, 1.0)
		remark = "Высшая похвала Гнездюха и Мятного попушка! Блестящий знаток Попухово!"
		AudioSystem.play_celebrate_chord()
	elif _quiz_correct >= 2:
		grade = "«Пух!»"
		grade_col = Color(0.76, 0.96, 0.82, 1.0)
		remark = "Хороший урок! Ещё немного прогулок по Попухово — и будет «Мух!»."

	if _quiz_progress_lbl != null:
		_quiz_progress_lbl.text = "Урок окончен!"
	if _quiz_score_lbl != null:
		_quiz_score_lbl.text = "Верно: %d / %d" % [_quiz_correct, total]
	if _quiz_best_lbl != null:
		_quiz_best_lbl.text = "Рекорд: %d / %d" % [int(FluffSystem.minigame_best_scores.get("school_quiz", 0)), QUIZ_ROUND_SIZE]
	if _quiz_question_lbl != null:
		_quiz_question_lbl.text = "Итог урока: %d из %d верных ответов" % [_quiz_correct, total]
	if _quiz_grade_lbl != null:
		_quiz_grade_lbl.text = "Школьная оценка: %s" % grade
		_quiz_grade_lbl.add_theme_color_override("font_color", grade_col)
		_quiz_grade_lbl.visible = true
	if _quiz_explain_lbl != null:
		_quiz_explain_lbl.text = remark
		_quiz_explain_lbl.add_theme_color_override("font_color", Color(0.92, 0.96, 0.88, 0.95))
		_quiz_explain_lbl.visible = true
	for btn in _quiz_choice_btns:
		btn.visible = false
	if _quiz_next_btn != null:
		_quiz_next_btn.visible = false


# ==============================================================================
# MODE C: NIGHT MOTH CATCH AT MAGIC POND
# ==============================================================================

func _build_moth_panel() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.add_theme_constant_override("separation", 8)

	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 12)
	box.add_child(top_bar)

	var sub_lbl := PopuhovoTheme.make_label("Кликайте по светящимся мотылькам над прудом (20 сек)!", 14, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	sub_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	top_bar.add_child(sub_lbl)

	_moth_score_lbl = PopuhovoTheme.make_label("Очки: 0", 16, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	top_bar.add_child(_moth_score_lbl)

	_moth_best_lbl = PopuhovoTheme.make_label("Рекорд: 0", 16, Color("8a5a2b"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	top_bar.add_child(_moth_best_lbl)

	_moth_time_lbl = PopuhovoTheme.make_label("20.0с", 16, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_moth_time_lbl.custom_minimum_size = Vector2(58, 0)
	top_bar.add_child(_moth_time_lbl)

	_moth_replay_btn = PopuhovoTheme.make_button("↻ Сыграть ещё", "", 14, Vector2(174, 40), 28)
	_moth_replay_btn.pressed.connect(_start_moth_round)
	top_bar.add_child(_moth_replay_btn)

	var pond_frame := PanelContainer.new()
	pond_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pond_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var p_sb := StyleBoxFlat.new()
	p_sb.bg_color = Color(0.04, 0.16, 0.21, 1.0)
	p_sb.border_color = Color("5d9fa8")
	p_sb.set_border_width_all(3)
	p_sb.set_corner_radius_all(10)
	pond_frame.add_theme_stylebox_override("panel", p_sb)
	box.add_child(pond_frame)

	_moth_pond = MothPondCanvas.new()
	_moth_pond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_moth_pond.moth_clicked.connect(_on_pond_clicked)
	pond_frame.add_child(_moth_pond)

	# 6-Badge Collection Grid (3x2 so full Russian species names never truncate)
	var strip := GridContainer.new()
	strip.columns = 3
	strip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	strip.add_theme_constant_override("h_separation", 10)
	strip.add_theme_constant_override("v_separation", 6)
	box.add_child(strip)

	_moth_badge_items.clear()
	for m_sp: Dictionary in DataRegistry.get_moth_species():
		var mid := str(m_sp.get("id", ""))
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.tooltip_text = "%s (+%d очк.) — %s" % [str(m_sp.get("name", mid)), int(m_sp.get("points", 15)), str(m_sp.get("desc", ""))]
		var c_sb := StyleBoxFlat.new()
		c_sb.bg_color = Color(0.95, 0.92, 0.85, 0.95)
		c_sb.border_color = Color("b59068")
		c_sb.set_border_width_all(2)
		c_sb.set_corner_radius_all(7)
		c_sb.content_margin_left = 10
		c_sb.content_margin_right = 10
		c_sb.content_margin_top = 6
		c_sb.content_margin_bottom = 6
		card.add_theme_stylebox_override("panel", c_sb)
		strip.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		card.add_child(row)

		var icon := MothIconControl.new()
		icon.primary = Color(str(m_sp.get("color", "#a2f6ff")))
		icon.accent = Color(str(m_sp.get("accent", "#ffffff")))
		row.add_child(icon)

		var text_col := VBoxContainer.new()
		text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text_col.add_theme_constant_override("separation", 1)
		row.add_child(text_col)

		var name_lbl := PopuhovoTheme.make_label(str(m_sp.get("name", mid)), 12, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		text_col.add_child(name_lbl)

		var st_lbl := PopuhovoTheme.make_label("", 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
		text_col.add_child(st_lbl)

		_moth_badge_items.append({
			"id": mid,
			"card": card,
			"style": c_sb,
			"icon": icon,
			"name_lbl": name_lbl,
			"status_lbl": st_lbl,
			"points": int(m_sp.get("points", 15)),
		})

	_refresh_moth_collection_strip()
	return box


func _start_moth_round() -> void:
	_moth_playing = true
	_moth_finished = false
	_moth_time = MOTH_ROUND_DURATION
	_moth_score = 0
	_moth_caught_count = 0
	_moth_spawn_cd = 0.0
	if _moth_pond != null:
		_moth_pond.is_playing = true
		_moth_pond.is_finished = false
		_moth_pond.score = 0
		_moth_pond.moths.clear()
		_moth_pond.sparkles.clear()
		_moth_pond.ripples.clear()
		_moth_pond.popups.clear()
		for _i in range(5):
			_spawn_moth()
		_moth_pond.queue_redraw()
	_refresh_moth_hud()
	_refresh_moth_collection_strip()


func _spawn_moth() -> void:
	if _moth_pond == null:
		return
	var species_list := DataRegistry.get_moth_species()
	if species_list.is_empty():
		return
	var sp: Dictionary = species_list[randi() % species_list.size()]
	var pw := maxf(_moth_pond.size.x, 780.0)
	var ph := maxf(_moth_pond.size.y, 280.0)
	var pos := Vector2(randf_range(52.0, pw - 52.0), randf_range(44.0, ph - 44.0))
	var ang := randf_range(0.0, TAU)
	var spd := randf_range(42.0, 88.0)
	_moth_pond.moths.append({
		"species": sp,
		"pos": pos,
		"vel": Vector2(cos(ang), sin(ang)) * spd,
		"phase": randf_range(0.0, TAU),
	})


func _on_pond_clicked(click_pos: Vector2) -> void:
	if not _moth_playing or _moth_pond == null:
		return
	var hit_idx := -1
	var best_dist := MOTH_CATCH_RADIUS
	for i in range(_moth_pond.moths.size()):
		var m: Dictionary = _moth_pond.moths[i]
		var d := click_pos.distance_to(m["pos"] as Vector2)
		if d <= best_dist:
			best_dist = d
			hit_idx = i

	if hit_idx >= 0:
		var caught: Dictionary = _moth_pond.moths[hit_idx]
		var sp: Dictionary = caught["species"]
		var mid := str(sp.get("id", ""))
		var mname := str(sp.get("name", mid))
		var pts := int(sp.get("points", 15))
		var col := Color(str(sp.get("color", "#a2f6ff")))
		var mpos: Vector2 = caught["pos"]
		_moth_pond.moths.remove_at(hit_idx)
		_moth_score += pts
		_moth_caught_count += 1
		var is_new := FluffSystem.record_caught_moth(mid)
		var pop := "+%d ★ %s" % [pts, mname] if is_new else "+%d %s" % [pts, mname]
		_moth_pond.add_catch_fx(mpos, col, pop)
		if is_new:
			AudioSystem.play_celebrate_chord()
		else:
			AudioSystem.play_berry_pick()
		_refresh_moth_hud()
		_refresh_moth_collection_strip()
	else:
		_moth_pond.add_miss_ripple(click_pos)
		if AudioSystem.has_method("_push_tone"):
			AudioSystem._push_tone(320.0, 260.0, 0.06, 0.08, "sine")


func _step_moth_pond(delta: float) -> void:
	if _moth_pond == null:
		return
	_moth_pond.clock = _clock
	_moth_pond.step(delta)
	if _moth_playing:
		_moth_time = maxf(0.0, _moth_time - delta)
		_moth_spawn_cd -= delta
		if _moth_pond.moths.size() < 5 and _moth_spawn_cd <= 0.0:
			_spawn_moth()
			_moth_spawn_cd = 0.35
		if _moth_time <= 0.0:
			_finish_moth_round()
		else:
			_refresh_moth_hud()
	_moth_pond.queue_redraw()


func _finish_moth_round() -> void:
	_moth_playing = false
	_moth_finished = true
	_moth_time = 0.0
	if _moth_pond != null:
		_moth_pond.is_playing = false
		_moth_pond.is_finished = true
		_moth_pond.score = _moth_score
		_moth_pond.queue_redraw()
	var is_best := FluffSystem.record_minigame_score("moth_catch", _moth_score)
	if is_best and _moth_score > 0:
		AudioSystem.play_celebrate_chord()
	else:
		AudioSystem.play_berry_pick()
	_refresh_moth_hud()
	_refresh_moth_collection_strip()


func _refresh_moth_hud() -> void:
	var best := int(FluffSystem.minigame_best_scores.get("moth_catch", 0))
	if _moth_pond != null:
		_moth_pond.score = _moth_score
	if _moth_score_lbl != null:
		_moth_score_lbl.text = "Очки: %d (%d шт.)" % [_moth_score, _moth_caught_count]
	if _moth_best_lbl != null:
		_moth_best_lbl.text = "Рекорд: %d" % maxi(best, _moth_score if _moth_finished else 0)
	if _moth_time_lbl != null:
		_moth_time_lbl.text = "%.1fс" % _moth_time


func _refresh_moth_collection_strip() -> void:
	for entry in _moth_badge_items:
		var mid := str(entry["id"])
		var caught := FluffSystem.caught_moths.has(mid)
		var icon: MothIconControl = entry["icon"]
		var st_lbl: Label = entry["status_lbl"]
		var name_lbl: Label = entry["name_lbl"]
		var sb: StyleBoxFlat = entry["style"]
		var pts := int(entry["points"])
		if icon != null:
			icon.caught = caught
			icon.clock = _clock
			icon.queue_redraw()
		if caught:
			sb.bg_color = Color(0.92, 0.98, 0.94, 1.0)
			sb.border_color = Color("4c9a78")
			name_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
			st_lbl.text = "✓ Пойман (+%d)" % pts
			st_lbl.add_theme_color_override("font_color", Color("2c6a38"))
		else:
			sb.bg_color = Color(0.90, 0.87, 0.83, 0.85)
			sb.border_color = Color("9e9488")
			name_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)
			st_lbl.text = "Не пойман"
			st_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)


func _process(delta: float) -> void:
	if not visible:
		return
	_clock += delta
	if _active_mode == "puhraoke":
		_step_puhraoke(delta)
	elif _active_mode == "moth_catch":
		_step_moth_pond(delta)
		for entry in _moth_badge_items:
			var icon: MothIconControl = entry["icon"]
			if icon != null and icon.caught:
				icon.clock = _clock
				icon.queue_redraw()
