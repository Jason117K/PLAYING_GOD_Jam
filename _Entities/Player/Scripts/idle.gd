extends State

@onready var _player := _finite_state_machine.get_parent()


func enter() -> void:
	pass
	if debug:
		print("Entering Idle State ", _player)
	# Play idle animation here


func update(_delta: float) -> void:
	#print("Player Position in IDLE STATE is ", _player.global_position)
	if _player.is_executing:
		return
	if Input.is_action_just_pressed("dash"):
		if debug:
			print("Hit the Dash Key In Idle")
		if _player.dash_cooldown_left <= 0.0:
			transition("Dash")
			return
		else:
			print("Player Dash Cool Down is ", _player.dash_cooldown_left)

	var input: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if input != Vector2.ZERO:
		transition("Move")

	#if _player.velocity.length() > 0:
		# Transition using the state's ID or ID path if nested
		#transition("Move/Walk")
