extends Node

var game_controller : GameController
var game_music_player : AudioStreamPlayer 
var menu_music_player : AudioStreamPlayer 

var player : CharacterBody2D
var player_health_bar : ProgressBar
var camera : PlayerCamera
var all_enemies := []
var spawn_manager : Node 
var spawn_points_container : Node
var enemy_type_dict = {Enemy_Types.TELEPORT_SPYDER:teleport_spyder_scene,
						Enemy_Types.LASER_DRAGONFLY:laser_dragonfly_scene,
						Enemy_Types.BOMB_SPYDER:bomb_spyder_scene,
						Enemy_Types.SAW_CENTIPEDE:saw_centipede_scene}
var debug := false

const teleport_spyder_scene := preload("res://_Entities/Enemies/TeleportSpyder/teleport_spyder.tscn")
const laser_dragonfly_scene := preload("res://_Entities/Enemies/LaserDragonfly/laser_dragonfly.tscn")
const bomb_spyder_scene := preload("res://_Entities/Enemies/BombSpider/bomb_spider.tscn")
const saw_centipede_scene := preload("res://_Entities/Enemies/SawCentipede/Saw_Centipede.tscn")

enum Enemy_Types{
	TELEPORT_SPYDER,
	LASER_DRAGONFLY,
	BOMB_SPYDER,
	SAW_CENTIPEDE
}

signal spawn_enemies(enemy_type_to_spawn : PackedScene, 
						spawn_locations : Array[Vector2],
						num_enemies : int,
						awaken : bool)


func register_player(new_player : CharacterBody2D)->void:
	player = new_player
	player.set_health_bar(player_health_bar)
	player.health_comp.damaged.connect(StyleManager.reset_combo)
	StyleManager.start_run()


func register_enemy(new_enemy : CharacterBody2D)->void:
	all_enemies.append(new_enemy)
	
	new_enemy.lock_on_requested.connect(player.lock_on_to_enemy)
	new_enemy.break_lock_on.connect(player.disable_lock_on)
	new_enemy.player = player
	new_enemy.is_being_executed.connect(execution_started)
	new_enemy.execution_finished.connect(execution_finished)
	
	spawn_manager.add_enemy(new_enemy)

func register_camera(new_camera : PlayerCamera)->void:
	camera = new_camera
	
func execution_started()->void:
	player.start_execution()


func execution_finished()->void:
	player.finish_execution()
	

func register_player_health_bar(new_health_bar : ProgressBar)->void:
	player_health_bar = new_health_bar
	
	
func register_spawn_manager(new_spawn_manager : Node)->void:
	spawn_manager = new_spawn_manager
	spawn_enemies.connect(spawn_manager.spawn_given_enemies)
	
func register_spawn_points_container(new_spawn_points_container)->void:
	spawn_points_container = new_spawn_points_container
