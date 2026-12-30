class_name StyleLine
extends Label

signal expired(line: StyleLine)

@export var lifetime := 2.5
@export var fade_duration := 0.3
@export var pop_scale := 1.35
@export var pop_duration := 0.2
@export var slide_duration := 0.12

var action: StyleManager.Action
var _count: int = 0
var _pop_tween: Tween
var _life_tween: Tween
var _slide_tween: Tween


func trigger() -> void:
	_count += 1
	text = StyleManager.get_label(action)
	if _count > 1:
		text += " x%d" % _count
	_pop()
	_restart_lifetime()


func snap_to(target_y: float) -> void:
	_kill(_slide_tween)
	position.y = target_y


func slide_to(target_y: float) -> void:
	_kill(_slide_tween)
	_slide_tween = create_tween()
	(
			_slide_tween.tween_property(self, "position:y", target_y, slide_duration)
			.set_trans(Tween.TRANS_QUAD)
			.set_ease(Tween.EASE_OUT)
	)


func _pop() -> void:
	_kill(_pop_tween)
	pivot_offset = Vector2(size.x, size.y / 2.0)
	scale = Vector2.ONE * pop_scale
	_pop_tween = create_tween()
	(
			_pop_tween.tween_property(self, "scale", Vector2.ONE, pop_duration)
			.set_trans(Tween.TRANS_QUAD)
			.set_ease(Tween.EASE_OUT)
	)


func _restart_lifetime() -> void:
	_kill(_life_tween)
	modulate.a = 1.0
	_life_tween = create_tween()
	_life_tween.tween_interval(lifetime)
	_life_tween.tween_property(self, "modulate:a", 0.0, fade_duration)
	_life_tween.tween_callback(expired.emit.bind(self))


func _kill(tween: Tween) -> void:
	if tween:
		tween.kill()
