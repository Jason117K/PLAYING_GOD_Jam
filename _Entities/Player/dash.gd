extends State

@onready var player : CharacterBody2D = _finite_state_machine.get_parent()

@export var dash_distance: float = 200.0
@export_range(0.01, 2.0, 0.01, "suffix:s") var dash_time: float = 0.2
@export_range(0.0, 30.0, 0.1, "suffix:s") var dash_cooldown: float = 5.0

@export var boost_dash = false
@export var boost_dash_mult := 2.0

# How directly the dash must hit a surface to count as "hitting a wall".
# A dot product below this (normal vs. dash direction) stops the dash;
# near-parallel contact, like brushing a wall you're hugging, does not.
const WALL_HIT_THRESHOLD := -0.1


const DASH_ANIMS := [
	"dash_up",        # 0: rear thrusters fire
	"dash_up_right",  # 1
	"dash_right",          # 2: left-side thrusters fire
	"dash_down_right",     # 3
	"dash_down",           # 4: front thrusters fire
	"dash_down_left",      # 5
	"dash_left",           # 6: right-side thrusters fire
	"dash_up_left",   # 7
]


var facing := Vector2.RIGHT
var dash_dir := Vector2.ZERO
var dash_remaining := 0.0
var dash_input_dir : Vector2 

var state_entered := false 


func _ready() -> void:
	player.player_knocked_back.connect(_end_dash)
	
	
func enter() -> void:
	if debug:
		print("Player Should Dash")
	player.set_collision_mask_value(5,false)
	dash_input_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	_start_dash()


func _start_dash() -> void:
	#print("Start Dash")
	if !player.will_boost_dash:
		dash_dir = player.facing
		dash_remaining = dash_distance
	else:
		#print("PLAYER BOOST DASHED")
		dash_dir = player.knockback_direction
		dash_remaining = dash_distance * boost_dash_mult
	player.velocity = Vector2.ZERO
	play_dash_animation(dash_input_dir)
	state_entered = true
	
	
func play_dash_animation(_move_dir: Vector2) -> void:
	var current_facing = (player.get_global_mouse_position() - player.global_position).normalized()
	var relative = current_facing.angle_to(_move_dir)
	# Snap to one of 8 slices of 45° (PI/4) each.
	var index := posmod(roundi(relative / (PI / 4.0)), 8)
	play_anim(DASH_ANIMS[index],player.dash_anim_sprite_comp)
	
	
func play_anim(anim_name: String,anim_sprite : AnimatedSprite2D) -> void:
	# Only switch when it changes, so the animation doesn't restart every frame.
	#print("Play ", anim_name, " current anim is ",anim_sprite.animation )
	if anim_sprite.animation != anim_name:
		#print("Play ", anim_name)
		anim_sprite.play(anim_name)	

func update(delta: float) -> void:
	var dash_speed := dash_distance / maxf(dash_time, 0.001)

	var step := minf(dash_speed * delta, dash_remaining)
	dash_remaining -= step

	var collision : KinematicCollision2D = player.move_and_collide(dash_dir * step)

	if collision:
		var normal := collision.get_normal()
		if normal.dot(dash_dir) < WALL_HIT_THRESHOLD:
			_end_dash()
			return
		player.move_and_collide(collision.get_remainder().slide(normal))

	if dash_remaining <= 0.0:
		_end_dash()
			

func _end_dash() -> void:
	
	if state_entered:
		if debug:
			print("Player End Dash")
		state_entered = false
		transition("Idle")
		#print("End Dash111")
		player.dash_cooldown_left = dash_cooldown
		player.velocity = Vector2.ZERO
		player.set_collision_mask_value(5,true)
		
