extends Node

## Cozy Suno-powered audio manager:
## - Dual-deck crossfading BGM (all 34 full songs + seasonal/weather/time/zone/flight/override selection)
## - Dual-deck seamless biome ambience loops (22 real nature, zone, activity & cozy nest loops)
## - 34-track Music Box / Jukebox player («Шкатулка песен Попухово»)
## - 8-voice pooled real creature voices, game SFX & world foley (74 categories)
## - Precision procedural instrument synth preserved for Flute, Orchestra & Puhraoke pitch notes

const MIX_RATE := 22050.0
const AUDIO_ROOT := "res://assets/original/audio/"

const BURROW_CRYSTAL_NOTES: Array[float] = [587.33, 659.25, 783.99, 880.0, 1046.50, 1174.66, 1318.51]
const ORCHESTRA_NOTES: Array[float] = [523.25, 587.33, 659.25, 698.46, 783.99, 880.00, 987.77, 1046.50]

const VALID_ZONES := [
	"village", "nest", "interior", "crystal_shore", "sea_grotto",
	"bramble_thicket", "magic_marshes", "snow_peaks", "dragon_castle",
	"underground_dungeon", "endless_burrows", "human_edge", "school_classroom",
	"rose_kingdom", "hot_springs", "spirit_wigwam", "museum",
]

const BGM_BASE_DB := -11.5
const BGM_INDOOR_DUCK_DB := 2.0
const BGM_SILENT_DB := -60.0
const AMB_BASE_DB := -27.5
const MUSIC_BOX_BASE_DB := -10.5
const SFX_BASE_DB := -12.5
const SYNTH_BASE_DB := -13.0
const SFX_POOL_SIZE := 4
const BGM_CACHE_MAX := 5
const AMB_CACHE_MAX := 4

## Complete 24-track Jukebox / Music Box catalog (all 22 Suno songs + full remix anthem + music-box lullaby loop)
const JUKEBOX_TRACKS: Array[Dictionary] = [
	{"id": "tin_nyan", "title": "Шкатулка «Тинь-нянь» (Колыбельная)", "subtitle": "Заводная музыкальная шкатулка Попухово", "category": "home", "path": AUDIO_ROOT + "loops/01_music_box_lullaby_loop.mp3"},
	{"id": "anthem_full", "title": "Попушки колыбельная (Полный ремикс)", "subtitle": "Оригинальный полный гимн-колыбельная", "category": "fest", "path": AUDIO_ROOT + "songs/00_popushok_anthem_full.mp3"},
	{"id": "song_01", "title": "Колыбельная Мух-Пупу", "subtitle": "Тихая ночная песенка перед сном", "category": "home", "path": AUDIO_ROOT + "songs/01_lullaby_muh_pupu.mp3"},
	{"id": "song_02", "title": "Главная тема «Тинь-нянь»", "subtitle": "Заглавная мелодия сказочного Попухово", "category": "fest", "path": AUDIO_ROOT + "songs/02_main_theme_tin_nya.mp3"},
	{"id": "song_03", "title": "Солнечная полянка", "subtitle": "Дневная тема деревни Попухово", "category": "home", "path": AUDIO_ROOT + "songs/03_sunny_meadow_puh.mp3"},
	{"id": "song_04", "title": "Уютное гнёздышко", "subtitle": "Тёплая тема домашних гнёздышек", "category": "home", "path": AUDIO_ROOT + "songs/04_cozy_home_muh_nya.mp3"},
	{"id": "song_05", "title": "Дождик за окошком", "subtitle": "Уютная мелодия грибного дождя", "category": "home", "path": AUDIO_ROOT + "songs/05_rainy_window_nine_muh.mp3"},
	{"id": "song_06", "title": "Волшебный лес", "subtitle": "Тайные тропы у Границы с людьми", "category": "world", "path": AUDIO_ROOT + "songs/06_magic_forest_tin_ninya.mp3"},
	{"id": "song_07", "title": "Весёлое Пухраоке", "subtitle": "Задорная песенка мини-игр и сцены", "category": "fest", "path": AUDIO_ROOT + "songs/07_minigame_puh_tin.mp3"},
	{"id": "song_08", "title": "Звёздный сон", "subtitle": "Ночная деревня под светлячками", "category": "home", "path": AUDIO_ROOT + "songs/08_starry_dream_tin_pupu.mp3"},
	{"id": "song_09", "title": "Вальс Пухстеваля", "subtitle": "Торжественный кружащийся вальс", "category": "fest", "path": AUDIO_ROOT + "songs/09_festival_waltz_nya_puh.mp3"},
	{"id": "song_10", "title": "Утро в Попухово", "subtitle": "Рассветное пробуждение полянки", "category": "home", "path": AUDIO_ROOT + "songs/10_morning_wakeup_ninya_tin.mp3"},
	{"id": "song_11", "title": "Волшебные болота", "subtitle": "Владения Хозяина Болот и Барьера", "category": "world", "path": AUDIO_ROOT + "songs/11_magic_swamps_puh_muh.mp3"},
	{"id": "song_12", "title": "Снежные пики Снежинки", "subtitle": "Хрустальные вершины и сияние", "category": "world", "path": AUDIO_ROOT + "songs/12_snowy_peaks_snezhinka.mp3"},
	{"id": "song_13", "title": "Хрустальный берег", "subtitle": "Звенящие кристаллы и Морской грот", "category": "world", "path": AUDIO_ROOT + "songs/13_crystal_shore_min_tin.mp3"},
	{"id": "song_14", "title": "Ягодный Пухстеваль", "subtitle": "Большой праздник урожая и пирогов", "category": "fest", "path": AUDIO_ROOT + "songs/14_berry_festival_puhsteval.mp3"},
	{"id": "song_15", "title": "Горячие источники и банька", "subtitle": "Тёплый пар и цветочные купели", "category": "home", "path": AUDIO_ROOT + "songs/15_hot_springs_bathhouse.mp3"},
	{"id": "song_16", "title": "Школа попушков", "subtitle": "Весёлые уроки в Попушколе", "category": "world", "path": AUDIO_ROOT + "songs/16_popushkola_school.mp3"},
	{"id": "song_17", "title": "Полуночный дозор", "subtitle": "Ночная стража и Замок Пяти Драконов", "category": "world", "path": AUDIO_ROOT + "songs/17_midnight_watch_patrol.mp3"},
	{"id": "song_18", "title": "Напев Пухалтаря", "subtitle": "Древний гимн Священного Пухалтаря", "category": "fest", "path": AUDIO_ROOT + "songs/18_puheltar_altar_chant.mp3"},
	{"id": "song_19", "title": "Подземное Попухово", "subtitle": "Корневые Ходы и Бесконечные норы", "category": "world", "path": AUDIO_ROOT + "songs/19_underground_novy_muh.mp3"},
	{"id": "song_20", "title": "Тропа трепухов", "subtitle": "Озорная тема Терновой чащи", "category": "world", "path": AUDIO_ROOT + "songs/20_trepuh_bramble_lane.mp3"},
	{"id": "song_21", "title": "Полёт над Попухово", "subtitle": "Лёгкий ветер под пушистыми крыльями", "category": "fest", "path": AUDIO_ROOT + "songs/21_popushok_sky_flight.mp3"},
	{"id": "song_22", "title": "Гимн Золотой Короны", "subtitle": "Торжество Королевского попушочка", "category": "fest", "path": AUDIO_ROOT + "songs/22_golden_crown_anthem.mp3"},
	{"id": "song_23", "title": "Звёздный полёт", "subtitle": "Розовый Замок Альтаира и ночной звездопад", "category": "world", "path": AUDIO_ROOT + "songs/23_starry_flight_tin_ni_nya.mp3"},
	{"id": "song_24", "title": "Пухраоке! Лесная сцена", "subtitle": "Зажигательный концерт на лесной сцене", "category": "fest", "path": AUDIO_ROOT + "songs/24_puhraoke_forest_stage.mp3"},
	{"id": "song_25", "title": "Новогодний хоровод", "subtitle": "Зимний праздник и Балет Снежиков", "category": "fest", "path": AUDIO_ROOT + "songs/25_new_year_horovod_puh_tin.mp3"},
	{"id": "song_26", "title": "Попухи Карибского болота", "subtitle": "Озорные приключения, беляши и охота на трепухов", "category": "fest", "path": AUDIO_ROOT + "songs/26_caribbean_swamp_popuhi.mp3"},
	{"id": "song_27", "title": "Новости от Суетуна!", "subtitle": "Срочный выпуск «Пухфликс» и «Вестник Попухово»", "category": "fest", "path": AUDIO_ROOT + "songs/27_suetun_news_pi_pi_puh.mp3"},
	{"id": "song_28", "title": "Салон «Сладкая Ягодка»", "subtitle": "Салон «Пухмух», Пекарня и ягодная мастерская", "category": "home", "path": AUDIO_ROOT + "songs/28_salon_sweet_berry.mp3"},
	{"id": "song_29", "title": "Поляна Лечебного и Огонька", "subtitle": "Грибная лечебная и свидания под сиренью", "category": "world", "path": AUDIO_ROOT + "songs/29_healer_fire_glade.mp3"},
	{"id": "song_30", "title": "Гнездюхский хит", "subtitle": "Уютная песенка садика Гнездюха", "category": "home", "path": AUDIO_ROOT + "songs/30_gnezdyuh_hit_min_puh.mp3"},
	{"id": "song_31", "title": "Мастерская Дона", "subtitle": "Тыквенный поезд и весёлая мельница Дона", "category": "world", "path": AUDIO_ROOT + "songs/31_dons_workshop_tin_puh.mp3"},
	{"id": "song_32", "title": "Хозяин Болот", "subtitle": "Хранитель Барьера, избушка на мху и Вигвам духов", "category": "world", "path": AUDIO_ROOT + "songs/32_swamp_master_theme.mp3"},
]

## Special override & seasonal music loop tracks
const SPECIAL_BGM_PATHS: Dictionary = {
	"rhythm_minigame": AUDIO_ROOT + "loops/08_rhythm_minigame_loop.mp3",
	"berry_rain_minigame": AUDIO_ROOT + "loops/09_berry_rain_minigame_loop.mp3",
	"snow_globe_oracle": AUDIO_ROOT + "loops/10_snow_globe_oracle_loop.mp3",
	"minigame_puh_tin": AUDIO_ROOT + "songs/07_minigame_puh_tin.mp3",
	"snowy_winter_night": AUDIO_ROOT + "loops/06_snowy_winter_night_loop.mp3",
	"hot_springs": AUDIO_ROOT + "songs/15_hot_springs_bathhouse.mp3",
	"altar_chant": AUDIO_ROOT + "songs/18_puheltar_altar_chant.mp3",
	"sky_flight": AUDIO_ROOT + "songs/21_popushok_sky_flight.mp3",
	"crown_anthem": AUDIO_ROOT + "songs/22_golden_crown_anthem.mp3",
	"festival_waltz": AUDIO_ROOT + "songs/09_festival_waltz_nya_puh.mp3",
	"starry_flight": AUDIO_ROOT + "songs/23_starry_flight_tin_ni_nya.mp3",
	"puhraoke_stage": AUDIO_ROOT + "songs/24_puhraoke_forest_stage.mp3",
	"new_year_horovod": AUDIO_ROOT + "songs/25_new_year_horovod_puh_tin.mp3",
	"caribbean_swamp": AUDIO_ROOT + "songs/26_caribbean_swamp_popuhi.mp3",
	"suetun_news": AUDIO_ROOT + "songs/27_suetun_news_pi_pi_puh.mp3",
	"salon_berry": AUDIO_ROOT + "songs/28_salon_sweet_berry.mp3",
	"healer_fire_glade": AUDIO_ROOT + "songs/29_healer_fire_glade.mp3",
	"gnezdyuh_hit": AUDIO_ROOT + "songs/30_gnezdyuh_hit_min_puh.mp3",
	"don_workshop": AUDIO_ROOT + "songs/31_dons_workshop_tin_puh.mp3",
	"swamp_master": AUDIO_ROOT + "songs/32_swamp_master_theme.mp3",
}

## Seamless biome, weather, cozy nest & activity ambient loop paths (22 real loops)
const AMBIENT_LOOP_PATHS: Dictionary = {
	"village_day": AUDIO_ROOT + "loops/02_popuhovo_day_meadow_loop.mp3",
	"village_night": AUDIO_ROOT + "loops/03_popuhovo_night_fireflies_loop.mp3",
	"rain_cozy": AUDIO_ROOT + "loops/04_cozy_rain_nest_loop.mp3",
	"hot_spring": AUDIO_ROOT + "loops/05_hot_spring_bath_loop.mp3",
	"winter_night": AUDIO_ROOT + "loops/06_snowy_winter_night_loop.mp3",
	"nest_hearth": AUDIO_ROOT + "loops/07_popuhovo_campfire_loop.mp3",
	"magic_marshes": AUDIO_ROOT + "world_loops/01_magic_swamps_barrier_loop.mp3",
	"crystal_shore": AUDIO_ROOT + "world_loops/02_crystal_shore_grotto_loop.mp3",
	"human_edge": AUDIO_ROOT + "world_loops/03_enchanted_forest_canopy_loop.mp3",
	"underground_dungeon": AUDIO_ROOT + "world_loops/04_underground_moss_tunnels_loop.mp3",
	"bramble_thicket": AUDIO_ROOT + "world_loops/05_trepuh_bramble_thicket_loop.mp3",
	"snow_peaks": AUDIO_ROOT + "world_loops/06_snowy_peaks_breeze_loop.mp3",
	"watermill_brook": AUDIO_ROOT + "world_loops/07_watermill_brook_loop.mp3",
	"berry_cauldron": AUDIO_ROOT + "world_loops/08_berry_jam_cauldron_loop.mp3",
	"nightstand_rain_roof": AUDIO_ROOT + "world_loops/09_nightstand_rain_roof_loop.mp3",
	"nightstand_fireplace": AUDIO_ROOT + "world_loops/10_nightstand_fireplace_loop.mp3",
	"nightstand_forest_crickets": AUDIO_ROOT + "world_loops/11_nightstand_forest_crickets_loop.mp3",
	"winter_blizzard_window": AUDIO_ROOT + "world_loops/12_winter_blizzard_window_loop.mp3",
	"dragon_castle": AUDIO_ROOT + "world_loops/13_dragon_castle_hall_loop.mp3",
	"rose_kingdom": AUDIO_ROOT + "world_loops/14_rose_kingdom_garden_loop.mp3",
	"morning_fair": AUDIO_ROOT + "world_loops/15_morning_fair_bazaar_loop.mp3",
	"spirit_wigwam": AUDIO_ROOT + "world_loops/16_spirit_wigwam_tent_loop.mp3",
}

## All 74 real Suno one-shot voice/SFX/foley categories
const SFX_CLIPS: Dictionary = {
	# Creature voices (10 paired + 12 new bespoke voices)
	"voice_happy": [AUDIO_ROOT + "creature_voices/01_happy_chirp_trill_v1.mp3", AUDIO_ROOT + "creature_voices/01_happy_chirp_trill_v2.mp3"],
	"voice_greet": [AUDIO_ROOT + "creature_voices/02_greeting_peep_peep_v1.mp3", AUDIO_ROOT + "creature_voices/02_greeting_peep_peep_v2.mp3"],
	"voice_purr": [AUDIO_ROOT + "creature_voices/03_sleepy_purr_yawn_v1.mp3", AUDIO_ROOT + "creature_voices/03_sleepy_purr_yawn_v2.mp3"],
	"voice_curious": [AUDIO_ROOT + "creature_voices/04_curious_question_chirp_v1.mp3", AUDIO_ROOT + "creature_voices/04_curious_question_chirp_v2.mp3"],
	"voice_trepuh": [AUDIO_ROOT + "creature_voices/05_grumpy_trepuh_squeak_v1.mp3", AUDIO_ROOT + "creature_voices/05_grumpy_trepuh_squeak_v2.mp3"],
	"voice_sneeze": [AUDIO_ROOT + "creature_voices/06_tiny_fluff_sneeze_v1.mp3", AUDIO_ROOT + "creature_voices/06_tiny_fluff_sneeze_v2.mp3"],
	"voice_giggle": [AUDIO_ROOT + "creature_voices/07_tickled_giggle_ultrasqueak_v1.mp3", AUDIO_ROOT + "creature_voices/07_tickled_giggle_ultrasqueak_v2.mp3"],
	"voice_sad": [AUDIO_ROOT + "creature_voices/08_sad_whimper_cuddle_v1.mp3", AUDIO_ROOT + "creature_voices/08_sad_whimper_cuddle_v2.mp3"],
	"voice_snezhinka": [AUDIO_ROOT + "creature_voices/09_snezhinka_crystal_peep_v1.mp3", AUDIO_ROOT + "creature_voices/09_snezhinka_crystal_peep_v2.mp3"],
	"voice_chorus": [AUDIO_ROOT + "creature_voices/10_popushok_chorus_symphony_v1.mp3", AUDIO_ROOT + "creature_voices/10_popushok_chorus_symphony_v2.mp3"],
	"voice_royal_ugolek": [AUDIO_ROOT + "creature_voices/11_royal_ugolek_velvet_muh_v2.mp3"],
	"voice_mint_shy": [AUDIO_ROOT + "creature_voices/12_mint_popuh_shy_peep_v1.mp3"],
	"voice_suetun_news": [AUDIO_ROOT + "creature_voices/13_suetun_excited_news_trill_v1.mp3"],
	"voice_nose_boop": [AUDIO_ROOT + "creature_voices/14_nose_boop_surprised_squeak_v1.mp3"],
	"voice_petting_purr": [AUDIO_ROOT + "creature_voices/15_petting_sweet_purr_v2.mp3"],
	"voice_call_reply": [AUDIO_ROOT + "creature_voices/16_mic_call_happy_reply_v1.mp3"],
	"voice_sleepy_snuffle": [AUDIO_ROOT + "creature_voices/17_sleepy_snuffle_dream_peep_v1.mp3"],
	"voice_postcard_delight": [AUDIO_ROOT + "creature_voices/18_gift_postcard_delight_trill_v2.mp3"],
	"voice_baby_peep": [AUDIO_ROOT + "creature_voices/19_baby_nursery_tiny_peep_v1.mp3"],
	"voice_frost_elder": [AUDIO_ROOT + "creature_voices/20_frost_elder_crystal_coo_v2.mp3"],
	"voice_lilac_duet": [AUDIO_ROOT + "creature_voices/21_romantic_lilac_duet_chirp_v1.mp3"],
	"voice_detective_eclipse": [AUDIO_ROOT + "creature_voices/22_detective_eclipse_hmm_peep_v2.mp3"],
	# Game SFX (14 paired + 26 new bespoke SFX)
	"sfx_crown_fanfare": [AUDIO_ROOT + "sfx/01_golden_crown_fanfare_v1.mp3", AUDIO_ROOT + "sfx/01_golden_crown_fanfare_v2.mp3"],
	"sfx_berry_chime": [AUDIO_ROOT + "sfx/02_berry_sparkle_chime_v1.mp3", AUDIO_ROOT + "sfx/02_berry_sparkle_chime_v2.mp3"],
	"sfx_hop": [AUDIO_ROOT + "sfx/03_fluffy_hop_bounce_v1.mp3", AUDIO_ROOT + "sfx/03_fluffy_hop_bounce_v2.mp3"],
	"sfx_bubble_bath": [AUDIO_ROOT + "sfx/04_warm_bubble_bath_v1.mp3", AUDIO_ROOT + "sfx/04_warm_bubble_bath_v2.mp3"],
	"sfx_groom": [AUDIO_ROOT + "sfx/05_fluff_combing_petting_v1.mp3", AUDIO_ROOT + "sfx/05_fluff_combing_petting_v2.mp3"],
	"sfx_eat": [AUDIO_ROOT + "sfx/06_berry_munch_eat_v1.mp3", AUDIO_ROOT + "sfx/06_berry_munch_eat_v2.mp3"],
	"sfx_tummy": [AUDIO_ROOT + "sfx/07_tummy_rumble_oops_v1.mp3", AUDIO_ROOT + "sfx/07_tummy_rumble_oops_v2.mp3"],
	"sfx_ui_click": [AUDIO_ROOT + "sfx/08_ui_click_puff_v1.mp3", AUDIO_ROOT + "sfx/08_ui_click_puff_v2.mp3"],
	"sfx_wing_flap": [AUDIO_ROOT + "sfx/09_wing_flutter_flap_v1.mp3", AUDIO_ROOT + "sfx/09_wing_flutter_flap_v2.mp3"],
	"sfx_pop": [AUDIO_ROOT + "sfx/10_firefly_catch_pop_v1.mp3", AUDIO_ROOT + "sfx/10_firefly_catch_pop_v2.mp3"],
	"sfx_menu_tick": [AUDIO_ROOT + "sfx/11_menu_scroll_tick_v1.mp3", AUDIO_ROOT + "sfx/11_menu_scroll_tick_v2.mp3"],
	"sfx_tea_pour": [AUDIO_ROOT + "sfx/12_mint_tea_pour_v1.mp3", AUDIO_ROOT + "sfx/12_mint_tea_pour_v2.mp3"],
	"sfx_remove_burr": [AUDIO_ROOT + "sfx/13_remove_trepuh_burr_v1.mp3", AUDIO_ROOT + "sfx/13_remove_trepuh_burr_v2.mp3"],
	"sfx_fluff_dome": [AUDIO_ROOT + "sfx/14_protective_fluff_dome_v1.mp3", AUDIO_ROOT + "sfx/14_protective_fluff_dome_v2.mp3"],
	"sfx_oracle_chime": [AUDIO_ROOT + "sfx/15_snow_globe_oracle_chime_v1.mp3"],
	"sfx_guest_bell": [AUDIO_ROOT + "sfx/16_guest_door_knock_bell_v2.mp3"],
	"sfx_camera_shutter": [AUDIO_ROOT + "sfx/17_polaroid_postcard_snap_v1.mp3"],
	"sfx_wardrobe_poof": [AUDIO_ROOT + "sfx/18_wardrobe_dressup_poof_v2.mp3"],
	"sfx_lamp_click": [AUDIO_ROOT + "sfx/19_amber_lamp_garland_click_v2.mp3"],
	"sfx_rhythm_combo": [AUDIO_ROOT + "sfx/20_puhraoke_rhythm_combo_v1.mp3"],
	"sfx_star_catch": [AUDIO_ROOT + "sfx/21_shooting_star_catch_v1.mp3"],
	"sfx_soft_wakeup": [AUDIO_ROOT + "sfx/22_soft_wakeup_notify_v1.mp3"],
	"sfx_decree_gavel": [AUDIO_ROOT + "sfx/23_council_decree_gavel_v2.mp3"],
	"sfx_story_chime": [AUDIO_ROOT + "sfx/24_story_chapter_harp_chime_v2.mp3"],
	"sfx_cauldron_bubble": [AUDIO_ROOT + "sfx/25_single_cauldron_bubble_v2.mp3"],
	"sfx_music_box_windup": [AUDIO_ROOT + "sfx/26_music_box_windup_key_v1.mp3"],
	"sfx_craft_done": [AUDIO_ROOT + "sfx/27_craft_cooking_done_v1.mp3"],
	"sfx_garden_water": [AUDIO_ROOT + "sfx/28_garden_plant_water_v1.mp3"],
	"sfx_nest_decor": [AUDIO_ROOT + "sfx/29_nest_decor_place_v1.mp3"],
	"sfx_village_upgrade": [AUDIO_ROOT + "sfx/30_village_building_upgrade_v1.mp3"],
	"sfx_rainbow_coin": [AUDIO_ROOT + "sfx/31_rainbow_buttons_coin_v1.mp3"],
	"sfx_gift_wrap": [AUDIO_ROOT + "sfx/32_mailbox_gift_wrap_v1.mp3"],
	"sfx_school_stamp": [AUDIO_ROOT + "sfx/33_school_stamp_bell_v2.mp3"],
	"sfx_museum_fanfare": [AUDIO_ROOT + "sfx/34_discovery_museum_fanfare_v1.mp3"],
	"sfx_water_treasure": [AUDIO_ROOT + "sfx/35_water_treasure_catch_v2.mp3"],
	"sfx_fast_travel": [AUDIO_ROOT + "sfx/36_fast_travel_fluff_whoosh_v2.mp3"],
	"sfx_birthday_popper": [AUDIO_ROOT + "sfx/37_birthday_party_popper_v1.mp3"],
	"sfx_save_clasp": [AUDIO_ROOT + "sfx/38_save_game_book_clasp_v1.mp3"],
	"sfx_pea_pop": [AUDIO_ROOT + "sfx/39_pea_chaos_mischief_pop_v1.mp3"],
	"sfx_theater_chimes": [AUDIO_ROOT + "sfx/40_theater_curtain_chimes_v1.mp3"],
	# World Foley SFX (10 paired + 2 new paw-step surfaces)
	"foley_step_grass": [AUDIO_ROOT + "world_sfx/01_paws_grass_moss_v1.mp3", AUDIO_ROOT + "world_sfx/01_paws_grass_moss_v2.mp3"],
	"foley_step_wood": [AUDIO_ROOT + "world_sfx/02_paws_wood_stumps_v1.mp3", AUDIO_ROOT + "world_sfx/02_paws_wood_stumps_v2.mp3"],
	"foley_step_snow": [AUDIO_ROOT + "world_sfx/03_paws_crisp_snow_v1.mp3", AUDIO_ROOT + "world_sfx/03_paws_crisp_snow_v2.mp3"],
	"foley_step_stone": [AUDIO_ROOT + "world_sfx/11_paws_stone_crystal_v2.mp3"],
	"foley_step_water": [AUDIO_ROOT + "world_sfx/12_paws_shallow_water_v1.mp3"],
	"foley_bush_rustle": [AUDIO_ROOT + "world_sfx/04_berry_bush_leaf_rustle_v1.mp3", AUDIO_ROOT + "world_sfx/04_berry_bush_leaf_rustle_v2.mp3"],
	"foley_water_splash": [AUDIO_ROOT + "world_sfx/05_water_splash_pebble_plop_v1.mp3", AUDIO_ROOT + "world_sfx/05_water_splash_pebble_plop_v2.mp3"],
	"foley_nest_door": [AUDIO_ROOT + "world_sfx/06_hollow_nest_wooden_door_v1.mp3", AUDIO_ROOT + "world_sfx/06_hollow_nest_wooden_door_v2.mp3"],
	"foley_paper": [AUDIO_ROOT + "world_sfx/07_paper_puhnews_rustle_v1.mp3", AUDIO_ROOT + "world_sfx/07_paper_puhnews_rustle_v2.mp3"],
	"foley_altar": [AUDIO_ROOT + "world_sfx/08_puheltar_altar_shimmer_v1.mp3", AUDIO_ROOT + "world_sfx/08_puheltar_altar_shimmer_v2.mp3"],
	"foley_don_train": [AUDIO_ROOT + "world_sfx/09_dons_toy_train_v1.mp3", AUDIO_ROOT + "world_sfx/09_dons_toy_train_v2.mp3"],
	"foley_blanket": [AUDIO_ROOT + "world_sfx/10_fluffy_nest_blanket_v1.mp3", AUDIO_ROOT + "world_sfx/10_fluffy_nest_blanket_v2.mp3"],
}

var muted: bool = false
var music_volume: float = 0.85
var ambience_volume: float = 0.0
var sfx_volume: float = 0.90

const _WEB_AUDIO_BOOTSTRAP_JS := """
(function() {
  if (window.__popuhovoAudio) return;
  const A = {
    unlocked: false,
    ctx: null,
    bgmEl: null,
    ambEl: null,
    musicWantUrl: "",
    musicCurUrl: "",
    musicTargetVol: 0.0,
    musicPhase: "idle",
    ambWantUrl: "",
    ambCurUrl: "",
    ambTargetVol: 0.0,
    ambPhase: "idle",
    sfxCache: new Map(),
    sfxLoading: new Map(),
    activeVoice: null,
    activeStep: null,
    activeSfx: [],
    absUrl: function(rel) {
      if (!rel) return "";
      try { return new URL(rel, window.location.href).href; } catch (e) { return rel; }
    },
    ensureEls: function() {
      if (!A.bgmEl) {
        A.bgmEl = new Audio();
        A.bgmEl.loop = true;
        A.bgmEl.preload = "auto";
        A.bgmEl.volume = 0.0;
      }
      if (!A.ambEl) {
        A.ambEl = new Audio();
        A.ambEl.loop = true;
        A.ambEl.preload = "auto";
        A.ambEl.volume = 0.0;
      }
    },
    ensureCtx: function() {
      if (!A.ctx) {
        const AC = window.AudioContext || window.webkitAudioContext;
        if (AC) A.ctx = new AC();
      }
      if (A.ctx && A.ctx.state === "suspended") {
        A.ctx.resume().catch(function() {});
      }
      return A.ctx;
    },
    unlock: function() {
      A.unlocked = true;
      A.ensureEls();
      A.ensureCtx();
      A.tickChannel("bgm");
      A.tickChannel("amb");
    },
    setMusic: function(rel, vol) {
      A.ensureEls();
      const u = A.absUrl(rel);
      A.musicWantUrl = u;
      A.musicTargetVol = Math.max(0.0, Math.min(1.0, Number(vol) || 0.0));
      if (A.unlocked) A.tickChannel("bgm");
    },
    setAmb: function(rel, vol) {
      A.ensureEls();
      const u = A.absUrl(rel);
      A.ambWantUrl = u;
      A.ambTargetVol = Math.max(0.0, Math.min(1.0, Number(vol) || 0.0));
      if (A.unlocked) A.tickChannel("amb");
    },
    tickChannel: function(kind) {
      A.ensureEls();
      const isBgm = (kind === "bgm");
      const el = isBgm ? A.bgmEl : A.ambEl;
      const wantUrl = isBgm ? A.musicWantUrl : A.ambWantUrl;
      const curUrl = isBgm ? A.musicCurUrl : A.ambCurUrl;
      const targetVol = isBgm ? A.musicTargetVol : A.ambTargetVol;
      if (!el) return;
      if (!A.unlocked) return;

      const needSwap = (wantUrl !== curUrl);
      const wantSilent = (!wantUrl || targetVol <= 0.002);

      if (needSwap || wantSilent) {
        if (!el.paused && el.volume > 0.025) {
          el.volume = Math.max(0.0, el.volume - 0.09);
          return;
        }
        el.volume = 0.0;
        if (!el.paused) {
          try { el.pause(); } catch (e) {}
        }
        if (needSwap) {
          if (isBgm) A.musicCurUrl = wantUrl; else A.ambCurUrl = wantUrl;
          if (wantUrl) {
            el.src = wantUrl;
            el.currentTime = 0;
          } else {
            el.removeAttribute("src");
            try { el.load(); } catch (e) {}
          }
        }
        if (wantSilent) return;
      }

      if (wantUrl && targetVol > 0.002) {
        if (el.paused) {
          const p = el.play();
          if (p && typeof p.catch === "function") p.catch(function() {});
        }
        const diff = targetVol - el.volume;
        if (Math.abs(diff) <= 0.03) {
          el.volume = targetVol;
        } else {
          el.volume = Math.max(0.0, Math.min(1.0, el.volume + Math.sign(diff) * 0.04));
        }
      }
    },
    _fireBuffer: function(buf, vol, pitch, slot) {
      const ctx = A.ensureCtx();
      if (!ctx || !buf) return;
      if (slot === "voice" && A.activeVoice) {
        try { A.activeVoice.stop(); } catch (e) {}
        A.activeVoice = null;
      } else if (slot === "step" && A.activeStep) {
        try { A.activeStep.stop(); } catch (e) {}
        A.activeStep = null;
      } else if (slot === "sfx") {
        while (A.activeSfx.length >= 3) {
          const old = A.activeSfx.shift();
          try { old.stop(); } catch (e) {}
        }
      }
      const src = ctx.createBufferSource();
      src.buffer = buf;
      src.playbackRate.value = Math.max(0.65, Math.min(1.5, Number(pitch) || 1.0));
      const gain = ctx.createGain();
      gain.gain.value = Math.max(0.0, Math.min(1.0, Number(vol) || 0.0));
      src.connect(gain);
      gain.connect(ctx.destination);
      if (slot === "voice") {
        A.activeVoice = src;
        src.onended = function() { if (A.activeVoice === src) A.activeVoice = null; };
      } else if (slot === "step") {
        A.activeStep = src;
        src.onended = function() { if (A.activeStep === src) A.activeStep = null; };
      } else {
        A.activeSfx.push(src);
        src.onended = function() {
          const idx = A.activeSfx.indexOf(src);
          if (idx >= 0) A.activeSfx.splice(idx, 1);
        };
      }
      try { src.start(0); } catch (e) {}
    },
    playSfx: function(rel, vol, pitch, slot) {
      if (!A.unlocked || !rel || vol <= 0.002) return;
      const ctx = A.ensureCtx();
      if (!ctx) return;
      const url = A.absUrl(rel);
      const cached = A.sfxCache.get(url);
      if (cached) {
        A._fireBuffer(cached, vol, pitch, slot || "sfx");
        return;
      }
      if (A.sfxLoading.has(url)) return;
      const startedAt = performance.now();
      const prom = fetch(url)
        .then(function(r) { if (!r.ok) throw new Error("HTTP " + r.status); return r.arrayBuffer(); })
        .then(function(ab) { return ctx.decodeAudioData(ab); })
        .then(function(buf) {
          A.sfxCache.set(url, buf);
          A.sfxLoading.delete(url);
          if (performance.now() - startedAt < 450) {
            A._fireBuffer(buf, vol, pitch, slot || "sfx");
          }
        })
        .catch(function() { A.sfxLoading.delete(url); });
      A.sfxLoading.set(url, prom);
    },
    playTone: function(f0, f1, dur, gainVal, shape, delaySec) {
      if (!A.unlocked || gainVal <= 0.001 || dur <= 0.005) return;
      const ctx = A.ensureCtx();
      if (!ctx) return;
      const now = ctx.currentTime + Math.max(0.0, Number(delaySec) || 0.0);
      const d = Math.max(0.02, Number(dur) || 0.1);
      const osc = ctx.createOscillator();
      osc.type = (shape === "tri") ? "triangle" : ((shape === "rasp") ? "sawtooth" : "sine");
      osc.frequency.setValueAtTime(Math.max(40.0, Number(f0) || 440.0), now);
      osc.frequency.linearRampToValueAtTime(Math.max(40.0, Number(f1) || 440.0), now + d);
      const g = ctx.createGain();
      const peak = Math.max(0.001, Math.min(0.65, Number(gainVal) || 0.15));
      g.gain.setValueAtTime(0.0001, now);
      g.gain.linearRampToValueAtTime(peak, now + Math.min(0.025, d * 0.25));
      g.gain.exponentialRampToValueAtTime(0.0001, now + d);
      osc.connect(g);
      g.connect(ctx.destination);
      try {
        osc.start(now);
        osc.stop(now + d + 0.02);
      } catch (e) {}
    }
  };
  A.ensureEls();
  const onGesture = function() {
    A.unlock();
  };
  window.addEventListener("pointerdown", onGesture, { capture: true, passive: true });
  window.addEventListener("keydown", onGesture, { capture: true, passive: true });
  window.addEventListener("touchstart", onGesture, { capture: true, passive: true });
  setInterval(function() {
    A.tickChannel("bgm");
    A.tickChannel("amb");
  }, 35);
  window.__popuhovoAudio = A;
})();
"""

var _is_headless: bool = false
var _use_web_native_audio: bool = false
var _web_last_music_url: String = ""
var _web_last_music_vol: float = -1.0
var _web_last_amb_url: String = ""
var _web_last_amb_vol: float = -1.0
var _clock: float = 0.0
var _initial_audio_started: bool = false
var _web_audio_unlocked: bool = false
var _synth_idle_timer: float = 0.0

# Procedural synth (preserved for pitch-accurate flute, orchestra & Puhraoke lane notes)
var _player: AudioStreamPlayer
var _playback: AudioStreamGeneratorPlayback
var _voices: Array[Dictionary] = []

# Dual-deck streaming BGM (only 2 decoders max for WebAssembly memory safety)
var _bgm_decks: Array[AudioStreamPlayer] = []
var _bgm_deck_paths: Array[String] = ["", ""]
var _bgm_active_deck: int = 0
var _bgm_cache: Dictionary = {}
var _bgm_cache_order: Array[String] = []
var _pending_bgm_path: String = ""
var _pending_bgm_immediate: bool = false
var _pending_box_path: String = ""
var _bgm_failed_paths: Dictionary = {}

# Dual-deck streaming biome ambience loops
var _amb_decks: Array[AudioStreamPlayer] = []
var _amb_deck_paths: Array[String] = ["", ""]
var _amb_active_deck: int = 0
var _amb_cache: Dictionary = {}
var _amb_cache_order: Array[String] = []

# Dedicated 24-track Music Box / Jukebox player
var _music_box_player: AudioStreamPlayer
var _music_box_active: bool = false
var _music_box_track_id: String = ""
var _music_box_pin_world: bool = false

# Pooled one-shot SFX + dedicated monophonic creature voice & paw-step players
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_pool_idx: int = 0
var _voice_player: AudioStreamPlayer
var _step_player: AudioStreamPlayer
var _sfx_cache: Dictionary = {}
var _sfx_last_variant: Dictionary = {}
var _sfx_cooldowns: Dictionary = {}

# Dynamic state
var _current_zone: String = "village"
var _target_night: bool = false
var _current_phase: String = "day"
var _current_weather: String = "clear"
var _indoor_bgm: bool = false
var _current_nest_id: String = ""
var _current_nest_variant: String = ""
var _festival_bgm_active: bool = false
var _title_bgm_active: bool = true
var _music_override_id: String = ""
var _amb_override_key: String = ""
var _is_flying_bgm: bool = false
var _last_rainbow_buttons: int = -1
var _suppress_event_sfx_until: float = 1.50
var _guest_bell_cd: float = 0.0
var _story_chime_cd: float = 0.0
var _chirp_rr: int = 0
var _jukebox_by_id: Dictionary = {}


func _ready() -> void:
	_is_headless = DisplayServer.get_name() == "headless"
	for tr: Dictionary in JUKEBOX_TRACKS:
		_jukebox_by_id[str(tr["id"])] = tr

	_target_night = TimeSystem.is_night()
	_current_phase = TimeSystem.get_phase()
	_current_weather = str(TimeSystem.weather_id)
	_festival_bgm_active = FluffSystem.is_any_festival_active()
	_last_rainbow_buttons = FluffSystem.rainbow_buttons

	EventBus.time_updated.connect(_on_time_updated)
	EventBus.phase_changed.connect(func(p: String) -> void: _current_phase = p)
	EventBus.weather_changed.connect(func(w: String) -> void: _current_weather = w)
	EventBus.zone_changed.connect(set_zone)
	EventBus.festival_changed.connect(_on_festival_changed)
	EventBus.nest_enter_requested.connect(func(nest_id: String, variant: String, _r: Vector2) -> void:
		_indoor_bgm = true
		_is_flying_bgm = false
		_current_nest_id = nest_id
		_current_nest_variant = variant
		play_nest_door()
	)
	EventBus.nest_exit_requested.connect(func() -> void:
		_indoor_bgm = false
		_current_nest_id = ""
		_current_nest_variant = ""
		_amb_override_key = ""
		play_nest_door()
		if not _music_box_pin_world:
			stop_music_box(false)
	)
	EventBus.flight_mode_changed.connect(func(is_flying: bool) -> void:
		_is_flying_bgm = is_flying
	)
	EventBus.item_eaten.connect(func(_item_id: String) -> void: play_eat_berry())
	EventBus.wild_popushok_groomed.connect(func(_sp: String, _care: String) -> void:
		play_groom_pet()
		play_petting_purr()
	)
	EventBus.trepuh_washed.connect(func(_npc_id: String) -> void: play_remove_burr())
	EventBus.trepuh_collapse_triggered.connect(func() -> void: play_sad_whimper())
	if not EventBus.nest_guest_invited.is_connected(_on_nest_guest_invited):
		EventBus.nest_guest_invited.connect(_on_nest_guest_invited)
	if not EventBus.personal_story_updated.is_connected(_on_personal_story_updated):
		EventBus.personal_story_updated.connect(_on_personal_story_updated)

	# Automatic SFX & activity-loop hooks for gameplay EventBus signals
	EventBus.item_crafted.connect(func(_recipe_id: String, _result_item: String, _amount: int, _is_first: bool) -> void:
		if not _is_event_sfx_suppressed():
			play_craft_done()
	)
	EventBus.wardrobe_changed.connect(func() -> void:
		if not _is_event_sfx_suppressed():
			play_wardrobe_poof()
	)
	EventBus.nest_decor_changed.connect(func(_decor_id: String, _placed: bool) -> void:
		if not _is_event_sfx_suppressed():
			play_nest_decor_place()
	)
	EventBus.nest_furniture_changed.connect(func() -> void:
		if not _is_event_sfx_suppressed():
			play_nest_decor_place()
	)
	EventBus.rainbow_buttons_changed.connect(_on_rainbow_buttons_changed)
	EventBus.museum_updated.connect(func() -> void:
		if not _is_event_sfx_suppressed():
			play_museum_fanfare()
	)
	EventBus.water_treasure_caught.connect(func(_treasure_id: String) -> void:
		if not _is_event_sfx_suppressed():
			play_water_treasure_catch()
	)
	EventBus.fast_travel_requested.connect(func(_zone_id: String) -> void:
		if not _is_event_sfx_suppressed():
			play_fast_travel_whoosh()
	)
	EventBus.map_teleport_requested.connect(func(_zone_id: String, _spot_id: String) -> void:
		if not _is_event_sfx_suppressed():
			play_fast_travel_whoosh()
	)
	EventBus.game_saved.connect(func() -> void:
		if not _is_event_sfx_suppressed():
			play_save_book_clasp()
	)
	EventBus.village_upgrade_changed.connect(func(_building_id: String, _new_level: int) -> void:
		if not _is_event_sfx_suppressed():
			play_village_upgrade()
	)
	EventBus.gift_wrapped.connect(func(entry: Dictionary) -> void:
		if not entry.is_empty() and not _is_event_sfx_suppressed():
			play_gift_wrap()
	)
	EventBus.school_stamp_earned.connect(func(_teacher_id: String) -> void:
		if not _is_event_sfx_suppressed():
			play_school_stamp()
	)
	EventBus.birthday_celebrated.connect(func(_species_id: String, _is_player_bday: bool) -> void:
		if not _is_event_sfx_suppressed():
			play_birthday_popper()
	)
	EventBus.story_cutscene_requested.connect(func(cutscene_id: String) -> void:
		if cutscene_id.to_lower().contains("coronation"):
			set_music_override("crown_anthem")
	)
	EventBus.story_cutscene_finished.connect(func(cutscene_id: String) -> void:
		if cutscene_id.to_lower().contains("coronation") and _music_override_id == "crown_anthem":
			set_music_override("")
	)
	EventBus.cauldron_requested.connect(func() -> void:
		set_ambience_override("berry_cauldron")
	)
	EventBus.culinary_kitchen_requested.connect(func(_tab_idx: int) -> void:
		set_ambience_override("berry_cauldron")
	)
	EventBus.don_workshop_requested.connect(func() -> void:
		set_ambience_override("watermill_brook")
	)
	EventBus.ui_modal_changed.connect(func(is_blocking: bool) -> void:
		if not is_blocking and _amb_override_key in ["berry_cauldron", "watermill_brook", "morning_fair", "spirit_wigwam"]:
			clear_ambience_override()
	)
	EventBus.game_loaded.connect(func() -> void:
		suppress_event_sfx(0.35)
		_is_flying_bgm = false
		_amb_override_key = ""
		_last_rainbow_buttons = FluffSystem.rainbow_buttons
	)
	EventBus.new_game_started.connect(func() -> void:
		suppress_event_sfx(0.35)
		_is_flying_bgm = false
		_amb_override_key = ""
		_last_rainbow_buttons = FluffSystem.rainbow_buttons
	)
	EventBus.return_to_title_requested.connect(func() -> void:
		_indoor_bgm = false
		_is_flying_bgm = false
		_current_nest_id = ""
		_current_nest_variant = ""
		_festival_bgm_active = false
		_music_override_id = ""
		_amb_override_key = ""
		_title_bgm_active = true
		suppress_event_sfx(0.40)
		stop_music_box(false)
		set_zone("village")
	)

	if _is_headless:
		return

	if OS.has_feature("web") and Engine.max_fps == 0:
		Engine.max_fps = 60

	# 1. Precision procedural instrument synth (Flute, Orchestra, Puhraoke lane notes)
	# Keep stopped while idle so AudioStreamGenerator never burns WASM CPU or underruns at startup!
	_player = AudioStreamPlayer.new()
	_player.name = "SynthVoice"
	_player.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = MIX_RATE
	gen.buffer_length = 0.24
	_player.stream = gen
	_sync_sfx_volume()
	add_child(_player)
	_playback = null

	# 2. Dual-deck streaming BGM players
	for i in range(2):
		var p := AudioStreamPlayer.new()
		p.name = "BgmDeck_%d" % i
		p.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
		p.volume_db = BGM_SILENT_DB
		add_child(p)
		_bgm_decks.append(p)

	# 3. Dual-deck streaming biome ambience players
	for i in range(2):
		var ap := AudioStreamPlayer.new()
		ap.name = "AmbDeck_%d" % i
		ap.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
		ap.volume_db = BGM_SILENT_DB
		add_child(ap)
		_amb_decks.append(ap)

	# 4. Dedicated 24-track Music Box / Jukebox player
	_music_box_player = AudioStreamPlayer.new()
	_music_box_player.name = "MusicBoxPlayer"
	_music_box_player.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	_music_box_player.volume_db = BGM_SILENT_DB
	add_child(_music_box_player)

	# 5. Pooled real SFX + dedicated monophonic voice & footstep players (single-thread WebAssembly safe)
	for i in range(SFX_POOL_SIZE):
		var sp := AudioStreamPlayer.new()
		sp.name = "SfxVoice_%d" % i
		sp.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
		add_child(sp)
		_sfx_pool.append(sp)

	_voice_player = AudioStreamPlayer.new()
	_voice_player.name = "CreatureVoicePlayer"
	_voice_player.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	add_child(_voice_player)

	_step_player = AudioStreamPlayer.new()
	_step_player.name = "PawStepPlayer"
	_step_player.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	add_child(_step_player)

	# On Web builds, route all MP3 music/ambience/SFX & synth notes to the browser's native
	# hardware-threaded HTMLAudioElement & Web Audio API so single-threaded WASM frame dips
	# can NEVER freeze, stutter, or crackle the audio!
	if OS.has_feature("web"):
		_init_web_native_audio()

	# Defer initial BGM & Ambience start by 1 frame so TitleMenu._ready() sets _title_bgm_active first
	call_deferred("_start_initial_audio")


func _init_web_native_audio() -> void:
	if _is_headless or not OS.has_feature("web"):
		return
	JavaScriptBridge.eval(_WEB_AUDIO_BOOTSTRAP_JS, true)
	_use_web_native_audio = true


func _res_audio_to_web_rel(res_path: String) -> String:
	if res_path.is_empty():
		return ""
	if res_path.begins_with(AUDIO_ROOT):
		return "audio/" + res_path.trim_prefix(AUDIO_ROOT)
	return res_path


func _sync_web_native_audio(force: bool = false) -> void:
	if not _use_web_native_audio or _is_headless:
		return
	# 1. Resolve single active music channel (Music Box takes exclusive priority over BGM)
	var music_path: String = ""
	var music_db: float = BGM_SILENT_DB
	if not muted and music_volume > 0.001:
		if _music_box_active:
			var info: Dictionary = _jukebox_by_id.get(_music_box_track_id, {})
			music_path = str(info.get("path", AUDIO_ROOT + "loops/01_music_box_lullaby_loop.mp3"))
			music_db = MUSIC_BOX_BASE_DB + linear_to_db(clampf(music_volume, 0.001, 1.0))
		else:
			music_path = _get_active_bgm_path()
			music_db = BGM_BASE_DB + linear_to_db(clampf(music_volume, 0.001, 1.0))
			if _is_inside_nest() or _current_zone == "school_classroom":
				music_db -= BGM_INDOOR_DUCK_DB
	var music_rel: String = _res_audio_to_web_rel(music_path)
	var music_lin: float = 0.0 if (music_rel.is_empty() or music_db <= BGM_SILENT_DB + 0.1) else clampf(db_to_linear(music_db), 0.0, 1.0)
	if force or music_rel != _web_last_music_url or absf(music_lin - _web_last_music_vol) > 0.004:
		_web_last_music_url = music_rel
		_web_last_music_vol = music_lin
		JavaScriptBridge.eval("window.__popuhovoAudio&&window.__popuhovoAudio.setMusic(%s,%.4f);" % [JSON.stringify(music_rel), music_lin], true)

	# 2. Resolve optional ambience channel (stays completely unloaded when slider == 0 or on Title Screen)
	var amb_rel: String = ""
	var amb_lin: float = 0.0
	if not muted and not _title_bgm_active and ambience_volume > 0.001:
		var amb_db: float = AMB_BASE_DB + linear_to_db(clampf(ambience_volume, 0.001, 1.0))
		if _music_box_active or not _music_override_id.is_empty():
			amb_db -= 10.0
		amb_rel = _res_audio_to_web_rel(_get_active_amb_path())
		amb_lin = 0.0 if (amb_rel.is_empty() or amb_db <= BGM_SILENT_DB + 0.1) else clampf(db_to_linear(amb_db), 0.0, 1.0)
	if force or amb_rel != _web_last_amb_url or absf(amb_lin - _web_last_amb_vol) > 0.004:
		_web_last_amb_url = amb_rel
		_web_last_amb_vol = amb_lin
		JavaScriptBridge.eval("window.__popuhovoAudio&&window.__popuhovoAudio.setAmb(%s,%.4f);" % [JSON.stringify(amb_rel), amb_lin], true)


func _start_initial_audio() -> void:
	if _is_headless or _initial_audio_started:
		return
	if _use_web_native_audio:
		_initial_audio_started = true
		_sync_web_native_audio(true)
		return
	# On single-threaded Web exports without native bridge, wait until first user gesture
	if OS.has_feature("web") and not _web_audio_unlocked:
		return
	_initial_audio_started = true
	_sync_bgm_deck_target(false)
	if ambience_volume > 0.001 and not _title_bgm_active:
		_sync_amb_deck_target(false)


func _input(event: InputEvent) -> void:
	if _is_headless or _web_audio_unlocked:
		return
	if (event is InputEventMouseButton and (event as InputEventMouseButton).pressed) \
			or (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed) \
			or (event is InputEventKey and (event as InputEventKey).pressed):
		_web_audio_unlocked = true
		call_deferred("_ensure_audio_running_after_gesture")


func _ensure_audio_running_after_gesture() -> void:
	if _is_headless:
		return
	if _use_web_native_audio:
		if not _initial_audio_started:
			_initial_audio_started = true
		JavaScriptBridge.eval("window.__popuhovoAudio&&window.__popuhovoAudio.unlock();", true)
		_sync_web_native_audio(true)
		return
	if not _initial_audio_started:
		_start_initial_audio()
	if not muted:
		if not _music_box_active and _bgm_decks.size() > _bgm_active_deck:
			var cur_bgm := _bgm_decks[_bgm_active_deck]
			if cur_bgm != null and cur_bgm.stream != null and not cur_bgm.playing:
				cur_bgm.volume_db = BGM_SILENT_DB
				cur_bgm.play(0.0)
		if ambience_volume > 0.001 and not _title_bgm_active and _amb_decks.size() > _amb_active_deck:
			var cur_amb := _amb_decks[_amb_active_deck]
			if cur_amb != null and cur_amb.stream != null and not cur_amb.playing:
				cur_amb.volume_db = BGM_SILENT_DB
				cur_amb.play(0.0)


func _configure_stream_loop(stream: AudioStream, enable_loop: bool) -> void:
	if stream == null or not enable_loop:
		return
	if stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true
	elif stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	elif stream is AudioStreamWAV:
		(stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD


func _bgm_cache_get(path: String) -> AudioStream:
	if path.is_empty() or not _bgm_cache.has(path):
		return null
	var stream := _bgm_cache[path] as AudioStream
	if stream == null:
		_bgm_cache.erase(path)
		_bgm_cache_order.erase(path)
		return null
	_bgm_cache_order.erase(path)
	_bgm_cache_order.append(path)
	return stream


func _bgm_cache_put(path: String, stream: AudioStream) -> void:
	if path.is_empty() or stream == null:
		return
	_bgm_cache[path] = stream
	_bgm_cache_order.erase(path)
	_bgm_cache_order.append(path)
	while _bgm_cache_order.size() > BGM_CACHE_MAX:
		var oldest: String = _bgm_cache_order[0]
		_bgm_cache_order.remove_at(0)
		if oldest != path:
			_bgm_cache.erase(oldest)


func _amb_cache_get(path: String) -> AudioStream:
	if path.is_empty() or not _amb_cache.has(path):
		return null
	var stream := _amb_cache[path] as AudioStream
	if stream == null:
		_amb_cache.erase(path)
		_amb_cache_order.erase(path)
		return null
	_amb_cache_order.erase(path)
	_amb_cache_order.append(path)
	return stream


func _amb_cache_put(path: String, stream: AudioStream) -> void:
	if path.is_empty() or stream == null:
		return
	_amb_cache[path] = stream
	_amb_cache_order.erase(path)
	_amb_cache_order.append(path)
	while _amb_cache_order.size() > AMB_CACHE_MAX:
		var oldest: String = _amb_cache_order[0]
		_amb_cache_order.remove_at(0)
		if oldest != path:
			_amb_cache.erase(oldest)


func _load_stream_safe(path: String, enable_loop: bool = false, cache_it: bool = false) -> AudioStream:
	if path.is_empty():
		return null
	if cache_it and _sfx_cache.has(path):
		return _sfx_cache[path] as AudioStream
	var stream: AudioStream = null
	if ResourceLoader.exists(path):
		var res: Resource = load(path)
		if res is AudioStream:
			stream = res as AudioStream
	elif FileAccess.file_exists(path):
		if path.ends_with(".mp3"):
			stream = AudioStreamMP3.load_from_file(path)
		elif path.ends_with(".ogg"):
			stream = AudioStreamOggVorbis.load_from_file(path)
		elif path.ends_with(".wav"):
			stream = AudioStreamWAV.load_from_file(path)
	if stream == null:
		return null
	_configure_stream_loop(stream, enable_loop)
	if cache_it:
		_sfx_cache[path] = stream
	return stream


func _on_time_updated(_h: float, phase: String, is_night: bool) -> void:
	_target_night = is_night
	_current_phase = phase


func _on_festival_changed(active: bool) -> void:
	_festival_bgm_active = active or FluffSystem.is_any_festival_active()


func _on_nest_guest_invited(_species_id: String) -> void:
	play_nest_guest_bell()


func _on_personal_story_updated(_arc_id: String, stage: int) -> void:
	if stage >= 1:
		play_story_chime()


func _is_event_sfx_suppressed() -> bool:
	return _is_headless or _title_bgm_active or _clock < _suppress_event_sfx_until


func suppress_event_sfx(duration_sec: float = 0.35) -> void:
	_suppress_event_sfx_until = maxf(_suppress_event_sfx_until, _clock + maxf(0.05, duration_sec))
	_last_rainbow_buttons = FluffSystem.rainbow_buttons


func _on_rainbow_buttons_changed(amount: int) -> void:
	var prev: int = _last_rainbow_buttons
	_last_rainbow_buttons = amount
	if prev >= 0 and amount > prev and not _is_event_sfx_suppressed():
		play_rainbow_coin()


func _is_inside_nest() -> bool:
	return _indoor_bgm or _current_zone == "nest" or _current_zone == "interior"


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_mute"):
		toggle_mute()


func toggle_mute() -> void:
	muted = not muted
	_sync_sfx_volume()
	if _use_web_native_audio:
		_sync_web_native_audio(true)
	var key := "TOAST_MUTED" if muted else "TOAST_UNMUTED"
	EventBus.toast_message.emit(DataRegistry.loc(key))


func set_music_volume(v: float) -> void:
	music_volume = clampf(v, 0.0, 1.0)
	if _use_web_native_audio:
		_sync_web_native_audio(true)


func set_ambience_volume(v: float) -> void:
	ambience_volume = clampf(v, 0.0, 1.0)
	if _use_web_native_audio:
		_sync_web_native_audio(true)


func set_sfx_volume(v: float) -> void:
	sfx_volume = clampf(v, 0.0, 1.0)
	_sync_sfx_volume()


func set_title_screen_active(active: bool) -> void:
	_title_bgm_active = active


func set_music_override(track_id: String) -> void:
	_music_override_id = track_id


func set_ambience_override(amb_key: String) -> void:
	if amb_key.is_empty():
		_amb_override_key = ""
	elif AMBIENT_LOOP_PATHS.has(amb_key):
		_amb_override_key = amb_key


func clear_ambience_override() -> void:
	_amb_override_key = ""


func set_zone(zone_id: String) -> void:
	var target := zone_id if VALID_ZONES.has(zone_id) else "village"
	if _current_zone == target:
		return
	if not _music_box_pin_world:
		stop_music_box(false)
	_amb_override_key = ""
	_current_zone = target


func get_current_zone() -> String:
	return _current_zone


func export_state() -> Dictionary:
	return {
		"muted": muted,
		"music_volume": music_volume,
		"ambience_volume": ambience_volume,
		"sfx_volume": sfx_volume,
		"audio_mix_v2": true,
	}


func import_state(data: Dictionary) -> void:
	if data.has("muted"):
		muted = bool(data.get("muted", false))
	if data.has("music_volume"):
		set_music_volume(float(data.get("music_volume", 0.85)))
	if bool(data.get("audio_mix_v2", false)) and data.has("ambience_volume"):
		set_ambience_volume(float(data.get("ambience_volume", 0.0)))
	else:
		set_ambience_volume(0.0)
	if data.has("sfx_volume"):
		set_sfx_volume(float(data.get("sfx_volume", 0.90)))
	_sync_sfx_volume()


func _sync_sfx_volume() -> void:
	if _player == null:
		return
	if muted or sfx_volume <= 0.001:
		_player.volume_db = BGM_SILENT_DB
	else:
		_player.volume_db = SYNTH_BASE_DB + linear_to_db(clampf(sfx_volume, 0.001, 1.0))


# ==============================================================================
# BGM & BIOME AMBIENCE SELECTION
# ==============================================================================

func _get_active_bgm_path() -> String:
	if not _music_override_id.is_empty():
		if SPECIAL_BGM_PATHS.has(_music_override_id):
			return str(SPECIAL_BGM_PATHS[_music_override_id])
		if _jukebox_by_id.has(_music_override_id):
			return str(_jukebox_by_id[_music_override_id]["path"])

	if _title_bgm_active:
		return AUDIO_ROOT + "songs/02_main_theme_tin_nya.mp3"

	var inside_nest: bool = _is_inside_nest()
	var is_rain: bool = (_current_weather == "mushroom_rain" or TimeSystem.weather_id == "mushroom_rain")

	if _current_zone == "school_classroom":
		return AUDIO_ROOT + "songs/16_popushkola_school.mp3"
	if _current_zone == "rose_kingdom":
		return AUDIO_ROOT + "songs/23_starry_flight_tin_ni_nya.mp3"
	if _current_zone == "hot_springs":
		return AUDIO_ROOT + "songs/15_hot_springs_bathhouse.mp3"
	if _current_zone == "spirit_wigwam":
		return AUDIO_ROOT + "songs/32_swamp_master_theme.mp3"
	if _current_zone == "museum":
		return AUDIO_ROOT + "songs/18_puheltar_altar_chant.mp3"
	if inside_nest:
		if is_rain:
			return AUDIO_ROOT + "songs/05_rainy_window_nine_muh.mp3"
		if _target_night:
			return AUDIO_ROOT + "songs/01_lullaby_muh_pupu.mp3"
		if _current_nest_id == "kindergarten" or _current_nest_variant == "kindergarten" or _current_nest_variant == "kindergarten_twin":
			return AUDIO_ROOT + "songs/30_gnezdyuh_hit_min_puh.mp3"
		if _current_nest_id == "herbalist" or _current_nest_variant == "herbalist" or _current_nest_variant == "mushroom_healer":
			return AUDIO_ROOT + "songs/29_healer_fire_glade.mp3"
		if _current_nest_id == "stump_bakery" or _current_nest_variant == "stump_bakery":
			return AUDIO_ROOT + "songs/28_salon_sweet_berry.mp3"
		return AUDIO_ROOT + "songs/04_cozy_home_muh_nya.mp3"

	match _current_zone:
		"crystal_shore", "sea_grotto":
			return AUDIO_ROOT + "songs/13_crystal_shore_min_tin.mp3"
		"bramble_thicket":
			return AUDIO_ROOT + "songs/20_trepuh_bramble_lane.mp3"
		"magic_marshes":
			if _target_night or _current_phase == "evening":
				return AUDIO_ROOT + "songs/32_swamp_master_theme.mp3"
			return AUDIO_ROOT + "songs/11_magic_swamps_puh_muh.mp3"
		"snow_peaks":
			return AUDIO_ROOT + "songs/12_snowy_peaks_snezhinka.mp3"
		"dragon_castle":
			return AUDIO_ROOT + "songs/17_midnight_watch_patrol.mp3"
		"underground_dungeon", "endless_burrows":
			return AUDIO_ROOT + "songs/19_underground_novy_muh.mp3"
		"human_edge":
			return AUDIO_ROOT + "songs/06_magic_forest_tin_ninya.mp3"

	# Village outdoors (keep village BGM uninterrupted when briefly toggling [F] flight;
	# sky_flight stays available in Jukebox & via explicit set_music_override("sky_flight"))
	if _festival_bgm_active:
		if TimeSystem.season_id == "winter":
			return AUDIO_ROOT + "songs/25_new_year_horovod_puh_tin.mp3"
		return AUDIO_ROOT + "songs/14_berry_festival_puhsteval.mp3"
	if is_rain:
		return AUDIO_ROOT + "songs/05_rainy_window_nine_muh.mp3"
	if _target_night:
		if TimeSystem.season_id == "winter":
			return AUDIO_ROOT + "loops/06_snowy_winter_night_loop.mp3"
		return AUDIO_ROOT + "songs/08_starry_dream_tin_pupu.mp3"
	if _current_phase == "morning":
		return AUDIO_ROOT + "songs/10_morning_wakeup_ninya_tin.mp3"
	return AUDIO_ROOT + "songs/03_sunny_meadow_puh.mp3"


func _get_active_amb_path() -> String:
	if not _amb_override_key.is_empty() and AMBIENT_LOOP_PATHS.has(_amb_override_key):
		return str(AMBIENT_LOOP_PATHS[_amb_override_key])
	if _title_bgm_active:
		return AMBIENT_LOOP_PATHS["village_day"]
	var inside_nest: bool = _is_inside_nest()
	var is_rain: bool = (_current_weather == "mushroom_rain" or TimeSystem.weather_id == "mushroom_rain")
	if inside_nest:
		if is_rain:
			return AMBIENT_LOOP_PATHS["nightstand_rain_roof"]
		if TimeSystem.season_id == "winter":
			return AMBIENT_LOOP_PATHS["winter_blizzard_window"]
		if _target_night and (TimeSystem.season_id == "summer" or TimeSystem.season_id == "spring"):
			return AMBIENT_LOOP_PATHS["nightstand_forest_crickets"]
		if _current_phase == "evening" or _target_night or _current_nest_id == "stump_bakery" or _current_nest_id == "herbalist":
			return AMBIENT_LOOP_PATHS["nightstand_fireplace"]
		return AMBIENT_LOOP_PATHS["nest_hearth"]
	if _current_zone == "school_classroom" or _current_zone == "museum":
		return AMBIENT_LOOP_PATHS["nest_hearth"]
	if _current_zone == "hot_springs":
		return AMBIENT_LOOP_PATHS["hot_spring"]
	if _current_zone == "spirit_wigwam":
		return AMBIENT_LOOP_PATHS["spirit_wigwam"]
	if _current_zone == "rose_kingdom":
		return AMBIENT_LOOP_PATHS["rose_kingdom"]
	if _current_zone == "dragon_castle":
		return AMBIENT_LOOP_PATHS["dragon_castle"]
	match _current_zone:
		"magic_marshes":
			return AMBIENT_LOOP_PATHS["magic_marshes"]
		"crystal_shore", "sea_grotto":
			return AMBIENT_LOOP_PATHS["crystal_shore"]
		"human_edge":
			return AMBIENT_LOOP_PATHS["human_edge"]
		"underground_dungeon", "endless_burrows":
			return AMBIENT_LOOP_PATHS["underground_dungeon"]
		"bramble_thicket":
			return AMBIENT_LOOP_PATHS["bramble_thicket"]
		"snow_peaks":
			return AMBIENT_LOOP_PATHS["snow_peaks"]
	if is_rain:
		return AMBIENT_LOOP_PATHS["rain_cozy"]
	if _target_night:
		if TimeSystem.season_id == "winter":
			return AMBIENT_LOOP_PATHS["winter_night"]
		return AMBIENT_LOOP_PATHS["village_night"]
	return AMBIENT_LOOP_PATHS["village_day"]


func _activate_bgm_stream(want_path: String, stream: AudioStream, immediate: bool) -> void:
	if _bgm_decks.size() < 2 or stream == null:
		return
	if want_path == _bgm_deck_paths[_bgm_active_deck]:
		var cur_p := _bgm_decks[_bgm_active_deck]
		if not _music_box_active and cur_p.stream != null and not cur_p.playing:
			cur_p.play()
		return
	# Swap onto inactive deck; _process() fades out the old song to silence FIRST so two melodies never overlap!
	var next_deck: int = 1 - _bgm_active_deck
	var deck_p: AudioStreamPlayer = _bgm_decks[next_deck]
	var cur_p: AudioStreamPlayer = _bgm_decks[_bgm_active_deck]
	if immediate:
		if cur_p != null and cur_p.playing:
			cur_p.stop()
			cur_p.volume_db = BGM_SILENT_DB
		deck_p.stop()
		deck_p.stream = stream
		deck_p.volume_db = (BGM_BASE_DB + linear_to_db(clampf(music_volume, 0.001, 1.0))) if (not muted and not _music_box_active) else BGM_SILENT_DB
		if not _music_box_active:
			deck_p.play(0.0)
	else:
		deck_p.stop()
		deck_p.stream = stream
		deck_p.volume_db = BGM_SILENT_DB
	_bgm_deck_paths[next_deck] = want_path
	_bgm_active_deck = next_deck


func _poll_pending_bgm() -> void:
	if _pending_bgm_path.is_empty():
		return
	var path: String = _pending_bgm_path
	var status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(path)
	if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		return
	var immediate: bool = _pending_bgm_immediate
	_pending_bgm_path = ""
	_pending_bgm_immediate = false
	var stream: AudioStream = null
	if status == ResourceLoader.THREAD_LOAD_LOADED:
		var res: Resource = ResourceLoader.load_threaded_get(path)
		if res is AudioStream:
			stream = res as AudioStream
			_configure_stream_loop(stream, true)
	if stream == null:
		# Graceful fallback for THREAD_LOAD_FAILED / THREAD_LOAD_INVALID_RESOURCE or single-threaded Web edge cases
		stream = _load_stream_safe(path, true, false)
	if stream == null:
		_bgm_failed_paths[path] = true
		return
	_bgm_cache_put(path, stream)
	if path == _get_active_bgm_path():
		_activate_bgm_stream(path, stream, immediate)


func _poll_pending_music_box() -> void:
	if _pending_box_path.is_empty():
		return
	if not _music_box_active or _music_box_player == null:
		_pending_box_path = ""
		return
	var path: String = _pending_box_path
	var status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(path)
	if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		return
	_pending_box_path = ""
	var stream: AudioStream = null
	if status == ResourceLoader.THREAD_LOAD_LOADED:
		var res: Resource = ResourceLoader.load_threaded_get(path)
		if res is AudioStream:
			stream = res as AudioStream
			_configure_stream_loop(stream, true)
	if stream == null:
		stream = _load_stream_safe(path, true, false)
	if stream == null:
		return
	_bgm_cache_put(path, stream)
	_music_box_player.stop()
	_music_box_player.stream = stream
	_music_box_player.volume_db = BGM_SILENT_DB


func _sync_bgm_deck_target(immediate: bool = false) -> void:
	if _bgm_decks.size() < 2:
		return
	var want_path: String = _get_active_bgm_path()
	if want_path.is_empty() or _bgm_failed_paths.has(want_path):
		return
	if want_path == _bgm_deck_paths[_bgm_active_deck]:
		_pending_bgm_path = ""
		_pending_bgm_immediate = false
		return
	# 1. Fast-path: 0ms hit from LRU BGM cache
	var cached: AudioStream = _bgm_cache_get(want_path)
	if cached != null:
		_pending_bgm_path = ""
		_pending_bgm_immediate = false
		_activate_bgm_stream(want_path, cached, immediate)
		return
	# 2. Immediate load (e.g. startup)
	if immediate:
		var stream: AudioStream = null
		if want_path == _pending_bgm_path and ResourceLoader.load_threaded_get_status(want_path) == ResourceLoader.THREAD_LOAD_LOADED:
			var res: Resource = ResourceLoader.load_threaded_get(want_path)
			if res is AudioStream:
				stream = res as AudioStream
				_configure_stream_loop(stream, true)
		_pending_bgm_path = ""
		_pending_bgm_immediate = false
		if stream == null:
			stream = _load_stream_safe(want_path, true, false)
		if stream == null:
			_bgm_failed_paths[want_path] = true
			return
		_bgm_cache_put(want_path, stream)
		_activate_bgm_stream(want_path, stream, true)
		return
	# 3. Non-blocking threaded request (polled in _process)
	if want_path != _pending_bgm_path:
		if ResourceLoader.exists(want_path):
			var err: Error = ResourceLoader.load_threaded_request(want_path, "AudioStream")
			if err == OK:
				_pending_bgm_path = want_path
				_pending_bgm_immediate = false
				return
		# Fallback if resource is external-only or threaded request rejected
		_pending_bgm_path = ""
		_pending_bgm_immediate = false
		var fallback_stream: AudioStream = _load_stream_safe(want_path, true, false)
		if fallback_stream == null:
			_bgm_failed_paths[want_path] = true
			return
		_bgm_cache_put(want_path, fallback_stream)
		_activate_bgm_stream(want_path, fallback_stream, false)


func _sync_amb_deck_target(immediate: bool = false) -> void:
	if _amb_decks.size() < 2:
		return
	var want_path: String = _get_active_amb_path()
	if want_path == _amb_deck_paths[_amb_active_deck]:
		return
	var next_deck: int = 1 - _amb_active_deck
	var deck_p: AudioStreamPlayer = _amb_decks[next_deck]
	var stream: AudioStream = _amb_cache_get(want_path)
	if stream == null:
		stream = _load_stream_safe(want_path, true, false)
		if stream == null:
			return
		_amb_cache_put(want_path, stream)
	var cur_amb: AudioStreamPlayer = _amb_decks[_amb_active_deck]
	if immediate:
		if cur_amb != null and cur_amb.playing:
			cur_amb.stop()
			cur_amb.volume_db = BGM_SILENT_DB
		deck_p.stop()
		deck_p.stream = stream
		deck_p.volume_db = (AMB_BASE_DB + linear_to_db(clampf(ambience_volume, 0.001, 1.0))) if not muted else BGM_SILENT_DB
		deck_p.play(0.0)
	else:
		deck_p.stop()
		deck_p.stream = stream
		deck_p.volume_db = BGM_SILENT_DB
	_amb_deck_paths[next_deck] = want_path
	_amb_active_deck = next_deck


# ==============================================================================
# 24-TRACK MUSIC BOX / JUKEBOX API
# ==============================================================================

func get_jukebox_tracks() -> Array[Dictionary]:
	return JUKEBOX_TRACKS


func get_jukebox_track_by_id(track_id: String) -> Dictionary:
	return _jukebox_by_id.get(track_id, {})


func is_music_box_playing() -> bool:
	return _music_box_active


func get_music_box_track_id() -> String:
	return _music_box_track_id


func get_music_box_track_info() -> Dictionary:
	if _music_box_track_id.is_empty():
		return {}
	return _jukebox_by_id.get(_music_box_track_id, {})


func start_music_box(track_id: String = "tin_nyan", pin_across_world: bool = false) -> void:
	var tid: String = track_id if _jukebox_by_id.has(track_id) else "tin_nyan"
	var info: Dictionary = _jukebox_by_id.get(tid, {})
	var track_path: String = str(info.get("path", AUDIO_ROOT + "loops/01_music_box_lullaby_loop.mp3"))
	_music_box_active = true
	_music_box_track_id = tid
	_music_box_pin_world = pin_across_world
	if not _is_headless:
		# Real recorded clockwork wind-up key (graceful synth fallback only if missing)
		if not _play_sfx_clip("sfx_music_box_windup", -2.5, 1.0, 0.03, 0.30):
			_push_tone(620.0, 520.0, 0.030, 0.075, "tri", 0.0)
			_push_tone(1174.66, 1176.0, 0.22, 0.085, "sine", 0.07)
		if _use_web_native_audio:
			_sync_web_native_audio(true)
		elif _music_box_player != null:
			var cached: AudioStream = _bgm_cache_get(track_path)
			if cached != null:
				_pending_box_path = ""
				_music_box_player.stop()
				_music_box_player.stream = cached
				_music_box_player.volume_db = BGM_SILENT_DB
			else:
				_music_box_player.stop()
				_music_box_player.stream = null
				var queued := false
				if ResourceLoader.exists(track_path):
					if ResourceLoader.load_threaded_request(track_path, "AudioStream") == OK:
						_pending_box_path = track_path
						queued = true
				if not queued:
					_pending_box_path = ""
					var stream: AudioStream = _load_stream_safe(track_path, true, false)
					if stream != null:
						_bgm_cache_put(track_path, stream)
						_music_box_player.stream = stream
						_music_box_player.volume_db = BGM_SILENT_DB
	EventBus.music_box_state_changed.emit(true, tid, str(info.get("title", tid)))


func stop_music_box(play_click: bool = false) -> void:
	_pending_box_path = ""
	if not _music_box_active:
		return
	_music_box_active = false
	_music_box_track_id = ""
	_music_box_pin_world = false
	if play_click and not _is_headless:
		play_ui_click()
	EventBus.music_box_state_changed.emit(false, "", "")


func toggle_music_box(track_id: String = "tin_nyan", pin_across_world: bool = false) -> bool:
	if _music_box_active and (_music_box_track_id == track_id or track_id.is_empty()):
		stop_music_box(true)
		return false
	start_music_box(track_id, pin_across_world)
	return true


func next_music_box_track() -> void:
	var idx: int = _find_jukebox_index(_music_box_track_id)
	var next_idx: int = (idx + 1) % JUKEBOX_TRACKS.size()
	start_music_box(str(JUKEBOX_TRACKS[next_idx]["id"]), true)


func prev_music_box_track() -> void:
	var idx: int = _find_jukebox_index(_music_box_track_id)
	var prev_idx: int = posmod(idx - 1, JUKEBOX_TRACKS.size())
	start_music_box(str(JUKEBOX_TRACKS[prev_idx]["id"]), true)


func _find_jukebox_index(track_id: String) -> int:
	for i in range(JUKEBOX_TRACKS.size()):
		if str(JUKEBOX_TRACKS[i]["id"]) == track_id:
			return i
	return 0


# ==============================================================================
# PROCESS LOOP (CROSSFADES + PROCEDURAL INSTRUMENT SYNTH)
# ==============================================================================

func _process(delta: float) -> void:
	_clock += delta
	if _guest_bell_cd > 0.0:
		_guest_bell_cd = maxf(0.0, _guest_bell_cd - delta)
	if _story_chime_cd > 0.0:
		_story_chime_cd = maxf(0.0, _story_chime_cd - delta)

	if _is_headless or not _initial_audio_started:
		return

	if _use_web_native_audio:
		_sync_web_native_audio(false)
		return

	# 1. Dual-deck BGM sequential fade-out -> fade-in (NEVER overlap two melodies at once!)
	_poll_pending_bgm()
	_sync_bgm_deck_target(false)
	var active_bgm_db := BGM_SILENT_DB
	if not _music_box_active and not muted and music_volume > 0.001:
		active_bgm_db = BGM_BASE_DB + linear_to_db(clampf(music_volume, 0.001, 1.0))
		if _is_inside_nest() or _current_zone == "school_classroom":
			active_bgm_db -= BGM_INDOOR_DUCK_DB
	var other_bgm_still_playing := false
	if _music_box_player != null and _music_box_player.playing and not _music_box_active:
		other_bgm_still_playing = true
	for i in range(_bgm_decks.size()):
		var p := _bgm_decks[i]
		if p == null:
			continue
		var is_target_deck: bool = (not _music_box_active and i == _bgm_active_deck)
		if not is_target_deck:
			if p.playing:
				p.volume_db = move_toward(p.volume_db, BGM_SILENT_DB, delta * 145.0)
				if p.volume_db <= BGM_SILENT_DB + 0.5:
					p.stop()
					p.volume_db = BGM_SILENT_DB
				else:
					other_bgm_still_playing = true
	for i in range(_bgm_decks.size()):
		var p := _bgm_decks[i]
		if p == null or _music_box_active or i != _bgm_active_deck:
			continue
		if active_bgm_db <= BGM_SILENT_DB + 0.1:
			p.volume_db = move_toward(p.volume_db, BGM_SILENT_DB, delta * 145.0)
			if p.volume_db <= BGM_SILENT_DB + 0.5 and p.playing:
				p.stop()
		elif not other_bgm_still_playing:
			if p.stream != null and not p.playing:
				p.volume_db = BGM_SILENT_DB
				p.play(0.0)
			if p.playing:
				p.volume_db = move_toward(p.volume_db, active_bgm_db, delta * 85.0)

	# 2. Dual-deck biome ambience sequential fade-out -> fade-in (disabled on Title Screen & when slider == 0 to avoid crackling overlay over music!)
	var active_amb_db := BGM_SILENT_DB
	if not muted and not _title_bgm_active and ambience_volume > 0.001:
		_sync_amb_deck_target(false)
		active_amb_db = AMB_BASE_DB + linear_to_db(clampf(ambience_volume, 0.001, 1.0))
		if _music_box_active:
			active_amb_db -= 10.0
		elif not _music_override_id.is_empty():
			active_amb_db -= 10.0
	var other_amb_playing := false
	for i in range(_amb_decks.size()):
		var ap := _amb_decks[i]
		if ap == null or i == _amb_active_deck:
			continue
		if ap.playing:
			ap.volume_db = move_toward(ap.volume_db, BGM_SILENT_DB, delta * 120.0)
			if ap.volume_db <= BGM_SILENT_DB + 0.5:
				ap.stop()
				ap.volume_db = BGM_SILENT_DB
			else:
				other_amb_playing = true
	if _amb_active_deck < _amb_decks.size():
		var cur_ap := _amb_decks[_amb_active_deck]
		if cur_ap != null:
			if active_amb_db <= BGM_SILENT_DB + 0.1:
				if cur_ap.playing:
					cur_ap.volume_db = move_toward(cur_ap.volume_db, BGM_SILENT_DB, delta * 145.0)
					if cur_ap.volume_db <= BGM_SILENT_DB + 0.5:
						cur_ap.stop()
						cur_ap.volume_db = BGM_SILENT_DB
			elif not other_amb_playing:
				if cur_ap.stream != null and not cur_ap.playing:
					cur_ap.volume_db = BGM_SILENT_DB
					cur_ap.play(0.0)
				if cur_ap.playing:
					cur_ap.volume_db = move_toward(cur_ap.volume_db, active_amb_db, delta * 60.0)

	# 3. Dedicated Music Box / Jukebox fade (waits for BGM deck to silence so melodies never clash!)
	_poll_pending_music_box()
	if _music_box_player != null:
		if _music_box_active:
			var any_bgm_playing := false
			for bp in _bgm_decks:
				if bp != null and bp.playing:
					any_bgm_playing = true
					break
			var mb_target_db := BGM_SILENT_DB
			if not muted and music_volume > 0.001:
				mb_target_db = MUSIC_BOX_BASE_DB + linear_to_db(clampf(music_volume, 0.001, 1.0))
			if not any_bgm_playing:
				if _music_box_player.stream != null and not _music_box_player.playing:
					_music_box_player.volume_db = BGM_SILENT_DB
					_music_box_player.play(0.0)
				if _music_box_player.playing:
					_music_box_player.volume_db = move_toward(_music_box_player.volume_db, mb_target_db, delta * 95.0)
		elif _music_box_player.playing:
			_music_box_player.volume_db = move_toward(_music_box_player.volume_db, BGM_SILENT_DB, delta * 145.0)
			if _music_box_player.volume_db <= BGM_SILENT_DB + 0.5:
				_music_box_player.stop()
				_music_box_player.volume_db = BGM_SILENT_DB

	_process_sfx_synth(delta)


func _process_sfx_synth(delta: float = 0.016) -> void:
	if _player == null:
		return
	if _voices.is_empty():
		if _player.playing:
			_synth_idle_timer += delta
			if _synth_idle_timer >= 0.25:
				_player.stop()
				_playback = null
				_synth_idle_timer = 0.0
				return
		else:
			_playback = null
			return
	else:
		_synth_idle_timer = 0.0
		if not _player.playing:
			_player.play()
			_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback

	if _playback == null and _player.playing:
		_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback
	if _playback == null:
		return
	var frames_avail := _playback.get_frames_available()
	if frames_avail <= 0:
		return

	var dt := 1.0 / MIX_RATE
	var sfx_off := muted or sfx_volume <= 0.001
	for _i in range(frames_avail):
		var sample := 0.0
		if not sfx_off and not _voices.is_empty():
			for v_idx in range(_voices.size() - 1, -1, -1):
				var v: Dictionary = _voices[v_idx]
				var dly: float = float(v.get("delay", 0.0))
				if dly > 0.0:
					v["delay"] = dly - dt
					continue
				var t: float = float(v["t"])
				var dur: float = float(v["dur"])
				if t >= dur:
					_voices.remove_at(v_idx)
					continue
				var progress := t / dur
				var freq: float = lerpf(float(v["f0"]), float(v["f1"]), progress)
				var env := sin(minf(progress * 6.0, 1.0) * PI * 0.5) * pow(1.0 - progress, 1.6)
				var phase: float = float(v["phase"]) + freq * dt
				v["phase"] = fmod(phase, 1.0)
				v["t"] = t + dt
				var wave := sin(phase * TAU)
				var shape := str(v.get("shape", "sine"))
				if shape == "tri":
					wave = 4.0 * absf(phase - 0.5) - 1.0
				elif shape == "rasp":
					wave = sin(phase * TAU) * 0.6 + (4.0 * absf(fmod(phase * 2.1, 1.0) - 0.5) - 1.0) * 0.4
				sample += wave * env * float(v["gain"])
		sample = clampf(sample, -0.75, 0.75)
		_playback.push_frame(Vector2(sample, sample))


# ==============================================================================
# POOLED ONE-SHOT REAL SUNO SFX & CREATURE VOICES
# ==============================================================================

func _play_sfx_clip(clip_key: String, vol_offset_db: float = 0.0, pitch_base: float = 1.0, pitch_jitter: float = 0.05, cooldown_s: float = 0.05) -> bool:
	if _is_headless or muted or sfx_volume <= 0.001 or _sfx_pool.is_empty():
		return false
	if not _use_web_native_audio and OS.has_feature("web") and not _web_audio_unlocked:
		return false
	if not SFX_CLIPS.has(clip_key):
		return false
	var last_t: float = float(_sfx_cooldowns.get(clip_key, -99.0))
	if cooldown_s > 0.0 and (_clock - last_t) < cooldown_s:
		return true
	_sfx_cooldowns[clip_key] = _clock

	var variants: Array = SFX_CLIPS[clip_key]
	if variants.is_empty():
		return false
	var prev_idx: int = int(_sfx_last_variant.get(clip_key, -1))
	var pick_idx: int = 0
	if variants.size() > 1:
		pick_idx = (prev_idx + 1) % variants.size() if (randf() < 0.75 or prev_idx >= 0) else (randi() % variants.size())
	_sfx_last_variant[clip_key] = pick_idx

	var path: String = str(variants[pick_idx])
	var target_db: float = SFX_BASE_DB + vol_offset_db + linear_to_db(clampf(sfx_volume, 0.001, 1.0))
	var target_pitch: float = clampf(pitch_base + randf_range(-pitch_jitter, pitch_jitter), 0.70, 1.45)

	if _use_web_native_audio:
		var rel: String = _res_audio_to_web_rel(path)
		var slot: String = "voice" if clip_key.begins_with("voice_") else ("step" if clip_key.begins_with("foley_step_") else "sfx")
		var lin_vol: float = clampf(db_to_linear(target_db), 0.0, 1.0)
		JavaScriptBridge.eval("window.__popuhovoAudio&&window.__popuhovoAudio.playSfx(%s,%.4f,%.3f,%s);" % [JSON.stringify(rel), lin_vol, target_pitch, JSON.stringify(slot)], true)
		return true

	var stream: AudioStream = _load_stream_safe(path, false, true)
	if stream == null:
		return false

	# Route voices and paw steps to dedicated monophonic players; cap concurrent generic SFX to 2 for clean WASM mixing
	var p: AudioStreamPlayer = null
	if clip_key.begins_with("voice_") and _voice_player != null:
		p = _voice_player
	elif clip_key.begins_with("foley_step_") and _step_player != null:
		p = _step_player
	else:
		var playing_cnt: int = 0
		for cand in _sfx_pool:
			if cand.playing:
				playing_cnt += 1
		if playing_cnt < 2:
			for cand in _sfx_pool:
				if not cand.playing:
					p = cand
					break
		if p == null:
			p = _sfx_pool[_sfx_pool_idx % _sfx_pool.size()]
			_sfx_pool_idx += 1

	p.stop()
	p.stream = stream
	p.volume_db = target_db
	p.pitch_scale = target_pitch
	p.play(0.0)
	return true


func _push_tone(f0: float, f1: float, dur: float, gain: float = 0.22, shape: String = "sine", delay: float = 0.0) -> void:
	if _is_headless or muted or sfx_volume <= 0.001:
		return
	if _use_web_native_audio:
		var lin_gain: float = clampf(gain * db_to_linear(SYNTH_BASE_DB) * clampf(sfx_volume, 0.0, 1.0) * 2.2, 0.0, 0.55)
		JavaScriptBridge.eval("window.__popuhovoAudio&&window.__popuhovoAudio.playTone(%.2f,%.2f,%.3f,%.4f,%s,%.3f);" % [f0, f1, dur, lin_gain, JSON.stringify(shape), delay], true)
		return
	if OS.has_feature("web") and not _web_audio_unlocked:
		return
	_synth_idle_timer = 0.0
	if _player != null and not _player.playing:
		_player.play()
		_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback
	_voices.append({
		"f0": f0,
		"f1": f1,
		"dur": dur,
		"gain": gain,
		"shape": shape,
		"t": 0.0,
		"phase": 0.0,
		"delay": delay,
	})


# ==============================================================================
# CREATURE VOICES & GAMEPLAY SFX API
# ==============================================================================

func play_chirp(species_id: String) -> void:
	var sp := species_id.to_lower()
	if sp.contains("trepuh"):
		if _play_sfx_clip("voice_trepuh", -1.0, 1.0, 0.06, 0.10):
			return
	elif sp in ["royal_popuh", "player_gold", "player_baby"]:
		var pitch := 1.03 if sp == "player_baby" else 0.98
		if _play_sfx_clip("voice_royal_ugolek", -1.2, pitch, 0.05, 0.10):
			return
	elif sp == "mint_popuh":
		if _play_sfx_clip("voice_mint_shy", -1.2, 1.0, 0.05, 0.10):
			return
	elif sp == "suetun":
		if _play_sfx_clip("voice_suetun_news", -1.2, 1.02, 0.05, 0.10):
			return
	elif sp == "frost_elder":
		if _play_sfx_clip("voice_frost_elder", -1.2, 0.98, 0.04, 0.12):
			return
	elif sp in ["eclipse_popuh", "agent_puhpuher"]:
		var pitch := 0.96 if sp == "eclipse_popuh" else 1.02
		if _play_sfx_clip("voice_detective_eclipse", -1.2, pitch, 0.05, 0.10):
			return
	elif sp.contains("baby") or sp.contains("nursery"):
		if _play_sfx_clip("voice_baby_peep", -1.2, 1.04, 0.06, 0.10):
			return
	elif sp in ["snezhik", "super_snezh", "aurora_snezhik", "pine_snezhik"]:
		if _play_sfx_clip("voice_snezhinka", -1.5, 1.04, 0.05, 0.10):
			return
	elif sp in ["veseluh", "krasotun", "honey_popuh"]:
		if _play_sfx_clip("voice_giggle", -1.5, 1.02, 0.06, 0.10):
			return
	elif sp in ["vnimun", "mnemo_popuh", "lunar_popuh", "star_snezhik"]:
		var pitch := 0.96 if sp == "star_snezhik" else 1.0
		if _play_sfx_clip("voice_curious", -1.5, pitch, 0.05, 0.10):
			return
	elif sp in ["gnezdyuh"]:
		if _play_sfx_clip("voice_purr", -1.5, 0.94, 0.04, 0.12):
			return
	else:
		_chirp_rr = (_chirp_rr + 1) % 3
		var key := "voice_happy" if _chirp_rr == 0 else ("voice_greet" if _chirp_rr == 1 else "voice_curious")
		var pitch := 1.06 if sp in ["strawberry_popuh", "rain_popuh", "sea_popuh"] else (0.94 if sp in ["blueberry_popuh", "midnight_popuh"] else 1.0)
		if _play_sfx_clip(key, -1.5, pitch, 0.05, 0.10):
			return
	# Fallback tone if headless or missing
	_push_tone(640.0, 880.0, 0.11, 0.18, "sine")


func play_nose_boop() -> void:
	if not _play_sfx_clip("voice_nose_boop", -1.2, 1.02, 0.06, 0.12):
		play_chirp("player_baby")


func play_petting_purr() -> void:
	if not _play_sfx_clip("voice_petting_purr", -1.5, 1.0, 0.04, 0.25):
		play_purr()


func play_call_reply() -> void:
	if not _play_sfx_clip("voice_call_reply", -1.2, 1.02, 0.05, 0.18):
		play_chirp("player_baby")


func play_sleepy_snuffle() -> void:
	if not _play_sfx_clip("voice_sleepy_snuffle", -2.0, 1.0, 0.04, 0.35):
		play_purr()


func play_postcard_delight() -> void:
	if not _play_sfx_clip("voice_postcard_delight", -1.2, 1.02, 0.05, 0.25):
		play_celebrate_chord()


func play_baby_peep() -> void:
	if not _play_sfx_clip("voice_baby_peep", -1.2, 1.04, 0.06, 0.14):
		play_chirp("player_baby")


func play_lilac_duet() -> void:
	if not _play_sfx_clip("voice_lilac_duet", -1.2, 1.0, 0.03, 0.35):
		play_celebrate_chord()


func play_berry_pick() -> void:
	_play_sfx_clip("sfx_berry_chime", -1.0, 1.02, 0.06, 0.06)
	_play_sfx_clip("foley_bush_rustle", -7.0, 1.0, 0.08, 0.12)


func play_wash_splash() -> void:
	if not _play_sfx_clip("sfx_bubble_bath", -2.5, 1.0, 0.05, 0.25):
		_play_sfx_clip("foley_water_splash", -2.0, 1.0, 0.06, 0.10)


func play_water_splash() -> void:
	_play_sfx_clip("foley_water_splash", -2.0, 1.0, 0.07, 0.10)


func play_celebrate_chord() -> void:
	if not _play_sfx_clip("voice_chorus", -2.5, 1.0, 0.03, 0.35):
		for freq in [523.25, 659.25, 783.99, 987.77]:
			_push_tone(freq, freq * 1.005, 0.34, 0.14, "sine")


func play_ui_click() -> void:
	if not _play_sfx_clip("sfx_ui_click", -6.5, 1.0, 0.03, 0.05):
		_push_tone(540.0, 680.0, 0.055, 0.09, "tri")


func play_page_turn() -> void:
	if not _play_sfx_clip("sfx_menu_tick", -6.0, 1.0, 0.03, 0.06):
		_push_tone(360.0, 520.0, 0.075, 0.08, "sine")


func play_bubble_pop() -> void:
	if not _play_sfx_clip("sfx_pop", -1.5, 1.04, 0.08, 0.04):
		_push_tone(520.0, 1380.0, 0.065, 0.16, "sine", 0.0)


func play_boing() -> void:
	if not _play_sfx_clip("sfx_hop", -1.5, 1.0, 0.07, 0.06):
		_push_tone(190.0, 560.0, 0.18, 0.22, "tri", 0.0)


func play_pickup() -> void:
	if not _play_sfx_clip("sfx_berry_chime", -1.5, 1.05, 0.06, 0.05):
		_push_tone(587.33, 659.25, 0.065, 0.16, "sine", 0.0)


func play_purr() -> void:
	if not _play_sfx_clip("voice_purr", -2.0, 1.0, 0.04, 0.25):
		_push_tone(92.0, 104.0, 0.22, 0.15, "tri", 0.0)


func play_coronation_fanfare() -> void:
	if not _play_sfx_clip("sfx_crown_fanfare", 0.5, 1.0, 0.01, 0.50):
		_push_tone(523.25, 1046.5, 0.60, 0.14, "sine", 0.0)


func play_belyash_bite() -> void:
	_play_sfx_clip("sfx_eat", -1.0, 0.96, 0.06, 0.08)


func play_eat_berry() -> void:
	_play_sfx_clip("sfx_eat", -1.5, 1.04, 0.06, 0.10)


func play_tummy_rumble() -> void:
	_play_sfx_clip("sfx_tummy", -1.0, 1.0, 0.05, 0.45)


func play_groom_pet() -> void:
	_play_sfx_clip("sfx_groom", -1.5, 1.0, 0.05, 0.20)


func play_remove_burr() -> void:
	_play_sfx_clip("sfx_remove_burr", -1.0, 1.0, 0.06, 0.12)


func play_tea_pour() -> void:
	_play_sfx_clip("sfx_tea_pour", -2.0, 1.0, 0.04, 0.25)


func play_fluff_dome() -> void:
	_play_sfx_clip("sfx_fluff_dome", -2.0, 1.0, 0.03, 0.40)


func play_wing_flap() -> void:
	_play_sfx_clip("sfx_wing_flap", -2.5, 1.04, 0.07, 0.18)


func play_sneeze() -> void:
	_play_sfx_clip("voice_sneeze", -1.0, 1.0, 0.06, 0.25)


func play_sad_whimper() -> void:
	_play_sfx_clip("voice_sad", -1.5, 1.0, 0.04, 0.45)


func play_paw_step(surface: String = "grass") -> void:
	var key := "foley_step_grass"
	if surface == "wood":
		key = "foley_step_wood"
	elif surface == "snow" or surface == "ice":
		key = "foley_step_snow"
	elif surface == "stone" or surface == "crystal":
		key = "foley_step_stone"
	elif surface == "water" or surface == "shallow_water" or surface == "mud" or surface == "marsh":
		key = "foley_step_water"
	_play_sfx_clip(key, -12.5, 1.0, 0.08, 0.48)


func play_oracle_chime() -> void:
	if not _play_sfx_clip("sfx_oracle_chime", -1.5, 1.0, 0.04, 0.25):
		play_flute_melody([587.33, 659.25, 880.0], 0.14)


func play_wardrobe_poof() -> void:
	_play_sfx_clip("sfx_wardrobe_poof", -1.5, 1.02, 0.05, 0.18)


func play_lamp_click() -> void:
	if not _play_sfx_clip("sfx_lamp_click", -1.5, 1.0, 0.05, 0.12):
		play_ui_click()


func play_rhythm_combo() -> void:
	_play_sfx_clip("sfx_rhythm_combo", -1.5, 1.02, 0.04, 0.16)


func play_star_catch() -> void:
	if not _play_sfx_clip("sfx_star_catch", -1.0, 1.02, 0.05, 0.20):
		play_flute_melody([1046.5, 1318.51, 1567.98], 0.055)


func play_soft_wakeup() -> void:
	_play_sfx_clip("sfx_soft_wakeup", -1.5, 1.0, 0.03, 0.35)


func play_craft_done() -> void:
	_play_sfx_clip("sfx_craft_done", -1.0, 1.0, 0.04, 0.25)


func play_garden_water() -> void:
	if not _play_sfx_clip("sfx_garden_water", -1.5, 1.0, 0.06, 0.22):
		play_water_splash()


func play_nest_decor_place() -> void:
	_play_sfx_clip("sfx_nest_decor", -1.5, 1.02, 0.05, 0.18)


func play_village_upgrade() -> void:
	if not _play_sfx_clip("sfx_village_upgrade", -0.5, 1.0, 0.02, 0.45):
		play_celebrate_chord()


func play_rainbow_coin() -> void:
	_play_sfx_clip("sfx_rainbow_coin", -2.0, 1.04, 0.06, 0.14)


func play_gift_wrap() -> void:
	if not _play_sfx_clip("sfx_gift_wrap", -1.2, 1.0, 0.05, 0.25):
		play_page_turn()


func play_school_stamp() -> void:
	if not _play_sfx_clip("sfx_school_stamp", -1.0, 1.0, 0.03, 0.35):
		play_celebrate_chord()


func play_museum_fanfare() -> void:
	if not _play_sfx_clip("sfx_museum_fanfare", -1.0, 1.0, 0.02, 0.45):
		play_celebrate_chord()


func play_water_treasure_catch() -> void:
	if not _play_sfx_clip("sfx_water_treasure", -1.0, 1.02, 0.04, 0.35):
		play_celebrate_chord()


func play_fast_travel_whoosh() -> void:
	_play_sfx_clip("sfx_fast_travel", -1.5, 1.0, 0.04, 0.35)


func play_birthday_popper() -> void:
	if not _play_sfx_clip("sfx_birthday_popper", -0.5, 1.0, 0.03, 0.45):
		play_celebrate_chord()


func play_save_book_clasp() -> void:
	_play_sfx_clip("sfx_save_clasp", -6.5, 1.0, 0.03, 0.45)


func play_pea_mischief_pop() -> void:
	if not _play_sfx_clip("sfx_pea_pop", -1.5, 1.02, 0.07, 0.22):
		play_boing()


func play_theater_curtain_chimes() -> void:
	if not _play_sfx_clip("sfx_theater_chimes", -1.0, 1.0, 0.02, 0.45):
		play_celebrate_chord()


func play_nest_door() -> void:
	_play_sfx_clip("foley_nest_door", -3.0, 1.0, 0.05, 0.25)


func play_nest_blanket() -> void:
	_play_sfx_clip("foley_blanket", -2.5, 1.0, 0.04, 0.35)


func play_altar_shimmer() -> void:
	_play_sfx_clip("foley_altar", -1.5, 1.0, 0.03, 0.35)


func play_don_train() -> void:
	_play_sfx_clip("foley_don_train", -1.0, 1.0, 0.04, 0.45)


func play_newspaper_rustle() -> void:
	if not _play_sfx_clip("foley_paper", -1.5, 1.0, 0.05, 0.12):
		_push_tone(820.0, 1480.0, 0.055, 0.075, "rasp", 0.0)


# ==============================================================================
# PRECISION PROCEDURAL INSTRUMENTS & SPECIAL CHIMES (PITCH-ACCURATE)
# ==============================================================================

func play_camera_shutter() -> void:
	if _play_sfx_clip("sfx_camera_shutter", -0.5, 1.0, 0.03, 0.15):
		return
	_push_tone(1480.0, 420.0, 0.024, 0.24, "tri", 0.0)
	_push_tone(220.0, 110.0, 0.028, 0.16, "rasp", 0.0)
	_push_tone(1780.0, 560.0, 0.022, 0.22, "tri", 0.045)
	_push_tone(1046.5, 1318.51, 0.11, 0.14, "sine", 0.095)
	_push_tone(1567.98, 1567.98, 0.14, 0.11, "sine", 0.125)


func play_flute_note(freq: float, dur: float = 0.34, gain: float = 0.20) -> void:
	_push_tone(freq * 0.992, freq * 1.004, dur, gain, "sine", 0.0)
	_push_tone(freq * 2.0, freq * 2.008, dur * 0.72, gain * 0.24, "tri", 0.015)


func play_flute_melody(freqs: Array, step: float = 0.13) -> void:
	for i in range(freqs.size()):
		var f := float(freqs[i])
		var d := float(i) * step
		_push_tone(f * 0.994, f * 1.004, 0.30, 0.17, "sine", d)
		_push_tone(f * 2.0, f * 2.006, 0.22, 0.045, "tri", d + 0.01)


func play_cauldron_bubble() -> void:
	if _play_sfx_clip("sfx_cauldron_bubble", -1.0, 1.0, 0.07, 0.14):
		return
	_push_tone(240.0, 560.0, 0.09, 0.17, "sine", 0.0)
	_push_tone(340.0, 740.0, 0.075, 0.12, "sine", 0.075)
	_push_tone(290.0, 480.0, 0.06, 0.08, "tri", 0.14)


func play_orchestra_note(note_idx: int, voice_id: String = "royal_flute", duration: float = 0.42) -> void:
	var safe_idx: int = clampi(note_idx, 0, ORCHESTRA_NOTES.size() - 1)
	var freq: float = ORCHESTRA_NOTES[safe_idx]
	var dur: float = maxf(0.08, duration)
	match voice_id:
		"snezhik_bells":
			_push_tone(freq, freq * 1.002, dur * 1.25, 0.16, "sine", 0.0)
			_push_tone(freq * 2.0, freq * 2.004, dur * 0.85, 0.075, "sine", 0.005)
			_push_tone(freq * 3.0, freq * 3.005, dur * 0.42, 0.036, "sine", 0.0)
			_push_tone(freq * 2.0, freq * 2.003, dur * 0.65, 0.032, "sine", 0.065)
		"mint_ocarina":
			_push_tone(freq * 0.978, freq * 1.002, dur * 0.95, 0.17, "tri", 0.0)
			_push_tone(freq * 0.996, freq * 1.003, dur, 0.11, "sine", 0.008)
			_push_tone(freq * 3.0, freq * 2.992, dur * 0.35, 0.024, "sine", 0.006)
		"strawberry_harp":
			_push_tone(freq * 1.006, freq, dur * 1.15, 0.17, "tri", 0.0)
			_push_tone(freq, freq * 0.998, dur * 1.30, 0.12, "sine", 0.004)
			_push_tone(freq * 2.0, freq * 1.996, dur * 0.55, 0.055, "sine", 0.0)
			_push_tone(freq * 0.5, freq * 0.501, dur * 0.80, 0.045, "sine", 0.015)
		"gnezdyuh_purr":
			_push_tone(freq * 0.5, freq * 0.504, dur * 1.15, 0.19, "tri", 0.0)
			_push_tone(freq * 0.75, freq * 0.753, dur * 1.05, 0.10, "sine", 0.018)
			_push_tone(freq * 0.25, freq * 0.252, dur * 1.10, 0.12, "sine", 0.0)
			_push_tone(freq * 0.503, freq * 0.497, dur * 0.90, 0.075, "tri", 0.045)
		_:
			_push_tone(freq * 0.994, freq * 1.003, dur, 0.18, "sine", 0.0)
			_push_tone(freq * 2.0, freq * 2.006, dur * 0.72, 0.045, "tri", 0.012)
			_push_tone(freq * 0.5, freq * 0.501, dur * 0.55, 0.025, "sine", 0.02)


func play_popushok_chirp_pitch(freq: float) -> void:
	var base: float = clampf(freq, 220.0, 2200.0)
	_push_tone(base * 0.96, base * 1.50, 0.075, 0.14, "sine", 0.0)
	_push_tone(base * 1.50, base * 1.00, 0.095, 0.11, "tri", 0.068)
	_push_tone(base * 2.00, base * 2.01, 0.080, 0.050, "sine", 0.075)


func play_decree_gavel() -> void:
	if _play_sfx_clip("sfx_decree_gavel", -0.5, 1.0, 0.03, 0.25):
		return
	_push_tone(195.0, 78.0, 0.085, 0.24, "tri", 0.0)
	_push_tone(620.0, 210.0, 0.032, 0.16, "rasp", 0.0)
	_push_tone(165.0, 92.0, 0.055, 0.14, "tri", 0.095)
	_push_tone(523.25, 524.5, 0.28, 0.11, "sine", 0.100)
	_push_tone(783.99, 785.5, 0.34, 0.10, "sine", 0.145)
	_push_tone(1046.50, 1048.5, 0.42, 0.085, "sine", 0.190)


func play_nest_guest_bell() -> void:
	if _guest_bell_cd > 0.0:
		return
	_guest_bell_cd = 0.35
	if _play_sfx_clip("sfx_guest_bell", -1.0, 1.0, 0.03, 0.25):
		return
	_push_tone(783.99, 785.2, 0.36, 0.15, "sine", 0.0)
	_push_tone(1567.98, 1570.0, 0.24, 0.055, "tri", 0.008)
	_push_tone(659.25, 660.2, 0.40, 0.14, "sine", 0.11)
	_push_tone(1046.50, 1048.0, 0.54, 0.15, "sine", 0.22)
	_push_tone(523.25, 524.0, 0.58, 0.10, "tri", 0.22)
	_push_tone(1318.51, 1320.5, 0.48, 0.075, "sine", 0.26)


func play_story_chime() -> void:
	if _story_chime_cd > 0.0:
		return
	_story_chime_cd = 0.35
	if _play_sfx_clip("sfx_story_chime", -1.0, 1.0, 0.02, 0.35):
		return
	var harp_notes: Array[float] = [523.25, 587.33, 659.25, 783.99, 987.77, 1046.50]
	for i in range(harp_notes.size()):
		var freq: float = harp_notes[i]
		var dly: float = float(i) * 0.075
		_push_tone(freq * 1.003, freq, 0.46, 0.12, "tri", dly)
		_push_tone(freq, freq * 1.002, 0.54, 0.10, "sine", dly + 0.005)
		_push_tone(freq * 2.0, freq * 2.004, 0.28, 0.032, "sine", dly + 0.012)
	_push_tone(659.25, 660.0, 0.70, 0.095, "sine", 0.48)
	_push_tone(783.99, 785.0, 0.72, 0.090, "sine", 0.50)
	_push_tone(1046.50, 1048.0, 0.78, 0.085, "sine", 0.52)
	_push_tone(1318.51, 1320.5, 0.80, 0.065, "sine", 0.55)
