extends State

@onready var player : CharacterBody2D = _finite_state_machine.get_parent()
@onready var dash_fx : DashFX = player.get_node("Dash_FX")

@export var dash_distance: float = 200.0
@export_range(0.01, 2.0, 0.01, "suffix:s") var dash_time: float = 0.2
@export_range(0.0, 30.0, 0.1, "suffix:s") var dash_cooldown: float = 5.0
## 1 = constant speed. Higher = harder launch and softer stop.
@export_range(1.0, 4.0, 0.1) var dash_ease: float = 1.6

@export var boost_dash = false
@export var boost_dash_mult := 2.0
## Multiplies the camera bump and zoom on a boosted dash.
@export var boost_fx_power := 1.5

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


var dash_dir := Vector2.ZERO
var dash_total := 0.0
var dash_duration := 0.0
var dash_elapsed := 0.0
var dash_travelled := 0.0

var state_entered := false


func _ready() -> void:
	player.player_knocked_back.connect(_end_dash)


func enter() -> void:
	if debug:
		print("Player Should Dash")
	player.set_collision_mask_value(5,false)
	_start_dash()


func _start_dash() -> void:
	#AudioManager.create_2d_audio_at_location(player.global_position,SoundEffect.SOUND_EFFECT_TYPE.PLAYER_BOOST_DASH)
	var boosted : bool = player.will_boost_dash
	if boosted:
		dash_dir = player.knockback_direction.normalized()
		dash_total = dash_distance * boost_dash_mult
	else:
		dash_dir = player.facing.normalized()
		dash_total = dash_distance
	# A boosted dash goes further at the same average speed, as before.
	dash_duration = dash_time * dash_total / maxf(dash_distance, 0.001)
	dash_elapsed = 0.0
	dash_travelled = 0.0
	player.velocity = Vector2.ZERO
	play_dash_animation(dash_dir)
	state_entered = true
	dash_fx.start(dash_dir, boost_fx_power if boosted else 1.0)


func play_dash_animation(_move_dir: Vector2) -> void:
	# The player's own X axis is where it is aiming, with or without lock-on.
	var relative := player.global_transform.x.angle_to(_move_dir)
	# Snap to one of 8 slices of 45° (PI/4) each.
	var index := posmod(roundi(relative / (PI / 4.0)), 8)
	play_anim(DASH_ANIMS[index],player.dash_anim_sprite_comp)


func play_anim(anim_name: String,anim_sprite : AnimatedSprite2D) -> void:
	# Only switch when it changes, so the animation doesn't restart every frame.
	if anim_sprite.animation != anim_name:
		anim_sprite.play(anim_name)


func update(delta: float) -> void:
	dash_fx.tick(dash_dir, delta)

	dash_elapsed += delta
	var t := minf(dash_elapsed / maxf(dash_duration, 0.001), 1.0)
	var target := dash_total * (1.0 - pow(1.0 - t, dash_ease))
	var step := target - dash_travelled
	dash_travelled = target

	var collision : KinematicCollision2D = player.move_and_collide(dash_dir * step)

	if collision:
		var normal := collision.get_normal()
		if normal.dot(dash_dir) < WALL_HIT_THRESHOLD:
			_end_dash()
			return
		player.move_and_collide(collision.get_remainder().slide(normal))

	if t >= 1.0:
		_end_dash()


func _end_dash() -> void:
	if state_entered:
		if debug:
			print("Player End Dash")
		state_entered = false
		transition("Idle")
		player.dash_cooldown_left = dash_cooldown
		player.velocity = Vector2.ZERO
		player.set_collision_mask_value(5,true)
