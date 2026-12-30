extends State

@export var max_charge: int = 100
@export var charge_per_second: int = 1

var _current_charge: int = 0

@onready var _enemy: Enemy = _finite_state_machine.get_parent()
@onready var _charge_timer := $ChargeTimer


func enter() -> void:
	if debug:
		print(self, " : Enemy Entering Charge State")
	_current_charge = 0
	_charge_timer.start()
	_enemy.anim_sprite_comp.play("walk")


func update(_delta: float) -> void:
	_enemy.look_at(_enemy.player.global_position)


func exit_state(new_state := "Stun") -> void:
	_charge_timer.stop()
	transition(new_state)


func _on_charge_timer_timeout() -> void:
	_current_charge = _current_charge + charge_per_second
	if _current_charge >= max_charge:
		exit_state("Teleport")
	_charge_timer.start()
