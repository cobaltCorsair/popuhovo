class_name WardrobeArt
extends RefCounted

## Crisp integer-pixel renderer for Popushok wardrobe accessories and auras
## across the 32x32 world sprite, UI/HoloPass portraits, map medallion, and Salon cards.


static func _px(ci: CanvasItem, x: float, y: float, w: float, h: float, col: Color) -> void:
	ci.draw_rect(Rect2(floorf(x), floorf(y), w, h), col)


static func _spark(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	var cx := floorf(c.x)
	var cy := floorf(c.y)
	var ri := floorf(r)
	ci.draw_rect(Rect2(cx, cy - ri, 1.0, ri * 2.0 + 1.0), col)
	ci.draw_rect(Rect2(cx - ri, cy, ri * 2.0 + 1.0, 1.0), col)


static func get_aura_config(aura_id: String) -> Dictionary:
	match aura_id:
		"meadow_pollen":
			return {
				"primary": Color("#ffe86b"),
				"secondary": Color("#fff8b8"),
				"ring": Color(1.0, 0.90, 0.40, 0.42),
				"gravity": Vector2(0.0, -7.0),
				"amount": 6,
			}
		"rose_petals":
			return {
				"primary": Color("#ff8cb8"),
				"secondary": Color("#ffd6e7"),
				"ring": Color(1.0, 0.56, 0.74, 0.44),
				"gravity": Vector2(4.0, 7.0),
				"amount": 7,
			}
		"marsh_fireflies":
			return {
				"primary": Color("#5cf7bc"),
				"secondary": Color("#d6ff82"),
				"ring": Color(0.36, 0.96, 0.74, 0.44),
				"gravity": Vector2(-2.0, -9.0),
				"amount": 7,
			}
		"aurora_shimmer":
			return {
				"primary": Color("#64ecff"),
				"secondary": Color("#b2ffda"),
				"ring": Color(0.42, 0.92, 1.0, 0.46),
				"gravity": Vector2(2.0, -10.0),
				"amount": 8,
			}
		"puhraoke_star":
			return {
				"primary": Color("#ff5ea8"),
				"secondary": Color("#ffd85c"),
				"ring": Color(1.0, 0.44, 0.72, 0.48),
				"gravity": Vector2(0.0, -10.0),
				"amount": 8,
			}
		"swamp_dome_aura":
			return {
				"primary": Color("#7cf4a6"),
				"secondary": Color("#ffe28c"),
				"ring": Color(0.56, 0.94, 0.72, 0.48),
				"gravity": Vector2(0.0, -8.0),
				"amount": 8,
			}
		"larn_dragon_sparks":
			return {
				"primary": Color("#70d4ff"),
				"secondary": Color("#dceeff"),
				"ring": Color(0.46, 0.80, 1.0, 0.46),
				"gravity": Vector2(1.0, -9.0),
				"amount": 9,
			}
		_:
			return {}


static func _frame_dy(frame_idx: int) -> float:
	match frame_idx:
		1: return 1.0
		2, 3: return -2.0
		_: return 0.0


static func draw_sprite_overlay(
	ci: CanvasItem,
	head_id: String,
	neck_id: String,
	face_id: String,
	frame_idx: int,
	is_sleeping: bool,
	clock: float
) -> void:
	var dy := 5.0 if is_sleeping else _frame_dy(frame_idx)

	# 1. Neck / chest accessories (sit neatly beneath chin/cheeks)
	if neck_id == "mint_ribbon":
		_px(ci, -5.0, 1.0 + dy, 10.0, 2.0, Color("#246858"))
		_px(ci, -4.0, 1.0 + dy, 8.0, 1.0, Color("#6ef2c8"))
		_px(ci, -2.0, 2.0 + dy, 4.0, 2.0, Color("#98ffe0"))
		_px(ci, -1.0, 2.0 + dy, 2.0, 1.0, Color("#ffffff"))
	elif neck_id == "snow_scarf":
		_px(ci, -9.0, 0.0 + dy, 18.0, 3.0, Color("#1f4d6b"))
		_px(ci, -8.0, 1.0 + dy, 16.0, 2.0, Color("#5ed6ef"))
		for sx in [-6.0, -2.0, 2.0, 6.0]:
			_px(ci, sx, 1.0 + dy, 2.0, 2.0, Color("#f2fcff"))
		# Hanging cozy scarf tail
		_px(ci, 3.0, 3.0 + dy, 3.0, 4.0, Color("#1f4d6b"))
		_px(ci, 4.0, 3.0 + dy, 2.0, 3.0, Color("#5ed6ef"))
		_px(ci, 4.0, 5.0 + dy, 2.0, 1.0, Color("#f2fcff"))
	elif neck_id == "berry_collar":
		_px(ci, -7.0, 1.0 + dy, 14.0, 2.0, Color("#58182e"))
		_px(ci, -6.0, 1.0 + dy, 12.0, 1.0, Color("#e84266"))
		_px(ci, -1.0, 2.0 + dy, 2.0, 2.0, Color("#ffe066"))
		_px(ci, -4.0, 2.0 + dy, 1.0, 1.0, Color("#6ae06a"))
		_px(ci, 3.0, 2.0 + dy, 1.0, 1.0, Color("#6ae06a"))

	# 2. Face accessories (hidden while sleeping curled up)
	if not is_sleeping:
		if face_id == "star_blush":
			var tw := 0.80 + 0.20 * sin(clock * 5.0)
			_px(ci, -8.0, -1.0 + dy, 2.0, 2.0, Color(1.0, 0.56, 0.78, tw))
			_px(ci, 6.0, -1.0 + dy, 2.0, 2.0, Color(1.0, 0.56, 0.78, tw))
			_px(ci, -7.0, -1.0 + dy, 1.0, 1.0, Color("#fff288"))
			_px(ci, 7.0, -1.0 + dy, 1.0, 1.0, Color("#fff288"))
		elif face_id == "ice_monocle":
			# Rim over right eye (x=+1..+5, y=-5..-1) + silver chain
			_px(ci, 1.0, -5.0 + dy, 4.0, 1.0, Color("#c8f4ff"))
			_px(ci, 1.0, -1.0 + dy, 4.0, 1.0, Color("#c8f4ff"))
			_px(ci, 1.0, -4.0 + dy, 1.0, 3.0, Color("#a2e2ff"))
			_px(ci, 4.0, -4.0 + dy, 1.0, 3.0, Color("#a2e2ff"))
			_px(ci, 2.0, -4.0 + dy, 2.0, 3.0, Color(0.55, 0.90, 1.0, 0.36))
			_px(ci, 5.0, -2.0 + dy, 1.0, 3.0, Color("#e4eef8"))
			_px(ci, 6.0, 0.0 + dy, 1.0, 2.0, Color("#b8ccde"))
		elif face_id == "leaf_glasses":
			_px(ci, -7.0, -5.0 + dy, 5.0, 1.0, Color("#3a8c32"))
			_px(ci, -7.0, -1.0 + dy, 5.0, 1.0, Color("#3a8c32"))
			_px(ci, -7.0, -4.0 + dy, 1.0, 3.0, Color("#62c44c"))
			_px(ci, -3.0, -4.0 + dy, 1.0, 3.0, Color("#62c44c"))
			_px(ci, -6.0, -4.0 + dy, 3.0, 3.0, Color(0.55, 0.95, 0.65, 0.25))
			_px(ci, -2.0, -4.0 + dy, 4.0, 1.0, Color("#4ea43e"))
			_px(ci, 2.0, -5.0 + dy, 5.0, 1.0, Color("#3a8c32"))
			_px(ci, 2.0, -1.0 + dy, 5.0, 1.0, Color("#3a8c32"))
			_px(ci, 2.0, -4.0 + dy, 1.0, 3.0, Color("#62c44c"))
			_px(ci, 6.0, -4.0 + dy, 1.0, 3.0, Color("#62c44c"))
			_px(ci, 3.0, -4.0 + dy, 3.0, 3.0, Color(0.55, 0.95, 0.65, 0.25))

	# 3. Headwear (wraps cleanly without hiding royal crown)
	if head_id == "flower_wreath":
		_px(ci, -6.0, -7.0 + dy, 12.0, 2.0, Color("#4a983c"))
		_px(ci, -7.0, -8.0 + dy, 2.0, 2.0, Color("#ff88b2"))
		_px(ci, -6.0, -8.0 + dy, 1.0, 1.0, Color("#ffe868"))
		_px(ci, -2.0, -7.0 + dy, 2.0, 2.0, Color("#ffffff"))
		_px(ci, -1.0, -7.0 + dy, 1.0, 1.0, Color("#ffe252"))
		_px(ci, 1.0, -7.0 + dy, 2.0, 2.0, Color("#88ccff"))
		_px(ci, 5.0, -8.0 + dy, 2.0, 2.0, Color("#ff88b2"))
		_px(ci, 5.0, -8.0 + dy, 1.0, 1.0, Color("#ffe868"))
	elif head_id == "strawberry_bow":
		_px(ci, 3.0, -10.0 + dy, 6.0, 4.0, Color("#781428"))
		_px(ci, 3.0, -9.0 + dy, 2.0, 2.0, Color("#ff4664"))
		_px(ci, 6.0, -9.0 + dy, 2.0, 2.0, Color("#ff4664"))
		_px(ci, 5.0, -9.0 + dy, 1.0, 2.0, Color("#ffd85c"))
		_px(ci, 7.0, -7.0 + dy, 2.0, 2.0, Color("#e42c4c"))
	elif head_id == "maple_leaf":
		_px(ci, 4.0, -12.0 + dy, 4.0, 4.0, Color("#d45218"))
		_px(ci, 5.0, -13.0 + dy, 2.0, 4.0, Color("#ff822e"))
		_px(ci, 3.0, -11.0 + dy, 5.0, 2.0, Color("#ff9c42"))
		_px(ci, 4.0, -8.0 + dy, 1.0, 2.0, Color("#7a3012"))
	elif head_id == "cloudberry_crown":
		_px(ci, -6.0, -7.0 + dy, 12.0, 2.0, Color("#40764a"))
		for bx in [-6.0, -2.0, 2.0, 5.0]:
			_px(ci, bx, -8.0 + dy, 2.0, 2.0, Color("#ffb234"))
			_px(ci, bx, -8.0 + dy, 1.0, 1.0, Color("#fff292"))
	elif head_id == "festival_garland":
		_px(ci, -7.0, -8.0 + dy, 14.0, 2.0, Color("#d83c6a"))
		_px(ci, -6.0, -9.0 + dy, 2.0, 2.0, Color("#ffe458"))
		_px(ci, -2.0, -8.0 + dy, 2.0, 2.0, Color("#5cf2ce"))
		_px(ci, 2.0, -8.0 + dy, 2.0, 2.0, Color("#ffe458"))
		_px(ci, 5.0, -9.0 + dy, 2.0, 2.0, Color("#ff6ea8"))
	elif head_id == "otsi_gold_ribbon":
		_px(ci, -7.0, -8.0 + dy, 14.0, 2.0, Color("#a86e18"))
		_px(ci, -6.0, -8.0 + dy, 12.0, 2.0, Color("#f4c442"))
		_px(ci, 3.0, -10.0 + dy, 6.0, 4.0, Color("#d63242"))
		_px(ci, 4.0, -9.0 + dy, 4.0, 2.0, Color("#ffdc6e"))
		_px(ci, 7.0, -6.0 + dy, 2.0, 3.0, Color("#c42838"))


static func draw_portrait_overlay(
	ci: CanvasItem,
	equipped: Dictionary,
	pixel_scale: float,
	x_offset_px: float,
	y_offset_px: float,
	clock: float
) -> void:
	var head_id := str(equipped.get("head", ""))
	var neck_id := str(equipped.get("neck", ""))
	var face_id := str(equipped.get("face", ""))
	var aura_id := str(equipped.get("aura", ""))

	var s := maxf(1.0, pixel_scale)
	var ox := x_offset_px * s
	var oy := y_offset_px
	var p := func(px: float, py: float, pw: float, ph: float, col: Color) -> void:
		ci.draw_rect(Rect2(floorf(ox + px * s), floorf(oy + py * s), ceilf(pw * s), ceilf(ph * s)), col)

	# 1. Aura behind/around portrait edges
	var aura := get_aura_config(aura_id)
	if not aura.is_empty():
		var col1: Color = aura["primary"]
		var col2: Color = aura["secondary"]
		for i in range(6):
			var fi := float(i)
			var ax := 8.0 + fmod(fi * 9.5 + sin(clock * 1.4 + fi * 1.7) * 5.0, 44.0)
			var ay := 6.0 + fmod(fi * 7.8 + cos(clock * 1.6 + fi * 1.2) * 5.0, 40.0)
			var a := 0.45 + 0.55 * (0.5 + 0.5 * sin(clock * 3.4 + fi * 2.1))
			var sc := Color(col1.r, col1.g, col1.b, a) if i % 2 == 0 else Color(col2.r, col2.g, col2.b, a)
			p.call(ax, ay - 1.0, 1.0, 3.0, sc)
			p.call(ax - 1.0, ay, 3.0, 1.0, sc)

	# 2. Neckwear across chest (x=18..53, y=35..40)
	if neck_id == "mint_ribbon":
		p.call(21.0, 36.0, 31.0, 3.0, Color("#205c4e"))
		p.call(22.0, 36.0, 29.0, 2.0, Color("#6ef2c8"))
		p.call(36.0, 35.0, 7.0, 4.0, Color("#98ffe0"))
		p.call(38.0, 36.0, 3.0, 2.0, Color("#ffffff"))
		p.call(35.0, 39.0, 3.0, 5.0, Color("#50d4aa"))
		p.call(41.0, 39.0, 3.0, 5.0, Color("#50d4aa"))
	elif neck_id == "snow_scarf":
		p.call(18.0, 35.0, 35.0, 5.0, Color("#183c54"))
		p.call(19.0, 36.0, 33.0, 3.0, Color("#5ed6ef"))
		for sx in [21.0, 28.0, 35.0, 42.0, 48.0]:
			p.call(sx, 36.0, 3.0, 3.0, Color("#f2fcff"))
		# Hanging scarf tail
		p.call(43.0, 40.0, 7.0, 9.0, Color("#183c54"))
		p.call(44.0, 40.0, 5.0, 8.0, Color("#5ed6ef"))
		p.call(44.0, 43.0, 5.0, 2.0, Color("#f2fcff"))
		p.call(44.0, 47.0, 5.0, 1.0, Color("#f2fcff"))
	elif neck_id == "berry_collar":
		p.call(20.0, 35.0, 32.0, 4.0, Color("#4c1226"))
		p.call(21.0, 36.0, 30.0, 2.0, Color("#e44064"))
		for bx in [25.0, 33.0, 41.0, 47.0]:
			p.call(bx, 38.0, 2.0, 2.0, Color("#6ae06a"))
		p.call(38.0, 37.0, 4.0, 4.0, Color("#ffe066"))
		p.call(39.0, 38.0, 2.0, 2.0, Color("#fff8c4"))

	# 3. Facewear over eyes/cheeks (left eye 27..32, right eye 45..49, y=24..27)
	if face_id == "star_blush":
		var tw := 0.85 + 0.15 * sin(clock * 5.0)
		p.call(24.0, 30.0, 5.0, 3.0, Color(1.0, 0.56, 0.78, tw))
		p.call(49.0, 30.0, 5.0, 3.0, Color(1.0, 0.56, 0.78, tw))
		p.call(26.0, 29.0, 1.0, 3.0, Color("#fff282"))
		p.call(25.0, 30.0, 3.0, 1.0, Color("#fff282"))
		p.call(51.0, 29.0, 1.0, 3.0, Color("#fff282"))
		p.call(50.0, 30.0, 3.0, 1.0, Color("#fff282"))
	elif face_id == "ice_monocle":
		p.call(44.0, 22.0, 7.0, 1.0, Color("#c8f4ff"))
		p.call(44.0, 28.0, 7.0, 1.0, Color("#c8f4ff"))
		p.call(44.0, 23.0, 1.0, 5.0, Color("#8cdcf8"))
		p.call(50.0, 23.0, 1.0, 5.0, Color("#8cdcf8"))
		p.call(45.0, 23.0, 5.0, 5.0, Color(0.55, 0.90, 1.0, 0.30))
		p.call(46.0, 23.0, 2.0, 1.0, Color(1.0, 1.0, 1.0, 0.85))
		p.call(51.0, 27.0, 1.0, 5.0, Color("#dcecf8"))
		p.call(52.0, 32.0, 1.0, 4.0, Color("#b8cce0"))
	elif face_id == "leaf_glasses":
		p.call(25.0, 22.0, 9.0, 1.0, Color("#2f7828"))
		p.call(25.0, 28.0, 9.0, 1.0, Color("#2f7828"))
		p.call(25.0, 23.0, 1.0, 5.0, Color("#5ac448"))
		p.call(33.0, 23.0, 1.0, 5.0, Color("#5ac448"))
		p.call(26.0, 23.0, 7.0, 5.0, Color(0.55, 0.96, 0.62, 0.22))
		p.call(34.0, 24.0, 9.0, 2.0, Color("#3e9234"))
		p.call(43.0, 22.0, 9.0, 1.0, Color("#2f7828"))
		p.call(43.0, 28.0, 9.0, 1.0, Color("#2f7828"))
		p.call(43.0, 23.0, 1.0, 5.0, Color("#5ac448"))
		p.call(51.0, 23.0, 1.0, 5.0, Color("#5ac448"))
		p.call(44.0, 23.0, 7.0, 5.0, Color(0.55, 0.96, 0.62, 0.22))

	# 4. Headwear (brow/ears — respects central crown at 29..44, y=2..13)
	if head_id == "flower_wreath":
		p.call(24.0, 12.0, 27.0, 3.0, Color("#3e8832"))
		p.call(22.0, 10.0, 4.0, 4.0, Color("#ff88b2"))
		p.call(23.0, 11.0, 2.0, 2.0, Color("#ffe868"))
		p.call(30.0, 12.0, 4.0, 4.0, Color("#ffffff"))
		p.call(31.0, 13.0, 2.0, 2.0, Color("#ffe052"))
		p.call(39.0, 12.0, 4.0, 4.0, Color("#88ccff"))
		p.call(40.0, 13.0, 2.0, 2.0, Color("#fff494"))
		p.call(47.0, 10.0, 4.0, 4.0, Color("#ff88b2"))
		p.call(48.0, 11.0, 2.0, 2.0, Color("#ffe868"))
	elif head_id == "strawberry_bow":
		p.call(43.0, 4.0, 10.0, 7.0, Color("#6e1024"))
		p.call(44.0, 5.0, 4.0, 4.0, Color("#ff4464"))
		p.call(49.0, 5.0, 4.0, 4.0, Color("#ff4464"))
		p.call(47.0, 6.0, 3.0, 3.0, Color("#ffd85c"))
		p.call(45.0, 10.0, 2.0, 3.0, Color("#d82848"))
		p.call(50.0, 10.0, 2.0, 3.0, Color("#d82848"))
	elif head_id == "maple_leaf":
		p.call(45.0, 2.0, 8.0, 7.0, Color("#ba4212"))
		p.call(47.0, 1.0, 4.0, 7.0, Color("#ff7e2c"))
		p.call(44.0, 4.0, 9.0, 3.0, Color("#ff9c42"))
		p.call(47.0, 8.0, 2.0, 4.0, Color("#6e2a10"))
	elif head_id == "cloudberry_crown":
		p.call(24.0, 12.0, 27.0, 3.0, Color("#356a40"))
		for bx in [23.0, 30.0, 40.0, 47.0]:
			p.call(bx, 11.0, 4.0, 4.0, Color("#ffaa2e"))
			p.call(bx + 1.0, 12.0, 2.0, 2.0, Color("#fff288"))
	elif head_id == "festival_garland":
		p.call(23.0, 11.0, 29.0, 3.0, Color("#d83c6a"))
		p.call(22.0, 9.0, 4.0, 4.0, Color("#ffe458"))
		p.call(30.0, 11.0, 4.0, 4.0, Color("#5cf2ce"))
		p.call(39.0, 11.0, 4.0, 4.0, Color("#ffe458"))
		p.call(47.0, 9.0, 4.0, 4.0, Color("#ff6ea8"))
	elif head_id == "otsi_gold_ribbon":
		p.call(22.0, 11.0, 30.0, 3.0, Color("#f4c442"))
		p.call(42.0, 8.0, 9.0, 6.0, Color("#d63242"))
		p.call(44.0, 9.0, 5.0, 4.0, Color("#ffdc6e"))
		p.call(47.0, 14.0, 3.0, 6.0, Color("#c42838"))


static func draw_medallion_overlay(
	ci: CanvasItem,
	center: Vector2,
	equipped: Dictionary,
	pulse: float
) -> void:
	var head_id := str(equipped.get("head", ""))
	var neck_id := str(equipped.get("neck", ""))
	var face_id := str(equipped.get("face", ""))
	var aura_id := str(equipped.get("aura", ""))

	var aura := get_aura_config(aura_id)
	if not aura.is_empty():
		var col1: Color = aura["primary"]
		var col2: Color = aura["secondary"]
		ci.draw_arc(center, 15.8 + 1.5 * sin(pulse * 4.5), 0.0, TAU, 24, Color(col1.r, col1.g, col1.b, 0.85), 1.8)
		for i in range(4):
			var ang := pulse * 2.2 + float(i) * PI * 0.5
			var sp := center + Vector2(cos(ang) * 18.0, sin(ang) * 18.0)
			_spark(ci, sp, 2.0 if i % 2 == 0 else 1.0, col2 if i % 2 == 0 else col1)

	if neck_id == "mint_ribbon":
		_px(ci, center.x - 5.0, center.y + 5.0, 10.0, 2.0, Color("#6ef2c8"))
	elif neck_id == "snow_scarf":
		_px(ci, center.x - 6.0, center.y + 5.0, 12.0, 2.5, Color("#5ed6ef"))
		_px(ci, center.x + 2.0, center.y + 6.0, 3.0, 4.0, Color("#f2fcff"))
	elif neck_id == "berry_collar":
		_px(ci, center.x - 5.0, center.y + 5.0, 10.0, 2.0, Color("#e84266"))
		_px(ci, center.x - 1.0, center.y + 5.0, 2.0, 2.0, Color("#ffe066"))

	if face_id == "star_blush":
		_px(ci, center.x - 6.0, center.y + 1.0, 2.0, 2.0, Color("#ff88c0"))
		_px(ci, center.x + 4.0, center.y + 1.0, 2.0, 2.0, Color("#ff88c0"))
	elif face_id == "ice_monocle":
		ci.draw_arc(center + Vector2(4.0, -1.0), 2.5, 0.0, TAU, 12, Color("#9eeeff"), 1.2)
	elif face_id == "leaf_glasses":
		_px(ci, center.x - 5.0, center.y - 2.0, 4.0, 2.0, Color("#5ac448"))
		_px(ci, center.x + 1.0, center.y - 2.0, 4.0, 2.0, Color("#5ac448"))

	if head_id == "flower_wreath":
		_px(ci, center.x - 6.0, center.y - 9.0, 12.0, 2.0, Color("#4a983c"))
		_px(ci, center.x - 6.0, center.y - 10.0, 3.0, 3.0, Color("#ff88b2"))
		_px(ci, center.x + 3.0, center.y - 10.0, 3.0, 3.0, Color("#88ccff"))
	elif head_id == "strawberry_bow":
		_px(ci, center.x + 3.0, center.y - 11.0, 5.0, 3.0, Color("#ff4464"))
		_px(ci, center.x + 5.0, center.y - 10.0, 1.5, 1.5, Color("#ffd85c"))
	elif head_id == "maple_leaf":
		_px(ci, center.x + 3.0, center.y - 12.0, 5.0, 4.0, Color("#ff7e2c"))
	elif head_id == "cloudberry_crown":
		_px(ci, center.x - 5.0, center.y - 9.0, 10.0, 2.0, Color("#356a40"))
		_px(ci, center.x - 4.0, center.y - 10.0, 3.0, 3.0, Color("#ffb234"))
		_px(ci, center.x + 2.0, center.y - 10.0, 3.0, 3.0, Color("#ffb234"))
	elif head_id == "festival_garland":
		_px(ci, center.x - 6.0, center.y - 9.0, 12.0, 2.0, Color("#d83c6a"))
		_px(ci, center.x - 5.0, center.y - 11.0, 3.0, 3.0, Color("#ffe458"))
		_px(ci, center.x + 3.0, center.y - 11.0, 3.0, 3.0, Color("#5cf2ce"))


static func draw_item_icon(ci: CanvasItem, item_id: String, box_size: Vector2, clock: float) -> void:
	var c := box_size * 0.5
	var s := 2.0
	var b := func(dx: float, dy: float, w: float, h: float, col: Color) -> void:
		ci.draw_rect(Rect2(floorf(c.x + dx * s), floorf(c.y + dy * s), ceilf(w * s), ceilf(h * s)), col)

	match item_id:
		"flower_wreath":
			b.call(-8, 1, 16, 3, Color("#4a983c"))
			b.call(-8, -3, 5, 5, Color("#ff88b2"))
			b.call(-6, -1, 2, 2, Color("#ffe868"))
			b.call(-2, -4, 5, 5, Color("#ffffff"))
			b.call(0, -2, 2, 2, Color("#ffe052"))
			b.call(4, -3, 5, 5, Color("#88ccff"))
			b.call(6, -1, 2, 2, Color("#fff494"))
		"strawberry_bow":
			b.call(-7, -5, 14, 9, Color("#6e1024"))
			b.call(-6, -4, 5, 6, Color("#ff4464"))
			b.call(1, -4, 5, 6, Color("#ff4464"))
			b.call(-2, -3, 4, 4, Color("#ffd85c"))
			b.call(-5, 3, 3, 4, Color("#d82848"))
			b.call(2, 3, 3, 4, Color("#d82848"))
		"maple_leaf":
			b.call(-2, -8, 4, 12, Color("#ba4212"))
			b.call(-6, -4, 12, 5, Color("#ff7e2c"))
			b.call(-4, -6, 8, 6, Color("#ff9c42"))
			b.call(-1, 4, 2, 4, Color("#6e2a10"))
		"cloudberry_crown":
			b.call(-8, 1, 16, 3, Color("#356a40"))
			for bx in [-7, -2, 3]:
				b.call(bx, -4, 5, 5, Color("#ffaa2e"))
				b.call(bx + 1, -3, 2, 2, Color("#fff288"))
		"festival_garland":
			b.call(-8, 0, 16, 3, Color("#d83c6a"))
			b.call(-7, -4, 4, 4, Color("#ffe458"))
			b.call(-2, -3, 4, 4, Color("#5cf2ce"))
			b.call(3, -4, 4, 4, Color("#ff6ea8"))
		"otsi_gold_ribbon":
			b.call(-8, -1, 16, 3, Color("#f4c442"))
			b.call(-2, -5, 10, 6, Color("#d63242"))
			b.call(0, -4, 6, 4, Color("#ffdc6e"))
			b.call(4, 1, 3, 6, Color("#c42838"))
		"mint_ribbon":
			b.call(-8, -2, 16, 3, Color("#205c4e"))
			b.call(-7, -2, 14, 2, Color("#6ef2c8"))
			b.call(-3, -4, 6, 6, Color("#98ffe0"))
			b.call(-1, -2, 2, 2, Color("#ffffff"))
			b.call(-4, 2, 3, 5, Color("#50d4aa"))
			b.call(1, 2, 3, 5, Color("#50d4aa"))
		"snow_scarf":
			b.call(-8, -4, 16, 5, Color("#183c54"))
			b.call(-7, -3, 14, 3, Color("#5ed6ef"))
			for sx in [-5, 0, 5]:
				b.call(sx, -3, 2, 3, Color("#f2fcff"))
			b.call(2, 1, 5, 7, Color("#183c54"))
			b.call(3, 1, 3, 6, Color("#5ed6ef"))
			b.call(3, 4, 3, 2, Color("#f2fcff"))
		"berry_collar":
			b.call(-8, -2, 16, 4, Color("#4c1226"))
			b.call(-7, -1, 14, 2, Color("#e44064"))
			b.call(-2, 1, 4, 4, Color("#ffe066"))
			b.call(-5, 2, 2, 2, Color("#6ae06a"))
			b.call(3, 2, 2, 2, Color("#6ae06a"))
		"star_blush":
			b.call(-8, 0, 6, 4, Color("#ff88bc"))
			b.call(2, 0, 6, 4, Color("#ff88bc"))
			b.call(-6, -5, 2, 6, Color("#ffe666"))
			b.call(-8, -3, 6, 2, Color("#ffe666"))
			b.call(4, -5, 2, 6, Color("#ffe666"))
			b.call(2, -3, 6, 2, Color("#ffe666"))
		"ice_monocle":
			b.call(-5, -6, 8, 8, Color("#8cdcf8"))
			b.call(-4, -5, 6, 6, Color("#e4f9ff"))
			b.call(-3, -4, 4, 4, Color("#64c8f0"))
			b.call(3, -1, 2, 8, Color("#d4e6f8"))
			b.call(5, 5, 2, 2, Color("#a2bce0"))
		"leaf_glasses":
			b.call(-8, -3, 7, 6, Color("#2f7828"))
			b.call(-7, -2, 5, 4, Color("#98f2a2"))
			b.call(-1, -1, 2, 2, Color("#3e9234"))
			b.call(1, -3, 7, 6, Color("#2f7828"))
			b.call(2, -2, 5, 4, Color("#98f2a2"))
		"meadow_pollen", "rose_petals", "marsh_fireflies", "aurora_shimmer", "puhraoke_star", "swamp_dome_aura", "larn_dragon_sparks":
			var cfg := get_aura_config(item_id)
			var c1: Color = cfg.get("primary", Color.WHITE)
			var c2: Color = cfg.get("secondary", Color.WHITE)
			ci.draw_circle(c, 13.0 + sin(clock * 3.0) * 1.2, cfg.get("ring", Color(1, 1, 1, 0.3)))
			_spark(ci, c + Vector2(-6.0, -5.0), 3.0, c1)
			_spark(ci, c + Vector2(6.0, -3.0), 4.0, c2)
			_spark(ci, c + Vector2(0.0, 6.0), 3.0, c1)
		_:
			_spark(ci, c, 4.0, Color(0.75, 0.68, 0.54, 0.8))
