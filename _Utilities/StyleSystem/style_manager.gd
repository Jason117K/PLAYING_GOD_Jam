extends Node

signal action_performed(action: Action)
signal combo_changed(combo: int)

enum Action {
	PROJECTILE_HIT,
	MELEE_HIT,
	EXECUTION,
	PARRY,
	PARRIED_HIT,
	EXPLOSION_DISRUPTED,
}

const ACTIONS := {
	Action.PROJECTILE_HIT: { "label": "HIT", "points": 10 },
	Action.MELEE_HIT: { "label": "MELEE", "points": 50 },
	Action.EXECUTION: { "label": "EXECUTION", "points": 200 },
	Action.PARRY: { "label": "PARRY", "points": 100 },
	Action.PARRIED_HIT: { "label": "RETURN TO SENDER", "points": 150 },
	Action.EXPLOSION_DISRUPTED: { "label": "DISRUPT", "points": 150 },
}

var score: int = 0
var combo: int = 0


func start_run() -> void:
	score = 0
	reset_combo()


func register(action: Action) -> void:
	score += ACTIONS[action].points
	_set_combo(combo + 1)
	action_performed.emit(action)


func reset_combo() -> void:
	_set_combo(0)


func get_label(action: Action) -> String:
	return ACTIONS[action].label


func _set_combo(new_combo: int) -> void:
	combo = new_combo
	combo_changed.emit(combo)
