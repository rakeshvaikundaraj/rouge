class_name Telegraph
extends Node2D
## Reusable attack-warning component (DESIGN 9, 13b Phase 1).
##
## Draws a shrinking ring plus a faint radius disc so a damaging action is
## always announced before it lands. Also used for the spawn marker, so one
## component covers both warnings.

signal completed

@export var radius: float = 18.0
@export var color: Color = GameConstants.COLOR_TELEGRAPH

var _duration: float = 0.4
var _time_left: float = 0.0
var _running: bool = false

func play(duration: float, tint: Color = Color(0.0, 0.0, 0.0, 0.0)) -> void:
	if duration <= 0.0:
		push_warning("Telegraph: duration must be positive.")
		return
	_duration = duration
	_time_left = duration
	_running = true
	color = tint if tint.a > 0.0 else color
	visible = true
	queue_redraw()

func stop() -> void:
	_running = false
	visible = false
	queue_redraw()

func is_running() -> bool:
	return _running

func _process(delta: float) -> void:
	if not _running:
		return
	_time_left -= delta
	if _time_left <= 0.0:
		_running = false
		visible = false
		queue_redraw()
		completed.emit()
		return
	queue_redraw()

func _draw() -> void:
	if not _running:
		return
	var progress := clampf(1.0 - _time_left / _duration, 0.0, 1.0)
	draw_circle(Vector2.ZERO, radius, Color(color.r, color.g, color.b, color.a * 0.18))
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, Color(color.r, color.g, color.b, color.a * 0.6), 1.0, true)
	draw_arc(Vector2.ZERO, maxf(1.0, radius * progress), 0.0, TAU, 32, color, 2.0, true)
