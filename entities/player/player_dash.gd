class_name PlayerDash
extends Node
## Dash timing and i-frame window (DESIGN 8).
##
## Owns only timers + direction. The Player decides when to start it and reads
## get_velocity(), so this component needs no back-reference to the player.

var _active: bool = false
var _time_left: float = 0.0
var _cooldown_left: float = 0.0
var _direction: Vector2 = Vector2.RIGHT

func can_start() -> bool:
	return not _active and _cooldown_left <= 0.0

func try_start(direction: Vector2) -> void:
	if not can_start():
		return
	_direction = direction.normalized() if direction != Vector2.ZERO else Vector2.RIGHT
	_active = true
	_time_left = GameConstants.DASH_DURATION
	_cooldown_left = GameConstants.DASH_COOLDOWN
	EventBus.dash_used.emit()

func is_active() -> bool:
	return _active

func get_velocity() -> Vector2:
	if not _active:
		return Vector2.ZERO
	return _direction * GameConstants.DASH_SPEED

func get_cooldown_left() -> float:
	return _cooldown_left

func tick(delta: float) -> void:
	_cooldown_left = maxf(0.0, _cooldown_left - delta)
	if not _active:
		return
	_time_left -= delta
	if _time_left <= 0.0:
		_active = false
