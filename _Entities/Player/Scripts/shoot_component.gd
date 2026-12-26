extends Node

# firing variables, can be read from stats, or set my other node, but have the variables 

@onready var player := get_parent()
@onready var projectile_spawn_point := $"../Visuals/Body_Sprite/ProjectileSpawnPoint"

@export var fire_rate : int = 180
@export var damage : int = 4
@export var bullet_velocity = 100
@export var projectile_range = 9001
@export var stun_value := 0.1

var projectile_scene := preload("res://_Entities/Player/Scenes/player_projectile.tscn")
var bullet_spread_amount     # How far away from aiming bullets can deviate
var bullet_spread_intensity  # How often that deviation occurs


func shoot_projectile(target_position := Vector2(0,0))->void:
	AudioManager.create_audio(SoundEffect.SOUND_EFFECT_TYPE.PLAYER_PROJECTILE_SHOOT)
	Global.camera.screen_shake(3,3)
	var projectile = projectile_scene.instantiate()
	projectile.rotation = player.rotation 
	projectile.global_position = projectile_spawn_point.global_position
	projectile.velocity = bullet_velocity
	projectile.damage = damage 
	projectile.projectile_range = projectile_range
	projectile.stun_value = stun_value
	if target_position: 
		projectile.rotation = (target_position - projectile.global_position).angle()
	#get_tree().current_scene.add_child(projectile)
	Global.game_controller.entity_root.add_child(projectile)
