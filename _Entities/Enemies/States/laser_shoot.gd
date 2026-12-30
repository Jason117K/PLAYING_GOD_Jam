extends State

@export var damage := 30 
@export var laser_frame := 6 

@onready var enemy : MechEnemy = _finite_state_machine.get_parent()
@onready var hold_laser_timer : Timer = $HoldLaserTimer

var all_laser_sprites : Array
var laser_sprite : AnimatedSprite2D
var laser_hitbox : Area2D 


func enter() -> void:
	if debug:
		print(self, " : Enemy Entering Laser State")
	fire_laser()


func fire_laser()->void:
	enemy.anim_sprite_comp.play("shoot")
	#AudioManager.create_return_2d_audio_at_location(
			#enemy.global_position,SoundEffect.SOUND_EFFECT_TYPE.ENEMY_LASER_SHOOT)
	for sprite in all_laser_sprites:
		sprite.show()
		sprite.play()


func _on_animated_sprite_2d_frame_changed() -> void:
	if enemy.anim_sprite_comp.frame == laser_frame:
		
		for sprite in all_laser_sprites:
			sprite.show()
			sprite.play()
			sprite.frame = 3
		activate_laser_hitbox()
			
			
func update(_delta: float) -> void:
	pass


func exit_state(new_state : String = "Idle")->void:
	deactivate_laser_hitbox()
	for sprite in all_laser_sprites:
		sprite.hide()
	transition(new_state)


func activate_laser_hitbox()->void:
	laser_hitbox.monitoring = true
	
	
func deactivate_laser_hitbox()->void:
	laser_hitbox.monitoring = false


func _on_laser_animation_finished() -> void:
	exit_state("Idle")


func _on_laser_dmg_area_body_entered(body: Node2D) -> void:
	if debug:
		print("Laser entered by body : ",body)
	if body.has_method("take_damage"):
		body.take_damage(damage)


func _on_hold_laser_timer_timeout() -> void:
	pass # Replace with function body.
