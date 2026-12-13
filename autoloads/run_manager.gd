extends Node
## Current-run state (DESIGN 5).
##
## Phase 1 keeps only what the test room needs: HP mirror, floor index,
## currency and the god-mode flag used by the debug overlay. Zone/weapon/skill
## state arrives with their phases.

signal run_started(seed: int)
signal run_ended(success: bool)

var is_run_active: bool = false
var hp: int = 0
var max_hp: int = 0
var floor_index: int = 1
var current_zone_type: String = ""
var run_currency: int = 0
var god_mode: bool = false

func _ready() -> void:
	start_new_run()

func start_new_run() -> void:
	is_run_active = true
	god_mode = false
	max_hp = GameConstants.PLAYER_MAX_HP
	hp = max_hp
	floor_index = 1
	current_zone_type = ""
	run_currency = 0
	RunRNG.randomize_seed()
	run_started.emit(RunRNG.seed_value)

func end_run(success: bool) -> void:
	if not is_run_active:
		return
	is_run_active = false
	run_ended.emit(success)
	# Phase 1 has a single test room, so ending a run restarts it.
	# A run-summary screen replaces this in Phase 8.
	get_tree().reload_current_scene()
