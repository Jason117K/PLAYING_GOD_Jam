extends Node2D

@export var debug:= false 
@export var knockback_amount := 25 

var damage 
var stun_value
var velocity : float
var projectile_range
var distance_travelled := 0.0
var is_ready = false


func _ready() -> void:
	is_ready = true 
	#print(self, " Projectile Spawned")


func _physics_process(delta: float) -> void:
	if is_ready:
		var step = velocity * delta
		position += transform.x * step
		distance_travelled += step
		if distance_travelled >= projectile_range:
			#print("Travelled too far will queue free ", self)
			queue_free()


func _on_body_entered(body: Node2D) -> void:
	if debug:
		print(self, " entered by body ", body)
	if body.has_method("take_damage"):
		body.take_damage(damage,stun_value)
	if body.has_method(&"take_hit"):
		body.take_hit(global_position, global_transform.x.normalized())
		body.projectile_knockback(self,knockback_amount)
		queue_free()


func _on_area_entered(area: Area2D) -> void:
	if debug:
		print(self, " entered by body ", area)
	if area.has_method("take_damage"):
		area.take_damage(damage,stun_value)
		queue_free()
