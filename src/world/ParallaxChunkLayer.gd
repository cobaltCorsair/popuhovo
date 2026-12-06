class_name ParallaxChunkLayer
extends Node2D

## Endless horizontal parallax strip using chunked Sprite2D regions & zoom-aware scaling.
## Always call update_for_camera() strictly AFTER Camera2D position/zoom update each frame.

@export var texture: Texture2D
@export var scroll: float = 1.0
@export var chunk_width: int = 64
@export var ahead: int = 2
@export var debug_outline: bool = false

var chunks: Dictionary = {}  # int chunk_idx -> Sprite2D
var spawn_count: int = 0
var free_count: int = 0

var _last_visible_w: float = 320.0
var _last_grow: float = 1.0
var _last_layer_scale: float = 1.0
var _last_layer_center_x: float = 0.0
var _last_first: int = 0
var _last_last: int = -1


func reset_chunks() -> void:
	for k in chunks.keys():
		var spr: Node = chunks[k]
		if is_instance_valid(spr):
			spr.queue_free()
	chunks.clear()
	spawn_count = 0
	free_count = 0


func update_for_camera(cam_center: Vector2, base_view_size: Vector2, zoom: float = 1.0) -> void:
	if texture == null or chunk_width <= 0:
		return
	var tex_w := texture.get_width()
	var tex_h := texture.get_height()
	if tex_w <= 0 or tex_h <= 0:
		return

	var grow := 1.0 + (zoom - 1.0) * scroll
	var layer_scale := grow / maxf(zoom, 0.0001)
	var visible_w := base_view_size.x / maxf(grow, 0.0001)
	var layer_center_x := cam_center.x * scroll
	var layer_left := layer_center_x - visible_w * 0.5

	scale = Vector2(layer_scale, layer_scale)
	position = Vector2(
		cam_center.x - layer_center_x * layer_scale,
		cam_center.y - float(tex_h) * 0.5 * layer_scale
	)

	var first := int(floor(layer_left / float(chunk_width))) - ahead
	var last := int(floor((layer_left + visible_w) / float(chunk_width))) + ahead

	var to_remove: Array[int] = []
	for k_v in chunks.keys():
		var k := int(k_v)
		if k < first or k > last:
			to_remove.append(k)
	for k in to_remove:
		var spr: Node = chunks[k]
		if is_instance_valid(spr):
			remove_child(spr)
			spr.queue_free()
		chunks.erase(k)
		free_count += 1

	for k in range(first, last + 1):
		if not chunks.has(k):
			var u := posmod(k * chunk_width, tex_w)
			var piece := Sprite2D.new()
			piece.texture = texture
			piece.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			piece.centered = false
			piece.region_enabled = true
			piece.region_rect = Rect2(u, 0, chunk_width, tex_h)
			piece.position = Vector2(float(k * chunk_width), 0.0)
			add_child(piece)
			chunks[k] = piece
			spawn_count += 1

	_last_visible_w = visible_w
	_last_grow = grow
	_last_layer_scale = layer_scale
	_last_layer_center_x = layer_center_x
	_last_first = first
	_last_last = last
	if debug_outline:
		queue_redraw()


func screen_x_for_layer_x(layer_x: float, cam_center: Vector2, base_view_size: Vector2, zoom: float = 1.0) -> float:
	var grow := 1.0 + (zoom - 1.0) * scroll
	var layer_scale := grow / maxf(zoom, 0.0001)
	var world_x := position.x + layer_x * layer_scale
	return (base_view_size.x * 0.5 + (world_x - cam_center.x)) * zoom


func screen_scale_for_zoom(zoom: float = 1.0) -> float:
	return _last_layer_scale * zoom


func _draw() -> void:
	if not debug_outline or texture == null:
		return
	var th := float(texture.get_height())
	for k_v in chunks.keys():
		var k := int(k_v)
		draw_rect(Rect2(float(k * chunk_width), 0.0, float(chunk_width), th), Color(1.0, 0.25, 0.2, 0.7), false, 1.0)
