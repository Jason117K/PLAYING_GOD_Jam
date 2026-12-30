@tool
extends EditorScript
## Once customized, automatically adds all SoundEffect resources found in the [member _folder_path]
## that are not already in the [member _audio_manager_path]'s sound_effects Array to that array, so
## they can be called via the AudioManager.

## The path to the audio manager scene.
var _audio_manager_path := "res://_Audio/audio_manager.tscn"
## Loads the audio manage scene so the tool can modify it.
var _audio_manage_scene: PackedScene = load(_audio_manager_path)
## The path to your folder containing your SoundEffect resources.
var _folder_path := "res://_Audio/SFX/"
## Get a list of all files in the [member _folder_path].
var _files: PackedStringArray = DirAccess.get_files_at(_folder_path)
## Stores if the audio manager scene is updated, we only need to resave if updated.
var _modified: bool


func _run() -> void:
	# unpack the audio manager scene
	var audio_manage_scene_instance: Node2D = _audio_manage_scene.instantiate()

	# Loop through each file in the folder, load the resource, check if it's in the array or not,
	# and if not, add it.
	for file: String in _files:
		# the full path to the resource
		var file_path: String = _folder_path + "/" + file
		# set to the resource to load
		var resource: Resource = load(file_path)
		# Check if the resource is valid and not already in the array
		if (
				resource != null
				and not resource in audio_manage_scene_instance.sound_effects
				and resource is SoundEffect
		):
			_modified = true
			# Add the resource to the AudioManager sound_effects array.
			audio_manage_scene_instance.sound_effects.append(resource)
	# Save the modified scene only if we've modified it.
	if _modified == true:
		_audio_manage_scene = PackedScene.new()
		_audio_manage_scene.pack(audio_manage_scene_instance)
		ResourceSaver.save(_audio_manage_scene, _audio_manager_path)
		#print("AudioManager updated. If you have the scene open in the editor, "
				#+ "you may need to reload it to see the updates.")
	else:
		pass
		#print("AudioManager was not updated, no new SoundEffect resources found.")
