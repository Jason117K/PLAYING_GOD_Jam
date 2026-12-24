extends Line2D

## Main trail color. The core is derived from this automatically.
@export var trail_color := Color(1.0, 0.15, 0.08):
	set(value):
		trail_color = value
		_rebuild_gradients()

## How far the core is pushed toward white (0 = same as trail, 1 = pure white).
@export_range(0.0, 1.0) var core_whiteness := 0.75:
	set(value):
		core_whiteness = value
		_rebuild_gradients()

## Core width as a fraction of the trail width. 0 disables the core.
@export_range(0.0, 1.0) var core_width_ratio := 0.4

## How long each point lives, in seconds. This sets the trail length.
@export var lifetime := 0.15

## Minimum distance in pixels before a new point is added.
@export var min_distance := 4.0

## Additive blending, for the glow look.
@export var additive := true

var _target: Node2D
var _core: Line2D
var _times: Array[float] = []
var _time := 0.0
var _dying := false


func _ready() -> void:
	_target = get_parent()
	top_level = true
	global_transform = Transform2D.IDENTITY
	clear_points()

	joint_mode = LINE_JOINT_ROUND
	end_cap_mode = LINE_CAP_ROUND   # the head end, under the orb

	# Taper: 0 width at the tail (offset 0), full width at the head (offset 1).
	# If you've assigned a curve in the Inspector, that one is kept.
	if width_curve == null:
		var curve := Curve.new()
		curve.add_point(Vector2(0.0, 0.0))
		curve.add_point(Vector2(1.0, 1.0))
		width_curve = curve

	if additive:
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		material = mat

	if core_width_ratio > 0.0:
		_core = Line2D.new()
		_core.width = width * core_width_ratio
		_core.width_curve = width_curve
		_core.joint_mode = joint_mode
		_core.end_cap_mode = end_cap_mode
		_core.use_parent_material = true
		add_child(_core)   # drawn on top of the outer trail

	_rebuild_gradients()
	antialiased = false
	if _core:
		_core.antialiased = false
	var root := get_tree().get_first_node_in_group("trail_root")
	if root:
		reparent.call_deferred(root, false)

func _process(delta: float) -> void:
	if not _dying and not is_instance_valid(_target):
		_dying = true   # projectile was freed without calling detach()
	_time += delta

	# Remove points older than `lifetime`
	while not _times.is_empty() and _time - _times[0] > lifetime:
		_times.pop_front()
		remove_point(0)

	if _dying:
		if get_point_count() == 0:
			queue_free()
	else:
		var pos := _target.global_position
		var n := get_point_count()
		if n < 2 or pos.distance_to(get_point_position(n - 2)) >= min_distance:
			add_point(pos)
			_times.append(_time)
		else:
			# Not far enough for a new point: slide the head along with the orb
			set_point_position(n - 1, pos)
			_times[n - 1] = _time

	if _core:
		_core.points = points


func detach() -> void:
	if _dying:
		return
	_dying = true
	if get_parent() == _target:   # only reparent if we're still on the projectile
		reparent(_target.get_parent())

func _rebuild_gradients() -> void:
	if not is_inside_tree():
		return   # still loading; _ready() will call this again
	gradient = _fade(trail_color)
	if _core:
		_core.gradient = _fade(trail_color.lerp(Color.WHITE, core_whiteness))


func _fade(c: Color) -> Gradient:
	var g := Gradient.new()
	g.set_color(0, Color(c, 0.0))   # tail: transparent
	g.set_color(1, c)               # head: full color
	return g
