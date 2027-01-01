class_name SpiritWigwamScene
extends Node2D

## «Вигвам Добрых Духов» — Walkable cozy sanctuary interior (540x340).
## Features 3 orbiting translucent Good Spirits above the central Spirit Tea Hearth,
## the Swamp Witch beside her bubbling emerald cauldron in the East Alcove,
## the Firefly Tea Table in the West Alcove, warm sanctuary firelight & steam rings,
## interactive [E] zones with crisp floating prompt pills, and smooth south exit.

signal modal_requested(tab_id: String)

const ROOM_W: float = 540.0
const ROOM_H: float = 340.0
const MAX_LIGHTS: int = 32

const PLAYER_SCRIPT_PATH: String = "res://src/entities/PlayerPopushok.gd"
const MODAL_SCRIPT_PATH: String = "res://src/ui/SpiritWitchModal.gd"
const PATH_WIGWAM_BG: String = "res://assets/original/interior/wigwam_spirits_bg.png"
const PATH_WIGWAM_ARCH_FG: String = "res://assets/original/interior/wigwam_arch_overlay.png"
const PATH_WITCH_NPC: String = "res://assets/original/props/mw8_witch_npc.png"
const PATH_TEA_ICON: String = "res://assets/original/icons/craft_aurora_tea.png"

const PLAYER_SPAWN_POS: Vector2 = Vector2(270.0, 244.0)
const HEARTH_SPIRIT_CENTER: Vector2 = Vector2(270.0, 174.0)
const HEARTH_INTERACT_POS: Vector2 = Vector2(270.0, 184.0)
const WEST_TEA_POS: Vector2 = Vector2(104.0, 172.0)
const EAST_WITCH_POS: Vector2 = Vector2(436.0, 178.0)
const EXIT_DOOR_POS: Vector2 = Vector2(270.0, 308.0)
const EXIT_DOORWAY_POS: Vector2 = Vector2(270.0, 314.0)

const BLESSING_SHORT_NAMES: Dictionary = {
	"wind_whisper": "Шёпот ветра",
	"berry_luck": "Щедрая корзинка",
	"star_calm": "Звёздный покой",
}

var return_world_pos: Vector2 = Vector2.ZERO
var player: PlayerPopushok

var _ysort: Node2D
var _cam: Camera2D
var _zoom_level: float = 2.40
var _light_mat: ShaderMaterial
var _clock: float = 0.0
var _ui_locked: bool = false
var _exiting: bool = false

var _atmosphere: WigwamAtmosphereLayer
var _spirits_orbit: GoodSpiritsSanctuary
var _witch_figure: SwampWitchFigure
var _hearth_fx: HearthAndSteamFx
var _tea_table_fx: TeaTableFx

var _tea_interact: WigwamZoneInteractable
var _hearth_interact: WigwamZoneInteractable
var _witch_interact: WigwamZoneInteractable
var _exit_interact: WigwamExitInteractable

var _floating_prompt_pill: PanelContainer
var _floating_prompt_lbl: Label
var _header_status_lbl: Label
var _header_pill: PanelContainer
var _fallback_modal: CanvasLayer


static func load_texture_safe(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if ResourceLoader.exists(path):
		var loaded: Resource = load(path)
		if loaded is Texture2D:
			return loaded as Texture2D
	var abs_path: String = ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_path):
		var img := Image.new()
		if img.load(abs_path) == OK:
			return ImageTexture.create_from_image(img)
	return null


# ==============================================================================
# HELPER VISUAL & INTERACTABLE SUBCLASSES
# ==============================================================================

class WigwamSurroundBackdrop extends Node2D:
	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		draw_rect(Rect2(-420.0, -320.0, ROOM_W + 840.0, ROOM_H + 640.0), Color("#130C15"))


class SoftShadowOval extends Node2D:
	var rx: float = 14.0
	var ry: float = 4.5
	var alpha: float = 0.28

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		var col := Color(0.10, 0.06, 0.05, alpha)
		var iry: int = int(ceilf(ry))
		for dy in range(-iry, iry + 1):
			var hw: float = floorf(rx * sqrt(maxf(0.0, 1.0 - pow(float(dy) / maxf(1.0, ry), 2.0))))
			if hw >= 1.0:
				draw_rect(Rect2(-hw, float(dy), hw * 2.0, 1.0), col)


class GoodSpiritWisp extends Node2D:
	## Graceful luminous floating Good Spirit with translucent halo, wispy tail,
	## tiny smiling starry eyes, and drifting firefly sparks.
	var spirit_color: Color = Color("#6CF5E8")
	var core_color: Color = Color("#F5FFFD")
	var orbit_radius: Vector2 = Vector2(44.0, 22.0)
	var orbit_speed: float = 0.62
	var phase_offset: float = 0.0
	var hover_height: float = -24.0
	var _t: float = 0.0
	var _prev_pos: Vector2 = Vector2.ZERO
	var _trail: Array[Vector2] = []

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = 10

	func _ready() -> void:
		var sparks := CPUParticles2D.new()
		sparks.position = Vector2(0.0, -2.0)
		sparks.amount = 6
		sparks.lifetime = 1.65
		sparks.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		sparks.emission_sphere_radius = 8.0
		sparks.direction = Vector2.UP
		sparks.spread = 110.0
		sparks.initial_velocity_min = 4.0
		sparks.initial_velocity_max = 12.0
		sparks.gravity = Vector2(0.0, -5.0)
		sparks.scale_amount_min = 0.8
		sparks.scale_amount_max = 1.7
		sparks.color = Color(spirit_color.r, spirit_color.g, spirit_color.b, 0.80)
		SparkleFx.style(sparks, "orb")
		add_child(sparks)

	func _process(delta: float) -> void:
		_t += delta
		var ang: float = _t * orbit_speed + phase_offset
		var bob: float = sin(_t * 2.4 + phase_offset * 1.3) * 4.2
		var next_pos := Vector2(
			cos(ang) * orbit_radius.x,
			sin(ang) * orbit_radius.y + hover_height + bob
		)
		if _prev_pos != Vector2.ZERO:
			var delta_v: Vector2 = next_pos - _prev_pos
			_trail.push_front(-delta_v * 3.0)
			if _trail.size() > 5:
				_trail.pop_back()
		_prev_pos = next_pos
		position = next_pos
		queue_redraw()

	func _draw() -> void:
		var pulse: float = 0.86 + 0.14 * sin(_t * 3.1 + phase_offset)

		# Silky drifting spirit tail wisps behind movement
		var tail_offset := Vector2.ZERO
		for i in range(_trail.size()):
			tail_offset += _trail[i] * 0.45
			var fade: float = (1.0 - float(i + 1) / float(_trail.size() + 1)) * 0.34
			var r_tail: float = maxf(2.0, 6.2 - float(i) * 1.0)
			draw_circle(tail_offset + Vector2(0.0, float(i) * 1.1), r_tail, Color(spirit_color.r, spirit_color.g, spirit_color.b, fade))

		# Layered translucent outer & inner luminous halos
		draw_circle(Vector2.ZERO, 15.5 * pulse, Color(spirit_color.r, spirit_color.g, spirit_color.b, 0.15))
		draw_circle(Vector2.ZERO, 11.0 * pulse, Color(spirit_color.r, spirit_color.g, spirit_color.b, 0.28))
		draw_circle(Vector2.ZERO, 7.6, Color(spirit_color.r, spirit_color.g, spirit_color.b, 0.54))
		draw_circle(Vector2(0.0, -0.5), 5.6, Color(core_color.r, core_color.g, core_color.b, 0.78))

		# Tiny wispy crest & bottom droplet tip
		draw_rect(Rect2(-2.0, -8.0, 4.0, 2.0), Color(core_color.r, core_color.g, core_color.b, 0.68))
		draw_rect(Rect2(-1.0, -9.0, 2.0, 1.0), Color(spirit_color.r, spirit_color.g, spirit_color.b, 0.62))
		draw_rect(Rect2(-2.0, 6.0, 4.0, 2.0), Color(spirit_color.r, spirit_color.g, spirit_color.b, 0.48))
		draw_rect(Rect2(-1.0, 8.0, 2.0, 2.0), Color(spirit_color.r, spirit_color.g, spirit_color.b, 0.34))

		# Tiny smiling starry eyes and gentle serene smile
		var eye_col := Color(0.16, 0.14, 0.30, 0.90)
		var star_glint := Color(1.0, 1.0, 0.95, 0.92)
		# Left starry eye
		draw_rect(Rect2(-3.0, -2.0, 2.0, 2.0), eye_col)
		draw_rect(Rect2(-3.0, -2.0, 1.0, 1.0), star_glint)
		# Right starry eye
		draw_rect(Rect2(1.0, -2.0, 2.0, 2.0), eye_col)
		draw_rect(Rect2(1.0, -2.0, 1.0, 1.0), star_glint)
		# Soft rosy glow cheeks
		draw_rect(Rect2(-4.0, 0.0, 1.0, 1.0), Color(1.0, 0.72, 0.84, 0.65))
		draw_rect(Rect2(3.0, 0.0, 1.0, 1.0), Color(1.0, 0.72, 0.84, 0.65))
		# Tiny cheerful curved smile
		draw_rect(Rect2(-1.0, 1.0, 2.0, 1.0), eye_col)

		# Orbiting tiny starlight sparkle beside the spirit
		var sx: float = floorf(cos(_t * 2.8 + phase_offset) * 11.0)
		var sy: float = floorf(sin(_t * 3.4 + phase_offset) * 7.5 - 3.0)
		var s_alpha: float = 0.48 + 0.48 * absf(sin(_t * 4.0 + phase_offset))
		draw_rect(Rect2(sx, sy - 1.0, 1.0, 3.0), Color(1.0, 0.98, 0.86, s_alpha))
		draw_rect(Rect2(sx - 1.0, sy, 3.0, 1.0), Color(1.0, 0.98, 0.86, s_alpha))


class GoodSpiritsSanctuary extends Node2D:
	## Holds the 3 floating Good Spirits orbiting gently above the central Tea Hearth.
	var spirits: Array[GoodSpiritWisp] = []

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var defs: Array[Dictionary] = [
			{
				"name": "SpiritTurquoise",
				"color": Color("#66F2E4"),
				"core": Color("#EBFFFC"),
				"radius": Vector2(46.0, 22.0),
				"speed": 0.56,
				"phase": 0.0,
				"height": -22.0,
			},
			{
				"name": "SpiritPearlGold",
				"color": Color("#FFE68E"),
				"core": Color("#FFFDF0"),
				"radius": Vector2(42.0, 20.0),
				"speed": 0.56,
				"phase": TAU / 3.0,
				"height": -28.0,
			},
			{
				"name": "SpiritLavender",
				"color": Color("#D4AEFF"),
				"core": Color("#FBF5FF"),
				"radius": Vector2(46.0, 22.0),
				"speed": 0.56,
				"phase": (TAU * 2.0) / 3.0,
				"height": -20.0,
			},
		]
		for d: Dictionary in defs:
			var wisp := GoodSpiritWisp.new()
			wisp.name = str(d.get("name", "GoodSpirit"))
			wisp.spirit_color = d.get("color", Color("#66F2E4")) as Color
			wisp.core_color = d.get("core", Color.WHITE) as Color
			wisp.orbit_radius = d.get("radius", Vector2(44.0, 22.0)) as Vector2
			wisp.orbit_speed = float(d.get("speed", 0.56))
			wisp.phase_offset = float(d.get("phase", 0.0))
			wisp.hover_height = float(d.get("height", -24.0))
			add_child(wisp)
			spirits.append(wisp)


class HearthAndSteamFx extends Node2D:
	## Warm flickering spirit firelight and rising golden tea-steam rings over the central hearth.
	var _t: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = 6

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var flick: float = 0.84 + 0.16 * sin(_t * 7.2) * cos(_t * 3.9)

		# Warm turquoise-gold firelight glow bathing the hearth stones
		draw_circle(Vector2(0.0, -8.0), 26.0 * flick, Color(1.0, 0.80, 0.42, 0.13))
		draw_circle(Vector2(0.0, -10.0), 14.0 * flick, Color(0.56, 0.96, 0.94, 0.20))
		draw_circle(Vector2(0.0, -11.0), 7.0 * flick, Color(1.0, 0.96, 0.72, 0.30))

		# Floating golden tea-steam rings rising gracefully above the hearth kettle
		for i in range(4):
			var cyc: float = fmod(_t * 0.42 + float(i) * 0.25, 1.0)
			var ry_pos: float = -16.0 - cyc * 30.0
			var rx_pos: float = sin(_t * 1.9 + float(i) * 1.7) * (2.5 + cyc * 4.0)
			var alpha: float = sin(cyc * PI) * 0.52
			var rad: float = 3.2 + cyc * 5.8
			var ring_col := Color(1.0, 0.93, 0.66, alpha)
			draw_arc(Vector2(rx_pos, ry_pos), rad, 0.0, TAU, 16, ring_col, 1.2)
			if i % 2 == 0:
				var spark_col := Color(1.0, 0.97, 0.76, alpha * 1.2)
				draw_rect(Rect2(floorf(rx_pos + rad), floorf(ry_pos - 2.0), 1.0, 1.0), spark_col)


class TeaTableFx extends Node2D:
	## Warm candlelight shimmer and gentle golden tea-steam rings rising over the West Tea Table.
	var _t: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = 6

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var flick: float = 0.86 + 0.14 * sin(_t * 8.4 + 0.9)
		# Candle glow on the tea table
		draw_circle(Vector2(5.0, -16.0), 15.0 * flick, Color(1.0, 0.86, 0.46, 0.16))
		draw_circle(Vector2(5.0, -17.0), 6.0 * flick, Color(1.0, 0.96, 0.72, 0.28))

		# Golden firefly-tea steam rings drifting upward
		for i in range(3):
			var cyc: float = fmod(_t * 0.36 + float(i) * 0.33, 1.0)
			var sy: float = -12.0 - cyc * 24.0
			var sx: float = -4.0 + sin(_t * 1.6 + float(i) * 2.1) * 3.5
			var alpha: float = sin(cyc * PI) * 0.48
			var rad: float = 2.6 + cyc * 4.4
			draw_arc(Vector2(sx, sy), rad, 0.0, TAU, 14, Color(1.0, 0.92, 0.62, alpha), 1.1)


class CauldronBubblesFx extends Node2D:
	## Animated rising green-gold potion bubbles & emerald shimmer from the Swamp Witch's cauldron.
	var _t: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = 7

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var pulse: float = 0.85 + 0.15 * sin(_t * 4.2)
		# Glowing emerald cauldron surface shimmer
		draw_circle(Vector2(0.0, 2.0), 20.0 * pulse, Color(0.32, 0.96, 0.56, 0.16))
		draw_circle(Vector2(0.0, 2.0), 11.0 * pulse, Color(0.62, 1.0, 0.64, 0.22))

		# Rising green-gold potion bubbles with bright specular highlights
		for i in range(6):
			var cyc: float = fmod(_t * 0.58 + float(i) * 0.167, 1.0)
			var bx: float = sin(float(i) * 2.35 + _t * 2.0) * 11.0
			var by: float = 2.0 - cyc * 32.0
			var alpha: float = sin(cyc * PI) * 0.86
			var rad: float = 1.6 + sin(cyc * PI) * (1.8 + float(i % 2) * 0.8)
			var is_gold: bool = (i % 3 == 0)
			var fill_col: Color = Color(0.98, 0.90, 0.42, alpha * 0.72) if is_gold else Color(0.42, 0.98, 0.58, alpha * 0.72)
			var rim_col: Color = Color(1.0, 0.98, 0.76, alpha) if is_gold else Color(0.76, 1.0, 0.82, alpha)
			draw_circle(Vector2(bx, by), rad, fill_col)
			draw_arc(Vector2(bx, by), rad, 0.0, TAU, 12, rim_col, 1.0)
			draw_rect(Rect2(floorf(bx - rad * 0.35), floorf(by - rad * 0.35), 1.0, 1.0), Color(1.0, 1.0, 1.0, alpha))


class SwampWitchFigure extends Node2D:
	## Cheerful Swamp Witch standing beside her bubbling emerald cauldron in the East Alcove.
	var witch_texture: Texture2D
	var _sprite: Sprite2D
	var _bubbles: CauldronBubblesFx
	var _t: float = 0.0
	const BASE_SPRITE_POS: Vector2 = Vector2(-12.0, -14.0)
	const WITCH_BASE_SCALE: float = 0.86

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		# Animated rising green-gold bubbles directly over the painted emerald cauldron
		_bubbles = CauldronBubblesFx.new()
		_bubbles.name = "CauldronBubbles"
		_bubbles.position = Vector2(24.0, 4.0)
		add_child(_bubbles)

		var pot_particles := CPUParticles2D.new()
		pot_particles.position = Vector2(24.0, 0.0)
		pot_particles.amount = 8
		pot_particles.lifetime = 1.5
		pot_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		pot_particles.emission_rect_extents = Vector2(10.0, 4.0)
		pot_particles.direction = Vector2.UP
		pot_particles.spread = 28.0
		pot_particles.initial_velocity_min = 9.0
		pot_particles.initial_velocity_max = 18.0
		pot_particles.gravity = Vector2(0.0, -6.0)
		pot_particles.scale_amount_min = 1.0
		pot_particles.scale_amount_max = 2.0
		pot_particles.color = Color(0.56, 1.0, 0.64, 0.78)
		SparkleFx.style(pot_particles, "steam")
		add_child(pot_particles)

		# Ground shadow under Swamp Witch standing beside her apothecary table
		var sh := SoftShadowOval.new()
		sh.position = Vector2(-12.0, 10.0)
		sh.rx = 13.0
		sh.ry = 4.2
		sh.alpha = 0.34
		add_child(sh)

		_sprite = Sprite2D.new()
		_sprite.name = "SwampWitchSprite"
		_sprite.texture = witch_texture
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_sprite.position = BASE_SPRITE_POS
		_sprite.scale = Vector2(WITCH_BASE_SCALE, WITCH_BASE_SCALE)
		add_child(_sprite)

		# Crisp storybook nameplate «Болотная ведьма»
		var plate := PanelContainer.new()
		plate.name = "WitchNameplate"
		plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		plate.z_index = 14
		plate.scale = Vector2(0.46, 0.46)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.14, 0.18, 0.14, 0.92)
		sb.border_color = Color("#82E6A0")
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(6)
		sb.content_margin_left = 10
		sb.content_margin_right = 10
		sb.content_margin_top = 2
		sb.content_margin_bottom = 3
		plate.add_theme_stylebox_override("panel", sb)

		var nlbl: Label = PopuhovoTheme.make_label(
			"Болотная ведьма",
			14,
			Color("#E9FFE8"),
			HORIZONTAL_ALIGNMENT_CENTER,
			false,
			true
		)
		nlbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		plate.add_child(nlbl)
		add_child(plate)
		var psz: Vector2 = plate.get_combined_minimum_size()
		plate.size = psz
		plate.position = Vector2(-12.0 - psz.x * 0.23, -52.0)

	func _process(delta: float) -> void:
		_t += delta
		if _sprite != null:
			var bob: float = sin(_t * 2.5) * 1.2
			var breath: float = 1.0 + sin(_t * 2.5) * 0.022
			_sprite.position = BASE_SPRITE_POS + Vector2(0.0, bob)
			_sprite.scale = Vector2(WITCH_BASE_SCALE * (2.0 - breath), WITCH_BASE_SCALE * breath)


class WigwamAtmosphereLayer extends Node2D:
	## Ambient drifting sanctuary fireflies, skylight star twinkles, and hanging lantern halos.
	var clock: float = 0.0
	var _fireflies: Array[Dictionary] = []

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var seeds: Array[Vector4] = [
			Vector4(82.0, 128.0, 0.4, 1.0),
			Vector4(142.0, 212.0, 1.8, 0.0),
			Vector4(206.0, 118.0, 2.7, 2.0),
			Vector4(334.0, 124.0, 0.9, 1.0),
			Vector4(392.0, 232.0, 3.5, 0.0),
			Vector4(472.0, 134.0, 4.2, 2.0),
			Vector4(270.0, 246.0, 5.1, 1.0),
			Vector4(124.0, 276.0, 2.1, 0.0),
			Vector4(420.0, 278.0, 4.9, 1.0),
		]
		var palette: Array[Color] = [
			Color("#84FFF0"),
			Color("#FFE88A"),
			Color("#DFBFFF"),
		]
		for s: Vector4 in seeds:
			_fireflies.append({
				"base": Vector2(s.x, s.y),
				"phase": s.z,
				"col": palette[int(s.w) % palette.size()],
			})

	func _draw() -> void:
		# Soft warm glows on the hanging firefly glass jars along the curved wigwam beams
		var flick: float = 0.88 + 0.12 * sin(clock * 4.4)
		for pt: Vector2 in [Vector2(138.0, 74.0), Vector2(228.0, 62.0), Vector2(312.0, 62.0), Vector2(402.0, 74.0)]:
			draw_circle(pt, 13.0 * flick, Color(1.0, 0.88, 0.44, 0.14))
			draw_circle(pt, 5.5 * flick, Color(1.0, 0.96, 0.76, 0.22))

		# Drifting sanctuary fireflies
		for ff: Dictionary in _fireflies:
			var base: Vector2 = ff.get("base", Vector2.ZERO) as Vector2
			var ph: float = float(ff.get("phase", 0.0))
			var col: Color = ff.get("col", Color("#FFE88A")) as Color
			var pos := base + Vector2(
				sin(clock * 0.95 + ph) * 10.0,
				cos(clock * 1.25 + ph * 1.4) * 7.0
			)
			var glow_a: float = 0.25 + 0.70 * pow(0.5 + 0.5 * sin(clock * 2.9 + ph * 2.0), 2.0)
			draw_circle(pos, 3.6, Color(col.r, col.g, col.b, glow_a * 0.24))
			draw_rect(Rect2(floorf(pos.x), floorf(pos.y), 2.0, 2.0), Color(col.r, col.g, col.b, glow_a))


class WigwamZoneInteractable extends Node2D:
	var owner_scene: Node2D
	var target_tab: String = "spirits"
	var prompt_label: String = "Чай духов и гадание [E]"
	var radius_px: float = 42.0
	var prompt_offset: Vector2 = Vector2(0.0, -34.0)

	func _ready() -> void:
		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = radius_px
		col.shape = shape
		area.add_child(col)
		add_child(area)

	func get_prompt() -> String:
		return prompt_label

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.6, global_position)
		if owner_scene != null:
			var burst_col: Color = Color(0.56, 1.0, 0.70, 0.95) if target_tab == "witch" else Color(0.58, 0.96, 0.94, 0.95)
			if owner_scene.has_method("spawn_sanctuary_burst"):
				owner_scene.call("spawn_sanctuary_burst", global_position + Vector2(0.0, -14.0), burst_col)
			if owner_scene.has_method("open_spirit_witch_modal"):
				owner_scene.call("open_spirit_witch_modal", target_tab)


class WigwamExitInteractable extends Node2D:
	var owner_scene: Node2D
	var prompt_offset: Vector2 = Vector2(0.0, -24.0)

	func _ready() -> void:
		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 28.0
		col.shape = shape
		area.add_child(col)
		add_child(area)

	func get_prompt() -> String:
		return "Выйти в Попухово [E]"

	func interact(_p: Node) -> void:
		if owner_scene != null and owner_scene.has_method("request_exit_to_village"):
			owner_scene.call("request_exit_to_village")


# ==============================================================================
# LIFECYCLE & PUBLIC API
# ==============================================================================

func setup_wigwam(p_return_pos: Vector2 = Vector2.ZERO) -> void:
	if p_return_pos != Vector2.ZERO:
		return_world_pos = p_return_pos
	if is_inside_tree():
		AudioSystem.set_zone("spirit_wigwam")
		_refresh_header_badge()


func get_return_pos() -> Vector2:
	return return_world_pos


func open_spirit_witch_modal(tab_id: String = "spirits") -> void:
	var clean_tab: String = "witch" if tab_id == "witch" else "spirits"
	modal_requested.emit(clean_tab)

	var modals: Array[Node] = get_tree().get_nodes_in_group("spirit_witch_modal")
	for m: Node in modals:
		if is_instance_valid(m) and m.has_method("open_modal"):
			m.call("open_modal", clean_tab)
			return

	# Standalone fallback if no SpiritWitchModal is mounted yet in the scene tree
	if _fallback_modal == null or not is_instance_valid(_fallback_modal):
		var m_script: Script = load(MODAL_SCRIPT_PATH) as Script
		if m_script != null:
			var inst: Variant = m_script.new()
			if inst is CanvasLayer:
				_fallback_modal = inst as CanvasLayer
				add_child(_fallback_modal)
	if _fallback_modal != null and _fallback_modal.has_method("open_modal"):
		_fallback_modal.call("open_modal", clean_tab)


func request_exit_to_village() -> void:
	if _exiting:
		return
	_exiting = true
	EventBus.interact_prompt_changed.emit("")
	if _floating_prompt_pill != null:
		_floating_prompt_pill.visible = false
	AudioSystem.play_ui_click()
	AudioSystem.set_zone("village")
	EventBus.wigwam_exit_requested.emit()


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	AudioSystem.set_zone("spirit_wigwam")
	EventBus.zone_changed.emit("spirit_wigwam")

	var surround := WigwamSurroundBackdrop.new()
	surround.name = "WigwamSurround"
	surround.z_index = -30
	add_child(surround)

	var bg_sprite := Sprite2D.new()
	bg_sprite.name = "WigwamBackground"
	var bg_tex: Texture2D = load_texture_safe(PATH_WIGWAM_BG)
	bg_sprite.texture = bg_tex
	bg_sprite.centered = false
	bg_sprite.position = Vector2.ZERO
	if bg_tex != null and bg_tex.get_width() > 0 and bg_tex.get_height() > 0:
		bg_sprite.scale = Vector2(ROOM_W / float(bg_tex.get_width()), ROOM_H / float(bg_tex.get_height()))
	bg_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	bg_sprite.z_index = -20
	add_child(bg_sprite)

	# Foreground wooden archway lintel & pillars so the Popushok genuinely walks UNDERNEATH the arch!
	var arch_tex: Texture2D = load_texture_safe(PATH_WIGWAM_ARCH_FG)
	if arch_tex != null:
		var arch_fg := Sprite2D.new()
		arch_fg.name = "WigwamArchForeground"
		arch_fg.texture = arch_tex
		arch_fg.centered = false
		arch_fg.position = Vector2(205.0, 240.0)
		arch_fg.scale = Vector2(0.5, 0.5)
		arch_fg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		arch_fg.z_index = 8
		add_child(arch_fg)

	_ysort = Node2D.new()
	_ysort.name = "WigwamYSort"
	_ysort.y_sort_enabled = true
	add_child(_ysort)

	_atmosphere = WigwamAtmosphereLayer.new()
	_atmosphere.name = "WigwamAtmosphere"
	_atmosphere.z_index = 12
	add_child(_atmosphere)

	_build_room_collisions()
	_build_sanctuary_elements()
	_build_interact_zones()
	_build_header_and_prompt_pills()
	_spawn_player_and_camera()

	var overlay: ColorRect = get_tree().root.get_node_or_null("Main/LightingLayer/LightingOverlay") as ColorRect
	if overlay != null:
		_light_mat = overlay.material as ShaderMaterial

	EventBus.ui_modal_changed.connect(_on_modal_changed)
	EventBus.zoom_delta_requested.connect(_on_zoom_delta)
	EventBus.canon_expansion_updated.connect(_refresh_header_badge)
	EventBus.game_loaded.connect(_refresh_header_badge)

	_refresh_header_badge()
	_update_lighting()
	EventBus.toast_message.emit("✦ Добро пожаловать в Вигвам Добрых Духов!")


func _exit_tree() -> void:
	if AudioSystem.get_current_zone() == "interior":
		AudioSystem.set_zone("village")
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.disconnect(_on_viewport_size_changed)
	if EventBus.ui_modal_changed.is_connected(_on_modal_changed):
		EventBus.ui_modal_changed.disconnect(_on_modal_changed)
	if EventBus.zoom_delta_requested.is_connected(_on_zoom_delta):
		EventBus.zoom_delta_requested.disconnect(_on_zoom_delta)
	if EventBus.canon_expansion_updated.is_connected(_refresh_header_badge):
		EventBus.canon_expansion_updated.disconnect(_refresh_header_badge)
	if EventBus.game_loaded.is_connected(_refresh_header_badge):
		EventBus.game_loaded.disconnect(_refresh_header_badge)


# ==============================================================================
# SCENE CONSTRUCTION
# ==============================================================================

func _build_room_collisions() -> void:
	# Boundary walls enclosing walkable x: 24..516, y: 82..318 with south exit doorway
	# centered at Vector2(270, 314) (open span x: 236..304).
	var bounds := StaticBody2D.new()
	bounds.name = "WigwamBounds"
	bounds.collision_layer = 9
	bounds.collision_mask = 0
	add_child(bounds)

	var wall_rects: Array[Rect2] = [
		Rect2(0.0, 0.0, ROOM_W, 82.0),           # North wall (y <= 82)
		Rect2(0.0, 82.0, 24.0, ROOM_H - 82.0),   # West wall (x <= 24)
		Rect2(516.0, 82.0, 24.0, ROOM_H - 82.0), # East wall (x >= 516)
		Rect2(24.0, 318.0, 212.0, 22.0),         # South-West wall (x: 24..236)
		Rect2(304.0, 318.0, 212.0, 22.0),        # South-East wall (x: 304..516)
		Rect2(216.0, 286.0, 18.0, 44.0),         # Left carved wooden doorway pillar
		Rect2(306.0, 286.0, 18.0, 44.0),         # Right carved wooden doorway pillar
		Rect2(236.0, 326.0, 68.0, 14.0),         # South doorway outer stopper behind auto-exit
		# Compact sanctuary furniture footprints so Popushok walks smoothly around them
		Rect2(86.0, 158.0, 36.0, 22.0),          # West Firefly Tea Table
		Rect2(252.0, 166.0, 36.0, 28.0),         # Central Spirit Tea Hearth
		Rect2(416.0, 154.0, 42.0, 26.0),         # East Alchemy Desk & Cauldron
	]
	for r: Rect2 in wall_rects:
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = r.size
		col.shape = sh
		col.position = r.position + r.size * 0.5
		bounds.add_child(col)


func _build_sanctuary_elements() -> void:
	# 1. Central Hearth firelight & floating golden tea-steam rings
	_hearth_fx = HearthAndSteamFx.new()
	_hearth_fx.name = "CentralHearthFx"
	_hearth_fx.position = HEARTH_INTERACT_POS
	_ysort.add_child(_hearth_fx)

	# 2. Three floating translucent Good Spirits orbiting gently above the central Tea Hearth
	_spirits_orbit = GoodSpiritsSanctuary.new()
	_spirits_orbit.name = "GoodSpiritsOrbit"
	_spirits_orbit.position = HEARTH_SPIRIT_CENTER
	add_child(_spirits_orbit)

	# 3. West Alcove Firefly Tea Table warm glow & rising steam rings
	_tea_table_fx = TeaTableFx.new()
	_tea_table_fx.name = "WestTeaTableFx"
	_tea_table_fx.position = WEST_TEA_POS
	_ysort.add_child(_tea_table_fx)

	# Subtle nameplate over the West Tea Table
	var tea_plate := PanelContainer.new()
	tea_plate.name = "TeaTablePlate"
	tea_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tea_plate.z_index = 8
	tea_plate.scale = Vector2(0.44, 0.44)
	var tsb := StyleBoxFlat.new()
	tsb.bg_color = Color(0.18, 0.12, 0.14, 0.90)
	tsb.border_color = Color("#E8C468")
	tsb.set_border_width_all(2)
	tsb.set_corner_radius_all(5)
	tsb.content_margin_left = 9
	tsb.content_margin_right = 9
	tsb.content_margin_top = 2
	tsb.content_margin_bottom = 2
	tea_plate.add_theme_stylebox_override("panel", tsb)
	var tlbl: Label = PopuhovoTheme.make_label(
		"Светлячковый чай",
		13,
		Color("#FFF4D4"),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	tlbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tea_plate.add_child(tlbl)
	add_child(tea_plate)
	var tsz: Vector2 = tea_plate.get_combined_minimum_size()
	tea_plate.size = tsz
	tea_plate.position = Vector2(WEST_TEA_POS.x - tsz.x * 0.22, WEST_TEA_POS.y - 42.0)

	# 4. Swamp Witch cheerfully standing beside her bubbling emerald cauldron in East Alcove
	_witch_figure = SwampWitchFigure.new()
	_witch_figure.name = "SwampWitchNpc"
	_witch_figure.witch_texture = load_texture_safe(PATH_WITCH_NPC)
	_witch_figure.position = EAST_WITCH_POS
	_ysort.add_child(_witch_figure)


func _build_interact_zones() -> void:
	_tea_interact = WigwamZoneInteractable.new()
	_tea_interact.name = "WestTeaInteractZone"
	_tea_interact.owner_scene = self
	_tea_interact.target_tab = "spirits"
	_tea_interact.prompt_label = "Чай духов и гадание [E]"
	_tea_interact.radius_px = 46.0
	_tea_interact.prompt_offset = Vector2(0.0, -52.0)
	_tea_interact.position = WEST_TEA_POS
	add_child(_tea_interact)

	_hearth_interact = WigwamZoneInteractable.new()
	_hearth_interact.name = "CentralHearthInteractZone"
	_hearth_interact.owner_scene = self
	_hearth_interact.target_tab = "spirits"
	_hearth_interact.prompt_label = "Чай духов и гадание [E]"
	_hearth_interact.radius_px = 50.0
	_hearth_interact.prompt_offset = Vector2(0.0, -56.0)
	_hearth_interact.position = HEARTH_INTERACT_POS
	add_child(_hearth_interact)

	_witch_interact = WigwamZoneInteractable.new()
	_witch_interact.name = "SwampWitchInteractZone"
	_witch_interact.owner_scene = self
	_witch_interact.target_tab = "witch"
	_witch_interact.prompt_label = "Котёл Болотной ведьмы [E]"
	_witch_interact.radius_px = 52.0
	_witch_interact.prompt_offset = Vector2(6.0, -64.0)
	_witch_interact.position = EAST_WITCH_POS
	add_child(_witch_interact)

	_exit_interact = WigwamExitInteractable.new()
	_exit_interact.name = "WigwamExitZone"
	_exit_interact.owner_scene = self
	_exit_interact.prompt_offset = Vector2(0.0, -24.0)
	_exit_interact.position = EXIT_DOOR_POS
	add_child(_exit_interact)


func _build_header_and_prompt_pills() -> void:
	# Cozy top sanctuary title & live blessing pill mounted below the starry skylight
	_header_pill = PanelContainer.new()
	_header_pill.name = "WigwamHeaderPill"
	_header_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_header_pill.z_index = 14
	_header_pill.scale = Vector2(0.48, 0.48)
	var hsb := StyleBoxFlat.new()
	hsb.bg_color = Color(0.14, 0.10, 0.19, 0.90)
	hsb.border_color = Color("#E6C062")
	hsb.set_border_width_all(2)
	hsb.set_corner_radius_all(7)
	hsb.content_margin_left = 10
	hsb.content_margin_right = 10
	hsb.content_margin_top = 3
	hsb.content_margin_bottom = 3
	_header_pill.add_theme_stylebox_override("panel", hsb)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 6)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_header_pill.add_child(hbox)

	var ico := TextureRect.new()
	ico.texture = load_texture_safe(PATH_TEA_ICON)
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.custom_minimum_size = Vector2(18.0, 18.0)
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(ico)

	var htitle: Label = PopuhovoTheme.make_label(
		"Вигвам Добрых Духов",
		15,
		Color("#FFF5DA"),
		HORIZONTAL_ALIGNMENT_LEFT,
		true,
		false
	)
	htitle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(htitle)

	_header_status_lbl = PopuhovoTheme.make_label(
		"· Чай и пророчества",
		14,
		Color("#8EF5EA"),
		HORIZONTAL_ALIGNMENT_RIGHT,
		false,
		true
	)
	_header_status_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(_header_status_lbl)

	add_child(_header_pill)
	_recenter_header_pill()

	# Clean floating in-world [E] prompt pill positioned smoothly above the active zone
	_floating_prompt_pill = PanelContainer.new()
	_floating_prompt_pill.name = "FloatingPromptPill"
	_floating_prompt_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_floating_prompt_pill.visible = false
	_floating_prompt_pill.z_index = 18
	_floating_prompt_pill.scale = Vector2(0.48, 0.48)
	var psb := StyleBoxFlat.new()
	psb.bg_color = Color(0.16, 0.09, 0.07, 0.94)
	psb.border_color = Color("#F5CE62")
	psb.set_border_width_all(2)
	psb.set_corner_radius_all(7)
	psb.content_margin_left = 11
	psb.content_margin_right = 11
	psb.content_margin_top = 4
	psb.content_margin_bottom = 4
	_floating_prompt_pill.add_theme_stylebox_override("panel", psb)

	_floating_prompt_lbl = PopuhovoTheme.make_label(
		"",
		14,
		Color("#FFF7DF"),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	_floating_prompt_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_floating_prompt_pill.add_child(_floating_prompt_lbl)
	add_child(_floating_prompt_pill)


func _recenter_header_pill() -> void:
	if _header_pill == null:
		return
	var psz: Vector2 = _header_pill.get_combined_minimum_size()
	_header_pill.size = psz
	_header_pill.position = Vector2(ROOM_W * 0.5 - psz.x * 0.24, 54.0)


func _refresh_header_badge() -> void:
	if _header_status_lbl == null:
		return
	if FluffSystem.has_spirit_blessing():
		var b_name: String = str(BLESSING_SHORT_NAMES.get(FluffSystem.spirit_blessing_id, "Благословение"))
		_header_status_lbl.text = "· ✦ %s" % b_name
		_header_status_lbl.add_theme_color_override("font_color", Color("#FFE57F"))
	else:
		_header_status_lbl.text = "· Чаепитий: %d" % FluffSystem.wigwam_tea_count
		_header_status_lbl.add_theme_color_override("font_color", Color("#8EF5EA"))
	_recenter_header_pill()


func _spawn_player_and_camera() -> void:
	var p_script: Script = load(PLAYER_SCRIPT_PATH) as Script
	if p_script != null:
		var p_inst: Variant = p_script.new()
		if p_inst is PlayerPopushok:
			player = p_inst as PlayerPopushok
	if player == null:
		player = PlayerPopushok.new()
	player.name = "WigwamPlayerPopushok"
	player.indoor_mode = true
	player.position = PLAYER_SPAWN_POS
	_ysort.add_child(player)

	_cam = Camera2D.new()
	_cam.name = "WigwamCamera"
	_cam.position = Vector2(ROOM_W * 0.5, ROOM_H * 0.5)
	_cam.limit_left = 0
	_cam.limit_top = 0
	_cam.limit_right = int(ROOM_W)
	_cam.limit_bottom = int(ROOM_H)
	_cam.position_smoothing_enabled = false
	_cam.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	add_child(_cam)
	_cam.make_current()
	_apply_zoom(_zoom_level)
	_update_camera_position(1.0)
	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.connect(_on_viewport_size_changed)


# ==============================================================================
# CAMERA, INPUT, FLOATING PROMPT, AUTO-EXIT & LIGHTING
# ==============================================================================

func _on_modal_changed(is_blocking: bool) -> void:
	_ui_locked = is_blocking
	if _ui_locked and _floating_prompt_pill != null:
		_floating_prompt_pill.visible = false


func _on_zoom_delta(delta_val: float) -> void:
	_apply_zoom(_zoom_level + delta_val)


func _on_viewport_size_changed() -> void:
	_apply_zoom(_zoom_level)


func _apply_zoom(target_zoom: float) -> void:
	if _cam == null:
		return
	var vp_size: Vector2 = get_viewport_rect().size
	var min_z: float = 1.8
	if vp_size.x > 0.0 and vp_size.y > 0.0:
		min_z = maxf(1.8, maxf(vp_size.x / ROOM_W, vp_size.y / ROOM_H))
	var max_z: float = maxf(3.6, min_z)
	_zoom_level = clampf(target_zoom, min_z, max_z)
	_cam.zoom = Vector2(_zoom_level, _zoom_level)
	_update_camera_position(1.0)


func _update_camera_position(lerp_weight: float) -> void:
	if _cam == null:
		return
	var vp_size: Vector2 = get_viewport_rect().size
	var half_w: float = (vp_size.x * 0.5) / maxf(0.5, _zoom_level)
	var half_h: float = (vp_size.y * 0.5) / maxf(0.5, _zoom_level)
	var target: Vector2 = player.global_position if (player != null and is_instance_valid(player)) else Vector2(ROOM_W * 0.5, ROOM_H * 0.5)

	var cx: float = ROOM_W * 0.5
	if half_w < ROOM_W * 0.5:
		cx = clampf(target.x, half_w, ROOM_W - half_w)

	var cy: float = ROOM_H * 0.5
	if half_h < ROOM_H * 0.5:
		cy = clampf(target.y, half_h, ROOM_H - half_h)

	var goal := Vector2(cx, cy)
	if lerp_weight >= 0.99:
		_cam.position = goal
	else:
		_cam.position = _cam.position.lerp(goal, lerp_weight)


func _unhandled_input(event: InputEvent) -> void:
	if _ui_locked:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				_apply_zoom(_zoom_level + 0.16)
			elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_apply_zoom(_zoom_level - 0.16)
			elif mb.button_index == MOUSE_BUTTON_LEFT:
				var world_pos: Vector2 = get_global_mouse_position()
				if _try_click_interact(world_pos):
					get_viewport().set_input_as_handled()
	elif event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_EQUAL or ke.keycode == KEY_KP_ADD:
				_apply_zoom(_zoom_level + 0.16)
			elif ke.keycode == KEY_MINUS or ke.keycode == KEY_KP_SUBTRACT:
				_apply_zoom(_zoom_level - 0.16)


func _try_click_interact(world_pos: Vector2) -> bool:
	# West Tea Table
	if Rect2(56.0, 128.0, 96.0, 84.0).has_point(world_pos):
		if _tea_interact != null:
			_tea_interact.interact(player)
		return true
	# Central Spirit Tea Hearth
	if Rect2(224.0, 132.0, 92.0, 86.0).has_point(world_pos):
		if _hearth_interact != null:
			_hearth_interact.interact(player)
		return true
	# East Swamp Witch & Bubbling Cauldron
	if Rect2(388.0, 126.0, 102.0, 88.0).has_point(world_pos):
		if _witch_interact != null:
			_witch_interact.interact(player)
		return true
	# South Exit Carpet
	if Rect2(236.0, 294.0, 68.0, 42.0).has_point(world_pos):
		request_exit_to_village()
		return true
	return false


func spawn_sanctuary_burst(pos: Vector2, col: Color) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.one_shot = true
	p.explosiveness = 0.86
	p.amount = 14
	p.lifetime = 0.72
	p.direction = Vector2.UP
	p.spread = 160.0
	p.initial_velocity_min = 12.0
	p.initial_velocity_max = 30.0
	p.gravity = Vector2(0.0, 10.0)
	p.scale_amount_min = 1.1
	p.scale_amount_max = 2.2
	p.color = col
	SparkleFx.style(p, "star")
	p.z_index = 20
	add_child(p)
	p.emitting = true
	var t := Timer.new()
	t.one_shot = true
	t.wait_time = 0.95
	p.add_child(t)
	t.timeout.connect(p.queue_free)
	t.start()


func _physics_process(_delta: float) -> void:
	if _exiting or _ui_locked or player == null or not is_instance_valid(player):
		return
	# Auto-exit when walking past y > 316 between x = 236..304 (South Exit Doorway)
	if player.position.y > 316.0 and player.position.x >= 236.0 and player.position.x <= 304.0:
		request_exit_to_village()


func _process(delta: float) -> void:
	_clock += delta
	if _atmosphere != null:
		_atmosphere.clock = _clock
		_atmosphere.queue_redraw()
	_update_camera_position(minf(1.0, delta * 9.0))
	_update_floating_prompt_pill()
	_update_lighting()


func _update_floating_prompt_pill() -> void:
	if _floating_prompt_pill == null or _floating_prompt_lbl == null:
		return
	if _ui_locked or _exiting or player == null or not is_instance_valid(player):
		_floating_prompt_pill.visible = false
		return

	var zones: Array[Node2D] = [_tea_interact, _hearth_interact, _witch_interact, _exit_interact]
	var best_zone: Node2D = null
	var best_dist: float = INF
	for z: Node2D in zones:
		if z == null or not is_instance_valid(z):
			continue
		var z_rad: float = 44.0
		if z is WigwamZoneInteractable:
			z_rad = (z as WigwamZoneInteractable).radius_px + 6.0
		elif z is WigwamExitInteractable:
			z_rad = 32.0
		var d: float = player.position.distance_to(z.position)
		if d <= z_rad and d < best_dist:
			best_dist = d
			best_zone = z

	if best_zone == null:
		_floating_prompt_pill.visible = false
		return

	var prompt_txt: String = str(best_zone.call("get_prompt")) if best_zone.has_method("get_prompt") else ""
	if prompt_txt.is_empty():
		_floating_prompt_pill.visible = false
		return

	_floating_prompt_lbl.text = prompt_txt
	_floating_prompt_pill.visible = true
	var psz: Vector2 = _floating_prompt_pill.get_combined_minimum_size()
	_floating_prompt_pill.size = psz
	var off: Vector2 = Vector2(0.0, -44.0)
	if best_zone is WigwamZoneInteractable:
		off = (best_zone as WigwamZoneInteractable).prompt_offset
	elif best_zone is WigwamExitInteractable:
		off = (best_zone as WigwamExitInteractable).prompt_offset
	var bob_y: float = sin(_clock * 4.2) * 1.8
	var px: float = clampf(best_zone.position.x + off.x - psz.x * 0.24, 8.0, ROOM_W - psz.x * 0.48 - 8.0)
	var py: float = clampf(best_zone.position.y + off.y + bob_y, 68.0, ROOM_H - 22.0)
	_floating_prompt_pill.position = Vector2(px, py)


func _world_to_virtual(world_pos: Vector2) -> Vector2:
	var vp: Vector2 = get_viewport().get_canvas_transform() * world_pos
	return vp / maxf(0.5, _zoom_level)


func _update_lighting() -> void:
	if _light_mat == null:
		return
	var is_night: bool = TimeSystem.is_night()
	var night_mix: float = 0.22 if is_night else 0.08
	var virtual_res: Vector2 = get_viewport_rect().size / maxf(0.5, _zoom_level)
	_light_mat.set_shader_parameter("u_virtual_res", virtual_res)
	_light_mat.set_shader_parameter("u_night_mix", night_mix)
	_light_mat.set_shader_parameter("u_dusk_mix", 0.0)
	_light_mat.set_shader_parameter("u_wipe_progress", 0.0)

	var flick: float = 0.93 + 0.07 * sin(_clock * 5.1)
	var lights: Array[Array] = [
		[HEARTH_INTERACT_POS, 142.0, 0.96 * flick, Vector4(0.76, 0.96, 0.92, 1.0)],
		[HEARTH_SPIRIT_CENTER, 98.0, 0.86, Vector4(1.0, 0.90, 0.64, 1.0)],
		[WEST_TEA_POS, 108.0, 0.92 * flick, Vector4(1.0, 0.86, 0.50, 1.0)],
		[EAST_WITCH_POS, 112.0, 0.94 * flick, Vector4(0.48, 0.98, 0.64, 1.0)],
		[Vector2(152.0, 54.0), 74.0, 0.80, Vector4(0.54, 0.96, 0.94, 1.0)],
		[Vector2(388.0, 54.0), 74.0, 0.80, Vector4(0.54, 0.96, 0.94, 1.0)],
		[Vector2(44.0, 92.0), 70.0, 0.82 * flick, Vector4(1.0, 0.84, 0.46, 1.0)],
		[Vector2(496.0, 92.0), 70.0, 0.82 * flick, Vector4(1.0, 0.84, 0.46, 1.0)],
		[Vector2(270.0, 34.0), 110.0, 0.78, Vector4(0.66, 0.82, 1.0, 1.0)],
		[EXIT_DOORWAY_POS, 82.0, 0.72, Vector4(1.0, 0.88, 0.62, 1.0)],
	]

	var pos_rad: Array[Vector4] = []
	var cols: Array[Vector4] = []
	for i in range(MAX_LIGHTS):
		if i < lights.size():
			var item: Array = lights[i]
			var vp: Vector2 = _world_to_virtual(item[0] as Vector2)
			pos_rad.append(Vector4(vp.x, vp.y, float(item[1]), float(item[2])))
			cols.append(item[3] as Vector4)
		else:
			pos_rad.append(Vector4.ZERO)
			cols.append(Vector4.ZERO)

	_light_mat.set_shader_parameter("u_light_count", lights.size())
	_light_mat.set_shader_parameter("u_light_pos_rad", pos_rad)
	_light_mat.set_shader_parameter("u_light_col", cols)
