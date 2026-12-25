extends Node

@export var debug := false 

@onready var enemy_root = get_parent()

var health_bar :TextureProgressBar
var health : float 
var max_health: float
var execute_threshold : float 

signal execution_ready

func _ready() -> void:
	health = enemy_root.health
	max_health = enemy_root.max_health
	execute_threshold = enemy_root.execute_threshold 
	print(enemy_root.get_name(), " has execute threshold of : ",execute_threshold)

func set_execution_threshold()->void:
	execute_threshold = enemy_root.execute_threshold 
	print(enemy_root.get_name(), " has execute threshold of : ",execute_threshold)	


func take_damage(damage : float, stun_to_add : float = 0.1)->void:
	health = health - damage
	enemy_root.add_stun(stun_to_add)
	health_bar.value = health
	if debug:
		print(enemy_root.get_name() , " Health Is Now ", health)
	if health <= execute_threshold && !enemy_root.play_execution:
		print("Execute Threshold was : ", execute_threshold)
		print(enemy_root.get_name() , " Emit Execution Ready ", health)
		execution_ready.emit()
		return
	if enemy_root.play_execution && damage > 10:
		enemy_root.execute_death()
		return
	if health <= 0:
		enemy_root.die()
		return
