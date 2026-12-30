extends State

@export var speed: int = 100
@export var explode_trigger_distance: int = 200

var _direction: Vector2

@onready var _enemy: Enemy = _finite_state_machine.get_parent()


func enter() -> void:
	if debug:
		print(self, " : Enemy Entering Hunt State")
	_enemy.anim_sprite_comp.play("walk")


func update(_delta: float) -> void:
	_enemy.look_at(_enemy.player.global_position)
	_direction = _enemy.global_position.direction_to(_enemy.player.global_position)
	_enemy.velocity = _direction * speed
	_enemy.move_and_slide()
	if (
			_enemy.global_position.distance_to(_enemy.player.global_position)
			< explode_trigger_distance
	):
		exit_state("PrimeExplosion")


func exit_state(new_state := "Stun") -> void:
	transition(new_state)
