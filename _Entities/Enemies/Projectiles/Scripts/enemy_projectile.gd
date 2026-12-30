extends Area2D

@onready var trail := $Trail

var debug := false
var damage 
var velocity
var projectile_range
var distance_travelled := 0.0
var is_ready = false
var is_parried := false


func _ready() -> void:
	is_ready = true 
	
	#print("Current Direction of Projectile is ", self.global_transform.x)
	#print(self, " Projectile Spawned")


func _process(delta: float) -> void:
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
		if body.has_method("can_take_damage"):
			if is_parried and body.can_take_damage():
				StyleManager.register(StyleManager.Action.PARRIED_HIT)
		body.take_damage(damage)
	if body.has_method(&"take_hit"):
		body.take_hit(global_position, global_transform.x.normalized())
	trail.detach()
	queue_free()


func parry(new_direction : Vector2):
	if not is_parried:
		is_parried = true
		StyleManager.register(StyleManager.Action.PARRY)
	#rotation = new_direction
	#print("New Direction is : ", new_direction)
	#self.look_at(new_direction)
	self.global_transform.x = new_direction
	velocity = velocity * 2
	self.set_collision_mask_value(5,true)
	self.set_collision_mask_value(1,false)
	
	
