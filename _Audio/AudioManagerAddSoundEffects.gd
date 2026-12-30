@tool
extends EditorScript
## Once customized, automatically adds all SoundEffect resources found in the [member folder_path]
## that are not already in the [member audio_manager_path]'s sound_effects Array to that array, so
## they can be called via the AudioManager.

## The path to the audio manager scene.
var audio_manager_path: String = "res://_Audio/audio_manager.tscn"
## Loads the audio manage scene so the tool can modify it.
var audio_manage_scene: PackedScene = load(audio_manager_path)
## The path to your folder containing your SoundEffect resources.
var folder_path: String = "res://_Audio/SFX/"
## Get a list of all files in the [member folder_path].
var files: PackedStringArray = DirAccess.get_files_at(folder_path)
## Stores if the audio manager scene is updated, we only need to resave if updated.
var modified: bool


func _run() -> void:
	# unpack the audio manager scene
	var audio_manage_scene_instance: Node2D = audio_manage_scene.instantiate()

	# Loop through each file in the folder, load the resource, check if it's in the array or not,
	# and if not, add it.
	for file: String in files:
		# the full path to the resource
		var file_path: String = folder_path + "/" + file
		# set to the resource to load
		var resource: Resource = load(file_path)
		# Check if the resource is valid and not already in the array
		if (
				resource != null
				and not resource in audio_manage_scene_instance.sound_effects
				and resource is SoundEffect
		):
			modified = true
			# Add the resource to the AudioManager sound_effects array.
			audio_manage_scene_instance.sound_effects.append(resource)
	# Save the modified scene only if we've modified it.
	if modified == true:
		audio_manage_scene = PackedScene.new()
		audio_manage_scene.pack(audio_manage_scene_instance)
		ResourceSaver.save(audio_manage_scene, audio_manager_path)
		#print("AudioManager updated. If you have the scene open in the editor, "
				#+ "you may need to reload it to see the updates.")
	else:
		pass
		#print("AudioManager was not updated, no new SoundEffect resources found.")
