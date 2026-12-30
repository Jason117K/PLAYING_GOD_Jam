extends Control

@export var line_scene: PackedScene
@export var max_lines: int = 4
@export var line_height := 24.0

var _lines: Array[StyleLine] = []

@onready var _combo_label: Label = $ComboLabel


func _ready() -> void:
	StyleManager.action_performed.connect(_on_action_performed)
	StyleManager.combo_changed.connect(_on_combo_changed)


func _on_action_performed(action: StyleManager.Action) -> void:
	var line: StyleLine = _take_line(action)
	_lines.append(line)
	if _lines.size() > max_lines:
		_lines.pop_front().queue_free()
	line.trigger()
	_layout_lines()


func _on_combo_changed(combo: int) -> void:
	_combo_label.visible = combo > 0
	_combo_label.text = "COMBO %d" % combo


func _take_line(action: StyleManager.Action) -> StyleLine:
	for line in _lines:
		if line.action == action:
			_lines.erase(line)
			return line
	return _create_line(action)


func _create_line(action: StyleManager.Action) -> StyleLine:
	var line: StyleLine = line_scene.instantiate()
	line.action = action
	line.expired.connect(_remove_line)
	add_child(line)
	line.size.x = size.x
	return line


func _remove_line(line: StyleLine) -> void:
	_lines.erase(line)
	line.queue_free()


func _layout_lines() -> void:
	var first_slot: int = max_lines - _lines.size()
	for i in _lines.size() - 1:
		_lines[i].slide_to((first_slot + i) * line_height)
	_lines.back().snap_to((max_lines - 1) * line_height)
