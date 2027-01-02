class_name MinigamesModal
extends Control

## Cozy Minigames Pavilion modal with 5 playable Popuhovo activities:
## 1) "puhraoke" — Ритм-сцена Театра «Пухраоке» (4 lanes, 18s musical round)
## 2) "school_quiz" — Попушкола: 4 спецкурса и Экзамен на Пухтестат (Мух! / Пух! / Фух!)
## 3) "moth_catch" — Ночной сачок у Волшебного пруда (20s pond moth catching + 6-badge collection)
## 4) "water_fishing" — Уютная рыбалка на водные сокровища (Волшебный пруд и Хрустальный берег)
## 5) "puhovik_stack" — Многоуровневый попуховик (cozy Popushok tower stacking & balance)

const MODE_ORDER: Array[String] = ["hub", "puhraoke", "school_quiz", "moth_catch", "water_fishing", "puhovik_stack"]
const MODE_TITLES: Dictionary = {
	"hub": "Каталог",
	"puhraoke": "Пухраоке",
	"school_quiz": "Школа",
	"moth_catch": "Пруд",
	"water_fishing": "Сокровища",
	"puhovik_stack": "Попуховик",
}


static func _draw_cover_tex(ci: CanvasItem, tex: Texture2D, rect: Rect2, tint: Color = Color.WHITE) -> void:
	if tex == null or rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return
	var tw: float = maxf(1.0, float(tex.get_width()))
	var th: float = maxf(1.0, float(tex.get_height()))
	var sc: float = maxf(rect.size.x / tw, rect.size.y / th)
	var src_size := Vector2(rect.size.x / sc, rect.size.y / sc)
	ci.draw_texture_rect_region(tex, rect, Rect2((Vector2(tw, th) - src_size) * 0.5, src_size), tint)

const TEX_PUHTESTAT: Texture2D = preload("res://assets/original/icons/icon_puhtestat.png")
const TEX_RAINBOW_BUTTON: Texture2D = preload("res://assets/original/icons/icon_rainbow_button.png")

const SCHOOL_COURSE_ORDER: Array[String] = ["course_fluff", "course_flora", "course_flight", "course_exam"]
const SCHOOL_COURSES: Dictionary = {
	"course_fluff": {
		"title": "Уход за пухом",
		"short_title": "Уход за пухом",
		"teacher": "Учитель Чистюшок",
		"teacher_short": "Учитель Чистюшок",
		"portrait": "strawberry_popuh",
		"board_tag": "✦ Попушкола · Уход за пухом ✦",
	},
	"course_flora": {
		"title": "Травы и грибы",
		"short_title": "Травы и грибы",
		"teacher": "Учитель Травничок и Грибунчик",
		"teacher_short": "Травничок и Грибунчик",
		"portrait": "mint_popuh",
		"board_tag": "✦ Попушкола · Травы и грибы ✦",
	},
	"course_flight": {
		"title": "Полёты и быт",
		"short_title": "Полёты и быт",
		"teacher": "Учитель Ветерок",
		"teacher_short": "Учитель Ветерок",
		"portrait": "snezhik",
		"board_tag": "✦ Попушкола · Полёты и быт ✦",
	},
	"course_exam": {
		"title": "Экзамен на Пухтестат",
		"short_title": "Экзамен на Пухтестат",
		"teacher": "Строгий Лечебный попух",
		"teacher_short": "Лечебный попух",
		"portrait": "healer_popuh",
		"board_tag": "★ Экзамен на Пухтестат · Строгий Лечебный попух ★",
	},
}

const SCHOOL_COURSE_QUESTIONS: Dictionary = {
	"course_fluff": [
		{
			"id": "fluff_comb",
			"question": "Чем в Попухово бережнее всего распушить шёрстку после прогулки по колючей чаще?",
			"choices": [
				"Сухой еловой шишкой",
				"Золотым или деревянным гребешком и мятным бальзамом",
				"Ледяной сосулькой",
				"Громким чиханием в кусты",
			],
			"correct": 1,
			"explain": "Золотой гребешок и капля мятного бальзама снимают все репьи и делают пух шелковистым, как облачко!",
		},
		{
			"id": "fluff_bath",
			"question": "Что случается с попушочком, если он долго забывает купаться и расчёсываться?",
			"choices": [
				"Он становится прозрачным",
				"Пух сбивается в колтуны, и попушок превращается в колючего трепуха",
				"У него вырастают рога как у оленя",
				"Он начинает светиться синим",
			],
			"correct": 1,
			"explain": "Без тёплого купания пух спутывается, но купель с шёлковым шампунем мигом возвращает мягкость!",
		},
		{
			"id": "fluff_slippers",
			"question": "Зачем аккуратные попушочки надевают мягкие тапочки на лапки перед прогулкой по росе и на кухне?",
			"choices": [
				"Чтобы топать громче всех в деревне",
				"Чтобы сберечь чистый пух на лапках от росы, грязи и липкого мёда",
				"Чтобы быстрее копать подземные ходы",
				"Чтобы кататься на них как на лыжах",
			],
			"correct": 1,
			"explain": "Мягкие тапочки на лапки берегут пушистые пяточки от сырого мха, сока ягод и липких крошек!",
		},
		{
			"id": "fluff_honey",
			"question": "Как по заветам Чистюшка правильно угощаться Праздничным мёдом, чтобы не попасть на перепушение?",
			"choices": [
				"Нырнуть в горшочек с головой",
				"Есть аккуратно ложечкой и сразу умыть щёчки и лапки",
				"Намазать мёд на крылышки для блеска",
				"Смешать мёд с хвоей и песком",
			],
			"correct": 1,
			"explain": "Мёд в Попухово сладкий, но липкий — аккуратная ложечка и тёплая водичка сохраняют идеальную пушистость!",
		},
		{
			"id": "fluff_drying",
			"question": "Как правильно сушить и распушать шёрстку сразу после тёплого купания в баньке?",
			"choices": [
				"Выбежать без шапки на мороз",
				"Лечь отдохнуть в сырую лужу",
				"Промокнуть мягким полотенцем и бережно распушить гребешком по росту шерсти",
				"Покататься по репейнику",
			],
			"correct": 2,
			"explain": "Тёплое полотенце и бережное распушение от ушек до хвостика — главный секрет Чистюшка!",
		},
	],
	"course_flora": [
		{
			"id": "flora_mushroom_rule",
			"question": "Как звучит золотое правило Грибунчика при сборе грибов в лесу и пещерах?",
			"choices": [
				"Пробуй каждый гриб на зубок!",
				"Знаешь гриб — можно! Не знаешь — не трогай!",
				"Собирай только самые яркие в крапинку",
				"Грибы вообще нельзя класть в корзинку",
			],
			"correct": 1,
			"explain": "Гриб-мух! «Знаешь гриб — можно, а не знаешь гриб — не трогай!» — закон каждого умного грибника.",
		},
		{
			"id": "flora_three_fruits",
			"question": "Сколько сладких ягод или фруктов подряд можно съесть попушку, прежде чем заболит животик?",
			"choices": [
				"Только одну ягодку в неделю",
				"Две — третий фрукт подряд уже даст лёгкую хворь животика!",
				"Семь полных корзинок без остановки",
				"Сколько угодно, ограничений нет",
			],
			"correct": 1,
			"explain": "Правило трёх фруктов: две сладкие ягоды радуют, а третья подряд просит перерыва (если ты не «Выспавшийся»)!",
		},
		{
			"id": "flora_peas",
			"question": "Какой свежий зелёный плод мигом успокаивает животик попушка и обнуляет счётчик фруктов?",
			"choices": [
				"Сладкая малина",
				"Свежий зелёный горошек",
				"Береговой камешек",
				"Сосновая иголка",
			],
			"correct": 1,
			"explain": "Зелёный горошек — главный лекарь Травничка: с ним и в прятки играют, и животик он успокаивает за секунду!",
		},
		{
			"id": "flora_dill",
			"question": "Зачем Травничок и Лечебный попух кладут душистый укроп и мяту в тёплый луговой отвар?",
			"choices": [
				"Чтобы чай мгновенно превратился в лёд",
				"Для лёгкого животика, бодрости и свежего травяного аромата пуха",
				"Чтобы покрасить лапки в изумрудный цвет",
				"Только для украшения крышки чайника",
			],
			"correct": 1,
			"explain": "Веточка укропа и листик мяты в тёплом отваре бережно снимают тяжесть в животике и дарят бодрость!",
		},
		{
			"id": "flora_hybrid_berry",
			"question": "Какая северная ягода рядом с клубникой в Оранжерее дарит хрустальную Ледяную землянику?",
			"choices": [
				"Морозная клюква",
				"Колючий репейник",
				"Сухой камыш",
				"Горький мухомор",
			],
			"correct": 0,
			"explain": "Соседство Клубники и Морозной клюквы в Оранжерее рождает редкую Ледяную землянику — гордость Травничка!",
		},
	],
	"course_flight": [
		{
			"id": "flight_48h",
			"question": "Сколько часов длятся настоящие неспешные сутки в волшебном мире Попухово?",
			"choices": [
				"12 часов",
				"24 часа",
				"Целых 48 часов — чтобы успеть и полетать, и выспаться!",
				"Ровно 8 часов",
			],
			"correct": 2,
			"explain": "В сутках Попухово 48 часов! Хватает времени на полёты, чаепития с пирогами и долгий мягкий сон.",
		},
		{
			"id": "flight_domes",
			"question": "Зачем над деревней Попухово и уютными гнёздышками держат волшебные пух-купола и Тёплый купол?",
			"choices": [
				"Чтобы никто не слышал песен на площади",
				"Чтобы беречь тепло, тихий свет и мягкий пух от бурь и непогоды",
				"Чтобы прятать корзинки с орешками",
				"Чтобы останавливать ветер навсегда",
			],
			"correct": 1,
			"explain": "Пух-купола и Тёплый купол Хозяина Болот укрывают деревню бережным барьером и хранят уют в любую погоду!",
		},
		{
			"id": "flight_underground",
			"question": "Чем славится уютная Подземная деревня под корнями старых деревьев Попухово?",
			"choices": [
				"Там только пустые тёмные камни",
				"Светящимися грибами, тёплой Подземной банькой и мудрым Старостой Кротом",
				"Жаркой пустыней с кактусами",
				"Водопадом из солёной воды",
			],
			"correct": 1,
			"explain": "В Подземной деревне светло от грибов, шумит паром банька, а Староста Крот угощает целебными корешками!",
		},
		{
			"id": "flight_snow_peaks",
			"question": "Что сияет высоко на Северных Снежных пиках — родине Снежинки и Морозного Старейшины?",
			"choices": [
				"Тропические пальмы и гамаки",
				"Зеркальное озеро, северное сияние и хрустальный Маяк сияния",
				"Громадная мельница из шишек",
				"Болотные кочки без снега",
			],
			"correct": 1,
			"explain": "На Снежных пиках переливается Зеркальное озеро и светит Маяк сияния — любимое место для полётов на ветерке!",
		},
		{
			"id": "flight_gliding",
			"question": "Как по науке Учителя Ветерка юному попушочку правильнее всего планировать с высокой ветки?",
			"choices": [
				"Закрыть глаза и нырнуть вниз камнем",
				"Распушить хвостик-руль, расправить крылышки и поймать мягкий поток воздуха",
				"Спрятать крылышки под шарфик",
				"Набить щёки шишками для утяжеления",
			],
			"correct": 1,
			"explain": "Распушённый хвостик держит равновесие, а лёгкие крылышки превращают любой спуск в плавный полёт!",
		},
	],
}

const EXAM_CORRECT_REACTIONS: Array[String] = [
	"Хм... Верно! Не расслабляться — это был разминочный билет! ",
	"Гм-м, точно в цель! Даже мой градусник одобрительно пискнул! ",
	"Принято! Так и запишу в протокол пушистости: «знает на Мух»! ",
	"Без единой запинки?! У тебя точно нет шпаргалки в тапочке?! ",
	"Отменно! Я бы наградил тебя пирогом... но случайно съел его с нервов! ",
]

const EXAM_WRONG_REACTIONS: Array[String] = [
	"Ай-яй-яй! Попался на билете! Срочно прописываю двойную дозу учебника! ",
	"Ой, мимо! Мой стетоскоп чуть с ушей не подпрыгнул! ",
	"Неверно! Ещё пара таких промахов — и отправлю на перепушение с укропным отваром! ",
	"Гм! Голова забита ягодными пирогами вместо конспектов? Запомни крепко: ",
	"Ох, промах! Собери пушинки в кулачок — вытянем следующий билет! ",
]

const PUHOVIK_STACK_STEP_Y := 41.0
const PUHOVIK_HIT_HALF_W := 40.0
const PUHOVIK_PERFECT_HALF_W := 11.0
const PUHOVIK_MOSS_HALF_W := 118.0
const PUHOVIK_SCALE_FREQS: Array[float] = [
	523.25, 587.33, 659.25, 783.99, 880.0, 1046.50, 1174.66, 1318.51, 1567.98,
]
const TEX_PUHOVIK_BG: Texture2D = preload("res://assets/original/ui/minigame_puhovik_bg.png")
const TEX_PUHOVIK_CLOUD: Texture2D = preload("res://assets/original/ui/puhovik_delivery_cloud.png")

const PUHOVIK_PALETTES: Array[Dictionary] = [
	{
		"id": "strawberry",
		"name": "Клубничный попушок",
		"species": "strawberry_popuh",
		"idle": preload("res://assets/original/ui/portrait_strawberry_popuh.png"),
		"blink": preload("res://assets/original/ui/portrait_strawberry_popuh_blink.png"),
		"talk": preload("res://assets/original/ui/portrait_strawberry_popuh_talk.png"),
		"draw_h": 58.0,
		"bottom_pad": 1.0,
		"aura": Color("#ff98be"),
	},
	{
		"id": "snezhik",
		"name": "Снежик",
		"species": "snezhik",
		"idle": preload("res://assets/original/ui/portrait_snezhik.png"),
		"blink": preload("res://assets/original/ui/portrait_snezhik_blink.png"),
		"talk": preload("res://assets/original/ui/portrait_snezhik_talk.png"),
		"draw_h": 56.0,
		"bottom_pad": 0.0,
		"aura": Color("#bfe6ff"),
	},
	{
		"id": "mint",
		"name": "Мятный попушок",
		"species": "mint_popuh",
		"idle": preload("res://assets/original/ui/portrait_mint_popuh.png"),
		"blink": preload("res://assets/original/ui/portrait_mint_popuh_blink.png"),
		"talk": preload("res://assets/original/ui/portrait_mint_popuh_talk.png"),
		"draw_h": 58.0,
		"bottom_pad": 1.0,
		"aura": Color("#9ce8c4"),
	},
	{
		"id": "solar",
		"name": "Солнечный попушок",
		"species": "solar_popuh",
		"idle": preload("res://assets/original/ui/portrait_solar_popuh.png"),
		"blink": preload("res://assets/original/ui/portrait_solar_popuh_blink.png"),
		"talk": preload("res://assets/original/ui/portrait_solar_popuh_talk.png"),
		"draw_h": 58.0,
		"bottom_pad": 1.0,
		"aura": Color("#ffe07a"),
	},
	{
		"id": "blueberry",
		"name": "Черничный попушок",
		"species": "blueberry_popuh",
		"idle": preload("res://assets/original/ui/portrait_blueberry_popuh.png"),
		"blink": preload("res://assets/original/ui/portrait_blueberry_popuh_blink.png"),
		"talk": preload("res://assets/original/ui/portrait_blueberry_popuh_talk.png"),
		"draw_h": 68.0,
		"bottom_pad": 8.0,
		"aura": Color("#a89af2"),
	},
	{
		"id": "lingon",
		"name": "Брусничный попушок",
		"species": "lingon_popuh",
		"idle": preload("res://assets/original/ui/portrait_lingon_popuh.png"),
		"blink": preload("res://assets/original/ui/portrait_lingon_popuh_blink.png"),
		"talk": preload("res://assets/original/ui/portrait_lingon_popuh_talk.png"),
		"draw_h": 58.0,
		"bottom_pad": 1.0,
		"aura": Color("#f07c86"),
	},
	{
		"id": "fire",
		"name": "Огненный попушок",
		"species": "fire_popuh",
		"idle": preload("res://assets/original/ui/portrait_fire_popuh.png"),
		"blink": preload("res://assets/original/ui/portrait_fire_popuh_blink.png"),
		"talk": preload("res://assets/original/ui/portrait_fire_popuh_talk.png"),
		"draw_h": 58.0,
		"bottom_pad": 1.0,
		"aura": Color("#ff9a52"),
	},
	{
		"id": "royal",
		"name": "Королевский попушок",
		"species": "royal_popuh",
		"idle": preload("res://assets/original/ui/portrait_royal_popuh.png"),
		"blink": preload("res://assets/original/ui/portrait_royal_popuh_blink.png"),
		"talk": preload("res://assets/original/ui/portrait_royal_popuh_talk.png"),
		"draw_h": 56.0,
		"bottom_pad": 0.0,
		"aura": Color("#ffd859"),
	},
]

const FISHING_WAIT_MIN := 1.6
const FISHING_WAIT_MAX := 3.4
const FISHING_BITE_WINDOW := 2.2
const FISHING_CAST_DURATION := 0.28

const TEX_FISHING_POND_BG: Texture2D = preload("res://assets/original/ui/fishing_pond_bg.png")
const TEX_FISHING_SHORE_BG: Texture2D = preload("res://assets/original/ui/fishing_shore_bg.png")
const TEX_FISHING_BOBBER: Texture2D = preload("res://assets/original/ui/fishing_bobber.png")
const TEX_FISHING_ROD: Texture2D = preload("res://assets/original/ui/fishing_rod.png")
const TEX_WT_ICONS: Dictionary = {
	"wt_dew_carp": preload("res://assets/original/icons/wt_dew_carp.png"),
	"wt_lily_frog": preload("res://assets/original/icons/wt_lily_frog.png"),
	"wt_moss_bottle": preload("res://assets/original/icons/wt_moss_bottle.png"),
	"wt_moon_lotus": preload("res://assets/original/icons/wt_moon_lotus.png"),
	"wt_crystal_fish": preload("res://assets/original/icons/wt_crystal_fish.png"),
	"wt_pearl_shell": preload("res://assets/original/icons/wt_pearl_shell.png"),
	"wt_star_seahorse": preload("res://assets/original/icons/wt_star_seahorse.png"),
	"wt_aurora_amber": preload("res://assets/original/icons/wt_aurora_amber.png"),
}

const PUHRAOKE_DURATION := 18.0
const PUHRAOKE_TRAVEL_SEC := 1.65
const PUHRAOKE_PERFECT_WIN := 0.12
const PUHRAOKE_GOOD_WIN := 0.28
const PUHRAOKE_MISS_PAST := 0.30

const PUHRAOKE_DIFFS: Array[Dictionary] = [
	{
		"id": "easy",
		"label": "★ Лёгкий",
		"travel_sec": 1.95,
		"perfect_win": 0.16,
		"good_win": 0.35,
		"miss_past": 0.38,
		"hint": "Неспешный темп (14 нот) · мягкое окно попадания",
	},
	{
		"id": "normal",
		"label": "★★ Средний",
		"travel_sec": 1.65,
		"perfect_win": 0.12,
		"good_win": 0.28,
		"miss_past": 0.30,
		"hint": "Классический ритм Пухраоке (20 нот)",
	},
	{
		"id": "hard",
		"label": "★★★ Сложный",
		"travel_sec": 1.35,
		"perfect_win": 0.10,
		"good_win": 0.22,
		"miss_past": 0.25,
		"hint": "Быстрый концертный темп (28 нот) · для звёзд сцены!",
	},
]

const LANE_LABELS: Array[String] = ["[1 / A] Пи!", "[2 / S] Мух!", "[3 / D] Пуфф!", "[4 / F] Тинь!"]
const LANE_WORDS: Array[String] = ["Пи!", "Мух!", "Пуфф!", "Тинь!"]
const LANE_COLORS: Array[Color] = [
	Color("#ff7eb6"),
	Color("#ffd24c"),
	Color("#68e6be"),
	Color("#98b6ff"),
]
const LANE_FREQS: Array[float] = [523.25, 659.25, 783.99, 1046.50]

const MOTH_ROUND_DURATION := 20.0
const MOTH_CATCH_RADIUS := 42.0

const MOTH_DIFFS: Array[Dictionary] = [
	{
		"id": "easy",
		"label": "★ Лёгкий",
		"max_moths": 5,
		"spd_min": 34.0,
		"spd_max": 66.0,
		"catch_r": 48.0,
		"spawn_cd": 0.42,
		"pts_mult": 1.0,
		"hint": "Спокойный вечерний пруд · плавные мотыльки и широкий сачок",
	},
	{
		"id": "normal",
		"label": "★★ Средний",
		"max_moths": 6,
		"spd_min": 56.0,
		"spd_max": 102.0,
		"catch_r": 42.0,
		"spawn_cd": 0.30,
		"pts_mult": 1.25,
		"hint": "Оживлённый пруд · быстрые мотыльки и ×1.25 к очкам",
	},
	{
		"id": "hard",
		"label": "★★★ Сложный",
		"max_moths": 7,
		"spd_min": 82.0,
		"spd_max": 138.0,
		"catch_r": 36.0,
		"spawn_cd": 0.22,
		"pts_mult": 1.5,
		"hint": "Стремительный сумеречный рой · юркие мотыльки и ×1.5 к очкам!",
	},
]
const QUIZ_ROUND_SIZE := 5

const BG_PUHRAOKE_PATH := "res://assets/original/ui/minigame_puhraoke_bg.png"
const BG_SCHOOL_BOARD_PATH := "res://assets/original/ui/minigame_school_board.png"
const BG_POND_PATH := "res://assets/original/ui/minigame_pond_bg.png"
const AUDIENCE_SPRITES: Array[String] = [
	"res://assets/original/ui/portrait_strawberry_popuh.png",
	"res://assets/original/ui/portrait_mint_popuh.png",
	"res://assets/original/ui/portrait_solar_popuh.png",
	"res://assets/original/ui/portrait_blueberry_popuh.png",
	"res://assets/original/ui/portrait_snezhik.png",
	"res://assets/original/ui/portrait_fire_popuh.png",
]
const AUDIENCE_SPECIES: Array[String] = [
	"strawberry_popuh",
	"mint_popuh",
	"solar_popuh",
	"blueberry_popuh",
	"snezhik",
	"fire_popuh",
]


static func draw_storybook_plaque(
	ci: CanvasItem,
	rect: Rect2,
	fill_col: Color = Color(0.129, 0.078, 0.118, 0.88),
	gold_col: Color = Color(0.784, 0.592, 0.227, 0.96),
	alpha_mul: float = 1.0
) -> void:
	if ci == null or rect.size.x < 8.0 or rect.size.y < 8.0:
		return
	var a: float = clampf(alpha_mul, 0.0, 1.0)
	if a <= 0.01:
		return
	var x: float = floorf(rect.position.x)
	var y: float = floorf(rect.position.y)
	var rw: float = floorf(rect.size.x)
	var rh: float = floorf(rect.size.y)
	var r := Rect2(x, y, rw, rh)
	# 1. Soft outer drop shadow
	ci.draw_rect(Rect2(x, y + 2.0, rw, rh), Color(0.04, 0.02, 0.04, 0.42 * a))
	# 2. Cozy twilight-mahogany inner panel fill
	ci.draw_rect(r, Color(fill_col.r, fill_col.g, fill_col.b, fill_col.a * a))
	# 3. Warm top inner bevel highlight & subtle bottom inner shade
	ci.draw_rect(Rect2(x + 3.0, y + 3.0, maxf(1.0, rw - 6.0), 2.0), Color(1.0, 0.92, 0.72, 0.14 * a))
	ci.draw_rect(Rect2(x + 3.0, y + rh - 5.0, maxf(1.0, rw - 6.0), 2.0), Color(0.04, 0.02, 0.03, 0.28 * a))
	# 4. Carved outer walnut bezel (#3b2010, 2px)
	ci.draw_rect(r, Color(0.231, 0.125, 0.063, 0.98 * a), false, 2.0)
	# 5. Antique gold inner trim (#c8973a or accent, 1.5px)
	var trim_r := Rect2(x + 2.0, y + 2.0, maxf(2.0, rw - 4.0), maxf(2.0, rh - 4.0))
	ci.draw_rect(trim_r, Color(gold_col.r, gold_col.g, gold_col.b, gold_col.a * a), false, 1.5)
	# 6. Four tiny antique-gold corner stud rivets (2x2 px)
	var stud_col := Color(minf(1.0, gold_col.r + 0.16), minf(1.0, gold_col.g + 0.16), minf(1.0, gold_col.b + 0.14), 0.98 * a)
	var stud_sh := Color(0.16, 0.08, 0.03, 0.75 * a)
	var corners: Array[Vector2] = [
		Vector2(x + 4.0, y + 4.0),
		Vector2(x + rw - 6.0, y + 4.0),
		Vector2(x + 4.0, y + rh - 6.0),
		Vector2(x + rw - 6.0, y + rh - 6.0),
	]
	for cp: Vector2 in corners:
		ci.draw_rect(Rect2(cp.x + 1.0, cp.y + 1.0, 2.0, 2.0), stud_sh)
		ci.draw_rect(Rect2(cp.x, cp.y, 2.0, 2.0), stud_col)


static func draw_stage_inner_bezel(ci: CanvasItem, w: float, h: float) -> void:
	if ci == null or w < 12.0 or h < 12.0:
		return
	# Carved walnut inner lip + antique-gold filigree inset + 4 corner studs
	ci.draw_rect(Rect2(1.5, 1.5, w - 3.0, h - 3.0), Color("#3b2010", 0.94), false, 3.0)
	ci.draw_rect(Rect2(4.0, 4.0, w - 8.0, h - 8.0), Color("#c8973a", 0.56), false, 1.0)
	var stud_col := Color("#e2b75a", 0.85)
	for cp: Vector2 in [
		Vector2(4.0, 4.0),
		Vector2(w - 7.0, 4.0),
		Vector2(4.0, h - 7.0),
		Vector2(w - 7.0, h - 7.0),
	]:
		ci.draw_rect(Rect2(cp.x, cp.y, 3.0, 3.0), stud_col)


class CrispStageTextLayer extends Control:
	var owner_stage: Control
	var mode: String = "puhraoke"

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		set_anchors_preset(Control.PRESET_FULL_RECT)

	func _draw() -> void:
		if owner_stage == null:
			return
		var s := size
		if s.x <= 8.0 or s.y <= 8.0:
			return
		var w := s.x
		var h := s.y
		var bold_font := PopuhovoTheme.get_bold_font()
		var body_font := PopuhovoTheme.get_body_font()
		if bold_font == null:
			return
		if mode == "puhraoke":
			var st := owner_stage as PuhraokeStageCanvas
			var stage_left := w * 0.17
			var stage_w := w * 0.66
			var hit_y := h * 0.72
			for fb in st.feedbacks:
				var age := float(fb.get("age", 0.0))
				var max_age := maxf(0.01, float(fb.get("max_age", 0.75)))
				var t := clampf(age / max_age, 0.0, 1.0)
				var lane := int(fb.get("lane", 0))
				var fx := stage_left + stage_w * (float(lane) + 0.5) / 4.0
				var fy := hit_y - 34.0 - t * 34.0
				var fcol: Color = fb.get("color", Color.WHITE) as Color
				var draw_col := Color(fcol.r, fcol.g, fcol.b, 1.0 - t)
				var txt := str(fb.get("text", ""))
				draw_string(bold_font, Vector2(fx - 69.0, fy + 1.0), txt, HORIZONTAL_ALIGNMENT_CENTER, 140.0, 17, Color(0.06, 0.02, 0.04, 0.80 * (1.0 - t)))
				draw_string(bold_font, Vector2(fx - 70.0, fy), txt, HORIZONTAL_ALIGNMENT_CENTER, 140.0, 17, draw_col)
			if not st.is_playing:
				var banner_y := h * 0.40
				var box_r := Rect2(w * 0.15, banner_y - 38.0, w * 0.70, 82.0)
				MinigamesModal.draw_storybook_plaque(
					self,
					box_r,
					Color(0.129, 0.078, 0.118, 0.90),
					Color("#d8a43e"),
					1.0
				)
				if st.is_finished:
					var res_title := "Браво! Итоговый счёт: %d" % st.score
					var res_sub := "★ Звезда сцены! Набери 8+ для короны и ауры." if st.score < 8 else "★ Бис! Звёздная аура и награда Короны сияют!"
					draw_string(bold_font, Vector2(w * 0.17 + 1.0, banner_y - 3.0), res_title, HORIZONTAL_ALIGNMENT_CENTER, w * 0.66, 21, Color(0.06, 0.03, 0.04, 0.85))
					draw_string(bold_font, Vector2(w * 0.17, banner_y - 4.0), res_title, HORIZONTAL_ALIGNMENT_CENTER, w * 0.66, 21, Color(1.0, 0.93, 0.62, 1.0))
					if body_font != null:
						draw_string(body_font, Vector2(w * 0.17, banner_y + 24.0), res_sub, HORIZONTAL_ALIGNMENT_CENTER, w * 0.66, 15, Color(0.98, 0.94, 0.86, 0.96))
				else:
					draw_string(bold_font, Vector2(w * 0.17 + 1.0, banner_y - 3.0), "Театральная сцена «Пухраоке»", HORIZONTAL_ALIGNMENT_CENTER, w * 0.66, 20, Color(0.06, 0.03, 0.04, 0.85))
					draw_string(bold_font, Vector2(w * 0.17, banner_y - 4.0), "Театральная сцена «Пухраоке»", HORIZONTAL_ALIGNMENT_CENTER, w * 0.66, 20, Color(1.0, 0.93, 0.62, 1.0))
					if body_font != null:
						draw_string(body_font, Vector2(w * 0.17, banner_y + 24.0), "Нажмите «▶ Старт», ловите нотки [1]–[4] или нажатием!", HORIZONTAL_ALIGNMENT_CENTER, w * 0.66, 15, Color(0.98, 0.94, 0.86, 0.96))
		elif mode == "pond":
			var pd := owner_stage as MothPondCanvas
			for pp in pd.popups:
				var age := float(pp["age"])
				var max_age := maxf(0.01, float(pp["max_age"]))
				var t := clampf(age / max_age, 0.0, 1.0)
				var pcol: Color = pp["color"] as Color
				var ppos: Vector2 = (pp["pos"] as Vector2) + Vector2(0.0, -t * 24.0)
				draw_string(bold_font, ppos + Vector2(-99.0, 1.0), str(pp["text"]), HORIZONTAL_ALIGNMENT_CENTER, 200.0, 16, Color(0.04, 0.06, 0.08, 0.82 * (1.0 - t)))
				draw_string(bold_font, ppos + Vector2(-100.0, 0.0), str(pp["text"]), HORIZONTAL_ALIGNMENT_CENTER, 200.0, 16, Color(pcol.r, pcol.g, pcol.b, 1.0 - t))
			if pd.is_finished:
				var by := h * 0.42
				var box_r := Rect2(w * 0.15, by - 38.0, w * 0.70, 80.0)
				MinigamesModal.draw_storybook_plaque(
					self,
					box_r,
					Color(0.11, 0.09, 0.14, 0.90),
					Color("#c8973a"),
					1.0
				)
				draw_string(bold_font, Vector2(w * 0.17 + 1.0, by - 1.0), "Ловля завершена! Очки: %d" % pd.score, HORIZONTAL_ALIGNMENT_CENTER, w * 0.66, 21, Color(0.06, 0.03, 0.04, 0.85))
				draw_string(bold_font, Vector2(w * 0.17, by - 2.0), "Ловля завершена! Очки: %d" % pd.score, HORIZONTAL_ALIGNMENT_CENTER, w * 0.66, 21, Color(0.98, 0.95, 0.76, 1.0))
				if body_font != null:
					draw_string(body_font, Vector2(w * 0.17, by + 24.0), "Нажмите «✦ Сыграть ещё», чтобы поймать редких мотыльков!", HORIZONTAL_ALIGNMENT_CENTER, w * 0.66, 15, Color(0.84, 0.96, 0.94, 0.96))


class PuhraokeStageCanvas extends Control:
	var clock: float = 0.0
	var is_playing: bool = false
	var is_finished: bool = false
	var round_time: float = 0.0
	var score: int = 0
	var combo: int = 0
	var travel_sec: float = PUHRAOKE_TRAVEL_SEC
	var miss_past: float = PUHRAOKE_MISS_PAST
	var notes: Array[Dictionary] = []  # {lane, hit_time, state: "pending"|"hit"|"missed"}
	var lane_flash: Array[float] = [0.0, 0.0, 0.0, 0.0]
	var feedbacks: Array[Dictionary] = []  # {text, lane, color, age, max_age}
	var cheer_energy: float = 0.0
	var _bg_tex: Texture2D
	var _note_texs: Array[Texture2D] = []
	var _ring_texs: Array[Texture2D] = []
	var _audience_texs: Array[Texture2D] = []
	var _audience_blink_texs: Array[Texture2D] = []
	var _audience_talk_texs: Array[Texture2D] = []
	var _audience_rigs: Array[Popushok3DAnimator.TurnRig] = []
	var _audience_spin_delays: Array[float] = []
	var _audience_spin_dirs: Array[float] = []
	var _wave_toggle: float = 1.0
	var _text_layer: CrispStageTextLayer

	func _init() -> void:
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if ResourceLoader.exists(BG_PUHRAOKE_PATH):
			_bg_tex = load(BG_PUHRAOKE_PATH)
		for i in range(4):
			var np := "res://assets/original/ui/puhraoke_note_%d.png" % i
			var rp := "res://assets/original/ui/puhraoke_ring_%d.png" % i
			_note_texs.append(load(np) if ResourceLoader.exists(np) else null)
			_ring_texs.append(load(rp) if ResourceLoader.exists(rp) else null)
		for a_idx in range(AUDIENCE_SPECIES.size()):
			var sp_id: String = AUDIENCE_SPECIES[a_idx]
			var ap: String = AUDIENCE_SPRITES[a_idx] if a_idx < AUDIENCE_SPRITES.size() else ("res://assets/original/ui/portrait_%s.png" % sp_id)
			var bp: String = "res://assets/original/ui/portrait_%s_blink.png" % sp_id
			var tp: String = "res://assets/original/ui/portrait_%s_talk.png" % sp_id
			var base_t: Texture2D = (load(ap) as Texture2D) if ResourceLoader.exists(ap) else null
			var blink_t: Texture2D = (load(bp) as Texture2D) if ResourceLoader.exists(bp) else null
			var talk_t: Texture2D = (load(tp) as Texture2D) if ResourceLoader.exists(tp) else null
			_audience_texs.append(base_t)
			_audience_blink_texs.append(blink_t)
			_audience_talk_texs.append(talk_t)
			var rig := Popushok3DAnimator.TurnRig.new(sp_id, 1.0 if (a_idx % 2 == 0) else -1.0)
			rig.auto_face_velocity = false
			rig.gait_phase = float(a_idx) * 0.95
			rig.wing_phase = float(a_idx) * 1.15
			rig.idle_clock = float(a_idx) * 0.80
			_audience_rigs.append(rig)
			_audience_spin_delays.append(0.0)
			_audience_spin_dirs.append(1.0)
		_text_layer = CrispStageTextLayer.new()
		_text_layer.owner_stage = self
		_text_layer.mode = "puhraoke"
		add_child(_text_layer)

	func clear_audience_twirls() -> void:
		for i in range(_audience_spin_delays.size()):
			_audience_spin_delays[i] = 0.0

	func trigger_audience_dance_twirl(stagger_sec: float = 0.075, dir: float = 0.0) -> void:
		var use_dir: float = dir
		if absf(use_dir) < 0.1:
			use_dir = _wave_toggle
			_wave_toggle = -_wave_toggle
		var cnt: int = _audience_rigs.size()
		for a_idx in range(cnt):
			var order_idx: int = a_idx if use_dir >= 0.0 else (cnt - 1 - a_idx)
			var delay: float = float(order_idx) * maxf(0.0, stagger_sec)
			if delay <= 0.001:
				_audience_spin_delays[a_idx] = 0.0
				_audience_rigs[a_idx].trigger_spin(1.0, use_dir, 10.8)
			else:
				_audience_spin_delays[a_idx] = delay
				_audience_spin_dirs[a_idx] = use_dir

	func trigger_audience_hit_react(lane: int, do_twirl: bool) -> void:
		var cnt: int = _audience_rigs.size()
		for a_idx in range(cnt):
			var rig: Popushok3DAnimator.TurnRig = _audience_rigs[a_idx]
			rig.trigger_hop_squash(0.86, 1.16)
			rig.wing_phase = fmod(rig.wing_phase + 0.9, TAU * 16.0)
		if do_twirl:
			var wave_dir: float = 1.0 if lane < 2 else -1.0
			trigger_audience_dance_twirl(0.07, wave_dir)

	func add_feedback(text: String, lane: int, col: Color) -> void:
		feedbacks.append({
			"text": text,
			"lane": lane,
			"color": col,
			"age": 0.0,
			"max_age": 0.75,
		})

	func step(delta: float) -> void:
		for i in range(4):
			lane_flash[i] = maxf(0.0, lane_flash[i] - delta * 3.8)
		cheer_energy = maxf(0.0, cheer_energy - delta * 1.4)
		for idx in range(feedbacks.size() - 1, -1, -1):
			var fb: Dictionary = feedbacks[idx]
			fb["age"] = float(fb["age"]) + delta
			if float(fb["age"]) >= float(fb["max_age"]):
				feedbacks.remove_at(idx)

		var sway_speed: float = 2.0 + cheer_energy * 1.45
		var sway_amp: float = 0.72 + cheer_energy * 0.72
		for a_idx in range(_audience_rigs.size()):
			var rig: Popushok3DAnimator.TurnRig = _audience_rigs[a_idx]
			if _audience_spin_delays[a_idx] > 0.0:
				_audience_spin_delays[a_idx] = maxf(0.0, _audience_spin_delays[a_idx] - delta)
				if _audience_spin_delays[a_idx] <= 0.0:
					rig.trigger_spin(1.0, _audience_spin_dirs[a_idx], 10.8)
			if not rig.is_spinning():
				var desired_yaw: float = sin(clock * sway_speed + float(a_idx) * 0.92) * sway_amp
				rig.set_facing(1.0 if desired_yaw >= 0.0 else -1.0, absf(desired_yaw), false)
			rig.step(delta, Vector2.INF, "sing", 32.0 + cheer_energy * 72.0)
			if cheer_energy > 0.02:
				rig.gait_phase = fmod(rig.gait_phase + delta * cheer_energy * 4.8, TAU * 16.0)
				rig.wing_phase = fmod(rig.wing_phase + delta * cheer_energy * 6.0, TAU * 16.0)

	func _draw() -> void:
		var s := size
		if s.x <= 8.0 or s.y <= 8.0:
			return
		var w := s.x
		var h := s.y

		# 1. Lush 16-bit velvet theater stage backdrop
		if _bg_tex != null:
			MinigamesModal._draw_cover_tex(self, _bg_tex, Rect2(Vector2.ZERO, s))
		else:
			draw_rect(Rect2(0.0, 0.0, w, h), Color(0.14, 0.06, 0.11, 1.0))

		var stage_left := w * 0.17
		var stage_w := w * 0.66
		var hit_y := h * 0.72
		var floor_y := h * 0.78

		# Warm pulsing overhead spotlight cones + subtle lane guides
		for i in range(4):
			var lane_x0 := stage_left + stage_w * float(i) / 4.0
			var lane_w := stage_w / 4.0
			var cx := lane_x0 + lane_w * 0.5
			var lcol: Color = LANE_COLORS[i]
			var flash := lane_flash[i]

			var beam := PackedVector2Array([
				Vector2(cx - 14.0, h * 0.14),
				Vector2(cx + 14.0, h * 0.14),
				Vector2(cx + 48.0, floor_y),
				Vector2(cx - 48.0, floor_y),
			])
			draw_colored_polygon(beam, Color(lcol.r, lcol.g, lcol.b, 0.055 + 0.13 * flash))
			draw_rect(Rect2(lane_x0 + 6.0, h * 0.15, lane_w - 12.0, hit_y - h * 0.15), Color(1.0, 0.95, 0.88, 0.03 + 0.07 * flash))
			if i > 0:
				draw_line(Vector2(lane_x0, h * 0.18), Vector2(lane_x0, floor_y - 4.0), Color(1.0, 0.88, 0.64, 0.16), 1.0)

		# Golden shimmering hit baseline
		draw_line(Vector2(stage_left + 12.0, hit_y), Vector2(stage_left + stage_w - 12.0, hit_y), Color(1.0, 0.88, 0.54, 0.45), 2.0)

		# 2. Ornate 16-bit carved gold receptor medallions
		for i in range(4):
			var lane_x0 := stage_left + stage_w * float(i) / 4.0
			var lane_w := stage_w / 4.0
			var cx := lane_x0 + lane_w * 0.5
			var lcol: Color = LANE_COLORS[i]
			var flash := lane_flash[i]
			if flash > 0.02:
				draw_circle(Vector2(cx, hit_y), 29.0 + flash * 10.0, Color(lcol.r, lcol.g, lcol.b, 0.42 * flash))
				draw_arc(Vector2(cx, hit_y), 24.0 + flash * 12.0, 0.0, TAU, 24, Color(1.0, 0.96, 0.78, 0.85 * flash), 2.5)
			var r_tex: Texture2D = _ring_texs[i] if i < _ring_texs.size() else null
			var r_sz := 48.0 + flash * 8.0
			if r_tex != null:
				draw_texture_rect(r_tex, Rect2(cx - r_sz * 0.5, hit_y - r_sz * 0.5, r_sz, r_sz), false, Color(1.0 + flash * 0.25, 1.0 + flash * 0.25, 1.0 + flash * 0.25, 1.0))
			else:
				draw_arc(Vector2(cx, hit_y), 20.0, 0.0, TAU, 24, lcol, 3.0)

		# 3. Descending 16-bit glossy musical note gems
		var spawn_y := h * 0.17
		for note in notes:
			if str(note.get("state", "pending")) != "pending":
				continue
			var hit_t := float(note.get("hit_time", 0.0))
			var dt := hit_t - round_time
			if dt > travel_sec or dt < -miss_past:
				continue
			var progress := 1.0 - (dt / maxf(0.1, travel_sec))
			var ny := lerpf(spawn_y, hit_y, progress)
			var lane := clampi(int(note.get("lane", 0)), 0, 3)
			var lcol: Color = LANE_COLORS[lane]
			var cx := stage_left + stage_w * (float(lane) + 0.5) / 4.0
			var bob := sin(clock * 8.0 + float(lane) * 1.3) * 2.0
			var pulse_s := 1.0 + 0.06 * sin(clock * 10.0 + float(lane))

			draw_circle(Vector2(cx, ny + bob), 24.0, Color(lcol.r, lcol.g, lcol.b, 0.28))
			var n_tex: Texture2D = _note_texs[lane] if lane < _note_texs.size() else null
			if n_tex != null:
				var n_sz := 40.0 * pulse_s
				draw_texture_rect(n_tex, Rect2(cx - n_sz * 0.5, ny + bob - n_sz * 0.5, n_sz, n_sz), false)
			else:
				draw_circle(Vector2(cx, ny + bob), 14.0, lcol)

		# 4. Real cheering 3D pixel-art Popushki singing, fluttering wings & twirling along the stage apron!
		var aud_count: int = mini(_audience_texs.size(), _audience_rigs.size())
		var singing_now: bool = is_playing or cheer_energy > 0.10
		for a_idx in range(aud_count):
			var tex: Texture2D = _audience_texs[a_idx]
			if tex == null:
				continue
			var rig: Popushok3DAnimator.TurnRig = _audience_rigs[a_idx]
			var b_tex: Texture2D = _audience_blink_texs[a_idx] if a_idx < _audience_blink_texs.size() else null
			var t_tex: Texture2D = _audience_talk_texs[a_idx] if a_idx < _audience_talk_texs.size() else null
			var ax: float = w * (0.20 + float(a_idx) * 0.12)
			var hop_speed: float = 5.6 + cheer_energy * 4.8
			var extra_hop: float = absf(sin(clock * hop_speed + float(a_idx) * 1.15)) * (cheer_energy * 6.5)
			var base_y: float = h - 18.0
			var spr_w: float = 46.0
			var spr_h: float = 44.0
			var center_y: float = base_y - spr_h * 0.5 + 4.0 - extra_hop
			var aud_opts: Dictionary = {
				"draw_wings": true,
				"draw_paws": true,
				"draw_shadow": true,
				"altitude_px": extra_hop,
				"shadow_y_offset": spr_h * 0.44,
				"shadow_color": Color(0.10, 0.04, 0.03, 0.44),
				"is_talking": singing_now,
				"blink_tex": b_tex,
				"talk_tex": t_tex,
				"slices": 10,
			}
			Popushok3DAnimator.draw_popushok_3d(self, tex, Vector2(ax, center_y), Vector2(spr_w, spr_h), rig, "sing", aud_opts)

		# 5. Subtle animated sparkle twinkle on overhead theater bulbs
		for b in range(7):
			var bx := w * (0.20 + float(b) * 0.10)
			var by := h * 0.145 + sin(float(b) * 1.1) * 4.0
			var p_a := 0.25 + 0.40 * (0.5 + 0.5 * sin(clock * 4.4 + float(b) * 1.2))
			draw_circle(Vector2(bx, by), 7.0, Color(1.0, 0.88, 0.46, p_a * 0.45))

		# 6. Carved walnut & antique-gold inner stage bezel
		MinigamesModal.draw_stage_inner_bezel(self, w, h)

		if _text_layer != null:
			_text_layer.queue_redraw()


class MothIconControl extends Control:
	var moth_id: String = ""
	var primary: Color = Color("#a2f6ff")
	var accent: Color = Color("#ffffff")
	var caught: bool = false
	var clock: float = 0.0
	var _tex: Texture2D

	func _init() -> void:
		custom_minimum_size = Vector2(40, 32)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func set_moth_species(id: String) -> void:
		moth_id = id
		var p := "res://assets/original/ui/moth_%s.png" % id
		_tex = load(p) if ResourceLoader.exists(p) else null
		queue_redraw()

	func _draw() -> void:
		var cx := size.x * 0.5
		var cy := size.y * 0.5
		if caught:
			draw_circle(Vector2(cx, cy), 14.0, Color(primary.r, primary.g, primary.b, 0.24))
		if _tex != null:
			var flap := 1.0 if not caught else (0.86 + 0.14 * sin(clock * 7.5))
			var tw := 36.0 * flap
			var th := 30.0
			var tint := Color.WHITE if caught else Color(0.22, 0.28, 0.32, 0.52)
			draw_texture_rect(_tex, Rect2(cx - tw * 0.5, cy - th * 0.5, tw, th), false, tint)
			return
		# Fallback if texture missing
		draw_circle(Vector2(cx, cy), 8.0, primary if caught else Color(0.32, 0.36, 0.38, 0.55))


class MothPondCanvas extends Control:
	signal moth_clicked(click_pos: Vector2)

	var clock: float = 0.0
	var is_playing: bool = false
	var is_finished: bool = false
	var score: int = 0
	var moths: Array[Dictionary] = []  # {species: Dict, pos: Vector2, vel: Vector2, phase: float}
	var sparkles: Array[Dictionary] = []  # {pos: Vector2, vel: Vector2, color: Color, age: float, max_age: float}
	var ripples: Array[Dictionary] = []  # {pos: Vector2, age: float, max_age: float, hit: bool}
	var popups: Array[Dictionary] = []  # {text: String, pos: Vector2, color: Color, age: float, max_age: float}
	var _bg_tex: Texture2D
	var _moth_texs: Dictionary = {}
	var _text_layer: CrispStageTextLayer

	func _init() -> void:
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if ResourceLoader.exists(BG_POND_PATH):
			_bg_tex = load(BG_POND_PATH)
		for mid in ["luna_moth", "crystal_moth", "amber_firefly", "mint_flutter", "marsh_wisp_moth", "aurora_moth"]:
			var p := "res://assets/original/ui/moth_%s.png" % mid
			if ResourceLoader.exists(p):
				_moth_texs[mid] = load(p)
		_text_layer = CrispStageTextLayer.new()
		_text_layer.owner_stage = self
		_text_layer.mode = "pond"
		add_child(_text_layer)

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				accept_event()
				moth_clicked.emit(mb.position)

	func add_catch_fx(pos: Vector2, col: Color, popup_text: String) -> void:
		ripples.append({"pos": pos, "age": 0.0, "max_age": 0.55, "hit": true})
		popups.append({"text": popup_text, "pos": pos + Vector2(0.0, -14.0), "color": col, "age": 0.0, "max_age": 0.95})
		for i in range(12):
			var ang := float(i) * TAU / 12.0 + randf_range(-0.18, 0.18)
			var spd := randf_range(38.0, 96.0)
			sparkles.append({
				"pos": pos,
				"vel": Vector2(cos(ang), sin(ang)) * spd,
				"color": col if (i % 2 == 0) else Color(1.0, 0.97, 0.80, 1.0),
				"age": 0.0,
				"max_age": randf_range(0.35, 0.65),
			})

	func add_miss_ripple(pos: Vector2) -> void:
		ripples.append({"pos": pos, "age": 0.0, "max_age": 0.45, "hit": false})

	func step(delta: float) -> void:
		var w := maxf(size.x, 320.0)
		var h := maxf(size.y, 180.0)
		var margin_x := 38.0
		var margin_y := 34.0
		for m in moths:
			var pos: Vector2 = m["pos"]
			var vel: Vector2 = m["vel"]
			var ph := float(m["phase"])
			pos += vel * delta
			pos.y += sin(clock * 4.2 + ph) * 18.0 * delta
			if pos.x < margin_x:
				pos.x = margin_x
				vel.x = absf(vel.x)
			elif pos.x > w - margin_x:
				pos.x = w - margin_x
				vel.x = -absf(vel.x)
			if pos.y < margin_y:
				pos.y = margin_y
				vel.y = absf(vel.y)
			elif pos.y > h - margin_y:
				pos.y = h - margin_y
				vel.y = -absf(vel.y)
			m["pos"] = pos
			m["vel"] = vel

		for idx in range(sparkles.size() - 1, -1, -1):
			var sp: Dictionary = sparkles[idx]
			sp["age"] = float(sp["age"]) + delta
			sp["pos"] = (sp["pos"] as Vector2) + (sp["vel"] as Vector2) * delta
			sp["vel"] = (sp["vel"] as Vector2) * (1.0 - minf(delta * 3.0, 0.5))
			if float(sp["age"]) >= float(sp["max_age"]):
				sparkles.remove_at(idx)

		for idx in range(ripples.size() - 1, -1, -1):
			var rp: Dictionary = ripples[idx]
			rp["age"] = float(rp["age"]) + delta
			if float(rp["age"]) >= float(rp["max_age"]):
				ripples.remove_at(idx)

		for idx in range(popups.size() - 1, -1, -1):
			var pp: Dictionary = popups[idx]
			pp["age"] = float(pp["age"]) + delta
			if float(pp["age"]) >= float(pp["max_age"]):
				popups.remove_at(idx)

	func _draw() -> void:
		var s := size
		if s.x <= 8.0 or s.y <= 8.0:
			return
		var w := s.x
		var h := s.y

		# 1. Lush 16-bit moonlit Magic Pond backdrop
		if _bg_tex != null:
			MinigamesModal._draw_cover_tex(self, _bg_tex, Rect2(Vector2.ZERO, s))
		else:
			draw_rect(Rect2(0.0, 0.0, w, h), Color(0.04, 0.16, 0.21, 1.0))

		# 2. Live animated moon-shimmer ripples & floating turquoise firefly motes
		var moon_x := w * 0.625
		var moon_y := h * 0.34
		for s_i in range(5):
			var sy := moon_y + 18.0 + float(s_i) * 11.0
			var sw := 30.0 - float(s_i) * 3.8 + sin(clock * 2.4 + float(s_i) * 1.1) * 5.0
			var sx := moon_x - sw * 0.5 + sin(clock * 1.8 + float(s_i) * 1.3) * 4.0
			draw_rect(Rect2(floorf(sx), floorf(sy), maxf(8.0, sw), 2.0), Color(0.94, 0.98, 0.86, 0.22 - float(s_i) * 0.03))

		for f_i in range(14):
			var fx := fmod(float(f_i * 73) + sin(clock * 0.7 + float(f_i)) * 22.0 + w, w)
			var fy := fmod(float(f_i * 47) + cos(clock * 0.9 + float(f_i) * 1.4) * 14.0 + h, h)
			var fa := 0.20 + 0.45 * (0.5 + 0.5 * sin(clock * 3.2 + float(f_i) * 1.9))
			draw_rect(Rect2(floorf(fx), floorf(fy), 2.0, 2.0), Color(0.54, 0.98, 0.90, fa))

		# 3. Click water ripples (double concentric rings)
		for rp in ripples:
			var age := float(rp["age"])
			var max_age := maxf(0.01, float(rp["max_age"]))
			var t := clampf(age / max_age, 0.0, 1.0)
			var rcol := Color(0.68, 0.98, 1.0, 0.80 * (1.0 - t)) if bool(rp.get("hit", false)) else Color(0.58, 0.86, 0.92, 0.50 * (1.0 - t))
			draw_arc(rp["pos"], 8.0 + t * 30.0, 0.0, TAU, 24, rcol, 2.0)
			if t > 0.16:
				draw_arc(rp["pos"], 4.0 + (t - 0.16) * 20.0, 0.0, TAU, 20, Color(rcol.r, rcol.g, rcol.b, rcol.a * 0.6), 1.2)

		# 4. Glowing fluttering 16-bit pixel-art moths!
		for m in moths:
			var sp: Dictionary = m["species"]
			var mid := str(sp.get("id", ""))
			var pos: Vector2 = m["pos"]
			var vel: Vector2 = m["vel"]
			var ph := float(m["phase"])
			var col := Color(str(sp.get("color", "#a2f6ff")))
			var flap := 0.68 + 0.32 * absf(sin(clock * 11.5 + ph))
			var glow_r := 25.0 + sin(clock * 4.5 + ph) * 3.5

			# Soft bioluminescent aura halo & shimmer
			draw_circle(pos, glow_r, Color(col.r, col.g, col.b, 0.18))
			draw_circle(pos, glow_r * 0.58, Color(col.r, col.g, col.b, 0.32))

			var m_tex: Texture2D = _moth_texs.get(mid, null)
			if m_tex != null:
				var tilt := clampf(vel.x * 0.0022, -0.22, 0.22)
				draw_set_transform(pos, tilt, Vector2(flap, 1.0))
				draw_texture_rect(m_tex, Rect2(-26.0, -21.0, 52.0, 42.0), false)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			else:
				draw_circle(pos, 10.0, col)

		# 6. Sparkle bursts
		for sp in sparkles:
			var age := float(sp["age"])
			var max_age := maxf(0.01, float(sp["max_age"]))
			var t := clampf(age / max_age, 0.0, 1.0)
			var scol: Color = sp["color"] as Color
			var p: Vector2 = sp["pos"] as Vector2
			draw_rect(Rect2(floorf(p.x - 2.0), floorf(p.y - 2.0), 4.0, 4.0), Color(scol.r, scol.g, scol.b, 1.0 - t))

		# 7. Carved walnut & antique-gold inner stage bezel
		MinigamesModal.draw_stage_inner_bezel(self, w, h)

		if _text_layer != null:
			_text_layer.queue_redraw()


class FishingTextOverlay extends Control:
	var owner_canvas: Control

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		set_anchors_preset(Control.PRESET_FULL_RECT)

	func _draw_pill(rect: Rect2, bg_col: Color, border_col: Color, text: String, font: Font, font_size: int, text_col: Color, alpha_mul: float = 1.0) -> void:
		MinigamesModal.draw_storybook_plaque(self, rect, bg_col, border_col, alpha_mul)
		var baseline_y: float = rect.position.y + rect.size.y * 0.5 + float(font_size) * 0.34
		draw_string(font, Vector2(rect.position.x + 11.0, baseline_y + 1.0), text, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x - 20.0, font_size, Color(0.05, 0.02, 0.03, 0.80 * alpha_mul))
		draw_string(font, Vector2(rect.position.x + 10.0, baseline_y), text, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x - 20.0, font_size, Color(text_col.r, text_col.g, text_col.b, text_col.a * alpha_mul))

	func _draw() -> void:
		if owner_canvas == null:
			return
		var fc := owner_canvas as FishingCanvas
		if fc == null:
			return
		var s: Vector2 = size
		if s.x <= 8.0 or s.y <= 8.0:
			return
		var bold_font: Font = PopuhovoTheme.get_bold_font()
		var body_font: Font = PopuhovoTheme.get_body_font()
		if bold_font == null:
			return
		var w: float = s.x
		var h: float = s.y

		# Friendly toast / notice pill (e.g. early pull)
		if fc.notice_timer > 0.0 and not fc.notice_text.is_empty():
			var na: float = clampf(fc.notice_timer / 0.45, 0.0, 1.0)
			var nw: float = minf(w * 0.64, 460.0)
			var nr := Rect2((w - nw) * 0.5, 16.0, nw, 38.0)
			_draw_pill(
				nr,
				Color(0.20, 0.10, 0.11, 0.90),
				Color("#d89a42"),
				fc.notice_text,
				bold_font,
				15,
				Color(1.0, 0.94, 0.82, 1.0),
				na
			)

		match fc.state:
			"idle":
				var pw: float = minf(w * 0.68, 490.0)
				var pr := Rect2((w - pw) * 0.5, h * 0.68, pw, 42.0)
				var pulse: float = 0.5 + 0.5 * sin(fc.clock * 3.2)
				_draw_pill(
					pr,
					Color(0.129, 0.078, 0.118, 0.88),
					Color("#c8973a").lerp(Color("#f0c65e"), 0.35 * pulse),
					"Нажми «Забросить» или кликни по воде!",
					bold_font,
					16,
					Color(0.99, 0.96, 0.86, 1.0)
				)
			"waiting":
				var ww: float = minf(w * 0.60, 420.0)
				var wr := Rect2((w - ww) * 0.5, 14.0, ww, 36.0)
				var dots_idx: int = int(floor(fc.clock * 2.4)) % 4
				var dots: String = "...".substr(0, dots_idx)
				var fnt: Font = body_font if body_font != null else bold_font
				_draw_pill(
					wr,
					Color(0.129, 0.078, 0.118, 0.86),
					Color("#c8973a"),
					"Поплавок на воде — ждём поклёвку%s" % dots,
					fnt,
					15,
					Color(0.96, 0.94, 0.86, 0.98)
				)
			"bite":
				var pulse_b: float = 0.5 + 0.5 * sin(fc.clock * 14.0)
				var bw: float = minf(w * 0.68, 460.0)
				var by: float = clampf(fc.bobber_pos.y - 82.0, 14.0, h * 0.36)
				var br := Rect2((w - bw) * 0.5, by, bw, 46.0)
				_draw_pill(
					br,
					Color(0.24, 0.11, 0.06, 0.93),
					Color("#e6b23a").lerp(Color("#ffe26a"), 0.5 * pulse_b),
					"★ КЛЮЁТ! Подсекай! [Space / Клик] ★",
					bold_font,
					18,
					Color(1.0, 0.95, 0.64, 1.0)
				)


class FishingCanvas extends Control:
	signal water_clicked(click_pos: Vector2)

	var clock: float = 0.0
	var spot_id: String = "pond"
	var state: String = "idle"  # "idle" | "waiting" | "bite" | "caught"
	var cast_t: float = 1.0
	var bobber_pos: Vector2 = Vector2(380.0, 160.0)
	var bobber_target: Vector2 = Vector2(380.0, 160.0)
	var wait_elapsed: float = 0.0
	var wait_duration: float = 2.4
	var bite_remaining: float = 0.0
	var bite_duration: float = FISHING_BITE_WINDOW
	var notice_text: String = ""
	var notice_timer: float = 0.0
	var fish_approach_dir: float = 1.0
	var ripples: Array[Dictionary] = []  # {pos, age, max_age, color, max_r}
	var splashes: Array[Dictionary] = []  # {pos, vel, age, max_age, color, sz}
	var _ripple_cd: float = 0.0
	var _text_layer: FishingTextOverlay

	func _init() -> void:
		clip_contents = true
		custom_minimum_size = Vector2(760.0, 286.0)
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_text_layer = FishingTextOverlay.new()
		_text_layer.owner_canvas = self
		add_child(_text_layer)

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				accept_event()
				water_clicked.emit(mb.position)

	func get_rod_anchor() -> Vector2:
		var w: float = maxf(size.x, 760.0)
		var h: float = maxf(size.y, 286.0)
		return Vector2(w * 0.16, h * 0.92)

	func get_rod_tip() -> Vector2:
		var anchor: Vector2 = get_rod_anchor()
		var tug_y: float = 0.0
		if state == "bite":
			tug_y = 6.0 + sin(clock * 26.0) * 3.5
		elif state == "waiting" and cast_t < 1.0:
			tug_y = -10.0 * sin(cast_t * PI)
		return anchor + Vector2(46.0, -52.0 + tug_y)

	func reset_idle() -> void:
		state = "idle"
		cast_t = 1.0
		wait_elapsed = 0.0
		bite_remaining = 0.0
		queue_redraw()

	func show_notice(msg: String, dur: float = 2.4) -> void:
		notice_text = msg
		notice_timer = dur
		queue_redraw()

	func start_cast(target_pos: Vector2, wait_dur: float) -> void:
		var w: float = maxf(size.x, 760.0)
		var h: float = maxf(size.y, 286.0)
		var clamped := Vector2(
			clampf(target_pos.x, w * 0.28, w * 0.76),
			clampf(target_pos.y, h * 0.38, h * 0.70)
		)
		state = "waiting"
		bobber_target = clamped
		bobber_pos = get_rod_tip()
		cast_t = 0.0
		wait_elapsed = 0.0
		wait_duration = wait_dur
		bite_remaining = 0.0
		notice_timer = 0.0
		notice_text = ""
		fish_approach_dir = -1.0 if clamped.x > w * 0.52 else 1.0
		_ripple_cd = 0.45
		queue_redraw()

	func trigger_bite() -> void:
		state = "bite"
		bite_remaining = bite_duration
		_add_ripple(bobber_target, Color(1.0, 0.92, 0.48, 0.95), 42.0, 0.72)
		_add_ripple(bobber_target, Color(0.74, 0.98, 1.0, 0.85), 28.0, 0.55)
		_spawn_splash_burst(bobber_target, 14, Color(0.84, 0.98, 1.0, 1.0), Color(1.0, 0.92, 0.52, 1.0))
		queue_redraw()

	func trigger_spook_ripple() -> void:
		_add_ripple(bobber_pos, Color(0.70, 0.92, 0.98, 0.65), 34.0, 0.65)
		_spawn_splash_burst(bobber_pos, 6, Color(0.72, 0.94, 1.0, 0.9), Color(0.96, 0.98, 1.0, 0.9))

	func trigger_catch_celebration(accent_col: Color) -> void:
		state = "caught"
		var burst_center: Vector2 = bobber_target if bobber_target.length_squared() > 1.0 else Vector2(maxf(size.x, 760.0) * 0.5, maxf(size.y, 286.0) * 0.52)
		_add_ripple(burst_center, accent_col, 56.0, 0.90)
		_add_ripple(burst_center, Color(1.0, 0.96, 0.72, 0.92), 38.0, 0.70)
		_spawn_splash_burst(burst_center, 22, accent_col, Color(1.0, 0.95, 0.62, 1.0))
		queue_redraw()

	func _add_ripple(pos: Vector2, col: Color, max_r: float = 30.0, max_age: float = 0.85) -> void:
		ripples.append({
			"pos": pos,
			"age": 0.0,
			"max_age": max_age,
			"color": col,
			"max_r": max_r,
		})

	func _spawn_splash_burst(pos: Vector2, count: int, col_a: Color, col_b: Color) -> void:
		for i in range(count):
			var ang: float = -PI * 0.88 + (PI * 0.76) * (float(i) / float(maxi(1, count - 1))) + randf_range(-0.18, 0.18)
			var spd: float = randf_range(46.0, 128.0)
			splashes.append({
				"pos": pos,
				"vel": Vector2(cos(ang) * spd, sin(ang) * spd - 26.0),
				"age": 0.0,
				"max_age": randf_range(0.45, 0.82),
				"color": col_a if (i % 2 == 0) else col_b,
				"sz": 3.0 if (i % 3 != 0) else 4.0,
			})

	func step(delta: float) -> void:
		if notice_timer > 0.0:
			notice_timer = maxf(0.0, notice_timer - delta)
			if notice_timer <= 0.0:
				notice_text = ""

		if state == "waiting":
			if cast_t < 1.0:
				cast_t = minf(1.0, cast_t + delta / FISHING_CAST_DURATION)
				var rod_tip: Vector2 = get_rod_tip()
				var lin: Vector2 = rod_tip.lerp(bobber_target, cast_t)
				lin.y -= sin(cast_t * PI) * 44.0
				bobber_pos = lin
				if cast_t >= 1.0:
					bobber_pos = bobber_target
					_add_ripple(bobber_target, Color(0.76, 0.98, 1.0, 0.86), 30.0, 0.78)
					_spawn_splash_burst(bobber_target, 6, Color(0.84, 0.98, 1.0, 0.92), Color(1.0, 1.0, 1.0, 0.88))
			else:
				bobber_pos = bobber_target + Vector2(sin(clock * 1.9) * 1.5, sin(clock * 4.4) * 2.8)
				_ripple_cd -= delta
				if _ripple_cd <= 0.0:
					_ripple_cd = 0.88
					_add_ripple(bobber_target + Vector2(0.0, 4.0), Color(0.76, 0.96, 1.0, 0.56), 28.0, 0.95)
		elif state == "bite":
			bobber_pos = bobber_target + Vector2(sin(clock * 32.0) * 2.2, 7.0 + sin(clock * 24.0) * 3.2)
			_ripple_cd -= delta
			if _ripple_cd <= 0.0:
				_ripple_cd = 0.26
				_add_ripple(bobber_target + Vector2(0.0, 4.0), Color(1.0, 0.90, 0.44, 0.86), 36.0, 0.55)
				_spawn_splash_burst(bobber_target, 4, Color(0.86, 0.98, 1.0, 0.95), Color(1.0, 0.92, 0.50, 0.95))

		for idx in range(ripples.size() - 1, -1, -1):
			var rp: Dictionary = ripples[idx]
			rp["age"] = float(rp.get("age", 0.0)) + delta
			if float(rp["age"]) >= float(rp.get("max_age", 0.8)):
				ripples.remove_at(idx)

		for idx in range(splashes.size() - 1, -1, -1):
			var sp: Dictionary = splashes[idx]
			sp["age"] = float(sp.get("age", 0.0)) + delta
			var vel: Vector2 = (sp.get("vel", Vector2.ZERO) as Vector2) + Vector2(0.0, 210.0 * delta)
			sp["vel"] = vel
			sp["pos"] = (sp.get("pos", Vector2.ZERO) as Vector2) + vel * delta
			if float(sp["age"]) >= float(sp.get("max_age", 0.6)):
				splashes.remove_at(idx)

		queue_redraw()

	func _draw_parabolic_line(p0: Vector2, p1: Vector2, sag: float, col: Color, width: float) -> void:
		var ctrl: Vector2 = (p0 + p1) * 0.5 + Vector2(0.0, sag)
		var pts := PackedVector2Array()
		var steps: int = 18
		for i in range(steps + 1):
			var t: float = float(i) / float(steps)
			var omt: float = 1.0 - t
			var pt: Vector2 = p0 * (omt * omt) + ctrl * (2.0 * omt * t) + p1 * (t * t)
			pts.append(pt)
		draw_polyline(pts, col, width, true)

	func _draw_water_ripple_ellipse(center: Vector2, rx: float, col: Color, width: float) -> void:
		var ry: float = rx * 0.36
		var pts := PackedVector2Array()
		var segs: int = 24
		for i in range(segs + 1):
			var a: float = TAU * float(i) / float(segs)
			pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
		draw_polyline(pts, col, width, true)

	func _draw() -> void:
		var s: Vector2 = size
		if s.x <= 8.0 or s.y <= 8.0:
			return
		var w: float = s.x
		var h: float = s.y

		# 1. Crisp 16-bit fishing backdrop
		var bg_tex: Texture2D = TEX_FISHING_SHORE_BG if spot_id == "shore" else TEX_FISHING_POND_BG
		MinigamesModal._draw_cover_tex(self, bg_tex, Rect2(Vector2.ZERO, s))

		# 2. Gentle shimmering water glints & cozy ambient motes
		var glint_col: Color = Color(0.82, 0.97, 1.0, 1.0) if spot_id == "shore" else Color(0.90, 0.99, 0.88, 1.0)
		for gi in range(9):
			var gx: float = w * (0.24 + float((gi * 37) % 52) * 0.01) + sin(clock * 1.3 + float(gi) * 1.4) * 6.0
			var gy: float = h * (0.36 + float((gi * 23) % 38) * 0.01)
			var gw: float = 14.0 + 10.0 * (0.5 + 0.5 * sin(clock * 2.1 + float(gi) * 1.7))
			var ga: float = 0.14 + 0.18 * (0.5 + 0.5 * sin(clock * 2.8 + float(gi) * 2.1))
			draw_rect(Rect2(floorf(gx - gw * 0.5), floorf(gy), floorf(gw), 2.0), Color(glint_col.r, glint_col.g, glint_col.b, ga))

		# Floating ambient pollen / crystal sparkles
		for mi in range(10):
			var mx: float = fmod(float(mi * 89 + 42) + sin(clock * 0.8 + float(mi)) * 18.0 + w, w)
			var my: float = h * (0.14 + float((mi * 31) % 62) * 0.01) + cos(clock * 1.1 + float(mi) * 1.3) * 6.0
			var ma: float = 0.20 + 0.45 * (0.5 + 0.5 * sin(clock * 3.4 + float(mi) * 1.9))
			var mcol: Color = Color(0.74, 0.96, 1.0, ma) if (spot_id == "shore" and mi % 2 == 0) else (Color(1.0, 0.78, 0.94, ma) if spot_id == "shore" else Color(0.96, 0.98, 0.72, ma))
			draw_rect(Rect2(floorf(mx), floorf(my), 2.0, 2.0), mcol)

		# 3. Approaching shadowy fish / water glint silhouette during late waiting phase
		if state == "waiting" and cast_t >= 1.0:
			var time_left: float = wait_duration - wait_elapsed
			if time_left <= 1.15:
				var appr: float = clampf(1.0 - (time_left / 1.15), 0.0, 1.0)
				var ease_a: float = 1.0 - pow(1.0 - appr, 2.0)
				var start_off := Vector2(fish_approach_dir * 66.0, 16.0)
				var fpos: Vector2 = bobber_target + start_off.lerp(Vector2(fish_approach_dir * 8.0, 5.0), ease_a)
				fpos.y += sin(clock * 9.0) * 2.0
				var swim_dir: float = -fish_approach_dir
				var shadow_col := Color(0.03, 0.16, 0.22, 0.48 * appr)
				# Soft fish body oval + gentle tail fin
				draw_set_transform(fpos, 0.0, Vector2(1.0, 0.52))
				draw_circle(Vector2.ZERO, 12.0, shadow_col)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				var wag: float = sin(clock * 15.0) * 3.0
				var tail := PackedVector2Array([
					fpos + Vector2(-swim_dir * 9.0, 0.0),
					fpos + Vector2(-swim_dir * 18.0, -5.0 + wag),
					fpos + Vector2(-swim_dir * 18.0, 5.0 + wag),
				])
				draw_colored_polygon(tail, shadow_col)
				draw_circle(fpos + Vector2(swim_dir * 4.0, -1.0), 3.0, Color(0.84, 0.99, 1.0, 0.35 * appr))

		# 4. Concentric water ripples
		for rp: Dictionary in ripples:
			var age: float = float(rp.get("age", 0.0))
			var max_age: float = maxf(0.01, float(rp.get("max_age", 0.8)))
			var t: float = clampf(age / max_age, 0.0, 1.0)
			var rcol: Color = rp.get("color", Color.WHITE) as Color
			var r_rad: float = 6.0 + t * float(rp.get("max_r", 30.0))
			var draw_c := Color(rcol.r, rcol.g, rcol.b, rcol.a * (1.0 - t))
			_draw_water_ripple_ellipse(rp.get("pos", Vector2.ZERO) as Vector2, r_rad, draw_c, 2.0)
			if t > 0.22:
				_draw_water_ripple_ellipse(rp.get("pos", Vector2.ZERO) as Vector2, 4.0 + (t - 0.22) * float(rp.get("max_r", 30.0)) * 0.72, Color(draw_c.r, draw_c.g, draw_c.b, draw_c.a * 0.55), 1.2)

		# 5. Parabolic fishing line & floating bobber (waiting + bite)
		var rod_anchor: Vector2 = get_rod_anchor()
		var rod_tip: Vector2 = get_rod_tip()
		if state == "waiting" or state == "bite":
			var sag: float = 34.0 if state == "waiting" else 6.0
			var line_col: Color = Color(0.95, 0.98, 1.0, 0.78) if state == "waiting" else Color(1.0, 0.94, 0.62, 0.95)
			_draw_parabolic_line(rod_tip, bobber_pos + Vector2(4.0, -8.0), sag, line_col, 1.6 if state == "waiting" else 2.2)

			if state == "bite":
				# Golden pulsing catch halo + remaining cozy window ring
				var bpulse: float = 0.5 + 0.5 * sin(clock * 16.0)
				draw_circle(bobber_pos, 32.0 + bpulse * 7.0, Color(1.0, 0.88, 0.34, 0.24 + 0.14 * bpulse))
				draw_circle(bobber_pos, 20.0 + bpulse * 3.0, Color(1.0, 0.95, 0.60, 0.36))
				var frac: float = clampf(bite_remaining / maxf(0.01, bite_duration), 0.0, 1.0)
				draw_arc(bobber_pos, 28.0, -PI * 0.5, -PI * 0.5 + TAU * frac, 32, Color(1.0, 0.92, 0.38, 0.95), 3.2)

			# Soft water shadow beneath bobber
			_draw_water_ripple_ellipse(bobber_pos + Vector2(0.0, 11.0), 11.0, Color(0.04, 0.16, 0.22, 0.35), 2.5)
			var b_sz: float = 32.0 if state == "waiting" else 34.0
			var b_rot: float = sin(clock * 3.6) * 0.10 if state == "waiting" else sin(clock * 28.0) * 0.24
			draw_set_transform(bobber_pos, b_rot, Vector2.ONE)
			draw_texture_rect(TEX_FISHING_BOBBER, Rect2(-b_sz * 0.5, -b_sz * 0.5, b_sz, b_sz), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# 6. Cozy pixel-art fishing rod resting at bottom-left railing / pier
		var rod_rot: float = -0.05 + sin(clock * 1.8) * 0.02
		if state == "bite":
			rod_rot = 0.08 + sin(clock * 24.0) * 0.07
		elif state == "waiting" and cast_t < 1.0:
			rod_rot = -0.22 * sin(cast_t * PI)
		draw_set_transform(rod_anchor, rod_rot, Vector2.ONE)
		draw_texture_rect(TEX_FISHING_ROD, Rect2(-10.0, -56.0, 62.0, 62.0), false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# 7. Splash droplets & celebratory sparkles
		for sp: Dictionary in splashes:
			var age: float = float(sp.get("age", 0.0))
			var max_age: float = maxf(0.01, float(sp.get("max_age", 0.6)))
			var t: float = clampf(age / max_age, 0.0, 1.0)
			var scol: Color = sp.get("color", Color.WHITE) as Color
			var p: Vector2 = sp.get("pos", Vector2.ZERO) as Vector2
			var sz: float = float(sp.get("sz", 3.0))
			draw_rect(Rect2(floorf(p.x - sz * 0.5), floorf(p.y - sz * 0.5), sz, sz), Color(scol.r, scol.g, scol.b, 1.0 - t))

		# 8. Carved walnut & antique-gold inner stage bezel
		MinigamesModal.draw_stage_inner_bezel(self, w, h)

		if _text_layer != null:
			_text_layer.queue_redraw()


class PuhovikTextOverlay extends Control:
	var owner_stage: Control

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		set_anchors_preset(Control.PRESET_FULL_RECT)

	func _draw_hud_pill(rect: Rect2, bg_col: Color, border_col: Color, text: String, font: Font, font_size: int, text_col: Color) -> void:
		if rect.size.x < 8.0 or rect.size.y < 8.0:
			return
		MinigamesModal.draw_storybook_plaque(self, rect, bg_col, border_col, 1.0)
		var baseline_y: float = rect.position.y + rect.size.y * 0.5 + float(font_size) * 0.34
		draw_string(font, Vector2(rect.position.x + 9.0, baseline_y + 1.0), text, HORIZONTAL_ALIGNMENT_CENTER, maxf(10.0, rect.size.x - 16.0), font_size, Color(0.05, 0.02, 0.03, 0.82))
		draw_string(font, Vector2(rect.position.x + 8.0, baseline_y), text, HORIZONTAL_ALIGNMENT_CENTER, maxf(10.0, rect.size.x - 16.0), font_size, text_col)

	func _draw() -> void:
		if owner_stage == null:
			return
		var pc := owner_stage as PuhovikStageCanvas
		if pc == null:
			return
		var s: Vector2 = size
		if s.x <= 8.0 or s.y <= 8.0:
			return
		var bold_font: Font = PopuhovoTheme.get_bold_font()
		var body_font: Font = PopuhovoTheme.get_body_font()
		if bold_font == null:
			return
		var w: float = s.x

		# Top carved walnut & antique-gold storybook HUD plaques inside the stage
		var pill_h: float = 32.0
		var side_w: float = clampf(w * 0.19, 134.0, 168.0)
		var plaque_bg := Color(0.129, 0.078, 0.118, 0.88)
		var gold_trim := Color("#c8973a")
		var left_txt: String = "Высота: %d" % pc.stack.size()
		if pc.perfect_streak >= 2:
			left_txt = "Высота: %d · ×%d" % [pc.stack.size(), pc.perfect_streak]
		_draw_hud_pill(
			Rect2(12.0, 10.0, side_w, pill_h),
			plaque_bg,
			Color("#e2b44b") if pc.perfect_streak >= 2 else gold_trim,
			left_txt,
			bold_font,
			14,
			Color(1.0, 0.95, 0.78, 1.0)
		)

		var right_txt: String = "Рекорд: %d" % maxi(pc.best_height, pc.stack.size())
		_draw_hud_pill(
			Rect2(w - side_w - 12.0, 10.0, side_w, pill_h),
			plaque_bg,
			gold_trim,
			right_txt,
			bold_font,
			14,
			Color(0.95, 0.96, 0.86, 1.0)
		)

		var center_w: float = clampf(w - side_w * 2.0 - 44.0, 220.0, 356.0)
		var center_x: float = (w - center_w) * 0.5
		var center_txt: String = "[Space / Клик] Поставить попушка!" if pc.phase != "finished" else "Пуфф! Мягкая посадка!"
		var center_col: Color = Color(1.0, 0.96, 0.84, 0.98) if pc.phase != "finished" else Color(1.0, 0.92, 0.56, 1.0)
		var center_font: Font = body_font if (body_font != null and pc.phase != "finished") else bold_font
		_draw_hud_pill(
			Rect2(center_x, 10.0, center_w, pill_h),
			plaque_bg,
			Color("#e2b44b") if pc.phase == "finished" else gold_trim,
			center_txt,
			center_font,
			14,
			center_col
		)

		# Floating landing & celebratory popups
		for pp: Dictionary in pc.popups:
			var age: float = float(pp.get("age", 0.0))
			var max_age: float = maxf(0.01, float(pp.get("max_age", 1.0)))
			var t: float = clampf(age / max_age, 0.0, 1.0)
			var p_wx: float = float(pp.get("wx", 0.0))
			var p_wy: float = float(pp.get("wy", 60.0))
			var scr: Vector2 = pc.world_to_screen(p_wx, p_wy) + Vector2(0.0, -t * 34.0)
			var txt: String = str(pp.get("text", ""))
			var col: Color = pp.get("color", Color.WHITE) as Color
			var alpha: float = 1.0 - pow(t, 1.8)
			var fsz: int = int(pp.get("size", 17))
			draw_string(bold_font, scr + Vector2(-139.0, 1.0), txt, HORIZONTAL_ALIGNMENT_CENTER, 280.0, fsz, Color(0.08, 0.04, 0.10, 0.88 * alpha))
			draw_string(bold_font, scr + Vector2(-140.0, 0.0), txt, HORIZONTAL_ALIGNMENT_CENTER, 280.0, fsz, Color(col.r, col.g, col.b, alpha))


class PuhovikStageCanvas extends Control:
	signal popushok_landed(height: int, is_perfect: bool)
	signal round_finished(height: int)
	signal stage_clicked()

	var clock: float = 0.0
	var phase: String = "swinging"  # "swinging" | "dropping" | "tumbling" | "finished"
	var stack: Array[Dictionary] = []  # {x, world_y, color_idx, squish, perfect, phase}
	var cur_color_idx: int = 0
	var cur_x: float = 0.0
	var cur_world_y: float = 162.0
	var cur_rot: float = 0.0
	var drop_vx: float = 0.0
	var drop_vy: float = 0.0
	var tumble_ang_vel: float = 0.0
	var tumble_elapsed: float = 0.0
	var swing_phase: float = 0.0
	var swing_anchor_x: float = 0.0
	var cam_y: float = 0.0
	var target_cam_y: float = 0.0
	var best_height: int = 0
	var perfect_streak: int = 0
	var cloud_release_boost: float = 0.0
	var particles: Array[Dictionary] = []  # {wx, wy, vx, vy, kind, color, age, max_age, sz}
	var popups: Array[Dictionary] = []  # {text, wx, wy, color, age, max_age, size}
	var snowflakes: Array[Dictionary] = []  # {x_norm, y_norm, spd, drift, sz, ph}
	var _active_rig: Popushok3DAnimator.TurnRig
	var _last_swing_dir: float = 1.0
	var _text_layer: PuhovikTextOverlay

	func _init() -> void:
		clip_contents = true
		custom_minimum_size = Vector2(760.0, 340.0)
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		for i in range(36):
			snowflakes.append({
				"x_norm": fmod(float(i * 37 + 11) * 0.029, 1.0),
				"y_norm": fmod(float(i * 53 + 7) * 0.031, 1.0),
				"spd": 0.045 + float(i % 5) * 0.016,
				"drift": 8.0 + float(i % 4) * 5.0,
				"sz": 2.0 if (i % 3 != 0) else 3.0,
				"ph": float(i) * 0.85,
			})
		_sync_active_rig(true)
		_text_layer = PuhovikTextOverlay.new()
		_text_layer.owner_stage = self
		add_child(_text_layer)

	func _sync_active_rig(fresh_rig: bool = false) -> void:
		var pal: Dictionary = get_current_palette()
		var sp_id: String = str(pal.get("species", "player_baby"))
		if _active_rig == null or fresh_rig:
			_active_rig = Popushok3DAnimator.TurnRig.new(sp_id, _last_swing_dir)
			_active_rig.auto_face_velocity = false
			_active_rig.spin_speed = 11.5
			_active_rig.set_facing(_last_swing_dir, 1.08, false)
		else:
			if _active_rig.species_id != sp_id:
				_active_rig.apply_species_palette(sp_id)
			_active_rig.auto_face_velocity = false

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				accept_event()
				stage_clicked.emit()

	func world_to_screen(wx: float, wy: float) -> Vector2:
		var w: float = maxf(size.x, 760.0)
		var h: float = maxf(size.y, 340.0)
		var ground_y: float = h * 0.868
		return Vector2(w * 0.5 + wx, ground_y - (wy - cam_y))

	func _get_swing_world_y() -> float:
		var n: int = stack.size()
		if n == 0:
			return 156.0
		if n == 1:
			return 164.0
		var top_y: float = float(stack[n - 1].get("world_y", 22.0))
		return maxf(176.0, top_y + 92.0)

	func reset_round(saved_best: int) -> void:
		best_height = saved_best
		stack.clear()
		particles.clear()
		popups.clear()
		phase = "swinging"
		cur_color_idx = 0
		cur_x = 0.0
		cur_rot = 0.0
		drop_vx = 0.0
		drop_vy = 0.0
		tumble_ang_vel = 0.0
		tumble_elapsed = 0.0
		swing_phase = 0.0
		swing_anchor_x = 0.0
		cam_y = 0.0
		target_cam_y = 0.0
		perfect_streak = 0
		cloud_release_boost = 0.0
		_last_swing_dir = 1.0
		cur_world_y = _get_swing_world_y()
		_sync_active_rig(true)
		queue_redraw()

	func get_current_palette() -> Dictionary:
		var idx: int = posmod(cur_color_idx, PUHOVIK_PALETTES.size())
		return PUHOVIK_PALETTES[idx]

	func trigger_drop() -> bool:
		if phase != "swinging":
			return false
		phase = "dropping"
		drop_vx = 0.0
		drop_vy = -120.0
		cur_rot = 0.0
		cloud_release_boost = 1.0
		_sync_active_rig(false)
		_active_rig.spin_remaining = 0.0
		_active_rig.set_facing(_last_swing_dir, 0.42, false)
		_active_rig.trigger_hop_squash(0.84, 1.18)
		_spawn_burst(cur_x, cur_world_y + 26.0, 5, "star", Color("#fff4c4"), Color("#ffd0e6"))
		return true

	func _add_popup(text: String, wx: float, wy: float, col: Color, fsz: int = 17, dur: float = 1.05) -> void:
		popups.append({
			"text": text,
			"wx": wx,
			"wy": wy,
			"color": col,
			"age": 0.0,
			"max_age": dur,
			"size": fsz,
		})

	func _spawn_burst(wx: float, wy: float, count: int, kind: String, col_a: Color, col_b: Color) -> void:
		for i in range(count):
			var ang: float = TAU * float(i) / float(maxi(1, count)) + randf_range(-0.25, 0.25)
			var spd: float = randf_range(42.0, 128.0)
			var pkind: String = kind
			if kind == "mixed":
				pkind = "heart" if (i % 3 == 0) else "star"
			particles.append({
				"wx": wx + randf_range(-8.0, 8.0),
				"wy": wy + randf_range(-4.0, 6.0),
				"vx": cos(ang) * spd,
				"vy": sin(ang) * spd + 38.0,
				"kind": pkind,
				"color": col_a if (i % 2 == 0) else col_b,
				"age": 0.0,
				"max_age": randf_range(0.50, 0.92),
				"sz": randf_range(3.0, 5.0),
			})

	func step(delta: float) -> void:
		clock += delta
		cam_y = lerpf(cam_y, target_cam_y, minf(1.0, delta * 5.2))
		cloud_release_boost = maxf(0.0, cloud_release_boost - delta * 2.8)

		for sn: Dictionary in snowflakes:
			var yn: float = float(sn.get("y_norm", 0.0)) + float(sn.get("spd", 0.05)) * delta
			if yn > 1.04:
				yn -= 1.08
			sn["y_norm"] = yn

		var stack_mode: String = "sing" if perfect_streak >= 3 else "idle"
		for entry: Dictionary in stack:
			var sq: float = float(entry.get("squish", 0.0))
			if sq > 0.0:
				entry["squish"] = maxf(0.0, sq - delta * 2.6)
			var s_rig_v: Variant = entry.get("rig", null)
			if s_rig_v is Popushok3DAnimator.TurnRig:
				var s_rig: Popushok3DAnimator.TurnRig = s_rig_v as Popushok3DAnimator.TurnRig
				if not s_rig.is_spinning():
					var ph: float = float(entry.get("phase", 0.0))
					var look_spd: float = float(entry.get("look_speed", 1.1))
					var look_amp: float = float(entry.get("look_amp", 0.44))
					if perfect_streak >= 3:
						look_amp = minf(0.82, look_amp + 0.28)
					var look_yaw: float = sin(clock * look_spd + ph) * look_amp
					s_rig.target_yaw = look_yaw
					s_rig.facing_sign = 1.0 if look_yaw >= 0.0 else -1.0
				s_rig.step(delta, Vector2.INF, stack_mode, 0.0)

		_sync_active_rig(false)
		var w: float = maxf(size.x, 760.0)
		var swing_amp: float = minf(w * 0.24, 184.0)
		var swing_spd: float = minf(3.30, 1.80 + float(stack.size()) * 0.135)

		if phase == "swinging":
			swing_phase += delta * swing_spd
			var prev_x: float = cur_x
			cur_x = swing_anchor_x + sin(swing_phase) * swing_amp
			var vx_est: float = (cur_x - prev_x) / maxf(0.001, delta)
			cur_rot = clampf(-vx_est * 0.00055, -0.22, 0.22)
			cur_world_y = _get_swing_world_y() + sin(clock * 4.2) * 3.0
			var move_dir: float = _last_swing_dir
			if absf(vx_est) > 4.0:
				move_dir = 1.0 if vx_est >= 0.0 else -1.0
			if move_dir * _last_swing_dir < 0.0:
				_last_swing_dir = move_dir
				_active_rig.set_facing(move_dir, 1.08, true)
			elif not _active_rig.is_spinning():
				_active_rig.facing_sign = move_dir
				_active_rig.target_yaw = move_dir * 1.08
			_active_rig.step(delta, Vector2.INF, "dangle", absf(vx_est))
		elif phase == "dropping":
			drop_vy -= 1220.0 * delta
			cur_world_y += drop_vy * delta
			_active_rig.step(delta, Vector2.INF, "fly", absf(drop_vy) * 0.25)
			var target_land_y: float = 22.0
			if not stack.is_empty():
				var top_entry: Dictionary = stack[stack.size() - 1]
				target_land_y = float(top_entry.get("world_y", 22.0)) + PUHOVIK_STACK_STEP_Y
			if cur_world_y <= target_land_y:
				_resolve_landing(target_land_y)
		elif phase == "tumbling":
			tumble_elapsed += delta
			drop_vy -= 940.0 * delta
			cur_x += drop_vx * delta
			cur_world_y += drop_vy * delta
			cur_rot += tumble_ang_vel * delta
			_active_rig.step(delta, Vector2.INF, "tumble", 125.0)
			if cur_world_y <= 18.0 or tumble_elapsed >= 0.85:
				cur_world_y = 18.0
				cur_rot = clampf(cur_rot * 0.25, -0.35, 0.35)
				phase = "finished"
				_active_rig.spin_remaining = 0.0
				_active_rig.set_facing(1.0 if drop_vx >= 0.0 else -1.0, 0.24, false)
				_active_rig.trigger_hop_squash(1.26, 0.78)
				_spawn_burst(cur_x, 20.0, 14, "fluff", Color("#d4fce2"), Color("#ffffff"))
				_add_popup("Пуфф! Мягкая посадка!", cur_x, 54.0, Color("#ffe888"), 19, 1.55)
				round_finished.emit(stack.size())
		elif phase == "finished":
			_active_rig.step(delta, Vector2.INF, "idle", 0.0)

		for idx in range(particles.size() - 1, -1, -1):
			var pt: Dictionary = particles[idx]
			var age: float = float(pt.get("age", 0.0)) + delta
			pt["age"] = age
			var vy: float = float(pt.get("vy", 0.0)) - 135.0 * delta
			pt["vy"] = vy
			pt["wx"] = float(pt.get("wx", 0.0)) + float(pt.get("vx", 0.0)) * delta
			pt["wy"] = float(pt.get("wy", 0.0)) + vy * delta
			if age >= float(pt.get("max_age", 0.7)):
				particles.remove_at(idx)

		for idx in range(popups.size() - 1, -1, -1):
			var pp: Dictionary = popups[idx]
			var age: float = float(pp.get("age", 0.0)) + delta
			pp["age"] = age
			if age >= float(pp.get("max_age", 1.0)):
				popups.remove_at(idx)

		queue_redraw()

	func _resolve_landing(target_land_y: float) -> void:
		var is_first: bool = stack.is_empty()
		var hit_ok: bool = false
		var is_perfect: bool = false
		var final_x: float = cur_x
		var miss_dir: float = 1.0

		if is_first:
			if absf(cur_x) <= PUHOVIK_MOSS_HALF_W:
				hit_ok = true
				is_perfect = absf(cur_x) <= 14.0
				if is_perfect:
					final_x = cur_x * 0.35
			else:
				miss_dir = 1.0 if cur_x >= 0.0 else -1.0
		else:
			var top_entry: Dictionary = stack[stack.size() - 1]
			var top_x: float = float(top_entry.get("x", 0.0))
			var dx: float = cur_x - top_x
			if absf(dx) <= PUHOVIK_HIT_HALF_W:
				hit_ok = true
				is_perfect = absf(dx) <= PUHOVIK_PERFECT_HALF_W
				if is_perfect:
					final_x = lerpf(cur_x, top_x, 0.65)
			else:
				miss_dir = 1.0 if dx >= 0.0 else -1.0

		if hit_ok:
			if not stack.is_empty():
				var under_entry: Dictionary = stack[stack.size() - 1]
				under_entry["squish"] = 0.68
				var under_rig_v: Variant = under_entry.get("rig", null)
				if under_rig_v is Popushok3DAnimator.TurnRig:
					(under_rig_v as Popushok3DAnimator.TurnRig).trigger_hop_squash(1.18, 0.84)

			_sync_active_rig(false)
			var landed_rig: Popushok3DAnimator.TurnRig = _active_rig
			landed_rig.auto_face_velocity = false
			landed_rig.spin_remaining = 0.0
			landed_rig.set_facing(_last_swing_dir, 0.24, false)
			if is_perfect:
				landed_rig.trigger_spin(1.0, _last_swing_dir, 11.5)
			landed_rig.trigger_hop_squash(1.26, 0.78)

			stack.append({
				"x": final_x,
				"world_y": target_land_y,
				"color_idx": cur_color_idx,
				"squish": 1.0,
				"perfect": is_perfect,
				"phase": randf() * TAU,
				"look_speed": randf_range(0.85, 1.45),
				"look_amp": randf_range(0.32, 0.56),
				"rig": landed_rig,
			})
			if is_perfect:
				perfect_streak += 1
				_spawn_burst(final_x, target_land_y + 12.0, 16, "mixed", Color("#ffe86b"), Color("#ff8ec4"))
				_add_popup("Идеально! Мух!", final_x, target_land_y + 34.0, Color("#ffe86b"), 19, 1.15)
			else:
				perfect_streak = 0
				_spawn_burst(final_x, target_land_y + 8.0, 9, "mixed", Color("#9ef8d2"), Color("#ffb8d8"))
				_add_popup("+1 Пух!", final_x, target_land_y + 30.0, Color("#ccfde4"), 16, 0.90)

			var new_height: int = stack.size()
			best_height = maxi(best_height, new_height)
			popushok_landed.emit(new_height, is_perfect)

			cur_color_idx = (cur_color_idx + 1) % PUHOVIK_PALETTES.size()
			target_cam_y = maxf(0.0, float(new_height - 3) * PUHOVIK_STACK_STEP_Y)
			swing_anchor_x = clampf(final_x * 0.55, -96.0, 96.0)
			cur_world_y = _get_swing_world_y()
			cur_rot = 0.0
			phase = "swinging"
			_last_swing_dir = 1.0 if cos(swing_phase) >= 0.0 else -1.0
			_sync_active_rig(true)
		else:
			perfect_streak = 0
			phase = "tumbling"
			drop_vx = miss_dir * 96.0
			drop_vy = 112.0
			tumble_ang_vel = miss_dir * 5.0
			tumble_elapsed = 0.0
			_sync_active_rig(false)
			_active_rig.facing_sign = miss_dir
			_active_rig.trigger_hop_squash(0.88, 1.14)
			_add_popup("Ой! Пуфф!", cur_x, target_land_y + 24.0, Color("#ffd6a8"), 17, 0.78)
			AudioSystem.play_boing()

	func _draw_pixel_star(center: Vector2, r: float, col: Color) -> void:
		var cx: float = floorf(center.x)
		var cy: float = floorf(center.y)
		var arm: float = maxf(2.0, floorf(r))
		draw_rect(Rect2(cx - 1.0, cy - arm, 2.0, maxf(2.0, arm * 2.0)), col)
		draw_rect(Rect2(cx - arm, cy - 1.0, maxf(2.0, arm * 2.0), 2.0), col)
		draw_rect(Rect2(cx - 1.0, cy - 1.0, 2.0, 2.0), Color(1.0, 1.0, 0.96, col.a))

	func _draw_pixel_heart(center: Vector2, col: Color) -> void:
		var cx: float = floorf(center.x)
		var cy: float = floorf(center.y)
		draw_rect(Rect2(cx - 3.0, cy - 2.0, 2.0, 2.0), col)
		draw_rect(Rect2(cx + 1.0, cy - 2.0, 2.0, 2.0), col)
		draw_rect(Rect2(cx - 3.0, cy - 1.0, 6.0, 2.0), col)
		draw_rect(Rect2(cx - 2.0, cy + 1.0, 4.0, 1.0), col)
		draw_rect(Rect2(cx - 1.0, cy + 2.0, 2.0, 1.0), col)

	func _draw_popushok(
		pos: Vector2,
		pal: Dictionary,
		rig: Popushok3DAnimator.TurnRig,
		anim_mode: String,
		rot: float,
		squish: float,
		happy_eyes: bool,
		excited: bool = false,
		draw_shadow: bool = false,
		draw_paws: bool = true
	) -> void:
		var base_tex: Texture2D = pal.get("idle", null) as Texture2D
		var blink_tex: Texture2D = pal.get("blink", null) as Texture2D
		var talk_tex: Texture2D = pal.get("talk", null) as Texture2D
		if base_tex == null:
			return

		var tex_sz: Vector2 = base_tex.get_size()
		var draw_h: float = float(pal.get("draw_h", 58.0))
		var scale_f: float = draw_h / maxf(1.0, tex_sz.y)
		var draw_w: float = tex_sz.x * scale_f
		var pad_b: float = float(pal.get("bottom_pad", 1.0)) * scale_f
		var center_y_off: float = 24.0 + pad_b - draw_h * 0.5

		var bounce: float = sin(squish * PI) * squish if squish > 0.0 else 0.0
		var y_drop: float = bounce * 3.5
		var draw_center := Vector2(pos.x, pos.y + center_y_off + y_drop)
		var shadow_y_off: float = 23.0 - center_y_off - y_drop

		var front_tex: Texture2D = base_tex
		if happy_eyes and not excited and blink_tex != null:
			front_tex = blink_tex

		var opts: Dictionary = {
			"draw_wings": true,
			"draw_paws": draw_paws,
			"draw_shadow": draw_shadow,
			"shadow_y_offset": shadow_y_off,
			"shadow_color": Color(0.10, 0.06, 0.14, 0.34),
			"extra_rot": rot,
			"is_talking": excited,
			"blink_tex": blink_tex,
			"talk_tex": talk_tex,
			"slices": 10,
		}
		Popushok3DAnimator.draw_popushok_3d(self, front_tex, draw_center, Vector2(draw_w, draw_h), rig, anim_mode, opts)

	func _draw_ribbon_cloud(center: Vector2, alpha_mul: float = 1.0) -> void:
		var cx: float = floorf(center.x)
		var cy: float = floorf(center.y)
		var a: float = clampf(alpha_mul, 0.0, 1.0)
		if a <= 0.01:
			return
		# Subtle feathered golden-white magic puff glow behind the delivery cloud
		draw_set_transform(Vector2(cx, cy - 3.0), 0.0, Vector2(1.22, 0.78))
		draw_circle(Vector2.ZERO, 36.0, Color(1.0, 0.96, 0.86, 0.05 * a))
		draw_circle(Vector2.ZERO, 28.0, Color(1.0, 0.97, 0.88, 0.07 * a))
		draw_circle(Vector2.ZERO, 20.0, Color(1.0, 0.99, 0.92, 0.08 * a))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# Crisp 16-bit delivery cloud with crimson-gold silk bow (96x68 aspect ratio -> 78x55 px)
		var cw: float = 78.0
		var ch: float = 55.0
		draw_texture_rect(
			TEX_PUHOVIK_CLOUD,
			Rect2(floorf(cx - cw * 0.5), floorf(cy - ch * 0.5), cw, ch),
			false,
			Color(1.0, 1.0, 1.0, a)
		)

	func _draw_extended_aurora_sky(w: float, sky_h: float) -> void:
		if sky_h <= 0.5:
			return
		# Smooth deep twilight-indigo gradient matching top edge (#25315d) of minigame_puhovik_bg.png
		var steps: int = 16
		var band_h: float = ceilf(sky_h / float(steps)) + 1.0
		var zenith_col := Color("#162042")
		var horizon_col := Color("#2a3863")
		for bi in range(steps):
			var t: float = float(bi) / float(maxi(1, steps - 1))
			var by: float = float(bi) * (sky_h / float(steps))
			var bh: float = maxf(1.0, minf(band_h, sky_h - by + 1.0))
			draw_rect(Rect2(0.0, by, w, bh), zenith_col.lerp(horizon_col, t))

		# Flowing organic emerald-violet aurora ribbons (smooth polygon curtains, zero boxy seams!)
		var segs: int = 28
		var fade_in: float = clampf(sky_h / 64.0, 0.25, 1.0)
		for layer in range(2):
			var top_pts := PackedVector2Array()
			var bot_pts := PackedVector2Array()
			var freq: float = 1.35 if layer == 0 else 1.85
			var spd: float = 0.50 if layer == 0 else -0.38
			var y_anchor: float = sky_h * (0.62 if layer == 0 else 0.44)
			var thick: float = minf(sky_h * 0.48, 44.0 if layer == 0 else 32.0)
			for i in range(segs + 1):
				var u: float = float(i) / float(segs)
				var sx: float = u * w
				var wave: float = sin(u * TAU * freq + clock * spd + float(layer) * 1.4) * minf(18.0, sky_h * 0.18)
				var ripple: float = cos(u * TAU * 2.4 - clock * 0.35) * 6.0
				var by_pt: float = clampf(y_anchor + wave + ripple, 4.0, sky_h)
				var ty_pt: float = clampf(by_pt - thick * (0.65 + 0.35 * sin(u * PI * 3.0 + clock * 0.6)), 0.0, by_pt)
				top_pts.append(Vector2(sx, ty_pt))
				bot_pts.append(Vector2(sx, by_pt))
			var poly := PackedVector2Array()
			for pt: Vector2 in top_pts:
				poly.append(pt)
			for i in range(bot_pts.size() - 1, -1, -1):
				poly.append(bot_pts[i])
			var rib_col := Color(0.26, 0.88, 0.68, 0.13 * fade_in) if layer == 0 else Color(0.56, 0.42, 0.92, 0.11 * fade_in)
			draw_colored_polygon(poly, rib_col)

		# Twinkling pixel stars scrolling smoothly with tower climb
		for si in range(32):
			var stx: float = fmod(float(si * 83 + 29), w - 24.0) + 12.0
			var sty: float = fmod(float(si * 47 + 19) + cam_y * 0.35, maxf(16.0, sky_h))
			var tw: float = 0.32 + 0.68 * (0.5 + 0.5 * sin(clock * 2.9 + float(si) * 1.35))
			var scol := Color(1.0, 0.96, 0.82, tw) if (si % 3 != 0) else Color(0.74, 0.95, 1.0, tw)
			if si % 5 == 0 and sty > 8.0 and sty < sky_h - 6.0:
				_draw_pixel_star(Vector2(stx, sty), 3.0, scol)
			else:
				draw_rect(Rect2(floorf(stx), floorf(sty), 2.0, 2.0), scol)

	func _draw() -> void:
		var s: Vector2 = size
		if s.x <= 8.0 or s.y <= 8.0:
			return
		var w: float = s.x
		var h: float = s.y

		# 1. Extended starry aurora night sky seamlessly revealed when tower climbs above height 3
		if cam_y > 0.5:
			_draw_extended_aurora_sky(w, minf(h, cam_y + 2.0))

		# 2. Pure painted 16-bit Popuhovo twilight winter meadow backdrop (locked to ground_y!)
		if cam_y < h + 4.0:
			draw_texture_rect(TEX_PUHOVIK_BG, Rect2(0.0, cam_y, w, h), false)
			# Soft bidirectional twilight mist seamlessly fusing top edge of scrolled bg into upper aurora sky
			if cam_y > 1.0:
				var seam_alpha: float = clampf(cam_y / 24.0, 0.0, 1.0)
				for fi in range(14):
					var u: float = float(fi) / 13.0
					var fy: float = cam_y - 12.0 + u * 36.0
					var bell: float = sin(u * PI)
					var fa: float = bell * bell * 0.82 * seam_alpha
					draw_rect(Rect2(0.0, fy, w, 3.5), Color(0.165, 0.220, 0.388, fa))
			# Ultra-gentle warm lantern breath over the twin painted meadow lanterns
			var lantern_pulse: float = 0.5 + 0.5 * sin(clock * 3.1)
			for lx_frac: float in [0.178, 0.818]:
				var lp := Vector2(w * lx_frac, cam_y + h * 0.842)
				if lp.y < h + 24.0:
					draw_circle(lp, 18.0 + lantern_pulse * 3.0, Color(1.0, 0.86, 0.44, 0.08 + 0.05 * lantern_pulse))

		# 3. Delicate animated twinkling star glints layered over the upper twilight sky
		for gi in range(14):
			var gx: float = fmod(float(gi * 97 + 53), w - 40.0) + 20.0
			var gy: float = fmod(float(gi * 37 + 22) + cam_y * 0.22, h * 0.42) + 14.0
			var tw: float = 0.20 + 0.62 * (0.5 + 0.5 * sin(clock * 3.4 + float(gi) * 1.7))
			var gcol := Color(1.0, 0.97, 0.84, tw) if (gi % 2 == 0) else Color(0.76, 0.96, 1.0, tw)
			if gi % 4 == 0:
				_draw_pixel_star(Vector2(gx, gy), 2.5, gcol)
			else:
				draw_rect(Rect2(floorf(gx), floorf(gy), 2.0, 2.0), gcol)

		# 4. Stacked Popushki tower (lively 3D sprites drawn bottom-to-top with cozy sway!)
		var stack_mode: String = "sing" if perfect_streak >= 3 else "idle"
		for idx in range(stack.size()):
			var entry: Dictionary = stack[idx]
			var ex: float = float(entry.get("x", 0.0))
			var ewy: float = float(entry.get("world_y", 22.0))
			var cidx: int = posmod(int(entry.get("color_idx", 0)), PUHOVIK_PALETTES.size())
			var sq: float = float(entry.get("squish", 0.0))
			var ph: float = float(entry.get("phase", 0.0))
			var sway: float = sin(clock * 2.1 + float(idx) * 0.45) * minf(float(idx) * 0.65, 5.5)
			var scr: Vector2 = world_to_screen(ex + sway, ewy)
			if scr.y > h + 56.0 or scr.y < -64.0:
				continue
			var pal: Dictionary = PUHOVIK_PALETTES[cidx]
			var s_rig_v: Variant = entry.get("rig", null)
			var s_rig: Popushok3DAnimator.TurnRig = s_rig_v as Popushok3DAnimator.TurnRig
			if s_rig == null:
				s_rig = Popushok3DAnimator.TurnRig.new(str(pal.get("species", "player_baby")), 1.0)
				s_rig.auto_face_velocity = false
				entry["rig"] = s_rig
			var happy: bool = (sq > 0.14) or (bool(entry.get("perfect", false)) and sin(clock * 2.4 + ph) > 0.62)
			var cheering: bool = perfect_streak >= 3
			_draw_popushok(scr, pal, s_rig, stack_mode, sway * 0.014, sq, happy, cheering, true, true)

		# 5. Swinging 16-bit delivery cloud + active 3D Popushok
		_sync_active_rig(false)
		var cur_pal: Dictionary = get_current_palette()
		var cur_scr: Vector2 = world_to_screen(cur_x, cur_world_y)
		if phase == "swinging":
			var cloud_pos := Vector2(cur_scr.x, cur_scr.y - 54.0)
			# Subtle golden alignment sparkle when centered for «Идеально! Мух!»
			if stack.is_empty():
				if absf(cur_x) <= 14.0:
					var base_scr: Vector2 = world_to_screen(0.0, 6.0)
					draw_circle(base_scr, 12.0, Color(1.0, 0.92, 0.48, 0.28))
					_draw_pixel_star(base_scr, 4.0, Color(1.0, 0.96, 0.68, 0.85))
			else:
				var top_e: Dictionary = stack[stack.size() - 1]
				var top_scr: Vector2 = world_to_screen(float(top_e.get("x", 0.0)), float(top_e.get("world_y", 22.0)) + 20.0)
				if absf(cur_x - float(top_e.get("x", 0.0))) <= PUHOVIK_PERFECT_HALF_W:
					draw_circle(top_scr, 12.0, Color(1.0, 0.92, 0.48, 0.30))
					_draw_pixel_star(top_scr, 4.0, Color(1.0, 0.96, 0.68, 0.88))
			# Golden-crimson silk ribbon connecting bow to swinging Popushok
			var ribbon_end := cur_scr + Vector2(0.0, -24.0 - _active_rig.hop_px)
			draw_line(cloud_pos + Vector2(0.0, 20.0), ribbon_end, Color("#a82c34"), 3.0)
			draw_line(cloud_pos + Vector2(0.0, 20.0), ribbon_end, Color("#ffd874"), 1.5)
			_draw_ribbon_cloud(cloud_pos, 1.0)
			_draw_popushok(cur_scr, cur_pal, _active_rig, "dangle", cur_rot, 0.0, false, false, false, true)
		elif phase == "dropping":
			var cloud_rise: float = (1.0 - cloud_release_boost) * 18.0
			var ghost_cloud := Vector2(cur_scr.x, world_to_screen(cur_x, _get_swing_world_y()).y - 54.0 - cloud_rise)
			_draw_ribbon_cloud(ghost_cloud, clampf(0.45 + cloud_release_boost * 0.55, 0.0, 1.0))
			_draw_popushok(cur_scr, cur_pal, _active_rig, "fly", 0.0, 0.0, false, true, false, true)
		elif phase == "tumbling" or phase == "finished":
			var end_mode: String = "tumble" if phase == "tumbling" else "idle"
			_draw_popushok(cur_scr, cur_pal, _active_rig, end_mode, cur_rot, 0.35 if phase == "finished" else 0.0, phase == "finished", phase == "tumbling", phase == "finished", true)

		# 6. Gentle falling pixel snowflakes
		for sn: Dictionary in snowflakes:
			var snx: float = float(sn.get("x_norm", 0.0)) * w + sin(clock * 1.4 + float(sn.get("ph", 0.0))) * float(sn.get("drift", 10.0))
			var sny: float = float(sn.get("y_norm", 0.0)) * h
			var snsz: float = maxf(2.0, float(sn.get("sz", 2.0)))
			draw_rect(Rect2(floorf(snx), floorf(sny), snsz, snsz), Color(0.95, 0.98, 1.0, 0.64))

		# 7. Celebratory stars, hearts & soft moss fluff particles
		for pt: Dictionary in particles:
			var age: float = float(pt.get("age", 0.0))
			var max_age: float = maxf(0.01, float(pt.get("max_age", 0.7)))
			var t: float = clampf(age / max_age, 0.0, 1.0)
			var alpha: float = 1.0 - t
			var pcol: Color = pt.get("color", Color.WHITE) as Color
			var dcol := Color(pcol.r, pcol.g, pcol.b, alpha)
			var pscr: Vector2 = world_to_screen(float(pt.get("wx", 0.0)), float(pt.get("wy", 0.0)))
			var kind: String = str(pt.get("kind", "star"))
			var psz: float = maxf(2.0, float(pt.get("sz", 4.0)))
			if kind == "heart":
				_draw_pixel_heart(pscr, dcol)
			elif kind == "fluff":
				draw_circle(pscr, psz + t * 5.0, Color(pcol.r, pcol.g, pcol.b, alpha * 0.78))
			else:
				_draw_pixel_star(pscr, psz, dcol)

		# 8. Carved walnut & antique-gold inner stage bezel
		MinigamesModal.draw_stage_inner_bezel(self, w, h)

		if _text_layer != null:
			_text_layer.queue_redraw()


var _active_mode: String = "hub"
var _clock: float = 0.0

var _mode_btns: Dictionary = {}
var _mode_containers: Dictionary = {}
var _header_title_lbl: Label
var _extra_row: HBoxContainer
var _hub_score_labels: Dictionary = {}
var _hub_catch_best_lbl: Label

# Mode A: Puhraoke
var _puh_stage: PuhraokeStageCanvas
var _puh_score_lbl: Label
var _puh_best_lbl: Label
var _puh_time_lbl: Label
var _puh_start_btn: Button
var _puh_sub_lbl: Label
var _puh_diff: int = 1
var _puh_diff_btns: Array[Button] = []
var _puh_lane_btns: Array[Button] = []
var _puh_playing: bool = false
var _puh_finished: bool = false
var _puh_time: float = 0.0
var _puh_score: int = 0
var _puh_combo: int = 0
var _puh_notes: Array[Dictionary] = []

# Mode B: School Quiz (Popushkola Special Courses + Strict Exam + Puhtestat)
var _quiz_course_id: String = "course_fluff"
var _quiz_course_btns: Dictionary = {}
var _quiz_puhtestat_pill: PanelContainer
var _quiz_progress_lbl: Label
var _quiz_score_lbl: Label
var _quiz_best_lbl: Label
var _quiz_teacher_lbl: Label
var _quiz_board_tag_lbl: Label
var _quiz_question_lbl: Label
var _quiz_diploma_banner: PanelContainer
var _quiz_diploma_title_lbl: Label
var _quiz_diploma_sub_lbl: Label
var _quiz_explain_lbl: Label
var _quiz_grade_lbl: Label
var _quiz_footer_hint_lbl: Label
var _quiz_choice_grid: GridContainer
var _quiz_teacher_portrait: AnimatedPopushokPortrait
var _quiz_choice_btns: Array[Button] = []
var _quiz_next_btn: Button
var _quiz_replay_btn: Button
var _quiz_pool: Array[Dictionary] = []
var _quiz_idx: int = 0
var _quiz_correct: int = 0
var _quiz_answered: bool = false
var _quiz_finished: bool = false
var _quiz_recorded: bool = false
var _quiz_just_earned_diploma: bool = false
var _local_puhtestat_earned: bool = false

# Mode C: Moth Catch
var _moth_pond: MothPondCanvas
var _moth_score_lbl: Label
var _moth_best_lbl: Label
var _moth_time_lbl: Label
var _moth_sub_lbl: Label
var _moth_diff: int = 0
var _moth_diff_btns: Array[Button] = []
var _moth_replay_btn: Button
var _moth_badge_items: Array[Dictionary] = []  # {id, icon, status_lbl, card}
var _moth_playing: bool = false
var _moth_finished: bool = false
var _moth_time: float = MOTH_ROUND_DURATION
var _moth_score: int = 0
var _moth_caught_count: int = 0
var _moth_spawn_cd: float = 0.0

# Mode D: Water Treasure Fishing
var _fish_canvas: FishingCanvas
var _fish_spot: String = "pond"  # "pond" | "shore"
var _fish_state: String = "idle"  # "idle" | "waiting" | "bite" | "caught"
var _fish_wait_elapsed: float = 0.0
var _fish_wait_duration: float = 2.2
var _fish_bite_remaining: float = 0.0
var _fish_pond_btn: Button
var _fish_shore_btn: Button
var _fish_count_lbl: Label
var _fish_action_btn: Button
var _fish_strip: GridContainer
var _fish_catch_card: PanelContainer
var _fish_catch_card_sb: StyleBoxFlat
var _fish_card_icon: TextureRect
var _fish_card_name: Label
var _fish_card_rarity_panel: PanelContainer
var _fish_card_rarity_sb: StyleBoxFlat
var _fish_card_rarity_lbl: Label
var _fish_card_new_panel: PanelContainer
var _fish_card_new_lbl: Label
var _fish_card_lore: Label
var _fish_card_bonus: Label

# Mode E: Multi-level Puhovik Tower Stacking
var _puhovik_stage: PuhovikStageCanvas
var _puhovik_buttons_lbl: Label
var _puhovik_next_lbl: Label
var _puhovik_action_btn: Button
var _puhovik_replay_btn: Button
var _puhovik_result_card: PanelContainer
var _puhovik_res_title_lbl: Label
var _puhovik_res_nom_lbl: Label
var _puhovik_res_stats_lbl: Label
var _puhovik_res_new_best_pill: PanelContainer
var _puhovik_res_reward_lbl: Label
var _puhovik_height: int = 0
var _puhovik_finished: bool = false
var _puhovik_finish_grace: float = 0.0
var _puhovik_last_label_idx: int = -1
var _puhovik_last_finished: bool = false
var _opening_via_api: bool = false


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	_switch_mode(MODE_ORDER[0])
	if not visibility_changed.is_connected(_on_visibility_changed):
		visibility_changed.connect(_on_visibility_changed)
	EventBus.minigame_requested.connect(_open_game)
	EventBus.water_treasure_caught.connect(func(_tid: String) -> void:
		if visible and _active_mode == "water_fishing":
			_refresh_fishing_hud()
			_refresh_fishing_strip()
	)
	if EventBus.has_signal("rainbow_buttons_changed"):
		EventBus.rainbow_buttons_changed.connect(func(_amt: int) -> void:
			if visible and _active_mode == "puhovik_stack":
				_refresh_puhovik_hud()
		)
	if EventBus.has_signal("lore_progress_changed"):
		EventBus.lore_progress_changed.connect(func() -> void:
			if visible and _active_mode == "school_quiz":
				_refresh_quiz_course_pills()
		)


func _on_visibility_changed() -> void:
	if not visible:
		return
	var target: String = _active_mode if MODE_ORDER.has(_active_mode) else MODE_ORDER[0]
	for mid: String in MODE_ORDER:
		var cont: Control = _mode_containers.get(mid, null) as Control
		if cont != null:
			cont.visible = (mid == target)
	if not _opening_via_api:
		_switch_mode(target)


func open_mode(game_id: String) -> void:
	_open_game(game_id)


func open_game(game_id: String) -> void:
	_open_game(game_id)


func _open_game(game_id: String) -> void:
	if game_id == "catch_trepuh":
		if visible:
			_close_modal()
		EventBus.catch_trepuh_requested.emit(-1)
		return
	var target: String = game_id
	if game_id == "" or game_id == "hub" or game_id == "catalog":
		target = "hub"
	elif game_id == "water_fishing" or game_id == "water_fishing_pond":
		target = "water_fishing"
		_fish_spot = "pond"
	elif game_id == "water_fishing_shore":
		target = "water_fishing"
		_fish_spot = "shore"
	elif game_id == "puhovik" or game_id == "puhovik_stack":
		target = "puhovik_stack"
	elif not MODE_ORDER.has(game_id):
		target = "hub"
	_opening_via_api = true
	_active_mode = target
	visible = true
	_opening_via_api = false
	AudioSystem.play_page_turn()
	_switch_mode(target)
	PopuhovoTheme.sync_modal_lock(get_parent())


func _close_modal() -> void:
	_puh_playing = false
	_moth_playing = false
	if _puh_stage != null:
		_puh_stage.is_playing = false
	if _moth_pond != null:
		_moth_pond.is_playing = false
	_reset_fishing_idle()
	AudioSystem.set_music_override("")
	AudioSystem.clear_ambience_override()
	visible = false
	PopuhovoTheme.sync_modal_lock(get_parent())


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("toggle_pause"):
		get_viewport().set_input_as_handled()
		_close_modal()
		return
	if _active_mode == "puhraoke" and event is InputEventKey:
		var kev := event as InputEventKey
		if kev.pressed and not kev.echo:
			var lane := _keycode_to_lane(kev.physical_keycode, kev.keycode)
			if lane >= 0:
				get_viewport().set_input_as_handled()
				_hit_puhraoke_lane(lane)
	elif _active_mode == "water_fishing" and event is InputEventKey:
		var fkev := event as InputEventKey
		if fkev.pressed and not fkev.echo:
			var is_cast_key: bool = (
				fkev.keycode == KEY_SPACE
				or fkev.physical_keycode == KEY_SPACE
				or fkev.keycode == KEY_ENTER
				or fkev.keycode == KEY_KP_ENTER
			)
			if is_cast_key:
				get_viewport().set_input_as_handled()
				_on_fishing_primary_action()
	elif _active_mode == "puhovik_stack" and event is InputEventKey:
		var pkev := event as InputEventKey
		if pkev.pressed and not pkev.echo:
			var is_drop_key: bool = (
				pkev.keycode == KEY_SPACE
				or pkev.physical_keycode == KEY_SPACE
				or pkev.keycode == KEY_ENTER
				or pkev.keycode == KEY_KP_ENTER
			)
			if is_drop_key:
				get_viewport().set_input_as_handled()
				_on_puhovik_primary_action()


func _keycode_to_lane(phys: Key, logical: Key) -> int:
	if phys == KEY_1 or phys == KEY_A or logical == KEY_1 or logical == KEY_A:
		return 0
	if phys == KEY_2 or phys == KEY_S or logical == KEY_2 or logical == KEY_S:
		return 1
	if phys == KEY_3 or phys == KEY_D or logical == KEY_3 or logical == KEY_D:
		return 2
	if phys == KEY_4 or phys == KEY_F or logical == KEY_4 or logical == KEY_F:
		return 3
	return -1


func _build_ui() -> void:
	var scrim := ColorRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.06, 0.04, 0.06, 0.60)
	add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var book := PanelContainer.new()
	book.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	book.custom_minimum_size = Vector2(972, 608)
	book.add_theme_stylebox_override("panel", PopuhovoTheme.make_journal_box(36, 30))
	center.add_child(book)

	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 10)
	book.add_child(root_vbox)

	# Header Row: Title + 5 Mode Switch Buttons + Close
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 5)
	root_vbox.add_child(hdr)

	_header_title_lbl = PopuhovoTheme.make_label("Игры Попухово", 20, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_header_title_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(_header_title_lbl)

	var hdr_sp := Control.new()
	hdr_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(hdr_sp)

	for mid: String in MODE_ORDER:
		var m_icon: Texture2D = TEX_FISHING_ROD if mid == "water_fishing" else null
		var mbtn: Button = _make_compact_btn(str(MODE_TITLES.get(mid, mid)), m_icon, 12, Vector2(66, 36), 8)
		mbtn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mbtn.pressed.connect(func() -> void: _switch_mode(mid))
		hdr.add_child(mbtn)
		_mode_btns[mid] = mbtn

	var close_btn := _make_compact_btn("✕ [Esc]", null, 12, Vector2(72, 36), 9)
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(_close_modal)
	hdr.add_child(close_btn)

	# Mode Body Stack
	var body_stack := Control.new()
	body_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(body_stack)

	var hub_box := _build_hub_panel()
	body_stack.add_child(hub_box)
	_mode_containers["hub"] = hub_box

	var puh_box := _build_puhraoke_panel()
	body_stack.add_child(puh_box)
	_mode_containers["puhraoke"] = puh_box

	var quiz_box := _build_quiz_panel()
	body_stack.add_child(quiz_box)
	_mode_containers["school_quiz"] = quiz_box

	var moth_box := _build_moth_panel()
	body_stack.add_child(moth_box)
	_mode_containers["moth_catch"] = moth_box

	var fish_box := _build_fishing_panel()
	body_stack.add_child(fish_box)
	_mode_containers["water_fishing"] = fish_box

	var puhovik_box := _build_puhovik_panel()
	body_stack.add_child(puhovik_box)
	_mode_containers["puhovik_stack"] = puhovik_box

	for mid: String in MODE_ORDER:
		var cont: Control = _mode_containers.get(mid, null) as Control
		if cont != null:
			cont.visible = (mid == MODE_ORDER[0])

	# Bottom quick-launch strip for canonical adventure mini-events (shown on embedded game tabs)
	var extra_row := HBoxContainer.new()
	extra_row.add_theme_constant_override("separation", 5)
	extra_row.alignment = BoxContainer.ALIGNMENT_CENTER
	root_vbox.add_child(extra_row)
	_extra_row = extra_row

	var catch_btn := _make_compact_btn("★ Поймай трепуха!", null, 11, Vector2(138, 30), 8)
	catch_btn.tooltip_text = "Мирная ловля проказников-трепухов в 3 уровнях сложности (с корзинкой Суетуна и трепухокосами!)"
	catch_btn.pressed.connect(func() -> void:
		_close_modal()
		EventBus.catch_trepuh_requested.emit(-1)
	)
	extra_row.add_child(catch_btn)

	var belyash_btn := _make_compact_btn("★ Беляши", null, 11, Vector2(88, 30), 7)
	belyash_btn.tooltip_text = "Донеси горячую корзинку беляшей до площади, не поддавшись соблазну!"
	belyash_btn.pressed.connect(func() -> void:
		_close_modal()
		EventBus.belyash_minigame_requested.emit()
	)
	extra_row.add_child(belyash_btn)

	var wash_btn := _make_compact_btn("★ Отмой трепуха!", null, 11, Vector2(130, 30), 7)
	wash_btn.tooltip_text = "Поймай чумазого проказника, намыль пенкой, вычеши гребнем, высуши и угости пирогом!"
	wash_btn.pressed.connect(func() -> void:
		_close_modal()
		EventBus.wash_trepuh_requested.emit()
	)
	extra_row.add_child(wash_btn)

	var dark_btn := _make_compact_btn("★ Тёмная сторона", null, 11, Vector2(130, 30), 7)
	dark_btn.tooltip_text = "Шуточная глава глазами вредного трепуха: стащи ягодки и увернись от мыльных пузырей!"
	dark_btn.pressed.connect(func() -> void:
		_close_modal()
		EventBus.dark_side_trepuh_requested.emit()
	)
	extra_row.add_child(dark_btn)

	var pea_btn := _make_compact_btn("★ Горох-переполох", null, 11, Vector2(136, 30), 7)
	pea_btn.tooltip_text = "Успокой 5 расшумевшихся малышей на площади до прихода Хозяина Болот!"
	pea_btn.pressed.connect(func() -> void:
		_close_modal()
		EventBus.pea_chaos_requested.emit()
	)
	extra_row.add_child(pea_btn)

	var orch_btn := _make_compact_btn("♪ Оркестр", null, 11, Vector2(88, 30), 7)
	orch_btn.tooltip_text = "Музыкальная полянка и хор из 5 попушков"
	orch_btn.pressed.connect(func() -> void:
		_close_modal()
		EventBus.orchestra_requested.emit()
	)
	extra_row.add_child(orch_btn)


func _make_compact_btn(text: String, icon_tex: Texture2D = null, font_size: int = 14, min_size: Vector2 = Vector2(106, 40), pad_x: int = 14) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = min_size
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color(0.08, 0.03, 0.01, 1.0))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_disabled_color", Color(0.32, 0.22, 0.14, 0.85))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.86, 0.45))
	btn.add_theme_constant_override("outline_size", 1)
	btn.add_theme_constant_override("h_separation", 5)
	btn.add_theme_stylebox_override("normal", PopuhovoTheme.make_button_style("ui_btn_compact_normal.png", pad_x, 8, true))
	btn.add_theme_stylebox_override("hover", PopuhovoTheme.make_button_style("ui_btn_compact_hover.png", pad_x, 8, true))
	var p_st := PopuhovoTheme.make_button_style("ui_btn_compact_pressed.png", pad_x, 8, true)
	p_st.content_margin_top += 1
	p_st.content_margin_bottom = maxf(8.0, p_st.content_margin_bottom - 1.0)
	btn.add_theme_stylebox_override("pressed", p_st)
	btn.add_theme_stylebox_override("disabled", PopuhovoTheme.make_button_style("ui_btn_compact_disabled.png", pad_x, 8, true))
	if icon_tex != null:
		btn.icon = icon_tex
		btn.expand_icon = false
		btn.add_theme_constant_override("icon_max_width", 18)
	btn.pressed.connect(func() -> void: AudioSystem.play_ui_click())
	return btn


func _switch_mode(mode_id: String) -> void:
	var target: String = mode_id if MODE_ORDER.has(mode_id) else "hub"
	# Pause active timers when leaving a tab
	if _active_mode != target:
		_puh_playing = false
		_moth_playing = false
		if _puh_stage != null:
			_puh_stage.is_playing = false
		if _moth_pond != null:
			_moth_pond.is_playing = false
		_reset_fishing_idle()

	_active_mode = target
	for mid: String in MODE_ORDER:
		var cont: Control = _mode_containers.get(mid, null) as Control
		if cont != null:
			cont.visible = (mid == _active_mode)
		var btn: Button = _mode_btns.get(mid, null) as Button
		if btn != null:
			btn.modulate = Color(1.0, 0.96, 0.78, 1.0) if mid == _active_mode else Color(0.88, 0.84, 0.80, 0.90)
	if _extra_row != null:
		_extra_row.visible = (_active_mode != "hub")

	match _active_mode:
		"hub":
			_header_title_lbl.text = "Каталог игр Попухово"
			AudioSystem.set_music_override("")
			AudioSystem.clear_ambience_override()
			_refresh_hub_cards()
		"puhraoke":
			_header_title_lbl.text = "Театр «Пухраоке»"
			AudioSystem.set_music_override("")
			AudioSystem.clear_ambience_override()
			_reset_puhraoke_idle()
		"school_quiz":
			_header_title_lbl.text = "Попушкола"
			AudioSystem.set_music_override("")
			AudioSystem.clear_ambience_override()
			_start_quiz_round()
		"moth_catch":
			_header_title_lbl.text = "Волшебный пруд"
			AudioSystem.set_music_override("berry_rain_minigame")
			AudioSystem.set_ambience_override("watermill_brook")
			_start_moth_round()
		"water_fishing":
			_header_title_lbl.text = "Угощение у пруда и жемчуг"
			AudioSystem.set_music_override("")
			AudioSystem.set_ambience_override("watermill_brook")
			_set_fishing_spot(_fish_spot)
		"puhovik_stack":
			_header_title_lbl.text = "Попуховик"
			AudioSystem.set_music_override("song_07")
			AudioSystem.clear_ambience_override()
			_start_puhovik_round()


# ==============================================================================
# MODE 0: ORGANIZED MINIGAMES CATALOG (BY DIFFICULTY TIERS & RELEVANCE)
# ==============================================================================

func _build_hub_panel() -> VBoxContainer:
	var outer := VBoxContainer.new()
	outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	outer.add_theme_constant_override("separation", 8)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)

	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	scroll.add_child(content)

	# Featured Spotlight: "Поймай трепуха!" (new flagship game with 3 instant difficulty modes)
	var spot_card := PanelContainer.new()
	spot_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var spot_sb := StyleBoxFlat.new()
	spot_sb.bg_color = Color(0.24, 0.14, 0.08, 0.96)
	spot_sb.border_color = Color("#e3ae46")
	spot_sb.set_border_width_all(2)
	spot_sb.set_corner_radius_all(10)
	spot_sb.content_margin_left = 14
	spot_sb.content_margin_right = 14
	spot_sb.content_margin_top = 10
	spot_sb.content_margin_bottom = 10
	spot_card.add_theme_stylebox_override("panel", spot_sb)
	content.add_child(spot_card)

	var spot_row := HBoxContainer.new()
	spot_row.add_theme_constant_override("separation", 12)
	spot_card.add_child(spot_row)

	var tr_portrait := TextureRect.new()
	tr_portrait.custom_minimum_size = Vector2(58, 58)
	tr_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if ResourceLoader.exists("res://assets/original/ui/portrait_bramble_trepuh.png"):
		tr_portrait.texture = load("res://assets/original/ui/portrait_bramble_trepuh.png")
	spot_row.add_child(tr_portrait)

	var spot_text := VBoxContainer.new()
	spot_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spot_text.add_theme_constant_override("separation", 3)
	spot_row.add_child(spot_text)

	var spot_hdr := HBoxContainer.new()
	spot_hdr.add_theme_constant_override("separation", 8)
	spot_text.add_child(spot_hdr)

	var spot_title := PopuhovoTheme.make_label("★ НОВАЯ ИГРА · Поймай трепуха!", 17, Color("#ffe38a"), HORIZONTAL_ALIGNMENT_LEFT, true)
	spot_hdr.add_child(spot_title)

	_hub_catch_best_lbl = PopuhovoTheme.make_label("Рекорд: 0", 12, Color("#b8f5c8"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_hub_catch_best_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spot_hdr.add_child(_hub_catch_best_lbl)

	var spot_desc := PopuhovoTheme.make_label(
		"Лови колючих проказников мягким сачком, приманивай корзинкой Суетуна [Space] и берегись хитрого «Трепухокоса»! Помогает в патруле и подготовке Пухстеваля (Глава III).",
		12, Color("#f7ebd2"), HORIZONTAL_ALIGNMENT_LEFT
	)
	spot_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	spot_text.add_child(spot_desc)

	var spot_btns := HBoxContainer.new()
	spot_btns.add_theme_constant_override("separation", 6)
	spot_text.add_child(spot_btns)

	for spec in [
		["★ Лёгкий · Полянка", 0, Color(0.84, 0.99, 0.86, 1.0)],
		["★★ Средний · Чаща", 1, Color(1.0, 0.94, 0.78, 1.0)],
		["★★★ Сложный · Патруль", 2, Color(1.0, 0.84, 0.84, 1.0)],
	]:
		var diff_idx: int = int(spec[1])
		var dbtn := _make_compact_btn(str(spec[0]), null, 12, Vector2(150, 32), 10)
		dbtn.modulate = spec[2]
		dbtn.pressed.connect(func() -> void:
			_close_modal()
			EventBus.catch_trepuh_requested.emit(diff_idx)
		)
		spot_btns.add_child(dbtn)

	# 3 Organized Difficulty Tiers
	var tiers: Array[Dictionary] = [
		{
			"header": "★ Лёгкие — Уют, отдых и первые открытия",
			"accent": Color("#3a8a52"),
			"bg": Color(0.93, 0.98, 0.94, 0.96),
			"games": [
				{
					"id": "moth_catch",
					"title": "Волшебный пруд (Мотыльки)",
					"badge": "★–★★★",
					"where": "Волшебный пруд · Актуально с Главы I · 3 уровня сложности",
					"desc": "Лови 6 видов светящихся ночных мотыльков над кувшинками в спокойном или стремительном темпе.",
					"action": func() -> void: _switch_mode("moth_catch"),
				},
				{
					"id": "water_fishing",
					"title": "Угощение у пруда и жемчуг",
					"badge": "★ Лёгкий",
					"where": "Пруд и Хрустальный берег · Редкие сокровища для Зала Чудес",
					"desc": "Опускай в воду сладкую ягодку на ленточке: угощай рыбок, отпускай их играть и собирай жемчужинки с ракушками!",
					"action": func() -> void: _switch_mode("water_fishing"),
				},
				{
					"id": "school_quiz",
					"title": "Попушкола · Курсы и Пухтестат",
					"badge": "★–★★",
					"where": "Школа Попухово · Знания мира и диплом Пухтестат",
					"desc": "Три добрых курса от учителей и строгий выпускной экзамен на оценку «Мух!».",
					"action": func() -> void: _switch_mode("school_quiz"),
				},
				{
					"id": "orchestra",
					"title": "Оркестр Попухово",
					"badge": "★ Лёгкий",
					"where": "Музыкальная полянка · Засчитывается в репетицию Пухстеваля",
					"desc": "Собери хор из 5 попушков, нажимай партии и сыграй тёплый деревенский концерт.",
					"action": func() -> void:
						_close_modal()
						EventBus.orchestra_requested.emit(),
				},
			],
		},
		{
			"header": "★★ Средние — Ловкость, ритм и забота о деревне",
			"accent": Color("#c87d28"),
			"bg": Color(0.99, 0.96, 0.90, 0.96),
			"games": [
				{
					"id": "catch_trepuh",
					"title": "Поймай трепуха! · Терновая чаща",
					"badge": "★ / ★★ / ★★★",
					"where": "Тропа у деревни и Терновая чаща · Помогает к Пухстевалю",
					"desc": "Следи за шелестом кустов, лови бегущих проказников и обходи пушистых друзей и Трепухокосы.",
					"action": func() -> void:
						_close_modal()
						EventBus.catch_trepuh_requested.emit(1),
				},
				{
					"id": "puhraoke",
					"title": "Театр «Пухраоке»",
					"badge": "★ / ★★ / ★★★",
					"where": "Сцена деревни · Репетиция Пухстеваля · 3 темпа",
					"desc": "Попадай в ритм нот клавишами 1–4 или A/S/D/F под овации зрителей на сцене.",
					"action": func() -> void: _switch_mode("puhraoke"),
				},
				{
					"id": "wash_trepuh",
					"title": "Отмой трепуха!",
					"badge": "★★ Средний",
					"where": "Купели и Горячие источники · Спасение колючих бедняжек",
					"desc": "Поймай чумазого проказника, намыль пушистой пенкой, вычеши гребнем и угости пирогом.",
					"action": func() -> void:
						_close_modal()
						EventBus.wash_trepuh_requested.emit(),
				},
				{
					"id": "puhovik_stack",
					"title": "Башня «Попуховик»",
					"badge": "★★ Средний",
					"where": "Площадь и Снежные пики · Награда: Радужные пуговки",
					"desc": "Выстрой самую высокую живую башенку из пушистых друзей, точно рассчитывая момент спуска.",
					"action": func() -> void: _switch_mode("puhovik_stack"),
				},
				{
					"id": "belyash",
					"title": "Горячие беляши",
					"badge": "★★ Средний",
					"where": "От Пекарни до площади · Проверка выдержки",
					"desc": "Донеси ароматную корзинку беляшей до друзей, не поддавшись сладкому соблазну съесть всё по пути!",
					"action": func() -> void:
						_close_modal()
						EventBus.belyash_minigame_requested.emit(),
				},
			],
		},
		{
			"header": "★★★ Сложные — Испытания Короны и настоящий азарт",
			"accent": Color("#a83848"),
			"bg": Color(0.99, 0.93, 0.93, 0.96),
			"games": [
				{
					"id": "catch_trepuh_hard",
					"title": "Поймай трепуха! · Ночной патруль",
					"badge": "★★★ Сложный",
					"where": "Ночная чаща · Два бегущих трепуха и Король Лабиринта",
					"desc": "Быстрые пробежки, хитрые ловушки-Трепухокосы и максимальные награды для опытных стражей.",
					"action": func() -> void:
						_close_modal()
						EventBus.catch_trepuh_requested.emit(2),
				},
				{
					"id": "pea_chaos",
					"title": "Гороховый переполох",
					"badge": "★★★ Сложный",
					"where": "Площадь Попухово · Быстрая реакция и порядок",
					"desc": "Успей успокоить 5 расшумевшихся малышей горошком и лаской до прихода Хозяина Болот!",
					"action": func() -> void:
						_close_modal()
						EventBus.pea_chaos_requested.emit(),
				},
				{
					"id": "dark_side_trepuh",
					"title": "На тёмной стороне!",
					"badge": "★★★ Сложный",
					"where": "Шуточная глава · Аркадное уклонение глазами трепуха",
					"desc": "Побудь вредным колючкой: стащи побольше ягодок и увернись от мыльных пузырей Чистюшка!",
					"action": func() -> void:
						_close_modal()
						EventBus.dark_side_trepuh_requested.emit(),
				},
				{
					"id": "morning_fair",
					"title": "Утренняя пух-ярмарка",
					"badge": "★★★ Сложный",
					"where": "У Пекарни Гнездюха · 45 секунд живой очереди",
					"desc": "Успевай подавать гостям любимую выпечку, собирай комбо чаевых и зарабатывай пуговки!",
					"action": func() -> void:
						_close_modal()
						EventBus.morning_fair_requested.emit(),
				},
			],
		},
	]

	_hub_score_labels.clear()
	for tier: Dictionary in tiers:
		var t_lbl := PopuhovoTheme.make_label(str(tier["header"]), 15, tier["accent"], HORIZONTAL_ALIGNMENT_LEFT, true)
		content.add_child(t_lbl)

		var grid := GridContainer.new()
		grid.columns = 2
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 8)
		content.add_child(grid)

		for g: Dictionary in tier["games"]:
			var card := PanelContainer.new()
			card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var c_sb := StyleBoxFlat.new()
			c_sb.bg_color = tier["bg"]
			c_sb.border_color = tier["accent"]
			c_sb.set_border_width_all(2)
			c_sb.set_corner_radius_all(8)
			c_sb.content_margin_left = 10
			c_sb.content_margin_right = 10
			c_sb.content_margin_top = 8
			c_sb.content_margin_bottom = 8
			card.add_theme_stylebox_override("panel", c_sb)
			grid.add_child(card)

			var cv := VBoxContainer.new()
			cv.add_theme_constant_override("separation", 4)
			card.add_child(cv)

			var top_r := HBoxContainer.new()
			top_r.add_theme_constant_override("separation", 6)
			cv.add_child(top_r)

			var g_title := PopuhovoTheme.make_label(str(g["title"]), 14, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
			g_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			g_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			top_r.add_child(g_title)

			var badge_lbl := PopuhovoTheme.make_label(str(g["badge"]), 11, tier["accent"], HORIZONTAL_ALIGNMENT_RIGHT, false, true)
			top_r.add_child(badge_lbl)

			var where_lbl := PopuhovoTheme.make_label(str(g["where"]), 11, Color("#6e4d2e"), HORIZONTAL_ALIGNMENT_LEFT)
			where_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			cv.add_child(where_lbl)

			var desc_lbl := PopuhovoTheme.make_label(str(g["desc"]), 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
			desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			desc_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
			cv.add_child(desc_lbl)

			var foot_r := HBoxContainer.new()
			foot_r.add_theme_constant_override("separation", 8)
			cv.add_child(foot_r)

			var sc_lbl := PopuhovoTheme.make_label("", 11, Color("#2f6840"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
			sc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			foot_r.add_child(sc_lbl)
			_hub_score_labels[str(g["id"])] = sc_lbl

			var play_btn := _make_compact_btn("▶ Играть", null, 11, Vector2(92, 28), 10)
			var act: Callable = g["action"]
			play_btn.pressed.connect(act)
			foot_r.add_child(play_btn)

	_refresh_hub_cards()
	return outer


func _refresh_hub_cards() -> void:
	var scores: Dictionary = FluffSystem.minigame_best_scores
	var catch_best: int = int(scores.get("catch_trepuh", 0))
	var catch_easy: int = int(scores.get("catch_trepuh_easy", 0))
	var catch_norm: int = int(scores.get("catch_trepuh_normal", 0))
	var catch_hard: int = int(scores.get("catch_trepuh_hard", 0))
	if _hub_catch_best_lbl != null:
		_hub_catch_best_lbl.text = "Лучший счёт: %d  (★ %d · ★★ %d · ★★★ %d)" % [catch_best, catch_easy, catch_norm, catch_hard]

	var status_map: Dictionary = {
		"moth_catch": "Рекорд: %d · Поймано видов: %d/6" % [int(scores.get("moth_catch", 0)), FluffSystem.caught_moths.size()],
		"water_fishing": "Сокровищ найдено: %d / %d" % [FluffSystem.caught_water_treasures.size(), FluffSystem.WATER_TREASURES.size()],
		"school_quiz": "Пухтестат получен ✦" if _is_puhtestat_earned() else "Лучший билет: %d / 5" % int(scores.get("school_quiz", 0)),
		"orchestra": "Концертов сыграно: %d" % FluffSystem.orchestra_performances,
		"catch_trepuh": "Рекорд (Чаща): %d · Общий: %d" % [catch_norm, catch_best],
		"puhraoke": "Рекорд Пухраоке: %d" % int(scores.get("puhraoke", 0)),
		"wash_trepuh": "Рекорд купания: %d" % int(scores.get("wash_trepuh", 0)),
		"puhovik_stack": "Высота башни: %d пух." % int(scores.get("puhovik_stack", 0)),
		"belyash": "Сыграй у Пекарни или прямо отсюда",
		"catch_trepuh_hard": "Рекорд (Ночной патруль): %d" % catch_hard,
		"pea_chaos": "Успокой 5 малышей на площади",
		"dark_side_trepuh": "Рекорд проказника: %d" % int(scores.get("dark_side_trepuh", 0)),
		"morning_fair": "45с очереди у Пекарни Гнездюха",
	}
	for gid: String in status_map.keys():
		var lbl: Label = _hub_score_labels.get(gid, null) as Label
		if lbl != null:
			lbl.text = str(status_map[gid])


# ==============================================================================
# MODE A: PUHRAOKE RHYTHM STAGE
# ==============================================================================

func _build_puhraoke_panel() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.add_theme_constant_override("separation", 8)

	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 10)
	box.add_child(top_bar)

	_puh_sub_lbl = PopuhovoTheme.make_label("Ритм-сцена: нажимайте 1–4, A/S/D/F или кнопки в такт нотам!", 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_puh_sub_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_puh_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	top_bar.add_child(_puh_sub_lbl)

	_puh_score_lbl = PopuhovoTheme.make_label("Счёт: 0", 15, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	top_bar.add_child(_puh_score_lbl)

	_puh_best_lbl = PopuhovoTheme.make_label("Рекорд: 0", 15, Color("8a5a2b"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	top_bar.add_child(_puh_best_lbl)

	_puh_time_lbl = PopuhovoTheme.make_label("18.0с", 15, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_puh_time_lbl.custom_minimum_size = Vector2(56, 0)
	top_bar.add_child(_puh_time_lbl)

	_puh_start_btn = PopuhovoTheme.make_button("▶ Старт", "", 14, Vector2(154, 38), 24)
	_puh_start_btn.pressed.connect(_start_puhraoke_round)
	top_bar.add_child(_puh_start_btn)

	# Difficulty tier bar (★ Лёгкий / ★★ Средний / ★★★ Сложный)
	var diff_bar := HBoxContainer.new()
	diff_bar.add_theme_constant_override("separation", 6)
	box.add_child(diff_bar)
	diff_bar.add_child(PopuhovoTheme.make_label("Сложность:", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true))
	_puh_diff_btns.clear()
	for di in range(PUHRAOKE_DIFFS.size()):
		var diff_i := di
		var dcfg: Dictionary = PUHRAOKE_DIFFS[di]
		var dbtn := _make_compact_btn(str(dcfg["label"]), null, 11, Vector2(114, 28), 9)
		dbtn.tooltip_text = str(dcfg["hint"])
		dbtn.pressed.connect(func() -> void: _set_puhraoke_diff(diff_i))
		diff_bar.add_child(dbtn)
		_puh_diff_btns.append(dbtn)
	_sync_puhraoke_diff_ui()

	var stage_frame := PanelContainer.new()
	stage_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stage_frame.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(8, 8))
	box.add_child(stage_frame)

	_puh_stage = PuhraokeStageCanvas.new()
	_puh_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage_frame.add_child(_puh_stage)

	var lane_bar := HBoxContainer.new()
	lane_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lane_bar.add_theme_constant_override("separation", 10)
	box.add_child(lane_bar)

	_puh_lane_btns.clear()
	for i in range(4):
		var lane_idx := i
		var lbtn := PopuhovoTheme.make_button(LANE_LABELS[i], "", 15, Vector2(160, 42), 24)
		lbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbtn.modulate = LANE_COLORS[i].lerp(Color.WHITE, 0.45)
		lbtn.pressed.connect(func() -> void: _hit_puhraoke_lane(lane_idx))
		lane_bar.add_child(lbtn)
		_puh_lane_btns.append(lbtn)

	return box


func _get_puhraoke_cfg() -> Dictionary:
	return PUHRAOKE_DIFFS[clampi(_puh_diff, 0, PUHRAOKE_DIFFS.size() - 1)]


func _set_puhraoke_diff(idx: int) -> void:
	_puh_diff = clampi(idx, 0, PUHRAOKE_DIFFS.size() - 1)
	_sync_puhraoke_diff_ui()
	if _puh_playing:
		_start_puhraoke_round()
	else:
		_reset_puhraoke_idle()


func _sync_puhraoke_diff_ui() -> void:
	var cfg: Dictionary = _get_puhraoke_cfg()
	for i in range(_puh_diff_btns.size()):
		_puh_diff_btns[i].modulate = Color(1.0, 0.94, 0.72, 1.0) if i == _puh_diff else Color(0.84, 0.80, 0.76, 0.85)
	if _puh_sub_lbl != null:
		_puh_sub_lbl.text = "%s · 1–4 / A/S/D/F" % str(cfg["hint"])
	if _puh_stage != null:
		_puh_stage.travel_sec = float(cfg["travel_sec"])
		_puh_stage.miss_past = float(cfg["miss_past"])


func _reset_puhraoke_idle() -> void:
	_puh_playing = false
	_puh_finished = false
	_puh_time = 0.0
	_puh_score = 0
	_puh_combo = 0
	_puh_notes.clear()
	_sync_puhraoke_diff_ui()
	if _puh_stage != null:
		_puh_stage.is_playing = false
		_puh_stage.is_finished = false
		_puh_stage.round_time = 0.0
		_puh_stage.score = 0
		_puh_stage.combo = 0
		_puh_stage.notes = _puh_notes
		_puh_stage.feedbacks.clear()
		_puh_stage.clear_audience_twirls()
		_puh_stage.queue_redraw()
	if _puh_start_btn != null:
		_puh_start_btn.text = "▶ Старт"
	_refresh_puhraoke_hud()


func _start_puhraoke_round() -> void:
	_puh_playing = true
	_puh_finished = false
	_puh_time = 0.0
	_puh_score = 0
	_puh_combo = 0
	_sync_puhraoke_diff_ui()
	_puh_notes = _generate_puhraoke_chart()
	if _puh_stage != null:
		_puh_stage.is_playing = true
		_puh_stage.is_finished = false
		_puh_stage.round_time = 0.0
		_puh_stage.score = 0
		_puh_stage.combo = 0
		_puh_stage.notes = _puh_notes
		_puh_stage.feedbacks.clear()
		_puh_stage.cheer_energy = 0.4
		_puh_stage.trigger_audience_dance_twirl(0.06, 1.0)
		_puh_stage.queue_redraw()
	if _puh_start_btn != null:
		_puh_start_btn.text = "✦ Заново"
	AudioSystem.set_music_override("puhraoke_stage")
	AudioSystem.play_chirp("player_baby")
	_refresh_puhraoke_hud()


func _generate_puhraoke_chart() -> Array[Dictionary]:
	var pattern: Array[int] = []
	var offsets: Array[float] = []
	if _puh_diff == 0:
		# Easy: 14 relaxed evenly spaced notes
		pattern = [0, 1, 2, 3, 2, 1, 0, 2, 3, 1, 0, 2, 3, 1]
		offsets = [
			1.30, 2.45, 3.60, 4.75, 5.90, 7.05, 8.20,
			9.35, 10.50, 11.65, 12.80, 13.95, 15.10, 16.25,
		]
	elif _puh_diff == 2:
		# Hard: 28 lively concert notes
		pattern = [
			0, 1, 2, 3, 2, 1, 0, 2, 1, 3, 2, 0, 3, 1,
			0, 2, 3, 1, 2, 0, 1, 3, 2, 1, 0, 3, 2, 1,
		]
		offsets = [
			1.00, 1.55, 2.10, 2.65, 3.20, 3.75, 4.30,
			4.85, 5.45, 6.00, 6.55, 7.10, 7.65, 8.20,
			8.75, 9.35, 9.90, 10.45, 11.00, 11.55, 12.10,
			12.65, 13.25, 13.80, 14.35, 14.90, 15.50, 16.30,
		]
	else:
		# Normal: 20 scheduled notes across 1.15s .. 16.30s
		pattern = [0, 1, 2, 3, 2, 1, 0, 2, 1, 3, 0, 2, 1, 3, 2, 0, 1, 2, 3, 1]
		offsets = [
			1.15, 1.95, 2.75, 3.55, 4.35,
			5.15, 5.95, 6.70, 7.50, 8.25,
			9.05, 9.80, 10.60, 11.35, 12.15,
			12.90, 13.70, 14.55, 15.40, 16.30,
		]
	var out: Array[Dictionary] = []
	for i in range(mini(pattern.size(), offsets.size())):
		out.append({
			"lane": pattern[i],
			"hit_time": offsets[i],
			"state": "pending",
		})
	return out


func _hit_puhraoke_lane(lane: int) -> void:
	if lane < 0 or lane > 3:
		return
	if _puh_stage != null:
		_puh_stage.lane_flash[lane] = 1.0
		_puh_stage.queue_redraw()

	if AudioSystem.has_method("_push_tone"):
		AudioSystem._push_tone(LANE_FREQS[lane], LANE_FREQS[lane] * 1.03, 0.12, 0.18, "sine")

	if not _puh_playing:
		return

	# Find earliest pending note in this lane within hit window
	var pcfg: Dictionary = _get_puhraoke_cfg()
	var good_win: float = float(pcfg["good_win"])
	var perfect_win: float = float(pcfg["perfect_win"])
	var best_idx := -1
	var best_dt := 999.0
	for i in range(_puh_notes.size()):
		var n: Dictionary = _puh_notes[i]
		if int(n["lane"]) != lane or str(n["state"]) != "pending":
			continue
		var dt := absf(float(n["hit_time"]) - _puh_time)
		if dt <= good_win and dt < best_dt:
			best_dt = dt
			best_idx = i

	if best_idx >= 0:
		_puh_notes[best_idx]["state"] = "hit"
		if best_dt <= perfect_win:
			_puh_score += 2
			_puh_combo += 1
			AudioSystem.play_rhythm_combo()
			if _puh_stage != null:
				_puh_stage.add_feedback("Идеально!", lane, Color("#ffe86b"))
				_puh_stage.cheer_energy = minf(1.0, _puh_stage.cheer_energy + 0.45)
				_puh_stage.trigger_audience_hit_react(lane, true)
		else:
			_puh_score += 1
			_puh_combo += 1
			if _puh_combo >= 3:
				AudioSystem.play_rhythm_combo()
			if _puh_stage != null:
				_puh_stage.add_feedback("Отлично!", lane, Color("#7ef7c8"))
				_puh_stage.cheer_energy = minf(1.0, _puh_stage.cheer_energy + 0.25)
				_puh_stage.trigger_audience_hit_react(lane, _puh_combo >= 3)
	else:
		# Pressed with no note in window
		_puh_combo = 0
		if _puh_stage != null:
			_puh_stage.add_feedback("Мимо", lane, Color("#ff8a8a"))
		if AudioSystem.has_method("_push_tone"):
			AudioSystem._push_tone(185.0, 140.0, 0.08, 0.10, "tri")

	_refresh_puhraoke_hud()


func _step_puhraoke(delta: float) -> void:
	if _puh_stage == null:
		return
	_puh_stage.clock = _clock
	_puh_stage.step(delta)
	if _puh_playing:
		var miss_past: float = float(_get_puhraoke_cfg()["miss_past"])
		_puh_time += delta
		_puh_stage.round_time = _puh_time
		for n in _puh_notes:
			if str(n["state"]) == "pending" and (_puh_time - float(n["hit_time"])) > miss_past:
				n["state"] = "missed"
				_puh_combo = 0
				_puh_stage.add_feedback("Мимо", int(n["lane"]), Color("#ff8a8a"))
		if _puh_time >= PUHRAOKE_DURATION:
			_finish_puhraoke_round()
		else:
			_refresh_puhraoke_hud()
	_puh_stage.queue_redraw()


func _finish_puhraoke_round() -> void:
	_puh_playing = false
	_puh_finished = true
	_puh_time = PUHRAOKE_DURATION
	if _puh_stage != null:
		_puh_stage.is_playing = false
		_puh_stage.is_finished = true
		_puh_stage.round_time = _puh_time
		_puh_stage.score = _puh_score
		_puh_stage.combo = _puh_combo
		_puh_stage.cheer_energy = 1.0 if _puh_score >= 8 else 0.5
		if _puh_score >= 8:
			_puh_stage.trigger_audience_dance_twirl(0.065, 1.0)
		_puh_stage.queue_redraw()
	if _puh_start_btn != null:
		_puh_start_btn.text = "✦ Сыграть ещё"
	FluffSystem.record_minigame_score("puhraoke", _puh_score)
	FluffSystem.record_minigame_score("puhraoke_%s" % str(_get_puhraoke_cfg()["id"]), _puh_score)
	AudioSystem.set_music_override("")
	if _puh_score >= 8:
		AudioSystem.play_celebrate_chord()
	else:
		AudioSystem.play_berry_pick()
	_refresh_puhraoke_hud()


func _refresh_puhraoke_hud() -> void:
	var best := int(FluffSystem.minigame_best_scores.get("puhraoke", 0))
	if _puh_stage != null:
		_puh_stage.score = _puh_score
		_puh_stage.combo = _puh_combo
	if _puh_score_lbl != null:
		_puh_score_lbl.text = "Счёт: %d" % _puh_score if _puh_combo < 2 else "Счёт: %d (×%d)" % [_puh_score, _puh_combo]
	if _puh_best_lbl != null:
		_puh_best_lbl.text = "Рекорд: %d" % maxi(best, _puh_score if _puh_finished else 0)
	if _puh_time_lbl != null:
		var rem := maxf(0.0, PUHRAOKE_DURATION - _puh_time)
		_puh_time_lbl.text = "%.1fс" % rem


# ==============================================================================
# MODE B: SCHOOL QUIZ (POPUSHKOLA SPECIAL COURSES + EXAM + PUHTESTAT)
# ==============================================================================

func _is_puhtestat_earned() -> bool:
	var val: Variant = FluffSystem.get("puhtestat_earned")
	if val != null:
		return bool(val)
	return _local_puhtestat_earned


func _is_course_passed(cid: String) -> bool:
	if int(FluffSystem.minigame_best_scores.get("school_%s" % cid, 0)) >= 4:
		return true
	var passed_var: Variant = FluffSystem.get("school_courses_passed")
	if typeof(passed_var) == TYPE_ARRAY and (passed_var as Array).has(cid):
		return true
	if typeof(passed_var) == TYPE_DICTIONARY:
		var pd := passed_var as Dictionary
		if pd.has(cid):
			var entry: Variant = pd[cid]
			if typeof(entry) == TYPE_BOOL and bool(entry):
				return true
			if typeof(entry) == TYPE_INT and int(entry) >= 4:
				return true
	var comp_var: Variant = FluffSystem.get("school_completed_courses")
	if typeof(comp_var) == TYPE_ARRAY and (comp_var as Array).has(cid):
		return true
	if typeof(comp_var) == TYPE_DICTIONARY and bool((comp_var as Dictionary).get(cid, false)):
		return true
	return false


func _get_course_best(cid: String) -> int:
	var cbest: int = int(FluffSystem.minigame_best_scores.get("school_%s" % cid, 0))
	if cid == "course_exam":
		return maxi(cbest, int(FluffSystem.minigame_best_scores.get("school_quiz", 0)))
	return cbest


func _build_quiz_panel() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.add_theme_constant_override("separation", 7)

	# School Header Bar: Progress + Golden Puhtestat Pill + Score + Best
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 10)
	box.add_child(top_bar)

	_quiz_progress_lbl = PopuhovoTheme.make_label("Вопрос 1 / 5", 16, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_quiz_progress_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_quiz_progress_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	top_bar.add_child(_quiz_progress_lbl)

	# Golden "Пухтестат получен ✓" pill shown on School header whenever puhtestat_earned is true
	_quiz_puhtestat_pill = PanelContainer.new()
	_quiz_puhtestat_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var pt_sb := StyleBoxFlat.new()
	pt_sb.bg_color = Color("#fff2be")
	pt_sb.border_color = Color("#c88a1e")
	pt_sb.set_border_width_all(2)
	pt_sb.set_corner_radius_all(8)
	pt_sb.shadow_color = Color(0.18, 0.10, 0.02, 0.22)
	pt_sb.shadow_size = 3
	pt_sb.content_margin_left = 10
	pt_sb.content_margin_right = 12
	pt_sb.content_margin_top = 4
	pt_sb.content_margin_bottom = 4
	_quiz_puhtestat_pill.add_theme_stylebox_override("panel", pt_sb)
	top_bar.add_child(_quiz_puhtestat_pill)

	var pt_row := HBoxContainer.new()
	pt_row.add_theme_constant_override("separation", 6)
	_quiz_puhtestat_pill.add_child(pt_row)

	var pt_ico := TextureRect.new()
	pt_ico.texture = TEX_PUHTESTAT
	pt_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pt_ico.custom_minimum_size = Vector2(20, 20)
	pt_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pt_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pt_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pt_row.add_child(pt_ico)

	var pt_lbl := PopuhovoTheme.make_label("Пухтестат получен ✓", 13, Color("#6e3e04"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	pt_row.add_child(pt_lbl)
	_quiz_puhtestat_pill.visible = _is_puhtestat_earned()

	_quiz_score_lbl = PopuhovoTheme.make_label("Верно: 0 / 5", 15, Color("2c6a38"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	top_bar.add_child(_quiz_score_lbl)

	_quiz_best_lbl = PopuhovoTheme.make_label("Рекорд: 0 / 5", 15, Color("8a5a2b"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	top_bar.add_child(_quiz_best_lbl)

	# 4 Canon Special Course Selector Pills neatly arranged right above the chalkboard
	var course_row := HBoxContainer.new()
	course_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	course_row.add_theme_constant_override("separation", 7)
	box.add_child(course_row)

	_quiz_course_btns.clear()
	for cid: String in SCHOOL_COURSE_ORDER:
		var cmeta: Dictionary = SCHOOL_COURSES.get(cid, {}) as Dictionary
		var ctitle: String = str(cmeta.get("short_title", cid))
		var cteacher: String = str(cmeta.get("teacher", ""))
		var cicon: Texture2D = TEX_PUHTESTAT if cid == "course_exam" else null
		var cbtn := _make_compact_btn(ctitle, cicon, 13, Vector2(124, 36), 10)
		cbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cbtn.size_flags_stretch_ratio = 1.28 if cid == "course_exam" else 1.0
		cbtn.tooltip_text = "%s (%s)" % [str(cmeta.get("title", ctitle)), cteacher]
		cbtn.pressed.connect(func() -> void: _select_quiz_course(cid))
		course_row.add_child(cbtn)
		_quiz_course_btns[cid] = cbtn

	# 16-bit Pixel-Art Woodland School Chalkboard inside a carved walnut-and-gold outer bezel
	var board_frame := PanelContainer.new()
	board_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board_frame.custom_minimum_size = Vector2(0, 206)
	var bf_sb := StyleBoxFlat.new()
	bf_sb.bg_color = Color("#2e180c")
	bf_sb.border_color = Color("#3b2010")
	bf_sb.set_border_width_all(4)
	bf_sb.set_corner_radius_all(5)
	bf_sb.shadow_color = Color(0.10, 0.05, 0.02, 0.34)
	bf_sb.shadow_size = 5
	bf_sb.content_margin_left = 3
	bf_sb.content_margin_right = 3
	bf_sb.content_margin_top = 3
	bf_sb.content_margin_bottom = 3
	board_frame.add_theme_stylebox_override("panel", bf_sb)
	box.add_child(board_frame)

	var board := Panel.new()
	board.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	board.clip_contents = true
	if ResourceLoader.exists(BG_SCHOOL_BOARD_PATH):
		var sb_board := StyleBoxTexture.new()
		sb_board.texture = load(BG_SCHOOL_BOARD_PATH) as Texture2D
		sb_board.texture_margin_left = 24.0
		sb_board.texture_margin_right = 24.0
		sb_board.texture_margin_top = 24.0
		sb_board.texture_margin_bottom = 24.0
		sb_board.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
		sb_board.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
		board.add_theme_stylebox_override("panel", sb_board)
	board_frame.add_child(board)

	var board_margin := MarginContainer.new()
	board_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	board_margin.add_theme_constant_override("margin_left", 52)
	board_margin.add_theme_constant_override("margin_right", 50)
	board_margin.add_theme_constant_override("margin_top", 28)
	board_margin.add_theme_constant_override("margin_bottom", 68)
	board.add_child(board_margin)

	var board_hbox := HBoxContainer.new()
	board_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board_hbox.add_theme_constant_override("separation", 14)
	board_margin.add_child(board_hbox)

	var teacher_wrap := VBoxContainer.new()
	teacher_wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	teacher_wrap.custom_minimum_size = Vector2(124, 0)
	teacher_wrap.add_theme_constant_override("separation", 3)
	board_hbox.add_child(teacher_wrap)

	var t_center := CenterContainer.new()
	teacher_wrap.add_child(t_center)
	_quiz_teacher_portrait = PopuhovoTheme.make_popushok_portrait("strawberry_popuh", "", 2, true)
	t_center.add_child(_quiz_teacher_portrait)

	_quiz_teacher_lbl = PopuhovoTheme.make_label("Учитель Чистюшок", 12, Color(0.86, 0.97, 0.84, 0.94), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_quiz_teacher_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	teacher_wrap.add_child(_quiz_teacher_lbl)

	var board_vbox := VBoxContainer.new()
	board_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	board_vbox.add_theme_constant_override("separation", 4)
	board_hbox.add_child(board_vbox)

	_quiz_board_tag_lbl = PopuhovoTheme.make_label("✦ Попушкола · Уход за пухом ✦", 13, Color(0.84, 0.95, 0.80, 0.92), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	board_vbox.add_child(_quiz_board_tag_lbl)

	_quiz_question_lbl = PopuhovoTheme.make_label("", 18, Color(0.98, 0.97, 0.90, 1.0), HORIZONTAL_ALIGNMENT_CENTER, true)
	_quiz_question_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_quiz_question_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	board_vbox.add_child(_quiz_question_lbl)

	# Golden Diploma Banner for 4-5 / 5 ("Мух! — Отлично!") with icon_puhtestat.png
	var dip_center := CenterContainer.new()
	board_vbox.add_child(dip_center)

	_quiz_diploma_banner = PanelContainer.new()
	_quiz_diploma_banner.visible = false
	var dip_sb := StyleBoxFlat.new()
	dip_sb.bg_color = Color(0.995, 0.952, 0.805, 0.96)
	dip_sb.border_color = Color("#e09e24")
	dip_sb.set_border_width_all(3)
	dip_sb.set_corner_radius_all(10)
	dip_sb.content_margin_left = 14
	dip_sb.content_margin_right = 16
	dip_sb.content_margin_top = 5
	dip_sb.content_margin_bottom = 5
	_quiz_diploma_banner.add_theme_stylebox_override("panel", dip_sb)
	dip_center.add_child(_quiz_diploma_banner)

	var dip_row := HBoxContainer.new()
	dip_row.add_theme_constant_override("separation", 12)
	_quiz_diploma_banner.add_child(dip_row)

	var dip_ico := TextureRect.new()
	dip_ico.texture = TEX_PUHTESTAT
	dip_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	dip_ico.custom_minimum_size = Vector2(36, 36)
	dip_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	dip_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	dip_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dip_row.add_child(dip_ico)

	var dip_col := VBoxContainer.new()
	dip_col.add_theme_constant_override("separation", 1)
	dip_row.add_child(dip_col)

	_quiz_diploma_title_lbl = PopuhovoTheme.make_label("Мух! — Отлично!", 20, Color("#703c04"), HORIZONTAL_ALIGNMENT_LEFT, true)
	dip_col.add_child(_quiz_diploma_title_lbl)

	_quiz_diploma_sub_lbl = PopuhovoTheme.make_label("Почётная печать Попушколы и диплом «Пухтестат»!", 13, Color("#5c3a12"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	dip_col.add_child(_quiz_diploma_sub_lbl)

	_quiz_grade_lbl = PopuhovoTheme.make_label("", 20, Color(1.0, 0.90, 0.45, 1.0), HORIZONTAL_ALIGNMENT_CENTER, true)
	_quiz_grade_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quiz_grade_lbl.visible = false
	board_vbox.add_child(_quiz_grade_lbl)

	_quiz_explain_lbl = PopuhovoTheme.make_label("", 13, Color(0.86, 0.96, 0.86, 0.96), HORIZONTAL_ALIGNMENT_CENTER)
	_quiz_explain_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quiz_explain_lbl.visible = false
	board_vbox.add_child(_quiz_explain_lbl)

	# 4 Answer Buttons (A / B / C / D) in 2x2 grid
	_quiz_choice_grid = GridContainer.new()
	_quiz_choice_grid.columns = 2
	_quiz_choice_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_quiz_choice_grid.add_theme_constant_override("h_separation", 10)
	_quiz_choice_grid.add_theme_constant_override("v_separation", 8)
	box.add_child(_quiz_choice_grid)

	_quiz_choice_btns.clear()
	for i in range(4):
		var c_idx: int = i
		var cbtn := PopuhovoTheme.make_button("", "", 14, Vector2(360, 56), 22)
		cbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cbtn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cbtn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		cbtn.pressed.connect(func() -> void: _answer_quiz(c_idx))
		_quiz_choice_grid.add_child(cbtn)
		_quiz_choice_btns.append(cbtn)

	# Footer Action Row
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 10)
	box.add_child(foot)

	_quiz_footer_hint_lbl = PopuhovoTheme.make_label("Учитель Чистюшок · 4–5 верных = «Мух!»", 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_quiz_footer_hint_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_quiz_footer_hint_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	foot.add_child(_quiz_footer_hint_lbl)

	_quiz_next_btn = PopuhovoTheme.make_button("Следующий вопрос →", "", 14, Vector2(218, 40), 22)
	_quiz_next_btn.visible = false
	_quiz_next_btn.pressed.connect(_advance_quiz)
	foot.add_child(_quiz_next_btn)

	_quiz_replay_btn = PopuhovoTheme.make_button("✦ Новый урок", "", 14, Vector2(184, 40), 22)
	_quiz_replay_btn.pressed.connect(_start_quiz_round)
	foot.add_child(_quiz_replay_btn)

	return box


func _select_quiz_course(course_id: String) -> void:
	if not SCHOOL_COURSES.has(course_id):
		return
	_quiz_course_id = course_id
	_start_quiz_round()


func _refresh_quiz_course_pills() -> void:
	for cid: String in SCHOOL_COURSE_ORDER:
		var cbtn: Button = _quiz_course_btns.get(cid, null) as Button
		if cbtn == null:
			continue
		var cmeta: Dictionary = SCHOOL_COURSES.get(cid, {}) as Dictionary
		var base_title: String = str(cmeta.get("short_title", cid))
		var passed: bool = _is_course_passed(cid)
		cbtn.text = ("%s ✓" % base_title) if passed else base_title
		if cid == _quiz_course_id:
			cbtn.modulate = Color(1.0, 0.96, 0.72, 1.0)
		elif cid == "course_exam":
			cbtn.modulate = Color(0.96, 0.90, 0.78, 0.94)
		else:
			cbtn.modulate = Color(0.88, 0.85, 0.80, 0.90)
	if _quiz_puhtestat_pill != null:
		_quiz_puhtestat_pill.visible = _is_puhtestat_earned()


static func _shuffle_quiz_choices(q: Dictionary, prev_correct: int = -1) -> Dictionary:
	var raw_choices: Array = q.get("choices", []) as Array
	if raw_choices.size() < 2:
		return q
	var old_correct: int = clampi(int(q.get("correct", 0)), 0, raw_choices.size() - 1)
	var idxs: Array[int] = []
	for i in range(raw_choices.size()):
		idxs.append(i)
	idxs.shuffle()
	var new_correct: int = idxs.find(old_correct)
	# Avoid repeating the exact same letter back-to-back when possible
	if prev_correct >= 0 and new_correct == prev_correct and idxs.size() >= 2:
		var swap_with: int = (new_correct + 1 + (randi() % (idxs.size() - 1))) % idxs.size()
		var tmp: int = idxs[new_correct]
		idxs[new_correct] = idxs[swap_with]
		idxs[swap_with] = tmp
		new_correct = swap_with
	var new_choices: Array = []
	for orig_i: int in idxs:
		new_choices.append(raw_choices[orig_i])
	q["choices"] = new_choices
	q["correct"] = new_correct
	return q


func _build_course_question_pool(course_id: String) -> Array[Dictionary]:
	var pool: Array[Dictionary] = []
	if course_id == "course_exam":
		var used_ids: Dictionary = {}
		var guaranteed: Array[Dictionary] = []
		var extras: Array[Dictionary] = []
		for sub_cid: String in ["course_fluff", "course_flora", "course_flight"]:
			var sub_arr: Array = SCHOOL_COURSE_QUESTIONS.get(sub_cid, []) as Array
			var sub_copy: Array[Dictionary] = []
			for raw_q: Variant in sub_arr:
				if typeof(raw_q) == TYPE_DICTIONARY:
					sub_copy.append((raw_q as Dictionary).duplicate(true))
			sub_copy.shuffle()
			if not sub_copy.is_empty():
				var first_q: Dictionary = sub_copy[0]
				guaranteed.append(first_q)
				used_ids[str(first_q.get("id", ""))] = true
				for k in range(1, sub_copy.size()):
					extras.append(sub_copy[k])
		for reg_q: Dictionary in DataRegistry.get_quiz_questions():
			var qid: String = str(reg_q.get("id", ""))
			if not used_ids.has(qid):
				extras.append(reg_q.duplicate(true))
		extras.shuffle()
		for gq: Dictionary in guaranteed:
			pool.append(gq)
		for eq: Dictionary in extras:
			if pool.size() >= QUIZ_ROUND_SIZE:
				break
			var eqid: String = str(eq.get("id", ""))
			if not used_ids.has(eqid):
				used_ids[eqid] = true
				pool.append(eq)
		pool.shuffle()
		var prev_c: int = -1
		for i in range(pool.size()):
			pool[i] = _shuffle_quiz_choices(pool[i], prev_c)
			prev_c = int(pool[i].get("correct", -1))
		return pool

	var course_arr: Array = SCHOOL_COURSE_QUESTIONS.get(course_id, []) as Array
	for raw_q: Variant in course_arr:
		if typeof(raw_q) == TYPE_DICTIONARY:
			pool.append((raw_q as Dictionary).duplicate(true))
	pool.shuffle()
	var out: Array[Dictionary] = []
	var prev_idx: int = -1
	for i in range(mini(QUIZ_ROUND_SIZE, pool.size())):
		var shuffled_q: Dictionary = _shuffle_quiz_choices(pool[i], prev_idx)
		prev_idx = int(shuffled_q.get("correct", -1))
		out.append(shuffled_q)
	return out


func _start_quiz_round() -> void:
	if not SCHOOL_COURSES.has(_quiz_course_id):
		_quiz_course_id = "course_fluff"
	var cmeta: Dictionary = SCHOOL_COURSES.get(_quiz_course_id, {}) as Dictionary
	var portrait_id: String = str(cmeta.get("portrait", "mint_popuh"))
	if _quiz_teacher_portrait != null:
		_quiz_teacher_portrait.set_species(portrait_id, "")
		_quiz_teacher_portrait.trigger_react(0.55)
	if _quiz_teacher_lbl != null:
		_quiz_teacher_lbl.text = str(cmeta.get("teacher_short", "Учитель"))
	if _quiz_board_tag_lbl != null:
		_quiz_board_tag_lbl.text = str(cmeta.get("board_tag", "✦ Попушкола ✦"))
		_quiz_board_tag_lbl.add_theme_color_override(
			"font_color",
			Color(1.0, 0.90, 0.56, 0.96) if _quiz_course_id == "course_exam" else Color(0.84, 0.95, 0.80, 0.92)
		)
	if _quiz_footer_hint_lbl != null:
		var teacher_full: String = str(cmeta.get("teacher", ""))
		if _quiz_course_id == "course_exam":
			_quiz_footer_hint_lbl.text = "%s · 4–5/5 = «Мух!» и Пухтестат" % teacher_full
		else:
			_quiz_footer_hint_lbl.text = "%s · 4–5/5 «Мух!», 3/5 «Пух!», 0–2/5 «Фух!»" % teacher_full
	if _quiz_replay_btn != null:
		_quiz_replay_btn.text = "✦ Новый экзамен" if _quiz_course_id == "course_exam" else "✦ Новый урок"

	_quiz_pool = _build_course_question_pool(_quiz_course_id)
	_quiz_idx = 0
	_quiz_correct = 0
	_quiz_answered = false
	_quiz_finished = _quiz_pool.is_empty()
	_quiz_recorded = false
	_quiz_just_earned_diploma = false
	_refresh_quiz_course_pills()
	_refresh_quiz_view()


func _record_quiz_completion() -> void:
	if _quiz_recorded or _quiz_pool.is_empty():
		return
	_quiz_recorded = true
	if FluffSystem.has_method("record_school_course"):
		var res: Variant = FluffSystem.call("record_school_course", _quiz_course_id, _quiz_correct, QUIZ_ROUND_SIZE)
		if typeof(res) == TYPE_DICTIONARY:
			_quiz_just_earned_diploma = bool((res as Dictionary).get("earned_diploma", false))
	FluffSystem.record_minigame_score("school_quiz", _quiz_correct)
	FluffSystem.record_minigame_score("school_%s" % _quiz_course_id, _quiz_correct)
	if _quiz_course_id == "course_exam" and _quiz_correct >= 4:
		_local_puhtestat_earned = true
	_refresh_quiz_course_pills()


func _refresh_quiz_view() -> void:
	var total: int = _quiz_pool.size()
	var cmeta: Dictionary = SCHOOL_COURSES.get(_quiz_course_id, {}) as Dictionary
	var ctitle: String = str(cmeta.get("title", "Попушкола"))
	var best: int = _get_course_best(_quiz_course_id)
	if _quiz_score_lbl != null:
		_quiz_score_lbl.text = "Верно: %d / %d" % [_quiz_correct, maxi(1, total)]
	if _quiz_best_lbl != null:
		_quiz_best_lbl.text = "Рекорд: %d / %d" % [best, QUIZ_ROUND_SIZE]
	if _quiz_puhtestat_pill != null:
		_quiz_puhtestat_pill.visible = _is_puhtestat_earned()

	if _quiz_finished or _quiz_idx >= total:
		_show_quiz_summary()
		return

	var q: Dictionary = _quiz_pool[_quiz_idx]
	if _quiz_progress_lbl != null:
		_quiz_progress_lbl.text = "%s · Вопрос %d / %d" % [ctitle, _quiz_idx + 1, total]
	if _quiz_question_lbl != null:
		_quiz_question_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_quiz_question_lbl.text = str(q.get("question", ""))
	if _quiz_diploma_banner != null:
		_quiz_diploma_banner.visible = false
	if _quiz_grade_lbl != null:
		_quiz_grade_lbl.visible = false
	if _quiz_explain_lbl != null:
		_quiz_explain_lbl.visible = false
		_quiz_explain_lbl.text = ""
	if _quiz_next_btn != null:
		_quiz_next_btn.visible = false
	if _quiz_choice_grid != null:
		_quiz_choice_grid.visible = true

	var choices: Array = q.get("choices", []) as Array
	var letters: Array[String] = ["A", "B", "C", "D"]
	for i in range(4):
		var btn: Button = _quiz_choice_btns[i]
		btn.visible = i < choices.size()
		btn.disabled = false
		btn.modulate = Color.WHITE
		if i < choices.size():
			btn.text = "%s) %s" % [letters[i], str(choices[i])]


func _answer_quiz(choice_idx: int) -> void:
	if _quiz_answered or _quiz_finished or _quiz_idx >= _quiz_pool.size():
		return
	_quiz_answered = true
	var q: Dictionary = _quiz_pool[_quiz_idx]
	var correct_idx: int = int(q.get("correct", 0))
	var is_right: bool = (choice_idx == correct_idx)
	if is_right:
		_quiz_correct += 1
		AudioSystem.play_berry_pick()
		if _quiz_teacher_portrait != null:
			_quiz_teacher_portrait.trigger_react(0.82)
	else:
		AudioSystem.play_chirp("trepuh_state")
		if _quiz_teacher_portrait != null and _quiz_course_id == "course_exam":
			_quiz_teacher_portrait.trigger_react(0.55)

	for i in range(4):
		var btn: Button = _quiz_choice_btns[i]
		btn.disabled = true
		if i == correct_idx:
			btn.modulate = Color(0.72, 1.0, 0.74, 1.0)
		elif i == choice_idx and not is_right:
			btn.modulate = Color(1.0, 0.68, 0.68, 1.0)
		else:
			btn.modulate = Color(0.84, 0.80, 0.76, 0.85)

	var prefix: String = "✓ Верно! " if is_right else "✗ Почти! "
	if _quiz_course_id == "course_exam":
		if is_right:
			prefix = "✓ Лечебный попух: «%s» " % EXAM_CORRECT_REACTIONS[_quiz_idx % EXAM_CORRECT_REACTIONS.size()].strip_edges()
		else:
			prefix = "✗ Лечебный попух: «%s» " % EXAM_WRONG_REACTIONS[_quiz_idx % EXAM_WRONG_REACTIONS.size()].strip_edges()
	if _quiz_explain_lbl != null:
		_quiz_explain_lbl.text = prefix + str(q.get("explain", ""))
		_quiz_explain_lbl.add_theme_color_override("font_color", Color(0.80, 0.99, 0.82, 1.0) if is_right else Color(1.0, 0.86, 0.72, 1.0))
		_quiz_explain_lbl.visible = true

	var total: int = _quiz_pool.size()
	if _quiz_score_lbl != null:
		_quiz_score_lbl.text = "Верно: %d / %d" % [_quiz_correct, total]

	if _quiz_idx + 1 >= total:
		_record_quiz_completion()
		if _quiz_best_lbl != null:
			_quiz_best_lbl.text = "Рекорд: %d / %d" % [_get_course_best(_quiz_course_id), QUIZ_ROUND_SIZE]

	if _quiz_next_btn != null:
		_quiz_next_btn.text = "Итоги экзамена →" if (_quiz_idx + 1 >= total and _quiz_course_id == "course_exam") else ("Итоги урока →" if (_quiz_idx + 1 >= total) else "Следующий вопрос →")
		_quiz_next_btn.visible = true


func _advance_quiz() -> void:
	_quiz_idx += 1
	_quiz_answered = false
	if _quiz_idx >= _quiz_pool.size():
		_quiz_finished = true
	_refresh_quiz_view()


func _show_quiz_summary() -> void:
	var total: int = maxi(1, _quiz_pool.size())
	_record_quiz_completion()
	var cmeta: Dictionary = SCHOOL_COURSES.get(_quiz_course_id, {}) as Dictionary
	var ctitle: String = str(cmeta.get("title", "Попушкола"))
	var cteacher: String = str(cmeta.get("teacher", "Учитель"))
	var is_exam: bool = (_quiz_course_id == "course_exam")

	if _quiz_progress_lbl != null:
		_quiz_progress_lbl.text = "%s · Итоги" % ctitle
	if _quiz_score_lbl != null:
		_quiz_score_lbl.text = "Верно: %d / %d" % [_quiz_correct, total]
	if _quiz_best_lbl != null:
		_quiz_best_lbl.text = "Рекорд: %d / %d" % [_get_course_best(_quiz_course_id), QUIZ_ROUND_SIZE]
	if _quiz_question_lbl != null:
		_quiz_question_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_quiz_question_lbl.text = "Результат: %d из %d верных ответов" % [_quiz_correct, total]

	if _quiz_correct >= 4:
		# 4-5 / 5: «Мух! — Отлично!» + golden diploma banner with icon_puhtestat.png
		if _quiz_diploma_banner != null:
			_quiz_diploma_banner.visible = true
		if _quiz_diploma_title_lbl != null:
			_quiz_diploma_title_lbl.text = "Мух! — Отлично!"
		if _quiz_diploma_sub_lbl != null:
			if _quiz_just_earned_diploma:
				_quiz_diploma_sub_lbl.text = "Торжественно вручён диплом «Пухтестат» (+4 пуговки, +3% Короны)!"
			elif is_exam:
				_quiz_diploma_sub_lbl.text = "Торжественно вручён диплом «Пухтестат»!"
			else:
				_quiz_diploma_sub_lbl.text = "Спецкурс «%s» сдан на золотую отметку!" % ctitle
		if _quiz_grade_lbl != null:
			_quiz_grade_lbl.visible = false
		if _quiz_explain_lbl != null:
			if is_exam:
				_quiz_explain_lbl.text = "Строгий Лечебный попух смахивает слезу гордости: «Мух! Безупречный знаток Попухово — Пухтестат заслужен честно!»"
			else:
				_quiz_explain_lbl.text = "%s хлопает лапками в восторге: «Блестяще! Можешь смело пробовать Экзамен на Пухтестат!»" % cteacher
			_quiz_explain_lbl.add_theme_color_override("font_color", Color(0.95, 0.98, 0.86, 0.98))
			_quiz_explain_lbl.visible = true
		if _quiz_replay_btn != null:
			_quiz_replay_btn.text = "✦ Пройти ещё"
		AudioSystem.play_school_stamp()
		if _quiz_teacher_portrait != null:
			_quiz_teacher_portrait.trigger_react(0.95)
	elif _quiz_correct == 3:
		# 3 / 5: «Пух! — Удовлетворительно!»
		if _quiz_diploma_banner != null:
			_quiz_diploma_banner.visible = false
		if _quiz_grade_lbl != null:
			_quiz_grade_lbl.text = "Пух! — Удовлетворительно!"
			_quiz_grade_lbl.add_theme_color_override("font_color", Color(0.76, 0.98, 0.84, 1.0))
			_quiz_grade_lbl.visible = true
		if _quiz_explain_lbl != null:
			if is_exam:
				_quiz_explain_lbl.text = "Лечебный попух поправляет очки: «Твёрдый Пух! Уже совсем близко — ещё один верный билет, и Пухтестат твой!»"
			else:
				_quiz_explain_lbl.text = "%s одобрительно кивает: «Хорошая основа! Загляни ещё раз на урок — и будет золотой Мух!»" % cteacher
			_quiz_explain_lbl.add_theme_color_override("font_color", Color(0.90, 0.97, 0.88, 0.96))
			_quiz_explain_lbl.visible = true
		if _quiz_replay_btn != null:
			_quiz_replay_btn.text = "✦ Улучшить оценку"
		AudioSystem.play_berry_pick()
	else:
		# 0-2 / 5: «Фух! — Ужасно! Идите на перепушение!!!»
		if _quiz_diploma_banner != null:
			_quiz_diploma_banner.visible = false
		if _quiz_grade_lbl != null:
			_quiz_grade_lbl.text = "Фух! — Ужасно! Идите на перепушение!!!"
			_quiz_grade_lbl.add_theme_color_override("font_color", Color(1.0, 0.82, 0.56, 1.0))
			_quiz_grade_lbl.visible = true
		if _quiz_explain_lbl != null:
			if is_exam:
				_quiz_explain_lbl.text = "Лечебный попух машет гребешком: «Караул, все билеты растрепались! Выпей укропного чаю, распуши ушки — и смело на пересдачу!»"
			else:
				_quiz_explain_lbl.text = "Не унывай! В Попухово перепушение — дело весёлое: отряхни пушинки, загляни в подсказки и попробуй ещё разок!"
			_quiz_explain_lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.78, 0.96))
			_quiz_explain_lbl.visible = true
		if _quiz_replay_btn != null:
			_quiz_replay_btn.text = "✦ На перепушение!"
		AudioSystem.play_chirp("trepuh_state")

	if _quiz_choice_grid != null:
		_quiz_choice_grid.visible = false
	for btn: Button in _quiz_choice_btns:
		btn.visible = false
	if _quiz_next_btn != null:
		_quiz_next_btn.visible = false


# ==============================================================================
# MODE C: NIGHT MOTH CATCH AT MAGIC POND
# ==============================================================================

func _build_moth_panel() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.add_theme_constant_override("separation", 8)

	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 10)
	box.add_child(top_bar)

	_moth_sub_lbl = PopuhovoTheme.make_label("Кликайте по светящимся мотылькам над прудом (20 сек)!", 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_moth_sub_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_moth_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	top_bar.add_child(_moth_sub_lbl)

	_moth_score_lbl = PopuhovoTheme.make_label("Очки: 0", 15, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	top_bar.add_child(_moth_score_lbl)

	_moth_best_lbl = PopuhovoTheme.make_label("Рекорд: 0", 15, Color("8a5a2b"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	top_bar.add_child(_moth_best_lbl)

	_moth_time_lbl = PopuhovoTheme.make_label("20.0с", 15, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_moth_time_lbl.custom_minimum_size = Vector2(54, 0)
	top_bar.add_child(_moth_time_lbl)

	_moth_replay_btn = PopuhovoTheme.make_button("✦ Сыграть ещё", "", 13, Vector2(158, 36), 22)
	_moth_replay_btn.pressed.connect(_start_moth_round)
	top_bar.add_child(_moth_replay_btn)

	# Difficulty tier bar (★ Лёгкий / ★★ Средний / ★★★ Сложный)
	var mdiff_bar := HBoxContainer.new()
	mdiff_bar.add_theme_constant_override("separation", 6)
	box.add_child(mdiff_bar)
	mdiff_bar.add_child(PopuhovoTheme.make_label("Сложность:", 12, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true))
	_moth_diff_btns.clear()
	for mdi in range(MOTH_DIFFS.size()):
		var md_idx := mdi
		var mcfg: Dictionary = MOTH_DIFFS[mdi]
		var mdbtn := _make_compact_btn(str(mcfg["label"]), null, 11, Vector2(114, 28), 9)
		mdbtn.tooltip_text = str(mcfg["hint"])
		mdbtn.pressed.connect(func() -> void: _set_moth_diff(md_idx))
		mdiff_bar.add_child(mdbtn)
		_moth_diff_btns.append(mdbtn)
	_sync_moth_diff_ui()

	var pond_frame := PanelContainer.new()
	pond_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pond_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pond_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pond_frame.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(8, 8))
	box.add_child(pond_frame)

	_moth_pond = MothPondCanvas.new()
	_moth_pond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_moth_pond.moth_clicked.connect(_on_pond_clicked)
	pond_frame.add_child(_moth_pond)

	# 6-Badge Collection Grid (3x2 so full Russian species names never truncate)
	var strip := GridContainer.new()
	strip.columns = 3
	strip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	strip.add_theme_constant_override("h_separation", 10)
	strip.add_theme_constant_override("v_separation", 6)
	box.add_child(strip)

	_moth_badge_items.clear()
	for m_sp: Dictionary in DataRegistry.get_moth_species():
		var mid := str(m_sp.get("id", ""))
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.tooltip_text = "%s (+%d очк.) — %s" % [str(m_sp.get("name", mid)), int(m_sp.get("points", 15)), str(m_sp.get("desc", ""))]
		var c_sb := StyleBoxFlat.new()
		c_sb.bg_color = Color(0.95, 0.92, 0.85, 0.95)
		c_sb.border_color = Color("b59068")
		c_sb.set_border_width_all(2)
		c_sb.set_corner_radius_all(7)
		c_sb.content_margin_left = 10
		c_sb.content_margin_right = 10
		c_sb.content_margin_top = 6
		c_sb.content_margin_bottom = 6
		card.add_theme_stylebox_override("panel", c_sb)
		strip.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		card.add_child(row)

		var icon := MothIconControl.new()
		icon.primary = Color(str(m_sp.get("color", "#a2f6ff")))
		icon.accent = Color(str(m_sp.get("accent", "#ffffff")))
		icon.set_moth_species(mid)
		row.add_child(icon)

		var text_col := VBoxContainer.new()
		text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text_col.add_theme_constant_override("separation", 1)
		row.add_child(text_col)

		var name_lbl := PopuhovoTheme.make_label(str(m_sp.get("name", mid)), 12, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, false, true)
		name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		text_col.add_child(name_lbl)

		var st_lbl := PopuhovoTheme.make_label("", 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
		text_col.add_child(st_lbl)

		_moth_badge_items.append({
			"id": mid,
			"card": card,
			"style": c_sb,
			"icon": icon,
			"name_lbl": name_lbl,
			"status_lbl": st_lbl,
			"points": int(m_sp.get("points", 15)),
		})

	_refresh_moth_collection_strip()
	return box


func _get_moth_cfg() -> Dictionary:
	return MOTH_DIFFS[clampi(_moth_diff, 0, MOTH_DIFFS.size() - 1)]


func _set_moth_diff(idx: int) -> void:
	_moth_diff = clampi(idx, 0, MOTH_DIFFS.size() - 1)
	_sync_moth_diff_ui()
	_start_moth_round()


func _sync_moth_diff_ui() -> void:
	var cfg: Dictionary = _get_moth_cfg()
	for i in range(_moth_diff_btns.size()):
		_moth_diff_btns[i].modulate = Color(1.0, 0.94, 0.72, 1.0) if i == _moth_diff else Color(0.84, 0.80, 0.76, 0.85)
	if _moth_sub_lbl != null:
		_moth_sub_lbl.text = "%s (20 сек)" % str(cfg["hint"])


func _start_moth_round() -> void:
	var cfg: Dictionary = _get_moth_cfg()
	_sync_moth_diff_ui()
	_moth_playing = true
	_moth_finished = false
	_moth_time = MOTH_ROUND_DURATION
	_moth_score = 0
	_moth_caught_count = 0
	_moth_spawn_cd = 0.0
	if _moth_pond != null:
		_moth_pond.is_playing = true
		_moth_pond.is_finished = false
		_moth_pond.score = 0
		_moth_pond.moths.clear()
		_moth_pond.sparkles.clear()
		_moth_pond.ripples.clear()
		_moth_pond.popups.clear()
		for _i in range(int(cfg["max_moths"])):
			_spawn_moth()
		_moth_pond.queue_redraw()
	_refresh_moth_hud()
	_refresh_moth_collection_strip()


func _spawn_moth() -> void:
	if _moth_pond == null:
		return
	var species_list := DataRegistry.get_moth_species()
	if species_list.is_empty():
		return
	var cfg: Dictionary = _get_moth_cfg()
	var sp: Dictionary = species_list[randi() % species_list.size()]
	var pw := maxf(_moth_pond.size.x, 780.0)
	var ph := maxf(_moth_pond.size.y, 280.0)
	var pos := Vector2(randf_range(52.0, pw - 52.0), randf_range(44.0, ph - 44.0))
	var ang := randf_range(0.0, TAU)
	var spd := randf_range(float(cfg["spd_min"]), float(cfg["spd_max"]))
	_moth_pond.moths.append({
		"species": sp,
		"pos": pos,
		"vel": Vector2(cos(ang), sin(ang)) * spd,
		"phase": randf_range(0.0, TAU),
	})


func _on_pond_clicked(click_pos: Vector2) -> void:
	if not _moth_playing or _moth_pond == null:
		return
	var cfg: Dictionary = _get_moth_cfg()
	var hit_idx := -1
	var best_dist := float(cfg["catch_r"])
	for i in range(_moth_pond.moths.size()):
		var m: Dictionary = _moth_pond.moths[i]
		var d := click_pos.distance_to(m["pos"] as Vector2)
		if d <= best_dist:
			best_dist = d
			hit_idx = i

	if hit_idx >= 0:
		var caught: Dictionary = _moth_pond.moths[hit_idx]
		var sp: Dictionary = caught["species"]
		var mid := str(sp.get("id", ""))
		var mname := str(sp.get("name", mid))
		var pts := int(roundf(float(sp.get("points", 15)) * float(cfg["pts_mult"])))
		var col := Color(str(sp.get("color", "#a2f6ff")))
		var mpos: Vector2 = caught["pos"]
		_moth_pond.moths.remove_at(hit_idx)
		_moth_score += pts
		_moth_caught_count += 1
		var is_new := FluffSystem.record_caught_moth(mid)
		var pop := "+%d ★ %s" % [pts, mname] if is_new else "+%d %s" % [pts, mname]
		_moth_pond.add_catch_fx(mpos, col, pop)
		if is_new:
			AudioSystem.play_celebrate_chord()
		else:
			AudioSystem.play_berry_pick()
		_refresh_moth_hud()
		_refresh_moth_collection_strip()
	else:
		_moth_pond.add_miss_ripple(click_pos)
		AudioSystem.play_water_splash()


func _step_moth_pond(delta: float) -> void:
	if _moth_pond == null:
		return
	_moth_pond.clock = _clock
	_moth_pond.step(delta)
	if _moth_playing:
		var cfg: Dictionary = _get_moth_cfg()
		_moth_time = maxf(0.0, _moth_time - delta)
		_moth_spawn_cd -= delta
		if _moth_pond.moths.size() < int(cfg["max_moths"]) and _moth_spawn_cd <= 0.0:
			_spawn_moth()
			_moth_spawn_cd = float(cfg["spawn_cd"])
		if _moth_time <= 0.0:
			_finish_moth_round()
		else:
			_refresh_moth_hud()
	_moth_pond.queue_redraw()


func _finish_moth_round() -> void:
	_moth_playing = false
	_moth_finished = true
	_moth_time = 0.0
	if _moth_pond != null:
		_moth_pond.is_playing = false
		_moth_pond.is_finished = true
		_moth_pond.score = _moth_score
		_moth_pond.queue_redraw()
	var is_best := FluffSystem.record_minigame_score("moth_catch", _moth_score)
	FluffSystem.record_minigame_score("moth_catch_%s" % str(_get_moth_cfg()["id"]), _moth_score)
	if is_best and _moth_score > 0:
		AudioSystem.play_celebrate_chord()
	else:
		AudioSystem.play_berry_pick()
	_refresh_moth_hud()
	_refresh_moth_collection_strip()


func _refresh_moth_hud() -> void:
	var best := int(FluffSystem.minigame_best_scores.get("moth_catch", 0))
	if _moth_pond != null:
		_moth_pond.score = _moth_score
	if _moth_score_lbl != null:
		_moth_score_lbl.text = "Очки: %d (%d шт.)" % [_moth_score, _moth_caught_count]
	if _moth_best_lbl != null:
		_moth_best_lbl.text = "Рекорд: %d" % maxi(best, _moth_score if _moth_finished else 0)
	if _moth_time_lbl != null:
		_moth_time_lbl.text = "%.1fс" % _moth_time


func _refresh_moth_collection_strip() -> void:
	for entry in _moth_badge_items:
		var mid := str(entry["id"])
		var caught := FluffSystem.caught_moths.has(mid)
		var icon: MothIconControl = entry["icon"]
		var st_lbl: Label = entry["status_lbl"]
		var name_lbl: Label = entry["name_lbl"]
		var sb: StyleBoxFlat = entry["style"]
		var pts := int(entry["points"])
		if icon != null:
			icon.caught = caught
			icon.clock = _clock
			icon.queue_redraw()
		if caught:
			sb.bg_color = Color(0.92, 0.98, 0.94, 1.0)
			sb.border_color = Color("4c9a78")
			name_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
			st_lbl.text = "✓ Пойман (+%d)" % pts
			st_lbl.add_theme_color_override("font_color", Color("2c6a38"))
		else:
			sb.bg_color = Color(0.90, 0.87, 0.83, 0.85)
			sb.border_color = Color("9e9488")
			name_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)
			st_lbl.text = "Не пойман"
			st_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_MUTED)


# ==============================================================================
# MODE D: COZY WATER TREASURE FISHING (POND & CRYSTAL SHORE)
# ==============================================================================

func _get_rarity_palette(rarity: String) -> Dictionary:
	match rarity:
		"редкий":
			return {
				"bg": Color("#e8e6fb"),
				"border": Color("#5d5cc2"),
				"text": Color("#3d3b94"),
				"card_border": Color("#6d6ad4"),
				"accent": Color("#8b8cff"),
			}
		"легендарный":
			return {
				"bg": Color("#fff2c9"),
				"border": Color("#d4921c"),
				"text": Color("#8a5406"),
				"card_border": Color("#e0a024"),
				"accent": Color("#ffd859"),
			}
		_:
			return {
				"bg": Color("#dff6ee"),
				"border": Color("#2e8b6f"),
				"text": Color("#1c634d"),
				"card_border": Color("#3f9c7e"),
				"accent": Color("#6ce8c2"),
			}


func _build_fishing_panel() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.add_theme_constant_override("separation", 8)

	# Top sub-controls: Spot toggles + live counter + cast/hook action button
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 8)
	box.add_child(top_bar)

	_fish_pond_btn = _make_compact_btn("Волшебный пруд", null, 14, Vector2(166, 38), 14)
	_fish_pond_btn.pressed.connect(func() -> void: _set_fishing_spot("pond"))
	top_bar.add_child(_fish_pond_btn)

	_fish_shore_btn = _make_compact_btn("Хрустальный берег", null, 14, Vector2(184, 38), 14)
	_fish_shore_btn.pressed.connect(func() -> void: _set_fishing_spot("shore"))
	top_bar.add_child(_fish_shore_btn)

	var top_sp := Control.new()
	top_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(top_sp)

	var cnt_pill := PanelContainer.new()
	cnt_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var cnt_sb := StyleBoxFlat.new()
	cnt_sb.bg_color = Color(0.985, 0.950, 0.875, 1.0)
	cnt_sb.border_color = Color("cfa968")
	cnt_sb.set_border_width_all(2)
	cnt_sb.set_corner_radius_all(8)
	cnt_sb.content_margin_left = 12
	cnt_sb.content_margin_right = 12
	cnt_sb.content_margin_top = 5
	cnt_sb.content_margin_bottom = 5
	cnt_pill.add_theme_stylebox_override("panel", cnt_sb)
	top_bar.add_child(cnt_pill)

	_fish_count_lbl = PopuhovoTheme.make_label("Найдено: 0 / 8", 15, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	cnt_pill.add_child(_fish_count_lbl)

	_fish_action_btn = PopuhovoTheme.make_button("Опустить угощение", "", 14, Vector2(214, 40), 22)
	_fish_action_btn.pressed.connect(_on_fishing_primary_action)
	top_bar.add_child(_fish_action_btn)

	# Water Arena Stage inside dark-oak wood frame
	var stage_frame := PanelContainer.new()
	stage_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stage_frame.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(8, 8))
	box.add_child(stage_frame)

	var stage_holder := Control.new()
	stage_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage_frame.add_child(stage_holder)

	_fish_canvas = FishingCanvas.new()
	_fish_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fish_canvas.water_clicked.connect(_on_fishing_water_clicked)
	stage_holder.add_child(_fish_canvas)

	# Floating golden catch card overlay (visible only in "caught" state; click-through to canvas!)
	var card_center := CenterContainer.new()
	card_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_holder.add_child(card_center)

	_fish_catch_card = PanelContainer.new()
	_fish_catch_card.visible = false
	_fish_catch_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fish_catch_card.custom_minimum_size = Vector2(540, 0)
	_fish_catch_card_sb = StyleBoxFlat.new()
	_fish_catch_card_sb.bg_color = Color(0.995, 0.968, 0.895, 0.97)
	_fish_catch_card_sb.border_color = Color("d89a28")
	_fish_catch_card_sb.set_border_width_all(3)
	_fish_catch_card_sb.set_corner_radius_all(12)
	_fish_catch_card_sb.shadow_color = Color(0.08, 0.05, 0.02, 0.42)
	_fish_catch_card_sb.shadow_size = 10
	_fish_catch_card_sb.content_margin_left = 18
	_fish_catch_card_sb.content_margin_right = 18
	_fish_catch_card_sb.content_margin_top = 14
	_fish_catch_card_sb.content_margin_bottom = 14
	_fish_catch_card.add_theme_stylebox_override("panel", _fish_catch_card_sb)
	card_center.add_child(_fish_catch_card)

	var card_row := HBoxContainer.new()
	card_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_row.add_theme_constant_override("separation", 16)
	_fish_catch_card.add_child(card_row)

	var ico_medallion := PanelContainer.new()
	ico_medallion.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ico_medallion.custom_minimum_size = Vector2(82, 82)
	ico_medallion.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var med_sb := StyleBoxFlat.new()
	med_sb.bg_color = Color(0.11, 0.24, 0.30, 0.95)
	med_sb.border_color = Color("e2b046")
	med_sb.set_border_width_all(2)
	med_sb.set_corner_radius_all(10)
	med_sb.content_margin_left = 7
	med_sb.content_margin_right = 7
	med_sb.content_margin_top = 7
	med_sb.content_margin_bottom = 7
	ico_medallion.add_theme_stylebox_override("panel", med_sb)
	card_row.add_child(ico_medallion)

	_fish_card_icon = TextureRect.new()
	_fish_card_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fish_card_icon.custom_minimum_size = Vector2(64, 64)
	_fish_card_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_fish_card_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_fish_card_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico_medallion.add_child(_fish_card_icon)

	var card_col := VBoxContainer.new()
	card_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card_col.add_theme_constant_override("separation", 5)
	card_row.add_child(card_col)

	var badges_row := HBoxContainer.new()
	badges_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badges_row.add_theme_constant_override("separation", 8)
	card_col.add_child(badges_row)

	_fish_card_rarity_panel = PanelContainer.new()
	_fish_card_rarity_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fish_card_rarity_sb = StyleBoxFlat.new()
	_fish_card_rarity_sb.bg_color = Color("#dff6ee")
	_fish_card_rarity_sb.border_color = Color("#2e8b6f")
	_fish_card_rarity_sb.set_border_width_all(1)
	_fish_card_rarity_sb.set_corner_radius_all(6)
	_fish_card_rarity_sb.content_margin_left = 8
	_fish_card_rarity_sb.content_margin_right = 8
	_fish_card_rarity_sb.content_margin_top = 2
	_fish_card_rarity_sb.content_margin_bottom = 2
	_fish_card_rarity_panel.add_theme_stylebox_override("panel", _fish_card_rarity_sb)
	badges_row.add_child(_fish_card_rarity_panel)

	_fish_card_rarity_lbl = PopuhovoTheme.make_label("обычный", 12, Color("#1c634d"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_fish_card_rarity_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fish_card_rarity_panel.add_child(_fish_card_rarity_lbl)

	_fish_card_new_panel = PanelContainer.new()
	_fish_card_new_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var new_sb := StyleBoxFlat.new()
	new_sb.bg_color = Color("#fff0b3")
	new_sb.border_color = Color("#d8941c")
	new_sb.set_border_width_all(2)
	new_sb.set_corner_radius_all(6)
	new_sb.content_margin_left = 8
	new_sb.content_margin_right = 8
	new_sb.content_margin_top = 2
	new_sb.content_margin_bottom = 2
	_fish_card_new_panel.add_theme_stylebox_override("panel", new_sb)
	badges_row.add_child(_fish_card_new_panel)

	_fish_card_new_lbl = PopuhovoTheme.make_label("★ НОВАЯ НАХОДКА!", 12, Color("#8a5004"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_fish_card_new_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fish_card_new_panel.add_child(_fish_card_new_lbl)

	_fish_card_bonus = PopuhovoTheme.make_label("+8 к пушистости", 12, Color("#2c6a38"), HORIZONTAL_ALIGNMENT_RIGHT, false, true)
	_fish_card_bonus.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fish_card_bonus.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	badges_row.add_child(_fish_card_bonus)

	_fish_card_name = PopuhovoTheme.make_label("Росистый карпик", 20, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_LEFT, true)
	_fish_card_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_col.add_child(_fish_card_name)

	_fish_card_lore = PopuhovoTheme.make_label("", 13, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT)
	_fish_card_lore.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fish_card_lore.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card_col.add_child(_fish_card_lore)

	var recast_hint := PopuhovoTheme.make_label("Кликни по воде или нажми Space, чтобы угостить рыбок ещё раз!", 12, Color("#6b4a26"), HORIZONTAL_ALIGNMENT_LEFT, false, true)
	recast_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_col.add_child(recast_hint)

	# Bottom 4-Card Water Treasures Strip for the active spot
	_fish_strip = GridContainer.new()
	_fish_strip.columns = 4
	_fish_strip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fish_strip.add_theme_constant_override("h_separation", 8)
	_fish_strip.add_theme_constant_override("v_separation", 6)
	box.add_child(_fish_strip)

	_set_fishing_spot("pond")
	return box


func _set_fishing_spot(spot: String) -> void:
	var target_spot: String = "shore" if spot == "shore" else "pond"
	_fish_spot = target_spot
	if _fish_canvas != null:
		_fish_canvas.spot_id = _fish_spot
		_fish_canvas.notice_timer = 0.0
		_fish_canvas.notice_text = ""
	_reset_fishing_idle()
	_refresh_fishing_hud()
	_refresh_fishing_strip()


func _reset_fishing_idle() -> void:
	_fish_state = "idle"
	_fish_wait_elapsed = 0.0
	_fish_bite_remaining = 0.0
	if _fish_catch_card != null:
		_fish_catch_card.visible = false
	if _fish_canvas != null:
		_fish_canvas.reset_idle()
	_refresh_fishing_hud()


func _on_fishing_water_clicked(click_pos: Vector2) -> void:
	if _active_mode != "water_fishing":
		return
	match _fish_state:
		"idle", "caught":
			_start_fishing_cast(click_pos)
		"waiting":
			if _fish_wait_elapsed >= 0.16:
				_handle_fishing_early_pull()
		"bite":
			_complete_fishing_catch()


func _on_fishing_primary_action() -> void:
	if _active_mode != "water_fishing":
		return
	match _fish_state:
		"idle", "caught":
			var w: float = maxf(_fish_canvas.size.x, 760.0) if _fish_canvas != null else 760.0
			var h: float = maxf(_fish_canvas.size.y, 286.0) if _fish_canvas != null else 286.0
			var auto_pt := Vector2(w * randf_range(0.42, 0.62), h * randf_range(0.46, 0.60))
			_start_fishing_cast(auto_pt)
		"waiting":
			if _fish_wait_elapsed >= 0.16:
				_handle_fishing_early_pull()
		"bite":
			_complete_fishing_catch()


func _start_fishing_cast(target_pos: Vector2) -> void:
	_fish_state = "waiting"
	_fish_wait_elapsed = 0.0
	_fish_wait_duration = randf_range(FISHING_WAIT_MIN, FISHING_WAIT_MAX)
	_fish_bite_remaining = 0.0
	if _fish_catch_card != null:
		_fish_catch_card.visible = false
	if _fish_canvas != null:
		_fish_canvas.start_cast(target_pos, _fish_wait_duration)
	AudioSystem.play_water_splash()
	AudioSystem.play_bubble_pop()
	_refresh_fishing_hud()


func _handle_fishing_early_pull() -> void:
	_fish_state = "idle"
	_fish_wait_elapsed = 0.0
	_fish_bite_remaining = 0.0
	if _fish_canvas != null:
		_fish_canvas.trigger_spook_ripple()
		_fish_canvas.reset_idle()
		_fish_canvas.show_notice("Ой, спугнули! Попробуй ещё раз", 2.4)
	AudioSystem.play_water_splash()
	_refresh_fishing_hud()


func _roll_water_treasure_for_spot(spot: String) -> Dictionary:
	var candidates: Array[Dictionary] = FluffSystem.get_water_treasures_for_spot(spot)
	if candidates.is_empty():
		return {}
	var total_w: float = 0.0
	var weights: Array[float] = []
	for entry: Dictionary in candidates:
		var tid: String = str(entry.get("id", ""))
		var w_val: float = maxf(1.0, float(entry.get("weight", 20)))
		# Friendly pity boost toward uncaught treasures so players can enjoyably complete all 8
		if not FluffSystem.caught_water_treasures.has(tid):
			w_val *= 2.6
		weights.append(w_val)
		total_w += w_val
	var roll: float = randf() * total_w
	var acc: float = 0.0
	for i in range(candidates.size()):
		acc += weights[i]
		if roll <= acc:
			return candidates[i]
	return candidates[candidates.size() - 1]


func _complete_fishing_catch() -> void:
	var chosen: Dictionary = _roll_water_treasure_for_spot(_fish_spot)
	if chosen.is_empty():
		_reset_fishing_idle()
		return
	var tid: String = str(chosen.get("id", ""))
	var is_new: bool = FluffSystem.record_caught_water_treasure(tid)
	_present_caught_treasure(chosen, is_new)
	var rarity: String = str(chosen.get("rarity", "обычный"))
	if is_new or rarity == "легендарный":
		AudioSystem.play_water_treasure_catch()
		AudioSystem.play_celebrate_chord()
	else:
		AudioSystem.play_water_treasure_catch()
	_refresh_fishing_hud()
	_refresh_fishing_strip()


func _present_caught_treasure(def: Dictionary, is_new: bool) -> void:
	_fish_state = "caught"
	_fish_wait_elapsed = 0.0
	_fish_bite_remaining = 0.0
	var tid: String = str(def.get("id", ""))
	var tname: String = str(def.get("name", tid))
	var rarity: String = str(def.get("rarity", "обычный"))
	var lore: String = str(def.get("lore_note", def.get("desc", "")))
	var bonus: int = int(def.get("fluff_bonus", 8))
	var pal: Dictionary = _get_rarity_palette(rarity)

	if _fish_canvas != null:
		_fish_canvas.trigger_catch_celebration(pal.get("accent", Color("#ffd859")) as Color)

	if _fish_catch_card != null:
		_fish_catch_card_sb.border_color = pal.get("card_border", Color("d89a28")) as Color
		_fish_card_rarity_sb.bg_color = pal.get("bg", Color("#dff6ee")) as Color
		_fish_card_rarity_sb.border_color = pal.get("border", Color("#2e8b6f")) as Color
		_fish_card_rarity_lbl.text = rarity.capitalize()
		_fish_card_rarity_lbl.add_theme_color_override("font_color", pal.get("text", Color("#1c634d")) as Color)
		_fish_card_new_panel.visible = is_new
		_fish_card_name.text = tname
		_fish_card_lore.text = lore
		_fish_card_bonus.text = "+%d к пушистости" % bonus
		var icon_tex: Texture2D = TEX_WT_ICONS.get(tid, null) as Texture2D
		if icon_tex == null:
			var ipath: String = str(def.get("icon", ""))
			if not ipath.is_empty() and ResourceLoader.exists(ipath):
				icon_tex = load(ipath) as Texture2D
		_fish_card_icon.texture = icon_tex
		_fish_catch_card.visible = true


func debug_show_catch_preview(treasure_id: String) -> void:
	var def: Dictionary = FluffSystem.get_water_treasure_def(treasure_id)
	if def.is_empty():
		var spot_list: Array[Dictionary] = FluffSystem.get_water_treasures_for_spot(_fish_spot)
		if spot_list.is_empty():
			return
		def = spot_list[0]
	var spot: String = str(def.get("spot", "pond"))
	if _active_mode != "water_fishing":
		_switch_mode("water_fishing")
	_set_fishing_spot(spot)
	var tid: String = str(def.get("id", ""))
	var is_new: bool = not FluffSystem.caught_water_treasures.has(tid)
	_present_caught_treasure(def, is_new)
	_refresh_fishing_hud()
	_refresh_fishing_strip()


func _step_fishing(delta: float) -> void:
	if _fish_canvas == null:
		return
	_fish_canvas.clock = _clock
	if _fish_state == "waiting":
		_fish_wait_elapsed += delta
		_fish_canvas.wait_elapsed = _fish_wait_elapsed
		if _fish_wait_elapsed >= _fish_wait_duration:
			_fish_state = "bite"
			_fish_bite_remaining = FISHING_BITE_WINDOW
			_fish_canvas.trigger_bite()
			AudioSystem.play_water_splash()
			AudioSystem.play_bubble_pop()
			_refresh_fishing_hud()
	elif _fish_state == "bite":
		_fish_bite_remaining = maxf(0.0, _fish_bite_remaining - delta)
		_fish_canvas.bite_remaining = _fish_bite_remaining
		if _fish_bite_remaining <= 0.0:
			_fish_state = "idle"
			_fish_canvas.reset_idle()
			_fish_canvas.show_notice("Карпик уплыл играть к кувшинкам… Попробуй ещё раз!", 2.4)
			_refresh_fishing_hud()
	_fish_canvas.step(delta)


func _refresh_fishing_hud() -> void:
	if _fish_pond_btn != null:
		_fish_pond_btn.modulate = Color(1.0, 0.96, 0.78, 1.0) if _fish_spot == "pond" else Color(0.86, 0.82, 0.78, 0.88)
	if _fish_shore_btn != null:
		_fish_shore_btn.modulate = Color(1.0, 0.96, 0.78, 1.0) if _fish_spot == "shore" else Color(0.86, 0.82, 0.78, 0.88)
	if _fish_count_lbl != null:
		var found: int = FluffSystem.caught_water_treasures.size()
		var total: int = FluffSystem.WATER_TREASURES.size()
		_fish_count_lbl.text = "Найдено: %d / %d" % [found, total]
		_fish_count_lbl.add_theme_color_override("font_color", Color("256828") if found >= total and total > 0 else PopuhovoTheme.INK_DARK)
	if _fish_action_btn != null:
		match _fish_state:
			"idle":
				_fish_action_btn.text = "Опустить угощение"
				_fish_action_btn.modulate = Color.WHITE
			"waiting":
				_fish_action_btn.text = "Ждём плеска…"
				_fish_action_btn.modulate = Color(0.92, 0.94, 0.98, 0.95)
			"bite":
				_fish_action_btn.text = "★ Угостить и взять дар!"
				_fish_action_btn.modulate = Color(1.0, 0.94, 0.56, 1.0)
			"caught":
				_fish_action_btn.text = "Опустить угощение"
				_fish_action_btn.modulate = Color(0.94, 1.0, 0.90, 1.0)


func _refresh_fishing_strip() -> void:
	if _fish_strip == null:
		return
	for ch in _fish_strip.get_children():
		ch.queue_free()

	var spot_treasures: Array[Dictionary] = FluffSystem.get_water_treasures_for_spot(_fish_spot)
	for def: Dictionary in spot_treasures:
		var tid: String = str(def.get("id", ""))
		var tname: String = str(def.get("name", tid))
		var rarity: String = str(def.get("rarity", "обычный"))
		var desc: String = str(def.get("desc", ""))
		var caught: bool = FluffSystem.caught_water_treasures.has(tid)
		var pal: Dictionary = _get_rarity_palette(rarity)

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.tooltip_text = ("%s (%s) — %s" % [tname, rarity, desc]) if caught else ("Неизвестное сокровище (%s)" % rarity)
		var c_sb := StyleBoxFlat.new()
		c_sb.bg_color = Color(0.985, 0.962, 0.905, 1.0) if caught else Color(0.90, 0.87, 0.83, 0.86)
		c_sb.border_color = (pal.get("card_border", Color("b59068")) as Color) if caught else Color("9e9488")
		c_sb.set_border_width_all(2)
		c_sb.set_corner_radius_all(8)
		c_sb.content_margin_left = 8
		c_sb.content_margin_right = 8
		c_sb.content_margin_top = 6
		c_sb.content_margin_bottom = 6
		card.add_theme_stylebox_override("panel", c_sb)
		_fish_strip.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		card.add_child(row)

		var ico_wrap := PanelContainer.new()
		ico_wrap.custom_minimum_size = Vector2(40, 40)
		ico_wrap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var i_sb := StyleBoxFlat.new()
		i_sb.bg_color = (pal.get("bg", Color("#dff6ee")) as Color) if caught else Color(0.80, 0.77, 0.73, 0.90)
		i_sb.border_color = (pal.get("border", Color("#2e8b6f")) as Color) if caught else Color("a59a8e")
		i_sb.set_border_width_all(1)
		i_sb.set_corner_radius_all(6)
		i_sb.content_margin_left = 3
		i_sb.content_margin_right = 3
		i_sb.content_margin_top = 3
		i_sb.content_margin_bottom = 3
		ico_wrap.add_theme_stylebox_override("panel", i_sb)
		row.add_child(ico_wrap)

		var ico := TextureRect.new()
		ico.custom_minimum_size = Vector2(32, 32)
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var icon_tex: Texture2D = TEX_WT_ICONS.get(tid, null) as Texture2D
		if icon_tex == null:
			var ipath: String = str(def.get("icon", ""))
			if not ipath.is_empty() and ResourceLoader.exists(ipath):
				icon_tex = load(ipath) as Texture2D
		ico.texture = icon_tex
		ico.modulate = Color.WHITE if caught else Color(0.14, 0.16, 0.20, 0.42)
		ico_wrap.add_child(ico)

		var tcol := VBoxContainer.new()
		tcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tcol.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		tcol.add_theme_constant_override("separation", 2)
		row.add_child(tcol)

		var nl := PopuhovoTheme.make_label(tname if caught else "???", 12, PopuhovoTheme.INK_DARK if caught else PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, caught)
		nl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		tcol.add_child(nl)

		var rl := PopuhovoTheme.make_label(
			rarity.capitalize() if caught else ("Секрет · %s" % rarity),
			11,
			(pal.get("text", PopuhovoTheme.INK_MUTED) as Color) if caught else PopuhovoTheme.INK_MUTED,
			HORIZONTAL_ALIGNMENT_LEFT,
			false,
			caught
		)
		tcol.add_child(rl)


# ==============================================================================
# MODE E: MULTI-LEVEL PUHOVIK TOWER STACKING («МНОГОУРОВНЕВЫЙ ПОПУХОВИК»)
# ==============================================================================

func _get_puhovik_best_height() -> int:
	var best: int = int(FluffSystem.minigame_best_scores.get("puhovik_stack", 0))
	var alt_v: Variant = FluffSystem.get("puhovik_best_height")
	if alt_v != null:
		best = maxi(best, int(alt_v))
	return best


func _get_puhovik_nomination(height: int) -> String:
	if height >= 12:
		return "«Легенда Пуховой Башни до самых звёзд!»"
	if height >= 9:
		return "«Самая высокая башенка пуха!»"
	if height >= 6:
		return "«Мастер равновесия!»"
	if height >= 4:
		return "«Архитектор мягкого облачка!»"
	if height >= 2:
		return "«Самые уютные обнимашки башенкой!»"
	return "«Самая мягкая посадка на мох!»"


func _format_buttons_word(n: int) -> String:
	var mod100: int = n % 100
	var mod10: int = n % 10
	if mod100 >= 11 and mod100 <= 14:
		return "Радужных пуговок"
	if mod10 == 1:
		return "Радужная пуговка"
	if mod10 >= 2 and mod10 <= 4:
		return "Радужные пуговки"
	return "Радужных пуговок"


func _build_puhovik_panel() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.add_theme_constant_override("separation", 8)

	# Top bar: cozy title + Rainbow Buttons pill + instant replay button
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 10)
	box.add_child(top_bar)

	var sub_lbl := PopuhovoTheme.make_label("Многоуровневый попуховик — складывайте пушистую башенку на мховой подушке!", 14, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	sub_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sub_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	top_bar.add_child(sub_lbl)

	var btn_pill := PanelContainer.new()
	btn_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var bp_sb := StyleBoxFlat.new()
	bp_sb.bg_color = Color(0.985, 0.950, 0.875, 1.0)
	bp_sb.border_color = Color("cfa968")
	bp_sb.set_border_width_all(2)
	bp_sb.set_corner_radius_all(8)
	bp_sb.content_margin_left = 8
	bp_sb.content_margin_right = 10
	bp_sb.content_margin_top = 4
	bp_sb.content_margin_bottom = 4
	btn_pill.add_theme_stylebox_override("panel", bp_sb)
	top_bar.add_child(btn_pill)

	var bp_row := HBoxContainer.new()
	bp_row.add_theme_constant_override("separation", 5)
	btn_pill.add_child(bp_row)

	var bp_ico := TextureRect.new()
	bp_ico.texture = TEX_RAINBOW_BUTTON
	bp_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bp_ico.custom_minimum_size = Vector2(20, 20)
	bp_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bp_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bp_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bp_row.add_child(bp_ico)

	_puhovik_buttons_lbl = PopuhovoTheme.make_label("Пуговок: 0", 14, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	bp_row.add_child(_puhovik_buttons_lbl)

	_puhovik_replay_btn = _make_compact_btn("✦ Сыграть ещё", null, 13, Vector2(138, 36), 12)
	_puhovik_replay_btn.pressed.connect(_start_puhovik_round)
	top_bar.add_child(_puhovik_replay_btn)

	# Stage Frame (dark-oak wood frame around the snowy-meadow stacking canvas)
	var stage_frame := PanelContainer.new()
	stage_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stage_frame.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(8, 8))
	box.add_child(stage_frame)

	var stage_holder := Control.new()
	stage_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage_frame.add_child(stage_holder)

	_puhovik_stage = PuhovikStageCanvas.new()
	_puhovik_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_puhovik_stage.stage_clicked.connect(_on_puhovik_primary_action)
	_puhovik_stage.popushok_landed.connect(_on_puhovik_landed)
	_puhovik_stage.round_finished.connect(_on_puhovik_round_finished)
	stage_holder.add_child(_puhovik_stage)

	# Celebratory Cozy Round-End Overlay Card (zero harsh failure — every player wins a canon nomination!)
	var res_center := CenterContainer.new()
	res_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	res_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage_holder.add_child(res_center)

	_puhovik_result_card = PanelContainer.new()
	_puhovik_result_card.visible = false
	_puhovik_result_card.custom_minimum_size = Vector2(510, 0)
	var r_sb := StyleBoxFlat.new()
	r_sb.bg_color = Color(0.995, 0.968, 0.898, 0.97)
	r_sb.border_color = Color("#d89624")
	r_sb.set_border_width_all(3)
	r_sb.set_corner_radius_all(12)
	r_sb.shadow_color = Color(0.06, 0.04, 0.08, 0.45)
	r_sb.shadow_size = 12
	r_sb.content_margin_left = 22
	r_sb.content_margin_right = 22
	r_sb.content_margin_top = 14
	r_sb.content_margin_bottom = 14
	_puhovik_result_card.add_theme_stylebox_override("panel", r_sb)
	res_center.add_child(_puhovik_result_card)

	var res_col := VBoxContainer.new()
	res_col.alignment = BoxContainer.ALIGNMENT_CENTER
	res_col.add_theme_constant_override("separation", 7)
	_puhovik_result_card.add_child(res_col)

	_puhovik_res_title_lbl = PopuhovoTheme.make_label("Пуфф! Мягкая посадка!", 22, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, true)
	res_col.add_child(_puhovik_res_title_lbl)

	var nom_pill := PanelContainer.new()
	var nom_sb := StyleBoxFlat.new()
	nom_sb.bg_color = Color("#fff0bc")
	nom_sb.border_color = Color("#d8921c")
	nom_sb.set_border_width_all(2)
	nom_sb.set_corner_radius_all(8)
	nom_sb.content_margin_left = 12
	nom_sb.content_margin_right = 12
	nom_sb.content_margin_top = 5
	nom_sb.content_margin_bottom = 5
	nom_pill.add_theme_stylebox_override("panel", nom_sb)
	res_col.add_child(nom_pill)

	_puhovik_res_nom_lbl = PopuhovoTheme.make_label("1-е место · «Мастер равновесия!»", 15, Color("#703c04"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_puhovik_res_nom_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nom_pill.add_child(_puhovik_res_nom_lbl)

	var stats_row := HBoxContainer.new()
	stats_row.alignment = BoxContainer.ALIGNMENT_CENTER
	stats_row.add_theme_constant_override("separation", 10)
	res_col.add_child(stats_row)

	_puhovik_res_stats_lbl = PopuhovoTheme.make_label("Высота башенки: 0 · Рекорд: 0", 15, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, false, true)
	stats_row.add_child(_puhovik_res_stats_lbl)

	_puhovik_res_new_best_pill = PanelContainer.new()
	_puhovik_res_new_best_pill.visible = false
	var nb_sb := StyleBoxFlat.new()
	nb_sb.bg_color = Color("#dff6ee")
	nb_sb.border_color = Color("#2e8b6f")
	nb_sb.set_border_width_all(2)
	nb_sb.set_corner_radius_all(6)
	nb_sb.content_margin_left = 8
	nb_sb.content_margin_right = 8
	nb_sb.content_margin_top = 2
	nb_sb.content_margin_bottom = 2
	_puhovik_res_new_best_pill.add_theme_stylebox_override("panel", nb_sb)
	stats_row.add_child(_puhovik_res_new_best_pill)

	var nb_lbl := PopuhovoTheme.make_label("★ НОВЫЙ РЕКОРД!", 12, Color("#1c634d"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	_puhovik_res_new_best_pill.add_child(nb_lbl)

	var rew_center := CenterContainer.new()
	res_col.add_child(rew_center)

	var rew_row := HBoxContainer.new()
	rew_row.add_theme_constant_override("separation", 6)
	rew_center.add_child(rew_row)

	var rew_ico := TextureRect.new()
	rew_ico.texture = TEX_RAINBOW_BUTTON
	rew_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rew_ico.custom_minimum_size = Vector2(24, 24)
	rew_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rew_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rew_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rew_row.add_child(rew_ico)

	_puhovik_res_reward_lbl = PopuhovoTheme.make_label("+1 Радужная пуговка", 15, Color("#2c6a38"), HORIZONTAL_ALIGNMENT_CENTER, false, true)
	rew_row.add_child(_puhovik_res_reward_lbl)

	var card_btn_center := CenterContainer.new()
	res_col.add_child(card_btn_center)

	var card_replay_btn := PopuhovoTheme.make_button("✦ Сыграть ещё", "", 15, Vector2(210, 42), 24)
	card_replay_btn.pressed.connect(_start_puhovik_round)
	card_btn_center.add_child(card_replay_btn)

	# Bottom action bar: Current swinging Popushok info + Drop / Replay button
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 12)
	box.add_child(foot)

	_puhovik_next_lbl = PopuhovoTheme.make_label("На облачке: Клубничный попушок · Проигравших нет!", 14, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_LEFT, false, true)
	_puhovik_next_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_puhovik_next_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	foot.add_child(_puhovik_next_lbl)

	_puhovik_action_btn = PopuhovoTheme.make_button("Поставить попушка! [Space]", "", 14, Vector2(266, 40), 22)
	_puhovik_action_btn.pressed.connect(_on_puhovik_primary_action)
	foot.add_child(_puhovik_action_btn)

	return box


func _start_puhovik_round() -> void:
	_puhovik_height = 0
	_puhovik_finished = false
	_puhovik_finish_grace = 0.0
	if _puhovik_result_card != null:
		_puhovik_result_card.visible = false
	if _puhovik_stage != null:
		_puhovik_stage.reset_round(_get_puhovik_best_height())
	_refresh_puhovik_hud()


func _on_puhovik_primary_action() -> void:
	if _active_mode != "puhovik_stack" or _puhovik_stage == null:
		return
	if _puhovik_finished:
		if _puhovik_finish_grace <= 0.0:
			_start_puhovik_round()
		return
	if _puhovik_stage.trigger_drop():
		if AudioSystem.has_method("_push_tone"):
			AudioSystem._push_tone(480.0, 360.0, 0.07, 0.09, "sine")


func _on_puhovik_landed(height: int, is_perfect: bool) -> void:
	_puhovik_height = height
	var landed_cidx: int = height - 1
	if _puhovik_stage != null and not _puhovik_stage.stack.is_empty():
		var top_e: Dictionary = _puhovik_stage.stack[_puhovik_stage.stack.size() - 1]
		landed_cidx = int(top_e.get("color_idx", height - 1))
	var landed_pal: Dictionary = PUHOVIK_PALETTES[posmod(landed_cidx, PUHOVIK_PALETTES.size())]
	var sp_id: String = str(landed_pal.get("species", "player_baby"))
	AudioSystem.play_chirp(sp_id)
	var note_idx: int = mini(height - 1, PUHOVIK_SCALE_FREQS.size() - 1)
	var freq: float = PUHOVIK_SCALE_FREQS[maxi(0, note_idx)]
	if AudioSystem.has_method("play_flute_note"):
		AudioSystem.play_flute_note(freq, 0.24, 0.17)
		if is_perfect:
			AudioSystem.play_flute_note(freq * 1.5, 0.28, 0.12)
	elif AudioSystem.has_method("_push_tone"):
		AudioSystem._push_tone(freq, freq * 1.02, 0.16, 0.16, "sine")
	_refresh_puhovik_hud()


func _on_puhovik_round_finished(height: int) -> void:
	_puhovik_height = height
	_puhovik_finished = true
	_puhovik_finish_grace = 0.45

	var prev_best: int = _get_puhovik_best_height()
	var is_new_best: bool = height > prev_best and height > 0

	var btns_var_before: Variant = FluffSystem.get("rainbow_buttons")
	var btns_before: int = int(btns_var_before) if btns_var_before != null else 0
	var awarded_buttons: int = 0

	if FluffSystem.has_method("record_puhovik_score"):
		var res: Variant = FluffSystem.call("record_puhovik_score", height)
		if typeof(res) == TYPE_DICTIONARY:
			var rd := res as Dictionary
			awarded_buttons = int(rd.get("buttons", rd.get("reward_buttons", 0)))

	FluffSystem.record_minigame_score("puhovik_stack", height)

	var btns_var_after: Variant = FluffSystem.get("rainbow_buttons")
	var btns_after: int = int(btns_var_after) if btns_var_after != null else btns_before
	if btns_after > btns_before:
		awarded_buttons = btns_after - btns_before
	elif awarded_buttons <= 0:
		awarded_buttons = clampi(1 + int(floor(float(height) / 3.0)), 1, 5)
		if FluffSystem.has_method("add_rainbow_buttons"):
			FluffSystem.add_rainbow_buttons(awarded_buttons)

	var final_best: int = maxi(_get_puhovik_best_height(), height)
	if _puhovik_stage != null:
		_puhovik_stage.best_height = final_best

	var nom: String = _get_puhovik_nomination(height)
	if _puhovik_res_title_lbl != null:
		_puhovik_res_title_lbl.text = "Пуфф! Мягкая посадка!"
	if _puhovik_res_nom_lbl != null:
		_puhovik_res_nom_lbl.text = "1-е место · %s" % nom
	if _puhovik_res_stats_lbl != null:
		_puhovik_res_stats_lbl.text = "Высота башенки: %d · Рекорд: %d" % [height, final_best]
	if _puhovik_res_new_best_pill != null:
		_puhovik_res_new_best_pill.visible = is_new_best
	if _puhovik_res_reward_lbl != null:
		_puhovik_res_reward_lbl.text = "+%d %s" % [awarded_buttons, _format_buttons_word(awarded_buttons)]
	if _puhovik_result_card != null:
		_puhovik_result_card.visible = true

	if height >= 4:
		AudioSystem.play_celebrate_chord()
	else:
		AudioSystem.play_berry_pick()
	_refresh_puhovik_hud()


func _step_puhovik(delta: float) -> void:
	if _puhovik_stage == null:
		return
	if _puhovik_finish_grace > 0.0:
		_puhovik_finish_grace = maxf(0.0, _puhovik_finish_grace - delta)
	_puhovik_stage.step(delta)
	if _puhovik_stage.cur_color_idx != _puhovik_last_label_idx or _puhovik_finished != _puhovik_last_finished:
		_refresh_puhovik_hud()


func _refresh_puhovik_hud() -> void:
	var btns_v: Variant = FluffSystem.get("rainbow_buttons")
	var btns_cnt: int = int(btns_v) if btns_v != null else 0
	if _puhovik_buttons_lbl != null:
		_puhovik_buttons_lbl.text = "Пуговок: %d" % btns_cnt
	if _puhovik_next_lbl != null and _puhovik_stage != null:
		_puhovik_last_label_idx = _puhovik_stage.cur_color_idx
		_puhovik_last_finished = _puhovik_finished
		if _puhovik_finished:
			_puhovik_next_lbl.text = "Каждый попушок занял 1-е место! Нажмите «Сыграть ещё» или Space."
		else:
			var pal: Dictionary = _puhovik_stage.get_current_palette()
			var cname: String = str(pal.get("name", "Пушистый попушок"))
			_puhovik_next_lbl.text = "На облачке: %s · Ловите центр для «Идеально! Мух!»" % cname
	if _puhovik_action_btn != null:
		_puhovik_action_btn.text = "✦ Сыграть ещё [Space]" if _puhovik_finished else "Поставить попушка! [Space]"


func _process(delta: float) -> void:
	if not visible:
		return
	_clock += delta
	if _active_mode == "puhraoke":
		_step_puhraoke(delta)
	elif _active_mode == "moth_catch":
		_step_moth_pond(delta)
		for entry in _moth_badge_items:
			var icon: MothIconControl = entry["icon"]
			if icon != null and icon.caught:
				icon.clock = _clock
				icon.queue_redraw()
	elif _active_mode == "water_fishing":
		_step_fishing(delta)
	elif _active_mode == "puhovik_stack":
		_step_puhovik(delta)
