class_name SandboxWorldToys
extends Node2D

## World-side cozy sandbox toys & flute VFX mounted in Village and remote zones:
## - Interactable checkered picnic blanket with rising teapot steam & gentle NPC/companion attraction
## - Physics-simulated knitted yarn ball kicked by player and batted back by nearby friends
## - Floating iridescent soap bubbles that pop into rainbow sparkles when touched
## - Musical note ripples and secret melody magic (blooming flowers, firefly spiral, friend call, sunlit petals)

const PICNIC_TEX_PATH := "res://assets/original/sandbox/sandbox_picnic_blanket.png"
const YARN_TEX_PATH := "res://assets/original/sandbox/sandbox_yarn_ball.png"
const TEA_SET_TEX := preload("res://assets/original/sandbox/sandbox_tea_set.png")
const SPARKLE_BLOSSOM_TEX := preload("res://assets/original/sandbox/sandbox_sparkle_blossom.png")

const PICNIC_PACK_DIST := 44.0
const PICNIC_FRIEND_HEART_RADIUS := 140.0
const PICNIC_ATTRACT_RADIUS := 180.0
const PICNIC_MAX_INVITED_GUESTS := 3
const YARN_PLAYER_KICK_RADIUS := 18.0
const YARN_NPC_BAT_RADIUS := 24.0
const YARN_IDLE_DESPAWN_SEC := 45.0
const BUBBLE_POP_RADIUS := 16.0

const NOTE_PALETTE: Array[Color] = [
	Color(1.0, 0.52, 0.56, 1.0),
	Color(1.0, 0.74, 0.44, 1.0),
	Color(1.0, 0.92, 0.46, 1.0),
	Color(0.56, 0.94, 0.66, 1.0),
	Color(0.52, 0.88, 1.0, 1.0),
	Color(0.66, 0.72, 1.0, 1.0),
	Color(0.88, 0.64, 1.0, 1.0),
	Color(1.0, 0.86, 0.58, 1.0),
]

const RAINBOW_SPARKLE_COLORS: Array[Color] = [
	Color(1.0, 0.58, 0.78, 1.0),
	Color(1.0, 0.90, 0.48, 1.0),
	Color(0.56, 0.96, 0.80, 1.0),
	Color(0.54, 0.86, 1.0, 1.0),
	Color(0.86, 0.68, 1.0, 1.0),
]

const YARN_NPC_CHIRPS: Array[String] = [
	"Лови!",
	"Опа!",
	"Прыг-скок!",
	"Пиии!",
]

const PICNIC_NPC_CHIRPS: Array[String] = [
	"Вкусный чаёк! ♥",
	"Как уютно!",
	"Ммм, сладко! ♥",
]

const TEA_GUEST_ARRIVAL_CHIRPS: Dictionary = {
	"larn": "Искристое спокойствие… чудесный чай!",
	"otsi": "Ого! Пикник с ягодными пирогами — я здесь!",
	"swamp_master": "Тёплый мох и душистый пар, славно!",
	"gnezdyuh": "Ох, как уютно! Сейчас укрою всех хвостиком!",
	"snezhik": "Пи-пи! Как здорово пить чай вместе!",
	"strawberry_popuh": "Ах, какой очаровательный фарфоровый сервиз!",
	"royal_popuh": "Мух! Королевское чаепитие на славу!",
	"mint_popuh": "Замечательно! Запишу аромат чая в тетрадь!",
	"marsh_popuh": "Болотные огоньки привели меня прямо на чаёк!",
	"frost_elder": "Северный ветер донёс весть о тёплом чае!",
}

const TEA_GUEST_FEAST_CHIRPS: Dictionary = {
	"larn": "Аромат северных звёзд… благодарю. ♥",
	"otsi": "Вот это пир! Ещё кусочек ягодного пирога! ♥",
	"swamp_master": "Хорош чаёк, прямо как под Тёплым куполом! ♥",
	"gnezdyuh": "Прямо как в доброй сказке! ♥",
	"snezhik": "Ушки сразу согрелись! ♥",
	"strawberry_popuh": "Нежнее клубничного тортика! ♥",
	"royal_popuh": "Достойно Золотой Короны! ♥",
	"mint_popuh": "Освежающий и вдохновляющий букет! ♥",
	"marsh_popuh": "Тихое тепло и сладкая морошка! ♥",
	"frost_elder": "Согревает даже снежные вершины! ♥",
}

const TEA_GUEST_SEAT_OFFSETS: Array[Vector2] = [
	Vector2(-34.0, -4.0),
	Vector2(34.0, -4.0),
	Vector2(0.0, -24.0),
]


class PicnicBlanketNode extends Node2D:
	var owner_toys: SandboxWorldToys
	var sprite: Sprite2D
	var tea_set_sprite: Sprite2D
	var interact_area: Area2D
	var steam_clock: float = 0.0

	func _init() -> void:
		z_index = -2
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func setup(toys: SandboxWorldToys) -> void:
		owner_toys = toys
		sprite = Sprite2D.new()
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if ResourceLoader.exists(PICNIC_TEX_PATH):
			sprite.texture = load(PICNIC_TEX_PATH) as Texture2D
		sprite.scale = Vector2(0.85, 0.85)
		add_child(sprite)

		tea_set_sprite = Sprite2D.new()
		tea_set_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tea_set_sprite.texture = TEA_SET_TEX
		tea_set_sprite.scale = Vector2(0.75, 0.75)
		tea_set_sprite.position = Vector2(0.0, -3.0)
		tea_set_sprite.z_index = 1
		add_child(tea_set_sprite)

		interact_area = Area2D.new()
		interact_area.collision_layer = 4
		interact_area.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 28.0
		col.shape = shape
		interact_area.add_child(col)
		add_child(interact_area)

	func get_prompt() -> String:
		return DataRegistry.loc("PROMPT_PICNIC_JOIN")

	func interact(player: Node) -> void:
		if owner_toys != null and is_instance_valid(owner_toys):
			owner_toys._on_picnic_interacted(player)

	func _draw() -> void:
		# Soft grass contact shadow under checkered blanket
		var shadow_col := Color(0.10, 0.16, 0.08, 0.22)
		for dy in range(-12, 13):
			var half_w := floorf(25.0 * sqrt(maxf(0.0, 1.0 - pow(float(dy) / 12.5, 2.0))))
			if half_w >= 1.0:
				draw_rect(Rect2(-half_w, float(dy) + 5.0, half_w * 2.0, 1.0), shadow_col)


class YarnBallNode extends Node2D:
	var sprite: Sprite2D
	var z_height: float = 0.0
	var squash: float = 0.0

	func _init() -> void:
		z_index = 1
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func setup() -> void:
		sprite = Sprite2D.new()
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if ResourceLoader.exists(YARN_TEX_PATH):
			sprite.texture = load(YARN_TEX_PATH) as Texture2D
		sprite.scale = Vector2(0.68, 0.68)
		sprite.position = Vector2(0.0, -5.0)
		add_child(sprite)

	func sync_visual(spin_angle: float) -> void:
		if sprite != null:
			sprite.position = Vector2(0.0, -5.0 - z_height)
			sprite.rotation = spin_angle
			var sx := 0.68 * (1.0 + squash * 0.22)
			var sy := 0.68 * (1.0 - squash * 0.18)
			sprite.scale = Vector2(sx, sy)
		queue_redraw()

	func _draw() -> void:
		# Soft pixel shadow ellipse beneath rolling/hopping yarn ball
		var h_factor := clampf(1.0 - z_height / 42.0, 0.42, 1.0)
		var rx := 7.0 * h_factor
		var ry := 2.8 * h_factor
		var col := Color(0.09, 0.16, 0.08, 0.30 * h_factor)
		var ry_i := maxi(1, int(round(ry)))
		for dy in range(-ry_i, ry_i + 1):
			var half_w := floorf(rx * sqrt(maxf(0.0, 1.0 - pow(float(dy) / maxf(1.0, ry), 2.0))))
			if half_w >= 1.0:
				draw_rect(Rect2(-half_w, float(dy) + 2.0, half_w * 2.0, 1.0), col)


class GroundVfxLayer extends Node2D:
	var owner_toys: SandboxWorldToys

	func _init() -> void:
		z_index = -1
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		if owner_toys != null and is_instance_valid(owner_toys):
			owner_toys._draw_ground_vfx(self)


class AirVfxLayer extends Node2D:
	var owner_toys: SandboxWorldToys

	func _init() -> void:
		z_index = 14
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		if owner_toys != null and is_instance_valid(owner_toys):
			owner_toys._draw_air_vfx(self)


var _ground_vfx: GroundVfxLayer
var _air_vfx: AirVfxLayer

var _picnic_node: PicnicBlanketNode
var _picnic_heart_boosted: Array[String] = []
var _picnic_guests: Array[Dictionary] = []
var _spawned_tea_guests: Array[Node] = []
var _returning_npcs: Array[Dictionary] = []
var _picnic_feast_busy: bool = false

var _yarn_node: YarnBallNode
var _yarn_vel: Vector2 = Vector2.ZERO
var _yarn_z_vel: float = 0.0
var _yarn_spin: float = 0.0
var _yarn_idle_timer: float = 0.0
var _yarn_player_cd: float = 0.0
var _yarn_npc_cd: float = 0.0

var _bubbles: Array[Dictionary] = []
var _sparkles: Array[Dictionary] = []
var _notes: Array[Dictionary] = []
var _ripples: Array[Dictionary] = []
var _flowers: Array[Dictionary] = []
var _fireflies: Array[Dictionary] = []
var _sun_rings: Array[Dictionary] = []
var _petals: Array[Dictionary] = []
var _hearts: Array[Dictionary] = []

var _clock: float = 0.0
var _dialogue_open: bool = false
var _ui_modal_open: bool = false


func _ready() -> void:
	name = "SandboxWorldToys"
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	_ground_vfx = GroundVfxLayer.new()
	_ground_vfx.owner_toys = self
	add_child(_ground_vfx)

	_air_vfx = AirVfxLayer.new()
	_air_vfx.owner_toys = self
	add_child(_air_vfx)

	EventBus.picnic_requested.connect(_on_picnic_requested)
	EventBus.tea_party_invite_requested.connect(_on_tea_party_invite_requested)
	EventBus.toy_spawn_requested.connect(_on_toy_spawn_requested)
	EventBus.flute_played.connect(_on_flute_played)
	EventBus.dialogue_requested.connect(_on_dialogue_requested)
	EventBus.dialogue_closed.connect(_on_dialogue_closed)
	EventBus.ui_modal_changed.connect(_on_ui_modal_changed)


func _on_dialogue_requested(_id: String, _npc: Node) -> void:
	_dialogue_open = true


func _on_dialogue_closed() -> void:
	_dialogue_open = false


func _on_ui_modal_changed(is_blocking: bool) -> void:
	_ui_modal_open = is_blocking


func _exit_tree() -> void:
	if EventBus.picnic_requested.is_connected(_on_picnic_requested):
		EventBus.picnic_requested.disconnect(_on_picnic_requested)
	if EventBus.tea_party_invite_requested.is_connected(_on_tea_party_invite_requested):
		EventBus.tea_party_invite_requested.disconnect(_on_tea_party_invite_requested)
	if EventBus.toy_spawn_requested.is_connected(_on_toy_spawn_requested):
		EventBus.toy_spawn_requested.disconnect(_on_toy_spawn_requested)
	if EventBus.flute_played.is_connected(_on_flute_played):
		EventBus.flute_played.disconnect(_on_flute_played)
	if EventBus.dialogue_requested.is_connected(_on_dialogue_requested):
		EventBus.dialogue_requested.disconnect(_on_dialogue_requested)
	if EventBus.dialogue_closed.is_connected(_on_dialogue_closed):
		EventBus.dialogue_closed.disconnect(_on_dialogue_closed)
	if EventBus.ui_modal_changed.is_connected(_on_ui_modal_changed):
		EventBus.ui_modal_changed.disconnect(_on_ui_modal_changed)
	_clear_spawned_tea_guests(false)


func _get_active_player() -> Node2D:
	for p in get_tree().get_nodes_in_group("player"):
		if p != null and is_instance_valid(p) and p is Node2D and (p as Node2D).is_visible_in_tree():
			return p as Node2D
	return null


func _get_world_bounds() -> Rect2:
	var min_x := 40.0
	var min_y := 40.0
	var max_x := 1540.0
	var max_y := 1160.0
	var cam := get_viewport().get_camera_2d()
	if cam != null:
		if cam.limit_right > 120 and cam.limit_right < 100000:
			max_x = minf(max_x, float(cam.limit_right) - 28.0)
		if cam.limit_bottom > 120 and cam.limit_bottom < 100000:
			max_y = minf(max_y, float(cam.limit_bottom) - 28.0)
		if cam.limit_left > -100000 and cam.limit_left >= 0:
			min_x = maxf(min_x, float(cam.limit_left) + 28.0)
		if cam.limit_top > -100000 and cam.limit_top >= 0:
			min_y = maxf(min_y, float(cam.limit_top) + 28.0)
	return Rect2(min_x, min_y, maxf(64.0, max_x - min_x), maxf(64.0, max_y - min_y))


func _clamp_world_pos(pos: Vector2) -> Vector2:
	var b := _get_world_bounds()
	return Vector2(
		clampf(pos.x, b.position.x, b.position.x + b.size.x),
		clampf(pos.y, b.position.y, b.position.y + b.size.y)
	)


func _collect_world_npcs() -> Array[NpcPopushok]:
	var found: Array[NpcPopushok] = []
	var containers: Array[Node] = []
	var parent_node := get_parent()
	if parent_node != null:
		containers.append(parent_node)
		var ysort_child: Variant = parent_node.get("_ysort")
		if ysort_child is Node and is_instance_valid(ysort_child) and not containers.has(ysort_child):
			containers.append(ysort_child as Node)
		var grand := parent_node.get_parent()
		if grand != null:
			var grand_ysort: Variant = grand.get("_ysort")
			if grand_ysort is Node and is_instance_valid(grand_ysort) and not containers.has(grand_ysort):
				containers.append(grand_ysort as Node)
	for c in containers:
		for child in c.get_children():
			if child is NpcPopushok and is_instance_valid(child):
				var npc := child as NpcPopushok
				if npc.visible and npc.is_visible_in_tree() and not found.has(npc):
					found.append(npc)
	return found


func _is_npc_idle_available(npc: NpcPopushok) -> bool:
	if npc == null or not is_instance_valid(npc) or not npc.visible or not npc.is_visible_in_tree():
		return false
	if npc.is_following_player:
		return false
	if bool(npc.get("_is_washing_at_bath")):
		return false
	if bool(npc.get("_is_walking_to_schedule")):
		return false
	if npc.species_id == "wild_trepuh" and not npc.is_washed:
		return false
	return true


# ==============================================================================
# PUBLIC API (Also used by automated verification)
# ==============================================================================

func spawn_picnic_at(pos: Vector2, attract_nearby: bool = true) -> void:
	var clamped := _clamp_world_pos(pos)
	_release_picnic_guests()
	_picnic_heart_boosted.clear()

	if _picnic_node == null or not is_instance_valid(_picnic_node):
		_picnic_node = PicnicBlanketNode.new()
		_picnic_node.setup(self)
		add_child(_picnic_node)

	_picnic_node.global_position = clamped
	if _picnic_node.sprite != null:
		_picnic_node.sprite.scale = Vector2(0.24, 0.24)
		var tw := create_tween()
		tw.tween_property(_picnic_node.sprite, "scale", Vector2(0.85, 0.85), 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if _picnic_node.tea_set_sprite != null:
		_picnic_node.tea_set_sprite.scale = Vector2(0.16, 0.16)
		var tw_tea := create_tween()
		tw_tea.tween_interval(0.06)
		tw_tea.tween_property(_picnic_node.tea_set_sprite, "scale", Vector2(0.75, 0.75), 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	_spawn_sparkle_burst(clamped, 8, false)
	if attract_nearby:
		_attract_picnic_guests(clamped)
	AudioSystem.play_ui_click()


func spawn_yarn_ball_at(pos: Vector2) -> void:
	var clamped := _clamp_world_pos(pos)
	if _yarn_node == null or not is_instance_valid(_yarn_node):
		_yarn_node = YarnBallNode.new()
		_yarn_node.setup()
		add_child(_yarn_node)

	_yarn_node.global_position = clamped
	_yarn_node.z_height = 6.0
	_yarn_node.squash = 0.0

	var dir := Vector2(randf_range(-1.0, 1.0), randf_range(-0.6, 0.8))
	if dir.length_squared() < 0.04:
		dir = Vector2(0.85, 0.35)
	_yarn_vel = dir.normalized() * 85.0
	_yarn_z_vel = 58.0
	_yarn_idle_timer = 0.0
	_yarn_player_cd = 0.30
	_yarn_npc_cd = 0.20
	_yarn_node.sync_visual(_yarn_spin)
	_spawn_sparkle_burst(clamped + Vector2(0.0, -5.0), 5, false)
	AudioSystem.play_boing()


func spawn_bubbles_at(pos: Vector2) -> void:
	var count := randi_range(7, 9)
	for i in range(count):
		var ang := randf_range(0.0, TAU)
		var dist := randf_range(6.0, 22.0)
		var bpos := pos + Vector2(cos(ang) * dist, sin(ang) * dist * 0.6 - randf_range(4.0, 14.0))
		_bubbles.append({
			"pos": bpos,
			"base_x": bpos.x,
			"radius": randf_range(4.2, 7.2),
			"age": 0.0,
			"lifetime": randf_range(7.0, 11.0),
			"rise_speed": randf_range(8.5, 14.5),
			"sway_amp": randf_range(7.0, 16.0),
			"sway_freq": randf_range(1.2, 2.3),
			"phase": randf_range(0.0, TAU),
			"hue_shift": randf_range(0.0, TAU),
		})
	AudioSystem.play_flute_note(880.0, 0.14, 0.08)


func trigger_melody_vfx(pos: Vector2, melody_name: String) -> void:
	if melody_name.is_empty():
		return

	# Bloom 6-8 radiant pixel-art magic blossoms around origin for 22 seconds
	var flower_count := randi_range(6, 8)
	var base_ang := randf_range(0.0, TAU)
	for i in range(flower_count):
		var a := base_ang + (float(i) / float(flower_count)) * TAU + randf_range(-0.14, 0.14)
		var r := randf_range(22.0, 38.0)
		var fpos := _clamp_world_pos(pos + Vector2(cos(a) * r, sin(a) * r * 0.72))
		_append_sparkle_blossom(fpos, 22.0, randf_range(0.74, 0.90), RAINBOW_SPARKLE_COLORS[i % RAINBOW_SPARKLE_COLORS.size()])

	# Expanding golden starlight ripples
	for i in range(3):
		_ripples.append({
			"pos": pos,
			"age": -float(i) * 0.16,
			"lifetime": 1.15,
			"max_r": 42.0 + float(i) * 14.0,
			"color": Color(1.0, 0.90, 0.48, 0.92),
		})

	FluffSystem.change_fluffiness(8)
	_spawn_sparkle_burst(pos + Vector2(0.0, -8.0), 10, true)

	match melody_name:
		"Зов друзей":
			_trigger_friends_call_magic(pos)
		"Танец светлячков":
			_trigger_firefly_dance_magic(pos)
		"Песнь солнца":
			_trigger_sun_song_magic(pos)


func _append_sparkle_blossom(world_pos: Vector2, lifetime_sec: float, blossom_scale: float, glow_col: Color) -> void:
	while _flowers.size() >= 28:
		_flowers.pop_front()
	_flowers.append({
		"pos": world_pos,
		"age": 0.0,
		"lifetime": lifetime_sec,
		"petal_col": glow_col,
		"phase": randf_range(0.0, TAU),
		"scale": blossom_scale,
		"flip_h": randf() < 0.5,
	})


# ==============================================================================
# SIGNAL HANDLERS
# ==============================================================================

func _on_picnic_requested() -> void:
	if not is_visible_in_tree():
		return
	var player := _get_active_player()
	if player == null:
		return
	if _picnic_node != null and is_instance_valid(_picnic_node):
		if player.global_position.distance_to(_picnic_node.global_position) <= PICNIC_PACK_DIST:
			_pack_picnic()
			return
	spawn_picnic_at(player.global_position + Vector2(0.0, 14.0))


func _on_toy_spawn_requested(toy_kind: String) -> void:
	if not is_visible_in_tree():
		return
	var player := _get_active_player()
	if player == null:
		return
	match toy_kind:
		"yarn_ball":
			var facing := 1.0
			var vis: Variant = player.get("visual")
			if vis != null and is_instance_valid(vis):
				var body_spr: Variant = vis.get("_body")
				if body_spr is Sprite2D:
					facing = -1.0 if (body_spr as Sprite2D).flip_h else 1.0
			spawn_yarn_ball_at(player.global_position + Vector2(facing * 18.0, 4.0))
		"bubbles":
			spawn_bubbles_at(player.global_position)


func _on_flute_played(origin: Vector2, note_index: int, _freq: float, melody_name: String) -> void:
	if not is_visible_in_tree():
		return
	var p := _get_active_player()
	var pos := origin
	if pos == Vector2.ZERO and p != null:
		pos = p.global_position

	# Spawn rising pastel musical notes & soft golden ring ripple
	var col := NOTE_PALETTE[posmod(note_index, NOTE_PALETTE.size())]
	var note_count := 2 if melody_name.is_empty() else 4
	for i in range(note_count):
		_notes.append({
			"pos": pos + Vector2(randf_range(-8.0, 8.0), -14.0 - float(i) * 3.0),
			"vel": Vector2(randf_range(-10.0, 10.0), randf_range(-24.0, -16.0)),
			"age": 0.0,
			"lifetime": randf_range(1.15, 1.65),
			"color": col if i == 0 else NOTE_PALETTE[posmod(note_index + i, NOTE_PALETTE.size())],
			"double_note": (i % 2 == 1) or (note_index >= 4),
			"phase": randf_range(0.0, TAU),
		})
	_ripples.append({
		"pos": pos,
		"age": 0.0,
		"lifetime": 0.72,
		"max_r": 26.0,
		"color": Color(1.0, 0.90, 0.56, 0.80),
	})

	if p != null and p is PlayerPopushok:
		var pp := p as PlayerPopushok
		if pp.visual != null and not pp.is_animating_action and not pp.is_in_bed and not pp.is_napping:
			pp.visual.play_action("sing", 0.55)

	# Bloom radiant 16-bit pixel-art magic blossoms gently on the grass around Popushok!
	if melody_name.is_empty():
		var note_blossoms := 1 if (note_index % 2 == 0) else 2
		for bi in range(note_blossoms):
			var ang := randf_range(0.0, TAU)
			var rad := randf_range(16.0, 34.0)
			var bpos := _clamp_world_pos(pos + Vector2(cos(ang) * rad, sin(ang) * rad * 0.70))
			_append_sparkle_blossom(bpos, 14.0, randf_range(0.62, 0.78), col)
		_spawn_sparkle_burst(pos + Vector2(0.0, -10.0), 3, true)
	else:
		trigger_melody_vfx(pos, melody_name)


func _on_tea_party_invite_requested(species_ids: Array) -> void:
	if not is_visible_in_tree():
		return
	var player := _get_active_player()
	if player == null:
		return

	var invited_ids: Array[String] = []
	for raw_id in species_ids:
		var sid := FluffSystem.canonical_villager_id(str(raw_id))
		if sid.is_empty() or invited_ids.has(sid):
			continue
		if sid == "snezhik" and not FluffSystem.is_snezhinka_rescued():
			continue
		if DataRegistry.get_popushok(sid).is_empty():
			continue
		invited_ids.append(sid)
		if invited_ids.size() >= PICNIC_MAX_INVITED_GUESTS:
			break

	if invited_ids.is_empty():
		return

	if _picnic_node == null or not is_instance_valid(_picnic_node):
		spawn_picnic_at(player.global_position + Vector2(0.0, 16.0), false)
	else:
		_release_picnic_guests()

	var blanket_pos := _picnic_node.global_position
	var world_npcs := _collect_world_npcs()
	var used_npcs: Array[NpcPopushok] = []
	var guest_names: Array[String] = []
	var npc_host: Node = get_parent() if get_parent() != null else self

	for idx in range(invited_ids.size()):
		var sid := invited_ids[idx]
		var seat_offset := TEA_GUEST_SEAT_OFFSETS[idx % TEA_GUEST_SEAT_OFFSETS.size()]
		var seat_world := _clamp_world_pos(blanket_pos + seat_offset)
		var pop_def := DataRegistry.get_popushok(sid)
		var gname := DataRegistry.loc(str(pop_def.get("name_key", sid)))
		guest_names.append(gname)

		var existing_npc: NpcPopushok = null
		for candidate in world_npcs:
			if used_npcs.has(candidate) or not is_instance_valid(candidate):
				continue
			if candidate.species_id == "wild_trepuh" and not candidate.is_washed:
				continue
			if FluffSystem.canonical_villager_id(candidate.species_id) == sid:
				existing_npc = candidate
				break

		if existing_npc != null and _is_npc_idle_available(existing_npc):
			used_npcs.append(existing_npc)
			var npc_parent := existing_npc.get_parent() as Node2D
			var seat_local := npc_parent.to_local(seat_world) if npc_parent != null else seat_world
			var orig_home: Vector2 = existing_npc.position
			var hv: Variant = existing_npc.get("_home_pos")
			if hv is Vector2:
				orig_home = hv as Vector2
			for r_idx in range(_returning_npcs.size() - 1, -1, -1):
				var r_entry: Dictionary = _returning_npcs[r_idx]
				if r_entry.get("npc") == existing_npc:
					var saved_h: Variant = r_entry.get("home_pos")
					if saved_h is Vector2:
						orig_home = saved_h as Vector2
					_returning_npcs.remove_at(r_idx)
					break

			var orig_schedule := existing_npc.enable_schedule
			existing_npc.enable_schedule = false

			# If the friend is across the village, arrive near the blanket in a joyful sparkle puff!
			if existing_npc.global_position.distance_to(seat_world) > 170.0:
				var approach_world := _clamp_world_pos(seat_world + seat_offset.normalized() * 18.0)
				var approach_local := npc_parent.to_local(approach_world) if npc_parent != null else approach_world
				existing_npc.position = approach_local
				existing_npc.set("_home_pos", approach_local)

			_spawn_sparkle_burst(existing_npc.global_position + Vector2(0.0, -10.0), 9, true)
			if existing_npc.visual != null:
				existing_npc.visual.set_facing(blanket_pos.x - existing_npc.global_position.x)
				existing_npc.visual.play_action("greet", 0.95)
				existing_npc.visual.show_speech(_get_tea_guest_arrival_chirp(sid), 2.8)

			_picnic_guests.append({
				"npc": existing_npc,
				"orig_home": orig_home,
				"orig_schedule": orig_schedule,
				"seat_pos": seat_local,
				"arrived": false,
				"walk_speed": 48.0,
			})
		elif existing_npc != null and existing_npc.is_following_player:
			used_npcs.append(existing_npc)
			_spawn_sparkle_burst(existing_npc.global_position + Vector2(0.0, -10.0), 9, true)
			if existing_npc.visual != null:
				existing_npc.visual.set_facing(blanket_pos.x - existing_npc.global_position.x)
				existing_npc.visual.play_action("greet", 0.95)
				existing_npc.visual.show_speech(_get_tea_guest_arrival_chirp(sid), 2.8)
		else:
			# Off-map VIP (e.g. Larn, Otsi, Swamp Master, Frost Elder, Marsh Keeper): spawn beside blanket!
			var guest := NpcPopushok.new()
			guest.name = "TeaGuest_%s_%d" % [sid, idx]
			guest.species_id = sid
			guest.dialogue_id = _get_vip_tea_dialogue_id(sid)
			guest.enable_schedule = false
			guest.is_washed = true
			var host_2d := npc_host as Node2D
			var seat_local := host_2d.to_local(seat_world) if host_2d != null else seat_world
			guest.position = seat_local
			npc_host.add_child(guest)
			guest.set("_home_pos", seat_local)
			if guest.visual != null:
				guest.visual.apply_species(sid)
				guest.visual.set_facing(blanket_pos.x - guest.global_position.x)
				guest.visual.play_action("greet", 1.05)
				guest.visual.show_speech(_get_tea_guest_arrival_chirp(sid), 3.0)
			_spawn_sparkle_burst(seat_world + Vector2(0.0, -12.0), 12, true)
			_spawn_heart_burst(seat_world + Vector2(0.0, -18.0), 3)
			_spawned_tea_guests.append(guest)

	AudioSystem.play_celebrate_chord()
	EventBus.toast_message.emit("★ На чаепитие прибыли гости: %s! Подойди к пледу и нажми [E]." % ", ".join(guest_names))


func _get_tea_guest_arrival_chirp(species_id: String) -> String:
	var sid := FluffSystem.canonical_villager_id(species_id)
	return str(TEA_GUEST_ARRIVAL_CHIRPS.get(sid, "Как уютно! Ура, чаепитие!"))


func _get_tea_guest_feast_chirp(species_id: String) -> String:
	var sid := FluffSystem.canonical_villager_id(species_id)
	if TEA_GUEST_FEAST_CHIRPS.has(sid):
		return str(TEA_GUEST_FEAST_CHIRPS[sid])
	return PICNIC_NPC_CHIRPS[randi() % PICNIC_NPC_CHIRPS.size()]


func _get_vip_tea_dialogue_id(species_id: String) -> String:
	match species_id:
		"larn":
			return "larn_greet"
		"otsi":
			return "otsi_greet"
		"swamp_master":
			return "swamp_master_blessed" if FluffSystem.swamp_blessing_done else "swamp_master_greet"
		"gnezdyuh":
			return "gnezdyuh_sandbox_greet"
		"snezhik":
			return "trepuh_clean"
		"strawberry_popuh":
			return "strawberry_greenhouse_greet"
		"royal_popuh":
			return "nest_royal_door"
		"mint_popuh":
			return "mint_school_greet"
		"marsh_popuh":
			return "marsh_keeper_greet"
		"frost_elder":
			return "snow_elder_greet"
		_:
			return "gnezdyuh_sandbox_greet"


func _clear_spawned_tea_guests(with_sparkles: bool) -> void:
	for g in _spawned_tea_guests:
		if g != null and is_instance_valid(g):
			if with_sparkles and g is Node2D and is_inside_tree():
				_spawn_sparkle_burst((g as Node2D).global_position + Vector2(0.0, -10.0), 8, false)
			g.queue_free()
	_spawned_tea_guests.clear()


# ==============================================================================
# PICNIC LOGIC & GUEST ATTRACTION
# ==============================================================================

func _pack_picnic() -> void:
	_release_picnic_guests()
	if _picnic_node != null and is_instance_valid(_picnic_node):
		var old_pos := _picnic_node.global_position
		_spawn_sparkle_burst(old_pos, 6, false)
		_picnic_node.queue_free()
		_picnic_node = null
	_picnic_heart_boosted.clear()
	AudioSystem.play_ui_click()
	EventBus.toast_message.emit("Плед для пикника аккуратно сложен.")


func _attract_picnic_guests(blanket_pos: Vector2) -> void:
	var seat_offsets: Array[Vector2] = [
		Vector2(22.0, 6.0),
		Vector2(-22.0, -4.0),
		Vector2(18.0, -14.0),
	]
	var npcs := _collect_world_npcs()
	var idle_candidates: Array[Dictionary] = []
	for npc in npcs:
		var d := npc.global_position.distance_to(blanket_pos)
		if d <= PICNIC_ATTRACT_RADIUS and _is_npc_idle_available(npc):
			idle_candidates.append({"npc": npc, "dist": d})

	idle_candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["dist"]) < float(b["dist"])
	)

	var max_idle := mini(2, idle_candidates.size())
	for i in range(max_idle):
		var npc: NpcPopushok = idle_candidates[i]["npc"] as NpcPopushok
		if npc == null or not is_instance_valid(npc):
			continue
		var seat_world := _clamp_world_pos(blanket_pos + seat_offsets[i + 1])
		var npc_parent := npc.get_parent() as Node2D
		var seat_local := npc_parent.to_local(seat_world) if npc_parent != null else seat_world
		var orig_home: Vector2 = npc.position
		var hv: Variant = npc.get("_home_pos")
		if hv is Vector2:
			orig_home = hv as Vector2
		# Preserve true original home if NPC was still returning from a previous picnic
		for r_idx in range(_returning_npcs.size() - 1, -1, -1):
			var r_entry: Dictionary = _returning_npcs[r_idx]
			if r_entry.get("npc") == npc:
				var saved_h: Variant = r_entry.get("home_pos")
				if saved_h is Vector2:
					orig_home = saved_h as Vector2
				_returning_npcs.remove_at(r_idx)
				break
		_picnic_guests.append({
			"npc": npc,
			"orig_home": orig_home,
			"seat_pos": seat_local,
			"arrived": false,
		})


func _release_picnic_guests() -> void:
	for entry in _picnic_guests:
		var npc: NpcPopushok = entry.get("npc") as NpcPopushok
		if npc != null and is_instance_valid(npc):
			if entry.has("orig_schedule"):
				npc.enable_schedule = bool(entry["orig_schedule"])
			if _is_npc_idle_available(npc):
				var orig_home: Vector2 = entry.get("orig_home", npc.position) as Vector2
				if npc.position.distance_to(orig_home) > 220.0:
					_spawn_sparkle_burst(npc.global_position + Vector2(0.0, -10.0), 7, false)
					npc.position = orig_home
					npc.set("_home_pos", orig_home)
					if npc.visual != null:
						npc.visual.is_moving = false
				else:
					_returning_npcs.append({
						"npc": npc,
						"home_pos": orig_home,
					})
	_picnic_guests.clear()
	_clear_spawned_tea_guests(true)


func _on_picnic_interacted(player: Node) -> void:
	if _picnic_node == null or not is_instance_valid(_picnic_node) or _picnic_feast_busy:
		return
	var blanket_pos := _picnic_node.global_position
	var seat_spot := blanket_pos + Vector2(-8.0, 2.0)

	if player != null and player.has_method("play_choreographed_spot_action") and not bool(player.get("is_animating_action")):
		_picnic_feast_busy = true
		player.play_choreographed_spot_action(
			seat_spot,
			"drink_tea",
			1.35,
			"greet",
			func() -> void:
				_perform_picnic_feast(player, blanket_pos)
		)
		var unlock_timer := get_tree().create_timer(1.85)
		unlock_timer.timeout.connect(func() -> void:
			_picnic_feast_busy = false
		)
	else:
		if player != null and is_instance_valid(player):
			var vis: Variant = player.get("visual")
			if vis != null and is_instance_valid(vis) and vis.has_method("play_action"):
				vis.play_action("drink_tea", 1.35)
		_perform_picnic_feast(player, blanket_pos)


func _perform_picnic_feast(player: Node, blanket_pos: Vector2) -> void:
	FluffSystem.restore_hunger(14.0)
	FluffSystem.restore_energy(14.0)
	FluffSystem.change_fluffiness(12)
	FluffSystem.record_picnic_hosted()
	AudioSystem.play_celebrate_chord()

	_spawn_heart_burst(blanket_pos + Vector2(0.0, -10.0), 5)
	_spawn_sparkle_burst(blanket_pos + Vector2(0.0, -8.0), 10, true)

	if player != null and is_instance_valid(player):
		var pvis: Variant = player.get("visual")
		if pvis != null and is_instance_valid(pvis) and pvis.has_method("show_speech"):
			pvis.show_speech("Ммм, тёплый чаёк! ♥", 1.8)

	# Boost +1 heart with any nearby friend or invited VIP tea guest (<= 140px) once per picnic
	var boosted_count := 0
	var party_npcs: Array[NpcPopushok] = _collect_world_npcs()
	for sg in _spawned_tea_guests:
		if sg is NpcPopushok and is_instance_valid(sg) and not party_npcs.has(sg):
			party_npcs.append(sg as NpcPopushok)

	for npc in party_npcs:
		var is_spawned_vip := _spawned_tea_guests.has(npc)
		if not is_spawned_vip and npc.global_position.distance_to(blanket_pos) > PICNIC_FRIEND_HEART_RADIUS:
			continue
		if npc.species_id == "wild_trepuh" and not npc.is_washed:
			continue
		var vid := FluffSystem.canonical_villager_id(npc.species_id)
		if npc.visual != null:
			npc.visual.set_facing(blanket_pos.x - npc.global_position.x)
			npc.visual.play_action("drink_tea", 1.30)
			npc.visual.show_speech(_get_tea_guest_feast_chirp(vid), 2.4)
		_spawn_heart_burst(npc.global_position + Vector2(0.0, -16.0), 4)
		_spawn_sparkle_burst(npc.global_position + Vector2(0.0, -12.0), 5, true)
		if not _picnic_heart_boosted.has(vid):
			_picnic_heart_boosted.append(vid)
			FluffSystem.add_villager_hearts(vid, 1)
			boosted_count += 1

	if boosted_count > 0:
		EventBus.toast_message.emit("★ Уютное чаепитие! +14 сытость и энергия, +12 пушёность (+1♥ друзьям)")
	else:
		EventBus.toast_message.emit("★ Уютное чаепитие на пледе! +14 сытость и энергия, +12 пушёность")


# ==============================================================================
# SECRET MELODY MAGIC EFFECTS
# ==============================================================================

func _trigger_friends_call_magic(origin: Vector2) -> void:
	for npc in _collect_world_npcs():
		var dist := npc.global_position.distance_to(origin)
		if dist > 230.0:
			continue
		if npc.species_id == "wild_trepuh" and not npc.is_washed:
			continue
		if npc.visual != null:
			npc.visual.set_facing(origin.x - npc.global_position.x)
			npc.visual.play_action("greet", 1.15)
			npc.visual.show_speech("♪ Зов друзей! ♥", 2.0)
		_spawn_heart_burst(npc.global_position + Vector2(0.0, -14.0), 4)
		_spawn_sparkle_burst(npc.global_position + Vector2(0.0, -10.0), 5, true)

		# Gently draw idle villagers a step closer (~22px) without breaking schedules/dialogue
		if _is_npc_idle_available(npc) and dist > 38.0 and not _dialogue_open and not _ui_modal_open:
			var step_dir := (origin - npc.global_position).normalized()
			var step_vec := step_dir * minf(22.0, dist - 30.0)
			var target_world := _clamp_world_pos(npc.global_position + step_vec)
			var nparent := npc.get_parent() as Node2D
			var target_local := nparent.to_local(target_world) if nparent != null else target_world
			var tw := create_tween()
			tw.tween_method(func(p_val: float) -> void:
				if not is_instance_valid(npc) or not _is_npc_idle_available(npc):
					return
				var hop := -sin(p_val * PI) * 5.0
				var cur := npc.position.lerp(target_local, 0.22)
				npc.position = Vector2(cur.x, cur.y + hop * 0.15)
				npc.set("_home_pos", cur)
			, 0.0, 1.0, 0.45).set_trans(Tween.TRANS_SINE)


func _trigger_firefly_dance_magic(origin: Vector2) -> void:
	for i in range(14):
		var a := (float(i) / 14.0) * TAU
		_fireflies.append({
			"origin": origin,
			"angle": a,
			"radius": randf_range(16.0, 46.0),
			"ang_speed": randf_range(1.1, 2.1) * (1.0 if i % 2 == 0 else -1.0),
			"height": randf_range(4.0, 26.0),
			"age": 0.0,
			"lifetime": 18.0,
			"phase": randf_range(0.0, TAU),
			"is_cyan": (i % 2 == 1),
		})


func _trigger_sun_song_magic(origin: Vector2) -> void:
	_sun_rings.append({
		"pos": origin,
		"age": 0.0,
		"lifetime": 16.0,
		"radius": 34.0,
	})
	for i in range(16):
		var a := (float(i) / 16.0) * TAU + randf_range(-0.2, 0.2)
		var r := randf_range(8.0, 34.0)
		_petals.append({
			"pos": origin + Vector2(cos(a) * r, sin(a) * r * 0.65 - 4.0),
			"vel": Vector2(randf_range(-10.0, 10.0), randf_range(-20.0, -11.0)),
			"age": 0.0,
			"lifetime": randf_range(3.2, 5.4),
			"color": RAINBOW_SPARKLE_COLORS[i % RAINBOW_SPARKLE_COLORS.size()],
			"phase": randf_range(0.0, TAU),
		})


# ==============================================================================
# PARTICLE SPAWNERS
# ==============================================================================

func _spawn_sparkle_burst(world_pos: Vector2, count: int, rainbow: bool) -> void:
	for i in range(count):
		var a := (float(i) / float(maxi(1, count))) * TAU + randf_range(-0.25, 0.25)
		var spd := randf_range(18.0, 44.0)
		var col := RAINBOW_SPARKLE_COLORS[i % RAINBOW_SPARKLE_COLORS.size()] if rainbow else (
			Color(1.0, 0.94, 0.60, 1.0) if i % 2 == 0 else Color(1.0, 1.0, 1.0, 1.0)
		)
		_sparkles.append({
			"pos": world_pos,
			"vel": Vector2(cos(a) * spd, sin(a) * spd - 8.0),
			"age": 0.0,
			"lifetime": randf_range(0.42, 0.72),
			"color": col,
			"size": 2.0 if i % 2 == 0 else 1.5,
		})


func _spawn_heart_burst(world_pos: Vector2, count: int) -> void:
	for i in range(count):
		_hearts.append({
			"pos": world_pos + Vector2(randf_range(-10.0, 10.0), randf_range(-4.0, 4.0)),
			"vel": Vector2(randf_range(-6.0, 6.0), randf_range(-20.0, -13.0)),
			"age": 0.0,
			"lifetime": randf_range(1.0, 1.45),
			"color": Color(1.0, 0.44, 0.64, 1.0) if i % 2 == 0 else Color(1.0, 0.64, 0.78, 1.0),
			"phase": randf_range(0.0, TAU),
		})


# ==============================================================================
# PER-FRAME UPDATE
# ==============================================================================

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_clock += delta

	_tick_picnic_guests(delta)
	_tick_yarn_ball(delta)
	_tick_bubbles(delta)
	_tick_vfx_arrays(delta)

	if _ground_vfx != null:
		_ground_vfx.queue_redraw()
	if _air_vfx != null:
		_air_vfx.queue_redraw()


func _tick_picnic_guests(delta: float) -> void:
	if _dialogue_open or _ui_modal_open:
		return

	# Gently steer attracted idle NPCs to seats around active picnic blanket
	if _picnic_node != null and is_instance_valid(_picnic_node):
		var blanket_pos := _picnic_node.global_position
		for i in range(_picnic_guests.size() - 1, -1, -1):
			var entry: Dictionary = _picnic_guests[i]
			var npc: NpcPopushok = entry.get("npc") as NpcPopushok
			if not _is_npc_idle_available(npc):
				_picnic_guests.remove_at(i)
				continue
			var seat_pos: Vector2 = entry["seat_pos"] as Vector2
			var diff := seat_pos - npc.position
			var dist := diff.length()
			if dist > 2.5:
				var walk_spd := float(entry.get("walk_speed", 28.0))
				var step := minf(dist, walk_spd * delta)
				var next_pos := npc.position + diff.normalized() * step
				npc.position = next_pos
				npc.set("_home_pos", next_pos)
				if npc.visual != null:
					npc.visual.is_moving = true
					npc.visual.set_facing(diff.x)
			else:
				npc.position = seat_pos
				npc.set("_home_pos", seat_pos)
				if npc.visual != null:
					npc.visual.is_moving = false
					npc.visual.set_facing(blanket_pos.x - npc.global_position.x)
				entry["arrived"] = true

		# Gently nudge active companion toward a picnic seat when player is hanging out near the blanket
		var player := _get_active_player()
		if player != null and player.global_position.distance_to(blanket_pos) <= 92.0:
			var cid := FluffSystem.active_companion_id
			if not cid.is_empty():
				for npc in _collect_world_npcs():
					if npc.is_following_player and npc.species_id == cid:
						var seat_w := _clamp_world_pos(blanket_pos + Vector2(20.0, 5.0))
						var d_seat := npc.global_position.distance_to(seat_w)
						if d_seat > 4.0 and npc.global_position.distance_to(player.global_position) <= 44.0:
							npc.global_position = npc.global_position.move_toward(seat_w, 26.0 * delta)
							if npc.visual != null:
								npc.visual.set_facing(blanket_pos.x - npc.global_position.x)
						break

	# Smoothly walk released picnic guests back to their saved original home position
	for i in range(_returning_npcs.size() - 1, -1, -1):
		var r_entry: Dictionary = _returning_npcs[i]
		var npc: NpcPopushok = r_entry.get("npc") as NpcPopushok
		if not _is_npc_idle_available(npc):
			_returning_npcs.remove_at(i)
			continue
		var home_pos: Vector2 = r_entry["home_pos"] as Vector2
		var diff := home_pos - npc.position
		var dist := diff.length()
		if dist <= 2.5:
			npc.position = home_pos
			npc.set("_home_pos", home_pos)
			if npc.visual != null:
				npc.visual.is_moving = false
			_returning_npcs.remove_at(i)
		else:
			var next_pos := npc.position + diff.normalized() * minf(dist, 34.0 * delta)
			npc.position = next_pos
			npc.set("_home_pos", next_pos)
			if npc.visual != null:
				npc.visual.is_moving = true
				npc.visual.set_facing(diff.x)


func _tick_yarn_ball(delta: float) -> void:
	if _yarn_node == null or not is_instance_valid(_yarn_node):
		return
	if _dialogue_open or _ui_modal_open:
		return

	_yarn_player_cd = maxf(0.0, _yarn_player_cd - delta)
	_yarn_npc_cd = maxf(0.0, _yarn_npc_cd - delta)
	_yarn_node.squash = move_toward(_yarn_node.squash, 0.0, delta * 5.0)

	# Vertical hop & bounce physics
	if _yarn_node.z_height > 0.0 or _yarn_z_vel != 0.0:
		_yarn_z_vel -= 240.0 * delta
		_yarn_node.z_height += _yarn_z_vel * delta
		if _yarn_node.z_height <= 0.0:
			_yarn_node.z_height = 0.0
			if absf(_yarn_z_vel) > 18.0:
				_yarn_z_vel = -_yarn_z_vel * 0.52
				_yarn_node.squash = 0.75
			else:
				_yarn_z_vel = 0.0

	# Ground roll, friction, and world boundary bounce
	var next_pos := _yarn_node.global_position + _yarn_vel * delta
	var bounds := _get_world_bounds()
	var min_x := bounds.position.x
	var max_x := bounds.position.x + bounds.size.x
	var min_y := bounds.position.y
	var max_y := bounds.position.y + bounds.size.y
	if next_pos.x < min_x:
		next_pos.x = min_x
		_yarn_vel.x = absf(_yarn_vel.x) * 0.72
	elif next_pos.x > max_x:
		next_pos.x = max_x
		_yarn_vel.x = -absf(_yarn_vel.x) * 0.72
	if next_pos.y < min_y:
		next_pos.y = min_y
		_yarn_vel.y = absf(_yarn_vel.y) * 0.72
	elif next_pos.y > max_y:
		next_pos.y = max_y
		_yarn_vel.y = -absf(_yarn_vel.y) * 0.72
	_yarn_node.global_position = next_pos

	var drag := pow(0.32, delta) if _yarn_node.z_height <= 0.5 else pow(0.76, delta)
	_yarn_vel *= drag
	if _yarn_node.z_height <= 0.5:
		_yarn_vel = _yarn_vel.move_toward(Vector2.ZERO, 34.0 * delta)

	# Spin smoothly proportionally to rolling speed
	var spd := _yarn_vel.length()
	if spd > 1.0:
		var sign_x := 1.0 if _yarn_vel.x >= 0.0 else -1.0
		_yarn_spin += (spd * 0.095 * sign_x) * delta

	var player := _get_active_player()
	if player != null:
		# Soft radius pull-back if rolling too far from player
		var to_player := player.global_position - _yarn_node.global_position
		var dist_p := to_player.length()
		if dist_p > 220.0 and spd > 15.0:
			_yarn_vel += to_player.normalized() * 65.0 * delta

		# Player kicks yarn ball away when walking/flying within 18px
		if dist_p <= YARN_PLAYER_KICK_RADIUS and _yarn_player_cd <= 0.0:
			var kick_dir := (_yarn_node.global_position - player.global_position)
			if player is CharacterBody2D:
				var pvel := (player as CharacterBody2D).velocity
				if pvel.length() > 8.0:
					kick_dir = kick_dir.normalized() * 0.55 + pvel.normalized() * 0.45
			if kick_dir.length_squared() < 0.01:
				kick_dir = Vector2(randf_range(-1.0, 1.0), randf_range(-0.6, 0.6))
			_yarn_vel = kick_dir.normalized() * randf_range(108.0, 128.0)
			_yarn_z_vel = 76.0
			_yarn_node.squash = 0.85
			_yarn_player_cd = 0.28
			_yarn_idle_timer = 0.0
			_spawn_sparkle_burst(_yarn_node.global_position + Vector2(0.0, -5.0), 6, false)
			AudioSystem.play_boing()

	# Nearby NPCs or companion playfully bat/kick the yarn ball back toward player!
	if _yarn_npc_cd <= 0.0:
		for npc in _collect_world_npcs():
			if npc.species_id == "wild_trepuh" and not npc.is_washed:
				continue
			if bool(npc.get("_is_washing_at_bath")):
				continue
			if npc.global_position.distance_to(_yarn_node.global_position) <= YARN_NPC_BAT_RADIUS:
				var bat_dir := Vector2(randf_range(-1.0, 1.0), randf_range(-0.7, 0.7))
				if player != null:
					bat_dir = (player.global_position - _yarn_node.global_position).rotated(randf_range(-0.28, 0.28))
				if bat_dir.length_squared() < 0.01:
					bat_dir = Vector2(1.0, 0.0)
				_yarn_vel = bat_dir.normalized() * 96.0
				_yarn_z_vel = 68.0
				_yarn_node.squash = 0.75
				_yarn_npc_cd = 0.58
				_yarn_idle_timer = 0.0
				if npc.visual != null:
					npc.visual.set_facing(bat_dir.x)
					npc.visual.play_action("play", 0.70)
					npc.visual.show_speech(YARN_NPC_CHIRPS[randi() % YARN_NPC_CHIRPS.size()], 1.4)
				_spawn_sparkle_burst(_yarn_node.global_position + Vector2(0.0, -5.0), 6, true)
				AudioSystem.play_boing()
				break

	_yarn_node.sync_visual(_yarn_spin)

	# Clean despawn after 45s of inactivity
	if _yarn_vel.length() < 5.0 and _yarn_node.z_height <= 0.1:
		_yarn_idle_timer += delta
		if _yarn_idle_timer >= YARN_IDLE_DESPAWN_SEC:
			_spawn_sparkle_burst(_yarn_node.global_position + Vector2(0.0, -4.0), 5, false)
			_yarn_node.queue_free()
			_yarn_node = null
	else:
		_yarn_idle_timer = 0.0


func _tick_bubbles(delta: float) -> void:
	if _bubbles.is_empty():
		return

	# Collect pop-touch positions (active player + active companion)
	var touchers: Array[Vector2] = []
	var player := _get_active_player()
	if player != null:
		touchers.append(player.global_position)
		touchers.append(player.global_position + Vector2(0.0, -10.0))
	for npc in _collect_world_npcs():
		if npc.is_following_player:
			touchers.append(npc.global_position)
			touchers.append(npc.global_position + Vector2(0.0, -10.0))

	for i in range(_bubbles.size() - 1, -1, -1):
		var b: Dictionary = _bubbles[i]
		var age: float = float(b["age"]) + delta
		var life: float = float(b["lifetime"])
		if age >= life:
			_bubbles.remove_at(i)
			continue
		b["age"] = age
		var bpos: Vector2 = b["pos"] as Vector2
		var base_x: float = float(b["base_x"])
		var sway := sin(age * float(b["sway_freq"]) + float(b["phase"])) * float(b["sway_amp"])
		bpos = Vector2(base_x + sway, bpos.y - float(b["rise_speed"]) * delta)
		b["pos"] = bpos

		var popped := false
		if age >= 0.25:
			for tp in touchers:
				if tp.distance_to(bpos) <= BUBBLE_POP_RADIUS:
					popped = true
					break
		if popped:
			_spawn_sparkle_burst(bpos, 5, true)
			_ripples.append({
				"pos": bpos,
				"age": 0.0,
				"lifetime": 0.26,
				"max_r": float(b["radius"]) * 2.2,
				"color": Color(0.84, 0.97, 1.0, 0.85),
			})
			AudioSystem.play_bubble_pop()
			_bubbles.remove_at(i)


func _tick_vfx_arrays(delta: float) -> void:
	for i in range(_sparkles.size() - 1, -1, -1):
		var s: Dictionary = _sparkles[i]
		var age: float = float(s["age"]) + delta
		if age >= float(s["lifetime"]):
			_sparkles.remove_at(i)
			continue
		s["age"] = age
		var vel: Vector2 = s["vel"] as Vector2
		s["pos"] = (s["pos"] as Vector2) + vel * delta
		s["vel"] = vel * pow(0.25, delta)

	for i in range(_notes.size() - 1, -1, -1):
		var n: Dictionary = _notes[i]
		var age: float = float(n["age"]) + delta
		if age >= float(n["lifetime"]):
			_notes.remove_at(i)
			continue
		n["age"] = age
		var vel: Vector2 = n["vel"] as Vector2
		var npos: Vector2 = n["pos"] as Vector2
		npos += vel * delta
		npos.x += sin(age * 4.5 + float(n["phase"])) * 8.0 * delta
		n["pos"] = npos

	for i in range(_ripples.size() - 1, -1, -1):
		var r: Dictionary = _ripples[i]
		var age: float = float(r["age"]) + delta
		if age >= float(r["lifetime"]):
			_ripples.remove_at(i)
			continue
		r["age"] = age

	for i in range(_flowers.size() - 1, -1, -1):
		var f: Dictionary = _flowers[i]
		var age: float = float(f["age"]) + delta
		if age >= float(f["lifetime"]):
			_flowers.remove_at(i)
			continue
		f["age"] = age

	for i in range(_fireflies.size() - 1, -1, -1):
		var ff: Dictionary = _fireflies[i]
		var age: float = float(ff["age"]) + delta
		if age >= float(ff["lifetime"]):
			_fireflies.remove_at(i)
			continue
		ff["age"] = age
		ff["angle"] = float(ff["angle"]) + float(ff["ang_speed"]) * delta

	for i in range(_sun_rings.size() - 1, -1, -1):
		var sr: Dictionary = _sun_rings[i]
		var age: float = float(sr["age"]) + delta
		if age >= float(sr["lifetime"]):
			_sun_rings.remove_at(i)
			continue
		sr["age"] = age

	for i in range(_petals.size() - 1, -1, -1):
		var pt: Dictionary = _petals[i]
		var age: float = float(pt["age"]) + delta
		if age >= float(pt["lifetime"]):
			_petals.remove_at(i)
			continue
		pt["age"] = age
		var ppos: Vector2 = pt["pos"] as Vector2
		var pvel: Vector2 = pt["vel"] as Vector2
		ppos += pvel * delta
		ppos.x += sin(age * 3.0 + float(pt["phase"])) * 14.0 * delta
		pt["pos"] = ppos

	for i in range(_hearts.size() - 1, -1, -1):
		var h: Dictionary = _hearts[i]
		var age: float = float(h["age"]) + delta
		if age >= float(h["lifetime"]):
			_hearts.remove_at(i)
			continue
		h["age"] = age
		var hpos: Vector2 = h["pos"] as Vector2
		var hvel: Vector2 = h["vel"] as Vector2
		hpos += hvel * delta
		hpos.x += sin(age * 5.0 + float(h["phase"])) * 7.0 * delta
		h["pos"] = hpos


# ==============================================================================
# CUSTOM PIXEL-CRISP VFX DRAWING
# ==============================================================================

func _draw_ground_vfx(canvas: Node2D) -> void:
	# 1. Warm sunlit floral halos ("Песнь солнца")
	for sr in _sun_rings:
		var age: float = float(sr["age"])
		var life: float = float(sr["lifetime"])
		var fade := minf(age / 0.6, 1.0) * minf((life - age) / 1.5, 1.0)
		var c := canvas.to_local(sr["pos"] as Vector2)
		var r: float = float(sr["radius"]) + sin(_clock * 2.2) * 2.0
		canvas.draw_circle(c, r, Color(1.0, 0.92, 0.56, 0.14 * fade))
		canvas.draw_arc(c, r, 0.0, TAU, 32, Color(1.0, 0.88, 0.42, 0.52 * fade), 1.4)
		canvas.draw_arc(c, r * 0.65, 0.0, TAU, 24, Color(1.0, 0.96, 0.72, 0.35 * fade), 1.0)

	# 2. Ground expanding golden starlight ripples
	for r_item in _ripples:
		var age: float = float(r_item["age"])
		if age < 0.0:
			continue
		var p := clampf(age / maxf(0.01, float(r_item["lifetime"])), 0.0, 1.0)
		var c := canvas.to_local(r_item["pos"] as Vector2)
		var rad: float = lerpf(4.0, float(r_item["max_r"]), p)
		var col: Color = r_item["color"] as Color
		col.a *= (1.0 - p)
		canvas.draw_arc(c, rad, 0.0, TAU, 24, col, 1.4)

	# 3. Blooming temporary 16-bit pixel-art magic blossoms (SPARKLE_BLOSSOM_TEX)
	for f in _flowers:
		var age: float = float(f["age"])
		var life: float = float(f["lifetime"])
		var bloom := clampf(age / 0.42, 0.0, 1.0)
		var fade := clampf((life - age) / 1.6, 0.0, 1.0)
		var a := bloom * fade
		if a <= 0.02:
			continue
		var c := canvas.to_local(f["pos"] as Vector2)
		var sway := sin(_clock * 2.6 + float(f["phase"])) * 1.2
		var fx := floorf(c.x + sway)
		var fy := floorf(c.y)
		var pcol: Color = f["petal_col"] as Color
		var pulse := 0.78 + 0.22 * sin(_clock * 4.2 + float(f["phase"]))
		# Soft radiant glow halo beneath magic blossom
		canvas.draw_circle(Vector2(fx, fy - 2.0), 7.5 * bloom, Color(pcol.r, pcol.g, pcol.b, 0.16 * a * pulse))
		canvas.draw_circle(Vector2(fx, fy - 2.0), 4.5 * bloom, Color(1.0, 0.96, 0.72, 0.20 * a * pulse))
		# Crisp pixel-art SPARKLE_BLOSSOM_TEX sprite blooming gently on grass
		var pop_scale := 1.0 + sin(bloom * PI) * 0.16 if bloom < 1.0 else 1.0
		var b_scale := float(f.get("scale", 0.76)) * (0.28 + 0.72 * bloom) * pop_scale
		var w := roundf(float(SPARKLE_BLOSSOM_TEX.get_width()) * b_scale)
		var h := roundf(float(SPARKLE_BLOSSOM_TEX.get_height()) * b_scale)
		if w >= 2.0 and h >= 2.0:
			var tint := Color(1.0, 1.0, 1.0, 0.98 * a)
			var flip_x := -1.0 if bool(f.get("flip_h", false)) else 1.0
			canvas.draw_set_transform(Vector2(fx, fy), 0.0, Vector2(flip_x, 1.0))
			canvas.draw_texture_rect(SPARKLE_BLOSSOM_TEX, Rect2(floorf(-w * 0.5), floorf(-h * 0.72), w, h), false, tint)
			canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_air_vfx(canvas: Node2D) -> void:
	# 1. Warm rising porcelain teapot & teacup steam wisps on the picnic blanket
	if _picnic_node != null and is_instance_valid(_picnic_node):
		var spout := canvas.to_local(_picnic_node.global_position + Vector2(-4.0, -10.0))
		for i in range(4):
			var p := fmod(_clock * 0.58 + float(i) * 0.25, 1.0)
			var sx := floorf(spout.x + sin(_clock * 3.4 + float(i) * 2.1) * (1.8 + p * 2.2))
			var sy := floorf(spout.y - p * 15.0)
			var sa := sin(p * PI) * 0.76
			var sz := 2.0 if p < 0.65 else 1.5
			canvas.draw_rect(Rect2(sx, sy, sz, sz), Color(1.0, 0.99, 0.94, sa))
		var cup_spot := canvas.to_local(_picnic_node.global_position + Vector2(-8.0, 2.0))
		for j in range(2):
			var cp := fmod(_clock * 0.48 + float(j) * 0.5 + 0.15, 1.0)
			var cx := floorf(cup_spot.x + sin(_clock * 2.8 + float(j) * 2.4) * 1.4)
			var cy := floorf(cup_spot.y - cp * 9.0)
			canvas.draw_rect(Rect2(cx, cy, 1.5, 1.5), Color(1.0, 0.98, 0.92, sin(cp * PI) * 0.58))

	# 2. Floating iridescent soap bubbles
	for b in _bubbles:
		var age: float = float(b["age"])
		var life: float = float(b["lifetime"])
		var fade := minf(age / 0.25, 1.0) * minf((life - age) / 0.85, 1.0)
		var c := canvas.to_local(b["pos"] as Vector2)
		var r: float = float(b["radius"]) * (0.94 + 0.06 * sin(_clock * 5.0 + float(b["phase"])))
		var hs: float = float(b["hue_shift"]) + _clock * 1.4
		# Pastel translucent fill
		canvas.draw_circle(c, r, Color(0.84, 0.96, 1.0, 0.24 * fade))
		# Iridescent cyan / pink / gold rim segments
		var col_cyan := Color(0.54, 0.96, 1.0, 0.82 * fade)
		var col_pink := Color(1.0, 0.70, 0.90, 0.82 * fade)
		var col_gold := Color(1.0, 0.94, 0.60, 0.78 * fade)
		canvas.draw_arc(c, r, hs, hs + TAU * 0.36, 10, col_cyan, 1.2)
		canvas.draw_arc(c, r, hs + TAU * 0.34, hs + TAU * 0.70, 10, col_pink, 1.2)
		canvas.draw_arc(c, r, hs + TAU * 0.68, hs + TAU * 1.02, 10, col_gold, 1.1)
		# Crisp specular white highlight dot
		canvas.draw_circle(c + Vector2(-r * 0.36, -r * 0.36), maxf(1.1, r * 0.22), Color(1.0, 1.0, 1.0, 0.95 * fade))
		canvas.draw_rect(Rect2(floorf(c.x + r * 0.25), floorf(c.y + r * 0.28), 1.0, 1.0), Color(1.0, 0.98, 0.90, 0.70 * fade))

	# 3. Twinkling golden-cyan spiral fireflies ("Танец светлячков")
	for ff in _fireflies:
		var age: float = float(ff["age"])
		var life: float = float(ff["lifetime"])
		var fade := minf(age / 0.5, 1.0) * minf((life - age) / 1.8, 1.0)
		var ang: float = float(ff["angle"])
		var rad: float = float(ff["radius"]) * (0.78 + 0.22 * sin(age * 1.6 + float(ff["phase"])))
		var lift: float = float(ff["height"]) + sin(age * 2.8 + float(ff["phase"])) * 6.0
		var world_p := (ff["origin"] as Vector2) + Vector2(cos(ang) * rad, sin(ang) * rad * 0.62 - lift)
		var c := canvas.to_local(world_p)
		var twinkle := 0.55 + 0.45 * sin(_clock * 7.5 + float(ff["phase"]))
		var is_cyan: bool = bool(ff["is_cyan"])
		var halo_col := Color(0.50, 0.96, 1.0, 0.32 * fade * twinkle) if is_cyan else Color(1.0, 0.90, 0.42, 0.34 * fade * twinkle)
		var core_col := Color(0.82, 1.0, 1.0, 0.98 * fade * twinkle) if is_cyan else Color(1.0, 0.98, 0.72, 0.98 * fade * twinkle)
		canvas.draw_circle(c, 3.6, halo_col)
		canvas.draw_rect(Rect2(floorf(c.x) - 1.0, floorf(c.y) - 1.0, 2.0, 2.0), core_col)

	# 4. Rainbow floating petals ("Песнь солнца")
	for pt in _petals:
		var age: float = float(pt["age"])
		var life: float = float(pt["lifetime"])
		var fade := minf(age / 0.35, 1.0) * minf((life - age) / 0.9, 1.0)
		var c := canvas.to_local(pt["pos"] as Vector2)
		var col: Color = pt["color"] as Color
		col.a = 0.90 * fade
		var wobble := 2.0 if int(floorf(_clock * 5.0 + float(pt["phase"]))) % 2 == 0 else 1.0
		canvas.draw_rect(Rect2(floorf(c.x), floorf(c.y), 3.0, wobble), col)

	# 5. Pastel floating musical notes (♪, ♫)
	for n in _notes:
		var age: float = float(n["age"])
		var life: float = float(n["lifetime"])
		var fade := minf(age / 0.16, 1.0) * minf((life - age) / 0.45, 1.0)
		var c := canvas.to_local(n["pos"] as Vector2)
		var col: Color = n["color"] as Color
		col.a = 0.96 * fade
		_draw_pixel_note(canvas, c, col, bool(n["double_note"]))

	# 6. Floating cozy pixel hearts
	for h in _hearts:
		var age: float = float(h["age"])
		var life: float = float(h["lifetime"])
		var fade := minf(age / 0.18, 1.0) * minf((life - age) / 0.42, 1.0)
		var c := canvas.to_local(h["pos"] as Vector2)
		var col: Color = h["color"] as Color
		col.a = 0.96 * fade
		_draw_pixel_heart(canvas, c, col)

	# 7. Crisp sparkle crosses (bubble pops, yarn kicks, picnic & melody bursts)
	for s in _sparkles:
		var age: float = float(s["age"])
		var life: float = float(s["lifetime"])
		var fade := 1.0 - clampf(age / maxf(0.01, life), 0.0, 1.0)
		var c := canvas.to_local(s["pos"] as Vector2)
		var col: Color = s["color"] as Color
		col.a = fade
		var r := floorf(float(s["size"]))
		var cx := floorf(c.x)
		var cy := floorf(c.y)
		canvas.draw_rect(Rect2(cx, cy - r, 1.0, r * 2.0 + 1.0), col)
		canvas.draw_rect(Rect2(cx - r, cy, r * 2.0 + 1.0, 1.0), col)


func _draw_pixel_note(canvas: Node2D, center: Vector2, col: Color, is_double: bool) -> void:
	var cx := floorf(center.x)
	var cy := floorf(center.y)
	var outline := Color(0.16, 0.08, 0.04, col.a * 0.65)
	canvas.draw_rect(Rect2(cx - 3.0, cy - 1.0, 4.0, 4.0), outline)
	canvas.draw_rect(Rect2(cx - 2.0, cy, 2.0, 2.0), col)
	canvas.draw_rect(Rect2(cx, cy - 5.0, 1.0, 6.0), col)
	if is_double:
		canvas.draw_rect(Rect2(cx, cy - 6.0, 5.0, 1.0), col)
		canvas.draw_rect(Rect2(cx + 4.0, cy - 5.0, 1.0, 5.0), col)
		canvas.draw_rect(Rect2(cx + 2.0, cy - 1.0, 2.0, 2.0), col)
	else:
		canvas.draw_rect(Rect2(cx + 1.0, cy - 5.0, 2.0, 1.0), col)
		canvas.draw_rect(Rect2(cx + 2.0, cy - 4.0, 1.0, 1.0), col)


func _draw_pixel_heart(canvas: Node2D, center: Vector2, col: Color) -> void:
	var cx := floorf(center.x)
	var cy := floorf(center.y)
	canvas.draw_rect(Rect2(cx - 2.0, cy - 2.0, 2.0, 2.0), col)
	canvas.draw_rect(Rect2(cx + 1.0, cy - 2.0, 2.0, 2.0), col)
	canvas.draw_rect(Rect2(cx - 3.0, cy - 1.0, 7.0, 2.0), col)
	canvas.draw_rect(Rect2(cx - 2.0, cy + 1.0, 5.0, 1.0), col)
	canvas.draw_rect(Rect2(cx - 1.0, cy + 2.0, 3.0, 1.0), col)
	canvas.draw_rect(Rect2(cx, cy + 3.0, 1.0, 1.0), col)
