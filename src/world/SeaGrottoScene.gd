class_name SeaGrottoScene
extends Node2D

## Sunlit underwater coral seabed ("Ракушечный Грот у Моря") explored inside a
## pearlescent Energy Bubble, home to rare scaled Sea (Shell) Popushki, the Giant
## Pearlescent Scallop Shrine, and shimmering sea-shell & luminous kelp coves.

const MAP_W := 640.0
const MAP_H := 440.0
const MAX_LIGHTS := 32

const TEX_BACKDROP: Texture2D = preload("res://assets/original/sea/sea_grotto_backdrop.png")
const TEX_ENERGY_BUBBLE: Texture2D = preload("res://assets/original/icons/icon_energy_bubble.png")
const TEX_SEA_SHELL_PEARL: Texture2D = preload("res://assets/original/icons/icon_sea_shell_pearl.png")
const TEX_SEA_KELP: Texture2D = preload("res://assets/original/icons/icon_sea_kelp.png")
const TEX_RAINBOW_BUTTON: Texture2D = preload("res://assets/original/icons/icon_rainbow_button.png")

const PLAYER_SPAWN_POS := Vector2(118.0, 224.0)
const EXIT_PORTAL_POS := Vector2(76.0, 224.0)
const SHRINE_POS := Vector2(320.0, 126.0)
const SEA_NPC_NORTH_POS := Vector2(320.0, 162.0)
const SEA_NPC_EAST_POS := Vector2(536.0, 232.0)

var player: PlayerPopushok
var _bubble_aura: EnergyBubblePlayerAura
var _ysort: Node2D
var _cam: Camera2D
var _zoom_level: float = 2.6
var _light_mat: ShaderMaterial
var _clock: float = 0.0
var _ui_locked: bool = false
var _session_sea_pickups: int = 0
var _squeak_toast_cd: float = 0.0

var _ambient_fx: SeaAmbientFxLayer
var _foreground_bubbles: SeaForegroundBubbles
var _shadow_entries: Array[Vector3] = []

var _exit_portal: SeaExitBubblePortal
var _scallop_shrine: ScallopPearlShrine
var _sea_npcs: Array[SeaPopushokNpc] = []
var _forage_pickups: Array[SeaForagePickup] = []

var _hud_layer: CanvasLayer
var _hud_panel: PanelContainer
var _hud_title_label: Label
var _hud_count_label: Label


static func _loc_or(key: String, fallback: String) -> String:
	var val: String = DataRegistry.loc(key)
	if val.is_empty() or val == key:
		return fallback
	return val


class SeaShadowLayer extends Node2D:
	var entries: Array[Vector3] = []

	func _draw() -> void:
		var col := Color(0.05, 0.16, 0.24, 0.28)
		for e: Vector3 in entries:
			var center := Vector2(e.x, e.y)
			var rx: float = maxf(2.0, e.z)
			var ry: float = maxf(1.5, rx * 0.36)
			var pts := PackedVector2Array()
			for i in range(16):
				var a: float = TAU * float(i) / 16.0
				pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
			draw_colored_polygon(pts, col)


class SeaAmbientFxLayer extends Node2D:
	var clock: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		# 1. Swaying sunlit diagonal water shafts entering from west & sunlit top coves
		var shafts: Array[Dictionary] = [
			{"x": 84.0, "y0": 116.0, "y1": 266.0, "w": 36.0, "tilt": 38.0, "col": Color(0.68, 0.98, 0.98, 0.14), "spd": 0.9},
			{"x": 124.0, "y0": 134.0, "y1": 274.0, "w": 26.0, "tilt": 32.0, "col": Color(1.0, 0.96, 0.78, 0.10), "spd": 1.15},
			{"x": 292.0, "y0": 72.0, "y1": 212.0, "w": 44.0, "tilt": 26.0, "col": Color(0.76, 0.98, 1.0, 0.11), "spd": 0.78},
			{"x": 344.0, "y0": 76.0, "y1": 204.0, "w": 28.0, "tilt": 22.0, "col": Color(1.0, 0.92, 0.98, 0.09), "spd": 1.02},
			{"x": 512.0, "y0": 118.0, "y1": 264.0, "w": 30.0, "tilt": 22.0, "col": Color(0.72, 0.98, 0.96, 0.10), "spd": 0.88},
		]
		for i in range(shafts.size()):
			var sh: Dictionary = shafts[i]
			var sway: float = sin(clock * float(sh["spd"]) + float(i) * 1.4) * 7.0
			var pulse: float = 0.72 + 0.28 * sin(clock * (float(sh["spd"]) * 1.3) + float(i) * 2.1)
			var base_x: float = float(sh["x"]) + sway
			var y0: float = float(sh["y0"])
			var y1: float = float(sh["y1"])
			var w: float = float(sh["w"])
			var tilt: float = float(sh["tilt"])
			var col: Color = sh["col"] as Color
			col.a *= pulse
			var quad := PackedVector2Array([
				Vector2(base_x - w * 0.45, y0),
				Vector2(base_x + w * 0.45, y0),
				Vector2(base_x + tilt + w * 0.65, y1),
				Vector2(base_x + tilt - w * 0.65, y1),
			])
			draw_colored_polygon(quad, col)

		# 2. Gentle animated underwater caustic ovals & shimmer bars across sandy channels
		var caustic_spots: Array[Vector3] = [
			Vector3(142.0, 168.0, 20.0),
			Vector3(212.0, 224.0, 26.0),
			Vector3(316.0, 232.0, 30.0),
			Vector3(414.0, 224.0, 25.0),
			Vector3(496.0, 162.0, 20.0),
			Vector3(166.0, 294.0, 22.0),
			Vector3(318.0, 324.0, 24.0),
			Vector3(454.0, 304.0, 22.0),
			Vector3(530.0, 234.0, 22.0),
		]
		for c_i in range(caustic_spots.size()):
			var cs: Vector3 = caustic_spots[c_i]
			var phase: float = clock * (0.95 + float(c_i % 3) * 0.22) + float(c_i) * 1.3
			var dx: float = sin(phase) * 4.5
			var dy: float = cos(phase * 0.8) * 2.5
			var rx: float = cs.z + sin(phase * 1.4) * 3.0
			var ry: float = rx * 0.46
			var a: float = 0.11 + 0.08 * (0.5 + 0.5 * sin(phase * 1.7))
			draw_set_transform(Vector2(cs.x + dx, cs.y + dy), 0.0, Vector2(1.0, ry / maxf(1.0, rx)))
			draw_arc(Vector2.ZERO, rx, 0.0, TAU, 20, Color(0.76, 0.99, 1.0, a), 1.3)
			draw_arc(Vector2.ZERO, rx * 0.58, phase * 0.5, phase * 0.5 + PI * 1.3, 14, Color(0.92, 1.0, 0.98, a * 0.85), 1.0)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# 3. Soft shimmering pearl floor halo under the Giant Scallop Shrine
		var sh_pulse: float = 0.5 + 0.5 * sin(clock * 2.0)
		draw_set_transform(SHRINE_POS + Vector2(0.0, 10.0), 0.0, Vector2(1.0, 0.52))
		draw_circle(Vector2.ZERO, 38.0 + sh_pulse * 3.0, Color(1.0, 0.90, 0.98, 0.09 + 0.05 * sh_pulse))
		draw_arc(Vector2.ZERO, 34.0 + sh_pulse * 2.5, 0.0, TAU, 24, Color(0.96, 0.88, 1.0, 0.22 + 0.12 * sh_pulse), 1.2)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


class SeaForegroundBubbles extends Node2D:
	var clock: float = 0.0
	var _seeds: Array[Dictionary] = []

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var raw_spots: Array[Vector2] = [
			Vector2(86.0, 210.0), Vector2(114.0, 152.0), Vector2(148.0, 310.0),
			Vector2(198.0, 248.0), Vector2(264.0, 196.0), Vector2(318.0, 138.0),
			Vector2(354.0, 294.0), Vector2(312.0, 368.0), Vector2(436.0, 218.0),
			Vector2(494.0, 134.0), Vector2(538.0, 244.0), Vector2(476.0, 332.0),
			Vector2(246.0, 342.0), Vector2(398.0, 178.0),
		]
		for i in range(raw_spots.size()):
			_seeds.append({
				"base": raw_spots[i],
				"speed": 0.16 + float(i % 4) * 0.045,
				"phase": float(i) * 0.27,
				"radius": 2.0 + float(i % 3) * 0.9,
				"rise": 52.0 + float(i % 3) * 20.0,
				"pearl": (i % 3 == 0),
			})

	func _draw() -> void:
		for i in range(_seeds.size()):
			var b: Dictionary = _seeds[i]
			var base_p: Vector2 = b["base"] as Vector2
			var p: float = fmod(clock * float(b["speed"]) + float(b["phase"]), 1.0)
			var bx: float = base_p.x + sin(clock * 2.2 + float(i) * 1.9) * 5.0
			var by: float = base_p.y - p * float(b["rise"])
			var alpha: float = sin(p * PI) * 0.72
			if alpha <= 0.03:
				continue
			var rad: float = float(b["radius"])
			var rim: Color = Color(0.98, 0.86, 1.0, alpha) if bool(b["pearl"]) else Color(0.70, 0.97, 1.0, alpha)
			draw_circle(Vector2(bx, by), rad, Color(rim.r, rim.g, rim.b, alpha * 0.22))
			draw_arc(Vector2(bx, by), rad, 0.0, TAU, 12, rim, 1.0)
			draw_rect(Rect2(floorf(bx - rad * 0.45), floorf(by - rad * 0.45), 1.0, 1.0), Color(1.0, 1.0, 1.0, alpha))


class EnergyBubblePlayerAura extends Node2D:
	var owner_player: PlayerPopushok
	var _clock: float = 0.0
	var _trail_bubbles: CPUParticles2D
	var _squeak_burst: CPUParticles2D
	var _pulse_boost: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = 4

	func _ready() -> void:
		_trail_bubbles = CPUParticles2D.new()
		_trail_bubbles.position = Vector2(0.0, -10.0)
		_trail_bubbles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		_trail_bubbles.emission_sphere_radius = 12.0
		_trail_bubbles.amount = 10
		_trail_bubbles.lifetime = 1.45
		_trail_bubbles.gravity = Vector2(0.0, -16.0)
		_trail_bubbles.initial_velocity_min = 3.0
		_trail_bubbles.initial_velocity_max = 9.0
		_trail_bubbles.spread = 180.0
		_trail_bubbles.scale_amount_min = 1.0
		_trail_bubbles.scale_amount_max = 2.0
		SparkleFx.style(_trail_bubbles, "orb")
		var t_grad := Gradient.new()
		t_grad.set_color(0, Color(0.76, 0.98, 1.0, 0.88))
		t_grad.add_point(0.55, Color(0.94, 0.84, 1.0, 0.72))
		t_grad.set_color(t_grad.get_point_count() - 1, Color(0.74, 0.98, 1.0, 0.0))
		_trail_bubbles.color_ramp = t_grad
		_trail_bubbles.emitting = true
		add_child(_trail_bubbles)

		_squeak_burst = CPUParticles2D.new()
		_squeak_burst.position = Vector2(0.0, -12.0)
		_squeak_burst.one_shot = true
		_squeak_burst.emitting = false
		_squeak_burst.explosiveness = 0.88
		_squeak_burst.amount = 18
		_squeak_burst.lifetime = 1.05
		_squeak_burst.gravity = Vector2(0.0, -24.0)
		_squeak_burst.initial_velocity_min = 14.0
		_squeak_burst.initial_velocity_max = 36.0
		_squeak_burst.spread = 180.0
		_squeak_burst.scale_amount_min = 1.3
		_squeak_burst.scale_amount_max = 2.5
		SparkleFx.style(_squeak_burst, "orb")
		var s_grad := Gradient.new()
		s_grad.set_color(0, Color(1.0, 0.98, 1.0, 0.98))
		s_grad.add_point(0.45, Color(0.66, 0.97, 1.0, 0.90))
		s_grad.set_color(s_grad.get_point_count() - 1, Color(0.92, 0.82, 1.0, 0.0))
		_squeak_burst.color_ramp = s_grad
		add_child(_squeak_burst)

	func play_squeak_bubble_burst() -> void:
		_pulse_boost = 1.0
		if _squeak_burst != null:
			_squeak_burst.restart()
			_squeak_burst.emitting = true

	func _process(delta: float) -> void:
		_clock += delta
		if _pulse_boost > 0.0:
			_pulse_boost = maxf(0.0, _pulse_boost - delta * 2.4)
		if _trail_bubbles != null and owner_player != null and is_instance_valid(owner_player):
			var moving: bool = owner_player.velocity.length() > 6.0
			_trail_bubbles.initial_velocity_max = 15.0 if moving else 7.0
			_trail_bubbles.gravity = Vector2(-owner_player.velocity.x * 0.16, -20.0 if moving else -14.0)
		queue_redraw()

	func _draw() -> void:
		var bob_y: float = sin(_clock * 2.9) * 0.9
		var center := Vector2(0.0, -12.0 + bob_y)
		var rad: float = 18.2 + sin(_clock * 3.4) * 0.55 + _pulse_boost * 2.6

		# Soft translucent pearlescent interior dome (keeps player crisp inside)
		draw_circle(center, rad, Color(0.58, 0.95, 1.0, 0.13 + _pulse_boost * 0.06))
		draw_circle(center + Vector2(-2.0, -2.0), rad * 0.72, Color(0.96, 0.90, 1.0, 0.06))

		# Outer pearlescent turquoise rim
		draw_arc(center, rad, 0.0, TAU, 32, Color(0.68, 0.97, 1.0, 0.62 + _pulse_boost * 0.22), 1.4)

		# Gentle orbiting rainbow shimmer highlights along the bubble rim
		var h1: float = fmod(_clock * 0.16, 1.0)
		var h2: float = fmod(_clock * 0.16 + 0.38, 1.0)
		var c1: Color = Color.from_hsv(h1, 0.42, 1.0, 0.54)
		var c2: Color = Color.from_hsv(h2, 0.40, 1.0, 0.48)
		var a1: float = _clock * 0.75
		var a2: float = _clock * 0.75 + PI
		draw_arc(center, rad - 0.8, a1, a1 + 1.35, 14, c1, 1.3)
		draw_arc(center, rad - 0.8, a2, a2 + 1.15, 12, c2, 1.2)

		# Crisp glossy white specular glints (upper-left arc + dot, lower-right bounce)
		draw_arc(center, rad - 2.6, -2.55, -1.78, 10, Color(1.0, 1.0, 1.0, 0.84), 1.6)
		draw_rect(Rect2(floorf(center.x - rad * 0.54), floorf(center.y - rad * 0.52), 2.0, 2.0), Color(1.0, 1.0, 1.0, 0.94))
		draw_rect(Rect2(floorf(center.x - rad * 0.34), floorf(center.y - rad * 0.68), 2.0, 1.0), Color(1.0, 1.0, 1.0, 0.80))
		draw_arc(center, rad - 2.8, 0.42, 0.96, 8, Color(0.94, 0.98, 1.0, 0.48), 1.2)


class SeaExitBubblePortal extends Node2D:
	var owner_grotto: SeaGrottoScene
	var _bubble_spr: Sprite2D
	var _burst: CPUParticles2D
	var _clock: float = 0.0
	var _ascending: bool = false

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _ready() -> void:
		_bubble_spr = Sprite2D.new()
		_bubble_spr.texture = TEX_ENERGY_BUBBLE
		_bubble_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_bubble_spr.scale = Vector2(1.30, 1.30)
		_bubble_spr.position = Vector2(0.0, -24.0)
		add_child(_bubble_spr)

		var stream := CPUParticles2D.new()
		stream.position = Vector2(0.0, -4.0)
		stream.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		stream.emission_rect_extents = Vector2(14.0, 6.0)
		stream.amount = 14
		stream.lifetime = 2.2
		stream.gravity = Vector2(0.0, -22.0)
		stream.initial_velocity_min = 4.0
		stream.initial_velocity_max = 10.0
		stream.scale_amount_min = 1.1
		stream.scale_amount_max = 2.2
		stream.color = Color(0.76, 0.99, 1.0, 0.88)
		SparkleFx.style(stream, "orb")
		stream.emitting = true
		add_child(stream)

		_burst = CPUParticles2D.new()
		_burst.position = Vector2(0.0, -20.0)
		_burst.one_shot = true
		_burst.emitting = false
		_burst.explosiveness = 0.90
		_burst.amount = 26
		_burst.lifetime = 0.95
		_burst.gravity = Vector2(0.0, -24.0)
		_burst.initial_velocity_min = 16.0
		_burst.initial_velocity_max = 42.0
		_burst.spread = 180.0
		_burst.scale_amount_min = 1.4
		_burst.scale_amount_max = 2.8
		_burst.color = Color(0.82, 0.98, 1.0, 0.96)
		SparkleFx.style(_burst, "star")
		add_child(_burst)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		area.input_pickable = true
		var col := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = 22.0
		col.shape = sh
		col.position = Vector2(0.0, -4.0)
		area.add_child(col)
		area.input_event.connect(_on_area_input_event)
		add_child(area)

	func _on_area_input_event(_vp: Node, event: InputEvent, _shape_idx: int) -> void:
		if owner_grotto != null and owner_grotto._ui_locked:
			return
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				get_viewport().set_input_as_handled()
				interact(owner_grotto.player if owner_grotto != null else null)

	func _process(delta: float) -> void:
		_clock += delta
		if _bubble_spr != null:
			_bubble_spr.position.y = -24.0 + sin(_clock * 2.5) * 3.0
			var sc: float = 1.30 + sin(_clock * 3.2) * 0.04
			_bubble_spr.scale = Vector2(sc, sc)
		queue_redraw()

	func _draw() -> void:
		var pulse: float = 0.5 + 0.5 * sin(_clock * 2.6)
		# Shimmering sunlit vertical ascent beam
		var beam_outer := PackedVector2Array([
			Vector2(-18.0, 6.0), Vector2(18.0, 6.0),
			Vector2(13.0, -76.0), Vector2(-13.0, -76.0),
		])
		var beam_core := PackedVector2Array([
			Vector2(-9.0, 4.0), Vector2(9.0, 4.0),
			Vector2(6.0, -76.0), Vector2(-6.0, -76.0),
		])
		draw_colored_polygon(beam_outer, Color(0.56, 0.96, 1.0, 0.14 + 0.07 * pulse))
		draw_colored_polygon(beam_core, Color(1.0, 0.96, 0.80, 0.14 + 0.06 * pulse))

		# Concentric sunlit water rings at base
		draw_set_transform(Vector2(0.0, 2.0), 0.0, Vector2(1.0, 0.45))
		for i in range(2):
			var rp: float = fmod(_clock * 0.55 + float(i) * 0.5, 1.0)
			var rx: float = 6.0 + rp * 18.0
			draw_arc(Vector2.ZERO, rx, 0.0, TAU, 22, Color(0.76, 0.99, 1.0, (1.0 - rp) * 0.65), 1.3)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func get_prompt() -> String:
		return "[E] Всплыть в Энергетическом пузыре на Хрустальный берег"

	func interact(p: Node) -> void:
		if _ascending:
			return
		_ascending = true
		if _burst != null:
			_burst.restart()
			_burst.emitting = true
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.55, global_position)
		AudioSystem.play_bubble_pop()
		AudioSystem.play_pickup()
		EventBus.toast_message.emit("Энергетический пузырь мягко поднимает тебя на Хрустальный берег!")
		EventBus.travel_requested.emit("crystal_shore", Vector2.ZERO)


class SeaPopushokNpc extends NpcPopushok:
	var owner_grotto: SeaGrottoScene
	var ambient_lines: Array[String] = [
		"Бульк-пи! Какой сияющий Энергетический пузырь у гостя!",
		"Наши чешуйки переливаются в солнечных лучах, бульк-мух!",
		"Послушай Перламутровую Раковину — она поёт морю колыбельную!",
	]
	var _pearl_burst: CPUParticles2D
	var _sea_bubbles: CPUParticles2D
	var _sea_chatter_cd: float = 7.5
	var _sea_chatter_idx: int = 0

	func _ready() -> void:
		super._ready()
		# Fallback luminous aqua-pearl palette ONLY if popushki.json has no sea_popuh entry yet
		if visual != null and DataRegistry.get_popushok(species_id).is_empty():
			var pmat_var: Variant = visual.get("_palette_mat")
			if pmat_var is ShaderMaterial:
				var pmat := pmat_var as ShaderMaterial
				var fallback_pal: Dictionary = {
					"outline": "#1c4356",
					"fur_hi": "#c8fbf7",
					"fur_mid": "#72e0da",
					"fur_sh": "#3aa6b0",
					"ear_in": "#f5b8da",
					"blush": "#ff9ec8",
					"eye_dk": "#18304c",
					"eye_mid": "#3a78b0",
					"eye_lt": "#b4f2ff",
					"nose": "#f28eb8",
					"mouth": "#2d5c78",
					"wing_lt": "#e8fbff",
					"wing_md": "#9ae6f5",
					"wing_ol": "#2d6e82",
					"sparkle_1": "#ffffff",
					"sparkle_2": "#ffd6f2",
				}
				for pk in fallback_pal.keys():
					pmat.set_shader_parameter("u_" + str(pk), Color(str(fallback_pal[pk])))

		_sea_bubbles = CPUParticles2D.new()
		_sea_bubbles.position = Vector2(0.0, -14.0)
		_sea_bubbles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		_sea_bubbles.emission_sphere_radius = 10.0
		_sea_bubbles.amount = 5
		_sea_bubbles.lifetime = 1.9
		_sea_bubbles.gravity = Vector2(0.0, -11.0)
		_sea_bubbles.initial_velocity_min = 1.5
		_sea_bubbles.initial_velocity_max = 4.5
		_sea_bubbles.scale_amount_min = 1.0
		_sea_bubbles.scale_amount_max = 1.8
		_sea_bubbles.color = Color(0.78, 0.98, 1.0, 0.84)
		SparkleFx.style(_sea_bubbles, "orb")
		_sea_bubbles.emitting = true
		add_child(_sea_bubbles)

		_pearl_burst = CPUParticles2D.new()
		_pearl_burst.position = Vector2(0.0, -14.0)
		_pearl_burst.one_shot = true
		_pearl_burst.emitting = false
		_pearl_burst.explosiveness = 0.90
		_pearl_burst.amount = 28
		_pearl_burst.lifetime = 1.2
		_pearl_burst.gravity = Vector2(0.0, -14.0)
		_pearl_burst.initial_velocity_min = 16.0
		_pearl_burst.initial_velocity_max = 44.0
		_pearl_burst.spread = 180.0
		_pearl_burst.scale_amount_min = 1.5
		_pearl_burst.scale_amount_max = 2.8
		SparkleFx.style(_pearl_burst, "star")
		var p_grad := Gradient.new()
		p_grad.set_color(0, Color(1.0, 0.99, 1.0, 1.0))
		p_grad.add_point(0.45, Color(0.76, 0.98, 1.0, 0.95))
		p_grad.add_point(0.75, Color(1.0, 0.84, 0.96, 0.82))
		p_grad.set_color(p_grad.get_point_count() - 1, Color(1.0, 0.94, 0.66, 0.0))
		_pearl_burst.color_ramp = p_grad
		add_child(_pearl_burst)

	func _process(delta: float) -> void:
		super._process(delta)
		if not visible or not is_visible_in_tree() or _is_dialogue_or_modal_open():
			return
		if visual == null or _has_active_bubble():
			return
		var p_node := get_tree().get_first_node_in_group("player") as Node2D
		if p_node == null or global_position.distance_to(p_node.global_position) > 155.0:
			return
		_sea_chatter_cd -= delta
		if _sea_chatter_cd <= 0.0:
			_sea_chatter_cd = randf_range(9.5, 14.5)
			if not ambient_lines.is_empty():
				var line: String = ambient_lines[_sea_chatter_idx % ambient_lines.size()]
				_sea_chatter_idx += 1
				visual.set_facing(p_node.global_position.x - global_position.x)
				visual.show_speech(line, 3.0)

	func play_pearl_burst() -> void:
		if _pearl_burst != null:
			_pearl_burst.restart()
			_pearl_burst.emitting = true

	func get_prompt() -> String:
		return "[E] Поговорить с Ракушечным попушком"

	func interact(p: Node) -> void:
		if not DataRegistry.get_dialogue(dialogue_id).is_empty():
			super.interact(p)
			return
		if visual != null:
			var dx: float = ((p as Node2D).global_position.x - global_position.x) if p is Node2D else 0.0
			visual.play_action("greet", 0.95, dx)
			visual.show_speech("Бульк-пи! Добро пожаловать в наш Ракушечный Грот!", 2.8)
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.85, global_position)
		perform_action("befriend_sea_popuh")

	func perform_action(act: String) -> void:
		if act == "befriend_sea_popuh":
			var newly: bool = false
			if FluffSystem.has_method("befriend_sea_popushki"):
				newly = bool(FluffSystem.call("befriend_sea_popushki"))
			play_pearl_burst()
			AudioSystem.play_bubble_pop()
			AudioSystem.play_celebrate_chord()
			if visual != null:
				visual.play_action("greet", 1.1)
				visual.trigger_puff("Бульк-мух! Рады другу в Энергетическом пузыре!")
			if owner_grotto != null:
				owner_grotto.on_sea_popuh_befriended(global_position, newly)
			return
		super.perform_action(act)


class ScallopPearlShrine extends StaticBody2D:
	var owner_grotto: SeaGrottoScene
	var pearl_claimed: bool = false
	var _clock: float = 0.0
	var _song_wave: float = 0.0
	var _pearl_spr: Sprite2D
	var _ambient_glow: CPUParticles2D
	var _song_burst: CPUParticles2D

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0

		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(46.0, 20.0)
		col.shape = sh
		col.position = Vector2(0.0, -4.0)
		add_child(col)

		_pearl_spr = Sprite2D.new()
		_pearl_spr.texture = TEX_SEA_SHELL_PEARL
		_pearl_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_pearl_spr.scale = Vector2(0.86, 0.86)
		_pearl_spr.position = Vector2(0.0, -10.0)
		add_child(_pearl_spr)

		_ambient_glow = CPUParticles2D.new()
		_ambient_glow.position = Vector2(0.0, -10.0)
		_ambient_glow.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		_ambient_glow.emission_sphere_radius = 22.0
		_ambient_glow.amount = 10
		_ambient_glow.lifetime = 2.3
		_ambient_glow.gravity = Vector2(0.0, -9.0)
		_ambient_glow.initial_velocity_min = 2.0
		_ambient_glow.initial_velocity_max = 6.0
		_ambient_glow.scale_amount_min = 1.1
		_ambient_glow.scale_amount_max = 2.1
		SparkleFx.style(_ambient_glow, "sparkle")
		var g_grad := Gradient.new()
		g_grad.set_color(0, Color(1.0, 0.96, 1.0, 0.92))
		g_grad.add_point(0.5, Color(0.76, 0.98, 1.0, 0.82))
		g_grad.set_color(g_grad.get_point_count() - 1, Color(1.0, 0.84, 0.96, 0.0))
		_ambient_glow.color_ramp = g_grad
		_ambient_glow.emitting = true
		add_child(_ambient_glow)

		_song_burst = CPUParticles2D.new()
		_song_burst.position = Vector2(0.0, -12.0)
		_song_burst.one_shot = true
		_song_burst.emitting = false
		_song_burst.explosiveness = 0.88
		_song_burst.amount = 30
		_song_burst.lifetime = 1.35
		_song_burst.gravity = Vector2(0.0, -14.0)
		_song_burst.initial_velocity_min = 18.0
		_song_burst.initial_velocity_max = 46.0
		_song_burst.spread = 180.0
		_song_burst.scale_amount_min = 1.4
		_song_burst.scale_amount_max = 2.8
		SparkleFx.style(_song_burst, "star")
		var s_grad := Gradient.new()
		s_grad.set_color(0, Color(1.0, 0.98, 0.90, 1.0))
		s_grad.add_point(0.5, Color(0.96, 0.82, 1.0, 0.90))
		s_grad.set_color(s_grad.get_point_count() - 1, Color(0.68, 0.98, 1.0, 0.0))
		_song_burst.color_ramp = s_grad
		add_child(_song_burst)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		area.input_pickable = true
		var acol := CollisionShape2D.new()
		var ash := CircleShape2D.new()
		ash.radius = 42.0
		acol.shape = ash
		acol.position = Vector2(0.0, -2.0)
		area.add_child(acol)
		area.input_event.connect(_on_area_input_event)
		add_child(area)

	func _on_area_input_event(_vp: Node, event: InputEvent, _shape_idx: int) -> void:
		if owner_grotto != null and owner_grotto._ui_locked:
			return
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				get_viewport().set_input_as_handled()
				interact(owner_grotto.player if owner_grotto != null else null)

	func trigger_song_visual() -> void:
		_song_wave = 1.0
		if _song_burst != null:
			_song_burst.restart()
			_song_burst.emitting = true
		if _pearl_spr != null:
			_pearl_spr.visible = not pearl_claimed

	func _process(delta: float) -> void:
		_clock += delta
		if _song_wave > 0.0:
			_song_wave = maxf(0.0, _song_wave - delta * 0.72)
		if _pearl_spr != null:
			_pearl_spr.visible = not pearl_claimed
			_pearl_spr.position.y = -10.0 + sin(_clock * 2.6) * 2.2
		queue_redraw()

	func _draw() -> void:
		var pulse: float = 0.5 + 0.5 * sin(_clock * 2.4)
		var heart := Vector2(0.0, -8.0)
		draw_circle(heart, 22.0 + pulse * 3.0, Color(1.0, 0.92, 0.98, 0.14 + 0.08 * pulse))
		if not pearl_claimed:
			draw_arc(heart, 14.0 + pulse * 2.0, 0.0, TAU, 24, Color(1.0, 0.96, 0.84, 0.42 + 0.24 * pulse), 1.3)
		if _song_wave > 0.01:
			var p: float = 1.0 - _song_wave
			var r1: float = 14.0 + p * 44.0
			var r2: float = 8.0 + p * 28.0
			draw_arc(heart, r1, 0.0, TAU, 32, Color(0.76, 0.98, 1.0, _song_wave * 0.75), 1.6)
			draw_arc(heart, r2, 0.0, TAU, 24, Color(1.0, 0.86, 0.98, _song_wave * 0.65), 1.3)

	func get_prompt() -> String:
		return "[E] Послушать песнь Перламутровой Раковины"

	func interact(p: Node) -> void:
		if owner_grotto != null:
			owner_grotto.interact_scallop_shrine(self, p)


class SeaForagePickup extends Node2D:
	var owner_grotto: SeaGrottoScene
	var item_id: String = "sea_shell_pearl"
	var pickup_tex: Texture2D
	var glow_color: Color = Color(0.72, 0.98, 0.96)
	var collected: bool = false

	var _clock: float = 0.0
	var _sprite: Sprite2D
	var _sparkle: CPUParticles2D
	var _burst: CPUParticles2D
	var _area: Area2D

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _ready() -> void:
		_sprite = Sprite2D.new()
		_sprite.texture = pickup_tex
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_sprite.scale = Vector2(0.86, 0.86)
		_sprite.position = Vector2(0.0, -10.0)
		add_child(_sprite)

		_sparkle = CPUParticles2D.new()
		_sparkle.position = Vector2(0.0, -10.0)
		_sparkle.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		_sparkle.emission_sphere_radius = 10.0
		_sparkle.amount = 7
		_sparkle.lifetime = 1.6
		_sparkle.gravity = Vector2(0.0, -8.0)
		_sparkle.initial_velocity_min = 1.5
		_sparkle.initial_velocity_max = 5.0
		_sparkle.scale_amount_min = 1.0
		_sparkle.scale_amount_max = 1.8
		_sparkle.color = glow_color
		SparkleFx.style(_sparkle, "sparkle")
		_sparkle.emitting = not collected
		add_child(_sparkle)

		_burst = CPUParticles2D.new()
		_burst.position = Vector2(0.0, -10.0)
		_burst.one_shot = true
		_burst.emitting = false
		_burst.explosiveness = 0.90
		_burst.amount = 20
		_burst.lifetime = 0.95
		_burst.gravity = Vector2(0.0, -18.0)
		_burst.initial_velocity_min = 14.0
		_burst.initial_velocity_max = 36.0
		_burst.spread = 180.0
		_burst.scale_amount_min = 1.3
		_burst.scale_amount_max = 2.5
		_burst.color = glow_color
		SparkleFx.style(_burst, "star")
		add_child(_burst)

		_area = Area2D.new()
		_area.collision_layer = 4
		_area.collision_mask = 0
		_area.input_pickable = true
		var col := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = 24.0
		col.shape = sh
		_area.add_child(col)
		_area.input_event.connect(_on_area_input_event)
		add_child(_area)

	func _on_area_input_event(_vp: Node, event: InputEvent, _shape_idx: int) -> void:
		if collected or (owner_grotto != null and owner_grotto._ui_locked):
			return
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				get_viewport().set_input_as_handled()
				interact(owner_grotto.player if owner_grotto != null else null)

	func mark_collected() -> void:
		collected = true
		if _sprite != null:
			_sprite.visible = false
		if _sparkle != null:
			_sparkle.emitting = false
		if _burst != null:
			_burst.restart()
			_burst.emitting = true
		if _area != null:
			_area.set_deferred("monitorable", false)
			_area.input_pickable = false
		queue_redraw()

	func _process(delta: float) -> void:
		if collected:
			return
		_clock += delta
		if _sprite != null:
			_sprite.position.y = -10.0 + sin(_clock * 3.0 + position.x * 0.05) * 2.4
		queue_redraw()

	func _draw() -> void:
		if collected:
			return
		var pulse: float = 0.5 + 0.5 * sin(_clock * 3.8 + position.y * 0.04)
		draw_set_transform(Vector2(0.0, 2.0), 0.0, Vector2(1.0, 0.45))
		draw_circle(Vector2.ZERO, 9.5, Color(0.05, 0.18, 0.26, 0.28))
		draw_arc(Vector2.ZERO, 10.5 + pulse * 2.2, 0.0, TAU, 20, Color(glow_color.r, glow_color.g, glow_color.b, 0.36 + 0.28 * pulse), 1.3)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func get_prompt() -> String:
		if collected:
			return ""
		var iname: String = _resolve_item_name()
		return "[E] Собрать: %s" % iname

	func _resolve_item_name() -> String:
		var idef: Dictionary = DataRegistry.get_item(item_id)
		var fallback: String = "Жемчужная ракушка" if item_id == "sea_shell_pearl" else "Светящаяся водоросль"
		if idef.is_empty():
			return fallback
		var nk: String = str(idef.get("name_key", item_id))
		var v: String = DataRegistry.loc(nk)
		return fallback if (v.is_empty() or v == nk) else v

	func interact(p: Node) -> void:
		if collected or owner_grotto == null:
			return
		owner_grotto.collect_sea_pickup(self, p)


class FloatingSeaIcon extends Node2D:
	var icon_tex: Texture2D
	var _clock: float = 0.0
	var _start_pos: Vector2 = Vector2.ZERO
	var _spr: Sprite2D

	func _ready() -> void:
		z_index = 62
		_start_pos = position
		_spr = Sprite2D.new()
		_spr.texture = icon_tex
		_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_spr.scale = Vector2(0.75, 0.75)
		add_child(_spr)

	func _process(delta: float) -> void:
		_clock += delta
		var t: float = clampf(_clock / 1.05, 0.0, 1.0)
		position = _start_pos + Vector2(0.0, -24.0 * (1.0 - pow(1.0 - t, 2.0)))
		if _spr != null:
			_spr.modulate.a = 1.0 - smoothstep(0.55, 1.0, t)
		if t >= 1.0:
			queue_free()


func _ready() -> void:
	_build_backdrop()
	_build_bounds()

	_ysort = Node2D.new()
	_ysort.name = "YSort"
	_ysort.y_sort_enabled = true
	add_child(_ysort)

	_spawn_grotto_entities()
	_finalize_shadows()
	_spawn_player()
	_build_foreground_fx()
	_build_sea_hud()

	var overlay := get_tree().root.get_node_or_null("Main/LightingLayer/LightingOverlay") as ColorRect
	if overlay != null:
		_light_mat = overlay.material as ShaderMaterial

	EventBus.ui_modal_changed.connect(_on_ui_modal_changed)
	EventBus.zoom_delta_requested.connect(_on_zoom_delta_requested)
	EventBus.time_updated.connect(_on_time_updated)
	EventBus.popushok_puffed.connect(_on_popushok_puffed)
	EventBus.item_collected.connect(_on_item_collected)
	EventBus.game_loaded.connect(_on_game_loaded)
	if EventBus.has_signal("lore_progress_changed") and not EventBus.is_connected("lore_progress_changed", _on_lore_progress_changed):
		EventBus.connect("lore_progress_changed", _on_lore_progress_changed)

	if FluffSystem.has_method("record_sea_grotto_visit"):
		FluffSystem.call("record_sea_grotto_visit")

	_update_sea_hud()
	_update_lighting_shader()
	EventBus.toast_message.emit(_loc_or("ZONE_SEA_GROTTO", "Ракушечный Грот у Моря · В Энергетическом пузыре"))


func _exit_tree() -> void:
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.disconnect(_on_viewport_size_changed)
	if EventBus.ui_modal_changed.is_connected(_on_ui_modal_changed):
		EventBus.ui_modal_changed.disconnect(_on_ui_modal_changed)
	if EventBus.zoom_delta_requested.is_connected(_on_zoom_delta_requested):
		EventBus.zoom_delta_requested.disconnect(_on_zoom_delta_requested)
	if EventBus.time_updated.is_connected(_on_time_updated):
		EventBus.time_updated.disconnect(_on_time_updated)
	if EventBus.popushok_puffed.is_connected(_on_popushok_puffed):
		EventBus.popushok_puffed.disconnect(_on_popushok_puffed)
	if EventBus.item_collected.is_connected(_on_item_collected):
		EventBus.item_collected.disconnect(_on_item_collected)
	if EventBus.game_loaded.is_connected(_on_game_loaded):
		EventBus.game_loaded.disconnect(_on_game_loaded)
	if EventBus.has_signal("lore_progress_changed") and EventBus.is_connected("lore_progress_changed", _on_lore_progress_changed):
		EventBus.disconnect("lore_progress_changed", _on_lore_progress_changed)
	EventBus.interact_prompt_changed.emit("")


func _on_ui_modal_changed(is_blocking: bool) -> void:
	_ui_locked = is_blocking
	_update_sea_hud()


func _on_zoom_delta_requested(delta: float) -> void:
	_apply_zoom(_zoom_level + delta)


func _on_time_updated(_h: float, _phase: String, _is_night: bool) -> void:
	_update_lighting_shader()


func _on_item_collected(_item_id: String, _amount: int) -> void:
	_update_sea_hud()


func _on_game_loaded() -> void:
	_update_sea_hud()
	_update_lighting_shader()


func _on_lore_progress_changed() -> void:
	_update_sea_hud()


func _on_popushok_puffed(origin: Vector2, src_species: String) -> void:
	if player == null or not is_instance_valid(player):
		return
	if src_species != "player_baby" and src_species != "trepuh_state":
		return
	if origin.distance_to(player.global_position) > 14.0:
		return
	if _bubble_aura != null and is_instance_valid(_bubble_aura):
		_bubble_aura.play_squeak_bubble_burst()
	AudioSystem.play_bubble_pop()
	if player.visual != null:
		player.visual.show_speech("Бульк-пи!", 1.8)
	if _squeak_toast_cd <= 0.0:
		_squeak_toast_cd = 2.5
		EventBus.toast_message.emit("Бульк-пи! В Энергетическом пузыре поднялись перламутровые пузырьки!")


func _build_backdrop() -> void:
	var fallback_bg := ColorRect.new()
	fallback_bg.name = "DeepSeaFallback"
	fallback_bg.color = Color8(23, 60, 79)
	fallback_bg.position = Vector2(-240.0, -180.0)
	fallback_bg.size = Vector2(MAP_W + 480.0, MAP_H + 360.0)
	fallback_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fallback_bg.z_index = -26
	add_child(fallback_bg)

	var backdrop := Sprite2D.new()
	backdrop.name = "SeaGrottoBackdrop"
	backdrop.texture = TEX_BACKDROP
	backdrop.centered = false
	backdrop.position = Vector2.ZERO
	backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	backdrop.z_index = -25
	add_child(backdrop)

	# Foreground walk-under coral-rock cave overhang slices at the West sunlit entrance (EXIT_PORTAL_POS = (76, 224))
	for overhang_spec: Array in [
		["WestCaveOverhangTop", Rect2(18.0, 150.0, 56.0, 30.0), Vector2(18.0, 150.0)],
		["WestCaveOverhangLeft", Rect2(18.0, 180.0, 26.0, 32.0), Vector2(18.0, 180.0)],
		["WestCaveOverhangRight", Rect2(64.0, 180.0, 20.0, 16.0), Vector2(64.0, 180.0)],
	]:
		var ov := Sprite2D.new()
		ov.name = str(overhang_spec[0])
		ov.texture = TEX_BACKDROP
		ov.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ov.centered = false
		ov.region_enabled = true
		ov.region_rect = overhang_spec[1] as Rect2
		ov.position = overhang_spec[2] as Vector2
		ov.z_as_relative = false
		ov.z_index = 8
		add_child(ov)

	_ambient_fx = SeaAmbientFxLayer.new()
	_ambient_fx.name = "SeaAmbientFxLayer"
	_ambient_fx.z_index = -20
	add_child(_ambient_fx)


func _build_bounds() -> void:
	var walls := StaticBody2D.new()
	walls.name = "SeaGrottoWallColliders"
	walls.collision_layer = 9
	walls.collision_mask = 0

	var wall_rects: Array[Rect2] = [
		# Outer perimeter
		Rect2(-20.0, -20.0, 680.0, 96.0),     # North (y >= 76)
		Rect2(-20.0, 396.0, 680.0, 64.0),     # South (y <= 396)
		Rect2(-20.0, 0.0, 74.0, 440.0),       # West (x >= 54)
		Rect2(582.0, 0.0, 78.0, 440.0),       # East (x <= 582)
		# Coral peninsulas framing the 4 sandy coves
		Rect2(166.0, 76.0, 68.0, 92.0),       # NW rock lip
		Rect2(398.0, 76.0, 68.0, 92.0),       # NE rock lip
		Rect2(204.0, 336.0, 56.0, 76.0),      # SW lower rock lip
		Rect2(376.0, 336.0, 56.0, 76.0),      # SE lower rock lip
		# Far-east coral shoulders above & below the east sandy alcove
		Rect2(500.0, 152.0, 90.0, 44.0),
		Rect2(500.0, 274.0, 90.0, 48.0),
	]
	for r: Rect2 in wall_rects:
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = r.size
		col.shape = sh
		col.position = r.position + r.size * 0.5
		walls.add_child(col)
	add_child(walls)


func _spawn_grotto_entities() -> void:
	# 1. West Sunlit Water-Shaft Ascent Portal
	_exit_portal = SeaExitBubblePortal.new()
	_exit_portal.name = "SeaExitBubblePortal"
	_exit_portal.owner_grotto = self
	_exit_portal.position = EXIT_PORTAL_POS
	_ysort.add_child(_exit_portal)
	_shadow_entries.append(Vector3(EXIT_PORTAL_POS.x, EXIT_PORTAL_POS.y + 2.0, 16.0))

	# 2. Giant Pearlescent Scallop Shell Shrine in the North Alcove
	_scallop_shrine = ScallopPearlShrine.new()
	_scallop_shrine.name = "ScallopPearlShrine"
	_scallop_shrine.owner_grotto = self
	_scallop_shrine.position = SHRINE_POS
	_ysort.add_child(_scallop_shrine)

	# 3. Rare Scaled Sea (Shell) Popushok #1 — North Pearlescent Scallop Alcove
	var sea_north := SeaPopushokNpc.new()
	sea_north.name = "Npc_sea_popuh_north"
	sea_north.owner_grotto = self
	sea_north.species_id = "sea_popuh"
	sea_north.dialogue_id = "sea_popuh_greet"
	sea_north.is_washed = true
	sea_north.position = SEA_NPC_NORTH_POS
	_ysort.add_child(sea_north)
	_sea_npcs.append(sea_north)
	_shadow_entries.append(Vector3(SEA_NPC_NORTH_POS.x, SEA_NPC_NORTH_POS.y + 1.0, 9.0))

	# 4. Rare Scaled Sea (Shell) Popushok #2 — East Sandy Shell Nook
	var sea_east := SeaPopushokNpc.new()
	sea_east.name = "Npc_sea_popuh_east"
	sea_east.owner_grotto = self
	sea_east.species_id = "sea_popuh"
	sea_east.dialogue_id = "sea_popuh_greet"
	sea_east.is_washed = true
	sea_east.ambient_lines = [
		"Бульк-пи! В восточном уголке песок самый тёплый!",
		"Мы собираем жемчужинки и светящиеся водоросли, бульк!",
		"Энергетический пузырь так мягко шуршит под водой!",
	]
	sea_east.position = SEA_NPC_EAST_POS
	_ysort.add_child(sea_east)
	if sea_east.visual != null:
		sea_east.visual.set_facing(-1.0)
	_sea_npcs.append(sea_east)
	_shadow_entries.append(Vector3(SEA_NPC_EAST_POS.x, SEA_NPC_EAST_POS.y + 1.0, 9.0))

	# 5. Four Sparkling Collectible Sea-Shell & Luminous Sea Kelp Pickups
	_spawn_sea_pickup("SeaPickup_KelpNW", "sea_kelp", TEX_SEA_KELP, Vector2(124.0, 134.0), Color(0.48, 0.98, 0.86))
	_spawn_sea_pickup("SeaPickup_PearlSW", "sea_shell_pearl", TEX_SEA_SHELL_PEARL, Vector2(140.0, 326.0), Color(1.0, 0.86, 0.96))
	_spawn_sea_pickup("SeaPickup_PearlSouth", "sea_shell_pearl", TEX_SEA_SHELL_PEARL, Vector2(320.0, 366.0), Color(1.0, 0.90, 0.98))
	_spawn_sea_pickup("SeaPickup_KelpNE", "sea_kelp", TEX_SEA_KELP, Vector2(512.0, 126.0), Color(0.52, 0.98, 0.90))


func _spawn_sea_pickup(node_name: String, item_id: String, tex: Texture2D, pos: Vector2, col: Color) -> void:
	var p := SeaForagePickup.new()
	p.name = node_name
	p.owner_grotto = self
	p.item_id = item_id
	p.pickup_tex = tex
	p.glow_color = col
	p.position = pos
	_ysort.add_child(p)
	_forage_pickups.append(p)


func _finalize_shadows() -> void:
	var sh := SeaShadowLayer.new()
	sh.name = "SeaShadowLayer"
	sh.z_index = -17
	sh.entries = _shadow_entries
	add_child(sh)


func _spawn_player() -> void:
	player = PlayerPopushok.new()
	player.name = "PlayerPopushok"
	player.indoor_mode = true
	player.position = PLAYER_SPAWN_POS
	_ysort.add_child(player)
	if player.visual != null:
		player.visual.set_facing(1.0)

	_bubble_aura = EnergyBubblePlayerAura.new()
	_bubble_aura.name = "EnergyBubblePlayerAura"
	_bubble_aura.owner_player = player
	player.add_child(_bubble_aura)

	_cam = Camera2D.new()
	_cam.enabled = true
	_cam.zoom = Vector2(_zoom_level, _zoom_level)
	_cam.limit_left = 0
	_cam.limit_top = 0
	_cam.limit_right = int(MAP_W)
	_cam.limit_bottom = int(MAP_H)
	player.add_child(_cam)
	_cam.make_current()
	_apply_zoom(_zoom_level)
	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.connect(_on_viewport_size_changed)


func _on_viewport_size_changed() -> void:
	_apply_zoom(_zoom_level)


func _build_foreground_fx() -> void:
	_foreground_bubbles = SeaForegroundBubbles.new()
	_foreground_bubbles.name = "SeaForegroundBubbles"
	_foreground_bubbles.z_index = 12
	add_child(_foreground_bubbles)

	var ambient_motes := CPUParticles2D.new()
	ambient_motes.name = "SeaUnderwaterMotes"
	ambient_motes.z_index = 12
	ambient_motes.position = Vector2(MAP_W * 0.5, MAP_H * 0.5)
	ambient_motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	ambient_motes.emission_rect_extents = Vector2(260.0, 170.0)
	ambient_motes.amount = 24
	ambient_motes.lifetime = 3.8
	ambient_motes.gravity = Vector2(1.2, -5.0)
	ambient_motes.initial_velocity_min = 1.5
	ambient_motes.initial_velocity_max = 4.5
	ambient_motes.spread = 180.0
	ambient_motes.scale_amount_min = 1.0
	ambient_motes.scale_amount_max = 2.0
	ambient_motes.color = Color(0.74, 0.98, 1.0, 0.62)
	SparkleFx.style(ambient_motes, "orb")
	ambient_motes.emitting = true
	add_child(ambient_motes)


func _build_sea_hud() -> void:
	_hud_layer = CanvasLayer.new()
	_hud_layer.name = "SeaGrottoHudLayer"
	_hud_layer.layer = 6
	add_child(_hud_layer)

	_hud_panel = PanelContainer.new()
	_hud_panel.name = "SeaGrottoHudPill"
	_hud_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_hud_panel.position = Vector2(16.0, 212.0)
	_hud_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_normal.png", 12, 7))
	_hud_layer.add_child(_hud_panel)

	var vbox := VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 2)
	_hud_panel.add_child(vbox)

	_hud_title_label = PopuhovoTheme.make_label(
		"Ракушечный Грот у Моря · В Энергетическом пузыре",
		12,
		Color(0.76, 0.97, 1.0, 1.0),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_hud_title_label.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_hud_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_title_label.add_theme_color_override("font_outline_color", Color(0.05, 0.14, 0.22, 0.94))
	_hud_title_label.add_theme_constant_override("outline_size", 1)
	vbox.add_child(_hud_title_label)

	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 6)
	vbox.add_child(row)

	var shell_ico := TextureRect.new()
	shell_ico.texture = TEX_SEA_SHELL_PEARL
	shell_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	shell_ico.custom_minimum_size = Vector2(16.0, 16.0)
	shell_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shell_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	shell_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(shell_ico)

	_hud_count_label = PopuhovoTheme.make_label(
		"Ракушек собрано: 0",
		12,
		PopuhovoTheme.CREAM_LIGHT,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_hud_count_label.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_hud_count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_count_label.add_theme_color_override("font_outline_color", Color(0.05, 0.14, 0.22, 0.92))
	_hud_count_label.add_theme_constant_override("outline_size", 1)
	row.add_child(_hud_count_label)


func _compute_banner_y() -> float:
	var target_y: float = 212.0
	var hud_node := get_tree().root.get_node_or_null("Main/UILayer/Hud")
	if hud_node != null:
		var q_var: Variant = hud_node.get("_quest_panel")
		if q_var is Control:
			var q_ctrl := q_var as Control
			if q_ctrl.visible:
				var q_h: float = maxf(q_ctrl.size.y, q_ctrl.get_combined_minimum_size().y)
				target_y = maxf(target_y, q_ctrl.position.y + q_h + 6.0)
		var b_var: Variant = hud_node.get("_sandbox_buff_pill")
		if b_var is Control:
			var b_ctrl := b_var as Control
			if b_ctrl.visible:
				var b_h: float = maxf(b_ctrl.size.y, b_ctrl.get_combined_minimum_size().y)
				target_y = maxf(target_y, b_ctrl.position.y + b_h + 6.0)
	return roundf(target_y)


func _get_shells_collected_count() -> int:
	var prop_shells: Variant = FluffSystem.get("sea_shells_collected")
	if prop_shells != null and typeof(prop_shells) == TYPE_INT:
		return int(prop_shells)
	var prop_treasures: Variant = FluffSystem.get("sea_treasures_collected")
	if prop_treasures != null and typeof(prop_treasures) == TYPE_INT:
		return int(prop_treasures)
	return maxi(_session_sea_pickups, FluffSystem.get_item_count("sea_shell_pearl") + FluffSystem.get_item_count("sea_kelp"))


func _update_sea_hud() -> void:
	if _hud_panel == null:
		return
	if _hud_count_label != null:
		_hud_count_label.text = "Ракушек собрано: %d" % _get_shells_collected_count()
	var dialogue_busy: bool = player != null and player.dialogue_open
	if _ui_locked or dialogue_busy:
		_hud_panel.visible = false
		return
	_hud_panel.visible = true
	_hud_panel.position = Vector2(16.0, _compute_banner_y())
	_hud_panel.reset_size()


# === Interactive Handlers ===

func on_sea_popuh_befriended(world_pos: Vector2, newly: bool) -> void:
	if newly:
		var btn_icon := FloatingSeaIcon.new()
		btn_icon.icon_tex = TEX_RAINBOW_BUTTON
		btn_icon.position = world_pos + Vector2(0.0, -30.0)
		_ysort.add_child(btn_icon)
		EventBus.toast_message.emit("Дружба с Ракушечными попушками! (+3 Радужные пуговки, +2% Короны и Жемчужная ракушка)")
	else:
		EventBus.toast_message.emit("Ракушечные попушки радостно пускают перламутровые пузырьки — вы уже верные друзья!")
	_update_sea_hud()


func _grant_sea_treasure(item_id: String, float_pos: Vector2) -> int:
	var prev_star3_var: Variant = FluffSystem.get("star_three_count")
	var prev_star3: int = int(prev_star3_var) if prev_star3_var != null else 0
	var got_star3: bool = false
	var rolled_stars: int = 0

	if FluffSystem.has_method("collect_sea_treasure"):
		var res: Variant = FluffSystem.call("collect_sea_treasure", item_id)
		var now_star3_var: Variant = FluffSystem.get("star_three_count")
		var now_star3: int = int(now_star3_var) if now_star3_var != null else 0
		if now_star3 > prev_star3:
			got_star3 = true
			rolled_stars = 3
		elif typeof(res) == TYPE_INT:
			rolled_stars = clampi(int(res), 0, 3)
		elif typeof(res) == TYPE_DICTIONARY:
			rolled_stars = clampi(int((res as Dictionary).get("stars", 0)), 0, 3)
		elif FluffSystem.has_method("get_item_best_stars"):
			rolled_stars = clampi(int(FluffSystem.call("get_item_best_stars", item_id)), 0, 3)
	else:
		FluffSystem.add_item(item_id, 1, true)
		if FluffSystem.has_method("roll_item_star_quality"):
			var sq: Variant = FluffSystem.call("roll_item_star_quality", item_id, 0.12)
			if typeof(sq) == TYPE_INT:
				rolled_stars = clampi(int(sq), 0, 3)
				got_star3 = rolled_stars >= 3

	_session_sea_pickups += 1
	var idef: Dictionary = DataRegistry.get_item(item_id)
	var fallback: String = "Жемчужная ракушка" if item_id == "sea_shell_pearl" else "Светящаяся водоросль"
	var iname: String = _loc_or(str(idef.get("name_key", item_id)), fallback) if not idef.is_empty() else fallback
	var star_prefix: String = ""
	if got_star3:
		star_prefix = "★★★ "
	elif rolled_stars >= 2:
		star_prefix = "★★ "
	elif rolled_stars == 1:
		star_prefix = "★ "
	ForageNode.spawn_floating_pickup(_ysort, float_pos, "%s+1 %s" % [star_prefix, iname], got_star3 or rolled_stars >= 2)
	if got_star3:
		var btn_icon := FloatingSeaIcon.new()
		btn_icon.icon_tex = TEX_RAINBOW_BUTTON
		btn_icon.position = float_pos + Vector2(18.0, -10.0)
		_ysort.add_child(btn_icon)
	_update_sea_hud()
	return rolled_stars


func collect_sea_pickup(pickup: SeaForagePickup, p: Node) -> void:
	if pickup == null or pickup.collected:
		return
	pickup.mark_collected()
	if p != null and p.has_method("play_interaction_emote"):
		p.play_interaction_emote("pick", 0.78, pickup.global_position)
	AudioSystem.play_bubble_pop()
	AudioSystem.play_pickup()
	var stars: int = _grant_sea_treasure(pickup.item_id, pickup.global_position + Vector2(0.0, -18.0))
	if stars >= 2:
		AudioSystem.play_celebrate_chord()
	_update_lighting_shader()


func interact_scallop_shrine(shrine: ScallopPearlShrine, p: Node) -> void:
	if shrine == null:
		return
	if p != null and p.has_method("play_interaction_emote"):
		p.play_interaction_emote("sing", 1.15, shrine.global_position)
	AudioSystem.play_bubble_pop()
	AudioSystem.play_flute_melody([523.25, 659.25, 783.99, 1046.50, 1318.51], 0.11)
	FluffSystem.change_fluffiness(20)

	if not shrine.pearl_claimed:
		shrine.pearl_claimed = true
		shrine.trigger_song_visual()
		_grant_sea_treasure("sea_shell_pearl", shrine.global_position + Vector2(0.0, -24.0))
		AudioSystem.play_celebrate_chord()
		EventBus.toast_message.emit("Перламутровая Раковина запела подводную песнь! (+20% Пушёность и Жемчужная ракушка)")
	else:
		shrine.trigger_song_visual()
		EventBus.toast_message.emit("Мягкая песнь Перламутровой Раковины ласкает пушок! (+20% Пушёность)")
	_update_lighting_shader()


# === Zoom, Input, Process & Sunlit Underwater Lighting ===

func _apply_zoom(z: float) -> void:
	var vp: Vector2 = get_viewport_rect().size
	var min_z: float = 1.8
	if vp.x > 0.0 and vp.y > 0.0:
		min_z = maxf(min_z, maxf(vp.x / MAP_W, vp.y / MAP_H))
	var max_z: float = maxf(3.6, min_z)
	_zoom_level = clampf(z, min_z, max_z)
	if _cam != null:
		_cam.zoom = Vector2(_zoom_level, _zoom_level)


func _unhandled_input(event: InputEvent) -> void:
	if _ui_locked:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				_apply_zoom(_zoom_level + 0.25)
			elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_apply_zoom(_zoom_level - 0.25)


func _process(delta: float) -> void:
	_clock += delta
	if _squeak_toast_cd > 0.0:
		_squeak_toast_cd = maxf(0.0, _squeak_toast_cd - delta)
	if _ambient_fx != null:
		_ambient_fx.clock = _clock
		_ambient_fx.queue_redraw()
	if _foreground_bubbles != null:
		_foreground_bubbles.clock = _clock
		_foreground_bubbles.queue_redraw()
	_update_sea_hud()
	_update_lighting_shader()


func _append_light(
	bucket: Array[Dictionary],
	wpos: Vector2,
	rad: float,
	inten: float,
	col: Vector4,
	cam_center: Vector2,
	flickers: bool = false,
	phase_off: float = 0.0
) -> void:
	var flk: float = (0.93 + 0.07 * sin(_clock * 3.4 + phase_off)) if flickers else 1.0
	bucket.append({
		"pos": wpos,
		"rad": rad,
		"inten": inten * flk,
		"col": col,
		"dist2": wpos.distance_squared_to(cam_center),
	})


func _sort_lights_by_dist(a: Dictionary, b: Dictionary) -> bool:
	return float(a["dist2"]) < float(b["dist2"])


func _update_lighting_shader() -> void:
	if _light_mat == null or _cam == null:
		return

	var vp_size: Vector2 = get_viewport_rect().size
	var virtual_res: Vector2 = vp_size / _zoom_level
	_light_mat.set_shader_parameter("u_virtual_res", virtual_res)
	_light_mat.set_shader_parameter("u_night_mix", 0.42)
	_light_mat.set_shader_parameter("u_dusk_mix", 0.14)
	_light_mat.set_shader_parameter("u_wipe_progress", 0.0)

	var cam_center: Vector2 = _cam.get_screen_center_position()
	var candidates: Array[Dictionary] = []

	# 1. Golden-aqua sunlit west ascent water-shaft
	_append_light(candidates, EXIT_PORTAL_POS + Vector2(0.0, -14.0), 126.0, 1.04, Vector4(0.72, 0.98, 0.98, 1.0), cam_center, true, 0.4)
	_append_light(candidates, EXIT_PORTAL_POS + Vector2(22.0, -2.0), 90.0, 0.86, Vector4(1.0, 0.94, 0.72, 1.0), cam_center, true, 1.2)

	# 2. Giant Pearlescent Scallop Shrine opalescent glow
	var sh_rad: float = 122.0 if (_scallop_shrine == null or not _scallop_shrine.pearl_claimed) else 104.0
	_append_light(candidates, SHRINE_POS + Vector2(0.0, -8.0), sh_rad, 1.02, Vector4(1.0, 0.90, 0.98, 1.0), cam_center, true, 2.0)

	# 3. Sunlit center caustic pool & east sandy shell nook
	_append_light(candidates, Vector2(318.0, 232.0), 116.0, 0.78, Vector4(0.66, 0.96, 1.0, 1.0), cam_center, true, 3.1)
	_append_light(candidates, SEA_NPC_EAST_POS + Vector2(-4.0, -8.0), 96.0, 0.86, Vector4(0.96, 0.95, 0.80, 1.0), cam_center, true, 4.0)

	# 4. Soft pearlescent halos around the 2 rare Sea Popushki
	for n_i in range(_sea_npcs.size()):
		var npc: SeaPopushokNpc = _sea_npcs[n_i]
		if is_instance_valid(npc):
			_append_light(candidates, npc.global_position + Vector2(0.0, -10.0), 54.0, 0.68, Vector4(0.74, 0.98, 1.0, 1.0), cam_center, true, 5.2 + float(n_i) * 1.4)

	# 5. Shimmering glows for uncollected sea-shell & luminous sea kelp pickups
	for p_i in range(_forage_pickups.size()):
		var pk: SeaForagePickup = _forage_pickups[p_i]
		if not is_instance_valid(pk) or pk.collected:
			continue
		var gc: Color = pk.glow_color
		_append_light(candidates, pk.global_position + Vector2(0.0, -10.0), 56.0, 0.78, Vector4(gc.r, gc.g, gc.b, 1.0), cam_center, true, 6.5 + float(p_i) * 1.1)

	candidates.sort_custom(_sort_lights_by_dist)

	var pos_rad: Array[Vector4] = []
	var cols: Array[Vector4] = []
	var used: int = 0

	# Always reserve slot 0 for the warm pearlescent player Energy Bubble light (radius = 84)
	if player != null and is_instance_valid(player):
		var p_vpos: Vector2 = (player.global_position - cam_center) + virtual_res * 0.5
		var bubble_inten: float = 0.94 + 0.04 * sin(_clock * 3.0)
		pos_rad.append(Vector4(p_vpos.x, p_vpos.y - 10.0, 84.0, bubble_inten))
		cols.append(Vector4(0.86, 0.98, 1.0, 1.0))
		used = 1

	var max_extra: int = mini(candidates.size(), MAX_LIGHTS - used)
	for i in range(max_extra):
		var ld: Dictionary = candidates[i]
		var wpos: Vector2 = ld["pos"] as Vector2
		var vpos: Vector2 = (wpos - cam_center) + virtual_res * 0.5
		pos_rad.append(Vector4(vpos.x, vpos.y, float(ld["rad"]), float(ld["inten"])))
		cols.append(ld["col"] as Vector4)
		used += 1

	while pos_rad.size() < MAX_LIGHTS:
		pos_rad.append(Vector4.ZERO)
		cols.append(Vector4.ZERO)

	_light_mat.set_shader_parameter("u_light_count", used)
	_light_mat.set_shader_parameter("u_light_pos_rad", pos_rad)
	_light_mat.set_shader_parameter("u_light_col", cols)
