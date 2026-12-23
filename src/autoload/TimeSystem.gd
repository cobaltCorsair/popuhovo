extends Node

## Manages Popuhovo's 48-hour day cycle, phases, and day/night ambiance.

const DAY_LENGTH_HOURS := 48.0
const GAME_HOURS_PER_REAL_SECOND := 0.03  # Long cozy pace (~26.7 real minutes per 48h cycle)
const DAYS_PER_SEASON := 12
const WEATHERS: Array[String] = ["clear", "mushroom_rain", "mist", "starfall"]
const SEASONS: Array[String] = ["spring", "summer", "autumn", "winter"]

var hour_48: float = 12.0
var manual_night_override: bool = false
var weather_id: String = "clear"
var season_id: String = "summer"
var day_of_season: int = 1
var total_days: int = 1
var year: int = 1
var _weather_timer: float = 180.0
var _last_phase: String = ""


func _ready() -> void:
	_emit_update()


func _process(delta: float) -> void:
	var next_h := hour_48 + delta * GAME_HOURS_PER_REAL_SECOND
	if next_h >= DAY_LENGTH_HOURS:
		hour_48 = fmod(next_h, DAY_LENGTH_HOURS)
		advance_day(1)
	else:
		hour_48 = next_h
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
		var crossed_night := manual_night_override or hour_48 >= 28.0
		manual_night_override = false
		hour_48 = 8.0
		if crossed_night:
			advance_day(1)
		_emit_update()
		return "morning"
	var next_h := hour_48 + 6.0
	if next_h >= DAY_LENGTH_HOURS:
		hour_48 = fmod(next_h, DAY_LENGTH_HOURS)
		advance_day(1)
	else:
		hour_48 = next_h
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
	EventBus.day_changed.emit(day_of_season, season_id, total_days, year)


func cycle_season() -> String:
	var idx := SEASONS.find(season_id)
	var next_id := SEASONS[(idx + 1) % SEASONS.size()]
	set_season(next_id)
	return next_id


func advance_day(days: int = 1) -> void:
	var steps := maxi(1, days)
	var season_changed_flag := false
	var completed_year: int = 0
	for _i in range(steps):
		total_days += 1
		day_of_season += 1
		if day_of_season > DAYS_PER_SEASON:
			day_of_season = 1
			var idx := SEASONS.find(season_id)
			var next_idx := (idx + 1) % SEASONS.size()
			if season_id == "winter" and SEASONS[next_idx] == "spring":
				year += 1
				completed_year = year - 1
			season_id = SEASONS[next_idx]
			season_changed_flag = true
	if season_changed_flag:
		EventBus.season_changed.emit(season_id)
	EventBus.day_changed.emit(day_of_season, season_id, total_days, year)
	if completed_year > 0:
		EventBus.year_ended.emit(completed_year)


func set_calendar_date(next_season: String, next_day: int) -> void:
	var target_s := next_season if SEASONS.has(next_season) else season_id
	var target_d := clampi(next_day, 1, DAYS_PER_SEASON)
	var s_changed := target_s != season_id
	var d_changed := target_d != day_of_season
	season_id = target_s
	day_of_season = target_d
	if s_changed:
		EventBus.season_changed.emit(season_id)
	if s_changed or d_changed:
		EventBus.day_changed.emit(day_of_season, season_id, total_days, year)


func reset_calendar() -> void:
	season_id = "summer"
	day_of_season = 1
	total_days = 1
	year = 1
	EventBus.season_changed.emit(season_id)
	EventBus.day_changed.emit(day_of_season, season_id, total_days, year)


func get_date_label() -> String:
	return "%s, день %d" % [get_season_title(season_id), day_of_season]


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
		"day_of_season": day_of_season,
		"total_days": total_days,
		"year": year,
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
	day_of_season = clampi(int(data.get("day_of_season", 1)), 1, DAYS_PER_SEASON)
	total_days = maxi(1, int(data.get("total_days", 1)))
	year = maxi(1, int(data.get("year", 1)))
	_emit_update()
	EventBus.weather_changed.emit(weather_id)
	EventBus.season_changed.emit(season_id)
	EventBus.day_changed.emit(day_of_season, season_id, total_days, year)
