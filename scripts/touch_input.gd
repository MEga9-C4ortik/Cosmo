extends Node

@export var sensitivity := 1.03

const NO_FINGER := -1

var finger := NO_FINGER
var mailbox := Vector2.ZERO


func _enter_tree() -> void:
	add_to_group("touch_input")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and not event.canceled:
			if get_tree().paused or finger != NO_FINGER:
				return
			finger = event.index
			mailbox = Vector2.ZERO
		elif event.index == finger:
			reset()
	elif event is InputEventScreenDrag:
		if event.index == finger and not get_tree().paused:
			mailbox += event.relative


func _physics_process(_delta: float) -> void:
	if get_tree().paused:
		reset()


func is_touching() -> bool:
	return finger != NO_FINGER


func take_delta() -> Vector2:
	var d := mailbox * sensitivity
	mailbox = Vector2.ZERO
	return d


func reset() -> void:
	finger = NO_FINGER
	mailbox = Vector2.ZERO
