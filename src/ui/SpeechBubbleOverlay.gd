class_name SpeechBubbleOverlay
extends Node2D

## Pixel-art storybook overhead speech bubble anchored by its tail tip at (0, 0).

const PIX := 4.0
const BASE_SCALE := 0.25
const FONT_BOLD_PATH := "res://assets/original/fonts/Philosopher-Bold.ttf"
const FONT_SIZE := 20
const LINE_SPACING := 2
const TAIL_H := 12.0
const BORDER_PX := 8.0
const INNER_PAD_X := 12.0
const INNER_PAD_Y := 10.0
const MAX_TEXT_W := 224.0
const MIN_BUBBLE_W := 80.0
const POP_IN_TIME := 0.18
const FADE_OUT_TIME := 0.24
const SEPARATION_PAD_PX := 3.0

var _para: TextParagraph
var _font: Font
var _box_w: float = MIN_BUBBLE_W
var _box_h: float = 48.0
var _text_w: float = MIN_BUBBLE_W
var _text_h: float = 24.0
var _duration: float = 1.8
var _elapsed: float = 0.0
var _theme_kind: String = "forest"
var _text_layer: Node2D
var _nudge_offset: Vector2 = Vector2.ZERO


func _init() -> void:
	mouse_filter_ignore()
	_font = PopuhovoTheme.get_bold_font()


func _ready() -> void:
	if not is_in_group("active_speech_bubbles"):
		add_to_group("active_speech_bubbles")
	_ensure_text_layer()


func _ensure_text_layer() -> void:
	if _text_layer != null:
		return
	_text_layer = SpeechBubbleTextLayer.new()
	_text_layer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(_text_layer)


func mouse_filter_ignore() -> void:
	# Node2D doesn't intercept mouse events; label sets MOUSE_FILTER_IGNORE explicitly.
	pass


func show_bubble(text: String, duration: float = 1.8, theme_kind: String = "forest") -> void:
	if _font == null:
		_font = PopuhovoTheme.get_bold_font()
	if _font == null:
		return
	_ensure_text_layer()

	_theme_kind = theme_kind
	_duration = maxf(1.1, duration)
	_elapsed = 0.0
	_nudge_offset = Vector2.ZERO

	_para = TextParagraph.new()
	_para.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_para.break_flags = TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND | TextServer.BREAK_ADAPTIVE
	_para.add_string(text, _font, FONT_SIZE)
	_para.width = -1.0
	var unwrapped_sz := _para.get_size()
	var label_w := ceilf(unwrapped_sz.x) + 8.0

	if unwrapped_sz.x > MAX_TEXT_W:
		_para.width = MAX_TEXT_W
		var line_count := maxi(1, _para.get_line_count())
		var max_lw := 0.0
		for i in range(line_count):
			max_lw = maxf(max_lw, _para.get_line_size(i).x)
		_para.width = maxf(MIN_BUBBLE_W - (BORDER_PX + INNER_PAD_X) * 2.0, ceilf(max_lw) + 8.0)
		label_w = ceilf(_para.width)
	else:
		_para.width = maxf(MIN_BUBBLE_W - (BORDER_PX + INNER_PAD_X) * 2.0, ceilf(unwrapped_sz.x) + 8.0)
		label_w = ceilf(_para.width)

	var lc := maxi(1, _para.get_line_count())
	var total_h := 0.0
	for i in range(lc):
		total_h += _para.get_line_size(i).y
	total_h += float(lc - 1) * float(LINE_SPACING)
	var label_h := ceilf(total_h) + 4.0

	var raw_w := maxf(MIN_BUBBLE_W, label_w + (BORDER_PX + INNER_PAD_X) * 2.0)
	var raw_h := maxf(48.0, label_h + (BORDER_PX + INNER_PAD_Y) * 2.0)
	# Snap width to even multiple of PIX (8 px) so -_box_w * 0.5 aligns cleanly on PIX grid
	var step_w := PIX * 2.0
	_box_w = ceilf(raw_w / step_w) * step_w
	_box_h = ceilf(raw_h / PIX) * PIX

	_text_w = _para.width
	_text_h = total_h

	visible = true
	modulate = Color(1.0, 1.0, 1.0, 1.0)
	queue_redraw()
	if _text_layer != null:
		_text_layer.call("set_data", _para, -_text_w * 0.5, -TAIL_H - _box_h + (_box_h - _text_h) * 0.5, float(LINE_SPACING))


func get_world_bubble_rect() -> Rect2:
	var gs := global_scale
	var sx := maxf(0.05, absf(gs.x))
	var sy := maxf(0.05, absf(gs.y))
	var world_w := _box_w * sx
	var world_h := (_box_h + TAIL_H) * sy
	var gp := global_position
	return Rect2(gp.x - world_w * 0.5, gp.y - world_h, world_w, world_h)


func _compute_separation_nudge(base_pos: Vector2, parent_scale: Vector2) -> Vector2:
	if not is_inside_tree() or not is_visible_in_tree():
		return Vector2.ZERO
	var tree := get_tree()
	if tree == null:
		return Vector2.ZERO

	var my_id := get_instance_id()
	var lower_bubbles: Array[SpeechBubbleOverlay] = []
	for node in tree.get_nodes_in_group("active_speech_bubbles"):
		if node == self or not (node is SpeechBubbleOverlay):
			continue
		var other := node as SpeechBubbleOverlay
		if not is_instance_valid(other) or not other.visible or not other.is_visible_in_tree():
			continue
		if other.get_instance_id() < my_id:
			lower_bubbles.append(other)

	if lower_bubbles.is_empty():
		return Vector2.ZERO

	lower_bubbles.sort_custom(func(a: SpeechBubbleOverlay, b: SpeechBubbleOverlay) -> bool:
		return a.get_instance_id() < b.get_instance_id()
	)

	var parent_2d := get_parent() as Node2D
	var base_world_pos := parent_2d.to_global(base_pos) if parent_2d != null else base_pos
	var gs := global_scale
	var sx := maxf(0.05, absf(gs.x))
	var sy := maxf(0.05, absf(gs.y))
	var my_w := _box_w * sx
	var my_h := (_box_h + TAIL_H) * sy
	var my_rect := Rect2(base_world_pos.x - my_w * 0.5, base_world_pos.y - my_h, my_w, my_h)
	var world_nudge := Vector2.ZERO

	for other in lower_bubbles:
		var other_rect := other.get_world_bubble_rect()
		if not my_rect.grow(SEPARATION_PAD_PX).intersects(other_rect):
			continue
		var push_up := (my_rect.position.y + my_rect.size.y) - (other_rect.position.y - SEPARATION_PAD_PX)
		if push_up > 0.0:
			world_nudge.y -= push_up
			my_rect.position.y -= push_up
		var my_cx := my_rect.position.x + my_rect.size.x * 0.5
		var other_cx := other_rect.position.x + other_rect.size.x * 0.5
		var dx := my_cx - other_cx
		if absf(dx) < 26.0:
			var side := 1.0 if dx >= 0.0 else -1.0
			if absf(dx) < 1.0:
				side = 1.0 if (my_id % 2 == 0) else -1.0
			var push_x := side * minf(12.0, (26.0 - absf(dx)) * 0.35)
			world_nudge.x += push_x
			my_rect.position.x += push_x

	var psx := maxf(0.15, absf(parent_scale.x))
	var psy := maxf(0.15, absf(parent_scale.y))
	return Vector2(world_nudge.x / psx, world_nudge.y / psy)


func update_bubble(delta: float, anchor_pos: Vector2, parent_scale: Vector2) -> void:
	if not visible:
		return
	_elapsed += delta
	if _elapsed >= _duration:
		visible = false
		_nudge_offset = Vector2.ZERO
		return

	var anim_scale := 1.0
	if _elapsed < POP_IN_TIME:
		var t := clampf(_elapsed / POP_IN_TIME, 0.0, 1.0)
		if t < 0.72:
			var k := t / 0.72
			anim_scale = lerpf(0.68, 1.05, sin(k * PI * 0.5))
		else:
			var k := (t - 0.72) / 0.28
			anim_scale = lerpf(1.05, 1.0, k)

	var alpha := 1.0
	var rise_y := 0.0
	var rem := _duration - _elapsed
	if rem < FADE_OUT_TIME:
		var f := clampf(rem / FADE_OUT_TIME, 0.0, 1.0)
		alpha = f * f
		rise_y = -(1.0 - f) * 2.4
		anim_scale *= lerpf(0.92, 1.0, f)

	var float_y := sin(_elapsed * 3.4) * 0.55
	var comp_x := BASE_SCALE / maxf(0.15, absf(parent_scale.x))
	var comp_y := BASE_SCALE / maxf(0.15, absf(parent_scale.y))
	scale = Vector2(comp_x * anim_scale, comp_y * anim_scale)

	var base_pos := anchor_pos + Vector2(0.0, float_y + rise_y)
	var target_nudge := _compute_separation_nudge(base_pos, parent_scale)
	if delta <= 0.0:
		_nudge_offset = target_nudge
	else:
		_nudge_offset = _nudge_offset.lerp(target_nudge, clampf(delta * 10.0, 0.0, 1.0))

	position = base_pos + _nudge_offset
	modulate = Color(1.0, 1.0, 1.0, alpha)


func _draw() -> void:
	var p := PIX
	var x0 := -_box_w * 0.5
	var x1 := _box_w * 0.5
	var y_bot := -TAIL_H
	var y_top := -TAIL_H - _box_h

	var ol := Color("#341D10")
	var wood := Color("#8A5831")
	var bevel := Color("#AE7646")
	var fill := Color("#FFF6DE")
	var hi := Color("#FFFDF5")
	var shade := Color("#ECD6AA")
	if _theme_kind == "trepuh":
		wood = Color("#6F533F")
		bevel = Color("#8C6C54")
		fill = Color("#F6ECDA")
		hi = Color("#FBF4E4")
		shade = Color("#DFD0B5")
	elif _theme_kind == "fire":
		ol = Color("#3A150D")
		wood = Color("#7D3422")
		bevel = Color("#B85A38")
		fill = Color("#FFF6E0")
		hi = Color("#FFFDF5")
		shade = Color("#F0D3A4")
	elif _theme_kind == "swamp":
		ol = Color("#1F2E1B")
		wood = Color("#3F5A36")
		bevel = Color("#5F824E")
		fill = Color("#F8F6E0")
		hi = Color("#FEFEF2")
		shade = Color("#DFE4BA")

	var shadow := Color(0.12, 0.06, 0.03, 0.24)

	# 1. Soft drop shadow underneath bubble and tail
	draw_rect(Rect2(x0 + p * 2.0, y_top + p * 2.0, _box_w - p * 2.0, _box_h - p * 0.5), shadow)
	draw_rect(Rect2(-p * 1.5, y_bot, p * 4.0, p), shadow)
	draw_rect(Rect2(-p * 0.5, y_bot + p, p * 2.0, p), shadow)

	# 2. Stepped dark umber outer outline
	draw_rect(Rect2(x0 + p, y_top, _box_w - p * 2.0, _box_h), ol)
	draw_rect(Rect2(x0, y_top + p, _box_w, _box_h - p * 2.0), ol)

	# 3. Carved birch-wood / bark frame + top-left sunlit bevel
	draw_rect(Rect2(x0 + p, y_top + p, _box_w - p * 2.0, _box_h - p * 2.0), wood)
	draw_rect(Rect2(x0 + p * 2.0, y_top + p, _box_w - p * 4.0, p), bevel)
	draw_rect(Rect2(x0 + p, y_top + p * 2.0, p, _box_h - p * 4.0), bevel)

	# 4. Warm cream parchment interior + top glint & bottom warmth shade
	draw_rect(Rect2(x0 + p * 2.0, y_top + p * 2.0, _box_w - p * 4.0, _box_h - p * 4.0), fill)
	draw_rect(Rect2(x0 + p * 2.0, y_top + p * 2.0, _box_w - p * 4.0, p), hi)
	draw_rect(Rect2(x0 + p * 2.0, y_bot - p * 3.0, _box_w - p * 4.0, p), shade)

	# 5. Stepped pixel speech pointer tail pointing down to (0, 0)
	# Row 1 (y_bot - p): merge across bottom wood border cleanly
	draw_rect(Rect2(-p * 3.0, y_bot - p, p, p), ol)
	draw_rect(Rect2(-p * 2.0, y_bot - p, p, p), shade)
	draw_rect(Rect2(-p, y_bot - p, p * 2.0, p), fill)
	draw_rect(Rect2(p, y_bot - p, p, p), shade)
	draw_rect(Rect2(p * 2.0, y_bot - p, p, p), ol)

	# Row 2 (y_bot): upper tail
	draw_rect(Rect2(-p * 2.0, y_bot, p, p), ol)
	draw_rect(Rect2(-p, y_bot, p * 2.0, p), shade)
	draw_rect(Rect2(p, y_bot, p, p), ol)

	# Row 3 (y_bot + p): middle tail tip
	draw_rect(Rect2(-p * 1.5, y_bot + p, p, p), ol)
	draw_rect(Rect2(-p * 0.5, y_bot + p, p, p), wood)
	draw_rect(Rect2(p * 0.5, y_bot + p, p, p), ol)

	# Row 4 (y_bot + 2p = -4): tail tip ending cleanly at y = 0
	draw_rect(Rect2(-p * 0.5, -p, p, p), ol)

	# 6. Character-themed micro pixel accent in top-right corner
	var ax := x1 - p * 2.0
	var ay := y_top
	match _theme_kind:
		"royal":
			var gold_dk := Color("#E8B63E")
			var gold_lt := Color("#FFF3A8")
			# Subtle gold corner dots inside parchment
			draw_rect(Rect2(x0 + p * 2.0, y_top + p * 2.0, p, p), gold_dk)
			draw_rect(Rect2(x1 - p * 3.0, y_bot - p * 3.0, p, p), gold_dk)
			# Golden 4-point pixel star
			draw_rect(Rect2(ax, ay - p, p, p * 3.0), gold_dk)
			draw_rect(Rect2(ax - p, ay, p * 3.0, p), gold_dk)
			draw_rect(Rect2(ax, ay, p, p), gold_lt)
		"snow":
			var ice_md := Color("#7CCDF5")
			var ice_lt := Color("#E0F6FF")
			draw_rect(Rect2(x0 + p * 2.0, y_top + p * 2.0, p, p), ice_md)
			# Tiny frosty crystal
			draw_rect(Rect2(ax, ay - p, p, p * 3.0), ice_md)
			draw_rect(Rect2(ax - p, ay, p * 3.0, p), ice_md)
			draw_rect(Rect2(ax, ay, p, p), ice_lt)
			draw_rect(Rect2(ax + p, ay - p, p, p), ice_lt)
		"fire":
			var ruby := Color("#D93844")
			var ember_gold := Color("#F5BA42")
			var ember_core := Color("#FFF3A6")
			# Subtle ruby corner dot inside parchment
			draw_rect(Rect2(x0 + p * 2.0, y_top + p * 2.0, p, p), ruby)
			# Ruby-gold ember diamond accent
			draw_rect(Rect2(ax, ay - p, p, p), ember_gold)
			draw_rect(Rect2(ax, ay + p, p, p), ember_gold)
			draw_rect(Rect2(ax - p, ay, p, p), ruby)
			draw_rect(Rect2(ax + p, ay, p, p), ruby)
			draw_rect(Rect2(ax, ay, p, p), ember_core)
			draw_rect(Rect2(ax + p, ay - p, p, p), Color("#FFD86B"))
		"swamp":
			var glow_halo := Color(0.28, 0.88, 0.52, 0.36)
			var emerald := Color("#3AD474")
			var firefly_core := Color("#DCFF9A")
			# Subtle emerald corner dot inside parchment
			draw_rect(Rect2(x0 + p * 2.0, y_top + p * 2.0, p, p), emerald)
			# Glowing emerald firefly/lantern dot accent
			draw_rect(Rect2(ax - p, ay - p, p * 3.0, p * 3.0), glow_halo)
			draw_rect(Rect2(ax, ay - p, p, p * 3.0), emerald)
			draw_rect(Rect2(ax - p, ay, p * 3.0, p), emerald)
			draw_rect(Rect2(ax, ay, p, p), firefly_core)
		"trepuh":
			var twig_dk := Color("#8A6D48")
			var twig_lt := Color("#B59462")
			# Tiny twig curl / leaf bud
			draw_rect(Rect2(ax - p, ay, p * 2.0, p), twig_dk)
			draw_rect(Rect2(ax, ay - p, p, p), twig_lt)
			draw_rect(Rect2(ax + p, ay - p, p, p), twig_dk)
		_:
			var stem := Color("#2E4D1B")
			var leaf_dk := Color("#6EA542")
			var leaf_lt := Color("#92C95A")
			# Tiny 2-tone moss leaf sprig
			draw_rect(Rect2(ax - p, ay, p, p), stem)
			draw_rect(Rect2(ax, ay - p, p * 2.0, p), leaf_dk)
			draw_rect(Rect2(ax, ay, p, p), leaf_lt)
			draw_rect(Rect2(ax + p, ay - p * 2.0, p, p), leaf_lt)

	# 7. Crisp LINEAR text rendered on dedicated child layer
	if _text_layer != null:
		_text_layer.queue_redraw()


class SpeechBubbleTextLayer:
	extends Node2D

	var _para: TextParagraph
	var _tx: float = 0.0
	var _ty: float = 0.0
	var _line_spacing: float = 2.0

	func set_data(para: TextParagraph, tx: float, ty: float, ls: float) -> void:
		_para = para
		_tx = tx
		_ty = ty
		_line_spacing = ls
		queue_redraw()

	func _draw() -> void:
		if _para == null:
			return
		var ci := get_canvas_item()
		var y := _ty
		var lc := _para.get_line_count()
		for i in range(lc):
			_para.draw_line(ci, Vector2(_tx, y + 2.0), i, Color(1.0, 0.98, 0.92, 0.72))
			_para.draw_line(ci, Vector2(_tx, y), i, Color(0.16, 0.08, 0.03, 1.0))
			y += _para.get_line_size(i).y + _line_spacing
