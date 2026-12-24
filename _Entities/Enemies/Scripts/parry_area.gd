extends Area2D



func parry(new_direction : Vector2)->void:
	get_parent().parry(new_direction)
