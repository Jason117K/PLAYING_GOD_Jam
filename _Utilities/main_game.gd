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
const CREDITS_SCENE_UID : String = "uid://yukjg2wbjqs0"
const CONTROLS_SCENE_UID : String = "uid://bhg423g1q718d"
const OPTIONS_SCENE_UID : String = "uid://b2jp425hjyeqf"
const DEATH_SCENE_UID : String = "uid://y5lvjtq56ga0"
const WIN_SCENE_UID : String = "uid://dr3q1qlixrp6c"


const IN_GAME_HUD_SCENE_UID : String = "uid://ce1ti520l1do8"

#var level_1_scene := preload(LEVEL_1_SCENE_UID)
var level_1_scene_path = ResourceLoader.get_resource_uid("res://_Stages/level_1.tscn")
#var all_level_scenes := [level_1_scene]

var level_uid_dict : Dictionary = {}

var player : CharacterBody2D = null
var _current_level = null
var _current_hud_scene = null 

 



var current_scenes: Array = []
var previous_scenes: Array = []


var new_level_packed_scene : PackedScene 

var debug := false

func _ready() -> void:
	AudioSettings.apply_saved()
	Global.game_controller = self
	Global.game_music_player = game_music_player
	Global.menu_music_player = menu_music_player
	pause_root.return_to_main_menu.connect(return_to_main_menu)
	_init_hud()

func _init_hud()->void:
	change_hud_scene(MAIN_MENU_SCENE_UID)
	_current_hud_scene.start_game.connect(start_level_1)
	_current_hud_scene.quit.connect(quit_game)
	_current_hud_scene.credits.connect(go_to_credits)
	_current_hud_scene.options.connect(go_to_options)
	_current_hud_scene.go_to_controls.connect(go_to_controls)
	
func start_level_1()->void:
	change_hud_scene(IN_GAME_HUD_SCENE_UID)
	#_init_player()
	change_level_scene(LEVEL_1_SCENE_UID)
	_init_player()
	
	
func _init_player()->void:
	var player_scene : PackedScene = ResourceLoader.load(PLAYER_SCENE_UID) as PackedScene
	
	if player_scene == null:
		push_error("Could not load the player scene : ", PLAYER_SCENE_UID)
		return 
		
	player = player_scene.instantiate()
	
	if player == null:
		push_error("Loaded Player Scene DNE : ", PLAYER_SCENE_UID)
		return 
	player.pause_game.connect(pause_game)
	entity_root.add_child(player)
	player.player_died.connect(player_died)
	player.player_won.connect(player_won)

func pause_game()->void:
	pause_root.show()
	get_tree().paused = true 
	

func change_level_scene(new_scene_uid: String, delete : bool = true, keep_running:bool = false) ->void:
	if _current_level != null:
		if delete:
			_current_level.queue_free()
		elif keep_running:
			_current_level.visible = false 
		else:
			level_root.remove_child(_current_level)
	
	#for level in all_level_scenes:
	#	if new_scene_uid == 
	
	var new_scene_packed = await load_level(new_scene_uid)
	_current_level = new_scene_packed.instantiate()
	#await get_tree().process_frame
	level_root.add_child(_current_level)
	#await get_tree().process_frame
	_place_player_at_level_spawn()
	
	menu_music_player.stop()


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
		print("Clear LEVEL SCENE")
		_current_level.queue_free()
		_current_level = null
	if entity_root.get_children().size() > 0:
		for child_entity in entity_root.get_children():
			child_entity.queue_free()
		
		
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
	
	if _current_hud_scene.has_signal("return_to_main_menu"):
		if debug:
			print("Connect signal for ", _current_hud_scene)
		_current_hud_scene.return_to_main_menu.connect(return_to_main_menu)

func return_to_main_menu()->void:
	_init_hud()
	clear_level_scene()

func go_to_credits()->void:
	change_hud_scene(CREDITS_SCENE_UID)
	
func go_to_options()->void:
	change_hud_scene(OPTIONS_SCENE_UID)
	
func go_to_controls()->void:
	change_hud_scene(CONTROLS_SCENE_UID)

#TODO : Should Move to SpawnManager in Systems Maybe
func spawn_enemy(new_enemy,awaken)->void:
	#entity_root.add_child(new_enemy)
	entity_root.add_child.call_deferred(new_enemy)
	if awaken:
		new_enemy.awaken()

func player_died()->void:
	clear_level_scene()
	change_hud_scene(DEATH_SCENE_UID)
	
func player_won()->void:
	clear_level_scene()
	change_hud_scene(WIN_SCENE_UID)
	

func quit_game()->void:
	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	get_tree().quit()	
