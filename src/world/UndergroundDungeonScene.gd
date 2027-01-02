class_name UndergroundDungeonScene
extends Node2D

## Playable 5-chamber subterranean cavern beneath Popuhovo
## ("Подземное Попухово · Корневые подземелья"), with enchanted stones,
## ancient lore tablets, thermal baths, Mushroom Grotto, Elder Mole,
## Labyrinth Trepuh King rescue, and the Root Heart-Crystal Sanctuary.

const MAP_W := 960.0
const MAP_H := 640.0
const MAX_LIGHTS := 32

const TEX_BACKDROP: Texture2D = preload("res://assets/original/dungeon/dungeon_cavern_backdrop.png")
const TEX_EXIT_STAIRS: Texture2D = preload("res://assets/original/dungeon/dungeon_exit_stairs.png")
const TEX_DEEP_PORTAL: Texture2D = preload("res://assets/original/dungeon/dungeon_deep_portal.png")
const TEX_ROOT_SHRINE: Texture2D = preload("res://assets/original/dungeon/dungeon_root_shrine.png")
const TEX_THERMAL_TUB: Texture2D = preload("res://assets/original/dungeon/dungeon_thermal_tub.png")
const TEX_CELLAR_BARREL: Texture2D = preload("res://assets/original/dungeon/dungeon_cellar_barrel.png")
const TEX_LORE_TABLET: Texture2D = preload("res://assets/original/dungeon/dungeon_lore_tablet.png")
const TEX_GLOW_SHROOMS: Texture2D = preload("res://assets/original/dungeon/dungeon_glow_shrooms.png")
const TEX_IRON_GRATE: Texture2D = preload("res://assets/original/dungeon/dungeon_iron_grate.png")
const TEX_ELDER_MOLE: Texture2D = preload("res://assets/original/dungeon/elder_mole_npc.png")
const TEX_GEM_CRYSTAL: Texture2D = preload("res://assets/original/icons/icon_rock_crystal.png")
const TEX_GEM_GARNET: Texture2D = preload("res://assets/original/icons/icon_garnet_gem.png")
const TEX_GEM_AMETHYST: Texture2D = preload("res://assets/original/icons/icon_amethyst_gem.png")
const TEX_GEM_RAINBOW: Texture2D = preload("res://assets/original/icons/rainbow_pebble.png")
const TEX_PANTRY_JAM_JARS: Texture2D = preload("res://assets/original/props/mw11_pantry_jam_jars.png")
const TEX_PANTRY_DRIED_BASKET: Texture2D = preload("res://assets/original/props/mw11_pantry_dried_basket.png")
const TEX_PANTRY_AUTUMN_JELLY: Texture2D = preload("res://assets/original/props/mw11_pantry_autumn_jelly.png")
const TEX_PANTRY_POTATOES_SHROOMS: Texture2D = preload("res://assets/original/props/mw11_pantry_potatoes_shrooms.png")
const TEX_PANTRY_FROST_BERRIES: Texture2D = preload("res://assets/original/props/mw11_pantry_frost_berries.png")
const TEX_PANTRY_HONEY_HERBS: Texture2D = preload("res://assets/original/props/mw11_pantry_honey_herbs.png")
const TEX_DUNGEON_OAK_RACK: Texture2D = preload("res://assets/original/props/mw12_dungeon_oak_rack.png")
const TEX_DUNGEON_STONE_PEDESTAL: Texture2D = preload("res://assets/original/props/mw12_dungeon_stone_pedestal.png")
const TEX_STONE_LIGHT: Texture2D = preload("res://assets/original/props/mw12_stone_light.png")
const TEX_STONE_COLD: Texture2D = preload("res://assets/original/props/mw12_stone_cold.png")
const TEX_STONE_WARM: Texture2D = preload("res://assets/original/props/mw12_stone_warm.png")
const TEX_STONE_RAINBOW: Texture2D = preload("res://assets/original/props/mw12_stone_rainbow.png")

const STONE_ORDER: Array[String] = ["stone_light", "stone_cold", "stone_warm", "stone_rainbow"]
const TABLET_IDS: Array[String] = ["tablet_1", "tablet_2", "tablet_3", "tablet_4", "tablet_5", "tablet_6"]

const FALLBACK_TABLET_TEXTS: Dictionary = {
	"tablet_1": "Скрижаль I · Зал «Нового муха»: здесь сходились тропы первых подземных попухов, искавших тишину под корнями.",
	"tablet_2": "Скрижаль II · Великая Кладовая: прохладный камень хранит горошек и ягоды свежими даже в разгар знойного лета.",
	"tablet_3": "Скрижаль III · Зимние Баньки: горячий ключ бьёт из глубин, возвращая запутавшемуся пуху шёлковое сияние.",
	"tablet_4": "Скрижаль IV · Грибной Грот: лунные грибы поют в темноте, а кроты берегут древние проходы от обвалов.",
	"tablet_5": "Скрижаль V · Завет Четырёх Камней: Свет, Холод, Тепло и Радуга пробуждают дремлющее Сердце Корней.",
	"tablet_6": "Скрижаль VI · Корневое Святилище: покуда бьётся Сердце под землёй, над Попухово всегда цветут ягодные луга.",
}

const TREPUH_RESCUED_POS := Vector2(778.0, 232.0)
const TREPUH_SHY_POS := Vector2(162.0, 548.0)
const THERMAL_POOL_POS := Vector2(842.0, 134.0)
const SHRINE_POS := Vector2(786.0, 494.0)

var player: PlayerPopushok
var _ysort: Node2D
var _cam: Camera2D
var _zoom_level: float = 2.4
var _light_mat: ShaderMaterial
var _clock: float = 0.0
var _ui_locked: bool = false

var _trepuh_following: bool = false

var _ambient_fx_layer: CavernAmbientFxLayer
var _foreground_fx_layer: CavernForegroundFxLayer
var _shadow_entries: Array[Vector3] = []

var _exit_stairs: TravelBackStairs
var _cellar_stash: CellarPeaStashInteractable
var _winter_shelves: UndergroundWinterShelvesInteractable
var _thermal_bath: ThermalBathInteractable
var _elder_mole: ElderMoleNpc
var _gribunchik_npc: DungeonNpcPopushok
var _trepuh_king_npc: DungeonNpcPopushok
var _iron_grate: IronCatacombsGrateInteractable
var _root_shrine: RootHeartShrineInteractable
var _deep_burrows_portal: DeepBurrowsPortalInteractable

var _stone_nodes: Array[EnchantedStoneInteractable] = []
var _tablet_nodes: Array[LoreTabletInteractable] = []
var _gem_nodes: Array[UndergroundGemPickup] = []
var _shroom_nodes: Array[GlowMushroomCluster] = []

var _hud_layer: CanvasLayer
var _chamber_panel: PanelContainer
var _chamber_title_label: Label
var _chamber_progress_label: Label
var _edge_hint_panel: PanelContainer
var _edge_hint_label: Label
var _last_chamber_name: String = ""


static func _loc_or(key: String, fallback: String) -> String:
	var val: String = DataRegistry.loc(key)
	if val.is_empty() or val == key:
		return fallback
	return val


class CavernShadowLayer extends Node2D:
	var entries: Array[Vector3] = []

	func _draw() -> void:
		var col := Color(0.08, 0.05, 0.03, 0.34)
		for e: Vector3 in entries:
			var center := Vector2(e.x, e.y)
			var rx := maxf(2.0, e.z)
			var ry := maxf(1.5, rx * 0.38)
			var pts := PackedVector2Array()
			for i in range(16):
				var a := TAU * float(i) / 16.0
				pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
			draw_colored_polygon(pts, col)


class CavernAmbientFxLayer extends Node2D:
	var clock: float = 0.0
	var shrine_awakened: bool = false
	var lit_stone_flags: Array[bool] = [false, false, false, false]

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	func _draw() -> void:
		# 1. Shimmering turquoise thermal pool ripples at (842, 134)
		var pool_c := THERMAL_POOL_POS
		var pool_glow_a: float = 0.14 + 0.05 * sin(clock * 2.1)
		draw_set_transform(pool_c, 0.0, Vector2(1.0, 0.68))
		draw_circle(Vector2.ZERO, 33.0, Color(0.32, 0.90, 0.94, pool_glow_a))
		for r_i in range(3):
			var phase: float = fmod(clock * 0.42 + float(r_i) * 0.33, 1.0)
			var rad: float = 7.0 + phase * 24.0
			var alpha: float = sin(phase * PI) * 0.46
			draw_arc(Vector2.ZERO, rad, 0.0, TAU, 24, Color(0.74, 0.98, 1.0, alpha), 1.3)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		for s_i in range(6):
			var ang: float = clock * (0.45 + float(s_i % 3) * 0.22) + float(s_i) * 1.1
			var sx: float = pool_c.x + cos(ang) * (10.0 + float(s_i % 3) * 7.5)
			var sy: float = pool_c.y + sin(ang * 1.3) * (6.0 + float(s_i % 2) * 5.0)
			var tw: float = 0.30 + 0.70 * maxf(0.0, sin(clock * 3.4 + float(s_i) * 1.7))
			draw_rect(Rect2(floorf(sx), floorf(sy), 2.0, 1.0), Color(0.88, 1.0, 1.0, 0.72 * tw))

		# 2. Cool Cellar subtle frost-stone sheen specks
		var frost_spots: Array[Vector2] = [
			Vector2(102, 188), Vector2(154, 174), Vector2(212, 198),
			Vector2(138, 252), Vector2(194, 244), Vector2(256, 184),
		]
		for f_i in range(frost_spots.size()):
			var fp: Vector2 = frost_spots[f_i]
			var ftw: float = 0.20 + 0.55 * (0.5 + 0.5 * sin(clock * 2.2 + float(f_i) * 1.6))
			draw_rect(Rect2(fp.x, fp.y, 2.0, 2.0), Color(0.76, 0.94, 1.0, 0.34 * ftw))

		# 3. Gentle golden root-mosaic pulse in the Sanctuary (786, 494)
		var sc := SHRINE_POS
		var lit_count: int = 0
		for b: bool in lit_stone_flags:
			if b:
				lit_count += 1
		var pulse: float = 0.5 + 0.5 * sin(clock * (2.6 if shrine_awakened else 1.4))
		var base_alpha: float = (0.18 + 0.14 * pulse) if shrine_awakened else (0.04 + 0.025 * float(lit_count) + 0.04 * pulse)
		var gold_col := Color(1.0, 0.88, 0.44, base_alpha)
		var soft_col := Color(1.0, 0.94, 0.66, base_alpha * 0.75)

		draw_circle(sc, 78.0 if shrine_awakened else 60.0, Color(1.0, 0.86, 0.38, base_alpha * 0.30))
		draw_arc(sc, 44.0 + pulse * 2.5, 0.0, TAU, 32, gold_col, 1.8 if shrine_awakened else 1.2)
		draw_arc(sc, 72.0 + pulse * 3.0, 0.0, TAU, 36, soft_col, 1.5 if shrine_awakened else 1.0)

		# 4 directional golden root-vein filaments corresponding to the 4 Enchanted Stones
		var vein_colors: Array[Color] = [
			Color(1.0, 0.90, 0.44, 0.55),
			Color(0.56, 0.92, 1.0, 0.52),
			Color(1.0, 0.48, 0.38, 0.52),
			Color.from_hsv(fmod(clock * 0.18, 1.0), 0.55, 1.0, 0.55),
		]
		for v_i in range(4):
			var is_lit: bool = v_i < lit_stone_flags.size() and lit_stone_flags[v_i]
			if not is_lit and not shrine_awakened:
				continue
			var ang: float = float(v_i) * PI * 0.5 + PI * 0.25 + (clock * 0.15 if shrine_awakened else 0.0)
			var vc: Color = vein_colors[v_i]
			vc.a = (0.48 + 0.28 * pulse) if shrine_awakened else (0.28 + 0.18 * pulse)
			var p0: Vector2 = sc + Vector2(cos(ang), sin(ang)) * 22.0
			var p1: Vector2 = sc + Vector2(cos(ang), sin(ang)) * 72.0
			draw_line(p0, p1, vc, 2.0 if shrine_awakened else 1.4)
			draw_circle(p1, 3.0 + pulse * 1.2, vc)


class CavernForegroundFxLayer extends Node2D:
	var clock: float = 0.0
	var shrine_awakened: bool = false

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	func _draw() -> void:
		# Subtle floating fireflies & luminous spores drifting across all 5 chambers
		var spores: Array[Dictionary] = [
			# Mushroom Grotto bioluminescent spores
			{"base": Vector2(126, 444), "col": Color(0.46, 0.98, 0.92), "r": 18.0, "spd": 0.9},
			{"base": Vector2(198, 492), "col": Color(0.74, 0.64, 1.0), "r": 22.0, "spd": 0.75},
			{"base": Vector2(262, 514), "col": Color(0.50, 0.98, 0.88), "r": 16.0, "spd": 1.05},
			{"base": Vector2(142, 536), "col": Color(0.82, 0.72, 1.0), "r": 14.0, "spd": 0.85},
			# Central Hall warm root motes
			{"base": Vector2(456, 178), "col": Color(1.0, 0.90, 0.56), "r": 20.0, "spd": 0.8},
			{"base": Vector2(518, 224), "col": Color(1.0, 0.86, 0.48), "r": 18.0, "spd": 0.95},
			# Thermal Baths warm steam shimmer
			{"base": Vector2(768, 160), "col": Color(0.88, 0.98, 1.0), "r": 14.0, "spd": 1.1},
			{"base": Vector2(836, 128), "col": Color(0.70, 0.98, 1.0), "r": 16.0, "spd": 0.9},
			# Cool Cellar frost crystals
			{"base": Vector2(158, 186), "col": Color(0.76, 0.94, 1.0), "r": 20.0, "spd": 0.7},
			{"base": Vector2(214, 226), "col": Color(0.84, 0.96, 1.0), "r": 15.0, "spd": 0.85},
			# Root Sanctuary golden motes
			{"base": Vector2(752, 466), "col": Color(1.0, 0.92, 0.48), "r": 24.0, "spd": 0.9},
			{"base": Vector2(822, 478), "col": Color(0.84, 1.0, 0.62), "r": 22.0, "spd": 1.0},
			{"base": Vector2(790, 536), "col": Color(1.0, 0.88, 0.44), "r": 20.0, "spd": 0.82},
		]
		var boost: float = 1.35 if shrine_awakened else 1.0
		for i in range(spores.size()):
			var sp: Dictionary = spores[i]
			var base_p: Vector2 = sp["base"] as Vector2
			var spd: float = float(sp["spd"])
			var rad: float = float(sp["r"])
			var px: float = base_p.x + cos(clock * spd + float(i) * 1.7) * rad
			var py: float = base_p.y + sin(clock * spd * 1.25 + float(i) * 2.1) * (rad * 0.55)
			var tw: float = 0.25 + 0.75 * (0.5 + 0.5 * sin(clock * 2.8 + float(i) * 1.9))
			var col: Color = sp["col"] as Color
			draw_circle(Vector2(px, py), 3.2 * boost, Color(col.r, col.g, col.b, 0.16 * tw))
			draw_rect(Rect2(floorf(px), floorf(py), 2.0, 2.0), Color(col.r, col.g, col.b, clampf(0.78 * tw * boost, 0.0, 1.0)))


class TravelBackStairs extends Node2D:
	func _ready() -> void:
		var spr := Sprite2D.new()
		spr.texture = TEX_EXIT_STAIRS
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.position = Vector2(0.0, -24.0)
		add_child(spr)

		var motes := CPUParticles2D.new()
		motes.position = Vector2(4.0, -34.0)
		motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		motes.emission_rect_extents = Vector2(18.0, 12.0)
		motes.amount = 10
		motes.lifetime = 2.4
		motes.gravity = Vector2(-2.0, 7.0)
		motes.initial_velocity_min = 1.0
		motes.initial_velocity_max = 4.0
		motes.scale_amount_min = 1.0
		motes.scale_amount_max = 1.8
		motes.color = Color(1.0, 0.93, 0.64, 0.85)
		SparkleFx.style(motes, "glint")
		motes.emitting = true
		add_child(motes)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 32.0
		col.shape = shape
		col.position = Vector2(0.0, -4.0)
		area.add_child(col)
		add_child(area)

	func get_prompt() -> String:
		var v: String = DataRegistry.loc("PROMPT_EXIT_DUNGEON")
		return "[E] Подняться в Попухово" if (v.is_empty() or v == "PROMPT_EXIT_DUNGEON") else v

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.55, global_position)
		AudioSystem.play_ui_click()
		AudioSystem.play_pickup()
		EventBus.travel_requested.emit("village", Vector2.ZERO)


class DungeonNpcPopushok extends NpcPopushok:
	var owner_dungeon: UndergroundDungeonScene
	var is_labyrinth_trepuh: bool = false
	var _sparkle_burst: CPUParticles2D

	func _ready() -> void:
		super._ready()
		_sparkle_burst = CPUParticles2D.new()
		_sparkle_burst.position = Vector2(0.0, -14.0)
		_sparkle_burst.one_shot = true
		_sparkle_burst.emitting = false
		_sparkle_burst.explosiveness = 0.88
		_sparkle_burst.amount = 20
		_sparkle_burst.lifetime = 1.1
		_sparkle_burst.gravity = Vector2(0.0, -12.0)
		_sparkle_burst.initial_velocity_min = 14.0
		_sparkle_burst.initial_velocity_max = 36.0
		_sparkle_burst.spread = 180.0
		_sparkle_burst.scale_amount_min = 1.4
		_sparkle_burst.scale_amount_max = 2.6
		_sparkle_burst.color = Color(1.0, 0.92, 0.52, 0.96)
		SparkleFx.style(_sparkle_burst, "star")
		add_child(_sparkle_burst)

	func play_sparkle_burst(col: Color = Color(1.0, 0.92, 0.52, 0.96)) -> void:
		if _sparkle_burst != null:
			_sparkle_burst.color = col
			_sparkle_burst.restart()
			_sparkle_burst.emitting = true

	func _resolve_dialogue_id() -> String:
		if is_labyrinth_trepuh:
			if is_washed or (owner_dungeon != null and owner_dungeon.is_trepuh_rescued()):
				return "dungeon_trepuh_king_fluffy"
			return "dungeon_trepuh_king_shy"
		return dialogue_id

	func interact(p: Node) -> void:
		if is_labyrinth_trepuh and is_following_player and not is_washed:
			if visual != null:
				visual.play_action("greet", 0.75)
				visual.show_speech("Трр-мух! Я уже иду следом — веди к тёплой баньке!", 2.4)
			AudioSystem.play_chirp("wild_trepuh")
			EventBus.toast_message.emit("Королевский трепух идёт за тобой — подойди к Подземной баньке на северо-востоке!")
			return
		var dlg_id: String = _resolve_dialogue_id()
		if DataRegistry.get_dialogue(dlg_id).is_empty():
			if visual != null:
				var dir_x: float = ((p as Node2D).global_position.x - global_position.x) if p is Node2D else 0.0
				visual.play_action("greet", 0.8, dir_x)
				visual.show_speech("Пиии-мух! Привет в Подземном Попухово!", 2.4)
			AudioSystem.play_chirp(species_id)
			return
		super.interact(p)

	func perform_action(act: String) -> void:
		if act == "gribunchik_quiz_pass":
			if owner_dungeon != null:
				owner_dungeon.handle_gribunchik_quiz(self)
			return
		if act == "trepuh_coax_berry":
			if owner_dungeon != null:
				owner_dungeon.start_coax_trepuh_king(self)
			return
		super.perform_action(act)

	func apply_silky_rescued_state(target_pos: Vector2, celebrate: bool = false) -> void:
		is_following_player = false
		is_washed = true
		dialogue_id = "dungeon_trepuh_king_fluffy"
		position = target_pos
		_home_pos = target_pos
		if _col_shape != null:
			_col_shape.set_deferred("disabled", false)
		if visual != null:
			visual.is_moving = false
			visual.apply_species(species_id, "crown_gold")
			var sp_cfg: Dictionary = DataRegistry.get_popushok(species_id)
			var clean_pal_var: Variant = sp_cfg.get("clean_palette", {})
			if typeof(clean_pal_var) == TYPE_DICTIONARY and not (clean_pal_var as Dictionary).is_empty():
				var clean_pal: Dictionary = clean_pal_var as Dictionary
				var pmat_var: Variant = visual.get("_palette_mat")
				if pmat_var is ShaderMaterial:
					var pmat := pmat_var as ShaderMaterial
					for pk in clean_pal.keys():
						pmat.set_shader_parameter("u_" + str(pk), Color(str(clean_pal[pk])))
			visual.set_groomed_clean(true)
			if celebrate:
				visual.play_action("bath", 1.15)
				visual.trigger_puff("Пиии-мух!! Какая тёплая банька — я снова шелковистый!")
		if celebrate:
			play_sparkle_burst(Color(0.84, 0.72, 1.0, 0.96))


class ElderMoleNpc extends StaticBody2D:
	var owner_dungeon: UndergroundDungeonScene
	var _sprite: Sprite2D
	var _lantern_sparks: CPUParticles2D
	var _celebrate_burst: CPUParticles2D
	var _speech_bubble: SpeechBubbleOverlay
	var _clock: float = 0.0
	var _ambient_cd: float = 7.5
	var _ambient_idx: int = 0
	var _dialogue_open: bool = false
	var _ui_modal_open: bool = false

	const AMBIENT_LINES: Array[String] = [
		"Крр-хм... Корни сегодня тихо поют, пушистик!",
		"Мой медный фонарь помнит ещё первых попухов...",
		"Береги лунные грибы — они освещают ходы!",
	]

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0

		var col := CollisionShape2D.new()
		var cs := CircleShape2D.new()
		cs.radius = 10.0
		col.shape = cs
		col.position = Vector2(0.0, -3.0)
		add_child(col)

		_sprite = Sprite2D.new()
		_sprite.texture = TEX_ELDER_MOLE
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_sprite.scale = Vector2(0.86, 0.86)
		_sprite.offset = Vector2(0.0, -21.0)
		add_child(_sprite)

		_lantern_sparks = CPUParticles2D.new()
		_lantern_sparks.position = Vector2(13.0, -11.0)
		_lantern_sparks.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		_lantern_sparks.emission_sphere_radius = 6.0
		_lantern_sparks.amount = 6
		_lantern_sparks.lifetime = 1.6
		_lantern_sparks.gravity = Vector2(0.0, -6.0)
		_lantern_sparks.scale_amount_min = 0.9
		_lantern_sparks.scale_amount_max = 1.6
		_lantern_sparks.color = Color(1.0, 0.84, 0.36, 0.90)
		SparkleFx.style(_lantern_sparks, "ember")
		_lantern_sparks.emitting = true
		add_child(_lantern_sparks)

		_celebrate_burst = CPUParticles2D.new()
		_celebrate_burst.position = Vector2(0.0, -18.0)
		_celebrate_burst.one_shot = true
		_celebrate_burst.emitting = false
		_celebrate_burst.explosiveness = 0.88
		_celebrate_burst.amount = 22
		_celebrate_burst.lifetime = 1.15
		_celebrate_burst.gravity = Vector2(0.0, -10.0)
		_celebrate_burst.initial_velocity_min = 14.0
		_celebrate_burst.initial_velocity_max = 36.0
		_celebrate_burst.spread = 180.0
		_celebrate_burst.scale_amount_min = 1.4
		_celebrate_burst.scale_amount_max = 2.6
		_celebrate_burst.color = Color(1.0, 0.88, 0.44, 0.96)
		SparkleFx.style(_celebrate_burst, "star")
		add_child(_celebrate_burst)

		_speech_bubble = SpeechBubbleOverlay.new()
		_speech_bubble.z_index = 40
		_speech_bubble.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_speech_bubble.visible = false
		add_child(_speech_bubble)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var acs := CircleShape2D.new()
		acs.radius = 28.0
		acol.shape = acs
		acol.position = Vector2(0.0, -4.0)
		area.add_child(acol)
		add_child(area)

		EventBus.dialogue_requested.connect(_on_dialogue_requested)
		EventBus.dialogue_closed.connect(_on_dialogue_closed)
		EventBus.ui_modal_changed.connect(_on_ui_modal_changed)

	func _exit_tree() -> void:
		if EventBus.dialogue_requested.is_connected(_on_dialogue_requested):
			EventBus.dialogue_requested.disconnect(_on_dialogue_requested)
		if EventBus.dialogue_closed.is_connected(_on_dialogue_closed):
			EventBus.dialogue_closed.disconnect(_on_dialogue_closed)
		if EventBus.ui_modal_changed.is_connected(_on_ui_modal_changed):
			EventBus.ui_modal_changed.disconnect(_on_ui_modal_changed)

	func get_lantern_world_pos() -> Vector2:
		var lx: float = -13.0 if (_sprite != null and _sprite.flip_h) else 13.0
		return global_position + Vector2(lx, -11.0)

	func _process(delta: float) -> void:
		_clock += delta
		if _sprite != null:
			_sprite.position.y = sin(_clock * 2.3) * 1.15
		if _lantern_sparks != null:
			var lx: float = -13.0 if (_sprite != null and _sprite.flip_h) else 13.0
			_lantern_sparks.position = Vector2(lx, -11.0 + sin(_clock * 2.3) * 0.9)
		if _speech_bubble != null:
			_speech_bubble.update_bubble(delta, Vector2(0.0, -44.0), Vector2.ONE)

		if _dialogue_open or _ui_modal_open or not visible or not is_visible_in_tree():
			return
		var p_node := get_tree().get_first_node_in_group("player") as Node2D
		if p_node == null or global_position.distance_to(p_node.global_position) > 190.0:
			return
		_ambient_cd -= delta
		if _ambient_cd <= 0.0:
			_ambient_cd = randf_range(10.0, 15.0)
			var line: String = AMBIENT_LINES[_ambient_idx % AMBIENT_LINES.size()]
			_ambient_idx += 1
			show_speech(line, 3.6)

	func show_speech(msg: String, duration: float = 3.6) -> void:
		if _speech_bubble == null or msg.is_empty():
			return
		_speech_bubble.show_bubble(msg, duration, "forest")
		_speech_bubble.update_bubble(0.0, Vector2(0.0, -44.0), Vector2.ONE)

	func play_celebrate() -> void:
		if _celebrate_burst != null:
			_celebrate_burst.restart()
			_celebrate_burst.emitting = true

	func get_prompt() -> String:
		var v: String = DataRegistry.loc("PROMPT_ELDER_MOLE")
		return "[E] Поговорить со Старостой Кротом" if (v.is_empty() or v == "PROMPT_ELDER_MOLE") else v

	func interact(p: Node) -> void:
		if _sprite != null and p is Node2D:
			var dx: float = (p as Node2D).global_position.x - global_position.x
			_sprite.flip_h = dx < -4.0
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.85, global_position)
		AudioSystem.play_purr()
		if not DataRegistry.get_dialogue("dungeon_elder_mole_greet").is_empty():
			EventBus.dialogue_requested.emit("dungeon_elder_mole_greet", self)
		else:
			show_speech("Добро пожаловать в кротовьи ходы, юный король!", 3.2)
			EventBus.toast_message.emit("Староста Крот тепло приветствует тебя и поднимает медный фонарь!")

	func perform_action(act: String) -> void:
		if act == "mole_trade_root" and owner_dungeon != null:
			owner_dungeon.handle_mole_trade(self)

	func _on_dialogue_requested(_id: String, _npc: Node) -> void:
		_dialogue_open = true
		if _speech_bubble != null:
			_speech_bubble.visible = false

	func _on_dialogue_closed() -> void:
		_dialogue_open = false

	func _on_ui_modal_changed(is_blocking: bool) -> void:
		_ui_modal_open = is_blocking
		if is_blocking and _speech_bubble != null:
			_speech_bubble.visible = false


class EnchantedStoneInteractable extends StaticBody2D:
	var owner_dungeon: UndergroundDungeonScene
	var stone_id: String = "stone_light"
	var stone_title: String = "Камень Света"
	var lit_color: Color = Color(1.0, 0.90, 0.44)
	var dim_color: Color = Color(0.56, 0.44, 0.24)
	var light_radius: float = 128.0
	var is_rainbow: bool = false
	var is_lit: bool = false

	var _clock: float = 0.0
	var _motes: CPUParticles2D
	var _burst: CPUParticles2D

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0

		var col := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = 10.0
		col.shape = sh
		col.position = Vector2(0.0, -3.0)
		add_child(col)

		_motes = CPUParticles2D.new()
		_motes.position = Vector2(0.0, -53.0)
		_motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		_motes.emission_sphere_radius = 13.0
		_motes.amount = 10
		_motes.lifetime = 1.9
		_motes.gravity = Vector2(0.0, -7.0)
		_motes.initial_velocity_min = 2.0
		_motes.initial_velocity_max = 6.0
		_motes.scale_amount_min = 1.0
		_motes.scale_amount_max = 2.0
		_motes.color = lit_color
		SparkleFx.style(_motes, "orb")
		_motes.emitting = is_lit
		add_child(_motes)

		_burst = CPUParticles2D.new()
		_burst.position = Vector2(0.0, -53.0)
		_burst.one_shot = true
		_burst.emitting = false
		_burst.explosiveness = 0.90
		_burst.amount = 28
		_burst.lifetime = 1.25
		_burst.gravity = Vector2(0.0, -10.0)
		_burst.initial_velocity_min = 18.0
		_burst.initial_velocity_max = 46.0
		_burst.spread = 180.0
		_burst.scale_amount_min = 1.5
		_burst.scale_amount_max = 2.8
		_burst.color = lit_color
		SparkleFx.style(_burst, "star")
		add_child(_burst)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ash := CircleShape2D.new()
		ash.radius = 28.0
		acol.shape = ash
		acol.position = Vector2(0.0, -4.0)
		area.add_child(acol)
		add_child(area)

	func get_active_color() -> Color:
		if is_rainbow and is_lit:
			return Color.from_hsv(fmod(_clock * 0.24, 1.0), 0.56, 1.0, 1.0)
		return lit_color if is_lit else dim_color

	func set_lit_state(lit: bool, play_burst: bool = false) -> void:
		is_lit = lit
		if _motes != null:
			_motes.emitting = lit
			_motes.color = get_active_color()
		if play_burst and _burst != null:
			_burst.color = get_active_color()
			_burst.restart()
			_burst.emitting = true
		queue_redraw()

	func _process(delta: float) -> void:
		_clock += delta
		if is_rainbow and is_lit and _motes != null:
			_motes.color = get_active_color()
		queue_redraw()

	func _px(x: float, y: float, w: float, h: float, col: Color) -> void:
		if w > 0.0 and h > 0.0:
			draw_rect(Rect2(floorf(x), floorf(y), w, h), col)

	func _get_stone_texture() -> Texture2D:
		match stone_id:
			"stone_cold":
				return TEX_STONE_COLD
			"stone_warm":
				return TEX_STONE_WARM
			"stone_rainbow":
				return TEX_STONE_RAINBOW
			_:
				return TEX_STONE_LIGHT

	func _draw() -> void:
		var pulse: float = 0.5 + 0.5 * sin(_clock * (3.6 if is_lit else 1.8))
		var orb_col: Color = get_active_color()
		var orb_hi: Color = orb_col.lerp(Color(1.0, 1.0, 1.0, 1.0), 0.55 if is_lit else 0.22)

		# 16-bit carved runic stone pedestal with golden top bowl (66x128 -> 28x54 world px)
		if TEX_DUNGEON_STONE_PEDESTAL != null:
			draw_texture_rect(TEX_DUNGEON_STONE_PEDESTAL, Rect2(-14.0, -52.0, 28.0, 54.0), false)

		# Soft elemental rune glow pulsing across the carved pedestal shaft
		var rune_alpha: float = (0.36 + 0.22 * pulse) if is_lit else (0.14 + 0.08 * pulse)
		draw_texture_rect(
			SparkleFx.TEX_ORB,
			Rect2(-7.0, -25.0, 14.0, 14.0),
			false,
			Color(orb_col.r, orb_col.g, orb_col.b, rune_alpha * 0.72)
		)

		# Pulsing glowing elemental crystal & activation aura hovering cleanly above the golden bowl
		var bob_y: float = -54.0 - (sin(_clock * 3.0) * 2.2 if is_lit else sin(_clock * 1.6) * 0.7)
		var orb_c := Vector2(0.0, bob_y)
		var aura_r: float = (18.0 + pulse * 4.0) if is_lit else (10.5 + pulse * 2.0)
		draw_texture_rect(
			SparkleFx.TEX_ORB,
			Rect2(orb_c - Vector2(aura_r, aura_r), Vector2(aura_r * 2.0, aura_r * 2.0)),
			false,
			Color(orb_col.r, orb_col.g, orb_col.b, (0.44 + 0.16 * pulse) if is_lit else (0.20 + 0.08 * pulse))
		)
		if is_lit:
			draw_texture_rect(
				SparkleFx.TEX_ORB,
				Rect2(Vector2(-10.0, -52.0), Vector2(20.0, 14.0)),
				false,
				Color(orb_hi.r, orb_hi.g, orb_hi.b, 0.26 + 0.10 * pulse)
			)

		# High-detail painted 16-bit faceted elemental crystal sprite (48x48 -> 20x20 world px)
		var stone_tex: Texture2D = _get_stone_texture()
		if stone_tex != null:
			var stone_tint: Color = Color(1.06, 1.04, 1.0, 1.0) if is_lit else Color(0.74, 0.76, 0.84, 0.94)
			if is_rainbow and is_lit:
				var shift: Color = orb_col.lerp(Color.WHITE, 0.72)
				stone_tint = Color(shift.r * 1.08, shift.g * 1.08, shift.b * 1.08, 1.0)
			draw_texture_rect(stone_tex, Rect2(-10.0, bob_y - 10.5, 20.0, 20.0), false, stone_tint)

		# Delicate twinkling star glint above the crystal
		var gy: float = bob_y - 11.5 - sin(_clock * 3.2) * 1.4
		var ga: float = (0.78 + 0.22 * pulse) if is_lit else (0.50 + 0.35 * pulse)
		SparkleFx.draw_star_glint(
			self,
			Vector2(0.0, gy),
			(7.0 + pulse * 2.5) if is_lit else (5.5 + pulse * 1.8),
			Color(lit_color.r, lit_color.g, lit_color.b, ga),
			is_lit
		)

	func get_prompt() -> String:
		if is_lit:
			return "[E] Полюбоваться: %s (зажжён)" % stone_title
		return "[E] Зажечь %s" % stone_title

	func interact(p: Node) -> void:
		if owner_dungeon != null:
			owner_dungeon.interact_enchanted_stone(self, p)


class LoreTabletInteractable extends StaticBody2D:
	var owner_dungeon: UndergroundDungeonScene
	var tablet_id: String = "tablet_1"
	var tablet_num: int = 1
	var is_read: bool = false

	var _sprite: Sprite2D
	var _glints: CPUParticles2D

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0

		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(20.0, 9.0)
		col.shape = sh
		col.position = Vector2(0.0, -3.0)
		add_child(col)

		_sprite = Sprite2D.new()
		_sprite.texture = TEX_LORE_TABLET
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_sprite.scale = Vector2(0.72, 0.72)
		_sprite.position = Vector2(0.0, -22.0)
		add_child(_sprite)

		_glints = CPUParticles2D.new()
		_glints.position = Vector2(0.0, -24.0)
		_glints.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		_glints.emission_rect_extents = Vector2(12.0, 14.0)
		_glints.amount = 5
		_glints.lifetime = 2.0
		_glints.gravity = Vector2(0.0, -4.5)
		_glints.scale_amount_min = 0.9
		_glints.scale_amount_max = 1.6
		_glints.color = Color(1.0, 0.88, 0.44, 0.86)
		SparkleFx.style(_glints, "glint")
		_glints.emitting = true
		add_child(_glints)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ash := CircleShape2D.new()
		ash.radius = 34.0
		acol.shape = ash
		acol.position = Vector2(0.0, 4.0)
		area.add_child(acol)
		add_child(area)

		sync_visual()

	func sync_visual() -> void:
		if _glints != null:
			_glints.color = Color(0.86, 0.96, 0.68, 0.62) if is_read else Color(1.0, 0.88, 0.44, 0.88)

	func get_prompt() -> String:
		if is_read:
			return "[E] Перечитать древнюю скрижаль #%d (✓)" % tablet_num
		return "[E] Прочесть древнюю скрижаль #%d" % tablet_num

	func interact(p: Node) -> void:
		if owner_dungeon != null:
			owner_dungeon.interact_lore_tablet(self, p)


class CellarPeaStashInteractable extends StaticBody2D:
	var owner_dungeon: UndergroundDungeonScene
	var _burst: CPUParticles2D

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0

		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(36.0, 16.0)
		col.shape = sh
		col.position = Vector2(0.0, -6.0)
		add_child(col)

		var spr := Sprite2D.new()
		spr.texture = TEX_CELLAR_BARREL
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.scale = Vector2(0.84, 0.84)
		spr.position = Vector2(0.0, -24.0)
		add_child(spr)

		var frost := CPUParticles2D.new()
		frost.position = Vector2(0.0, -34.0)
		frost.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		frost.emission_rect_extents = Vector2(14.0, 5.0)
		frost.amount = 6
		frost.lifetime = 2.0
		frost.gravity = Vector2(0.0, -4.0)
		frost.scale_amount_min = 0.9
		frost.scale_amount_max = 1.6
		frost.color = Color(0.76, 0.95, 1.0, 0.72)
		SparkleFx.style(frost, "snowflake")
		frost.emitting = true
		add_child(frost)

		_burst = CPUParticles2D.new()
		_burst.position = Vector2(0.0, -26.0)
		_burst.one_shot = true
		_burst.emitting = false
		_burst.explosiveness = 0.88
		_burst.amount = 22
		_burst.lifetime = 1.15
		_burst.gravity = Vector2(0.0, -10.0)
		_burst.initial_velocity_min = 16.0
		_burst.initial_velocity_max = 40.0
		_burst.spread = 180.0
		_burst.scale_amount_min = 1.4
		_burst.scale_amount_max = 2.6
		_burst.color = Color(0.72, 1.0, 0.64, 0.96)
		SparkleFx.style(_burst, "star")
		add_child(_burst)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ash := CircleShape2D.new()
		ash.radius = 34.0
		acol.shape = ash
		acol.position = Vector2(0.0, -2.0)
		area.add_child(acol)
		add_child(area)

	func play_sparkle_burst() -> void:
		if _burst != null:
			_burst.restart()
			_burst.emitting = true

	func get_prompt() -> String:
		var v: String = DataRegistry.loc("PROMPT_DUNGEON_CELLAR_STASH")
		return "[E] Проверить припасы Прохладной Кладовой" if (v.is_empty() or v == "PROMPT_DUNGEON_CELLAR_STASH") else v

	func interact(p: Node) -> void:
		if owner_dungeon != null:
			owner_dungeon.claim_pea_stash(self, p)


class UndergroundWinterShelvesInteractable extends StaticBody2D:
	## Double-tier dark-oak cellar stocking shelves in Chamber 2 ("Великая Прохладная Кладовая")
	## displaying live 16-bit mini sprites for each stocked winter preserve category.
	var owner_dungeon: UndergroundDungeonScene
	var _clock: float = 0.0
	var _burst: CPUParticles2D

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0

		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(84.0, 14.0)
		col.shape = sh
		col.position = Vector2(0.0, -7.0)
		add_child(col)

		_burst = CPUParticles2D.new()
		_burst.position = Vector2(0.0, -36.0)
		_burst.one_shot = true
		_burst.emitting = false
		_burst.explosiveness = 0.88
		_burst.amount = 20
		_burst.lifetime = 1.05
		_burst.gravity = Vector2(0.0, -8.0)
		_burst.initial_velocity_min = 14.0
		_burst.initial_velocity_max = 36.0
		_burst.spread = 180.0
		_burst.scale_amount_min = 1.3
		_burst.scale_amount_max = 2.4
		_burst.color = Color(1.0, 0.88, 0.44, 0.96)
		SparkleFx.style(_burst, "star")
		add_child(_burst)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ash := CircleShape2D.new()
		ash.radius = 44.0
		acol.shape = ash
		acol.position = Vector2(0.0, -8.0)
		area.add_child(acol)
		add_child(area)

		if not EventBus.winter_pantry_updated.is_connected(_on_winter_pantry_updated):
			EventBus.winter_pantry_updated.connect(_on_winter_pantry_updated)
		queue_redraw()

	func _exit_tree() -> void:
		if EventBus.winter_pantry_updated.is_connected(_on_winter_pantry_updated):
			EventBus.winter_pantry_updated.disconnect(_on_winter_pantry_updated)

	func _on_winter_pantry_updated() -> void:
		queue_redraw()

	func refresh_visual() -> void:
		queue_redraw()

	func _process(delta: float) -> void:
		_clock += delta
		queue_redraw()

	func get_prompt_text() -> String:
		var summary: Dictionary = FluffSystem.get_winter_pantry_summary()
		var pct: int = int(summary.get("readiness_pct", 0))
		return "[E] Полки Зимних Заготовок (%d%%)" % pct

	func get_prompt() -> String:
		return get_prompt_text()

	func interact(player_node: Node) -> void:
		if player_node != null and player_node.has_method("play_interaction_emote"):
			player_node.play_interaction_emote("greet", 0.75, global_position)
		if _burst != null:
			_burst.restart()
			_burst.emitting = true
		AudioSystem.play_ui_click()
		EventBus.culinary_kitchen_requested.emit(3)

	func _px(x: float, y: float, w: float, h: float, draw_col: Color) -> void:
		if w > 0.0 and h > 0.0:
			draw_rect(Rect2(floorf(x), floorf(y), w, h), draw_col)

	func _draw_star4(center: Vector2, rad: float, star_col: Color) -> void:
		SparkleFx.draw_star_glint(self, center, maxf(5.5, rad * 2.8), star_col, rad >= 2.8)

	func _draw() -> void:
		var summary: Dictionary = FluffSystem.get_winter_pantry_summary()
		var pct: int = int(summary.get("readiness_pct", 0))
		var is_festive: bool = pct >= 100

		# 16-bit dark-oak two-tier underground cellar rack (180x140 -> 92x72 world px: x -46..46, y -72..0)
		if TEX_DUNGEON_OAK_RACK != null:
			draw_texture_rect(TEX_DUNGEON_OAK_RACK, Rect2(-46.0, -72.0, 92.0, 72.0), false)

		# Warm amber lantern glow pulsing over the rack's twin wrought-iron corner lanterns
		var glow_pulse: float = 0.78 + 0.22 * sin(_clock * 3.1)
		for gx: float in [-42.0, 42.0]:
			draw_circle(Vector2(gx, -48.0), 11.0, Color(1.0, 0.78, 0.30, 0.16 * glow_pulse))
			draw_circle(Vector2(gx, -48.0), 4.5, Color(1.0, 0.92, 0.56, 0.30 * glow_pulse))

		# Live 16-bit mini sprites for the 6 winter preserve categories aligned cleanly on the two oak shelf ledges
		var shelf_slots: Array[Dictionary] = [
			{"key": "jam_jars", "tex": TEX_PANTRY_JAM_JARS, "cx": -17.0, "base_y": -39.0, "w": 16.0, "h": 14.5},
			{"key": "dried_nuts", "tex": TEX_PANTRY_DRIED_BASKET, "cx": 0.0, "base_y": -39.0, "w": 16.0, "h": 15.0},
			{"key": "autumn_jelly", "tex": TEX_PANTRY_AUTUMN_JELLY, "cx": 17.0, "base_y": -39.0, "w": 14.0, "h": 16.0},
			{"key": "potato_shrooms", "tex": TEX_PANTRY_POTATOES_SHROOMS, "cx": -17.0, "base_y": -12.0, "w": 16.0, "h": 14.0},
			{"key": "frost_berries", "tex": TEX_PANTRY_FROST_BERRIES, "cx": 0.0, "base_y": -12.0, "w": 16.0, "h": 14.0},
			{"key": "honey_herbs", "tex": TEX_PANTRY_HONEY_HERBS, "cx": 17.0, "base_y": -12.0, "w": 16.0, "h": 13.5},
		]

		for slot_def: Dictionary in shelf_slots:
			var slot_key: String = str(slot_def.get("key", ""))
			var slot_stock: int = maxi(0, int(FluffSystem.winter_pantry_stocks.get(slot_key, 0)))
			var cx: float = float(slot_def.get("cx", 0.0))
			var base_y: float = float(slot_def.get("base_y", -12.0))
			var sw: float = float(slot_def.get("w", 16.0))
			var sh_px: float = float(slot_def.get("h", 14.0))
			var slot_tex: Texture2D = slot_def.get("tex", null) as Texture2D

			if slot_stock > 0 and slot_tex != null:
				# Soft shelf contact shadow under stocked preserve
				_px(cx - sw * 0.42, base_y - 1.5, sw * 0.84, 2.0, Color(0.08, 0.04, 0.02, 0.45))
				var dst := Rect2(roundf(cx - sw * 0.5), roundf(base_y - sh_px), sw, sh_px)
				draw_texture_rect(slot_tex, dst, false)
				if slot_stock >= 6:
					# Tiny golden fullness glisten when shelf category is fully stocked
					var full_tw: float = 0.65 + 0.35 * sin(_clock * 4.2 + cx * 0.15)
					_px(cx + sw * 0.30, base_y - sh_px + 1.0, 2.0, 2.0, Color(1.0, 0.94, 0.54, full_tw))

		# Floating warm amber firefly motes across the cellar rack
		for m_i in range(3):
			var mp: float = fmod(_clock * 0.42 + float(m_i) * 0.33, 1.0)
			var mx: float = -22.0 + float(m_i) * 22.0 + sin(_clock * 2.1 + float(m_i) * 2.0) * 5.0
			var my: float = -18.0 - mp * 38.0
			var ma: float = sin(mp * PI) * 0.82
			draw_circle(Vector2(mx, my), 3.0, Color(1.0, 0.86, 0.38, ma * 0.34))
			_px(mx, my, 1.0, 1.0, Color(1.0, 0.96, 0.72, ma))

		# Festive golden sparkle shimmer when readiness_pct >= 100
		if is_festive:
			var shimmer_a: float = 0.20 + 0.12 * sin(_clock * 3.4)
			draw_rect(Rect2(-40.0, -70.0, 80.0, 2.0), Color(1.0, 0.90, 0.44, shimmer_a * 2.4))
			for s_i in range(5):
				var sp: float = fmod(_clock * 0.72 + float(s_i) * 0.20, 1.0)
				var sx: float = -34.0 + float(s_i) * 17.0 + sin(_clock * 2.6 + float(s_i) * 1.4) * 2.5
				var sy: float = -64.0 - sp * 14.0
				var sa: float = sin(sp * PI) * 0.95
				_draw_star4(Vector2(sx, sy), 2.4 if (s_i % 2 == 0) else 1.7, Color(1.0, 0.92, 0.48, sa))


class ThermalBathInteractable extends StaticBody2D:
	var owner_dungeon: UndergroundDungeonScene
	var _burst: CPUParticles2D

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0

		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(44.0, 18.0)
		col.shape = sh
		col.position = Vector2(0.0, -6.0)
		add_child(col)

		var spr := Sprite2D.new()
		spr.texture = TEX_THERMAL_TUB
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.scale = Vector2(0.84, 0.84)
		spr.position = Vector2(0.0, -22.0)
		add_child(spr)

		# Rising pixel steam wisps (negative gravity)
		var steam := CPUParticles2D.new()
		steam.position = Vector2(0.0, -32.0)
		steam.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		steam.emission_rect_extents = Vector2(18.0, 5.0)
		steam.amount = 14
		steam.lifetime = 1.9
		steam.gravity = Vector2(1.8, -14.0)
		steam.initial_velocity_min = 2.0
		steam.initial_velocity_max = 6.0
		steam.scale_amount_min = 1.4
		steam.scale_amount_max = 2.6
		steam.color = Color(0.92, 0.99, 1.0, 0.62)
		SparkleFx.style(steam, "steam")
		steam.emitting = true
		add_child(steam)

		_burst = CPUParticles2D.new()
		_burst.position = Vector2(0.0, -36.0)
		_burst.one_shot = true
		_burst.emitting = false
		_burst.explosiveness = 0.86
		_burst.amount = 30
		_burst.lifetime = 1.3
		_burst.gravity = Vector2(0.0, -14.0)
		_burst.initial_velocity_min = 18.0
		_burst.initial_velocity_max = 44.0
		_burst.spread = 180.0
		_burst.scale_amount_min = 1.6
		_burst.scale_amount_max = 3.0
		_burst.color = Color(0.76, 0.97, 1.0, 0.95)
		SparkleFx.style(_burst, "star")
		add_child(_burst)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ash := CircleShape2D.new()
		ash.radius = 38.0
		acol.shape = ash
		acol.position = Vector2(0.0, 2.0)
		area.add_child(acol)
		add_child(area)

	func play_bubble_burst() -> void:
		if _burst != null:
			_burst.restart()
			_burst.emitting = true

	func get_prompt() -> String:
		if owner_dungeon != null and owner_dungeon.is_trepuh_following():
			return "[E] Искупать Королевского трепуха в тёплой баньке!"
		var v: String = DataRegistry.loc("PROMPT_DUNGEON_THERMAL_BATH")
		return "[E] Погреться в Подземной баньке" if (v.is_empty() or v == "PROMPT_DUNGEON_THERMAL_BATH") else v

	func interact(p: Node) -> void:
		if owner_dungeon != null:
			owner_dungeon.interact_thermal_bath(self, p)


class GlowMushroomCluster extends StaticBody2D:
	var item_id: String = "chanterelle_shroom"
	var flip_h: bool = false
	var harvested: bool = false

	var _sprite: Sprite2D
	var _spores: CPUParticles2D
	var _burst: CPUParticles2D

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0

		var col := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = 10.0
		col.shape = sh
		col.position = Vector2(0.0, -3.0)
		add_child(col)

		_sprite = Sprite2D.new()
		_sprite.texture = TEX_GLOW_SHROOMS
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_sprite.flip_h = flip_h
		_sprite.scale = Vector2(0.70, 0.70)
		_sprite.position = Vector2(0.0, -20.0)
		add_child(_sprite)

		_spores = CPUParticles2D.new()
		_spores.position = Vector2(0.0, -22.0)
		_spores.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		_spores.emission_sphere_radius = 14.0
		_spores.amount = 7
		_spores.lifetime = 2.1
		_spores.gravity = Vector2(0.0, -5.5)
		_spores.initial_velocity_min = 1.5
		_spores.initial_velocity_max = 4.5
		_spores.scale_amount_min = 1.0
		_spores.scale_amount_max = 1.8
		_spores.color = Color(0.48, 0.98, 0.92, 0.86)
		SparkleFx.style(_spores, "orb")
		_spores.emitting = true
		add_child(_spores)

		_burst = CPUParticles2D.new()
		_burst.position = Vector2(0.0, -20.0)
		_burst.one_shot = true
		_burst.emitting = false
		_burst.explosiveness = 0.88
		_burst.amount = 14
		_burst.lifetime = 0.85
		_burst.gravity = Vector2(0.0, -8.0)
		_burst.initial_velocity_min = 14.0
		_burst.initial_velocity_max = 30.0
		_burst.spread = 180.0
		_burst.scale_amount_min = 1.3
		_burst.scale_amount_max = 2.2
		_burst.color = Color(0.68, 1.0, 0.94, 0.96)
		SparkleFx.style(_burst, "sparkle")
		add_child(_burst)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ash := CircleShape2D.new()
		ash.radius = 28.0
		acol.shape = ash
		acol.position = Vector2(0.0, -4.0)
		area.add_child(acol)
		add_child(area)

	func _resolve_yield_item_id() -> String:
		if not DataRegistry.get_item(item_id).is_empty():
			return item_id
		return "glow_rain_shroom"

	func _item_display_name(yid: String) -> String:
		var idef: Dictionary = DataRegistry.get_item(yid)
		var nk: String = str(idef.get("name_key", yid))
		var v: String = DataRegistry.loc(nk)
		return "Лунный гриб" if (v.is_empty() or v == nk) else v

	func get_prompt() -> String:
		if harvested:
			return ""
		var yid: String = _resolve_yield_item_id()
		return "[E] Собрать: %s" % _item_display_name(yid)

	func interact(p: Node) -> void:
		if harvested:
			EventBus.toast_message.emit("Лунные грибы здесь уже собраны — новые подрастут к следующему визиту!")
			return
		harvested = true
		var yid: String = _resolve_yield_item_id()
		var got: int = FluffSystem.forage_item(yid)
		var iname: String = _item_display_name(yid)
		if _sprite != null:
			_sprite.modulate = Color(0.70, 0.78, 0.86, 0.78)
			_sprite.scale = Vector2(0.62, 0.56)
		if _spores != null:
			_spores.amount = 3
		if _burst != null:
			_burst.restart()
			_burst.emitting = true
		AudioSystem.play_pickup()
		ForageNode.spawn_floating_pickup(get_parent(), global_position + Vector2(0.0, -24.0), ("★ +%d %s!" if got > 1 else "+%d %s") % [got, iname], got > 1)
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("pick", 0.75, global_position)


class UndergroundGemPickup extends Node2D:
	var owner_dungeon: UndergroundDungeonScene
	var gem_id: String = "gem_crystal"
	var item_id: String = "rock_crystal"
	var gem_tex: Texture2D
	var glow_color: Color = Color(0.76, 0.94, 1.0)
	var is_rainbow: bool = false
	var collected: bool = false

	var _clock: float = 0.0
	var _sprite: Sprite2D
	var _sparkle: CPUParticles2D
	var _area: Area2D

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	func _ready() -> void:
		_sprite = Sprite2D.new()
		_sprite.texture = gem_tex
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_sprite.scale = Vector2(0.68, 0.68)
		_sprite.position = Vector2(0.0, -10.0)
		add_child(_sprite)

		_sparkle = CPUParticles2D.new()
		_sparkle.position = Vector2(0.0, -10.0)
		_sparkle.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		_sparkle.emission_sphere_radius = 9.0
		_sparkle.amount = 6
		_sparkle.lifetime = 1.5
		_sparkle.gravity = Vector2(0.0, -5.0)
		_sparkle.scale_amount_min = 0.9
		_sparkle.scale_amount_max = 1.6
		_sparkle.color = glow_color
		SparkleFx.style(_sparkle, "sparkle")
		_sparkle.emitting = not collected
		add_child(_sparkle)

		_area = Area2D.new()
		_area.collision_layer = 4
		_area.collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = 24.0
		col.shape = sh
		_area.add_child(col)
		add_child(_area)

		set_collected_state(collected)

	func get_active_color() -> Color:
		if is_rainbow:
			return Color.from_hsv(fmod(_clock * 0.28, 1.0), 0.55, 1.0, 1.0)
		return glow_color

	func set_collected_state(is_done: bool) -> void:
		collected = is_done
		visible = not is_done
		if _sparkle != null:
			_sparkle.emitting = not is_done
		if _area != null:
			_area.set_deferred("monitorable", not is_done)

	func _process(delta: float) -> void:
		if collected:
			return
		_clock += delta
		if _sprite != null:
			_sprite.position.y = -10.0 + sin(_clock * 3.2) * 2.4
		if is_rainbow and _sparkle != null:
			_sparkle.color = get_active_color()
		queue_redraw()

	func _draw() -> void:
		if collected:
			return
		var c: Color = get_active_color()
		var pulse: float = 0.5 + 0.5 * sin(_clock * 4.0)
		draw_set_transform(Vector2(0.0, 1.0), 0.0, Vector2(1.0, 0.45))
		draw_circle(Vector2.ZERO, 9.0, Color(0.06, 0.04, 0.03, 0.34))
		draw_arc(Vector2.ZERO, 10.0 + pulse * 2.0, 0.0, TAU, 18, Color(c.r, c.g, c.b, 0.35 + 0.25 * pulse), 1.2)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func get_prompt() -> String:
		if collected:
			return ""
		var idef: Dictionary = DataRegistry.get_item(item_id)
		var fallback_name: String = "Подземный самоцвет"
		match item_id:
			"rock_crystal":
				fallback_name = "Горный хрусталь"
			"garnet_gem":
				fallback_name = "Гранат"
			"amethyst_gem":
				fallback_name = "Аметист"
			"rainbow_pebble":
				fallback_name = "Радужный камешек"
		var nk: String = str(idef.get("name_key", item_id))
		var v: String = DataRegistry.loc(nk)
		var iname: String = fallback_name if (v.is_empty() or v == nk) else v
		return "[E] Подобрать самоцвет: %s" % iname

	func interact(p: Node) -> void:
		if collected or owner_dungeon == null:
			return
		owner_dungeon.collect_gem(self, p)


class IronCatacombsGrateInteractable extends StaticBody2D:
	var _clock: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0

		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(44.0, 10.0)
		col.shape = sh
		col.position = Vector2(0.0, 1.0)
		add_child(col)

		var spr := Sprite2D.new()
		spr.texture = TEX_IRON_GRATE
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.scale = Vector2(0.76, 0.76)
		spr.position = Vector2(0.0, -20.0)
		add_child(spr)

		var wisps := CPUParticles2D.new()
		wisps.position = Vector2(0.0, -18.0)
		wisps.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		wisps.emission_sphere_radius = 9.0
		wisps.amount = 7
		wisps.lifetime = 1.7
		wisps.gravity = Vector2(0.0, -5.0)
		wisps.scale_amount_min = 0.9
		wisps.scale_amount_max = 1.8
		wisps.color = Color(0.36, 0.92, 1.0, 0.84)
		SparkleFx.style(wisps, "orb")
		wisps.emitting = true
		add_child(wisps)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ash := CircleShape2D.new()
		ash.radius = 34.0
		acol.shape = ash
		acol.position = Vector2(0.0, -10.0)
		area.add_child(acol)
		add_child(area)

	func _process(delta: float) -> void:
		_clock += delta
		queue_redraw()

	func _draw() -> void:
		var flicker: float = 0.55 + 0.45 * sin(_clock * 6.5) * cos(_clock * 2.7)
		var spark_pos := Vector2(0.0, -18.0 + sin(_clock * 2.1) * 1.2)
		draw_circle(spark_pos, 8.0 + flicker * 3.0, Color(0.28, 0.88, 1.0, 0.22 * flicker))
		draw_circle(spark_pos, 3.2, Color(0.72, 0.98, 1.0, 0.85 * flicker))
		draw_rect(Rect2(floorf(spark_pos.x) - 1.0, floorf(spark_pos.y) - 1.0, 2.0, 2.0), Color(1.0, 1.0, 1.0, 0.95 * flicker))

	func get_prompt() -> String:
		var v: String = DataRegistry.loc("PROMPT_DUNGEON_IRON_GRATE")
		return "[E] Заглянуть за железную решётку катакомб" if (v.is_empty() or v == "PROMPT_DUNGEON_IRON_GRATE") else v

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("peek", 0.9, global_position)
		AudioSystem.play_flute_note(659.25, 0.44, 0.16)
		if not DataRegistry.get_dialogue("dungeon_iron_grate_egg").is_empty():
			EventBus.dialogue_requested.emit("dungeon_iron_grate_egg", self)
		else:
			EventBus.toast_message.emit("За старой железной решёткой мерцает голубая искра — эхо глухих катакомб шепчет древние тайны...")


class RootHeartShrineInteractable extends StaticBody2D:
	var owner_dungeon: UndergroundDungeonScene
	var lit_stone_flags: Array[bool] = [false, false, false, false]
	var is_awakened: bool = false

	var _clock: float = 0.0
	var _aura_particles: CPUParticles2D
	var _awaken_burst: CPUParticles2D

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0

		var col := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = 18.0
		col.shape = sh
		col.position = Vector2(0.0, -6.0)
		add_child(col)

		var spr := Sprite2D.new()
		spr.texture = TEX_ROOT_SHRINE
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.scale = Vector2(1.05, 1.05)
		spr.position = Vector2(0.0, -38.0)
		add_child(spr)

		_aura_particles = CPUParticles2D.new()
		_aura_particles.position = Vector2(0.0, -60.0)
		_aura_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		_aura_particles.emission_sphere_radius = 24.0
		_aura_particles.amount = 16
		_aura_particles.lifetime = 2.3
		_aura_particles.gravity = Vector2(0.0, -9.0)
		_aura_particles.initial_velocity_min = 3.0
		_aura_particles.initial_velocity_max = 9.0
		_aura_particles.scale_amount_min = 1.1
		_aura_particles.scale_amount_max = 2.2
		_aura_particles.color = Color(1.0, 0.92, 0.50, 0.90)
		SparkleFx.style(_aura_particles, "star")
		_aura_particles.emitting = true
		add_child(_aura_particles)

		_awaken_burst = CPUParticles2D.new()
		_awaken_burst.position = Vector2(0.0, -58.0)
		_awaken_burst.one_shot = true
		_awaken_burst.emitting = false
		_awaken_burst.explosiveness = 0.92
		_awaken_burst.amount = 44
		_awaken_burst.lifetime = 1.6
		_awaken_burst.gravity = Vector2(0.0, -14.0)
		_awaken_burst.initial_velocity_min = 24.0
		_awaken_burst.initial_velocity_max = 68.0
		_awaken_burst.spread = 180.0
		_awaken_burst.scale_amount_min = 1.8
		_awaken_burst.scale_amount_max = 3.4
		SparkleFx.style(_awaken_burst, "star")
		var grad := Gradient.new()
		grad.set_color(0, Color(1.0, 0.98, 0.78, 1.0))
		grad.add_point(0.5, Color(1.0, 0.84, 0.34, 0.95))
		grad.set_color(grad.get_point_count() - 1, Color(0.64, 1.0, 0.62, 0.0))
		_awaken_burst.color_ramp = grad
		add_child(_awaken_burst)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ash := CircleShape2D.new()
		ash.radius = 46.0
		acol.shape = ash
		acol.position = Vector2(0.0, -6.0)
		area.add_child(acol)
		add_child(area)

	func sync_state(flags: Array[bool], awakened: bool) -> void:
		lit_stone_flags = flags.duplicate()
		is_awakened = awakened
		if _aura_particles != null:
			_aura_particles.amount = 24 if is_awakened else 10
			_aura_particles.color = Color(1.0, 0.92, 0.48, 0.95) if is_awakened else Color(0.76, 0.96, 0.62, 0.78)
		queue_redraw()

	func play_awaken_burst() -> void:
		if _awaken_burst != null:
			_awaken_burst.restart()
			_awaken_burst.emitting = true

	func _process(delta: float) -> void:
		_clock += delta
		queue_redraw()

	func _draw() -> void:
		var heart_center := Vector2(0.0, -62.0)
		var pulse: float = 0.5 + 0.5 * sin(_clock * (3.2 if is_awakened else 1.8))

		# Radiant Heart Crystal halo
		if is_awakened:
			draw_circle(heart_center, 26.0 + pulse * 5.0, Color(1.0, 0.90, 0.44, 0.22 + 0.12 * pulse))
			draw_arc(heart_center, 24.0 + pulse * 2.5, 0.0, TAU, 28, Color(1.0, 0.95, 0.66, 0.55), 1.4)
		else:
			draw_circle(heart_center, 15.0 + pulse * 2.0, Color(0.74, 0.98, 0.56, 0.12 + 0.06 * pulse))

		# 4 orbiting miniature crystal wisps around the Heart Crystal
		var wisp_cols: Array[Color] = [
			Color(1.0, 0.90, 0.42),
			Color(0.52, 0.92, 1.0),
			Color(1.0, 0.46, 0.36),
			Color.from_hsv(fmod(_clock * 0.26, 1.0), 0.56, 1.0),
		]
		var orbit_speed: float = 1.65 if is_awakened else 1.05
		for i in range(4):
			var ang: float = _clock * orbit_speed + float(i) * PI * 0.5
			var pos: Vector2 = heart_center + Vector2(cos(ang) * 26.0, sin(ang) * 12.0)
			var is_lit: bool = i < lit_stone_flags.size() and lit_stone_flags[i]
			if is_lit or is_awakened:
				var c: Color = wisp_cols[i]
				draw_circle(pos, 5.2 + pulse * 1.4, Color(c.r, c.g, c.b, 0.30))
				var diamond := PackedVector2Array([
					pos + Vector2(0.0, -3.5),
					pos + Vector2(2.8, 0.0),
					pos + Vector2(0.0, 3.5),
					pos + Vector2(-2.8, 0.0),
				])
				draw_colored_polygon(diamond, c)
				draw_rect(Rect2(floorf(pos.x), floorf(pos.y) - 1.0, 1.0, 1.0), Color(1.0, 1.0, 1.0, 0.95))
			else:
				draw_arc(pos, 2.2, 0.0, TAU, 10, Color(0.62, 0.66, 0.60, 0.45), 1.0)

	func get_prompt() -> String:
		if is_awakened:
			var va: String = DataRegistry.loc("PROMPT_DUNGEON_SHRINE_AWAKENED")
			return "[E] Коснуться Пробуждённого Сердца Корней" if (va.is_empty() or va == "PROMPT_DUNGEON_SHRINE_AWAKENED") else va
		var lit_count: int = 0
		for b: bool in lit_stone_flags:
			if b:
				lit_count += 1
		if lit_count >= 4:
			var vr: String = DataRegistry.loc("PROMPT_DUNGEON_SHRINE_AWAKEN")
			return "[E] Пробудить Корневое Святилище Древних!" if (vr.is_empty() or vr == "PROMPT_DUNGEON_SHRINE_AWAKEN") else vr
		return "[E] Осмотреть Сердце Корней (%d / 4 камней)" % lit_count

	func interact(p: Node) -> void:
		if owner_dungeon != null:
			owner_dungeon.interact_root_shrine(self, p)


class DeepBurrowsPortalInteractable extends StaticBody2D:
	var owner_dungeon: UndergroundDungeonScene
	var _clock: float = 0.0
	var _sprite: Sprite2D
	var _sparkles: CPUParticles2D
	var _burst: CPUParticles2D

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0

		var col := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = 15.0
		col.shape = sh
		col.position = Vector2(0.0, -5.0)
		add_child(col)

		_sprite = Sprite2D.new()
		_sprite.texture = TEX_DEEP_PORTAL
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_sprite.scale = Vector2(0.78, 0.78)
		_sprite.position = Vector2(0.0, -10.0)
		add_child(_sprite)

		_sparkles = CPUParticles2D.new()
		_sparkles.position = Vector2(0.0, -10.0)
		_sparkles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		_sparkles.emission_sphere_radius = 17.0
		_sparkles.amount = 12
		_sparkles.lifetime = 2.0
		_sparkles.gravity = Vector2(0.0, -11.0)
		_sparkles.initial_velocity_min = 2.0
		_sparkles.initial_velocity_max = 7.0
		_sparkles.scale_amount_min = 1.1
		_sparkles.scale_amount_max = 2.1
		SparkleFx.style(_sparkles, "sparkle")
		var s_grad := Gradient.new()
		s_grad.set_color(0, Color(0.42, 0.96, 1.0, 0.95))
		s_grad.add_point(0.55, Color(0.76, 0.56, 1.0, 0.86))
		s_grad.set_color(s_grad.get_point_count() - 1, Color(0.62, 0.94, 1.0, 0.0))
		_sparkles.color_ramp = s_grad
		_sparkles.emitting = true
		add_child(_sparkles)

		_burst = CPUParticles2D.new()
		_burst.position = Vector2(0.0, -12.0)
		_burst.one_shot = true
		_burst.emitting = false
		_burst.explosiveness = 0.90
		_burst.amount = 28
		_burst.lifetime = 0.95
		_burst.gravity = Vector2(0.0, -14.0)
		_burst.initial_velocity_min = 18.0
		_burst.initial_velocity_max = 48.0
		_burst.spread = 180.0
		_burst.scale_amount_min = 1.4
		_burst.scale_amount_max = 2.6
		SparkleFx.style(_burst, "star")
		var b_grad := Gradient.new()
		b_grad.set_color(0, Color(0.60, 0.98, 1.0, 1.0))
		b_grad.add_point(0.5, Color(0.84, 0.62, 1.0, 0.92))
		b_grad.set_color(b_grad.get_point_count() - 1, Color(1.0, 0.92, 0.62, 0.0))
		_burst.color_ramp = b_grad
		add_child(_burst)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ash := CircleShape2D.new()
		ash.radius = 38.0
		acol.shape = ash
		acol.position = Vector2(0.0, -4.0)
		area.add_child(acol)
		add_child(area)

	func _process(delta: float) -> void:
		_clock += delta
		queue_redraw()

	func _draw() -> void:
		var awakened: bool = owner_dungeon != null and owner_dungeon.is_shrine_awakened()
		var pulse: float = 0.5 + 0.5 * sin(_clock * (3.2 if awakened else 2.2))
		var boost: float = 1.25 if awakened else 1.0
		var c_pos := Vector2(0.0, -9.0)
		var cyan_c := Color(0.38, 0.95, 1.0, clampf((0.18 + 0.12 * pulse) * boost, 0.0, 0.65))
		var viol_c := Color(0.74, 0.50, 1.0, clampf((0.20 + 0.12 * (1.0 - pulse)) * boost, 0.0, 0.65))

		draw_set_transform(c_pos, 0.0, Vector2(1.0, 0.82))
		draw_circle(Vector2.ZERO, 34.0 + pulse * 3.5, Color(0.46, 0.82, 1.0, 0.12 * boost))
		draw_arc(Vector2.ZERO, 31.0 + pulse * 2.0, 0.0, TAU, 32, cyan_c, 1.6)
		draw_arc(Vector2.ZERO, 24.0 + (1.0 - pulse) * 2.0, _clock * 0.9, _clock * 0.9 + PI * 1.45, 24, viol_c, 1.4)
		for i in range(4):
			var ang: float = _clock * 1.2 + float(i) * PI * 0.5
			var sp := Vector2(cos(ang), sin(ang)) * (29.0 + pulse * 2.0)
			var col := Color(0.68, 0.98, 1.0, 0.80) if (i % 2 == 0) else Color(0.84, 0.66, 1.0, 0.80)
			draw_circle(sp, 2.0, col)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func get_prompt() -> String:
		var max_d_var: Variant = FluffSystem.get("deep_burrow_max_depth")
		var max_d: int = int(max_d_var) if max_d_var != null else 0
		return "[E] Спуститься в Бесконечные Корневые Норы (Рекорд: гл. %d)" % max_d

	func interact(p: Node) -> void:
		if _burst != null:
			_burst.restart()
			_burst.emitting = true
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("peek", 0.55, global_position)
		AudioSystem.play_pickup()
		AudioSystem.play_flute_note(783.99, 0.36, 0.16)
		EventBus.travel_requested.emit("endless_burrows", Vector2.ZERO)


func _ready() -> void:
	_build_backdrop()
	_build_bounds()

	_ysort = Node2D.new()
	_ysort.name = "YSort"
	_ysort.y_sort_enabled = true
	add_child(_ysort)

	_spawn_chambers()
	_finalize_shadows()
	_spawn_player()
	_build_foreground_fx()
	_build_dungeon_hud()

	var overlay := get_tree().root.get_node_or_null("Main/LightingLayer/LightingOverlay") as ColorRect
	if overlay != null:
		_light_mat = overlay.material as ShaderMaterial

	EventBus.ui_modal_changed.connect(_on_ui_modal_changed)
	EventBus.zoom_delta_requested.connect(_on_zoom_delta_requested)
	EventBus.time_updated.connect(_on_time_updated)
	EventBus.game_loaded.connect(_on_game_loaded)
	EventBus.dungeon_progress_changed.connect(_on_dungeon_progress_changed)

	FluffSystem.mark_dungeon_visited()
	_sync_all_dungeon_state()
	_update_lighting_shader()
	_update_dungeon_hud()
	EventBus.toast_message.emit(_loc_or("ZONE_UNDERGROUND_DUNGEON", "Подземное Попухово · Корневые Ходы"))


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
	if EventBus.game_loaded.is_connected(_on_game_loaded):
		EventBus.game_loaded.disconnect(_on_game_loaded)
	if EventBus.dungeon_progress_changed.is_connected(_on_dungeon_progress_changed):
		EventBus.dungeon_progress_changed.disconnect(_on_dungeon_progress_changed)
	EventBus.interact_prompt_changed.emit("")


func _on_dungeon_progress_changed() -> void:
	_sync_all_dungeon_state()
	_update_dungeon_hud()
	_update_lighting_shader()


func _on_ui_modal_changed(is_blocking: bool) -> void:
	_ui_locked = is_blocking


func _on_zoom_delta_requested(delta: float) -> void:
	_apply_zoom(_zoom_level + delta)


func _on_time_updated(_h: float, _phase: String, _is_night: bool) -> void:
	_update_lighting_shader()


func _on_game_loaded() -> void:
	_trepuh_following = false
	_sync_all_dungeon_state()
	_update_dungeon_hud()
	_update_lighting_shader()


func _build_backdrop() -> void:
	var fallback_bg := ColorRect.new()
	fallback_bg.name = "SubterraneanEarthFallback"
	fallback_bg.color = Color8(44, 31, 24)
	fallback_bg.position = Vector2(-240.0, -180.0)
	fallback_bg.size = Vector2(MAP_W + 480.0, MAP_H + 360.0)
	fallback_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fallback_bg.z_index = -26
	add_child(fallback_bg)

	var backdrop := Sprite2D.new()
	backdrop.name = "DungeonCavernBackdrop"
	backdrop.texture = TEX_BACKDROP
	backdrop.centered = false
	backdrop.position = Vector2.ZERO
	backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	backdrop.z_index = -25
	add_child(backdrop)

	_ambient_fx_layer = CavernAmbientFxLayer.new()
	_ambient_fx_layer.name = "CavernAmbientFxLayer"
	_ambient_fx_layer.z_index = -20
	add_child(_ambient_fx_layer)


func _build_bounds() -> void:
	var walls := StaticBody2D.new()
	walls.name = "DungeonWallColliders"
	walls.collision_layer = 9
	walls.collision_mask = 0

	var wall_rects: Array[Rect2] = [
		# Outer perimeter
		Rect2(-20.0, -20.0, 1000.0, 118.0),    # North wall (y >= 98)
		Rect2(-20.0, 586.0, 1000.0, 74.0),     # South wall (y <= 586)
		Rect2(-20.0, 0.0, 78.0, 640.0),        # West wall (x >= 58)
		Rect2(898.0, 0.0, 82.0, 640.0),        # East wall (x <= 898)
		# North room-divider pillars (90px tunnels at y: 152..242)
		Rect2(284.0, 0.0, 72.0, 152.0),        # Between Cellar & Central Hall
		Rect2(604.0, 0.0, 72.0, 152.0),        # Between Central Hall & Thermal Baths
		# West-Center Root Island & left jut-in (Cellar<->Grotto x: 122..204, Hall<->South x: 444..516)
		Rect2(0.0, 294.0, 122.0, 108.0),
		Rect2(204.0, 294.0, 240.0, 134.0),
		Rect2(288.0, 242.0, 108.0, 64.0),
		# East-Center Root Island & right jut-in (Baths<->Sanctuary x: 752..838)
		Rect2(516.0, 294.0, 236.0, 134.0),
		Rect2(564.0, 242.0, 108.0, 64.0),
		Rect2(838.0, 294.0, 122.0, 108.0),
		# Southern middle earth mound (Grotto<->Sanctuary y: 428..514)
		Rect2(328.0, 516.0, 344.0, 138.0),
		# Upper-right Hot Spring Pool rim
		Rect2(790.0, 90.0, 108.0, 86.0),
	]

	for r: Rect2 in wall_rects:
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = r.size
		col.shape = sh
		col.position = r.position + r.size * 0.5
		walls.add_child(col)
	add_child(walls)


func _spawn_chambers() -> void:
	# === Chamber 1: Центральная развилка и Зал «Нового муха» ===
	_exit_stairs = TravelBackStairs.new()
	_exit_stairs.name = "TravelBackStairs"
	_exit_stairs.position = Vector2(480.0, 134.0)
	_ysort.add_child(_exit_stairs)
	_shadow_entries.append(Vector3(480.0, 136.0, 32.0))

	var earth_npc := DungeonNpcPopushok.new()
	earth_npc.name = "Npc_earth_popuh"
	earth_npc.owner_dungeon = self
	earth_npc.species_id = "earth_popuh"
	earth_npc.dialogue_id = "dungeon_earth_greet"
	earth_npc.is_washed = true
	earth_npc.position = Vector2(414.0, 178.0)
	_ysort.add_child(earth_npc)
	_shadow_entries.append(Vector3(414.0, 180.0, 10.0))

	var lunar_npc := DungeonNpcPopushok.new()
	lunar_npc.name = "Npc_lunar_popuh"
	lunar_npc.owner_dungeon = self
	lunar_npc.species_id = "lunar_popuh"
	lunar_npc.dialogue_id = "dungeon_lunar_greet"
	lunar_npc.is_washed = true
	lunar_npc.position = Vector2(552.0, 186.0)
	_ysort.add_child(lunar_npc)
	_shadow_entries.append(Vector3(552.0, 188.0, 10.0))

	_spawn_enchanted_stone(
		"stone_light", "Камень Света", Vector2(422.0, 244.0),
		Color(1.0, 0.90, 0.44), Color(0.56, 0.44, 0.22), 128.0, false
	)
	_spawn_lore_tablet("tablet_1", 1, Vector2(562.0, 136.0))

	# === Chamber 2: Великая Прохладная Кладовая ===
	_cellar_stash = CellarPeaStashInteractable.new()
	_cellar_stash.name = "CellarPeaStashInteractable"
	_cellar_stash.owner_dungeon = self
	_cellar_stash.position = Vector2(118.0, 152.0)
	_ysort.add_child(_cellar_stash)
	_shadow_entries.append(Vector3(118.0, 153.0, 24.0))

	_spawn_decorative_barrel(Vector2(232.0, 148.0))
	_spawn_enchanted_stone(
		"stone_cold", "Камень Холода", Vector2(174.0, 136.0),
		Color(0.52, 0.92, 1.0), Color(0.32, 0.46, 0.58), 126.0, false
	)
	_spawn_lore_tablet("tablet_2", 2, Vector2(92.0, 232.0))
	_spawn_gem_pickup("gem_crystal", "rock_crystal", TEX_GEM_CRYSTAL, Vector2(246.0, 234.0), Color(0.76, 0.96, 1.0), false)

	_winter_shelves = UndergroundWinterShelvesInteractable.new()
	_winter_shelves.name = "UndergroundWinterShelvesInteractable"
	_winter_shelves.owner_dungeon = self
	_winter_shelves.position = Vector2(174.0, 212.0)
	_ysort.add_child(_winter_shelves)
	_shadow_entries.append(Vector3(174.0, 213.0, 44.0))

	# === Chamber 3: Подземные Зимние Баньки ===
	_thermal_bath = ThermalBathInteractable.new()
	_thermal_bath.name = "ThermalBathInteractable"
	_thermal_bath.owner_dungeon = self
	_thermal_bath.position = Vector2(742.0, 168.0)
	_ysort.add_child(_thermal_bath)
	_shadow_entries.append(Vector3(742.0, 170.0, 30.0))

	_spawn_enchanted_stone(
		"stone_warm", "Рубиновый Камень Тепла", Vector2(824.0, 200.0),
		Color(1.0, 0.44, 0.36), Color(0.54, 0.24, 0.22), 126.0, false
	)
	_spawn_lore_tablet("tablet_3", 3, Vector2(700.0, 128.0))
	_spawn_gem_pickup("gem_garnet", "garnet_gem", TEX_GEM_GARNET, Vector2(868.0, 224.0), Color(1.0, 0.40, 0.46), false)

	# === Chamber 4: Грибной Грот, Кротовьи Норы и Лисий Лабиринт ===
	_elder_mole = ElderMoleNpc.new()
	_elder_mole.name = "ElderMoleNpc"
	_elder_mole.owner_dungeon = self
	_elder_mole.position = Vector2(106.0, 466.0)
	_ysort.add_child(_elder_mole)
	_shadow_entries.append(Vector3(106.0, 467.0, 16.0))

	_gribunchik_npc = DungeonNpcPopushok.new()
	_gribunchik_npc.name = "Npc_gribunchik"
	_gribunchik_npc.owner_dungeon = self
	_gribunchik_npc.species_id = "gribunchik"
	_gribunchik_npc.dialogue_id = "dungeon_gribunchik_greet"
	_gribunchik_npc.is_washed = true
	_gribunchik_npc.position = Vector2(226.0, 452.0)
	_ysort.add_child(_gribunchik_npc)
	_shadow_entries.append(Vector3(226.0, 454.0, 10.0))

	var rescued: bool = is_trepuh_rescued()
	_trepuh_king_npc = DungeonNpcPopushok.new()
	_trepuh_king_npc.name = "Npc_labyrinth_trepuh_king"
	_trepuh_king_npc.owner_dungeon = self
	_trepuh_king_npc.is_labyrinth_trepuh = true
	_trepuh_king_npc.species_id = "labyrinth_trepuh_king"
	_trepuh_king_npc.is_washed = rescued
	_trepuh_king_npc.dialogue_id = "dungeon_trepuh_king_fluffy" if rescued else "dungeon_trepuh_king_shy"
	_trepuh_king_npc.position = TREPUH_RESCUED_POS if rescued else TREPUH_SHY_POS
	_ysort.add_child(_trepuh_king_npc)
	if rescued:
		_trepuh_king_npc.apply_silky_rescued_state(TREPUH_RESCUED_POS, false)

	_spawn_glow_shroom("GlowMushroomCluster_East", "chanterelle_shroom", Vector2(284.0, 444.0), false)
	_spawn_glow_shroom("GlowMushroomCluster_South", "glow_rain_shroom", Vector2(98.0, 544.0), true)
	_spawn_lore_tablet("tablet_4", 4, Vector2(288.0, 544.0))
	_spawn_gem_pickup("gem_amethyst", "amethyst_gem", TEX_GEM_AMETHYST, Vector2(198.0, 412.0), Color(0.80, 0.56, 1.0), false)

	_iron_grate = IronCatacombsGrateInteractable.new()
	_iron_grate.name = "IronCatacombsGrateInteractable"
	_iron_grate.position = Vector2(480.0, 508.0)
	_ysort.add_child(_iron_grate)
	_shadow_entries.append(Vector3(480.0, 510.0, 26.0))

	# === Chamber 5: Корневое Святилище Древних ===
	_root_shrine = RootHeartShrineInteractable.new()
	_root_shrine.name = "RootHeartShrineInteractable"
	_root_shrine.owner_dungeon = self
	_root_shrine.position = SHRINE_POS
	_ysort.add_child(_root_shrine)
	_shadow_entries.append(Vector3(SHRINE_POS.x, SHRINE_POS.y + 4.0, 38.0))

	_spawn_enchanted_stone(
		"stone_rainbow", "Радужный Камень", Vector2(702.0, 488.0),
		Color(0.92, 0.72, 1.0), Color(0.46, 0.38, 0.54), 130.0, true
	)
	_spawn_lore_tablet("tablet_5", 5, Vector2(724.0, 422.0))
	_spawn_lore_tablet("tablet_6", 6, Vector2(852.0, 424.0))
	_spawn_gem_pickup("gem_rainbow", "rainbow_pebble", TEX_GEM_RAINBOW, Vector2(864.0, 488.0), Color(1.0, 0.88, 0.96), true)

	_deep_burrows_portal = DeepBurrowsPortalInteractable.new()
	_deep_burrows_portal.name = "DeepBurrowsPortalInteractable"
	_deep_burrows_portal.owner_dungeon = self
	_deep_burrows_portal.position = Vector2(842.0, 540.0)
	_ysort.add_child(_deep_burrows_portal)
	_shadow_entries.append(Vector3(842.0, 544.0, 30.0))


func _spawn_decorative_barrel(pos: Vector2) -> void:
	var body := StaticBody2D.new()
	body.name = "DecorativeFrostedBarrel"
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = pos

	var col := CollisionShape2D.new()
	var sh := RectangleShape2D.new()
	sh.size = Vector2(34.0, 16.0)
	col.shape = sh
	col.position = Vector2(0.0, -6.0)
	body.add_child(col)

	var spr := Sprite2D.new()
	spr.texture = TEX_CELLAR_BARREL
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.flip_h = true
	spr.scale = Vector2(0.80, 0.80)
	spr.position = Vector2(0.0, -22.0)
	body.add_child(spr)

	_ysort.add_child(body)
	_shadow_entries.append(Vector3(pos.x, pos.y + 1.0, 22.0))


func _spawn_enchanted_stone(
	stone_id: String,
	title: String,
	pos: Vector2,
	lit_col: Color,
	dim_col: Color,
	rad: float,
	rainbow: bool
) -> void:
	var st := EnchantedStoneInteractable.new()
	st.name = "EnchantedStone_" + stone_id
	st.owner_dungeon = self
	st.stone_id = stone_id
	st.stone_title = title
	st.lit_color = lit_col
	st.dim_color = dim_col
	st.light_radius = rad
	st.is_rainbow = rainbow
	st.is_lit = is_stone_lit(stone_id)
	st.position = pos
	_ysort.add_child(st)
	_stone_nodes.append(st)
	_shadow_entries.append(Vector3(pos.x, pos.y + 1.0, 14.0))


func _spawn_lore_tablet(tablet_id: String, num: int, pos: Vector2) -> void:
	var tab := LoreTabletInteractable.new()
	tab.name = "LoreTablet_" + tablet_id
	tab.owner_dungeon = self
	tab.tablet_id = tablet_id
	tab.tablet_num = num
	tab.is_read = is_tablet_read(tablet_id)
	tab.position = pos
	_ysort.add_child(tab)
	_tablet_nodes.append(tab)
	_shadow_entries.append(Vector3(pos.x, pos.y + 1.0, 16.0))


func _spawn_gem_pickup(
	gem_id: String,
	item_id: String,
	tex: Texture2D,
	pos: Vector2,
	col: Color,
	rainbow: bool
) -> void:
	var gem := UndergroundGemPickup.new()
	gem.name = "GemPickup_" + gem_id
	gem.owner_dungeon = self
	gem.gem_id = gem_id
	gem.item_id = item_id
	gem.gem_tex = tex
	gem.glow_color = col
	gem.is_rainbow = rainbow
	gem.collected = is_gem_collected(gem_id)
	gem.position = pos
	_ysort.add_child(gem)
	_gem_nodes.append(gem)


func _spawn_glow_shroom(node_name: String, yield_item: String, pos: Vector2, flipped: bool) -> void:
	var shroom := GlowMushroomCluster.new()
	shroom.name = node_name
	shroom.item_id = yield_item
	shroom.flip_h = flipped
	shroom.position = pos
	_ysort.add_child(shroom)
	_shroom_nodes.append(shroom)
	_shadow_entries.append(Vector3(pos.x, pos.y + 2.0, 19.0))


func _finalize_shadows() -> void:
	var sh := CavernShadowLayer.new()
	sh.name = "CavernShadowLayer"
	sh.z_index = -17
	sh.entries = _shadow_entries
	add_child(sh)


func _spawn_player() -> void:
	player = PlayerPopushok.new()
	player.name = "PlayerPopushok"
	player.indoor_mode = true
	player.position = Vector2(480.0, 198.0)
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
	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_on_viewport_size_changed):
		vp.size_changed.connect(_on_viewport_size_changed)


func _on_viewport_size_changed() -> void:
	_apply_zoom(_zoom_level)


func _build_foreground_fx() -> void:
	_foreground_fx_layer = CavernForegroundFxLayer.new()
	_foreground_fx_layer.name = "CavernForegroundFxLayer"
	_foreground_fx_layer.z_index = 12
	add_child(_foreground_fx_layer)

	# Rising turquoise thermal steam over upper-right hot spring pool
	var pool_steam := CPUParticles2D.new()
	pool_steam.name = "ThermalPoolSteam"
	pool_steam.z_index = 12
	pool_steam.position = THERMAL_POOL_POS + Vector2(0.0, -6.0)
	pool_steam.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	pool_steam.emission_rect_extents = Vector2(24.0, 12.0)
	pool_steam.amount = 14
	pool_steam.lifetime = 2.4
	pool_steam.gravity = Vector2(2.0, -11.0)
	pool_steam.initial_velocity_min = 1.5
	pool_steam.initial_velocity_max = 5.0
	pool_steam.scale_amount_min = 1.4
	pool_steam.scale_amount_max = 2.6
	pool_steam.color = Color(0.84, 0.98, 1.0, 0.48)
	SparkleFx.style(pool_steam, "steam")
	pool_steam.emitting = true
	add_child(pool_steam)

	# Floating bioluminescent spores across Mushroom Grotto
	var grotto_spores := CPUParticles2D.new()
	grotto_spores.name = "GrottoSporeDrift"
	grotto_spores.z_index = 12
	grotto_spores.position = Vector2(190.0, 494.0)
	grotto_spores.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	grotto_spores.emission_rect_extents = Vector2(120.0, 74.0)
	grotto_spores.amount = 18
	grotto_spores.lifetime = 4.2
	grotto_spores.gravity = Vector2(1.2, -3.5)
	grotto_spores.initial_velocity_min = 1.5
	grotto_spores.initial_velocity_max = 4.5
	grotto_spores.spread = 180.0
	grotto_spores.scale_amount_min = 1.0
	grotto_spores.scale_amount_max = 2.0
	grotto_spores.color = Color(0.54, 0.98, 0.92, 0.62)
	SparkleFx.style(grotto_spores, "orb")
	grotto_spores.emitting = true
	add_child(grotto_spores)

	# Gentle warm golden root fireflies in Central Hall & Sanctuary
	var root_motes := CPUParticles2D.new()
	root_motes.name = "RootSanctuaryMotes"
	root_motes.z_index = 12
	root_motes.position = SHRINE_POS
	root_motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	root_motes.emission_rect_extents = Vector2(100.0, 78.0)
	root_motes.amount = 16
	root_motes.lifetime = 4.0
	root_motes.gravity = Vector2(-0.8, -4.5)
	root_motes.initial_velocity_min = 1.5
	root_motes.initial_velocity_max = 4.5
	root_motes.spread = 180.0
	root_motes.scale_amount_min = 1.1
	root_motes.scale_amount_max = 2.0
	root_motes.color = Color(1.0, 0.90, 0.50, 0.62)
	SparkleFx.style(root_motes, "orb")
	root_motes.emitting = true
	add_child(root_motes)


func _build_dungeon_hud() -> void:
	_hud_layer = CanvasLayer.new()
	_hud_layer.name = "DungeonBannerHudLayer"
	_hud_layer.layer = 6
	add_child(_hud_layer)

	# Left-side compact dark-oak chamber & progress pill directly below Quest card (x = 16, y = 212+)
	_chamber_panel = PanelContainer.new()
	_chamber_panel.name = "DungeonChamberPill"
	_chamber_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chamber_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_chamber_panel.position = Vector2(16.0, 212.0)
	_chamber_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_normal.png", 12, 7))
	_hud_layer.add_child(_chamber_panel)

	var vbox := VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 1)
	_chamber_panel.add_child(vbox)

	_chamber_title_label = PopuhovoTheme.make_label(
		"Подземное Попухово · Зал «Нового муха»",
		12,
		PopuhovoTheme.GOLD_ACCENT,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_chamber_title_label.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_chamber_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chamber_title_label.add_theme_color_override("font_outline_color", Color(0.14, 0.06, 0.02, 0.92))
	_chamber_title_label.add_theme_constant_override("outline_size", 1)
	vbox.add_child(_chamber_title_label)

	_chamber_progress_label = PopuhovoTheme.make_label(
		"Камни: 0/4 · Скрижали: 0/6",
		12,
		PopuhovoTheme.CREAM_LIGHT,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_chamber_progress_label.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_chamber_progress_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chamber_progress_label.add_theme_color_override("font_outline_color", Color(0.14, 0.06, 0.02, 0.90))
	_chamber_progress_label.add_theme_constant_override("outline_size", 1)
	vbox.add_child(_chamber_progress_label)

	# Subtle off-screen directional edge hint (for escorting Trepuh King to Bath or awakening Shrine)
	_edge_hint_panel = PanelContainer.new()
	_edge_hint_panel.name = "DungeonEdgeHintPanel"
	_edge_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_edge_hint_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.20, 0.12, 0.08, 0.90)
	sb.border_color = Color(0.96, 0.80, 0.42, 0.94)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	_edge_hint_panel.add_theme_stylebox_override("panel", sb)
	_edge_hint_panel.visible = false
	_hud_layer.add_child(_edge_hint_panel)

	_edge_hint_label = PopuhovoTheme.make_label("", 13, Color(1.0, 0.94, 0.76), HORIZONTAL_ALIGNMENT_CENTER, true)
	_edge_hint_label.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_edge_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_edge_hint_panel.add_child(_edge_hint_label)


func _get_chamber_name_for_pos(p: Vector2) -> String:
	if p.x < 330.0 and p.y < 350.0:
		return "Великая Прохладная Кладовая"
	if p.x > 625.0 and p.y < 350.0:
		return "Подземные Зимние Баньки"
	if p.x < 365.0 and p.y >= 350.0:
		return "Грибной Грот и Кротовьи Норы"
	if p.x > 645.0 and p.y >= 350.0:
		return "Корневое Святилище Древних"
	if p.y >= 400.0:
		return "Тайный ход у Катакомб"
	return "Зал «Нового муха»"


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


func _update_dungeon_hud() -> void:
	if _chamber_panel == null:
		return
	var dialogue_busy: bool = player != null and player.dialogue_open
	if _ui_locked or dialogue_busy:
		_chamber_panel.visible = false
		if _edge_hint_panel != null:
			_edge_hint_panel.visible = false
		return

	_chamber_panel.visible = true
	_chamber_panel.position = Vector2(16.0, _compute_banner_y())

	var chamber: String = _get_chamber_name_for_pos(player.position if player != null else Vector2(480.0, 198.0))
	if chamber != _last_chamber_name:
		_last_chamber_name = chamber
		if _chamber_title_label != null:
			_chamber_title_label.text = "Подземное Попухово · %s" % chamber

	var lit_cnt: int = get_lit_stone_count()
	var tab_cnt: int = get_read_tablet_count()
	if _chamber_progress_label != null:
		var suffix: String = " · ★ Святилище пробуждено!" if is_shrine_awakened() else ""
		_chamber_progress_label.text = "Камни: %d/4 · Скрижали: %d/6%s" % [lit_cnt, tab_cnt, suffix]
	_chamber_panel.reset_size()
	_update_edge_hint()


func _update_edge_hint() -> void:
	if _edge_hint_panel == null or _cam == null:
		return
	var target: Node2D = null
	var base_hint: String = ""
	if _trepuh_following and _thermal_bath != null:
		target = _thermal_bath
		base_hint = "Подземная банька (для трепуха)"
	elif get_lit_stone_count() >= 4 and not is_shrine_awakened() and _root_shrine != null:
		target = _root_shrine
		base_hint = "Пробудить Сердце Корней"
	if target == null:
		_edge_hint_panel.visible = false
		return

	var vp_size: Vector2 = get_viewport_rect().size
	var cam_center: Vector2 = _cam.get_screen_center_position()
	var screen_pos: Vector2 = (target.global_position - cam_center) * _zoom_level + vp_size * 0.5
	var on_screen: bool = (
		screen_pos.x >= 44.0 and screen_pos.x <= vp_size.x - 44.0
		and screen_pos.y >= 44.0 and screen_pos.y <= vp_size.y - 44.0
	)
	if on_screen:
		_edge_hint_panel.visible = false
		return

	var to_right: bool = screen_pos.x >= vp_size.x * 0.5
	if _edge_hint_label != null:
		_edge_hint_label.text = ("%s →" % base_hint) if to_right else ("← %s" % base_hint)
	_edge_hint_panel.reset_size()
	var pw: float = _edge_hint_panel.size.x
	var ph: float = _edge_hint_panel.size.y
	var bob_x: float = sin(_clock * 3.2) * 3.0
	var clamped_y: float = clampf(screen_pos.y - ph * 0.5, 210.0, maxf(210.0, vp_size.y - 160.0))
	var px: float = (vp_size.x - pw - 14.0 + bob_x) if to_right else (16.0 - bob_x)
	_edge_hint_panel.position = Vector2(px, clamped_y)
	_edge_hint_panel.visible = true


# === FluffSystem State Sync Helpers ===

func is_trepuh_following() -> bool:
	return _trepuh_following


func is_trepuh_rescued() -> bool:
	return FluffSystem.dungeon_trepuh_rescued


func is_shrine_awakened() -> bool:
	return FluffSystem.dungeon_shrine_awakened


func is_stone_lit(stone_id: String) -> bool:
	return FluffSystem.dungeon_stones_lit.has(stone_id)


func get_lit_stone_flags() -> Array[bool]:
	var flags: Array[bool] = []
	for sid: String in STONE_ORDER:
		flags.append(FluffSystem.dungeon_stones_lit.has(sid))
	return flags


func get_lit_stone_count() -> int:
	return FluffSystem.dungeon_stones_lit.size()


func is_tablet_read(tablet_id: String) -> bool:
	return FluffSystem.dungeon_tablets_read.has(tablet_id)


func get_read_tablet_count() -> int:
	return FluffSystem.dungeon_tablets_read.size()


func is_gem_collected(gem_id: String) -> bool:
	return FluffSystem.dungeon_gems_found.has(gem_id)


func _sync_all_dungeon_state() -> void:
	for st: EnchantedStoneInteractable in _stone_nodes:
		if is_instance_valid(st):
			st.set_lit_state(is_stone_lit(st.stone_id), false)
	for tab: LoreTabletInteractable in _tablet_nodes:
		if is_instance_valid(tab):
			tab.is_read = is_tablet_read(tab.tablet_id)
			tab.sync_visual()
	for gem: UndergroundGemPickup in _gem_nodes:
		if is_instance_valid(gem):
			gem.set_collected_state(is_gem_collected(gem.gem_id))

	var flags: Array[bool] = get_lit_stone_flags()
	var awakened: bool = is_shrine_awakened()
	if _root_shrine != null and is_instance_valid(_root_shrine):
		_root_shrine.sync_state(flags, awakened)
	if _ambient_fx_layer != null:
		_ambient_fx_layer.lit_stone_flags = flags
		_ambient_fx_layer.shrine_awakened = awakened
		_ambient_fx_layer.queue_redraw()
	if _foreground_fx_layer != null:
		_foreground_fx_layer.shrine_awakened = awakened
		_foreground_fx_layer.queue_redraw()
	if _winter_shelves != null and is_instance_valid(_winter_shelves):
		_winter_shelves.refresh_visual()

	if _trepuh_king_npc != null and is_instance_valid(_trepuh_king_npc):
		if is_trepuh_rescued():
			_trepuh_following = false
			_trepuh_king_npc.apply_silky_rescued_state(TREPUH_RESCUED_POS, false)
		elif not _trepuh_following:
			_trepuh_king_npc.is_following_player = false
			_trepuh_king_npc.is_washed = false
			_trepuh_king_npc.dialogue_id = "dungeon_trepuh_king_shy"
			_trepuh_king_npc.position = TREPUH_SHY_POS
			_trepuh_king_npc._home_pos = TREPUH_SHY_POS
			if _trepuh_king_npc.visual != null:
				_trepuh_king_npc.visual.apply_species(_trepuh_king_npc.species_id)
				_trepuh_king_npc.visual.set_groomed_clean(false)


# === Interactive Handlers ===

func interact_enchanted_stone(stone: EnchantedStoneInteractable, p: Node) -> void:
	if stone == null:
		return
	if p != null and p.has_method("play_interaction_emote"):
		p.play_interaction_emote("lamp", 0.9, stone.global_position)

	if stone.is_lit:
		stone.set_lit_state(true, true)
		AudioSystem.play_pickup()
		FluffSystem.change_fluffiness(3)
		var feel_msg: String = "✦ %s мягко согревает пушок! (+3%% Пушёность)" % stone.stone_title
		match stone.stone_id:
			"stone_light":
				feel_msg = "★ Камень Света дарит тёплый лучик подземного солнца! (+3% Пушёность)"
			"stone_cold":
				feel_msg = "❄ Камень Холода освежает ушки лёгким морозным звоном! (+3% Пушёность)"
			"stone_warm":
				feel_msg = "◆ Рубиновый Камень Тепла укутывает уютом подземных банек! (+3% Пушёность)"
			"stone_rainbow":
				feel_msg = "✦ Радужный Камень рассыпает по шёрстке цветные искорки! (+3% Пушёность)"
		EventBus.toast_message.emit(feel_msg)
		return

	FluffSystem.light_dungeon_stone(stone.stone_id)
	stone.set_lit_state(true, true)
	AudioSystem.play_celebrate_chord()
	_sync_all_dungeon_state()
	_update_dungeon_hud()
	_update_lighting_shader()

	var lit_now: int = get_lit_stone_count()
	if lit_now >= 4:
		EventBus.toast_message.emit("★ %s зажжён! Все 4/4 камней сияют — пора пробудить Сердце Корней! (+1%% Короны)" % stone.stone_title)
	else:
		EventBus.toast_message.emit("✦ %s пробудился и озарил зал! (Камни: %d / 4, +1%% Короны)" % [stone.stone_title, lit_now])


func interact_lore_tablet(tablet: LoreTabletInteractable, p: Node) -> void:
	if tablet == null:
		return
	if p != null and p.has_method("play_interaction_emote"):
		p.play_interaction_emote("study", 0.9, tablet.global_position)
	AudioSystem.play_page_turn()

	var newly_read: bool = FluffSystem.read_dungeon_tablet(tablet.tablet_id)
	tablet.is_read = true
	tablet.sync_visual()
	_update_dungeon_hud()

	var dlg_id: String = "dungeon_" + tablet.tablet_id
	if not DataRegistry.get_dialogue(dlg_id).is_empty():
		EventBus.dialogue_requested.emit(dlg_id, tablet)
		if newly_read:
			EventBus.toast_message.emit("◆ Прочитана древняя скрижаль (%d / 6, +1%% Короны)!" % get_read_tablet_count())
		return

	var fb: String = str(FALLBACK_TABLET_TEXTS.get(tablet.tablet_id, "Древняя подземная скрижаль хранит память Попухово."))
	EventBus.toast_message.emit(fb)


func claim_pea_stash(stash: CellarPeaStashInteractable, p: Node) -> void:
	if p != null and p.has_method("play_interaction_emote"):
		p.play_interaction_emote("pick", 0.85, stash.global_position)

	var claimed: bool = FluffSystem.claim_dungeon_pea_stash()
	if claimed:
		stash.play_sparkle_burst()
		AudioSystem.play_pickup()
		AudioSystem.play_celebrate_chord()
		EventBus.toast_message.emit("★ Из потайной бочки Кладовой: +2 Горошка и +1 Черника!")
	else:
		AudioSystem.play_ui_click()
		EventBus.toast_message.emit("❄ Прохладная Кладовая сегодня уже проверена — припасы остывают до завтра!")


func interact_thermal_bath(bath: ThermalBathInteractable, p: Node) -> void:
	var bath_water_pos: Vector2 = bath.global_position + Vector2(0.0, -26.0)

	# BONUS: If the player coaxed the Labyrinth Trepuh King, hop him right into the big round bath!
	if _trepuh_following and _trepuh_king_npc != null and is_instance_valid(_trepuh_king_npc):
		_trepuh_following = false
		_wash_dungeon_trepuh_in_bath(bath, bath_water_pos, p)
		return

	# Standard cozy thermal soak: leap right into the big round wooden bath, splash & shake dry!
	var do_soak := func() -> void:
		if is_instance_valid(bath):
			bath.play_bubble_burst()
		FluffSystem.change_fluffiness(100)
		FluffSystem.restore_cleanliness(50.0)
		FluffSystem.restore_energy(40.0)
		AudioSystem.play_bubble_pop()
		AudioSystem.play_wash_splash()
		if is_instance_valid(p) and "visual" in p and p.visual != null:
			p.visual.show_speech(DataRegistry.loc("CHIRP_PUFF"))
		EventBus.toast_message.emit("✦ Подземная банька окутала мягким паром! (Пушёность 100%, +50 Чистота, +40 Энергия)")

	if p != null and p.has_method("play_choreographed_spot_action"):
		p.play_choreographed_spot_action(bath_water_pos, "bath", 1.30, "shake_dry", do_soak)
	else:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("bath", 1.15, bath.global_position)
		do_soak.call()


func _wash_dungeon_trepuh_in_bath(bath: ThermalBathInteractable, bath_water_pos: Vector2, p: Node) -> void:
	var king := _trepuh_king_npc
	if king == null or not is_instance_valid(king):
		return
	king.is_following_player = false
	if king.visual != null:
		king.visual.is_moving = false

	var p_node: PlayerPopushok = p as PlayerPopushok if p is PlayerPopushok else null
	if p_node != null:
		p_node.is_animating_action = true
		p_node.velocity = Vector2.ZERO
		if p_node.visual != null:
			p_node.visual.is_moving = false
			p_node.visual.play_action("groom", 1.85, bath_water_pos.x - p_node.global_position.x)
		EventBus.interact_prompt_changed.emit("")

	var start_pos: Vector2 = king.global_position
	var prev_z: int = king.z_index
	king.z_index = 12
	if king.visual != null:
		king.visual.set_facing(bath_water_pos.x - start_pos.x)

	var tw_in := create_tween()
	tw_in.tween_method(func(t: float) -> void:
		if not is_instance_valid(king):
			return
		king.global_position = start_pos.lerp(bath_water_pos, t) + Vector2(0.0, -sin(t * PI) * 12.0)
	, 0.0, 1.0, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw_in.finished

	if is_instance_valid(bath):
		bath.play_bubble_burst()
	AudioSystem.play_bubble_pop()
	AudioSystem.play_wash_splash()
	if is_instance_valid(king) and king.visual != null:
		king.global_position = bath_water_pos
		king.visual.play_action("bath", 1.1)

	await get_tree().create_timer(0.85).timeout

	AudioSystem.play_celebrate_chord()
	FluffSystem.rescue_dungeon_trepuh()
	FluffSystem.change_fluffiness(100)
	FluffSystem.restore_cleanliness(50.0)
	FluffSystem.restore_energy(40.0)
	_update_dungeon_hud()

	if is_instance_valid(king):
		var target_global: Vector2 = (king.get_parent() as Node2D).to_global(TREPUH_RESCUED_POS) if king.get_parent() is Node2D else TREPUH_RESCUED_POS
		king.apply_silky_rescued_state(king.position, true)
		king.global_position = bath_water_pos
		if king.visual != null:
			king.visual.set_facing(target_global.x - bath_water_pos.x)
		var tw_out := create_tween()
		tw_out.tween_method(func(t: float) -> void:
			if not is_instance_valid(king):
				return
			king.global_position = bath_water_pos.lerp(target_global, t) + Vector2(0.0, -sin(t * PI) * 12.0)
		, 0.0, 1.0, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await tw_out.finished
		if is_instance_valid(king):
			king.position = TREPUH_RESCUED_POS
			king._home_pos = TREPUH_RESCUED_POS
			king.z_index = prev_z
			if king.visual != null:
				king.visual.play_action("shake_dry", 0.65)

	if p_node != null and is_instance_valid(p_node):
		p_node.is_animating_action = false
	EventBus.toast_message.emit("★ Ура! Королевский трепух отмылся в Подземной баньке и стал шелковистым пушистиком! (+4% Короны)")


func handle_mole_trade(mole: ElderMoleNpc) -> void:
	var ok: bool = FluffSystem.claim_dungeon_mole_gift()
	if ok:
		mole.play_celebrate()
		AudioSystem.play_celebrate_chord()
		mole.show_speech("Держи глубокие целебные корешки, дружок — они хранят тепло земли!", 3.2)
		EventBus.toast_message.emit("✦ Староста Крот подарил тебе +2 Глубоких целебных корешка!")
	else:
		AudioSystem.play_ui_click()
		mole.show_speech("Мы уже обменялись дарами, заглядывай на чаёк в кротовьи норы!", 3.0)
		EventBus.toast_message.emit("Староста Крот улыбается — его целебные корешки уже у тебя в корзинке!")


func handle_gribunchik_quiz(npc: DungeonNpcPopushok) -> void:
	var newly_done: bool = FluffSystem.complete_gribunchik_quiz()
	if npc != null and is_instance_valid(npc):
		npc.play_sparkle_burst(Color(0.62, 1.0, 0.88, 0.96))
		if npc.visual != null:
			npc.visual.play_action("sing", 1.25)
			npc.visual.show_speech("Гриб-мух! Верный ответ — «не знаешь гриб — не трогай!»", 3.0)
	AudioSystem.play_celebrate_chord()
	if newly_done:
		EventBus.toast_message.emit("★ Викторина Грибунчика пройдена! +2 Лесные лисички и +1 Грибной пирог (+1% Короны)")
	else:
		EventBus.toast_message.emit("✦ Грибунчик хлопает лапками: золотое правило грибника ты помнишь на отлично!")


func _find_coax_treat_id() -> String:
	var preferred: Array[String] = [
		"cloudberry", "strawberry", "blueberry", "raspberry",
		"cranberry", "currant", "lingonberry", "gooseberry",
		"frost_cranberry", "southern_peach", "golden_honeyberry",
		"twilight_berry", "ice_strawberry", "pea",
	]
	for iid: String in preferred:
		if FluffSystem.get_item_count(iid) > 0:
			return iid
	for k in FluffSystem.inventory.keys():
		var item_key: String = str(k)
		if int(FluffSystem.inventory.get(k, 0)) <= 0:
			continue
		var idef: Dictionary = DataRegistry.get_item(item_key)
		if bool(idef.get("is_fruit", false)) or bool(idef.get("is_pea", false)) or str(idef.get("category", "")) == "berry":
			return item_key
	return ""


func start_coax_trepuh_king(npc: DungeonNpcPopushok) -> void:
	if npc == null or not is_instance_valid(npc):
		return
	if npc.is_washed or is_trepuh_rescued():
		if npc.visual != null:
			npc.visual.show_speech("Пиии-мух! Я уже чистый и пушистый!", 2.4)
		return
	if _trepuh_following:
		EventBus.toast_message.emit("Королевский трепух уже идёт за тобой — отведи его в Подземную баньку!")
		return

	var treat_id: String = _find_coax_treat_id()
	var treat_name: String = ""
	if not treat_id.is_empty():
		FluffSystem.remove_item(treat_id, 1)
		var idef: Dictionary = DataRegistry.get_item(treat_id)
		treat_name = _loc_or(str(idef.get("name_key", treat_id)), "ягодка")

	_trepuh_following = true
	npc.is_following_player = true
	npc.play_sparkle_burst(Color(1.0, 0.88, 0.54, 0.94))
	if npc.visual != null:
		npc.visual.play_action("greet", 0.9)
		npc.visual.show_speech("Трр-мух?.. К тёплой водичке? Я пойду следом!", 2.8)
	AudioSystem.play_chirp("wild_trepuh")
	_update_dungeon_hud()

	if not treat_name.is_empty():
		EventBus.toast_message.emit("✦ Королевский трепух принял угощение (%s) и пошёл за тобой! Веди его к Подземной баньке!" % treat_name)
	else:
		EventBus.toast_message.emit("✦ Твои добрые слова растопили его робость — Королевский трепух пошёл за тобой к Подземной баньке!")


func collect_gem(gem: UndergroundGemPickup, p: Node) -> void:
	if gem == null or gem.collected:
		return
	var got_new: bool = FluffSystem.collect_dungeon_gem(gem.gem_id, gem.item_id)
	gem.set_collected_state(true)
	if got_new:
		var idef: Dictionary = DataRegistry.get_item(gem.item_id)
		var iname: String = _loc_or(str(idef.get("name_key", gem.item_id)), "Самоцвет")
		AudioSystem.play_pickup()
		AudioSystem.play_celebrate_chord()
		ForageNode.spawn_floating_pickup(_ysort, gem.global_position + Vector2(0.0, -16.0), "✦ +1 %s!" % iname, true)
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("treasure", 0.9, gem.global_position)
	_update_lighting_shader()


func interact_root_shrine(shrine: RootHeartShrineInteractable, p: Node) -> void:
	if shrine == null:
		return
	if p != null and p.has_method("play_interaction_emote"):
		p.play_interaction_emote("pray", 1.1, shrine.global_position)

	var lit_cnt: int = get_lit_stone_count()
	if lit_cnt < 4:
		AudioSystem.play_flute_note(523.25, 0.42, 0.16)
		if not DataRegistry.get_dialogue("dungeon_shrine_locked").is_empty():
			EventBus.dialogue_requested.emit("dungeon_shrine_locked", shrine)
		EventBus.toast_message.emit("Зажжено зачарованных камней: %d / 4" % lit_cnt)
		return

	var newly_awakened: bool = FluffSystem.awaken_dungeon_shrine()
	if newly_awakened:
		shrine.play_awaken_burst()
		AudioSystem.play_coronation_fanfare()
		_sync_all_dungeon_state()
		_update_dungeon_hud()
		_update_lighting_shader()
	else:
		shrine.play_awaken_burst()
		AudioSystem.play_celebrate_chord()
		FluffSystem.change_fluffiness(15)
		FluffSystem.restore_energy(20.0)

	if not DataRegistry.get_dialogue("dungeon_shrine_awakened").is_empty():
		EventBus.dialogue_requested.emit("dungeon_shrine_awakened", shrine)
	if newly_awakened:
		EventBus.toast_message.emit("★ Корневое Святилище Древних пробудилось! (+6% Короны)")
	else:
		EventBus.toast_message.emit("✦ Пробуждённое Сердце Корней дарит тепло и бодрость! (+15% Пушёность, +20 Энергия)")


# === Zoom, Process & Cozy Subterranean Lighting ===

func _apply_zoom(z: float) -> void:
	var vp: Vector2 = get_viewport_rect().size
	var min_z: float = 1.6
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
	if _ambient_fx_layer != null:
		_ambient_fx_layer.clock = _clock
		_ambient_fx_layer.queue_redraw()
	if _foreground_fx_layer != null:
		_foreground_fx_layer.clock = _clock
		_foreground_fx_layer.queue_redraw()
	_update_dungeon_hud()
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
	var flk: float = (0.91 + 0.09 * sin(_clock * 4.4 + phase_off)) if flickers else 1.0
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

	var awakened: bool = is_shrine_awakened()
	var night_mix: float = 0.60 if awakened else 0.78
	var dusk_mix: float = 0.24
	var vp_size: Vector2 = get_viewport_rect().size
	var virtual_res: Vector2 = vp_size / _zoom_level
	_light_mat.set_shader_parameter("u_virtual_res", virtual_res)
	_light_mat.set_shader_parameter("u_night_mix", night_mix)
	_light_mat.set_shader_parameter("u_dusk_mix", dusk_mix)
	_light_mat.set_shader_parameter("u_wipe_progress", 0.0)

	var cam_center: Vector2 = _cam.get_screen_center_position()
	var candidates: Array[Dictionary] = []

	# 1. Exit stairs warm daylight shaft
	_append_light(candidates, Vector2(480.0, 118.0), 132.0, 1.04, Vector4(1.0, 0.92, 0.70, 1.0), cam_center, true, 0.5)

	# 2. Elder Mole's brass lantern
	if _elder_mole != null and is_instance_valid(_elder_mole):
		_append_light(candidates, _elder_mole.get_lantern_world_pos(), 88.0, 0.90, Vector4(1.0, 0.78, 0.36, 1.0), cam_center, true, 1.4)

	# 3. Thermal Bath ruby soaking tub & turquoise spring pool
	_append_light(candidates, Vector2(742.0, 152.0), 112.0, 0.92, Vector4(1.0, 0.56, 0.42, 1.0), cam_center, true, 2.2)
	_append_light(candidates, THERMAL_POOL_POS, 118.0, 0.92, Vector4(0.42, 0.94, 0.98, 1.0), cam_center, true, 3.1)

	# 4. Cool Cellar frosty ambient lanterns on barrels + warm amber firefly shelf glow
	_append_light(candidates, Vector2(118.0, 134.0), 96.0, 0.78, Vector4(0.62, 0.88, 1.0, 1.0), cam_center, false, 0.0)
	_append_light(candidates, Vector2(232.0, 134.0), 74.0, 0.62, Vector4(0.64, 0.88, 1.0, 1.0), cam_center, false, 0.0)
	if _winter_shelves != null and is_instance_valid(_winter_shelves):
		var shelf_summary: Dictionary = FluffSystem.get_winter_pantry_summary()
		var shelf_pct: int = int(shelf_summary.get("readiness_pct", 0))
		var shelf_rad: float = 96.0 if shelf_pct >= 100 else 78.0
		var shelf_int: float = 0.88 if shelf_pct >= 100 else 0.70
		_append_light(candidates, _winter_shelves.global_position + Vector2(0.0, -28.0), shelf_rad, shelf_int, Vector4(1.0, 0.84, 0.44, 1.0), cam_center, true, 3.6)

	# 5. Moon-Mushroom bioluminescence
	for s_i in range(_shroom_nodes.size()):
		var sh: GlowMushroomCluster = _shroom_nodes[s_i]
		if not is_instance_valid(sh):
			continue
		var s_rad: float = 64.0 if sh.harvested else 98.0
		var s_int: float = 0.56 if sh.harvested else 0.88
		_append_light(candidates, sh.global_position + Vector2(0.0, -16.0), s_rad, s_int, Vector4(0.46, 0.96, 0.92, 1.0), cam_center, true, 4.0 + float(s_i) * 1.7)

	# 6. Iron Catacombs Grate mysterious blue spark
	if _iron_grate != null and is_instance_valid(_iron_grate):
		_append_light(candidates, _iron_grate.global_position + Vector2(0.0, -18.0), 82.0, 0.90, Vector4(0.30, 0.88, 1.0, 1.0), cam_center, true, 5.3)

	# 7. 4 Enchanted Stones (bright elemental beacons when lit, dim glows when unlit)
	for st_i in range(_stone_nodes.size()):
		var st: EnchantedStoneInteractable = _stone_nodes[st_i]
		if not is_instance_valid(st):
			continue
		var c: Color = st.get_active_color()
		var rad: float = st.light_radius if st.is_lit else 54.0
		var inten: float = 1.06 if st.is_lit else 0.48
		_append_light(candidates, st.global_position + Vector2(0.0, -24.0), rad, inten, Vector4(c.r, c.g, c.b, 1.0), cam_center, st.is_lit, 6.2 + float(st_i) * 1.3)

	# 8. 6 Lore Tablets faint golden rune glow
	for t_i in range(_tablet_nodes.size()):
		var tab: LoreTabletInteractable = _tablet_nodes[t_i]
		if not is_instance_valid(tab):
			continue
		_append_light(candidates, tab.global_position + Vector2(0.0, -20.0), 48.0, 0.40 if tab.is_read else 0.54, Vector4(1.0, 0.86, 0.46, 1.0), cam_center, false, 0.0)

	# 9. Uncollected Underground Gem Pickups gentle jewel twinkle
	for g_i in range(_gem_nodes.size()):
		var gem: UndergroundGemPickup = _gem_nodes[g_i]
		if not is_instance_valid(gem) or gem.collected:
			continue
		var gc: Color = gem.get_active_color()
		_append_light(candidates, gem.global_position + Vector2(0.0, -10.0), 44.0, 0.60, Vector4(gc.r, gc.g, gc.b, 1.0), cam_center, true, 8.1 + float(g_i))

	# 10. Root Heart-Crystal Shrine massive golden aura when awakened
	var lit_cnt: int = get_lit_stone_count()
	var shrine_rad: float = 210.0 if awakened else (106.0 + float(lit_cnt) * 12.0)
	var shrine_int: float = 1.24 if awakened else (0.76 + float(lit_cnt) * 0.08)
	var shrine_col: Vector4 = Vector4(1.0, 0.92, 0.54, 1.0) if awakened else Vector4(0.76, 0.96, 0.56, 1.0)
	_append_light(candidates, SHRINE_POS + Vector2(0.0, -40.0), shrine_rad, shrine_int, shrine_col, cam_center, true, 9.7)

	# 10b. Deep Burrows Spiral Descent Portal pulsing cyan-violet light
	if _deep_burrows_portal != null and is_instance_valid(_deep_burrows_portal):
		var portal_rad: float = 120.0 if awakened else 98.0
		var portal_int: float = 1.12 if awakened else 0.94
		var p_mix: float = 0.5 + 0.5 * sin(_clock * 2.4)
		var p_col := Vector4(lerpf(0.38, 0.72, p_mix), lerpf(0.92, 0.62, p_mix), 1.0, 1.0)
		_append_light(candidates, _deep_burrows_portal.global_position + Vector2(0.0, -10.0), portal_rad, portal_int, p_col, cam_center, true, 7.6)

	# 11. Subtle cozy tunnel guide lights so arches read warmly
	_append_light(candidates, Vector2(318.0, 196.0), 68.0, 0.52, Vector4(0.96, 0.84, 0.62, 1.0), cam_center, false, 0.0)
	_append_light(candidates, Vector2(638.0, 196.0), 68.0, 0.54, Vector4(1.0, 0.80, 0.58, 1.0), cam_center, false, 0.0)
	_append_light(candidates, Vector2(480.0, 356.0), 72.0, 0.52, Vector4(0.94, 0.84, 0.58, 1.0), cam_center, false, 0.0)

	candidates.sort_custom(_sort_lights_by_dist)

	var pos_rad: Array[Vector4] = []
	var cols: Array[Vector4] = []
	var used: int = 0

	# Always reserve slot 0 for the player's personal warm golden crown/lantern pool
	if player != null and is_instance_valid(player):
		var p_vpos: Vector2 = (player.global_position - cam_center) + virtual_res * 0.5
		pos_rad.append(Vector4(p_vpos.x, p_vpos.y - 6.0, 86.0, 0.85))
		cols.append(Vector4(1.0, 0.90, 0.66, 1.0))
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
