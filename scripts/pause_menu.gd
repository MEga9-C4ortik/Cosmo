extends CanvasLayer

const MENU_SCENE = "res://scenes/menu.tscn"

@onready var resume_button: Button = $Root/Center/Box/ResumeButton

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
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

func _on_to_menu_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(MENU_SCENE)
