class_name LilacDatesModal
extends CanvasLayer

## «Свидания в сирени» — Cozy 16-bit twilight romantic choice vignette modal
## for all 4 canonical Popuhovo couples under the blooming lilac arch:
##   1. Лечебный попух ♥ Огненный попух (takashi_fire)
##   2. Клубничный ♥ Черничный (strawberry_blueberry)
##   3. Суетун ♥ Внимун (suetun_vnimun)
##   4. Солнечный ♥ Полуночный (solar_midnight)

const BASE_MODAL_SIZE := Vector2(920.0, 590.0)
const STAGE_SIZE := Vector2(468.0, 174.0)

const PATH_WING_BANNER_BG := "res://assets/original/ui/museum_wing_banner_bg.png"
const PATH_BTN_GOLD_NORMAL := "res://assets/original/ui/museum_btn_gold_normal.png"
const PATH_BTN_GOLD_HOVER := "res://assets/original/ui/museum_btn_gold_hover.png"
const PATH_BTN_PARCH_NORMAL := "res://assets/original/ui/ui_btn_parchment_normal.png"
const PATH_BTN_PARCH_HOVER := "res://assets/original/ui/ui_btn_parchment_hover.png"
const PATH_CARD_WOOD := "res://assets/original/ui/ui_card_frame_wood.png"
const PATH_CARD_GOLD := "res://assets/original/ui/ui_card_frame_gold.png"
const PATH_PORTRAIT_FRAME_GOLD := "res://assets/original/ui/ui_flock_portrait_frame_gold.png"
const PATH_LILAC_BG := "res://assets/original/ui/lilac_date_bg.png"
const PATH_ICON_LILAC := "res://assets/original/ui/emotes/emote_lilac.png"
const PATH_ICON_BUTTON := "res://assets/original/icons/icon_rainbow_button.png"

const COUPLE_ORDER: Array[String] = [
	"takashi_fire",
	"strawberry_blueberry",
	"suetun_vnimun",
	"solar_midnight",
]

const COUPLES_DATA: Dictionary = {
	"takashi_fire": {
		"id": "takashi_fire",
		"pill_label": "Лечебный ♥ Огненный",
		"title": "Лечебный ♥ Огненный попух",
		"left_name": "Лечебный попух",
		"left_role": "Тихий целитель",
		"left_species": "healer_popuh",
		"left_portrait": "res://assets/original/ui/portrait_healer_popuh.png",
		"left_tint": Color.WHITE,
		"right_name": "Огненный",
		"right_role": "Тёплая искорка",
		"right_species": "fire_popuh",
		"right_portrait": "res://assets/original/ui/portrait_fire_popuh.png",
		"right_tint": Color.WHITE,
		"aura_left": Color("#a4d8e8"),
		"aura_right": Color("#ff9854"),
		"beats": [
			{
				"heading": "Сцена 1 из 3 · Чай с корицей под сиренью",
				"prompt": "Лечебный попух аккуратно достаёт из травяной сумки фарфоровый термос, а Огненный чуть смущённо прячет искру на макушке, чтобы не обжечь нежные кисти сирени.",
				"choices": [
					{
						"label": "Налить обоим тёплого чая с корицей и мёдом",
						"reply": "Огненный греет лапки о чашку, а Лечебный попух впервые за весь вечер мягко улыбается: «С тобой даже самый тихий отвар становится солнечным».",
					},
					{
						"label": "Подогреть чайник крошечной ручной искоркой Огненного",
						"reply": "Над чашками поднимается золотой ароматный пар, и Лечебный попух бережно прикрывает Огненного крылышком от вечернего ветерка.",
					},
				],
			},
			{
				"heading": "Сцена 2 из 3 · Фонарики для светлячков",
				"prompt": "Над сиреневой скамейкой всходит луна, и в ветвях просыпаются робкие сумеречные светлячки. Как зажечь для пары идеальный вечерний свет?",
				"choices": [
					{
						"label": "Зажечь бумажные фонарики и позвать светлячков на огонёк",
						"reply": "Сотня маленьких огоньков кружится вокруг скамейки, отражаясь в голубых глазах Лечебного попуха и тёплом румянце Огненного.",
					},
					{
						"label": "Сплести для фонариков венок из душистой мяты и сирени",
						"reply": "Тёплый свет разливается по тропинке, пахнущей мятой и весной: «Настоящее лекарство от любой суеты», — шепчет Лечебный попух.",
					},
				],
			},
			{
				"heading": "Сцена 3 из 3 · Пятилистная веточка сирени",
				"prompt": "Под конец прогулки Огненный находит в кусте счастливый цветочек сирени с пятью лепестками и протягивает его Лечебному попуху.",
				"choices": [
					{
						"label": "Обменяться веточками сирени и загадать общее желание",
						"reply": "Лечебный попух бережно прячет сирень в свою травяную сумку, а Огненный счастливо жмурится, прислоняясь пушистым плечом к его боку.",
					},
					{
						"label": "Вплести цветок сирени рядом с огоньком на макушке",
						"reply": "Сирень мягко светится тёплым янтарём — и оба понимают, что этот тихий вечер останется в их сердце навсегда.",
					},
				],
			},
		],
		"epilogue": "Лечебный попух и Огненный долго сидят плечом к плечу под сиреневой аркой: терпкая корица, тёплое пламя и тихая нежность сплелись в самый уютный вечер Попухово!",
	},
	"strawberry_blueberry": {
		"id": "strawberry_blueberry",
		"pill_label": "Клубничный ♥ Черничный",
		"title": "Клубничный ♥ Черничный",
		"left_name": "Клубничный",
		"left_role": "Ягодный лучик",
		"left_species": "strawberry_popuh",
		"left_portrait": "res://assets/original/ui/portrait_strawberry_popuh.png",
		"left_tint": Color.WHITE,
		"right_name": "Черничный",
		"right_role": "Тихий поэт",
		"right_species": "blueberry_popuh",
		"right_portrait": "res://assets/original/ui/portrait_blueberry_popuh.png",
		"right_tint": Color.WHITE,
		"aura_left": Color("#ff9fc0"),
		"aura_right": Color("#7c7ee8"),
		"beats": [
			{
				"heading": "Сцена 1 из 3 · Корзинка сладких ягод",
				"prompt": "Под цветущей сиреневой аркой Клубничный весело кружит с розовым бантиком, а Черничный принёс плетёную корзинку с отборными лесными ягодами.",
				"choices": [
					{
						"label": "Устроить весёлую дегустацию клубники и черники вслепую",
						"reply": "Клубничный смеётся так звонко, что с ветки осыпаются лепестки, а Черничный старательно угадывает каждую ягодку — и ни разу не ошибается!",
					},
					{
						"label": "Собрать на скамейке ягодный букетик из двух оттенков",
						"reply": "Розовые и черничные ягодки рядом выглядят как маленькое чудо: «Прямо как мы вдвоём!» — радуется Клубничный.",
					},
				],
			},
			{
				"heading": "Сцена 2 из 3 · Стихи под полной луной",
				"prompt": "В небе зажигаются первые звёздочки, и Черничный робко достаёт черничный листок со свежими строчками, которые он сочинял всю неделю.",
				"choices": [
					{
						"label": "Прочесть стихотворение нараспев, глядя на звёзды",
						"reply": "Голос Черничного звучит чисто и тепло, а Клубничный замирает с сияющими глазками и тихо хлопает лапками после каждой рифмы.",
					},
					{
						"label": "Придумать вдвоём смешную финальную строчку",
						"reply": "Стихотворение заканчивается про лунный ягодный пирожок — и оба хохочут на всю сиреневую рощу, держась за крылышки!",
					},
				],
			},
			{
				"heading": "Сцена 3 из 3 · Созвездие двух ягод",
				"prompt": "Луна поднимается прямо над аркой, осыпая дорожку серебристым светом. Чем украсить финал этого сладкого свидания?",
				"choices": [
					{
						"label": "Отыскать на небе «Созвездие Ягодного Бантика»",
						"reply": "Черничный показывает лапкой на четыре яркие звёздочки, и Клубничный счастливо прижимается пушистой щёчкой к его плечу.",
					},
					{
						"label": "Станцевать тихий вальс среди падающих лепестков сирени",
						"reply": "Крылышки порхают в такт ночному ветерку, и сама сирень шелестит им нежную колыбельную.",
					},
				],
			},
		],
		"epilogue": "Клубничный и Черничный возвращаются по лунной тропинке, до сих пор напевая свои ягодные стихи: в Попухово нет дуэта слаще и дружнее!",
	},
	"suetun_vnimun": {
		"id": "suetun_vnimun",
		"pill_label": "Суетун ♥ Внимун",
		"title": "Суетун ♥ Внимун",
		"left_name": "Суетун",
		"left_role": "Срочный непоседа",
		"left_species": "suetun",
		"left_portrait": "res://assets/original/ui/portrait_snezhik_nostar.png",
		"left_tint": Color("#e4eeff"),
		"right_name": "Внимун",
		"right_role": "Чуткий созерцатель",
		"right_species": "vnimun",
		"right_portrait": "res://assets/original/ui/portrait_pine_snezhik.png",
		"right_tint": Color("#fff2dc"),
		"aura_left": Color("#9ec0f2"),
		"aura_right": Color("#f0c988"),
		"beats": [
			{
				"heading": "Сцена 1 из 3 · «Пять минут без блокнота!»",
				"prompt": "Суетун вбегает в сиреневую рощу со списком из четырнадцати срочных дел, но Внимун спокойно улыбается и мягко берет его за лапку у самой скамейки.",
				"choices": [
					{
						"label": "Спрятать блокнот Суетуна под шарфик Внимуна до утра",
						"reply": "Суетун сначала ахает: «А как же расписание?!», но через секунду выдыхает и с удивлением слышит, как сладко поют сверчки!",
					},
					{
						"label": "Записать первым пунктом: «Официально нюхать сирень!»",
						"reply": "Суетун торжественно ставит галочку, но тут же замирает от дивного аромата цветов, а Внимун смеётся по-доброму и тихо.",
					},
				],
			},
			{
				"heading": "Сцена 2 из 3 · Урок неспешного вдоха",
				"prompt": "Внимун показывает на крошечную росинку, блестящую на лепестке сирени: «Посмотри, Суетун, в ней отражается вся наша луна».",
				"choices": [
					{
						"label": "Посчитать вместе семь оттенков сиреневых сумерек",
						"reply": "Суетун перестаёт подпрыгивать и шёпотом перечисляет: «Лиловый, розовый, медовый… Внимун, как ты это всё замечаешь?!»",
					},
					{
						"label": "Укутаться вдвоём в один тёплый шерстяной плед",
						"reply": "Под тёплым пледом суета тает сама собой, и Суетун наконец-то доверчиво кладёт пушистую голову на плечо Внимуна.",
					},
				],
			},
			{
				"heading": "Сцена 3 из 3 · Заголовок не в газету",
				"prompt": "Вечер подходит к концу, и Суетун сияет так спокойно и счастливо, как никогда раньше. Какой секрет они оставят только для себя?",
				"choices": [
					{
						"label": "Признаться, что лучший вечер — никуда не спешить вдвоём",
						"reply": "Внимун нежно касается его ушка: «Вот это — действительно самая главная новость дня».",
					},
					{
						"label": "Пообещать возвращаться на эту скамейку каждую неделю",
						"reply": "Суетун обещает без всяких напоминалок: «Такое свидание я точно не забуду, даже без списка!»",
					},
				],
			},
		],
		"epilogue": "Впервые за целый сезон Суетун шёл домой медленно и с улыбкой, а Внимун берёг его лапку в своей — оказывается, сирень пахнет чудесно, когда успеваешь остановиться!",
	},
	"solar_midnight": {
		"id": "solar_midnight",
		"pill_label": "Солнечный ♥ Полуночный",
		"title": "Солнечный ♥ Полуночный",
		"left_name": "Солнечный",
		"left_role": "Лучик рассвета",
		"left_species": "solar_popuh",
		"left_portrait": "res://assets/original/ui/portrait_solar_popuh.png",
		"left_tint": Color.WHITE,
		"right_name": "Полуночный",
		"right_role": "Хранитель звёзд",
		"right_species": "midnight_popuh",
		"right_portrait": "res://assets/original/ui/turn3d/midnight_popuh_front34.png",
		"right_tint": Color.WHITE,
		"aura_left": Color("#ffd866"),
		"aura_right": Color("#6d7de6"),
		"beats": [
			{
				"heading": "Сцена 1 из 3 · Золотая минута встречи",
				"prompt": "Наступает то самое редкое мгновение между закатом и сумерками, когда последний луч Солнечного встречается с первым звёздным сиянием Полуночного под сиренью.",
				"choices": [
					{
						"label": "Подарить Полуночному тёплый лучик в хрустальном фонарике",
						"reply": "Полуночный бережно прижимает тёплый свет к груди: «Теперь даже самая глубокая полночь будет пахнуть твоим солнцем».",
					},
					{
						"label": "Укрыть Солнечного бархатной тенью звёздного крылышка",
						"reply": "Золотые перья Солнечного загораются мягким янтарём: «Только рядом с тобой вечер кажется таким уютным!»",
					},
				],
			},
			{
				"heading": "Сцена 2 из 3 · Дуэт рассвета и полуночи",
				"prompt": "Под полной луной сиреневые ветви тихо звенят на ветру, словно просят пару подарить роще особенный знак их союза.",
				"choices": [
					{
						"label": "Зажечь над аркой ленту золотисто-индигового сияния",
						"reply": "Золотой и сапфировый свет сплетаются над сиренью в нежную радугу сумерек — даже бабочки замирают от восторга!",
					},
					{
						"label": "Поделиться любимой историей дня и тайной звёздной ночи",
						"reply": "Солнечный рассказывает про тёплые луга, а Полуночный — про спящие созвездия; их голоса звучат как единая мелодия.",
					},
				],
			},
			{
				"heading": "Сцена 3 из 3 · Обещание до следующего заката",
				"prompt": "Звёзды сияют всё ярче, а золотая кайма горизонта ещё хранит тепло. Как Солнечный и Полуночный простятся до новой золотой минуты?",
				"choices": [
					{
						"label": "Коснуться крылышками и оставить сияющую искру на скамейке",
						"reply": "Над сиреневой скамейкой вспыхивает тёплое золотое сердечко, которое будет ждать их на каждом закате.",
					},
					{
						"label": "Загадать, чтобы день и ночь всегда встречались в Попухово",
						"reply": "Оба улыбаются под луной: пока над рощей цветёт сирень, свет и звёзды всегда найдут путь друг к другу.",
					},
				],
			},
		],
		"epilogue": "Золотой луч и звёздная полночь соединились под цветущей сиренью: над скамейкой ещё долго кружили сияющие искорки рассвета и сумерек!",
	},
}


# ==============================================================================
# CRISP LINEAR OVERLAY FOR BEAT PROGRESS & COUPLE STATUS ON THE LILAC STAGE
# ==============================================================================
class LilacStageTextLayer extends Control:
	var owner_stage: LilacStageCanvas

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func _draw() -> void:
		if owner_stage == null:
			return
		var w: float = size.x
		var h: float = size.y
		if w < 16.0 or h < 16.0:
			return
		var bold_font: Font = PopuhovoTheme.get_bold_font()
		if bold_font == null:
			return

		var st: LilacStageCanvas = owner_stage
		var pill_txt: String = ""
		var fill_col := Color(0.24, 0.13, 0.22, 0.88)
		var border_col := Color("#e8b662")
		var txt_col := Color("#fff2d4")
		if st.epilogue_mode:
			pill_txt = "♥ Свидание состоялось! ♥"
			fill_col = Color(0.36, 0.14, 0.28, 0.94)
			border_col = Color("#ffcf6b")
			txt_col = Color("#fff6cc")
		else:
			var hearts_str: String = ""
			for i in range(3):
				hearts_str += "♥ " if i < st.beat_index else "✦ "
			pill_txt = "%s  ·  Шаг %d из 3" % [hearts_str.strip_edges(), clampi(st.beat_index + 1, 1, 3)]

		var pw: float = 248.0
		var ph: float = 24.0
		var px: float = floorf((w - pw) * 0.5)
		var py: float = 8.0
		draw_rect(Rect2(px, py + 2.0, pw, ph), Color(0.06, 0.02, 0.06, 0.36))
		draw_rect(Rect2(px, py, pw, ph), fill_col)
		draw_rect(Rect2(px, py, pw, ph), Color(0.18, 0.08, 0.16, 0.96), false, 2.0)
		draw_rect(Rect2(px + 2.0, py + 2.0, pw - 4.0, ph - 4.0), border_col, false, 1.5)
		var base_y: float = py + ph * 0.5 + 4.2
		draw_string(bold_font, Vector2(px + 7.0, base_y + 1.0), pill_txt, HORIZONTAL_ALIGNMENT_CENTER, pw - 14.0, 12, Color(0.05, 0.01, 0.05, 0.85))
		draw_string(bold_font, Vector2(px + 6.0, base_y), pill_txt, HORIZONTAL_ALIGNMENT_CENTER, pw - 14.0, 12, txt_col)


# ==============================================================================
# ILLUSTRATED LILAC TWILIGHT BENCH STAGE WITH DRIFTING HEARTS & COUPLE SPRITES
# ==============================================================================
class LilacStageCanvas extends Control:
	var tex_bg: Texture2D
	var tex_left: Texture2D
	var tex_right: Texture2D
	var tint_left: Color = Color.WHITE
	var tint_right: Color = Color.WHITE
	var aura_left: Color = Color("#ffb6d2")
	var aura_right: Color = Color("#ffd87a")

	var clock: float = 0.0
	var beat_index: int = 0  # 0..2 while playing, 3 on epilogue
	var epilogue_mode: bool = false
	var drifting_hearts: Array[Dictionary] = []
	var petals: Array[Dictionary] = []
	var celebration_burst: Array[Dictionary] = []

	var _text_layer: LilacStageTextLayer

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		custom_minimum_size = STAGE_SIZE
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _ready() -> void:
		_text_layer = LilacStageTextLayer.new()
		_text_layer.owner_stage = self
		add_child(_text_layer)
		_seed_ambient()

	func _seed_ambient() -> void:
		drifting_hearts.clear()
		petals.clear()
		for i in range(10):
			drifting_hearts.append({
				"x": randf_range(0.18, 0.82),
				"y": randf_range(0.12, 0.86),
				"spd": randf_range(0.08, 0.16),
				"phase": randf_range(0.0, TAU),
				"size": randf_range(2.2, 3.8),
				"gold": (i % 3 == 0),
			})
		for i in range(14):
			petals.append({
				"x": randf_range(0.02, 0.98),
				"y": randf_range(0.04, 0.96),
				"vx": randf_range(0.03, 0.07),
				"vy": randf_range(0.04, 0.09),
				"phase": randf_range(0.0, TAU),
				"col": Color("#e4b4ff", 0.85) if (i % 2 == 0) else Color("#ffc6e0", 0.82),
			})

	func set_couple_visuals(
		left_tex: Texture2D,
		right_tex: Texture2D,
		l_tint: Color,
		r_tint: Color,
		l_aura: Color,
		r_aura: Color,
		cur_beat: int,
		is_epi: bool
	) -> void:
		tex_left = left_tex
		tex_right = right_tex
		tint_left = l_tint
		tint_right = r_tint
		aura_left = l_aura
		aura_right = r_aura
		beat_index = cur_beat
		epilogue_mode = is_epi
		queue_redraw()
		if _text_layer != null:
			_text_layer.queue_redraw()

	func trigger_heart_shower(big: bool) -> void:
		var w: float = maxf(size.x, STAGE_SIZE.x)
		var h: float = maxf(size.y, STAGE_SIZE.y)
		var count: int = 34 if big else 12
		var palette: Array[Color] = [
			Color("#ff78ab"),
			Color("#ffd866"),
			Color("#ffa6d0"),
			Color("#e0b2ff"),
			Color("#fff2b2"),
		]
		for i in range(count):
			var ang: float = randf_range(-PI * 0.92, -PI * 0.08)
			var spd: float = randf_range(44.0, 145.0) if big else randf_range(28.0, 82.0)
			var ox: float = w * 0.5 + randf_range(-62.0, 62.0)
			var oy: float = h * 0.58 + randf_range(-16.0, 14.0)
			var life: float = randf_range(1.1, 2.2) if big else randf_range(0.7, 1.3)
			celebration_burst.append({
				"pos": Vector2(ox, oy),
				"vel": Vector2(cos(ang) * spd, sin(ang) * spd),
				"life": life,
				"max_life": life,
				"size": randf_range(3.0, 5.2),
				"col": palette[i % palette.size()],
				"is_star": (i % 4 == 0),
			})

	func step_sim(delta: float) -> void:
		clock += delta
		for h_item: Dictionary in drifting_hearts:
			var ny: float = float(h_item.get("y", 0.5)) - float(h_item.get("spd", 0.1)) * delta
			if ny < 0.06:
				ny = 0.88
				h_item["x"] = randf_range(0.24, 0.76)
			h_item["y"] = ny
		for pt: Dictionary in petals:
			var px: float = float(pt.get("x", 0.5)) + float(pt.get("vx", 0.04)) * delta
			var py: float = float(pt.get("y", 0.5)) + float(pt.get("vy", 0.05)) * delta
			if px > 1.03:
				px = -0.02
			if py > 1.03:
				py = -0.02
			pt["x"] = px
			pt["y"] = py

		for idx in range(celebration_burst.size() - 1, -1, -1):
			var b: Dictionary = celebration_burst[idx]
			var life: float = float(b.get("life", 0.0)) - delta
			if life <= 0.0:
				celebration_burst.remove_at(idx)
				continue
			b["life"] = life
			var vel: Vector2 = b.get("vel", Vector2.ZERO) as Vector2
			vel.y += 28.0 * delta
			vel.x *= 0.985
			b["vel"] = vel
			b["pos"] = (b.get("pos", Vector2.ZERO) as Vector2) + vel * delta

		if epilogue_mode and randf() < delta * 4.5:
			trigger_heart_shower(false)

		queue_redraw()
		if _text_layer != null:
			_text_layer.queue_redraw()

	func _draw_pixel_heart(center: Vector2, u: float, col: Color) -> void:
		var cx: float = floorf(center.x)
		var cy: float = floorf(center.y)
		var s: float = maxf(1.0, floorf(u))
		draw_rect(Rect2(cx - 2.0 * s, cy - 2.0 * s, 2.0 * s, 2.0 * s), col)
		draw_rect(Rect2(cx + 1.0 * s, cy - 2.0 * s, 2.0 * s, 2.0 * s), col)
		draw_rect(Rect2(cx - 3.0 * s, cy - 1.0 * s, 7.0 * s, 2.0 * s), col)
		draw_rect(Rect2(cx - 2.0 * s, cy + 1.0 * s, 5.0 * s, 1.0 * s), col)
		draw_rect(Rect2(cx - 1.0 * s, cy + 2.0 * s, 3.0 * s, 1.0 * s), col)
		draw_rect(Rect2(cx, cy + 3.0 * s, 1.0 * s, 1.0 * s), col)

	func _draw_sparkle(center: Vector2, r: float, col: Color) -> void:
		SparkleFx.draw_star_glint(self, center, maxf(7.0, r * 2.8), col, r >= 4.0)

	func _draw_ellipse_fill(center: Vector2, rx: float, ry: float, col: Color) -> void:
		var iy: int = int(ceilf(ry))
		for dy in range(-iy, iy + 1):
			var ratio: float = float(dy) / maxf(1.0, ry)
			var hw: float = floorf(rx * sqrt(maxf(0.0, 1.0 - ratio * ratio)))
			if hw >= 1.0:
				draw_rect(Rect2(floorf(center.x - hw), floorf(center.y + float(dy)), hw * 2.0, 1.0), col)

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w < 16.0 or h < 16.0:
			return

		# Crisp illustrated twilight lilac grove backdrop (aspect-preserving cover, zero horizontal stretch)
		draw_rect(Rect2(0.0, 0.0, w, h), Color("#2a1e44"))
		var lamp_x_l: float = w * 0.256
		var lamp_x_r: float = w * 0.744
		var lamp_y: float = h * 0.39
		var bench_seat_y: float = h * 0.69
		if tex_bg != null:
			var tw: float = maxf(1.0, float(tex_bg.get_width()))
			var th: float = maxf(1.0, float(tex_bg.get_height()))
			var sc: float = maxf(w / tw, h / th)
			var src_w: float = w / sc
			var src_h: float = h / sc
			var src_x: float = (tw - src_w) * 0.5
			# Slight downward vertical bias (0.60) so the moon, twin lamps, AND carved oak bench all frame harmoniously!
			var src_y: float = (th - src_h) * 0.58
			draw_texture_rect_region(tex_bg, Rect2(0.0, 0.0, w, h), Rect2(src_x, src_y, src_w, src_h))
			lamp_x_l = (0.256 * tw - src_x) * sc
			lamp_x_r = (0.744 * tw - src_x) * sc
			lamp_y = (0.395 * th - src_y) * sc
			bench_seat_y = clampf((0.715 * th - src_y) * sc, h * 0.58, h * 0.76)

		# Soft glowing lantern halos matching the twin lamp posts in lilac_date_bg.png
		var lamp_pulse: float = 0.5 + 0.5 * sin(clock * 3.8)
		var l_halo_sz: float = 42.0 + lamp_pulse * 8.0
		draw_texture_rect(SparkleFx.TEX_ORB, Rect2(lamp_x_l - l_halo_sz * 0.5, lamp_y - l_halo_sz * 0.5, l_halo_sz, l_halo_sz), false, Color(1.0, 0.88, 0.48, 0.28 + 0.08 * lamp_pulse))
		draw_texture_rect(SparkleFx.TEX_ORB, Rect2(lamp_x_r - l_halo_sz * 0.5, lamp_y - l_halo_sz * 0.5, l_halo_sz, l_halo_sz), false, Color(1.0, 0.88, 0.48, 0.28 + 0.08 * lamp_pulse))

		# Drifting 16-bit lilac petals behind characters
		for pt: Dictionary in petals:
			var px: float = float(pt.get("x", 0.5)) * w
			var py: float = float(pt.get("y", 0.5)) * h + sin(clock * 2.4 + float(pt.get("phase", 0.0))) * 4.0
			var pc: Color = pt.get("col", Color("#e4b4ff")) as Color
			draw_texture_rect(SparkleFx.TEX_PETAL, Rect2(floorf(px - 3.0), floorf(py - 3.0), 6.0, 6.0), false, pc)

		# Partners sitting cozy side-by-side on the wooden lilac bench (scoot closer as romance blooms!)
		var closeness: float = 1.0 if epilogue_mode else (float(beat_index) / 3.0)
		var sep_px: float = lerpf(42.0, 28.0, closeness)
		var bench_y: float = bench_seat_y
		var bob_l: float = sin(clock * 3.2) * 2.0
		var bob_r: float = sin(clock * 3.2 + 1.2) * 2.0
		var left_center := Vector2(w * 0.5 - sep_px, bench_y + bob_l)
		var right_center := Vector2(w * 0.5 + sep_px, bench_y + bob_r)

		# Soft romantic aura glows behind each partner on the bench
		_draw_ellipse_fill(left_center, 34.0, 26.0, Color(aura_left.r, aura_left.g, aura_left.b, 0.24 if epilogue_mode else 0.16))
		_draw_ellipse_fill(right_center, 34.0, 26.0, Color(aura_right.r, aura_right.g, aura_right.b, 0.24 if epilogue_mode else 0.16))

		# Grounded bench seat shadows
		_draw_ellipse_fill(Vector2(left_center.x, bench_seat_y + 18.0), 22.0, 4.5, Color(0.14, 0.07, 0.12, 0.34))
		_draw_ellipse_fill(Vector2(right_center.x, bench_seat_y + 18.0), 22.0, 4.5, Color(0.14, 0.07, 0.12, 0.34))

		# Partner sprites drawn crisp & aspect-preserved right on the bench
		var max_spr_w: float = 68.0
		var max_spr_h: float = 58.0
		if tex_left != null:
			var tsz_l: Vector2 = tex_left.get_size()
			var sc_l: float = minf(max_spr_w / maxf(1.0, tsz_l.x), max_spr_h / maxf(1.0, tsz_l.y))
			var dw_l: float = floorf(tsz_l.x * sc_l)
			var dh_l: float = floorf(tsz_l.y * sc_l)
			draw_texture_rect(tex_left, Rect2(floorf(left_center.x - dw_l * 0.5), floorf(left_center.y - dh_l * 0.5), dw_l, dh_l), false, tint_left)

		if tex_right != null:
			var tsz_r: Vector2 = tex_right.get_size()
			var sc_r: float = minf(max_spr_w / maxf(1.0, tsz_r.x), max_spr_h / maxf(1.0, tsz_r.y))
			var dw_r: float = floorf(tsz_r.x * sc_r)
			var dh_r: float = floorf(tsz_r.y * sc_r)
			# Flip partner B horizontally so the pair faces tenderly toward each other!
			draw_set_transform(Vector2(floorf(right_center.x), floorf(right_center.y)), 0.0, Vector2(-1.0, 1.0))
			draw_texture_rect(tex_right, Rect2(floorf(-dw_r * 0.5), floorf(-dh_r * 0.5), dw_r, dh_r), false, tint_right)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Pulsing pink-gold central heart floating gently between the two partners!
		var heart_pulse: float = 1.0 + 0.18 * sin(clock * 4.4)
		var heart_y: float = h * 0.44 - sin(clock * 2.6) * 4.0
		var h_col: Color = Color("#ff76aa") if not epilogue_mode else Color("#ffd866")
		_draw_pixel_heart(Vector2(w * 0.5, heart_y), (2.4 if epilogue_mode else 1.8) * heart_pulse, h_col)
		_draw_pixel_heart(Vector2(w * 0.5, heart_y - 1.0), 1.2 * heart_pulse, Color("#ffe89e", 0.85))

		# Drifting animated pink-gold hearts across the lilac twilight
		for h_item: Dictionary in drifting_hearts:
			var hx: float = float(h_item.get("x", 0.5)) * w + sin(clock * 2.0 + float(h_item.get("phase", 0.0))) * 8.0
			var hy: float = float(h_item.get("y", 0.5)) * h
			var edge_a: float = sin(clampf((hy / h), 0.0, 1.0) * PI)
			var is_gold: bool = bool(h_item.get("gold", false))
			var hc: Color = Color(1.0, 0.86, 0.46, 0.78 * edge_a) if is_gold else Color(1.0, 0.56, 0.76, 0.78 * edge_a)
			_draw_pixel_heart(Vector2(hx, hy), float(h_item.get("size", 2.5)) * 0.48, hc)

		# Celebratory heart & sparkle burst particles
		for b: Dictionary in celebration_burst:
			var life: float = float(b.get("life", 0.0))
			var ml: float = maxf(0.05, float(b.get("max_life", 1.0)))
			var a: float = clampf(life / ml, 0.0, 1.0)
			var bc: Color = b.get("col", Color("#ff8cb8")) as Color
			var col := Color(bc.r, bc.g, bc.b, bc.a * a)
			var pos: Vector2 = b.get("pos", Vector2.ZERO) as Vector2
			var sz: float = float(b.get("size", 3.5))
			if bool(b.get("is_star", false)):
				_draw_sparkle(pos, sz, col)
			else:
				_draw_pixel_heart(pos, sz * 0.55, col)

		# Crisp twilight walnut-gold bezel
		draw_rect(Rect2(1.0, 1.0, w - 2.0, h - 2.0), Color("#361d34"), false, 3.0)
		draw_rect(Rect2(3.5, 3.5, w - 7.0, h - 7.0), Color("#e0b258", 0.78), false, 1.5)


# ==============================================================================
# MODAL STATE & WIDGET REFERENCES
# ==============================================================================
var _root_ctrl: Control
var _scrim: ColorRect
var _book: PanelContainer
var _progress_badge_panel: PanelContainer
var _progress_badge_lbl: Label
var _couple_pills: Dictionary = {}  # couple_id -> Button

var _left_card: PanelContainer
var _left_portrait_bg: ColorRect
var _left_portrait_tex: TextureRect
var _left_name_lbl: Label
var _left_role_lbl: Label

var _stage: LilacStageCanvas

var _right_card: PanelContainer
var _right_portrait_bg: ColorRect
var _right_portrait_tex: TextureRect
var _right_name_lbl: Label
var _right_role_lbl: Label

var _scene_banner_lbl: Label
var _story_card: PanelContainer
var _reply_box: PanelContainer
var _reply_lbl: Label
var _prompt_lbl: Label
var _choices_box: VBoxContainer
var _choice_btn_a: Button
var _choice_btn_b: Button
var _epilogue_footer: HBoxContainer
var _epilogue_reward_lbl: Label
var _replay_date_btn: Button
var _next_couple_btn: Button

var _active_couple_id: String = "takashi_fire"
var _beat_idx: int = 0  # 0..2 active choices, 3 = epilogue
var _last_reply: String = ""
var _last_reward_was_first: bool = false
var _tex_cache: Dictionary = {}


func _init() -> void:
	name = "LilacDatesModal"
	layer = 63
	visible = false


func _get_cached_tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	if path.is_empty():
		return null
	if ResourceLoader.exists(path):
		var res: Resource = load(path)
		if res is Texture2D:
			_tex_cache[path] = res as Texture2D
			return res as Texture2D
	return null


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


func _make_outer_panel_style() -> StyleBox:
	return PopuhovoTheme.make_journal_box(26, 20)


func _make_card_style(gold: bool, pad_x: int = 12, pad_y: int = 10) -> StyleBox:
	var tex: Texture2D = _get_cached_tex(PATH_CARD_GOLD if gold else PATH_CARD_WOOD)
	if tex != null:
		return _make_9slice(tex, 20, 20, 20, 20, pad_x, pad_x, pad_y, pad_y)
	return PopuhovoTheme.make_birch_box(pad_x, pad_y)


func _style_pill_button(btn: Button, is_gold: bool, font_sz: int = 13) -> void:
	var n_path: String = PATH_BTN_GOLD_NORMAL if is_gold else PATH_BTN_PARCH_NORMAL
	var h_path: String = PATH_BTN_GOLD_HOVER if is_gold else PATH_BTN_PARCH_HOVER
	var t_norm: Texture2D = _get_cached_tex(n_path)
	var t_hov: Texture2D = _get_cached_tex(h_path)
	if t_norm != null:
		var sn: StyleBoxTexture = _make_9slice(t_norm, 10, 10, 8, 8, 10, 10, 6, 6)
		var sh: StyleBoxTexture = _make_9slice(t_hov if t_hov != null else t_norm, 10, 10, 8, 8, 10, 10, 6, 6)
		var sp: StyleBoxTexture = _make_9slice(t_norm, 10, 10, 8, 8, 10, 10, 7, 5)
		btn.add_theme_stylebox_override("normal", sn)
		btn.add_theme_stylebox_override("hover", sh)
		btn.add_theme_stylebox_override("pressed", sp)
		btn.add_theme_stylebox_override("disabled", sn)
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_font_override("font", PopuhovoTheme.get_bold_font())
	btn.add_theme_font_size_override("font_size", font_sz)
	btn.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_hover_color", Color(0.08, 0.03, 0.01, 1.0))
	btn.add_theme_color_override("font_pressed_color", PopuhovoTheme.INK_DARK)
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.96, 0.85, 0.50))
	btn.add_theme_constant_override("outline_size", 1)


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()

	if not EventBus.lilac_date_requested.is_connected(open_modal):
		EventBus.lilac_date_requested.connect(open_modal)
	if not EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.connect(close_modal)
	if not EventBus.canon_expansion_updated.is_connected(_on_state_updated):
		EventBus.canon_expansion_updated.connect(_on_state_updated)
	if not EventBus.game_loaded.is_connected(_on_state_updated):
		EventBus.game_loaded.connect(_on_state_updated)
	if not EventBus.new_game_started.is_connected(_on_state_updated):
		EventBus.new_game_started.connect(_on_state_updated)

	var vp: Viewport = get_viewport()
	if vp != null and not vp.size_changed.is_connected(_sync_layout):
		vp.size_changed.connect(_sync_layout)
	call_deferred("_sync_layout")


func _exit_tree() -> void:
	if EventBus.lilac_date_requested.is_connected(open_modal):
		EventBus.lilac_date_requested.disconnect(open_modal)
	if EventBus.return_to_title_requested.is_connected(close_modal):
		EventBus.return_to_title_requested.disconnect(close_modal)
	if EventBus.canon_expansion_updated.is_connected(_on_state_updated):
		EventBus.canon_expansion_updated.disconnect(_on_state_updated)
	if EventBus.game_loaded.is_connected(_on_state_updated):
		EventBus.game_loaded.disconnect(_on_state_updated)
	if EventBus.new_game_started.is_connected(_on_state_updated):
		EventBus.new_game_started.disconnect(_on_state_updated)
	var vp: Viewport = get_viewport()
	if vp != null and vp.size_changed.is_connected(_sync_layout):
		vp.size_changed.disconnect(_sync_layout)


# ==============================================================================
# PUBLIC API
# ==============================================================================
func open_modal(couple_id: String = "") -> void:
	var was_open: bool = visible
	if COUPLES_DATA.has(couple_id):
		_active_couple_id = couple_id
	elif not COUPLES_DATA.has(_active_couple_id):
		_active_couple_id = COUPLE_ORDER[0]
	visible = true
	if not was_open:
		AudioSystem.play_page_turn()
	AudioSystem.set_music_override("healer_fire_glade")
	_select_couple(_active_couple_id, false)
	EventBus.ui_modal_changed.emit(true)
	call_deferred("_sync_layout")


func close_modal() -> void:
	if not visible:
		return
	visible = false
	AudioSystem.set_music_override("")
	AudioSystem.play_ui_click()
	_release_modal_lock()


func is_modal_open() -> bool:
	return visible


func _release_modal_lock() -> void:
	var p: Node = get_parent()
	if p != null:
		var ui_layer: Node = p
		if ui_layer.get_node_or_null("Hud") == null:
			var nested: Node = ui_layer.get_node_or_null("UILayer")
			if nested != null:
				ui_layer = nested
		PopuhovoTheme.sync_modal_lock(ui_layer)
	else:
		EventBus.ui_modal_changed.emit(false)


# ==============================================================================
# LAYOUT, PROCESS & INPUT
# ==============================================================================
func _on_state_updated() -> void:
	if visible:
		_refresh_header_and_pills()


func _sync_layout() -> void:
	if _book == null:
		return
	var vp: Viewport = get_viewport()
	if vp == null:
		return
	var vp_size: Vector2 = vp.get_visible_rect().size
	if vp_size.x <= 0.0 or vp_size.y <= 0.0:
		return
	var target_w: float = minf(BASE_MODAL_SIZE.x, maxf(780.0, vp_size.x - 36.0))
	var target_h: float = minf(BASE_MODAL_SIZE.y, maxf(520.0, vp_size.y - 36.0))
	_book.custom_minimum_size = Vector2(target_w, target_h)
	_book.size = Vector2(target_w, target_h)


func _process(delta: float) -> void:
	if not visible or _stage == null:
		return
	_stage.step_sim(delta)


func _on_scrim_gui_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			get_viewport().set_input_as_handled()
			close_modal()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var ke: InputEventKey = event as InputEventKey
		if ke.pressed and not ke.echo:
			if ke.keycode == KEY_ESCAPE or event.is_action_pressed("toggle_pause"):
				get_viewport().set_input_as_handled()
				close_modal()
				return
			if _beat_idx < 3:
				if ke.keycode == KEY_1:
					get_viewport().set_input_as_handled()
					_on_choice_picked(0)
					return
				if ke.keycode == KEY_2:
					get_viewport().set_input_as_handled()
					_on_choice_picked(1)
					return


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey or event is InputEventMouseButton:
		get_viewport().set_input_as_handled()


# ==============================================================================
# UI CONSTRUCTION
# ==============================================================================
func _build_ui() -> void:
	_root_ctrl = Control.new()
	_root_ctrl.name = "LilacDatesRoot"
	_root_ctrl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root_ctrl.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root_ctrl)

	_scrim = ColorRect.new()
	_scrim.name = "BackdropScrim"
	_scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_scrim.color = Color(0.08, 0.035, 0.08, 0.66)
	_scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	_scrim.gui_input.connect(_on_scrim_gui_input)
	_root_ctrl.add_child(_scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_ctrl.add_child(center)

	_book = PanelContainer.new()
	_book.name = "LilacDatesBook"
	_book.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_book.custom_minimum_size = BASE_MODAL_SIZE
	_book.mouse_filter = Control.MOUSE_FILTER_STOP
	_book.add_theme_stylebox_override("panel", _make_outer_panel_style())
	center.add_child(_book)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 7)
	_book.add_child(root_vbox)

	# --- 1. HEADER ROW ---
	var header_row := HBoxContainer.new()
	header_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_theme_constant_override("separation", 10)
	root_vbox.add_child(header_row)

	var lilac_ico := TextureRect.new()
	lilac_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	lilac_ico.custom_minimum_size = Vector2(28.0, 28.0)
	lilac_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	lilac_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	lilac_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lilac_ico.texture = _get_cached_tex(PATH_ICON_LILAC)
	header_row.add_child(lilac_ico)

	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.add_theme_constant_override("separation", 1)
	header_row.add_child(title_col)

	var title_lbl: Label = PopuhovoTheme.make_label(
		"«Свидания в сирени»",
		20,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		true
	)
	title_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	title_col.add_child(title_lbl)

	var sub_lbl: Label = PopuhovoTheme.make_label(
		"Сумеречная скамейка под цветущей сиренью для четырёх пар Попухово",
		12,
		PopuhovoTheme.INK_MUTED,
		HORIZONTAL_ALIGNMENT_LEFT,
		false
	)
	sub_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	title_col.add_child(sub_lbl)

	_progress_badge_panel = PanelContainer.new()
	_progress_badge_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_progress_badge_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_progress_badge_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 6))
	header_row.add_child(_progress_badge_panel)

	_progress_badge_lbl = PopuhovoTheme.make_label(
		"♥ 0 / 4 пар порадованы",
		13,
		Color("#ffc2db"),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	_progress_badge_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_progress_badge_panel.add_child(_progress_badge_lbl)

	var close_btn: Button = PopuhovoTheme.make_button("Закрыть [Esc]", "", 14, Vector2(122.0, 36.0), 14, false)
	close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_btn.pressed.connect(close_modal)
	header_row.add_child(close_btn)

	# --- 2. FOUR-PILL CANONICAL COUPLE BAR ---
	var pills_row := HBoxContainer.new()
	pills_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pills_row.add_theme_constant_override("separation", 8)
	root_vbox.add_child(pills_row)

	for cid: String in COUPLE_ORDER:
		var cdata: Dictionary = COUPLES_DATA[cid] as Dictionary
		var pbtn := Button.new()
		pbtn.text = str(cdata.get("pill_label", cid))
		pbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pbtn.custom_minimum_size = Vector2(160.0, 34.0)
		pbtn.clip_text = true
		pbtn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		var target_cid: String = cid
		pbtn.pressed.connect(func() -> void:
			AudioSystem.play_ui_click()
			_select_couple(target_cid, false)
		)
		pills_row.add_child(pbtn)
		_couple_pills[cid] = pbtn

	# --- 3. TOP ILLUSTRATED LILAC TWILIGHT STAGE + PARTNER PORTRAIT CARDS ---
	var stage_row := HBoxContainer.new()
	stage_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_row.add_theme_constant_override("separation", 10)
	root_vbox.add_child(stage_row)

	var left_bundle: Dictionary = _build_partner_card(true)
	_left_card = left_bundle["card"] as PanelContainer
	_left_portrait_bg = left_bundle["bg"] as ColorRect
	_left_portrait_tex = left_bundle["tex"] as TextureRect
	_left_name_lbl = left_bundle["name"] as Label
	_left_role_lbl = left_bundle["role"] as Label
	stage_row.add_child(_left_card)

	var stage_frame := PanelContainer.new()
	stage_frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stage_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var sf_sb := StyleBoxFlat.new()
	sf_sb.bg_color = Color("#24132a")
	sf_sb.border_color = Color("#d8a84e")
	sf_sb.set_border_width_all(3)
	sf_sb.set_corner_radius_all(6)
	sf_sb.content_margin_left = 3
	sf_sb.content_margin_right = 3
	sf_sb.content_margin_top = 3
	sf_sb.content_margin_bottom = 3
	stage_frame.add_theme_stylebox_override("panel", sf_sb)
	stage_row.add_child(stage_frame)

	_stage = LilacStageCanvas.new()
	_stage.tex_bg = _get_cached_tex(PATH_LILAC_BG)
	_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_frame.add_child(_stage)

	var right_bundle: Dictionary = _build_partner_card(false)
	_right_card = right_bundle["card"] as PanelContainer
	_right_portrait_bg = right_bundle["bg"] as ColorRect
	_right_portrait_tex = right_bundle["tex"] as TextureRect
	_right_name_lbl = right_bundle["name"] as Label
	_right_role_lbl = right_bundle["role"] as Label
	stage_row.add_child(_right_card)

	# --- 4. ROMANTIC BEAT BANNER ---
	var banner := PanelContainer.new()
	banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	banner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var t_wb: Texture2D = _get_cached_tex(PATH_WING_BANNER_BG)
	if t_wb != null:
		banner.add_theme_stylebox_override("panel", _make_9slice(t_wb, 18, 18, 14, 14, 14, 14, 6, 6))
	else:
		banner.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(14, 6))
	root_vbox.add_child(banner)

	_scene_banner_lbl = PopuhovoTheme.make_label(
		"✦ Сцена 1 из 3",
		13,
		Color("#FFE490"),
		HORIZONTAL_ALIGNMENT_CENTER,
		false,
		true
	)
	_scene_banner_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	banner.add_child(_scene_banner_lbl)

	# --- 5. STORYTELLING & CHOICES CARD ---
	_story_card = PanelContainer.new()
	_story_card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_story_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_story_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_story_card.add_theme_stylebox_override("panel", _make_card_style(false, 16, 11))
	root_vbox.add_child(_story_card)

	var story_vbox := VBoxContainer.new()
	story_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	story_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	story_vbox.add_theme_constant_override("separation", 6)
	_story_card.add_child(story_vbox)

	# Tender reply strip after a choice
	_reply_box = PanelContainer.new()
	_reply_box.visible = false
	_reply_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var rep_sb := StyleBoxFlat.new()
	rep_sb.bg_color = Color(0.98, 0.91, 0.95, 0.94)
	rep_sb.border_color = Color(0.76, 0.42, 0.62, 0.78)
	rep_sb.set_border_width_all(1)
	rep_sb.set_corner_radius_all(6)
	rep_sb.content_margin_left = 10
	rep_sb.content_margin_right = 10
	rep_sb.content_margin_top = 5
	rep_sb.content_margin_bottom = 5
	_reply_box.add_theme_stylebox_override("panel", rep_sb)
	story_vbox.add_child(_reply_box)

	_reply_lbl = PopuhovoTheme.make_label(
		"",
		12,
		Color(0.38, 0.12, 0.28, 1.0),
		HORIZONTAL_ALIGNMENT_LEFT,
		false
	)
	_reply_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_reply_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_reply_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_reply_box.add_child(_reply_lbl)

	# Active beat narrative prompt / epilogue paragraph
	_prompt_lbl = PopuhovoTheme.make_label(
		"",
		13,
		PopuhovoTheme.INK_DARK,
		HORIZONTAL_ALIGNMENT_LEFT,
		false
	)
	_prompt_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_prompt_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_prompt_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story_vbox.add_child(_prompt_lbl)

	var flex_gap := Control.new()
	flex_gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	story_vbox.add_child(flex_gap)

	# Choice buttons container
	_choices_box = VBoxContainer.new()
	_choices_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_choices_box.add_theme_constant_override("separation", 5)
	story_vbox.add_child(_choices_box)

	_choice_btn_a = Button.new()
	_choice_btn_a.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_choice_btn_a.custom_minimum_size = Vector2(300.0, 35.0)
	_choice_btn_a.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_style_pill_button(_choice_btn_a, false, 13)
	_choice_btn_a.pressed.connect(func() -> void: _on_choice_picked(0))
	_choices_box.add_child(_choice_btn_a)

	_choice_btn_b = Button.new()
	_choice_btn_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_choice_btn_b.custom_minimum_size = Vector2(300.0, 35.0)
	_choice_btn_b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_style_pill_button(_choice_btn_b, false, 13)
	_choice_btn_b.pressed.connect(func() -> void: _on_choice_picked(1))
	_choices_box.add_child(_choice_btn_b)

	# Epilogue footer row
	_epilogue_footer = HBoxContainer.new()
	_epilogue_footer.visible = false
	_epilogue_footer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_epilogue_footer.add_theme_constant_override("separation", 10)
	story_vbox.add_child(_epilogue_footer)

	var reward_chip := HBoxContainer.new()
	reward_chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reward_chip.add_theme_constant_override("separation", 6)
	_epilogue_footer.add_child(reward_chip)

	var r_ico := TextureRect.new()
	r_ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r_ico.custom_minimum_size = Vector2(22.0, 22.0)
	r_ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r_ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r_ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r_ico.texture = _get_cached_tex(PATH_ICON_BUTTON)
	reward_chip.add_child(r_ico)

	_epilogue_reward_lbl = PopuhovoTheme.make_label(
		"♥ Свидание состоялось!",
		13,
		Color(0.56, 0.16, 0.34, 1.0),
		HORIZONTAL_ALIGNMENT_LEFT,
		false,
		true
	)
	_epilogue_reward_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_epilogue_reward_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_epilogue_reward_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	reward_chip.add_child(_epilogue_reward_lbl)

	_replay_date_btn = Button.new()
	_replay_date_btn.text = "Переиграть свидание"
	_replay_date_btn.custom_minimum_size = Vector2(174.0, 38.0)
	_style_pill_button(_replay_date_btn, false, 13)
	_replay_date_btn.pressed.connect(func() -> void:
		AudioSystem.play_ui_click()
		_select_couple(_active_couple_id, true)
	)
	_epilogue_footer.add_child(_replay_date_btn)

	_next_couple_btn = Button.new()
	_next_couple_btn.text = "♥ К следующей паре"
	_next_couple_btn.custom_minimum_size = Vector2(180.0, 38.0)
	_style_pill_button(_next_couple_btn, true, 13)
	_next_couple_btn.pressed.connect(_on_next_couple_pressed)
	_epilogue_footer.add_child(_next_couple_btn)


func _build_partner_card(is_left: bool) -> Dictionary:
	var card := PanelContainer.new()
	card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	card.custom_minimum_size = Vector2(162.0, 180.0)
	card.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	card.add_theme_stylebox_override("panel", _make_card_style(false, 10, 8))

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 5)
	card.add_child(vb)

	# 90x70 gold framed medallion matching CompanionFlockModal
	var med_center := CenterContainer.new()
	med_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_child(med_center)

	var med := Control.new()
	med.custom_minimum_size = Vector2(90.0, 70.0)
	med.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	med.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton:
			var mb: InputEventMouseButton = ev as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				var cdata: Dictionary = COUPLES_DATA.get(_active_couple_id, {}) as Dictionary
				var sp: String = str(cdata.get("left_species" if is_left else "right_species", "player_baby"))
				AudioSystem.play_chirp(sp)
				if _stage != null:
					_stage.trigger_heart_shower(false)
	)
	med_center.add_child(med)

	var bg := ColorRect.new()
	bg.position = Vector2(5.0, 5.0)
	bg.size = Vector2(80.0, 60.0)
	bg.color = Color("#f6e8f2")
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	med.add_child(bg)

	var tex_r := TextureRect.new()
	tex_r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tex_r.position = Vector2(8.0, 7.0)
	tex_r.size = Vector2(74.0, 56.0)
	tex_r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex_r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	med.add_child(tex_r)

	var frame_ov := TextureRect.new()
	frame_ov.texture = _get_cached_tex(PATH_PORTRAIT_FRAME_GOLD)
	frame_ov.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame_ov.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame_ov.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame_ov.stretch_mode = TextureRect.STRETCH_SCALE
	frame_ov.mouse_filter = Control.MOUSE_FILTER_IGNORE
	med.add_child(frame_ov)

	var name_lbl: Label = PopuhovoTheme.make_label("Имя", 14, PopuhovoTheme.INK_DARK, HORIZONTAL_ALIGNMENT_CENTER, true)
	name_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	name_lbl.clip_text = true
	name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	vb.add_child(name_lbl)

	var role_lbl: Label = PopuhovoTheme.make_label("Роль", 11, PopuhovoTheme.INK_MUTED, HORIZONTAL_ALIGNMENT_CENTER, false)
	role_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	role_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(role_lbl)

	return {"card": card, "bg": bg, "tex": tex_r, "name": name_lbl, "role": role_lbl}


# ==============================================================================
# COUPLE SELECTION & ROMANTIC BEAT ENGINE
# ==============================================================================
func _count_completed_couples() -> int:
	var n: int = 0
	for cid: String in COUPLE_ORDER:
		if FluffSystem.lilac_dates_done.has(cid):
			n += 1
	return n


func _refresh_header_and_pills() -> void:
	var done_count: int = _count_completed_couples()
	if _progress_badge_lbl != null:
		_progress_badge_lbl.text = "♥ %d / 4 пар порадованы" % done_count
		_progress_badge_lbl.add_theme_color_override("font_color", PopuhovoTheme.INK_DARK if done_count >= 4 else Color("#ffc6de"))
	if _progress_badge_panel != null:
		if done_count >= 4:
			var t_gold: Texture2D = _get_cached_tex(PATH_BTN_GOLD_NORMAL)
			if t_gold != null:
				_progress_badge_panel.add_theme_stylebox_override("panel", _make_9slice(t_gold, 10, 10, 8, 8, 12, 12, 6, 6))
		else:
			_progress_badge_panel.add_theme_stylebox_override("panel", PopuhovoTheme.make_wood_box(12, 6))

	for cid: String in COUPLE_ORDER:
		var btn: Button = _couple_pills.get(cid, null) as Button
		if btn == null:
			continue
		var cdata: Dictionary = COUPLES_DATA[cid] as Dictionary
		var is_done: bool = FluffSystem.lilac_dates_done.has(cid)
		var base_lbl: String = str(cdata.get("pill_label", cid))
		btn.text = ("✓ " + base_lbl) if is_done else base_lbl
		_style_pill_button(btn, cid == _active_couple_id, 12)


func _select_couple(couple_id: String, force_restart: bool) -> void:
	if not COUPLES_DATA.has(couple_id):
		return
	_active_couple_id = couple_id
	_last_reply = ""
	_last_reward_was_first = false
	var already_done: bool = FluffSystem.lilac_dates_done.has(couple_id)
	if already_done and not force_restart:
		_beat_idx = 3
	else:
		_beat_idx = 0
	_render_active_couple()


func _render_active_couple() -> void:
	_refresh_header_and_pills()
	var cdata: Dictionary = COUPLES_DATA[_active_couple_id] as Dictionary
	var is_done: bool = FluffSystem.lilac_dates_done.has(_active_couple_id)
	var is_epilogue: bool = _beat_idx >= 3

	var tex_l: Texture2D = _get_cached_tex(str(cdata.get("left_portrait", "")))
	var tex_r: Texture2D = _get_cached_tex(str(cdata.get("right_portrait", "")))
	var tint_l: Color = cdata.get("left_tint", Color.WHITE) as Color
	var tint_r: Color = cdata.get("right_tint", Color.WHITE) as Color
	var aura_l: Color = cdata.get("aura_left", Color("#ffd6e6")) as Color
	var aura_r: Color = cdata.get("aura_right", Color("#ffe08a")) as Color

	_left_portrait_tex.texture = tex_l
	_left_portrait_tex.modulate = tint_l
	_left_portrait_bg.color = Color(lerpf(0.96, aura_l.r, 0.30), lerpf(0.92, aura_l.g, 0.30), lerpf(0.86, aura_l.b, 0.30), 1.0)
	_left_name_lbl.text = str(cdata.get("left_name", ""))
	_left_role_lbl.text = str(cdata.get("left_role", ""))
	_left_card.add_theme_stylebox_override("panel", _make_card_style(is_done or is_epilogue, 10, 10))

	_right_portrait_tex.texture = tex_r
	_right_portrait_tex.modulate = tint_r
	_right_portrait_bg.color = Color(lerpf(0.96, aura_r.r, 0.30), lerpf(0.92, aura_r.g, 0.30), lerpf(0.86, aura_r.b, 0.30), 1.0)
	_right_name_lbl.text = str(cdata.get("right_name", ""))
	_right_role_lbl.text = str(cdata.get("right_role", ""))
	_right_card.add_theme_stylebox_override("panel", _make_card_style(is_done or is_epilogue, 10, 10))

	if _stage != null:
		_stage.set_couple_visuals(tex_l, tex_r, tint_l, tint_r, aura_l, aura_r, _beat_idx, is_epilogue)

	_story_card.add_theme_stylebox_override("panel", _make_card_style(is_epilogue, 16, 11))

	if _last_reply.is_empty():
		_reply_box.visible = false
	else:
		_reply_box.visible = true
		_reply_lbl.text = "♥ " + _last_reply

	if not is_epilogue:
		var beats_v: Variant = cdata.get("beats", [])
		var beats: Array = beats_v as Array if typeof(beats_v) == TYPE_ARRAY else []
		if _beat_idx < beats.size():
			var beat: Dictionary = beats[_beat_idx] as Dictionary
			_scene_banner_lbl.text = "✦ %s · %s" % [str(cdata.get("title", "")), str(beat.get("heading", ""))]
			_prompt_lbl.text = str(beat.get("prompt", ""))
			var choices_v: Variant = beat.get("choices", [])
			var choices: Array = choices_v as Array if typeof(choices_v) == TYPE_ARRAY else []
			if choices.size() >= 2:
				var c0: Dictionary = choices[0] as Dictionary
				var c1: Dictionary = choices[1] as Dictionary
				_choice_btn_a.text = "1. ✦ " + str(c0.get("label", ""))
				_choice_btn_b.text = "2. ♥ " + str(c1.get("label", ""))
		_choices_box.visible = true
		_epilogue_footer.visible = false
	else:
		_scene_banner_lbl.text = "♥ %s · Свидание состоялось! (%d / 4 пар порадованы)" % [str(cdata.get("title", "")), _count_completed_couples()]
		_prompt_lbl.text = str(cdata.get("epilogue", ""))
		_choices_box.visible = false
		_epilogue_footer.visible = true
		if _last_reward_was_first:
			_epilogue_reward_lbl.text = "♥ Свидание состоялось! +8 пуговок · +6 короны · +10 пушёности"
		elif not _last_reply.is_empty():
			_epilogue_reward_lbl.text = "♥ Свидание состоялось! +3 пуговки · +2 короны · +10 пушёности"
		else:
			_epilogue_reward_lbl.text = "♥ Свидание состоялось! Пара счастливо вспоминает вечер в сирени."


func _on_choice_picked(choice_idx: int) -> void:
	if _beat_idx >= 3:
		return
	var cdata: Dictionary = COUPLES_DATA[_active_couple_id] as Dictionary
	var beats_v: Variant = cdata.get("beats", [])
	var beats: Array = beats_v as Array if typeof(beats_v) == TYPE_ARRAY else []
	if _beat_idx >= beats.size():
		return
	var beat: Dictionary = beats[_beat_idx] as Dictionary
	var choices_v: Variant = beat.get("choices", [])
	var choices: Array = choices_v as Array if typeof(choices_v) == TYPE_ARRAY else []
	if choice_idx < 0 or choice_idx >= choices.size():
		return
	var chosen: Dictionary = choices[choice_idx] as Dictionary
	_last_reply = str(chosen.get("reply", ""))
	_beat_idx += 1

	if _beat_idx >= 3:
		_last_reward_was_first = not FluffSystem.lilac_dates_done.has(_active_couple_id)
		FluffSystem.complete_lilac_date(_active_couple_id)
		AudioSystem.play_lilac_duet()
		AudioSystem.play_celebrate_chord()
		if _stage != null:
			_stage.trigger_heart_shower(true)
	else:
		AudioSystem.play_lilac_duet()
		var note_freqs: Array[float] = [659.25, 783.99, 987.77]
		AudioSystem.play_flute_note(note_freqs[clampi(_beat_idx - 1, 0, note_freqs.size() - 1)], 0.32, 0.20)
		if _stage != null:
			_stage.trigger_heart_shower(false)

	_render_active_couple()


func _on_next_couple_pressed() -> void:
	AudioSystem.play_ui_click()
	# Prefer the next not-yet-completed couple; otherwise cycle sequentially
	var cur_i: int = COUPLE_ORDER.find(_active_couple_id)
	for step in range(1, COUPLE_ORDER.size() + 1):
		var cand: String = COUPLE_ORDER[(cur_i + step) % COUPLE_ORDER.size()]
		if not FluffSystem.lilac_dates_done.has(cand):
			_select_couple(cand, false)
			return
	var next_id: String = COUPLE_ORDER[(cur_i + 1) % COUPLE_ORDER.size()]
	_select_couple(next_id, false)
