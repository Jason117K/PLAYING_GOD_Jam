extends Area2D

var debug := false
var damage
var velocity
var projectile_range
var _distance_travelled := 0.0
var _is_ready = false
var _is_parried := false

@onready var _trail := $Trail


func _ready() -> void:
	_is_ready = true

	#print("Current Direction of Projectile is ", self.global_transform.x)
	#print(self, " Projectile Spawned")


func _process(delta: float) -> void:
	if _is_ready:
		var step = velocity * delta
		position += transform.x * step
		_distance_travelled += step
		if _distance_travelled >= projectile_range:
			#print("Travelled too far will queue free ", self)
			queue_free()


func parry(new_direction: Vector2):
	if not _is_parried:
		_is_parried = true
		StyleManager.register(StyleManager.Action.PARRY)
	#rotation = new_direction
	#print("New Direction is : ", new_direction)
	#self.look_at(new_direction)
	self.global_transform.x = new_direction
	velocity = velocity * 2
	self.set_collision_mask_value(5, true)
	self.set_collision_mask_value(1, false)


func _on_body_entered(body: Node2D) -> void:
	if debug:
		print(self, " entered by body ", body)
	if body.has_method("take_damage"):
		if body.has_method("can_take_damage"):
			if _is_parried and body.can_take_damage():
				StyleManager.register(StyleManager.Action.PARRIED_HIT)
		body.take_damage(damage)
	if body.has_method(&"take_hit"):
		body.take_hit(global_position, global_transform.x.normalized())
	_trail.detach()
	queue_free()
