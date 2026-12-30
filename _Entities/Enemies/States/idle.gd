extends State

@export var primary_state := "Shoot"

@onready var _enemy: Enemy = _finite_state_machine.get_parent()


func enter() -> void:
	if debug:
		print(self, " : Enemy Entering Idle State")


func update(_delta: float) -> void:
	if _enemy.player != null:
		exit_state(primary_state)


func exit_state(new_state := "Stun") -> void:
	if _enemy.spawn_finished:
		transition(new_state)
