class_name MinigamesModal
extends Control

## Cozy Minigames Pavilion modal with 4 playable Popuhovo activities:
## 1) "puhraoke" — Ритм-сцена Театра «Пухраоке» (4 lanes, 18s musical round)
## 2) "school_quiz" — Урок в Школе Попухово (5-question chalkboard quiz)
## 3) "moth_catch" — Ночной сачок у Волшебного пруда (20s pond moth catching + 6-badge collection)
## 4) "water_fishing" — Уютная рыбалка на водные сокровища (Волшебный пруд и Хрустальный берег)

const MODE_ORDER: Array[String] = ["puhraoke", "school_quiz", "moth_catch", "water_fishing"]
const MODE_TITLES: Dictionary = {
	"puhraoke": "🎵 Пухраоке",
	"school_quiz": "📚 Школа",
	"moth_catch": "🦋 Пруд",
	"water_fishing": "Рыбалка",
}

const FISHING_WAIT_MIN := 1.6
const FISHING_WAIT_MAX := 3.4
const FISHING_BITE_WINDOW := 2.2
const FISHING_CAST_DURATION := 0.28

const TEX_FISHING_POND_BG: Texture2D = preload("res://assets/original/ui/fishing_pond_bg.png")
const TEX_FISHING_SHORE_BG: Texture2D = preload("res://assets/original/ui/fishing_shore_bg.png")
const TEX_FISHING_BOBBER: Texture2D = preload("res://assets/original/ui/fishing_bobber.png")
const TEX_FISHING_ROD: Texture2D = preload("res://assets/original/ui/fishing_rod.png")
const TEX_WT_ICONS: Dictionary = {
	"wt_dew_carp": preload("res://assets/original/icons/wt_dew_carp.png"),
	"wt_lily_frog": preload("res://assets/original/icons/wt_lily_frog.png"),
	"wt_moss_bottle": preload("res://assets/original/icons/wt_moss_bottle.png"),
	"wt_moon_lotus": preload("res://assets/original/icons/wt_moon_lotus.png"),
	"wt_crystal_fish": preload("res://assets/original/icons/wt_crystal_fish.png"),
	"wt_pearl_shell": preload("res://assets/original/icons/wt_pearl_shell.png"),
	"wt_star_seahorse": preload("res://assets/original/icons/wt_star_seahorse.png"),
	"wt_aurora_amber": preload("res://assets/original/icons/wt_aurora_amber.png"),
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
const MOTH_CATCH_RADIUS := 42.0
const QUIZ_ROUND_SIZE := 5

const BG_PUHRAOKE_PATH := "res://assets/original/ui/minigame_puhraoke_bg.png"
const BG_SCHOOL_BOARD_PATH := "res://assets/original/ui/minigame_school_board.png"
const BG_POND_PATH := "res://assets/original/ui/minigame_pond_bg.png"
const AUDIENCE_SPRITES: Array[String] = [
	"res://assets/original/ui/portrait_strawberry_popuh.png",
	"res://assets/original/ui/portrait_mint_popuh.png",
	"res://assets/original/ui/portrait_solar_popuh.png",
	"res://assets/original/ui/portrait_blueberry_popuh.png",
	"res://assets/original/ui/portrait_snezhik.png",
	"res://assets/original/ui/portrait_fire_popuh.png",
]


class CrispStageTextLayer extends Control:
	var owner_stage: Control
	var mode: String = "puhraoke"

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		set_anchors_preset(Control.PRESET_FULL_RECT)

	func _draw() -> void:
		if owner_stage == null:
			return
		var s := size
		if s.x <= 8.0 or s.y <= 8.0:
			return
		var w := s.x
		var h := s.y
		var bold_font := PopuhovoTheme.get_bold_font()
		var body_font := PopuhovoTheme.get_body_font()
		if bold_font == null:
			return
		if mode == "puhraoke":
			var st := owner_stage as PuhraokeStageCanvas
			var stage_left := w * 0.17
			var stage_w := w * 0.66
			var hit_y := h * 0.72
			for fb in st.feedbacks:
				var age := float(fb.get("age", 0.0))
				var max_age := maxf(0.01, float(fb.get("max_age", 0.75)))
				var t := clampf(age / max_age, 0.0, 1.0)
				var lane := int(fb.get("lane", 0))
				var fx := stage_left + stage_w * (float(lane) + 0.5) / 4.0
				var fy := hit_y - 34.0 - t * 34.0
				var fcol: Color = fb.get("color", Color.WHITE)
				var draw_col := Color(fcol.r, fcol.g, fcol.b, 1.0 - t)
				var txt := str(fb.get("text", ""))
				draw_string(bold_font, Vector2(fx - 70.0, fy), txt, HORIZONTAL_ALIGNMENT_CENTER, 140.0, 17, draw_col)
			if not st.is_playing:
				var banner_y := h * 0.40
				var box_r := Rect2(w * 0.16, banner_y - 36.0, w * 0.68, 80.0)
				draw_rect(box_r, Color(0.11, 0.05, 0.12, 0.88))
				draw_rect(box_r, Color(0.95, 0.78, 0.34, 0.92), false, 2.5)
				draw_rect(box_r.grow(-4.0), Color(0.72, 0.52, 0.22, 0.48), false, 1.0)
				if st.is_finished:
					var res_title := "Браво! Итоговый счёт: %d" % st.score
					var res_sub := "★ Звезда сцены! Набери 8+ для короны и ауры." if st.score < 8 else "★ Бис! Звёздная аура и награда Короны сияют!"
					draw_string(bold_font, Vector2(w * 0.18, banner_y - 4.0), res_title, HORIZONTAL_ALIGNMENT_CENTER, w * 0.64, 21, Color(1.0, 0.92, 0.58, 1.0))
					if body_font != null:
						draw_string(body_font, Vector2(w * 0.18, banner_y + 24.0), res_sub, HORIZONTAL_ALIGNMENT_CENTER, w * 0.64, 15, Color(0.98, 0.94, 0.86, 0.95))
				else:
					draw_string(bold_font, Vector2(w * 0.18, banner_y - 4.0), "Театральная сцена «Пухраоке»", HORIZONTAL_ALIGNMENT_CENTER, w * 0.64, 20, Color(1.0, 0.92, 0.58, 1.0))
					if body_font != null:
						draw_string(body_font, Vector2(w * 0.18, banner_y + 24.0), "Нажмите «▶ Старт», ловите нотки клавишами 1–4 / A–F или кликом!", HORIZONTAL_ALIGNMENT_CENTER, w * 0.64, 15, Color(0.98, 0.94, 0.86, 0.95))
		elif mode == "pond":
			var pd := owner_stage as MothPondCanvas
			for pp in pd.popups:
				var age := float(pp["age"])
				var max_age := maxf(0.01, float(pp["max_age"]))
				var t := clampf(age / max_age, 0.0, 1.0)
				var pcol: Color = pp["color"]
				var ppos: Vector2 = pp["pos"] + Vector2(0.0, -t * 24.0)
				draw_string(bold_font, ppos + Vector2(-100.0, 0.0), str(pp["text"]), HORIZONTAL_ALIGNMENT_CENTER, 200.0, 16, Color(pcol.r, pcol.g, pcol.b, 1.0 - t))
			if pd.is_finished:
				var by := h * 0.42
				var box_r := Rect2(w * 0.16, by - 36.0, w * 0.68, 78.0)
				draw_rect(box_r, Color(0.04, 0.14, 0.18, 0.90))
				draw_rect(box_r, Color(0.64, 0.94, 0.96, 0.90), false, 2.5)
				draw_rect(box_r.grow(-4.0), Color(0.40, 0.72, 0.78, 0.45), false, 1.0)
				draw_string(bold_font, Vector2(w * 0.18, by - 2.0), "Ловля завершена! Очки: %d" % pd.score, HORIZONTAL_ALIGNMENT_CENTER, w * 0.64, 21, Color(0.96, 0.99, 0.86, 1.0))
				if body_font != null:
					draw_string(body_font, Vector2(w * 0.18, by + 24.0), "Нажмите «↻ Сыграть ещё», чтобы поймать редких мотыльков!", HORIZONTAL_ALIGNMENT_CENTER, w * 0.64, 15, Color(0.76, 0.96, 0.98, 0.95))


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
	var _bg_tex: Texture2D
	var _note_texs: Array[Texture2D] = []
	var _ring_texs: Array[Texture2D] = []
	var _audience_texs: Array[Texture2D] = []
	var _text_layer: CrispStageTextLayer

	func _init() -> void:
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if ResourceLoader.exists(BG_PUHRAOKE_PATH):
			_bg_tex = load(BG_PUHRAOKE_PATH)
		for i in range(4):
			var np := "res://assets/original/ui/puhraoke_note_%d.png" % i
			var rp := "res://assets/original/ui/puhraoke_ring_%d.png" % i
			_note_texs.append(load(np) if ResourceLoader.exists(np) else null)
			_ring_texs.append(load(rp) if ResourceLoader.exists(rp) else null)
		for ap in AUDIENCE_SPRITES:
			if ResourceLoader.exists(ap):
				_audience_texs.append(load(ap))
		_text_layer = CrispStageTextLayer.new()
		_text_layer.owner_stage = self
		_text_layer.mode = "puhraoke"
		add_child(_text_layer)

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

		# 1. Lush 16-bit velvet theater stage backdrop
		if _bg_tex != null:
			draw_texture_rect(_bg_tex, Rect2(Vector2.ZERO, s), false)
		else:
			draw_rect(Rect2(0.0, 0.0, w, h), Color(0.14, 0.06, 0.11, 1.0))

		var stage_left := w * 0.17
		var stage_w := w * 0.66
		var hit_y := h * 0.72
		var floor_y := h * 0.78

		# Warm pulsing overhead spotlight cones + subtle lane guides
		for i in range(4):
			var lane_x0 := stage_left + stage_w * float(i) / 4.0
			var lane_w := stage_w / 4.0
			var cx := lane_x0 + lane_w * 0.5
			var lcol: Color = LANE_COLORS[i]
			var flash := lane_flash[i]

			var beam := PackedVector2Array([
				Vector2(cx - 14.0, h * 0.14),
				Vector2(cx + 14.0, h * 0.14),
				Vector2(cx + 48.0, floor_y),
				Vector2(cx - 48.0, floor_y),
			])
			draw_colored_polygon(beam, Color(lcol.r, lcol.g, lcol.b, 0.055 + 0.13 * flash))
			draw_rect(Rect2(lane_x0 + 6.0, h * 0.15, lane_w - 12.0, hit_y - h * 0.15), Color(1.0, 0.95, 0.88, 0.03 + 0.07 * flash))
			if i > 0:
				draw_line(Vector2(lane_x0, h * 0.18), Vector2(lane_x0, floor_y - 4.0), Color(1.0, 0.88, 0.64, 0.16), 1.0)

		# Golden shimmering hit baseline
		draw_line(Vector2(stage_left + 12.0, hit_y), Vector2(stage_left + stage_w - 12.0, hit_y), Color(1.0, 0.88, 0.54, 0.45), 2.0)

		# 2. Ornate 16-bit carved gold receptor medallions
		for i in range(4):
			var lane_x0 := stage_left + stage_w * float(i) / 4.0
			var lane_w := stage_w / 4.0
			var cx := lane_x0 + lane_w * 0.5
			var lcol: Color = LANE_COLORS[i]
			var flash := lane_flash[i]
			if flash > 0.02:
				draw_circle(Vector2(cx, hit_y), 29.0 + flash * 10.0, Color(lcol.r, lcol.g, lcol.b, 0.42 * flash))
				draw_arc(Vector2(cx, hit_y), 24.0 + flash * 12.0, 0.0, TAU, 24, Color(1.0, 0.96, 0.78, 0.85 * flash), 2.5)
			var r_tex: Texture2D = _ring_texs[i] if i < _ring_texs.size() else null
			var r_sz := 48.0 + flash * 8.0
			if r_tex != null:
				draw_texture_rect(r_tex, Rect2(cx - r_sz * 0.5, hit_y - r_sz * 0.5, r_sz, r_sz), false, Color(1.0 + flash * 0.25, 1.0 + flash * 0.25, 1.0 + flash * 0.25, 1.0))
			else:
				draw_arc(Vector2(cx, hit_y), 20.0, 0.0, TAU, 24, lcol, 3.0)

		# 3. Descending 16-bit glossy musical note gems
		var spawn_y := h * 0.17
		for note in notes:
			if str(note.get("state", "pending")) != "pending":
				continue
			var hit_t := float(note.get("hit_time", 0.0))
			var dt := hit_t - round_time
			if dt > PUHRAOKE_TRAVEL_SEC or dt < -PUHRAOKE_MISS_PAST:
				continue
			var progress := 1.0 - (dt / PUHRAOKE_TRAVEL_SEC)
			var ny := lerpf(spawn_y, hit_y, progress)
			var lane := clampi(int(note.get("lane", 0)), 0, 3)
			var lcol: Color = LANE_COLORS[lane]
			var cx := stage_left + stage_w * (float(lane) + 0.5) / 4.0
			var bob := sin(clock * 8.0 + float(lane) * 1.3) * 2.0
			var pulse_s := 1.0 + 0.06 * sin(clock * 10.0 + float(lane))

			draw_circle(Vector2(cx, ny + bob), 24.0, Color(lcol.r, lcol.g, lcol.b, 0.28))
			var n_tex: Texture2D = _note_texs[lane] if lane < _note_texs.size() else null
			if n_tex != null:
				var n_sz := 40.0 * pulse_s
				draw_texture_rect(n_tex, Rect2(cx - n_sz * 0.5, ny + bob - n_sz * 0.5, n_sz, n_sz), false)
			else:
				draw_circle(Vector2(cx, ny + bob), 14.0, lcol)

		# 4. Real cheering pixel-art Popushki hopping excitedly along the wooden stage apron!
		var aud_count := _audience_texs.size()
		for a_idx in range(aud_count):
			var tex: Texture2D = _audience_texs[a_idx]
			if tex == null:
				continue
			var ax := w * (0.20 + float(a_idx) * 0.12)
			var hop_speed := 6.0 + cheer_energy * 5.2
			var hop := absf(sin(clock * hop_speed + float(a_idx) * 1.15)) * (3.5 + cheer_energy * 9.0)
			var base_y := h - 18.0
			var spr_w := 44.0
			var spr_h := 40.0
			# Soft stage shadow oval
			draw_set_transform(Vector2(ax, base_y), 0.0, Vector2(1.0, 0.34))
			draw_circle(Vector2.ZERO, 16.0 - hop * 0.3, Color(0.10, 0.04, 0.03, 0.42))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			draw_texture_rect(tex, Rect2(floorf(ax - spr_w * 0.5), floorf(base_y - spr_h + 4.0 - hop), spr_w, spr_h), false)

		# 5. Subtle animated sparkle twinkle on overhead theater bulbs
		for b in range(7):
			var bx := w * (0.20 + float(b) * 0.10)
			var by := h * 0.145 + sin(float(b) * 1.1) * 4.0
			var p_a := 0.25 + 0.40 * (0.5 + 0.5 * sin(clock * 4.4 + float(b) * 1.2))
			draw_circle(Vector2(bx, by), 7.0, Color(1.0, 0.88, 0.46, p_a * 0.45))

		if _text_layer != null:
			_text_layer.queue_redraw()


class MothIconControl extends Control:
	var moth_id: String = ""
	var primary: Color = Color("#a2f6ff")
	var accent: Color = Color("#ffffff")
	var caught: bool = false
	var clock: float = 0.0
	var _tex: Texture2D

	func _init() -> void:
		custom_minimum_size = Vector2(40, 32)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func set_moth_species(id: String) -> void:
		moth_id = id
		var p := "res://assets/original/ui/moth_%s.png" % id
		_tex = load(p) if ResourceLoader.exists(p) else null
		queue_redraw()

	func _draw() -> void:
		var cx := size.x * 0.5
		var cy := size.y * 0.5
		if caught:
			draw_circle(Vector2(cx, cy), 14.0, Color(primary.r, primary.g, primary.b, 0.24))
		if _tex != null:
			var flap := 1.0 if not caught else (0.86 + 0.14 * sin(clock * 7.5))
			var tw := 36.0 * flap
			var th := 30.0
			var tint := Color.WHITE if caught else Color(0.22, 0.28, 0.32, 0.52)
			draw_texture_rect(_tex, Rect2(cx - tw * 0.5, cy - th * 0.5, tw, th), false, tint)
			return
		# Fallback if texture missing
		draw_circle(Vector2(cx, cy), 8.0, primary if caught else Color(0.32, 0.36, 0.38, 0.55))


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
	var _bg_tex: Texture2D
	var _moth_texs: Dictionary = {}
	var _text_layer: CrispStageTextLayer

	func _init() -> void:
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if ResourceLoader.exists(BG_POND_PATH):
			_bg_tex = load(BG_POND_PATH)
		for mid in ["luna_moth", "crystal_moth", "amber_firefly", "mint_flutter", "marsh_wisp_moth", "aurora_moth"]:
			var p := "res://assets/original/ui/moth_%s.png" % mid
			if ResourceLoader.exists(p):
				_moth_texs[mid] = load(p)
		_text_layer = CrispStageTextLayer.new()
		_text_layer.owner_stage = self
		_text_layer.mode = "pond"
		add_child(_text_layer)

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

		# 1. Lush 16-bit moonlit Magic Pond backdrop
		if _bg_tex != null:
			draw_texture_rect(_bg_tex, Rect2(Vector2.ZERO, s), false)
		else:
			draw_rect(Rect2(0.0, 0.0, w, h), Color(0.04, 0.16, 0.21, 1.0))

		# 2. Live animated moon-shimmer ripples & floating turquoise firefly motes
		var moon_x := w * 0.625
		var moon_y := h * 0.34
		for s_i in range(5):
			var sy := moon_y + 18.0 + float(s_i) * 11.0
			var sw := 30.0 - float(s_i) * 3.8 + sin(clock * 2.4 + float(s_i) * 1.1) * 5.0
			var sx := moon_x - sw * 0.5 + sin(clock * 1.8 + float(s_i) * 1.3) * 4.0
			draw_rect(Rect2(floorf(sx), floorf(sy), maxf(8.0, sw), 2.0), Color(0.94, 0.98, 0.86, 0.22 - float(s_i) * 0.03))

		for f_i in range(14):
			var fx := fmod(float(f_i * 73) + sin(clock * 0.7 + float(f_i)) * 22.0 + w, w)
			var fy := fmod(float(f_i * 47) + cos(clock * 0.9 + float(f_i) * 1.4) * 14.0 + h, h)
			var fa := 0.20 + 0.45 * (0.5 + 0.5 * sin(clock * 3.2 + float(f_i) * 1.9))
			draw_rect(Rect2(floorf(fx), floorf(fy), 2.0, 2.0), Color(0.54, 0.98, 0.90, fa))

		# 3. Click water ripples (double concentric rings)
		for rp in ripples:
			var age := float(rp["age"])
			var max_age := maxf(0.01, float(rp["max_age"]))
			var t := clampf(age / max_age, 0.0, 1.0)
			var rcol := Color(0.68, 0.98, 1.0, 0.80 * (1.0 - t)) if bool(rp.get("hit", false)) else Color(0.58, 0.86, 0.92, 0.50 * (1.0 - t))
			draw_arc(rp["pos"], 8.0 + t * 30.0, 0.0, TAU, 24, rcol, 2.0)
			if t > 0.16:
				draw_arc(rp["pos"], 4.0 + (t - 0.16) * 20.0, 0.0, TAU, 20, Color(rcol.r, rcol.g, rcol.b, rcol.a * 0.6), 1.2)

		# 4. Glowing fluttering 16-bit pixel-art moths!
		for m in moths:
			var sp: Dictionary = m["species"]
			var mid := str(sp.get("id", ""))
			var pos: Vector2 = m["pos"]
			var vel: Vector2 = m["vel"]
			var ph := float(m["phase"])
			var col := Color(str(sp.get("color", "#a2f6ff")))
			var flap := 0.68 + 0.32 * absf(sin(clock * 11.5 + ph))
			var glow_r := 25.0 + sin(clock * 4.5 + ph) * 3.5

			# Soft bioluminescent aura halo & shimmer
			draw_circle(pos, glow_r, Color(col.r, col.g, col.b, 0.18))
			draw_circle(pos, glow_r * 0.58, Color(col.r, col.g, col.b, 0.32))

			var m_tex: Texture2D = _moth_texs.get(mid, null)
			if m_tex != null:
				var tilt := clampf(vel.x * 0.0022, -0.22, 0.22)
				draw_set_transform(pos, tilt, Vector2(flap, 1.0))
				draw_texture_rect(m_tex, Rect2(-26.0, -21.0, 52.0, 42.0), false)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			else:
				draw_circle(pos, 10.0, col)

		# 6. Sparkle bursts
		for sp in sparkles:
			var age := float(sp["age"])
			var max_age := maxf(0.01, float(sp["max_age"]))
			var t := clampf(age / max_age, 0.0, 1.0)
			var scol: Color = sp["color"]
			var p: Vector2 = sp["pos"]
			draw_rect(Rect2(floorf(p.x - 2.0), floorf(p.y - 2.0), 4.0, 4.0), Color(scol.r, scol.g, scol.b, 1.0 - t))

		if _text_layer != null:
			_text_layer.queue_redraw()


class FishingTextOverlay extends Control:
	var owner_canvas: Control

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		set_anchors_preset(Control.PRESET_FULL_RECT)

	func _draw_pill(rect: Rect2, bg_col: Color, border_col: Color, text: String, font: Font, font_size: int, text_col: Color) -> void:
		draw_rect(rect, bg_col)
		draw_rect(rect, border_col, false, 2.0)
		draw_rect(rect.grow(-3.0), Color(border_col.r, border_col.g, border_col.b, border_col.a * 0.42), false, 1.0)
		var baseline_y: float = rect.position.y + rect.size.y * 0.5 + float(font_size) * 0.34
		draw_string(font, Vector2(rect.position.x + 10.0, baseline_y), text, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x - 20.0, font_size, text_col)

	func _draw() -> void:
		if owner_canvas == null:
			return
		var fc := owner_canvas as FishingCanvas
		if fc == null:
			return
		var s: Vector2 = size
		if s.x <= 8.0 or s.y <= 8.0:
			return
		var bold_font: Font = PopuhovoTheme.get_bold_font()
		var body_font: Font = PopuhovoTheme.get_body_font()
		if bold_font == null:
			return
		var w: float = s.x
		var h: float = s.y

		# Friendly toast / notice pill (e.g. early pull)
		if fc.notice_timer > 0.0 and not fc.notice_text.is_empty():
			var na: float = clampf(fc.notice_timer / 0.45, 0.0, 1.0)
			var nw: float = minf(w * 0.64, 460.0)
			var nr := Rect2((w - nw) * 0.5, 16.0, nw, 38.0)
			_draw_pill(
				nr,
				Color(0.20, 0.11, 0.08, 0.88 * na),
				Color(0.98, 0.78, 0.46, 0.92 * na),
				fc.notice_text,
				bold_font,
				15,
				Color(1.0, 0.94, 0.82, na)
			)

		match fc.state:
			"idle":
				var pw: float = minf(w * 0.68, 490.0)
				var pr := Rect2((w - pw) * 0.5, h * 0.68, pw, 42.0)
				var pulse: float = 0.5 + 0.5 * sin(fc.clock * 3.2)
				_draw_pill(
					pr,
					Color(0.06, 0.14, 0.18, 0.84),
					Color(0.96, 0.84, 0.46, 0.72 + 0.24 * pulse),
					"Нажми «Забросить» или кликни по воде!",
					bold_font,
					16,
					Color(0.99, 0.96, 0.86, 1.0)
				)
			"waiting":
				var ww: float = minf(w * 0.60, 420.0)
				var wr := Rect2((w - ww) * 0.5, 14.0, ww, 34.0)
				var dots_idx: int = int(floor(fc.clock * 2.4)) % 4
				var dots: String = "...".substr(0, dots_idx)
				var fnt: Font = body_font if body_font != null else bold_font
				_draw_pill(
					wr,
					Color(0.05, 0.13, 0.17, 0.74),
					Color(0.62, 0.88, 0.94, 0.78),
					"Поплавок на воде — ждём поклёвку%s" % dots,
					fnt,
					15,
					Color(0.88, 0.98, 1.0, 0.96)
				)
			"bite":
				var pulse_b: float = 0.5 + 0.5 * sin(fc.clock * 14.0)
				var bw: float = minf(w * 0.68, 460.0)
				var by: float = clampf(fc.bobber_pos.y - 82.0, 14.0, h * 0.36)
				var br := Rect2((w - bw) * 0.5, by, bw, 46.0)
				_draw_pill(
					br,
					Color(0.24, 0.12, 0.03, 0.92),
					Color(1.0, 0.88, 0.32, 0.85 + 0.15 * pulse_b),
					"★ КЛЮЁТ! Подсекай! [Space / Клик] ★",
					bold_font,
					18,
					Color(1.0, 0.95, 0.62, 1.0)
				)


class FishingCanvas extends Control:
	signal water_clicked(click_pos: Vector2)

	var clock: float = 0.0
	var spot_id: String = "pond"
	var state: String = "idle"  # "idle" | "waiting" | "bite" | "caught"
	var cast_t: float = 1.0
	var bobber_pos: Vector2 = Vector2(380.0, 160.0)
	var bobber_target: Vector2 = Vector2(380.0, 160.0)
	var wait_elapsed: float = 0.0
	var wait_duration: float = 2.4
	var bite_remaining: float = 0.0
	var bite_duration: float = FISHING_BITE_WINDOW
	var notice_text: String = ""
	var notice_timer: float = 0.0
	var fish_approach_dir: float = 1.0
	var ripples: Array[Dictionary] = []  # {pos, age, max_age, color, max_r}
	var splashes: Array[Dictionary] = []  # {pos, vel, age, max_age, color, sz}
	var _ripple_cd: float = 0.0
	var _text_layer: FishingTextOverlay

	func _init() -> void:
		clip_contents = true
		custom_minimum_size = Vector2(760.0, 286.0)
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_text_layer = FishingTextOverlay.new()
		_text_layer.owner_canvas = self
		add_child(_text_layer)

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				accept_event()
				water_clicked.emit(mb.position)

	func get_rod_anchor() -> Vector2:
		var w: float = maxf(size.x, 760.0)
		var h: float = maxf(size.y, 286.0)
		return Vector2(w * 0.16, h * 0.92)

	func get_rod_tip() -> Vector2:
		var anchor: Vector2 = get_rod_anchor()
		var tug_y: float = 0.0
		if state == "bite":
			tug_y = 6.0 + sin(clock * 26.0) * 3.5
		elif state == "waiting" and cast_t < 1.0:
			tug_y = -10.0 * sin(cast_t * PI)
		return anchor + Vector2(46.0, -52.0 + tug_y)

	func reset_idle() -> void:
		state = "idle"
		cast_t = 1.0
		wait_elapsed = 0.0
		bite_remaining = 0.0
		queue_redraw()

	func show_notice(msg: String, dur: float = 2.4) -> void:
		notice_text = msg
		notice_timer = dur
		queue_redraw()

	func start_cast(target_pos: Vector2, wait_dur: float) -> void:
		var w: float = maxf(size.x, 760.0)
		var h: float = maxf(size.y, 286.0)
		var clamped := Vector2(
			clampf(target_pos.x, w * 0.28, w * 0.76),
			clampf(target_pos.y, h * 0.38, h * 0.70)
		)
		state = "waiting"
		bobber_target = clamped
		bobber_pos = get_rod_tip()
		cast_t = 0.0
		wait_elapsed = 0.0
		wait_duration = wait_dur
		bite_remaining = 0.0
		notice_timer = 0.0
		notice_text = ""
		fish_approach_dir = -1.0 if clamped.x > w * 0.52 else 1.0
		_ripple_cd = 0.45
		queue_redraw()

	func trigger_bite() -> void:
		state = "bite"
		bite_remaining = bite_duration
		_add_ripple(bobber_target, Color(1.0, 0.92, 0.48, 0.95), 42.0, 0.72)
		_add_ripple(bobber_target, Color(0.74, 0.98, 1.0, 0.85), 28.0, 0.55)
		_spawn_splash_burst(bobber_target, 14, Color(0.84, 0.98, 1.0, 1.0), Color(1.0, 0.92, 0.52, 1.0))
		queue_redraw()

	func trigger_spook_ripple() -> void:
		_add_ripple(bobber_pos, Color(0.70, 0.92, 0.98, 0.65), 34.0, 0.65)
		_spawn_splash_burst(bobber_pos, 6, Color(0.72, 0.94, 1.0, 0.9), Color(0.96, 0.98, 1.0, 0.9))

	func trigger_catch_celebration(accent_col: Color) -> void:
		state = "caught"
		var burst_center: Vector2 = bobber_target if bobber_target.length_squared() > 1.0 else Vector2(maxf(size.x, 760.0) * 0.5, maxf(size.y, 286.0) * 0.52)
		_add_ripple(burst_center, accent_col, 56.0, 0.90)
		_add_ripple(burst_center, Color(1.0, 0.96, 0.72, 0.92), 38.0, 0.70)
		_spawn_splash_burst(burst_center, 22, accent_col, Color(1.0, 0.95, 0.62, 1.0))
		queue_redraw()

	func _add_ripple(pos: Vector2, col: Color, max_r: float = 30.0, max_age: float = 0.85) -> void:
		ripples.append({
			"pos": pos,
			"age": 0.0,
			"max_age": max_age,
			"color": col,
			"max_r": max_r,
		})

	func _spawn_splash_burst(pos: Vector2, count: int, col_a: Color, col_b: Color) -> void:
		for i in range(count):
			var ang: float = -PI * 0.88 + (PI * 0.76) * (float(i) / float(maxi(1, count - 1))) + randf_range(-0.18, 0.18)
			var spd: float = randf_range(46.0, 128.0)
			splashes.append({
				"pos": pos,
				"vel": Vector2(cos(ang) * spd, sin(ang) * spd - 26.0),
				"age": 0.0,
				"max_age": randf_range(0.45, 0.82),
				"color": col_a if (i % 2 == 0) else col_b,
				"sz": 3.0 if (i % 3 != 0) else 4.0,
			})

	func step(delta: float) -> void:
		if notice_timer > 0.0:
			notice_timer = maxf(0.0, notice_timer - delta)
			if notice_timer <= 0.0:
				notice_text = ""

		if state == "waiting":
			if cast_t < 1.0:
				cast_t = minf(1.0, cast_t + delta / FISHING_CAST_DURATION)
				var rod_tip: Vector2 = get_rod_tip()
				var lin: Vector2 = rod_tip.lerp(bobber_target, cast_t)
				lin.y -= sin(cast_t * PI) * 44.0
				bobber_pos = lin
				if cast_t >= 1.0:
					bobber_pos = bobber_target
					_add_ripple(bobber_target, Color(0.76, 0.98, 1.0, 0.86), 30.0, 0.78)
					_spawn_splash_burst(bobber_target, 6, Color(0.84, 0.98, 1.0, 0.92), Color(1.0, 1.0, 1.0, 0.88))
			else:
				bobber_pos = bobber_target + Vector2(sin(clock * 1.9) * 1.5, sin(clock * 4.4) * 2.8)
				_ripple_cd -= delta
				if _ripple_cd <= 0.0:
					_ripple_cd = 0.88
					_add_ripple(bobber_target + Vector2(0.0, 4.0), Color(0.76, 0.96, 1.0, 0.56), 28.0, 0.95)
		elif state == "bite":
			bobber_pos = bobber_target + Vector2(sin(clock * 32.0) * 2.2, 7.0 + sin(clock * 24.0) * 3.2)
			_ripple_cd -= delta
			if _ripple_cd <= 0.0:
				_ripple_cd = 0.26
				_add_ripple(bobber_target + Vector2(0.0, 4.0), Color(1.0, 0.90, 0.44, 0.86), 36.0, 0.55)
				_spawn_splash_burst(bobber_target, 4, Color(0.86, 0.98, 1.0, 0.95), Color(1.0, 0.92, 0.50, 0.95))

		for idx in range(ripples.size() - 1, -1, -1):
			var rp: Dictionary = ripples[idx]
			rp["age"] = float(rp.get("age", 0.0)) + delta
			if float(rp["age"]) >= float(rp.get("max_age", 0.8)):
				ripples.remove_at(idx)

		for idx in range(splashes.size() - 1, -1, -1):
			var sp: Dictionary = splashes[idx]
			sp["age"] = float(sp.get("age", 0.0)) + delta
			var vel: Vector2 = (sp.get("vel", Vector2.ZERO) as Vector2) + Vector2(0.0, 210.0 * delta)
			sp["vel"] = vel
			sp["pos"] = (sp.get("pos", Vector2.ZERO) as Vector2) + vel * delta
			if float(sp["age"]) >= float(sp.get("max_age", 0.6)):
				splashes.remove_at(idx)

		queue_redraw()

	func _draw_parabolic_line(p0: Vector2, p1: Vector2, sag: float, col: Color, width: float) -> void:
		var ctrl: Vector2 = (p0 + p1) * 0.5 + Vector2(0.0, sag)
		var pts := PackedVector2Array()
		var steps: int = 18
		for i in range(steps + 1):
			var t: float = float(i) / float(steps)
			var omt: float = 1.0 - t
			var pt: Vector2 = p0 * (omt * omt) + ctrl * (2.0 * omt * t) + p1 * (t * t)
			pts.append(pt)
		draw_polyline(pts, col, width, true)

	func _draw_water_ripple_ellipse(center: Vector2, rx: float, col: Color, width: float) -> void:
		var ry: float = rx * 0.36
		var pts := PackedVector2Array()
		var segs: int = 24
		for i in range(segs + 1):
			var a: float = TAU * float(i) / float(segs)
			pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
		draw_polyline(pts, col, width, true)

	func _draw() -> void:
		var s: Vector2 = size
		if s.x <= 8.0 or s.y <= 8.0:
			return
		var w: float = s.x
		var h: float = s.y

		# 1. Crisp 16-bit fishing backdrop
		var bg_tex: Texture2D = TEX_FISHING_SHORE_BG if spot_id == "shore" else TEX_FISHING_POND_BG
		draw_texture_rect(bg_tex, Rect2(Vector2.ZERO, s), false)

		# 2. Gentle shimmering water glints & cozy ambient motes
		var glint_col: Color = Color(0.82, 0.97, 1.0, 1.0) if spot_id == "shore" else Color(0.90, 0.99, 0.88, 1.0)
		for gi in range(9):
			var gx: float = w * (0.24 + float((gi * 37) % 52) * 0.01) + sin(clock * 1.3 + float(gi) * 1.4) * 6.0
			var gy: float = h * (0.36 + float((gi * 23) % 38) * 0.01)
			var gw: float = 14.0 + 10.0 * (0.5 + 0.5 * sin(clock * 2.1 + float(gi) * 1.7))
			var ga: float = 0.14 + 0.18 * (0.5 + 0.5 * sin(clock * 2.8 + float(gi) * 2.1))
			draw_rect(Rect2(floorf(gx - gw * 0.5), floorf(gy), floorf(gw), 2.0), Color(glint_col.r, glint_col.g, glint_col.b, ga))

		# Floating ambient pollen / crystal sparkles
		for mi in range(10):
			var mx: float = fmod(float(mi * 89 + 42) + sin(clock * 0.8 + float(mi)) * 18.0 + w, w)
			var my: float = h * (0.14 + float((mi * 31) % 62) * 0.01) + cos(clock * 1.1 + float(mi) * 1.3) * 6.0
			var ma: float = 0.20 + 0.45 * (0.5 + 0.5 * sin(clock * 3.4 + float(mi) * 1.9))
			var mcol: Color = Color(0.74, 0.96, 1.0, ma) if (spot_id == "shore" and mi % 2 == 0) else (Color(1.0, 0.78, 0.94, ma) if spot_id == "shore" else Color(0.96, 0.98, 0.72, ma))
			draw_rect(Rect2(floorf(mx), floorf(my), 2.0, 2.0), mcol)

		# 3. Approaching shadowy fish / water glint silhouette during late waiting phase
		if state == "waiting" and cast_t >= 1.0:
			var time_left: float = wait_duration - wait_elapsed
			if time_left <= 1.15:
				var appr: float = clampf(1.0 - (time_left / 1.15), 0.0, 1.0)
				var ease_a: float = 1.0 - pow(1.0 - appr, 2.0)
				var start_off := Vector2(fish_approach_dir * 66.0, 16.0)
				var fpos: Vector2 = bobber_target + start_off.lerp(Vector2(fish_approach_dir * 8.0, 5.0), ease_a)
				fpos.y += sin(clock * 9.0) * 2.0
				var swim_dir: float = -fish_approach_dir
				var shadow_col := Color(0.03, 0.16, 0.22, 0.48 * appr)
				# Soft fish body oval + gentle tail fin
				draw_set_transform(fpos, 0.0, Vector2(1.0, 0.52))
				draw_circle(Vector2.ZERO, 12.0, shadow_col)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				var wag: float = sin(clock * 15.0) * 3.0
				var tail := PackedVector2Array([
					fpos + Vector2(-swim_dir * 9.0, 0.0),
					fpos + Vector2(-swim_dir * 18.0, -5.0 + wag),
					fpos + Vector2(-swim_dir * 18.0, 5.0 + wag),
				])
				draw_colored_polygon(tail, shadow_col)
				draw_circle(fpos + Vector2(swim_dir * 4.0, -1.0), 3.0, Color(0.84, 0.99, 1.0, 0.35 * appr))

		# 4. Concentric water ripples
		for rp: Dictionary in ripples:
			var age: float = float(rp.get("age", 0.0))
			var max_age: float = maxf(0.01, float(rp.get("max_age", 0.8)))
			var t: float = clampf(age / max_age, 0.0, 1.0)
			var rcol: Color = rp.get("color", Color.WHITE) as Color
			var r_rad: float = 6.0 + t * float(rp.get("max_r", 30.0))
			var draw_c := Color(rcol.r, rcol.g, rcol.b, rcol.a * (1.0 - t))
			_draw_water_ripple_ellipse(rp.get("pos", Vector2.ZERO) as Vector2, r_rad, draw_c, 2.0)
			if t > 0.22:
				_draw_water_ripple_ellipse(rp.get("pos", Vector2.ZERO) as Vector2, 4.0 + (t - 0.22) * float(rp.get("max_r", 30.0)) * 0.72, Color(draw_c.r, draw_c.g, draw_c.b, draw_c.a * 0.55), 1.2)

		# 5. Parabolic fishing line & floating bobber (waiting + bite)
		var rod_anchor: Vector2 = get_rod_anchor()
		var rod_tip: Vector2 = get_rod_tip()
		if state == "waiting" or state == "bite":
			var sag: float = 34.0 if state == "waiting" else 6.0
			var line_col: Color = Color(0.95, 0.98, 1.0, 0.78) if state == "waiting" else Color(1.0, 0.94, 0.62, 0.95)
			_draw_parabolic_line(rod_tip, bobber_pos + Vector2(4.0, -8.0), sag, line_col, 1.6 if state == "waiting" else 2.2)

			if state == "bite":
				# Golden pulsing catch halo + remaining cozy window ring
				var bpulse: float = 0.5 + 0.5 * sin(clock * 16.0)
				draw_circle(bobber_pos, 32.0 + bpulse * 7.0, Color(1.0, 0.88, 0.34, 0.24 + 0.14 * bpulse))
				draw_circle(bobber_pos, 20.0 + bpulse * 3.0, Color(1.0, 0.95, 0.60, 0.36))
				var frac: float = clampf(bite_remaining / maxf(0.01, bite_duration), 0.0, 1.0)
				draw_arc(bobber_pos, 28.0, -PI * 0.5, -PI * 0.5 + TAU * frac, 32, Color(1.0, 0.92, 0.38, 0.95), 3.2)

			# Soft water shadow beneath bobber
			_draw_water_ripple_ellipse(bobber_pos + Vector2(0.0, 11.0), 11.0, Color(0.04, 0.16, 0.22, 0.35), 2.5)
			var b_sz: float = 32.0 if state == "waiting" else 34.0
			var b_rot: float = sin(clock * 3.6) * 0.10 if state == "waiting" else sin(clock * 28.0) * 0.24
			draw_set_transform(bobber_pos, b_rot, Vector2.ONE)
			draw_texture_rect(TEX_FISHING_BOBBER, Rect2(-b_sz * 0.5, -b_sz * 0.5, b_sz, b_sz), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# 6. Cozy pixel-art fishing rod resting at bottom-left railing / pier
		var rod_rot: float = -0.05 + sin(clock * 1.8) * 0.02
		if state == "bite":
			rod_rot = 0.08 + sin(clock * 24.0) * 0.07
		elif state == "waiting" and cast_t < 1.0:
			rod_rot = -0.22 * sin(cast_t * PI)
		draw_set_transform(rod_anchor, rod_rot, Vector2.ONE)
		draw_texture_rect(TEX_FISHING_ROD, Rect2(-10.0, -56.0, 62.0, 62.0), false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# 7. Splash droplets & celebratory sparkles
		for sp: Dictionary in splashes:
			var age: float = float(sp.get("age", 0.0))
			var max_age: float = maxf(0.01, float(sp.get("max_age", 0.6)))
			var t: float = clampf(age / max_age, 0.0, 1.0)
			var scol: Color = sp.get("color", Color.WHITE) as Color
			var p: Vector2 = sp.get("pos", Vector2.ZERO) as Vector2
			var sz: float = float(sp.get("sz", 3.0))
			draw_rect(Rect2(floorf(p.x - sz * 0.5), floorf(p.y - sz * 0.5), sz, sz), Color(scol.r, scol.g, scol.b, 1.0 - t))

		# 8. Crisp dark-oak inner border frame
		draw_rect(Rect2(1.5, 1.5, w - 3.0, h - 3.0), Color(0.22, 0.13, 0.06, 0.82), false, 3.0)

		if _text_layer != null:
			_text_layer.queue_redraw()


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
var _quiz_teacher_portrait: AnimatedPopushokPortrait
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

# Mode D: Water Treasure Fishing
var _fish_canvas: FishingCanvas
var _fish_spot: String = "pond"  # "pond" | "shore"
var _fish_state: String = "idle"  # "idle" | "waiting" | "bite" | "caught"
var _fish_wait_elapsed: float = 0.0
var _fish_wait_duration: float = 2.2
var _fish_bite_remaining: float = 0.0
var _fish_pond_btn: Button
var _fish_shore_btn: Button
var _fish_count_lbl: Label
var _fish_action_btn: Button
var _fish_strip: GridContainer
var _fish_catch_card: PanelContainer
var _fish_catch_card_sb: StyleBoxFlat
var _fish_card_icon: TextureRect
var _fish_card_name: Label
var _fish_card_rarity_panel: PanelContainer
var _fish_card_rarity_sb: StyleBoxFlat
var _fish_card_rarity_lbl: Label
var _fish_card_new_panel: PanelContainer
var _fish_card_new_lbl: Label
var _fish_card_lore: Label
var _fish_card_bonus: Label


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	EventBus.minigame_requested.connect(_open_game)
	EventBus.water_treasure_caught.connect(func(_tid: String) -> void:
		if visible and _active_mode == "water_fishing":
			_refresh_fishing_hud()
			_refresh_fishing_strip()
	)


func open_mode(game_id: String) -> void:
	_open_game(game_id)


func open_game(game_id: String) -> void:
	_open_game(game_id)


func _open_game(game_id: String) -> void:
	var target: String = game_id
	if game_id == "water_fishing" or game_id == "water_fishing_pond":
		target = "water_fishing"
		_fish_spot = "pond"
	elif game_id == "water_fishing_shore":
		target = "water_fishing"
		_fish_spot = "shore"
	elif not MODE_ORDER.has(game_id):
		target = "puhraoke"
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
	_reset_fishing_idle()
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
	elif _active_mode == "water_fishing" and event is InputEventKey:
		var fkev := event as InputEventKey
		if fkev.pressed and not fkev.echo:
			var is_cast_key: bool = (
				fkev.keycode == KEY_SPACE
				or fkev.physical_keycode == KEY_SPACE
				or fkev.keycode == KEY_ENTER
				or fkev.keycode == KEY_KP_ENTER
			)
			if is_cast_key:
				get_viewport().set_input_as_handled()
				_on_fishing_primary_action()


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

	# Header Row: Title + 4 Mode Switch Buttons + Close
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 7)
	root_vbox.add_child(hdr)

	_header_title_lbl = PopuhovoTheme.make_label("Игры Попухово", 22, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_header_title_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(_header_title_lbl)

	var hdr_sp := Control.new()
	hdr_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(hdr_sp)

	for mid in MODE_ORDER:
		var m_icon: Texture2D = TEX_FISHING_ROD if mid == "water_fishing" else null
		var mbtn := _make_compact_btn(str(MODE_TITLES[mid]), m_icon, 14, Vector2(106, 40), 14)
		mbtn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mbtn.pressed.connect(func() -> void: _switch_mode(mid))
		hdr.add_child(mbtn)
		_mode_btns[mid] = mbtn

	var close_btn := _make_compact_btn("✕ [Esc]", null, 14, Vector2(96, 40), 14)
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

	var fish_box := _build_fishing_panel()
	body_stack.add_child(fish_box)
	_mode_containers["water_fishing"] = fish_box


func _make_compact_btn(text: String, icon_tex: Texture2D = null, font_size: int = 14, min_size: Vector2 = Vector2(106, 40), pad_x: int = 14) -> Button:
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
	btn.add_theme_color_override("font_disabled_color", Color(0.32, 0.22, 0.14, 0.85))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.86, 0.45))
	btn.add_theme_constant_override("outline_size", 1)
	btn.add_theme_constant_override("h_separation", 6)
	btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_button_style("ui_btn_compact_normal.png", pad_x, 9, true))
	btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_button_style("ui_btn_compact_hover.png", pad_x, 9, true))
	var p_st := PopuhovoTheme.make_button_style("ui_btn_compact_pressed.png", pad_x, 9, true)
	p_st.content_margin_top += 1
	p_st.content_margin_bottom = maxf(8.0, p_st.content_margin_bottom - 1.0)
	btn.add_theme_stylebox_override("pressed", p_st)
	btn.add_theme_stylebox_override("disabled", PopuhovoTheme.make_button_style("ui_btn_compact_disabled.png", pad_x, 9, true))
	if icon_tex != null:
		btn.icon = icon_tex
		btn.expand_icon = false
		btn.add_theme_constant_override("icon_max_width", 20)
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())
	return btn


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
		_reset_fishing_idle()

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
		"water_fishing":
			_header_title_lbl.text = "Уютная рыбалка"
			_set_fishing_spot(_fish_spot)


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
	stage_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stage_frame.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(8, 8))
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

	# 16-bit Pixel-Art Woodland School Chalkboard with animated Mint Popushok teacher
	var board := Control.new()
	board.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board.custom_minimum_size = Vector2(0, 212)
	board.clip_contents = true
	box.add_child(board)

	if ResourceLoader.exists(BG_SCHOOL_BOARD_PATH):
		var board_bg := TextureRect.new()
		board_bg.texture = load(BG_SCHOOL_BOARD_PATH)
		board_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		board_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		board_bg.stretch_mode = TextureRect.STRETCH_SCALE
		board_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		board_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		board.add_child(board_bg)

	var board_margin := MarginContainer.new()
	board_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	board_margin.add_theme_constant_override("margin_left", 52)
	board_margin.add_theme_constant_override("margin_right", 48)
	board_margin.add_theme_constant_override("margin_top", 38)
	board_margin.add_theme_constant_override("margin_bottom", 50)
	board.add_child(board_margin)

	var board_hbox := HBoxContainer.new()
	board_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board_hbox.add_theme_constant_override("separation", 14)
	board_margin.add_child(board_hbox)

	var teacher_wrap := VBoxContainer.new()
	teacher_wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	teacher_wrap.custom_minimum_size = Vector2(118, 0)
	teacher_wrap.add_theme_constant_override("separation", 2)
	board_hbox.add_child(teacher_wrap)

	var t_center := CenterContainer.new()
	teacher_wrap.add_child(t_center)
	_quiz_teacher_portrait = PopuhovoTheme.make_popushok_portrait("mint_popuh", "", 2, true)
	t_center.add_child(_quiz_teacher_portrait)

	var t_cap := PopuhovoTheme.make_label("Учитель Мятный", 12, Color(0.84, 0.96, 0.84, 0.92), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	teacher_wrap.add_child(t_cap)

	var board_vbox := VBoxContainer.new()
	board_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	board_vbox.add_theme_constant_override("separation", 8)
	board_hbox.add_child(board_vbox)

	var chalk_tag := PopuhovoTheme.make_label("✦ Школьная доска Попухово ✦", 13, Color(0.84, 0.95, 0.80, 0.88), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	board_vbox.add_child(chalk_tag)

	_quiz_question_lbl = PopuhovoTheme.make_label("", 20, Color(0.98, 0.97, 0.90, 1.0), HORIZONTAL_ALIGNMENT_CENTER, true)
	_quiz_question_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_quiz_question_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	board_vbox.add_child(_quiz_question_lbl)

	_quiz_grade_lbl = PopuhovoTheme.make_label("", 22, Color(1.0, 0.90, 0.45, 1.0), HORIZONTAL_ALIGNMENT_CENTER, true)
	_quiz_grade_lbl.visible = false
	board_vbox.add_child(_quiz_grade_lbl)

	_quiz_explain_lbl = PopuhovoTheme.make_label("", 15, Color(0.86, 0.96, 0.86, 0.96), HORIZONTAL_ALIGNMENT_CENTER)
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
		if _quiz_teacher_portrait != null:
			_quiz_teacher_portrait.trigger_react(0.80)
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
	pond_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pond_frame.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(8, 8))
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
		icon.set_moth_species(mid)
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


# ==============================================================================
# MODE D: COZY WATER TREASURE FISHING (POND & CRYSTAL SHORE)
# ==============================================================================

func _get_rarity_palette(rarity: String) -> Dictionary:
	match rarity:
		"редкий":
			return {
				"bg": Color("#e8e6fb"),
				"border": Color("#5d5cc2"),
				"text": Color("#3d3b94"),
				"card_border": Color("#6d6ad4"),
				"accent": Color("#8b8cff"),
			}
		"легендарный":
			return {
				"bg": Color("#fff2c9"),
				"border": Color("#d4921c"),
				"text": Color("#8a5406"),
				"card_border": Color("#e0a024"),
				"accent": Color("#ffd859"),
			}
		_:
			return {
				"bg": Color("#dff6ee"),
				"border": Color("#2e8b6f"),
				"text": Color("#1c634d"),
				"card_border": Color("#3f9c7e"),
				"accent": Color("#6ce8c2"),
			}


func _build_fishing_panel() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.add_theme_constant_override("separation", 8)

	# Top sub-controls: Spot toggles + live counter + cast/hook action button
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 8)
	box.add_child(top_bar)

	_fish_pond_btn = _make_compact_btn("Волшебный пруд", null, 14, Vector2(166, 38), 14)
	_fish_pond_btn.pressed.connect(func() -> void: _set_fishing_spot("pond"))
	top_bar.add_child(_fish_pond_btn)

	_fish_shore_btn = _make_compact_btn("Хрустальный берег", null, 14, Vector2(184, 38), 14)
	_fish_shore_btn.pressed.connect(func() -> void: _set_fishing_spot("shore"))
	top_bar.add_child(_fish_shore_btn)

	var top_sp := Control.new()
	top_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(top_sp)

	var cnt_pill := PanelContainer.new()
	cnt_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var cnt_sb := StyleBoxFlat.new()
	cnt_sb.bg_color = Color(0.985, 0.950, 0.875, 1.0)
	cnt_sb.border_color = Color("cfa968")
	cnt_sb.set_border_width_all(2)
	cnt_sb.set_corner_radius_all(8)
	cnt_sb.content_margin_left = 12
	cnt_sb.content_margin_right = 12
	cnt_sb.content_margin_top = 5
	cnt_sb.content_margin_bottom = 5
	cnt_pill.add_theme_stylebox_override("panel", cnt_sb)
	top_bar.add_child(cnt_pill)

	_fish_count_lbl = PopuhovoTheme.make_label("Найдено: 0 / 8", 15, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	cnt_pill.add_child(_fish_count_lbl)

	_fish_action_btn = PopuhovoTheme.make_button("Забросить удочку", "", 14, Vector2(204, 40), 22)
	_fish_action_btn.pressed.connect(_on_fishing_primary_action)
	top_bar.add_child(_fish_action_btn)

	# Water Arena Stage inside dark-oak wood frame
	var stage_frame := PanelContainer.new()
	stage_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stage_frame.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(8, 8))
	box.add_child(stage_frame)

	var stage_holder := Control.new()
	stage_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage_frame.add_child(stage_holder)

	_fish_canvas = FishingCanvas.new()
	_fish_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fish_canvas.water_clicked.connect(_on_fishing_water_clicked)
	stage_holder.add_child(_fish_canvas)

	# Floating golden catch card overlay (visible only in "caught" state; click-through to canvas!)
	var card_center := CenterContainer.new()
	card_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_holder.add_child(card_center)

	_fish_catch_card = PanelContainer.new()
	_fish_catch_card.visible = false
	_fish_catch_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fish_catch_card.custom_minimum_size = Vector2(540, 0)
	_fish_catch_card_sb = StyleBoxFlat.new()
	_fish_catch_card_sb.bg_color = Color(0.995, 0.968, 0.895, 0.97)
	_fish_catch_card_sb.border_color = Color("d89a28")
	_fish_catch_card_sb.set_border_width_all(3)
	_fish_catch_card_sb.set_corner_radius_all(12)
	_fish_catch_card_sb.shadow_color = Color(0.08, 0.05, 0.02, 0.42)
	_fish_catch_card_sb.shadow_size = 10
	_fish_catch_card_sb.content_margin_left = 18
	_fish_catch_card_sb.content_margin_right = 18
	_fish_catch_card_sb.content_margin_top = 14
	_fish_catch_card_sb.content_margin_bottom = 14
	_fish_catch_card.add_theme_stylebox_override("panel", _fish_catch_card_sb)
	card_center.add_child(_fish_catch_card)

	var card_row := HBoxContainer.new()
	card_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_row.add_theme_constant_override("separation", 16)
	_fish_catch_card.add_child(card_row)

	var ico_medallion := PanelContainer.new()
	ico_medallion.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ico_medallion.custom_minimum_size = Vector2(82, 82)
	ico_medallion.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var med_sb := StyleBoxFlat.new()
	med_sb.bg_color = Color(0.11, 0.24, 0.30, 0.95)
	med_sb.border_color = Color("e2b046")
	med_sb.set_border_width_all(2)
	med_sb.set_corner_radius_all(10)
	med_sb.content_margin_left = 7
	med_sb.content_margin_right = 7
	med_sb.content_margin_top = 7
	med_sb.content_margin_bottom = 7
	ico_medallion.add_theme_stylebox_override("panel", med_sb)
	card_row.add_child(ico_medallion)

	_fish_card_icon = TextureRect.new()
	_fish_card_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fish_card_icon.custom_minimum_size = Vector2(64, 64)
	_fish_card_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_fish_card_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_fish_card_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico_medallion.add_child(_fish_card_icon)

	var card_col := VBoxContainer.new()
	card_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card_col.add_theme_constant_override("separation", 5)
	card_row.add_child(card_col)

	var badges_row := HBoxContainer.new()
	badges_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badges_row.add_theme_constant_override("separation", 8)
	card_col.add_child(badges_row)

	_fish_card_rarity_panel = PanelContainer.new()
	_fish_card_rarity_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fish_card_rarity_sb = StyleBoxFlat.new()
	_fish_card_rarity_sb.bg_color = Color("#dff6ee")
	_fish_card_rarity_sb.border_color = Color("#2e8b6f")
	_fish_card_rarity_sb.set_border_width_all(1)
	_fish_card_rarity_sb.set_corner_radius_all(6)
	_fish_card_rarity_sb.content_margin_left = 8
	_fish_card_rarity_sb.content_margin_right = 8
	_fish_card_rarity_sb.content_margin_top = 2
	_fish_card_rarity_sb.content_margin_bottom = 2
	_fish_card_rarity_panel.add_theme_stylebox_override("panel", _fish_card_rarity_sb)
	badges_row.add_child(_fish_card_rarity_panel)

	_fish_card_rarity_lbl = PopuhovoTheme.make_label("обычный", 12, Color("#1c634d"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_fish_card_rarity_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fish_card_rarity_panel.add_child(_fish_card_rarity_lbl)

	_fish_card_new_panel = PanelContainer.new()
	_fish_card_new_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var new_sb := StyleBoxFlat.new()
	new_sb.bg_color = Color("#fff0b3")
	new_sb.border_color = Color("#d8941c")
	new_sb.set_border_width_all(2)
	new_sb.set_corner_radius_all(6)
	new_sb.content_margin_left = 8
	new_sb.content_margin_right = 8
	new_sb.content_margin_top = 2
	new_sb.content_margin_bottom = 2
	_fish_card_new_panel.add_theme_stylebox_override("panel", new_sb)
	badges_row.add_child(_fish_card_new_panel)

	_fish_card_new_lbl = PopuhovoTheme.make_label("★ НОВАЯ НАХОДКА!", 12, Color("#8a5004"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_fish_card_new_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fish_card_new_panel.add_child(_fish_card_new_lbl)

	_fish_card_bonus = PopuhovoTheme.make_label("+8 к пушистости", 12, Color("#2c6a38"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_fish_card_bonus.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fish_card_bonus.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	badges_row.add_child(_fish_card_bonus)

	_fish_card_name = PopuhovoTheme.make_label("Росистый карпик", 20, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_fish_card_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_col.add_child(_fish_card_name)

	_fish_card_lore = PopuhovoTheme.make_label("", 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
	_fish_card_lore.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fish_card_lore.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card_col.add_child(_fish_card_lore)

	var recast_hint := PopuhovoTheme.make_label("Кликни по воде или нажми Space, чтобы забросить снова!", 12, Color("#6b4a26"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	recast_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_col.add_child(recast_hint)

	# Bottom 4-Card Water Treasures Strip for the active spot
	_fish_strip = GridContainer.new()
	_fish_strip.columns = 4
	_fish_strip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fish_strip.add_theme_constant_override("h_separation", 8)
	_fish_strip.add_theme_constant_override("v_separation", 6)
	box.add_child(_fish_strip)

	_set_fishing_spot("pond")
	return box


func _set_fishing_spot(spot: String) -> void:
	var target_spot: String = "shore" if spot == "shore" else "pond"
	_fish_spot = target_spot
	if _fish_canvas != null:
		_fish_canvas.spot_id = _fish_spot
		_fish_canvas.notice_timer = 0.0
		_fish_canvas.notice_text = ""
	_reset_fishing_idle()
	_refresh_fishing_hud()
	_refresh_fishing_strip()


func _reset_fishing_idle() -> void:
	_fish_state = "idle"
	_fish_wait_elapsed = 0.0
	_fish_bite_remaining = 0.0
	if _fish_catch_card != null:
		_fish_catch_card.visible = false
	if _fish_canvas != null:
		_fish_canvas.reset_idle()
	_refresh_fishing_hud()


func _on_fishing_water_clicked(click_pos: Vector2) -> void:
	if _active_mode != "water_fishing":
		return
	match _fish_state:
		"idle", "caught":
			_start_fishing_cast(click_pos)
		"waiting":
			if _fish_wait_elapsed >= 0.16:
				_handle_fishing_early_pull()
		"bite":
			_complete_fishing_catch()


func _on_fishing_primary_action() -> void:
	if _active_mode != "water_fishing":
		return
	match _fish_state:
		"idle", "caught":
			var w: float = maxf(_fish_canvas.size.x, 760.0) if _fish_canvas != null else 760.0
			var h: float = maxf(_fish_canvas.size.y, 286.0) if _fish_canvas != null else 286.0
			var auto_pt := Vector2(w * randf_range(0.42, 0.62), h * randf_range(0.46, 0.60))
			_start_fishing_cast(auto_pt)
		"waiting":
			if _fish_wait_elapsed >= 0.16:
				_handle_fishing_early_pull()
		"bite":
			_complete_fishing_catch()


func _start_fishing_cast(target_pos: Vector2) -> void:
	_fish_state = "waiting"
	_fish_wait_elapsed = 0.0
	_fish_wait_duration = randf_range(FISHING_WAIT_MIN, FISHING_WAIT_MAX)
	_fish_bite_remaining = 0.0
	if _fish_catch_card != null:
		_fish_catch_card.visible = false
	if _fish_canvas != null:
		_fish_canvas.start_cast(target_pos, _fish_wait_duration)
	AudioSystem.play_bubble_pop()
	_refresh_fishing_hud()


func _handle_fishing_early_pull() -> void:
	_fish_state = "idle"
	_fish_wait_elapsed = 0.0
	_fish_bite_remaining = 0.0
	if _fish_canvas != null:
		_fish_canvas.trigger_spook_ripple()
		_fish_canvas.reset_idle()
		_fish_canvas.show_notice("Ой, спугнули! Попробуй ещё раз", 2.4)
	if AudioSystem.has_method("_push_tone"):
		AudioSystem._push_tone(320.0, 210.0, 0.11, 0.11, "sine")
	_refresh_fishing_hud()


func _roll_water_treasure_for_spot(spot: String) -> Dictionary:
	var candidates: Array[Dictionary] = FluffSystem.get_water_treasures_for_spot(spot)
	if candidates.is_empty():
		return {}
	var total_w: float = 0.0
	var weights: Array[float] = []
	for entry: Dictionary in candidates:
		var tid: String = str(entry.get("id", ""))
		var w_val: float = maxf(1.0, float(entry.get("weight", 20)))
		# Friendly pity boost toward uncaught treasures so players can enjoyably complete all 8
		if not FluffSystem.caught_water_treasures.has(tid):
			w_val *= 2.6
		weights.append(w_val)
		total_w += w_val
	var roll: float = randf() * total_w
	var acc: float = 0.0
	for i in range(candidates.size()):
		acc += weights[i]
		if roll <= acc:
			return candidates[i]
	return candidates[candidates.size() - 1]


func _complete_fishing_catch() -> void:
	var chosen: Dictionary = _roll_water_treasure_for_spot(_fish_spot)
	if chosen.is_empty():
		_reset_fishing_idle()
		return
	var tid: String = str(chosen.get("id", ""))
	var is_new: bool = FluffSystem.record_caught_water_treasure(tid)
	_present_caught_treasure(chosen, is_new)
	var rarity: String = str(chosen.get("rarity", "обычный"))
	if is_new or rarity == "легендарный":
		AudioSystem.play_celebrate_chord()
	else:
		AudioSystem.play_wash_splash()
		AudioSystem.play_pickup()
	_refresh_fishing_hud()
	_refresh_fishing_strip()


func _present_caught_treasure(def: Dictionary, is_new: bool) -> void:
	_fish_state = "caught"
	_fish_wait_elapsed = 0.0
	_fish_bite_remaining = 0.0
	var tid: String = str(def.get("id", ""))
	var tname: String = str(def.get("name", tid))
	var rarity: String = str(def.get("rarity", "обычный"))
	var lore: String = str(def.get("lore_note", def.get("desc", "")))
	var bonus: int = int(def.get("fluff_bonus", 8))
	var pal: Dictionary = _get_rarity_palette(rarity)

	if _fish_canvas != null:
		_fish_canvas.trigger_catch_celebration(pal.get("accent", Color("#ffd859")) as Color)

	if _fish_catch_card != null:
		_fish_catch_card_sb.border_color = pal.get("card_border", Color("d89a28")) as Color
		_fish_card_rarity_sb.bg_color = pal.get("bg", Color("#dff6ee")) as Color
		_fish_card_rarity_sb.border_color = pal.get("border", Color("#2e8b6f")) as Color
		_fish_card_rarity_lbl.text = rarity.capitalize()
		_fish_card_rarity_lbl.add_theme_color_override("font_color", pal.get("text", Color("#1c634d")) as Color)
		_fish_card_new_panel.visible = is_new
		_fish_card_name.text = tname
		_fish_card_lore.text = lore
		_fish_card_bonus.text = "+%d к пушистости" % bonus
		var icon_tex: Texture2D = TEX_WT_ICONS.get(tid, null) as Texture2D
		if icon_tex == null:
			var ipath: String = str(def.get("icon", ""))
			if not ipath.is_empty() and ResourceLoader.exists(ipath):
				icon_tex = load(ipath) as Texture2D
		_fish_card_icon.texture = icon_tex
		_fish_catch_card.visible = true


func debug_show_catch_preview(treasure_id: String) -> void:
	var def: Dictionary = FluffSystem.get_water_treasure_def(treasure_id)
	if def.is_empty():
		var spot_list: Array[Dictionary] = FluffSystem.get_water_treasures_for_spot(_fish_spot)
		if spot_list.is_empty():
			return
		def = spot_list[0]
	var spot: String = str(def.get("spot", "pond"))
	if _active_mode != "water_fishing":
		_switch_mode("water_fishing")
	_set_fishing_spot(spot)
	var tid: String = str(def.get("id", ""))
	var is_new: bool = not FluffSystem.caught_water_treasures.has(tid)
	_present_caught_treasure(def, is_new)
	_refresh_fishing_hud()
	_refresh_fishing_strip()


func _step_fishing(delta: float) -> void:
	if _fish_canvas == null:
		return
	_fish_canvas.clock = _clock
	if _fish_state == "waiting":
		_fish_wait_elapsed += delta
		_fish_canvas.wait_elapsed = _fish_wait_elapsed
		if _fish_wait_elapsed >= _fish_wait_duration:
			_fish_state = "bite"
			_fish_bite_remaining = FISHING_BITE_WINDOW
			_fish_canvas.trigger_bite()
			AudioSystem.play_wash_splash()
			AudioSystem.play_bubble_pop()
			_refresh_fishing_hud()
	elif _fish_state == "bite":
		_fish_bite_remaining = maxf(0.0, _fish_bite_remaining - delta)
		_fish_canvas.bite_remaining = _fish_bite_remaining
		if _fish_bite_remaining <= 0.0:
			_fish_state = "idle"
			_fish_canvas.reset_idle()
			_fish_canvas.show_notice("Рыбка уплыла... Забрось удочку ещё раз!", 2.4)
			_refresh_fishing_hud()
	_fish_canvas.step(delta)


func _refresh_fishing_hud() -> void:
	if _fish_pond_btn != null:
		_fish_pond_btn.modulate = Color(1.0, 0.96, 0.78, 1.0) if _fish_spot == "pond" else Color(0.86, 0.82, 0.78, 0.88)
	if _fish_shore_btn != null:
		_fish_shore_btn.modulate = Color(1.0, 0.96, 0.78, 1.0) if _fish_spot == "shore" else Color(0.86, 0.82, 0.78, 0.88)
	if _fish_count_lbl != null:
		var found: int = FluffSystem.caught_water_treasures.size()
		var total: int = FluffSystem.WATER_TREASURES.size()
		_fish_count_lbl.text = "Найдено: %d / %d" % [found, total]
		_fish_count_lbl.add_theme_color_override("font_color", Color("256828") if found >= total and total > 0 else PopuhovoTheme.INK_DARK)
	if _fish_action_btn != null:
		match _fish_state:
			"idle":
				_fish_action_btn.text = "Забросить удочку"
				_fish_action_btn.modulate = Color.WHITE
			"waiting":
				_fish_action_btn.text = "Подсечь!"
				_fish_action_btn.modulate = Color(0.92, 0.94, 0.98, 0.95)
			"bite":
				_fish_action_btn.text = "★ Подсечь!"
				_fish_action_btn.modulate = Color(1.0, 0.94, 0.56, 1.0)
			"caught":
				_fish_action_btn.text = "Забросить удочку"
				_fish_action_btn.modulate = Color(0.94, 1.0, 0.90, 1.0)


func _refresh_fishing_strip() -> void:
	if _fish_strip == null:
		return
	for ch in _fish_strip.get_children():
		ch.queue_free()

	var spot_treasures: Array[Dictionary] = FluffSystem.get_water_treasures_for_spot(_fish_spot)
	for def: Dictionary in spot_treasures:
		var tid: String = str(def.get("id", ""))
		var tname: String = str(def.get("name", tid))
		var rarity: String = str(def.get("rarity", "обычный"))
		var desc: String = str(def.get("desc", ""))
		var caught: bool = FluffSystem.caught_water_treasures.has(tid)
		var pal: Dictionary = _get_rarity_palette(rarity)

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.tooltip_text = ("%s (%s) — %s" % [tname, rarity, desc]) if caught else ("Неизвестное сокровище (%s)" % rarity)
		var c_sb := StyleBoxFlat.new()
		c_sb.bg_color = Color(0.985, 0.962, 0.905, 1.0) if caught else Color(0.90, 0.87, 0.83, 0.86)
		c_sb.border_color = (pal.get("card_border", Color("b59068")) as Color) if caught else Color("9e9488")
		c_sb.set_border_width_all(2)
		c_sb.set_corner_radius_all(8)
		c_sb.content_margin_left = 8
		c_sb.content_margin_right = 8
		c_sb.content_margin_top = 6
		c_sb.content_margin_bottom = 6
		card.add_theme_stylebox_override("panel", c_sb)
		_fish_strip.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		card.add_child(row)

		var ico_wrap := PanelContainer.new()
		ico_wrap.custom_minimum_size = Vector2(40, 40)
		ico_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var i_sb := StyleBoxFlat.new()
		i_sb.bg_color = (pal.get("bg", Color("#dff6ee")) as Color) if caught else Color(0.80, 0.77, 0.73, 0.90)
		i_sb.border_color = (pal.get("border", Color("#2e8b6f")) as Color) if caught else Color("a59a8e")
		i_sb.set_border_width_all(1)
		i_sb.set_corner_radius_all(6)
		i_sb.content_margin_left = 3
		i_sb.content_margin_right = 3
		i_sb.content_margin_top = 3
		i_sb.content_margin_bottom = 3
		ico_wrap.add_theme_stylebox_override("panel", i_sb)
		row.add_child(ico_wrap)

		var ico := TextureRect.new()
		ico.custom_minimum_size = Vector2(32, 32)
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var icon_tex: Texture2D = TEX_WT_ICONS.get(tid, null) as Texture2D
		if icon_tex == null:
			var ipath: String = str(def.get("icon", ""))
			if not ipath.is_empty() and ResourceLoader.exists(ipath):
				icon_tex = load(ipath) as Texture2D
		ico.texture = icon_tex
		ico.modulate = Color.WHITE if caught else Color(0.14, 0.16, 0.20, 0.42)
		ico_wrap.add_child(ico)

		var tcol := VBoxContainer.new()
		tcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tcol.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		tcol.add_theme_constant_override("separation", 2)
		row.add_child(tcol)

		var nl := PopuhovoTheme.make_label(tname if caught else "???", 12, PopuhovoTheme.INK_DARK if caught else PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, caught)
		nl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		tcol.add_child(nl)

		var rl := PopuhovoTheme.make_label(
			rarity.capitalize() if caught else ("Секрет · %s" % rarity),
			11,
			(pal.get("text", PopuhovoTheme.INK_MUTED) as Color) if caught else PopuhovoTheme.INK_MUTED,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			caught
		)
		tcol.add_child(rl)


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
	elif _active_mode == "water_fishing":
		_step_fishing(delta)
