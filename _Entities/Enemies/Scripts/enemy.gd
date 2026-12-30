class_name Enemy
extends CharacterBody2D

signal this_enemy_died(dead_enemy: CharacterBody2D)
signal lock_on_requested(requesting_enemy: CharacterBody2D)
signal lock_on_broken(requesting_enemy: CharacterBody2D)
signal execution_started
signal execution_finished

@export var blood_profile: BloodProfile
@export var health: float = 10
@export var execute_threshold_percent := 0.25
@export var max_health: float = 10
@export var knockback_force_val = 150.0
@export var knockback_duration = 0.12
@export var speed_mult := 1.0
@export var stun_amount := 0.0
@export var stun_threshold := 1.0
@export var enemy_type: Global.EnemyType
@export var debug := false
@export var death_anim_sfx_frame: int = 2

var player
var spawn_finished := false
var _slow_death_timer_started := false
var _hurtbox_collision_shape: CollisionShape2D
var _knockback := Vector2.ZERO
var _knockback_timer := 0.0
var _knockback_active := false

@onready var anim_sprite_comp: EnhancedAnimatedSprite2D = $AnimatedSprite2D
@onready var execute_threshold := max_health * execute_threshold_percent
@onready var play_execution := false
@onready var _health_comp := $HealthComp
@onready var _lock_on_sprite := $Lock_On_Sprite
@onready var _health_bar: TextureProgressBar = $EnemyHealthBar
@onready var _fsm := $FiniteStateMachine
@onready var _execute_comp := $FiniteStateMachine/Execute
@onready var _this_fsm: FiniteStateMachine = $FiniteStateMachine
@onready var _death_anim: AnimatedSprite2D = $Death
@onready var _slow_death_timer: Timer = $SlowDeath
@onready var _hit_flash_timer: Timer = $HitFlashTimer
@onready var _death_anim_blood: AnimatedSprite2D = $DeathBlood
@warning_ignore("unused_private_class_variable")
@onready var _spawn_glitch: SpawnGlitch = $SpawnGlitch


func _ready() -> void:
	_death_anim_blood.hide()
	anim_sprite_comp.hide()

	#_spawn_glitch.finished.connect(finish_spawn)
	_death_anim_blood.animation_finished.connect(_blood_death)

	if debug:
		print("KNOCK BACK DURATRION IS ", knockback_duration)
	Global.register_enemy(self)
	_lock_on_sprite.visibility_changed.connect(_adjust_health_bar_visibility)
	_lock_on_sprite.hide()
	_health_comp.execution_unlocked.connect(_enter_execution_state)

	_health_comp.set_health_bar(_health_bar)
	_death_anim.hide()
	_death_anim.play()
	_health_comp.set_execution_threshold()

	# TODO Fix This
	_hurtbox_collision_shape = $HurtboxComp

	_slow_death_timer.timeout.connect(_finish_slow_die)
	_hit_flash_timer.timeout.connect(_stop_hit_flash)


func _physics_process(delta: float) -> void:
	if _knockback_active and _knockback_timer > 0.0:
		velocity = _knockback
		move_and_slide()
		_knockback_timer -= delta
		if _knockback_timer <= 0.0:
			_knockback = Vector2.ZERO
			_knockback_active = false


func finish_spawn() -> void:
	spawn_finished = true
	anim_sprite_comp.show()


func get_hurtbox_collision() -> CollisionShape2D:
	return _hurtbox_collision_shape


func add_lock_on_reticle() -> void:
	_lock_on_sprite.show()


func remove_lock_on_reticle() -> void:
	_lock_on_sprite.hide()


func take_damage(damage: float, stun_value := 0.1) -> void:
	#anim_sprite_comp.flash(Color("EA027E"),0.2)
	anim_sprite_comp.set_new_base_color(Color("EA027E"))
	_hit_flash_timer.start()
	_health_comp.take_damage(damage, stun_value)


func can_take_damage() -> bool:
	return not _health_comp.is_invulnerable


func is_executable() -> bool:
	return can_take_damage() and _health_comp.execution_enabled


func get_health() -> float:
	return _health_comp.health


func projectile_knockback(_knockback_source, _supplied_knockback_force) -> void:
	return


func hit(knockback_source, this_knockback_force_val = knockback_force_val) -> void:
	if not is_instance_valid(knockback_source):
		return
	#print("KNOCK BACK DURATRION fwewefIS ", knockback_duration)
	var knockback_direction = (knockback_source.global_position - global_position).normalized()
	if this_knockback_force_val != null:
		apply_knockback(-1 * knockback_direction, this_knockback_force_val, knockback_duration)


func apply_knockback(direction: Vector2, force: float, current_knockback_duration: float) -> void:
	if debug:
		print("Knock back force is ", force)
	_knockback_active = true
	_knockback = direction * force
	_knockback_timer = current_knockback_duration


func add_stun(stun_to_add: float) -> void:
	speed_mult += stun_to_add
	stun_amount += stun_to_add
	if stun_amount >= stun_threshold:
		_stun()


func reset_stun() -> void:
	speed_mult = 1.0
	stun_amount = 0.0
	anim_sprite_comp.set_new_base_color(anim_sprite_comp.new_base_color)


func execute_death() -> void:
	#AudioManager.create_audio(SoundEffect.SoundEffectType.EXECUTION_SQUELCH)
	_health_comp.is_invulnerable = true
	execution_started.emit()
	anim_sprite_comp.hide()
	_death_anim.show()
	_death_anim.animation_finished.connect(_finish_execute_death)
	_death_anim.frame_changed.connect(_play_execution_sfx)
	_death_anim.play()


func take_hit(hit_position: Vector2, direction: Vector2) -> void:
	get_tree().call_group(BloodLayer.GROUP, &"splatter", hit_position, direction, blood_profile)


func die(play_death_blood := true) -> void:
	lock_on_broken.emit(self)
	if debug:
		print(self, " : is dying should emit signal")
	this_enemy_died.emit(self)
	if play_death_blood:
		_play_death_blood_anim()
		return

	queue_free()


func slow_die() -> void:
	lock_on_broken.emit(self)
	if debug:
		print(self, " : is slow dying should emit signal")
	this_enemy_died.emit(self)
	if not _slow_death_timer_started:
		_slow_death_timer.start()
		_slow_death_timer_started = true


func _adjust_health_bar_visibility() -> void:
	_health_bar.visible = _lock_on_sprite.visible


func _stop_hit_flash() -> void:
	anim_sprite_comp.set_new_base_color(anim_sprite_comp.new_base_color)


func _stun() -> void:
	if debug:
		print(self.name, " is stunned, current state is : ", _fsm.current_state)
	_fsm.current_state.exit_state("Stun")
	anim_sprite_comp.set_new_base_color(Color.WHITE)


func _enter_execution_state() -> void:
	_this_fsm.current_state.exit_state("Execute")


func _play_execution_sfx() -> void:
	if _death_anim.frame == death_anim_sfx_frame:
		pass
		#AudioManager.create_audio(SoundEffect.SoundEffectType.EXECUTION_SQUELCH)
	pass


func _finish_execute_death() -> void:
	execution_finished.emit()
	#Global.player.heal()
	die(false)


func _play_death_blood_anim() -> void:
	#print("PLAY BLOOD DEATH")
	_death_anim_blood.play()


func _blood_death() -> void:
	queue_free()


func _finish_slow_die() -> void:
	queue_free()


func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if Global.player.is_executing:
		return
	if event is InputEventMouseButton and event.is_pressed():
		if event.is_action_pressed("lock_on"):
			lock_on_requested.emit(self)
