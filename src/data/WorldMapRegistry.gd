class_name WorldMapRegistry
extends RefCounted

## Single source of truth for all 10 World Map zones, pins, discovery radii,
## fog-of-war clearing radii, and verified walkable teleport positions.

const ZONE_SPECS: Array[Dictionary] = [
	{
		"id": "village",
		"title": "Попухово",
		"full_title": "Деревня Попухово — Под Тёплым куполом",
		"arc": 1,
		"map_size": Vector2(1664.0, 1152.0),
		"world_size": Vector2(1664.0, 1152.0),
	},
	{
		"id": "underground_dungeon",
		"title": "Подземелье",
		"full_title": "Подземное Попухово — Корневые залы",
		"arc": 1,
		"map_size": Vector2(960.0, 640.0),
		"world_size": Vector2(960.0, 640.0),
	},
	{
		"id": "crystal_shore",
		"title": "Хр. берег",
		"full_title": "Хрустальный берег — Поющие кристаллы",
		"arc": 2,
		"map_size": Vector2(640.0, 440.0),
		"world_size": Vector2(640.0, 440.0),
	},
	{
		"id": "sea_grotto",
		"title": "Море",
		"full_title": "Морской грот — Бухта Ракушечных попушков",
		"arc": 2,
		"map_size": Vector2(640.0, 440.0),
		"world_size": Vector2(640.0, 440.0),
	},
	{
		"id": "bramble_thicket",
		"title": "Терновая чаща",
		"full_title": "Терновая чаща — Лесные ягодники",
		"arc": 3,
		"map_size": Vector2(640.0, 440.0),
		"world_size": Vector2(640.0, 440.0),
	},
	{
		"id": "magic_marshes",
		"title": "Болота",
		"full_title": "Волшебные болота — Протоки и гати",
		"arc": 4,
		"map_size": Vector2(640.0, 440.0),
		"world_size": Vector2(640.0, 440.0),
	},
	{
		"id": "human_edge",
		"title": "Опушка",
		"full_title": "Опушка Деревни людей — за Барьером",
		"arc": 1,
		"map_size": Vector2(640.0, 440.0),
		"world_size": Vector2(1440.0, 900.0),
	},
	{
		"id": "snow_peaks",
		"title": "Снежные пики",
		"full_title": "Снежные пики — Зеркальное озеро",
		"arc": 5,
		"map_size": Vector2(640.0, 440.0),
		"world_size": Vector2(640.0, 440.0),
	},
	{
		"id": "dragon_castle",
		"title": "Замок Ларна",
		"full_title": "Замок Дракона Ларна — Каменная твердыня",
		"arc": 6,
		"map_size": Vector2(640.0, 440.0),
		"world_size": Vector2(640.0, 440.0),
	},
	{
		"id": "rose_kingdom",
		"title": "Розовый Замок",
		"full_title": "Северное Королевство Альтаира — Замок из розового камня",
		"arc": 1,
		"map_size": Vector2(640.0, 400.0),
		"world_size": Vector2(640.0, 400.0),
	},
]

const VILLAGE_NEST_LABELS: Dictionary = {
	"royal": "Будущее гнёздышко",
	"kindergarten": "Садик Гнездюха",
	"stump_bakery": "Пекарня в дупле",
	"herbalist": "Гриб-лечебная",
	"post": "Гнездо-почта",
	"pumpkin": "Тыквенный погреб",
	"burrow": "Мшистая нора",
}

const VILLAGE_NEST_OFFSETS: Dictionary = {
	"kindergarten": Vector2(-20.0, -50.0),
	"royal": Vector2(22.0, -24.0),
	"stump_bakery": Vector2(20.0, -24.0),
	"herbalist": Vector2(-12.0, 12.0),
	"post": Vector2(-28.0, 12.0),
	"pumpkin": Vector2(0.0, 12.0),
	"burrow": Vector2(22.0, 12.0),
}

const VILLAGE_LM_LABELS: Dictionary = {
	"altar_puhaltar": "Пухалтарь",
	"stage_teatralnaya": "Театр · Пухраоке",
	"magic_pond_shore": "Волшебный пруд",
	"barrier_edge": "Барьер болот",
	"bramble_hollow": "Терновник",
	"school_class": "Лесной класс",
	"school_house": "Школа Попухово",
	"hot_spring": "Тёплый источник",
	"puhdyuna_sandbox": "Пухдюна",
	"magic_greenhouse": "Оранжерея",
	"salon_puhmuh": "Пухосалон",
	"spirit_wigwam": "Вигвам духов",
	"crystal_shore_gate": "Хрустальная арка",
	"bramble_thicket_gate": "Терновая арка",
	"magic_marshes_gate": "Арка Болот",
	"snow_peaks_gate": "Ледяная арка",
	"dragon_castle_gate": "Проход Ларна",
	"underground_dungeon_gate": "Подземное Попухово",
}

const VILLAGE_LM_OFFSETS: Dictionary = {
	"school_class": Vector2(24.0, -22.0),
	"school_house": Vector2(-18.0, 12.0),
	"altar_puhaltar": Vector2(0.0, 10.0),
	"spirit_wigwam": Vector2(0.0, 10.0),
	"hot_spring": Vector2(0.0, 10.0),
	"magic_marshes_gate": Vector2(-22.0, 10.0),
	"snow_peaks_gate": Vector2(-10.0, 16.0),
	"dragon_castle_gate": Vector2(18.0, 14.0),
	"underground_dungeon_gate": Vector2(0.0, 14.0),
	"barrier_edge": Vector2(10.0, 10.0),
	"stage_teatralnaya": Vector2(-10.0, 10.0),
	"salon_puhmuh": Vector2(-14.0, 12.0),
	"puhdyuna_sandbox": Vector2(12.0, 10.0),
	"magic_greenhouse": Vector2(0.0, 12.0),
	"magic_pond_shore": Vector2(6.0, 12.0),
	"crystal_shore_gate": Vector2(-34.0, -22.0),
	"bramble_thicket_gate": Vector2(-34.0, -24.0),
	"bramble_hollow": Vector2(-18.0, 10.0),
}

const VILLAGE_LM_TP_OVERRIDES: Dictionary = {
	"altar_puhaltar": Vector2(760.0, 204.0),
	"stage_teatralnaya": Vector2(228.0, 646.0),
	"magic_pond_shore": Vector2(1302.0, 608.0),
	"barrier_edge": Vector2(152.0, 456.0),
	"bramble_hollow": Vector2(1456.0, 1002.0),
	"school_class": Vector2(370.0, 224.0),
	"hot_spring": Vector2(1244.0, 246.0),
	"puhdyuna_sandbox": Vector2(216.0, 918.0),
}

const VILLAGE_PORTAL_IDS: Dictionary = {
	"crystal_shore_gate": true,
	"bramble_thicket_gate": true,
	"magic_marshes_gate": true,
	"snow_peaks_gate": true,
	"dragon_castle_gate": true,
	"underground_dungeon_gate": true,
}

static var _village_pins_cache: Array[Dictionary] = []
static var _remote_pins_cache: Dictionary = {}


static func make_spot_key(zone_id: String, spot_id: String) -> String:
	return "%s:%s" % [zone_id, spot_id]


static func get_zone_spec(zone_id: String) -> Dictionary:
	for zspec: Dictionary in ZONE_SPECS:
		if str(zspec["id"]) == zone_id:
			return zspec
	return {}


static func get_zone_title(zone_id: String) -> String:
	var spec: Dictionary = get_zone_spec(zone_id)
	if not spec.is_empty():
		return str(spec.get("title", zone_id))
	return zone_id


static func get_zone_map_size(zone_id: String) -> Vector2:
	var spec: Dictionary = get_zone_spec(zone_id)
	if not spec.is_empty():
		return spec.get("map_size", Vector2(640.0, 440.0)) as Vector2
	return Vector2(640.0, 440.0)


static func get_zone_world_size(zone_id: String) -> Vector2:
	var spec: Dictionary = get_zone_spec(zone_id)
	if not spec.is_empty():
		return spec.get("world_size", Vector2(640.0, 440.0)) as Vector2
	return Vector2(640.0, 440.0)


static func get_zone_pins(zone_id: String) -> Array[Dictionary]:
	if zone_id == "village":
		if _village_pins_cache.is_empty():
			_build_village_pins_cache()
		return _village_pins_cache
	if not _remote_pins_cache.has(zone_id):
		_remote_pins_cache[zone_id] = _build_remote_zone_pins(zone_id)
	var cached: Variant = _remote_pins_cache.get(zone_id, [])
	if cached is Array:
		var out: Array[Dictionary] = []
		for item in (cached as Array):
			if item is Dictionary:
				out.append(item as Dictionary)
		return out
	return []


static func get_pin(zone_id: String, spot_id: String) -> Dictionary:
	if spot_id.is_empty():
		return {}
	for pin: Dictionary in get_zone_pins(zone_id):
		if str(pin.get("id", "")) == spot_id:
			return pin
	return {}


static func _build_village_pins_cache() -> void:
	_village_pins_cache.clear()
	var map_data: Dictionary = {}
	var map_path: String = "res://data/maps/popuhovo_village.json"
	if FileAccess.file_exists(map_path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(map_path))
		if parsed is Dictionary:
			map_data = parsed as Dictionary
	for nd_v in map_data.get("nests", []):
		if not (nd_v is Dictionary):
			continue
		var nd: Dictionary = nd_v as Dictionary
		var nid: String = str(nd.get("id", nd.get("variant", "")))
		var pos := Vector2(float(nd.get("x", 0.0)), float(nd.get("y", 0.0)))
		_village_pins_cache.append({
			"id": nid,
			"label": str(VILLAGE_NEST_LABELS.get(nid, nid)),
			"kind": "nest",
			"pos": pos,
			"world_pos": pos,
			"tp_pos": pos + Vector2(0.0, 22.0),
			"discover_radius": 92.0,
			"fog_radius": 0.145,
			"offset": VILLAGE_NEST_OFFSETS.get(nid, Vector2(0.0, 10.0)) as Vector2,
		})
	for lm_v in map_data.get("landmarks", []):
		if not (lm_v is Dictionary):
			continue
		var lm: Dictionary = lm_v as Dictionary
		var lid: String = str(lm.get("id", ""))
		var pos := Vector2(float(lm.get("x", 0.0)), float(lm.get("y", 0.0)))
		var tp_pos: Vector2 = pos + Vector2(0.0, 26.0)
		if lm.has("return_dx") or lm.has("return_dy"):
			tp_pos = pos + Vector2(float(lm.get("return_dx", 0.0)), float(lm.get("return_dy", 0.0)))
		elif VILLAGE_LM_TP_OVERRIDES.has(lid):
			tp_pos = VILLAGE_LM_TP_OVERRIDES[lid] as Vector2
		_village_pins_cache.append({
			"id": lid,
			"label": str(VILLAGE_LM_LABELS.get(lid, lid)),
			"kind": "portal" if VILLAGE_PORTAL_IDS.has(lid) else "landmark",
			"pos": pos,
			"world_pos": pos,
			"tp_pos": tp_pos,
			"discover_radius": 92.0,
			"fog_radius": 0.145,
			"offset": VILLAGE_LM_OFFSETS.get(lid, Vector2(0.0, 10.0)) as Vector2,
		})


static func _make_remote_pin(
	id: String,
	label: String,
	kind: String,
	pos: Vector2,
	world_pos: Vector2,
	tp_pos: Vector2,
	offset: Vector2,
	discover_radius: float = 82.0,
	fog_radius: float = 0.22
) -> Dictionary:
	return {
		"id": id,
		"label": label,
		"kind": kind,
		"pos": pos,
		"world_pos": world_pos,
		"tp_pos": tp_pos,
		"discover_radius": discover_radius,
		"fog_radius": fog_radius,
		"offset": offset,
	}


static func _build_remote_zone_pins(zone_id: String) -> Array[Dictionary]:
	var pins: Array[Dictionary] = []
	match zone_id:
		"crystal_shore":
			pins = [
				_make_remote_pin("travel_arch", "Арка в Попухово", "portal", Vector2(70, 229), Vector2(72, 238), Vector2(118, 238), Vector2(22, 14)),
				_make_remote_pin("wash_tub", "Купель у берега", "landmark", Vector2(200, 136), Vector2(214, 138), Vector2(214, 170), Vector2(0, -14)),
				_make_remote_pin("crystals", "Поющие кристаллы", "landmark", Vector2(358, 141), Vector2(318, 134), Vector2(318, 168), Vector2(0, -16)),
				_make_remote_pin("pier", "Причал Мятного попуха", "nest", Vector2(422, 229), Vector2(404, 236), Vector2(384, 236), Vector2(0, -14)),
				_make_remote_pin("campfire", "Костерок у ягод", "landmark", Vector2(326, 330), Vector2(326, 330), Vector2(326, 356), Vector2(0, 14)),
				_make_remote_pin("islet", "Хрустальные островки", "landmark", Vector2(538, 79), Vector2(460, 100), Vector2(388, 120), Vector2(-24, 14), 145.0),
			]
		"sea_grotto":
			pins = [
				_make_remote_pin("travel_arch", "Всплыть на берег", "portal", Vector2(76, 224), Vector2(76, 224), Vector2(118, 224), Vector2(28, 16)),
				_make_remote_pin("pearl_shrine", "Перламутровая Раковина", "landmark", Vector2(320, 126), Vector2(320, 126), Vector2(320, 158), Vector2(0, -16)),
				_make_remote_pin("east_cove", "Бухта Ракушечных попушков", "nest", Vector2(536, 232), Vector2(536, 232), Vector2(504, 232), Vector2(-34, 16)),
			]
		"bramble_thicket":
			pins = [
				_make_remote_pin("travel_arch", "Арка в Попухово", "portal", Vector2(70, 246), Vector2(72, 238), Vector2(118, 238), Vector2(22, 14)),
				_make_remote_pin("wash_tub", "Лесная купель", "landmark", Vector2(166, 167), Vector2(168, 134), Vector2(168, 166), Vector2(0, -14)),
				_make_remote_pin("shrine", "Святилище колокольчика", "landmark", Vector2(275, 123), Vector2(258, 128), Vector2(258, 160), Vector2(0, -15)),
				_make_remote_pin("campfire", "Костерок Шишечного", "landmark", Vector2(262, 334), Vector2(262, 334), Vector2(262, 360), Vector2(0, 14)),
				_make_remote_pin("bridge", "Мостик Ягодного попуха", "nest", Vector2(365, 246), Vector2(342, 238), Vector2(320, 238), Vector2(0, -14)),
				_make_remote_pin("grove", "Ягодная рощица", "landmark", Vector2(499, 176), Vector2(499, 176), Vector2(499, 204), Vector2(-14, -14)),
				_make_remote_pin("moss", "Мшистый сон Сонного", "landmark", Vector2(550, 321), Vector2(550, 321), Vector2(526, 321), Vector2(-24, 14)),
			]
		"magic_marshes":
			pins = [
				_make_remote_pin("travel_arch", "Арка в Попухово", "portal", Vector2(96, 220), Vector2(68, 232), Vector2(114, 232), Vector2(22, 14)),
				_make_remote_pin("wash_tub", "Тёплая купель", "landmark", Vector2(179, 321), Vector2(168, 286), Vector2(168, 316), Vector2(0, 14)),
				_make_remote_pin("campfire", "Костерок на кочке", "landmark", Vector2(275, 216), Vector2(275, 216), Vector2(275, 246), Vector2(0, -15)),
				_make_remote_pin("boardwalk", "Гать через протоку", "landmark", Vector2(390, 251), Vector2(340, 232), Vector2(324, 232), Vector2(0, 14)),
				_make_remote_pin("swamp_hut", "Избушка Хозяина Болот", "nest", Vector2(278, 156), Vector2(288, 192), Vector2(288, 222), Vector2(0, -16)),
				_make_remote_pin("keeper", "Хранитель болот", "nest", Vector2(476, 272), Vector2(476, 272), Vector2(476, 300), Vector2(-10, 16)),
				_make_remote_pin("shrine", "Сердце Ивы", "landmark", Vector2(524, 224), Vector2(524, 224), Vector2(504, 252), Vector2(-14, -16)),
			]
		"snow_peaks":
			pins = [
				_make_remote_pin("travel_arch", "Ледяная арка в Попухово", "portal", Vector2(77, 211), Vector2(68, 228), Vector2(114, 228), Vector2(26, 14)),
				_make_remote_pin("wash_tub", "Снежная купель", "landmark", Vector2(160, 141), Vector2(154, 140), Vector2(154, 170), Vector2(0, -15)),
				_make_remote_pin("crystals", "Полянка Сияющей Снежинки", "nest", Vector2(282, 167), Vector2(282, 167), Vector2(282, 198), Vector2(18, 16)),
				_make_remote_pin("hearth", "Кедровый домик и очаг", "nest", Vector2(198, 308), Vector2(176, 322), Vector2(176, 350), Vector2(0, 14)),
				_make_remote_pin("bridge", "Мост через Зеркальное озеро", "landmark", Vector2(371, 242), Vector2(371, 224), Vector2(352, 224), Vector2(0, 14)),
				_make_remote_pin("beacon", "Маяк Северного сияния", "landmark", Vector2(552, 180), Vector2(556, 224), Vector2(520, 224), Vector2(-38, 18)),
			]
		"dragon_castle":
			pins = [
				_make_remote_pin("travel_arch", "Проход Ларна в Попухово", "portal", Vector2(96, 224), Vector2(70, 266), Vector2(118, 266), Vector2(26, 16)),
				_make_remote_pin("hearth", "Камин и книги Ларна", "nest", Vector2(246, 174), Vector2(238, 174), Vector2(238, 212), Vector2(0, -16)),
				_make_remote_pin("vanity", "Пуховка и варенье", "landmark", Vector2(204, 342), Vector2(190, 344), Vector2(190, 368), Vector2(0, 16)),
				_make_remote_pin("table", "Пироги и Трепухокос", "landmark", Vector2(362, 312), Vector2(368, 330), Vector2(368, 356), Vector2(0, 16)),
				_make_remote_pin("mirror", "Зеркальце связи Оци", "landmark", Vector2(442, 228), Vector2(414, 214), Vector2(414, 248), Vector2(-12, -16)),
				_make_remote_pin("frost", "Кристалл холода (балкон)", "landmark", Vector2(560, 212), Vector2(534, 268), Vector2(502, 268), Vector2(-34, 16)),
			]
		"human_edge":
			pins = [
				_make_remote_pin("travel_arch", "Проход через Барьер в Попухово", "portal", Vector2(76, 224), Vector2(128, 456), Vector2(214, 462), Vector2(46, 16), 150.0, 0.22),
				_make_remote_pin("magpie_oak", "Дуб Сороки-модницы", "nest", Vector2(214, 134), Vector2(680, 246), Vector2(680, 286), Vector2(0, -16), 150.0, 0.22),
				_make_remote_pin("puhpuh_bush", "Куст Древнего Пух-пуха", "landmark", Vector2(332, 246), Vector2(664, 648), Vector2(664, 686), Vector2(0, 16), 150.0, 0.22),
				_make_remote_pin("cheese_trap", "Полянка сырной ловушки", "landmark", Vector2(424, 326), Vector2(1072, 250), Vector2(1072, 288), Vector2(0, 14), 150.0, 0.22),
				_make_remote_pin("human_fence", "Забор Деревни людей", "landmark", Vector2(548, 210), Vector2(1190, 468), Vector2(1152, 468), Vector2(-34, -16), 150.0, 0.22),
			]
		"rose_kingdom":
			pins = [
				_make_remote_pin("travel_arch", "Южная арка в Попухово", "portal", Vector2(320, 368), Vector2(320, 314), Vector2(320, 278), Vector2(0, -18)),
				_make_remote_pin("altair", "Принц Альтаир", "nest", Vector2(320, 146), Vector2(320, 146), Vector2(320, 186), Vector2(0, -18)),
				_make_remote_pin("memory_crystal", "Кристалл памяти Снежинки", "landmark", Vector2(136, 212), Vector2(149, 224), Vector2(182, 224), Vector2(18, 16)),
				_make_remote_pin("crown_altar", "Алтарь Ледяной Короны", "landmark", Vector2(504, 212), Vector2(491, 226), Vector2(458, 226), Vector2(-18, 16)),
			]
		"underground_dungeon":
			pins = [
				_make_remote_pin("travel_arch", "Выход на поверхность", "portal", Vector2(480, 134), Vector2(480, 134), Vector2(480, 198), Vector2(32, -24), 110.0, 0.22),
				_make_remote_pin("hall_center", "Зал «Нового муха» · Земляной", "nest", Vector2(440, 188), Vector2(440, 188), Vector2(440, 218), Vector2(0, 12), 110.0, 0.22),
				_make_remote_pin("cool_cellar", "Прохладная кладовая", "landmark", Vector2(160, 175), Vector2(148, 175), Vector2(160, 210), Vector2(12, 12), 110.0, 0.22),
				_make_remote_pin("thermal_baths", "Подземные баньки", "landmark", Vector2(760, 180), Vector2(742, 168), Vector2(742, 208), Vector2(-12, 12), 110.0, 0.22),
				_make_remote_pin("mole_grotto", "Грибной грот и Кротики", "nest", Vector2(170, 480), Vector2(140, 476), Vector2(176, 480), Vector2(16, -24), 110.0, 0.22),
				_make_remote_pin("root_sanctuary", "Корневое Святилище Древних", "landmark", Vector2(786, 494), Vector2(786, 494), Vector2(786, 524), Vector2(-26, -24), 110.0, 0.22),
			]
	return pins
