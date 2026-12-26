class_name CanonVillagersExpansion
extends Node2D

## Missing Iconic Lorebook Residents of Popuhovo:
## 1. Красотун (krasotun) — Lilac-sparkling fashionista Popushok near Salon / Lavender Meadow.
## 2. Мнемопух (mnemopuh) — Snowy-white spotted memory-keeper Popushok with 4 Lorebook Memories.
## 3. Кротик-подземник (mole) — Cozy red-scarf subterranean mole beside a mossy burrow.
## Includes gentle living animations, auras, nameplates, native interaction areas, coordinator
## hooks (get_interact_prompt / interact_near / open_villager_card), and a styled 16-bit
## Villager Story & Gift Card on CanvasLayer (layer = 61).

const INTERACT_RADIUS: float = 58.0

const PATH_PARCHMENT_9SLICE: String = "res://assets/original/ui/ui_panel_parchment_9slice.png"
const PATH_CARD_FRAME_GOLD: String = "res://assets/original/ui/ui_card_frame_gold.png"
const PATH_PORTRAIT_FRAME_GOLD: String = "res://assets/original/ui/ui_flock_portrait_frame_gold.png"
const PATH_BTN_GOLD_NORMAL: String = "res://assets/original/ui/museum_btn_gold_normal.png"
const PATH_BTN_GOLD_HOVER: String = "res://assets/original/ui/museum_btn_gold_hover.png"
const PATH_BTN_PARCH_NORMAL: String = "res://assets/original/ui/ui_btn_parchment_normal.png"
const PATH_BTN_PARCH_HOVER: String = "res://assets/original/ui/ui_btn_parchment_hover.png"

const DEFAULT_POSITIONS: Dictionary = {
	"krasotun": Vector2(-325.0, 118.0),
	"mnemopuh": Vector2(305.0, -245.0),
	"mole": Vector2(-468.0, 250.0),
}

const MNEMOPUH_MEMORIES: Array[Dictionary] = [
	{
		"id": "mem_barrier_birth",
		"title": "День, когда родился Барьер",
		"text": "В далёкую осеннюю бурю Добрые Духи сплели над Попухово тёплый сияющий Барьер — из лепестков сирени, пушистых снов и тихого шёпота берёз. С тех пор ни злой ветер, ни чужой шаг не тревожат наши полянки.",
	},
	{
		"id": "mem_snezhinka_north",
		"title": "Как Снежинка прилетела с Севера",
		"text": "Однажды зимним утром сквозь морозное облачко прямо на крылечко Гнездюха спустилась крошечная Снежинка со звёздочкой во лбу. Она принесла с Снежных Пиков смех, искры инея и веру в большие чудеса.",
	},
	{
		"id": "mem_gnezdyuh_buttons",
		"title": "Тайна первых пуговок Гнездюха",
		"text": "Самые первые радужные пуговки Гнездюх собрал после звездопада и пришил на общий плед деревни. Каждая пуговка хранит благодарность друга — вот почему они так тепло переливаются в лапках!",
	},
	{
		"id": "mem_spirits_oath",
		"title": "Клятва Добрых Духов",
		"text": "Под северной сиренью Духи дали клятву: пока в Попухово звучит нежное «Пиии-мух!» и хотя бы один малыш бережёт свой пух и друзей, сказочная деревня будет цвести во все времена года.",
	},
]

const RESIDENT_DEFS: Dictionary = {
	"krasotun": {
		"id": "krasotun",
		"name": "Красотун",
		"subtitle": "Главный знаток стиля и сиреневого лоска",
		"sprite": "res://assets/original/props/mw8_krasotun_npc.png",
		"portrait": "res://assets/original/ui/portrait_krasotun.png",
		"accent": Color("#B870E8"),
		"chirp": "strawberry_popuh",
		"button_label": "Навести лоск у Красотуна!",
		"intro_lines": [
			"Ах, мой дорогой пушистик! Шёлковый бантик и капля лавандового блеска творят чудеса — истинный стиль Попухово начинается с ухоженного, воздушного пуха!",
			"Сиреневое оперение любит нежный гребень и солнечный свет! Заглядывай ко мне в любой день — приведём твою шёрстку к королевскому сиянию ★",
			"Гламурный секрет Попухово прост: поправь бантик, распуши крылышки и улыбнись миру — и вся полянка обернётся вслед!",
		],
		"deed_replies": [
			"Великолепно! Твой пух теперь мягче сиреневого облачка! +15 пушёности, уход 100% и +3 к Короне ★",
			"Безупречный блеск! Настоящая звезда обложки Попухово — ни одной взъерошенной пушинки! ★",
			"Сиреневое очарование! Шёрстка сияет, словно после королевского бала! ♥",
		],
	},
	"mnemopuh": {
		"id": "mnemopuh",
		"name": "Мнемопух",
		"subtitle": "Хранитель древних воспоминаний Попухово",
		"sprite": "res://assets/original/props/mw8_mnemopuh_npc.png",
		"portrait": "res://assets/original/ui/portrait_mnemopuh.png",
		"accent": Color("#7BC4F0"),
		"chirp": "snezhik",
		"button_label": "Пробудить воспоминание ✦",
		"intro_lines": [
			"Тише, пушистик… Слышишь, как золотые искорки памяти шепчутся над северной сиренью? Я храню четыре заветных сказания нашей деревни.",
			"Каждый снежный узор на моей шёрстке — страница живой летописи Попухово. Коснись золотой искры, и я открою тебе новое воспоминание.",
		],
	},
	"mole": {
		"id": "mole",
		"name": "Кротик-подземник",
		"subtitle": "Смотритель корневых кладовых и целебных трав",
		"sprite": "res://assets/original/props/mw8_mole_npc.png",
		"portrait": "res://assets/original/ui/portrait_mole_villager.png",
		"accent": Color("#E08A3C"),
		"chirp": "earth_popuh",
		"button_label": "Помочь кротику и взять целебный корешок",
		"intro_lines": [
			"Ох-хо-хо, погляди-ка! Опять озорные трепухи раскопали мой погреб с репкой и перепутали банки с мятным вареньем! Поправишь со мной корешки? В долгу не останусь!",
			"Фонарик мой янтарный еле успевает за этими колючими непоседами: вчера прорыли ход прямо в мою кладовую целебных кореньев! Поможешь навести порядок?",
			"Ух, ну и шум сверху! То трепухи клубничку ищут, то бочонки катают… Зато у меня всегда припасён свежий луговой корешок и горсть пуговок для доброго друга!",
		],
		"deed_replies": [
			"Вот спасибо, золотые лапки! Кладовая снова в полном порядке — держи свежий листик мяты, +5 пуговок и +3 к Короне ♥",
			"Ай да помощник! Теперь ни один трепух не перепутает мои целебные корешки с шишками! Прими благодарность от всего подземелья ★",
			"Сердечное тебе спасибо! Шарфик поправил, фонарик горит ровно — заглядывай ещё, у меня под землёй всегда уютно!",
		],
	},
}

var resident_positions: Dictionary = {
	"krasotun": DEFAULT_POSITIONS["krasotun"],
	"mnemopuh": DEFAULT_POSITIONS["mnemopuh"],
	"mole": DEFAULT_POSITIONS["mole"],
}

var _residents: Dictionary = {}  # villager_id -> CanonResidentNpc
var _tex_cache: Dictionary = {}

# Built-in 16-bit Villager Story & Gift Card (CanvasLayer, layer = 61)
var _card_layer: CanvasLayer
var _card_root: Control
var _card_panel: PanelContainer
var _card_portrait_tex: TextureRect
var _card_portrait_bg: ColorRect
var _card_name_lbl: Label
var _card_sub_lbl: Label
var _card_badge_lbl: Label
var _card_badge_panel: PanelContainer
var _card_story_lbl: Label
var _card_reply_panel: PanelContainer
var _card_reply_lbl: Label
var _card_memories_box: VBoxContainer
var _card_action_btn: Button
var _card_close_btn: Button
var _active_villager_id: String = ""
var _selected_memory_id: String = ""
var _card_open: bool = false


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


func _get_cached_tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	var t: Texture2D = load_texture_safe(path)
	if t != null:
		_tex_cache[path] = t
	return t


func _make_9slice(tex: Texture2D, ml: int, mr: int, mt: int, mb: int, cl: int, cr: int, ct: int, cb: int) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = tex
	s.texture_margin_left = ml
	s.texture_margin_right = mr
	s.texture_margin_top = mt
	s.texture_margin_bottom = mb
	s.content_margin_left = cl
	s.content_margin_right = cr
	s.content_margin_top = ct
	s.content_margin_bottom = cb
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	return s


# ==============================================================================
# LIVING WORLD RESIDENT NODE
# ==============================================================================

class CanonResidentNpc extends Node2D:
	var villager_id: String = ""
	var display_name: String = ""
	var sprite_path: String = ""
	var accent_color: Color = Color.WHITE
	var home_pos: Vector2 = Vector2.ZERO
	var owner_expansion: Node2D

	var sprite_tex: Texture2D
	var _tex: Texture2D
	var _clock: float = 0.0
	var _stroll_offset: Vector2 = Vector2.ZERO
	var _facing_left: bool = false
	var _nameplate: PanelContainer

	func _get_target_height() -> float:
		return 42.0 if villager_id == "mole" else 38.0

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_tex = sprite_tex
		_clock = float(villager_id.length()) * 1.13

		# Native PlayerPopushok sensor interaction area (40 + 18 sensor = 58 px exact!)
		var area := Area2D.new()
		area.collision_layer = 4
		area.collision_mask = 0
		var col := CollisionShape2D.new()
		var sh := CircleShape2D.new()
		sh.radius = 40.0
		col.shape = sh
		col.position = Vector2(0.0, -8.0)
		area.add_child(col)
		add_child(area)

		_build_nameplate()

	func _build_nameplate() -> void:
		_nameplate = PanelContainer.new()
		_nameplate.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_nameplate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_nameplate.z_index = 8
		_nameplate.scale = Vector2(0.45, 0.45)

		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.18, 0.10, 0.06, 0.88)
		sb.border_color = accent_color.lightened(0.20)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(6)
		sb.content_margin_left = 8
		sb.content_margin_right = 8
		sb.content_margin_top = 2
		sb.content_margin_bottom = 2
		_nameplate.add_theme_stylebox_override("panel", sb)

		var lbl: Label = PopuhovoTheme.make_label(
			display_name,
			13,
			Color("#FFF8E8"),
			HORIZONTAL_ALIGNMENT_CENTER,
			false,
			true
		)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_nameplate.add_child(lbl)
		add_child(_nameplate)

		var sz: Vector2 = _nameplate.get_combined_minimum_size()
		_nameplate.size = sz
		var scaled_h: float = maxf(22.0, sz.y) * 0.45
		var head_clearance: float = _get_target_height() + 1.0
		if villager_id == "mnemopuh":
			head_clearance = _get_target_height() + 5.0
		elif villager_id == "mole":
			head_clearance = _get_target_height() + 3.5
		_nameplate.position = Vector2(-sz.x * 0.225, -(head_clearance + scaled_h))

	func set_anchor_position(pos: Vector2) -> void:
		home_pos = pos
		position = pos + _stroll_offset

	func get_prompt() -> String:
		return "Поговорить: %s [E]" % display_name

	func interact(p: Node) -> void:
		if p != null and p.has_method("play_interaction_emote"):
			p.play_interaction_emote("greet", 0.65, global_position)
		if owner_expansion != null and owner_expansion.has_method("open_villager_card"):
			owner_expansion.call("open_villager_card", villager_id)

	func _process(delta: float) -> void:
		_clock += delta
		match villager_id:
			"krasotun":
				# Graceful compact promenade around anchor (stays well clear of buildings)
				var prev_x: float = _stroll_offset.x
				_stroll_offset = Vector2(sin(_clock * 0.72) * 8.5, cos(_clock * 1.44) * 2.2)
				_facing_left = _stroll_offset.x < prev_x - 0.002
				position = home_pos + _stroll_offset
			"mnemopuh":
				# Serene floating sway right beside the northern shrine
				_stroll_offset = Vector2(sin(_clock * 0.55) * 3.0, 0.0)
				position = home_pos + _stroll_offset
			"mole":
				# Stays cozily tucked beside his mossy burrow mound
				_stroll_offset = Vector2.ZERO
				position = home_pos
		queue_redraw()

	func _draw() -> void:
		var bob_y: float = 0.0
		match villager_id:
			"krasotun":
				bob_y = sin(_clock * 3.4) * 1.3
			"mnemopuh":
				bob_y = -2.0 + sin(_clock * 2.0) * 2.1
			"mole":
				# Periodic cheerful pop-up beside his mossy burrow!
				var pop_cycle: float = sin(_clock * 1.9)
				bob_y = -maxf(0.0, pop_cycle) * 2.6

		# Ground shadow or mossy burrow mound
		if villager_id == "mole":
			# Hand-crafted cozy mossy earthen burrow mound tucked behind/beside the mole
			draw_circle(Vector2(11.0, 2.0), 14.0, Color("#4E3524"))
			draw_circle(Vector2(11.0, 0.0), 11.5, Color("#6A4B33"))
			draw_rect(Rect2(6.0, -3.0, 12.0, 4.0), Color("#4F8B4A"))
			draw_rect(Rect2(7.0, -6.0, 9.0, 3.5), Color("#6AB05A"))
			draw_circle(Vector2(11.0, 3.0), 6.5, Color("#24150D"))
			draw_rect(Rect2(-13.0, 2.0, 26.0, 4.0), Color(0.14, 0.08, 0.04, 0.28))
		else:
			var sh_rx: float = 12.0
			for dy in range(-3, 4):
				var hw: float = floorf(sh_rx * sqrt(maxf(0.0, 1.0 - pow(float(dy) / 3.5, 2.0))))
				if hw >= 1.0:
					draw_rect(Rect2(-hw, float(dy), hw * 2.0, 1.0), Color(0.14, 0.07, 0.03, 0.24))

		# Soft character aura behind sprite
		match villager_id:
			"krasotun":
				var glow_a: float = 0.14 + 0.08 * sin(_clock * 3.1)
				draw_circle(Vector2(0.0, -17.0 + bob_y), 19.0, Color(0.84, 0.56, 1.0, glow_a))
			"mnemopuh":
				var aura_a: float = 0.16 + 0.10 * sin(_clock * 2.4)
				draw_circle(Vector2(0.0, -18.0 + bob_y), 20.0, Color(0.76, 0.92, 1.0, aura_a))
			"mole":
				var lan_flick: float = 0.84 + 0.16 * sin(_clock * 6.4)
				draw_circle(Vector2(-13.5, -10.0 + bob_y), 16.0, Color(1.0, 0.78, 0.30, 0.24 * lan_flick))
				draw_circle(Vector2(-13.5, -10.0 + bob_y), 7.5, Color(1.0, 0.92, 0.56, 0.30 * lan_flick))

		# High-detail 2x 16-bit sprite (TEXTURE_FILTER_LINEAR) dynamically scaled to village-popuh height
		if _tex != null:
			var tw: float = maxf(1.0, float(_tex.get_width()))
			var th: float = maxf(1.0, float(_tex.get_height()))
			var dst_h: float = _get_target_height()
			var dst_w: float = tw * (dst_h / th)
			var dst := Rect2(-dst_w * 0.5, -dst_h + 2.0 + bob_y, dst_w, dst_h)
			if _facing_left and villager_id == "krasotun":
				dst = Rect2(dst_w * 0.5, -dst_h + 2.0 + bob_y, -dst_w, dst_h)
			draw_texture_rect(_tex, dst, false)
		else:
			draw_circle(Vector2(0.0, -14.0 + bob_y), 11.0, accent_color)

		# Foreground signature sparkles / memory motes / amber lantern dust
		match villager_id:
			"krasotun":
				# Floating golden & lilac 4-point fashion twinkles
				for i in range(5):
					var fi: float = float(i)
					var prog: float = fmod(_clock * 0.55 + fi * 0.21, 1.0)
					var sx: float = floorf(sin(_clock * 1.9 + fi * 1.7) * 16.0)
					var sy: float = floorf(-4.0 - prog * 30.0)
					var sa: float = sin(prog * PI) * 0.92
					var col: Color = Color(1.0, 0.92, 0.44, sa) if (i % 2 == 0) else Color(0.92, 0.68, 1.0, sa)
					draw_rect(Rect2(sx, sy - 2.0, 1.0, 5.0), col)
					draw_rect(Rect2(sx - 2.0, sy, 5.0, 1.0), col)
			"mnemopuh":
				# Orbiting golden memory motes symbolizing the 4 Lorebook chronicles
				var unlocked_cnt: int = FluffSystem.mnemopuh_memories.size()
				for i in range(4):
					var ang: float = _clock * 1.35 + float(i) * (TAU / 4.0)
					var mx: float = floorf(cos(ang) * 17.0)
					var my: float = floorf(-18.0 + sin(ang) * 6.5 + sin(_clock * 2.2 + float(i)) * 2.0)
					var bright: bool = i < unlocked_cnt
					var mcol: Color = Color(1.0, 0.92, 0.46, 0.95) if bright else Color(0.84, 0.94, 1.0, 0.68)
					draw_rect(Rect2(mx - 1.0, my - 1.0, 3.0, 3.0), mcol)
					draw_rect(Rect2(mx, my - 2.0, 1.0, 5.0), Color(mcol.r, mcol.g, mcol.b, mcol.a * 0.65))
					draw_rect(Rect2(mx - 2.0, my, 5.0, 1.0), Color(mcol.r, mcol.g, mcol.b, mcol.a * 0.65))
			"mole":
				# Warm floating amber firefly sparks rising from his lantern
				for i in range(3):
					var fi: float = float(i)
					var prog: float = fmod(_clock * 0.62 + fi * 0.34, 1.0)
					var lx: float = floorf(-13.5 + sin(_clock * 2.4 + fi * 2.0) * 4.5)
					var ly: float = floorf(-11.0 - prog * 18.0)
					var la: float = sin(prog * PI) * 0.88
					draw_rect(Rect2(lx, ly, 2.0, 2.0), Color(1.0, 0.86, 0.38, la))


# ==============================================================================
# LIFECYCLE
# ==============================================================================

func _ready() -> void:
	name = "CanonVillagersExpansion"
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	y_sort_enabled = true
	_spawn_all_residents()
	_build_villager_card_layer()

	if not EventBus.canon_expansion_updated.is_connected(_on_expansion_updated):
		EventBus.canon_expansion_updated.connect(_on_expansion_updated)
	if not EventBus.return_to_title_requested.is_connected(close_villager_card):
		EventBus.return_to_title_requested.connect(close_villager_card)
	if not EventBus.game_loaded.is_connected(_on_expansion_updated):
		EventBus.game_loaded.connect(_on_expansion_updated)


func _exit_tree() -> void:
	if _card_open:
		_card_open = false
		_sync_modal_state(false)
	if EventBus.canon_expansion_updated.is_connected(_on_expansion_updated):
		EventBus.canon_expansion_updated.disconnect(_on_expansion_updated)
	if EventBus.return_to_title_requested.is_connected(close_villager_card):
		EventBus.return_to_title_requested.disconnect(close_villager_card)
	if EventBus.game_loaded.is_connected(_on_expansion_updated):
		EventBus.game_loaded.disconnect(_on_expansion_updated)


func _spawn_all_residents() -> void:
	for ch in _residents.values():
		var n: Node = ch as Node
		if n != null and is_instance_valid(n):
			n.queue_free()
	_residents.clear()

	for vid: String in ["krasotun", "mnemopuh", "mole"]:
		var rdef: Dictionary = RESIDENT_DEFS.get(vid, {}) as Dictionary
		var npc := CanonResidentNpc.new()
		npc.name = "CanonResident_%s" % vid
		npc.villager_id = vid
		npc.display_name = str(rdef.get("name", vid))
		npc.sprite_path = str(rdef.get("sprite", ""))
		npc.sprite_tex = _get_cached_tex(npc.sprite_path)
		npc.accent_color = rdef.get("accent", Color.WHITE) as Color
		npc.owner_expansion = self
		var anchor: Vector2 = resident_positions.get(vid, DEFAULT_POSITIONS.get(vid, Vector2.ZERO)) as Vector2
		npc.set_anchor_position(anchor)
		add_child(npc)
		_residents[vid] = npc


# ==============================================================================
# PUBLIC COORDINATOR API
# ==============================================================================

func set_resident_position(villager_id: String, pos: Vector2) -> void:
	resident_positions[villager_id] = pos
	var npc: CanonResidentNpc = _residents.get(villager_id, null) as CanonResidentNpc
	if npc != null and is_instance_valid(npc):
		npc.set_anchor_position(pos)


func set_resident_positions(positions: Dictionary) -> void:
	for k: Variant in positions.keys():
		var vid: String = str(k)
		var v: Variant = positions[k]
		if v is Vector2:
			set_resident_position(vid, v as Vector2)


func get_resident_position(villager_id: String) -> Vector2:
	var npc: CanonResidentNpc = _residents.get(villager_id, null) as CanonResidentNpc
	if npc != null and is_instance_valid(npc):
		return npc.global_position if npc.is_inside_tree() else npc.position
	return resident_positions.get(villager_id, DEFAULT_POSITIONS.get(villager_id, Vector2.ZERO)) as Vector2


func get_interact_prompt(player_pos: Vector2) -> Dictionary:
	var best_id: String = _find_nearest_resident_id(player_pos)
	if best_id.is_empty():
		return {}
	var rdef: Dictionary = RESIDENT_DEFS.get(best_id, {}) as Dictionary
	var display_name: String = str(rdef.get("name", best_id))
	return {
		"label": "Поговорить: %s [E]" % display_name,
		"id": best_id,
	}


func interact_near(player_pos: Vector2) -> bool:
	var best_id: String = _find_nearest_resident_id(player_pos)
	if best_id.is_empty():
		return false
	open_villager_card(best_id)
	return true


func open_villager_card(villager_id: String) -> void:
	if not RESIDENT_DEFS.has(villager_id):
		return
	if _card_layer == null:
		_build_villager_card_layer()

	var already_same: bool = _card_open and _active_villager_id == villager_id
	_active_villager_id = villager_id
	_selected_memory_id = ""

	if not already_same:
		var rdef: Dictionary = RESIDENT_DEFS[villager_id] as Dictionary
		AudioSystem.play_chirp(str(rdef.get("chirp", "player_baby")))
		AudioSystem.play_page_turn()

	_card_open = true
	_card_layer.visible = true
	if _card_root != null:
		_card_root.visible = true
	_refresh_card_contents("")
	_sync_modal_state(true)


func close_villager_card() -> void:
	if not _card_open:
		return
	_card_open = false
	_active_villager_id = ""
	if _card_layer != null:
		_card_layer.visible = false
	if _card_root != null:
		_card_root.visible = false
	AudioSystem.play_ui_click()
	_sync_modal_state(false)


func is_card_open() -> bool:
	return _card_open


func _find_nearest_resident_id(player_pos: Vector2) -> String:
	var best_id: String = ""
	var best_dist: float = INTERACT_RADIUS
	for vid: String in ["krasotun", "mnemopuh", "mole"]:
		var rpos: Vector2 = get_resident_position(vid)
		var d: float = player_pos.distance_to(rpos)
		if d <= best_dist:
			best_dist = d
			best_id = vid
	return best_id


func _sync_modal_state(blocking: bool) -> void:
	if blocking:
		EventBus.ui_modal_changed.emit(true)
	else:
		var ui_layer: Node = null
		if is_inside_tree() and get_tree() != null and get_tree().root != null:
			ui_layer = get_tree().root.get_node_or_null("Main/UILayer")
		if ui_layer != null:
			PopuhovoTheme.sync_modal_lock(ui_layer)
		else:
			EventBus.ui_modal_changed.emit(false)


# ==============================================================================
# 16-BIT VILLAGER STORY & GIFT CARD (CanvasLayer, layer = 61)
# ==============================================================================

func _build_villager_card_layer() -> void:
	if _card_layer != null and is_instance_valid(_card_layer):
		return

	_card_layer = CanvasLayer.new()
	_card_layer.name = "CanonVillagerCardLayer"
	_card_layer.layer = 61
	_card_layer.visible = false
	add_child(_card_layer)

	_card_root = Control.new()
	_card_root.name = "CanonVillagerCardRoot"
	_card_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_card_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_card_root.process_mode = Node.PROCESS_MODE_ALWAYS
	_card_layer.add_child(_card_root)

	var scrim := ColorRect.new()
	scrim.name = "CardScrim"
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.06, 0.035, 0.02, 0.64)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	scrim.gui_input.connect(_on_scrim_gui_input)
	_card_root.add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_root.add_child(center)

	_card_panel = PanelContainer.new()
	_card_panel.name = "CanonVillagerCardPanel"
	_card_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_card_panel.custom_minimum_size = Vector2(640.0, 0.0)
	_card_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_card_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_card_panel.add_theme_stylebox_override("panel", _make_card_parchment_style())
	center.add_child(_card_panel)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 12)
	_card_panel.add_child(vbox)

	# --- HEADER: Framed Gold Portrait + Name, Subtitle & Status Pill ---
	var header := HBoxContainer.new()
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_theme_constant_override("separation", 14)
	vbox.add_child(header)

	var portrait_holder := Control.new()
	portrait_holder.custom_minimum_size = Vector2(96.0, 76.0)
	portrait_holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	portrait_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(portrait_holder)

	_card_portrait_bg = ColorRect.new()
	_card_portrait_bg.position = Vector2(6.0, 6.0)
	_card_portrait_bg.size = Vector2(84.0, 64.0)
	_card_portrait_bg.color = Color(0.95, 0.90, 0.84, 1.0)
	_card_portrait_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait_holder.add_child(_card_portrait_bg)

	var clip_box := Control.new()
	clip_box.position = Vector2(7.0, 7.0)
	clip_box.size = Vector2(82.0, 62.0)
	clip_box.clip_contents = true
	clip_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait_holder.add_child(clip_box)

	var p_center := CenterContainer.new()
	p_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	p_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_box.add_child(p_center)

	_card_portrait_tex = TextureRect.new()
	_card_portrait_tex.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_card_portrait_tex.custom_minimum_size = Vector2(72.0, 60.0)
	_card_portrait_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_card_portrait_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_card_portrait_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_center.add_child(_card_portrait_tex)

	var frame_ov := TextureRect.new()
	frame_ov.texture = _get_cached_tex(PATH_PORTRAIT_FRAME_GOLD)
	frame_ov.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame_ov.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame_ov.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame_ov.stretch_mode = TextureRect.STRETCH_SCALE
	frame_ov.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait_holder.add_child(frame_ov)

	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_col.add_theme_constant_override("separation", 4)
	header.add_child(title_col)

	var top_line := HBoxContainer.new()
	top_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_line.add_theme_constant_override("separation", 8)
	title_col.add_child(top_line)

	_card_name_lbl = PopuhovoTheme.make_label("", 22, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_card_name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_line.add_child(_card_name_lbl)

	_card_badge_panel = PanelContainer.new()
	_card_badge_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = Color(0.24, 0.13, 0.06, 0.94)
	bsb.border_color = Color("#E8BC52")
	bsb.set_border_width_all(2)
	bsb.set_corner_radius_all(6)
	bsb.content_margin_left = 10
	bsb.content_margin_right = 10
	bsb.content_margin_top = 3
	bsb.content_margin_bottom = 3
	_card_badge_panel.add_theme_stylebox_override("panel", bsb)
	top_line.add_child(_card_badge_panel)

	_card_badge_lbl = PopuhovoTheme.make_label("", 13, Color("#FFE87A"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_card_badge_panel.add_child(_card_badge_lbl)

	_card_sub_lbl = PopuhovoTheme.make_label("", 14, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false)
	title_col.add_child(_card_sub_lbl)

	# --- STORY & DIALOGUE BOX ---
	var story_box := PanelContainer.new()
	story_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ssb := StyleBoxFlat.new()
	ssb.bg_color = Color(0.98, 0.94, 0.84, 0.92)
	ssb.border_color = Color(0.68, 0.50, 0.28, 0.72)
	ssb.set_border_width_all(1)
	ssb.set_corner_radius_all(8)
	ssb.content_margin_left = 14
	ssb.content_margin_right = 14
	ssb.content_margin_top = 10
	ssb.content_margin_bottom = 10
	story_box.add_theme_stylebox_override("panel", ssb)
	vbox.add_child(story_box)

	_card_story_lbl = PopuhovoTheme.make_label("", 16, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false)
	_card_story_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_story_lbl.custom_minimum_size = Vector2(540.0, 0.0)
	story_box.add_child(_card_story_lbl)

	# --- MNEMOPUH 4 MEMORIES LIST (visible only for Мнемопух) ---
	_card_memories_box = VBoxContainer.new()
	_card_memories_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_card_memories_box.add_theme_constant_override("separation", 6)
	_card_memories_box.visible = false
	vbox.add_child(_card_memories_box)

	# --- WARM REPLY / REWARD FEEDBACK RIBBON ---
	_card_reply_panel = PanelContainer.new()
	_card_reply_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_card_reply_panel.visible = false
	var rsb := StyleBoxFlat.new()
	rsb.bg_color = Color(0.96, 0.90, 0.72, 0.96)
	rsb.border_color = Color("#C98E2E")
	rsb.set_border_width_all(2)
	rsb.set_corner_radius_all(8)
	rsb.content_margin_left = 12
	rsb.content_margin_right = 12
	rsb.content_margin_top = 8
	rsb.content_margin_bottom = 8
	_card_reply_panel.add_theme_stylebox_override("panel", rsb)
	vbox.add_child(_card_reply_panel)

	_card_reply_lbl = PopuhovoTheme.make_label("", 14, Color("#3B1F09"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_card_reply_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_reply_panel.add_child(_card_reply_lbl)

	# --- FOOTER BUTTONS (Gilded CTA + Parchment Close) ---
	var btn_row := HBoxContainer.new()
	btn_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_row.add_theme_constant_override("separation", 12)
	vbox.add_child(btn_row)

	_card_action_btn = _make_styled_card_button("Действие", true)
	_card_action_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_card_action_btn.pressed.connect(_on_card_action_pressed)
	btn_row.add_child(_card_action_btn)

	_card_close_btn = _make_styled_card_button("До встречи [Esc]", false)
	_card_close_btn.custom_minimum_size = Vector2(168.0, 42.0)
	_card_close_btn.pressed.connect(close_villager_card)
	btn_row.add_child(_card_close_btn)


func _make_card_parchment_style() -> StyleBox:
	var t_parch: Texture2D = _get_cached_tex(PATH_PARCHMENT_9SLICE)
	if t_parch != null:
		return _make_9slice(t_parch, 20, 20, 20, 20, 24, 24, 20, 20)
	var t_gold: Texture2D = _get_cached_tex(PATH_CARD_FRAME_GOLD)
	if t_gold != null:
		return _make_9slice(t_gold, 20, 20, 20, 20, 24, 24, 20, 20)
	return PopuhovoTheme.make_journal_box(24, 20)


func _make_styled_card_button(label_text: String, is_gold: bool) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.custom_minimum_size = Vector2(180.0, 42.0)
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", 15)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color(0.08, 0.03, 0.01, 1.0))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.97, 0.88, 0.55))
	btn.add_theme_constant_override("outline_size", 1)

	var p_norm: String = PATH_BTN_GOLD_NORMAL if is_gold else PATH_BTN_PARCH_NORMAL
	var p_hov: String = PATH_BTN_GOLD_HOVER if is_gold else PATH_BTN_PARCH_HOVER
	var t_norm: Texture2D = _get_cached_tex(p_norm)
	var t_hov: Texture2D = _get_cached_tex(p_hov)
	if t_norm != null:
		btn.add_theme_stylebox_override("normal", _make_9slice(t_norm, 12, 12, 8, 8, 14, 14, 8, 8))
	if t_hov != null:
		btn.add_theme_stylebox_override("hover", _make_9slice(t_hov, 12, 12, 8, 8, 14, 14, 8, 8))
		btn.add_theme_stylebox_override("pressed", _make_9slice(t_hov, 12, 12, 8, 8, 14, 14, 9, 7))
	return btn


func _refresh_card_contents(reply_text: String = "") -> void:
	if _active_villager_id.is_empty() or not RESIDENT_DEFS.has(_active_villager_id):
		return

	var rdef: Dictionary = RESIDENT_DEFS[_active_villager_id] as Dictionary
	var accent: Color = rdef.get("accent", Color("#D9A84E")) as Color

	_card_name_lbl.text = str(rdef.get("name", _active_villager_id))
	_card_sub_lbl.text = str(rdef.get("subtitle", ""))
	_card_portrait_tex.texture = _get_cached_tex(str(rdef.get("portrait", "")))
	_card_portrait_bg.color = Color(
		lerpf(0.96, accent.r, 0.24),
		lerpf(0.93, accent.g, 0.24),
		lerpf(0.86, accent.b, 0.24),
		1.0
	)

	var raw_intros: Variant = rdef.get("intro_lines", [])
	var intros: Array[String] = []
	if raw_intros is Array:
		for s: Variant in (raw_intros as Array):
			intros.append(str(s))

	_card_memories_box.visible = (_active_villager_id == "mnemopuh")

	match _active_villager_id:
		"krasotun":
			var cnt: int = FluffSystem.krasotun_makeovers
			_card_badge_lbl.text = "Преображений: %d ★" % cnt
			if not intros.is_empty():
				_card_story_lbl.text = intros[cnt % intros.size()]
			_card_action_btn.text = str(rdef.get("button_label", "Навести лоск у Красотуна!"))

		"mnemopuh":
			var unlocked_cnt: int = _count_unlocked_memories()
			var total_cnt: int = MNEMOPUH_MEMORIES.size()
			_card_badge_lbl.text = "%d / %d воспоминаний" % [unlocked_cnt, total_cnt]
			var next_mem: Dictionary = _get_next_locked_memory()
			if not _selected_memory_id.is_empty():
				var sel_mem: Dictionary = _find_memory_by_id(_selected_memory_id)
				if not sel_mem.is_empty():
					_card_story_lbl.text = "«%s»\n%s" % [str(sel_mem.get("title", "")), str(sel_mem.get("text", ""))]
			elif not intros.is_empty():
				_card_story_lbl.text = intros[unlocked_cnt % intros.size()]

			if next_mem.is_empty():
				_card_action_btn.text = "Перечитать золотую летопись ★"
			else:
				_card_action_btn.text = "Пробудить: «%s» ✦" % str(next_mem.get("title", ""))
			_rebuild_memories_list()

		"mole":
			var resolved: int = FluffSystem.mole_complaints_resolved
			_card_badge_lbl.text = "Помощь кротику: %d ♥" % resolved
			if not intros.is_empty():
				_card_story_lbl.text = intros[resolved % intros.size()]
			_card_action_btn.text = str(rdef.get("button_label", "Помочь кротику и взять целебный корешок"))

	if not reply_text.is_empty():
		_card_reply_lbl.text = reply_text
		_card_reply_panel.visible = true
	else:
		_card_reply_panel.visible = false


func _rebuild_memories_list() -> void:
	for ch in _card_memories_box.get_children():
		_card_memories_box.remove_child(ch)
		ch.queue_free()

	for mem: Dictionary in MNEMOPUH_MEMORIES:
		var mid: String = str(mem.get("id", ""))
		var mtitle: String = str(mem.get("title", ""))
		var unlocked: bool = FluffSystem.mnemopuh_memories.has(mid)
		var btn: Button = _make_styled_card_button(
			("%s  %s" % ["★" if unlocked else "✦", mtitle]),
			unlocked and _selected_memory_id == mid
		)
		btn.custom_minimum_size = Vector2(0.0, 34.0)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.add_theme_font_size_override("font_size", 14)
		if unlocked:
			btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
			btn.pressed.connect(func() -> void:
				AudioSystem.play_page_turn()
				_selected_memory_id = mid
				_refresh_card_contents("Воспоминание из летописи Мнемопуха ★")
			)
		else:
			btn.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)
			btn.pressed.connect(func() -> void:
				_unlock_mnemopuh_memory(mem)
			)
		_card_memories_box.add_child(btn)


func _count_unlocked_memories() -> int:
	var c: int = 0
	for mem: Dictionary in MNEMOPUH_MEMORIES:
		if FluffSystem.mnemopuh_memories.has(str(mem.get("id", ""))):
			c += 1
	return c


func _get_next_locked_memory() -> Dictionary:
	for mem: Dictionary in MNEMOPUH_MEMORIES:
		if not FluffSystem.mnemopuh_memories.has(str(mem.get("id", ""))):
			return mem
	return {}


func _find_memory_by_id(mem_id: String) -> Dictionary:
	for mem: Dictionary in MNEMOPUH_MEMORIES:
		if str(mem.get("id", "")) == mem_id:
			return mem
	return {}


func _unlock_mnemopuh_memory(mem: Dictionary) -> void:
	var mid: String = str(mem.get("id", ""))
	var mtitle: String = str(mem.get("title", ""))
	if mid.is_empty():
		return
	FluffSystem.record_canon_villager_deed("mnemopuh", mid)
	_selected_memory_id = mid
	AudioSystem.play_story_chime()
	_spawn_villager_burst("mnemopuh", Color(0.84, 0.94, 1.0, 0.96))
	var unlocked_cnt: int = _count_unlocked_memories()
	var reply: String = "Открыто воспоминание «%s» (%d / %d)! +4 к Короне и +4 пуговки ★" % [
		mtitle, unlocked_cnt, MNEMOPUH_MEMORIES.size()
	]
	EventBus.toast_message.emit(reply)
	_refresh_card_contents(reply)


func _on_card_action_pressed() -> void:
	if _active_villager_id.is_empty():
		return

	match _active_villager_id:
		"krasotun":
			FluffSystem.record_canon_villager_deed("krasotun")
			EventBus.needs_changed.emit(
				int(roundf(FluffSystem.hunger)),
				int(roundf(FluffSystem.groom)),
				int(roundf(FluffSystem.cleanliness)),
				int(roundf(FluffSystem.energy))
			)
			AudioSystem.play_celebrate_chord()
			_spawn_villager_burst("krasotun", Color(0.88, 0.62, 1.0, 0.98))
			_spawn_player_sparkle_burst(Color(1.0, 0.92, 0.54, 0.96))
			var kdef: Dictionary = RESIDENT_DEFS["krasotun"] as Dictionary
			var raw_replies: Variant = kdef.get("deed_replies", [])
			var reply: String = "Лоск наведён! Уход 100%, +15 пушёности и +3 к Короне ★"
			if raw_replies is Array and not (raw_replies as Array).is_empty():
				var arr: Array = raw_replies as Array
				reply = str(arr[(FluffSystem.krasotun_makeovers - 1) % arr.size()])
			EventBus.toast_message.emit("Красотун навёл лоск! Шёрстка сияет сиреневым шёлком ★")
			_refresh_card_contents(reply)

		"mnemopuh":
			var next_mem: Dictionary = _get_next_locked_memory()
			if not next_mem.is_empty():
				_unlock_mnemopuh_memory(next_mem)
			else:
				var idx: int = 0
				for i in range(MNEMOPUH_MEMORIES.size()):
					if str(MNEMOPUH_MEMORIES[i].get("id", "")) == _selected_memory_id:
						idx = (i + 1) % MNEMOPUH_MEMORIES.size()
						break
				var pick: Dictionary = MNEMOPUH_MEMORIES[idx]
				_selected_memory_id = str(pick.get("id", ""))
				AudioSystem.play_story_chime()
				_spawn_villager_burst("mnemopuh", Color(1.0, 0.92, 0.56, 0.96))
				_refresh_card_contents("Все 4 воспоминания Мнемопуха собраны! Хранитель тепло улыбается тебе ★")

		"mole":
			FluffSystem.record_canon_villager_deed("mole")
			AudioSystem.play_pickup()
			AudioSystem.play_story_chime()
			_spawn_villager_burst("mole", Color(1.0, 0.82, 0.36, 0.98))
			var mdef: Dictionary = RESIDENT_DEFS["mole"] as Dictionary
			var raw_mreplies: Variant = mdef.get("deed_replies", [])
			var mreply: String = "Кротик благодарит тебя! +1 листик мяты, +5 пуговок и +3 к Короне ♥"
			if raw_mreplies is Array and not (raw_mreplies as Array).is_empty():
				var marr: Array = raw_mreplies as Array
				mreply = str(marr[(FluffSystem.mole_complaints_resolved - 1) % marr.size()])
			EventBus.toast_message.emit("Кротик-подземник подарил целебный листик мяты и +5 пуговок ♥")
			_refresh_card_contents(mreply)


func _on_expansion_updated() -> void:
	if _card_open and not _active_villager_id.is_empty():
		_refresh_card_contents(_card_reply_lbl.text if (_card_reply_panel != null and _card_reply_panel.visible) else "")


func _on_scrim_gui_input(event: InputEvent) -> void:
	if not _card_open:
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			get_viewport().set_input_as_handled()
			close_villager_card()


func _input(event: InputEvent) -> void:
	if not _card_open:
		return
	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_ESCAPE or event.is_action_pressed("toggle_pause"):
				get_viewport().set_input_as_handled()
				close_villager_card()


func _spawn_villager_burst(villager_id: String, col: Color) -> void:
	var pos: Vector2 = get_resident_position(villager_id)
	var local_pos: Vector2 = to_local(pos) if is_inside_tree() else pos
	_spawn_sparkle_at(local_pos + Vector2(0.0, -16.0), col)


func _spawn_player_sparkle_burst(col: Color) -> void:
	if not is_inside_tree() or get_tree() == null:
		return
	var players: Array[Node] = get_tree().get_nodes_in_group("player")
	for p: Node in players:
		if p is Node2D and is_instance_valid(p):
			_spawn_sparkle_at(to_local((p as Node2D).global_position) + Vector2(0.0, -10.0), col)
			break


func _spawn_sparkle_at(local_pos: Vector2, col: Color) -> void:
	var p := CPUParticles2D.new()
	p.position = local_pos
	p.one_shot = true
	p.explosiveness = 0.88
	p.amount = 18
	p.lifetime = 0.82
	p.direction = Vector2.UP
	p.spread = 170.0
	p.initial_velocity_min = 14.0
	p.initial_velocity_max = 34.0
	p.gravity = Vector2(0.0, 12.0)
	p.scale_amount_min = 1.4
	p.scale_amount_max = 2.6
	p.color = col
	p.z_index = 20
	add_child(p)
	p.emitting = true
	var t := Timer.new()
	t.one_shot = true
	t.wait_time = 1.05
	p.add_child(t)
	t.timeout.connect(p.queue_free)
	t.start()
