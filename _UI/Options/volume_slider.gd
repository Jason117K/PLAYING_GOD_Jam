extends HSlider

@export var bus_name: String

var _dragging := false


func _ready() -> void:
	set_value_no_signal(AudioSettings.volume(bus_name) * 100.0)
	value_changed.connect(_on_value_changed)
	drag_started.connect(func() -> void: _dragging = true)
	drag_ended.connect(_on_drag_ended)


func _on_value_changed(new_value: float) -> void:
	AudioSettings.apply(bus_name, new_value / 100.0)
	if not _dragging:
		AudioSettings.save(bus_name, new_value / 100.0)


func _on_drag_ended(was_changed: bool) -> void:
	_dragging = false
	if was_changed:
		AudioSettings.save(bus_name, value / 100.0)
