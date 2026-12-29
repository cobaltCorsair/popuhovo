class_name DragonCastleModal
extends Control

## Interactive Dragon Castle (Замок Ларна и Оци · Глава VI) modal with 4 canonical tabs:
## 0: Коса и Пироги (Otsi's braid ride + berry pie tasting + vanity compact lore easter egg)
## 1: Трепухокос и Зеркальце (2-step coconut reveal wash + mirror call to Popuhovo)
## 2: Гонки под люстрой (20s chandelier ballroom arcade flight mini-game)
## 3: Сказки Ларна и Суд (4 fairytale cards + frost recharge artifact + Pie Trial finale)

const BASE_W := 1040.0
const BASE_H := 688.0

const TAB_TITLES: Array[String] = [
	"♥ Коса и Пироги",
	"✦ Трепухокос и Зеркальце",
	"★ Гонки под люстрой",
	"◆ Сказки Ларна и Суд",
]

const ICON_PIE := "res://assets/original/icons/otsi_berry_pie.png"
const ICON_PEACH := "res://assets/original/icons/southern_peach.png"
const ICON_TREPUHOKOS := "res://assets/original/icons/coconut_trepuhokos.png"
const ICON_COCONUT_WATER := "res://assets/original/icons/sweet_coconut_water.png"

const LARN_STORIES: Array[Dictionary] = [
	{
		"id": "larn_and_otsi_family",
		"title": "Как ледяной дракон стал отчимом огненного принца",
		"tag": "Семейная хроника",
		"body": "Много зим назад, когда юный огненный принц Оци остался без родного дома, древний ледяной дракон Ларн — старинный друг и супруг его покойной матушки — забрал пасынка в свою каменную северную твердыню. Сначала в замке было тихо и зябко, но Оци быстро растопил печи, наполнил залы запахом ягодных пирогов и научил сурового отчима улыбаться, а Ларн бережно передаёт ему мудрость летописей и оберегает от всех бед.",
	},
	{
		"id": "magic_forest",
		"title": "Попушок и волшебный лес",
		"tag": "Глава I",
		"body": "Жил-был крошечный попушок, который боялся запутаться в ежевике. Но лес оказался ласковым: мята стелилась под лапки, светлячки зажигали тропинки, а каждый репей можно было вычесать тёплым деревянным гребешком.",
	},
	{
		"id": "popushok_king",
		"title": "Попушок и король",
		"tag": "Глава II",
		"body": "Однажды король спросил самого пушистого гостя: «В чём секрет короны?» Малыш чихнул облачком пуха и пропищал: «Не в золоте, а чтобы всем было тепло, сытно и никто не спал на сквозняке!» Ларн запомнил это слово в слово.",
	},
	{
		"id": "warm_dome_secret",
		"title": "Тайна Тёплого купола",
		"tag": "Глава III",
		"body": "В архивах замка сказано: Тёплый купол плетётся из болотного мха, терпения и запаха свежего кофе. Когда Оци впервые услышал об этом, он немедленно велел сварить двойную порцию — «чтобы купол точно блестел!»",
	},
	{
		"id": "popuhland_stars",
		"title": "Как зажечь звёзды Попухандии",
		"tag": "Глава IV",
		"body": "Настоящие звёзды над Попухандией зажигаются не магией, а смехом над добрыми нелепицами: когда колючий «трепух» оказывается сладким кокосом, а серьёзный суд решается горячими ягодными пирогами.",
	},
]

const COMPACT_QUIPS: Array[String] = [
	"В пуховке Оци: перламутровый гребень, зеркальце и крошки от трёх ягодных пирогов.",
	"На донышке банки нацарапано: «Здесь жил я. 3 дня. Варенье было малиновое, не жалею!»",
	"Ларн однажды пытался закрыть пуховку крылом — и три часа блестел золотистой пудрой.",
	"Памятка принца: «Если сбежал от этикета, прихвати пироги. И косу держи чистой!»",
]

const RACE_DURATION_SEC := 20.0
const RACE_TARGET_SCORE := 80


class RacePlaqueTextLayer extends Control:
	var owner_race: Control

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		set_anchors_preset(Control.PRESET_FULL_RECT)

	func _draw() -> void:
		if owner_race == null:
			return
		var rc := owner_race as ChandelierRaceCanvas
		if rc.running:
			return
		var w := size.x
		var h := size.y
		if w <= 10.0 or h <= 10.0:
			return
		var box_w := 474.0
		var box_h := 96.0
		var box_r := Rect2((w - box_w) * 0.5, (h - box_h) * 0.5, box_w, box_h)
		draw_rect(box_r, Color(0.14, 0.05, 0.08, 0.88))
		draw_rect(box_r, Color(0.92, 0.72, 0.30, 0.92), false, 2.5)
		draw_rect(box_r.grow(-4.0), Color(0.72, 0.52, 0.22, 0.45), false, 1.0)
		var fnt := PopuhovoTheme.get_bold_font()
		var title_txt := "Готов к кофейному полёту?"
		var sub_txt := "Лови сахарные звёзды (+10), облетай подвески (−5)!"
		if rc._has_finished:
			if rc._last_won:
				title_txt = "★ Победа! Счёт: %d" % rc.score
				sub_txt = "Ларн и Оци аплодируют! Можно побить рекорд."
			else:
				title_txt = "✦ Финиш! Счёт: %d / %d" % [rc.score, RACE_TARGET_SCORE]
				sub_txt = "Почти получилось! Попробуй ещё кружок!"
		draw_string(fnt, Vector2(box_r.position.x + 12.0, box_r.position.y + 39.0), title_txt, HORIZONTAL_ALIGNMENT_CENTER, box_w - 24.0, 21, Color(1.0, 0.92, 0.62))
		draw_string(PopuhovoTheme.get_body_font(), Vector2(box_r.position.x + 12.0, box_r.position.y + 72.0), sub_txt, HORIZONTAL_ALIGNMENT_CENTER, box_w - 24.0, 15, Color(0.98, 0.94, 0.86))


class ChandelierRaceCanvas extends Control:
	signal race_finished(score: int, won: bool)
	signal score_changed(score: int, time_left: float)

	var running: bool = false
	var time_left: float = RACE_DURATION_SEC
	var score: int = 0
	var _clock: float = 0.0
	var _player_x: float = 116.0
	var _player_y: float = 140.0
	var _target_y: float = 140.0
	var _using_pointer: bool = false
	var _wobble_timer: float = 0.0
	var _invuln_timer: float = 0.0
	var _scroll_x: float = 0.0
	var _spawn_star_cd: float = 0.45
	var _spawn_pend_cd: float = 1.05
	var _last_won: bool = false
	var _has_finished: bool = false

	# Each star: {x, y, r, phase, val}
	var _stars: Array[Dictionary] = []
	# Each pendant: {x, top_y, len, phase, hit}
	var _pendants: Array[Dictionary] = []
	# Each particle: {x, y, vx, vy, life, max_life, col, r}
	var _particles: Array[Dictionary] = []
	# Trail dots behind player
	var _trail: Array[Dictionary] = []
	var _bg_tex: Texture2D
	var _player_tex_baby: Texture2D
	var _player_tex_gold: Texture2D
	var _player_tex_trepuh: Texture2D
	var _crystal_tex: Texture2D
	var _star_tex: Texture2D
	var _plaque_layer: RacePlaqueTextLayer

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_CROSS
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		clip_contents = true
		custom_minimum_size = Vector2(880.0, 236.0)
		var bg_p := "res://assets/original/ui/minigame_castle_ballroom_bg.png"
		if ResourceLoader.exists(bg_p):
			_bg_tex = load(bg_p)
		if ResourceLoader.exists("res://assets/original/ui/portrait_player_baby.png"):
			_player_tex_baby = load("res://assets/original/ui/portrait_player_baby.png")
		if ResourceLoader.exists("res://assets/original/ui/portrait_player_gold.png"):
			_player_tex_gold = load("res://assets/original/ui/portrait_player_gold.png")
		if ResourceLoader.exists("res://assets/original/ui/portrait_trepuh.png"):
			_player_tex_trepuh = load("res://assets/original/ui/portrait_trepuh.png")
		if ResourceLoader.exists("res://assets/original/icons/forage_ice_crystal.png"):
			_crystal_tex = load("res://assets/original/icons/forage_ice_crystal.png")
		if ResourceLoader.exists("res://assets/original/icons/treasure_star_dust.png"):
			_star_tex = load("res://assets/original/icons/treasure_star_dust.png")
		_plaque_layer = RacePlaqueTextLayer.new()
		_plaque_layer.owner_race = self
		add_child(_plaque_layer)

	func start_race() -> void:
		running = true
		_has_finished = false
		_last_won = false
		time_left = RACE_DURATION_SEC
		score = 0
		_wobble_timer = 0.0
		_invuln_timer = 0.0
		_using_pointer = false
		_stars.clear()
		_pendants.clear()
		_particles.clear()
		_trail.clear()
		var h := maxf(size.y, 240.0)
		_player_y = h * 0.52
		_target_y = _player_y
		_spawn_star_cd = 0.30
		_spawn_pend_cd = 0.90
		# Seed 3 inviting initial sugar stars ahead so frame 1 is lively
		var w := maxf(size.x, 880.0)
		for i in range(3):
			_stars.append({
				"x": w * 0.48 + float(i) * 145.0,
				"y": h * (0.34 + 0.16 * float(i % 3)),
				"r": 12.0,
				"phase": float(i) * 1.4,
				"val": 10,
			})
		score_changed.emit(score, time_left)
		queue_redraw()

	func stop_race() -> void:
		running = false
		queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if not running:
			return
		if event is InputEventMouseMotion:
			var mm := event as InputEventMouseMotion
			_using_pointer = true
			_target_y = clampf(mm.position.y, 34.0, maxf(60.0, size.y - 34.0))
		elif event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				_using_pointer = true
				_target_y = clampf(mb.position.y, 34.0, maxf(60.0, size.y - 34.0))

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_clock += delta
		if not running:
			_scroll_x += delta * 18.0
			queue_redraw()
			return

		time_left = maxf(0.0, time_left - delta)
		_scroll_x += delta * 165.0
		_wobble_timer = maxf(0.0, _wobble_timer - delta)
		_invuln_timer = maxf(0.0, _invuln_timer - delta)

		var h := maxf(size.y, 240.0)
		var w := maxf(size.x, 880.0)
		_player_x = clampf(w * 0.14, 92.0, 150.0)

		var key_dir := 0.0
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			key_dir -= 1.0
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			key_dir += 1.0
		if absf(key_dir) > 0.01:
			_using_pointer = false
			_target_y = clampf(_player_y + key_dir * 320.0 * delta, 34.0, h - 34.0)
			_player_y = _target_y
		elif _using_pointer:
			_player_y = lerpf(_player_y, _target_y, minf(1.0, delta * 12.0))
		else:
			_player_y = clampf(_player_y, 34.0, h - 34.0)

		# Coffee sparkle trail
		if fmod(_clock, 0.05) < delta:
			_trail.append({
				"x": _player_x - 16.0,
				"y": _player_y + randf_range(-6.0, 6.0),
				"life": 0.42,
				"max_life": 0.42,
				"r": randf_range(2.5, 5.0),
			})
		for i in range(_trail.size() - 1, -1, -1):
			_trail[i]["x"] = float(_trail[i]["x"]) - 120.0 * delta
			_trail[i]["life"] = float(_trail[i]["life"]) - delta
			if float(_trail[i]["life"]) <= 0.0:
				_trail.remove_at(i)

		# Spawn sugar-stars
		_spawn_star_cd -= delta
		if _spawn_star_cd <= 0.0:
			_spawn_star_cd = randf_range(0.55, 0.92)
			_stars.append({
				"x": w + 28.0,
				"y": randf_range(44.0, h - 44.0),
				"r": 12.0,
				"phase": randf() * TAU,
				"val": 10,
			})

		# Spawn swaying crystal pendants
		_spawn_pend_cd -= delta
		if _spawn_pend_cd <= 0.0:
			_spawn_pend_cd = randf_range(1.18, 1.72)
			var from_top := randf() < 0.62
			var p_len := randf_range(68.0, minf(122.0, h * 0.45))
			_pendants.append({
				"x": w + 34.0,
				"from_top": from_top,
				"len": p_len,
				"phase": randf() * TAU,
				"hit": false,
			})

		# Move & collide sugar-stars
		var speed := 215.0 + (RACE_DURATION_SEC - time_left) * 5.0
		var p_pos := Vector2(_player_x, _player_y)
		for i in range(_stars.size() - 1, -1, -1):
			var st := _stars[i]
			st["x"] = float(st["x"]) - speed * delta
			var bob_y := float(st["y"]) + sin(_clock * 4.0 + float(st["phase"])) * 7.0
			var dist := p_pos.distance_to(Vector2(float(st["x"]), bob_y))
			if dist < 34.0:
				score += int(st["val"])
				_spawn_burst(Vector2(float(st["x"]), bob_y), Color(1.0, 0.90, 0.36), 10)
				AudioSystem.play_berry_pick()
				_stars.remove_at(i)
				score_changed.emit(score, time_left)
			elif float(st["x"]) < -40.0:
				_stars.remove_at(i)

		# Move & collide crystal pendants
		for i in range(_pendants.size() - 1, -1, -1):
			var pd := _pendants[i]
			pd["x"] = float(pd["x"]) - (speed * 0.94) * delta
			var sway := sin(_clock * 2.6 + float(pd["phase"])) * 11.0
			var tip_x := float(pd["x"]) + sway
			var p_len := float(pd["len"])
			var hit_zone := false
			if bool(pd["from_top"]):
				if absf(_player_x - tip_x) < 22.0 and _player_y < p_len + 12.0:
					hit_zone = true
			else:
				if absf(_player_x - tip_x) < 22.0 and _player_y > (h - p_len - 12.0):
					hit_zone = true
			if hit_zone and not bool(pd["hit"]) and _invuln_timer <= 0.0:
				pd["hit"] = true
				score = maxi(0, score - 5)
				_wobble_timer = 0.45
				_invuln_timer = 0.72
				_spawn_burst(p_pos, Color(0.82, 0.92, 1.0), 8)
				AudioSystem.play_ui_click()
				score_changed.emit(score, time_left)
			if float(pd["x"]) < -50.0:
				_pendants.remove_at(i)

		# Update particles
		for i in range(_particles.size() - 1, -1, -1):
			var pt := _particles[i]
			pt["x"] = float(pt["x"]) + float(pt["vx"]) * delta
			pt["y"] = float(pt["y"]) + float(pt["vy"]) * delta
			pt["life"] = float(pt["life"]) - delta
			if float(pt["life"]) <= 0.0:
				_particles.remove_at(i)

		score_changed.emit(score, time_left)
		if time_left <= 0.0:
			running = false
			_has_finished = true
			_last_won = score >= RACE_TARGET_SCORE
			race_finished.emit(score, _last_won)
		queue_redraw()

	func _spawn_burst(pos: Vector2, col: Color, count: int) -> void:
		for i in range(count):
			var ang := (TAU / float(count)) * float(i) + randf_range(-0.2, 0.2)
			var spd := randf_range(55.0, 145.0)
			_particles.append({
				"x": pos.x,
				"y": pos.y,
				"vx": cos(ang) * spd,
				"vy": sin(ang) * spd,
				"life": randf_range(0.32, 0.56),
				"max_life": 0.56,
				"col": col,
				"r": randf_range(2.2, 4.4),
			})

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if w <= 10.0 or h <= 10.0:
			return

		# Rich 16-bit horizontally scrolling Gothic Dragon Castle ballroom backdrop
		if _bg_tex != null:
			var tile_w := h * (float(_bg_tex.get_width()) / maxf(1.0, float(_bg_tex.get_height())))
			var off_x := fmod(_scroll_x * 0.48, tile_w)
			var bx := -off_x
			while bx < w + tile_w:
				draw_texture_rect(_bg_tex, Rect2(floorf(bx), 0.0, ceilf(tile_w) + 1.0, h), false)
				bx += tile_w
		else:
			draw_rect(Rect2(0.0, 0.0, w, h), Color(0.20, 0.06, 0.10))

		# Warm golden dust motes floating in ballroom air
		for m in range(18):
			var mx := fmod(float(m * 97) - _scroll_x * 0.55 + 4000.0, w)
			var my := 28.0 + fmod(float(m * 53) + sin(_clock * 1.4 + float(m)) * 18.0, h - 56.0)
			var ma := 0.25 + 0.24 * sin(_clock * 2.5 + float(m) * 1.3)
			draw_circle(Vector2(mx, my), 1.6 + float(m % 2), Color(1.0, 0.90, 0.56, ma))

		# Swaying crystal pendants (obstacles) with 16-bit crystal texture & gilded chain
		for pd in _pendants:
			var px := float(pd["x"])
			var from_top := bool(pd["from_top"])
			var p_len := float(pd["len"])
			var sway := sin(_clock * 2.6 + float(pd["phase"])) * 11.0
			var base_pt := Vector2(px, 0.0 if from_top else h)
			var tip_pt := Vector2(px + sway, p_len if from_top else h - p_len)
			var is_hit := bool(pd["hit"])
			var cord_col := Color(0.86, 0.72, 0.36, 0.88)
			draw_line(base_pt, tip_pt, cord_col, 2.5)
			var bead_y := tip_pt.y - 17.0 if from_top else tip_pt.y + 17.0
			draw_circle(Vector2(tip_pt.x, bead_y), 3.6, Color(0.95, 0.78, 0.36, 0.96))
			var halo_col := Color(1.0, 0.70, 0.74, 0.24) if is_hit else Color(0.66, 0.92, 1.0, 0.26)
			draw_circle(tip_pt, 22.0, halo_col)
			draw_circle(tip_pt, 13.0, Color(0.86, 0.97, 1.0, 0.22) if not is_hit else Color(1.0, 0.78, 0.80, 0.20))
			if _crystal_tex != null:
				var c_tint := Color(1.0, 0.72, 0.76, 0.72) if is_hit else Color(1.0, 1.0, 1.0, 0.98)
				var cr := Rect2(floorf(tip_pt.x - 16.0), floorf(tip_pt.y - 18.0), 32.0, 36.0)
				draw_texture_rect(_crystal_tex, cr, false, c_tint)
			else:
				draw_circle(tip_pt, 12.0, Color(0.68, 0.90, 1.0, 0.92))
			var glint_a := 0.55 + 0.35 * sin(_clock * 5.0 + float(pd["phase"]))
			draw_rect(Rect2(floorf(tip_pt.x - 5.0), floorf(tip_pt.y - 8.0), 3.0, 3.0), Color(1.0, 1.0, 1.0, glint_a))

		# Golden sugar stars (collectibles) with 16-bit star texture & shimmer aura
		for st in _stars:
			var sx := float(st["x"])
			var sy := float(st["y"]) + sin(_clock * 4.0 + float(st["phase"])) * 7.0
			var pulse := 1.0 + 0.08 * sin(_clock * 5.2 + float(st["phase"]))
			draw_circle(Vector2(sx, sy), 20.0 * pulse, Color(1.0, 0.86, 0.30, 0.26))
			draw_circle(Vector2(sx, sy), 12.0 * pulse, Color(1.0, 0.96, 0.68, 0.28))
			if _star_tex != null:
				var sz := roundf(28.0 * pulse)
				var sr := Rect2(floorf(sx - sz * 0.5), floorf(sy - sz * 0.5), sz, sz)
				draw_texture_rect(_star_tex, sr, false)
			else:
				draw_circle(Vector2(sx, sy), 10.0 * pulse, Color(1.0, 0.92, 0.36))

		# Coffee sparkle trail
		for tr in _trail:
			var frac := clampf(float(tr["life"]) / float(tr["max_life"]), 0.0, 1.0)
			draw_circle(Vector2(float(tr["x"]), float(tr["y"])), float(tr["r"]) * frac, Color(1.0, 0.86, 0.44, frac * 0.72))

		# Real 16-bit pixel-art flying Royal Popushok!
		var show_p := true
		if _invuln_timer > 0.0 and fmod(_invuln_timer * 14.0, 1.0) < 0.45:
			show_p = false
		if show_p:
			var wob_x := sin(_wobble_timer * 34.0) * 5.0 * (_wobble_timer / 0.45) if _wobble_timer > 0.0 else 0.0
			var pc := Vector2(_player_x + wob_x, _player_y + sin(_clock * 7.5) * 3.0)
			draw_circle(pc, 28.0, Color(1.0, 0.86, 0.46, 0.24))
			var p_tex := _player_tex_trepuh if FluffSystem.is_trepuh_state() else (_player_tex_gold if FluffSystem.is_gold_crown() else _player_tex_baby)
			if p_tex != null:
				var tilt := clampf((_target_y - _player_y) * 0.004, -0.22, 0.22)
				var squash := 1.0 + sin(_clock * 16.0) * 0.04
				draw_set_transform(pc, tilt, Vector2(squash, 2.0 - squash))
				draw_texture_rect(p_tex, Rect2(-29.0, -27.0, 58.0, 54.0), false)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			else:
				draw_circle(pc, 18.0, Color("#363446"))

		# Sparkle particles
		for pt in _particles:
			var frac := clampf(float(pt["life"]) / float(pt["max_life"]), 0.0, 1.0)
			var c: Color = pt["col"]
			c.a = frac
			draw_circle(Vector2(float(pt["x"]), float(pt["y"])), float(pt["r"]) * frac, c)

		if _plaque_layer != null:
			_plaque_layer.queue_redraw()


var _backdrop: ColorRect
var _panel: PanelContainer
var _portrait_larn: AnimatedPopushokPortrait
var _portrait_otsi: AnimatedPopushokPortrait
var _mood_label: Label
var _hearts_label: Label
var _coronation_banner: PanelContainer
var _coronation_banner_lbl: Label
var _current_larn_key: String = "larn"
var _current_otsi_key: String = "otsi"
var _tab_btns: Array[Button] = []
var _tab_pages: Array[Control] = []
var _active_tab: int = 0

# Tab 0: Braid, Pies & Crowned Otsi Epilogue
var _braid_status_lbl: Label
var _braid_btn: Button
var _pie_status_lbl: Label
var _pie_btn: Button
var _pie_tastings: int = 0
var _compact_text_lbl: Label
var _compact_btn: Button
var _compact_idx: int = 0
var _epilogue_card: PanelContainer
var _epilogue_title_lbl: Label
var _epilogue_desc_lbl: Label
var _epilogue_req_lbl: Label
var _epilogue_play_vn_btn: Button
var _epilogue_watch_btn: Button
var _epilogue_toggle_btn: Button
var _epilogue_replay_vn_btn: Button

# Tab 1: Trepuhokos & Mirror
var _trep_stage_lbl: Label
var _trep_desc_lbl: Label
var _trep_btn: Button
var _trep_icon_main: TextureRect
var _mirror_status_lbl: Label
var _mirror_transcript_box: PanelContainer
var _mirror_spacer: Control
var _mirror_btn: Button

# Tab 2: Chandelier Coffee Race
var _race_canvas: ChandelierRaceCanvas
var _race_score_lbl: Label
var _race_time_lbl: Label
var _race_best_lbl: Label
var _race_result_lbl: Label
var _race_start_btn: Button

# Tab 3: Larn's Stories, Frost Artifact & Pie Trial
var _story_btns: Dictionary = {}
var _story_progress_lbl: Label
var _story_reader_title: Label
var _story_reader_body: Label
var _selected_story_id: String = "magic_forest"
var _frost_status_lbl: Label
var _frost_btn: Button
var _trial_check_lbl: Label
var _trial_status_lbl: Label
var _trial_banner_box: PanelContainer
var _trial_btn: Button
var _play_btn: Button


func _ready() -> void:
	name = "DragonCastleModal"
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	_refresh_coronation_state()
	EventBus.dragon_castle_requested.connect(open_modal)
	EventBus.coronation_state_changed.connect(_on_coronation_state_changed)
	EventBus.otsi_epilogue_unlocked.connect(_refresh_epilogue_state)
	EventBus.vn_ending_unlocked.connect(_on_vn_ending_unlocked)
	EventBus.game_loaded.connect(_refresh_epilogue_state)
	EventBus.new_game_started.connect(_refresh_epilogue_state)
	get_viewport().size_changed.connect(_sync_modal_scale)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			close_modal()
			get_viewport().set_input_as_handled()


static func _mk_lbl(txt: String, sz: int, col: Color, bold: bool = false, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	return PopuhovoTheme.make_label(txt, sz, col, align, false, bold)


static func _mk_btn(txt: String, sz: int, w: float, h: float) -> Button:
	return PopuhovoTheme.make_button(txt, "", sz, Vector2(w, h), 28, false)


static func _mk_icon_rect(path: String, sz: float) -> TextureRect:
	var tr := TextureRect.new()
	tr.custom_minimum_size = Vector2(sz, sz)
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(path):
		tr.texture = load(path)
	return tr


func _make_card_box(bg_col: Color = Color(1.0, 0.98, 0.91, 0.96), border_col: Color = Color(0.50, 0.34, 0.24, 0.56)) -> PanelContainer:
	var card := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(10)
	card.add_theme_stylebox_override("panel", sb)
	return card


func _make_portrait_slot(species_key: String, caption: String, bg_col: Color, border_col: Color, is_larn: bool) -> VBoxContainer:
	var wrap := VBoxContainer.new()
	wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	wrap.add_theme_constant_override("separation", 2)

	var slot := PopuhovoTheme.make_bust_portrait_frame(species_key, bg_col, border_col, Vector2(138.0, 134.0), 2, true)
	var p_frame: Control = slot["frame"]
	wrap.add_child(p_frame)
	var portrait: AnimatedPopushokPortrait = slot["portrait"]

	if is_larn:
		_portrait_larn = portrait
	else:
		_portrait_otsi = portrait

	var name_lbl := _mk_lbl(caption, 13, PopuhovoTheme.INK_DARK, true, HORIZONTAL_ALIGNMENT_CENTER)
	wrap.add_child(name_lbl)
	return wrap


func _build_ui() -> void:
	_backdrop = ColorRect.new()
	_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_backdrop.color = Color(0.10, 0.04, 0.08, 0.70)
	_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_backdrop.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			var mb := ev as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				close_modal()
	)
	add_child(_backdrop)

	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_panel.custom_minimum_size = Vector2(BASE_W, BASE_H)
	_panel.size = Vector2(BASE_W, BASE_H)
	_panel.clip_contents = true
	_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_card_box(34, 28))
	add_child(_panel)

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 7)
	_panel.add_child(root_vbox)

	# --- HEADER WITH DUAL ANIMATED PORTRAITS ---
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	root_vbox.add_child(hdr)

	var larn_slot := _make_portrait_slot(
		"larn",
		"Дракон Ларн",
		Color(0.89, 0.87, 0.94, 0.96),
		Color(0.36, 0.28, 0.48, 0.95),
		true
	)
	hdr.add_child(larn_slot)

	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.alignment = BoxContainer.ALIGNMENT_CENTER
	title_box.add_theme_constant_override("separation", 4)
	hdr.add_child(title_box)

	var top_title_row := HBoxContainer.new()
	top_title_row.add_theme_constant_override("separation", 8)
	title_box.add_child(top_title_row)

	var title_lbl := PopuhovoTheme.make_label("Замок Ларна и Оци · Глава VI", 25, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, true, true)
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_title_row.add_child(title_lbl)

	var sub_lbl := _mk_lbl(
		"Уютный замок с косами, пирогами, южным «трепухокосом», кофейными гонками и сказками",
		13,
		PopuhovoTheme.INK_MUTED,
		false,
		HORIZONTAL_ALIGNMENT_CENTER
	)
	sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_box.add_child(sub_lbl)

	_mood_label = _mk_lbl("Настроение: тёплое гостеприимство замка", 14, Color(0.46, 0.16, 0.26), true, HORIZONTAL_ALIGNMENT_CENTER)
	_mood_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_box.add_child(_mood_label)

	_hearts_label = _mk_lbl("Ларн: 0/5 ♥ · Оци: 0/5 ♥ · Корона: 0%", 15, Color("#8c2a3a"), true, HORIZONTAL_ALIGNMENT_CENTER)
	title_box.add_child(_hearts_label)

	var close_wrap := CenterContainer.new()
	title_box.add_child(close_wrap)
	var close_btn := _mk_btn("✕ Закрыть [Esc]", 14, 174.0, 40.0)
	close_btn.pressed.connect(close_modal)
	close_wrap.add_child(close_btn)

	var otsi_slot := _make_portrait_slot(
		"otsi",
		"Принц Оци",
		Color(0.98, 0.91, 0.84, 0.96),
		Color(0.68, 0.42, 0.24, 0.95),
		false
	)
	hdr.add_child(otsi_slot)

	# --- POST-CORONATION CELEBRATORY BANNER ---
	_coronation_banner = PanelContainer.new()
	_coronation_banner.visible = false
	var cb_sb := StyleBoxFlat.new()
	cb_sb.bg_color = Color(1.0, 0.95, 0.78, 0.96)
	cb_sb.border_color = Color(0.84, 0.62, 0.16, 0.95)
	cb_sb.set_border_width_all(2)
	cb_sb.set_corner_radius_all(8)
	cb_sb.content_margin_left = 12
	cb_sb.content_margin_right = 12
	cb_sb.content_margin_top = 4
	cb_sb.content_margin_bottom = 4
	_coronation_banner.add_theme_stylebox_override("panel", cb_sb)
	root_vbox.add_child(_coronation_banner)

	_coronation_banner_lbl = _mk_lbl(
		DataRegistry.loc("CASTLE_CORONATION_BANNER"),
		13,
		Color(0.42, 0.22, 0.04),
		true,
		HORIZONTAL_ALIGNMENT_CENTER
	)
	_coronation_banner_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_coronation_banner.add_child(_coronation_banner_lbl)

	# --- TAB BAR ---
	var tab_bar := HBoxContainer.new()
	tab_bar.add_theme_constant_override("separation", 8)
	root_vbox.add_child(tab_bar)
	for i in range(TAB_TITLES.size()):
		var b := _mk_btn(TAB_TITLES[i], 13, 210.0, 40.0)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var idx := i
		b.pressed.connect(func() -> void: select_tab(idx))
		tab_bar.add_child(b)
		_tab_btns.append(b)

	# --- TAB CONTENT CONTAINER ---
	var content_wrap := PanelContainer.new()
	content_wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var c_sb := StyleBoxFlat.new()
	c_sb.bg_color = Color(0.96, 0.91, 0.82, 0.94)
	c_sb.border_color = Color(0.50, 0.30, 0.26, 0.62)
	c_sb.set_border_width_all(2)
	c_sb.set_corner_radius_all(8)
	c_sb.set_content_margin_all(12)
	content_wrap.add_theme_stylebox_override("panel", c_sb)
	root_vbox.add_child(content_wrap)

	# Tab 1..3 start with autowrap labels; enforce panel width cleanly and reset after initial layout
	_build_tab_braid_and_pies(content_wrap)
	_build_tab_trepuhokos_and_mirror(content_wrap)
	_build_tab_coffee_race(content_wrap)
	_build_tab_stories_and_trial(content_wrap)
	_panel.reset_size()


func _build_tab_braid_and_pies(parent: Control) -> void:
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 8)
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(page)
	_tab_pages.append(page)

	var cards_row := HBoxContainer.new()
	cards_row.add_theme_constant_override("separation", 12)
	cards_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(cards_row)

	# Card 1: Braid Ride
	var c1 := _make_card_box(Color(0.98, 0.93, 0.88, 0.96), Color(0.66, 0.42, 0.24, 0.62))
	c1.custom_minimum_size = Vector2(288.0, 0.0)
	c1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_row.add_child(c1)

	var v1 := VBoxContainer.new()
	v1.add_theme_constant_override("separation", 5)
	c1.add_child(v1)
	var c1_title := _mk_lbl("♥ Прокатиться на косичке Оци", 15, PopuhovoTheme.INK_DARK, true, HORIZONTAL_ALIGNMENT_CENTER)
	c1_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v1.add_child(c1_title)

	var b_badge := PanelContainer.new()
	var b_sb := StyleBoxFlat.new()
	b_sb.bg_color = Color(0.96, 0.84, 0.72, 0.90)
	b_sb.border_color = Color(0.72, 0.46, 0.26, 0.72)
	b_sb.set_border_width_all(2)
	b_sb.set_corner_radius_all(8)
	b_sb.set_content_margin_all(6)
	b_badge.add_theme_stylebox_override("panel", b_sb)
	v1.add_child(b_badge)
	var b_lbl := _mk_lbl("Мягкая коса + тепло зала = +25 пуш., +25 уход, +20 энергии", 12, Color(0.42, 0.20, 0.10), true, HORIZONTAL_ALIGNMENT_CENTER)
	b_lbl.custom_minimum_size = Vector2(236.0, 0.0)
	b_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b_badge.add_child(b_lbl)

	var d1 := _mk_lbl(
		"Прыгай прямо на длинную тёмную косу принца Оци! Он пронесёт тебя по залу мимо свечей и арок, а Ларн тихо усмехнётся из-за свитка.",
		13,
		PopuhovoTheme.INK_MUTED
	)
	d1.custom_minimum_size = Vector2(246.0, 0.0)
	d1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v1.add_child(d1)

	var sp1 := Control.new()
	sp1.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v1.add_child(sp1)

	_braid_status_lbl = _mk_lbl("Катаний на косе: 0", 13, Color(0.46, 0.20, 0.14), true, HORIZONTAL_ALIGNMENT_CENTER)
	v1.add_child(_braid_status_lbl)

	_braid_btn = _mk_btn("♥ На косичку Оци!", 14, 220.0, 36.0)
	_braid_btn.pressed.connect(_on_braid_ride_pressed)
	v1.add_child(_braid_btn)

	# Card 2: Berry Pie from Basket
	var c2 := _make_card_box(Color(1.0, 0.96, 0.88, 0.96), Color(0.68, 0.34, 0.24, 0.62))
	c2.custom_minimum_size = Vector2(288.0, 0.0)
	c2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_row.add_child(c2)

	var v2 := VBoxContainer.new()
	v2.add_theme_constant_override("separation", 5)
	c2.add_child(v2)
	var c2_title := _mk_lbl("★ Ягодный пирог из корзинки", 15, PopuhovoTheme.INK_DARK, true, HORIZONTAL_ALIGNMENT_CENTER)
	c2_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v2.add_child(c2_title)

	var pie_center := CenterContainer.new()
	v2.add_child(pie_center)
	pie_center.add_child(_mk_icon_rect(ICON_PIE, 44.0))

	var d2 := _mk_lbl(
		"Королевский пирог с румяной корочкой и тёплой ягодной начинкой — Оци всегда держит корзинку наготове (+18 пуш., +25 сытости).",
		13,
		PopuhovoTheme.INK_MUTED
	)
	d2.custom_minimum_size = Vector2(246.0, 0.0)
	d2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v2.add_child(d2)

	var sp2 := Control.new()
	sp2.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v2.add_child(sp2)

	_pie_status_lbl = _mk_lbl("Пушистость: 100% · Сытость: 100%", 12, Color(0.56, 0.22, 0.14), true, HORIZONTAL_ALIGNMENT_CENTER)
	_pie_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v2.add_child(_pie_status_lbl)

	_pie_btn = _mk_btn("★ Попробовать пирог", 14, 220.0, 36.0)
	_pie_btn.pressed.connect(_on_taste_pie_pressed)
	v2.add_child(_pie_btn)

	# Card 3: Vanity Compact & Jam Jar Easter Egg
	var c3 := _make_card_box(Color(0.95, 0.91, 0.96, 0.96), Color(0.46, 0.30, 0.50, 0.60))
	c3.custom_minimum_size = Vector2(288.0, 0.0)
	c3.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_row.add_child(c3)

	var v3 := VBoxContainer.new()
	v3.add_theme_constant_override("separation", 5)
	c3.add_child(v3)
	var c3_title := _mk_lbl("✦ Пуховка и банка варенья", 15, PopuhovoTheme.INK_DARK, true, HORIZONTAL_ALIGNMENT_CENTER)
	c3_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v3.add_child(c3_title)

	var d3 := _mk_lbl(
		"Знаменитая пудреница Оци и пустая банка малинового варенья, в которой упрямый попушок прожил три дня!",
		13,
		PopuhovoTheme.INK_MUTED
	)
	d3.custom_minimum_size = Vector2(246.0, 0.0)
	d3.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v3.add_child(d3)

	var quip_box := PanelContainer.new()
	var q_sb := StyleBoxFlat.new()
	q_sb.bg_color = Color(0.99, 0.97, 0.92, 0.96)
	q_sb.border_color = Color(0.56, 0.38, 0.58, 0.55)
	q_sb.set_border_width_all(1)
	q_sb.set_corner_radius_all(6)
	q_sb.set_content_margin_all(6)
	quip_box.add_theme_stylebox_override("panel", q_sb)
	v3.add_child(quip_box)

	_compact_text_lbl = _mk_lbl(COMPACT_QUIPS[0], 12, Color(0.30, 0.16, 0.34))
	_compact_text_lbl.custom_minimum_size = Vector2(230.0, 0.0)
	_compact_text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quip_box.add_child(_compact_text_lbl)

	var sp3 := Control.new()
	sp3.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v3.add_child(sp3)

	_compact_btn = _mk_btn("✦ Заглянуть в пуховку", 14, 220.0, 36.0)
	_compact_btn.pressed.connect(_on_compact_peek_pressed)
	v3.add_child(_compact_btn)

	# Bottom Hall Banner: Earned Crowned Otsi Head-Perch Epilogue Card
	_epilogue_card = _make_card_box(Color(0.98, 0.95, 0.87, 0.97), Color(0.76, 0.56, 0.24, 0.78))
	_epilogue_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_child(_epilogue_card)

	var ep_row := HBoxContainer.new()
	ep_row.alignment = BoxContainer.ALIGNMENT_CENTER
	ep_row.add_theme_constant_override("separation", 10)
	_epilogue_card.add_child(ep_row)

	var ep_text_col := VBoxContainer.new()
	ep_text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ep_text_col.add_theme_constant_override("separation", 2)
	ep_row.add_child(ep_text_col)

	_epilogue_title_lbl = _mk_lbl(
		"★ Эпилог: Королевские гости на голове Оци",
		14,
		Color(0.46, 0.24, 0.04),
		true
	)
	_epilogue_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ep_text_col.add_child(_epilogue_title_lbl)

	_epilogue_desc_lbl = _mk_lbl(
		"Тайный эпилог откроется после Золотой короны и любого финала визуальной новеллы",
		12,
		PopuhovoTheme.INK_MUTED
	)
	_epilogue_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ep_text_col.add_child(_epilogue_desc_lbl)

	var ep_actions := HBoxContainer.new()
	ep_actions.alignment = BoxContainer.ALIGNMENT_END
	ep_actions.add_theme_constant_override("separation", 6)
	ep_row.add_child(ep_actions)

	_epilogue_req_lbl = _mk_lbl("", 12, Color(0.46, 0.30, 0.16), true, HORIZONTAL_ALIGNMENT_RIGHT)
	ep_actions.add_child(_epilogue_req_lbl)

	_epilogue_play_vn_btn = PopuhovoTheme.make_button("★ Сыграть эпилог с Оци!", "", 13, Vector2(198.0, 36.0), 14, false)
	_epilogue_play_vn_btn.modulate = Color(1.08, 0.96, 0.62, 1.0)
	_epilogue_play_vn_btn.pressed.connect(_on_play_otsi_epilogue_vn_pressed)
	ep_actions.add_child(_epilogue_play_vn_btn)

	_epilogue_toggle_btn = PopuhovoTheme.make_button("★ Гости на голове: ВКЛ", "", 12, Vector2(174.0, 36.0), 12, false)
	_epilogue_toggle_btn.pressed.connect(_on_toggle_otsi_head_perch_pressed)
	ep_actions.add_child(_epilogue_toggle_btn)

	_epilogue_watch_btn = PopuhovoTheme.make_button("✦ Смотреть сцену эпилога", "", 12, Vector2(188.0, 36.0), 12, false)
	_epilogue_watch_btn.pressed.connect(_on_watch_otsi_epilogue_cutscene_pressed)
	ep_actions.add_child(_epilogue_watch_btn)

	_epilogue_replay_vn_btn = PopuhovoTheme.make_button("▶ Эпилог (эп. 11)", "", 12, Vector2(138.0, 36.0), 12, false)
	_epilogue_replay_vn_btn.pressed.connect(_on_play_otsi_epilogue_vn_pressed)
	ep_actions.add_child(_epilogue_replay_vn_btn)


func _build_tab_trepuhokos_and_mirror(parent: Control) -> void:
	var page := HBoxContainer.new()
	page.visible = false
	page.add_theme_constant_override("separation", 14)
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(page)
	_tab_pages.append(page)

	# --- TAB 1 label width safety ---
	var left := _make_card_box(Color(0.93, 0.97, 0.91, 0.96), Color(0.34, 0.50, 0.32, 0.65))
	left.custom_minimum_size = Vector2(450.0, 0.0)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_child(left)

	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 10)
	left.add_child(lv)
	lv.add_child(_mk_lbl("◆ «Трепухокос» (южные фрукты Оци)", 19, PopuhovoTheme.INK_DARK, true))

	var icons_row := HBoxContainer.new()
	icons_row.alignment = BoxContainer.ALIGNMENT_CENTER
	icons_row.add_theme_constant_override("separation", 16)
	lv.add_child(icons_row)

	var col_t := VBoxContainer.new()
	col_t.alignment = BoxContainer.ALIGNMENT_CENTER
	_trep_icon_main = _mk_icon_rect(ICON_TREPUHOKOS, 52.0)
	col_t.add_child(_trep_icon_main)
	col_t.add_child(_mk_lbl("Трепухокос", 12, PopuhovoTheme.INK_MUTED, true, HORIZONTAL_ALIGNMENT_CENTER))
	icons_row.add_child(col_t)

	var col_p := VBoxContainer.new()
	col_p.alignment = BoxContainer.ALIGNMENT_CENTER
	col_p.add_child(_mk_icon_rect(ICON_PEACH, 48.0))
	col_p.add_child(_mk_lbl("Персик ×2", 12, PopuhovoTheme.INK_MUTED, true, HORIZONTAL_ALIGNMENT_CENTER))
	icons_row.add_child(col_p)

	var col_w := VBoxContainer.new()
	col_w.alignment = BoxContainer.ALIGNMENT_CENTER
	col_w.add_child(_mk_icon_rect(ICON_COCONUT_WATER, 48.0))
	col_w.add_child(_mk_lbl("Водичка ×2", 12, PopuhovoTheme.INK_MUTED, true, HORIZONTAL_ALIGNMENT_CENTER))
	icons_row.add_child(col_w)

	_trep_desc_lbl = _mk_lbl(
		"Оци привёз с юга волосатый колючий шар и в панике решил, что это заснувший лесной трепух! Помоги отмыть и прочесать находку.",
		15,
		PopuhovoTheme.INK_MUTED
	)
	_trep_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_trep_desc_lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_trep_desc_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lv.add_child(_trep_desc_lbl)

	_trep_stage_lbl = _mk_lbl("Шаг 0 / 2: ждёт тёплой пены!", 15, Color(0.18, 0.44, 0.24), true, HORIZONTAL_ALIGNMENT_CENTER)
	_trep_stage_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lv.add_child(_trep_stage_lbl)

	_trep_btn = _mk_btn("✦ Намылить колючего «трепуха»", 15, 320.0, 44.0)
	_trep_btn.pressed.connect(_on_trepuhokos_wash_pressed)
	lv.add_child(_trep_btn)

	# Right: Otsi's Mirror Call to Popuhovo
	var right := _make_card_box(Color(0.95, 0.91, 0.97, 0.96), Color(0.46, 0.30, 0.56, 0.65))
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_child(right)

	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 7)
	right.add_child(rv)
	rv.add_child(_mk_lbl("✦ Зеркальце связи Оци", 18, PopuhovoTheme.INK_DARK, true))

	var m_desc := _mk_lbl(
		"Волшебное зеркальце соединяет замок прямо с площадью Попухово. Пора успокоить друзей — или узнать, не случился ли там переполох!",
		14,
		PopuhovoTheme.INK_MUTED
	)
	m_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rv.add_child(m_desc)

	_mirror_transcript_box = PanelContainer.new()
	var m_sb := StyleBoxFlat.new()
	m_sb.bg_color = Color(0.16, 0.11, 0.24, 0.96)
	m_sb.border_color = Color(0.84, 0.68, 0.34, 0.88)
	m_sb.set_border_width_all(2)
	m_sb.set_corner_radius_all(8)
	m_sb.set_content_margin_all(10)
	_mirror_transcript_box.add_theme_stylebox_override("panel", m_sb)
	_mirror_transcript_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rv.add_child(_mirror_transcript_box)

	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", 5)
	_mirror_transcript_box.add_child(mv)

	mv.add_child(_mk_lbl("✦ Прямая связь с Попухово:", 14, PopuhovoTheme.GOLD_ACCENT, true))
	var line1 := _mk_lbl("Снежинка: «Пи-пи! Королевского похитили вместе с пирожками!»", 14, Color(0.92, 0.96, 1.0))
	line1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mv.add_child(line1)
	var line2 := _mk_lbl("Лечебный попух: «Я с нервов... случайно съел пирог-вещдок...»", 14, Color(0.98, 0.88, 0.78))
	line2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mv.add_child(line2)
	var line3 := _mk_lbl("Хозяин Болот: «Так-так! Собирайте пироги, будет Пироговый суд!»", 14, Color(0.78, 0.98, 0.82))
	line3.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mv.add_child(line3)

	_mirror_spacer = Control.new()
	_mirror_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rv.add_child(_mirror_spacer)

	_mirror_status_lbl = _mk_lbl("Зеркальце пока спит — нажми кнопку вызова!", 14, Color(0.38, 0.20, 0.48), true, HORIZONTAL_ALIGNMENT_CENTER)
	_mirror_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rv.add_child(_mirror_status_lbl)

	_mirror_btn = _mk_btn("✦ Позвонить в Попухово", 15, 320.0, 44.0)
	_mirror_btn.pressed.connect(_on_mirror_call_pressed)
	rv.add_child(_mirror_btn)


func _build_tab_coffee_race(parent: Control) -> void:
	var page := VBoxContainer.new()
	page.visible = false
	page.add_theme_constant_override("separation", 6)
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(page)
	_tab_pages.append(page)

	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 12)
	page.add_child(top_bar)
	top_bar.add_child(_mk_lbl("★ Гонки под люстрой · Кофейный полёт", 19, PopuhovoTheme.INK_DARK, true))
	_race_score_lbl = _mk_lbl("Счёт: 0", 16, Color(0.56, 0.22, 0.14), true, HORIZONTAL_ALIGNMENT_RIGHT)
	_race_score_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(_race_score_lbl)
	_race_time_lbl = _mk_lbl("Время: 20.0с", 16, Color(0.24, 0.30, 0.50), true, HORIZONTAL_ALIGNMENT_RIGHT)
	top_bar.add_child(_race_time_lbl)

	var hint_lbl := _mk_lbl(
		"Управление: W/S, ↑/↓ или веди курсором мыши. Лови сахарные звёзды (+10), облетай подвески люстры (−5). Цель: 80+ очков!",
		13,
		PopuhovoTheme.INK_MUTED,
		false,
		HORIZONTAL_ALIGNMENT_CENTER
	)
	hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(hint_lbl)

	var frame := PanelContainer.new()
	var f_sb := StyleBoxFlat.new()
	f_sb.bg_color = Color(0.18, 0.05, 0.09, 1.0)
	f_sb.border_color = Color(0.84, 0.64, 0.26, 0.92)
	f_sb.set_border_width_all(3)
	f_sb.set_corner_radius_all(8)
	f_sb.set_content_margin_all(2)
	frame.add_theme_stylebox_override("panel", f_sb)
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(frame)

	_race_canvas = ChandelierRaceCanvas.new()
	_race_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_race_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_race_canvas.score_changed.connect(_on_race_score_changed)
	_race_canvas.race_finished.connect(_on_race_finished)
	frame.add_child(_race_canvas)

	var bottom_row := HBoxContainer.new()
	bottom_row.add_theme_constant_override("separation", 12)
	page.add_child(bottom_row)

	_race_best_lbl = _mk_lbl("Рекорд: 0 · Побед: 0", 15, PopuhovoTheme.INK_DARK, true)
	bottom_row.add_child(_race_best_lbl)

	_race_result_lbl = _mk_lbl("Награда за 1-ю победу: лента Оци + тёплый пирог!", 13, Color(0.46, 0.22, 0.14), true, HORIZONTAL_ALIGNMENT_CENTER)
	_race_result_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_race_result_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bottom_row.add_child(_race_result_lbl)

	_race_start_btn = _mk_btn("▶ Старт гонки!", 14, 206.0, 40.0)
	_race_start_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_race_start_btn.pressed.connect(_on_start_race_pressed)
	bottom_row.add_child(_race_start_btn)


func _build_tab_stories_and_trial(parent: Control) -> void:
	var page := HBoxContainer.new()
	page.visible = false
	page.add_theme_constant_override("separation", 12)
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(page)
	_tab_pages.append(page)

	# Left column: 4 fairytale cards + parchment reader
	var left_col := VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.size_flags_stretch_ratio = 1.15
	left_col.add_theme_constant_override("separation", 8)
	page.add_child(left_col)

	var s_hdr := HBoxContainer.new()
	left_col.add_child(s_hdr)
	s_hdr.add_child(_mk_lbl("◆ Книжная полка Ларна", 18, PopuhovoTheme.INK_DARK, true))
	_story_progress_lbl = _mk_lbl("Прочитано: 0 / %d" % LARN_STORIES.size(), 14, Color(0.28, 0.22, 0.48), true, HORIZONTAL_ALIGNMENT_RIGHT)
	_story_progress_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s_hdr.add_child(_story_progress_lbl)

	if not LARN_STORIES.is_empty():
		var feat: Dictionary = LARN_STORIES[0]
		var feat_id := str(feat["id"])
		var fb := _mk_btn("◆ %s · %s" % [str(feat["tag"]), str(feat["title"])], 13, 448.0, 44.0)
		fb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fb.pressed.connect(func() -> void: _on_story_clicked(feat_id))
		left_col.add_child(fb)
		_story_btns[feat_id] = fb

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	left_col.add_child(grid)

	for s_idx in range(1, LARN_STORIES.size()):
		var entry: Dictionary = LARN_STORIES[s_idx]
		var sid := str(entry["id"])
		var b := _mk_btn("%s\n%s" % [str(entry["tag"]), str(entry["title"])], 13, 224.0, 56.0)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func() -> void: _on_story_clicked(sid))
		grid.add_child(b)
		_story_btns[sid] = b

	var reader := _make_card_box(Color(0.99, 0.96, 0.88, 0.98), Color(0.46, 0.34, 0.52, 0.62))
	reader.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_col.add_child(reader)

	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 6)
	reader.add_child(rv)
	_story_reader_title = _mk_lbl("Выбери сказку с полки Ларна", 16, Color(0.28, 0.16, 0.42), true)
	rv.add_child(_story_reader_title)
	_story_reader_body = _mk_lbl(
		"Ларн собрал истории о Попухово в толстый кожаный том. Нажми на любую карточку выше, чтобы открыть главу (+10 пушистости, +1♥ к Ларну и +2% Короны за каждую сказку).",
		14,
		PopuhovoTheme.INK_MUTED
	)
	_story_reader_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_story_reader_body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_story_reader_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rv.add_child(_story_reader_body)

	# Right column: Frost recharge artifact + Pie Trial finale inside ScrollContainer
	var right_scroll := ScrollContainer.new()
	right_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_scroll.size_flags_stretch_ratio = 1.0
	right_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	page.add_child(right_scroll)

	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 8)
	PopuhovoTheme.add_scroll_child(right_scroll, right_col, 10)

	# Frost recharge card
	var frost_card := _make_card_box(Color(0.90, 0.95, 0.99, 0.96), Color(0.30, 0.48, 0.68, 0.68))
	right_col.add_child(frost_card)
	var fv := VBoxContainer.new()
	fv.add_theme_constant_override("separation", 5)
	frost_card.add_child(fv)
	fv.add_child(_mk_lbl("❄ Артефакт подзарядки холодом", 16, Color(0.14, 0.28, 0.44), true))
	var f_desc := _mk_lbl("Дракон Ларн бережёт северный кристалл: он мгновенно освежает шёрстку, даёт +20 пуш. и восстанавливает энергию до 100%!", 13, PopuhovoTheme.INK_MUTED)
	f_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fv.add_child(f_desc)
	_frost_status_lbl = _mk_lbl("Кристалл мерцает мягким инеем", 13, Color(0.18, 0.40, 0.56), true)
	_frost_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fv.add_child(_frost_status_lbl)
	_frost_btn = _mk_btn("❄ Подзарядиться холодом", 14, 280.0, 40.0)
	_frost_btn.pressed.connect(_on_frost_recharge_pressed)
	fv.add_child(_frost_btn)

	# Pie Trial finale card
	var trial_card := _make_card_box(Color(0.99, 0.94, 0.86, 0.98), Color(0.72, 0.40, 0.22, 0.78))
	right_col.add_child(trial_card)

	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 6)
	trial_card.add_child(tv)
	tv.add_child(_mk_lbl("◆ Пироговый суд Хозяина Болот", 16, PopuhovoTheme.INK_DARK, true))

	_trial_check_lbl = _mk_lbl("Трепухокос отмыт: ✗ · Звонок по зеркальцу: ✗", 13, PopuhovoTheme.INK_MUTED, true)
	_trial_check_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tv.add_child(_trial_check_lbl)

	_trial_status_lbl = _mk_lbl(
		"Когда тайна кокоса раскрыта и Попухово на связи, Хозяин Болот вынесет справедливый приговор — с пирогами!",
		13,
		PopuhovoTheme.INK_MUTED
	)
	_trial_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tv.add_child(_trial_status_lbl)

	_trial_banner_box = PanelContainer.new()
	var tb_sb := StyleBoxFlat.new()
	tb_sb.bg_color = Color(0.94, 0.98, 0.88, 0.96)
	tb_sb.border_color = Color(0.36, 0.60, 0.28, 0.82)
	tb_sb.set_border_width_all(2)
	tb_sb.set_corner_radius_all(6)
	tb_sb.set_content_margin_all(7)
	_trial_banner_box.add_theme_stylebox_override("panel", tb_sb)
	_trial_banner_box.visible = false
	tv.add_child(_trial_banner_box)
	var b_lbl := _mk_lbl("★ Вердикт: невиновны! Оци танцует победный танец и раздаёт ягодные пироги (+3 шт. и аура «Искры Ларна»!)", 13, Color(0.18, 0.42, 0.16), true)
	b_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_trial_banner_box.add_child(b_lbl)

	_trial_btn = _mk_btn("◆ Провести Пироговый суд", 14, 280.0, 40.0)
	_trial_btn.pressed.connect(_on_pie_trial_pressed)
	tv.add_child(_trial_btn)

	_play_btn = _mk_btn("♪ Посмотреть спектакль в 4 актах", 13, 304.0, 40.0)
	_play_btn.pressed.connect(_on_watch_play_pressed)
	tv.add_child(_play_btn)


func _sync_modal_scale() -> void:
	if _panel == null or not is_inside_tree():
		return
	var vp := get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	_panel.reset_size()
	var s := clampf(minf((vp.x - 28.0) / BASE_W, (vp.y - 20.0) / BASE_H), 0.50, 1.0)
	_panel.size = Vector2(BASE_W, BASE_H)
	_panel.pivot_offset = Vector2(BASE_W, BASE_H) * 0.5
	_panel.scale = Vector2(s, s)
	_panel.position = (vp - Vector2(BASE_W, BASE_H)) * 0.5


func open_modal(tab_idx: int = 0) -> void:
	visible = true
	if _coronation_banner != null:
		_coronation_banner.visible = FluffSystem.is_coronated()
	if _coronation_banner_lbl != null:
		_coronation_banner_lbl.text = DataRegistry.loc("CASTLE_CORONATION_BANNER")
	select_tab(clampi(tab_idx, 0, TAB_TITLES.size() - 1))
	PopuhovoTheme.sync_modal_lock(get_parent())
	EventBus.ui_modal_changed.emit(true)


func close_modal() -> void:
	if not visible:
		return
	visible = false
	if _race_canvas != null:
		_race_canvas.stop_race()
	PopuhovoTheme.sync_modal_lock(get_parent())


func _on_coronation_state_changed(_is_coronated: bool) -> void:
	_refresh_coronation_state()


func _on_vn_ending_unlocked(_ending_id: String) -> void:
	_refresh_epilogue_state()


func _refresh_epilogue_state() -> void:
	_apply_otsi_epilogue_portrait_override(_current_otsi_key)
	if visible:
		_refresh_all()
		_sync_modal_scale()


func _apply_otsi_epilogue_portrait_override(otsi_key: String) -> void:
	if _portrait_otsi == null:
		return
	_portrait_otsi.set_species(otsi_key)
	if not (FluffSystem.otsi_head_epilogue_done and OtsiNpc.head_perch_display_enabled):
		return
	var base_key: String = otsi_key if otsi_key.begins_with("otsi") else "otsi"
	var idle_p: String = "res://assets/original/ui/portrait_%s_crowned.png" % base_key
	if not ResourceLoader.exists(idle_p):
		idle_p = "res://assets/original/ui/portrait_otsi_crowned.png"
	if not ResourceLoader.exists(idle_p):
		return
	var prefix: String = idle_p.trim_suffix(".png")
	var blink_p: String = "%s_blink.png" % prefix
	var talk_p: String = "%s_talk.png" % prefix
	var idle_tex: Texture2D = load(idle_p) as Texture2D
	if idle_tex == null:
		return
	_portrait_otsi._tex_idle = idle_tex
	_portrait_otsi._tex_blink = (load(blink_p) as Texture2D) if ResourceLoader.exists(blink_p) else idle_tex
	_portrait_otsi._tex_talk = (load(talk_p) as Texture2D) if ResourceLoader.exists(talk_p) else idle_tex
	if _portrait_otsi._tex != null:
		_portrait_otsi._tex.texture = idle_tex


func _refresh_coronation_state() -> void:
	var crowned := FluffSystem.is_coronated()
	if _coronation_banner != null:
		_coronation_banner.visible = crowned
	if _coronation_banner_lbl != null:
		_coronation_banner_lbl.text = DataRegistry.loc("CASTLE_CORONATION_BANNER")
	if _portrait_otsi != null:
		_apply_otsi_epilogue_portrait_override(_current_otsi_key)
	if _portrait_larn != null:
		_portrait_larn.set_species(_current_larn_key)
	if visible:
		_sync_portraits_for_tab()
		_refresh_all()
		_sync_modal_scale()


func _set_expressions(larn_key: String, otsi_key: String, mood_txt: String, react: bool = false) -> void:
	_current_larn_key = larn_key
	_current_otsi_key = otsi_key
	if _portrait_larn != null:
		_portrait_larn.set_species(larn_key)
		if react:
			_portrait_larn.trigger_react(0.75)
	if _portrait_otsi != null:
		_apply_otsi_epilogue_portrait_override(otsi_key)
		if react:
			_portrait_otsi.trigger_react(0.75)
	if _mood_label != null and not mood_txt.is_empty():
		_mood_label.text = mood_txt


func _sync_portraits_for_tab() -> void:
	var crowned := FluffSystem.is_coronated()
	match _active_tab:
		0:
			if crowned:
				_set_expressions("larn_happy", "otsi_pie", "★ Настроение: празднуем Золотую Корону — свежий ягодный пирог и прогулка на косе!")
			else:
				_set_expressions("larn", "otsi_pie", "Настроение: свежие пироги и прогулка на косе!")
		1:
			if FluffSystem.has_arc_flag("arc6_trepuhokos_done") and FluffSystem.has_arc_flag("arc6_mirror_called"):
				var mood_1 := (
					"★ Настроение: Попухово празднует Золотую Корону и сладкий кокос!"
					if crowned
					else "Настроение: тайна кокоса раскрыта и Попухово на связи!"
				)
				_set_expressions("larn_happy", "otsi_happy", mood_1)
			else:
				var mood_1b := (
					"★ Настроение: даже в день Коронации Оци расследует загадку колючего фрукта!"
					if crowned
					else "Настроение: великое расследование колючего фрукта!"
				)
				_set_expressions("larn_amused", "otsi_dramatic", mood_1b)
		2:
			var mood_2 := (
				"★ Настроение: победные кофейные гонки под люстрой в честь Коронации!"
				if crowned
				else "Настроение: кофейные гонки под самой люстрой!"
			)
			_set_expressions("larn_amused", "otsi_happy", mood_2)
		3:
			if FluffSystem.castle_pie_trial_done:
				var mood_3 := (
					"★ Настроение: Пироговый суд и Коронация вписаны золотом в летопись Ларна!"
					if crowned
					else "Настроение: Пироговый суд завершён — праздник в замке!"
				)
				_set_expressions("larn_happy", "otsi_pie", mood_3)
			else:
				var mood_3b := (
					"★ Настроение: сказки у камина для Золотого Короля и Снежика!"
					if crowned
					else "Настроение: сказки у камина и подготовка к суду"
				)
				_set_expressions("larn_book", "otsi", mood_3b)


func select_tab(idx: int) -> void:
	if _race_canvas != null and idx != 2 and _race_canvas.running:
		_race_canvas.stop_race()
	_active_tab = clampi(idx, 0, _tab_pages.size() - 1)
	for i in range(_tab_pages.size()):
		_tab_pages[i].visible = (i == _active_tab)
		_tab_btns[i].modulate = Color(1.06, 0.96, 0.78, 1.0) if i == _active_tab else Color(0.84, 0.78, 0.74, 1.0)
	_sync_portraits_for_tab()
	_refresh_all()
	_sync_modal_scale()
	call_deferred("_sync_modal_scale")


func _refresh_all() -> void:
	if not is_inside_tree():
		return
	var larn_h := FluffSystem.get_villager_hearts("larn")
	var otsi_h := FluffSystem.get_villager_hearts("otsi")
	var crowned := FluffSystem.is_coronated()
	if _coronation_banner != null:
		_coronation_banner.visible = crowned
	if crowned:
		_hearts_label.text = "Ларн: %d/5 ♥ · Оци: %d/5 ♥ · ★ Золотая Корона (%d%%)" % [larn_h, otsi_h, FluffSystem.crown_progress]
	else:
		_hearts_label.text = "Ларн: %d/5 ♥ · Оци: %d/5 ♥ · Корона: %d%%" % [larn_h, otsi_h, FluffSystem.crown_progress]

	# Tab 0
	_braid_status_lbl.text = "Катаний на косе: %d" % FluffSystem.castle_braid_rides
	_pie_status_lbl.text = "Пушистость: %d%% · Сытость: %d%%%s" % [
		FluffSystem.fluffiness,
		int(round(FluffSystem.hunger)),
		(" · Съедено: %d" % _pie_tastings) if _pie_tastings > 0 else "",
	]
	_refresh_epilogue_card()

	# Tab 1
	var t_stage := FluffSystem.castle_trepuhokos_stage
	if t_stage <= 0:
		_trep_stage_lbl.text = "Шаг 0 / 2: ждёт тёплой пены!"
		_trep_btn.text = "✦ Намылить колючего «трепуха»"
		_trep_btn.disabled = false
	elif t_stage == 1:
		_trep_stage_lbl.text = "Шаг 1 / 2: всё в мыльной пене — пора расчесать!"
		_trep_desc_lbl.text = "Пузыри трещат, пахнет вовсе не болотом, а сладкой тропической свежестью! Неужели это не трепух?!"
		_trep_btn.text = "✦ Расчесать и ополоснуть!"
		_trep_btn.disabled = false
	else:
		_trep_stage_lbl.text = "✓ Тайна раскрыта: это вкусный кокос!"
		_trep_desc_lbl.text = "Вот так сюрприз! «Трепухокос» оказался сладким южным кокосом! Получено +2 Кокосовая водичка и +2 Южный персик."
		_trep_btn.text = "✓ Трепухокос отмыт"
		_trep_btn.disabled = true

	var m_called := FluffSystem.castle_mirror_called
	_mirror_transcript_box.visible = m_called
	if _mirror_spacer != null:
		_mirror_spacer.visible = not m_called
	if m_called:
		_mirror_status_lbl.text = "✓ Связь с Попухово установлена — все в курсе!"
		_mirror_btn.text = "✦ Перезвонить в Попухово"
	else:
		_mirror_status_lbl.text = "Зеркальце пока спит — нажми кнопку вызова!"
		_mirror_btn.text = "✦ Позвонить в Попухово"

	# Tab 2
	_race_best_lbl.text = "Рекорд: %d · Побед: %d" % [FluffSystem.castle_coffee_race_best, FluffSystem.castle_coffee_race_wins]
	if _race_canvas != null and not _race_canvas.running:
		_race_start_btn.disabled = false
		_race_start_btn.text = "▶ Ещё раз!" if FluffSystem.castle_coffee_race_best > 0 else "▶ Старт гонки!"

	# Tab 3: Stories
	var read_n := 0
	for entry in LARN_STORIES:
		var sid := str(entry["id"])
		var is_read := FluffSystem.castle_stories_read.has(sid)
		if is_read:
			read_n += 1
		if _story_btns.has(sid):
			var btn := _story_btns[sid] as Button
			var prefix := "✓ " if is_read else "◆ "
			btn.text = "%s%s\n%s" % [prefix, str(entry["tag"]), str(entry["title"])]
			if sid == _selected_story_id:
				btn.modulate = Color(1.06, 0.96, 0.78, 1.0)
			elif is_read:
				btn.modulate = Color(0.88, 0.98, 0.86, 1.0)
			else:
				btn.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_story_progress_lbl.text = "Прочитано: %d / %d" % [read_n, LARN_STORIES.size()]

	# Tab 3: Frost artifact
	if FluffSystem.castle_frost_recharged:
		_frost_status_lbl.text = "✓ Первая подзарядка получена (+3% Короны), можно освежаться снова!"
		_frost_btn.text = "❄ Освежиться снова"
	else:
		_frost_status_lbl.text = "Кристалл мерцает мягким инеем (+3% Короны в 1-й раз)"
		_frost_btn.text = "❄ Подзарядиться холодом"

	# Tab 3: Pie Trial
	var trep_ok := FluffSystem.has_arc_flag("arc6_trepuhokos_done") or FluffSystem.castle_trepuhokos_stage >= 2
	var mirror_ok := FluffSystem.has_arc_flag("arc6_mirror_called") or FluffSystem.castle_mirror_called
	_trial_check_lbl.text = "Трепухокос отмыт: %s · Звонок по зеркальцу: %s" % [
		"✓" if trep_ok else "✗",
		"✓" if mirror_ok else "✗",
	]
	if FluffSystem.castle_pie_trial_done:
		_trial_status_lbl.text = "✓ Суд прошёл под аплодисменты! Сюжет Главы VI завершён!"
		_trial_banner_box.visible = true
		_trial_btn.text = "✓ Пироговый суд завершён"
		_trial_btn.disabled = true
	else:
		_trial_banner_box.visible = false
		_trial_btn.text = "◆ Провести Пироговый суд"
		_trial_btn.disabled = not (trep_ok and mirror_ok)
	_play_btn.text = "♪ Пересмотреть спектакль (4 акта)" if FluffSystem.castle_play_watched else "♪ Посмотреть спектакль в 4 актах"


func _on_braid_ride_pressed() -> void:
	FluffSystem.perform_otsi_braid_ride()
	AudioSystem.play_chirp("otsi")
	_set_expressions("larn_amused", "otsi_happy", "В путь на мягкой косичке принца Оци!", true)
	close_modal()
	EventBus.otsi_braid_perch_requested.emit()


func _on_taste_pie_pressed() -> void:
	_pie_tastings += 1
	FluffSystem.change_fluffiness(18)
	FluffSystem.restore_hunger(25.0)
	AudioSystem.play_berry_pick()
	EventBus.toast_message.emit("Тёплый ягодный пирог Оци! (+18 пушистости, +25 сытости)")
	_set_expressions("larn_amused", "otsi_pie", "Хрустящая корочка! Оци счастлив, что тебе вкусно!", true)
	_refresh_all()


func _on_compact_peek_pressed() -> void:
	_compact_idx = (_compact_idx + 1) % COMPACT_QUIPS.size()
	_compact_text_lbl.text = COMPACT_QUIPS[_compact_idx]
	AudioSystem.play_page_turn()
	_set_expressions("larn_amused", "otsi_dramatic", "Оци краснеет, вспоминая жизнь в банке из-под варенья!", true)


func _on_trepuhokos_wash_pressed() -> void:
	var new_stage := FluffSystem.advance_trepuhokos_wash()
	if new_stage == 1:
		AudioSystem.play_wash_splash()
		_set_expressions("larn_amused", "otsi_dramatic", "Столько пены! Держи гребешок крепче!", true)
	else:
		AudioSystem.play_celebrate_chord()
		_set_expressions("larn_happy", "otsi_happy", "Это сладкий кокос! Ура! Трепухокос спасён!", true)
	_refresh_all()


func _on_mirror_call_pressed() -> void:
	var is_first := FluffSystem.perform_otsi_mirror_call()
	if is_first:
		AudioSystem.play_celebrate_chord()
	else:
		AudioSystem.play_chirp("snezhik")
	_set_expressions("larn_amused", "otsi_dramatic", "На связи Попухово — срочно готовьте пироги для суда!", true)
	_refresh_all()


func _on_start_race_pressed() -> void:
	if _race_canvas == null:
		return
	_race_start_btn.disabled = true
	_race_start_btn.text = "★ Полёт идёт..."
	_race_result_lbl.text = "Вперёд! Набери 80+ очков за 20 секунд!"
	AudioSystem.play_chirp("player_baby")
	_set_expressions("larn_amused", "otsi_happy", "Оци налил сладкий кофе — лети под люстрой!", true)
	_race_canvas.start_race()


func _on_race_score_changed(sc: int, t_left: float) -> void:
	_race_score_lbl.text = "Счёт: %d" % sc
	_race_time_lbl.text = "Время: %.1fс" % t_left


func _on_race_finished(sc: int, won: bool) -> void:
	var res := FluffSystem.record_coffee_race_result(sc, won)
	_race_start_btn.disabled = false
	_race_start_btn.text = "▶ Ещё раз!"
	if won:
		AudioSystem.play_celebrate_chord()
		if bool(res.get("first_win", false)):
			_race_result_lbl.text = "★ 1-я победа! Лента Оци открыта и +1 Ягодный пирог!"
		elif bool(res.get("new_best", false)):
			_race_result_lbl.text = "★ Новый рекорд (%d)! +1 Ягодный пирог!" % sc
		else:
			_race_result_lbl.text = "★ Победа (%d)! +1 Ягодный пирог!" % sc
		_set_expressions("larn_happy", "otsi_pie", "Браво! Самый быстрый кофейный попушок замка!", true)
	else:
		AudioSystem.play_ui_click()
		_race_result_lbl.text = "Счёт %d / %d — попробуй ещё кружок!" % [sc, RACE_TARGET_SCORE]
		_set_expressions("larn_amused", "otsi_happy", "Было весело! Почти дотянулся до 80 очков!", true)
	_refresh_all()


func _on_story_clicked(story_id: String) -> void:
	_selected_story_id = story_id
	for entry in LARN_STORIES:
		if str(entry["id"]) == story_id:
			_story_reader_title.text = "%s · %s" % [str(entry["tag"]), str(entry["title"])]
			_story_reader_body.text = str(entry["body"])
			break
	var is_new := FluffSystem.read_larn_story(story_id)
	AudioSystem.play_page_turn()
	if is_new:
		_set_expressions("larn_book", "otsi_happy", "Ларн доволен, что ты слушаешь его сказки!", true)
	else:
		_set_expressions("larn_book", "otsi", "Перечитываем любимую главу у камина")
	_refresh_all()


func _on_frost_recharge_pressed() -> void:
	FluffSystem.perform_frost_recharge()
	AudioSystem.play_celebrate_chord()
	_set_expressions("larn_happy", "otsi_happy", "Северный кристалл вернул свежесть и полную бодрость!", true)
	_refresh_all()


func _on_pie_trial_pressed() -> void:
	if FluffSystem.complete_pie_trial():
		AudioSystem.play_celebrate_chord()
		_set_expressions("larn_happy", "otsi_pie", "Оправданы! Ура! Пироги всем — и аура Искр Ларна твоя!", true)
	_refresh_all()


func _on_watch_play_pressed() -> void:
	close_modal()
	FluffSystem.mark_castle_play_watched()
	EventBus.dialogue_requested.emit("castle_play_4acts", null)


func _refresh_epilogue_card() -> void:
	if _epilogue_card == null:
		return
	var can_unlock: bool = FluffSystem.can_unlock_otsi_head_epilogue()
	var ep_done: bool = FluffSystem.otsi_head_epilogue_done
	var has_crown: bool = FluffSystem.is_gold_crown() or FluffSystem.is_coronated()
	var has_ending: bool = not FluffSystem.vn_unlocked_endings.is_empty()

	var sb := StyleBoxFlat.new()
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 7
	sb.content_margin_bottom = 7

	if ep_done:
		sb.bg_color = Color(0.94, 0.98, 0.88, 0.98)
		sb.border_color = Color(0.40, 0.66, 0.28, 0.92)
		_epilogue_title_lbl.text = "✓ Эпилог пройден · Королевский и Снежик гостят на голове у Оци!"
		_epilogue_title_lbl.add_theme_color_override("font_color", Color(0.16, 0.40, 0.14))
		_epilogue_desc_lbl.text = "Теперь можно включать и выключать королевских гостей на голове Оци, а также пересматривать сцену и беседу эпилога."
		_epilogue_req_lbl.visible = false
		_epilogue_play_vn_btn.visible = false
		_epilogue_toggle_btn.visible = true
		_epilogue_toggle_btn.text = "★ Гости на голове: ВКЛ" if OtsiNpc.head_perch_display_enabled else "★ Гости на голове: ВЫКЛ"
		_epilogue_toggle_btn.modulate = Color(0.94, 1.06, 0.92, 1.0) if OtsiNpc.head_perch_display_enabled else Color(0.92, 0.88, 0.84, 1.0)
		_epilogue_watch_btn.visible = true
		_epilogue_watch_btn.text = "✦ Сцена эпилога"
		_epilogue_watch_btn.custom_minimum_size = Vector2(142.0, 36.0)
		_epilogue_replay_vn_btn.visible = true
	elif can_unlock:
		sb.bg_color = Color(1.0, 0.96, 0.80, 0.98)
		sb.border_color = Color(0.88, 0.62, 0.14, 0.98)
		_epilogue_title_lbl.text = "★ Эпилог: Королевские гости на голове Оци"
		_epilogue_title_lbl.add_theme_color_override("font_color", Color(0.48, 0.24, 0.02))
		_epilogue_desc_lbl.text = "Сбылась заветная мечта Оци! Сыграй особый эпилог или посмотри иллюстрированную сцену."
		_epilogue_req_lbl.visible = false
		_epilogue_play_vn_btn.visible = true
		_epilogue_toggle_btn.visible = false
		_epilogue_watch_btn.visible = true
		_epilogue_watch_btn.text = "✦ Смотреть сцену эпилога"
		_epilogue_watch_btn.custom_minimum_size = Vector2(188.0, 36.0)
		_epilogue_replay_vn_btn.visible = false
	else:
		sb.bg_color = Color(0.96, 0.93, 0.87, 0.95)
		sb.border_color = Color(0.64, 0.52, 0.38, 0.72)
		_epilogue_title_lbl.text = "★ Эпилог: Королевские гости на голове Оци"
		_epilogue_title_lbl.add_theme_color_override("font_color", Color(0.40, 0.28, 0.18))
		_epilogue_desc_lbl.text = "Тайный эпилог откроется после Золотой короны и любого финала визуальной новеллы"
		_epilogue_req_lbl.visible = true
		_epilogue_req_lbl.text = "Корона: %s · Финал новеллы: %s" % ["✓" if has_crown else "○", "✓" if has_ending else "○"]
		_epilogue_play_vn_btn.visible = false
		_epilogue_toggle_btn.visible = false
		_epilogue_watch_btn.visible = false
		_epilogue_replay_vn_btn.visible = false

	_epilogue_card.add_theme_stylebox_override("panel", sb)


func _on_play_otsi_epilogue_vn_pressed() -> void:
	if not FluffSystem.can_unlock_otsi_head_epilogue() and not FluffSystem.otsi_head_epilogue_done:
		return
	AudioSystem.play_celebrate_chord()
	close_modal()
	EventBus.vn_episode_requested.emit("ep11_otsi_head_epilogue", null)


func _on_watch_otsi_epilogue_cutscene_pressed() -> void:
	if not FluffSystem.can_unlock_otsi_head_epilogue() and not FluffSystem.otsi_head_epilogue_done:
		return
	AudioSystem.play_celebrate_chord()
	close_modal()
	EventBus.story_cutscene_requested.emit("otsi_head_epilogue")


func _on_toggle_otsi_head_perch_pressed() -> void:
	if not FluffSystem.otsi_head_epilogue_done:
		return
	var next_enabled: bool = not OtsiNpc.head_perch_display_enabled
	OtsiNpc.set_head_perch_display_enabled(next_enabled, get_tree())
	AudioSystem.play_chirp("otsi" if next_enabled else "snezhik")
	_apply_otsi_epilogue_portrait_override(_current_otsi_key)
	if _portrait_otsi != null:
		_portrait_otsi.trigger_react(0.75)
	_refresh_epilogue_card()
	EventBus.toast_message.emit(
		"★ Королевский попушок и Снежинка снова устроились на голове у Оци!"
		if next_enabled
		else "★ Королевские гости ненадолго слетели с головы Оци — можно вернуть их в любой момент!"
	)
