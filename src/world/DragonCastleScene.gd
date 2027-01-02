class_name DragonCastleScene
extends Node2D

## Grand Dragon Castle Hall & snowy Moonlit East Balcony
## ("Замок Дракона · Дворец Ларна и Оци"), unlocked in Chapter VI.

const MAP_W := 640.0
const MAP_H := 440.0
const MAX_LIGHTS := 32
const CHANDELIER_BASE_X := 276.0

const ARCH_TEX := "res://assets/original/buildings/dragon_castle_arch.png"
const INTERIOR_DIR := "res://assets/original/interior/"
const HALL_BG_TEX := INTERIOR_DIR + "dragon_castle_hall_bg.png"

const LARN_OTSI_CASTLE_VIGNETTES: Array[Dictionary] = [
	{
		"emote_larn": "tea",
		"emote_otsi": "pie",
		"line_larn": "Оци, твой ягодный пирог снова заглушил запах старых свитков в зале.",
		"line_otsi": "Это комплимент, Ларн! Бросай перо — чай уже заварился!",
		"state_larn": "chronicle_read",
		"state_otsi": "pie_bake",
	},
	{
		"emote_larn": "snowflake",
		"emote_otsi": "star",
		"line_larn": "Я вписал наш сегодняшний вечер в морозную летопись Замка.",
		"line_otsi": "Надеюсь, ты упомянул там мой лучший пирог и шелковую косу!",
		"state_larn": "magic_frost",
		"state_otsi": "braid_flourish",
	},
	{
		"emote_larn": "tea",
		"emote_otsi": "tea",
		"line_larn": "Не поджигай косой занавески, Оци… но спасибо за тепло в этих стенах.",
		"line_otsi": "Хе-хе, мой ворчливый отчим! Ради твоей улыбки я готов печь пироги хоть до скончания веков!",
		"state_larn": "greet",
		"state_otsi": "greet",
	},
	{
		"emote_larn": "pie",
		"emote_otsi": "star",
		"line_larn": "Признаю… с ледяной земляникой этот пирог вышел поистине королевским.",
		"line_otsi": "Слышали?! Сам хранитель вечности похвалил мою выпечку!",
		"state_larn": "greet",
		"state_otsi": "pie_bake",
	},
	{
		"emote_larn": "snowflake",
		"emote_otsi": "sparkle",
		"line_larn": "У камина тихо, кристалл сияет… мне нравится, когда у нас гости.",
		"line_otsi": "И мне! Приходи чаще, Уголёк — под люстрой всегда веселее вдвоём!",
		"state_larn": "chronicle_read",
		"state_otsi": "braid_flourish",
	},
]

var player: PlayerPopushok
var _cam: Camera2D
var _zoom_level: float = 2.05
var _ysort: Node2D
var _light_mat: ShaderMaterial
var _clock: float = 0.0
var _ui_locked: bool = false

var _static_lights_pr: Array[Vector4] = []
var _static_lights_col: Array[Vector4] = []
var _static_lights_flicker: Array[bool] = []
var _shadow_entries: Array[Vector3] = []

var _chandelier_pivot: Node2D
var _twinkle_layer: StarTwinkleLayer
var _mirror_stand: OtsiMirrorStand
var _trepuhokos_table: TrepuhokosTable
var _frost_pedestal: FrostArtifactPedestal
var _larn_npc: LarnNpc
var _otsi_npc: OtsiNpc
var _pair_vignette_cd: float = 9.5
var _pair_vignette_idx: int = 0
var _edge_hint_panel: PanelContainer
var _edge_hint_label: Label


class CastleArchitectureLayer extends Node2D:
	func _draw() -> void:
		# Outer starry-void fallback fill for wide viewports beyond [0..640, 0..440]
		draw_rect(Rect2(-320.0, -240.0, MAP_W + 640.0, MAP_H + 480.0), Color("#141C31"))


class StarTwinkleLayer extends Node2D:
	var clock: float = 0.0

	func _draw() -> void:
		var spots := [
			# Upper-right starry night sky (x = 480..632, y = 8..118), clear of moon & stonework
			Vector2(492, 16), Vector2(526, 28), Vector2(556, 14), Vector2(504, 62),
			Vector2(538, 86), Vector2(494, 102), Vector2(564, 108), Vector2(622, 20),
			Vector2(628, 72), Vector2(616, 104),
			# East night sky alongside the moonlit balustrade (x = 610..634, y = 120..380)
			Vector2(624, 148), Vector2(632, 198), Vector2(620, 254), Vector2(630, 312),
			Vector2(622, 366),
		]
		for i in range(spots.size()):
			var a := 0.35 + 0.65 * (0.5 + 0.5 * sin(clock * (1.8 + float(i % 4) * 0.6) + float(i) * 1.9))
			var col := Color(0.90, 0.96, 1.0, a)
			draw_rect(Rect2(spots[i] - Vector2(1, 0), Vector2(3, 1)), col)
			draw_rect(Rect2(spots[i] - Vector2(0, 1), Vector2(1, 3)), col)


class CastleShadowLayer extends Node2D:
	var entries: Array[Vector3] = []

	func _draw() -> void:
		var col := Color(0.16, 0.08, 0.04, 0.30)
		for e: Vector3 in entries:
			var center := Vector2(e.x, e.y)
			var rx := e.z
			var ry := rx * 0.36
			var pts := PackedVector2Array()
			for i in range(16):
				var a := TAU * float(i) / 16.0
				pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
			draw_colored_polygon(pts, col)


class TravelBackArch extends Node2D:
	func _ready() -> void:
		var arch_tex: Texture2D = load(ARCH_TEX) as Texture2D
		var spr := Sprite2D.new()
		spr.texture = arch_tex
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -34.0)
		add_child(spr)

		# Foreground walk-under upper Gothic arch header (top ~42% height, z_index = 8)
		if arch_tex != null:
			var tw: float = float(arch_tex.get_width())
			var th: float = float(arch_tex.get_height())
			var header_h: float = roundf(th * 0.42)
			var header := Sprite2D.new()
			header.name = "ArchHeaderOverlay"
			header.texture = arch_tex
			header.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			header.centered = false
			header.region_enabled = true
			header.region_rect = Rect2(0.0, 0.0, tw, header_h)
			header.position = Vector2(-tw * 0.5, -34.0 - th * 0.5)
			header.z_as_relative = false
			header.z_index = 8
			add_child(header)

		# Twin side-pillar colliders leaving the central doorway wide open
		var pillars := StaticBody2D.new()
		pillars.name = "ArchPillarColliders"
		pillars.collision_layer = 1
		pillars.collision_mask = 0
		for px: float in [-29.0, 29.0]:
			var pcol := CollisionShape2D.new()
			var psh := RectangleShape2D.new()
			psh.size = Vector2(14.0, 14.0)
			pcol.shape = psh
			pcol.position = Vector2(px, -6.0)
			pillars.add_child(pcol)
		add_child(pillars)

		var glints := CPUParticles2D.new()
		glints.position = Vector2(0.0, -32.0)
		glints.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		glints.emission_sphere_radius = 22.0
		glints.amount = 10
		glints.lifetime = 2.0
		glints.gravity = Vector2(0.0, -5.0)
		glints.scale_amount_min = 1.0
		glints.scale_amount_max = 1.8
		glints.color = Color(1.0, 0.86, 0.48, 0.90)
		SparkleFx.style(glints, "sparkle")
		glints.emitting = true
		add_child(glints)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 28.0
		col.shape = shape
		col.position = Vector2(0.0, -6.0)
		area.add_child(col)
		add_child(area)

	func get_prompt() -> String:
		return DataRegistry.loc("PROMPT_TRAVEL_VILLAGE")

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.6, global_position)
		EventBus.travel_requested.emit("village", Vector2.ZERO)


class CastleHearth extends StaticBody2D:
	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(68.0, 22.0)
		col.shape = sh
		col.position = Vector2(0.0, -8.0)
		add_child(col)

		var spr := Sprite2D.new()
		spr.texture = load(INTERIOR_DIR + "prop_castle_hearth.png")
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -40.0)
		add_child(spr)

		var embers := CPUParticles2D.new()
		embers.position = Vector2(0.0, -18.0)
		embers.amount = 16
		embers.lifetime = 1.8
		embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		embers.emission_rect_extents = Vector2(16.0, 4.0)
		embers.gravity = Vector2(0.0, -16.0)
		embers.initial_velocity_min = 4.0
		embers.initial_velocity_max = 12.0
		embers.spread = 45.0
		embers.scale_amount_min = 1.2
		embers.scale_amount_max = 2.2
		SparkleFx.style(embers, "ember")
		var grad := Gradient.new()
		grad.set_color(0, Color(1.0, 0.90, 0.40, 0.95))
		grad.add_point(0.55, Color(1.0, 0.46, 0.16, 0.85))
		grad.set_color(grad.get_point_count() - 1, Color(0.75, 0.18, 0.12, 0.0))
		embers.color_ramp = grad
		embers.emitting = true
		add_child(embers)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 34.0
		acol.shape = ashape
		acol.position = Vector2(0.0, 6.0)
		area.add_child(acol)
		add_child(area)

	func get_prompt() -> String:
		return DataRegistry.loc("PROMPT_CASTLE_HEARTH")

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.7, global_position)
		FluffSystem.change_fluffiness(10)
		AudioSystem.play_celebrate_chord()
		EventBus.toast_message.emit("У драконьего очага тепло и уютно! (+10% Пушёность)")


class LarnLibraryShelf extends StaticBody2D:
	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(48.0, 18.0)
		col.shape = sh
		col.position = Vector2(0.0, -6.0)
		add_child(col)

		var spr := Sprite2D.new()
		spr.texture = load(INTERIOR_DIR + "prop_castle_bookshelf.png")
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -35.0)
		add_child(spr)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 28.0
		acol.shape = ashape
		acol.position = Vector2(0.0, 4.0)
		area.add_child(acol)
		add_child(area)

	func get_prompt() -> String:
		return DataRegistry.loc("PROMPT_CASTLE_LIBRARY")

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.55, global_position)
		EventBus.dragon_castle_requested.emit(3)


class TrepuhokosTable extends StaticBody2D:
	var _beacon: QuestBeacon

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(60.0, 22.0)
		col.shape = sh
		col.position = Vector2(0.0, -8.0)
		add_child(col)

		var spr := Sprite2D.new()
		spr.texture = load(INTERIOR_DIR + "prop_trepuhokos_table.png")
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -24.0)
		add_child(spr)

		_beacon = QuestBeacon.new()
		_beacon.label_text = "Трепухокос [E]"
		_beacon.hide_when_flag = "arc6_trepuhokos_done"
		_beacon.base_y = -60.0
		_beacon.fill_color = Color(1.0, 0.84, 0.42, 0.96)
		_beacon.glow_color = Color(1.0, 0.68, 0.28, 0.42)
		_beacon.label_color = Color(1.0, 0.94, 0.72)
		add_child(_beacon)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 34.0
		acol.shape = ashape
		acol.position = Vector2(0.0, -2.0)
		area.add_child(acol)
		add_child(area)

	func get_prompt() -> String:
		return DataRegistry.loc("PROMPT_CASTLE_VANITY")

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.55, global_position)
		EventBus.dragon_castle_requested.emit(1)


class OtsiMirrorStand extends StaticBody2D:
	var _beacon: QuestBeacon

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(28.0, 14.0)
		col.shape = sh
		col.position = Vector2(0.0, -5.0)
		add_child(col)

		var spr := Sprite2D.new()
		spr.texture = load(INTERIOR_DIR + "prop_otsi_mirror.png")
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -34.0)
		add_child(spr)

		var glint := CPUParticles2D.new()
		glint.position = Vector2(0.0, -40.0)
		glint.amount = 6
		glint.lifetime = 2.0
		glint.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		glint.emission_sphere_radius = 12.0
		glint.gravity = Vector2(0.0, -4.0)
		glint.scale_amount_min = 1.0
		glint.scale_amount_max = 1.7
		glint.color = Color(1.0, 0.88, 0.68, 0.90)
		SparkleFx.style(glint, "glint")
		glint.emitting = true
		add_child(glint)

		_beacon = QuestBeacon.new()
		_beacon.label_text = "Зеркальце Оци [E]"
		_beacon.hide_when_flag = "arc6_mirror_called"
		_beacon.base_y = -76.0
		_beacon.fill_color = Color(1.0, 0.72, 0.84, 0.96)
		_beacon.glow_color = Color(1.0, 0.86, 0.56, 0.42)
		_beacon.label_color = Color(1.0, 0.92, 0.95)
		add_child(_beacon)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 28.0
		acol.shape = ashape
		acol.position = Vector2(0.0, -4.0)
		area.add_child(acol)
		add_child(area)

	func get_prompt() -> String:
		return DataRegistry.loc("PROMPT_CASTLE_MIRROR")

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.55, global_position)
		EventBus.dragon_castle_requested.emit(1)


class VanityPuffTable extends StaticBody2D:
	var _burst: CPUParticles2D

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = 14.0
		col.shape = sh
		col.position = Vector2(0.0, -4.0)
		add_child(col)

		var spr := Sprite2D.new()
		spr.texture = load(INTERIOR_DIR + "prop_vanity_puff.png")
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -24.0)
		add_child(spr)

		_burst = CPUParticles2D.new()
		_burst.position = Vector2(0.0, -28.0)
		_burst.one_shot = true
		_burst.emitting = false
		_burst.explosiveness = 0.85
		_burst.amount = 18
		_burst.lifetime = 1.15
		_burst.gravity = Vector2(0.0, -12.0)
		_burst.initial_velocity_min = 14.0
		_burst.initial_velocity_max = 32.0
		_burst.spread = 180.0
		_burst.scale_amount_min = 1.5
		_burst.scale_amount_max = 2.6
		_burst.color = Color(1.0, 0.82, 0.90, 0.95)
		SparkleFx.style(_burst, "star")
		add_child(_burst)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 28.0
		acol.shape = ashape
		acol.position = Vector2(0.0, -4.0)
		area.add_child(acol)
		add_child(area)

	func get_prompt() -> String:
		return "[E] Потрогать пуховку Оци и варенье"

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.7, global_position)
		if _burst != null:
			_burst.restart()
		FluffSystem.change_fluffiness(10)
		AudioSystem.play_celebrate_chord()
		EventBus.toast_message.emit("Пуховка Оци и банка варенья! Пух-пух! (+10% Пушёность)")


class ChandelierCoffeeSpot extends Node2D:
	var _pulse: float = 0.0

	func _ready() -> void:
		z_index = -14
		var sparkles := CPUParticles2D.new()
		sparkles.amount = 10
		sparkles.lifetime = 1.8
		sparkles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		sparkles.emission_sphere_radius = 22.0
		sparkles.gravity = Vector2(0.0, -7.0)
		sparkles.scale_amount_min = 1.0
		sparkles.scale_amount_max = 1.8
		sparkles.color = Color(1.0, 0.88, 0.44, 0.86)
		SparkleFx.style(sparkles, "sparkle")
		sparkles.emitting = true
		add_child(sparkles)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 26.0
		col.shape = shape
		area.add_child(col)
		add_child(area)

	func _process(delta: float) -> void:
		_pulse += delta
		queue_redraw()

	func _draw() -> void:
		var pulse_r := 22.0 + sin(_pulse * 3.0) * 2.0
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.56))
		draw_circle(Vector2.ZERO, pulse_r + 4.0, Color(1.0, 0.86, 0.42, 0.08))
		draw_circle(Vector2.ZERO, pulse_r, Color(1.0, 0.88, 0.48, 0.12))
		draw_arc(Vector2.ZERO, pulse_r, 0.0, TAU, 28, Color(1.0, 0.90, 0.52, 0.58), 1.4)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func get_prompt() -> String:
		return "[E] Гонки под люстрой"

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.55, global_position)
		EventBus.dragon_castle_requested.emit(2)


class FrostArtifactPedestal extends StaticBody2D:
	var _burst: CPUParticles2D

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = 13.0
		col.shape = sh
		col.position = Vector2(0.0, -4.0)
		add_child(col)

		var spr := Sprite2D.new()
		spr.texture = load(INTERIOR_DIR + "prop_frost_artifact.png")
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -34.0)
		add_child(spr)

		var aura := CPUParticles2D.new()
		aura.position = Vector2(0.0, -54.0)
		aura.amount = 10
		aura.lifetime = 2.2
		aura.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		aura.emission_sphere_radius = 18.0
		aura.gravity = Vector2(0.0, -5.0)
		aura.scale_amount_min = 1.0
		aura.scale_amount_max = 1.9
		aura.color = Color(0.68, 0.92, 1.0, 0.90)
		SparkleFx.style(aura, "snowflake")
		aura.emitting = true
		add_child(aura)

		_burst = CPUParticles2D.new()
		_burst.position = Vector2(0.0, -54.0)
		_burst.one_shot = true
		_burst.emitting = false
		_burst.explosiveness = 0.88
		_burst.amount = 24
		_burst.lifetime = 1.3
		_burst.gravity = Vector2(0.0, -10.0)
		_burst.initial_velocity_min = 16.0
		_burst.initial_velocity_max = 42.0
		_burst.spread = 180.0
		_burst.scale_amount_min = 1.5
		_burst.scale_amount_max = 2.8
		_burst.color = Color(0.76, 0.96, 1.0, 0.96)
		SparkleFx.style(_burst, "snowflake")
		add_child(_burst)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 30.0
		acol.shape = ashape
		acol.position = Vector2(0.0, -4.0)
		area.add_child(acol)
		add_child(area)

	func get_prompt() -> String:
		return DataRegistry.loc("PROMPT_CASTLE_FROST")

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("sing", 0.9, global_position)
		if _burst != null:
			_burst.restart()
		FluffSystem.perform_frost_recharge()
		AudioSystem.play_celebrate_chord()


class CastleCandelabra extends StaticBody2D:
	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = 7.0
		col.shape = sh
		col.position = Vector2(0.0, -3.0)
		add_child(col)

		var spr := Sprite2D.new()
		spr.texture = load(INTERIOR_DIR + "prop_castle_candelabra.png")
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -26.0)
		add_child(spr)

		var sparks := CPUParticles2D.new()
		sparks.position = Vector2(0.0, -44.0)
		sparks.amount = 4
		sparks.lifetime = 1.3
		sparks.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		sparks.emission_rect_extents = Vector2(9.0, 2.0)
		sparks.gravity = Vector2(0.0, -10.0)
		sparks.scale_amount_min = 0.9
		sparks.scale_amount_max = 1.5
		sparks.color = Color(1.0, 0.86, 0.44, 0.88)
		SparkleFx.style(sparks, "ember")
		sparks.emitting = true
		add_child(sparks)


class CastleArmchair extends StaticBody2D:
	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(26.0, 16.0)
		col.shape = sh
		col.position = Vector2(0.0, -6.0)
		add_child(col)

		var spr := Sprite2D.new()
		spr.texture = load(INTERIOR_DIR + "prop_castle_chair.png")
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -24.0)
		add_child(spr)


class CastleLarnNpc extends LarnNpc:
	var _clue_beacon: QuestBeacon

	func _ready() -> void:
		super._ready()
		_clue_beacon = QuestBeacon.new()
		_clue_beacon.label_text = "Улики [E]"
		_clue_beacon.base_y = -82.0
		_clue_beacon.require_flag = "witness_aurora_done"
		_clue_beacon.hide_when_flag = "larn_cornelius_deduced"
		_clue_beacon.fill_color = Color(0.68, 0.92, 1.0, 0.96)
		_clue_beacon.glow_color = Color(1.0, 0.88, 0.44, 0.48)
		_clue_beacon.label_color = Color(0.88, 0.96, 1.0)
		add_child(_clue_beacon)

	func interact(p: Node = null) -> void:
		if (FluffSystem.has_arc_flag("witness_aurora_done") or FluffSystem.get_barrier_clues_found_count() >= 5) and not FluffSystem.has_arc_flag("larn_cornelius_deduced"):
			if p is Node2D:
				face_world_point((p as Node2D).global_position)
			play_pair_reaction("greet")
			if p != null and p.has_method("play_interaction_emote"):
				p.play_interaction_emote("greet", 0.85, global_position)
			AudioSystem.play_celebrate_chord()
			EventBus.dialogue_requested.emit("larn_cornelius_deduction", self)
			return
		super.interact(p)


func _ready() -> void:
	_build_architecture()
	_build_bounds()

	_ysort = Node2D.new()
	_ysort.y_sort_enabled = true
	add_child(_ysort)

	_spawn_castle_entities()
	_spawn_chandelier()
	_finalize_shadows()
	_spawn_player()
	_build_particles()
	_build_edge_hint_hud()

	var overlay := get_tree().root.get_node_or_null("Main/LightingLayer/LightingOverlay") as ColorRect
	if overlay != null:
		_light_mat = overlay.material as ShaderMaterial

	EventBus.ui_modal_changed.connect(_on_ui_modal_changed)
	EventBus.zoom_delta_requested.connect(_on_zoom_delta_requested)
	EventBus.time_updated.connect(_on_time_updated)

	_on_time_updated(TimeSystem.hour_48, TimeSystem.get_phase(), TimeSystem.is_night())
	_update_lighting_shader()
	FluffSystem.mark_arc_flag("arc6_visited")
	EventBus.toast_message.emit(DataRegistry.loc("ZONE_DRAGON_CASTLE"))


func _on_ui_modal_changed(is_blocking: bool) -> void:
	_ui_locked = is_blocking


func _on_zoom_delta_requested(delta: float) -> void:
	_apply_zoom(_zoom_level + delta)


func _exit_tree() -> void:
	if EventBus.ui_modal_changed.is_connected(_on_ui_modal_changed):
		EventBus.ui_modal_changed.disconnect(_on_ui_modal_changed)
	if EventBus.zoom_delta_requested.is_connected(_on_zoom_delta_requested):
		EventBus.zoom_delta_requested.disconnect(_on_zoom_delta_requested)
	if EventBus.time_updated.is_connected(_on_time_updated):
		EventBus.time_updated.disconnect(_on_time_updated)
	var vp := get_viewport()
	if vp != null and vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.disconnect(_on_viewport_size_changed)
	EventBus.interact_prompt_changed.emit("")


func _build_architecture() -> void:
	var arch_layer := CastleArchitectureLayer.new()
	arch_layer.name = "CastleArchitectureLayer"
	arch_layer.z_index = -26
	add_child(arch_layer)

	var hall_bg := Sprite2D.new()
	hall_bg.name = "CastleHallBackdrop"
	var hall_tex: Texture2D = load(HALL_BG_TEX)
	hall_bg.texture = hall_tex
	hall_bg.centered = false
	hall_bg.position = Vector2.ZERO
	if hall_tex != null:
		var sz: Vector2 = hall_tex.get_size()
		if sz.x > 0.0 and sz.y > 0.0:
			hall_bg.scale = Vector2(MAP_W / sz.x, MAP_H / sz.y)
	hall_bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	hall_bg.z_index = -25
	add_child(hall_bg)

	# Foreground walk-under Gothic stone arch header over East Balcony passage (x: 434..474, y: 162..246)
	if hall_tex != null:
		var arch_fg := Sprite2D.new()
		arch_fg.name = "EastBalconyArchHeaderOverlay"
		arch_fg.texture = hall_tex
		arch_fg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		arch_fg.centered = false
		arch_fg.region_enabled = true
		arch_fg.region_rect = Rect2(868.0, 324.0, 80.0, 168.0)
		arch_fg.position = Vector2(434.0, 162.0)
		arch_fg.scale = hall_bg.scale
		arch_fg.z_as_relative = false
		arch_fg.z_index = 8
		add_child(arch_fg)

	_twinkle_layer = StarTwinkleLayer.new()
	_twinkle_layer.name = "StarTwinkleLayer"
	_twinkle_layer.z_index = -24
	add_child(_twinkle_layer)

	var rug := Sprite2D.new()
	rug.name = "CastleRug"
	rug.texture = load(INTERIOR_DIR + "prop_castle_rug.png")
	rug.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rug.position = Vector2(240.0, 276.0)
	rug.z_index = -18
	add_child(rug)


func _build_bounds() -> void:
	# OuterWorldBounds matching 1280x880 bespoke Gothic Great Hall (x=42..438, y=166..394)
	# and Snowy Moonlit East Balcony (x=470..596, y=168..372).
	var outer := StaticBody2D.new()
	outer.name = "OuterWorldBounds"
	outer.collision_layer = 9
	outer.collision_mask = 0
	var outer_rects := [
		Rect2(-20.0, -20.0, 490.0, 186.0),             # hall north gothic wall -> y >= 166
		Rect2(470.0, -20.0, 190.0, 188.0),             # balcony north balustrade -> y >= 168
		Rect2(-20.0, 394.0, MAP_W + 40.0, 66.0),       # hall south wall -> y <= 394
		Rect2(470.0, 372.0, 170.0, 68.0),              # balcony south railing -> y <= 372
		Rect2(-20.0, -20.0, 62.0, MAP_H + 40.0),       # west wall -> x >= 42
		Rect2(596.0, -20.0, 64.0, MAP_H + 40.0),       # east balcony railing -> x <= 596
	]
	for r: Rect2 in outer_rects:
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = r.size
		col.shape = sh
		col.position = r.position + r.size * 0.5
		outer.add_child(col)
	add_child(outer)

	# East divider stone wall leaving wide open arched passage y in [242, 290]
	var east_wall := StaticBody2D.new()
	east_wall.name = "EastDividerWalls"
	east_wall.collision_layer = 1
	east_wall.collision_mask = 0
	for r: Rect2 in [
		Rect2(438.0, 0.0, 32.0, 242.0),
		Rect2(438.0, 290.0, 32.0, 150.0),
	]:
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = r.size
		col.shape = sh
		col.position = r.position + r.size * 0.5
		east_wall.add_child(col)
	add_child(east_wall)


func _spawn_castle_entities() -> void:
	# West Travel Back Arch right inside the west wall gothic opening (x=42, y=240..294)
	var arch := TravelBackArch.new()
	arch.name = "TravelBackArch"
	arch.position = Vector2(70.0, 266.0)
	_ysort.add_child(arch)
	_shadow_entries.append(Vector3(arch.position.x, arch.position.y + 1.0, 30.0))
	_add_static_light(arch.position + Vector2(0.0, -26.0), 112.0, 1.0, Vector4(1.0, 0.86, 0.50, 1.0), true)

	# North Dragon Hearth nestled into the central stone fireplace alcove (238, 166)
	var hearth := CastleHearth.new()
	hearth.name = "CastleHearth"
	hearth.position = Vector2(238.0, 174.0)
	_ysort.add_child(hearth)
	_shadow_entries.append(Vector3(hearth.position.x, hearth.position.y + 2.0, 32.0))
	_add_static_light(hearth.position + Vector2(0.0, -18.0), 148.0, 1.15, Vector4(1.0, 0.68, 0.30, 1.0), true)

	# Flanking Bookshelves beneath the twin crimson dragon tapestries
	for spec in [
		["LarnLibraryShelf_West", Vector2(158.0, 176.0)],
		["LarnLibraryShelf_East", Vector2(318.0, 176.0)],
	]:
		var shelf := LarnLibraryShelf.new()
		shelf.name = str(spec[0])
		shelf.position = spec[1]
		_ysort.add_child(shelf)
		_shadow_entries.append(Vector3(shelf.position.x, shelf.position.y + 2.0, 24.0))
		_add_static_light(shelf.position + Vector2(0.0, -18.0), 74.0, 0.72, Vector4(1.0, 0.82, 0.48, 1.0), false)

	# Standing Gothic floor candelabras & royal velvet armchair in non-blocking corners
	for cspec in [
		["CastleCandelabra_NW", Vector2(62.0, 186.0), 86.0, 0.82],
		["CastleCandelabra_NE", Vector2(384.0, 184.0), 86.0, 0.82],
		["CastleCandelabra_SE", Vector2(418.0, 374.0), 84.0, 0.78],
	]:
		var cand := CastleCandelabra.new()
		cand.name = str(cspec[0])
		cand.position = cspec[1]
		_ysort.add_child(cand)
		_shadow_entries.append(Vector3(cand.position.x, cand.position.y + 1.0, 10.0))
		_add_static_light(cand.position + Vector2(0.0, -38.0), float(cspec[2]), float(cspec[3]), Vector4(1.0, 0.78, 0.36, 1.0), true)

	var chair := CastleArmchair.new()
	chair.name = "CastleArmchair_SW"
	chair.position = Vector2(104.0, 354.0)
	_ysort.add_child(chair)
	_shadow_entries.append(Vector3(chair.position.x, chair.position.y + 2.0, 18.0))

	# Wall sconce lights matching the four Gothic wall sconces
	for sconce_pos: Vector2 in [
		Vector2(44.0, 122.0),
		Vector2(124.0, 114.0),
		Vector2(350.0, 114.0),
		Vector2(432.0, 122.0),
	]:
		_add_static_light(sconce_pos, 84.0, 0.82, Vector4(1.0, 0.78, 0.38, 1.0), true)

	# Warm amber stained-glass lancet window lights
	for win_pos: Vector2 in [
		Vector2(84.0, 102.0),
		Vector2(388.0, 102.0),
	]:
		_add_static_light(win_pos, 118.0, 0.90, Vector4(1.0, 0.80, 0.42, 1.0), false)

	# Chandelier Coffee Race floor spot
	var coffee_spot := ChandelierCoffeeSpot.new()
	coffee_spot.name = "ChandelierCoffeeSpot"
	coffee_spot.position = Vector2(CHANDELIER_BASE_X, 268.0)
	add_child(coffee_spot)
	_add_static_light(coffee_spot.position, 134.0, 0.96, Vector4(1.0, 0.86, 0.52, 1.0), true)

	# Larn & Otsi (relative stroll offsets stay strictly within x=80..410, y=190..366)
	var larn := CastleLarnNpc.new()
	larn.name = "LarnNpc"
	larn.position = Vector2(218.0, 224.0)
	_ysort.add_child(larn)
	_larn_npc = larn
	_add_static_light(larn.position + Vector2(0.0, -28.0), 76.0, 0.76, Vector4(1.0, 0.68, 0.38, 1.0), true)

	var otsi := OtsiNpc.new()
	otsi.name = "OtsiNpc"
	otsi.position = Vector2(304.0, 306.0)
	_ysort.add_child(otsi)
	_otsi_npc = otsi
	_add_static_light(otsi.position + Vector2(0.0, -28.0), 76.0, 0.78, Vector4(1.0, 0.84, 0.58, 1.0), true)

	# Trepuhokos Table
	_trepuhokos_table = TrepuhokosTable.new()
	_trepuhokos_table.name = "TrepuhokosTable"
	_trepuhokos_table.position = Vector2(368.0, 330.0)
	_ysort.add_child(_trepuhokos_table)
	_shadow_entries.append(Vector3(_trepuhokos_table.position.x, _trepuhokos_table.position.y - 2.0, 36.0))
	_add_static_light(_trepuhokos_table.position + Vector2(0.0, -18.0), 78.0, 0.75, Vector4(1.0, 0.84, 0.54, 1.0), false)

	# Otsi Magic Mirror Stand
	_mirror_stand = OtsiMirrorStand.new()
	_mirror_stand.name = "OtsiMirrorStand"
	_mirror_stand.position = Vector2(414.0, 214.0)
	_ysort.add_child(_mirror_stand)
	_shadow_entries.append(Vector3(_mirror_stand.position.x, _mirror_stand.position.y - 2.0, 14.0))
	_add_static_light(_mirror_stand.position + Vector2(0.0, -28.0), 84.0, 0.88, Vector4(1.0, 0.80, 0.86, 1.0), true)

	# Vanity Puff & Jam Jar easter egg
	var vanity := VanityPuffTable.new()
	vanity.name = "VanityPuffTable"
	vanity.position = Vector2(190.0, 344.0)
	_ysort.add_child(vanity)
	_shadow_entries.append(Vector3(vanity.position.x, vanity.position.y - 2.0, 22.0))
	_add_static_light(vanity.position + Vector2(0.0, -14.0), 66.0, 0.70, Vector4(1.0, 0.82, 0.76, 1.0), false)

	# Frost Artifact Pedestal centered on the snowy moonlit east balcony
	_frost_pedestal = FrostArtifactPedestal.new()
	_frost_pedestal.name = "FrostArtifactPedestal"
	_frost_pedestal.position = Vector2(534.0, 268.0)
	_ysort.add_child(_frost_pedestal)
	_shadow_entries.append(Vector3(_frost_pedestal.position.x, _frost_pedestal.position.y + 2.0, 18.0))
	_add_static_light(_frost_pedestal.position + Vector2(0.0, -24.0), 132.0, 1.08, Vector4(0.68, 0.90, 1.0, 1.0), true)
	# Soft cool moonlight fill across the snowy east balcony
	_add_static_light(Vector2(566.0, 146.0), 150.0, 0.80, Vector4(0.72, 0.86, 1.0, 1.0), false)
	_add_static_light(Vector2(544.0, 336.0), 130.0, 0.72, Vector4(0.66, 0.82, 1.0, 1.0), false)


func _spawn_chandelier() -> void:
	_chandelier_pivot = Node2D.new()
	_chandelier_pivot.name = "CastleChandelier"
	_chandelier_pivot.position = Vector2(CHANDELIER_BASE_X, 146.0)
	_chandelier_pivot.z_index = 14

	var chain := Polygon2D.new()
	chain.color = Color("#b58a3e")
	chain.polygon = PackedVector2Array([
		Vector2(-1.0, -146.0), Vector2(1.0, -146.0),
		Vector2(1.0, 10.0), Vector2(-1.0, 10.0),
	])
	_chandelier_pivot.add_child(chain)

	var spr := Sprite2D.new()
	spr.texture = load(INTERIOR_DIR + "prop_castle_chandelier.png")
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.position = Vector2(0.0, 44.0)
	_chandelier_pivot.add_child(spr)

	var glow := CPUParticles2D.new()
	glow.position = Vector2(0.0, 46.0)
	glow.amount = 8
	glow.lifetime = 1.9
	glow.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	glow.emission_rect_extents = Vector2(26.0, 6.0)
	glow.gravity = Vector2(0.0, -6.0)
	glow.scale_amount_min = 1.0
	glow.scale_amount_max = 1.8
	glow.color = Color(1.0, 0.92, 0.56, 0.88)
	SparkleFx.style(glow, "sparkle")
	glow.emitting = true
	_chandelier_pivot.add_child(glow)

	add_child(_chandelier_pivot)


func _finalize_shadows() -> void:
	var sh := CastleShadowLayer.new()
	sh.name = "CastleShadowLayer"
	sh.z_index = -17
	sh.entries = _shadow_entries
	add_child(sh)


func _spawn_player() -> void:
	player = PlayerPopushok.new()
	player.name = "PlayerPopushok"
	player.indoor_mode = true
	player.position = Vector2(118.0, 266.0)
	_ysort.add_child(player)
	if player.visual != null:
		player.visual.set_facing(1.0)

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
	var vp := get_viewport()
	if vp != null and not vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.connect(_on_viewport_size_changed)


func _on_viewport_size_changed() -> void:
	_apply_zoom(_zoom_level)


func _build_particles() -> void:
	# Warm floating candle dust motes in the grand hall
	var motes := CPUParticles2D.new()
	motes.name = "CastleDustMotes"
	motes.z_index = 12
	motes.position = Vector2(240.0, 250.0)
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = Vector2(185.0, 125.0)
	motes.amount = 24
	motes.lifetime = 4.6
	motes.gravity = Vector2(1.5, -2.5)
	motes.initial_velocity_min = 1.5
	motes.initial_velocity_max = 4.5
	motes.spread = 180.0
	motes.scale_amount_min = 1.0
	motes.scale_amount_max = 1.8
	motes.color = Color(1.0, 0.88, 0.56, 0.52)
	SparkleFx.style(motes, "glint")
	motes.emitting = true
	add_child(motes)

	# Gentle falling snow over the moonlit east balcony
	var snow := CPUParticles2D.new()
	snow.name = "BalconySnow"
	snow.z_index = 15
	snow.position = Vector2(554.0, 20.0)
	snow.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	snow.emission_rect_extents = Vector2(72.0, 16.0)
	snow.amount = 28
	snow.lifetime = 4.4
	snow.gravity = Vector2(-6.0, 26.0)
	snow.initial_velocity_min = 8.0
	snow.initial_velocity_max = 18.0
	snow.spread = 20.0
	snow.scale_amount_min = 1.2
	snow.scale_amount_max = 2.2
	snow.color = Color(0.92, 0.96, 1.0, 0.86)
	SparkleFx.style(snow, "snowflake")
	snow.emitting = true
	add_child(snow)


func _build_edge_hint_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "CastleObjectiveHintLayer"
	layer.layer = 6
	add_child(layer)

	_edge_hint_panel = PanelContainer.new()
	_edge_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_edge_hint_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.24, 0.11, 0.10, 0.90)
	sb.border_color = Color(0.96, 0.78, 0.42, 0.94)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	_edge_hint_panel.add_theme_stylebox_override("panel", sb)
	_edge_hint_panel.visible = false
	layer.add_child(_edge_hint_panel)

	_edge_hint_label = PopuhovoTheme.make_label("Ларн, Оци и Трепухокос в зале →", 13, Color(1.0, 0.93, 0.74), HORIZONTAL_ALIGNMENT_RIGHT, true)
	_edge_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_edge_hint_panel.add_child(_edge_hint_label)


func _update_edge_hint() -> void:
	if _edge_hint_panel == null or _cam == null:
		return
	var dialogue_busy := player != null and player.dialogue_open
	if _ui_locked or dialogue_busy or FluffSystem.has_arc_flag("arc6_trial_done"):
		_edge_hint_panel.visible = false
		return
	var target: Node2D = _mirror_stand
	var hint_text := "Зеркальце Оци и балкон →"
	if not FluffSystem.has_arc_flag("arc6_trepuhokos_done") and _trepuhokos_table != null:
		target = _trepuhokos_table
		hint_text = "Трепухокос и Оци →"
	elif FluffSystem.has_arc_flag("arc6_mirror_called") and _frost_pedestal != null:
		target = _frost_pedestal
		hint_text = "Морозный кристалл на балконе →"
	if target == null:
		_edge_hint_panel.visible = false
		return

	var vp_size := get_viewport_rect().size
	var cam_center := _cam.get_screen_center_position()
	var screen_x := (target.global_position.x - cam_center.x) * _zoom_level + vp_size.x * 0.5
	if screen_x <= vp_size.x - 36.0:
		_edge_hint_panel.visible = false
		return
	if _edge_hint_label != null:
		_edge_hint_label.text = hint_text
	_edge_hint_panel.reset_size()
	var pw := _edge_hint_panel.size.x
	var ph := _edge_hint_panel.size.y
	var bob_x := sin(_clock * 3.2) * 3.5
	_edge_hint_panel.position = Vector2(vp_size.x - pw - 14.0 + bob_x, vp_size.y * 0.5 - ph * 0.5)
	_edge_hint_panel.visible = true


func _apply_zoom(z: float) -> void:
	var vp := get_viewport_rect().size
	var min_z := 1.8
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
	if _chandelier_pivot != null:
		_chandelier_pivot.rotation = sin(_clock * 0.95) * 0.032
		_chandelier_pivot.position.x = CHANDELIER_BASE_X + sin(_clock * 0.95) * 1.4
	if _twinkle_layer != null:
		_twinkle_layer.clock = _clock
		_twinkle_layer.queue_redraw()
	_tick_larn_otsi_pair_beat(delta)
	_update_edge_hint()
	_update_lighting_shader()


func _tick_larn_otsi_pair_beat(delta: float) -> void:
	if _ui_locked or (player != null and player.dialogue_open):
		return
	if _larn_npc == null or _otsi_npc == null or not is_instance_valid(_larn_npc) or not is_instance_valid(_otsi_npc):
		return
	_pair_vignette_cd -= delta
	if _pair_vignette_cd > 0.0:
		return
	if _larn_npc.is_busy_for_pair() or _otsi_npc.is_busy_for_pair():
		_pair_vignette_cd = 2.5
		return

	var vig: Dictionary = LARN_OTSI_CASTLE_VIGNETTES[_pair_vignette_idx % LARN_OTSI_CASTLE_VIGNETTES.size()]
	_pair_vignette_idx += 1
	_pair_vignette_cd = randf_range(11.5, 15.5)

	_larn_npc.defer_ambient(8.0)
	_otsi_npc.defer_ambient(8.0)
	_larn_npc.face_world_point(_otsi_npc.global_position)
	_otsi_npc.face_world_point(_larn_npc.global_position)
	_larn_npc.play_pair_reaction(str(vig.get("state_larn", "greet")))
	_larn_npc.show_emote(str(vig.get("emote_larn", "tea")), 3.2)
	_larn_npc.show_speech(str(vig.get("line_larn", "")), 3.6)

	var reply_timer := get_tree().create_timer(2.05)
	reply_timer.timeout.connect(func() -> void:
		if not is_instance_valid(self) or _ui_locked or (player != null and player.dialogue_open):
			return
		if _otsi_npc == null or not is_instance_valid(_otsi_npc) or _otsi_npc.is_busy_for_pair():
			return
		if _larn_npc != null and is_instance_valid(_larn_npc):
			_otsi_npc.face_world_point(_larn_npc.global_position)
		_otsi_npc.defer_ambient(7.5)
		_otsi_npc.play_pair_reaction(str(vig.get("state_otsi", "greet")))
		_otsi_npc.show_emote(str(vig.get("emote_otsi", "heart")), 3.2)
		_otsi_npc.show_speech(str(vig.get("line_otsi", "")), 3.6)
	)


func _add_static_light(wpos: Vector2, rad: float, inten: float, col: Vector4, flickers: bool = false) -> void:
	_static_lights_pr.append(Vector4(wpos.x, wpos.y, rad, inten))
	_static_lights_col.append(col)
	_static_lights_flicker.append(flickers)


func _on_time_updated(_h: float, _phase: String, _is_night: bool) -> void:
	_update_lighting_shader()


func _update_lighting_shader() -> void:
	if _light_mat == null or _cam == null:
		return
	var phase: String = TimeSystem.get_phase()
	var night_mix := 0.70 if TimeSystem.is_night() else (0.58 if (phase == "evening" or phase == "morning") else 0.42)
	var dusk_mix := 0.44 if TimeSystem.is_night() else (0.78 if (phase == "evening" or phase == "morning") else 0.56)
	var vp_size := get_viewport_rect().size
	var virtual_res := vp_size / _zoom_level
	_light_mat.set_shader_parameter("u_virtual_res", virtual_res)
	_light_mat.set_shader_parameter("u_night_mix", night_mix)
	_light_mat.set_shader_parameter("u_dusk_mix", dusk_mix)
	_light_mat.set_shader_parameter("u_wipe_progress", 0.0)

	var cam_center := _cam.get_screen_center_position()
	var stat_count := mini(_static_lights_pr.size(), MAX_LIGHTS - 1)
	var pos_rad: Array[Vector4] = []
	var cols: Array[Vector4] = []
	for i in range(MAX_LIGHTS):
		if i < stat_count:
			var pr: Vector4 = _static_lights_pr[i]
			var vpos := (Vector2(pr.x, pr.y) - cam_center) + virtual_res * 0.5
			var flicker := 0.92 + 0.08 * sin(_clock * 4.2 + float(i) * 1.6)
			var inten := pr.w * (flicker if _static_lights_flicker[i] else 1.0)
			pos_rad.append(Vector4(vpos.x, vpos.y, pr.z, inten))
			cols.append(_static_lights_col[i])
		elif i == stat_count and player != null and is_instance_valid(player):
			var p_vpos := (player.global_position - cam_center) + virtual_res * 0.5
			pos_rad.append(Vector4(p_vpos.x, p_vpos.y - 4.0, 64.0, 0.68))
			cols.append(Vector4(1.0, 0.90, 0.72, 1.0))
		else:
			pos_rad.append(Vector4.ZERO)
			cols.append(Vector4.ZERO)
	var active_count := stat_count + (1 if (player != null and is_instance_valid(player)) else 0)
	_light_mat.set_shader_parameter("u_light_count", active_count)
	_light_mat.set_shader_parameter("u_light_pos_rad", pos_rad)
	_light_mat.set_shader_parameter("u_light_col", cols)
