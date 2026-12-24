class_name SnakeBoss
extends Node2D

## Emitted when the boss fires a projectile during CHASE_ATTACK.
signal projectile_requested(spawn_position: Vector2, direction: Vector2)

enum TempState {
	NORMAL,
	CHASE_ATTACK,
	RECOVER,
}

@export_group("References")
@export var head: CharacterBody2D
@export var nav_agent: NavigationAgent2D
@export var segments_container: Node2D
@export var repath_timer: Timer
@export var attack_cooldown_timer: Timer
@export var attack_duration_timer: Timer
@export var shot_timer: Timer
@export var player_group: StringName = &"player"

@export_group("Body Chain")
@export var segment_count: int = 12
@export var segment_spacing: float = 34.0
@export var min_point_distance: float = 8.0
@export var curve_bake_interval: float = 8.0
@export var tangent_lookahead: float = 4.0

@export_group("Movement & Steering")
@export var base_speed: float = 210.0
@export var acceleration: float = 900.0
@export var deceleration: float = 700.0
@export var max_turn_rate_rad: float = 4.5
@export var target_desired_distance: float = 32.0
@export var roam_radius: float = 420.0

@export_group("Sinusoidal Weave")
@export var normal_weave_amplitude: float = 0.25
@export var normal_weave_frequency: float = 3.2
@export var attack_weave_amplitude: float = 0.62
@export var attack_weave_frequency: float = 5.5
@export var attack_speed_multiplier: float = 1.45

@export_group("Visuals")
@export var flip_v_on_left_heading: bool = true
@export var head_sprite: Sprite2D
@export var segment_sprites: Array[Sprite2D] = []

var _curve: Curve2D = Curve2D.new()
var _segments: Array[Node2D] = []
var _state: TempState = TempState.NORMAL
var _weave_phase: float = 0.0
var _active_weave_amp: float = 0.25
var _active_weave_freq: float = 3.2
var _active_speed_mult: float = 1.0
var _current_target: Vector2 = Vector2.ZERO
var _has_seeded_trail: bool = false


func _ready() -> void:
	_curve.bake_interval = curve_bake_interval

	if segments_container:
		segments_container.y_sort_enabled = true
		for child in segments_container.get_children():
			if child is Node2D:
				_segments.append(child)

	if segment_count > 0 and _segments.size() > segment_count:
		_segments.resize(segment_count)

	if nav_agent:
		nav_agent.target_desired_distance = target_desired_distance
		nav_agent.path_desired_distance = maxf(12.0, target_desired_distance * 0.75)

	if repath_timer:
		repath_timer.timeout.connect(_on_repath_timer_timeout)
	if attack_cooldown_timer:
		attack_cooldown_timer.timeout.connect(_on_attack_cooldown_timeout)
	if attack_duration_timer:
		attack_duration_timer.timeout.connect(_on_attack_duration_timeout)
	if shot_timer:
		shot_timer.timeout.connect(_on_shot_timer_timeout)

	# Defer initial seeding by one physics frame so NavigationServer2D has a valid map.
	call_deferred(&"_initialize_boss")


func _initialize_boss() -> void:
	await get_tree().physics_frame
	reset_trail_behind_head()
	_enter_state(TempState.NORMAL)
	_pick_new_roam_target()


func _physics_process(delta: float) -> void:
	if head == null:
		return

	_update_state_transitions()
	_apply_head_movement(delta)
	_record_trail_point()
	_prune_excess_curve_points()
	_update_body_segments()
	_update_visual_flips()


## Clears and pre-seeds the Curve2D straight behind the head so segments never bunch at (0, 0).
func reset_trail_behind_head() -> void:
	_curve.clear_points()
	var head_pos := head.global_position
	var back_dir := -Vector2.RIGHT.rotated(head.rotation)
	var total_needed := float(_segments.size()) * segment_spacing + min_point_distance * 2.0

	# Add points from tail to head so index 0 is the oldest point and the last point is the head.
	var steps := maxi(2, int(ceil(total_needed / maxf(min_point_distance, 1.0))))
	for s in range(steps, -1, -1):
		var dist := float(s) * min_point_distance
		_curve.add_point(head_pos + back_dir * dist)

	_has_seeded_trail = true
	_update_body_segments()


func _enter_state(new_state: TempState) -> void:
	_state = new_state

	match _state:
		TempState.NORMAL:
			_active_weave_amp = normal_weave_amplitude
			_active_weave_freq = normal_weave_frequency
			_active_speed_mult = 1.0
			if shot_timer:
				shot_timer.stop()
			if attack_cooldown_timer and attack_cooldown_timer.is_stopped():
				attack_cooldown_timer.start(randf_range(5.0, 8.0))
			_pick_new_roam_target()

		TempState.CHASE_ATTACK:
			_active_weave_amp = attack_weave_amplitude
			_active_weave_freq = attack_weave_frequency
			_active_speed_mult = attack_speed_multiplier
			_update_player_target()
			if attack_duration_timer:
				attack_duration_timer.start(randf_range(4.0, 6.0))
			if shot_timer:
				shot_timer.start(0.16)

		TempState.RECOVER:
			_active_weave_amp = normal_weave_amplitude * 0.5
			_active_weave_freq = normal_weave_frequency * 0.75
			_active_speed_mult = 0.65
			if shot_timer:
				shot_timer.stop()
			if attack_duration_timer:
				attack_duration_timer.start(1.2)


func _update_state_transitions() -> void:
	if _state == TempState.NORMAL and attack_cooldown_timer and attack_cooldown_timer.is_stopped():
		if _get_player() != null:
			_enter_state(TempState.CHASE_ATTACK)


func _apply_head_movement(delta: float) -> void:
	var desired_speed := base_speed * _active_speed_mult
	var base_dir := _get_navigation_direction()

	if base_dir == Vector2.ZERO:
		# Smoothly decelerate when no navigation direction is available.
		head.velocity = head.velocity.move_toward(Vector2.ZERO, deceleration * delta)
		head.move_and_slide()
		return

	# Advance sinusoidal weave phase and blend a perpendicular steering bias.
	_weave_phase = wrapf(_weave_phase + _active_weave_freq * delta, 0.0, TAU)
	var perp := Vector2(-base_dir.y, base_dir.x)
	var weave_offset := sin(_weave_phase) * _active_weave_amp
	var steer_dir := (base_dir + perp * weave_offset).normalized()

	# Clamp angular change in velocity space (not raw pathfinding) to prevent doubling back.
	var desired_velocity := steer_dir * desired_speed
	if head.velocity.length_squared() > 0.01:
		var current_angle := head.velocity.angle()
		var target_angle := desired_velocity.angle()
		var clamped_angle := rotate_toward(current_angle, target_angle, max_turn_rate_rad * delta)
		var current_speed := move_toward(head.velocity.length(), desired_speed, acceleration * delta)
		head.velocity = Vector2.from_angle(clamped_angle) * current_speed
	else:
		head.velocity = head.velocity.move_toward(desired_velocity, acceleration * delta)

	head.move_and_slide()

	if head.velocity.length_squared() > 1.0:
		head.rotation = head.velocity.angle()


func _get_navigation_direction() -> Vector2:
	if nav_agent == null:
		return head.global_position.direction_to(_current_target)

	if nav_agent.is_navigation_finished():
		if _state == TempState.NORMAL:
			_pick_new_roam_target()
		else:
			_update_player_target()

	var next_pos := nav_agent.get_next_path_position()
	var to_next := next_pos - head.global_position
	if to_next.length_squared() < 1.0:
		return Vector2.ZERO
	return to_next.normalized()


func _record_trail_point() -> void:
	var head_pos := head.global_position
	var count := _curve.get_point_count()
	if count == 0:
		_curve.add_point(head_pos)
		return

	var last_pos := _curve.get_point_position(count - 1)
	if last_pos.distance_to(head_pos) >= min_point_distance:
		_curve.add_point(head_pos)


func _prune_excess_curve_points() -> void:
	if not _has_seeded_trail:
		return

	var required_len := float(_segments.size()) * segment_spacing + min_point_distance * 3.0
	while _curve.get_point_count() > 3 and _curve.get_baked_length() > required_len:
		_curve.remove_point(0)


func _update_body_segments() -> void:
	var count := _segments.size()
	if count == 0 or _curve.get_point_count() < 2:
		return

	var baked_len := _curve.get_baked_length()
	if baked_len <= 0.0:
		return

	for i in range(count):
		var seg := _segments[i]
		if seg == null:
			continue

		var offset := maxf(0.0, baked_len - float(i + 1) * segment_spacing)
		var pos := _curve.sample_baked(offset, true)
		var ahead_offset := minf(baked_len, offset + tangent_lookahead)
		var ahead_pos := _curve.sample_baked(ahead_offset, true)
		var tangent := ahead_pos - pos

		seg.global_position = pos
		if tangent.length_squared() > 0.0001:
			seg.rotation = tangent.angle()


func _update_visual_flips() -> void:
	if not flip_v_on_left_heading:
		return

	if head_sprite:
		head_sprite.flip_v = cos(head.rotation) < 0.0

	for i in range(mini(_segments.size(), segment_sprites.size())):
		var sprite := segment_sprites[i]
		var seg := _segments[i]
		if sprite and seg:
			sprite.flip_v = cos(seg.rotation) < 0.0


func _pick_new_roam_target() -> void:
	var angle := randf() * TAU
	var radius := sqrt(randf()) * roam_radius
	var candidate := global_position + Vector2.from_angle(angle) * radius
	_set_nav_target(candidate)


func _update_player_target() -> void:
	var player := _get_player()
	if player:
		_set_nav_target(player.global_position)


func _set_nav_target(world_pos: Vector2) -> void:
	_current_target = world_pos
	if nav_agent == null:
		return
	var map_rid := nav_agent.get_navigation_map()
	if map_rid.is_valid():
		nav_agent.target_position = NavigationServer2D.map_get_closest_point(map_rid, world_pos)
	else:
		nav_agent.target_position = world_pos


func _get_player() -> Node2D:
	var nodes := get_tree().get_nodes_in_group(player_group)
	if nodes.is_empty():
		return null
	return nodes[0] as Node2D


func _on_repath_timer_timeout() -> void:
	match _state:
		TempState.NORMAL:
			if head.global_position.distance_to(_current_target) <= target_desired_distance * 1.5:
				_pick_new_roam_target()
		TempState.CHASE_ATTACK:
			_update_player_target()
		TempState.RECOVER:
			pass


func _on_attack_cooldown_timeout() -> void:
	if _state == TempState.NORMAL and _get_player() != null:
		_enter_state(TempState.CHASE_ATTACK)


func _on_attack_duration_timeout() -> void:
	if _state == TempState.CHASE_ATTACK:
		_enter_state(TempState.RECOVER)
	elif _state == TempState.RECOVER:
		_enter_state(TempState.NORMAL)


func _on_shot_timer_timeout() -> void:
	if _state != TempState.CHASE_ATTACK or head == null:
		return
	var player := _get_player()
	if player == null:
		return
	var dir := head.global_position.direction_to(player.global_position)
	projectile_requested.emit(head.global_position, dir)
