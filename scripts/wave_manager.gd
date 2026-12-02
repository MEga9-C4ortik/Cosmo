extends Node

const ENEMY_PLAN = preload("res://scenes/enemy.tscn")
const ENEMY_MARGIN = 20
const DEF_ENEMY_PER_WAVE:int = 5
const WAVE_DURATION = 22.0
const MIN_INTERVAL = 1.0

const TEMPLATES = ["rain", "row", "curve"]
const ROW_SLOT_W = 30.0      # slot width
const ROW_GAP_SLOTS = 2      # space between in row
const ROW_INTERVAL = 3.0     # interval between rows in one wave
const CURVE_SPACING = 40.0   # space between enemies in curve
const CURVE_INTERVAL = 4.0   # between groups of enemies in one wave

var screen_w:float = 0
var wave_number:int = 0
var wave_enemy_number:int = 0
var curr_template:int = 0
var to_spawn:int = 0
var alive:int = 0
var enemy_hp:int = 0
var enemy_points:int = 0
var enemy_speed:float = 0
var is_running:bool = false

@export var enemies_container: Node

signal enemy_died(points)
signal wave_started(n)

func _ready() -> void:
	screen_w = get_viewport().get_visible_rect().size.x
	start_wave()

func stop():
	$SpawnTimer.stop()
	$WaveDelay.stop()
	is_running = false

func start_wave():
	is_running = true
	wave_number += 1
	wave_started.emit(wave_number)
	curr_template = (wave_number-1) % TEMPLATES.size()

	enemy_hp = min(2 + int((wave_number - 1) / 5.0), 12)
	enemy_speed = 50 + 40.0 * wave_number / (wave_number + 8.0)
	enemy_points = enemy_hp * 50

	var cycle = floori(float(wave_number - 1) / TEMPLATES.size())
	var events: int
	var per_event: int
	var interval: float

	match TEMPLATES[curr_template]:
		"rain":
			events = DEF_ENEMY_PER_WAVE * wave_number
			per_event = 1
			interval = max(WAVE_DURATION / events, MIN_INTERVAL)
		"row":
			events = mini(3 + cycle, 8)
			per_event = row_slots() - ROW_GAP_SLOTS
			interval = ROW_INTERVAL
		"curve":
			events = mini(2 + cycle, 6)
			per_event = curve_count()
			interval = CURVE_INTERVAL

	to_spawn = events
	wave_enemy_number = events * per_event
	$SpawnTimer.wait_time = interval
	$SpawnTimer.start()
	#print("Wave: " + str(wave_number))
	#print("Enemy num: " + str(wave_enemy_number))
	#print("Curr template: " + str(TEMPLATES[curr_template]))


func _on_spawn_timer_timeout() -> void:
	if to_spawn > 0:	
		match TEMPLATES[curr_template]:
			"rain":
				spawn_rain()
			"row":
				spawn_row()
			"curve":
				spawn_curve()
			_:
				spawn_rain()
				printerr("Error: Unexpected template number")
			
		to_spawn -= 1
		if to_spawn <= 0:
			$SpawnTimer.stop()

func create_enemy(position: Vector2) -> void:
	var enemy = ENEMY_PLAN.instantiate()
	enemies_container.add_child(enemy)
	enemy.global_position = position
	enemy.hp = enemy_hp
	enemy.speed = enemy_speed
	enemy.points = enemy_points

	#connecting signals
	enemy.died.connect(_on_enemy_died)
	enemy.tree_exited.connect(_on_enemy_gone)

	alive += 1

func spawn_rain():
	if is_running and to_spawn > 0:
		create_enemy(Vector2(randf_range(ENEMY_MARGIN, screen_w - ENEMY_MARGIN), -20))

func row_slots() -> int:
	return int((screen_w - ENEMY_MARGIN * 2) / ROW_SLOT_W)


func spawn_row() -> void:
	var slots = row_slots()
	var slot_w = (screen_w - ENEMY_MARGIN * 2) / slots
	var gap_start = randi_range(0, slots - ROW_GAP_SLOTS)
	for i in range(slots):
		if i >= gap_start and i < gap_start + ROW_GAP_SLOTS:
			continue
		var x = ENEMY_MARGIN + slot_w * (i + 0.5)
		create_enemy(Vector2(x, -20))

func curve_radius() -> float:
	return (screen_w - ENEMY_MARGIN * 2) / 2.0


func curve_count() -> int:
	return int(PI * curve_radius() / CURVE_SPACING) + 1


func spawn_curve() -> void:
	var n = curve_count()
	var r = curve_radius()
	for i in range(n):
		var angle = PI * i / (n - 1)
		var x = screen_w / 2.0 - r * cos(angle)
		var y = -20.0 - r * sin(angle)
		create_enemy(Vector2(x, y))

func _on_wave_delay_timeout() -> void:
	if is_running:
		start_wave()

func _on_enemy_died(points: Variant) -> void:
	enemy_died.emit(points)

func _on_enemy_gone():
	alive -= 1
	if is_running and to_spawn == 0 and $WaveDelay.is_stopped() and alive <= wave_enemy_number * 0.06:
		$WaveDelay.start()
		#print("wave cleared")
