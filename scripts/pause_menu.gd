extends CanvasLayer

const MENU_SCENE = "res://scenes/menu.tscn"

@onready var resume_button: Button = $Root/Center/Box/ResumeButton
@onready var music_slider: HSlider = $Root/Center/Box/MusicSlider
@onready var sfx_slider: HSlider = $Root/Center/Box/SfxSlider

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	music_slider.value = AutoloadAudioScript.get_bus_volume("Music")
	sfx_slider.value = AutoloadAudioScript.get_bus_volume("SFX")
	hide()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if visible:
			resume()
		else:
			pause()
		get_viewport().set_input_as_handled()

func pause() -> void:
	show()
	get_tree().paused = true
	resume_button.grab_focus()

func resume() -> void:
	hide()
	get_tree().paused = false
	AutoloadAudioScript.save_volume()

func _on_resume_button_pressed() -> void:
	resume()

func _on_restart_button_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_menu_button_pressed() -> void:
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
