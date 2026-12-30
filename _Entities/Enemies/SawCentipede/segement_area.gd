extends Area2D

@export var debug := false

var contact_damage : float 
var this_knockback_force_val : float

@onready var enemy := $"../../../.."

signal segment_take_damage(damage : float, stun_amount : float)

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	set_collision_mask_value(1,true)

func take_damage(damage,stun_value := 0.1)->void:
	segment_take_damage.emit(damage,stun_value)
	
func can_take_damage()->bool:
	return owner.can_take_damage()

func get_damage()->float:
	return contact_damage
	
func _on_body_entered(body: Node2D) -> void:
	if debug:
		print("BODY WAS ENTERED ", body)
	if body.is_in_group("player"):
		if debug:
			print("Player Made Contact With : ",body)
		body.knockback_hit(self,this_knockback_force_val,(global_transform.x).orthogonal())
		body.take_damage(contact_damage)

func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if Global.player.is_executing:
		return 
	if event is InputEventMouseButton && event.is_pressed():
		if event.is_action_pressed("lock_on"):
			enemy.lock_on_requested.emit(self)
