extends CharacterBody2D

signal player_knocked_back
signal pause_requested
signal player_died
signal player_won

const SIDEWAYS := &"sideways"
const DOWN := &"down"
const UP := &"up"
const MOVE_ANIMS := [
	"move_up", # 0: rear thrusters fire
	"move_up_right", # 1
	"move_right", # 2: left-side thrusters fire
	"move_down_right", # 3
	"move_down", # 4: front thrusters fire
	"move_down_left", # 5
	"move_left", # 6: right-side thrusters fire
	"move_up_left", # 7
]

@export var max_speed := 220.0
@export var knockback_force = 150.0
@export var pb_boost_force_val = 150.0
@export var knockback_force_val = 150.0
@export var pb_boost_duration = 0.12
@export var knockback_duration = 0.12
@export var pilebunker_damage: int = 9
@export var pilebunker_stun: int = 20
@export var debug := false
@export var blood_profile: BloodProfile

@export var screen_margin := 32.0

var knockback_active := false
var facing := Vector2.RIGHT
var dash_cooldown_left := 0.0
var will_boost_dash := false
var knockback_direction: Vector2
var is_executing := false
var _knockback := Vector2.ZERO
var _knockback_timer := 0.0
var _facing_side := SIDEWAYS
var _is_lock_on := false
var _lock_on_target

@onready var dash_anim_sprite_comp := $Visuals/Dash_Sprites
@onready var health_comp: PlayerHealthComp = $HealthComponent
@onready var _hit_flash_timer: Timer = $HitFlashTimer

@onready var _move_audio_player := $MoveAudio
@onready var _pile_bunker := $PileBunker
@onready var _fsm = $FiniteStateMachine
@onready var _shoot_comp := $ShootComponent
@onready var _gun_anim_sprite_comp := $Visuals/Gun
@onready var _teleport_area: CollisionShape2D = $TeleportArea/TeleportCollision
@onready var _lock_on_area: Area2D = $LockOnArea
@onready var _pilebunker_hitbox: Area2D = $PB_Hitbox
@onready var _body_sprite := $Visuals/Body_Sprite
@onready var _backwards_marker := $Marker2D
#@onready var


func _ready() -> void:
	if debug:
		print("alt knockback_force: ", knockback_force_val)
		print("knockback_force: ", knockback_force)
	Global.register_player(self)
	_gun_anim_sprite_comp.player = self
	health_comp.health_depleted.connect(_die)
	_hit_flash_timer.timeout.connect(_stop_hit_flash)


func _physics_process(delta: float) -> void:
	if is_executing:
		return
	dash_cooldown_left = maxf(dash_cooldown_left - delta, 0.0)
	if not _is_lock_on:
		look_at(get_global_mouse_position())
	else:
		if _lock_on_target != null:
			look_at(_lock_on_target.global_position)
			if not _is_on_screen(_lock_on_target.global_position):
				disable_lock_on(_lock_on_target)

	if knockback_active and _knockback_timer > 0.0:
		velocity = _knockback
		#rint("KNOCKBACK IS ACTIVE MOVE AND SLIDE")
		move_and_slide()
		_knockback_timer -= delta
		if _knockback_timer <= 0.0:
			_knockback = Vector2.ZERO
			knockback_active = false
			will_boost_dash = false


func _unhandled_input(event: InputEvent) -> void:
	if is_executing:
		return
	if event is InputEventMouseButton:
		var all_enemies_in_lock_on_range = _lock_on_area.get_overlapping_bodies()
		if debug:
			print("All Enemies In Lock on :", all_enemies_in_lock_on_range)
		if not _is_lock_on:
			if event.is_action_pressed("lock_on"):
				var closest_enemy: CharacterBody2D
				var min_distance: float = INF
				for enemy in all_enemies_in_lock_on_range:

					if global_position.distance_to(enemy.global_position) < min_distance:
						closest_enemy = enemy
				if closest_enemy != null:
					lock_on_to_enemy(closest_enemy)

	else:
		if event.is_action_pressed("stab"):
			_pile_bunker.play("stab")
			#AudioManager.create_audio(SoundEffect.SoundEffectType.PILEBUNKER_ACTIVATE)
		if event.is_action_pressed("break_lock_on"):
			if debug:
				print("Should Break Lock On")
			disable_lock_on(_lock_on_target)
		if event.is_action_pressed("pause"):
			pause_requested.emit()


func take_hit(hit_position: Vector2, direction: Vector2) -> void:
	get_tree().call_group(BloodLayer.GROUP, &"splatter", hit_position, direction, blood_profile)


func shoot_projectile() -> void:
	if _is_lock_on:
		if _lock_on_target != null:
			_shoot_comp.shoot_projectile(_lock_on_target.global_position)
	else:
		_shoot_comp.shoot_projectile()


func update_animation(move_dir: Vector2) -> void:
	if move_dir == Vector2.ZERO:
		_play_anim("idle", dash_anim_sprite_comp)
		return
	var current_facing = (get_global_mouse_position() - global_position).normalized()
	var relative := current_facing.angle_to(move_dir)
	# Snap to one of 8 slices of 45° (PI/4) each.
	var index := posmod(roundi(relative / (PI / 4.0)), 8)
	_play_anim(MOVE_ANIMS[index], dash_anim_sprite_comp)


func lock_on_to_enemy(enemy_target) -> void:
	if debug:
		print("Lock on to : ", enemy_target.get_name())
	if _is_lock_on == true:
		disable_lock_on(_lock_on_target)
	if enemy_target != null:
		enemy_target.add_lock_on_reticle()
		_lock_on_target = enemy_target
		_is_lock_on = true


func disable_lock_on(enemy_target) -> void:
	if enemy_target != null:
		if debug:
			print("Disable lock on to : ", enemy_target.get_name())
		enemy_target.remove_lock_on_reticle()
		_is_lock_on = false
		_lock_on_target = null


func get_teleport_area() -> CollisionShape2D:
	return _teleport_area


func get_pb_damage() -> float:
	return pilebunker_damage


func get_pb_stun() -> float:
	return pilebunker_stun


func hit(knockback_source) -> void:
	if not is_instance_valid(knockback_source):
		return
	player_knocked_back.emit()
	knockback_direction = (knockback_source.global_position - global_position).normalized()
	_apply_knockback(-1 * knockback_direction, knockback_force_val, knockback_duration)


func knockback_hit(knockback_source, this_knockback_force_val, this_knockback_direction) -> void:
	if not is_instance_valid(knockback_source):
		return
	player_knocked_back.emit()
	knockback_direction = (knockback_source.global_position - global_position).normalized()
	_apply_knockback(this_knockback_direction, this_knockback_force_val, knockback_duration)


func boost_hit(knockback_source) -> void:
	if not is_instance_valid(knockback_source):
		return
	will_boost_dash = true
	player_knocked_back.emit()
	knockback_direction = _body_sprite.global_position.direction_to(
			_backwards_marker.global_position)
	_apply_knockback(knockback_direction, pb_boost_force_val, pb_boost_duration)


func take_damage(damage) -> void:
	_body_sprite.set_new_base_color(Color.WHITE)
	_hit_flash_timer.start()
	health_comp.take_damage(damage)


func set_health_bar(new_health_bar: ProgressBar) -> void:
	health_comp.setup_health(new_health_bar)


func heal() -> void:
	health_comp.heal_from_execution()


func start_execution() -> void:
	#_pilebunker_hitbox.call_deferred("set_monitoring",false)
	#_pilebunker_hitbox.call_deferred("set_monitorable",false)
	hide()
	is_executing = true
	health_comp.is_invulnerable = true
	if debug:
		print("PLAYER IS EXECUTING IS TRUE")
	#_pilebunker_hitbox.monitoring = false
	#_pilebunker_hitbox.monitoring.call_deferred(false)


func finish_execution() -> void:
	show()
	heal()
	is_executing = false
	health_comp.is_invulnerable = false
	#_pilebunker_hitbox.monitoring = true


func set_jetpack_sound(is_moving: bool) -> void:
	_move_audio_player.set_jetpack_sound(is_moving)


func win() -> void:
	player_won.emit()


func _play_anim(anim_name: String, anim_sprite: AnimatedSprite2D) -> void:
	if anim_sprite.animation != anim_name:
		anim_sprite.play(anim_name)


func _apply_knockback(direction: Vector2, force: float, current_knockback_duration: float) -> void:
	if debug:
		print("Knock back force is ", force)
	knockback_active = true
	_knockback = direction * force
	_knockback_timer = current_knockback_duration


func _stop_hit_flash() -> void:
	_body_sprite.set_new_base_color(_body_sprite.new_base_color)


func _die() -> void:
	player_died.emit()


func _is_on_screen(point: Vector2) -> bool:
	var viewport := get_viewport()
	var screen_pos := viewport.get_canvas_transform() * point
	var screen_rect := viewport.get_visible_rect().grow(-screen_margin)
	return screen_rect.has_point(screen_pos)
