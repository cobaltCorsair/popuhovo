extends Node

## Versioned JSON save/load system (schema_version = 1).

const SAVE_PATH := "user://popuhovo_save.json"
const SCHEMA_VERSION := 1


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("quick_save"):
		save_game()
	elif event.is_action_pressed("quick_load"):
		load_game()


func save_game() -> void:
	var payload := {
		"schema_version": SCHEMA_VERSION,
		"time": TimeSystem.export_state(),
		"fluff": FluffSystem.export_state(),
		"audio": AudioSystem.export_state() if AudioSystem.has_method("export_state") else {},
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("SaveSystem: unable to open %s for writing" % SAVE_PATH)
		return
	file.store_string(JSON.stringify(payload, "\t"))
	EventBus.game_saved.emit()
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_SAVED"))


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func peek_save_metadata() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {"exists": false}
	var text := FileAccess.get_file_as_string(SAVE_PATH)
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"exists": false}
	var data: Dictionary = parsed
	var fluff_raw: Variant = data.get("fluff", {})
	var time_raw: Variant = data.get("time", {})
	var fluff_d: Dictionary = fluff_raw if typeof(fluff_raw) == TYPE_DICTIONARY else {}
	var time_d: Dictionary = time_raw if typeof(time_raw) == TYPE_DICTIONARY else {}
	var eq_raw: Variant = fluff_d.get("equipped_wardrobe", {})
	var eq_d: Dictionary = {"head": "", "neck": "", "face": "", "aura": ""}
	if typeof(eq_raw) == TYPE_DICTIONARY:
		for slot_k in ["head", "neck", "face", "aura"]:
			eq_d[slot_k] = str((eq_raw as Dictionary).get(slot_k, ""))
	var crown_pct := int(fluff_d.get("crown_progress", 0))
	var crown_prestige := int(fluff_d.get("crown_prestige_level", 0))
	var seen_raw: Variant = fluff_d.get("seen_cutscenes", [])
	var seen_coronated := false
	if typeof(seen_raw) == TYPE_ARRAY:
		seen_coronated = (seen_raw as Array).has("royal_coronation")
	var wt_raw: Variant = fluff_d.get("caught_water_treasures", [])
	var wt_count := (wt_raw as Array).size() if typeof(wt_raw) == TYPE_ARRAY else 0
	var vn_raw: Variant = fluff_d.get("vn_choices", {})
	var vn_choices_count: int = (vn_raw as Dictionary).size() if typeof(vn_raw) == TYPE_DICTIONARY else 0
	var vn_active_ending: String = str(fluff_d.get("vn_active_ending", ""))
	var season_val := str(time_d.get("season_id", "summer"))
	if not TimeSystem.SEASONS.has(season_val):
		season_val = "summer"
	return {
		"exists": true,
		"crown_progress": crown_pct,
		"fluffiness": int(fluff_d.get("fluffiness", 85)),
		"story_arc": int(fluff_d.get("story_arc", 1)),
		"equipped_wardrobe": eq_d,
		"is_gold_crown": crown_prestige >= 1 or crown_pct >= FluffSystem.GOLD_CROWN_THRESHOLD,
		"is_coronated": seen_coronated or crown_prestige >= 1 or crown_pct >= 100,
		"season_id": season_val,
		"day_of_season": clampi(int(time_d.get("day_of_season", 1)), 1, TimeSystem.DAYS_PER_SEASON),
		"year": maxi(1, int(time_d.get("year", 1))),
		"weather_id": str(time_d.get("weather_id", "clear")),
		"hour_48": float(time_d.get("hour_48", 12.0)),
		"caught_water_treasures": wt_count,
		"vn_choices_count": vn_choices_count,
		"vn_active_ending": vn_active_ending,
	}


func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		EventBus.toast_message.emit(DataRegistry.loc("TOAST_NO_SAVE"))
		return
	var text := FileAccess.get_file_as_string(SAVE_PATH)
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var data: Dictionary = parsed
	# Future migrations hook here based on int(data.get("schema_version", 1))
	if AudioSystem.has_method("suppress_event_sfx"):
		AudioSystem.suppress_event_sfx(0.45)
	TimeSystem.import_state(data.get("time", {}))
	FluffSystem.import_state(data.get("fluff", {}))
	if data.has("audio") and AudioSystem.has_method("import_state"):
		AudioSystem.import_state(data.get("audio", {}))
	EventBus.game_loaded.emit()
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_LOADED"))
