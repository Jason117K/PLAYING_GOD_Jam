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
@export var streak_count := 30
@export var streak_half_width := 14.0
@export var streak_speed := Vector2(400.0, 800.0)

@export_group("Ghosts")
@export var ghost_interval := 0.03
@export var ghost_fade := 0.2
@export_range(0.0, 1.0, 0.05) var ghost_alpha := 0.5

@export_group("Camera")
@export var camera_bump := 12.0
@export var zoom_punch := 0.03

@export_group("Stretch")
@export_range(1.0, 1.5, 0.05) var stretch := 1.25

@export_group("Slow motion")
@export_range(0.1, 1.0, 0.05) var slow_mo_scale := 0.8
@export var slow_mo_time := 0.3

var _ghost_timer := 0.0
var _slow_mo_id := 0
var _streak_texture: GradientTexture2D

@onready var _player: Node2D = get_parent()
@onready var camera := $"../Camera2D"

func _ready() -> void:
	_streak_texture = _make_streak_texture()


func _exit_tree() -> void:
	# Never leave the game slowed down if the player is freed mid-dash.
	if _slow_mo_id > 0:
		Engine.time_scale = 1.0


func start(dir: Vector2, power := 1.0) -> void:
	_ghost_timer = 0.0
	if use_streaks:
		_spawn_streaks(dir)
	if use_camera:
		#var camera := get_tree().get_first_node_in_group("game_camera") as GameCamera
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
	var p := CPUParticles2D.new()
	p.emitting = false
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = streak_count
	p.lifetime = 0.15
	p.local_coords = true  # The node stays still, so this is world space.
	p.texture = _streak_texture

	var additive := CanvasItemMaterial.new()
	additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	p.material = additive

	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(4.0, streak_half_width)
	p.direction = Vector2.RIGHT
	p.spread = 0.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = streak_speed.x
	p.initial_velocity_max = streak_speed.y
	p.damping_min = 2000.0
	p.damping_max = 3000.0
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.3
	p.color = Color(color, 0.5)

	var fade := Gradient.new()
	fade.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	p.color_ramp = fade

	_player.get_parent().add_child(p)
	p.z_index = _player.z_index
	p.global_position = _player.global_position + dir * 8.0
	p.global_rotation = dir.angle()
	p.emitting = true
	get_tree().create_timer(1.0).timeout.connect(p.queue_free)


func _spawn_ghost() -> void:
	# Flag 0 copies the sprites without their scripts, signals or groups.
	var ghost := visuals.duplicate(0) as Node2D
	var world := _player.get_parent()
	world.add_child(ghost)
	world.move_child(ghost, _player.get_index())  # Draw behind the player.
	ghost.z_index = _player.z_index
	ghost.global_transform = visuals.global_transform
	ghost.modulate = Color(color, ghost_alpha)

	var tween := ghost.create_tween()
	tween.tween_property(ghost, "modulate:a", 0.0, ghost_fade)
	tween.tween_callback(ghost.queue_free)


func _slow_mo() -> void:
	_slow_mo_id += 1
	var id := _slow_mo_id
	Engine.time_scale = slow_mo_scale
	# The last argument makes the timer ignore the slowed time scale.
	await get_tree().create_timer(slow_mo_time, true, false, true).timeout
	if id == _slow_mo_id:
		Engine.time_scale = 1.0


func _make_streak_texture() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.7, 1.0])
	gradient.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color(1, 1, 1, 0)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 48
	texture.height = 3
	return texture
