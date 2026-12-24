extends EnhancedAnimatedSprite2D


@export var return_tween_duration : float = 1 

@onready var default_position : Vector2 = Vector2(-4,-28) #position
@onready var default_rotation : float = deg_to_rad(180)
@onready var impact_fx := $ImpactFX
@onready var hitbox := $"../PB_Hitbox"
@onready var disable_hitbox_timer : Timer = $DisableHitbox

var stab_positions := [Vector2(0, 0), Vector2(-4, -28), Vector2(-11, -27),
						Vector2(10, -17), Vector2(10, -17), Vector2(10, -17), Vector2(10, -17)]
var stab_rotations := [180.0, 180.0, 174.7, -160.0, -160.0, -160.0,-160.0] # -141.8,-141.8
var _tween: Tween
var hit_successful := false

func _ready() -> void:
	super()
	default_rotation = rad_to_deg(default_rotation)
	impact_fx.hide()
	disable_hitbox_timer.timeout.connect(deactivate_hitbox)
	material = material.duplicate()
	
	
func _on_frame_changed() -> void:
	if animation != "stab":
		return

	position = stab_positions[frame]
	rotation_degrees = stab_rotations[frame]

	if _tween:
		_tween.kill()

	if frame == 4:
		activate_hitbox()
	if frame == 5:
		if hit_successful:
			impact_fx.show()
		
	if frame == 6:
		#print("non impact frame was , " , frame)
		impact_fx.hide()
		hit_successful = false
			
	var next := frame + 1
	#print("Next Is ", next , " stab_positions.size is ", stab_positions.size() , " frame is " , frame)
	if next >= stab_positions.size():
		var return_duration := return_tween_duration
		set_tween()
		_tween.tween_property(self, "position", default_position, return_duration)
		var return_delta := wrapf(default_rotation - rotation_degrees, -180.0, 180.0)
		_tween.tween_property(self, "rotation_degrees", rotation_degrees + return_delta, return_duration)
		play("idle")
		impact_fx.hide()
		hit_successful = false
		return  

	var duration := _frame_time(frame)
	
	set_tween()

	_tween.tween_property(self, "position", stab_positions[next], duration)

	# Rotate the short way round (e.g. 174.7 -> -141.8 is +43.5°, not -316.5°)
	var delta := wrapf(stab_rotations[next] - rotation_degrees, -180.0, 180.0)
	_tween.tween_property(self, "rotation_degrees", rotation_degrees + delta, duration)
	
	

func activate_hitbox()->void:
	hitbox.monitoring = true
	hitbox.monitorable = true

	disable_hitbox_timer.start()

func deactivate_hitbox()->void:
	hitbox.monitoring = false
	hitbox.monitorable = false
		

func set_tween()->void:
	_tween = create_tween()
	_tween.set_parallel(true)
	_tween.set_trans(Tween.TRANS_SINE)
	_tween.set_ease(Tween.EASE_IN_OUT)
	

# How long the given frame stays on screen, in seconds
func _frame_time(f: int) -> float:
	var fps := sprite_frames.get_animation_speed(animation)
	var relative := sprite_frames.get_frame_duration(animation, f)
	return relative / (fps * absf(speed_scale))
