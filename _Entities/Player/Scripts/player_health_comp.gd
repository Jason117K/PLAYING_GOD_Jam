class_name PlayerHealthComp
extends Node

signal health_depleted
signal damaged

@export var max_health: int = 100
@export var is_invulnerable := false
@export var execution_heal_amount: int = 50

var _player_health_bar: ProgressBar

@onready var _health: int = max_health


func setup_health(new_health_bar: ProgressBar) -> void:
	_player_health_bar = new_health_bar
	_player_health_bar.max_value = max_health
	_player_health_bar.value = max_health


func take_damage(dmg_amount: int) -> void:
	if is_invulnerable:
		return
	if _health <= 0:
		return
	#AudioManager.create_audio(SoundEffect.SoundEffectType.PLAYER_TAKE_DAMAGE)
	_health = _health - dmg_amount
	damaged.emit()
	_player_health_bar.value = _health
	if _health <= 0:
		health_depleted.emit()


func heal(amount: int) -> void:
	#AudioManager.create_audio(SoundEffect.SoundEffectType.PLAYER_HEAL)

	_health = mini(_health + amount, max_health)
	_player_health_bar.value = _health


func is_full() -> bool:
	return _health >= max_health


func heal_from_execution() -> void:
	heal(execution_heal_amount)
