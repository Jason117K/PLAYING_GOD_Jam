extends State

@onready var player := _finite_state_machine.get_parent()


func _ready() -> void:
	player.player_knocked_back.connect(transition_to_idle)

func enter() -> void:
	player.set_jetpack_sound(true)
	if debug:
		print("Entering Move State ", player )
	# Play idle animation here

func update(_delta: float) -> void:
	if player.is_executing:
		return 
	if Input.is_action_just_pressed("dash"):
		if debug:
			print("Hit the Dash Key In Move")
		if player.dash_cooldown_left <= 0.0:
			
			exit_state("Dash")
			return
			
				
	if player.knockback_active == true:
		return 
		
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if debug:
		#print("Movement vector is ", input)
		pass
	player.update_animation(input)
	player.velocity = input * player.max_speed
	player.move_and_slide()
	for i in player.get_slide_collision_count():
		var collision = player.get_slide_collision(i)
		var collider = collision.get_collider()
		#Won't Work With Areas
		if collider and collider.is_in_group("ContactDMG") and !player.is_executing:
			if debug:
				print("Player Made Contact With : ",collider)
			player.hit(collider)
			if collider.has_method("get_damage"):
				player.take_damage(collider.get_damage())


			
	if input == Vector2.ZERO:
		if debug:
			print(" Player Should go to IDLE State ")
		transition_to_idle()
	else:
		player.facing = input.normalized()

func transition_to_idle()->void:
	player.set_jetpack_sound(false)
	exit_state("Idle")
	
	
func exit_state(new_state : String = "Idle")->void:
	transition(new_state)
