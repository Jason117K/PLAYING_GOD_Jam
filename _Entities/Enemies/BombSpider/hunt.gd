extends State

@export var speed := 100
@export var explode_trigger_distance := 200 

@onready var enemy :MechEnemy= _finite_state_machine.get_parent()

var direction : Vector2

func enter() -> void:
	if debug:
		print(self, " : Enemy Entering Hunt State")
	enemy.anim_sprite_comp.play("walk")


func update(_delta: float) -> void:
	enemy.look_at(enemy.player.global_position)
	direction = enemy.global_position.direction_to(enemy.player.global_position)
	enemy.velocity = direction * speed
	enemy.move_and_slide()
	if enemy.global_position.distance_to(enemy.player.global_position) < explode_trigger_distance:
		exit_state("PrimeExplosion")


func exit_state(new_state : String = "Stun")->void:
	transition(new_state)
