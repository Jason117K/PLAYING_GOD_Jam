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

var _is_friendly_explosion := false
var _is_exploding := false
var _current_explosion_radius: float

@onready var _explosion_collision: CollisionShape2D = $CollisionShape2D
@onready var _explosion_collision_circle_shape: CircleShape2D = _explosion_collision.shape
@onready var _initial_explosion_radius: float = _explosion_collision_circle_shape.radius
@onready var _expansion_duration = (
		(explosion_final_radius - _initial_explosion_radius) / expansion_speed
)


func _ready() -> void:
	_explosion_collision.shape = _explosion_collision.shape.duplicate()
	_explosion_collision_circle_shape = _explosion_collision.shape
	if debug:
		print("Expansion Duration is ", _expansion_duration)
	monitoring = false
	_current_explosion_radius = _explosion_collision_circle_shape.radius


func _physics_process(delta: float) -> void:
	if _is_exploding:

		var step := delta * expansion_speed
		_current_explosion_radius += step
		_explosion_collision_circle_shape.radius = _current_explosion_radius
		radius_changed.emit(
				_current_explosion_radius,
				inverse_lerp(
						_initial_explosion_radius,
						explosion_final_radius,
						_current_explosion_radius))

		if _current_explosion_radius >= explosion_final_radius:
			_explosion_finished()


func trigger_explosion() -> void:
	monitoring = true
	_is_exploding = true


func parry(_new_direction: Vector2):
	if _is_exploding and not _is_friendly_explosion:
		StyleManager.register(StyleManager.Action.EXPLOSION_DISRUPTED)
	_explosion_finished()


func friendly_explosion() -> void:
	print("FRIENDLY EXPLODE")
	set_collision_mask_value(1, false)
	set_collision_mask_value(5, true)
	_is_friendly_explosion = true
	get_parent().anim_sprite_comp.play(explode_anim_name)


func _explosion_finished() -> void:
	explosion_completed.emit()
	_is_exploding = false
	set_deferred("monitoring", false)
	_current_explosion_radius = _initial_explosion_radius
	_explosion_collision_circle_shape.radius = _current_explosion_radius
	if _is_friendly_explosion:
		died_from_friendly_explosion.emit()


func _on_body_entered(body: Node2D) -> void:
	if body == get_parent():
		return
	if debug:
		print(self, " EXPLOSION AREA entered by body ", body)
	if not _is_exploding:

		return
	if body.has_method("take_damage"):
		body.take_damage(explosion_damage)
		if _is_friendly_explosion:
			return
		else:
			_explosion_finished()


func _on_animated_sprite_2d_animation_finished() -> void:
	if _is_friendly_explosion:
		if get_parent().anim_sprite_comp.animation == explode_anim_name:
			friendly_exploded.emit()
