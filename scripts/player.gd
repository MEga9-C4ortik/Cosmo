extends CharacterBody2D

var flash_tween: Tween
var blink_tween: Tween
var touch

const BULLET_SCENE = preload("res://scenes/player_bullet.tscn")
const MARGIN = 15
const SPEED = 220.0
const ACCEL = 600.0
const TOUCH_FOLLOW := 20.0
const INVULN_TIME = 1.8
const BLINK_STEP = 0.18

var invulnerable: bool = false
var hp: int = 5
var player_dmg: float = 1
var fire_cooldown: float = 0.55
var fire_timer: float = 0
var touch_target := Vector2.ZERO
var was_touching := false


signal died()
signal hp_changed(value)

func _ready() -> void:
	touch = get_tree().get_first_node_in_group("touch_input")
	if hp > 0:
		hp_changed.emit(hp)

func _physics_process(delta: float) -> void:
	handle_movement(delta)
	handle_shooting(delta)

func handle_movement(delta: float) -> void:
	var screen = get_viewport_rect().size
	if touch and touch.is_touching():
		if not was_touching:
			touch_target = position
			was_touching = true
		touch_target += touch.take_delta()
		touch_target.x = clamp(touch_target.x, MARGIN, screen.x - MARGIN)
		touch_target.y = clamp(touch_target.y, MARGIN, screen.y - MARGIN)
		position = position.lerp(touch_target, 1.0 - exp(-TOUCH_FOLLOW * delta))
		velocity = Vector2.ZERO
	else:
		was_touching = false
		var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
		velocity = velocity.move_toward(direction * SPEED, ACCEL * delta)
		move_and_slide()

	var old_position = position
	position.x = clamp(position.x, MARGIN, screen.x - MARGIN)
	position.y = clamp(position.y, MARGIN, screen.y - MARGIN)
	if position.x != old_position.x:
		velocity.x = 0
	if position.y != old_position.y:
		velocity.y = 0

func handle_shooting(delta: float) -> void:
	fire_timer -=  delta

	if (Input.is_action_pressed("shoot") or (touch and touch.is_touching())) and fire_timer <= 0:
			var bullet = BULLET_SCENE.instantiate()
			get_parent().add_child(bullet)
			bullet.global_position = $Muzzle.global_position
			AutoloadAudioScript.play_sfx_sound($"Shoot".stream)
			bullet.dmg = player_dmg
			fire_timer = fire_cooldown


func _on_hit_box_area_entered(area: Area2D) -> void:
	if is_queued_for_deletion() or invulnerable:
		return

	hp -= area.dmg
	if hp > 0:
		on_hit()
		start_invulnerability()
		hp_changed.emit(hp)
	else:
		hp_changed.emit(0)
		died.emit()
		AutoloadAudioScript.play_sfx_sound($"Death".stream)
		queue_free()

func on_hit() -> void:
	get_tree().call_group("shake_camera", "shake", 6.0, 0.4)
	AutoloadAudioScript.play_sfx_sound($"dmgrec".stream)
	if flash_tween:
		flash_tween.kill()
	var mat = $Sprite2D.material as ShaderMaterial
	flash_tween = create_tween()
	flash_tween.tween_property(mat, "shader_parameter/flash_amount", 1.0, 0.05)
	flash_tween.tween_property(mat, "shader_parameter/flash_amount", 0.0, 1.0)

func start_invulnerability() -> void:
	invulnerable = true
	if blink_tween:
		blink_tween.kill()
	blink_tween = create_tween()
	blink_tween.set_loops(int(INVULN_TIME / (BLINK_STEP * 2)))        # 6 blinks
	blink_tween.tween_property($Sprite2D, "modulate:a", 0.25, BLINK_STEP)   # half transparent
	blink_tween.tween_property($Sprite2D, "modulate:a", 1.0, BLINK_STEP)   # return to normal
	blink_tween.finished.connect(end_invulnerability)

func end_invulnerability() -> void:
	invulnerable = false
	$Sprite2D.modulate.a = 1.0
