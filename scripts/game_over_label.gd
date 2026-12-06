extends Label

@onready var hud: CanvasLayer = $".."

func _on_game_manager_game_over(is_new_record, score, record, wave_number) -> void:
	show()
	hud.get_parent().modulate.a = 0.3
	text = "GAME OVER\n"
	if is_new_record and score >= 0:
		text += "NEW RECORD!: " + str(score)
	else:
		text = "GAME OVER \nSCORE: " + str(score) + "\nRECORD: " + str(record)
	
	text += "\nWave number: " + str(wave_number) + "\nPress R to restart"	
