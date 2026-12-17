extends Node

@export var debug := true              
@export var reference_speed := 400.0  
@export var dead_zone := 0.05         
@export var max_step := 40.0          
@export var smoothing := 0.35         

const NO_FINGER := -1

var finger := NO_FINGER                
var mailbox := Vector2.ZERO            
var smoothed := Vector2.ZERO           


func _enter_tree() -> void:
	add_to_group("touch_input")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if debug:
			print("TOUCH idx=", event.index, " pressed=", event.pressed,
				" canceled=", event.canceled, " pos=", event.position)
		if event.pressed and not event.canceled:
			if get_tree().paused:
				return
			if finger == NO_FINGER:
				finger = event.index
				mailbox = Vector2.ZERO
				smoothed = Vector2.ZERO
		elif event.index == finger:
			reset()
	elif event is InputEventScreenDrag:
		if debug:
			print("DRAG idx=", event.index, " rel=", event.relative,
				" screen_rel=", event.screen_relative)
		if event.index == finger and not get_tree().paused:
			mailbox += event.relative


func _physics_process(_delta: float) -> void:
	if get_tree().paused:
		reset()


func is_touching() -> bool:
	return finger != NO_FINGER


func get_direction(delta: float) -> Vector2:
	var raw := Vector2.ZERO
	if finger != NO_FINGER:
		var step := mailbox.limit_length(max_step)
		var strength := minf(step.length() / (reference_speed * maxf(delta, 0.0001)), 1.0)
		if strength >= dead_zone:
			raw = step.normalized() * strength
	mailbox = Vector2.ZERO
	smoothed = smoothed.lerp(raw, smoothing)
	if smoothed.length() < 0.01:
		smoothed = Vector2.ZERO
	return smoothed


func reset() -> void:
	finger = NO_FINGER
	mailbox = Vector2.ZERO
	smoothed = Vector2.ZERO
