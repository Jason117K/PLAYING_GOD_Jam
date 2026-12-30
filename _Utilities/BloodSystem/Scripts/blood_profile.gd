class_name BloodProfile
extends Resource

@export var droplet_count: int = 24
@export_range(0, 90, 1, "radians_as_degrees") var spread := deg_to_rad(18.0)
@export var min_distance := 8.0
@export var max_distance := 72.0
@export var speed := 260.0
@export var max_droplet_size: int = 3
@export var airborne_color := Color("c1121f")
@export var stain_colors: Gradient
@export var stain_textures: Array[Texture2D]
@export_flags_2d_physics var wall_mask: int = 1
