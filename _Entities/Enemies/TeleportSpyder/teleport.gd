extends State

@export var enemy_sprite_comp : AnimatedSprite2D
@export var before_teleport_wait_time : float = 2
@export var after_teleport_wait_time : float = 2
@export var screen_margin : float = 32.0 
@export var stand_still_debug := false 

@onready var enemy : MechEnemy = _finite_state_machine.get_parent()
@onready var teleport_timer : Timer = $Timer

var can_rotate := true 

const MAX_ATTEMPTS := 30

var teleport_area : CollisionShape2D
var teleport_position : Vector2
var teleported := false
var region : NavigationRegion2D

func enter() -> void:
	if debug:
		print(self, " : Enemy Entering Teleport State")
	if enemy.enemy_type == Global.Enemy_Types.LASER_DRAGONFLY:
		enemy.laser_warning.show()
	can_rotate = true 
	teleported = false
	region = get_tree().get_first_node_in_group("nav_region") as NavigationRegion2D
	teleport_area = enemy.player.get_teleport_area()
	
	if debug:
		print("Teleport Position Is ",teleport_position)
		
	teleport_timer.one_shot = true
	teleport_timer.wait_time = (before_teleport_wait_time * enemy.speed_mult)
	teleport_timer.start()
	enemy_sprite_comp.play("walk")


func _on_timer_timeout() -> void:
	if teleported:
		exit_state("Shoot")
		
	else:
		AudioManager.create_audio(SoundEffect.SOUND_EFFECT_TYPE.ENEMY_TELEPORT)
		teleported = true
		var result = _find_teleport_position()
		if result == null:
			# No free spot found. Handle it here, e.g. switch back to a chase state.
			if debug:
				print("No Point Found")
			return
		teleport_position = result
		teleport()
		teleport_timer.start()
		#can_rotate = false
		#enemy.look_at(enemy.player.global_position)


func teleport()->void:
	enemy.break_lock_on.emit(enemy)
	if !stand_still_debug:
		enemy.global_position = teleport_position
	else:
		pass
	
	teleport_timer.wait_time = (after_teleport_wait_time  * enemy.speed_mult)
	teleport_timer.start()
	

func update(_delta: float) -> void:
	if can_rotate:
		enemy.look_at(enemy.player.global_position)


func _find_teleport_position() -> Variant:
	for i in MAX_ATTEMPTS:
		var point := _random_point_in_shape(teleport_area)
		if check_point(point):
			return point
		#if _is_on_screen(point) and not _overlaps_character_or_terrain(point):
				#return point
	return null


func check_point(point_to_check : Vector2)->bool:
	if !_is_on_screen(point_to_check):
		return false
	if  _overlaps_character_or_terrain(point_to_check):
		return false
		
	if is_point_inside_navigation_region(region,point_to_check):
		pass
	else:
		return false 
		
	return true 

func is_point_inside_navigation_region(given_region: NavigationRegion2D, global_point: Vector2) -> bool:
	var nav_poly := given_region.navigation_polygon
	if nav_poly == null:
		return false

	# NavigationPolygon vertices are in the region's local space
	var local_point := given_region.to_local(global_point)
	var vertices := nav_poly.get_vertices()

	for i in nav_poly.get_polygon_count():
		var polygon := PackedVector2Array()
		for index in nav_poly.get_polygon(i):
			polygon.append(vertices[index])
		if Geometry2D.is_point_in_polygon(local_point, polygon):
			return true

	return false

# Returns a random point, in global coordinates, inside the CollisionShape2D.
func _random_point_in_shape(area: CollisionShape2D) -> Vector2:
	var shape := area.shape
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
	var enemy_shape: CollisionShape2D = enemy.get_hurtbox_collision()
	

	# Move the enemy's shape so the enemy's origin sits on `point`.
	var xform := enemy_shape.global_transform
	xform.origin += point - enemy.global_position

	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = enemy_shape.shape
	query.transform = xform
	query.collide_with_bodies = true
	query.collide_with_areas = false
	query.exclude = [enemy.get_rid()]  # don't count the enemy itself

	var space := get_viewport().world_2d.direct_space_state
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


func exit_state(new_state : String = "Shoot")->void:
	if enemy.enemy_type == Global.Enemy_Types.LASER_DRAGONFLY:
		enemy.laser_warning.hide()
	teleport_timer.stop()
	transition(new_state)
