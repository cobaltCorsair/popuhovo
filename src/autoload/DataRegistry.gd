extends Node

## Loads data-driven JSON configs and CSV localization tables.

var popushki: Dictionary = {}
var items: Dictionary = {}
var dialogues: Dictionary = {}
var strings: Dictionary = {}
var current_locale: String = "ru"


func _ready() -> void:
	_load_localization("res://localization/strings.csv")
	popushki = _load_json("res://data/popushki.json").get("popushki", {})
	items = _load_json("res://data/items.json").get("items", {})
	dialogues = _load_json("res://data/dialogues.json").get("dialogues", {})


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


func _load_localization(path: String) -> void:
	if not FileAccess.file_exists(path):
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
	return key


func get_popushok(species_id: String) -> Dictionary:
	return popushki.get(species_id, {})


func get_item(item_id: String) -> Dictionary:
	return items.get(item_id, {})


func get_dialogue(dialogue_id: String) -> Dictionary:
	return dialogues.get(dialogue_id, {})


func load_map(map_id: String) -> Dictionary:
	return _load_json("res://data/maps/%s.json" % map_id)
