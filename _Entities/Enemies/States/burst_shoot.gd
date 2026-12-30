extends State

@export var enemy_sprite_comp : AnimatedSprite2D
@export var projectile_spawn_point : Node2D
@export var rounds_per_volley := 3
@export var max_volleys := 3
@export var fire_rate : int = 180
@export var damage : int = 1
@export var bullet_velocity = 100
@export var projectile_range = 9001
@export var shoot_frame := 2
@export var burst_delay_amount := 0.35

var bullet_spread_amount     # How far away from aiming bullets can deviate
var bullet_spread_intensity  # How often that deviation occurs

@onready var enemy : MechEnemy = _finite_state_machine.get_parent()
@onready var burst_delay_timer : Timer = $BurstDelay


var projectile_scene := preload("res://_Entities/Enemies/Projectiles/Scenes/enemy_projectile.tscn")
var rounds_shot := 0 
var volleys_shot := 0


func enter() -> void:
	if debug:
		print(self, " : Enemy Entering Shoot State")
	enemy.look_at(enemy.player.global_position)
	rounds_shot = 0
	volleys_shot = 0
	enemy_sprite_comp.animation_looped.connect(_on_animated_sprite_2d_animation_looped)
	enemy_sprite_comp.frame_changed.connect(frame_changed)
	burst_delay_timer.wait_time = burst_delay_amount * enemy.speed_mult
	shoot_player()



func update(_delta: float) -> void:
	enemy.look_at(enemy.player.global_position)
	
	
func shoot_player()->void:
	var length = enemy_sprite_comp.get_animation_length("shoot")
	#if enemy.speed_mult > 1:
	#	fire_rate = fire_rate * (enemy.speed_mult
	var speed = length / (60.0 / fire_rate)
	enemy_sprite_comp.stop()
	enemy_sprite_comp.play("shoot",speed)


func shoot_projectile(target_position := Vector2(0,0))->void:
	if debug:
		print("Enemy Shooting Projectile : ", rounds_shot)
		print("Projectile Range on State is : ",projectile_range )
	#AudioManager.create_audio(SoundEffect.SOUND_EFFECT_TYPE.ENEMY_PROJECTILE_SHOOT)
	var projectile = projectile_scene.instantiate()
	
	projectile.rotation = enemy.rotation 
	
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
	
	
func _on_animated_sprite_2d_animation_looped() -> void:
	if enemy_sprite_comp.animation == "shoot":
		rounds_shot += 1 
		if debug:
			print("Rounds shot is ", rounds_shot)
		if rounds_shot >= rounds_per_volley:
			rounds_shot = 0
			volleys_shot += 1
			enemy_sprite_comp.stop()
			
			if volleys_shot >= max_volleys:
				if debug:
					print("Volleys shot is ", volleys_shot)
				exit_state()
			else:
				burst_delay_timer.start()


func frame_changed()->void:
	if enemy_sprite_comp.frame == shoot_frame:
		shoot_projectile(enemy.player.global_position)
	

func get_animation_length(anim: StringName) -> float:
	var total_relative := 0.0
	for i in enemy_sprite_comp.sprite_frames.get_frame_count(anim):
		total_relative += enemy_sprite_comp.sprite_frames.get_frame_duration(anim, i)
	return total_relative / enemy_sprite_comp.sprite_frames.get_animation_speed(anim)  # FPS


func exit_state(new_state : String = "Teleport")->void:
	enemy_sprite_comp.stop()
	burst_delay_timer.stop()
	enemy_sprite_comp.animation_looped.disconnect(_on_animated_sprite_2d_animation_looped)
	enemy_sprite_comp.frame_changed.disconnect(frame_changed)
	transition(new_state)


func _on_burst_delay_timeout() -> void:
	
	shoot_player()
