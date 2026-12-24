class_name Strata extends Node2D


@export var debug := false

@onready var player_spawn_point : Marker2D = $PlayerSpawnPoint


func _ready() -> void:
	if debug:
		print("Spawn Initial Enemies")
	Global.spawn_manager.initial_spawn()


func get_default_player_spawn()->Vector2:
	return player_spawn_point.global_position
