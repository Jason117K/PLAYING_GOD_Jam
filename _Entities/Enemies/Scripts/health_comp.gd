extends Node

@export var debug := false 

@onready var enemy_root = get_parent()

var health_bar :TextureProgressBar
var health : float 
var max_health: float


func _ready() -> void:
	health = enemy_root.health
	max_health = enemy_root.max_health


func take_damage(damage : float, stun_to_add : float = 0.1)->void:
	health = health - damage
	enemy_root.add_stun(stun_to_add)
	health_bar.value = health
	if debug:
		print(enemy_root.get_name() , " Health Is Now ", health)
	if health <= 0:
		enemy_root.die()
		return
