extends State

var _flipped := true

@onready var _enemy: Enemy = _finite_state_machine.get_parent()
@onready var _blink_timer: Timer = $BlinkTimer


func enter() -> void:
	if debug:
		print(self, " : Enemy Entering Execute State")
	_blink_timer.start()
	_enemy.anim_sprite_comp.set_new_base_color(Color.RED)
	_enemy.play_execution = true


func update(_delta: float) -> void:
	pass


func exit_state(new_state := "Stun") -> void:
	transition(new_state)


func _on_blink_timer_timeout() -> void:
	if _flipped:
		_enemy.anim_sprite_comp.set_new_base_color(Color.WHITE)
		#if _enemy.enemy_type == Global.EnemyType.SAW_CENTIPEDE:
			#_enemy.turn_white()
		_flipped = not _flipped
	else:
		_enemy.anim_sprite_comp.set_new_base_color(Color.RED)
		#if _enemy.enemy_type == Global.EnemyType.SAW_CENTIPEDE:
			#_enemy.turn_red()
		_flipped = not _flipped
