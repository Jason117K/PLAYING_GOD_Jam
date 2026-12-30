class_name SpawnGlitch
extends Node

signal finished

@export var sprite: Sprite2D
@export var glitch_material: ShaderMaterial
@export_range(0.05, 3.0, 0.05, "or_greater", "suffix:s") var duration := 0.4
@export var autoplay := true

@onready var enemy : MechEnemy = get_parent()
var _original_material: Material
var _tween: Tween


func _ready() -> void:
	self.finished.connect(enemy.finish_spawn)
	sprite.show()
	if autoplay:
		play()


func play() -> void:
	stop()
	#AudioManager.create_2d_audio_at_location(sprite.global_position,
							#SoundEffect.SOUND_EFFECT_TYPE.ENEMY_SPAWN)
	_original_material = sprite.material
	sprite.material = glitch_material
	sprite.set_instance_shader_parameter(&"glitch_seed", randf() * 100.0)

	_tween = create_tween()
	_tween.tween_method(_set_intensity, 1.0, 0.0, duration)
	_tween.tween_callback(_finish)


func stop() -> void:
	if not is_playing():
		return
	_tween.kill()
	sprite.material = _original_material


func is_playing() -> bool:
	return _tween != null and _tween.is_valid()


func _finish() -> void:
	stop()
	finished.emit()
	sprite.hide()


func _set_intensity(value: float) -> void:
	sprite.set_instance_shader_parameter(&"intensity", value)
