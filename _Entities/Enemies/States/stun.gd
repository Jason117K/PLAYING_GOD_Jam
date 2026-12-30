extends State

@export var enemy_sprite_comp : AnimatedSprite2D
@export var stun_time := 4.0
 
@onready var enemy : MechEnemy = _finite_state_machine.get_parent()
@onready var stun_timer : Timer = $Stun

func enter() -> void:
	if debug:
		print(self, " : Enemy Entering Stun State")
	enemy_sprite_comp.stop()
	stun_timer.wait_time = stun_time
	stun_timer.start()


func update(_delta: float) -> void:
	pass


func exit_state(new_state : String = "Idle")->void:
	transition(new_state)


func _on_stun_timeout() -> void:
	enemy.reset_stun()
	exit_state(_finite_state_machine.initial_state.id)
