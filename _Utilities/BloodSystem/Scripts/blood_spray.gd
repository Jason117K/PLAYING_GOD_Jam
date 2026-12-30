class_name BloodSpray
extends Node2D

signal droplet_landed(landing_point: Vector2)


class Droplet:
	var landing_offset: Vector2
	var flight_time: float
	var size: Vector2


var _profile: BloodProfile
var _droplets: Array[Droplet]
var _elapsed := 0.0


func burst(direction: Vector2, profile: BloodProfile) -> void:
	_profile = profile
	for i in profile.droplet_count:
		_droplets.append(_create_droplet(direction))


func _process(delta: float) -> void:
	_elapsed += delta
	for droplet in _droplets:
		if _elapsed >= droplet.flight_time:
			droplet_landed.emit(to_global(droplet.landing_offset))
	_droplets = _droplets.filter(_is_airborne)
	queue_redraw()
	if _droplets.is_empty():
		queue_free()


func _draw() -> void:
	for droplet in _droplets:
		var progress := ease(_elapsed / droplet.flight_time, 0.4)
		var offset := (droplet.landing_offset * progress).round()
		draw_rect(Rect2(offset, droplet.size), _profile.airborne_color)


func _create_droplet(direction: Vector2) -> Droplet:
	var distance := randf_range(_profile.min_distance, _profile.max_distance)
	var travel := direction.rotated(randfn(0.0, _profile.spread)) * distance
	var droplet := Droplet.new()
	droplet.landing_offset = _stop_at_wall(travel)
	droplet.flight_time = droplet.landing_offset.length() / _profile.speed
	droplet.size = Vector2.ONE * randi_range(1, _profile.max_droplet_size)
	return droplet


func _stop_at_wall(travel: Vector2) -> Vector2:
	var query := PhysicsRayQueryParameters2D.create(
			global_position, global_position + travel, _profile.wall_mask
	)
	var hit: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
	return hit.position - global_position if hit else travel


func _is_airborne(droplet: Droplet) -> bool:
	return _elapsed < droplet.flight_time
