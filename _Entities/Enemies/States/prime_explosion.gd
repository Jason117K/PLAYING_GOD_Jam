extends State

@export var priming_wait_time: int = 1

var enemy_sprite: AnimatedSprite2D

var _shake_tween: Tween
var _shake_base_x: float
var _shake_initialized := false

@onready var _enemy: Enemy = _finite_state_machine.get_parent()
@onready var _priming_timer: Timer = $PrimingTimer


func enter() -> void:
	if debug:
		print(self, " : Enemy Entering Prime Explosion State")
	_priming_timer.wait_time = priming_wait_time
	_priming_timer.start()
	_shake_sprite(priming_wait_time)
	_enemy.is_priming = true


func update(_delta: float) -> void:
	pass


func exit_state(new_state := "Idle") -> void:
	_enemy.is_priming = false
	transition(new_state)


func _shake_sprite(shake_duration: float) -> void:
	if not _shake_initialized:
		_shake_base_x = enemy_sprite.position.x
		_shake_initialized = true

	if _shake_tween and _shake_tween.is_valid():
		_shake_tween.kill()

	enemy_sprite.position.x = _shake_base_x

	var amplitude := 10.0 # Pixels to the left/right
	var step_time := 0.035 # Smaller = more violent jitter
	var steps := maxi(1, int(shake_duration / step_time))

	_shake_tween = create_tween()
	for i in range(steps):
		var progress := float(i) / float(steps)
		# Slight taper at the end; use 1.0 for constant violence
		var falloff := 1.0 - progress * 0.4
		var direction := -1.0 if i % 2 == 0 else 1.0
		var target_x := _shake_base_x + direction * amplitude * falloff
		_shake_tween.tween_property(enemy_sprite, "position:x", target_x, step_time)

	_shake_tween.tween_property(enemy_sprite, "position:x", _shake_base_x, step_time)


func _on_priming_timer_timeout() -> void:
	exit_state("Explode")
