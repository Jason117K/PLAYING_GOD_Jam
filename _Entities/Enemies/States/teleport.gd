extends State

const MAX_ATTEMPTS: int = 30

@export var enemy_sprite_comp: AnimatedSprite2D
@export var before_teleport_wait_time: float = 2
@export var after_teleport_wait_time: float = 2
@export var screen_margin := 32.0
@export var stand_still_debug := false

var _can_rotate := true
var _teleport_area: CollisionShape2D
var _teleport_position: Vector2
var _teleported := false
var _region: NavigationRegion2D

@onready var _enemy: Enemy = _finite_state_machine.get_parent()
@onready var _teleport_timer: Timer = $Timer


func enter() -> void:
	if debug:
		print(self, " : Enemy Entering Teleport State")

	#_enemy.laser_warning.show()
	_can_rotate = true
	_teleported = false
	_region = get_tree().get_first_node_in_group("nav_region") as NavigationRegion2D
	_teleport_area = _enemy.player.get_teleport_area()

	if debug:
		print("Teleport Position Is ", _teleport_position)

	_teleport_timer.one_shot = true
	_teleport_timer.wait_time = (before_teleport_wait_time * _enemy.speed_mult)
	_teleport_timer.start()
	enemy_sprite_comp.play("walk")


func update(_delta: float) -> void:
	if _can_rotate:
		_enemy.look_at(_enemy.player.global_position)


func exit_state(new_state := "Shoot") -> void:
	_teleport_timer.stop()
	transition(new_state)


func _teleport() -> void:
	_enemy.lock_on_broken.emit(_enemy)
	if not stand_still_debug:
		_enemy.global_position = _teleport_position
	else:
		pass

	_teleport_timer.wait_time = (after_teleport_wait_time * _enemy.speed_mult)
	_teleport_timer.start()


func _check_point(point_to_check: Vector2) -> bool:
	if not _is_on_screen(point_to_check):
		return false
	if _overlaps_character_or_terrain(point_to_check):
		return false

	if _is_point_inside_navigation_region(_region, point_to_check):
		pass
	else:
		return false

	return true


func _is_point_inside_navigation_region(
		given_region: NavigationRegion2D, global_point: Vector2
) -> bool:
	var nav_poly: NavigationPolygon = given_region.navigation_polygon
	if nav_poly == null:
		return false

	# NavigationPolygon vertices are in the region's local space
	var local_point := given_region.to_local(global_point)
	var vertices: PackedVector2Array = nav_poly.get_vertices()

	for i in nav_poly.get_polygon_count():
		var polygon := PackedVector2Array()
		for index in nav_poly.get_polygon(i):
			polygon.append(vertices[index])
		if Geometry2D.is_point_in_polygon(local_point, polygon):
			return true

	return false


func _on_timer_timeout() -> void:
	if _teleported:
		exit_state("Shoot")

	else:
		#AudioManager.create_audio(SoundEffect.SoundEffectType.ENEMY_TELEPORT)
		_teleported = true
		var result = _find_teleport_position()
		if result == null:
			# No free spot found. Handle it here, e.g. switch back to a chase state.
			if debug:
				print("No Point Found")
			return
		_teleport_position = result
		_teleport()
		_teleport_timer.start()
		#_can_rotate = false
		#_enemy.look_at(_enemy.player.global_position)


func _find_teleport_position() -> Variant:
	for i in MAX_ATTEMPTS:
		var point: Vector2 = _random_point_in_shape(_teleport_area)
		if _check_point(point):
			return point
		#if _is_on_screen(point) and not _overlaps_character_or_terrain(point):
				#return point
	return null


# Returns a random point, in global coordinates, inside the CollisionShape2D.
func _random_point_in_shape(area: CollisionShape2D) -> Vector2:
	var shape: Shape2D = area.shape
	var local_point := Vector2.ZERO

	if shape is RectangleShape2D:
		var half: Vector2 = shape.size / 2.0
		local_point = Vector2(randf_range(-half.x, half.x), randf_range(-half.y, half.y))
	elif shape is CircleShape2D:
		# sqrt() spreads points evenly. Without it they cluster near the centre.
		var r: float = shape.radius * sqrt(randf())
		local_point = Vector2.from_angle(randf() * TAU) * r
	else:
		push_warning("Teleport area shape type not supported: %s" % shape)

	# Applies the node's global position, rotation and scale.
	return area.global_transform * local_point


# True if the enemy's collision shape, placed at `point`, would touch a CharacterBody2D.
func _overlaps_character_or_terrain(point: Vector2) -> bool:
	var enemy_shape: CollisionShape2D = _enemy.get_hurtbox_collision()

	# Move the enemy's shape so the enemy's origin sits on `point`.
	var xform := enemy_shape.global_transform
	xform.origin += point - _enemy.global_position

	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = enemy_shape.shape
	query.transform = xform
	query.collide_with_bodies = true
	query.collide_with_areas = false
	# don't count the enemy itself
	query.exclude = [_enemy.get_rid()]

	var space: PhysicsDirectSpaceState2D = get_viewport().world_2d.direct_space_state
	var hits: Array[Dictionary] = space.intersect_shape(query, 8)
	for hit in hits:
		if hit.collider is CharacterBody2D:
			return true
		if hit.collider is StaticBody2D:
			return true
	return false


func _is_on_screen(point: Vector2) -> bool:
	var viewport := get_viewport()
	var screen_pos := viewport.get_canvas_transform() * point
	var screen_rect := viewport.get_visible_rect().grow(-screen_margin)
	return screen_rect.has_point(screen_pos)
