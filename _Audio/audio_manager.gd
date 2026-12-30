extends Node2D
## Audio manager node. Inteded to be globally loaded as a 2D Scene. Handles
## [method create_2d_audio_at_location()] and [method create_audio()] to handle the playback
## and culling of simultaneous sound effects.
##
## To properly use, define [enum SoundEffect.SoundEffectType] for each unique sound effect,
## create a Node2D scene for this AudioManager script add those SoundEffect resources to this
## globally loaded script's [member sound_effects], and setup your individual SoundEffect
## resources. Then, use [method create_2d_audio_at_location()] and [method create_audio()] to play
## those sound effects either at a specific location or globally.
##
## See https://github.com/Aarimous/AudioManager for more information.
##
## @tutorial: https://www.youtube.com/watch?v=Egf2jgET3nQ

## Stores all possible SoundEffects that can be played.
@export var sound_effects: Array[SoundEffect]

## Loads all registered SoundEffects on ready as a reference.
var _sound_effect_dict: Dictionary = {}
var _new_looping_audio_player: AudioStreamPlayer


func _ready() -> void:
	#print("SFX IS", sound_effects)
	for sound_effect: SoundEffect in sound_effects:
		#print("Should Add ", sound_effect)
		_sound_effect_dict[sound_effect.type] = sound_effect
	#print("SFX IS NOW ", sound_effects)
	_new_looping_audio_player = AudioStreamPlayer.new()
	add_child(_new_looping_audio_player)


## Creates a sound effect at a specific location if the limit has not been reached. Pass
## [param location] for the global position of the audio effect, and [param type] for the
## SoundEffect to be queued.
func create_2d_audio_at_location(location: Vector2, type: SoundEffect.SoundEffectType) -> void:
	if _sound_effect_dict.has(type):
		var sound_effect: SoundEffect = _sound_effect_dict[type]
		#print("AA Sound Effectr is ", sound_effect)
		if sound_effect.has_open_limit():
			sound_effect.change_audio_count(1)
			var new_2d_audio := AudioStreamPlayer2D.new()
			add_child(new_2d_audio)
			#print("AA Creating Audio, Child is ", new_2d_audio,
					#" parent is ", new_2d_audio.get_parent())
			new_2d_audio.bus = "sfx"
			new_2d_audio.position = location
			new_2d_audio.stream = sound_effect.sound_effect
			#print("AASound Effect.sound effect is ", sound_effect.sound_effect)
			new_2d_audio.volume_db = sound_effect.volume
			new_2d_audio.pitch_scale = sound_effect.pitch_scale
			#new_2d_audio.pitch_scale += Global.rng.randf_range(
					#-sound_effect.pitch_randomness, sound_effect.pitch_randomness)
			new_2d_audio.finished.connect(sound_effect.on_audio_finished)
			new_2d_audio.finished.connect(new_2d_audio.queue_free)
			new_2d_audio.play()
	else:
		push_error("Audio Manager failed to find setting for type ", type)


func create_return_2d_audio_at_location(
		location: Vector2, type: SoundEffect.SoundEffectType
) -> AudioStreamPlayer2D:
	if _sound_effect_dict.has(type):
		var sound_effect: SoundEffect = _sound_effect_dict[type]
		if sound_effect.has_open_limit():
			sound_effect.change_audio_count(1)
			var new_2d_audio := AudioStreamPlayer2D.new()
			add_child(new_2d_audio)
			new_2d_audio.bus = "sfx"
			new_2d_audio.position = location
			new_2d_audio.stream = sound_effect.sound_effect
			new_2d_audio.volume_db = sound_effect.volume
			new_2d_audio.pitch_scale = sound_effect.pitch_scale
			#new_2d_audio.pitch_scale += Global.rng.randf_range(
					#-sound_effect.pitch_randomness, sound_effect.pitch_randomness)
			new_2d_audio.finished.connect(sound_effect.on_audio_finished)
			#new_2d_audio.finished.connect(new_2d_audio.queue_free)
			new_2d_audio.play()
			return new_2d_audio
		return null
	else:
		push_error("Audio Manager failed to find setting for type ", type)
		return null


func get_audio_length(type: SoundEffect.SoundEffectType) -> float:
	if _sound_effect_dict.has(type):
		var sound_effect: SoundEffect = _sound_effect_dict[type]
		var sfx_length: float = sound_effect.sound_effect.get_length()
		return sfx_length
	return 1


## Creates a sound effect if the limit has not been reached. Pass [param type] for the SoundEffect
## to be queued.
func create_audio(type: SoundEffect.SoundEffectType):
	if _sound_effect_dict.has(type):
		var sound_effect: SoundEffect = _sound_effect_dict[type]
		if sound_effect.has_open_limit():
			sound_effect.change_audio_count(1)
			var new_audio := AudioStreamPlayer.new()
			add_child(new_audio)
			new_audio.bus = "sfx"
			new_audio.stream = sound_effect.sound_effect
			new_audio.volume_db = sound_effect.volume

			new_audio.pitch_scale = sound_effect.pitch_scale
			#new_audio.pitch_scale += Global.rng.randf_range(
					#-sound_effect.pitch_randomness, sound_effect.pitch_randomness)
			new_audio.finished.connect(sound_effect.on_audio_finished)
			new_audio.finished.connect(new_audio.queue_free)
			new_audio.play()
			return new_audio
	else:
		push_error("Audio Manager failed to find setting for type ", type)


func set_looping_audio(type: SoundEffect.SoundEffectType):
	if _sound_effect_dict.has(type):
		var sound_effect: SoundEffect = _sound_effect_dict[type]
		if sound_effect.has_open_limit():
			sound_effect.change_audio_count(1)
			#_new_looping_audio_player
			_new_looping_audio_player.bus = "music"
			_new_looping_audio_player.stream = sound_effect.sound_effect
			_new_looping_audio_player.volume_db = sound_effect.volume
			_new_looping_audio_player.pitch_scale = sound_effect.pitch_scale
			_new_looping_audio_player.play()
			return _new_looping_audio_player
	else:
		push_error("Audio Manager failed to find setting for type ", type)
