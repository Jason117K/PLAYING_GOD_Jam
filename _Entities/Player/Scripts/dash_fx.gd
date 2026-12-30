class_name DashFX
extends Node
## Add as a child of the Player. The dash state calls start() once and
## tick() every frame of the dash.

@export var visuals: DashVisuals

@export_group("Toggles")
@export var use_streaks := true
@export var use_ghosts := true
@export var use_camera := true
@export var use_stretch := true
@export var use_slow_mo := true

@export_group("Streaks")
@export var color := Color("4f7dff")
@export var streak_count: int = 16
@export var streak_half_width := 14.0
## Shortest and longest streak, in art pixels.
@export var streak_length := Vector2i(10, 24)
@export var streak_speed := Vector2(400.0, 800.0)

@export_group("Ghosts")
@export var ghost_interval := 0.03
@export var ghost_fade := 0.2
@export_range(0.0, 1.0, 0.05) var ghost_alpha := 0.5

@export_group("Camera")
@export var camera_bump := 12.0
## Leave at 0 for pixel art: a fractional zoom makes pixels uneven sizes.
@export var zoom_punch := 0.0

@export_group("Stretch")
@export_range(1.0, 1.5, 0.05) var stretch := 1.15

@export_group("Slow motion")
@export_range(0.1, 1.0, 0.05) var slow_mo_scale := 0.8
@export var slow_mo_time := 0.3

var _ghost_timer := 0.0
var _slow_mo_id: int = 0

@onready var _player: Node2D = get_parent()


func _exit_tree() -> void:
	# Never leave the game slowed down if the player is freed mid-dash.
	if _slow_mo_id > 0:
		Engine.time_scale = 1.0


func start(dir: Vector2, power := 1.0) -> void:
	_ghost_timer = 0.0
	if use_streaks:
		_spawn_streaks(dir)
	if use_camera:
		var camera := get_tree().get_first_node_in_group("game_camera") as PlayerCamera
		if camera:
			camera.bump(dir * camera_bump * power)
			camera.punch_zoom(zoom_punch * power)
	if use_slow_mo:
		_slow_mo()


func tick(dir: Vector2, delta: float) -> void:
	if use_stretch and visuals:
		visuals.set_stretch(dir, stretch)
	if use_ghosts and visuals:
		_ghost_timer -= delta
		if _ghost_timer <= 0.0:
			_ghost_timer = ghost_interval
			_spawn_ghost()


func _spawn_streaks(dir: Vector2) -> void:
	var side := dir.orthogonal()
	for i in streak_count:
		var streak := PixelStreak.new()
		streak.direction = dir
		streak.length = randi_range(streak_length.x, streak_length.y)
		streak.thickness = randi_range(1, 2)
		streak.colors = [color, color.darkened(0.4), color.darkened(0.7)]
		streak.lifetime = randf_range(0.12, 0.2)
		streak.velocity = dir * randf_range(streak_speed.x, streak_speed.y)
		streak.damping = 2500.0
		_player.get_parent().add_child(streak)
		streak.z_index = _player.z_index
		streak.place(
				_player.global_position
				+ dir * randf_range(4.0, 10.0)
				+ side * randf_range(-streak_half_width, streak_half_width))


func _spawn_ghost() -> void:
	# Flag 0 copies the sprites without their scripts, signals or groups.
	var ghost := visuals.duplicate(0) as Node2D
	var world := _player.get_parent()
	world.add_child(ghost)
	# Draw behind the player.
	world.move_child(ghost, _player.get_index())
	ghost.z_index = _player.z_index
	ghost.global_transform = visuals.global_transform
	ghost.modulate = Color(color, ghost_alpha)

	ghost.global_position = PixelFX.snap(ghost.global_position)

	# Fade in three clear steps.
	var tween := ghost.create_tween()
	for step in [0.66, 0.33]:
		tween.tween_interval(ghost_fade / 3.0)
		tween.tween_property(ghost, "modulate:a", ghost_alpha * step, 0.0)
	tween.tween_interval(ghost_fade / 3.0)
	tween.tween_callback(ghost.queue_free)


func _slow_mo() -> void:
	_slow_mo_id += 1
	var id := _slow_mo_id
	Engine.time_scale = slow_mo_scale
	# The last argument makes the timer ignore the slowed time scale.
	await get_tree().create_timer(slow_mo_time, true, false, true).timeout
	if id == _slow_mo_id:
		Engine.time_scale = 1.0
