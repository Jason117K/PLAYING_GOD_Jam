extends Node

signal enemies_spawn_requested(
		enemy_type_to_spawn: PackedScene,
		spawn_locations: Array[Vector2],
		num_enemies: int,
		awaken: bool
)

enum EnemyType {
	TELEPORT_SPYDER,
}

const TELEPORT_SPYDER_SCENE := preload(
		"res://_Entities/Enemies/_TeleportSpyder/Scenes/teleport_spyder.tscn")

var game_controller: GameController
var game_music_player: AudioStreamPlayer
var menu_music_player: AudioStreamPlayer

var player: CharacterBody2D
var player_health_bar: ProgressBar
var camera: PlayerCamera
var all_enemies := []
var spawn_manager: Node
var spawn_points_container: Node
var enemy_type_dict = { EnemyType.TELEPORT_SPYDER: TELEPORT_SPYDER_SCENE }
var debug := false


func register_player(new_player: CharacterBody2D) -> void:
	player = new_player
	player.set_health_bar(player_health_bar)
	player.health_comp.damaged.connect(StyleManager.reset_combo)
	StyleManager.start_run()


func register_enemy(new_enemy: CharacterBody2D) -> void:
	all_enemies.append(new_enemy)

	new_enemy.lock_on_requested.connect(player.lock_on_to_enemy)
	new_enemy.lock_on_broken.connect(player.disable_lock_on)
	new_enemy.player = player
	new_enemy.execution_started.connect(_execution_started)
	new_enemy.execution_finished.connect(_execution_finished)

	spawn_manager.add_enemy(new_enemy)


func register_camera(new_camera: PlayerCamera) -> void:
	camera = new_camera


func register_player_health_bar(new_health_bar: ProgressBar) -> void:
	player_health_bar = new_health_bar


func register_spawn_manager(new_spawn_manager: Node) -> void:
	spawn_manager = new_spawn_manager
	enemies_spawn_requested.connect(spawn_manager.spawn_given_enemies)


func register_spawn_points_container(new_spawn_points_container) -> void:
	spawn_points_container = new_spawn_points_container


func _execution_started() -> void:
	player.start_execution()


func _execution_finished() -> void:
	player.finish_execution()
