extends Node

const TRACK := "res://assets/music/DavidKBD - Pink Bloom Pack - 08 - Lost Spaceship's Signal.ogg"
const DEFAULTS := {"Master": 0.8, "Music": 0.45, "Sound Effects": 0.82}
const CUES := {
	"select": ["UI/select_1.wav", [370.0, 550.0]],
	"place": ["UI/pop_2.wav", [240.0, 495.0]],
	"confirm": ["UI/sci_fi_confirm.wav", [490.0, 650.0]],
	"junction": ["Musical Effects/8_bit_chime_quick.wav", [480.0, 640.0, 810.0]],
	"nexus": ["Musical Effects/8_bit_positive_long.wav", [450.0, 600.0, 825.0, 1000.0]],
	"mastery": ["Musical Effects/8_bit_level_complete.wav", [520.0, 690.0, 940.0]],
	"remove": ["", [470.0, 270.0]],
	"reorder": ["", [320.0, 420.0]],
	"shuffle": ["", [240.0, 340.0, 270.0]],
	"invalid": ["", [230.0, 180.0]],
	"rotation": ["", [235.0, 365.0]],
	"high_score": ["", [520.0, 665.0, 780.0, 1050.0]],
	"blessing": ["", [410.0, 610.0, 510.0]],
	"revelation": ["", [330.0, 495.0, 740.0]],
	"reward": ["", [540.0, 680.0, 810.0]],
	"stage": ["", [440.0, 660.0, 880.0]],
	"victory": ["", [500.0, 700.0, 850.0, 1120.0]],
	"defeat": ["", [440.0, 330.0, 220.0]],
}
var _last_cue := ""
var _last_cue_at := -10000
var _levels: Dictionary = {}
var _mutes: Dictionary = {}
var settings_path: String
var music: AudioStreamPlayer
var voices: Dictionary = {}
var sounds: Dictionary = {}


func configure(path: String) -> void:
	settings_path = path
	var config := ConfigFile.new()
	config.load(path)
	for bus in ["Master", "Music", "Gameplay", "Interface"]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	for bus in DEFAULTS:
		_levels[bus] = clampf(float(config.get_value("audio", bus, DEFAULTS[bus])), 0.0, 1.0)
		_mutes[bus] = bool(config.get_value("audio_mute", bus, false))
		_apply(bus)
	music = _player("Music")
	for bus in ["Gameplay", "Interface"]:
		voices[bus] = _player(bus)
	if ResourceLoader.exists(TRACK):
		var track := load(TRACK) as AudioStreamOggVorbis
		if track != null:
			track.loop = true
			music.stream = track
			if DisplayServer.get_name() != "headless":
				music.play()


func _player(bus: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = bus
	player.volume_db = -5.0 if bus == "Music" else -1.0
	add_child(player)
	return player


func level(bus: String) -> float:
	return _levels.get(bus, 0.0)


func muted(bus: String) -> bool:
	return _mutes.get(bus, false)


func set_level(bus: String, value: float) -> void:
	_levels[bus] = clampf(value, 0.0, 1.0)
	_save_channel(bus)


func set_muted(bus: String, value: bool) -> void:
	_mutes[bus] = value
	_save_channel(bus)


func restore_defaults() -> void:
	for bus in DEFAULTS:
		_levels[bus] = DEFAULTS[bus]
		_mutes[bus] = false
		_save_channel(bus)


func _save_channel(bus: String) -> void:
	_apply(bus)
	var config := ConfigFile.new()
	config.load(settings_path)
	config.set_value("audio", bus, level(bus))
	config.set_value("audio_mute", bus, muted(bus))
	config.save(settings_path)


func _apply(bus: String) -> void:
	var actual_buses := ["Gameplay", "Interface"] if bus == "Sound Effects" else [bus]
	for actual in actual_buses:
		var index := AudioServer.get_bus_index(actual)
		AudioServer.set_bus_mute(index, muted(bus) or level(bus) <= 0.0)
		AudioServer.set_bus_volume_db(index, linear_to_db(maxf(level(bus), 0.0001)))


func suspend(value: bool) -> void:
	if music != null:
		music.stream_paused = value
	if value:
		for player: AudioStreamPlayer in voices.values():
			player.stop()


func cue(id: String) -> void:
	if not CUES.has(id):
		return
	var now := Time.get_ticks_msec()
	if id == _last_cue and now - _last_cue_at < 65:
		return
	_last_cue = id
	_last_cue_at = now
	var bus := "Interface" if id in ["select", "reorder", "shuffle", "invalid"] else "Gameplay"
	var player: AudioStreamPlayer = voices[bus]
	var entry: Array = CUES[id]
	if not sounds.has(id):
		var path := "res://assets/sfx/" + str(entry[0])
		sounds[id] = load(path) if not String(entry[0]).is_empty() and ResourceLoader.exists(path) else _tone(entry[1])
	player.stream = sounds[id]
	if DisplayServer.get_name() != "headless":
		player.play()


func _tone(notes: Array) -> AudioStreamWAV:
	var sample := AudioStreamWAV.new()
	sample.format = AudioStreamWAV.FORMAT_16_BITS
	sample.mix_rate = 22050
	var samples := PackedByteArray()
	var stride := 830
	var frames := 1950
	samples.resize(((notes.size() - 1) * stride + frames) * 2)
	for note in notes.size():
		for frame in frames:
			var time := float(frame) / sample.mix_rate
			var envelope := minf(frame / 60.0, 1.0) * pow(1.0 - float(frame) / frames, 2.0)
			var phase := TAU * float(notes[note]) * time
			var wave := 0.66 * sin(phase) + 0.25 * sin(phase * 2.0) + 0.09 * sin(phase * 3.0)
			var offset := (note * stride + frame) * 2
			samples.encode_s16(offset, clampi(samples.decode_s16(offset) + int(wave * envelope * 12500), -30000, 30000))
	sample.data = samples
	return sample
