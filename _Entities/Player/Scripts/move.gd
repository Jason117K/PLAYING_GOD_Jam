extends State

@onready var _player := _finite_state_machine.get_parent()


func _ready() -> void:
	_player.player_knocked_back.connect(_transition_to_idle)


func enter() -> void:
	_player.set_jetpack_sound(true)
	if debug:
		print("Entering Move State ", _player)
	# Play idle animation here


func update(_delta: float) -> void:
	if _player.is_executing:
		return
	if Input.is_action_just_pressed("dash"):
		if debug:
			print("Hit the Dash Key In Move")
		if _player.dash_cooldown_left <= 0.0:

			exit_state("Dash")
			return

	if _player.knockback_active == true:
		return

	var input: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if debug:
		#print("Movement vector is ", input)
		pass
	_player.update_animation(input)
	_player.velocity = input * _player.max_speed
	_player.move_and_slide()
	for i in _player.get_slide_collision_count():
		var collision = _player.get_slide_collision(i)
		var collider = collision.get_collider()
		# Won't Work With Areas
		if collider and collider.is_in_group("ContactDMG") and not _player.is_executing:
			if debug:
				print("Player Made Contact With : ", collider)
			_player.hit(collider)
			if collider.has_method("get_damage"):
				_player.take_damage(collider.get_damage())

	if input == Vector2.ZERO:
		if debug:
			print(" Player Should go to IDLE State ")
		_transition_to_idle()
	else:
		_player.facing = input.normalized()


func exit_state(new_state := "Idle") -> void:
	transition(new_state)


func _transition_to_idle() -> void:
	_player.set_jetpack_sound(false)
	exit_state("Idle")
