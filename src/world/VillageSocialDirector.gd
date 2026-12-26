class_name VillageSocialDirector
extends Node2D

## Orchestrates living NPC-to-NPC pair rendezvous, cozy plaza tea dates,
## the Blooming Spring Lilac Grove with drifting lavender petals,
## Solar <-> Midnight shift handoffs, Snezhinka <-> Player warm reactions,
## and visiting Larn <-> Otsi vignettes in Popuhovo Village.

const TEX_TEA_TABLE := "res://assets/original/props/prop_tea_table_cozy.png"
const TEX_LILAC_BUSH := "res://assets/original/props/prop_lilac_bush_spring.png"

# Verified 100% open walkable coordinates (zero overlap with nests, trees, paths, props, festivals, or decrees)
const TEA_TABLE_POS := Vector2(1060.0, 650.0)
const TEA_SEAT_LEFT := Vector2(1030.0, 654.0)
const TEA_SEAT_RIGHT := Vector2(1090.0, 654.0)

const LILAC_GROVE_CENTER := Vector2(1018.0, 974.0)
const LILAC_BUSH_SPECS: Array[Dictionary] = [
	{"pos": Vector2(972.0, 946.0), "flip_h": false, "phase": 0.0},
	{"pos": Vector2(1062.0, 944.0), "flip_h": true, "phase": 1.4},
	{"pos": Vector2(964.0, 992.0), "flip_h": true, "phase": 2.7},
	{"pos": Vector2(1070.0, 990.0), "flip_h": false, "phase": 4.1},
]
const LILAC_DATE_LEFT := Vector2(996.0, 976.0)
const LILAC_DATE_RIGHT := Vector2(1040.0, 976.0)
const LILAC_SNEZHIK_SPOT := Vector2(1018.0, 956.0)

const SHIFT_SOLAR_POS := Vector2(740.0, 248.0)
const SHIFT_MIDNIGHT_POS := Vector2(778.0, 248.0)

const PLAYER_VIEW_RANGE := 340.0
const SNEZHIK_REACT_DIST := 96.0

const TEA_DATE_VIGNETTES_TREPUH: Array[Dictionary] = [
	{
		"emote_a": "tea",
		"emote_b": "pie",
		"line_a": "Огонёчек, подгрей чайник лапкой — травы настаиваются!",
		"line_b": "Уже грею, Такаши! И пирожок ещё тёплый, мух-мух!",
		"action_a": "drink_tea",
		"action_b": "warm",
	},
	{
		"emote_a": "tea",
		"emote_b": "heart",
		"line_a": "Ты только чай не вскипяти до искр, Огонёчек... хм, а пахнет славно.",
		"line_b": "Для тебя — ровно на тихом огоньке, Такаши, пиии!",
		"action_a": "drink_tea",
		"action_b": "greet",
	},
	{
		"emote_a": "pie",
		"emote_b": "tea",
		"line_a": "Ну-ка, попробуй мой мятный отвар к этому ягодному пирожку.",
		"line_b": "Ого, мягкий какой! С твоими травами пирог втрое вкуснее!",
		"action_a": "greet",
		"action_b": "eat",
	},
	{
		"emote_a": "sparkle",
		"emote_b": "heart",
		"line_a": "Хмф... ладно, сидеть за этим пеньком с чаем и правда уютно.",
		"line_b": "Я же говорил, Такаши! Вот, ещё чашечку подливаю, мух-мух!",
		"action_a": "warm",
		"action_b": "drink_tea",
	},
]

const TEA_DATE_VIGNETTES_CLEAN: Array[Dictionary] = [
	{
		"emote_a": "tea",
		"emote_b": "pie",
		"line_a": "Огонёчек, подгрей чайник лапкой — ромашка и мята настаиваются!",
		"line_b": "Уже грею, Такаши! И ягодный пирожок прямо из пекарни, мух-мух!",
		"action_a": "drink_tea",
		"action_b": "warm",
	},
	{
		"emote_a": "heart",
		"emote_b": "tea",
		"line_a": "С твоим огоньком на душе теплее, чем у любого очага, друг мой.",
		"line_b": "Ой, засмущал, Такаши! Держи ещё глоточек сладкого чая, пиии!",
		"action_a": "greet",
		"action_b": "drink_tea",
	},
	{
		"emote_a": "pie",
		"emote_b": "sparkle",
		"line_a": "Бери самый румяный кусочек пирога — ты сегодня много искрил!",
		"line_b": "Делим пополам, Такаши! Так пирожки всегда слаще, мух-мух!",
		"action_a": "eat",
		"action_b": "greet",
	},
]

const LILAC_DATE_VIGNETTES: Array[Dictionary] = [
	{
		"emote_a": "lilac",
		"emote_b": "heart",
		"line_a": "Черничный, понюхай эту веточку сирени — пахнет весной и стихами!",
		"line_b": "Мух-мух! Пять лепестков нашёл — загадываю счастье нашей полянке!",
		"action_a": "sniff",
		"action_b": "greet",
	},
	{
		"emote_a": "music",
		"emote_b": "lilac",
		"line_a": "Сочинишь мне сонет про сиреневый дождик, поэт мой?",
		"line_b": "Уже звучит: «Клубника и сирень в весеннем танце...» пиии!",
		"action_a": "sing",
		"action_b": "greet",
	},
	{
		"emote_a": "heart",
		"emote_b": "music",
		"line_a": "Лепестки сирени прямо на ушки садятся — лучше любого бантика!",
		"line_b": "А ты всё равно ярче всех цветов в нашей роще, мух-мух!",
		"action_a": "greet",
		"action_b": "sing",
	},
	{
		"emote_a": "lilac",
		"emote_b": "sparkle",
		"line_a": "Какой нежный сиреневый ветерок — прямо весенняя сказка, пиии!",
		"line_b": "Запишу каждую кружащуюся звёздочку сирени в свой блокнот!",
		"action_a": "sniff",
		"action_b": "study",
	},
]

const BERRY_TEA_VIGNETTES: Array[Dictionary] = [
	{
		"emote_a": "tea",
		"emote_b": "music",
		"line_a": "Утренний ягодный чай и свежая строфа — идеальное начало дня!",
		"line_b": "С тобой за столиком рифмы сами льются в чашку, мух-мух!",
		"action_a": "drink_tea",
		"action_b": "sing",
	},
	{
		"emote_a": "pie",
		"emote_b": "heart",
		"line_a": "Пробуй мой новый клубнично-черничный тарт, поэт мой, пиии!",
		"line_b": "Ах, вкус вдохновения! Посвящаю тебе сегодня целую поэму!",
		"action_a": "eat",
		"action_b": "greet",
	},
]

const SHIFT_HANDOFF_MORNING: Array[Dictionary] = [
	{
		"emote_a": "sun_moon",
		"emote_b": "sparkle",
		"line_a": "С добрым утром, Полуночный! Принимаю солнечную вахту над Попухово!",
		"line_b": "Звёзды уложены спать, Солнечный. Тёплого и ясного дня деревне!",
		"action_a": "greet",
		"action_b": "greet",
	},
	{
		"emote_a": "sparkle",
		"emote_b": "sun_moon",
		"line_a": "Спокойная была ночка? У меня уже готовы утренние лучики, пиии!",
		"line_b": "Ни один сон не потревожен, мух-мух. Передаю небо в твои лапки!",
		"action_a": "play",
		"action_b": "pray",
	},
]

const SHIFT_HANDOFF_EVENING: Array[Dictionary] = [
	{
		"emote_a": "sun_moon",
		"emote_b": "sparkle",
		"line_a": "Закат догорел, Полуночный — передаю тебе фонарики и тишину!",
		"line_b": "Принимаю ночную смену, Солнечный! Буду беречь сны попушков.",
		"action_a": "lamp",
		"action_b": "greet",
	},
	{
		"emote_a": "sparkle",
		"emote_b": "sun_moon",
		"line_a": "Отдыхай хорошо после дня, Солнечный — звёзды уже проснулись!",
		"line_b": "До рассвета у Пухалтаря, мой звёздный напарник, мух-мух!",
		"action_a": "greet",
		"action_b": "greet",
	},
]

const SNEZHIK_SPRING_GREETINGS: Array[String] = [
	"Уголёк, смотри, как сирень расцвела! Понюхай со мной, пиии!",
	"Лепестки сирени кружатся прямо как весенний снежок, мух-мух!",
	"Как хорошо гулять с тобой в сиреневой роще, мой дорогой!",
]

const SNEZHIK_WARM_GREETINGS: Array[String] = [
	"Пиии! Как я рада тебя видеть, Уголёк!",
	"Моя снежинка всегда блестит ярче, когда ты рядом, мух-мух!",
	"Пойдём вместе гулять по Попухово? Лапки сами прыгают!",
]

const VILLAGE_LARN_OTSI_VIGNETTES: Array[Dictionary] = [
	{
		"emote_larn": "tea",
		"emote_otsi": "pie",
		"line_larn": "В Попухово удивительно тихо… и твой пирог пахнет на всю опушку, Оци.",
		"line_otsi": "А как же! Попушкам и моему любимому дракону — только лучшее!",
		"state_larn": "chronicle_read",
		"state_otsi": "pie_bake",
	},
	{
		"emote_larn": "snowflake",
		"emote_otsi": "heart",
		"line_larn": "Я записал этот визит в нашу общую летопись — пусть останется на века.",
		"line_otsi": "Ох, Ларн… не забудь приписать, что моя коса сегодня безупречна!",
		"state_larn": "magic_frost",
		"state_otsi": "braid_flourish",
	},
	{
		"emote_larn": "heart",
		"emote_otsi": "tea",
		"line_larn": "Рядом с тобой даже ледяное сердце оттаивает быстрее весеннего снега.",
		"line_otsi": "Тогда идём за добавкой чая — греть тебя дальше, Ларн!",
		"state_larn": "greet",
		"state_otsi": "greet",
	},
]


class CozyTeaTableProp extends StaticBody2D:
	var owner_director: Node
	var prop_texture: Texture2D
	var _steam: CPUParticles2D
	var _sip_cd: float = 0.0

	func _ready() -> void:
		name = "CozyTeaTable"
		collision_layer = 1
		collision_mask = 0
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(30.0, 12.0)
		col.shape = sh
		col.position = Vector2(0.0, -4.0)
		add_child(col)

		var spr := Sprite2D.new()
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.texture = prop_texture
		spr.position = Vector2(0.0, -14.0)
		add_child(spr)

		_steam = CPUParticles2D.new()
		_steam.position = Vector2(0.0, -24.0)
		_steam.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		_steam.emission_rect_extents = Vector2(10.0, 2.0)
		_steam.amount = 7
		_steam.lifetime = 1.6
		_steam.gravity = Vector2(1.2, -9.0)
		_steam.initial_velocity_min = 1.5
		_steam.initial_velocity_max = 4.0
		_steam.scale_amount_min = 1.0
		_steam.scale_amount_max = 1.8
		SparkleFx.style(_steam, "steam")
		var grad := Gradient.new()
		grad.set_color(0, Color(1.0, 0.98, 0.90, 0.0))
		grad.add_point(0.28, Color(1.0, 0.96, 0.88, 0.68))
		grad.set_color(grad.get_point_count() - 1, Color(1.0, 0.94, 0.84, 0.0))
		_steam.color_ramp = grad
		_steam.emitting = true
		add_child(_steam)

		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var acol := CollisionShape2D.new()
		var ashape := CircleShape2D.new()
		ashape.radius = 24.0
		acol.shape = ashape
		acol.position = Vector2(0.0, -4.0)
		area.add_child(acol)
		add_child(area)

	func _process(delta: float) -> void:
		if _sip_cd > 0.0:
			_sip_cd = maxf(0.0, _sip_cd - delta)

	func _draw() -> void:
		draw_set_transform(Vector2(0.0, 0.0), 0.0, Vector2(1.0, 0.42))
		draw_circle(Vector2.ZERO, 20.0, Color(0.10, 0.16, 0.07, 0.24))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func get_prompt() -> String:
		return "[E] Выпить травяного чаю с пирожком"

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("drink_tea", 1.1, global_position)
		AudioSystem.play_celebrate_chord()
		if _sip_cd <= 0.0:
			_sip_cd = 45.0
			FluffSystem.change_fluffiness(6)
			EventBus.toast_message.emit("Ароматный травяной чай и тёплый ягодный тарт! (+6% Пушёность)")
		else:
			EventBus.toast_message.emit("За чайным столиком так уютно пахнет мятой и ягодами!")
		if owner_director != null and owner_director.has_method("notify_player_joined_tea_table"):
			owner_director.call("notify_player_joined_tea_table")


class SpringLilacBushProp extends StaticBody2D:
	var prop_texture: Texture2D
	var flip_visual: bool = false
	var sway_phase: float = 0.0
	var _sprite: Sprite2D
	var _clock: float = 0.0

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(26.0, 11.0)
		col.shape = sh
		col.position = Vector2(0.0, -5.0)
		add_child(col)

		_sprite = Sprite2D.new()
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_sprite.texture = prop_texture
		_sprite.flip_h = flip_visual
		_sprite.position = Vector2(0.0, -18.0)
		add_child(_sprite)

	func apply_season_style(season_id: String) -> void:
		if _sprite == null:
			return
		match season_id:
			"spring":
				visible = true
				_sprite.modulate = Color(1.04, 1.0, 1.06, 1.0)
			"summer":
				visible = true
				_sprite.modulate = Color(0.88, 0.96, 0.86, 1.0)
			"autumn":
				visible = true
				_sprite.modulate = Color(0.90, 0.80, 0.70, 0.96)
			"winter":
				visible = true
				_sprite.modulate = Color(0.76, 0.86, 0.96, 0.92)
			_:
				visible = true
				_sprite.modulate = Color.WHITE

	func _process(delta: float) -> void:
		_clock += delta
		if _sprite != null:
			_sprite.rotation = sin(_clock * 1.45 + sway_phase) * 0.024

	func _draw() -> void:
		draw_set_transform(Vector2(0.0, -1.0), 0.0, Vector2(1.0, 0.42))
		draw_circle(Vector2.ZERO, 21.0, Color(0.10, 0.19, 0.08, 0.22))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static var _tex_cache: Dictionary = {}

var _ysort: Node2D
var _player: Node2D
var _npc_nodes: Array[Node2D] = []
var _tea_table: CozyTeaTableProp
var _lilac_bushes: Array[SpringLilacBushProp] = []
var _lilac_petals: CPUParticles2D
var _lilac_shimmer: CPUParticles2D
var _shift_midnight_npc: NpcPopushok
var _spring_snezhik_npc: NpcPopushok

var _last_phase: String = ""
var _last_season: String = ""
var _dialogue_open: bool = false
var _ui_modal_open: bool = false

var _tea_banter_cd: float = 5.5
var _tea_vignette_idx: int = 0
var _lilac_banter_cd: float = 6.5
var _lilac_vignette_idx: int = 0
var _berry_tea_idx: int = 0
var _shift_banter_cd: float = 5.0
var _shift_vignette_idx: int = 0
var _snezhik_react_cd: float = 2.0
var _snezhik_line_idx: int = 0
var _larn_otsi_cd: float = 8.5
var _larn_otsi_idx: int = 0
var _sync_check_cd: float = 1.5


static func _load_tex_safe(path: String) -> Texture2D:
	if _tex_cache.has(path):
		var c: Variant = _tex_cache.get(path, null)
		if c is Texture2D:
			return c as Texture2D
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


func setup(ysort: Node2D, player_node: Node2D, npc_list: Array[Node2D]) -> void:
	_ysort = ysort
	_player = player_node
	_npc_nodes = npc_list
	_spawn_world_props()
	_spawn_social_visitors()
	_connect_signals()
	call_deferred("_sync_all_social_state")


func _connect_signals() -> void:
	if not EventBus.phase_changed.is_connected(_on_phase_changed):
		EventBus.phase_changed.connect(_on_phase_changed)
	if not EventBus.season_changed.is_connected(_on_season_changed):
		EventBus.season_changed.connect(_on_season_changed)
	if not EventBus.game_loaded.is_connected(_on_world_resync):
		EventBus.game_loaded.connect(_on_world_resync)
	if not EventBus.new_game_started.is_connected(_on_world_resync):
		EventBus.new_game_started.connect(_on_world_resync)
	if not EventBus.companion_changed.is_connected(_on_companion_changed):
		EventBus.companion_changed.connect(_on_companion_changed)
	if not EventBus.dialogue_requested.is_connected(_on_dialogue_requested):
		EventBus.dialogue_requested.connect(_on_dialogue_requested)
	if not EventBus.dialogue_closed.is_connected(_on_dialogue_closed):
		EventBus.dialogue_closed.connect(_on_dialogue_closed)
	if not EventBus.ui_modal_changed.is_connected(_on_ui_modal_changed):
		EventBus.ui_modal_changed.connect(_on_ui_modal_changed)


func _spawn_world_props() -> void:
	if _ysort == null:
		return

	# 1. Cozy Tea Table in sunny East Plaza pocket (between Herbalist, Bakery, and Plaza)
	_tea_table = CozyTeaTableProp.new()
	_tea_table.owner_director = self
	_tea_table.prop_texture = _load_tex_safe(TEX_TEA_TABLE)
	_tea_table.position = TEA_TABLE_POS
	_ysort.add_child(_tea_table)

	# 2. Blooming Spring Lilac Grove (4 lush bushes forming a wide-open meadow bower)
	var lilac_tex: Texture2D = _load_tex_safe(TEX_LILAC_BUSH)
	for i in range(LILAC_BUSH_SPECS.size()):
		var spec: Dictionary = LILAC_BUSH_SPECS[i]
		var bush := SpringLilacBushProp.new()
		bush.name = "SpringLilacBush_%d" % i
		bush.prop_texture = lilac_tex
		bush.position = spec["pos"] as Vector2
		bush.flip_visual = bool(spec.get("flip_h", false))
		bush.sway_phase = float(spec.get("phase", 0.0))
		_ysort.add_child(bush)
		_lilac_bushes.append(bush)

	# Drifting lavender lilac petals across the Spring grove
	_lilac_petals = CPUParticles2D.new()
	_lilac_petals.name = "SpringLilacPetals"
	_lilac_petals.z_index = 11
	_lilac_petals.position = LILAC_GROVE_CENTER + Vector2(0.0, -34.0)
	_lilac_petals.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_lilac_petals.emission_rect_extents = Vector2(68.0, 28.0)
	_lilac_petals.amount = 24
	_lilac_petals.lifetime = 4.8
	_lilac_petals.gravity = Vector2(5.5, 9.5)
	_lilac_petals.initial_velocity_min = 3.0
	_lilac_petals.initial_velocity_max = 9.0
	_lilac_petals.spread = 38.0
	_lilac_petals.direction = Vector2(0.6, 0.8)
	_lilac_petals.angular_velocity_min = -45.0
	_lilac_petals.angular_velocity_max = 45.0
	_lilac_petals.scale_amount_min = 1.6
	_lilac_petals.scale_amount_max = 2.6
	SparkleFx.style(_lilac_petals, "petal")
	var pgrad := Gradient.new()
	pgrad.set_color(0, Color(0.95, 0.86, 1.0, 0.0))
	pgrad.add_point(0.20, Color(0.86, 0.66, 1.0, 0.92))
	pgrad.add_point(0.75, Color(0.74, 0.48, 0.94, 0.84))
	pgrad.set_color(pgrad.get_point_count() - 1, Color(0.84, 0.64, 0.98, 0.0))
	_lilac_petals.color_ramp = pgrad
	_lilac_petals.emitting = false
	add_child(_lilac_petals)

	# Delicate fragrant spring blossom shimmer motes
	_lilac_shimmer = CPUParticles2D.new()
	_lilac_shimmer.name = "SpringLilacShimmer"
	_lilac_shimmer.z_index = 10
	_lilac_shimmer.position = LILAC_GROVE_CENTER + Vector2(0.0, -14.0)
	_lilac_shimmer.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_lilac_shimmer.emission_sphere_radius = 48.0
	_lilac_shimmer.amount = 10
	_lilac_shimmer.lifetime = 2.6
	_lilac_shimmer.gravity = Vector2(0.0, -4.5)
	_lilac_shimmer.scale_amount_min = 1.0
	_lilac_shimmer.scale_amount_max = 1.8
	_lilac_shimmer.color = Color(0.94, 0.84, 1.0, 0.72)
	SparkleFx.style(_lilac_shimmer, "sparkle")
	_lilac_shimmer.emitting = false
	add_child(_lilac_shimmer)


func _spawn_social_visitors() -> void:
	if _ysort == null:
		return

	# Visiting Midnight Popuh for Solar <-> Midnight morning/evening shift handoff at Puhaltar
	_shift_midnight_npc = NpcPopushok.new()
	_shift_midnight_npc.name = "ShiftVisitor_midnight_popuh"
	_shift_midnight_npc.species_id = "midnight_popuh"
	_shift_midnight_npc.dialogue_id = "dungeon_midnight_greet"
	_shift_midnight_npc.is_washed = true
	_shift_midnight_npc.enable_schedule = false
	_shift_midnight_npc.position = SHIFT_MIDNIGHT_POS
	_ysort.add_child(_shift_midnight_npc)
	_shift_midnight_npc.set_hidden_away(true)

	# Visiting Snezhinka for Spring Lilac Grove visits (only revealed post-rescue when not companion/duplicate!)
	_spring_snezhik_npc = NpcPopushok.new()
	_spring_snezhik_npc.name = "SpringVisitor_snezhik"
	_spring_snezhik_npc.species_id = "snezhik"
	_spring_snezhik_npc.dialogue_id = "trepuh_clean"
	_spring_snezhik_npc.is_washed = true
	_spring_snezhik_npc.enable_schedule = false
	_spring_snezhik_npc.position = LILAC_SNEZHIK_SPOT
	_ysort.add_child(_spring_snezhik_npc)
	_spring_snezhik_npc.set_hidden_away(true)


func _on_phase_changed(_phase: String) -> void:
	_sync_all_social_state()


func _on_season_changed(_season_id: String) -> void:
	_sync_all_social_state()


func _on_world_resync() -> void:
	call_deferred("_sync_all_social_state")


func _on_companion_changed(_cid: String) -> void:
	call_deferred("_sync_all_social_state")


func _on_dialogue_requested(_id: String, _npc: Node) -> void:
	_dialogue_open = true


func _on_dialogue_closed() -> void:
	_dialogue_open = false


func _on_ui_modal_changed(is_blocking: bool) -> void:
	_ui_modal_open = is_blocking


func _is_blocked() -> bool:
	if _dialogue_open or _ui_modal_open:
		return true
	if _player is PlayerPopushok:
		var pp := _player as PlayerPopushok
		if pp.dialogue_open or pp.ui_locked:
			return true
	return false


func _find_villager_by_ids(species_ids: Array[String], exclude_node: Node = null) -> NpcPopushok:
	for n in _npc_nodes:
		if not is_instance_valid(n) or not (n is NpcPopushok):
			continue
		if n == exclude_node:
			continue
		var npc := n as NpcPopushok
		if species_ids.has(npc.species_id):
			return npc
	if _ysort != null:
		for ch in _ysort.get_children():
			if ch == exclude_node or not (ch is NpcPopushok):
				continue
			var npc := ch as NpcPopushok
			if species_ids.has(npc.species_id):
				return npc
	return null


func _find_visible_snezhik() -> NpcPopushok:
	if _ysort == null:
		return null
	for ch in _ysort.get_children():
		if not (ch is NpcPopushok):
			continue
		var npc := ch as NpcPopushok
		if npc.species_id == "snezhik" and npc.is_washed and npc.visible and npc.is_visible_in_tree():
			return npc
	return null


func _has_other_visible_species(sp_id: String, ignore_node: Node) -> bool:
	if _ysort == null:
		return false
	for ch in _ysort.get_children():
		if ch == ignore_node or not (ch is NpcPopushok):
			continue
		var npc := ch as NpcPopushok
		if npc.species_id == sp_id and npc.visible and npc.is_visible_in_tree():
			return true
	return false


func _sync_all_social_state() -> void:
	if not is_inside_tree():
		return
	var phase: String = TimeSystem.get_phase()
	var season: String = TimeSystem.season_id
	_last_phase = phase
	_last_season = season

	# 1. Update Lilac Grove visuals & drifting petals
	var is_spring: bool = (season == "spring")
	for bush in _lilac_bushes:
		if is_instance_valid(bush):
			bush.apply_season_style(season)
	if _lilac_petals != null:
		_lilac_petals.emitting = is_spring
	if _lilac_shimmer != null:
		_lilac_shimmer.emitting = is_spring

	# 2. Update Midnight Popuh visitor visibility (morning, evening, night; hidden at bright day or if companion)
	if _shift_midnight_npc != null and is_instance_valid(_shift_midnight_npc):
		var want_midnight: bool = (
			(phase == "morning" or phase == "evening" or phase == "night")
			and FluffSystem.active_companion_id != "midnight_popuh"
			and not _has_other_visible_species("midnight_popuh", _shift_midnight_npc)
		)
		if want_midnight:
			if not _shift_midnight_npc.visible:
				_shift_midnight_npc.set_hidden_away(false)
			_shift_midnight_npc.settle_at_home(SHIFT_MIDNIGHT_POS)
			_shift_midnight_npc.dialogue_id = "dungeon_midnight_greet"
			if _shift_midnight_npc.visual != null:
				_shift_midnight_npc.visual.set_facing(-1.0)
		elif _shift_midnight_npc.visible:
			_shift_midnight_npc.set_hidden_away(true)

	# 3. Update Spring Snezhinka visitor in Lilac Grove (only after rescue & if no other Snezhinka is visible)
	if _spring_snezhik_npc != null and is_instance_valid(_spring_snezhik_npc):
		var want_spring_snezhik: bool = (
			is_spring
			and phase != "night"
			and FluffSystem.is_snezhinka_with_gnezdyuh()
			and FluffSystem.active_companion_id != "snezhik"
			and not _has_other_visible_species("snezhik", _spring_snezhik_npc)
		)
		if want_spring_snezhik:
			if not _spring_snezhik_npc.visible:
				_spring_snezhik_npc.set_hidden_away(false)
			_spring_snezhik_npc.settle_at_home(LILAC_SNEZHIK_SPOT)
			_spring_snezhik_npc.dialogue_id = "trepuh_clean"
			if _spring_snezhik_npc.visual != null:
				_spring_snezhik_npc.visual.apply_species("snezhik", "none" if FluffSystem.is_snezhinka_missing_snowflake() else "snowflake")
		elif _spring_snezhik_npc.visible:
			_spring_snezhik_npc.set_hidden_away(true)

	# 4. Sync canonical pair rendezvous assignments!
	_sync_takashi_fire_tea_date(phase)
	_sync_strawberry_blueberry_date(phase, is_spring)
	_sync_solar_midnight_shift(phase)


func _sync_takashi_fire_tea_date(phase: String) -> void:
	var takashi: NpcPopushok = _find_villager_by_ids(["healer_trepuh", "healer_popuh"])
	var fire: NpcPopushok = _find_villager_by_ids(["fire_popuh"])
	var want_tea: bool = (phase == "day" or phase == "evening") and takashi != null and fire != null and takashi.is_social_available() and fire.is_social_available()
	if want_tea:
		takashi.set_social_rendezvous(TEA_SEAT_LEFT, fire.species_id, "tea_date")
		fire.set_social_rendezvous(TEA_SEAT_RIGHT, takashi.species_id, "tea_date")
	else:
		if takashi != null and takashi.get_social_activity() == "tea_date":
			takashi.clear_social_rendezvous()
		if fire != null and fire.get_social_activity() == "tea_date":
			fire.clear_social_rendezvous()


func _sync_strawberry_blueberry_date(phase: String, is_spring: bool) -> void:
	var straw: NpcPopushok = _find_villager_by_ids(["strawberry_popuh"])
	var blue: NpcPopushok = _find_villager_by_ids(["blueberry_popuh"])
	if straw == null or blue == null:
		return

	var both_ready: bool = straw.is_social_available() and blue.is_social_available()
	if is_spring and phase != "night" and both_ready:
		# Spring lilac grove romantic poetry dates!
		straw.set_social_rendezvous(LILAC_DATE_LEFT, blue.species_id, "lilac_date")
		blue.set_social_rendezvous(LILAC_DATE_RIGHT, straw.species_id, "lilac_date")
	elif (not is_spring) and phase == "morning" and both_ready:
		# Non-spring morning berry-and-poetry tea date at the Cozy Tea Table (free before Takashi/Fire's day shift!)
		straw.set_social_rendezvous(TEA_SEAT_LEFT, blue.species_id, "berry_tea")
		blue.set_social_rendezvous(TEA_SEAT_RIGHT, straw.species_id, "berry_tea")
	else:
		if straw.get_social_activity() == "lilac_date" or straw.get_social_activity() == "berry_tea":
			straw.clear_social_rendezvous()
		if blue.get_social_activity() == "lilac_date" or blue.get_social_activity() == "berry_tea":
			blue.clear_social_rendezvous()


func _sync_solar_midnight_shift(phase: String) -> void:
	var solar: NpcPopushok = _find_villager_by_ids(["solar_popuh"])
	var midnight: NpcPopushok = _shift_midnight_npc if (_shift_midnight_npc != null and is_instance_valid(_shift_midnight_npc) and _shift_midnight_npc.visible) else _find_villager_by_ids(["midnight_popuh"])
	var want_shift: bool = (phase == "morning" or phase == "evening") and solar != null and midnight != null and solar.is_social_available() and midnight.is_social_available()
	if want_shift:
		solar.set_social_rendezvous(SHIFT_SOLAR_POS, midnight.species_id, "shift_handoff")
		if midnight != _shift_midnight_npc:
			midnight.set_social_rendezvous(SHIFT_MIDNIGHT_POS, solar.species_id, "shift_handoff")
	else:
		if solar != null and solar.get_social_activity() == "shift_handoff":
			solar.clear_social_rendezvous()
		if midnight != null and midnight.get_social_activity() == "shift_handoff":
			midnight.clear_social_rendezvous()


func notify_player_joined_tea_table() -> void:
	for n in _npc_nodes:
		if not is_instance_valid(n) or not (n is NpcPopushok):
			continue
		var npc := n as NpcPopushok
		if not npc.is_social_available():
			continue
		if npc.global_position.distance_to(TEA_TABLE_POS) <= 68.0:
			npc.show_emote("heart" if randf() < 0.5 else "tea", 2.6)
			if npc.visual != null and _player != null:
				npc.visual.set_facing(_player.global_position.x - npc.global_position.x)
				npc.visual.play_action("greet", 0.85, _player.global_position.x - npc.global_position.x)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return

	_sync_check_cd -= delta
	if _sync_check_cd <= 0.0:
		_sync_check_cd = 2.0
		if TimeSystem.get_phase() != _last_phase or TimeSystem.season_id != _last_season:
			_sync_all_social_state()
		else:
			# Keep rendezvous gently in sync if an NPC finishes following/washing or changes availability
			_sync_takashi_fire_tea_date(_last_phase)
			_sync_strawberry_blueberry_date(_last_phase, _last_season == "spring")
			_sync_solar_midnight_shift(_last_phase)

	if _is_blocked() or _player == null or not is_instance_valid(_player):
		return

	_tick_tea_date_vignette(delta)
	_tick_lilac_or_berry_vignette(delta)
	_tick_shift_handoff_vignette(delta)
	_tick_snezhik_player_reaction(delta)
	_tick_village_larn_otsi_vignette(delta)


func _is_player_near(world_pos: Vector2, max_dist: float = PLAYER_VIEW_RANGE) -> bool:
	return _player != null and is_instance_valid(_player) and _player.global_position.distance_to(world_pos) <= max_dist


func _run_pair_beat(npc_a: NpcPopushok, npc_b: NpcPopushok, vignette: Dictionary) -> void:
	var emote_a: String = str(vignette.get("emote_a", "heart"))
	var emote_b: String = str(vignette.get("emote_b", "sparkle"))
	var line_a: String = str(vignette.get("line_a", ""))
	var line_b: String = str(vignette.get("line_b", ""))
	var act_a: String = str(vignette.get("action_a", "greet"))
	var act_b: String = str(vignette.get("action_b", "greet"))

	var dx_ab: float = npc_b.global_position.x - npc_a.global_position.x
	if npc_a.visual != null:
		npc_a.visual.set_facing(dx_ab)
		npc_a.visual.play_action(act_a, 1.0, dx_ab)
		if not line_a.is_empty():
			npc_a.visual.show_speech(line_a, 3.0)
	npc_a.show_emote(emote_a, 3.0)

	if npc_b.visual != null:
		npc_b.visual.set_facing(-dx_ab)

	var reply_timer := get_tree().create_timer(1.85)
	reply_timer.timeout.connect(func() -> void:
		if not is_instance_valid(self) or _is_blocked():
			return
		if not is_instance_valid(npc_b) or not npc_b.is_social_available():
			return
		var face_back: float = (npc_a.global_position.x - npc_b.global_position.x) if is_instance_valid(npc_a) else -dx_ab
		if npc_b.visual != null:
			npc_b.visual.set_facing(face_back)
			npc_b.visual.play_action(act_b, 1.0, face_back)
			if not line_b.is_empty():
				npc_b.visual.show_speech(line_b, 3.0)
		npc_b.show_emote(emote_b, 3.0)
	)


func _tick_tea_date_vignette(delta: float) -> void:
	_tea_banter_cd -= delta
	if _tea_banter_cd > 0.0:
		return
	if not _is_player_near(TEA_TABLE_POS):
		_tea_banter_cd = 2.0
		return

	var takashi: NpcPopushok = _find_villager_by_ids(["healer_trepuh", "healer_popuh"])
	var fire: NpcPopushok = _find_villager_by_ids(["fire_popuh"])
	if takashi == null or fire == null:
		_tea_banter_cd = 4.0
		return
	if takashi.get_social_activity() != "tea_date" or fire.get_social_activity() != "tea_date":
		_tea_banter_cd = 3.0
		return
	if not (takashi.is_at_social_rendezvous() and fire.is_at_social_rendezvous()):
		_tea_banter_cd = 1.5
		return
	if not (takashi.is_social_available() and fire.is_social_available()):
		_tea_banter_cd = 3.0
		return

	var pool: Array[Dictionary] = TEA_DATE_VIGNETTES_CLEAN if takashi.species_id == "healer_popuh" else TEA_DATE_VIGNETTES_TREPUH
	var vig: Dictionary = pool[_tea_vignette_idx % pool.size()]
	_tea_vignette_idx += 1
	_tea_banter_cd = randf_range(11.0, 15.0)
	_run_pair_beat(takashi, fire, vig)


func _tick_lilac_or_berry_vignette(delta: float) -> void:
	_lilac_banter_cd -= delta
	if _lilac_banter_cd > 0.0:
		return

	var straw: NpcPopushok = _find_villager_by_ids(["strawberry_popuh"])
	var blue: NpcPopushok = _find_villager_by_ids(["blueberry_popuh"])
	if straw == null or blue == null:
		_lilac_banter_cd = 4.0
		return

	var act: String = straw.get_social_activity()
	if act != "lilac_date" and act != "berry_tea":
		_lilac_banter_cd = 3.0
		return
	if blue.get_social_activity() != act:
		_lilac_banter_cd = 2.5
		return
	var focus_pos: Vector2 = LILAC_GROVE_CENTER if act == "lilac_date" else TEA_TABLE_POS
	if not _is_player_near(focus_pos):
		_lilac_banter_cd = 2.0
		return
	if not (straw.is_at_social_rendezvous() and blue.is_at_social_rendezvous()):
		_lilac_banter_cd = 1.5
		return
	if not (straw.is_social_available() and blue.is_social_available()):
		_lilac_banter_cd = 3.0
		return

	if act == "lilac_date":
		var vig: Dictionary = LILAC_DATE_VIGNETTES[_lilac_vignette_idx % LILAC_DATE_VIGNETTES.size()]
		_lilac_vignette_idx += 1
		_lilac_banter_cd = randf_range(11.0, 15.0)
		_run_pair_beat(straw, blue, vig)
	else:
		var vig2: Dictionary = BERRY_TEA_VIGNETTES[_berry_tea_idx % BERRY_TEA_VIGNETTES.size()]
		_berry_tea_idx += 1
		_lilac_banter_cd = randf_range(11.5, 15.5)
		_run_pair_beat(straw, blue, vig2)


func _tick_shift_handoff_vignette(delta: float) -> void:
	_shift_banter_cd -= delta
	if _shift_banter_cd > 0.0:
		return
	if not _is_player_near(SHIFT_MIDNIGHT_POS):
		_shift_banter_cd = 2.0
		return

	var phase: String = TimeSystem.get_phase()
	var midnight: NpcPopushok = _shift_midnight_npc if (_shift_midnight_npc != null and is_instance_valid(_shift_midnight_npc) and _shift_midnight_npc.visible) else _find_villager_by_ids(["midnight_popuh"])

	if phase == "night" and midnight != null and midnight.is_social_available():
		_shift_banter_cd = randf_range(12.0, 17.0)
		midnight.show_emote("sparkle" if randf() < 0.5 else "sun_moon", 2.8)
		return

	if phase != "morning" and phase != "evening":
		_shift_banter_cd = 3.0
		return

	var solar: NpcPopushok = _find_villager_by_ids(["solar_popuh"])
	if solar == null or midnight == null:
		_shift_banter_cd = 3.5
		return
	if solar.get_social_activity() != "shift_handoff" or not solar.is_at_social_rendezvous():
		_shift_banter_cd = 1.5
		return
	if not (solar.is_social_available() and midnight.is_social_available()):
		_shift_banter_cd = 3.0
		return

	var pool: Array[Dictionary] = SHIFT_HANDOFF_MORNING if phase == "morning" else SHIFT_HANDOFF_EVENING
	var vig: Dictionary = pool[_shift_vignette_idx % pool.size()]
	_shift_vignette_idx += 1
	_shift_banter_cd = randf_range(11.0, 15.0)
	_run_pair_beat(solar, midnight, vig)


func _tick_snezhik_player_reaction(delta: float) -> void:
	if _snezhik_react_cd > 0.0:
		_snezhik_react_cd = maxf(0.0, _snezhik_react_cd - delta)
		return
	var sn: NpcPopushok = _find_visible_snezhik()
	if sn == null or not is_instance_valid(sn):
		return
	if sn._is_washing_at_bath:
		return
	var dist: float = sn.global_position.distance_to(_player.global_position)
	if dist >= SNEZHIK_REACT_DIST:
		return

	_snezhik_react_cd = randf_range(9.5, 13.5)
	var is_spring: bool = (TimeSystem.season_id == "spring")
	var dir_x: float = _player.global_position.x - sn.global_position.x
	var near_lilac: bool = sn.global_position.distance_to(LILAC_GROVE_CENTER) <= 85.0
	var emote_pick: String = "lilac" if (is_spring and (near_lilac or randf() < 0.65)) else ("snowflake" if randf() < 0.55 else "heart")
	sn.show_emote(emote_pick, 2.8)
	if sn.visual != null:
		sn.visual.set_facing(dir_x)
		sn.visual.play_action("greet", 0.9, dir_x)
		if not sn.visual.is_speech_visible():
			var lines: Array[String] = SNEZHIK_SPRING_GREETINGS if (is_spring and near_lilac) else SNEZHIK_WARM_GREETINGS
			var line_txt: String = lines[_snezhik_line_idx % lines.size()]
			_snezhik_line_idx += 1
			sn.visual.show_speech(line_txt, 2.8)


func _tick_village_larn_otsi_vignette(delta: float) -> void:
	_larn_otsi_cd -= delta
	if _larn_otsi_cd > 0.0:
		return
	if _ysort == null:
		_larn_otsi_cd = 6.0
		return

	var larn: LarnNpc = null
	var otsi: OtsiNpc = null
	for ch in _ysort.get_children():
		if ch is LarnNpc and larn == null:
			larn = ch as LarnNpc
		elif ch is OtsiNpc and otsi == null:
			otsi = ch as OtsiNpc
	if larn == null or otsi == null:
		_larn_otsi_cd = 8.0
		return
	if larn.global_position.distance_to(otsi.global_position) > 190.0:
		_larn_otsi_cd = 6.0
		return
	var mid: Vector2 = (larn.global_position + otsi.global_position) * 0.5
	if not _is_player_near(mid, 300.0):
		_larn_otsi_cd = 3.0
		return
	if larn.is_busy_for_pair() or otsi.is_busy_for_pair():
		_larn_otsi_cd = 3.0
		return

	var vig: Dictionary = VILLAGE_LARN_OTSI_VIGNETTES[_larn_otsi_idx % VILLAGE_LARN_OTSI_VIGNETTES.size()]
	_larn_otsi_idx += 1
	_larn_otsi_cd = randf_range(12.0, 16.0)

	larn.defer_ambient(8.0)
	otsi.defer_ambient(8.0)
	larn.face_world_point(otsi.global_position)
	otsi.face_world_point(larn.global_position)
	larn.play_pair_reaction(str(vig.get("state_larn", "greet")))
	larn.show_emote(str(vig.get("emote_larn", "heart")), 3.1)
	larn.show_speech(str(vig.get("line_larn", "")), 3.6)

	var t := get_tree().create_timer(2.0)
	t.timeout.connect(func() -> void:
		if not is_instance_valid(self) or _is_blocked():
			return
		if not is_instance_valid(otsi) or otsi.is_busy_for_pair():
			return
		if is_instance_valid(larn):
			otsi.face_world_point(larn.global_position)
		otsi.play_pair_reaction(str(vig.get("state_otsi", "greet")))
		otsi.show_emote(str(vig.get("emote_otsi", "heart")), 3.1)
		otsi.show_speech(str(vig.get("line_otsi", "")), 3.6)
	)
