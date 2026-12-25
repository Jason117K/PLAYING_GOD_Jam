class_name GameController extends Node




# Game World Root Nodes 
@onready var level_root: Node2D = $World/LevelRoot
@onready var entity_root: Node2D = $World/EntityRoot
@onready var effects_root: Node2D = $World/EffectsRoot

# UI Root Nodes
@onready var hud_root: Control = $HUDLayer/HudRoot
@onready var pause_root: Control = $PauseLayer/PauseRoot
@onready var transition_root: Control = $TransitionLayer/TransitionRoot
@onready var debug_root: Control = $DebugLayer/DebugRoot



@onready var game_music_player : AudioStreamPlayer = $Systems/GameMusicPlayer
@onready var menu_music_player : AudioStreamPlayer = $Systems/MenuMusicPlayer




const PLAYER_SCENE_UID : String = "uid://mt60u7ut4dm8"
const LEVEL_1_SCENE_UID : String = "uid://cvj08k303miwe"
const MAIN_MENU_SCENE_UID : String = "uid://ba7jwh8x4kowx"
const IN_GAME_HUD_SCENE_UID : String = "uid://ce1ti520l1do8"



var player : CharacterBody2D = null
var _current_level = null
var _current_hud_scene = null 

 



var current_scenes: Array = []
var previous_scenes: Array = []


var new_level_packed_scene : PackedScene 


func _ready() -> void:
	Global.game_controller = self
	Global.game_music_player = game_music_player
	Global.menu_music_player = menu_music_player
	_init_hud()

func _init_hud()->void:
	change_hud_scene(MAIN_MENU_SCENE_UID)
	_current_hud_scene.start_game.connect(start_level_1)
	
func start_level_1()->void:
	change_hud_scene(IN_GAME_HUD_SCENE_UID)
	_init_player()
	change_level_scene(LEVEL_1_SCENE_UID)
	
	
	
func _init_player()->void:
	var player_scene : PackedScene = ResourceLoader.load(PLAYER_SCENE_UID) as PackedScene
	
	if player_scene == null:
		push_error("Could not load the player scene : ", PLAYER_SCENE_UID)
		return 
		
	player = player_scene.instantiate()
	
	if player == null:
		push_error("Loaded Player Scene DNE : ", PLAYER_SCENE_UID)
		return 
		
	entity_root.add_child(player)


func change_level_scene(new_scene_uid: String, delete : bool = true, keep_running:bool = false) ->void:
	if _current_level != null:
		if delete:
			_current_level.queue_free()
		elif keep_running:
			_current_level.visible = false 
		else:
			level_root.remove_child(_current_level)
	
	var new_scene_packed = await load_level(new_scene_uid)
	_current_level = new_scene_packed.instantiate()
	await get_tree().process_frame
	level_root.add_child(_current_level)
	await get_tree().process_frame
	_place_player_at_level_spawn()


func load_level(level_scene : String)->PackedScene:
	#Call During Idle Time 
	_deferred_load_level.call_deferred(level_scene)
	await get_tree().process_frame
	return new_level_packed_scene
	
	
func _deferred_load_level(level_scene_uid : String)->void:
	new_level_packed_scene = ResourceLoader.load(level_scene_uid, "PackedScene") as PackedScene
	if new_level_packed_scene == null:
		push_error("Could Not Load Level As Packed Scene : ", level_scene_uid)
		return 



func _place_player_at_level_spawn()->void:
	player.global_position = _current_level.get_default_player_spawn()


func clear_level_scene()->void:
	if _current_level != null:
		_current_level.queue_free()
		_current_level = null
		
		
func _setup_level_camera()->void:
	pass


func change_hud_scene(new_hud_uid: String, delete : bool = true, keep_running:bool = false) ->void:
	if _current_hud_scene != null:
		if delete:
			_current_hud_scene.queue_free()
		elif keep_running:
			_current_hud_scene.visible = false 
		else:
			hud_root.remove_child(_current_hud_scene)
	var new_hud_packed_scene = ResourceLoader.load(
									new_hud_uid, "PackedScene") as PackedScene
	_current_hud_scene = new_hud_packed_scene.instantiate()
	hud_root.add_child(_current_hud_scene)

#TODO : Should Move to SpawnManager in Systems Maybe
func spawn_enemy(new_enemy,awaken)->void:
	#entity_root.add_child(new_enemy)
	entity_root.add_child.call_deferred(new_enemy)
	if awaken:
		new_enemy.awaken()

func quit_game()->void:
	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	get_tree().quit()	
