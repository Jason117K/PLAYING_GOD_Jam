extends Node

signal all_spawn_points_set

@export var initial_spider_spawn: Array[Marker2D]
@export var wave_2_spider_spawn_markers: Array[Marker2D]

var wave_2_spider_spawn_locations: Array[Vector2]

@onready var _spawn_manager := get_parent()


func _ready() -> void:
	_spawn_manager.spawn_points_container = self
	Global.register_spawn_points_container(self)
	all_spawn_points_set.connect(_spawn_manager.setup_threshold_spawn_locations)
	for marker in wave_2_spider_spawn_markers:
		wave_2_spider_spawn_locations.append(marker.global_position)

	all_spawn_points_set.emit()
