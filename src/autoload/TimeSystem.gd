extends Node

## Manages Popuhovo's 48-hour day cycle, phases, and day/night ambiance.

const DAY_LENGTH_HOURS := 48.0
const GAME_HOURS_PER_REAL_SECOND := 0.03  # Long cozy pace (~26.7 real minutes per 48h cycle)

var hour_48: float = 12.0
var manual_night_override: bool = false
var _last_phase: String = ""


func _ready() -> void:
	_emit_update()


func _process(delta: float) -> void:
	hour_48 = fmod(hour_48 + delta * GAME_HOURS_PER_REAL_SECOND, DAY_LENGTH_HOURS)
	var phase := get_phase()
	if phase != _last_phase:
		_last_phase = phase
	_emit_update()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_night"):
		toggle_day_night()


func toggle_day_night() -> void:
	var currently_night := is_night()
	manual_night_override = false
	hour_48 = 12.0 if currently_night else 34.0
	_emit_update()


func sleep_rest() -> String:
	if manual_night_override or hour_48 >= 28.0 or hour_48 < 6.0:
		manual_night_override = false
		hour_48 = 8.0
		_emit_update()
		return "morning"
	hour_48 = fmod(hour_48 + 6.0, DAY_LENGTH_HOURS)
	_emit_update()
	return "nap"


func get_phase() -> String:
	if manual_night_override or hour_48 >= 33.0 or hour_48 < 6.0:
		return "night"
	if hour_48 < 11.0:
		return "morning"
	if hour_48 < 28.0:
		return "day"
	return "evening"


func is_night() -> bool:
	return get_phase() == "night"


func get_ambient_color() -> Color:
	match get_phase():
		"morning":
			return Color(1.0, 0.96, 0.92, 1.0)
		"day":
			return Color(1.0, 1.0, 1.0, 1.0)
		"evening":
			return Color(0.95, 0.80, 0.72, 1.0)
		"night":
			return Color(0.42, 0.50, 0.68, 1.0)
	return Color.WHITE


func _emit_update() -> void:
	EventBus.time_updated.emit(hour_48, get_phase(), is_night())


func export_state() -> Dictionary:
	return {
		"hour_48": hour_48,
		"manual_night_override": manual_night_override,
	}


func import_state(data: Dictionary) -> void:
	hour_48 = float(data.get("hour_48", 12.0))
	manual_night_override = bool(data.get("manual_night_override", false))
	_emit_update()
