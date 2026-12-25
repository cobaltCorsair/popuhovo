class_name AmbientWildlife
extends Node2D

## Living woodland ambiance: colorful butterflies, hopping/startling songbirds,
## dragonflies near water, fuzzy bumblebees, drifting dandelion fluff, and night luna-moths.

const WILDLIFE_DIR := "res://assets/original/wildlife/"
const BUTTERFLY_TYPES := ["swallowtail", "peacock", "brimstone", "white", "blue"]
const BIRD_TYPES := ["tit", "robin", "bullfinch", "bluetit"]


class GroundDotShadow extends Node2D:
	var rx: float = 4.0
	var ry: float = 2.0

	func _draw() -> void:
		draw_rect(Rect2(-rx, -ry * 0.5, rx * 2.0, ry), Color(0.08, 0.20, 0.07, 0.26))


class SeasonalCritterSprite extends Node2D:
	var species: String = "hedgehog"
	var anim_time: float = 0.0
	var state: String = "idle"
	var facing_left: bool = false
	var blink_closed: bool = false
	var ruffle_amount: float = 0.0
	var emote_timer: float = 0.0
	var emote_kind: String = "shy"
	var snout_twitch: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		var flip_x: float = -1.0 if facing_left else 1.0
		match species:
			"hedgehog":
				_draw_hedgehog(flip_x)
			"squirrel":
				_draw_squirrel(flip_x)
			"night_owl":
				_draw_night_owl(flip_x)
			"winter_bullfinch":
				_draw_bullfinch(flip_x)
			"emerald_dragonfly":
				_draw_emerald_dragonfly(flip_x)
		if emote_timer > 0.0:
			_draw_emote()

	func _px(x: float, y: float, w: float, h: float, col: Color, flip_x: float) -> void:
		if flip_x < 0.0:
			draw_rect(Rect2(-(x + w), y, w, h), col)
		else:
			draw_rect(Rect2(x, y, w, h), col)

	func _draw_emote() -> void:
		var pop: float = minf(1.0, emote_timer * 2.5)
		var ey: float = -16.0 - sin(anim_time * 9.0) * 1.2
		if emote_kind == "wave":
			# Tiny sparkling gold star glint
			var c: Color = Color(1.0, 0.94, 0.52, 0.92 * pop)
			draw_rect(Rect2(-1.0, ey, 3.0, 1.0), c)
			draw_rect(Rect2(0.0, ey - 1.0, 1.0, 3.0), c)
			draw_rect(Rect2(0.0, ey, 1.0, 1.0), Color(1.0, 1.0, 0.94, pop))
		elif emote_kind == "heart":
			# Tiny cozy pastel pink pixel heart
			var c: Color = Color(1.0, 0.56, 0.68, 0.94 * pop)
			draw_rect(Rect2(-2.0, ey - 1.0, 2.0, 2.0), c)
			draw_rect(Rect2(1.0, ey - 1.0, 2.0, 2.0), c)
			draw_rect(Rect2(-1.0, ey, 3.0, 2.0), c)
			draw_rect(Rect2(0.0, ey + 2.0, 1.0, 1.0), c)
		else:
			# Cute tiny pastel exclamation pip for shy startle
			var c: Color = Color(1.0, 0.92, 0.62, 0.95 * pop)
			var sh: Color = Color(0.32, 0.22, 0.16, 0.85 * pop)
			draw_rect(Rect2(-1.0, ey - 3.0, 3.0, 5.0), sh)
			draw_rect(Rect2(0.0, ey - 2.0, 1.0, 3.0), c)
			draw_rect(Rect2(0.0, ey + 2.0, 1.0, 1.0), c)

	func _draw_hedgehog(fx: float) -> void:
		var spine_dark: Color = Color(0.31, 0.21, 0.15, 1.0)
		var spine_mid: Color = Color(0.45, 0.31, 0.22, 1.0)
		var spine_hi: Color = Color(0.58, 0.42, 0.30, 1.0)
		var face_col: Color = Color(0.91, 0.82, 0.68, 1.0)
		var face_sh: Color = Color(0.80, 0.69, 0.54, 1.0)
		var nose_col: Color = Color(0.16, 0.12, 0.10, 1.0)
		var mush_stem: Color = Color(0.96, 0.92, 0.82, 1.0)
		var mush_cap: Color = Color(0.87, 0.20, 0.18, 1.0)
		var mush_sh: Color = Color(0.66, 0.12, 0.12, 1.0)
		var mush_dot: Color = Color(1.0, 0.98, 0.94, 1.0)

		var moving: bool = state == "walk" or state == "flee"
		var curled: bool = state == "shy"
		var stride: int = int(floorf(anim_time * (14.0 if state == "flee" else 9.0))) % 2
		var body_bob: float = -1.0 if (moving and stride == 1) else 0.0
		var mush_bob: float = body_bob + (-1.0 if (moving and int(floorf(anim_time * 9.0 + 0.5)) % 2 == 1) else 0.0)
		var twitch_dx: float = 1.0 if snout_twitch > 0.5 else 0.0

		if curled:
			# Adorable shy spiky ball with mushroom still balanced on top
			_px(-5.0, -7.0, 10.0, 6.0, spine_dark, fx)
			_px(-4.0, -6.0, 8.0, 4.0, spine_mid, fx)
			_px(-6.0, -5.0, 1.0, 2.0, spine_hi, fx)
			_px(5.0, -5.0, 1.0, 2.0, spine_hi, fx)
			_px(-3.0, -8.0, 2.0, 1.0, spine_hi, fx)
			_px(1.0, -8.0, 2.0, 1.0, spine_hi, fx)
			_px(-2.0, -4.0, 4.0, 2.0, face_sh, fx)
			_px(1.0, -3.0, 1.0, 1.0, nose_col, fx)
			# Mushroom perched on spines
			_px(-1.0, -10.0, 2.0, 2.0, mush_stem, fx)
			_px(-3.0, -12.0, 6.0, 2.0, mush_cap, fx)
			_px(-2.0, -13.0, 4.0, 1.0, mush_cap, fx)
			_px(-2.0, -12.0, 1.0, 1.0, mush_dot, fx)
			_px(1.0, -11.0, 1.0, 1.0, mush_dot, fx)
			return

		# Pattering pixel legs
		if moving:
			var leg_a: float = -1.0 if stride == 0 else 0.0
			var leg_b: float = 0.0 if stride == 0 else -1.0
			_px(-4.0 + leg_a, -1.0, 2.0, 2.0, spine_dark, fx)
			_px(-1.0 + leg_b, -1.0, 2.0, 2.0, spine_dark, fx)
			_px(2.0 + leg_a, -1.0, 2.0, 2.0, spine_dark, fx)
		else:
			_px(-4.0, -1.0, 2.0, 2.0, spine_dark, fx)
			_px(1.0, -1.0, 2.0, 2.0, spine_dark, fx)

		# Spiny rounded back
		_px(-6.0, -6.0 + body_bob, 9.0, 5.0, spine_dark, fx)
		_px(-5.0, -7.0 + body_bob, 7.0, 5.0, spine_mid, fx)
		# Crisp jagged spine pixels
		_px(-7.0, -5.0 + body_bob, 1.0, 2.0, spine_dark, fx)
		_px(-6.0, -7.0 + body_bob, 1.0, 1.0, spine_hi, fx)
		_px(-4.0, -8.0 + body_bob, 2.0, 1.0, spine_hi, fx)
		_px(-1.0, -8.0 + body_bob, 2.0, 1.0, spine_hi, fx)
		_px(-4.0, -5.0 + body_bob, 1.0, 1.0, spine_hi, fx)
		_px(-2.0, -6.0 + body_bob, 1.0, 1.0, spine_hi, fx)

		# Soft beige face, ear, eye, and twitching snout
		_px(2.0, -5.0 + body_bob, 4.0, 4.0, face_col, fx)
		_px(2.0, -2.0 + body_bob, 4.0, 1.0, face_sh, fx)
		_px(1.0, -6.0 + body_bob, 2.0, 2.0, face_sh, fx)
		_px(5.0, -4.0 + body_bob, 2.0 + twitch_dx, 2.0, face_col, fx)
		_px(6.0 + twitch_dx, -4.0 + body_bob, 1.0, 1.0, nose_col, fx)
		_px(4.0, -5.0 + body_bob, 1.0, 1.0, nose_col, fx)
		_px(3.0, -3.0 + body_bob, 1.0, 1.0, Color(0.95, 0.62, 0.60, 0.72), fx)

		# Tiny red-capped mushroom carried on its spines
		_px(-3.0, -10.0 + mush_bob, 2.0, 3.0, mush_stem, fx)
		_px(-5.0, -12.0 + mush_bob, 6.0, 2.0, mush_cap, fx)
		_px(-4.0, -13.0 + mush_bob, 4.0, 1.0, mush_cap, fx)
		_px(-5.0, -10.0 + mush_bob, 6.0, 1.0, mush_sh, fx)
		_px(-4.0, -12.0 + mush_bob, 1.0, 1.0, mush_dot, fx)
		_px(-1.0, -11.0 + mush_bob, 1.0, 1.0, mush_dot, fx)

	func _draw_squirrel(fx: float) -> void:
		var fur_dark: Color = Color(0.56, 0.21, 0.08, 1.0)
		var fur_mid: Color = Color(0.84, 0.36, 0.14, 1.0)
		var fur_hi: Color = Color(0.95, 0.56, 0.25, 1.0)
		var belly: Color = Color(0.97, 0.90, 0.77, 1.0)
		var eye_c: Color = Color(0.14, 0.10, 0.08, 1.0)
		var acorn_nut: Color = Color(0.58, 0.38, 0.18, 1.0)
		var acorn_cap: Color = Color(0.36, 0.22, 0.11, 1.0)

		var tail_bob: float = roundf(sin(anim_time * 6.5) * 1.2)
		var nibbling: bool = state == "nibble"
		var hopping: bool = state == "hop" or state == "flee"

		# Huge fluffy curved pixel tail
		_px(-6.0, -6.0 + tail_bob, 4.0, 5.0, fur_dark, fx)
		_px(-7.0, -10.0 + tail_bob, 5.0, 6.0, fur_mid, fx)
		_px(-6.0, -13.0 + tail_bob, 5.0, 4.0, fur_mid, fx)
		_px(-4.0, -14.0 + tail_bob, 4.0, 2.0, fur_hi, fx)
		_px(-7.0, -11.0 + tail_bob, 2.0, 3.0, fur_hi, fx)

		if nibbling:
			# Upright posture nibbling a tiny pixel acorn
			var munch: float = 1.0 if int(floorf(anim_time * 10.0)) % 2 == 0 else 0.0
			_px(-2.0, -6.0, 5.0, 6.0, fur_mid, fx)
			_px(1.0, -5.0, 2.0, 4.0, belly, fx)
			_px(-1.0, -10.0, 5.0, 4.0, fur_mid, fx)
			_px(0.0, -10.0, 3.0, 1.0, fur_hi, fx)
			# Pointed ears
			_px(-1.0, -12.0, 2.0, 2.0, fur_dark, fx)
			_px(1.0, -12.0, 1.0, 2.0, fur_mid, fx)
			# Glossy eye & nose
			_px(2.0, -9.0, 1.0, 1.0, eye_c, fx)
			_px(4.0, -8.0, 1.0, 1.0, fur_dark, fx)
			# Paws & acorn held to mouth
			_px(3.0, -6.0 - munch, 2.0, 2.0, fur_hi, fx)
			_px(4.0, -7.0 - munch, 2.0, 2.0, acorn_nut, fx)
			_px(4.0, -8.0 - munch, 2.0, 1.0, acorn_cap, fx)
			# Hind feet
			_px(-1.0, -1.0, 4.0, 1.0, fur_dark, fx)
		elif hopping:
			# Outstretched playful mid-air bounding pose
			_px(-3.0, -6.0, 7.0, 4.0, fur_mid, fx)
			_px(-1.0, -3.0, 4.0, 2.0, belly, fx)
			_px(3.0, -9.0, 4.0, 4.0, fur_mid, fx)
			_px(4.0, -9.0, 2.0, 1.0, fur_hi, fx)
			_px(3.0, -11.0, 1.0, 2.0, fur_dark, fx)
			_px(5.0, -8.0, 1.0, 1.0, eye_c, fx)
			_px(7.0, -7.0, 1.0, 1.0, fur_dark, fx)
			# Outstretched front & back paws
			_px(5.0, -4.0, 3.0, 1.0, fur_dark, fx)
			_px(-4.0, -2.0, 3.0, 2.0, fur_dark, fx)
		else:
			# Alert perched woodland squirrel
			var ear_bob: float = -1.0 if sin(anim_time * 3.0) > 0.7 else 0.0
			_px(-2.0, -5.0, 6.0, 5.0, fur_mid, fx)
			_px(1.0, -4.0, 3.0, 3.0, belly, fx)
			_px(1.0, -9.0, 4.0, 4.0, fur_mid, fx)
			_px(2.0, -9.0, 2.0, 1.0, fur_hi, fx)
			_px(1.0, -11.0 + ear_bob, 2.0, 2.0, fur_dark, fx)
			_px(3.0, -8.0, 1.0, 1.0, eye_c, fx)
			_px(5.0, -7.0, 1.0, 1.0, fur_dark, fx)
			_px(-1.0, -1.0, 2.0, 1.0, fur_dark, fx)
			_px(2.0, -1.0, 2.0, 1.0, fur_dark, fx)

	func _draw_night_owl(fx: float) -> void:
		var wood_c: Color = Color(0.28, 0.19, 0.12, 1.0)
		var wood_hi: Color = Color(0.40, 0.28, 0.18, 1.0)
		var feather_dark: Color = Color(0.30, 0.23, 0.19, 1.0)
		var feather_mid: Color = Color(0.46, 0.36, 0.29, 1.0)
		var feather_hi: Color = Color(0.58, 0.46, 0.37, 1.0)
		var belly_c: Color = Color(0.88, 0.82, 0.72, 1.0)
		var speck_c: Color = Color(0.58, 0.47, 0.39, 1.0)
		var beak_c: Color = Color(0.92, 0.68, 0.22, 1.0)
		var amber_eye: Color = Color(1.0, 0.76, 0.22, 1.0)
		var amber_hi: Color = Color(1.0, 0.92, 0.56, 1.0)
		var pupil_c: Color = Color(0.14, 0.10, 0.08, 1.0)

		var puff: float = 1.0 if ruffle_amount > 0.25 else 0.0
		var sway_x: float = roundf(sin(anim_time * 1.4) * 0.5) if ruffle_amount > 0.25 else 0.0

		# Small branch perch stub under owl's claws
		_px(-7.0, 0.0, 14.0, 2.0, wood_c, fx)
		_px(-6.0, 0.0, 11.0, 1.0, wood_hi, fx)

		# Cozy perched body & gently ruffled wings
		_px(-5.0 - puff + sway_x, -9.0, 10.0 + puff * 2.0, 8.0, feather_dark, fx)
		_px(-4.0 - puff + sway_x, -9.0, 8.0 + puff * 2.0, 7.0, feather_mid, fx)
		_px(-3.0 + sway_x, -7.0, 6.0, 5.0, belly_c, fx)
		# Scalloped belly flecks
		_px(-2.0 + sway_x, -6.0, 1.0, 1.0, speck_c, fx)
		_px(1.0 + sway_x, -6.0, 1.0, 1.0, speck_c, fx)
		_px(-1.0 + sway_x, -4.0, 2.0, 1.0, speck_c, fx)

		# Head & twin ear tufts
		_px(-4.0 + sway_x, -14.0, 8.0, 5.0, feather_mid, fx)
		_px(-3.0 + sway_x, -14.0, 6.0, 1.0, feather_hi, fx)
		_px(-5.0 + sway_x, -16.0, 2.0, 2.0, feather_dark, fx)
		_px(3.0 + sway_x, -16.0, 2.0, 2.0, feather_dark, fx)

		# Claws gripping branch
		_px(-3.0, -1.0, 2.0, 2.0, beak_c, fx)
		_px(1.0, -1.0, 2.0, 2.0, beak_c, fx)

		# Tiny hooked yellow beak
		_px(-1.0 + sway_x, -10.0, 2.0, 2.0, beak_c, fx)

		# Soft glowing amber eyes (blink periodically!)
		var left_eye_x: float = (-3.0 + sway_x) * fx
		var right_eye_x: float = (1.0 + sway_x) * fx
		if blink_closed:
			_px(-3.0 + sway_x, -12.0, 2.0, 1.0, feather_dark, fx)
			_px(1.0 + sway_x, -12.0, 2.0, 1.0, feather_dark, fx)
		else:
			var glow_boost: float = 0.36 if emote_timer > 0.0 else 0.24
			draw_circle(Vector2(left_eye_x + (1.0 if fx > 0.0 else -1.0), -11.5), 2.8, Color(1.0, 0.78, 0.24, glow_boost))
			draw_circle(Vector2(right_eye_x + (1.0 if fx > 0.0 else -1.0), -11.5), 2.8, Color(1.0, 0.78, 0.24, glow_boost))
			_px(-3.0 + sway_x, -13.0, 2.0, 2.0, amber_eye, fx)
			_px(1.0 + sway_x, -13.0, 2.0, 2.0, amber_eye, fx)
			_px(-3.0 + sway_x, -13.0, 1.0, 1.0, amber_hi, fx)
			_px(1.0 + sway_x, -13.0, 1.0, 1.0, amber_hi, fx)
			_px(-2.0 + sway_x, -12.0, 1.0, 1.0, pupil_c, fx)
			_px(2.0 + sway_x, -12.0, 1.0, 1.0, pupil_c, fx)

	func _draw_bullfinch(fx: float) -> void:
		var cap_black: Color = Color(0.11, 0.12, 0.16, 1.0)
		var back_grey: Color = Color(0.45, 0.51, 0.59, 1.0)
		var back_hi: Color = Color(0.60, 0.66, 0.74, 1.0)
		var chest_red: Color = Color(0.89, 0.18, 0.22, 1.0)
		var chest_hi: Color = Color(0.98, 0.36, 0.38, 1.0)
		var chest_sh: Color = Color(0.68, 0.11, 0.15, 1.0)
		var wing_bar: Color = Color(0.96, 0.98, 1.0, 1.0)
		var leg_c: Color = Color(0.24, 0.22, 0.24, 1.0)

		var fluttering: bool = state == "flutter" or state == "flee"
		var wing_up: bool = fluttering and int(floorf(anim_time * 16.0)) % 2 == 0

		# Black tail tip
		_px(-6.0, -5.0, 3.0, 2.0, cap_black, fx)
		# Plump crimson-red breast & belly
		_px(-2.0, -7.0, 6.0, 6.0, chest_red, fx)
		_px(0.0, -6.0, 3.0, 3.0, chest_hi, fx)
		_px(-1.0, -2.0, 4.0, 1.0, chest_sh, fx)
		# Crisp blue-grey back
		_px(-4.0, -8.0, 5.0, 3.0, back_grey, fx)
		_px(-3.0, -8.0, 3.0, 1.0, back_hi, fx)
		# Jet-black cap & stubby beak
		_px(0.0, -10.0, 4.0, 3.0, cap_black, fx)
		_px(4.0, -9.0, 2.0, 2.0, Color(0.20, 0.22, 0.28, 1.0), fx)
		# Eye glint
		_px(2.0, -9.0, 1.0, 1.0, wing_bar, fx)
		# Black wing with signature white wing-bar
		if fluttering:
			if wing_up:
				_px(-4.0, -12.0, 5.0, 4.0, cap_black, fx)
				_px(-3.0, -10.0, 3.0, 1.0, wing_bar, fx)
			else:
				_px(-4.0, -5.0, 5.0, 3.0, cap_black, fx)
				_px(-3.0, -4.0, 3.0, 1.0, wing_bar, fx)
		else:
			_px(-4.0, -6.0, 4.0, 3.0, cap_black, fx)
			_px(-3.0, -5.0, 3.0, 1.0, wing_bar, fx)
			# Delicate snow-hopping legs
			_px(-1.0, -1.0, 1.0, 2.0, leg_c, fx)
			_px(1.0, -1.0, 1.0, 2.0, leg_c, fx)

	func _draw_emerald_dragonfly(fx: float) -> void:
		var body_dark: Color = Color(0.05, 0.48, 0.34, 1.0)
		var body_em: Color = Color(0.11, 0.78, 0.52, 1.0)
		var body_hi: Color = Color(0.32, 0.98, 0.72, 1.0)
		var thorax_c: Color = Color(0.18, 0.92, 0.78, 1.0)
		var eye_c: Color = Color(0.06, 0.20, 0.18, 1.0)
		var wing_c: Color = Color(0.76, 0.99, 0.95, 0.58)
		var wing_edge: Color = Color(0.95, 1.0, 1.0, 0.84)

		# Subtle emerald iridescence aura
		draw_circle(Vector2(0.0, -1.0), 4.2, Color(0.24, 0.96, 0.72, 0.14))

		# Rapid-beating translucent 4 pixel wings (~22 Hz cycle)
		var frame: int = int(floorf(anim_time * 22.0)) % 3
		if frame == 0:
			# Wings raised high
			_px(-2.0, -6.0, 5.0, 3.0, wing_c, fx)
			_px(-1.0, -6.0, 4.0, 1.0, wing_edge, fx)
			_px(-4.0, -5.0, 4.0, 2.0, wing_c, fx)
		elif frame == 1:
			# Wings swept wide horizontal shimmer
			_px(-3.0, -4.0, 6.0, 2.0, wing_c, fx)
			_px(-2.0, -4.0, 4.0, 1.0, wing_edge, fx)
			_px(-4.0, 0.0, 6.0, 2.0, wing_c, fx)
		else:
			# Wings dipped down
			_px(-2.0, 0.0, 5.0, 3.0, wing_c, fx)
			_px(-1.0, 2.0, 3.0, 1.0, wing_edge, fx)
			_px(-4.0, -1.0, 4.0, 2.0, wing_c, fx)

		# Slender segmented emerald-teal tail
		_px(-7.0, -2.0, 7.0, 2.0, body_dark, fx)
		_px(-6.0, -2.0, 2.0, 1.0, body_em, fx)
		_px(-3.0, -2.0, 2.0, 1.0, body_hi, fx)
		# Jewel thorax & compound eyes
		_px(0.0, -3.0, 3.0, 3.0, thorax_c, fx)
		_px(1.0, -3.0, 1.0, 1.0, body_hi, fx)
		_px(3.0, -3.0, 2.0, 3.0, body_em, fx)
		_px(4.0, -3.0, 1.0, 1.0, eye_c, fx)
		_px(4.0, -1.0, 1.0, 1.0, eye_c, fx)


var _player: Node2D
var _map_size: Vector2 = Vector2(832.0, 576.0)
var _flower_spots: Array[Vector2] = []
var _water_spots: Array[Vector2] = []
var _lamp_spots: Array[Vector2] = []
var _perch_spots: Array[Vector2] = []
var _path_spots: Array[Vector2] = []
var _tree_spots: Array[Vector2] = []
var _pond_spots: Array[Dictionary] = []
var _solid_obstacles: Array[Dictionary] = []

var _tex_cache: Dictionary = {}
var _butterflies: Array[Dictionary] = []
var _birds: Array[Dictionary] = []
var _soar_birds: Array[Dictionary] = []
var _dragonflies: Array[Dictionary] = []
var _bees: Array[Dictionary] = []
var _moths: Array[Dictionary] = []
var _seeds: Array[Dictionary] = []
var _seasonal_critters: Array[Dictionary] = []

var _season_id: String = "summer"
var _is_night: bool = false
var _day_alpha: float = 1.0
var _night_alpha: float = 0.0
var _owl_alpha: float = 0.0
var _clock: float = 0.0


func _ready() -> void:
	_season_id = TimeSystem.season_id
	if not EventBus.season_changed.is_connected(_on_season_changed):
		EventBus.season_changed.connect(_on_season_changed)


func _on_season_changed(season_id: String) -> void:
	_season_id = season_id


func set_season(season_id: String) -> void:
	_season_id = season_id


func _load_tex(fname: String) -> Texture2D:
	if not _tex_cache.has(fname):
		var path := "%s%s" % [WILDLIFE_DIR, fname]
		_tex_cache[fname] = load(path) if ResourceLoader.exists(path) else null
	return _tex_cache[fname] as Texture2D


func setup(map_data: Dictionary, player_ref: Node2D, map_size: Vector2) -> void:
	_player = player_ref
	_map_size = map_size
	_season_id = TimeSystem.season_id
	_collect_anchor_points(map_data)
	_spawn_butterflies()
	_spawn_birds()
	_spawn_soaring_birds()
	_spawn_dragonflies()
	_spawn_bees()
	_spawn_moths()
	_spawn_seeds()
	_spawn_seasonal_wildlife()


func set_night(is_night: bool) -> void:
	_is_night = is_night


func _collect_anchor_points(map_data: Dictionary) -> void:
	for wf in map_data.get("wildflowers", []):
		_flower_spots.append(Vector2(float(wf["x"]), float(wf["y"]) - 4.0))
	for db in map_data.get("deco_bushes", []):
		_flower_spots.append(Vector2(float(db["x"]), float(db["y"]) - 8.0))
	for b in map_data.get("bushes", []):
		_flower_spots.append(Vector2(float(b["x"]), float(b["y"]) - 8.0))
	if _flower_spots.is_empty():
		_flower_spots.append(Vector2(360.0, 280.0))

	var wt: Dictionary = map_data.get("wash_tub", {})
	if not wt.is_empty():
		_water_spots.append(Vector2(float(wt["x"]), float(wt["y"]) - 6.0))
	for wtb in map_data.get("wash_tubs", []):
		_water_spots.append(Vector2(float(wtb["x"]), float(wtb["y"]) - 6.0))
	for pnd in map_data.get("ponds", []):
		_water_spots.append(Vector2(float(pnd["x"]), float(pnd["y"]) - 8.0))
	if _water_spots.is_empty():
		_water_spots.append(_map_size * 0.5)

	for ln in map_data.get("lanterns", []):
		_lamp_spots.append(Vector2(float(ln["x"]), float(ln["y"]) - 24.0))
	for lm in map_data.get("landmarks", []):
		if (lm as Dictionary).has("light"):
			_lamp_spots.append(Vector2(float(lm["x"]), float(lm["y"]) - 18.0))
	var cf: Dictionary = map_data.get("campfire", {})
	if not cf.is_empty():
		_lamp_spots.append(Vector2(float(cf["x"]), float(cf["y"]) - 14.0))
	if _lamp_spots.is_empty():
		_lamp_spots.append(_map_size * 0.5)

	# Quiet grass clearings & nest roof spots for songbirds
	for nd in map_data.get("nests", []):
		var nd_d: Dictionary = nd as Dictionary
		var nx: float = float(nd_d.get("x", 0.0))
		var ny: float = float(nd_d.get("y", 0.0))
		_perch_spots.append(Vector2(nx + randf_range(-26.0, 26.0), ny + 14.0))
		_solid_obstacles.append({"pos": Vector2(nx, ny), "radius": 38.0})
	for _i in range(14):
		_perch_spots.append(_rand_village_pos(72.0))

	# Trees for squirrels & perched night owls + trunk obstacle avoidance
	var trees_v: Variant = map_data.get("trees", [])
	if trees_v is Array:
		for tr_v in (trees_v as Array):
			if tr_v is Dictionary:
				var tr: Dictionary = tr_v as Dictionary
				var tpos: Vector2 = Vector2(float(tr.get("x", 0.0)), float(tr.get("y", 0.0)))
				_tree_spots.append(tpos)
				_solid_obstacles.append({"pos": tpos, "radius": 16.0})
	if _tree_spots.is_empty():
		_tree_spots.append(Vector2(_map_size.x * 0.25, _map_size.y * 0.30))
		_tree_spots.append(Vector2(_map_size.x * 0.72, _map_size.y * 0.35))

	# Mossy paths for woodland hedgehogs
	var paths_v: Variant = map_data.get("paths", [])
	if paths_v is Array:
		for path_v in (paths_v as Array):
			if path_v is Dictionary:
				var pts_v: Variant = (path_v as Dictionary).get("points", [])
				if pts_v is Array:
					for pt_v in (pts_v as Array):
						if pt_v is Array and (pt_v as Array).size() >= 2:
							var pt_arr: Array = pt_v as Array
							_path_spots.append(Vector2(float(pt_arr[0]), float(pt_arr[1])))
	if _path_spots.is_empty():
		for _i in range(6):
			_path_spots.append(_rand_village_pos(64.0))

	# Ponds for shimmering emerald dragonflies & ground-critter water avoidance
	var ponds_v: Variant = map_data.get("ponds", [])
	if ponds_v is Array:
		for pnd_v in (ponds_v as Array):
			if pnd_v is Dictionary:
				var pnd: Dictionary = pnd_v as Dictionary
				_pond_spots.append({
					"pos": Vector2(float(pnd.get("x", _map_size.x * 0.5)), float(pnd.get("y", _map_size.y * 0.5))),
					"rx": maxf(24.0, float(pnd.get("rx", 48.0))),
					"ry": maxf(16.0, float(pnd.get("ry", 28.0))),
				})
	if _pond_spots.is_empty():
		var w_anchor: Vector2 = _water_spots[0] if not _water_spots.is_empty() else _map_size * 0.5
		_pond_spots.append({"pos": w_anchor, "rx": 42.0, "ry": 26.0})

	# Additional solid obstacles (boulders, landmarks, fences)
	var boulders_v: Variant = map_data.get("boulders", [])
	if boulders_v is Array:
		for bd_v in (boulders_v as Array):
			if bd_v is Dictionary:
				var bd: Dictionary = bd_v as Dictionary
				_solid_obstacles.append({"pos": Vector2(float(bd.get("x", 0.0)), float(bd.get("y", 0.0))), "radius": 20.0})
	var landmarks_v: Variant = map_data.get("landmarks", [])
	if landmarks_v is Array:
		for lm_v in (landmarks_v as Array):
			if lm_v is Dictionary:
				var lm: Dictionary = lm_v as Dictionary
				var rad: float = maxf(float(lm.get("col_w", 32.0)), float(lm.get("col_h", 20.0))) * 0.55 + 10.0
				_solid_obstacles.append({"pos": Vector2(float(lm.get("x", 0.0)), float(lm.get("y", 0.0))), "radius": rad})
	var fences_v: Variant = map_data.get("fences", [])
	if fences_v is Array:
		for fn_v in (fences_v as Array):
			if fn_v is Dictionary:
				var fn: Dictionary = fn_v as Dictionary
				_solid_obstacles.append({"pos": Vector2(float(fn.get("x", 0.0)), float(fn.get("y", 0.0))), "radius": 16.0})


func _rand_village_pos(margin: float = 48.0) -> Vector2:
	return Vector2(
		randf_range(margin, maxf(margin + 10.0, _map_size.x - margin)),
		randf_range(margin, maxf(margin + 10.0, _map_size.y - margin))
	)


func _make_critter_node(z_idx: int, shadow_rx: float = 3.5) -> Dictionary:
	var holder := Node2D.new()
	holder.z_index = z_idx
	add_child(holder)

	var shadow := GroundDotShadow.new()
	shadow.rx = shadow_rx
	shadow.ry = maxf(1.5, shadow_rx * 0.45)
	holder.add_child(shadow)

	var spr := Sprite2D.new()
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	holder.add_child(spr)
	return {"node": holder, "shadow": shadow, "spr": spr}


func _spawn_butterflies() -> void:
	for i in range(6):
		var sp: String = BUTTERFLY_TYPES[i % BUTTERFLY_TYPES.size()]
		var n := _make_critter_node(11, 3.0)
		var start: Vector2 = _flower_spots[randi() % _flower_spots.size()] + Vector2(randf_range(-24.0, 24.0), randf_range(-16.0, 16.0))
		(n["node"] as Node2D).position = start
		_butterflies.append({
			"node": n["node"],
			"shadow": n["shadow"],
			"spr": n["spr"],
			"t0": _load_tex("butterfly_%s_0.png" % sp),
			"t1": _load_tex("butterfly_%s_1.png" % sp),
			"t2": _load_tex("butterfly_%s_2.png" % sp),
			"pos": start,
			"target": _pick_flower_target(),
			"alt": randf_range(7.0, 14.0),
			"speed": randf_range(14.0, 22.0),
			"rest_timer": randf_range(0.0, 3.0),
			"phase": randf_range(0.0, TAU),
			"flap_rate": randf_range(3.2, 4.8),
			"glide_timer": randf_range(0.2, 1.4),
		})


func _pick_flower_target() -> Vector2:
	if not _flower_spots.is_empty() and randf() < 0.78:
		var base: Vector2 = _flower_spots[randi() % _flower_spots.size()]
		return (base + Vector2(randf_range(-22.0, 22.0), randf_range(-16.0, 16.0))).clamp(Vector2(36.0, 48.0), _map_size - Vector2(36.0, 28.0))
	return _rand_village_pos(44.0)


func _spawn_birds() -> void:
	for i in range(8):
		var sp: String = BIRD_TYPES[i % BIRD_TYPES.size()]
		var n := _make_critter_node(12, 4.5)
		var start: Vector2 = _perch_spots[i % _perch_spots.size()]
		(n["node"] as Node2D).position = start
		_birds.append({
			"node": n["node"],
			"shadow": n["shadow"],
			"spr": n["spr"],
			"idle": _load_tex("bird_%s_idle.png" % sp),
			"peck": _load_tex("bird_%s_peck.png" % sp),
			"fly0": _load_tex("bird_%s_fly0.png" % sp),
			"fly1": _load_tex("bird_%s_fly1.png" % sp),
			"pos": start,
			"start_pos": start,
			"target": start,
			"state": "idle", # idle | peck | hop | fly
			"timer": randf_range(1.2, 4.0),
			"flight_t": 0.0,
			"flight_dur": 1.0,
			"alt": 0.0,
			"facing_left": randf() < 0.5,
			"peck_phase": randf_range(0.0, TAU),
		})


func _spawn_soaring_birds() -> void:
	for i in range(3):
		var sp: String = BIRD_TYPES[(i * 2 + 1) % BIRD_TYPES.size()]
		var n := _make_critter_node(16, 4.0)
		var start_x := -40.0 if (i % 2 == 0) else _map_size.x + 40.0
		var y_base := 180.0 + float(i) * 320.0
		var pos := Vector2(start_x, y_base)
		(n["node"] as Node2D).position = pos
		_soar_birds.append({
			"node": n["node"],
			"shadow": n["shadow"],
			"spr": n["spr"],
			"fly0": _load_tex("bird_%s_fly0.png" % sp),
			"fly1": _load_tex("bird_%s_fly1.png" % sp),
			"pos": pos,
			"dir": 1.0 if (i % 2 == 0) else -1.0,
			"speed": randf_range(46.0, 62.0),
			"alt": randf_range(50.0, 68.0),
			"phase": randf_range(0.0, TAU),
			"wait_timer": float(i) * 3.8,
		})


func _spawn_dragonflies() -> void:
	for i in range(4):
		var n := _make_critter_node(11, 2.5)
		var anchor: Vector2 = _water_spots[i % _water_spots.size()]
		(n["node"] as Node2D).position = anchor
		_dragonflies.append({
			"node": n["node"],
			"shadow": n["shadow"],
			"spr": n["spr"],
			"t0": _load_tex("dragonfly_0.png"),
			"t1": _load_tex("dragonfly_1.png"),
			"home": anchor,
			"pos": anchor,
			"target": anchor + Vector2(20.0, -8.0),
			"wait_timer": randf_range(0.4, 1.8),
			"alt": randf_range(9.0, 14.0),
			"phase": randf_range(0.0, TAU),
		})


func _spawn_bees() -> void:
	for i in range(4):
		var n := _make_critter_node(11, 2.0)
		var anchor: Vector2 = _flower_spots[(i * 5) % _flower_spots.size()]
		_bees.append({
			"node": n["node"],
			"shadow": n["shadow"],
			"spr": n["spr"],
			"t0": _load_tex("bumblebee_0.png"),
			"t1": _load_tex("bumblebee_1.png"),
			"anchor": anchor,
			"phase": randf_range(0.0, TAU),
			"speed": randf_range(1.6, 2.3),
			"radius": Vector2(randf_range(16.0, 26.0), randf_range(10.0, 16.0)),
		})


func _spawn_moths() -> void:
	for i in range(7):
		var n := _make_critter_node(14, 2.2)
		var anchor: Vector2 = _lamp_spots[i % _lamp_spots.size()]
		var spr := n["spr"] as Sprite2D
		spr.modulate = Color(1.0, 0.98, 0.84, 1.0)
		_moths.append({
			"node": n["node"],
			"shadow": n["shadow"],
			"spr": spr,
			"t0": _load_tex("moth_luna_0.png"),
			"t1": _load_tex("moth_luna_1.png"),
			"anchor": anchor,
			"phase": randf_range(0.0, TAU),
			"speed": randf_range(1.8, 2.8),
			"radius": Vector2(randf_range(12.0, 22.0), randf_range(7.0, 13.0)),
		})


func _spawn_seeds() -> void:
	var stex := _load_tex("dandelion_seed.png")
	for _i in range(10):
		var spr := Sprite2D.new()
		spr.texture = stex
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.z_index = 13
		spr.modulate = Color(1.0, 1.0, 0.96, 0.82)
		var pos := _rand_village_pos(16.0)
		spr.position = pos
		add_child(spr)
		_seeds.append({
			"spr": spr,
			"pos": pos,
			"vx": randf_range(6.0, 12.0),
			"vy": randf_range(-2.0, 3.5),
			"phase": randf_range(0.0, TAU),
		})


func _process(delta: float) -> void:
	_clock += delta
	var target_day := 0.0 if _is_night else 1.0
	var target_night := 1.0 if _is_night else 0.0
	var target_owl: float = 1.0 if (_is_night or TimeSystem.get_phase() == "evening") else 0.0
	_day_alpha = move_toward(_day_alpha, target_day, delta * 1.1)
	_night_alpha = move_toward(_night_alpha, target_night, delta * 1.1)
	_owl_alpha = move_toward(_owl_alpha, target_owl, delta * 1.1)

	var ppos := _player.global_position if _player != null else Vector2(-9999.0, -9999.0)

	if _day_alpha > 0.02:
		_update_butterflies(delta, ppos)
		_update_birds(delta, ppos)
		_update_soaring_birds(delta)
		_update_dragonflies(delta)
		_update_bees()
	else:
		_set_group_visible(_butterflies, false)
		_set_group_visible(_birds, false)
		_set_group_visible(_soar_birds, false)
		_set_group_visible(_dragonflies, false)
		_set_group_visible(_bees, false)

	if _night_alpha > 0.02:
		_update_moths()
	else:
		_set_group_visible(_moths, false)

	_update_seasonal_wildlife(delta, ppos)
	_update_seeds(delta)


func _set_group_visible(arr: Array[Dictionary], vis: bool) -> void:
	for item in arr:
		(item["node"] as Node2D).visible = vis


func _update_butterflies(delta: float, ppos: Vector2) -> void:
	for b in _butterflies:
		var holder := b["node"] as Node2D
		var spr := b["spr"] as Sprite2D
		var shadow := b["shadow"] as Node2D
		holder.visible = true
		holder.modulate.a = _day_alpha

		var pos := b["pos"] as Vector2
		if pos.distance_to(ppos) < 36.0 and float(b["rest_timer"]) > 0.0:
			b["rest_timer"] = 0.0
			var away := (pos - ppos).normalized()
			if away == Vector2.ZERO:
				away = Vector2.RIGHT
			b["target"] = (pos + away * randf_range(42.0, 74.0)).clamp(Vector2(36.0, 48.0), _map_size - Vector2(36.0, 28.0))

		var resting := float(b["rest_timer"]) > 0.0
		if resting:
			b["rest_timer"] = float(b["rest_timer"]) - delta
			# Gentle slow wing sunning: mostly softly folded (_2) with occasional half-open (_1)
			spr.texture = b["t1"] if sin(_clock * 1.1 + float(b["phase"])) > 0.78 else b["t2"]
			spr.position = Vector2(0.0, -4.0)
			shadow.modulate.a = 0.25
		else:
			var target := b["target"] as Vector2
			var to_t := target - pos
			if to_t.length() < 4.0:
				if randf() < 0.65:
					b["rest_timer"] = randf_range(2.8, 5.8)
				b["target"] = _pick_flower_target()
			else:
				var dir := to_t.normalized()
				var sway := Vector2(-dir.y, dir.x) * sin(_clock * 2.8 + float(b["phase"])) * 7.0
				pos += (dir * float(b["speed"]) + sway) * delta
				pos = pos.clamp(Vector2(28.0, 36.0), _map_size - Vector2(28.0, 24.0))
				b["pos"] = pos
				spr.flip_h = dir.x < -0.1
			var bob := sin(_clock * 3.4 + float(b["phase"])) * 2.2
			spr.position = Vector2(0.0, -(float(b["alt"]) + bob))
			# Calm 3-frame wing cycle (0 -> 1 -> 2 -> 1) with natural open-wing glides!
			b["glide_timer"] = float(b["glide_timer"]) - delta
			if float(b["glide_timer"]) < -0.55:
				b["glide_timer"] = randf_range(1.1, 2.2)
			if float(b["glide_timer"]) <= 0.0:
				spr.texture = b["t0"]
			else:
				var cyc := int(floor(fmod(_clock * float(b["flap_rate"]) + float(b["phase"]), 4.0)))
				if cyc == 0:
					spr.texture = b["t0"]
				elif cyc == 2:
					spr.texture = b["t2"]
				else:
					spr.texture = b["t1"]
			shadow.modulate.a = 0.72

		holder.position = Vector2(roundf(pos.x), roundf(pos.y))


func _update_birds(delta: float, ppos: Vector2) -> void:
	for bird in _birds:
		var holder := bird["node"] as Node2D
		var spr := bird["spr"] as Sprite2D
		var shadow := bird["shadow"] as Node2D
		holder.visible = true
		holder.modulate.a = _day_alpha

		var pos := bird["pos"] as Vector2
		var st := str(bird["state"])

		# Startle into flight if Popushok runs close
		if st != "fly" and pos.distance_to(ppos) < 42.0:
			_start_bird_flight(bird, ppos)
			st = "fly"

		if st == "idle":
			bird["timer"] = float(bird["timer"]) - delta
			spr.texture = bird["idle"]
			spr.position = Vector2(0.0, -4.0)
			shadow.scale = Vector2.ONE
			if float(bird["timer"]) <= 0.0:
				var roll := randf()
				if roll < 0.45:
					bird["state"] = "peck"
					bird["timer"] = randf_range(1.1, 2.4)
				elif roll < 0.85:
					bird["state"] = "hop"
					bird["start_pos"] = pos
					bird["target"] = (pos + Vector2(randf_range(-20.0, 20.0), randf_range(-10.0, 10.0))).clamp(Vector2(44.0, 56.0), _map_size - Vector2(44.0, 32.0))
					bird["facing_left"] = (bird["target"] as Vector2).x < pos.x
					bird["flight_t"] = 0.0
					bird["flight_dur"] = 0.34
				else:
					_start_bird_flight(bird, Vector2(-9999.0, -9999.0))
		elif st == "peck":
			bird["timer"] = float(bird["timer"]) - delta
			spr.texture = bird["peck"] if fmod(_clock * 4.2 + float(bird["peck_phase"]), 1.0) < 0.55 else bird["idle"]
			spr.position = Vector2(0.0, -4.0)
			shadow.scale = Vector2.ONE
			if float(bird["timer"]) <= 0.0:
				bird["state"] = "idle"
				bird["timer"] = randf_range(0.8, 2.2)
		elif st == "hop":
			bird["flight_t"] = float(bird["flight_t"]) + delta / float(bird["flight_dur"])
			var t := clampf(float(bird["flight_t"]), 0.0, 1.0)
			pos = (bird["start_pos"] as Vector2).lerp(bird["target"] as Vector2, t)
			bird["pos"] = pos
			var arc := sin(t * PI) * 5.0
			spr.texture = bird["idle"]
			spr.position = Vector2(0.0, -4.0 - arc)
			shadow.scale = Vector2.ONE * (1.0 - 0.25 * sin(t * PI))
			if t >= 1.0:
				bird["state"] = "idle"
				bird["timer"] = randf_range(1.0, 2.8)
		elif st == "fly":
			bird["flight_t"] = float(bird["flight_t"]) + delta / float(bird["flight_dur"])
			var t := clampf(float(bird["flight_t"]), 0.0, 1.0)
			pos = (bird["start_pos"] as Vector2).lerp(bird["target"] as Vector2, t)
			bird["pos"] = pos
			var arc := sin(t * PI) * 42.0
			spr.texture = bird["fly0"] if fmod(_clock * 11.0, 1.0) < 0.5 else bird["fly1"]
			spr.position = Vector2(0.0, -4.0 - arc)
			shadow.scale = Vector2.ONE * clampf(1.0 - arc / 65.0, 0.45, 1.0)
			if t >= 1.0:
				bird["state"] = "idle"
				bird["timer"] = randf_range(2.4, 5.2)

		spr.flip_h = bool(bird["facing_left"])
		holder.position = Vector2(roundf(pos.x), roundf(pos.y))


func _start_bird_flight(bird: Dictionary, avoid_pos: Vector2) -> void:
	var pos := bird["pos"] as Vector2
	var dest := _perch_spots[randi() % _perch_spots.size()]
	if avoid_pos.x > -1000.0:
		for _try in range(4):
			var cand := _rand_village_pos(54.0)
			if cand.distance_to(avoid_pos) > 120.0:
				dest = cand
				break
	bird["state"] = "fly"
	bird["start_pos"] = pos
	bird["target"] = dest
	bird["facing_left"] = dest.x < pos.x
	bird["flight_t"] = 0.0
	bird["flight_dur"] = clampf(pos.distance_to(dest) / 92.0, 0.9, 2.8)


func _update_soaring_birds(delta: float) -> void:
	for sb in _soar_birds:
		var holder := sb["node"] as Node2D
		var spr := sb["spr"] as Sprite2D
		var shadow := sb["shadow"] as Node2D
		if float(sb["wait_timer"]) > 0.0:
			sb["wait_timer"] = float(sb["wait_timer"]) - delta
			holder.visible = false
			continue
		holder.visible = true
		holder.modulate.a = _day_alpha
		var pos := sb["pos"] as Vector2
		var dir := float(sb["dir"])
		pos.x += dir * float(sb["speed"]) * delta
		pos.y += sin(_clock * 1.1 + float(sb["phase"])) * 10.0 * delta
		sb["pos"] = pos

		var out_right := dir > 0.0 and pos.x > _map_size.x + 56.0
		var out_left := dir < 0.0 and pos.x < -56.0
		if out_right or out_left:
			sb["dir"] = -dir
			pos.x = -48.0 if (-dir) > 0.0 else _map_size.x + 48.0
			pos.y = randf_range(90.0, _map_size.y - 90.0)
			sb["pos"] = pos
			sb["wait_timer"] = randf_range(3.0, 7.5)
			continue

		spr.flip_h = dir < 0.0
		var glide := sin(_clock * 1.6 + float(sb["phase"])) > 0.35
		spr.texture = sb["fly1"] if glide else (sb["fly0"] if fmod(_clock * 7.5, 1.0) < 0.5 else sb["fly1"])
		spr.position = Vector2(0.0, -float(sb["alt"]))
		shadow.modulate.a = 0.45
		holder.position = Vector2(roundf(pos.x), roundf(pos.y))


func _update_dragonflies(delta: float) -> void:
	for df in _dragonflies:
		var holder := df["node"] as Node2D
		var spr := df["spr"] as Sprite2D
		holder.visible = true
		holder.modulate.a = _day_alpha

		var pos := df["pos"] as Vector2
		if float(df["wait_timer"]) > 0.0:
			df["wait_timer"] = float(df["wait_timer"]) - delta
		else:
			var target := df["target"] as Vector2
			var to_t := target - pos
			if to_t.length() < 3.0:
				df["wait_timer"] = randf_range(0.7, 2.0)
				df["target"] = ((df["home"] as Vector2) + Vector2(randf_range(-48.0, 48.0), randf_range(-28.0, 28.0))).clamp(Vector2(36.0, 48.0), _map_size - Vector2(36.0, 28.0))
			else:
				var dir := to_t.normalized()
				pos += dir * 68.0 * delta
				df["pos"] = pos
				spr.flip_h = dir.x < 0.0

		var bob := sin(_clock * 7.0 + float(df["phase"])) * 1.5
		spr.position = Vector2(0.0, -(float(df["alt"]) + bob))
		spr.texture = df["t0"] if fmod(_clock * 18.0 + float(df["phase"]), 1.0) < 0.5 else df["t1"]
		holder.position = Vector2(roundf(pos.x), roundf(pos.y))


func _update_bees() -> void:
	for bee in _bees:
		var holder := bee["node"] as Node2D
		var spr := bee["spr"] as Sprite2D
		holder.visible = true
		holder.modulate.a = _day_alpha
		var t := _clock * float(bee["speed"]) + float(bee["phase"])
		var rad := bee["radius"] as Vector2
		var anchor := bee["anchor"] as Vector2
		var dx := sin(t) * rad.x
		var dy := sin(t * 2.0) * rad.y * 0.65
		var vx := cos(t) * rad.x
		spr.flip_h = vx < 0.0
		spr.position = Vector2(0.0, -9.0 + sin(t * 4.0) * 1.5)
		spr.texture = bee["t0"] if fmod(_clock * 16.0, 1.0) < 0.5 else bee["t1"]
		holder.position = Vector2(roundf(anchor.x + dx), roundf(anchor.y + dy))


func _update_moths() -> void:
	for m in _moths:
		var holder := m["node"] as Node2D
		var spr := m["spr"] as Sprite2D
		holder.visible = true
		holder.modulate.a = _night_alpha
		var t := _clock * float(m["speed"]) + float(m["phase"])
		var rad := m["radius"] as Vector2
		var anchor := m["anchor"] as Vector2
		var ox := cos(t) * rad.x
		var oy := sin(t * 1.3) * rad.y
		spr.flip_h = -sin(t) < 0.0
		spr.position = Vector2(0.0, -8.0 + sin(t * 3.0) * 2.0)
		spr.texture = m["t0"] if fmod(_clock * 9.0 + float(m["phase"]), 1.0) < 0.55 else m["t1"]
		holder.position = Vector2(roundf(anchor.x + ox), roundf(anchor.y + oy))


func _update_seeds(delta: float) -> void:
	for s in _seeds:
		var spr := s["spr"] as Sprite2D
		var pos := s["pos"] as Vector2
		pos.x += float(s["vx"]) * delta
		pos.y += (float(s["vy"]) + sin(_clock * 1.6 + float(s["phase"])) * 4.0) * delta
		if pos.x > _map_size.x + 12.0:
			pos.x = -12.0
			pos.y = randf_range(24.0, _map_size.y - 24.0)
		if pos.y < 12.0:
			pos.y = _map_size.y - 16.0
		elif pos.y > _map_size.y - 12.0:
			pos.y = 16.0
		s["pos"] = pos
		spr.position = Vector2(roundf(pos.x), roundf(pos.y))
		spr.modulate.a = 0.45 if _is_night else 0.82


func _is_solid_blocked(pos: Vector2, avoid_water: bool = true) -> bool:
	if pos.x < 42.0 or pos.y < 52.0 or pos.x > _map_size.x - 42.0 or pos.y > _map_size.y - 36.0:
		return true
	for obs: Dictionary in _solid_obstacles:
		var opos: Vector2 = obs["pos"] as Vector2
		var orad: float = float(obs["radius"])
		if pos.distance_squared_to(opos) < orad * orad:
			return true
	if avoid_water:
		for pnd: Dictionary in _pond_spots:
			var ppos: Vector2 = pnd["pos"] as Vector2
			var rx: float = float(pnd["rx"]) + 10.0
			var ry: float = float(pnd["ry"]) + 8.0
			var dx: float = (pos.x - ppos.x) / rx
			var dy: float = (pos.y - ppos.y) / ry
			if dx * dx + dy * dy < 1.0:
				return true
	return false


func _find_clear_spot(preferred: Vector2, radius_jitter: float, avoid_water: bool = true) -> Vector2:
	var min_p: Vector2 = Vector2(46.0, 56.0)
	var max_p: Vector2 = Vector2(maxf(64.0, _map_size.x - 46.0), maxf(72.0, _map_size.y - 40.0))
	var base: Vector2 = preferred.clamp(min_p, max_p)
	if not _is_solid_blocked(base, avoid_water):
		return base
	for attempt in range(16):
		var ang: float = (float(attempt) / 16.0) * TAU + randf_range(-0.2, 0.2)
		var dist: float = radius_jitter * (0.45 + 0.12 * float(attempt % 5))
		var cand: Vector2 = (base + Vector2(cos(ang) * dist, sin(ang) * dist * 0.78)).clamp(min_p, max_p)
		if not _is_solid_blocked(cand, avoid_water):
			return cand
	for _try in range(14):
		var rand_p: Vector2 = _rand_village_pos(54.0)
		if not _is_solid_blocked(rand_p, avoid_water):
			return rand_p
	return base


func _make_seasonal_critter_node(species: String, z_idx: int, shadow_rx: float) -> Dictionary:
	var holder := Node2D.new()
	holder.z_index = z_idx
	holder.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(holder)

	var shadow := GroundDotShadow.new()
	shadow.rx = shadow_rx
	shadow.ry = maxf(1.5, shadow_rx * 0.45)
	holder.add_child(shadow)

	var sprite := SeasonalCritterSprite.new()
	sprite.species = species
	holder.add_child(sprite)
	return {"node": holder, "shadow": shadow, "sprite": sprite}


func _spawn_seasonal_wildlife() -> void:
	# Total = 11 light WebGL2-friendly pixel-art seasonal critters (<= 12 cap):
	# 2 Hedgehogs, 2 Red Squirrels, 2 Night Owls, 3 Winter Bullfinches, 2 Emerald Pond Dragonflies

	# 1. Woodland Hedgehogs carrying a tiny red-capped mushroom (Spring / Summer / Autumn)
	for i in range(2):
		var raw_anchor: Vector2 = _path_spots[(i * 7 + 2) % _path_spots.size()]
		var start: Vector2 = _find_clear_spot(raw_anchor + Vector2(randf_range(-18.0, 18.0), randf_range(-14.0, 14.0)), 36.0, true)
		var nodes: Dictionary = _make_seasonal_critter_node("hedgehog", 12, 5.0)
		(nodes["node"] as Node2D).position = start
		_seasonal_critters.append({
			"species": "hedgehog",
			"node": nodes["node"],
			"shadow": nodes["shadow"],
			"sprite": nodes["sprite"],
			"home": start,
			"pos": start,
			"start_pos": start,
			"target": start,
			"state": "idle",
			"timer": randf_range(0.8, 2.4),
			"move_t": 0.0,
			"move_dur": 1.0,
			"facing_left": (i % 2 == 1),
			"phase": randf_range(0.0, TAU),
			"react_cd": 0.0,
			"vis_alpha": 0.0,
		})

	# 2. Fluffy Red Squirrels near trees & trunks (Spring / Autumn)
	for i in range(2):
		var tree_anchor: Vector2 = _tree_spots[(i * 11 + 3) % _tree_spots.size()]
		var start: Vector2 = _find_clear_spot(tree_anchor + Vector2(24.0 if i % 2 == 0 else -24.0, 14.0), 34.0, true)
		var nodes: Dictionary = _make_seasonal_critter_node("squirrel", 12, 4.5)
		(nodes["node"] as Node2D).position = start
		_seasonal_critters.append({
			"species": "squirrel",
			"node": nodes["node"],
			"shadow": nodes["shadow"],
			"sprite": nodes["sprite"],
			"home": tree_anchor,
			"pos": start,
			"start_pos": start,
			"target": start,
			"state": "nibble",
			"timer": randf_range(1.6, 3.6),
			"move_t": 0.0,
			"move_dur": 0.42,
			"facing_left": (i % 2 == 1),
			"phase": randf_range(0.0, TAU),
			"react_cd": 0.0,
			"vis_alpha": 0.0,
		})

	# 3. Blinking Night Owls perched near treetop/branch spots (Dusk & Night, all seasons)
	for i in range(2):
		var tree_anchor: Vector2 = _tree_spots[(i * 15 + 5) % _tree_spots.size()]
		var perch: Vector2 = Vector2(tree_anchor.x + (6.0 if i % 2 == 0 else -6.0), maxf(44.0, tree_anchor.y - 30.0))
		var nodes: Dictionary = _make_seasonal_critter_node("night_owl", 18, 3.5)
		(nodes["node"] as Node2D).position = perch
		(nodes["shadow"] as Node2D).modulate.a = 0.22
		(nodes["shadow"] as Node2D).position = Vector2(0.0, 3.0)
		_seasonal_critters.append({
			"species": "night_owl",
			"node": nodes["node"],
			"shadow": nodes["shadow"],
			"sprite": nodes["sprite"],
			"home": perch,
			"pos": perch,
			"start_pos": perch,
			"target": perch,
			"state": "perch",
			"timer": randf_range(2.2, 4.6),
			"blink_timer": randf_range(1.8, 4.2),
			"blink_left": 0.0,
			"ruffle_left": 0.0,
			"facing_left": (i % 2 == 1),
			"phase": randf_range(0.0, TAU),
			"react_cd": 0.0,
			"vis_alpha": 0.0,
		})

	# 4. Plump Red-Breasted Winter Bullfinches (Winter)
	for i in range(3):
		var seed_p: Vector2 = _perch_spots[(i * 4 + 1) % _perch_spots.size()]
		var start: Vector2 = _find_clear_spot(seed_p, 42.0, true)
		var nodes: Dictionary = _make_seasonal_critter_node("winter_bullfinch", 12, 4.0)
		(nodes["node"] as Node2D).position = start
		_seasonal_critters.append({
			"species": "winter_bullfinch",
			"node": nodes["node"],
			"shadow": nodes["shadow"],
			"sprite": nodes["sprite"],
			"home": start,
			"pos": start,
			"start_pos": start,
			"target": start,
			"state": "idle",
			"timer": randf_range(0.9, 2.5),
			"move_t": 0.0,
			"move_dur": 0.45,
			"facing_left": (i % 2 == 1),
			"phase": randf_range(0.0, TAU),
			"react_cd": 0.0,
			"vis_alpha": 0.0,
		})

	# 5. Shimmering Emerald Pond Dragonflies (Spring & Summer)
	for i in range(2):
		var pond: Dictionary = _pond_spots[i % _pond_spots.size()]
		var pcenter: Vector2 = pond["pos"] as Vector2
		var prx: float = float(pond["rx"])
		var pry: float = float(pond["ry"])
		var start: Vector2 = pcenter + Vector2(randf_range(-prx * 0.5, prx * 0.5), randf_range(-pry * 0.5, pry * 0.5))
		var nodes: Dictionary = _make_seasonal_critter_node("emerald_dragonfly", 14, 2.5)
		(nodes["node"] as Node2D).position = start
		_seasonal_critters.append({
			"species": "emerald_dragonfly",
			"node": nodes["node"],
			"shadow": nodes["shadow"],
			"sprite": nodes["sprite"],
			"home": pcenter,
			"pond_rx": prx,
			"pond_ry": pry,
			"pos": start,
			"start_pos": start,
			"target": start + Vector2(18.0, -8.0),
			"state": "hover",
			"timer": randf_range(0.8, 2.0),
			"alt": randf_range(10.0, 15.0),
			"facing_left": (i % 2 == 1),
			"phase": randf_range(0.0, TAU),
			"react_cd": 0.0,
			"vis_alpha": 0.0,
		})


func _get_seasonal_target_alpha(species: String) -> float:
	match species:
		"hedgehog":
			if _season_id == "spring" or _season_id == "summer" or _season_id == "autumn":
				return maxf(_day_alpha, 0.65)
			return 0.0
		"squirrel":
			if _season_id == "spring" or _season_id == "autumn":
				return _day_alpha
			return 0.0
		"night_owl":
			return _owl_alpha
		"winter_bullfinch":
			if _season_id == "winter":
				return _day_alpha
			return 0.0
		"emerald_dragonfly":
			if _season_id == "spring" or _season_id == "summer":
				return _day_alpha
			return 0.0
	return 0.0


func _update_seasonal_wildlife(delta: float, ppos: Vector2) -> void:
	for c: Dictionary in _seasonal_critters:
		var sp: String = str(c["species"])
		var holder: Node2D = c["node"] as Node2D
		var shadow: Node2D = c["shadow"] as Node2D
		var spr: SeasonalCritterSprite = c["sprite"] as SeasonalCritterSprite

		var target_a: float = _get_seasonal_target_alpha(sp)
		var cur_a: float = move_toward(float(c["vis_alpha"]), target_a, delta * 1.25)
		c["vis_alpha"] = cur_a
		if cur_a <= 0.02:
			holder.visible = false
			continue

		holder.visible = true
		holder.modulate.a = cur_a
		spr.anim_time = _clock + float(c["phase"])
		if spr.emote_timer > 0.0:
			spr.emote_timer = maxf(0.0, spr.emote_timer - delta)
		if float(c["react_cd"]) > 0.0:
			c["react_cd"] = maxf(0.0, float(c["react_cd"]) - delta)

		match sp:
			"hedgehog":
				_step_hedgehog(c, spr, shadow, delta, ppos)
			"squirrel":
				_step_squirrel(c, spr, shadow, delta, ppos)
			"night_owl":
				_step_night_owl(c, spr, delta, ppos)
			"winter_bullfinch":
				_step_bullfinch(c, spr, shadow, delta, ppos)
			"emerald_dragonfly":
				_step_emerald_dragonfly(c, spr, shadow, delta, ppos)

		var pos: Vector2 = c["pos"] as Vector2
		spr.facing_left = bool(c["facing_left"])
		spr.state = str(c["state"])
		spr.queue_redraw()
		holder.position = Vector2(roundf(pos.x), roundf(pos.y))


func _step_hedgehog(c: Dictionary, spr: SeasonalCritterSprite, shadow: Node2D, delta: float, ppos: Vector2) -> void:
	var pos: Vector2 = c["pos"] as Vector2
	var st: String = str(c["state"])
	spr.snout_twitch = 0.5 + 0.5 * sin(_clock * 9.5 + float(c["phase"]))
	var dist_p: float = pos.distance_to(ppos)

	if dist_p < 46.0 and float(c["react_cd"]) <= 0.0 and st != "shy" and st != "flee":
		c["react_cd"] = 3.6
		if randf() < 0.52:
			# Cute shy spiky curl with blush/pip!
			c["state"] = "shy"
			c["timer"] = randf_range(1.4, 2.3)
			spr.emote_kind = "shy"
			spr.emote_timer = 1.35
		else:
			# Brisk shy trot away along the path
			var away: Vector2 = (pos - ppos).normalized()
			if away == Vector2.ZERO:
				away = Vector2.RIGHT
			var dest: Vector2 = _find_clear_spot(pos + away * randf_range(44.0, 68.0), 28.0, true)
			c["state"] = "flee"
			c["start_pos"] = pos
			c["target"] = dest
			c["facing_left"] = dest.x < pos.x
			c["move_t"] = 0.0
			c["move_dur"] = clampf(pos.distance_to(dest) / 36.0, 0.7, 2.2)
			spr.emote_kind = "shy"
			spr.emote_timer = 1.1
		st = str(c["state"])

	if st == "idle" or st == "shy":
		c["timer"] = float(c["timer"]) - delta
		spr.position = Vector2.ZERO
		shadow.scale = Vector2.ONE
		if float(c["timer"]) <= 0.0:
			var anchor: Vector2 = _path_spots[randi() % _path_spots.size()] if randf() < 0.75 else (c["home"] as Vector2)
			var dest: Vector2 = _find_clear_spot(pos.lerp(anchor, 0.45) + Vector2(randf_range(-34.0, 34.0), randf_range(-24.0, 24.0)), 26.0, true)
			c["state"] = "walk"
			c["start_pos"] = pos
			c["target"] = dest
			c["facing_left"] = dest.x < pos.x
			c["move_t"] = 0.0
			c["move_dur"] = clampf(pos.distance_to(dest) / 18.0, 1.1, 4.0)
	elif st == "walk" or st == "flee":
		c["move_t"] = float(c["move_t"]) + delta / maxf(0.1, float(c["move_dur"]))
		var t: float = clampf(float(c["move_t"]), 0.0, 1.0)
		pos = (c["start_pos"] as Vector2).lerp(c["target"] as Vector2, t)
		c["pos"] = pos
		spr.position = Vector2.ZERO
		shadow.scale = Vector2.ONE
		if t >= 1.0:
			c["state"] = "idle"
			c["timer"] = randf_range(1.6, 3.8)


func _step_squirrel(c: Dictionary, spr: SeasonalCritterSprite, shadow: Node2D, delta: float, ppos: Vector2) -> void:
	var pos: Vector2 = c["pos"] as Vector2
	var st: String = str(c["state"])
	var dist_p: float = pos.distance_to(ppos)

	if dist_p < 52.0 and float(c["react_cd"]) <= 0.0 and st != "flee":
		c["react_cd"] = 3.2
		var away: Vector2 = (pos - ppos).normalized()
		if away == Vector2.ZERO:
			away = Vector2.LEFT
		var home_tree: Vector2 = c["home"] as Vector2
		var desired: Vector2 = pos + away * randf_range(42.0, 66.0)
		if desired.distance_to(home_tree) > 120.0:
			desired = home_tree + away * 28.0
		var dest: Vector2 = _find_clear_spot(desired, 30.0, true)
		c["state"] = "flee"
		c["start_pos"] = pos
		c["target"] = dest
		c["facing_left"] = dest.x < pos.x
		c["move_t"] = 0.0
		c["move_dur"] = clampf(pos.distance_to(dest) / 76.0, 0.38, 0.95)
		spr.emote_kind = "wave" if randf() < 0.45 else "shy"
		spr.emote_timer = 1.15
		st = "flee"

	if st == "idle" or st == "nibble":
		c["timer"] = float(c["timer"]) - delta
		spr.position = Vector2.ZERO
		shadow.scale = Vector2.ONE
		if float(c["timer"]) <= 0.0:
			var roll: float = randf()
			if st == "idle" and roll < 0.45:
				c["state"] = "nibble"
				c["timer"] = randf_range(2.0, 4.2)
			else:
				var home_tree: Vector2 = c["home"] as Vector2
				var hop_anchor: Vector2 = home_tree if pos.distance_to(home_tree) > 85.0 else pos
				var dest: Vector2 = _find_clear_spot(hop_anchor + Vector2(randf_range(-38.0, 38.0), randf_range(-26.0, 26.0)), 26.0, true)
				c["state"] = "hop"
				c["start_pos"] = pos
				c["target"] = dest
				c["facing_left"] = dest.x < pos.x
				c["move_t"] = 0.0
				c["move_dur"] = clampf(pos.distance_to(dest) / 58.0, 0.32, 0.72)
	elif st == "hop" or st == "flee":
		c["move_t"] = float(c["move_t"]) + delta / maxf(0.1, float(c["move_dur"]))
		var t: float = clampf(float(c["move_t"]), 0.0, 1.0)
		pos = (c["start_pos"] as Vector2).lerp(c["target"] as Vector2, t)
		c["pos"] = pos
		var arc_h: float = 11.0 if st == "flee" else 8.0
		var arc: float = sin(t * PI) * arc_h
		spr.position = Vector2(0.0, -arc)
		shadow.scale = Vector2.ONE * (1.0 - 0.30 * sin(t * PI))
		if t >= 1.0:
			c["state"] = "nibble" if randf() < 0.55 else "idle"
			c["timer"] = randf_range(1.2, 3.0)


func _step_night_owl(c: Dictionary, spr: SeasonalCritterSprite, delta: float, ppos: Vector2) -> void:
	var pos: Vector2 = c["pos"] as Vector2
	var dist_p: float = pos.distance_to(ppos)

	# Periodic amber-eye blink
	var blink_left: float = float(c["blink_left"])
	if blink_left > 0.0:
		blink_left -= delta
		c["blink_left"] = maxf(0.0, blink_left)
		spr.blink_closed = true
	else:
		spr.blink_closed = false
		c["blink_timer"] = float(c["blink_timer"]) - delta
		if float(c["blink_timer"]) <= 0.0:
			c["blink_left"] = randf_range(0.15, 0.24)
			c["blink_timer"] = randf_range(2.6, 5.4)

	# Gentle periodic feather ruffle
	var ruffle_left: float = float(c["ruffle_left"])
	if ruffle_left > 0.0:
		ruffle_left -= delta
		c["ruffle_left"] = maxf(0.0, ruffle_left)
		spr.ruffle_amount = clampf(ruffle_left * 2.5, 0.0, 1.0)
	else:
		spr.ruffle_amount = 0.0
		c["timer"] = float(c["timer"]) - delta
		if float(c["timer"]) <= 0.0:
			c["ruffle_left"] = randf_range(0.45, 0.75)
			c["timer"] = randf_range(4.2, 8.5)
			if randf() < 0.35:
				c["facing_left"] = not bool(c["facing_left"])

	# Friendly owl reaction when Popushok walks beneath its tree
	if dist_p < 74.0 and float(c["react_cd"]) <= 0.0:
		c["react_cd"] = 4.5
		c["facing_left"] = ppos.x < pos.x
		c["blink_left"] = 0.0
		spr.blink_closed = false
		c["ruffle_left"] = 0.72
		spr.emote_kind = "wave"
		spr.emote_timer = 1.6

	var bob: float = sin(_clock * 1.4 + float(c["phase"])) * 0.6
	spr.position = Vector2(0.0, bob)


func _step_bullfinch(c: Dictionary, spr: SeasonalCritterSprite, shadow: Node2D, delta: float, ppos: Vector2) -> void:
	var pos: Vector2 = c["pos"] as Vector2
	var st: String = str(c["state"])
	var dist_p: float = pos.distance_to(ppos)

	if dist_p < 48.0 and float(c["react_cd"]) <= 0.0 and st != "flee":
		c["react_cd"] = 3.0
		var away: Vector2 = (pos - ppos).normalized()
		if away == Vector2.ZERO:
			away = Vector2.RIGHT
		var dest: Vector2 = _find_clear_spot(pos + away * randf_range(52.0, 84.0), 34.0, true)
		c["state"] = "flee"
		c["start_pos"] = pos
		c["target"] = dest
		c["facing_left"] = dest.x < pos.x
		c["move_t"] = 0.0
		c["move_dur"] = clampf(pos.distance_to(dest) / 68.0, 0.55, 1.35)
		spr.emote_kind = "heart" if randf() < 0.4 else "shy"
		spr.emote_timer = 1.15
		st = "flee"

	if st == "idle":
		c["timer"] = float(c["timer"]) - delta
		spr.position = Vector2.ZERO
		shadow.scale = Vector2.ONE
		if float(c["timer"]) <= 0.0:
			if randf() < 0.62:
				var dest: Vector2 = _find_clear_spot(pos + Vector2(randf_range(-24.0, 24.0), randf_range(-16.0, 16.0)), 22.0, true)
				c["state"] = "hop"
				c["start_pos"] = pos
				c["target"] = dest
				c["facing_left"] = dest.x < pos.x
				c["move_t"] = 0.0
				c["move_dur"] = 0.34
			else:
				var home_p: Vector2 = c["home"] as Vector2
				var center: Vector2 = home_p if pos.distance_to(home_p) > 110.0 else pos
				var dest: Vector2 = _find_clear_spot(center + Vector2(randf_range(-64.0, 64.0), randf_range(-42.0, 42.0)), 32.0, true)
				c["state"] = "flutter"
				c["start_pos"] = pos
				c["target"] = dest
				c["facing_left"] = dest.x < pos.x
				c["move_t"] = 0.0
				c["move_dur"] = clampf(pos.distance_to(dest) / 56.0, 0.65, 1.55)
	elif st == "hop":
		c["move_t"] = float(c["move_t"]) + delta / maxf(0.1, float(c["move_dur"]))
		var t: float = clampf(float(c["move_t"]), 0.0, 1.0)
		pos = (c["start_pos"] as Vector2).lerp(c["target"] as Vector2, t)
		c["pos"] = pos
		var arc: float = sin(t * PI) * 6.0
		spr.position = Vector2(0.0, -arc)
		shadow.scale = Vector2.ONE * (1.0 - 0.25 * sin(t * PI))
		if t >= 1.0:
			c["state"] = "idle"
			c["timer"] = randf_range(0.9, 2.4)
	elif st == "flutter" or st == "flee":
		c["move_t"] = float(c["move_t"]) + delta / maxf(0.1, float(c["move_dur"]))
		var t: float = clampf(float(c["move_t"]), 0.0, 1.0)
		pos = (c["start_pos"] as Vector2).lerp(c["target"] as Vector2, t)
		c["pos"] = pos
		var arc_h: float = 24.0 if st == "flee" else 18.0
		var arc: float = sin(t * PI) * arc_h
		spr.position = Vector2(0.0, -arc)
		shadow.scale = Vector2.ONE * clampf(1.0 - arc / 48.0, 0.48, 1.0)
		if t >= 1.0:
			c["state"] = "idle"
			c["timer"] = randf_range(1.4, 3.4)


func _step_emerald_dragonfly(c: Dictionary, spr: SeasonalCritterSprite, shadow: Node2D, delta: float, ppos: Vector2) -> void:
	var pos: Vector2 = c["pos"] as Vector2
	var home: Vector2 = c["home"] as Vector2
	var rx: float = float(c.get("pond_rx", 46.0))
	var ry: float = float(c.get("pond_ry", 28.0))
	var dist_p: float = pos.distance_to(ppos)

	if dist_p < 44.0 and float(c["react_cd"]) <= 0.0:
		c["react_cd"] = 2.4
		var away: Vector2 = (pos - ppos).normalized()
		if away == Vector2.ZERO:
			away = Vector2.RIGHT
		var dart_p: Vector2 = home + Vector2(away.x * rx * 0.72, away.y * ry * 0.72)
		c["target"] = dart_p.clamp(Vector2(40.0, 48.0), _map_size - Vector2(40.0, 32.0))
		c["state"] = "dart"
		c["timer"] = 0.0
		spr.emote_kind = "wave"
		spr.emote_timer = 0.85

	var st: String = str(c["state"])
	if st == "hover":
		c["timer"] = float(c["timer"]) - delta
		if float(c["timer"]) <= 0.0:
			var ang: float = randf_range(0.0, TAU)
			var r_scale: float = randf_range(0.25, 0.88)
			var next_t: Vector2 = home + Vector2(cos(ang) * rx * r_scale, sin(ang) * ry * r_scale)
			c["target"] = next_t.clamp(Vector2(40.0, 48.0), _map_size - Vector2(40.0, 32.0))
			c["state"] = "dart"
	else:
		var target: Vector2 = c["target"] as Vector2
		var to_t: Vector2 = target - pos
		if to_t.length() < 3.5:
			c["state"] = "hover"
			c["timer"] = randf_range(0.65, 1.85)
		else:
			var dir: Vector2 = to_t.normalized()
			pos += dir * 78.0 * delta
			c["pos"] = pos
			c["facing_left"] = dir.x < -0.05

	var hover_bob: float = sin(_clock * 7.8 + float(c["phase"])) * 1.6
	var alt: float = float(c["alt"]) + hover_bob
	spr.position = Vector2(0.0, -alt)
	shadow.modulate.a = 0.42
