class_name InputBuffer
extends RefCounted
## Remembers a press for a short window so an input is not dropped when it
## arrives slightly before the action can accept it (DESIGN 12b Tier A.1).

var _window: float
var _pressed_at: Dictionary = {}

func _init(window: float = GameConstants.INPUT_BUFFER_WINDOW) -> void:
	_window = window

func press(action: String) -> void:
	_pressed_at[action] = Time.get_ticks_msec()

func has(action: String) -> bool:
	return not _is_expired(action)

func consume(action: String) -> bool:
	if not has(action):
		return false
	_pressed_at.erase(action)
	return true

func clear(action: String) -> void:
	_pressed_at.erase(action)

func _is_expired(action: String) -> bool:
	if not _pressed_at.has(action):
		return true
	var elapsed := float(Time.get_ticks_msec() - int(_pressed_at[action])) / 1000.0
	if elapsed > _window:
		_pressed_at.erase(action)
		return true
	return false
