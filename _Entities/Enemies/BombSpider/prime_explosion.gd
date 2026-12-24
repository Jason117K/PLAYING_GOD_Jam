extends State

@export var priming_wait_time := 1

@onready var enemy : MechEnemy = _finite_state_machine.get_parent()
@onready var priming_timer : Timer = $PrimingTimer
var enemy_sprite : AnimatedSprite2D

var _shake_tween: Tween
var _shake_base_x: float
var _shake_initialized: bool = false


func enter() -> void:
	if debug:
		print(self, " : Enemy Entering Prime Explosion State")
	priming_timer.wait_time = priming_wait_time
	priming_timer.start()
	shake_sprite(priming_wait_time)
	enemy.is_priming = true 

func update(_delta: float) -> void:
	pass


func shake_sprite(shake_duration : float)->void:
	if not _shake_initialized:
		_shake_base_x = enemy_sprite.position.x
		_shake_initialized = true

	if _shake_tween and _shake_tween.is_valid():
		_shake_tween.kill()

	enemy_sprite.position.x = _shake_base_x

	var amplitude := 10.0          # Pixels to the left/right
	var step_time := 0.035         # Smaller = more violent jitter
	var steps := maxi(1, int(shake_duration / step_time))

	_shake_tween = create_tween()
	for i in range(steps):
		var progress := float(i) / float(steps)
		var falloff := 1.0 - progress * 0.4  # Slight taper at the end; use 1.0 for constant violence
		var direction := -1.0 if i % 2 == 0 else 1.0
		var target_x := _shake_base_x + direction * amplitude * falloff
		_shake_tween.tween_property(enemy_sprite, "position:x", target_x, step_time)

	_shake_tween.tween_property(enemy_sprite, "position:x", _shake_base_x, step_time)

func _on_priming_timer_timeout() -> void:
	exit_state("Explode")


func exit_state(new_state : String = "Idle")->void:
	enemy.is_priming = false 
	transition(new_state)
