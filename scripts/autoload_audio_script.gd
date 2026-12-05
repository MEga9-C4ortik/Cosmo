extends Node

const CFG_FILE_PATH = "user://config_file.cfg"

var music_player: AudioStreamPlayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS     # музыка и звуки не замирают на паузе
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	add_child(music_player)
	load_volume()

func set_bus_volume(bus_name: String, value: float) -> void:
	var idx = AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(value, 0.0001)))
	AudioServer.set_bus_mute(idx, value <= 0.001)

func get_bus_volume(bus_name: String) -> float:
	var idx = AudioServer.get_bus_index(bus_name)
	return db_to_linear(AudioServer.get_bus_volume_db(idx))

func load_volume() -> void:
	var config = ConfigFile.new()
	config.load(CFG_FILE_PATH)
	set_bus_volume("Music", config.get_value("Audio", "music", 0.8))
	set_bus_volume("SFX", config.get_value("Audio", "sfx", 0.8))

func save_volume() -> void:
	var config = ConfigFile.new()
	config.load(CFG_FILE_PATH)          # сначала загрузить, иначе затрёшь рекорд
	config.set_value("Audio", "music", get_bus_volume("Music"))
	config.set_value("Audio", "sfx", get_bus_volume("SFX"))
	config.save(CFG_FILE_PATH)

func play_sfx_sound(sound: AudioStream):
	var audio_player = AudioStreamPlayer.new()
	audio_player.bus = "SFX"
	audio_player.stream = sound
	audio_player.finished.connect(audio_player.queue_free)
	add_child(audio_player)
	
	audio_player.play()

func play_music(stream: AudioStream) -> void:
	if music_player.stream == stream and music_player.playing:
		return                                 # already playing, ex: after restart
	music_player.bus = "Music"
	music_player.stream = stream
	music_player.play()

func stop_music() -> void:
	music_player.stop()
