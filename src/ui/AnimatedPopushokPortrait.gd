class_name AnimatedPopushokPortrait
extends Control

## Pixel-crisp animated Popushok UI portrait: exact integer scaling (zero blur/rotation warp),
## gentle pixel-snapped breathing bob, natural blinking, talking hops, and pet reactions.

class PortraitWardrobeLayer extends Control:
	var equipped: Dictionary = {}
	var pixel_scale_val: float = 2.0
	var x_offset_px: float = 0.0
	var y_offset_px: float = 0.0
	var clock: float = 0.0
	var active: bool = false

	func _draw() -> void:
		if not active or equipped.is_empty():
			return
		WardrobeArt.draw_portrait_overlay(self, equipped, pixel_scale_val, x_offset_px, y_offset_px, clock)


var is_talking: bool = false
var pixel_scale: int = 2
var show_player_wardrobe: bool = true
var align_bottom: bool = false
var react_hop_px: float = 8.0
var allow_pet_click: bool = false:
	set(val):
		allow_pet_click = val
		mouse_filter = Control.MOUSE_FILTER_STOP if val else Control.MOUSE_FILTER_IGNORE
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if val else Control.CURSOR_ARROW

var _tex: TextureRect
var _wardrobe_layer: PortraitWardrobeLayer
var _tex_idle: Texture2D
var _tex_blink: Texture2D
var _tex_talk: Texture2D

var _species_id: String = "player_baby"
var _frame_size: Vector2 = Vector2.ZERO
var _clock: float = 0.0
var _talk_clock: float = 0.0
var _blink_cooldown: float = 2.6
var _blink_timer: float = 0.0
var _react_timer: float = 0.0
var _react_duration: float = 0.65


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tex = TextureRect.new()
	_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_tex)
	_wardrobe_layer = PortraitWardrobeLayer.new()
	_wardrobe_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wardrobe_layer.clip_contents = false
	_wardrobe_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_wardrobe_layer)
	_clock = randf() * 4.0
	_blink_cooldown = randf_range(1.6, 3.8)


func _ready() -> void:
	EventBus.wardrobe_changed.connect(refresh_wardrobe)
	resized.connect(_recenter_children)
	refresh_wardrobe()
	_recenter_children()


func _recenter_children() -> void:
	if _frame_size == Vector2.ZERO:
		return
	var base_p := _get_tex_base_pos()
	if _tex != null:
		_tex.position = base_p
	if _wardrobe_layer != null:
		_wardrobe_layer.position = base_p


func refresh_wardrobe() -> void:
	if _wardrobe_layer == null:
		return
	var is_player_sp := _species_id in ["player_baby", "player_gold", "trepuh_state"]
	_wardrobe_layer.active = show_player_wardrobe and is_player_sp
	if _wardrobe_layer.active:
		var eq_copy: Dictionary = FluffSystem.equipped_wardrobe.duplicate()
		if not eq_copy.has("paws"):
			eq_copy["paws"] = ""
		_wardrobe_layer.equipped = eq_copy
	else:
		_wardrobe_layer.equipped = {}
	_wardrobe_layer.pixel_scale_val = float(pixel_scale)
	_wardrobe_layer.x_offset_px = 3.0 if _species_id == "trepuh_state" else 0.0
	if _frame_size != Vector2.ZERO:
		_wardrobe_layer.size = _frame_size
	_wardrobe_layer.queue_redraw()


static func is_bust_species(sp_id: String) -> bool:
	return sp_id.begins_with("larn") or sp_id.begins_with("otsi") or sp_id.begins_with("swamp_master")


func _get_tex_base_pos() -> Vector2:
	if _frame_size == Vector2.ZERO:
		return Vector2.ZERO
	var box := Vector2(
		size.x if size.x >= _frame_size.x else _frame_size.x,
		size.y if size.y >= _frame_size.y else _frame_size.y
	)
	var bx := roundf((box.x - _frame_size.x) * 0.5)
	var by := (box.y - _frame_size.y) if align_bottom else roundf((box.y - _frame_size.y) * 0.5)
	return Vector2(bx, by)


func set_species(species_id: String, override_acc: String = "") -> void:
	_species_id = species_id
	var idle_path := PopuhovoTheme.get_portrait_path(species_id, override_acc)
	var base := idle_path.trim_suffix(".png")
	var blink_path := "%s_blink.png" % base
	var talk_path := "%s_talk.png" % base

	_tex_idle = load(idle_path) if ResourceLoader.exists(idle_path) else null
	_tex_blink = load(blink_path) if ResourceLoader.exists(blink_path) else _tex_idle
	_tex_talk = load(talk_path) if ResourceLoader.exists(talk_path) else _tex_idle

	var max_w := 0
	var max_h := 0
	for t: Texture2D in [_tex_idle, _tex_blink, _tex_talk]:
		if t != null:
			max_w = maxi(max_w, t.get_width())
			max_h = maxi(max_h, t.get_height())
	if max_w > 0 and max_h > 0:
		_frame_size = Vector2(max_w * pixel_scale, max_h * pixel_scale)
		custom_minimum_size = _frame_size
		var in_container: bool = is_inside_tree() and (get_parent() is Container)
		if size != _frame_size and ((not in_container) or size.x < _frame_size.x or size.y < _frame_size.y):
			size = _frame_size
		_tex.size = _frame_size
		_tex.position = _get_tex_base_pos()
		_tex.texture = _tex_idle
		if _wardrobe_layer != null:
			_wardrobe_layer.position = _tex.position
	refresh_wardrobe()


func trigger_react(duration: float = 0.65) -> void:
	_react_duration = maxf(0.2, duration)
	_react_timer = _react_duration


func _gui_input(event: InputEvent) -> void:
	if not allow_pet_click:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			trigger_react(0.70)
			AudioSystem.play_chirp("trepuh_state" if FluffSystem.is_trepuh_state() else _species_id)
			accept_event()


func _process(delta: float) -> void:
	if not is_visible_in_tree() or _tex == null:
		return

	_clock += delta

	# Natural random blink
	if _blink_timer > 0.0:
		_blink_timer -= delta
	else:
		_blink_cooldown -= delta
		if _blink_cooldown <= 0.0:
			_blink_timer = 0.16
			_blink_cooldown = randf_range(2.4, 4.8)

	var off_y := 0.0
	var active_tex := _tex_idle

	if _react_timer > 0.0:
		_react_timer = maxf(0.0, _react_timer - delta)
		var p := 1.0 - (_react_timer / _react_duration)
		off_y = 0.0 if is_bust_species(_species_id) else -roundf(sin(p * PI) * react_hop_px)
		active_tex = _tex_blink if _tex_blink != null else _tex_idle
	elif is_talking:
		_talk_clock += delta
		off_y = 0.0
		var talk_frame_on := fmod(_talk_clock * 4.5, 1.0) < 0.52
		active_tex = _tex_talk if (talk_frame_on and _tex_talk != null) else _tex_idle
	else:
		_talk_clock = 0.0
		off_y = 0.0
		if _blink_timer > 0.0 and _tex_blink != null:
			active_tex = _tex_blink

	var base_pos := _get_tex_base_pos()
	_tex.texture = active_tex if active_tex != null else _tex_idle
	if _frame_size != Vector2.ZERO:
		_tex.size = _frame_size
	_tex.position = Vector2(base_pos.x, base_pos.y + off_y)
	_tex.scale = Vector2.ONE
	_tex.rotation = 0.0
	if _wardrobe_layer != null and _wardrobe_layer.active:
		_wardrobe_layer.size = _frame_size if _frame_size != Vector2.ZERO else size
		_wardrobe_layer.position = base_pos
		_wardrobe_layer.y_offset_px = off_y
		_wardrobe_layer.clock = _clock
		_wardrobe_layer.queue_redraw()
