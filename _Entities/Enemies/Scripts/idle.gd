extends State

@onready var enemy : MechEnemy = _finite_state_machine.get_parent()

@export var primary_state := "Shoot"

func enter() -> void:
	if debug:
		print(self, " : Enemy Entering Idle State")


func update(_delta: float) -> void:
	if enemy.player != null:
		exit_state(primary_state)


func exit_state(new_state : String = "Stun")->void:
	if enemy.spawn_finished:
		transition(new_state)
