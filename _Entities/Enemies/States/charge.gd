extends State

@export var max_charge: int = 100
@export var charge_per_second: int = 1

var current_charge: int = 0

@onready var enemy: Enemy = _finite_state_machine.get_parent()
@onready var charge_timer := $ChargeTimer


func enter() -> void:
	if debug:
		print(self, " : Enemy Entering Charge State")
	current_charge = 0
	charge_timer.start()
	enemy.anim_sprite_comp.play("walk")


func update(_delta: float) -> void:
	enemy.look_at(enemy.player.global_position)


func exit_state(new_state := "Stun") -> void:
	charge_timer.stop()
	transition(new_state)


func _on_charge_timer_timeout() -> void:
	current_charge = current_charge + charge_per_second
	if current_charge >= max_charge:
		exit_state("Teleport")
	charge_timer.start()
