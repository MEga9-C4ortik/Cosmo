extends Control

const GAME_SCENE = "res://scenes/game.tscn"
const CFG_FILE_PATH = "user://config_file.cfg"
const MUSIC = preload("res://assets/music/Neon Metaphor.ogg")

@onready var best_label: Label = $Center/Box/BestLabel
@onready var start_button: Button = $Center/Box/StartButton
@onready var music_slider: HSlider = $Center/Box/MusicSlider
@onready var sfx_slider: HSlider = $Center/Box/SfxSlider

func _ready() -> void:
	var config = ConfigFile.new()
	config.load(CFG_FILE_PATH)
	AutoloadAudioScript.play_music(MUSIC)
	best_label.text = "BEST: " + str(config.get_value("Record", "record", 0))
	music_slider.value = AutoloadAudioScript.get_bus_volume("Music")
	sfx_slider.value = AutoloadAudioScript.get_bus_volume("SFX")
	start_button.grab_focus()      # Enter and Space starts the game

func _on_start_button_pressed() -> void:
	AutoloadAudioScript.save_volume()
	get_tree().change_scene_to_file(GAME_SCENE)

func _on_music_slider_value_changed(value: float) -> void:
	AutoloadAudioScript.set_bus_volume("Music", value)

func _on_sfx_slider_value_changed(value: float) -> void:
	AutoloadAudioScript.set_bus_volume("SFX", value)
	
func _on_sfx_slider_drag_ended(_value_changed: bool) -> void:
	AutoloadAudioScript.play_sfx_sound(load("res://assets/sounds/laserShoot.wav"))
