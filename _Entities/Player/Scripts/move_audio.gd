extends AudioStreamPlayer2D

#@onready var jetpack_sfx: AudioStreamPlayer = self

const SFX_VOLUME_DB := 0.0
const SFX_SILENT_DB := -40.0

var _jetpack_on := false
var _sfx_tween: Tween


func _physics_process(_delta: float) -> void:
	#set_jetpack_sound(Input.is_action_pressed("jetpack"))
	pass


func set_jetpack_sound(on: bool) -> void:
	if on == _jetpack_on:
		# only react when the state changes
		return
	_jetpack_on = on

	if _sfx_tween:
		_sfx_tween.kill()
	_sfx_tween = create_tween()

	if on:
		if not self.playing:
			self.volume_db = SFX_SILENT_DB
			# random start point, so short bursts don't all sound the same
			self.play(randf() * self.stream.get_length())
		_sfx_tween.tween_property(self, "volume_db", SFX_VOLUME_DB, 0.06)
	else:
		_sfx_tween.tween_property(self, "volume_db", SFX_SILENT_DB, 0.2)
		_sfx_tween.tween_callback(self.stop)
