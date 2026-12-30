extends State

# How directly the dash must hit a surface to count as "hitting a wall".
# A dot product below this (normal vs. dash direction) stops the dash;
# near-parallel contact, like brushing a wall you're hugging, does not.
const WALL_HIT_THRESHOLD := -0.1

const DASH_ANIMS := [
	"dash_up", # 0: rear thrusters fire
	"dash_up_right", # 1
	"dash_right", # 2: left-side thrusters fire
	"dash_down_right", # 3
	"dash_down", # 4: front thrusters fire
	"dash_down_left", # 5
	"dash_left", # 6: right-side thrusters fire
	"dash_up_left", # 7
]

@export var dash_distance := 200.0
@export_range(0.01, 2.0, 0.01, "suffix:s") var dash_time := 0.2
@export_range(0.0, 30.0, 0.1, "suffix:s") var dash_cooldown := 5.0
## 1 = constant speed. Higher = harder launch and softer stop.
@export_range(1.0, 4.0, 0.1) var dash_ease := 1.6

@export var boost_dash = false
@export var boost_dash_mult := 2.0
## Multiplies the camera bump and zoom on a boosted dash.
@export var boost_fx_power := 1.5

var _dash_dir := Vector2.ZERO
var _dash_total := 0.0
var _dash_duration := 0.0
var _dash_elapsed := 0.0
var _dash_travelled := 0.0

var _state_entered := false

@onready var _player: CharacterBody2D = _finite_state_machine.get_parent()
@onready var _dash_fx: DashFX = _player.get_node("Dash_FX")


func _ready() -> void:
	_player.player_knocked_back.connect(_end_dash)


func enter() -> void:
	if debug:
		print("Player Should Dash")
	_player.set_collision_mask_value(5, false)
	_start_dash()


func update(delta: float) -> void:
	_dash_fx.tick(_dash_dir, delta)

	_dash_elapsed += delta
	var t := minf(_dash_elapsed / maxf(_dash_duration, 0.001), 1.0)
	var target := _dash_total * (1.0 - pow(1.0 - t, dash_ease))
	var step := target - _dash_travelled
	_dash_travelled = target

	var collision: KinematicCollision2D = _player.move_and_collide(_dash_dir * step)

	if collision:
		var normal: Vector2 = collision.get_normal()
		if normal.dot(_dash_dir) < WALL_HIT_THRESHOLD:
			_end_dash()
			return
		_player.move_and_collide(collision.get_remainder().slide(normal))

	if t >= 1.0:
		_end_dash()


func _play_dash_animation(move_dir: Vector2) -> void:
	# The player's own X axis is where it is aiming, with or without lock-on.
	var relative := _player.global_transform.x.angle_to(move_dir)
	# Snap to one of 8 slices of 45° (PI/4) each.
	var index := posmod(roundi(relative / (PI / 4.0)), 8)
	_play_anim(DASH_ANIMS[index], _player.dash_anim_sprite_comp)


func _play_anim(anim_name: String, anim_sprite: AnimatedSprite2D) -> void:
	# Only switch when it changes, so the animation doesn't restart every frame.
	if anim_sprite.animation != anim_name:
		anim_sprite.play(anim_name)


func _start_dash() -> void:
	#AudioManager.create_2d_audio_at_location(
			#_player.global_position, SoundEffect.SoundEffectType.PLAYER_BOOST_DASH)
	var boosted: bool = _player.will_boost_dash
	if boosted:
		_dash_dir = _player.knockback_direction.normalized()
		_dash_total = dash_distance * boost_dash_mult
	else:
		_dash_dir = _player.facing.normalized()
		_dash_total = dash_distance
	# A boosted dash goes further at the same average speed, as before.
	_dash_duration = dash_time * _dash_total / maxf(dash_distance, 0.001)
	_dash_elapsed = 0.0
	_dash_travelled = 0.0
	_player.velocity = Vector2.ZERO
	_play_dash_animation(_dash_dir)
	_state_entered = true
	_dash_fx.start(_dash_dir, boost_fx_power if boosted else 1.0)


func _end_dash() -> void:
	if _state_entered:
		if debug:
			print("Player End Dash")
		_state_entered = false
		transition("Idle")
		_player.dash_cooldown_left = dash_cooldown
		_player.velocity = Vector2.ZERO
		_player.set_collision_mask_value(5, true)
