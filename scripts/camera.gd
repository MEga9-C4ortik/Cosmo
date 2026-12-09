extends Camera2D

var shake_tween: Tween

func shake(strength: float = 4.0, duration: float = 0.25) -> void:
	if shake_tween:
		shake_tween.kill()                      
	shake_tween = create_tween()
	var steps = 6
	for i in range(steps):
		var fade = 1.0 - float(i) / steps  
		var target = Vector2(randf_range(-strength, strength), randf_range(-strength, strength)) * fade
		shake_tween.tween_property(self, "offset", target, duration / steps)
	shake_tween.tween_property(self, "offset", Vector2.ZERO, 0.03) 
