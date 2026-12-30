class_name EnemySpawnThreshold
extends Resource

signal next_threshold_requested

@export var enemy_types_to_die: Array[Global.EnemyType] # Spawn Condition 1
@export var num_enemies_to_die: Array[int] # Spawn Condition 2
@export var enemies_to_spawn: Array[Global.EnemyType] # To Spawn Data 1
@export var num_enemies_to_spawn: Array[int] # To Spawn Data 2
@export var debug = false
@export var awaken := false

var has_spawned_enemies := false
var _spawn_locations: Array[Array] # To Spawn Data 3 (Vector2's)
var _spawned_enemy_types: int = 0
var _num_enemy_types_to_spawn = enemy_types_to_die.size()

var _sets_of_dead_enemies: int = 0


func enemy_died(dead_enemy_position: int) -> void:
	if debug:
		print("Enemy Died and pos is ", dead_enemy_position)

	num_enemies_to_die[dead_enemy_position] -= 1
	if debug:
		print(
				"num_enemies_to_die[dead_enemy_position] is ",
				num_enemies_to_die[dead_enemy_position])
	if num_enemies_to_die[dead_enemy_position] <= 0:
		_sets_of_dead_enemies += 1
		if _sets_of_dead_enemies >= num_enemies_to_die.size():
			var count = 0
			_sets_of_dead_enemies = 0
			while count < num_enemies_to_spawn.size():
				if debug:
					print("Count is ", count)
					print("Type Enemies to Spawn is ", enemies_to_spawn[count])
					print("Now Spawn Locations is ", _spawn_locations)
					#print("Now Spawn Locations at count  is ", _spawn_locations[count])
					print("Now Spawn Locations at count 0 is ", _spawn_locations[0])
					print("Num enemies to spawn is ", num_enemies_to_spawn[count])
					print("Global Spawn Enemies Args are : ")
					print("----------------")
					print(Global.enemy_type_dict[enemies_to_spawn[count]])
					#print(_spawn_locations[count])
					print(num_enemies_to_spawn[count])
					print("----------------")
				Global.enemies_spawn_requested.emit(
						Global.enemy_type_dict[enemies_to_spawn[count]],
						_spawn_locations[0],
						num_enemies_to_spawn[count],
						awaken)
				_spawned_enemy_types += 1
				count += 1
			if _spawned_enemy_types >= _num_enemy_types_to_spawn:
				has_spawned_enemies = true
				next_threshold_requested.emit()


func add_spawn_location_array(new_spawn_locations_array: Array) -> void:
	if debug:
		print("Spawn Locations WAS ", _spawn_locations)
	_spawn_locations.append(new_spawn_locations_array)
	if debug:
		print("Spawn Locations is now ", _spawn_locations)
