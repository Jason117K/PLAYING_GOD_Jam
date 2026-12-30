extends ProgressBar

@onready var _label: Label = $HealthLabel


func _ready() -> void:
	Global.register_player_health_bar(self)
	value_changed.connect(_update_label)
	_update_label(value)


func _update_label(new_value: float) -> void:
	_label.text = str(int(new_value))
