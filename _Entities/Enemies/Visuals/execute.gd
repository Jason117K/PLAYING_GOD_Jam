extends State

@onready var enemy : MechEnemy = _finite_state_machine.get_parent()
@onready var blink_timer : Timer = $BlinkTimer



var flipped := true 

func enter() -> void:
	if debug:
		print(self, " : Enemy Entering Execute State")
	blink_timer.start()
	enemy.anim_sprite_comp.set_new_base_color(Color.RED)
	enemy.play_execution = true 

func update(_delta: float) -> void:
	pass
	


func exit_state(new_state : String = "Stun")->void:
	transition(new_state)


func _on_blink_timer_timeout() -> void:
	if flipped:
		enemy.anim_sprite_comp.set_new_base_color(Color.WHITE)
		#if enemy.enemy_type == Global.Enemy_Types.SAW_CENTIPEDE:
			#enemy.turn_white()
		flipped = !flipped
	else:
		enemy.anim_sprite_comp.set_new_base_color(Color.RED)
		#if enemy.enemy_type == Global.Enemy_Types.SAW_CENTIPEDE:
			#enemy.turn_red()
		flipped = !flipped
