extends EnhancedAnimatedSprite2D

@export var attack_anim_speed = 20
@export var default_anim_speed = 5
@export var animations_to_speed_up: Array[AnimatedSprite2D]
@onready var normal_anim_speed = self.sprite_frames.get_animation_speed(animation)


func _ready() -> void:
	super()


func get_animation_length(anim: StringName) -> float:
	var total_relative := 0.0
	for i in sprite_frames.get_frame_count(anim):
		total_relative += sprite_frames.get_frame_duration(anim, i)
	return total_relative / sprite_frames.get_animation_speed(anim) # FPS


func speed_up_animations(anim_name: String = "default") -> void:
	for sprite in animations_to_speed_up:
		sprite.sprite_frames.set_animation_speed(anim_name, attack_anim_speed)


func reset_animation_speed(anim_name: String = "default") -> void:
	for sprite in animations_to_speed_up:
		sprite.sprite_frames.set_animation_speed(anim_name, default_anim_speed)
