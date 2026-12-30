extends CharacterBody2D

@export var max_speed := 220.0
@export var knockback_force = 150.0
@export var pb_boost_force_val = 150.0
@export var knockback_force_val = 150.0
@export var pb_boost_duration = 0.12 
@export var knockback_duration = 0.12 
@export var pilebunker_damage := 9
@export var pilebunker_stun := 20
@export var debug := false
@export var blood_profile: BloodProfile

@export var screen_margin : float = 32.0 
@onready var hit_flash_timer : Timer = $HitFlashTimer

@onready var move_audio_player := $MoveAudio
@onready var pile_bunker := $PileBunker
@onready var dash_anim_sprite_comp := $Visuals/Dash_Sprites
@onready var fsm = $FiniteStateMachine
@onready var shoot_comp := $ShootComponent
@onready var gun_anim_sprite_comp := $Visuals/Gun
@onready var teleport_area : CollisionShape2D = $TeleportArea/TeleportCollision
@onready var health_comp : PlayerHealthComp = $HealthComponent
@onready var lock_on_area : Area2D = $LockOnArea
@onready var pilebunker_hitbox : Area2D = $PB_Hitbox
@onready var body_sprite := $Visuals/Body_Sprite
@onready var backwards_marker := $Marker2D
#@onready var 

const SIDEWAYS := &"sideways"
const DOWN := &"down"
const UP := &"up"

var knockback : Vector2 = Vector2.ZERO
var knockback_timer : float = 0.0
var knockback_active : bool = false 
var facing := Vector2.RIGHT
var facing_side := SIDEWAYS
var dash_cooldown_left := 0.0
var is_lock_on := false
var lock_on_target
var will_boost_dash := false
var knockback_direction : Vector2
var is_executing := false


const MOVE_ANIMS := [
	"move_up",        # 0: rear thrusters fire
	"move_up_right",  # 1
	"move_right",          # 2: left-side thrusters fire
	"move_down_right",     # 3
	"move_down",           # 4: front thrusters fire
	"move_down_left",      # 5
	"move_left",           # 6: right-side thrusters fire
	"move_up_left",   # 7
]

signal player_knocked_back
signal pause_game
signal player_died 
signal player_won

func _ready() -> void:
	if debug:
		print("alt knockback_force: ",knockback_force_val)
		print("knockback_force: ",knockback_force)
	Global.register_player(self)
	gun_anim_sprite_comp.player = self
	health_comp.health_depleted.connect(die)
	hit_flash_timer.timeout.connect(stop_hit_flash)

func take_hit(hit_position: Vector2, direction: Vector2) -> void:
	get_tree().call_group(BloodLayer.GROUP, &"splatter", hit_position, direction, blood_profile)
	
	
func _unhandled_input(event: InputEvent) -> void:
	if is_executing:
		return 
	if event is InputEventMouseButton:
		var all_enemies_in_lock_on_range = lock_on_area.get_overlapping_bodies()
		if debug:
			print("All Enemies In Lock on :", all_enemies_in_lock_on_range)
		if !is_lock_on:
			if event.is_action_pressed("lock_on"):
				var closest_enemy : CharacterBody2D
				var min_distance : float = INF
				for enemy in all_enemies_in_lock_on_range:
					
					if global_position.distance_to(enemy.global_position) < min_distance:
						closest_enemy = enemy
				if closest_enemy != null:
					lock_on_to_enemy(closest_enemy)
			
	else:
		if event.is_action_pressed("stab"):
			pile_bunker.play("stab")
			#AudioManager.create_audio(SoundEffect.SOUND_EFFECT_TYPE.PILEBUNKER_ACTIVATE)
		if event.is_action_pressed("break_lock_on"):
			if debug:
				print("Should Break Lock On")
			disable_lock_on(lock_on_target)
		if event.is_action_pressed("pause"):
			pause_game.emit()
			


func shoot_projectile()->void:
	if is_lock_on:
		if lock_on_target != null:
			shoot_comp.shoot_projectile(lock_on_target.global_position)
	else:
		shoot_comp.shoot_projectile()
	
		
func _physics_process(delta: float) -> void:
	if is_executing:
		return
	dash_cooldown_left = maxf(dash_cooldown_left - delta, 0.0)
	if !is_lock_on:
		look_at(get_global_mouse_position())
	else:
		if lock_on_target != null:
			look_at(lock_on_target.global_position)
			if !_is_on_screen(lock_on_target.global_position):
				disable_lock_on(lock_on_target)
				
	if knockback_active && knockback_timer > 0.0:
		velocity = knockback
		#rint("KNOCKBACK IS ACTIVE MOVE AND SLIDE")
		move_and_slide()
		knockback_timer -= delta 
		if knockback_timer <= 0.0:
			knockback = Vector2.ZERO
			knockback_active = false
			will_boost_dash = false


func update_animation(_move_dir: Vector2) -> void:
	if _move_dir == Vector2.ZERO:
		play_anim("idle", dash_anim_sprite_comp)
		return
	var current_facing = (get_global_mouse_position() - global_position).normalized()
	var relative := current_facing.angle_to(_move_dir)
	# Snap to one of 8 slices of 45° (PI/4) each.
	var index := posmod(roundi(relative / (PI / 4.0)), 8)
	play_anim(MOVE_ANIMS[index],dash_anim_sprite_comp)
	
	
func play_anim(anim_name: String,anim_sprite : AnimatedSprite2D) -> void:
	if anim_sprite.animation != anim_name:
		anim_sprite.play(anim_name)


func lock_on_to_enemy(enemy_target)->void:
	if debug:
		print("Lock on to : ", enemy_target.get_name())
	if is_lock_on == true:
		disable_lock_on(lock_on_target)
	if enemy_target != null:
		enemy_target.add_lock_on_reticle()
		lock_on_target = enemy_target
		is_lock_on = true


func disable_lock_on(enemy_target)->void:
	if enemy_target != null:
		if debug:
			print("Disable lock on to : ", enemy_target.get_name())
		enemy_target.remove_lock_on_reticle()
		is_lock_on = false
		lock_on_target = null
	
func get_teleport_area()->CollisionShape2D:
	return teleport_area
	
	
	
func get_pb_damage()->float:
	return pilebunker_damage


func get_pb_stun()->float:
	return pilebunker_stun
			
			
func hit(knockback_source)->void:
	if not is_instance_valid(knockback_source):
		return
	player_knocked_back.emit()
	knockback_direction = (knockback_source.global_position - global_position).normalized()
	apply_knockback(-1 * knockback_direction, knockback_force_val, knockback_duration)

func knockback_hit(knockback_source,this_knockback_force_val, this_knockback_direction)->void:
	if not is_instance_valid(knockback_source):
		return
	player_knocked_back.emit()
	knockback_direction = (knockback_source.global_position - global_position).normalized()
	apply_knockback(this_knockback_direction, this_knockback_force_val, knockback_duration)


func boost_hit(knockback_source)->void:
	if not is_instance_valid(knockback_source):
		return
	will_boost_dash = true
	player_knocked_back.emit()
	knockback_direction = body_sprite.global_position.direction_to(backwards_marker.global_position)
	apply_knockback(knockback_direction, pb_boost_force_val, pb_boost_duration)


func apply_knockback(direction : Vector2, force : float, current_knockback_duration:float)->void:
	if debug:
		print("Knock back force is ", force)
	knockback_active = true 
	knockback = direction * force 
	knockback_timer = current_knockback_duration


func take_damage(damage)->void:
	body_sprite.set_new_base_color(Color.WHITE)
	hit_flash_timer.start()
	health_comp.take_damage(damage)
	
func stop_hit_flash()->void:
	body_sprite.set_new_base_color(body_sprite.new_base_color)


func set_health_bar(new_health_bar:ProgressBar)->void:
	health_comp.setup_health(new_health_bar) 
	


func _is_on_screen(point: Vector2) -> bool:
	var viewport := get_viewport()
	var screen_pos := viewport.get_canvas_transform() * point
	var screen_rect := viewport.get_visible_rect().grow(-screen_margin)
	return screen_rect.has_point(screen_pos)


func heal()->void:
	health_comp.heal_from_execution()


func start_execution()->void:
	#pilebunker_hitbox.call_deferred("set_monitoring",false)
	#pilebunker_hitbox.call_deferred("set_monitorable",false)
	hide()
	is_executing = true 
	health_comp.is_invulnerable = true 
	if debug:
		print("PLAYER IS EXECUTING IS TRUE")
	#pilebunker_hitbox.monitoring = false
	#pilebunker_hitbox.monitoring.call_deferred(false)
	
	
func finish_execution()->void:
	show()
	heal()
	is_executing = false
	health_comp.is_invulnerable = false
	#pilebunker_hitbox.monitoring = true
	
func set_jetpack_sound(is_moving : bool )->void:
	move_audio_player.set_jetpack_sound(is_moving)

func win()->void:
	player_won.emit()

func die()->void:
	player_died.emit()
