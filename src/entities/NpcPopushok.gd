class_name NpcPopushok
extends StaticBody2D

## Villager or Wild Trepuh NPC with data-driven palette, puff-back response, and washing support.

@export var species_id: String = "snezhik"
@export var dialogue_id: String = "snezhik_greet"
@export var enable_schedule: bool = false

const SEASONAL_AMBIENT_LINES: Dictionary = {
	"spring": [
		"Весенние лепестки так мягко кружатся над деревней, пиии!",
		"Утренняя роса пахнет свежей мятой и цветами, мух-мух!",
		"Лепестки вишни щекочут ушки — настоящая весна в Попухово!",
		"От весенней росы шёрстка становится особенно пушистой, пиии!",
	],
	"summer": [
		"Летнее солнышко сделало ягодки особенно сладкими, пиии!",
		"Тёплый летний ветерок так приятно пушит шёрстку, мух-мух!",
		"Спелые ягоды на каждом кустике — вот оно, наше лето!",
		"Солнечные зайчики пляшут прямо на тропинках, мух-мух!",
	],
	"autumn": [
		"Кленовые листья шуршат под лапками — самое время для какао!",
		"Золотая осень пахнет корицей и тёплым какао, пиии!",
		"После прогулки по шуршащим листьям так уютно выпить какао, мух-мух!",
		"Осенний листопад укрыл полянку золотым пледом, пиии!",
	],
	"winter": [
		"Пушистые снежинки сверкают прямо как наш мех, пиии!",
		"Морозный воздух такой свежий — держим лапки в тепле, мух-мух!",
		"Снежинки мягко садятся на носик — зимняя сказка, мух-мух!",
		"Уютный морозец! Самое время для тёплого шарфика и чая, пиии!",
	],
}

const CORONATION_CHATTER_LINES: Array[String] = [
	"Какая сияющая золотая корона у нашего Королевского Попушка, пиии!",
	"Слышали? Двое маленьких пушистиков теперь сладко дремлют прямо в волосах Оци, мух-мух!",
	"Настоящий король Попухово! Золотая корона тебе так к лицу, пиии!",
	"Ш-ш-ш, говорят, те два малыша устроили уютное гнёздышко прямо в пышных волосах Оци!",
	"Вся деревня любуется золотой короной — поздравляем, мух-мух!",
	"Оци теперь ходит тихо-тихо, чтобы не разбудить двух крошек в своих волосах, хи-хи!",
]

const PLAYER_BIRTHDAY_CHIRPS: Array[String] = [
	"С Днём Рождения, наш Королевский пушистик!! ★",
	"Загляни к столику с тортом на площади!",
	"Пусть твой пух сегодня сияет ярче всех — с Днём Рождения!! ✦",
	"Все друзья на площади ждут тебя у именинного тортика, пиии!",
]

const HEALER_SHY_BIRTHDAY_CHIRPS: Array[String] = [
	"Тсс... только не устраивайте шумный хор, я стесняюсь...",
	"Убегу-ка я тихонько со своего дня рождения... ну, разве что кусочек пломбира!",
	"Ох, прошу, без громких фанфар... мне и тихого поздравления хватит...",
]

const VILLAGER_BIRTHDAY_CHIRPS: Array[String] = [
	"Ура, сегодня мой день рождения! Обожаю сюрпризы!",
	"Пи-пи-пи, сегодня мой праздник — как приятно получать поздравления! ★",
	"Интересно, какой подарочек с бантиком ждёт меня сегодня?",
]

const PASSING_GREETING_PAIRS: Array[Dictionary] = [
	{"a": "Привет, пушистик, пиии!", "b": "И тебе доброго дня, мух-мух!"},
	{"a": "Как твой пух сегодня?", "b": "Мягкий, как облачко, пиии!"},
	{"a": "Удачной прогулки, сосед!", "b": "Спасибо, мух-мух! Заглядывай на чай!"},
	{"a": "Пиии! Какой славный денёк!", "b": "И не говори, лапки сами прыгают!"},
	{"a": "Не забыл про ягодки, мух-мух?", "b": "Уже припас горсточку, пиии!"},
]

const VN_AMBIENT_LINES_BY_SPECIES: Dictionary = {
	"gnezdyuh": [
		{"flag": "vn_vow_care", "line": "Помню твоё первое обещание, Уголёк — у тёплого крыла всегда тихо и уютно."},
		{"flag": "vn_vow_mischief", "line": "С твоим обещанием весёлого Пухстеваля малыши в садике только и ждут новых игр!"},
		{"flag": "vn_vow_wisdom", "line": "Любознательный мой Уголёк! Всё разгадываешь тайны Барьера и старой летописи?"},
	],
	"snezhik": [
		{"flag": "vn_snezhik_promise_hug", "line": "После твоего тёплого объятия моя снежинка совсем не боится растаять, пиии!"},
		{"flag": "vn_snezhik_promise_tease", "line": "Эй, чёрненький, устроим ещё раз гонки со снежными искрами, хи-хи!"},
		{"flag": "vn_snezhik_promise_star", "line": "Я так горжусь, что мой шестилучевой узор попал в твою летопись, пиии!"},
	],
	"strawberry_popuh": [
		{"flag": "vn_berry_reconcile_tea", "line": "Теперь перед каждой примеркой в Салоне «Пухмух» пьём клубнично-черничный чай!"},
		{"flag": "vn_berry_reconcile_fashion", "line": "Представляешь, принт черничной лапки стал главным хитом журнала «Гламух»!"},
		{"flag": "vn_berry_reconcile_chronicle", "line": "Как здорово ты раскусил историю с крошечной лапкой — у тебя глаз алмаз!"},
	],
	"blueberry_popuh": [
		{"flag": "vn_berry_reconcile_tea", "line": "Ах, какое мудрое примирение за ягодным чаем — муза вернулась ко мне с новой силой!"},
		{"flag": "vn_berry_reconcile_fashion", "line": "Кто бы подумал, что моя случайная лапка станет писком моды в Салоне, мух-мух!"},
		{"flag": "vn_berry_reconcile_chronicle", "line": "Благодарю за честное расследование у Салона — малыш-непоседа и я в полном восторге!"},
	],
	"healer_popuh": [
		{"flag": "vn_bramble_mercy", "line": "В нашу мятную баньку у мостика дикие трепухи теперь заглядывают сами, без страха!"},
		{"flag": "vn_bramble_contest", "line": "После твоего конкурса колючих причёсок у меня в очереди за гребешками пол-чащи!"},
		{"flag": "vn_bramble_investigate", "line": "Твоя карта чистых троп спасла не один пушистый хвостик от смолистых колючек."},
	],
	"healer_trepuh": [
		{"flag": "vn_bramble_mercy", "line": "В мятную баньку у мостика трепухи теперь заглядывают сами — хм, мудро придумано!"},
		{"flag": "vn_bramble_contest", "line": "Даже самые колючие озорники до сих пор смеются с твоего конкурса причёсок!"},
		{"flag": "vn_bramble_investigate", "line": "Твоя карта обходных троп в чаще здорово бережёт шёрстку малышей."},
	],
	"lingon_popuh": [
		{"flag": "vn_bramble_mercy", "line": "Тёплая мятная банька у мостика усмирила даже самых колючих озорников!"},
		{"flag": "vn_bramble_contest", "line": "Ха-ха, конкурс смешных колючих причёсок в чаще до сих пор все вспоминают!"},
		{"flag": "vn_bramble_investigate", "line": "По твоей карте безопасных троп собирать бруснику в чаще — одно удовольствие!"},
	],
	"agent_puhpuher": [
		{"flag": "vn_puhpix_verdict_kind", "line": "Обычай «Ночного кусочка» в Пекарне закрыл дело о пироге изящнее любого замка."},
		{"flag": "vn_puhpix_verdict_prank", "line": "Феноменальная премьера по нашему делу! Мне даже подали крепкий кофе в антракте."},
		{"flag": "vn_puhpix_verdict_archive", "line": "Золотая картотека «Пух-Пикса» сияет образцовым порядком благодаря вашему вердикту."},
	],
	"veseluh": [
		{"flag": "vn_puhpix_verdict_kind", "line": "Добрый обычай «Ночного кусочка» растрогал всю Театральную, пиии!"},
		{"flag": "vn_puhpix_verdict_prank", "line": "Аншлаг на комедии «Тайна двух пуговок»! Давай сочиним продолжение, ха-ха!"},
		{"flag": "vn_puhpix_verdict_archive", "line": "Заглядывал в ваш золотой архив «Пух-Пикса» — столько сюжетов для новых пьес!"},
	],
	"vnimun": [
		{"flag": "vn_puhpix_verdict_kind", "line": "Твой добрый вердикт о «Ночном кусочке» согрел всех застенчивых пушистиков."},
		{"flag": "vn_puhpix_verdict_prank", "line": "Комедия по делу о полночном пироге вышла и смешной, и удивительно доброй."},
		{"flag": "vn_puhpix_verdict_archive", "line": "Честный архив «Пух-Пикса» бережёт порядок лучше любых громких слов."},
	],
}

const PASSING_GREET_DIST := 72.0
const PASSING_GREET_GLOBAL_LOCK_MSEC := 9000
const NpcEmoteBubbleScript := preload("res://src/entities/NpcEmoteBubble.gd")

static var _global_greet_cooldown_until_msec: int = 0

var visual: PopushokVisual
var _emote_bubble: NpcEmoteBubbleScript
var is_washed: bool = false
var is_following_player: bool = false
var _home_pos: Vector2
var _initial_home_pos: Vector2
var _col_shape: CollisionShape2D
var _interact_area: Area2D
var _wander_clock: float = 0.0
var _shy_whispered: bool = false
var _follow_chirp_timer: float = 4.5
var _follow_flying: bool = false
var _is_washing_at_bath: bool = false
var _schedule_phase: String = ""
var _schedule_target: Vector2 = Vector2.ZERO
var _ambient_timer: float = 0.0
var _vn_ambient_idx: int = 0
var _greet_banter_cd: float = 0.0
var _complimented_outfit_key: String = ""
var _schedule_initialized: bool = false
var _has_schedule_target: bool = false
var _is_walking_to_schedule: bool = false
var _last_schedule_hour: float = -1.0
var _dialogue_open: bool = false
var _ui_modal_open: bool = false
var _social_active: bool = false
var _social_target: Vector2 = Vector2.ZERO
var _social_partner_id: String = ""
var _social_activity: String = ""
var _social_arrived: bool = false
var _follow_breadcrumbs: Array[Vector2] = []
var _ground_probe_shape: CircleShape2D


func _ready() -> void:
	_home_pos = position
	_initial_home_pos = position
	_ambient_timer = randf_range(6.0, 18.0)
	_greet_banter_cd = randf_range(8.0, 18.0)
	collision_layer = 1
	collision_mask = 0

	_ground_probe_shape = CircleShape2D.new()
	_ground_probe_shape.radius = 6.5

	_col_shape = CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 5.5
	_col_shape.shape = shape
	_col_shape.position = Vector2(0, -2)
	add_child(_col_shape)

	visual = PopushokVisual.new()
	visual.species_id = species_id
	add_child(visual)

	_emote_bubble = NpcEmoteBubbleScript.new()
	_emote_bubble.z_index = 28
	add_child(_emote_bubble)

	_interact_area = Area2D.new()
	_interact_area.collision_layer = 4
	_interact_area.collision_mask = 0
	var acol := CollisionShape2D.new()
	var ashape := CircleShape2D.new()
	ashape.radius = 12.0
	acol.shape = ashape
	_interact_area.add_child(acol)
	add_child(_interact_area)

	EventBus.popushok_puffed.connect(_on_world_puff)
	EventBus.trepuh_washed.connect(_on_trepuh_washed)
	EventBus.side_quest_changed.connect(_sync_quest_visual)
	EventBus.time_updated.connect(_on_time_updated)
	EventBus.game_loaded.connect(_on_game_loaded)
	EventBus.dialogue_requested.connect(_on_dialogue_requested)
	EventBus.dialogue_closed.connect(_on_dialogue_closed)
	EventBus.ui_modal_changed.connect(_on_ui_modal_changed)
	EventBus.flute_played.connect(_on_flute_played)
	EventBus.season_changed.connect(_on_season_changed)
	EventBus.coronation_state_changed.connect(_on_coronation_state_changed)
	EventBus.day_changed.connect(_on_calendar_day_changed)
	EventBus.calendar_event_changed.connect(_on_calendar_event_changed)
	EventBus.festival_changed.connect(_on_festival_changed)
	EventBus.birthday_celebrated.connect(_on_birthday_celebrated)
	EventBus.vn_choice_made.connect(_on_vn_choice_made)
	_sync_quest_visual("", 0)
	_sync_birthday_crown()
	call_deferred("_sync_schedule_initial")


func _exit_tree() -> void:
	if EventBus.popushok_puffed.is_connected(_on_world_puff):
		EventBus.popushok_puffed.disconnect(_on_world_puff)
	if EventBus.trepuh_washed.is_connected(_on_trepuh_washed):
		EventBus.trepuh_washed.disconnect(_on_trepuh_washed)
	if EventBus.side_quest_changed.is_connected(_sync_quest_visual):
		EventBus.side_quest_changed.disconnect(_sync_quest_visual)
	if EventBus.time_updated.is_connected(_on_time_updated):
		EventBus.time_updated.disconnect(_on_time_updated)
	if EventBus.game_loaded.is_connected(_on_game_loaded):
		EventBus.game_loaded.disconnect(_on_game_loaded)
	if EventBus.dialogue_requested.is_connected(_on_dialogue_requested):
		EventBus.dialogue_requested.disconnect(_on_dialogue_requested)
	if EventBus.dialogue_closed.is_connected(_on_dialogue_closed):
		EventBus.dialogue_closed.disconnect(_on_dialogue_closed)
	if EventBus.ui_modal_changed.is_connected(_on_ui_modal_changed):
		EventBus.ui_modal_changed.disconnect(_on_ui_modal_changed)
	if EventBus.flute_played.is_connected(_on_flute_played):
		EventBus.flute_played.disconnect(_on_flute_played)
	if EventBus.season_changed.is_connected(_on_season_changed):
		EventBus.season_changed.disconnect(_on_season_changed)
	if EventBus.coronation_state_changed.is_connected(_on_coronation_state_changed):
		EventBus.coronation_state_changed.disconnect(_on_coronation_state_changed)
	if EventBus.day_changed.is_connected(_on_calendar_day_changed):
		EventBus.day_changed.disconnect(_on_calendar_day_changed)
	if EventBus.calendar_event_changed.is_connected(_on_calendar_event_changed):
		EventBus.calendar_event_changed.disconnect(_on_calendar_event_changed)
	if EventBus.festival_changed.is_connected(_on_festival_changed):
		EventBus.festival_changed.disconnect(_on_festival_changed)
	if EventBus.birthday_celebrated.is_connected(_on_birthday_celebrated):
		EventBus.birthday_celebrated.disconnect(_on_birthday_celebrated)
	if EventBus.vn_choice_made.is_connected(_on_vn_choice_made):
		EventBus.vn_choice_made.disconnect(_on_vn_choice_made)


func _get_visible_player() -> PlayerPopushok:
	for p in get_tree().get_nodes_in_group("player"):
		if p != null and p is PlayerPopushok and (p as Node2D).is_visible_in_tree():
			return p as PlayerPopushok
	return get_tree().get_first_node_in_group("player") as PlayerPopushok


func _on_flute_played(origin: Vector2, _note_idx: int, _freq: float, melody_name: String) -> void:
	if not is_visible_in_tree() or _is_washing_at_bath:
		return
	var dist := global_position.distance_to(origin)
	if dist > 200.0:
		return
	if visual != null:
		visual.set_facing(origin.x - global_position.x)
		if not melody_name.is_empty():
			visual.play_action("sing", 2.0, origin.x - global_position.x)
			visual.show_speech("♪ Ла-ла-ла! ♪", 2.2)
			show_emote("music", 2.4)
		elif dist <= 130.0:
			visual.play_action("greet", 0.75, origin.x - global_position.x)
			show_emote("music", 1.9)


func show_emote(emote_id: String, duration: float = 2.6) -> void:
	if _emote_bubble == null or not visible or not is_visible_in_tree():
		return
	if _is_washing_at_bath or _is_dialogue_or_modal_open():
		return
	_emote_bubble.show_emote(emote_id, duration)
	_update_emote_bubble(0.0)


func is_social_available() -> bool:
	if not visible or not is_visible_in_tree():
		return false
	if is_following_player or _is_washing_at_bath:
		return false
	if species_id == "wild_trepuh" and not is_washed:
		return false
	if _is_dialogue_or_modal_open():
		return false
	return true


func set_social_rendezvous(pos: Vector2, partner_id: String, activity: String) -> void:
	if is_following_player or _is_washing_at_bath or not visible:
		return
	if species_id == "wild_trepuh" and not is_washed:
		return
	var same_goal: bool = _social_active and _social_activity == activity and _social_target.distance_to(pos) <= 2.0
	_social_active = true
	_social_target = pos
	_social_partner_id = partner_id
	_social_activity = activity
	_is_walking_to_schedule = false
	if same_goal:
		return
	var p_node := get_tree().get_first_node_in_group("player") as Node2D
	var far_from_player: bool = (
		p_node == null
		or (global_position.distance_to(p_node.global_position) > 250.0 and pos.distance_to(p_node.global_position) > 220.0)
	)
	if position.distance_to(pos) <= 3.0 or (far_from_player and position.distance_to(pos) > 160.0):
		position = pos
		_home_pos = pos
		_social_arrived = true
		if visual != null:
			visual.is_moving = false
	else:
		_social_arrived = false


func clear_social_rendezvous() -> void:
	if not _social_active:
		return
	_social_active = false
	_social_partner_id = ""
	_social_activity = ""
	_social_arrived = false
	if enable_schedule and _can_follow_schedule():
		_apply_schedule_phase(TimeSystem.get_phase(), false)


func is_at_social_rendezvous() -> bool:
	return _social_active and _social_arrived


func get_social_activity() -> String:
	return _social_activity if _social_active else ""


func _update_emote_bubble(delta: float) -> void:
	if _emote_bubble == null:
		return
	if _is_washing_at_bath or _is_dialogue_or_modal_open() or not visible:
		if _emote_bubble.is_emote_active():
			_emote_bubble.hide_emote()
		return
	var anchor_y: float = -26.0
	var sb_ref: Node = null
	if visual != null:
		var vis_scale_y: float = absf(visual.scale.y)
		var body_y: float = -19.0 if visual.is_flying else (-11.0 if visual.is_sleeping else visual._body_y_off)
		var clearance: float = 15.0
		if not visual.is_sleeping:
			if visual._custom_body_tex != null:
				clearance = maxf(15.0, float(visual._custom_body_tex.get_height()) * 0.5 + 3.0)
			elif visual._base_tex != null:
				clearance = maxf(15.0, float(visual._base_tex.get_height()) * 0.5 + 3.0)
		if visual.show_birthday_crown:
			clearance += 10.0
		anchor_y = (body_y - clearance) * vis_scale_y
		sb_ref = visual._speech_bubble
	_emote_bubble.update_bubble(delta, Vector2(0.0, anchor_y), scale, sb_ref)


func _process(delta: float) -> void:
	_update_emote_bubble(delta)
	if _is_washing_at_bath:
		if _social_active:
			_social_active = false
		return
	if _col_shape != null and _col_shape.disabled != is_following_player:
		_col_shape.disabled = is_following_player
	if is_following_player:
		if _social_active:
			_social_active = false
		if not is_in_group("companions"):
			add_to_group("companions")
	elif is_in_group("companions"):
		remove_from_group("companions")

	if is_following_player:
		var follow_target := _get_visible_player()
		if follow_target != null:
			var can_fly: bool = (is_washed or is_following_player) and species_id != "wild_trepuh"
			var want_fly: bool = can_fly and follow_target.is_flying
			if not can_fly:
				_follow_flying = false
				if visual != null:
					visual.set_flying(false)
				z_index = 0
			elif want_fly != _follow_flying:
				_follow_flying = want_fly
				if visual != null:
					visual.set_flying(want_fly)
				z_index = 6 if want_fly else 0
			var diff: Vector2 = follow_target.global_position - global_position
			var dist: float = diff.length()
			if not _follow_flying and not follow_target.is_flying:
				if (_follow_breadcrumbs.is_empty() or _follow_breadcrumbs[_follow_breadcrumbs.size() - 1].distance_to(follow_target.global_position) >= 14.0) and _is_ground_pos_clear(follow_target.global_position):
					_follow_breadcrumbs.append(follow_target.global_position)
					if _follow_breadcrumbs.size() > 48:
						_follow_breadcrumbs.pop_front()
			if dist > 260.0:
				if _follow_flying:
					position = follow_target.position + Vector2(-22.0, 4.0)
				else:
					global_position = _find_nearest_clear_spot(follow_target.global_position, Vector2(-22.0, 4.0))
					_follow_breadcrumbs.clear()
				if visual != null:
					visual.trigger_puff("")
				return
			var min_gap := 24.0 if can_fly else 22.0
			if dist > min_gap:
				var spd := clampf(dist * 2.6, 68.0, 148.0) if can_fly else clampf(dist * 2.2, 58.0, 118.0)
				if _follow_flying:
					position += diff.normalized() * spd * delta
					if visual != null:
						visual.is_moving = true
						visual.set_facing(diff.x)
				else:
					var steer_target: Vector2 = follow_target.global_position
					if _has_clear_ground_line(global_position, follow_target.global_position):
						_follow_breadcrumbs.clear()
					else:
						while not _follow_breadcrumbs.is_empty() and global_position.distance_to(_follow_breadcrumbs[0]) <= 14.0:
							_follow_breadcrumbs.pop_front()
						if not _follow_breadcrumbs.is_empty():
							steer_target = _follow_breadcrumbs[0]
					var old_pos := global_position
					var next_pos := _step_ground_avoiding_obstacles(steer_target, spd * delta)
					global_position = next_pos
					var moved := next_pos - old_pos
					if visual != null:
						if moved.length_squared() > 0.01:
							visual.is_moving = true
							visual.set_facing(moved.x if absf(moved.x) > 0.05 else diff.x)
						else:
							visual.is_moving = false
							visual.set_facing(diff.x)
			else:
				if not _follow_flying and _has_clear_ground_line(global_position, follow_target.global_position):
					_follow_breadcrumbs.clear()
				if visual != null:
					visual.is_moving = false
			if not follow_target.dialogue_open:
				_follow_chirp_timer -= delta
				if _follow_chirp_timer <= 0.0:
					if not is_washed and species_id == "wild_trepuh":
						_follow_chirp_timer = 7.0
						if visual != null:
							visual.show_speech(DataRegistry.loc("CHIRP_TREPUH_RUN_FAST" if dist > 46.0 else "CHIRP_TREPUH_RUN_CLOSE"), 2.2)
					else:
						_follow_chirp_timer = 9.0
						if visual != null:
							visual.show_speech(DataRegistry.loc("CHIRP_FOLLOW_FAST" if dist > 56.0 else "CHIRP_FOLLOW_CLOSE"), 1.8)
		return

	if _social_active:
		if not visible or (species_id == "wild_trepuh" and not is_washed):
			_social_active = false
		else:
			if not _social_arrived:
				var p_soc := get_tree().get_first_node_in_group("player") as Node2D
				var p_very_close: bool = p_soc != null and global_position.distance_to(p_soc.global_position) < 34.0
				if _is_dialogue_or_modal_open() or p_very_close:
					if visual != null:
						visual.is_moving = false
						if p_very_close:
							visual.set_facing(p_soc.global_position.x - global_position.x)
					return
				var diff_soc: Vector2 = _social_target - position
				var dist_soc: float = diff_soc.length()
				if dist_soc <= 2.5:
					position = _social_target
					_home_pos = _social_target
					_social_arrived = true
					if visual != null:
						visual.is_moving = false
				else:
					var step_soc: float = minf(dist_soc, 42.0 * delta)
					position += diff_soc.normalized() * step_soc
					if visual != null:
						visual.is_moving = true
						visual.set_facing(diff_soc.x)
				return
			# Arrived at social rendezvous: gentle breathing drift, let VillageSocialDirector run pair vignettes
			_wander_clock += delta
			position.x = _home_pos.x + sin(_wander_clock * 0.7 + _home_pos.x * 0.1) * 0.6
			return

	if _can_follow_schedule():
		_tick_passing_greeting_banter(delta)
		_tick_ambient_chatter(delta)
		if _is_walking_to_schedule and _has_schedule_target:
			var p_walk := get_tree().get_first_node_in_group("player") as Node2D
			var player_close := p_walk != null and global_position.distance_to(p_walk.global_position) < 48.0
			if _is_dialogue_or_modal_open() or player_close:
				if visual != null:
					visual.is_moving = false
					if player_close:
						visual.set_facing(p_walk.global_position.x - global_position.x)
				return
			var diff_wp := _schedule_target - position
			var dist_wp := diff_wp.length()
			if dist_wp <= 2.5:
				position = _schedule_target
				_home_pos = _schedule_target
				_is_walking_to_schedule = false
				if visual != null:
					visual.is_moving = false
			else:
				var step := minf(dist_wp, 36.0 * delta)
				position += diff_wp.normalized() * step
				if visual != null:
					visual.is_moving = true
					visual.set_facing(diff_wp.x)
			return
	elif _can_festive_guest_chatter() or _can_vn_reactive_chatter():
		_tick_ambient_chatter(delta)

	# Gentle tiny idle sway / occasional step around home spot
	_wander_clock += delta
	var drift := sin(_wander_clock * 0.7 + _home_pos.x * 0.1) * 1.5
	position.x = _home_pos.x + drift
	if species_id == "wild_trepuh" and not is_washed and not _shy_whispered:
		var p_node := get_tree().get_first_node_in_group("player") as Node2D
		if p_node != null and global_position.distance_to(p_node.global_position) <= 78.0:
			_shy_whispered = true
			if visual != null:
				visual.play_action("peek", 0.9, -(p_node.global_position.x - global_position.x))
				visual.show_speech(DataRegistry.loc("CHIRP_SHY_SNEZHINKA"), 2.4)


func _can_follow_schedule() -> bool:
	if not enable_schedule:
		return false
	if is_following_player or _is_washing_at_bath:
		return false
	if species_id == "wild_trepuh" and not is_washed:
		return false
	return true


func _can_festive_guest_chatter() -> bool:
	if is_following_player or _is_washing_at_bath:
		return false
	if species_id == "wild_trepuh" and not is_washed:
		return false
	return FluffSystem.is_any_festival_active() or FluffSystem.is_player_birthday_today() or FluffSystem.is_villager_birthday_today(species_id)


func _can_vn_reactive_chatter() -> bool:
	if is_following_player or _is_washing_at_bath:
		return false
	if species_id == "wild_trepuh" and not is_washed:
		return false
	return not get_vn_ambient_lines().is_empty()


func get_vn_ambient_lines() -> Array[String]:
	var out: Array[String] = []
	var entries_raw: Variant = VN_AMBIENT_LINES_BY_SPECIES.get(species_id, [])
	if typeof(entries_raw) != TYPE_ARRAY:
		return out
	for entry_v in (entries_raw as Array):
		if typeof(entry_v) != TYPE_DICTIONARY:
			continue
		var entry: Dictionary = entry_v as Dictionary
		var flag_id: String = str(entry.get("flag", ""))
		if FluffSystem.has_vn_flag(flag_id):
			var line_txt: String = str(entry.get("line", ""))
			if not line_txt.is_empty():
				out.append(line_txt)
	return out


func _pick_vn_ambient_line() -> String:
	var vn_lines: Array[String] = get_vn_ambient_lines()
	if vn_lines.is_empty():
		return ""
	var line_txt: String = vn_lines[_vn_ambient_idx % vn_lines.size()]
	_vn_ambient_idx += 1
	return line_txt


func _on_vn_choice_made(_episode_id: String, _choice_id: String, _trait_id: String) -> void:
	if not get_vn_ambient_lines().is_empty():
		_ambient_timer = minf(_ambient_timer, randf_range(2.5, 6.0))


func _is_dialogue_or_modal_open() -> bool:
	if _dialogue_open or _ui_modal_open:
		return true
	var p_node := get_tree().get_first_node_in_group("player")
	if p_node is PlayerPopushok:
		var pp := p_node as PlayerPopushok
		if pp.dialogue_open or pp.ui_locked:
			return true
	var dlg := get_tree().root.get_node_or_null("Main/UILayer/DialogueBox") as Control
	if dlg != null and dlg.visible:
		return true
	return false


func _sync_schedule_initial() -> void:
	if not is_inside_tree() or not _can_follow_schedule():
		return
	_last_schedule_hour = TimeSystem.hour_48
	_apply_schedule_phase(TimeSystem.get_phase(), true)


func _on_time_updated(hour_48: float, phase: String, _is_night: bool) -> void:
	if not enable_schedule:
		return
	if phase == _schedule_phase:
		_last_schedule_hour = hour_48
		return
	var hour_diff := absf(hour_48 - _last_schedule_hour)
	var abs_hour_jump := _last_schedule_hour >= 0.0 and minf(hour_diff, 48.0 - hour_diff) > 1.5
	_last_schedule_hour = hour_48
	_apply_schedule_phase(phase, abs_hour_jump)


func _apply_schedule_phase(phase: String, allow_instant_snap: bool) -> void:
	if not _can_follow_schedule():
		return
	if _social_active:
		_schedule_phase = phase
		_schedule_initialized = true
		return
	var sched := DataRegistry.get_villager_schedule(species_id)
	var wp_raw: Variant = sched.get(phase, {})
	if typeof(wp_raw) != TYPE_DICTIONARY or (wp_raw as Dictionary).is_empty():
		_schedule_phase = phase
		_schedule_initialized = true
		return
	var wp := wp_raw as Dictionary
	if not wp.has("x") or not wp.has("y"):
		_schedule_phase = phase
		_schedule_initialized = true
		return
	var target := Vector2(float(wp["x"]), float(wp["y"]))
	_schedule_phase = phase
	_schedule_target = target
	_has_schedule_target = true

	var p_node := get_tree().get_first_node_in_group("player") as Node2D
	var far_from_player := p_node == null or (global_position.distance_to(p_node.global_position) > 220.0 and target.distance_to(p_node.global_position) > 120.0)
	var should_snap := (not _schedule_initialized) or (allow_instant_snap and position.distance_to(target) > 420.0 and far_from_player)
	_schedule_initialized = true
	if should_snap:
		position = target
		_home_pos = target
		_is_walking_to_schedule = false
		if visual != null:
			visual.is_moving = false
	else:
		_is_walking_to_schedule = position.distance_to(target) > 3.0
		if not _is_walking_to_schedule:
			position = target
			_home_pos = target
			if visual != null:
				visual.is_moving = false


func _on_game_loaded() -> void:
	_sync_birthday_crown()
	if not enable_schedule:
		return
	_schedule_initialized = false
	_schedule_phase = ""
	_is_walking_to_schedule = false
	_complimented_outfit_key = ""
	_last_schedule_hour = TimeSystem.hour_48
	call_deferred("_sync_schedule_initial")


func _on_dialogue_requested(_id: String, _npc: Node) -> void:
	_dialogue_open = true
	if _emote_bubble != null:
		_emote_bubble.hide_emote()


func _on_dialogue_closed() -> void:
	_dialogue_open = false
	if enable_schedule and _can_follow_schedule() and not _social_active:
		var phase := TimeSystem.get_phase()
		if phase != _schedule_phase:
			_apply_schedule_phase(phase, false)


func _on_ui_modal_changed(is_blocking: bool) -> void:
	_ui_modal_open = is_blocking
	if is_blocking and _emote_bubble != null:
		_emote_bubble.hide_emote()


func _on_season_changed(_season_id: String) -> void:
	_ambient_timer = minf(_ambient_timer, randf_range(3.0, 8.0))


func _on_coronation_state_changed(is_coronated: bool) -> void:
	if is_coronated:
		_ambient_timer = minf(_ambient_timer, randf_range(2.5, 7.0))


func _sync_birthday_crown() -> void:
	if visual == null:
		return
	var is_bday: bool = FluffSystem.is_villager_birthday_today(species_id)
	visual.show_birthday_crown = is_bday


func _on_calendar_day_changed(_day: int, _season: String, _total: int, _year: int) -> void:
	_sync_birthday_crown()
	if FluffSystem.is_any_festival_active() or FluffSystem.is_player_birthday_today() or FluffSystem.is_villager_birthday_today(species_id):
		_ambient_timer = minf(_ambient_timer, randf_range(2.5, 7.5))


func _on_calendar_event_changed(_event_id: String) -> void:
	_sync_birthday_crown()
	if FluffSystem.is_any_festival_active():
		_ambient_timer = minf(_ambient_timer, randf_range(2.5, 7.5))


func _on_festival_changed(active: bool) -> void:
	if active:
		_ambient_timer = minf(_ambient_timer, randf_range(2.5, 7.5))


func _on_birthday_celebrated(celebrated_species_id: String, is_player_bday: bool) -> void:
	if not visible or not is_visible_in_tree() or _is_washing_at_bath or visual == null:
		return
	if is_player_bday:
		var p_node := get_tree().get_first_node_in_group("player") as Node2D
		if p_node != null and global_position.distance_to(p_node.global_position) <= 180.0:
			visual.play_action("greet", 0.9, p_node.global_position.x - global_position.x)
			visual.show_speech(PLAYER_BIRTHDAY_CHIRPS[randi() % PLAYER_BIRTHDAY_CHIRPS.size()], 2.6)
	elif FluffSystem.canonical_villager_id(species_id) == FluffSystem.canonical_villager_id(celebrated_species_id):
		if species_id == "healer_popuh" or species_id == "healer_trepuh":
			visual.play_action("peek", 0.9)
		else:
			visual.play_action("greet", 0.95)


func _has_active_bubble() -> bool:
	return visual != null and visual.is_speech_visible()


func _pick_seasonal_ambient_line() -> String:
	var sid := TimeSystem.season_id
	var lines_raw: Variant = SEASONAL_AMBIENT_LINES.get(sid, SEASONAL_AMBIENT_LINES["summer"])
	if typeof(lines_raw) != TYPE_ARRAY:
		return ""
	var lines: Array = lines_raw as Array
	if lines.is_empty():
		return ""
	return str(lines[randi() % lines.size()])


func _pick_coronation_chatter_line() -> String:
	if CORONATION_CHATTER_LINES.is_empty():
		return ""
	return CORONATION_CHATTER_LINES[randi() % CORONATION_CHATTER_LINES.size()]


func _find_passing_greeting_partner() -> NpcPopushok:
	var parent_node := get_parent()
	if parent_node == null:
		return null
	var closest: NpcPopushok = null
	var closest_dist := PASSING_GREET_DIST
	for child in parent_node.get_children():
		if child == self or not (child is NpcPopushok):
			continue
		var other := child as NpcPopushok
		if not is_instance_valid(other) or not other.visible or not other.is_visible_in_tree():
			continue
		if other.is_following_player or other._is_washing_at_bath:
			continue
		if other.species_id == "wild_trepuh" and not other.is_washed:
			continue
		if other._has_active_bubble() or other._is_dialogue_or_modal_open():
			continue
		var dist := global_position.distance_to(other.global_position)
		if dist <= closest_dist:
			closest_dist = dist
			closest = other
	return closest


func _tick_passing_greeting_banter(delta: float) -> void:
	if not visible or not is_visible_in_tree() or _is_dialogue_or_modal_open():
		return
	if visual == null or _has_active_bubble():
		return
	var p_node := get_tree().get_first_node_in_group("player") as Node2D
	if p_node == null or global_position.distance_to(p_node.global_position) >= 280.0:
		return

	_greet_banter_cd -= delta
	if _greet_banter_cd > 0.0:
		return

	var now_msec := Time.get_ticks_msec()
	if now_msec < _global_greet_cooldown_until_msec:
		_greet_banter_cd = randf_range(3.0, 6.0)
		return

	var partner := _find_passing_greeting_partner()
	if partner == null:
		_greet_banter_cd = randf_range(2.5, 4.5)
		return

	var pair_cd := randf_range(18.0, 26.0)
	_greet_banter_cd = pair_cd
	partner._greet_banter_cd = pair_cd
	_ambient_timer = maxf(_ambient_timer, 7.5)
	partner._ambient_timer = maxf(partner._ambient_timer, 7.5)
	_global_greet_cooldown_until_msec = now_msec + PASSING_GREET_GLOBAL_LOCK_MSEC

	var line_a := "Привет, пушистик, пиии!"
	var line_b := "И тебе доброго дня, мух-мух!"
	if FluffSystem.is_coronated() and randf() < 0.30:
		line_a = "Видел золотую корону? Красота, пиии!"
		line_b = "Ага! И малыши у Оци в волосах такие милые, мух-мух!"
	elif randf() < 0.30:
		match TimeSystem.season_id:
			"spring":
				line_a = "Сколько весенних лепестков сегодня, пиии!"
				line_b = "И воздух пахнет свежей росой, мух-мух!"
			"autumn":
				line_a = "Листья так уютно шуршат, зайдём на какао?"
				line_b = "С удовольствием, мух-мух!"
			"winter":
				line_a = "Ой, снежинка прямо на носик села, пиии!"
				line_b = "Не мёрзни, сосед, держи пух пушистым, мух-мух!"
			_:
				line_a = "Тёплое летнее солнышко сегодня, пиии!"
				line_b = "Пора за сладкими ягодками, мух-мух!"
	else:
		var chosen_pair: Dictionary = PASSING_GREETING_PAIRS[randi() % PASSING_GREETING_PAIRS.size()]
		line_a = str(chosen_pair.get("a", line_a))
		line_b = str(chosen_pair.get("b", line_b))

	visual.set_facing(partner.global_position.x - global_position.x)
	if not _is_walking_to_schedule:
		visual.play_action("greet", 0.7, partner.global_position.x - global_position.x)
	visual.show_speech(line_a, 2.2)
	show_emote(_pick_greeting_emote(species_id, partner.species_id), 2.3)

	var reply_timer := get_tree().create_timer(1.2)
	reply_timer.timeout.connect(func() -> void:
		if not is_instance_valid(partner) or not partner.visible or not partner.is_visible_in_tree():
			return
		if partner._is_dialogue_or_modal_open() or partner.visual == null:
			return
		if is_instance_valid(self):
			partner.visual.set_facing(global_position.x - partner.global_position.x)
		partner.visual.show_speech(line_b, 2.2)
		partner.show_emote(_pick_greeting_emote(partner.species_id, species_id), 2.3)
	)


func _pick_greeting_emote(sp_a: String, sp_b: String) -> String:
	if (sp_a == "solar_popuh" and sp_b == "midnight_popuh") or (sp_a == "midnight_popuh" and sp_b == "solar_popuh"):
		return "sun_moon"
	if sp_a == "snezhik" or sp_a == "frost_elder" or sp_a == "aurora_snezhik":
		return "lilac" if TimeSystem.season_id == "spring" else "snowflake"
	if sp_a == "healer_trepuh" or sp_a == "healer_popuh" or sp_a == "fire_popuh":
		return "tea" if randf() < 0.6 else "pie"
	if sp_a == "strawberry_popuh" or sp_a == "blueberry_popuh":
		return "lilac" if TimeSystem.season_id == "spring" else ("heart" if randf() < 0.5 else "music")
	if sp_a == "veseluh" or sp_a == "mint_popuh":
		return "music"
	match TimeSystem.season_id:
		"spring":
			return "lilac" if randf() < 0.55 else "heart"
		"winter":
			return "snowflake" if randf() < 0.55 else "tea"
		_:
			return "heart" if randf() < 0.5 else "sparkle"


func _tick_ambient_chatter(delta: float) -> void:
	if not visible or not is_visible_in_tree() or _is_dialogue_or_modal_open():
		return
	if visual == null or _has_active_bubble():
		return
	var p_node := get_tree().get_first_node_in_group("player") as Node2D
	if p_node == null:
		return
	var dist_player := global_position.distance_to(p_node.global_position)
	if dist_player >= 260.0:
		return
	_ambient_timer -= delta
	if _ambient_timer > 0.0:
		return
	_ambient_timer = randf_range(14.0, 24.0)

	# 1. Wardrobe outfit compliment when player is close (< 110 px)
	if dist_player < 110.0:
		var eq_ids: Array[String] = []
		for slot_key in ["head", "neck", "face", "aura"]:
			var wid := str(FluffSystem.equipped_wardrobe.get(slot_key, ""))
			if not wid.is_empty():
				eq_ids.append(wid)
		if not eq_ids.is_empty():
			var outfit_key := "|".join(eq_ids)
			if outfit_key != _complimented_outfit_key:
				var pick_id := eq_ids[randi() % eq_ids.size()]
				var wcfg := DataRegistry.get_wardrobe_item(pick_id)
				if not wcfg.is_empty():
					var item_name := DataRegistry.loc(str(wcfg.get("name_key", pick_id)))
					if not item_name.is_empty():
						_complimented_outfit_key = outfit_key
						visual.play_action("greet", 0.75, p_node.global_position.x - global_position.x)
						visual.show_speech("Ой, какой чудесный наряд: %s!" % item_name, 2.5)
						return

	# 2. Villager's own birthday chatter (with canon shy easter egg for Healer Popuh!)
	if FluffSystem.is_villager_birthday_today(species_id) and randf() < 0.75:
		if species_id == "healer_popuh" or species_id == "healer_trepuh":
			var shy_line: String = HEALER_SHY_BIRTHDAY_CHIRPS[randi() % HEALER_SHY_BIRTHDAY_CHIRPS.size()]
			if not _is_walking_to_schedule:
				visual.play_action("peek", 0.85, -(p_node.global_position.x - global_position.x))
			visual.show_speech(shy_line, 2.9)
		else:
			var bday_line: String = VILLAGER_BIRTHDAY_CHIRPS[randi() % VILLAGER_BIRTHDAY_CHIRPS.size()]
			if not _is_walking_to_schedule and dist_player < 150.0:
				visual.play_action("greet", 0.8, p_node.global_position.x - global_position.x)
			visual.show_speech(bday_line, 2.8)
		return

	# 3. Player's birthday wishes
	if FluffSystem.is_player_birthday_today() and randf() < 0.68:
		var wish_line: String = PLAYER_BIRTHDAY_CHIRPS[randi() % PLAYER_BIRTHDAY_CHIRPS.size()]
		if not _is_walking_to_schedule and dist_player < 150.0:
			visual.play_action("greet", 0.8, p_node.global_position.x - global_position.x)
		visual.show_speech(wish_line, 2.8)
		return

	# 4. Active calendar / Puhsteval festival ambient rhymes & fun
	if FluffSystem.is_any_festival_active() and randf() < 0.60:
		var fest_def: Dictionary = FluffSystem.get_active_festival_def()
		var raw_fest_lines: Variant = fest_def.get("ambient_lines", [])
		if typeof(raw_fest_lines) == TYPE_ARRAY and not (raw_fest_lines as Array).is_empty():
			var flines: Array = raw_fest_lines as Array
			var fline: String = str(flines[randi() % flines.size()])
			if not fline.is_empty():
				visual.show_speech(fline, 2.8)
				return

	# 5. Visual Novel choice-reactive village chatter
	var vn_line: String = _pick_vn_ambient_line()
	if not vn_line.is_empty() and randf() < 0.58:
		if not _is_walking_to_schedule and dist_player < 150.0:
			visual.play_action("greet", 0.75, p_node.global_position.x - global_position.x)
		visual.show_speech(vn_line, 2.9)
		return

	# 6. Post-coronation celebratory village chatter
	if FluffSystem.is_coronated() and randf() < 0.34:
		var crown_line := _pick_coronation_chatter_line()
		if not crown_line.is_empty():
			visual.show_speech(crown_line, 2.7)
			return

	# 3. Weather reaction, 4. Nearby villager banter (< 92 px), or 5. Seasonal ambient lines
	var sched := DataRegistry.get_villager_schedule(species_id)
	var wlines_raw: Variant = sched.get("weather_lines", {})
	var wlines: Dictionary = wlines_raw as Dictionary if typeof(wlines_raw) == TYPE_DICTIONARY else {}
	var wid_weather := TimeSystem.weather_id
	var has_weather_line := wid_weather != "clear" and wlines.has(wid_weather) and not str(wlines[wid_weather]).is_empty()
	var partner := _find_nearby_banter_partner()
	if has_weather_line and (partner == null or randf() < 0.45):
		visual.show_speech(str(wlines[wid_weather]), 2.6)
		return
	if partner != null and randf() < 0.62:
		_trigger_banter_with(partner)
		return

	var season_line := _pick_seasonal_ambient_line()
	if not season_line.is_empty():
		visual.show_speech(season_line, 2.5)


func _find_nearby_banter_partner() -> NpcPopushok:
	var parent_node := get_parent()
	if parent_node == null:
		return null
	var candidates: Array[NpcPopushok] = []
	for child in parent_node.get_children():
		if child == self or not (child is NpcPopushok):
			continue
		var other := child as NpcPopushok
		if not is_instance_valid(other) or not other.visible or not other.is_visible_in_tree():
			continue
		if other.is_following_player or other._is_washing_at_bath:
			continue
		if other.species_id == "wild_trepuh" and not other.is_washed:
			continue
		if global_position.distance_to(other.global_position) < 92.0:
			candidates.append(other)
	if candidates.is_empty():
		return null
	return candidates[randi() % candidates.size()]


func _trigger_banter_with(partner: NpcPopushok) -> void:
	var matches: Array[Dictionary] = []
	for raw_entry in DataRegistry.get_schedule_banter():
		if typeof(raw_entry) != TYPE_DICTIONARY:
			continue
		var entry := raw_entry as Dictionary
		var a := str(entry.get("a", ""))
		var b := str(entry.get("b", ""))
		if a == species_id and b == partner.species_id:
			matches.append({
				"self": str(entry.get("line_a", "")),
				"partner": str(entry.get("line_b", "")),
			})
		elif b == species_id and a == partner.species_id:
			matches.append({
				"self": str(entry.get("line_b", "")),
				"partner": str(entry.get("line_a", "")),
			})

	var line_self := "Пиии, уютный день в Попухово!"
	var line_partner := "И не говори, мух-мух!"
	if not matches.is_empty():
		var chosen := matches[randi() % matches.size()]
		if not str(chosen.get("self", "")).is_empty() and not str(chosen.get("partner", "")).is_empty():
			line_self = str(chosen["self"])
			line_partner = str(chosen["partner"])

	if visual != null:
		visual.set_facing(partner.global_position.x - global_position.x)
		visual.show_speech(line_self, 2.4)
	show_emote(_pick_greeting_emote(species_id, partner.species_id), 2.5)
	partner._ambient_timer = maxf(partner._ambient_timer, 6.0)

	var timer := get_tree().create_timer(2.2)
	timer.timeout.connect(func() -> void:
		if not is_instance_valid(partner) or not partner.visible or not partner.is_visible_in_tree():
			return
		if partner._is_dialogue_or_modal_open():
			return
		if partner.visual != null:
			if is_instance_valid(self):
				partner.visual.set_facing(global_position.x - partner.global_position.x)
			partner.visual.show_speech(line_partner, 2.4)
		partner.show_emote(_pick_greeting_emote(partner.species_id, species_id), 2.5)
	)


func get_prompt() -> String:
	return DataRegistry.loc("PROMPT_TALK")


func interact(player: Node) -> void:
	if visual != null:
		var dir_x: float = ((player as Node2D).global_position.x - global_position.x) if player is Node2D else 0.0
		if species_id == "wild_trepuh" and not is_washed:
			visual.play_action("peek", 0.9, -dir_x)
		else:
			visual.play_action("greet", 0.85, dir_x)
	if player != null and player.has_method("play_interaction_emote"):
		player.play_interaction_emote("greet", 0.85, global_position)
	var dlg_id := _resolve_dialogue_id()
	if dlg_id == "veseluh_wind_rings_intro":
		FluffSystem.mark_arc_flag("wind_rings_explained")
	elif dlg_id == "healer_inspect_gloom_seed":
		_sync_healer_gloom_seed_speaker()
	EventBus.dialogue_requested.emit(dlg_id, self)


func _sync_healer_gloom_seed_speaker() -> void:
	var raw_v: Variant = DataRegistry.dialogues.get("healer_inspect_gloom_seed", null)
	if not (raw_v is Dictionary):
		return
	var entry: Dictionary = raw_v as Dictionary
	var sp_key: String = "CHAR_HEALER_POPUH" if FluffSystem.healer_washed else "CHAR_HEALER_TREPUH"
	var port_id: String = "healer_popuh" if FluffSystem.healer_washed else "healer_trepuh"
	entry["speaker_key"] = sp_key
	var ls_v: Variant = entry.get("line_speakers", [])
	if ls_v is Array:
		var ls_arr: Array = ls_v as Array
		for i: int in range(1, ls_arr.size()):
			var item_v: Variant = ls_arr[i]
			if item_v is Dictionary:
				var item: Dictionary = item_v as Dictionary
				item["speaker_key"] = sp_key
				item["portrait"] = port_id


func _resolve_dialogue_id() -> String:
	if dialogue_id == "trepuh_follow_to_bath" and (is_washed or species_id != "wild_trepuh"):
		if species_id == "snezhik":
			dialogue_id = "trepuh_clean" if FluffSystem.is_snezhinka_with_gnezdyuh() else "snezhinka_escort_chat"
		elif species_id == "gnezdyuh":
			dialogue_id = "gnezdyuh_kindergarten_greet"
	if species_id == "blueberry_popuh":
		match FluffSystem.poetry_quest_stage:
			0:
				return "blueberry_quest_start"
			1:
				return "blueberry_wait_poem"
			2:
				return "blueberry_check_pawprint"
			3:
				return "blueberry_wait_strawberry"
			4:
				return "blueberry_quest_complete"
			_:
				return "blueberry_happy_after"
	elif species_id == "strawberry_popuh" and dialogue_id == "strawberry_greenhouse_greet":
		match FluffSystem.poetry_quest_stage:
			1:
				return "strawberry_give_poem"
			2:
				return "strawberry_still_upset"
			3:
				return "strawberry_forgive_blueberry"
			4, 5:
				return "strawberry_happy_after"
			_:
				return dialogue_id
	elif species_id == "healer_trepuh" or species_id == "healer_popuh":
		if FluffSystem.has_arc_flag("witness_bramble_done") and not FluffSystem.has_arc_flag("healer_seed_checked"):
			return "healer_inspect_gloom_seed"
		if FluffSystem.poetry_quest_stage == 2:
			return "healer_confront_culprit"
		elif FluffSystem.poetry_quest_stage >= 3:
			return "healer_clean_after" if FluffSystem.healer_washed else "healer_after_confess"
		else:
			return "healer_grumble_poem"
	elif species_id == "snezhik" and FluffSystem.is_snezhinka_with_gnezdyuh():
		if not FluffSystem.is_snezhinka_ready_for_visits():
			return "snezhinka_wait_swamp_master"
		match FluffSystem.snowflake_quest_stage:
			0:
				return "snezhinka_snowflake_stolen"
			1:
				return "snezhinka_wait_snowflake"
			2:
				return "snezhinka_snowflake_returned"
			_:
				return "trepuh_clean"
	elif species_id == "fire_popuh":
		match FluffSystem.fire_spring_quest_stage:
			0:
				return "fire_spring_quest_start"
			1:
				return "fire_spring_wait_stone"
			2:
				return "fire_spring_quest_complete"
			_:
				return "fire_spring_happy_after" if FluffSystem.healer_washed else "fire_popuh_greet"
	elif species_id == "mint_popuh" and dialogue_id == "mint_school_greet":
		match FluffSystem.school_book_quest_stage:
			0:
				return "school_book_quest_start"
			1:
				return "school_book_wait_clue"
			2:
				return "school_book_quest_complete"
			_:
				return "school_book_happy_after"
	elif species_id == "veseluh":
		if (FluffSystem.story_arc >= 3 or FluffSystem.sandbox_all_unlocked) and not FluffSystem.has_arc_flag("wind_rings_explained"):
			return "veseluh_wind_rings_intro"
		if FluffSystem.story_arc >= 3 and not FluffSystem.is_festivals_unlocked():
			var fp_v: Dictionary = FluffSystem.get_festival_prep_status()
			return "veseluh_festival_ready" if bool(fp_v.get("step_rehearsal", false)) else "veseluh_festival_crisis"
		return dialogue_id
	elif species_id == "suetun":
		if (
			(FluffSystem.story_arc >= 2 and FluffSystem.has_arc_flag("arc2_swamp_talked"))
			or FluffSystem.story_arc >= 3
			or FluffSystem.sandbox_all_unlocked
		) and not FluffSystem.has_arc_flag("witness_suetun_done"):
			return "witness_suetun_barrier"
		if FluffSystem.story_arc >= 3 and not FluffSystem.is_festivals_unlocked():
			var fp_s: Dictionary = FluffSystem.get_festival_prep_status()
			return "suetun_festival_ready" if bool(fp_s.get("step_trepuhs", false)) else "suetun_festival_crisis"
		return dialogue_id
	elif species_id == "rain_popuh" and dialogue_id == "crystal_shore_rain":
		if not FluffSystem.has_arc_flag("witness_rain_done"):
			return "witness_rain_barrier"
		return dialogue_id
	elif species_id == "marsh_popuh" and dialogue_id == "marsh_keeper_greet" and not name.begins_with("FestivalGuest"):
		if not FluffSystem.has_arc_flag("witness_marsh_done"):
			return "witness_marsh_barrier"
		return dialogue_id
	elif species_id == "gnezdyuh" and FluffSystem.story_arc >= 4 and not FluffSystem.has_arc_flag("gnezdyuh_build_tutorial_done"):
		return "gnezdyuh_build_tutorial"
	elif (species_id == "gnezdyuh" or species_id == "royal_popuh") and dialogue_id != "gnezdyuh_sandbox_greet":
		if species_id == "gnezdyuh" and FluffSystem.is_swamp_coffee_quest_active() and FluffSystem.get_item_count("mint_coffee") < 1:
			return "gnezdyuh_coffee_hint"
		if FluffSystem.pie_festival_quest_stage == 0:
			if FluffSystem.story_arc >= 3:
				return "pie_festival_quest_start"
			return "gnezdyuh_sandbox_greet" if dialogue_id == "gnezdyuh_kindergarten_greet" else dialogue_id
		elif FluffSystem.pie_festival_quest_stage == 1:
			return "pie_festival_wait_ingredients"
		elif FluffSystem.pie_festival_quest_stage == 2:
			return "pie_festival_quest_complete"
		elif FluffSystem.pie_festival_quest_stage >= 3:
			return "pie_festival_happy_after"
		return dialogue_id
	return dialogue_id


func _sync_quest_visual(_qid: String, _st: int) -> void:
	if visual == null:
		return
	if species_id == "healer_trepuh" and FluffSystem.healer_washed:
		species_id = "healer_popuh"
		is_washed = true
		visual.apply_species("healer_popuh", "none")
		if enable_schedule and _schedule_initialized:
			_apply_schedule_phase(TimeSystem.get_phase(), false)
	elif species_id == "snezhik":
		visual.apply_species("snezhik", "none" if FluffSystem.is_snezhinka_missing_snowflake() else "snowflake")
	_sync_birthday_crown()


func perform_action(act: String) -> void:
	if act == "wash_healer_trepuh":
		if not FluffSystem.healer_washed:
			is_washed = true
			species_id = "healer_popuh"
			if visual != null:
				visual.apply_species("healer_popuh", "none")
				visual.play_action("bath", 1.0)
				visual.trigger_puff(DataRegistry.loc("CHIRP_HEALER_HUM"))
			AudioSystem.play_wash_splash()
			FluffSystem.wash_healer_trepuh()
			_sync_birthday_crown()
			if enable_schedule and _schedule_initialized:
				_apply_schedule_phase(TimeSystem.get_phase(), false)


func _is_ground_pos_clear(world_pos: Vector2) -> bool:
	if _ground_probe_shape == null:
		return true
	var world := get_world_2d()
	if world == null:
		return true
	var params := PhysicsShapeQueryParameters2D.new()
	params.shape = _ground_probe_shape
	params.transform = Transform2D(0.0, world_pos + Vector2(0.0, -2.0))
	params.collision_mask = 1
	params.exclude = [get_rid()]
	var hits := world.direct_space_state.intersect_shape(params, 1)
	return hits.is_empty()


func _has_clear_ground_line(from_pos: Vector2, to_pos: Vector2) -> bool:
	var dist := from_pos.distance_to(to_pos)
	if dist <= 10.0:
		return true
	var steps := mini(16, maxi(2, int(ceilf(dist / 12.0))))
	for i in range(1, steps):
		var t := float(i) / float(steps)
		if not _is_ground_pos_clear(from_pos.lerp(to_pos, t)):
			return false
	return true


func _find_nearest_clear_spot(anchor: Vector2, preferred_offset: Vector2) -> Vector2:
	var preferred := anchor + preferred_offset
	if _is_ground_pos_clear(preferred):
		return preferred
	for radius in [20.0, 28.0]:
		for i in range(8):
			var ang := TAU * float(i) / 8.0
			var cand := anchor + Vector2(cos(ang), sin(ang)) * float(radius)
			if _is_ground_pos_clear(cand):
				return cand
	return anchor


func _step_ground_avoiding_obstacles(target_pos: Vector2, step_len: float) -> Vector2:
	var diff := target_pos - global_position
	if diff.length_squared() < 0.001:
		return global_position
	var base_dir := diff.normalized()
	var angles: Array[float] = [0.0, 0.52, -0.52, 1.05, -1.05, 1.57, -1.57, 2.09, -2.09]
	for ang in angles:
		var dir := base_dir.rotated(ang)
		var next_pos := global_position + dir * step_len
		var mid_pos := global_position + dir * (step_len * 0.5)
		if _is_ground_pos_clear(next_pos) and _is_ground_pos_clear(mid_pos):
			return next_pos
	return global_position


func start_leading_to_bath() -> void:
	if is_washed or is_following_player or _is_washing_at_bath:
		return
	FluffSystem.share_one_berry()
	FluffSystem.set_trepuh_leading_to_bath(true)
	is_following_player = true
	_follow_flying = false
	_is_washing_at_bath = false
	_follow_breadcrumbs.clear()
	dialogue_id = "trepuh_follow_to_bath"
	_follow_chirp_timer = 3.2
	z_index = 0
	add_to_group("following_trepuh")
	if _col_shape != null:
		_col_shape.set_deferred("disabled", true)
	if visual != null:
		visual.set_flying(false)
		visual.play_action("greet", 0.85)
		visual.show_speech(DataRegistry.loc("CHIRP_TREPUH_FOLLOW_START"), 2.4)
	AudioSystem.play_chirp("wild_trepuh")
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_LEAD_TREPUH_TO_BATH"))
	var player := get_tree().get_first_node_in_group("player")
	if player != null and player.has_method("land_for_foot_escort"):
		player.land_for_foot_escort(global_position + Vector2(-18.0, 4.0))
	if player is Node2D and _is_ground_pos_clear((player as Node2D).global_position):
		_follow_breadcrumbs.append((player as Node2D).global_position)
	if player != null and player.has_method("play_interaction_emote"):
		player.play_interaction_emote("greet", 0.85, global_position)


func restore_leading_to_bath_silent() -> void:
	set_hidden_away(false)
	is_washed = false
	species_id = "wild_trepuh"
	is_following_player = true
	_follow_flying = false
	_is_washing_at_bath = false
	_follow_breadcrumbs.clear()
	dialogue_id = "trepuh_follow_to_bath"
	z_index = 0
	add_to_group("following_trepuh")
	if _col_shape != null:
		_col_shape.set_deferred("disabled", true)
	if visual != null:
		visual.apply_species("wild_trepuh")
		visual.set_flying(false)
		visual.is_moving = false


func start_following_player() -> void:
	_social_active = false
	_social_arrived = false
	_follow_breadcrumbs.clear()
	remove_from_group("following_trepuh")
	is_following_player = true
	_is_washing_at_bath = false
	dialogue_id = "snezhinka_escort_chat"
	_follow_chirp_timer = 4.0
	_follow_flying = false
	z_index = 0
	if _col_shape != null:
		_col_shape.set_deferred("disabled", true)


func settle_at_home(new_home: Vector2) -> void:
	remove_from_group("following_trepuh")
	is_following_player = false
	_follow_flying = false
	_is_washing_at_bath = false
	_follow_breadcrumbs.clear()
	_home_pos = new_home
	position = new_home
	z_index = 0
	dialogue_id = "trepuh_clean"
	if _col_shape != null:
		_col_shape.set_deferred("disabled", false)
	if visual != null:
		visual.set_flying(false)
		visual.is_moving = false


func apply_clean_state_silent() -> void:
	remove_from_group("following_trepuh")
	_is_washing_at_bath = false
	is_washed = true
	species_id = "snezhik"
	dialogue_id = "trepuh_clean"
	if visual != null:
		visual.apply_species("snezhik")
	_sync_birthday_crown()


func set_hidden_away(hidden: bool) -> void:
	if hidden:
		_social_active = false
		_social_arrived = false
		if _emote_bubble != null:
			_emote_bubble.hide_emote()
	remove_from_group("following_trepuh")
	visible = not hidden
	is_following_player = false
	_follow_flying = false
	_is_washing_at_bath = false
	_follow_breadcrumbs.clear()
	process_mode = Node.PROCESS_MODE_DISABLED if hidden else Node.PROCESS_MODE_INHERIT
	if _col_shape != null:
		_col_shape.set_deferred("disabled", hidden)
	if _interact_area != null:
		_interact_area.set_deferred("monitorable", not hidden)


func reset_to_wild_trepuh() -> void:
	_social_active = false
	_social_arrived = false
	_social_partner_id = ""
	_social_activity = ""
	set_hidden_away(false)
	remove_from_group("following_trepuh")
	is_washed = false
	is_following_player = false
	_follow_flying = false
	_is_washing_at_bath = false
	_follow_breadcrumbs.clear()
	_shy_whispered = false
	_home_pos = _initial_home_pos
	position = _initial_home_pos
	_schedule_initialized = false
	_schedule_phase = ""
	_is_walking_to_schedule = false
	_has_schedule_target = false
	z_index = 0
	species_id = "wild_trepuh"
	dialogue_id = "trepuh_dirty"
	if _col_shape != null:
		_col_shape.set_deferred("disabled", false)
	if visual != null:
		visual.set_flying(false)
		visual.is_moving = false
		visual.apply_species("wild_trepuh")
	_sync_birthday_crown()


func wash_at_bath(bath_world_pos: Vector2, player: Node = null) -> void:
	if is_washed or _is_washing_at_bath:
		return
	_is_washing_at_bath = true
	is_following_player = false
	_follow_flying = false
	if visual != null:
		visual.set_flying(false)
		visual.is_moving = false

	if player is PlayerPopushok:
		var p_node := player as PlayerPopushok
		p_node.is_animating_action = true
		p_node.velocity = Vector2.ZERO
		if p_node.visual != null:
			p_node.visual.is_moving = false
			p_node.visual.play_action("groom", 1.85, bath_world_pos.x - p_node.global_position.x)
		EventBus.interact_prompt_changed.emit("")

	var start_pos := global_position
	z_index = 12
	if visual != null:
		visual.set_facing(bath_world_pos.x - start_pos.x)

	var tw_in := create_tween()
	tw_in.tween_method(func(p: float) -> void:
		if not is_instance_valid(self):
			return
		var arc_y := -sin(p * PI) * 10.0
		global_position = start_pos.lerp(bath_world_pos, p) + Vector2(0.0, arc_y)
	, 0.0, 1.0, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw_in.finished
	if not is_instance_valid(self):
		_unlock_player_after_bath(player)
		return

	global_position = bath_world_pos
	AudioSystem.play_wash_splash()
	if visual != null:
		visual.play_action("bath", 1.1)

	await get_tree().create_timer(0.72).timeout
	if not is_instance_valid(self):
		_unlock_player_after_bath(player)
		return

	var cfg := DataRegistry.get_popushok(species_id)
	var clean_id := str(cfg.get("clean_species_id", "snezhik"))
	is_washed = true
	species_id = clean_id
	dialogue_id = "snezhinka_escort_chat"
	remove_from_group("following_trepuh")
	FluffSystem.set_trepuh_leading_to_bath(false)
	if visual != null:
		visual.apply_species(clean_id)
		visual.trigger_puff(DataRegistry.loc("CHIRP_MUKH"))
	_sync_birthday_crown()
	AudioSystem.play_celebrate_chord()
	FluffSystem.wash_wild_trepuh(name)

	if visual != null:
		visual.modulate = Color(2.2, 2.2, 2.2, 1.0)
	await get_tree().create_timer(0.08).timeout
	if is_instance_valid(visual):
		visual.modulate = Color.WHITE

	await get_tree().create_timer(0.28).timeout
	if not is_instance_valid(self):
		_unlock_player_after_bath(player)
		return

	if visual != null:
		visual.play_action("shake_dry", 0.52)
	await get_tree().create_timer(0.45).timeout
	if not is_instance_valid(self):
		_unlock_player_after_bath(player)
		return

	var exit_pos := start_pos
	if player is Node2D:
		var p_pos := (player as Node2D).global_position
		exit_pos = p_pos + Vector2(20.0 if p_pos.x <= bath_world_pos.x else -20.0, 4.0)
	var from_pos := global_position
	if visual != null:
		visual.set_facing(exit_pos.x - from_pos.x)

	var tw_out := create_tween()
	tw_out.tween_method(func(p: float) -> void:
		if not is_instance_valid(self):
			return
		var arc_y := -sin(p * PI) * 10.0
		global_position = from_pos.lerp(exit_pos, p) + Vector2(0.0, arc_y)
	, 0.0, 1.0, 0.26).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw_out.finished
	if not is_instance_valid(self):
		_unlock_player_after_bath(player)
		return

	global_position = exit_pos
	_is_washing_at_bath = false
	start_following_player()
	_unlock_player_after_bath(player)
	if visual != null:
		visual.play_action("greet", 0.95)
	EventBus.dialogue_requested.emit("snezhinka_rescued", self)


func _unlock_player_after_bath(player: Node) -> void:
	if is_instance_valid(player) and player is PlayerPopushok:
		var p_node := player as PlayerPopushok
		p_node.is_animating_action = false
		p_node._refresh_prompt()


func wash_into_clean_popushok() -> void:
	if is_washed:
		return
	remove_from_group("following_trepuh")
	FluffSystem.share_one_berry()
	var cfg := DataRegistry.get_popushok(species_id)
	var clean_id := str(cfg.get("clean_species_id", "snezhik"))
	is_washed = true
	species_id = clean_id
	visual.apply_species(clean_id)
	_sync_birthday_crown()
	start_following_player()
	visual.play_action("bath", 0.95)
	visual.trigger_puff(DataRegistry.loc("CHIRP_MUKH"))
	AudioSystem.play_celebrate_chord()
	FluffSystem.wash_wild_trepuh(name)
	var player := get_tree().get_first_node_in_group("player")
	if player != null and player.has_method("play_interaction_emote"):
		player.play_interaction_emote("groom", 0.95, global_position)

	# Cozy 2-frame pure-white celebration flash (adapted from hit-feel juice)
	visual.modulate = Color(2.2, 2.2, 2.2, 1.0)
	await get_tree().create_timer(0.08).timeout
	if is_instance_valid(visual):
		visual.modulate = Color.WHITE
	await get_tree().create_timer(0.57).timeout
	if not is_instance_valid(self):
		return
	if visual != null:
		visual.play_action("greet", 0.95)
	EventBus.dialogue_requested.emit("snezhinka_rescued", self)


func _on_world_puff(origin: Vector2, _src_species: String) -> void:
	if global_position.distance_to(origin) <= 84.0:
		await get_tree().create_timer(0.18).timeout
		if not is_instance_valid(self):
			return
		var cfg := DataRegistry.get_popushok(species_id)
		var keys: Array = cfg.get("chirp_keys", ["CHIRP_PI"])
		var phrase := DataRegistry.loc(str(keys[randi() % keys.size()]))
		visual.trigger_puff(phrase)
		AudioSystem.play_chirp(species_id)


func _on_trepuh_washed(_npc_id: String) -> void:
	pass
