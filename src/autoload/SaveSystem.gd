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
	TimeSystem.import_state(data.get("time", {}))
	FluffSystem.import_state(data.get("fluff", {}))
	if data.has("audio") and AudioSystem.has_method("import_state"):
		AudioSystem.import_state(data.get("audio", {}))
	EventBus.game_loaded.emit()
	EventBus.toast_message.emit(DataRegistry.loc("TOAST_LOADED"))
