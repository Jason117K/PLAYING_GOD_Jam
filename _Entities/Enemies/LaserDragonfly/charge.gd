extends State


@export var max_charge := 100 
@export var charge_per_second := 1

@onready var enemy :MechEnemy= _finite_state_machine.get_parent()
@onready var charge_timer := $ChargeTimer

var current_charge := 0 


func enter() -> void:
	if debug:
		print(self, " : Enemy Entering Charge State")
	current_charge = 0
	charge_timer.start()
	enemy.anim_sprite_comp.play("walk")


func update(_delta: float) -> void:
	enemy.look_at(enemy.player.global_position)


func exit_state(new_state : String = "Stun")->void:
	charge_timer.stop()
	transition(new_state)


func _on_charge_timer_timeout() -> void:
	current_charge = current_charge + charge_per_second
	if current_charge >= max_charge:
		exit_state("Teleport")
	charge_timer.start()
		
