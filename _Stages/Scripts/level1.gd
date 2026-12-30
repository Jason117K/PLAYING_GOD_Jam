class_name Level
extends Node2D

@export var debug := false

@onready var _intro_music: AudioStream #= preload("res://_Audio/Music/godflesh_ascent_intro.ogg")
@onready var _loop_music: AudioStream #= preload("res://_Audio/Music/godflesh_ascent_loop.ogg")
@onready var _outro_music: AudioStream #= preload("res://_Audio/Music/godflesh_ascent_outro.ogg")

@onready var _player_spawn_point: Marker2D = $PlayerSpawnPoint
@onready var _border := $Border


func _ready() -> void:
	if debug:
		print("Spawn Initial Enemies")
	#Global.spawn_manager.initial_spawn()

	Global.menu_music_player.stop()

	Global.game_music_player.finished.connect(_play_looping_music)
	Global.game_music_player.stream = _intro_music
	Global.game_music_player.play()


func get_default_player_spawn() -> Vector2:
	return _player_spawn_point.global_position


func flash_on_kill(flash_color: Color = _border.default_flash_color) -> void:
	_border.flash_border(flash_color, 15, 0.5)


func _play_looping_music() -> void:
	Global.game_music_player.stream = _loop_music
	Global.game_music_player.play()


func _on_inital_spawn_timer_timeout() -> void:
	Global.spawn_manager.initial_spawn()
