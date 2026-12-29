extends Node

## Loads data-driven JSON configs and CSV localization tables.

var popushki: Dictionary = {}
var items: Dictionary = {}
var recipes: Array[Dictionary] = []
var recipes_by_id: Dictionary = {}
var villager_prefs: Dictionary = {}
var orders: Array[Dictionary] = []
var orders_by_id: Dictionary = {}
var nest_decor: Array[Dictionary] = []
var nest_decor_by_id: Dictionary = {}
var wardrobe_items: Array[Dictionary] = []
var wardrobe_by_id: Dictionary = {}
var letters: Array[Dictionary] = []
var letters_by_id: Dictionary = {}
var quiz_questions: Array[Dictionary] = []
var moth_species: Array[Dictionary] = []
var schedules: Dictionary = {}
var achievements: Array[Dictionary] = []
var achievements_by_id: Dictionary = {}
var calendar_days_per_season: int = 12
var calendar_festivals: Array[Dictionary] = []
var calendar_festivals_by_id: Dictionary = {}
var calendar_birthdays: Array[Dictionary] = []
var calendar_birthdays_by_species: Dictionary = {}
var gift_wrap_styles: Array[Dictionary] = []
var gift_wrap_styles_by_id: Dictionary = {}
var contest_nominations: Array[String] = []
var dialogues: Dictionary = {}
var vn_traits: Dictionary = {}
var vn_endings: Dictionary = {}
var vn_episodes: Array[Dictionary] = []
var vn_episodes_by_id: Dictionary = {}
var council_cases: Array[Dictionary] = []
var council_cases_by_id: Dictionary = {}
var school_teachers: Array[Dictionary] = []
var school_teachers_by_id: Dictionary = {}
var magpie_trades: Array[Dictionary] = []
var magpie_trades_by_id: Dictionary = {}
var orchestra_songs: Array[Dictionary] = []
var orchestra_songs_by_id: Dictionary = {}
var strings: Dictionary = {}
var _translations: Dictionary = {}
var current_locale: String = "ru"


func _ready() -> void:
	_load_translation_resources()
	_load_localization("res://localization/strings.csv")
	popushki = _load_json("res://data/popushki.json").get("popushki", {})
	items = _load_json("res://data/items.json").get("items", {})
	_load_recipes("res://data/recipes.json")
	_load_social("res://data/social.json")
	_load_nest_decor("res://data/nest_decor.json")
	_load_wardrobe("res://data/wardrobe.json")
	_load_letters("res://data/letters.json")
	_load_minigames("res://data/minigames.json")
	schedules = _load_json("res://data/schedules.json").get("schedules", {})
	_load_achievements("res://data/achievements.json")
	_load_calendar("res://data/calendar.json")
	dialogues = _load_json("res://data/dialogues.json").get("dialogues", {})
	_load_vn_stories("res://data/vn_stories.json")
	_load_grand_canon_expansion("res://data/grand_canon_expansion.json")


func _load_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_warning("DataRegistry: missing JSON at %s" % path)
		return {}
	var text := FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("DataRegistry: invalid JSON root at %s" % path)
		return {}
	return parsed


func _load_translation_resources() -> void:
	for loc_code in ["ru", "en"]:
		var path := "res://localization/strings.%s.translation" % loc_code
		if ResourceLoader.exists(path):
			var res := ResourceLoader.load(path)
			if res is Translation:
				_translations[loc_code] = res


func _load_localization(path: String) -> void:
	if not FileAccess.file_exists(path):
		if _translations.is_empty():
			push_warning("DataRegistry: missing localization CSV at %s" % path)
		return
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return
	var headers := file.get_csv_line()
	while not file.eof_reached():
		var row := file.get_csv_line()
		if row.size() < 2 or row[0].is_empty():
			continue
		var key := row[0]
		var entry := {}
		for i in range(1, mini(headers.size(), row.size())):
			entry[headers[i]] = row[i]
		strings[key] = entry


func loc(key: String) -> String:
	if strings.has(key):
		var entry: Dictionary = strings[key]
		if entry.has(current_locale):
			return str(entry[current_locale])
		if entry.has("en"):
			return str(entry["en"])
	var sn := StringName(key)
	if _translations.has(current_locale):
		var tr: Translation = _translations[current_locale]
		var msg := str(tr.get_message(sn))
		if not msg.is_empty():
			return msg
	if _translations.has("en"):
		var tr_en: Translation = _translations["en"]
		var msg_en := str(tr_en.get_message(sn))
		if not msg_en.is_empty():
			return msg_en
	return key


func get_popushok(species_id: String) -> Dictionary:
	return popushki.get(species_id, {})


func get_item(item_id: String) -> Dictionary:
	return items.get(item_id, {})


func _load_recipes(path: String) -> void:
	recipes.clear()
	recipes_by_id.clear()
	var root := _load_json(path)
	for entry in root.get("recipes", []):
		if typeof(entry) == TYPE_DICTIONARY:
			var d := entry as Dictionary
			var rid := str(d.get("id", ""))
			if not rid.is_empty():
				recipes.append(d)
				recipes_by_id[rid] = d


func get_recipe(recipe_id: String) -> Dictionary:
	return recipes_by_id.get(recipe_id, {})


func get_recipes_for_station(station_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for r: Dictionary in recipes:
		if station_id == "all" or str(r.get("station", "")) == station_id:
			out.append(r)
	return out


func _load_social(path: String) -> void:
	villager_prefs.clear()
	orders.clear()
	orders_by_id.clear()
	var root := _load_json(path)
	var vp: Variant = root.get("villager_prefs", {})
	if typeof(vp) == TYPE_DICTIONARY:
		villager_prefs = vp as Dictionary
	for entry in root.get("orders", []):
		if typeof(entry) == TYPE_DICTIONARY:
			var od := entry as Dictionary
			var oid := str(od.get("id", ""))
			if not oid.is_empty():
				orders.append(od)
				orders_by_id[oid] = od


func get_villager_prefs(species_id: String) -> Dictionary:
	if villager_prefs.has(species_id):
		return villager_prefs[species_id]
	if species_id.ends_with("_trepuh") and villager_prefs.has("_wild_trepuh_default"):
		return villager_prefs["_wild_trepuh_default"]
	return {}


func get_order(order_id: String) -> Dictionary:
	return orders_by_id.get(order_id, {})


func _load_nest_decor(path: String) -> void:
	nest_decor.clear()
	nest_decor_by_id.clear()
	var root := _load_json(path)
	for entry in root.get("decor", []):
		if typeof(entry) == TYPE_DICTIONARY:
			var dd := entry as Dictionary
			var did := str(dd.get("id", ""))
			if not did.is_empty():
				nest_decor.append(dd)
				nest_decor_by_id[did] = dd


func get_nest_decor(decor_id: String) -> Dictionary:
	return nest_decor_by_id.get(decor_id, {})


func _load_wardrobe(path: String) -> void:
	wardrobe_items.clear()
	wardrobe_by_id.clear()
	var root := _load_json(path)
	for entry in root.get("items", []):
		if typeof(entry) == TYPE_DICTIONARY:
			var wd := entry as Dictionary
			var wid := str(wd.get("id", ""))
			if not wid.is_empty():
				wardrobe_items.append(wd)
				wardrobe_by_id[wid] = wd


func get_wardrobe_item(item_id: String) -> Dictionary:
	return wardrobe_by_id.get(item_id, {})


func get_wardrobe_for_slot(slot: String) -> Array[Dictionary]:
	var norm_slot: String = slot
	if norm_slot == "hat":
		norm_slot = "head"
	elif norm_slot == "accessory":
		norm_slot = "neck"
	var out: Array[Dictionary] = []
	for item: Dictionary in wardrobe_items:
		var item_slot: String = str(item.get("slot", ""))
		if norm_slot == "all" or item_slot == norm_slot or str(item.get("category", "")) == slot:
			out.append(item)
	return out


func _load_letters(path: String) -> void:
	letters.clear()
	letters_by_id.clear()
	var root := _load_json(path)
	for entry in root.get("letters", []):
		if typeof(entry) == TYPE_DICTIONARY:
			var ld := entry as Dictionary
			var lid := str(ld.get("id", ""))
			if not lid.is_empty():
				letters.append(ld)
				letters_by_id[lid] = ld


func get_letter(letter_id: String) -> Dictionary:
	return letters_by_id.get(letter_id, {})


func _load_minigames(path: String) -> void:
	quiz_questions.clear()
	moth_species.clear()
	var root := _load_json(path)
	for q in root.get("quiz_questions", []):
		if typeof(q) == TYPE_DICTIONARY:
			quiz_questions.append(q as Dictionary)
	for m in root.get("moths", []):
		if typeof(m) == TYPE_DICTIONARY:
			moth_species.append(m as Dictionary)


func get_quiz_questions() -> Array[Dictionary]:
	return quiz_questions


func get_moth_species() -> Array[Dictionary]:
	return moth_species


func get_villager_schedule(species_id: String) -> Dictionary:
	return schedules.get(species_id, {})


func get_schedule_banter() -> Array:
	var raw: Variant = schedules.get("_banter", [])
	return raw as Array if typeof(raw) == TYPE_ARRAY else []


func _load_achievements(path: String) -> void:
	achievements.clear()
	achievements_by_id.clear()
	var root := _load_json(path)
	for entry in root.get("achievements", []):
		if typeof(entry) == TYPE_DICTIONARY:
			var ad := entry as Dictionary
			var aid := str(ad.get("id", ""))
			if not aid.is_empty():
				achievements.append(ad)
				achievements_by_id[aid] = ad


func get_achievement(ach_id: String) -> Dictionary:
	return achievements_by_id.get(ach_id, {})


func _load_calendar(path: String) -> void:
	calendar_festivals.clear()
	calendar_festivals_by_id.clear()
	calendar_birthdays.clear()
	calendar_birthdays_by_species.clear()
	gift_wrap_styles.clear()
	gift_wrap_styles_by_id.clear()
	contest_nominations.clear()
	var root := _load_json(path)
	calendar_days_per_season = maxi(1, int(root.get("days_per_season", 12)))
	for entry in root.get("festivals", []):
		if typeof(entry) == TYPE_DICTIONARY:
			var fd := entry as Dictionary
			var fid := str(fd.get("id", ""))
			if not fid.is_empty():
				calendar_festivals.append(fd)
				calendar_festivals_by_id[fid] = fd
	for entry in root.get("birthdays", []):
		if typeof(entry) == TYPE_DICTIONARY:
			var bd := entry as Dictionary
			var sid := str(bd.get("species_id", ""))
			if not sid.is_empty():
				calendar_birthdays.append(bd)
				calendar_birthdays_by_species[sid] = bd
	for entry in root.get("wrap_styles", []):
		if typeof(entry) == TYPE_DICTIONARY:
			var wd := entry as Dictionary
			var wid := str(wd.get("id", ""))
			if not wid.is_empty():
				gift_wrap_styles.append(wd)
				gift_wrap_styles_by_id[wid] = wd
	for nom in root.get("contest_nominations", []):
		var ns := str(nom)
		if not ns.is_empty():
			contest_nominations.append(ns)


func get_festival(fest_id: String) -> Dictionary:
	return calendar_festivals_by_id.get(fest_id, {})


func get_festival_for_date(season_id: String, day: int) -> Dictionary:
	for fd: Dictionary in calendar_festivals:
		if str(fd.get("season", "")) == season_id and int(fd.get("day", -1)) == day:
			return fd
	return {}


func get_birthdays_for_date(season_id: String, day: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for bd: Dictionary in calendar_birthdays:
		if str(bd.get("season", "")) == season_id and int(bd.get("day", -1)) == day:
			out.append(bd)
	return out


func get_villager_birthday(species_id: String) -> Dictionary:
	return calendar_birthdays_by_species.get(species_id, {})


func get_wrap_style(wrap_id: String) -> Dictionary:
	return gift_wrap_styles_by_id.get(wrap_id, {})


func get_next_calendar_highlight(season_id: String, day: int) -> Dictionary:
	var seasons_order: Array[String] = ["spring", "summer", "autumn", "winter"]
	var s_idx := seasons_order.find(season_id)
	if s_idx < 0:
		s_idx = 0
	var cur_abs := s_idx * calendar_days_per_season + (day - 1)
	var year_len := seasons_order.size() * calendar_days_per_season
	var best_dist := 9999
	var best_entry: Dictionary = {}
	for fd: Dictionary in calendar_festivals:
		var fi := seasons_order.find(str(fd.get("season", "")))
		if fi < 0:
			continue
		var f_abs := fi * calendar_days_per_season + (int(fd.get("day", 1)) - 1)
		var dist := posmod(f_abs - cur_abs, year_len)
		if dist == 0:
			return {"kind": "festival", "days_away": 0, "data": fd}
		if dist < best_dist:
			best_dist = dist
			best_entry = {"kind": "festival", "days_away": dist, "data": fd}
	for bd: Dictionary in calendar_birthdays:
		var bi := seasons_order.find(str(bd.get("season", "")))
		if bi < 0:
			continue
		var b_abs := bi * calendar_days_per_season + (int(bd.get("day", 1)) - 1)
		var dist := posmod(b_abs - cur_abs, year_len)
		if dist == 0:
			return {"kind": "birthday", "days_away": 0, "data": bd}
		if dist < best_dist:
			best_dist = dist
			best_entry = {"kind": "birthday", "days_away": dist, "data": bd}
	return best_entry


func get_dialogue(dialogue_id: String) -> Dictionary:
	var d: Variant = dialogues.get(dialogue_id, {})
	if typeof(d) == TYPE_DICTIONARY and not (d as Dictionary).is_empty():
		return (d as Dictionary).duplicate(true)
	return {}


func _load_vn_stories(path: String) -> void:
	vn_traits.clear()
	vn_endings.clear()
	vn_episodes.clear()
	vn_episodes_by_id.clear()
	var root := _load_json(path)
	var traits_raw: Variant = root.get("traits", {})
	if typeof(traits_raw) == TYPE_DICTIONARY:
		vn_traits = (traits_raw as Dictionary).duplicate(true)
	var endings_raw: Variant = root.get("endings", {})
	if typeof(endings_raw) == TYPE_DICTIONARY:
		vn_endings = (endings_raw as Dictionary).duplicate(true)
	for entry in root.get("episodes", []):
		if typeof(entry) == TYPE_DICTIONARY:
			var ed: Dictionary = (entry as Dictionary).duplicate(true)
			var eid: String = str(ed.get("id", ""))
			if not eid.is_empty():
				vn_episodes.append(ed)
				vn_episodes_by_id[eid] = ed
	vn_episodes.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("order", 0)) < int(b.get("order", 0))
	)


func get_vn_episode(episode_id: String) -> Dictionary:
	return vn_episodes_by_id.get(episode_id, {})


func get_vn_episodes_for_npc(species_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if species_id.is_empty():
		return out
	var aliases: Array[String] = [species_id]
	match species_id:
		"snezhik_nostar", "wild_trepuh":
			aliases.append("snezhik")
		"healer_trepuh":
			aliases.append("healer_popuh")
		"elder_mole":
			aliases.append("dungeon_elder_mole")
		"dungeon_elder_mole":
			aliases.append("elder_mole")
	for ep: Dictionary in vn_episodes:
		var ids_raw: Variant = ep.get("npc_ids", [])
		if typeof(ids_raw) != TYPE_ARRAY:
			continue
		var matched: bool = false
		for nid_v in (ids_raw as Array):
			if aliases.has(str(nid_v)):
				matched = true
				break
		if matched:
			out.append(ep)
	return out


func get_vn_trait(trait_id: String) -> Dictionary:
	return vn_traits.get(trait_id, {})


func get_vn_ending(ending_id: String) -> Dictionary:
	return vn_endings.get(ending_id, {})


func _load_grand_canon_expansion(path: String) -> void:
	council_cases.clear()
	council_cases_by_id.clear()
	school_teachers.clear()
	school_teachers_by_id.clear()
	magpie_trades.clear()
	magpie_trades_by_id.clear()
	orchestra_songs.clear()
	orchestra_songs_by_id.clear()
	var root: Dictionary = _load_json(path)
	var cases_raw: Variant = root.get("council_cases", [])
	if typeof(cases_raw) == TYPE_ARRAY:
		for entry in (cases_raw as Array):
			if typeof(entry) == TYPE_DICTIONARY:
				var cd: Dictionary = (entry as Dictionary).duplicate(true)
				var cid: String = str(cd.get("id", ""))
				if not cid.is_empty():
					council_cases.append(cd)
					council_cases_by_id[cid] = cd
	var teachers_raw: Variant = root.get("school_teachers", [])
	if typeof(teachers_raw) == TYPE_ARRAY:
		for entry in (teachers_raw as Array):
			if typeof(entry) == TYPE_DICTIONARY:
				var td: Dictionary = (entry as Dictionary).duplicate(true)
				var tid: String = str(td.get("id", ""))
				if not tid.is_empty():
					school_teachers.append(td)
					school_teachers_by_id[tid] = td
	var trades_raw: Variant = root.get("magpie_trades", [])
	if typeof(trades_raw) == TYPE_ARRAY:
		for entry in (trades_raw as Array):
			if typeof(entry) == TYPE_DICTIONARY:
				var md: Dictionary = (entry as Dictionary).duplicate(true)
				var mid: String = str(md.get("id", ""))
				if not mid.is_empty():
					magpie_trades.append(md)
					magpie_trades_by_id[mid] = md
	var songs_raw: Variant = root.get("orchestra_songs", [])
	if typeof(songs_raw) == TYPE_ARRAY:
		for entry in (songs_raw as Array):
			if typeof(entry) == TYPE_DICTIONARY:
				var sd: Dictionary = (entry as Dictionary).duplicate(true)
				var sid: String = str(sd.get("id", ""))
				if not sid.is_empty():
					orchestra_songs.append(sd)
					orchestra_songs_by_id[sid] = sd


func get_council_cases() -> Array[Dictionary]:
	return council_cases


func get_council_case(case_id: String) -> Dictionary:
	return council_cases_by_id.get(case_id, {})


func get_school_teachers() -> Array[Dictionary]:
	return school_teachers


func get_school_teacher(teacher_id: String) -> Dictionary:
	return school_teachers_by_id.get(teacher_id, {})


func get_magpie_trades() -> Array[Dictionary]:
	return magpie_trades


func get_magpie_trade(trade_id: String) -> Dictionary:
	return magpie_trades_by_id.get(trade_id, {})


func get_orchestra_songs() -> Array[Dictionary]:
	return orchestra_songs


func get_orchestra_song(song_id: String) -> Dictionary:
	return orchestra_songs_by_id.get(song_id, {})


func load_map(map_id: String) -> Dictionary:
	return _load_json("res://data/maps/%s.json" % map_id)
