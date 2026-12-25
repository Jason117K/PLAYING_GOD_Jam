extends Area2D

@export var pile_bunker : AnimatedSprite2D
@export var debug := false 

@onready var player := get_parent()

#Damages Enemies
func _on_body_entered(body: Node2D) -> void:
	if debug:
		print(self, " entered by body ", body)
	#player.boost_hit(body)
	if body.has_method("take_damage"):
		pile_bunker.hit_successful = true
		body.take_damage(player.get_pb_damage(),player.get_pb_stun())
		if body.get_health()>0:
			player.boost_hit(body)
			body.hit(player)

#Counters Enemy Attacks
func _on_area_entered(area: Area2D) -> void:
	#print(self, " entered by area ", area)
	if area.is_in_group("Parryable"):
		area.parry(player.global_transform.x)
		
