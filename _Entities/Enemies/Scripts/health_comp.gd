extends Node

@export var debug := false 
@export var is_invulnerable := false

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
	if debug:
		print(enemy_root.get_name(), " has execute threshold of : ",execute_threshold)

func set_execution_threshold()->void:
	execute_threshold = enemy_root.execute_threshold 
	if debug:
		print(enemy_root.get_name(), " has execute threshold of : ",execute_threshold)	


func take_damage(damage : float, stun_to_add : float = 0.1)->void:
	if is_invulnerable:
		return
	if stun_to_add < 10: #Must be projectile
		AudioManager.create_audio(SoundEffect.SOUND_EFFECT_TYPE.PLAYER_PROJECTILE_HIT)
	else:
		AudioManager.create_audio(SoundEffect.SOUND_EFFECT_TYPE.PILE_BUNKER_HIT)
	
	health = health - damage
	enemy_root.add_stun(stun_to_add)
	health_bar.value = health
	if debug:
		print(enemy_root.get_name() , " Health Is Now ", health)
	if health <= execute_threshold && !enemy_root.play_execution:
		if debug:
			print("Execute Threshold was : ", execute_threshold)
			print(enemy_root.get_name() , " Emit Execution Ready ", health)
		execution_ready.emit()
		return
	if enemy_root.play_execution && stun_to_add > 10:
		enemy_root.execute_death()
		return
	if health <= 0:
		enemy_root.die()
		return
