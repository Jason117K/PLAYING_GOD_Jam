class_name PlayerHealthComp extends Node


signal health_depleted


@export var max_health : int = 100
@export var feeding_fill_color := Color(0.75, 0.05, 0.05)
@export var is_invulnerable := false

@onready var health : int = max_health

var player_health_bar : ProgressBar
var execution_heal_amount := 20

func setup_health(new_health_bar:ProgressBar) -> void:
	player_health_bar = new_health_bar
	player_health_bar.max_value = max_health
	player_health_bar.value = max_health


func take_damage(dmg_amount : int)->void:
	if is_invulnerable:
		return
	if health <= 0:
		return
	AudioManager.create_audio(SoundEffect.SOUND_EFFECT_TYPE.PLAYER_TAKE_DAMAGE)
	health = health - dmg_amount
	player_health_bar.value = health
	if health <= 0:
		health_depleted.emit()


func heal(amount: int) -> void:
	AudioManager.create_audio(SoundEffect.SOUND_EFFECT_TYPE.PLAYER_HEAL)

	health = mini(health + amount, max_health)
	player_health_bar.value = health


func is_full() -> bool:
	return health >= max_health



func heal_from_execution()->void:
	heal(execution_heal_amount)
