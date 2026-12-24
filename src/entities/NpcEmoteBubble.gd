class_name NpcEmoteBubble
extends Node2D

## Lightweight, zero-overlap 16-bit floating emote bubble with spring pop-in,
## gentle bobbing, and rising pixel accent sparkles/hearts.

const BG_PATH := "res://assets/original/ui/emotes/emote_bubble_bg.png"
const ICON_PATHS: Dictionary = {
	"heart": "res://assets/original/ui/emotes/emote_heart.png",
	"tea": "res://assets/original/ui/emotes/emote_tea.png",
	"pie": "res://assets/original/ui/emotes/emote_pie.png",
	"lilac": "res://assets/original/ui/emotes/emote_lilac.png",
	"music": "res://assets/original/ui/emotes/emote_music.png",
	"sparkle": "res://assets/original/ui/emotes/emote_sparkle.png",
	"sun_moon": "res://assets/original/ui/emotes/emote_sun_moon.png",
	"snowflake": "res://assets/original/ui/emotes/emote_snowflake.png",
}

const WORLD_SCALE := 0.86
const POP_IN_TIME := 0.24
const FADE_OUT_TIME := 0.26
const SPEECH_CLEARANCE_PX := 4.0

static var _tex_cache: Dictionary = {}

var _bg_sprite: Sprite2D
var _icon_sprite: Sprite2D
var _active: bool = false
var _emote_id: String = ""
var _elapsed: float = 0.0
var _duration: float = 2.6
var _smooth_y_offset: float = 0.0


static func _load_tex_safe(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if _tex_cache.has(path):
		var cached: Variant = _tex_cache.get(path, null)
		if cached is Texture2D:
			return cached as Texture2D
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		var loaded: Variant = load(path)
		if loaded is Texture2D:
			tex = loaded as Texture2D
	if tex == null:
		var abs_path: String = ProjectSettings.globalize_path(path)
		if FileAccess.file_exists(abs_path):
			var img := Image.new()
			if img.load(abs_path) == OK:
				tex = ImageTexture.create_from_image(img)
	if tex != null:
		_tex_cache[path] = tex
	return tex


static func _normalize_emote_id(raw_id: String) -> String:
	var key: String = raw_id.strip_edges().to_lower()
	if key.begins_with("emote_"):
		key = key.substr(6)
	if ICON_PATHS.has(key):
		return key
	return "sparkle"


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	visible = false

	_bg_sprite = Sprite2D.new()
	_bg_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_bg_sprite.texture = _load_tex_safe(BG_PATH)
	# Bottom tip of 26x24 sprite sits cleanly at local (0, 0)
	_bg_sprite.position = Vector2(0.0, -12.0)
	add_child(_bg_sprite)

	_icon_sprite = Sprite2D.new()
	_icon_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# Centered inside the 26x24 cream parchment area (rows 2..17 -> y = -14)
	_icon_sprite.position = Vector2(0.0, -14.0)
	add_child(_icon_sprite)


func show_emote(emote_id: String, duration: float = 2.6) -> void:
	var norm_id: String = _normalize_emote_id(emote_id)
	var icon_path: String = str(ICON_PATHS.get(norm_id, ""))
	var icon_tex: Texture2D = _load_tex_safe(icon_path)
	if _bg_sprite != null and _bg_sprite.texture == null:
		_bg_sprite.texture = _load_tex_safe(BG_PATH)
	if _icon_sprite != null:
		_icon_sprite.texture = icon_tex
		_icon_sprite.scale = Vector2.ONE
	_emote_id = norm_id
	_duration = maxf(0.8, duration)
	_elapsed = 0.0
	_active = true
	visible = true
	modulate = Color(1.0, 1.0, 1.0, 1.0)
	queue_redraw()


func hide_emote() -> void:
	_active = false
	visible = false
	_smooth_y_offset = 0.0


func is_emote_active() -> bool:
	return _active and visible


func update_bubble(delta: float, head_anchor: Vector2, parent_scale: Vector2, speech_bubble: Node = null) -> void:
	if not _active:
		if visible:
			visible = false
		return

	_elapsed += delta
	if _elapsed >= _duration:
		hide_emote()
		return

	# Spring pop-in scale: 0.35 -> 1.16 -> 0.96 -> 1.0
	var anim_scale: float = 1.0
	if _elapsed < POP_IN_TIME:
		var t: float = clampf(_elapsed / POP_IN_TIME, 0.0, 1.0)
		if t < 0.58:
			var k: float = t / 0.58
			anim_scale = lerpf(0.35, 1.16, sin(k * PI * 0.5))
		elif t < 0.84:
			var k2: float = (t - 0.58) / 0.26
			anim_scale = lerpf(1.16, 0.96, k2)
		else:
			var k3: float = (t - 0.84) / 0.16
			anim_scale = lerpf(0.96, 1.0, k3)

	var alpha: float = 1.0
	var exit_rise: float = 0.0
	var rem: float = _duration - _elapsed
	if rem < FADE_OUT_TIME:
		var f: float = clampf(rem / FADE_OUT_TIME, 0.0, 1.0)
		alpha = f * f
		exit_rise = -(1.0 - f) * 3.5
		anim_scale *= lerpf(0.88, 1.0, f)

	var bob_y: float = sin(_elapsed * 4.2) * 1.15
	if _icon_sprite != null:
		var pulse: float = 1.0 + sin(_elapsed * 5.4) * 0.045
		_icon_sprite.scale = Vector2(pulse, pulse)

	var psx: float = maxf(0.15, absf(parent_scale.x))
	var psy: float = maxf(0.15, absf(parent_scale.y))
	var comp_x: float = (WORLD_SCALE / psx) * anim_scale
	var comp_y: float = (WORLD_SCALE / psy) * anim_scale
	scale = Vector2(comp_x, comp_y)

	# Compute clean non-overlapping vertical offset when a text SpeechBubbleOverlay is open
	var target_extra_y: float = 0.0
	var target_x: float = head_anchor.x
	if speech_bubble != null and is_instance_valid(speech_bubble) and speech_bubble is SpeechBubbleOverlay:
		var sb := speech_bubble as SpeechBubbleOverlay
		if sb.visible and sb.is_visible_in_tree():
			var srect: Rect2 = sb.get_world_bubble_rect()
			var p2d := get_parent() as Node2D
			if p2d != null:
				var desired_world_y: float = srect.position.y - SPEECH_CLEARANCE_PX
				var desired_world_x: float = srect.position.x + srect.size.x * 0.5
				var local_pt: Vector2 = p2d.to_local(Vector2(desired_world_x, desired_world_y))
				target_extra_y = minf(-18.0, local_pt.y - head_anchor.y)
				target_x = local_pt.x
			else:
				target_extra_y = -28.0

	if delta <= 0.0:
		_smooth_y_offset = target_extra_y
	else:
		_smooth_y_offset = lerpf(_smooth_y_offset, target_extra_y, clampf(delta * 14.0, 0.0, 1.0))

	position = Vector2(target_x, head_anchor.y + _smooth_y_offset + bob_y + exit_rise)
	modulate = Color(1.0, 1.0, 1.0, alpha)
	queue_redraw()


func _draw() -> void:
	if not _active:
		return
	var env: float = clampf(_elapsed / 0.25, 0.0, 1.0) * clampf((_duration - _elapsed) / 0.26, 0.0, 1.0)
	if env <= 0.02:
		return

	match _emote_id:
		"heart":
			for i in range(2):
				var p: float = fmod(_elapsed * 0.72 + float(i) * 0.5, 1.0)
				var side: float = -1.0 if i == 0 else 1.0
				var hx: float = floorf(side * (12.5 + sin(_elapsed * 3.8 + float(i) * 2.0) * 1.5))
				var hy: float = floorf(-15.0 - p * 9.0)
				var ha: float = sin(p * PI) * 0.92 * env
				var hcol := Color(1.0, 0.44, 0.66, ha)
				draw_rect(Rect2(hx - 1.0, hy, 1.0, 1.0), hcol)
				draw_rect(Rect2(hx + 1.0, hy, 1.0, 1.0), hcol)
				draw_rect(Rect2(hx - 1.0, hy + 1.0, 3.0, 1.0), hcol)
				draw_rect(Rect2(hx, hy + 2.0, 1.0, 1.0), hcol)
		"lilac":
			for i in range(3):
				var p: float = fmod(_elapsed * 0.58 + float(i) * 0.33, 1.0)
				var sx: float = floorf(-11.0 + float(i) * 11.0 + sin(_elapsed * 2.8 + float(i) * 1.7) * 2.5)
				var sy: float = floorf(-18.0 - p * 7.0 + p * p * 4.0)
				var sa: float = sin(p * PI) * 0.92 * env
				var col := Color(0.84, 0.64, 0.99, sa) if i % 2 == 0 else Color(0.95, 0.84, 1.0, sa)
				draw_rect(Rect2(sx, sy, 2.0, 1.0), col)
				draw_rect(Rect2(sx + 1.0, sy + 1.0, 1.0, 1.0), col)
		"tea", "pie":
			for i in range(2):
				var p: float = fmod(_elapsed * 0.66 + float(i) * 0.5, 1.0)
				var sx: float = floorf((-5.0 if i == 0 else 5.0) + sin(_elapsed * 4.0 + float(i) * 2.2) * 1.6)
				var sy: float = floorf(-23.0 - p * 7.0)
				var sa: float = sin(p * PI) * 0.78 * env
				var col := Color(1.0, 0.95, 0.84, sa)
				draw_rect(Rect2(sx, sy, 1.0, 2.0), col)
		"snowflake":
			for i in range(2):
				var p: float = fmod(_elapsed * 0.62 + float(i) * 0.5, 1.0)
				var side: float = -1.0 if i == 0 else 1.0
				var cx: float = floorf(side * 13.0 + cos(_elapsed * 3.0 + float(i)) * 1.5)
				var cy: float = floorf(-18.0 - p * 7.0)
				var ca: float = sin(p * PI) * 0.92 * env
				var col := Color(0.68, 0.93, 1.0, ca)
				draw_rect(Rect2(cx, cy - 1.0, 1.0, 3.0), col)
				draw_rect(Rect2(cx - 1.0, cy, 3.0, 1.0), col)
		_:
			# Golden 4-pixel star glints for music, sparkle, sun_moon
			for i in range(2):
				var p: float = fmod(_elapsed * 0.75 + float(i) * 0.5, 1.0)
				var side: float = -1.0 if i == 0 else 1.0
				var gx: float = floorf(side * 13.0)
				var gy: float = floorf(-19.0 - p * 7.0)
				var ga: float = sin(p * PI) * 0.95 * env
				var col := Color(1.0, 0.90, 0.42, ga) if i == 0 else Color(1.0, 0.98, 0.84, ga)
				draw_rect(Rect2(gx, gy - 1.0, 1.0, 3.0), col)
				draw_rect(Rect2(gx - 1.0, gy, 3.0, 1.0), col)
