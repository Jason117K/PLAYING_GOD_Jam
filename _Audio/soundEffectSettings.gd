class_name SoundEffect
extends Resource
## Sound effect resource, used to configure unique sound effects for use with the AudioManager.
## Passed to [method AudioManager.create_2d_audio_at_location()] and
## [method AudioManager.create_audio()] to play sound effects.

## Stores the different types of sounds effects available to be played to distinguish them from
## another. Each new SoundEffect resource created should add to this enum, to allow them to be
## easily instantiated via [method AudioManager.create_2d_audio_at_location()] and
## [method AudioManager.create_audio()].
enum SoundEffectType {
}

## Maximum number of this SoundEffect to play simultaneously before culled.
@export_range(0, 40) var limit: int = 5
## The unique sound effect in the [enum SoundEffectType] to associate with this effect. Each
## SoundEffect resource should have it's own unique [enum SoundEffectType] setting.
@export var type: SoundEffectType
## The [AudioStreamMP3] audio resource to play.
@export var sound_effect: AudioStream
## The volume of the [member sound_effect].
@export_range(-40, 20) var volume: float = 0
## The pitch scale of the [member sound_effect].
@export_range(0.0, 5.0, 0.01) var pitch_scale := 1.0
## The pitch randomness setting of the [member sound_effect].
@export_range(0.0, 1.0, 0.01) var pitch_randomness := 0.0

## The instances of this [AudioStreamMP3] currently playing.
var _audio_count: int = 0


## Takes [param amount] to change the [member _audio_count].
func change_audio_count(amount: int) -> void:
	_audio_count = max(0, _audio_count + amount)


## Checkes whether the audio limit is reached. Returns true if the [member _audio_count] is less
## than the [member limit].
func has_open_limit() -> bool:
	return _audio_count < limit


## Connected to the [member sound_effect]'s finished signal to decrement the [member _audio_count].
func on_audio_finished() -> void:
	#print("AADUIO  GYHBKLO<*IKM( )")
	change_audio_count(-1)
