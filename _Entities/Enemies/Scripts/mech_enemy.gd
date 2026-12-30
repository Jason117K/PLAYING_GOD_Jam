class_name MechEnemy extends CharacterBody2D

@warning_ignore("unused_private_class_variable")
@onready var _spawn_glitch: SpawnGlitch = $SpawnGlitch
@export var blood_profile: BloodProfile
@export var health : float = 10
@export var execute_threshold_percent := 0.25
@export var max_health : float = 10
@export var knockback_force_val = 150.0
@export var knockback_duration = 0.12 
@export var speed_mult := 1.0
@export var stun_amount := 0.0
@export var stun_threshold := 1.0
@export var enemy_type : Global.Enemy_Types 
@export var debug := false
@export var death_anim_sfx_frame := 2

@onready var health_comp := $HealthComp
@onready var lock_on_sprite := $Lock_On_Sprite
@onready var health_bar :TextureProgressBar = $EnemyHealthBar
@onready var fsm := $FiniteStateMachine
@onready var anim_sprite_comp : EnhancedAnimatedSprite2D = $AnimatedSprite2D
@onready var execute_threshold := max_health * execute_threshold_percent
@onready var execute_comp := $FiniteStateMachine/Execute
@onready var this_FSM :FiniteStateMachine = $FiniteStateMachine
@onready var death_anim : AnimatedSprite2D = $Death
@onready var play_execution := false 
@onready var slow_death_timer : Timer = $SlowDeath
@onready var hit_flash_timer : Timer = $HitFlashTimer
@onready var death_anim_blood : AnimatedSprite2D = $DeathBlood
var slow_death_timer_started := false
var hurtbox_collision_shape : CollisionShape2D

var player
var knockback : Vector2 = Vector2.ZERO
var knockback_timer : float = 0.0
var knockback_active : bool = false 
var spawn_finished : bool = false 

signal this_enemy_died(dead_enemy : CharacterBody2D)
signal lock_on_requested(requesting_enemy : CharacterBody2D)
signal break_lock_on(requesting_enemy : CharacterBody2D)
signal is_being_executed
signal execution_finished

func _ready() -> void:
	
	death_anim_blood.hide()
	anim_sprite_comp.hide()
	
	
	#_spawn_glitch.finished.connect(finish_spawn)
	death_anim_blood.animation_finished.connect(blood_death)
	
	if debug:
		print("KNOCK BACK DURATRION IS ", knockback_duration)
	Global.register_enemy(self)
	lock_on_sprite.visibility_changed.connect(adjust_health_bar_visibility)
	lock_on_sprite.hide()
	health_comp.execution_ready.connect(enter_execution_state)
	
	health_comp.set_health_bar(health_bar)
	death_anim.hide()
	death_anim.play()
	health_comp.set_execution_threshold()
	
	if self.enemy_type != Global.Enemy_Types.SAW_CENTIPEDE:
		hurtbox_collision_shape = $HurtboxComp
	else:
		hurtbox_collision_shape = $HeadSprite/HeadSprite2/HurtboxArea/CollisionShape2D
	slow_death_timer.timeout.connect(finish_slow_die)
	hit_flash_timer.timeout.connect(stop_hit_flash)
	
	
func finish_spawn()->void:
	spawn_finished = true 
	anim_sprite_comp.show()
	
	
func adjust_health_bar_visibility()->void:
	health_bar.visible = lock_on_sprite.visible
	
	
func _physics_process(delta: float) -> void:
	if knockback_active && knockback_timer > 0.0:
		velocity = knockback
		move_and_slide()
		knockback_timer -= delta 
		if knockback_timer <= 0.0:
			knockback = Vector2.ZERO
			knockback_active = false


func get_hurtbox_collision()->CollisionShape2D:
	return hurtbox_collision_shape 


func add_lock_on_reticle()->void:
	lock_on_sprite.show()


func remove_lock_on_reticle()->void:
	lock_on_sprite.hide()


func take_damage(damage : float,stun_value := 0.1)->void:
	#anim_sprite_comp.flash(Color("EA027E"),0.2)
	anim_sprite_comp.set_new_base_color(Color("EA027E"))
	hit_flash_timer.start()
	health_comp.take_damage(damage,stun_value)


func can_take_damage()->bool:
	return not health_comp.is_invulnerable


func is_executable()->bool:
	return can_take_damage() and health_comp.execution_enabled


func stop_hit_flash()->void:
	anim_sprite_comp.set_new_base_color(anim_sprite_comp.new_base_color)

	
func get_health()->float: 
	return health_comp.health
	
func projectile_knockback(_knockback_source,_supplied_knockback_force)->void:
	return
		
func hit(knockback_source, this_knockback_force_val = knockback_force_val)->void:
	if not is_instance_valid(knockback_source):
		return
	#print("KNOCK BACK DURATRION fwewefIS ", knockback_duration)	
	var knockback_direction = (knockback_source.global_position - global_position).normalized()
	if this_knockback_force_val != null:
		apply_knockback(-1 * knockback_direction, this_knockback_force_val, knockback_duration)


func apply_knockback(direction : Vector2, force : float, current_knockback_duration:float)->void:
	if debug:
		print("Knock back force is ", force)
	knockback_active = true 
	knockback = direction * force 
	knockback_timer = current_knockback_duration


func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if Global.player.is_executing:
		return 
	if event is InputEventMouseButton && event.is_pressed():
		if event.is_action_pressed("lock_on"):
			lock_on_requested.emit(self)

 

func add_stun(stun_to_add : float)->void:
	speed_mult += stun_to_add
	stun_amount += stun_to_add
	if stun_amount >= stun_threshold:
		stun()


func stun()->void:
	if debug:
		print(self.name , " is stunned, current state is : ", fsm.current_state)
	fsm.current_state.exit_state("Stun")
	anim_sprite_comp.set_new_base_color(Color.WHITE)
	

func reset_stun()->void:
	speed_mult = 1.0
	stun_amount = 0.0
	anim_sprite_comp.set_new_base_color(anim_sprite_comp.new_base_color)

func enter_execution_state()->void:
	this_FSM.current_state.exit_state("Execute")
	
func execute_death()->void:
	#AudioManager.create_audio(SoundEffect.SOUND_EFFECT_TYPE.EXECUTION_SQUELCH)
	health_comp.is_invulnerable = true 
	is_being_executed.emit()
	anim_sprite_comp.hide()
	death_anim.show()
	death_anim.animation_finished.connect(finish_execute_death)
	death_anim.frame_changed.connect(play_execution_sfx)
	death_anim.play()

func play_execution_sfx()->void:
	if death_anim.frame == death_anim_sfx_frame:
		AudioManager.create_audio(SoundEffect.SOUND_EFFECT_TYPE.EXECUTION_SQUELCH)
	pass
	



func finish_execute_death()->void:
	execution_finished.emit()
	#Global.player.heal()
	die(false)
	
	
func take_hit(hit_position: Vector2, direction: Vector2) -> void:
	get_tree().call_group(BloodLayer.GROUP, &"splatter", hit_position, direction, blood_profile)
		

func die(play_death_blood : bool = true)->void:
	break_lock_on.emit(self)
	if debug:
		print(self , " : is dying should emit signal")
	this_enemy_died.emit(self)
	if play_death_blood:
		play_death_blood_anim()
		return
	
	queue_free()

func play_death_blood_anim()->void:
	#print("PLAY BLOOD DEATH")
	death_anim_blood.play()

func blood_death()->void:
	queue_free()


func slow_die()->void:
	break_lock_on.emit(self)
	if debug:
		print(self , " : is slow dying should emit signal")
	this_enemy_died.emit(self)
	if !slow_death_timer_started:
		slow_death_timer.start()
		slow_death_timer_started = true 


func finish_slow_die()->void:
	queue_free()
