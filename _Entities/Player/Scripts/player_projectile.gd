extends Node2D

@export var debug := false
@export var knockback_amount: int = 25

@export_group("Streak")
## Solid color bands, from the front of the bullet to the back.
@export var streak_colors: Array[Color] = [Color("fff3a0"), Color("ffd83d"), Color("ff8a1f")]
## Length and thickness in art pixels, before the random stretch.
@export var streak_size := Vector2i(20, 3)
## Each bullet's length is multiplied by a random value between x and y.
@export var streak_random_length := Vector2(1.0, 2.0)

@export_group("Trail")
@export var trail_color := Color("c4261d")
## Thickness in art pixels.
@export var trail_thickness: int = 2
@export var trail_interval := 0.03
@export var trail_fade_time := 0.25

var damage
var stun_value
var velocity: float
var projectile_range
var _distance_travelled := 0.0
var _is_ready = false

var _streak: PixelStreak
var _screen_check: VisibleOnScreenNotifier2D
var _streak_length := 1.0
var _trail_timer := 0.0
# Distance along the path the trail has reached.
var _trail_end := 0.0


func _ready() -> void:
	_create_streak()
	_is_ready = true
	#print(self, " Projectile Spawned")


func _physics_process(delta: float) -> void:
	if _is_ready:
		var step = velocity * delta
		position += transform.x * step
		_distance_travelled += step
		_update_visuals(delta)
		if _distance_travelled >= projectile_range:
			#print("Travelled too far will queue free ", self)
			queue_free()


func _on_body_entered(body: Node2D) -> void:
	if debug:
		print(self, " entered by body ", body)
	if body.has_method("take_damage"):
		_register_hit(body)
		body.take_damage(damage, stun_value)
	if body.has_method(&"take_hit"):
		body.take_hit(global_position, global_transform.x.normalized())
		body.projectile_knockback(self, knockback_amount)
		queue_free()


func _on_area_entered(area: Area2D) -> void:
	if debug:
		print(self, " entered by body ", area)
	if area.has_method("take_damage"):
		_register_hit(area)
		area.take_damage(damage, stun_value)
		queue_free()


func _register_hit(target: Node2D) -> void:
	if target.can_take_damage():
		StyleManager.register(StyleManager.Action.PROJECTILE_HIT)


# --- Visuals only: nothing below affects movement or hits ---


func _create_streak() -> void:
	# Lengths here are in world units; PixelStreak takes art pixels.
	_streak_length = (
			streak_size.x
			* randf_range(streak_random_length.x, streak_random_length.y)
			* PixelFX.PIXEL_SIZE
	)
	_streak = PixelStreak.new()
	_streak.direction = global_transform.x.normalized()
	_streak.length = 1
	_streak.thickness = streak_size.y
	_streak.colors = streak_colors
	add_child(_streak)
	_streak.place(global_position)

	_screen_check = VisibleOnScreenNotifier2D.new()
	_screen_check.rect = Rect2(-_streak_length, -8.0, _streak_length + 8.0, 16.0)
	add_child(_screen_check)


func _update_visuals(delta: float) -> void:
	# Grow out of the muzzle, so the streak never overlaps the player.
	var visible_length := minf(_streak_length, _distance_travelled)
	_streak.set_length(maxi(roundi(visible_length / PixelFX.PIXEL_SIZE), 1))
	_streak.place(global_position)

	_trail_timer -= delta
	if _trail_timer <= 0.0:
		_trail_timer = trail_interval
		_spawn_trail(_distance_travelled - visible_length)


# Fills the gap between the last trail piece and the back of the streak.
func _spawn_trail(streak_back: float) -> void:
	var gap := streak_back - _trail_end
	if gap < PixelFX.PIXEL_SIZE:
		return
	_trail_end = streak_back
	# Bullets that miss can fly far off-screen, so don't spawn trails there.
	if not _screen_check.is_on_screen():
		return
	var trail := PixelStreak.new()
	trail.direction = _streak.direction
	trail.length = ceili(gap / PixelFX.PIXEL_SIZE)
	trail.thickness = trail_thickness
	trail.colors = [trail_color]
	trail.lifetime = trail_fade_time
	get_parent().add_child(trail)
	trail.z_index = z_index
	trail.place(global_position - trail.direction * (_distance_travelled - streak_back))
