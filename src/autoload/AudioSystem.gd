extends Node

## Cozy audio manager: zone-aware BGM crossfades, procedural nature ambience, and procedural SFX.

const MIX_RATE := 22050.0
const BGM_DAY_PATH := "res://assets/original/audio/popuhovo_day_gentle.wav"
const BGM_NIGHT_PATH := "res://assets/original/audio/popuhovo_night_lullaby.wav"
const MUSIC_BOX_TIN_NYAN_PATH := "res://assets/original/audio/music_box_tin_nyan.wav"
const MUSIC_BOX_BASE_DB := -11.5
const ZONE_BGM_PATHS := {
	"village_day": BGM_DAY_PATH,
	"village_night": BGM_NIGHT_PATH,
	"crystal_shore": "res://assets/original/audio/zone_crystal_shore.wav",
	"sea_grotto": "res://assets/original/audio/zone_sea_grotto.wav",
	"bramble_thicket": "res://assets/original/audio/zone_bramble_thicket.wav",
	"magic_marshes": "res://assets/original/audio/zone_magic_marshes.wav",
	"snow_peaks": "res://assets/original/audio/zone_snow_peaks.wav",
	"dragon_castle": "res://assets/original/audio/zone_dragon_castle.wav",
	"underground_dungeon": "res://assets/original/audio/zone_underground_dungeon.wav",
	"endless_burrows": "res://assets/original/audio/zone_endless_burrows.wav",
	"human_edge": "res://assets/original/audio/zone_human_edge.wav",
	"festival": "res://assets/original/audio/zone_festival.wav",
}
const VALID_ZONES := ["village", "nest", "interior", "crystal_shore", "sea_grotto", "bramble_thicket", "magic_marshes", "snow_peaks", "dragon_castle", "underground_dungeon", "endless_burrows", "human_edge", "school_classroom"]
const BURROW_CRYSTAL_NOTES: Array[float] = [587.33, 659.25, 783.99, 880.0, 1046.50, 1174.66, 1318.51]
const ORCHESTRA_NOTES: Array[float] = [523.25, 587.33, 659.25, 698.46, 783.99, 880.00, 987.77, 1046.50]
const MOTIF_CASTLE_NOTES: Array[float] = [523.25, 659.25, 783.99, 987.77, 1174.66]  # C5, E5, G5, B5, D6
const MOTIF_MARSH_NOTES: Array[float] = [293.66, 349.23, 440.00, 523.25, 659.25]   # D4, F4, A4, C5, E5
const MOTIF_CAVE_NOTES: Array[float] = [440.00, 523.25, 659.25, 783.99]            # A4, C5, E5, G5
const MOTIF_WINTER_NOTES: Array[float] = [783.99, 987.77, 1174.66, 1479.98]        # G5, B5, D6, F#6
const MAX_AMB_VOICES := 24
const BGM_BASE_DB := -16.0
const BGM_INDOOR_DUCK_DB := 3.5
const BGM_SILENT_DB := -60.0
const SFX_BASE_DB := -11.5

var muted: bool = false
var music_volume: float = 0.85
var ambience_volume: float = 0.75
var sfx_volume: float = 0.90

var _player: AudioStreamPlayer
var _playback: AudioStreamGeneratorPlayback
var _voices: Array[Dictionary] = []

var _amb_player: AudioStreamPlayer
var _amb_playback: AudioStreamGeneratorPlayback
var _amb_rng: int = 135792468
var _amb_t: float = 0.0
var _amb_lp1: float = 0.0
var _amb_lp2: float = 0.0
var _amb_rain_lp: float = 0.0
var _amb_gain_smooth: float = 0.75
var _amb_rain_blend: float = 0.0
var _amb_event_timer: float = 2.0
var _amb_event_kind: String = ""
var _amb_event_t: float = 0.0
var _amb_event_dur: float = 0.0
var _amb_event_f0: float = 0.0
var _amb_event_f1: float = 0.0
var _amb_event_phase: float = 0.0
var _amb_drop_timer: float = 0.25
var _amb_drop_t: float = 0.0
var _amb_drop_dur: float = 0.0
var _amb_drop_freq: float = 0.0
var _amb_drop_phase: float = 0.0
var _amb_crackle_timer: float = 0.45
var _amb_crackle_t: float = 0.0
var _amb_crackle_dur: float = 0.0
var _amb_cave_hum_phase: float = 0.0
var _amb_cave_drip_timer: float = 1.6
var _amb_cave_drip_t: float = 1.0
var _amb_cave_drip_dur: float = 0.0
var _amb_cave_drip_freq: float = 920.0
var _amb_cave_drip_phase: float = 0.0

var _amb_voices: Array[Dictionary] = []
var _amb_motif_timer: float = 3.2
var _amb_motif_phrase_idx: int = 0
var _amb_kettle_timer: float = 6.2
var _amb_kettle_t: float = 10.0
var _amb_kettle_dur: float = 0.0
var _amb_kettle_freq: float = 415.0
var _amb_kettle_phase: float = 0.0
var _amb_rain_plink_timer: float = 0.65
var _amb_winter_chime_timer: float = 3.8
var _guest_bell_cd: float = 0.0
var _story_chime_cd: float = 0.0

var _is_headless: bool = false
var _bgm_players: Dictionary = {}
var _music_box_player: AudioStreamPlayer
var _music_box_active: bool = false
var _music_box_track_id: String = ""
var _current_zone: String = "village"
var _target_night: bool = false
var _indoor_bgm: bool = false
var _festival_bgm_active: bool = false


func _ready() -> void:
	_is_headless = DisplayServer.get_name() == "headless"
	_target_night = TimeSystem.is_night()
	_festival_bgm_active = FluffSystem.is_any_festival_active()

	EventBus.time_updated.connect(_on_time_updated)
	EventBus.zone_changed.connect(set_zone)
	EventBus.festival_changed.connect(_on_festival_changed)
	EventBus.nest_enter_requested.connect(func(_id: String, _v: String, _r: Vector2) -> void: _indoor_bgm = true)
	EventBus.nest_exit_requested.connect(func() -> void:
		_indoor_bgm = false
		stop_music_box(false)
	)
	if not EventBus.nest_guest_invited.is_connected(_on_nest_guest_invited):
		EventBus.nest_guest_invited.connect(_on_nest_guest_invited)
	if not EventBus.personal_story_updated.is_connected(_on_personal_story_updated):
		EventBus.personal_story_updated.connect(_on_personal_story_updated)
	EventBus.return_to_title_requested.connect(func() -> void:
		_indoor_bgm = false
		_festival_bgm_active = false
		stop_music_box(false)
		set_zone("village")
	)

	if _is_headless:
		return

	# Procedural SFX player
	_player = AudioStreamPlayer.new()
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = MIX_RATE
	gen.buffer_length = 0.12
	_player.stream = gen
	_sync_sfx_volume()
	add_child(_player)
	_player.play()
	_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback

	# Procedural per-zone nature ambience player
	_amb_player = AudioStreamPlayer.new()
	var amb_gen := AudioStreamGenerator.new()
	amb_gen.mix_rate = MIX_RATE
	amb_gen.buffer_length = 0.14
	_amb_player.stream = amb_gen
	_amb_player.volume_db = -3.0
	add_child(_amb_player)
	_amb_player.play()
	_amb_playback = _amb_player.get_stream_playback() as AudioStreamGeneratorPlayback

	# Cozy BGM players (village day/night + adventure zones + festival)
	var initial_key := "festival" if _festival_bgm_active else ("village_night" if _target_night else "village_day")
	var initial_active_db := BGM_BASE_DB + linear_to_db(clampf(music_volume, 0.001, 1.0))
	for key in ZONE_BGM_PATHS.keys():
		var start_db := initial_active_db if str(key) == initial_key else BGM_SILENT_DB
		var p := _make_bgm_player(str(ZONE_BGM_PATHS[key]), start_db)
		if p != null:
			_bgm_players[str(key)] = p

	_music_box_player = _make_bgm_player(MUSIC_BOX_TIN_NYAN_PATH, BGM_SILENT_DB)
	if _music_box_player != null:
		_music_box_player.stop()


func _make_bgm_player(path: String, initial_db: float) -> AudioStreamPlayer:
	var stream: AudioStream = null
	if ResourceLoader.exists(path):
		stream = load(path)
	elif FileAccess.file_exists(path):
		stream = AudioStreamWAV.load_from_file(path)
	if stream == null:
		return null

	var p := AudioStreamPlayer.new()
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	elif stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		var frame_count := 1
		if wav.format == AudioStreamWAV.FORMAT_16_BITS:
			var bytes_per_frame := 4 if wav.stereo else 2
			@warning_ignore("integer_division")
			frame_count = wav.data.size() / bytes_per_frame
		elif wav.format == AudioStreamWAV.FORMAT_8_BITS:
			var bytes_per_frame := 2 if wav.stereo else 1
			@warning_ignore("integer_division")
			frame_count = wav.data.size() / bytes_per_frame
		elif wav.get_length() > 0.0:
			frame_count = int(round(wav.get_length() * float(wav.mix_rate)))
		wav.loop_end = maxi(1, frame_count)
	p.stream = stream
	p.volume_db = initial_db
	add_child(p)
	p.play()
	return p


func _on_time_updated(_h: float, _phase: String, is_night: bool) -> void:
	_target_night = is_night


func _on_festival_changed(active: bool) -> void:
	_festival_bgm_active = active or FluffSystem.is_any_festival_active()


func _on_nest_guest_invited(_species_id: String) -> void:
	play_nest_guest_bell()


func _on_personal_story_updated(_arc_id: String, stage: int) -> void:
	if stage >= 1:
		play_story_chime()


func _is_inside_nest() -> bool:
	return _indoor_bgm or _current_zone == "nest" or _current_zone == "interior"


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_mute"):
		toggle_mute()


func toggle_mute() -> void:
	muted = not muted
	_sync_sfx_volume()
	var key := "TOAST_MUTED" if muted else "TOAST_UNMUTED"
	EventBus.toast_message.emit(DataRegistry.loc(key))


func set_music_volume(v: float) -> void:
	music_volume = clampf(v, 0.0, 1.0)


func set_ambience_volume(v: float) -> void:
	ambience_volume = clampf(v, 0.0, 1.0)


func set_sfx_volume(v: float) -> void:
	sfx_volume = clampf(v, 0.0, 1.0)
	_sync_sfx_volume()


func set_zone(zone_id: String) -> void:
	var target := zone_id if VALID_ZONES.has(zone_id) else "village"
	if _current_zone == target:
		return
	stop_music_box(false)
	_current_zone = target
	_amb_event_timer = 1.2
	_amb_event_t = _amb_event_dur
	_amb_crackle_timer = 0.35
	_amb_crackle_t = 0.0
	_amb_crackle_dur = 0.0
	_amb_cave_drip_timer = 1.4
	_amb_cave_drip_t = 0.0
	_amb_cave_drip_dur = 0.0
	_amb_motif_timer = 2.6 + _next_amb_rand() * 1.4
	_amb_kettle_timer = 4.2 + _next_amb_rand() * 3.8
	_amb_kettle_t = 10.0
	_amb_kettle_dur = 0.0
	_amb_winter_chime_timer = 3.0 + _next_amb_rand() * 2.2


func get_current_zone() -> String:
	return _current_zone


func export_state() -> Dictionary:
	return {
		"muted": muted,
		"music_volume": music_volume,
		"ambience_volume": ambience_volume,
		"sfx_volume": sfx_volume,
	}


func import_state(data: Dictionary) -> void:
	if data.has("muted"):
		muted = bool(data.get("muted", false))
	if data.has("music_volume"):
		set_music_volume(float(data.get("music_volume", 0.85)))
	if data.has("ambience_volume"):
		set_ambience_volume(float(data.get("ambience_volume", 0.75)))
	if data.has("sfx_volume"):
		set_sfx_volume(float(data.get("sfx_volume", 0.90)))
	_sync_sfx_volume()


func _sync_sfx_volume() -> void:
	if _player == null:
		return
	if muted or sfx_volume <= 0.001:
		_player.volume_db = BGM_SILENT_DB
	else:
		_player.volume_db = SFX_BASE_DB + linear_to_db(clampf(sfx_volume, 0.001, 1.0))


func _get_active_bgm_key() -> String:
	var inside_nest: bool = _is_inside_nest()
	if _current_zone == "village" and _festival_bgm_active and not inside_nest and _bgm_players.has("festival"):
		return "festival"
	if _current_zone == "nest" or _current_zone == "interior":
		return "village_night" if _target_night else "village_day"
	if _current_zone != "village" and _bgm_players.has(_current_zone):
		return _current_zone
	if _current_zone == "sea_grotto" and _bgm_players.has("crystal_shore"):
		return "crystal_shore"
	if _current_zone == "underground_dungeon" or _current_zone == "endless_burrows":
		return "village_night"
	return "village_night" if _target_night else "village_day"


func is_music_box_playing() -> bool:
	return _music_box_active


func start_music_box(track_id: String = "tin_nyan") -> void:
	_music_box_active = true
	_music_box_track_id = track_id
	if not _is_headless:
		# Soft clockwork key wind-up ticks + warm bell glint
		_push_tone(620.0, 520.0, 0.032, 0.09, "tri", 0.0)
		_push_tone(700.0, 580.0, 0.030, 0.085, "tri", 0.055)
		_push_tone(1174.66, 1176.0, 0.24, 0.10, "sine", 0.11)
		if _music_box_player != null:
			_music_box_player.volume_db = BGM_SILENT_DB
			_music_box_player.play(0.0)


func stop_music_box(play_click: bool = false) -> void:
	if not _music_box_active:
		return
	_music_box_active = false
	_music_box_track_id = ""
	if play_click and not _is_headless:
		_push_tone(420.0, 260.0, 0.055, 0.12, "tri")


func toggle_music_box(track_id: String = "tin_nyan") -> bool:
	if _music_box_active:
		stop_music_box(true)
		return false
	start_music_box(track_id)
	return true


func _process(delta: float) -> void:
	if _guest_bell_cd > 0.0:
		_guest_bell_cd = maxf(0.0, _guest_bell_cd - delta)
	if _story_chime_cd > 0.0:
		_story_chime_cd = maxf(0.0, _story_chime_cd - delta)

	if _is_headless:
		return

	# Smoothly crossfade active zone / day-night music; silence BGM completely while music box plays
	if not _bgm_players.is_empty():
		var active_key := _get_active_bgm_key()
		var active_db := BGM_SILENT_DB
		if not _music_box_active and not muted and music_volume > 0.001:
			active_db = BGM_BASE_DB + linear_to_db(clampf(music_volume, 0.001, 1.0))
			if _is_inside_nest() or _current_zone == "school_classroom":
				active_db -= BGM_INDOOR_DUCK_DB
		var fade_spd := 44.0 if _music_box_active else 24.0
		for key in _bgm_players.keys():
			var p := _bgm_players[key] as AudioStreamPlayer
			if p == null:
				continue
			var target_db := active_db if (not _music_box_active and str(key) == active_key) else BGM_SILENT_DB
			p.volume_db = move_toward(p.volume_db, target_db, delta * fade_spd)

	if _music_box_player != null:
		if _music_box_active:
			if not _music_box_player.playing:
				_music_box_player.play(0.0)
			var mb_target_db := BGM_SILENT_DB
			if not muted and music_volume > 0.001:
				mb_target_db = MUSIC_BOX_BASE_DB + linear_to_db(clampf(music_volume, 0.001, 1.0))
			_music_box_player.volume_db = move_toward(_music_box_player.volume_db, mb_target_db, delta * 38.0)
		elif _music_box_player.playing:
			_music_box_player.volume_db = move_toward(_music_box_player.volume_db, BGM_SILENT_DB, delta * 44.0)
			if _music_box_player.volume_db <= BGM_SILENT_DB + 0.5:
				_music_box_player.stop()

	_process_sfx()
	_process_ambience(delta)


func _process_sfx() -> void:
	if _playback == null and _player != null and _player.playing:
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


func _next_amb_rand() -> float:
	_amb_rng = (_amb_rng * 1664525 + 1013904223) & 0x7FFFFFFF
	return float(_amb_rng) / 2147483647.0


func _process_ambience(delta: float) -> void:
	if _amb_playback == null and _amb_player != null and _amb_player.playing:
		_amb_playback = _amb_player.get_stream_playback() as AudioStreamGeneratorPlayback
	if _amb_playback == null:
		return
	var frames_avail := _amb_playback.get_frames_available()
	if frames_avail <= 0:
		return

	var is_inside: bool = _is_inside_nest()
	var target_gain := 0.0 if (muted or ambience_volume <= 0.001) else ambience_volume
	if is_inside:
		target_gain *= 0.62
	if _music_box_active:
		target_gain *= 0.45
	var is_outdoor_zone: bool = not is_inside and _current_zone != "underground_dungeon" and _current_zone != "endless_burrows" and _current_zone != "sea_grotto" and _current_zone != "school_classroom"
	var is_rain: bool = TimeSystem.weather_id == "mushroom_rain" and is_outdoor_zone
	var is_winter_outdoor: bool = TimeSystem.season_id == "winter" and is_outdoor_zone and _current_zone != "dragon_castle" and _current_zone != "magic_marshes"
	_amb_rain_blend = move_toward(_amb_rain_blend, 1.0 if is_rain else 0.0, delta * 0.9)

	# Schedule gentle zone musical motifs (5-9s) & layered cozy procedural texture cues
	if target_gain > 0.001 and not _music_box_active:
		_update_ambient_music_and_layers(delta, is_inside, is_rain, is_winter_outdoor)

	var dt := 1.0 / MIX_RATE
	var zone := _current_zone
	var is_night := _target_night

	for _i in range(frames_avail):
		_amb_gain_smooth = lerpf(_amb_gain_smooth, target_gain, 0.004)
		_amb_t = fmod(_amb_t + dt, 3600.0)

		if _amb_gain_smooth <= 0.0005:
			_amb_playback.push_frame(Vector2.ZERO)
			continue

		var white := _next_amb_rand() * 2.0 - 1.0
		_amb_lp1 = lerpf(_amb_lp1, white, 0.085)
		_amb_lp2 = lerpf(_amb_lp2, _amb_lp1, 0.16)
		_amb_rain_lp = lerpf(_amb_rain_lp, white, 0.34)

		var out := 0.0
		if is_inside:
			# Cozy nest interior: warm hearth glow, soft hearth-fire crackle ticks & occasional gentle kettle hum
			var hearth_glow: float = 0.58 + 0.42 * sin(_amb_t * 1.15) * cos(_amb_t * 0.41)
			out += _amb_lp2 * (0.030 + 0.022 * hearth_glow)
			_amb_crackle_timer -= dt
			if _amb_crackle_timer <= 0.0:
				_amb_crackle_timer = 0.24 + _next_amb_rand() * 1.05
				_amb_crackle_t = 0.0
				_amb_crackle_dur = 0.010 + _next_amb_rand() * 0.015
			if _amb_crackle_t < _amb_crackle_dur:
				var cp: float = _amb_crackle_t / maxf(0.001, _amb_crackle_dur)
				_amb_crackle_t += dt
				var c_env: float = pow(1.0 - cp, 2.7)
				out += (_amb_rain_lp - _amb_lp1) * c_env * 0.12
			_amb_kettle_timer -= dt
			if _amb_kettle_timer <= 0.0:
				_amb_kettle_timer = 7.5 + _next_amb_rand() * 6.0
				_amb_kettle_t = 0.0
				_amb_kettle_dur = 1.55 + _next_amb_rand() * 0.75
				_amb_kettle_freq = 392.0 + _next_amb_rand() * 52.0
				_amb_kettle_phase = 0.0
			if _amb_kettle_t < _amb_kettle_dur:
				var kp: float = _amb_kettle_t / maxf(0.001, _amb_kettle_dur)
				_amb_kettle_t += dt
				var k_env: float = sin(kp * PI) * sin(kp * PI)
				var k_pitch: float = _amb_kettle_freq * (1.0 + 0.018 * sin(kp * TAU * 1.5))
				_amb_kettle_phase = fmod(_amb_kettle_phase + k_pitch * dt, 1.0)
				var k_hum: float = sin(_amb_kettle_phase * TAU) * 0.011 + sin(_amb_kettle_phase * TAU * 1.5) * 0.004
				var k_steam: float = (_amb_rain_lp - _amb_lp1) * 0.012
				out += (k_hum + k_steam) * k_env
		else:
			match zone:
				"crystal_shore":
					# Slow swelling surf wash + faint crystal bell shimmer
					var wave_env := pow(0.5 - 0.5 * cos(_amb_t * 0.52), 1.65)
					var surf := lerpf(_amb_lp2, _amb_lp1, wave_env) * (0.045 + 0.115 * wave_env)
					out += surf
					_amb_event_timer -= dt
					if _amb_event_timer <= 0.0:
						_amb_event_timer = 3.2 + _next_amb_rand() * 3.4
						_amb_event_kind = "crystal"
						_amb_event_t = 0.0
						_amb_event_dur = 0.85
						var notes: Array[float] = [1318.51, 1567.98, 1760.0, 1975.53]
						_amb_event_f0 = notes[int(_next_amb_rand() * 4.0) % 4]
						_amb_event_phase = 0.0
				"sea_grotto":
					# Cozy underwater current swell + rising pearl-bubble plops + soft underwater shell chimes
					var grotto_swell: float = 0.50 + 0.50 * sin(_amb_t * 0.34) * cos(_amb_t * 0.19)
					_amb_cave_hum_phase = fmod(_amb_cave_hum_phase + 92.0 * dt, 1.0)
					var water_bed: float = _amb_lp2 * (0.052 + 0.028 * grotto_swell)
					var sub_current: float = (sin(_amb_cave_hum_phase * TAU) * 0.008 + sin(_amb_cave_hum_phase * TAU * 1.5) * 0.004) * (0.65 + 0.35 * grotto_swell)
					out += water_bed + sub_current
					_amb_cave_drip_timer -= dt
					if _amb_cave_drip_timer <= 0.0:
						_amb_cave_drip_timer = 0.85 + _next_amb_rand() * 1.45
						_amb_cave_drip_t = 0.0
						_amb_cave_drip_dur = 0.34
						_amb_cave_drip_freq = 360.0 + _next_amb_rand() * 280.0
						_amb_cave_drip_phase = 0.0
					if _amb_cave_drip_t < _amb_cave_drip_dur:
						var bp: float = _amb_cave_drip_t / maxf(0.001, _amb_cave_drip_dur)
						_amb_cave_drip_t += dt
						var bub_env: float = 0.0
						var bub_pitch: float = _amb_cave_drip_freq
						if bp < 0.36:
							var b1: float = bp / 0.36
							bub_env = sin(b1 * PI) * 0.030
							bub_pitch = _amb_cave_drip_freq * (1.0 + 0.82 * b1 * b1)
						elif bp >= 0.46 and bp < 0.86:
							var b2: float = (bp - 0.46) / 0.40
							bub_env = sin(b2 * PI) * 0.020
							bub_pitch = _amb_cave_drip_freq * (1.28 + 0.72 * b2 * b2)
						if bub_env > 0.0001:
							_amb_cave_drip_phase = fmod(_amb_cave_drip_phase + bub_pitch * dt, 1.0)
							out += sin(_amb_cave_drip_phase * TAU) * bub_env
					_amb_event_timer -= dt
					if _amb_event_timer <= 0.0:
						_amb_event_timer = 3.1 + _next_amb_rand() * 3.0
						_amb_event_kind = "sea_bubble_chime"
						_amb_event_t = 0.0
						_amb_event_dur = 1.05
						var sea_notes: Array[float] = [783.99, 987.77, 1174.66, 1318.51, 1567.98]
						_amb_event_f0 = sea_notes[int(_next_amb_rand() * float(sea_notes.size())) % sea_notes.size()]
						_amb_event_phase = 0.0
				"bramble_thicket":
					# Deep leafy rustle + rare distant soft owl-coo two-tone
					var gust := 0.45 + 0.55 * sin(_amb_t * 0.38) * sin(_amb_t * 0.17)
					var rustle := (_amb_lp1 - _amb_lp2) * (0.085 * gust) + _amb_lp2 * 0.035
					out += rustle
					_amb_event_timer -= dt
					if _amb_event_timer <= 0.0:
						_amb_event_timer = 5.5 + _next_amb_rand() * 4.5
						_amb_event_kind = "owl"
						_amb_event_t = 0.0
						_amb_event_dur = 0.72
						_amb_event_f0 = 392.0 + _next_amb_rand() * 28.0
						_amb_event_phase = 0.0
				"magic_marshes":
					# Humid marsh breeze + soft firefly harmonic shimmer
					var swell := 0.6 + 0.4 * sin(_amb_t * 0.33)
					out += _amb_lp2 * (0.065 * swell)
					_amb_event_timer -= dt
					if _amb_event_timer <= 0.0:
						_amb_event_timer = 2.6 + _next_amb_rand() * 2.4
						_amb_event_kind = "firefly"
						_amb_event_t = 0.0
						_amb_event_dur = 0.78
						var notes: Array[float] = [659.25, 739.99, 987.77, 1108.73]
						_amb_event_f0 = notes[int(_next_amb_rand() * 4.0) % 4]
						_amb_event_phase = 0.0
				"snow_peaks":
					# Airy mountain wind whistle + crisp frost chime sparkles
					var gust := 0.5 + 0.5 * sin(_amb_t * 0.42)
					var whistle_f := 480.0 + 75.0 * sin(_amb_t * 0.29)
					_amb_event_f1 = fmod(_amb_event_f1 + whistle_f * dt, 1.0)
					out += _amb_lp1 * (0.04 + 0.055 * gust) + sin(_amb_event_f1 * TAU) * (0.012 * gust)
					_amb_event_timer -= dt
					if _amb_event_timer <= 0.0:
						_amb_event_timer = 2.4 + _next_amb_rand() * 2.8
						_amb_event_kind = "frost"
						_amb_event_t = 0.0
						_amb_event_dur = 0.55
						var notes: Array[float] = [1760.0, 2093.0, 2349.32, 2637.02]
						_amb_event_f0 = notes[int(_next_amb_rand() * 4.0) % 4]
						_amb_event_phase = 0.0
				"dragon_castle":
					# Cozy hearth fireplace glow + soft wood crackles + occasional crystalline ice-chime bells
					var hearth_flicker := 0.55 + 0.45 * sin(_amb_t * 1.25) * cos(_amb_t * 0.43)
					out += _amb_lp2 * (0.048 + 0.032 * hearth_flicker)
					_amb_crackle_timer -= dt
					if _amb_crackle_timer <= 0.0:
						_amb_crackle_timer = 0.28 + _next_amb_rand() * 1.15
						_amb_crackle_t = 0.0
						_amb_crackle_dur = 0.014 + _next_amb_rand() * 0.016
					if _amb_crackle_t < _amb_crackle_dur:
						var cp := _amb_crackle_t / maxf(0.001, _amb_crackle_dur)
						_amb_crackle_t += dt
						var c_env := pow(1.0 - cp, 2.8)
						var crackle_smp := (_amb_rain_lp - _amb_lp1) * c_env * 0.14
						out += crackle_smp
					_amb_event_timer -= dt
					if _amb_event_timer <= 0.0:
						_amb_event_timer = 4.2 + _next_amb_rand() * 3.8
						_amb_event_kind = ""
						_amb_event_t = 0.0
						_amb_event_dur = 0.0
						var castle_notes: Array[float] = [1046.50, 1318.51, 1479.98, 1567.98, 1975.53]
						var chime_f: float = castle_notes[int(_next_amb_rand() * float(castle_notes.size())) % castle_notes.size()]
						if target_gain > 0.01:
							_push_tone(chime_f, chime_f * 1.003, 0.72, 0.055 * target_gain, "sine", 0.0)
							_push_tone(chime_f * 2.0, chime_f * 2.004, 0.44, 0.020 * target_gain, "sine", 0.045)
				"underground_dungeon":
					# Gentle low subterranean resonance + random echoing water droplets + soft crystal chimes
					var cave_swell := 0.55 + 0.45 * sin(_amb_t * 0.23)
					_amb_cave_hum_phase = fmod(_amb_cave_hum_phase + 74.0 * dt, 1.0)
					var sub_hum := (sin(_amb_cave_hum_phase * TAU) * 0.010 + sin(_amb_cave_hum_phase * TAU * 1.5) * 0.005) * cave_swell
					out += _amb_lp2 * (0.038 + 0.016 * cave_swell) + sub_hum
					_amb_cave_drip_timer -= dt
					if _amb_cave_drip_timer <= 0.0:
						_amb_cave_drip_timer = 1.9 + _next_amb_rand() * 2.8
						_amb_cave_drip_t = 0.0
						_amb_cave_drip_dur = 0.52
						_amb_cave_drip_freq = 760.0 + _next_amb_rand() * 520.0
						_amb_cave_drip_phase = 0.0
					if _amb_cave_drip_t < _amb_cave_drip_dur:
						var dp := _amb_cave_drip_t / maxf(0.001, _amb_cave_drip_dur)
						_amb_cave_drip_t += dt
						var drip_env := 0.0
						var drip_pitch := _amb_cave_drip_freq
						if dp < 0.14:
							var sub_d := dp / 0.14
							drip_env = sin(minf(sub_d * 5.0, 1.0) * PI * 0.5) * pow(1.0 - sub_d, 2.0) * 0.036
							drip_pitch = _amb_cave_drip_freq * (1.0 + 0.42 * sub_d)
						elif dp >= 0.28 and dp < 0.44:
							var sub_e1 := (dp - 0.28) / 0.16
							drip_env = sin(minf(sub_e1 * 4.0, 1.0) * PI * 0.5) * pow(1.0 - sub_e1, 2.1) * 0.016
							drip_pitch = _amb_cave_drip_freq * (1.04 + 0.28 * sub_e1)
						elif dp >= 0.58 and dp < 0.78:
							var sub_e2 := (dp - 0.58) / 0.20
							drip_env = sin(minf(sub_e2 * 4.0, 1.0) * PI * 0.5) * pow(1.0 - sub_e2, 2.2) * 0.007
							drip_pitch = _amb_cave_drip_freq * (1.06 + 0.20 * sub_e2)
						if drip_env > 0.0001:
							_amb_cave_drip_phase = fmod(_amb_cave_drip_phase + drip_pitch * dt, 1.0)
							out += sin(_amb_cave_drip_phase * TAU) * drip_env
					_amb_event_timer -= dt
					if _amb_event_timer <= 0.0:
						_amb_event_timer = 3.8 + _next_amb_rand() * 3.6
						_amb_event_kind = "cave_crystal"
						_amb_event_t = 0.0
						_amb_event_dur = 1.15
						var cave_notes: Array[float] = [880.0, 1046.50, 1174.66, 1318.51, 1567.98]
						_amb_event_f0 = cave_notes[int(_next_amb_rand() * float(cave_notes.size())) % cave_notes.size()]
						_amb_event_phase = 0.0
				"endless_burrows":
					# Deep resonant subterranean wind + crystalline harmonic echoes
					var abyss_swell: float = 0.50 + 0.50 * sin(_amb_t * 0.19) * cos(_amb_t * 0.11)
					_amb_cave_hum_phase = fmod(_amb_cave_hum_phase + 62.0 * dt, 1.0)
					var deep_wind: float = _amb_lp2 * (0.044 + 0.030 * abyss_swell) + (_amb_lp1 - _amb_lp2) * (0.016 * abyss_swell)
					var sub_drone: float = (sin(_amb_cave_hum_phase * TAU) * 0.011 + sin(_amb_cave_hum_phase * TAU * 1.5) * 0.006 + sin(_amb_cave_hum_phase * TAU * 2.0) * 0.003) * (0.60 + 0.40 * abyss_swell)
					out += deep_wind + sub_drone
					_amb_event_timer -= dt
					if _amb_event_timer <= 0.0:
						_amb_event_timer = 2.9 + _next_amb_rand() * 3.2
						_amb_event_kind = "burrow_crystal_echo"
						_amb_event_t = 0.0
						_amb_event_dur = 1.65
						_amb_event_f0 = BURROW_CRYSTAL_NOTES[int(_next_amb_rand() * float(BURROW_CRYSTAL_NOTES.size())) % BURROW_CRYSTAL_NOTES.size()]
						_amb_event_phase = 0.0
				"human_edge":
					# Pastoral twilight breeze + distant evening cricket / chatty magpie chirp
					var edge_breeze: float = 0.50 + 0.50 * sin(_amb_t * 0.36) * cos(_amb_t * 0.17)
					out += _amb_lp2 * (0.048 * edge_breeze) + (_amb_lp1 - _amb_lp2) * (0.022 * edge_breeze)
					_amb_event_timer -= dt
					if _amb_event_timer <= 0.0:
						_amb_event_t = 0.0
						_amb_event_phase = 0.0
						if is_night or _next_amb_rand() < 0.52:
							_amb_event_timer = 1.9 + _next_amb_rand() * 2.2
							_amb_event_kind = "cricket"
							_amb_event_dur = 0.42
							_amb_event_f0 = 3650.0 + _next_amb_rand() * 260.0
						else:
							_amb_event_timer = 3.2 + _next_amb_rand() * 3.6
							_amb_event_kind = "magpie"
							_amb_event_dur = 0.46
							_amb_event_f0 = 1680.0 + _next_amb_rand() * 260.0
				"school_classroom":
					# Soft quiet indoor warmth: faint room air, cozy wooden resonance & distant gentle tick
					var room_sway: float = 0.78 + 0.22 * sin(_amb_t * 0.27)
					_amb_cave_hum_phase = fmod(_amb_cave_hum_phase + 110.0 * dt, 1.0)
					out += _amb_lp2 * (0.018 * room_sway) + sin(_amb_cave_hum_phase * TAU) * 0.0028 * room_sway
					_amb_event_timer -= dt
					if _amb_event_timer <= 0.0:
						_amb_event_timer = 3.6 + _next_amb_rand() * 3.4
						_amb_event_kind = "classroom_warmth"
						_amb_event_t = 0.0
						_amb_event_dur = 0.16
						_amb_event_f0 = 520.0 + _next_amb_rand() * 140.0
						_amb_event_phase = 0.0
				_:
					# Village: soft meadow breeze + gentle bird chirp (day) or cricket pulse (night)
					var breeze := 0.55 + 0.45 * sin(_amb_t * 0.44)
					out += _amb_lp2 * (0.058 * breeze)
					_amb_event_timer -= dt
					if _amb_event_timer <= 0.0:
						_amb_event_t = 0.0
						_amb_event_phase = 0.0
						if is_night:
							_amb_event_timer = 1.6 + _next_amb_rand() * 1.6
							_amb_event_kind = "cricket"
							_amb_event_dur = 0.44
							_amb_event_f0 = 3750.0 + _next_amb_rand() * 250.0
						else:
							_amb_event_timer = 3.4 + _next_amb_rand() * 3.8
							_amb_event_kind = "bird"
							_amb_event_dur = 0.28
							_amb_event_f0 = 1320.0 + _next_amb_rand() * 260.0

		# Render active zone detail voice (suppressed inside cozy nest)
		if not is_inside and _amb_event_t < _amb_event_dur:
			var p := _amb_event_t / _amb_event_dur
			_amb_event_t += dt
			match _amb_event_kind:
				"bird":
					# Gentle two-chirp overtone
					var sub := fmod(p * 2.0, 1.0)
					var env := sin(sub * PI) * (1.0 - p * 0.35)
					var freq := _amb_event_f0 * (1.0 + 0.28 * sub)
					_amb_event_phase = fmod(_amb_event_phase + freq * dt, 1.0)
					out += (sin(_amb_event_phase * TAU) + 0.25 * sin(_amb_event_phase * TAU * 2.0)) * env * 0.028
				"cricket":
					var pulse := maxf(0.0, sin(p * PI * 6.0))
					var env := sin(p * PI) * pulse
					_amb_event_phase = fmod(_amb_event_phase + _amb_event_f0 * dt, 1.0)
					out += sin(_amb_event_phase * TAU) * env * 0.016
				"crystal":
					var env := sin(minf(p * 12.0, 1.0) * PI * 0.5) * pow(1.0 - p, 2.2)
					_amb_event_phase = fmod(_amb_event_phase + _amb_event_f0 * dt, 1.0)
					out += (sin(_amb_event_phase * TAU) * 0.7 + sin(_amb_event_phase * TAU * 1.5) * 0.3) * env * 0.022
				"sea_bubble_chime":
					var env: float = sin(minf(p * 10.0, 1.0) * PI * 0.5) * pow(1.0 - p, 2.0)
					var shimmer_f: float = _amb_event_f0 * (1.0 + 0.015 * sin(p * TAU * 2.5))
					_amb_event_phase = fmod(_amb_event_phase + shimmer_f * dt, 1.0)
					out += (sin(_amb_event_phase * TAU) * 0.74 + sin(_amb_event_phase * TAU * 1.5) * 0.26) * env * 0.020
				"owl":
					# Soft two-note coo: first short coo, gap, longer coo
					var coo_env := 0.0
					var coo_f := _amb_event_f0
					if p < 0.28:
						coo_env = sin((p / 0.28) * PI)
					elif p > 0.44:
						var q := (p - 0.44) / 0.56
						coo_env = sin(q * PI)
						coo_f *= (1.0 - 0.11 * q)
					_amb_event_phase = fmod(_amb_event_phase + coo_f * dt, 1.0)
					out += sin(_amb_event_phase * TAU) * coo_env * 0.036
				"firefly":
					var env := sin(p * PI) * sin(p * PI)
					_amb_event_phase = fmod(_amb_event_phase + _amb_event_f0 * dt, 1.0)
					out += (sin(_amb_event_phase * TAU) * 0.75 + sin(_amb_event_phase * TAU * 1.5) * 0.25) * env * 0.024
				"frost":
					var env := sin(minf(p * 16.0, 1.0) * PI * 0.5) * pow(1.0 - p, 2.4)
					_amb_event_phase = fmod(_amb_event_phase + _amb_event_f0 * dt, 1.0)
					out += sin(_amb_event_phase * TAU) * env * 0.022
				"cave_crystal":
					var env := sin(minf(p * 10.0, 1.0) * PI * 0.5) * pow(1.0 - p, 2.1)
					_amb_event_phase = fmod(_amb_event_phase + _amb_event_f0 * dt, 1.0)
					out += (sin(_amb_event_phase * TAU) * 0.65 + sin(_amb_event_phase * TAU * 1.5) * 0.20 + sin(_amb_event_phase * TAU * 2.0) * 0.15) * env * 0.024
				"burrow_crystal_echo":
					var echo_env: float = 0.0
					var echo_freq: float = _amb_event_f0
					if p < 0.34:
						var sub1: float = p / 0.34
						echo_env = sin(minf(sub1 * 9.0, 1.0) * PI * 0.5) * pow(1.0 - sub1, 1.9) * 0.024
					elif p >= 0.36 and p < 0.68:
						var sub2: float = (p - 0.36) / 0.32
						echo_env = sin(minf(sub2 * 8.0, 1.0) * PI * 0.5) * pow(1.0 - sub2, 2.0) * 0.014
						echo_freq = _amb_event_f0 * 1.003
					elif p >= 0.68:
						var sub3: float = (p - 0.68) / 0.32
						echo_env = sin(minf(sub3 * 7.0, 1.0) * PI * 0.5) * pow(1.0 - sub3, 2.2) * 0.007
						echo_freq = _amb_event_f0 * 1.5
					if echo_env > 0.0001:
						_amb_event_phase = fmod(_amb_event_phase + echo_freq * dt, 1.0)
						out += (sin(_amb_event_phase * TAU) * 0.62 + sin(_amb_event_phase * TAU * 1.5) * 0.24 + sin(_amb_event_phase * TAU * 2.0) * 0.14) * echo_env
				"magpie":
					# Distant cheerful three-syllable magpie chatter chirp
					var sub_m: float = fmod(p * 3.0, 1.0)
					var env_m: float = sin(sub_m * PI) * (1.0 - p * 0.28)
					var freq_m: float = _amb_event_f0 * (1.08 - 0.24 * sub_m)
					_amb_event_phase = fmod(_amb_event_phase + freq_m * dt, 1.0)
					out += (sin(_amb_event_phase * TAU) * 0.72 + sin(_amb_event_phase * TAU * 2.0) * 0.28) * env_m * 0.022
				"classroom_warmth":
					# Ultra-soft cozy wooden wall-clock tick / quiet indoor study warmth
					var env_c: float = sin(minf(p * 14.0, 1.0) * PI * 0.5) * pow(1.0 - p, 3.2)
					_amb_event_phase = fmod(_amb_event_phase + _amb_event_f0 * dt, 1.0)
					out += sin(_amb_event_phase * TAU) * env_c * 0.010

		# Mushroom rain gentle soft patter texture
		if _amb_rain_blend > 0.005:
			var rain_tex := (_amb_rain_lp - _amb_lp1) * 0.07 + _amb_lp2 * 0.03
			_amb_drop_timer -= dt
			if _amb_drop_timer <= 0.0:
				_amb_drop_timer = 0.09 + _next_amb_rand() * 0.24
				_amb_drop_t = 0.0
				_amb_drop_dur = 0.032
				_amb_drop_freq = 620.0 + _next_amb_rand() * 520.0
				_amb_drop_phase = 0.0
			var drop_smp := 0.0
			if _amb_drop_t < _amb_drop_dur:
				var dp := _amb_drop_t / _amb_drop_dur
				_amb_drop_t += dt
				_amb_drop_phase = fmod(_amb_drop_phase + (_amb_drop_freq * (1.0 + 0.3 * dp)) * dt, 1.0)
				drop_smp = sin(_amb_drop_phase * TAU) * pow(1.0 - dp, 2.2) * 0.032
			out += (rain_tex + drop_smp) * _amb_rain_blend

		# Render polyphonic zone musical motifs & delicate ambient texture voices
		if not _amb_voices.is_empty():
			for av_idx in range(_amb_voices.size() - 1, -1, -1):
				var av: Dictionary = _amb_voices[av_idx]
				var dly: float = float(av.get("delay", 0.0))
				if dly > 0.0:
					av["delay"] = dly - dt
					continue
				var t_v: float = float(av["t"])
				var dur_v: float = float(av["dur"])
				if t_v >= dur_v:
					_amb_voices.remove_at(av_idx)
					continue
				var prog: float = t_v / dur_v
				var freq_v: float = lerpf(float(av["f0"]), float(av["f1"]), prog)
				var phase_v: float = float(av["phase"]) + freq_v * dt
				av["phase"] = fmod(phase_v, 1.0)
				av["t"] = t_v + dt
				var shape_v: String = str(av.get("shape", "sine"))
				var env_v: float = sin(minf(prog * 10.0, 1.0) * PI * 0.5) * pow(1.0 - prog, 2.0)
				var wave_v: float = sin(phase_v * TAU)
				if shape_v == "tri":
					wave_v = 4.0 * absf(phase_v - 0.5) - 1.0
				elif shape_v == "harp":
					env_v = sin(minf(prog * 16.0, 1.0) * PI * 0.5) * pow(1.0 - prog, 2.3)
					wave_v = sin(phase_v * TAU) * 0.76 + sin(phase_v * TAU * 2.0) * 0.20 * (1.0 - prog) + (4.0 * absf(phase_v - 0.5) - 1.0) * 0.08
				elif shape_v == "celesta":
					env_v = sin(minf(prog * 18.0, 1.0) * PI * 0.5) * pow(1.0 - prog, 2.5)
					wave_v = sin(phase_v * TAU) * 0.72 + sin(phase_v * TAU * 2.0) * 0.20 + sin(phase_v * TAU * 3.0) * 0.08 * (1.0 - prog)
				elif shape_v == "marimba":
					env_v = sin(minf(prog * 22.0, 1.0) * PI * 0.5) * pow(1.0 - prog, 3.0)
					wave_v = sin(phase_v * TAU) * 0.82 + sin(phase_v * TAU * 4.0) * 0.18 * pow(1.0 - prog, 4.0)
				elif shape_v == "bell":
					env_v = sin(minf(prog * 20.0, 1.0) * PI * 0.5) * pow(1.0 - prog, 2.6)
					wave_v = sin(phase_v * TAU) * 0.68 + sin(phase_v * TAU * 2.0) * 0.20 + sin(phase_v * TAU * 2.756) * 0.12 * (1.0 - prog)
				out += wave_v * env_v * float(av["gain"])

		var final_smp := clampf(out * _amb_gain_smooth, -0.55, 0.55)
		_amb_playback.push_frame(Vector2(final_smp, final_smp))


func _push_amb_tone(f0: float, f1: float, dur: float, gain: float = 0.025, shape: String = "sine", delay: float = 0.0) -> void:
	if _is_headless or muted or ambience_volume <= 0.001:
		return
	if _amb_voices.size() >= MAX_AMB_VOICES:
		_amb_voices.remove_at(0)
	_amb_voices.append({
		"f0": f0,
		"f1": f1,
		"dur": maxf(0.02, dur),
		"gain": gain,
		"shape": shape,
		"t": 0.0,
		"phase": 0.0,
		"delay": maxf(0.0, delay),
	})


func _update_ambient_music_and_layers(delta: float, is_inside: bool, is_rain: bool, is_winter_outdoor: bool) -> void:
	# 1. Zone-specific gentle pentatonic musical motifs (spaced gracefully every 5-9s)
	var zone: String = _current_zone
	var has_motif: bool = (not is_inside) and (
		zone == "dragon_castle"
		or zone == "magic_marshes"
		or zone == "underground_dungeon"
		or zone == "endless_burrows"
		or zone == "snow_peaks"
		or is_winter_outdoor
	)
	if has_motif:
		_amb_motif_timer -= delta
		if _amb_motif_timer <= 0.0:
			_amb_motif_timer = 5.0 + _next_amb_rand() * 4.0
			_amb_motif_phrase_idx = (_amb_motif_phrase_idx + 1) % 4
			if zone == "dragon_castle":
				# Crystalline frost-harp & celesta high arpeggios (C5, E5, G5, B5, D6)
				var pat_c: Array[int] = [0, 1, 2, 4]
				if _amb_motif_phrase_idx % 2 != 0:
					pat_c = [0, 2, 3, 4, 2]
				for i in range(pat_c.size()):
					var f: float = MOTIF_CASTLE_NOTES[pat_c[i] % MOTIF_CASTLE_NOTES.size()]
					var dly: float = float(i) * 0.175
					_push_amb_tone(f, f * 1.002, 0.85, 0.026, "harp", dly)
					_push_amb_tone(f * 2.0, f * 2.003, 0.62, 0.011, "celesta", dly + 0.03)
			elif zone == "magic_marshes":
				# Warm mystical wooden marimba & hollow flute echoes (D4, F4, A4, C5, E5)
				var pat_m: Array[int] = [0, 2, 3, 4]
				if _amb_motif_phrase_idx % 2 != 0:
					pat_m = [1, 2, 4, 2]
				for i in range(pat_m.size()):
					var f: float = MOTIF_MARSH_NOTES[pat_m[i] % MOTIF_MARSH_NOTES.size()]
					var dly: float = float(i) * 0.21
					_push_amb_tone(f, f * 0.998, 0.34, 0.032, "marimba", dly)
				var flute_f: float = MOTIF_MARSH_NOTES[(pat_m[pat_m.size() - 1] + 1) % MOTIF_MARSH_NOTES.size()]
				_push_amb_tone(flute_f * 0.994, flute_f * 1.004, 0.88, 0.020, "sine", 0.56)
				_push_amb_tone(flute_f * 2.0, flute_f * 2.005, 0.68, 0.006, "tri", 0.59)
			elif zone == "underground_dungeon" or zone == "endless_burrows":
				# Echoing glassy cave music-box droplets (A4, C5, E5, G5)
				var pat_u: Array[int] = [0, 1, 2, 3]
				if _amb_motif_phrase_idx % 2 != 0:
					pat_u = [2, 1, 3, 0]
				for i in range(pat_u.size()):
					var f: float = MOTIF_CAVE_NOTES[pat_u[i] % MOTIF_CAVE_NOTES.size()]
					var dly: float = float(i) * 0.24
					_push_amb_tone(f, f * 1.001, 0.72, 0.024, "celesta", dly)
					_push_amb_tone(f * 1.003, f * 1.004, 0.58, 0.010, "sine", dly + 0.34)
			elif zone == "snow_peaks" or is_winter_outdoor:
				# Twinkling winter sleigh-bell / glockenspiel sparkles (G5, B5, D6, F#6)
				var pat_w: Array[int] = [0, 1, 2, 3]
				if _amb_motif_phrase_idx % 2 != 0:
					pat_w = [2, 3, 1, 0]
				for i in range(pat_w.size()):
					var f: float = MOTIF_WINTER_NOTES[pat_w[i] % MOTIF_WINTER_NOTES.size()]
					var dly: float = float(i) * 0.145
					_push_amb_tone(f, f * 1.002, 0.66, 0.020, "bell", dly)

	# 2. Soft delicate raindrop plinks when rain is active outdoors
	if is_rain:
		_amb_rain_plink_timer -= delta
		if _amb_rain_plink_timer <= 0.0:
			_amb_rain_plink_timer = 0.52 + _next_amb_rand() * 1.05
			var rain_notes: Array[float] = [880.0, 1046.50, 1174.66, 1318.51, 1567.98]
			var rf: float = rain_notes[int(_next_amb_rand() * float(rain_notes.size())) % rain_notes.size()]
			_push_amb_tone(rf * 0.96, rf * 1.14, 0.14, 0.016, "sine", 0.0)
			if _next_amb_rand() < 0.42:
				_push_amb_tone(rf * 1.25, rf * 1.42, 0.11, 0.010, "sine", 0.09)

	# 3. Airy soft wind-chime shimmer during Winter outdoors
	if is_winter_outdoor:
		_amb_winter_chime_timer -= delta
		if _amb_winter_chime_timer <= 0.0:
			_amb_winter_chime_timer = 3.8 + _next_amb_rand() * 3.4
			var base_idx: int = int(_next_amb_rand() * float(MOTIF_WINTER_NOTES.size())) % MOTIF_WINTER_NOTES.size()
			var f1: float = MOTIF_WINTER_NOTES[base_idx]
			var f2: float = MOTIF_WINTER_NOTES[(base_idx + 1) % MOTIF_WINTER_NOTES.size()]
			_push_amb_tone(f1, f1 * 1.003, 0.78, 0.014, "celesta", 0.0)
			_push_amb_tone(f2, f2 * 1.003, 0.68, 0.012, "bell", 0.11)


func _push_tone(f0: float, f1: float, dur: float, gain: float = 0.22, shape: String = "sine", delay: float = 0.0) -> void:
	if _is_headless or muted or sfx_volume <= 0.001:
		return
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


func play_chirp(species_id: String) -> void:
	match species_id:
		"snezhik":
			_push_tone(780.0, 1080.0, 0.11, 0.18, "sine")
		"royal_popuh":
			_push_tone(460.0, 590.0, 0.14, 0.22, "tri")
		"earth_popuh":
			_push_tone(470.0, 620.0, 0.13, 0.20, "tri")
		"midnight_popuh":
			_push_tone(740.0, 990.0, 0.13, 0.17, "sine")
		"gribunchik":
			_push_tone(580.0, 820.0, 0.12, 0.19, "sine")
		"suetun":
			_push_tone(720.0, 980.0, 0.075, 0.17, "sine", 0.0)
			_push_tone(860.0, 1120.0, 0.085, 0.15, "sine", 0.065)
		"vnimun":
			_push_tone(420.0, 510.0, 0.17, 0.17, "tri", 0.0)
			_push_tone(510.0, 560.0, 0.15, 0.11, "sine", 0.09)
		"veseluh":
			_push_tone(640.0, 880.0, 0.08, 0.17, "sine", 0.0)
			_push_tone(880.0, 1174.66, 0.11, 0.16, "tri", 0.075)
		"star_snezhik":
			_push_tone(987.77, 1318.51, 0.14, 0.15, "sine", 0.0)
			_push_tone(1567.98, 1975.53, 0.16, 0.10, "sine", 0.055)
		"super_snezh":
			_push_tone(587.33, 783.99, 0.085, 0.18, "tri", 0.0)
			_push_tone(783.99, 1046.50, 0.12, 0.18, "sine", 0.08)
		"sea_popuh":
			_push_tone(480.0, 960.0, 0.08, 0.18, "sine", 0.0)
			_push_tone(680.0, 1320.0, 0.095, 0.16, "sine", 0.065)
			_push_tone(1174.66, 1567.98, 0.15, 0.11, "sine", 0.12)
		"agent_puhpuher":
			_push_tone(520.0, 440.0, 0.11, 0.18, "tri", 0.0)
			_push_tone(440.0, 620.0, 0.13, 0.16, "sine", 0.10)
		"trepuh_state", "wild_trepuh", "bramble_trepuh", "plum_trepuh", "labyrinth_trepuh_king":
			_push_tone(230.0, 175.0, 0.16, 0.20, "rasp")
		_:
			_push_tone(640.0, 880.0, 0.11, 0.20, "sine")


func play_berry_pick() -> void:
	_push_tone(523.25, 523.25, 0.08, 0.18, "sine")
	_push_tone(659.25, 659.25, 0.10, 0.15, "sine")


func play_wash_splash() -> void:
	_push_tone(440.0, 620.0, 0.10, 0.16, "sine")
	_push_tone(587.33, 880.0, 0.14, 0.14, "sine")


func play_celebrate_chord() -> void:
	for freq in [523.25, 659.25, 783.99, 987.77]:
		_push_tone(freq, freq * 1.005, 0.34, 0.14, "sine")


func play_ui_click() -> void:
	_push_tone(540.0, 680.0, 0.055, 0.11, "tri")


func play_page_turn() -> void:
	_push_tone(360.0, 520.0, 0.075, 0.09, "sine")
	_push_tone(620.0, 740.0, 0.065, 0.07, "sine")


func play_camera_shutter() -> void:
	# Crisp mechanical two-click shutter + bright confirmation sparkle
	_push_tone(1480.0, 420.0, 0.024, 0.24, "tri", 0.0)
	_push_tone(220.0, 110.0, 0.028, 0.16, "rasp", 0.0)
	_push_tone(1780.0, 560.0, 0.022, 0.22, "tri", 0.045)
	_push_tone(1046.5, 1318.51, 0.11, 0.14, "sine", 0.095)
	_push_tone(1567.98, 1567.98, 0.14, 0.11, "sine", 0.125)


func play_flute_note(freq: float, dur: float = 0.34, gain: float = 0.20) -> void:
	# Warm airy woodland ocarina/flute tone (sine fundamental + soft octave triangle harmonic)
	_push_tone(freq * 0.992, freq * 1.004, dur, gain, "sine", 0.0)
	_push_tone(freq * 2.0, freq * 2.008, dur * 0.72, gain * 0.24, "tri", 0.015)


func play_flute_melody(freqs: Array, step: float = 0.13) -> void:
	for i in range(freqs.size()):
		var f := float(freqs[i])
		var d := float(i) * step
		_push_tone(f * 0.994, f * 1.004, 0.30, 0.17, "sine", d)
		_push_tone(f * 2.0, f * 2.006, 0.22, 0.045, "tri", d + 0.01)


func play_bubble_pop() -> void:
	_push_tone(520.0, 1380.0, 0.065, 0.16, "sine", 0.0)


func play_boing() -> void:
	_push_tone(190.0, 560.0, 0.18, 0.22, "tri", 0.0)
	_push_tone(420.0, 720.0, 0.14, 0.14, "sine", 0.09)


func play_pickup() -> void:
	# Light crisp ascending chime for harvesting crops & picking up yard/nest decor
	_push_tone(587.33, 659.25, 0.065, 0.16, "sine", 0.0)
	_push_tone(880.0, 1046.50, 0.095, 0.14, "tri", 0.042)


func play_cauldron_bubble() -> void:
	# Warm liquid plop-bubble tones for cauldron brewing & cozy kitchen pots
	_push_tone(240.0, 560.0, 0.09, 0.17, "sine", 0.0)
	_push_tone(340.0, 740.0, 0.075, 0.12, "sine", 0.075)
	_push_tone(290.0, 480.0, 0.06, 0.08, "tri", 0.14)


func play_purr() -> void:
	# Soft cozy low Popushok purr rumble
	_push_tone(92.0, 104.0, 0.22, 0.15, "tri", 0.0)
	_push_tone(138.0, 146.0, 0.20, 0.09, "sine", 0.02)
	_push_tone(100.0, 88.0, 0.24, 0.14, "tri", 0.20)
	_push_tone(142.0, 128.0, 0.20, 0.08, "sine", 0.22)


func play_coronation_fanfare() -> void:
	# Warm fairytale Cmaj9 harp & celesta arpeggio fanfare for the Royal Coronation
	_push_tone(261.63, 262.2, 0.95, 0.11, "tri", 0.0)
	_push_tone(392.00, 392.8, 0.90, 0.09, "sine", 0.05)
	var arp: Array[float] = [523.25, 659.25, 783.99, 987.77, 1174.66, 1318.51, 1567.98]
	for i in range(arp.size()):
		var freq: float = arp[i]
		var dly: float = 0.04 + float(i) * 0.085
		_push_tone(freq, freq * 1.003, 0.58, 0.105, "sine", dly)
		_push_tone(freq * 2.0, freq * 2.005, 0.34, 0.032, "tri", dly + 0.015)
	# Final shimmering Golden Crown bloom chord
	_push_tone(1046.50, 1048.0, 0.85, 0.095, "sine", 0.66)
	_push_tone(1318.51, 1320.0, 0.85, 0.085, "sine", 0.69)
	_push_tone(1567.98, 1570.0, 0.90, 0.080, "sine", 0.72)
	_push_tone(1975.53, 1978.0, 0.95, 0.065, "sine", 0.76)


func play_orchestra_note(note_idx: int, voice_id: String = "royal_flute", duration: float = 0.42) -> void:
	# Interactive "Оркестр Попухово" choir/instrument note across C5..C6 with 5 cozy 16-bit voices
	var safe_idx: int = clampi(note_idx, 0, ORCHESTRA_NOTES.size() - 1)
	var freq: float = ORCHESTRA_NOTES[safe_idx]
	var dur: float = maxf(0.08, duration)
	match voice_id:
		"snezhik_bells":
			# Crystalline celesta chime + sparkling bell overtones & soft frost echo
			_push_tone(freq, freq * 1.002, dur * 1.25, 0.16, "sine", 0.0)
			_push_tone(freq * 2.0, freq * 2.004, dur * 0.85, 0.075, "sine", 0.005)
			_push_tone(freq * 3.0, freq * 3.005, dur * 0.42, 0.036, "sine", 0.0)
			_push_tone(freq * 2.0, freq * 2.003, dur * 0.65, 0.032, "sine", 0.065)
		"mint_ocarina":
			# Breezy wooden whistle with playful upward scoop and airy third partial
			_push_tone(freq * 0.978, freq * 1.002, dur * 0.95, 0.17, "tri", 0.0)
			_push_tone(freq * 0.996, freq * 1.003, dur, 0.11, "sine", 0.008)
			_push_tone(freq * 3.0, freq * 2.992, dur * 0.35, 0.024, "sine", 0.006)
		"strawberry_harp":
			# Plucked warm harp string with gentle octave resonance
			_push_tone(freq * 1.006, freq, dur * 1.15, 0.17, "tri", 0.0)
			_push_tone(freq, freq * 0.998, dur * 1.30, 0.12, "sine", 0.004)
			_push_tone(freq * 2.0, freq * 1.996, dur * 0.55, 0.055, "sine", 0.0)
			_push_tone(freq * 0.5, freq * 0.501, dur * 0.80, 0.045, "sine", 0.015)
		"gnezdyuh_purr":
			# Warm cozy low bass purr-chord an octave lower
			_push_tone(freq * 0.5, freq * 0.504, dur * 1.15, 0.19, "tri", 0.0)
			_push_tone(freq * 0.75, freq * 0.753, dur * 1.05, 0.10, "sine", 0.018)
			_push_tone(freq * 0.25, freq * 0.252, dur * 1.10, 0.12, "sine", 0.0)
			_push_tone(freq * 0.503, freq * 0.497, dur * 0.90, 0.075, "tri", 0.045)
		_:
			# "royal_flute" (default): warm sweet ocarina/flute with airy octave shimmer
			_push_tone(freq * 0.994, freq * 1.003, dur, 0.18, "sine", 0.0)
			_push_tone(freq * 2.0, freq * 2.006, dur * 0.72, 0.045, "tri", 0.012)
			_push_tone(freq * 0.5, freq * 0.501, dur * 0.55, 0.025, "sine", 0.02)


func play_popushok_chirp_pitch(freq: float) -> void:
	# Adorable tiny musical "пии-мух!" chirp harmonizing cleanly with the played note
	var base: float = clampf(freq, 220.0, 2200.0)
	_push_tone(base * 0.96, base * 1.50, 0.075, 0.14, "sine", 0.0)
	_push_tone(base * 1.50, base * 1.00, 0.095, 0.11, "tri", 0.068)
	_push_tone(base * 2.00, base * 2.01, 0.080, 0.050, "sine", 0.075)


func play_belyash_bite() -> void:
	# Funny chubby crunch/munch SFX for hearty pastry bites
	_push_tone(420.0, 160.0, 0.045, 0.20, "rasp", 0.0)
	_push_tone(960.0, 310.0, 0.032, 0.12, "tri", 0.0)
	_push_tone(340.0, 140.0, 0.055, 0.21, "rasp", 0.075)
	_push_tone(740.0, 260.0, 0.040, 0.11, "tri", 0.078)
	_push_tone(230.0, 310.0, 0.115, 0.13, "sine", 0.140)


func play_decree_gavel() -> void:
	# Warm royal wooden seal stamp + regal golden chime SFX
	_push_tone(195.0, 78.0, 0.085, 0.24, "tri", 0.0)
	_push_tone(620.0, 210.0, 0.032, 0.16, "rasp", 0.0)
	_push_tone(165.0, 92.0, 0.055, 0.14, "tri", 0.095)
	_push_tone(523.25, 524.5, 0.28, 0.11, "sine", 0.100)
	_push_tone(783.99, 785.5, 0.34, 0.10, "sine", 0.145)
	_push_tone(1046.50, 1048.5, 0.42, 0.085, "sine", 0.190)


func play_newspaper_rustle() -> void:
	# Soft crisp paper-flip rustle + cheerful gazette bell chime SFX
	_push_tone(820.0, 1480.0, 0.055, 0.075, "rasp", 0.0)
	_push_tone(1120.0, 640.0, 0.065, 0.065, "rasp", 0.050)
	_push_tone(440.0, 680.0, 0.075, 0.060, "sine", 0.090)
	_push_tone(1046.50, 1048.0, 0.18, 0.10, "sine", 0.115)
	_push_tone(1318.51, 1320.0, 0.26, 0.11, "sine", 0.175)
	_push_tone(1567.98, 1570.0, 0.30, 0.085, "sine", 0.230)


func play_nest_guest_bell() -> void:
	# Warm welcoming doorway bell chord when inviting a guest to your nest
	if _guest_bell_cd > 0.0:
		return
	_guest_bell_cd = 0.35
	_push_tone(783.99, 785.2, 0.36, 0.15, "sine", 0.0)
	_push_tone(1567.98, 1570.0, 0.24, 0.055, "tri", 0.008)
	_push_tone(659.25, 660.2, 0.40, 0.14, "sine", 0.11)
	_push_tone(1046.50, 1048.0, 0.54, 0.15, "sine", 0.22)
	_push_tone(523.25, 524.0, 0.58, 0.10, "tri", 0.22)
	_push_tone(1318.51, 1320.5, 0.48, 0.075, "sine", 0.26)


func play_story_chime() -> void:
	# Heartwarming fairytale harp cadence when completing a personal story chapter
	if _story_chime_cd > 0.0:
		return
	_story_chime_cd = 0.35
	var harp_notes: Array[float] = [523.25, 587.33, 659.25, 783.99, 987.77, 1046.50]
	for i in range(harp_notes.size()):
		var freq: float = harp_notes[i]
		var dly: float = float(i) * 0.075
		_push_tone(freq * 1.003, freq, 0.46, 0.12, "tri", dly)
		_push_tone(freq, freq * 1.002, 0.54, 0.10, "sine", dly + 0.005)
		_push_tone(freq * 2.0, freq * 2.004, 0.28, 0.032, "sine", dly + 0.012)
	# Warm concluding bloom triad
	_push_tone(659.25, 660.0, 0.70, 0.095, "sine", 0.48)
	_push_tone(783.99, 785.0, 0.72, 0.090, "sine", 0.50)
	_push_tone(1046.50, 1048.0, 0.78, 0.085, "sine", 0.52)
	_push_tone(1318.51, 1320.5, 0.80, 0.065, "sine", 0.55)
