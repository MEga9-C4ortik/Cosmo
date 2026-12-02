extends  Area2D

var flash_tween: Tween

const OFFSCREEN_MARGIN = 10
var speed = 50
var points = 100
var dmg = 1
var hp = 2

signal died(points)

func _physics_process(delta: float) -> void:
	position.y += speed * delta

	var screen = get_viewport_rect().size
	if global_position.y > screen.y + OFFSCREEN_MARGIN:
		queue_free()

func _on_area_entered(area: Area2D) -> void:
	if is_queued_for_deletion():
		return
	hp -= area.dmg
	flash()
	if hp <= 0:
		died.emit(points)
		AutoloadAudioScript.play_sfx_sound($"Death".stream)
		queue_free()
	area.queue_free()

func flash() -> void:
	if flash_tween:
		flash_tween.kill()                     
	var mat = $Sprite2D.material as ShaderMaterial
	flash_tween = create_tween()
	flash_tween.tween_property(mat, "shader_parameter/flash_amount", 1.0, 0.04)
	flash_tween.tween_property(mat, "shader_parameter/flash_amount", 0.0, 0.12)
