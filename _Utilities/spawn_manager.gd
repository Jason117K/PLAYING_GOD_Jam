extends Node

@export var debug := false 
@export var all_spawn_thresholds : Array[Enemy_Spawn_Threshold]

@onready var level := get_parent()

var all_enemies := []
var spawn_points_container


func _ready() -> void:
	Global.register_spawn_manager(self)
	if !spawn_points_container.all_spawn_points_set.is_connected(setup_threshold_spawn_locations):
		spawn_points_container.all_spawn_points_set.connect(setup_threshold_spawn_locations)	


func initial_spawn()->void:
	if debug:
		print("Global Spawn Initial Enemies Args are : ")
		print("----------------")
		print(Global.teleport_spyder_scene)
		print(spawn_points_container.initial_spider_spawn)
		print(2)
		print("----------------")
	Global.spawn_enemies.emit(Global.teleport_spyder_scene,
								spawn_points_container.initial_spider_spawn,
								2)


func setup_threshold_spawn_locations()->void:
	if debug:
		print("Wave 2 Container stuff is ", spawn_points_container.wave_2_spider_spawn_locations)
	for threshold in all_spawn_thresholds:
		set_threshold_spawn_locations(threshold,spawn_points_container.wave_2_spider_spawn_locations)
	
	
func set_threshold_spawn_locations(threshold_to_set,spawn_locations)->void:
	threshold_to_set.add_spawn_location_array(spawn_locations)
	

func add_enemy(new_enemy : CharacterBody2D)->void:
	if debug:
		print("Should add enemy, ", new_enemy)
	all_enemies.append(new_enemy)
	new_enemy.this_enemy_died.connect(enemy_died)


func enemy_died(dead_enemy : CharacterBody2D)->void:
	if debug:
		print(dead_enemy , " is now dead")
		
	for threshold in all_spawn_thresholds:
		if debug:
			print(threshold.enemy_types_to_die.size() , " : size of Checking Threshold ", threshold)
		for count in threshold.enemy_types_to_die.size():
			if debug:
				print("Dead Enemy Type : ", dead_enemy.enemy_type)
				print("Num Enemies that need to die", threshold.enemy_types_to_die[count])
			if dead_enemy.enemy_type == threshold.enemy_types_to_die[count]:
				if debug:
					print("Should Call Enemy Died")
				threshold.enemy_died(count)
				
	for threshold in all_spawn_thresholds.duplicate():
		if threshold.has_spawned_enemies:
			all_spawn_thresholds.erase(threshold)
		



func spawn_given_enemies(enemy_type_to_spawn : PackedScene, 
							spawn_locations : Array,
							num_enemies : int)->void:
	if debug:
		print("Should Spawn Given Enemies : ")
		print("Enemy Type is : ", enemy_type_to_spawn)
		print("Enemy Locations are : ", spawn_locations)
		print("Num Enemies is : ",num_enemies)
	
	for x in num_enemies:
		var new_enemy = enemy_type_to_spawn.instantiate()
		
		if spawn_locations[x] is Marker2D:
			new_enemy.global_position = spawn_locations[x].global_position 
		else:
			new_enemy.global_position = spawn_locations[x]

		Global.game_controller.spawn_enemy(new_enemy)
		
		
		
		
		
