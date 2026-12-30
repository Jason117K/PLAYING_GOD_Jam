extends Area2D

signal explosion_completed
signal friendly_exploded
signal radius_changed(radius: float, progress: float)
signal died_from_friendly_explosion

@export var explosion_final_radius: int = 400
@export var expansion_speed: int = 100
@export var explosion_damage: int = 25
@export var explode_anim_name := "explode"
@export var debug := false

var is_friendly_explosion := false
var is_exploding := false
var current_explosion_radius: float

@onready var explosion_collision: CollisionShape2D = $CollisionShape2D
@onready var explosion_collision_circle_shape: CircleShape2D = explosion_collision.shape
@onready var initial_explosion_radius: float = explosion_collision_circle_shape.radius
@onready var expansion_duration = (
		(explosion_final_radius - initial_explosion_radius) / expansion_speed
)


func _ready() -> void:
	explosion_collision.shape = explosion_collision.shape.duplicate()
	explosion_collision_circle_shape = explosion_collision.shape
	if debug:
		print("Expansion Duration is ", expansion_duration)
	monitoring = false
	current_explosion_radius = explosion_collision_circle_shape.radius


func _physics_process(delta: float) -> void:
	if is_exploding:

		var step := delta * expansion_speed
		current_explosion_radius += step
		explosion_collision_circle_shape.radius = current_explosion_radius
		radius_changed.emit(
				current_explosion_radius,
				inverse_lerp(
						initial_explosion_radius, explosion_final_radius, current_explosion_radius))

		if current_explosion_radius >= explosion_final_radius:
			explosion_finished()


func trigger_explosion() -> void:
	monitoring = true
	is_exploding = true


func parry(_new_direction: Vector2):
	if is_exploding and not is_friendly_explosion:
		StyleManager.register(StyleManager.Action.EXPLOSION_DISRUPTED)
	explosion_finished()


func explosion_finished() -> void:
	explosion_completed.emit()
	is_exploding = false
	set_deferred("monitoring", false)
	current_explosion_radius = initial_explosion_radius
	explosion_collision_circle_shape.radius = current_explosion_radius
	if is_friendly_explosion:
		died_from_friendly_explosion.emit()


func friendly_explosion() -> void:
	print("FRIENDLY EXPLODE")
	set_collision_mask_value(1, false)
	set_collision_mask_value(5, true)
	is_friendly_explosion = true
	get_parent().anim_sprite_comp.play(explode_anim_name)


func _on_body_entered(body: Node2D) -> void:
	if body == get_parent():
		return
	if debug:
		print(self, " EXPLOSION AREA entered by body ", body)
	if not is_exploding:

		return
	if body.has_method("take_damage"):
		body.take_damage(explosion_damage)
		if is_friendly_explosion:
			return
		else:
			explosion_finished()


func _on_animated_sprite_2d_animation_finished() -> void:
	if is_friendly_explosion:
		if get_parent().anim_sprite_comp.animation == explode_anim_name:
			friendly_exploded.emit()
