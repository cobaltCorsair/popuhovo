class_name MischiefEventsOverlay
extends CanvasLayer

## «Озорные происшествия Попухово» — Cozy 16-bit interactive mischief-rescue overlay:
##   1. «Застрял в банке с вареньем!» (jam_jar): warm oil + gentle sweet-spot pull rescue.
##   2. «Кофейный переполох на люстре!» (coffee_chandelier): pendulum chandelier timing cushion catches.

const BASE_MODAL_SIZE := Vector2(900.0, 580.0)
const STAGE_CANVAS_SIZE := Vector2(528.0, 264.0)

const PATH_PARCHMENT_9SLICE := "res://assets/original/ui/ui_panel_parchment_9slice.png"
const PATH_WING_BANNER_BG := "res://assets/original/ui/museum_wing_banner_bg.png"
const PATH_BTN_GOLD_NORMAL := "res://assets/original/ui/museum_btn_gold_normal.png"
const PATH_BTN_GOLD_HOVER := "res://assets/original/ui/museum_btn_gold_hover.png"
const PATH_BTN_PARCH_NORMAL := "res://assets/original/ui/ui_btn_parchment_normal.png"
const PATH_BTN_PARCH_HOVER := "res://assets/original/ui/ui_btn_parchment_hover.png"
const PATH_CARD_WOOD := "res://assets/original/ui/ui_card_frame_wood.png"
const PATH_CARD_GOLD := "res://assets/original/ui/ui_card_frame_gold.png"
const PATH_ICON_CROWN := "res://assets/original/ui/icon_vital_crown_gold.png"
const PATH_ICON_TROPHY := "res://assets/original/icons/icon_star_trophy.png"
const PATH_ICON_BUTTON := "res://assets/original/icons/icon_rainbow_button.png"

const PATH_BG_JAM := "res://assets/original/ui/mischief_jam_jar_bg.png"
const PATH_BG_COFFEE := "res://assets/original/ui/mischief_coffee_chandelier_bg.png"
const PATH_SPRITE_STRAWBERRY := "res://assets/original/ui/turn3d/strawberry_popuh_front34.png"
const PATH_SPRITE_SOLAR := "res://assets/original/ui/turn3d/solar_popuh_front34.png"
const PATH_PROP_CHANDELIER := "res://assets/original/interior/prop_castle_chandelier.png"
const PATH_PROP_CUSHION := "res://assets/original/interior/furn_cat_cushion.png"

const EVENT_JAM := "jam_jar"
const EVENT_COFFEE := "coffee_chandelier"

const CATCH_GOAL := 3
const CATCH_NOTES: Array[float] = [587.33, 783.99, 1046.50]


# ==============================================================================
# CRISP LINEAR CYRILLIC SPEECH & INDICATOR TEXT OVERLAY FOR THE STAGE
# ==============================================================================
class MischiefStageTextLayer extends Control:
	var owner_stage: MischiefStageCanvas

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func _draw_plaque(rect: Rect2, fill_col: Color, border_col: Color, txt: String, fsz: int, text_col: Color) -> void:
		var bold_font: Font = PopuhovoTheme.get_bold_font()
		if bold_font == null:
			return
		var rx: float = floorf(rect.position.x)
		var ry: float = floorf(rect.position.y)
		var rw: float = floorf(rect.size.x)
		var rh: float = floorf(rect.size.y)
		var fa: float = clampf(fill_col.a, 0.0, 1.0)
		draw_rect(Rect2(rx, ry + 2.0, rw, rh), Color(0.05, 0.02, 0.01, 0.42 * fa))
		draw_rect(Rect2(rx, ry, rw, rh), fill_col)
		draw_rect(Rect2(rx, ry, rw, rh), Color(0.18, 0.09, 0.03, 0.96 * fa), false, 2.0)
		draw_rect(Rect2(rx + 2.0, ry + 2.0, maxf(2.0, rw - 4.0), maxf(2.0, rh - 4.0)), border_col, false, 1.5)
		var base_y: float = ry + rh * 0.5 + float(fsz) * 0.34
		var is_light_bg: bool = fill_col.get_luminance() > 0.55
		var shadow_col: Color = Color(1.0, 0.98, 0.90, 0.55 * text_col.a) if is_light_bg else Color(0.05, 0.02, 0.01, 0.90 * text_col.a)
		draw_string(bold_font, Vector2(rx + 7.0, base_y + 1.0), txt, HORIZONTAL_ALIGNMENT_CENTER, maxf(8.0, rw - 14.0), fsz, shadow_col)
		draw_string(bold_font, Vector2(rx + 6.0, base_y), txt, HORIZONTAL_ALIGNMENT_CENTER, maxf(8.0, rw - 14.0), fsz, text_col)

	func _draw() -> void:
		if owner_stage == null:
			return
		var w: float = size.x
		var h: float = size.y
		if w < 16.0 or h < 16.0:
			return

		var st: MischiefStageCanvas = owner_stage
		if st.active_event == EVENT_JAM:
			if not st.completed:
				var in_sweet: bool = st.is_jam_in_sweet_spot()
				var pill_col: Color = Color(0.10, 0.34, 0.16, 0.96) if in_sweet else Color(0.17, 0.09, 0.04, 0.94)
				var border_col: Color = Color("#94f7a4") if in_sweet else Color("#e4b34e")
				var pill_txt: String = "✦ Мягкий момент! Тяни! ✦" if in_sweet else "Лови зелёную зону «Мягкий момент»"
				var txt_col: Color = Color("#eeffee") if in_sweet else Color("#fff0be")
				_draw_plaque(Rect2((w - 284.0) * 0.5, 42.0, 284.0, 24.0), pill_col, border_col, pill_txt, 12, txt_col)
			else:
				_draw_plaque(Rect2((w - 264.0) * 0.5, 14.0, 264.0, 28.0), Color(0.14, 0.36, 0.14, 0.96), Color("#f6d160"), "★ ЧПОК! Малыш на свободе! ★", 13, Color("#fff8d6"))
		else:
			if not st.completed:
				var in_zone: bool = st.is_coffee_in_catch_zone() and st.coffee_anim_mode == "swing"
				var pill_col_c: Color = Color(0.36, 0.22, 0.04, 0.96) if in_zone else Color(0.17, 0.09, 0.04, 0.94)
				var border_col_c: Color = Color("#ffe578") if in_zone else Color("#e4b34e")
				var pill_txt_c: String = "✦ СЕЙЧАС! Лови в подушку! ✦" if in_zone else ("Мягких поимок: %d / %d" % [st.coffee_catches, CATCH_GOAL])
				var txt_col_c: Color = Color("#fffad4") if in_zone else Color("#fff0be")
				_draw_plaque(Rect2((w - 270.0) * 0.5, 12.0, 270.0, 26.0), pill_col_c, border_col_c, pill_txt_c, 12, txt_col_c)
			else:
				_draw_plaque(Rect2((w - 292.0) * 0.5, 14.0, 292.0, 28.0), Color(0.14, 0.36, 0.14, 0.96), Color("#f6d160"), "★ Кофейный вихрь утих! ★", 13, Color("#fff8d6"))

		# Floating comical/sweet speech bubble
		if st.bubble_timer > 0.0 and not st.bubble_text.is_empty():
			var alpha: float = clampf(minf(st.bubble_timer * 2.4, 1.0), 0.0, 1.0)
			var bold_font: Font = PopuhovoTheme.get_bold_font()
			var measured_w: float = float(st.bubble_text.length()) * 7.0 + 28.0
			if bold_font != null:
				measured_w = bold_font.get_string_size(st.bubble_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 28.0
			var bw: float = clampf(measured_w, 150.0, w - 28.0)
			var bh: float = 26.0
			var bx: float = clampf(st.bubble_anchor.x - bw * 0.5, 12.0, w - bw - 12.0)
			var by: float = clampf(st.bubble_anchor.y - (1.0 - alpha) * 8.0, 42.0, h - bh - 12.0)
			_draw_plaque(
				Rect2(bx, by, bw, bh),
				Color(0.99, 0.95, 0.86, 0.96 * alpha),
				Color(0.82, 0.58, 0.22, 0.96 * alpha),
				st.bubble_text,
				12,
				Color(0.18, 0.09, 0.04, alpha)
			)


# ==============================================================================
# INTERACTIVE 16-BIT PIXEL STAGE CANVAS FOR BOTH MISCHIEF EVENTS
# ==============================================================================
class MischiefStageCanvas extends Control:
	var active_event: String = EVENT_JAM
	var clock: float = 0.0
	var completed: bool = false

	# --- Jam Jar state ---
	var oil_level: float = 0.15
	var rescue_progress: float = 0.0
	var sweet_cursor: float = 0.5  # 0..1 oscillating indicator
	var sweet_phase: float = 0.0
	var jar_wobble: float = 0.0
	var jar_wobble_t: float = 0.0
	var pop_celebrate_t: float = 0.0

	# --- Coffee Chandelier state ---
	var coffee_catches: int = 0
	var swing_phase: float = 0.3
	var coffee_anim_mode: String = "swing"  # "swing", "catch_drop", "miss_bounce", "calm"
	var coffee_anim_t: float = 0.0
	var coffee_start_pos: Vector2 = Vector2.ZERO
	var cushion_squish: float = 0.0

	# --- Shared VFX & speech ---
	var particles: Array[Dictionary] = []
	var bubble_text: String = ""
	var bubble_timer: float = 0.0
	var bubble_anchor: Vector2 = Vector2(264.0, 80.0)

	# --- Textures ---
	var tex_bg_jam: Texture2D
	var tex_bg_coffee: Texture2D
	var tex_strawberry: Texture2D
	var tex_solar: Texture2D
	var tex_chandelier: Texture2D
	var tex_cushion: Texture2D

	var bg_rect: TextureRect
	var _text_layer: MischiefStageTextLayer

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		custom_minimum_size = STAGE_CANVAS_SIZE
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_PASS

	func _ready() -> void:
		_text_layer = MischiefStageTextLayer.new()
		_text_layer.owner_stage = self
		add_child(_text_layer)
		_sync_bg_rect()

	func _sync_bg_rect() -> void:
		if bg_rect != null:
			bg_rect.texture = tex_bg_jam if active_event == EVENT_JAM else tex_bg_coffee

	func _get_cover_rect(tex: Texture2D, w: float, h: float) -> Rect2:
		if tex == null or w <= 0.0 or h <= 0.0:
			return Rect2(0.0, 0.0, w, h)
		var tw: float = maxf(1.0, float(tex.get_width()))
		var th: float = maxf(1.0, float(tex.get_height()))
		var scale_f: float = maxf(w / tw, h / th)
		var dw: float = tw * scale_f
		var dh: float = th * scale_f
		return Rect2((w - dw) * 0.5, (h - dh) * 0.5, dw, dh)

	func reset_event(event_id: String) -> void:
		active_event = event_id
		completed = false
		particles.clear()
		bubble_text = ""
		bubble_timer = 0.0
		_sync_bg_rect()

		# Jam jar reset
		oil_level = 0.15
		rescue_progress = 0.0
		sweet_phase = 0.0
		sweet_cursor = 0.5
		jar_wobble = 0.0
		jar_wobble_t = 0.0
		pop_celebrate_t = 0.0

		# Coffee chandelier reset
		coffee_catches = 0
		swing_phase = 0.45
		coffee_anim_mode = "swing"
		coffee_anim_t = 0.0
		cushion_squish = 0.0

		if active_event == EVENT_JAM:
			show_bubble("Пии-мух! Малина вкусная, но банка узкая!", Vector2(size.x * 0.5, 76.0), 2.8)
		else:
			show_bubble("ВЖУХ! Эспрессо окрыляет! Не поймаешь!", Vector2(size.x * 0.5, 44.0), 2.8)
		queue_redraw()
		if _text_layer != null:
			_text_layer.queue_redraw()

	func show_bubble(txt: String, anchor: Vector2, dur: float = 2.1) -> void:
		bubble_text = txt
		bubble_anchor = anchor
		bubble_timer = dur

	func get_sweet_half_width() -> float:
		# Oiling the jam rim generously widens the soft pull sweet-spot!
		return 0.13 + oil_level * 0.09

	func is_jam_in_sweet_spot() -> bool:
		return absf(sweet_cursor - 0.5) <= get_sweet_half_width()

	func get_chandelier_pos() -> Vector2:
		var w: float = maxf(size.x, STAGE_CANVAS_SIZE.x)
		var h: float = maxf(size.y, STAGE_CANVAS_SIZE.y)
		var pivot := Vector2(w * 0.5, 10.0)
		var max_ang: float = 0.72 + float(coffee_catches) * 0.06
		var ang: float = sin(swing_phase) * max_ang
		var rope_len: float = h * 0.37
		return pivot + Vector2(sin(ang) * rope_len, cos(ang) * rope_len)

	func get_chandelier_angle() -> float:
		var max_ang: float = 0.72 + float(coffee_catches) * 0.06
		return sin(swing_phase) * max_ang

	func get_cushion_pos() -> Vector2:
		var w: float = maxf(size.x, STAGE_CANVAS_SIZE.x)
		var h: float = maxf(size.y, STAGE_CANVAS_SIZE.y)
		return Vector2(w * 0.5, h * 0.82)

	func get_catch_zone_half_w() -> float:
		return 64.0

	func is_coffee_in_catch_zone() -> bool:
		var w: float = maxf(size.x, STAGE_CANVAS_SIZE.x)
		var ch_pos: Vector2 = get_chandelier_pos()
		return absf(ch_pos.x - w * 0.5) <= get_catch_zone_half_w()

	func spawn_burst(origin: Vector2, count: int, kind: String, palette: Array[Color]) -> void:
		for i in range(count):
			var ang: float = (TAU * float(i) / maxf(1.0, float(count))) + randf_range(-0.35, 0.35)
			var spd: float = randf_range(38.0, 128.0)
			var col: Color = palette[i % palette.size()]
			particles.append({
				"pos": origin + Vector2(randf_range(-10.0, 10.0), randf_range(-8.0, 8.0)),
				"vel": Vector2(cos(ang) * spd, sin(ang) * spd - randf_range(18.0, 56.0)),
				"life": randf_range(0.55, 1.25),
				"max_life": 1.0,
				"size": randf_range(3.0, 6.0),
				"col": col,
				"kind": kind,
			})
			var last_idx: int = particles.size() - 1
			particles[last_idx]["max_life"] = particles[last_idx]["life"]

	func spawn_oil_drops() -> void:
		var w: float = maxf(size.x, STAGE_CANVAS_SIZE.x)
		var h: float = maxf(size.y, STAGE_CANVAS_SIZE.y)
		var neck := Vector2(w * 0.5, h * 0.52)
		for i in range(10):
			particles.append({
				"pos": neck + Vector2(randf_range(-28.0, 28.0), randf_range(-34.0, -14.0)),
				"vel": Vector2(randf_range(-16.0, 16.0), randf_range(38.0, 88.0)),
				"life": randf_range(0.45, 0.78),
				"max_life": 0.75,
				"size": randf_range(3.0, 5.0),
				"col": Color("#ffd859") if (i % 2 == 0) else Color("#ffae33"),
				"kind": "drop",
			})

	func step_sim(delta: float) -> void:
		clock += delta
		if bubble_timer > 0.0:
			bubble_timer = maxf(0.0, bubble_timer - delta)
		if jar_wobble > 0.0:
			jar_wobble = maxf(0.0, jar_wobble - delta * 2.2)
			jar_wobble_t += delta * 24.0
		if cushion_squish > 0.0:
			cushion_squish = maxf(0.0, cushion_squish - delta * 3.0)

		if active_event == EVENT_JAM:
			if not completed:
				var speed: float = 2.05 + rescue_progress * 0.55
				sweet_phase += delta * speed
				sweet_cursor = 0.5 + 0.45 * sin(sweet_phase)
				oil_level = maxf(0.08, oil_level - delta * 0.022)
			else:
				pop_celebrate_t += delta
				if randf() < delta * 6.0:
					var w: float = maxf(size.x, STAGE_CANVAS_SIZE.x)
					var h: float = maxf(size.y, STAGE_CANVAS_SIZE.y)
					spawn_burst(Vector2(w * 0.5 + randf_range(-60.0, 60.0), h * 0.42), 1, "spark", [Color("#ffe378"), Color("#ff98ba"), Color("#ffffff")])
		else:
			if not completed:
				var swing_spd: float = 2.25 + float(coffee_catches) * 0.42
				swing_phase += delta * swing_spd
				if coffee_anim_mode == "swing":
					# Buzzing coffee sparks around the hyperactive chandelier popushok
					if randf() < delta * 9.0:
						var ch_p: Vector2 = get_chandelier_pos()
						particles.append({
							"pos": ch_p + Vector2(randf_range(-24.0, 24.0), randf_range(-10.0, 22.0)),
							"vel": Vector2(randf_range(-34.0, 34.0), randf_range(-42.0, -8.0)),
							"life": 0.45,
							"max_life": 0.45,
							"size": 3.0,
							"col": Color("#ffe268") if randf() > 0.35 else Color("#ffa63b"),
							"kind": "spark",
						})
				elif coffee_anim_mode == "catch_drop":
					coffee_anim_t += delta * 1.65
					if coffee_anim_t >= 1.0:
						coffee_anim_t = 0.0
						cushion_squish = 1.0
						if coffee_catches >= CATCH_GOAL:
							coffee_anim_mode = "calm"
							completed = true
						else:
							coffee_anim_mode = "swing"
				elif coffee_anim_mode == "miss_bounce":
					coffee_anim_t += delta * 2.4
					if coffee_anim_t >= 1.0:
						coffee_anim_t = 0.0
						coffee_anim_mode = "swing"
			else:
				# Gentle gentle sway of empty chandelier & cozy floating hearts on pillow
				swing_phase += delta * 0.75
				if randf() < delta * 4.0:
					var cpos: Vector2 = get_cushion_pos()
					spawn_burst(cpos + Vector2(randf_range(-26.0, 26.0), -26.0), 1, "heart", [Color("#ff8db4"), Color("#ffe078"), Color("#c8f5c4")])

		# Update particles
		for idx in range(particles.size() - 1, -1, -1):
			var p: Dictionary = particles[idx]
			var life: float = float(p.get("life", 0.0)) - delta
			if life <= 0.0:
				particles.remove_at(idx)
				continue
			p["life"] = life
			var vel: Vector2 = p.get("vel", Vector2.ZERO) as Vector2
			var kind: String = str(p.get("kind", "spark"))
			if kind == "drop":
				vel.y += 140.0 * delta
			elif kind == "heart":
				vel.y -= 18.0 * delta
				vel.x *= 0.96
			elif kind == "puff":
				vel *= 0.92
			else:
				vel.y += 72.0 * delta
			p["vel"] = vel
			p["pos"] = (p.get("pos", Vector2.ZERO) as Vector2) + vel * delta

		queue_redraw()
		if _text_layer != null:
			_text_layer.queue_redraw()

	func _draw_pixel_heart(center: Vector2, s: float, col: Color) -> void:
		var cx: float = floorf(center.x)
		var cy: float = floorf(center.y)
		var u: float = maxf(1.0, floorf(s * 0.4))
		draw_rect(Rect2(cx - 2.0 * u, cy - 2.0 * u, 2.0 * u, 2.0 * u), col)
		draw_rect(Rect2(cx + 1.0 * u, cy - 2.0 * u, 2.0 * u, 2.0 * u), col)
		draw_rect(Rect2(cx - 3.0 * u, cy - 1.0 * u, 7.0 * u, 2.0 * u), col)
		draw_rect(Rect2(cx - 2.0 * u, cy + 1.0 * u, 5.0 * u, 1.0 * u), col)
		draw_rect(Rect2(cx - 1.0 * u, cy + 2.0 * u, 3.0 * u, 1.0 * u), col)
		draw_rect(Rect2(cx, cy + 3.0 * u, 1.0 * u, 1.0 * u), col)

	func _draw_sparkle(center: Vector2, r: float, col: Color) -> void:
		var cx: float = floorf(center.x)
		var cy: float = floorf(center.y)
		var rad: float = maxf(2.0, floorf(r))
		draw_rect(Rect2(cx - 1.0, cy - rad, 2.0, rad * 2.0 + 1.0), col)
		draw_rect(Rect2(cx - rad, cy - 1.0, rad * 2.0 + 1.0, 2.0), col)
		draw_rect(Rect2(cx - 1.0, cy - 1.0, 2.0, 2.0), Color(1.0, 1.0, 1.0, col.a))

	func _draw_ellipse_fill(center: Vector2, rx: float, ry: float, col: Color) -> void:
		var iy: int = int(ceilf(ry))
		for dy in range(-iy, iy + 1):
			var ratio: float = float(dy) / maxf(1.0, ry)
			var inside: float = maxf(0.0, 1.0 - ratio * ratio)
			var hw: float = floorf(rx * sqrt(inside))
			if hw >= 1.0:
				draw_rect(Rect2(floorf(center.x - hw), floorf(center.y + float(dy)), hw * 2.0, 1.0), col)

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w < 16.0 or h < 16.0:
			return

		if active_event == EVENT_JAM:
			_draw_jam_scene(w, h)
		else:
			_draw_coffee_scene(w, h)

		# Particles on top of scene
		for p: Dictionary in particles:
			var life: float = float(p.get("life", 0.0))
			var ml: float = maxf(0.05, float(p.get("max_life", 1.0)))
			var a: float = clampf(life / ml, 0.0, 1.0)
			var c: Color = p.get("col", Color.WHITE) as Color
			var col := Color(c.r, c.g, c.b, c.a * a)
			var pos: Vector2 = p.get("pos", Vector2.ZERO) as Vector2
			var sz: float = float(p.get("size", 4.0))
			var kind: String = str(p.get("kind", "spark"))
			if kind == "heart":
				_draw_pixel_heart(pos, sz * 1.2, col)
			elif kind == "puff":
				_draw_ellipse_fill(pos, sz * 1.4, sz * 1.1, col)
			elif kind == "drop":
				draw_rect(Rect2(floorf(pos.x - sz * 0.5), floorf(pos.y - sz * 0.7), sz, sz * 1.3), col)
			else:
				_draw_sparkle(pos, sz, col)

		# Crisp inner walnut-gold bezel
		draw_rect(Rect2(1.0, 1.0, w - 2.0, h - 2.0), Color("#3b2010"), false, 3.0)
		draw_rect(Rect2(3.5, 3.5, w - 7.0, h - 7.0), Color("#d4a444", 0.72), false, 1.5)

	func _draw_jam_scene(w: float, h: float) -> void:
		# Background rendered via LINEAR TextureRect behind stage (fallback draw if standalone)
		if bg_rect == null:
			if tex_bg_jam != null:
				draw_texture_rect(tex_bg_jam, _get_cover_rect(tex_bg_jam, w, h), false)
			else:
				draw_rect(Rect2(0.0, 0.0, w, h), Color("#2d180c"))
		elif tex_bg_jam == null:
			draw_rect(Rect2(0.0, 0.0, w, h), Color("#2d180c"))

		# Subtle cozy hearth glow pulse aligned right over the brick stove flames
		var fire_pulse: float = 0.5 + 0.5 * sin(clock * 6.5)
		_draw_ellipse_fill(Vector2(w * 0.831, h * 0.861), 13.0 + fire_pulse * 4.0, 9.0 + fire_pulse * 2.0, Color(1.0, 0.65, 0.22, 0.16 + fire_pulse * 0.08))

		# Jar geometry centered right on the oval braided rug
		var cx: float = w * 0.50
		var jar_base_y: float = h * 0.885
		var wobble_dx: float = sin(jar_wobble_t) * 7.5 * jar_wobble
		var jx: float = cx + wobble_dx
		var jar_w: float = 96.0
		var jar_h: float = 104.0
		var jar_top_y: float = jar_base_y - jar_h
		var neck_w: float = 70.0
		var neck_y: float = jar_top_y - 12.0

		# Soft grounded shadow on the braided rug
		_draw_ellipse_fill(Vector2(jx, jar_base_y + 3.0), 52.0, 10.0, Color(0.16, 0.05, 0.04, 0.30))

		# Back wall of glass jar
		draw_rect(Rect2(jx - jar_w * 0.5, jar_top_y + 10.0, jar_w, jar_h - 14.0), Color(0.76, 0.90, 0.96, 0.38))
		draw_rect(Rect2(jx - neck_w * 0.5, neck_y, neck_w, 16.0), Color(0.78, 0.92, 0.98, 0.42))

		# Rich raspberry-berry jam pool inside bottom half of jar
		var jam_h: float = 48.0
		draw_rect(Rect2(jx - jar_w * 0.5 + 5.0, jar_base_y - jam_h, jar_w - 10.0, jam_h - 5.0), Color(0.74, 0.11, 0.28, 0.84))
		draw_rect(Rect2(jx - jar_w * 0.5 + 8.0, jar_base_y - jam_h, jar_w - 16.0, 8.0), Color(0.92, 0.28, 0.46, 0.78))
		# Berry seeds inside jam
		for s_off: Vector2 in [Vector2(-24.0, -18.0), Vector2(-6.0, -30.0), Vector2(18.0, -22.0), Vector2(28.0, -12.0), Vector2(-14.0, -10.0)]:
			draw_rect(Rect2(jx + s_off.x, jar_base_y + s_off.y, 3.0, 2.0), Color(0.98, 0.72, 0.78, 0.78))

		# Chubby Strawberry Popushok adorably wedged inside (or cheerfully popped out!)
		if tex_strawberry != null:
			var spr_w: float = 82.0
			var spr_h: float = 70.0
			var wiggle_x: float = sin(clock * 6.8) * (2.6 if not completed else 0.0)
			var wiggle_y: float = absf(sin(clock * 5.2)) * 2.5
			var pop_lift: float = rescue_progress * 44.0
			if completed:
				var hop: float = absf(sin(pop_celebrate_t * 5.4)) * 18.0
				var spr_x: float = cx + 78.0 - spr_w * 0.5
				var spr_y: float = jar_base_y - spr_h - hop
				_draw_ellipse_fill(Vector2(cx + 78.0, jar_base_y + 2.0), 30.0, 7.0, Color(0.18, 0.07, 0.06, 0.30))
				draw_texture_rect(tex_strawberry, Rect2(floorf(spr_x), floorf(spr_y), spr_w, spr_h), false)
				# Cute raspberry smudge on nose!
				draw_rect(Rect2(floorf(cx + 76.0), floorf(spr_y + 34.0), 5.0, 4.0), Color("#d92b5a"))
			else:
				var spr_x: float = jx + wiggle_x - spr_w * 0.5
				var spr_y: float = jar_top_y + 12.0 - pop_lift - wiggle_y
				draw_texture_rect(tex_strawberry, Rect2(floorf(spr_x), floorf(spr_y), spr_w, spr_h), false)
				# Sticky raspberry glaze droplets on cheeks & rim
				draw_rect(Rect2(floorf(jx - 18.0 + wiggle_x), floorf(spr_y + 42.0), 6.0, 4.0), Color("#d62858", 0.90))
				draw_rect(Rect2(floorf(jx + 12.0 + wiggle_x), floorf(spr_y + 44.0), 7.0, 4.0), Color("#e63d6a", 0.90))
				# Cute wiggling paws poking near the glass neck!
				var paw_bob: float = sin(clock * 9.5) * 3.0
				_draw_ellipse_fill(Vector2(jx - 26.0, neck_y + 4.0 + paw_bob), 7.0, 5.0, Color("#ffeef4"))
				draw_rect(Rect2(floorf(jx - 32.0), floorf(neck_y + 2.0 + paw_bob), 12.0, 2.0), Color("#7a556a", 0.65))
				_draw_ellipse_fill(Vector2(jx + 26.0, neck_y + 4.0 - paw_bob), 7.0, 5.0, Color("#ffeef4"))
				draw_rect(Rect2(floorf(jx + 20.0), floorf(neck_y + 2.0 - paw_bob), 12.0, 2.0), Color("#7a556a", 0.65))

		# Front translucent glass sheen + jar outlines
		draw_rect(Rect2(jx - jar_w * 0.5, jar_top_y + 10.0, jar_w, jar_h - 14.0), Color(0.84, 0.96, 1.0, 0.22))
		# Thick outer glass outline
		draw_rect(Rect2(jx - jar_w * 0.5, jar_top_y + 10.0, jar_w, jar_h - 12.0), Color(0.24, 0.34, 0.44, 0.92), false, 3.0)
		draw_rect(Rect2(jx - jar_w * 0.5 + 3.0, jar_top_y + 13.0, jar_w - 6.0, jar_h - 18.0), Color(0.92, 0.98, 1.0, 0.62), false, 1.5)
		# Glass neck collar
		draw_rect(Rect2(jx - neck_w * 0.5 - 4.0, neck_y, neck_w + 8.0, 12.0), Color(0.88, 0.97, 1.0, 0.68))
		draw_rect(Rect2(jx - neck_w * 0.5 - 4.0, neck_y, neck_w + 8.0, 12.0), Color(0.24, 0.34, 0.44, 0.94), false, 2.5)
		# Golden warm oil sheen ring on jar neck (brightens as oil_level rises!)
		if oil_level > 0.16:
			var oil_a: float = clampf((oil_level - 0.12) * 0.95, 0.0, 0.88)
			draw_rect(Rect2(jx - neck_w * 0.5 - 2.0, neck_y + 9.0, neck_w + 4.0, 5.0), Color(1.0, 0.84, 0.26, oil_a))
			draw_rect(Rect2(jx - neck_w * 0.5 + 6.0, neck_y + 14.0, 5.0, 8.0 + oil_level * 8.0), Color(1.0, 0.82, 0.22, oil_a * 0.85))
			draw_rect(Rect2(jx + neck_w * 0.5 - 12.0, neck_y + 14.0, 4.0, 6.0 + oil_level * 7.0), Color(1.0, 0.82, 0.22, oil_a * 0.85))
		# Glass diagonal specular highlights
		draw_rect(Rect2(jx - jar_w * 0.5 + 9.0, jar_top_y + 18.0, 7.0, 56.0), Color(1.0, 1.0, 1.0, 0.42))
		draw_rect(Rect2(jx - jar_w * 0.5 + 19.0, jar_top_y + 22.0, 3.0, 26.0), Color(1.0, 1.0, 1.0, 0.28))
		# Cute cream jar label on lower front
		draw_rect(Rect2(jx - 26.0, jar_base_y - 36.0, 52.0, 22.0), Color("#fff5db", 0.94))
		draw_rect(Rect2(jx - 26.0, jar_base_y - 36.0, 52.0, 22.0), Color("#b33056", 0.95), false, 2.0)
		draw_rect(Rect2(jx - 16.0, jar_base_y - 29.0, 32.0, 3.0), Color("#d93662", 0.85))
		draw_rect(Rect2(jx - 11.0, jar_base_y - 22.0, 22.0, 3.0), Color("#8c4a32", 0.72))

		# Rhythmic "Soft Moment" timing track at top of stage while playing
		if not completed:
			var bar_w: float = 340.0
			var bar_h: float = 20.0
			var bar_x: float = (w - bar_w) * 0.5
			var bar_y: float = 14.0
			draw_rect(Rect2(bar_x - 3.0, bar_y - 3.0, bar_w + 6.0, bar_h + 6.0), Color("#341b0c", 0.95))
			draw_rect(Rect2(bar_x, bar_y, bar_w, bar_h), Color("#1e1008", 0.95))
			# Glowing green sweet-spot zone centered around 0.5
			var sw_hw: float = get_sweet_half_width() * bar_w
			var in_sw: bool = is_jam_in_sweet_spot()
			var sw_col: Color = Color(0.32, 0.88, 0.46, 0.95) if in_sw else Color(0.24, 0.68, 0.36, 0.72)
			draw_rect(Rect2(bar_x + bar_w * 0.5 - sw_hw, bar_y + 2.0, sw_hw * 2.0, bar_h - 4.0), sw_col)
			draw_rect(Rect2(bar_x + bar_w * 0.5 - sw_hw, bar_y + 2.0, sw_hw * 2.0, 3.0), Color(0.78, 1.0, 0.82, 0.85))
			# Outer gold border
			draw_rect(Rect2(bar_x - 3.0, bar_y - 3.0, bar_w + 6.0, bar_h + 6.0), Color("#e6ba52"), false, 2.0)
			# Bobbing golden indicator needle
			var cur_x: float = bar_x + sweet_cursor * bar_w
			draw_rect(Rect2(floorf(cur_x - 5.0), bar_y - 4.0, 10.0, bar_h + 8.0), Color("#3b1e08"))
			draw_rect(Rect2(floorf(cur_x - 3.0), bar_y - 2.0, 6.0, bar_h + 4.0), Color("#fff08a") if in_sw else Color("#f2b63d"))

	func _draw_coffee_scene(w: float, h: float) -> void:
		if bg_rect == null:
			if tex_bg_coffee != null:
				draw_texture_rect(tex_bg_coffee, _get_cover_rect(tex_bg_coffee, w, h), false)
			else:
				draw_rect(Rect2(0.0, 0.0, w, h), Color("#24140b"))
		elif tex_bg_coffee == null:
			draw_rect(Rect2(0.0, 0.0, w, h), Color("#24140b"))

		var cx: float = w * 0.5
		var cushion_p: Vector2 = get_cushion_pos()
		var zone_hw: float = get_catch_zone_half_w()
		var in_zone: bool = is_coffee_in_catch_zone() and coffee_anim_mode == "swing" and not completed

		# Refined golden/emerald catch-zone brackets & rug halo (preserves parlour window art)
		if not completed:
			var pulse: float = 0.5 + 0.5 * sin(clock * 6.0)
			var z_top: float = h * 0.45
			var z_bot: float = h * 0.83
			var beam_col: Color = Color(0.54, 1.0, 0.62, 0.16 + pulse * 0.08) if in_zone else Color(1.0, 0.88, 0.42, 0.07 + pulse * 0.04)
			var rim_col: Color = Color(0.58, 0.98, 0.64, 0.94) if in_zone else Color(0.96, 0.80, 0.38, 0.78)
			draw_rect(Rect2(cx - zone_hw, z_top, zone_hw * 2.0, z_bot - z_top), beam_col)
			# Crisp corner brackets + gentle dotted vertical guides
			var arm_x: float = 14.0
			var arm_y: float = 16.0
			var lx: float = floorf(cx - zone_hw)
			var rx: float = floorf(cx + zone_hw)
			draw_rect(Rect2(lx, z_top, arm_x, 2.5), rim_col)
			draw_rect(Rect2(lx, z_top, 2.5, arm_y), rim_col)
			draw_rect(Rect2(rx - arm_x, z_top, arm_x, 2.5), rim_col)
			draw_rect(Rect2(rx - 2.5, z_top, 2.5, arm_y), rim_col)
			draw_rect(Rect2(lx, z_bot - arm_y, 2.5, arm_y), rim_col)
			draw_rect(Rect2(lx, z_bot - 2.5, arm_x, 2.5), rim_col)
			draw_rect(Rect2(rx - 2.5, z_bot - arm_y, 2.5, arm_y), rim_col)
			draw_rect(Rect2(rx - arm_x, z_bot - 2.5, arm_x, 2.5), rim_col)
			for di in range(4):
				var dy: float = lerpf(z_top + arm_y + 8.0, z_bot - arm_y - 8.0, float(di) / 3.0)
				draw_rect(Rect2(lx, floorf(dy), 2.0, 5.0), Color(rim_col.r, rim_col.g, rim_col.b, rim_col.a * 0.55))
				draw_rect(Rect2(rx - 2.0, floorf(dy), 2.0, 5.0), Color(rim_col.r, rim_col.g, rim_col.b, rim_col.a * 0.55))
			_draw_ellipse_fill(Vector2(cx, cushion_p.y + 14.0), zone_hw * 0.90, 12.0, Color(rim_col.r, rim_col.g, rim_col.b, 0.28 if in_zone else 0.18))

		# Velvet Catch Pillow ("Подушка-ловилка") on the crimson rug
		_draw_ellipse_fill(Vector2(cushion_p.x, cushion_p.y + 15.0), 46.0, 9.5, Color(0.14, 0.03, 0.04, 0.34))
		if tex_cushion != null:
			var sq_x: float = 1.0 + cushion_squish * 0.18
			var sq_y: float = 1.0 - cushion_squish * 0.16
			var cw: float = 88.0 * sq_x
			var ch: float = 56.0 * sq_y
			draw_texture_rect(tex_cushion, Rect2(floorf(cushion_p.x - cw * 0.5), floorf(cushion_p.y - ch * 0.5 + cushion_squish * 6.0), cw, ch), false)

		# Swinging ornate golden chandelier suspended from the carved ceiling medallion
		var pivot := Vector2(cx, 10.0)
		var ch_pos: Vector2 = get_chandelier_pos()
		var ch_ang: float = get_chandelier_angle()

		# Golden chain links from ceiling pivot to chandelier crown
		var steps: int = 8
		for i in range(steps):
			var frac: float = float(i) / float(steps)
			var lp: Vector2 = pivot.lerp(ch_pos - Vector2(0.0, 26.0), frac)
			draw_rect(Rect2(floorf(lp.x - 2.0), floorf(lp.y - 2.0), 4.0, 5.0), Color("#d49e38"))
			draw_rect(Rect2(floorf(lp.x - 1.0), floorf(lp.y - 1.0), 2.0, 2.0), Color("#fff1a8"))

		# Subtle warm chandelier glow halo
		_draw_ellipse_fill(ch_pos, 48.0, 34.0, Color(1.0, 0.88, 0.48, 0.18))

		if tex_chandelier != null:
			draw_set_transform(ch_pos, -ch_ang * 0.42, Vector2.ONE)
			draw_texture_rect(tex_chandelier, Rect2(-38.0, -44.0, 76.0, 88.0), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Caffeinated Solar Popushok!
		if tex_solar != null:
			var sw: float = 76.0
			var sh: float = 58.0
			if coffee_anim_mode == "calm" or completed:
				# Curled up peacefully on the velvet cushion!
				var breath: float = sin(clock * 3.0) * 2.0
				var px: float = cushion_p.x - sw * 0.5
				var py: float = cushion_p.y - sh * 0.72 + breath
				draw_texture_rect(tex_solar, Rect2(floorf(px), floorf(py), sw, sh), false)
			elif coffee_anim_mode == "catch_drop":
				# Smooth floating descent onto the cushion!
				var t: float = clampf(coffee_anim_t, 0.0, 1.0)
				var ease_t: float = 1.0 - pow(1.0 - t, 2.2)
				var target := Vector2(cushion_p.x, cushion_p.y - 18.0)
				var pos: Vector2 = coffee_start_pos.lerp(target, ease_t)
				pos.y -= sin(t * PI) * 24.0
				draw_texture_rect(tex_solar, Rect2(floorf(pos.x - sw * 0.5), floorf(pos.y - sh * 0.5), sw, sh), false)
			elif coffee_anim_mode == "miss_bounce":
				# Comical dip & bounce right back up to the chandelier!
				var t: float = clampf(coffee_anim_t, 0.0, 1.0)
				var dip: float = sin(t * PI) * 58.0
				var pos: Vector2 = ch_pos + Vector2(0.0, 20.0 + dip)
				draw_texture_rect(tex_solar, Rect2(floorf(pos.x - sw * 0.5), floorf(pos.y - sh * 0.5), sw, sh), false)
			else:
				# Heroically clinging to the swinging chandelier with hyperactive buzz!
				var jitter := Vector2(sin(clock * 34.0) * 2.4, cos(clock * 29.0) * 2.0)
				var pop_pos: Vector2 = ch_pos + Vector2(0.0, 18.0) + jitter
				draw_set_transform(pop_pos, -ch_ang * 0.55, Vector2.ONE)
				draw_texture_rect(tex_solar, Rect2(-sw * 0.5, -sh * 0.5, sw, sh), false)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ==============================================================================
# OVERLAY STATE & WIDGET REFERENCES
# ==============================================================================
var _root_ctrl: Control
var _scrim: ColorRect
var _book: PanelContainer
var _total_badge_lbl: Label
var _tab_jam_btn: Button
var _tab_coffee_btn: Button
var _banner_lbl: Label
var _stage: MischiefStageCanvas

# Right side info/progress card
var _info_card: PanelContainer
var _event_title_lbl: Label
var _event_desc_lbl: Label
var _bar1_title_lbl: Label
var _bar1: ProgressBar
var _bar2_title_lbl: Label
var _bar2: ProgressBar
var _tip_lbl: Label
var _reward_row: HBoxContainer
var _reward_lbl: Label

# Bottom action buttons
var _jam_controls_row: HBoxContainer
var _oil_btn: Button
var _pull_btn: Button
var _coffee_controls_row: HBoxContainer
var _catch_btn: Button
var _victory_controls_row: HBoxContainer
var _replay_btn: Button
var _switch_btn: Button

var _active_event: String = EVENT_JAM
var _tex_cache: Dictionary = {}


func _init() -> void:
	name = "MischiefEventsOverlay"
	layer = 64
	visible = false


func _get_cached_tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	if path.is_empty():
		return null
	if ResourceLoader.exists(path):
		var res: Resource = load(path)
		if res is Texture2D:
			_tex_cache[path] = res as Texture2D
			return res as Texture2D
	return null


func _make_9slice(tex: Texture2D, ml: int, mr: int, mt: int, mb: int, cl: int, cr: int, ct: int, cb: int) -> StyleBoxTexture:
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


func _make_outer_panel_style() -> StyleBox:
	var p_tex: Texture2D = _get_cached_tex(PATH_PARCHMENT_9SLICE)
	if p_tex != null:
		return _make_9slice(p_tex, 24, 24, 24, 24, 28, 28, 22, 22)
	return PopuhovoTheme.make_journal_box(26, 20)


func _style_action_button(btn: Button, is_gold: bool) -> void:
	var n_path: String = PATH_BTN_GOLD_NORMAL if is_gold else PATH_BTN_PARCH_NORMAL
	var h_path: String = PATH_BTN_GOLD_HOVER if is_gold else PATH_BTN_PARCH_HOVER
	var t_norm: Texture2D = _get_cached_tex(n_path)
	var t_hov: Texture2D = _get_cached_tex(h_path)
	if t_norm != null:
		var sn: StyleBoxTexture = _make_9slice(t_norm, 10, 10, 8, 8, 14, 14, 7, 7)
		var sh: StyleBoxTexture = _make_9slice(t_hov if t_hov != null else t_norm, 10, 10, 8, 8, 14, 14, 7, 7)
		var sp: StyleBoxTexture = _make_9slice(t_norm, 10, 10, 8, 8, 14, 14, 8, 6)
		btn.add_theme_stylebox_override("normal", sn)
		btn.add_theme_stylebox_override("hover", sh)
		btn.add_theme_stylebox_override("pressed", sp)
		btn.add_theme_stylebox_override("disabled", sn)
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color(0.08, 0.03, 0.01, 1.0))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.85, 0.52))
	btn.add_theme_constant_override("outline_size", 1)


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()

	if not EventBus.mischief_event_requested.is_connected(open_event):
		EventBus.mischief_event_requested.connect(open_event)
	if not EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.connect(close_modal)
	if not EventBus.canon_expansion_updated.is_connected(_on_state_updated):
		EventBus.canon_expansion_updated.connect(_on_state_updated)
	if not EventBus.game_loaded.is_connected(_on_state_updated):
		EventBus.game_loaded.connect(_on_state_updated)
	if not EventBus.new_game_started.is_connected(_on_state_updated):
		EventBus.new_game_started.connect(_on_state_updated)

	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_sync_layout):
		vp.size_changed.connect(_sync_layout)
	call_deferred("_sync_layout")


func _exit_tree() -> void:
	if EventBus.mischief_event_requested.is_connected(open_event):
		EventBus.mischief_event_requested.disconnect(open_event)
	if EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.disconnect(close_modal)
	if EventBus.canon_expansion_updated.is_connected(_on_state_updated):
		EventBus.canon_expansion_updated.disconnect(_on_state_updated)
	if EventBus.game_loaded.is_connected(_on_state_updated):
		EventBus.game_loaded.disconnect(_on_state_updated)
	if EventBus.new_game_started.is_connected(_on_state_updated):
		EventBus.new_game_started.disconnect(_on_state_updated)
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_sync_layout):
		vp.size_changed.disconnect(_sync_layout)


# ==============================================================================
# PUBLIC API
# ==============================================================================
func open_event(event_id: String = "") -> void:
	var was_open: bool = visible
	if event_id == EVENT_JAM or event_id == EVENT_COFFEE:
		_active_event = event_id
	elif _active_event != EVENT_JAM and _active_event != EVENT_COFFEE:
		_active_event = EVENT_JAM
	visible = true
	if not was_open:
		AudioSystem.play_page_turn()
	_start_active_event()
	EventBus.ui_modal_changed.emit(true)
	call_deferred("_sync_layout")


func close_modal() -> void:
	if not visible:
		return
	visible = false
	AudioSystem.play_ui_click()
	_release_modal_lock()


func is_modal_open() -> bool:
	return visible


func _release_modal_lock() -> void:
	var p: Node = get_parent()
	if p != null:
		var ui_layer: Node = p
		if ui_layer.get_node_or_null("Hud") == null:
			var nested: Node = ui_layer.get_node_or_null("UILayer")
			if nested != null:
				ui_layer = nested
		PopuhovoTheme.sync_modal_lock(ui_layer)
	else:
		EventBus.ui_modal_changed.emit(false)


# ==============================================================================
# LAYOUT, PROCESS & INPUT
# ==============================================================================
func _on_state_updated() -> void:
	if visible:
		_refresh_header_and_tabs()


func _sync_layout() -> void:
	if _book == null:
		return
	var vp: Viewport = get_viewport()
	if vp == null:
		return
	var vp_size: Vector2 = vp.get_visible_rect().size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		return
	var target_w: float = minf(BASE_MODAL_SIZE.x, maxf(780.0, vp_size.x - 36.0))
	var target_h: float = minf(BASE_MODAL_SIZE.y, maxf(520.0, vp_size.y - 36.0))
	_book.custom_minimum_size = Vector2(target_w, target_h)
	_book.size = Vector2(target_w, target_h)


func _process(delta: float) -> void:
	if not visible or _stage == null:
		return
	var prev_completed: bool = _stage.completed
	_stage.step_sim(delta)
	_sync_live_meters()
	if not prev_completed and _stage.completed:
		_on_stage_victory_finished()


func _on_scrim_gui_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			get_viewport().set_input_as_handled()
			close_modal()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_ESCAPE or event.is_action_pressed("toggle_pause"):
				get_viewport().set_input_as_handled()
				close_modal()
				return
			if _stage != null and not _stage.completed:
				if _active_event == EVENT_JAM:
					if ke.keycode == KEY_Q:
						get_viewport().set_input_as_handled()
						_on_drip_oil_pressed()
						return
					if ke.keycode == KEY_E or ke.keycode == KEY_SPACE:
						get_viewport().set_input_as_handled()
						_on_pull_jam_pressed()
						return
				else:
					if ke.keycode == KEY_SPACE or ke.keycode == KEY_E:
						get_viewport().set_input_as_handled()
						_on_catch_coffee_pressed()
						return
			elif _stage != null and _stage.completed and ke.keycode == KEY_SPACE:
				get_viewport().set_input_as_handled()
				_start_active_event()
				return


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey or event is InputEventMouseButton:
		get_viewport().set_input_as_handled()


# ==============================================================================
# UI CONSTRUCTION
# ==============================================================================
func _build_ui() -> void:
	_root_ctrl = Control.new()
	_root_ctrl.name = "MischiefRoot"
	_root_ctrl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root_ctrl.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root_ctrl)

	_scrim = ColorRect.new()
	_scrim.name = "BackdropScrim"
	_scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_scrim.color = Color(0.06, 0.035, 0.02, 0.66)
	_scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	_scrim.gui_input.connect(_on_scrim_gui_input)
	_root_ctrl.add_child(_scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_ctrl.add_child(center)

	_book = PanelContainer.new()
	_book.name = "MischiefEventsBook"
	_book.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_book.custom_minimum_size = BASE_MODAL_SIZE
	_book.mouse_filter = Control.MOUSE_FILTER_STOP
	_book.add_theme_stylebox_override("panel", _make_outer_panel_style())
	center.add_child(_book)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 9)
	_book.add_child(root_vbox)

	# --- 1. HEADER ROW ---
	var header_row := HBoxContainer.new()
	header_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_theme_constant_override("separation", 10)
	root_vbox.add_child(header_row)

	var crest := TextureRect.new()
	crest.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	crest.custom_minimum_size = Vector2(28.0, 28.0)
	crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crest.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	crest.texture = _get_cached_tex(PATH_ICON_CROWN)
	header_row.add_child(crest)

	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.add_theme_constant_override("separation", 1)
	header_row.add_child(title_col)

	var title_lbl: Label = PopuhovoTheme.make_label(
		"«Озорные происшествия Попухово»",
		20,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	title_col.add_child(title_lbl)

	var sub_lbl: Label = PopuhovoTheme.make_label(
		"Выручи шаловливых пушистиков из сладких и кофейных переделок!",
		12,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT,
		false
	)
	sub_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	title_col.add_child(sub_lbl)

	var badge_panel := PanelContainer.new()
	badge_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	badge_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	badge_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 6))
	header_row.add_child(badge_panel)

	_total_badge_lbl = PopuhovoTheme.make_label(
		"★ Спасений: 0",
		13,
		PopuhovoTheme.GOLD_ACCENT,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	_total_badge_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	badge_panel.add_child(_total_badge_lbl)

	var close_btn: Button = PopuhovoTheme.make_button("Закрыть [Esc]", "", 14, Vector2(122.0, 36.0), 14, false)
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(close_modal)
	header_row.add_child(close_btn)

	# --- 2. TWO-TAB SELECTOR ---
	var tab_row := HBoxContainer.new()
	tab_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_row.add_theme_constant_override("separation", 10)
	root_vbox.add_child(tab_row)

	_tab_jam_btn = Button.new()
	_tab_jam_btn.text = "Банка с вареньем (0)"
	_tab_jam_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_jam_btn.custom_minimum_size = Vector2(200.0, 38.0)
	_tab_jam_btn.pressed.connect(func() -> void: _select_tab(EVENT_JAM))
	tab_row.add_child(_tab_jam_btn)

	_tab_coffee_btn = Button.new()
	_tab_coffee_btn.text = "Кофе на люстре (0)"
	_tab_coffee_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_coffee_btn.custom_minimum_size = Vector2(200.0, 38.0)
	_tab_coffee_btn.pressed.connect(func() -> void: _select_tab(EVENT_COFFEE))
	tab_row.add_child(_tab_coffee_btn)

	# --- 3. STORY STATUS BANNER ---
	var banner := PanelContainer.new()
	banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	banner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var t_wb: Texture2D = _get_cached_tex(PATH_WING_BANNER_BG)
	if t_wb != null:
		banner.add_theme_stylebox_override("panel", _make_9slice(t_wb, 18, 18, 14, 14, 14, 14, 7, 7))
	else:
		banner.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(14, 7))
	root_vbox.add_child(banner)

	var ban_row := HBoxContainer.new()
	ban_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ban_row.add_theme_constant_override("separation", 8)
	banner.add_child(ban_row)

	var ban_ico := TextureRect.new()
	ban_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ban_ico.custom_minimum_size = Vector2(20.0, 20.0)
	ban_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ban_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ban_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ban_ico.texture = _get_cached_tex(PATH_ICON_TROPHY)
	ban_row.add_child(ban_ico)

	_banner_lbl = PopuhovoTheme.make_label(
		"Капни тёплого масла и бережно вытащи малыша в зелёный момент!",
		13,
		Color("#FFE484"),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_banner_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_banner_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_banner_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ban_row.add_child(_banner_lbl)

	# --- 4. MAIN STAGE + COZY GAUGE/LORE CARD ROW ---
	var mid_row := HBoxContainer.new()
	mid_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_row.add_theme_constant_override("separation", 12)
	root_vbox.add_child(mid_row)

	var stage_frame := PanelContainer.new()
	stage_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stage_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var sf_sb := StyleBoxFlat.new()
	sf_sb.bg_color = Color("#241208")
	sf_sb.border_color = Color("#b88635")
	sf_sb.set_border_width_all(3)
	sf_sb.set_corner_radius_all(6)
	sf_sb.content_margin_left = 4
	sf_sb.content_margin_right = 4
	sf_sb.content_margin_top = 4
	sf_sb.content_margin_bottom = 4
	stage_frame.add_theme_stylebox_override("panel", sf_sb)
	mid_row.add_child(stage_frame)

	var stage_stack := Control.new()
	stage_stack.name = "MischiefStageStack"
	stage_stack.custom_minimum_size = STAGE_CANVAS_SIZE
	stage_stack.clip_contents = true
	stage_stack.mouse_filter = Control.MOUSE_FILTER_PASS
	stage_frame.add_child(stage_stack)

	var stage_bg := TextureRect.new()
	stage_bg.name = "MischiefStageBg"
	stage_bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	stage_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stage_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	stage_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_stack.add_child(stage_bg)

	_stage = MischiefStageCanvas.new()
	_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_stage.bg_rect = stage_bg
	_stage.tex_bg_jam = _get_cached_tex(PATH_BG_JAM)
	_stage.tex_bg_coffee = _get_cached_tex(PATH_BG_COFFEE)
	_stage.tex_strawberry = _get_cached_tex(PATH_SPRITE_STRAWBERRY)
	_stage.tex_solar = _get_cached_tex(PATH_SPRITE_SOLAR)
	_stage.tex_chandelier = _get_cached_tex(PATH_PROP_CHANDELIER)
	_stage.tex_cushion = _get_cached_tex(PATH_PROP_CUSHION)
	stage_stack.add_child(_stage)

	# Right storybook card (event lore, live gauges, victory epilogue)
	_info_card = PanelContainer.new()
	_info_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_info_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_info_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_apply_info_card_style(false)
	mid_row.add_child(_info_card)

	var info_vbox := VBoxContainer.new()
	info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	info_vbox.add_theme_constant_override("separation", 7)
	_info_card.add_child(info_vbox)

	_event_title_lbl = PopuhovoTheme.make_label(
		"Застрял в банке с вареньем!",
		16,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	_event_title_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_event_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_vbox.add_child(_event_title_lbl)

	_event_desc_lbl = PopuhovoTheme.make_label(
		"",
		12,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT,
		false
	)
	_event_desc_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_event_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_vbox.add_child(_event_desc_lbl)

	_bar1_title_lbl = PopuhovoTheme.make_label("Тёплое масло: 15%", 12, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_bar1_title_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	info_vbox.add_child(_bar1_title_lbl)

	_bar1 = _make_styled_progress("ui_bar_crown.png")
	info_vbox.add_child(_bar1)

	_bar2_title_lbl = PopuhovoTheme.make_label("Высвобождение: 0%", 12, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_bar2_title_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	info_vbox.add_child(_bar2_title_lbl)

	_bar2 = _make_styled_progress("ui_bar_fluff.png")
	info_vbox.add_child(_bar2)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	info_vbox.add_child(spacer)

	_tip_lbl = PopuhovoTheme.make_label("", 12, Color(0.32, 0.19, 0.08, 1.0), HORIZONTAL_ALIGNMENT_LEFT, false)
	_tip_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_tip_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_vbox.add_child(_tip_lbl)

	_reward_row = HBoxContainer.new()
	_reward_row.visible = false
	_reward_row.add_theme_constant_override("separation", 6)
	info_vbox.add_child(_reward_row)

	var btn_ico := TextureRect.new()
	btn_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn_ico.custom_minimum_size = Vector2(22.0, 22.0)
	btn_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	btn_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	btn_ico.texture = _get_cached_tex(PATH_ICON_BUTTON)
	_reward_row.add_child(btn_ico)

	_reward_lbl = PopuhovoTheme.make_label("+7 пуговок · +5 короны · +15 пушёности", 12, Color(0.56, 0.24, 0.04, 1.0), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_reward_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_reward_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_reward_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_reward_row.add_child(_reward_lbl)

	# --- 5. BOTTOM TACTILE CONTROLS STRIP ---
	var controls_box := PanelContainer.new()
	controls_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls_box.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	controls_box.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 8))
	root_vbox.add_child(controls_box)

	var controls_stack := VBoxContainer.new()
	controls_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls_box.add_child(controls_stack)

	# Jam Jar buttons
	_jam_controls_row = HBoxContainer.new()
	_jam_controls_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_jam_controls_row.add_theme_constant_override("separation", 12)
	controls_stack.add_child(_jam_controls_row)

	_oil_btn = Button.new()
	_oil_btn.text = "✦ Капнуть тёплого масла [Q]"
	_oil_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_oil_btn.custom_minimum_size = Vector2(240.0, 44.0)
	_style_action_button(_oil_btn, true)
	_oil_btn.pressed.connect(_on_drip_oil_pressed)
	_jam_controls_row.add_child(_oil_btn)

	_pull_btn = Button.new()
	_pull_btn.text = "★ Осторожно потянуть! [E / Space]"
	_pull_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pull_btn.custom_minimum_size = Vector2(260.0, 44.0)
	_style_action_button(_pull_btn, false)
	_pull_btn.pressed.connect(_on_pull_jam_pressed)
	_jam_controls_row.add_child(_pull_btn)

	# Coffee Chandelier button
	_coffee_controls_row = HBoxContainer.new()
	_coffee_controls_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_coffee_controls_row.alignment = BoxContainer.ALIGNMENT_CENTER
	controls_stack.add_child(_coffee_controls_row)

	_catch_btn = Button.new()
	_catch_btn.text = "★ Поймать в подушку! [Space]"
	_catch_btn.custom_minimum_size = Vector2(360.0, 44.0)
	_style_action_button(_catch_btn, true)
	_catch_btn.pressed.connect(_on_catch_coffee_pressed)
	_coffee_controls_row.add_child(_catch_btn)

	# Victory replay / switch buttons
	_victory_controls_row = HBoxContainer.new()
	_victory_controls_row.visible = false
	_victory_controls_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_victory_controls_row.add_theme_constant_override("separation", 12)
	controls_stack.add_child(_victory_controls_row)

	_replay_btn = Button.new()
	_replay_btn.text = "★ Сыграть ещё раз [Space]"
	_replay_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_replay_btn.custom_minimum_size = Vector2(240.0, 44.0)
	_style_action_button(_replay_btn, true)
	_replay_btn.pressed.connect(func() -> void:
		AudioSystem.play_ui_click()
		_start_active_event()
	)
	_victory_controls_row.add_child(_replay_btn)

	_switch_btn = Button.new()
	_switch_btn.text = "К другому происшествию"
	_switch_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_switch_btn.custom_minimum_size = Vector2(240.0, 44.0)
	_style_action_button(_switch_btn, false)
	_switch_btn.pressed.connect(func() -> void:
		var other: String = EVENT_COFFEE if _active_event == EVENT_JAM else EVENT_JAM
		_select_tab(other)
	)
	_victory_controls_row.add_child(_switch_btn)


func _make_styled_progress(fill_file: String) -> ProgressBar:
	var pb := ProgressBar.new()
	pb.min_value = 0.0
	pb.max_value = 100.0
	pb.value = 0.0
	pb.show_percentage = false
	pb.custom_minimum_size = Vector2(180.0, 18.0)
	pb.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var styles: Dictionary = PopuhovoTheme.make_bar_styles(fill_file)
	var bg_sb: StyleBox = styles.get("bg", null) as StyleBox
	var fill_sb: StyleBox = styles.get("fill", null) as StyleBox
	if bg_sb != null:
		pb.add_theme_stylebox_override("background", bg_sb)
	if fill_sb != null:
		pb.add_theme_stylebox_override("fill", fill_sb)
	return pb


func _apply_info_card_style(gold: bool) -> void:
	if _info_card == null:
		return
	var tex: Texture2D = _get_cached_tex(PATH_CARD_GOLD if gold else PATH_CARD_WOOD)
	if tex != null:
		_info_card.add_theme_stylebox_override("panel", _make_9slice(tex, 20, 20, 20, 20, 15, 15, 14, 14))
	else:
		_info_card.add_theme_stylebox_override("panel", PopuhovoTheme.make_birch_box(14, 12))


# ==============================================================================
# EVENT FLOW & PLAYABLE MECHANICS
# ==============================================================================
func _select_tab(event_id: String) -> void:
	if event_id != EVENT_JAM and event_id != EVENT_COFFEE:
		return
	AudioSystem.play_ui_click()
	_active_event = event_id
	_start_active_event()


func _start_active_event() -> void:
	_refresh_header_and_tabs()
	_apply_info_card_style(false)
	_reward_row.visible = false
	_victory_controls_row.visible = false
	if _stage != null:
		_stage.reset_event(_active_event)

	if _active_event == EVENT_JAM:
		_event_title_lbl.text = "Застрял в банке с вареньем!"
		_event_desc_lbl.text = "Клубничный пушистик залез за самой спелой малинкой — и застрял пухлыми боками в стеклянной банке!"
		_banner_lbl.text = "Капни тёплого масла [Q], затем тяни в зелёном «Мягком моменте» [E / Space]!"
		_tip_lbl.text = "Совет: чем больше тёплого масла, тем шире зелёная зона и легче скользит банка."
		_jam_controls_row.visible = true
		_coffee_controls_row.visible = false
		_switch_btn.text = "К «Кофе на люстре»"
	else:
		_event_title_lbl.text = "Кофейный переполох на люстре!"
		_event_desc_lbl.text = "Солнечный попушок попробовал капельку эспрессо Хозяина болот и теперь лихо раскачивается на люстре!"
		_banner_lbl.text = "Дождись золотой зоны над бархатной подушкой и нажми «Поймать в подушку!» [Space]!"
		_tip_lbl.text = "Нужно 3 мягкие поимки на подушку, чтобы кофейный вихрь сменился уютным покоем."
		_jam_controls_row.visible = false
		_coffee_controls_row.visible = true
		_switch_btn.text = "К «Банке с вареньем»"
	_sync_live_meters()


func _refresh_header_and_tabs() -> void:
	var jam_cnt: int = int(FluffSystem.mischief_rescues.get(EVENT_JAM, 0))
	var cof_cnt: int = int(FluffSystem.mischief_rescues.get(EVENT_COFFEE, 0))
	if _total_badge_lbl != null:
		_total_badge_lbl.text = "★ Спасений: %d" % (jam_cnt + cof_cnt)
	if _tab_jam_btn != null:
		_tab_jam_btn.text = ("★ " if _active_event == EVENT_JAM else "") + "Банка с вареньем (%d)" % jam_cnt
		_style_action_button(_tab_jam_btn, _active_event == EVENT_JAM)
	if _tab_coffee_btn != null:
		_tab_coffee_btn.text = ("★ " if _active_event == EVENT_COFFEE else "") + "Кофе на люстре (%d)" % cof_cnt
		_style_action_button(_tab_coffee_btn, _active_event == EVENT_COFFEE)


func _sync_live_meters() -> void:
	if _stage == null:
		return
	if _active_event == EVENT_JAM:
		var oil_pct: int = int(round(_stage.oil_level * 100.0))
		var prog_pct: int = int(round(_stage.rescue_progress * 100.0))
		_bar1_title_lbl.text = "Тёплое масло: %d%%" % oil_pct
		_bar1.value = float(oil_pct)
		_bar2_title_lbl.text = "Высвобождение: %d%%" % prog_pct
		_bar2.value = float(prog_pct)
		if not _stage.completed and _pull_btn != null:
			var in_sw: bool = _stage.is_jam_in_sweet_spot()
			_style_action_button(_pull_btn, in_sw)
	else:
		var catch_pct: int = int(round((float(_stage.coffee_catches) / float(CATCH_GOAL)) * 100.0))
		var calm_pct: int = clampi(100 - catch_pct, 0, 100)
		var star_str: String = ""
		for i in range(CATCH_GOAL):
			star_str += "★ " if i < _stage.coffee_catches else "✦ "
		_bar1_title_lbl.text = "Мягкие поимки: %d / %d  %s" % [_stage.coffee_catches, CATCH_GOAL, star_str.strip_edges()]
		_bar1.value = float(catch_pct)
		_bar2_title_lbl.text = "Кофейный задор: %d%%" % calm_pct
		_bar2.value = float(calm_pct)


func _on_drip_oil_pressed() -> void:
	if _stage == null or _stage.completed or _active_event != EVENT_JAM:
		return
	_stage.oil_level = clampf(_stage.oil_level + 0.30, 0.0, 1.0)
	_stage.spawn_oil_drops()
	AudioSystem.play_wash_splash()
	if _stage.oil_level >= 0.85:
		_stage.show_bubble("Блестит как солнышко! Теперь тяни мягко!", Vector2(_stage.size.x * 0.5, 86.0), 1.9)
	else:
		_stage.show_bubble("Ой, тепленько и скользко! Хи-хи!", Vector2(_stage.size.x * 0.5, 86.0), 1.7)
	_sync_live_meters()


func _on_pull_jam_pressed() -> void:
	if _stage == null or _stage.completed or _active_event != EVENT_JAM:
		return
	var cx: float = _stage.size.x * 0.5
	var in_sweet: bool = _stage.is_jam_in_sweet_spot()
	if in_sweet and _stage.oil_level >= 0.25:
		var gain: float = 0.24 + _stage.oil_level * 0.18
		_stage.rescue_progress = clampf(_stage.rescue_progress + gain, 0.0, 1.0)
		_stage.oil_level = maxf(0.12, _stage.oil_level - 0.14)
		_stage.spawn_burst(Vector2(cx, _stage.size.y * 0.56), 12, "spark", [Color("#ffe378"), Color("#ff98ba"), Color("#9bf5a6")])
		if _stage.rescue_progress >= 1.0:
			_complete_jam_jar()
		else:
			AudioSystem.play_pickup()
			AudioSystem.play_chirp("strawberry_popuh")
			_stage.show_bubble("О! Скользит! Ещё капельку!", Vector2(cx, 84.0), 1.6)
	elif in_sweet and _stage.oil_level < 0.25:
		_stage.rescue_progress = clampf(_stage.rescue_progress + 0.06, 0.0, 0.96)
		_stage.jar_wobble = 1.0
		_stage.spawn_burst(Vector2(cx, _stage.size.y * 0.58), 6, "puff", [Color("#fff4e4"), Color("#ffd2de")])
		AudioSystem.play_boing()
		_stage.show_bubble("Ой, варенье держит! Капни тёплого масла!", Vector2(cx, 84.0), 1.9)
	else:
		_stage.rescue_progress = clampf(_stage.rescue_progress + 0.03, 0.0, 0.96)
		_stage.jar_wobble = 1.0
		_stage.spawn_burst(Vector2(cx, _stage.size.y * 0.58), 7, "puff", [Color("#fff4e4"), Color("#ffc4d4")])
		AudioSystem.play_boing()
		_stage.show_bubble("Ух, банка качнулась! Лови зелёный «Мягкий момент»!", Vector2(cx, 84.0), 1.9)
	_sync_live_meters()


func _complete_jam_jar() -> void:
	if _stage == null:
		return
	_stage.completed = true
	_stage.rescue_progress = 1.0
	_stage.pop_celebrate_t = 0.0
	var cx: float = _stage.size.x * 0.5
	_stage.spawn_burst(Vector2(cx, _stage.size.y * 0.48), 26, "spark", [Color("#ffe268"), Color("#ff8cb4"), Color("#ffffff"), Color("#9af5a4")])
	_stage.spawn_burst(Vector2(cx + 50.0, _stage.size.y * 0.44), 10, "heart", [Color("#ff6e9c"), Color("#ffe070")])
	AudioSystem.play_bubble_pop()
	AudioSystem.play_celebrate_chord()
	FluffSystem.record_mischief_rescue(EVENT_JAM)
	_stage.show_bubble("ЧПОК! Ура, я свободен! И на носу малинка!", Vector2(cx, 78.0), 3.6)
	_on_stage_victory_finished()


func _on_catch_coffee_pressed() -> void:
	if _stage == null or _stage.completed or _active_event != EVENT_COFFEE:
		return
	if _stage.coffee_anim_mode != "swing":
		return
	var ch_pos: Vector2 = _stage.get_chandelier_pos()
	var cpos: Vector2 = _stage.get_cushion_pos()
	if _stage.is_coffee_in_catch_zone():
		_stage.coffee_catches += 1
		_stage.coffee_anim_mode = "catch_drop"
		_stage.coffee_anim_t = 0.0
		_stage.coffee_start_pos = ch_pos + Vector2(0.0, 18.0)
		var note_idx: int = clampi(_stage.coffee_catches - 1, 0, CATCH_NOTES.size() - 1)
		AudioSystem.play_flute_note(CATCH_NOTES[note_idx], 0.34, 0.22)
		AudioSystem.play_chirp("solar_popuh")
		_stage.spawn_burst(cpos + Vector2(0.0, -18.0), 14, "heart", [Color("#ff92b8"), Color("#ffe478"), Color("#fff8d6")])
		if _stage.coffee_catches >= CATCH_GOAL:
			_stage.show_bubble("Фух… мягкая подушка победила кофе!", Vector2(cpos.x, 44.0), 3.4)
			FluffSystem.record_mischief_rescue(EVENT_COFFEE)
			AudioSystem.play_celebrate_chord()
		elif _stage.coffee_catches == 1:
			_stage.show_bubble("Хи-хи! Почти поймал, но у меня ещё заряд!", Vector2(cpos.x, 44.0), 1.9)
		else:
			_stage.show_bubble("Ух, мягко! Ещё одна поимка — и я на коврике!", Vector2(cpos.x, 44.0), 1.9)
	else:
		_stage.coffee_anim_mode = "miss_bounce"
		_stage.coffee_anim_t = 0.0
		AudioSystem.play_boing()
		AudioSystem.play_chirp("solar_popuh")
		_stage.spawn_burst(ch_pos + Vector2(0.0, 22.0), 8, "puff", [Color("#fff0b8"), Color("#ffd070")])
		_stage.show_bubble("Вжух! Мимо подушки — лови прямо по центру!", Vector2(ch_pos.x, 44.0), 1.8)
	_sync_live_meters()


func _on_stage_victory_finished() -> void:
	_refresh_header_and_tabs()
	_apply_info_card_style(true)
	_jam_controls_row.visible = false
	_coffee_controls_row.visible = false
	_victory_controls_row.visible = true
	_reward_row.visible = true
	if _active_event == EVENT_JAM:
		_event_title_lbl.text = "✓ Пушистик спасён из банки!"
		_event_desc_lbl.text = "Клубничный малыш радостно выскочил с громким «ЧПОК!», облизал малиновую капельку с носа и пообещал впредь звать друзей на чаепитие с ложечкой."
		_banner_lbl.text = "★ Сладкое спасение удалось! Получено +7 пуговок и море малинового смеха!"
		_tip_lbl.text = "«Варенье — вкуснее из блюдечка, а не на макушке!» — запись в хронике Попухово."
	else:
		_event_title_lbl.text = "✓ Кофейный вихрь успокоен!"
		_event_desc_lbl.text = "Солнечный пушистик свернулся клубочком на бархатной подушке, довольно замурлыкал и даже не уронил ни одной хрустальной подвески с люстры."
		_banner_lbl.text = "★ Больше никакого эспрессо перед сном — только мятный чай! (+7 пуговок)"
		_tip_lbl.text = "«Больше никакого эспрессо перед сном — только мятный чай!» — клятва на подушке."
	_sync_live_meters()
