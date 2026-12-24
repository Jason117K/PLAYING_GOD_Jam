class_name Teleport_Spyder extends MechEnemy

@onready var hurtbox_collision_shape = $HurtboxComp


func get_hurtbox_collision()->CollisionShape2D:
	return hurtbox_collision_shape 
