class_name VillageDecreesLayer
extends Node2D

## Handcrafted 16-bit village props and cozy world changes driven by all 18 Village Council decrees
## (6 canonical cases x 3 choices). Y-sorts cleanly with the player and NPCs when mounted under _ysort,
## provides warm twilight/night dynamic lighting via get_dynamic_lights(), animated seasonal sparkles,
## crisp hover/proximity Cyrillic tooltip plaques, and cozy [E] / click lore inspection.

const SEASON_SPARKLE_COLORS: Dictionary = {
	"spring": [
		Color(1.00, 0.72, 0.86, 0.92),
		Color(1.00, 0.94, 0.62, 0.90),
		Color(0.68, 0.96, 0.78, 0.88),
	],
	"summer": [
		Color(1.00, 0.92, 0.44, 0.94),
		Color(0.56, 0.98, 0.88, 0.90),
		Color(1.00, 0.82, 0.50, 0.88),
	],
	"autumn": [
		Color(1.00, 0.74, 0.34, 0.94),
		Color(0.96, 0.48, 0.30, 0.90),
		Color(1.00, 0.90, 0.48, 0.90),
	],
	"winter": [
		Color(0.76, 0.94, 1.00, 0.94),
		Color(1.00, 1.00, 1.00, 0.96),
		Color(0.84, 0.88, 1.00, 0.90),
	],
}

const DECREE_SPECS: Array[Dictionary] = [
	# ── Case 1: Magpie Brooch (near Central Square) ──
	{
		"prop_id": "case1_swap_table",
		"case_index": 1,
		"choice_index": 0,
		"pos": Vector2(656.0, 564.0),
		"title": "Столик блестящего обмена",
		"subtitle": "Указ Совета · Сорочья брошка",
		"toast": "✦ Столик блестящего обмена: пуговки, стекляшки и сорочьи находки блестят на солнышке! (+3 пушистости)",
		"tooltip_y": -34.0,
		"interact_radius": 24.0,
		"light_color": Color(1.00, 0.90, 0.56, 1.0),
		"light_radius": 44.0,
		"light_strength": 0.58,
		"light_offset": Vector2(0.0, -14.0),
		"effect_ids": [
			"magpie_swap_table", "brooch_swap_table", "shiny_swap_table",
			"swap_table", "case1_swap_table", "decree_swap_table",
			"magpie_exchange_table", "brooch_exchange",
		],
		"case_tokens": ["magpie", "brooch", "case1", "case_1", "soroka", "shiny"],
		"choice_tokens": ["swap", "table", "exchange", "trade", "barter", "obmen"],
		"unique_tokens": ["swap_table", "exchange_table", "obmen"],
	},
	{
		"prop_id": "case1_bird_perch",
		"case_index": 1,
		"choice_index": 1,
		"pos": Vector2(906.0, 666.0),
		"title": "Искристый насест для сороки",
		"subtitle": "Указ Совета · Сорочья брошка",
		"toast": "★ Подвески на насесте нежно позвякивают — сорока больше не тащит чужие брошки! (+3 пушистости)",
		"tooltip_y": -44.0,
		"interact_radius": 22.0,
		"light_color": Color(0.84, 0.94, 1.00, 1.0),
		"light_radius": 42.0,
		"light_strength": 0.56,
		"light_offset": Vector2(0.0, -28.0),
		"effect_ids": [
			"magpie_bird_perch", "brooch_bird_perch", "sparkly_bird_perch",
			"bird_perch", "case1_bird_perch", "decree_bird_perch",
			"magpie_perch", "sparkly_perch",
		],
		"case_tokens": ["magpie", "brooch", "case1", "case_1", "soroka", "bird"],
		"choice_tokens": ["perch", "bird", "chime", "nasest", "branch", "sparkl"],
		"unique_tokens": ["perch", "nasest"],
	},
	{
		"prop_id": "case1_lost_chest",
		"case_index": 1,
		"choice_index": 2,
		"pos": Vector2(624.0, 582.0),
		"title": "Сундучок находок",
		"subtitle": "Указ Совета · Сорочья брошка",
		"toast": "◆ В Сундучке находок бережно хранятся потерянные ленточки, колокольчики и брошки! (+3 пушистости)",
		"tooltip_y": -30.0,
		"interact_radius": 22.0,
		"light_color": Color(1.00, 0.84, 0.44, 1.0),
		"light_radius": 40.0,
		"light_strength": 0.54,
		"light_offset": Vector2(0.0, -12.0),
		"effect_ids": [
			"magpie_lost_chest", "brooch_lost_chest", "lost_and_found_chest",
			"lost_chest", "case1_lost_chest", "decree_lost_chest",
			"magpie_chest", "found_chest",
		],
		"case_tokens": ["magpie", "brooch", "case1", "case_1", "soroka", "lost"],
		"choice_tokens": ["chest", "lost", "found", "box", "sunduk", "bureau"],
		"unique_tokens": ["lost_chest", "lost_and_found", "sunduk"],
	},

	# ── Case 2: Bakery Skillet (by Stump Bakery at 980, 434) ──
	{
		"prop_id": "case2_skillet_trophy",
		"case_index": 2,
		"choice_index": 0,
		"pos": Vector2(934.0, 422.0),
		"title": "Стенд Золотой Сковородки",
		"subtitle": "Указ Совета · Сковородка пекарни",
		"toast": "★ Золотая Сковородка сияет у Пня-пекарни — гордость всех деревенских кулинаров! (+3 пушистости)",
		"tooltip_y": -38.0,
		"interact_radius": 22.0,
		"light_color": Color(1.00, 0.88, 0.36, 1.0),
		"light_radius": 48.0,
		"light_strength": 0.66,
		"light_offset": Vector2(0.0, -20.0),
		"effect_ids": [
			"bakery_skillet_trophy", "skillet_trophy_stand", "golden_skillet_stand",
			"skillet_trophy", "case2_skillet_trophy", "bakery_trophy_stand",
			"decree_skillet_trophy", "golden_skillet",
		],
		"case_tokens": ["bakery", "skillet", "pan", "case2", "case_2", "pekar"],
		"choice_tokens": ["trophy", "gold", "stand", "pedestal", "award", "prize"],
		"unique_tokens": ["trophy", "golden_skillet", "skillet_stand"],
	},
	{
		"prop_id": "case2_picnic_stove",
		"case_index": 2,
		"choice_index": 1,
		"pos": Vector2(1038.0, 474.0),
		"title": "Общая печка-скамейка",
		"subtitle": "Указ Совета · Сковородка пекарни",
		"toast": "♥ Из общей печки у пекарни тянется тёплый аромат блинчиков и ягодного варенья! (+3 пушистости)",
		"tooltip_y": -34.0,
		"interact_radius": 24.0,
		"light_color": Color(1.00, 0.68, 0.28, 1.0),
		"light_radius": 58.0,
		"light_strength": 0.78,
		"light_offset": Vector2(-4.0, -10.0),
		"effect_ids": [
			"bakery_picnic_stove", "shared_picnic_stove", "picnic_stove_bench",
			"picnic_stove", "case2_picnic_stove", "bakery_shared_stove",
			"skillet_shared_stove", "decree_picnic_stove",
		],
		"case_tokens": ["bakery", "skillet", "pan", "case2", "case_2", "pekar"],
		"choice_tokens": ["stove", "picnic", "bench", "shared", "hearth", "oven", "pech"],
		"unique_tokens": ["stove", "picnic_stove", "shared_stove"],
	},
	{
		"prop_id": "case2_recipe_board",
		"case_index": 2,
		"choice_index": 2,
		"pos": Vector2(968.0, 496.0),
		"title": "Доска рецептов пекарни",
		"subtitle": "Указ Совета · Сковородка пекарни",
		"toast": "◆ На доске вывешены секреты ягодных оладий и пирогов — печь может каждый! (+3 пушистости)",
		"tooltip_y": -38.0,
		"interact_radius": 22.0,
		"light_color": Color(1.00, 0.86, 0.52, 1.0),
		"light_radius": 38.0,
		"light_strength": 0.46,
		"light_offset": Vector2(0.0, -18.0),
		"effect_ids": [
			"bakery_recipe_board", "skillet_recipe_board", "recipe_board",
			"case2_recipe_board", "decree_recipe_board", "bakery_recipes",
		],
		"case_tokens": ["bakery", "skillet", "pan", "case2", "case_2", "pekar"],
		"choice_tokens": ["recipe", "board", "menu", "chalk", "list", "dosk"],
		"unique_tokens": ["recipe", "recipe_board"],
	},

	# ── Case 3: Barrier Peas (by Barrier Edge at 116, 446) ──
	{
		"prop_id": "case3_strawberry_patch",
		"case_index": 3,
		"choice_index": 0,
		"pos": Vector2(154.0, 412.0),
		"title": "Грядка дикой земляники",
		"subtitle": "Указ Совета · Горошек у Барьера",
		"toast": "♥ Вместо шаловливого горошка у Барьера цветёт и алеет душистая дикая земляника! (+3 пушистости)",
		"tooltip_y": -26.0,
		"interact_radius": 26.0,
		"light_color": Color(1.00, 0.72, 0.80, 1.0),
		"light_radius": 38.0,
		"light_strength": 0.44,
		"light_offset": Vector2(0.0, -6.0),
		"effect_ids": [
			"barrier_strawberry_patch", "pea_strawberry_patch", "wild_strawberry_patch",
			"strawberry_patch", "case3_strawberry_patch", "decree_strawberry_patch",
			"barrier_strawberries", "replace_peas_strawberries",
		],
		"case_tokens": ["barrier", "pea", "peas", "case3", "case_3", "goroh"],
		"choice_tokens": ["strawb", "berry", "patch", "zemlyan", "replace", "garden"],
		"unique_tokens": ["strawb", "zemlyan"],
	},
	{
		"prop_id": "case3_pea_sign",
		"case_index": 3,
		"choice_index": 1,
		"pos": Vector2(158.0, 504.0),
		"title": "Знак «Осторожно: горошек!»",
		"subtitle": "Указ Совета · Горошек у Барьера",
		"toast": "◆ «Осторожно: горошек! После заката — не больше трёх стручков!» Малыши хихикают. (+3 пушистости)",
		"tooltip_y": -38.0,
		"interact_radius": 22.0,
		"light_color": Color(1.00, 0.86, 0.46, 1.0),
		"light_radius": 40.0,
		"light_strength": 0.48,
		"light_offset": Vector2(0.0, -20.0),
		"effect_ids": [
			"barrier_pea_sign", "pea_warning_sign", "warning_sign_peas",
			"pea_sign", "case3_pea_sign", "decree_pea_sign",
			"barrier_warning_sign", "caution_peas",
		],
		"case_tokens": ["barrier", "pea", "peas", "case3", "case_3", "goroh"],
		"choice_tokens": ["sign", "warn", "caution", "poster", "znak", "ostorozh"],
		"unique_tokens": ["pea_sign", "warning_sign", "caution_pea", "ostorozh"],
	},
	{
		"prop_id": "case3_rune_lantern",
		"case_index": 3,
		"choice_index": 2,
		"pos": Vector2(114.0, 398.0),
		"title": "Рунный фонарь Барьера",
		"subtitle": "Указ Совета · Горошек у Барьера",
		"toast": "✦ Рунный фонарь мягко гудит и бережёт тишину Барьера даже в самые озорные вечера! (+3 пушистости)",
		"tooltip_y": -44.0,
		"interact_radius": 24.0,
		"light_color": Color(0.56, 0.94, 1.00, 1.0),
		"light_radius": 72.0,
		"light_strength": 0.90,
		"light_offset": Vector2(0.0, -26.0),
		"effect_ids": [
			"barrier_rune_lantern", "pea_rune_lantern", "rune_lantern",
			"case3_rune_lantern", "decree_rune_lantern", "barrier_lantern",
			"barrier_ward_lantern", "glowing_rune_lantern",
		],
		"case_tokens": ["barrier", "pea", "peas", "case3", "case_3", "goroh"],
		"choice_tokens": ["rune", "ward", "magic", "lantern", "lamp", "runn"],
		"unique_tokens": ["rune_lantern", "barrier_lantern", "barrier_rune", "ward_lantern"],
	},

	# ── Case 4: Puhsteval Host (on Central Square) ──
	{
		"prop_id": "case4_lantern_canopy",
		"case_index": 4,
		"choice_index": 0,
		"pos": Vector2(738.0, 636.0),
		"title": "Тёплый фонарный навес",
		"subtitle": "Указ Совета · Ведущий Пухстеваля",
		"toast": "✦ Под тёплым фонарным навесом на площади уютно кружить и петь даже в сумерках! (+3 пушистости)",
		"tooltip_y": -54.0,
		"interact_radius": 28.0,
		"light_color": Color(1.00, 0.80, 0.42, 1.0),
		"light_radius": 84.0,
		"light_strength": 0.90,
		"light_offset": Vector2(0.0, -34.0),
		"effect_ids": [
			"puhsteval_lantern_canopy", "festival_lantern_canopy", "warm_lantern_canopy",
			"lantern_canopy", "case4_lantern_canopy", "decree_lantern_canopy",
			"host_lantern_canopy", "square_lantern_canopy",
		],
		"case_tokens": ["puhsteval", "festival", "host", "case4", "case_4", "square", "plaza"],
		"choice_tokens": ["canopy", "warm", "tent", "naves", "lantern", "string"],
		"unique_tokens": ["canopy", "naves"],
	},
	{
		"prop_id": "case4_confetti_arch",
		"case_index": 4,
		"choice_index": 1,
		"pos": Vector2(912.0, 618.0),
		"title": "Арка флажков и конфетти",
		"subtitle": "Указ Совета · Ведущий Пухстеваля",
		"toast": "★ Разноцветные флажки трепещут на ветру и осыпают прохожих искорками праздника! (+3 пушистости)",
		"tooltip_y": -54.0,
		"interact_radius": 26.0,
		"light_color": Color(1.00, 0.78, 0.86, 1.0),
		"light_radius": 62.0,
		"light_strength": 0.72,
		"light_offset": Vector2(0.0, -32.0),
		"effect_ids": [
			"puhsteval_confetti_arch", "festival_confetti_arch", "confetti_flagpole_arch",
			"confetti_arch", "case4_confetti_arch", "decree_confetti_arch",
			"puhsteval_flagpole_arch", "host_confetti_arch", "flagpole_arch",
		],
		"case_tokens": ["puhsteval", "festival", "host", "case4", "case_4", "square", "plaza"],
		"choice_tokens": ["confetti", "flag", "arch", "bunting", "ribbon", "flazh"],
		"unique_tokens": ["confetti", "flagpole", "flazh"],
	},
	{
		"prop_id": "case4_chronicle_podium",
		"case_index": 4,
		"choice_index": 2,
		"pos": Vector2(834.0, 686.0),
		"title": "Трибуна летописца",
		"subtitle": "Указ Совета · Ведущий Пухстеваля",
		"toast": "◆ С Трибуны летописца на площади читают сказки, указы и стихи о подвигах Попухово! (+3 пушистости)",
		"tooltip_y": -44.0,
		"interact_radius": 24.0,
		"light_color": Color(1.00, 0.86, 0.44, 1.0),
		"light_radius": 52.0,
		"light_strength": 0.68,
		"light_offset": Vector2(0.0, -24.0),
		"effect_ids": [
			"puhsteval_chronicle_podium", "festival_chronicle_podium", "chronicle_podium_banner",
			"chronicle_podium", "case4_chronicle_podium", "decree_chronicle_podium",
			"host_chronicle_podium", "podium_banner",
		],
		"case_tokens": ["puhsteval", "festival", "host", "case4", "case_4", "square", "plaza"],
		"choice_tokens": ["chronicle", "podium", "banner", "speech", "stage", "tribun", "letopis"],
		"unique_tokens": ["chronicle", "podium", "tribun", "letopis"],
	},

	# ── Case 5: Bramble Lanterns (along South-East Path to Brambles) ──
	{
		"prop_id": "case5_mushroom_lanterns",
		"case_index": 5,
		"choice_index": 0,
		"pos": Vector2(1186.0, 826.0),
		"title": "Грибные фонарики тропы",
		"subtitle": "Указ Совета · Фонари у Терновника",
		"toast": "✦ Тёплые грибные фонарики мягко освещают всю юго-восточную тропу к Терновнику! (+3 пушистости)",
		"tooltip_y": -44.0,
		"interact_radius": 26.0,
		"light_color": Color(1.00, 0.78, 0.36, 1.0),
		"light_radius": 74.0,
		"light_strength": 0.88,
		"light_offset": Vector2(0.0, -24.0),
		"companion_offsets": [Vector2(-84.0, -8.0), Vector2(138.0, 76.0)],
		"effect_ids": [
			"bramble_mushroom_lanterns", "hanging_mushroom_lanterns", "mushroom_lanterns",
			"case5_mushroom_lanterns", "decree_mushroom_lanterns", "bramble_lanterns_mushroom",
			"trail_mushroom_lanterns",
		],
		"case_tokens": ["bramble", "lanterns", "trail", "case5", "case_5", "ternov"],
		"choice_tokens": ["mushroom", "mush", "fung", "grib", "hanging"],
		"unique_tokens": ["mushroom", "grib_lantern"],
	},
	{
		"prop_id": "case5_snezh_patrol",
		"case_index": 5,
		"choice_index": 1,
		"pos": Vector2(1262.0, 864.0),
		"title": "Пост патруля Супер-Снежа",
		"subtitle": "Указ Совета · Фонари у Терновника",
		"toast": "★ Супер-Снеж на страже тропы! Колючки обходят этот знак стороной! (+3 пушистости)",
		"tooltip_y": -44.0,
		"interact_radius": 24.0,
		"light_color": Color(0.60, 0.90, 1.00, 1.0),
		"light_radius": 58.0,
		"light_strength": 0.78,
		"light_offset": Vector2(0.0, -26.0),
		"effect_ids": [
			"bramble_snezh_patrol", "super_snezh_patrol_sign", "super_snezh_patrol",
			"snezh_patrol", "case5_snezh_patrol", "decree_snezh_patrol",
			"bramble_patrol_sign", "patrol_sign",
		],
		"case_tokens": ["bramble", "lanterns", "trail", "case5", "case_5", "ternov"],
		"choice_tokens": ["snezh", "patrol", "super", "hero", "guard", "cape"],
		"unique_tokens": ["patrol", "super_snezh", "snezh_patrol"],
	},
	{
		"prop_id": "case5_starlight_stones",
		"case_index": 5,
		"choice_index": 2,
		"pos": Vector2(1214.0, 916.0),
		"title": "Звёздные камни-проводники",
		"subtitle": "Указ Совета · Фонари у Терновника",
		"toast": "★ Камни-проводники мерцают мягким звёздным светом, выводя путников прямо к дому! (+3 пушистости)",
		"tooltip_y": -32.0,
		"interact_radius": 24.0,
		"light_color": Color(0.76, 0.86, 1.00, 1.0),
		"light_radius": 62.0,
		"light_strength": 0.80,
		"light_offset": Vector2(0.0, -10.0),
		"companion_offsets": [Vector2(-58.0, -58.0), Vector2(94.0, 40.0)],
		"effect_ids": [
			"bramble_starlight_stones", "starlight_guide_stones", "guide_stones",
			"starlight_stones", "case5_starlight_stones", "decree_starlight_stones",
			"bramble_guide_stones",
		],
		"case_tokens": ["bramble", "lanterns", "trail", "case5", "case_5", "ternov"],
		"choice_tokens": ["star", "stone", "guide", "cairn", "kamen", "zvezd"],
		"unique_tokens": ["starlight", "guide_stone", "cairn"],
	},

	# ── Case 6: Ancient Puh-Puh Fair (at Western Village Edge) ──
	{
		"prop_id": "case6_cushion_basket",
		"case_index": 6,
		"choice_index": 0,
		"pos": Vector2(382.0, 588.0),
		"title": "Корзинка мягких подушек",
		"subtitle": "Указ Совета · Ярмарка Пух-Пуха",
		"toast": "♥ Мягкие пуховые подушки у околицы — Древний Пух-Пух сам обожает на них дремать! (+3 пушистости)",
		"tooltip_y": -32.0,
		"interact_radius": 24.0,
		"light_color": Color(1.00, 0.88, 0.68, 1.0),
		"light_radius": 44.0,
		"light_strength": 0.52,
		"light_offset": Vector2(0.0, -12.0),
		"effect_ids": [
			"fair_cushion_basket", "puhpuh_cushion_basket", "ancient_cushion_basket",
			"cozy_cushion_basket", "cushion_basket", "case6_cushion_basket",
			"decree_cushion_basket",
		],
		"case_tokens": ["fair", "ancient", "puhpuh", "puh_puh", "case6", "case_6", "yarmark"],
		"choice_tokens": ["cushion", "pillow", "basket", "podush", "korzin", "cozy"],
		"unique_tokens": ["cushion", "pillow", "podush", "cushion_basket"],
	},
	{
		"prop_id": "case6_giant_yarn",
		"case_index": 6,
		"choice_index": 1,
		"pos": Vector2(342.0, 560.0),
		"title": "Гигантский клубок-отвлекалка",
		"subtitle": "Указ Совета · Ярмарка Пух-Пуха",
		"toast": "✦ Огромный разноцветный клубок катается по полянке — устоять невозможно даже древним духам! (+3 пушистости)",
		"tooltip_y": -36.0,
		"interact_radius": 24.0,
		"light_color": Color(1.00, 0.78, 0.62, 1.0),
		"light_radius": 42.0,
		"light_strength": 0.50,
		"light_offset": Vector2(0.0, -14.0),
		"effect_ids": [
			"fair_giant_yarn", "puhpuh_giant_yarn", "ancient_giant_yarn",
			"giant_yarn_ball", "giant_yarn_toy", "case6_giant_yarn",
			"decree_giant_yarn", "yarn_distraction",
		],
		"case_tokens": ["fair", "ancient", "puhpuh", "puh_puh", "case6", "case_6", "yarmark"],
		"choice_tokens": ["yarn", "ball", "toy", "distract", "klubok"],
		"unique_tokens": ["yarn", "klubok", "distract"],
	},
	{
		"prop_id": "case6_rulebook_lectern",
		"case_index": 6,
		"choice_index": 2,
		"pos": Vector2(414.0, 620.0),
		"title": "Книга правил Хозяина Болот",
		"subtitle": "Указ Совета · Ярмарка Пух-Пуха",
		"toast": "◆ «Правило №1: пух беречь, чай делить, горошек на ночь не прятать!» — Хозяин Болот. (+3 пушистости)",
		"tooltip_y": -44.0,
		"interact_radius": 24.0,
		"light_color": Color(0.62, 0.96, 0.76, 1.0),
		"light_radius": 58.0,
		"light_strength": 0.76,
		"light_offset": Vector2(0.0, -24.0),
		"effect_ids": [
			"fair_rulebook_lectern", "puhpuh_rulebook_lectern", "ancient_rulebook_lectern",
			"swamp_rulebook_lectern", "rulebook_lectern", "case6_rulebook_lectern",
			"decree_rulebook_lectern", "book_of_rules", "swamp_master_lectern",
		],
		"case_tokens": ["fair", "ancient", "puhpuh", "puh_puh", "case6", "case_6", "yarmark"],
		"choice_tokens": ["rule", "book", "lectern", "codex", "swamp", "kniga", "pravil"],
		"unique_tokens": ["rulebook", "lectern", "codex", "book_of_rules"],
	},
]


class TooltipPlaque extends Node2D:
	## Crisp Cyrillic floating tooltip plaque rendered at 0.25x scale with TEXTURE_FILTER_LINEAR
	## over a dark-oak gold-trimmed micro-frame (mirrors SpeechBubbleOverlay clarity).
	const TEXT_SCALE := 0.25
	var title_text: String = ""
	var subtitle_text: String = ""
	var _title_para: TextParagraph
	var _sub_para: TextParagraph
	var _box_w: float = 160.0
	var _box_h: float = 54.0
	var _text_node: TooltipTextLayer

	class TooltipTextLayer extends Node2D:
		var title_para: TextParagraph
		var sub_para: TextParagraph
		var title_pos: Vector2 = Vector2.ZERO
		var sub_pos: Vector2 = Vector2.ZERO

		func _init() -> void:
			texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

		func _draw() -> void:
			if title_para != null:
				title_para.draw(get_canvas_item(), title_pos + Vector2(1.0, 1.0), Color(0.10, 0.04, 0.01, 0.92))
				title_para.draw(get_canvas_item(), title_pos, Color(1.00, 0.94, 0.72, 1.0))
			if sub_para != null:
				sub_para.draw(get_canvas_item(), sub_pos, Color(0.92, 0.84, 0.68, 0.95))

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		scale = Vector2(TEXT_SCALE, TEXT_SCALE)
		z_index = 40
		visible = false

	func setup(title_str: String, sub_str: String) -> void:
		title_text = title_str
		subtitle_text = sub_str
		if _text_node == null:
			_text_node = TooltipTextLayer.new()
			add_child(_text_node)
		var bold_font: Font = PopuhovoTheme.get_bold_font()
		var body_font: Font = PopuhovoTheme.get_body_font()
		if bold_font == null:
			return
		_title_para = TextParagraph.new()
		_title_para.alignment = HORIZONTAL_ALIGNMENT_CENTER
		_title_para.add_string(title_text, bold_font, 20)
		_title_para.width = -1.0
		var t_sz: Vector2 = _title_para.get_size()

		_sub_para = TextParagraph.new()
		_sub_para.alignment = HORIZONTAL_ALIGNMENT_CENTER
		if body_font != null and not subtitle_text.is_empty():
			_sub_para.add_string(subtitle_text, body_font, 15)
		_sub_para.width = -1.0
		var s_sz: Vector2 = _sub_para.get_size()

		var inner_w: float = maxf(136.0, maxf(ceilf(t_sz.x), ceilf(s_sz.x)) + 16.0)
		_title_para.width = inner_w
		_sub_para.width = inner_w
		_box_w = ceilf((inner_w + 28.0) / 8.0) * 8.0
		_box_h = ceilf((t_sz.y + s_sz.y + 24.0) / 4.0) * 4.0

		_text_node.title_para = _title_para
		_text_node.sub_para = _sub_para
		_text_node.title_pos = Vector2(-inner_w * 0.5, -_box_h - 10.0 + 9.0)
		_text_node.sub_pos = Vector2(-inner_w * 0.5, -_box_h - 10.0 + 12.0 + t_sz.y)
		_text_node.queue_redraw()
		queue_redraw()

	func _draw() -> void:
		if not visible:
			return
		var x0: float = -_box_w * 0.5
		var y0: float = -_box_h - 10.0
		var ol := Color(0.14, 0.07, 0.03, 0.96)
		var rim := Color(0.86, 0.67, 0.30, 0.96)
		var fill := Color(0.24, 0.14, 0.07, 0.94)
		var inner_hi := Color(0.36, 0.22, 0.12, 0.90)

		draw_rect(Rect2(x0 - 4.0, y0 - 4.0, _box_w + 8.0, _box_h + 8.0), ol)
		draw_rect(Rect2(x0, y0, _box_w, _box_h), rim)
		draw_rect(Rect2(x0 + 4.0, y0 + 4.0, _box_w - 8.0, _box_h - 8.0), fill)
		draw_rect(Rect2(x0 + 4.0, y0 + 4.0, _box_w - 8.0, 4.0), inner_hi)
		# Tiny bottom pointer tail
		draw_rect(Rect2(-8.0, y0 + _box_h, 16.0, 4.0), ol)
		draw_rect(Rect2(-4.0, y0 + _box_h, 8.0, 8.0), rim)
		draw_rect(Rect2(-4.0, y0 + _box_h + 8.0, 8.0, 4.0), ol)


class CompanionTrailPiece extends Node2D:
	## Independently Y-sorted companion piece for multi-point SE trail decrees
	## (hanging mushroom lanterns or starlight guide stones).
	var prop_id: String = ""
	var piece_index: int = 1
	var clock: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	func _draw() -> void:
		if prop_id == "case5_mushroom_lanterns":
			DecreePropNode.draw_mushroom_lantern_post(self, clock, float(piece_index) * 1.35)
		elif prop_id == "case5_starlight_stones":
			DecreePropNode.draw_starlight_stone_piece(self, clock, float(piece_index) * 1.70)


class MicroLabelNode extends Node2D:
	## Tiny world-space crisp Cyrillic micro-caption (e.g. for pea warning sign / rulebook).
	var text: String = ""
	var font_color: Color = Color(0.22, 0.10, 0.04, 1.0)
	var font_size: int = 16
	var _para: TextParagraph

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		scale = Vector2(0.20, 0.20)
		z_index = 3

	func set_caption(txt: String, col: Color, sz: int = 16) -> void:
		text = txt
		font_color = col
		font_size = sz
		var f: Font = PopuhovoTheme.get_bold_font()
		if f != null:
			_para = TextParagraph.new()
			_para.alignment = HORIZONTAL_ALIGNMENT_CENTER
			_para.add_string(text, f, font_size)
			_para.width = -1.0
		queue_redraw()

	func _draw() -> void:
		if _para == null:
			return
		var sz: Vector2 = _para.get_size()
		_para.draw(get_canvas_item(), Vector2(-sz.x * 0.5, -sz.y * 0.5), font_color)


class ConfettiArchTopOverlay extends Node2D:
	## Overhead bunting garland, finials & confetti drawn at z_index = 8 so the
	## player walks cleanly UNDER case4_confetti_arch while pillars Y-sort.
	var clock: float = 0.0
	var phase: float = 0.0

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = 8

	func _draw() -> void:
		var flag_cols: Array[Color] = [
			Color("#ff668c"), Color("#ffd84d"), Color("#56d6b4"),
			Color("#66b4ff"), Color("#c884ff"),
		]
		# Top fluttering pennant flags & golden finials atop both pillars
		for side: float in [-24.0, 24.0]:
			var wave: float = roundf(sin(clock * 4.5 + phase + side * 0.1) * 1.5)
			var dir: float = -1.0 if side < 0.0 else 1.0
			var fcol: Color = Color("#ff668c") if side < 0.0 else Color("#56d6b4")
			DecreePropNode.px(self, side + (dir * 2.0 if dir > 0.0 else -10.0), -45.0 + wave * 0.4, 9.0, 5.0, fcol)
			DecreePropNode.px(self, side - 2.0, -48.0, 4.0, 4.0, Color("#ffe066"))

		# Curved festive garland rope + 7 colorful triangular bunting flags overhead
		var pts := PackedVector2Array()
		for s: int in range(13):
			var t: float = float(s) / 12.0
			var x: float = lerpf(-24.0, 24.0, t)
			var y: float = -41.0 + sin(t * PI) * 8.0
			pts.append(Vector2(x, y))
		draw_polyline(pts, Color("#4a2c16"), 1.6, false)

		for i: int in range(7):
			var t: float = (float(i) + 0.5) / 7.0
			var x: float = lerpf(-21.0, 21.0, t)
			var y: float = -41.0 + sin(t * PI) * 8.0
			var flutter: float = sin(clock * 5.0 + float(i) * 0.9 + phase) * 1.2
			var fpts := PackedVector2Array([
				Vector2(x - 3.0, y),
				Vector2(x + 3.0, y),
				Vector2(x + flutter, y + 7.5),
			])
			draw_colored_polygon(fpts, flag_cols[i % flag_cols.size()])

		# Continuous gentle drifting pixel confetti fluttering from the upper garland
		for i: int in range(8):
			var fi: float = float(i)
			var p: float = fmod(clock * 0.42 + fi * 0.14 + phase, 1.0)
			var cx: float = floorf(-18.0 + fi * 5.2 + sin(clock * 2.6 + fi * 1.7) * 4.0)
			var cy: float = floorf(-36.0 + p * 34.0)
			var a: float = sin(p * PI) * 0.90
			var c: Color = flag_cols[i % flag_cols.size()]
			DecreePropNode.px(self, cx, cy, 2.0, 2.0, Color(c.r, c.g, c.b, a))


class DecreePropNode extends Node2D:
	var owner_layer: VillageDecreesLayer
	var spec: Dictionary = {}
	var prop_id: String = ""
	var clock: float = 0.0

	var _area: Area2D
	var _tooltip: TooltipPlaque
	var _micro_label: MicroLabelNode
	var _confetti_top_overlay: ConfettiArchTopOverlay
	var _companions: Array[CompanionTrailPiece] = []
	var _hovered: bool = false
	var _player_near: bool = false
	var _tooltip_alpha: float = 0.0
	var _last_fluff_day: int = -1
	var _phase: float = 0.0
	var _burst_motes: Array[Dictionary] = []

	func _init() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		y_sort_enabled = true

	func setup(layer_ref: VillageDecreesLayer, decree_spec: Dictionary, seed_idx: int) -> void:
		owner_layer = layer_ref
		spec = decree_spec
		prop_id = str(decree_spec.get("prop_id", ""))
		position = decree_spec.get("pos", Vector2.ZERO) as Vector2
		_phase = float(seed_idx) * 0.93

		_area = Area2D.new()
		_area.name = "InteractArea"
		_area.collision_layer = 4
		_area.collision_mask = 0
		_area.input_pickable = true
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = float(decree_spec.get("interact_radius", 24.0))
		col.shape = shape
		col.position = Vector2(0.0, -8.0)
		_area.add_child(col)
		_area.mouse_entered.connect(_on_mouse_entered)
		_area.mouse_exited.connect(_on_mouse_exited)
		_area.input_event.connect(_on_area_input_event)
		add_child(_area)

		_tooltip = TooltipPlaque.new()
		_tooltip.position = Vector2(0.0, float(decree_spec.get("tooltip_y", -36.0)))
		_tooltip.setup(str(decree_spec.get("title", "")), str(decree_spec.get("subtitle", "")))
		add_child(_tooltip)

		if prop_id == "case3_pea_sign":
			_micro_label = MicroLabelNode.new()
			_micro_label.position = Vector2(0.0, -14.5)
			_micro_label.set_caption("Осторожно: горошек!", Color(0.28, 0.11, 0.04, 1.0), 15)
			add_child(_micro_label)
		elif prop_id == "case6_rulebook_lectern":
			_micro_label = MicroLabelNode.new()
			_micro_label.position = Vector2(0.0, -32.0)
			_micro_label.set_caption("Правила Болот", Color(1.00, 0.93, 0.64, 0.96), 14)
			add_child(_micro_label)
		elif prop_id == "case4_confetti_arch":
			_confetti_top_overlay = ConfettiArchTopOverlay.new()
			_confetti_top_overlay.name = "ConfettiArchTopOverlay"
			_confetti_top_overlay.phase = _phase
			add_child(_confetti_top_overlay)

		# Spawn companion pieces for multi-point SE trail decrees so each Y-sorts individually
		var comp_raw: Variant = decree_spec.get("companion_offsets", [])
		if typeof(comp_raw) == TYPE_ARRAY:
			var idx: int = 1
			for off_raw: Variant in (comp_raw as Array):
				if off_raw is Vector2:
					var piece := CompanionTrailPiece.new()
					piece.prop_id = prop_id
					piece.piece_index = idx
					piece.position = off_raw as Vector2
					add_child(piece)
					_companions.append(piece)
					idx += 1

	func _on_mouse_entered() -> void:
		if owner_layer != null and owner_layer.is_ui_locked():
			return
		_hovered = true

	func _on_mouse_exited() -> void:
		_hovered = false

	func _on_area_input_event(_vp: Node, event: InputEvent, _shape_idx: int) -> void:
		if not visible or (owner_layer != null and owner_layer.is_ui_locked()):
			return
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				get_viewport().set_input_as_handled()
				var p: Node = owner_layer.get_active_player() if owner_layer != null else null
				interact(p)

	func get_prompt() -> String:
		return "[E] %s" % str(spec.get("title", "Указ Совета"))

	func interact(player_node: Node) -> void:
		if player_node != null and player_node.has_method("play_interaction_emote"):
			var emote: String = "peek"
			if prop_id == "case2_picnic_stove":
				emote = "sniff"
			elif prop_id == "case3_rune_lantern" or prop_id == "case5_starlight_stones":
				emote = "pray"
			elif prop_id == "case6_rulebook_lectern" or prop_id == "case2_recipe_board" or prop_id == "case4_chronicle_podium":
				emote = "study"
			elif prop_id == "case6_giant_yarn" or prop_id == "case4_confetti_arch":
				emote = "play"
			player_node.call("play_interaction_emote", emote, 0.85, global_position)

		if prop_id == "case1_bird_perch" or prop_id == "case3_rune_lantern" or prop_id == "case5_starlight_stones":
			AudioSystem.play_flute_note(987.77, 0.24, 0.14)
		elif prop_id == "case6_giant_yarn":
			AudioSystem.play_boing()
		elif prop_id == "case6_cushion_basket":
			AudioSystem.play_purr()
		else:
			AudioSystem.play_pickup()

		var today: int = TimeSystem.total_days
		if _last_fluff_day != today:
			_last_fluff_day = today
			FluffSystem.change_fluffiness(3)

		_spawn_interact_burst()
		var toast_txt: String = str(spec.get("toast", ""))
		if not toast_txt.is_empty():
			EventBus.toast_message.emit(toast_txt)

	func _spawn_interact_burst() -> void:
		var palette: Array[Color] = _get_season_palette()
		for i: int in range(10):
			var ang: float = (float(i) / 10.0) * TAU + randf_range(-0.18, 0.18)
			var spd: float = randf_range(16.0, 34.0)
			_burst_motes.append({
				"pos": Vector2(0.0, -16.0),
				"vel": Vector2(cos(ang) * spd, sin(ang) * spd * 0.72 - 14.0),
				"age": 0.0,
				"life": randf_range(0.55, 0.90),
				"col": palette[i % palette.size()],
			})

	func _get_season_palette() -> Array[Color]:
		var sid: String = str(TimeSystem.season_id)
		var raw: Variant = SEASON_SPARKLE_COLORS.get(sid, SEASON_SPARKLE_COLORS["summer"])
		var out: Array[Color] = []
		if typeof(raw) == TYPE_ARRAY:
			for c_raw: Variant in (raw as Array):
				if c_raw is Color:
					out.append(c_raw as Color)
		if out.is_empty():
			out.append(Color(1.0, 0.92, 0.48, 0.92))
		return out

	func tick(delta: float, player_pos: Vector2, has_player: bool) -> void:
		clock += delta
		_player_near = has_player and global_position.distance_squared_to(player_pos) <= 2116.0  # 46px
		var want_tip: bool = (_hovered or _player_near) and (owner_layer == null or not owner_layer.is_ui_locked())
		var target_a: float = 1.0 if want_tip else 0.0
		_tooltip_alpha = move_toward(_tooltip_alpha, target_a, delta * 5.2)
		if _tooltip != null:
			_tooltip.visible = _tooltip_alpha > 0.02
			if _tooltip.visible:
				var base_y: float = float(spec.get("tooltip_y", -36.0))
				_tooltip.position.y = base_y + sin(clock * 2.8 + _phase) * 1.2
				_tooltip.modulate.a = _tooltip_alpha

		for i: int in range(_burst_motes.size() - 1, -1, -1):
			var m: Dictionary = _burst_motes[i]
			var age: float = float(m["age"]) + delta
			if age >= float(m["life"]):
				_burst_motes.remove_at(i)
				continue
			var pos: Vector2 = m["pos"] as Vector2
			var vel: Vector2 = m["vel"] as Vector2
			vel.y += 26.0 * delta
			pos += vel * delta
			m["pos"] = pos
			m["vel"] = vel
			m["age"] = age

		for comp: CompanionTrailPiece in _companions:
			if is_instance_valid(comp):
				comp.clock = clock
				comp.queue_redraw()
		if _confetti_top_overlay != null and is_instance_valid(_confetti_top_overlay):
			_confetti_top_overlay.clock = clock
			_confetti_top_overlay.queue_redraw()
		queue_redraw()

	func get_dynamic_lights() -> Array[Dictionary]:
		var lights: Array[Dictionary] = []
		if not visible:
			return lights
		var l_col_raw: Variant = spec.get("light_color", null)
		if not (l_col_raw is Color):
			return lights
		var l_col: Color = l_col_raw as Color
		var l_rad: float = float(spec.get("light_radius", 48.0))
		var l_str: float = float(spec.get("light_strength", 0.65))
		var l_off: Vector2 = spec.get("light_offset", Vector2(0.0, -16.0)) as Vector2
		var pulse: float = 0.88 + 0.12 * sin(clock * 3.4 + _phase)
		lights.append({
			"pos": global_position + l_off,
			"radius": l_rad,
			"color": l_col,
			"strength": l_str * pulse,
		})
		for i: int in range(_companions.size()):
			var comp: CompanionTrailPiece = _companions[i]
			if is_instance_valid(comp):
				var cpulse: float = 0.88 + 0.12 * sin(clock * 3.2 + _phase + float(i + 1) * 1.4)
				lights.append({
					"pos": comp.global_position + l_off,
					"radius": l_rad * 0.92,
					"color": l_col,
					"strength": l_str * cpulse,
				})
		return lights

	static func px(ci: CanvasItem, x: float, y: float, w: float, h: float, col: Color) -> void:
		ci.draw_rect(Rect2(floorf(x), floorf(y), w, h), col)

	static func draw_shadow(ci: CanvasItem, center: Vector2, rx: float, ry: float, alpha: float = 0.24) -> void:
		var col := Color(0.08, 0.18, 0.07, alpha)
		var ryi: int = maxi(1, int(round(ry)))
		for dy: int in range(-ryi, ryi + 1):
			var ratio: float = float(dy) / maxf(1.0, ry)
			var hw: float = floorf(rx * sqrt(maxf(0.0, 1.0 - ratio * ratio)))
			if hw >= 1.0:
				ci.draw_rect(Rect2(floorf(center.x - hw), floorf(center.y + float(dy)), hw * 2.0, 1.0), col)

	static func draw_twinkle_star(ci: CanvasItem, pos: Vector2, radius: float, col: Color) -> void:
		var cx: float = floorf(pos.x)
		var cy: float = floorf(pos.y)
		var r: float = floorf(radius)
		ci.draw_rect(Rect2(cx, cy - r, 1.0, r * 2.0 + 1.0), col)
		ci.draw_rect(Rect2(cx - r, cy, r * 2.0 + 1.0, 1.0), col)
		ci.draw_rect(Rect2(cx, cy, 1.0, 1.0), Color(1.0, 1.0, 0.96, minf(1.0, col.a + 0.15)))

	func _draw_seasonal_sparkles(top_y: float, spread_x: float) -> void:
		var palette: Array[Color] = _get_season_palette()
		var is_winter: bool = str(TimeSystem.season_id) == "winter"
		for i: int in range(3):
			var fi: float = float(i)
			var p: float = fmod(clock * 0.36 + fi * 0.33 + _phase * 0.19, 1.0)
			var alpha: float = sin(p * PI) * 0.88
			if alpha <= 0.04:
				continue
			var sx: float = floorf(sin(clock * 1.45 + fi * 2.3 + _phase) * spread_x)
			var sy: float = floorf((top_y - 12.0 + p * 16.0) if is_winter else (top_y - p * 14.0))
			var base: Color = palette[i % palette.size()]
			var col := Color(base.r, base.g, base.b, alpha)
			draw_twinkle_star(self, Vector2(sx, sy), 1.0 if i % 2 == 0 else 2.0, col)

		for m: Dictionary in _burst_motes:
			var p: float = float(m["age"]) / maxf(0.01, float(m["life"]))
			var a: float = sin((1.0 - p) * PI * 0.5)
			var base_c: Color = m["col"] as Color
			var mp: Vector2 = m["pos"] as Vector2
			draw_twinkle_star(self, mp, 2.0 if p < 0.45 else 1.0, Color(base_c.r, base_c.g, base_c.b, a))

	func _draw() -> void:
		match prop_id:
			"case1_swap_table":
				_draw_swap_table()
				_draw_seasonal_sparkles(-18.0, 14.0)
			"case1_bird_perch":
				_draw_bird_perch()
				_draw_seasonal_sparkles(-30.0, 11.0)
			"case1_lost_chest":
				_draw_lost_chest()
				_draw_seasonal_sparkles(-16.0, 11.0)
			"case2_skillet_trophy":
				_draw_skillet_trophy()
				_draw_seasonal_sparkles(-24.0, 10.0)
			"case2_picnic_stove":
				_draw_picnic_stove()
				_draw_seasonal_sparkles(-20.0, 14.0)
			"case2_recipe_board":
				_draw_recipe_board()
				_draw_seasonal_sparkles(-26.0, 11.0)
			"case3_strawberry_patch":
				_draw_strawberry_patch()
				_draw_seasonal_sparkles(-12.0, 18.0)
			"case3_pea_sign":
				_draw_pea_warning_sign()
				_draw_seasonal_sparkles(-26.0, 11.0)
			"case3_rune_lantern":
				_draw_barrier_rune_lantern()
				_draw_seasonal_sparkles(-32.0, 12.0)
			"case4_lantern_canopy":
				_draw_lantern_canopy()
				_draw_seasonal_sparkles(-38.0, 26.0)
			"case4_confetti_arch":
				_draw_confetti_arch()
				_draw_seasonal_sparkles(-40.0, 24.0)
			"case4_chronicle_podium":
				_draw_chronicle_podium()
				_draw_seasonal_sparkles(-30.0, 12.0)
			"case5_mushroom_lanterns":
				draw_mushroom_lantern_post(self, clock, _phase)
				_draw_seasonal_sparkles(-28.0, 10.0)
			"case5_snezh_patrol":
				_draw_snezh_patrol_sign()
				_draw_seasonal_sparkles(-30.0, 12.0)
			"case5_starlight_stones":
				draw_starlight_stone_piece(self, clock, _phase)
				_draw_seasonal_sparkles(-18.0, 12.0)
			"case6_cushion_basket":
				_draw_cushion_basket()
				_draw_seasonal_sparkles(-18.0, 13.0)
			"case6_giant_yarn":
				_draw_giant_yarn_toy()
				_draw_seasonal_sparkles(-22.0, 14.0)
			"case6_rulebook_lectern":
				_draw_rulebook_lectern()
				_draw_seasonal_sparkles(-30.0, 12.0)

	# ── CASE 1: MAGPIE BROOCH ──

	func _draw_swap_table() -> void:
		draw_shadow(self, Vector2(0.0, 0.0), 17.0, 5.0, 0.25)
		var ol := Color("#2f1a0d")
		var wood := Color("#8a5429")
		var wood_dk := Color("#5d3619")
		var wood_hi := Color("#b67a44")
		var cloth := Color("#f7ebd2")
		var cloth_sh := Color("#dfd0b0")
		var trim := Color("#cf4e6c")

		# Table legs
		px(self, -13.0, -9.0, 4.0, 10.0, ol)
		px(self, -12.0, -8.0, 2.0, 8.0, wood_dk)
		px(self, 9.0, -9.0, 4.0, 10.0, ol)
		px(self, 10.0, -8.0, 2.0, 8.0, wood_dk)

		# Carved oak tabletop + cream-rose runner cloth
		px(self, -16.0, -17.0, 32.0, 10.0, ol)
		px(self, -15.0, -16.0, 30.0, 8.0, wood)
		px(self, -15.0, -16.0, 30.0, 2.0, wood_hi)
		px(self, -12.0, -16.0, 24.0, 9.0, cloth)
		px(self, -12.0, -9.0, 24.0, 2.0, cloth_sh)
		px(self, -11.0, -8.0, 22.0, 1.0, trim)
		for sx: int in [-9, -3, 3, 9]:
			px(self, float(sx), -10.0, 2.0, 1.0, Color("#e4b341"))

		# Shiny swap treasures: golden brooch, turquoise button, silver thimble, magpie feather
		px(self, -9.0, -19.0, 5.0, 4.0, ol)
		px(self, -8.0, -18.0, 3.0, 2.0, Color("#ffda55"))
		px(self, -7.0, -18.0, 1.0, 1.0, Color("#fffbe0"))

		px(self, -1.0, -18.0, 4.0, 3.0, ol)
		px(self, 0.0, -17.0, 2.0, 1.0, Color("#56d8e8"))

		px(self, 6.0, -20.0, 5.0, 5.0, ol)
		px(self, 7.0, -19.0, 3.0, 3.0, Color("#c8dcff"))
		px(self, 8.0, -18.0, 1.0, 1.0, Color("#ffffff"))

		# Gleaming twinkle pulses over the treasures
		var tw1: float = 0.5 + 0.5 * sin(clock * 4.5 + _phase)
		var tw2: float = 0.5 + 0.5 * sin(clock * 5.2 + _phase + 2.0)
		draw_circle(Vector2(-6.5, -17.5), 6.0, Color(1.0, 0.90, 0.48, 0.16 * tw1))
		if tw1 > 0.35:
			draw_twinkle_star(self, Vector2(-7.0, -21.0), 2.0, Color(1.0, 0.96, 0.66, tw1))
		if tw2 > 0.40:
			draw_twinkle_star(self, Vector2(8.0, -22.0), 2.0, Color(0.76, 0.96, 1.0, tw2))

	func _draw_bird_perch() -> void:
		draw_shadow(self, Vector2(0.0, 0.0), 10.0, 3.8, 0.24)
		var ol := Color("#2a1e16")
		var birch := Color("#e4dac6")
		var birch_sh := Color("#b8ab92")
		var knot := Color("#6a5846")
		var sway: float = roundf(sin(clock * 2.6 + _phase) * 1.4)

		# Turned birch pole
		px(self, -5.0, -4.0, 10.0, 5.0, ol)
		px(self, -4.0, -3.0, 8.0, 3.0, birch_sh)
		px(self, -3.0, -30.0, 6.0, 28.0, ol)
		px(self, -2.0, -29.0, 4.0, 26.0, birch)
		px(self, 1.0, -29.0, 1.0, 26.0, birch_sh)
		px(self, -2.0, -21.0, 2.0, 1.0, knot)
		px(self, 0.0, -12.0, 2.0, 1.0, knot)

		# Woven horizontal perch bar
		px(self, -12.0, -29.0, 24.0, 4.0, ol)
		px(self, -11.0, -28.0, 22.0, 2.0, Color("#966335"))
		px(self, -10.0, -28.0, 20.0, 1.0, Color("#c2894c"))

		# Dangling crystal wind-chime beads swaying below perch
		var chime_cols: Array[Color] = [Color("#7ce8ff"), Color("#ffe066"), Color("#ff8fb8")]
		for i: int in range(3):
			var cx: float = -8.0 + float(i) * 8.0
			var drop_x: float = cx + sway * (0.7 if i == 1 else 1.0)
			draw_line(Vector2(cx, -25.0), Vector2(drop_x, -18.0), Color("#6d5232"), 1.0)
			px(self, drop_x - 1.0, -18.0, 3.0, 4.0, chime_cols[i])
			px(self, drop_x, -17.0, 1.0, 1.0, Color.WHITE)

		# Perched cute pixel magpie ornament with bobbing head
		var bob: float = -1.0 if sin(clock * 3.4 + _phase) > 0.55 else 0.0
		px(self, -5.0, -36.0 + bob, 9.0, 7.0, ol)
		px(self, -4.0, -35.0 + bob, 7.0, 5.0, Color("#24304a"))
		px(self, -2.0, -33.0 + bob, 4.0, 3.0, Color("#f4f6fc"))
		px(self, -7.0, -32.0 + bob, 3.0, 2.0, Color("#1f2c48"))  # tail
		px(self, 3.0, -35.0 + bob, 3.0, 2.0, Color("#f2c249"))   # beak
		px(self, 1.0, -34.0 + bob, 1.0, 1.0, Color.WHITE)
		# Sparkly crystal star finial on top
		var tw: float = 0.65 + 0.35 * sin(clock * 4.8 + _phase)
		draw_circle(Vector2(0.0, -32.0), 11.0, Color(0.76, 0.94, 1.0, 0.14 * tw))
		draw_twinkle_star(self, Vector2(6.0, -36.0 + bob), 2.0, Color(1.0, 0.95, 0.64, tw))

	func _draw_lost_chest() -> void:
		draw_shadow(self, Vector2(0.0, 0.0), 14.0, 4.5, 0.25)
		var ol := Color("#2a170c")
		var oak := Color("#8c5428")
		var oak_dk := Color("#623819")
		var oak_hi := Color("#b87c44")
		var brass := Color("#e4b33e")
		var brass_hi := Color("#fff09c")

		# Wooden chest base
		px(self, -12.0, -15.0, 24.0, 16.0, ol)
		px(self, -11.0, -14.0, 22.0, 14.0, oak)
		px(self, -11.0, -4.0, 22.0, 4.0, oak_dk)
		px(self, -11.0, -14.0, 22.0, 2.0, oak_hi)

		# Slightly ajar lid with warm golden treasure glow peeking out
		var lid_lift: float = 1.0 + roundf(maxf(0.0, sin(clock * 2.2 + _phase)) * 1.0)
		var glow_a: float = 0.34 + 0.20 * sin(clock * 3.8 + _phase)
		draw_circle(Vector2(0.0, -14.0), 10.0, Color(1.0, 0.88, 0.40, glow_a * 0.55))
		px(self, -10.0, -15.0 - lid_lift, 20.0, 3.0, Color(1.0, 0.92, 0.48, 0.92))

		px(self, -13.0, -21.0 - lid_lift, 26.0, 7.0, ol)
		px(self, -12.0, -20.0 - lid_lift, 24.0, 5.0, oak)
		px(self, -12.0, -20.0 - lid_lift, 24.0, 2.0, oak_hi)

		# Brass bands & "?" wooden lock emblem
		for bx: float in [-8.0, 6.0]:
			px(self, bx, -20.0 - lid_lift, 2.0, 20.0 + lid_lift, brass)
			px(self, bx, -19.0 - lid_lift, 1.0, 3.0, brass_hi)
		px(self, -3.0, -13.0, 6.0, 6.0, ol)
		px(self, -2.0, -12.0, 4.0, 4.0, brass)
		px(self, -1.0, -11.0, 2.0, 2.0, brass_hi)
		# Red ribbon bookmark peeking over the edge
		px(self, 4.0, -14.0, 2.0, 5.0, Color("#d94862"))
		px(self, 5.0, -10.0, 2.0, 2.0, Color("#f26d85"))

	# ── CASE 2: BAKERY SKILLET ──

	func _draw_skillet_trophy() -> void:
		draw_shadow(self, Vector2(0.0, 0.0), 12.0, 4.0, 0.25)
		var ol := Color("#2e180c")
		var oak := Color("#885226")
		var velvet := Color("#a82c42")
		var velvet_hi := Color("#d4445e")
		var gold_dk := Color("#b87c16")
		var gold := Color("#f5c238")
		var gold_hi := Color("#fff49c")

		# Pedestal column + crimson velvet cushion
		px(self, -9.0, -4.0, 18.0, 5.0, ol)
		px(self, -8.0, -3.0, 16.0, 3.0, oak)
		px(self, -6.0, -18.0, 12.0, 15.0, ol)
		px(self, -5.0, -17.0, 10.0, 13.0, oak)
		px(self, -4.0, -16.0, 8.0, 11.0, Color("#a86d3a"))
		px(self, -9.0, -21.0, 18.0, 5.0, ol)
		px(self, -8.0, -20.0, 16.0, 3.0, velvet)
		px(self, -7.0, -20.0, 14.0, 1.0, velvet_hi)
		# Tiny golden plaque on pedestal front
		px(self, -3.0, -13.0, 6.0, 4.0, gold_dk)
		px(self, -2.0, -12.0, 4.0, 2.0, gold)

		# Gleaming golden skillet trophy mounted above cushion
		var pulse: float = 0.72 + 0.28 * sin(clock * 4.2 + _phase)
		draw_circle(Vector2(0.0, -27.0), 13.0, Color(1.0, 0.88, 0.36, 0.22 * pulse))
		px(self, -6.0, -32.0, 12.0, 10.0, ol)
		px(self, -5.0, -31.0, 10.0, 8.0, gold_dk)
		px(self, -4.0, -30.0, 8.0, 6.0, gold)
		px(self, -3.0, -29.0, 4.0, 2.0, gold_hi)
		# Skillet handle angled right
		px(self, 5.0, -30.0, 7.0, 3.0, ol)
		px(self, 6.0, -29.0, 5.0, 1.0, gold_hi)
		# Tiny emerald laurel leaves flanking the trophy
		px(self, -9.0, -25.0, 3.0, 2.0, Color("#4ea846"))
		px(self, -8.0, -27.0, 2.0, 2.0, Color("#74cc5e"))
		px(self, 6.0, -25.0, 3.0, 2.0, Color("#4ea846"))
		draw_twinkle_star(self, Vector2(-4.0, -34.0), 2.0, Color(1.0, 0.98, 0.72, pulse))

	func _draw_picnic_stove() -> void:
		draw_shadow(self, Vector2(0.0, 0.0), 18.0, 5.5, 0.26)
		var ol := Color("#2a1910")
		var stone := Color("#888682")
		var stone_hi := Color("#b2b0aa")
		var stone_dk := Color("#5c5a56")
		var wood := Color("#966032")

		# Cozy stone mini-hearth on the left
		px(self, -16.0, -16.0, 16.0, 17.0, ol)
		px(self, -15.0, -15.0, 14.0, 15.0, stone)
		px(self, -15.0, -15.0, 14.0, 3.0, stone_hi)
		px(self, -15.0, -3.0, 14.0, 3.0, stone_dk)
		# Glowing hearth firebox
		var flick: float = 0.75 + 0.25 * sin(clock * 8.5 + _phase)
		draw_circle(Vector2(-8.0, -7.0), 11.0, Color(1.0, 0.56, 0.18, 0.20 * flick))
		px(self, -12.0, -10.0, 8.0, 7.0, ol)
		px(self, -11.0, -9.0, 6.0, 5.0, Color(1.0, 0.48, 0.16, 0.95))
		px(self, -10.0, -8.0, 4.0, 3.0, Color(1.0, 0.86, 0.34, flick))

		# Cast-iron skillet with golden pancake on top
		px(self, -14.0, -19.0, 12.0, 4.0, ol)
		px(self, -13.0, -18.0, 10.0, 2.0, Color("#3e4048"))
		px(self, -12.0, -20.0, 8.0, 2.0, Color("#f6c258"))
		px(self, -10.0, -21.0, 4.0, 1.0, Color("#e85d75"))  # berry topping

		# Attached wooden picnic bench on the right
		px(self, 1.0, -11.0, 16.0, 5.0, ol)
		px(self, 2.0, -10.0, 14.0, 3.0, wood)
		px(self, 2.0, -10.0, 14.0, 1.0, Color("#c2894c"))
		px(self, 3.0, -6.0, 3.0, 7.0, ol)
		px(self, 4.0, -6.0, 1.0, 6.0, Color("#6e411e"))
		px(self, 12.0, -6.0, 3.0, 7.0, ol)
		px(self, 13.0, -6.0, 1.0, 6.0, Color("#6e411e"))

		# Rising warm pancake steam wisps
		for i: int in range(3):
			var p: float = fmod(clock * 0.65 + float(i) * 0.33, 1.0)
			var sy: float = -22.0 - p * 12.0
			var sx: float = -9.0 + float(i) * 2.0 + sin(clock * 3.0 + float(i) * 2.0) * 2.0
			var a: float = sin(p * PI) * 0.68
			px(self, sx, sy, 2.0, 2.0, Color(1.0, 0.98, 0.90, a))

	func _draw_recipe_board() -> void:
		draw_shadow(self, Vector2(0.0, 0.0), 13.0, 4.2, 0.24)
		var ol := Color("#2c180c")
		var wood := Color("#88542a")
		var wood_hi := Color("#b67a44")
		var board := Color("#394238")
		var paper := Color("#faf0d4")

		# A-frame legs
		px(self, -11.0, -6.0, 3.0, 7.0, ol)
		px(self, -10.0, -5.0, 1.0, 5.0, wood)
		px(self, 8.0, -6.0, 3.0, 7.0, ol)
		px(self, 9.0, -5.0, 1.0, 5.0, wood)

		# Framed chalkboard + pinned parchment recipes
		px(self, -12.0, -28.0, 24.0, 23.0, ol)
		px(self, -11.0, -27.0, 22.0, 21.0, wood)
		px(self, -11.0, -27.0, 22.0, 2.0, wood_hi)
		px(self, -9.0, -25.0, 18.0, 17.0, board)

		# Pinned fluttering recipe notes
		var flutter: float = roundf(sin(clock * 3.1 + _phase) * 0.7)
		px(self, -8.0, -23.0, 7.0, 8.0, paper)
		px(self, -6.0, -24.0, 2.0, 2.0, Color("#e04a5a"))  # pin
		px(self, -7.0, -21.0, 5.0, 1.0, Color("#7c5838"))
		px(self, -7.0, -19.0, 4.0, 1.0, Color("#7c5838"))

		px(self, 1.0 + flutter, -22.0, 7.0, 9.0, Color("#fff6de"))
		px(self, 4.0, -23.0, 2.0, 2.0, Color("#52b86e"))  # green pin
		px(self, 2.0 + flutter, -19.0, 4.0, 3.0, Color("#e86c82"))  # tiny berry pie doodle
		px(self, 3.0 + flutter, -15.0, 4.0, 1.0, Color("#805c3c"))

		# Dried mint sprig tucked on top frame
		px(self, -10.0, -29.0, 5.0, 2.0, Color("#52a858"))
		px(self, -8.0, -30.0, 3.0, 2.0, Color("#7cd478"))

	# ── CASE 3: BARRIER PEAS ──

	func _draw_strawberry_patch() -> void:
		draw_shadow(self, Vector2(0.0, 1.0), 22.0, 8.5, 0.20)
		var ol := Color("#2a190d")
		var log_mid := Color("#825228")
		var log_hi := Color("#ae7642")
		var soil := Color("#54351c")

		# Low mossy timber flowerbed border replacing wild pea runners
		px(self, -21.0, -8.0, 42.0, 16.0, ol)
		px(self, -20.0, -7.0, 40.0, 14.0, log_mid)
		px(self, -20.0, -7.0, 40.0, 2.0, log_hi)
		px(self, -18.0, -5.0, 36.0, 10.0, soil)

		# Lush emerald wild strawberry tufts + blossoms + bright ruby berries
		var sway: float = roundf(sin(clock * 2.3 + _phase) * 0.7)
		var tufts: Array[Vector2] = [
			Vector2(-12.0, -1.0), Vector2(-3.0, -3.0), Vector2(7.0, -2.0),
			Vector2(14.0, 1.0), Vector2(-7.0, 3.0), Vector2(4.0, 3.0),
		]
		for idx: int in range(tufts.size()):
			var tp: Vector2 = tufts[idx]
			px(self, tp.x - 4.0 + sway, tp.y - 4.0, 8.0, 5.0, Color("#2b7a38"))
			px(self, tp.x - 3.0 + sway, tp.y - 5.0, 6.0, 4.0, Color("#49a84c"))
			px(self, tp.x - 2.0 + sway, tp.y - 5.0, 3.0, 2.0, Color("#7ad466"))
			# Bright ruby wild strawberry
			var bx: float = tp.x + (1.0 if idx % 2 == 0 else -2.0) + sway
			var by: float = tp.y - 2.0
			px(self, bx, by, 3.0, 3.0, Color("#e83854"))
			px(self, bx + 1.0, by, 1.0, 1.0, Color("#ff98aa"))
			# Tiny white blossom
			if idx % 2 == 0:
				px(self, tp.x - 3.0 + sway, tp.y - 6.0, 2.0, 2.0, Color("#fffdf6"))
				px(self, tp.x - 2.0 + sway, tp.y - 6.0, 1.0, 1.0, Color("#ffd84d"))

		# Tiny fluttering lemon-cream meadow butterfly orbiting the strawberries
		var bang: float = clock * 1.9 + _phase
		var bfx: float = floorf(cos(bang) * 14.0)
		var bfy: float = floorf(-11.0 + sin(bang * 2.0) * 3.5)
		var flap: float = 2.0 if sin(clock * 14.0) > 0.0 else 1.0
		px(self, bfx - 2.0, bfy - flap, 2.0, flap + 1.0, Color("#fff09c"))
		px(self, bfx + 1.0, bfy - flap, 2.0, flap + 1.0, Color("#ffd466"))
		px(self, bfx, bfy, 1.0, 2.0, Color("#4c321c"))

	func _draw_pea_warning_sign() -> void:
		draw_shadow(self, Vector2(0.0, 0.0), 11.0, 3.8, 0.24)
		var ol := Color("#2e180c")
		var post := Color("#8a562c")
		var board := Color("#f5e8c6")
		var board_sh := Color("#dccaa0")

		# Wooden post
		px(self, -2.0, -14.0, 5.0, 15.0, ol)
		px(self, -1.0, -13.0, 3.0, 13.0, post)

		# Hand-painted warning plaque
		px(self, -16.0, -32.0, 32.0, 21.0, ol)
		px(self, -15.0, -31.0, 30.0, 19.0, Color("#a06634"))
		px(self, -14.0, -30.0, 28.0, 17.0, board)
		px(self, -14.0, -15.0, 28.0, 2.0, board_sh)

		# Red warning triangle + comical green pea pod inside!
		var tri_pts := PackedVector2Array([
			Vector2(0.0, -29.0),
			Vector2(-7.0, -19.0),
			Vector2(7.0, -19.0),
		])
		draw_colored_polygon(tri_pts, Color("#d8423a"))
		var tri_in := PackedVector2Array([
			Vector2(0.0, -27.0),
			Vector2(-5.0, -20.0),
			Vector2(5.0, -20.0),
		])
		draw_colored_polygon(tri_in, Color("#fff3ba"))
		# Green pea pod icon
		px(self, -3.0, -23.0, 6.0, 2.0, Color("#3a9640"))
		px(self, -2.0, -23.0, 1.0, 1.0, Color("#98eb74"))
		px(self, 0.0, -23.0, 1.0, 1.0, Color("#98eb74"))
		px(self, 2.0, -23.0, 1.0, 1.0, Color("#98eb74"))

		# Animated comical tiny puff cloud bobbing beside the top corner
		var p_bob: float = sin(clock * 3.4 + _phase) * 1.4
		draw_circle(Vector2(12.0, -29.0 + p_bob), 3.2, Color(0.86, 0.98, 0.78, 0.85))
		draw_circle(Vector2(14.5, -28.0 + p_bob), 2.4, Color(0.92, 1.00, 0.86, 0.80))

	func _draw_barrier_rune_lantern() -> void:
		draw_shadow(self, Vector2(0.0, 0.0), 11.0, 4.0, 0.26)
		var ol := Color("#1c2432")
		var stone := Color("#6a768a")
		var stone_hi := Color("#96a4ba")
		var copper := Color("#4c8276")
		var rune_col := Color("#5ef0ff")
		var pulse: float = 0.72 + 0.28 * sin(clock * 3.4 + _phase)

		# Carved stone sentinel pillar
		px(self, -8.0, -5.0, 16.0, 6.0, ol)
		px(self, -7.0, -4.0, 14.0, 4.0, stone)
		px(self, -5.0, -24.0, 10.0, 20.0, ol)
		px(self, -4.0, -23.0, 8.0, 18.0, stone)
		px(self, -4.0, -23.0, 2.0, 18.0, stone_hi)
		# Etched pulsing barrier rune on pillar front
		var r_a: float = 0.55 + 0.45 * pulse
		px(self, -1.0, -18.0, 2.0, 10.0, Color(rune_col.r, rune_col.g, rune_col.b, r_a))
		px(self, -3.0, -15.0, 6.0, 2.0, Color(rune_col.r, rune_col.g, rune_col.b, r_a))
		px(self, -2.0, -11.0, 4.0, 1.0, Color(1.0, 0.92, 0.50, r_a))

		# Copper lantern cage & glowing protective core
		draw_circle(Vector2(0.0, -29.0), 19.0, Color(0.46, 0.94, 1.0, 0.16 * pulse))
		draw_circle(Vector2(0.0, -29.0), 10.5, Color(0.72, 0.98, 1.0, 0.28 * pulse))
		px(self, -6.0, -35.0, 12.0, 12.0, ol)
		px(self, -5.0, -34.0, 10.0, 10.0, copper)
		px(self, -3.0, -32.0, 6.0, 6.0, Color(0.56, 0.96, 1.0, 0.95))
		px(self, -2.0, -31.0, 4.0, 4.0, Color(0.95, 1.0, 0.98, 0.98))
		px(self, -8.0, -37.0, 16.0, 3.0, ol)
		px(self, -6.0, -39.0, 12.0, 3.0, copper)
		px(self, -2.0, -41.0, 4.0, 2.0, Color("#ffe066"))

		# Orbiting barrier rune sparkles
		for i: int in range(3):
			var ang: float = clock * 1.8 + float(i) * (TAU / 3.0) + _phase
			var mx: float = cos(ang) * 11.0
			var my: float = -28.0 + sin(ang) * 4.5
			draw_twinkle_star(self, Vector2(mx, my), 1.0, Color(0.70, 0.98, 1.0, 0.92))

	# ── CASE 4: PUHSTEVAL HOST ──

	func _draw_lantern_canopy() -> void:
		var ol := Color("#2e180c")
		var birch := Color("#e4dac6")
		var birch_sh := Color("#baa98e")
		var post_xs: Array[float] = [-26.0, 26.0]

		# Two slender walk-under side poles
		for px_x: float in post_xs:
			draw_shadow(self, Vector2(px_x, 0.0), 7.0, 2.6, 0.22)
			px(self, px_x - 2.0, -44.0, 5.0, 45.0, ol)
			px(self, px_x - 1.0, -43.0, 3.0, 43.0, birch)
			px(self, px_x + 1.0, -43.0, 1.0, 43.0, birch_sh)
			px(self, px_x - 3.0, -46.0, 7.0, 3.0, Color("#e4b341"))

		# Graceful catenary cords + 5 swaying warm paper lanterns overhead
		var pts_a := PackedVector2Array()
		var pts_b := PackedVector2Array()
		for s: int in range(13):
			var t: float = float(s) / 12.0
			var x: float = lerpf(-26.0, 26.0, t)
			var arc: float = sin(t * PI)
			var sway: float = sin(clock * 1.9 + _phase + t * 2.4) * 1.6 * arc
			pts_a.append(Vector2(x, -43.0 + arc * 9.0 + sway))
			pts_b.append(Vector2(x, -38.0 + arc * 6.0 - sway * 0.7))
		draw_polyline(pts_a, Color("#4a2c16"), 1.6, false)
		draw_polyline(pts_b, Color("#7c5634"), 1.2, false)

		var l_cols: Array[Color] = [
			Color("#ffb65c"), Color("#ff7ea0"), Color("#ffe066"),
			Color("#ff9666"), Color("#ffd25e"),
		]
		for i: int in range(5):
			var t: float = (float(i) + 0.5) / 5.0
			var x: float = lerpf(-22.0, 22.0, t)
			var arc: float = sin(t * PI)
			var sway: float = sin(clock * 2.3 + _phase + float(i) * 1.1) * 1.6
			var top := Vector2(x, -43.0 + arc * 9.0)
			var bulb := top + Vector2(sway, 7.0)
			var col: Color = l_cols[i % l_cols.size()]
			var pulse: float = 0.84 + 0.16 * sin(clock * 3.6 + float(i) * 1.3 + _phase)
			draw_line(top, bulb, Color("#4a2c16"), 1.0)
			draw_circle(bulb, 11.0, Color(col.r, col.g, col.b, 0.16 * pulse))
			draw_circle(bulb, 6.0, Color(col.r, col.g, col.b, 0.28 * pulse))
			px(self, bulb.x - 3.0, bulb.y - 3.0, 6.0, 7.0, ol)
			px(self, bulb.x - 2.0, bulb.y - 2.0, 4.0, 5.0, col)
			px(self, bulb.x - 1.0, bulb.y - 1.0, 2.0, 3.0, Color("#fff8dc"))

	func _draw_confetti_arch() -> void:
		var ol := Color("#2e180c")
		var wood := Color("#8c562c")
		# Twin festive flagpole pillars (Y-sorted with player; upper garland & bunting
		# live on _confetti_top_overlay at z_index = 8 so the player walks UNDER the arch!)
		for side: float in [-24.0, 24.0]:
			draw_shadow(self, Vector2(side, 0.0), 7.5, 2.8, 0.22)
			px(self, side - 3.0, -45.0, 6.0, 46.0, ol)
			px(self, side - 2.0, -44.0, 4.0, 44.0, wood)
			px(self, side - 1.0, -44.0, 1.0, 44.0, Color("#be824c"))

	func _draw_chronicle_podium() -> void:
		draw_shadow(self, Vector2(0.0, 0.0), 14.0, 4.5, 0.26)
		var ol := Color("#2a160c")
		var oak := Color("#7c4a22")
		var oak_hi := Color("#b07440")
		var crimson := Color("#a82c40")
		var gold := Color("#f2c23c")
		var scroll_col := Color("#fbf0d4")

		# Stepped wooden podium base
		px(self, -12.0, -5.0, 24.0, 6.0, ol)
		px(self, -11.0, -4.0, 22.0, 4.0, oak)
		px(self, -8.0, -24.0, 16.0, 20.0, ol)
		px(self, -7.0, -23.0, 14.0, 18.0, oak)
		px(self, -10.0, -27.0, 20.0, 5.0, ol)
		px(self, -9.0, -26.0, 18.0, 3.0, oak_hi)

		# Draped crimson-and-gold chronicle banner swaying gently at the bottom hem
		var sway: float = roundf(sin(clock * 2.4 + _phase) * 1.0)
		px(self, -5.0, -23.0, 10.0, 15.0, crimson)
		px(self, -4.0 + sway, -9.0, 8.0, 3.0, crimson)
		px(self, -5.0, -23.0, 10.0, 1.0, gold)
		px(self, -4.0 + sway, -7.0, 8.0, 1.0, gold)
		# Golden crown seal embroidered on banner
		px(self, -2.0, -17.0, 5.0, 2.0, gold)
		px(self, -2.0, -19.0, 1.0, 2.0, gold)
		px(self, 0.0, -20.0, 1.0, 3.0, Color("#fff29c"))
		px(self, 2.0, -19.0, 1.0, 2.0, gold)

		# Open illuminated chronicle scroll on podium desk
		px(self, -7.0, -31.0, 14.0, 5.0, ol)
		px(self, -6.0, -30.0, 12.0, 3.0, scroll_col)
		px(self, -5.0, -29.0, 4.0, 1.0, Color("#7e5838"))
		px(self, 1.0, -29.0, 4.0, 1.0, Color("#7e5838"))
		var glow: float = 0.65 + 0.35 * sin(clock * 3.4 + _phase)
		draw_circle(Vector2(0.0, -29.0), 11.0, Color(1.0, 0.88, 0.44, 0.16 * glow))

	# ── CASE 5: BRAMBLE LANTERNS ──

	static func draw_mushroom_lantern_post(ci: CanvasItem, t: float, phase: float) -> void:
		draw_shadow(ci, Vector2(0.0, 0.0), 9.0, 3.4, 0.24)
		var ol := Color("#2a190e")
		var bark := Color("#6e4422")
		var bark_hi := Color("#9a6536")
		var cap := Color("#d84c3c")
		var cap_hi := Color("#f27658")
		var sway: float = sin(t * 2.2 + phase) * 1.4
		var pulse: float = 0.82 + 0.18 * sin(t * 3.6 + phase)

		# Crooked branch post + arm
		px(ci, -4.0, -3.0, 8.0, 4.0, ol)
		px(ci, -3.0, -32.0, 5.0, 30.0, ol)
		px(ci, -2.0, -31.0, 3.0, 28.0, bark)
		px(ci, -2.0, -31.0, 1.0, 26.0, bark_hi)
		px(ci, -1.0, -33.0, 11.0, 4.0, ol)
		px(ci, 0.0, -32.0, 9.0, 2.0, bark_hi)

		# Hanging glowing mushroom-cap lantern
		var lx: float = 8.0 + sway
		var ly: float = -23.0
		ci.draw_line(Vector2(8.0, -29.0), Vector2(lx, ly - 4.0), ol, 1.2)
		ci.draw_circle(Vector2(lx, ly), 15.0, Color(1.0, 0.76, 0.32, 0.16 * pulse))
		ci.draw_circle(Vector2(lx, ly), 8.5, Color(1.0, 0.86, 0.44, 0.28 * pulse))
		# Mushroom cap roof
		px(ci, lx - 5.0, ly - 5.0, 10.0, 5.0, ol)
		px(ci, lx - 4.0, ly - 4.0, 8.0, 3.0, cap)
		px(ci, lx - 3.0, ly - 6.0, 6.0, 3.0, cap_hi)
		px(ci, lx - 2.0, ly - 5.0, 1.0, 1.0, Color("#fff5d6"))
		px(ci, lx + 1.0, ly - 4.0, 2.0, 1.0, Color("#fff5d6"))
		# Glowing golden spore-bulb underneath cap
		px(ci, lx - 3.0, ly, 6.0, 5.0, ol)
		px(ci, lx - 2.0, ly, 4.0, 4.0, Color("#ffd452"))
		px(ci, lx - 1.0, ly + 1.0, 2.0, 2.0, Color("#fffbe0"))

	func _draw_snezh_patrol_sign() -> void:
		draw_shadow(self, Vector2(0.0, 0.0), 11.0, 3.8, 0.24)
		var ol := Color("#1c243a")
		var post := Color("#7e522c")
		var shield_bg := Color("#2a6cb8")
		var shield_hi := Color("#54a8f2")
		var gold := Color("#ffe058")
		var cape := Color("#e03c58")
		var pulse: float = 0.78 + 0.22 * sin(clock * 4.0 + _phase)

		# Post
		px(self, -2.0, -16.0, 5.0, 17.0, ol)
		px(self, -1.0, -15.0, 3.0, 15.0, post)

		# Heroic fluttering crimson mini-cape pennant streaming right!
		var wave: float = roundf(sin(clock * 5.2 + _phase) * 1.4)
		px(self, 6.0, -30.0, 7.0, 8.0, ol)
		px(self, 6.0, -29.0, 6.0, 6.0, cape)
		px(self, 11.0, -28.0 + wave, 4.0, 5.0, Color("#f25a72"))

		# Painted Super-Snezh snowflake shield crest
		px(self, -9.0, -32.0, 18.0, 18.0, ol)
		px(self, -8.0, -31.0, 16.0, 15.0, gold)
		px(self, -7.0, -30.0, 14.0, 13.0, shield_bg)
		px(self, -7.0, -30.0, 14.0, 3.0, shield_hi)
		# Crisp white-cyan snowflake star emblem
		px(self, -1.0, -28.0, 2.0, 9.0, Color("#e8faff"))
		px(self, -5.0, -24.0, 10.0, 2.0, Color("#e8faff"))
		px(self, -3.0, -26.0, 6.0, 5.0, Color("#98e8ff"))
		px(self, -1.0, -25.0, 2.0, 3.0, Color.WHITE)

		# Glowing frost beacon gem atop the post
		draw_circle(Vector2(0.0, -35.0), 11.0, Color(0.56, 0.90, 1.0, 0.22 * pulse))
		px(self, -3.0, -37.0, 6.0, 5.0, ol)
		px(self, -2.0, -36.0, 4.0, 3.0, Color("#76e6ff"))
		px(self, -1.0, -36.0, 2.0, 2.0, Color.WHITE)

	static func draw_starlight_stone_piece(ci: CanvasItem, t: float, phase: float) -> void:
		draw_shadow(ci, Vector2(0.0, 1.0), 11.0, 4.0, 0.24)
		var ol := Color("#1c2236")
		var stone := Color("#66728c")
		var stone_hi := Color("#92a0bd")
		var moss := Color("#4e8e48")
		var pulse: float = 0.65 + 0.35 * sin(t * 2.8 + phase)

		ci.draw_circle(Vector2(0.0, -9.0), 15.0, Color(0.72, 0.84, 1.0, 0.16 * pulse))
		# Rounded mossy menhir stone
		px(ci, -8.0, -14.0, 16.0, 15.0, ol)
		px(ci, -6.0, -19.0, 12.0, 6.0, ol)
		px(ci, -7.0, -13.0, 14.0, 13.0, stone)
		px(ci, -5.0, -18.0, 10.0, 6.0, stone)
		px(ci, -5.0, -17.0, 4.0, 13.0, stone_hi)
		# Soft moss collar
		px(ci, -7.0, -3.0, 5.0, 3.0, moss)
		px(ci, 2.0, -4.0, 5.0, 4.0, moss)
		# Glowing carved starlight sigil
		var s_col := Color(0.86, 0.94, 1.0, 0.62 + 0.38 * pulse)
		var g_col := Color(1.00, 0.94, 0.58, 0.58 + 0.42 * pulse)
		px(ci, -1.0, -14.0, 2.0, 8.0, s_col)
		px(ci, -4.0, -11.0, 8.0, 2.0, s_col)
		px(ci, -1.0, -11.0, 2.0, 2.0, g_col)
		# Tiny rising stardust mote
		var p: float = fmod(t * 0.45 + phase * 0.3, 1.0)
		var ma: float = sin(p * PI) * 0.90
		draw_twinkle_star(ci, Vector2(sin(t * 2.0 + phase) * 5.0, -18.0 - p * 10.0), 1.0, Color(0.88, 0.94, 1.0, ma))

	# ── CASE 6: ANCIENT PUH-PUH FAIR ──

	func _draw_cushion_basket() -> void:
		draw_shadow(self, Vector2(0.0, 1.0), 16.0, 5.2, 0.25)
		var ol := Color("#301c0e")
		var wicker := Color("#a87038")
		var wicker_dk := Color("#7c4e22")
		var wicker_hi := Color("#cfa060")

		# Plump pastel quilted cushions overflowing the basket rim
		var breathe: float = roundf(sin(clock * 2.4 + _phase) * 0.7)
		px(self, -12.0, -19.0 + breathe, 10.0, 8.0, ol)
		px(self, -11.0, -18.0 + breathe, 8.0, 6.0, Color("#f79eb8"))  # rose cushion
		px(self, -10.0, -17.0 + breathe, 4.0, 2.0, Color("#ffd0df"))

		px(self, 2.0, -19.0 - breathe, 10.0, 8.0, ol)
		px(self, 3.0, -18.0 - breathe, 8.0, 6.0, Color("#8ce4bc"))  # mint cushion
		px(self, 4.0, -17.0 - breathe, 4.0, 2.0, Color("#c6f8df"))

		px(self, -6.0, -22.0, 12.0, 9.0, ol)
		px(self, -5.0, -21.0, 10.0, 7.0, Color("#ffe278"))  # honey-gold center cushion
		px(self, -4.0, -20.0, 5.0, 2.0, Color("#fff6c4"))
		px(self, -1.0, -18.0, 2.0, 2.0, Color("#d89628"))   # button tuft

		# Woven willow basket body
		px(self, -15.0, -13.0, 30.0, 14.0, ol)
		px(self, -14.0, -12.0, 28.0, 12.0, wicker)
		px(self, -14.0, -12.0, 28.0, 2.0, wicker_hi)
		for row: int in range(3):
			var ry: float = -9.0 + float(row) * 3.0
			for col_i: int in range(6):
				var rx: float = -12.0 + float(col_i) * 4.5 + (2.0 if row % 2 == 1 else 0.0)
				px(self, rx, ry, 2.0, 2.0, wicker_dk)

	func _draw_giant_yarn_toy() -> void:
		draw_shadow(self, Vector2(0.0, 1.0), 15.0, 5.0, 0.25)
		var ol := Color("#361522")
		var rock_x: float = roundf(sin(clock * 2.2 + _phase) * 1.1)
		var cy: float = -12.0

		# Playful trailing knitted yarn tail curling on the grass
		var tail_pts := PackedVector2Array()
		for i: int in range(9):
			var fi: float = float(i)
			var tx: float = 10.0 + fi * 2.0
			var ty: float = -2.0 + sin(clock * 3.2 + fi * 0.8 + _phase) * 2.2
			tail_pts.append(Vector2(tx, ty))
		draw_polyline(tail_pts, Color("#4a1828"), 3.2, false)
		draw_polyline(tail_pts, Color("#ff6e8a"), 1.8, false)

		# Giant knitted coral-rainbow yarn sphere
		draw_circle(Vector2(rock_x, cy), 12.5, ol)
		draw_circle(Vector2(rock_x, cy), 11.2, Color("#e85878"))
		draw_circle(Vector2(rock_x - 2.0, cy - 2.0), 8.5, Color("#ff7e96"))
		# Crossed knitted yarn wraps in pastel gold, mint & sky
		draw_arc(Vector2(rock_x, cy), 9.0, -0.6, 1.8, 12, Color("#ffd85e"), 2.0, false)
		draw_arc(Vector2(rock_x, cy), 6.5, 1.2, 3.6, 12, Color("#6ce4bc"), 2.0, false)
		draw_arc(Vector2(rock_x, cy), 9.5, 2.4, 4.6, 12, Color("#7cc8ff"), 1.8, false)
		draw_arc(Vector2(rock_x, cy), 4.5, -2.0, 0.6, 10, Color("#fff0b8"), 1.6, false)
		# Cute specular highlight
		px(self, rock_x - 6.0, cy - 7.0, 3.0, 2.0, Color("#ffdce6"))

	func _draw_rulebook_lectern() -> void:
		draw_shadow(self, Vector2(0.0, 0.0), 13.0, 4.4, 0.26)
		var ol := Color("#1c1a12")
		var dark_oak := Color("#543822")
		var oak_hi := Color("#7c5434")
		var moss := Color("#4a9452")
		var antler := Color("#d8c298")
		var cover := Color("#267456")
		var page := Color("#fbf2d8")
		var pulse: float = 0.72 + 0.28 * sin(clock * 3.0 + _phase)

		# Moss-trimmed dark-oak lectern stand
		px(self, -9.0, -4.0, 18.0, 5.0, ol)
		px(self, -8.0, -3.0, 16.0, 3.0, dark_oak)
		px(self, -4.0, -22.0, 8.0, 19.0, ol)
		px(self, -3.0, -21.0, 6.0, 17.0, dark_oak)
		px(self, -2.0, -21.0, 2.0, 17.0, oak_hi)
		# Soft moss draping pedestal base
		px(self, -8.0, -5.0, 5.0, 3.0, moss)
		px(self, 3.0, -5.0, 4.0, 3.0, moss)

		# Tiny decorative Swamp Master antler finials flanking the lectern desk
		px(self, -12.0, -28.0, 2.0, 5.0, antler)
		px(self, -14.0, -30.0, 3.0, 2.0, antler)
		px(self, 10.0, -28.0, 2.0, 5.0, antler)
		px(self, 11.0, -30.0, 3.0, 2.0, antler)

		# Slanted book desk + emerald-bound open «Книга правил Хозяина Болот»
		draw_circle(Vector2(0.0, -25.0), 15.0, Color(0.56, 0.96, 0.74, 0.16 * pulse))
		px(self, -11.0, -27.0, 22.0, 8.0, ol)
		px(self, -10.0, -26.0, 20.0, 6.0, cover)
		px(self, -9.0, -26.0, 8.0, 5.0, page)
		px(self, 1.0, -26.0, 8.0, 5.0, page)
		px(self, -1.0, -26.0, 2.0, 5.0, Color("#d4a238"))  # golden spine
		px(self, -8.0, -24.0, 6.0, 1.0, Color("#5c442c"))
		px(self, 2.0, -24.0, 6.0, 1.0, Color("#5c442c"))
		px(self, 4.0, -21.0, 2.0, 5.0, Color("#e4b33e"))  # golden bookmark ribbon

		# Tiny bog-fireflies hovering above the open pages
		for i: int in range(2):
			var a: float = clock * 2.2 + float(i) * PI + _phase
			var fx: float = cos(a) * 9.0
			var fy: float = -29.0 + sin(a * 1.4) * 3.0
			draw_twinkle_star(self, Vector2(fx, fy), 1.0, Color(0.72, 1.0, 0.78, 0.92))


var _prop_nodes: Dictionary = {}  # prop_id -> DecreePropNode
var _signal_effect_cache: Array[String] = []
var _preview_override_ids: Array[String] = []
var _ui_locked: bool = false


func _init() -> void:
	name = "VillageDecreesLayer"
	y_sort_enabled = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _ready() -> void:
	y_sort_enabled = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_connect_signals()
	refresh_decrees()


func _exit_tree() -> void:
	if EventBus == null:
		return
	if EventBus.has_signal("council_decree_passed") and EventBus.is_connected("council_decree_passed", _on_council_decree_passed):
		EventBus.disconnect("council_decree_passed", _on_council_decree_passed)
	if EventBus.game_loaded.is_connected(_on_state_reset):
		EventBus.game_loaded.disconnect(_on_state_reset)
	if EventBus.new_game_started.is_connected(_on_new_game_started):
		EventBus.new_game_started.disconnect(_on_new_game_started)
	if EventBus.season_changed.is_connected(_on_season_changed):
		EventBus.season_changed.disconnect(_on_season_changed)
	if EventBus.ui_modal_changed.is_connected(_on_ui_modal_changed):
		EventBus.ui_modal_changed.disconnect(_on_ui_modal_changed)


func _connect_signals() -> void:
	if EventBus == null:
		return
	if EventBus.has_signal("council_decree_passed") and not EventBus.is_connected("council_decree_passed", _on_council_decree_passed):
		EventBus.connect("council_decree_passed", _on_council_decree_passed)
	if not EventBus.game_loaded.is_connected(_on_state_reset):
		EventBus.game_loaded.connect(_on_state_reset)
	if not EventBus.new_game_started.is_connected(_on_new_game_started):
		EventBus.new_game_started.connect(_on_new_game_started)
	if not EventBus.season_changed.is_connected(_on_season_changed):
		EventBus.season_changed.connect(_on_season_changed)
	if not EventBus.ui_modal_changed.is_connected(_on_ui_modal_changed):
		EventBus.ui_modal_changed.connect(_on_ui_modal_changed)


func _on_council_decree_passed(arg0: Variant = null, arg1: Variant = null, arg2: Variant = null) -> void:
	if FluffSystem == null or not FluffSystem.has_method("has_world_decree"):
		for raw_arg: Variant in [arg0, arg1, arg2]:
			_collect_effect_strings_from_variant(raw_arg, _signal_effect_cache)
	refresh_decrees()


func _on_state_reset() -> void:
	_signal_effect_cache.clear()
	refresh_decrees()


func _on_new_game_started() -> void:
	_signal_effect_cache.clear()
	_preview_override_ids.clear()
	refresh_decrees()


func _on_season_changed(_season_id: String) -> void:
	for prop_raw: Variant in _prop_nodes.values():
		if prop_raw is DecreePropNode and is_instance_valid(prop_raw):
			(prop_raw as DecreePropNode).queue_redraw()


func _on_ui_modal_changed(is_blocking: bool) -> void:
	_ui_locked = is_blocking


func is_ui_locked() -> bool:
	return _ui_locked


func get_active_player() -> Node2D:
	if not is_inside_tree():
		return null
	for p: Node in get_tree().get_nodes_in_group("player"):
		if p != null and is_instance_valid(p) and p is Node2D and (p as Node2D).is_visible_in_tree():
			return p as Node2D
	return null


func set_preview_override(prop_ids: Array[String]) -> void:
	_preview_override_ids = prop_ids.duplicate()
	refresh_decrees()


func get_active_prop_ids() -> Array[String]:
	var active: Array[String] = []
	for pid_raw: Variant in _prop_nodes.keys():
		var pid: String = str(pid_raw)
		var node_raw: Variant = _prop_nodes.get(pid, null)
		if node_raw is DecreePropNode and is_instance_valid(node_raw) and (node_raw as DecreePropNode).visible:
			active.append(pid)
	return active


func get_dynamic_lights() -> Array[Dictionary]:
	var lights: Array[Dictionary] = []
	if not visible:
		return lights
	for node_raw: Variant in _prop_nodes.values():
		if node_raw is DecreePropNode and is_instance_valid(node_raw):
			var prop_node: DecreePropNode = node_raw as DecreePropNode
			if prop_node.visible:
				lights.append_array(prop_node.get_dynamic_lights())
	return lights


func _process(delta: float) -> void:
	if not is_visible_in_tree() or _prop_nodes.is_empty():
		return
	var p: Node2D = get_active_player()
	var has_p: bool = p != null
	var p_pos: Vector2 = p.global_position if has_p else Vector2.ZERO
	for node_raw: Variant in _prop_nodes.values():
		if node_raw is DecreePropNode and is_instance_valid(node_raw):
			var prop_node: DecreePropNode = node_raw as DecreePropNode
			if prop_node.visible:
				prop_node.tick(delta, p_pos, has_p)


func refresh_decrees() -> void:
	var active_ids: Array[String] = _resolve_active_prop_ids()

	# Remove props no longer active
	var to_remove: Array[String] = []
	for pid_raw: Variant in _prop_nodes.keys():
		var pid: String = str(pid_raw)
		if not active_ids.has(pid):
			to_remove.append(pid)
	for pid: String in to_remove:
		var old_raw: Variant = _prop_nodes.get(pid, null)
		if old_raw is Node and is_instance_valid(old_raw):
			(old_raw as Node).queue_free()
		_prop_nodes.erase(pid)

	# Spawn newly active props
	for i: int in range(DECREE_SPECS.size()):
		var spec: Dictionary = DECREE_SPECS[i]
		var pid: String = str(spec.get("prop_id", ""))
		if not active_ids.has(pid):
			continue
		if _prop_nodes.has(pid):
			var existing: Variant = _prop_nodes.get(pid, null)
			if existing is DecreePropNode and is_instance_valid(existing):
				(existing as DecreePropNode).visible = true
				continue
		var prop := DecreePropNode.new()
		prop.name = "DecreeProp_%s" % pid
		prop.setup(self, spec, i)
		add_child(prop)
		_prop_nodes[pid] = prop


func _resolve_active_prop_ids() -> Array[String]:
	var resolved: Array[String] = []

	if not _preview_override_ids.is_empty():
		for pid: String in _preview_override_ids:
			if not resolved.has(pid):
				resolved.append(pid)
		return resolved

	var has_method_check: bool = FluffSystem != null and FluffSystem.has_method("has_world_decree")
	var registry_case_effects: Dictionary = _inspect_registry_council_effects()

	# Fast authoritative path when FluffSystem exposes has_world_decree + active_world_decrees
	var authoritative_effects: Array[String] = []
	if has_method_check:
		var awd_raw: Variant = FluffSystem.get("active_world_decrees")
		if typeof(awd_raw) == TYPE_ARRAY:
			for eff_v: Variant in (awd_raw as Array):
				var eff_s: String = str(eff_v).to_lower().strip_edges()
				if not eff_s.is_empty() and not authoritative_effects.has(eff_s):
					authoritative_effects.append(eff_s)

	# 1. Gather fallback decree/choice tokens from FluffSystem.council_decrees (for partial/legacy saves)
	var raw_tokens: Array[String] = []
	var case_map: Dictionary = {}  # normalized case key -> choice token
	if FluffSystem != null:
		var cd_raw: Variant = FluffSystem.get("council_decrees")
		if typeof(cd_raw) == TYPE_DICTIONARY:
			var cd: Dictionary = cd_raw as Dictionary
			for k_raw: Variant in cd.keys():
				var k_orig: String = str(k_raw)
				var k_str: String = k_orig.to_lower().strip_edges()
				var v_raw: Variant = cd[k_raw]
				var choice_str: String = ""
				if typeof(v_raw) == TYPE_DICTIONARY:
					var vd: Dictionary = v_raw as Dictionary
					for sub_k: String in ["world_effect_id", "effect_id", "world_effect", "choice_id", "id"]:
						if vd.has(sub_k):
							choice_str = str(vd[sub_k]).strip_edges()
							break
				elif typeof(v_raw) == TYPE_STRING or typeof(v_raw) == TYPE_INT:
					choice_str = str(v_raw).strip_edges()
				if not choice_str.is_empty():
					case_map[k_str] = choice_str.to_lower()
					# Resolve exact world_effect_id from DataRegistry if available
					var resolved_eff: String = _lookup_choice_effect_in_registry(k_orig, choice_str)
					if not resolved_eff.is_empty() and not raw_tokens.has(resolved_eff):
						raw_tokens.append(resolved_eff)
					elif not raw_tokens.has(choice_str.to_lower()):
						raw_tokens.append(choice_str.to_lower())
		for prop_name: String in ["world_decrees", "council_world_effects", "council_choices"]:
			var prop_val: Variant = FluffSystem.get(prop_name)
			if prop_val != null:
				_collect_effect_strings_from_variant(prop_val, raw_tokens)
	if not has_method_check:
		for cached: String in _signal_effect_cache:
			if not raw_tokens.has(cached):
				raw_tokens.append(cached)

	var use_fallback_matching: bool = authoritative_effects.is_empty()

	for spec: Dictionary in DECREE_SPECS:
		var pid: String = str(spec.get("prop_id", ""))
		var case_idx: int = int(spec.get("case_index", 0))
		var choice_idx: int = int(spec.get("choice_index", 0))
		var matched: bool = false

		# Tier 1: Direct FluffSystem.has_world_decree(effect_id) across exact aliases + registry effect ID
		if has_method_check:
			var candidates: Array[String] = _get_spec_string_array(spec, "effect_ids")
			candidates.append(pid)
			var reg_key: String = "%d_%d" % [case_idx, choice_idx]
			if registry_case_effects.has(reg_key):
				var reg_eid: String = str(registry_case_effects[reg_key])
				if not reg_eid.is_empty() and not candidates.has(reg_eid):
					candidates.append(reg_eid)
			for eid: String in candidates:
				if bool(FluffSystem.call("has_world_decree", eid)):
					matched = true
					break
			if not matched and not authoritative_effects.is_empty():
				matched = _match_spec_against_tokens(spec, authoritative_effects)

		# Tier 2: Token & graceful prefix/keyword matching against FluffSystem.council_decrees
		if not matched and use_fallback_matching and not raw_tokens.is_empty():
			matched = _match_spec_against_tokens(spec, raw_tokens)

		# Tier 3: Positional case_id -> choice_id mapping (e.g. {"case_1": "a"} or {"magpie_brooch": 0})
		if not matched and use_fallback_matching and not case_map.is_empty():
			matched = _match_spec_against_case_map(spec, case_map)

		if matched and not resolved.has(pid):
			resolved.append(pid)

	return resolved


func _lookup_choice_effect_in_registry(case_id: String, choice_id: String) -> String:
	if DataRegistry == null or not DataRegistry.has_method("get_council_case"):
		return ""
	var raw_case: Variant = DataRegistry.call("get_council_case", case_id)
	if typeof(raw_case) != TYPE_DICTIONARY:
		return ""
	var c_dict: Dictionary = raw_case as Dictionary
	var ch_raw: Variant = c_dict.get("choices", [])
	if typeof(ch_raw) != TYPE_ARRAY:
		return ""
	for item: Variant in (ch_raw as Array):
		if typeof(item) == TYPE_DICTIONARY:
			var ch: Dictionary = item as Dictionary
			if str(ch.get("id", "")) == choice_id:
				return str(ch.get("world_effect_id", "")).to_lower().strip_edges()
	return ""


func _inspect_registry_council_effects() -> Dictionary:
	var out: Dictionary = {}
	if DataRegistry == null:
		return out
	var raw_cases: Variant = null
	if DataRegistry.has_method("get_council_cases"):
		raw_cases = DataRegistry.call("get_council_cases")
	elif DataRegistry.has_method("get_all_council_cases"):
		raw_cases = DataRegistry.call("get_all_council_cases")
	else:
		raw_cases = DataRegistry.get("council_cases")
	if typeof(raw_cases) != TYPE_ARRAY:
		return out
	var cases_arr: Array = raw_cases as Array
	for ci: int in range(cases_arr.size()):
		var c_raw: Variant = cases_arr[ci]
		if typeof(c_raw) != TYPE_DICTIONARY:
			continue
		var c_dict: Dictionary = c_raw as Dictionary
		var ch_raw: Variant = c_dict.get("choices", [])
		if typeof(ch_raw) != TYPE_ARRAY:
			continue
		var ch_arr: Array = ch_raw as Array
		for chi: int in range(ch_arr.size()):
			var ch_item: Variant = ch_arr[chi]
			if typeof(ch_item) != TYPE_DICTIONARY:
				continue
			var ch_d: Dictionary = ch_item as Dictionary
			var eid: String = str(ch_d.get("world_effect_id", ch_d.get("effect_id", ch_d.get("world_effect", ""))))
			if not eid.is_empty():
				out["%d_%d" % [ci + 1, chi]] = eid
	return out


func _collect_effect_strings_from_variant(val: Variant, out: Array[String]) -> void:
	if val == null:
		return
	var t: int = typeof(val)
	if t == TYPE_STRING or t == TYPE_STRING_NAME:
		var s: String = str(val).to_lower().strip_edges()
		if not s.is_empty() and not out.has(s):
			out.append(s)
	elif t == TYPE_ARRAY:
		for item: Variant in (val as Array):
			_collect_effect_strings_from_variant(item, out)
	elif t == TYPE_DICTIONARY:
		var d: Dictionary = val as Dictionary
		for k_raw: Variant in d.keys():
			var v_raw: Variant = d[k_raw]
			if typeof(v_raw) == TYPE_BOOL:
				if bool(v_raw):
					var ks: String = str(k_raw).to_lower().strip_edges()
					if not ks.is_empty() and not out.has(ks):
						out.append(ks)
			else:
				_collect_effect_strings_from_variant(v_raw, out)


func _get_spec_string_array(spec: Dictionary, key: String) -> Array[String]:
	var out: Array[String] = []
	var raw: Variant = spec.get(key, [])
	if typeof(raw) == TYPE_ARRAY:
		for item: Variant in (raw as Array):
			out.append(str(item).to_lower())
	return out


func _match_spec_against_tokens(spec: Dictionary, tokens: Array[String]) -> bool:
	var pid: String = str(spec.get("prop_id", "")).to_lower()
	var exact_ids: Array[String] = _get_spec_string_array(spec, "effect_ids")
	var case_tokens: Array[String] = _get_spec_string_array(spec, "case_tokens")
	var choice_tokens: Array[String] = _get_spec_string_array(spec, "choice_tokens")
	var unique_tokens: Array[String] = _get_spec_string_array(spec, "unique_tokens")

	for tok: String in tokens:
		if tok == pid or exact_ids.has(tok):
			return true
		for uniq: String in unique_tokens:
			if tok.contains(uniq):
				return true
		var has_choice: bool = false
		for ct: String in choice_tokens:
			if tok.contains(ct):
				has_choice = true
				break
		if not has_choice:
			continue
		for k: String in case_tokens:
			if tok.contains(k):
				return true
	return false


func _match_spec_against_case_map(spec: Dictionary, case_map: Dictionary) -> bool:
	var case_idx: int = int(spec.get("case_index", 0))
	var choice_idx: int = int(spec.get("choice_index", 0))
	var case_tokens: Array[String] = _get_spec_string_array(spec, "case_tokens")
	var choice_tokens: Array[String] = _get_spec_string_array(spec, "choice_tokens")
	var letter_tags: Array[String] = ["a", "b", "c"]
	var wanted_letter: String = letter_tags[clampi(choice_idx, 0, 2)]

	# Detect whether numeric choices in this map are 0-indexed (contains "0"/"_0") or 1-indexed ("1".."3")
	var zero_indexed: bool = false
	for v_any: Variant in case_map.values():
		var vs: String = str(v_any)
		if vs == "0" or vs.ends_with("_0"):
			zero_indexed = true
			break
	var wanted_num: String = str(choice_idx) if zero_indexed else str(choice_idx + 1)

	for k_raw: Variant in case_map.keys():
		var k_str: String = str(k_raw)
		var case_hit: bool = (k_str == str(case_idx))
		if not case_hit:
			for ct: String in case_tokens:
				if k_str.contains(ct):
					case_hit = true
					break
		if not case_hit:
			continue
		var v_str: String = str(case_map[k_raw])
		for cht: String in choice_tokens:
			if v_str.contains(cht):
				return true
		if (
			v_str == wanted_letter
			or v_str == wanted_num
			or v_str.ends_with("_" + wanted_letter)
			or v_str.ends_with("_" + wanted_num)
		):
			return true
	return false
