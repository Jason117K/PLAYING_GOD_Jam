extends State

signal exploded

@export var explode_anim_name := "explode"

@onready var _enemy: Enemy = _finite_state_machine.get_parent()


func enter() -> void:
	if debug:
		print(self, " : Enemy Entering Explode State")
	_enemy.anim_sprite_comp.play(explode_anim_name)
	#AudioManager.create_audio(SoundEffect.SoundEffectType.BOMB_SPIDER_EXPLODE)


func update(_delta: float) -> void:
	pass


func exit_state(new_state := "Idle") -> void:
	transition(new_state)


func _on_animated_sprite_2d_animation_finished() -> void:
	if _enemy.anim_sprite_comp.animation == explode_anim_name:
		exploded.emit()
