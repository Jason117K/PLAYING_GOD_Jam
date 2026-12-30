extends Node

# firing variables, can be read from stats, or set my other node, but have the variables 

@onready var player := get_parent()
@onready var projectile_spawn_point := $"../Visuals/Body_Sprite/ProjectileSpawnPoint"
@onready var visuals : DashVisuals = $"../Visuals"

@export var fire_rate : int = 180
@export var damage : int = 4
@export var bullet_velocity = 100
@export var projectile_range = 9001
@export var stun_value := 0.1

@export_group("Body Recoil")
@export var use_recoil := true
## How far the sprites are pushed back, in pixels (random between x and y).
@export var recoil_distance := Vector2(2.0, 5.0)
## 1 = no stretch.
@export_range(0.8, 1.5, 0.05) var recoil_stretch := 1.1

@export_group("Shell Casings")
@export var use_casings := true
## Length and thickness in art pixels.
@export var casing_size := Vector2i(5, 2)
@export var casing_color := Color("efc04b")
## Launch speed in pixels per second (random between x and y).
@export var casing_speed := Vector2(70.0, 140.0)
## How far behind the muzzle casings appear.
@export var casing_back_offset := 14.0
## Eject to the player's left instead of the right.
@export var casing_eject_left := false
## Seconds a casing stays on the floor before fading.
@export var casing_rest_time := 6.0

var projectile_scene := preload("res://_Entities/Player/Scenes/player_projectile.tscn")
var bullet_spread_amount     # How far away from aiming bullets can deviate
var bullet_spread_intensity  # How often that deviation occurs


func shoot_projectile(target_position := Vector2(0,0))->void:
	#AudioManager.create_audio(SoundEffect.SOUND_EFFECT_TYPE.PLAYER_PROJECTILE_SHOOT)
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
	
	# Visual effects. These run last so recoil can't move this shot's spawn point.
	var shot_dir := Vector2.from_angle(projectile.rotation)
	if use_casings:
		_eject_casing(shot_dir)
	if use_recoil:
		visuals.kick(shot_dir, randf_range(recoil_distance.x, recoil_distance.y), recoil_stretch)


func _eject_casing(shot_dir: Vector2) -> void:
	var casing := ShellCasing.new()
	casing.size = casing_size
	casing.color = casing_color
	casing.rest_time = casing_rest_time
	
	var entity_root : Node = Global.game_controller.entity_root
	entity_root.add_child(casing)
	entity_root.move_child(casing, 0)  # Draw underneath the other entities.
	var eject_point : Vector2 = projectile_spawn_point.global_position - shot_dir * casing_back_offset
	
	# Out to the side and slightly backward.
	var side := -1.0 if casing_eject_left else 1.0
	var eject_dir := shot_dir.rotated(side * randf_range(PI * 0.5, PI * 0.75))
	casing.launch(eject_point, eject_dir * randf_range(casing_speed.x, casing_speed.y))
