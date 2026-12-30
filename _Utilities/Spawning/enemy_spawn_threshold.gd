class_name Enemy_Spawn_Threshold extends Resource


@export var enemy_types_to_die : Array[Global.Enemy_Types]  #Spawn Condition 1
@export var num_enemies_to_die : Array[int]                 #Spawn Condition 2
@export var enemies_to_spawn : Array[Global.Enemy_Types]    #To Spawn Data 1
@export var num_enemies_to_spawn : Array[int]               #To Spawn Data 2
@export var debug = false
@export var awaken := false 

var spawn_locations : Array[Array] #Vector2's               #To Spawn Data 3
var has_spawned_enemies := false
var spawned_enemy_types := 0
var num_enemy_types_to_spawn = enemy_types_to_die.size()

var sets_of_dead_enemies := 0

signal increment_to_next_threshold

func enemy_died(dead_enemy_position : int)->void:
	if debug:
		print("Enemy Died and pos is ", dead_enemy_position)
		
	num_enemies_to_die[dead_enemy_position] -= 1
	if debug:
		print("num_enemies_to_die[dead_enemy_position] is ",num_enemies_to_die[dead_enemy_position])
	if num_enemies_to_die[dead_enemy_position] <= 0:
		sets_of_dead_enemies += 1 
		if sets_of_dead_enemies >= num_enemies_to_die.size():
			var count = 0
			sets_of_dead_enemies = 0
			while count < num_enemies_to_spawn.size():
				if debug:
					print("Count is ", count)
					print("Type Enemies to Spawn is ", enemies_to_spawn[count])
					print("Now Spawn Locations is ", spawn_locations)
					#print("Now Spawn Locations at count  is ", spawn_locations[count])
					print("Now Spawn Locations at count 0 is ", spawn_locations[0])
					print("Num enemies to spawn is ", num_enemies_to_spawn[count])
					print("Global Spawn Enemies Args are : ")
					print("----------------")
					print(Global.enemy_type_dict[enemies_to_spawn[count]])
					#print(spawn_locations[count])
					print(num_enemies_to_spawn[count])
					print("----------------")
				Global.spawn_enemies.emit(
							Global.enemy_type_dict[enemies_to_spawn[count]],
							spawn_locations[0],
							num_enemies_to_spawn[count],
							awaken)
				spawned_enemy_types += 1
				count += 1 
			if spawned_enemy_types >= num_enemy_types_to_spawn:
				has_spawned_enemies = true 
				increment_to_next_threshold.emit()
				
		
func add_spawn_location_array(new_spawn_locations_array : Array)->void:
	if debug:
		print("Spawn Locations WAS ",spawn_locations )
	spawn_locations.append(new_spawn_locations_array)
	if debug:
		print("Spawn Locations is now ",spawn_locations )
	
