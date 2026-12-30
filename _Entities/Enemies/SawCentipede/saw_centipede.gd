class_name Saw_Centipede extends MechEnemy


@onready var overshoot_distance := 5
@onready var stop_lunge_distance : float = 50
@export var this_knockback_force_val := 400
@export var contact_damage :float = 10 
@export var all_hurtboxes : Array[Area2D]
@export_group("References")
@export var head: CharacterBody2D
@export var nav_agent: NavigationAgent2D
@export var segments_container: Node2D
@export var player_group: StringName = &"player"

@export_group("Straight-Right Match Test")
@export var straight_right_test: bool = false
@export var disable_head_aim_in_test: bool = false

@export_group("Body Chain")
@export var segment_count: int = 10
@export var segment_spacing: float = 34.0
@export var min_point_distance: float = 4.0
@export var curve_bake_interval: float = 4.0
@export var tangent_lookahead: float = 4.0

@export_group("Centipede Orientation")
@export var segment_angle_offset_rad: float = 0.0     ## 0 = art's forward/up matches tangent; adjust if needed.
@export var rotation_smoothing_rad: float = 18.0      ## 0 = instant snap; >0 = smooth turn without lag.

@export_group("Movement & Steering")
@export var base_speed: float = 210.0
@onready var og_base_speed := base_speed
@onready var lunge_speed := 500
@export var acceleration: float = 900.0
@export var deceleration: float = 700.0
@export var max_turn_rate_rad: float = 4.5
@export var target_desired_distance: float = 32.0
@export var roam_radius: float = 420.0
@export var repath_interval_sec: float = 0.1
@export var fallback_direct_follow_when_no_nav: bool = true

@export_group("Sinusoidal Weave")
@export var normal_weave_amplitude: float = 0.25
@export var normal_weave_frequency: float = 3.2
@export var attack_weave_amplitude: float = 0.55
@export var attack_weave_frequency: float = 5.5
@export var attack_speed_multiplier: float = 1.45

@export_group("Visuals")
@export var flip_v_on_left_heading: bool = false
@export var head_sprite: AnimatedSprite2D
@export var head_aim_pivot: Node2D
@export var segment_sprites: Array[AnimatedSprite2D] = []
@export var head_idle_anim: StringName = &"default"
@export var segment_idle_anim: StringName = &"default"

@export_group("Debug")
@export var debug_trail_logs: bool = false
@export var debug_log_interval_sec: float = 0.5
@export var debug_jump_threshold_px: float = 120.0
@export var debug_log_all_segments: bool = false
@export var debug_draw_curve: bool = false

@onready var lunge_state := $FiniteStateMachine/Lunge
@onready var head_sprite_visual := $HeadSprite/HeadSprite2


const FLIP_DEADZONE_X := 0.08
#var _last_facing_left: bool = false
var _curve: Curve2D = Curve2D.new()
var _segments: Array[Node2D] = []
var _weave_phase: float = 0.0
var _active_weave_amp: float = 0.25
var _active_weave_freq: float = 3.2
var _active_speed_mult: float = 1.0
var _current_target: Vector2 = Vector2.ZERO
var _has_seeded_trail: bool = false
var _repath_accum: float = 0.0

var _debug_log_timer: float = 0.0
var _debug_frame_counter: int = 0
var _last_recorded_pos: Vector2 = Vector2.ZERO
var _has_last_recorded_pos: bool = false
var is_lunging := false
var lunge_point : Vector2 
var last_known_player_location : Vector2

var walk_sfx : AudioStreamPlayer2D

func _ready() -> void:
	super()
	_curve.bake_interval = curve_bake_interval
	_active_weave_amp = normal_weave_amplitude
	_active_weave_freq = normal_weave_frequency
	_active_speed_mult = 1.0

	if segments_container:
		segments_container.y_sort_enabled = true
		segments_container.visible = false
		for child in segments_container.get_children():
			if child is Node2D:
				if child.top_level:
					push_warning("[Centipede] Segment '%s' had top_level=true; forcing false for container sync." % child.name)
					child.top_level = false
				_segments.append(child)

	if segment_count > 0 and _segments.size() > segment_count:
		_segments.resize(segment_count)

	if nav_agent:
		nav_agent.target_desired_distance = target_desired_distance
		nav_agent.path_desired_distance = maxf(12.0, target_desired_distance * 0.75)

	for hurtbox in all_hurtboxes:
		hurtbox.contact_damage = contact_damage
		hurtbox.this_knockback_force_val = this_knockback_force_val
		hurtbox.segment_take_damage.connect(take_damage)
		
	_start_animations()
	call_deferred(&"_initialize_boss")


func _initialize_boss() -> void:
	await get_tree().physics_frame
	if is_inside_tree() and head != null:
		reset_trail_behind_head()
		if not straight_right_test:
			_start_follow_player()
	start_walk_sfx_loop()

func start_walk_sfx_loop()->void:
	
	walk_sfx = AudioManager.create_return_2d_audio_at_location(self.global_position,
							SoundEffect.SOUND_EFFECT_TYPE.CENTIPEDE_CRAWL)
	walk_sfx.finished.connect(continue_walk_sfx_loop)

func continue_walk_sfx_loop()->void:
	walk_sfx = AudioManager.create_return_2d_audio_at_location(self.global_position,
							SoundEffect.SOUND_EFFECT_TYPE.CENTIPEDE_CRAWL)
	pass
	

func _physics_process(delta: float) -> void:
	_debug_frame_counter += 1
	if head == null:
		if debug_trail_logs:
			push_warning("[Centipede] head is NULL on frame %d" % _debug_frame_counter)
		return

	if not (straight_right_test and disable_head_aim_in_test):
		if !is_lunging:
			_aim_head_at_player()
	elif head_aim_pivot != null:
		head_aim_pivot.rotation = 0.0

	if straight_right_test:
		pass
	else:
		if !is_lunging:
			_sync_player_location(delta)

	_apply_head_movement(delta)
	_record_trail_point()
	_prune_excess_curve_points()
	_update_body_segments()
	_debug_log_trail(delta)
	_update_visual_flips()

	if debug_draw_curve:
		queue_redraw()


func start_lunge()->void:
	last_known_player_location = player.global_position
	var direction_traveling := self.global_position.direction_to(last_known_player_location)
	var normalized_direction := direction_traveling.normalized()
	var additional_movement := overshoot_distance * normalized_direction
	lunge_point = last_known_player_location + additional_movement
	#last_known_player_location = player.global_position
	if debug:
		print("Last Known Player Position is ", last_known_player_location)
		print("Lunge Point is  ", lunge_point)
	base_speed = lunge_speed
	_active_weave_amp = attack_weave_amplitude
	_active_weave_freq = attack_weave_frequency
	anim_sprite_comp.speed_up_animations()
	head_sprite_visual.sprite_frames.set_animation_speed("default",
										anim_sprite_comp.attack_anim_speed)
	is_lunging = true

func stop_lunging()->void:
	is_lunging = false 
	base_speed = og_base_speed
	_active_weave_amp = normal_weave_amplitude
	_active_weave_freq = normal_weave_frequency
	anim_sprite_comp.reset_animation_speed()
	head_sprite_visual.sprite_frames.set_animation_speed("default",5)
	lunge_state.exit_state("Hunt") 
	
	
	

func _start_animations() -> void:
	if head_sprite != null and head_sprite.sprite_frames != null:
		if head_sprite.sprite_frames.has_animation(head_idle_anim):
			head_sprite.play(head_idle_anim)

	for seg_sprite in segment_sprites:
		if seg_sprite != null and seg_sprite.sprite_frames != null:
			if seg_sprite.sprite_frames.has_animation(segment_idle_anim):
				seg_sprite.play(segment_idle_anim)


func _aim_head_at_player() -> void:
	var visual := head_aim_pivot if head_aim_pivot != null else head_sprite
	#var target_player := _get_player()
	var target_player = player
	if visual != null and target_player != null:
		visual.look_at(target_player.global_position)


## Clears and pre-seeds the Curve2D behind the head so segments never bunch at (0, 0).
func reset_trail_behind_head() -> void:
	_has_seeded_trail = false
	if segments_container != null:
		segments_container.visible = false
	_curve.clear_points()

	if head == null:
		return

	var seg_count := maxi(_segments.size(), segment_count)
	var step_dist := maxf(min_point_distance, 4.0)
	var head_pos := head.global_position

	var back_dir := Vector2.LEFT
	if not straight_right_test:
		#var player := _get_player()
		if head.velocity.length_squared() > 1.0:
			back_dir = -head.velocity.normalized()
		elif player != null and player.global_position.distance_squared_to(head_pos) > 1.0:
			back_dir = -(head_pos.direction_to(player.global_position))

	var total_needed := float(seg_count) * segment_spacing + step_dist * 8.0
	var steps := maxi(seg_count + 2, int(ceil(total_needed / step_dist)))

	for s in range(steps, -1, -1):
		var dist := float(s) * step_dist
		_curve.add_point(head_pos + back_dir * dist)

	_last_recorded_pos = head_pos
	_has_last_recorded_pos = true
	_has_seeded_trail = _curve.get_point_count() >= 2 and _curve.get_baked_length() > 0.0

	if _has_seeded_trail:
		_update_body_segments()
		if segments_container != null:
			segments_container.visible = true


func _start_follow_player() -> void:
	_active_weave_amp = attack_weave_amplitude
	_active_weave_freq = attack_weave_frequency
	#_active_speed_mult = attack_speed_multiplier
	_repath_accum = 0.0
	_update_player_target()


func _stop_follow_player() -> void:
	_active_weave_amp = normal_weave_amplitude
	_active_weave_freq = normal_weave_frequency
	_active_speed_mult = 1.0


func _sync_player_location(delta: float) -> void:
	#var player := _get_player()
	if player == null:
		return

	_current_target = player.global_position
	_repath_accum -= delta
	if _repath_accum <= 0.0:
		_repath_accum = maxf(0.02, repath_interval_sec)
		_set_nav_target(_current_target)

#TODO Account for Stun with Speed Mult
func _apply_head_movement(delta: float) -> void:
	#var speed_mult := 1.0 if straight_right_test else _active_speed_mult
	var desired_speed := base_speed * speed_mult
	var base_dir := _get_navigation_direction()

	if base_dir == Vector2.ZERO:
		head.velocity = head.velocity.move_toward(Vector2.ZERO, deceleration * delta)
		head.move_and_slide()
		return

	var weave_amp := 0.0 if straight_right_test else _active_weave_amp
	var weave_freq := 0.0 if straight_right_test else _active_weave_freq

	_weave_phase = wrapf(_weave_phase + weave_freq * delta, 0.0, TAU)
	var perp := Vector2(-base_dir.y, base_dir.x)
	var weave_offset := sin(_weave_phase) * weave_amp
	var steer_dir := (base_dir + perp * weave_offset).normalized()

	var desired_velocity := steer_dir * desired_speed
	if head.velocity.length_squared() > 0.01:
		var current_angle := head.velocity.angle()
		var target_angle := desired_velocity.angle()
		var turn_rate
		if straight_right_test or is_lunging:
			turn_rate = max_turn_rate_rad * 4.0 
		else:
			turn_rate = max_turn_rate_rad * 1.0
		var clamped_angle := rotate_toward(current_angle, target_angle, turn_rate * delta)
		var _current_speed := move_toward(head.velocity.length(), desired_speed, acceleration * delta)
		#head.velocity = Vector2.from_angle(clamped_angle) * current_speed
		head.velocity = Vector2.from_angle(clamped_angle) * base_speed
	else:
		head.velocity = head.velocity.move_toward(desired_velocity, acceleration * delta)

	head.move_and_slide()


func _get_navigation_direction() -> Vector2:
	if straight_right_test:
		return Vector2.RIGHT

	#var player := _get_player()
	if player != null:
		if !is_lunging:
			_current_target = player.global_position
		else:
			_current_target = lunge_point #last_known_player_location
			#print("Last Known Player Pos Is : ", last_known_player_location)
			if self.global_position.distance_to(lunge_point) < stop_lunge_distance:
				stop_lunging()
			return self.global_position.direction_to(lunge_point)

	if nav_agent == null:
		return _direction_to_current_target()

	var map_rid := nav_agent.get_navigation_map()
	if not map_rid.is_valid():
		return _direction_to_current_target() if fallback_direct_follow_when_no_nav else Vector2.ZERO

	if nav_agent.is_navigation_finished():
		if player != null and head.global_position.distance_to(player.global_position) > target_desired_distance:
			_set_nav_target(player.global_position)
		else:
			return Vector2.ZERO

	var next_pos := nav_agent.get_next_path_position()
	var to_next := next_pos - head.global_position
	if to_next.length_squared() < 1.0:
		return _direction_to_current_target() if fallback_direct_follow_when_no_nav else Vector2.ZERO
	return to_next.normalized()


func _direction_to_current_target() -> Vector2:
	if _current_target == Vector2.ZERO:
		return Vector2.ZERO
	var to_target := _current_target - head.global_position
	if to_target.length_squared() <= target_desired_distance * target_desired_distance:
		return Vector2.ZERO
	return to_target.normalized()


func _prune_excess_curve_points() -> void:
	if not _has_seeded_trail:
		return

	var seg_count := maxi(_segments.size(), segment_count)
	var required_len := float(seg_count) * segment_spacing + min_point_distance * 8.0
	var min_points := maxi(4, seg_count + 2)
	var pruned := 0

	while _curve.get_point_count() > min_points and _curve.get_baked_length() > required_len:
		_curve.remove_point(0)
		pruned += 1

	if debug_trail_logs and pruned > 0 and _debug_frame_counter % 15 == 0:
		print(
			"[Centipede PRUNE] frame=%d pruned=%d pts_left=%d baked=%s req=%s" % [
				_debug_frame_counter,
				pruned,
				_curve.get_point_count(),
				snappedf(_curve.get_baked_length(), 0.1),
				snappedf(required_len, 0.1),
			]
		)


func _update_body_segments() -> void:
	if not _has_seeded_trail or head == null:
		return

	var count := _segments.size()
	if count == 0 or _curve.get_point_count() < 2:
		return

	var baked_len := _curve.get_baked_length()
	if baked_len <= 0.0:
		return

	var dt := get_physics_process_delta_time()
	var head_pos := head.global_position
	var smoothing := 0.0 if straight_right_test else rotation_smoothing_rad
	if straight_right_test or is_lunging:
		smoothing = 0.0
	for i in range(count):
		var seg := _segments[i]
		if seg == null:
			continue

		var offset := maxf(0.0, baked_len - float(i + 1) * segment_spacing)
		var pos := _curve.sample_baked(offset, true)
		var ahead_pos := head_pos if i == 0 else _curve.sample_baked(minf(baked_len, offset + tangent_lookahead), true)
		var tangent := ahead_pos - pos

		seg.global_position = pos

		if tangent.length_squared() > 0.0001:
			var target_rot := tangent.angle() + segment_angle_offset_rad
			if smoothing > 0.0:
				seg.rotation = rotate_toward(seg.rotation, target_rot, smoothing * dt)
			else:
				seg.rotation = target_rot


func _update_visual_flips() -> void:
	return


func _update_player_target() -> void:
	#var player := _get_player()
	if player:
		_current_target = player.global_position
		_set_nav_target(player.global_position)


func _set_nav_target(world_pos: Vector2) -> void:
	_current_target = world_pos
	if nav_agent == null:
		return
	var map_rid := nav_agent.get_navigation_map()
	if map_rid.is_valid():
		if NavigationServer2D.map_get_iteration_id(map_rid) > 0:
			nav_agent.target_position = NavigationServer2D.map_get_closest_point(map_rid, world_pos)
	else:
		nav_agent.target_position = world_pos


func _get_player() -> Node2D:
	var nodes := get_tree().get_nodes_in_group(player_group)
	if nodes.is_empty():
		return null
	return nodes[0] as Node2D


func _record_trail_point() -> void:
	var head_pos := head.global_position
	var count := _curve.get_point_count()
	if count == 0:
		_curve.add_point(head_pos)
		_last_recorded_pos = head_pos
		_has_last_recorded_pos = true
		return

	var last_pos := _curve.get_point_position(count - 1)
	var jump_dist := last_pos.distance_to(head_pos)
	if debug_trail_logs and jump_dist >= debug_jump_threshold_px:
		push_warning(
			"[Centipede JUMP] frame=%d dist=%s last=%s head=%s" % [
				_debug_frame_counter, snappedf(jump_dist, 0.1), last_pos, head_pos
			]
		)

	if jump_dist >= min_point_distance:
		_curve.add_point(head_pos)
		_last_recorded_pos = head_pos
		_has_last_recorded_pos = true
	elif count >= 2:
		_curve.set_point_position(count - 1, head_pos)


func _debug_log_trail(delta: float) -> void:
	if not debug_trail_logs:
		return

	_debug_log_timer -= delta
	if _debug_log_timer > 0.0:
		return
	_debug_log_timer = maxf(0.05, debug_log_interval_sec)

	var baked_len := _curve.get_baked_length()
	var seg_count := _segments.size()
	var head_pos := head.global_position
	print(
		"[Centipede] f=%d pts=%d baked=%s head=%s target=%s" % [
			_debug_frame_counter,
			_curve.get_point_count(),
			snappedf(baked_len, 0.1),
			head_pos,
			_current_target,
		]
	)

	for i in range(seg_count):
		var seg := _segments[i]
		if seg == null:
			continue
		if debug_log_all_segments or i == 0 or i == seg_count - 1:
			print("  seg[%d] pos=%s rot=%.1f" % [i, seg.global_position, seg.rotation_degrees])


func _draw() -> void:
	if not debug_draw_curve or not _has_seeded_trail or _curve.get_point_count() < 2:
		return

	var baked := _curve.get_baked_points()
	if baked.size() < 2:
		return

	var local_pts := PackedVector2Array()
	local_pts.resize(baked.size())
	var inv := global_transform.affine_inverse()
	for i in range(baked.size()):
		local_pts[i] = inv * baked[i]

	draw_polyline(local_pts, Color.YELLOW, 2.0)


func turn_white()->void:
	for given_sprite : EnhancedAnimatedSprite2D in segment_sprites:
		given_sprite.set_new_base_color(Color.WHITE)
	head_sprite_visual.set_new_base_color(Color.WHITE)

func turn_red()->void:
	for given_sprite : EnhancedAnimatedSprite2D in segment_sprites:
		given_sprite.set_new_base_color(Color.RED)
	head_sprite_visual.set_new_base_color(Color.RED)
		
