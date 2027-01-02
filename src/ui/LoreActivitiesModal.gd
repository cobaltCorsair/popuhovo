class_name LoreActivitiesModal
extends Control

## Canon Lore Activities Storybook Hub («Хроники Попухово») ([L]).
## Handcrafted 16-bit carved wood, birch-scroll, and parchment storybook modal delivering 4 canon activities:
## - Tab 0 (TAB_PUHPIX):  Детективная доска «Пух-Пикс» (Agent Dale Puhpuher, 4 clues, red yarn board)
## - Tab 1 (TAB_THEATER): Живой 16-битный Театр на Театральной (3 canon 4-act plays, singing flowers, spotlights)
## - Tab 2 (TAB_LIBRARY): Библиотека сказок Ларна и Снежикопедия, Попуховый словарь (со звуками!),
##                        и Доска «Имя из самоцветов»
## - Tab 3 (TAB_FASHION): «Журнал попушковых мод» (live wardrobe cover mockup) + карикатура про Лечебного

const TAB_PUHPIX := 0
const TAB_THEATER := 1
const TAB_LIBRARY := 2
const TAB_FASHION := 3

const LIB_SUB_BOOKS := 0
const LIB_SUB_DICT := 1
const LIB_SUB_GEMS := 2

const PANEL_SIZE := Vector2(980.0, 612.0)

# Canon Activity 16-bit Icons
const TEX_PUHPIX_BADGE: Texture2D = preload("res://assets/original/icons/icon_puhpix_badge.png")
const TEX_THEATER_POSTER: Texture2D = preload("res://assets/original/icons/icon_theater_poster.png")
const TEX_LARN_STORYBOOK: Texture2D = preload("res://assets/original/icons/icon_larn_storybook.png")
const TEX_RAINBOW_BTN: Texture2D = preload("res://assets/original/icons/icon_rainbow_button.png")
const TEX_AMETHYST: Texture2D = preload("res://assets/original/icons/icon_amethyst_gem.png")
const TEX_CRYSTAL: Texture2D = preload("res://assets/original/icons/icon_rock_crystal.png")
const TEX_GARNET: Texture2D = preload("res://assets/original/icons/icon_garnet_gem.png")
const TEX_RAINBOW_PEBBLE: Texture2D = preload("res://assets/original/icons/rainbow_pebble.png")
const TEX_RIVER_PEARL: Texture2D = preload("res://assets/original/icons/river_pearl.png")

# Supporting Popuhovo Icons
const TEX_GAZETTE: Texture2D = preload("res://assets/original/icons/icon_puh_gazette.png")
const TEX_FLUTE: Texture2D = preload("res://assets/original/icons/tool_pocket_flute.png")
const TEX_CLUE_BLUEBERRY: Texture2D = preload("res://assets/original/icons/berry_blueberry.png")
const TEX_CLUE_BASKET: Texture2D = preload("res://assets/original/icons/berry_strawberry.png")
const TEX_CLUE_FLUFF: Texture2D = preload("res://assets/original/ui/icon_hud_fluff.png")
const TEX_CLUE_NOTE: Texture2D = preload("res://assets/original/icons/clue_poem.png")
const TEX_CLUE_SNOWFLAKE: Texture2D = preload("res://assets/original/icons/clue_snowflake.png")

# Handcrafted 16-bit Inset Backdrops & Sprites
const TEX_DALE_PORTRAIT: Texture2D = preload("res://assets/original/ui/portrait_agent_puhpuher.png")
const TEX_CORKBOARD_BG: Texture2D = preload("res://assets/original/ui/puhpix_corkboard_bg.png")
const TEX_PUHPIX_SEAL: Texture2D = preload("res://assets/original/ui/puhpix_center_seal.png")
const TEX_THEATER_BG: Texture2D = preload("res://assets/original/ui/lore_theater_stage_bg.png")
const TEX_THEATER_MASKS: Texture2D = preload("res://assets/original/ui/theater_masks_emblem.png")
const TEX_THEATER_FLOWERS: Array[Texture2D] = [
	preload("res://assets/original/ui/theater_flower_0.png"),
	preload("res://assets/original/ui/theater_flower_1.png"),
	preload("res://assets/original/ui/theater_flower_2.png"),
	preload("res://assets/original/ui/theater_flower_3.png"),
	preload("res://assets/original/ui/theater_flower_4.png"),
]
const TEX_GEM_PLAQUE_BG: Texture2D = preload("res://assets/original/ui/gem_mosaic_plaque_bg.png")
const TEX_FASHION_COVER_BG: Texture2D = preload("res://assets/original/ui/lore_fashion_cover_bg.png")

# Stage Actor 16-bit Sprites / Portraits
const TEX_ACTOR_LARN_ANIM: Texture2D = preload("res://assets/original/sprites/species/larn_anim_sheet.png")
const TEX_ACTOR_OTSI_ANIM: Texture2D = preload("res://assets/original/sprites/species/otsi_anim_sheet.png")
const TEX_ACTOR_SWAMP: Texture2D = preload("res://assets/original/sprites/species/swamp_master_48x64.png")
const TEX_ACTOR_GNEZDYUH: Texture2D = preload("res://assets/original/ui/portrait_gnezdyuh.png")
const TEX_ACTOR_GNEZDYUH_BLINK: Texture2D = preload("res://assets/original/ui/portrait_gnezdyuh_blink.png")
const TEX_ACTOR_GNEZDYUH_TALK: Texture2D = preload("res://assets/original/ui/portrait_gnezdyuh_talk.png")
const TEX_ACTOR_SNEZHIK: Texture2D = preload("res://assets/original/ui/portrait_snezhik.png")
const TEX_ACTOR_SNEZHIK_BLINK: Texture2D = preload("res://assets/original/ui/portrait_snezhik_blink.png")
const TEX_ACTOR_SNEZHIK_TALK: Texture2D = preload("res://assets/original/ui/portrait_snezhik_talk.png")
const TEX_ACTOR_STRAWBERRY: Texture2D = preload("res://assets/original/ui/portrait_strawberry_popuh.png")
const TEX_ACTOR_STRAWBERRY_BLINK: Texture2D = preload("res://assets/original/ui/portrait_strawberry_popuh_blink.png")
const TEX_ACTOR_STRAWBERRY_TALK: Texture2D = preload("res://assets/original/ui/portrait_strawberry_popuh_talk.png")
const TEX_ACTOR_PLAYER: Texture2D = preload("res://assets/original/ui/portrait_player_baby.png")
const TEX_ACTOR_PLAYER_BLINK: Texture2D = preload("res://assets/original/ui/portrait_player_baby_blink.png")
const TEX_ACTOR_PLAYER_TALK: Texture2D = preload("res://assets/original/ui/portrait_player_baby_talk.png")
const TEX_ACTOR_PLAYER_GOLD: Texture2D = preload("res://assets/original/ui/portrait_player_gold.png")
const TEX_ACTOR_PLAYER_GOLD_BLINK: Texture2D = preload("res://assets/original/ui/portrait_player_gold_blink.png")
const TEX_ACTOR_PLAYER_GOLD_TALK: Texture2D = preload("res://assets/original/ui/portrait_player_gold_talk.png")

# Native Popuhovo Carved Wood, Parchment & Birch-Scroll UI Textures
const TEX_CELL_NORMAL: Texture2D = preload("res://assets/original/ui/cal_cell_normal.png")
const TEX_CELL_FESTIVAL: Texture2D = preload("res://assets/original/ui/cal_cell_festival.png")
const TEX_CELL_BIRTHDAY: Texture2D = preload("res://assets/original/ui/cal_cell_birthday.png")
const TEX_CELL_TODAY: Texture2D = preload("res://assets/original/ui/cal_cell_today.png")

const TEX_DARKPILL_NORMAL: Texture2D = preload("res://assets/original/ui/ui_hud_darkpill_normal.png")
const TEX_DARKPILL_HOVER: Texture2D = preload("res://assets/original/ui/ui_hud_darkpill_hover.png")
const TEX_DARKPILL_PRESSED: Texture2D = preload("res://assets/original/ui/ui_hud_darkpill_pressed.png")

const TEX_PILL_NORMAL: Texture2D = preload("res://assets/original/ui/ui_hud_pill_normal.png")
const TEX_PILL_HOVER: Texture2D = preload("res://assets/original/ui/ui_hud_pill_hover.png")
const TEX_PILL_PRESSED: Texture2D = preload("res://assets/original/ui/ui_hud_pill_pressed.png")

const TEX_BTN_NORMAL: Texture2D = preload("res://assets/original/ui/ui_btn_normal.png")
const TEX_BTN_HOVER: Texture2D = preload("res://assets/original/ui/ui_btn_hover.png")
const TEX_BTN_PRESSED: Texture2D = preload("res://assets/original/ui/ui_btn_pressed.png")
const TEX_BTN_DISABLED: Texture2D = preload("res://assets/original/ui/ui_btn_disabled.png")

const TEX_BTN_COMPACT_NORMAL: Texture2D = preload("res://assets/original/ui/ui_btn_compact_normal.png")
const TEX_BTN_COMPACT_HOVER: Texture2D = preload("res://assets/original/ui/ui_btn_compact_hover.png")
const TEX_BTN_COMPACT_PRESSED: Texture2D = preload("res://assets/original/ui/ui_btn_compact_pressed.png")
const TEX_BTN_COMPACT_DISABLED: Texture2D = preload("res://assets/original/ui/ui_btn_compact_disabled.png")

const TEX_PORTRAIT_WREATH: Texture2D = preload("res://assets/original/ui/ui_portrait_wreath.png")

const BLOCKING_SIBLINGS: Array[String] = [
	"TitleMenu",
	"PauseMenu",
	"JournalModal",
	"DialogueBox",
	"PuhflixOverlay",
	"SalonWardrobeModal",
	"MinigamesModal",
	"GreenhouseGardenModal",
	"PostboxModal",
	"AlbumModal",
	"CalendarModal",
	"EndlessHubModal",
	"PhotoModeOverlay",
	"SwampMasterModal",
	"DragonCastleModal",
	"WanderingTraderModal",
	"CauldronModal",
	"BuildModeOverlay",
	"CouncilModal",
	"PuhVestnikModal",
	"SchoolLessonModal",
	"BelyashMinigameOverlay",
	"OrchestraModal",
]

# ── Feature 1: 4 Canon Puh-Pix Clues ──
const PUHPIX_CLUES: Array[Dictionary] = [
	{
		"id": "clue_footprints",
		"title": "Черничные следы у ручейка",
		"hint": "У берега Волшебного пруда",
		"dale_note": "«Свежая черничная пыльца на мокрой гальке! Кто-то спешил от Волшебного пруда с полными лапками ягод.»",
		"icon": TEX_CLUE_BLUEBERRY,
		"pin_col": Color("#d9363e"),
	},
	{
		"id": "clue_berry_basket",
		"title": "Пустая корзинка ягод",
		"hint": "Рядом с Оранжереей",
		"dale_note": "«Плетёная корзинка у Оранжереи пахнет спелой клубникой... И на дне — крошка от слоёного пирога!»",
		"icon": TEX_CLUE_BASKET,
		"pin_col": Color("#e05336"),
	},
	{
		"id": "clue_bush_fluff",
		"title": "Клочок пуха в терновнике",
		"hint": "У Терновой чащи на юго-востоке",
		"dale_note": "«Прядь мягчайшего пуха на ветке терновника. Любопытный попушок заглядывал за границу тропинки!»",
		"icon": TEX_CLUE_FLUFF,
		"pin_col": Color("#cc2b49"),
	},
	{
		"id": "clue_wigwam_note",
		"title": "Записка про Чёрный вигвам",
		"hint": "Возле Вигвама добрых духов",
		"dale_note": "«Странное послание на берёсте возле Вигвама добрых духов: „Тайный чай подают там, где шепчут совы и пахнет пирогом“!»",
		"icon": TEX_CLUE_NOTE,
		"pin_col": Color("#c82a34"),
	},
]

# ── Feature 2: 3 Canon Theater Plays & 3 Spotlight Themes ──
const SPOTLIGHT_THEMES: Array[Dictionary] = [
	{
		"id": "warm_gold",
		"label": "Тёплый золотой",
		"sky_top": Color("#1b1a36"),
		"sky_bot": Color("#3c2a42"),
		"beam_a": Color(1.0, 0.86, 0.44, 0.24),
		"beam_b": Color(1.0, 0.68, 0.34, 0.18),
		"bulb": Color("#ffe27a"),
		"star": Color("#fff4c4"),
	},
	{
		"id": "star_sapphire",
		"label": "Звёздный сапфир",
		"sky_top": Color("#0e1738"),
		"sky_bot": Color("#213b6e"),
		"beam_a": Color(0.54, 0.80, 1.0, 0.26),
		"beam_b": Color(0.76, 0.66, 1.0, 0.20),
		"bulb": Color("#9ce2ff"),
		"star": Color("#d8f2ff"),
	},
	{
		"id": "strawberry_dawn",
		"label": "Клубничный рассвет",
		"sky_top": Color("#38162c"),
		"sky_bot": Color("#75304c"),
		"beam_a": Color(1.0, 0.62, 0.74, 0.25),
		"beam_b": Color(1.0, 0.86, 0.56, 0.20),
		"bulb": Color("#ffb6c8"),
		"star": Color("#ffe0ec"),
	},
]

const THEATER_PLAYS: Array[Dictionary] = [
	{
		"id": "play_otsi_larn_4acts",
		"title": "Опера об Оци и Ларне",
		"subtitle": "4 акта · Главный хит Театральной",
		"blurb": "Прыжки вокруг косички, признание в любви слаще клубники, жаркая интрига и танец с тенями!",
		"acts": [
			"Акт I: Оци весело бегает вокруг своей косички, а Ларн восторженно хлопает крылышками!",
			"Акт II: «Пипипипипи! Я люблю тебя больше, чем клубнику!» — гремит признание на весь зал!",
			"Акт III: Интрига! Ларн прикладывает лапку к сердцу и клянётся, что ни с кем не пушился!",
			"Акт IV: Главный танец с тенями под цветочный хор и торжественная раздача сладких подарков!",
		],
		"melodies": [
			[523.25, 659.25, 783.99, 659.25],
			[783.99, 880.0, 987.77, 1046.50, 1318.51],
			[440.0, 415.30, 440.0, 523.25],
			[523.25, 659.25, 783.99, 1046.50, 1318.51],
		],
	},
	{
		"id": "play_gnezdyuh_dome",
		"title": "Сказка о Тёплом Куполе Гнездюха",
		"subtitle": "4 акта · Уютная мистерия",
		"blurb": "Как заботливый Гнездюх, Хозяин болот и хор малышей зажгли над Попухово Тёплый купол.",
		"acts": [
			"Акт I: Подул северный ветерок — малыши-пушочки нырнули греться под большой хвост Гнездюха!",
			"Акт II: Хозяин Болот принёс лунного мха и заварил ароматный кофе в медном котелке!",
			"Акт III: Вся деревня хором пропела «Пухпухпуууух!» — и над лугом засиял Тёплый купол!",
			"Акт IV: Под золотым сводом расцвели поющие цветы и началось большое ягодное чаепитие!",
		],
		"melodies": [
			[392.0, 440.0, 523.25, 440.0],
			[440.0, 523.25, 587.33, 659.25],
			[523.25, 659.25, 783.99, 987.77],
			[659.25, 783.99, 880.0, 1046.50],
		],
	},
	{
		"id": "play_super_snezh",
		"title": "Подвиг Супер-Снежа",
		"subtitle": "4 акта · Комедия про плащик",
		"blurb": "Смелая Снежинка в алом плащике спасает праздничный пирог... и слегка запутывается в ветке!",
		"acts": [
			"Акт I: Снежинка надевает геройский алый плащик — пропавший пирог зовёт Супер-Снежа!",
			"Акт II: Героический прыжок! Ой... плащик зацепился за ветку и закрутил Супер-Снежа юлой!",
			"Акт III: Поющие цветы и попушки хохочут до слёз и бережно распутывают узелок на плащике!",
			"Акт IV: Пирог спасён, плащик развевается как надо, а Супер-Снеж получает медаль из безе!",
		],
		"melodies": [
			[587.33, 739.99, 880.0, 1174.66],
			[880.0, 783.99, 698.46, 587.33, 783.99],
			[659.25, 783.99, 659.25, 880.0],
			[587.33, 739.99, 880.0, 1174.66, 1479.98],
		],
	},
]

# ── Feature 7A: 5 Canon Books (Larn for Otselotik + Snezhikopedia) ──
const LARN_BOOKS: Array[Dictionary] = [
	{
		"id": "book_larn_3",
		"short_title": "3 года · Как появились попушки",
		"full_title": "Как появились попушки",
		"author_tag": "Сказки Ларна для Оцелотика · 3 года",
		"icon": TEX_LARN_STORYBOOK,
		"body": "Когда мир был ещё совсем новым, облачка любили спускаться к лесным полянкам и слушать, как зреет земляника. Одно самое мягкое облачко так залюбовалось ягодным лугом, что чихнуло золотой пыльцой — и рассыпалось на крошечных пушистых малышей с крылышками.\n\nЛарн всегда добавлял в конце этой сказки: «Первые попушки не умели говорить длинных слов, зато сразу научились обниматься и греть озябшие лапки. Оттого на лугу, где живёт попушок, даже ночью становится чуть теплее».",
	},
	{
		"id": "book_larn_7",
		"short_title": "7 лет · Попушок у белочки",
		"full_title": "Попушок в гостях у белочки",
		"author_tag": "Сказки Ларна для Оцелотика · 7 лет",
		"icon": TEX_LARN_STORYBOOK,
		"body": "Однажды любопытный попушок залетел в дупло к запасливой белочке. Та как раз пересчитывала фундук и сушёную малину и сначала нахмурилась: «Не растрепли мои орешки!» Но гость бережно вытер пылинку хвостом, свил из мха подушечку и спел тихое «Мух-мух».\n\nБелочка растаяла, достала самый сладкий орех и призналась, что в большом лесу трудно всё хранить в одиночку. С тех пор у каждого дупла в Попухово висит узелок с ягодами — для случайного пушистого путника.",
	},
	{
		"id": "book_larn_10",
		"short_title": "10 лет · Попушок и Хозяин болот",
		"full_title": "Попушок и Хозяин болот",
		"author_tag": "Сказки Ларна для Оцелотика · 10 лет",
		"icon": TEX_LARN_STORYBOOK,
		"body": "В десятый год Оцелотику захотелось сказку пострашнее — про туманные Волшебные болота. И Ларн рассказал о рогатом Хозяине болот, которого все считали суровым, пока один храбрый попушок не заснул прямо у него между ветвистыми рогами.\n\nХозяин болот боялся пошевелиться до самого рассвета, чтобы не разбудить малыша, а утром сварил ему чашку ароматного кофе с мятой. Так деревня узнала: за высоким туманным Барьером бьётся самое доброе сердце на свете.",
	},
	{
		"id": "book_larn_13",
		"short_title": "13 лет · Попушок и король",
		"full_title": "Попушок и король",
		"author_tag": "Сказки Ларна для Оцелотика · 13 лет",
		"icon": TEX_LARN_STORYBOOK,
		"body": "В тринадцать лет сказки становятся глубже. В этой истории король большой страны потерял покой: корона казалась ему слишком тяжёлой, а советы мудрецов — слишком холодными. Ночью на его подоконник опустился маленький попушок с серой веточкой вместо короны.\n\n«Золото блестит только тогда, когда его согревают друзья», — пропищал малыш и протянул королю тёплую черничную булочку. На рассвете король отменил скучные указы и объявил праздник пирогов — а Оцелотик пообещал Ларну править точно так же.",
	},
	{
		"id": "book_snezhikopedia",
		"short_title": "Тайная рукопись · Снежикопедия",
		"full_title": "Снежикопедия · Тайная рукопись Попухово",
		"author_tag": "Особый трактат о снежиках и пушёности",
		"icon": TEX_CLUE_SNOWFLAKE,
		"body": "«Статья I. О природе снежиков: истинный снежик носит во лбу лучистую звёздочку и никогда не теряет мягкости, если ест спелые ягоды вперемешку с кашами и пирогами (помни правило трёх плодов!).\n\nСтатья II. О трепушении: если попушок забыл про гребешок и корытце с мятной пеной, шёрстка топорщится, а голос срывается на ворчливое „Трррпух!“. Лечится мгновенно: тёплой водой, заботой и добрым словом.\n\nСтатья III. Постскриптум на полях: никогда не прячь от Снежинки её звёздочку — и никогда не спорь со снежиком о том, какой пирог вкуснее: клубничный всегда прав!»",
	},
]

# ── Feature 7B: 8 Authentic Canon Tonal Dictionary Phrases ──
const POPUH_DICTIONARY: Array[Dictionary] = [
	{
		"id": "phrase_strawberry_love",
		"phrase": "Пипипипипи!",
		"meaning": "«Я люблю тебя больше, чем клубнику!»",
		"note": "Самое сердечное признание в Попухово (звонкий восходящий перелив)",
		"freqs": [783.99, 880.0, 987.77, 1046.50, 1318.51],
		"step": 0.085,
		"is_trepuh": false,
		"is_altar": false,
	},
	{
		"id": "phrase_pies",
		"phrase": "Мух-мух!",
		"meaning": "«Мы ждём пирогов!»",
		"note": "Дружный уютный клич перед полдником у пекарни и в замке Оци",
		"freqs": [440.0, 523.25, 440.0, 587.33],
		"step": 0.13,
		"is_trepuh": false,
		"is_altar": false,
	},
	{
		"id": "phrase_warm_dome",
		"phrase": "Пухпухпуууух!",
		"meaning": "«Включение Тёплого купола!»",
		"note": "Плавный густой аккорд, пробуждающий защитное тепло над деревней",
		"freqs": [392.0, 493.88, 587.33, 783.99, 987.77],
		"step": 0.125,
		"is_trepuh": false,
		"is_altar": false,
	},
	{
		"id": "phrase_thanks",
		"phrase": "Мухмумух!",
		"meaning": "«Спасибо!»",
		"note": "Тёплая благодарность за угощение, расчёску или подарок",
		"freqs": [523.25, 659.25, 587.33, 783.99],
		"step": 0.11,
		"is_trepuh": false,
		"is_altar": false,
	},
	{
		"id": "phrase_sneeze",
		"phrase": "Пухпчхи!",
		"meaning": "«Чихание от пыльцы»",
		"note": "Щекотливый луговой чих — после него вокруг разлетаются золотые искорки",
		"freqs": [659.25, 739.99, 1174.66, 523.25],
		"step": 0.08,
		"is_trepuh": false,
		"is_altar": false,
	},
	{
		"id": "phrase_trepuh_grumble",
		"phrase": "Трррпух!",
		"meaning": "«Ворчание трепуха»",
		"note": "Хрипловатое бурчание, когда шёрстка спуталась и срочно пора в корытце",
		"freqs": [246.94, 220.0, 196.0],
		"step": 0.12,
		"is_trepuh": true,
		"is_altar": false,
	},
	{
		"id": "phrase_lullaby",
		"phrase": "Минь-минь, пух-пух",
		"meaning": "«Колыбельная от страшных сказок»",
		"note": "Тихий вечерний напев Гнездюха, отгоняющий любые ночные тревоги",
		"freqs": [659.25, 587.33, 523.25, 440.0, 523.25],
		"step": 0.16,
		"is_trepuh": false,
		"is_altar": false,
	},
	{
		"id": "phrase_altar_melody",
		"phrase": "Динь, тинь нянининь, мухмух, пухпух!",
		"meaning": "«Активация Попухового алтаря!»",
		"note": "Древняя священная мелодия Попухово — спой её, чтобы пробудить Алтарь!",
		"freqs": [523.25, 659.25, 783.99, 987.77, 1046.50, 880.0, 987.77, 1318.51],
		"step": 0.105,
		"is_trepuh": false,
		"is_altar": true,
	},
]

# ── Feature 7C: 5 Gem Colors for «Имя из самоцветов» ──
const GEM_SPECS: Array[Dictionary] = [
	{
		"id": "amethyst",
		"label": "Аметист",
		"icon": TEX_AMETHYST,
		"color": Color("#c486ff"),
		"hi": Color("#f3dcff"),
		"rim": Color("#642b9e"),
		"rainbow": false,
	},
	{
		"id": "pearl",
		"label": "Жемчуг",
		"icon": TEX_RIVER_PEARL,
		"color": Color("#f5eef8"),
		"hi": Color("#ffffff"),
		"rim": Color("#9f90b8"),
		"rainbow": false,
	},
	{
		"id": "garnet",
		"label": "Гранат",
		"icon": TEX_GARNET,
		"color": Color("#ef5268"),
		"hi": Color("#ffc2cc"),
		"rim": Color("#8c192b"),
		"rainbow": false,
	},
	{
		"id": "crystal",
		"label": "Хрусталь",
		"icon": TEX_CRYSTAL,
		"color": Color("#8ce8ff"),
		"hi": Color("#e8fbff"),
		"rim": Color("#2a7da0"),
		"rainbow": false,
	},
	{
		"id": "rainbow",
		"label": "Радужный",
		"icon": TEX_RAINBOW_PEBBLE,
		"color": Color("#ffd95c"),
		"hi": Color("#fff8d6"),
		"rim": Color("#9e5c14"),
		"rainbow": true,
	},
]

# ── Feature 4: Fallback Seasonal Headlines & Fashion Themes ──
const SEASON_FASHION_HEADLINES: Dictionary = {
	"spring": "Весенние веночки, мята и шёлковый пух!",
	"summer": "Ягодный шик под Тёплым куполом!",
	"autumn": "Золотые плащики и грибные береты!",
	"winter": "Северное сияние и тёплые шарфики!",
}

const FALLBACK_FASHION_THEMES: Array[Dictionary] = [
	{
		"title": "Клубничный гламур",
		"tips": "Ягодные бантики, румянец звёздочками и самая пушистая укладка после салона «Пухмух»!",
		"reward_buttons": 3,
	},
	{
		"title": "Королевский приём у Ларна и Оци",
		"tips": "Золотые ленточки, бархатные накидки и искорки драконьего очага покоряют подиум!",
		"reward_buttons": 3,
	},
	{
		"title": "Лесной уют и мятный шик",
		"tips": "Грибной берет, венок из первоцветов или листик клёна — естественная красота Попухово!",
		"reward_buttons": 3,
	},
	{
		"title": "Звёздный вечер на Театральной",
		"tips": "Круглые золотые очки, сияющая аура и загадочный блеск для премьеры оперы!",
		"reward_buttons": 3,
	},
]

const WARDROBE_SLOT_LABELS: Dictionary = {
	"head": "Голова",
	"neck": "Шея",
	"face": "Лицо",
	"aura": "Аура",
}


# ==============================================================================
# CUSTOM ANIMATED 16-BIT CANVASES
# ==============================================================================

## Animated 16-bit Detective Portrait of Агент Дейл Пухпухер (clicking makes him hop & chirp!).
class AgentDalePortrait extends Control:
	var _clock: float = 0.0
	var _hop_timer: float = 0.0
	var is_excited: bool = false

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		custom_minimum_size = Vector2(76, 76)
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_clock = randf() * 3.0

	func trigger_react() -> void:
		_hop_timer = 0.55
		queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				AudioSystem.play_chirp("agent_puhpuher")
				trigger_react()
				accept_event()

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_clock += delta
		if _hop_timer > 0.0:
			_hop_timer = maxf(0.0, _hop_timer - delta)
		queue_redraw()

	func _draw() -> void:
		var c := size * 0.5
		if c.x < 8.0 or c.y < 8.0:
			return
		var hop := 0.0
		if _hop_timer > 0.0:
			hop = -sin((1.0 - _hop_timer / 0.55) * PI) * 5.0
		var bob := sin(_clock * (4.4 if is_excited else 2.2)) * 1.15
		var rad := minf(c.x, c.y) - 2.0

		# Rich dark-walnut & antique-gold circular medallion frame
		draw_circle(c + Vector2(1.0, 2.0), rad, Color(0.12, 0.05, 0.02, 0.36))
		draw_circle(c, rad, Color("#341d10"))
		draw_circle(c, rad - 1.5, Color("#c99438") if not is_excited else Color("#e4b34a"))
		draw_circle(c, rad - 4.0, Color("#56321b"))
		draw_circle(c, rad - 5.5, Color("#efe0bf"))
		# Subtle warm interior spotlight glow behind Agent Dale
		draw_circle(c + Vector2(0.0, -2.0), rad - 10.0, Color(1.0, 0.94, 0.78, 0.65 if is_excited else 0.42))
		draw_arc(c, rad - 2.5, 0.0, TAU, 36, Color("#f7d882"), 1.2)
		if is_excited:
			var pulse_a := 0.35 + 0.35 * sin(_clock * 4.5)
			draw_arc(c, rad + 0.5, 0.0, TAU, 36, Color(1.0, 0.88, 0.42, pulse_a), 1.6)

		# Hand-crafted 16-bit Agent Dale Puhpuher portrait sprite
		var draw_dim := (rad - 4.0) * 1.94
		var spr_rect := Rect2(
			roundf(c.x - draw_dim * 0.5),
			roundf(c.y - draw_dim * 0.5 + bob + hop),
			roundf(draw_dim),
			roundf(draw_dim)
		)
		draw_texture_rect(TEX_DALE_PORTRAIT, spr_rect, false)

		# Delicate rising pixel coffee-steam puffs near the mug (left side of sprite)
		var mug_top := Vector2(spr_rect.position.x + draw_dim * 0.13, spr_rect.position.y + draw_dim * 0.56)
		for si in range(3):
			var sp := fmod(_clock * 0.72 + float(si) * 0.33, 1.0)
			var sx := floorf(mug_top.x + sin(sp * TAU + float(si) * 1.4) * 2.4)
			var sy := floorf(mug_top.y - sp * 15.0)
			var sa := sin(sp * PI) * 0.78
			var puff_w := 2.0 if sp > 0.55 else 3.0
			draw_rect(Rect2(sx, sy, puff_w, 2.0), Color(1.0, 0.97, 0.90, sa))


## Corkboard background canvas with hand-crafted 16-bit oak & cork backdrop,
## layered shaded crimson detective yarn, pulsing wax seal, and celebration sparkles!
class PuhPixCorkboardCanvas extends Control:
	var clue_found_flags: Array[bool] = [false, false, false, false]
	var can_solve: bool = false
	var _clock: float = 0.0
	var _particles: Array[Dictionary] = []

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip_contents = true

	func trigger_celebration() -> void:
		var c := size * 0.5
		if c.x < 10.0:
			c = Vector2(450.0, 170.0)
		var cols: Array[Color] = [
			Color("#ffd852"),
			Color("#ff6b7a"),
			Color("#8ce2ff"),
			Color("#a8f08c"),
			Color("#d8a4ff"),
		]
		for i in range(28):
			var ang := randf() * TAU
			var spd := randf_range(55.0, 165.0)
			_particles.append({
				"pos": c + Vector2(randf_range(-16.0, 16.0), randf_range(-16.0, 16.0)),
				"vel": Vector2(cos(ang) * spd, sin(ang) * spd - 35.0),
				"life": 0.0,
				"max_life": randf_range(0.95, 1.65),
				"col": cols[i % cols.size()],
				"r": randf_range(3.0, 5.5),
			})
		queue_redraw()

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_clock += delta
		for i in range(_particles.size() - 1, -1, -1):
			var p: Dictionary = _particles[i]
			p["life"] = float(p["life"]) + delta
			if float(p["life"]) >= float(p["max_life"]):
				_particles.remove_at(i)
			else:
				var pos: Vector2 = p["pos"]
				var vel: Vector2 = p["vel"]
				vel.y += 120.0 * delta
				p["pos"] = pos + vel * delta
				p["vel"] = vel
		queue_redraw()

	static func get_clue_pin_points(board_size: Vector2) -> Array[Vector2]:
		var w := board_size.x
		var h := board_size.y
		var card_w := 328.0
		var card_h := 122.0
		var pad_x := 22.0
		var pad_y := 18.0
		return [
			Vector2(pad_x + card_w * 0.5, pad_y + 2.0),
			Vector2(w - pad_x - card_w * 0.5, pad_y + 2.0),
			Vector2(pad_x + card_w * 0.5, h - pad_y - card_h + 2.0),
			Vector2(w - pad_x - card_w * 0.5, h - pad_y - card_h + 2.0),
		]

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if w < 20.0 or h < 20.0:
			return

		# Hand-crafted 16-bit carved dark-oak & warm honey corkboard backdrop
		draw_texture_rect(TEX_CORKBOARD_BG, Rect2(Vector2.ZERO, size), false)

		var center := Vector2(w * 0.5, h * 0.5)
		var pin_points: Array[Vector2] = get_clue_pin_points(size)

		# Realistic shaded crimson detective yarn curving from all 4 clue pushpins to center socket
		for i in range(4):
			var p0: Vector2 = pin_points[i]
			var found: bool = clue_found_flags[i] if i < clue_found_flags.size() else false
			var mid: Vector2 = (
				Vector2(lerpf(p0.x, center.x, 0.72), p0.y - 4.0)
				if i < 2
				else Vector2(lerpf(p0.x, center.x, 0.54), p0.y + 10.0)
			)
			var shadow_col := Color(0.14, 0.05, 0.02, 0.38 if found else 0.24)
			var outer_col := Color("#78121c") if found else Color(0.42, 0.15, 0.16, 0.72)
			var core_col := Color("#e83d4a") if found else Color(0.68, 0.28, 0.30, 0.66)
			var steps := 18
			var pts: PackedVector2Array = PackedVector2Array()
			pts.resize(steps + 1)
			for s in range(steps + 1):
				var t := float(s) / float(steps)
				var inv := 1.0 - t
				pts[s] = (inv * inv) * p0 + (2.0 * inv * t) * mid + (t * t) * center
			for s in range(steps):
				draw_line(pts[s] + Vector2(1.5, 2.5), pts[s + 1] + Vector2(1.5, 2.5), shadow_col, 3.4)
			for s in range(steps):
				draw_line(pts[s], pts[s + 1], outer_col, 3.4)
			for s in range(steps):
				draw_line(pts[s], pts[s + 1], core_col, 1.4)

		# Pulsing golden ring & stardust glints inside/around center crimson socket when ready to solve!
		if can_solve:
			var pulse := 0.5 + 0.5 * sin(_clock * 3.8)
			var ring_r := 53.0 + sin(_clock * 3.8) * 3.5
			draw_circle(center, ring_r, Color(1.0, 0.86, 0.36, 0.16 + 0.10 * pulse))
			draw_arc(center, ring_r + 3.0, 0.0, TAU, 40, Color(1.0, 0.88, 0.42, 0.62 + 0.30 * pulse), 2.2)
			draw_arc(center, ring_r + 8.0, 0.0, TAU, 40, Color(1.0, 0.94, 0.68, 0.28 + 0.22 * pulse), 1.2)
			for gi in range(6):
				var ang := _clock * 0.85 + float(gi) * TAU / 6.0
				var gp := center + Vector2(cos(ang) * (ring_r + 11.0), sin(ang) * (ring_r + 11.0))
				var ga := 0.45 + 0.55 * (0.5 + 0.5 * sin(_clock * 5.2 + float(gi) * 1.4))
				var gcol := Color(1.0, 0.95, 0.65, ga)
				draw_rect(Rect2(floorf(gp.x) - 1.0, floorf(gp.y) - 4.0, 2.0, 8.0), gcol)
				draw_rect(Rect2(floorf(gp.x) - 4.0, floorf(gp.y) - 1.0, 8.0, 2.0), gcol)

		# Center ornate ruby-and-gold detective wax seal centered cleanly in the painted socket
		var seal_sc := (1.0 + sin(_clock * 3.2) * 0.045) if can_solve else (1.0 + sin(_clock * 1.6) * 0.015)
		var seal_rot := (sin(_clock * 2.1) * 0.055) if can_solve else 0.0
		var seal_sz := 78.0
		draw_circle(center + Vector2(2.0, 3.0), seal_sz * 0.44 * seal_sc, Color(0.14, 0.04, 0.03, 0.36))
		draw_set_transform(center, seal_rot, Vector2(seal_sc, seal_sc))
		draw_texture_rect(TEX_PUHPIX_SEAL, Rect2(-seal_sz * 0.5, -seal_sz * 0.5, seal_sz, seal_sz), false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Celebration sparkles
		for p: Dictionary in _particles:
			var prog := clampf(float(p["life"]) / maxf(0.01, float(p["max_life"])), 0.0, 1.0)
			var a := 1.0 - prog * prog
			var col: Color = p["col"]
			col.a = a
			var pp: Vector2 = p["pos"]
			var r: float = float(p["r"])
			draw_rect(Rect2(pp.x - r * 0.4, pp.y - r, r * 0.8, r * 2.0), col)
			draw_rect(Rect2(pp.x - r, pp.y - r * 0.4, r * 2.0, r * 0.8), col)


## Foreground overlay drawing crisp 3D-shaded crimson/gold pushpins & yarn loops on each clue card rim.
class PuhPixPinsOverlay extends Control:
	var clue_found_flags: Array[bool] = [false, false, false, false]

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		if size.x < 20.0 or size.y < 20.0:
			return
		var center := size * 0.5
		var pin_points: Array[Vector2] = PuhPixCorkboardCanvas.get_clue_pin_points(size)
		for i in range(4):
			var p: Vector2 = pin_points[i]
			var found: bool = clue_found_flags[i] if i < clue_found_flags.size() else false
			var dir := (center - p).normalized()
			var loop_end := p + dir * 10.0
			var outer_col := Color("#78121c") if found else Color(0.42, 0.15, 0.16, 0.76)
			var core_col := Color("#e83d4a") if found else Color(0.68, 0.28, 0.30, 0.68)

			# Small yarn loop visibly wrapping around the pushpin neck
			draw_arc(p + Vector2(0.0, 1.5), 5.8, 0.0, TAU, 16, outer_col, 2.6)
			draw_line(p + Vector2(0.0, 1.5), loop_end, outer_col, 3.0)
			draw_line(p + Vector2(0.0, 1.5), loop_end, core_col, 1.2)

			# 3D-shaded crimson & antique-gold pushpin with cast shadow onto parchment
			draw_circle(p + Vector2(2.4, 4.0), 6.2, Color(0.14, 0.06, 0.02, 0.34))
			draw_line(p + Vector2(0.0, 2.5), p + Vector2(0.6, 7.2), Color("#59422f"), 2.0)
			draw_circle(p + Vector2(0.0, 1.6), 6.3, Color("#46240c"))
			draw_circle(p + Vector2(0.0, 1.3), 5.1, Color("#d49c36"))
			draw_circle(p + Vector2(-0.8, 0.4), 3.6, Color("#f5d272"))
			draw_circle(p + Vector2(0.0, -1.7), 6.1, Color("#420910"))
			draw_circle(p + Vector2(0.0, -1.9), 5.0, Color("#c21f2e") if found else Color("#942830"))
			draw_circle(p + Vector2(-1.2, -3.1), 3.0, Color("#ef525e") if found else Color("#bd4a52"))
			draw_rect(Rect2(floorf(p.x - 3.0), floorf(p.y - 5.0), 2.0, 2.0), Color("#fff6ec"))


## Live Animated 16-bit Theater Stage with velvet curtains, toggleable spotlights,
## 5 swaying singing talking flowers, animated canon actors across 4 acts, and finale confetti!
class LiveTheaterStageCanvas extends Control:
	const STAGE_REF_ORIGIN := Vector2(430.0, 200.0)

	var spotlight_index: int = 0
	var selected_play_id: String = "play_otsi_larn_4acts"
	var is_playing: bool = false
	var current_act: int = 0
	var act_progress: float = 0.0

	# Persistent volumetric 3D animation rigs for every theater cast member
	var rig_otsi: Popushok3DAnimator.TurnRig
	var rig_larn: Popushok3DAnimator.TurnRig
	var rig_swamp: Popushok3DAnimator.TurnRig
	var rig_gnezdyuh: Popushok3DAnimator.TurnRig
	var rig_snezhik: Popushok3DAnimator.TurnRig
	var rig_strawberry: Popushok3DAnimator.TurnRig
	var rig_player: Popushok3DAnimator.TurnRig

	var _clock: float = 0.0
	var _act_t: float = 0.0
	var _confetti: Array[Dictionary] = []

	var _last_play_id: String = ""
	var _last_is_playing: bool = false
	var _last_act: int = -1
	var _player_is_gold: bool = false
	var _player_species_synced: bool = false

	# One-shot beat triggers within each act
	var _cue_a_fired: bool = false
	var _cue_b_fired: bool = false
	var _cue_c_fired: bool = false

	# Stepped actor offsets (relative to stage cx & base_y) and animation state
	var _otsi_off: Vector2 = Vector2(-84.0, -40.0)
	var _otsi_alt: float = 0.0
	var _otsi_row: int = 0
	var _otsi_frame: int = 0
	var _otsi_mode: String = "idle"

	var _larn_off: Vector2 = Vector2(84.0, -41.0)
	var _larn_alt: float = 0.0
	var _larn_row: int = 0
	var _larn_frame: int = 0
	var _larn_mode: String = "idle"

	var _gnez_off: Vector2 = Vector2(-88.0, -30.0)
	var _gnez_alt: float = 0.0
	var _gnez_mode: String = "idle"
	var _gnez_talking: bool = false

	var _swamp_off: Vector2 = Vector2(88.0, -38.0)
	var _swamp_alt: float = 0.0
	var _swamp_frame: int = 0
	var _swamp_mode: String = "idle"

	var _player_off: Vector2 = Vector2(0.0, -24.0)
	var _player_alt: float = 0.0
	var _player_mode: String = "idle"
	var _player_talking: bool = false

	var _snezh_off: Vector2 = Vector2(0.0, -30.0)
	var _snezh_alt: float = 0.0
	var _snezh_mode: String = "idle"
	var _snezh_talking: bool = false

	var _straw_off: Vector2 = Vector2(-124.0, -24.0)
	var _straw_alt: float = 0.0
	var _straw_mode: String = "idle"
	var _straw_talking: bool = false

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip_contents = true
		rig_otsi = Popushok3DAnimator.TurnRig.new("otsi", 1.0)
		rig_larn = Popushok3DAnimator.TurnRig.new("larn", -1.0)
		rig_swamp = Popushok3DAnimator.TurnRig.new("swamp_master", -1.0)
		rig_gnezdyuh = Popushok3DAnimator.TurnRig.new("gnezdyuh", 1.0)
		rig_snezhik = Popushok3DAnimator.TurnRig.new("snezhik", 1.0)
		rig_strawberry = Popushok3DAnimator.TurnRig.new("strawberry_popuh", 1.0)
		rig_player = Popushok3DAnimator.TurnRig.new("player_baby", 1.0)
		var all_rigs: Array[Popushok3DAnimator.TurnRig] = [
			rig_otsi,
			rig_larn,
			rig_swamp,
			rig_gnezdyuh,
			rig_snezhik,
			rig_strawberry,
			rig_player,
		]
		for r: Popushok3DAnimator.TurnRig in all_rigs:
			r.auto_face_velocity = false
		_on_scene_state_changed()

	func _sync_player_rig_species() -> void:
		var gold: bool = FluffSystem.is_gold_crown()
		if (not _player_species_synced) or (gold != _player_is_gold):
			_player_species_synced = true
			_player_is_gold = gold
			if rig_player != null:
				rig_player.apply_species_palette("player_gold" if gold else "player_baby")

	func _clear_all_rig_motion() -> void:
		var all_rigs: Array[Popushok3DAnimator.TurnRig] = [
			rig_otsi,
			rig_larn,
			rig_swamp,
			rig_gnezdyuh,
			rig_snezhik,
			rig_strawberry,
			rig_player,
		]
		for r: Popushok3DAnimator.TurnRig in all_rigs:
			if r != null:
				r.last_pos = Vector2.INF
				r.vel = Vector2.ZERO
				r.spin_remaining = 0.0

	func _on_scene_state_changed() -> void:
		var play_changed: bool = (selected_play_id != _last_play_id)
		var play_started: bool = (not _last_is_playing and is_playing)
		var play_ended: bool = (_last_is_playing and not is_playing)

		_last_play_id = selected_play_id
		_last_is_playing = is_playing
		_last_act = current_act
		_act_t = 0.0
		_cue_a_fired = false
		_cue_b_fired = false
		_cue_c_fired = false

		if play_changed or play_started or play_ended:
			_clear_all_rig_motion()

		match selected_play_id:
			"play_gnezdyuh_dome":
				if not is_playing:
					_gnez_off = Vector2(-88.0, -30.0)
					_gnez_alt = 0.0
					_gnez_mode = "walk"
					_gnez_talking = false
					_player_off = Vector2(0.0, -24.0)
					_player_alt = 0.0
					_player_mode = "walk"
					_player_talking = false
					_swamp_off = Vector2(88.0, -38.0)
					_swamp_alt = 0.0
					_swamp_mode = "idle"
					rig_gnezdyuh.set_facing(1.0, 0.56)
					rig_player.set_facing(1.0, 0.34)
					rig_swamp.set_facing(-1.0, 0.52)
					if play_changed:
						rig_gnezdyuh.trigger_hop_squash(0.88, 1.13)
						rig_player.trigger_hop_squash(0.86, 1.16)
				else:
					match current_act:
						0:
							_gnez_off = Vector2(-94.0, -30.0)
							_player_off = Vector2(18.0, -24.0)
							_swamp_off = Vector2(92.0, -38.0)
							rig_gnezdyuh.set_facing(1.0, 1.46)
							rig_gnezdyuh.trigger_hop_squash(0.84, 1.18)
							rig_player.set_facing(-1.0, 1.48)
							rig_player.trigger_hop_squash(0.84, 1.18)
							rig_swamp.set_facing(-1.0, 0.56)
						1:
							rig_swamp.set_facing(-1.0, 0.60)
							rig_swamp.trigger_hop_squash(0.88, 1.14)
							rig_gnezdyuh.set_facing(1.0, 1.46)
							rig_gnezdyuh.trigger_hop_squash(0.86, 1.15)
							rig_player.set_facing(1.0, 1.48)
							rig_player.trigger_hop_squash(0.84, 1.18)
						2:
							rig_gnezdyuh.set_facing(1.0, 1.44)
							rig_gnezdyuh.trigger_hop_squash(0.82, 1.22)
							rig_player.set_facing(-1.0, 1.44)
							rig_player.trigger_hop_squash(0.80, 1.24)
							rig_swamp.set_facing(-1.0, 0.54)
							rig_swamp.trigger_hop_squash(0.88, 1.14)
						3:
							rig_gnezdyuh.trigger_spin(1.0, 1.0, 9.2)
							rig_player.trigger_spin(1.0, -1.0, 10.2)
							rig_swamp.set_facing(1.0, 0.46)
							rig_swamp.trigger_hop_squash(0.84, 1.18)
			"play_super_snezh":
				if not is_playing:
					_snezh_off = Vector2(0.0, -30.0)
					_snezh_alt = 4.0
					_snezh_mode = "fly"
					_snezh_talking = false
					_straw_off = Vector2(-124.0, -24.0)
					_straw_alt = 0.0
					_straw_mode = "sing"
					_straw_talking = false
					_player_off = Vector2(124.0, -24.0)
					_player_alt = 0.0
					_player_mode = "sing"
					_player_talking = false
					rig_snezhik.set_facing(1.0, 0.58)
					rig_strawberry.set_facing(1.0, 1.38)
					rig_player.set_facing(-1.0, 1.38)
					if play_changed:
						rig_snezhik.trigger_hop_squash(0.85, 1.17)
				else:
					match current_act:
						0:
							_snezh_off = Vector2(0.0, -30.0)
							_straw_off = Vector2(-124.0, -24.0)
							_player_off = Vector2(124.0, -24.0)
							rig_snezhik.trigger_spin(1.0, 1.0, 8.8)
							rig_strawberry.set_facing(1.0, 1.44)
							rig_strawberry.trigger_hop_squash(0.86, 1.16)
							rig_player.set_facing(-1.0, 1.44)
							rig_player.trigger_hop_squash(0.86, 1.16)
						1:
							rig_snezhik.trigger_spin(2.0, 1.0, 8.8)
							rig_strawberry.set_facing(1.0, 1.46)
							rig_strawberry.trigger_hop_squash(0.84, 1.18)
							rig_player.set_facing(-1.0, 1.46)
							rig_player.trigger_hop_squash(0.84, 1.18)
						2:
							rig_snezhik.spin_remaining = 0.0
							rig_snezhik.set_facing(-1.0, 1.38)
							rig_snezhik.trigger_hop_squash(1.16, 0.86)
							rig_strawberry.set_facing(1.0, 1.48)
							rig_strawberry.trigger_hop_squash(0.86, 1.15)
							rig_player.set_facing(-1.0, 1.48)
							rig_player.trigger_hop_squash(0.86, 1.15)
						3:
							rig_snezhik.trigger_spin(1.0, 1.0, 8.6)
							rig_strawberry.trigger_spin(1.0, 1.0, 9.6)
							rig_player.trigger_spin(1.0, -1.0, 9.6)
			_:
				if not is_playing:
					_otsi_off = Vector2(-84.0, -40.0)
					_otsi_alt = 0.0
					_otsi_row = 0
					_otsi_frame = 0
					_otsi_mode = "idle"
					_larn_off = Vector2(84.0, -41.0)
					_larn_alt = 0.0
					_larn_row = 0
					_larn_frame = 0
					_larn_mode = "idle"
					rig_otsi.set_facing(1.0, 0.52)
					rig_larn.set_facing(-1.0, 0.52)
					if play_changed:
						rig_otsi.trigger_hop_squash(0.89, 1.12)
						rig_larn.trigger_hop_squash(0.89, 1.12)
				else:
					match current_act:
						0:
							_otsi_off = Vector2(-42.0, -40.0)
							_larn_off = Vector2(82.0, -41.0)
							rig_otsi.set_facing(-1.0, 0.62)
							rig_otsi.trigger_hop_squash(0.84, 1.18)
							rig_larn.set_facing(-1.0, 0.58)
							rig_larn.trigger_hop_squash(0.86, 1.16)
						1:
							rig_otsi.set_facing(1.0, 0.56)
							rig_otsi.trigger_hop_squash(0.88, 1.14)
							rig_larn.set_facing(-1.0, 0.56)
							rig_larn.trigger_hop_squash(0.90, 1.12)
						2:
							rig_otsi.set_facing(-1.0, 0.62)
							rig_otsi.trigger_hop_squash(0.84, 1.18)
							rig_larn.set_facing(-1.0, 0.58)
							rig_larn.trigger_hop_squash(0.84, 1.18)
						3:
							rig_otsi.trigger_spin(1.0, 1.0, 9.2)
							rig_larn.trigger_spin(1.0, -1.0, 9.2)

	func trigger_finale_confetti() -> void:
		var w := maxf(size.x, 860.0)
		var cols: Array[Color] = [
			Color("#ffd856"),
			Color("#ff6f91"),
			Color("#7ee2ff"),
			Color("#a2f086"),
			Color("#d89eff"),
			Color("#ffb866"),
		]
		for i in range(44):
			_confetti.append({
				"pos": Vector2(randf_range(76.0, w - 76.0), randf_range(16.0, 88.0)),
				"vel": Vector2(randf_range(-42.0, 42.0), randf_range(28.0, 82.0)),
				"life": 0.0,
				"max_life": randf_range(1.4, 2.4),
				"col": cols[i % cols.size()],
				"w": randf_range(4.0, 7.0),
				"h": randf_range(3.0, 5.0),
				"phase": randf() * TAU,
			})
		queue_redraw()

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_clock += delta
		_sync_player_rig_species()
		_step_stage_choreography(delta)
		for i in range(_confetti.size() - 1, -1, -1):
			var cf: Dictionary = _confetti[i]
			cf["life"] = float(cf["life"]) + delta
			if float(cf["life"]) >= float(cf["max_life"]):
				_confetti.remove_at(i)
			else:
				var p: Vector2 = cf["pos"]
				var v: Vector2 = cf["vel"]
				var sway := sin(_clock * 6.0 + float(cf["phase"])) * 24.0
				cf["pos"] = p + Vector2(v.x + sway, v.y) * delta
		queue_redraw()

	func _step_stage_choreography(delta: float) -> void:
		if selected_play_id != _last_play_id or is_playing != _last_is_playing or current_act != _last_act:
			_on_scene_state_changed()
		_act_t += delta
		var t: float = _clock

		match selected_play_id:
			"play_gnezdyuh_dome":
				_step_play_warm_dome(delta, t)
			"play_super_snezh":
				_step_play_super_snezh(delta, t)
			_:
				_step_play_otsi_larn(delta, t)

	func _step_play_otsi_larn(delta: float, t: float) -> void:
		if is_playing:
			match current_act:
				0:
					# Act I: Otsi runs joyfully around his braid in smooth 3D turns; Larn claps/sways tracking Otsi!
					var o_ang: float = _act_t * 4.4
					if _act_t < 1.15:
						_otsi_off = Vector2(-72.0 + cos(o_ang) * 36.0, -40.0 + sin(o_ang) * 3.0)
						_otsi_alt = absf(sin(_act_t * 10.5)) * 4.0
						_otsi_row = 1
						_otsi_frame = int(floor(t * 7.2)) % 4
						_otsi_mode = "run"
						var tan_x: float = -sin(o_ang)
						if absf(tan_x) > 0.08:
							rig_otsi.set_facing(tan_x, 0.62)
					else:
						if not _cue_a_fired:
							_cue_a_fired = true
							rig_otsi.trigger_hop_squash(0.84, 1.18)
						_otsi_off = _otsi_off.lerp(Vector2(-68.0, -40.0), clampf(delta * 9.0, 0.0, 1.0))
						_otsi_alt = 0.0
						_otsi_row = 3
						_otsi_frame = 0 if _act_t < 1.35 else 2
						_otsi_mode = "hop"
						rig_otsi.set_facing(1.0, 0.50)

					var l_sway: float = sin(_act_t * 3.8) * 14.0
					_larn_off = Vector2(82.0 + l_sway, -41.0)
					_larn_alt = 0.0
					if _act_t < 0.72:
						_larn_row = 1
						_larn_frame = int(floor(t * 6.0)) % 4
						_larn_mode = "hop"
						rig_larn.set_facing(-1.0, 0.60)
					elif _act_t < 1.12:
						if not _cue_b_fired:
							_cue_b_fired = true
							rig_larn.trigger_hop_squash(0.85, 1.16)
						_larn_row = 2
						_larn_frame = 1 if _act_t < 0.90 else 2
						_larn_mode = "sing"
						rig_larn.set_facing(1.0, 0.44)
					else:
						if not _cue_c_fired:
							_cue_c_fired = true
							rig_larn.trigger_hop_squash(0.86, 1.15)
						_larn_row = 2
						_larn_frame = 2 if _act_t < 1.34 else 3
						_larn_mode = "hop"
						rig_larn.set_facing(-1.0, 0.56)
				1:
					# Act II: Confession — Otsi presents sweet berry pie, Larn reads glowing chronicle beneath hearts!
					var u: float = clampf(_act_t / 0.42, 0.0, 1.0)
					var eu: float = u * u * (3.0 - 2.0 * u)
					_otsi_off = Vector2(lerpf(-76.0, -46.0, eu), -40.0)
					_larn_off = Vector2(lerpf(82.0, 46.0, eu), -41.0)
					_otsi_alt = 0.0
					_larn_alt = 0.0
					_otsi_row = 2
					_otsi_frame = int(floor(t * 2.4)) % 4
					_larn_row = 3
					_larn_frame = int(floor(t * 2.0)) % 4
					_otsi_mode = "sing"
					_larn_mode = "sing"
					if _act_t < 1.05:
						rig_otsi.set_facing(1.0, 0.56)
						rig_larn.set_facing(-1.0, 0.56)
					else:
						if not _cue_a_fired:
							_cue_a_fired = true
							rig_otsi.trigger_hop_squash(0.88, 1.13)
							rig_larn.trigger_hop_squash(0.90, 1.11)
						rig_otsi.set_facing(1.0, 0.42)
						rig_larn.set_facing(-1.0, 0.42)
				2:
					# Act III: Dramatic intrigue — smooth cylindrical turn away & earnest frost-magic defense!
					var u2: float = clampf(_act_t / 0.38, 0.0, 1.0)
					var eu2: float = u2 * u2 * (3.0 - 2.0 * u2)
					_otsi_off = Vector2(lerpf(-52.0, -96.0, eu2), -40.0)
					_otsi_alt = 0.0
					_otsi_row = 3
					_otsi_frame = 0 if fmod(t, 1.2) < 0.62 else 1
					_otsi_mode = "hop" if _act_t < 0.55 else "idle"
					if _act_t < 1.08:
						rig_otsi.set_facing(-1.0, 0.64)
					else:
						if not _cue_a_fired:
							_cue_a_fired = true
							rig_otsi.trigger_hop_squash(0.88, 1.14)
						rig_otsi.set_facing(1.0, 0.52)

					_larn_off = Vector2(lerpf(62.0, 54.0, eu2) + sin(t * 9.0) * 2.5, -42.0)
					_larn_alt = 0.0
					var frost_seq: Array[int] = [1, 2, 3, 2]
					_larn_row = 2
					_larn_frame = frost_seq[int(floor(t * 3.0)) % 4]
					_larn_mode = "hop"
					if _act_t > 0.55 and _act_t < 0.96:
						rig_larn.set_facing(1.0, 0.44)
					else:
						rig_larn.set_facing(-1.0, 0.58)
				3:
					# Act IV: Shadow dance waltz with synchronized 360-degree 3D spins & grand courtly bow!
					if _act_t < 1.02:
						var sw: float = sin(_act_t * 4.4)
						_otsi_off = Vector2(-46.0 + sw * 26.0, -42.0)
						_larn_off = Vector2(46.0 - sw * 26.0, -43.0)
						_otsi_alt = absf(sin(_act_t * 6.5)) * 5.0
						_larn_alt = absf(cos(_act_t * 6.5)) * 5.0
						_otsi_row = 1
						_otsi_frame = int(floor(t * 6.4)) % 4
						_larn_row = 1
						_larn_frame = int(floor(t * 6.0)) % 4
						_otsi_mode = "run"
						_larn_mode = "run"
						if not rig_otsi.is_spinning():
							rig_otsi.set_facing(cos(_act_t * 4.4), 0.58)
						if not rig_larn.is_spinning():
							rig_larn.set_facing(-cos(_act_t * 4.4), 0.58)
					else:
						if not _cue_a_fired:
							_cue_a_fired = true
							rig_otsi.set_facing(1.0, 0.44)
							rig_larn.set_facing(-1.0, 0.44)
							rig_otsi.trigger_hop_squash(1.10, 0.90)
							rig_larn.trigger_hop_squash(1.10, 0.90)
						_otsi_off = _otsi_off.lerp(Vector2(-48.0, -40.0), clampf(delta * 10.0, 0.0, 1.0))
						_larn_off = _larn_off.lerp(Vector2(48.0, -41.0), clampf(delta * 10.0, 0.0, 1.0))
						_otsi_alt = 0.0
						_larn_alt = 0.0
						_otsi_row = 3
						_otsi_frame = 2 if _act_t < 1.28 else 3
						_larn_row = 2
						_larn_frame = 2 if _act_t < 1.30 else 3
						_otsi_mode = "sing"
						_larn_mode = "sing"
		else:
			# Lively curtain-ready idle preview with smooth cylindrical glances
			_otsi_off = Vector2(-84.0 + sin(t * 1.1) * 4.0, -40.0)
			_larn_off = Vector2(84.0 - sin(t * 1.1) * 4.0, -41.0)
			_otsi_alt = 0.0
			_larn_alt = 0.0
			_otsi_row = 0
			_otsi_frame = int(floor(t * 2.0)) % 4
			_larn_row = 0
			_larn_frame = int(floor(t * 1.8 + 1.0)) % 4
			_otsi_mode = "idle"
			_larn_mode = "idle"
			var glance_o: float = 1.0 if sin(t * 0.85) >= -0.45 else -1.0
			var glance_l: float = -1.0 if sin(t * 0.85 + 1.4) >= -0.45 else 1.0
			rig_otsi.set_facing(glance_o, 0.50)
			rig_larn.set_facing(glance_l, 0.50)

		rig_otsi.step(delta, STAGE_REF_ORIGIN + Vector2(_otsi_off.x, _otsi_off.y - _otsi_alt), _otsi_mode)
		rig_larn.step(delta, STAGE_REF_ORIGIN + Vector2(_larn_off.x, _larn_off.y - _larn_alt), _larn_mode)

	func _step_play_warm_dome(delta: float, t: float) -> void:
		if is_playing:
			match current_act:
				0:
					# Act I: Northern breeze — Player runs in Left Side Profile under Gnezdyuh's cozy wing!
					var u: float = clampf(_act_t / 0.65, 0.0, 1.0)
					var eu: float = u * u * (3.0 - 2.0 * u)
					_gnez_off = Vector2(lerpf(-94.0, -58.0, eu), -30.0)
					_gnez_alt = 0.0
					_gnez_mode = "walk" if u < 0.95 else "sing"
					_gnez_talking = u >= 0.65
					rig_gnezdyuh.set_facing(1.0, 1.46 if _act_t < 1.05 else 0.42)

					_player_off = Vector2(lerpf(18.0, -14.0, eu), -24.0)
					_player_alt = 0.0
					_player_mode = "run" if u < 0.85 else "hop"
					_player_talking = u >= 0.75
					rig_player.set_facing(-1.0, 1.48 if _act_t < 0.98 else 0.36)

					_swamp_off = Vector2(92.0 + sin(t * 2.2) * 3.0, -38.0)
					_swamp_alt = 0.0
					_swamp_mode = "walk"
					_swamp_frame = int(floor(t * 4.5)) % 4
					rig_swamp.set_facing(-1.0, 0.56)
				1:
					# Act II: Swamp Master brings steaming lunar-moss coffee; Popushki turn Side Profile right!
					var u1: float = clampf(_act_t / 0.58, 0.0, 1.0)
					var eu1: float = u1 * u1 * (3.0 - 2.0 * u1)
					_swamp_off = Vector2(lerpf(96.0, 66.0, eu1), -38.0)
					_swamp_alt = 0.0
					_swamp_mode = "walk" if u1 < 0.92 else "sing"
					_swamp_frame = int(floor(t * 5.6)) % 4
					rig_swamp.set_facing(-1.0, 0.58)

					_gnez_off = Vector2(lerpf(-66.0, -76.0, eu1), -30.0)
					_gnez_alt = 0.0
					_gnez_mode = "hop"
					_gnez_talking = true
					rig_gnezdyuh.set_facing(1.0, 1.46)

					_player_off = Vector2(lerpf(-14.0, -10.0, eu1), -24.0)
					_player_alt = 0.0
					_player_mode = "hop"
					_player_talking = true
					rig_player.set_facing(1.0, 1.48 if _act_t < 1.12 else 0.44)
				2:
					# Act III: Lifting the Warm Dome! Gnezdyuh & Player soar upward in "fly" mode singing!
					var lift_u: float = clampf(_act_t / 0.60, 0.0, 1.0)
					var lift_e: float = lift_u * lift_u * (3.0 - 2.0 * lift_u)
					_gnez_off = Vector2(-74.0 + sin(_act_t * 3.2) * 8.0, -30.0)
					_gnez_alt = lerpf(2.0, 14.0, lift_e) + sin(t * 6.5) * 3.5
					_gnez_mode = "fly"
					_gnez_talking = true
					rig_gnezdyuh.set_facing(1.0, 1.44 if _act_t < 0.72 else 0.34)

					_player_off = Vector2(sin(_act_t * 3.8) * 10.0, -24.0)
					_player_alt = lerpf(4.0, 20.0, lift_e) + sin(t * 7.2 + 0.8) * 4.0
					_player_mode = "fly"
					_player_talking = true
					if _act_t < 0.52:
						rig_player.set_facing(-1.0, 1.46)
					elif _act_t < 1.02:
						rig_player.set_facing(1.0, 1.46)
					else:
						rig_player.set_facing(1.0, 0.28)

					_swamp_off = Vector2(82.0, -38.0)
					_swamp_alt = 0.0
					_swamp_mode = "sing"
					_swamp_frame = int(floor(t * 5.2)) % 4
					rig_swamp.set_facing(-1.0 if _act_t < 0.90 else 1.0, 0.50)
				3:
					# Act IV: Grand Warm Dome Tea Finale — joyful 360-degree 3D spins!
					if _act_t >= 0.78 and not _cue_a_fired:
						_cue_a_fired = true
						rig_player.trigger_spin(1.0, 1.0, 10.0)
						rig_gnezdyuh.trigger_hop_squash(0.84, 1.18)
						rig_swamp.set_facing(-1.0, 0.54)
					_gnez_off = Vector2(-84.0 + sin(_act_t * 3.0) * 6.0, -30.0)
					_gnez_alt = absf(sin(t * 5.2)) * 5.0
					_gnez_mode = "sing"
					_gnez_talking = true
					if not rig_gnezdyuh.is_spinning():
						rig_gnezdyuh.set_facing(1.0, 0.44 if _act_t > 0.95 else 1.44)

					_player_off = Vector2(sin(_act_t * 4.0) * 12.0, -24.0)
					_player_alt = absf(sin(t * 6.0 + 0.5)) * 7.0
					_player_mode = "hop"
					_player_talking = true
					if not rig_player.is_spinning():
						rig_player.set_facing(1.0, 0.30)

					_swamp_off = Vector2(86.0, -38.0)
					_swamp_alt = 0.0
					_swamp_mode = "hop"
					_swamp_frame = int(floor(t * 5.8)) % 4
		else:
			# Warm Dome idle preview: lively walking/patting and sweeping cleanly through Side Profile!
			_gnez_off = Vector2(-88.0 + sin(t * 1.4) * 8.0, -30.0)
			_gnez_alt = 0.0
			_gnez_mode = "walk"
			_gnez_talking = false
			rig_gnezdyuh.set_facing(1.0, 1.44 if sin(t * 0.95) >= 0.0 else 0.32)

			var p_glide: float = sin(t * 1.25)
			_player_off = Vector2(p_glide * 14.0, -24.0)
			_player_alt = 0.0
			_player_mode = "walk"
			_player_talking = false
			var p_dir: float = cos(t * 1.25)
			if absf(p_dir) > 0.35:
				rig_player.set_facing(p_dir, 1.46)
			else:
				rig_player.set_facing(1.0 if p_glide >= 0.0 else -1.0, 0.25)

			_swamp_off = Vector2(88.0, -38.0)
			_swamp_alt = 0.0
			_swamp_mode = "idle"
			_swamp_frame = int(floor(t * 2.4)) % 4
			rig_swamp.set_facing(-1.0 if sin(t * 0.72) >= -0.45 else 1.0, 0.50)

		rig_gnezdyuh.step(delta, STAGE_REF_ORIGIN + Vector2(_gnez_off.x, _gnez_off.y - _gnez_alt), _gnez_mode)
		rig_swamp.step(delta, STAGE_REF_ORIGIN + Vector2(_swamp_off.x, _swamp_off.y - _swamp_alt), _swamp_mode)
		rig_player.step(delta, STAGE_REF_ORIGIN + Vector2(_player_off.x, _player_off.y - _player_alt), _player_mode)

	func _step_play_super_snezh(delta: float, t: float) -> void:
		if is_playing:
			match current_act:
				0:
					# Act I: Snezhinka dons her heroic crimson cape — 360 reveal spin into heroic takeoff!
					_snezh_off = Vector2(sin(_act_t * 3.0) * 24.0, -30.0)
					var soar_u: float = clampf((_act_t - 0.55) / 0.65, 0.0, 1.0)
					_snezh_alt = lerpf(2.0, 18.0, soar_u * soar_u) + absf(sin(t * 5.0)) * 3.0
					_snezh_mode = "fly"
					_snezh_talking = _act_t >= 0.65
					if not rig_snezhik.is_spinning():
						rig_snezhik.set_facing(1.0, 1.42)

					_straw_off = Vector2(-124.0, -24.0)
					_straw_alt = 0.0
					_straw_mode = "sing"
					_straw_talking = true
					rig_strawberry.set_facing(1.0, 1.44 if _act_t < 1.10 else 0.42)

					_player_off = Vector2(124.0, -24.0)
					_player_alt = 0.0
					_player_mode = "hop"
					_player_talking = true
					rig_player.set_facing(-1.0, 1.44 if _act_t < 1.10 else 0.42)
				1:
					# Act II (spin_act): REAL volumetric 360-degree superhero flight & dizzy spin!
					if not rig_snezhik.is_spinning():
						rig_snezhik.trigger_spin(1.0, 1.0, 8.8)
					_snezh_off = Vector2(sin(_act_t * 5.8) * 44.0, -30.0)
					_snezh_alt = 22.0 + sin(_act_t * 8.5) * 9.0
					_snezh_mode = "fly"
					_snezh_talking = true

					# Strawberry & Player cheer, hop & turn smoothly in 3D watching Super-Snezh zoom overhead!
					_straw_off = Vector2(-124.0 + sin(t * 4.0) * 5.0, -24.0)
					_straw_alt = 0.0
					_straw_mode = "hop"
					_straw_talking = true
					var st_angle: float = 1.46 if _snezh_off.x > -20.0 else 0.36
					rig_strawberry.set_facing(1.0, st_angle)

					_player_off = Vector2(124.0 - sin(t * 4.2) * 5.0, -24.0)
					_player_alt = 0.0
					_player_mode = "hop"
					_player_talking = true
					var pl_angle: float = 1.46 if _snezh_off.x < 20.0 else 0.36
					rig_player.set_facing(-1.0, pl_angle)
				2:
					# Act III: Friends laugh and patter inward to untangle the superhero cape knot!
					var land_u: float = clampf(_act_t / 0.48, 0.0, 1.0)
					var land_e: float = land_u * land_u * (3.0 - 2.0 * land_u)
					_snezh_off = Vector2(sin(_act_t * 3.4) * 10.0, -30.0)
					_snezh_alt = lerpf(18.0, 0.0, land_e)
					_snezh_mode = "hop" if _act_t < 0.65 else "sing"
					_snezh_talking = true
					if _act_t < 0.72:
						rig_snezhik.set_facing(-1.0, 1.38)
					else:
						rig_snezhik.set_facing(1.0, 0.34)

					var help_u: float = clampf(_act_t / 0.62, 0.0, 1.0)
					var help_e: float = help_u * help_u * (3.0 - 2.0 * help_u)
					_straw_off = Vector2(lerpf(-124.0, -72.0, help_e), -24.0)
					_straw_alt = 0.0
					_straw_mode = "walk" if help_u < 0.92 else "sing"
					_straw_talking = true
					rig_strawberry.set_facing(1.0, 1.46)

					_player_off = Vector2(lerpf(124.0, 72.0, help_e), -24.0)
					_player_alt = 0.0
					_player_mode = "walk" if help_u < 0.92 else "sing"
					_player_talking = true
					rig_player.set_facing(-1.0, 1.46)
				3:
					# Act IV: Victory Finale & Golden Meringue Medal — 360-degree victory twirls!
					_snezh_off = Vector2(sin(_act_t * 2.8) * 18.0, -30.0)
					_snezh_alt = 12.0 + absf(sin(t * 5.2)) * 6.0
					_snezh_mode = "fly"
					_snezh_talking = true
					if not rig_snezhik.is_spinning():
						rig_snezhik.set_facing(1.0, 0.54)

					_straw_off = _straw_off.lerp(Vector2(-114.0, -24.0), clampf(delta * 5.0, 0.0, 1.0))
					_straw_alt = absf(sin(t * 5.8)) * 5.0
					_straw_mode = "sing"
					_straw_talking = true
					if not rig_strawberry.is_spinning():
						rig_strawberry.set_facing(1.0, 0.42)

					_player_off = _player_off.lerp(Vector2(114.0, -24.0), clampf(delta * 5.0, 0.0, 1.0))
					_player_alt = absf(sin(t * 5.8 + 0.9)) * 5.0
					_player_mode = "sing"
					_player_talking = true
					if not rig_player.is_spinning():
						rig_player.set_facing(-1.0, 0.42)
		else:
			# Super-Snezh idle preview: smooth cape-fluttering glide with Side Profile turns!
			var glide_x: float = sin(t * 1.9) * 34.0
			var glide_dx: float = cos(t * 1.9)
			_snezh_off = Vector2(glide_x, -30.0)
			_snezh_alt = 4.0 + absf(sin(t * 3.0)) * 4.0
			_snezh_mode = "fly"
			_snezh_talking = false
			if absf(glide_dx) > 0.25:
				rig_snezhik.set_facing(glide_dx, 1.38)
			else:
				rig_snezhik.set_facing(1.0 if glide_x >= 0.0 else -1.0, 0.36)

			_straw_off = Vector2(-124.0, -24.0)
			_straw_alt = 0.0
			_straw_mode = "sing"
			_straw_talking = false
			rig_strawberry.set_facing(1.0, 1.40 if glide_x > -6.0 else 0.40)

			_player_off = Vector2(124.0, -24.0)
			_player_alt = 0.0
			_player_mode = "sing"
			_player_talking = false
			rig_player.set_facing(-1.0, 1.40 if glide_x < 6.0 else 0.40)

		rig_snezhik.step(delta, STAGE_REF_ORIGIN + Vector2(_snezh_off.x, _snezh_off.y - _snezh_alt), _snezh_mode)
		rig_strawberry.step(delta, STAGE_REF_ORIGIN + Vector2(_straw_off.x, _straw_off.y - _straw_alt), _straw_mode)
		rig_player.step(delta, STAGE_REF_ORIGIN + Vector2(_player_off.x, _player_off.y - _player_alt), _player_mode)

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if w < 30.0 or h < 30.0:
			return

		var theme: Dictionary = SPOTLIGHT_THEMES[clampi(spotlight_index, 0, SPOTLIGHT_THEMES.size() - 1)]
		var beam_a: Color = theme["beam_a"]
		var beam_b: Color = theme["beam_b"]
		var star_col: Color = theme["star"]

		# Hand-crafted 16-bit Grand Theater Stage (aspect-preserving cover, zero horizontal stretch)
		var bg_tw: float = maxf(1.0, float(TEX_THEATER_BG.get_width()))
		var bg_th: float = maxf(1.0, float(TEX_THEATER_BG.get_height()))
		var bg_sc: float = maxf(w / bg_tw, h / bg_th)
		var bg_sw: float = w / bg_sc
		var bg_sh: float = h / bg_sc
		draw_texture_rect_region(
			TEX_THEATER_BG,
			Rect2(Vector2.ZERO, size),
			Rect2((bg_tw - bg_sw) * 0.5, (bg_th - bg_sh) * 0.5, bg_sw, bg_sh)
		)

		# Subtle spotlight-themed atmospheric glaze across the open proscenium sky & planks
		var sky_tint := Color(beam_a.r, beam_a.g, beam_a.b, 0.09)
		draw_rect(Rect2(w * 0.14, h * 0.16, w * 0.72, h * 0.68), sky_tint)

		# Layered soft translucent volumetric spotlight cones from upper stage lamps down onto wooden planks
		var sweep_l := sin(_clock * (1.85 if is_playing else 0.72)) * 56.0
		var sweep_r := cos(_clock * (1.55 if is_playing else 0.62)) * 56.0
		var cone_top_y := h * 0.15
		var cone_bot_y := h * 0.84
		var src_l := Vector2(w * 0.30, cone_top_y)
		var src_r := Vector2(w * 0.70, cone_top_y)
		var dst_l := w * 0.39 + sweep_l
		var dst_r := w * 0.61 + sweep_r

		# Outer soft volumetric cones
		draw_colored_polygon(PackedVector2Array([
			src_l + Vector2(-10.0, 0.0),
			src_l + Vector2(10.0, 0.0),
			Vector2(dst_l + 92.0, cone_bot_y),
			Vector2(dst_l - 80.0, cone_bot_y),
		]), Color(beam_a.r, beam_a.g, beam_a.b, beam_a.a * 0.65))
		draw_colored_polygon(PackedVector2Array([
			src_r + Vector2(-10.0, 0.0),
			src_r + Vector2(10.0, 0.0),
			Vector2(dst_r + 80.0, cone_bot_y),
			Vector2(dst_r - 92.0, cone_bot_y),
		]), Color(beam_b.r, beam_b.g, beam_b.b, beam_b.a * 0.65))

		# Brighter inner core beams
		draw_colored_polygon(PackedVector2Array([
			src_l + Vector2(-5.0, 0.0),
			src_l + Vector2(5.0, 0.0),
			Vector2(dst_l + 46.0, cone_bot_y),
			Vector2(dst_l - 42.0, cone_bot_y),
		]), Color(beam_a.r, beam_a.g, beam_a.b, beam_a.a * 0.55))
		draw_colored_polygon(PackedVector2Array([
			src_r + Vector2(-5.0, 0.0),
			src_r + Vector2(5.0, 0.0),
			Vector2(dst_r + 42.0, cone_bot_y),
			Vector2(dst_r - 46.0, cone_bot_y),
		]), Color(beam_b.r, beam_b.g, beam_b.b, beam_b.a * 0.55))

		# Soft glowing spotlight floor pools on honey-oak floorboards
		draw_set_transform(Vector2(dst_l, h * 0.77), 0.0, Vector2(1.0, 0.24))
		draw_circle(Vector2.ZERO, 96.0, Color(beam_a.r, beam_a.g, beam_a.b, 0.22))
		draw_set_transform(Vector2(dst_r, h * 0.77), 0.0, Vector2(1.0, 0.24))
		draw_circle(Vector2.ZERO, 96.0, Color(beam_b.r, beam_b.g, beam_b.b, 0.20))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Drifting golden dust motes shimmering inside the spotlight beams
		for mi in range(18):
			var fm := float(mi)
			var mp := fmod(_clock * (0.24 if is_playing else 0.14) + fm * 0.19, 1.0)
			var beam_cx := lerpf(src_l.x, dst_l, mp) if (mi % 2 == 0) else lerpf(src_r.x, dst_r, mp)
			var mx := floorf(beam_cx + sin(_clock * 1.4 + fm * 2.3) * (16.0 + mp * 44.0))
			var my := floorf(lerpf(cone_top_y + 12.0, cone_bot_y - 10.0, 1.0 - mp))
			var ma := sin(mp * PI) * (0.72 if is_playing else 0.48)
			draw_rect(Rect2(mx, my, 2.0, 2.0), Color(star_col.r, star_col.g, star_col.b, ma))

		# Animated 16-bit Actors standing cleanly on the painted wooden floorboards!
		var base_y := h * 0.77
		_draw_stage_actors(w, base_y)

		# 5 Potted 16-bit Singing Talking Flowers swaying neatly near the lower stage edge!
		var foot_y := h - 35.0
		for fi in range(5):
			var fx := lerpf(w * 0.17, w * 0.83, float(fi) / 4.0)
			_draw_singing_flower(Vector2(fx, foot_y), fi)

		# Finale Confetti Shower
		for cf: Dictionary in _confetti:
			var prog := clampf(float(cf["life"]) / maxf(0.01, float(cf["max_life"])), 0.0, 1.0)
			var col: Color = cf["col"]
			col.a = 1.0 - pow(prog, 2.0)
			var p: Vector2 = cf["pos"]
			draw_rect(Rect2(p.x, p.y, float(cf["w"]), float(cf["h"])), col)

	func _draw_stage_actors(w: float, base_y: float) -> void:
		if selected_play_id != _last_play_id or is_playing != _last_is_playing or current_act != _last_act:
			_on_scene_state_changed()
		var cx: float = w * 0.5
		var t: float = _clock
		var p_front: Texture2D = TEX_ACTOR_PLAYER_GOLD if _player_is_gold else TEX_ACTOR_PLAYER
		var p_blink: Texture2D = TEX_ACTOR_PLAYER_GOLD_BLINK if _player_is_gold else TEX_ACTOR_PLAYER_BLINK
		var p_talk: Texture2D = TEX_ACTOR_PLAYER_GOLD_TALK if _player_is_gold else TEX_ACTOR_PLAYER_TALK

		match selected_play_id:
			"play_gnezdyuh_dome":
				if is_playing and current_act == 0:
					# Soft northern wind streaks gliding behind the cast in Act I
					for wi in range(4):
						var wp: float = fmod(t * 0.95 + float(wi) * 0.27, 1.0)
						var wx: float = cx + 150.0 - wp * 300.0
						var wy: float = base_y - 24.0 - float(wi) * 18.0 + sin(wp * TAU) * 4.0
						var wa: float = sin(wp * PI) * 0.34
						draw_line(Vector2(wx, wy), Vector2(wx + 28.0, wy + 2.0), Color(0.76, 0.92, 1.0, wa), 2.0)

				var dome_glow: bool = is_playing and current_act >= 2
				if dome_glow:
					var dome_scale: float = clampf(_act_t / 0.55, 0.35, 1.0) if current_act == 2 else 1.0
					var r: float = (118.0 + sin(t * 4.0) * 6.0) * dome_scale
					draw_arc(Vector2(cx, base_y + 4.0), r, PI, TAU, 36, Color("#ffd864"), 3.2)
					draw_circle(Vector2(cx, base_y - 30.0), 92.0 * dome_scale, Color(1.0, 0.88, 0.48, 0.14 * dome_scale))

				var gnez_pos := Vector2(cx + _gnez_off.x, base_y + _gnez_off.y - _gnez_alt)
				var swamp_pos := Vector2(cx + _swamp_off.x, base_y + _swamp_off.y - _swamp_alt)
				var player_pos := Vector2(cx + _player_off.x, base_y + _player_off.y - _player_alt)

				Popushok3DAnimator.draw_popushok_3d(
					self,
					TEX_ACTOR_GNEZDYUH,
					gnez_pos,
					Vector2(66.0, 56.0),
					rig_gnezdyuh,
					_gnez_mode,
					{
						"draw_wings": true,
						"draw_paws": true,
						"draw_shadow": true,
						"altitude_px": _gnez_alt,
						"shadow_y_offset": 56.0 * 0.44,
						"is_talking": _gnez_talking,
						"blink_tex": TEX_ACTOR_GNEZDYUH_BLINK,
						"talk_tex": TEX_ACTOR_GNEZDYUH_TALK,
						"slices": 10,
					}
				)
				Popushok3DAnimator.draw_sheet_actor_3d(
					self,
					TEX_ACTOR_SWAMP,
					_swamp_frame,
					0,
					4,
					1,
					swamp_pos,
					Vector2(60.0, 80.0),
					rig_swamp,
					{
						"default_faces_right": true,
						"draw_shadow": true,
						"altitude_px": _swamp_alt,
						"slices": 6,
					}
				)
				Popushok3DAnimator.draw_popushok_3d(
					self,
					p_front,
					player_pos,
					Vector2(54.0, 50.0),
					rig_player,
					_player_mode,
					{
						"draw_wings": true,
						"draw_paws": true,
						"draw_shadow": true,
						"altitude_px": _player_alt,
						"shadow_y_offset": 50.0 * 0.44,
						"is_talking": _player_talking,
						"blink_tex": p_blink,
						"talk_tex": p_talk,
						"slices": 10,
					}
				)
				if is_playing and current_act == 1:
					# Steaming magical coffee cup prop between them
					draw_rect(Rect2(cx + 22.0, base_y - 16.0, 12.0, 12.0), Color("#f6ecda"))
					draw_rect(Rect2(cx + 24.0, base_y - 14.0, 8.0, 3.0), Color("#5c3018"))
					for si in range(3):
						var sp: float = fmod(t * 0.9 + float(si) * 0.33, 1.0)
						var sx: float = floorf(cx + 27.0 + sin(sp * TAU + float(si)) * 3.0)
						var sy: float = floorf(base_y - 18.0 - sp * 16.0)
						draw_rect(Rect2(sx, sy, 2.0, 2.0), Color(1.0, 0.97, 0.88, sin(sp * PI) * 0.80))

			"play_super_snezh":
				var spin_act: bool = is_playing and current_act == 1
				var snezh_pos := Vector2(cx + _snezh_off.x, base_y + _snezh_off.y - _snezh_alt)
				var straw_pos := Vector2(cx + _straw_off.x, base_y + _straw_off.y - _straw_alt)
				var player_pos := Vector2(cx + _player_off.x, base_y + _player_off.y - _player_alt)

				var snezh_on_top: bool = is_playing and (current_act == 1 or current_act == 3)
				if snezh_on_top:
					_draw_super_snezh_audience(straw_pos, player_pos, p_front, p_blink, p_talk)
					_draw_super_snezh_hero(snezh_pos, spin_act)
				else:
					_draw_super_snezh_hero(snezh_pos, spin_act)
					_draw_super_snezh_audience(straw_pos, player_pos, p_front, p_blink, p_talk)

				# Golden meringue medal / pie in Act IV
				if is_playing and current_act == 3:
					var medal_c := Vector2(cx, base_y - 72.0 + sin(t * 5.0) * 4.0)
					draw_circle(medal_c, 15.0, Color(1.0, 0.90, 0.44, 0.24))
					draw_circle(medal_c, 11.0, Color("#ffd852"))
					draw_circle(medal_c, 7.0, Color("#fff5c2"))
					for gi in range(4):
						var gang: float = t * 2.4 + float(gi) * (PI * 0.5)
						var gp: Vector2 = medal_c + Vector2(cos(gang) * 16.0, sin(gang) * 16.0)
						draw_rect(Rect2(floorf(gp.x) - 1.0, floorf(gp.y) - 1.0, 2.0, 2.0), Color("#fffbe0"))

			_:
				# Default / Canon Feature: Opera of Otsi and Larn (4 Acts) with true 3D cylindrical turns!
				var otsi_pos := Vector2(cx + _otsi_off.x, base_y + _otsi_off.y - _otsi_alt)
				var larn_pos := Vector2(cx + _larn_off.x, base_y + _larn_off.y - _larn_alt)

				if is_playing and current_act == 3:
					# Dancing shadow silhouettes swaying behind the waltzing pair
					var sh_sway: float = sin(t * 4.2) * 8.0
					var sh_hop: float = absf(sin(t * 5.2)) * 5.0
					draw_circle(Vector2(cx - 110.0 + sh_sway, base_y - 30.0 - sh_hop), 18.0, Color(0.14, 0.08, 0.24, 0.45))
					draw_circle(Vector2(cx + 110.0 - sh_sway, base_y - 30.0 - sh_hop), 18.0, Color(0.14, 0.08, 0.24, 0.45))

				if is_playing and current_act == 0 and _larn_row == 2 and _larn_frame == 2:
					draw_circle(Vector2(larn_pos.x - 12.0, larn_pos.y - 8.0), 16.0, Color(0.56, 0.90, 1.0, 0.24))
				elif is_playing and current_act == 1:
					draw_circle(Vector2(larn_pos.x + 8.0, larn_pos.y - 4.0), 14.0, Color(0.64, 0.88, 1.0, 0.16 + 0.06 * sin(t * 3.8)))
				elif is_playing and current_act == 2:
					draw_circle(Vector2(larn_pos.x - 10.0, larn_pos.y - 8.0), 15.0 + sin(t * 8.0) * 3.0, Color(0.52, 0.88, 1.0, 0.22))
				elif is_playing and current_act == 3 and _act_t >= 1.02:
					draw_circle(Vector2(larn_pos.x - 10.0, larn_pos.y - 10.0), 18.0, Color(0.58, 0.92, 1.0, 0.24))

				Popushok3DAnimator.draw_sheet_actor_3d(
					self,
					TEX_ACTOR_OTSI_ANIM,
					_otsi_frame,
					_otsi_row,
					4,
					4,
					otsi_pos,
					Vector2(62.0, 82.0),
					rig_otsi,
					{
						"default_faces_right": true,
						"draw_shadow": true,
						"altitude_px": _otsi_alt,
						"slices": 6,
					}
				)
				Popushok3DAnimator.draw_sheet_actor_3d(
					self,
					TEX_ACTOR_LARN_ANIM,
					_larn_frame,
					_larn_row,
					4,
					4,
					larn_pos,
					Vector2(62.0, 82.0),
					rig_larn,
					{
						"default_faces_right": true,
						"draw_shadow": true,
						"altitude_px": _larn_alt,
						"slices": 6,
					}
				)

				# Foreground expressive FX props for Opera acts
				if is_playing and current_act == 1:
					for hi in range(5):
						var hp: float = fmod(t * 0.9 + float(hi) * 0.21, 1.0)
						var hx: float = cx + sin(hp * TAU + float(hi)) * 34.0
						var hy: float = base_y - 28.0 - hp * 76.0
						var hc := Color(0.98, 0.36, 0.52, 1.0 - hp)
						draw_circle(Vector2(hx - 3.0, hy), 3.2, hc)
						draw_circle(Vector2(hx + 3.0, hy), 3.2, hc)
						draw_colored_polygon(PackedVector2Array([
							Vector2(hx - 6.0, hy + 1.0),
							Vector2(hx + 6.0, hy + 1.0),
							Vector2(hx, hy + 8.0),
						]), hc)
				elif is_playing and current_act == 2:
					draw_rect(Rect2(larn_pos.x + 34.0, larn_pos.y - 34.0 - rig_larn.hop_px, 4.0, 14.0), Color("#ffd852"))
					draw_rect(Rect2(larn_pos.x + 34.0, larn_pos.y - 16.0 - rig_larn.hop_px, 4.0, 4.0), Color("#ffd852"))

	func _draw_super_snezh_audience(
		straw_pos: Vector2,
		player_pos: Vector2,
		p_front: Texture2D,
		p_blink: Texture2D,
		p_talk: Texture2D
	) -> void:
		Popushok3DAnimator.draw_popushok_3d(
			self,
			TEX_ACTOR_STRAWBERRY,
			straw_pos,
			Vector2(54.0, 50.0),
			rig_strawberry,
			_straw_mode,
			{
				"draw_wings": true,
				"draw_paws": true,
				"draw_shadow": true,
				"altitude_px": _straw_alt,
				"shadow_y_offset": 50.0 * 0.44,
				"is_talking": _straw_talking,
				"blink_tex": TEX_ACTOR_STRAWBERRY_BLINK,
				"talk_tex": TEX_ACTOR_STRAWBERRY_TALK,
				"slices": 10,
			}
		)
		Popushok3DAnimator.draw_popushok_3d(
			self,
			p_front,
			player_pos,
			Vector2(54.0, 50.0),
			rig_player,
			_player_mode,
			{
				"draw_wings": true,
				"draw_paws": true,
				"draw_shadow": true,
				"altitude_px": _player_alt,
				"shadow_y_offset": 50.0 * 0.44,
				"is_talking": _player_talking,
				"blink_tex": p_blink,
				"talk_tex": p_talk,
				"slices": 10,
			}
		)

	func _draw_super_snezh_hero(snezh_pos: Vector2, tangled_twig: bool) -> void:
		var sn_talk_y: float = -absf(sin(rig_snezhik.idle_clock * 11.5)) * 2.4 if _snezh_talking else 0.0
		var sn_body_pivot := Vector2(snezh_pos.x, snezh_pos.y - rig_snezhik.hop_px + sn_talk_y)
		var cape_in_front: bool = cos(wrapf(rig_snezhik.yaw, -PI, PI)) < -0.15

		if not cape_in_front:
			_draw_snezh_hero_cape(sn_body_pivot, rig_snezhik, false, tangled_twig)

		Popushok3DAnimator.draw_popushok_3d(
			self,
			TEX_ACTOR_SNEZHIK,
			snezh_pos,
			Vector2(64.0, 58.0),
			rig_snezhik,
			_snezh_mode,
			{
				"draw_wings": true,
				"draw_paws": true,
				"draw_shadow": true,
				"altitude_px": _snezh_alt,
				"shadow_y_offset": 58.0 * 0.44,
				"is_talking": _snezh_talking,
				"blink_tex": TEX_ACTOR_SNEZHIK_BLINK,
				"talk_tex": TEX_ACTOR_SNEZHIK_TALK,
				"slices": 10,
			}
		)

		if cape_in_front:
			_draw_snezh_hero_cape(sn_body_pivot, rig_snezhik, true, tangled_twig)

	func _draw_snezh_hero_cape(
		body_pivot: Vector2,
		rig: Popushok3DAnimator.TurnRig,
		draw_in_front: bool,
		tangled_twig: bool
	) -> void:
		var y_ang: float = wrapf(rig.yaw, -PI, PI)
		var c: float = cos(y_ang)
		var s: float = sin(y_ang)
		var wave: float = sin(_clock * 11.5) * 6.5
		var wave2: float = cos(_clock * 9.0) * 3.5

		var cape_dark := Color("#8c1424")
		var cape_main := Color("#cc2436")
		var cape_hi := Color("#e84254")
		var clasp_gold := Color("#ffd65c")

		draw_set_transform(Vector2(roundf(body_pivot.x), roundf(body_pivot.y)), rig.tilt_rad, Vector2.ONE)

		if not draw_in_front:
			# Facing front or side: crimson cape billows dynamically BEHIND Snezhinka's body
			var idle_bias: float = -rig.facing_sign * 0.78
			var side_blend: float = clampf(absf(s) * 1.35, 0.0, 1.0)
			var trail_x: float = lerpf(idle_bias, -s * 1.08, side_blend)
			var cape_shift: float = trail_x * lerpf(24.0, 34.0, side_blend)
			var trailing_left: bool = trail_x < 0.0

			var sh_l := Vector2(-10.0, -7.0)
			var sh_r := Vector2(10.0, -7.0)
			var hem_r := Vector2(cape_shift + 16.0, 21.0 + (wave * 0.65 if not trailing_left else -wave * 0.35))
			var hem_l := Vector2(cape_shift - 16.0, 21.0 + (wave * 0.65 if trailing_left else -wave * 0.35))

			draw_colored_polygon(PackedVector2Array([
				sh_l + Vector2(-1.5, 1.5),
				sh_r + Vector2(1.5, 1.5),
				hem_r + Vector2(2.0, 2.0),
				hem_l + Vector2(-2.0, 2.0),
			]), cape_dark)
			draw_colored_polygon(PackedVector2Array([sh_l, sh_r, hem_r, hem_l]), cape_main)
			draw_colored_polygon(PackedVector2Array([
				Vector2(-4.5, -6.0),
				Vector2(4.5, -6.0),
				Vector2(cape_shift + 6.0, 19.0 + wave2 * 0.35),
				Vector2(cape_shift - 6.0, 19.0 - wave2 * 0.35),
			]), cape_hi)

			if tangled_twig:
				var twig_dir: float = -1.0 if trailing_left else 1.0
				var twig_pt: Vector2 = hem_l if trailing_left else hem_r
				var twig_end := twig_pt + Vector2(twig_dir * 18.0, 10.0 - wave * 0.3)
				var twig_mid := twig_pt.lerp(twig_end, 0.55)
				draw_line(twig_pt, twig_end, Color("#59371b"), 3.0)
				draw_line(twig_mid, twig_mid + Vector2(twig_dir * 4.0, -7.0), Color("#59371b"), 2.0)
				draw_circle(twig_end - Vector2(twig_dir * 3.0, 3.0), 4.0, Color("#499249"))
				draw_circle(twig_mid + Vector2(twig_dir * 5.0, -8.0), 3.0, Color("#74bd5c"))
		else:
			# Turned showing fluffy back (cos(yaw) < -0.15): crimson cape drapes IN FRONT across her back!
			var back_t: float = clampf((-c - 0.15) / 0.85, 0.0, 1.0)
			var back_shift: float = -s * 8.0
			var top_hw: float = lerpf(8.5, 12.5, back_t)
			var bot_hw: float = lerpf(13.0, 19.5, back_t)
			var sway_hem: float = wave * 0.80 - s * 12.0

			var col_l := Vector2(back_shift - top_hw, -3.0)
			var col_r := Vector2(back_shift + top_hw, -3.0)
			var hem_r := Vector2(back_shift + bot_hw + sway_hem, 23.0 + wave2 * 0.6)
			var hem_m := Vector2(back_shift + sway_hem * 0.85, 27.0 - wave * 0.35)
			var hem_l := Vector2(back_shift - bot_hw + sway_hem, 23.0 - wave2 * 0.6)

			draw_colored_polygon(PackedVector2Array([
				col_l + Vector2(-1.5, -1.0),
				col_r + Vector2(1.5, -1.0),
				hem_r + Vector2(2.0, 2.0),
				hem_m + Vector2(0.0, 2.0),
				hem_l + Vector2(-2.0, 2.0),
			]), cape_dark)
			draw_colored_polygon(PackedVector2Array([col_l, col_r, hem_r, hem_m, hem_l]), cape_main)
			draw_colored_polygon(PackedVector2Array([
				Vector2(back_shift - top_hw * 0.38, -2.0),
				Vector2(back_shift + top_hw * 0.38, -2.0),
				Vector2(back_shift + bot_hw * 0.34 + sway_hem * 0.85, 23.0 - wave * 0.2),
				Vector2(back_shift - bot_hw * 0.34 + sway_hem * 0.85, 23.0 - wave * 0.2),
			]), cape_hi)

			# Golden heroic collar tie across her snowy nape
			draw_line(col_l + Vector2(0.0, -0.5), col_r + Vector2(0.0, -0.5), clasp_gold, 2.5)
			draw_circle(Vector2(back_shift, -3.5), 2.6, clasp_gold)

			if tangled_twig:
				var twig_dir: float = 1.0 if sway_hem >= 0.0 else -1.0
				var twig_pt: Vector2 = hem_r if twig_dir >= 0.0 else hem_l
				var twig_end := twig_pt + Vector2(twig_dir * 17.0, 10.0 - wave * 0.25)
				var twig_mid := twig_pt.lerp(twig_end, 0.55)
				draw_line(twig_pt, twig_end, Color("#59371b"), 3.0)
				draw_line(twig_mid, twig_mid + Vector2(twig_dir * 3.0, -7.0), Color("#59371b"), 2.0)
				draw_circle(twig_end - Vector2(twig_dir * 3.0, 3.0), 4.0, Color("#499249"))
				draw_circle(twig_mid + Vector2(twig_dir * 4.0, -8.0), 3.0, Color("#74bd5c"))

		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _draw_singing_flower(base_pos: Vector2, idx: int) -> void:
		if TEX_THEATER_FLOWERS.is_empty():
			return
		var tex: Texture2D = TEX_THEATER_FLOWERS[idx % TEX_THEATER_FLOWERS.size()]
		var sway_spd := 4.8 if is_playing else 2.2
		var phase := _clock * sway_spd + float(idx) * 1.18
		var sway_rot := sin(phase) * (0.14 if is_playing else 0.055)
		var beat := absf(sin(phase * (1.25 if is_playing else 0.65)))
		var sy := 1.0 + beat * (0.085 if is_playing else 0.03)
		var sx := 1.0 - beat * (0.045 if is_playing else 0.015)
		var flower_sz := 44.0

		# Soft contact shadow under terracotta stage pot
		draw_set_transform(base_pos + Vector2(0.0, -1.0), 0.0, Vector2(1.0, 0.32))
		draw_circle(Vector2.ZERO, 13.0, Color(0.10, 0.04, 0.02, 0.42))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Potted 16-bit singing flower sprite swaying & squish-bouncing to the rhythm
		draw_set_transform(base_pos, sway_rot, Vector2(sx, sy))
		draw_texture_rect(tex, Rect2(-flower_sz * 0.5, -flower_sz, flower_sz, flower_sz), false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Cute tiny golden musical pixel notes rising above singing flowers while playing!
		if is_playing:
			var np := fmod(_clock * 0.78 + float(idx) * 0.23, 1.0)
			var nx := floorf(base_pos.x + sin(phase) * 5.0 + sin(np * TAU) * 5.0)
			var ny := floorf(base_pos.y - flower_sz - 2.0 - np * 24.0)
			var nc := Color(1.0, 0.93, 0.52, sin(np * PI))
			draw_rect(Rect2(nx - 2.0, ny - 1.0, 4.0, 3.0), nc)
			draw_rect(Rect2(nx + 1.0, ny - 7.0, 2.0, 7.0), nc)
			draw_rect(Rect2(nx + 2.0, ny - 7.0, 4.0, 2.0), nc)


## Live Crisp Typography Overlay for Gem Mosaic Letters (TEXTURE_FILTER_LINEAR!)
class GemMosaicTextLayer extends Control:
	var plaque: GemMosaicPlaqueCanvas

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func _draw() -> void:
		if plaque == null:
			return
		var w := size.x
		var h := size.y
		if w < 20.0 or h < 20.0:
			return
		var txt := plaque.display_text.strip_edges()
		if txt.is_empty():
			txt = "ПОПУШОК"
		var chars := txt.length()
		var font := PopuhovoTheme.get_display_font()
		var font_sz := 42 if chars <= 9 else (34 if chars <= 12 else 28)
		var cell_w := minf(48.0, (w - 224.0) / maxf(1.0, float(chars)))
		var start_x := (w - cell_w * float(chars)) * 0.5
		var cy := h * 0.5 + 14.0

		for i in range(chars):
			var ch := txt.substr(i, 1)
			if ch == " ":
				continue
			var col := plaque.get_letter_gem_color(i)
			var hi := col.lightened(0.55)
			var lx := start_x + float(i) * cell_w
			var bob := sin(plaque.clock * 2.4 + float(i) * 0.65) * 1.5
			# Multi-layer embossed gem-foil depth: dark-velvet drop shadow + dark plum outline + bright jeweled fill + upper specular glint
			draw_string(font, Vector2(lx + 2.5, cy + 3.0 + bob), ch, HORIZONTAL_ALIGNMENT_CENTER, cell_w, font_sz, Color(0.05, 0.01, 0.08, 0.90))
			draw_string_outline(font, Vector2(lx, cy + bob), ch, HORIZONTAL_ALIGNMENT_CENTER, cell_w, font_sz, 5, Color(0.16, 0.05, 0.24, 0.96))
			draw_string(font, Vector2(lx, cy + bob), ch, HORIZONTAL_ALIGNMENT_CENTER, cell_w, font_sz, col)
			draw_string(font, Vector2(lx - 0.5, cy - 1.3 + bob), ch, HORIZONTAL_ALIGNMENT_CENTER, cell_w, font_sz, Color(hi.r, hi.g, hi.b, 0.52))


## Sparkling 16-bit Velvet-and-Gem Mosaic Plaque («Имя из самоцветов»)
class GemMosaicPlaqueCanvas extends Control:
	var display_text: String = "ПОПУШОК"
	var active_gems: Array[String] = ["amethyst", "pearl", "rainbow"]
	var clock: float = 0.0
	var _burst: Array[Dictionary] = []
	var _text_layer: GemMosaicTextLayer

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip_contents = true

	func _ready() -> void:
		_text_layer = GemMosaicTextLayer.new()
		_text_layer.plaque = self
		add_child(_text_layer)

	func trigger_save_sparkle() -> void:
		var w := maxf(size.x, 760.0)
		var h := maxf(size.y, 180.0)
		for i in range(26):
			var col := get_letter_gem_color(i)
			_burst.append({
				"pos": Vector2(randf_range(110.0, w - 110.0), randf_range(44.0, h - 44.0)),
				"vel": Vector2(randf_range(-34.0, 34.0), randf_range(-56.0, -18.0)),
				"life": 0.0,
				"max_life": randf_range(0.75, 1.35),
				"col": col,
				"r": randf_range(3.5, 6.2),
			})
		queue_redraw()
		if _text_layer != null:
			_text_layer.queue_redraw()

	func get_letter_gem_color(idx: int) -> Color:
		var pool: Array[String] = active_gems if not active_gems.is_empty() else ["amethyst"]
		var gid: String = pool[idx % pool.size()]
		for spec: Dictionary in GEM_SPECS:
			if str(spec["id"]) == gid:
				if bool(spec.get("rainbow", false)):
					var hue := fmod(clock * 0.24 + float(idx) * 0.13, 1.0)
					return Color.from_hsv(hue, 0.58, 1.0, 1.0)
				return spec["color"] as Color
		return Color("#c486ff")

	func get_letter_gem_texture(idx: int) -> Texture2D:
		var pool: Array[String] = active_gems if not active_gems.is_empty() else ["amethyst"]
		var gid: String = pool[idx % pool.size()]
		for spec: Dictionary in GEM_SPECS:
			if str(spec["id"]) == gid:
				return spec["icon"] as Texture2D
		return TEX_AMETHYST

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		clock += delta
		for i in range(_burst.size() - 1, -1, -1):
			var b: Dictionary = _burst[i]
			b["life"] = float(b["life"]) + delta
			if float(b["life"]) >= float(b["max_life"]):
				_burst.remove_at(i)
			else:
				b["pos"] = (b["pos"] as Vector2) + (b["vel"] as Vector2) * delta
		queue_redraw()
		if _text_layer != null:
			_text_layer.queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if w < 20.0 or h < 20.0:
			return

		# Hand-crafted 16-bit carved mahogany, antique gold filigree & tufted plum-velvet plaque (aspect-preserving cover)
		var p_tw: float = maxf(1.0, float(TEX_GEM_PLAQUE_BG.get_width()))
		var p_th: float = maxf(1.0, float(TEX_GEM_PLAQUE_BG.get_height()))
		var p_sc: float = maxf(w / p_tw, h / p_th)
		var p_sw: float = w / p_sc
		var p_sh: float = h / p_sc
		var p_sx: float = (p_tw - p_sw) * 0.5
		var p_sy: float = (p_th - p_sh) * 0.5
		draw_texture_rect_region(
			TEX_GEM_PLAQUE_BG,
			Rect2(Vector2.ZERO, size),
			Rect2(p_sx, p_sy, p_sw, p_sh)
		)

		# Socket the 4 corner circular gold bezels with real 16-bit gem sprites & warm jewel glow
		var corners: Array[Vector2] = [
			Vector2((0.0849 * p_tw - p_sx) * p_sc, (0.3093 * p_th - p_sy) * p_sc),
			Vector2((0.9135 * p_tw - p_sx) * p_sc, (0.3093 * p_th - p_sy) * p_sc),
			Vector2((0.0849 * p_tw - p_sx) * p_sc, (0.6945 * p_th - p_sy) * p_sc),
			Vector2((0.9135 * p_tw - p_sx) * p_sc, (0.6945 * p_th - p_sy) * p_sc),
		]
		var corner_gem_sz := 22.0
		for ci in range(corners.size()):
			var cc: Vector2 = corners[ci]
			var gc := get_letter_gem_color(ci)
			var gtex: Texture2D = get_letter_gem_texture(ci)
			var pulse := 0.78 + 0.22 * sin(clock * 2.8 + float(ci) * 1.3)
			draw_circle(cc, 13.5, Color(gc.r, gc.g, gc.b, 0.24 * pulse))
			draw_circle(cc, 8.5, Color(gc.r, gc.g, gc.b, 0.34 * pulse))
			if gtex != null:
				draw_texture_rect(
					gtex,
					Rect2(roundf(cc.x - corner_gem_sz * 0.5), roundf(cc.y - corner_gem_sz * 0.5), corner_gem_sz, corner_gem_sz),
					false
				)
			var tw_c := pow(maxf(0.0, sin(clock * 2.6 + float(ci) * 1.7)), 8.0)
			if tw_c > 0.2:
				var sp := cc + Vector2(-4.0, -4.0)
				draw_rect(Rect2(floorf(sp.x) - 1.0, floorf(sp.y) - 3.0, 2.0, 6.0), Color(1.0, 0.99, 0.92, tw_c))
				draw_rect(Rect2(floorf(sp.x) - 3.0, floorf(sp.y) - 1.0, 6.0, 2.0), Color(1.0, 0.99, 0.92, tw_c))

		# Behind each inlaid letter: soft jewel radiance, miniature 16-bit gem studs above/below & white-gold glints
		var txt := display_text.strip_edges()
		if txt.is_empty():
			txt = "ПОПУШОК"
		var chars := txt.length()
		var cell_w := minf(48.0, (w - 224.0) / maxf(1.0, float(chars)))
		var start_x := (w - cell_w * float(chars)) * 0.5
		var cy := h * 0.5
		var stud_sz := 12.0

		for i in range(chars):
			var ch := txt.substr(i, 1)
			if ch == " ":
				continue
			var cx_i := start_x + (float(i) + 0.5) * cell_w
			var bob := sin(clock * 2.4 + float(i) * 0.65) * 1.5
			var gc := get_letter_gem_color(i)
			var gtex: Texture2D = get_letter_gem_texture(i)

			# Soft colored gem radiance behind letter
			draw_circle(Vector2(cx_i, cy + bob), 24.0, Color(gc.r, gc.g, gc.b, 0.16))
			draw_circle(Vector2(cx_i, cy + bob), 14.0, Color(gc.r, gc.g, gc.b, 0.14))

			# Miniature real 16-bit gem stud textures framing each letter above & below
			for sy_off: float in [-30.0, 30.0]:
				var gp := Vector2(cx_i, cy + sy_off + bob * 0.5)
				draw_circle(gp, 7.0, Color(gc.r, gc.g, gc.b, 0.22))
				if gtex != null:
					draw_texture_rect(
						gtex,
						Rect2(roundf(gp.x - stud_sz * 0.5), roundf(gp.y - stud_sz * 0.5), stud_sz, stud_sz),
						false
					)

			# Sparkling 4-point white-gold pixel glint
			var tw := pow(maxf(0.0, sin(clock * 3.4 + float(i) * 1.35)), 6.0)
			if tw > 0.15:
				var sp := Vector2(cx_i + cell_w * 0.24, cy - 16.0 + bob)
				var sc := Color(1.0, 0.99, 0.90, tw)
				draw_rect(Rect2(floorf(sp.x) - 1.0, floorf(sp.y) - 5.0, 2.0, 10.0), sc)
				draw_rect(Rect2(floorf(sp.x) - 5.0, floorf(sp.y) - 1.0, 10.0, 2.0), sc)

		# Ambient twinkling stardust inside the plum velvet interior
		for si in range(14):
			var fsi := float(si)
			var sx := w * 0.13 + fmod(fsi * 79.0, maxf(60.0, w * 0.74))
			var sy := h * 0.24 + fmod(fsi * 43.0, maxf(40.0, h * 0.52))
			var ta := 0.18 + 0.58 * (0.5 + 0.5 * sin(clock * 2.8 + fsi * 1.9))
			draw_rect(Rect2(floorf(sx), floorf(sy), 2.0, 2.0), Color(1.0, 0.95, 0.76, ta))

		# Save burst stars
		for b: Dictionary in _burst:
			var prog := clampf(float(b["life"]) / maxf(0.01, float(b["max_life"])), 0.0, 1.0)
			var col: Color = b["col"]
			col.a = 1.0 - prog
			var bp: Vector2 = b["pos"]
			var r: float = float(b["r"])
			draw_rect(Rect2(bp.x - 1.0, bp.y - r, 2.0, r * 2.0), col)
			draw_rect(Rect2(bp.x - r, bp.y - 1.0, r * 2.0, 2.0), col)


## Glossy Fairytale Magazine Cover Backdrop (16-bit sunlit filigree studio art, bokeh sparkles & shutter flash!)
class MagazineCoverBackdropCanvas extends Control:
	var _clock: float = 0.0
	var _flash_timer: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip_contents = true

	func trigger_camera_flash() -> void:
		_flash_timer = 0.45
		queue_redraw()

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_clock += delta
		if _flash_timer > 0.0:
			_flash_timer = maxf(0.0, _flash_timer - delta)
		queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if w < 16.0 or h < 16.0:
			return

		# Very subtle seasonal color glaze preserving vivid gold filigree, strawberries & rosebuds
		var s_id: String = TimeSystem.season_id
		var glaze := Color(1.0, 0.99, 0.96, 1.0)
		match s_id:
			"spring":
				glaze = Color(0.96, 1.0, 0.94, 1.0)
			"autumn":
				glaze = Color(1.0, 0.95, 0.89, 1.0)
			"winter":
				glaze = Color(0.93, 0.97, 1.0, 1.0)

		draw_texture_rect(TEX_FASHION_COVER_BG, Rect2(Vector2.ZERO, size), false, glaze)

		# Subtle animated golden pixel bokeh sparkles drifting gently near the cover star
		var star_c := Vector2(w * 0.5, h * 0.48)
		for si in range(10):
			var fi := float(si)
			var ang := _clock * 0.34 + fi * TAU / 10.0
			var rx := 86.0 + float(si % 3) * 18.0
			var ry := 64.0 + float(si % 2) * 18.0
			var bx := floorf(star_c.x + cos(ang) * rx)
			var by := floorf(star_c.y + sin(ang) * ry + sin(_clock * 1.3 + fi) * 4.0)
			var tw := 0.25 + 0.65 * (0.5 + 0.5 * sin(_clock * 3.1 + fi * 1.5))
			if si % 2 == 0:
				# Soft golden bokeh disc
				draw_circle(Vector2(bx, by), 5.0, Color(1.0, 0.90, 0.52, tw * 0.24))
				draw_rect(Rect2(bx - 1.0, by - 1.0, 2.0, 2.0), Color(1.0, 0.98, 0.86, tw * 0.85))
			else:
				# Crisp 4-point pixel sparkle star
				var sc := Color(1.0, 0.88, 0.40, tw)
				draw_rect(Rect2(bx - 1.0, by - 4.0, 2.0, 8.0), sc)
				draw_rect(Rect2(bx - 4.0, by - 1.0, 8.0, 2.0), sc)

		# Camera shutter flash overlay on publish
		if _flash_timer > 0.0:
			var fa := (_flash_timer / 0.45) * 0.82
			draw_rect(Rect2(0.0, 0.0, w, h), Color(1.0, 0.99, 0.94, fa))


## Hand-drawn vintage 16-bit comic doodle background for «Карикатура номера: Опять трепушение!»
class FashionCaricatureCanvas extends Control:
	var _clock: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip_contents = true

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_clock += delta
		queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if w < 16.0 or h < 16.0:
			return

		# Warm aged parchment newsprint base with soft vintage edge vignette
		draw_rect(Rect2(0.0, 0.0, w, h), Color("#f6ebd2"))
		draw_rect(Rect2(0.0, 0.0, w, h), Color(0.68, 0.50, 0.30, 0.11), false, 14.0)
		draw_rect(Rect2(4.0, 4.0, w - 8.0, h - 8.0), Color(0.76, 0.58, 0.36, 0.09), false, 8.0)
		draw_circle(Vector2(w * 0.5, h * 0.5), minf(w, h) * 0.62, Color(1.0, 0.97, 0.88, 0.24))

		# Subtle comic halftone dot texture
		var gx := 12.0
		while gx < w - 10.0:
			var gy := 12.0
			while gy < h - 10.0:
				draw_rect(Rect2(gx, gy, 1.5, 1.5), Color(0.50, 0.36, 0.22, 0.13))
				gy += 13.0
			gx += 13.0

		# Comic radial action burst lines around grumpy Healer Trepuh on left!
		var hc := Vector2(76.0, h * 0.54)
		for ri in range(10):
			var ang := float(ri) * TAU / 10.0 + sin(_clock * 1.4) * 0.05
			var p0 := hc + Vector2(cos(ang) * 43.0, sin(ang) * 37.0)
			var p1 := hc + Vector2(cos(ang) * 60.0, sin(ang) * 50.0)
			draw_line(p0, p1, Color(0.54, 0.26, 0.15, 0.44), 1.8)

		# Playful bouncing burrs & tiny leafy twigs around Healer Trepuh!
		var wob := sin(_clock * 4.5) * 3.0
		for bi in range(4):
			var ang := _clock * 0.85 + float(bi) * 1.62
			var bounce := absf(sin(_clock * 3.8 + float(bi) * 1.1)) * 4.0
			var bp := hc + Vector2(cos(ang) * 48.0, sin(ang) * 34.0 - bounce + wob * 0.35)
			if bi % 2 == 0:
				# Prickly forest burr
				draw_circle(bp, 3.8, Color("#5a4224"))
				draw_circle(bp + Vector2(-0.8, -0.8), 1.8, Color("#7c6038"))
				draw_line(bp + Vector2(-5.5, 0.0), bp + Vector2(5.5, 0.0), Color("#3b2814"), 1.2)
				draw_line(bp + Vector2(0.0, -5.5), bp + Vector2(0.0, 5.5), Color("#3b2814"), 1.2)
				draw_line(bp + Vector2(-3.8, -3.8), bp + Vector2(3.8, 3.8), Color("#3b2814"), 1.1)
			else:
				# Tiny bouncing forest twig with pixel leaf
				draw_line(bp + Vector2(-5.5, 3.5), bp + Vector2(5.5, -3.5), Color("#5a391c"), 2.0)
				draw_line(bp + Vector2(0.5, -0.5), bp + Vector2(3.5, 3.0), Color("#5a391c"), 1.4)
				draw_circle(bp + Vector2(4.5, -4.0), 2.5, Color("#568f42"))

		# Comic anger squiggle symbol near top-right of Healer
		var sq := hc + Vector2(38.0, -34.0 + wob * 0.6)
		draw_arc(sq + Vector2(-4.0, -4.0), 4.0, 0.0, PI * 0.5, 6, Color("#b82c2c"), 2.0)
		draw_arc(sq + Vector2(4.0, -4.0), 4.0, PI * 0.5, PI, 6, Color("#b82c2c"), 2.0)
		draw_arc(sq + Vector2(4.0, 4.0), 4.0, PI, PI * 1.5, 6, Color("#b82c2c"), 2.0)
		draw_arc(sq + Vector2(-4.0, 4.0), 4.0, PI * 1.5, TAU, 6, Color("#b82c2c"), 2.0)

		# Vintage hand-inked double-ruled comic strip border + inked corner ticks
		draw_rect(Rect2(1.5, 1.5, w - 3.0, h - 3.0), Color("#5a3b20"), false, 2.0)
		draw_rect(Rect2(5.5, 5.5, w - 11.0, h - 11.0), Color("#b38a56"), false, 1.2)
		for corner_pair in [
			[Vector2(2.0, 9.0), Vector2(9.0, 2.0)],
			[Vector2(w - 2.0, 9.0), Vector2(w - 9.0, 2.0)],
			[Vector2(2.0, h - 9.0), Vector2(9.0, h - 2.0)],
			[Vector2(w - 2.0, h - 9.0), Vector2(w - 9.0, h - 2.0)],
		]:
			var cp: Array = corner_pair as Array
			draw_line(cp[0] as Vector2, cp[1] as Vector2, Color("#5a3b20"), 1.2)


# ==============================================================================
# STATE & WIDGET REFERENCES
# ==============================================================================

var _book: PanelContainer
var _buttons_lbl: Label
var _tab_buttons: Array[Button] = []
var _tab_pages: Array[Control] = []
var _active_tab: int = TAB_PUHPIX

# Tab 0: Puh-Pix Detective Corkboard
var _dale_portrait: AgentDalePortrait
var _dale_speech_lbl: Label
var _puhpix_clues_pill_lbl: Label
var _puhpix_solved_pill_lbl: Label
var _corkboard_canvas: PuhPixCorkboardCanvas
var _corkboard_pins_overlay: PuhPixPinsOverlay
var _clue_card_panels: Array[PanelContainer] = []
var _clue_status_badges: Array[PanelContainer] = []
var _clue_status_lbls: Array[Label] = []
var _clue_icon_rects: Array[TextureRect] = []
var _solve_case_btn: Button
var _puhpix_footer_lbl: Label
var _selected_clue_note: String = ""

# Tab 1: Live 16-bit Theater
var _stage_canvas: LiveTheaterStageCanvas
var _stage_subtitle_lbl: Label
var _spotlight_btns: Array[Button] = []
var _playbills_lbl: Label
var _play_cards: Array[PanelContainer] = []
var _play_card_badges: Array[Label] = []
var _stage_play_btn: Button
var _theater_footer_lbl: Label
var _selected_play_idx: int = 0
var _play_running: bool = false
var _play_elapsed: float = 0.0
var _play_last_act: int = -1
const ACT_DURATION_SEC := 1.55

# Tab 2: Library, Tonal Dictionary & Gem Mosaic
var _active_lib_sub: int = LIB_SUB_BOOKS
var _lib_sub_btns: Array[Button] = []
var _lib_sub_pages: Array[Control] = []
var _lib_sub_status_lbl: Label

# Tab 2.0: Books
var _selected_book_idx: int = 0
var _books_list_vbox: VBoxContainer
var _books_scroll: ScrollContainer
var _reader_scroll: ScrollContainer
var _reader_icon_rect: TextureRect
var _reader_title_lbl: Label
var _reader_author_lbl: Label
var _reader_read_pill: PanelContainer
var _reader_read_lbl: Label
var _reader_body_lbl: Label
var _reader_mark_btn: Button

# Tab 2.1: Tonal Popuh Dictionary
var _dict_altar_lbl: Label
var _dict_scroll: ScrollContainer
var _dict_grid: GridContainer
var _dict_playing_lbl: Label

# Tab 2.2: Gem Mosaic Name Plaque
var _gem_plaque_canvas: GemMosaicPlaqueCanvas
var _gem_name_input: LineEdit
var _gem_char_count_lbl: Label
var _gem_toggle_btns: Dictionary = {}  # gem_id -> Button
var _active_gem_ids: Array[String] = ["amethyst", "pearl", "rainbow"]
var _gem_save_status_lbl: Label

# Tab 3: Fashion Magazine + Caricature
var _mag_backdrop: MagazineCoverBackdropCanvas
var _mag_issue_lbl: Label
var _mag_headline_lbl: Label
var _mag_player_portrait: AnimatedPopushokPortrait
var _mag_wardrobe_lbls: Dictionary = {}  # slot -> Label
var _mag_covers_lbl: Label
var _fashion_theme_title_lbl: Label
var _fashion_theme_tips_lbl: Label
var _fashion_bonus_lbl: Label
var _fashion_outfit_score_lbl: Label
var _healer_caricature_portrait: AnimatedPopushokPortrait
var _fashion_submit_btn: Button

var _fashion_last_headline: String = ""


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_force_pass_scroll_events = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()

	# Named EventBus signal connections (cleanly disconnected in _exit_tree!)
	if not EventBus.lore_hub_requested.is_connected(open_modal):
		EventBus.lore_hub_requested.connect(open_modal)
	if not EventBus.lore_progress_changed.is_connected(_on_lore_progress_changed):
		EventBus.lore_progress_changed.connect(_on_lore_progress_changed)
	if not EventBus.rainbow_buttons_changed.is_connected(_on_rainbow_buttons_changed):
		EventBus.rainbow_buttons_changed.connect(_on_rainbow_buttons_changed)
	if not EventBus.day_changed.is_connected(_on_day_changed):
		EventBus.day_changed.connect(_on_day_changed)
	if not EventBus.wardrobe_changed.is_connected(_on_wardrobe_changed):
		EventBus.wardrobe_changed.connect(_on_wardrobe_changed)
	if not EventBus.fluffiness_changed.is_connected(_on_fluffiness_changed):
		EventBus.fluffiness_changed.connect(_on_fluffiness_changed)
	if not EventBus.crown_changed.is_connected(_on_crown_changed):
		EventBus.crown_changed.connect(_on_crown_changed)
	if not EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.connect(close_modal)
	if not EventBus.game_loaded.is_connected(_on_game_state_reset):
		EventBus.game_loaded.connect(_on_game_state_reset)
	if not EventBus.new_game_started.is_connected(_on_game_state_reset):
		EventBus.new_game_started.connect(_on_game_state_reset)

	var vp := get_viewport()
	if vp != null and not vp.size_changed.is_connected(_sync_layout):
		vp.size_changed.connect(_sync_layout)
	if not resized.is_connected(_sync_layout):
		resized.connect(_sync_layout)
	call_deferred("_sync_layout")


func _exit_tree() -> void:
	if EventBus.lore_hub_requested.is_connected(open_modal):
		EventBus.lore_hub_requested.disconnect(open_modal)
	if EventBus.lore_progress_changed.is_connected(_on_lore_progress_changed):
		EventBus.lore_progress_changed.disconnect(_on_lore_progress_changed)
	if EventBus.rainbow_buttons_changed.is_connected(_on_rainbow_buttons_changed):
		EventBus.rainbow_buttons_changed.disconnect(_on_rainbow_buttons_changed)
	if EventBus.day_changed.is_connected(_on_day_changed):
		EventBus.day_changed.disconnect(_on_day_changed)
	if EventBus.wardrobe_changed.is_connected(_on_wardrobe_changed):
		EventBus.wardrobe_changed.disconnect(_on_wardrobe_changed)
	if EventBus.fluffiness_changed.is_connected(_on_fluffiness_changed):
		EventBus.fluffiness_changed.disconnect(_on_fluffiness_changed)
	if EventBus.crown_changed.is_connected(_on_crown_changed):
		EventBus.crown_changed.disconnect(_on_crown_changed)
	if EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.disconnect(close_modal)
	if EventBus.game_loaded.is_connected(_on_game_state_reset):
		EventBus.game_loaded.disconnect(_on_game_state_reset)
	if EventBus.new_game_started.is_connected(_on_game_state_reset):
		EventBus.new_game_started.disconnect(_on_game_state_reset)
	var vp := get_viewport()
	if vp != null and vp.size_changed.is_connected(_sync_layout):
		vp.size_changed.disconnect(_sync_layout)


func _process(delta: float) -> void:
	if not visible or not _play_running:
		return
	_play_elapsed += delta
	var total_dur := ACT_DURATION_SEC * 4.0
	var act_idx := clampi(int(floor(_play_elapsed / ACT_DURATION_SEC)), 0, 3)
	var act_p := clampf(fmod(_play_elapsed, ACT_DURATION_SEC) / ACT_DURATION_SEC, 0.0, 1.0)
	if _stage_canvas != null:
		_stage_canvas.current_act = act_idx
		_stage_canvas.act_progress = act_p

	if act_idx != _play_last_act:
		_play_last_act = act_idx
		_on_theater_act_started(act_idx)

	if _play_elapsed >= total_dur:
		_finish_theater_play()


# ==============================================================================
# NAMED SIGNAL HANDLERS
# ==============================================================================

func _on_lore_progress_changed() -> void:
	if visible:
		_refresh_header()
		match _active_tab:
			TAB_PUHPIX:
				_refresh_puhpix_tab()
			TAB_THEATER:
				_refresh_theater_tab()
			TAB_LIBRARY:
				_refresh_library_tab()
			TAB_FASHION:
				_refresh_fashion_tab()


func _on_rainbow_buttons_changed(_amount: int) -> void:
	_refresh_header()


func _on_day_changed(_day: int, _season: String, _total: int, _year_num: int) -> void:
	_fashion_last_headline = ""
	if visible:
		_refresh_all()


func _on_wardrobe_changed() -> void:
	if visible and _active_tab == TAB_FASHION:
		_refresh_fashion_tab()


func _on_fluffiness_changed(_val: int, _is_trepuh: bool) -> void:
	if visible and _active_tab == TAB_FASHION:
		_refresh_fashion_tab()


func _on_crown_changed(_pct: int, _is_gold: bool) -> void:
	if visible and _active_tab == TAB_FASHION:
		_refresh_fashion_tab()


func _on_game_state_reset() -> void:
	_selected_clue_note = ""
	_fashion_last_headline = ""
	_stop_theater_play()
	_sync_gem_controls_from_state()
	if visible:
		_refresh_all()


# ==============================================================================
# OPEN / CLOSE / TAB SWITCHING / INPUT
# ==============================================================================

func open_modal(tab_idx: int = TAB_PUHPIX) -> void:
	var was_open: bool = visible
	visible = true
	if not was_open:
		AudioSystem.play_page_turn()
	_sync_gem_controls_from_state()
	switch_tab(tab_idx)
	PopuhovoTheme.sync_modal_lock(get_parent())
	EventBus.ui_modal_changed.emit(true)
	call_deferred("_sync_layout")


func close_modal() -> void:
	if not visible:
		return
	_stop_theater_play()
	if _gem_name_input != null and _gem_name_input.has_focus():
		_gem_name_input.release_focus()
	visible = false
	AudioSystem.play_ui_click()
	PopuhovoTheme.sync_modal_lock(get_parent())


func switch_tab(tab_idx: int) -> void:
	var prev_tab := _active_tab
	_active_tab = clampi(tab_idx, TAB_PUHPIX, TAB_FASHION)
	if prev_tab == TAB_THEATER and _active_tab != TAB_THEATER:
		_stop_theater_play()
	if _active_tab != TAB_LIBRARY and _gem_name_input != null and _gem_name_input.has_focus():
		_gem_name_input.release_focus()

	for i in range(_tab_pages.size()):
		_tab_pages[i].visible = (i == _active_tab)
	for i in range(_tab_buttons.size()):
		_style_mode_tab_button(_tab_buttons[i], i == _active_tab)

	_refresh_header()
	match _active_tab:
		TAB_PUHPIX:
			_refresh_puhpix_tab()
		TAB_THEATER:
			_refresh_theater_tab()
		TAB_LIBRARY:
			_refresh_library_tab()
		TAB_FASHION:
			_refresh_fashion_tab()


func _is_blocked() -> bool:
	var root := get_tree().root
	if root != null and root.get_node_or_null("Main/ParallaxTravelScene") != null:
		return true
	var parent := get_parent()
	if parent == null:
		return false
	for sib_name: String in BLOCKING_SIBLINGS:
		var n := parent.get_node_or_null(sib_name) as Control
		if n != null and n.visible:
			return true
	var cutscene := parent.get_node_or_null("StoryCutsceneOverlay")
	if cutscene != null and cutscene.has_method("is_modal_open") and bool(cutscene.is_modal_open()):
		return true
	return false


func _is_toggle_shortcut(event: InputEvent) -> bool:
	if InputMap.has_action("toggle_lore_hub") and event.is_action_pressed("toggle_lore_hub"):
		return true
	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo and ke.physical_keycode == KEY_L and not ke.ctrl_pressed and not ke.meta_pressed and not ke.alt_pressed:
			return true
	return false


func _is_typing_in_line_edit() -> bool:
	return _gem_name_input != null and _gem_name_input.is_visible_in_tree() and _gem_name_input.has_focus()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton or event is InputEventPanGesture:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			var is_wheel: bool = (
				mb.button_index == MOUSE_BUTTON_WHEEL_UP
				or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN
				or mb.button_index == MOUSE_BUTTON_WHEEL_LEFT
				or mb.button_index == MOUSE_BUTTON_WHEEL_RIGHT
			)
			if not is_wheel:
				return
			if not mb.pressed:
				get_viewport().set_input_as_handled()
				return
		var handled: bool = false
		if _active_tab == TAB_LIBRARY:
			if _active_lib_sub == LIB_SUB_BOOKS:
				if _is_event_over_control(_books_scroll, event):
					handled = PopuhovoTheme.handle_scroll_input(_books_scroll, event, 84.0)
				elif _is_event_over_control(_reader_scroll, event):
					handled = PopuhovoTheme.handle_scroll_input(_reader_scroll, event, 84.0)
			elif _active_lib_sub == LIB_SUB_DICT and _is_event_over_control(_dict_scroll, event):
				handled = PopuhovoTheme.handle_scroll_input(_dict_scroll, event, 84.0)
		if handled or event is InputEventMouseButton:
			get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if visible:
		if event.is_action_pressed("toggle_pause"):
			get_viewport().set_input_as_handled()
			close_modal()
		elif _is_toggle_shortcut(event) and not _is_typing_in_line_edit():
			get_viewport().set_input_as_handled()
			close_modal()
	else:
		if _is_toggle_shortcut(event) and not _is_blocked():
			get_viewport().set_input_as_handled()
			if FluffSystem.is_feature_unlocked("lore"):
				open_modal(TAB_PUHPIX)
			elif FluffSystem.story_arc >= 2:
				EventBus.toast_message.emit(FluffSystem.get_feature_lock_hint("lore"))


func _is_event_over_control(ctrl: Control, event: InputEvent) -> bool:
	if ctrl == null or not ctrl.visible or not ctrl.is_visible_in_tree():
		return false
	var rect := Rect2(Vector2.ZERO, ctrl.size)
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		var lp: Vector2 = ctrl.get_global_transform_with_canvas().affine_inverse() * mb.position
		return rect.has_point(lp)
	if event is InputEventPanGesture:
		var pan := event as InputEventPanGesture
		var lp2: Vector2 = ctrl.get_global_transform_with_canvas().affine_inverse() * pan.position
		return rect.has_point(lp2)
	return false


# ==============================================================================
# UI CONSTRUCTION
# ==============================================================================

func _build_ui() -> void:
	var scrim := ColorRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.06, 0.04, 0.05, 0.62)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	scrim.mouse_force_pass_scroll_events = false
	add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_book = PanelContainer.new()
	_book.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_book.custom_minimum_size = PANEL_SIZE
	_book.mouse_filter = Control.MOUSE_FILTER_STOP
	_book.mouse_force_pass_scroll_events = false
	_book.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(34, 28))
	center.add_child(_book)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 7)
	_book.add_child(root_vbox)

	# ── Header Row: Title + Rainbow Buttons Pill + 4 Mode Tabs + Close [Esc / L] ──
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 6)
	hdr.alignment = BoxContainer.ALIGNMENT_CENTER
	root_vbox.add_child(hdr)

	var title_lbl := PopuhovoTheme.make_label(
		"Хроники Попухово",
		18,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_lbl.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.85, 0.60))
	title_lbl.add_theme_constant_override("outline_size", 1)
	title_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(title_lbl)

	# Dark-Oak Rainbow Buttons Balance Pill
	var rb_pill := PanelContainer.new()
	rb_pill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rb_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rb_pill.tooltip_text = "Радужные пуговки — особая награда за дела Пух-Пикса, спектакли и модные обложки"
	rb_pill.add_theme_stylebox_override("panel", _make_darkpill_style("normal", 9, 5))
	hdr.add_child(rb_pill)

	var rb_row := HBoxContainer.new()
	rb_row.add_theme_constant_override("separation", 5)
	rb_row.alignment = BoxContainer.ALIGNMENT_CENTER
	rb_pill.add_child(rb_row)

	var rb_ico := TextureRect.new()
	rb_ico.texture = TEX_RAINBOW_BTN
	rb_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rb_ico.custom_minimum_size = Vector2(18, 18)
	rb_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rb_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rb_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rb_row.add_child(rb_ico)

	_buttons_lbl = PopuhovoTheme.make_label("0", 14, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_buttons_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.92))
	_buttons_lbl.add_theme_constant_override("outline_size", 1)
	_buttons_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rb_row.add_child(_buttons_lbl)

	var hdr_sp := Control.new()
	hdr_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(hdr_sp)

	var tab_specs: Array[Dictionary] = [
		{"label": "Пух-Пикс", "icon": TEX_PUHPIX_BADGE, "w": 112.0, "tab": TAB_PUHPIX},
		{"label": "Театр", "icon": TEX_THEATER_POSTER, "w": 96.0, "tab": TAB_THEATER},
		{"label": "Библиотека", "icon": TEX_LARN_STORYBOOK, "w": 122.0, "tab": TAB_LIBRARY},
		{"label": "Журнал мод", "icon": TEX_GAZETTE, "w": 124.0, "tab": TAB_FASHION},
	]
	for spec: Dictionary in tab_specs:
		var t_btn := _make_carved_icon_button(
			str(spec["label"]),
			spec["icon"] as Texture2D,
			12,
			Vector2(float(spec["w"]), 36.0),
			true,
			false
		)
		t_btn.pressed.connect(_on_mode_tab_pressed.bind(int(spec["tab"])))
		hdr.add_child(t_btn)
		_tab_buttons.append(t_btn)

	var close_btn := _make_compact_button("✕ [Esc / L]", 12, Vector2(98, 36), 10)
	close_btn.pressed.connect(close_modal)
	hdr.add_child(close_btn)

	# Carved Wood & Gold Divider
	var hdr_div := ColorRect.new()
	hdr_div.custom_minimum_size = Vector2(0, 2)
	hdr_div.color = Color(0.58, 0.40, 0.20, 0.52)
	root_vbox.add_child(hdr_div)

	# Pages Holder (~912 x 502px)
	var pages_holder := Control.new()
	pages_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pages_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(pages_holder)

	_build_puhpix_tab(pages_holder)
	_build_theater_tab(pages_holder)
	_build_library_tab(pages_holder)
	_build_fashion_tab(pages_holder)
	_refresh_all()


func _on_mode_tab_pressed(tab_idx: int) -> void:
	switch_tab(tab_idx)


# ==============================================================================
# TAB 0: «РАССЛЕДОВАНИЯ ПУХ-ПИКСА · ПРОБКОВАЯ ДОСКА УЛИК»
# ==============================================================================

func _build_puhpix_tab(parent: Control) -> void:
	var page := VBoxContainer.new()
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.add_theme_constant_override("separation", 6)
	parent.add_child(page)
	_tab_pages.append(page)

	# ── Top Agent Dale Puhpuher Detective Briefing Strip (~98px) ──
	var briefing := PanelContainer.new()
	briefing.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	briefing.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	briefing.custom_minimum_size = Vector2(0, 98)
	briefing.add_theme_stylebox_override("panel", _make_cell_frame_style("festival", 14, 10, true))
	page.add_child(briefing)

	var b_row := HBoxContainer.new()
	b_row.add_theme_constant_override("separation", 12)
	b_row.alignment = BoxContainer.ALIGNMENT_CENTER
	briefing.add_child(b_row)

	_dale_portrait = AgentDalePortrait.new()
	_dale_portrait.tooltip_text = "Агент Дейл Пухпухер · Нажми, чтобы услышать детективный писк!"
	_dale_portrait.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b_row.add_child(_dale_portrait)

	var d_col := VBoxContainer.new()
	d_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	d_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	d_col.add_theme_constant_override("separation", 2)
	b_row.add_child(d_col)

	var d_title := PopuhovoTheme.make_label(
		"Агент Дейл Пухпухер · Расследования «Пух-Пикс»",
		15,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	d_col.add_child(d_title)

	_dale_speech_lbl = PopuhovoTheme.make_label(
		"«Чертовски хороший ягодный кофе! Осмотри пруд, Оранжерею, терновник и Вигвам духов — собери улики!»",
		12,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	_dale_speech_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dale_speech_lbl.max_lines_visible = 2
	_dale_speech_lbl.add_theme_constant_override("line_spacing", 1)
	d_col.add_child(_dale_speech_lbl)

	# Right Detective Counters
	var stats_col := VBoxContainer.new()
	stats_col.custom_minimum_size = Vector2(182, 0)
	stats_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	stats_col.add_theme_constant_override("separation", 5)
	b_row.add_child(stats_col)

	var cl_pill := PanelContainer.new()
	cl_pill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cl_pill.add_theme_stylebox_override("panel", _make_darkpill_style("normal", 10, 4))
	stats_col.add_child(cl_pill)
	_puhpix_clues_pill_lbl = PopuhovoTheme.make_label("Улик найдено: 0 / 4", 12, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_puhpix_clues_pill_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.90))
	_puhpix_clues_pill_lbl.add_theme_constant_override("outline_size", 1)
	cl_pill.add_child(_puhpix_clues_pill_lbl)

	var sv_pill := PanelContainer.new()
	sv_pill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sv_pill.add_theme_stylebox_override("panel", _make_pill_style("normal", 10, 4, Color(1.02, 0.98, 0.90, 1.0)))
	stats_col.add_child(sv_pill)
	_puhpix_solved_pill_lbl = PopuhovoTheme.make_label("Раскрыто дел: 0", 12, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	sv_pill.add_child(_puhpix_solved_pill_lbl)

	# ── Middle Interactive Corkboard with Red Yarn Threads & 4 Pinned Clue Cards ──
	var board_wrap := Control.new()
	board_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board_wrap.clip_contents = true
	page.add_child(board_wrap)

	_corkboard_canvas = PuhPixCorkboardCanvas.new()
	_corkboard_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	board_wrap.add_child(_corkboard_canvas)

	# 4 Quadrant Pinned Clue Cards anchored to the 4 corners of the corkboard
	_clue_card_panels.clear()
	_clue_status_badges.clear()
	_clue_status_lbls.clear()
	_clue_icon_rects.clear()

	for i in range(PUHPIX_CLUES.size()):
		var clue: Dictionary = PUHPIX_CLUES[i]
		var card := PanelContainer.new()
		card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		card.custom_minimum_size = Vector2(328, 122)
		card.size = Vector2(328, 122)
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card.add_theme_stylebox_override("panel", _make_clue_pin_card_style(false))
		card.gui_input.connect(_on_clue_card_gui_input.bind(i))

		# Anchor into the 4 corkboard corners with exact non-overlapping offsets (clears center brass socket)
		var is_left := (i == 0 or i == 2)
		var is_top := (i == 0 or i == 1)
		if is_left and is_top:
			card.anchor_left = 0.0
			card.anchor_top = 0.0
			card.offset_left = 22.0
			card.offset_top = 18.0
			card.offset_right = 350.0
			card.offset_bottom = 140.0
		elif (not is_left) and is_top:
			card.anchor_left = 1.0
			card.anchor_right = 1.0
			card.anchor_top = 0.0
			card.offset_left = -350.0
			card.offset_top = 18.0
			card.offset_right = -22.0
			card.offset_bottom = 140.0
		elif is_left and (not is_top):
			card.anchor_left = 0.0
			card.anchor_top = 1.0
			card.anchor_bottom = 1.0
			card.offset_left = 22.0
			card.offset_top = -140.0
			card.offset_right = 350.0
			card.offset_bottom = -18.0
		else:
			card.anchor_left = 1.0
			card.anchor_right = 1.0
			card.anchor_top = 1.0
			card.anchor_bottom = 1.0
			card.offset_left = -350.0
			card.offset_top = -140.0
			card.offset_right = -22.0
			card.offset_bottom = -18.0
		board_wrap.add_child(card)
		_clue_card_panels.append(card)

		var c_vbox := VBoxContainer.new()
		c_vbox.add_theme_constant_override("separation", 4)
		c_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(c_vbox)

		# Top crimson tack bar + status pill
		var top_r := HBoxContainer.new()
		top_r.add_theme_constant_override("separation", 6)
		top_r.alignment = BoxContainer.ALIGNMENT_CENTER
		top_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c_vbox.add_child(top_r)

		var num_lbl := PopuhovoTheme.make_label("Улика #%d" % (i + 1), 11, Color("#8a262c"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
		num_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_r.add_child(num_lbl)

		var pin_sp := Control.new()
		pin_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pin_sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_r.add_child(pin_sp)

		var st_badge := _make_badge_pill("Искать в деревне", Color("#6a4222"), Color("#c48f48"), PopuhovoTheme.CREAM_LIGHT, 10)
		st_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_r.add_child(st_badge)
		_clue_status_badges.append(st_badge)
		var st_lbl := st_badge.get_child(0) as Label
		_clue_status_lbls.append(st_lbl)

		# Body row: icon slot + clue title & location hint
		var body_r := HBoxContainer.new()
		body_r.add_theme_constant_override("separation", 9)
		body_r.alignment = BoxContainer.ALIGNMENT_CENTER
		body_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c_vbox.add_child(body_r)

		var slot := _make_wooden_slot_icon(clue["icon"] as Texture2D, 40, 26, false)
		slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		body_r.add_child(slot)
		var ico_r := slot.get_child(0) as TextureRect
		_clue_icon_rects.append(ico_r)

		var txt_col := VBoxContainer.new()
		txt_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		txt_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		txt_col.add_theme_constant_override("separation", 2)
		txt_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		body_r.add_child(txt_col)

		var cl_title := PopuhovoTheme.make_label(str(clue["title"]), 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		cl_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cl_title.max_lines_visible = 2
		cl_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
		txt_col.add_child(cl_title)

		var cl_hint := PopuhovoTheme.make_label("Подсказка: %s" % str(clue["hint"]), 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
		cl_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cl_hint.max_lines_visible = 2
		cl_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		txt_col.add_child(cl_hint)

	# Foreground overlay rendering crisp 3D-shaded crimson/gold pushpins right on each card's top-center rim
	_corkboard_pins_overlay = PuhPixPinsOverlay.new()
	_corkboard_pins_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	board_wrap.add_child(_corkboard_pins_overlay)

	# ── Bottom Detective Action Row (~44px) ──
	var foot_row := HBoxContainer.new()
	foot_row.add_theme_constant_override("separation", 12)
	foot_row.alignment = BoxContainer.ALIGNMENT_CENTER
	page.add_child(foot_row)

	_puhpix_footer_lbl = PopuhovoTheme.make_label(
		"Найди не менее 3 улик в деревне Попухово (нажми на карточку, чтобы услышать наводку Дейла).",
		12,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	_puhpix_footer_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_puhpix_footer_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	foot_row.add_child(_puhpix_footer_lbl)

	_solve_case_btn = _make_carved_icon_button(
		"Раскрыть дело «Пух-Пикс»! (+4 пуговки)",
		TEX_PUHPIX_BADGE,
		13,
		Vector2(340, 42),
		false,
		true
	)
	_solve_case_btn.pressed.connect(_on_solve_puhpix_pressed)
	foot_row.add_child(_solve_case_btn)


func _on_clue_card_gui_input(event: InputEvent, clue_idx: int) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			if clue_idx >= 0 and clue_idx < PUHPIX_CLUES.size():
				AudioSystem.play_page_turn()
				_selected_clue_note = str(PUHPIX_CLUES[clue_idx]["dale_note"])
				if _dale_speech_lbl != null:
					_dale_speech_lbl.text = _selected_clue_note
				if _dale_portrait != null:
					_dale_portrait.trigger_react()
			accept_event()


func _on_solve_puhpix_pressed() -> void:
	var found := _get_puhpix_clues_found()
	if found.size() < 3:
		return
	var solved_ok := _call_solve_puhpix_case()
	if solved_ok:
		AudioSystem.play_coronation_fanfare()
		AudioSystem.play_celebrate_chord()
		_selected_clue_note = "«ДЕЛО РАСКРЫТО! Совы аплодируют, черничный пирог в безопасности, а ты получаешь +4 Радужные пуговки!»"
		if _corkboard_canvas != null:
			_corkboard_canvas.trigger_celebration()
		if _dale_portrait != null:
			_dale_portrait.trigger_react()
		_refresh_header()
		_refresh_puhpix_tab()


# ==============================================================================
# TAB 1: «ЖИВОЙ 16-БИТНЫЙ ТЕАТР НА ТЕАТРАЛЬНОЙ»
# ==============================================================================

func _build_theater_tab(parent: Control) -> void:
	var page := VBoxContainer.new()
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.add_theme_constant_override("separation", 7)
	page.visible = false
	parent.add_child(page)
	_tab_pages.append(page)

	# ── Top (~52% height): Ornate Proscenium Frame + Animated Live 16-bit Stage ──
	var stage_frame := PanelContainer.new()
	stage_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stage_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_frame.custom_minimum_size = Vector2(0, 258)
	var st_sb := StyleBoxFlat.new()
	st_sb.bg_color = Color("#241118")
	st_sb.border_color = Color("#c89338")
	st_sb.set_border_width_all(3)
	st_sb.set_corner_radius_all(8)
	st_sb.content_margin_left = 3
	st_sb.content_margin_right = 3
	st_sb.content_margin_top = 3
	st_sb.content_margin_bottom = 3
	stage_frame.add_theme_stylebox_override("panel", st_sb)
	page.add_child(stage_frame)

	var stage_stack := Control.new()
	stage_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage_stack.clip_contents = true
	stage_frame.add_child(stage_stack)

	_stage_canvas = LiveTheaterStageCanvas.new()
	_stage_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage_stack.add_child(_stage_canvas)

	# Rich Gilded Crimson-Velvet Theater Subtitle Ribbon docked at stage bottom
	var sub_bar := PanelContainer.new()
	sub_bar.anchor_left = 0.0
	sub_bar.anchor_right = 1.0
	sub_bar.anchor_top = 1.0
	sub_bar.anchor_bottom = 1.0
	sub_bar.offset_left = 14.0
	sub_bar.offset_right = -14.0
	sub_bar.offset_top = -35.0
	sub_bar.offset_bottom = -3.0
	var sub_sb := StyleBoxFlat.new()
	sub_sb.bg_color = Color("#2a1118")
	sub_sb.border_color = Color("#d8a84a")
	sub_sb.set_border_width_all(2)
	sub_sb.set_corner_radius_all(6)
	sub_sb.shadow_color = Color(0.05, 0.01, 0.02, 0.52)
	sub_sb.shadow_size = 3
	sub_sb.shadow_offset = Vector2(0, 2)
	sub_sb.content_margin_left = 2
	sub_sb.content_margin_right = 2
	sub_sb.content_margin_top = 2
	sub_sb.content_margin_bottom = 2
	sub_bar.add_theme_stylebox_override("panel", sub_sb)
	stage_stack.add_child(sub_bar)

	var sub_inner := PanelContainer.new()
	sub_inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sub_inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var sub_in_sb := StyleBoxFlat.new()
	sub_in_sb.bg_color = Color(0.20, 0.07, 0.11, 0.94)
	sub_in_sb.border_color = Color(0.92, 0.76, 0.38, 0.58)
	sub_in_sb.set_border_width_all(1)
	sub_in_sb.set_corner_radius_all(4)
	sub_in_sb.content_margin_left = 10
	sub_in_sb.content_margin_right = 10
	sub_in_sb.content_margin_top = 1
	sub_in_sb.content_margin_bottom = 1
	sub_inner.add_theme_stylebox_override("panel", sub_in_sb)
	sub_bar.add_child(sub_inner)

	var sub_row := HBoxContainer.new()
	sub_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sub_row.add_theme_constant_override("separation", 8)
	sub_row.alignment = BoxContainer.ALIGNMENT_CENTER
	sub_inner.add_child(sub_row)

	var masks_ico := TextureRect.new()
	masks_ico.texture = TEX_THEATER_MASKS
	masks_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	masks_ico.custom_minimum_size = Vector2(22, 22)
	masks_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	masks_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	masks_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sub_row.add_child(masks_ico)

	_stage_subtitle_lbl = PopuhovoTheme.make_label(
		"Занавес готов! Выбери пьесу ниже и нажми «Поставить спектакль!»",
		13,
		PopuhovoTheme.CREAM_LIGHT,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	_stage_subtitle_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stage_subtitle_lbl.clip_text = true
	_stage_subtitle_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_stage_subtitle_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.02, 0.04, 0.90))
	_stage_subtitle_lbl.add_theme_constant_override("outline_size", 1)
	sub_row.add_child(_stage_subtitle_lbl)

	var masks_bal := Control.new()
	masks_bal.custom_minimum_size = Vector2(22, 1)
	sub_row.add_child(masks_bal)

	# ── Director Toolbar: Spotlight Theme Toggles + Playbills Counter ──
	var dir_row := HBoxContainer.new()
	dir_row.add_theme_constant_override("separation", 8)
	dir_row.alignment = BoxContainer.ALIGNMENT_CENTER
	page.add_child(dir_row)

	var sp_lbl := PopuhovoTheme.make_label("Софиты:", 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	dir_row.add_child(sp_lbl)

	_spotlight_btns.clear()
	for si in range(SPOTLIGHT_THEMES.size()):
		var st: Dictionary = SPOTLIGHT_THEMES[si]
		var sbtn := _make_compact_button(str(st["label"]), 12, Vector2(158, 34), 16)
		sbtn.pressed.connect(_on_spotlight_selected.bind(si))
		dir_row.add_child(sbtn)
		_spotlight_btns.append(sbtn)

	var d_sp := Control.new()
	d_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dir_row.add_child(d_sp)

	var pb_pill := PanelContainer.new()
	pb_pill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pb_pill.add_theme_stylebox_override("panel", _make_darkpill_style("normal", 10, 4))
	dir_row.add_child(pb_pill)

	var pb_row := HBoxContainer.new()
	pb_row.add_theme_constant_override("separation", 6)
	pb_row.alignment = BoxContainer.ALIGNMENT_CENTER
	pb_pill.add_child(pb_row)

	var pb_ico := TextureRect.new()
	pb_ico.texture = TEX_THEATER_POSTER
	pb_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pb_ico.custom_minimum_size = Vector2(18, 18)
	pb_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pb_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pb_row.add_child(pb_ico)

	_playbills_lbl = PopuhovoTheme.make_label("Афиш: 0 / 3", 12, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_playbills_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.90))
	_playbills_lbl.add_theme_constant_override("outline_size", 1)
	pb_row.add_child(_playbills_lbl)

	# ── 3 Canon Play Selector Cards ──
	var plays_row := HBoxContainer.new()
	plays_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	plays_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	plays_row.add_theme_constant_override("separation", 10)
	page.add_child(plays_row)

	_play_cards.clear()
	_play_card_badges.clear()
	for pi in range(THEATER_PLAYS.size()):
		var play: Dictionary = THEATER_PLAYS[pi]
		var card := PanelContainer.new()
		card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card.add_theme_stylebox_override("panel", _make_cell_frame_style("normal", 17, 15, false))
		card.gui_input.connect(_on_play_card_gui_input.bind(pi))
		plays_row.add_child(card)
		_play_cards.append(card)

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 4)
		cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(cv)

		var head_r := HBoxContainer.new()
		head_r.add_theme_constant_override("separation", 7)
		head_r.alignment = BoxContainer.ALIGNMENT_CENTER
		head_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.add_child(head_r)

		var pslot := _make_wooden_slot_icon(TEX_THEATER_POSTER, 32, 22, pi == 0)
		pslot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		head_r.add_child(pslot)

		var ptitle := PopuhovoTheme.make_label(str(play["title"]), 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
		ptitle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ptitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ptitle.max_lines_visible = 2
		ptitle.mouse_filter = Control.MOUSE_FILTER_IGNORE
		head_r.add_child(ptitle)

		var psub := PopuhovoTheme.make_label(str(play["subtitle"]), 11, Color("#7e4512"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
		psub.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.add_child(psub)

		var pblurb := PopuhovoTheme.make_label(str(play["blurb"]), 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
		pblurb.size_flags_vertical = Control.SIZE_EXPAND_FILL
		pblurb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		pblurb.max_lines_visible = 3
		pblurb.add_theme_constant_override("line_spacing", 0)
		pblurb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.add_child(pblurb)

		var pbadge := PopuhovoTheme.make_label("★ Премьера ждёт!", 11, Color("#6b3c14"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
		pbadge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cv.add_child(pbadge)
		_play_card_badges.append(pbadge)

	# ── Bottom Stage Play Button Row (~44px) ──
	var t_foot := HBoxContainer.new()
	t_foot.add_theme_constant_override("separation", 12)
	t_foot.alignment = BoxContainer.ALIGNMENT_CENTER
	page.add_child(t_foot)

	_theater_footer_lbl = PopuhovoTheme.make_label(
		"Награда за постановку: Театральная афиша с отпечатком лапки в черничных чернилах + Радужные пуговки!",
		12,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	_theater_footer_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_theater_footer_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t_foot.add_child(_theater_footer_lbl)

	_stage_play_btn = _make_carved_icon_button(
		"Поставить спектакль!",
		TEX_THEATER_POSTER,
		14,
		Vector2(252, 42),
		false,
		true
	)
	_stage_play_btn.pressed.connect(_on_stage_play_pressed)
	t_foot.add_child(_stage_play_btn)


func _on_spotlight_selected(idx: int) -> void:
	if _stage_canvas != null:
		_stage_canvas.spotlight_index = clampi(idx, 0, SPOTLIGHT_THEMES.size() - 1)
		_stage_canvas.queue_redraw()
	_refresh_spotlight_buttons()


func _on_play_card_gui_input(event: InputEvent, play_idx: int) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			if _play_running:
				return
			AudioSystem.play_ui_click()
			_selected_play_idx = clampi(play_idx, 0, THEATER_PLAYS.size() - 1)
			_refresh_theater_tab()
			accept_event()


func _on_stage_play_pressed() -> void:
	if _play_running:
		return
	var play: Dictionary = THEATER_PLAYS[clampi(_selected_play_idx, 0, THEATER_PLAYS.size() - 1)]
	_play_running = true
	_play_elapsed = 0.0
	_play_last_act = -1
	if _stage_canvas != null:
		_stage_canvas.selected_play_id = str(play["id"])
		_stage_canvas.is_playing = true
		_stage_canvas.current_act = 0
		_stage_canvas.act_progress = 0.0
	if _stage_play_btn != null:
		_stage_play_btn.disabled = true
		_set_carved_icon_button(_stage_play_btn, "Идёт спектакль · Акт 1 / 4", TEX_THEATER_POSTER)
	AudioSystem.play_theater_curtain_chimes()
	_on_theater_act_started(0)


func _on_theater_act_started(act_idx: int) -> void:
	var play: Dictionary = THEATER_PLAYS[clampi(_selected_play_idx, 0, THEATER_PLAYS.size() - 1)]
	var acts: Array = play.get("acts", [])
	var melodies: Array = play.get("melodies", [])
	if _stage_subtitle_lbl != null and act_idx >= 0 and act_idx < acts.size():
		_stage_subtitle_lbl.text = str(acts[act_idx])
	if _stage_play_btn != null:
		_set_carved_icon_button(_stage_play_btn, "Идёт спектакль · Акт %d / 4" % (act_idx + 1), TEX_THEATER_POSTER)
	if act_idx >= 0 and act_idx < melodies.size():
		AudioSystem.play_flute_melody(melodies[act_idx] as Array, 0.11)
	if act_idx == 1:
		AudioSystem.play_chirp("snezhik")
	elif act_idx == 3:
		AudioSystem.play_chirp("player_baby")
		if _stage_canvas != null:
			_stage_canvas.trigger_finale_confetti()


func _finish_theater_play() -> void:
	var play: Dictionary = THEATER_PLAYS[clampi(_selected_play_idx, 0, THEATER_PLAYS.size() - 1)]
	var play_id: String = str(play["id"])
	_play_running = false
	_play_elapsed = 0.0
	_play_last_act = -1
	if _stage_canvas != null:
		_stage_canvas.is_playing = false
		_stage_canvas.trigger_finale_confetti()
	AudioSystem.play_theater_curtain_chimes()
	AudioSystem.play_celebrate_chord()
	_call_record_theater_play(play_id)
	if _stage_subtitle_lbl != null:
		_stage_subtitle_lbl.text = "БРАВО! Зал скандирует «Мух-мух!», а в коллекцию добавлена Театральная афиша!"
	_refresh_header()
	_refresh_theater_tab()


func _stop_theater_play() -> void:
	_play_running = false
	_play_elapsed = 0.0
	_play_last_act = -1
	if _stage_canvas != null:
		_stage_canvas.is_playing = false


# ==============================================================================
# TAB 2: «БИБЛИОТЕКА ЛАРНА, ПОПУХОВЫЙ СЛОВАРЬ И ИМЯ ИЗ САМОЦВЕТОВ»
# ==============================================================================

func _build_library_tab(parent: Control) -> void:
	var page := VBoxContainer.new()
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.add_theme_constant_override("separation", 8)
	page.visible = false
	parent.add_child(page)
	_tab_pages.append(page)

	# ── Top 3-Pill Sub-Selector Row (~36px) ──
	var sub_hdr := HBoxContainer.new()
	sub_hdr.add_theme_constant_override("separation", 7)
	sub_hdr.alignment = BoxContainer.ALIGNMENT_CENTER
	page.add_child(sub_hdr)

	var sub_specs: Array[Dictionary] = [
		{"label": "Сказки Ларна и Снежикопедия", "icon": TEX_LARN_STORYBOOK, "w": 248.0, "idx": LIB_SUB_BOOKS},
		{"label": "Попуховый словарь", "icon": TEX_FLUTE, "w": 180.0, "idx": LIB_SUB_DICT},
		{"label": "Имя из самоцветов", "icon": TEX_AMETHYST, "w": 180.0, "idx": LIB_SUB_GEMS},
	]
	_lib_sub_btns.clear()
	for sp: Dictionary in sub_specs:
		var sbtn := _make_carved_icon_button(str(sp["label"]), sp["icon"] as Texture2D, 12, Vector2(float(sp["w"]), 34.0), true, false)
		sbtn.pressed.connect(_on_lib_sub_pressed.bind(int(sp["idx"])))
		sub_hdr.add_child(sbtn)
		_lib_sub_btns.append(sbtn)

	var sub_sp := Control.new()
	sub_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sub_hdr.add_child(sub_sp)

	var sub_pill := PanelContainer.new()
	sub_pill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sub_pill.add_theme_stylebox_override("panel", _make_darkpill_style("normal", 10, 4))
	sub_hdr.add_child(sub_pill)

	_lib_sub_status_lbl = PopuhovoTheme.make_label("Прочитано: 0 / 5", 12, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_lib_sub_status_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.90))
	_lib_sub_status_lbl.add_theme_constant_override("outline_size", 1)
	sub_pill.add_child(_lib_sub_status_lbl)

	# Sub-Pages Holder (~912 x 458px)
	var sub_holder := Control.new()
	sub_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sub_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(sub_holder)

	_lib_sub_pages.clear()
	_build_lib_books_subpage(sub_holder)
	_build_lib_dictionary_subpage(sub_holder)
	_build_lib_gems_subpage(sub_holder)


func _on_lib_sub_pressed(sub_idx: int) -> void:
	_switch_lib_sub(sub_idx)


func _switch_lib_sub(sub_idx: int) -> void:
	_active_lib_sub = clampi(sub_idx, LIB_SUB_BOOKS, LIB_SUB_GEMS)
	if _active_lib_sub != LIB_SUB_GEMS and _gem_name_input != null and _gem_name_input.has_focus():
		_gem_name_input.release_focus()
	for i in range(_lib_sub_pages.size()):
		_lib_sub_pages[i].visible = (i == _active_lib_sub)
	for i in range(_lib_sub_btns.size()):
		_style_mode_tab_button(_lib_sub_btns[i], i == _active_lib_sub)
	_refresh_library_tab()


# ── Sub-Tab 2.0: «Сказки Ларна и Снежикопедия» ──
func _build_lib_books_subpage(parent: Control) -> void:
	var split := HBoxContainer.new()
	split.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	split.add_theme_constant_override("separation", 12)
	parent.add_child(split)
	_lib_sub_pages.append(split)

	# Left Bookshelf Well (~37%)
	var list_well := PanelContainer.new()
	list_well.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_well.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list_well.size_flags_stretch_ratio = 37.0
	list_well.add_theme_stylebox_override("panel", _make_scroll_well_style())
	split.add_child(list_well)

	_books_scroll = ScrollContainer.new()
	_books_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_books_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_books_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	list_well.add_child(_books_scroll)

	_books_list_vbox = VBoxContainer.new()
	_books_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_books_list_vbox.add_theme_constant_override("separation", 6)
	_attach_flush_scroll_child(_books_scroll, _books_list_vbox, 6)

	# Right Cozy Parchment Reader Page (~63%)
	var reader_card := PanelContainer.new()
	reader_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	reader_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reader_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	reader_card.size_flags_stretch_ratio = 63.0
	reader_card.add_theme_stylebox_override("panel", _make_cell_frame_style("today", 20, 16, false))
	split.add_child(reader_card)

	var rv := VBoxContainer.new()
	rv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rv.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rv.add_theme_constant_override("separation", 8)
	reader_card.add_child(rv)

	var rh := HBoxContainer.new()
	rh.add_theme_constant_override("separation", 12)
	rh.alignment = BoxContainer.ALIGNMENT_CENTER
	rv.add_child(rh)

	_reader_icon_rect = TextureRect.new()
	_reader_icon_rect.texture = TEX_LARN_STORYBOOK
	_reader_icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_reader_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_reader_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_reader_icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var r_med := _make_wreath_medallion(_reader_icon_rect, 62, 13)
	r_med.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rh.add_child(r_med)

	var r_meta := VBoxContainer.new()
	r_meta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r_meta.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r_meta.add_theme_constant_override("separation", 3)
	rh.add_child(r_meta)

	_reader_title_lbl = PopuhovoTheme.make_label("Как появились попушки", 18, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_reader_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r_meta.add_child(_reader_title_lbl)

	_reader_author_lbl = PopuhovoTheme.make_label("Сказки Ларна для Оцелотика · 3 года", 12, Color("#7c4712"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	r_meta.add_child(_reader_author_lbl)

	_reader_read_pill = _make_badge_pill("Не прочитано", Color("#6a4222"), Color("#c48f48"), PopuhovoTheme.CREAM_LIGHT, 11)
	_reader_read_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rh.add_child(_reader_read_pill)
	_reader_read_lbl = _reader_read_pill.get_child(0) as Label

	var r_div := ColorRect.new()
	r_div.custom_minimum_size = Vector2(0, 2)
	r_div.color = Color(0.62, 0.42, 0.22, 0.40)
	rv.add_child(r_div)

	var body_panel := PanelContainer.new()
	body_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_panel.add_theme_stylebox_override(
		"panel",
		_make_parchment_inset_style(Color(0.992, 0.966, 0.902, 0.94), Color("#c99d5e"), 14, 12, 8)
	)
	rv.add_child(body_panel)

	_reader_scroll = ScrollContainer.new()
	_reader_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_reader_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_reader_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body_panel.add_child(_reader_scroll)

	_reader_body_lbl = PopuhovoTheme.make_label("", 14, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT)
	_reader_body_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_reader_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_reader_body_lbl.add_theme_constant_override("line_spacing", 4)
	_attach_flush_scroll_child(_reader_scroll, _reader_body_lbl, 8)

	var r_foot := HBoxContainer.new()
	r_foot.add_theme_constant_override("separation", 8)
	r_foot.alignment = BoxContainer.ALIGNMENT_CENTER
	rv.add_child(r_foot)

	var r_tip := PopuhovoTheme.make_label("Нажми на любую книгу слева, чтобы открыть и отметить её прочитанной.", 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
	r_tip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r_foot.add_child(r_tip)

	_reader_mark_btn = _make_compact_button("Отметить прочитанной ✓", 12, Vector2(182, 32), 10)
	_reader_mark_btn.pressed.connect(_on_mark_current_book_pressed)
	r_foot.add_child(_reader_mark_btn)


func _on_book_card_selected(book_idx: int) -> void:
	_selected_book_idx = clampi(book_idx, 0, LARN_BOOKS.size() - 1)
	AudioSystem.play_page_turn()
	var bid: String = str(LARN_BOOKS[_selected_book_idx]["id"])
	_call_mark_book_read(bid)
	_refresh_library_tab()


func _on_mark_current_book_pressed() -> void:
	var bid: String = str(LARN_BOOKS[clampi(_selected_book_idx, 0, LARN_BOOKS.size() - 1)]["id"])
	_call_mark_book_read(bid)
	AudioSystem.play_pickup()
	_refresh_library_tab()


# ── Sub-Tab 2.1: «Тональный Попуховый словарь» ──
func _build_lib_dictionary_subpage(parent: Control) -> void:
	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 7)
	vbox.visible = false
	parent.add_child(vbox)
	_lib_sub_pages.append(vbox)

	# Top Intro + Altar Status Ribbon
	var hdr_card := PanelContainer.new()
	hdr_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hdr_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_card.add_theme_stylebox_override("panel", _make_pill_style("normal", 12, 7, Color(1.03, 0.99, 0.90, 1.0)))
	vbox.add_child(hdr_card)

	var hrow := HBoxContainer.new()
	hrow.add_theme_constant_override("separation", 10)
	hrow.alignment = BoxContainer.ALIGNMENT_CENTER
	hdr_card.add_child(hrow)

	var f_slot := _make_wooden_slot_icon(TEX_FLUTE, 34, 24, true)
	hrow.add_child(f_slot)

	var intro_col := VBoxContainer.new()
	intro_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	intro_col.add_theme_constant_override("separation", 1)
	hrow.add_child(intro_col)

	var intro_t := PopuhovoTheme.make_label("Тональный Попуховый словарь · Нажми «Пропищать ♪» на любой фразе!", 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	intro_col.add_child(intro_t)

	_dict_playing_lbl = PopuhovoTheme.make_label("В Попухово тон писка меняет весь смысл — попробуй спеть древнюю мелодию Попухового алтаря!", 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
	_dict_playing_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dict_playing_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro_col.add_child(_dict_playing_lbl)

	var alt_pill := PanelContainer.new()
	alt_pill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	alt_pill.add_theme_stylebox_override("panel", _make_darkpill_style("normal", 10, 4))
	hrow.add_child(alt_pill)

	_dict_altar_lbl = PopuhovoTheme.make_label("Алтарь: ждёт напев ♪", 11, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_dict_altar_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.90))
	_dict_altar_lbl.add_theme_constant_override("outline_size", 1)
	alt_pill.add_child(_dict_altar_lbl)

	# 2-Column Scrollable Phrasebook Grid
	var dict_well := PanelContainer.new()
	dict_well.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dict_well.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dict_well.add_theme_stylebox_override("panel", _make_scroll_well_style())
	vbox.add_child(dict_well)

	_dict_scroll = ScrollContainer.new()
	_dict_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dict_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dict_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	dict_well.add_child(_dict_scroll)

	_dict_grid = GridContainer.new()
	_dict_grid.columns = 2
	_dict_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dict_grid.add_theme_constant_override("h_separation", 8)
	_dict_grid.add_theme_constant_override("v_separation", 7)
	_attach_flush_scroll_child(_dict_scroll, _dict_grid, 6)

	for pi in range(POPUH_DICTIONARY.size()):
		var entry: Dictionary = POPUH_DICTIONARY[pi]
		var is_altar := bool(entry.get("is_altar", false))
		var card := PanelContainer.new()
		card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(0, 86)
		var frame_kind := "festival" if is_altar else "normal"
		card.add_theme_stylebox_override("panel", _make_cell_frame_style(frame_kind, 12, 8, false))
		_dict_grid.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		card.add_child(row)

		var txt_col := VBoxContainer.new()
		txt_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		txt_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		txt_col.add_theme_constant_override("separation", 2)
		row.add_child(txt_col)

		var ph_lbl := PopuhovoTheme.make_label(
			str(entry["phrase"]),
			13 if not is_altar else 12,
			Color("#7a3706") if is_altar else PopuhovoTheme.INK_DARK,
			HORIZONTAL_ALIGNMENT_LEFT,
			true
		)
		ph_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ph_lbl.max_lines_visible = 2
		txt_col.add_child(ph_lbl)

		var mn_lbl := PopuhovoTheme.make_label("→ %s" % str(entry["meaning"]), 12, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		mn_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		mn_lbl.max_lines_visible = 2
		txt_col.add_child(mn_lbl)

		var nt_lbl := PopuhovoTheme.make_label(str(entry["note"]), 10, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
		nt_lbl.clip_text = true
		nt_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		txt_col.add_child(nt_lbl)

		var sing_btn := _make_carved_icon_button(
			"Пропищать ♪",
			null,
			12,
			Vector2(118, 36),
			true,
			is_altar
		)
		sing_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sing_btn.pressed.connect(_on_dictionary_phrase_pressed.bind(pi))
		row.add_child(sing_btn)

	PopuhovoTheme.set_scroll_children_pass(_dict_grid)


func _on_dictionary_phrase_pressed(idx: int) -> void:
	if idx < 0 or idx >= POPUH_DICTIONARY.size():
		return
	var entry: Dictionary = POPUH_DICTIONARY[idx]
	var freqs: Array = entry.get("freqs", [523.25, 659.25])
	var step: float = float(entry.get("step", 0.11))
	var is_trepuh: bool = bool(entry.get("is_trepuh", false))
	var is_altar: bool = bool(entry.get("is_altar", false))

	if is_trepuh:
		AudioSystem.play_chirp("trepuh_state")
		AudioSystem.play_flute_note(220.0, 0.28, 0.18)
	elif is_altar:
		AudioSystem.play_flute_melody(freqs, step)
		AudioSystem.play_coronation_fanfare()
		_call_mark_altar_melody_sung()
		_refresh_header()
		_refresh_library_tab()
	else:
		AudioSystem.play_flute_melody(freqs, step)
		AudioSystem.play_flute_note(float(freqs[freqs.size() - 1]), 0.34, 0.16)

	if _dict_playing_lbl != null:
		if is_altar:
			_dict_playing_lbl.text = "♪ Прозвучал напев Попухового алтаря: «%s» — древние руны отозвались теплом!" % str(entry["phrase"])
		else:
			_dict_playing_lbl.text = "♪ Звучит: «%s» — %s" % [str(entry["phrase"]), str(entry["meaning"])]


# ── Sub-Tab 2.2: «Имя из самоцветов» ──
func _build_lib_gems_subpage(parent: Control) -> void:
	var vbox := VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 8)
	vbox.visible = false
	parent.add_child(vbox)
	_lib_sub_pages.append(vbox)

	# Top Sparkling 16-bit Velvet-and-Gem Live Preview Plaque (~240px, matching 860x236 native ratio)
	_gem_plaque_canvas = GemMosaicPlaqueCanvas.new()
	_gem_plaque_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gem_plaque_canvas.custom_minimum_size = Vector2(0, 240)
	vbox.add_child(_gem_plaque_canvas)

	# Bottom Workshop Controls Card
	var ctrl_card := PanelContainer.new()
	ctrl_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ctrl_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ctrl_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ctrl_card.add_theme_stylebox_override("panel", _make_cell_frame_style("normal", 18, 12, false))
	vbox.add_child(ctrl_card)

	var cv := VBoxContainer.new()
	cv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cv.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cv.add_theme_constant_override("separation", 8)
	ctrl_card.add_child(cv)

	# Row 1: LineEdit Name Input (up to 14 chars)
	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 10)
	name_row.alignment = BoxContainer.ALIGNMENT_CENTER
	cv.add_child(name_row)

	var n_lbl := PopuhovoTheme.make_label("Надпись на табличке (до 14 символов):", 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	name_row.add_child(n_lbl)

	_gem_name_input = LineEdit.new()
	_gem_name_input.max_length = 14
	_gem_name_input.placeholder_text = "ПОПУШОК"
	_gem_name_input.text = "ПОПУШОК"
	_gem_name_input.custom_minimum_size = Vector2(280, 36)
	_gem_name_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gem_name_input.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_gem_name_input.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	_gem_name_input.add_theme_font_size_override("font_size", 16)
	_gem_name_input.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	_gem_name_input.add_theme_color_override("font_placeholder_color", PopuhovoTheme.INK_MUTED)
	_gem_name_input.add_theme_color_override("caret_color", Color("#7b3e0d"))
	var le_sb := StyleBoxFlat.new()
	le_sb.bg_color = Color("#fdf7e7")
	le_sb.border_color = Color("#6b4522")
	le_sb.set_border_width_all(2)
	le_sb.set_corner_radius_all(7)
	le_sb.content_margin_left = 12
	le_sb.content_margin_right = 12
	le_sb.content_margin_top = 6
	le_sb.content_margin_bottom = 6
	le_sb.shadow_color = Color(0.24, 0.13, 0.04, 0.18)
	le_sb.shadow_size = 2
	le_sb.shadow_offset = Vector2(0, 1)
	var le_focus := StyleBoxFlat.new()
	le_focus.bg_color = Color("#fffdf5")
	le_focus.border_color = Color("#d89c2e")
	le_focus.set_border_width_all(2)
	le_focus.set_corner_radius_all(7)
	le_focus.content_margin_left = 12
	le_focus.content_margin_right = 12
	le_focus.content_margin_top = 6
	le_focus.content_margin_bottom = 6
	_gem_name_input.add_theme_stylebox_override("normal", le_sb)
	_gem_name_input.add_theme_stylebox_override("focus", le_focus)
	_gem_name_input.text_changed.connect(_on_gem_name_changed)
	name_row.add_child(_gem_name_input)

	_gem_char_count_lbl = PopuhovoTheme.make_label("7 / 14", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_gem_char_count_lbl.custom_minimum_size = Vector2(52, 0)
	name_row.add_child(_gem_char_count_lbl)

	# Row 2: 5 Clickable Gem-Color Toggles
	var gem_lbl := PopuhovoTheme.make_label("Самоцветы для инкрустации (выбери один или несколько — буквы засияют по очереди):", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
	cv.add_child(gem_lbl)

	var gems_row := HBoxContainer.new()
	gems_row.add_theme_constant_override("separation", 8)
	gems_row.alignment = BoxContainer.ALIGNMENT_CENTER
	cv.add_child(gems_row)

	_gem_toggle_btns.clear()
	for spec: Dictionary in GEM_SPECS:
		var gid: String = str(spec["id"])
		var gbtn := _make_carved_icon_button(str(spec["label"]), spec["icon"] as Texture2D, 13, Vector2(0, 44), true, false)
		gbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		gbtn.pressed.connect(_on_gem_toggle_pressed.bind(gid))
		gems_row.add_child(gbtn)
		_gem_toggle_btns[gid] = gbtn

	# Row 3: Save Button & Status
	var save_row := HBoxContainer.new()
	save_row.add_theme_constant_override("separation", 12)
	save_row.alignment = BoxContainer.ALIGNMENT_CENTER
	cv.add_child(save_row)

	_gem_save_status_lbl = PopuhovoTheme.make_label(
		"Каждая буква сияет как настоящий самоцвет из Корневых Нор и Хрустального берега!",
		12,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	_gem_save_status_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gem_save_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	save_row.add_child(_gem_save_status_lbl)

	var save_btn := _make_carved_icon_button("Сохранить табличку ★", TEX_AMETHYST, 14, Vector2(246, 42), false, true)
	save_btn.pressed.connect(_on_save_gem_mosaic_pressed)
	save_row.add_child(save_btn)


func _on_gem_name_changed(new_text: String) -> void:
	if _gem_char_count_lbl != null:
		_gem_char_count_lbl.text = "%d / 14" % new_text.length()
	if _gem_plaque_canvas != null:
		_gem_plaque_canvas.display_text = new_text if not new_text.strip_edges().is_empty() else "ПОПУШОК"
		_gem_plaque_canvas.queue_redraw()


func _on_gem_toggle_pressed(gem_id: String) -> void:
	if _active_gem_ids.has(gem_id):
		if _active_gem_ids.size() > 1:
			_active_gem_ids.erase(gem_id)
	else:
		_active_gem_ids.append(gem_id)
	AudioSystem.play_pickup()
	_refresh_gems_subpage()


func _on_save_gem_mosaic_pressed() -> void:
	var txt: String = _gem_name_input.text.strip_edges() if _gem_name_input != null else "ПОПУШОК"
	if txt.is_empty():
		txt = "ПОПУШОК"
		if _gem_name_input != null:
			_gem_name_input.text = txt
	var gems_copy: Array[String] = _active_gem_ids.duplicate()
	if gems_copy.is_empty():
		gems_copy = ["amethyst"]
	_call_set_gem_mosaic(txt, gems_copy)
	AudioSystem.play_celebrate_chord()
	if _gem_plaque_canvas != null:
		_gem_plaque_canvas.display_text = txt
		_gem_plaque_canvas.active_gems = gems_copy
		_gem_plaque_canvas.trigger_save_sparkle()
	if _gem_save_status_lbl != null:
		_gem_save_status_lbl.text = "✓ Самоцветная табличка «%s» бережно сохранена в хрониках Попухово!" % txt
		_gem_save_status_lbl.add_theme_color_override("font_color", Color("#2a6232"))
	_refresh_header()


# ==============================================================================
# TAB 3: «ЖУРНАЛ ПОПУШКОВЫХ МОД» + КАРИКАТУРА ПРО ЛЕЧЕБНОГО
# ==============================================================================

func _build_fashion_tab(parent: Control) -> void:
	var split := HBoxContainer.new()
	split.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	split.add_theme_constant_override("separation", 14)
	split.visible = false
	parent.add_child(split)
	_tab_pages.append(split)

	# ── Left (~45%): Ornate Glossy Fairytale Magazine Cover Mockup ──
	var cover_outer := PanelContainer.new()
	cover_outer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cover_outer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cover_outer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cover_outer.size_flags_stretch_ratio = 45.0
	var cov_sb := StyleBoxFlat.new()
	cov_sb.bg_color = Color("#5b2919")
	cov_sb.border_color = Color("#d8a440")
	cov_sb.set_border_width_all(3)
	cov_sb.set_corner_radius_all(9)
	cov_sb.content_margin_left = 4
	cov_sb.content_margin_right = 4
	cov_sb.content_margin_top = 4
	cov_sb.content_margin_bottom = 4
	cover_outer.add_theme_stylebox_override("panel", cov_sb)
	split.add_child(cover_outer)

	var cov_stack := Control.new()
	cov_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cov_stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cov_stack.clip_contents = true
	cover_outer.add_child(cov_stack)

	_mag_backdrop = MagazineCoverBackdropCanvas.new()
	_mag_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cov_stack.add_child(_mag_backdrop)

	var cov_pad := MarginContainer.new()
	cov_pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cov_pad.add_theme_constant_override("margin_left", 26)
	cov_pad.add_theme_constant_override("margin_right", 26)
	cov_pad.add_theme_constant_override("margin_top", 22)
	cov_pad.add_theme_constant_override("margin_bottom", 24)
	cov_stack.add_child(cov_pad)

	var cov_vbox := VBoxContainer.new()
	cov_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cov_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cov_vbox.add_theme_constant_override("separation", 6)
	cov_pad.add_child(cov_vbox)

	# Regal Gilded Crimson-Velvet Storybook Masthead Ribbon (double antique-gold trim!)
	var mast := PanelContainer.new()
	var mast_sb := StyleBoxFlat.new()
	mast_sb.bg_color = Color("#6d1e2b")
	mast_sb.border_color = Color("#dfb14f")
	mast_sb.set_border_width_all(2)
	mast_sb.set_corner_radius_all(6)
	mast_sb.shadow_color = Color(0.18, 0.05, 0.06, 0.36)
	mast_sb.shadow_size = 3
	mast_sb.shadow_offset = Vector2(0, 2)
	mast_sb.content_margin_left = 3
	mast_sb.content_margin_right = 3
	mast_sb.content_margin_top = 3
	mast_sb.content_margin_bottom = 3
	mast.add_theme_stylebox_override("panel", mast_sb)
	cov_vbox.add_child(mast)

	var mast_inner := PanelContainer.new()
	var mast_in_sb := StyleBoxFlat.new()
	mast_in_sb.bg_color = Color("#5a1622")
	mast_in_sb.border_color = Color(0.95, 0.80, 0.42, 0.68)
	mast_in_sb.set_border_width_all(1)
	mast_in_sb.set_corner_radius_all(4)
	mast_in_sb.content_margin_left = 10
	mast_in_sb.content_margin_right = 10
	mast_in_sb.content_margin_top = 4
	mast_in_sb.content_margin_bottom = 4
	mast_inner.add_theme_stylebox_override("panel", mast_in_sb)
	mast.add_child(mast_inner)

	var mast_v := VBoxContainer.new()
	mast_v.add_theme_constant_override("separation", 1)
	mast_inner.add_child(mast_v)

	var mast_title := PopuhovoTheme.make_label("ЖУРНАЛ ПОПУШКОВЫХ МОД", 15, Color("#fff6de"), HORIZONTAL_ALIGNMENT_CENTER, true)
	mast_title.add_theme_color_override("font_outline_color", Color(0.16, 0.02, 0.05, 0.94))
	mast_title.add_theme_constant_override("outline_size", 1)
	mast_v.add_child(mast_title)

	_mag_issue_lbl = PopuhovoTheme.make_label("Выпуск 1 · Лето, день 1", 11, Color("#f5d78c"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	mast_v.add_child(_mag_issue_lbl)

	# Seasonal Headline Ribbon
	var head_pill := PanelContainer.new()
	head_pill.add_theme_stylebox_override("panel", _make_parchment_inset_style(Color(0.99, 0.94, 0.80, 0.92), Color("#c68e32"), 8, 3, 6))
	cov_vbox.add_child(head_pill)

	_mag_headline_lbl = PopuhovoTheme.make_label("Ягодный шик под Тёплым куполом!", 12, Color("#6e242c"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_mag_headline_lbl.clip_text = true
	_mag_headline_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	head_pill.add_child(_mag_headline_lbl)

	# Center Cover Star: Live Animated Player Popushok with Full Wardrobe!
	var star_center := CenterContainer.new()
	star_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	star_center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cov_vbox.add_child(star_center)

	_mag_player_portrait = PopuhovoTheme.make_popushok_portrait("player_baby", "crown_grey", 3, true)
	_mag_player_portrait.show_player_wardrobe = true
	_mag_player_portrait.tooltip_text = "Звезда номера! Нажми, чтобы попозировать для обложки"
	star_center.add_child(_mag_player_portrait)

	# Equipped Wardrobe Mini-Ledger (2x2 clean pill grid)
	var outfit_card := PanelContainer.new()
	outfit_card.add_theme_stylebox_override("panel", _make_parchment_inset_style(Color(0.99, 0.96, 0.89, 0.90), Color("#b88642"), 9, 6, 7))
	cov_vbox.add_child(outfit_card)

	var w_grid := GridContainer.new()
	w_grid.columns = 2
	w_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	w_grid.add_theme_constant_override("h_separation", 8)
	w_grid.add_theme_constant_override("v_separation", 3)
	outfit_card.add_child(w_grid)

	_mag_wardrobe_lbls.clear()
	for slot_key: String in ["head", "neck", "face", "aura"]:
		var s_lbl := PopuhovoTheme.make_label("%s: —" % str(WARDROBE_SLOT_LABELS[slot_key]), 11, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT)
		s_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		s_lbl.clip_text = true
		s_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		w_grid.add_child(s_lbl)
		_mag_wardrobe_lbls[slot_key] = s_lbl

	# Bottom Magazine Issue Strip + Covers Counter
	var cov_foot := HBoxContainer.new()
	cov_foot.add_theme_constant_override("separation", 8)
	cov_foot.alignment = BoxContainer.ALIGNMENT_CENTER
	cov_vbox.add_child(cov_foot)

	var excl_pill := PanelContainer.new()
	excl_pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	excl_pill.add_theme_stylebox_override("panel", _make_parchment_inset_style(Color(0.99, 0.96, 0.89, 0.92), Color("#c68e32"), 8, 3, 6))
	cov_foot.add_child(excl_pill)

	var excl_lbl := PopuhovoTheme.make_label("★ Эксклюзив «Пухмух»", 11, Color("#6b2824"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	excl_lbl.clip_text = true
	excl_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	excl_pill.add_child(excl_lbl)

	var cov_cnt_pill := PanelContainer.new()
	cov_cnt_pill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cov_cnt_pill.add_theme_stylebox_override("panel", _make_darkpill_style("normal", 10, 4))
	cov_foot.add_child(cov_cnt_pill)

	_mag_covers_lbl = PopuhovoTheme.make_label("Обложек: 0", 12, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_mag_covers_lbl.add_theme_color_override("font_outline_color", Color(0.10, 0.04, 0.01, 0.90))
	_mag_covers_lbl.add_theme_constant_override("outline_size", 1)
	cov_cnt_pill.add_child(_mag_covers_lbl)

	# ── Right (~55%): Today's Fashion Theme + Canon Caricature + Submit Cover Button ──
	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.size_flags_stretch_ratio = 55.0
	right_col.add_theme_constant_override("separation", 9)
	split.add_child(right_col)

	# 1. Today's Fashion Theme Card
	var theme_card := PanelContainer.new()
	theme_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	theme_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	theme_card.custom_minimum_size = Vector2(0, 166)
	theme_card.add_theme_stylebox_override("panel", _make_cell_frame_style("festival", 18, 15, true))
	right_col.add_child(theme_card)

	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 6)
	theme_card.add_child(tv)

	var th_top := HBoxContainer.new()
	th_top.add_theme_constant_override("separation", 8)
	th_top.alignment = BoxContainer.ALIGNMENT_CENTER
	tv.add_child(th_top)

	var th_badge := _make_badge_pill("Тема выпуска дня", Color("#5e172a"), Color("#e8b648"), PopuhovoTheme.GOLD_ACCENT, 11)
	th_top.add_child(th_badge)

	var th_sp := Control.new()
	th_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	th_top.add_child(th_sp)

	var rew_pill := PanelContainer.new()
	rew_pill.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rew_pill.add_theme_stylebox_override("panel", _make_darkpill_style("normal", 8, 3))
	th_top.add_child(rew_pill)

	var rw_r := HBoxContainer.new()
	rw_r.add_theme_constant_override("separation", 5)
	rw_r.alignment = BoxContainer.ALIGNMENT_CENTER
	rew_pill.add_child(rw_r)

	var rw_ico := TextureRect.new()
	rw_ico.texture = TEX_RAINBOW_BTN
	rw_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rw_ico.custom_minimum_size = Vector2(16, 16)
	rw_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rw_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rw_r.add_child(rw_ico)

	_fashion_bonus_lbl = PopuhovoTheme.make_label("+3 пуговки", 11, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	rw_r.add_child(_fashion_bonus_lbl)

	_fashion_theme_title_lbl = PopuhovoTheme.make_label("Клубничный гламур", 17, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	tv.add_child(_fashion_theme_title_lbl)

	_fashion_theme_tips_lbl = PopuhovoTheme.make_label(
		"Ягодные бантики, румянец звёздочками и самая пушистая укладка после салона «Пухмух»!",
		12,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	_fashion_theme_tips_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fashion_theme_tips_lbl.max_lines_visible = 3
	tv.add_child(_fashion_theme_tips_lbl)

	_fashion_outfit_score_lbl = PopuhovoTheme.make_label("Надето аксессуаров: 0 / 4", 11, Color("#7a4410"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	tv.add_child(_fashion_outfit_score_lbl)

	# 2. Hilarious Canon «Карикатура номера: Опять трепушение!» Framed Mini-Panel
	var comic_outer := PanelContainer.new()
	comic_outer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	comic_outer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	comic_outer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	comic_outer.add_theme_stylebox_override("panel", _make_cell_frame_style("normal", 18, 16, false, Color(1.0, 0.97, 0.90, 1.0)))
	right_col.add_child(comic_outer)

	var com_v := VBoxContainer.new()
	com_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	com_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	com_v.add_theme_constant_override("separation", 6)
	comic_outer.add_child(com_v)

	var com_hdr := HBoxContainer.new()
	com_hdr.add_theme_constant_override("separation", 8)
	com_hdr.alignment = BoxContainer.ALIGNMENT_CENTER
	com_v.add_child(com_hdr)

	var com_title := PopuhovoTheme.make_label("Карикатура номера: Опять трепушение!", 14, Color("#6a1e1c"), HORIZONTAL_ALIGNMENT_LEFT, true)
	com_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	com_hdr.add_child(com_title)

	var com_by := _make_badge_pill("Рис. Суетун и Веселух", Color("#4a2d18"), Color("#c29248"), PopuhovoTheme.CREAM_LIGHT, 10)
	com_hdr.add_child(com_by)

	# Framed comic strip box with grumpy animated healer_trepuh!
	var strip_box := Control.new()
	strip_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	strip_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	strip_box.custom_minimum_size = Vector2(0, 134)
	com_v.add_child(strip_box)

	var comic_bg := FashionCaricatureCanvas.new()
	comic_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	strip_box.add_child(comic_bg)

	var strip_pad := MarginContainer.new()
	strip_pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	strip_pad.add_theme_constant_override("margin_left", 14)
	strip_pad.add_theme_constant_override("margin_right", 14)
	strip_pad.add_theme_constant_override("margin_top", 8)
	strip_pad.add_theme_constant_override("margin_bottom", 8)
	strip_box.add_child(strip_pad)

	var strip_row := HBoxContainer.new()
	strip_row.add_theme_constant_override("separation", 12)
	strip_row.alignment = BoxContainer.ALIGNMENT_CENTER
	strip_pad.add_child(strip_row)

	_healer_caricature_portrait = PopuhovoTheme.make_popushok_portrait("healer_trepuh", "", 2, true)
	_healer_caricature_portrait.show_player_wardrobe = false
	_healer_caricature_portrait.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_healer_caricature_portrait.tooltip_text = "Ворчливый Лечебный-трепух · Нажми, чтобы услышать «Трррпух!»"
	strip_row.add_child(_healer_caricature_portrait)

	var bubble_col := VBoxContainer.new()
	bubble_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bubble_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bubble_col.add_theme_constant_override("separation", 5)
	strip_row.add_child(bubble_col)

	var speech_box := PanelContainer.new()
	speech_box.add_theme_stylebox_override("panel", _make_parchment_inset_style(Color("#fffef8"), Color("#3b2314"), 10, 6, 8))
	bubble_col.add_child(speech_box)

	var speech_lbl := PopuhovoTheme.make_label(
		"«Трррпух! Не смейте меня рисовать! Я просто три смены лечил простуду и забыл про гребешок!»",
		11,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	speech_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	speech_box.add_child(speech_lbl)

	var prank_lbl := PopuhovoTheme.make_label(
		"Суетун и Веселух шепчут редакции: «Срочно прописываем Лечебному мятную ванну и двойной клубничный пирог!»",
		11,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT
	)
	prank_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble_col.add_child(prank_lbl)

	# 3. Prominent Golden Birch-Scroll Submission Button
	_fashion_submit_btn = _make_carved_icon_button(
		"Выйти на обложку! (+3 пуговки)",
		TEX_RAINBOW_BTN,
		14,
		Vector2(0, 48),
		false,
		true
	)
	_fashion_submit_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fashion_submit_btn.pressed.connect(_on_submit_fashion_pressed)
	right_col.add_child(_fashion_submit_btn)


func _on_submit_fashion_pressed() -> void:
	if _is_fashion_submitted_today():
		return
	var ok := _call_submit_fashion_entry()
	if ok:
		AudioSystem.play_camera_shutter()
		AudioSystem.play_celebrate_chord()
		if _mag_backdrop != null:
			_mag_backdrop.trigger_camera_flash()
		if _mag_player_portrait != null:
			_mag_player_portrait.trigger_react(0.85)
		_refresh_header()
		_refresh_fashion_tab()


# ==============================================================================
# REFRESH LOGIC
# ==============================================================================

func _refresh_all() -> void:
	_refresh_header()
	_refresh_puhpix_tab()
	_refresh_theater_tab()
	_refresh_library_tab()
	_refresh_fashion_tab()


func _refresh_header() -> void:
	if _buttons_lbl != null:
		_buttons_lbl.text = str(FluffSystem.rainbow_buttons)


func _refresh_puhpix_tab() -> void:
	var found: Array[String] = _get_puhpix_clues_found()
	var solved: int = _get_puhpix_cases_solved()
	var found_count: int = 0
	var flags: Array[bool] = [false, false, false, false]

	for i in range(PUHPIX_CLUES.size()):
		var cid: String = str(PUHPIX_CLUES[i]["id"])
		var is_f: bool = found.has(cid)
		flags[i] = is_f
		if is_f:
			found_count += 1
		if i < _clue_card_panels.size():
			_clue_card_panels[i].add_theme_stylebox_override("panel", _make_clue_pin_card_style(is_f))
		if i < _clue_status_badges.size() and i < _clue_status_lbls.size():
			var bg := Color("#2a6234") if is_f else Color("#6e4322")
			var bd := Color("#88d47e") if is_f else Color("#c9944c")
			_clue_status_badges[i].add_theme_stylebox_override("panel", _make_parchment_inset_style(bg, bd, 7, 2, 6))
			_clue_status_lbls[i].text = "Найдено ✓" if is_f else "Искать в деревне"
		if i < _clue_icon_rects.size():
			_clue_icon_rects[i].modulate = Color.WHITE if is_f else Color(0.55, 0.45, 0.36, 0.55)

	var can_solve: bool = found_count >= 3
	if _corkboard_canvas != null:
		_corkboard_canvas.clue_found_flags = flags
		_corkboard_canvas.can_solve = can_solve
		_corkboard_canvas.queue_redraw()
	if _corkboard_pins_overlay != null:
		_corkboard_pins_overlay.clue_found_flags = flags
		_corkboard_pins_overlay.queue_redraw()
	if _dale_portrait != null:
		_dale_portrait.is_excited = can_solve
	if _puhpix_clues_pill_lbl != null:
		_puhpix_clues_pill_lbl.text = "Улик найдено: %d / 4" % found_count
	if _puhpix_solved_pill_lbl != null:
		_puhpix_solved_pill_lbl.text = "Раскрыто дел: %d" % solved

	if _dale_speech_lbl != null:
		if not _selected_clue_note.is_empty():
			_dale_speech_lbl.text = _selected_clue_note
		elif can_solve:
			_dale_speech_lbl.text = "«Блестяще! Красные нити сошлись в центре доски! Найдено %d из 4 улик — пора раскрыть дело „Пух-Пикс“!»" % found_count
		elif found_count > 0:
			_dale_speech_lbl.text = "«Совы — не то, чем кажутся! Найдено улик: %d из 4. Отыщи ещё %d в деревне Попухово!»" % [found_count, maxi(1, 3 - found_count)]
		else:
			_dale_speech_lbl.text = "«Чертовски хороший ягодный кофе, пушочек! Осмотри пруд, Оранжерею, терновник и Вигвам духов — собери хотя бы 3 улики!»"

	if _solve_case_btn != null:
		_solve_case_btn.disabled = not can_solve
		_set_carved_icon_button(
			_solve_case_btn,
			"Раскрыть дело «Пух-Пикс»! (+4 пуговки)" if can_solve else "Собери улики (%d / 3)" % found_count,
			TEX_PUHPIX_BADGE
		)


func _refresh_theater_tab() -> void:
	_refresh_spotlight_buttons()
	var playbills: Array[String] = _get_theater_playbills()
	if _playbills_lbl != null:
		_playbills_lbl.text = "Афиш: %d / %d" % [playbills.size(), THEATER_PLAYS.size()]

	for i in range(THEATER_PLAYS.size()):
		var play: Dictionary = THEATER_PLAYS[i]
		var pid: String = str(play["id"])
		var is_sel: bool = (i == _selected_play_idx)
		var is_done: bool = playbills.has(pid)
		if i < _play_cards.size():
			var kind := "festival" if is_sel else "normal"
			var tint := Color(1.03, 0.99, 0.90, 1.0) if is_sel else (Color(0.94, 1.0, 0.93, 1.0) if is_done else Color.WHITE)
			_play_cards[i].add_theme_stylebox_override("panel", _make_cell_frame_style(kind, 17, 15, false, tint))
		if i < _play_card_badges.size():
			if is_done:
				_play_card_badges[i].text = "✓ Афиша собрана"
				_play_card_badges[i].add_theme_color_override("font_color", Color("#286432"))
			elif is_sel:
				_play_card_badges[i].text = "★ Выбрано для сцены"
				_play_card_badges[i].add_theme_color_override("font_color", Color("#8a4b0b"))
			else:
				_play_card_badges[i].text = "Нажми, чтобы выбрать"
				_play_card_badges[i].add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)

	var sel_play: Dictionary = THEATER_PLAYS[clampi(_selected_play_idx, 0, THEATER_PLAYS.size() - 1)]
	if _stage_canvas != null:
		_stage_canvas.selected_play_id = str(sel_play["id"])
		_stage_canvas.queue_redraw()
	if not _play_running:
		if _stage_play_btn != null:
			_stage_play_btn.disabled = false
			_set_carved_icon_button(_stage_play_btn, "Поставить спектакль!", TEX_THEATER_POSTER)
		if _stage_subtitle_lbl != null and _stage_subtitle_lbl.text.begins_with("Акт"):
			_stage_subtitle_lbl.text = "На сцене: «%s» · Нажми «Поставить спектакль!»" % str(sel_play["title"])


func _refresh_spotlight_buttons() -> void:
	var cur := _stage_canvas.spotlight_index if _stage_canvas != null else 0
	for i in range(_spotlight_btns.size()):
		var btn := _spotlight_btns[i]
		var active := (i == cur)
		if active:
			btn.add_theme_stylebox_override("normal", _make_darkpill_style("normal", 16, 5))
			btn.add_theme_stylebox_override("hover", _make_darkpill_style("hover", 16, 5))
			btn.add_theme_stylebox_override("pressed", _make_darkpill_style("pressed", 16, 5))
			btn.add_theme_color_override("font_color", PopuhovoTheme.GOLD_ACCENT)
			btn.add_theme_color_override("font_hover_color", PopuhovoTheme.GOLD_ACCENT)
		else:
			btn.add_theme_stylebox_override("normal", _make_scroll_button_style("normal", true, 16, 5))
			btn.add_theme_stylebox_override("hover", _make_scroll_button_style("hover", true, 16, 5))
			btn.add_theme_stylebox_override("pressed", _make_scroll_button_style("pressed", true, 16, 5))
			btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
			btn.add_theme_color_override("font_hover_color", Color(0.08, 0.03, 0.01, 1.0))


func _refresh_library_tab() -> void:
	for i in range(_lib_sub_pages.size()):
		_lib_sub_pages[i].visible = (i == _active_lib_sub)
	for i in range(_lib_sub_btns.size()):
		_style_mode_tab_button(_lib_sub_btns[i], i == _active_lib_sub)

	var books_read: Array[String] = _get_books_read()
	var altar_sung: bool = _is_altar_melody_sung()

	if _lib_sub_status_lbl != null:
		match _active_lib_sub:
			LIB_SUB_BOOKS:
				_lib_sub_status_lbl.text = "Прочитано книг: %d / %d" % [books_read.size(), LARN_BOOKS.size()]
			LIB_SUB_DICT:
				_lib_sub_status_lbl.text = "Фраз: %d · Алтарь: %s" % [POPUH_DICTIONARY.size(), "✓" if altar_sung else "♪"]
			LIB_SUB_GEMS:
				_lib_sub_status_lbl.text = "Самоцветов выбрано: %d" % _active_gem_ids.size()

	_refresh_books_subpage(books_read)
	_refresh_dict_subpage(altar_sung)
	_refresh_gems_subpage()


func _refresh_books_subpage(books_read: Array[String]) -> void:
	if _books_list_vbox == null:
		return
	for ch in _books_list_vbox.get_children():
		ch.queue_free()

	for i in range(LARN_BOOKS.size()):
		var b: Dictionary = LARN_BOOKS[i]
		var bid: String = str(b["id"])
		var is_sel: bool = (i == _selected_book_idx)
		var is_read: bool = books_read.has(bid)

		var card := PanelContainer.new()
		card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(0, 74)
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var bg_tint := Color(1.04, 0.99, 0.87, 1.0) if is_sel else (Color(0.94, 0.99, 0.93, 1.0) if is_read else Color.WHITE)
		card.add_theme_stylebox_override("panel", _make_pill_style("hover" if is_sel else "normal", 9, 7, bg_tint))
		card.gui_input.connect(_on_book_item_gui_input.bind(i))
		_books_list_vbox.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(row)

		var slot := _make_wooden_slot_icon(b["icon"] as Texture2D, 36, 24, is_sel)
		row.add_child(slot)

		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		col.add_theme_constant_override("separation", 2)
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(col)

		var t_lbl := PopuhovoTheme.make_label(str(b["short_title"]), 12, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		t_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t_lbl.max_lines_visible = 2
		t_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(t_lbl)

		var st_txt := "✓ Прочитано" if is_read else "Открыть страницу →"
		var st_col := Color("#2a6434") if is_read else PopuhovoTheme.INK_MUTED
		var s_lbl := PopuhovoTheme.make_label(st_txt, 10, st_col, HORIZONTAL_ALIGNMENT_LEFT, false, is_read)
		s_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(s_lbl)

	PopuhovoTheme.set_scroll_children_pass(_books_list_vbox)

	# Update right parchment reader page
	var cur: Dictionary = LARN_BOOKS[clampi(_selected_book_idx, 0, LARN_BOOKS.size() - 1)]
	var cur_read: bool = books_read.has(str(cur["id"]))
	if _reader_icon_rect != null:
		_reader_icon_rect.texture = cur["icon"] as Texture2D
	if _reader_title_lbl != null:
		_reader_title_lbl.text = str(cur["full_title"])
	if _reader_author_lbl != null:
		_reader_author_lbl.text = str(cur["author_tag"])
	if _reader_body_lbl != null:
		_reader_body_lbl.text = str(cur["body"])
	if _reader_scroll != null:
		_reader_scroll.scroll_vertical = 0
	if _reader_read_pill != null and _reader_read_lbl != null:
		var p_bg := Color("#2a6234") if cur_read else Color("#6e4322")
		var p_bd := Color("#88d47e") if cur_read else Color("#c9944c")
		_reader_read_pill.add_theme_stylebox_override("panel", _make_parchment_inset_style(p_bg, p_bd, 8, 3, 6))
		_reader_read_lbl.text = "Прочитано ✓" if cur_read else "Новая книга"
	if _reader_mark_btn != null:
		_reader_mark_btn.disabled = cur_read
		_reader_mark_btn.text = "✓ В коллекции" if cur_read else "Отметить прочитанной ✓"


func _on_book_item_gui_input(event: InputEvent, idx: int) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			_on_book_card_selected(idx)
			accept_event()


func _refresh_dict_subpage(altar_sung: bool) -> void:
	if _dict_altar_lbl != null:
		_dict_altar_lbl.text = "Алтарь пробуждён ✓" if altar_sung else "Спой напев Алтаря ♪"
		_dict_altar_lbl.add_theme_color_override("font_color", Color("#9ef298") if altar_sung else PopuhovoTheme.GOLD_ACCENT)


func _refresh_gems_subpage() -> void:
	for spec: Dictionary in GEM_SPECS:
		var gid: String = str(spec["id"])
		var btn := _gem_toggle_btns.get(gid) as Button
		if btn != null:
			_style_gem_toggle_button(btn, spec, _active_gem_ids.has(gid))
	if _gem_plaque_canvas != null:
		var fallback_txt := FluffSystem.gem_mosaic_name if not FluffSystem.gem_mosaic_name.is_empty() else "ПОПУШОК"
		var txt := _gem_name_input.text.strip_edges() if _gem_name_input != null else fallback_txt
		_gem_plaque_canvas.display_text = txt if not txt.is_empty() else "ПОПУШОК"
		_gem_plaque_canvas.active_gems = _active_gem_ids.duplicate()
		_gem_plaque_canvas.queue_redraw()


func _style_gem_toggle_button(btn: Button, spec: Dictionary, active: bool) -> void:
	if btn == null:
		return
	var base_label: String = str(spec.get("label", ""))
	if active:
		var n_sb := PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_normal.png", 12, 8)
		n_sb.modulate_color = Color(1.18, 1.02, 0.78, 1.0)
		var h_sb := PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_hover.png", 12, 8)
		h_sb.modulate_color = Color(1.24, 1.08, 0.82, 1.0)
		var p_sb := PopuhovoTheme.make_hud_pill_style("ui_hud_darkpill_pressed.png", 12, 8)
		p_sb.modulate_color = Color(1.12, 0.96, 0.72, 1.0)
		btn.add_theme_stylebox_override("normal", n_sb)
		btn.add_theme_stylebox_override("hover", h_sb)
		btn.add_theme_stylebox_override("pressed", p_sb)
		btn.add_theme_stylebox_override("disabled", n_sb)
	else:
		var n_sb := PopuhovoTheme.make_button_style("ui_btn_compact_normal.png", 12, 8, true)
		n_sb.modulate_color = Color(1.03, 0.98, 0.89, 1.0)
		var h_sb := PopuhovoTheme.make_button_style("ui_btn_compact_hover.png", 12, 8, true)
		h_sb.modulate_color = Color(1.07, 1.01, 0.90, 1.0)
		var p_sb := PopuhovoTheme.make_button_style("ui_btn_compact_pressed.png", 12, 8, true)
		btn.add_theme_stylebox_override("normal", n_sb)
		btn.add_theme_stylebox_override("hover", h_sb)
		btn.add_theme_stylebox_override("pressed", p_sb)
		btn.add_theme_stylebox_override("disabled", n_sb)

	if btn.has_meta("it_label"):
		var lbl := btn.get_meta("it_label") as Label
		if lbl != null:
			lbl.text = ("★ %s" % base_label) if active else base_label
			lbl.add_theme_color_override("font_color", Color("#fff2c2") if active else PopuhovoTheme.INK_DARK)
			lbl.add_theme_color_override(
				"font_outline_color",
				Color(0.14, 0.05, 0.01, 0.92) if active else Color(1.0, 0.96, 0.86, 0.50)
			)
			lbl.add_theme_constant_override("outline_size", 1)
	if btn.has_meta("it_icon"):
		var ico := btn.get_meta("it_icon") as TextureRect
		if ico != null:
			ico.modulate = Color(1.08, 1.06, 1.02, 1.0) if active else Color(0.92, 0.89, 0.85, 0.88)


func _sync_gem_controls_from_state() -> void:
	var saved := _get_saved_gem_mosaic()
	var saved_text: String = str(saved.get("text", "ПОПУШОК"))
	var saved_gems: Array[String] = []
	var raw_gems: Variant = saved.get("gems", [])
	if raw_gems is Array:
		for g in (raw_gems as Array):
			var gs := str(g)
			if not gs.is_empty() and not saved_gems.has(gs):
				saved_gems.append(gs)
	if saved_gems.is_empty():
		saved_gems = ["amethyst", "pearl", "rainbow"]
	_active_gem_ids = saved_gems
	if _gem_name_input != null:
		_gem_name_input.text = saved_text.substr(0, 14)
	if _gem_char_count_lbl != null:
		_gem_char_count_lbl.text = "%d / 14" % saved_text.substr(0, 14).length()
	if _gem_plaque_canvas != null:
		_gem_plaque_canvas.display_text = saved_text
		_gem_plaque_canvas.active_gems = _active_gem_ids.duplicate()


func _refresh_fashion_tab() -> void:
	# Issue header & seasonal headline
	if _mag_issue_lbl != null:
		_mag_issue_lbl.text = "Выпуск %d · %s" % [TimeSystem.total_days, TimeSystem.get_date_label()]
	if _mag_headline_lbl != null:
		if not _fashion_last_headline.is_empty() and _is_fashion_submitted_today():
			_mag_headline_lbl.text = _fashion_last_headline
		else:
			_mag_headline_lbl.text = str(SEASON_FASHION_HEADLINES.get(TimeSystem.season_id, "Ягодный шик под Тёплым куполом!"))

	# Live player Popushok wearing current equipped wardrobe items!
	if _mag_player_portrait != null:
		var sp_id := "player_baby"
		var acc := "crown_grey"
		if FluffSystem.is_trepuh_state():
			sp_id = "trepuh_state"
			acc = ""
		elif FluffSystem.is_gold_crown():
			sp_id = "player_baby"
			acc = "crown_gold"
		_mag_player_portrait.set_species(sp_id, acc)
		_mag_player_portrait.refresh_wardrobe()

	# Equipped wardrobe slots summary
	var eq_count := 0
	for slot_key: String in ["head", "neck", "face", "aura"]:
		var item_id: String = str(FluffSystem.equipped_wardrobe.get(slot_key, ""))
		var disp := "—"
		if not item_id.is_empty():
			eq_count += 1
			var wd: Dictionary = DataRegistry.get_wardrobe_item(item_id)
			var nk: String = str(wd.get("name_key", item_id))
			var loc_name: String = DataRegistry.loc(nk)
			disp = loc_name if (not loc_name.is_empty() and loc_name != nk) else item_id
		var lbl := _mag_wardrobe_lbls.get(slot_key) as Label
		if lbl != null:
			lbl.text = "%s: %s" % [str(WARDROBE_SLOT_LABELS[slot_key]), disp]

	# Cover count
	var covers := _get_fashion_covers_count()
	if _mag_covers_lbl != null:
		_mag_covers_lbl.text = "Обложек: %d" % covers

	# Today's Fashion Theme card
	var theme: Dictionary = _get_today_fashion_theme()
	var t_title: String = str(theme.get("title", theme.get("name", "Клубничный гламур")))
	var t_tips: String = str(theme.get("tips", theme.get("desc", theme.get("description", theme.get("hint", "Покажи свой самый уютный образ дня!")))))
	var t_bonus: int = maxi(1, int(theme.get("reward_buttons", theme.get("bonus_buttons", theme.get("buttons", 3)))))

	if _fashion_theme_title_lbl != null:
		_fashion_theme_title_lbl.text = t_title
	if _fashion_theme_tips_lbl != null:
		_fashion_theme_tips_lbl.text = t_tips
	if _fashion_bonus_lbl != null:
		_fashion_bonus_lbl.text = "+%d пуговки" % t_bonus
	if _fashion_outfit_score_lbl != null:
		if eq_count == 0:
			_fashion_outfit_score_lbl.text = "Образ: натуральная пушистость (загляни в салон «Пухмух» за обновками!)"
		else:
			_fashion_outfit_score_lbl.text = "Надето аксессуаров для съёмки: %d / 4 ★" % eq_count

	# Submit cover button state
	var done_today: bool = _is_fashion_submitted_today()
	if _fashion_submit_btn != null:
		_fashion_submit_btn.disabled = done_today
		_set_carved_icon_button(
			_fashion_submit_btn,
			"✓ Вы уже на обложке сегодня!" if done_today else "Выйти на обложку! (+%d пуговки)" % t_bonus,
			TEX_RAINBOW_BTN
		)


# ==============================================================================
# FLUFFSYSTEM DIRECT INTEGRATION WRAPPERS
# ==============================================================================

func _get_puhpix_clues_found() -> Array[String]:
	return FluffSystem.puhpix_clues_found


func _get_puhpix_cases_solved() -> int:
	return FluffSystem.puhpix_cases_solved


func _call_solve_puhpix_case() -> bool:
	var res: Dictionary = FluffSystem.solve_puhpix_case()
	return bool(res.get("ok", false))


func _get_theater_playbills() -> Array[String]:
	return FluffSystem.theater_posters_collected


func _call_record_theater_play(play_id: String) -> void:
	var st_idx: int = clampi(_stage_canvas.spotlight_index if _stage_canvas != null else 0, 0, SPOTLIGHT_THEMES.size() - 1)
	var style_tag: String = str(SPOTLIGHT_THEMES[st_idx].get("id", "warm_gold"))
	FluffSystem.record_theater_play(play_id, style_tag)


func _get_books_read() -> Array[String]:
	return FluffSystem.books_read


func _call_mark_book_read(bid: String) -> void:
	FluffSystem.mark_book_read(bid)


func _is_altar_melody_sung() -> bool:
	return FluffSystem.altar_melody_sung


func _call_mark_altar_melody_sung() -> void:
	FluffSystem.mark_altar_melody_sung()


func _get_saved_gem_mosaic() -> Dictionary:
	var saved_name: String = FluffSystem.gem_mosaic_name if not FluffSystem.gem_mosaic_name.is_empty() else "ПОПУШОК"
	var saved_gems: Array[String] = FluffSystem.gem_mosaic_gems.duplicate()
	if saved_gems.is_empty():
		saved_gems = ["amethyst", "pearl", "rainbow"]
	return {"text": saved_name, "gems": saved_gems}


func _call_set_gem_mosaic(text: String, gems: Array[String]) -> void:
	FluffSystem.set_gem_mosaic(text, gems)


func _get_today_fashion_theme() -> Dictionary:
	var res: Dictionary = FluffSystem.get_today_fashion_theme()
	if not res.is_empty():
		return res
	var idx: int = posmod(TimeSystem.total_days - 1, FALLBACK_FASHION_THEMES.size())
	return FALLBACK_FASHION_THEMES[idx]


func _is_fashion_submitted_today() -> bool:
	return FluffSystem.fashion_submitted_day == TimeSystem.total_days


func _get_fashion_covers_count() -> int:
	return FluffSystem.fashion_covers_won


func _call_submit_fashion_entry() -> bool:
	var res: Dictionary = FluffSystem.submit_fashion_magazine_entry()
	if bool(res.get("ok", false)):
		var hl: String = str(res.get("headline", ""))
		if not hl.is_empty():
			_fashion_last_headline = hl
		return true
	return false


# ==============================================================================
# STORYBOOK STYLE & WIDGET FACTORIES (MATCHING ENDLESSHUBMODAL 16-BIT LANGUAGE)
# ==============================================================================

func _make_clue_pin_card_style(found: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#fbf1db") if found else Color("#efe3c8")
	sb.border_color = Color("#6e4724") if found else Color("#87613a")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.shadow_color = Color(0.15, 0.07, 0.02, 0.38)
	sb.shadow_size = 4
	sb.shadow_offset = Vector2(2, 3)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	return sb


func _make_cell_frame_style(
	kind: String,
	pad_x: int = 13,
	pad_y: int = 10,
	tile_edges: bool = false,
	tint: Color = Color.WHITE
) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	match kind:
		"today":
			s.texture = TEX_CELL_TODAY
			s.texture_margin_left = 26
			s.texture_margin_right = 26
			s.texture_margin_top = 26
			s.texture_margin_bottom = 26
		"festival":
			s.texture = TEX_CELL_FESTIVAL
			s.texture_margin_left = 26
			s.texture_margin_right = 26
			s.texture_margin_top = 26
			s.texture_margin_bottom = 26
		"birthday":
			s.texture = TEX_CELL_BIRTHDAY
			s.texture_margin_left = 30
			s.texture_margin_right = 30
			s.texture_margin_top = 30
			s.texture_margin_bottom = 30
		_:
			s.texture = TEX_CELL_NORMAL
			s.texture_margin_left = 36
			s.texture_margin_right = 36
			s.texture_margin_top = 24
			s.texture_margin_bottom = 24
	var mode := StyleBoxTexture.AXIS_STRETCH_MODE_TILE if tile_edges else StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	s.axis_stretch_horizontal = mode
	s.axis_stretch_vertical = mode
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = pad_y
	s.content_margin_bottom = pad_y
	s.modulate_color = tint
	return s


func _make_darkpill_style(
	state: String = "normal",
	pad_x: int = 8,
	pad_y: int = 4,
	tint: Color = Color.WHITE
) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	match state:
		"hover":
			s.texture = TEX_DARKPILL_HOVER
		"pressed":
			s.texture = TEX_DARKPILL_PRESSED
		_:
			s.texture = TEX_DARKPILL_NORMAL
	s.texture_margin_left = 10
	s.texture_margin_right = 10
	s.texture_margin_top = 9
	s.texture_margin_bottom = 9
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = pad_y
	s.content_margin_bottom = pad_y
	s.modulate_color = tint
	return s


func _make_pill_style(
	state: String = "normal",
	pad_x: int = 8,
	pad_y: int = 6,
	tint: Color = Color.WHITE
) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	match state:
		"hover":
			s.texture = TEX_PILL_HOVER
		"pressed":
			s.texture = TEX_PILL_PRESSED
		_:
			s.texture = TEX_PILL_NORMAL
	s.texture_margin_left = 10
	s.texture_margin_right = 10
	s.texture_margin_top = 9
	s.texture_margin_bottom = 9
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = pad_y
	s.content_margin_bottom = pad_y
	s.modulate_color = tint
	return s


func _make_scroll_button_style(
	state: String,
	compact: bool,
	pad_x: int,
	pad_y: int,
	tint: Color = Color.WHITE
) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	if compact:
		match state:
			"hover":
				s.texture = TEX_BTN_COMPACT_HOVER
			"pressed":
				s.texture = TEX_BTN_COMPACT_PRESSED
			"disabled":
				s.texture = TEX_BTN_COMPACT_DISABLED
			_:
				s.texture = TEX_BTN_COMPACT_NORMAL
		s.texture_margin_left = 14
		s.texture_margin_right = 14
		s.texture_margin_top = 12
		s.texture_margin_bottom = 14
	else:
		match state:
			"hover":
				s.texture = TEX_BTN_HOVER
			"pressed":
				s.texture = TEX_BTN_PRESSED
			"disabled":
				s.texture = TEX_BTN_DISABLED
			_:
				s.texture = TEX_BTN_NORMAL
		s.texture_margin_left = 30
		s.texture_margin_right = 30
		s.texture_margin_top = 12
		s.texture_margin_bottom = 14
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = pad_y
	s.content_margin_bottom = pad_y
	s.modulate_color = tint
	return s


func _make_scroll_well_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.938, 0.888, 0.790, 0.90)
	sb.border_color = Color("#8f6236")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 8
	sb.content_margin_right = 4
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb


func _make_parchment_inset_style(
	bg: Color,
	border: Color,
	pad_x: int = 10,
	pad_y: int = 8,
	radius: int = 7
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


func _attach_flush_scroll_child(sc: ScrollContainer, child: Control, right_pad: int = 6) -> MarginContainer:
	var m := PopuhovoTheme.add_scroll_child(sc, child, right_pad)
	m.add_theme_constant_override("margin_right", right_pad)
	m.add_theme_constant_override("margin_top", 2)
	m.add_theme_constant_override("margin_bottom", 4)
	var vbar := sc.get_v_scroll_bar()
	if vbar != null:
		vbar.custom_minimum_size.x = 20.0
	return m


func _make_wooden_slot_icon(
	tex: Texture2D,
	slot_px: int = 36,
	icon_px: int = 24,
	active: bool = false
) -> PanelContainer:
	var slot := PanelContainer.new()
	slot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	slot.custom_minimum_size = Vector2(slot_px, slot_px)
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s_sb := PopuhovoTheme.make_slot_style(active)
	var pad := maxi(3, int(round(float(slot_px - icon_px) * 0.5)))
	s_sb.content_margin_left = pad
	s_sb.content_margin_right = pad
	s_sb.content_margin_top = pad
	s_sb.content_margin_bottom = pad
	slot.add_theme_stylebox_override("panel", s_sb)

	var ico := TextureRect.new()
	ico.texture = tex
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(ico)
	return slot


func _make_wreath_medallion(inner_ctrl: Control, size_px: int = 64, inset_px: int = 14) -> Control:
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(size_px, size_px)
	holder.size = Vector2(size_px, size_px)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var bg := TextureRect.new()
	bg.texture = TEX_PORTRAIT_WREATH
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(bg)

	inner_ctrl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	inner_ctrl.offset_left = inset_px
	inner_ctrl.offset_top = inset_px
	inner_ctrl.offset_right = -inset_px
	inner_ctrl.offset_bottom = -inset_px
	holder.add_child(inner_ctrl)
	return holder


func _make_compact_button(label_text: String, font_size: int = 13, min_size: Vector2 = Vector2(96, 36), pad_x: int = 12) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.custom_minimum_size = min_size
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color(0.08, 0.03, 0.01, 1.0))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_disabled_color", Color(0.42, 0.32, 0.24, 0.78))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.86, 0.45))
	btn.add_theme_constant_override("outline_size", 1)
	btn.add_theme_stylebox_override("normal", _make_scroll_button_style("normal", true, pad_x, 6))
	btn.add_theme_stylebox_override("hover", _make_scroll_button_style("hover", true, pad_x, 6))
	var p_sb := _make_scroll_button_style("pressed", true, pad_x, 6)
	p_sb.content_margin_top += 1
	p_sb.content_margin_bottom = maxf(5.0, p_sb.content_margin_bottom - 1.0)
	btn.add_theme_stylebox_override("pressed", p_sb)
	btn.add_theme_stylebox_override("disabled", _make_scroll_button_style("disabled", true, pad_x, 6))
	btn.pressed.connect(_play_click_sfx)
	return btn


func _play_click_sfx() -> void:
	AudioSystem.play_ui_click()


func _make_carved_icon_button(
	label_text: String,
	icon_tex: Texture2D,
	font_size: int = 14,
	min_size: Vector2 = Vector2(140, 40),
	compact: bool = false,
	golden_glaze: bool = false
) -> Button:
	var btn := Button.new()
	btn.text = ""
	btn.custom_minimum_size = min_size
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(_play_click_sfx)

	var tint := Color(1.06, 0.97, 0.76, 1.0) if golden_glaze else Color.WHITE
	var hover_tint := Color(1.09, 1.01, 0.82, 1.0) if golden_glaze else Color.WHITE
	var pad_x := 10 if compact else 24
	btn.add_theme_stylebox_override("normal", _make_scroll_button_style("normal", compact, pad_x, 6, tint))
	btn.add_theme_stylebox_override("hover", _make_scroll_button_style("hover", compact, pad_x, 6, hover_tint))
	btn.add_theme_stylebox_override("pressed", _make_scroll_button_style("pressed", compact, pad_x, 6, tint))
	btn.add_theme_stylebox_override("disabled", _make_scroll_button_style("normal", compact, pad_x, 6, Color(0.92, 0.87, 0.78, 0.88)))

	var mc := MarginContainer.new()
	mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mc.add_theme_constant_override("margin_left", 9 if compact else 22)
	mc.add_theme_constant_override("margin_right", 9 if compact else 22)
	mc.add_theme_constant_override("margin_top", 4)
	mc.add_theme_constant_override("margin_bottom", 4)
	btn.add_child(mc)

	var hbox := HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 6)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mc.add_child(hbox)

	var ico := TextureRect.new()
	ico.texture = icon_tex
	ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ico.custom_minimum_size = Vector2(20, 20)
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ico.visible = (icon_tex != null)
	hbox.add_child(ico)

	var lbl := PopuhovoTheme.make_label(label_text, font_size, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	lbl.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.86, 0.50))
	lbl.add_theme_constant_override("outline_size", 1)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(lbl)

	btn.button_down.connect(_on_carved_btn_down.bind(mc))
	btn.button_up.connect(_on_carved_btn_up.bind(mc))

	btn.set_meta("it_icon", ico)
	btn.set_meta("it_label", lbl)
	btn.set_meta("it_base_font_size", font_size)
	return btn


func _on_carved_btn_down(mc: MarginContainer) -> void:
	mc.add_theme_constant_override("margin_top", 5)
	mc.add_theme_constant_override("margin_bottom", 3)


func _on_carved_btn_up(mc: MarginContainer) -> void:
	mc.add_theme_constant_override("margin_top", 4)
	mc.add_theme_constant_override("margin_bottom", 4)


func _set_carved_icon_button(btn: Button, label_text: String, icon_tex: Texture2D) -> void:
	if btn == null:
		return
	if btn.has_meta("it_label"):
		var lbl := btn.get_meta("it_label") as Label
		if lbl != null:
			lbl.text = label_text
			var base_sz: int = int(btn.get_meta("it_base_font_size", 14))
			lbl.add_theme_font_size_override("font_size", base_sz - 1 if label_text.length() > 34 else base_sz)
			lbl.add_theme_color_override("font_color", Color(0.32, 0.22, 0.14, 0.88) if btn.disabled else PopuhovoTheme.INK_DARK)
	if btn.has_meta("it_icon"):
		var ico := btn.get_meta("it_icon") as TextureRect
		if ico != null:
			ico.texture = icon_tex
			ico.visible = (icon_tex != null)
			ico.modulate = Color(1.0, 1.0, 1.0, 0.72) if btn.disabled else Color.WHITE


func _style_mode_tab_button(btn: Button, active: bool) -> void:
	if btn == null:
		return
	if active:
		btn.add_theme_stylebox_override("normal", _make_darkpill_style("normal", 0, 0))
		btn.add_theme_stylebox_override("hover", _make_darkpill_style("hover", 0, 0))
		btn.add_theme_stylebox_override("pressed", _make_darkpill_style("pressed", 0, 0))
		btn.add_theme_stylebox_override("disabled", _make_darkpill_style("normal", 0, 0))
	else:
		btn.add_theme_stylebox_override("normal", _make_scroll_button_style("normal", true, 8, 5))
		btn.add_theme_stylebox_override("hover", _make_scroll_button_style("hover", true, 8, 5))
		btn.add_theme_stylebox_override("pressed", _make_scroll_button_style("pressed", true, 8, 5))
		btn.add_theme_stylebox_override("disabled", _make_scroll_button_style("disabled", true, 8, 5))

	if btn.has_meta("it_label"):
		var lbl := btn.get_meta("it_label") as Label
		if lbl != null:
			lbl.add_theme_color_override("font_color", PopuhovoTheme.GOLD_ACCENT if active else PopuhovoTheme.INK_DARK)
			lbl.add_theme_color_override(
				"font_outline_color",
				Color(0.10, 0.04, 0.01, 0.90) if active else Color(1.0, 0.96, 0.86, 0.45)
			)
			lbl.add_theme_constant_override("outline_size", 1)


func _make_badge_pill(text: String, bg: Color, border: Color, text_col: Color, font_size: int = 11) -> PanelContainer:
	var pill := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 7
	sb.content_margin_right = 7
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	pill.add_theme_stylebox_override("panel", sb)

	var lbl := PopuhovoTheme.make_label(text, font_size, text_col, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.add_child(lbl)
	return pill


func _sync_layout() -> void:
	if _book == null:
		return
	var vp: Vector2 = get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var bsz: Vector2 = _book.size if _book.size.x > 0.0 else PANEL_SIZE
	var s: float = clampf(minf((vp.x - 24.0) / bsz.x, (vp.y - 24.0) / bsz.y), 0.45, 1.0)
	_book.pivot_offset = bsz * 0.5
	_book.scale = Vector2(s, s)
