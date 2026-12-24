extends State

#@export var lunge_distance : float = 300
@export var lunge_speed : float = 500 
@export var lunge_damage : float = 20
@export var stop_lunge_distance : float = 75 


@onready var enemy : MechEnemy = _finite_state_machine.get_parent()


func enter() -> void:
	if debug:
		print(self, " : Enemy Entering Lunge State")
	enemy.lunge_speed = lunge_speed
	enemy.stop_lunge_distance = stop_lunge_distance
	enemy.start_lunge()
	
	
func update(_delta: float) -> void:
	pass

func exit_state(new_state : String = "Hunt")->void:
	if debug:
		print("Exiting Lunge State to ", new_state)
	transition(new_state)
