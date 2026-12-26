extends Node

@export var debug := false 
@export var is_invulnerable := false
@export var execution_chance := 0.5

@onready var enemy_root = get_parent()

var health_bar :TextureProgressBar
var health : float 
var max_health: float
var execute_threshold : float 
var execution_disabled : bool = false
var execution_enabled : bool = false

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
		
	if stun_to_add < 1: #Must be projectile
		AudioManager.create_audio(SoundEffect.SOUND_EFFECT_TYPE.PLAYER_PROJECTILE_HIT)
	else:
		AudioManager.create_audio(SoundEffect.SOUND_EFFECT_TYPE.PILE_BUNKER_HIT)
	
	health = health - damage
	enemy_root.add_stun(stun_to_add)
	health_bar.value = health
	
	
	if debug:
		print(enemy_root.get_name() , " Health Is Now ", health)
		
		
	if health <= execute_threshold && !enemy_root.play_execution:
		if execution_enabled:
			pass
		else:
			if execution_disabled:
				pass
			else:
				if debug:
					print("Execute Threshold was : ", execute_threshold)
					print(enemy_root.get_name() , " Emit Execution Ready ", health)
				if randf() < execution_chance and !execution_disabled:
					execution_ready.emit()
				else:
					execution_disabled = true
				return
	if enemy_root.play_execution && stun_to_add > 1:
		enemy_root.execute_death()
		return
	if health <= 0:
		if stun_to_add > 1:
			enemy_root.slow_die()
		else:
			enemy_root.die()
		return
