extends Node

@onready var spawn_manager := get_parent()

@export var initial_spider_spawn : Array[Marker2D]
@export var wave_2_spider_spawn_markers : Array[Marker2D]

var wave_2_spider_spawn_locations : Array[Vector2]

signal all_spawn_points_set 


func _ready() -> void:
	spawn_manager.spawn_points_container = self
	Global.register_spawn_points_container(self)
	all_spawn_points_set.connect(spawn_manager.setup_threshold_spawn_locations)
	for marker in wave_2_spider_spawn_markers:
		wave_2_spider_spawn_locations.append(marker.global_position)
	
	all_spawn_points_set.emit()
	
