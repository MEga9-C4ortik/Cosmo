extends CanvasLayer

const MENU_SCENE = "res://scenes/menu.tscn"

@onready var root: Control = $Root
@onready var pause_button: Button = $PauseButton
@onready var resume_button: Button = $Root/Center/Box/ResumeButton
@onready var music_slider: HSlider = $Root/Center/Box/MusicSlider
@onready var sfx_slider: HSlider = $Root/Center/Box/SfxSlider

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	show()
	root.hide()
	pause_button.show()
	music_slider.value = AutoloadAudioScript.get_bus_volume("Music")
	sfx_slider.value = AutoloadAudioScript.get_bus_volume("SFX")
	pause_button.pressed.connect(toggle_pause)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle_pause()
		get_viewport().set_input_as_handled()

func toggle_pause() -> void:
	if root.visible:
		resume()
	else:
		pause()

func pause() -> void:
	root.show()
	pause_button.hide()
	get_tree().paused = true
	resume_button.grab_focus()

func resume() -> void:
	root.hide()
	pause_button.show()
	get_tree().paused = false
	AutoloadAudioScript.save_volume()

func _on_resume_button_pressed() -> void:
	resume()

func _on_restart_button_pressed() -> void:
	AutoloadAudioScript.save_volume()
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_menu_button_pressed() -> void:
	AutoloadAudioScript.save_volume()
	get_tree().paused = false
	get_tree().change_scene_to_file(MENU_SCENE)

func _on_music_slider_value_changed(value: float) -> void:
	AutoloadAudioScript.set_bus_volume("Music", value)

func _on_sfx_slider_value_changed(value: float) -> void:
	AutoloadAudioScript.set_bus_volume("SFX", value)

func _on_sfx_slider_drag_ended(_value_changed: bool) -> void:
	AutoloadAudioScript.play_sfx_sound(load("res://assets/sounds/laserShoot.wav"))

func _on_game_manager_game_over(is_new_record: Variant, final_score: Variant, record_value: Variant) -> void:
	set_process_unhandled_input(false)
	pause_button.hide()
