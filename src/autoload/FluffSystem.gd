extends Node

## Tracks fluffiness <-> Trepuh state, core Popushok needs (hunger/groom/cleanliness),
## 3-fruits rule, inventory, and balanced Golden Crown progression.

const TREPUH_THRESHOLD := 35
const CRITICAL_TREPUH_THRESHOLD := 10
const NEED_LOW_THRESHOLD := 25
const SLEEP_MIN_HUNGER: float = 35.0
const GOLD_CROWN_THRESHOLD := 100
const FLIGHT_CROWN_THRESHOLD := 20
const CROWN_XP_PER_RANK: float = 420.0
const DAILY_REPEATABLE_CROWN_XP_CAP: float = 6.0
const YARD_DECOR_LIMIT: int = 48
const STORY_BERRY_GOAL := 3
const WILD_TREPUH_SPECIES: Array[String] = [
	"bramble_trepuh", "plum_trepuh", "pine_trepuh", "grove_trepuh", "sleepy_trepuh",
	"bog_trepuh", "bog_berry_trepuh",
]
const CARE_ITEMS: Array[String] = ["silk_shampoo", "mint_balm", "fluff_comb"]
const YARD_DECOR_CATALOG: Array[Dictionary] = [
	{
		"id": "yard_bench",
		"name": "Деревянная скамеечка",
		"sprite": "res://assets/original/sandbox/yard_bench.png",
		"prompt_key": "PROMPT_YARD_BENCH",
		"interact_kind": "bench",
		"starter": true,
		"light": false,
		"size": Vector2(44, 38),
	},
	{
		"id": "yard_lantern",
		"name": "Садовый фонарик",
		"sprite": "res://assets/original/sandbox/yard_lantern.png",
		"prompt_key": "",
		"interact_kind": "lantern",
		"starter": true,
		"light": true,
		"size": Vector2(34, 48),
	},
	{
		"id": "yard_flowerbed",
		"name": "Яркая клумба",
		"sprite": "res://assets/original/sandbox/yard_flowerbed.png",
		"prompt_key": "",
		"interact_kind": "flowerbed",
		"starter": true,
		"light": false,
		"size": Vector2(44, 34),
	},
	{
		"id": "yard_mushroom_bounce",
		"name": "Гриб-батут",
		"sprite": "res://assets/original/sandbox/yard_mushroom_bounce.png",
		"prompt_key": "PROMPT_YARD_BOUNCE",
		"interact_kind": "bounce",
		"starter": true,
		"light": false,
		"size": Vector2(42, 40),
	},
	{
		"id": "yard_swing",
		"name": "Садовые качели",
		"sprite": "res://assets/original/sandbox/yard_swing.png",
		"prompt_key": "PROMPT_YARD_SWING",
		"interact_kind": "swing",
		"starter": false,
		"light": false,
		"size": Vector2(52, 48),
	},
	{
		"id": "yard_feeder",
		"name": "Ягодная кормушка",
		"sprite": "res://assets/original/sandbox/yard_feeder.png",
		"prompt_key": "PROMPT_YARD_FEEDER",
		"interact_kind": "feeder",
		"starter": false,
		"light": false,
		"size": Vector2(34, 46),
	},
	{
		"id": "giant_prize_pumpkin",
		"name": "Чемпионская тыква",
		"sprite": "res://assets/original/icons/crop_giant_pumpkin.png",
		"prompt_key": "",
		"interact_kind": "trophy",
		"starter": false,
		"light": false,
		"size": Vector2(34, 34),
	},
	{
		"id": "village_swing",
		"name": "Садовые качели с цветами",
		"sprite": "res://assets/original/yard/decor_village_swing.png",
		"prompt_key": "PROMPT_YARD_SWING",
		"interact_kind": "swing",
		"action": "swing",
		"starter": false,
		"light": false,
		"size": Vector2(72, 72),
	},
	{
		"id": "village_bench",
		"name": "Резная скамейка Попухово",
		"sprite": "res://assets/original/yard/decor_village_bench.png",
		"prompt_key": "PROMPT_YARD_BENCH",
		"interact_kind": "bench",
		"action": "bench",
		"starter": false,
		"light": false,
		"size": Vector2(68, 56),
	},
	{
		"id": "village_fountain",
		"name": "Ягодный фонтанчик",
		"sprite": "res://assets/original/yard/decor_village_fountain.png",
		"prompt_key": "PROMPT_YARD_FOUNTAIN",
		"interact_kind": "fountain",
		"action": "fountain",
		"starter": false,
		"light": false,
		"size": Vector2(68, 68),
	},
	{
		"id": "village_arch",
		"name": "Цветочная садовая арка",
		"sprite": "res://assets/original/yard/decor_village_arch.png",
		"prompt_key": "PROMPT_YARD_ARCH",
		"interact_kind": "arch",
		"action": "arch",
		"starter": false,
		"light": true,
		"size": Vector2(80, 76),
	},
	{
		"id": "village_statue",
		"name": "Статуэтка Золотого Попуха",
		"sprite": "res://assets/original/yard/decor_village_statue.png",
		"prompt_key": "PROMPT_YARD_STATUE",
		"interact_kind": "statue",
		"action": "statue",
		"starter": false,
		"light": true,
		"size": Vector2(56, 68),
	},
]
const HYBRID_RULES: Array[Dictionary] = [
	{"a": "strawberry", "b": "frost_cranberry", "result": "ice_strawberry"},
	{"a": "mint", "b": "pea", "result": "moon_clover"},
	{"a": "cloudberry", "b": "strawberry", "result": "golden_honeyberry"},
	{"a": "blueberry", "b": "mint", "result": "twilight_berry"},
]
const GARDEN_NEIGHBORS: Array = [[1, 2], [0, 3], [0, 3], [1, 2]]
const NEST_FURNITURE_CATALOG: Array[Dictionary] = [
	{
		"id": "furn_plush_rug",
		"name": "Звёздный коврик",
		"sprite": "res://assets/original/interior/furn_plush_rug.png",
		"is_rug": true,
		"light": false,
		"interact_kind": "rug",
		"size": Vector2(60, 34),
	},
	{
		"id": "furn_tea_table",
		"name": "Чайный столик",
		"sprite": "res://assets/original/interior/furn_tea_table.png",
		"is_rug": false,
		"light": false,
		"interact_kind": "tea_table",
		"size": Vector2(44, 38),
	},
	{
		"id": "furn_bookshelf",
		"name": "Сказочный стеллаж",
		"sprite": "res://assets/original/interior/furn_bookshelf.png",
		"is_rug": false,
		"light": false,
		"interact_kind": "bookshelf",
		"size": Vector2(31, 48),
	},
	{
		"id": "furn_armchair",
		"name": "Мягкое креслице",
		"sprite": "res://assets/original/interior/furn_armchair.png",
		"is_rug": false,
		"light": false,
		"interact_kind": "armchair",
		"size": Vector2(35, 42),
	},
	{
		"id": "furn_floor_lamp",
		"name": "Грибной торшер",
		"sprite": "res://assets/original/interior/furn_floor_lamp.png",
		"is_rug": false,
		"light": true,
		"interact_kind": "lamp",
		"size": Vector2(24, 52),
	},
	{
		"id": "furn_potted_fern",
		"name": "Кадка с папоротником",
		"sprite": "res://assets/original/interior/furn_potted_fern.png",
		"is_rug": false,
		"light": false,
		"interact_kind": "fern",
		"size": Vector2(35, 38),
	},
	{
		"id": "furn_cat_cushion",
		"name": "Королевская подушка",
		"sprite": "res://assets/original/interior/furn_cat_cushion.png",
		"is_rug": false,
		"light": false,
		"interact_kind": "cushion",
		"size": Vector2(42, 27),
	},
	{
		"id": "furn_music_box",
		"name": "Музыкальная шкатулка",
		"sprite": "res://assets/original/interior/furn_music_box.png",
		"is_rug": false,
		"light": true,
		"interact_kind": "music_box",
		"size": Vector2(28, 42),
	},
]
const NEST_THEMES: Array[Dictionary] = [
	{
		"id": "classic_oak",
		"name": "Медовый дуб",
		"desc": "Тёплый классический уют родного Королевского гнёздышка.",
		"wall_tint": Color(1.0, 1.0, 1.0, 1.0),
		"rug_tint": Color(1.0, 1.0, 1.0, 1.0),
		"swatch": Color("#d69a5c"),
	},
	{
		"id": "starlight_loft",
		"name": "Звёздная полночь",
		"desc": "Мягкий фиалково-индиговый полумрак и сияние северного неба.",
		"wall_tint": Color(0.84, 0.86, 1.08, 1.0),
		"rug_tint": Color(0.86, 0.88, 1.12, 1.0),
		"swatch": Color("#6d77c4"),
	},
	{
		"id": "botanical_bloom",
		"name": "Солнечная оранжерея",
		"desc": "Светлые мятно-травяные стены и весенний аромат мяты и клевера.",
		"wall_tint": Color(0.92, 1.06, 0.92, 1.0),
		"rug_tint": Color(0.92, 1.08, 0.90, 1.0),
		"swatch": Color("#76b879"),
	},
	{
		"id": "dragon_velvet",
		"name": "Замковый бархат",
		"desc": "Благородные багряно-золотые тона в честь замка Ларна и Оци.",
		"wall_tint": Color(1.08, 0.90, 0.92, 1.0),
		"rug_tint": Color(1.12, 0.86, 0.88, 1.0),
		"swatch": Color("#b34556"),
	},
]
const WATER_TREASURES: Array[Dictionary] = [
	{
		"id": "wt_dew_carp",
		"name": "Росистый карпик",
		"spot": "pond",
		"spot_name": "Волшебный пруд",
		"rarity": "обычный",
		"desc": "Маленький изумрудный карп с капелькой утренней росы на лбу. Любит греться у кувшинок.",
		"lore_note": "Ты угостил карпика сладкой ягодкой и отпустил его обратно в пруд — в благодарность он подарил сияющую чешуйку!",
		"icon": "res://assets/original/icons/wt_dew_carp.png",
		"fluff_bonus": 8,
		"weight": 38,
	},
	{
		"id": "wt_lily_frog",
		"name": "Лягушонок-цветок",
		"spot": "pond",
		"spot_name": "Волшебный пруд",
		"rarity": "обычный",
		"desc": "Крошечный пушистый лягушонок в розовом венке из кувшинки. Тихо мурлычет на закате.",
		"lore_note": "Лягушонок с радостью принял угощение, поправил веночек из кувшинки и уплыл играть, квакнув тебе на удачу!",
		"icon": "res://assets/original/icons/wt_lily_frog.png",
		"fluff_bonus": 10,
		"weight": 32,
	},
	{
		"id": "wt_moss_bottle",
		"name": "Бутылочка с посланием",
		"spot": "pond",
		"spot_name": "Волшебный пруд",
		"rarity": "редкий",
		"desc": "Запечатанная мхом бутылочка со старым стихотворением от Хранителя болот и щепоткой мяты.",
		"lore_note": "Внутри записка: «Кто ищет тишину у воды — найдёт самый мягкий пух на свете».",
		"icon": "res://assets/original/icons/wt_moss_bottle.png",
		"fluff_bonus": 12,
		"weight": 20,
	},
	{
		"id": "wt_moon_lotus",
		"name": "Лунный лотос",
		"spot": "pond",
		"spot_name": "Волшебный пруд",
		"rarity": "легендарный",
		"desc": "Нежный светящийся лотос, который раскрывается, когда рядом поёт счастливый попушочек.",
		"lore_note": "Лотос озарил берег мягким лунным сиянием — редчайшая находка Волшебного пруда!",
		"icon": "res://assets/original/icons/wt_moon_lotus.png",
		"fluff_bonus": 15,
		"weight": 10,
	},
	{
		"id": "wt_crystal_fish",
		"name": "Хрустальная рыбка",
		"spot": "shore",
		"spot_name": "Хрустальный берег",
		"rarity": "обычный",
		"desc": "Прозрачная голубая рыбка с переливающимся хвостиком — символ чистых хрустальных вод.",
		"lore_note": "Хрустальная рыбка попробовала твоё угощение, звякнула словно колокольчик и нырнула обратно в лазурную волну!",
		"icon": "res://assets/original/icons/wt_crystal_fish.png",
		"fluff_bonus": 8,
		"weight": 38,
	},
	{
		"id": "wt_pearl_shell",
		"name": "Жемчужная ракушка",
		"spot": "shore",
		"spot_name": "Хрустальный берег",
		"rarity": "обычный",
		"desc": "Перламутровая ракушка с тёплой розовой жемчужиной; если приложить к ушку, слышно прибой.",
		"lore_note": "Ракушка мягко приоткрылась и подарила тебе тёплую розовую жемчужинку — из неё слышна колыбельная северных волн.",
		"icon": "res://assets/original/icons/wt_pearl_shell.png",
		"fluff_bonus": 10,
		"weight": 32,
	},
	{
		"id": "wt_star_seahorse",
		"name": "Звёздный конёк",
		"spot": "shore",
		"spot_name": "Хрустальный берег",
		"rarity": "редкий",
		"desc": "Золотистый морской конёк с искристым гребешком, приплывающий к пирсу в ясные дни.",
		"lore_note": "Конёк угостился ягодкой, поклонился твоей короне и уплыл в глубину, осыпав воду золотой звёздной пыльцой!",
		"icon": "res://assets/original/icons/wt_star_seahorse.png",
		"fluff_bonus": 12,
		"weight": 20,
	},
	{
		"id": "wt_aurora_amber",
		"name": "Янтарь Сияния",
		"spot": "shore",
		"spot_name": "Хрустальный берег",
		"rarity": "легендарный",
		"desc": "Редкий кусочек северного янтаря с застывшим лучиком сияния — Ларн говорит, ему тысячи лет!",
		"lore_note": "В глубине янтаря мерцает крошечная радуга — легендарное сокровище Хрустального берега!",
		"icon": "res://assets/original/icons/wt_aurora_amber.png",
		"fluff_bonus": 15,
		"weight": 10,
	},
]
const DAILY_EVENTS: Dictionary = {
	"berry_boom": {
		"id": "berry_boom",
		"title": "Ягодный бум!",
		"desc": "Урожай на грядках в Оранжерее даёт ×2 плодов весь день!",
		"short_tag": "×2 урожай",
	},
	"pie_day": {
		"id": "pie_day",
		"title": "День румяных пирогов",
		"desc": "Готовка и выпечка дарят дополнительную порцию и +1 пуговку!",
		"short_tag": "+1 порция и пуговка",
	},
	"star_shimmer": {
		"id": "star_shimmer",
		"title": "Звёздный блеск",
		"desc": "Повышенный шанс получить Отборные (★★) и Сияющие (★★★) находки!",
		"short_tag": "Шанс ★★/★★★",
	},
	"deep_spores": {
		"id": "deep_spores",
		"title": "Споры Глубин",
		"desc": "В Бесконечных Корневых Норах сундуки дарят больше пуговок и самоцветов!",
		"short_tag": "+клады в Норах",
	},
	"shustrik_sale": {
		"id": "shustrik_sale",
		"title": "Ярмарка у Шустрика",
		"desc": "У Шустрика-Менялы свежие сезонные диковинки и бонус пуговки!",
		"short_tag": "+1 пуговка за обмен",
	},
	"cozy_tea": {
		"id": "cozy_tea",
		"title": "День тёплого чаепития",
		"desc": "Дружеские подарки и визиты в гнездо приносят +1 бонусное ♥!",
		"short_tag": "+1 ♥ к подаркам",
	},
}
const DAILY_ORDER_VILLAGERS: Array[String] = [
	"gnezdyuh", "strawberry_popuh", "fire_popuh", "snezhik", "blueberry_popuh",
	"mint_popuh", "larn", "otsi", "earth_popuh", "midnight_popuh", "gribunchik", "swamp_master",
]
const DAILY_ORDER_SPEAKER_FALLBACKS: Dictionary = {
	"gnezdyuh": "Гнездюх",
	"strawberry_popuh": "Клубничная попушечка",
	"fire_popuh": "Огонёчек",
	"snezhik": "Снежинка",
	"blueberry_popuh": "Черничный попух",
	"mint_popuh": "Мятный попушок",
	"larn": "Дракон Ларн",
	"otsi": "Оци",
	"earth_popuh": "Земляной попух",
	"midnight_popuh": "Полуночный попух",
	"gribunchik": "Грибунчик",
	"swamp_master": "Хозяин Болот",
}
const DAILY_ORDER_TEMPLATES: Array[Dictionary] = [
	{"tier": 0, "item_id": "strawberry", "required": 3, "reward_buttons": 2, "reward_crown": 1, "title": "Спелая клубничка к полднику"},
	{"tier": 0, "item_id": "blueberry", "required": 3, "reward_buttons": 2, "reward_crown": 1, "title": "Горсть черники для чернил и чая"},
	{"tier": 0, "item_id": "cloudberry", "required": 2, "reward_buttons": 2, "reward_crown": 1, "title": "Янтарная морошка для варенья"},
	{"tier": 0, "item_id": "hazelnut", "required": 2, "reward_buttons": 2, "reward_crown": 1, "title": "Лесные орешки на перекус"},
	{"tier": 0, "item_id": "mint", "required": 2, "reward_buttons": 2, "reward_crown": 1, "title": "Душистая мята для тёплого чая"},
	{"tier": 0, "item_id": "pea", "required": 3, "reward_buttons": 2, "reward_crown": 1, "title": "Хрустящий горошек для животиков"},
	{"tier": 1, "item_id": "bog_mushroom", "required": 2, "reward_buttons": 3, "reward_crown": 2, "title": "Болотные грибочки для бульона"},
	{"tier": 1, "item_id": "glow_rain_shroom", "required": 1, "reward_buttons": 3, "reward_crown": 2, "title": "Светящийся дождевик на удачу"},
	{"tier": 1, "item_id": "chanterelle_shroom", "required": 2, "reward_buttons": 3, "reward_crown": 2, "title": "Золотые лисички к ужину"},
	{"tier": 1, "item_id": "deep_medicinal_root", "required": 1, "reward_buttons": 3, "reward_crown": 2, "title": "Целебный корешок из глубин"},
	{"tier": 1, "item_id": "amethyst_gem", "required": 1, "reward_buttons": 3, "reward_crown": 2, "title": "Лиловый аметист в шкатулку"},
	{"tier": 1, "item_id": "rock_crystal", "required": 1, "reward_buttons": 3, "reward_crown": 2, "title": "Горный хрусталь для фонарика"},
	{"tier": 1, "item_id": "garnet_gem", "required": 1, "reward_buttons": 3, "reward_crown": 2, "title": "Тёплый гранат для согрева лапок"},
	{"tier": 2, "item_id": "mushroom_pie", "required": 1, "reward_buttons": 4, "reward_crown": 2, "title": "Румяный грибной пирог к столу"},
	{"tier": 2, "item_id": "strawberry_cake", "required": 1, "reward_buttons": 4, "reward_crown": 2, "title": "Клубничный торт на чаепитие"},
	{"tier": 2, "item_id": "maslenitsa_blini", "required": 1, "reward_buttons": 4, "reward_crown": 2, "title": "Стопка румяных блинчиков"},
	{"tier": 2, "item_id": "holiday_honey", "required": 1, "reward_buttons": 4, "reward_crown": 2, "title": "Баночка праздничного мёда"},
	{"tier": 2, "item_id": "aurora_tea", "required": 1, "reward_buttons": 4, "reward_crown": 2, "title": "Чашка чая Северного сияния"},
	{"tier": 2, "item_id": "river_pearl", "required": 1, "reward_buttons": 4, "reward_crown": 2, "title": "Переливчатая речная жемчужина"},
]
const BABY_NAMES: Array[String] = [
	"Пушинка", "Звёздочка", "Клубничка", "Снежок", "Янтарик", "Мятлик",
	"Искорка", "Росинка", "Зефирка", "Персик", "Облачко", "Лютик",
	"Черничка", "Огонёк", "Карамелька", "Брусничка", "Светлячок", "Пушочек",
]
const BABY_PALETTES: Array[Dictionary] = [
	{"id": "strawberry_cream", "label": "Клубничный крем", "tint_hex": "#ffb7c8", "accent_hex": "#e85d82"},
	{"id": "mint_dew", "label": "Мятная роса", "tint_hex": "#b7f0d4", "accent_hex": "#4aa87c"},
	{"id": "starlight_lilac", "label": "Звёздная сирень", "tint_hex": "#d4c2ff", "accent_hex": "#7f63cc"},
	{"id": "honey_apricot", "label": "Медовый персик", "tint_hex": "#ffd39b", "accent_hex": "#e0863a"},
	{"id": "snow_sky", "label": "Северный снежок", "tint_hex": "#d8f0ff", "accent_hex": "#58a4d8"},
	{"id": "blueberry_velvet", "label": "Черничный бархат", "tint_hex": "#a8b8f8", "accent_hex": "#4c5ec2"},
	{"id": "buttercup_gold", "label": "Лютиковое золото", "tint_hex": "#fff0a6", "accent_hex": "#d69c24"},
	{"id": "cocoa_cloud", "label": "Тёплый какао", "tint_hex": "#dfc0a4", "accent_hex": "#8c5c3c"},
]
const BABY_TRAITS: Array[String] = [
	"Любит ловить снежинки",
	"Обожает ягодные пироги",
	"Спит на горке камешков",
	"Тихо пищит колыбельные",
	"Мечтает о звёздном небе",
	"Коллекционирует пуговки",
	"Дружит с кротиками",
	"Прыгает на грибах-батутах",
]
const NEST_GUEST_POOL: Array[String] = [
	"gnezdyuh", "strawberry_popuh", "snezhik", "fire_popuh", "blueberry_popuh",
	"mint_popuh", "earth_popuh", "midnight_popuh", "larn", "otsi",
]
const NEST_GUEST_TREATS: Array[String] = [
	"strawberry_cake", "holiday_honey", "aurora_tea", "mushroom_pie", "river_pearl",
]
const PUHPIX_CLUE_IDS: Array[String] = [
	"clue_footprints", "clue_berry_basket", "clue_bush_fluff", "clue_wigwam_note",
]
const BARRIER_WITNESS_FLAGS: Array[String] = [
	"witness_suetun_done",
	"witness_rain_done",
	"witness_bramble_done",
	"witness_marsh_done",
	"witness_aurora_done",
]
const FASHION_THEMES: Array[Dictionary] = [
	{
		"id": "berry_glamuh",
		"title": "Ягодный гламух",
		"desc": "Сочные ягодные акценты, цветочные штрихи и самый искристый пух для первой полосы!",
		"headline": "Сенсация номера: «Ягодный гламух» покорил всех модников Попухово!",
	},
	{
		"id": "winter_cozy",
		"title": "Зимний уют и варюжки",
		"desc": "Тёплые варюжки, мягкий шарфик и румянец Снежиков — главный тренд прохладного дня!",
		"headline": "Хит обложки: тёплые варюжки и уютный пух согрели весь выпуск!",
	},
	{
		"id": "royal_ball",
		"title": "Королевский приём",
		"desc": "Благородные ленты, золотое сияние короны и сказочная осанка Замка Ларна и Оци!",
		"headline": "Королевский приём: золотой стиль на обложке Журнала мод!",
	},
	{
		"id": "detective_chic",
		"title": "Сыщик Пух-Пикса",
		"desc": "Загадочный взгляд, аккуратный пух и готовность раскрыть любую тайну деревни!",
		"headline": "Стиль сыщика Пух-Пикса: элегантность и зоркий взгляд на главной странице!",
	},
]
const HUMAN_ALTAR_NOTES: Array[String] = [
	"Записка из соседней деревни: «Оставили у алтаря звонкий колокольчик и горсть ягод. Пусть маленькие лесные хранители не знают бед!»",
	"Записка от девочки Ани: «Я слышала на опушке нежное „Пиии-мух!“ и повязала цветную ленточку на ветку. Спасибо за добрый ветер!»",
	"Записка старого мельника: «Утром на крыльце снова заметили крошечные крылатые следы — к хорошему урожаю. Примите наш скромный дар!»",
	"Записка деревенского звонаря: «Этот колокольчик звенит так тихо и светло, будто смеются пушистые зверьки. Пусть бережёт вашу полянку!»",
	"Записка от всей соседней деревни: «Мы храним тишину у лесной тропы и уважаем ваш Барьер. Тепла, ягод и мира вам, лесные друзья!»",
]

var fluffiness: int = 85
var fruit_streak: int = 0
var _fruit_digest_timer: float = 0.0
var crown_progress: int = 0
var crown_xp: float = 0.0
var _crown_daily_xp_key: String = ""
var _crown_daily_xp_earned: float = 0.0
var hunger: float = 85.0
var groom: float = 85.0
var cleanliness: float = 90.0
var energy: float = 95.0
var inventory: Dictionary = {}  # item_id -> count
var washed_npcs: Array[String] = []
var awarded_crown_milestones: Array[String] = []
var well_rested_timer: float = 0.0
var flight_unlocked: bool = true
var intro_seen: bool = false
var story_stage: int = 0  # 0=leave_nursery, 1=gather_berries, 2=find_snezhinka, 3=escort_snezhinka, 4=snezhinka_at_gnezdyuh
var story_arc: int = 1  # 1=tutorial, 2=crystal_shore, 3=bramble_thicket, 4=magic_marshes, 5=snow_peaks, 6=dragon_castle, 7=all_complete
var completed_arcs: Array[int] = []
var arc_flags: Dictionary = {}
var seen_cutscenes: Array[String] = []
var poetry_quest_stage: int = 0  # 0=none, 1=asked_by_blueberry, 2=got_poem_from_strawberry, 3=healer_confessed, 4=strawberry_forgave, 5=complete
var poetry_clues: Array[String] = []
var healer_washed: bool = false
var snowflake_quest_stage: int = 0  # 0=none, 1=stolen_seek_bramble, 2=recovered_return_to_snezhinka, 3=complete
var story_berries_gathered: int = 0
var trepuh_leading_to_bath: bool = false
var crafted_recipes: Array[String] = []
var hotbar_pinned: Array[String] = ["", "", "", "", "", ""]
var total_foraged: int = 0
var villager_hearts: Dictionary = {}
var discovered_favorites: Dictionary = {}
var active_order_ids: Array[String] = []
var completed_orders_count: int = 0
var order_cursor: int = 0
var groomed_wild_popushki: Array[String] = []
var unlocked_nest_decor: Array[String] = []
var placed_nest_decor: Array[String] = []
var equipped_wardrobe: Dictionary = {"head": "", "neck": "", "face": "", "paws": "", "aura": ""}
var unlocked_wardrobe: Array[String] = []
var minigame_best_scores: Dictionary = {}
var caught_moths: Array[String] = []
var caught_water_treasures: Array[String] = []
var festival_active: bool = false
var festival_celebrated: bool = false
var garden_plots: Array[Dictionary] = []
var read_letter_ids: Array[String] = []
var claimed_letter_ids: Array[String] = []
var active_companion_id: String = ""
var fire_spring_quest_stage: int = 0  # 0=none, 1=asked_by_fire, 2=warmed_at_spring, 3=complete
var pie_festival_quest_stage: int = 0  # 0=none, 1=asked_by_gnezdyuh, 2=baked_at_bakery, 3=complete
var school_book_quest_stage: int = 0  # 0=none, 1=asked_by_mint, 2=found_at_pond, 3=complete
var discovered_items: Array[String] = []
var unlocked_achievements: Array[String] = []
var photo_album: Array[Dictionary] = []
var photo_count_total: int = 0
var photo_textures: Dictionary = {} # uid/path -> Texture2D (live WebGL2 & desktop snapshot cache)
var wall_photo_entry: Dictionary = {} # Pinned photo displayed in carved wooden frame inside Nest
var personal_story_arcs: Dictionary = {} # arc_id -> {"stage": int, "choices": Array, "completed": bool, "souvenir": String}

# --- Mega-Wave 7: Addictive Gameplay Loops State ---
var day_stats: Dictionary = {
	"berries_gathered": 0,
	"dishes_crafted": 0,
	"fair_served": 0,
	"fair_earned": 0,
	"buttons_earned": 0,
	"hearts_gained": 0,
	"combo_best": 1,
	"museum_donated": 0,
	"adventures_done": 0,
	"treasures_dug": 0,
	"morning_passive_buttons": 0,
}
var morning_fair_best_score: int = 0
var morning_fair_shifts_done: int = 0
var morning_fair_total_served: int = 0
var village_upgrades: Dictionary = {
	"bakery": 1,
	"pond": 1,
	"greenhouse": 1,
	"plaza": 1,
}
var museum_donated: Dictionary = {
	"terrarium": [],
	"aquarium": [],
	"relics": [],
	"trophies": [],
}
var world_adventure_stats: Dictionary = {
	"rings_done": 0,
	"stars_caught": 0,
	"peas_caught": 0,
	"treasures_dug": 0,
}
var companion_flock: Array[String] = []

# --- Mega-Wave 8: Legends & Masters of Popuhandia State ---
var don_train_rides: int = 0
var don_music_boxes: Array[Dictionary] = []
var don_soap_trap_catches: int = 0
var don_watermill_flour: int = 0
var rose_kingdom_stage: int = 0 # 0=arrived, 1=met_altair, 2=memory_crystal, 3=crown_forged, 4=finale_done
var has_ice_crown: bool = false
var wigwam_tea_count: int = 0
var witch_potions_brewed: Array[String] = []
var spirit_blessing_id: String = ""
var spirit_blessing_day: int = -1
var bathhouse_buff_day: int = -1
var bathhouse_visits: int = 0
var mischief_rescues: Dictionary = {"jam_jar": 0, "coffee_chandelier": 0}
var lilac_dates_done: Array[String] = []
var mole_complaints_resolved: int = 0
var krasotun_makeovers: int = 0
var mnemopuh_memories: Array[String] = []

# --- Culinary Workshop & Nest Treat Table State ---
var dish_best_stars: Dictionary = {}
var culinary_tastings: Dictionary = {}
var culinary_total_cooked: int = 0
var culinary_orders_done: int = 0
var culinary_daily_order_idx: int = 0
var custom_cake_spec: Dictionary = {"sponge": "honey", "cream": "strawberry", "topping": "crown", "title": "Королевский ягодный торт"}
var nest_treat_table: Dictionary = {}

# --- Mega-Wave 11: Winter Preserves & Great Pantry State ---
const WINTER_PANTRY_SHELF_GOAL := 4
var winter_pantry_stocks: Dictionary = {
	"jam_jars": 0,
	"dried_nuts": 0,
	"autumn_jelly": 0,
	"potato_shrooms": 0,
	"frost_berries": 0,
	"honey_herbs": 0,
}
var winter_pantry_milestones_claimed: Array[int] = []
var winter_pantry_last_ration_day: int = -1
var winter_pantry_total_canned: int = 0
var discovered_zones: Array[String] = ["village"]
var discovered_map_spots: Array[String] = ["village:kindergarten"]
var met_villagers: Array[String] = ["player_baby", "gnezdyuh"]
var sandbox_all_unlocked: bool = false
var festivals_organized: bool = false
var seen_why_tips: Array[String] = []

const PERSONAL_STORY_ARCS: Array[Dictionary] = [
	{
		"id": "arc_larn_otsi",
		"title": "Ларн и Оци: Тайна Замковой Летописи",
		"subtitle": "Замок Драконов · 3 главы",
		"speakers": ["larn", "otsi"],
		"portrait": "res://assets/original/ui/portrait_larn.png",
		"secondary_portrait": "res://assets/original/ui/portrait_otsi.png",
		"souvenir_id": "souvenir_chronicle_quill",
		"souvenir_name": "Перо ледяной летописи",
		"accent": "#7ab8ff",
		"stages": [
			{
				"title": "Глава I · Пропавшая страница инея",
				"npc_line": "Ларн задумчиво листает хрустальный фолиант: «Из летописи пропала страница о дне, когда мой пасынок Оци впервые спёк брусничный пирог. Поможешь решить, где её искать?»",
				"speaker_name": "Дракон Ларн",
				"choices": [
					{"id": "larn_s1_oven", "label": "Проверить тёплую полку у пекарни Оци", "trait": "warm", "reply": "Оци смеётся и достаёт листок из-под корзинки с корицей: «Я прятал там рецепт глазури, чтобы сделать отчиму сюрприз!»"},
					{"id": "larn_s1_tower", "label": "Подняться на звёздную башню с телескопом", "trait": "wise", "reply": "Ларн находит страницу между звёздными картами: «В ту ночь падали метеоры — и мы впервые заговорили о Попухово»."},
				],
			},
			{
				"title": "Глава II · Мирное чаепитие после интриги",
				"npc_line": "Оци поправляет косичку, хитро щурясь: «Ларн снова спорит, что важнее для замка — тишина библиотек или аромат свежих пирогов! Какой вечер устроим им?»",
				"speaker_name": "Оци",
				"choices": [
					{"id": "larn_s2_pie", "label": "Устроить чтения сказок с горячим ягодным пирогом", "trait": "warm", "reply": "Ларн впервые кладёт закладку рядом с чашкой чая и улыбается: «Признаю, Оци — сказки под запах брусники звучат вдвое теплее»."},
					{"id": "larn_s2_waltz", "label": "Зажечь северные фонари и пригласить их на танец теней", "trait": "playful", "reply": "Оци восторженно подпрыгивает вокруг косички, а Ларн рассыпает в воздухе снежинки-искры: «Настоящая опера наяву!»"},
				],
			},
			{
				"title": "Глава III · Зал воспоминаний",
				"npc_line": "Ларн и Оци вдвоём открывают резную шкатулку: «Малыш, ты вписал лучшую главу в нашу летопись. Какую печать поставим на обложку Зала воспоминаний?»",
				"speaker_name": "Ларн и Оци",
				"choices": [
					{"id": "larn_s3_crest", "label": "Печать Снежинки и Пламени — символ дружбы", "trait": "royal", "reply": "Над залом вспыхивает ледяное и золотое сияние! Тебе вручают Перо ледяной летописи и +4 радужные пуговки!"},
					{"id": "larn_s3_paw", "label": "Отпечаток пушистой лапки в черничных чернилах", "trait": "playful", "reply": "Оци растроганно смеётся, а Ларн бережно скрепляет страницу золотым воском: «Отныне это главная реликвия Замка!»"},
				],
			},
		],
	},
	{
		"id": "arc_swamp_master",
		"title": "Хозяин болот: Кофейный рецепт вечности",
		"subtitle": "Волшебные болота · 3 главы",
		"speakers": ["swamp_master"],
		"portrait": "res://assets/original/ui/portrait_swamp_master.png",
		"secondary_portrait": "",
		"souvenir_id": "souvenir_swamp_mug",
		"souvenir_name": "Мшистая кружка вечности",
		"accent": "#6fd49a",
		"stages": [
			{
				"title": "Глава I · Зёрна болотной мяты",
				"npc_line": "Хозяин болот помешивает дымящуюся турку: «Семьсот лет варю утренний эспрессо, а секретная нотка всё ускользает! Что добавим в первую пробу?»",
				"speaker_name": "Хозяин болот",
				"choices": [
					{"id": "swamp_s1_cloudberry", "label": "Каплю золотой морошки с кочки", "trait": "warm", "reply": "«Ого! Аромат пошёл такой, что даже болотные кувшинки раскрылись раньше срока! Держи верный курс, пушистик!»"},
					{"id": "swamp_s1_dew", "label": "Утреннюю росу с листа кувшинки и щепотку мяты", "trait": "wise", "reply": "«Свежо, как северный ветер над трясиной! Кофе заискрился изумрудным огоньком!»"},
				],
			},
			{
				"title": "Глава II · Говорящая мельница",
				"npc_line": "Старая кофейная мельница на крыльце избушки чихнула и умолкла: «Вот беда, крылышко заело! Как будем её чинить, помощник?»",
				"speaker_name": "Хозяин болот",
				"choices": [
					{"id": "swamp_s2_butter", "label": "Смазать ось ореховым маслом и пропеть ей «Мух!»", "trait": "playful", "reply": "Мельница весело заурчала и намолола самую бархатную пудру за столетие! Хозяин болот аплодирует от души!"},
					{"id": "swamp_s2_wing", "label": "Подуть на лопасти пушистыми крылышками", "trait": "kind", "reply": "Лопасти плавно закрутились под тёплым потоком крыльев, и по болоту поплыл уютный звон колокольчиков."},
				],
			},
			{
				"title": "Глава III · Эспрессо под Тёплым куполом",
				"npc_line": "«Готово! Настоящий Кофейный рецепт вечности! Кому нальём первую торжественную чашку?»",
				"speaker_name": "Хозяин болот",
				"choices": [
					{"id": "swamp_s3_village", "label": "Отнести термос Гнездюху и всей деревне Попухово", "trait": "kind", "reply": "«Доброе сердце! Пусть вся деревня просыпается бодрой и пушистой!» Тебе дарят Мшистую кружку вечности и +4 пуговки!"},
					{"id": "swamp_s3_dragon", "label": "Поделить на троих с тобой и драконом Ларном", "trait": "royal", "reply": "«Мудрый союз! Такой напиток сближает даже ледяных драконов и лесных хранителей!»"},
				],
			},
		],
	},
	{
		"id": "arc_strawberry_blueberry",
		"title": "Клубничка и Черничный: Стихи под сиренью",
		"subtitle": "Сиреневая роща · 3 главы",
		"speakers": ["strawberry_popuh", "blueberry_popuh"],
		"portrait": "res://assets/original/ui/portrait_strawberry_popuh.png",
		"secondary_portrait": "res://assets/original/ui/portrait_blueberry_popuh.png",
		"souvenir_id": "souvenir_lilac_wreath",
		"souvenir_name": "Сиреневый венок поэтов",
		"accent": "#f6a5c6",
		"stages": [
			{
				"title": "Глава I · Рифма к слову «пушок»",
				"npc_line": "Черничный смущённо теребит шарфик: «Я сочиняю стихотворение для Клубнички, но застрял на главной строчке! Какую рифму посоветуешь?»",
				"speaker_name": "Черничный попух",
				"choices": [
					{"id": "sb_s1_sweet", "label": "«Твой розовый пушок — как ягодный лучик в облаках»", "trait": "warm", "reply": "У Черничного загорелись глаза: «Как нежно! Клубничка точно засияет улыбкой!»"},
					{"id": "sb_s1_funny", "label": "«Пушистый твой бантик затмил даже лунный пирожок!»", "trait": "playful", "reply": "Черничный прыснул со смеху: «Она обожает смешные стихи — это точно растопит её сердечко!»"},
				],
			},
			{
				"title": "Глава II · Свидание-сюрприз в роще",
				"npc_line": "Клубничка поправляет розовый бантик: «Черничный позвал меня в сиреневую рощу на закате! Чем мне украсить полянку в ответ?»",
				"speaker_name": "Клубничный попух",
				"choices": [
					{"id": "sb_s2_lanterns", "label": "Развесить фонарики и принести клубничный чай", "trait": "kind", "reply": "Сиреневые ветки вспыхнули мягким золотом, а аромат клубники и сирени смешался в сказочное облачко!"},
					{"id": "sb_s2_stars", "label": "Выложить сердечко из светящихся лепестков", "trait": "warm", "reply": "Когда Черничный увидел светящуюся тропинку, он даже забыл все шпаргалки и прочёл стих прямо от сердца!"},
				],
			},
			{
				"title": "Глава III · Дуэт двух ягод",
				"npc_line": "Клубничка и Черничный кружатся под сиренью: «Спасибо, что помог нам не стесняться! Какую песню нам спеть в честь этой весны?»",
				"speaker_name": "Клубничка и Черничный",
				"choices": [
					{"id": "sb_s3_ballad", "label": "Нежную балладу сиреневого ветра", "trait": "warm", "reply": "Их голоса слились в чистый перезвон! Тебе вручают Сиреневый венок поэтов и +4 радужные пуговки!"},
					{"id": "sb_s3_dance", "label": "Озорную ягодную польку для всех друзей", "trait": "playful", "reply": "К танцу подключились даже бабочки в роще! Попухово запомнит этот вечер надолго!"},
				],
			},
		],
	},
	{
		"id": "arc_takashi_fire",
		"title": "Лечебный и Огонёчек: Чай четырёх сезонов",
		"subtitle": "Чайный столик и Оранжерея · 3 главы",
		"speakers": ["healer_trepuh", "fire_popuh"],
		"portrait": "res://assets/original/ui/portrait_healer_popuh.png",
		"secondary_portrait": "res://assets/original/ui/portrait_fire_popuh.png",
		"souvenir_id": "souvenir_four_seasons_teapot",
		"souvenir_name": "Чайник четырёх сезонов",
		"accent": "#ff9e58",
		"stages": [
			{
				"title": "Глава I · Редкий сбор трав",
				"npc_line": "Лечебный попух аккуратно раскладывает лепестки: «Мы с Огонёчком хотим создать целебный чай, который согревает в любую погоду. Какую основу выберем?»",
				"speaker_name": "Лечебный попух",
				"choices": [
					{"id": "tf_s1_mint", "label": "Болотная мята и весенний цвет вишни", "trait": "wise", "reply": "Лечебный попух одобрительно кивает: «Этот настой моментально снимает усталость и возвращает шёлковый пух!»"},
					{"id": "tf_s1_berry", "label": "Сушёная брусника и мёд диких пчёлок", "trait": "warm", "reply": "Огонёчек радостно хлопает лапками: «Сладенько и румяно — идеальный вкус для уютного вечера!»"},
				],
			},
			{
				"title": "Глава II · Танец пламени и пара",
				"npc_line": "Огонёчек чуть не вскипятил чайник до потолка: «Ой-ой, искорка слишком резвая! Помоги подобрать правильный ритм нагрева!»",
				"speaker_name": "Огонёчек",
				"choices": [
					{"id": "tf_s2_soft", "label": "Греть медленно, напевая спокойную колыбельную", "trait": "kind", "reply": "Огонёк стал мягким и янтарным, а пар над носиком закрутился золотой спиралью!"},
					{"id": "tf_s2_spark", "label": "Дать одну быструю вспышку и укутать чайник мхом", "trait": "playful", "reply": "«Пшшш — идеально!» — чай заварился ровно до рубинового оттенка, сохранив каждую капельку аромата!"},
				],
			},
			{
				"title": "Глава III · Первая чайная церемония",
				"npc_line": "Лечебный попух разливает золотистый напиток по чашечкам: «Чай четырёх сезонов удался! Как назовём наш новый сорт?»",
				"speaker_name": "Лечебный и Огонёчек",
				"choices": [
					{"id": "tf_s3_hearth", "label": "«Тёплый очаг Попухово»", "trait": "warm", "reply": "Вся полянка наполнилась медово-травяным уютом! Тебе дарят Чайник четырёх сезонов и +4 пуговки!"},
					{"id": "tf_s3_aurora", "label": "«Искорка Северного сияния»", "trait": "royal", "reply": "Над чашками зажглись крошечные тёплые огоньки — этот чай войдёт в книгу рецептов деревни!"},
				],
			},
		],
	},
	{
		"id": "arc_snezhinka",
		"title": "Снежинка: Мечта Супер-Снежа",
		"subtitle": "Северная опушка и Каток · 3 главы",
		"speakers": ["snezhik"],
		"portrait": "res://assets/original/ui/portrait_snezhik.png",
		"secondary_portrait": "",
		"souvenir_id": "souvenir_super_snezh_medal",
		"souvenir_name": "Медаль-безе Супер-Снежа",
		"accent": "#8cd6ff",
		"stages": [
			{
				"title": "Глава I · Застёжка для алого плащика",
				"npc_line": "Снежинка крутится перед зеркалом в красном плащике: «Он всё время цепляется за веточки! Чем лучше его застегнуть, чтобы летать как настоящий герой?»",
				"speaker_name": "Снежинка",
				"choices": [
					{"id": "sn_s1_star", "label": "Золотой пуговкой-звёздочкой на прочной ленте", "trait": "royal", "reply": "«Ого, сверкает прямо как твоя корона! Теперь плащик сидит идеально и развевается на ветру!»"},
					{"id": "sn_s1_short", "label": "Сделать плащик покороче и обшить белым пухом", "trait": "wise", "reply": "«Гениально! Теперь ни одна коварная ветка меня не поймает, пиии!»"},
				],
			},
			{
				"title": "Глава II · Тренировка снежного виража",
				"npc_line": "Снежинка стоит на краю горки с горящими глазами: «Пора испытать мой фирменный круговой пируэт Супер-Снежа! Что крикнем перед взлётом?»",
				"speaker_name": "Снежинка",
				"choices": [
					{"id": "sn_s2_hero", "label": "«Вперёд, за праздничный пирог и уют! Пиии!»", "trait": "playful", "reply": "Снежинка сделала ослепительный тройной разворот в воздухе, рассыпав искры инея над прудом!"},
					{"id": "sn_s2_together", "label": "Взлететь вместе с ней крыло к крылу", "trait": "kind", "reply": "Вы синхронно прочертили в небе двойную снежную дугу — зрители на площади аплодируют стоя!"},
				],
			},
			{
				"title": "Глава III · Подвиг настоящего друга",
				"npc_line": "Снежинка торжественно протягивает хрустящую медаль-безе: «Знаешь, в чём главный секрет Супер-Снежа? В друге, который верит в тебя!»",
				"speaker_name": "Супер-Снежинка",
				"choices": [
					{"id": "sn_s3_partner", "label": "«Тогда мы — команда Супер-Пухов навсегда!»", "trait": "warm", "reply": "Снежинка счастливо кружится в вихре пушинок! Ты получаешь Медаль-безе Супер-Снежа и +4 пуговки!"},
					{"id": "sn_s3_pie", "label": "«Отметим подвиг двойной порцией ягодного пирога!»", "trait": "playful", "reply": "«Лучший геройский план в истории Попухово, мух-мух!»"},
				],
			},
		],
	},
]
var swamp_council_moles_done: bool = false
var swamp_council_coffee_done: bool = false
var swamp_blessing_done: bool = false
var swamp_lore_unlocked: Array[String] = []
var swamp_pea_wins: int = 0
var swamp_comb_gifted: bool = false
var castle_braid_rides: int = 0
var castle_coffee_race_wins: int = 0
var castle_coffee_race_best: int = 0
var castle_stories_read: Array[String] = []
var castle_trepuhokos_stage: int = 0  # 0=unwashed, 1=soaped, 2=combed_coconut
var castle_mirror_called: bool = false
var castle_pie_trial_done: bool = false
var castle_play_watched: bool = false
var castle_frost_recharged: bool = false
var nest_decor_custom_pos: Dictionary = {}  # decor_id -> {"floor": int, "x": float, "y": float}
var nest_furniture_placements: Array[Dictionary] = []  # [{"id": String, "floor": int, "x": float, "y": float}]
var nest_theme: String = "classic_oak"
var unlocked_yard_decor: Array[String] = ["yard_bench", "yard_lantern", "yard_flowerbed", "yard_mushroom_bounce"]
var yard_decor_placements: Array[Dictionary] = []  # [{"id": String, "x": float, "y": float}]
var discovered_cauldron_combos: Array[String] = []
var sandbox_buff_id: String = ""
var sandbox_buff_timer: float = 0.0
var trader_trades_done: int = 0
var flute_melodies_played: Array[String] = []
var picnics_hosted: int = 0
var active_calendar_festival_id: String = ""
var celebrated_festivals: Array[String] = []
var festival_activity_done_keys: Dictionary = {}
var birthday_gifted_years: Dictionary = {}
var player_birthday_claimed_years: Array[int] = []
var wrapped_gifts: Array[Dictionary] = []
var gifts_wrapped_total: int = 0
var _wrap_uid_seq: int = 1
var dungeon_visited: bool = false
var dungeon_stones_lit: Array[String] = []
var dungeon_tablets_read: Array[String] = []
var dungeon_gems_found: Array[String] = []
var dungeon_shrine_awakened: bool = false
var dungeon_trepuh_rescued: bool = false
var dungeon_mole_gifted: bool = false
var dungeon_gribunchik_quiz_done: bool = false
var dungeon_pea_stash_day: int = -1

# ── Endless Sandbox State (All 7 Pillars) ──
var rainbow_buttons: int = 3
var crown_prestige_level: int = 0
var daily_orders: Array[Dictionary] = []
var daily_order_day: int = -1
var daily_order_streak: int = 0
var daily_orders_total_done: int = 0
var daily_order_last_done_day: int = -1
var daily_event_id: String = "berry_boom"
var gazette_seen_day: int = -1
var active_baby: Dictionary = {}
var graduated_babies: Array[Dictionary] = []
var item_best_stars: Dictionary = {}
var star_three_count: int = 0
var deep_burrow_max_depth: int = 0
var deep_burrow_total_floors: int = 0
var deep_burrow_trepuhs_calmed: int = 0
var deep_relics_found: Array[String] = []
var nest_guest_day: int = -1
var nest_guest_species: String = ""
var nest_guest_served_day: int = -1
var nest_guests_hosted: int = 0
var yearly_chronicles: Array[Dictionary] = []
var year_stats: Dictionary = {
	"harvests": 0,
	"dishes": 0,
	"orders": 0,
	"babies": 0,
	"gifts": 0,
	"trepuhs": 0,
	"buttons": 0,
	"max_depth": 0,
	"star3": 0,
}

# ── Core Canon Lore Expansion (All 8 Lorebook Features) ──
var puhpix_clues_found: Array[String] = []
var puhpix_cases_solved: int = 0
var theater_plays_staged: Array[String] = []
var theater_posters_collected: Array[String] = []
var sea_grotto_visited: bool = false
var sea_shells_collected: int = 0
var sea_popushki_befriended: bool = false
var fashion_theme_day: int = -1
var fashion_theme_id: String = "berry_glamuh"
var fashion_submitted_day: int = -1
var fashion_covers_won: int = 0
var school_courses_passed: Array[String] = []
var puhtestat_grade: String = ""
var puhtestat_earned: bool = false
var puhovik_best_height: int = 0
var ice_rink_tricks_done: int = 0
var ice_rink_last_reward_day: int = -1
var gem_mosaic_name: String = ""
var gem_mosaic_gems: Array[String] = []
var altar_melody_sung: bool = false
var books_read: Array[String] = []
var human_gift_day: int = -1
var human_gifts_claimed: int = 0

# ── Visual Novel Branching Story State ──
var vn_choices: Dictionary = {}
var vn_flags: Dictionary = {}
var vn_traits: Dictionary = {"care": 0, "mischief": 0, "wisdom": 0}
var vn_history: Array[Dictionary] = []
var vn_unlocked_endings: Array[String] = []
var vn_active_ending: String = ""

# ── Grand Canon Expansion State ──
var council_decrees: Dictionary = {}  # case_id -> choice_id
var active_world_decrees: Array[String] = []  # world_effect_id list
var school_stamps: Dictionary = {}  # teacher_id -> true
var human_edge_state: Dictionary = {
	"trap_disarmed": false,
	"puhpuh_sneaks": 0,
	"puhpuh_hissed": false,
	"magpie_trades_done": [],
	"fence_gifts": 0,
}
var pea_chaos_completions: int = 0
var belyash_best_score: int = 0
var belyash_clean_deliveries: int = 0
var otsi_head_epilogue_done: bool = false
var newspaper_issues: Array[Dictionary] = []
var newspaper_last_day: int = -1
var newspaper_unread: bool = false
var daily_news_events: Array[String] = []
var orchestra_custom_anthem: Array = []
var orchestra_performances: int = 0

# ── Living Popushok Biology & Seasonal Care State ──
const BELLYACHE_MAX_SEC: float = 45.0
const FLUFF_STRESS_MAX_SEC: float = 50.0

var bellyache_timer: float = 0.0
var fluff_stress_timer: float = 0.0
var _weather_paw_accum: float = 0.0
var _footwear_warmth_accum: float = 0.0
var _biology_broadcast_accum: float = 0.0
var _last_bellyache_active: bool = false
var _last_fluff_stress_active: bool = false

var _was_trepuh: bool = false
var _sandbox_buff_broadcast_accum: float = 0.0
var _suppress_ach_check: bool = false
var _ui_modal_open: bool = false
var _dialogue_open: bool = false
var _active_dialogue_id: String = ""
var _rested_broadcast_accum: float = 0.0
var _needs_broadcast_accum: float = 0.0
var _fluff_drift_accum: float = 0.0
var _nap_fluff_accum: float = 0.0
var _tarnish_accum: float = 0.0
var _collapse_accum: float = 0.0
var _care_crown_accum: float = 0.0
var _groom_cooldown: float = 0.0
var _warn_hunger_cd: float = 0.0
var _warn_groom_cd: float = 0.0
var _warn_clean_cd: float = 0.0
var _warn_energy_cd: float = 0.0


func _ready() -> void:
	EventBus.ui_modal_changed.connect(func(b: bool) -> void: _ui_modal_open = b)
	EventBus.dialogue_requested.connect(func(id: String, _npc: Node) -> void:
		_dialogue_open = true
		_active_dialogue_id = id
	)
	EventBus.vn_episode_requested.connect(func(_ep_id: String, _npc: Node) -> void:
		_dialogue_open = true
		_active_dialogue_id = ""
	)
	EventBus.dialogue_closed.connect(func() -> void:
		_dialogue_open = false
		if _active_dialogue_id == "vnimun_greet":
			_active_dialogue_id = ""
			change_fluffiness(12)
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_VNIMUN_CALM"))
		else:
			_active_dialogue_id = ""
	)
	EventBus.day_changed.connect(func(_d: int, _s: String, _t: int, _y: int) -> void: sync_calendar_today(true))
	EventBus.day_changed.connect(_on_endless_day_changed)
	EventBus.year_ended.connect(_on_endless_year_ended)
	EventBus.season_changed.connect(func(_s: String) -> void: _emit_biology_status_changed())
	EventBus.weather_changed.connect(func(_w: String) -> void: _emit_biology_status_changed())
	if garden_plots.is_empty():
		garden_plots = _default_garden_plots()
	if year_stats.is_empty():
		year_stats = _default_year_stats()
	call_deferred("ensure_active_orders")
	call_deferred("sync_calendar_today", false)
	call_deferred("ensure_daily_orders_and_gazette")
	call_deferred("ensure_active_baby")
	call_deferred("get_today_nest_guest")
	call_deferred("ensure_today_newspaper")
	_broadcast()


func _process(delta: float) -> void:
	_groom_cooldown = maxf(0.0, _groom_cooldown - delta)
	_warn_hunger_cd = maxf(0.0, _warn_hunger_cd - delta)
	_warn_groom_cd = maxf(0.0, _warn_groom_cd - delta)
	_warn_clean_cd = maxf(0.0, _warn_clean_cd - delta)
	_warn_energy_cd = maxf(0.0, _warn_energy_cd - delta)

	if well_rested_timer > 0.0:
		well_rested_timer = maxf(0.0, well_rested_timer - delta)
		_rested_broadcast_accum += delta
		if well_rested_timer <= 0.0 or _rested_broadcast_accum >= 0.5:
			_rested_broadcast_accum = 0.0
			EventBus.well_rested_changed.emit(well_rested_timer > 0.0, well_rested_timer)

	if _ui_modal_open or _dialogue_open:
		return
	var root := get_tree().root
	if root != null and root.get_node_or_null("Main/ParallaxTravelScene") != null:
		return

	if sandbox_buff_timer > 0.0:
		sandbox_buff_timer = maxf(0.0, sandbox_buff_timer - delta)
		_sandbox_buff_broadcast_accum += delta
		if sandbox_buff_timer <= 0.0:
			sandbox_buff_id = ""
			_sandbox_buff_broadcast_accum = 0.0
			EventBus.sandbox_buff_changed.emit("", 0.0)
		elif _sandbox_buff_broadcast_accum >= 0.5:
			_sandbox_buff_broadcast_accum = 0.0
			EventBus.sandbox_buff_changed.emit(sandbox_buff_id, sandbox_buff_timer)

	var rest_mult := 0.65 if is_well_rested() else 1.0
	var in_bramble := root != null and root.get_node_or_null("Main/BrambleThicketScene") != null
	var in_marsh := root != null and root.get_node_or_null("Main/MagicMarshesScene") != null
	var in_snow := root != null and root.get_node_or_null("Main/SnowPeaksScene") != null
	var is_flying := false
	var is_moving := false
	var is_sleeping_now := false
	var is_indoor_now := false
	for p in get_tree().get_nodes_in_group("player"):
		if p != null and p is Node2D and (p as Node2D).is_visible_in_tree():
			is_flying = bool(p.get("is_flying"))
			is_sleeping_now = bool(p.get("is_napping")) or bool(p.get("is_in_bed"))
			is_indoor_now = bool(p.get("indoor_mode"))
			if p is CharacterBody2D and (p as CharacterBody2D).velocity.length() > 5.0:
				is_moving = true
			break

	_tick_living_biology(delta, is_flying, is_moving, is_sleeping_now, is_indoor_now, in_snow)

	hunger = maxf(0.0, hunger - 0.42 * rest_mult * (1.22 if is_flying else 1.0) * (1.15 if in_snow else 1.0) * delta)
	groom = maxf(0.0, groom - 0.35 * rest_mult * (1.35 if in_bramble else 1.0) * delta)
	var clean_mult := 1.45 if in_bramble else (1.25 if in_marsh else 1.0)
	cleanliness = maxf(0.0, cleanliness - 0.28 * rest_mult * clean_mult * delta)
	if not is_sleeping_now:
		var e_rate := 0.85 if is_flying else (0.36 if is_moving else 0.16)
		energy = maxf(0.0, energy - e_rate * rest_mult * delta)

	if hunger < float(NEED_LOW_THRESHOLD) and _warn_hunger_cd <= 0.0:
		_warn_hunger_cd = 38.0
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_NEED_HUNGRY"))
	elif groom < float(NEED_LOW_THRESHOLD) and _warn_groom_cd <= 0.0:
		_warn_groom_cd = 38.0
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_NEED_GROOM"))
	elif cleanliness < float(NEED_LOW_THRESHOLD) and _warn_clean_cd <= 0.0:
		_warn_clean_cd = 38.0
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_NEED_DIRTY"))
	elif energy < float(NEED_LOW_THRESHOLD) and not is_sleeping_now and _warn_energy_cd <= 0.0:
		_warn_energy_cd = 38.0
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_NEED_SLEEP"))

	# Drive overall fluffiness from how well needs are maintained
	var neglected_count := 0
	var zero_count := 0
	for val in [hunger, groom, cleanliness, energy]:
		if val < float(NEED_LOW_THRESHOLD):
			neglected_count += 1
		if val <= 1.0:
			zero_count += 1

	if neglected_count > 0:
		var silk_scale: float = 0.25 if has_bathhouse_silk_buff() else 1.0
		_fluff_drift_accum += delta * float(neglected_count + zero_count) * silk_scale
		if _fluff_drift_accum >= 3.5:
			var steps := int(floor(_fluff_drift_accum / 3.5))
			_fluff_drift_accum -= float(steps) * 3.5
			change_fluffiness(-steps)
	elif hunger >= 55.0 and groom >= 55.0 and cleanliness >= 55.0 and energy >= 55.0 and fluffiness < 100:
		_fluff_drift_accum += delta
		if _fluff_drift_accum >= 7.0:
			_fluff_drift_accum -= 7.0
			change_fluffiness(1)
	else:
		_fluff_drift_accum = 0.0

	# Deep Trepuh crisis: tarnish crown & collapse if fluffiness hits 0%
	if is_critical_trepuh():
		_tarnish_accum += delta
		if _tarnish_accum >= 12.0:
			_tarnish_accum -= 12.0
			if crown_progress > 0:
				add_crown_progress(-1)
				EventBus.toast_message.emit(DataRegistry.loc("TOAST_CROWN_TARNISH"))
		if fluffiness <= 0:
			_collapse_accum += delta
			if _collapse_accum >= 10.0:
				_trigger_trepuh_collapse()
		else:
			_collapse_accum = maxf(0.0, _collapse_accum - delta)
	else:
		_tarnish_accum = 0.0
		_collapse_accum = 0.0

	# Reward diligent daily care slowly over time
	if hunger >= 75.0 and groom >= 75.0 and cleanliness >= 75.0 and energy >= 75.0 and fluffiness >= 75:
		_care_crown_accum += delta
		if _care_crown_accum >= 60.0:
			_care_crown_accum -= 60.0
			add_crown_progress(1)
	else:
		_care_crown_accum = maxf(0.0, _care_crown_accum - delta * 0.5)

	_tick_garden(delta)

	_needs_broadcast_accum += delta
	if _needs_broadcast_accum >= 0.5:
		_needs_broadcast_accum = 0.0
		_emit_needs()


func _trigger_trepuh_collapse() -> void:
	_collapse_accum = 0.0
	_tarnish_accum = 0.0
	_fluff_drift_accum = 0.0
	fruit_streak = 0
	if crown_progress > 0:
		add_crown_progress(-5)
	fluffiness = 45
	hunger = 52.0
	groom = 52.0
	cleanliness = 58.0
	energy = 55.0
	_was_trepuh = is_trepuh_state()
	EventBus.fluffiness_changed.emit(fluffiness, _was_trepuh)
	_emit_needs()
	EventBus.trepuh_collapse_triggered.emit()
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_TREPUH_COLLAPSE"))


func _emit_needs() -> void:
	EventBus.needs_changed.emit(int(round(hunger)), int(round(groom)), int(round(cleanliness)), int(round(energy)))


func is_sleepy() -> bool:
	return energy < float(NEED_LOW_THRESHOLD)


func is_exhausted() -> bool:
	return energy <= 10.0


func is_too_hungry_to_sleep() -> bool:
	return hunger < SLEEP_MIN_HUNGER


func restore_energy(delta: float) -> void:
	energy = clampf(energy + delta, 0.0, 100.0)
	_emit_needs()


func apply_moss_nap_tick(delta: float, on_soft_moss: bool) -> void:
	var gain := (24.0 if on_soft_moss else 14.0) * delta
	energy = clampf(energy + gain, 0.0, 100.0)
	_nap_fluff_accum += delta * (4.0 if on_soft_moss else 2.0)
	if _nap_fluff_accum >= 1.0:
		var steps := int(floor(_nap_fluff_accum))
		_nap_fluff_accum -= float(steps)
		change_fluffiness(steps)
	if on_soft_moss and (bellyache_timer > 0.0 or fluff_stress_timer > 0.0):
		var prev_b := bellyache_timer > 0.0
		var prev_s := fluff_stress_timer > 0.0
		bellyache_timer = maxf(0.0, bellyache_timer - delta * 4.0)
		fluff_stress_timer = maxf(0.0, fluff_stress_timer - delta * 4.0)
		if (prev_b and bellyache_timer <= 0.0) or (prev_s and fluff_stress_timer <= 0.0):
			_emit_biology_status_changed()


func finish_moss_nap(on_soft_moss: bool, damp_zone: bool) -> void:
	_nap_fluff_accum = 0.0
	if on_soft_moss:
		var had_ailment := bellyache_timer > 0.0 or fluff_stress_timer > 0.0
		bellyache_timer = 0.0
		fluff_stress_timer = 0.0
		_weather_paw_accum = 0.0
		if had_ailment:
			_emit_biology_status_changed()
		if energy >= 80.0:
			well_rested_timer = maxf(well_rested_timer, 75.0)
			EventBus.well_rested_changed.emit(true, well_rested_timer)
		if had_ailment:
			EventBus.toast_message.emit("Мягкий мох успокоил животик и разгладил пух — снова легко и уютно!")
		else:
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_NAP_MOSS_DONE"))
	else:
		if damp_zone:
			cleanliness = maxf(0.0, cleanliness - 6.0)
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_NAP_GROUND_DONE"))
	_emit_needs()


func apply_thorn_nap_fail() -> void:
	cleanliness = maxf(0.0, cleanliness - 12.0)
	change_fluffiness(-10)
	fluff_stress_timer = clampf(maxf(fluff_stress_timer, 30.0), 0.0, FLUFF_STRESS_MAX_SEC)
	_emit_biology_status_changed()
	_emit_needs()
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_SLEEP_THORNS"))


func is_well_rested() -> bool:
	return well_rested_timer > 0.0


func apply_sleep_rest() -> void:
	fruit_streak = 0
	var had_ailment := bellyache_timer > 0.0 or fluff_stress_timer > 0.0
	bellyache_timer = 0.0
	fluff_stress_timer = 0.0
	_weather_paw_accum = 0.0
	if had_ailment:
		_emit_biology_status_changed()
	var cozy := get_nest_cozy_score()
	var bonus_sec := float(get_nest_rest_bonus_sec())
	groom = 100.0
	cleanliness = clampf(cleanliness + 25.0 + float(cozy) * 5.0, 0.0, 100.0)
	hunger = maxf(12.0, hunger - 8.0)
	energy = 100.0
	change_fluffiness(100 - fluffiness)
	well_rested_timer = 150.0 + bonus_sec
	_rested_broadcast_accum = 0.0
	_emit_needs()
	award_crown_milestone("first_sleep", 2)
	EventBus.well_rested_changed.emit(true, well_rested_timer)


func _emit_biology_status_changed() -> void:
	_last_bellyache_active = bellyache_timer > 0.0
	_last_fluff_stress_active = fluff_stress_timer > 0.0
	if EventBus.has_signal("biology_status_changed"):
		EventBus.emit_signal("biology_status_changed")


func has_seasonal_footwear_protection(season_id: String = "", weather_id: String = "") -> bool:
	var sid := season_id if not season_id.is_empty() else TimeSystem.season_id
	var wid := weather_id if not weather_id.is_empty() else TimeSystem.weather_id
	var paws_id := get_equipped_wardrobe("paws")
	if paws_id.is_empty():
		return false
	if sid == "winter":
		return paws_id in ["paws_knit_mittens", "paws_fluff_warmers"]
	if sid == "autumn" or wid == "mushroom_rain":
		return paws_id in ["paws_rain_boots", "paws_birch_lapti"]
	return true


func get_popushok_weight_grams() -> int:
	var base_g: int = 290 if TimeSystem.season_id == "winter" else 240
	if hunger >= 75.0:
		base_g += 5
	return clampi(base_g, 200, 300)


func cure_biology_status(kind: String = "all") -> bool:
	var changed := false
	if kind in ["all", "bellyache"] and bellyache_timer > 0.0:
		bellyache_timer = 0.0
		changed = true
	if kind in ["all", "fluff_stress"] and fluff_stress_timer > 0.0:
		fluff_stress_timer = 0.0
		_weather_paw_accum = 0.0
		changed = true
	if changed:
		_emit_biology_status_changed()
	return changed


func get_active_biology_statuses() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if bellyache_timer > 0.0:
		out.append({
			"id": "bellyache",
			"label": "Болит животик",
			"hint": "Съедено 3 ягодки подряд! Полежи на мягком мхе или выпей травяного чая Лечебного попуха.",
			"icon_path": "res://assets/original/icons/icon_status_bellyache.png",
			"remaining_sec": bellyache_timer,
			"is_positive": false,
		})
	if fluff_stress_timer > 0.0:
		out.append({
			"id": "fluff_stress",
			"label": "Пухстресс",
			"hint": "Пушок взъерошился от слякоти или колючек. Расчешись [R], надень обувку или выпей чаю!",
			"icon_path": "res://assets/original/icons/icon_status_fluffstress.png",
			"remaining_sec": fluff_stress_timer,
			"is_positive": false,
		})
	var paws_id := get_equipped_wardrobe("paws")
	var sid := TimeSystem.season_id
	var wid := TimeSystem.weather_id
	if not paws_id.is_empty() and has_seasonal_footwear_protection(sid, wid) and (sid in ["autumn", "winter"] or wid == "mushroom_rain"):
		var wd := DataRegistry.get_wardrobe_item(paws_id)
		var paws_name := DataRegistry.loc(str(wd.get("name_key", paws_id)))
		out.append({
			"id": "footwear_cozy",
			"label": "Тёплые лапки",
			"hint": "%s надёжно берегут пух от сырости и мороза!" % paws_name,
			"icon_path": "res://assets/original/icons/icon_%s.png" % paws_id,
			"remaining_sec": 0.0,
			"is_positive": true,
		})
	if sid == "winter":
		out.append({
			"id": "winter_fluff",
			"label": "Зимний пух (%d г)" % get_popushok_weight_grams(),
			"hint": "Зимний пуховый запас +50 г бережёт тепло при −1…−3 °C!",
			"icon_path": "res://assets/original/icons/icon_status_winter_fluff.png",
			"remaining_sec": 0.0,
			"is_positive": true,
		})
	return out


func is_raw_fruit_item(item_id: String, item_def: Dictionary = {}) -> bool:
	var def := item_def if not item_def.is_empty() else DataRegistry.get_item(item_id)
	if bool(def.get("is_fruit", false)):
		return true
	return item_id in [
		"strawberry", "blueberry", "cloudberry", "raspberry",
		"lingonberry", "gooseberry", "cranberry", "currant",
		"frost_cranberry", "southern_peach", "moss_berry",
	]


func is_soothing_infusion_item(item_id: String, _item_def: Dictionary = {}) -> bool:
	if item_id in [
		"meadow_tea", "tummy_broth", "aurora_tea", "deep_medicinal_root",
		"mint_coffee", "herbal_tea", "mint_tea", "chamomile_tea", "berry_tea",
		"warm_cocoa", "pumpkin_soup",
	]:
		return true
	return (
		item_id.contains("tea")
		or item_id.contains("broth")
		or item_id.contains("soup")
		or item_id.contains("cocoa")
		or item_id.contains("herbal")
		or item_id.contains("infusion")
	)


func _tick_living_biology(delta: float, is_flying: bool, is_moving: bool, is_sleeping_now: bool, is_indoor_now: bool, in_snow: bool) -> void:
	var changed := false
	if bellyache_timer > 0.0:
		bellyache_timer = maxf(0.0, bellyache_timer - delta)
		if bellyache_timer <= 0.0:
			changed = true
	if fruit_streak > 0:
		_fruit_digest_timer += delta
		if _fruit_digest_timer >= 90.0:
			fruit_streak = 0
			_fruit_digest_timer = 0.0
			changed = true
	if fluff_stress_timer > 0.0:
		fluff_stress_timer = maxf(0.0, fluff_stress_timer - delta)
		if fluff_stress_timer <= 0.0:
			changed = true

	var cur_season := "winter" if in_snow else TimeSystem.season_id
	var cur_weather := TimeSystem.weather_id
	var is_slush_or_frost := (cur_weather == "mushroom_rain") or (cur_season == "winter")
	if not is_indoor_now and not is_flying and not is_sleeping_now and is_slush_or_frost:
		var paws_id := get_equipped_wardrobe("paws")
		if has_seasonal_footwear_protection(cur_season, cur_weather):
			_weather_paw_accum = maxf(0.0, _weather_paw_accum - delta * 2.5)
			_footwear_warmth_accum += delta
			if _footwear_warmth_accum >= 18.0:
				_footwear_warmth_accum = 0.0
				if fluffiness < 100:
					change_fluffiness(1)
				if fluff_stress_timer > 0.0:
					fluff_stress_timer = maxf(0.0, fluff_stress_timer - 6.0)
					changed = true
		else:
			_footwear_warmth_accum = 0.0
			# Any footwear grants partial damp protection (0.45x); barefoot accumulates full weather dampness
			var paw_rate := 0.45 if not paws_id.is_empty() else (1.12 if is_moving else 0.92)
			_weather_paw_accum += delta * paw_rate
			if _weather_paw_accum >= 25.0:
				_weather_paw_accum = 0.0
				fluff_stress_timer = clampf(maxf(fluff_stress_timer, 35.0), 0.0, FLUFF_STRESS_MAX_SEC)
				change_fluffiness(-3)
				changed = true
				if cur_season == "winter" and cur_weather != "mushroom_rain":
					EventBus.toast_message.emit("Лапки замёрзли на морозе (−2 °C) — небольшой пухстресс! Надень варюжки или пуховые налапники в салоне, или отдохни на мхе.")
				else:
					EventBus.toast_message.emit("Лапки промокли в слякоть — небольшой пухстресс! Надень сапожки или варюжки в салоне, или отдохни на мхе.")
	else:
		_weather_paw_accum = maxf(0.0, _weather_paw_accum - delta * 2.0)
		_footwear_warmth_accum = 0.0

	var now_b := bellyache_timer > 0.0
	var now_s := fluff_stress_timer > 0.0
	if changed or now_b != _last_bellyache_active or now_s != _last_fluff_stress_active:
		_biology_broadcast_accum = 0.0
		_emit_biology_status_changed()
	elif now_b or now_s:
		_biology_broadcast_accum += delta
		if _biology_broadcast_accum >= 1.0:
			_biology_broadcast_accum = 0.0
			_emit_biology_status_changed()


func is_trepuh_state() -> bool:
	return fluffiness < TREPUH_THRESHOLD


func is_critical_trepuh() -> bool:
	return fluffiness <= CRITICAL_TREPUH_THRESHOLD


func is_gold_crown() -> bool:
	return crown_prestige_level >= 1 or crown_progress >= GOLD_CROWN_THRESHOLD


func is_coronated() -> bool:
	return seen_cutscenes.has("royal_coronation") or crown_prestige_level >= 1 or crown_progress >= 100


func restore_hunger(delta: float) -> void:
	hunger = clampf(hunger + delta, 0.0, 100.0)
	_emit_needs()


func restore_groom(delta: float) -> void:
	groom = clampf(groom + delta, 0.0, 100.0)
	_emit_needs()


func restore_cleanliness(delta: float) -> void:
	cleanliness = clampf(cleanliness + delta, 0.0, 100.0)
	_emit_needs()


func perform_self_groom() -> bool:
	if _groom_cooldown > 0.0:
		return false
	_groom_cooldown = 3.0
	var eased_stress := fluff_stress_timer > 0.0
	if eased_stress:
		fluff_stress_timer = maxf(0.0, fluff_stress_timer - 22.0)
		_emit_biology_status_changed()
	if is_trepuh_state():
		restore_groom(14.0)
		change_fluffiness(4)
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_GROOM_NEED_BATH"))
	else:
		restore_groom(34.0)
		change_fluffiness(10)
		if eased_stress and fluff_stress_timer <= 0.0:
			EventBus.toast_message.emit("Уютное вычёсывание сняло пухстресс — пушок снова мягкий!")
		else:
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_GROOM_SELF"))
	mark_arc_flag("arc1_groomed")
	return true


func award_crown_milestone(milestone_id: String, delta: int) -> bool:
	if awarded_crown_milestones.has(milestone_id):
		return false
	awarded_crown_milestones.append(milestone_id)
	add_crown_progress(delta, true)
	return true


func get_total_berries() -> int:
	var total := 0
	for k in inventory.keys():
		total += int(inventory[k])
	return total


func add_item(item_id: String, amount: int = 1, silent_toast: bool = false) -> void:
	inventory[item_id] = int(inventory.get(item_id, 0)) + amount
	if amount > 0 and not item_id.is_empty():
		if not discovered_items.has(item_id):
			discovered_items.append(item_id)
		var cat_chk: String = str(DataRegistry.get_item(item_id).get("category", ""))
		if cat_chk == "berry" or cat_chk == "forage":
			record_day_stat("berries_gathered", amount)
		elif cat_chk == "dish":
			record_day_stat("dishes_crafted", amount)
	var item_def := DataRegistry.get_item(item_id)
	var item_name := DataRegistry.loc(str(item_def.get("name_key", item_id)))
	EventBus.item_collected.emit(item_id, amount)
	if not silent_toast:
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_PICKED") % item_name)
	if story_stage <= 1 and amount > 0:
		story_berries_gathered = mini(STORY_BERRY_GOAL, story_berries_gathered + amount)
		if story_stage == 1 and story_berries_gathered >= STORY_BERRY_GOAL:
			story_stage = 2
		EventBus.story_stage_changed.emit(story_stage, story_berries_gathered)
	check_achievements()


func forage_item(item_id: String) -> int:
	var chance := 0.40 if (is_well_rested() or is_gold_crown()) else 0.22
	if has_museum_perk("lucky_forage"):
		chance += 0.22
	if get_village_upgrade_level("greenhouse") >= 3:
		chance += 0.14
	var amount := 2 if randf() < chance else 1
	total_foraged += amount
	_inc_year_stat("harvests", amount)
	add_item(item_id, amount, amount > 1)
	if amount > 1:
		var item_def := DataRegistry.get_item(item_id)
		var item_name := DataRegistry.loc(str(item_def.get("name_key", item_id)))
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_DOUBLE_HARVEST") % [amount, item_name])
	roll_item_star_quality(item_id)
	return amount


func set_story_stage(new_stage: int) -> void:
	if new_stage > story_stage:
		var prev_stage: int = story_stage
		story_stage = new_stage
		if story_stage == 1 and story_berries_gathered >= STORY_BERRY_GOAL:
			story_stage = 2
		EventBus.story_stage_changed.emit(story_stage, story_berries_gathered)
		EventBus.onboarding_progression_changed.emit()
		if not sandbox_all_unlocked:
			if prev_stage < 1 and story_stage >= 1:
				EventBus.toast_message.emit(
					"Свежий воздух Попухово! Собери 3 спелые ягодки на полянке."
				)
			if prev_stage < 2 and story_stage >= 2:
				EventBus.toast_message.emit(
					"Кто-то тихо пищит в колючках на юго-востоке… (открылся Мухвник [J])"
				)


func set_trepuh_leading_to_bath(active: bool) -> void:
	if trepuh_leading_to_bath == active:
		return
	trepuh_leading_to_bath = active
	EventBus.story_stage_changed.emit(story_stage, story_berries_gathered)


func is_snezhinka_rescued() -> bool:
	return story_stage >= 3 or washed_npcs.has("Npc_wild_trepuh") or washed_npcs.has("wild_trepuh")


func is_snezhinka_with_gnezdyuh() -> bool:
	return story_stage >= 4


func is_snezhinka_ready_for_visits() -> bool:
	if sandbox_all_unlocked:
		return true
	if not is_snezhinka_with_gnezdyuh():
		return false
	return story_arc >= 3 or has_arc_flag("arc2_swamp_talked")


func complete_snezhinka_escort() -> void:
	if story_stage >= 4:
		return
	story_stage = 4
	award_crown_milestone("snezhinka_escort", 7)
	EventBus.story_stage_changed.emit(story_stage, story_berries_gathered)
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_SNEZHINKA_SAFE"))
	_complete_arc(1, "arc1_complete", 5, 2)


func has_arc_flag(flag: String) -> bool:
	return bool(arc_flags.get(flag, false))


func get_barrier_clues_found_count() -> int:
	var count: int = 0
	for flag_id: String in BARRIER_WITNESS_FLAGS:
		if has_arc_flag(flag_id):
			count += 1
	return count


func record_barrier_witness(flag_id: String, clue_item_id: String, crown_pct: int = 2) -> bool:
	if flag_id.is_empty() or has_arc_flag(flag_id):
		return false
	mark_arc_flag(flag_id)
	if not clue_item_id.is_empty() and get_item_count(clue_item_id) < 1:
		add_item(clue_item_id, 1, true)
	award_crown_milestone("barrier_" + flag_id, crown_pct)
	EventBus.onboarding_progression_changed.emit()
	return true


func is_cornelius_barrier_finale_ready() -> bool:
	return has_arc_flag("larn_cornelius_deduced") and not has_arc_flag("barrier_finale_done")


func is_arc_completed(arc_num: int) -> bool:
	return completed_arcs.has(arc_num) or story_arc > arc_num


func is_swamp_coffee_quest_active() -> bool:
	return story_arc == 2 and has_arc_flag("arc2_swamp_coffee_asked") and not has_arc_flag("arc2_swamp_talked")


func start_swamp_coffee_quest() -> void:
	var already_asked: bool = has_arc_flag("arc2_swamp_coffee_asked")
	if get_item_count("swamp_coffee_base") < 1 and get_item_count("mint_coffee") < 1:
		add_item("swamp_coffee_base", 1, true)
	if not already_asked:
		mark_arc_flag("arc2_swamp_coffee_asked")
	else:
		EventBus.onboarding_progression_changed.emit()
	EventBus.toast_message.emit(
		"★ Открыты Рецептная и печка у Гнездюха! Сорви свежую мяту у тропинки и свари «Кофе с мятой»."
	)


func complete_swamp_coffee_quest() -> void:
	if has_arc_flag("arc2_swamp_talked"):
		return
	if get_item_count("mint_coffee") >= 1:
		remove_item("mint_coffee", 1)
	arc_flags["arc2_swamp_coffee_asked"] = true
	mark_arc_flag("arc2_swamp_talked")
	award_crown_milestone("swamp_mint_coffee", 5)
	add_rainbow_buttons(3)
	add_item("star_golden_berry", 1, true)
	add_item("swamp_coffee_base", 2, true)
	add_villager_hearts("swamp_master", 1)
	EventBus.wardrobe_changed.emit()
	AudioSystem.play_celebrate_chord()
	EventBus.toast_message.emit(
		"★ Подарок Хозяина Болот: Карта долины (в Мухвнике!), Подвеска-жёлудь (гардероб), +3 пуг., Звёздная ягода ×1 и заварка кофе!"
	)


func is_arc2_intro_complete() -> bool:
	if sandbox_all_unlocked or story_arc > 2:
		return true
	return has_arc_flag("arc2_swamp_talked") and is_villager_met("strawberry_popuh") and is_villager_met("blueberry_popuh")


func is_gate_unlocked(required_arc: int) -> bool:
	if sandbox_all_unlocked:
		return true
	if required_arc == 2:
		return story_arc > 2 or (story_arc >= 2 and is_arc2_intro_complete())
	return story_arc >= required_arc


func is_zone_discovered(zone_id: String) -> bool:
	return zone_id == "village" or discovered_zones.has(zone_id)


func discover_zone(zone_id: String, silent: bool = false) -> bool:
	if zone_id.is_empty() or discovered_zones.has(zone_id):
		return false
	discovered_zones.append(zone_id)
	if zone_id != "village":
		var arch_key: String = WorldMapRegistry.make_spot_key(zone_id, "travel_arch")
		if not discovered_map_spots.has(arch_key):
			discovered_map_spots.append(arch_key)
	var title: String = WorldMapRegistry.get_zone_title(zone_id)
	EventBus.map_spot_discovered.emit(zone_id, "", title)
	if not silent:
		AudioSystem.play_ui_click()
		EventBus.toast_message.emit(
			"Открыта карта края: «%s»! Теперь сюда можно телепортироваться по карте." % title
		)
	return true


func is_map_spot_discovered(zone_id: String, spot_id: String) -> bool:
	return discovered_map_spots.has(WorldMapRegistry.make_spot_key(zone_id, spot_id))


func discover_map_spot(zone_id: String, spot_id: String, display_label: String = "", silent: bool = false) -> bool:
	if zone_id.is_empty() or spot_id.is_empty():
		return false
	if not discovered_zones.has(zone_id):
		discovered_zones.append(zone_id)
	var key: String = WorldMapRegistry.make_spot_key(zone_id, spot_id)
	if discovered_map_spots.has(key):
		return false
	discovered_map_spots.append(key)
	var lbl: String = display_label
	if lbl.is_empty():
		var pin: Dictionary = WorldMapRegistry.get_pin(zone_id, spot_id)
		lbl = str(pin.get("label", spot_id))
	EventBus.map_spot_discovered.emit(zone_id, spot_id, lbl)
	if not silent:
		EventBus.toast_message.emit(
			"На карте открыто местечко: «%s» — теперь сюда можно телепортироваться!" % lbl
		)
	return true


func get_discovered_spots_in_zone(zone_id: String) -> Array[String]:
	var prefix: String = zone_id + ":"
	var out: Array[String] = []
	for k: String in discovered_map_spots:
		if k.begins_with(prefix):
			out.append(k.substr(prefix.length()))
	return out


func normalize_met_villager_id(species_id: String) -> String:
	if species_id.is_empty():
		return ""
	if species_id == "player_baby" or species_id == "player_gold" or species_id == "trepuh_state":
		return "player_baby"
	if species_id == "wild_trepuh" or species_id == "snezhik" or species_id == "snezhik_nostar":
		return "snezhik"
	if species_id == "healer_trepuh" or species_id == "healer_popuh":
		return "healer_popuh"
	if species_id.begins_with("swamp_master"):
		return "swamp_master"
	if species_id.begins_with("otsi"):
		return "otsi"
	if species_id.begins_with("larn"):
		return "larn"
	return canonical_villager_id(species_id)


func is_villager_met(species_id: String) -> bool:
	var vid: String = normalize_met_villager_id(species_id)
	if vid == "player_baby" or vid == "gnezdyuh":
		return true
	return met_villagers.has(vid)


func _get_villager_met_label(vid: String) -> String:
	var label_keys: Dictionary = {
		"gnezdyuh": "CHAR_BABY_GNEZDYUH",
		"mint_popuh": "CHAR_MINT_POPUH",
		"solar_popuh": "CHAR_SOLAR_POPUH",
		"fire_popuh": "CHAR_FIRE_POPUH",
		"strawberry_popuh": "CHAR_STRAWBERRY_POPUH",
		"blueberry_popuh": "CHAR_BLUEBERRY_POPUH",
		"lingon_popuh": "CHAR_LINGON_POPUH",
		"marsh_popuh": "CHAR_MARSH_POPUH",
		"swamp_master": "CHAR_SWAMP_MASTER",
		"larn": "CHAR_LARN",
		"otsi": "CHAR_OTSI",
		"frost_elder": "CHAR_FROST_ELDER",
		"aurora_snezhik": "CHAR_AURORA_SNEZHIK",
		"pine_snezhik": "CHAR_PINE_SNEZHIK",
		"bramble_trepuh": "CHAR_BRAMBLE_TREPUH",
		"plum_trepuh": "CHAR_PLUM_TREPUH",
		"bog_trepuh": "CHAR_BOG_TREPUH",
		"bog_berry_trepuh": "CHAR_BOG_BERRY_TREPUH",
		"pine_trepuh": "CHAR_PINE_TREPUH",
		"sleepy_trepuh": "CHAR_SLEEPY_TREPUH",
		"grove_trepuh": "CHAR_GROVE_TREPUH",
	}
	if vid == "snezhik":
		return DataRegistry.loc("CHAR_SNEZHIK" if is_snezhinka_rescued() else "CHAR_WILD_TREPUH")
	if vid == "healer_popuh":
		return DataRegistry.loc("CHAR_HEALER_POPUH" if healer_washed else "CHAR_HEALER_TREPUH")
	if label_keys.has(vid):
		return DataRegistry.loc(str(label_keys[vid]))
	var pcfg: Dictionary = DataRegistry.get_popushok(vid)
	if not pcfg.is_empty() and pcfg.has("name_key"):
		return DataRegistry.loc(str(pcfg["name_key"]))
	return vid


func mark_villager_met(species_id: String, silent: bool = false) -> bool:
	var vid: String = normalize_met_villager_id(species_id)
	if vid.is_empty() or vid == "player_baby" or met_villagers.has(vid):
		return false
	var prev_others: int = _count_other_met_villagers()
	met_villagers.append(vid)
	var new_others: int = _count_other_met_villagers()
	EventBus.villager_met.emit(vid)
	if not silent:
		var unlock_note: String = ""
		match vid:
			"strawberry_popuh":
				unlock_note = " Открылись Оранжерея, Салон «Пухмух» и её гнёздышко!"
			"blueberry_popuh":
				unlock_note = " Открылись его гнёздышко-Кладовая и Гнездо-почта!"
			"healer_popuh":
				unlock_note = " Открылось травяное гнёздышко Лечебного попуха!"
			"mint_popuh":
				unlock_note = " Открылись двери Школы попушков!"
			"solar_popuh":
				unlock_note = " Открылись Горячие источники!"
		EventBus.toast_message.emit(
			"✦ Новое знакомство: %s!%s" % [_get_villager_met_label(vid), unlock_note]
		)
	if vid in ["swamp_master", "strawberry_popuh", "blueberry_popuh", "healer_popuh", "mint_popuh", "solar_popuh"]:
		EventBus.onboarding_progression_changed.emit()
		EventBus.story_arc_changed.emit(story_arc, 0)
	_notify_newly_unlocked_wardrobe_for_met(prev_others, new_others, silent)
	return true


func _count_other_met_villagers() -> int:
	var cnt: int = 0
	for mv: String in met_villagers:
		if mv != "player_baby":
			cnt += 1
	return cnt


func _notify_newly_unlocked_wardrobe_for_met(prev_others: int, new_others: int, silent: bool = false) -> void:
	if new_others <= prev_others:
		return
	var unlocked_any: bool = false
	for wd: Dictionary in DataRegistry.wardrobe_items:
		var rule: String = str(wd.get("unlock", ""))
		if rule.begins_with("met:"):
			var req: int = int(rule.substr(4))
			if prev_others < req and new_others >= req:
				unlocked_any = true
				if not silent:
					var wname: String = DataRegistry.loc(str(wd.get("name_key", wd.get("id", ""))))
					EventBus.toast_message.emit("✦ Открыт новый наряд в гардеробе: «%s»!" % wname)
	if unlocked_any:
		EventBus.wardrobe_changed.emit()
		check_achievements()


func _notify_newly_unlocked_wardrobe_for_hearts(vid: String, prev_hearts: int, new_hearts: int) -> void:
	if new_hearts <= prev_hearts:
		return
	var unlocked_any: bool = false
	for wd: Dictionary in DataRegistry.wardrobe_items:
		var rule: String = str(wd.get("unlock", ""))
		if rule.begins_with("hearts:"):
			var parts := rule.split(":")
			if parts.size() >= 3 and parts[1] == vid:
				var req: int = int(parts[2])
				if prev_hearts < req and new_hearts >= req:
					unlocked_any = true
					var wname: String = DataRegistry.loc(str(wd.get("name_key", wd.get("id", ""))))
					EventBus.toast_message.emit("✦ Подарок для гардероба: «%s»!" % wname)
	if unlocked_any:
		EventBus.wardrobe_changed.emit()
		check_achievements()


func set_arc_flag(flag: String) -> void:
	mark_arc_flag(flag)


func mark_arc_flag(flag: String) -> void:
	if bool(arc_flags.get(flag, false)):
		return
	arc_flags[flag] = true
	if (
		flag == "arc2_swamp_talked"
		or flag == "arc2_swamp_coffee_asked"
		or flag == "gnezdyuh_build_tutorial_done"
		or flag.begins_with("witness_")
		or flag == "healer_seed_checked"
		or flag == "swamp_cornelius_revealed"
		or flag == "larn_cornelius_deduced"
		or flag == "barrier_finale_done"
	):
		EventBus.onboarding_progression_changed.emit()
	if flag == "arc5_beacon_lit" and not unlocked_nest_decor.has("decor_aurora_prism"):
		unlocked_nest_decor.append("decor_aurora_prism")
	if story_arc == 2 and has_arc_flag("arc2_mint_talked") and has_arc_flag("arc2_crystal_chimed"):
		_complete_arc(2, "arc2_complete", 8, 3)
	elif story_arc == 3 and has_arc_flag("arc3_trepuh_talked") and has_arc_flag("arc3_shrine_rung"):
		_complete_arc(3, "arc3_complete", 8, 4)
	elif story_arc == 4 and has_arc_flag("arc4_keeper_talked") and has_arc_flag("arc4_willow_lit"):
		_complete_arc(4, "arc4_complete", 12, 5)
	elif story_arc == 5 and has_arc_flag("arc5_elder_talked") and has_arc_flag("arc5_beacon_lit"):
		_complete_arc(5, "arc5_complete", 12, 6)
	elif story_arc == 6 and has_arc_flag("arc6_trepuhokos_done") and has_arc_flag("arc6_mirror_called") and has_arc_flag("arc6_trial_done") and has_arc_flag("barrier_finale_done"):
		_complete_arc(6, "arc6_complete", 15, 7)
	else:
		EventBus.story_arc_changed.emit(story_arc, 0)


func _complete_arc(arc_num: int, milestone_id: String, crown_bonus: int, next_arc: int) -> void:
	if not completed_arcs.has(arc_num):
		completed_arcs.append(arc_num)
	award_crown_milestone(milestone_id, crown_bonus)
	if story_arc < next_arc:
		story_arc = next_arc
	EventBus.story_arc_changed.emit(story_arc, arc_num)
	EventBus.onboarding_progression_changed.emit()
	check_achievements()


func set_sandbox_all_unlocked(enabled: bool) -> void:
	if sandbox_all_unlocked == enabled:
		return
	sandbox_all_unlocked = enabled
	sync_calendar_today(false)
	EventBus.onboarding_progression_changed.emit()
	if enabled:
		EventBus.toast_message.emit(
			"Открыта вся песочница Попухово! Все разделы, здания и игрушки доступны сразу."
		)
	else:
		EventBus.toast_message.emit(
			"Режим плавного знакомства с Попухово снова включён."
		)


func is_chapter1_quiet_forest() -> bool:
	return (not sandbox_all_unlocked) and story_arc < 2


func is_festivals_unlocked() -> bool:
	return sandbox_all_unlocked or festivals_organized


func is_festival_quest_announced() -> bool:
	return sandbox_all_unlocked or story_arc >= 3 or festivals_organized


func get_festival_prep_status() -> Dictionary:
	var step_arc: bool = story_arc >= 3
	var groomed_cnt: int = groomed_wild_popushki.size()
	var catch_best: int = int(minigame_best_scores.get("catch_trepuh", 0))
	var step_trepuhs: bool = groomed_cnt >= 2 or snowflake_quest_stage >= 3 or catch_best >= 80
	var puhraoke_best: int = int(minigame_best_scores.get("puhraoke", 0))
	var step_rehearsal: bool = puhraoke_best >= 5 or orchestra_performances >= 1
	var cooked_cnt: int = culinary_total_cooked + crafted_recipes.size()
	var step_feast: bool = culinary_total_cooked >= 2 or pie_festival_quest_stage >= 2 or crafted_recipes.size() >= 2
	var done: bool = festivals_organized
	var ready: bool = step_arc and step_trepuhs and step_rehearsal and step_feast and not done
	return {
		"announced": is_festival_quest_announced(),
		"step_arc": step_arc,
		"step_trepuhs": step_trepuhs,
		"groomed_count": groomed_cnt,
		"step_rehearsal": step_rehearsal,
		"puhraoke_best": puhraoke_best,
		"orchestra_count": orchestra_performances,
		"step_feast": step_feast,
		"cooked_count": cooked_cnt,
		"step_friends": step_trepuhs,
		"step_treat": step_feast,
		"met_count": groomed_cnt,
		"ready": ready,
		"done": done,
	}


func unlock_village_festivals() -> bool:
	if festivals_organized:
		return false
	var st: Dictionary = get_festival_prep_status()
	if not bool(st["ready"]) and not sandbox_all_unlocked:
		return false
	festivals_organized = true
	festival_active = true
	festival_celebrated = true
	award_crown_milestone("organize_first_festival", 5)
	sync_calendar_today(false)
	EventBus.festival_changed.emit(true)
	EventBus.onboarding_progression_changed.emit()
	EventBus.toast_message.emit(
		"★ СЮРПРИЗ! Благодаря тебе Веселух и Суетун открыли Первый Пухстеваль! Отныне в Попухово оживают сезонные праздники и дни рождения!"
	)
	return true


func has_seen_why_tip(tip_id: String) -> bool:
	return tip_id.is_empty() or seen_why_tips.has(tip_id)


func mark_why_tip_seen(tip_id: String) -> void:
	if tip_id.is_empty() or seen_why_tips.has(tip_id):
		return
	seen_why_tips.append(tip_id)
	EventBus.onboarding_progression_changed.emit()


func is_nest_unlocked(nest_id: String) -> bool:
	if sandbox_all_unlocked:
		return true
	match nest_id:
		"kindergarten":
			return true
		"royal":
			return story_arc >= 2
		"pumpkin", "greenhouse", "salon":
			return story_arc >= 2 and is_villager_met("strawberry_popuh")
		"burrow", "post":
			return story_arc >= 2 and is_villager_met("blueberry_popuh")
		"herbalist":
			return story_arc >= 2 and is_villager_met("healer_popuh")
		"stump_bakery":
			return story_arc >= 3 or (story_arc >= 2 and has_arc_flag("arc2_swamp_talked"))
		"school":
			return story_arc >= 3 or (story_arc >= 2 and is_villager_met("mint_popuh"))
		"wigwam":
			return story_arc >= 3
		_:
			return story_arc >= 2


func get_nest_lock_hint(nest_id: String) -> String:
	match nest_id:
		"royal":
			return "Ещё не время… Твоё Королевское гнёздышко откроется после спасения Снежинки!"
		"pumpkin", "greenhouse", "salon":
			return "Ещё не время… Познакомься с Клубничной попушечкой на южном лугу — после этого откроются её гнёздышко и Оранжерея!"
		"burrow", "post":
			return "Ещё не время… Познакомься с Черничным попушком неподалёку — он откроет свою Кладовую и Гнездо-почту!"
		"herbalist":
			return "Ещё не время… Познакомься с Лечебным попухом — и он пригласит тебя в своё травяное гнёздышко!"
		"stump_bakery":
			return "Ещё не время… Пекарня откроется со временем, после знакомства с Хозяином Болот!"
		"school":
			return "Ещё не время… Познакомься с Мятным попушком, и он пригласит тебя на уроки в Школу!"
		"wigwam":
			return "Ещё не время… Вигвам духов откроется после выполнения заданий Главы II."
		_:
			return "Ещё не время… Это местечко откроется со временем, после выполнения задания или знакомства с хозяином!"


func is_feature_unlocked(feature_id: String) -> bool:
	if sandbox_all_unlocked:
		return true
	match feature_id:
		"flight", "controls_help":
			return true
		"needs_bars", "hotbar", "groom_action", "nap_action":
			return story_stage >= 1 or story_arc >= 2
		"puff_action", "journal":
			return story_stage >= 2 or story_arc >= 2
		"mail", "buttons", "menu_drawer", "photo", "album", "calendar", "music_box":
			return story_arc >= 2
		"salon", "greenhouse":
			return story_arc >= 2 and is_villager_met("strawberry_popuh")
		"orders":
			return story_arc >= 2 and is_villager_met("blueberry_popuh")
		"school":
			return story_arc >= 3 or (story_arc >= 2 and is_villager_met("mint_popuh"))
		"hot_springs":
			return story_arc >= 3 or (story_arc >= 2 and is_villager_met("solar_popuh"))
		"recipes":
			return story_arc >= 3 or (story_arc >= 2 and (has_arc_flag("arc2_swamp_coffee_asked") or has_arc_flag("arc2_swamp_talked")))
		"valley_map":
			return story_arc >= 3 or has_arc_flag("arc2_swamp_talked")
		"culinary", "bakery", "ice_cream", "cellar", "fishing", "minigames_hub", "catch_trepuh":
			return story_arc >= 3 or (story_arc >= 2 and has_arc_flag("arc2_swamp_talked"))
		"gazette", "fair", "wind_rings", "sandbox", "flock", "upgrades", "museum", "mischief", "lilac", "wigwam", "council", "orchestra", "belyash":
			return story_arc >= 3
		"vn_chronicle":
			return story_arc >= 3 or not vn_choices.is_empty()
		"nest_build":
			return story_arc >= 4 and has_arc_flag("gnezdyuh_build_tutorial_done")
		"nursery", "don", "lore", "dungeon", "human_edge":
			return story_arc >= 4
		"almanac":
			return story_arc >= 5 or is_coronated() or TimeSystem.year >= 2
		"rose_kingdom":
			return story_arc >= 5
		_:
			return true


func get_feature_lock_hint(feature_id: String) -> String:
	match feature_id:
		"journal":
			return "Ещё не время — Мухвник откроется чуть позже, когда соберёшь первые 3 ягодки!"
		"sandbox":
			return "Ещё не время — Песочница и игрушки откроются со временем, после выполнения заданий Главы II!"
		"salon":
			return "Ещё не время — познакомься с Клубничной попушечкой на южном лугу, и Салон «Пухмух» откроется!"
		"greenhouse":
			return "Ещё не время — познакомься с Клубничной попушечкой, и она откроет тебе Оранжерею!"
		"school":
			return "Ещё не время — познакомься с Мятным попушком, и он пригласит тебя на уроки в Школу!"
		"hot_springs":
			return "Ещё не время — познакомься с Солнечным банщиком, и Горячие источники откроются!"
		"recipes":
			return "Ещё не время — Рецептная и печка у Гнездюха откроются, когда Хозяин Болот попросит сварить «Кофе с мятой»!"
		"valley_map":
			return "Карты долины пока нет — её подарит Хозяин Болот, когда вы познакомитесь!"
		"culinary", "bakery", "ice_cream", "cellar":
			return "Ещё не время — пекарня, кладовая и большая кухня откроются со временем, после истории Хозяина Болот!"
		"fishing":
			return "Ещё не время — пруд и рыбалка откроются со временем, после знакомства с Хозяином Болот!"
		"orders":
			return "Ещё не время — доска заказов откроется после знакомства с Черничным попушком у Кладовой!"
		"gazette":
			return "Ещё не время — «Вестник Попухово» и поручения дня откроются после выполнения заданий Главы II!"
		"fair":
			return "Ещё не время — Утренняя пух-ярмарка откроется со временем, в Главе III!"
		"wind_rings":
			return "Ещё не время — воздушные кольца ветра для лётных тренировок откроются в Главе III!"
		"nest_build":
			return "Ещё не время — обустроить своё гнёздышко сможешь после завершения Главы III и обучения у Гнездюха!"
		"nursery":
			return "Ещё не время — Детский попуховый сад откроется со временем, после заданий в Терновой чаще!"
		"lore":
			return "Ещё не время — Хроники, Театр и Библиотека откроются со временем, по ходу главных заданий!"
		"human_edge":
			return "Ещё не время — тропа за Барьер откроется со временем, когда окрепнет твоя Корона!"
		"almanac":
			return "Ещё не время — Летопись Года откроется со временем, когда появятся первые большие подвиги!"
		"minigames_hub", "catch_trepuh":
			return "Ещё не время — мини-игры откроются со временем, после знакомства с Хозяином Болот!"
		"wigwam":
			return "Ещё не время — духи в Вигваме пригласят тебя со временем, после заданий Главы II."
		"museum":
			return "Ещё не время — Зал Чудес откроется со временем, после заданий Главы II!"
		"flock":
			return "Ещё не время — колокольчик Стайки зазвенит со временем, когда появятся верные друзья."
		"mischief", "lilac", "council", "orchestra", "belyash":
			return "Ещё не время — это деревенское приключение откроется со временем, после заданий Главы II!"
		"don":
			return "Ещё не время — мастерская Дона откроется со временем, после заданий в Терновой чаще!"
		"dungeon":
			return "Ещё не время — путь в Подземное Попухово откроется со временем, по ходу сюжета."
		"rose_kingdom":
			return "Ещё не время — путь к Замку Розового Камня откроется в старших главах сюжета."
		_:
			return "Ещё не время — это откроется со временем, после выполнения сюжетных заданий (или через песочницу в паузе)."


func mark_cutscene_seen(cutscene_id: String) -> void:
	var was_coronated := is_coronated()
	if not seen_cutscenes.has(cutscene_id):
		seen_cutscenes.append(cutscene_id)
	if cutscene_id == "royal_coronation" and (not was_coronated or is_coronated()):
		EventBus.coronation_state_changed.emit(true)


func is_snezhinka_missing_snowflake() -> bool:
	return snowflake_quest_stage == 1 or snowflake_quest_stage == 2


func advance_poetry_quest(new_stage: int, clue_id: String = "") -> void:
	var changed := false
	if not clue_id.is_empty() and not poetry_clues.has(clue_id):
		poetry_clues.append(clue_id)
		changed = true
	if new_stage > poetry_quest_stage:
		poetry_quest_stage = new_stage
		changed = true
		if poetry_quest_stage == 5:
			award_crown_milestone("quest_poetry_solved", 6)
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_POETRY_SOLVED"))
	if changed:
		EventBus.side_quest_changed.emit("poetry", poetry_quest_stage)
		check_achievements()


func wash_healer_trepuh() -> void:
	if healer_washed:
		return
	healer_washed = true
	award_crown_milestone("wash_healer_trepuh", 4)
	EventBus.side_quest_changed.emit("healer", 1)
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_HEALER_WASHED"))


func is_wild_trepuh_species(species_id: String) -> bool:
	return WILD_TREPUH_SPECIES.has(species_id)


func is_wild_popushok_groomed(species_id: String) -> bool:
	return groomed_wild_popushki.has(species_id)


func get_groomed_wild_count() -> int:
	return groomed_wild_popushki.size()


func get_owned_care_items() -> Array[String]:
	var owned: Array[String] = []
	for cid in CARE_ITEMS:
		if int(inventory.get(cid, 0)) > 0:
			owned.append(cid)
	return owned


func groom_wild_popushok(species_id: String, care_item_id: String) -> Dictionary:
	if not is_wild_trepuh_species(species_id) or is_wild_popushok_groomed(species_id):
		return {"ok": false}
	if not CARE_ITEMS.has(care_item_id) or int(inventory.get(care_item_id, 0)) <= 0:
		return {"ok": false}

	inventory[care_item_id] = int(inventory.get(care_item_id, 0)) - 1
	groomed_wild_popushki.append(species_id)
	_inc_year_stat("trepuhs", 1)

	var h_bonus := 3 if care_item_id == "silk_shampoo" else 2
	var new_hearts := add_villager_hearts(species_id, h_bonus)
	award_crown_milestone("groom_wild_" + species_id, 2)
	restore_groom(15.0)
	change_fluffiness(10)

	if species_id in ["bramble_trepuh", "plum_trepuh", "pine_trepuh", "grove_trepuh", "sleepy_trepuh"]:
		mark_arc_flag("arc3_trepuh_talked")

	var all_done := groomed_wild_popushki.size() >= WILD_TREPUH_SPECIES.size()
	if all_done:
		award_crown_milestone("groom_all_wild_7", 5)
		if not unlocked_nest_decor.has("decor_wild_wreath"):
			unlocked_nest_decor.append("decor_wild_wreath")

	var reply_key := "DLG_GROOM_REPLY_" + species_id.to_upper()
	var reply := DataRegistry.loc(reply_key)
	if reply == reply_key:
		reply = DataRegistry.loc("DLG_GROOM_REPLY_DEFAULT")

	var pop_def := DataRegistry.get_popushok(species_id)
	var pop_name := DataRegistry.loc(str(pop_def.get("name_key", species_id)))
	EventBus.item_collected.emit(care_item_id, 0)
	EventBus.wild_popushok_groomed.emit(species_id, care_item_id)
	if all_done:
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_WILD_GROOM_ALL_7"))
	else:
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_WILD_GROOM_ONE") % [pop_name, groomed_wild_popushki.size(), WILD_TREPUH_SPECIES.size()])
	check_achievements()

	return {
		"ok": true,
		"species_id": species_id,
		"care_item": care_item_id,
		"hearts": new_hearts,
		"hearts_delta": h_bonus,
		"groomed_count": groomed_wild_popushki.size(),
		"all_done": all_done,
		"reply": reply,
	}


func advance_snowflake_quest(new_stage: int) -> void:
	if new_stage <= snowflake_quest_stage:
		return
	snowflake_quest_stage = new_stage
	if snowflake_quest_stage == 2:
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_SNOWFLAKE_FOUND"))
	elif snowflake_quest_stage == 3:
		award_crown_milestone("quest_snowflake_returned", 6)
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_SNOWFLAKE_RETURNED"))
	EventBus.side_quest_changed.emit("snowflake", snowflake_quest_stage)
	check_achievements()


func advance_fire_spring_quest(new_stage: int) -> void:
	if new_stage <= fire_spring_quest_stage:
		return
	fire_spring_quest_stage = new_stage
	if fire_spring_quest_stage == 2:
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_FIRE_SPRING_WARMED"))
	elif fire_spring_quest_stage == 3:
		award_crown_milestone("quest_fire_spring", 6)
		add_villager_hearts("fire_popuh", 2)
		if not unlocked_nest_decor.has("decor_ruby_lantern"):
			unlocked_nest_decor.append("decor_ruby_lantern")
		add_item("mint_balm", 2, true)
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_FIRE_SPRING_DONE"))
	EventBus.side_quest_changed.emit("fire_spring", fire_spring_quest_stage)
	check_achievements()


func can_bake_festival_pie() -> bool:
	return (int(inventory.get("strawberry", 0)) >= 2 and int(inventory.get("blueberry", 0)) >= 2) \
		or int(inventory.get("berry_pie", 0)) >= 1 \
		or int(inventory.get("strawberry_cake", 0)) >= 1


func advance_pie_festival_quest(new_stage: int) -> void:
	if new_stage <= pie_festival_quest_stage:
		return
	pie_festival_quest_stage = new_stage
	if pie_festival_quest_stage == 2:
		if int(inventory.get("strawberry_cake", 0)) <= 0:
			if int(inventory.get("berry_pie", 0)) >= 1:
				inventory["berry_pie"] = int(inventory.get("berry_pie", 0)) - 1
				EventBus.item_collected.emit("berry_pie", 0)
			elif int(inventory.get("strawberry", 0)) >= 2 and int(inventory.get("blueberry", 0)) >= 2:
				inventory["strawberry"] = int(inventory.get("strawberry", 0)) - 2
				inventory["blueberry"] = int(inventory.get("blueberry", 0)) - 2
				EventBus.item_collected.emit("strawberry", 0)
			add_item("strawberry_cake", 1, true)
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_PIE_FESTIVAL_BAKED"))
	elif pie_festival_quest_stage == 3:
		if int(inventory.get("strawberry_cake", 0)) >= 1:
			inventory["strawberry_cake"] = int(inventory.get("strawberry_cake", 0)) - 1
			EventBus.item_collected.emit("strawberry_cake", 0)
		award_crown_milestone("quest_pie_festival", 6)
		add_villager_hearts("royal_popuh", 2)
		add_villager_hearts("strawberry_popuh", 2)
		set_festival_active(true)
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_PIE_FESTIVAL_DONE"))
	EventBus.side_quest_changed.emit("pie_festival", pie_festival_quest_stage)
	check_achievements()


func advance_school_book_quest(new_stage: int) -> void:
	if new_stage <= school_book_quest_stage:
		return
	school_book_quest_stage = new_stage
	if school_book_quest_stage == 2:
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_SCHOOL_BOOK_FOUND"))
	elif school_book_quest_stage == 3:
		award_crown_milestone("quest_school_book", 5)
		add_villager_hearts("mint_popuh", 2)
		add_item("silk_shampoo", 2, true)
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_SCHOOL_BOOK_DONE"))
	EventBus.side_quest_changed.emit("school_book", school_book_quest_stage)
	check_achievements()


func share_one_berry() -> String:
	var ordered := ["strawberry", "cloudberry", "blueberry", "raspberry", "cranberry", "currant", "lingonberry", "gooseberry", "pea"]
	for item_id in ordered:
		if int(inventory.get(item_id, 0)) > 0:
			inventory[item_id] = int(inventory[item_id]) - 1
			EventBus.item_collected.emit(item_id, 0)
			return item_id
	for k in inventory.keys():
		var iid := str(k)
		if int(inventory.get(iid, 0)) > 0:
			inventory[iid] = int(inventory[iid]) - 1
			EventBus.item_collected.emit(iid, 0)
			return iid
	return ""


func eat_first_berry() -> void:
	for slot_id in get_hotbar_slots():
		if not slot_id.is_empty() and use_item(slot_id):
			return
	var ordered := ["cloudberry", "strawberry", "blueberry", "raspberry", "cranberry", "currant", "lingonberry", "gooseberry", "pea", "hazelnut"]
	for item_id in ordered:
		if int(inventory.get(item_id, 0)) > 0 and use_item(item_id):
			return
	for item_id in DataRegistry.items.keys():
		var iid := str(item_id)
		if int(inventory.get(iid, 0)) > 0 and use_item(iid):
			return
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_NO_BERRIES"))


func eat_item(item_id: String) -> void:
	use_item(item_id)


func use_item(item_id: String) -> bool:
	if int(inventory.get(item_id, 0)) <= 0:
		return false
	var item_def := DataRegistry.get_item(item_id)
	if not bool(item_def.get("usable", true)):
		return false
	if item_id == "mint_coffee" and is_swamp_coffee_quest_active() and int(inventory.get(item_id, 0)) <= 1:
		EventBus.toast_message.emit("Этот горячий «Кофе с мятой» лучше сначала отнести Хозяину Болот у западного барьера!")
		return false

	inventory[item_id] = int(inventory[item_id]) - 1
	var is_fruit := is_raw_fruit_item(item_id, item_def)
	var is_soothing_tea := is_soothing_infusion_item(item_id, item_def)
	var item_name := DataRegistry.loc(str(item_def.get("name_key", item_id)))

	if bool(item_def.get("is_mystery_bundle", false)):
		var reward_label := _open_mystery_bundle()
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_MYSTERY_OPEN") % reward_label)
		EventBus.item_collected.emit(item_id, 0)
		EventBus.item_eaten.emit(item_id)
		return true

	if is_fruit:
		fruit_streak += 1
		_fruit_digest_timer = 0.0
		if fruit_streak >= 3:
			# Canon biology rule: 3 raw fruits in a row -> gentle bellyache (45s) + fluffiness -4
			bellyache_timer = BELLYACHE_MAX_SEC
			fruit_streak = 0
			restore_hunger(8.0)
			change_fluffiness(-4)
			_emit_biology_status_changed()
			EventBus.toast_message.emit("Ой-ой, 3 ягодки подряд — заболел животик (−18% скорости на 45с)! Снимают: зелёный горошек, мятный чай, мягкий мох или сон.")
		else:
			restore_hunger(float(item_def.get("hunger", 26.0)))
			restore_energy(float(item_def.get("energy", 6.0)))
			var delta := int(item_def.get("fluff_delta", 10))
			if is_well_rested() and delta > 0:
				delta = int(round(float(delta) * 1.5))
			change_fluffiness(delta)
			if fruit_streak == 2:
				EventBus.toast_message.emit("Вкусно! (2/3 ягодки подряд — ещё одна сразу и заболит животик; чай, блюдо или горошек сбрасывают счётчик)")
			else:
				EventBus.toast_message.emit(DataRegistry.loc("TOAST_ATE_BERRY"))
	else:
		var is_dish: bool = str(item_def.get("category", "")) == "dish"
		var winter_pantry_bonus: bool = is_dish and TimeSystem.season_id == "winter" and int(get_winter_pantry_summary().get("readiness_pct", 0)) >= 50
		var is_warm_dish := is_dish or bool(item_def.get("resets_streak", false)) or is_soothing_tea
		if is_warm_dish or bool(item_def.get("is_pea", false)):
			fruit_streak = 0
		var hg := float(item_def.get("hunger", 0.0))
		if winter_pantry_bonus and hg > 0.0:
			hg = roundf(hg * 1.25)
		var eg := float(item_def.get("energy", 0.0))
		var gg := float(item_def.get("groom", 0.0))
		var cg := float(item_def.get("cleanliness", 0.0))
		if hg > 0.0:
			restore_hunger(hg)
		if eg > 0.0:
			restore_energy(eg)
		if gg > 0.0:
			restore_groom(gg)
		if cg > 0.0:
			restore_cleanliness(cg)
		var delta := int(item_def.get("fluff_delta", 0))
		var dish_stars := 0
		if is_dish:
			dish_stars = get_dish_best_stars(item_id)
			if dish_stars == 2:
				delta += 5
			elif dish_stars >= 3:
				delta += 11
			if item_id == "custom_royal_cake" and not str(custom_cake_spec.get("title", "")).strip_edges().is_empty():
				item_name = str(custom_cake_spec.get("title", item_name)).strip_edges()
		if winter_pantry_bonus and delta > 0:
			delta = int(round(float(delta) * 1.25))
		if is_well_rested() and delta > 0:
			delta = int(round(float(delta) * 1.5))
		if delta != 0:
			change_fluffiness(delta)
		var crown_b := int(item_def.get("crown_bonus", 0))
		if crown_b > 0:
			add_crown_progress(crown_b)
		var cured := bool(item_def.get("cures_trepuh", false))
		var cured_biology_toast := false
		var cured_pea_toast := false
		if is_soothing_tea:
			var had_ailment := bellyache_timer > 0.0 or fluff_stress_timer > 0.0
			bellyache_timer = 0.0
			fluff_stress_timer = 0.0
			_weather_paw_accum = 0.0
			if had_ailment:
				change_fluffiness(6)
				_emit_biology_status_changed()
				cured_biology_toast = true
		elif bool(item_def.get("is_pea", false)):
			if bellyache_timer > 0.0:
				bellyache_timer = 0.0
				_emit_biology_status_changed()
				cured_pea_toast = true
		elif cured:
			fruit_streak = 0
			cleanliness = maxf(cleanliness, 80.0)
			if fluffiness < 75:
				change_fluffiness(75 - fluffiness)
			if fluff_stress_timer > 0.0:
				fluff_stress_timer = 0.0
				_weather_paw_accum = 0.0
				_emit_biology_status_changed()
		elif is_warm_dish and bellyache_timer > 0.0:
			bellyache_timer = maxf(0.0, bellyache_timer - 15.0)
			_emit_biology_status_changed()
		var wr := float(item_def.get("well_rested_sec", 0.0))
		if wr > 0.0:
			well_rested_timer = maxf(well_rested_timer, wr)
			EventBus.well_rested_changed.emit(true, well_rested_timer)
		var sb_id := str(item_def.get("sandbox_buff", ""))
		var sb_sec := float(item_def.get("sandbox_buff_sec", 0.0))
		var emitted_sb_toast := false
		if not sb_id.is_empty() and sb_sec > 0.0:
			sandbox_buff_id = sb_id
			sandbox_buff_timer = sb_sec
			_sandbox_buff_broadcast_accum = 0.0
			EventBus.sandbox_buff_changed.emit(sandbox_buff_id, sandbox_buff_timer)
			if sb_id == "speed_cookie":
				EventBus.toast_message.emit(DataRegistry.loc("TOAST_SANDBOX_SPEED"))
				emitted_sb_toast = true
			elif sb_id == "fizz_bubbles":
				EventBus.toast_message.emit(DataRegistry.loc("TOAST_SANDBOX_FIZZ"))
				emitted_sb_toast = true
			elif sb_id == "prickly_hair":
				EventBus.toast_message.emit(DataRegistry.loc("TOAST_SANDBOX_PRICKLY"))
				emitted_sb_toast = true
		if cured_biology_toast:
			EventBus.toast_message.emit("Тёплый отвар согрел животик — снова легко и пушисто!")
		elif cured_pea_toast:
			EventBus.toast_message.emit("Зелёный горошек успокоил животик — снова легко и пушисто!")
		elif cured:
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_CURED_TREPUH") % item_name)
		elif emitted_sb_toast:
			pass
		elif bool(item_def.get("is_pea", false)):
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_ATE_PEA"))
		elif dish_stars >= 2 and winter_pantry_bonus:
			EventBus.toast_message.emit("❄ %s · %s · Зимняя кладовая +25%% (+%d пушёности)!" % [item_name, get_dish_quality_label(dish_stars), delta])
		elif dish_stars >= 2:
			EventBus.toast_message.emit("%s · %s (+%d пушёности)!" % [item_name, get_dish_quality_label(dish_stars), delta])
		elif winter_pantry_bonus:
			EventBus.toast_message.emit("❄ %s · Зимняя кладовая +25%% (+%d пушёности)!" % [item_name, delta])
		else:
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_USED_ITEM") % item_name)

	_emit_needs()
	EventBus.item_eaten.emit(item_id)
	return true


func can_craft(recipe_id: String) -> bool:
	var rec := DataRegistry.get_recipe(recipe_id)
	if rec.is_empty():
		return false
	var ings: Dictionary = rec.get("ingredients", {})
	for ing_k in ings.keys():
		var iid := str(ing_k)
		var req := int(ings[ing_k])
		if int(inventory.get(iid, 0)) < req:
			return false
	return true


func is_recipe_crafted(recipe_id: String) -> bool:
	return crafted_recipes.has(recipe_id)


func craft_recipe(recipe_id: String, at_station: bool = false) -> Dictionary:
	var rec := DataRegistry.get_recipe(recipe_id)
	if rec.is_empty() or not can_craft(recipe_id):
		return {"ok": false}
	var ings: Dictionary = rec.get("ingredients", {})
	for ing_k in ings.keys():
		var iid := str(ing_k)
		inventory[iid] = int(inventory.get(iid, 0)) - int(ings[ing_k])
	var result_item := str(rec.get("result_item", recipe_id))
	var station := str(rec.get("station", "camp"))
	var amount := int(rec.get("result_count", 1))
	var got_bonus := false
	if at_station and station != "camp" and randf() < 0.15:
		amount += 1
		got_bonus = true
	var rdef := DataRegistry.get_item(result_item)
	var pie_day_bonus: bool = daily_event_id == "pie_day" and (str(rdef.get("category", "")) == "dish" or station == "bakery")
	if pie_day_bonus:
		amount += 1
		got_bonus = true
		add_rainbow_buttons(1)
	inventory[result_item] = int(inventory.get(result_item, 0)) + amount
	if not result_item.is_empty() and not discovered_items.has(result_item):
		discovered_items.append(result_item)
	_inc_year_stat("dishes", 1)

	var is_first := not crafted_recipes.has(recipe_id)
	if is_first:
		crafted_recipes.append(recipe_id)
		var crown_b := int(rec.get("crown_first_bonus", 2))
		if crown_b > 0:
			award_crown_milestone("craft_recipe_" + recipe_id, crown_b)

	var rname := DataRegistry.loc(str(rdef.get("name_key", result_item)))
	EventBus.item_collected.emit(result_item, amount)
	EventBus.item_crafted.emit(recipe_id, result_item, amount, is_first)
	if recipe_id == "mint_coffee" and is_swamp_coffee_quest_active():
		EventBus.toast_message.emit("★ Горячий «Кофе с мятой» готов! Отнеси кружку Хозяину Болот у западного барьера!")
	elif pie_day_bonus:
		EventBus.toast_message.emit("★ День румяных пирогов: %s ×%d и +1 Радужная пуговка!" % [rname, amount])
	else:
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_CRAFTED_BONUS" if got_bonus else "TOAST_CRAFTED") % rname)
	check_achievements()
	return {"ok": true, "result_item": result_item, "amount": amount, "bonus": got_bonus, "first_time": is_first}


func is_hotbar_pinned(item_id: String) -> bool:
	return hotbar_pinned.has(item_id)


func toggle_hotbar_pin(item_id: String) -> bool:
	var item_def := DataRegistry.get_item(item_id)
	if not bool(item_def.get("usable", true)):
		return false
	if item_id == "mint_coffee" and is_swamp_coffee_quest_active() and int(inventory.get(item_id, 0)) <= 1:
		EventBus.toast_message.emit("Этот горячий «Кофе с мятой» лучше сначала отнести Хозяину Болот у западного барьера!")
		return false
	while hotbar_pinned.size() < 6:
		hotbar_pinned.append("")
	var existing := hotbar_pinned.find(item_id)
	if existing >= 0:
		hotbar_pinned[existing] = ""
		EventBus.hotbar_changed.emit()
		return false
	for i in range(6):
		if hotbar_pinned[i].is_empty():
			hotbar_pinned[i] = item_id
			EventBus.hotbar_changed.emit()
			return true
	# All 6 slots pinned -> replace slot 5
	hotbar_pinned[5] = item_id
	EventBus.hotbar_changed.emit()
	return true


func _build_unpinned_hotbar_pool(used: Dictionary) -> Array[String]:
	var berries: Array[String] = []
	var dishes: Array[String] = []
	var crafts: Array[String] = []
	var others: Array[String] = []
	for k in inventory.keys():
		var iid := str(k)
		if used.has(iid) or int(inventory[k]) <= 0:
			continue
		var def := DataRegistry.get_item(iid)
		if def.is_empty() or not bool(def.get("usable", true)):
			continue
		var cat := str(def.get("category", "berry"))
		if cat == "berry":
			berries.append(iid)
		elif cat == "dish":
			dishes.append(iid)
		elif cat == "craft":
			crafts.append(iid)
		else:
			others.append(iid)
	dishes.sort()
	crafts.sort()
	others.sort()
	var berry_pref := ["cloudberry", "strawberry", "blueberry", "raspberry", "cranberry", "currant", "lingonberry", "gooseberry", "pea"]
	var sorted_berries: Array[String] = []
	for b in berry_pref:
		if berries.has(b):
			sorted_berries.append(b)
	berries.sort()
	for b in berries:
		if not sorted_berries.has(b):
			sorted_berries.append(b)
	var candidates: Array[String] = []
	candidates.append_array(sorted_berries)
	candidates.append_array(dishes)
	candidates.append_array(crafts)
	candidates.append_array(others)
	return candidates


func get_all_hotbar_candidates() -> Array[String]:
	while hotbar_pinned.size() < 6:
		hotbar_pinned.append("")
	var out: Array[String] = []
	var used: Dictionary = {}
	for i in range(6):
		var pid := hotbar_pinned[i]
		if not pid.is_empty() and not used.has(pid) and int(inventory.get(pid, 0)) > 0:
			var def := DataRegistry.get_item(pid)
			if not def.is_empty() and bool(def.get("usable", true)):
				out.append(pid)
				used[pid] = true
	out.append_array(_build_unpinned_hotbar_pool(used))
	return out


func get_hotbar_page_count(page_size: int = 6) -> int:
	var ps := maxi(1, page_size)
	var total := get_all_hotbar_candidates().size()
	return maxi(1, int(ceil(float(total) / float(ps))))


func get_hotbar_slots(page: int = 0, page_size: int = 6) -> Array[String]:
	var ps := maxi(1, page_size)
	while hotbar_pinned.size() < 6:
		hotbar_pinned.append("")
	var page0_slots: Array[String] = []
	page0_slots.resize(ps)
	for i in range(ps):
		page0_slots[i] = ""
	var used: Dictionary = {}
	var pinned_count := 0
	for i in range(mini(ps, 6)):
		var pid := hotbar_pinned[i]
		if not pid.is_empty() and not used.has(pid) and int(inventory.get(pid, 0)) > 0:
			var def := DataRegistry.get_item(pid)
			if not def.is_empty() and bool(def.get("usable", true)):
				page0_slots[i] = pid
				used[pid] = true
				pinned_count += 1

	var unpinned := _build_unpinned_hotbar_pool(used)
	var free_p0 := maxi(0, ps - pinned_count)
	var clamped_page := clampi(page, 0, get_hotbar_page_count(ps) - 1)
	if clamped_page == 0:
		var u_idx := 0
		for i in range(ps):
			if page0_slots[i].is_empty() and u_idx < unpinned.size():
				page0_slots[i] = unpinned[u_idx]
				u_idx += 1
		return page0_slots

	var out: Array[String] = []
	out.resize(ps)
	var start_idx := free_p0 + (clamped_page - 1) * ps
	for i in range(ps):
		var idx := start_idx + i
		out[i] = unpinned[idx] if idx < unpinned.size() else ""
	return out


func canonical_villager_id(species_id: String) -> String:
	if species_id == "healer_trepuh":
		return "healer_popuh"
	if species_id == "snezhik_nostar":
		return "snezhik"
	if species_id == "wild_trepuh":
		return "snezhik" if is_snezhinka_rescued() else "wild_trepuh"
	return species_id


func get_villager_hearts(species_id: String) -> int:
	var vid := canonical_villager_id(species_id)
	return clampi(int(villager_hearts.get(vid, 0)), 0, 5)


func get_discovered_favorites(species_id: String) -> Array:
	var vid := canonical_villager_id(species_id)
	var arr: Variant = discovered_favorites.get(vid, [])
	return arr as Array if typeof(arr) == TYPE_ARRAY else []


func add_villager_hearts(species_id: String, delta: int) -> int:
	if delta > 0:
		mark_villager_met(species_id, true)
	var vid := canonical_villager_id(species_id)
	var cur := get_villager_hearts(vid)
	var next_v := clampi(cur + delta, 0, 5)
	villager_hearts[vid] = next_v
	_notify_newly_unlocked_wardrobe_for_hearts(vid, cur, next_v)
	if cur < 5 and next_v >= 5:
		if award_crown_milestone("best_friend_" + vid, 3):
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_BEST_FRIEND"))
		for d: Dictionary in DataRegistry.nest_decor:
			if str(d.get("source_type", "")) == "friendship" and str(d.get("villager", "")) == vid:
				var did := str(d.get("id", ""))
				if not did.is_empty() and not unlocked_nest_decor.has(did):
					unlocked_nest_decor.append(did)
					var dname := DataRegistry.loc(str(d.get("name_key", did)))
					EventBus.toast_message.emit(DataRegistry.loc("TOAST_DECOR_UNLOCKED") % dname)
	EventBus.friendship_changed.emit(vid, next_v, delta)
	check_achievements()
	return next_v


func give_gift_to_villager(species_id: String, item_id: String) -> Dictionary:
	if int(inventory.get(item_id, 0)) <= 0:
		return {"ok": false}
	inventory[item_id] = int(inventory[item_id]) - 1
	return _deliver_gift_to_villager(species_id, item_id, "")


func give_wrapped_gift_to_villager(species_id: String, wrap_uid: String) -> Dictionary:
	var found_idx := -1
	for i in range(wrapped_gifts.size()):
		if str(wrapped_gifts[i].get("uid", "")) == wrap_uid:
			found_idx = i
			break
	if found_idx < 0:
		return {"ok": false}
	var entry: Dictionary = wrapped_gifts[found_idx]
	wrapped_gifts.remove_at(found_idx)
	var item_id := str(entry.get("item_id", ""))
	var wrap_style := str(entry.get("wrap_style", "wrap_berry_bow"))
	return _deliver_gift_to_villager(species_id, item_id, wrap_style)


func _deliver_gift_to_villager(species_id: String, item_id: String, wrap_style: String) -> Dictionary:
	var vid := canonical_villager_id(species_id)
	var is_wrapped := not wrap_style.is_empty()
	var prefs := DataRegistry.get_villager_prefs(vid)
	var loves: Array = prefs.get("loves", []) as Array if typeof(prefs.get("loves", [])) == TYPE_ARRAY else []
	var likes: Array = prefs.get("likes", []) as Array if typeof(prefs.get("likes", [])) == TYPE_ARRAY else []

	var universal_treasures: Array[String] = [
		"birthday_cake", "river_pearl", "rainbow_pebble", "holiday_honey",
		"deep_relic_lantern", "deep_relic_crown", "deep_relic_musicbox", "star_golden_berry",
	]
	var item_gift_val: int = int(DataRegistry.get_item(item_id).get("gift_value", 0))
	var is_bday := is_villager_birthday_today(vid)
	var bday_def := DataRegistry.get_villager_birthday(vid)
	var bday_key := "%s:%d" % [vid, TimeSystem.year]
	var first_bday_gift := is_bday and not birthday_gifted_years.has(bday_key)

	var tier := "normal"
	var heart_delta := 1
	var fluff_b := 5
	var reply := str(prefs.get("normal_reply", "Спасибо за подарок, пушочек!"))

	if loves.has(item_id) or (is_bday and universal_treasures.has(item_id)) or item_id in ["birthday_cake", "river_pearl"] or item_gift_val >= 3:
		tier = "love"
		heart_delta = 2
		fluff_b = 12
		reply = str(prefs.get("love_reply", "Ох, это же моё самое любимое лакомство!!"))
		if loves.has(item_id):
			var favs := get_discovered_favorites(vid).duplicate()
			if not favs.has(item_id):
				favs.append(item_id)
			discovered_favorites[vid] = favs
		award_crown_milestone("loved_gift_" + vid, 1)
	elif likes.has(item_id) or universal_treasures.has(item_id) or item_id in ["maslenitsa_blini", "heart_candied_berry", "candy_cane", "chocolate_medal"]:
		tier = "like"
		heart_delta = 1
		fluff_b = 8
		reply = str(prefs.get("like_reply", "Ой, очень вкусно! Спасибо тебе!"))

	if is_wrapped:
		heart_delta += 1
		fluff_b += 8
		if tier == "normal":
			tier = "like"

	if daily_event_id == "cozy_tea":
		heart_delta += 1
	_inc_year_stat("gifts", 1)

	var return_gift_id := ""
	if first_bday_gift:
		birthday_gifted_years[bday_key] = true
		heart_delta = maxi(2, heart_delta * 2)
		fluff_b += 15
		award_crown_milestone("birthday_gift_" + vid, 2)
		if not bday_def.is_empty():
			var b_rep := str(bday_def.get("birthday_reply", ""))
			if not b_rep.is_empty():
				reply = b_rep
			return_gift_id = str(bday_def.get("return_gift", "rainbow_pebble"))
			if not return_gift_id.is_empty():
				add_item(return_gift_id, 1, true)
		EventBus.birthday_celebrated.emit(vid, false)
	elif is_wrapped:
		var ws_def := DataRegistry.get_wrap_style(wrap_style)
		var ws_name := str(ws_def.get("name", "праздничная лента"))
		reply = "Ах, какая красивая упаковка («%s»)! %s" % [ws_name, reply]

	var new_hearts := add_villager_hearts(vid, heart_delta)
	change_fluffiness(fluff_b)
	EventBus.item_collected.emit(item_id, 0)

	var pop_def := DataRegistry.get_popushok(vid)
	var vname := DataRegistry.loc(str(pop_def.get("name_key", vid)))
	if first_bday_gift:
		var rg_def := DataRegistry.get_item(return_gift_id)
		var rg_name := DataRegistry.loc(str(rg_def.get("name_key", return_gift_id)))
		EventBus.toast_message.emit("★ С Днём рождения, %s! ×2 ♥ · Ответный подарок: %s!" % [vname, rg_name])
	elif is_wrapped:
		EventBus.toast_message.emit("♥ %s в восторге от упакованного подарка! (+%d ♥)" % [vname, heart_delta])
	elif tier == "love":
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_GIFT_LOVE") % vname)
	elif tier == "like":
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_GIFT_LIKE") % vname)

	return {
		"ok": true,
		"tier": tier,
		"reply": reply,
		"hearts": new_hearts,
		"delta": heart_delta,
		"is_birthday": first_bday_gift,
		"wrapped": is_wrapped,
		"wrap_style": wrap_style,
		"return_gift": return_gift_id,
	}


func wrap_item_as_gift(item_id: String, wrap_style: String = "wrap_berry_bow") -> Dictionary:
	if item_id.is_empty() or int(inventory.get(item_id, 0)) <= 0:
		return {"ok": false, "reason": "no_item"}
	if wrapped_gifts.size() >= 30:
		return {"ok": false, "reason": "full"}
	var ws := DataRegistry.get_wrap_style(wrap_style)
	var style_id := wrap_style if not ws.is_empty() else "wrap_berry_bow"
	inventory[item_id] = int(inventory[item_id]) - 1
	var uid := "wg_%d" % _wrap_uid_seq
	_wrap_uid_seq += 1
	var entry: Dictionary = {
		"uid": uid,
		"item_id": item_id,
		"wrap_style": style_id,
	}
	wrapped_gifts.append(entry)
	gifts_wrapped_total += 1
	award_crown_milestone("first_wrapped_gift", 2)
	EventBus.gift_wrapped.emit(entry)
	EventBus.item_collected.emit(item_id, 0)
	var idef := DataRegistry.get_item(item_id)
	var iname := DataRegistry.loc(str(idef.get("name_key", item_id)))
	EventBus.toast_message.emit("♥ Подарок упакован: %s! (+1 ♥ при вручении)" % iname)
	return {"ok": true, "entry": entry}


func unwrap_gift(wrap_uid: String) -> bool:
	for i in range(wrapped_gifts.size()):
		if str(wrapped_gifts[i].get("uid", "")) == wrap_uid:
			var item_id := str(wrapped_gifts[i].get("item_id", ""))
			wrapped_gifts.remove_at(i)
			if not item_id.is_empty():
				add_item(item_id, 1, true)
			EventBus.gift_wrapped.emit({})
			return true
	return false


func get_active_festival_def() -> Dictionary:
	if not is_festivals_unlocked():
		return {}
	if not active_calendar_festival_id.is_empty():
		var fd := DataRegistry.get_festival(active_calendar_festival_id)
		if not fd.is_empty():
			return fd
	if festival_active:
		return DataRegistry.get_festival("puhsteval")
	return {}


func is_any_festival_active() -> bool:
	return not get_active_festival_def().is_empty()


func get_today_birthdays() -> Array[Dictionary]:
	return DataRegistry.get_birthdays_for_date(TimeSystem.season_id, TimeSystem.day_of_season)


func is_villager_birthday_today(species_id: String) -> bool:
	var vid := canonical_villager_id(species_id)
	for bd: Dictionary in get_today_birthdays():
		if str(bd.get("species_id", "")) == vid:
			return true
	return false


func is_player_birthday_today() -> bool:
	for bd: Dictionary in get_today_birthdays():
		if bool(bd.get("is_player_birthday", false)):
			return true
	return false


func has_gifted_birthday_this_year(species_id: String) -> bool:
	var vid := canonical_villager_id(species_id)
	return birthday_gifted_years.has("%s:%d" % [vid, TimeSystem.year])


func has_done_festival_activity_this_year(fest_id: String) -> bool:
	return festival_activity_done_keys.has("%s:%d" % [fest_id, TimeSystem.year])


func sync_calendar_today(announce: bool = true) -> void:
	if not is_festivals_unlocked():
		active_calendar_festival_id = ""
		EventBus.calendar_event_changed.emit("")
		EventBus.festival_changed.emit(false)
		return
	var today_fest := DataRegistry.get_festival_for_date(TimeSystem.season_id, TimeSystem.day_of_season)
	var next_fid := str(today_fest.get("id", ""))
	active_calendar_festival_id = next_fid
	if not next_fid.is_empty():
		if not celebrated_festivals.has(next_fid):
			celebrated_festivals.append(next_fid)
		if next_fid == "puhsteval":
			festival_celebrated = true
	EventBus.calendar_event_changed.emit(next_fid)
	EventBus.festival_changed.emit(is_any_festival_active())
	if announce:
		if not next_fid.is_empty():
			EventBus.toast_message.emit("★ Сегодня праздник: %s! Загляни на площадь!" % str(today_fest.get("title", "")))
		else:
			var bdays := get_today_birthdays()
			if not bdays.is_empty():
				if is_player_birthday_today():
					EventBus.toast_message.emit("★ С Днём Рождения! На площади ждёт именинный торт и открытки!")
				else:
					var first_bd: Dictionary = bdays[0]
					EventBus.toast_message.emit("♥ Сегодня %s! Подарок принесёт ×2 ♥!" % str(first_bd.get("title", "День рождения")))


func complete_festival_activity(fest_id: String) -> Dictionary:
	var fd := DataRegistry.get_festival(fest_id)
	if fd.is_empty():
		return {"ok": false}
	var key := "%s:%d" % [fest_id, TimeSystem.year]
	var already_done := festival_activity_done_keys.has(key)
	var nom := ""
	if fest_id == "fluff_contest" and not DataRegistry.contest_nominations.is_empty():
		nom = DataRegistry.contest_nominations[(TimeSystem.total_days + celebrated_festivals.size()) % DataRegistry.contest_nominations.size()]
	var reply := str(fd.get("activity_reply", "Замечательный праздник!"))
	if not nom.is_empty() and reply.contains("%s"):
		reply = reply % nom
	var awarded: Array[Dictionary] = []
	if not already_done:
		festival_activity_done_keys[key] = true
		if not celebrated_festivals.has(fest_id):
			celebrated_festivals.append(fest_id)
		var r_list: Variant = fd.get("reward_items", [])
		if typeof(r_list) == TYPE_ARRAY:
			for r_var in (r_list as Array):
				if r_var is Dictionary:
					var rd := r_var as Dictionary
					var rid := str(rd.get("id", ""))
					var amt := maxi(1, int(rd.get("amount", 1)))
					if not rid.is_empty():
						add_item(rid, amt, true)
						awarded.append({"id": rid, "amount": amt})
		var c_bonus := int(fd.get("crown_bonus", 2))
		award_crown_milestone("festival_act_" + fest_id, c_bonus)
		if celebrated_festivals.size() >= 4:
			award_crown_milestone("festival_collector_4", 3)
		change_fluffiness(15)
		AudioSystem.play_celebrate_chord()
	else:
		change_fluffiness(6)
		AudioSystem.play_bubble_pop()
	EventBus.calendar_event_changed.emit(fest_id)
	check_achievements()
	return {
		"ok": true,
		"already_done": already_done,
		"reply": reply,
		"nomination": nom,
		"rewards": awarded,
	}


func claim_player_birthday_cake() -> Dictionary:
	if not is_player_birthday_today():
		return {"ok": false}
	var already := player_birthday_claimed_years.has(TimeSystem.year)
	if not already:
		player_birthday_claimed_years.append(TimeSystem.year)
		add_item("birthday_cake", 1, true)
		add_item("holiday_honey", 1, true)
		add_item("river_pearl", 1, true)
		award_crown_milestone("player_birthday_celebrated", 3)
		change_fluffiness(25)
		restore_hunger(35.0)
		AudioSystem.play_celebrate_chord()
		EventBus.birthday_celebrated.emit("player_baby", true)
		EventBus.toast_message.emit("★ С Днём Рождения! Получен Именинный торт, Праздничный мёд и Речная жемчужина!")
	else:
		change_fluffiness(8)
		AudioSystem.play_bubble_pop()
		EventBus.toast_message.emit("♥ Вся деревня желает тебе счастливого Дня Королевского Пушения!")
	return {"ok": true, "already_claimed": already}


func ensure_active_orders() -> void:
	if DataRegistry.orders.is_empty():
		return
	var total := DataRegistry.orders.size()
	var safety := 0
	while active_order_ids.size() < mini(3, total) and safety < total * 2:
		var cand: Dictionary = DataRegistry.orders[posmod(order_cursor, total)]
		order_cursor = (order_cursor + 1) % total
		var cid := str(cand.get("id", ""))
		if not cid.is_empty() and not active_order_ids.has(cid):
			active_order_ids.append(cid)
		safety += 1


func get_active_order_for_villager(species_id: String) -> Dictionary:
	var vid := canonical_villager_id(species_id)
	for oid in active_order_ids:
		var od := DataRegistry.get_order(oid)
		if str(od.get("villager", "")) == vid:
			return od
	return {}


func can_complete_order(order_id: String) -> bool:
	if not active_order_ids.has(order_id):
		return false
	var od := DataRegistry.get_order(order_id)
	if od.is_empty():
		return false
	var req_item := str(od.get("item_id", ""))
	var req_cnt := int(od.get("count", 1))
	return int(inventory.get(req_item, 0)) >= req_cnt


func complete_order(order_id: String) -> Dictionary:
	if not can_complete_order(order_id):
		return {"ok": false}
	var od := DataRegistry.get_order(order_id)
	var req_item := str(od.get("item_id", ""))
	var req_cnt := int(od.get("count", 1))
	var vid := str(od.get("villager", ""))
	var hearts_rew := int(od.get("hearts_reward", 2))
	var crown_rew := int(od.get("crown_reward", 2))
	var bonus_item := str(od.get("reward_item", ""))
	var bonus_cnt := int(od.get("reward_count", 1))

	inventory[req_item] = int(inventory.get(req_item, 0)) - req_cnt
	completed_orders_count += 1
	_inc_year_stat("orders", 1)
	active_order_ids.erase(order_id)
	ensure_active_orders()

	add_villager_hearts(vid, hearts_rew)
	if crown_rew > 0:
		add_crown_progress(crown_rew)
	if not bonus_item.is_empty() and bonus_cnt > 0:
		add_item(bonus_item, bonus_cnt, true)

	EventBus.item_collected.emit(req_item, 0)
	EventBus.orders_changed.emit()
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_ORDER_DONE") % crown_rew)
	check_achievements()
	return {"ok": true, "order": od}


func is_nest_decor_unlocked(decor_id: String) -> bool:
	if unlocked_nest_decor.has(decor_id):
		return true
	var d := DataRegistry.get_nest_decor(decor_id)
	if d.is_empty():
		return false
	var st := str(d.get("source_type", ""))
	if st == "friendship":
		return get_villager_hearts(str(d.get("villager", ""))) >= int(d.get("hearts", 5))
	if st == "milestone" and str(d.get("milestone", "")) == "wild_groom_7":
		return get_groomed_wild_count() >= WILD_TREPUH_SPECIES.size()
	if st == "milestone" and str(d.get("milestone", "")) == "aurora_beacon":
		return has_arc_flag("arc5_beacon_lit") or awarded_crown_milestones.has("aurora_beacon")
	if st == "year_complete" or (st == "milestone" and str(d.get("milestone", "")) == "year_complete"):
		return not yearly_chronicles.is_empty() or TimeSystem.year > 1
	return false


func is_nest_decor_placed(decor_id: String) -> bool:
	return placed_nest_decor.has(decor_id)


func can_place_nest_decor(decor_id: String) -> bool:
	var d := DataRegistry.get_nest_decor(decor_id)
	if d.is_empty() or is_nest_decor_placed(decor_id):
		return false
	if is_nest_decor_unlocked(decor_id):
		return true
	if str(d.get("source_type", "")) == "craft_item":
		return int(inventory.get(str(d.get("item_id", "")), 0)) > 0
	return false


func get_nest_cozy_score() -> int:
	var total := 0
	for did in placed_nest_decor:
		var d := DataRegistry.get_nest_decor(did)
		total += int(d.get("cozy_points", 1))
	return total


func get_max_nest_cozy_score() -> int:
	var total := 0
	for d: Dictionary in DataRegistry.nest_decor:
		total += int(d.get("cozy_points", 1))
	return total


func get_nest_rest_bonus_sec() -> int:
	var total := 0
	for did in placed_nest_decor:
		var d := DataRegistry.get_nest_decor(did)
		total += int(d.get("rest_bonus_sec", 0))
	return total


func get_placed_decor_count() -> int:
	return placed_nest_decor.size()


func toggle_nest_decor(decor_id: String) -> Dictionary:
	var d := DataRegistry.get_nest_decor(decor_id)
	if d.is_empty():
		return {"ok": false}
	if is_nest_decor_placed(decor_id):
		placed_nest_decor.erase(decor_id)
		EventBus.nest_decor_changed.emit(decor_id, false)
		return {
			"ok": true,
			"placed": false,
			"cozy": get_nest_cozy_score(),
			"rest_bonus_sec": get_nest_rest_bonus_sec(),
		}
	if not can_place_nest_decor(decor_id):
		return {"ok": false}
	var st := str(d.get("source_type", ""))
	if not unlocked_nest_decor.has(decor_id):
		if st == "craft_item":
			var iid := str(d.get("item_id", ""))
			inventory[iid] = int(inventory.get(iid, 0)) - 1
			EventBus.item_collected.emit(iid, 0)
		unlocked_nest_decor.append(decor_id)
	placed_nest_decor.append(decor_id)
	if placed_nest_decor.size() >= 1:
		award_crown_milestone("nest_decor_first", 2)
	if placed_nest_decor.size() >= 4:
		award_crown_milestone("nest_decor_cozy_4", 3)
	if not DataRegistry.nest_decor.is_empty() and placed_nest_decor.size() >= DataRegistry.nest_decor.size():
		award_crown_milestone("nest_decor_full_8", 5)
	var dname := DataRegistry.loc(str(d.get("name_key", decor_id)))
	EventBus.nest_decor_changed.emit(decor_id, true)
	if not DataRegistry.nest_decor.is_empty() and placed_nest_decor.size() >= DataRegistry.nest_decor.size():
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_DECOR_FULL_8"))
	else:
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_DECOR_PLACED") % [dname, get_nest_cozy_score(), get_max_nest_cozy_score()])
	check_achievements()
	return {
		"ok": true,
		"placed": true,
		"cozy": get_nest_cozy_score(),
		"rest_bonus_sec": get_nest_rest_bonus_sec(),
	}


func _default_garden_plots() -> Array[Dictionary]:
	var arr: Array[Dictionary] = []
	for _i in range(4):
		arr.append({
			"crop": "",
			"stage": 0,
			"watered": false,
			"progress": 0.0,
			"hybrid_id": "",
			"is_giant": false,
			"fertilized": false,
			"mut_checked": false,
		})
	return arr


func _try_roll_garden_mutations(idx: int) -> void:
	if idx < 0 or idx >= garden_plots.size():
		return
	var p: Dictionary = garden_plots[idx]
	var crop := str(p.get("crop", ""))
	if crop.is_empty() or bool(p.get("mut_checked", false)):
		return
	p["mut_checked"] = true
	var watered := bool(p.get("watered", false))
	var fert := bool(p.get("fertilized", false))

	var adj_crops: Array[String] = []
	var neighs: Array = GARDEN_NEIGHBORS[idx]
	for ni_var in neighs:
		var ni := int(ni_var)
		if ni >= 0 and ni < garden_plots.size():
			var nc := str(garden_plots[ni].get("crop", ""))
			if not nc.is_empty():
				adj_crops.append(nc)

	var candidate := ""
	for rule: Dictionary in HYBRID_RULES:
		var ra := str(rule.get("a", ""))
		var rb := str(rule.get("b", ""))
		if (crop == ra and adj_crops.has(rb)) or (crop == rb and adj_crops.has(ra)):
			candidate = str(rule.get("result", ""))
			break
	if candidate.is_empty() and crop == "mint" and (TimeSystem.is_night or fert):
		candidate = "moon_clover"

	if not candidate.is_empty():
		var h_chance := 1.0 if fert else (0.68 if watered else 0.28)
		if randf() < h_chance:
			p["hybrid_id"] = candidate
			var hdef := DataRegistry.get_item(candidate)
			var hname := DataRegistry.loc(str(hdef.get("name_key", candidate)))
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_HYBRID_SPROUT") % hname)

	if watered or fert:
		var g_chance := 0.38 if fert else 0.16
		if randf() < g_chance:
			p["is_giant"] = true


func _tick_garden(delta: float) -> void:
	if garden_plots.is_empty():
		garden_plots = _default_garden_plots()
	var changed := false
	for i in range(garden_plots.size()):
		var p: Dictionary = garden_plots[i]
		var crop := str(p.get("crop", ""))
		var st := int(p.get("stage", 0))
		if crop.is_empty() or st >= 3:
			continue
		var rate := (1.0 / 34.0) if bool(p.get("fertilized", false)) else ((1.0 / 42.0) if bool(p.get("watered", false)) else (1.0 / 88.0))
		var prog := clampf(float(p.get("progress", 0.0)) + delta * rate, 0.0, 1.0)
		p["progress"] = prog
		var next_st := 3 if prog >= 0.995 else (2 if prog >= 0.45 else 1)
		if next_st != st:
			p["stage"] = next_st
			changed = true
			if next_st >= 3:
				_try_roll_garden_mutations(i)
	if changed:
		EventBus.garden_changed.emit()


func plant_garden_crop(idx: int, crop_id: String) -> bool:
	if garden_plots.is_empty():
		garden_plots = _default_garden_plots()
	if idx < 0 or idx >= garden_plots.size():
		return false
	if not str(garden_plots[idx].get("crop", "")).is_empty():
		return false
	if not crop_id in ["cloudberry", "frost_cranberry", "mint", "pea", "strawberry", "blueberry"]:
		return false
	garden_plots[idx] = {
		"crop": crop_id,
		"stage": 1,
		"watered": false,
		"progress": 0.0,
		"hybrid_id": "",
		"is_giant": false,
		"fertilized": false,
		"mut_checked": false,
	}
	EventBus.garden_changed.emit()
	return true


func water_garden_plot(idx: int) -> bool:
	if idx < 0 or idx >= garden_plots.size():
		return false
	var p: Dictionary = garden_plots[idx]
	if str(p.get("crop", "")).is_empty() or int(p.get("stage", 0)) >= 3:
		return false
	p["watered"] = true
	var prog := clampf(float(p.get("progress", 0.0)) + 0.38, 0.0, 1.0)
	p["progress"] = prog
	var next_st := 3 if prog >= 0.995 else (2 if prog >= 0.45 else 1)
	p["stage"] = next_st
	if next_st >= 3:
		_try_roll_garden_mutations(idx)
	EventBus.garden_changed.emit()
	return true


func fertilize_garden_plot(idx: int) -> bool:
	if idx < 0 or idx >= garden_plots.size():
		return false
	var p: Dictionary = garden_plots[idx]
	if str(p.get("crop", "")).is_empty() or bool(p.get("fertilized", false)):
		return false
	if get_item_count("star_dust") < 1:
		return false
	remove_item("star_dust", 1)
	p["fertilized"] = true
	p["watered"] = true
	var prog := clampf(float(p.get("progress", 0.0)) + 0.55, 0.0, 1.0)
	p["progress"] = prog
	var next_st := 3 if prog >= 0.995 else (2 if prog >= 0.45 else 1)
	p["stage"] = next_st
	if next_st >= 3:
		p["mut_checked"] = false
		_try_roll_garden_mutations(idx)
	EventBus.garden_changed.emit()
	return true


func water_all_garden_plots_from_rain() -> int:
	if garden_plots.is_empty():
		garden_plots = _default_garden_plots()
	var watered_cnt := 0
	for i in range(garden_plots.size()):
		var p: Dictionary = garden_plots[i]
		if str(p.get("crop", "")).is_empty() or int(p.get("stage", 0)) >= 3:
			continue
		p["watered"] = true
		var prog := clampf(float(p.get("progress", 0.0)) + 0.25, 0.0, 1.0)
		p["progress"] = prog
		var next_st := 3 if prog >= 0.995 else (2 if prog >= 0.45 else 1)
		p["stage"] = next_st
		if next_st >= 3:
			_try_roll_garden_mutations(i)
		watered_cnt += 1
	if watered_cnt > 0:
		EventBus.garden_changed.emit()
	return watered_cnt


func harvest_garden_plot(idx: int) -> Dictionary:
	if idx < 0 or idx >= garden_plots.size():
		return {"ok": false}
	var p: Dictionary = garden_plots[idx]
	var crop := str(p.get("crop", ""))
	if crop.is_empty() or int(p.get("stage", 0)) < 3:
		return {"ok": false}
	var hybrid_id := str(p.get("hybrid_id", ""))
	var is_giant := bool(p.get("is_giant", false))
	var watered := bool(p.get("watered", false))
	var fertilized := bool(p.get("fertilized", false))
	var yield_mult: int = 2 if daily_event_id == "berry_boom" else 1
	var qty: int = (3 if watered else 2) * yield_mult
	var main_item := crop
	var main_qty: int = qty
	if not hybrid_id.is_empty():
		main_item = hybrid_id
		main_qty = (2 if watered else 1) * yield_mult
		add_item(hybrid_id, main_qty, true)
		add_item(crop, yield_mult, true)
		award_crown_milestone("hybrid_crop_" + hybrid_id, 2)
	else:
		add_item(crop, qty, true)
	if is_giant:
		add_item("giant_prize_pumpkin", 1, true)
		unlock_yard_decor("giant_prize_pumpkin")
		award_crown_milestone("giant_prize_pumpkin_trophy", 3)
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_GIANT_TROPHY"))
	garden_plots[idx] = {
		"crop": "",
		"stage": 0,
		"watered": false,
		"progress": 0.0,
		"hybrid_id": "",
		"is_giant": false,
		"fertilized": false,
		"mut_checked": false,
	}
	_inc_year_stat("harvests", 1)
	var stars: int = roll_item_star_quality(main_item, 0.12 if fertilized else 0.0)
	if award_crown_milestone("greenhouse_gardener", 3):
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_MINIGAME_MILESTONE"))
	var item_cfg := DataRegistry.get_item(main_item)
	var cname := DataRegistry.loc(str(item_cfg.get("name_key", main_item)))
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_GREENHOUSE_HARVEST") % [main_qty, cname])
	EventBus.garden_changed.emit()
	check_achievements()
	return {"ok": true, "crop": main_item, "qty": main_qty, "hybrid_id": hybrid_id, "is_giant": is_giant, "stars": stars}


func record_minigame_score(game_id: String, score: int) -> bool:
	var prev := int(minigame_best_scores.get(game_id, 0))
	var is_new_best := score > prev
	if is_new_best:
		minigame_best_scores[game_id] = score
	if game_id == "puhraoke" and score >= 8:
		if award_crown_milestone("puhraoke_star", 3):
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_MINIGAME_MILESTONE"))
			EventBus.wardrobe_changed.emit()
	elif game_id == "school_quiz" and score >= 4:
		if award_crown_milestone("school_quiz_ace", 3):
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_MINIGAME_MILESTONE"))
	elif game_id == "moth_catch" and caught_moths.size() >= 3:
		if award_crown_milestone("moth_catcher", 3):
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_MINIGAME_MILESTONE"))
	elif game_id == "catch_trepuh" and score >= 80:
		if award_crown_milestone("catch_trepuh_patrol", 3):
			EventBus.toast_message.emit("★ Звание «Ловкий трепухолов» получено! (+3% Короны)")
	check_achievements()
	return is_new_best


func record_caught_moth(moth_id: String) -> bool:
	var is_new := not caught_moths.has(moth_id)
	if is_new:
		caught_moths.append(moth_id)
	if caught_moths.size() >= 3:
		if award_crown_milestone("moth_catcher", 3):
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_MINIGAME_MILESTONE"))
	check_achievements()
	return is_new


func get_water_treasure_def(tid: String) -> Dictionary:
	for entry in WATER_TREASURES:
		if str(entry.get("id", "")) == tid:
			return entry
	return {}


func get_water_treasures_for_spot(spot: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for entry in WATER_TREASURES:
		if str(entry.get("spot", "")) == spot:
			out.append(entry)
	return out


func record_caught_water_treasure(tid: String) -> bool:
	var def := get_water_treasure_def(tid)
	if def.is_empty():
		return false
	var is_new := not caught_water_treasures.has(tid)
	if is_new:
		caught_water_treasures.append(tid)
	change_fluffiness(int(def.get("fluff_bonus", 8)))
	if caught_water_treasures.size() >= 1:
		award_crown_milestone("water_first_catch", 2)
	if caught_water_treasures.size() >= WATER_TREASURES.size():
		if award_crown_milestone("water_all_8", 4):
			EventBus.toast_message.emit("Все 8 водных сокровищ собраны! (+4% Короны)")
	roll_item_star_quality(tid, 0.08 if str(def.get("rarity", "")) == "легендарный" else 0.0)
	EventBus.water_treasure_caught.emit(tid)
	check_achievements()
	return is_new


func set_festival_active(active: bool) -> void:
	festival_active = active
	if active:
		festival_celebrated = true
		if award_crown_milestone("puhsteval_host", 6):
			EventBus.wardrobe_changed.emit()
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_PUHSTEVAL_ON"))
		AudioSystem.play_celebrate_chord()
	else:
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_PUHSTEVAL_OFF"))
	EventBus.festival_changed.emit(festival_active)


func is_letter_unlocked(letter_id: String) -> bool:
	var ld := DataRegistry.get_letter(letter_id)
	if ld.is_empty():
		return false
	var rule := str(ld.get("unlock", "starter"))
	if rule == "starter":
		return true
	if rule == "festival":
		return festival_active or festival_celebrated
	if rule.begins_with("arc:"):
		return story_arc >= int(rule.substr(4))
	if rule.begins_with("stage:"):
		return story_stage >= int(rule.substr(6)) or story_arc >= 2
	if rule.begins_with("met:"):
		return is_villager_met(rule.substr(4))
	if rule.begins_with("milestone:"):
		return awarded_crown_milestones.has(rule.substr(10))
	if rule.begins_with("crown:"):
		return crown_progress >= int(rule.substr(6))
	if rule.begins_with("picnics:"):
		return picnics_hosted >= int(rule.substr(8))
	if rule.begins_with("cauldron:"):
		return discovered_cauldron_combos.size() >= int(rule.substr(9))
	if rule == "coronation":
		return seen_cutscenes.has("royal_coronation") or crown_progress >= 100
	if rule == "player_birthday":
		return is_player_birthday_today() or not player_birthday_claimed_years.is_empty()
	if rule.begins_with("event:"):
		var eid := rule.substr(6)
		return active_calendar_festival_id == eid or celebrated_festivals.has(eid)
	if rule.begins_with("season:"):
		return TimeSystem.season_id == rule.substr(7)
	if rule.begins_with("hearts:"):
		var parts: PackedStringArray = rule.substr(7).split(":")
		if parts.size() >= 2:
			return get_villager_hearts(parts[0]) >= int(parts[1])
	if rule == "vn_any_choice":
		return not vn_choices.is_empty()
	if rule.begins_with("vn_flag:"):
		return has_vn_flag(rule.substr(8))
	return false


func get_unlocked_letters() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for ld: Dictionary in DataRegistry.letters:
		if is_letter_unlocked(str(ld.get("id", ""))):
			out.append(ld)
	return out


func get_unread_letter_count() -> int:
	var c := 0
	for ld: Dictionary in get_unlocked_letters():
		if not read_letter_ids.has(str(ld.get("id", ""))):
			c += 1
	return c


func mark_letter_read(letter_id: String) -> void:
	if not letter_id.is_empty() and not read_letter_ids.has(letter_id):
		read_letter_ids.append(letter_id)
		check_achievements()


func claim_letter_gift(letter_id: String) -> Dictionary:
	if not is_letter_unlocked(letter_id) or claimed_letter_ids.has(letter_id):
		return {"ok": false}
	var ld := DataRegistry.get_letter(letter_id)
	var item_id := str(ld.get("gift_item", ""))
	if item_id.is_empty():
		return {"ok": false}
	var qty := maxi(1, int(ld.get("gift_amount", 1)))
	mark_letter_read(letter_id)
	claimed_letter_ids.append(letter_id)
	if not item_id.is_empty():
		add_item(item_id, qty, true)
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_LETTER_CLAIMED"))
	return {"ok": true, "item": item_id, "amount": qty}


func can_invite_companion(species_id: String) -> bool:
	if species_id.is_empty() or species_id == "player_baby" or species_id == "trepuh_state" or species_id == "wild_trepuh":
		return false
	var vid := canonical_villager_id(species_id)
	if vid in ["gnezdyuh", "larn", "otsi", "swamp_master"]:
		return true
	if vid == "snezhik" and is_snezhinka_ready_for_visits():
		return true
	return get_villager_hearts(vid) >= 2


func set_companion(species_id: String) -> bool:
	if species_id.is_empty():
		if not active_companion_id.is_empty():
			var old_cfg := DataRegistry.get_popushok(active_companion_id)
			var old_name := DataRegistry.loc(str(old_cfg.get("name_key", active_companion_id)))
			active_companion_id = ""
			EventBus.companion_changed.emit("")
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_COMPANION_LEAVE") % old_name)
		return true
	var vid := canonical_villager_id(species_id)
	if not can_invite_companion(vid):
		return false
	active_companion_id = vid
	var cfg := DataRegistry.get_popushok(vid)
	var cname := DataRegistry.loc(str(cfg.get("name_key", vid)))
	EventBus.companion_changed.emit(vid)
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_COMPANION_JOIN") % cname)
	return true


# ── Sandbox Systems API (Yard/Interior Build, Freeform Cauldron, Trader, Flute & Picnic) ──

func get_yard_decor_def(decor_id: String) -> Dictionary:
	for d: Dictionary in YARD_DECOR_CATALOG:
		if str(d.get("id", "")) == decor_id:
			return d
	return {}


func is_yard_decor_unlocked(decor_id: String) -> bool:
	if unlocked_yard_decor.has(decor_id):
		return true
	if decor_id == "giant_prize_pumpkin":
		return discovered_items.has("giant_prize_pumpkin") or get_item_count("giant_prize_pumpkin") > 0
	var d := get_yard_decor_def(decor_id)
	return bool(d.get("starter", false))


func unlock_yard_decor(decor_id: String) -> bool:
	if get_yard_decor_def(decor_id).is_empty():
		return false
	if unlocked_yard_decor.has(decor_id):
		return false
	unlocked_yard_decor.append(decor_id)
	EventBus.yard_decor_changed.emit()
	return true


func place_yard_decor(decor_id: String, pos: Vector2) -> int:
	if not is_yard_decor_unlocked(decor_id) or yard_decor_placements.size() >= YARD_DECOR_LIMIT:
		return -1
	yard_decor_placements.append({"id": decor_id, "x": pos.x, "y": pos.y})
	award_crown_milestone("yard_first_decor", 2)
	EventBus.yard_decor_changed.emit()
	return yard_decor_placements.size() - 1


func move_yard_decor(idx: int, pos: Vector2) -> bool:
	if idx < 0 or idx >= yard_decor_placements.size():
		return false
	yard_decor_placements[idx]["x"] = pos.x
	yard_decor_placements[idx]["y"] = pos.y
	EventBus.yard_decor_changed.emit()
	return true


func remove_yard_decor(idx: int) -> bool:
	if idx < 0 or idx >= yard_decor_placements.size():
		return false
	yard_decor_placements.remove_at(idx)
	EventBus.yard_decor_changed.emit()
	return true


func set_nest_decor_pos(decor_id: String, floor_idx: int, pos: Vector2) -> void:
	if decor_id.is_empty():
		return
	nest_decor_custom_pos[decor_id] = {"floor": clampi(floor_idx, 0, 2), "x": pos.x, "y": pos.y}
	if not is_nest_decor_placed(decor_id) and can_place_nest_decor(decor_id):
		toggle_nest_decor(decor_id)
	else:
		EventBus.nest_decor_changed.emit(decor_id, is_nest_decor_placed(decor_id))


func get_nest_decor_pos(decor_id: String, def_floor: int, def_pos: Vector2) -> Dictionary:
	var saved: Variant = nest_decor_custom_pos.get(decor_id, null)
	if typeof(saved) == TYPE_DICTIONARY:
		var sd := saved as Dictionary
		return {
			"floor": clampi(int(sd.get("floor", def_floor)), 0, 2),
			"pos": Vector2(float(sd.get("x", def_pos.x)), float(sd.get("y", def_pos.y))),
		}
	return {"floor": clampi(def_floor, 0, 2), "pos": def_pos}


func get_nest_furniture_def(furn_id: String) -> Dictionary:
	for f: Dictionary in NEST_FURNITURE_CATALOG:
		if str(f.get("id", "")) == furn_id:
			return f
	return {}


func place_nest_furniture(furn_id: String, floor_idx: int, pos: Vector2) -> int:
	if get_nest_furniture_def(furn_id).is_empty() or nest_furniture_placements.size() >= 18:
		return -1
	nest_furniture_placements.append({
		"id": furn_id,
		"floor": clampi(floor_idx, 0, 2),
		"x": pos.x,
		"y": pos.y,
	})
	award_crown_milestone("nest_first_furniture", 2)
	EventBus.nest_furniture_changed.emit()
	return nest_furniture_placements.size() - 1


func move_nest_furniture(idx: int, floor_idx: int, pos: Vector2) -> bool:
	if idx < 0 or idx >= nest_furniture_placements.size():
		return false
	nest_furniture_placements[idx]["floor"] = clampi(floor_idx, 0, 2)
	nest_furniture_placements[idx]["x"] = pos.x
	nest_furniture_placements[idx]["y"] = pos.y
	EventBus.nest_furniture_changed.emit()
	return true


func remove_nest_furniture(idx: int) -> bool:
	if idx < 0 or idx >= nest_furniture_placements.size():
		return false
	nest_furniture_placements.remove_at(idx)
	EventBus.nest_furniture_changed.emit()
	return true


func get_nest_theme_def(theme_id: String = "") -> Dictionary:
	var target: String = nest_theme if theme_id.is_empty() else theme_id
	for t: Dictionary in NEST_THEMES:
		if str(t.get("id", "")) == target:
			return t
	return NEST_THEMES[0]


func set_nest_theme(theme_id: String) -> bool:
	var found := false
	for t: Dictionary in NEST_THEMES:
		if str(t.get("id", "")) == theme_id:
			found = true
			break
	if not found:
		return false
	nest_theme = theme_id
	EventBus.nest_theme_changed.emit(nest_theme)
	return true


func _open_mystery_bundle() -> String:
	var locked_yard: Array[String] = []
	for yid in ["yard_swing", "yard_feeder"]:
		if not is_yard_decor_unlocked(yid):
			locked_yard.append(yid)
	if not locked_yard.is_empty() and randf() < 0.45:
		var pick_y := locked_yard[randi() % locked_yard.size()]
		unlock_yard_decor(pick_y)
		var ydef := get_yard_decor_def(pick_y)
		return "чертёж «%s»" % str(ydef.get("name", pick_y))
	var pool: Array[Dictionary] = [
		{"id": "star_dust", "qty": 2},
		{"id": "golden_honeyberry", "qty": 2},
		{"id": "ice_strawberry", "qty": 2},
		{"id": "moon_clover", "qty": 2},
		{"id": "fizzy_lemonade", "qty": 1},
		{"id": "fire_cookie", "qty": 2},
		{"id": "otsi_berry_pie", "qty": 1},
	]
	var choice: Dictionary = pool[randi() % pool.size()]
	var rid := str(choice.get("id", "star_dust"))
	var rqty := int(choice.get("qty", 1))
	add_item(rid, rqty, true)
	var rdef := DataRegistry.get_item(rid)
	var rname := DataRegistry.loc(str(rdef.get("name_key", rid)))
	return "%d× %s" % [rqty, rname]


func brew_cauldron(item_ids: Array[String]) -> Dictionary:
	if item_ids.size() < 2 or item_ids.size() > 3:
		return {"ok": false, "reason": "count"}
	var counts: Dictionary = {}
	for iid in item_ids:
		counts[iid] = int(counts.get(iid, 0)) + 1
	for k in counts.keys():
		var ks := str(k)
		if get_item_count(ks) < int(counts[k]):
			return {"ok": false, "reason": "missing"}

	# 1. Exact multiset match with any official recipe
	for rec: Dictionary in DataRegistry.recipes:
		var rec_id := str(rec.get("id", ""))
		if rec_id.is_empty():
			continue
		var ings: Dictionary = rec.get("ingredients", {})
		if ings.size() == counts.size():
			var exact := true
			for ik in ings.keys():
				if int(counts.get(str(ik), 0)) != int(ings[ik]):
					exact = false
					break
			if exact:
				var res := craft_recipe(rec_id, true)
				if bool(res.get("ok", false)):
					res["is_recipe"] = true
					res["first_discovery"] = bool(res.get("first_time", false))
					return res

	# 2. Experimental sandbox cauldron combo
	for k in counts.keys():
		remove_item(str(k), int(counts[k]))

	var has_mint := counts.has("mint") or counts.has("moon_clover")
	var has_cool := counts.has("sweet_coconut_water") or counts.has("frost_cranberry") or counts.has("ice_strawberry") or counts.has("cranberry") or counts.has("star_dust") or counts.has("southern_peach")
	var has_sweet_berry := counts.has("strawberry") or counts.has("raspberry") or counts.has("currant") or counts.has("golden_honeyberry") or counts.has("blueberry") or counts.has("cloudberry")
	var has_warm := counts.has("hazelnut") or counts.has("cedar_cone") or counts.has("rosehip") or counts.has("lingonberry") or counts.has("otsi_berry_pie")
	var has_prickly := counts.has("thorn_bud") or counts.has("bog_cotton") or counts.has("gooseberry") or counts.has("coconut_trepuhokos") or counts.has("moss_bundle") or counts.has("glow_rain_shroom")

	var result_item := "fizzy_lemonade"
	if has_prickly:
		result_item = "prickly_porridge"
	elif has_warm and (has_sweet_berry or counts.has("star_dust") or counts.has("southern_peach")):
		result_item = "fire_cookie"
	elif has_mint and (counts.has("blueberry") or counts.has("pea") or counts.has("cloudberry") or counts.has("glow_rain_shroom") or counts.has("twilight_berry")):
		result_item = "dreamy_cupcake"
	elif has_sweet_berry and (has_cool or has_mint):
		result_item = "fizzy_lemonade"
	elif has_mint:
		result_item = "dreamy_cupcake"
	elif has_warm:
		result_item = "fire_cookie"
	elif item_ids.size() == 3:
		result_item = "fizzy_lemonade"
	else:
		result_item = "dreamy_cupcake" if counts.has("pea") else "fizzy_lemonade"

	var brew_qty: int = 2 if daily_event_id == "pie_day" else 1
	add_item(result_item, brew_qty, true)
	if daily_event_id == "pie_day":
		add_rainbow_buttons(1)
	_inc_year_stat("dishes", 1)
	var first_disc := not discovered_cauldron_combos.has(result_item)
	if first_disc:
		discovered_cauldron_combos.append(result_item)
		award_crown_milestone("cauldron_exp_" + result_item, 1)
	var rdef := DataRegistry.get_item(result_item)
	var rname := DataRegistry.loc(str(rdef.get("name_key", result_item)))
	if daily_event_id == "pie_day":
		EventBus.toast_message.emit("★ День румяных пирогов: в котле сварено %s ×2 и +1 пуговка!" % rname)
	else:
		EventBus.toast_message.emit(("★ Новый опыт в котле: %s! (+1%% Короны)" if first_disc else "✦ Сварено в котле: %s!") % rname)
	check_achievements()
	return {
		"ok": true,
		"result_item": result_item,
		"amount": brew_qty,
		"is_recipe": false,
		"first_discovery": first_disc,
	}


func get_trader_offers() -> Array[Dictionary]:
	var season: String = TimeSystem.season_id
	var pick_gem: String = "amethyst_gem"
	var gem_pool: Array[String] = ["amethyst_gem", "rock_crystal", "garnet_gem"]
	var found_gem: bool = false
	for gid: String in gem_pool:
		if get_item_count(gid) > 0:
			pick_gem = gid
			found_gem = true
			break
	if not found_gem:
		pick_gem = gem_pool[posmod(TimeSystem.total_days, gem_pool.size())]

	var seasonal_decor: Array[Dictionary] = [
		{
			"id": "offer_village_swing",
			"title": "Чертёж: Садовые качели с цветами",
			"desc": "Праздничные цветочные качели для украшения Попухово!",
			"reward_type": "yard_decor",
			"reward_id": "village_swing",
			"reward_qty": 1,
			"icon": "res://assets/original/yard/decor_village_swing.png",
			"cost": {},
			"cost_buttons": 5,
			"season": "summer",
			"owned": is_yard_decor_unlocked("village_swing"),
		},
		{
			"id": "offer_village_bench",
			"title": "Чертёж: Резная скамейка Попухово",
			"desc": "Уютная резная скамеечка, на которой приятно передохнуть!",
			"reward_type": "yard_decor",
			"reward_id": "village_bench",
			"reward_qty": 1,
			"icon": "res://assets/original/yard/decor_village_bench.png",
			"cost": {},
			"cost_buttons": 4,
			"season": "autumn",
			"owned": is_yard_decor_unlocked("village_bench"),
		},
		{
			"id": "offer_village_fountain",
			"title": "Чертёж: Ягодный фонтанчик",
			"desc": "Искристый садовый фонтанчик — освежает пух и радует глаз!",
			"reward_type": "yard_decor",
			"reward_id": "village_fountain",
			"reward_qty": 1,
			"icon": "res://assets/original/yard/decor_village_fountain.png",
			"cost": {},
			"cost_buttons": 6,
			"season": "summer",
			"owned": is_yard_decor_unlocked("village_fountain"),
		},
		{
			"id": "offer_village_arch",
			"title": "Чертёж: Цветочная садовая арка",
			"desc": "Сияющая цветочная арка для сказочных аллей деревни!",
			"reward_type": "yard_decor",
			"reward_id": "village_arch",
			"reward_qty": 1,
			"icon": "res://assets/original/yard/decor_village_arch.png",
			"cost": {},
			"cost_buttons": 6,
			"season": "spring",
			"owned": is_yard_decor_unlocked("village_arch"),
		},
		{
			"id": "offer_village_statue",
			"title": "Чертёж: Статуэтка Золотого Попуха",
			"desc": "Почётная золотая статуэтка, хранящая уют всей деревни!",
			"reward_type": "yard_decor",
			"reward_id": "village_statue",
			"reward_qty": 1,
			"icon": "res://assets/original/yard/decor_village_statue.png",
			"cost": {},
			"cost_buttons": 8,
			"season": "winter",
			"owned": is_yard_decor_unlocked("village_statue"),
		},
	]
	var highlighted: Array[Dictionary] = []
	var others: Array[Dictionary] = []
	for sd: Dictionary in seasonal_decor:
		var is_hl: bool = str(sd.get("season", "")) == season
		sd["seasonal_highlight"] = is_hl
		if is_hl:
			sd["title"] = "★ " + str(sd.get("title", ""))
			sd["desc"] = "Сезонная новинка! " + str(sd.get("desc", ""))
			highlighted.append(sd)
		else:
			others.append(sd)

	var offers: Array[Dictionary] = [
		{
			"id": "seasonal_star_bundle",
			"title": "Сезонный Звёздный набор",
			"desc": "Золотая Звёздная ягода + случайный подземный самоцвет!",
			"reward_type": "star_bundle",
			"reward_id": "star_golden_berry",
			"reward_qty": 1,
			"icon": "res://assets/original/icons/icon_star_berry_gold.png",
			"cost": {},
			"cost_buttons": 2,
			"owned": false,
		},
		{
			"id": "gem_to_buttons",
			"title": "+3 Радужных пуговки за самоцвет",
			"desc": "Обменяй подземный самоцвет (аметист, хрусталь или гранат) на 3 пуговки!",
			"reward_type": "buttons",
			"reward_id": "rainbow_buttons",
			"reward_qty": 3,
			"icon": "res://assets/original/icons/icon_rainbow_button.png",
			"cost": {pick_gem: 1},
			"cost_buttons": 0,
			"owned": false,
		},
	]
	offers.append_array(highlighted)
	offers.append_array(others)
	offers.append_array([
		{
			"id": "offer_pearl_golden_berries",
			"title": "Жемчужный обмен · 2× Золотая ягодка",
			"desc": "Клубничная меняет редкие золотые звёздные ягодки на 1 Речную жемчужинку (падают в рыбалке, «Поймай трепуха!» и Детсаду)!",
			"reward_type": "item",
			"reward_id": "star_golden_berry",
			"reward_qty": 2,
			"icon": "res://assets/original/icons/icon_star_berry_gold.png",
			"cost": {"river_pearl": 1},
			"cost_buttons": 0,
			"owned": false,
		},
		{
			"id": "offer_pebble_stardust_pack",
			"title": "Самоцветный обмен · 3× Звёздная пыльца",
			"desc": "Староста Крот и Шустрик принимают Радужный камешек в обмен на Звёздную пыльцу для редких ягодных гибридов!",
			"reward_type": "item",
			"reward_id": "star_dust",
			"reward_qty": 3,
			"icon": "res://assets/original/icons/treasure_star_dust.png",
			"cost": {"rainbow_pebble": 1},
			"cost_buttons": 0,
			"owned": false,
		},
		{
			"id": "offer_pearl_mystery_gift",
			"title": "Жемчужный свёрток диковинок",
			"desc": "Особый обмен за 2 Речные жемчужинки: редкие гибриды, угощения или чертёж для дворика!",
			"reward_type": "item",
			"reward_id": "mystery_bundle",
			"reward_qty": 1,
			"icon": "res://assets/original/icons/item_mystery_bundle.png",
			"cost": {"river_pearl": 2},
			"cost_buttons": 0,
			"owned": false,
		},
		{
			"id": "offer_yard_swing",
			"title": "Чертёж: Садовые качели",
			"desc": "Украшение для дворика у Королевского гнёздышка — можно качаться!",
			"reward_type": "yard_decor",
			"reward_id": "yard_swing",
			"reward_qty": 1,
			"icon": "res://assets/original/sandbox/yard_swing.png",
			"cost": {"strawberry": 2, "hazelnut": 1},
			"cost_buttons": 0,
			"owned": is_yard_decor_unlocked("yard_swing"),
		},
		{
			"id": "offer_yard_feeder",
			"title": "Чертёж: Ягодная кормушка",
			"desc": "Привлекает лесных птичек и украшает ваш дворик!",
			"reward_type": "yard_decor",
			"reward_id": "yard_feeder",
			"reward_qty": 1,
			"icon": "res://assets/original/sandbox/yard_feeder.png",
			"cost": {"blueberry": 2, "pea": 1},
			"cost_buttons": 0,
			"owned": is_yard_decor_unlocked("yard_feeder"),
		},
		{
			"id": "offer_star_dust",
			"title": "2× Звёздная пыльца",
			"desc": "Удобри грядку у Оранжереи — гарантирует редкий гибрид!",
			"reward_type": "item",
			"reward_id": "star_dust",
			"reward_qty": 2,
			"icon": "res://assets/original/icons/treasure_star_dust.png",
			"cost": {"cloudberry": 2},
			"cost_buttons": 0,
			"owned": false,
		},
		{
			"id": "offer_mystery_bundle",
			"title": "Таинственный свёрток",
			"desc": "Сюрприз от Шустрика: редкие гибриды, угощения или садовый чертёж!",
			"reward_type": "item",
			"reward_id": "mystery_bundle",
			"reward_qty": 1,
			"icon": "res://assets/original/icons/item_mystery_bundle.png",
			"cost": {"raspberry": 2, "mint": 1},
			"cost_buttons": 0,
			"owned": false,
		},
		{
			"id": "offer_fire_cookie",
			"title": "2× Огненный пряник-звезда",
			"desc": "Хрустящее лакомство на ускорение бега и полёта (+35% скорости)!",
			"reward_type": "item",
			"reward_id": "fire_cookie",
			"reward_qty": 2,
			"icon": "res://assets/original/icons/dish_fire_cookie.png",
			"cost": {"cranberry": 2},
			"cost_buttons": 0,
			"owned": false,
		},
	])
	return offers


func can_afford_trader_offer(offer: Dictionary) -> bool:
	if bool(offer.get("owned", false)):
		return false
	var btn_cost: int = int(offer.get("cost_buttons", 0))
	if btn_cost > 0 and rainbow_buttons < btn_cost:
		return false
	var cost: Dictionary = offer.get("cost", {})
	for ck in cost.keys():
		if get_item_count(str(ck)) < int(cost[ck]):
			return false
	return true


func execute_trader_offer(offer_id: String) -> Dictionary:
	var target_offer: Dictionary = {}
	for off: Dictionary in get_trader_offers():
		if str(off.get("id", "")) == offer_id:
			target_offer = off
			break
	if target_offer.is_empty() or not can_afford_trader_offer(target_offer):
		return {"ok": false}
	var btn_cost: int = int(target_offer.get("cost_buttons", 0))
	if btn_cost > 0 and not spend_rainbow_buttons(btn_cost):
		return {"ok": false}
	var cost: Dictionary = target_offer.get("cost", {})
	for ck in cost.keys():
		remove_item(str(ck), int(cost[ck]))
	var rtype := str(target_offer.get("reward_type", "item"))
	var rid := str(target_offer.get("reward_id", ""))
	var rqty := maxi(1, int(target_offer.get("reward_qty", 1)))
	if rtype == "yard_decor":
		unlock_yard_decor(rid)
		EventBus.toast_message.emit("★ Открыт садовый предмет «%s»! Нажми [B] у дома." % str(target_offer.get("title", rid)))
	elif rtype == "star_bundle":
		add_item("star_golden_berry", 1, true)
		var gem_choices: Array[String] = ["amethyst_gem", "rock_crystal", "garnet_gem"]
		var bonus_gem: String = gem_choices[randi() % gem_choices.size()]
		add_item(bonus_gem, 1, true)
		var gdef: Dictionary = DataRegistry.get_item(bonus_gem)
		var gname: String = DataRegistry.loc(str(gdef.get("name_key", bonus_gem)))
		EventBus.toast_message.emit("★ Звёздный набор: Золотая Звёздная ягода + %s!" % gname)
	elif rtype == "buttons":
		add_rainbow_buttons(rqty)
		EventBus.toast_message.emit("★ Обмен самоцвета удался: +%d Радужных пуговки!" % rqty)
	else:
		add_item(rid, rqty, true)
		EventBus.toast_message.emit("★ Обмен у Шустрика удался: получено %s!" % str(target_offer.get("title", rid)))
	if daily_event_id == "shustrik_sale":
		add_rainbow_buttons(1)
		EventBus.toast_message.emit("✦ Ярмарка у Шустрика: +1 бонусная Радужная пуговка!")
	trader_trades_done += 1
	award_crown_milestone("shustrik_first_trade", 2)
	check_achievements()
	return {"ok": true, "offer": target_offer}


func record_flute_melody(melody_id: String, melody_title: String) -> bool:
	var is_new := not flute_melodies_played.has(melody_id)
	if is_new:
		flute_melodies_played.append(melody_id)
		award_crown_milestone("flute_melody_" + melody_id, 2)
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_FLUTE_MELODY") % melody_title)
	return is_new


func record_picnic_hosted() -> void:
	picnics_hosted += 1
	award_crown_milestone("sandbox_first_picnic", 2)


func is_wardrobe_unlocked(item_id: String) -> bool:
	if item_id.is_empty():
		return true
	var wd := DataRegistry.get_wardrobe_item(item_id)
	if wd.is_empty():
		return false
	if unlocked_wardrobe.has(item_id):
		return true
	var rule := str(wd.get("unlock", "starter"))
	if rule == "starter":
		return true
	if item_id == "snow_scarf" and (int(inventory.get("winter_muff", 0)) > 0 or crafted_recipes.has("winter_muff")):
		return true
	if rule.begins_with("arc:"):
		return story_arc >= int(rule.substr(4))
	if rule.begins_with("milestone:"):
		return awarded_crown_milestones.has(rule.substr(10))
	if rule.begins_with("orders:"):
		return completed_orders_count >= int(rule.substr(7))
	if rule.begins_with("groomed:"):
		return get_groomed_wild_count() >= int(rule.substr(8))
	if rule.begins_with("buttons:"):
		return unlocked_wardrobe.has(item_id)
	if rule.begins_with("hearts:"):
		var parts := rule.split(":")
		if parts.size() >= 3:
			return get_villager_hearts(parts[1]) >= int(parts[2])
		return false
	if rule.begins_with("met:"):
		return _count_other_met_villagers() >= int(rule.substr(4))
	if rule.begins_with("crafted:"):
		return crafted_recipes.size() >= int(rule.substr(8))
	if rule.begins_with("item:"):
		return int(inventory.get(rule.substr(5), 0)) > 0
	return false


func get_wardrobe_button_cost(item_id: String) -> int:
	var wd := DataRegistry.get_wardrobe_item(item_id)
	if wd.is_empty():
		return 0
	var explicit_cost := int(wd.get("button_cost", 0))
	if explicit_cost > 0:
		return explicit_cost
	var rule := str(wd.get("unlock", ""))
	if rule.begins_with("buttons:"):
		return maxi(0, int(rule.substr(8)))
	return 0


func purchase_wardrobe_item(item_id: String) -> bool:
	if is_wardrobe_unlocked(item_id):
		return true
	var cost := get_wardrobe_button_cost(item_id)
	if cost <= 0:
		return false
	if not spend_rainbow_buttons(cost):
		EventBus.toast_message.emit("Нужно %d радужные пуговки, чтобы открыть эту обувку!" % cost)
		return false
	unlock_wardrobe_item(item_id)
	var wd := DataRegistry.get_wardrobe_item(item_id)
	var item_name := DataRegistry.loc(str(wd.get("name_key", item_id)))
	EventBus.toast_message.emit("✦ Новая обувка для лапок: %s!" % item_name)
	return true


func unlock_wardrobe_item(item_id: String) -> bool:
	if DataRegistry.get_wardrobe_item(item_id).is_empty():
		return false
	if not unlocked_wardrobe.has(item_id):
		unlocked_wardrobe.append(item_id)
		EventBus.wardrobe_changed.emit()
		check_achievements()
		return true
	return false


func _normalize_wardrobe_slot(slot: String) -> String:
	match slot:
		"hat":
			return "head"
		"accessory":
			return "neck"
		"shoes", "boots", "footwear":
			return "paws"
	return slot


func get_equipped_wardrobe(slot: String) -> String:
	var norm_slot: String = _normalize_wardrobe_slot(slot)
	return str(equipped_wardrobe.get(norm_slot, ""))


func set_equipped_wardrobe(slot: String, item_id: String) -> bool:
	var norm_slot: String = _normalize_wardrobe_slot(slot)
	if not norm_slot in ["head", "neck", "face", "paws", "aura"]:
		return false
	if not item_id.is_empty():
		var wd: Dictionary = DataRegistry.get_wardrobe_item(item_id)
		var item_slot: String = _normalize_wardrobe_slot(str(wd.get("slot", "")))
		if wd.is_empty() or item_slot != norm_slot:
			return false
		if not is_wardrobe_unlocked(item_id):
			return false
	equipped_wardrobe[norm_slot] = item_id
	if not item_id.is_empty():
		if award_crown_milestone("salon_style", 3):
			EventBus.toast_message.emit(DataRegistry.loc("TOAST_WARDROBE_STYLE_MILESTONE"))
	EventBus.wardrobe_changed.emit()
	if norm_slot == "paws":
		_emit_biology_status_changed()
	return true


func clear_wardrobe() -> void:
	equipped_wardrobe = {"head": "", "neck": "", "face": "", "paws": "", "aura": ""}
	EventBus.wardrobe_changed.emit()
	_emit_biology_status_changed()


func randomize_wardrobe() -> void:
	var any_picked := false
	for slot in ["head", "neck", "face", "paws", "aura"]:
		var choices: Array[String] = []
		for wd: Dictionary in DataRegistry.get_wardrobe_for_slot(slot):
			var wid := str(wd.get("id", ""))
			if is_wardrobe_unlocked(wid):
				choices.append(wid)
		if choices.is_empty():
			equipped_wardrobe[slot] = ""
			continue
		var cur := str(equipped_wardrobe.get(slot, ""))
		if choices.size() > 1 and choices.has(cur):
			var alt := choices.duplicate()
			alt.erase(cur)
			choices = alt
		equipped_wardrobe[slot] = choices[randi() % choices.size()]
		any_picked = true
	if any_picked and award_crown_milestone("salon_style", 3):
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_WARDROBE_STYLE_MILESTONE"))
	EventBus.wardrobe_changed.emit()
	_emit_biology_status_changed()


func get_unlocked_wardrobe_count() -> int:
	var c := 0
	for wd: Dictionary in DataRegistry.wardrobe_items:
		if is_wardrobe_unlocked(str(wd.get("id", ""))):
			c += 1
	return c


func wash_self() -> void:
	fruit_streak = 0
	if fluff_stress_timer > 0.0:
		fluff_stress_timer = 0.0
		_weather_paw_accum = 0.0
		_emit_biology_status_changed()
	cleanliness = 100.0
	groom = maxf(groom, 85.0)
	_emit_needs()
	change_fluffiness(100 - fluffiness)
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_WASHED_SELF"))


func wash_wild_trepuh(npc_id: String) -> void:
	trepuh_leading_to_bath = false
	if not washed_npcs.has(npc_id):
		washed_npcs.append(npc_id)
		_inc_year_stat("trepuhs", 1)
		award_crown_milestone("wash_trepuh_" + npc_id, 8)
	if story_stage < 3:
		story_stage = 3
		EventBus.story_stage_changed.emit(story_stage, story_berries_gathered)
	elif story_stage >= 3:
		EventBus.story_stage_changed.emit(story_stage, story_berries_gathered)
	EventBus.trepuh_washed.emit(npc_id)
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_TREPUH_WASHED"))


func add_crown_progress(delta: int, is_milestone: bool = false) -> void:
	if delta == 0:
		return
	var was_coronated: bool = is_coronated()
	var was_gold: bool = is_gold_crown()
	var prestiged: bool = false
	if delta > 0:
		var gain: float = float(delta)
		if not is_milestone:
			var day_key: String = "%d_%s_%d" % [TimeSystem.year, TimeSystem.season_id, TimeSystem.day_of_season]
			if day_key != _crown_daily_xp_key:
				_crown_daily_xp_key = day_key
				_crown_daily_xp_earned = 0.0
			var room: float = maxf(0.0, DAILY_REPEATABLE_CROWN_XP_CAP - _crown_daily_xp_earned)
			gain = minf(gain, room)
			if gain <= 0.0:
				return
			_crown_daily_xp_earned += gain
		crown_xp += gain
		while crown_xp >= CROWN_XP_PER_RANK:
			crown_xp -= CROWN_XP_PER_RANK
			crown_prestige_level += 1
			prestiged = true
			add_rainbow_buttons(5)
		crown_progress = clampi(int(floor(crown_xp * 100.0 / CROWN_XP_PER_RANK)), 0, 99)
	else:
		crown_xp = maxf(0.0, crown_xp + float(delta))
		crown_progress = clampi(int(floor(crown_xp * 100.0 / CROWN_XP_PER_RANK)), 0, 99)
	EventBus.crown_changed.emit(crown_progress, is_gold_crown())
	if prestiged:
		EventBus.crown_prestige_up.emit(crown_prestige_level)
		if not was_gold:
			EventBus.toast_message.emit("★ Свершилось! Серебряная корона наполнилась и засияла ЗОЛОТОМ! (+5 Радужных пуговок)")
		else:
			EventBus.toast_message.emit("★ Корона вознеслась до ранга %s! (+5 Радужных пуговок)" % get_crown_roman_numeral())
		check_achievements()
	if not was_coronated and is_coronated():
		EventBus.coronation_state_changed.emit(true)
	if not flight_unlocked and (crown_prestige_level >= 1 or crown_progress >= FLIGHT_CROWN_THRESHOLD):
		unlock_flight(true)


func unlock_flight(show_celebration: bool = true) -> void:
	if flight_unlocked:
		return
	flight_unlocked = true
	EventBus.flight_unlocked.emit()
	if show_celebration:
		AudioSystem.play_celebrate_chord()
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_FLIGHT_UNLOCKED"))
	check_achievements()


func get_achievement_progress(ach_id: String) -> Dictionary:
	var ad := DataRegistry.get_achievement(ach_id)
	var target := maxi(1, int(ad.get("target", 1)))
	var current := 0
	match ach_id:
		"first_wings":
			current = 1 if (flight_unlocked or crown_progress >= FLIGHT_CROWN_THRESHOLD) else 0
		"explorer_5_zones":
			var z := 1
			for arc_n in [2, 3, 4, 5]:
				if completed_arcs.has(arc_n) or story_arc > arc_n:
					z += 1
			current = mini(target, z)
		"quest_fire_spring":
			current = 1 if fire_spring_quest_stage >= 3 else 0
		"quest_pie_festival":
			current = 1 if pie_festival_quest_stage >= 3 else 0
		"quest_school_book":
			current = 1 if school_book_quest_stage >= 3 else 0
		"basket_collector":
			var b_cnt := 0
			for iid in DataRegistry.items.keys():
				var id_str := str(iid)
				var cat := str(DataRegistry.get_item(id_str).get("category", "berry"))
				if cat in ["berry", "forage"] and (discovered_items.has(id_str) or int(inventory.get(id_str, 0)) > 0):
					b_cnt += 1
			current = mini(target, b_cnt)
		"master_chef":
			current = mini(target, crafted_recipes.size())
		"green_paws":
			current = 1 if awarded_crown_milestones.has("greenhouse_gardener") else 0
		"wild_groomer_7":
			current = mini(target, get_groomed_wild_count())
		"best_friend_5":
			var bf := 0
			for v in villager_hearts.values():
				if int(v) >= 5:
					bf += 1
			current = mini(target, bf)
		"fashion_star":
			current = mini(target, get_unlocked_wardrobe_count())
		"postcard_reader":
			current = mini(target, read_letter_ids.size())
		"puhraoke_star":
			current = mini(target, int(minigame_best_scores.get("puhraoke", 0)))
		"puhdyuna_architect":
			current = 1 if (awarded_crown_milestones.has("sandbox_pearl") or placed_nest_decor.size() >= 4) else 0
		"moth_catcher":
			current = mini(target, caught_moths.size())
		"village_photographer":
			current = mini(target, maxi(photo_count_total, photo_album.size()))
		"swamp_master_friend":
			var sc := 0
			if swamp_council_moles_done:
				sc += 1
			if swamp_council_coffee_done:
				sc += 1
			if swamp_blessing_done:
				sc += 1
			current = mini(target, sc)
		"swamp_pea_master":
			current = mini(target, swamp_pea_wins)
		"castle_trepuhokos":
			current = 1 if castle_trepuhokos_stage >= 2 else 0
		"castle_pie_trial":
			current = 1 if castle_pie_trial_done else 0
		"dungeon_explorer":
			current = 1 if dungeon_visited else 0
		"dungeon_scholar":
			current = mini(target, dungeon_tablets_read.size())
		"dungeon_shrine_master":
			current = 1 if dungeon_shrine_awakened else 0
		"daily_orders_5":
			current = mini(target, daily_orders_total_done)
		"deep_burrow_5":
			current = mini(target, deep_burrow_max_depth)
		"baby_graduate_1":
			current = mini(target, graduated_babies.size())
		"nest_host_3":
			current = mini(target, nest_guests_hosted)
		"crown_prestige_1":
			current = mini(target, crown_prestige_level)
		"puhpix_detective":
			current = mini(target, puhpix_cases_solved)
		"theater_prima":
			current = mini(target, theater_plays_staged.size())
		"sea_grotto_friend":
			current = 1 if sea_popushki_befriended else 0
		"puhtestat_grad":
			current = 1 if puhtestat_earned else 0
		"puhovik_master":
			current = mini(target, puhovik_best_height)
		"vn_first_choice":
			current = mini(target, vn_choices.size())
		"vn_five_choices":
			current = mini(target, vn_choices.size())
		"vn_destiny_ending":
			current = 1 if not vn_unlocked_endings.is_empty() else 0
		"council_ruler":
			current = mini(target, council_decrees.size())
		"school_honor_roll":
			current = mini(target, get_school_stamp_count())
		"human_edge_scout":
			current = 1 if _has_human_edge_progress() else 0
		"belyash_master":
			current = mini(target, belyash_clean_deliveries)
		"pea_peacekeeper":
			current = mini(target, pea_chaos_completions)
		"orchestra_maestro":
			current = 1 if (orchestra_performances > 0 or not orchestra_custom_anthem.is_empty()) else 0
		"otsi_crowned_epilogue":
			current = 1 if otsi_head_epilogue_done else 0
		_:
			current = 1 if unlocked_achievements.has(ach_id) else 0
	var done := unlocked_achievements.has(ach_id) or current >= target
	if done:
		current = target
	return {"current": current, "target": target, "done": done}


func check_achievements() -> Array[String]:
	if _suppress_ach_check or DataRegistry.achievements.is_empty():
		return []
	var newly: Array[String] = []
	for ad: Dictionary in DataRegistry.achievements:
		var aid := str(ad.get("id", ""))
		if aid.is_empty() or unlocked_achievements.has(aid):
			continue
		var prog := get_achievement_progress(aid)
		if bool(prog.get("done", false)):
			unlocked_achievements.append(aid)
			newly.append(aid)
			award_crown_milestone("ach_" + aid, 1)
			EventBus.achievement_unlocked.emit(aid)
			var title := DataRegistry.loc(str(ad.get("title_key", ad.get("title", aid))))
			EventBus.toast_message.emit("★ %s: %s!" % [DataRegistry.loc("TOAST_ACHIEVEMENT_UNLOCKED"), title])
	return newly


func record_photo_memory(entry: Dictionary) -> void:
	var uid_str: String = str(entry.get("uid", "photo_%d_%d" % [Time.get_ticks_msec(), photo_count_total + 1]))
	var item := {
		"uid": uid_str,
		"path": str(entry.get("path", "")),
		"zone": str(entry.get("zone", "village")),
		"phase": str(entry.get("phase", "day")),
		"season": str(entry.get("season", TimeSystem.season_id if TimeSystem != null else "spring")),
		"pose": str(entry.get("pose", "idle")),
		"yaw_deg": int(entry.get("yaw_deg", 0)),
		"frame": str(entry.get("frame", "oak_postcard")),
		"filter": str(entry.get("filter", "none")),
		"sticker": str(entry.get("sticker", "")),
		"caption": str(entry.get("caption", "Сказочное Попухово")),
		"timestamp": str(entry.get("timestamp", "")),
	}
	photo_album.insert(0, item)
	while photo_album.size() > 16:
		photo_album.pop_back()
	photo_count_total += 1
	if wall_photo_entry.is_empty():
		wall_photo_entry = item.duplicate(true)
		EventBus.wall_photo_changed.emit(wall_photo_entry)
	EventBus.photo_captured.emit(item)
	check_achievements()


func register_photo_texture(key: String, tex: Texture2D) -> void:
	if key.is_empty() or tex == null:
		return
	photo_textures[key] = tex
	while photo_textures.size() > 20:
		var keys: Array = photo_textures.keys()
		if keys.is_empty():
			break
		photo_textures.erase(keys[0])


func get_photo_texture(entry: Dictionary) -> Texture2D:
	if entry.is_empty():
		return null
	var uid_k: String = str(entry.get("uid", ""))
	if not uid_k.is_empty() and photo_textures.has(uid_k):
		var v: Variant = photo_textures[uid_k]
		if v is Texture2D:
			return v as Texture2D
	var path_k: String = str(entry.get("path", ""))
	if not path_k.is_empty():
		if photo_textures.has(path_k):
			var vp: Variant = photo_textures[path_k]
			if vp is Texture2D:
				return vp as Texture2D
		if FileAccess.file_exists(path_k):
			var img: Image = Image.load_from_file(path_k)
			if img != null and not img.is_empty():
				var itex: ImageTexture = ImageTexture.create_from_image(img)
				photo_textures[path_k] = itex
				return itex
	return null


func set_wall_photo(entry: Dictionary) -> void:
	if entry.is_empty():
		return
	wall_photo_entry = entry.duplicate(true)
	EventBus.wall_photo_changed.emit(wall_photo_entry)


func get_wall_photo() -> Dictionary:
	return wall_photo_entry


func invite_nest_guest(species_id: String) -> void:
	var sp: String = species_id.strip_edges()
	if sp.is_empty():
		return
	nest_guest_species = sp
	nest_guest_day = TimeSystem.total_days
	nest_guest_served_day = -1
	EventBus.nest_guest_invited.emit(sp)


func get_personal_story_arc_def(arc_id: String) -> Dictionary:
	for arc: Dictionary in PERSONAL_STORY_ARCS:
		if str(arc.get("id", "")) == arc_id:
			return arc
	return {}


func get_personal_story_stage(arc_id: String) -> int:
	var st_v: Variant = personal_story_arcs.get(arc_id, {})
	if typeof(st_v) == TYPE_DICTIONARY:
		return clampi(int((st_v as Dictionary).get("stage", 0)), 0, 3)
	return 0


func is_personal_story_unlocked(arc_id: String) -> bool:
	if sandbox_all_unlocked or get_personal_story_stage(arc_id) > 0:
		return true
	match arc_id:
		"arc_snezhinka":
			return is_snezhinka_ready_for_visits()
		"arc_swamp_master":
			return is_snezhinka_with_gnezdyuh() and (is_villager_met("swamp_master") or has_arc_flag("arc2_swamp_talked"))
		"arc_strawberry_blueberry":
			return is_snezhinka_with_gnezdyuh() and (is_villager_met("strawberry_popuh") or is_villager_met("blueberry_popuh"))
		"arc_takashi_fire":
			return is_snezhinka_with_gnezdyuh() and (is_villager_met("healer_trepuh") or is_villager_met("healer_popuh") or is_villager_met("fire_popuh"))
		"arc_larn_otsi":
			return is_snezhinka_with_gnezdyuh() and (is_villager_met("larn") or is_villager_met("otsi"))
		_:
			return is_snezhinka_with_gnezdyuh()


func get_personal_story_lock_hint(arc_id: String) -> String:
	match arc_id:
		"arc_snezhinka":
			return "Ещё не время — сначала познакомься с Хозяином Болот, а потом загляни к Снежинке в садик Гнездюха."
		"arc_swamp_master":
			return "Ещё не время — откроется со временем, после знакомства с Хозяином Болот."
		"arc_strawberry_blueberry":
			return "Ещё не время — откроется после знакомства с Клубничной попушечкой или Черничным попушком."
		"arc_takashi_fire":
			return "Ещё не время — откроется после знакомства с Лечебным попухом или Огонёчком."
		"arc_larn_otsi":
			return "Ещё не время — откроется со временем, после знакомства с Ларном и Оци."
		_:
			return "Ещё не время — эта история откроется по мере прохождения заданий."


func get_personal_story_choices(arc_id: String) -> Array:
	var st_v: Variant = personal_story_arcs.get(arc_id, {})
	if typeof(st_v) == TYPE_DICTIONARY:
		var ch_v: Variant = (st_v as Dictionary).get("choices", [])
		if typeof(ch_v) == TYPE_ARRAY:
			return (ch_v as Array).duplicate()
	return []


func advance_personal_story(arc_id: String, choice_id: String, trait_id: String = "kind") -> Dictionary:
	var arc_def: Dictionary = get_personal_story_arc_def(arc_id)
	if arc_def.is_empty():
		return {"ok": false}
	var cur_stage: int = get_personal_story_stage(arc_id)
	if cur_stage >= 3:
		return {"ok": false, "already_done": true, "stage": 3}
	var prev_choices: Array = get_personal_story_choices(arc_id)
	prev_choices.append(choice_id)
	var next_stage: int = cur_stage + 1
	var completed: bool = next_stage >= 3
	var souvenir_name: String = str(arc_def.get("souvenir_name", ""))
	personal_story_arcs[arc_id] = {
		"stage": next_stage,
		"choices": prev_choices,
		"completed": completed,
		"souvenir": souvenir_name if completed else "",
	}
	# Record VN trait & reward friendship + rainbow buttons!
	if not trait_id.is_empty():
		vn_traits[trait_id] = int(vn_traits.get(trait_id, 0)) + 1
	var speakers_v: Variant = arc_def.get("speakers", [])
	if typeof(speakers_v) == TYPE_ARRAY:
		for sp_v in (speakers_v as Array):
			var sp_id: String = str(sp_v)
			if not sp_id.is_empty():
				add_villager_hearts(sp_id, 2 if completed else 1)
	var btn_reward: int = 4 if completed else 1
	rainbow_buttons += btn_reward
	change_fluffiness(10 if completed else 5)
	EventBus.personal_story_updated.emit(arc_id, next_stage)
	check_achievements()
	_broadcast()
	return {
		"ok": true,
		"stage": next_stage,
		"completed": completed,
		"buttons": btn_reward,
		"souvenir_name": souvenir_name,
	}


func get_item_count(item_id: String) -> int:
	return int(inventory.get(item_id, 0))


func has_item(item_id: String, required: int = 1) -> bool:
	return get_item_count(item_id) >= maxi(1, required)


func remove_item(item_id: String, amount: int = 1) -> bool:
	var cur := int(inventory.get(item_id, 0))
	if cur < amount or amount <= 0:
		return false
	var nxt := cur - amount
	if nxt <= 0:
		inventory.erase(item_id)
	else:
		inventory[item_id] = nxt
	EventBus.item_collected.emit(item_id, 0)
	return true


func _unlock_swamp_lore(lore_id: String) -> void:
	if not lore_id.is_empty() and not swamp_lore_unlocked.has(lore_id):
		swamp_lore_unlocked.append(lore_id)


func is_swamp_dome_active() -> bool:
	return is_well_rested() or equipped_wardrobe.get("aura", "") == "swamp_dome_aura"


func get_swamp_council_progress() -> Dictionary:
	var done := 0
	if swamp_council_moles_done:
		done += 1
	if swamp_council_coffee_done:
		done += 1
	if swamp_blessing_done:
		done += 1
	return {
		"done": done,
		"total": 3,
		"moles": swamp_council_moles_done,
		"coffee": swamp_council_coffee_done,
		"blessing": swamp_blessing_done,
	}


func complete_swamp_mole_peace() -> bool:
	if swamp_council_moles_done:
		return false
	if get_item_count("mint") < 1 or get_item_count("bog_cotton") < 1:
		return false
	remove_item("mint", 1)
	remove_item("bog_cotton", 1)
	swamp_council_moles_done = true
	_unlock_swamp_lore("mole_burrows")
	add_villager_hearts("swamp_master", 2)
	add_item("fluff_comb", 1, true)
	award_crown_milestone("swamp_moles_peace", 3)
	check_achievements()
	EventBus.toast_message.emit("Хозяин Болот: кротики успокоены, норы укрыты мятой и пушицей! (+3% Короны)")
	_broadcast()
	return true


func brew_swamp_coffee_cup() -> bool:
	if swamp_council_coffee_done:
		return false
	if get_item_count("hazelnut") < 1 or get_item_count("cloudberry") < 1:
		return false
	remove_item("hazelnut", 1)
	remove_item("cloudberry", 1)
	swamp_council_coffee_done = true
	energy = minf(100.0, energy + 25.0)
	_unlock_swamp_lore("strong_coffee")
	add_villager_hearts("swamp_master", 2)
	award_crown_milestone("swamp_coffee_brew", 3)
	check_achievements()
	EventBus.toast_message.emit("Ароматный крепкий кофе готов! Хозяин Болот в восторге! (+3% Короны)")
	_broadcast()
	return true


func activate_swamp_wash_tub_and_dome() -> void:
	fluffiness = maxi(fluffiness, 95)
	cleanliness = 100.0
	groom = 100.0
	energy = 100.0
	well_rested_timer = maxf(well_rested_timer, 180.0)
	_was_trepuh = false
	_unlock_swamp_lore("warm_dome")
	award_crown_milestone("swamp_wash_tub_first", 2)
	check_achievements()
	EventBus.toast_message.emit("✦ Купание в волшебном корыте и Тёплый купол восстановили пушистость на 100%!")
	_broadcast()


func gift_swamp_wooden_comb() -> bool:
	if swamp_comb_gifted or get_item_count("fluff_comb") < 1:
		return false
	remove_item("fluff_comb", 1)
	swamp_comb_gifted = true
	_unlock_swamp_lore("wooden_combs")
	add_villager_hearts("swamp_master", 1)
	award_crown_milestone("swamp_comb_gift", 2)
	check_achievements()
	EventBus.toast_message.emit("◆ Хозяин Болот принял деревянный гребешок для коллекции! (+2% Короны)")
	_broadcast()
	return true


func record_swamp_pea_win(round_num: int) -> void:
	swamp_pea_wins += 1
	_unlock_swamp_lore("pea_game")
	add_item("pea", 2, true)
	add_item("hazelnut", 1, true)
	award_crown_milestone("swamp_pea_round_%d" % clampi(round_num, 1, 3), 1)
	if swamp_pea_wins == 1:
		add_villager_hearts("swamp_master", 1)
	check_achievements()
	EventBus.toast_message.emit("★ Горошек найден! Получено +2 Горошка и +1 Орешек (+1% Короны)")
	_broadcast()


func claim_swamp_master_blessing() -> bool:
	if swamp_blessing_done:
		return false
	if not (swamp_council_moles_done and swamp_council_coffee_done and swamp_pea_wins >= 1):
		return false
	swamp_blessing_done = true
	_unlock_swamp_lore("antler_nests")
	_unlock_swamp_lore("ugolek_name")
	_unlock_swamp_lore("popuhovedenie")
	add_villager_hearts("swamp_master", 2)
	unlock_wardrobe_item("swamp_dome_aura")
	award_crown_milestone("swamp_blessing", 5)
	check_achievements()
	EventBus.toast_message.emit("✦ Получено благословение «Тёплый купол»! Аура открыта в гардеробе (+5% Короны)")
	_broadcast()
	return true


func perform_otsi_braid_ride() -> void:
	castle_braid_rides += 1
	change_fluffiness(25)
	restore_groom(25.0)
	restore_energy(20.0)
	add_villager_hearts("otsi", 1)
	award_crown_milestone("otsi_braid_first", 4)
	EventBus.toast_message.emit("Оци покатала тебя на мягкой косе! (+25 пушёности, +1♥)")
	check_achievements()
	_broadcast()


func advance_trepuhokos_wash() -> int:
	if castle_trepuhokos_stage <= 0:
		castle_trepuhokos_stage = 1
		EventBus.toast_message.emit("Ты намылил колючий «трепух» — пора как следует его прочесать!")
		return 1
	if castle_trepuhokos_stage == 1:
		castle_trepuhokos_stage = 2
		add_item("sweet_coconut_water", 2, true)
		add_item("southern_peach", 2, true)
		change_fluffiness(20)
		add_villager_hearts("otsi", 1)
		add_villager_hearts("larn", 1)
		award_crown_milestone("castle_trepuhokos", 5)
		mark_arc_flag("arc6_trepuhokos_done")
		EventBus.toast_message.emit("Это же не трепух, а сладкий Трепухокос! +2 Кокосовая водичка и +2 Южный персик (+5% Короны)")
		check_achievements()
		_broadcast()
		return 2
	return 2


func perform_otsi_mirror_call() -> bool:
	var is_first := not castle_mirror_called
	castle_mirror_called = true
	if is_first:
		add_villager_hearts("otsi", 1)
		add_villager_hearts("larn", 1)
		award_crown_milestone("castle_mirror_call", 4)
		mark_arc_flag("arc6_mirror_called")
		EventBus.toast_message.emit("Зеркальце засияло тёплым приветом от Оци и Ларна! (+4% Короны)")
		check_achievements()
		_broadcast()
	return is_first


func record_coffee_race_result(score: int, won: bool) -> Dictionary:
	var new_best := score > castle_coffee_race_best
	if new_best:
		castle_coffee_race_best = score
	var first_win := false
	if won:
		first_win = castle_coffee_race_wins == 0
		castle_coffee_race_wins += 1
		unlock_wardrobe_item("otsi_gold_ribbon")
		add_item("otsi_berry_pie", 1, true)
		award_crown_milestone("castle_coffee_race", 5)
		change_fluffiness(15)
		add_villager_hearts("larn", 1)
		add_villager_hearts("otsi", 1)
		EventBus.toast_message.emit("Победа в кофейной гонке! Лента Оци открыта и +1 Ягодный пирог!")
		check_achievements()
		_broadcast()
	return {"won": won, "new_best": new_best, "first_win": first_win, "score": score}


func read_larn_story(story_id: String) -> bool:
	if story_id.is_empty() or castle_stories_read.has(story_id):
		return false
	castle_stories_read.append(story_id)
	add_villager_hearts("larn", 1)
	change_fluffiness(10)
	if castle_stories_read.size() <= 5:
		award_crown_milestone("larn_story_" + story_id, 2)
	EventBus.toast_message.emit("Новая история Ларна прочитана! (+10 пушёности, +1♥)")
	check_achievements()
	_broadcast()
	return true


func perform_frost_recharge() -> bool:
	var is_first := not castle_frost_recharged
	castle_frost_recharged = true
	energy = 100.0
	change_fluffiness(20)
	restore_cleanliness(15.0)
	_emit_needs()
	if is_first:
		award_crown_milestone("castle_frost_recharge", 3)
	EventBus.toast_message.emit("Морозный кристалл вернул бодрость и свежесть! (Энергия 100%)")
	check_achievements()
	_broadcast()
	return is_first


func complete_pie_trial() -> bool:
	var is_first := not castle_pie_trial_done
	castle_pie_trial_done = true
	if is_first:
		unlock_wardrobe_item("larn_dragon_sparks")
		add_item("otsi_berry_pie", 3, true)
		add_villager_hearts("larn", 2)
		add_villager_hearts("otsi", 2)
		add_villager_hearts("swamp_master", 2)
		award_crown_milestone("castle_pie_trial", 8)
		mark_arc_flag("arc6_trial_done")
		EventBus.toast_message.emit("Испытание Пирогом пройдено! Открыта аура Искр Ларна и +3 Пирога Оци! (+8% Короны)")
		check_achievements()
		_broadcast()
	return is_first


func mark_castle_play_watched() -> void:
	var is_first := not castle_play_watched
	castle_play_watched = true
	if is_first:
		award_crown_milestone("castle_play_4acts", 5)
		change_fluffiness(15)
		EventBus.toast_message.emit("Спектакль в 4 действиях окончен! Браво! (+15 пушёности, +5% Короны)")
		check_achievements()
		_broadcast()


# ── Underground Popuhovo («Подземное Попухово · Корневые Ходы») ──

func mark_dungeon_visited() -> void:
	dungeon_visited = true
	mark_arc_flag("dungeon_visited")
	EventBus.dungeon_progress_changed.emit()
	check_achievements()


func light_dungeon_stone(stone_id: String) -> bool:
	if stone_id.is_empty() or dungeon_stones_lit.has(stone_id):
		return false
	dungeon_stones_lit.append(stone_id)
	add_crown_progress(1)
	EventBus.dungeon_progress_changed.emit()
	check_achievements()
	return true


func read_dungeon_tablet(tablet_id: String) -> bool:
	if tablet_id.is_empty() or dungeon_tablets_read.has(tablet_id):
		return false
	dungeon_tablets_read.append(tablet_id)
	add_crown_progress(1)
	EventBus.dungeon_progress_changed.emit()
	check_achievements()
	return true


func collect_dungeon_gem(gem_id: String, item_id: String) -> bool:
	if gem_id.is_empty() or dungeon_gems_found.has(gem_id):
		return false
	dungeon_gems_found.append(gem_id)
	if not item_id.is_empty():
		add_item(item_id, 1)
	EventBus.dungeon_progress_changed.emit()
	check_achievements()
	return true


func awaken_dungeon_shrine() -> bool:
	if dungeon_stones_lit.size() < 4 or dungeon_shrine_awakened:
		return false
	dungeon_shrine_awakened = true
	mark_arc_flag("dungeon_shrine_awakened")
	add_crown_progress(6)
	EventBus.dungeon_progress_changed.emit()
	EventBus.side_quest_changed.emit("underground_dungeon", 2)
	check_achievements()
	return true


func rescue_dungeon_trepuh() -> bool:
	if dungeon_trepuh_rescued:
		return false
	dungeon_trepuh_rescued = true
	_inc_year_stat("trepuhs", 1)
	mark_arc_flag("dungeon_trepuh_rescued")
	add_crown_progress(4)
	EventBus.dungeon_progress_changed.emit()
	check_achievements()
	return true


func claim_dungeon_mole_gift() -> bool:
	if dungeon_mole_gifted:
		return false
	dungeon_mole_gifted = true
	add_item("deep_medicinal_root", 2)
	EventBus.dungeon_progress_changed.emit()
	return true


func complete_gribunchik_quiz() -> bool:
	if dungeon_gribunchik_quiz_done:
		return false
	dungeon_gribunchik_quiz_done = true
	add_item("chanterelle_shroom", 2)
	add_item("mushroom_pie", 1)
	add_crown_progress(1)
	EventBus.dungeon_progress_changed.emit()
	return true


func claim_dungeon_pea_stash() -> bool:
	var today: int = TimeSystem.total_days
	if dungeon_pea_stash_day == today:
		return false
	dungeon_pea_stash_day = today
	add_item("pea", 2)
	add_item("blueberry", 1)
	EventBus.dungeon_progress_changed.emit()
	return true


func get_dungeon_summary() -> Dictionary:
	return {
		"visited": dungeon_visited,
		"stones": dungeon_stones_lit.size(),
		"stones_total": 4,
		"tablets": dungeon_tablets_read.size(),
		"tablets_total": 6,
		"gems": dungeon_gems_found.size(),
		"gems_total": 4,
		"shrine_awakened": dungeon_shrine_awakened,
		"trepuh_rescued": dungeon_trepuh_rescued,
	}


# ── Endless Sandbox Core Systems (All 7 Pillars) ──

func _default_year_stats() -> Dictionary:
	return {
		"harvests": 0,
		"dishes": 0,
		"orders": 0,
		"babies": 0,
		"gifts": 0,
		"trepuhs": 0,
		"buttons": 0,
		"max_depth": 0,
		"star3": 0,
	}


func _inc_year_stat(key: String, delta: int = 1) -> void:
	if year_stats.is_empty():
		year_stats = _default_year_stats()
	year_stats[key] = int(year_stats.get(key, 0)) + delta


func _on_endless_day_changed(_day_of_season: int, _season_id: String, _total_days: int, _year: int) -> void:
	ensure_daily_orders_and_gazette()
	ensure_active_baby()
	get_today_nest_guest()
	get_today_fashion_theme()
	# Passive morning Village Upgrade perks!
	if get_village_upgrade_level("greenhouse") >= 2:
		for plot in garden_plots:
			if typeof(plot) == TYPE_DICTIONARY and not str((plot as Dictionary).get("seed_id", "")).is_empty():
				(plot as Dictionary)["watered"] = true
		EventBus.garden_changed.emit()
	if get_village_upgrade_level("bakery") >= 3:
		var auto_rev: int = 8
		day_stats["morning_passive_buttons"] = int(day_stats.get("morning_passive_buttons", 0)) + auto_rev
		add_rainbow_buttons(auto_rev)
		EventBus.toast_message.emit("★ Королевская витрина Пекарни принесла +%d пуговок с утра!" % auto_rev)
	var prev_news_day: int = newspaper_last_day
	var issue: Dictionary = ensure_today_newspaper()
	if prev_news_day != TimeSystem.total_days and not issue.is_empty():
		var inum: int = int(issue.get("issue_num", 1))
		EventBus.newspaper_published.emit(inum)
		EventBus.toast_message.emit("✦ Вышел «Попух-Вестник» №%d: %s" % [inum, str(issue.get("headline", "Свежие вести Попухово!"))])
	EventBus.lore_progress_changed.emit()


func _on_endless_year_ended(completed_year: int) -> void:
	if not unlocked_nest_decor.has("annual_year_trophy"):
		unlocked_nest_decor.append("annual_year_trophy")
		EventBus.nest_decor_changed.emit("annual_year_trophy", is_nest_decor_placed("annual_year_trophy"))
	var has_entry: bool = false
	for ch: Dictionary in yearly_chronicles:
		if int(ch.get("year", -1)) == completed_year:
			has_entry = true
			break
	if not has_entry:
		var chronicle: Dictionary = get_year_almanac_snapshot(completed_year)
		yearly_chronicles.append(chronicle)
	year_stats = _default_year_stats()
	add_rainbow_buttons(5)
	EventBus.toast_message.emit("★ Завершён Год %d в Попухово! В гнезде открыт Кубок Года и +5 Радужных пуговок!" % completed_year)
	check_achievements()


# Pillar 1 — Daily Procedural Orders, Gazette Events & Rainbow Buttons

func add_rainbow_buttons(delta: int) -> void:
	if delta == 0:
		return
	rainbow_buttons = maxi(0, rainbow_buttons + delta)
	if delta > 0:
		_inc_year_stat("buttons", delta)
		record_day_stat("buttons_earned", delta)
	EventBus.rainbow_buttons_changed.emit(rainbow_buttons)


func spend_rainbow_buttons(cost: int) -> bool:
	if cost <= 0:
		return true
	if rainbow_buttons < cost:
		return false
	rainbow_buttons -= cost
	EventBus.rainbow_buttons_changed.emit(rainbow_buttons)
	return true


func get_daily_event_def() -> Dictionary:
	if DAILY_EVENTS.has(daily_event_id):
		return (DAILY_EVENTS[daily_event_id] as Dictionary).duplicate()
	return (DAILY_EVENTS["berry_boom"] as Dictionary).duplicate()


func _resolve_villager_display_name(species_id: String) -> String:
	var pdef: Dictionary = DataRegistry.get_popushok(species_id)
	var nkey: String = str(pdef.get("name_key", ""))
	if not nkey.is_empty():
		var loc_name: String = DataRegistry.loc(nkey)
		if loc_name != nkey and not loc_name.is_empty():
			return loc_name
	return str(DAILY_ORDER_SPEAKER_FALLBACKS.get(species_id, species_id))


func ensure_daily_orders_and_gazette() -> void:
	var today: int = TimeSystem.total_days
	if daily_order_day == today and not daily_orders.is_empty() and DAILY_EVENTS.has(daily_event_id):
		return
	daily_order_day = today
	var rng := RandomNumberGenerator.new()
	var season_idx: int = maxi(0, TimeSystem.SEASONS.find(TimeSystem.season_id))
	rng.seed = int(today * 7919 + TimeSystem.year * 104729 + season_idx * 997 + 42)

	var event_keys: Array[String] = [
		"berry_boom", "pie_day", "star_shimmer", "deep_spores", "shustrik_sale", "cozy_tea",
	]
	daily_event_id = event_keys[rng.randi() % event_keys.size()]

	var avail_villagers: Array[String] = DAILY_ORDER_VILLAGERS.duplicate()
	var used_items: Array[String] = []
	daily_orders.clear()

	for slot_idx: int in range(3):
		var tier_pool: Array[Dictionary] = []
		for tpl: Dictionary in DAILY_ORDER_TEMPLATES:
			var iid: String = str(tpl.get("item_id", ""))
			if int(tpl.get("tier", 0)) == slot_idx and not used_items.has(iid):
				tier_pool.append(tpl)
		if tier_pool.is_empty():
			for tpl: Dictionary in DAILY_ORDER_TEMPLATES:
				var iid: String = str(tpl.get("item_id", ""))
				if not used_items.has(iid):
					tier_pool.append(tpl)
		var picked_tpl: Dictionary = tier_pool[rng.randi() % tier_pool.size()]
		var item_id: String = str(picked_tpl.get("item_id", "strawberry"))
		used_items.append(item_id)

		var v_idx: int = rng.randi() % avail_villagers.size()
		var sp_id: String = avail_villagers[v_idx]
		avail_villagers.remove_at(v_idx)
		var sp_name: String = _resolve_villager_display_name(sp_id)

		daily_orders.append({
			"id": "daily_%d_%d" % [today, slot_idx],
			"species_id": sp_id,
			"speaker_name": sp_name,
			"title": str(picked_tpl.get("title", "Поручение жителя")),
			"item_id": item_id,
			"required": maxi(1, int(picked_tpl.get("required", 1))),
			"reward_buttons": maxi(1, int(picked_tpl.get("reward_buttons", 2))),
			"reward_crown": maxi(1, int(picked_tpl.get("reward_crown", 1))),
			"completed": false,
		})
	EventBus.daily_orders_changed.emit()


func complete_daily_order(index: int) -> Dictionary:
	ensure_daily_orders_and_gazette()
	if index < 0 or index >= daily_orders.size():
		return {"ok": false, "reward_buttons": 0, "msg": "Поручение не найдено."}
	var ord: Dictionary = daily_orders[index]
	if bool(ord.get("completed", false)):
		return {"ok": false, "reward_buttons": 0, "msg": "Это поручение уже выполнено!"}
	var item_id: String = str(ord.get("item_id", ""))
	var required: int = maxi(1, int(ord.get("required", 1)))
	if not has_item(item_id, required):
		return {"ok": false, "reward_buttons": 0, "msg": "Не хватает предметов в корзинке!"}
	remove_item(item_id, required)
	ord["completed"] = true
	daily_orders[index] = ord

	var rew_buttons: int = maxi(1, int(ord.get("reward_buttons", 2)))
	var rew_crown: int = maxi(0, int(ord.get("reward_crown", 1)))
	var sp_id: String = str(ord.get("species_id", ""))
	var sp_name: String = str(ord.get("speaker_name", _resolve_villager_display_name(sp_id)))

	daily_orders_total_done += 1
	if daily_order_last_done_day < TimeSystem.total_days:
		if daily_order_last_done_day == -1 or daily_order_last_done_day >= TimeSystem.total_days - 1:
			daily_order_streak += 1
		else:
			daily_order_streak = 1
		daily_order_last_done_day = TimeSystem.total_days

	_inc_year_stat("orders", 1)
	add_rainbow_buttons(rew_buttons)
	if rew_crown > 0:
		add_crown_progress(rew_crown)
	if not sp_id.is_empty():
		add_villager_hearts(sp_id, 2)

	var msg: String = "✓ Поручение для %s выполнено! +%d пуговки, +2 ♥" % [sp_name, rew_buttons]
	EventBus.daily_orders_changed.emit()
	EventBus.toast_message.emit(msg)
	check_achievements()
	return {"ok": true, "reward_buttons": rew_buttons, "reward_crown": rew_crown, "msg": msg}


# Pillar 2 — Deep Burrows Progress

func record_deep_burrow_floor(depth: int) -> bool:
	var d: int = maxi(1, depth)
	deep_burrow_total_floors += 1
	var is_new_record: bool = d > deep_burrow_max_depth
	deep_burrow_max_depth = maxi(deep_burrow_max_depth, d)
	if year_stats.is_empty():
		year_stats = _default_year_stats()
	year_stats["max_depth"] = maxi(int(year_stats.get("max_depth", 0)), d)
	EventBus.deep_burrow_progress_changed.emit(d)
	check_achievements()
	return is_new_record


func record_deep_relic(relic_id: String) -> bool:
	if relic_id.is_empty():
		return false
	add_item(relic_id, 1, true)
	var is_new: bool = not deep_relics_found.has(relic_id)
	if is_new:
		deep_relics_found.append(relic_id)
		add_crown_progress(3)
		add_rainbow_buttons(3)
		var rdef: Dictionary = DataRegistry.get_item(relic_id)
		var rname: String = DataRegistry.loc(str(rdef.get("name_key", relic_id)))
		EventBus.toast_message.emit("★ Новая реликвия Глубин: %s! (+3 пуговки, +3%% Короны)" % rname)
	EventBus.deep_burrow_progress_changed.emit(deep_burrow_max_depth)
	check_achievements()
	return is_new


func record_deep_trepuh_calmed() -> void:
	deep_burrow_trepuhs_calmed += 1
	_inc_year_stat("trepuhs", 1)
	add_rainbow_buttons(2)
	add_crown_progress(1)
	EventBus.deep_burrow_progress_changed.emit(deep_burrow_max_depth)
	check_achievements()


# Pillar 3 — Kindergarten Baby Popushok Nursery

func ensure_active_baby() -> Dictionary:
	if not active_baby.is_empty():
		return active_baby
	var used_names: Array[String] = []
	for gb: Dictionary in graduated_babies:
		used_names.append(str(gb.get("name", "")))
	var avail_names: Array[String] = []
	for bn: String in BABY_NAMES:
		if not used_names.has(bn):
			avail_names.append(bn)
	if avail_names.is_empty():
		avail_names = BABY_NAMES.duplicate()
	var rng := RandomNumberGenerator.new()
	rng.seed = int(TimeSystem.total_days * 3571 + graduated_babies.size() * 131 + TimeSystem.year * 991 + 17)
	var chosen_name: String = avail_names[rng.randi() % avail_names.size()]
	var pal: Dictionary = BABY_PALETTES[rng.randi() % BABY_PALETTES.size()]
	var chosen_trait: String = BABY_TRAITS[rng.randi() % BABY_TRAITS.size()]
	active_baby = {
		"id": "baby_%d_%d" % [TimeSystem.total_days, graduated_babies.size() + 1],
		"name": chosen_name,
		"palette_id": str(pal.get("id", "strawberry_cream")),
		"palette_label": str(pal.get("label", "Клубничный крем")),
		"tint_hex": str(pal.get("tint_hex", "#ffb7c8")),
		"accent_hex": str(pal.get("accent_hex", "#e85d82")),
		"trait": chosen_trait,
		"care_xp": 0,
		"stage": 1,
		"fed_day": -1,
		"fluffed_day": -1,
		"played_day": -1,
		"arrived_day": TimeSystem.total_days,
	}
	EventBus.baby_nursery_changed.emit()
	return active_baby


func care_for_baby(action: String) -> Dictionary:
	ensure_active_baby()
	var today: int = TimeSystem.total_days
	var day_key: String = ""
	var xp_gain: int = 20
	var verb_text: String = ""
	match action:
		"feed":
			day_key = "fed_day"
			xp_gain = 25
			verb_text = "угостился сладкой ягодкой"
		"fluff":
			day_key = "fluffed_day"
			xp_gain = 22
			verb_text = "бережно расчёсан и запушён"
		"play":
			day_key = "played_day"
			xp_gain = 20
			verb_text = "весело поиграл с погремушкой"
		_:
			return {"ok": false, "graduated": false, "msg": "Неизвестное действие заботы."}

	var bname: String = str(active_baby.get("name", "Малыш"))
	if int(active_baby.get(day_key, -1)) == today:
		return {
			"ok": false,
			"already_done": true,
			"graduated": false,
			"baby": active_baby.duplicate(),
			"msg": "%s уже получил эту заботу сегодня! Загляни завтра." % bname,
		}

	active_baby[day_key] = today
	var care_xp: int = int(active_baby.get("care_xp", 0)) + xp_gain
	active_baby["care_xp"] = care_xp
	active_baby["stage"] = clampi(1 + int(care_xp / 25), 1, 4)
	change_fluffiness(8)

	if care_xp >= 100:
		var grad: Dictionary = active_baby.duplicate(true)
		grad["stage"] = 4
		grad["graduated_day"] = today
		grad["graduated_year"] = TimeSystem.year
		grad["graduated_season"] = TimeSystem.season_id
		graduated_babies.append(grad)
		_inc_year_stat("babies", 1)
		add_rainbow_buttons(4)
		add_crown_progress(3)
		add_item("river_pearl", 1, true)
		add_item("star_golden_berry", 1, true)
		active_baby = {}
		ensure_active_baby()
		check_achievements()
		var grad_msg: String = "★ Малыш %s вырос и выпустился! (+4 пуговки, +1 Жемчужинка, +1 Золотая ягодка, +3%% Короны)" % bname
		EventBus.toast_message.emit(grad_msg)
		return {
			"ok": true,
			"graduated": true,
			"graduated_baby": grad,
			"baby": active_baby.duplicate(),
			"xp_gain": xp_gain,
			"msg": grad_msg,
		}

	EventBus.baby_nursery_changed.emit()
	var care_msg: String = "♥ %s %s! (%d/100 умений, +8 пушёности)" % [bname, verb_text, care_xp]
	EventBus.toast_message.emit(care_msg)
	return {
		"ok": true,
		"graduated": false,
		"baby": active_baby.duplicate(),
		"xp_gain": xp_gain,
		"msg": care_msg,
	}


# Pillar 4 — Star Quality (★ / ★★ / ★★★)

func roll_item_star_quality(item_id: String, bonus_luck: float = 0.0) -> int:
	var luck: float = maxf(0.0, bonus_luck)
	if daily_event_id == "star_shimmer":
		luck += 0.18
	luck += 0.05 * float(crown_prestige_level)
	var p3: float = clampf(0.05 + luck * 0.45, 0.05, 0.55)
	var p2: float = clampf(0.18 + luck * 0.85, 0.18, 0.75)
	var r: float = randf()
	var stars: int = 1
	if r < p3:
		stars = 3
	elif r < p3 + p2:
		stars = 2
	if not item_id.is_empty():
		var prev: int = int(item_best_stars.get(item_id, 0))
		item_best_stars[item_id] = maxi(prev, stars)
	if stars == 3:
		star_three_count += 1
		_inc_year_stat("star3", 1)
		add_rainbow_buttons(1)
		var idef: Dictionary = DataRegistry.get_item(item_id)
		var iname: String = DataRegistry.loc(str(idef.get("name_key", item_id)))
		if idef.is_empty():
			var wdef: Dictionary = get_water_treasure_def(item_id)
			if not wdef.is_empty():
				iname = str(wdef.get("name", item_id))
		EventBus.toast_message.emit("★★★ Сияющая находка: %s! (+1 Радужная пуговка)" % iname)
	return stars


func get_item_best_stars(item_id: String) -> int:
	return clampi(int(item_best_stars.get(item_id, 0)), 0, 3)


# Pillar 5 — Crown Prestige Stars & Live Nest Guests

func get_crown_roman_numeral() -> String:
	if crown_prestige_level <= 0:
		return ""
	const ROMANS: Array[String] = ["", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"]
	if crown_prestige_level < ROMANS.size():
		return ROMANS[crown_prestige_level]
	return str(crown_prestige_level + 1)


func get_today_nest_guest() -> String:
	var today: int = TimeSystem.total_days
	if nest_guest_day == today and not nest_guest_species.is_empty():
		return nest_guest_species
	nest_guest_day = today
	var preferred: Array[String] = []
	for sp: String in NEST_GUEST_POOL:
		if get_villager_hearts(sp) >= 1:
			preferred.append(sp)
	var pool: Array[String] = preferred if not preferred.is_empty() else NEST_GUEST_POOL
	var rng := RandomNumberGenerator.new()
	rng.seed = int(today * 6271 + TimeSystem.year * 919 + 13)
	nest_guest_species = pool[rng.randi() % pool.size()]
	return nest_guest_species


func is_today_nest_guest_served() -> bool:
	return nest_guest_served_day == TimeSystem.total_days


func host_nest_guest_tea(species_id: String = "") -> Dictionary:
	if is_today_nest_guest_served():
		return {"ok": false, "already_served": true, "msg": "Сегодняшний гость уже угощён тёплым чаем!"}
	var sp: String = species_id if not species_id.is_empty() else get_today_nest_guest()
	nest_guest_served_day = TimeSystem.total_days
	nest_guests_hosted += 1
	var hearts_gain: int = 3 if daily_event_id == "cozy_tea" else 2
	add_villager_hearts(sp, hearts_gain)
	add_rainbow_buttons(2)
	add_crown_progress(2)
	var treat_id: String = NEST_GUEST_TREATS[randi() % NEST_GUEST_TREATS.size()]
	add_item(treat_id, 1, true)
	change_fluffiness(12)
	EventBus.nest_guest_hosted.emit(sp)
	check_achievements()
	var vname: String = _resolve_villager_display_name(sp)
	var tdef: Dictionary = DataRegistry.get_item(treat_id)
	var tname: String = DataRegistry.loc(str(tdef.get("name_key", treat_id)))
	var msg: String = "♥ Чаепитие с гостем (%s)! +%d ♥, +2 пуговки, гостинец: %s!" % [vname, hearts_gain, tname]
	EventBus.toast_message.emit(msg)
	return {
		"ok": true,
		"species_id": sp,
		"hearts_gain": hearts_gain,
		"reward_buttons": 2,
		"reward_crown": 2,
		"treat_item": treat_id,
		"msg": msg,
	}


# Pillar 7 — Annual Almanac Snapshot

func get_year_almanac_snapshot(for_year: int = -1) -> Dictionary:
	if for_year > 0:
		for ch: Dictionary in yearly_chronicles:
			if int(ch.get("year", -1)) == for_year:
				return ch.duplicate(true)
	var snap_year: int = for_year if for_year > 0 else TimeSystem.year
	var best_id: String = ""
	var best_hearts: int = -1
	var keys_sorted: Array = villager_hearts.keys()
	keys_sorted.sort()
	for k in keys_sorted:
		var kid: String = str(k)
		var hv: int = int(villager_hearts.get(kid, 0))
		if hv > best_hearts and hv > 0:
			best_hearts = hv
			best_id = kid
	var best_name: String = _resolve_villager_display_name(best_id) if not best_id.is_empty() else "Ещё впереди"
	return {
		"year": snap_year,
		"harvests": int(year_stats.get("harvests", 0)),
		"dishes": int(year_stats.get("dishes", 0)),
		"orders": int(year_stats.get("orders", 0)),
		"babies": int(year_stats.get("babies", 0)),
		"gifts": int(year_stats.get("gifts", 0)),
		"trepuhs": int(year_stats.get("trepuhs", 0)),
		"buttons": int(year_stats.get("buttons", 0)),
		"max_depth": int(year_stats.get("max_depth", 0)),
		"star3": int(year_stats.get("star3", 0)),
		"prestige": crown_prestige_level,
		"best_friend_id": best_id,
		"best_friend_name": best_name,
		"trophy_unlocked": is_nest_decor_unlocked("annual_year_trophy"),
	}


# ── Core Canon Lore Expansion API (All 8 Lorebook Features) ──

func find_puhpix_clue(clue_id: String) -> bool:
	if clue_id.is_empty() or puhpix_clues_found.has(clue_id):
		return false
	puhpix_clues_found.append(clue_id)
	add_rainbow_buttons(1)
	EventBus.lore_progress_changed.emit()
	check_achievements()
	return true


func solve_puhpix_case() -> Dictionary:
	if puhpix_clues_found.size() < 3:
		return {"ok": false, "cases": puhpix_cases_solved}
	puhpix_cases_solved += 1
	puhpix_clues_found.clear()
	add_rainbow_buttons(4)
	add_crown_progress(3)
	EventBus.lore_progress_changed.emit()
	check_achievements()
	return {"ok": true, "cases": puhpix_cases_solved}


func record_theater_play(play_id: String, style_tag: String = "classic") -> Dictionary:
	if play_id.is_empty():
		return {"ok": false, "first": false, "style": style_tag}
	var is_first: bool = not theater_plays_staged.has(play_id)
	if is_first:
		theater_plays_staged.append(play_id)
	if not theater_posters_collected.has(play_id):
		theater_posters_collected.append(play_id)
	add_item("theater_playbill", 1, true)
	if is_first:
		add_rainbow_buttons(3)
		add_crown_progress(2)
	else:
		add_rainbow_buttons(1)
	EventBus.lore_progress_changed.emit()
	check_achievements()
	return {"ok": true, "first": is_first, "style": style_tag}


func record_sea_grotto_visit() -> void:
	sea_grotto_visited = true
	EventBus.lore_progress_changed.emit()
	check_achievements()


func collect_sea_treasure(item_id: String) -> void:
	sea_shells_collected += 1
	add_item(item_id, 1)
	roll_item_star_quality(item_id, 0.12)
	EventBus.lore_progress_changed.emit()


func befriend_sea_popushki() -> bool:
	if sea_popushki_befriended:
		return false
	sea_popushki_befriended = true
	add_rainbow_buttons(3)
	add_crown_progress(2)
	add_item("sea_shell_pearl", 1, true)
	add_villager_hearts("sea_popuh", 2)
	EventBus.lore_progress_changed.emit()
	check_achievements()
	return true


func get_today_fashion_theme() -> Dictionary:
	var today: int = TimeSystem.total_days
	if fashion_theme_day != today:
		fashion_theme_day = today
		var season_idx: int = maxi(0, TimeSystem.SEASONS.find(TimeSystem.season_id))
		var idx: int = posmod(today + season_idx, FASHION_THEMES.size())
		if TimeSystem.season_id == "winter" and posmod(TimeSystem.day_of_season, 2) == 1:
			idx = 1
		fashion_theme_id = str(FASHION_THEMES[idx].get("id", "berry_glamuh"))
	var chosen: Dictionary = FASHION_THEMES[0]
	for entry: Dictionary in FASHION_THEMES:
		if str(entry.get("id", "")) == fashion_theme_id:
			chosen = entry
			break
	return {
		"id": str(chosen.get("id", "berry_glamuh")),
		"title": str(chosen.get("title", "Ягодный гламух")),
		"desc": str(chosen.get("desc", "")),
		"submitted_today": fashion_submitted_day == today,
	}


func submit_fashion_magazine_entry() -> Dictionary:
	var theme: Dictionary = get_today_fashion_theme()
	var today: int = TimeSystem.total_days
	if fashion_submitted_day == today:
		return {
			"ok": false,
			"score": 0,
			"headline": "Сегодняшний выпуск Журнала мод уже в печати! Загляни завтра.",
		}
	var score: int = 80
	for slot_key in ["head", "neck", "face", "paws", "aura"]:
		if not str(equipped_wardrobe.get(slot_key, "")).is_empty():
			score += 4
	if fluffiness >= 80:
		score += 4
	score = clampi(score, 75, 100)
	var headline: String = "Выпуск дня: «%s» — пушистый стиль на %d из 100!" % [str(theme.get("title", "Ягодный гламух")), score]
	for entry: Dictionary in FASHION_THEMES:
		if str(entry.get("id", "")) == str(theme.get("id", "")):
			headline = str(entry.get("headline", headline))
			break
	fashion_submitted_day = today
	fashion_covers_won += 1
	add_rainbow_buttons(3)
	add_crown_progress(2)
	EventBus.lore_progress_changed.emit()
	check_achievements()
	return {"ok": true, "score": score, "headline": headline}


func record_school_course(course_id: String, correct: int, total: int) -> Dictionary:
	var safe_total: int = maxi(1, total)
	var grade: String = "Мух!" if correct >= 4 else ("Пух!" if correct == 3 else "Фух!")
	var passed: bool = grade == "Мух!" or grade == "Пух!"
	if passed and not course_id.is_empty() and not school_courses_passed.has(course_id):
		school_courses_passed.append(course_id)
	var earned_diploma: bool = false
	if not puhtestat_earned and passed and (course_id == "course_exam" or school_courses_passed.size() >= 2 or grade == "Мух!"):
		puhtestat_earned = true
		puhtestat_grade = grade
		earned_diploma = true
		add_item("puhtestat_diploma", 1, true)
		add_rainbow_buttons(4)
		add_crown_progress(3)
	elif puhtestat_earned and grade == "Мух!" and puhtestat_grade != "Мух!":
		puhtestat_grade = "Мух!"
	EventBus.lore_progress_changed.emit()
	check_achievements()
	return {"grade": grade, "earned_diploma": earned_diploma, "correct": correct, "total": safe_total}


func record_puhovik_score(height: int) -> bool:
	var clamped_h: int = maxi(0, height)
	var is_new_best: bool = clamped_h > puhovik_best_height
	puhovik_best_height = maxi(puhovik_best_height, clamped_h)
	@warning_ignore("integer_division")
	var reward_buttons: int = mini(3, maxi(1, int(clamped_h / 2)))
	add_rainbow_buttons(reward_buttons)
	EventBus.lore_progress_changed.emit()
	check_achievements()
	return is_new_best


func record_ice_rink_trick() -> Dictionary:
	ice_rink_tricks_done += 1
	change_fluffiness(15)
	var bonus_buttons: int = 0
	var today: int = TimeSystem.total_days
	if ice_rink_last_reward_day != today:
		ice_rink_last_reward_day = today
		bonus_buttons = 2
		add_rainbow_buttons(bonus_buttons)
	EventBus.lore_progress_changed.emit()
	return {"ok": true, "bonus_buttons": bonus_buttons}


func set_gem_mosaic(name_txt: String, gems: Array) -> void:
	gem_mosaic_name = name_txt.strip_edges().substr(0, 16)
	gem_mosaic_gems.clear()
	for g in gems:
		var gs: String = str(g).strip_edges()
		if not gs.is_empty():
			gem_mosaic_gems.append(gs)
	EventBus.lore_progress_changed.emit()


func mark_book_read(book_id: String) -> bool:
	if book_id.is_empty() or books_read.has(book_id):
		return false
	books_read.append(book_id)
	EventBus.lore_progress_changed.emit()
	return true


func mark_altar_melody_sung() -> bool:
	var is_first: bool = not altar_melody_sung
	altar_melody_sung = true
	if is_first:
		add_rainbow_buttons(2)
		add_crown_progress(2)
	EventBus.lore_progress_changed.emit()
	return is_first


func can_claim_human_altar_gift() -> bool:
	return human_gift_day != TimeSystem.total_days


func claim_human_altar_gift() -> Dictionary:
	if not can_claim_human_altar_gift():
		return {
			"ok": false,
			"note": "Сегодняшний дар от соседней деревни уже собран — загляни к Пухалтарю завтра!",
			"item_id": "",
		}
	var note: String = HUMAN_ALTAR_NOTES[posmod(human_gifts_claimed, HUMAN_ALTAR_NOTES.size())]
	human_gift_day = TimeSystem.total_days
	human_gifts_claimed += 1
	add_item("human_village_bell", 1, true)
	add_rainbow_buttons(2)
	EventBus.lore_progress_changed.emit()
	return {"ok": true, "note": note, "item_id": "human_village_bell"}


# ── Visual Novel Branching Story Engine ──

func has_vn_flag(flag_id: String) -> bool:
	return not flag_id.is_empty() and bool(vn_flags.get(flag_id, false))


func get_vn_choice(episode_id: String) -> String:
	return str(vn_choices.get(episode_id, ""))


func is_vn_episode_unlocked(ep: Dictionary) -> bool:
	if ep.is_empty():
		return false
	var eid: String = str(ep.get("id", ""))
	if eid == "ep11_otsi_head_epilogue" or bool(ep.get("requires_coronation_and_ending", false)):
		return can_unlock_otsi_head_epilogue()
	if bool(ep.get("requires_snezhinka_escort", false)) and not sandbox_all_unlocked and not is_snezhinka_with_gnezdyuh():
		return false
	if bool(ep.get("requires_swamp_intro", false)) and not is_snezhinka_ready_for_visits():
		return false
	var min_arc: int = int(ep.get("min_arc", 1))
	if not sandbox_all_unlocked and story_arc < min_arc:
		return false
	var min_choices: int = int(ep.get("min_vn_choices", 0))
	if min_choices > 0:
		return vn_choices.size() >= min_choices or story_arc >= 6 or is_coronated()
	return true


func get_available_vn_episode_for_npc(species_id: String) -> Dictionary:
	var eps: Array[Dictionary] = DataRegistry.get_vn_episodes_for_npc(species_id)
	for ep: Dictionary in eps:
		var eid: String = str(ep.get("id", ""))
		if not eid.is_empty() and not vn_choices.has(eid) and is_vn_episode_unlocked(ep):
			return ep
	return {}


func get_any_unlocked_vn_episode_for_npc(species_id: String) -> Dictionary:
	var avail: Dictionary = get_available_vn_episode_for_npc(species_id)
	if not avail.is_empty():
		return avail
	var eps: Array[Dictionary] = DataRegistry.get_vn_episodes_for_npc(species_id)
	for ep: Dictionary in eps:
		if is_vn_episode_unlocked(ep):
			return ep
	return {}


func get_available_vn_count() -> int:
	var cnt: int = 0
	for ep: Dictionary in DataRegistry.vn_episodes:
		var eid: String = str(ep.get("id", ""))
		if not eid.is_empty() and not vn_choices.has(eid) and is_vn_episode_unlocked(ep):
			cnt += 1
	return cnt


func get_dominant_vn_trait() -> String:
	var care_v: int = int(vn_traits.get("care", 0))
	var mischief_v: int = int(vn_traits.get("mischief", 0))
	var wisdom_v: int = int(vn_traits.get("wisdom", 0))
	var max_v: int = maxi(care_v, maxi(mischief_v, wisdom_v))
	var tied: Array[String] = []
	for tid: String in ["care", "mischief", "wisdom"]:
		if int(vn_traits.get(tid, 0)) == max_v:
			tied.append(tid)
	if tied.size() == 1:
		return tied[0]
	if not vn_active_ending.is_empty():
		var edef: Dictionary = DataRegistry.get_vn_ending(vn_active_ending)
		var etrait: String = str(edef.get("trait", ""))
		if tied.has(etrait):
			return etrait
	return tied[0] if not tied.is_empty() else "care"


func get_vn_royal_title() -> String:
	if not vn_active_ending.is_empty():
		var edef: Dictionary = DataRegistry.get_vn_ending(vn_active_ending)
		var etitle: String = str(edef.get("title", ""))
		if not etitle.is_empty():
			return etitle
	if vn_choices.size() >= 1:
		var dom: String = get_dominant_vn_trait()
		var tdef: Dictionary = DataRegistry.get_vn_trait(dom)
		var ttitle: String = str(tdef.get("title", ""))
		if not ttitle.is_empty():
			return ttitle
	return "Юный Королевский попушок"


func build_vn_intro_lines(episode_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var ep: Dictionary = DataRegistry.get_vn_episode(episode_id)
	if ep.is_empty():
		return out
	var intro_raw: Variant = ep.get("intro_lines", [])
	if typeof(intro_raw) == TYPE_ARRAY:
		for ln_v in (intro_raw as Array):
			if typeof(ln_v) == TYPE_DICTIONARY:
				out.append((ln_v as Dictionary).duplicate(true))
	var cb_raw: Variant = ep.get("callback_by_flag", {})
	if typeof(cb_raw) == TYPE_DICTIONARY:
		var cb_dict: Dictionary = cb_raw as Dictionary
		var added_cb: int = 0
		for flag_k in cb_dict.keys():
			if added_cb >= 2:
				break
			var fkey: String = str(flag_k)
			if has_vn_flag(fkey):
				var cb_entry: Variant = cb_dict[flag_k]
				if typeof(cb_entry) == TYPE_DICTIONARY:
					var line_d: Dictionary = (cb_entry as Dictionary).duplicate(true)
					line_d["is_callback"] = true
					out.append(line_d)
					added_cb += 1
	return out


func apply_vn_choice(episode_id: String, choice_id: String) -> Dictionary:
	var ep: Dictionary = DataRegistry.get_vn_episode(episode_id)
	if ep.is_empty():
		return {"ok": false}
	var choices_raw: Variant = ep.get("choices", [])
	if typeof(choices_raw) != TYPE_ARRAY:
		return {"ok": false}
	var ch: Dictionary = {}
	for c_v in (choices_raw as Array):
		if typeof(c_v) == TYPE_DICTIONARY and str((c_v as Dictionary).get("id", "")) == choice_id:
			ch = c_v as Dictionary
			break
	if ch.is_empty():
		return {"ok": false}

	var is_replay: bool = vn_choices.has(episode_id)
	if is_replay:
		var old_choice_id: String = str(vn_choices.get(episode_id, ""))
		for c_v in (choices_raw as Array):
			if typeof(c_v) == TYPE_DICTIONARY and str((c_v as Dictionary).get("id", "")) == old_choice_id:
				var old_ch: Dictionary = c_v as Dictionary
				var old_flag: String = str(old_ch.get("flag", ""))
				if not old_flag.is_empty():
					vn_flags.erase(old_flag)
				var old_trait: String = str(old_ch.get("trait", ""))
				if vn_traits.has(old_trait):
					vn_traits[old_trait] = maxi(0, int(vn_traits.get(old_trait, 0)) - 1)
				break

	vn_choices[episode_id] = choice_id
	var new_flag: String = str(ch.get("flag", ""))
	if not new_flag.is_empty():
		vn_flags[new_flag] = true
	var trait_id: String = str(ch.get("trait", "care"))
	if not vn_traits.has(trait_id):
		vn_traits[trait_id] = 0
	vn_traits[trait_id] = int(vn_traits.get(trait_id, 0)) + 1

	var reward_summary: String = ""
	if not is_replay:
		var reward_parts: Array[String] = []
		var hearts_raw: Variant = ch.get("hearts", {})
		if typeof(hearts_raw) == TYPE_DICTIONARY:
			var hd: Dictionary = hearts_raw as Dictionary
			for vid_k in hd.keys():
				var hv: int = int(hd[vid_k])
				if hv > 0:
					var vid_s: String = str(vid_k)
					add_villager_hearts(vid_s, hv)
					reward_parts.append("+%d ♥ %s" % [hv, _resolve_villager_display_name(vid_s)])
		var items_raw: Variant = ch.get("items", {})
		if typeof(items_raw) == TYPE_DICTIONARY:
			var idict: Dictionary = items_raw as Dictionary
			for iid_k in idict.keys():
				var cnt: int = int(idict[iid_k])
				if cnt > 0:
					var iid_s: String = str(iid_k)
					add_item(iid_s, cnt, true)
					var idef: Dictionary = DataRegistry.get_item(iid_s)
					var iname: String = DataRegistry.loc(str(idef.get("name_key", iid_s)))
					reward_parts.append("%s ×%d" % [iname, cnt])
		var rb: int = int(ch.get("rainbow_buttons", 0))
		if rb > 0:
			add_rainbow_buttons(rb)
			reward_parts.append("+%d пуг." % rb)
		var fb: int = int(ch.get("fluff_bonus", 0))
		if fb > 0:
			change_fluffiness(fb)
			reward_parts.append("+%d пух" % fb)
		var cb: int = int(ch.get("crown_bonus", 0))
		if cb > 0:
			add_crown_progress(cb)
			reward_parts.append("+%d%% короны" % cb)
		reward_summary = " · ".join(reward_parts)
	else:
		reward_summary = "Выбор обновлён (повторная беседа)"

	var hist_entry: Dictionary = {
		"episode_id": episode_id,
		"episode_title": str(ep.get("title", episode_id)),
		"choice_id": choice_id,
		"choice_label": str(ch.get("label", choice_id)),
		"trait": trait_id,
		"memory_note": str(ch.get("memory_note", "")),
		"consequence_summary": str(ch.get("consequence_summary", "")),
		"day": TimeSystem.total_days,
	}
	var updated_idx: int = -1
	for hi in range(vn_history.size()):
		if str(vn_history[hi].get("episode_id", "")) == episode_id:
			updated_idx = hi
			break
	if updated_idx >= 0:
		vn_history[updated_idx] = hist_entry
	else:
		vn_history.append(hist_entry)

	var ending_id: String = str(ch.get("ending_id", ""))
	if not ending_id.is_empty():
		vn_active_ending = ending_id
		if not vn_unlocked_endings.has(ending_id):
			vn_unlocked_endings.append(ending_id)
		EventBus.vn_ending_unlocked.emit(ending_id)

	var deed_summary: String = str(ch.get("consequence_summary", ch.get("memory_note", "")))
	if not deed_summary.is_empty():
		log_news_deed(deed_summary)
	if episode_id == "ep11_otsi_head_epilogue":
		complete_otsi_head_epilogue()

	check_achievements()
	EventBus.vn_choice_made.emit(episode_id, choice_id, trait_id)
	EventBus.letters_updated.emit()

	var reply_lines: Array[Dictionary] = []
	var rep_raw: Variant = ch.get("reply_lines", [])
	if typeof(rep_raw) == TYPE_ARRAY:
		for rl_v in (rep_raw as Array):
			if typeof(rl_v) == TYPE_DICTIONARY:
				reply_lines.append((rl_v as Dictionary).duplicate(true))

	return {
		"ok": true,
		"memory_note": str(ch.get("memory_note", "")),
		"trait": trait_id,
		"reward_summary": reward_summary,
		"is_replay": is_replay,
		"ending_id": ending_id,
		"reply_lines": reply_lines,
	}


# ── Grand Canon Expansion API (Council, School Classroom, Human Edge, Minigames, Orchestra, Newspaper, Otsi Epilogue) ──

func _default_human_edge_state() -> Dictionary:
	return {
		"trap_disarmed": false,
		"puhpuh_sneaks": 0,
		"puhpuh_hissed": false,
		"magpie_trades_done": [],
		"fence_gifts": 0,
	}


func _ensure_human_edge_state() -> void:
	if human_edge_state.is_empty():
		human_edge_state = _default_human_edge_state()
		return
	if not human_edge_state.has("trap_disarmed"):
		human_edge_state["trap_disarmed"] = false
	if not human_edge_state.has("puhpuh_sneaks"):
		human_edge_state["puhpuh_sneaks"] = 0
	if not human_edge_state.has("puhpuh_hissed"):
		human_edge_state["puhpuh_hissed"] = false
	var trades_raw: Variant = human_edge_state.get("magpie_trades_done", [])
	if typeof(trades_raw) != TYPE_ARRAY:
		human_edge_state["magpie_trades_done"] = []
	if not human_edge_state.has("fence_gifts"):
		human_edge_state["fence_gifts"] = 0


func _has_human_edge_progress() -> bool:
	_ensure_human_edge_state()
	var trades_raw: Variant = human_edge_state.get("magpie_trades_done", [])
	var trades_arr: Array = trades_raw as Array if typeof(trades_raw) == TYPE_ARRAY else []
	return bool(human_edge_state.get("trap_disarmed", false)) \
		or int(human_edge_state.get("puhpuh_sneaks", 0)) > 0 \
		or int(human_edge_state.get("fence_gifts", 0)) > 0 \
		or not trades_arr.is_empty()


func pass_council_decree(case_id: String, choice_id: String) -> Dictionary:
	var case_data: Dictionary = DataRegistry.get_council_case(case_id)
	if case_data.is_empty():
		return {"ok": false, "msg": "Дело Совета не найдено."}
	var choices_raw: Variant = case_data.get("choices", [])
	if typeof(choices_raw) != TYPE_ARRAY:
		return {"ok": false, "msg": "Варианты решения отсутствуют."}
	var chosen: Dictionary = {}
	for c_v in (choices_raw as Array):
		if typeof(c_v) == TYPE_DICTIONARY and str((c_v as Dictionary).get("id", "")) == choice_id:
			chosen = c_v as Dictionary
			break
	if chosen.is_empty():
		return {"ok": false, "msg": "Выбранный указ не найден."}

	var is_update: bool = council_decrees.has(case_id)
	if is_update:
		var old_choice_id: String = str(council_decrees.get(case_id, ""))
		for c_v in (choices_raw as Array):
			if typeof(c_v) == TYPE_DICTIONARY and str((c_v as Dictionary).get("id", "")) == old_choice_id:
				var old_ch: Dictionary = c_v as Dictionary
				var old_eff: String = str(old_ch.get("world_effect_id", ""))
				if not old_eff.is_empty():
					active_world_decrees.erase(old_eff)
				var old_trait: String = str(old_ch.get("trait", ""))
				if vn_traits.has(old_trait):
					vn_traits[old_trait] = maxi(0, int(vn_traits.get(old_trait, 0)) - 1)
				break

	council_decrees[case_id] = choice_id
	var effect_id: String = str(chosen.get("world_effect_id", ""))
	if not effect_id.is_empty() and not active_world_decrees.has(effect_id):
		active_world_decrees.append(effect_id)

	var trait_id: String = str(chosen.get("trait", "care"))
	if not vn_traits.has(trait_id):
		vn_traits[trait_id] = 0
	vn_traits[trait_id] = int(vn_traits.get(trait_id, 0)) + 1

	var decree_title: String = str(chosen.get("decree_title", str(chosen.get("label", choice_id))))
	var news_headline: String = str(chosen.get("news_headline", "Совет Попухово принял «%s»!" % decree_title))
	var granted_buttons: int = 0
	if not is_update:
		granted_buttons = maxi(1, int(chosen.get("reward_buttons", 2)))
		add_rainbow_buttons(granted_buttons)
		add_crown_progress(2)
		var petitioner: String = str(case_data.get("petitioner_species", ""))
		if not petitioner.is_empty():
			add_villager_hearts(petitioner, 1)

	log_news_deed(news_headline)
	check_achievements()
	EventBus.council_decree_passed.emit(case_id, choice_id, trait_id)
	if is_update:
		EventBus.toast_message.emit("★ Указ Совета обновлён: «%s»!" % decree_title)
	else:
		EventBus.toast_message.emit("★ Принят указ Совета: «%s» (+%d пуг.)!" % [decree_title, granted_buttons])

	return {
		"ok": true,
		"case_id": case_id,
		"choice_id": choice_id,
		"trait": trait_id,
		"decree_title": decree_title,
		"world_effect_id": effect_id,
		"effect_desc": str(chosen.get("effect_desc", "")),
		"news_headline": news_headline,
		"reward_buttons": granted_buttons,
		"is_update": is_update,
		"total_decrees": council_decrees.size(),
	}


func has_world_decree(effect_id: String) -> bool:
	return not effect_id.is_empty() and active_world_decrees.has(effect_id)


func complete_school_lesson(teacher_id: String) -> Dictionary:
	var teacher: Dictionary = DataRegistry.get_school_teacher(teacher_id)
	if teacher.is_empty():
		return {"ok": false, "msg": "Учитель Школы Попухово не найден."}
	var tname: String = str(teacher.get("name", teacher_id))
	var stamp_name: String = str(teacher.get("stamp_name", "Школьная печать"))
	var is_new: bool = not bool(school_stamps.get(teacher_id, false))
	school_stamps[teacher_id] = true

	var reward_buttons: int = 2 if is_new else 1
	add_rainbow_buttons(reward_buttons)
	if is_new:
		add_crown_progress(2)
		change_fluffiness(10)
		log_news_deed("В классе Школы Попухово получена %s (%s)!" % [stamp_name, tname])
	else:
		change_fluffiness(6)

	var total_teachers: int = maxi(6, DataRegistry.school_teachers.size())
	var stamp_count: int = get_school_stamp_count()
	var honor_roll: bool = stamp_count >= total_teachers
	var beret_unlocked: bool = false
	if honor_roll:
		award_crown_milestone("school_honor_roll", 5)
		beret_unlocked = unlock_wardrobe_item("school_beret")
		if beret_unlocked:
			log_news_deed("★ Золотой Пухтестат! Собраны печати всех %d учителей — вручён Школьный берет Отличника!" % total_teachers)

	check_achievements()
	EventBus.school_stamp_earned.emit(teacher_id)
	if beret_unlocked:
		EventBus.toast_message.emit("★ Все %d печатей Школы собраны! Открыт Школьный берет Отличника!" % total_teachers)
	else:
		EventBus.toast_message.emit("✓ Получена %s (+%d пуг.)!" % [stamp_name, reward_buttons])

	return {
		"ok": true,
		"teacher_id": teacher_id,
		"teacher_name": tname,
		"stamp_name": stamp_name,
		"is_new": is_new,
		"stamp_count": stamp_count,
		"total_teachers": total_teachers,
		"reward_buttons": reward_buttons,
		"honor_roll_unlocked": honor_roll,
		"beret_unlocked": beret_unlocked,
	}


func get_school_stamp_count() -> int:
	var count: int = 0
	for k in school_stamps.keys():
		if bool(school_stamps.get(k, false)):
			count += 1
	return count


func do_magpie_trade(trade_id: String) -> Dictionary:
	_ensure_human_edge_state()
	var trade: Dictionary = DataRegistry.get_magpie_trade(trade_id)
	if trade.is_empty():
		return {"ok": false, "msg": "Обмен у гнезда Сороки не найден."}
	var done_raw: Variant = human_edge_state.get("magpie_trades_done", [])
	var done_arr: Array = done_raw as Array if typeof(done_raw) == TYPE_ARRAY else []
	var is_one_time: bool = bool(trade.get("one_time", false))
	if is_one_time and done_arr.has(trade_id):
		return {"ok": false, "already_done": true, "msg": "Сорока-модница уже отдала эту драгоценность!"}

	var cost_raw: Variant = trade.get("cost", {})
	var cost_dict: Dictionary = cost_raw as Dictionary if typeof(cost_raw) == TYPE_DICTIONARY else {}
	var alt_item: String = str(trade.get("alt_cost_item", ""))
	var payment: Dictionary = {}
	var can_pay: bool = true
	for ck in cost_dict.keys():
		var item_key: String = str(ck)
		var qty: int = maxi(1, int(cost_dict[ck]))
		if has_item(item_key, qty):
			payment[item_key] = qty
		elif not alt_item.is_empty() and cost_dict.size() == 1 and has_item(alt_item, qty):
			payment[alt_item] = qty
		else:
			can_pay = false
			break
	if not can_pay:
		return {"ok": false, "missing_cost": true, "msg": "Не хватает предметов в корзинке для обмена с Сорокой!"}

	for pk in payment.keys():
		remove_item(str(pk), int(payment[pk]))

	var rew_wardrobe: String = str(trade.get("reward_wardrobe", ""))
	var rew_item: String = str(trade.get("reward_item", ""))
	var rew_item_qty: int = maxi(0, int(trade.get("reward_item_qty", 0)))
	var rew_buttons: int = maxi(0, int(trade.get("reward_buttons", 0)))
	var rew_crown: int = maxi(0, int(trade.get("reward_crown", 0)))

	if not rew_wardrobe.is_empty():
		award_crown_milestone(rew_wardrobe, 2)
		unlock_wardrobe_item(rew_wardrobe)
	if not rew_item.is_empty() and rew_item_qty > 0:
		add_item(rew_item, rew_item_qty, true)
	if rew_buttons > 0:
		add_rainbow_buttons(rew_buttons)
	if rew_crown > 0:
		add_crown_progress(rew_crown)

	if not done_arr.has(trade_id):
		done_arr.append(trade_id)
		human_edge_state["magpie_trades_done"] = done_arr

	var title: String = str(trade.get("title", trade_id))
	var reply: String = str(trade.get("magpie_reply", "Карр-блеск! Отличная сделка, пушистик!"))
	log_news_deed("На Окраине за Барьером состоялся обмен с Сорокой-модницей: «%s»." % title)
	check_achievements()
	EventBus.human_edge_changed.emit()
	EventBus.toast_message.emit("★ Обмен с Сорокой: %s!" % title)

	return {
		"ok": true,
		"trade_id": trade_id,
		"title": title,
		"reply": reply,
		"reward_wardrobe": rew_wardrobe,
		"reward_item": rew_item,
		"reward_item_qty": rew_item_qty,
		"reward_buttons": rew_buttons,
		"reward_crown": rew_crown,
	}


func record_human_edge_action(action_id: String) -> Dictionary:
	_ensure_human_edge_state()
	var msg: String = ""
	var already_done: bool = false
	var reward_buttons: int = 0
	var reward_item: String = ""
	match action_id:
		"disarm_trap":
			if bool(human_edge_state.get("trap_disarmed", false)):
				already_done = true
				msg = "✓ Сырная ловушка за Барьером уже надёжно обезврежена!"
			else:
				human_edge_state["trap_disarmed"] = true
				reward_buttons = 3
				reward_item = "cheese_wedge"
				add_item("cheese_wedge", 2, true)
				add_rainbow_buttons(reward_buttons)
				add_crown_progress(3)
				log_news_deed("За Барьером обезврежена хитрая сырная ловушка — ни одна пушистая лапка не пострадала!")
				msg = "✓ Ловушка обезврежена! Сырный ломтик Сороки ×2 и +3 пуговки!"
		"puhpuh_sneak":
			var sneaks: int = int(human_edge_state.get("puhpuh_sneaks", 0)) + 1
			human_edge_state["puhpuh_sneaks"] = sneaks
			reward_buttons = 1
			add_rainbow_buttons(reward_buttons)
			if sneaks == 1:
				reward_item = "sweet_pea_pod"
				add_item("sweet_pea_pod", 1, true)
				add_crown_progress(2)
			log_news_deed("Тихая разведка мимо Древнего Пух-пуха на Окраине прошла незаметно, как ветерок!")
			msg = "✦ Тихо проскользнул мимо Древнего Пух-пуха! (+1 пуговка)"
		"puhpuh_tail_prank":
			var sneaks_p: int = int(human_edge_state.get("puhpuh_sneaks", 0)) + 1
			human_edge_state["puhpuh_sneaks"] = sneaks_p
			reward_buttons = 2
			add_rainbow_buttons(reward_buttons)
			change_fluffiness(8)
			if award_crown_milestone("puhpuh_tail_prank", 2):
				vn_traits["mischief"] = int(vn_traits.get("mischief", 0)) + 1
			log_news_deed("Озорная выходка за Барьером: кто-то легонько дёрнул Древнего Пух-пуха за колючий хвостик!")
			msg = "★ Озорной трюк с хвостиком Древнего Пух-пуха! (+2 пуговки)"
		"puhpuh_hiss":
			human_edge_state["puhpuh_hissed"] = true
			change_fluffiness(-12)
			log_news_deed("Древний Пух-пух грозно зашипел у границы Барьера — шерсть встала дыбом!")
			msg = "Древний Пух-пух грозно зашипел! Пушёность -12 — береги крылышки!"
		"fence_gift":
			var gifts: int = int(human_edge_state.get("fence_gifts", 0)) + 1
			human_edge_state["fence_gifts"] = gifts
			reward_buttons = 2
			reward_item = "cheese_wedge"
			add_item("cheese_wedge", 1, true)
			add_rainbow_buttons(reward_buttons)
			if gifts == 1:
				add_crown_progress(2)
			log_news_deed("У деревенского забора за Барьером состоялся тёплый обмен гостинцами с соседями-людьми.")
			msg = "♥ Добрый гостинец у забора! Получен Сырный ломтик Сороки и +2 пуговки!"
		_:
			return {"ok": false, "msg": "Неизвестное действие на Окраине."}

	check_achievements()
	EventBus.human_edge_changed.emit()
	if not msg.is_empty():
		EventBus.toast_message.emit(msg)
	return {
		"ok": true,
		"action_id": action_id,
		"already_done": already_done,
		"reward_buttons": reward_buttons,
		"reward_item": reward_item,
		"msg": msg,
		"state": human_edge_state.duplicate(true),
	}


func record_pea_chaos_win(rescued: int) -> Dictionary:
	var rescued_cnt: int = maxi(0, rescued)
	pea_chaos_completions += 1
	var first_win: bool = pea_chaos_completions == 1
	var reward_buttons: int = clampi(2 + floori(float(rescued_cnt) / 3.0), 2, 5)
	var pea_pods: int = maxi(1, mini(3, rescued_cnt))
	add_rainbow_buttons(reward_buttons)
	add_item("sweet_pea_pod", pea_pods, true)
	add_crown_progress(3 if first_win else 1)
	change_fluffiness(10)
	log_news_deed("Гороховый переполох укрощён! Успокоено хохочущих малышей: %d." % rescued_cnt)
	EventBus.pea_chaos_completed.emit(rescued_cnt)
	check_achievements()
	var msg: String = "★ Гороховый переполох утих! Успокоено малышей: %d (+%d пуг.)" % [rescued_cnt, reward_buttons]
	EventBus.toast_message.emit(msg)
	return {
		"ok": true,
		"rescued": rescued_cnt,
		"completions": pea_chaos_completions,
		"reward_buttons": reward_buttons,
		"pea_pods": pea_pods,
		"first_win": first_win,
		"msg": msg,
	}


func record_belyash_run(score: int, bites: int, delivered: bool) -> Dictionary:
	var safe_score: int = maxi(0, score)
	var safe_bites: int = maxi(0, bites)
	var is_new_best: bool = safe_score > belyash_best_score
	belyash_best_score = maxi(belyash_best_score, safe_score)
	var clean_delivery: bool = delivered and safe_bites == 0
	var reward_buttons: int = 0
	var msg: String = ""
	if delivered:
		if clean_delivery:
			belyash_clean_deliveries += 1
			reward_buttons = 4
			add_crown_progress(3 if belyash_clean_deliveries == 1 else 1)
			log_news_deed("Подвиг силы воли! Горячий беляш доставлен без единого укуса (счёт: %d)!" % safe_score)
			msg = "★ Безупречная доставка горячего беляша без укусов! (+4 пуг. и Горячий беляш)"
		else:
			reward_buttons = 2
			if safe_score >= 50:
				add_crown_progress(1)
			log_news_deed("Горячий беляш донесён до стола — пусть и с %d крохотными надкусами!" % safe_bites)
			msg = "✓ Горячий беляш доставлен! (+2 пуг. и Горячий беляш)"
		add_rainbow_buttons(reward_buttons)
		add_item("belyash_hot", 1, true)
	else:
		change_fluffiness(12)
		restore_hunger(35.0)
		log_news_deed("Аромат горячего беляша победил силу воли — румяное лакомство съедено прямо в пути!")
		msg = "Хрум! Горячий беляш оказался слишком вкусным — зато животик сыт и +12 пушёности!"

	check_achievements()
	if not msg.is_empty():
		EventBus.toast_message.emit(msg)
	return {
		"ok": true,
		"score": safe_score,
		"bites": safe_bites,
		"delivered": delivered,
		"clean_delivery": clean_delivery,
		"is_new_best": is_new_best,
		"best_score": belyash_best_score,
		"clean_deliveries": belyash_clean_deliveries,
		"reward_buttons": reward_buttons,
		"msg": msg,
	}


func can_unlock_otsi_head_epilogue() -> bool:
	return (is_gold_crown() or is_coronated()) and not vn_unlocked_endings.is_empty()


func complete_otsi_head_epilogue() -> void:
	var first_time: bool = not otsi_head_epilogue_done
	otsi_head_epilogue_done = true
	if first_time:
		award_crown_milestone("otsi_crowned_epilogue", 4)
		log_news_deed("★ Сбылась заветная мечта Оци: Королевский попушок и Снежинка свили уютный привал прямо на его голове!")
	check_achievements()
	EventBus.otsi_epilogue_unlocked.emit()
	if first_time:
		EventBus.toast_message.emit("♥ Особый эпилог открыт: Королевские гости на голове у Оци!")


func log_news_deed(text: String) -> void:
	var clean: String = text.strip_edges()
	if clean.is_empty():
		return
	if not daily_news_events.is_empty() and daily_news_events[daily_news_events.size() - 1] == clean:
		return
	daily_news_events.append(clean)
	while daily_news_events.size() > 12:
		daily_news_events.pop_front()


func ensure_today_newspaper() -> Dictionary:
	var today: int = TimeSystem.total_days
	if newspaper_last_day == today and not newspaper_issues.is_empty():
		return (newspaper_issues[newspaper_issues.size() - 1] as Dictionary).duplicate(true)

	var issue_num: int = newspaper_issues.size() + 1
	var season_names: Dictionary = {
		"spring": "Весна",
		"summer": "Лето",
		"autumn": "Осень",
		"winter": "Зима",
	}
	var season_ru: String = str(season_names.get(TimeSystem.season_id, "Лето"))
	var weather_notes: Dictionary = {
		"clear": "Над Попухово ясное небо — идеальная погода для полётов, пикников и просушки пуха!",
		"mushroom_rain": "Тёплый грибной дождик поливает грядки Оранжереи и будит светящиеся дождевики!",
		"mist": "У Барьера стелется мягкий туман Хозяина Болот — на опушке прячутся туманные сюрпризы.",
		"starfall": "Ночной звездопад осыпает поляны звёздной пыльцой — успей загадать желание!",
	}
	var weather_note: String = str(weather_notes.get(TimeSystem.weather_id, "Погода в долине спокойная и тёплая."))

	var deeds: Array[String] = []
	var start_idx: int = maxi(0, daily_news_events.size() - 4)
	for i in range(daily_news_events.size() - 1, start_idx - 1, -1):
		deeds.append(daily_news_events[i])

	var decree_note: String = ""
	if not council_decrees.is_empty():
		var decree_keys: Array = council_decrees.keys()
		var last_case_id: String = str(decree_keys[decree_keys.size() - 1])
		var last_choice_id: String = str(council_decrees.get(last_case_id, ""))
		var cdef: Dictionary = DataRegistry.get_council_case(last_case_id)
		var ch_list_raw: Variant = cdef.get("choices", [])
		if typeof(ch_list_raw) == TYPE_ARRAY:
			for c_v in (ch_list_raw as Array):
				if typeof(c_v) == TYPE_DICTIONARY and str((c_v as Dictionary).get("id", "")) == last_choice_id:
					var cd: Dictionary = c_v as Dictionary
					decree_note = "Указ Совета · %s: %s" % [str(cd.get("decree_title", "")), str(cd.get("effect_desc", ""))]
					break

	var vn_note: String = ""
	if not vn_history.is_empty():
		var last_vn: Dictionary = vn_history[vn_history.size() - 1]
		vn_note = str(last_vn.get("consequence_summary", ""))

	var headline: String = ""
	var lead_story: String = ""
	if not deeds.is_empty():
		headline = deeds[0]
		lead_story = "Редакция «Попух-Вестника» следит за добрыми переменами в долине! %s" % deeds[0]
	elif not active_calendar_festival_id.is_empty():
		var fdef: Dictionary = DataRegistry.get_festival(active_calendar_festival_id)
		var ftitle: String = str(fdef.get("title", "Праздник Попухово"))
		headline = "Сегодня в долине большой праздник: %s!" % ftitle
		lead_story = "На площади уже развешаны гирлянды, а из пекарни в дупле тянется аромат свежих пирогов к празднику «%s»!" % ftitle
	elif not vn_note.is_empty():
		headline = "Новая страница хроники Попухово!"
		lead_story = vn_note
	else:
		var ev_def: Dictionary = get_daily_event_def()
		headline = "%s — свежий выпуск «Попух-Вестника»!" % str(ev_def.get("title", "Доброе утро, Попухово"))
		lead_story = str(ev_def.get("desc", "Вся деревня проснулась под пение ветерка и звон утренних чашек в садике Гнездюха."))

	if deeds.is_empty():
		deeds.append("Гнездюх проветрил мягкие подУхи и заварил свежий чай с клевером.")
		if not vn_note.is_empty():
			deeds.append(vn_note)
		elif not decree_note.is_empty():
			deeds.append(decree_note)

	var record_parts: Array[String] = []
	if puhovik_best_height > 0:
		record_parts.append("Попуховик: %d пуш." % puhovik_best_height)
	if belyash_best_score > 0:
		record_parts.append("Беляш: %d очк. (чистых: %d)" % [belyash_best_score, belyash_clean_deliveries])
	if get_groomed_wild_count() > 0:
		record_parts.append("Причёсано трепухов: %d/7" % get_groomed_wild_count())
	if get_school_stamp_count() > 0:
		record_parts.append("Печатей Школы: %d/6" % get_school_stamp_count())
	if pea_chaos_completions > 0:
		record_parts.append("Гороховых переполохов укрощено: %d" % pea_chaos_completions)
	if orchestra_performances > 0:
		record_parts.append("Концертов Оркестра: %d" % orchestra_performances)
	if otsi_head_epilogue_done:
		record_parts.append("★ Особый репортаж: Король гостит на голове Оци!")
	var records_note: String = " · ".join(record_parts) if not record_parts.is_empty() else "Доска рекордов Попухово ждёт твоих первых свершений!"

	var suetun_quotes: Array[String] = [
		"Суетун: «Срочно в номер! Самый модный пух сегодня — чистый, искристый и без единого репейника!»",
		"Суетун: «Кисточки на ушках подсказывают: бусы и брошки Сороки-модницы — абсолютный хит сезона!»",
		"Суетун: «Кто сказал, что Школьный берет не для парада? Отличники нынче на всех обложках!»",
		"Суетун: «Шёлковый шампунь и капелька звёздной пыльцы — и весь Салон «Пухмух» аплодирует стоя!»",
	]
	var vnimun_quotes: Array[String] = [
		"Внимун: «Тихий вдох, мягкий пух… Даже в самый шумный день найди минутку посидеть у тёплого чая.»",
		"Внимун: «Не торопи облака — доброе слово и неторопливая забота согревают долину вернее спешки.»",
		"Внимун: «Если лапки устали от полётов, прислушайся к шелесту мяты и дай крылышкам отдохнуть.»",
		"Внимун: «Настоящее богатство Попухово — спокойный сон малышей и тёплый свет в соседних гнёздышках.»",
	]
	var veseluh_quotes: Array[String] = [
		"Веселух: «Тра-ля-мух! Кто сегодня не спел в Оркестре и не подпрыгнул на грибе-батуте — срочно на сцену!»",
		"Веселух: «Объявляю аншлаг на Театральной улице: аплодисменты принимаются в ягодных пирогах!»",
		"Веселух: «Говорят, Древний Пух-пух тоже любит музыку — только шипит не в такт! Позовём его в хор!»",
		"Веселух: «Если жизнь подбросила сладкий горошек — устраивай веселье, а не хмурь пушистые брови!»",
	]
	var q_idx: int = posmod(today + issue_num, suetun_quotes.size())

	var issue: Dictionary = {
		"issue_num": issue_num,
		"day": today,
		"day_of_season": TimeSystem.day_of_season,
		"season_id": TimeSystem.season_id,
		"season_name": season_ru,
		"year": TimeSystem.year,
		"weather_id": TimeSystem.weather_id,
		"weather_note": weather_note,
		"date_label": "Выпуск №%d · Год %d · %s, день %d" % [issue_num, TimeSystem.year, season_ru, TimeSystem.day_of_season],
		"headline": headline,
		"lead_story": lead_story,
		"deeds": deeds,
		"decree_note": decree_note,
		"records_note": records_note,
		"suetun_quote": suetun_quotes[q_idx],
		"vnimun_quote": vnimun_quotes[q_idx],
		"veseluh_quote": veseluh_quotes[q_idx],
	}
	newspaper_issues.append(issue)
	while newspaper_issues.size() > 24:
		newspaper_issues.pop_front()
	newspaper_last_day = today
	newspaper_unread = true
	return issue.duplicate(true)


func get_latest_newspaper() -> Dictionary:
	if newspaper_issues.is_empty():
		return ensure_today_newspaper()
	return (newspaper_issues[newspaper_issues.size() - 1] as Dictionary).duplicate(true)


func mark_newspaper_read() -> void:
	newspaper_unread = false


func save_custom_anthem(notes: Array) -> void:
	orchestra_custom_anthem.clear()
	for entry_v in notes:
		if orchestra_custom_anthem.size() >= 64:
			break
		if typeof(entry_v) == TYPE_DICTIONARY:
			var nd: Dictionary = entry_v as Dictionary
			orchestra_custom_anthem.append({
				"note": clampi(int(nd.get("note", 0)), 0, 7),
				"voice": str(nd.get("voice", "flute")),
				"delay": maxf(0.0, float(nd.get("delay", 0.25))),
			})
	if not orchestra_custom_anthem.is_empty():
		award_crown_milestone("orchestra_custom_anthem", 2)
		log_news_deed("♪ В Оркестре Попухово записан новый авторский гимн долины (%d нот)!" % orchestra_custom_anthem.size())
		check_achievements()
		EventBus.toast_message.emit("♪ Авторский гимн Попухово сохранён (%d нот)!" % orchestra_custom_anthem.size())


func record_orchestra_performance(song_id: String) -> void:
	orchestra_performances += 1
	var song: Dictionary = DataRegistry.get_orchestra_song(song_id)
	var song_title: String = str(song.get("title", "Авторский гимн Попухово")) if not song.is_empty() else "Авторский гимн Попухово"
	var rew_buttons: int = 2 if orchestra_performances == 1 else 1
	add_rainbow_buttons(rew_buttons)
	change_fluffiness(12)
	if orchestra_performances == 1:
		award_crown_milestone("orchestra_first_concert", 3)
	log_news_deed("♪ Аншлаг на полянке: Оркестр Попухово исполнил «%s»!" % song_title)
	check_achievements()
	EventBus.toast_message.emit("♪ Браво! Оркестр исполнил «%s» (+%d пуг., +12 пушёности)!" % [song_title, rew_buttons])


func change_fluffiness(delta: int) -> void:
	fluffiness = clampi(fluffiness + delta, 0, 100)
	var now_trepuh := is_trepuh_state()
	if now_trepuh and not _was_trepuh:
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_TREPUH_STATE"))
	_was_trepuh = now_trepuh
	EventBus.fluffiness_changed.emit(fluffiness, now_trepuh)


func reset_for_new_game() -> void:
	fluffiness = 85
	fruit_streak = 0
	crown_progress = 0
	crown_xp = 0.0
	_crown_daily_xp_key = ""
	_crown_daily_xp_earned = 0.0
	hunger = 85.0
	groom = 85.0
	cleanliness = 90.0
	energy = 95.0
	inventory.clear()
	washed_npcs.clear()
	awarded_crown_milestones.clear()
	well_rested_timer = 0.0
	flight_unlocked = true
	intro_seen = false
	story_stage = 0
	story_arc = 1
	completed_arcs.clear()
	arc_flags.clear()
	seen_cutscenes.clear()
	poetry_quest_stage = 0
	poetry_clues.clear()
	healer_washed = false
	snowflake_quest_stage = 0
	story_berries_gathered = 0
	trepuh_leading_to_bath = false
	crafted_recipes.clear()
	hotbar_pinned = ["", "", "", "", "", ""]
	total_foraged = 0
	villager_hearts.clear()
	discovered_favorites.clear()
	active_order_ids.clear()
	completed_orders_count = 0
	order_cursor = 0
	groomed_wild_popushki.clear()
	unlocked_nest_decor.clear()
	placed_nest_decor.clear()
	equipped_wardrobe = {"head": "", "neck": "", "face": "", "paws": "", "aura": ""}
	unlocked_wardrobe.clear()
	bellyache_timer = 0.0
	fluff_stress_timer = 0.0
	_weather_paw_accum = 0.0
	_footwear_warmth_accum = 0.0
	_biology_broadcast_accum = 0.0
	_last_bellyache_active = false
	_last_fluff_stress_active = false
	minigame_best_scores.clear()
	caught_moths.clear()
	caught_water_treasures.clear()
	festival_active = false
	festival_celebrated = false
	garden_plots = _default_garden_plots()
	read_letter_ids.clear()
	claimed_letter_ids.clear()
	active_companion_id = ""
	fire_spring_quest_stage = 0
	pie_festival_quest_stage = 0
	school_book_quest_stage = 0
	discovered_items.clear()
	unlocked_achievements.clear()
	photo_album.clear()
	photo_count_total = 0
	swamp_council_moles_done = false
	swamp_council_coffee_done = false
	swamp_blessing_done = false
	swamp_lore_unlocked.clear()
	swamp_pea_wins = 0
	swamp_comb_gifted = false
	castle_braid_rides = 0
	castle_coffee_race_wins = 0
	castle_coffee_race_best = 0
	castle_stories_read.clear()
	castle_trepuhokos_stage = 0
	castle_mirror_called = false
	castle_pie_trial_done = false
	castle_play_watched = false
	castle_frost_recharged = false
	nest_decor_custom_pos.clear()
	nest_furniture_placements.clear()
	nest_theme = "classic_oak"
	unlocked_yard_decor = ["yard_bench", "yard_lantern", "yard_flowerbed", "yard_mushroom_bounce"]
	yard_decor_placements.clear()
	discovered_cauldron_combos.clear()
	sandbox_buff_id = ""
	sandbox_buff_timer = 0.0
	trader_trades_done = 0
	flute_melodies_played.clear()
	picnics_hosted = 0
	active_calendar_festival_id = ""
	celebrated_festivals.clear()
	festival_activity_done_keys.clear()
	birthday_gifted_years.clear()
	player_birthday_claimed_years.clear()
	wrapped_gifts.clear()
	gifts_wrapped_total = 0
	_wrap_uid_seq = 1
	dungeon_visited = false
	dungeon_stones_lit.clear()
	dungeon_tablets_read.clear()
	dungeon_gems_found.clear()
	dungeon_shrine_awakened = false
	dungeon_trepuh_rescued = false
	dungeon_mole_gifted = false
	dungeon_gribunchik_quiz_done = false
	dungeon_pea_stash_day = -1
	rainbow_buttons = 3
	crown_prestige_level = 0
	daily_orders.clear()
	daily_order_day = -1
	daily_order_streak = 0
	daily_orders_total_done = 0
	daily_order_last_done_day = -1
	daily_event_id = "berry_boom"
	gazette_seen_day = -1
	active_baby = {}
	graduated_babies.clear()
	item_best_stars.clear()
	star_three_count = 0
	deep_burrow_max_depth = 0
	deep_burrow_total_floors = 0
	deep_burrow_trepuhs_calmed = 0
	deep_relics_found.clear()
	nest_guest_day = -1
	nest_guest_species = ""
	nest_guest_served_day = -1
	nest_guests_hosted = 0
	yearly_chronicles.clear()
	year_stats = _default_year_stats()
	puhpix_clues_found.clear()
	puhpix_cases_solved = 0
	theater_plays_staged.clear()
	theater_posters_collected.clear()
	sea_grotto_visited = false
	sea_shells_collected = 0
	sea_popushki_befriended = false
	fashion_theme_day = -1
	fashion_theme_id = "berry_glamuh"
	fashion_submitted_day = -1
	fashion_covers_won = 0
	school_courses_passed.clear()
	puhtestat_grade = ""
	puhtestat_earned = false
	puhovik_best_height = 0
	ice_rink_tricks_done = 0
	ice_rink_last_reward_day = -1
	gem_mosaic_name = ""
	gem_mosaic_gems.clear()
	altar_melody_sung = false
	books_read.clear()
	human_gift_day = -1
	human_gifts_claimed = 0
	vn_choices.clear()
	vn_flags.clear()
	vn_traits = {"care": 0, "mischief": 0, "wisdom": 0}
	vn_history.clear()
	vn_unlocked_endings.clear()
	vn_active_ending = ""
	council_decrees.clear()
	active_world_decrees.clear()
	school_stamps.clear()
	human_edge_state = _default_human_edge_state()
	pea_chaos_completions = 0
	belyash_best_score = 0
	belyash_clean_deliveries = 0
	otsi_head_epilogue_done = false
	newspaper_issues.clear()
	newspaper_last_day = -1
	newspaper_unread = false
	daily_news_events.clear()
	orchestra_custom_anthem.clear()
	orchestra_performances = 0
	reset_day_stats()
	morning_fair_best_score = 0
	morning_fair_shifts_done = 0
	morning_fair_total_served = 0
	village_upgrades = {"bakery": 1, "pond": 1, "greenhouse": 1, "plaza": 1}
	museum_donated = {"terrarium": [], "aquarium": [], "relics": [], "trophies": []}
	world_adventure_stats = {"rings_done": 0, "stars_caught": 0, "peas_caught": 0, "treasures_dug": 0}
	companion_flock.clear()
	don_train_rides = 0
	don_music_boxes.clear()
	don_soap_trap_catches = 0
	don_watermill_flour = 0
	rose_kingdom_stage = 0
	has_ice_crown = false
	wigwam_tea_count = 0
	witch_potions_brewed.clear()
	spirit_blessing_id = ""
	spirit_blessing_day = -1
	bathhouse_buff_day = -1
	bathhouse_visits = 0
	mischief_rescues = {"jam_jar": 0, "coffee_chandelier": 0}
	lilac_dates_done.clear()
	mole_complaints_resolved = 0
	krasotun_makeovers = 0
	mnemopuh_memories.clear()
	dish_best_stars.clear()
	culinary_tastings.clear()
	culinary_total_cooked = 0
	culinary_orders_done = 0
	culinary_daily_order_idx = 0
	custom_cake_spec = {"sponge": "honey", "cream": "strawberry", "topping": "crown", "title": "Королевский ягодный торт"}
	nest_treat_table.clear()
	winter_pantry_stocks = {
		"jam_jars": 0,
		"dried_nuts": 0,
		"autumn_jelly": 0,
		"potato_shrooms": 0,
		"frost_berries": 0,
		"honey_herbs": 0,
	}
	winter_pantry_milestones_claimed.clear()
	winter_pantry_last_ration_day = -1
	winter_pantry_total_canned = 0
	discovered_zones = ["village"]
	discovered_map_spots = ["village:kindergarten"]
	met_villagers = ["player_baby", "gnezdyuh"]
	sandbox_all_unlocked = false
	festivals_organized = false
	seen_why_tips.clear()
	_active_dialogue_id = ""
	_sandbox_buff_broadcast_accum = 0.0
	ensure_active_orders()
	_was_trepuh = false
	_rested_broadcast_accum = 0.0
	_needs_broadcast_accum = 0.0
	_fluff_drift_accum = 0.0
	_nap_fluff_accum = 0.0
	_tarnish_accum = 0.0
	_collapse_accum = 0.0
	_care_crown_accum = 0.0
	_groom_cooldown = 0.0
	_warn_hunger_cd = 0.0
	_warn_groom_cd = 0.0
	_warn_clean_cd = 0.0
	_warn_energy_cd = 0.0
	TimeSystem.manual_night_override = false
	TimeSystem.hour_48 = 9.0
	TimeSystem.reset_calendar()
	TimeSystem._emit_update()
	sync_calendar_today(false)
	ensure_today_newspaper()
	_broadcast()
	EventBus.flight_mode_changed.emit(false)
	EventBus.onboarding_progression_changed.emit()


func _broadcast() -> void:
	EventBus.fluffiness_changed.emit(fluffiness, is_trepuh_state())
	EventBus.crown_changed.emit(crown_progress, is_gold_crown())
	EventBus.coronation_state_changed.emit(is_coronated())
	EventBus.well_rested_changed.emit(is_well_rested(), well_rested_timer)
	EventBus.story_stage_changed.emit(story_stage, story_berries_gathered)
	EventBus.story_arc_changed.emit(story_arc, 0)
	EventBus.side_quest_changed.emit("poetry", poetry_quest_stage)
	EventBus.side_quest_changed.emit("snowflake", snowflake_quest_stage)
	EventBus.side_quest_changed.emit("fire_spring", fire_spring_quest_stage)
	EventBus.side_quest_changed.emit("pie_festival", pie_festival_quest_stage)
	EventBus.side_quest_changed.emit("school_book", school_book_quest_stage)
	EventBus.wardrobe_changed.emit()
	EventBus.festival_changed.emit(is_any_festival_active())
	EventBus.calendar_event_changed.emit(active_calendar_festival_id)
	EventBus.companion_changed.emit(active_companion_id)
	EventBus.yard_decor_changed.emit()
	EventBus.nest_furniture_changed.emit()
	EventBus.nest_theme_changed.emit(nest_theme)
	EventBus.garden_changed.emit()
	EventBus.sandbox_buff_changed.emit(sandbox_buff_id, sandbox_buff_timer)
	EventBus.dungeon_progress_changed.emit()
	EventBus.rainbow_buttons_changed.emit(rainbow_buttons)
	EventBus.daily_orders_changed.emit()
	EventBus.baby_nursery_changed.emit()
	EventBus.deep_burrow_progress_changed.emit(deep_burrow_max_depth)
	EventBus.lore_progress_changed.emit()
	EventBus.letters_updated.emit()
	EventBus.human_edge_changed.emit()
	EventBus.museum_updated.emit()
	EventBus.companion_flock_changed.emit(companion_flock.duplicate())
	EventBus.culinary_updated.emit()
	EventBus.winter_pantry_updated.emit()
	EventBus.nest_treat_table_changed.emit()
	_emit_biology_status_changed()
	_emit_needs()


func export_state() -> Dictionary:
	return {
		"fluffiness": fluffiness,
		"fruit_streak": fruit_streak,
		"bellyache_timer": bellyache_timer,
		"fluff_stress_timer": fluff_stress_timer,
		"crown_progress": crown_progress,
		"crown_xp": crown_xp,
		"hunger": hunger,
		"groom": groom,
		"cleanliness": cleanliness,
		"energy": energy,
		"inventory": inventory.duplicate(),
		"washed_npcs": washed_npcs.duplicate(),
		"awarded_crown_milestones": awarded_crown_milestones.duplicate(),
		"well_rested_timer": well_rested_timer,
		"flight_unlocked": flight_unlocked,
		"intro_seen": intro_seen,
		"story_stage": story_stage,
		"story_arc": story_arc,
		"completed_arcs": completed_arcs.duplicate(),
		"arc_flags": arc_flags.duplicate(),
		"seen_cutscenes": seen_cutscenes.duplicate(),
		"poetry_quest_stage": poetry_quest_stage,
		"poetry_clues": poetry_clues.duplicate(),
		"healer_washed": healer_washed,
		"snowflake_quest_stage": snowflake_quest_stage,
		"story_berries_gathered": story_berries_gathered,
		"trepuh_leading_to_bath": trepuh_leading_to_bath,
		"crafted_recipes": crafted_recipes.duplicate(),
		"hotbar_pinned": hotbar_pinned.duplicate(),
		"total_foraged": total_foraged,
		"villager_hearts": villager_hearts.duplicate(),
		"discovered_favorites": discovered_favorites.duplicate(true),
		"active_order_ids": active_order_ids.duplicate(),
		"completed_orders_count": completed_orders_count,
		"order_cursor": order_cursor,
		"groomed_wild_popushki": groomed_wild_popushki.duplicate(),
		"unlocked_nest_decor": unlocked_nest_decor.duplicate(),
		"placed_nest_decor": placed_nest_decor.duplicate(),
		"equipped_wardrobe": equipped_wardrobe.duplicate(),
		"unlocked_wardrobe": unlocked_wardrobe.duplicate(),
		"minigame_best_scores": minigame_best_scores.duplicate(),
		"caught_moths": caught_moths.duplicate(),
		"caught_water_treasures": caught_water_treasures.duplicate(),
		"festival_active": festival_active,
		"festival_celebrated": festival_celebrated,
		"garden_plots": garden_plots.duplicate(true),
		"read_letter_ids": read_letter_ids.duplicate(),
		"claimed_letter_ids": claimed_letter_ids.duplicate(),
		"active_companion_id": active_companion_id,
		"fire_spring_quest_stage": fire_spring_quest_stage,
		"pie_festival_quest_stage": pie_festival_quest_stage,
		"school_book_quest_stage": school_book_quest_stage,
		"discovered_items": discovered_items.duplicate(),
		"unlocked_achievements": unlocked_achievements.duplicate(),
		"photo_album": photo_album.duplicate(true),
		"photo_count_total": photo_count_total,
		"swamp_council_moles_done": swamp_council_moles_done,
		"swamp_council_coffee_done": swamp_council_coffee_done,
		"swamp_blessing_done": swamp_blessing_done,
		"swamp_lore_unlocked": swamp_lore_unlocked.duplicate(),
		"swamp_pea_wins": swamp_pea_wins,
		"swamp_comb_gifted": swamp_comb_gifted,
		"castle_braid_rides": castle_braid_rides,
		"castle_coffee_race_wins": castle_coffee_race_wins,
		"castle_coffee_race_best": castle_coffee_race_best,
		"castle_stories_read": castle_stories_read.duplicate(),
		"castle_trepuhokos_stage": castle_trepuhokos_stage,
		"castle_mirror_called": castle_mirror_called,
		"castle_pie_trial_done": castle_pie_trial_done,
		"castle_play_watched": castle_play_watched,
		"castle_frost_recharged": castle_frost_recharged,
		"nest_decor_custom_pos": nest_decor_custom_pos.duplicate(true),
		"nest_furniture_placements": nest_furniture_placements.duplicate(true),
		"nest_theme": nest_theme,
		"unlocked_yard_decor": unlocked_yard_decor.duplicate(),
		"yard_decor_placements": yard_decor_placements.duplicate(true),
		"discovered_cauldron_combos": discovered_cauldron_combos.duplicate(),
		"sandbox_buff_id": sandbox_buff_id,
		"sandbox_buff_timer": sandbox_buff_timer,
		"trader_trades_done": trader_trades_done,
		"flute_melodies_played": flute_melodies_played.duplicate(),
		"picnics_hosted": picnics_hosted,
		"active_calendar_festival_id": active_calendar_festival_id,
		"celebrated_festivals": celebrated_festivals.duplicate(),
		"festival_activity_done_keys": festival_activity_done_keys.duplicate(),
		"birthday_gifted_years": birthday_gifted_years.duplicate(),
		"player_birthday_claimed_years": player_birthday_claimed_years.duplicate(),
		"wrapped_gifts": wrapped_gifts.duplicate(true),
		"gifts_wrapped_total": gifts_wrapped_total,
		"wrap_uid_seq": _wrap_uid_seq,
		"dungeon_visited": dungeon_visited,
		"dungeon_stones_lit": dungeon_stones_lit.duplicate(),
		"dungeon_tablets_read": dungeon_tablets_read.duplicate(),
		"dungeon_gems_found": dungeon_gems_found.duplicate(),
		"dungeon_shrine_awakened": dungeon_shrine_awakened,
		"dungeon_trepuh_rescued": dungeon_trepuh_rescued,
		"dungeon_mole_gifted": dungeon_mole_gifted,
		"dungeon_gribunchik_quiz_done": dungeon_gribunchik_quiz_done,
		"dungeon_pea_stash_day": dungeon_pea_stash_day,
		"rainbow_buttons": rainbow_buttons,
		"crown_prestige_level": crown_prestige_level,
		"daily_orders": daily_orders.duplicate(true),
		"daily_order_day": daily_order_day,
		"daily_order_streak": daily_order_streak,
		"daily_orders_total_done": daily_orders_total_done,
		"daily_order_last_done_day": daily_order_last_done_day,
		"daily_event_id": daily_event_id,
		"gazette_seen_day": gazette_seen_day,
		"active_baby": active_baby.duplicate(true),
		"graduated_babies": graduated_babies.duplicate(true),
		"item_best_stars": item_best_stars.duplicate(),
		"star_three_count": star_three_count,
		"deep_burrow_max_depth": deep_burrow_max_depth,
		"deep_burrow_total_floors": deep_burrow_total_floors,
		"deep_burrow_trepuhs_calmed": deep_burrow_trepuhs_calmed,
		"deep_relics_found": deep_relics_found.duplicate(),
		"nest_guest_day": nest_guest_day,
		"nest_guest_species": nest_guest_species,
		"nest_guest_served_day": nest_guest_served_day,
		"nest_guests_hosted": nest_guests_hosted,
		"yearly_chronicles": yearly_chronicles.duplicate(true),
		"year_stats": year_stats.duplicate(),
		"puhpix_clues_found": puhpix_clues_found.duplicate(),
		"puhpix_cases_solved": puhpix_cases_solved,
		"theater_plays_staged": theater_plays_staged.duplicate(),
		"theater_posters_collected": theater_posters_collected.duplicate(),
		"sea_grotto_visited": sea_grotto_visited,
		"sea_shells_collected": sea_shells_collected,
		"sea_popushki_befriended": sea_popushki_befriended,
		"fashion_theme_day": fashion_theme_day,
		"fashion_theme_id": fashion_theme_id,
		"fashion_submitted_day": fashion_submitted_day,
		"fashion_covers_won": fashion_covers_won,
		"school_courses_passed": school_courses_passed.duplicate(),
		"puhtestat_grade": puhtestat_grade,
		"puhtestat_earned": puhtestat_earned,
		"puhovik_best_height": puhovik_best_height,
		"ice_rink_tricks_done": ice_rink_tricks_done,
		"ice_rink_last_reward_day": ice_rink_last_reward_day,
		"gem_mosaic_name": gem_mosaic_name,
		"gem_mosaic_gems": gem_mosaic_gems.duplicate(),
		"altar_melody_sung": altar_melody_sung,
		"books_read": books_read.duplicate(),
		"human_gift_day": human_gift_day,
		"human_gifts_claimed": human_gifts_claimed,
		"vn_choices": vn_choices.duplicate(),
		"vn_flags": vn_flags.duplicate(),
		"vn_traits": vn_traits.duplicate(),
		"vn_history": vn_history.duplicate(true),
		"vn_unlocked_endings": vn_unlocked_endings.duplicate(),
		"vn_active_ending": vn_active_ending,
		"council_decrees": council_decrees.duplicate(),
		"active_world_decrees": active_world_decrees.duplicate(),
		"school_stamps": school_stamps.duplicate(),
		"human_edge_state": human_edge_state.duplicate(true),
		"pea_chaos_completions": pea_chaos_completions,
		"belyash_best_score": belyash_best_score,
		"belyash_clean_deliveries": belyash_clean_deliveries,
		"otsi_head_epilogue_done": otsi_head_epilogue_done,
		"newspaper_issues": newspaper_issues.duplicate(true),
		"newspaper_last_day": newspaper_last_day,
		"newspaper_unread": newspaper_unread,
		"daily_news_events": daily_news_events.duplicate(),
		"orchestra_custom_anthem": orchestra_custom_anthem.duplicate(true),
		"orchestra_performances": orchestra_performances,
		"wall_photo_entry": wall_photo_entry.duplicate(true),
		"personal_story_arcs": personal_story_arcs.duplicate(true),
		"day_stats": day_stats.duplicate(true),
		"morning_fair_best_score": morning_fair_best_score,
		"morning_fair_shifts_done": morning_fair_shifts_done,
		"morning_fair_total_served": morning_fair_total_served,
		"village_upgrades": village_upgrades.duplicate(true),
		"museum_donated": museum_donated.duplicate(true),
		"world_adventure_stats": world_adventure_stats.duplicate(true),
		"companion_flock": companion_flock.duplicate(),
		"don_train_rides": don_train_rides,
		"don_music_boxes": don_music_boxes.duplicate(true),
		"don_soap_trap_catches": don_soap_trap_catches,
		"don_watermill_flour": don_watermill_flour,
		"rose_kingdom_stage": rose_kingdom_stage,
		"has_ice_crown": has_ice_crown,
		"wigwam_tea_count": wigwam_tea_count,
		"witch_potions_brewed": witch_potions_brewed.duplicate(),
		"spirit_blessing_id": spirit_blessing_id,
		"spirit_blessing_day": spirit_blessing_day,
		"bathhouse_buff_day": bathhouse_buff_day,
		"bathhouse_visits": bathhouse_visits,
		"mischief_rescues": mischief_rescues.duplicate(true),
		"lilac_dates_done": lilac_dates_done.duplicate(),
		"mole_complaints_resolved": mole_complaints_resolved,
		"krasotun_makeovers": krasotun_makeovers,
		"mnemopuh_memories": mnemopuh_memories.duplicate(),
		"dish_best_stars": dish_best_stars.duplicate(),
		"culinary_tastings": culinary_tastings.duplicate(true),
		"culinary_total_cooked": culinary_total_cooked,
		"culinary_orders_done": culinary_orders_done,
		"culinary_daily_order_idx": culinary_daily_order_idx,
		"custom_cake_spec": custom_cake_spec.duplicate(true),
		"nest_treat_table": nest_treat_table.duplicate(true),
		"winter_pantry_stocks": winter_pantry_stocks.duplicate(),
		"winter_pantry_milestones_claimed": winter_pantry_milestones_claimed.duplicate(),
		"winter_pantry_last_ration_day": winter_pantry_last_ration_day,
		"winter_pantry_total_canned": winter_pantry_total_canned,
		"discovered_zones": discovered_zones.duplicate(),
		"discovered_map_spots": discovered_map_spots.duplicate(),
		"met_villagers": met_villagers.duplicate(),
		"sandbox_all_unlocked": sandbox_all_unlocked,
		"festivals_organized": festivals_organized,
		"seen_why_tips": seen_why_tips.duplicate(),
	}


func import_state(data: Dictionary) -> void:
	_suppress_ach_check = true
	fluffiness = int(data.get("fluffiness", 85))
	fruit_streak = int(data.get("fruit_streak", 0))
	bellyache_timer = clampf(float(data.get("bellyache_timer", 0.0)), 0.0, BELLYACHE_MAX_SEC)
	fluff_stress_timer = clampf(float(data.get("fluff_stress_timer", 0.0)), 0.0, FLUFF_STRESS_MAX_SEC)
	_weather_paw_accum = 0.0
	_footwear_warmth_accum = 0.0
	crown_progress = clampi(int(data.get("crown_progress", 0)), 0, 100)
	if data.has("crown_xp"):
		crown_xp = maxf(0.0, float(data.get("crown_xp", 0.0)))
		crown_progress = clampi(int(floor(crown_xp * 100.0 / CROWN_XP_PER_RANK)), 0, 99)
	else:
		crown_xp = float(crown_progress) * (CROWN_XP_PER_RANK / 100.0)
	_crown_daily_xp_key = ""
	_crown_daily_xp_earned = 0.0
	hunger = clampf(float(data.get("hunger", 85.0)), 0.0, 100.0)
	groom = clampf(float(data.get("groom", 85.0)), 0.0, 100.0)
	cleanliness = clampf(float(data.get("cleanliness", 90.0)), 0.0, 100.0)
	energy = clampf(float(data.get("energy", 95.0)), 0.0, 100.0)
	inventory = data.get("inventory", {}).duplicate()
	washed_npcs.clear()
	for id_val in data.get("washed_npcs", []):
		washed_npcs.append(str(id_val))
	awarded_crown_milestones.clear()
	for m_val in data.get("awarded_crown_milestones", []):
		awarded_crown_milestones.append(str(m_val))
	well_rested_timer = maxf(0.0, float(data.get("well_rested_timer", 0.0)))
	flight_unlocked = bool(data.get("flight_unlocked", true))
	intro_seen = bool(data.get("intro_seen", true))
	story_stage = int(data.get("story_stage", 3 if washed_npcs.size() > 0 else 1))
	story_berries_gathered = int(data.get("story_berries_gathered", 0))
	completed_arcs.clear()
	for a_val in data.get("completed_arcs", []):
		completed_arcs.append(int(a_val))
	arc_flags = data.get("arc_flags", {}).duplicate()
	seen_cutscenes.clear()
	for c_val in data.get("seen_cutscenes", []):
		seen_cutscenes.append(str(c_val))
	poetry_quest_stage = int(data.get("poetry_quest_stage", 0))
	poetry_clues.clear()
	for p_val in data.get("poetry_clues", []):
		poetry_clues.append(str(p_val))
	healer_washed = bool(data.get("healer_washed", false))
	snowflake_quest_stage = int(data.get("snowflake_quest_stage", 0))
	crafted_recipes.clear()
	for cr_val in data.get("crafted_recipes", []):
		crafted_recipes.append(str(cr_val))
	hotbar_pinned = ["", "", "", "", "", ""]
	var saved_pins: Variant = data.get("hotbar_pinned", [])
	if typeof(saved_pins) == TYPE_ARRAY:
		for i in range(mini(6, (saved_pins as Array).size())):
			hotbar_pinned[i] = str((saved_pins as Array)[i])
	total_foraged = int(data.get("total_foraged", 0))
	villager_hearts = data.get("villager_hearts", {}).duplicate()
	discovered_favorites = data.get("discovered_favorites", {}).duplicate(true)
	active_order_ids.clear()
	for ao_val in data.get("active_order_ids", []):
		var oid := str(ao_val)
		if not DataRegistry.get_order(oid).is_empty():
			active_order_ids.append(oid)
	completed_orders_count = int(data.get("completed_orders_count", 0))
	order_cursor = int(data.get("order_cursor", 0))
	groomed_wild_popushki.clear()
	for gw_val in data.get("groomed_wild_popushki", []):
		var gw := str(gw_val)
		if is_wild_trepuh_species(gw) and not groomed_wild_popushki.has(gw):
			groomed_wild_popushki.append(gw)
	unlocked_nest_decor.clear()
	for ud_val in data.get("unlocked_nest_decor", []):
		var ud := str(ud_val)
		if not DataRegistry.get_nest_decor(ud).is_empty() and not unlocked_nest_decor.has(ud):
			unlocked_nest_decor.append(ud)
	placed_nest_decor.clear()
	for pd_val in data.get("placed_nest_decor", []):
		var pd := str(pd_val)
		if not DataRegistry.get_nest_decor(pd).is_empty() and not placed_nest_decor.has(pd):
			if not unlocked_nest_decor.has(pd):
				unlocked_nest_decor.append(pd)
			placed_nest_decor.append(pd)
	equipped_wardrobe = {"head": "", "neck": "", "face": "", "paws": "", "aura": ""}
	var saved_eq: Variant = data.get("equipped_wardrobe", {})
	if typeof(saved_eq) == TYPE_DICTIONARY:
		for slot_key in ["head", "neck", "face", "paws", "aura"]:
			var eq_id := str((saved_eq as Dictionary).get(slot_key, ""))
			if eq_id.is_empty():
				equipped_wardrobe[slot_key] = ""
			else:
				var wd := DataRegistry.get_wardrobe_item(eq_id)
				if not wd.is_empty() and str(wd.get("slot", "")) == slot_key:
					equipped_wardrobe[slot_key] = eq_id
	unlocked_wardrobe.clear()
	for uw_val in data.get("unlocked_wardrobe", []):
		var uw := str(uw_val)
		if not DataRegistry.get_wardrobe_item(uw).is_empty() and not unlocked_wardrobe.has(uw):
			unlocked_wardrobe.append(uw)
	minigame_best_scores = data.get("minigame_best_scores", {}).duplicate()
	caught_moths.clear()
	for cm_val in data.get("caught_moths", []):
		var cm := str(cm_val)
		if not cm.is_empty() and not caught_moths.has(cm):
			caught_moths.append(cm)
	caught_water_treasures.clear()
	for wt_val in data.get("caught_water_treasures", []):
		var wt := str(wt_val)
		if not get_water_treasure_def(wt).is_empty() and not caught_water_treasures.has(wt):
			caught_water_treasures.append(wt)
	festival_active = bool(data.get("festival_active", false))
	festival_celebrated = bool(data.get("festival_celebrated", festival_active))
	garden_plots = _default_garden_plots()
	var saved_plots: Variant = data.get("garden_plots", [])
	if typeof(saved_plots) == TYPE_ARRAY:
		for i in range(mini(4, (saved_plots as Array).size())):
			var sp: Variant = (saved_plots as Array)[i]
			if typeof(sp) == TYPE_DICTIONARY:
				var spd := sp as Dictionary
				garden_plots[i] = {
					"crop": str(spd.get("crop", "")),
					"stage": int(spd.get("stage", 0)),
					"watered": bool(spd.get("watered", false)),
					"progress": float(spd.get("progress", 0.0)),
					"hybrid_id": str(spd.get("hybrid_id", "")),
					"is_giant": bool(spd.get("is_giant", false)),
					"fertilized": bool(spd.get("fertilized", false)),
					"mut_checked": bool(spd.get("mut_checked", int(spd.get("stage", 0)) >= 3)),
				}
	read_letter_ids.clear()
	for rl_val in data.get("read_letter_ids", []):
		var rl := str(rl_val)
		if not rl.is_empty() and not read_letter_ids.has(rl):
			read_letter_ids.append(rl)
	claimed_letter_ids.clear()
	for cl_val in data.get("claimed_letter_ids", []):
		var cl := str(cl_val)
		if not cl.is_empty() and not claimed_letter_ids.has(cl):
			claimed_letter_ids.append(cl)
	var saved_comp := str(data.get("active_companion_id", ""))
	active_companion_id = saved_comp if can_invite_companion(saved_comp) else ""
	fire_spring_quest_stage = int(data.get("fire_spring_quest_stage", 0))
	pie_festival_quest_stage = int(data.get("pie_festival_quest_stage", 0))
	school_book_quest_stage = int(data.get("school_book_quest_stage", 0))
	discovered_items.clear()
	for di_val in data.get("discovered_items", []):
		var di := str(di_val)
		if not di.is_empty() and not discovered_items.has(di):
			discovered_items.append(di)
	for ik in inventory.keys():
		var iks := str(ik)
		if int(inventory.get(ik, 0)) > 0 and not discovered_items.has(iks):
			discovered_items.append(iks)
	unlocked_achievements.clear()
	for ua_val in data.get("unlocked_achievements", []):
		var ua := str(ua_val)
		if not ua.is_empty() and not unlocked_achievements.has(ua):
			unlocked_achievements.append(ua)
	photo_album.clear()
	var saved_photos: Variant = data.get("photo_album", [])
	if typeof(saved_photos) == TYPE_ARRAY:
		for ph_val in (saved_photos as Array):
			if typeof(ph_val) == TYPE_DICTIONARY:
				photo_album.append((ph_val as Dictionary).duplicate())
	photo_count_total = int(data.get("photo_count_total", photo_album.size()))
	swamp_council_moles_done = bool(data.get("swamp_council_moles_done", false))
	swamp_council_coffee_done = bool(data.get("swamp_council_coffee_done", false))
	swamp_blessing_done = bool(data.get("swamp_blessing_done", false))
	swamp_lore_unlocked.clear()
	for sl_val in data.get("swamp_lore_unlocked", []):
		var sl := str(sl_val)
		if not sl.is_empty() and not swamp_lore_unlocked.has(sl):
			swamp_lore_unlocked.append(sl)
	swamp_pea_wins = int(data.get("swamp_pea_wins", 0))
	swamp_comb_gifted = bool(data.get("swamp_comb_gifted", false))
	castle_braid_rides = int(data.get("castle_braid_rides", 0))
	castle_coffee_race_wins = int(data.get("castle_coffee_race_wins", 0))
	castle_coffee_race_best = int(data.get("castle_coffee_race_best", 0))
	castle_stories_read.clear()
	for csr_val in data.get("castle_stories_read", []):
		var csr := str(csr_val)
		if not csr.is_empty() and not castle_stories_read.has(csr):
			castle_stories_read.append(csr)
	castle_trepuhokos_stage = int(data.get("castle_trepuhokos_stage", 0))
	castle_mirror_called = bool(data.get("castle_mirror_called", false))
	castle_pie_trial_done = bool(data.get("castle_pie_trial_done", false))
	castle_play_watched = bool(data.get("castle_play_watched", false))
	castle_frost_recharged = bool(data.get("castle_frost_recharged", false))
	nest_decor_custom_pos.clear()
	var saved_ndp: Variant = data.get("nest_decor_custom_pos", {})
	if typeof(saved_ndp) == TYPE_DICTIONARY:
		nest_decor_custom_pos = (saved_ndp as Dictionary).duplicate(true)
	nest_furniture_placements.clear()
	var saved_nfp: Variant = data.get("nest_furniture_placements", [])
	if typeof(saved_nfp) == TYPE_ARRAY:
		for nfp_val in (saved_nfp as Array):
			if typeof(nfp_val) == TYPE_DICTIONARY:
				var nf := nfp_val as Dictionary
				var nfid := str(nf.get("id", ""))
				if not get_nest_furniture_def(nfid).is_empty():
					nest_furniture_placements.append({
						"id": nfid,
						"floor": clampi(int(nf.get("floor", 1)), 0, 2),
						"x": float(nf.get("x", 160.0)),
						"y": float(nf.get("y", 112.0)),
					})
	var saved_theme := str(data.get("nest_theme", "classic_oak"))
	nest_theme = saved_theme if not get_nest_theme_def(saved_theme).is_empty() else "classic_oak"
	unlocked_yard_decor = ["yard_bench", "yard_lantern", "yard_flowerbed", "yard_mushroom_bounce"]
	for uyd_val in data.get("unlocked_yard_decor", []):
		var uyd := str(uyd_val)
		if not get_yard_decor_def(uyd).is_empty() and not unlocked_yard_decor.has(uyd):
			unlocked_yard_decor.append(uyd)
	yard_decor_placements.clear()
	var saved_ydp: Variant = data.get("yard_decor_placements", [])
	if typeof(saved_ydp) == TYPE_ARRAY:
		for ydp_val in (saved_ydp as Array):
			if typeof(ydp_val) == TYPE_DICTIONARY:
				var yd := ydp_val as Dictionary
				var yid := str(yd.get("id", ""))
				if not get_yard_decor_def(yid).is_empty():
					yard_decor_placements.append({
						"id": yid,
						"x": float(yd.get("x", 760.0)),
						"y": float(yd.get("y", 540.0)),
					})
	discovered_cauldron_combos.clear()
	for dcc_val in data.get("discovered_cauldron_combos", []):
		var dcc := str(dcc_val)
		if not dcc.is_empty() and not discovered_cauldron_combos.has(dcc):
			discovered_cauldron_combos.append(dcc)
	sandbox_buff_id = str(data.get("sandbox_buff_id", ""))
	sandbox_buff_timer = maxf(0.0, float(data.get("sandbox_buff_timer", 0.0)))
	if sandbox_buff_timer <= 0.0:
		sandbox_buff_id = ""
	trader_trades_done = int(data.get("trader_trades_done", 0))
	flute_melodies_played.clear()
	for fmp_val in data.get("flute_melodies_played", []):
		var fmp := str(fmp_val)
		if not fmp.is_empty() and not flute_melodies_played.has(fmp):
			flute_melodies_played.append(fmp)
	picnics_hosted = int(data.get("picnics_hosted", 0))
	active_calendar_festival_id = str(data.get("active_calendar_festival_id", ""))
	celebrated_festivals.clear()
	for cf_val in data.get("celebrated_festivals", []):
		var cf := str(cf_val)
		if not cf.is_empty() and not celebrated_festivals.has(cf):
			celebrated_festivals.append(cf)
	var saved_fadk: Variant = data.get("festival_activity_done_keys", {})
	festival_activity_done_keys = (saved_fadk as Dictionary).duplicate() if typeof(saved_fadk) == TYPE_DICTIONARY else {}
	var saved_bgy: Variant = data.get("birthday_gifted_years", {})
	birthday_gifted_years = (saved_bgy as Dictionary).duplicate() if typeof(saved_bgy) == TYPE_DICTIONARY else {}
	player_birthday_claimed_years.clear()
	for pby_val in data.get("player_birthday_claimed_years", []):
		var yv := int(pby_val)
		if yv > 0 and not player_birthday_claimed_years.has(yv):
			player_birthday_claimed_years.append(yv)
	wrapped_gifts.clear()
	var saved_wg: Variant = data.get("wrapped_gifts", [])
	if typeof(saved_wg) == TYPE_ARRAY:
		for wg_val in (saved_wg as Array):
			if typeof(wg_val) == TYPE_DICTIONARY:
				var wgd := wg_val as Dictionary
				var iid := str(wgd.get("item_id", ""))
				if not iid.is_empty():
					wrapped_gifts.append({
						"uid": str(wgd.get("uid", "wg_%d" % _wrap_uid_seq)),
						"item_id": iid,
						"wrap_style": str(wgd.get("wrap_style", "wrap_berry_bow")),
					})
					_wrap_uid_seq += 1
	gifts_wrapped_total = int(data.get("gifts_wrapped_total", 0))
	_wrap_uid_seq = maxi(_wrap_uid_seq, int(data.get("wrap_uid_seq", 1)))
	dungeon_visited = bool(data.get("dungeon_visited", false))
	dungeon_stones_lit.clear()
	var saved_ds: Variant = data.get("dungeon_stones_lit", [])
	if typeof(saved_ds) == TYPE_ARRAY:
		for ds_val in (saved_ds as Array):
			var ds := str(ds_val)
			if not ds.is_empty() and not dungeon_stones_lit.has(ds):
				dungeon_stones_lit.append(ds)
	dungeon_tablets_read.clear()
	var saved_dt: Variant = data.get("dungeon_tablets_read", [])
	if typeof(saved_dt) == TYPE_ARRAY:
		for dt_val in (saved_dt as Array):
			var dt := str(dt_val)
			if not dt.is_empty() and not dungeon_tablets_read.has(dt):
				dungeon_tablets_read.append(dt)
	dungeon_gems_found.clear()
	var saved_dg: Variant = data.get("dungeon_gems_found", [])
	if typeof(saved_dg) == TYPE_ARRAY:
		for dg_val in (saved_dg as Array):
			var dg := str(dg_val)
			if not dg.is_empty() and not dungeon_gems_found.has(dg):
				dungeon_gems_found.append(dg)
	dungeon_shrine_awakened = bool(data.get("dungeon_shrine_awakened", false))
	dungeon_trepuh_rescued = bool(data.get("dungeon_trepuh_rescued", false))
	dungeon_mole_gifted = bool(data.get("dungeon_mole_gifted", false))
	dungeon_gribunchik_quiz_done = bool(data.get("dungeon_gribunchik_quiz_done", false))
	dungeon_pea_stash_day = int(data.get("dungeon_pea_stash_day", -1))
	rainbow_buttons = maxi(0, int(data.get("rainbow_buttons", 3)))
	crown_prestige_level = maxi(0, int(data.get("crown_prestige_level", 0)))
	daily_orders.clear()
	var saved_do: Variant = data.get("daily_orders", [])
	if typeof(saved_do) == TYPE_ARRAY:
		for do_val in (saved_do as Array):
			if typeof(do_val) == TYPE_DICTIONARY:
				daily_orders.append((do_val as Dictionary).duplicate(true))
	daily_order_day = int(data.get("daily_order_day", -1))
	daily_order_streak = maxi(0, int(data.get("daily_order_streak", 0)))
	daily_orders_total_done = maxi(0, int(data.get("daily_orders_total_done", 0)))
	daily_order_last_done_day = int(data.get("daily_order_last_done_day", -1))
	var saved_de: String = str(data.get("daily_event_id", "berry_boom"))
	daily_event_id = saved_de if DAILY_EVENTS.has(saved_de) else "berry_boom"
	gazette_seen_day = int(data.get("gazette_seen_day", -1))
	var saved_ab: Variant = data.get("active_baby", {})
	active_baby = (saved_ab as Dictionary).duplicate(true) if typeof(saved_ab) == TYPE_DICTIONARY else {}
	graduated_babies.clear()
	var saved_gb: Variant = data.get("graduated_babies", [])
	if typeof(saved_gb) == TYPE_ARRAY:
		for gb_val in (saved_gb as Array):
			if typeof(gb_val) == TYPE_DICTIONARY:
				graduated_babies.append((gb_val as Dictionary).duplicate(true))
	item_best_stars.clear()
	var saved_ibs: Variant = data.get("item_best_stars", {})
	if typeof(saved_ibs) == TYPE_DICTIONARY:
		for ibs_k in (saved_ibs as Dictionary).keys():
			var sv: int = clampi(int((saved_ibs as Dictionary)[ibs_k]), 1, 3)
			item_best_stars[str(ibs_k)] = sv
	star_three_count = maxi(0, int(data.get("star_three_count", 0)))
	deep_burrow_max_depth = maxi(0, int(data.get("deep_burrow_max_depth", 0)))
	deep_burrow_total_floors = maxi(0, int(data.get("deep_burrow_total_floors", 0)))
	deep_burrow_trepuhs_calmed = maxi(0, int(data.get("deep_burrow_trepuhs_calmed", 0)))
	deep_relics_found.clear()
	var saved_drf: Variant = data.get("deep_relics_found", [])
	if typeof(saved_drf) == TYPE_ARRAY:
		for dr_val in (saved_drf as Array):
			var drs: String = str(dr_val)
			if not drs.is_empty() and not deep_relics_found.has(drs):
				deep_relics_found.append(drs)
	nest_guest_day = int(data.get("nest_guest_day", -1))
	nest_guest_species = str(data.get("nest_guest_species", ""))
	nest_guest_served_day = int(data.get("nest_guest_served_day", -1))
	nest_guests_hosted = maxi(0, int(data.get("nest_guests_hosted", 0)))
	yearly_chronicles.clear()
	var saved_yc: Variant = data.get("yearly_chronicles", [])
	if typeof(saved_yc) == TYPE_ARRAY:
		for yc_val in (saved_yc as Array):
			if typeof(yc_val) == TYPE_DICTIONARY:
				yearly_chronicles.append((yc_val as Dictionary).duplicate(true))
	year_stats = _default_year_stats()
	var saved_ys: Variant = data.get("year_stats", {})
	if typeof(saved_ys) == TYPE_DICTIONARY:
		for ys_k in year_stats.keys():
			year_stats[ys_k] = int((saved_ys as Dictionary).get(ys_k, 0))
	puhpix_clues_found.clear()
	var saved_pc: Variant = data.get("puhpix_clues_found", [])
	if typeof(saved_pc) == TYPE_ARRAY:
		for pc_val in (saved_pc as Array):
			var pcs: String = str(pc_val)
			if not pcs.is_empty() and not puhpix_clues_found.has(pcs):
				puhpix_clues_found.append(pcs)
	puhpix_cases_solved = maxi(0, int(data.get("puhpix_cases_solved", 0)))
	theater_plays_staged.clear()
	var saved_tps: Variant = data.get("theater_plays_staged", [])
	if typeof(saved_tps) == TYPE_ARRAY:
		for tps_val in (saved_tps as Array):
			var tpss: String = str(tps_val)
			if not tpss.is_empty() and not theater_plays_staged.has(tpss):
				theater_plays_staged.append(tpss)
	theater_posters_collected.clear()
	var saved_tpc: Variant = data.get("theater_posters_collected", [])
	if typeof(saved_tpc) == TYPE_ARRAY:
		for tpc_val in (saved_tpc as Array):
			var tpcs: String = str(tpc_val)
			if not tpcs.is_empty() and not theater_posters_collected.has(tpcs):
				theater_posters_collected.append(tpcs)
	sea_grotto_visited = bool(data.get("sea_grotto_visited", false))
	sea_shells_collected = maxi(0, int(data.get("sea_shells_collected", 0)))
	sea_popushki_befriended = bool(data.get("sea_popushki_befriended", false))
	fashion_theme_day = int(data.get("fashion_theme_day", -1))
	var saved_ftid: String = str(data.get("fashion_theme_id", "berry_glamuh"))
	fashion_theme_id = saved_ftid if not saved_ftid.is_empty() else "berry_glamuh"
	fashion_submitted_day = int(data.get("fashion_submitted_day", -1))
	fashion_covers_won = maxi(0, int(data.get("fashion_covers_won", 0)))
	school_courses_passed.clear()
	var saved_scp: Variant = data.get("school_courses_passed", [])
	if typeof(saved_scp) == TYPE_ARRAY:
		for scp_val in (saved_scp as Array):
			var scps: String = str(scp_val)
			if not scps.is_empty() and not school_courses_passed.has(scps):
				school_courses_passed.append(scps)
	puhtestat_grade = str(data.get("puhtestat_grade", ""))
	puhtestat_earned = bool(data.get("puhtestat_earned", false))
	puhovik_best_height = maxi(0, int(data.get("puhovik_best_height", 0)))
	ice_rink_tricks_done = maxi(0, int(data.get("ice_rink_tricks_done", 0)))
	ice_rink_last_reward_day = int(data.get("ice_rink_last_reward_day", -1))
	gem_mosaic_name = str(data.get("gem_mosaic_name", "")).strip_edges().substr(0, 16)
	gem_mosaic_gems.clear()
	var saved_gmg: Variant = data.get("gem_mosaic_gems", [])
	if typeof(saved_gmg) == TYPE_ARRAY:
		for gmg_val in (saved_gmg as Array):
			var gmgs: String = str(gmg_val).strip_edges()
			if not gmgs.is_empty():
				gem_mosaic_gems.append(gmgs)
	altar_melody_sung = bool(data.get("altar_melody_sung", false))
	books_read.clear()
	var saved_br: Variant = data.get("books_read", [])
	if typeof(saved_br) == TYPE_ARRAY:
		for br_val in (saved_br as Array):
			var brs: String = str(br_val)
			if not brs.is_empty() and not books_read.has(brs):
				books_read.append(brs)
	human_gift_day = int(data.get("human_gift_day", -1))
	human_gifts_claimed = maxi(0, int(data.get("human_gifts_claimed", 0)))
	vn_choices.clear()
	var saved_vnc: Variant = data.get("vn_choices", {})
	if typeof(saved_vnc) == TYPE_DICTIONARY:
		for vnc_k in (saved_vnc as Dictionary).keys():
			var ek: String = str(vnc_k)
			var cv: String = str((saved_vnc as Dictionary)[vnc_k])
			if not ek.is_empty() and not cv.is_empty():
				vn_choices[ek] = cv
	vn_flags.clear()
	var saved_vnf: Variant = data.get("vn_flags", {})
	if typeof(saved_vnf) == TYPE_DICTIONARY:
		for vnf_k in (saved_vnf as Dictionary).keys():
			if bool((saved_vnf as Dictionary)[vnf_k]):
				vn_flags[str(vnf_k)] = true
	vn_traits = {"care": 0, "mischief": 0, "wisdom": 0}
	var saved_vnt: Variant = data.get("vn_traits", {})
	if typeof(saved_vnt) == TYPE_DICTIONARY:
		for tid_k: String in ["care", "mischief", "wisdom"]:
			vn_traits[tid_k] = maxi(0, int((saved_vnt as Dictionary).get(tid_k, 0)))
	vn_history.clear()
	var saved_vnh: Variant = data.get("vn_history", [])
	if typeof(saved_vnh) == TYPE_ARRAY:
		for vnh_v in (saved_vnh as Array):
			if typeof(vnh_v) == TYPE_DICTIONARY:
				vn_history.append((vnh_v as Dictionary).duplicate(true))
	vn_unlocked_endings.clear()
	var saved_vne: Variant = data.get("vn_unlocked_endings", [])
	if typeof(saved_vne) == TYPE_ARRAY:
		for vne_v in (saved_vne as Array):
			var es: String = str(vne_v)
			if not es.is_empty() and not vn_unlocked_endings.has(es):
				vn_unlocked_endings.append(es)
	vn_active_ending = str(data.get("vn_active_ending", ""))
	council_decrees.clear()
	var saved_cd: Variant = data.get("council_decrees", {})
	if typeof(saved_cd) == TYPE_DICTIONARY:
		for cd_k in (saved_cd as Dictionary).keys():
			var ck_s: String = str(cd_k)
			var cv_s: String = str((saved_cd as Dictionary)[cd_k])
			if not ck_s.is_empty() and not cv_s.is_empty():
				council_decrees[ck_s] = cv_s
	active_world_decrees.clear()
	var saved_awd: Variant = data.get("active_world_decrees", [])
	if typeof(saved_awd) == TYPE_ARRAY:
		for awd_v in (saved_awd as Array):
			var eff_s: String = str(awd_v)
			if not eff_s.is_empty() and not active_world_decrees.has(eff_s):
				active_world_decrees.append(eff_s)
	school_stamps.clear()
	var saved_ss: Variant = data.get("school_stamps", {})
	if typeof(saved_ss) == TYPE_DICTIONARY:
		for ss_k in (saved_ss as Dictionary).keys():
			if bool((saved_ss as Dictionary)[ss_k]):
				school_stamps[str(ss_k)] = true
	human_edge_state = _default_human_edge_state()
	var saved_hes: Variant = data.get("human_edge_state", {})
	if typeof(saved_hes) == TYPE_DICTIONARY:
		var he_d: Dictionary = saved_hes as Dictionary
		human_edge_state["trap_disarmed"] = bool(he_d.get("trap_disarmed", false))
		human_edge_state["puhpuh_sneaks"] = maxi(0, int(he_d.get("puhpuh_sneaks", 0)))
		human_edge_state["puhpuh_hissed"] = bool(he_d.get("puhpuh_hissed", false))
		human_edge_state["fence_gifts"] = maxi(0, int(he_d.get("fence_gifts", 0)))
		var mt_list: Array = []
		var saved_mt: Variant = he_d.get("magpie_trades_done", [])
		if typeof(saved_mt) == TYPE_ARRAY:
			for mt_v in (saved_mt as Array):
				var mts: String = str(mt_v)
				if not mts.is_empty() and not mt_list.has(mts):
					mt_list.append(mts)
		human_edge_state["magpie_trades_done"] = mt_list
	pea_chaos_completions = maxi(0, int(data.get("pea_chaos_completions", 0)))
	belyash_best_score = maxi(0, int(data.get("belyash_best_score", 0)))
	belyash_clean_deliveries = maxi(0, int(data.get("belyash_clean_deliveries", 0)))
	otsi_head_epilogue_done = bool(data.get("otsi_head_epilogue_done", false))
	newspaper_issues.clear()
	var saved_ni: Variant = data.get("newspaper_issues", [])
	if typeof(saved_ni) == TYPE_ARRAY:
		for ni_v in (saved_ni as Array):
			if typeof(ni_v) == TYPE_DICTIONARY:
				newspaper_issues.append((ni_v as Dictionary).duplicate(true))
	newspaper_last_day = int(data.get("newspaper_last_day", -1))
	newspaper_unread = bool(data.get("newspaper_unread", false))
	daily_news_events.clear()
	var saved_dne: Variant = data.get("daily_news_events", [])
	if typeof(saved_dne) == TYPE_ARRAY:
		for dne_v in (saved_dne as Array):
			var dnes: String = str(dne_v).strip_edges()
			if not dnes.is_empty():
				daily_news_events.append(dnes)
	while daily_news_events.size() > 12:
		daily_news_events.pop_front()
	orchestra_custom_anthem.clear()
	var saved_oca: Variant = data.get("orchestra_custom_anthem", [])
	if typeof(saved_oca) == TYPE_ARRAY:
		for oca_v in (saved_oca as Array):
			if typeof(oca_v) == TYPE_DICTIONARY:
				var nd: Dictionary = oca_v as Dictionary
				orchestra_custom_anthem.append({
					"note": clampi(int(nd.get("note", 0)), 0, 7),
					"voice": str(nd.get("voice", "flute")),
					"delay": maxf(0.0, float(nd.get("delay", 0.25))),
				})
	orchestra_performances = maxi(0, int(data.get("orchestra_performances", 0)))
	var saved_wp: Variant = data.get("wall_photo_entry", {})
	wall_photo_entry = (saved_wp as Dictionary).duplicate(true) if typeof(saved_wp) == TYPE_DICTIONARY else {}
	var saved_psa: Variant = data.get("personal_story_arcs", {})
	personal_story_arcs = (saved_psa as Dictionary).duplicate(true) if typeof(saved_psa) == TYPE_DICTIONARY else {}
	reset_day_stats()
	var saved_day_st: Variant = data.get("day_stats", {})
	if typeof(saved_day_st) == TYPE_DICTIONARY:
		for k in day_stats.keys():
			day_stats[k] = maxi(0, int((saved_day_st as Dictionary).get(k, day_stats[k])))
	morning_fair_best_score = maxi(0, int(data.get("morning_fair_best_score", 0)))
	morning_fair_shifts_done = maxi(0, int(data.get("morning_fair_shifts_done", 0)))
	morning_fair_total_served = maxi(0, int(data.get("morning_fair_total_served", 0)))
	village_upgrades = {"bakery": 1, "pond": 1, "greenhouse": 1, "plaza": 1}
	var saved_vu: Variant = data.get("village_upgrades", {})
	if typeof(saved_vu) == TYPE_DICTIONARY:
		for bk in village_upgrades.keys():
			village_upgrades[bk] = clampi(int((saved_vu as Dictionary).get(bk, 1)), 1, 3)
	museum_donated = {"terrarium": [], "aquarium": [], "relics": [], "trophies": []}
	var saved_md: Variant = data.get("museum_donated", {})
	if typeof(saved_md) == TYPE_DICTIONARY:
		for wk in museum_donated.keys():
			var arr: Array = []
			var raw_w: Variant = (saved_md as Dictionary).get(wk, [])
			if typeof(raw_w) == TYPE_ARRAY:
				for ev in (raw_w as Array):
					var es: String = str(ev)
					if not es.is_empty() and not arr.has(es):
						arr.append(es)
			museum_donated[wk] = arr
	world_adventure_stats = {"rings_done": 0, "stars_caught": 0, "peas_caught": 0, "treasures_dug": 0}
	var saved_was: Variant = data.get("world_adventure_stats", {})
	if typeof(saved_was) == TYPE_DICTIONARY:
		for ak in world_adventure_stats.keys():
			world_adventure_stats[ak] = maxi(0, int((saved_was as Dictionary).get(ak, 0)))
	companion_flock.clear()
	var saved_cf: Variant = data.get("companion_flock", [])
	if typeof(saved_cf) == TYPE_ARRAY:
		for cf_v in (saved_cf as Array):
			var cfs: String = str(cf_v)
			if not cfs.is_empty() and not companion_flock.has(cfs) and companion_flock.size() < 2:
				companion_flock.append(cfs)
	if companion_flock.is_empty() and not active_companion_id.is_empty():
		companion_flock.append(active_companion_id)
	don_train_rides = maxi(0, int(data.get("don_train_rides", 0)))
	don_music_boxes.clear()
	var saved_dmb: Variant = data.get("don_music_boxes", [])
	if typeof(saved_dmb) == TYPE_ARRAY:
		for box_v in (saved_dmb as Array):
			if typeof(box_v) == TYPE_DICTIONARY:
				don_music_boxes.append((box_v as Dictionary).duplicate(true))
	don_soap_trap_catches = maxi(0, int(data.get("don_soap_trap_catches", 0)))
	don_watermill_flour = maxi(0, int(data.get("don_watermill_flour", 0)))
	rose_kingdom_stage = clampi(int(data.get("rose_kingdom_stage", 0)), 0, 4)
	has_ice_crown = bool(data.get("has_ice_crown", false))
	wigwam_tea_count = maxi(0, int(data.get("wigwam_tea_count", 0)))
	witch_potions_brewed.clear()
	var saved_wpb: Variant = data.get("witch_potions_brewed", [])
	if typeof(saved_wpb) == TYPE_ARRAY:
		for pv in (saved_wpb as Array):
			var ps: String = str(pv)
			if not ps.is_empty() and not witch_potions_brewed.has(ps):
				witch_potions_brewed.append(ps)
	spirit_blessing_id = str(data.get("spirit_blessing_id", ""))
	spirit_blessing_day = int(data.get("spirit_blessing_day", -1))
	bathhouse_buff_day = int(data.get("bathhouse_buff_day", -1))
	bathhouse_visits = maxi(0, int(data.get("bathhouse_visits", 0)))
	mischief_rescues = {"jam_jar": 0, "coffee_chandelier": 0}
	var saved_mr: Variant = data.get("mischief_rescues", {})
	if typeof(saved_mr) == TYPE_DICTIONARY:
		for mk in mischief_rescues.keys():
			mischief_rescues[mk] = maxi(0, int((saved_mr as Dictionary).get(mk, 0)))
	lilac_dates_done.clear()
	var saved_ld: Variant = data.get("lilac_dates_done", [])
	if typeof(saved_ld) == TYPE_ARRAY:
		for lv in (saved_ld as Array):
			var ls: String = str(lv)
			if not ls.is_empty() and not lilac_dates_done.has(ls):
				lilac_dates_done.append(ls)
	mole_complaints_resolved = maxi(0, int(data.get("mole_complaints_resolved", 0)))
	krasotun_makeovers = maxi(0, int(data.get("krasotun_makeovers", 0)))
	mnemopuh_memories.clear()
	var saved_mm: Variant = data.get("mnemopuh_memories", [])
	if typeof(saved_mm) == TYPE_ARRAY:
		for mv in (saved_mm as Array):
			var ms: String = str(mv)
			if not ms.is_empty() and not mnemopuh_memories.has(ms):
				mnemopuh_memories.append(ms)
	dish_best_stars.clear()
	var saved_dbs: Variant = data.get("dish_best_stars", {})
	if typeof(saved_dbs) == TYPE_DICTIONARY:
		for dbs_k in (saved_dbs as Dictionary).keys():
			var dbs_id: String = str(dbs_k)
			if not dbs_id.is_empty():
				dish_best_stars[dbs_id] = clampi(int((saved_dbs as Dictionary)[dbs_k]), 1, 3)
	culinary_tastings.clear()
	var saved_ct: Variant = data.get("culinary_tastings", {})
	if typeof(saved_ct) == TYPE_DICTIONARY:
		for ct_k in (saved_ct as Dictionary).keys():
			var ct_key: String = str(ct_k)
			if not ct_key.is_empty():
				var ct_val: Variant = (saved_ct as Dictionary)[ct_k]
				if typeof(ct_val) == TYPE_DICTIONARY:
					culinary_tastings[ct_key] = clampi(int((ct_val as Dictionary).get("stars", 1)), 1, 3)
				elif typeof(ct_val) == TYPE_BOOL:
					if bool(ct_val):
						culinary_tastings[ct_key] = 1
				else:
					culinary_tastings[ct_key] = clampi(int(ct_val), 1, 3)
	culinary_total_cooked = maxi(0, int(data.get("culinary_total_cooked", 0)))
	culinary_orders_done = maxi(0, int(data.get("culinary_orders_done", 0)))
	culinary_daily_order_idx = maxi(0, int(data.get("culinary_daily_order_idx", 0)))
	custom_cake_spec = {"sponge": "honey", "cream": "strawberry", "topping": "crown", "title": "Королевский ягодный торт"}
	var saved_ccs: Variant = data.get("custom_cake_spec", {})
	if typeof(saved_ccs) == TYPE_DICTIONARY and not (saved_ccs as Dictionary).is_empty():
		var ccsd: Dictionary = saved_ccs as Dictionary
		for ccs_k in ccsd.keys():
			custom_cake_spec[str(ccs_k)] = ccsd[ccs_k]
		custom_cake_spec["sponge"] = str(custom_cake_spec.get("sponge", "honey"))
		custom_cake_spec["cream"] = str(custom_cake_spec.get("cream", "strawberry"))
		custom_cake_spec["topping"] = str(custom_cake_spec.get("topping", "crown"))
		custom_cake_spec["title"] = str(custom_cake_spec.get("title", "Королевский ягодный торт"))
	nest_treat_table.clear()
	var saved_ntt: Variant = data.get("nest_treat_table", {})
	if typeof(saved_ntt) == TYPE_DICTIONARY and not (saved_ntt as Dictionary).is_empty():
		var nttd: Dictionary = saved_ntt as Dictionary
		var ntt_item: String = str(nttd.get("item_id", ""))
		var ntt_servings: int = maxi(0, int(nttd.get("servings", 0)))
		if not ntt_item.is_empty() and ntt_servings > 0:
			nest_treat_table = nttd.duplicate(true)
			nest_treat_table["item_id"] = ntt_item
			nest_treat_table["servings"] = ntt_servings
			nest_treat_table["stars"] = clampi(int(nttd.get("stars", 1)), 1, 3)
	winter_pantry_stocks = {
		"jam_jars": 0,
		"dried_nuts": 0,
		"autumn_jelly": 0,
		"potato_shrooms": 0,
		"frost_berries": 0,
		"honey_herbs": 0,
	}
	var saved_wps: Variant = data.get("winter_pantry_stocks", {})
	if typeof(saved_wps) == TYPE_DICTIONARY:
		var wpsd: Dictionary = saved_wps as Dictionary
		for wk in winter_pantry_stocks.keys():
			var wks: String = str(wk)
			if wpsd.has(wks):
				winter_pantry_stocks[wks] = maxi(0, int(wpsd[wks]))
	winter_pantry_milestones_claimed.clear()
	var saved_wpm: Variant = data.get("winter_pantry_milestones_claimed", [])
	if typeof(saved_wpm) == TYPE_ARRAY:
		for mv_raw in (saved_wpm as Array):
			var tier_val: int = int(mv_raw)
			if tier_val in [25, 50, 75, 100] and not winter_pantry_milestones_claimed.has(tier_val):
				winter_pantry_milestones_claimed.append(tier_val)
	winter_pantry_last_ration_day = int(data.get("winter_pantry_last_ration_day", -1))
	winter_pantry_total_canned = maxi(0, int(data.get("winter_pantry_total_canned", 0)))
	_active_dialogue_id = ""
	ensure_daily_orders_and_gazette()
	ensure_active_baby()
	get_today_nest_guest()
	if newspaper_issues.is_empty():
		ensure_today_newspaper()
	ensure_active_orders()
	if data.has("story_arc"):
		story_arc = int(data.get("story_arc", 1))
	else:
		# Backward-compatible migration for existing saves
		story_arc = 2 if story_stage >= 4 else 1
		if story_stage >= 4 and not completed_arcs.has(1):
			completed_arcs.append(1)
	if awarded_crown_milestones.has("crystal_chime"):
		arc_flags["arc2_crystal_chimed"] = true
	if awarded_crown_milestones.has("bramble_shrine"):
		arc_flags["arc3_shrine_rung"] = true
	if awarded_crown_milestones.has("marsh_heart"):
		arc_flags["arc4_willow_lit"] = true
	discovered_zones.clear()
	if data.has("discovered_zones") and data.get("discovered_zones") is Array:
		for dz_val in (data.get("discovered_zones") as Array):
			var dz: String = str(dz_val)
			if not dz.is_empty() and not discovered_zones.has(dz):
				discovered_zones.append(dz)
		if not discovered_zones.has("village"):
			discovered_zones.insert(0, "village")
	else:
		discovered_zones.append("village")
		if dungeon_visited:
			discovered_zones.append("underground_dungeon")
		if sea_grotto_visited:
			discovered_zones.append("sea_grotto")
		if story_arc > 2 and not discovered_zones.has("crystal_shore"):
			discovered_zones.append("crystal_shore")
		if story_arc > 3 and not discovered_zones.has("bramble_thicket"):
			discovered_zones.append("bramble_thicket")
		if story_arc > 4 and not discovered_zones.has("magic_marshes"):
			discovered_zones.append("magic_marshes")
		if story_arc > 5 and not discovered_zones.has("snow_peaks"):
			discovered_zones.append("snow_peaks")
		if story_arc > 6 and not discovered_zones.has("dragon_castle"):
			discovered_zones.append("dragon_castle")
		if rose_kingdom_stage > 0 and not discovered_zones.has("rose_kingdom"):
			discovered_zones.append("rose_kingdom")
		if not human_edge_state.is_empty():
			var any_he: bool = false
			for he_k in human_edge_state.keys():
				var he_v: Variant = human_edge_state[he_k]
				if (typeof(he_v) == TYPE_BOOL and bool(he_v)) or (typeof(he_v) == TYPE_INT and int(he_v) > 0):
					any_he = true
					break
			if any_he and not discovered_zones.has("human_edge"):
				discovered_zones.append("human_edge")
	discovered_map_spots.clear()
	if data.has("discovered_map_spots") and data.get("discovered_map_spots") is Array:
		for ds_val in (data.get("discovered_map_spots") as Array):
			var ds: String = str(ds_val)
			if not ds.is_empty() and not discovered_map_spots.has(ds):
				discovered_map_spots.append(ds)
		if not discovered_map_spots.has("village:kindergarten"):
			discovered_map_spots.insert(0, "village:kindergarten")
	else:
		discovered_map_spots.append("village:kindergarten")
		for dz_m: String in discovered_zones:
			if dz_m != "village":
				var arch_key: String = WorldMapRegistry.make_spot_key(dz_m, "travel_arch")
				if not discovered_map_spots.has(arch_key):
					discovered_map_spots.append(arch_key)
	met_villagers.clear()
	if data.has("met_villagers") and data.get("met_villagers") is Array:
		for mv_val in (data.get("met_villagers") as Array):
			var mv: String = normalize_met_villager_id(str(mv_val))
			if not mv.is_empty() and not met_villagers.has(mv):
				met_villagers.append(mv)
		if not met_villagers.has("player_baby"):
			met_villagers.insert(0, "player_baby")
		if not met_villagers.has("gnezdyuh"):
			met_villagers.append("gnezdyuh")
	else:
		met_villagers = ["player_baby", "gnezdyuh"]
		for hk in villager_hearts.keys():
			if int(villager_hearts[hk]) > 0:
				var hvid: String = normalize_met_villager_id(str(hk))
				if not hvid.is_empty() and not met_villagers.has(hvid):
					met_villagers.append(hvid)
		for gsp: String in groomed_wild_popushki:
			var gvid: String = normalize_met_villager_id(gsp)
			if not gvid.is_empty() and not met_villagers.has(gvid):
				met_villagers.append(gvid)
		if is_snezhinka_rescued() and not met_villagers.has("snezhik"):
			met_villagers.append("snezhik")
		if healer_washed and not met_villagers.has("healer_popuh"):
			met_villagers.append("healer_popuh")
		if swamp_blessing_done and not met_villagers.has("swamp_master"):
			met_villagers.append("swamp_master")
		if castle_pie_trial_done:
			if not met_villagers.has("larn"):
				met_villagers.append("larn")
			if not met_villagers.has("otsi"):
				met_villagers.append("otsi")
		for fk in discovered_favorites.keys():
			var fvid: String = normalize_met_villager_id(str(fk))
			if not fvid.is_empty() and not met_villagers.has(fvid):
				met_villagers.append(fvid)
	# Preserve anything already equipped in older saves so players never lose worn items
	for slot_eq in equipped_wardrobe.keys():
		var eq_item_id: String = str(equipped_wardrobe[slot_eq])
		if not eq_item_id.is_empty() and not is_wardrobe_unlocked(eq_item_id) and not unlocked_wardrobe.has(eq_item_id):
			unlocked_wardrobe.append(eq_item_id)
	seen_why_tips.clear()
	var saved_tips: Variant = data.get("seen_why_tips", [])
	if typeof(saved_tips) == TYPE_ARRAY:
		for tip_val in (saved_tips as Array):
			var tid: String = str(tip_val).strip_edges()
			if not tid.is_empty() and not seen_why_tips.has(tid):
				seen_why_tips.append(tid)
	if data.has("sandbox_all_unlocked"):
		sandbox_all_unlocked = bool(data.get("sandbox_all_unlocked", false))
	else:
		sandbox_all_unlocked = story_arc >= 2
	if data.has("festivals_organized"):
		festivals_organized = bool(data.get("festivals_organized", false))
	else:
		festivals_organized = festival_celebrated or not celebrated_festivals.is_empty()
	EventBus.onboarding_progression_changed.emit()
	trepuh_leading_to_bath = bool(data.get("trepuh_leading_to_bath", false)) and not is_snezhinka_rescued()
	_was_trepuh = is_trepuh_state()
	_fluff_drift_accum = 0.0
	_tarnish_accum = 0.0
	_collapse_accum = 0.0
	_care_crown_accum = 0.0
	_suppress_ach_check = false
	_broadcast()


# ==============================================================================
# MEGA-WAVE 7: ADDICTIVE GAMEPLAY LOOPS (SUMMARY, FAIR, UPGRADES, MUSEUM, FLOCK)
# ==============================================================================

func reset_day_stats() -> void:
	day_stats = {
		"berries_gathered": 0,
		"dishes_crafted": 0,
		"fair_served": 0,
		"fair_earned": 0,
		"buttons_earned": 0,
		"hearts_gained": 0,
		"combo_best": 1,
		"museum_donated": 0,
		"adventures_done": 0,
		"treasures_dug": 0,
		"morning_passive_buttons": 0,
	}


func record_day_stat(key: String, delta: int = 1) -> void:
	if delta == 0:
		return
	day_stats[key] = maxi(0, int(day_stats.get(key, 0)) + delta)


func record_day_max(key: String, value: int) -> void:
	day_stats[key] = maxi(int(day_stats.get(key, 0)), value)


func build_day_summary_snapshot() -> Dictionary:
	var ready_crops: int = 0
	var growing_crops: int = 0
	for p in garden_plots:
		if typeof(p) == TYPE_DICTIONARY:
			var pd := p as Dictionary
			if not str(pd.get("seed_id", "")).is_empty():
				if int(pd.get("stage", 0)) >= 2:
					ready_crops += 1
				else:
					growing_crops += 1
	var tomorrow_hooks: Array[String] = []
	var hl: Dictionary = DataRegistry.get_next_calendar_highlight(TimeSystem.season_id, TimeSystem.day_of_season)
	if not hl.is_empty():
		var days_away: int = int(hl.get("days_away", 9))
		var hdata_v: Variant = hl.get("data", {})
		var hdata: Dictionary = hdata_v as Dictionary if hdata_v is Dictionary else {}
		var htitle: String = str(hdata.get("title", hdata.get("short_title", "Событие Попухово")))
		if days_away <= 1:
			tomorrow_hooks.append("★ Уже на пороге: %s!" % htitle)
		elif days_away <= 3:
			tomorrow_hooks.append("★ Через %d дн.: %s" % [days_away, htitle])
	if ready_crops > 0:
		tomorrow_hooks.append("На грядках Оранжереи созрело %d урожая!" % ready_crops)
	elif growing_crops > 0:
		var auto_note: String = " (утренняя роса поливает сама!)" if get_village_upgrade_level("greenhouse") >= 2 else ""
		tomorrow_hooks.append("В Оранжерее подрастает %d саженцев%s" % [growing_crops, auto_note])
	if get_village_upgrade_level("bakery") >= 3:
		tomorrow_hooks.append("Королевская витрина Пекарни принесёт +8 пуговок к завтраку!")
	var donatable_cnt: int = get_museum_donatable_entries().size()
	if donatable_cnt > 0 and is_feature_unlocked("museum"):
		tomorrow_hooks.append("В Зал Чудес можно отнести %d новых экспонатов!" % donatable_cnt)
	if tomorrow_hooks.is_empty():
		var unlocked_activities: Array[String] = []
		if is_feature_unlocked("gazette"):
			unlocked_activities.append("новые поручения Вестника")
		if is_feature_unlocked("fair"):
			unlocked_activities.append("свежая Пух-ярмарка")
		if is_feature_unlocked("wind_rings"):
			unlocked_activities.append("кольца ветра")
		if unlocked_activities.size() == 3:
			tomorrow_hooks.append("Утром ждут %s, %s и %s!" % [unlocked_activities[0], unlocked_activities[1], unlocked_activities[2]])
		elif unlocked_activities.size() == 2:
			tomorrow_hooks.append("Утром ждут %s и %s!" % [unlocked_activities[0], unlocked_activities[1]])
		elif unlocked_activities.size() == 1:
			tomorrow_hooks.append("Утром ждёт %s и тёплые встречи в Попухово!" % unlocked_activities[0])
		elif story_arc < 2:
			tomorrow_hooks.append("Утром ждут душистые ягоды на поляне и знакомство с первыми друзьями у садика Гнездюха!")
		elif not has_arc_flag("arc2_swamp_talked"):
			tomorrow_hooks.append("Утром ждут душистые ягоды, свежая мята и встреча с Хозяином Болот у западного барьера!")
		else:
			tomorrow_hooks.append("Утром ждут свежие ягоды на поляне, новые знакомства с жителями и уютные прогулки по Попухово!")
	return {
		"day_label": TimeSystem.get_date_label(),
		"year": TimeSystem.year,
		"season_id": TimeSystem.season_id,
		"stats": day_stats.duplicate(true),
		"rainbow_buttons": rainbow_buttons,
		"tomorrow_hooks": tomorrow_hooks,
	}


func record_morning_fair_shift(served: int, score: int, buttons_reward: int, vip_served: int) -> void:
	morning_fair_shifts_done += 1
	morning_fair_total_served += maxi(0, served)
	if score > morning_fair_best_score:
		morning_fair_best_score = score
	record_day_stat("fair_served", maxi(0, served))
	record_day_stat("fair_earned", maxi(0, buttons_reward))
	if buttons_reward > 0:
		add_rainbow_buttons(buttons_reward)
	add_crown_progress(clampi(served, 2, 10))
	var result := {
		"served": served,
		"score": score,
		"buttons_reward": buttons_reward,
		"vip_served": vip_served,
		"best_score": morning_fair_best_score,
	}
	EventBus.morning_fair_completed.emit(result)


func get_village_upgrade_level(building_id: String) -> int:
	return clampi(int(village_upgrades.get(building_id, 1)), 1, 3)


func get_village_upgrade_defs() -> Array[Dictionary]:
	return [
		{
			"id": "bakery",
			"title": "Пекарня в дупле Гнездюха",
			"icon": "res://assets/original/icons/dish_berry_pie.png",
			"tiers": [
				{
					"level": 2,
					"name": "Золотая вывеска и Тёплая печь",
					"cost_buttons": 18,
					"cost_items": {"strawberry": 3, "hazelnut": 2},
					"visual": "Золотая резная вывеска, тёплый дымок из трубы и уютные фонарики у входа.",
					"perk": "+25% чаевых на Утренней пух-ярмарке и +1 бонусный пирог при выпечке.",
				},
				{
					"level": 3,
					"name": "Королевская витрина сладостей",
					"cost_buttons": 36,
					"cost_items": {"berry_pie": 1, "blueberry": 4},
					"visual": "Сияющая витрина с пирогами, кружевной навес и золотой колокольчик ярмарки.",
					"perk": "По +8 радужных пуговок каждое утро и почётные гости на ярмарке чаще!",
				},
			],
		},
		{
			"id": "pond",
			"title": "Волшебный пруд и Купальня",
			"icon": "res://assets/original/ui/icon_need_clean.png",
			"tiers": [
				{
					"level": 2,
					"name": "Пруд Лотосов и Фонариков",
					"cost_buttons": 16,
					"cost_items": {"mint": 3, "blueberry": 2},
					"visual": "Светящиеся кувшинки, плавучие фонарики и деревянный мостик желаний.",
					"perk": "Чистота и пушёность мягко восстанавливаются, когда гуляешь рядом с прудом!",
				},
				{
					"level": 3,
					"name": "Хрустальный фонтан Пушёности",
					"cost_buttons": 34,
					"cost_items": {"river_pearl": 1, "cloudberry": 3},
					"visual": "Искрящийся хрустальный фонтан в центре пруда с радужными брызгами.",
					"perk": "+12% к скорости бега и полёта по всей деревне + бонус к улову!",
				},
			],
		},
		{
			"id": "greenhouse",
			"title": "Оранжерея и Ягодный сад",
			"icon": "res://assets/original/icons/berry_cloudberry.png",
			"tiers": [
				{
					"level": 2,
					"name": "Росяной полив по утрам",
					"cost_buttons": 20,
					"cost_items": {"clover": 3, "strawberry": 3},
					"visual": "Хрустальные капельные дуги, цветущие арки и росяные фонари.",
					"perk": "Утренняя роса сама поливает все грядки в Оранжерее!",
				},
				{
					"level": 3,
					"name": "Золотые кусты и Медовые пчёлы",
					"cost_buttons": 38,
					"cost_items": {"golden_honeyberry": 1, "raspberry": 4},
					"visual": "Золотистые сияющие кусты, резной медовый улей и танцующие пчёлки.",
					"perk": "+14% к шансу двойного урожая со всех кустов в мире!",
				},
			],
		},
		{
			"id": "plaza",
			"title": "Площадь и Маяк Тепла",
			"icon": "res://assets/original/ui/icon_hud_crown_gold.png",
			"tiers": [
				{
					"level": 2,
					"name": "Праздничные гирлянды площади",
					"cost_buttons": 20,
					"cost_items": {"cranberry": 3, "rosehip": 2},
					"visual": "Тёплые фонарные гирлянды, резные скамейки и цветочные вазоны.",
					"perk": "Награда за Пушистый поток и приключения в мире выше на +30%!",
				},
				{
					"level": 3,
					"name": "Королевский Тёплый Купол",
					"cost_buttons": 42,
					"cost_items": {"star_dust": 1, "amethyst_gem": 1},
					"visual": "Мягкое золотое сияние Тёплого Купола над центром площади и звёздный маяк.",
					"perk": "×2 к награде за ежедневные поручения и больше редких сундуков!",
				},
			],
		},
	]


func can_upgrade_village_building(building_id: String) -> bool:
	var cur: int = get_village_upgrade_level(building_id)
	if cur >= 3:
		return false
	for bdef in get_village_upgrade_defs():
		if str(bdef.get("id", "")) == building_id:
			var tiers: Array = bdef.get("tiers", []) as Array
			for t_v in tiers:
				var td := t_v as Dictionary
				if int(td.get("level", 0)) == cur + 1:
					if rainbow_buttons < int(td.get("cost_buttons", 0)):
						return false
					var req_items: Dictionary = td.get("cost_items", {}) as Dictionary
					for iid in req_items.keys():
						if int(inventory.get(str(iid), 0)) < int(req_items[iid]):
							return false
					return true
	return false


func upgrade_village_building(building_id: String) -> Dictionary:
	var cur: int = get_village_upgrade_level(building_id)
	if cur >= 3 or not can_upgrade_village_building(building_id):
		return {"ok": false}
	for bdef in get_village_upgrade_defs():
		if str(bdef.get("id", "")) == building_id:
			var tiers: Array = bdef.get("tiers", []) as Array
			for t_v in tiers:
				var td := t_v as Dictionary
				if int(td.get("level", 0)) == cur + 1:
					var cost_b: int = int(td.get("cost_buttons", 0))
					if not spend_rainbow_buttons(cost_b):
						return {"ok": false}
					var req_items: Dictionary = td.get("cost_items", {}) as Dictionary
					for iid in req_items.keys():
						remove_item(str(iid), int(req_items[iid]))
					village_upgrades[building_id] = cur + 1
					add_crown_progress(8)
					EventBus.village_upgrade_changed.emit(building_id, cur + 1)
					EventBus.toast_message.emit("★ %s улучшена: %s (Ур. %d)!" % [str(bdef.get("title", "")), str(td.get("name", "")), cur + 1])
					return {"ok": true, "level": cur + 1, "tier": td}
	return {"ok": false}


func get_museum_catalog() -> Dictionary:
	return {
		"terrarium": {
			"title": "Светлячковый террариум",
			"subtitle": "Пойманные ночные мотыльки и светлячки оживают под куполом",
			"perk_id": "magnet_berries",
			"perk_title": "Магнит ягод",
			"perk_desc": "Ягодки и пуговки притягиваются издалека, а пушистый поток держится дольше!",
			"entries": [
				{"id": "moon_moth", "source": "moth", "title": "Лунный мотылёк", "color": "#b8e6ff", "icon": "res://assets/original/ui/moth_luna_moth.png"},
				{"id": "amber_firefly", "source": "moth", "title": "Янтарный светлячок", "color": "#ffd868", "icon": "res://assets/original/ui/moth_amber_firefly.png"},
				{"id": "berry_moth", "source": "moth", "title": "Ягодная бражница", "color": "#ff88a8", "icon": "res://assets/original/ui/moth_berry_moth.png"},
				{"id": "frost_moth", "source": "moth", "title": "Снежная моль-звёздочка", "color": "#94e8ff", "icon": "res://assets/original/ui/moth_crystal_moth.png"},
				{"id": "marsh_lantern_fly", "source": "moth", "title": "Болотный фонарщик", "color": "#88f09c", "icon": "res://assets/original/ui/moth_marsh_wisp_moth.png"},
			],
		},
		"aquarium": {
			"title": "Аквариум Хрустального берега",
			"subtitle": "Водные сокровища, рыбки и речные жемчужины в живой воде",
			"perk_id": "swift_wings",
			"perk_title": "Лёгкие крылья",
			"perk_desc": "+8% к скорости полёта и мягкий блеск крылышек!",
			"entries": [
				{"id": "river_pearl", "source": "item_or_water", "title": "Речная жемчужина", "color": "#fff2d6", "icon": "res://assets/original/icons/river_pearl.png"},
				{"id": "rainbow_pebble", "source": "item_or_water", "title": "Радужный камешек", "color": "#88d8ff", "icon": "res://assets/original/icons/rainbow_pebble.png"},
				{"id": "sea_shell_pearl", "source": "item_or_water", "title": "Морская ракушка", "color": "#ffd2e8", "icon": "res://assets/original/icons/icon_sea_shell_pearl.png"},
				{"id": "sea_kelp", "source": "item_or_water", "title": "Лазурная водоросль", "color": "#6ce0a8", "icon": "res://assets/original/icons/icon_sea_kelp.png"},
				{"id": "ice_crystal", "source": "item_or_water", "title": "Ледяной кристалл", "color": "#9be8ff", "icon": "res://assets/original/icons/forage_ice_crystal.png"},
			],
		},
		"relics": {
			"title": "Галерея самоцветов и реликвий",
			"subtitle": "Редкие кристаллы из Бесконечных Нор и дары Хозяина болот",
			"perk_id": "lucky_forage",
			"perk_title": "Зоркий глаз собирателя",
			"perk_desc": "+22% к шансу двойного урожая при сборе ягод и трав!",
			"entries": [
				{"id": "amethyst_gem", "source": "item", "title": "Аметист Корневых Нор", "color": "#c688ff", "icon": "res://assets/original/icons/icon_amethyst_gem.png"},
				{"id": "rock_crystal", "source": "item", "title": "Горный хрусталь", "color": "#d8f6ff", "icon": "res://assets/original/icons/icon_rock_crystal.png"},
				{"id": "garnet_gem", "source": "item", "title": "Алый гранат", "color": "#ff6a78", "icon": "res://assets/original/icons/icon_garnet_gem.png"},
				{"id": "star_dust", "source": "item", "title": "Звёздная пыльца", "color": "#ffe87a", "icon": "res://assets/original/icons/treasure_star_dust.png"},
				{"id": "deep_relic_lantern", "source": "item", "title": "Фонарик древних нор", "color": "#ffbe5c", "icon": "res://assets/original/icons/icon_deep_relic_lantern.png"},
			],
		},
		"trophies": {
			"title": "Королевская витрина наград",
			"subtitle": "Дипломы, афиши театра, золотые ягоды и знаки почёта Попухово",
			"perk_id": "royal_feast",
			"perk_title": "Королевский аппетит",
			"perk_desc": "+25% к чаевым на Пух-ярмарке и дополнительные пуговки за заказы!",
			"entries": [
				{"id": "berry_pie", "source": "item", "title": "Праздничный ягодный пирог", "color": "#ffaa66", "icon": "res://assets/original/icons/dish_berry_pie.png"},
				{"id": "belyash_hot", "source": "item", "title": "Горячий беляш Гнездюха", "color": "#ffd078", "icon": "res://assets/original/icons/item_belyash_hot.png"},
				{"id": "puhtestat_diploma", "source": "item", "title": "Пухтестат Попушколы", "color": "#ffe28a", "icon": "res://assets/original/icons/icon_puhtestat.png"},
				{"id": "theater_playbill", "source": "item", "title": "Афиша Театра Попухово", "color": "#f498c8", "icon": "res://assets/original/icons/icon_theater_poster.png"},
				{"id": "golden_honeyberry", "source": "item", "title": "Золотая медовая ягода", "color": "#ffdf48", "icon": "res://assets/original/icons/crop_golden_honeyberry.png"},
			],
		},
	}


func _is_museum_entry_owned_or_discovered(entry: Dictionary) -> bool:
	var eid: String = str(entry.get("id", ""))
	var src: String = str(entry.get("source", "item"))
	if src == "moth":
		return caught_moths.has(eid) or discovered_items.has(eid) or int(inventory.get(eid, 0)) > 0
	if src == "item_or_water":
		return caught_water_treasures.has(eid) or discovered_items.has(eid) or int(inventory.get(eid, 0)) > 0
	return discovered_items.has(eid) or int(inventory.get(eid, 0)) > 0


func is_museum_entry_donated(wing_id: String, entry_id: String) -> bool:
	var arr: Array = museum_donated.get(wing_id, []) as Array
	return arr.has(entry_id)


func get_museum_donatable_entries() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var cat: Dictionary = get_museum_catalog()
	for wid in cat.keys():
		var wdef := cat[wid] as Dictionary
		var entries: Array = wdef.get("entries", []) as Array
		for e_v in entries:
			var ed := e_v as Dictionary
			var eid: String = str(ed.get("id", ""))
			if not is_museum_entry_donated(str(wid), eid) and _is_museum_entry_owned_or_discovered(ed):
				var row := ed.duplicate()
				row["wing_id"] = str(wid)
				out.append(row)
	return out


func donate_museum_entry(wing_id: String, entry_id: String) -> Dictionary:
	if not museum_donated.has(wing_id):
		return {"ok": false}
	var arr: Array = museum_donated[wing_id] as Array
	if arr.has(entry_id):
		return {"ok": false}
	var before_prog := get_museum_wing_progress(wing_id)
	arr.append(entry_id)
	museum_donated[wing_id] = arr
	record_day_stat("museum_donated", 1)
	add_rainbow_buttons(5)
	add_crown_progress(4)
	var after_prog := get_museum_wing_progress(wing_id)
	var unlocked_perk: bool = bool(after_prog.get("perk_unlocked", false)) and not bool(before_prog.get("perk_unlocked", false))
	EventBus.museum_updated.emit()
	return {"ok": true, "wing_id": wing_id, "entry_id": entry_id, "unlocked_perk": unlocked_perk, "perk_title": str(after_prog.get("perk_title", ""))}


func donate_all_museum_entries() -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	for item in get_museum_donatable_entries():
		var res := donate_museum_entry(str(item.get("wing_id", "")), str(item.get("id", "")))
		if bool(res.get("ok", false)):
			res["title"] = str(item.get("title", ""))
			results.append(res)
	return results


func get_museum_wing_progress(wing_id: String) -> Dictionary:
	var cat: Dictionary = get_museum_catalog()
	if not cat.has(wing_id):
		return {"donated": 0, "total": 0, "completed": false, "perk_unlocked": false, "perk_title": ""}
	var wdef := cat[wing_id] as Dictionary
	var entries: Array = wdef.get("entries", []) as Array
	var arr: Array = museum_donated.get(wing_id, []) as Array
	var d_cnt: int = arr.size()
	var t_cnt: int = entries.size()
	# Unlock passive wing perk at 3+ donated exhibits (reachable and super rewarding!)
	return {
		"donated": d_cnt,
		"total": t_cnt,
		"completed": t_cnt > 0 and d_cnt >= t_cnt,
		"perk_unlocked": d_cnt >= 3,
		"perk_id": str(wdef.get("perk_id", "")),
		"perk_title": str(wdef.get("perk_title", "")),
		"perk_desc": str(wdef.get("perk_desc", "")),
	}


func get_museum_total_counts() -> Dictionary:
	var d_sum: int = 0
	var t_sum: int = 0
	for wid in get_museum_catalog().keys():
		var p := get_museum_wing_progress(str(wid))
		d_sum += int(p.get("donated", 0))
		t_sum += int(p.get("total", 0))
	return {"donated": d_sum, "total": t_sum}


func has_museum_perk(perk_id: String) -> bool:
	var cat: Dictionary = get_museum_catalog()
	for wid in cat.keys():
		var wdef := cat[wid] as Dictionary
		if str(wdef.get("perk_id", "")) == perk_id:
			return bool(get_museum_wing_progress(str(wid)).get("perk_unlocked", false))
	return false


func record_world_adventure(kind: String, reward_buttons: int, bonus_item: String = "") -> void:
	var key_map := {
		"rings": "rings_done",
		"star": "stars_caught",
		"pea": "peas_caught",
		"treasure": "treasures_dug",
	}
	var sk: String = str(key_map.get(kind, "rings_done"))
	world_adventure_stats[sk] = int(world_adventure_stats.get(sk, 0)) + 1
	record_day_stat("adventures_done", 1)
	if kind == "treasure":
		record_day_stat("treasures_dug", 1)
	var final_b: int = reward_buttons
	if get_village_upgrade_level("plaza") >= 2:
		final_b = int(ceil(float(final_b) * 1.3))
	if final_b > 0:
		add_rainbow_buttons(final_b)
	if not bonus_item.is_empty():
		add_item(bonus_item, 1, true)
	add_crown_progress(3)
	EventBus.world_adventure_completed.emit(kind, final_b)


func get_companion_power_defs() -> Array[Dictionary]:
	return [
		{
			"id": "snezhik",
			"name": "Снежинка",
			"role": "Морозный друг",
			"power_title": "Ледяной перезвон",
			"power_desc": "Замедляет убегающие Золотые горошины и подсвечивает скрытые кристаллы!",
			"aura_color": Color(0.62, 0.90, 1.0, 0.92),
			"min_hearts": 0,
		},
		{
			"id": "mint_popuh",
			"name": "Мятный попух",
			"role": "Учёный травник",
			"power_title": "Мятный магнит-сборщик",
			"power_desc": "Сам подлетает к ближайшим кустам и собирает ягодки прямо в твою корзинку!",
			"aura_color": Color(0.56, 0.96, 0.72, 0.92),
			"min_hearts": 0,
		},
		{
			"id": "strawberry_popuh",
			"name": "Клубничка",
			"role": "Душа ярмарки",
			"power_title": "Сладкий поток",
			"power_desc": "Продлевает «Пушистый поток» на +50% и привлекает щедрых гостей на Пух-ярмарку!",
			"aura_color": Color(1.0, 0.66, 0.78, 0.92),
			"min_hearts": 0,
		},
		{
			"id": "blueberry_popuh",
			"name": "Черничный",
			"role": "Ночной следопыт",
			"power_title": "Чутьё на клады",
			"power_desc": "Посылает фиолетовые искры-подсказки к зарытым кладам Сороки и падающим звёздам!",
			"aura_color": Color(0.66, 0.62, 1.0, 0.92),
			"min_hearts": 0,
		},
		{
			"id": "solar_popuh",
			"name": "Солнечный",
			"role": "Крылатый лучик",
			"power_title": "Попутный луч (+22% скорости)",
			"power_desc": "Окружает стайку тёплыми перьями, ускоряя бег и полёт на +22%!",
			"aura_color": Color(1.0, 0.86, 0.36, 0.92),
			"min_hearts": 0,
		},
		{
			"id": "midnight_popuh",
			"name": "Полуночный",
			"role": "Хранитель пуха",
			"power_title": "Звёздный щит пушёности",
			"power_desc": "Оберегает твой пух от падения в колючках и ускоряет зарядку Короны!",
			"aura_color": Color(0.52, 0.58, 0.96, 0.92),
			"min_hearts": 0,
		},
	]


func get_companion_flock_max_size() -> int:
	return 2


func has_flock_companion(species_id: String) -> bool:
	return companion_flock.has(species_id) or active_companion_id == species_id


func toggle_companion_in_flock(species_id: String) -> bool:
	if species_id.is_empty():
		return false
	if companion_flock.has(species_id):
		companion_flock.erase(species_id)
	else:
		var max_sz: int = get_companion_flock_max_size()
		while companion_flock.size() >= max_sz:
			companion_flock.pop_front()
		companion_flock.append(species_id)
	active_companion_id = companion_flock[0] if not companion_flock.is_empty() else ""
	EventBus.companion_changed.emit(active_companion_id)
	EventBus.companion_flock_changed.emit(companion_flock.duplicate())
	return companion_flock.has(species_id)


func get_flock_speed_multiplier() -> float:
	var mult: float = 1.0
	if has_flock_companion("solar_popuh"):
		mult += 0.22
	if has_museum_perk("swift_wings"):
		mult += 0.08
	if get_village_upgrade_level("pond") >= 3:
		mult += 0.12
	if has_spirit_blessing("wind_whisper"):
		mult += 0.10
	return mult


# ============================================================
# MEGA-WAVE 8: LEGENDS & MASTERS OF POPUHANDIA HELPERS
# ============================================================

func _current_calendar_day_index() -> int:
	return int(TimeSystem.total_days)


func has_bathhouse_silk_buff() -> bool:
	return bathhouse_buff_day == _current_calendar_day_index()


func apply_bathhouse_silk_buff() -> void:
	bathhouse_buff_day = _current_calendar_day_index()
	bathhouse_visits += 1
	change_fluffiness(25)
	cleanliness = 100.0
	groom = 100.0
	energy = clampf(energy + 25.0, 0.0, 100.0)
	add_crown_progress(4)
	_broadcast()
	EventBus.canon_expansion_updated.emit()


func has_spirit_blessing(check_id: String = "") -> bool:
	if spirit_blessing_id.is_empty() or spirit_blessing_day != _current_calendar_day_index():
		return false
	return check_id.is_empty() or spirit_blessing_id == check_id


func apply_spirit_blessing(blessing_id: String) -> void:
	spirit_blessing_id = blessing_id
	spirit_blessing_day = _current_calendar_day_index()
	wigwam_tea_count += 1
	change_fluffiness(12)
	add_crown_progress(3)
	EventBus.canon_expansion_updated.emit()


func record_don_activity(kind: String, payload: Dictionary = {}) -> void:
	match kind:
		"train_ride":
			don_train_rides += 1
			change_fluffiness(10)
			add_crown_progress(3)
			add_rainbow_buttons(3)
		"music_box":
			var entry: Dictionary = {
				"title": str(payload.get("title", "Мелодия Попухово")),
				"notes": payload.get("notes", []),
			}
			don_music_boxes.append(entry)
			if don_music_boxes.size() > 8:
				don_music_boxes.pop_front()
			change_fluffiness(12)
			add_crown_progress(4)
			add_rainbow_buttons(5)
		"soap_trap":
			don_soap_trap_catches += 1
			change_fluffiness(14)
			add_crown_progress(4)
			add_rainbow_buttons(6)
		"watermill":
			don_watermill_flour += 1
			add_item("fluff_berry", 1)
			add_rainbow_buttons(4)
			add_crown_progress(2)
	EventBus.canon_expansion_updated.emit()


func advance_rose_kingdom(new_stage: int) -> void:
	if new_stage > rose_kingdom_stage:
		rose_kingdom_stage = clampi(new_stage, 0, 4)
		add_crown_progress(6)
		add_rainbow_buttons(8)
	if rose_kingdom_stage >= 3 and not has_ice_crown:
		has_ice_crown = true
		add_crown_progress(10)
	EventBus.canon_expansion_updated.emit()


func record_witch_potion(potion_id: String) -> void:
	if not potion_id.is_empty() and not witch_potions_brewed.has(potion_id):
		witch_potions_brewed.append(potion_id)
	change_fluffiness(16)
	add_crown_progress(4)
	add_rainbow_buttons(5)
	EventBus.canon_expansion_updated.emit()


func record_mischief_rescue(event_id: String) -> void:
	mischief_rescues[event_id] = int(mischief_rescues.get(event_id, 0)) + 1
	change_fluffiness(15)
	add_crown_progress(5)
	add_rainbow_buttons(7)
	EventBus.canon_expansion_updated.emit()


func complete_lilac_date(couple_id: String) -> void:
	if not couple_id.is_empty() and not lilac_dates_done.has(couple_id):
		lilac_dates_done.append(couple_id)
		add_crown_progress(6)
		add_rainbow_buttons(8)
	else:
		add_crown_progress(2)
		add_rainbow_buttons(3)
	change_fluffiness(10)
	EventBus.canon_expansion_updated.emit()


func record_canon_villager_deed(villager_id: String, detail: String = "") -> void:
	match villager_id:
		"krasotun":
			krasotun_makeovers += 1
			change_fluffiness(15)
			groom = 100.0
			add_crown_progress(3)
		"mnemopuh":
			if not detail.is_empty() and not mnemopuh_memories.has(detail):
				mnemopuh_memories.append(detail)
			add_crown_progress(4)
			add_rainbow_buttons(4)
		"mole":
			mole_complaints_resolved += 1
			add_item("mint_leaf", 1)
			add_rainbow_buttons(5)
			add_crown_progress(3)
	EventBus.canon_expansion_updated.emit()


# ============================================================
# CULINARY WORKSHOP: STAR QUALITY, TASTINGS & NEST TREAT TABLE
# ============================================================

func get_dish_best_stars(item_id: String) -> int:
	return clampi(int(dish_best_stars.get(item_id, 0)), 0, 3)


func get_dish_quality_label(stars: int) -> String:
	match clampi(stars, 1, 3):
		1:
			return "★ Обычный"
		2:
			return "★★ Румяный"
		_:
			return "★★★ Королевский сорт"


func record_culinary_dish(item_id: String, stars: int, station_id: String, custom_spec: Dictionary = {}, order_matched: bool = false) -> Dictionary:
	var s: int = clampi(stars, 1, 3)
	add_item(item_id, 1, true)
	_inc_year_stat("dishes", 1)
	if DataRegistry.recipes_by_id.has(item_id) and not crafted_recipes.has(item_id):
		crafted_recipes.append(item_id)

	var prev_best: int = get_dish_best_stars(item_id)
	var is_new_best: bool = s > prev_best
	if is_new_best:
		dish_best_stars[item_id] = s

	culinary_total_cooked += 1
	if order_matched:
		culinary_orders_done += 1
		culinary_daily_order_idx += 1

	if item_id == "custom_royal_cake" and not custom_spec.is_empty():
		var merged_spec: Dictionary = custom_cake_spec.duplicate(true)
		for k in custom_spec.keys():
			merged_spec[str(k)] = custom_spec[k]
		custom_cake_spec = merged_spec

	var btn_reward: int = (2 if s == 1 else (4 if s == 2 else 7)) + (4 if order_matched else 0)
	var fluff_reward: int = 4 if s == 1 else (8 if s == 2 else 14)
	var crown_reward: int = 1 if s == 1 else (2 if s == 2 else 3)

	add_rainbow_buttons(btn_reward)
	change_fluffiness(fluff_reward)
	add_crown_progress(crown_reward)

	var qlabel: String = get_dish_quality_label(s)
	var idef: Dictionary = DataRegistry.get_item(item_id)
	var dish_name: String = DataRegistry.loc(str(idef.get("name_key", item_id)))
	if item_id == "custom_royal_cake" and not str(custom_cake_spec.get("title", "")).strip_edges().is_empty():
		dish_name = str(custom_cake_spec.get("title", dish_name)).strip_edges()

	EventBus.culinary_updated.emit()
	EventBus.toast_message.emit("%s · %s (+%d пуг., +%d пух)" % [dish_name, qlabel, btn_reward, fluff_reward])

	return {
		"item_id": item_id,
		"stars": s,
		"station_id": station_id,
		"is_new_best": is_new_best,
		"buttons": btn_reward,
		"fluff": fluff_reward,
		"crown": crown_reward,
		"quality_label": qlabel,
		"order_matched": order_matched,
	}


func get_culinary_tasters() -> Array[Dictionary]:
	return [
		{
			"id": "snezhik",
			"name": "Снежинка",
			"subtitle": "Хозяйка лавки пломбира и снежных виражей",
			"portrait": "res://assets/original/ui/portrait_snezhik.png",
			"favorites": ["snezhinka_sundae", "frosted_winter_berries", "snow_icecream", "frost_cookie", "aurora_tea"],
			"love_line": "П-пи-и!! Снежинка над ушками прямо зазвенела от восторга! Этот холодок и ягодный сироп — чистая магия Севера!",
			"happy_line": "Ой, как нежно и вкусно! Я даже плащик Супер-Снежа поправила от удовольствия, спасибо!",
		},
		{
			"id": "healer_popuh",
			"name": "Лечебный попух",
			"subtitle": "Стеснительный целитель · успокаивается пломбиром с орешками",
			"portrait": "res://assets/original/ui/portrait_healer_popuh.png",
			"favorites": ["snezhinka_sundae", "snow_icecream", "solar_dried_mix", "mint_balm"],
			"love_line": "Кхм... я вообще-то собирался тихонько сбежать, но пломбир с орешками мгновенно успокоил мои нервы! Блестящая работа.",
			"happy_line": "Очень сбалансированно для животика и пуха. Спасибо, что угостил без лишнего шума, дружочек.",
		},
		{
			"id": "fire_popuh",
			"name": "Огонёчек",
			"subtitle": "Изобретатель Солнечной сушилки · вечный искро-шеф",
			"portrait": "res://assets/original/ui/portrait_fire_popuh.png",
			"favorites": ["solar_dried_mix", "berry_pancakes", "snezhinka_sundae", "warm_bun"],
			"love_line": "ПШШШ-УРА!! Хрустит так, что у меня на ушках искры запрыгали! Без капли масла, а вкус — чистый фейерверк!",
			"happy_line": "Ух ты, тёпленько и аппетитно! Ещё чуть-чуть — и я сам попрошу добавки у печки!",
		},
		{
			"id": "strawberry_popuh",
			"name": "Клубничка",
			"subtitle": "Королева оранжереи и ягодных десертов",
			"portrait": "res://assets/original/ui/portrait_strawberry_popuh.png",
			"favorites": ["custom_royal_cake", "strawberry_cake", "birthday_cake", "heart_candied_berry"],
			"love_line": "Ах, какой сказочный ягодный шедевр!! Хоть сейчас отправляй на обложку Журнала мод — у меня даже бантик расцвёл!",
			"happy_line": "Какая прелесть! Чувствуется, что ты готовил с теплом и заботой — очень нежно!",
		},
		{
			"id": "blueberry_popuh",
			"name": "Черничный попух",
			"subtitle": "Хранитель зимних заготовок и знаток варенья",
			"portrait": "res://assets/original/ui/portrait_blueberry_popuh.png",
			"favorites": ["amber_berry_jam", "frosted_winter_berries", "berry_jam", "berry_pie"],
			"love_line": "Ого-о! Вот это настоящий вкус зимней кладовой — и аромат, и свежесть ягод! Хоть сейчас пиши об этом стихи!",
			"happy_line": "Замечательное угощение, дружок! Такое точно согреет на Ягодном совещании и в любую вьюгу!",
		},
		{
			"id": "gnezdyuh",
			"name": "Гнездюх",
			"subtitle": "Добрый воспитатель садика · знаток сытной выпечки",
			"portrait": "res://assets/original/ui/portrait_gnezdyuh.png",
			"favorites": ["berry_pie", "morning_milk_porridge", "cellar_potatoes_shrooms", "warm_bun", "maslenitsa_blini"],
			"love_line": "Ох-хо-хо, вот это да!.. Запах прямо как в садике перед тихим часом! Даже глаза от уюта слипаются — высший балл «Мух!»",
			"happy_line": "Славное угощение, Уголёк! Малыши под моим хвостом точно бы похвалили такого повара!",
		},
		{
			"id": "larn",
			"name": "Дракон Ларн",
			"subtitle": "Владыка Замка Драконов · ценитель пирогов и чая",
			"portrait": "res://assets/original/ui/portrait_larn.png",
			"favorites": ["berry_pie", "custom_royal_cake", "mushroom_pie", "aurora_tea"],
			"love_line": "Хм... Признаю: ради такого королевского лакомства я готов отложить даже старинную летопись. Оци, ты обязан это попробовать!",
			"happy_line": "Весьма достойно для замкового стола. Благодарю, юный король — твоя кухня внушает уважение.",
		},
		{
			"id": "otsi",
			"name": "Принц Оци",
			"subtitle": "Главный сладкоежка Замка и мастер ягодных пирогов",
			"portrait": "res://assets/original/ui/portrait_otsi.png",
			"favorites": ["custom_royal_cake", "amber_berry_jam", "berry_pie", "birthday_cake"],
			"love_line": "Ого-о-о!! Вот это вкус — я сейчас прямо на косе вприпрыжку поскачу от радости! Срочно неси вторую ложечку!",
			"happy_line": "Ммм, а ты и правда умеешь удивить! Ларн притворяется строгим, но половину порции уже глазами съел!",
		},
		{
			"id": "swamp_master",
			"name": "Хозяин Болот",
			"subtitle": "Хранитель Барьера и знаток большого котла с Доном",
			"portrait": "res://assets/original/ui/portrait_swamp_master.png",
			"favorites": ["morning_milk_porridge", "autumn_savory_jelly", "cellar_potatoes_shrooms", "amber_berry_jam", "solar_dried_mix", "marsh_pudding"],
			"love_line": "Мух-ха-ха! Семьсот лет брожу по болотам, а от такого вкуса даже рога зазвенели от удовольствия! Настоящая сила леса!",
			"happy_line": "Добротное угощение — и душу согреет, и после кофейной смены на ноги поставит. Спасибо, малыш!",
		},
	]


func taste_dish_with_villager(villager_id: String, item_id: String) -> Dictionary:
	if item_id.is_empty() or get_item_count(item_id) <= 0:
		return {"ok": false, "reason": "no_item", "msg": "В корзинке пока нет этого блюда!"}

	var canonical_id: String = canonical_villager_id(villager_id)
	var taster: Dictionary = {}
	for t in get_culinary_tasters():
		var tid: String = str(t.get("id", ""))
		if tid == villager_id or tid == canonical_id:
			taster = t
			break
	var resolved_vid: String = str(taster.get("id", canonical_id))
	if resolved_vid.is_empty():
		resolved_vid = villager_id

	if not remove_item(item_id, 1):
		return {"ok": false, "reason": "remove_failed", "msg": "Не удалось достать блюдо из корзинки."}

	var stars: int = maxi(1, get_dish_best_stars(item_id))
	var favs: Array = taster.get("favorites", []) as Array if typeof(taster.get("favorites", [])) == TYPE_ARRAY else []
	var is_favorite: bool = favs.has(item_id)

	var stamp_key: String = "%s:%s" % [villager_id, item_id]
	var prev_stamp: int = int(culinary_tastings.get(stamp_key, 0))
	var is_new_stamp: bool = prev_stamp <= 0
	culinary_tastings[stamp_key] = maxi(prev_stamp, stars)

	if is_favorite:
		var disc_favs: Array = get_discovered_favorites(resolved_vid).duplicate()
		if not disc_favs.has(item_id):
			disc_favs.append(item_id)
			discovered_favorites[resolved_vid] = disc_favs

	var hearts_gain: int = (2 if is_favorite else 1) + (1 if stars >= 3 else 0)
	var new_hearts: int = add_villager_hearts(resolved_vid, hearts_gain)
	record_day_stat("hearts_gained", hearts_gain)

	var base_buttons: int = 3 if stars == 1 else (4 if stars == 2 else 6)
	var btn_reward: int = clampi(base_buttons + (2 if is_favorite else 0), 3, 8)
	var base_fluff: int = 5 if stars == 1 else (7 if stars == 2 else 9)
	var fluff_reward: int = clampi(base_fluff + (3 if is_favorite else 0), 5, 12)
	var crown_reward: int = 2 if (is_favorite and stars >= 3) else 1

	add_rainbow_buttons(btn_reward)
	change_fluffiness(fluff_reward)
	add_crown_progress(crown_reward)

	var reaction_line: String = str(taster.get("love_line", "Ммм, невероятно вкусно!")) if is_favorite else str(taster.get("happy_line", "Очень вкусно, спасибо, пушочек!"))
	var tname: String = str(taster.get("name", _resolve_villager_display_name(resolved_vid)))
	var qlabel: String = get_dish_quality_label(stars)

	EventBus.culinary_updated.emit()
	var mark: String = "♥♥ Любимое блюдо!" if is_favorite else "♥ Дегустация!"
	EventBus.toast_message.emit("%s · %s (+%d пуг., +%d пух)" % [tname, mark, btn_reward, fluff_reward])

	return {
		"ok": true,
		"villager_id": resolved_vid,
		"villager_name": tname,
		"portrait": str(taster.get("portrait", "")),
		"item_id": item_id,
		"stars": stars,
		"quality_label": qlabel,
		"is_favorite": is_favorite,
		"is_new_stamp": is_new_stamp,
		"stamp_key": stamp_key,
		"hearts_gain": hearts_gain,
		"hearts": new_hearts,
		"buttons": btn_reward,
		"fluff": fluff_reward,
		"crown": crown_reward,
		"line": reaction_line,
		"reply": reaction_line,
	}


func place_treat_on_nest_table(item_id: String, custom_title: String = "", custom_spec: Dictionary = {}) -> bool:
	if item_id.is_empty() or get_item_count(item_id) <= 0:
		return false
	var idef: Dictionary = DataRegistry.get_item(item_id)
	if not remove_item(item_id, 1):
		return false

	var stars: int = maxi(1, get_dish_best_stars(item_id))
	var spec: Dictionary = {}
	if not custom_spec.is_empty():
		spec = custom_spec.duplicate(true)
	elif item_id == "custom_royal_cake":
		spec = custom_cake_spec.duplicate(true)

	var title: String = custom_title.strip_edges()
	if title.is_empty() and not str(spec.get("title", "")).strip_edges().is_empty():
		title = str(spec.get("title", "")).strip_edges()
	if title.is_empty():
		title = DataRegistry.loc(str(idef.get("name_key", item_id)))

	var max_servings: int = 4 if (stars >= 3 or item_id.contains("cake") or item_id.contains("pie")) else 3
	nest_treat_table = {
		"item_id": item_id,
		"title": title,
		"stars": stars,
		"quality_label": get_dish_quality_label(stars),
		"servings": max_servings,
		"max_servings": max_servings,
		"icon": str(idef.get("icon", "res://assets/original/icons/dish_berry_pie.png")),
		"custom_spec": spec,
		"placed_day": TimeSystem.total_days,
	}
	EventBus.nest_treat_table_changed.emit()
	EventBus.culinary_updated.emit()
	EventBus.toast_message.emit("★ На столик в гнёздышке поставлено: %s (%d порц.)!" % [title, max_servings])
	return true


func nibble_nest_treat(is_guest: bool = false) -> Dictionary:
	if nest_treat_table.is_empty() or int(nest_treat_table.get("servings", 0)) <= 0:
		return {"ok": false, "empty": true, "msg": "На столике в гнёздышке пока нет угощения."}

	var item_id: String = str(nest_treat_table.get("item_id", ""))
	var title: String = str(nest_treat_table.get("title", "Угощение"))
	var stars: int = clampi(int(nest_treat_table.get("stars", 1)), 1, 3)
	var servings_left: int = maxi(0, int(nest_treat_table.get("servings", 1)) - 1)
	var idef: Dictionary = DataRegistry.get_item(item_id)
	var qlabel: String = get_dish_quality_label(stars)

	var fluff_gain: int = 0
	var btn_gain: int = 0
	var msg: String = ""

	if is_guest:
		fluff_gain = 10 if stars == 1 else (14 if stars == 2 else 18)
		btn_gain = 2 + stars
		restore_hunger(14.0)
		restore_energy(12.0)
		change_fluffiness(fluff_gain)
		add_rainbow_buttons(btn_gain)
		var guest_id: String = get_today_nest_guest()
		if not guest_id.is_empty():
			add_villager_hearts(guest_id, 1)
			record_day_stat("hearts_gained", 1)
		msg = "Гость в восторге от кусочка «%s» (%s)! +%d пуг., +%d пух" % [title, qlabel, btn_gain, fluff_gain]
	else:
		fruit_streak = 0
		var hg: float = maxf(18.0, float(idef.get("hunger", 32.0)) * 0.55)
		var eg: float = maxf(14.0, float(idef.get("energy", 24.0)) * 0.55)
		restore_hunger(hg)
		restore_energy(eg)
		var star_bonus: int = 5 if stars == 2 else (11 if stars >= 3 else 0)
		fluff_gain = maxi(10, int(round(float(idef.get("fluff_delta", 20)) * 0.55))) + star_bonus
		change_fluffiness(fluff_gain)
		msg = "Ням! Угощение со столика: «%s» (%s) · +%d пух" % [title, qlabel, fluff_gain]

	var finished: bool = servings_left <= 0
	if finished:
		nest_treat_table.clear()
	else:
		nest_treat_table["servings"] = servings_left

	_emit_needs()
	EventBus.nest_treat_table_changed.emit()
	EventBus.culinary_updated.emit()
	EventBus.toast_message.emit(msg)

	return {
		"ok": true,
		"item_id": item_id,
		"title": title,
		"stars": stars,
		"quality_label": qlabel,
		"servings_left": servings_left,
		"finished": finished,
		"is_guest": is_guest,
		"fluff": fluff_gain,
		"buttons": btn_gain,
		"msg": msg,
	}


# ============================================================
# MEGA-WAVE 11: WINTER PRESERVES & GREAT PANTRY OF POPUHOVO
# ============================================================

func get_winter_pantry_categories() -> Array[Dictionary]:
	var base_defs: Array[Dictionary] = [
		{
			"id": "jam_jars",
			"title": "Ягодное варенье",
			"keeper": "Вареничек и Черничный",
			"lore_note": "Сладкие банки с клетчатыми крышками для долгих зимних чаепитий",
			"sprite_path": "res://assets/original/props/mw11_pantry_jam_jars.png",
			"icon_path": "res://assets/original/icons/icon_winter_pantry_jars.png",
			"accepted_items": ["amber_berry_jam", "berry_jam", "strawberry", "cloudberry", "raspberry", "blueberry"],
			"canning_item_id": "amber_berry_jam",
			"canning_verb": "Закатать банку варенья",
		},
		{
			"id": "dried_nuts",
			"title": "Сухофрукты и орешки",
			"keeper": "Огонёчек",
			"lore_note": "Абрикосы, орешки и лесные грибы, просушенные на тёплых камнях",
			"sprite_path": "res://assets/original/props/mw11_pantry_dried_basket.png",
			"icon_path": "res://assets/original/icons/dish_nut_berry_mix.png",
			"accepted_items": ["solar_dried_mix", "nut_berry_mix", "hazelnut", "fire_cookie"],
			"canning_item_id": "solar_dried_mix",
			"canning_verb": "Собрать лукошко сушки",
		},
		{
			"id": "autumn_jelly",
			"title": "Осеннее желе",
			"keeper": "Хозяин Болот",
			"lore_note": "Сытное несладкое желе из большого котла под защитной сеткой",
			"sprite_path": "res://assets/original/props/mw11_pantry_autumn_jelly.png",
			"icon_path": "res://assets/original/icons/dish_autumn_savory_jelly.png",
			"accepted_items": ["autumn_savory_jelly", "marsh_pudding", "morning_milk_porridge"],
			"canning_item_id": "autumn_savory_jelly",
			"canning_verb": "Сварить в котле с сеткой",
		},
		{
			"id": "potato_shrooms",
			"title": "Картошка и грибочки",
			"keeper": "Хозяин Болот и Крот",
			"lore_note": "Магическая картошка в мешках и хрустящие солёные грибы в бочонке",
			"sprite_path": "res://assets/original/props/mw11_pantry_potatoes_shrooms.png",
			"icon_path": "res://assets/original/icons/dish_cellar_potatoes_shrooms.png",
			"accepted_items": ["cellar_potatoes_shrooms", "chanterelle_shroom", "bog_mushroom", "glow_rain_shroom", "mushroom_pie"],
			"canning_item_id": "cellar_potatoes_shrooms",
			"canning_verb": "Уложить мешок и бочонок",
		},
		{
			"id": "frost_berries",
			"title": "Снежная заморозка",
			"keeper": "Снежинка",
			"lore_note": "Ледяные ящики с клюквой и черникой — запас на 5–10 новичков",
			"sprite_path": "res://assets/original/props/mw11_pantry_frost_berries.png",
			"icon_path": "res://assets/original/icons/dish_frosted_winter_berries.png",
			"accepted_items": ["frosted_winter_berries", "snezhinka_sundae", "frost_cranberry", "cranberry", "lingonberry", "currant"],
			"canning_item_id": "frosted_winter_berries",
			"canning_verb": "Заморозить со Снежинкой",
		},
		{
			"id": "honey_herbs",
			"title": "Мёд и травы",
			"keeper": "Медовый и Лечебный",
			"lore_note": "Янтарный мёд, луговые травы и выпечка для праздника «Новый мух»",
			"sprite_path": "res://assets/original/props/mw11_pantry_honey_herbs.png",
			"icon_path": "res://assets/original/icons/holiday_honey.png",
			"accepted_items": ["holiday_honey", "meadow_tea", "aurora_tea", "custom_royal_cake", "berry_pie", "golden_honeyberry"],
			"canning_item_id": "holiday_honey",
			"canning_verb": "Запечатать горшочек мёда",
		},
	]
	var out: Array[Dictionary] = []
	for raw_def: Dictionary in base_defs:
		var entry: Dictionary = raw_def.duplicate(true)
		var cid: String = str(entry.get("id", ""))
		var accepted: Array = entry.get("accepted_items", []) as Array
		var best_id: String = ""
		var best_cnt: int = 0
		var total_cnt: int = 0
		for item_raw: Variant in accepted:
			var iid: String = str(item_raw)
			var cnt: int = get_item_count(iid)
			if cnt > 0:
				total_cnt += cnt
				if best_id.is_empty():
					best_id = iid
					best_cnt = cnt
		entry["goal"] = WINTER_PANTRY_SHELF_GOAL
		entry["stock"] = maxi(0, int(winter_pantry_stocks.get(cid, 0)))
		entry["best_item_id"] = best_id
		entry["best_item_count"] = best_cnt
		entry["total_matching_count"] = total_cnt
		out.append(entry)
	return out


func get_winter_pantry_summary() -> Dictionary:
	var shelf_ids: Array[String] = [
		"jam_jars",
		"dried_nuts",
		"autumn_jelly",
		"potato_shrooms",
		"frost_berries",
		"honey_herbs",
	]
	var total_stock: int = 0
	var raw_total_stock: int = 0
	for cid: String in shelf_ids:
		var s: int = maxi(0, int(winter_pantry_stocks.get(cid, 0)))
		total_stock += mini(s, WINTER_PANTRY_SHELF_GOAL)
		raw_total_stock += s
	var total_goal: int = shelf_ids.size() * WINTER_PANTRY_SHELF_GOAL
	var readiness_pct: int = clampi(int(round(float(total_stock) * 100.0 / float(total_goal))), 0, 100)
	var newcomers_fed: int = clampi(int(floor(float(total_stock) * 10.0 / float(total_goal))), 0, 10)
	var tier_idx: int = 0
	var tier_title: String = "Пустые полки"
	if readiness_pct >= 100:
		tier_idx = 4
		tier_title = "Великий Зимний Запас (+10 новичков!)"
	elif readiness_pct >= 75:
		tier_idx = 3
		tier_title = "Запас на всю деревню"
	elif readiness_pct >= 50:
		tier_idx = 2
		tier_title = "Тёплая кладовая"
	elif readiness_pct >= 25:
		tier_idx = 1
		tier_title = "Первые закрутки"
	var today_idx: int = int(TimeSystem.total_days)
	var ration_available_today: bool = readiness_pct >= 50 and winter_pantry_last_ration_day != today_idx
	return {
		"total_stock": total_stock,
		"raw_total_stock": raw_total_stock,
		"total_goal": total_goal,
		"readiness_pct": readiness_pct,
		"newcomers_fed": newcomers_fed,
		"tier_idx": tier_idx,
		"tier_title": tier_title,
		"ration_available_today": ration_available_today,
		"milestones_claimed": winter_pantry_milestones_claimed.duplicate(),
		"total_canned": winter_pantry_total_canned,
	}


func _check_winter_pantry_milestones() -> Array[Dictionary]:
	var summary: Dictionary = get_winter_pantry_summary()
	var pct: int = int(summary.get("readiness_pct", 0))
	var newly_unlocked: Array[Dictionary] = []

	if pct >= 25 and not winter_pantry_milestones_claimed.has(25):
		winter_pantry_milestones_claimed.append(25)
		add_rainbow_buttons(8)
		add_crown_progress(6)
		var msg25: String = "★ Зимняя кладовая (25%): Первые полочки! Черничный дарит +8 пуговок!"
		EventBus.toast_message.emit(msg25)
		newly_unlocked.append({"tier": 25, "buttons": 8, "crown": 6, "toast": msg25})

	if pct >= 50 and not winter_pantry_milestones_claimed.has(50):
		winter_pantry_milestones_claimed.append(50)
		add_rainbow_buttons(12)
		add_crown_progress(8)
		add_villager_hearts("blueberry_popuh", 1)
		record_day_stat("hearts_gained", 1)
		var msg50: String = "★ Зимняя кладовая (50%): Тёплая кладовая! Открыт ежедневный Зимний паёк и +25% бонус блюд зимой!"
		EventBus.toast_message.emit(msg50)
		newly_unlocked.append({"tier": 50, "buttons": 12, "crown": 8, "toast": msg50})

	if pct >= 75 and not winter_pantry_milestones_claimed.has(75):
		winter_pantry_milestones_claimed.append(75)
		add_rainbow_buttons(15)
		add_crown_progress(12)
		add_villager_hearts("swamp_master", 1)
		add_villager_hearts("gnezdyuh", 1)
		record_day_stat("hearts_gained", 2)
		var msg75: String = "★ Зимняя кладовая (75%): Запас на всю деревню! Ягодное совещание ликует!"
		EventBus.toast_message.emit(msg75)
		newly_unlocked.append({"tier": 75, "buttons": 15, "crown": 12, "toast": msg75})

	if pct >= 100 and not winter_pantry_milestones_claimed.has(100):
		winter_pantry_milestones_claimed.append(100)
		add_rainbow_buttons(25)
		add_crown_progress(20)
		add_villager_hearts("blueberry_popuh", 1)
		add_villager_hearts("snezhik", 1)
		add_villager_hearts("swamp_master", 1)
		record_day_stat("hearts_gained", 3)
		var msg100: String = "♛ Великий Зимний Запас (100%)! Попухово и 10 новичков переживут любую вьюгу! Открыт пир «Нового муха»!"
		EventBus.toast_message.emit(msg100)
		newly_unlocked.append({"tier": 100, "buttons": 25, "crown": 20, "toast": msg100})

	return newly_unlocked


func stock_winter_pantry_from_inventory(cat_id: String, item_id: String = "") -> Dictionary:
	var cat: Dictionary = {}
	for c: Dictionary in get_winter_pantry_categories():
		if str(c.get("id", "")) == cat_id:
			cat = c
			break
	if cat.is_empty():
		return {"ok": false, "reason": "unknown_category", "cat_id": cat_id, "msg": "Неизвестная полка кладовой."}

	var accepted: Array = cat.get("accepted_items", []) as Array if typeof(cat.get("accepted_items", [])) == TYPE_ARRAY else []
	var chosen_id: String = item_id
	if chosen_id.is_empty():
		for raw_id: Variant in accepted:
			var cand_id: String = str(raw_id)
			if get_item_count(cand_id) > 0:
				chosen_id = cand_id
				break
	elif not accepted.has(chosen_id):
		return {"ok": false, "reason": "item_not_accepted", "cat_id": cat_id, "item_id": chosen_id, "msg": "Этот продукт подходит для другой полки кладовой!"}

	if chosen_id.is_empty() or get_item_count(chosen_id) <= 0:
		return {"ok": false, "reason": "no_item", "cat_id": cat_id, "item_id": chosen_id, "msg": "В корзинке пока нет подходящих припасов для этой полки!"}

	if not remove_item(chosen_id, 1):
		return {"ok": false, "reason": "remove_failed", "cat_id": cat_id, "item_id": chosen_id, "msg": "Не удалось переложить припас в кладовую."}

	var new_stock: int = int(winter_pantry_stocks.get(cat_id, 0)) + 1
	winter_pantry_stocks[cat_id] = new_stock
	add_rainbow_buttons(4)
	change_fluffiness(6)
	add_crown_progress(2)

	var newly_unlocked: Array[Dictionary] = _check_winter_pantry_milestones()
	var readiness_pct: int = int(get_winter_pantry_summary().get("readiness_pct", 0))
	EventBus.winter_pantry_updated.emit()
	EventBus.culinary_updated.emit()

	if newly_unlocked.is_empty():
		var idef: Dictionary = DataRegistry.get_item(chosen_id)
		var iname: String = DataRegistry.loc(str(idef.get("name_key", chosen_id)))
		EventBus.toast_message.emit("◆ В кладовую уложено: %s (%d/%d) · +4 пуг., +6 пух" % [iname, new_stock, WINTER_PANTRY_SHELF_GOAL])

	return {
		"ok": true,
		"cat_id": cat_id,
		"item_id": chosen_id,
		"new_stock": new_stock,
		"goal": WINTER_PANTRY_SHELF_GOAL,
		"buttons": 4,
		"readiness_pct": readiness_pct,
		"newly_unlocked": newly_unlocked,
	}


func record_winter_canning(cat_id: String, stars: int, send_to_pantry: bool = true) -> Dictionary:
	var cat: Dictionary = {}
	for c: Dictionary in get_winter_pantry_categories():
		if str(c.get("id", "")) == cat_id:
			cat = c
			break
	if cat.is_empty():
		return {"ok": false, "reason": "unknown_category", "cat_id": cat_id, "msg": "Неизвестная полка кладовой."}

	var s: int = clampi(stars, 1, 3)
	winter_pantry_total_canned += 1
	_inc_year_stat("dishes", 1)

	var prod_item_id: String = str(cat.get("canning_item_id", "amber_berry_jam"))
	dish_best_stars[prod_item_id] = maxi(get_dish_best_stars(prod_item_id), s)
	if DataRegistry.recipes_by_id.has(prod_item_id) and not crafted_recipes.has(prod_item_id):
		crafted_recipes.append(prod_item_id)

	var units: int = 2 if s >= 3 else 1
	if send_to_pantry:
		winter_pantry_stocks[cat_id] = int(winter_pantry_stocks.get(cat_id, 0)) + units
	else:
		add_item(prod_item_id, 1, true)

	var btn: int = 3 + s * 2
	var crown: int = 2 + s
	var fluff: int = 6 + s * 3
	add_rainbow_buttons(btn)
	add_crown_progress(crown)
	change_fluffiness(fluff)

	var newly_unlocked: Array[Dictionary] = _check_winter_pantry_milestones()
	var readiness_pct: int = int(get_winter_pantry_summary().get("readiness_pct", 0))
	EventBus.winter_pantry_updated.emit()
	EventBus.culinary_updated.emit()

	if newly_unlocked.is_empty():
		var idef: Dictionary = DataRegistry.get_item(prod_item_id)
		var pname: String = DataRegistry.loc(str(idef.get("name_key", prod_item_id)))
		var qlabel: String = get_dish_quality_label(s)
		if send_to_pantry:
			EventBus.toast_message.emit("★ Заготовка в кладовую: %s (%s, +%d) · +%d пуг." % [pname, qlabel, units, btn])
		else:
			EventBus.toast_message.emit("★ Заготовлено в корзинку: %s (%s) · +%d пуг." % [pname, qlabel, btn])

	return {
		"ok": true,
		"cat_id": cat_id,
		"item_id": prod_item_id,
		"stars": s,
		"units_added": units,
		"send_to_pantry": send_to_pantry,
		"buttons": btn,
		"crown": crown,
		"readiness_pct": readiness_pct,
		"newly_unlocked": newly_unlocked,
	}


func claim_winter_pantry_ration() -> Dictionary:
	var summary: Dictionary = get_winter_pantry_summary()
	var readiness_pct: int = int(summary.get("readiness_pct", 0))
	var today_idx: int = int(TimeSystem.total_days)
	if readiness_pct < 50:
		return {
			"ok": false,
			"reason": "not_ready",
			"readiness_pct": readiness_pct,
			"msg": "Заполни Зимнюю кладовую хотя бы на 50%, чтобы открыть ежедневный паёк!",
		}
	if winter_pantry_last_ration_day == today_idx:
		return {
			"ok": false,
			"reason": "already_claimed",
			"readiness_pct": readiness_pct,
			"msg": "Сегодняшний паёк из Зимней кладовой уже получен!",
		}

	winter_pantry_last_ration_day = today_idx
	var is_feast: bool = readiness_pct >= 100
	var msg: String = ""
	var gift_item: String = ""
	var btn_gain: int = 0

	if is_feast:
		hunger = 100.0
		energy = 100.0
		change_fluffiness(100)
		btn_gain = 8
		add_rainbow_buttons(btn_gain)
		add_villager_hearts("blueberry_popuh", 1)
		add_villager_hearts("snezhik", 1)
		add_villager_hearts("swamp_master", 1)
		record_day_stat("hearts_gained", 3)
		gift_item = "autumn_savory_jelly"
		add_item(gift_item, 1, true)
		msg = "❄ Пир «Нового муха» из Великой Кладовой! Полные силы, +8 пуг. и подарки друзьям!"
	else:
		restore_hunger(45.0)
		restore_energy(35.0)
		change_fluffiness(24)
		gift_item = "amber_berry_jam"
		add_item(gift_item, 1, true)
		msg = "♥ Тёплый паёк из Зимней кладовой! +45 сытости, +24 пух и баночка варенья!"

	EventBus.toast_message.emit(msg)
	_emit_needs()
	EventBus.winter_pantry_updated.emit()
	EventBus.culinary_updated.emit()

	return {
		"ok": true,
		"is_feast": is_feast,
		"readiness_pct": readiness_pct,
		"gift_item": gift_item,
		"buttons": btn_gain,
		"msg": msg,
	}
