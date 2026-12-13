extends Node2D
## Phase 1 test room. Wires the run state to the player and nothing else; the
## room itself is pure layout in main.tscn.

@onready var player: Player = $Player

func _ready() -> void:
	if not RunManager.is_run_active:
		RunManager.start_new_run()
	player.health_changed.connect(_on_player_health_changed)
	RunManager.hp = player.hp
	RunManager.max_hp = player.max_hp
	EventBus.floor_started.emit(RunManager.floor_index)

func _on_player_health_changed(current: int, _maximum: int) -> void:
	RunManager.hp = current
