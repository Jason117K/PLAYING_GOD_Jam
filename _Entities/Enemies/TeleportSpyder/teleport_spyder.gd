class_name Teleport_Spyder extends MechEnemy



func projectile_knockback(knockback_source,supplied_knockback_force)->void:
	if not is_instance_valid(knockback_source):
		return
	var knockback_direction = (knockback_source.global_position - global_position).normalized()
	apply_knockback(-1 * knockback_direction, supplied_knockback_force, knockback_duration)
