extends CanvasLayer
## Phase 1 HUD: HP and ammo only (DESIGN 13.1). Reads the player through its
## signals, so no node-path digging.

@onready var health_label: Label = %HealthLabel
@onready var ammo_label: Label = %AmmoLabel
@onready var reload_label: Label = %ReloadLabel

var _player: Player = null

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player") as Player
	if _player == null:
		push_warning("HUD: no player found in group 'player'.")
		return
	_player.health_changed.connect(_on_health_changed)
	_player.weapon_ammo_changed.connect(_on_ammo_changed)
	# The player exists before the HUD, so pull the current state once.
	_player.emit_weapon_state()

func _on_health_changed(current: int, maximum: int) -> void:
	health_label.text = "HP %d/%d" % [current, maximum]

func _on_ammo_changed(current: int, maximum: int, reloading: bool) -> void:
	ammo_label.text = "AMMO %d/%d" % [current, maximum]
	reload_label.visible = reloading
