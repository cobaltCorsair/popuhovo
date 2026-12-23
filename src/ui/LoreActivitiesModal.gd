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

# Stage Actor 16-bit Sprites / Portraits
const TEX_ACTOR_LARN: Texture2D = preload("res://assets/original/sprites/species/larn_48x64.png")
const TEX_ACTOR_OTSI: Texture2D = preload("res://assets/original/sprites/species/otsi_48x64.png")
const TEX_ACTOR_SWAMP: Texture2D = preload("res://assets/original/sprites/species/swamp_master_48x64.png")
const TEX_ACTOR_GNEZDYUH: Texture2D = preload("res://assets/original/ui/portrait_gnezdyuh.png")
const TEX_ACTOR_SNEZHIK: Texture2D = preload("res://assets/original/ui/portrait_snezhik.png")
const TEX_ACTOR_STRAWBERRY: Texture2D = preload("res://assets/original/ui/portrait_strawberry_popuh.png")
const TEX_ACTOR_PLAYER: Texture2D = preload("res://assets/original/ui/portrait_player_baby.png")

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

## Animated 16-bit Detective Portrait of Агент Дейл Пухпухер (clicking makes him sip coffee & chirp!).
class AgentDalePortrait extends Control:
	var _clock: float = 0.0
	var _blink_timer: float = 0.0
	var _blink_cd: float = 2.6
	var _hop_timer: float = 0.0
	var is_excited: bool = false

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		custom_minimum_size = Vector2(72, 72)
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
				AudioSystem.play_chirp("royal_popuh")
				trigger_react()
				accept_event()

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_clock += delta
		if _blink_timer > 0.0:
			_blink_timer = maxf(0.0, _blink_timer - delta)
		else:
			_blink_cd -= delta
			if _blink_cd <= 0.0:
				_blink_timer = 0.15
				_blink_cd = randf_range(2.2, 4.3)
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
		var bob := sin(_clock * (4.6 if is_excited else 2.2)) * 1.3
		var bc := Vector2(c.x, c.y + 4.0 + bob + hop)

		# Cozy warm spotlight circle behind Agent Dale
		draw_circle(c, 32.0, Color("#3e2a1e"))
		draw_circle(c, 29.0, Color("#5a3e2c"))
		draw_circle(c, 25.0, Color("#f2e2c2"))

		# Trenchcoat collar & dark-blue detective tie
		var coat := Color("#9e7850")
		var coat_ol := Color("#3d2614")
		draw_colored_polygon(PackedVector2Array([
			bc + Vector2(-18.0, 12.0),
			bc + Vector2(18.0, 12.0),
			bc + Vector2(15.0, 22.0),
			bc + Vector2(-15.0, 22.0),
		]), coat_ol)
		draw_colored_polygon(PackedVector2Array([
			bc + Vector2(-16.0, 13.0),
			bc + Vector2(16.0, 13.0),
			bc + Vector2(13.0, 21.0),
			bc + Vector2(-13.0, 21.0),
		]), coat)
		draw_rect(Rect2(bc.x - 2.0, bc.y + 13.0, 4.0, 8.0), Color("#7d1c28"))

		# Fluffy indigo-slate Popushok head & ears
		var fur_ol := Color("#191728")
		var fur_mid := Color("#3d3e5e")
		var fur_hi := Color("#5b5e86")
		for side: float in [-1.0, 1.0]:
			draw_circle(bc + Vector2(side * 12.0, -10.0), 6.2, fur_ol)
			draw_circle(bc + Vector2(side * 12.0, -10.0), 4.8, fur_mid)
			draw_circle(bc + Vector2(side * 12.0, -9.5), 2.5, Color("#d48b9c"))
		draw_circle(bc, 16.2, fur_ol)
		draw_circle(bc, 14.5, fur_mid)
		draw_circle(bc + Vector2(-2.0, -3.5), 10.0, fur_hi)

		# Classic detective fedora hat with crimson band!
		draw_rect(Rect2(bc.x - 19.0, bc.y - 16.0, 38.0, 4.0), Color("#261a12"))
		draw_rect(Rect2(bc.x - 17.0, bc.y - 15.0, 34.0, 2.5), Color("#6e4d32"))
		draw_rect(Rect2(bc.x - 12.0, bc.y - 25.0, 24.0, 10.0), Color("#261a12"))
		draw_rect(Rect2(bc.x - 10.5, bc.y - 23.5, 21.0, 8.0), Color("#7e5a3b"))
		draw_rect(Rect2(bc.x - 10.5, bc.y - 18.0, 21.0, 2.5), Color("#b22634"))

		# Keen detective golden eyes
		var eye_col := Color("#170f0a")
		if _blink_timer > 0.0:
			draw_line(bc + Vector2(-8.0, -2.0), bc + Vector2(-3.5, -2.0), eye_col, 2.0)
			draw_line(bc + Vector2(3.5, -2.0), bc + Vector2(8.0, -2.0), eye_col, 2.0)
		else:
			draw_circle(bc + Vector2(-5.8, -2.0), 3.0, Color("#f2b638"))
			draw_circle(bc + Vector2(5.8, -2.0), 3.0, Color("#f2b638"))
			draw_circle(bc + Vector2(-5.8, -2.0), 1.8, eye_col)
			draw_circle(bc + Vector2(5.8, -2.0), 1.8, eye_col)
			draw_circle(bc + Vector2(-6.6, -2.8), 0.9, Color.WHITE)
			draw_circle(bc + Vector2(5.0, -2.8), 0.9, Color.WHITE)
		# Blush & confident smile
		draw_circle(bc + Vector2(-10.0, 2.5), 2.4, Color(0.95, 0.56, 0.64, 0.55))
		draw_circle(bc + Vector2(10.0, 2.5), 2.4, Color(0.95, 0.56, 0.64, 0.55))
		draw_arc(bc + Vector2(0.0, 2.5), 3.0, 0.25, PI - 0.25, 8, Color("#e8d4c4"), 1.4)

		# Little steaming coffee mug on right side (classic Dale Puhpuher signature!)
		var mug := bc + Vector2(17.5, 9.0)
		draw_rect(Rect2(mug.x - 4.0, mug.y - 4.0, 8.0, 9.0), Color("#2c1910"))
		draw_rect(Rect2(mug.x - 3.0, mug.y - 3.0, 6.0, 7.0), Color("#f6eedb"))
		draw_rect(Rect2(mug.x - 2.0, mug.y - 2.0, 4.0, 2.0), Color("#4a2614"))
		var steam_y := sin(_clock * 3.8) * 1.6
		draw_circle(mug + Vector2(-1.0, -7.0 + steam_y), 1.4, Color(1.0, 0.98, 0.92, 0.72))
		draw_circle(mug + Vector2(1.5, -10.0 - steam_y), 1.2, Color(1.0, 0.98, 0.92, 0.55))

		# Tiny magnifying glass glint on left!
		var lens := bc + Vector2(-17.0, 7.5)
		draw_line(lens + Vector2(-3.0, 3.0), lens + Vector2(-6.5, 7.0), Color("#4a2d14"), 2.4)
		draw_circle(lens, 5.2, Color("#d49e38"))
		draw_circle(lens, 3.6, Color(0.76, 0.94, 1.0, 0.85))
		draw_circle(lens + Vector2(-1.2, -1.2), 1.2, Color.WHITE)


## Corkboard background canvas with textured cork grain, red detective yarn threads,
## central mystery medallion aura, and celebration star particles!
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

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if w < 20.0 or h < 20.0:
			return

		# Carved dark-oak wooden outer frame
		draw_rect(Rect2(0.0, 0.0, w, h), Color("#4c2b16"))
		draw_rect(Rect2(2.0, 2.0, w - 4.0, h - 4.0), Color("#734524"))
		draw_rect(Rect2(6.0, 6.0, w - 12.0, h - 12.0), Color("#3b2010"))

		# Warm tactile corkboard surface
		var cork_r := Rect2(9.0, 9.0, w - 18.0, h - 18.0)
		draw_rect(cork_r, Color("#b98651"))
		# Subtle inner vignette shadow
		draw_rect(Rect2(cork_r.position.x, cork_r.position.y, cork_r.size.x, 7.0), Color(0.28, 0.14, 0.05, 0.25))
		draw_rect(Rect2(cork_r.position.x, cork_r.position.y, 7.0, cork_r.size.y), Color(0.28, 0.14, 0.05, 0.22))

		# Deterministic 16-bit cork grain speckles
		var gx := 20.0
		var seed_i := 17
		while gx < w - 20.0:
			var gy := 20.0
			while gy < h - 20.0:
				seed_i = (seed_i * 1103515245 + 12345) & 0x7FFFFFFF
				var m := seed_i % 7
				if m == 0:
					draw_rect(Rect2(gx, gy, 3.0, 2.0), Color(0.56, 0.36, 0.18, 0.28))
				elif m == 1:
					draw_rect(Rect2(gx + 2.0, gy + 1.0, 2.0, 2.0), Color(0.84, 0.66, 0.42, 0.26))
				gy += 16.0
			gx += 22.0

		# Brass corner rivets on frame
		for corner: Vector2 in [
			Vector2(5.0, 5.0),
			Vector2(w - 5.0, 5.0),
			Vector2(5.0, h - 5.0),
			Vector2(w - 5.0, h - 5.0),
		]:
			draw_circle(corner, 3.0, Color("#2c180a"))
			draw_circle(corner, 2.0, Color("#d8a642"))

		# Center Mystery Medallion Anchor & 4 Clue Pin Anchors
		var center := Vector2(w * 0.5, h * 0.5)
		var card_w := clampf(w * 0.365, 290.0, 336.0)
		var card_h := clampf(h * 0.34, 102.0, 118.0)
		var pad_x := 20.0
		var pad_y := 16.0
		var pin_points: Array[Vector2] = [
			Vector2(pad_x + card_w * 0.5, pad_y + 4.0),
			Vector2(w - pad_x - card_w * 0.5, pad_y + 4.0),
			Vector2(pad_x + card_w * 0.5, h - pad_y - card_h + 4.0),
			Vector2(w - pad_x - card_w * 0.5, h - pad_y - card_h + 4.0),
		]

		# Subtle dotted investigation rings behind center badge
		draw_arc(center, 62.0, 0.0, TAU, 36, Color(0.45, 0.20, 0.12, 0.24), 1.5)
		if can_solve:
			var glow_r := 54.0 + sin(_clock * 3.8) * 5.0
			draw_circle(center, glow_r, Color(1.0, 0.85, 0.34, 0.26))
			draw_arc(center, glow_r + 6.0, 0.0, TAU, 36, Color(1.0, 0.86, 0.38, 0.72), 2.0)

		# Crisp Red Detective Yarn Threads connecting every pinned card to the center medallion!
		for i in range(4):
			var p0: Vector2 = pin_points[i]
			var found: bool = clue_found_flags[i] if i < clue_found_flags.size() else false
			var mid: Vector2 = (p0 + center) * 0.5 + Vector2(0.0, 14.0 if i < 2 else 8.0)
			var yarn_col := Color("#c9222e") if found else Color(0.68, 0.24, 0.22, 0.52)
			var shadow_col := Color(0.22, 0.08, 0.04, 0.30)
			var steps := 12
			var prev := p0
			for s in range(1, steps + 1):
				var t := float(s) / float(steps)
				var inv := 1.0 - t
				var pt: Vector2 = (inv * inv) * p0 + (2.0 * inv * t) * mid + (t * t) * center
				draw_line(prev + Vector2(1.0, 2.0), pt + Vector2(1.0, 2.0), shadow_col, 2.5 if found else 1.8)
				draw_line(prev, pt, yarn_col, 2.6 if found else 1.7)
				prev = pt

		# Center circular crimson wax-and-brass medallion disc
		draw_circle(center + Vector2(2.0, 3.0), 46.0, Color(0.18, 0.08, 0.04, 0.34))
		draw_circle(center, 46.0, Color("#562814"))
		draw_circle(center, 42.0, Color("#d49b38") if can_solve else Color("#a67634"))
		draw_circle(center, 37.0, Color("#7d1c28"))
		draw_circle(center, 33.0, Color("#9a2634"))
		draw_arc(center, 35.0, 0.0, TAU, 28, Color("#f2cd6b"), 1.5)

		# Brass center pin right above medallion
		draw_circle(center + Vector2(0.0, -39.0), 5.0, Color("#3a1b08"))
		draw_circle(center + Vector2(0.0, -39.0), 3.6, Color("#ffd458"))
		draw_circle(center + Vector2(-1.0, -40.2), 1.3, Color("#fff7d0"))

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


## Live Animated 16-bit Theater Stage with velvet curtains, toggleable spotlights,
## 5 swaying singing talking flowers, animated canon actors across 4 acts, and finale confetti!
class LiveTheaterStageCanvas extends Control:
	var spotlight_index: int = 0
	var selected_play_id: String = "play_otsi_larn_4acts"
	var is_playing: bool = false
	var current_act: int = 0
	var act_progress: float = 0.0

	var _clock: float = 0.0
	var _confetti: Array[Dictionary] = []

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip_contents = true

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

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if w < 30.0 or h < 30.0:
			return

		var theme: Dictionary = SPOTLIGHT_THEMES[clampi(spotlight_index, 0, SPOTLIGHT_THEMES.size() - 1)]
		var sky_top: Color = theme["sky_top"]
		var sky_bot: Color = theme["sky_bot"]
		var beam_a: Color = theme["beam_a"]
		var beam_b: Color = theme["beam_b"]
		var bulb_col: Color = theme["bulb"]
		var star_col: Color = theme["star"]

		# Painted fairytale theatrical backdrop (vertical 16-bit bands)
		var bands := 10
		var stage_top := h - 88.0
		for b in range(bands):
			var t := float(b) / float(bands)
			var col := sky_top.lerp(sky_bot, t)
			draw_rect(Rect2(0.0, t * stage_top, w, stage_top / float(bands) + 1.0), col)

		# Twinkling painted backdrop stars & crescent moon
		var moon_c := Vector2(w * 0.76, 54.0)
		draw_circle(moon_c, 16.0, Color(star_col.r, star_col.g, star_col.b, 0.20))
		draw_circle(moon_c, 11.0, star_col)
		draw_circle(moon_c + Vector2(4.0, -2.5), 9.5, sky_top.lerp(sky_bot, 0.25))
		for s in range(18):
			var fs := float(s)
			var sx := fmod(73.0 + fs * 89.0, maxf(100.0, w - 140.0)) + 70.0
			var sy := 28.0 + fmod(fs * 41.0, maxf(24.0, stage_top - 56.0))
			var tw := 0.35 + 0.65 * (0.5 + 0.5 * sin(_clock * 3.1 + fs * 1.7))
			draw_rect(Rect2(floorf(sx), floorf(sy), 2.0, 2.0), Color(star_col.r, star_col.g, star_col.b, tw))

		# Distant rolling painted fairy hills silhouette
		for hi in range(6):
			var hx := 90.0 + float(hi) * ((w - 180.0) / 5.0)
			draw_circle(Vector2(hx, stage_top + 18.0), 74.0 + float(hi % 2) * 18.0, sky_bot.darkened(0.28))

		# Sweeping theatrical spotlight cones
		var sweep_l := sin(_clock * (1.8 if is_playing else 0.75)) * 70.0
		var sweep_r := cos(_clock * (1.5 if is_playing else 0.65)) * 70.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(w * 0.26, 20.0),
			Vector2(w * 0.26 + 18.0, 20.0),
			Vector2(w * 0.36 + sweep_l + 96.0, stage_top + 36.0),
			Vector2(w * 0.36 + sweep_l - 76.0, stage_top + 36.0),
		]), beam_a)
		draw_colored_polygon(PackedVector2Array([
			Vector2(w * 0.74 - 18.0, 20.0),
			Vector2(w * 0.74, 20.0),
			Vector2(w * 0.64 + sweep_r + 76.0, stage_top + 36.0),
			Vector2(w * 0.64 + sweep_r - 96.0, stage_top + 36.0),
		]), beam_b)

		# Wooden Stage Planks
		var deck_y := stage_top
		var deck_h := h - deck_y
		draw_rect(Rect2(0.0, deck_y, w, deck_h), Color("#6b4222"))
		draw_rect(Rect2(0.0, deck_y, w, 4.0), Color("#a8703b"))
		var plank_y := deck_y + 12.0
		while plank_y < h - 38.0:
			draw_line(Vector2(40.0, plank_y), Vector2(w - 40.0, plank_y), Color("#4e2d14"), 1.5)
			plank_y += 12.0
		# Warm spotlight oval reflection on stage floor
		draw_set_transform(Vector2(w * 0.5, deck_y + 24.0), 0.0, Vector2(1.0, 0.26))
		draw_circle(Vector2.ZERO, 178.0, Color(beam_a.r, beam_a.g, beam_a.b, 0.26))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Animated 16-bit Actors on Stage (play-specific choreography across all 4 acts!)
		_draw_stage_actors(w, deck_y)

		# 5 Swaying Singing Talking Flowers along front footlights!
		var foot_y := h - 46.0
		for fi in range(5):
			var fx := lerpf(134.0, w - 134.0, float(fi) / 4.0)
			_draw_singing_flower(Vector2(fx, foot_y), fi)

		# Warm glowing footlight shells along stage edge
		for bi in range(9):
			var bx := lerpf(92.0, w - 92.0, float(bi) / 8.0)
			var pulse := 0.78 + 0.22 * sin(_clock * 4.2 + float(bi) * 0.9)
			draw_circle(Vector2(bx, foot_y + 4.0), 9.0, Color(bulb_col.r, bulb_col.g, bulb_col.b, 0.22 * pulse))
			draw_circle(Vector2(bx, foot_y + 4.0), 3.6, bulb_col)
			draw_rect(Rect2(bx - 5.0, foot_y + 5.0, 10.0, 4.0), Color("#3c2010"))

		# Rich Crimson Velvet Side Curtains & Golden Braided Tassels
		var open_shift := 12.0 if is_playing else 0.0
		var curt_w := 64.0 - open_shift
		for side: float in [-1.0, 1.0]:
			var is_left: bool = side < 0.0
			var x0 := 0.0 if is_left else (w - curt_w)
			draw_rect(Rect2(x0, 0.0, curt_w, h), Color("#6e1120"))
			# Velvet vertical drapery folds
			for fold in range(4):
				var fx0 := x0 + float(fold) * (curt_w * 0.25)
				var f_col := Color("#8f1b2d") if (fold % 2 == 0) else Color("#530b16")
				draw_rect(Rect2(fx0, 0.0, curt_w * 0.25, h), f_col)
			# Golden curtain tie-back sash & tassel
			var tie_y := stage_top - 22.0
			var edge_x := (curt_w - 4.0) if is_left else (w - curt_w + 4.0)
			draw_line(Vector2(x0 if is_left else w, tie_y - 6.0), Vector2(edge_x, tie_y + 2.0), Color("#f2c852"), 3.5)
			draw_circle(Vector2(edge_x, tie_y + 4.0), 4.0, Color("#ffd864"))
			draw_rect(Rect2(edge_x - 2.0, tie_y + 6.0, 4.0, 8.0), Color("#e6ad32"))

		# Ornate Crimson Velvet Scalloped Top Valance
		draw_rect(Rect2(0.0, 0.0, w, 18.0), Color("#5c0d1a"))
		var swag_cnt := 10
		var swag_w := w / float(swag_cnt)
		for si in range(swag_cnt):
			var scx := (float(si) + 0.5) * swag_w
			draw_circle(Vector2(scx, 16.0), swag_w * 0.52, Color("#851728"))
			draw_arc(Vector2(scx, 16.0), swag_w * 0.52, 0.15, PI - 0.15, 12, Color("#f2ca58"), 2.2)

		# Finale Confetti Shower
		for cf: Dictionary in _confetti:
			var prog := clampf(float(cf["life"]) / maxf(0.01, float(cf["max_life"])), 0.0, 1.0)
			var col: Color = cf["col"]
			col.a = 1.0 - pow(prog, 2.0)
			var p: Vector2 = cf["pos"]
			draw_rect(Rect2(p.x, p.y, float(cf["w"]), float(cf["h"])), col)

	func _draw_stage_actors(w: float, deck_y: float) -> void:
		var cx := w * 0.5
		var base_y := deck_y + 18.0
		var t := _clock

		match selected_play_id:
			"play_gnezdyuh_dome":
				var dome_glow := is_playing and current_act >= 2
				if dome_glow:
					var r := 122.0 + sin(t * 4.0) * 6.0
					draw_arc(Vector2(cx, base_y + 4.0), r, PI, TAU, 36, Color("#ffd864"), 3.5)
					draw_circle(Vector2(cx, base_y - 30.0), 96.0, Color(1.0, 0.88, 0.48, 0.14))
				var g_hop := absf(sin(t * 4.5)) * (10.0 if is_playing else 3.0)
				_draw_actor_sprite(TEX_ACTOR_GNEZDYUH, Vector2(cx - 86.0, base_y - 34.0 - g_hop), Vector2(68.0, 62.0))
				var s_bob := sin(t * 3.0) * 4.0
				_draw_actor_sprite(TEX_ACTOR_SWAMP, Vector2(cx + 88.0, base_y - 42.0 + s_bob), Vector2(60.0, 80.0))
				var p_hop := absf(sin(t * 5.8 + 0.7)) * (12.0 if is_playing else 4.0)
				_draw_actor_sprite(TEX_ACTOR_PLAYER, Vector2(cx, base_y - 28.0 - p_hop), Vector2(54.0, 50.0))
				if is_playing and current_act == 1:
					# Steaming magical coffee cup prop between them
					draw_rect(Rect2(cx + 22.0, base_y - 16.0, 12.0, 12.0), Color("#f6ecda"))
					draw_rect(Rect2(cx + 24.0, base_y - 14.0, 8.0, 3.0), Color("#5c3018"))
			"play_super_snezh":
				var spin_act := is_playing and current_act == 1
				var sn_x := cx + (sin(t * 9.0) * 26.0 if spin_act else sin(t * 2.2) * 34.0)
				var sn_y := base_y - 36.0 - (absf(sin(t * 7.5)) * 18.0 if is_playing else absf(sin(t * 3.0)) * 5.0)
				# Fluttering heroic crimson superhero capelet behind Snezhinka!
				var cape_wave := sin(t * 10.0) * 8.0
				draw_colored_polygon(PackedVector2Array([
					Vector2(sn_x - 10.0, sn_y - 6.0),
					Vector2(sn_x - 42.0, sn_y + 12.0 + cape_wave),
					Vector2(sn_x - 32.0, sn_y + 24.0 - cape_wave * 0.5),
					Vector2(sn_x + 4.0, sn_y + 12.0),
				]), Color("#cc2436"))
				if spin_act:
					# Silly tangled twig prop!
					draw_line(Vector2(sn_x - 38.0, sn_y + 12.0), Vector2(sn_x - 56.0, sn_y + 26.0), Color("#59371b"), 3.0)
					draw_circle(Vector2(sn_x - 52.0, sn_y + 20.0), 4.0, Color("#499249"))
				_draw_actor_sprite(TEX_ACTOR_SNEZHIK, Vector2(sn_x, sn_y), Vector2(64.0, 58.0))
				_draw_actor_sprite(TEX_ACTOR_STRAWBERRY, Vector2(cx - 122.0, base_y - 28.0 - absf(sin(t * 4.2)) * 6.0), Vector2(54.0, 50.0))
				_draw_actor_sprite(TEX_ACTOR_PLAYER, Vector2(cx + 122.0, base_y - 28.0 - absf(sin(t * 4.8 + 1.0)) * 6.0), Vector2(54.0, 50.0))
				# Golden meringue medal / pie in Act 4
				if is_playing and current_act == 3:
					draw_circle(Vector2(cx, base_y - 72.0 + sin(t * 5.0) * 4.0), 11.0, Color("#ffd852"))
					draw_circle(Vector2(cx, base_y - 72.0 + sin(t * 5.0) * 4.0), 7.0, Color("#fff5c2"))
			_:
				# Default / Canon Feature: «Опера об Оци и Ларне (4 акта)»!
				var otsi_x := cx - 84.0
				var larn_x := cx + 84.0
				var otsi_y := base_y - 44.0
				var larn_y := base_y - 46.0
				if is_playing:
					match current_act:
						0:
							# Act 1: Otsi circles around her braid, Larn flaps happily!
							otsi_x = cx - 72.0 + cos(t * 5.5) * 34.0
							otsi_y = base_y - 44.0 - absf(sin(t * 6.5)) * 10.0
							larn_y = base_y - 52.0 - absf(sin(t * 8.0)) * 14.0
						1:
							# Act 2: «Пипипипипи! Я люблю тебя больше, чем клубнику!» — floating hearts!
							otsi_x = cx - 44.0
							larn_x = cx + 44.0
							for hi in range(5):
								var hp := fmod(t * 0.9 + float(hi) * 0.21, 1.0)
								var hx := cx + sin(hp * TAU + float(hi)) * 34.0
								var hy := base_y - 30.0 - hp * 84.0
								var hc := Color(0.98, 0.36, 0.52, 1.0 - hp)
								draw_circle(Vector2(hx - 3.0, hy), 3.2, hc)
								draw_circle(Vector2(hx + 3.0, hy), 3.2, hc)
								draw_colored_polygon(PackedVector2Array([
									Vector2(hx - 6.0, hy + 1.0),
									Vector2(hx + 6.0, hy + 1.0),
									Vector2(hx, hy + 8.0),
								]), hc)
						2:
							# Act 3: Dramatic intrigue — Larn swears innocence with exclamation glints!
							otsi_x = cx - 96.0
							larn_x = cx + 56.0 + sin(t * 14.0) * 3.0
							larn_y = base_y - 48.0 - absf(sin(t * 6.0)) * 9.0
							draw_rect(Rect2(larn_x + 34.0, larn_y - 36.0, 4.0, 14.0), Color("#ffd852"))
							draw_rect(Rect2(larn_x + 34.0, larn_y - 18.0, 4.0, 4.0), Color("#ffd852"))
						3:
							# Act 4: Grand shadow dance & gifts!
							otsi_x = cx - 48.0 + sin(t * 4.2) * 28.0
							larn_x = cx + 48.0 - sin(t * 4.2) * 28.0
							otsi_y = base_y - 46.0 - absf(sin(t * 6.0)) * 12.0
							larn_y = base_y - 48.0 - absf(cos(t * 6.0)) * 12.0
							# Dancing silhouettes behind them
							draw_circle(Vector2(cx - 110.0, base_y - 32.0), 18.0, Color(0.14, 0.08, 0.24, 0.45))
							draw_circle(Vector2(cx + 110.0, base_y - 32.0), 18.0, Color(0.14, 0.08, 0.24, 0.45))
				else:
					otsi_y -= absf(sin(t * 2.4)) * 4.0
					larn_y -= absf(sin(t * 2.4 + 1.2)) * 4.0

				_draw_actor_sprite(TEX_ACTOR_OTSI, Vector2(otsi_x, otsi_y), Vector2(62.0, 82.0))
				_draw_actor_sprite(TEX_ACTOR_LARN, Vector2(larn_x, larn_y), Vector2(62.0, 82.0))

	func _draw_actor_sprite(tex: Texture2D, center_pos: Vector2, draw_sz: Vector2) -> void:
		if tex == null:
			return
		# Oval stage floor contact shadow
		draw_set_transform(Vector2(center_pos.x, center_pos.y + draw_sz.y * 0.44), 0.0, Vector2(1.0, 0.28))
		draw_circle(Vector2.ZERO, draw_sz.x * 0.36, Color(0.10, 0.05, 0.03, 0.38))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var r := Rect2(center_pos - draw_sz * 0.5, draw_sz)
		var tw: float = float(tex.get_width())
		var th: float = float(tex.get_height())
		if tw > th * 1.4 and th > 0.0:
			var frames: int = maxi(1, int(roundf(tw / (th * 0.75))))
			var fw: float = tw / float(frames)
			var fi: int = int(floor(_clock * (5.5 if is_playing else 2.2))) % frames
			draw_texture_rect_region(tex, r, Rect2(float(fi) * fw, 0.0, fw, th))
		else:
			draw_texture_rect(tex, r, false)

	func _draw_singing_flower(base_pos: Vector2, idx: int) -> void:
		const PETAL_COLS: Array[Color] = [
			Color("#ffd54f"),
			Color("#ff7fa3"),
			Color("#c89bff"),
			Color("#7ad8ff"),
			Color("#ff9d66"),
		]
		var sway_spd := 4.4 if is_playing else 2.1
		var sway := sin(_clock * sway_spd + float(idx) * 1.15) * (6.0 if is_playing else 3.2)
		var head := base_pos + Vector2(sway, -22.0)

		# Stem & leaves
		draw_line(base_pos, head, Color("#2f6e34"), 2.8)
		draw_circle(base_pos + Vector2(-5.0 + sway * 0.3, -9.0), 3.4, Color("#499e4c"))
		draw_circle(base_pos + Vector2(5.0 + sway * 0.3, -11.0), 3.4, Color("#499e4c"))

		# Petals
		var pcol: Color = PETAL_COLS[idx % PETAL_COLS.size()]
		for pi in range(6):
			var ang := float(pi) * TAU / 6.0 + sway * 0.04
			draw_circle(head + Vector2(cos(ang) * 7.0, sin(ang) * 7.0), 4.6, pcol.darkened(0.28))
			draw_circle(head + Vector2(cos(ang) * 7.0, sin(ang) * 7.0), 3.6, pcol)

		# Singing smiley flower face
		draw_circle(head, 5.8, Color("#fff2b8"))
		draw_circle(head + Vector2(-2.0, -1.2), 1.1, Color("#2b170c"))
		draw_circle(head + Vector2(2.0, -1.2), 1.1, Color("#2b170c"))
		var sing_open := is_playing and (sin(_clock * 9.0 + float(idx) * 1.4) > -0.15)
		if sing_open:
			draw_circle(head + Vector2(0.0, 2.2), 1.8, Color("#b83044"))
		else:
			draw_arc(head + Vector2(0.0, 1.5), 2.0, 0.2, PI - 0.2, 6, Color("#2b170c"), 1.1)

		# Tiny floating musical note pixel dots above singing flowers!
		if is_playing:
			var np := fmod(_clock * 0.75 + float(idx) * 0.23, 1.0)
			var ny := head.y - 12.0 - np * 24.0
			var nx := head.x + sin(np * TAU) * 5.0
			var nc := Color(1.0, 0.94, 0.56, 1.0 - np)
			draw_circle(Vector2(nx, ny), 2.0, nc)
			draw_line(Vector2(nx + 1.8, ny), Vector2(nx + 1.8, ny - 6.0), nc, 1.5)
			draw_line(Vector2(nx + 1.8, ny - 6.0), Vector2(nx + 5.0, ny - 4.5), nc, 1.5)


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
		var cell_w := minf(52.0, (w - 110.0) / maxf(1.0, float(chars)))
		var start_x := (w - cell_w * float(chars)) * 0.5
		var cy := h * 0.5 + 14.0

		for i in range(chars):
			var ch := txt.substr(i, 1)
			if ch == " ":
				continue
			var col := plaque.get_letter_gem_color(i)
			var hi := col.lightened(0.45)
			var lx := start_x + float(i) * cell_w
			var bob := sin(plaque.clock * 2.4 + float(i) * 0.65) * 1.6
			# Deep gold-bezel shadow + crisp gemstone-tinted letter + specular glint
			draw_string(font, Vector2(lx + 2.0, cy + 2.0 + bob), ch, HORIZONTAL_ALIGNMENT_CENTER, cell_w, font_sz, Color(0.08, 0.03, 0.10, 0.92))
			draw_string(font, Vector2(lx, cy + bob), ch, HORIZONTAL_ALIGNMENT_CENTER, cell_w, font_sz, col)
			draw_string(font, Vector2(lx - 0.6, cy - 1.0 + bob), ch, HORIZONTAL_ALIGNMENT_CENTER, cell_w, font_sz, Color(hi.r, hi.g, hi.b, 0.42))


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
				"pos": Vector2(randf_range(70.0, w - 70.0), randf_range(40.0, h - 40.0)),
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

		# Ornate Carved Mahogany & Gilded Filigree Frame
		draw_rect(Rect2(0.0, 0.0, w, h), Color("#402112"))
		draw_rect(Rect2(4.0, 4.0, w - 8.0, h - 8.0), Color("#cf9b38"))
		draw_rect(Rect2(8.0, 8.0, w - 16.0, h - 16.0), Color("#261233"))
		# Plush deep royal plum velvet interior
		draw_rect(Rect2(12.0, 12.0, w - 24.0, h - 24.0), Color("#361a48"))
		draw_rect(Rect2(16.0, 16.0, w - 32.0, h - 32.0), Color("#46235c"))
		draw_rect(Rect2(20.0, 20.0, w - 40.0, h - 40.0), Color("#d6a542"), false, 1.8)

		# Corner faceted stud gems matching active palette
		var corners: Array[Vector2] = [
			Vector2(28.0, 28.0),
			Vector2(w - 28.0, 28.0),
			Vector2(28.0, h - 28.0),
			Vector2(w - 28.0, h - 28.0),
		]
		for ci in range(corners.size()):
			var cc: Vector2 = corners[ci]
			var gc := get_letter_gem_color(ci)
			draw_circle(cc, 7.5, Color("#e0ae42"))
			draw_circle(cc, 5.2, gc)
			draw_circle(cc + Vector2(-1.6, -1.6), 1.8, Color.WHITE)

		# Behind each letter, draw jeweled gemstone cluster halo & faceted inlays!
		var txt := display_text.strip_edges()
		if txt.is_empty():
			txt = "ПОПУШОК"
		var chars := txt.length()
		var cell_w := minf(52.0, (w - 110.0) / maxf(1.0, float(chars)))
		var start_x := (w - cell_w * float(chars)) * 0.5
		var cy := h * 0.5

		for i in range(chars):
			var ch := txt.substr(i, 1)
			if ch == " ":
				continue
			var cx_i := start_x + (float(i) + 0.5) * cell_w
			var bob := sin(clock * 2.4 + float(i) * 0.65) * 1.6
			var gc := get_letter_gem_color(i)
			# Soft colored gem radiance
			draw_circle(Vector2(cx_i, cy + bob), 24.0, Color(gc.r, gc.g, gc.b, 0.14))
			# Faceted top & bottom accent gem beads framing each character
			for sy_off: float in [-28.0, 28.0]:
				var gp := Vector2(cx_i, cy + sy_off + bob * 0.5)
				var pts := PackedVector2Array([
					gp + Vector2(0.0, -5.0),
					gp + Vector2(4.5, 0.0),
					gp + Vector2(0.0, 5.0),
					gp + Vector2(-4.5, 0.0),
				])
				draw_colored_polygon(pts, gc)
				draw_circle(gp + Vector2(-1.0, -1.2), 1.3, Color.WHITE)

			# Animated diamond glint star on letters
			var tw := pow(maxf(0.0, sin(clock * 3.4 + float(i) * 1.35)), 6.0)
			if tw > 0.15:
				var sp := Vector2(cx_i + cell_w * 0.24, cy - 16.0 + bob)
				var sc := Color(1.0, 0.99, 0.92, tw)
				draw_rect(Rect2(sp.x - 1.0, sp.y - 5.0, 2.0, 10.0), sc)
				draw_rect(Rect2(sp.x - 5.0, sp.y - 1.0, 10.0, 2.0), sc)

		# Ambient twinkling velvet dust
		for si in range(14):
			var fsi := float(si)
			var sx := 44.0 + fmod(fsi * 79.0, maxf(60.0, w - 88.0))
			var sy := 36.0 + fmod(fsi * 43.0, maxf(40.0, h - 72.0))
			var ta := 0.2 + 0.6 * (0.5 + 0.5 * sin(clock * 2.8 + fsi * 1.9))
			draw_rect(Rect2(floorf(sx), floorf(sy), 2.0, 2.0), Color(1.0, 0.94, 0.72, ta))

		# Save burst stars
		for b: Dictionary in _burst:
			var prog := clampf(float(b["life"]) / maxf(0.01, float(b["max_life"])), 0.0, 1.0)
			var col: Color = b["col"]
			col.a = 1.0 - prog
			var bp: Vector2 = b["pos"]
			var r: float = float(b["r"])
			draw_rect(Rect2(bp.x - 1.0, bp.y - r, 2.0, r * 2.0), col)
			draw_rect(Rect2(bp.x - r, bp.y - 1.0, r * 2.0, 2.0), col)


## Glossy Fairytale Magazine Cover Backdrop (pastel rays, glossy diagonal sheen, shutter flash!)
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

		var s_id: String = TimeSystem.season_id
		var bg_top := Color("#fff5e6")
		var bg_bot := Color("#f8d9cf")
		var ray_col := Color(1.0, 0.88, 0.62, 0.24)
		match s_id:
			"spring":
				bg_top = Color("#f6fbea")
				bg_bot = Color("#d8ecd0")
				ray_col = Color(0.86, 0.98, 0.72, 0.28)
			"autumn":
				bg_top = Color("#fff3df")
				bg_bot = Color("#f2cba6")
				ray_col = Color(1.0, 0.84, 0.52, 0.28)
			"winter":
				bg_top = Color("#eef7ff")
				bg_bot = Color("#cfe2f8")
				ray_col = Color(0.76, 0.92, 1.0, 0.30)

		# Soft vertical magazine paper gradient
		for bi in range(8):
			var t := float(bi) / 8.0
			draw_rect(Rect2(0.0, t * h, w, h / 8.0 + 1.0), bg_top.lerp(bg_bot, t))

		# Rotating fashion sunburst behind cover star
		var star_c := Vector2(w * 0.5, h * 0.43)
		for ri in range(12):
			var a0 := _clock * 0.14 + float(ri) * TAU / 12.0
			var a1 := a0 + TAU / 24.0
			draw_colored_polygon(PackedVector2Array([
				star_c,
				star_c + Vector2(cos(a0) * 260.0, sin(a0) * 260.0),
				star_c + Vector2(cos(a1) * 260.0, sin(a1) * 260.0),
			]), ray_col)

		# Magazine glossy diagonal cover highlight
		draw_colored_polygon(PackedVector2Array([
			Vector2(w * 0.12, 0.0),
			Vector2(w * 0.26, 0.0),
			Vector2(w * 0.04, h),
			Vector2(-w * 0.08, h),
		]), Color(1.0, 1.0, 1.0, 0.18))

		# Twinkling editorial stars around model
		for si in range(8):
			var ang := _clock * 0.45 + float(si) * TAU / 8.0
			var sx := floorf(star_c.x + cos(ang) * (108.0 + float(si % 2) * 22.0))
			var sy := floorf(star_c.y + sin(ang) * (74.0 + float(si % 3) * 12.0))
			var tw := 0.35 + 0.65 * (0.5 + 0.5 * sin(_clock * 3.5 + float(si) * 1.4))
			var sc := Color(1.0, 0.85, 0.34, tw)
			draw_rect(Rect2(sx - 1.0, sy - 4.0, 2.0, 8.0), sc)
			draw_rect(Rect2(sx - 4.0, sy - 1.0, 8.0, 2.0), sc)

		# Golden inner magazine trim
		draw_rect(Rect2(5.0, 5.0, w - 10.0, h - 10.0), Color("#c99438"), false, 2.0)

		# Camera shutter flash overlay
		if _flash_timer > 0.0:
			var fa := (_flash_timer / 0.45) * 0.78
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

		# Vintage comic strip cream newsprint with subtle halftone dots
		draw_rect(Rect2(0.0, 0.0, w, h), Color("#f6ebd2"))
		var gx := 12.0
		while gx < w - 8.0:
			var gy := 12.0
			while gy < h - 8.0:
				draw_rect(Rect2(gx, gy, 1.5, 1.5), Color(0.54, 0.42, 0.28, 0.12))
				gy += 14.0
			gx += 14.0

		# Comic radial action burst lines around grumpy Healer Trepuh on left!
		var hc := Vector2(76.0, h * 0.54)
		for ri in range(10):
			var ang := float(ri) * TAU / 10.0 + sin(_clock * 1.4) * 0.05
			var p0 := hc + Vector2(cos(ang) * 44.0, sin(ang) * 38.0)
			var p1 := hc + Vector2(cos(ang) * 62.0, sin(ang) * 52.0)
			draw_line(p0, p1, Color(0.56, 0.24, 0.14, 0.48), 2.0)

		# Flying burrs, tiny twigs & comic grumble puffs bouncing around Healer Trepuh!
		var wob := sin(_clock * 4.5) * 3.0
		for bi in range(4):
			var ang := _clock * 0.8 + float(bi) * 1.65
			var bp := hc + Vector2(cos(ang) * 48.0, sin(ang) * 34.0 + wob * 0.4)
			draw_circle(bp, 3.6, Color("#5e482c"))
			draw_line(bp + Vector2(-5.0, 0.0), bp + Vector2(5.0, 0.0), Color("#3b2a16"), 1.2)
			draw_line(bp + Vector2(0.0, -5.0), bp + Vector2(0.0, 5.0), Color("#3b2a16"), 1.2)

		# Comic anger squiggle symbol near top-right of Healer
		var sq := hc + Vector2(38.0, -34.0 + wob * 0.6)
		draw_arc(sq + Vector2(-4.0, -4.0), 4.0, 0.0, PI * 0.5, 6, Color("#b82c2c"), 2.0)
		draw_arc(sq + Vector2(4.0, -4.0), 4.0, PI * 0.5, PI, 6, Color("#b82c2c"), 2.0)
		draw_arc(sq + Vector2(4.0, 4.0), 4.0, PI, PI * 1.5, 6, Color("#b82c2c"), 2.0)
		draw_arc(sq + Vector2(-4.0, 4.0), 4.0, PI * 1.5, TAU, 6, Color("#b82c2c"), 2.0)

		# Crisp black-ink comic border
		draw_rect(Rect2(1.0, 1.0, w - 2.0, h - 2.0), Color("#362012"), false, 2.0)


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
			open_modal(TAB_PUHPIX)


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

	# ── Top Agent Dale Puhpuher Detective Briefing Strip (~96px) ──
	var briefing := PanelContainer.new()
	briefing.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	briefing.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	briefing.custom_minimum_size = Vector2(0, 96)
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

	# Center Mystery Medallion Icon (icon_puhpix_badge.png)
	var badge_center := CenterContainer.new()
	badge_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	badge_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_wrap.add_child(badge_center)

	var center_ico := TextureRect.new()
	center_ico.texture = TEX_PUHPIX_BADGE
	center_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	center_ico.custom_minimum_size = Vector2(54, 54)
	center_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	center_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	center_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_center.add_child(center_ico)

	# 4 Quadrant Pinned Clue Cards anchored to the 4 corners of the corkboard
	_clue_card_panels.clear()
	_clue_status_badges.clear()
	_clue_status_lbls.clear()
	_clue_icon_rects.clear()

	for i in range(PUHPIX_CLUES.size()):
		var clue: Dictionary = PUHPIX_CLUES[i]
		var card := PanelContainer.new()
		card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		card.custom_minimum_size = Vector2(332, 114)
		card.size = Vector2(332, 114)
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		card.add_theme_stylebox_override("panel", _make_clue_pin_card_style(false))
		card.gui_input.connect(_on_clue_card_gui_input.bind(i))

		# Anchor into the 4 corkboard corners with exact non-overlapping offsets
		var is_left := (i == 0 or i == 2)
		var is_top := (i == 0 or i == 1)
		if is_left and is_top:
			card.anchor_left = 0.0
			card.anchor_top = 0.0
			card.offset_left = 20.0
			card.offset_top = 16.0
			card.offset_right = 352.0
			card.offset_bottom = 130.0
		elif (not is_left) and is_top:
			card.anchor_left = 1.0
			card.anchor_right = 1.0
			card.anchor_top = 0.0
			card.offset_left = -352.0
			card.offset_top = 16.0
			card.offset_right = -20.0
			card.offset_bottom = 130.0
		elif is_left and (not is_top):
			card.anchor_left = 0.0
			card.anchor_top = 1.0
			card.anchor_bottom = 1.0
			card.offset_left = 20.0
			card.offset_top = -130.0
			card.offset_right = 352.0
			card.offset_bottom = -16.0
		else:
			card.anchor_left = 1.0
			card.anchor_right = 1.0
			card.anchor_top = 1.0
			card.anchor_bottom = 1.0
			card.offset_left = -352.0
			card.offset_top = -130.0
			card.offset_right = -20.0
			card.offset_bottom = -16.0
		board_wrap.add_child(card)
		_clue_card_panels.append(card)

		var c_vbox := VBoxContainer.new()
		c_vbox.add_theme_constant_override("separation", 5)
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

		var slot := _make_wooden_slot_icon(clue["icon"] as Texture2D, 42, 28, false)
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

	# Crisp TEXTURE_FILTER_LINEAR Live Subtitle Caption Bar docked at stage bottom
	var sub_bar := PanelContainer.new()
	sub_bar.anchor_left = 0.0
	sub_bar.anchor_right = 1.0
	sub_bar.anchor_top = 1.0
	sub_bar.anchor_bottom = 1.0
	sub_bar.offset_left = 8.0
	sub_bar.offset_right = -8.0
	sub_bar.offset_top = -38.0
	sub_bar.offset_bottom = -4.0
	var sub_sb := StyleBoxFlat.new()
	sub_sb.bg_color = Color(0.11, 0.04, 0.07, 0.90)
	sub_sb.border_color = Color("#e0b24c")
	sub_sb.set_border_width_all(1)
	sub_sb.set_corner_radius_all(6)
	sub_sb.content_margin_left = 12
	sub_sb.content_margin_right = 12
	sub_sb.content_margin_top = 4
	sub_sb.content_margin_bottom = 4
	sub_bar.add_theme_stylebox_override("panel", sub_sb)
	stage_stack.add_child(sub_bar)

	_stage_subtitle_lbl = PopuhovoTheme.make_label(
		"Занавес готов! Выбери пьесу ниже и нажми «Поставить спектакль!»",
		13,
		PopuhovoTheme.CREAM_LIGHT,
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	_stage_subtitle_lbl.clip_text = true
	_stage_subtitle_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	sub_bar.add_child(_stage_subtitle_lbl)

	# ── Director Toolbar: Spotlight Theme Toggles + Playbills Counter ──
	var dir_row := HBoxContainer.new()
	dir_row.add_theme_constant_override("separation", 7)
	dir_row.alignment = BoxContainer.ALIGNMENT_CENTER
	page.add_child(dir_row)

	var sp_lbl := PopuhovoTheme.make_label("Софиты:", 13, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	dir_row.add_child(sp_lbl)

	_spotlight_btns.clear()
	for si in range(SPOTLIGHT_THEMES.size()):
		var st: Dictionary = SPOTLIGHT_THEMES[si]
		var sbtn := _make_compact_button(str(st["label"]), 12, Vector2(138, 32), 10)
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
	_dict_playing_lbl.clip_text = true
	_dict_playing_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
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
	vbox.add_theme_constant_override("separation", 10)
	vbox.visible = false
	parent.add_child(vbox)
	_lib_sub_pages.append(vbox)

	# Top Sparkling 16-bit Velvet-and-Gem Live Preview Plaque (~214px)
	_gem_plaque_canvas = GemMosaicPlaqueCanvas.new()
	_gem_plaque_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gem_plaque_canvas.custom_minimum_size = Vector2(0, 214)
	vbox.add_child(_gem_plaque_canvas)

	# Bottom Workshop Controls Card
	var ctrl_card := PanelContainer.new()
	ctrl_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ctrl_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ctrl_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ctrl_card.add_theme_stylebox_override("panel", _make_cell_frame_style("normal", 18, 14, false))
	vbox.add_child(ctrl_card)

	var cv := VBoxContainer.new()
	cv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cv.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cv.add_theme_constant_override("separation", 10)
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
	var le_sb := _make_parchment_inset_style(Color("#fff9eb"), Color("#9a6a32"), 12, 6, 6)
	var le_focus := _make_parchment_inset_style(Color("#fffdf5"), Color("#d69b2c"), 12, 6, 6)
	le_focus.set_border_width_all(2)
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
	cov_pad.add_theme_constant_override("margin_left", 14)
	cov_pad.add_theme_constant_override("margin_right", 14)
	cov_pad.add_theme_constant_override("margin_top", 12)
	cov_pad.add_theme_constant_override("margin_bottom", 12)
	cov_stack.add_child(cov_pad)

	var cov_vbox := VBoxContainer.new()
	cov_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cov_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cov_vbox.add_theme_constant_override("separation", 6)
	cov_pad.add_child(cov_vbox)

	# Magazine Glossy Masthead Banner
	var mast := PanelContainer.new()
	var mast_sb := StyleBoxFlat.new()
	mast_sb.bg_color = Color("#5e172a")
	mast_sb.border_color = Color("#f0c654")
	mast_sb.set_border_width_all(2)
	mast_sb.set_corner_radius_all(6)
	mast_sb.content_margin_left = 10
	mast_sb.content_margin_right = 10
	mast_sb.content_margin_top = 5
	mast_sb.content_margin_bottom = 5
	mast.add_theme_stylebox_override("panel", mast_sb)
	cov_vbox.add_child(mast)

	var mast_v := VBoxContainer.new()
	mast_v.add_theme_constant_override("separation", 1)
	mast.add_child(mast_v)

	var mast_title := PopuhovoTheme.make_label("ЖУРНАЛ ПОПУШКОВЫХ МОД", 16, PopuhovoTheme.GOLD_ACCENT, HORIZONTAL_ALIGNMENT_CENTER, true)
	mast_title.add_theme_color_override("font_outline_color", Color(0.14, 0.02, 0.05, 0.92))
	mast_title.add_theme_constant_override("outline_size", 1)
	mast_v.add_child(mast_title)

	_mag_issue_lbl = PopuhovoTheme.make_label("Выпуск 1 · Лето, день 1", 11, PopuhovoTheme.CREAM_LIGHT, HORIZONTAL_ALIGNMENT_CENTER, false, true)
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

	var excl_lbl := PopuhovoTheme.make_label("★ Эксклюзив салона «Пухмух»", 11, Color("#6b2824"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	excl_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cov_foot.add_child(excl_lbl)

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
			btn.add_theme_stylebox_override("normal", _make_darkpill_style("normal", 10, 4))
			btn.add_theme_stylebox_override("hover", _make_darkpill_style("hover", 10, 4))
			btn.add_theme_stylebox_override("pressed", _make_darkpill_style("pressed", 10, 4))
			btn.add_theme_color_override("font_color", PopuhovoTheme.GOLD_ACCENT)
			btn.add_theme_color_override("font_hover_color", PopuhovoTheme.GOLD_ACCENT)
		else:
			btn.add_theme_stylebox_override("normal", _make_scroll_button_style("normal", true, 10, 5))
			btn.add_theme_stylebox_override("hover", _make_scroll_button_style("hover", true, 10, 5))
			btn.add_theme_stylebox_override("pressed", _make_scroll_button_style("pressed", true, 10, 5))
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
			_style_mode_tab_button(btn, _active_gem_ids.has(gid))
	if _gem_plaque_canvas != null:
		var fallback_txt := FluffSystem.gem_mosaic_name if not FluffSystem.gem_mosaic_name.is_empty() else "ПОПУШОК"
		var txt := _gem_name_input.text.strip_edges() if _gem_name_input != null else fallback_txt
		_gem_plaque_canvas.display_text = txt if not txt.is_empty() else "ПОПУШОК"
		_gem_plaque_canvas.active_gems = _active_gem_ids.duplicate()
		_gem_plaque_canvas.queue_redraw()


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
	sb.bg_color = Color("#fbf6e3") if found else Color("#efe2c6")
	sb.border_color = Color("#34763e") if found else Color("#8a5d34")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(7)
	sb.shadow_color = Color(0.16, 0.08, 0.03, 0.34)
	sb.shadow_size = 3
	sb.shadow_offset = Vector2(2, 3)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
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
		s.texture_margin_left = 12
		s.texture_margin_right = 12
		s.texture_margin_top = 10
		s.texture_margin_bottom = 12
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
		s.texture_margin_left = 26
		s.texture_margin_right = 26
		s.texture_margin_top = 10
		s.texture_margin_bottom = 12
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	s.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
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
