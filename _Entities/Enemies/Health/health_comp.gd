extends Node

@export var debug := false
@export var is_invulnerable := false
@export var execution_chance := 0.5

@onready var enemy_root = get_parent()

var health_bar: TextureProgressBar
var health: float
var max_health: float
var execute_threshold: float
var execution_disabled: bool = false
var execution_enabled: bool = false

signal execution_ready


func _ready() -> void:
	health = enemy_root.health
	max_health = enemy_root.max_health
	execute_threshold = enemy_root.execute_threshold
	if debug:
		print(enemy_root.get_name(), " has execute threshold of : ", execute_threshold)


func set_health_bar(new_health_bar) -> void:
	health_bar = new_health_bar
	health_bar.max_value = max_health
	health_bar.value = max_health


func set_execution_threshold() -> void:
	execute_threshold = enemy_root.execute_threshold
	if debug:
		print(enemy_root.get_name(), " has execute threshold of : ", execute_threshold)


func take_damage(damage: float, stun_to_add: float = 0.1) -> void:
	if is_invulnerable:
		return
	var is_melee

	if stun_to_add > 1.0:
		is_melee = true
	else:
		is_melee = false

	if is_melee:
		pass
		#AudioManager.create_audio(SoundEffect.SOUND_EFFECT_TYPE.PILE_BUNKER_HIT)
	else:
		pass
		#AudioManager.create_audio(SoundEffect.SOUND_EFFECT_TYPE.PLAYER_PROJECTILE_HIT)

	health -= damage
	health_bar.value = health

	if debug:
		print(enemy_root.get_name(), " Health Is Now ", health)

	# 1. Melee on an executable enemy always executes
	if execution_enabled and is_melee:
		enemy_root.execute_death()
		return

	# 2. Normal death, checked before the roll so lethal hits always kill
	if health <= 0:
		is_invulnerable = true # prevents dying twice
		if is_melee:
			# keeps it stunned during the slow death
			enemy_root.add_stun(stun_to_add)
			enemy_root.slow_die()
		else:
			enemy_root.die()
		return

	# 3. Roll once, the first time health reaches the threshold
	if health <= execute_threshold and not execution_enabled and not execution_disabled:
		if randf() < execution_chance:
			if debug:
				print("Execution Enabled ", self)
			execution_enabled = true
			execution_ready.emit()
		else:
			print("Execution Disabled :", self)
			execution_disabled = true

	# 4. Executable enemies can't be stunned out of the state
	if not execution_enabled:
		enemy_root.add_stun(stun_to_add)
