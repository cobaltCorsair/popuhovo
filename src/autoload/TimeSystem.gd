extends Node

## Manages Popuhovo's 48-hour day cycle, phases, and day/night ambiance.

const DAY_LENGTH_HOURS := 48.0
const GAME_HOURS_PER_REAL_SECOND := 0.03  # Long cozy pace (~26.7 real minutes per 48h cycle)
const WEATHERS: Array[String] = ["clear", "mushroom_rain", "mist", "starfall"]
const SEASONS: Array[String] = ["spring", "summer", "autumn", "winter"]

var hour_48: float = 12.0
var manual_night_override: bool = false
var weather_id: String = "clear"
var season_id: String = "summer"
var _weather_timer: float = 180.0
var _last_phase: String = ""


func _ready() -> void:
	_emit_update()


func _process(delta: float) -> void:
	hour_48 = fmod(hour_48 + delta * GAME_HOURS_PER_REAL_SECOND, DAY_LENGTH_HOURS)
	var phase := get_phase()
	if phase != _last_phase:
		_last_phase = phase
		if not is_night() and weather_id == "starfall":
			set_weather("clear")
		EventBus.phase_changed.emit(phase)
	_weather_timer -= delta
	if _weather_timer <= 0.0:
		_weather_timer = randf_range(130.0, 210.0)
		var pool: Array[String] = ["clear", "mushroom_rain", "mist"]
		if is_night():
			pool.append("starfall")
		pool.erase(weather_id)
		if not pool.is_empty():
			set_weather(pool[randi() % pool.size()])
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


func set_weather(next_id: String) -> void:
	var target := next_id if WEATHERS.has(next_id) else "clear"
	if target == "starfall" and not is_night():
		target = "clear"
	if weather_id == target:
		return
	weather_id = target
	_weather_timer = 180.0
	EventBus.weather_changed.emit(weather_id)


func cycle_weather() -> String:
	var pool: Array[String] = ["clear", "mushroom_rain", "mist"]
	if is_night():
		pool.append("starfall")
	var idx := pool.find(weather_id)
	var next_id := pool[(idx + 1) % pool.size()]
	set_weather(next_id)
	return next_id


func set_season(next_id: String) -> void:
	var target := next_id if SEASONS.has(next_id) else "summer"
	if season_id == target:
		return
	season_id = target
	EventBus.season_changed.emit(season_id)


func cycle_season() -> String:
	var idx := SEASONS.find(season_id)
	var next_id := SEASONS[(idx + 1) % SEASONS.size()]
	set_season(next_id)
	return next_id


func get_season_title(sid: String = "") -> String:
	var key := sid if not sid.is_empty() else season_id
	match key:
		"spring":
			return "Весна"
		"summer":
			return "Лето"
		"autumn":
			return "Осень"
		"winter":
			return "Зима"
	return "Лето"


func export_state() -> Dictionary:
	return {
		"hour_48": hour_48,
		"manual_night_override": manual_night_override,
		"weather_id": weather_id,
		"season_id": season_id,
	}


func import_state(data: Dictionary) -> void:
	hour_48 = float(data.get("hour_48", 12.0))
	manual_night_override = bool(data.get("manual_night_override", false))
	var w := str(data.get("weather_id", "clear"))
	weather_id = w if WEATHERS.has(w) else "clear"
	if weather_id == "starfall" and not is_night():
		weather_id = "clear"
	var s := str(data.get("season_id", "summer"))
	season_id = s if SEASONS.has(s) else "summer"
	_emit_update()
	EventBus.weather_changed.emit(weather_id)
	EventBus.season_changed.emit(season_id)
