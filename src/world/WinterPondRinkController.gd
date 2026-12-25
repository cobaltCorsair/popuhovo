class_name WinterPondRinkController
extends Node2D

## Interactive 16-bit Winter Ice Rink on Popuhovo's frozen Magic Pond.
## Freezes the pond surfaces in Winter, unlocks pond collision for real skating,
## carves fading twin-blade ice swirls & sharp-turn frost spray, animates 3 ambient
## Y-sorted skating Popushki with NpcEmoteBubble reactions, and launches a 20-second
## Figure-Skating Star-Ring Challenge from the snow-dusted oak skate bench.

const TEX_POND_RINK := "res://assets/original/terrain/winter_frozen_pond_rink.png"
const TEX_SKATE_BENCH := "res://assets/original/ui/prop_skate_bench_winter.png"
const TEX_SKATER_SNEZHIK := "res://assets/original/sprites/species/aurora_snezhik_40x40.png"
const TEX_SKATER_STRAWBERRY := "res://assets/original/sprites/species/strawberry_popuh_40x40.png"
const TEX_SKATER_MINT := "res://assets/original/sprites/species/mint_popuh_40x40.png"

const DEFAULT_POND_CENTER := Vector2(1436.0, 558.0)
const DEFAULT_BENCH_POS := Vector2(1332.0, 622.0)
const DEFAULT_SOUTH_POND_CENTER := Vector2(1368.0, 706.0)

const MAIN_POND_RX := 100.0
const MAIN_POND_RY := 58.0
const MAIN_POND_ANGLE := -0.14

const SOUTH_POND_RX := 50.0
const SOUTH_POND_RY := 28.0
const SOUTH_POND_ANGLE := 0.22

const APRON_OFFSET := Vector2(-78.0, 56.0)
const APRON_RX := 36.0
const APRON_RY := 19.0
const APRON_ANGLE := -0.10

const CHALLENGE_DURATION_SEC := 20.0
const RING_COLLECT_RADIUS := 22.0
const RING_REWARD_BUTTONS := 3
const RING_REWARD_FLUFF := 10
const RING_PENTATONIC_FREQS: Array[float] = [523.25, 587.33, 659.25, 783.99, 1046.50]

const RING_LOCAL_OFFSETS: Array[Vector2] = [
	Vector2(-64.0, 18.0),
	Vector2(-34.0, -30.0),
	Vector2(44.0, -28.0),
	Vector2(68.0, 12.0),
	Vector2(6.0, 32.0),
]

const MAX_PLAYER_TRAIL_PTS := 150
const MAX_NPC_TRAIL_PTS := 64
const TRAIL_LIFETIME_SEC := 3.4
const NPC_TRAIL_LIFETIME_SEC := 2.4
const SPIN_COOLDOWN_SEC := 0.55

static var _tex_cache: Dictionary = {}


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
			var img: Image = Image.load_from_file(abs_path)
			if img != null and not img.is_empty():
				tex = ImageTexture.create_from_image(img)
	if tex != null:
		_tex_cache[path] = tex
	return tex


static func _point_in_rot_ellipse(pt: Vector2, center: Vector2, rx: float, ry: float, angle: float) -> bool:
	var d: Vector2 = pt - center
	var ca: float = cos(-angle)
	var sa: float = sin(-angle)
	var lx: float = d.x * ca - d.y * sa
	var ly: float = d.x * sa + d.y * ca
	var nx: float = lx / maxf(1.0, rx)
	var ny: float = ly / maxf(1.0, ry)
	return (nx * nx + ny * ny) <= 1.0


static func _make_ellipse_pts(center: Vector2, rx: float, ry: float, angle: float, steps: int = 32) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var ca: float = cos(angle)
	var sa: float = sin(angle)
	for i: int in range(steps):
		var t: float = (float(i) / float(steps)) * TAU
		var lx: float = cos(t) * rx
		var ly: float = sin(t) * ry
		pts.append(center + Vector2(lx * ca - ly * sa, lx * sa + ly * ca))
	return pts


# ==============================================================================
# SUB-LAYER 1: Frozen Magic Pond Sprite + South Frozen Pond + Frost Glints
# ==============================================================================
class IceRinkSurfaceLayer extends Node2D:
	var owner_ctrl: WinterPondRinkController
	var pond_sprite: Sprite2D

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = -14

	func setup_sprite(pond_center: Vector2, tex: Texture2D) -> void:
		if pond_sprite == null:
			pond_sprite = Sprite2D.new()
			pond_sprite.name = "FrozenMainPondSprite"
			pond_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			pond_sprite.centered = true
			add_child(pond_sprite)
		pond_sprite.texture = tex
		pond_sprite.position = pond_center

	func _draw() -> void:
		if owner_ctrl == null or not is_instance_valid(owner_ctrl) or not owner_ctrl._is_winter:
			return
		var t: float = owner_ctrl._clock
		var pc: Vector2 = owner_ctrl._pond_center
		var sc: Vector2 = owner_ctrl._south_pond_center
		var bp: Vector2 = owner_ctrl._bench_pos

		# 1. Subtle snow-packed skating apron linking the bench onto the southwest ice
		var apron_c: Vector2 = bp + Vector2(22.0, -8.0)
		var apron_snow: PackedVector2Array = owner_ctrl.make_ellipse_pts(apron_c, 28.0, 14.0, -0.18, 22)
		var apron_ice: PackedVector2Array = owner_ctrl.make_ellipse_pts(apron_c + Vector2(5.0, -3.0), 21.0, 10.0, -0.18, 20)
		draw_colored_polygon(apron_snow, Color(0.84, 0.94, 0.99, 0.48))
		draw_colored_polygon(apron_ice, Color(0.68, 0.90, 0.98, 0.56))

		# 2. Matching 16-bit frozen crystalline surface + snowbank rim over magic_pond_south
		var south_rim: PackedVector2Array = owner_ctrl.make_ellipse_pts(sc, 56.0, 34.0, SOUTH_POND_ANGLE, 30)
		var south_snow: PackedVector2Array = owner_ctrl.make_ellipse_pts(sc, 54.0, 32.0, SOUTH_POND_ANGLE, 30)
		var south_edge: PackedVector2Array = owner_ctrl.make_ellipse_pts(sc, 49.0, 27.0, SOUTH_POND_ANGLE, 28)
		var south_mid: PackedVector2Array = owner_ctrl.make_ellipse_pts(sc, 40.0, 21.0, SOUTH_POND_ANGLE, 24)
		var south_core: PackedVector2Array = owner_ctrl.make_ellipse_pts(sc + Vector2(-2.0, -2.0), 26.0, 13.0, SOUTH_POND_ANGLE, 20)
		draw_colored_polygon(south_rim, Color("#527590"))
		draw_colored_polygon(south_snow, Color("#dff2fc"))
		draw_colored_polygon(south_edge, Color("#5ba8cc"))
		draw_colored_polygon(south_mid, Color("#87d4eb"))
		draw_colored_polygon(south_core, Color("#cceeff"))
		# Diagonal crystal sheen streaks on south pond
		var shimmer: float = 0.72 + 0.28 * sin(t * 2.4 + 1.1)
		var sheen := Color(0.95, 0.99, 1.0, 0.52 * shimmer)
		draw_line(sc + Vector2(-24.0, 6.0), sc + Vector2(6.0, -11.0), sheen, 3.0)
		draw_line(sc + Vector2(-8.0, 13.0), sc + Vector2(22.0, -4.0), sheen, 2.0)
		# Tiny etched skate curl on south pond
		var curl := PackedVector2Array()
		for i: int in range(18):
			var ct: float = float(i) * 0.34
			var cr: float = 3.0 + float(i) * 0.65
			curl.append(sc + Vector2(cos(ct) * cr * 1.25, sin(ct) * cr * 0.65))
		draw_polyline(curl, Color(1.0, 1.0, 1.0, 0.58), 1.0)

		# 3. Twinkling animated 16-bit frost-crystal diamond glints across both ponds
		var glints: Array[Vector2] = [
			pc + Vector2(-58.0, -18.0),
			pc + Vector2(-22.0, -28.0),
			pc + Vector2(18.0, -20.0),
			pc + Vector2(64.0, -10.0),
			pc + Vector2(-46.0, 22.0),
			pc + Vector2(8.0, 18.0),
			pc + Vector2(54.0, 24.0),
			pc + Vector2(-82.0, 6.0),
			sc + Vector2(-16.0, -4.0),
			sc + Vector2(18.0, 6.0),
		]
		for i: int in range(glints.size()):
			var tw: float = 0.22 + 0.78 * pow(0.5 + 0.5 * sin(t * 3.1 + float(i) * 1.37), 2.0)
			if tw < 0.32:
				continue
			var gp: Vector2 = glints[i]
			var gx: float = floorf(gp.x)
			var gy: float = floorf(gp.y)
			var arm: float = 2.0 if tw > 0.72 else 1.0
			var c_core := Color(1.0, 1.0, 1.0, 0.92 * tw)
			var c_tip := Color(0.76, 0.96, 1.0, 0.65 * tw)
			draw_rect(Rect2(gx, gy - arm, 1.0, arm * 2.0 + 1.0), c_tip)
			draw_rect(Rect2(gx - arm, gy, arm * 2.0 + 1.0, 1.0), c_tip)
			draw_rect(Rect2(gx, gy, 1.0, 1.0), c_core)


# ==============================================================================
# SUB-LAYER 2: Live Carved Ice-Blade Swirls & Ground Star-Ring Hoops (z = -13)
# ==============================================================================
class IceTrailsAndRingsLayer extends Node2D:
	var owner_ctrl: WinterPondRinkController

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = -13

	func _draw() -> void:
		if owner_ctrl == null or not is_instance_valid(owner_ctrl) or not owner_ctrl._is_winter:
			return
		owner_ctrl._draw_ice_trails_and_ring_bases(self)


# ==============================================================================
# SUB-LAYER 3: Airborne Star Beacons, Turn Ice Spray & Frost Fireworks (z = 18)
# ==============================================================================
class IceSparkleOverlayLayer extends Node2D:
	var owner_ctrl: WinterPondRinkController

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = 18

	func _draw() -> void:
		if owner_ctrl == null or not is_instance_valid(owner_ctrl) or not owner_ctrl._is_winter:
			return
		owner_ctrl._draw_overlay_vfx(self)


# ==============================================================================
# Y-SORTED PROP: Snow-Dusted Oak Skate Bench Interactable
# ==============================================================================
class SkateBenchInteractable extends Node2D:
	var owner_ctrl: WinterPondRinkController
	var bench_tex: Texture2D
	var _sprite: Sprite2D
	var _area: Area2D
	var _clock: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _ready() -> void:
		_sprite = Sprite2D.new()
		_sprite.name = "SkateBenchSprite"
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_sprite.texture = bench_tex
		# Bottom oak legs rest cleanly at local (0, 0) for accurate Y-sorting
		_sprite.position = Vector2(0.0, -16.0)
		add_child(_sprite)

		_area = Area2D.new()
		_area.name = "SkateBenchInteractArea"
		_area.collision_layer = 4
		_area.collision_mask = 0
		_area.input_pickable = true
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 26.0
		col.shape = shape
		col.position = Vector2(0.0, -10.0)
		_area.add_child(col)
		_area.input_event.connect(_on_area_input_event)
		add_child(_area)

	func set_winter_enabled(enabled: bool) -> void:
		visible = enabled
		set_process(enabled)
		if _area != null:
			_area.collision_layer = 4 if enabled else 0
			_area.input_pickable = enabled
		if enabled:
			queue_redraw()

	func _on_area_input_event(_vp: Node, event: InputEvent, _shape_idx: int) -> void:
		if not visible or owner_ctrl == null or not is_instance_valid(owner_ctrl):
			return
		if owner_ctrl._is_ui_blocked():
			return
		if event is InputEventMouseButton:
			var mb: InputEventMouseButton = event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				get_viewport().set_input_as_handled()
				interact(owner_ctrl._get_player())

	func _process(delta: float) -> void:
		_clock += delta
		queue_redraw()

	func _draw() -> void:
		if not visible:
			return
		var pulse: float = 0.78 + 0.22 * sin(_clock * 3.8)
		# Soft warm brass lantern aura over the bench's right-post winter lantern
		var lantern_pt := Vector2(17.0, -20.5)
		draw_circle(lantern_pt, 10.5, Color(1.0, 0.86, 0.44, 0.16 * pulse))
		draw_circle(lantern_pt, 5.0, Color(1.0, 0.94, 0.66, 0.24 * pulse))
		# Subtle invite shimmer glint above the skates when no challenge is running
		if owner_ctrl != null and not owner_ctrl._challenge_active:
			var sp_y: float = floorf(-28.0 + sin(_clock * 2.8) * 1.6)
			var sp_a: float = 0.45 + 0.50 * (0.5 + 0.5 * sin(_clock * 4.2))
			var col := Color(0.84, 0.97, 1.0, sp_a)
			draw_rect(Rect2(-1.0, sp_y - 2.0, 1.0, 5.0), col)
			draw_rect(Rect2(-3.0, sp_y, 5.0, 1.0), col)

	func get_dynamic_light() -> Dictionary:
		if not visible:
			return {}
		var pulse: float = 0.88 + 0.12 * sin(_clock * 3.4)
		return {
			"pos": global_position + Vector2(17.0, -20.0),
			"radius": 62.0,
			"color": Color(1.0, 0.85, 0.46, 1.0),
			"strength": 0.78 * pulse,
		}

	func get_prompt() -> String:
		if owner_ctrl != null and owner_ctrl._challenge_active:
			return "[E] Забег уже идёт — собери все 5 звёздных колец на льду!"
		return "[E] Начать зимний забег по звёздным кольцам (20с)!"

	func interact(_p: Node) -> void:
		if not visible or owner_ctrl == null or not is_instance_valid(owner_ctrl):
			return
		owner_ctrl.start_star_ring_challenge()


# ==============================================================================
# Y-SORTED AMBIENT SKATING POPUSHOK (True 3D Oval Heading + Ice Reflection)
# ==============================================================================
class AmbientSkaterNode extends Node2D:
	var owner_ctrl: WinterPondRinkController
	var skater_tex: Texture2D
	var species_id: String = "snezhik"
	var orbit_mode: String = "figure8"  # "figure8" | "oval_ccw" | "oval_cw"
	var orbit_center: Vector2 = Vector2.ZERO
	var orbit_rx: float = 52.0
	var orbit_ry: float = 24.0
	var orbit_tilt: float = 0.0
	var orbit_speed: float = 0.52
	var orbit_phase: float = 0.0
	var skater_scale: float = 0.74
	var initial_spin_delay: float = 4.0
	var emote_pool: Array[String] = ["snowflake", "sparkle"]

	var _rig: Popushok3DAnimator.TurnRig
	var _hframes: int = 1
	var _frame_idx: int = 0
	var _emote: NpcEmoteBubble
	var _t: float = 0.0
	var _prev_pos: Vector2 = Vector2.ZERO
	var _has_prev: bool = false
	var _emote_timer: float = 4.0
	var _spin_cooldown: float = 7.0
	var _trail_acc: float = 0.0
	var trail_pts: Array[Dictionary] = []

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _ready() -> void:
		if skater_tex != null and skater_tex.get_width() >= skater_tex.get_height() * 4:
			_hframes = 4
		else:
			_hframes = 1
		_frame_idx = 0

		_rig = Popushok3DAnimator.TurnRig.new(species_id, 1.0)
		_rig.auto_face_velocity = false

		_emote = NpcEmoteBubble.new()
		_emote.name = "SkaterEmote"
		add_child(_emote)

		_t = orbit_phase
		position = _eval_orbit(_t)
		_prev_pos = position
		_has_prev = true
		var init_tan: Vector2 = _eval_orbit(_t + 0.03) - position
		if init_tan.length_squared() > 0.0001:
			_rig.set_yaw_direct(atan2(init_tan.x, init_tan.y))
		_emote_timer = randf_range(3.5, 8.5)
		_spin_cooldown = maxf(1.5, initial_spin_delay)
		queue_redraw()

	func _eval_orbit(ang: float) -> Vector2:
		var lx: float = 0.0
		var ly: float = 0.0
		if orbit_mode == "figure8":
			lx = sin(ang) * orbit_rx
			ly = sin(ang * 2.0) * orbit_ry
		elif orbit_mode == "oval_ccw":
			lx = cos(ang) * orbit_rx
			ly = sin(ang) * orbit_ry
		else:
			lx = cos(-ang) * orbit_rx
			ly = sin(-ang) * orbit_ry
		var ca: float = cos(orbit_tilt)
		var sa: float = sin(orbit_tilt)
		return orbit_center + Vector2(lx * ca - ly * sa, lx * sa + ly * ca)

	func pop_celebrate_emote(emote_id: String) -> void:
		if _emote != null and is_instance_valid(_emote):
			_emote.show_emote(emote_id, 2.8)
		if _rig != null:
			var spin_dir: float = 1.0 if randf() >= 0.5 else -1.0
			_rig.trigger_spin(1.0, spin_dir, 10.5)
		if owner_ctrl != null and is_instance_valid(owner_ctrl):
			owner_ctrl.spawn_skater_pirouette_vfx(position)

	func update_skater(delta: float) -> void:
		if not visible:
			return
		_t += delta * orbit_speed
		var next_pos: Vector2 = _eval_orbit(_t)
		var vel: Vector2 = (next_pos - _prev_pos) / maxf(0.001, delta) if _has_prev else Vector2.ZERO
		position = next_pos

		# Record delicate fading white ice-blade trail behind this skater
		if _has_prev:
			var step_dist: float = next_pos.distance_to(_prev_pos)
			_trail_acc += step_dist
			if _trail_acc >= 3.2:
				_trail_acc = 0.0
				var dir: Vector2 = vel.normalized() if vel.length_squared() > 1.0 else Vector2.RIGHT
				trail_pts.append({
					"pos": next_pos + Vector2(0.0, 1.0),
					"perp": Vector2(-dir.y, dir.x),
					"age": 0.0,
					"max_age": NPC_TRAIL_LIFETIME_SEC,
					"connected": step_dist < 18.0,
				})
				if trail_pts.size() > MAX_NPC_TRAIL_PTS:
					trail_pts.pop_front()

		# Age NPC skate trail
		var write_i: int = 0
		for i: int in range(trail_pts.size()):
			var pt: Dictionary = trail_pts[i]
			var age: float = float(pt.get("age", 0.0)) + delta
			if age < float(pt.get("max_age", NPC_TRAIL_LIFETIME_SEC)):
				pt["age"] = age
				trail_pts[write_i] = pt
				write_i += 1
		if write_i < trail_pts.size():
			trail_pts.resize(write_i)

		_prev_pos = next_pos
		_has_prev = true

		# Staggered joyful 360-degree figure-skating pirouettes (~6-9s) + sparkly ice puff
		_spin_cooldown -= delta
		if _spin_cooldown <= 0.0 and _rig != null and not _rig.is_spinning():
			var spin_dir: float = 1.0 if vel.x >= 0.0 else -1.0
			_rig.trigger_spin(1.0, spin_dir, 10.5)
			_spin_cooldown = randf_range(6.0, 9.0)
			if owner_ctrl != null and is_instance_valid(owner_ctrl):
				owner_ctrl.spawn_skater_pirouette_vfx(position)

		# True 360-degree oval/figure-8 heading yaw: Front (down) -> Side (left/right) -> Back (up)
		if _rig != null:
			if not _rig.is_spinning() and vel.length_squared() > 2.25:
				_rig.target_yaw = atan2(vel.x, vel.y)
				if absf(vel.x) > 2.0:
					_rig.facing_sign = 1.0 if vel.x >= 0.0 else -1.0
			_rig.step(delta, next_pos, "skate", vel.length())

		if _hframes >= 4:
			if _rig != null and _rig.is_spinning():
				_frame_idx = 3
			else:
				var cycle: float = fmod(_t * 1.4, 3.0)
				if cycle < 1.1:
					_frame_idx = 0
				elif cycle < 2.1:
					_frame_idx = 1
				else:
					_frame_idx = 2

		# Periodic cozy NpcEmoteBubble pop-ins (snowflake, music, sparkle)
		_emote_timer -= delta
		if _emote_timer <= 0.0:
			_emote_timer = randf_range(6.8, 12.2)
			if _emote != null and is_instance_valid(_emote) and not emote_pool.is_empty():
				var eid: String = emote_pool[randi() % emote_pool.size()]
				_emote.show_emote(eid, 2.5)
		if _emote != null and is_instance_valid(_emote):
			_emote.update_bubble(delta, Vector2(0.0, -25.0), Vector2.ONE, null)
		queue_redraw()

	func _draw() -> void:
		if not visible or _rig == null:
			return
		var draw_px: float = roundf(33.0 * skater_scale)
		var draw_size := Vector2(draw_px, draw_px)

		# 1. Subtle frosted mirror-ice reflection underneath the skating Popushok
		var refl_center := Vector2(0.0, draw_px * 0.34)
		var refl_opts: Dictionary = {
			"draw_wings": true,
			"draw_paws": true,
			"draw_shadow": false,
			"flip_y": true,
			"modulate": Color(0.76, 0.90, 1.0, 0.24),
			"hframes": _hframes,
			"frame_idx": _frame_idx,
			"slices": 8,
		}
		Popushok3DAnimator.draw_popushok_3d(self, skater_tex, refl_center, draw_size, _rig, "skate", refl_opts)

		# 2. True 3D articulated skating Popushok with gleaming skate blades & balancing wings
		var body_center := Vector2(0.0, -draw_px * 0.44)
		var skate_opts: Dictionary = {
			"draw_wings": true,
			"draw_paws": true,
			"draw_shadow": true,
			"shadow_y_offset": draw_px * 0.46,
			"shadow_color": Color(0.20, 0.48, 0.72, 0.30),
			"altitude_px": 0.0,
			"modulate": Color.WHITE,
			"flip_y": false,
			"hframes": _hframes,
			"frame_idx": _frame_idx,
			"slices": 10,
		}
		Popushok3DAnimator.draw_popushok_3d(self, skater_tex, body_center, draw_size, _rig, "skate", skate_opts)


# ==============================================================================
# CONTROLLER STATE
# ==============================================================================
var _village: Node2D
var _ysort: Node2D
var _pond_bodies: Array[StaticBody2D] = []
var _bench_pos: Vector2 = DEFAULT_BENCH_POS
var _pond_center: Vector2 = DEFAULT_POND_CENTER
var _south_pond_center: Vector2 = DEFAULT_SOUTH_POND_CENTER

var _setup_done: bool = false
var _nodes_built: bool = false
var _is_winter: bool = false
var _clock: float = 0.0

var _surface_layer: IceRinkSurfaceLayer
var _trails_layer: IceTrailsAndRingsLayer
var _vfx_layer: IceSparkleOverlayLayer
var _bench_node: SkateBenchInteractable
var _skaters: Array[AmbientSkaterNode] = []

# Player live skating & carved-trail state
var _was_player_on_ice: bool = false
var _last_trail_pos: Vector2 = Vector2.ZERO
var _has_last_trail_pos: bool = false
var _prev_move_dir: Vector2 = Vector2.ZERO
var _player_trail: Array[Dictionary] = []
var _sparkle_particles: Array[Dictionary] = []
var _ripple_rings: Array[Dictionary] = []
var _spin_cooldown: float = 0.0
var _fallback_spinning: bool = false
var _ui_modal_blocked: bool = false
var _dialogue_blocked: bool = false

# 20-Second Figure-Skating Star-Ring Challenge state
var _challenge_active: bool = false
var _challenge_time_left: float = CHALLENGE_DURATION_SEC
var _challenge_collected: int = 0
var _challenge_rings: Array[Dictionary] = []
var _hud_banner_hold: float = 0.0
var _hud_layer: CanvasLayer
var _hud_panel: PanelContainer
var _hud_label: Label
var _hud_pips: Array[Panel] = []
var _hud_timer_fill: ColorRect
var _hud_timer_w: float = 320.0


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func setup(
	village: Node2D,
	ysort: Node2D,
	pond_bodies: Array[StaticBody2D],
	bench_pos: Vector2,
	pond_center: Vector2
) -> void:
	_village = village
	_ysort = ysort
	_pond_bodies.clear()
	for pb: StaticBody2D in pond_bodies:
		if pb != null and is_instance_valid(pb):
			_pond_bodies.append(pb)
			if pb.name == "Pond_magic_pond_south":
				_south_pond_center = pb.position
	_bench_pos = bench_pos if bench_pos != Vector2.ZERO else DEFAULT_BENCH_POS
	_pond_center = pond_center if pond_center != Vector2.ZERO else DEFAULT_POND_CENTER
	_setup_done = true
	if is_inside_tree():
		_ensure_built()
		_sync_season()


func _ready() -> void:
	if not EventBus.season_changed.is_connected(_on_season_changed):
		EventBus.season_changed.connect(_on_season_changed)
	if not EventBus.game_loaded.is_connected(_on_state_sync):
		EventBus.game_loaded.connect(_on_state_sync)
	if not EventBus.new_game_started.is_connected(_on_state_sync):
		EventBus.new_game_started.connect(_on_state_sync)
	if not EventBus.popushok_puffed.is_connected(_on_player_puffed):
		EventBus.popushok_puffed.connect(_on_player_puffed)
	if not EventBus.ui_modal_changed.is_connected(_on_ui_modal_changed):
		EventBus.ui_modal_changed.connect(_on_ui_modal_changed)
	if not EventBus.dialogue_requested.is_connected(_on_dialogue_requested):
		EventBus.dialogue_requested.connect(_on_dialogue_requested)
	if not EventBus.dialogue_closed.is_connected(_on_dialogue_closed):
		EventBus.dialogue_closed.connect(_on_dialogue_closed)

	if _setup_done:
		_ensure_built()
		_sync_season()


func _exit_tree() -> void:
	if EventBus != null:
		if EventBus.season_changed.is_connected(_on_season_changed):
			EventBus.season_changed.disconnect(_on_season_changed)
		if EventBus.game_loaded.is_connected(_on_state_sync):
			EventBus.game_loaded.disconnect(_on_state_sync)
		if EventBus.new_game_started.is_connected(_on_state_sync):
			EventBus.new_game_started.disconnect(_on_state_sync)
		if EventBus.popushok_puffed.is_connected(_on_player_puffed):
			EventBus.popushok_puffed.disconnect(_on_player_puffed)
		if EventBus.ui_modal_changed.is_connected(_on_ui_modal_changed):
			EventBus.ui_modal_changed.disconnect(_on_ui_modal_changed)
		if EventBus.dialogue_requested.is_connected(_on_dialogue_requested):
			EventBus.dialogue_requested.disconnect(_on_dialogue_requested)
		if EventBus.dialogue_closed.is_connected(_on_dialogue_closed):
			EventBus.dialogue_closed.disconnect(_on_dialogue_closed)

	# Clean up Y-sorted children mounted into village's ysort container
	if _bench_node != null and is_instance_valid(_bench_node):
		_bench_node.queue_free()
	_bench_node = null
	for sk: AmbientSkaterNode in _skaters:
		if sk != null and is_instance_valid(sk):
			sk.queue_free()
	_skaters.clear()


func make_ellipse_pts(center: Vector2, rx: float, ry: float, angle: float, steps: int = 32) -> PackedVector2Array:
	return _make_ellipse_pts(center, rx, ry, angle, steps)


func _ensure_built() -> void:
	if _nodes_built:
		if _surface_layer != null:
			_surface_layer.setup_sprite(_pond_center, _load_tex_safe(TEX_POND_RINK))
		if _bench_node != null:
			_bench_node.position = _bench_pos
		return
	_nodes_built = true

	_surface_layer = IceRinkSurfaceLayer.new()
	_surface_layer.name = "IceRinkSurfaceLayer"
	_surface_layer.owner_ctrl = self
	_surface_layer.setup_sprite(_pond_center, _load_tex_safe(TEX_POND_RINK))
	add_child(_surface_layer)

	_trails_layer = IceTrailsAndRingsLayer.new()
	_trails_layer.name = "IceTrailsAndRingsLayer"
	_trails_layer.owner_ctrl = self
	add_child(_trails_layer)

	_vfx_layer = IceSparkleOverlayLayer.new()
	_vfx_layer.name = "IceSparkleOverlayLayer"
	_vfx_layer.owner_ctrl = self
	add_child(_vfx_layer)

	var ysort_parent: Node2D = _ysort if (_ysort != null and is_instance_valid(_ysort)) else self

	_bench_node = SkateBenchInteractable.new()
	_bench_node.name = "WinterSkateBench"
	_bench_node.owner_ctrl = self
	_bench_node.bench_tex = _load_tex_safe(TEX_SKATE_BENCH)
	_bench_node.position = _bench_pos
	ysort_parent.add_child(_bench_node)

	_spawn_ambient_skaters(ysort_parent)
	_build_challenge_hud()


func _spawn_ambient_skaters(ysort_parent: Node2D) -> void:
	for old_sk: AmbientSkaterNode in _skaters:
		if old_sk != null and is_instance_valid(old_sk):
			old_sk.queue_free()
	_skaters.clear()

	var specs: Array[Dictionary] = [
		{
			"name": "WinterSkater_Snezhik",
			"species": "snezhik",
			"tex": TEX_SKATER_SNEZHIK,
			"mode": "figure8",
			"center": _pond_center + Vector2(18.0, -2.0),
			"rx": 52.0,
			"ry": 22.0,
			"tilt": -0.10,
			"speed": 0.56,
			"phase": 0.4,
			"scale": 0.76,
			"spin_delay": 2.4,
			"emotes": ["snowflake", "sparkle"],
		},
		{
			"name": "WinterSkater_Strawberry",
			"species": "strawberry_popuh",
			"tex": TEX_SKATER_STRAWBERRY,
			"mode": "oval_ccw",
			"center": _pond_center + Vector2(-4.0, 2.0),
			"rx": 64.0,
			"ry": 31.0,
			"tilt": MAIN_POND_ANGLE,
			"speed": 0.48,
			"phase": 2.3,
			"scale": 0.74,
			"spin_delay": 5.2,
			"emotes": ["music", "heart"],
		},
		{
			"name": "WinterSkater_Mint",
			"species": "mint_popuh",
			"tex": TEX_SKATER_MINT,
			"mode": "oval_cw",
			"center": _pond_center + Vector2(-28.0, 6.0),
			"rx": 33.0,
			"ry": 17.0,
			"tilt": -0.08,
			"speed": 0.64,
			"phase": 4.2,
			"scale": 0.72,
			"spin_delay": 8.0,
			"emotes": ["sparkle", "snowflake"],
		},
	]

	for spec: Dictionary in specs:
		var sk := AmbientSkaterNode.new()
		sk.name = str(spec.get("name", "WinterSkater"))
		sk.species_id = str(spec.get("species", "snezhik"))
		sk.owner_ctrl = self
		sk.skater_tex = _load_tex_safe(str(spec.get("tex", TEX_SKATER_SNEZHIK)))
		sk.orbit_mode = str(spec.get("mode", "figure8"))
		sk.orbit_center = spec.get("center", _pond_center) as Vector2
		sk.orbit_rx = float(spec.get("rx", 48.0))
		sk.orbit_ry = float(spec.get("ry", 22.0))
		sk.orbit_tilt = float(spec.get("tilt", 0.0))
		sk.orbit_speed = float(spec.get("speed", 0.52))
		sk.orbit_phase = float(spec.get("phase", 0.0))
		sk.skater_scale = float(spec.get("scale", 0.74))
		sk.initial_spin_delay = float(spec.get("spin_delay", 5.0))
		var raw_emotes: Variant = spec.get("emotes", ["snowflake", "sparkle"])
		var typed_emotes: Array[String] = []
		if raw_emotes is Array:
			for em: Variant in raw_emotes as Array:
				typed_emotes.append(str(em))
		sk.emote_pool = typed_emotes
		ysort_parent.add_child(sk)
		_skaters.append(sk)


# ==============================================================================
# SEASON SYNC & POND COLLISION FREEZING
# ==============================================================================
func _on_season_changed(_season_id: String) -> void:
	_sync_season()


func _on_state_sync() -> void:
	_sync_season()


func _on_ui_modal_changed(is_blocking: bool) -> void:
	_ui_modal_blocked = is_blocking


func _on_dialogue_requested(_id: String, _npc: Node) -> void:
	_dialogue_blocked = true


func _on_dialogue_closed() -> void:
	_dialogue_blocked = false


func _is_ui_blocked() -> bool:
	if _ui_modal_blocked or _dialogue_blocked:
		return true
	if _village != null and is_instance_valid(_village) and "_ui_locked" in _village:
		return bool(_village.get("_ui_locked"))
	return false


func _get_player() -> Node2D:
	if _village != null and is_instance_valid(_village) and "player" in _village:
		var p_raw: Variant = _village.get("player")
		if p_raw is Node2D and is_instance_valid(p_raw):
			return p_raw as Node2D
	if is_inside_tree():
		var p_grp: Node = get_tree().get_first_node_in_group("player")
		if p_grp is Node2D and is_instance_valid(p_grp):
			return p_grp as Node2D
	return null


func is_point_on_ice(world_pos: Vector2) -> bool:
	return _is_point_on_ice(world_pos)


func _is_point_on_ice(world_pos: Vector2) -> bool:
	if _point_in_rot_ellipse(world_pos, _pond_center, MAIN_POND_RX, MAIN_POND_RY, MAIN_POND_ANGLE):
		return true
	if _point_in_rot_ellipse(world_pos, _pond_center + APRON_OFFSET, APRON_RX, APRON_RY, APRON_ANGLE):
		return true
	if _point_in_rot_ellipse(world_pos, _south_pond_center, SOUTH_POND_RX, SOUTH_POND_RY, SOUTH_POND_ANGLE):
		return true
	return false


func _is_point_in_water_body(world_pos: Vector2) -> bool:
	if _point_in_rot_ellipse(world_pos, _pond_center, MAIN_POND_RX + 6.0, MAIN_POND_RY + 6.0, MAIN_POND_ANGLE):
		return true
	if _point_in_rot_ellipse(world_pos, _south_pond_center, SOUTH_POND_RX + 6.0, SOUTH_POND_RY + 6.0, SOUTH_POND_ANGLE):
		return true
	return false


func _sync_season() -> void:
	var was_winter: bool = _is_winter
	_is_winter = (TimeSystem.season_id == "winter")

	# Toggle pond StaticBody2D collision: open skateable ice in Winter, solid shoreline otherwise
	var target_layer: int = 0 if _is_winter else 1
	for pb: StaticBody2D in _pond_bodies:
		if pb != null and is_instance_valid(pb):
			pb.collision_layer = target_layer

	if _surface_layer != null and is_instance_valid(_surface_layer):
		_surface_layer.visible = _is_winter
	if _trails_layer != null and is_instance_valid(_trails_layer):
		_trails_layer.visible = _is_winter
	if _vfx_layer != null and is_instance_valid(_vfx_layer):
		_vfx_layer.visible = _is_winter
	if _bench_node != null and is_instance_valid(_bench_node):
		_bench_node.set_winter_enabled(_is_winter)
	for sk: AmbientSkaterNode in _skaters:
		if sk != null and is_instance_valid(sk):
			sk.visible = _is_winter
			if not _is_winter:
				sk.trail_pts.clear()

	if not _is_winter:
		_cancel_challenge_silently()
		_player_trail.clear()
		_sparkle_particles.clear()
		_ripple_rings.clear()
		_has_last_trail_pos = false
		_was_player_on_ice = false
		var p: Node2D = _get_player()
		if p != null:
			if "ice_skating_mode" in p:
				p.set("ice_skating_mode", false)
			if was_winter and _is_point_in_water_body(p.global_position):
				var is_fly: bool = ("is_flying" in p and bool(p.get("is_flying")))
				if not is_fly:
					p.global_position = _bench_pos + Vector2(-24.0, 16.0)
					if "velocity" in p:
						p.set("velocity", Vector2.ZERO)
					AudioSystem.play_wash_splash()
					EventBus.toast_message.emit("Лёд на Волшебном пруду растаял — малыш ловко перебрался на уютный бережок!")
	else:
		if _surface_layer != null:
			_surface_layer.queue_redraw()
		if _trails_layer != null:
			_trails_layer.queue_redraw()
		if _vfx_layer != null:
			_vfx_layer.queue_redraw()

	set_process(_is_winter)


# ==============================================================================
# REAL-TIME SKATING, CARVED SWIRLS, PIROUETTES & CHALLENGE TICK
# ==============================================================================
func _process(delta: float) -> void:
	if not _is_winter:
		return
	_clock += delta
	if _spin_cooldown > 0.0:
		_spin_cooldown = maxf(0.0, _spin_cooldown - delta)

	_update_player_skating(delta)
	for sk: AmbientSkaterNode in _skaters:
		if sk != null and is_instance_valid(sk) and sk.visible:
			sk.update_skater(delta)
	_update_particles_and_ripples(delta)
	_update_star_ring_challenge(delta)

	if _surface_layer != null:
		_surface_layer.queue_redraw()
	if _trails_layer != null:
		_trails_layer.queue_redraw()
	if _vfx_layer != null:
		_vfx_layer.queue_redraw()


func _update_player_skating(delta: float) -> void:
	# Age existing player ice-blade trail points
	var keep_i: int = 0
	for i: int in range(_player_trail.size()):
		var pt: Dictionary = _player_trail[i]
		var age: float = float(pt.get("age", 0.0)) + delta
		if age < float(pt.get("max_age", TRAIL_LIFETIME_SEC)):
			pt["age"] = age
			_player_trail[keep_i] = pt
			keep_i += 1
	if keep_i < _player_trail.size():
		_player_trail.resize(keep_i)

	var p: Node2D = _get_player()
	if p == null:
		_was_player_on_ice = false
		_has_last_trail_pos = false
		return

	var is_flying: bool = ("is_flying" in p and bool(p.get("is_flying")))
	var is_in_bed: bool = ("is_in_bed" in p and bool(p.get("is_in_bed")))
	var is_napping: bool = ("is_napping" in p and bool(p.get("is_napping")))
	var on_ice: bool = (not is_flying and not is_in_bed and not is_napping and _is_point_on_ice(p.global_position))

	if "ice_skating_mode" in p:
		if bool(p.get("ice_skating_mode")) != on_ice:
			p.set("ice_skating_mode", on_ice)

	if on_ice and not _was_player_on_ice:
		# Soft crystalline welcome glink when stepping onto the frozen pond!
		AudioSystem.play_flute_note(1318.51, 0.14, 0.10)
		_spawn_frost_burst(p.global_position + Vector2(0.0, -2.0), 6, Color(0.84, 0.97, 1.0, 1.0))
		_has_last_trail_pos = false

	if on_ice:
		var ppos: Vector2 = p.global_position
		if not _has_last_trail_pos:
			_last_trail_pos = ppos
			_has_last_trail_pos = true
			_prev_move_dir = Vector2.ZERO
		else:
			var step_vec: Vector2 = ppos - _last_trail_pos
			var step_len: float = step_vec.length()
			if step_len >= 2.3:
				var dir: Vector2 = step_vec / step_len
				var perp: Vector2 = Vector2(-dir.y, dir.x)
				var turn_sharpness: float = 0.0
				if _prev_move_dir.length_squared() > 0.25:
					turn_sharpness = absf(_prev_move_dir.angle_to(dir))
				_player_trail.append({
					"pos": ppos + Vector2(0.0, 1.0),
					"perp": perp,
					"age": 0.0,
					"max_age": TRAIL_LIFETIME_SEC,
					"connected": step_len < 22.0,
					"carve": turn_sharpness,
				})
				if _player_trail.size() > MAX_PLAYER_TRAIL_PTS:
					_player_trail.pop_front()

				# Crisp pixel ice-spray sparkles on sharp skate turns!
				if turn_sharpness > 0.36 and step_len < 22.0:
					_spawn_ice_spray(ppos + Vector2(0.0, 1.0), _prev_move_dir, perp, 5)
				elif randf() < 0.22:
					# Tiny shimmering blade wake speck
					_sparkle_particles.append({
						"pos": ppos + perp * randf_range(-2.5, 2.5),
						"vel": -dir * randf_range(4.0, 12.0) + Vector2(randf_range(-5.0, 5.0), randf_range(-9.0, -3.0)),
						"age": 0.0,
						"life": randf_range(0.28, 0.48),
						"size": 1.0,
						"star": false,
						"col": Color(0.92, 0.99, 1.0, 1.0),
					})
				_last_trail_pos = ppos
				_prev_move_dir = dir
	else:
		_has_last_trail_pos = false
		_prev_move_dir = Vector2.ZERO

	_was_player_on_ice = on_ice


func _on_player_puffed(origin: Vector2, _species_id: String) -> void:
	if not _is_winter or _spin_cooldown > 0.0 or _is_ui_blocked():
		return
	var p: Node2D = _get_player()
	if p == null or not _was_player_on_ice:
		return
	if p.global_position.distance_to(origin) > 16.0:
		return
	_spin_cooldown = SPIN_COOLDOWN_SEC
	_perform_skate_pirouette(p)


func _perform_skate_pirouette(p: Node2D) -> void:
	if p.has_method("trigger_skate_spin"):
		p.call("trigger_skate_spin")
	else:
		_run_fallback_visual_spin(p)

	AudioSystem.play_flute_melody([1046.50, 1318.51, 1567.98, 2093.0], 0.052)
	_spawn_frost_burst(p.global_position + Vector2(0.0, -5.0), 14, Color(0.82, 0.97, 1.0, 1.0))
	_ripple_rings.append({
		"pos": p.global_position + Vector2(0.0, 1.0),
		"age": 0.0,
		"life": 0.65,
		"r0": 4.0,
		"r1": 22.0,
		"col": Color(0.92, 0.99, 1.0, 0.92),
	})
	# Carve a miniature spiral flourish right onto the mirror ice!
	for i: int in range(10):
		var a: float = (float(i) / 9.0) * TAU
		var r: float = 3.5 + float(i) * 0.55
		var cpos: Vector2 = p.global_position + Vector2(cos(a) * r * 1.3, sin(a) * r * 0.68)
		_player_trail.append({
			"pos": cpos,
			"perp": Vector2(cos(a), sin(a)),
			"age": 0.0,
			"max_age": TRAIL_LIFETIME_SEC,
			"connected": i > 0,
			"carve": 0.6,
		})
		if _player_trail.size() > MAX_PLAYER_TRAIL_PTS:
			_player_trail.pop_front()


func _run_fallback_visual_spin(p: Node2D) -> void:
	if _fallback_spinning or not ("visual" in p):
		return
	var vis_raw: Variant = p.get("visual")
	if not (vis_raw is Node2D) or not is_instance_valid(vis_raw):
		return
	var vis: Node2D = vis_raw as Node2D
	_fallback_spinning = true
	var tw: Tween = create_tween()
	tw.set_parallel(true)
	tw.tween_property(vis, "rotation", TAU, 0.52).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(vis, "position:y", -8.0, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(vis, "position:y", 0.0, 0.27).set_delay(0.25).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tw.finished.connect(func() -> void:
		if is_instance_valid(vis):
			vis.rotation = 0.0
			vis.position.y = 0.0
		_fallback_spinning = false
	)


func spawn_skater_pirouette_vfx(world_pos: Vector2) -> void:
	if not _is_winter:
		return
	_spawn_frost_burst(world_pos + Vector2(0.0, -3.0), 8, Color(0.84, 0.97, 1.0, 1.0))
	_ripple_rings.append({
		"pos": world_pos + Vector2(0.0, 1.0),
		"age": 0.0,
		"life": 0.52,
		"r0": 3.0,
		"r1": 15.0,
		"col": Color(0.90, 0.98, 1.0, 0.76),
	})


func _spawn_ice_spray(origin: Vector2, move_dir: Vector2, perp: Vector2, count: int) -> void:
	for i: int in range(count):
		var side: float = 1.0 if (i % 2 == 0) else -1.0
		var spray_vel: Vector2 = (
			move_dir * randf_range(10.0, 24.0)
			+ perp * side * randf_range(8.0, 22.0)
			+ Vector2(0.0, randf_range(-16.0, -5.0))
		)
		_sparkle_particles.append({
			"pos": origin + Vector2(randf_range(-2.0, 2.0), randf_range(-2.0, 1.0)),
			"vel": spray_vel,
			"age": 0.0,
			"life": randf_range(0.32, 0.56),
			"size": 2.0 if i < 2 else 1.0,
			"star": (i == 0),
			"col": Color(0.95, 1.0, 1.0, 1.0) if (i % 2 == 0) else Color(0.68, 0.94, 1.0, 1.0),
		})


func _spawn_frost_burst(origin: Vector2, count: int, primary_col: Color) -> void:
	var alt_col := Color(1.0, 1.0, 1.0, 1.0)
	for i: int in range(count):
		var ang: float = (float(i) / float(maxi(1, count))) * TAU + randf_range(-0.18, 0.18)
		var spd: float = randf_range(16.0, 42.0)
		_sparkle_particles.append({
			"pos": origin,
			"vel": Vector2(cos(ang) * spd, sin(ang) * spd * 0.72 - randf_range(4.0, 14.0)),
			"age": 0.0,
			"life": randf_range(0.45, 0.85),
			"size": 2.0 if (i % 2 == 0) else 1.0,
			"star": (i % 3 == 0),
			"col": primary_col if (i % 2 == 0) else alt_col,
		})


func _update_particles_and_ripples(delta: float) -> void:
	var pw: int = 0
	for i: int in range(_sparkle_particles.size()):
		var sp: Dictionary = _sparkle_particles[i]
		var age: float = float(sp.get("age", 0.0)) + delta
		var life: float = float(sp.get("life", 0.5))
		if age < life:
			var vel: Vector2 = sp.get("vel", Vector2.ZERO) as Vector2
			var pos: Vector2 = sp.get("pos", Vector2.ZERO) as Vector2
			vel.y += 28.0 * delta
			vel *= (1.0 - minf(0.9, delta * 2.2))
			pos += vel * delta
			sp["age"] = age
			sp["pos"] = pos
			sp["vel"] = vel
			_sparkle_particles[pw] = sp
			pw += 1
	if pw < _sparkle_particles.size():
		_sparkle_particles.resize(pw)

	var rw: int = 0
	for i: int in range(_ripple_rings.size()):
		var rp: Dictionary = _ripple_rings[i]
		var age: float = float(rp.get("age", 0.0)) + delta
		if age < float(rp.get("life", 0.6)):
			rp["age"] = age
			_ripple_rings[rw] = rp
			rw += 1
	if rw < _ripple_rings.size():
		_ripple_rings.resize(rw)


# ==============================================================================
# 20-SECOND FIGURE-SKATING STAR-RING CHALLENGE
# ==============================================================================
func is_challenge_active() -> bool:
	return _challenge_active


func start_star_ring_challenge() -> void:
	if not _is_winter:
		return
	if _challenge_active:
		EventBus.toast_message.emit(
			"Зимний забег уже идёт! Собрано %d из 5 колец (осталось %.1fс)!" % [_challenge_collected, _challenge_time_left]
		)
		return

	var p: Node2D = _get_player()
	if p != null and "is_flying" in p and bool(p.get("is_flying")) and p.has_method("set_flying"):
		p.call("set_flying", false, false)

	_challenge_active = true
	_challenge_time_left = CHALLENGE_DURATION_SEC
	_challenge_collected = 0
	_hud_banner_hold = 0.0
	_challenge_rings.clear()

	for i: int in range(RING_LOCAL_OFFSETS.size()):
		var rpos: Vector2 = _pond_center + RING_LOCAL_OFFSETS[i]
		_challenge_rings.append({
			"idx": i,
			"pos": rpos,
			"collected": false,
			"phase": float(i) * 0.95,
		})
		_ripple_rings.append({
			"pos": rpos,
			"age": 0.0,
			"life": 0.55,
			"r0": 6.0,
			"r1": 24.0,
			"col": Color(1.0, 0.90, 0.42, 0.85),
		})

	AudioSystem.play_flute_melody([523.25, 659.25, 783.99, 1046.50], 0.065)
	_spawn_frost_burst(_bench_pos + Vector2(0.0, -14.0), 10, Color(1.0, 0.90, 0.44, 1.0))
	EventBus.toast_message.emit("Зимний забег начался! Прокатись по льду через все 5 звёздных колец за 20 секунд!")
	_refresh_challenge_hud()


func _cancel_challenge_silently() -> void:
	_challenge_active = false
	_challenge_rings.clear()
	_hud_banner_hold = 0.0
	if _hud_panel != null and is_instance_valid(_hud_panel):
		_hud_panel.visible = false


func _update_star_ring_challenge(delta: float) -> void:
	if not _challenge_active:
		if _hud_banner_hold > 0.0:
			_hud_banner_hold = maxf(0.0, _hud_banner_hold - delta)
			if _hud_banner_hold <= 0.0 and _hud_panel != null and is_instance_valid(_hud_panel):
				_hud_panel.visible = false
		return

	if not _is_ui_blocked():
		_challenge_time_left = maxf(0.0, _challenge_time_left - delta)

	var p: Node2D = _get_player()
	if p != null:
		var is_flying: bool = ("is_flying" in p and bool(p.get("is_flying")))
		if not is_flying:
			var ppos: Vector2 = p.global_position
			for i: int in range(_challenge_rings.size()):
				var ring: Dictionary = _challenge_rings[i]
				if bool(ring.get("collected", false)):
					continue
				var rpos: Vector2 = ring.get("pos", _pond_center) as Vector2
				if ppos.distance_to(rpos) <= RING_COLLECT_RADIUS:
					ring["collected"] = true
					_challenge_rings[i] = ring
					_on_ring_collected(rpos)
					if not _challenge_active:
						return

	if _challenge_active and _challenge_time_left <= 0.0:
		_finish_challenge_timeout()
	else:
		_refresh_challenge_hud()


func _on_ring_collected(ring_pos: Vector2) -> void:
	var note_idx: int = clampi(_challenge_collected, 0, RING_PENTATONIC_FREQS.size() - 1)
	var freq: float = RING_PENTATONIC_FREQS[note_idx]
	_challenge_collected += 1

	AudioSystem.play_flute_note(freq, 0.28, 0.24)
	AudioSystem.play_flute_note(freq * 1.5, 0.18, 0.10)
	_spawn_frost_burst(ring_pos + Vector2(0.0, -6.0), 16, Color(1.0, 0.88, 0.36, 1.0))
	_spawn_frost_burst(ring_pos + Vector2(0.0, -4.0), 8, Color(0.76, 0.96, 1.0, 1.0))
	_ripple_rings.append({
		"pos": ring_pos,
		"age": 0.0,
		"life": 0.72,
		"r0": 8.0,
		"r1": 32.0,
		"col": Color(1.0, 0.92, 0.46, 0.95),
	})

	if _challenge_collected >= _challenge_rings.size():
		_finish_challenge_victory()
	else:
		_refresh_challenge_hud()


func _finish_challenge_victory() -> void:
	_challenge_active = false
	_challenge_rings.clear()

	# Celebratory fanfare + multi-burst frost fireworks across the frozen pond!
	AudioSystem.play_flute_melody([783.99, 987.77, 1174.66, 1567.98], 0.072)
	AudioSystem.play_celebrate_chord()

	var firework_cols: Array[Color] = [
		Color(1.0, 0.90, 0.38, 1.0),
		Color(0.66, 0.94, 1.0, 1.0),
		Color(1.0, 0.66, 0.82, 1.0),
		Color(0.74, 0.98, 0.86, 1.0),
	]
	for i: int in range(RING_LOCAL_OFFSETS.size()):
		var fpos: Vector2 = _pond_center + RING_LOCAL_OFFSETS[i] + Vector2(0.0, -10.0)
		_spawn_frost_burst(fpos, 18, firework_cols[i % firework_cols.size()])
		_ripple_rings.append({
			"pos": _pond_center + RING_LOCAL_OFFSETS[i],
			"age": 0.0,
			"life": 0.90,
			"r0": 6.0,
			"r1": 36.0,
			"col": firework_cols[i % firework_cols.size()],
		})
	if _village != null and is_instance_valid(_village) and _village.has_method("_spawn_landmark_burst"):
		_village.call("_spawn_landmark_burst", _pond_center + Vector2(0.0, -12.0), Color(1.0, 0.90, 0.44, 0.98))

	var p: Node2D = _get_player()
	if p != null:
		_perform_skate_pirouette(p)

	var cheer_emotes: Array[String] = ["sparkle", "music", "heart"]
	for i: int in range(_skaters.size()):
		var sk: AmbientSkaterNode = _skaters[i]
		if sk != null and is_instance_valid(sk):
			sk.pop_celebrate_emote(cheer_emotes[i % cheer_emotes.size()])

	# Rewards per spec: +3 Rainbow Buttons, +10% Fluffiness, ice rink trick & crown milestone!
	FluffSystem.add_rainbow_buttons(RING_REWARD_BUTTONS)
	FluffSystem.change_fluffiness(RING_REWARD_FLUFF)
	FluffSystem.record_ice_rink_trick()
	var crown_new: bool = FluffSystem.award_crown_milestone("winter_pond_skating_stars", 2)
	FluffSystem.log_news_deed("Блестящий зимний прокат: собраны все 5 звёздных колец на катке Волшебного пруда!")
	FluffSystem.check_achievements()

	var crown_note: String = " · +2% к Короне!" if crown_new else ""
	EventBus.toast_message.emit(
		"Браво! Все 5 звёздных колец собраны за %.1fс! (+%d Радужных пуговок, +%d%% пушистости%s)" % [
			CHALLENGE_DURATION_SEC - _challenge_time_left,
			RING_REWARD_BUTTONS,
			RING_REWARD_FLUFF,
			crown_note,
		]
	)
	_show_hud_result("Победа на катке! Все 5 / 5 звёздных колец собраны!", Color(1.0, 0.92, 0.48, 1.0))


func _finish_challenge_timeout() -> void:
	var got: int = _challenge_collected
	_challenge_active = false
	_challenge_rings.clear()
	AudioSystem.play_flute_melody([659.25, 587.33, 523.25], 0.08)
	EventBus.toast_message.emit(
		"Время зимнего забега вышло (собрано %d из 5 колец) — попробуй снова у скамейки!" % got
	)
	_show_hud_result("Время вышло · Собрано %d / 5 колец · Попробуй ещё раз!" % got, Color(0.76, 0.94, 1.0, 1.0))


# ==============================================================================
# HUD RIBBON FOR STAR-RING CHALLENGE
# ==============================================================================
func _build_challenge_hud() -> void:
	_hud_layer = CanvasLayer.new()
	_hud_layer.name = "WinterRinkChallengeHud"
	_hud_layer.layer = 12
	add_child(_hud_layer)

	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_layer.add_child(root)

	var top_center := CenterContainer.new()
	top_center.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_center.offset_top = 86.0
	top_center.offset_bottom = 96.0
	top_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(top_center)

	_hud_panel = PanelContainer.new()
	_hud_panel.name = "WinterRinkRibbon"
	_hud_panel.visible = false
	_hud_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_hud_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(18, 9))
	top_center.add_child(_hud_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 5)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_panel.add_child(vbox)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(row)

	_hud_label = PopuhovoTheme.make_label(
		"Зимний каток · 0/5 · 20.0с · [Space] пируэт",
		13,
		PopuhovoTheme.CREAM_LIGHT,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	_hud_label.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_hud_label.add_theme_color_override("font_outline_color", Color(0.14, 0.06, 0.02, 0.94))
	_hud_label.add_theme_constant_override("outline_size", 2)
	_hud_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_hud_label)

	var pips_row := HBoxContainer.new()
	pips_row.add_theme_constant_override("separation", 4)
	pips_row.alignment = BoxContainer.ALIGNMENT_CENTER
	pips_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(pips_row)

	_hud_pips.clear()
	for i: int in range(RING_LOCAL_OFFSETS.size()):
		var pip := Panel.new()
		pip.custom_minimum_size = Vector2(11.0, 11.0)
		pip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pip.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.24, 0.16, 0.10, 0.92)
		sb.border_color = Color(0.84, 0.68, 0.36, 0.92)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(5)
		pip.add_theme_stylebox_override("panel", sb)
		pips_row.add_child(pip)
		_hud_pips.append(pip)

	var bar_center := CenterContainer.new()
	bar_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(bar_center)

	var bar_bg := ColorRect.new()
	bar_bg.custom_minimum_size = Vector2(_hud_timer_w, 6.0)
	bar_bg.color = Color(0.14, 0.09, 0.05, 0.92)
	bar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_center.add_child(bar_bg)

	_hud_timer_fill = ColorRect.new()
	_hud_timer_fill.position = Vector2(1.0, 1.0)
	_hud_timer_fill.size = Vector2(_hud_timer_w - 2.0, 4.0)
	_hud_timer_fill.color = Color(0.58, 0.92, 1.0, 1.0)
	_hud_timer_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_bg.add_child(_hud_timer_fill)


func _refresh_challenge_hud() -> void:
	if _hud_panel == null or not is_instance_valid(_hud_panel):
		return
	_hud_panel.visible = true
	if _hud_label != null:
		_hud_label.text = "Зимний каток · %d/5 · %.1fс · [Space] пируэт" % [
			_challenge_collected,
			_challenge_time_left,
		]
	for i: int in range(_hud_pips.size()):
		var pip: Panel = _hud_pips[i]
		var sb := StyleBoxFlat.new()
		var lit: bool = i < _challenge_collected
		sb.bg_color = Color(1.0, 0.86, 0.32, 1.0) if lit else Color(0.24, 0.16, 0.10, 0.92)
		sb.border_color = Color(1.0, 0.97, 0.78, 1.0) if lit else Color(0.72, 0.84, 0.92, 0.78)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(5)
		pip.add_theme_stylebox_override("panel", sb)
	if _hud_timer_fill != null:
		var ratio: float = clampf(_challenge_time_left / CHALLENGE_DURATION_SEC, 0.0, 1.0)
		_hud_timer_fill.size.x = maxf(0.0, (_hud_timer_w - 2.0) * ratio)
		_hud_timer_fill.color = (
			Color(1.0, 0.44, 0.36, 1.0) if ratio < 0.25
			else (Color(1.0, 0.86, 0.36, 1.0) if ratio < 0.55 else Color(0.58, 0.92, 1.0, 1.0))
		)


func _show_hud_result(msg: String, bar_col: Color) -> void:
	if _hud_panel == null or not is_instance_valid(_hud_panel):
		return
	_hud_panel.visible = true
	_hud_banner_hold = 2.6
	if _hud_label != null:
		_hud_label.text = msg
	for i: int in range(_hud_pips.size()):
		var pip: Panel = _hud_pips[i]
		var sb := StyleBoxFlat.new()
		var lit: bool = i < _challenge_collected
		sb.bg_color = Color(1.0, 0.86, 0.32, 1.0) if lit else Color(0.24, 0.16, 0.10, 0.92)
		sb.border_color = Color(1.0, 0.97, 0.78, 1.0) if lit else Color(0.72, 0.84, 0.92, 0.78)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(5)
		pip.add_theme_stylebox_override("panel", sb)
	if _hud_timer_fill != null:
		_hud_timer_fill.size.x = _hud_timer_w - 2.0
		_hud_timer_fill.color = bar_col


# ==============================================================================
# DYNAMIC LIGHTING INTEGRATION (For PopuhovoVillageScene's Twilight/Night Shader)
# ==============================================================================
func get_dynamic_light() -> Dictionary:
	if not _is_winter:
		return {}
	if _bench_node != null and is_instance_valid(_bench_node):
		return _bench_node.get_dynamic_light()
	return {}


func get_dynamic_lights() -> Array[Dictionary]:
	var lights: Array[Dictionary] = []
	if not _is_winter:
		return lights
	if _bench_node != null and is_instance_valid(_bench_node):
		var bl: Dictionary = _bench_node.get_dynamic_light()
		if not bl.is_empty():
			lights.append(bl)
	var pond_pulse: float = 0.86 + 0.14 * sin(_clock * 2.2)
	lights.append({
		"pos": _pond_center,
		"radius": 92.0,
		"color": Color(0.72, 0.95, 1.0, 1.0),
		"strength": 0.44 * pond_pulse,
	})
	if _challenge_active:
		for ring: Dictionary in _challenge_rings:
			if bool(ring.get("collected", false)):
				continue
			var rpos: Vector2 = ring.get("pos", _pond_center) as Vector2
			lights.append({
				"pos": rpos + Vector2(0.0, -6.0),
				"radius": 44.0,
				"color": Color(1.0, 0.88, 0.42, 1.0),
				"strength": 0.68,
			})
	return lights


# ==============================================================================
# DRAWING ROUTINES (Trails, Golden Ice-Star Rings & Crisp 16-Bit Frost VFX)
# ==============================================================================
func _draw_trail_ribbon(canvas: CanvasItem, pts: Array[Dictionary], blade_half_sep: float, alpha_scale: float) -> void:
	if pts.size() < 2:
		return
	for i: int in range(1, pts.size()):
		var cur: Dictionary = pts[i]
		if not bool(cur.get("connected", true)):
			continue
		var prev: Dictionary = pts[i - 1]
		var age: float = float(cur.get("age", 0.0))
		var max_age: float = maxf(0.1, float(cur.get("max_age", TRAIL_LIFETIME_SEC)))
		var life_t: float = clampf(1.0 - (age / max_age), 0.0, 1.0)
		var alpha: float = life_t * life_t * alpha_scale
		if alpha <= 0.02:
			continue
		var p0: Vector2 = prev.get("pos", Vector2.ZERO) as Vector2
		var p1: Vector2 = cur.get("pos", Vector2.ZERO) as Vector2
		var n0: Vector2 = prev.get("perp", Vector2.UP) as Vector2
		var n1: Vector2 = cur.get("perp", Vector2.UP) as Vector2

		var groove_col := Color(0.42, 0.78, 0.96, alpha * 0.48)
		var glint_col := Color(0.96, 1.0, 1.0, alpha * 0.90)
		var carve_boost: float = 1.4 if float(cur.get("carve", 0.0)) > 0.36 else 1.0

		# Twin parallel silver-white skate-blade lines + faint carved cyan groove beneath
		var a0: Vector2 = p0 + n0 * blade_half_sep
		var a1: Vector2 = p1 + n1 * blade_half_sep
		var b0: Vector2 = p0 - n0 * blade_half_sep
		var b1: Vector2 = p1 - n1 * blade_half_sep
		canvas.draw_line(a0 + Vector2(0.0, 1.0), a1 + Vector2(0.0, 1.0), groove_col, 1.0)
		canvas.draw_line(b0 + Vector2(0.0, 1.0), b1 + Vector2(0.0, 1.0), groove_col, 1.0)
		canvas.draw_line(a0, a1, glint_col, carve_boost)
		canvas.draw_line(b0, b1, glint_col, carve_boost)


func _draw_ice_trails_and_ring_bases(canvas: CanvasItem) -> void:
	# 1. Ambient skating Popushki arcs (delicate icy trails)
	for sk: AmbientSkaterNode in _skaters:
		if sk != null and is_instance_valid(sk) and sk.visible:
			_draw_trail_ribbon(canvas, sk.trail_pts, 1.35, 0.56)

	# 2. Player's live carved twin-blade swirls
	_draw_trail_ribbon(canvas, _player_trail, 1.65, 0.88)

	# 3. Expanding ice/golden ripple rings
	for rp: Dictionary in _ripple_rings:
		var age: float = float(rp.get("age", 0.0))
		var life: float = maxf(0.1, float(rp.get("life", 0.6)))
		var k: float = clampf(age / life, 0.0, 1.0)
		var pos: Vector2 = rp.get("pos", Vector2.ZERO) as Vector2
		var r: float = lerpf(float(rp.get("r0", 6.0)), float(rp.get("r1", 26.0)), sin(k * PI * 0.5))
		var col: Color = rp.get("col", Color(1.0, 0.94, 0.54, 1.0)) as Color
		col.a *= (1.0 - k)
		var rpts: PackedVector2Array = _make_ellipse_pts(pos, r * 1.25, r * 0.68, 0.0, 24)
		rpts.append(rpts[0])
		canvas.draw_polyline(rpts, col, 1.5)

	# 4. Ground glowing golden ice-star challenge hoops on the frozen pond
	if _challenge_active:
		for ring: Dictionary in _challenge_rings:
			if bool(ring.get("collected", false)):
				continue
			var rpos: Vector2 = ring.get("pos", _pond_center) as Vector2
			var ph: float = float(ring.get("phase", 0.0))
			var pulse: float = 0.86 + 0.14 * sin(_clock * 4.5 + ph)
			var rx: float = 15.0 * pulse
			var ry: float = 8.5 * pulse
			var outer_pts: PackedVector2Array = _make_ellipse_pts(rpos, rx + 2.0, ry + 1.4, 0.0, 24)
			var inner_pts: PackedVector2Array = _make_ellipse_pts(rpos, rx, ry, 0.0, 24)
			canvas.draw_colored_polygon(inner_pts, Color(1.0, 0.92, 0.44, 0.22 * pulse))
			outer_pts.append(outer_pts[0])
			inner_pts.append(inner_pts[0])
			canvas.draw_polyline(outer_pts, Color(1.0, 0.78, 0.22, 0.78 * pulse), 2.0)
			canvas.draw_polyline(inner_pts, Color(1.0, 0.98, 0.80, 0.95 * pulse), 1.4)


func _draw_pixel_star(canvas: CanvasItem, center: Vector2, radius: float, core_col: Color, rim_col: Color) -> void:
	var cx: float = floorf(center.x)
	var cy: float = floorf(center.y)
	var r: float = maxf(1.0, floorf(radius))
	canvas.draw_rect(Rect2(cx, cy - r, 1.0, r * 2.0 + 1.0), rim_col)
	canvas.draw_rect(Rect2(cx - r, cy, r * 2.0 + 1.0, 1.0), rim_col)
	if r >= 2.0:
		canvas.draw_rect(Rect2(cx - 1.0, cy - 1.0, 3.0, 3.0), core_col)
		canvas.draw_rect(Rect2(cx, cy, 1.0, 1.0), Color(1.0, 1.0, 1.0, core_col.a))
	else:
		canvas.draw_rect(Rect2(cx, cy, 1.0, 1.0), core_col)


func _draw_overlay_vfx(canvas: CanvasItem) -> void:
	# 1. Floating 16-bit golden ice-star emblems hovering inside each uncollected challenge ring
	if _challenge_active:
		var nearest_pos: Vector2 = Vector2.ZERO
		var nearest_d2: float = INF
		var p: Node2D = _get_player()
		var ppos: Vector2 = p.global_position if p != null else _pond_center

		for ring: Dictionary in _challenge_rings:
			if bool(ring.get("collected", false)):
				continue
			var rpos: Vector2 = ring.get("pos", _pond_center) as Vector2
			var d2: float = ppos.distance_squared_to(rpos)
			if d2 < nearest_d2:
				nearest_d2 = d2
				nearest_pos = rpos

			var ph: float = float(ring.get("phase", 0.0))
			var bob: float = sin(_clock * 4.2 + ph) * 2.6
			var star_c: Vector2 = rpos + Vector2(0.0, -14.0 + bob)
			var glow_p: float = 0.78 + 0.22 * sin(_clock * 5.6 + ph)
			canvas.draw_circle(star_c, 7.5, Color(1.0, 0.88, 0.36, 0.24 * glow_p))
			# Crisp 16-bit golden 4-point ice star with warm outline
			_draw_pixel_star(
				canvas,
				star_c + Vector2(0.0, 1.0),
				4.0,
				Color(0.54, 0.30, 0.08, 0.65),
				Color(0.54, 0.30, 0.08, 0.55)
			)
			_draw_pixel_star(
				canvas,
				star_c,
				4.0,
				Color(1.0, 0.94, 0.52, 0.98),
				Color(1.0, 0.80, 0.24, 0.96)
			)
			# Orbiting frost-sparkle speck around each golden star
			var orb_a: float = _clock * 3.8 + ph
			var orb_pt: Vector2 = star_c + Vector2(cos(orb_a) * 8.0, sin(orb_a) * 4.2)
			canvas.draw_rect(Rect2(floorf(orb_pt.x), floorf(orb_pt.y), 2.0, 2.0), Color(0.84, 0.98, 1.0, 0.90))

		# Subtle golden directional chevron around player pointing toward nearest remaining star ring
		if p != null and nearest_d2 < INF and nearest_d2 > 676.0:
			var to_ring: Vector2 = (nearest_pos - ppos).normalized()
			var tip: Vector2 = ppos + Vector2(0.0, -8.0) + to_ring * 22.0
			var side: Vector2 = Vector2(-to_ring.y, to_ring.x)
			var tri := PackedVector2Array([
				tip + to_ring * 4.0,
				tip - to_ring * 2.5 + side * 3.2,
				tip - to_ring * 2.5 - side * 3.2,
			])
			canvas.draw_colored_polygon(tri, Color(1.0, 0.90, 0.38, 0.92))

	# 2. Crisp 16-bit pixel ice-spray, pirouette frost-stars & victory fireworks
	for sp: Dictionary in _sparkle_particles:
		var age: float = float(sp.get("age", 0.0))
		var life: float = maxf(0.05, float(sp.get("life", 0.5)))
		var alpha: float = clampf(1.0 - (age / life), 0.0, 1.0)
		var pos: Vector2 = sp.get("pos", Vector2.ZERO) as Vector2
		var col: Color = sp.get("col", Color.WHITE) as Color
		col.a *= alpha
		if bool(sp.get("star", false)):
			_draw_pixel_star(canvas, pos, 2.0, col, Color(col.r, col.g, col.b, col.a * 0.72))
		else:
			var sz: float = float(sp.get("size", 1.0))
			canvas.draw_rect(Rect2(floorf(pos.x), floorf(pos.y), sz, sz), col)
