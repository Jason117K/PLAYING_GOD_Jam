extends State

@export var enemy_sprite_comp: AnimatedSprite2D
@export var stun_time := 4.0

@onready var _enemy: Enemy = _finite_state_machine.get_parent()
@onready var _stun_timer: Timer = $Stun


func enter() -> void:
	if debug:
		print(self, " : Enemy Entering Stun State")
	enemy_sprite_comp.stop()
	_stun_timer.wait_time = stun_time
	_stun_timer.start()


func update(_delta: float) -> void:
	pass


func exit_state(new_state := "Idle") -> void:
	transition(new_state)


func _on_stun_timeout() -> void:
	_enemy.reset_stun()
	exit_state(_finite_state_machine.initial_state.id)
