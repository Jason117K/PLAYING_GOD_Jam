extends State


@export var explode_anim_name := "explode"

@onready var enemy : MechEnemy = _finite_state_machine.get_parent()

signal explode


func enter() -> void:
	if debug:
		print(self, " : Enemy Entering Explode State")
	enemy.anim_sprite_comp.play(explode_anim_name)


func update(_delta: float) -> void:
	pass

	

func exit_state(new_state : String = "Idle")->void:
	transition(new_state)


func _on_animated_sprite_2d_animation_finished() -> void:
	if enemy.anim_sprite_comp.animation == explode_anim_name:
		explode.emit()
		
