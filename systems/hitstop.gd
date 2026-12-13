class_name Hitstop
extends RefCounted
## Brief global slowdown on a kill or heavy hit (DESIGN 12b Tier A.3).
##
## Overlapping calls are ignored so the time scale can never stack or be left
## stuck. The previous time scale is restored, which keeps the debug overlay's
## time-scale slider intact.

static var _active: bool = false

static func hit(duration: float = -1.0) -> void:
	if _active:
		return
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	if duration <= 0.0:
		duration = GameConstants.HITSTOP_DURATION

	_active = true
	var previous_scale: float = Engine.time_scale
	Engine.time_scale = GameConstants.HITSTOP_TIME_SCALE

	# process_always + ignore_time_scale: the timer must finish in real time
	# even though the game clock is nearly stopped.
	var timer := tree.create_timer(duration, true, false, true)
	timer.timeout.connect(func() -> void:
		Engine.time_scale = previous_scale
		_active = false
	)
