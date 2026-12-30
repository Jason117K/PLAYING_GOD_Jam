extends Area2D

@export var pile_bunker: AnimatedSprite2D
@export var debug := false
@export var normal_knockback_val: int = 200
@export var death_knockback_val: int = 1000

@onready var _player := get_parent()


# Damages Enemies
func _on_body_entered(body: Node2D) -> void:
	if debug:
		print(self, " entered by body ", body)
	#_player.boost_hit(body)
	if body.has_method("take_damage"):
		pile_bunker.hit_successful = true
		Global.camera.screen_shake(4, 0.5)
		_register_hit(body)
		body.take_damage(_player.get_pb_damage(), _player.get_pb_stun())
		#_player.boost_hit(body)
		if body.get_health() > 0:
			_player.boost_hit(body)
			body.hit(_player, normal_knockback_val)
		else:
			if body.play_execution == false:
				body.hit(_player, death_knockback_val)
				_player.boost_hit(body)


func _register_hit(enemy: Enemy) -> void:
	if enemy.is_executable():
		StyleManager.register(StyleManager.Action.EXECUTION)
	elif enemy.can_take_damage():
		StyleManager.register(StyleManager.Action.MELEE_HIT)


# Counters Enemy Attacks
func _on_area_entered(area: Area2D) -> void:
	#print(self, " entered by area ", area)
	if area.is_in_group("Parryable"):
		area.parry(_player.global_transform.x)
