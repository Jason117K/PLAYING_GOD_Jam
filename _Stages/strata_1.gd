class_name Strata extends Node2D


@export var debug := false


func _ready() -> void:
	if debug:
		print("Spawn Initial Enemies")
	Global.spawn_manager.initial_spawn()
