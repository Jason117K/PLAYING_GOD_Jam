extends State

@export var enemy_sprite_comp: AnimatedSprite2D
@export var projectile_spawn_point: Node2D
@export var rounds_per_volley: int = 3
@export var max_volleys: int = 3
@export var fire_rate: int = 180
@export var damage: int = 1
@export var bullet_velocity = 100
@export var projectile_range = 9001
@export var shoot_frame: int = 2
@export var burst_delay_amount := 0.35

# How far away from aiming bullets can deviate
var _bullet_spread_amount
# How often that deviation occurs
var _bullet_spread_intensity
var _projectile_scene := preload(
		"res://_Entities/Enemies/Projectiles/Scenes/enemy_projectile.tscn")
var _rounds_shot: int = 0
var _volleys_shot: int = 0

@onready var _enemy: Enemy = _finite_state_machine.get_parent()
@onready var _burst_delay_timer: Timer = $BurstDelay


func enter() -> void:
	if debug:
		print(self, " : Enemy Entering Shoot State")
	_enemy.look_at(_enemy.player.global_position)
	_rounds_shot = 0
	_volleys_shot = 0
	enemy_sprite_comp.animation_looped.connect(_on_animated_sprite_2d_animation_looped)
	enemy_sprite_comp.frame_changed.connect(_frame_changed)
	_burst_delay_timer.wait_time = burst_delay_amount * _enemy.speed_mult
	_shoot_player()


func update(_delta: float) -> void:
	_enemy.look_at(_enemy.player.global_position)


func exit_state(new_state := "Teleport") -> void:
	enemy_sprite_comp.stop()
	_burst_delay_timer.stop()
	enemy_sprite_comp.animation_looped.disconnect(_on_animated_sprite_2d_animation_looped)
	enemy_sprite_comp.frame_changed.disconnect(_frame_changed)
	transition(new_state)


func _shoot_player() -> void:
	var length = enemy_sprite_comp.get_animation_length("shoot")
	#if _enemy.speed_mult > 1:
	#	fire_rate = fire_rate * (_enemy.speed_mult
	var speed = length / (60.0 / fire_rate)
	enemy_sprite_comp.stop()
	enemy_sprite_comp.play("shoot", speed)


func _shoot_projectile(target_position := Vector2(0, 0)) -> void:
	if debug:
		print("Enemy Shooting Projectile : ", _rounds_shot)
		print("Projectile Range on State is : ", projectile_range)
	#AudioManager.create_audio(SoundEffect.SoundEffectType.ENEMY_PROJECTILE_SHOOT)
	var projectile = _projectile_scene.instantiate()

	projectile.rotation = _enemy.rotation

	projectile.velocity = bullet_velocity
	projectile.damage = damage
	projectile.projectile_range = projectile_range
	if debug:
		print("Projectile Range Set to ", projectile.projectile_range)

	var spawn_pos := projectile_spawn_point.global_position
	#get_tree().current_scene.add_child(projectile)
	Global.game_controller.entity_root.add_child(projectile)
	projectile.global_position = spawn_pos
	projectile.rotation = (target_position - spawn_pos).angle()


func _frame_changed() -> void:
	if enemy_sprite_comp.frame == shoot_frame:
		_shoot_projectile(_enemy.player.global_position)


func _get_animation_length(anim: StringName) -> float:
	var total_relative := 0.0
	for i in enemy_sprite_comp.sprite_frames.get_frame_count(anim):
		total_relative += enemy_sprite_comp.sprite_frames.get_frame_duration(anim, i)
	return total_relative / enemy_sprite_comp.sprite_frames.get_animation_speed(anim) # FPS


func _on_animated_sprite_2d_animation_looped() -> void:
	if enemy_sprite_comp.animation == "shoot":
		_rounds_shot += 1
		if debug:
			print("Rounds shot is ", _rounds_shot)
		if _rounds_shot >= rounds_per_volley:
			_rounds_shot = 0
			_volleys_shot += 1
			enemy_sprite_comp.stop()

			if _volleys_shot >= max_volleys:
				if debug:
					print("Volleys shot is ", _volleys_shot)
				exit_state()
			else:
				_burst_delay_timer.start()


func _on_burst_delay_timeout() -> void:
	_shoot_player()
