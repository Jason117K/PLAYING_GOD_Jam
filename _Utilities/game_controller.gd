class_name GameController
extends Node

const PLAYER_SCENE_UID := "uid://mt60u7ut4dm8"
const LEVEL_1_SCENE_UID := "uid://cvj08k303miwe"
const MAIN_MENU_SCENE_UID := "uid://ba7jwh8x4kowx"
const CREDITS_SCENE_UID := "uid://yukjg2wbjqs0"
const CONTROLS_SCENE_UID := "uid://bhg423g1q718d"
const OPTIONS_SCENE_UID := "uid://b2jp425hjyeqf"
const DEATH_SCENE_UID := "uid://y5lvjtq56ga0"
const WIN_SCENE_UID := "uid://dr3q1qlixrp6c"

const IN_GAME_HUD_SCENE_UID := "uid://ce1ti520l1do8"

var debug := false

#var level_1_scene := preload(LEVEL_1_SCENE_UID)
var _level_1_scene_path = ResourceLoader.get_resource_uid("res://_Stages/level1.tscn")
#var all_level_scenes := [level_1_scene]

var _level_uid_dict: Dictionary = {}

var _player: CharacterBody2D = null
var _current_scenes: Array = []
var _previous_scenes: Array = []

var _new_level_packed_scene: PackedScene
var _current_level = null
var _current_hud_scene = null

@onready var entity_root: Node2D = $World/EntityRoot

# Game World Root Nodes
@onready var _level_root: Node2D = $World/LevelRoot
@onready var _effects_root: Node2D = $World/EffectsRoot

# UI Root Nodes
@onready var _hud_root: Control = $HUDLayer/HudRoot
@onready var _pause_root: Control = $PauseLayer/PauseRoot
@onready var _transition_root: Control = $TransitionLayer/TransitionRoot
@onready var _debug_root: Control = $DebugLayer/DebugRoot

@onready var _game_music_player: AudioStreamPlayer = $Systems/GameMusicPlayer
@onready var _menu_music_player: AudioStreamPlayer = $Systems/MenuMusicPlayer


func _ready() -> void:
	AudioSettings.apply_saved()
	Global.game_controller = self
	Global.game_music_player = _game_music_player
	Global.menu_music_player = _menu_music_player
	_pause_root.main_menu_requested.connect(return_to_main_menu)
	_init_hud()


func start_level_1() -> void:
	_change_hud_scene(IN_GAME_HUD_SCENE_UID)
	#_init_player()
	_change_level_scene(LEVEL_1_SCENE_UID)
	_init_player()


func return_to_main_menu() -> void:
	_init_hud()
	_clear_level_scene()


# TODO : Should Move to SpawnManager in Systems Maybe
func spawn_enemy(new_enemy, awaken) -> void:
	#entity_root.add_child(new_enemy)
	entity_root.add_child.call_deferred(new_enemy)
	if awaken:
		new_enemy.awaken()


func _pause_game() -> void:
	_pause_root.show()
	get_tree().paused = true


func _change_level_scene(
		new_scene_uid: String, delete := true, keep_running := false
) -> void:
	if _current_level != null:
		if delete:
			_current_level.queue_free()
		elif keep_running:
			_current_level.visible = false
		else:
			_level_root.remove_child(_current_level)

	#for level in all_level_scenes:
	#	if new_scene_uid ==

	var new_scene_packed = await _load_level(new_scene_uid)
	_current_level = new_scene_packed.instantiate()
	#await get_tree().process_frame
	_level_root.add_child(_current_level)
	#await get_tree().process_frame
	_place_player_at_level_spawn()

	_menu_music_player.stop()


func _load_level(level_scene: String) -> PackedScene:
	# Call During Idle Time
	_deferred_load_level.call_deferred(level_scene)
	await get_tree().process_frame
	return _new_level_packed_scene


func _clear_level_scene() -> void:
	if _current_level != null:
		print("Clear LEVEL SCENE")
		_current_level.queue_free()
		_current_level = null
	if entity_root.get_children().size() > 0:
		for child_entity in entity_root.get_children():
			child_entity.queue_free()


func _change_hud_scene(
		new_hud_uid: String, delete := true, keep_running := false
) -> void:
	if _current_hud_scene != null:
		if delete:
			_current_hud_scene.queue_free()
		elif keep_running:
			_current_hud_scene.visible = false
		else:
			_hud_root.remove_child(_current_hud_scene)
	var new_hud_packed_scene = ResourceLoader.load(
			new_hud_uid, "PackedScene") as PackedScene
	_current_hud_scene = new_hud_packed_scene.instantiate()
	_hud_root.add_child(_current_hud_scene)

	if _current_hud_scene.has_signal("main_menu_requested"):
		if debug:
			print("Connect signal for ", _current_hud_scene)
		_current_hud_scene.main_menu_requested.connect(return_to_main_menu)


func _go_to_credits() -> void:
	_change_hud_scene(CREDITS_SCENE_UID)


func _go_to_options() -> void:
	_change_hud_scene(OPTIONS_SCENE_UID)


func _go_to_controls() -> void:
	_change_hud_scene(CONTROLS_SCENE_UID)


func _player_died() -> void:
	_clear_level_scene()
	_change_hud_scene(DEATH_SCENE_UID)


func _player_won() -> void:
	_clear_level_scene()
	_change_hud_scene(WIN_SCENE_UID)


func _quit_game() -> void:
	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	get_tree().quit()


func _init_hud() -> void:
	_change_hud_scene(MAIN_MENU_SCENE_UID)
	_current_hud_scene.game_start_requested.connect(start_level_1)
	_current_hud_scene.quit_requested.connect(_quit_game)
	_current_hud_scene.credits_requested.connect(_go_to_credits)
	_current_hud_scene.options_requested.connect(_go_to_options)
	_current_hud_scene.controls_requested.connect(_go_to_controls)


func _init_player() -> void:
	var player_scene := ResourceLoader.load(PLAYER_SCENE_UID) as PackedScene

	if player_scene == null:
		push_error("Could not load the player scene : ", PLAYER_SCENE_UID)
		return

	_player = player_scene.instantiate()

	if _player == null:
		push_error("Loaded Player Scene DNE : ", PLAYER_SCENE_UID)
		return
	_player.pause_requested.connect(_pause_game)
	entity_root.add_child(_player)
	_player.player_died.connect(_player_died)
	_player.player_won.connect(_player_won)


func _deferred_load_level(level_scene_uid: String) -> void:
	_new_level_packed_scene = ResourceLoader.load(level_scene_uid, "PackedScene") as PackedScene
	if _new_level_packed_scene == null:
		push_error("Could Not Load Level As Packed Scene : ", level_scene_uid)
		return


func _place_player_at_level_spawn() -> void:
	_player.global_position = _current_level.get_default_player_spawn()


func _setup_level_camera() -> void:
	pass
