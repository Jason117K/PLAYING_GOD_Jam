extends EnhancedAnimatedSprite2D

#@onready var player = get_parent()
@export var shoot_frame: int = 7
@export var debug := false

var player: CharacterBody2D
var _is_shooting := false
var _fire_rate = 500


func _ready() -> void:
	super()


func _unhandled_input(event: InputEvent) -> void:
	if player.is_executing:
		return
	if event is InputEventMouseButton:
		if event.is_action_pressed("shoot"):
			if debug:
				print("Should Shoot")
			if _is_shooting:
				return
			else:
				_is_shooting = true
				var length: float = _get_animation_length("shoot")
				var speed = length / (60.0 / _fire_rate)
				play("shoot", speed)
			#print("Shoooting")
		else:
			#print("NOT Shoooting")
			_is_shooting = false


func _get_animation_length(anim: StringName) -> float:
	var total_relative := 0.0
	for i in sprite_frames.get_frame_count(anim):
		total_relative += sprite_frames.get_frame_duration(anim, i)
	return total_relative / sprite_frames.get_animation_speed(anim) # FPS


func _on_frame_changed() -> void:
	if frame == shoot_frame:
		player.shoot_projectile()
		#print("Current Direction of Player is ", player.global_transform.x)


func _on_animation_looped() -> void:
	if not _is_shooting:
		stop()
