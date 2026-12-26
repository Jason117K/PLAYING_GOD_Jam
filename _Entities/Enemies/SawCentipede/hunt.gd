extends State

@export var activate_lunge_distance : float = 100  
@export var lunge_overshoot_distance : float = 500 
@onready var enemy : MechEnemy = _finite_state_machine.get_parent()


func enter() -> void:
	if debug:
		print(self, " : Enemy Entering Hunt State")
	enemy.overshoot_distance = lunge_overshoot_distance


func update(_delta: float) -> void:
	if enemy.spawn_finished:
		if enemy.head_sprite.global_position.distance_to(
			enemy.player.global_position) < activate_lunge_distance:
			if debug:
				print("Enter Lunge State")
			exit_state("Lunge")

func exit_state(new_state : String = "Stun")->void:
	transition(new_state)
