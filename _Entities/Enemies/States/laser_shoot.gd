extends State

@export var damage: int = 30
@export var laser_frame: int = 6

var all_laser_sprites: Array
var laser_sprite: AnimatedSprite2D
var laser_hitbox: Area2D

@onready var _enemy: Enemy = _finite_state_machine.get_parent()
@onready var _hold_laser_timer: Timer = $HoldLaserTimer


func enter() -> void:
	if debug:
		print(self, " : Enemy Entering Laser State")
	_fire_laser()


func update(_delta: float) -> void:
	pass


func exit_state(new_state := "Idle") -> void:
	_deactivate_laser_hitbox()
	for sprite in all_laser_sprites:
		sprite.hide()
	transition(new_state)


func _fire_laser() -> void:
	_enemy.anim_sprite_comp.play("shoot")
	#AudioManager.create_return_2d_audio_at_location(
			#_enemy.global_position,SoundEffect.SoundEffectType.ENEMY_LASER_SHOOT)
	for sprite in all_laser_sprites:
		sprite.show()
		sprite.play()


func _activate_laser_hitbox() -> void:
	laser_hitbox.monitoring = true


func _deactivate_laser_hitbox() -> void:
	laser_hitbox.monitoring = false


func _on_animated_sprite_2d_frame_changed() -> void:
	if _enemy.anim_sprite_comp.frame == laser_frame:

		for sprite in all_laser_sprites:
			sprite.show()
			sprite.play()
			sprite.frame = 3
		_activate_laser_hitbox()


func _on_laser_animation_finished() -> void:
	exit_state("Idle")


func _on_laser_dmg_area_body_entered(body: Node2D) -> void:
	if debug:
		print("Laser entered by body : ", body)
	if body.has_method("take_damage"):
		body.take_damage(damage)


func _on_hold_laser_timer_timeout() -> void:
	pass # Replace with function body.
