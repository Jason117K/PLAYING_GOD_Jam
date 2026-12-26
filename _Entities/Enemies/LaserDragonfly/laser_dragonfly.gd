class_name Laser_Dragonfly extends MechEnemy

@onready var laser_sprite := $AnimatedSprite2D/Laser
@onready var laser_sprite_2 := $AnimatedSprite2D/Laser2
@onready var all_laser_sprites : Array = [laser_sprite,laser_sprite_2]
@onready var laser_hitbox := $AnimatedSprite2D/LaserDMGArea
@onready var shoot_state := $FiniteStateMachine/Shoot
@onready var laser_warning := $AnimatedSprite2D/LaserWarning

func _ready() -> void:
	super()
	for sprite in all_laser_sprites:
		sprite.hide()
	shoot_state.all_laser_sprites = all_laser_sprites
	shoot_state.laser_sprite = laser_sprite
	shoot_state.laser_hitbox = laser_hitbox
	laser_warning.hide()


func get_laser()->AnimatedSprite2D:
	return laser_sprite


func get_laser_hitbox()->Area2D:
	return laser_hitbox
	
func projectile_knockback(knockback_source,supplied_knockback_force)->void:
	if not is_instance_valid(knockback_source):
		return
	var knockback_direction = (knockback_source.global_position - global_position).normalized()
	apply_knockback(-1 * knockback_direction, supplied_knockback_force, knockback_duration)
