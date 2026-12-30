extends Node

signal execution_unlocked

@export var debug := false
@export var is_invulnerable := false
@export var execution_chance := 0.5

var health: float
var execute_threshold: float
var execution_enabled := false
var _health_bar: TextureProgressBar
var _max_health: float
var _execution_disabled := false

@onready var _enemy_root = get_parent()


func _ready() -> void:
	health = _enemy_root.health
	_max_health = _enemy_root.max_health
	execute_threshold = _enemy_root.execute_threshold
	if debug:
		print(_enemy_root.get_name(), " has execute threshold of : ", execute_threshold)


func set_health_bar(new_health_bar) -> void:
	_health_bar = new_health_bar
	_health_bar.max_value = _max_health
	_health_bar.value = _max_health


func set_execution_threshold() -> void:
	execute_threshold = _enemy_root.execute_threshold
	if debug:
		print(_enemy_root.get_name(), " has execute threshold of : ", execute_threshold)


func take_damage(damage: float, stun_to_add := 0.1) -> void:
	if is_invulnerable:
		return
	var is_melee

	if stun_to_add > 1.0:
		is_melee = true
	else:
		is_melee = false

	if is_melee:
		pass
		#AudioManager.create_audio(SoundEffect.SoundEffectType.PILE_BUNKER_HIT)
	else:
		pass
		#AudioManager.create_audio(SoundEffect.SoundEffectType.PLAYER_PROJECTILE_HIT)

	health -= damage
	_health_bar.value = health

	if debug:
		print(_enemy_root.get_name(), " Health Is Now ", health)

	# 1. Melee on an executable enemy always executes
	if execution_enabled and is_melee:
		_enemy_root.execute_death()
		return

	# 2. Normal death, checked before the roll so lethal hits always kill
	if health <= 0:
		is_invulnerable = true # prevents dying twice
		if is_melee:
			# keeps it stunned during the slow death
			_enemy_root.add_stun(stun_to_add)
			_enemy_root.slow_die()
		else:
			_enemy_root.die()
		return

	# 3. Roll once, the first time health reaches the threshold
	if health <= execute_threshold and not execution_enabled and not _execution_disabled:
		if randf() < execution_chance:
			if debug:
				print("Execution Enabled ", self)
			execution_enabled = true
			execution_unlocked.emit()
		else:
			print("Execution Disabled :", self)
			_execution_disabled = true

	# 4. Executable enemies can't be stunned out of the state
	if not execution_enabled:
		_enemy_root.add_stun(stun_to_add)
