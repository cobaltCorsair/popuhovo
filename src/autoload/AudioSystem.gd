extends Node

## Cozy audio manager: Ninja Adventure (CC0) day/night OGG crossfade + procedural SFX.

const MIX_RATE := 22050.0
const BGM_DAY_PATH := "res://assets/original/audio/popuhovo_day_gentle.wav"
const BGM_NIGHT_PATH := "res://assets/original/audio/popuhovo_night_lullaby.wav"
const BGM_ACTIVE_DB := -17.5
const BGM_INDOOR_DB := -21.0
const BGM_SILENT_DB := -60.0

var muted: bool = false
var _player: AudioStreamPlayer
var _playback: AudioStreamGeneratorPlayback
var _voices: Array[Dictionary] = []
var _is_headless: bool = false

var _bgm_day: AudioStreamPlayer
var _bgm_night: AudioStreamPlayer
var _target_night: bool = false
var _indoor_bgm: bool = false


func _ready() -> void:
	_is_headless = DisplayServer.get_name() == "headless"
	if _is_headless:
		return

	# Procedural SFX player
	_player = AudioStreamPlayer.new()
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = MIX_RATE
	gen.buffer_length = 0.12
	_player.stream = gen
	_player.volume_db = -12.5
	add_child(_player)
	_player.play()
	_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback

	# Gentle original fairytale day & night background music
	_bgm_day = _make_bgm_player(BGM_DAY_PATH, BGM_ACTIVE_DB)
	_bgm_night = _make_bgm_player(BGM_NIGHT_PATH, BGM_SILENT_DB)
	_target_night = TimeSystem.is_night()
	EventBus.time_updated.connect(_on_time_updated)
	EventBus.nest_enter_requested.connect(func(_id: String, _v: String, _r: Vector2) -> void: _indoor_bgm = true)
	EventBus.nest_exit_requested.connect(func() -> void: _indoor_bgm = false)
	EventBus.return_to_title_requested.connect(func() -> void: _indoor_bgm = false)


func _make_bgm_player(path: String, initial_db: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	if ResourceLoader.exists(path):
		var stream := load(path)
		if stream is AudioStreamOggVorbis:
			(stream as AudioStreamOggVorbis).loop = true
		elif stream is AudioStreamWAV:
			var wav := stream as AudioStreamWAV
			wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
			wav.loop_begin = 0
			@warning_ignore("integer_division")
			wav.loop_end = maxi(1, wav.data.size() / 4)
		p.stream = stream
		p.volume_db = initial_db
		add_child(p)
		p.play()
	return p


func _on_time_updated(_h: float, _phase: String, is_night: bool) -> void:
	_target_night = is_night


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_mute"):
		toggle_mute()


func toggle_mute() -> void:
	muted = not muted
	var key := "TOAST_MUTED" if muted else "TOAST_UNMUTED"
	EventBus.toast_message.emit(DataRegistry.loc(key))


func _process(delta: float) -> void:
	if _is_headless:
		return

	# Smoothly crossfade day <-> night music and honor mute & cozy indoor ducking
	if _bgm_day != null and _bgm_night != null:
		var active_db := BGM_INDOOR_DB if _indoor_bgm else BGM_ACTIVE_DB
		var target_day_db := BGM_SILENT_DB if (muted or _target_night) else active_db
		var target_night_db := BGM_SILENT_DB if (muted or not _target_night) else active_db
		_bgm_day.volume_db = move_toward(_bgm_day.volume_db, target_day_db, delta * 24.0)
		_bgm_night.volume_db = move_toward(_bgm_night.volume_db, target_night_db, delta * 24.0)

	if _playback == null and _player != null and _player.playing:
		_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback
	if _playback == null:
		return
	var frames_avail := _playback.get_frames_available()
	if frames_avail <= 0:
		return

	for _i in range(frames_avail):
		var sample := 0.0
		if not muted and not _voices.is_empty():
			for v_idx in range(_voices.size() - 1, -1, -1):
				var v: Dictionary = _voices[v_idx]
				var t: float = float(v["t"])
				var dur: float = float(v["dur"])
				if t >= dur:
					_voices.remove_at(v_idx)
					continue
				var progress := t / dur
				var freq: float = lerpf(float(v["f0"]), float(v["f1"]), progress)
				var env := sin(minf(progress * 6.0, 1.0) * PI * 0.5) * pow(1.0 - progress, 1.6)
				var phase: float = float(v["phase"]) + freq / MIX_RATE
				v["phase"] = fmod(phase, 1.0)
				v["t"] = t + 1.0 / MIX_RATE
				var wave := sin(phase * TAU)
				if str(v.get("shape", "sine")) == "tri":
					wave = 4.0 * absf(phase - 0.5) - 1.0
				elif str(v.get("shape", "sine")) == "rasp":
					wave = sin(phase * TAU) * 0.6 + (4.0 * absf(fmod(phase * 2.1, 1.0) - 0.5) - 1.0) * 0.4
				sample += wave * env * float(v["gain"])
		sample = clampf(sample, -0.75, 0.75)
		_playback.push_frame(Vector2(sample, sample))


func _push_tone(f0: float, f1: float, dur: float, gain: float = 0.22, shape: String = "sine") -> void:
	if _is_headless or muted:
		return
	_voices.append({
		"f0": f0,
		"f1": f1,
		"dur": dur,
		"gain": gain,
		"shape": shape,
		"t": 0.0,
		"phase": 0.0,
	})


func play_chirp(species_id: String) -> void:
	match species_id:
		"snezhik":
			_push_tone(780.0, 1080.0, 0.11, 0.18, "sine")
		"royal_popuh":
			_push_tone(460.0, 590.0, 0.14, 0.22, "tri")
		"trepuh_state", "wild_trepuh", "bramble_trepuh", "plum_trepuh":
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
