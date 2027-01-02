class_name PopushokVisual
extends Node2D

## Modular visual rig for any Popushok: base 32x32 sprite + GPU palette swap + accessory + squash & stretch.

const BASE_TEX_PATH := "res://assets/original/sprites/popushok_base_32x32.png"
const SLEEP_TEX_PATH := "res://assets/original/sprites/popushok_sleep_32x32.png"
const FLY_TEX_PATH := "res://assets/original/sprites/popushok_fly_32x32.png"
const SHADER_PATH := "res://shaders/palette_swap.gdshader"
const SpeechBubbleScript := preload("res://src/ui/SpeechBubbleOverlay.gd")
const OTSI_NORMAL_TEX: Texture2D = preload("res://assets/original/sprites/species/otsi_48x64.png")


class FlyGroundShadow extends Node2D:
	var rx: float = 7.0
	var ry: float = 2.6

	func _draw() -> void:
		var col := Color(0.09, 0.19, 0.08, 0.28)
		for dy in range(-int(ry), int(ry) + 1):
			var half_w := floorf(rx * sqrt(maxf(0.0, 1.0 - pow(float(dy) / maxf(1.0, ry), 2.0))))
			if half_w >= 1.0:
				draw_rect(Rect2(-half_w, float(dy), half_w * 2.0, 1.0), col)

class SleepZzzOverlay extends Node2D:
	var active: bool = false
	var t: float = 0.0

	func _draw() -> void:
		if not active:
			return
		var font := PopuhovoTheme.get_bold_font()
		if font == null:
			return
		var glyphs := ["z", "z", "Z"]
		for i in range(3):
			var p := fmod(t * 0.42 + float(i) * 0.34, 1.0)
			var gx := 6.0 + float(i) * 2.2 + sin(t * 2.1 + float(i) * 1.4) * 2.6 + p * 3.5
			var gy := -12.0 - p * 17.0
			var a := sin(p * PI)
			var col := Color(0.84, 0.94, 1.0, a * 0.92) if i < 2 else Color(1.0, 0.90, 0.56, a * 0.90)
			draw_set_transform(Vector2(gx, gy), 0.0, Vector2(0.45, 0.45))
			draw_string(font, Vector2.ZERO, glyphs[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 13 if i < 2 else 15, col)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


class ActionFxOverlay extends Node2D:
	var action_name: String = ""
	var progress: float = 0.0
	var elapsed: float = 0.0
	var facing_dir: float = 1.0
	var base_y: float = -11.0

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), w, h), col)

	func _draw_pixel_heart(center: Vector2, col: Color) -> void:
		var cx := floorf(center.x)
		var cy := floorf(center.y)
		_px(cx - 2.0, cy - 2.0, 2.0, 2.0, col)
		_px(cx + 1.0, cy - 2.0, 2.0, 2.0, col)
		_px(cx - 3.0, cy - 1.0, 7.0, 2.0, col)
		_px(cx - 2.0, cy + 1.0, 5.0, 1.0, col)
		_px(cx - 1.0, cy + 2.0, 3.0, 1.0, col)
		_px(cx, cy + 3.0, 1.0, 1.0, col)

	func _draw_sparkle(center: Vector2, radius: float, col: Color) -> void:
		var cx := floorf(center.x)
		var cy := floorf(center.y)
		var r := floorf(radius)
		_px(cx, cy - r, 1.0, r * 2.0 + 1.0, col)
		_px(cx - r, cy, r * 2.0 + 1.0, 1.0, col)

	func _draw_bubble(center: Vector2, size_px: int, rim_col: Color, glint_col: Color) -> void:
		var cx := floorf(center.x)
		var cy := floorf(center.y)
		var s := float(size_px)
		_px(cx, cy, s, 1.0, rim_col)
		_px(cx, cy + s - 1.0, s, 1.0, rim_col)
		_px(cx, cy, 1.0, s, rim_col)
		_px(cx + s - 1.0, cy, 1.0, s, rim_col)
		_px(cx + 1.0, cy + 1.0, 1.0, 1.0, glint_col)

	func _draw_note(center: Vector2, col: Color) -> void:
		var cx := floorf(center.x)
		var cy := floorf(center.y)
		_px(cx - 2.0, cy, 2.0, 2.0, col)
		_px(cx, cy - 4.0, 1.0, 5.0, col)
		_px(cx + 1.0, cy - 4.0, 2.0, 1.0, col)

	func _draw() -> void:
		if action_name.is_empty():
			return
		var fade := sin(clampf(progress, 0.0, 1.0) * PI)
		var head_y := base_y - 12.0
		match action_name:
			"dig":
				var sand_lt := Color(0.95, 0.81, 0.47, 0.92 * fade)
				var sand_dk := Color(0.85, 0.65, 0.31, 0.90 * fade)
				for i in range(4):
					var p := fmod(progress * 2.6 + float(i) * 0.25, 1.0)
					var side := -1.0 if (i % 2 == 0) else 1.0
					var sx := side * (3.0 + p * 11.0)
					var sy := -1.0 - sin(p * PI) * 8.5 + p * 2.0
					_px(sx, sy, 2.0, 2.0, sand_lt if i % 2 == 0 else sand_dk)
				if progress > 0.55:
					var sp := (progress - 0.55) / 0.45
					_draw_sparkle(Vector2(facing_dir * 4.0, -5.0 - sp * 7.0), 2.0, Color(1.0, 0.96, 0.72, sin(sp * PI)))
			"bath":
				var ring_p := fmod(progress * 2.2, 1.0)
				var rx := 8.0 + ring_p * 6.0
				_px(-rx, 0.0, rx * 2.0, 1.0, Color(0.56, 0.95, 1.0, (1.0 - ring_p) * 0.75))
				_px(-rx * 0.65, -1.0, rx * 1.3, 1.0, Color(0.92, 0.99, 1.0, (1.0 - ring_p) * 0.65))
				for i in range(4):
					var bp := fmod(progress * 1.8 + float(i) * 0.24, 1.0)
					var bx := -9.0 + float(i) * 5.8 + sin(elapsed * 5.0 + float(i)) * 1.8
					var by := base_y - 2.0 - bp * 15.0
					var rim := Color(0.60, 0.94, 1.0, sin(bp * PI) * 0.9)
					var glint := Color(1.0, 1.0, 1.0, sin(bp * PI))
					_draw_bubble(Vector2(bx, by), 3 if i % 2 == 0 else 4, rim, glint)
			"shake_dry":
				for i in range(6):
					var ang := (float(i) / 5.0) * PI - PI * 0.5
					var dist := 6.0 + progress * 14.0
					var dx := sin(ang) * dist
					var dy := base_y - cos(ang) * dist * 0.65 + progress * 4.0
					_px(dx, dy, 2.0, 2.0, Color(0.58, 0.94, 1.0, 0.92 * fade))
				_draw_sparkle(Vector2(-10.0, head_y), 2.0, Color(1.0, 0.96, 0.72, fade))
				_draw_sparkle(Vector2(10.0, head_y + 2.0), 2.0, Color(1.0, 1.0, 1.0, fade))
			"eat":
				var mx := facing_dir * 4.0
				for i in range(3):
					var cp := fmod(progress * 2.5 + float(i) * 0.33, 1.0)
					_px(mx + (float(i) - 1.0) * 3.0 * cp, base_y + 2.0 + cp * 5.0, 2.0, 1.0, Color(1.0, 0.56, 0.42, (1.0 - cp) * 0.9))
				_draw_pixel_heart(Vector2(facing_dir * 6.0, head_y - progress * 9.0), Color(1.0, 0.48, 0.66, fade))
			"tummy_ache":
				for i in range(4):
					var a := elapsed * 6.2 + float(i) * PI * 0.5
					_px(cos(a) * 6.5, head_y - 3.0 + sin(a) * 2.5, 2.0, 2.0, Color(0.72, 0.94, 0.36, 0.92 * fade) if i % 2 == 0 else Color(0.95, 0.88, 0.40, 0.92 * fade))
			"drink_tea":
				for i in range(3):
					var sp := fmod(progress * 2.0 + float(i) * 0.32, 1.0)
					var sx := facing_dir * 4.0 + sin(elapsed * 6.0 + float(i) * 2.0) * 2.2
					var sy := base_y - 2.0 - sp * 12.0
					_px(sx, sy, 2.0, 2.0, Color(0.98, 0.99, 0.94, sin(sp * PI) * 0.88))
				if progress > 0.3:
					_draw_pixel_heart(Vector2(-facing_dir * 5.0, head_y - progress * 8.0), Color(1.0, 0.56, 0.70, fade))
			"sing":
				var n_cols := [Color(1.0, 0.88, 0.40, fade), Color(1.0, 0.60, 0.78, fade), Color(0.60, 0.88, 1.0, fade)]
				for i in range(3):
					var np := fmod(progress * 1.45 + float(i) * 0.33, 1.0)
					var nx := -7.0 + float(i) * 7.0 + sin(elapsed * 4.5 + float(i)) * 2.5
					var ny := head_y - 1.0 - np * 13.0
					_draw_note(Vector2(nx, ny), n_cols[i])
			"groom":
				for i in range(4):
					var a := elapsed * 4.8 + float(i) * PI * 0.5
					var sx := cos(a) * 11.0
					var sy := base_y + sin(a) * 6.0
					var col := Color(1.0, 0.92, 0.54, fade) if i % 2 == 0 else Color(1.0, 1.0, 1.0, fade)
					_draw_sparkle(Vector2(sx, sy), 2.0 if i % 2 == 0 else 1.0, col)
			"play":
				var c_cols := [Color(1.0, 0.58, 0.78, fade), Color(0.56, 0.92, 1.0, fade), Color(1.0, 0.90, 0.44, fade), Color(0.66, 0.96, 0.62, fade)]
				for i in range(4):
					var p := fmod(progress * 2.0 + float(i) * 0.25, 1.0)
					var cx := (-9.0 + float(i) * 6.0) * (0.6 + p * 0.6)
					var cy := head_y - sin(p * PI) * 9.0
					_px(cx, cy, 2.0, 2.0, c_cols[i])
				_draw_sparkle(Vector2(0.0, head_y - 6.0), 2.0, Color(1.0, 0.95, 0.68, fade))
			"study":
				_px(facing_dir * 6.0, base_y - 2.0, 5.0, 4.0, Color(0.98, 0.95, 0.84, 0.9 * fade))
				_px(facing_dir * 7.0, base_y - 1.0, 3.0, 1.0, Color(0.54, 0.48, 0.40, 0.8 * fade))
				if progress > 0.45:
					var bp := (progress - 0.45) / 0.55
					var by := head_y - 4.0 - sin(bp * PI) * 4.0
					_px(-1.0, by - 1.0, 3.0, 3.0, Color(1.0, 0.90, 0.42, sin(bp * PI)))
					_draw_sparkle(Vector2(0.0, by), 2.0, Color(1.0, 0.98, 0.78, sin(bp * PI)))
			"sniff":
				var s_cols := [Color(0.84, 0.66, 0.98, fade), Color(1.0, 0.76, 0.88, fade), Color(0.76, 0.96, 0.82, fade)]
				for i in range(3):
					var p := fmod(progress * 1.7 + float(i) * 0.3, 1.0)
					var sx := facing_dir * 5.0 + sin(elapsed * 5.5 + float(i) * 1.7) * 3.0
					var sy := base_y - p * 14.0
					_px(sx, sy, 2.0, 2.0, s_cols[i])
			"warm":
				for i in range(4):
					var p := fmod(progress * 1.9 + float(i) * 0.25, 1.0)
					var ex := -6.0 + float(i) * 4.0 + sin(elapsed * 4.0 + float(i)) * 1.6
					var ey := base_y + 2.0 - p * 16.0
					_px(ex, ey, 2.0, 2.0, Color(1.0, 0.76, 0.34, sin(p * PI) * 0.92))
				_draw_pixel_heart(Vector2(0.0, head_y - 5.0), Color(1.0, 0.56, 0.66, fade))
			"brew":
				var b_cols := [Color(0.50, 0.96, 0.74, fade), Color(0.72, 1.0, 0.86, fade), Color(1.0, 0.92, 0.54, fade)]
				for i in range(4):
					var a := elapsed * 5.2 + float(i) * 1.57
					var bx := cos(a) * 10.0
					var by := base_y - fmod(progress * 1.6 + float(i) * 0.25, 1.0) * 12.0
					_draw_sparkle(Vector2(bx, by), 2.0 if i % 2 == 0 else 1.0, b_cols[i % 3])
			"slippers":
				var step_dir := -1.0 if int(floorf(elapsed * 9.0)) % 2 == 0 else 1.0
				_px(step_dir * 5.0, -1.0, 3.0, 2.0, Color(1.0, 0.92, 0.72, 0.88 * fade))
				_draw_sparkle(Vector2(-step_dir * 6.0, head_y), 2.0, Color(1.0, 0.88, 0.48, fade))
			"lamp":
				var r := 6.0 + progress * 11.0
				for i in range(4):
					var a := float(i) * PI * 0.5 + progress * 1.4
					_draw_sparkle(Vector2(cos(a) * r, base_y + sin(a) * r * 0.7), 2.0, Color(1.0, 0.92, 0.48, fade))
			"treasure":
				var gy := head_y - 2.0 - sin(progress * PI) * 7.0
				_px(-1.0, gy - 2.0, 3.0, 5.0, Color(0.84, 0.64, 1.0, fade))
				_px(-2.0, gy - 1.0, 5.0, 3.0, Color(0.96, 0.86, 1.0, fade))
				_draw_sparkle(Vector2(0.0, gy), 3.0, Color(1.0, 0.94, 0.56, fade))
			"pray":
				var hy := head_y - 5.0 - sin(elapsed * 3.5) * 1.2
				_px(-5.0, hy, 11.0, 1.0, Color(1.0, 0.92, 0.52, 0.90 * fade))
				_px(-4.0, hy - 1.0, 9.0, 1.0, Color(1.0, 0.98, 0.82, 0.72 * fade))
				_draw_sparkle(Vector2(-7.0, hy), 1.0, Color(1.0, 0.96, 0.70, fade))
				_draw_sparkle(Vector2(7.0, hy), 1.0, Color(1.0, 0.96, 0.70, fade))
			"peek":
				var qy := head_y - 4.0 - sin(progress * PI) * 3.0
				var qcol := Color(1.0, 0.94, 0.60, fade)
				_px(facing_dir * 2.0, qy - 4.0, 2.0, 4.0, qcol)
				_px(facing_dir * 2.0, qy + 1.0, 2.0, 2.0, qcol)
			"pick":
				for i in range(3):
					var lp := fmod(progress * 2.0 + float(i) * 0.3, 1.0)
					var lx := facing_dir * (4.0 + float(i) * 2.5)
					var ly := base_y - sin(lp * PI) * 10.0
					_px(lx, ly, 2.0, 2.0, Color(0.56, 0.88, 0.44, sin(lp * PI)) if i < 2 else Color(1.0, 0.64, 0.56, sin(lp * PI)))
			"greet":
				_draw_pixel_heart(Vector2(0.0, head_y - 2.0 - progress * 7.0), Color(1.0, 0.54, 0.70, fade))
				_draw_sparkle(Vector2(-9.0, base_y - 4.0), 1.0, Color(1.0, 0.94, 0.60, fade))
				_draw_sparkle(Vector2(9.0, base_y - 4.0), 1.0, Color(1.0, 0.94, 0.60, fade))
			"skate_spin":
				# Shimmering winter ice-crystal ring & snowflakes around figure-skating pirouette
				var ring_r := 7.0 + progress * 8.0
				for i in range(6):
					var ang := elapsed * 10.5 + float(i) * TAU / 6.0
					var sx := cos(ang) * ring_r
					var sy := base_y + 2.0 + sin(ang) * (ring_r * 0.45) - progress * 6.0
					var scol := Color(0.68, 0.94, 1.0, 0.95 * fade) if i % 2 == 0 else Color(1.0, 1.0, 1.0, 0.95 * fade)
					_draw_sparkle(Vector2(sx, sy), 2.0 if i % 2 == 0 else 1.0, scol)
				_draw_sparkle(Vector2(0.0, head_y - 3.0 - sin(progress * PI) * 4.0), 2.0, Color(0.84, 0.98, 1.0, fade))


class WardrobeVisualOverlay extends Node2D:
	var head_id: String = ""
	var neck_id: String = ""
	var face_id: String = ""
	var paws_id: String = ""
	var frame_idx: int = 0
	var is_sleeping_pose: bool = false
	var hide_face: bool = false
	var clock: float = 0.0
	var flip_h: bool = false
	var using_turn3d: bool = false
	var turn3d_yaw: float = 0.0
	var turn3d_draw_size: Vector2 = Vector2(36.0, 33.0)

	func _draw() -> void:
		var eff_face: String = "" if hide_face else face_id
		if head_id.is_empty() and neck_id.is_empty() and eff_face.is_empty() and paws_id.is_empty():
			return
		if using_turn3d:
			WardrobeArt.draw_turn3d_overlay(self, head_id, neck_id, eff_face, paws_id, turn3d_draw_size, turn3d_yaw, clock)
		else:
			WardrobeArt.draw_sprite_overlay(self, head_id, neck_id, eff_face, frame_idx, is_sleeping_pose, clock, flip_h, paws_id)


class RunDustOverlay extends Node2D:
	## Lightweight crisp pixel-art footstep dust puffs kicked behind running Popushok paws.
	var puffs: Array[Dictionary] = []

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func spawn_puff(dir_vec: Vector2, col: Color, strong: bool = false) -> void:
		var back: Vector2 = -dir_vec.normalized() if dir_vec.length_squared() > 1.0 else Vector2(-1.0, 0.0)
		var perp := Vector2(-back.y, back.x)
		var spread: float = randf_range(-4.0, 4.0)
		puffs.append({
			"pos": back * randf_range(4.0, 8.0) + perp * spread + Vector2(0.0, randf_range(-1.5, 1.0)),
			"vel": back * randf_range(10.0, 18.0) + Vector2(0.0, randf_range(-10.0, -4.0)),
			"age": 0.0,
			"life": 0.34 if strong else 0.26,
			"sz": 3.0 if strong else 2.0,
			"col": col,
		})
		while puffs.size() > 7:
			puffs.pop_front()
		visible = true
		queue_redraw()

	func tick(delta: float) -> void:
		if puffs.is_empty():
			if visible:
				visible = false
			return
		for i: int in range(puffs.size() - 1, -1, -1):
			var p: Dictionary = puffs[i]
			var age: float = float(p["age"]) + delta
			var life: float = float(p["life"])
			if age >= life:
				puffs.remove_at(i)
			else:
				p["age"] = age
				var vel: Vector2 = p["vel"] as Vector2
				p["pos"] = (p["pos"] as Vector2) + vel * delta
				p["vel"] = vel * maxf(0.0, 1.0 - delta * 4.5)
		visible = not puffs.is_empty()
		queue_redraw()

	func _draw() -> void:
		for p: Dictionary in puffs:
			var t: float = clampf(float(p["age"]) / maxf(0.01, float(p["life"])), 0.0, 1.0)
			var a: float = (1.0 - t) * 0.78
			var pos: Vector2 = p["pos"] as Vector2
			var sz: float = maxf(1.0, roundf(float(p["sz"]) * (1.0 - t * 0.45)))
			var col: Color = p["col"] as Color
			draw_rect(Rect2(floorf(pos.x - sz * 0.5), floorf(pos.y - sz * 0.5), sz, sz), Color(col.r, col.g, col.b, a))


class Turn3DBodyCanvas extends Node2D:
	var rig: Popushok3DAnimator.TurnRig
	var front_tex: Texture2D
	var blink_tex: Texture2D
	var talk_tex: Texture2D
	var draw_size: Vector2 = Vector2(36.0, 33.0)
	var anim_mode: String = "idle"
	var extra_rot: float = 0.0
	var is_talking: bool = false
	var is_sleeping: bool = false
	var draw_shadow: bool = true
	var draw_paws: bool = false
	var body_modulate: Color = Color.WHITE

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		if rig == null:
			return
		var use_tex: Texture2D = (blink_tex if blink_tex != null else front_tex) if is_sleeping else front_tex
		var opts: Dictionary = {
			"draw_wings": not is_sleeping,
			"draw_paws": draw_paws and not is_sleeping,
			"draw_shadow": draw_shadow,
			"shadow_y_offset": draw_size.y * 0.43,
			"shadow_color": Color(0.07, 0.13, 0.05, 0.32),
			"world_pixel_grid": false,
			"pixel_shadow": true,
			"is_talking": is_talking and not is_sleeping,
			"extra_rot": 0.0,
			"modulate": body_modulate,
			"slices": 1,
		}
		if is_sleeping:
			opts["lock_front_visual"] = true
		if blink_tex != null:
			opts["blink_tex"] = blink_tex
		if talk_tex != null and not is_sleeping:
			opts["talk_tex"] = talk_tex
		Popushok3DAnimator.draw_popushok_3d(self, use_tex, Vector2.ZERO, draw_size, rig, anim_mode, opts)


class BirthdayCrownOverlay extends Node2D:
	var clock: float = 0.0
	var head_top_y: float = -9.5
	var is_sleeping_pose: bool = false

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		draw_rect(Rect2(floorf(x), floorf(y), w, h), col)

	func _draw() -> void:
		var y0: float = floorf(head_top_y) + (3.0 if is_sleeping_pose else 0.0)
		var ol := Color("#3A1D28")
		var rose := Color("#FF5E92")
		var rose_sh := Color("#D93D70")
		var gold := Color("#FFE066")
		var cream := Color("#FFF7E4")
		var sky := Color("#68D4FF")

		# Tiny festive cone party hat outline + body
		_px(-4.0, y0 - 2.0, 9.0, 2.0, ol)
		_px(-3.0, y0 - 4.0, 7.0, 2.0, ol)
		_px(-2.0, y0 - 6.0, 5.0, 2.0, ol)
		_px(-1.0, y0 - 8.0, 3.0, 2.0, ol)

		# Ruffled cream brim
		_px(-3.0, y0 - 1.0, 7.0, 1.0, cream)
		_px(-2.0, y0 - 2.0, 1.0, 1.0, gold)
		_px(0.0, y0 - 2.0, 1.0, 1.0, sky)
		_px(2.0, y0 - 2.0, 1.0, 1.0, gold)

		# Striped festive cone
		_px(-2.0, y0 - 3.0, 5.0, 1.0, rose)
		_px(1.0, y0 - 3.0, 2.0, 1.0, rose_sh)
		_px(-2.0, y0 - 4.0, 5.0, 1.0, gold)
		_px(-1.0, y0 - 5.0, 3.0, 1.0, rose)
		_px(0.0, y0 - 5.0, 1.0, 1.0, sky)
		_px(-1.0, y0 - 6.0, 3.0, 1.0, rose)
		_px(0.0, y0 - 7.0, 1.0, 1.0, gold)

		# Cute golden pom-pom on top
		_px(-1.0, y0 - 9.0, 3.0, 2.0, gold)
		_px(0.0, y0 - 9.0, 1.0, 1.0, cream)

		# Floating bobbing golden sparkle above the hat so birthday villager stands out at a glance
		var bob: float = sin(clock * 4.2) * 1.6
		var tw: float = 0.55 + 0.45 * sin(clock * 6.0)
		var sp_x: float = floorf(sin(clock * 2.1) * 1.5)
		var sp_y: float = floorf(y0 - 14.5 + bob)
		draw_circle(Vector2(sp_x + 0.5, sp_y + 0.5), 3.6, Color(1.0, 0.88, 0.36, 0.24 * tw))
		_px(sp_x, sp_y - 2.0, 1.0, 5.0, Color(1.0, 0.90, 0.42, 0.95 * tw))
		_px(sp_x - 2.0, sp_y, 5.0, 1.0, Color(1.0, 0.90, 0.42, 0.95 * tw))
		_px(sp_x, sp_y, 1.0, 1.0, Color(1.0, 0.99, 0.92, 1.0))

		# Tiny secondary pastel glint
		var tw2: float = 0.40 + 0.60 * (0.5 + 0.5 * sin(clock * 5.2 + 2.1))
		var g2_x: float = floorf(5.0 + cos(clock * 2.8) * 1.0)
		var g2_y: float = floorf(y0 - 10.0 - bob * 0.6)
		_px(g2_x, g2_y, 1.0, 1.0, Color(1.0, 0.72, 0.86, 0.92 * tw2))


class ProceduralAccessoryOverlay extends Node2D:
	const SUPPORTED_ACCESSORIES: Array[String] = [
		"earth_cap",
		"star_eyes",
		"mushroom_hat",
		"twig_crown",
		"lynx_tufts",
		"cozy_scarf",
		"twin_tufts",
		"star_crest",
		"hero_cape",
		"shell_crest",
		"detective_hat",
		"raindrop_crest",
		"scroll_ribbon",
		"blossom_wreath",
		"moon_crescent",
		"eclipse_scarf",
		"honey_crown",
	]

	var accessory_id: String = ""
	var frame_idx: int = 0
	var is_sleeping_pose: bool = false
	var is_clean: bool = false
	var flip_h: bool = false
	var clock: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		if w <= 0.0 or h <= 0.0:
			return
		var rx: float = (-x - w) if flip_h else x
		draw_rect(Rect2(floorf(rx), floorf(y), floorf(w), floorf(h)), col)

	func _frame_dy() -> float:
		if is_sleeping_pose:
			return 4.0 if frame_idx == 1 else 5.0
		match frame_idx:
			1:
				return 1.0
			2, 3:
				return -2.0
			_:
				return 0.0

	func _draw() -> void:
		if accessory_id.is_empty():
			return
		var dy: float = _frame_dy()
		match accessory_id:
			"earth_cap":
				_draw_earth_cap(dy)
			"star_eyes":
				_draw_star_eyes(dy)
			"mushroom_hat":
				_draw_mushroom_hat(dy)
			"twig_crown":
				_draw_twig_crown(dy)
			"lynx_tufts":
				_draw_lynx_tufts(dy)
			"cozy_scarf":
				_draw_cozy_scarf(dy)
			"twin_tufts":
				_draw_twin_tufts(dy)
			"star_crest":
				_draw_star_crest(dy)
			"hero_cape":
				_draw_hero_cape(dy)
			"shell_crest":
				_draw_shell_crest(dy)
			"detective_hat":
				_draw_detective_hat(dy)
			"raindrop_crest":
				_draw_raindrop_crest(dy)
			"scroll_ribbon":
				_draw_scroll_ribbon(dy)
			"blossom_wreath":
				_draw_blossom_wreath(dy)
			"moon_crescent":
				_draw_moon_crescent(dy)
			"eclipse_scarf":
				_draw_eclipse_scarf(dy)
			"honey_crown":
				_draw_honey_crown(dy)

	func _draw_earth_cap(dy: float) -> void:
		var ol := Color("#361C12")
		var cap_sh := Color("#7D4424")
		var cap_mid := Color("#A86036")
		var cap_hi := Color("#CE8450")
		var strap := Color("#C48A32")
		var strap_dk := Color("#784E1A")
		var gem_glow := Color("#FFD85C")
		var gem_core := Color("#FFF9D6")
		var pulse: float = 0.72 + 0.28 * sin(clock * 3.6)

		# Snug terracotta miner-burrower cap resting between ears
		_px(-6.0, -9.0 + dy, 11.0, 2.0, ol)
		_px(-5.0, -11.0 + dy, 9.0, 2.0, ol)
		_px(-4.0, -12.0 + dy, 7.0, 1.0, ol)

		# Cap dome shading
		_px(-5.0, -9.0 + dy, 9.0, 1.0, cap_sh)
		_px(-4.0, -10.0 + dy, 7.0, 1.0, cap_mid)
		_px(-3.0, -11.0 + dy, 5.0, 1.0, cap_hi)

		# Brass lantern strap across brim
		_px(-5.0, -8.0 + dy, 9.0, 1.0, strap_dk)
		_px(-4.0, -8.0 + dy, 7.0, 1.0, strap)

		# Glowing golden glow-stone lantern mounted at front center
		var cx: float = (0.5) if flip_h else (-0.5)
		draw_circle(Vector2(cx, -9.0 + dy), 3.6, Color(1.0, 0.86, 0.36, 0.26 * pulse))
		_px(-2.0, -10.0 + dy, 3.0, 3.0, ol)
		_px(-2.0, -10.0 + dy, 3.0, 2.0, gem_glow)
		_px(-1.0, -10.0 + dy, 1.0, 2.0, gem_core)
		_px(-1.0, -11.0 + dy, 1.0, 1.0, Color(1.0, 0.96, 0.74, 0.85 * pulse))

	func _draw_star_eyes(dy: float) -> void:
		if is_sleeping_pose:
			return
		var tw1: float = 0.74 + 0.26 * sin(clock * 4.4)
		var tw2: float = 0.74 + 0.26 * sin(clock * 4.4 + 1.8)
		var star_gold := Color(1.0, 0.94, 0.56, 0.96 * tw1)
		var star_gold2 := Color(1.0, 0.94, 0.56, 0.96 * tw2)
		var star_core := Color(1.0, 0.99, 0.92, 1.0)
		var star_halo := Color(0.62, 0.88, 1.0, 0.50 * tw1)
		var star_halo2 := Color(0.62, 0.88, 1.0, 0.50 * tw2)

		if frame_idx == 1:
			# Soft twinkling starry wink on blink frame
			_px(-6.0, -2.0 + dy, 3.0, 1.0, star_gold)
			_px(2.0, -2.0 + dy, 3.0, 1.0, star_gold2)
			return

		# Left starry iris glow (center -5, -2)
		_px(-6.0, -3.0 + dy, 3.0, 3.0, star_halo)
		_px(-5.0, -4.0 + dy, 1.0, 3.0, star_gold)
		_px(-6.0, -3.0 + dy, 3.0, 1.0, star_gold)
		_px(-5.0, -3.0 + dy, 1.0, 1.0, star_core)

		# Right starry iris glow (center +3, -2)
		_px(2.0, -3.0 + dy, 3.0, 3.0, star_halo2)
		_px(3.0, -4.0 + dy, 1.0, 3.0, star_gold2)
		_px(2.0, -3.0 + dy, 3.0, 1.0, star_gold2)
		_px(3.0, -3.0 + dy, 1.0, 1.0, star_core)

		# Tiny celestial brow star-speck
		var speck_a: float = 0.45 + 0.55 * (0.5 + 0.5 * sin(clock * 3.1))
		_px(-1.0, -6.0 + dy, 1.0, 1.0, Color(0.84, 0.95, 1.0, 0.90 * speck_a))

	func _draw_mushroom_hat(dy: float) -> void:
		var ol := Color("#3E1A14")
		var gill_lt := Color("#F6E6C2")
		var gill_dk := Color("#D4B484")
		var cap_sh := Color("#A62C1C")
		var cap_mid := Color("#D84828")
		var cap_hi := Color("#F27A3C")
		var spot := Color("#FFF6E2")

		# Wide cozy spotted mushroom cap silhouette
		_px(-8.0, -9.0 + dy, 15.0, 2.0, ol)
		_px(-9.0, -11.0 + dy, 17.0, 2.0, ol)
		_px(-8.0, -13.0 + dy, 15.0, 2.0, ol)
		_px(-6.0, -14.0 + dy, 11.0, 1.0, ol)
		_px(-4.0, -15.0 + dy, 7.0, 1.0, ol)

		# Cream pleated gill underside
		_px(-7.0, -8.0 + dy, 13.0, 1.0, gill_dk)
		_px(-6.0, -9.0 + dy, 11.0, 1.0, gill_lt)
		_px(-4.0, -8.0 + dy, 1.0, 1.0, gill_lt)
		_px(-1.0, -8.0 + dy, 1.0, 1.0, gill_lt)
		_px(2.0, -8.0 + dy, 1.0, 1.0, gill_lt)

		# Red-amber mushroom dome
		_px(-8.0, -10.0 + dy, 15.0, 1.0, cap_sh)
		_px(-8.0, -11.0 + dy, 15.0, 1.0, cap_mid)
		_px(-7.0, -12.0 + dy, 13.0, 1.0, cap_mid)
		_px(-6.0, -13.0 + dy, 11.0, 1.0, cap_hi)
		_px(-4.0, -14.0 + dy, 7.0, 1.0, cap_hi)

		# Cozy cream mushroom spots
		_px(-6.0, -11.0 + dy, 2.0, 1.0, spot)
		_px(-2.0, -13.0 + dy, 2.0, 2.0, spot)
		_px(3.0, -12.0 + dy, 2.0, 1.0, spot)
		_px(0.0, -10.0 + dy, 1.0, 1.0, spot)

	func _draw_twig_crown(dy: float) -> void:
		if is_clean:
			# Washed royal form: proud golden-plum blossoming circlet!
			var ol := Color("#361C12")
			var gold_sh := Color("#B87E22")
			var gold_mid := Color("#E8B238")
			var gold_hi := Color("#FFF08A")
			var gem_plum := Color("#D284FF")
			var gem_core := Color("#FFF4FF")
			var tw: float = 0.65 + 0.35 * sin(clock * 4.2)

			_px(-5.0, -9.0 + dy, 9.0, 2.0, ol)
			_px(-5.0, -11.0 + dy, 2.0, 2.0, ol)
			_px(-2.0, -12.0 + dy, 3.0, 3.0, ol)
			_px(2.0, -11.0 + dy, 2.0, 2.0, ol)

			_px(-4.0, -9.0 + dy, 7.0, 1.0, gold_sh)
			_px(-4.0, -10.0 + dy, 7.0, 1.0, gold_mid)
			_px(-4.0, -11.0 + dy, 1.0, 1.0, gold_hi)
			_px(-1.0, -12.0 + dy, 1.0, 2.0, gold_hi)
			_px(2.0, -11.0 + dy, 1.0, 1.0, gold_hi)

			# Sparkling plum-amethyst royal jewel at center
			_px(-1.0, -10.0 + dy, 1.0, 1.0, gem_plum)
			_px(-1.0, -11.0 + dy, 1.0, 1.0, gem_core)
			_px(-3.0, -9.0 + dy, 1.0, 1.0, Color(1.0, 0.94, 0.62, tw))
			_px(1.0, -9.0 + dy, 1.0, 1.0, Color(1.0, 0.94, 0.62, tw))
			return

		# Tangled form: cute crooked woven twig crown tilting slightly right
		var ol := Color("#261610")
		var bark_dk := Color("#583824")
		var bark_lt := Color("#885E3C")
		var leaf := Color("#68A24E")
		var leaf_hi := Color("#9AD06E")
		var bud := Color("#E8A43C")

		# Crooked woven twig band (tilted 1px down on right)
		_px(-5.0, -10.0 + dy, 5.0, 2.0, ol)
		_px(0.0, -9.0 + dy, 5.0, 2.0, ol)
		_px(-4.0, -10.0 + dy, 4.0, 1.0, bark_dk)
		_px(0.0, -9.0 + dy, 4.0, 1.0, bark_dk)
		_px(-3.0, -10.0 + dy, 2.0, 1.0, bark_lt)
		_px(1.0, -9.0 + dy, 2.0, 1.0, bark_lt)

		# Three uneven little twig prongs
		_px(-5.0, -12.0 + dy, 2.0, 2.0, ol)
		_px(-4.0, -12.0 + dy, 1.0, 2.0, bark_lt)
		_px(-1.0, -13.0 + dy, 2.0, 3.0, ol)
		_px(-1.0, -12.0 + dy, 1.0, 2.0, bark_lt)
		_px(3.0, -11.0 + dy, 2.0, 2.0, ol)
		_px(3.0, -11.0 + dy, 1.0, 2.0, bark_lt)

		# Cute tiny moss leaf + amber bud tucked into twigs
		_px(-5.0, -11.0 + dy, 1.0, 1.0, leaf)
		_px(-6.0, -12.0 + dy, 1.0, 1.0, leaf_hi)
		_px(0.0, -12.0 + dy, 1.0, 1.0, bud)

	func _draw_lynx_tufts(dy: float) -> void:
		var ol := Color("#384052")
		var fur_sh := Color("#9DA8BC")
		var fur_mid := Color("#CFD6E2")
		var fur_hi := Color("#F6F9FF")
		var blue_pin := Color("#54A8F0")
		var twitch: float = -1.0 if sin(clock * 5.2) > 0.72 else 0.0

		# Left expressive lynx ear tuft
		_px(-9.0, -12.0 + dy + twitch, 3.0, 3.0, ol)
		_px(-10.0, -14.0 + dy + twitch, 2.0, 2.0, ol)
		_px(-8.0, -11.0 + dy + twitch, 2.0, 2.0, fur_mid)
		_px(-9.0, -13.0 + dy + twitch, 1.0, 2.0, fur_hi)
		_px(-8.0, -12.0 + dy + twitch, 1.0, 1.0, fur_sh)

		# Right expressive lynx ear tuft
		_px(5.0, -12.0 + dy + twitch, 3.0, 3.0, ol)
		_px(7.0, -14.0 + dy + twitch, 2.0, 2.0, ol)
		_px(5.0, -11.0 + dy + twitch, 2.0, 2.0, fur_mid)
		_px(7.0, -13.0 + dy + twitch, 1.0, 2.0, fur_hi)
		_px(6.0, -12.0 + dy + twitch, 1.0, 1.0, fur_sh)

		# Stylish silver cheek tufts & tiny sky-blue fashion clip
		_px(-9.0, 1.0 + dy, 2.0, 2.0, ol)
		_px(-8.0, 1.0 + dy, 1.0, 1.0, fur_hi)
		_px(6.0, 1.0 + dy, 2.0, 2.0, ol)
		_px(6.0, 1.0 + dy, 1.0, 1.0, fur_hi)
		_px(4.0, -10.0 + dy, 2.0, 1.0, blue_pin)

	func _draw_cozy_scarf(dy: float) -> void:
		var ol := Color("#4A2C1A")
		var knit_sh := Color("#A86032")
		var knit_mid := Color("#D8884A")
		var knit_hi := Color("#FFF2D4")
		var stripe_sage := Color("#6AB684")
		var sway: float = 1.0 if sin(clock * 2.2) > 0.35 else 0.0

		# Soft knitted scarf wrap around neck
		_px(-7.0, 3.0 + dy, 13.0, 4.0, ol)
		_px(-6.0, 4.0 + dy, 11.0, 2.0, knit_mid)
		_px(-6.0, 5.0 + dy, 11.0, 1.0, knit_sh)
		_px(-4.0, 4.0 + dy, 2.0, 2.0, knit_hi)
		_px(1.0, 4.0 + dy, 2.0, 2.0, stripe_sage)
		_px(-1.0, 4.0 + dy, 1.0, 1.0, knit_hi)

		# Draped cozy scarf tail on side with cream fringe
		_px(-7.0 + sway, 6.0 + dy, 4.0, 4.0, ol)
		_px(-6.0 + sway, 6.0 + dy, 2.0, 3.0, knit_mid)
		_px(-6.0 + sway, 7.0 + dy, 2.0, 1.0, stripe_sage)
		_px(-6.0 + sway, 9.0 + dy, 1.0, 1.0, knit_hi)
		_px(-5.0 + sway, 9.0 + dy, 1.0, 1.0, knit_hi)

	func _draw_twin_tufts(dy: float) -> void:
		var ol := Color("#4A2C48")
		var peach_sh := Color("#E08A64")
		var peach_mid := Color("#FFBE8C")
		var peach_hi := Color("#FFF0D0")
		var lav_sh := Color("#966CC4")
		var lav_mid := Color("#C89CF0")
		var lav_hi := Color("#F2E2FF")
		var gold := Color("#FFE678")
		var b1: float = -1.0 if sin(clock * 4.8) > 0.35 else 0.0
		var b2: float = -1.0 if sin(clock * 4.8 + 1.6) > 0.35 else 0.0

		# Left sunny peach tuft
		_px(-6.0, -13.0 + dy + b1, 4.0, 4.0, ol)
		_px(-5.0, -14.0 + dy + b1, 2.0, 2.0, ol)
		_px(-5.0, -12.0 + dy + b1, 2.0, 2.0, peach_mid)
		_px(-4.0, -11.0 + dy + b1, 1.0, 1.0, peach_sh)
		_px(-5.0, -13.0 + dy + b1, 1.0, 1.0, peach_hi)

		# Right playful lavender tuft
		_px(1.0, -13.0 + dy + b2, 4.0, 4.0, ol)
		_px(2.0, -14.0 + dy + b2, 2.0, 2.0, ol)
		_px(2.0, -12.0 + dy + b2, 2.0, 2.0, lav_mid)
		_px(3.0, -11.0 + dy + b2, 1.0, 1.0, lav_sh)
		_px(2.0, -13.0 + dy + b2, 1.0, 1.0, lav_hi)

		# Cheerful gold spark between the tufts
		_px(-1.0, -11.0 + dy, 1.0, 1.0, gold)

	func _draw_star_crest(dy: float) -> void:
		var ol := Color("#6E4414")
		var gold_mid := Color("#F4BE36")
		var gold_hi := Color("#FFF088")
		var core := Color("#FFFFFF")
		var silver := Color("#DCEEFF")
		var bob: float = -1.0 if sin(clock * 3.2) > 0.30 else 0.0
		var tw: float = 0.72 + 0.28 * sin(clock * 4.8)
		var cx: float = 0.5 if flip_h else -0.5

		# Soft golden celestial halo
		draw_circle(Vector2(cx, -12.5 + dy + bob), 4.2, Color(1.0, 0.90, 0.44, 0.24 * tw))

		# Golden 4-point star crest outline + luminous body
		_px(-2.0, -16.0 + dy + bob, 3.0, 7.0, ol)
		_px(-4.0, -14.0 + dy + bob, 7.0, 3.0, ol)
		_px(-1.0, -15.0 + dy + bob, 1.0, 5.0, gold_mid)
		_px(-3.0, -13.0 + dy + bob, 5.0, 1.0, gold_mid)
		_px(-2.0, -14.0 + dy + bob, 3.0, 3.0, gold_hi)
		_px(-1.0, -13.0 + dy + bob, 1.0, 1.0, core)

		# Alternating silver-gold wing/star glints
		var tw_alt: float = 0.45 + 0.55 * (0.5 + 0.5 * sin(clock * 5.6 + 1.4))
		_px(-5.0, -11.0 + dy, 1.0, 1.0, Color(silver.r, silver.g, silver.b, tw))
		_px(4.0, -15.0 + dy + bob, 1.0, 1.0, Color(1.0, 0.95, 0.65, tw_alt))

	func _draw_hero_cape(dy: float) -> void:
		var ol := Color("#4E101C")
		var red_sh := Color("#9C1A2E")
		var red_mid := Color("#E02C44")
		var red_hi := Color("#FF6472")
		var gold := Color("#FFE05C")
		var gold_hi := Color("#FFFCE0")
		var wave: float = 1.0 if sin(clock * 7.5) > 0.0 else 0.0

		# Billowing crimson hero cape trailing behind facing direction
		_px(-11.0, 2.0 + dy, 6.0, 6.0, ol)
		_px(-12.0 - wave, 5.0 + dy, 5.0, 4.0, ol)
		_px(-10.0, 3.0 + dy, 5.0, 4.0, red_mid)
		_px(-11.0 - wave, 6.0 + dy, 4.0, 2.0, red_sh)
		_px(-9.0, 3.0 + dy, 3.0, 2.0, red_hi)
		_px(-11.0 - wave, 8.0 + dy, 4.0, 1.0, gold)

		# Hero neck strap & gleaming golden clasp
		_px(-5.0, 3.0 + dy, 9.0, 2.0, ol)
		_px(-4.0, 4.0 + dy, 7.0, 1.0, red_mid)
		_px(-1.0, 3.0 + dy, 2.0, 2.0, gold)
		_px(-1.0, 3.0 + dy, 1.0, 1.0, gold_hi)

	func _draw_shell_crest(dy: float) -> void:
		var ol := Color("#184654")
		var aqua_dk := Color("#2B98A4")
		var aqua_lt := Color("#8EF2EC")
		var lilac_hi := Color("#E6D4FF")
		var pearl := Color("#FFDCE8")
		var pearl_hi := Color("#FFFFFF")
		var sh: float = 0.70 + 0.30 * sin(clock * 3.8)
		var cx: float = 0.5 if flip_h else -0.5

		# Soft iridescent sea-pearl glow
		draw_circle(Vector2(cx, -10.5 + dy), 4.0, Color(0.58, 0.96, 1.0, 0.22 * sh))

		# Scalloped sea-shell crown fan
		_px(-6.0, -12.0 + dy, 11.0, 4.0, ol)
		_px(-4.0, -14.0 + dy, 7.0, 2.0, ol)
		_px(-5.0, -11.0 + dy, 9.0, 2.0, aqua_dk)
		_px(-4.0, -12.0 + dy, 7.0, 2.0, aqua_lt)
		_px(-3.0, -13.0 + dy, 5.0, 1.0, lilac_hi)
		_px(-3.0, -11.0 + dy, 1.0, 2.0, lilac_hi)
		_px(1.0, -11.0 + dy, 1.0, 2.0, lilac_hi)

		# Glowing central rose-pearl
		_px(-2.0, -11.0 + dy, 3.0, 3.0, pearl)
		_px(-1.0, -11.0 + dy, 1.0, 1.0, pearl_hi)

	func _draw_detective_hat(dy: float) -> void:
		var ol := Color("#2A160C")
		var tweed_sh := Color("#583620")
		var tweed_mid := Color("#7E5234")
		var tweed_hi := Color("#A8744E")
		var plaid_lt := Color("#C8986C")
		var band := Color("#3E2416")
		var brass := Color("#FFE066")

		# Cozy deerstalker cap silhouette with front and back visors
		_px(-8.0, -9.0 + dy, 15.0, 2.0, ol)
		_px(-6.0, -12.0 + dy, 11.0, 3.0, ol)
		_px(-4.0, -13.0 + dy, 7.0, 1.0, ol)

		# Tweed dome + subtle checkered accents
		_px(-5.0, -10.0 + dy, 9.0, 1.0, tweed_sh)
		_px(-5.0, -11.0 + dy, 9.0, 1.0, tweed_mid)
		_px(-3.0, -12.0 + dy, 5.0, 1.0, tweed_hi)
		_px(-4.0, -11.0 + dy, 1.0, 1.0, plaid_lt)
		_px(0.0, -11.0 + dy, 1.0, 1.0, plaid_lt)
		_px(2.0, -10.0 + dy, 1.0, 1.0, plaid_lt)

		# Front & back visors + dark band + brass detective pin
		_px(-7.0, -8.0 + dy, 3.0, 1.0, tweed_sh)
		_px(3.0, -8.0 + dy, 3.0, 1.0, tweed_hi)
		_px(-5.0, -9.0 + dy, 9.0, 1.0, band)
		_px(1.0, -9.0 + dy, 2.0, 1.0, brass)

	func _draw_raindrop_crest(dy: float) -> void:
		var ol := Color("#204A70")
		var mid := Color("#6EC8FF")
		var hi := Color("#E4F8FF")
		var bob: float = -1.0 if sin(clock * 3.4) > 0.25 else 0.0
		_px(-2.0, -14.0 + dy + bob, 3.0, 5.0, ol)
		_px(-3.0, -12.0 + dy + bob, 5.0, 3.0, ol)
		_px(-1.0, -13.0 + dy + bob, 1.0, 4.0, mid)
		_px(-2.0, -11.0 + dy + bob, 3.0, 2.0, mid)
		_px(-1.0, -12.0 + dy + bob, 1.0, 1.0, hi)

	func _draw_scroll_ribbon(dy: float) -> void:
		var ol := Color("#3E2E54")
		var rib := Color("#A88CE8")
		var hi := Color("#E8DCFF")
		var gold := Color("#FFE278")
		_px(-5.0, -11.0 + dy, 9.0, 3.0, ol)
		_px(-4.0, -10.0 + dy, 7.0, 1.0, rib)
		_px(-2.0, -10.0 + dy, 3.0, 1.0, hi)
		_px(-1.0, -11.0 + dy, 1.0, 2.0, gold)

	func _draw_blossom_wreath(dy: float) -> void:
		var ol := Color("#3A2444")
		var leaf := Color("#6CC484")
		var petal := Color("#FFA6D2")
		var hi := Color("#FFF0F8")
		var gold := Color("#FFE678")
		_px(-6.0, -11.0 + dy, 11.0, 3.0, ol)
		_px(-5.0, -10.0 + dy, 9.0, 1.0, leaf)
		_px(-4.0, -11.0 + dy, 2.0, 2.0, petal)
		_px(-1.0, -12.0 + dy, 2.0, 2.0, hi)
		_px(2.0, -11.0 + dy, 2.0, 2.0, petal)
		_px(-1.0, -11.0 + dy, 1.0, 1.0, gold)

	func _draw_moon_crescent(dy: float) -> void:
		var ol := Color("#32385C")
		var moon := Color("#DCE8FF")
		var hi := Color("#FFFFFF")
		var bob: float = -1.0 if sin(clock * 2.8) > 0.30 else 0.0
		_px(-3.0, -15.0 + dy + bob, 4.0, 5.0, ol)
		_px(-2.0, -14.0 + dy + bob, 2.0, 3.0, moon)
		_px(-1.0, -15.0 + dy + bob, 2.0, 1.0, hi)
		_px(-1.0, -11.0 + dy + bob, 2.0, 1.0, moon)

	func _draw_eclipse_scarf(dy: float) -> void:
		var ol := Color("#26182C")
		var gold := Color("#F4B236")
		var hi := Color("#FFE888")
		var sway: float = 1.0 if sin(clock * 2.6) > 0.30 else 0.0
		_px(-6.0, 3.0 + dy, 11.0, 3.0, ol)
		_px(-5.0, 4.0 + dy, 9.0, 1.0, gold)
		_px(-2.0, 4.0 + dy, 3.0, 1.0, hi)
		_px(3.0 + sway, 5.0 + dy, 3.0, 3.0, ol)
		_px(4.0 + sway, 5.0 + dy, 1.0, 2.0, gold)

	func _draw_honey_crown(dy: float) -> void:
		var ol := Color("#4A280C")
		var amb := Color("#F2A824")
		var hi := Color("#FFE87C")
		var bob: float = -1.0 if sin(clock * 4.0) > 0.35 else 0.0
		_px(-5.0, -12.0 + dy + bob, 2.0, 3.0, ol)
		_px(2.0, -12.0 + dy + bob, 2.0, 3.0, ol)
		_px(-5.0, -12.0 + dy + bob, 1.0, 1.0, hi)
		_px(3.0, -12.0 + dy + bob, 1.0, 1.0, hi)
		_px(-2.0, -10.0 + dy, 3.0, 2.0, ol)
		_px(-1.0, -10.0 + dy, 1.0, 1.0, amb)


const CHIBI_BASE32_ACC_OVERRIDES: Dictionary = {
	"earth_popuh": "earth_cap",
	"midnight_popuh": "star_eyes",
	"gribunchik": "mushroom_hat",
	"labyrinth_trepuh_king": "twig_crown",
	"suetun": "lynx_tufts",
	"vnimun": "cozy_scarf",
	"veseluh": "twin_tufts",
	"star_snezhik": "star_crest",
	"super_snezh": "hero_cape",
	"sea_popuh": "shell_crest",
	"agent_puhpuher": "detective_hat",
	"rain_popuh": "raindrop_crest",
	"mnemo_popuh": "scroll_ribbon",
	"krasotun": "blossom_wreath",
	"lunar_popuh": "moon_crescent",
	"eclipse_popuh": "eclipse_scarf",
	"honey_popuh": "honey_crown",
}


var species_id: String = "player_baby"
var is_player_visual: bool = false
var use_detailed_art: bool = false
var is_moving: bool = false
var is_sleeping: bool = false
var is_flying: bool = false
var is_groomed_clean: bool = false
var turn_rig: Popushok3DAnimator.TurnRig
var photo_yaw_override: bool = false
var show_birthday_crown: bool = false:
	set(value):
		if show_birthday_crown == value:
			return
		show_birthday_crown = value
		_sync_birthday_crown_visibility()

var _body: Sprite2D
var _turn3d_body: Turn3DBodyCanvas
var _acc: Sprite2D
var _proc_acc: ProceduralAccessoryOverlay
var _wardrobe_overlay: WardrobeVisualOverlay
var _birthday_crown: BirthdayCrownOverlay
var _wardrobe_aura: CPUParticles2D
var _particles: CPUParticles2D
var _ambient_fx: CPUParticles2D
var _fly_sparkles: CPUParticles2D
var _fly_shadow: FlyGroundShadow
var _action_fx: ActionFxOverlay
var _run_dust: RunDustOverlay
var _run_dust_cd: float = 0.0
var _speech_bubble: SpeechBubbleScript
var _zzz: SleepZzzOverlay
var _base_tex: Texture2D
var _sleep_tex: Texture2D
var _fly_tex: Texture2D
var _custom_body_tex: Texture2D
var _palette_mat: ShaderMaterial
var _body_y_off: float = -11.0
var _turn3d_supported: bool = false
var _turn3d_has_front_portrait: bool = false
var _turn3d_y_off: float = -15.0
var _turn3d_draw_size: Vector2 = Vector2(36.0, 33.0)
var _turn3d_rig_species: String = "player_baby"
var _has_acc_tex: bool = false
var _last_override_accessory: String = ""
var _prev_global_pos: Vector2 = Vector2.INF
var _tracked_vel: Vector2 = Vector2.ZERO
var _explicit_move_vec: Vector2 = Vector2.ZERO
var _has_explicit_move_vec: bool = false

var _puff_timer: float = 0.0
var _blink_clock: float = 0.0
var _hop_clock: float = 0.0
var _sleep_clock: float = 0.0
var _fly_clock: float = 0.0
var _base_scale: float = 1.0
var _action_name: String = ""
var _action_timer: float = 0.0
var _action_duration: float = 0.0
var _action_dir: float = 1.0
var _action_flip_stage: int = 0


func _ready() -> void:
	_build_nodes()
	apply_species(species_id)


func _build_nodes() -> void:
	_base_tex = load(BASE_TEX_PATH)
	_sleep_tex = load(SLEEP_TEX_PATH)
	_fly_tex = load(FLY_TEX_PATH)

	_fly_shadow = FlyGroundShadow.new()
	_fly_shadow.visible = false
	_fly_shadow.z_index = -1
	add_child(_fly_shadow)

	_body = Sprite2D.new()
	_body.texture = _base_tex
	_body.hframes = 4
	_body.position = Vector2(0, _body_y_off)
	_palette_mat = ShaderMaterial.new()
	_palette_mat.shader = load(SHADER_PATH)
	_body.material = _palette_mat
	add_child(_body)

	_turn3d_body = Turn3DBodyCanvas.new()
	_turn3d_body.position = Vector2(0.0, _turn3d_y_off)
	_turn3d_body.visible = false
	add_child(_turn3d_body)

	_acc = Sprite2D.new()
	_acc.hframes = 4
	_acc.position = _body.position
	add_child(_acc)

	_proc_acc = ProceduralAccessoryOverlay.new()
	_proc_acc.position = _body.position
	_proc_acc.visible = false
	add_child(_proc_acc)

	_wardrobe_overlay = WardrobeVisualOverlay.new()
	_wardrobe_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_wardrobe_overlay.position = _body.position
	_wardrobe_overlay.scale = _body.scale
	_wardrobe_overlay.rotation = _body.rotation
	_wardrobe_overlay.flip_h = _body.flip_h
	_wardrobe_overlay.visible = false
	add_child(_wardrobe_overlay)

	_birthday_crown = BirthdayCrownOverlay.new()
	_birthday_crown.position = _body.position
	_birthday_crown.visible = show_birthday_crown
	add_child(_birthday_crown)

	_wardrobe_aura = CPUParticles2D.new()
	_wardrobe_aura.emitting = false
	_wardrobe_aura.amount = 6
	_wardrobe_aura.lifetime = 1.5
	_wardrobe_aura.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_wardrobe_aura.emission_rect_extents = Vector2(12.0, 8.0)
	_wardrobe_aura.gravity = Vector2(0.0, -7.0)
	_wardrobe_aura.initial_velocity_min = 2.0
	_wardrobe_aura.initial_velocity_max = 6.0
	_wardrobe_aura.scale_amount_min = 1.1
	_wardrobe_aura.scale_amount_max = 1.9
	SparkleFx.style(_wardrobe_aura, "star")
	_wardrobe_aura.position = Vector2(0.0, -13.0)
	add_child(_wardrobe_aura)

	_ambient_fx = CPUParticles2D.new()
	_ambient_fx.emitting = false
	_ambient_fx.amount = 4
	_ambient_fx.lifetime = 1.65
	_ambient_fx.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_ambient_fx.emission_rect_extents = Vector2(11.0, 6.0)
	_ambient_fx.gravity = Vector2(0.0, -7.0)
	_ambient_fx.initial_velocity_min = 1.5
	_ambient_fx.initial_velocity_max = 4.5
	_ambient_fx.scale_amount_min = 1.0
	_ambient_fx.scale_amount_max = 1.6
	SparkleFx.style(_ambient_fx, "sparkle")
	_ambient_fx.position = Vector2(0.0, -14.0)
	add_child(_ambient_fx)

	_particles = CPUParticles2D.new()
	_particles.emitting = false
	_particles.one_shot = true
	_particles.amount = 10
	_particles.lifetime = 0.55
	_particles.explosiveness = 0.9
	_particles.spread = 180.0
	_particles.gravity = Vector2(0, 18)
	_particles.initial_velocity_min = 14.0
	_particles.initial_velocity_max = 26.0
	_particles.scale_amount_min = 1.5
	_particles.scale_amount_max = 2.5
	SparkleFx.style(_particles, "star")
	_particles.position = Vector2(0, -12)
	add_child(_particles)

	_fly_sparkles = CPUParticles2D.new()
	_fly_sparkles.emitting = false
	_fly_sparkles.amount = 6
	_fly_sparkles.lifetime = 0.7
	_fly_sparkles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_fly_sparkles.emission_rect_extents = Vector2(9.0, 4.0)
	_fly_sparkles.gravity = Vector2(0.0, 12.0)
	_fly_sparkles.initial_velocity_min = 3.0
	_fly_sparkles.initial_velocity_max = 8.0
	_fly_sparkles.scale_amount_min = 1.0
	_fly_sparkles.scale_amount_max = 1.6
	_fly_sparkles.color = Color(1.0, 0.94, 0.68, 0.85)
	SparkleFx.style(_fly_sparkles, "sparkle")
	_fly_sparkles.position = Vector2(0.0, -16.0)
	add_child(_fly_sparkles)

	_speech_bubble = SpeechBubbleScript.new()
	_speech_bubble.z_index = 25
	_speech_bubble.visible = false
	add_child(_speech_bubble)

	_zzz = SleepZzzOverlay.new()
	_zzz.z_index = 12
	_zzz.visible = false
	add_child(_zzz)

	_action_fx = ActionFxOverlay.new()
	_action_fx.z_index = 14
	_action_fx.visible = false
	add_child(_action_fx)

	_run_dust = RunDustOverlay.new()
	_run_dust.z_index = -1
	_run_dust.visible = false
	add_child(_run_dust)


func _configure_ambient_fx(fx_kind: String) -> void:
	if _ambient_fx == null:
		return
	var style_kind: String = ""
	match fx_kind:
		"petals":
			_ambient_fx.color = Color(1.0, 0.72, 0.84, 0.82)
			_ambient_fx.gravity = Vector2(3.0, 8.0)
			_ambient_fx.amount = 4
			style_kind = "petal"
		"violet_motes":
			_ambient_fx.color = Color(0.76, 0.62, 1.0, 0.82)
			_ambient_fx.gravity = Vector2(0.0, -8.0)
			_ambient_fx.amount = 4
			style_kind = "glint"
		"herbal_motes":
			_ambient_fx.color = Color(0.56, 0.94, 0.68, 0.80)
			_ambient_fx.gravity = Vector2(0.0, -7.0)
			_ambient_fx.amount = 4
			style_kind = "glint"
		"mint_notes":
			_ambient_fx.color = Color(0.68, 0.98, 0.82, 0.82)
			_ambient_fx.gravity = Vector2(1.5, -8.0)
			_ambient_fx.amount = 4
			style_kind = "sparkle"
		"sun_motes":
			_ambient_fx.color = Color(1.0, 0.88, 0.42, 0.88)
			_ambient_fx.gravity = Vector2(0.0, -9.0)
			_ambient_fx.amount = 5
			style_kind = "star"
		"marsh_wisps":
			_ambient_fx.color = Color(0.46, 1.0, 0.80, 0.88)
			_ambient_fx.gravity = Vector2(-1.5, -8.0)
			_ambient_fx.amount = 5
			style_kind = "orb"
		"bog_spores":
			_ambient_fx.color = Color(0.62, 0.96, 0.78, 0.78)
			_ambient_fx.gravity = Vector2(0.0, -6.0)
			_ambient_fx.amount = 4
			style_kind = "orb"
		"ember_motes":
			_ambient_fx.color = Color(1.0, 0.54, 0.20, 0.90)
			_ambient_fx.gravity = Vector2(0.0, -11.0)
			_ambient_fx.amount = 5
			style_kind = "ember"
		"bramble_leaves":
			_ambient_fx.color = Color(0.66, 0.56, 0.42, 0.74)
			_ambient_fx.gravity = Vector2(2.0, 10.0)
			_ambient_fx.amount = 3
			style_kind = "petal"
		"clean_sparkle":
			_ambient_fx.color = Color(1.0, 0.95, 0.68, 0.85)
			_ambient_fx.gravity = Vector2(0.0, -9.0)
			_ambient_fx.amount = 5
			style_kind = "star"
		"aurora_motes":
			_ambient_fx.color = Color(0.46, 0.98, 0.88, 0.88)
			_ambient_fx.gravity = Vector2(1.0, -8.0)
			_ambient_fx.amount = 5
			style_kind = "star"
		"snow_sparkles":
			_ambient_fx.color = Color(0.84, 0.96, 1.0, 0.86)
			_ambient_fx.gravity = Vector2(0.0, -6.0)
			_ambient_fx.amount = 4
			style_kind = "snowflake"
		"earth_lantern":
			_ambient_fx.color = Color(1.0, 0.84, 0.40, 0.86)
			_ambient_fx.gravity = Vector2(0.0, -7.0)
			_ambient_fx.amount = 4
			style_kind = "orb"
		"starlight_motes":
			_ambient_fx.color = Color(0.76, 0.90, 1.0, 0.88)
			_ambient_fx.gravity = Vector2(0.0, -8.0)
			_ambient_fx.amount = 5
			style_kind = "star"
		"mushroom_spores":
			_ambient_fx.color = Color(1.0, 0.90, 0.64, 0.82)
			_ambient_fx.gravity = Vector2(1.2, -5.0)
			_ambient_fx.amount = 4
			style_kind = "orb"
		"sea_bubbles":
			_ambient_fx.color = Color(0.62, 0.96, 1.0, 0.88)
			_ambient_fx.gravity = Vector2(0.5, -10.0)
			_ambient_fx.amount = 5
			style_kind = "orb"
		_:
			_ambient_fx.emitting = false
			return
	_ambient_fx.scale_amount_min = 1.0
	_ambient_fx.scale_amount_max = 1.6
	_ambient_fx.angular_velocity_min = 0.0
	_ambient_fx.angular_velocity_max = 0.0
	_ambient_fx.material = null
	SparkleFx.style(_ambient_fx, style_kind)
	_ambient_fx.emitting = true


func _apply_palette(pal: Dictionary) -> void:
	if _palette_mat == null or pal.is_empty():
		return
	for key in [
		"outline", "fur_hi", "fur_mid", "fur_sh",
		"ear_in", "blush", "eye_dk", "eye_mid", "eye_lt",
		"nose", "mouth", "wing_lt", "wing_md", "wing_ol",
		"sparkle_1", "sparkle_2"
	]:
		if pal.has(key):
			_palette_mat.set_shader_parameter("u_" + key, Color(str(pal[key])))


func apply_species(new_species_id: String, override_accessory: String = "") -> void:
	species_id = new_species_id
	_last_override_accessory = override_accessory
	if _body == null:
		return

	var cfg := DataRegistry.get_popushok(species_id)
	if cfg.is_empty():
		return

	_base_scale = float(cfg.get("scale", 1.0))
	scale = Vector2(_base_scale, _base_scale)

	var pal: Dictionary = cfg.get("clean_palette", cfg.get("palette", {})) if (is_groomed_clean and cfg.has("clean_palette")) else cfg.get("palette", {})
	_apply_palette(pal)

	var body_path := str(cfg.get("body_sprite", ""))
	var force_chibi_base32: bool = (not use_detailed_art) and CHIBI_BASE32_ACC_OVERRIDES.has(species_id)
	if species_id == "otsi":
		_custom_body_tex = OTSI_NORMAL_TEX
		_body_y_off = float(cfg.get("body_offset_y", -28.0))
		if not is_sleeping and not is_flying:
			_body.material = null
			_body.texture = _custom_body_tex
			_body.hframes = 4
	elif not force_chibi_base32 and not body_path.is_empty() and ResourceLoader.exists(body_path):
		_custom_body_tex = load(body_path)
		_body_y_off = float(cfg.get("body_offset_y", -15.0))
		if not is_sleeping and not is_flying:
			_body.material = null
			_body.texture = _custom_body_tex
			_body.hframes = 4
	else:
		_custom_body_tex = null
		_body_y_off = -11.0
		_body.material = _palette_mat
		if not is_sleeping and not is_flying:
			_body.texture = _base_tex
			_body.hframes = 4

	_body.position = Vector2(0.0, _body_y_off)

	var acc_name := override_accessory if not override_accessory.is_empty() else str(cfg.get("accessory", "none"))
	if acc_name == "none" and force_chibi_base32:
		acc_name = str(CHIBI_BASE32_ACC_OVERRIDES.get(species_id, "none"))
	var acc_path := "res://assets/original/sprites/accessories/%s_32x32.png" % acc_name
	_has_acc_tex = false
	if ResourceLoader.exists(acc_path) and acc_name != "none":
		_acc.texture = load(acc_path)
		_acc.visible = true
		_has_acc_tex = true
		if _proc_acc != null:
			_proc_acc.accessory_id = ""
			_proc_acc.visible = false
	elif ProceduralAccessoryOverlay.SUPPORTED_ACCESSORIES.has(acc_name):
		_acc.visible = false
		if _proc_acc != null:
			_proc_acc.accessory_id = acc_name
			_proc_acc.is_clean = is_groomed_clean
			_proc_acc.position = _body.position
			_proc_acc.visible = true
			_proc_acc.queue_redraw()
	else:
		_acc.visible = false
		if _proc_acc != null:
			_proc_acc.accessory_id = ""
			_proc_acc.visible = false
	_acc.position = _body.position

	_refresh_turn3d_setup(override_accessory)
	_configure_ambient_fx("clean_sparkle" if is_groomed_clean else str(cfg.get("ambient_fx", "none")))
	_particles.color = Color(str(pal.get("sparkle_2", "#ffffff")))
	_sync_birthday_crown_visibility()
	if is_player_visual:
		refresh_player_wardrobe()


static func _is_humanoid_species(sp_id: String) -> bool:
	return (
		sp_id == "otsi"
		or sp_id == "larn"
		or sp_id == "swamp_master"
		or sp_id.begins_with("otsi_")
		or sp_id.begins_with("larn_")
		or sp_id.begins_with("swamp_master_")
	)


static func _load_tex_safe(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if ResourceLoader.exists(path):
		var res: Resource = load(path)
		if res is Texture2D:
			return res as Texture2D
	return null


func _refresh_turn3d_setup(override_accessory: String = "") -> void:
	if _turn3d_body == null:
		return
	if _is_humanoid_species(species_id):
		_turn3d_supported = false
		_turn3d_has_front_portrait = false
		_turn3d_body.visible = false
		if _body != null:
			_body.visible = true
		if _acc != null:
			_acc.visible = _has_acc_tex
		return

	_turn3d_supported = true
	var rig_sp: String = species_id
	var front_path: String = ""
	var is_wash_sheet: bool = false

	if is_player_visual:
		if FluffSystem.is_trepuh_state() or species_id == "trepuh_state":
			rig_sp = "trepuh_muddy"
			front_path = "res://assets/original/ui/wash_trepuh_muddy.png"
			is_wash_sheet = true
		elif FluffSystem.is_gold_crown() or species_id == "player_gold" or override_accessory == "crown_gold":
			rig_sp = "player_gold"
			front_path = "res://assets/original/ui/portrait_player_gold.png"
		else:
			rig_sp = "player_baby"
			front_path = "res://assets/original/ui/portrait_player_baby.png"
	else:
		var is_trepuh_sp: bool = (
			species_id == "wild_trepuh"
			or species_id == "trepuh_state"
			or species_id.ends_with("_trepuh")
		)
		if is_groomed_clean and is_trepuh_sp:
			rig_sp = "trepuh_clean"
			front_path = "res://assets/original/ui/wash_trepuh_clean.png"
			is_wash_sheet = true
		elif species_id == "wild_trepuh" or species_id == "trepuh_state":
			rig_sp = "trepuh_muddy"
			front_path = "res://assets/original/ui/wash_trepuh_muddy.png"
			is_wash_sheet = true
		elif species_id == "player_gold" or (species_id == "player_baby" and override_accessory == "crown_gold"):
			rig_sp = "player_gold"
			front_path = "res://assets/original/ui/portrait_player_gold.png"
		elif species_id == "snezhik" and override_accessory == "none":
			rig_sp = "snezhik_nostar"
			front_path = "res://assets/original/ui/portrait_snezhik_nostar.png"
		else:
			rig_sp = "trepuh_clean" if (is_groomed_clean and species_id == "labyrinth_trepuh_king") else species_id
			var cand_path: String = "res://assets/original/ui/portrait_%s.png" % species_id
			if ResourceLoader.exists(cand_path):
				front_path = cand_path

	_turn3d_rig_species = rig_sp
	if turn_rig == null:
		turn_rig = Popushok3DAnimator.TurnRig.new(rig_sp, 1.0)
		turn_rig.auto_face_velocity = false
		turn_rig.set_yaw_direct(0.0)
	else:
		turn_rig.apply_species_palette(rig_sp)
		turn_rig.auto_face_velocity = false

	var f_tex: Texture2D = _load_tex_safe(front_path)
	var b_tex: Texture2D = null
	var t_tex: Texture2D = null
	if f_tex != null and not is_wash_sheet:
		var base_p: String = front_path.trim_suffix(".png")
		b_tex = _load_tex_safe("%s_blink.png" % base_p)
		t_tex = _load_tex_safe("%s_talk.png" % base_p)

	_turn3d_has_front_portrait = (f_tex != null)
	if is_wash_sheet:
		_turn3d_draw_size = Vector2(38.0, 36.0)
		_turn3d_y_off = -16.0
	elif species_id == "midnight_popuh":
		_turn3d_draw_size = Vector2(34.0, 34.0)
		_turn3d_y_off = -15.0
	else:
		_turn3d_draw_size = Vector2(36.0, 33.0)
		_turn3d_y_off = -15.0

	_turn3d_body.rig = turn_rig
	_turn3d_body.front_tex = f_tex
	_turn3d_body.blink_tex = b_tex
	_turn3d_body.talk_tex = t_tex
	_turn3d_body.draw_size = _turn3d_draw_size
	_turn3d_body.is_sleeping = is_sleeping
	_turn3d_body.body_modulate = Color(1.10, 1.08, 1.06, 1.0) if is_groomed_clean else Color.WHITE
	_turn3d_body.position = Vector2(0.0, _turn3d_y_off)
	_sync_turn3d_visibility()
	_turn3d_body.queue_redraw()


func _is_turn3d_showing() -> bool:
	if not use_detailed_art:
		return false
	if not _turn3d_supported or turn_rig == null:
		return false
	if is_sleeping:
		return _turn3d_has_front_portrait
	if _turn3d_has_front_portrait:
		return true
	var abs_y: float = absf(wrapf(turn_rig.yaw, -PI, PI))
	return abs_y >= 0.3927


func _sync_turn3d_visibility() -> void:
	var show_3d: bool = _is_turn3d_showing()
	if _turn3d_body != null:
		_turn3d_body.visible = show_3d
	if _body != null:
		_body.visible = not show_3d
	if _acc != null:
		_acc.visible = _has_acc_tex and (not show_3d)
	if _proc_acc != null and not _proc_acc.accessory_id.is_empty():
		var show_proc: bool = true
		if show_3d and turn_rig != null:
			var abs_y: float = absf(wrapf(turn_rig.yaw, -PI, PI))
			if _turn3d_has_front_portrait and abs_y < 0.3927 and _proc_acc.accessory_id == "detective_hat":
				show_proc = false
			elif _proc_acc.accessory_id == "star_eyes" and cos(turn_rig.yaw) < 0.25:
				show_proc = false
		_proc_acc.visible = show_proc


func set_move_vector(v: Vector2) -> void:
	_explicit_move_vec = v
	_has_explicit_move_vec = true


func set_photo_yaw(yaw_rad: float) -> void:
	photo_yaw_override = true
	if turn_rig != null:
		turn_rig.set_yaw_direct(yaw_rad)
		if absf(sin(yaw_rad)) > 0.05:
			set_facing(1.0 if sin(yaw_rad) >= 0.0 else -1.0)
	_sync_turn3d_visibility()
	if _turn3d_body != null:
		_turn3d_body.queue_redraw()


func clear_photo_yaw() -> void:
	photo_yaw_override = false


func trigger_3d_spin(turns: float = 1.0, dir: float = 1.0) -> void:
	if turn_rig != null:
		turn_rig.trigger_spin(turns, dir, 10.5)
	_sync_turn3d_visibility()
	if _turn3d_body != null:
		_turn3d_body.queue_redraw()


func _sync_birthday_crown_visibility() -> void:
	if _birthday_crown == null:
		return
	_birthday_crown.visible = show_birthday_crown
	if _is_turn3d_showing():
		_birthday_crown.head_top_y = -_turn3d_draw_size.y * 0.40
	elif _custom_body_tex != null:
		_birthday_crown.head_top_y = -float(_custom_body_tex.get_height()) * 0.44
	else:
		_birthday_crown.head_top_y = -9.5
	if show_birthday_crown:
		_birthday_crown.queue_redraw()


func refresh_player_wardrobe() -> void:
	if not is_player_visual or _wardrobe_overlay == null:
		return
	var eq: Dictionary = FluffSystem.equipped_wardrobe
	var head_id := str(eq.get("head", ""))
	var neck_id := str(eq.get("neck", ""))
	var face_id := str(eq.get("face", ""))
	var paws_id := str(eq.get("paws", ""))
	var aura_id := str(eq.get("aura", ""))
	_wardrobe_overlay.head_id = head_id
	_wardrobe_overlay.neck_id = neck_id
	_wardrobe_overlay.face_id = face_id
	_wardrobe_overlay.paws_id = paws_id
	if _body != null:
		_wardrobe_overlay.flip_h = _body.flip_h
		_wardrobe_overlay.scale = _body.scale
		_wardrobe_overlay.rotation = _body.rotation
	_wardrobe_overlay.visible = not (head_id.is_empty() and neck_id.is_empty() and face_id.is_empty() and paws_id.is_empty())
	_wardrobe_overlay.queue_redraw()
	if _wardrobe_aura != null:
		var acfg: Dictionary = WardrobeArt.get_aura_config(aura_id)
		if acfg.is_empty():
			_wardrobe_aura.emitting = false
		else:
			var aura_col: Color = acfg.get("primary", Color.WHITE)
			var aura_grav: Vector2 = acfg.get("gravity", Vector2(0.0, -7.0))
			_wardrobe_aura.color = aura_col
			_wardrobe_aura.gravity = aura_grav
			_wardrobe_aura.amount = int(acfg.get("amount", 6))
			var aura_style: String = "star"
			match aura_id:
				"meadow_pollen":
					aura_style = "glint"
				"rose_petals":
					aura_style = "petal"
				"marsh_fireflies", "swamp_dome_aura", "rainbow_bubbles_aura":
					aura_style = "orb"
				_:
					aura_style = "star"
			_wardrobe_aura.scale_amount_min = 1.1
			_wardrobe_aura.scale_amount_max = 1.9
			_wardrobe_aura.angular_velocity_min = 0.0
			_wardrobe_aura.angular_velocity_max = 0.0
			_wardrobe_aura.material = null
			SparkleFx.style(_wardrobe_aura, aura_style)
			_wardrobe_aura.emitting = true


func set_groomed_clean(clean: bool) -> void:
	is_groomed_clean = clean
	var cfg := DataRegistry.get_popushok(species_id)
	if cfg.has("clean_palette"):
		var target_pal: Dictionary = cfg.get("clean_palette", {}) if clean else cfg.get("palette", {})
		_apply_palette(target_pal)
		if _particles != null and not target_pal.is_empty():
			_particles.color = Color(str(target_pal.get("sparkle_2", "#ffffff")))
	if _body != null:
		_body.modulate = Color(1.12, 1.10, 1.08, 1.0) if clean else Color.WHITE
	if _proc_acc != null:
		_proc_acc.is_clean = clean
		if _proc_acc.visible:
			_proc_acc.queue_redraw()
	_refresh_turn3d_setup(_last_override_accessory)
	if clean:
		_configure_ambient_fx("clean_sparkle")
	else:
		_configure_ambient_fx(str(cfg.get("ambient_fx", "none")))


func trigger_puff(phrase: String = "") -> void:
	_puff_timer = 0.65
	if turn_rig != null:
		turn_rig.trigger_hop_squash(0.92, 1.08)
	_particles.restart()
	_particles.emitting = true
	if not phrase.is_empty():
		show_speech(phrase)


func play_action(action_name: String, duration: float = 0.95, focus_dir_x: float = 0.0) -> void:
	if is_sleeping:
		return
	_action_name = action_name
	_action_duration = maxf(0.25, duration)
	_action_timer = _action_duration
	_action_flip_stage = 0
	if absf(focus_dir_x) > 0.05:
		set_facing(focus_dir_x)
	_action_dir = -1.0 if (_body != null and _body.flip_h) else 1.0
	if _turn3d_supported and turn_rig != null and not photo_yaw_override:
		if action_name == "skate_spin":
			turn_rig.trigger_spin(1.0, _action_dir, TAU / maxf(0.35, _action_duration))
		elif action_name == "greet" or action_name == "play" or action_name == "treasure":
			turn_rig.trigger_hop_squash(0.93, 1.07)
	if _action_fx != null:
		_action_fx.visible = true
		_action_fx.action_name = _action_name
		_action_fx.facing_dir = _action_dir
		_action_fx.progress = 0.0
		_action_fx.elapsed = 0.0
		_action_fx.queue_redraw()


func clear_action() -> void:
	_action_timer = 0.0
	_action_name = ""
	if _action_fx != null:
		_action_fx.visible = false
		_action_fx.action_name = ""
	if _body != null:
		_body.position.x = 0.0
		_body.rotation = 0.0
	if _turn3d_body != null:
		_turn3d_body.position.x = 0.0
		_turn3d_body.extra_rot = 0.0
		if _turn3d_body.visible:
			_turn3d_body.queue_redraw()
	if _acc != null:
		_acc.position.x = 0.0
		_acc.rotation = 0.0
	if _proc_acc != null:
		_proc_acc.position.x = 0.0
		_proc_acc.rotation = 0.0
	if _wardrobe_overlay != null:
		_wardrobe_overlay.position.x = 0.0
		_wardrobe_overlay.rotation = 0.0
	if _birthday_crown != null:
		_birthday_crown.position.x = 0.0
		_birthday_crown.rotation = 0.0


func _get_speech_theme_kind() -> String:
	if is_groomed_clean:
		return "royal" if species_id == "labyrinth_trepuh_king" else "forest"
	match species_id:
		"wild_trepuh", "trepuh_state", "healer_trepuh", "bramble_trepuh", "plum_trepuh", "bog_trepuh", "pine_trepuh", "sleepy_trepuh", "grove_trepuh", "bog_berry_trepuh", "labyrinth_trepuh_king":
			return "trepuh"
		"otsi", "fire_popuh":
			return "fire"
		"larn", "snezhik", "frost_elder", "aurora_snezhik", "pine_snezhik", "super_snezh", "sea_popuh":
			return "snow"
		"swamp_master":
			return "swamp"
		"player_baby", "player_gold", "royal_popuh":
			return "royal"
		_:
			return "forest"


func is_speech_visible() -> bool:
	return _speech_bubble != null and _speech_bubble.visible


func _update_speech_bubble(delta: float, body_y: float, cur_scale: Vector2) -> void:
	if _speech_bubble == null or not _speech_bubble.visible:
		return
	var head_clearance := 14.5
	if _turn3d_body != null and _turn3d_body.visible:
		head_clearance = maxf(16.5, _turn3d_draw_size.y * 0.5 + 4.0)
	elif not is_sleeping:
		if _custom_body_tex != null:
			var frame_h := float(_custom_body_tex.get_height())
			head_clearance = maxf(14.5, frame_h * 0.5 + 3.0)
		elif _base_tex != null:
			var base_h := float(_base_tex.get_height())
			head_clearance = maxf(14.5, base_h * 0.5 + 3.0)
	var anchor_y := body_y - head_clearance
	_speech_bubble.update_bubble(delta, Vector2(0.0, anchor_y), cur_scale)


func show_speech(text: String, duration: float = 1.8) -> void:
	if _speech_bubble == null:
		return
	_speech_bubble.show_bubble(text, duration, _get_speech_theme_kind())
	var active_base_y: float = _turn3d_y_off if _is_turn3d_showing() else _body_y_off
	var start_body_y := -19.0 if is_flying else (-11.0 if is_sleeping else active_base_y)
	_update_speech_bubble(0.0, start_body_y, scale)


func set_sleeping(sleeping: bool) -> void:
	is_sleeping = sleeping
	_sleep_clock = 0.0
	if sleeping:
		clear_action()
		if is_flying:
			is_flying = false
	var use_3d_sleep: bool = sleeping and use_detailed_art and _turn3d_supported and turn_rig != null and _turn3d_has_front_portrait
	var rest_tex := _custom_body_tex if _custom_body_tex != null else _base_tex
	if _body != null:
		_body.frame = 0
		if sleeping and not use_3d_sleep and _sleep_tex != null:
			_body.material = _palette_mat
			_body.texture = _sleep_tex
			_body.hframes = 2
		else:
			_body.texture = _fly_tex if is_flying else rest_tex
			_body.material = _palette_mat if (is_flying or _custom_body_tex == null) else null
			_body.hframes = 4
	if turn_rig != null:
		if sleeping:
			turn_rig.blink_timer = 0.35
			turn_rig.target_yaw = 0.0
			turn_rig.spin_remaining = 0.0
		else:
			turn_rig.blink_timer = 0.0
			turn_rig.next_blink = randf_range(1.6, 3.6)
	if _turn3d_body != null:
		_turn3d_body.is_sleeping = sleeping
		if not sleeping:
			_turn3d_body.position = Vector2(0.0, _turn3d_y_off)
	if _fly_shadow != null:
		_fly_shadow.visible = is_flying and not sleeping
	if _fly_sparkles != null:
		_fly_sparkles.emitting = is_flying and not sleeping
	if _acc != null:
		_acc.frame = 0
		if not sleeping:
			_acc.position = Vector2(0.0, _body_y_off)
	if _proc_acc != null:
		_proc_acc.is_sleeping_pose = sleeping and not use_3d_sleep
		_proc_acc.frame_idx = 0
		if not sleeping:
			_proc_acc.position = Vector2(0.0, _body_y_off)
		if _proc_acc.visible:
			_proc_acc.queue_redraw()
	if _wardrobe_overlay != null:
		_wardrobe_overlay.is_sleeping_pose = sleeping and not use_3d_sleep
		_wardrobe_overlay.hide_face = false
		_wardrobe_overlay.frame_idx = 0
		if not sleeping and _body != null:
			var trep_shift: Vector2 = Vector2(0.0, -2.0) if species_id == "trepuh_state" else Vector2.ZERO
			_wardrobe_overlay.position = Vector2(0.0, _body_y_off) + trep_shift
		_wardrobe_overlay.queue_redraw()
	if _zzz != null:
		_zzz.active = sleeping
		_zzz.visible = sleeping
		_zzz.position = Vector2(0.0, -8.0) if use_3d_sleep else Vector2.ZERO
		_zzz.t = 0.0
	_sync_turn3d_visibility()
	if _turn3d_body != null and _turn3d_body.visible:
		_turn3d_body.queue_redraw()
	_sync_birthday_crown_visibility()


func set_flying(flying: bool) -> void:
	is_flying = flying
	_fly_clock = 0.0
	if is_sleeping:
		return
	var rest_tex := _custom_body_tex if _custom_body_tex != null else _base_tex
	if _body != null:
		_body.texture = _fly_tex if (flying and _fly_tex != null) else rest_tex
		_body.material = _palette_mat if ((flying and _fly_tex != null) or _custom_body_tex == null) else null
		_body.hframes = 4
		_body.frame = 0
	if _fly_shadow != null:
		_fly_shadow.visible = flying
	if _fly_sparkles != null:
		_fly_sparkles.emitting = flying
	if _acc != null:
		_acc.frame = 0
	_sync_turn3d_visibility()


func set_facing(dir_x: float) -> void:
	if absf(dir_x) > 0.05:
		var want_flip: bool = dir_x < 0.0
		_body.flip_h = want_flip
		_acc.flip_h = want_flip
		if _proc_acc != null:
			if _proc_acc.flip_h != want_flip:
				_proc_acc.flip_h = want_flip
				if _proc_acc.visible:
					_proc_acc.queue_redraw()
		if _wardrobe_overlay != null:
			_wardrobe_overlay.scale = _body.scale
			if _wardrobe_overlay.flip_h != want_flip:
				_wardrobe_overlay.flip_h = want_flip
				_wardrobe_overlay.queue_redraw()
		if _turn3d_supported and turn_rig != null and not photo_yaw_override and _tracked_vel.length() <= 10.0:
			turn_rig.set_facing(dir_x, 0.85)


func _step_turn3d_rig(delta: float, action_active: bool) -> String:
	# Auto-derive smooth 2D world velocity from parent/self global_position delta (works for Player & all NPCs!)
	var cur_gpos: Vector2 = global_position
	var derived_vel: Vector2 = Vector2.ZERO
	if _prev_global_pos != Vector2.INF and delta > 0.0001:
		var dp: Vector2 = cur_gpos - _prev_global_pos
		if dp.length_squared() <= 14400.0:
			derived_vel = dp / delta
	_prev_global_pos = cur_gpos

	var active_vel: Vector2 = _explicit_move_vec if _has_explicit_move_vec else derived_vel
	_has_explicit_move_vec = false
	_tracked_vel = _tracked_vel.lerp(active_vel, clampf(delta * 16.0, 0.0, 1.0))

	if not _turn3d_supported or turn_rig == null:
		return "idle"

	var speed: float = _tracked_vel.length()
	var par: Node = get_parent()
	var is_skating: bool = false
	if par != null:
		var sk_v: Variant = par.get("ice_skating_mode")
		if sk_v is bool and (sk_v as bool):
			is_skating = true

	var rig_mode: String = "idle"
	if is_flying:
		rig_mode = "fly"
	elif action_active and _action_name == "sing":
		rig_mode = "sing"
	elif action_active and (_action_name == "play" or _action_name == "greet" or _action_name == "treasure"):
		rig_mode = "hop"
	elif is_skating and (is_moving or speed > 10.0):
		rig_mode = "skate"
	elif is_moving or speed > 10.0:
		rig_mode = "run" if speed >= 58.0 else "walk"

	# Drive true 8-direction 360-degree heading from live 2D movement velocity!
	if not photo_yaw_override and not turn_rig.is_spinning():
		if speed > 10.0:
			var heading_yaw: float = atan2(_tracked_vel.x, _tracked_vel.y)
			turn_rig.target_yaw = heading_yaw
			if absf(_tracked_vel.x) > 4.0:
				turn_rig.facing_sign = 1.0 if _tracked_vel.x >= 0.0 else -1.0
				var flip_now: bool = _tracked_vel.x < 0.0
				if _body != null:
					_body.flip_h = flip_now
				if _acc != null:
					_acc.flip_h = flip_now

	turn_rig.step(delta, Vector2.INF, rig_mode, speed if (is_moving or speed > 10.0) else 0.0)
	if speed > 10.0 and absf(_tracked_vel.x) < 6.0:
		turn_rig.vel.x = lerpf(turn_rig.vel.x, 0.0, clampf(delta * 14.0, 0.0, 1.0))
	return rig_mode


func _process(delta: float) -> void:
	_blink_clock += delta

	var frame_idx := 0
	var sx := _base_scale
	var sy := _base_scale
	var y_off := _body_y_off

	if is_sleeping:
		_prev_global_pos = global_position
		_tracked_vel = Vector2.ZERO
		if _run_dust != null and _run_dust.visible:
			_run_dust.puffs.clear()
			_run_dust.visible = false
		_sync_turn3d_visibility()
		var show_3d_sleep: bool = _turn3d_body != null and _turn3d_body.visible
		_sleep_clock += delta * 2.1
		var breath := sin(_sleep_clock)
		frame_idx = 1 if breath > 0.15 else 0
		sx = _base_scale
		sy = _base_scale
		if show_3d_sleep and _turn3d_body != null:
			var sleep_y: float = _turn3d_y_off + 3.0
			if turn_rig != null:
				turn_rig.blink_timer = 0.35
				turn_rig.target_yaw = 0.0
				turn_rig.yaw = lerpf(turn_rig.yaw, 0.0, clampf(delta * 8.0, 0.0, 1.0))
				turn_rig.hop_px = lerpf(turn_rig.hop_px, 0.0, clampf(delta * 10.0, 0.0, 1.0))
				turn_rig.tilt_rad = 0.0
				turn_rig.squash = Vector2.ONE
				turn_rig.idle_clock += delta * 0.45
			_turn3d_body.position = Vector2(0.0, sleep_y)
			_turn3d_body.anim_mode = "idle"
			_turn3d_body.extra_rot = 0.0
			_turn3d_body.is_talking = false
			_turn3d_body.is_sleeping = true
			_turn3d_body.draw_shadow = true
			_turn3d_body.draw_paws = false
			_turn3d_body.queue_redraw()
			_sync_wardrobe_overlay(_turn3d_body.position, 0.0, 0, true, delta, true)
			y_off = sleep_y
		else:
			y_off = -11.0
			_body.frame = frame_idx
			_acc.frame = 0
			_body.position = Vector2(0.0, y_off)
			_body.rotation = 0.0
			_acc.position = Vector2(0.0, y_off + (4.0 if frame_idx == 1 else 5.0))
			_acc.rotation = 0.0
			_sync_wardrobe_overlay(_body.position, 0.0, frame_idx, true, delta, false)
		scale = Vector2(sx, sy)
		if _zzz != null:
			_zzz.position = Vector2(0.0, -8.0) if show_3d_sleep else Vector2.ZERO
			_zzz.t += delta
			_zzz.queue_redraw()
		_update_speech_bubble(delta, y_off, Vector2(sx, sy))
		return

	var dx_off := 0.0
	var dy_off := 0.0
	var rot := 0.0
	var sx_mul := 1.0
	var sy_mul := 1.0
	var override_frame := -1
	var action_active := false

	if _action_timer > 0.0 and not _action_name.is_empty():
		action_active = true
		_action_timer = maxf(0.0, _action_timer - delta)
		var t := _action_duration - _action_timer
		var p := clampf(t / maxf(0.01, _action_duration), 0.0, 1.0)
		var env := sin(p * PI)
		match _action_name:
			"dig":
				var sw := sin(t * 22.0)
				dx_off = _action_dir * sw * 1.4
				dy_off = absf(sw) * 1.4
				rot = _action_dir * sw * 0.18
				sx_mul = 1.0 + absf(sw) * 0.08
				sy_mul = 1.0 - absf(sw) * 0.10
				override_frame = 2 if sw > 0.0 else 0
				var stage := int(floorf(p * 3.0))
				if stage != _action_flip_stage:
					_action_flip_stage = stage
					set_facing(_action_dir if stage % 2 == 0 else -_action_dir)
			"bath":
				var bob := sin(t * 9.0)
				dx_off = sin(t * 5.0) * 1.4
				dy_off = 2.0 + bob * 1.5
				rot = cos(t * 5.0) * 0.10
				sx_mul = 1.0 + bob * 0.06
				sy_mul = 1.0 - bob * 0.06
				override_frame = 3 if sin(t * 4.5) > 0.2 else 2
			"shake_dry":
				var sh := sin(t * 40.0)
				dx_off = sh * 1.8
				rot = sh * 0.22 * env
				sx_mul = 1.0 + 0.12 * env
				sy_mul = 1.0 - 0.10 * env
				override_frame = 3
			"eat":
				var chomp := absf(sin(t * 18.0))
				dy_off = chomp * 1.5
				rot = _action_dir * chomp * 0.08
				sx_mul = 1.0 + chomp * 0.07
				sy_mul = 1.0 - chomp * 0.07
				override_frame = 3 if chomp > 0.45 else 0
			"tummy_ache":
				var sw := sin(t * 10.0)
				dx_off = sw * 1.6 * env
				dy_off = 2.2 * env
				rot = sw * 0.16 * env
				sx_mul = 1.0 + 0.10 * env
				sy_mul = 1.0 - 0.11 * env
				override_frame = 1
			"drink_tea":
				var sip := sin(p * PI * 2.0)
				dx_off = _action_dir * maxf(0.0, sip) * 1.5
				dy_off = -maxf(0.0, -sip) * 1.0
				rot = _action_dir * sip * 0.12
				sx_mul = 1.0 - sin(p * PI) * 0.04
				sy_mul = 1.0 + sin(p * PI) * 0.05
				override_frame = 1 if sip > 0.25 else 3
			"sing":
				var sway := sin(t * 7.5)
				var pulse := absf(sin(t * 11.0))
				dy_off = -pulse * 3.5
				rot = sway * 0.14
				sx_mul = 1.0 - pulse * 0.07
				sy_mul = 1.0 + pulse * 0.09
				override_frame = 3 if pulse > 0.35 else 2
			"groom":
				var hop := absf(sin(t * 12.0))
				dy_off = -hop * 2.8
				rot = sin(t * 10.0) * 0.13
				sx_mul = 1.0 - hop * 0.06
				sy_mul = 1.0 + hop * 0.08
				override_frame = 3 if hop > 0.5 else 2
				var gstage := int(floorf(p * 4.0))
				if gstage != _action_flip_stage:
					_action_flip_stage = gstage
					set_facing(_action_dir if gstage % 2 == 0 else -_action_dir)
			"play":
				var bounce := absf(sin(p * PI * 3.0))
				dy_off = -bounce * 5.0
				rot = sin(p * PI * 3.0) * 0.18
				sx_mul = 1.0 - bounce * 0.08
				sy_mul = 1.0 + bounce * 0.10
				override_frame = 2 if bounce > 0.4 else 3
			"study":
				var nod := sin(p * PI * 2.5)
				rot = _action_dir * 0.12 * (1.0 - p * 0.4) + nod * 0.05
				if p > 0.58:
					dy_off = -sin((p - 0.58) / 0.42 * PI) * 3.5
					override_frame = 3
				else:
					override_frame = 1 if nod > 0.2 else 0
			"sniff":
				var sniff := absf(sin(t * 14.0))
				dx_off = _action_dir * 1.8 * env
				dy_off = -sniff * 1.4
				rot = _action_dir * (0.10 + sniff * 0.08) * env
				sx_mul = 1.0 - sniff * 0.05
				sy_mul = 1.0 + sniff * 0.06
				override_frame = 1 if sniff > 0.55 else 3
			"warm":
				var cozy := sin(t * 6.0)
				dy_off = 1.2 * env + absf(cozy) * 0.8
				rot = cozy * 0.07
				sx_mul = 1.0 + 0.07 * env
				sy_mul = 1.0 - 0.05 * env
				override_frame = 1 if cozy > 0.0 else 3
			"brew":
				var stir := cos(t * 9.5)
				dx_off = stir * 1.8 * env
				dy_off = sin(t * 9.5) * 1.2 - absf(sin(t * 4.75)) * 1.5
				rot = stir * 0.11
				override_frame = 2 if sin(t * 9.5) > 0.0 else 3
			"slippers":
				var tap := sin(t * 24.0)
				dx_off = signf(tap) * 1.2
				dy_off = -absf(tap) * 2.4
				rot = tap * 0.12
				override_frame = 2 if absf(tap) > 0.5 else 0
			"lamp":
				var jump := sin(p * PI)
				dy_off = -jump * 4.0
				sx_mul = 1.0 - jump * 0.06
				sy_mul = 1.0 + jump * 0.08
				override_frame = 3
			"treasure":
				var hop := absf(sin(p * PI * 2.0))
				dy_off = -hop * 4.2
				rot = sin(p * PI * 2.0) * 0.12
				sx_mul = 1.0 - hop * 0.07
				sy_mul = 1.0 + hop * 0.09
				override_frame = 3
			"pray":
				var sway := sin(t * 3.8)
				dy_off = -1.6 * env
				rot = sway * 0.06
				sx_mul = 1.0 - 0.03 * env
				sy_mul = 1.0 + 0.04 * env
				override_frame = 1
			"peek":
				dx_off = _action_dir * 2.2 * env
				rot = _action_dir * 0.14 * env
				sx_mul = 1.0 - 0.04 * env
				sy_mul = 1.0 + 0.05 * env
				override_frame = 0 if p < 0.5 else 1
			"pick":
				var reach := sin(p * PI)
				dx_off = _action_dir * 2.4 * reach
				dy_off = -sin(p * PI * 2.0) * 2.5
				rot = _action_dir * 0.16 * reach
				override_frame = 2 if p < 0.55 else 3
			"greet":
				var hop := absf(sin(p * PI * 2.0))
				dy_off = -hop * 3.6
				rot = sin(p * PI * 2.0) * 0.12
				sx_mul = 1.0 - hop * 0.06
				sy_mul = 1.0 + hop * 0.08
				override_frame = 3
			"skate_spin":
				# Graceful 360-degree horizontal figure-skating pirouette spin with mid-spin flip & lift!
				var lift := sin(p * PI)
				dy_off = -lift * 5.0
				rot = sin(p * TAU) * 0.14
				sx_mul = 1.0 if _turn3d_supported else maxf(0.18, absf(cos(p * TAU)))
				sy_mul = 1.0 + lift * 0.10
				override_frame = 3 if lift > 0.35 else 2
				var spin_half := 1 if (p >= 0.25 and p < 0.75) else 0
				if spin_half != _action_flip_stage:
					_action_flip_stage = spin_half
					set_facing(-_action_dir if spin_half == 1 else _action_dir)

		if _action_fx != null:
			_action_fx.visible = true
			_action_fx.action_name = _action_name
			_action_fx.base_y = (-19.0 if is_flying else _body_y_off) + dy_off
			_action_fx.progress = p
			_action_fx.elapsed = t
			_action_fx.facing_dir = -1.0 if _body.flip_h else 1.0
			_action_fx.queue_redraw()
		if _action_timer <= 0.0:
			_action_name = ""
	else:
		if _action_fx != null and _action_fx.visible:
			_action_fx.visible = false
			_action_fx.action_name = ""

	# Keep pixel-art sprites strictly undistorted (pure pixel translation + frames/FX; zero rotation or squash-stretch)
	rot = 0.0
	sx_mul = 1.0
	sy_mul = 1.0
	dx_off = roundf(dx_off)
	dy_off = roundf(dy_off)

	var rig_mode: String = _step_turn3d_rig(delta, action_active)
	if _run_dust != null:
		if (rig_mode == "run" or rig_mode == "walk") and not is_flying and not is_sleeping and _tracked_vel.length() > 16.0:
			_run_dust_cd -= delta
			if _run_dust_cd <= 0.0:
				var is_fast_run: bool = (rig_mode == "run")
				_run_dust_cd = 0.14 if is_fast_run else 0.24
				var dust_col := Color(0.92, 0.90, 0.78, 1.0)
				if TimeSystem.season_id == "winter":
					dust_col = Color(0.86, 0.95, 1.0, 1.0)
				elif TimeSystem.weather_id == "mushroom_rain":
					dust_col = Color(0.76, 0.92, 0.96, 1.0)
				_run_dust.spawn_puff(_tracked_vel, dust_col, is_fast_run)
		else:
			_run_dust_cd = 0.0
		_run_dust.tick(delta)
	_sync_turn3d_visibility()
	var show_3d: bool = _turn3d_body != null and _turn3d_body.visible
	var talking_now: bool = is_speech_visible() or (action_active and (_action_name == "sing" or _action_name == "eat" or _action_name == "greet"))

	if is_flying:
		var spd := 9.2 if is_moving else 6.8
		_fly_clock += delta * spd
		var f_seq: Array[int] = [0, 1, 2, 3]
		frame_idx = f_seq[int(floorf(_fly_clock)) % 4]
		var hover := sin(_fly_clock * 0.45)
		y_off = -19.0 - roundf(hover * 2.4)
		if _puff_timer > 0.0:
			_puff_timer = maxf(0.0, _puff_timer - delta)
		sx = _base_scale
		sy = _base_scale
		_body.frame = frame_idx
		_acc.frame = 0
		_body.position = Vector2(dx_off, y_off + dy_off)
		_acc.position = Vector2(dx_off, y_off + dy_off)
		_body.rotation = 0.0
		_acc.rotation = 0.0
		if show_3d and _turn3d_body != null:
			_turn3d_body.position = Vector2(dx_off, y_off - 2.0 + dy_off)
			_turn3d_body.anim_mode = "fly"
			_turn3d_body.extra_rot = 0.0
			_turn3d_body.is_talking = talking_now
			_turn3d_body.draw_shadow = false
			_turn3d_body.draw_paws = false
			_turn3d_body.queue_redraw()
			_sync_wardrobe_overlay(_turn3d_body.position, 0.0, 0, false, delta, true)
		else:
			_sync_wardrobe_overlay(_body.position, 0.0, 0, false, delta, false)
		if _fly_sparkles != null:
			_fly_sparkles.position.y = y_off + dy_off + 2.0
		if _fly_shadow != null:
			var sc_s := 1.0 - hover * 0.12
			_fly_shadow.scale = Vector2(sc_s, sc_s)
		scale = Vector2(sx, sy)
		_update_speech_bubble(delta, (y_off - 2.0 if show_3d else y_off) + dy_off, Vector2(sx, sy))
		return

	if action_active and override_frame >= 0:
		frame_idx = override_frame
		y_off = _body_y_off + dy_off
	elif _puff_timer > 0.0:
		_puff_timer = maxf(0.0, _puff_timer - delta)
		frame_idx = 3
		var p := _puff_timer / 0.65
		y_off = _body_y_off - roundf(sin(p * PI) * 2.0) + dy_off
	elif is_moving:
		_hop_clock += delta * 10.0
		var s := absf(sin(_hop_clock))
		frame_idx = 2 if s > 0.45 else 0
		y_off = _body_y_off - roundf(s * 3.0) + dy_off
	else:
		_hop_clock = 0.0
		var c := fmod(_blink_clock, 3.8)
		if c > 3.15 and c < 3.45:
			frame_idx = 1
		y_off = _body_y_off + dy_off

	sx = _base_scale
	sy = _base_scale
	_body.frame = frame_idx
	_acc.frame = frame_idx
	_body.position = Vector2(dx_off, y_off)
	_acc.position = Vector2(dx_off, y_off)
	_body.rotation = 0.0
	_acc.rotation = 0.0
	if show_3d and _turn3d_body != null:
		var body3d_y: float = _turn3d_y_off + dy_off
		_turn3d_body.position = Vector2(dx_off, body3d_y)
		_turn3d_body.anim_mode = rig_mode
		_turn3d_body.extra_rot = 0.0
		_turn3d_body.is_talking = talking_now
		_turn3d_body.draw_shadow = true
		_turn3d_body.draw_paws = (rig_mode == "skate")
		_turn3d_body.queue_redraw()
		_sync_wardrobe_overlay(_turn3d_body.position, 0.0, frame_idx, false, delta, true)
		scale = Vector2(sx, sy)
		var hop_lift: float = roundf(turn_rig.hop_px) if turn_rig != null else 0.0
		_update_speech_bubble(delta, body3d_y - hop_lift, Vector2(sx, sy))
	else:
		_sync_wardrobe_overlay(_body.position, 0.0, frame_idx, false, delta, false)
		scale = Vector2(sx, sy)
		_update_speech_bubble(delta, y_off, Vector2(sx, sy))


func _sync_wardrobe_overlay(pos: Vector2, _rot: float, fidx: int, sleeping_now: bool, delta: float, using_turn3d: bool = false) -> void:
	if _wardrobe_overlay == null:
		return
	var yaw_s: float = 0.0
	var hop_off: float = 0.0
	var want_flip: bool = _body != null and _body.flip_h
	if using_turn3d and turn_rig != null:
		yaw_s = sin(turn_rig.yaw)
		hop_off = -roundf(turn_rig.hop_px)
		var talking_now: bool = _turn3d_body != null and _turn3d_body.is_talking
		var talk_y: float = -roundf(absf(sin(turn_rig.idle_clock * 11.5)) * 2.0) if talking_now else 0.0
		_wardrobe_overlay.position = Vector2(roundf(pos.x), roundf(pos.y + hop_off + talk_y))
		_wardrobe_overlay.rotation = 0.0
		_wardrobe_overlay.scale = Vector2.ONE
		_wardrobe_overlay.using_turn3d = true
		_wardrobe_overlay.turn3d_yaw = turn_rig.yaw
		_wardrobe_overlay.turn3d_draw_size = _turn3d_draw_size
		_wardrobe_overlay.hide_face = false
		_wardrobe_overlay.frame_idx = 0
		_wardrobe_overlay.is_sleeping_pose = sleeping_now
		_wardrobe_overlay.clock += delta
		want_flip = yaw_s < -0.15 if absf(yaw_s) > 0.15 else want_flip
		_wardrobe_overlay.flip_h = want_flip
		if _wardrobe_overlay.visible:
			_wardrobe_overlay.queue_redraw()
	else:
		var trep_shift: Vector2 = Vector2(0.0, -2.0) if (not sleeping_now and species_id == "trepuh_state") else Vector2.ZERO
		_wardrobe_overlay.position = pos + trep_shift
		_wardrobe_overlay.rotation = 0.0
		_wardrobe_overlay.scale = _body.scale if _body != null else Vector2.ONE
		var flip_changed: bool = _wardrobe_overlay.flip_h != want_flip
		var hide_changed: bool = _wardrobe_overlay.hide_face != false
		_wardrobe_overlay.using_turn3d = false
		_wardrobe_overlay.flip_h = want_flip
		_wardrobe_overlay.hide_face = false
		_wardrobe_overlay.frame_idx = fidx
		_wardrobe_overlay.is_sleeping_pose = sleeping_now
		_wardrobe_overlay.clock += delta
		if _wardrobe_overlay.visible or flip_changed or hide_changed:
			_wardrobe_overlay.queue_redraw()
	if _wardrobe_aura != null:
		_wardrobe_aura.position = Vector2(pos.x, pos.y + hop_off - 2.0)
	if _proc_acc != null and _proc_acc.visible:
		_proc_acc.position = pos + (Vector2(roundf(yaw_s * 1.6), hop_off + 1.0) if using_turn3d else Vector2.ZERO)
		_proc_acc.rotation = 0.0
		_proc_acc.flip_h = want_flip
		_proc_acc.frame_idx = 0 if using_turn3d else fidx
		_proc_acc.is_sleeping_pose = sleeping_now and not using_turn3d
		_proc_acc.clock += delta
		_proc_acc.queue_redraw()
	if _birthday_crown != null:
		_birthday_crown.visible = show_birthday_crown
		if show_birthday_crown:
			_birthday_crown.head_top_y = (-_turn3d_draw_size.y * 0.40) if using_turn3d else (-float(_custom_body_tex.get_height()) * 0.44 if _custom_body_tex != null else -9.5)
			_birthday_crown.position = pos + (Vector2(roundf(yaw_s * 1.4), hop_off) if using_turn3d else Vector2.ZERO)
			_birthday_crown.rotation = 0.0
			_birthday_crown.is_sleeping_pose = sleeping_now and not using_turn3d
			_birthday_crown.clock += delta
			_birthday_crown.queue_redraw()
